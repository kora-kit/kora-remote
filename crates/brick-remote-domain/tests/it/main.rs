#![allow(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

mod bridge;
mod code_finder;
mod compat;
mod controls;
mod data;
mod devices;
mod discovery;
mod infrared;
mod layouts;
mod number_codes;
mod sleep;
mod sony;
mod wake;

use brick_remote_domain::REMOTE_SCHEMA;
use brick_remote_domain::api::engine::RemoteEngine;

fn path(dir: &tempfile::TempDir) -> String {
    dir.path().join("remote.db").to_string_lossy().into_owned()
}

fn open(dir: &tempfile::TempDir, key: u8) -> Result<RemoteEngine, String> {
    RemoteEngine::open(path(dir), vec![key; 32]).map_err(|failure| failure.code)
}

#[test]
fn remote_schema_matches_its_human_lock() {
    REMOTE_SCHEMA.verify().unwrap();
}

#[test]
fn a_database_reopens_with_its_key_and_refuses_any_other() {
    let dir = tempfile::tempdir().unwrap();
    let first = open(&dir, 1).unwrap().engine_info().unwrap();
    let again = open(&dir, 1).unwrap().engine_info().unwrap();
    assert_eq!(first.schema_version, again.schema_version);
    assert_eq!(open(&dir, 2).err().as_deref(), Some("storage.wrong_key"));
}

#[test]
fn a_malformed_key_fails_with_a_stable_code_and_creates_nothing_usable() {
    let dir = tempfile::tempdir().unwrap();
    assert_eq!(
        RemoteEngine::open(path(&dir), vec![1; 5])
            .err()
            .map(|f| f.code)
            .as_deref(),
        Some("storage.invalid_key")
    );
    assert!(open(&dir, 1).is_ok());
}
