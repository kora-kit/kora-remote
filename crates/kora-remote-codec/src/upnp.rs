use roxmltree::{Document, Node, ParsingOptions};

use crate::url::HttpUrl;

pub const MAX_DESCRIPTION_BYTES: usize = 64 * 1024;
pub const MAX_SEARCH_ANSWER_BYTES: usize = 8 * 1024;
const MAX_NAME_CHARS: usize = 64;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum DescriptionError {
    TooLarge,
    Malformed,
    ServiceMissing,
    ActionMissing,
    UnexpectedArguments,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ServiceEntry {
    pub service_type: String,
    pub scpd_url: HttpUrl,
    pub control_url: HttpUrl,
}

fn parse(bytes: &[u8]) -> Result<Document<'_>, DescriptionError> {
    if bytes.len() > MAX_DESCRIPTION_BYTES {
        return Err(DescriptionError::TooLarge);
    }
    let text = std::str::from_utf8(bytes).map_err(|_| DescriptionError::Malformed)?;
    let options = ParsingOptions {
        allow_dtd: false,
        nodes_limit: 4096,
        ..ParsingOptions::default()
    };
    Document::parse_with_options(text, options).map_err(|_| DescriptionError::Malformed)
}

fn child_text<'a>(node: Node<'a, '_>, name: &str) -> Option<&'a str> {
    node.children()
        .find(|child| child.is_element() && child.tag_name().name() == name)
        .and_then(|child| child.text())
        .map(str::trim)
}

pub fn find_service(
    description: &[u8],
    location: &HttpUrl,
    service_type: &str,
) -> Result<ServiceEntry, DescriptionError> {
    let document = parse(description)?;
    let root = document.root_element();
    if root.tag_name().name() != "root" {
        return Err(DescriptionError::Malformed);
    }
    let base = child_text(root, "URLBase")
        .and_then(HttpUrl::parse)
        .unwrap_or_else(|| location.clone());
    root.descendants()
        .filter(|node| node.is_element() && node.tag_name().name() == "service")
        .find(|service| child_text(*service, "serviceType") == Some(service_type))
        .ok_or(DescriptionError::ServiceMissing)
        .and_then(|service| {
            let resolve = |name: &str| {
                child_text(service, name)
                    .and_then(|reference| base.resolve(reference))
                    .ok_or(DescriptionError::Malformed)
            };
            Ok(ServiceEntry {
                service_type: service_type.to_owned(),
                scpd_url: resolve("SCPDURL")?,
                control_url: resolve("controlURL")?,
            })
        })
}

pub fn single_in_argument(scpd: &[u8], action: &str) -> Result<String, DescriptionError> {
    let document = parse(scpd)?;
    let root = document.root_element();
    if root.tag_name().name() != "scpd" {
        return Err(DescriptionError::Malformed);
    }
    let action_node = root
        .descendants()
        .filter(|node| node.is_element() && node.tag_name().name() == "action")
        .find(|node| child_text(*node, "name") == Some(action))
        .ok_or(DescriptionError::ActionMissing)?;
    let inputs: Vec<&str> = action_node
        .descendants()
        .filter(|node| node.is_element() && node.tag_name().name() == "argument")
        .filter(|argument| child_text(*argument, "direction") == Some("in"))
        .filter_map(|argument| child_text(argument, "name"))
        .collect();
    match inputs.as_slice() {
        [name] if valid_argument_name(name) => Ok((*name).to_owned()),
        _ => Err(DescriptionError::UnexpectedArguments),
    }
}

pub fn valid_argument_name(name: &str) -> bool {
    let mut chars = name.chars();
    let first_ok = chars.next().is_some_and(|c| c.is_ascii_alphanumeric() || c == '_');
    first_ok
        && name.chars().count() <= MAX_NAME_CHARS
        && chars.all(|c| c.is_ascii_alphanumeric() || c == '_' || c == '.')
        && !name.get(..3).is_some_and(|head| head.eq_ignore_ascii_case("xml"))
}

