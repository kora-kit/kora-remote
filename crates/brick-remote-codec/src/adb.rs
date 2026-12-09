use crate::key::Key;

pub const VERSION: u32 = 0x0100_0000;
pub const MAX_DEVICE_VERSION: u32 = 0x01FF_FFFF;
pub const MAX_PAYLOAD: u32 = 262_144;
pub const MAX_PAYLOAD_BEFORE_CONNECT: usize = 4096;
pub const HEADER_BYTES: usize = 24;
pub const AUTH_TOKEN: u32 = 1;
pub const AUTH_SIGNATURE: u32 = 2;
pub const AUTH_PUBLIC_KEY: u32 = 3;
pub const TOKEN_BYTES: usize = 20;
pub const MODULUS_BYTES: usize = 256;
pub const KEY_RECORD_BYTES: usize = 524;
pub const KEY_COMMENT: &str = "brick@remote";
pub const HOST_IDENTITY: &[u8] = b"host::";
pub const DEFAULT_PORT: u16 = 5555;
pub const MIN_PORT: u16 = 5555;
pub const MAX_PORT: u16 = 5585;
pub const MAX_APPS: usize = 500;
pub const MAX_TEXT_CHUNK: usize = 200;
pub const APP_LIST_COMMAND: &str = "cmd package query-activities --components -a android.intent.action.MAIN -c android.intent.category.LEANBACK_LAUNCHER";

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum Kind {
    Connect,
    Auth,
    Open,
    Ready,
    Write,
    Close,
    StartTls,
}

impl Kind {
    pub const ALL: [Self; 7] = [
        Self::Connect,
        Self::Auth,
        Self::Open,
        Self::Ready,
        Self::Write,
        Self::Close,
        Self::StartTls,
    ];

    pub fn word(self) -> u32 {
        let letters = match self {
            Self::Connect => b"CNXN",
            Self::Auth => b"AUTH",
            Self::Open => b"OPEN",
            Self::Ready => b"OKAY",
            Self::Write => b"WRTE",
            Self::Close => b"CLSE",
            Self::StartTls => b"STLS",
        };
        u32::from_le_bytes(*letters)
    }

