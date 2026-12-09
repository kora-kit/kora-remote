use std::collections::HashMap;
use std::sync::{Arc, Mutex, MutexGuard};
use std::thread;
use std::time::{Duration, SystemTime, UNIX_EPOCH};

use brick_engine::sql::{OptionalExtension, params};
use brick_engine::{Command, CommandBus, CommandError, SharedStore, StorageError};
use brick_remote_codec::key::Key;
use brick_remote_codec::sony::{Failure, Stage};
use uuid::Uuid;

use crate::control::{Target, load};
use crate::infrared::load_file;
use crate::rejection::Rejection;
use crate::sony::{KeyAction, SonyClient, SonyPorts, rejection};

pub const MIN_SLEEP_MINUTES: u32 = 1;
pub const MAX_SLEEP_MINUTES: u32 = 240;
const STEP: Duration = Duration::from_millis(250);
const LATE_MS: i64 = 30_000;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum SleepOutcome {
    Sent,
    AlreadyOff,
    AppClosed,
    Failed(String),
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum SleepStatus {
    None,
    Running { ends_at_ms: i64, by_app: bool },
    Ended(SleepOutcome),
}

pub struct SetSleepTimer {
    pub device_id: String,
    pub minutes: u32,
}

impl Command for SetSleepTimer {
    const NAME: &'static str = "remote.sleep.set";
    type Output = i64;
}

pub struct CancelSleepTimer {
    pub device_id: String,
}

impl Command for CancelSleepTimer {
    const NAME: &'static str = "remote.sleep.cancel";
    type Output = ();
}

pub struct ShowSleepTimer {
    pub device_id: String,
}

impl Command for ShowSleepTimer {
    const NAME: &'static str = "remote.sleep.show";
    type Output = SleepStatus;
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum SleepEnd {
    Sent,
    Failed(String),
    Left,
}

pub struct FinishSleepTimer {
    pub device_id: String,
    pub end: SleepEnd,
}

impl Command for FinishSleepTimer {
    const NAME: &'static str = "remote.sleep.finish";
    type Output = ();
}

pub struct DismissSleepOutcome {
    pub device_id: String,
}

impl Command for DismissSleepOutcome {
    const NAME: &'static str = "remote.sleep.dismiss";
    type Output = ();
}

type Outcomes = Arc<Mutex<HashMap<String, SleepOutcome>>>;

fn locked<T>(mutex: &Mutex<T>) -> MutexGuard<'_, T> {
    match mutex.lock() {
        Ok(guard) => guard,
        Err(poisoned) => poisoned.into_inner(),
    }
}

pub fn register(bus: &mut CommandBus, store: &SharedStore, ports: SonyPorts) -> Result<(), CommandError> {
    let outcomes: Outcomes = Arc::default();
    for device_id in leftovers(store)? {
        locked(&outcomes).insert(device_id, SleepOutcome::AppClosed);
    }
    let (s, o) = (store.clone(), outcomes.clone());
    bus.register(move |command: SetSleepTimer| set(&s, &o, command, ports))?;
    let (s, o) = (store.clone(), outcomes.clone());
    bus.register(move |command: CancelSleepTimer| cancel(&s, &o, &command.device_id))?;
    let (s, o) = (store.clone(), outcomes.clone());
    bus.register(move |command: ShowSleepTimer| show(&s, &o, &command.device_id))?;
    let (s, o) = (store.clone(), outcomes.clone());
    bus.register(move |command: FinishSleepTimer| finish_from_app(&s, &o, command))?;
    let o = outcomes;
    bus.register(move |command: DismissSleepOutcome| {
        locked(&o).remove(&command.device_id);
        Ok(())
    })?;
    Ok(())
}

fn leftovers(store: &SharedStore) -> Result<Vec<String>, CommandError> {
    store.command::<ShowSleepTimer, _>(|store| {
        store.transaction(|tx| {
            let mut statement = tx.prepare("SELECT device_id FROM remote_sleep_timers;")?;
            let ids = statement
                .query_map([], |row| row.get::<_, String>(0))?
                .collect::<Result<Vec<_>, _>>()?;
            drop(statement);
            tx.execute("DELETE FROM remote_sleep_timers;", [])?;
            Ok(ids)
        })
    })
}

fn power_off(target: &Target) -> Option<KeyAction> {
    target.capabilities.action(Key::PowerOff)
}

fn set(
    store: &SharedStore,
    outcomes: &Outcomes,
    command: SetSleepTimer,
    ports: SonyPorts,
) -> Result<i64, CommandError> {
    type C = SetSleepTimer;
    if !(MIN_SLEEP_MINUTES..=MAX_SLEEP_MINUTES).contains(&command.minutes) {
        return Err(Rejection::InvalidTime.error::<C>());
    }
    let length = ports.sleep_minute.saturating_mul(command.minutes);
    let ends_at_ms = now_ms().saturating_add(i64::try_from(length.as_millis()).unwrap_or(i64::MAX));
    if let Some(code_set_id) = infrared_code_set::<C>(store, &command.device_id)? {
        let file = load_file::<C>(store, &code_set_id)?;
        if !file.codes.iter().any(|code| code.key == Key::PowerOff) {
            return Err(Rejection::UnsupportedKey.error::<C>());
        }
        record(
            store,
            outcomes,
            &command.device_id,
            &Uuid::now_v7().to_string(),
            ends_at_ms,
        )?;
        return Ok(ends_at_ms);
    }
    let target = load::<C>(store, &command.device_id)?;
    power_off(&target).ok_or_else(|| Rejection::UnsupportedKey.error::<C>())?;
    let secret = target
        .secret
        .as_deref()
        .ok_or_else(|| Rejection::NotPaired.error::<C>())?;
    let client = SonyClient::new(&target.address, ports, Some(secret), Stage::Paired);
    match client.is_active() {
        Ok(true) => {}
        Ok(false) => return Err(Rejection::Asleep.error::<C>()),
        Err(failure) => return Err(rejection(failure).error::<C>()),
    }
    let timer_id = Uuid::now_v7().to_string();
    record(store, outcomes, &command.device_id, &timer_id, ends_at_ms)?;
    let (store, outcomes, device_id) = (store.clone(), outcomes.clone(), command.device_id);
    thread::spawn(move || {
        loop {
            let left = ends_at_ms.saturating_sub(now_ms());
            if left <= 0 {
                break;
            }
            thread::sleep(Duration::from_millis(u64::try_from(left).unwrap_or(0)).min(STEP));
            if !still_set(&store, &device_id, &timer_id).unwrap_or(false) {
                return;
            }
        }
        if !still_set(&store, &device_id, &timer_id).unwrap_or(false) {
            return;
        }
        let outcome = if now_ms() > ends_at_ms.saturating_add(LATE_MS) {
            SleepOutcome::AppClosed
        } else {
            finish(&store, &device_id, ports)
        };
        let mut known = locked(&outcomes);
        known.insert(device_id.clone(), outcome);
        if !take(&store, &device_id, &timer_id).unwrap_or(false) {
            known.remove(&device_id);
        }
    });
    Ok(ends_at_ms)
}

fn record(
    store: &SharedStore,
    outcomes: &Outcomes,
    device_id: &str,
    timer_id: &str,
    ends_at_ms: i64,
) -> Result<(), CommandError> {
    store.command::<SetSleepTimer, _>(|store| {
        store.connection().execute(
            "INSERT INTO remote_sleep_timers (device_id, timer_id, ends_at_ms, created_at) VALUES (?1, ?2, ?3, ?4) \
             ON CONFLICT (device_id) DO UPDATE SET timer_id = ?2, ends_at_ms = ?3, created_at = ?4;",
            params![device_id, timer_id, ends_at_ms, now_ms() / 1000],
        )?;
        Ok(())
    })?;
    locked(outcomes).remove(device_id);
    Ok(())
}

fn infrared_code_set<C: Command>(store: &SharedStore, device_id: &str) -> Result<Option<String>, CommandError> {
    let found = store.command::<C, _>(|store| {
        Ok(store
            .connection()
            .query_row(
                "SELECT transport, ir_code_set_id FROM remote_devices WHERE id = ?1;",
                params![device_id],
                |row| Ok((row.get::<_, String>(0)?, row.get::<_, Option<String>>(1)?)),
            )
            .optional()?)
    })?;
    match found {
        None => Err(Rejection::NotFound.error::<C>()),
        Some((transport, code_set)) if transport == "infrared" => {
            code_set.map(Some).ok_or_else(|| Rejection::NotFound.error::<C>())
        }
        Some(_) => Ok(None),
    }
}

fn finish_from_app(store: &SharedStore, outcomes: &Outcomes, command: FinishSleepTimer) -> Result<(), CommandError> {
    type C = FinishSleepTimer;
    let removed = store.command::<C, _>(|store| {
        Ok(store.connection().execute(
            "DELETE FROM remote_sleep_timers WHERE device_id = ?1;",
            params![command.device_id],
        )?)
    })?;
    if removed == 0 {
        return Err(Rejection::NoTimer.error::<C>());
    }
    let outcome = match command.end {
        SleepEnd::Sent => SleepOutcome::Sent,
        SleepEnd::Failed(code) => SleepOutcome::Failed(code),
        SleepEnd::Left => SleepOutcome::AppClosed,
    };
    locked(outcomes).insert(command.device_id, outcome);
    Ok(())
}

fn still_set(store: &SharedStore, device_id: &str, timer_id: &str) -> Result<bool, CommandError> {
    store.command::<ShowSleepTimer, _>(|store| {
        Ok(store
            .connection()
            .query_row(
                "SELECT 1 FROM remote_sleep_timers WHERE device_id = ?1 AND timer_id = ?2;",
                params![device_id, timer_id],
                |_| Ok(()),
            )
            .optional()?
            .is_some())
    })
}

fn take(store: &SharedStore, device_id: &str, timer_id: &str) -> Result<bool, CommandError> {
    store.command::<ShowSleepTimer, _>(|store| {
        Ok(store.connection().execute(
            "DELETE FROM remote_sleep_timers WHERE device_id = ?1 AND timer_id = ?2;",
            params![device_id, timer_id],
        )? == 1)
    })
}

fn finish(store: &SharedStore, device_id: &str, ports: SonyPorts) -> SleepOutcome {
    type C = SetSleepTimer;
    let failed = |rejection: Rejection| SleepOutcome::Failed(rejection.code().to_owned());
    let Ok(target) = load::<C>(store, device_id) else {
        return failed(Rejection::NotFound);
    };
    let Some(action) = power_off(&target) else {
        return failed(Rejection::UnsupportedKey);
    };
    let Some(secret) = target.secret.as_deref() else {
        return failed(Rejection::NotPaired);
    };
    let client = SonyClient::new(&target.address, ports, Some(secret), Stage::Paired);
    match client.is_active() {
        Ok(true) => {}
        Ok(false) | Err(Failure::Asleep) => return SleepOutcome::AlreadyOff,
        Err(failure) => return failed(rejection(failure)),
    }
    match client.perform(&target.capabilities, &action) {
        Ok(()) => SleepOutcome::Sent,
        Err(failure) => failed(rejection(failure)),
    }
}

fn cancel(store: &SharedStore, outcomes: &Outcomes, device_id: &str) -> Result<(), CommandError> {
    type C = CancelSleepTimer;
    load::<C>(store, device_id)?;
    let removed = store.command::<C, _>(|store| {
        Ok(store.connection().execute(
            "DELETE FROM remote_sleep_timers WHERE device_id = ?1;",
            params![device_id],
        )?)
    })?;
    locked(outcomes).remove(device_id);
    if removed == 0 {
        return Err(Rejection::NoTimer.error::<C>());
    }
    Ok(())
}

fn show(store: &SharedStore, outcomes: &Outcomes, device_id: &str) -> Result<SleepStatus, CommandError> {
    type C = ShowSleepTimer;
    let running = store.command::<C, _>(|store| {
        let transport = store
            .connection()
            .query_row(
                "SELECT transport FROM remote_devices WHERE id = ?1;",
                params![device_id],
                |row| row.get::<_, String>(0),
            )
            .optional()?;
        let ends = store
            .connection()
            .query_row(
                "SELECT ends_at_ms FROM remote_sleep_timers WHERE device_id = ?1;",
                params![device_id],
                |row| row.get::<_, i64>(0),
            )
            .optional()?;
        Ok::<_, StorageError>((transport, ends))
    })?;
    match running {
        (None, _) => Err(Rejection::NotFound.error::<C>()),
        (Some(transport), Some(ends_at_ms)) => Ok(SleepStatus::Running {
            ends_at_ms,
            by_app: transport == "infrared",
        }),
        (Some(_), None) => Ok(locked(outcomes)
            .get(device_id)
            .cloned()
            .map_or(SleepStatus::None, SleepStatus::Ended)),
    }
}

fn now_ms() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |d| i64::try_from(d.as_millis()).unwrap_or(i64::MAX))
}