pub const SSDP_GROUP: &str = "239.255.255.250:1900";
pub const ROOT_DEVICE: &str = "upnp:rootdevice";
pub const MAX_FRIENDLY_NAME_CHARS: usize = 60;

pub fn multicast_search(search_target: &str, mx: u8) -> Vec<u8> {
    format!(
        "M-SEARCH * HTTP/1.1\r\nHOST: {SSDP_GROUP}\r\nMAN: \"ssdp:discover\"\r\nMX: {mx}\r\nST: {search_target}\r\n\r\n"
    )
    .into_bytes()
}

pub fn device_uuid(usn: &str) -> Option<String> {
    let head = usn.split("::").next()?.trim();
    let uuid = head.strip_prefix("uuid:")?.trim();
    (!uuid.is_empty() && uuid.len() <= 128 && uuid.chars().all(|c| c.is_ascii_alphanumeric() || c == '-'))
        .then(|| uuid.to_ascii_lowercase())
}

#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct DeviceInfo {
    pub friendly_name: Option<String>,
    pub manufacturer: Option<String>,
    pub model_name: Option<String>,
    pub service_types: Vec<String>,
}

fn shown(text: Option<&str>) -> Option<String> {
    let text = text?.trim();
    (!text.is_empty() && !text.chars().any(char::is_control))
        .then(|| text.chars().take(MAX_FRIENDLY_NAME_CHARS).collect())
}

pub fn describe(description: &[u8]) -> Result<DeviceInfo, DescriptionError> {
    let document = parse(description)?;
    let root = document.root_element();
    if root.tag_name().name() != "root" {
        return Err(DescriptionError::Malformed);
    }
    let device = root
        .children()
        .find(|child| child.is_element() && child.tag_name().name() == "device")
        .ok_or(DescriptionError::Malformed)?;
    Ok(DeviceInfo {
        friendly_name: shown(child_text(device, "friendlyName")),
        manufacturer: shown(child_text(device, "manufacturer")),
        model_name: shown(child_text(device, "modelName")),
        service_types: root
            .descendants()
            .filter(|node| node.is_element() && node.tag_name().name() == "service")
            .filter_map(|service| child_text(service, "serviceType").map(str::to_owned))
            .take(64)
            .collect(),
    })
}

pub fn unicast_search(host: &str, port: u16, search_target: &str) -> Vec<u8> {
    format!("M-SEARCH * HTTP/1.1\r\nHOST: {host}:{port}\r\nMAN: \"ssdp:discover\"\r\nST: {search_target}\r\n\r\n")
        .into_bytes()
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SearchAnswer {
    pub location: HttpUrl,
    pub search_target: Option<String>,
    pub usn: Option<String>,
}

pub fn parse_search_answer(bytes: &[u8]) -> Option<SearchAnswer> {
    if bytes.len() > MAX_SEARCH_ANSWER_BYTES {
        return None;
    }
    let text = std::str::from_utf8(bytes).ok()?;
    let mut lines = text.split("\r\n");
    let status = lines.next()?;
    let mut parts = status.split_whitespace();
    if !parts.next()?.eq_ignore_ascii_case("HTTP/1.1") || parts.next()? != "200" {
        return None;
    }
    let mut location = None;
    let mut search_target = None;
    let mut usn = None;
    for line in lines.take_while(|line| !line.is_empty()) {
        let (name, value) = line.split_once(':')?;
        let value = value.trim().to_owned();
        match name.trim().to_ascii_uppercase().as_str() {
            "LOCATION" => location = Some(value),
            "ST" => search_target = Some(value),
            "USN" => usn = Some(value),
            _ => {}
        }
    }
    Some(SearchAnswer {
        location: HttpUrl::parse(&location?)?,
        search_target,
        usn,
    })
}
