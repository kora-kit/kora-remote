use brick_remote_domain::MAX_DEVICE_NAME_CHARS;
use brick_remote_domain::api::engine::{RemoteDevice, RemoteEngine};

use crate::open;

const SONY: &str = "sony-bravia";

fn add(engine: &RemoteEngine, name: &str, address: &str) -> Result<RemoteDevice, String> {
    engine
        .add_network_device(name.into(), SONY.into(), address.into(), None, None)
        .map_err(|failure| failure.code)
}

fn names(engine: &RemoteEngine) -> Vec<String> {
    engine.list_devices().unwrap().into_iter().map(|d| d.name).collect()
}

#[test]
fn saved_devices_persist_across_reopening_and_list_in_name_order() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    add(&engine, "Living room", "192.168.1.20").unwrap();
    add(&engine, "  bedroom ", "bedroom-tv.local").unwrap();
    drop(engine);
    assert_eq!(names(&open(&dir, 1).unwrap()), ["bedroom", "Living room"]);
}

#[test]
fn only_addresses_on_the_local_network_are_accepted() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    for local in [
        "10.0.0.5",
        "172.16.4.4",
        "192.168.0.9",
        "169.254.3.3",
        "127.0.0.1",
        "tv",
        "Den-TV.local.",
    ] {
        assert!(add(&engine, local, local).is_ok(), "{local}");
    }
    for public in ["8.8.8.8", "203.0.113.7", "tv.example.com"] {
        assert_eq!(
            add(&engine, "x", public).err().as_deref(),
            Some("remote.not_local_address"),
            "{public}"
        );
    }
    for malformed in ["", "   ", "192.168.1", "300.1.1.1", "tv_room", "-tv.local", "a..local"] {
        assert_eq!(
            add(&engine, "x", malformed).err().as_deref(),
            Some("remote.invalid_address"),
            "{malformed}"
        );
    }
    assert_eq!(engine.list_devices().unwrap().len(), 7);
}

#[test]
fn the_same_family_at_the_same_address_is_saved_only_once() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    add(&engine, "TV", "192.168.1.20").unwrap();
    assert_eq!(
        add(&engine, "Other", "192.168.1.20").err().as_deref(),
        Some("remote.duplicate")
    );
    assert_eq!(
        add(&engine, "Other", "TV.local").ok().map(|d| d.address),
        Some(Some("tv.local".into()))
    );
    assert_eq!(
        add(&engine, "Again", "tv.local").err().as_deref(),
        Some("remote.duplicate")
    );
}

#[test]
fn a_device_with_a_stable_identity_is_a_duplicate_wherever_it_moves() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let identity = Some("uuid:display-1".to_owned());
    engine
        .add_network_device("TV".into(), SONY.into(), "192.168.1.20".into(), identity.clone(), None)
        .unwrap();
    let moved = engine.add_network_device("TV".into(), SONY.into(), "192.168.1.99".into(), identity, None);
    assert_eq!(moved.err().map(|f| f.code).as_deref(), Some("remote.duplicate"));
}

#[test]
fn names_are_trimmed_and_limited_but_need_not_be_unique() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    add(&engine, "TV", "192.168.1.20").unwrap();
    add(&engine, "TV", "192.168.1.21").unwrap();
    for bad in ["   ".to_owned(), "x".repeat(MAX_DEVICE_NAME_CHARS + 1)] {
        assert_eq!(
            add(&engine, &bad, "192.168.1.22").err().as_deref(),
            Some("remote.invalid_name")
        );
    }
    assert_eq!(names(&engine), ["TV", "TV"]);
}

#[test]
fn an_unknown_family_or_hardware_address_is_refused_and_nothing_is_stored() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let unknown = engine.add_network_device("TV".into(), "other".into(), "192.168.1.20".into(), None, None);
    assert_eq!(unknown.err().map(|f| f.code).as_deref(), Some("remote.unknown_family"));
    let bad_mac = engine.add_network_device(
        "TV".into(),
        SONY.into(),
        "192.168.1.20".into(),
        None,
        Some("00:11:22".into()),
    );
    assert_eq!(
        bad_mac.err().map(|f| f.code).as_deref(),
        Some("remote.invalid_hardware_address")
    );
    assert!(engine.list_devices().unwrap().is_empty());
}

#[test]
fn renaming_changes_only_the_name_and_unknown_ids_are_not_found() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let tv = add(&engine, "TV", "192.168.1.20").unwrap();
    let renamed = engine.rename_device(tv.id.clone(), " Den ".into()).unwrap();
    assert_eq!(
        (renamed.id, renamed.name, renamed.address),
        (tv.id.clone(), "Den".into(), tv.address)
    );
    assert_eq!(
        engine
            .rename_device(tv.id, String::new())
            .err()
            .map(|f| f.code)
            .as_deref(),
        Some("remote.invalid_name")
    );
    assert_eq!(
        engine
            .rename_device("missing".into(), "X".into())
            .err()
            .map(|f| f.code)
            .as_deref(),
        Some("remote.not_found")
    );
}

#[test]
fn a_removed_device_is_gone_and_its_address_can_be_added_again() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let tv = add(&engine, "TV", "192.168.1.20").unwrap();
    engine.remove_device(tv.id.clone()).unwrap();
    assert!(engine.list_devices().unwrap().is_empty());
    assert_eq!(
        engine.remove_device(tv.id).err().map(|f| f.code).as_deref(),
        Some("remote.not_found")
    );
    assert!(add(&engine, "TV", "192.168.1.20").is_ok());
}
