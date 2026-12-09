use std::time::Duration;

use serde_json::{Map, Value};

use crate::key::Key;
use crate::pronto::{self, Parsed, ProntoRaw};

pub const FILE_FORMAT: &str = "brick-remote-ircodes";
pub const FILE_SCHEMA_VERSION: u32 = 1;
pub const MAX_FILE_BYTES: usize = 1024 * 1024;
pub const MAX_CODES: usize = 256;
pub const MAX_RAW_DURATIONS: usize = 512;
pub const MAX_RAW_DURATION_US: u32 = 100_000;
pub const MAX_PATTERN_US: u64 = 2_000_000;
pub const MIN_RAW_CARRIER_HZ: u32 = 20_000;
pub const MAX_RAW_CARRIER_HZ: u32 = 60_000;
pub const RAW_GAP: Duration = Duration::from_millis(40);
pub const DEVICE_KINDS: [&str; 6] = ["tv", "projector", "sound", "set-top", "media-player", "other"];

const NEC_CARRIER: u32 = 38_000;
const NEC_LEADER: [u32; 2] = [9000, 4500];
const NEC_MARK: u32 = 560;
const NEC_ZERO_SPACE: u32 = 565;
const NEC_ONE_SPACE: u32 = 1690;
const NEC_REPEAT: [u32; 3] = [9000, 2250, 560];
const NEC_INTERVAL: Duration = Duration::from_millis(108);
const RC5_CARRIER: u32 = 36_000;
const RC5_HALF: u32 = 889;
const RC5_INTERVAL: Duration = Duration::from_micros(113_778);
const RC5_MAX_COMMAND: u8 = 63;

#[derive(Debug, Clone, PartialEq, Eq)]
#[non_exhaustive]
pub enum Protocol {
    Nec { address: u8, command: u8 },
    NecExtended { address: u16, command: u8 },
    Rc5 { address: u8, command: u8 },
    Raw { carrier_hz: u32, pattern: Vec<u32> },
    Pronto(ProntoRaw),
}

