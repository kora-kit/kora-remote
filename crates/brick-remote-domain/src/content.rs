use std::collections::HashMap;
use std::sync::{Arc, Mutex, MutexGuard};

use brick_engine::{Command, CommandBus, CommandError, SharedStore};
use brick_remote_codec::sony::{self, Call, Failure, Listed, Rpc, Stage};

use crate::bridge::{self, Bridge};
use crate::control::{Target, load};
use crate::rejection::Rejection;
use crate::sony::{SonyClient, SonyPorts, rejection};

pub const MAX_TEXT_CHARS: usize = 1000;

pub struct SendText {
    pub device_id: String,
    pub text: String,
}

impl Command for SendText {
    const NAME: &'static str = "remote.text.send";
    type Output = ();
}

pub struct ListApps {
    pub device_id: String,
}

impl Command for ListApps {
    const NAME: &'static str = "remote.app.list";
    type Output = Vec<Listed>;
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Launch {
    Launched,
    Requested,
}

pub struct LaunchApp {
    pub device_id: String,
    pub reference: String,
}

impl Command for LaunchApp {
    const NAME: &'static str = "remote.app.launch";
    type Output = Launch;
}

pub struct ListInputs {
    pub device_id: String,
}

impl Command for ListInputs {
    const NAME: &'static str = "remote.input.list";
    type Output = Vec<Listed>;
}

pub struct ChooseInput {
    pub device_id: String,
    pub reference: String,
}

impl Command for ChooseInput {
    const NAME: &'static str = "remote.input.choose";
    type Output = ();
}

#[derive(Clone, Default)]
struct Listings(Arc<Mutex<HashMap<String, Vec<String>>>>);

impl Listings {
    fn lock(&self) -> MutexGuard<'_, HashMap<String, Vec<String>>> {
        match self.0.lock() {
            Ok(guard) => guard,
            Err(poisoned) => poisoned.into_inner(),
        }
    }

    fn remember(&self, device_id: &str, listed: &[Listed]) {
        let uris = listed.iter().map(|entry| entry.uri.clone()).collect();
        self.lock().insert(device_id.to_owned(), uris);
    }

    fn contains(&self, device_id: &str, reference: &str) -> bool {
        self.lock()
            .get(device_id)
            .is_some_and(|uris| uris.iter().any(|uri| uri == reference))
    }
}

pub fn register(
    bus: &mut CommandBus,
    store: &SharedStore,
    ports: SonyPorts,
    bridge: &Bridge,
) -> Result<(), CommandError> {
    let (apps, inputs) = (Listings::default(), Listings::default());
    let (s, b) = (store.clone(), bridge.clone());
    bus.register(move |command: SendText| {
        type C = SendText;
        if let Some(target) = bridge::target::<C>(&s, &command.device_id)? {
            let text = clean_text(&command.text).ok_or_else(|| Rejection::InvalidText.error::<C>())?;
            return b.send_text::<C>(&s, &command.device_id, &target, &text);
        }
        send_text(&s, &command, ports)
    })?;
    let (s, l, b) = (store.clone(), apps.clone(), bridge.clone());
    bus.register(move |command: ListApps| {
        if let Some(target) = bridge::target::<ListApps>(&s, &command.device_id)? {
            let listed = b.apps::<ListApps>(&s, &command.device_id, &target)?;
            l.remember(&command.device_id, &listed);
            return Ok(listed);
        }
        list::<ListApps>(
            &s,
            &l,
            &command.device_id,
            ports,
            Rpc::application_list(),
            sony::applications,
        )
    })?;
    let (s, b) = (store.clone(), bridge.clone());
    bus.register(move |command: LaunchApp| {
        type C = LaunchApp;
        if let Some(target) = bridge::target::<C>(&s, &command.device_id)? {
            if !apps.contains(&command.device_id, &command.reference) {
                return Err(Rejection::NotListed.error::<C>());
            }
            b.launch::<C>(&s, &command.device_id, &target, &command.reference)?;
            return Ok(Launch::Requested);
        }
        launch(&s, &apps, &command, ports)
    })?;
    let (s, l) = (store.clone(), inputs.clone());
    bus.register(move |command: ListInputs| {
        list::<ListInputs>(&s, &l, &command.device_id, ports, Rpc::external_inputs(), sony::inputs)
    })?;
    let s = store.clone();
    bus.register(move |command: ChooseInput| choose_input(&s, &inputs, &command, ports))?;
    Ok(())
}

