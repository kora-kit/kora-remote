use std::collections::HashMap;
use std::net::{IpAddr, SocketAddr, ToSocketAddrs};
use std::sync::{Arc, Mutex, MutexGuard};
use std::thread;
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

use brick_engine::sql::{OptionalExtension, params};
use brick_engine::{Command, CommandError, SharedStore, StorageError};
use brick_remote_codec::adb::{self, AppList, TextProblem};
use brick_remote_codec::key::{ALL_KEYS, Key};
use brick_remote_codec::sony::Listed;
use brick_remote_net::adb::{AdbFailure, AdbLink, Signer};

use crate::bridge_key::BridgeKey;
use crate::control::{Connection, Extras};
use crate::rejection::Rejection;

pub const BRIDGE_FAMILIES: [&str; 3] = ["fire-tv", "android-tv", "google-tv"];

pub(crate) fn is_bridge(family: &str) -> bool {
    BRIDGE_FAMILIES.contains(&family)
}

#[derive(Debug, Clone)]
pub(crate) struct BridgeTarget {
    address: String,
    port: u16,
}

fn locked<T>(mutex: &Mutex<T>) -> MutexGuard<'_, T> {
    match mutex.lock() {
        Ok(guard) => guard,
        Err(poisoned) => poisoned.into_inner(),
    }
}

pub(crate) fn target<C: Command>(store: &SharedStore, device_id: &str) -> Result<Option<BridgeTarget>, CommandError> {
    let found = store.command::<C, _>(|store| {
        Ok(store
            .connection()
            .query_row(
                "SELECT family, address, port FROM remote_devices WHERE id = ?1 AND transport = 'network';",
                params![device_id],
                |row| {
                    Ok((
                        row.get::<_, String>(0)?,
                        row.get::<_, String>(1)?,
                        row.get::<_, Option<i64>>(2)?,
                    ))
                },
            )
            .optional()?)
    })?;
    Ok(found
        .filter(|(family, _, _)| is_bridge(family))
        .map(|(_, address, port)| BridgeTarget {
            address,
            port: port
                .and_then(|port| u16::try_from(port).ok())
                .unwrap_or(adb::DEFAULT_PORT),
        }))
}

pub(crate) fn rejection(failure: AdbFailure) -> Rejection {
    match failure {
        AdbFailure::Unreachable => Rejection::Unreachable,
        AdbFailure::ClosedBeforeConnect => Rejection::DebuggingOff,
        AdbFailure::NotApproved => Rejection::NotApproved,
        AdbFailure::NeedsCodePairing => Rejection::PairWithCode,
        AdbFailure::Rejected | AdbFailure::KeyUnavailable => Rejection::Rejected,
        AdbFailure::Timeout => Rejection::Timeout,
        AdbFailure::UnsupportedDevice => Rejection::Unsupported,
        _ => Rejection::ProtocolError,
    }
}

impl Signer for BridgeKey {
    fn sign(&self, token: &[u8]) -> Option<Vec<u8>> {
        BridgeKey::sign(self, token)
    }

    fn public_key(&self) -> Option<Vec<u8>> {
        self.public_payload()
    }
}

type Shared = Arc<Mutex<AdbLink>>;

#[derive(Clone)]
pub(crate) struct Bridge {
    links: Arc<Mutex<HashMap<String, Shared>>>,
    key: Arc<Mutex<Option<Arc<BridgeKey>>>>,
    approval: Duration,
    port: Option<u16>,
}

fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |d| i64::try_from(d.as_secs()).unwrap_or(i64::MAX))
}

fn socket(target: &BridgeTarget) -> Option<SocketAddr> {
    if let Ok(ip) = target.address.parse::<IpAddr>() {
        return Some(SocketAddr::new(ip, target.port));
    }
    (target.address.as_str(), target.port).to_socket_addrs().ok()?.next()
}

impl Bridge {
    pub(crate) fn new(approval: Duration, port: Option<u16>) -> Self {
        Self {
            links: Arc::default(),
            key: Arc::default(),
            approval,
            port,
        }
    }

