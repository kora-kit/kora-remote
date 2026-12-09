use std::time::{SystemTime, UNIX_EPOCH};

use brick_engine::sql::{OptionalExtension, Transaction, params};
use brick_engine::{Command, CommandBus, CommandError, SharedStore, StorageError};
use brick_remote_codec::ir::{self, CodeSetFile, FileProblem};
use serde_json::{Map, Value, json};
use uuid::Uuid;

use crate::address::normalize_local_address;
use crate::devices::{MAX_DEVICE_NAME_CHARS, NETWORK_FAMILIES, Transport};
use crate::infrared::{INFRARED_FAMILY, insert_code_set, load_file, same_set};
use crate::layouts::{self, Layout};

pub const EXPORT_FORMAT: &str = "brick-remote-export";
pub const EXPORT_SCHEMA_VERSION: u64 = 1;
pub const MAX_EXPORT_BYTES: usize = 8 * 1024 * 1024;
pub const MAX_EXPORT_DEVICES: usize = 200;
pub const MAX_EXPORT_CODE_SETS: usize = 32;
const WRITER: &str = concat!("brick-remote ", env!("CARGO_PKG_VERSION"));

#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub struct ImportSummary {
    pub devices_added: u32,
    pub devices_skipped: u32,
    pub code_sets_added: u32,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum DataImport {
    Imported(ImportSummary),
    TooLarge,
    NotReadable,
    NewerVersion { version: u64, writer: String },
    Invalid { field: String },
}

pub struct ExportData;

impl Command for ExportData {
    const NAME: &'static str = "remote.data.export";
    type Output = Vec<u8>;
}

pub struct ImportData {
    pub bytes: Vec<u8>,
}

impl Command for ImportData {
    const NAME: &'static str = "remote.data.import";
    type Output = DataImport;
}

pub fn register(bus: &mut CommandBus, store: &SharedStore) -> Result<(), CommandError> {
    let s = store.clone();
    bus.register(move |_: ExportData| export(&s))?;
    let s = store.clone();
    bus.register(move |command: ImportData| import(&s, &command.bytes))?;
    Ok(())
}

fn layout_json(layout: &Layout) -> Value {
    json!({ "base": layout.base, "keys": layout.keys, "hidden": layout.hidden })
}

fn export(store: &SharedStore) -> Result<Vec<u8>, CommandError> {
    type C = ExportData;
    let devices = crate::devices::list::<C>(store)?;
    let code_set_ids = store.command::<C, _>(|store| {
        let mut statement = store
            .connection()
            .prepare("SELECT id FROM remote_ir_code_sets ORDER BY imported_at, id;")?;
        let ids = statement
            .query_map([], |row| row.get::<_, String>(0))?
            .collect::<Result<Vec<_>, _>>()?;
        Ok(ids)
    })?;
    let mut code_sets = Vec::with_capacity(code_set_ids.len());
    for (index, id) in code_set_ids.iter().enumerate() {
        let file = load_file::<C>(store, id)?;
        let body = serde_json::from_slice::<Value>(&ir::write_code_set(&file)).unwrap_or(Value::Null);
        code_sets.push(json!({ "ref": format!("c{index}"), "file": body }));
    }
    let mut entries = Vec::with_capacity(devices.len());
    for device in &devices {
        let layout = layouts::show_for::<C>(store, &device.id)?;
        let mut entry = Map::new();
        entry.insert("name".into(), device.name.clone().into());
        match &device.transport {
            Transport::Network { address } => {
                entry.insert("transport".into(), "network".into());
                entry.insert("family".into(), device.family.clone().into());
                entry.insert("address".into(), address.clone().into());
            }
            Transport::Infrared { code_set_id } => {
                let index = code_set_ids.iter().position(|id| id == code_set_id).unwrap_or(0);
                entry.insert("transport".into(), "infrared".into());
                entry.insert("code_set".into(), format!("c{index}").into());
            }
        }
        entry.insert("layout".into(), layout_json(&layout));
        entries.push(Value::Object(entry));
    }
    let document = json!({
        "format": EXPORT_FORMAT,
        "schema_version": EXPORT_SCHEMA_VERSION,
        "writer": WRITER,
        "code_sets": code_sets,
        "devices": entries,
    });
    serde_json::to_vec_pretty(&document).map_err(|_| CommandError::failed::<C>("remote.export_failed"))
}

enum Planned {
    Network {
        name: String,
        family: String,
        address: String,
        layout: Layout,
    },
    Infrared {
        name: String,
        code_set: usize,
        layout: Layout,
    },
}

struct Plan {
    code_sets: Vec<CodeSetFile>,
    devices: Vec<Planned>,
}

fn invalid(field: impl Into<String>) -> DataImport {
    DataImport::Invalid { field: field.into() }
}

