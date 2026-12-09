use std::collections::HashSet;
use std::time::{SystemTime, UNIX_EPOCH};

use brick_engine::sql::{Connection, OptionalExtension, params};
use brick_engine::{Command, CommandBus, CommandError, SharedStore, StorageError, Store};
use brick_remote_codec::key::Key;

use crate::rejection::Rejection;

pub const LAYOUT_BASES: [&str; 3] = ["full", "compact", "media"];
const LAYOUT_VERSION: i64 = 1;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Layout {
    pub base: String,
    pub keys: Vec<String>,
    pub hidden: Vec<String>,
}

impl Default for Layout {
    fn default() -> Self {
        Self {
            base: LAYOUT_BASES[0].to_owned(),
            keys: Vec::new(),
            hidden: Vec::new(),
        }
    }
}

pub struct ShowLayout {
    pub device_id: String,
}

impl Command for ShowLayout {
    const NAME: &'static str = "remote.layout.show";
    type Output = Layout;
}

pub struct SaveLayout {
    pub device_id: String,
    pub layout: Layout,
}

impl Command for SaveLayout {
    const NAME: &'static str = "remote.layout.save";
    type Output = Layout;
}

pub struct ResetLayout {
    pub device_id: String,
}

impl Command for ResetLayout {
    const NAME: &'static str = "remote.layout.reset";
    type Output = Layout;
}

pub fn register(bus: &mut CommandBus, store: &SharedStore) -> Result<(), CommandError> {
    let s = store.clone();
    bus.register(move |command: ShowLayout| show(&s, &command.device_id))?;
    let s = store.clone();
    bus.register(move |command: SaveLayout| save(&s, command))?;
    let s = store.clone();
    bus.register(move |command: ResetLayout| reset(&s, &command.device_id))?;
    Ok(())
}

fn known_keys<C: Command>(keys: &[String], seen: &mut HashSet<String>) -> Result<Vec<String>, CommandError> {
    keys.iter()
        .map(|key| {
            if Key::from_id(key).is_none() || !seen.insert(key.clone()) {
                return Err(Rejection::InvalidLayout.error::<C>());
            }
            Ok(key.clone())
        })
        .collect()
}

pub(crate) fn valid<C: Command>(layout: &Layout) -> Result<Layout, CommandError> {
    if !LAYOUT_BASES.contains(&layout.base.as_str()) {
        return Err(Rejection::InvalidLayout.error::<C>());
    }
    let mut seen = HashSet::new();
    Ok(Layout {
        base: layout.base.clone(),
        keys: known_keys::<C>(&layout.keys, &mut seen)?,
        hidden: known_keys::<C>(&layout.hidden, &mut seen)?,
    })
}

fn device_exists(store: &Store, device_id: &str) -> Result<bool, StorageError> {
    Ok(store
        .connection()
        .query_row(
            "SELECT 1 FROM remote_devices WHERE id = ?1;",
            params![device_id],
            |_| Ok(()),
        )
        .optional()?
        .is_some())
}

fn read_keys(text: &str) -> Vec<String> {
    serde_json::from_str::<Vec<String>>(text)
        .unwrap_or_default()
        .into_iter()
        .filter(|key| Key::from_id(key).is_some())
        .collect()
}

fn show(store: &SharedStore, device_id: &str) -> Result<Layout, CommandError> {
    show_for::<ShowLayout>(store, device_id)
}

pub(crate) fn show_for<C: Command>(store: &SharedStore, device_id: &str) -> Result<Layout, CommandError> {
    let found = store.command::<C, _>(|store| {
        if !device_exists(store, device_id)? {
            return Ok(None);
        }
        let row = store
            .connection()
            .query_row(
                "SELECT base, keys, hidden FROM remote_layouts WHERE device_id = ?1;",
                params![device_id],
                |row| {
                    Ok((
                        row.get::<_, String>(0)?,
                        row.get::<_, String>(1)?,
                        row.get::<_, String>(2)?,
                    ))
                },
            )
            .optional()?;
        Ok(Some(row.map_or_else(Layout::default, |(base, keys, hidden)| Layout {
            base,
            keys: read_keys(&keys),
            hidden: read_keys(&hidden),
        })))
    })?;
    found.ok_or_else(|| Rejection::NotFound.error::<C>())
}

pub(crate) fn insert(connection: &Connection, device_id: &str, layout: &Layout, at: i64) -> Result<(), StorageError> {
    let keys = serde_json::to_string(&layout.keys).unwrap_or_else(|_| "[]".to_owned());
    let hidden = serde_json::to_string(&layout.hidden).unwrap_or_else(|_| "[]".to_owned());
    connection.execute(
        "INSERT INTO remote_layouts (device_id, keys, version, updated_at, base, hidden) \
         VALUES (?1, ?2, ?3, ?4, ?5, ?6) \
         ON CONFLICT (device_id) DO UPDATE SET keys = ?2, version = ?3, updated_at = ?4, base = ?5, hidden = ?6;",
        params![device_id, keys, LAYOUT_VERSION, at, layout.base, hidden],
    )?;
    Ok(())
}

fn save(store: &SharedStore, command: SaveLayout) -> Result<Layout, CommandError> {
    type C = SaveLayout;
    let layout = valid::<C>(&command.layout)?;
    let saved = store.command::<C, _>(|store| {
        if !device_exists(store, &command.device_id)? {
            return Ok(false);
        }
        insert(store.connection(), &command.device_id, &layout, now())?;
        Ok(true)
    })?;
    if saved {
        Ok(layout)
    } else {
        Err(Rejection::NotFound.error::<C>())
    }
}

fn reset(store: &SharedStore, device_id: &str) -> Result<Layout, CommandError> {
    type C = ResetLayout;
    let found = store.command::<C, _>(|store| {
        if !device_exists(store, device_id)? {
            return Ok(false);
        }
        store
            .connection()
            .execute("DELETE FROM remote_layouts WHERE device_id = ?1;", params![device_id])?;
        Ok(true)
    })?;
    if found {
        Ok(Layout::default())
    } else {
        Err(Rejection::NotFound.error::<C>())
    }
}

fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |d| i64::try_from(d.as_secs()).unwrap_or(i64::MAX))
}
