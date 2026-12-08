use std::path::Path;

use brick_engine::{CommandBus, CommandError, Engine, EngineError, GetEngineInfo, SharedStore, StorageKey};
use flutter_rust_bridge::frb;

use crate::devices::{self, AddNetworkDevice, Device, ListDevices, RemoveDevice, RenameDevice, Transport};
use crate::rejection::Rejection;
use crate::schema::REMOTE_SCHEMA;

#[derive(Debug, Clone)]
pub struct RemoteFailure {
    pub code: String,
    pub message: String,
}

impl From<EngineError> for RemoteFailure {
    fn from(error: EngineError) -> Self {
        let code = match &error {
            EngineError::Command(CommandError::InvalidInput { reason, .. }) => {
                Rejection::from_code(reason).map_or(error.code(), Rejection::code)
            }
            _ => error.code(),
        };
        Self {
            code: code.to_owned(),
            message: error.to_string(),
        }
    }
}

#[derive(Debug, Clone)]
pub struct RemoteEngineInfo {
    pub version: String,
    pub schema_version: u32,
}

#[derive(Debug, Clone)]
pub struct RemoteDevice {
    pub id: String,
    pub name: String,
    pub family: String,
    pub address: Option<String>,
    pub ir_code_set_id: Option<String>,
    pub last_opened_at: Option<i64>,
    pub created_at: i64,
}

impl From<Device> for RemoteDevice {
    fn from(device: Device) -> Self {
        let (address, ir_code_set_id) = match device.transport {
            Transport::Network { address } => (Some(address), None),
            Transport::Infrared { code_set_id } => (None, Some(code_set_id)),
        };
        Self {
            id: device.id,
            name: device.name,
            family: device.family,
            address,
            ir_code_set_id,
            last_opened_at: device.last_opened_at,
            created_at: device.created_at,
        }
    }
}

#[frb(opaque)]
pub struct RemoteEngine {
    engine: Engine,
}

fn register(bus: &mut CommandBus, store: &SharedStore) -> Result<(), CommandError> {
    devices::register(bus, store)
}

impl RemoteEngine {
    pub fn open(database_path: String, key: Vec<u8>) -> Result<RemoteEngine, RemoteFailure> {
        let key = StorageKey::from_bytes(&key).map_err(EngineError::from)?;
        let engine = Engine::builder()
            .schema(REMOTE_SCHEMA)
            .commands(register)
            .open(Path::new(&database_path), &key)?;
        Ok(Self { engine })
    }

    pub fn engine_info(&self) -> Result<RemoteEngineInfo, RemoteFailure> {
        let info = self.engine.dispatch(GetEngineInfo)?;
        Ok(RemoteEngineInfo {
            version: info.version,
            schema_version: info.schema_version,
        })
    }

    pub fn add_network_device(
        &self,
        name: String,
        family: String,
        address: String,
        stable_identity: Option<String>,
        hardware_address: Option<String>,
    ) -> Result<RemoteDevice, RemoteFailure> {
        Ok(self
            .engine
            .dispatch(AddNetworkDevice {
                name,
                family,
                address,
                stable_identity,
                hardware_address,
            })?
            .into())
    }

    pub fn list_devices(&self) -> Result<Vec<RemoteDevice>, RemoteFailure> {
        Ok(self
            .engine
            .dispatch(ListDevices)?
            .into_iter()
            .map(RemoteDevice::from)
            .collect())
    }

    pub fn rename_device(&self, id: String, name: String) -> Result<RemoteDevice, RemoteFailure> {
        Ok(self.engine.dispatch(RenameDevice { id, name })?.into())
    }

    pub fn remove_device(&self, id: String) -> Result<(), RemoteFailure> {
        Ok(self.engine.dispatch(RemoveDevice { id })?)
    }

    #[frb(sync)]
    pub fn command_names(&self) -> Vec<String> {
        self.engine.command_names().into_iter().map(str::to_owned).collect()
    }
}
