use std::path::Path;

use brick_engine::{CommandBus, CommandError, Engine, EngineError, GetEngineInfo, SharedStore, StorageKey};
use flutter_rust_bridge::frb;

use crate::frb_generated::StreamSink;

use crate::bridge::Bridge;
use crate::bundled::ListCandidates;
use crate::compat::{self, CheckCompatibility, Compatibility, ListFamilies};
use crate::content::{self, ChooseInput, Launch, LaunchApp, ListApps, ListInputs, SendText};
use crate::control::{
    self, BeginPairing, Challenge, CompletePairing, Connection, ForgetPairing, IdentifyDevice, LastUsedDevice,
    OpenConnection, PressKey,
};
use crate::data::{self, DataImport, ExportData, ImportData};
use crate::devices::{self, AddNetworkDevice, Device, ListDevices, RemoveDevice, RenameDevice, Transport};
use crate::discovery::{self, Candidate, DiscoveryEvent, StartDiscovery, StopDiscovery};
use crate::hold::{self, CloseConnection, HoldKey, ReleaseKey};
use crate::infrared::{
    self, AddInfraredDevice, CodeSetView, CreateCodeSet, EncodeKey, ExportCodeSet, HoldInfrared, ImportCodeSet,
    ImportOutcome, NumberCode, ParseNumberCode, ReleaseInfrared, ShowCodeSet,
};
use crate::layouts::{self, Layout, ResetLayout, SaveLayout, ShowLayout};
use crate::rejection::Rejection;
use crate::schema::REMOTE_SCHEMA;
use crate::sleep::{
    self, CancelSleepTimer, DismissSleepOutcome, FinishSleepTimer, SetSleepTimer, ShowSleepTimer, SleepEnd,
    SleepOutcome, SleepStatus,
};
pub use crate::sony::SonyPorts;
use crate::wake::{self, Wake, WakeDevice};
use brick_remote_codec::ir::{CarrierRange, Frame, Unsendable};

#[derive(Debug, Clone)]
pub struct RemoteFailure {
    pub code: String,
    pub message: String,
}

