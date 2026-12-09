use brick_remote_domain::api::engine::{RemoteEngine, RemoteLayout};

use crate::open;

fn device(engine: &RemoteEngine) -> String {
    engine
        .add_network_device("Lounge".into(), "sony-bravia".into(), "192.168.1.20".into(), None, None)
        .unwrap()
        .id
}

fn layout(base: &str, keys: &[&str], hidden: &[&str]) -> RemoteLayout {
    RemoteLayout {
        base: base.into(),
        keys: keys.iter().map(|&key| key.into()).collect(),
        hidden: hidden.iter().map(|&key| key.into()).collect(),
    }
}

#[test]
fn a_device_without_a_saved_layout_uses_the_full_default() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let id = device(&engine);
    assert_eq!(engine.show_layout(id).unwrap(), layout("full", &[], &[]));
}

#[test]
fn a_saved_layout_keeps_its_order_and_hidden_keys_across_reopening() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let id = device(&engine);
    let saved = layout("media", &["mute", "select", "up"], &["power_toggle"]);
    engine.save_layout(id.clone(), saved.clone()).unwrap();
    drop(engine);
    assert_eq!(open(&dir, 1).unwrap().show_layout(id).unwrap(), saved);
}

#[test]
fn resetting_returns_the_default_and_forgets_the_saved_layout() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let id = device(&engine);
    engine
        .save_layout(id.clone(), layout("compact", &["mute"], &["up"]))
        .unwrap();
    assert_eq!(engine.reset_layout(id.clone()).unwrap(), layout("full", &[], &[]));
    assert_eq!(engine.show_layout(id).unwrap(), layout("full", &[], &[]));
}

#[test]
fn a_layout_with_unknown_repeated_or_contradictory_keys_is_refused_and_changes_nothing() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let id = device(&engine);
    let kept = layout("compact", &["mute"], &[]);
    engine.save_layout(id.clone(), kept.clone()).unwrap();
    for bad in [
        layout("tiny", &[], &[]),
        layout("full", &["volume_loud"], &[]),
        layout("full", &["mute", "mute"], &[]),
        layout("full", &["mute"], &["mute"]),
    ] {
        let failure = engine.save_layout(id.clone(), bad).unwrap_err();
        assert_eq!(failure.code, "remote.invalid_layout");
    }
    assert_eq!(engine.show_layout(id).unwrap(), kept);
}

#[test]
fn layouts_of_a_missing_device_are_not_found() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    for failure in [
        engine.show_layout("nobody".into()).unwrap_err(),
        engine
            .save_layout("nobody".into(), layout("full", &[], &[]))
            .unwrap_err(),
        engine.reset_layout("nobody".into()).unwrap_err(),
    ] {
        assert_eq!(failure.code, "remote.not_found");
    }
}

#[test]
fn removing_a_device_removes_its_layout() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let id = device(&engine);
    engine.save_layout(id.clone(), layout("media", &[], &[])).unwrap();
    engine.remove_device(id.clone()).unwrap();
    assert_eq!(engine.show_layout(id).unwrap_err().code, "remote.not_found");
}
