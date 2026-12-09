use std::thread;
use std::time::Duration;

use brick_remote_domain::api::engine::{RemoteChallenge, RemoteConnection, RemoteEngine, SonyPorts};
use brick_remote_sim::{AdbDevice, AdbDeviceConfig};

use crate::path;

struct Rig {
    _dir: tempfile::TempDir,
    device: AdbDevice,
    engine: RemoteEngine,
    id: String,
}

fn rig(config: AdbDeviceConfig) -> Rig {
    let dir = tempfile::tempdir().unwrap();
    let device = AdbDevice::start(config);
    let ports = SonyPorts {
        hold_interval: Duration::from_millis(50),
        hold_cap: Duration::from_millis(400),
        bridge_approval: Duration::from_millis(500),
        bridge_port: Some(device.address().port()),
        ..SonyPorts::default()
    };
    let engine = RemoteEngine::open_with_ports(&path(&dir), &[1; 32], ports).unwrap();
    let id = engine
        .add_bridge_device("Den".into(), "fire-tv".into(), "127.0.0.1".into(), 5555)
        .unwrap()
        .id;
    Rig {
        _dir: dir,
        device,
        engine,
        id,
    }
}

fn approved() -> Rig {
    let rig = rig(AdbDeviceConfig::default());
    rig.engine.complete_pairing(rig.id.clone(), String::new()).unwrap();
    rig
}

fn code<T: std::fmt::Debug>(result: Result<T, brick_remote_domain::api::engine::RemoteFailure>) -> String {
    result.unwrap_err().code
}

#[test]
fn pairing_asks_the_user_to_accept_on_the_device() {
    let rig = rig(AdbDeviceConfig::default());
    assert_eq!(
        rig.engine.begin_pairing(rig.id.clone()).unwrap(),
        RemoteChallenge::AcceptOnDevice
    );
}

#[test]
fn an_unknown_phone_signs_once_then_offers_its_key_once() {
    let rig = approved();
    let seen = rig.device.config();
    assert_eq!((seen.signatures, seen.public_keys), (1, 1));
    assert_eq!(seen.known_keys.len(), 1);
}

#[test]
fn a_remembered_phone_connects_with_one_signature_and_no_prompt() {
    let rig = approved();
    rig.engine.close_connection(rig.id.clone()).unwrap();
    let connection = rig.engine.open_connection(rig.id.clone()).unwrap();
    assert!(matches!(
        connection,
        RemoteConnection::Ready {
            text: true,
            apps: true,
            inputs: false,
            ..
        }
    ));
    let seen = rig.device.config();
    assert_eq!((seen.signatures, seen.public_keys), (2, 1));
}

#[test]
fn opening_an_unapproved_device_asks_for_pairing_without_prompting() {
    let rig = rig(AdbDeviceConfig::default());
    assert_eq!(
        rig.engine.open_connection(rig.id.clone()).unwrap(),
        RemoteConnection::NeedsPairing
    );
    assert_eq!(rig.device.config().public_keys, 0);
}

#[test]
fn a_refused_prompt_reports_not_approved() {
    let rig = rig(AdbDeviceConfig {
        approve: false,
        ..AdbDeviceConfig::default()
    });
    assert_eq!(
        code(rig.engine.complete_pairing(rig.id.clone(), String::new())),
        "remote.not_approved"
    );
}

#[test]
fn a_device_asking_for_an_encrypted_link_asks_for_code_pairing() {
    let rig = rig(AdbDeviceConfig {
        tls: true,
        ..AdbDeviceConfig::default()
    });
    assert_eq!(
        code(rig.engine.complete_pairing(rig.id.clone(), String::new())),
        "remote.pair_with_code"
    );
}

#[test]
fn a_corrupt_header_reports_a_protocol_error() {
    let rig = rig(AdbDeviceConfig::default());
    rig.engine.complete_pairing(rig.id.clone(), String::new()).unwrap();
    rig.engine.close_connection(rig.id.clone()).unwrap();
    rig.device.update(|config| config.corrupt_connect = true);
    assert_eq!(
        code(rig.engine.open_connection(rig.id.clone())),
        "remote.protocol_error"
    );
}

#[test]
fn a_device_with_debugging_off_says_so_rather_than_unreachable() {
    let rig = rig(AdbDeviceConfig {
        debugging: false,
        ..AdbDeviceConfig::default()
    });
    assert_eq!(
        rig.engine.open_connection(rig.id.clone()).unwrap(),
        RemoteConnection::DebuggingOff
    );
    assert_eq!(
        code(rig.engine.complete_pairing(rig.id.clone(), String::new())),
        "remote.debugging_off"
    );
}

