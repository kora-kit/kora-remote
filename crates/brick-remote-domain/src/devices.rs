use std::time::{SystemTime, UNIX_EPOCH};

use brick_engine::sql::{ErrorCode, OptionalExtension, Row, params};
use brick_engine::{Command, CommandBus, CommandError, SharedStore, StorageError};
use uuid::Uuid;

use crate::address::{AddressRejection, normalize_hardware_address, normalize_local_address};
use brick_remote_codec::adb;

use crate::bridge::is_bridge;
use crate::rejection::Rejection;

pub const MAX_DEVICE_NAME_CHARS: usize = 60;
pub const NETWORK_FAMILIES: [&str; 4] = ["sony-bravia", "fire-tv", "android-tv", "google-tv"];

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Transport {
    Network { address: String },
    Infrared { code_set_id: String },
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Device {
    pub id: String,
    pub name: String,
    pub family: String,
    pub transport: Transport,
    pub last_opened_at: Option<i64>,
    pub created_at: i64,
}

pub struct AddNetworkDevice {
    pub name: String,
    pub family: String,
    pub address: String,
    pub stable_identity: Option<String>,
    pub hardware_address: Option<String>,
    pub port: Option<u16>,
}

impl Command for AddNetworkDevice {
    const NAME: &'static str = "remote.device.add";
    type Output = Device;
}

pub struct ListDevices;

impl Command for ListDevices {
    const NAME: &'static str = "remote.device.list";
    type Output = Vec<Device>;
}

pub struct RenameDevice {
    pub id: String,
    pub name: String,
}

impl Command for RenameDevice {
    const NAME: &'static str = "remote.device.rename";
    type Output = Device;
}

pub struct RemoveDevice {
    pub id: String,
}

impl Command for RemoveDevice {
    const NAME: &'static str = "remote.device.remove";
    type Output = ();
}

pub fn register(bus: &mut CommandBus, store: &SharedStore) -> Result<(), CommandError> {
    let s = store.clone();
    bus.register(move |command: AddNetworkDevice| add_network_device(&s, command))?;
    let s = store.clone();
    bus.register(move |_: ListDevices| list_devices(&s))?;
    let s = store.clone();
    bus.register(move |command: RenameDevice| rename_device(&s, command))?;
    let s = store.clone();
    bus.register(move |command: RemoveDevice| remove_device(&s, command))?;
    Ok(())
}

pub(crate) fn valid_name<C: Command>(name: &str) -> Result<String, CommandError> {
    let name = name.trim();
    if name.is_empty() || name.chars().count() > MAX_DEVICE_NAME_CHARS {
        return Err(Rejection::InvalidName.error::<C>());
    }
    Ok(name.to_owned())
}

fn add_network_device(store: &SharedStore, command: AddNetworkDevice) -> Result<Device, CommandError> {
    type C = AddNetworkDevice;
    let name = valid_name::<C>(&command.name)?;
    if !NETWORK_FAMILIES.contains(&command.family.as_str()) {
        return Err(Rejection::UnknownFamily.error::<C>());
    }
    let address = normalize_local_address(&command.address).map_err(|rejection| match rejection {
        AddressRejection::Malformed => Rejection::InvalidAddress.error::<C>(),
        AddressRejection::NotLocal => Rejection::NotLocalAddress.error::<C>(),
    })?;
    let hardware_address = match command.hardware_address.as_deref() {
        None => None,
        Some(raw) => {
            Some(normalize_hardware_address(raw).ok_or_else(|| Rejection::InvalidHardwareAddress.error::<C>())?)
        }
    };
    let port = match (is_bridge(&command.family), command.port) {
        (true, None) => Some(adb::DEFAULT_PORT),
        (true, Some(port)) if (adb::MIN_PORT..=adb::MAX_PORT).contains(&port) => Some(port),
        (false, None) => None,
        _ => return Err(Rejection::InvalidAddress.error::<C>()),
    };
    let stable_identity = command
        .stable_identity
        .map(|identity| identity.trim().to_owned())
        .filter(|identity| !identity.is_empty() && identity.len() <= 256);
    let id = Uuid::now_v7().to_string();
    let now = now();
    let inserted = store.command::<C, _>(|store| {
        match store.connection().execute(
            "INSERT INTO remote_devices (id, name, transport, family, address, stable_identity, hardware_address, \
             created_at, updated_at, port) VALUES (?1, ?2, 'network', ?3, ?4, ?5, ?6, ?7, ?7, ?8);",
            params![
                id,
                name,
                command.family,
                address,
                stable_identity,
                hardware_address,
                now,
                port
            ],
        ) {
            Ok(_) => Ok(true),
            Err(error) if error.sqlite_error_code() == Some(ErrorCode::ConstraintViolation) => Ok(false),
            Err(error) => Err(StorageError::from(error)),
        }
    })?;
    let device = Device {
        id,
        name,
        family: command.family,
        transport: Transport::Network { address },
        last_opened_at: None,
        created_at: now,
    };
    if inserted {
        Ok(device)
    } else {
        Err(Rejection::Duplicate.error::<C>())
    }
}

const DEVICE_COLUMNS: &str = "id, name, family, transport, address, ir_code_set_id, last_opened_at, created_at";

fn read_device(row: &Row<'_>) -> Result<Device, brick_engine::sql::Error> {
    let transport: String = row.get(3)?;
    let transport = if transport == "network" {
        Transport::Network { address: row.get(4)? }
    } else {
        Transport::Infrared {
            code_set_id: row.get(5)?,
        }
    };
    Ok(Device {
        id: row.get(0)?,
        name: row.get(1)?,
        family: row.get(2)?,
        transport,
        last_opened_at: row.get(6)?,
        created_at: row.get(7)?,
    })
}

fn list_devices(store: &SharedStore) -> Result<Vec<Device>, CommandError> {
    list::<ListDevices>(store)
}

pub(crate) fn list<C: Command>(store: &SharedStore) -> Result<Vec<Device>, CommandError> {
    store.command::<C, _>(|store| {
        let mut statement = store.connection().prepare(&format!(
            "SELECT {DEVICE_COLUMNS} FROM remote_devices ORDER BY name COLLATE NOCASE, created_at, id;"
        ))?;
        let rows = statement.query_map([], read_device)?.collect::<Result<Vec<_>, _>>()?;
        Ok(rows)
    })
}

fn rename_device(store: &SharedStore, command: RenameDevice) -> Result<Device, CommandError> {
    type C = RenameDevice;
    let name = valid_name::<C>(&command.name)?;
    let device = store.command::<C, _>(|store| {
        let connection = store.connection();
        connection.execute(
            "UPDATE remote_devices SET name = ?2, updated_at = ?3 WHERE id = ?1;",
            params![command.id, name, now()],
        )?;
        let device = connection
            .query_row(
                &format!("SELECT {DEVICE_COLUMNS} FROM remote_devices WHERE id = ?1;"),
                params![command.id],
                read_device,
            )
            .optional()?;
        Ok(device)
    })?;
    device.ok_or_else(|| Rejection::NotFound.error::<C>())
}

fn remove_device(store: &SharedStore, command: RemoveDevice) -> Result<(), CommandError> {
    type C = RemoveDevice;
    let removed = store.command::<C, _>(|store| {
        Ok(store
            .connection()
            .execute("DELETE FROM remote_devices WHERE id = ?1;", params![command.id])?)
    })?;
    if removed == 0 {
        return Err(Rejection::NotFound.error::<C>());
    }
    Ok(())
}

fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |d| i64::try_from(d.as_secs()).unwrap_or(i64::MAX))
}
