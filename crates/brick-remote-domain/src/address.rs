use std::net::Ipv4Addr;

pub const MAX_HOST_NAME_CHARS: usize = 253;
const MAX_LABEL_CHARS: usize = 63;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AddressRejection {
    Malformed,
    NotLocal,
}

pub fn normalize_local_address(input: &str) -> Result<String, AddressRejection> {
    let trimmed = input.trim();
    if trimmed.is_empty() || trimmed.len() > MAX_HOST_NAME_CHARS {
        return Err(AddressRejection::Malformed);
    }
    if let Ok(ip) = trimmed.parse::<Ipv4Addr>() {
        return if is_local(ip) {
            Ok(ip.to_string())
        } else {
            Err(AddressRejection::NotLocal)
        };
    }
    if trimmed.chars().all(|c| c.is_ascii_digit() || c == '.') {
        return Err(AddressRejection::Malformed);
    }
    let host = trimmed.strip_suffix('.').unwrap_or(trimmed).to_ascii_lowercase();
    let labels: Vec<&str> = host.split('.').collect();
    if !labels.iter().all(|label| valid_label(label)) {
        return Err(AddressRejection::Malformed);
    }
    match labels.as_slice() {
        [_] => Ok(host),
        [.., "local"] => Ok(host),
        _ => Err(AddressRejection::NotLocal),
    }
}

fn is_local(ip: Ipv4Addr) -> bool {
    ip.is_private() || ip.is_link_local() || ip.is_loopback()
}

fn valid_label(label: &str) -> bool {
    !label.is_empty()
        && label.len() <= MAX_LABEL_CHARS
        && !label.starts_with('-')
        && !label.ends_with('-')
        && label.chars().all(|c| c.is_ascii_alphanumeric() || c == '-')
}

pub fn normalize_hardware_address(input: &str) -> Option<String> {
    let parts: Vec<&str> = input.trim().split([':', '-']).collect();
    let valid = parts.len() == 6
        && parts
            .iter()
            .all(|p| p.len() == 2 && p.chars().all(|c| c.is_ascii_hexdigit()));
    valid.then(|| parts.join(":").to_ascii_uppercase())
}