    fn key<C: Command>(&self, store: &SharedStore) -> Result<Arc<BridgeKey>, CommandError> {
        let mut cached = locked(&self.key);
        if let Some(key) = cached.as_ref() {
            return Ok(key.clone());
        }
        let stored = store.command::<C, _>(|store| {
            Ok(store
                .connection()
                .query_row("SELECT private_key FROM remote_bridge_keys WHERE id = 1;", [], |row| {
                    row.get::<_, Vec<u8>>(0)
                })
                .optional()?)
        })?;
        let key = match stored.and_then(|der| BridgeKey::from_der(&der)) {
            Some(key) => key,
            None => {
                let key = BridgeKey::generate().ok_or_else(|| Rejection::Rejected.error::<C>())?;
                let der = key.to_der().ok_or_else(|| Rejection::Rejected.error::<C>())?;
                store.command::<C, _>(|store| {
                    store.connection().execute(
                        "INSERT INTO remote_bridge_keys (id, private_key, created_at) VALUES (1, ?1, ?2) \
                         ON CONFLICT (id) DO UPDATE SET private_key = excluded.private_key, \
                         created_at = excluded.created_at;",
                        params![der, now()],
                    )?;
                    Ok(())
                })?;
                key
            }
        };
        let key = Arc::new(key);
        *cached = Some(key.clone());
        Ok(key)
    }

    fn connect<C: Command>(
        &self,
        store: &SharedStore,
        device_id: &str,
        target: &BridgeTarget,
        offer: bool,
    ) -> Result<Result<Shared, AdbFailure>, CommandError> {
        let key = self.key::<C>(store)?;
        let target = BridgeTarget {
            address: target.address.clone(),
            port: self.port.unwrap_or(target.port),
        };
        let Some(address) = socket(&target) else {
            return Ok(Err(AdbFailure::Unreachable));
        };
        let approval = offer.then_some(self.approval);
        let link = match AdbLink::connect(address, key.as_ref(), approval) {
            Ok(link) => link,
            Err(failure) => return Ok(Err(failure)),
        };
        let serial = link.identity().serial.clone();
        store.command::<C, _>(|store| {
            store.connection().execute(
                "UPDATE remote_devices SET stable_identity = ?2 WHERE id = ?1 AND stable_identity IS NULL \
                 AND NOT EXISTS (SELECT 1 FROM remote_devices o WHERE o.id != ?1 AND o.family = remote_devices.family \
                 AND o.stable_identity = ?2);",
                params![device_id, serial],
            )?;
            Ok::<_, StorageError>(())
        })?;
        let shared = Arc::new(Mutex::new(link));
        locked(&self.links).insert(device_id.to_owned(), shared.clone());
        Ok(Ok(shared))
    }

    pub(crate) fn open<C: Command>(
        &self,
        store: &SharedStore,
        device_id: &str,
        target: &BridgeTarget,
    ) -> Result<Connection, CommandError> {
        self.close(device_id);
        match self.connect::<C>(store, device_id, target, false)? {
            Ok(_) => Ok(ready()),
            Err(AdbFailure::NotApproved) => Ok(Connection::NeedsPairing),
            Err(AdbFailure::Unreachable) => Ok(Connection::Unreachable { can_wake: false }),
            Err(AdbFailure::ClosedBeforeConnect) => Ok(Connection::DebuggingOff),
            Err(failure) => Err(rejection(failure).error::<C>()),
        }
    }

    pub(crate) fn pair<C: Command>(
        &self,
        store: &SharedStore,
        device_id: &str,
        target: &BridgeTarget,
    ) -> Result<Vec<Key>, CommandError> {
        self.close(device_id);
        match self.connect::<C>(store, device_id, target, true)? {
            Ok(_) => Ok(ALL_KEYS.to_vec()),
            Err(failure) => Err(rejection(failure).error::<C>()),
        }
    }

    pub(crate) fn close(&self, device_id: &str) {
        locked(&self.links).remove(device_id);
    }

    pub(crate) fn forget<C: Command>(&self, store: &SharedStore, device_id: &str) -> Result<(), CommandError> {
        self.close(device_id);
        let others = store.command::<C, _>(|store| {
            let families = BRIDGE_FAMILIES.map(|family| format!("'{family}'")).join(", ");
            Ok(store.connection().query_row(
                &format!("SELECT count(*) FROM remote_devices WHERE id != ?1 AND family IN ({families});"),
                params![device_id],
                |row| row.get::<_, i64>(0),
            )?)
        })?;
        if others == 0 {
            store.command::<C, _>(|store| {
                store
                    .connection()
                    .execute("DELETE FROM remote_bridge_keys WHERE id = 1;", [])?;
                Ok(())
            })?;
            *locked(&self.key) = None;
            locked(&self.links).clear();
        }
        Ok(())
    }

