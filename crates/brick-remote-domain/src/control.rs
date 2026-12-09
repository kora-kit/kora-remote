use std::time::{SystemTime, UNIX_EPOCH};

use brick_engine::sql::{OptionalExtension, params};
use brick_engine::{Command, CommandBus, CommandError, SharedStore};
use brick_remote_codec::key::Key;
use brick_remote_codec::sony::{self, Failure, Rpc, Stage};

use crate::address::{AddressRejection, normalize_hardware_address, normalize_local_address};
use crate::bridge::{self, Bridge};
use crate::rejection::Rejection;
use crate::sony::{Capabilities, SonyClient, SonyPorts, rejection};

pub const MAX_SECRET_CHARS: usize = 128;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Identification {
    pub family: String,
    pub address: String,
    pub proposed_name: Option<String>,
}

pub struct IdentifyDevice {
    pub address: String,
}

impl Command for IdentifyDevice {
    const NAME: &'static str = "remote.device.identify";
    type Output = Identification;
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Challenge {
    PreSharedKey,
    AcceptOnDevice,
}

pub struct BeginPairing {
    pub device_id: String,
}

impl Command for BeginPairing {
    const NAME: &'static str = "remote.pairing.begin";
    type Output = Challenge;
}

pub struct CompletePairing {
    pub device_id: String,
    pub secret: String,
}

impl Command for CompletePairing {
    const NAME: &'static str = "remote.pairing.complete";
    type Output = Vec<Key>;
}

pub struct ForgetPairing {
    pub device_id: String,
}

impl Command for ForgetPairing {
    const NAME: &'static str = "remote.pairing.forget";
    type Output = ();
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Extras {
    pub text: bool,
    pub apps: bool,
    pub inputs: bool,
}

impl Extras {
    pub(crate) fn of(capabilities: &Capabilities) -> Self {
        Self {
            text: capabilities.has(&Rpc::set_text_form("")),
            apps: capabilities.has(&Rpc::application_list()) && capabilities.has(&Rpc::set_active_app("")),
            inputs: capabilities.has(&Rpc::external_inputs()) && capabilities.has(&Rpc::set_play_content("")),
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Connection {
    Ready { keys: Vec<Key>, extras: Extras },
    NeedsPairing,
    ControlDisabled,
    DebuggingOff,
    Asleep { can_wake: bool },
    Unreachable { can_wake: bool },
}

pub struct OpenConnection {
    pub device_id: String,
}

impl Command for OpenConnection {
    const NAME: &'static str = "remote.connection.open";
    type Output = Connection;
}

pub struct PressKey {
    pub device_id: String,
    pub key: String,
}

impl Command for PressKey {
    const NAME: &'static str = "remote.key.press";
    type Output = ();
}

pub struct LastUsedDevice;

impl Command for LastUsedDevice {
    const NAME: &'static str = "remote.device.last_used";
    type Output = Option<String>;
}

pub(crate) struct Target {
    pub(crate) address: String,
    pub(crate) capabilities: Capabilities,
    pub(crate) secret: Option<String>,
    pub(crate) hardware_address: Option<String>,
}

pub fn register(
    bus: &mut CommandBus,
    store: &SharedStore,
    ports: SonyPorts,
    bridge: &Bridge,
) -> Result<(), CommandError> {
    bus.register(move |command: IdentifyDevice| identify(&command, ports))?;
    let s = store.clone();
    bus.register(move |command: BeginPairing| {
        type C = BeginPairing;
        if bridge::target::<C>(&s, &command.device_id)?.is_some() {
            return Ok(Challenge::AcceptOnDevice);
        }
        load::<C>(&s, &command.device_id).map(|_| Challenge::PreSharedKey)
    })?;
    let (s, b) = (store.clone(), bridge.clone());
    bus.register(move |command: CompletePairing| {
        if let Some(target) = bridge::target::<CompletePairing>(&s, &command.device_id)? {
            return b.pair::<CompletePairing>(&s, &command.device_id, &target);
        }
        complete_pairing(&s, command, ports)
    })?;
    let (s, b) = (store.clone(), bridge.clone());
    bus.register(move |command: ForgetPairing| {
        if bridge::target::<ForgetPairing>(&s, &command.device_id)?.is_some() {
            return b.forget::<ForgetPairing>(&s, &command.device_id);
        }
        forget_pairing(&s, &command.device_id)
    })?;
    let (s, b) = (store.clone(), bridge.clone());
    bus.register(move |command: OpenConnection| {
        if let Some(target) = bridge::target::<OpenConnection>(&s, &command.device_id)? {
            mark_opened::<OpenConnection>(&s, &command.device_id)?;
            return b.open::<OpenConnection>(&s, &command.device_id, &target);
        }
        open_connection(&s, &command.device_id, ports)
    })?;
    let (s, b) = (store.clone(), bridge.clone());
    bus.register(move |command: PressKey| {
        type C = PressKey;
        if let Some(target) = bridge::target::<C>(&s, &command.device_id)? {
            let key = Key::from_id(&command.key).ok_or_else(|| Rejection::UnknownKey.error::<C>())?;
            return b.press::<C>(&s, &command.device_id, &target, key);
        }
        press_key(&s, &command, ports)
    })?;
    let s = store.clone();
    bus.register(move |_: LastUsedDevice| last_used(&s))?;
    Ok(())
}

fn local_address<C: Command>(address: &str) -> Result<String, CommandError> {
    normalize_local_address(address).map_err(|rejection| match rejection {
        AddressRejection::Malformed => Rejection::InvalidAddress.error::<C>(),
        AddressRejection::NotLocal => Rejection::NotLocalAddress.error::<C>(),
    })
}

fn identify(command: &IdentifyDevice, ports: SonyPorts) -> Result<Identification, CommandError> {
    type C = IdentifyDevice;
    let address = local_address::<C>(&command.address)?;
    let client = SonyClient::new(&address, ports, None, Stage::Pairing);
    match client.identify() {
        Ok(proposed_name) => Ok(Identification {
            family: sony::FAMILY.to_owned(),
            address,
            proposed_name,
        }),
        Err(Failure::Unreachable | Failure::Timeout) => Err(Rejection::Unreachable.error::<C>()),
        Err(_) => Err(Rejection::NotIdentified.error::<C>()),
    }
}

pub(crate) fn load<C: Command>(store: &SharedStore, device_id: &str) -> Result<Target, CommandError> {
    let found = store.command::<C, _>(|store| {
        Ok(store
            .connection()
            .query_row(
                "SELECT d.address, d.capabilities, p.secret, d.hardware_address FROM remote_devices d \
                 LEFT JOIN remote_pairings p ON p.device_id = d.id WHERE d.id = ?1 AND d.transport = 'network';",
                params![device_id],
                |row| {
                    Ok(Target {
                        address: row.get(0)?,
                        capabilities: Capabilities::from_json(&row.get::<_, String>(1)?),
                        secret: row.get(2)?,
                        hardware_address: row.get(3)?,
                    })
                },
            )
            .optional()?)
    })?;
    found.ok_or_else(|| Rejection::NotFound.error::<C>())
}

fn complete_pairing(store: &SharedStore, command: CompletePairing, ports: SonyPorts) -> Result<Vec<Key>, CommandError> {
    type C = CompletePairing;
    let count = command.secret.chars().count();
    if count == 0 || count > MAX_SECRET_CHARS || command.secret.chars().any(char::is_control) {
        return Err(Rejection::InvalidSecret.error::<C>());
    }
    let target = load::<C>(store, &command.device_id)?;
    let client = SonyClient::new(&target.address, ports, Some(&command.secret), Stage::Pairing);
    let hardware_address = client
        .verify_secret()
        .map_err(|failure| rejection(failure).error::<C>())?
        .and_then(|raw| normalize_hardware_address(&raw));
    let capabilities = client.capabilities();
    let keys = capabilities.supported_keys();
    let json = capabilities.to_json();
    let at = now();
    store.command::<C, _>(|store| {
        store.transaction(|transaction| {
            transaction.execute(
                "INSERT INTO remote_pairings (device_id, secret, created_at) VALUES (?1, ?2, ?3) \
                 ON CONFLICT (device_id) DO UPDATE SET secret = excluded.secret, created_at = excluded.created_at;",
                params![command.device_id, command.secret, at],
            )?;
            transaction.execute(
                "UPDATE remote_devices SET capabilities = ?2, hardware_address = COALESCE(?3, hardware_address), \
                 updated_at = ?4 WHERE id = ?1;",
                params![command.device_id, json, hardware_address, at],
            )?;
            Ok(())
        })
    })?;
    Ok(keys)
}

fn forget_pairing(store: &SharedStore, device_id: &str) -> Result<(), CommandError> {
    type C = ForgetPairing;
    load::<C>(store, device_id)?;
    store.command::<C, _>(|store| {
        store
            .connection()
            .execute("DELETE FROM remote_pairings WHERE device_id = ?1;", params![device_id])?;
        Ok(())
    })
}

fn open_connection(store: &SharedStore, device_id: &str, ports: SonyPorts) -> Result<Connection, CommandError> {
    type C = OpenConnection;
    let target = load::<C>(store, device_id)?;
    mark_opened::<C>(store, device_id)?;
    let can_wake = target.hardware_address.is_some() && target.secret.is_some();
    let open = SonyClient::new(&target.address, ports, None, Stage::Paired);
    match open.is_active() {
        Ok(true) => {}
        Ok(false) | Err(Failure::Asleep) => return Ok(Connection::Asleep { can_wake }),
        Err(Failure::Unreachable | Failure::Timeout) => return Ok(Connection::Unreachable { can_wake }),
        Err(Failure::ControlDisabled) => return Ok(Connection::ControlDisabled),
        Err(failure) => return Err(rejection(failure).error::<C>()),
    }
    let Some(secret) = target.secret.as_deref() else {
        return Ok(Connection::NeedsPairing);
    };
    let client = SonyClient::new(&target.address, ports, Some(secret), Stage::Paired);
    match client.verify_secret() {
        Ok(_) => {}
        Err(Failure::ControlDisabled) => return Ok(Connection::ControlDisabled),
        Err(Failure::Unreachable | Failure::Timeout) => return Ok(Connection::Unreachable { can_wake }),
        Err(failure) => return Err(rejection(failure).error::<C>()),
    }
    let mut capabilities = client.capabilities();
    if capabilities.methods.is_empty() {
        capabilities = target.capabilities;
    } else {
        let json = capabilities.to_json();
        store.command::<C, _>(|store| {
            store.connection().execute(
                "UPDATE remote_devices SET capabilities = ?2 WHERE id = ?1;",
                params![device_id, json],
            )?;
            Ok(())
        })?;
    }
    Ok(Connection::Ready {
        keys: capabilities.supported_keys(),
        extras: Extras::of(&capabilities),
    })
}

fn mark_opened<C: Command>(store: &SharedStore, device_id: &str) -> Result<(), CommandError> {
    store.command::<C, _>(|store| {
        store.connection().execute(
            "UPDATE remote_devices SET last_opened_at = ?2 WHERE id = ?1;",
            params![device_id, now()],
        )?;
        Ok(())
    })
}

fn press_key(store: &SharedStore, command: &PressKey, ports: SonyPorts) -> Result<(), CommandError> {
    type C = PressKey;
    let key = Key::from_id(&command.key).ok_or_else(|| Rejection::UnknownKey.error::<C>())?;
    let target = load::<C>(store, &command.device_id)?;
    let action = target
        .capabilities
        .action(key)
        .ok_or_else(|| Rejection::UnsupportedKey.error::<C>())?;
    let secret = target
        .secret
        .as_deref()
        .ok_or_else(|| Rejection::NotPaired.error::<C>())?;
    let client = SonyClient::new(&target.address, ports, Some(secret), Stage::Paired);
    client
        .perform(&target.capabilities, &action)
        .map_err(|failure| rejection(failure).error::<C>())
}

fn last_used(store: &SharedStore) -> Result<Option<String>, CommandError> {
    store.command::<LastUsedDevice, _>(|store| {
        Ok(store
            .connection()
            .query_row(
                "SELECT id FROM remote_devices WHERE last_opened_at IS NOT NULL \
                 ORDER BY last_opened_at DESC, id DESC LIMIT 1;",
                [],
                |row| row.get(0),
            )
            .optional()?)
    })
}

fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |d| i64::try_from(d.as_secs()).unwrap_or(i64::MAX))
}