impl Protocol {
    pub fn name(&self) -> &'static str {
        match self {
            Self::Nec { .. } => "nec",
            Self::NecExtended { .. } => "nec-extended",
            Self::Rc5 { .. } => "rc5",
            Self::Raw { .. } => "raw",
            Self::Pronto(_) => "pronto",
        }
    }

    pub fn carrier_hz(&self) -> u32 {
        match self {
            Self::Nec { .. } | Self::NecExtended { .. } => NEC_CARRIER,
            Self::Rc5 { .. } => RC5_CARRIER,
            Self::Raw { carrier_hz, .. } => *carrier_hz,
            Self::Pronto(code) => code.carrier_hz(),
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Frame {
    pub carrier_hz: u32,
    pub pattern: Vec<u32>,
}

impl Frame {
    pub fn total_us(&self) -> u64 {
        self.pattern.iter().map(|&d| u64::from(d)).sum()
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum Unsendable {
    UnsupportedProtocol,
    CarrierOutOfRange,
    PatternTooLong,
    NoEmitterRanges,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct CarrierRange {
    pub min_hz: u32,
    pub max_hz: u32,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Transmission {
    pub first: Frame,
    pub repeat: Frame,
    pub after_first: Duration,
    pub interval: Duration,
}

fn nec_bits(bytes: [u8; 4]) -> Vec<u32> {
    let mut pattern = NEC_LEADER.to_vec();
    for byte in bytes {
        for bit in 0..8 {
            pattern.push(NEC_MARK);
            pattern.push(if byte >> bit & 1 == 1 {
                NEC_ONE_SPACE
            } else {
                NEC_ZERO_SPACE
            });
        }
    }
    pattern.push(NEC_MARK);
    pattern
}

fn rc5_frame(address: u8, command: u8, toggle: bool) -> Vec<u32> {
    let mut halves = Vec::with_capacity(28);
    let bits = [true, true, toggle]
        .into_iter()
        .chain((0..5).rev().map(|bit| address >> bit & 1 == 1))
        .chain((0..6).rev().map(|bit| command >> bit & 1 == 1));
    for bit in bits {
        halves.extend(if bit { [false, true] } else { [true, false] });
    }
    let mut pattern: Vec<u32> = Vec::new();
    let mut level = None;
    for half in halves.into_iter().skip_while(|on| !on) {
        if level == Some(half) {
            if let Some(last) = pattern.last_mut() {
                *last += RC5_HALF;
            }
        } else {
            pattern.push(RC5_HALF);
            level = Some(half);
        }
    }
    if level == Some(false) {
        pattern.pop();
    }
    pattern
}

pub fn transmission(protocol: &Protocol, toggle: bool) -> Result<Transmission, Unsendable> {
    let carrier_hz = protocol.carrier_hz();
    let frame = |pattern| Frame { carrier_hz, pattern };
    let result = match protocol {
        Protocol::Nec { address, command } => Transmission {
            first: frame(nec_bits([*address, !address, *command, !command])),
            repeat: frame(NEC_REPEAT.to_vec()),
            after_first: NEC_INTERVAL,
            interval: NEC_INTERVAL,
        },
        Protocol::NecExtended { address, command } => {
            let [low, high] = address.to_le_bytes();
            Transmission {
                first: frame(nec_bits([low, high, *command, !command])),
                repeat: frame(NEC_REPEAT.to_vec()),
                after_first: NEC_INTERVAL,
                interval: NEC_INTERVAL,
            }
        }
        Protocol::Rc5 { address, command } => {
            if *address > 31 || *command > RC5_MAX_COMMAND {
                return Err(Unsendable::UnsupportedProtocol);
            }
            let pattern = rc5_frame(*address, *command, toggle);
            Transmission {
                first: frame(pattern.clone()),
                repeat: frame(pattern),
                after_first: RC5_INTERVAL,
                interval: RC5_INTERVAL,
            }
        }
        Protocol::Raw { pattern, .. } => raw_transmission(frame(pattern.clone())),
        Protocol::Pronto(code) => pronto_transmission(code)?,
    };
    if result.first.total_us() >= MAX_PATTERN_US || result.repeat.total_us() >= MAX_PATTERN_US {
        return Err(Unsendable::PatternTooLong);
    }
    Ok(result)
}

fn raw_transmission(frame: Frame) -> Transmission {
    let gap = Duration::from_micros(frame.total_us()) + RAW_GAP;
    Transmission {
        first: frame.clone(),
        repeat: frame,
        after_first: gap,
        interval: gap,
    }
}

fn pronto_transmission(code: &ProntoRaw) -> Result<Transmission, Unsendable> {
    let carrier_hz = code.carrier_hz();
    if !(MIN_RAW_CARRIER_HZ..=MAX_RAW_CARRIER_HZ).contains(&carrier_hz) {
        return Err(Unsendable::CarrierOutOfRange);
    }
    let (once, repeat) = (code.once(), code.repeat());
    if once.len() > MAX_RAW_DURATIONS || repeat.len() > MAX_RAW_DURATIONS {
        return Err(Unsendable::PatternTooLong);
    }
    let frame = |pattern| Frame { carrier_hz, pattern };
    Ok(match (once.is_empty(), repeat.is_empty()) {
        (_, true) => raw_transmission(frame(once)),
        (true, false) => {
            let repeat = frame(repeat);
            let length = Duration::from_micros(repeat.total_us());
            Transmission {
                first: repeat.clone(),
                repeat,
                after_first: length,
                interval: length,
            }
        }
        (false, false) => {
            let (once, repeat) = (frame(once), frame(repeat));
            Transmission {
                after_first: Duration::from_micros(once.total_us()),
                interval: Duration::from_micros(repeat.total_us()),
                first: once,
                repeat,
            }
        }
    })
}

pub fn check(protocol: &Protocol, ranges: &[CarrierRange]) -> Result<(), Unsendable> {
    if ranges.is_empty() {
        return Err(Unsendable::NoEmitterRanges);
    }
    transmission(protocol, false)?;
    let carrier = protocol.carrier_hz();
    if !ranges
        .iter()
        .any(|range| range.min_hz <= carrier && carrier <= range.max_hz)
    {
        return Err(Unsendable::CarrierOutOfRange);
    }
    Ok(())
}

fn near(actual: u32, nominal: u32) -> bool {
    let (actual, nominal) = (u64::from(actual), u64::from(nominal));
    actual * 4 >= nominal * 3 && actual * 4 <= nominal * 5
}

fn decode_nec(pattern: &[u32]) -> Option<Protocol> {
    if pattern.len() != 67 || !near(pattern[0], NEC_LEADER[0]) || !near(pattern[1], NEC_LEADER[1]) {
        return None;
    }
    let mut bytes = [0u8; 4];
    for (index, pair) in pattern[2..66].chunks(2).enumerate() {
        if !near(pair[0], NEC_MARK) {
            return None;
        }
        let one = if near(pair[1], NEC_ONE_SPACE) {
            true
        } else if near(pair[1], NEC_ZERO_SPACE) {
            false
        } else {
            return None;
        };
        bytes[index / 8] |= u8::from(one) << (index % 8);
    }
    if bytes[2] != !bytes[3] {
        return None;
    }
    Some(if bytes[0] == !bytes[1] {
        Protocol::Nec {
            address: bytes[0],
            command: bytes[2],
        }
    } else {
        Protocol::NecExtended {
            address: u16::from_le_bytes([bytes[0], bytes[1]]),
            command: bytes[2],
        }
    })
}

fn decode_rc5(pattern: &[u32]) -> Option<(Protocol, bool)> {
    let mut halves = Vec::new();
    let mut on = true;
    for &duration in pattern {
        let count = if near(duration, RC5_HALF) {
            1
        } else if near(duration, RC5_HALF * 2) {
            2
        } else {
            return None;
        };
        halves.extend(std::iter::repeat_n(on, count));
        on = !on;
    }
    halves.insert(0, false);
    if halves.len() > 28 {
        return None;
    }
    halves.resize(28, false);
    let mut bits = Vec::with_capacity(14);
    for pair in halves.chunks(2) {
        match pair {
            [false, true] => bits.push(1u8),
            [true, false] => bits.push(0u8),
            _ => return None,
        }
    }
    if bits[0] != 1 || bits[1] != 1 {
        return None;
    }
    let value = |range: std::ops::Range<usize>| bits[range].iter().fold(0u8, |acc, &bit| acc << 1 | bit);
    Some((
        Protocol::Rc5 {
            address: value(3..8),
            command: value(8..14),
        },
        bits[2] == 1,
    ))
}

pub fn decode(frame: &Frame) -> Option<(Protocol, bool)> {
    let near_carrier = |nominal: u32| near(frame.carrier_hz, nominal);
    if near_carrier(NEC_CARRIER)
        && frame.carrier_hz != RC5_CARRIER
        && let Some(protocol) = decode_nec(&frame.pattern)
    {
        return Some((protocol, false));
    }
    if near_carrier(RC5_CARRIER) {
        return decode_rc5(&frame.pattern);
    }
    None
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Code {
    pub key: Key,
    pub protocol: Protocol,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CodeSetFile {
    pub schema_version: u32,
    pub name: String,
    pub device_kind: String,
    pub source: String,
    pub licence: String,
    pub codes: Vec<Code>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
#[non_exhaustive]
pub enum FileProblem {
    TooLarge,
    NotJson,
    NewerVersion(u64),
    Invalid { code: Option<usize>, field: String },
}

fn invalid(code: Option<usize>, field: &str) -> FileProblem {
    FileProblem::Invalid {
        code,
        field: field.chars().take(40).collect(),
    }
}

fn only_fields(object: &Map<String, Value>, allowed: &[&str], at: Option<usize>) -> Result<(), FileProblem> {
    match object.keys().find(|key| !allowed.contains(&key.as_str())) {
        Some(extra) => Err(invalid(at, extra)),
        None => Ok(()),
    }
}

fn text(object: &Map<String, Value>, field: &str, min: usize, max: usize) -> Result<String, FileProblem> {
    let value = object
        .get(field)
        .and_then(Value::as_str)
        .ok_or_else(|| invalid(None, field))?;
    let count = value.chars().count();
    if count < min || count > max || value.chars().any(|c| c.is_control() && c != '\n') {
        return Err(invalid(None, field));
    }
    Ok(value.to_owned())
}

fn number(object: &Map<String, Value>, field: &str, max: u64, at: Option<usize>) -> Result<u64, FileProblem> {
    object
        .get(field)
        .and_then(Value::as_u64)
        .filter(|value| *value <= max)
        .ok_or_else(|| invalid(at, field))
}

fn narrow<T: TryFrom<u64>>(value: u64, field: &str, at: Option<usize>) -> Result<T, FileProblem> {
    T::try_from(value).map_err(|_| invalid(at, field))
}

fn code(value: &Value, index: usize) -> Result<Code, FileProblem> {
    let at = Some(index);
    let object = value.as_object().ok_or_else(|| invalid(at, "codes"))?;
    let key = object
        .get("key")
        .and_then(Value::as_str)
        .and_then(Key::from_id)
        .ok_or_else(|| invalid(at, "key"))?;
    let protocol_name = object
        .get("protocol")
        .and_then(Value::as_str)
        .ok_or_else(|| invalid(at, "protocol"))?;
    let pair = |address_max: u64, command_max: u64| -> Result<(u64, u64), FileProblem> {
        only_fields(object, &["key", "protocol", "address", "command"], at)?;
        Ok((
            number(object, "address", address_max, at)?,
            number(object, "command", command_max, at)?,
        ))
    };
    let protocol = match protocol_name {
        "nec" => {
            let (address, command) = pair(255, 255)?;
            Protocol::Nec {
                address: narrow(address, "address", at)?,
                command: narrow(command, "command", at)?,
            }
        }
        "nec-extended" => {
            let (address, command) = pair(65_535, 255)?;
            Protocol::NecExtended {
                address: narrow(address, "address", at)?,
                command: narrow(command, "command", at)?,
            }
        }
        "rc5" => {
            let (address, command) = pair(31, 127)?;
            Protocol::Rc5 {
                address: narrow(address, "address", at)?,
                command: narrow(command, "command", at)?,
            }
        }
        "raw" => {
            only_fields(object, &["key", "protocol", "carrier_hz", "pattern"], at)?;
            let carrier_hz = number(object, "carrier_hz", 60_000, at)?;
            if carrier_hz < 20_000 {
                return Err(invalid(at, "carrier_hz"));
            }
            let pattern = object
                .get("pattern")
                .and_then(Value::as_array)
                .filter(|items| !items.is_empty() && items.len() <= MAX_RAW_DURATIONS)
                .ok_or_else(|| invalid(at, "pattern"))?
                .iter()
                .map(|item| {
                    item.as_u64()
                        .filter(|d| (1..=u64::from(MAX_RAW_DURATION_US)).contains(d))
                        .and_then(|d| u32::try_from(d).ok())
                        .ok_or_else(|| invalid(at, "pattern"))
                })
                .collect::<Result<Vec<_>, _>>()?;
            if pattern.iter().map(|&d| u64::from(d)).sum::<u64>() >= MAX_PATTERN_US {
                return Err(invalid(at, "pattern"));
            }
            Protocol::Raw {
                carrier_hz: narrow(carrier_hz, "carrier_hz", at)?,
                pattern,
            }
        }
        "pronto" => {
            only_fields(object, &["key", "protocol", "pronto"], at)?;
            let text = object
                .get("pronto")
                .and_then(Value::as_str)
                .ok_or_else(|| invalid(at, "pronto"))?;
            match pronto::parse(text).map_err(|_| invalid(at, "pronto"))? {
                Parsed::Raw(code) => {
                    pronto_transmission(&code).map_err(|_| invalid(at, "pronto"))?;
                    Protocol::Pronto(code)
                }
                Parsed::Rc5 { address, command } => Protocol::Rc5 { address, command },
            }
        }
        _ => return Err(invalid(at, "protocol")),
    };
    Ok(Code { key, protocol })
}

pub fn parse_code_set(bytes: &[u8]) -> Result<CodeSetFile, FileProblem> {
    if bytes.len() > MAX_FILE_BYTES {
        return Err(FileProblem::TooLarge);
    }
    let value: Value = serde_json::from_slice(bytes).map_err(|_| FileProblem::NotJson)?;
    let object = value.as_object().ok_or(FileProblem::NotJson)?;
    if object.get("format").and_then(Value::as_str) != Some(FILE_FORMAT) {
        return Err(invalid(None, "format"));
    }
    let version = object
        .get("schema_version")
        .and_then(Value::as_u64)
        .filter(|version| *version >= 1)
        .ok_or_else(|| invalid(None, "schema_version"))?;
    if version > u64::from(FILE_SCHEMA_VERSION) {
        return Err(FileProblem::NewerVersion(version));
    }
    only_fields(
        object,
        &[
            "format",
            "schema_version",
            "name",
            "device_kind",
            "source",
            "licence",
            "codes",
        ],
        None,
    )?;
    let device_kind = text(object, "device_kind", 1, 40)?;
    if !DEVICE_KINDS.contains(&device_kind.as_str()) {
        return Err(invalid(None, "device_kind"));
    }
    let entries = object
        .get("codes")
        .and_then(Value::as_array)
        .filter(|codes| !codes.is_empty() && codes.len() <= MAX_CODES)
        .ok_or_else(|| invalid(None, "codes"))?;
    let mut codes: Vec<Code> = Vec::with_capacity(entries.len());
    for (index, entry) in entries.iter().enumerate() {
        let parsed = code(entry, index)?;
        if codes.iter().any(|known| known.key == parsed.key) {
            return Err(invalid(Some(index), "key"));
        }
        codes.push(parsed);
    }
    Ok(CodeSetFile {
        schema_version: FILE_SCHEMA_VERSION,
        name: text(object, "name", 1, 60)?,
        device_kind,
        source: text(object, "source", 0, 500)?,
        licence: text(object, "licence", 0, 200)?,
        codes,
    })
}

fn code_json(code: &Code) -> Value {
    let mut object = Map::new();
    object.insert("key".into(), code.key.id().into());
    object.insert("protocol".into(), code.protocol.name().into());
    match &code.protocol {
        Protocol::Nec { address, command } | Protocol::Rc5 { address, command } => {
            object.insert("address".into(), (*address).into());
            object.insert("command".into(), (*command).into());
        }
        Protocol::NecExtended { address, command } => {
            object.insert("address".into(), (*address).into());
            object.insert("command".into(), (*command).into());
        }
        Protocol::Raw { carrier_hz, pattern } => {
            object.insert("carrier_hz".into(), (*carrier_hz).into());
            object.insert("pattern".into(), pattern.clone().into());
        }
        Protocol::Pronto(code) => {
            object.insert("pronto".into(), code.text().into());
        }
    }
    Value::Object(object)
}

pub fn write_code_set(file: &CodeSetFile) -> Vec<u8> {
    let mut object = Map::new();
    object.insert("format".into(), FILE_FORMAT.into());
    object.insert("schema_version".into(), FILE_SCHEMA_VERSION.into());
    object.insert("name".into(), file.name.clone().into());
    object.insert("device_kind".into(), file.device_kind.clone().into());
    object.insert("source".into(), file.source.clone().into());
    object.insert("licence".into(), file.licence.clone().into());
    object.insert("codes".into(), file.codes.iter().map(code_json).collect());
    serde_json::to_vec_pretty(&Value::Object(object)).unwrap_or_default()
}
