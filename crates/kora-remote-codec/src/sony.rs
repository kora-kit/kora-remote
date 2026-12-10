use std::collections::BTreeMap;

use serde_json::{Value, json};

use crate::key::Key;
use crate::upnp::valid_argument_name;

pub const FAMILY: &str = "sony-bravia";
pub const IRCC_SERVICE_TYPE: &str = "urn:schemas-sony-com:service:IRCC:1";
pub const IRCC_ACTION: &str = "X_SendIRCC";
pub const IRCC_PATH: &str = "/sony/ircc";
pub const MAX_ANSWER_BYTES: usize = 256 * 1024;
pub const PSK_HEADER: &str = "X-Auth-PSK";
const MAX_CODE_CHARS: usize = 256;

#[derive(Debug, Clone, PartialEq)]
pub struct Rpc {
    pub service: &'static str,
    pub method: &'static str,
    pub version: &'static str,
    pub params: Value,
    pub authenticated: bool,
}

impl Rpc {
    fn new(service: &'static str, method: &'static str, params: Value, authenticated: bool) -> Self {
        Self {
            service,
            method,
            version: "1.0",
            params,
            authenticated,
        }
    }

    pub fn path(&self) -> String {
        format!("/sony/{}", self.service)
    }

    pub fn body(&self, id: u32) -> Vec<u8> {
        json!({
            "method": self.method,
            "params": self.params,
            "id": id,
            "version": self.version,
        })
        .to_string()
        .into_bytes()
    }

    pub fn interface_information() -> Self {
        Self::new("system", "getInterfaceInformation", json!([]), false)
    }

    pub fn system_information() -> Self {
        Self::new("system", "getSystemInformation", json!([]), true)
    }

    pub fn supported_api_info() -> Self {
        Self::new("guide", "getSupportedApiInfo", json!([{ "services": [] }]), false)
    }

    pub fn remote_controller_info() -> Self {
        Self::new("system", "getRemoteControllerInfo", json!([]), false)
    }

    pub fn power_status() -> Self {
        Self::new("system", "getPowerStatus", json!([]), false)
    }

    pub fn set_power_status(on: bool) -> Self {
        Self::new("system", "setPowerStatus", json!([{ "status": on }]), true)
    }

    pub fn step_volume(up: bool) -> Self {
        let volume = if up { "+1" } else { "-1" };
        Self::new(
            "audio",
            "setAudioVolume",
            json!([{ "target": "", "volume": volume }]),
            true,
        )
    }

    pub fn volume_information() -> Self {
        Self::new("audio", "getVolumeInformation", json!([]), false)
    }

    pub fn set_mute(on: bool) -> Self {
        Self::new("audio", "setAudioMute", json!([{ "status": on }]), true)
    }

    pub fn set_text_form(text: &str) -> Self {
        Self::new("appControl", "setTextForm", json!([text]), true)
    }

    pub fn application_list() -> Self {
        Self::new("appControl", "getApplicationList", json!([]), true)
    }

    pub fn set_active_app(uri: &str) -> Self {
        Self::new("appControl", "setActiveApp", json!([{ "uri": uri }]), true)
    }

    pub fn external_inputs() -> Self {
        Self::new("avContent", "getCurrentExternalInputsStatus", json!([]), false)
    }

    pub fn set_play_content(uri: &str) -> Self {
        Self::new("avContent", "setPlayContent", json!([{ "uri": uri }]), true)
    }