#[test]
fn nothing_listening_is_unreachable() {
    let rig = rig(AdbDeviceConfig::default());
    let port = rig.device.address().port();
    drop(rig.device);
    let dir = tempfile::tempdir().unwrap();
    let ports = SonyPorts {
        bridge_port: Some(port),
        ..SonyPorts::default()
    };
    let engine = RemoteEngine::open_with_ports(&path(&dir), &[1; 32], ports).unwrap();
    let id = engine
        .add_bridge_device("Den".into(), "android-tv".into(), "127.0.0.1".into(), 5555)
        .unwrap()
        .id;
    assert_eq!(
        engine.open_connection(id).unwrap(),
        RemoteConnection::Unreachable { can_wake: false }
    );
}

#[test]
fn every_message_is_well_formed_and_small_before_the_device_connects() {
    let rig = approved();
    rig.engine.press_key(rig.id.clone(), "home".into()).unwrap();
    let seen = rig.device.config().seen;
    assert!(!seen.is_empty());
    assert!(seen.iter().all(|m| m.check_word_ok && m.checksum_ok));
    assert!(seen.iter().filter(|m| m.before_connect).all(|m| m.length <= 4096));
    assert!(seen.iter().all(|m| !m.stream_writes_without_ready));
}

#[test]
fn an_original_version_device_gets_the_byte_sum_on_every_message() {
    let rig = rig(AdbDeviceConfig {
        version: 0x0100_0000,
        ..AdbDeviceConfig::default()
    });
    rig.engine.complete_pairing(rig.id.clone(), String::new()).unwrap();
    rig.engine.press_key(rig.id.clone(), "home".into()).unwrap();
    let seen = rig.device.config().seen;
    assert!(seen.iter().any(|m| !m.before_connect));
    assert!(seen.iter().all(|m| m.checksum_ok));
}

#[test]
fn keys_text_and_launches_send_only_listed_shell_commands() {
    let rig = approved();
    rig.engine.press_key(rig.id.clone(), "volume_up".into()).unwrap();
    rig.engine.send_text(rig.id.clone(), "hi there".into()).unwrap();
    let apps = rig.engine.list_apps(rig.id.clone()).unwrap();
    assert_eq!(apps.len(), 2);
    rig.engine
        .launch_app(rig.id.clone(), apps[0].reference.clone())
        .unwrap();
    let commands = rig.device.config().commands;
    assert_eq!(commands[0], "input keyevent 24");
    assert_eq!(commands[1], "input text 'hi%sthere'");
    assert!(commands[2].starts_with("cmd package query-activities"));
    assert!(commands[3].starts_with("am start "));
    assert!(commands[3].ends_with("com.example.films/.Main"));
    assert!(commands.iter().all(|c| !c.contains('"')));
}

#[test]
fn text_with_a_refused_character_sends_nothing() {
    let rig = approved();
    assert_eq!(
        code(rig.engine.send_text(rig.id.clone(), "it's 50%".into())),
        "remote.unsupported_character"
    );
    assert!(rig.device.config().commands.is_empty());
}

#[test]
fn an_app_that_was_not_listed_cannot_be_launched() {
    let rig = approved();
    assert_eq!(
        code(rig.engine.launch_app(rig.id.clone(), "com.example.films/.Main".into())),
        "remote.not_listed"
    );
}

#[test]
fn a_held_key_repeats_until_released() {
    let rig = approved();
    rig.engine.hold_key(rig.id.clone(), "down".into()).unwrap();
    thread::sleep(Duration::from_millis(220));
    rig.engine.release_key(rig.id.clone(), "down".into()).unwrap();
    let pressed = rig.device.config().commands.len();
    assert!(pressed >= 3, "{pressed}");
    thread::sleep(Duration::from_millis(150));
    assert_eq!(rig.device.config().commands.len(), pressed);
}

#[test]
fn a_dropped_link_is_reopened_for_the_next_key() {
    let rig = approved();
    rig.engine.press_key(rig.id.clone(), "home".into()).unwrap();
    rig.engine.close_connection(rig.id.clone()).unwrap();
    rig.engine.press_key(rig.id.clone(), "back".into()).unwrap();
    assert_eq!(rig.device.config().commands.len(), 2);
}

#[test]
fn forgetting_the_last_device_makes_the_next_pairing_prompt_again() {
    let rig = approved();
    rig.engine.forget_pairing(rig.id.clone()).unwrap();
    rig.engine.complete_pairing(rig.id.clone(), String::new()).unwrap();
    let seen = rig.device.config();
    assert_eq!(seen.public_keys, 2);
    assert_eq!(seen.known_keys.len(), 2);
    assert_ne!(seen.known_keys[0], seen.known_keys[1]);
}

#[test]
fn a_port_outside_the_debugging_range_is_refused() {
    let dir = tempfile::tempdir().unwrap();
    let engine = RemoteEngine::open(path(&dir), vec![1; 32]).unwrap();
    for port in [5554, 5586] {
        assert_eq!(
            code(engine.add_bridge_device("Den".into(), "fire-tv".into(), "192.168.1.30".into(), port)),
            "remote.invalid_address"
        );
    }
    assert!(
        engine
            .add_bridge_device("Den".into(), "google-tv".into(), "192.168.1.30".into(), 5585)
            .is_ok()
    );
}
