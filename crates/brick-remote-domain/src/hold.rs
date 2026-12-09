use std::collections::HashMap;
use std::sync::{Arc, Mutex, MutexGuard};
use std::thread;
use std::time::Instant;

use brick_engine::{Command, CommandBus, CommandError, SharedStore};
use brick_remote_codec::key::Key;
use brick_remote_codec::sony::{self, Stage};

use crate::bridge::{self, Bridge};
use crate::control::load;
use crate::rejection::Rejection;
use crate::sony::{SonyClient, SonyPorts, rejection};

pub struct HoldKey {
    pub device_id: String,
    pub key: String,
}

impl Command for HoldKey {
    const NAME: &'static str = "remote.key.hold";
    type Output = ();
}

pub struct ReleaseKey {
    pub device_id: String,
    pub key: String,
}

impl Command for ReleaseKey {
    const NAME: &'static str = "remote.key.release";
    type Output = ();
}

pub struct CloseConnection {
    pub device_id: String,
}

impl Command for CloseConnection {
    const NAME: &'static str = "remote.connection.close";
    type Output = ();
}

type Gate = Arc<Mutex<bool>>;

fn locked<T>(mutex: &Mutex<T>) -> MutexGuard<'_, T> {
    match mutex.lock() {
        Ok(guard) => guard,
        Err(poisoned) => poisoned.into_inner(),
    }
}

struct Held {
    key: Key,
    stopped: Gate,
}

#[derive(Clone, Default)]
struct Holds(Arc<Mutex<HashMap<String, Held>>>);

impl Holds {
    fn start(&self, device_id: &str, key: Key) -> Gate {
        let stopped = Gate::default();
        let previous = locked(&self.0).insert(
            device_id.to_owned(),
            Held {
                key,
                stopped: stopped.clone(),
            },
        );
        if let Some(previous) = previous {
            *locked(&previous.stopped) = true;
        }
        stopped
    }

    fn release(&self, device_id: &str, key: Option<Key>) -> bool {
        let held = {
            let mut holds = locked(&self.0);
            let matches = holds
                .get(device_id)
                .is_some_and(|held| key.is_none_or(|key| held.key == key));
            if matches { holds.remove(device_id) } else { None }
        };
        match held {
            Some(held) => {
                let mut stopped = locked(&held.stopped);
                let was_running = !*stopped;
                *stopped = true;
                was_running
            }
            None => false,
        }
    }

    fn finish(&self, device_id: &str, gate: &Gate) {
        let mut holds = locked(&self.0);
        if holds
            .get(device_id)
            .is_some_and(|held| Arc::ptr_eq(&held.stopped, gate))
        {
            holds.remove(device_id);
        }
    }
}

pub fn register(
    bus: &mut CommandBus,
    store: &SharedStore,
    ports: SonyPorts,
    bridge: &Bridge,
) -> Result<(), CommandError> {
    let holds = Holds::default();
    let (s, h, b) = (store.clone(), holds.clone(), bridge.clone());
    bus.register(move |command: HoldKey| {
        type C = HoldKey;
        if let Some(target) = bridge::target::<C>(&s, &command.device_id)? {
            let key = Key::from_id(&command.key).ok_or_else(|| Rejection::UnknownKey.error::<C>())?;
            h.release(&command.device_id, None);
            let gate = h.start(&command.device_id, key);
            let timing = (ports.hold_interval, ports.hold_cap);
            return b
                .hold::<C>(&s, &command.device_id, &target, key, timing, gate.clone())
                .inspect_err(|_| h.finish(&command.device_id, &gate));
        }
        hold(&s, &h, &command, ports)
    })?;
    let h = holds.clone();
    bus.register(move |command: ReleaseKey| {
        let key = Key::from_id(&command.key).ok_or_else(|| Rejection::UnknownKey.error::<ReleaseKey>())?;
        if h.release(&command.device_id, Some(key)) {
            Ok(())
        } else {
            Err(Rejection::NotHeld.error::<ReleaseKey>())
        }
    })?;
    let b = bridge.clone();
    bus.register(move |command: CloseConnection| {
        holds.release(&command.device_id, None);
        b.close(&command.device_id);
        Ok(())
    })?;
    Ok(())
}

fn hold(store: &SharedStore, holds: &Holds, command: &HoldKey, ports: SonyPorts) -> Result<(), CommandError> {
    type C = HoldKey;
    let key = Key::from_id(&command.key).ok_or_else(|| Rejection::UnknownKey.error::<C>())?;
    let target = load::<C>(store, &command.device_id)?;
    let action = target
        .capabilities
        .action(key)
        .ok_or_else(|| Rejection::UnsupportedKey.error::<C>())?;
    let secret = target.secret.ok_or_else(|| Rejection::NotPaired.error::<C>())?;
    holds.release(&command.device_id, None);
    SonyClient::new(&target.address, ports, Some(&secret), Stage::Paired)
        .perform(&target.capabilities, &action)
        .map_err(|failure| rejection(failure).error::<C>())?;
    let gate = holds.start(&command.device_id, key);
    if !sony::repeats_on_hold(key) {
        return Ok(());
    }
    let (address, capabilities) = (target.address, target.capabilities);
    let device_id = command.device_id.clone();
    let holds = holds.clone();
    thread::spawn(move || {
        let started = Instant::now();
        let client = SonyClient::new(&address, ports, Some(&secret), Stage::Paired);
        loop {
            thread::sleep(ports.hold_interval);
            let mut stopped = locked(&gate);
            if *stopped {
                return;
            }
            if started.elapsed() >= ports.hold_cap || client.perform(&capabilities, &action).is_err() {
                *stopped = true;
                drop(stopped);
                holds.finish(&device_id, &gate);
                return;
            }
        }
    });
    Ok(())
}