impl From<EngineError> for RemoteFailure {
    fn from(error: EngineError) -> Self {
        let code = match &error {
            EngineError::Command(CommandError::InvalidInput { reason, .. } | CommandError::Failed { reason, .. }) => {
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

#[derive(Debug, Clone)]
pub struct RemoteIdentification {
    pub family: String,
    pub address: String,
    pub proposed_name: Option<String>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum RemoteChallenge {
    PreSharedKey,
    AcceptOnDevice,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum RemoteConnection {
    Ready {
        keys: Vec<String>,
        text: bool,
        apps: bool,
        inputs: bool,
    },
    NeedsPairing,
    ControlDisabled,
    DebuggingOff,
    Asleep {
        can_wake: bool,
    },
    Unreachable {
        can_wake: bool,
    },
}

impl From<Connection> for RemoteConnection {
    fn from(connection: Connection) -> Self {
        match connection {
            Connection::Ready { keys, extras } => Self::Ready {
                keys: keys.into_iter().map(|key| key.id().to_owned()).collect(),
                text: extras.text,
                apps: extras.apps,
                inputs: extras.inputs,
            },
            Connection::NeedsPairing => Self::NeedsPairing,
            Connection::ControlDisabled => Self::ControlDisabled,
            Connection::DebuggingOff => Self::DebuggingOff,
            Connection::Asleep { can_wake } => Self::Asleep { can_wake },
            Connection::Unreachable { can_wake } => Self::Unreachable { can_wake },
        }
    }
}

#[derive(Debug, Clone)]
pub struct RemoteListed {
    pub name: String,
    pub reference: String,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum RemoteLaunch {
    Launched,
    Requested,
}

fn listed(entries: Vec<brick_remote_codec::sony::Listed>) -> Vec<RemoteListed> {
    entries
        .into_iter()
        .map(|entry| RemoteListed {
            name: entry.name,
            reference: entry.uri,
        })
        .collect()
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum RemoteWake {
    Ready,
    GaveUp,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RemoteCandidate {
    pub identity: String,
    pub address: String,
    pub name: String,
    pub family: String,
    pub saved: bool,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum RemoteDiscoveryEvent {
    Found { candidate: RemoteCandidate },
    Finished { others: u32, limit_reached: bool },
}

impl From<DiscoveryEvent> for RemoteDiscoveryEvent {
    fn from(event: DiscoveryEvent) -> Self {
        match event {
            DiscoveryEvent::Found(Candidate {
                identity,
                address,
                name,
                family,
                saved,
            }) => Self::Found {
                candidate: RemoteCandidate {
                    identity,
                    address,
                    name,
                    family,
                    saved,
                },
            },
            DiscoveryEvent::Finished { others, limit_reached } => Self::Finished { others, limit_reached },
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct RemoteCarrierRange {
    pub min_hz: u32,
    pub max_hz: u32,
}

impl From<RemoteCarrierRange> for CarrierRange {
    fn from(range: RemoteCarrierRange) -> Self {
        Self {
            min_hz: range.min_hz,
            max_hz: range.max_hz,
        }
    }
}

fn ranges(emitter: Vec<RemoteCarrierRange>) -> Vec<CarrierRange> {
    emitter.into_iter().map(CarrierRange::from).collect()
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RemoteIrFrame {
    pub carrier_hz: u32,
    pub pattern: Vec<u32>,
}

impl From<Frame> for RemoteIrFrame {
    fn from(frame: Frame) -> Self {
        Self {
            carrier_hz: frame.carrier_hz,
            pattern: frame.pattern,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RemoteIrCode {
    pub key: String,
    pub unsendable: Option<String>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RemoteCodeSet {
    pub id: String,
    pub name: String,
    pub source: String,
    pub licence: String,
    pub codes: Vec<RemoteIrCode>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RemoteCodeCandidate {
    pub bundled_id: String,
    pub version: u32,
    pub verified: bool,
    pub test_key: String,
    pub code_set: RemoteCodeSet,
}

fn unsendable_code(reason: Unsendable) -> String {
    match reason {
        Unsendable::CarrierOutOfRange => Rejection::CarrierOutOfRange,
        Unsendable::PatternTooLong => Rejection::PatternTooLong,
        Unsendable::NoEmitterRanges => Rejection::EmitterUnavailable,
        _ => Rejection::UnsupportedProtocol,
    }
    .code()
    .to_owned()
}

impl From<CodeSetView> for RemoteCodeSet {
    fn from(view: CodeSetView) -> Self {
        Self {
            id: view.id,
            name: view.name,
            source: view.source,
            licence: view.licence,
            codes: view
                .codes
                .into_iter()
                .map(|code| RemoteIrCode {
                    key: code.key.id().to_owned(),
                    unsendable: code.unsendable.map(unsendable_code),
                })
                .collect(),
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum RemoteImport {
    Imported { code_set: RemoteCodeSet },
    AlreadyPresent { code_set: RemoteCodeSet },
    TooLarge,
    NotReadable,
    NewerVersion { version: u64 },
    Invalid { code: Option<u32>, field: String },
}

impl From<ImportOutcome> for RemoteImport {
    fn from(outcome: ImportOutcome) -> Self {
        match outcome {
            ImportOutcome::Imported(view) => Self::Imported { code_set: view.into() },
            ImportOutcome::AlreadyPresent(view) => Self::AlreadyPresent { code_set: view.into() },
            ImportOutcome::TooLarge => Self::TooLarge,
            ImportOutcome::NotReadable => Self::NotReadable,
            ImportOutcome::NewerVersion(version) => Self::NewerVersion { version },
            ImportOutcome::Invalid { code, field } => Self::Invalid { code, field },
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RemoteLayout {
    pub base: String,
    pub keys: Vec<String>,
    pub hidden: Vec<String>,
}

impl From<Layout> for RemoteLayout {
    fn from(layout: Layout) -> Self {
        Self {
            base: layout.base,
            keys: layout.keys,
            hidden: layout.hidden,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RemoteFamily {
    pub id: String,
    pub support: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RemoteCompatibility {
    pub family: String,
    pub route: String,
    pub features: Vec<String>,
    pub steps: Vec<String>,
    pub gaps: Vec<String>,
}

impl From<Compatibility> for RemoteCompatibility {
    fn from(answer: Compatibility) -> Self {
        Self {
            family: answer.family,
            route: answer.route.id().to_owned(),
            features: answer.features.iter().map(|f| f.id().to_owned()).collect(),
            steps: answer.steps.iter().map(|s| s.id().to_owned()).collect(),
            gaps: answer.gaps.iter().map(|g| g.id().to_owned()).collect(),
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum RemoteDataImport {
    Imported {
        devices_added: u32,
        devices_skipped: u32,
        code_sets_added: u32,
    },
    TooLarge,
    NotReadable,
    NewerVersion {
        version: u64,
        writer: String,
    },
    Invalid {
        field: String,
    },
}

impl From<DataImport> for RemoteDataImport {
    fn from(outcome: DataImport) -> Self {
        match outcome {
            DataImport::Imported(summary) => Self::Imported {
                devices_added: summary.devices_added,
                devices_skipped: summary.devices_skipped,
                code_sets_added: summary.code_sets_added,
            },
            DataImport::TooLarge => Self::TooLarge,
            DataImport::NotReadable => Self::NotReadable,
            DataImport::NewerVersion { version, writer } => Self::NewerVersion { version, writer },
            DataImport::Invalid { field } => Self::Invalid { field },
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum RemoteSleep {
    None,
    Running { ends_at_ms: i64, by_app: bool },
    Sent,
    AlreadyOff,
    AppClosed,
    Failed { code: String },
}

impl From<SleepStatus> for RemoteSleep {
    fn from(status: SleepStatus) -> Self {
        match status {
            SleepStatus::None => Self::None,
            SleepStatus::Running { ends_at_ms, by_app } => Self::Running { ends_at_ms, by_app },
            SleepStatus::Ended(SleepOutcome::Sent) => Self::Sent,
            SleepStatus::Ended(SleepOutcome::AlreadyOff) => Self::AlreadyOff,
            SleepStatus::Ended(SleepOutcome::AppClosed) => Self::AppClosed,
            SleepStatus::Ended(SleepOutcome::Failed(code)) => Self::Failed { code },
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum RemoteNumberCode {
    Parsed {
        protocol: String,
        carrier_hz: u32,
        unsendable: Option<String>,
    },
    Invalid {
        word: u32,
    },
    Unsupported,
}

impl From<NumberCode> for RemoteNumberCode {
    fn from(code: NumberCode) -> Self {
        match code {
            NumberCode::Parsed {
                protocol,
                carrier_hz,
                unsendable,
            } => Self::Parsed {
                protocol: protocol.to_owned(),
                carrier_hz,
                unsendable: unsendable.map(unsendable_code),
            },
            NumberCode::Invalid { word } => Self::Invalid { word },
            NumberCode::Unsupported => Self::Unsupported,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RemoteEnteredCode {
    pub key: String,
    pub text: String,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum RemoteSleepEnd {
    Sent,
    Failed { code: String },
    Left,
}

#[frb(opaque)]
pub struct RemoteEngine {
    engine: Engine,
}

fn registrar(ports: SonyPorts) -> impl FnOnce(&mut CommandBus, &SharedStore) -> Result<(), CommandError> + 'static {
    move |bus, store| {
        let bridge = Bridge::new(ports.bridge_approval, ports.bridge_port);
        devices::register(bus, store)?;
        control::register(bus, store, ports, &bridge)?;
        hold::register(bus, store, ports, &bridge)?;
        content::register(bus, store, ports, &bridge)?;
        wake::register(bus, store, ports)?;
        discovery::register(bus, store, ports)?;
        layouts::register(bus, store)?;
        compat::register(bus)?;
        data::register(bus, store)?;
        sleep::register(bus, store, ports)?;
        infrared::register(bus, store, ports.hold_cap)
    }
}

impl RemoteEngine {
    pub fn open(database_path: String, key: Vec<u8>) -> Result<RemoteEngine, RemoteFailure> {
        Self::open_with_ports(&database_path, &key, SonyPorts::default())
    }

    #[frb(ignore)]
    pub fn open_with_ports(database_path: &str, key: &[u8], ports: SonyPorts) -> Result<RemoteEngine, RemoteFailure> {
        let key = StorageKey::from_bytes(key).map_err(EngineError::from)?;
        let engine = Engine::builder()
            .schema(REMOTE_SCHEMA)
            .commands(registrar(ports))
            .open(Path::new(database_path), &key)?;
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
                port: None,
            })?
            .into())
    }

    pub fn add_bridge_device(
        &self,
        name: String,
        family: String,
        address: String,
        port: u16,
    ) -> Result<RemoteDevice, RemoteFailure> {
        Ok(self
            .engine
            .dispatch(AddNetworkDevice {
                name,
                family,
                address,
                stable_identity: None,
                hardware_address: None,
                port: Some(port),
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

    pub fn identify_device(&self, address: String) -> Result<RemoteIdentification, RemoteFailure> {
        let found = self.engine.dispatch(IdentifyDevice { address })?;
        Ok(RemoteIdentification {
            family: found.family,
            address: found.address,
            proposed_name: found.proposed_name,
        })
    }

    pub fn begin_pairing(&self, device_id: String) -> Result<RemoteChallenge, RemoteFailure> {
        match self.engine.dispatch(BeginPairing { device_id })? {
            Challenge::PreSharedKey => Ok(RemoteChallenge::PreSharedKey),
            Challenge::AcceptOnDevice => Ok(RemoteChallenge::AcceptOnDevice),
        }
    }

    pub fn complete_pairing(&self, device_id: String, secret: String) -> Result<Vec<String>, RemoteFailure> {
        Ok(self
            .engine
            .dispatch(CompletePairing { device_id, secret })?
            .into_iter()
            .map(|key| key.id().to_owned())
            .collect())
    }

    pub fn forget_pairing(&self, device_id: String) -> Result<(), RemoteFailure> {
        Ok(self.engine.dispatch(ForgetPairing { device_id })?)
    }

    pub fn open_connection(&self, device_id: String) -> Result<RemoteConnection, RemoteFailure> {
        Ok(self.engine.dispatch(OpenConnection { device_id })?.into())
    }

    pub fn press_key(&self, device_id: String, key: String) -> Result<(), RemoteFailure> {
        Ok(self.engine.dispatch(PressKey { device_id, key })?)
    }

    pub fn hold_key(&self, device_id: String, key: String) -> Result<(), RemoteFailure> {
        Ok(self.engine.dispatch(HoldKey { device_id, key })?)
    }

    pub fn release_key(&self, device_id: String, key: String) -> Result<(), RemoteFailure> {
        Ok(self.engine.dispatch(ReleaseKey { device_id, key })?)
    }

    pub fn close_connection(&self, device_id: String) -> Result<(), RemoteFailure> {
        Ok(self.engine.dispatch(CloseConnection { device_id })?)
    }

    pub fn send_text(&self, device_id: String, text: String) -> Result<(), RemoteFailure> {
        Ok(self.engine.dispatch(SendText { device_id, text })?)
    }

    pub fn list_apps(&self, device_id: String) -> Result<Vec<RemoteListed>, RemoteFailure> {
        Ok(listed(self.engine.dispatch(ListApps { device_id })?))
    }

    pub fn launch_app(&self, device_id: String, reference: String) -> Result<RemoteLaunch, RemoteFailure> {
        Ok(match self.engine.dispatch(LaunchApp { device_id, reference })? {
            Launch::Launched => RemoteLaunch::Launched,
            Launch::Requested => RemoteLaunch::Requested,
        })
    }

    pub fn list_inputs(&self, device_id: String) -> Result<Vec<RemoteListed>, RemoteFailure> {
        Ok(listed(self.engine.dispatch(ListInputs { device_id })?))
    }

    pub fn choose_input(&self, device_id: String, reference: String) -> Result<(), RemoteFailure> {
        Ok(self.engine.dispatch(ChooseInput { device_id, reference })?)
    }

    pub fn wake_device(&self, device_id: String) -> Result<RemoteWake, RemoteFailure> {
        Ok(match self.engine.dispatch(WakeDevice { device_id })? {
            Wake::Ready => RemoteWake::Ready,
            Wake::GaveUp => RemoteWake::GaveUp,
        })
    }

    pub fn discover(&self, sink: StreamSink<RemoteDiscoveryEvent>) -> Result<(), RemoteFailure> {
        self.discover_with(move |event| {
            let _ = sink.add(event);
        })
    }

    #[frb(ignore)]
    pub fn discover_with(
        &self,
        on_event: impl Fn(RemoteDiscoveryEvent) + Send + Sync + 'static,
    ) -> Result<(), RemoteFailure> {
        let sink: discovery::EventSink = std::sync::Arc::new(move |event: DiscoveryEvent| on_event(event.into()));
        Ok(self.engine.dispatch(StartDiscovery { sink })?)
    }

    pub fn stop_discovery(&self) -> Result<(), RemoteFailure> {
        Ok(self.engine.dispatch(StopDiscovery)?)
    }

    pub fn parse_number_code(
        &self,
        text: String,
        emitter: Option<Vec<RemoteCarrierRange>>,
    ) -> Result<RemoteNumberCode, RemoteFailure> {
        Ok(self
            .engine
            .dispatch(ParseNumberCode {
                text,
                emitter: emitter.map(ranges),
            })?
            .into())
    }

    pub fn create_code_set(
        &self,
        name: String,
        device_kind: String,
        source: String,
        licence: String,
        codes: Vec<RemoteEnteredCode>,
        emitter: Option<Vec<RemoteCarrierRange>>,
    ) -> Result<RemoteImport, RemoteFailure> {
        Ok(self
            .engine
            .dispatch(CreateCodeSet {
                name,
                device_kind,
                source,
                licence,
                codes: codes.into_iter().map(|code| (code.key, code.text)).collect(),
                emitter: emitter.map(ranges),
            })?
            .into())
    }

    pub fn import_code_set(
        &self,
        bytes: Vec<u8>,
        emitter: Option<Vec<RemoteCarrierRange>>,
    ) -> Result<RemoteImport, RemoteFailure> {
        Ok(self
            .engine
            .dispatch(ImportCodeSet {
                bytes,
                emitter: emitter.map(ranges),
            })?
            .into())
    }

    pub fn list_code_candidates(
        &self,
        device_kind: String,
        emitter: Option<Vec<RemoteCarrierRange>>,
    ) -> Result<Vec<RemoteCodeCandidate>, RemoteFailure> {
        Ok(self
            .engine
            .dispatch(ListCandidates {
                device_kind,
                emitter: emitter.map(ranges),
            })?
            .into_iter()
            .map(|candidate| RemoteCodeCandidate {
                bundled_id: candidate.bundled_id,
                version: candidate.version,
                verified: candidate.verified,
                test_key: candidate.test_key.id().to_owned(),
                code_set: candidate.code_set.into(),
            })
            .collect())
    }

    pub fn show_code_set(
        &self,
        code_set_id: String,
        emitter: Vec<RemoteCarrierRange>,
    ) -> Result<RemoteCodeSet, RemoteFailure> {
        Ok(self
            .engine
            .dispatch(ShowCodeSet {
                code_set_id,
                emitter: ranges(emitter),
            })?
            .into())
    }

    pub fn export_code_set(&self, code_set_id: String) -> Result<Vec<u8>, RemoteFailure> {
        Ok(self.engine.dispatch(ExportCodeSet { code_set_id })?)
    }

    pub fn encode_key(
        &self,
        code_set_id: String,
        key: String,
        emitter: Vec<RemoteCarrierRange>,
    ) -> Result<RemoteIrFrame, RemoteFailure> {
        Ok(self
            .engine
            .dispatch(EncodeKey {
                code_set_id,
                key,
                emitter: ranges(emitter),
            })?
            .into())
    }

    pub fn hold_infrared(
        &self,
        code_set_id: String,
        key: String,
        emitter: Vec<RemoteCarrierRange>,
        sink: StreamSink<RemoteIrFrame>,
    ) -> Result<(), RemoteFailure> {
        self.hold_infrared_with(code_set_id, key, emitter, move |frame| {
            let _ = sink.add(frame);
        })
    }

    #[frb(ignore)]
    pub fn hold_infrared_with(
        &self,
        code_set_id: String,
        key: String,
        emitter: Vec<RemoteCarrierRange>,
        on_frame: impl Fn(RemoteIrFrame) + Send + Sync + 'static,
    ) -> Result<(), RemoteFailure> {
        let sink: infrared::FrameSink = std::sync::Arc::new(move |frame: Frame| on_frame(frame.into()));
        Ok(self.engine.dispatch(HoldInfrared {
            code_set_id,
            key,
            emitter: ranges(emitter),
            sink,
        })?)
    }

    pub fn release_infrared(&self, code_set_id: String) -> Result<(), RemoteFailure> {
        Ok(self.engine.dispatch(ReleaseInfrared { code_set_id })?)
    }

    pub fn add_infrared_device(&self, name: String, code_set_id: String) -> Result<RemoteDevice, RemoteFailure> {
        Ok(self.engine.dispatch(AddInfraredDevice { name, code_set_id })?.into())
    }

    pub fn show_layout(&self, device_id: String) -> Result<RemoteLayout, RemoteFailure> {
        Ok(self.engine.dispatch(ShowLayout { device_id })?.into())
    }

    pub fn save_layout(&self, device_id: String, layout: RemoteLayout) -> Result<RemoteLayout, RemoteFailure> {
        let layout = Layout {
            base: layout.base,
            keys: layout.keys,
            hidden: layout.hidden,
        };
        Ok(self.engine.dispatch(SaveLayout { device_id, layout })?.into())
    }

    pub fn reset_layout(&self, device_id: String) -> Result<RemoteLayout, RemoteFailure> {
        Ok(self.engine.dispatch(ResetLayout { device_id })?.into())
    }

    pub fn set_sleep_timer(&self, device_id: String, minutes: u32) -> Result<i64, RemoteFailure> {
        Ok(self.engine.dispatch(SetSleepTimer { device_id, minutes })?)
    }

    pub fn cancel_sleep_timer(&self, device_id: String) -> Result<(), RemoteFailure> {
        Ok(self.engine.dispatch(CancelSleepTimer { device_id })?)
    }

    pub fn show_sleep_timer(&self, device_id: String) -> Result<RemoteSleep, RemoteFailure> {
        Ok(self.engine.dispatch(ShowSleepTimer { device_id })?.into())
    }

    pub fn finish_sleep_timer(&self, device_id: String, end: RemoteSleepEnd) -> Result<(), RemoteFailure> {
        let end = match end {
            RemoteSleepEnd::Sent => SleepEnd::Sent,
            RemoteSleepEnd::Failed { code } => SleepEnd::Failed(code),
            RemoteSleepEnd::Left => SleepEnd::Left,
        };
        Ok(self.engine.dispatch(FinishSleepTimer { device_id, end })?)
    }

    pub fn dismiss_sleep_outcome(&self, device_id: String) -> Result<(), RemoteFailure> {
        Ok(self.engine.dispatch(DismissSleepOutcome { device_id })?)
    }

    pub fn export_data(&self) -> Result<Vec<u8>, RemoteFailure> {
        Ok(self.engine.dispatch(ExportData)?)
    }

    pub fn import_data(&self, bytes: Vec<u8>) -> Result<RemoteDataImport, RemoteFailure> {
        Ok(self.engine.dispatch(ImportData { bytes })?.into())
    }

    pub fn list_families(&self) -> Result<Vec<RemoteFamily>, RemoteFailure> {
        Ok(self
            .engine
            .dispatch(ListFamilies)?
            .into_iter()
            .map(|(id, support)| RemoteFamily {
                id,
                support: support.id().to_owned(),
            })
            .collect())
    }

    pub fn check_compatibility(&self, family: String, has_emitter: bool) -> Result<RemoteCompatibility, RemoteFailure> {
        Ok(self.engine.dispatch(CheckCompatibility { family, has_emitter })?.into())
    }

    pub fn last_used_device(&self) -> Result<Option<String>, RemoteFailure> {
        Ok(self.engine.dispatch(LastUsedDevice)?)
    }

    #[frb(sync)]
    pub fn command_names(&self) -> Vec<String> {
        self.engine.command_names().into_iter().map(str::to_owned).collect()
    }
}
