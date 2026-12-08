use std::path::Path;

use brick_engine::{Engine, EngineError, GetEngineInfo, StorageKey};
use flutter_rust_bridge::frb;

#[derive(Debug, Clone)]
pub struct RemoteFailure {
    pub code: String,
    pub message: String,
}

impl From<EngineError> for RemoteFailure {
    fn from(error: EngineError) -> Self {
        Self {
            code: error.code().to_owned(),
            message: error.to_string(),
        }
    }
}

#[derive(Debug, Clone)]
pub struct RemoteEngineInfo {
    pub version: String,
    pub schema_version: u32,
}

#[frb(opaque)]
pub struct RemoteEngine {
    engine: Engine,
}

impl RemoteEngine {
    pub fn open(database_path: String, key: Vec<u8>) -> Result<RemoteEngine, RemoteFailure> {
        let key = StorageKey::from_bytes(&key).map_err(EngineError::from)?;
        let engine = Engine::builder().open(Path::new(&database_path), &key)?;
        Ok(Self { engine })
    }

    pub fn engine_info(&self) -> Result<RemoteEngineInfo, RemoteFailure> {
        let info = self.engine.dispatch(GetEngineInfo)?;
        Ok(RemoteEngineInfo {
            version: info.version,
            schema_version: info.schema_version,
        })
    }

    #[frb(sync)]
    pub fn command_names(&self) -> Vec<String> {
        self.engine.command_names().into_iter().map(str::to_owned).collect()
    }
}
