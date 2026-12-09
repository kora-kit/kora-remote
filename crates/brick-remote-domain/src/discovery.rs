use std::collections::HashMap;
use std::net::{IpAddr, SocketAddr};
use std::sync::{Arc, Mutex, MutexGuard};
use std::time::{Duration, Instant};

use brick_engine::sql::params;
use brick_engine::{CancelToken, Command, CommandBus, CommandError, SharedStore};
use brick_remote_codec::upnp::{self, SearchAnswer};
use brick_remote_codec::{HttpUrl, sony};
use brick_remote_net::{Request, SearchError, SearchSocket, has_local_network, send};

use crate::rejection::Rejection;
use crate::sony::SonyPorts;

pub const MAX_CANDIDATES: usize = 64;
pub const MAX_DATAGRAMS: usize = 512;
const SEARCH_ROUNDS: usize = 3;
const MX: u8 = 2;
const DESCRIPTION_TIMEOUT: Duration = Duration::from_secs(2);
const TICK: Duration = Duration::from_millis(100);

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Candidate {
    pub identity: String,
    pub address: String,
    pub name: String,
    pub family: String,
    pub saved: bool,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum DiscoveryEvent {
    Found(Candidate),
    Finished { others: u32, limit_reached: bool },
}

pub type EventSink = Arc<dyn Fn(DiscoveryEvent) + Send + Sync>;

pub struct StartDiscovery {
    pub sink: EventSink,
}

impl Command for StartDiscovery {
    const NAME: &'static str = "remote.discovery.start";
    type Output = ();
}

pub struct StopDiscovery;

impl Command for StopDiscovery {
    const NAME: &'static str = "remote.discovery.stop";
    type Output = ();
}

#[derive(Clone, Default)]
struct Running(Arc<Mutex<Option<CancelToken>>>);

impl Running {
    fn lock(&self) -> MutexGuard<'_, Option<CancelToken>> {
        match self.0.lock() {
            Ok(guard) => guard,
            Err(poisoned) => poisoned.into_inner(),
        }
    }

    fn restart(&self) -> CancelToken {
        let token = CancelToken::new();
        if let Some(previous) = self.lock().replace(token.clone()) {
            previous.cancel();
        }
        token
    }

    fn stop(&self) {
        if let Some(token) = self.lock().take() {
            token.cancel();
        }
    }
}

pub fn register(bus: &mut CommandBus, store: &SharedStore, ports: SonyPorts) -> Result<(), CommandError> {
    let running = Running::default();
    let (s, r) = (store.clone(), running.clone());
    bus.register(move |command: StartDiscovery| {
        let token = r.restart();
        search(&s, &token, &command.sink, ports)
    })?;
    bus.register(move |_: StopDiscovery| {
        running.stop();
        Ok(())
    })?;
    Ok(())
}

struct Saved {
    identities: Vec<String>,
    addresses: Vec<String>,
}

fn saved_devices(store: &SharedStore) -> Result<Saved, CommandError> {
    store.command::<StartDiscovery, _>(|store| {
        let mut statement = store.connection().prepare(
            "SELECT stable_identity, address FROM remote_devices WHERE transport = 'network' AND family = ?1;",
        )?;
        let rows = statement
            .query_map(params![sony::FAMILY], |row| {
                Ok((row.get::<_, Option<String>>(0)?, row.get::<_, Option<String>>(1)?))
            })?
            .collect::<Result<Vec<_>, _>>()?;
        Ok(Saved {
            identities: rows.iter().filter_map(|(identity, _)| identity.clone()).collect(),
            addresses: rows.into_iter().filter_map(|(_, address)| address).collect(),
        })
    })
}

fn search_failure(error: SearchError) -> CommandError {
    match error {
        SearchError::Denied => Rejection::LocalNetworkDenied.error::<StartDiscovery>(),
        _ => Rejection::MulticastUnavailable.error::<StartDiscovery>(),
    }
}

struct Search<'a> {
    ports: SonyPorts,
    saved: Saved,
    sink: &'a EventSink,
    candidates: HashMap<String, Candidate>,
    others: Vec<String>,
    limit_reached: bool,
}