    pub(crate) fn run<C: Command>(
        &self,
        store: &SharedStore,
        device_id: &str,
        target: &BridgeTarget,
        command: &str,
    ) -> Result<Vec<u8>, CommandError> {
        let cached = locked(&self.links).get(device_id).cloned();
        if let Some(link) = cached {
            match locked(&link).run(command) {
                Ok(output) => return Ok(output),
                Err(AdbFailure::Rejected) => return Err(Rejection::Rejected.error::<C>()),
                Err(_) => self.close(device_id),
            }
        }
        let link = match self.connect::<C>(store, device_id, target, false)? {
            Ok(link) => link,
            Err(AdbFailure::NotApproved) => return Err(Rejection::NotPaired.error::<C>()),
            Err(failure) => return Err(rejection(failure).error::<C>()),
        };
        let result = locked(&link).run(command);
        result.map_err(|failure| {
            self.close(device_id);
            rejection(failure).error::<C>()
        })
    }

    pub(crate) fn press<C: Command>(
        &self,
        store: &SharedStore,
        device_id: &str,
        target: &BridgeTarget,
        key: Key,
    ) -> Result<(), CommandError> {
        let output = self.run::<C>(store, device_id, target, &adb::key_command(key))?;
        if output.is_empty() {
            Ok(())
        } else {
            Err(Rejection::Rejected.error::<C>())
        }
    }

    pub(crate) fn hold<C: Command>(
        &self,
        store: &SharedStore,
        device_id: &str,
        target: &BridgeTarget,
        key: Key,
        timing: (Duration, Duration),
        stopped: Arc<Mutex<bool>>,
    ) -> Result<(), CommandError> {
        self.press::<C>(store, device_id, target, key)?;
        let (bridge, store, device_id, target) = (self.clone(), store.clone(), device_id.to_owned(), target.clone());
        let (interval, cap) = timing;
        thread::spawn(move || {
            let started = Instant::now();
            loop {
                thread::sleep(interval);
                let mut stop = locked(&stopped);
                if *stop {
                    return;
                }
                if started.elapsed() >= cap || bridge.press::<C>(&store, &device_id, &target, key).is_err() {
                    *stop = true;
                    return;
                }
            }
        });
        Ok(())
    }

    pub(crate) fn send_text<C: Command>(
        &self,
        store: &SharedStore,
        device_id: &str,
        target: &BridgeTarget,
        text: &str,
    ) -> Result<(), CommandError> {
        let commands = adb::text_commands(text).map_err(|problem| match problem {
            TextProblem::Empty => Rejection::InvalidText.error::<C>(),
            _ => Rejection::UnsupportedCharacter.error::<C>(),
        })?;
        for command in commands {
            if !self.run::<C>(store, device_id, target, &command)?.is_empty() {
                return Err(Rejection::Rejected.error::<C>());
            }
        }
        Ok(())
    }

    pub(crate) fn apps<C: Command>(
        &self,
        store: &SharedStore,
        device_id: &str,
        target: &BridgeTarget,
    ) -> Result<Vec<Listed>, CommandError> {
        match adb::read_app_list(&self.run::<C>(store, device_id, target, adb::APP_LIST_COMMAND)?) {
            AppList::Apps(components) => Ok(components
                .into_iter()
                .map(|component| Listed {
                    name: component.split('/').next().unwrap_or_default().to_owned(),
                    uri: component,
                })
                .collect()),
            _ => Err(Rejection::Unsupported.error::<C>()),
        }
    }

    pub(crate) fn launch<C: Command>(
        &self,
        store: &SharedStore,
        device_id: &str,
        target: &BridgeTarget,
        component: &str,
    ) -> Result<(), CommandError> {
        let command = adb::launch_command(component).ok_or_else(|| Rejection::NotListed.error::<C>())?;
        self.run::<C>(store, device_id, target, &command).map(drop)
    }
}

fn ready() -> Connection {
    Connection::Ready {
        keys: ALL_KEYS.to_vec(),
        extras: Extras {
            text: true,
            apps: true,
            inputs: false,
        },
    }
}