fn paired<C: Command>(store: &SharedStore, device_id: &str, rpc: &Rpc) -> Result<(Target, String), CommandError> {
    let target = load::<C>(store, device_id)?;
    if !target.capabilities.has(rpc) {
        return Err(Rejection::Unsupported.error::<C>());
    }
    let secret = target.secret.clone().ok_or_else(|| Rejection::NotPaired.error::<C>())?;
    Ok((target, secret))
}

fn call<C: Command>(
    target: &Target,
    secret: &str,
    ports: SonyPorts,
    rpc: &Rpc,
    kind: Call,
) -> Result<Vec<serde_json::Value>, CommandError> {
    SonyClient::new(&target.address, ports, Some(secret), Stage::Paired)
        .call(rpc, kind)
        .map_err(|failure| rejection(failure).error::<C>())
}

fn clean_text(text: &str) -> Option<String> {
    let cleaned: String = text
        .chars()
        .filter(|c| !c.is_control() || matches!(c, '\n' | '\r'))
        .collect();
    let count = cleaned.chars().count();
    (1..=MAX_TEXT_CHARS).contains(&count).then_some(cleaned)
}

fn send_text(store: &SharedStore, command: &SendText, ports: SonyPorts) -> Result<(), CommandError> {
    type C = SendText;
    let text = clean_text(&command.text).ok_or_else(|| Rejection::InvalidText.error::<C>())?;
    let rpc = Rpc::set_text_form(&text);
    let (target, secret) = paired::<C>(store, &command.device_id, &rpc)?;
    call::<C>(&target, &secret, ports, &rpc, Call::Text).map(drop)
}

fn list<C: Command<Output = Vec<Listed>>>(
    store: &SharedStore,
    listings: &Listings,
    device_id: &str,
    ports: SonyPorts,
    rpc: Rpc,
    parse: fn(&[serde_json::Value]) -> Vec<Listed>,
) -> Result<Vec<Listed>, CommandError> {
    let (target, secret) = paired::<C>(store, device_id, &rpc)?;
    let listed = parse(&call::<C>(&target, &secret, ports, &rpc, Call::General)?);
    listings.remember(device_id, &listed);
    Ok(listed)
}

fn launch(store: &SharedStore, apps: &Listings, command: &LaunchApp, ports: SonyPorts) -> Result<Launch, CommandError> {
    type C = LaunchApp;
    if !apps.contains(&command.device_id, &command.reference) {
        return Err(Rejection::NotListed.error::<C>());
    }
    let rpc = Rpc::set_active_app(&command.reference);
    let (target, secret) = paired::<C>(store, &command.device_id, &rpc)?;
    match SonyClient::new(&target.address, ports, Some(&secret), Stage::Paired).call(&rpc, Call::General) {
        Ok(_) => Ok(Launch::Launched),
        Err(Failure::LaunchRequested) => Ok(Launch::Requested),
        Err(failure) => Err(rejection(failure).error::<C>()),
    }
}

fn choose_input(
    store: &SharedStore,
    inputs: &Listings,
    command: &ChooseInput,
    ports: SonyPorts,
) -> Result<(), CommandError> {
    type C = ChooseInput;
    if !inputs.contains(&command.device_id, &command.reference) {
        return Err(Rejection::NotListed.error::<C>());
    }
    let rpc = Rpc::set_play_content(&command.reference);
    let (target, secret) = paired::<C>(store, &command.device_id, &rpc)?;
    call::<C>(&target, &secret, ports, &rpc, Call::General).map(drop)
}