    pub fn requirement(&self) -> (&'static str, &'static str) {
        (self.service, self.method)
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Answer {
    Ok,
    Error(i64),
    Malformed,
}

pub fn read_answer(bytes: &[u8], id: u32) -> (Answer, Vec<Value>) {
    if bytes.len() > MAX_ANSWER_BYTES {
        return (Answer::Malformed, Vec::new());
    }
    let Ok(value) = serde_json::from_slice::<Value>(bytes) else {
        return (Answer::Malformed, Vec::new());
    };
    if value.get("id").and_then(Value::as_u64) != Some(u64::from(id)) {
        return (Answer::Malformed, Vec::new());
    }
    if let Some(error) = value.get("error") {
        let code = error.get(0).and_then(Value::as_i64);
        return code.map_or((Answer::Malformed, Vec::new()), |code| {
            (Answer::Error(code), Vec::new())
        });
    }
    match value.get("result").and_then(Value::as_array) {
        Some(result) => (Answer::Ok, result.clone()),
        None => (Answer::Malformed, Vec::new()),
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum Failure {
    Unreachable,
    ControlDisabled,
    WrongSecret,
    Unsupported,
    Busy,
    NoTextField,
    LaunchFailed,
    LaunchRequested,
    Asleep,
    Timeout,
    Rejected,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Stage {
    Pairing,
    Paired,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Call {
    General,
    Text,
    Power,
}

pub fn http_failure(status: u16, stage: Stage) -> Option<Failure> {
    match status {
        200..=299 => None,
        401 => Some(match stage {
            Stage::Pairing => Failure::WrongSecret,
            Stage::Paired => Failure::ControlDisabled,
        }),
        403 => Some(Failure::ControlDisabled),
        404 | 501 => Some(Failure::Unsupported),
        503 => Some(Failure::Busy),
        _ => Some(Failure::Rejected),
    }
}

pub fn error_failure(code: i64, stage: Stage, call: Call) -> Failure {
    match code {
        401 => match stage {
            Stage::Pairing => Failure::WrongSecret,
            Stage::Paired => Failure::ControlDisabled,
        },
        403 => Failure::ControlDisabled,
        12 | 14 | 15 | 40800 => Failure::Unsupported,
        40003 | 41400 => Failure::Busy,
        41401 => Failure::LaunchFailed,
        41402 => Failure::LaunchRequested,
        7 => match call {
            Call::Text => Failure::NoTextField,
            Call::Power => Failure::Asleep,
            Call::General => Failure::Rejected,
        },
        40005 => Failure::Asleep,
        2 => Failure::Timeout,
        _ => Failure::Rejected,
    }
}

pub fn model_name(result: &[Value]) -> Option<String> {
    let name = result.first()?.get("modelName")?.as_str()?.trim();
    (!name.is_empty()).then(|| name.chars().take(60).collect())
}

pub fn hardware_address(result: &[Value]) -> Option<String> {
    result.first()?.get("macAddr")?.as_str().map(str::to_owned)
}

pub fn is_active(result: &[Value]) -> Option<bool> {
    match result.first()?.get("status")?.as_str()? {
        "active" => Some(true),
        "standby" => Some(false),
        _ => None,
    }
}

pub fn is_muted(result: &[Value]) -> Option<bool> {
    let entries = result.first()?.as_array()?;
    let speaker = entries
        .iter()
        .find(|entry| entry.get("target").and_then(Value::as_str) == Some("speaker"))
        .or_else(|| entries.first())?;
    speaker.get("mute")?.as_bool()
}

pub fn supported_methods(result: &[Value]) -> Vec<(String, String)> {
    let mut methods = Vec::new();
    let Some(services) = result.first().and_then(Value::as_array) else {
        return methods;
    };
    for service in services.iter().take(64) {
        let Some(name) = service.get("service").and_then(Value::as_str) else {
            continue;
        };
        let apis = service
            .get("apis")
            .and_then(Value::as_array)
            .map_or(&[][..], Vec::as_slice);
        for api in apis.iter().take(256) {
            let declares_v1 = api.get("versions").and_then(Value::as_array).is_some_and(|versions| {
                versions
                    .iter()
                    .any(|v| v.get("version").and_then(Value::as_str) == Some("1.0"))
            });
            if let (Some(method), true) = (api.get("name").and_then(Value::as_str), declares_v1) {
                methods.push((name.to_owned(), method.to_owned()));
            }
        }
    }
    methods
}

pub const MAX_LISTED: usize = 256;
pub const MAX_LISTED_TEXT_CHARS: usize = 512;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Listed {
    pub name: String,
    pub uri: String,
}

fn bounded(value: Option<&Value>) -> Option<String> {
    let text = value?.as_str()?.trim();
    (!text.is_empty() && text.chars().count() <= MAX_LISTED_TEXT_CHARS && !text.chars().any(char::is_control))
        .then(|| text.to_owned())
}

fn listed(result: &[Value], name_of: impl Fn(&Value) -> Option<String>) -> Vec<Listed> {
    let Some(entries) = result.first().and_then(Value::as_array) else {
        return Vec::new();
    };
    entries
        .iter()
        .take(MAX_LISTED)
        .filter_map(|entry| {
            Some(Listed {
                name: name_of(entry)?,
                uri: bounded(entry.get("uri"))?,
            })
        })
        .collect()
}

pub fn applications(result: &[Value]) -> Vec<Listed> {
    listed(result, |entry| bounded(entry.get("title")))
}

pub fn inputs(result: &[Value]) -> Vec<Listed> {
    listed(result, |entry| {
        bounded(entry.get("label")).or_else(|| bounded(entry.get("title")))
    })
}

pub const MAGIC_PACKET_BYTES: usize = 102;

pub fn magic_packet(hardware_address: &str) -> Option<[u8; MAGIC_PACKET_BYTES]> {
    let parts: Vec<&str> = hardware_address.split([':', '-']).collect();
    if parts.len() != 6 {
        return None;
    }
    let mut mac = [0u8; 6];
    for (byte, part) in mac.iter_mut().zip(&parts) {
        if part.len() != 2 {
            return None;
        }
        *byte = u8::from_str_radix(part, 16).ok()?;
    }
    let mut packet = [0xFFu8; MAGIC_PACKET_BYTES];
    for chunk in packet[6..].as_chunks_mut::<6>().0 {
        *chunk = mac;
    }
    Some(packet)
}

pub fn button_codes(result: &[Value]) -> BTreeMap<String, String> {
    let mut codes = BTreeMap::new();
    let Some(buttons) = result.get(1).and_then(Value::as_array) else {
        return codes;
    };
    for button in buttons.iter().take(512) {
        if let (Some(name), Some(value)) = (
            button.get("name").and_then(Value::as_str),
            button.get("value").and_then(Value::as_str),
        ) && valid_code(value)
            && name.len() <= 64
        {
            codes.insert(name.to_owned(), value.to_owned());
        }
    }
    codes
}

fn valid_code(code: &str) -> bool {
    !code.is_empty()
        && code.len() <= MAX_CODE_CHARS
        && code
            .chars()
            .all(|c| c.is_ascii_alphanumeric() || matches!(c, '+' | '/' | '='))
}

pub fn ircc_button_names(key: Key) -> &'static [&'static str] {
    match key {
        Key::Up => &["Up"],
        Key::Down => &["Down"],
        Key::Left => &["Left"],
        Key::Right => &["Right"],
        Key::Select => &["Confirm"],
        Key::Back => &["Return", "Back"],
        Key::Home => &["Home"],
        Key::Play => &["Play"],
        Key::Pause => &["Pause"],
        _ => &[],
    }
}

pub fn repeats_on_hold(key: Key) -> bool {
    matches!(
        key,
        Key::Up | Key::Down | Key::Left | Key::Right | Key::VolumeUp | Key::VolumeDown
    )
}

pub fn ircc_body(argument: &str, code: &str) -> Option<Vec<u8>> {
    (valid_argument_name(argument) && valid_code(code)).then(|| {
        format!(
            "<?xml version=\"1.0\"?>\
             <s:Envelope xmlns:s=\"http://schemas.xmlsoap.org/soap/envelope/\" \
             s:encodingStyle=\"http://schemas.xmlsoap.org/soap/encoding/\">\
             <s:Body><u:{IRCC_ACTION} xmlns:u=\"{IRCC_SERVICE_TYPE}\">\
             <{argument}>{code}</{argument}>\
             </u:{IRCC_ACTION}></s:Body></s:Envelope>"
        )
        .into_bytes()
    })
}

pub fn ircc_soap_action() -> String {
    format!("\"{IRCC_SERVICE_TYPE}#{IRCC_ACTION}\"")
}