    pub fn from_word(word: u32) -> Option<Self> {
        Self::ALL.into_iter().find(|kind| kind.word() == word)
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Header {
    pub kind: Kind,
    pub arg0: u32,
    pub arg1: u32,
    pub length: u32,
    pub checksum: u32,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum ProtocolError {
    BadCheckWord,
    UnknownCommand,
    TooLarge,
    BadChecksum,
}

pub fn checksum(payload: &[u8]) -> u32 {
    let mut crc = u32::MAX;
    for &byte in payload {
        crc ^= u32::from(byte);
        for _ in 0..8 {
            let mask = (crc & 1).wrapping_neg();
            crc = (crc >> 1) ^ (0xEDB8_8320 & mask);
        }
    }
    !crc
}

pub fn encode(kind: Kind, arg0: u32, arg1: u32, payload: &[u8]) -> Vec<u8> {
    let word = kind.word();
    let length = u32::try_from(payload.len()).unwrap_or(u32::MAX);
    let mut message = Vec::with_capacity(HEADER_BYTES + payload.len());
    for value in [word, arg0, arg1, length, checksum(payload), !word] {
        message.extend_from_slice(&value.to_le_bytes());
    }
    message.extend_from_slice(payload);
    message
}

pub fn read_header(bytes: &[u8; HEADER_BYTES], max_payload: u32) -> Result<Header, ProtocolError> {
    let word = |index: usize| {
        let mut four = [0; 4];
        four.copy_from_slice(&bytes[index * 4..index * 4 + 4]);
        u32::from_le_bytes(four)
    };
    if word(5) != !word(0) {
        return Err(ProtocolError::BadCheckWord);
    }
    let kind = Kind::from_word(word(0)).ok_or(ProtocolError::UnknownCommand)?;
    let length = word(3);
    if length > max_payload {
        return Err(ProtocolError::TooLarge);
    }
    Ok(Header {
        kind,
        arg0: word(1),
        arg1: word(2),
        length,
        checksum: word(4),
    })
}

pub fn check_payload(header: &Header, payload: &[u8]) -> Result<(), ProtocolError> {
    if usize::try_from(header.length).ok() != Some(payload.len()) {
        return Err(ProtocolError::TooLarge);
    }
    if header.checksum != 0 && header.checksum != checksum(payload) {
        return Err(ProtocolError::BadChecksum);
    }
    Ok(())
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct DeviceIdentity {
    pub kind: String,
    pub serial: String,
}

pub fn read_identity(payload: &[u8]) -> Option<DeviceIdentity> {
    let text = std::str::from_utf8(payload).ok()?.trim_end_matches('\0');
    let mut parts = text.splitn(3, ':');
    let kind = parts.next()?;
    let serial = parts.next()?;
    parts.next()?;
    Some(DeviceIdentity {
        kind: kind.to_owned(),
        serial: serial.to_owned(),
    })
}

pub fn supported_device(version: u32, max_payload: u32) -> bool {
    (VERSION..=MAX_DEVICE_VERSION).contains(&version) && max_payload >= MAX_PAYLOAD_BEFORE_CONNECT as u32
}

fn words_le(bytes_be: &[u8; MODULUS_BYTES]) -> [u32; 64] {
    let mut words = [0u32; 64];
    for (index, word) in words.iter_mut().enumerate() {
        let end = MODULUS_BYTES - index * 4;
        let mut four = [0; 4];
        four.copy_from_slice(&bytes_be[end - 4..end]);
        *word = u32::from_be_bytes(four);
    }
    words
}

fn at_least(a: &[u32; 64], carry: bool, n: &[u32; 64]) -> bool {
    if carry {
        return true;
    }
    for index in (0..64).rev() {
        if a[index] != n[index] {
            return a[index] > n[index];
        }
    }
    true
}

fn subtract(a: &mut [u32; 64], n: &[u32; 64]) {
    let mut borrow = 0u64;
    for index in 0..64 {
        let value = u64::from(a[index])
            .wrapping_sub(u64::from(n[index]))
            .wrapping_sub(borrow);
        a[index] = value as u32;
        borrow = (value >> 63) & 1;
    }
}

fn r_squared(n: &[u32; 64]) -> [u32; 64] {
    let mut x = [0u32; 64];
    x[0] = 1;
    for _ in 0..4096 {
        let mut carry = 0u32;
        for word in &mut x {
            let next = *word >> 31;
            *word = (*word << 1) | carry;
            carry = next;
        }
        if at_least(&x, carry == 1, n) {
            subtract(&mut x, n);
        }
    }
    x
}

fn n0_inverse(n0: u32) -> u32 {
    let mut inverse = 1u32;
    for _ in 0..5 {
        inverse = inverse.wrapping_mul(2u32.wrapping_sub(n0.wrapping_mul(inverse)));
    }
    inverse.wrapping_neg()
}

pub fn key_record(modulus_be: &[u8; MODULUS_BYTES], exponent: u32) -> Option<[u8; KEY_RECORD_BYTES]> {
    let n = words_le(modulus_be);
    if n[0] & 1 == 0 || n[63] == 0 {
        return None;
    }
    let mut record = [0u8; KEY_RECORD_BYTES];
    record[0..4].copy_from_slice(&64u32.to_le_bytes());
    record[4..8].copy_from_slice(&n0_inverse(n[0]).to_le_bytes());
    for (index, word) in n.iter().enumerate() {
        record[8 + index * 4..12 + index * 4].copy_from_slice(&word.to_le_bytes());
    }
    for (index, word) in r_squared(&n).iter().enumerate() {
        record[264 + index * 4..268 + index * 4].copy_from_slice(&word.to_le_bytes());
    }
    record[520..524].copy_from_slice(&exponent.to_le_bytes());
    Some(record)
}

const BASE64: &[u8; 64] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

pub fn base64(bytes: &[u8]) -> String {
    let mut text = String::with_capacity(bytes.len().div_ceil(3) * 4);
    for chunk in bytes.chunks(3) {
        let b = [chunk[0], *chunk.get(1).unwrap_or(&0), *chunk.get(2).unwrap_or(&0)];
        let group = (u32::from(b[0]) << 16) | (u32::from(b[1]) << 8) | u32::from(b[2]);
        for index in 0..4 {
            if index <= chunk.len() {
                text.push(char::from(BASE64[((group >> (18 - 6 * index)) & 63) as usize]));
            } else {
                text.push('=');
            }
        }
    }
    text
}

pub fn public_key_text(record: &[u8; KEY_RECORD_BYTES]) -> String {
    format!("{} {KEY_COMMENT}", base64(record))
}

pub fn public_key_payload(record: &[u8; KEY_RECORD_BYTES]) -> Vec<u8> {
    let mut payload = public_key_text(record).into_bytes();
    payload.push(0);
    payload
}

pub fn shell(command: &str) -> Vec<u8> {
    let mut service = format!("shell:{command}").into_bytes();
    service.push(0);
    service
}

pub fn key_code(key: Key) -> u16 {
    match key {
        Key::Up => 19,
        Key::Down => 20,
        Key::Left => 21,
        Key::Right => 22,
        Key::Select => 23,
        Key::Back => 4,
        Key::Home => 3,
        Key::Menu => 82,
        Key::VolumeUp => 24,
        Key::VolumeDown => 25,
        Key::Mute => 164,
        Key::PowerToggle => 26,
        Key::PowerOff => 223,
        Key::PowerOn => 224,
        Key::Captions => 175,
        Key::PlayPause => 85,
        Key::Play => 126,
        Key::Pause => 127,
        Key::Stop => 86,
        Key::Rewind => 89,
        Key::FastForward => 90,
        Key::Previous => 88,
        Key::Next => 87,
        Key::ChannelUp => 166,
        Key::ChannelDown => 167,
        Key::Digit0 => 7,
        Key::Digit1 => 8,
        Key::Digit2 => 9,
        Key::Digit3 => 10,
        Key::Digit4 => 11,
        Key::Digit5 => 12,
        Key::Digit6 => 13,
        Key::Digit7 => 14,
        Key::Digit8 => 15,
        Key::Digit9 => 16,
        Key::Red => 183,
        Key::Green => 184,
        Key::Yellow => 185,
        Key::Blue => 186,
        Key::Info => 165,
        Key::Input => 178,
    }
}

pub fn key_command(key: Key) -> String {
    format!("input keyevent {}", key_code(key))
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum TextProblem {
    Empty,
    UnsupportedCharacter,
}

pub fn text_commands(text: &str) -> Result<Vec<String>, TextProblem> {
    if text.is_empty() {
        return Err(TextProblem::Empty);
    }
    if !text.chars().all(|c| matches!(c, ' '..='~') && c != '\'' && c != '%') {
        return Err(TextProblem::UnsupportedCharacter);
    }
    let characters: Vec<char> = text.chars().collect();
    Ok(characters
        .chunks(MAX_TEXT_CHUNK)
        .map(|chunk| {
            let escaped: String = chunk
                .iter()
                .map(|&c| if c == ' ' { "%s".to_owned() } else { c.to_string() })
                .collect();
            format!("input text '{escaped}'")
        })
        .collect())
}

pub fn valid_component(component: &str) -> bool {
    let Some((package, activity)) = component.split_once('/') else {
        return false;
    };
    let package_ok = !package.is_empty()
        && package
            .bytes()
            .all(|b| b.is_ascii_alphanumeric() || b == b'_' || b == b'.');
    let activity_ok = !activity.is_empty()
        && activity
            .bytes()
            .all(|b| b.is_ascii_alphanumeric() || b == b'_' || b == b'.' || b == b'$');
    package_ok && activity_ok
}

pub fn launch_command(component: &str) -> Option<String> {
    valid_component(component).then(|| format!("am start -a android.intent.action.MAIN -n {component}"))
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum AppList {
    Apps(Vec<String>),
    Unsupported,
}

pub fn read_app_list(output: &[u8]) -> AppList {
    let text = String::from_utf8_lossy(output);
    let mut apps: Vec<String> = Vec::new();
    for line in text.lines().map(str::trim) {
        if valid_component(line) && !apps.iter().any(|app| app == line) {
            apps.push(line.to_owned());
            if apps.len() == MAX_APPS {
                break;
            }
        }
    }
    if apps.is_empty() && !text.trim().is_empty() {
        return AppList::Unsupported;
    }
    AppList::Apps(apps)
}