impl Search<'_> {
    fn targets() -> [&'static str; 2] {
        [upnp::ROOT_DEVICE, sony::IRCC_SERVICE_TYPE]
    }

    fn accept(&mut self, bytes: &[u8], from: std::net::Ipv4Addr) {
        let Some(answer) = upnp::parse_search_answer(bytes) else {
            return;
        };
        let SearchAnswer {
            location,
            search_target: Some(search_target),
            usn: Some(usn),
        } = answer
        else {
            return;
        };
        if !Self::targets().contains(&search_target.as_str()) || location.host.parse::<IpAddr>() != Ok(IpAddr::V4(from))
        {
            return;
        }
        let address = from.to_string();
        let identity = upnp::device_uuid(&usn).unwrap_or_else(|| address.clone());
        let narrow = search_target == sony::IRCC_SERVICE_TYPE;
        if self.candidates.contains_key(&identity) || (!narrow && self.others.contains(&identity)) {
            return;
        }
        self.others.retain(|other| *other != identity);
        let info = self.describe(&location);
        let recognised = narrow
            || info
                .as_ref()
                .is_some_and(|info| info.service_types.iter().any(|t| t == sony::IRCC_SERVICE_TYPE));
        if !recognised {
            self.others.push(identity);
            return;
        }
        if self.candidates.values().any(|known| known.address == address) {
            return;
        }
        if self.candidates.len() >= MAX_CANDIDATES {
            self.limit_reached = true;
            return;
        }
        let saved = self.saved.identities.contains(&identity) || self.saved.addresses.contains(&address);
        let candidate = Candidate {
            name: info
                .and_then(|info| info.friendly_name.or(info.model_name))
                .unwrap_or_else(|| address.clone()),
            identity: identity.clone(),
            address,
            family: sony::FAMILY.to_owned(),
            saved,
        };
        self.candidates.insert(identity, candidate.clone());
        (self.sink)(DiscoveryEvent::Found(candidate));
    }

    fn describe(&self, location: &HttpUrl) -> Option<upnp::DeviceInfo> {
        let request = Request {
            url: location,
            headers: &[],
            body: None,
            timeout: DESCRIPTION_TIMEOUT.min(self.ports.search_window),
            limit: upnp::MAX_DESCRIPTION_BYTES,
        };
        let reply = send(&request).ok().filter(|reply| reply.status == 200)?;
        upnp::describe(&reply.body).ok()
    }
}

fn search(store: &SharedStore, token: &CancelToken, sink: &EventSink, ports: SonyPorts) -> Result<(), CommandError> {
    let target: SocketAddr = ports.ssdp_target;
    if cfg!(target_os = "ios") && !target.ip().is_loopback() {
        return Err(Rejection::MulticastUnavailable.error::<StartDiscovery>());
    }
    if !target.ip().is_loopback() && !has_local_network() {
        return Err(Rejection::NoLocalNetwork.error::<StartDiscovery>());
    }
    let socket = SearchSocket::open().map_err(search_failure)?;
    let mut search = Search {
        ports,
        saved: saved_devices(store)?,
        sink,
        candidates: HashMap::new(),
        others: Vec::new(),
        limit_reached: false,
    };
    let mut datagrams = 0;
    let mut next_round = Instant::now();
    let mut rounds = 0;
    let mut deadline = Instant::now() + ports.search_window;
    while !token.is_cancelled() {
        let now = Instant::now();
        if rounds < SEARCH_ROUNDS && now >= next_round {
            for st in Search::targets() {
                socket
                    .send(&upnp::multicast_search(st, MX), target)
                    .map_err(search_failure)?;
            }
            rounds += 1;
            next_round = now + ports.search_gap;
            deadline = now + ports.search_window;
        }
        if rounds >= SEARCH_ROUNDS && now >= deadline {
            break;
        }
        let wait = if rounds < SEARCH_ROUNDS { next_round } else { deadline }
            .saturating_duration_since(now)
            .min(TICK);
        if let Some((bytes, from)) = socket.receive(wait, upnp::MAX_SEARCH_ANSWER_BYTES) {
            datagrams += 1;
            if datagrams <= MAX_DATAGRAMS && bytes.len() <= upnp::MAX_SEARCH_ANSWER_BYTES {
                search.accept(&bytes, from);
            }
        }
    }
    sink(DiscoveryEvent::Finished {
        others: u32::try_from(search.others.len()).unwrap_or(u32::MAX),
        limit_reached: search.limit_reached,
    });
    Ok(())
}
