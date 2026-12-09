use std::collections::BTreeMap;
use std::net::{IpAddr, Ipv4Addr, SocketAddr, ToSocketAddrs};
use std::sync::atomic::{AtomicU32, Ordering};
use std::thread;
use std::time::Duration;

use brick_remote_codec::HttpUrl;
use brick_remote_codec::key::Key;
use brick_remote_codec::sony::{self, Answer, Call, Failure, Rpc, Stage};
use brick_remote_codec::upnp;
use brick_remote_net::{NetError, Request, send, unicast_search};
use serde_json::{Value, json};

use crate::rejection::Rejection;

const RPC_TIMEOUT: Duration = Duration::from_secs(3);
const DESCRIPTION_TIMEOUT: Duration = Duration::from_secs(2);
const BUSY_RETRY_DELAY: Duration = Duration::from_millis(500);

#[derive(Debug, Clone, Copy)]
pub struct SonyPorts {
    pub http: u16,
    pub search: u16,
    pub search_wait: Duration,
    pub hold_interval: Duration,
    pub hold_cap: Duration,
    pub wake_ports: [u16; 2],
    pub wake_broadcast: Option<Ipv4Addr>,
    pub wake_gap: Duration,
    pub wake_poll: Duration,
    pub wake_timeout: Duration,
    pub ssdp_target: SocketAddr,
    pub search_gap: Duration,
    pub search_window: Duration,
    pub sleep_minute: Duration,
    pub bridge_approval: Duration,
    pub bridge_port: Option<u16>,
}

impl Default for SonyPorts {
    fn default() -> Self {
        Self {
            http: 80,
            search: 1900,
            search_wait: Duration::from_millis(1500),
            hold_interval: Duration::from_millis(200),
            hold_cap: Duration::from_secs(15),
            wake_ports: [9, 7],
            wake_broadcast: None,
            wake_gap: Duration::from_millis(300),
            wake_poll: Duration::from_secs(1),
            wake_timeout: Duration::from_secs(20),
            ssdp_target: SocketAddr::from((Ipv4Addr::new(239, 255, 255, 250), 1900)),
            search_gap: Duration::from_millis(500),
            search_window: Duration::from_secs(6),
            sleep_minute: Duration::from_secs(60),
            bridge_approval: Duration::from_secs(60),
            bridge_port: None,
        }
    }
}

#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Capabilities {
    pub methods: Vec<(String, String)>,
    pub buttons: BTreeMap<String, String>,
    pub ircc_argument: Option<String>,
}

impl Capabilities {
    pub(crate) fn has(&self, rpc: &Rpc) -> bool {
        let (service, method) = rpc.requirement();
        self.methods.iter().any(|(s, m)| s == service && m == method)
    }

    fn ircc_code(&self, key: Key) -> Option<&str> {
        self.ircc_argument.as_ref()?;
        sony::ircc_button_names(key)
            .iter()
            .find_map(|name| self.buttons.get(*name))
            .map(String::as_str)
    }

    pub fn action(&self, key: Key) -> Option<KeyAction> {
        let rpc_action = match key {
            Key::PowerOn => Some((KeyAction::PowerOn, Rpc::set_power_status(true))),
            Key::PowerOff => Some((KeyAction::PowerOff, Rpc::set_power_status(false))),
            Key::PowerToggle => {
                (self.has(&Rpc::power_status())).then(|| (KeyAction::PowerToggle, Rpc::set_power_status(true)))
            }
            Key::VolumeUp => Some((KeyAction::Volume(true), Rpc::step_volume(true))),
            Key::VolumeDown => Some((KeyAction::Volume(false), Rpc::step_volume(false))),
            Key::Mute => (self.has(&Rpc::volume_information())).then(|| (KeyAction::ToggleMute, Rpc::set_mute(true))),
            _ => None,
        };
        if let Some((action, rpc)) = rpc_action {
            return self.has(&rpc).then_some(action);
        }
        self.ircc_code(key).map(|code| KeyAction::Ircc(code.to_owned()))
    }

    pub(crate) fn fullest() -> Self {
        let rpcs = [
            Rpc::power_status(),
            Rpc::set_power_status(true),
            Rpc::step_volume(true),
            Rpc::volume_information(),
            Rpc::set_mute(true),
            Rpc::set_text_form(""),
            Rpc::application_list(),
            Rpc::set_active_app(""),
            Rpc::external_inputs(),
            Rpc::set_play_content(""),
        ];
        let buttons = brick_remote_codec::key::ALL_KEYS
            .into_iter()
            .filter_map(|key| sony::ircc_button_names(key).first())
            .map(|name| ((*name).to_owned(), String::new()))
            .collect();
        Self {
            methods: rpcs
                .iter()
                .map(|rpc| {
                    let (service, method) = rpc.requirement();
                    (service.to_owned(), method.to_owned())
                })
                .collect(),
            buttons,
            ircc_argument: Some(String::new()),
        }
    }