fn only_fields(object: &Map<String, Value>, allowed: &[&str], at: &str) -> Result<(), DataImport> {
    match object.keys().find(|key| !allowed.contains(&key.as_str())) {
        Some(key) => Err(invalid(format!("{at}{key}"))),
        None => Ok(()),
    }
}

fn text(object: &Map<String, Value>, field: &str, at: &str) -> Result<String, DataImport> {
    object
        .get(field)
        .and_then(Value::as_str)
        .map(str::trim)
        .filter(|value| !value.is_empty() && value.chars().count() <= MAX_DEVICE_NAME_CHARS)
        .map(str::to_owned)
        .ok_or_else(|| invalid(format!("{at}{field}")))
}

fn read_layout(value: Option<&Value>, at: &str) -> Result<Layout, DataImport> {
    let Some(value) = value else {
        return Ok(Layout::default());
    };
    let field = format!("{at}layout");
    let object = value.as_object().ok_or_else(|| invalid(field.clone()))?;
    only_fields(object, &["base", "keys", "hidden"], &format!("{field}."))?;
    let list = |name: &str| -> Result<Vec<String>, DataImport> {
        object
            .get(name)
            .and_then(Value::as_array)
            .ok_or_else(|| invalid(field.clone()))?
            .iter()
            .map(|key| key.as_str().map(str::to_owned).ok_or_else(|| invalid(field.clone())))
            .collect()
    };
    let layout = Layout {
        base: object
            .get("base")
            .and_then(Value::as_str)
            .ok_or_else(|| invalid(field.clone()))?
            .to_owned(),
        keys: list("keys")?,
        hidden: list("hidden")?,
    };
    layouts::valid::<ImportData>(&layout).map_err(|_| invalid(field))
}

fn read_code_sets(document: &Map<String, Value>) -> Result<(Vec<String>, Vec<CodeSetFile>), DataImport> {
    let entries = document
        .get("code_sets")
        .and_then(Value::as_array)
        .filter(|items| items.len() <= MAX_EXPORT_CODE_SETS)
        .ok_or_else(|| invalid("code_sets"))?;
    let mut refs = Vec::with_capacity(entries.len());
    let mut files = Vec::with_capacity(entries.len());
    for (index, entry) in entries.iter().enumerate() {
        let at = format!("code_sets[{index}].");
        let object = entry
            .as_object()
            .ok_or_else(|| invalid(format!("code_sets[{index}]")))?;
        only_fields(object, &["ref", "file"], &at)?;
        let reference = object
            .get("ref")
            .and_then(Value::as_str)
            .filter(|r| !r.is_empty() && r.len() <= 16 && !refs.iter().any(|known: &String| known == r))
            .ok_or_else(|| invalid(format!("{at}ref")))?;
        let bytes = serde_json::to_vec(object.get("file").unwrap_or(&Value::Null)).unwrap_or_default();
        let file = match ir::parse_code_set(&bytes) {
            Ok(file) => file,
            Err(FileProblem::NewerVersion(version)) => {
                return Err(DataImport::NewerVersion {
                    version,
                    writer: String::new(),
                });
            }
            Err(FileProblem::Invalid { field, .. }) => return Err(invalid(format!("{at}file.{field}"))),
            Err(_) => return Err(invalid(format!("{at}file"))),
        };
        refs.push(reference.to_owned());
        files.push(file);
    }
    Ok((refs, files))
}

fn read_device(entry: &Value, index: usize, refs: &[String]) -> Result<Planned, DataImport> {
    let at = format!("devices[{index}].");
    let object = entry.as_object().ok_or_else(|| invalid(format!("devices[{index}]")))?;
    let name = text(object, "name", &at)?;
    let layout = read_layout(object.get("layout"), &at)?;
    match object.get("transport").and_then(Value::as_str) {
        Some("network") => {
            only_fields(object, &["name", "transport", "family", "address", "layout"], &at)?;
            let family = object
                .get("family")
                .and_then(Value::as_str)
                .filter(|family| NETWORK_FAMILIES.contains(family))
                .ok_or_else(|| invalid(format!("{at}family")))?
                .to_owned();
            let address = object
                .get("address")
                .and_then(Value::as_str)
                .and_then(|address| normalize_local_address(address).ok())
                .ok_or_else(|| invalid(format!("{at}address")))?;
            Ok(Planned::Network {
                name,
                family,
                address,
                layout,
            })
        }
        Some("infrared") => {
            only_fields(object, &["name", "transport", "code_set", "layout"], &at)?;
            let code_set = object
                .get("code_set")
                .and_then(Value::as_str)
                .and_then(|r| refs.iter().position(|known| known == r))
                .ok_or_else(|| invalid(format!("{at}code_set")))?;
            Ok(Planned::Infrared { name, code_set, layout })
        }
        _ => Err(invalid(format!("{at}transport"))),
    }
}

