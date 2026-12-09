use std::collections::HashMap;
use std::sync::{Arc, Mutex, MutexGuard};
use std::thread;
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

use brick_engine::sql::{OptionalExtension, Transaction, params};
use brick_engine::{Command, CommandBus, CommandError, SharedStore, StorageError};
use brick_remote_codec::ir::{
    self, CarrierRange, Code, CodeSetFile, FileProblem, Frame, Protocol, Unsendable, check, transmission,
};
use brick_remote_codec::key::Key;
use brick_remote_codec::pronto::{self, Parsed, ProntoProblem};
use uuid::Uuid;

use crate::bundled::{BUNDLED_PREFIX, ListCandidates, bundled_file, candidates};
use crate::devices::{Device, Transport, valid_name};
use crate::rejection::Rejection;

pub const INFRARED_FAMILY: &str = "infrared";

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CodeView {
    pub key: Key,
    pub unsendable: Option<Unsendable>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CodeSetView {
    pub id: String,
    pub name: String,
    pub source: String,
    pub licence: String,
    pub codes: Vec<CodeView>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ImportOutcome {
    Imported(CodeSetView),
    AlreadyPresent(CodeSetView),
    TooLarge,
    NotReadable,
    NewerVersion(u64),
    Invalid { code: Option<u32>, field: String },
}

pub struct ImportCodeSet {
    pub bytes: Vec<u8>,
    pub emitter: Option<Vec<CarrierRange>>,
}

impl Command for ImportCodeSet {
    const NAME: &'static str = "remote.ircodeset.import";
    type Output = ImportOutcome;
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum NumberCode {
    Parsed {
        protocol: &'static str,
        carrier_hz: u32,
        unsendable: Option<Unsendable>,
    },
    Invalid {
        word: u32,
    },
    Unsupported,
}

pub struct ParseNumberCode {
    pub text: String,
    pub emitter: Option<Vec<CarrierRange>>,
}

impl Command for ParseNumberCode {
    const NAME: &'static str = "remote.ir.pronto_parse";
    type Output = NumberCode;
}

pub struct CreateCodeSet {
    pub name: String,
    pub device_kind: String,
    pub source: String,
    pub licence: String,
    pub codes: Vec<(String, String)>,
    pub emitter: Option<Vec<CarrierRange>>,
}

impl Command for CreateCodeSet {
    const NAME: &'static str = "remote.ircodeset.create";
    type Output = ImportOutcome;
}

pub const ENTERED_SOURCE: &str = "entered by the user";

pub struct ShowCodeSet {
    pub code_set_id: String,
    pub emitter: Vec<CarrierRange>,
}

impl Command for ShowCodeSet {
    const NAME: &'static str = "remote.ircodeset.show";
    type Output = CodeSetView;
}

pub struct ExportCodeSet {
    pub code_set_id: String,
}

impl Command for ExportCodeSet {
    const NAME: &'static str = "remote.ircodeset.export";
    type Output = Vec<u8>;
}

pub struct EncodeKey {
    pub code_set_id: String,
    pub key: String,
    pub emitter: Vec<CarrierRange>,
}

impl Command for EncodeKey {
    const NAME: &'static str = "remote.ir.encode";
    type Output = Frame;
}

pub type FrameSink = Arc<dyn Fn(Frame) + Send + Sync>;

pub struct HoldInfrared {
    pub code_set_id: String,
    pub key: String,
    pub emitter: Vec<CarrierRange>,
    pub sink: FrameSink,
}

impl Command for HoldInfrared {
    const NAME: &'static str = "remote.ir.hold";
    type Output = ();
}

pub struct ReleaseInfrared {
    pub code_set_id: String,
}

impl Command for ReleaseInfrared {
    const NAME: &'static str = "remote.ir.release";
    type Output = ();
}

pub struct AddInfraredDevice {
    pub name: String,
    pub code_set_id: String,
}

impl Command for AddInfraredDevice {
    const NAME: &'static str = "remote.device.add_infrared";
    type Output = Device;
}

fn locked<T>(mutex: &Mutex<T>) -> MutexGuard<'_, T> {
    match mutex.lock() {
        Ok(guard) => guard,
        Err(poisoned) => poisoned.into_inner(),
    }
}

type Gate = Arc<Mutex<bool>>;

#[derive(Clone, Default)]
struct Infrared {
    toggles: Arc<Mutex<HashMap<String, bool>>>,
    holds: Arc<Mutex<HashMap<String, Gate>>>,
}

impl Infrared {
    fn next_toggle(&self, code_set_id: &str) -> bool {
        let mut toggles = locked(&self.toggles);
        let toggle = toggles.entry(code_set_id.to_owned()).or_insert(true);
        *toggle = !*toggle;
        *toggle
    }

    fn start_hold(&self, code_set_id: &str) -> Gate {
        let gate = Gate::default();
        if let Some(previous) = locked(&self.holds).insert(code_set_id.to_owned(), gate.clone()) {
            *locked(&previous) = true;
        }
        gate
    }

    fn release(&self, code_set_id: &str) {
        if let Some(gate) = locked(&self.holds).remove(code_set_id) {
            *locked(&gate) = true;
        }
    }
}

pub fn register(bus: &mut CommandBus, store: &SharedStore, hold_cap: Duration) -> Result<(), CommandError> {
    let infrared = Infrared::default();
    let s = store.clone();
    bus.register(move |command: ImportCodeSet| import(&s, command))?;
    let s = store.clone();
    bus.register(move |command: ShowCodeSet| {
        let file = load_file::<ShowCodeSet>(&s, &command.code_set_id)?;
        Ok(view(command.code_set_id, &file, &command.emitter))
    })?;
    let s = store.clone();
    bus.register(move |command: ExportCodeSet| {
        Ok(ir::write_code_set(&load_file::<ExportCodeSet>(
            &s,
            &command.code_set_id,
        )?))
    })?;
    let (s, i) = (store.clone(), infrared.clone());
    bus.register(move |command: EncodeKey| {
        let protocol = sendable_code::<EncodeKey>(&s, &command.code_set_id, &command.key, &command.emitter)?;
        let toggle = i.next_toggle(&command.code_set_id);
        transmission(&protocol, toggle)
            .map(|sent| sent.first)
            .map_err(unsendable::<EncodeKey>)
    })?;
    let (s, i) = (store.clone(), infrared.clone());
    bus.register(move |command: HoldInfrared| hold(&s, &i, command, hold_cap))?;
    bus.register(move |command: ReleaseInfrared| {
        infrared.release(&command.code_set_id);
        Ok(())
    })?;
    let s = store.clone();
    bus.register(move |command: AddInfraredDevice| add_device(&s, command))?;
    bus.register(parse_number_code)?;
    let s = store.clone();
    bus.register(move |command: CreateCodeSet| create(&s, command))?;
    bus.register(|command: ListCandidates| candidates(&command))?;
    Ok(())
}

fn parse_number_code(command: ParseNumberCode) -> Result<NumberCode, CommandError> {
    let emitter = command
        .emitter
        .ok_or_else(|| Rejection::NoEmitter.error::<ParseNumberCode>())?;
    let protocol = match pronto::parse(&command.text) {
        Ok(Parsed::Raw(code)) => Protocol::Pronto(code),
        Ok(Parsed::Rc5 { address, command }) => Protocol::Rc5 { address, command },
        Err(ProntoProblem::Invalid { word }) => {
            return Ok(NumberCode::Invalid {
                word: u32::try_from(word).unwrap_or(u32::MAX),
            });
        }
        Err(_) => return Ok(NumberCode::Unsupported),
    };
    Ok(NumberCode::Parsed {
        protocol: protocol.name(),
        carrier_hz: protocol.carrier_hz(),
        unsendable: check(&protocol, &emitter).err(),
    })
}

fn create(store: &SharedStore, command: CreateCodeSet) -> Result<ImportOutcome, CommandError> {
    let source = if command.source.trim().is_empty() {
        ENTERED_SOURCE.to_owned()
    } else {
        command.source
    };
    let codes: Vec<serde_json::Value> = command
        .codes
        .iter()
        .map(|(key, text)| serde_json::json!({ "key": key, "protocol": "pronto", "pronto": text }))
        .collect();
    let file = serde_json::json!({
        "format": ir::FILE_FORMAT,
        "schema_version": ir::FILE_SCHEMA_VERSION,
        "name": command.name.trim(),
        "device_kind": command.device_kind,
        "source": source,
        "licence": command.licence,
        "codes": codes,
    });
    let bytes = serde_json::to_vec(&file).map_err(|_| Rejection::Rejected.error::<CreateCodeSet>())?;
    import(
        store,
        ImportCodeSet {
            bytes,
            emitter: command.emitter,
        },
    )
}

fn unsendable<C: Command>(reason: Unsendable) -> CommandError {
    match reason {
        Unsendable::CarrierOutOfRange => Rejection::CarrierOutOfRange,
        Unsendable::PatternTooLong => Rejection::PatternTooLong,
        Unsendable::NoEmitterRanges => Rejection::EmitterUnavailable,
        _ => Rejection::UnsupportedProtocol,
    }
    .error::<C>()
}

pub(crate) fn view(id: String, file: &CodeSetFile, emitter: &[CarrierRange]) -> CodeSetView {
    CodeSetView {
        id,
        name: file.name.clone(),
        source: file.source.clone(),
        licence: file.licence.clone(),
        codes: file
            .codes
            .iter()
            .map(|code| CodeView {
                key: code.key,
                unsendable: check(&code.protocol, emitter).err(),
            })
            .collect(),
    }
}

fn import(store: &SharedStore, command: ImportCodeSet) -> Result<ImportOutcome, CommandError> {
    type C = ImportCodeSet;
    let emitter = command.emitter.ok_or_else(|| Rejection::NoEmitter.error::<C>())?;
    let file = match ir::parse_code_set(&command.bytes) {
        Ok(file) => file,
        Err(FileProblem::TooLarge) => return Ok(ImportOutcome::TooLarge),
        Err(FileProblem::NewerVersion(version)) => return Ok(ImportOutcome::NewerVersion(version)),
        Err(FileProblem::Invalid { code, field }) => {
            return Ok(ImportOutcome::Invalid {
                code: code.and_then(|index| u32::try_from(index).ok()),
                field,
            });
        }
        Err(_) => return Ok(ImportOutcome::NotReadable),
    };
    if let Some(existing) = same_set::<C>(store, &file)? {
        return Ok(ImportOutcome::AlreadyPresent(view(existing, &file, &emitter)));
    }
    let imported = view(Uuid::now_v7().to_string(), &file, &emitter);
    if imported.codes.iter().all(|code| code.unsendable.is_some()) {
        return Err(Rejection::NoSendableCodes.error::<C>());
    }
    store.command::<C, _>(|store| store.transaction(|tx| insert_code_set(tx, &imported.id, &file)))?;
    Ok(ImportOutcome::Imported(imported))
}

pub(crate) fn insert_code_set(tx: &Transaction<'_>, id: &str, file: &CodeSetFile) -> Result<(), StorageError> {
    tx.execute(
        "INSERT INTO remote_ir_code_sets (id, name, device_kind, source, licence, file_schema_version, \
         imported_at) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7);",
        params![
            id,
            file.name,
            file.device_kind,
            file.source,
            file.licence,
            file.schema_version,
            now()
        ],
    )?;
    for code in &file.codes {
        let (address, command, raw, pronto) = match &code.protocol {
            Protocol::Nec { address, command } | Protocol::Rc5 { address, command } => {
                (Some(u32::from(*address)), Some(*command), None, None)
            }
            Protocol::NecExtended { address, command } => (Some(u32::from(*address)), Some(*command), None, None),
            Protocol::Raw { pattern, .. } => (
                None,
                None,
                Some(serde_json::to_string(pattern).unwrap_or_default()),
                None,
            ),
            Protocol::Pronto(code) => (None, None, None, Some(code.text())),
            _ => (None, None, None, None),
        };
        tx.execute(
            "INSERT INTO remote_ir_codes (id, code_set_id, key, protocol, address, command, carrier_hz, \
             raw_pattern, pronto) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9);",
            params![
                Uuid::now_v7().to_string(),
                id,
                code.key.id(),
                code.protocol.name(),
                address,
                command,
                code.protocol.carrier_hz(),
                raw,
                pronto
            ],
        )?;
    }
    Ok(())
}

pub(crate) fn same_set<C: Command>(store: &SharedStore, file: &CodeSetFile) -> Result<Option<String>, CommandError> {
    let candidates = store.command::<C, _>(|store| {
        let mut statement = store
            .connection()
            .prepare("SELECT id FROM remote_ir_code_sets WHERE name = ?1 ORDER BY imported_at, id;")?;
        let ids = statement
            .query_map(params![file.name], |row| row.get::<_, String>(0))?
            .collect::<Result<Vec<_>, _>>()?;
        Ok(ids)
    })?;
    for id in candidates {
        if load_file::<C>(store, &id)? == *file {
            return Ok(Some(id));
        }
    }
    Ok(None)
}

type StoredCode = (
    String,
    String,
    Option<i64>,
    Option<i64>,
    i64,
    Option<String>,
    Option<String>,
);

fn stored_protocol(
    protocol: &str,
    address: Option<i64>,
    command: Option<i64>,
    carrier: i64,
    raw: Option<&str>,
    pronto: Option<&str>,
) -> Option<Protocol> {
    let address = address.and_then(|a| u16::try_from(a).ok());
    let command = command.and_then(|c| u8::try_from(c).ok());
    match protocol {
        "nec" => Some(Protocol::Nec {
            address: u8::try_from(address?).ok()?,
            command: command?,
        }),
        "nec-extended" => Some(Protocol::NecExtended {
            address: address?,
            command: command?,
        }),
        "rc5" => Some(Protocol::Rc5 {
            address: u8::try_from(address?).ok()?,
            command: command?,
        }),
        "raw" => Some(Protocol::Raw {
            carrier_hz: u32::try_from(carrier).ok()?,
            pattern: serde_json::from_str(raw?).ok()?,
        }),
        "pronto" => match pronto::parse(pronto?).ok()? {
            Parsed::Raw(code) => Some(Protocol::Pronto(code)),
            Parsed::Rc5 { .. } => None,
        },
        _ => None,
    }
}

pub(crate) fn load_file<C: Command>(store: &SharedStore, code_set_id: &str) -> Result<CodeSetFile, CommandError> {
    if code_set_id.starts_with(BUNDLED_PREFIX) {
        return bundled_file(code_set_id).ok_or_else(|| Rejection::NotFound.error::<C>());
    }
    let loaded = store.command::<C, _>(|store| {
        let connection = store.connection();
        let header = connection
            .query_row(
                "SELECT name, device_kind, source, licence FROM remote_ir_code_sets WHERE id = ?1;",
                params![code_set_id],
                |row| Ok((row.get(0)?, row.get(1)?, row.get(2)?, row.get(3)?)),
            )
            .optional()?;
        let mut statement = connection.prepare(
            "SELECT key, protocol, address, command, carrier_hz, raw_pattern, pronto FROM remote_ir_codes \
             WHERE code_set_id = ?1 ORDER BY rowid;",
        )?;
        let codes = statement
            .query_map(params![code_set_id], |row| {
                Ok((
                    row.get(0)?,
                    row.get(1)?,
                    row.get(2)?,
                    row.get(3)?,
                    row.get(4)?,
                    row.get(5)?,
                    row.get(6)?,
                ))
            })?
            .collect::<Result<Vec<StoredCode>, _>>()?;
        Ok(header.map(|header: (String, String, String, String)| (header, codes)))
    })?;
    let ((name, device_kind, source, licence), rows) = loaded.ok_or_else(|| Rejection::NotFound.error::<C>())?;
    let codes = rows
        .into_iter()
        .filter_map(|(key, protocol, address, command, carrier, raw, pronto)| {
            Some(Code {
                key: Key::from_id(&key)?,
                protocol: stored_protocol(&protocol, address, command, carrier, raw.as_deref(), pronto.as_deref())?,
            })
        })
        .collect();
    Ok(CodeSetFile {
        schema_version: ir::FILE_SCHEMA_VERSION,
        name,
        device_kind,
        source,
        licence,
        codes,
    })
}

fn sendable_code<C: Command>(
    store: &SharedStore,
    code_set_id: &str,
    key: &str,
    emitter: &[CarrierRange],
) -> Result<Protocol, CommandError> {
    let key = Key::from_id(key).ok_or_else(|| Rejection::UnknownKey.error::<C>())?;
    let protocol = load_file::<C>(store, code_set_id)?
        .codes
        .into_iter()
        .find(|code| code.key == key)
        .map(|code| code.protocol)
        .ok_or_else(|| Rejection::UnsupportedKey.error::<C>())?;
    check(&protocol, emitter).map_err(unsendable::<C>)?;
    Ok(protocol)
}

fn hold(store: &SharedStore, infrared: &Infrared, command: HoldInfrared, cap: Duration) -> Result<(), CommandError> {
    type C = HoldInfrared;
    let protocol = sendable_code::<C>(store, &command.code_set_id, &command.key, &command.emitter)?;
    let toggle = infrared.next_toggle(&command.code_set_id);
    let sent = transmission(&protocol, toggle).map_err(unsendable::<C>)?;
    let gate = infrared.start_hold(&command.code_set_id);
    let sink = command.sink;
    let started = Instant::now();
    thread::spawn(move || {
        let mut frame = sent.first;
        let mut gap = sent.after_first;
        let mut next = started;
        loop {
            {
                let stopped = locked(&gate);
                if *stopped || next.duration_since(started) > cap {
                    return;
                }
                sink(frame.clone());
            }
            next += gap;
            gap = sent.interval;
            frame = sent.repeat.clone();
            thread::sleep(next.saturating_duration_since(Instant::now()));
        }
    });
    Ok(())
}

fn add_device(store: &SharedStore, command: AddInfraredDevice) -> Result<Device, CommandError> {
    type C = AddInfraredDevice;
    let name = valid_name::<C>(&command.name)?;
    let file = load_file::<C>(store, &command.code_set_id)?;
    let code_set_id = if command.code_set_id.starts_with(BUNDLED_PREFIX) {
        match same_set::<C>(store, &file)? {
            Some(existing) => existing,
            None => {
                let copy = Uuid::now_v7().to_string();
                store.command::<C, _>(|store| store.transaction(|tx| insert_code_set(tx, &copy, &file)))?;
                copy
            }
        }
    } else {
        command.code_set_id
    };
    let id = Uuid::now_v7().to_string();
    let now = now();
    store.command::<C, _>(|store| {
        store.connection().execute(
            "INSERT INTO remote_devices (id, name, transport, family, ir_code_set_id, created_at, updated_at) \
             VALUES (?1, ?2, 'infrared', ?3, ?4, ?5, ?5);",
            params![id, name, INFRARED_FAMILY, code_set_id, now],
        )?;
        Ok(())
    })?;
    Ok(Device {
        id,
        name,
        family: INFRARED_FAMILY.to_owned(),
        transport: Transport::Infrared { code_set_id },
        last_opened_at: None,
        created_at: now,
    })
}

fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |d| i64::try_from(d.as_secs()).unwrap_or(i64::MAX))
}