    pub fn supported_keys(&self) -> Vec<Key> {
        brick_remote_codec::key::ALL_KEYS
            .into_iter()
            .filter(|key| self.action(*key).is_some())
            .collect()
    }

    pub fn to_json(&self) -> String {
        let methods: Vec<Value> = self.methods.iter().map(|(s, m)| json!([s, m])).collect();
        json!({
            "family": sony::FAMILY,
            "methods": methods,
            "buttons": self.buttons,
            "ircc_argument": self.ircc_argument,
        })
        .to_string()
    }

    pub fn from_json(text: &str) -> Self {
        let Ok(value) = serde_json::from_str::<Value>(text) else {
            return Self::default();
        };
        let methods = value
            .get("methods")
            .and_then(Value::as_array)
            .map(|items| {
                items
                    .iter()
                    .filter_map(|item| Some((item.get(0)?.as_str()?.to_owned(), item.get(1)?.as_str()?.to_owned())))
                    .collect()
            })
            .unwrap_or_default();
        let buttons = value
            .get("buttons")
            .and_then(Value::as_object)
            .map(|map| {
                map.iter()
                    .filter_map(|(name, code)| Some((name.clone(), code.as_str()?.to_owned())))
                    .collect()
            })
            .unwrap_or_default();
        let ircc_argument = value
            .get("ircc_argument")
            .and_then(Value::as_str)
            .filter(|name| upnp::valid_argument_name(name))
            .map(str::to_owned);
        Self {
            methods,
            buttons,
            ircc_argument,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum KeyAction {
    PowerOn,
    PowerOff,
    PowerToggle,
    Volume(bool),
    ToggleMute,
    Ircc(String),
}

pub fn rejection(failure: Failure) -> Rejection {
    match failure {
        Failure::Unreachable => Rejection::Unreachable,
        Failure::ControlDisabled => Rejection::ControlDisabled,
        Failure::WrongSecret => Rejection::WrongSecret,
        Failure::Unsupported => Rejection::Unsupported,
        Failure::Asleep => Rejection::Asleep,
        Failure::Timeout => Rejection::Timeout,
        Failure::NoTextField => Rejection::NoTextField,
        Failure::LaunchFailed => Rejection::LaunchFailed,
        _ => Rejection::Rejected,
    }
}

pub struct SonyClient<'a> {
    address: &'a str,
    ports: SonyPorts,
    psk: Option<&'a str>,
    stage: Stage,
    next_id: AtomicU32,
}

impl<'a> SonyClient<'a> {
    pub fn new(address: &'a str, ports: SonyPorts, psk: Option<&'a str>, stage: Stage) -> Self {
        Self {
            address,
            ports,
            psk,
            stage,
            next_id: AtomicU32::new(1),
        }
    }

    fn url(&self, path: &str) -> HttpUrl {
        HttpUrl {
            host: self.address.to_owned(),
            port: self.ports.http,
            path: path.to_owned(),
        }
    }

    fn post(&self, path: &str, extra: &[(&str, &str)], body: &[u8]) -> Result<Vec<u8>, Failure> {
        let url = self.url(path);
        let mut headers: Vec<(&str, &str)> = extra.to_vec();
        if let Some(psk) = self.psk {
            headers.push((sony::PSK_HEADER, psk));
        }
        let request = Request {
            url: &url,
            headers: &headers,
            body: Some(body),
            timeout: RPC_TIMEOUT,
            limit: sony::MAX_ANSWER_BYTES,
        };
        let reply = send(&request).map_err(|error| match error {
            NetError::Timeout => Failure::Timeout,
            NetError::TooLarge => Failure::Rejected,
            _ => Failure::Unreachable,
        })?;
        match sony::http_failure(reply.status, self.stage) {
            Some(failure) => Err(failure),
            None => Ok(reply.body),
        }
    }

    fn call_once(&self, rpc: &Rpc, call: Call) -> Result<Vec<Value>, Failure> {
        let id = self.next_id.fetch_add(1, Ordering::Relaxed);
        let headers = [("Content-Type", "application/json; charset=UTF-8")];
        let body = self.post(&rpc.path(), &headers, &rpc.body(id))?;
        match sony::read_answer(&body, id) {
            (Answer::Ok, result) => Ok(result),
            (Answer::Error(code), _) => Err(sony::error_failure(code, self.stage, call)),
            (Answer::Malformed, _) => Err(Failure::Rejected),
        }
    }

    pub fn call(&self, rpc: &Rpc, call: Call) -> Result<Vec<Value>, Failure> {
        match self.call_once(rpc, call) {
            Err(Failure::Busy) => {
                thread::sleep(BUSY_RETRY_DELAY);
                self.call_once(rpc, call)
                    .map_err(|f| if f == Failure::Busy { Failure::Rejected } else { f })
            }
            other => other,
        }
    }

    pub fn send_ircc(&self, argument: &str, code: &str) -> Result<(), Failure> {
        let body = sony::ircc_body(argument, code).ok_or(Failure::Unsupported)?;
        let action = sony::ircc_soap_action();
        let headers = [
            ("Content-Type", "text/xml; charset=UTF-8"),
            ("SOAPACTION", action.as_str()),
        ];
        match self.post(sony::IRCC_PATH, &headers, &body) {
            Err(Failure::Busy) => {
                thread::sleep(BUSY_RETRY_DELAY);
                self.post(sony::IRCC_PATH, &headers, &body)
                    .map(|_| ())
                    .map_err(|f| if f == Failure::Busy { Failure::Rejected } else { f })
            }
            other => other.map(|_| ()),
        }
    }

    pub fn identify(&self) -> Result<Option<String>, Failure> {
        self.call(&Rpc::interface_information(), Call::General)
            .map(|result| sony::model_name(&result))
    }

    pub fn is_active(&self) -> Result<bool, Failure> {
        let result = self.call(&Rpc::power_status(), Call::Power)?;
        sony::is_active(&result).ok_or(Failure::Rejected)
    }

    pub fn verify_secret(&self) -> Result<Option<String>, Failure> {
        let result = self.call(&Rpc::system_information(), Call::General)?;
        Ok(sony::hardware_address(&result))
    }

    pub fn capabilities(&self) -> Capabilities {
        let methods = self
            .call(&Rpc::supported_api_info(), Call::General)
            .map(|result| sony::supported_methods(&result))
            .unwrap_or_default();
        let buttons = self
            .call(&Rpc::remote_controller_info(), Call::General)
            .map(|result| sony::button_codes(&result))
            .unwrap_or_default();
        let ircc_argument = (!buttons.is_empty()).then(|| self.resolve_ircc_argument()).flatten();
        Capabilities {
            methods,
            buttons,
            ircc_argument,
        }
    }

    fn resolve_ircc_argument(&self) -> Option<String> {
        let ip = (self.address, self.ports.search)
            .to_socket_addrs()
            .ok()?
            .find(|addr| matches!(addr.ip(), IpAddr::V4(_)))?;
        let target = SocketAddr::new(ip.ip(), self.ports.search);
        let payload = upnp::unicast_search(self.address, self.ports.search, sony::IRCC_SERVICE_TYPE);
        let answer = unicast_search(target, &payload, self.ports.search_wait, upnp::MAX_SEARCH_ANSWER_BYTES)?;
        let answer = upnp::parse_search_answer(&answer)?;
        let location = answer.location;
        if !self.same_device(&location) {
            return None;
        }
        let description = self.fetch(&location)?;
        let service = upnp::find_service(&description, &location, sony::IRCC_SERVICE_TYPE).ok()?;
        if !self.same_device(&service.scpd_url) {
            return None;
        }
        let scpd = self.fetch(&service.scpd_url)?;
        upnp::single_in_argument(&scpd, sony::IRCC_ACTION).ok()
    }

    fn same_device(&self, url: &HttpUrl) -> bool {
        url.host.eq_ignore_ascii_case(self.address)
            || (url.host.parse::<IpAddr>().ok()).is_some_and(|ip| {
                (self.address, 0)
                    .to_socket_addrs()
                    .is_ok_and(|mut addrs| addrs.any(|addr| addr.ip() == ip))
            })
    }

    fn fetch(&self, url: &HttpUrl) -> Option<Vec<u8>> {
        let request = Request {
            url,
            headers: &[],
            body: None,
            timeout: DESCRIPTION_TIMEOUT,
            limit: upnp::MAX_DESCRIPTION_BYTES,
        };
        send(&request)
            .ok()
            .filter(|reply| reply.status == 200)
            .map(|reply| reply.body)
    }

    pub fn perform(&self, capabilities: &Capabilities, action: &KeyAction) -> Result<(), Failure> {
        match action {
            KeyAction::PowerOn => self.call(&Rpc::set_power_status(true), Call::Power).map(drop),
            KeyAction::PowerOff => self.call(&Rpc::set_power_status(false), Call::Power).map(drop),
            KeyAction::PowerToggle => {
                let active = self.is_active()?;
                self.call(&Rpc::set_power_status(!active), Call::Power).map(drop)
            }
            KeyAction::Volume(up) => self.call(&Rpc::step_volume(*up), Call::General).map(drop),
            KeyAction::ToggleMute => {
                let result = self.call(&Rpc::volume_information(), Call::General)?;
                let muted = sony::is_muted(&result).ok_or(Failure::Rejected)?;
                self.call(&Rpc::set_mute(!muted), Call::General).map(drop)
            }
            KeyAction::Ircc(code) => {
                let argument = capabilities.ircc_argument.as_deref().ok_or(Failure::Unsupported)?;
                self.send_ircc(argument, code)
            }
        }
    }
}