fn read_plan(bytes: &[u8]) -> Result<Plan, DataImport> {
    if bytes.len() > MAX_EXPORT_BYTES {
        return Err(DataImport::TooLarge);
    }
    let value: Value = serde_json::from_slice(bytes).map_err(|_| DataImport::NotReadable)?;
    let document = value.as_object().ok_or(DataImport::NotReadable)?;
    if document.get("format").and_then(Value::as_str) != Some(EXPORT_FORMAT) {
        return Err(DataImport::NotReadable);
    }
    let version = document
        .get("schema_version")
        .and_then(Value::as_u64)
        .filter(|version| *version >= 1)
        .ok_or_else(|| invalid("schema_version"))?;
    if version > EXPORT_SCHEMA_VERSION {
        return Err(DataImport::NewerVersion {
            version,
            writer: document
                .get("writer")
                .and_then(Value::as_str)
                .unwrap_or_default()
                .chars()
                .take(60)
                .collect(),
        });
    }
    only_fields(
        document,
        &["format", "schema_version", "writer", "code_sets", "devices"],
        "",
    )?;
    let (refs, code_sets) = read_code_sets(document)?;
    let entries = document
        .get("devices")
        .and_then(Value::as_array)
        .filter(|items| items.len() <= MAX_EXPORT_DEVICES)
        .ok_or_else(|| invalid("devices"))?;
    let devices = entries
        .iter()
        .enumerate()
        .map(|(index, entry)| read_device(entry, index, &refs))
        .collect::<Result<Vec<_>, _>>()?;
    Ok(Plan { code_sets, devices })
}

fn import(store: &SharedStore, bytes: &[u8]) -> Result<DataImport, CommandError> {
    type C = ImportData;
    let plan = match read_plan(bytes) {
        Ok(plan) => plan,
        Err(outcome) => return Ok(outcome),
    };
    let mut set_ids: Vec<(String, bool)> = Vec::with_capacity(plan.code_sets.len());
    for (index, file) in plan.code_sets.iter().enumerate() {
        let earlier = plan.code_sets[..index].iter().position(|other| other == file);
        let id = match earlier {
            Some(position) => (set_ids[position].0.clone(), false),
            None => match same_set::<C>(store, file)? {
                Some(existing) => (existing, false),
                None => (Uuid::now_v7().to_string(), true),
            },
        };
        set_ids.push(id);
    }
    let summary = store.command::<C, _>(|store| {
        store.transaction(|tx| {
            let mut summary = ImportSummary::default();
            for ((id, new), file) in set_ids.iter().zip(&plan.code_sets) {
                if *new {
                    insert_code_set(tx, id, file)?;
                    summary.code_sets_added += 1;
                }
            }
            for device in &plan.devices {
                if add_planned(tx, device, &set_ids)? {
                    summary.devices_added += 1;
                } else {
                    summary.devices_skipped += 1;
                }
            }
            Ok(summary)
        })
    })?;
    Ok(DataImport::Imported(summary))
}

fn add_planned(tx: &Transaction<'_>, device: &Planned, set_ids: &[(String, bool)]) -> Result<bool, StorageError> {
    let id = Uuid::now_v7().to_string();
    let now = now();
    let layout = match device {
        Planned::Network {
            name,
            family,
            address,
            layout,
        } => {
            let existing = tx
                .query_row(
                    "SELECT 1 FROM remote_devices WHERE family = ?1 AND address = ?2;",
                    params![family, address],
                    |_| Ok(()),
                )
                .optional()?;
            if existing.is_some() {
                return Ok(false);
            }
            tx.execute(
                "INSERT INTO remote_devices (id, name, transport, family, address, created_at, updated_at) \
                 VALUES (?1, ?2, 'network', ?3, ?4, ?5, ?5);",
                params![id, name, family, address, now],
            )?;
            layout
        }
        Planned::Infrared { name, code_set, layout } => {
            let code_set_id = set_ids.get(*code_set).map(|(id, _)| id.as_str()).unwrap_or_default();
            let existing = tx
                .query_row(
                    "SELECT 1 FROM remote_devices WHERE ir_code_set_id = ?1 AND name = ?2;",
                    params![code_set_id, name],
                    |_| Ok(()),
                )
                .optional()?;
            if existing.is_some() {
                return Ok(false);
            }
            tx.execute(
                "INSERT INTO remote_devices (id, name, transport, family, ir_code_set_id, created_at, updated_at) \
                 VALUES (?1, ?2, 'infrared', ?3, ?4, ?5, ?5);",
                params![id, name, INFRARED_FAMILY, code_set_id, now],
            )?;
            layout
        }
    };
    if *layout != Layout::default() {
        layouts::insert(tx, &id, layout, now)?;
    }
    Ok(true)
}

fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |d| i64::try_from(d.as_secs()).unwrap_or(i64::MAX))
}
