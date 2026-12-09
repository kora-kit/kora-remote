use std::net::{Ipv4Addr, SocketAddr, TcpListener};
use std::time::Duration;

use brick_remote_domain::api::engine::{RemoteConnection, RemoteEngine, SonyPorts};
use brick_remote_sim::{IrccPublication, Recorded, SonyDisplay, SonyDisplayConfig};

use crate::path;

const LOCAL: &str = "127.0.0.1";

pub(crate) struct Rig {
    pub(crate) dir: tempfile::TempDir,
    pub(crate) display: SonyDisplay,
    pub(crate) engine: RemoteEngine,
}

pub(crate) fn ports(display: &SonyDisplay) -> SonyPorts {
    SonyPorts {
        http: display.http_port(),
        search: display.search_port(),
        search_wait: Duration::from_millis(300),
        hold_interval: Duration::from_millis(50),
        hold_cap: Duration::from_millis(600),
        wake_ports: [display.wake_port(), display.wake_port()],
        wake_broadcast: Some(std::net::Ipv4Addr::LOCALHOST),
        wake_gap: Duration::from_millis(20),
        wake_poll: Duration::from_millis(50),
        wake_timeout: Duration::from_millis(800),
        ssdp_target: std::net::SocketAddr::from((std::net::Ipv4Addr::LOCALHOST, display.search_port())),
        search_gap: Duration::from_millis(40),
        search_window: Duration::from_millis(300),
        sleep_minute: Duration::from_millis(200),
        bridge_approval: Duration::from_secs(1),
        bridge_port: None,
    }
}

pub(crate) fn rig(config: SonyDisplayConfig) -> Rig {
    rig_with(config, |_| {})
}

pub(crate) fn rig_with(config: SonyDisplayConfig, tweak: impl FnOnce(&mut SonyPorts)) -> Rig {
    let dir = tempfile::tempdir().unwrap();
    let display = SonyDisplay::start(config).unwrap();
    let mut ports = ports(&display);
    tweak(&mut ports);
    let engine = RemoteEngine::open_with_ports(&path(&dir), &[1; 32], ports).unwrap();
    Rig { dir, display, engine }
}

fn add(rig: &Rig) -> String {
    rig.engine
        .add_network_device("Lounge".into(), "sony-bravia".into(), LOCAL.into(), None, None)
        .unwrap()
        .id
}

pub(crate) fn paired(config: SonyDisplayConfig) -> (Rig, String) {
    let rig = rig(config);
    let id = add(&rig);
    rig.engine.complete_pairing(id.clone(), "4321".into()).unwrap();
    (rig, id)
}

fn press(rig: &Rig, id: &str, key: &str) -> Result<(), String> {
    rig.engine
        .press_key(id.into(), key.into())
        .map_err(|failure| failure.code)
}

pub(crate) fn sent_after(rig: &Rig, before: usize) -> Vec<Recorded> {
    rig.display.recorded().into_iter().skip(before).collect()
}

fn closed_port() -> u16 {
    TcpListener::bind(SocketAddr::from((Ipv4Addr::LOCALHOST, 0)))
        .unwrap()
        .local_addr()
        .unwrap()
        .port()
}

#[test]
fn a_display_that_describes_itself_is_identified_and_one_that_refuses_is_not() {
    let rig = rig(SonyDisplayConfig::default());
    let found = rig.engine.identify_device(LOCAL.into()).unwrap();
    assert_eq!(found.family, "sony-bravia");
    assert_eq!(found.proposed_name.as_deref(), Some("SIM-DISPLAY-1"));

    let mut config = SonyDisplayConfig::default();
    config.methods.retain(|(_, method)| method != "getInterfaceInformation");
    let refusing = self::rig(config);
    assert_eq!(
        refusing
            .engine
            .identify_device(LOCAL.into())
            .err()
            .map(|f| f.code)
            .as_deref(),
        Some("remote.not_identified")
    );
    assert!(refusing.engine.list_devices().unwrap().is_empty());
}

#[test]
fn identifying_an_address_off_the_local_network_contacts_nothing() {
    let rig = rig(SonyDisplayConfig::default());
    assert_eq!(
        rig.engine
            .identify_device("8.8.8.8".into())
            .err()
            .map(|f| f.code)
            .as_deref(),
        Some("remote.not_local_address")
    );
    assert!(rig.display.recorded().is_empty());
}

#[test]
fn a_wrong_key_leaves_pairing_unfinished_and_the_right_key_completes_it() {
    let rig = rig(SonyDisplayConfig::default());
    let id = add(&rig);
    assert_eq!(
        rig.engine
            .complete_pairing(id.clone(), "0000".into())
            .err()
            .map(|f| f.code)
            .as_deref(),
        Some("remote.wrong_secret")
    );
    assert_eq!(
        rig.engine.open_connection(id.clone()).unwrap(),
        RemoteConnection::NeedsPairing
    );
    assert_eq!(
        press(&rig, &id, "volume_up").err().as_deref(),
        Some("remote.unsupported_key")
    );

    let keys = rig.engine.complete_pairing(id.clone(), "4321".into()).unwrap();
    assert!(keys.iter().any(|key| key == "volume_up"));
    assert!(matches!(
        rig.engine.open_connection(id).unwrap(),
        RemoteConnection::Ready { .. }
    ));
}

#[test]
fn a_wrong_key_after_pairing_keeps_the_stored_key() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    assert!(rig.engine.complete_pairing(id.clone(), "9999".into()).is_err());
    let before = rig.display.recorded().len();
    press(&rig, &id, "volume_up").unwrap();
    let sent = sent_after(&rig, before);
    assert!(sent.iter().all(|request| request.psk.as_deref() == Some("4321")));
}

#[test]
fn a_blank_or_oversized_key_is_rejected_before_anything_is_sent() {
    let rig = rig(SonyDisplayConfig::default());
    let id = add(&rig);
    for secret in [String::new(), "x".repeat(129), "12\n34".into()] {
        assert_eq!(
            rig.engine
                .complete_pairing(id.clone(), secret)
                .err()
                .map(|f| f.code)
                .as_deref(),
            Some("remote.invalid_secret")
        );
    }
    assert!(rig.display.recorded().is_empty());
}

#[test]
fn forgetting_a_pairing_asks_for_the_key_again() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    rig.engine.forget_pairing(id.clone()).unwrap();
    assert_eq!(
        rig.engine.open_connection(id.clone()).unwrap(),
        RemoteConnection::NeedsPairing
    );
    assert_eq!(
        press(&rig, &id, "volume_up").err().as_deref(),
        Some("remote.not_paired")
    );
}

#[test]
fn a_control_the_display_does_not_list_is_not_offered_and_sends_nothing() {
    let mut config = SonyDisplayConfig::default();
    config.methods.retain(|(_, method)| method != "setAudioVolume");
    let (rig, id) = paired(config);
    let RemoteConnection::Ready { keys, .. } = rig.engine.open_connection(id.clone()).unwrap() else {
        panic!("not ready");
    };
    assert!(!keys.iter().any(|key| key == "volume_up"));
    assert!(keys.iter().any(|key| key == "mute"));
    let before = rig.display.recorded().len();
    assert_eq!(
        press(&rig, &id, "volume_up").err().as_deref(),
        Some("remote.unsupported_key")
    );
    assert!(sent_after(&rig, before).is_empty());
}

#[test]
fn without_a_published_infrared_service_arrow_keys_are_unsupported_and_send_nothing() {
    for publication in [
        IrccPublication::NoService,
        IrccPublication::NoAction,
        IrccPublication::Silent,
    ] {
        let config = SonyDisplayConfig {
            ircc: publication.clone(),
            ..SonyDisplayConfig::default()
        };
        let (rig, id) = paired(config);
        let RemoteConnection::Ready { keys, .. } = rig.engine.open_connection(id.clone()).unwrap() else {
            panic!("not ready");
        };
        assert!(!keys.iter().any(|key| key == "select"), "{publication:?}");
        let before = rig.display.recorded().len();
        assert_eq!(
            press(&rig, &id, "select").err().as_deref(),
            Some("remote.unsupported_key"),
            "{publication:?}"
        );
        assert!(sent_after(&rig, before).is_empty(), "{publication:?}");
    }
}

#[test]
fn select_sends_exactly_one_infrared_request_naming_the_published_argument() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    let before = rig.display.recorded().len();
    press(&rig, &id, "select").unwrap();
    let sent = sent_after(&rig, before);
    assert_eq!(sent.len(), 1);
    let request = &sent[0];
    assert_eq!(request.path, "/sony/ircc");
    assert_eq!(
        request.soap_action.as_deref(),
        Some("\"urn:schemas-sony-com:service:IRCC:1#X_SendIRCC\"")
    );
    assert!(
        request
            .body
            .contains("<CodeArgument>AAAAAQAAAAEAAABlAw==</CodeArgument>")
    );
    assert_eq!(request.psk.as_deref(), Some("4321"));
}

#[test]
fn volume_up_asks_for_a_relative_step_and_never_an_absolute_level() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    let before = rig.display.recorded().len();
    press(&rig, &id, "volume_up").unwrap();
    let sent = sent_after(&rig, before);
    assert_eq!(sent.len(), 1);
    assert_eq!(sent[0].path, "/sony/audio");
    assert!(sent[0].body.contains("\"volume\":\"+1\""), "{}", sent[0].body);
}

#[test]
fn mute_toggles_from_what_the_display_reports() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    press(&rig, &id, "mute").unwrap();
    assert!(rig.display.config().muted);
    press(&rig, &id, "mute").unwrap();
    assert!(!rig.display.config().muted);
}

#[test]
fn a_display_with_control_turned_off_says_so() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    rig.display.update(|config| config.control_enabled = false);
    assert_eq!(
        rig.engine.open_connection(id.clone()).unwrap(),
        RemoteConnection::ControlDisabled
    );
    assert_eq!(
        press(&rig, &id, "volume_up").err().as_deref(),
        Some("remote.control_disabled")
    );
}

#[test]
fn a_sleeping_display_is_reported_as_asleep() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    rig.display.update(|config| config.active = false);
    assert_eq!(
        rig.engine.open_connection(id).unwrap(),
        RemoteConnection::Asleep { can_wake: true }
    );
}

#[test]
fn a_closed_port_is_unreachable() {
    let dir = tempfile::tempdir().unwrap();
    let ports = SonyPorts {
        http: closed_port(),
        search: closed_port(),
        search_wait: Duration::from_millis(100),
        ..SonyPorts::default()
    };
    let engine = RemoteEngine::open_with_ports(&path(&dir), &[1; 32], ports).unwrap();
    assert_eq!(
        engine.identify_device(LOCAL.into()).err().map(|f| f.code).as_deref(),
        Some("remote.unreachable")
    );
    let id = engine
        .add_network_device("Gone".into(), "sony-bravia".into(), LOCAL.into(), None, None)
        .unwrap()
        .id;
    assert_eq!(
        engine.open_connection(id).unwrap(),
        RemoteConnection::Unreachable { can_wake: false }
    );
}

#[test]
fn an_unknown_key_or_device_is_rejected() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    assert_eq!(
        press(&rig, &id, "launch_missiles").err().as_deref(),
        Some("remote.unknown_key")
    );
    assert_eq!(
        press(&rig, "missing", "volume_up").err().as_deref(),
        Some("remote.not_found")
    );
}

#[test]
fn the_last_opened_device_is_remembered() {
    let (rig, first) = paired(SonyDisplayConfig::default());
    assert_eq!(rig.engine.last_used_device().unwrap(), None);
    let second = rig
        .engine
        .add_network_device("Den".into(), "sony-bravia".into(), "localhost".into(), None, None)
        .unwrap()
        .id;
    rig.engine.open_connection(first.clone()).unwrap();
    assert_eq!(rig.engine.last_used_device().unwrap(), Some(first.clone()));
    rig.engine.open_connection(second.clone()).unwrap();
    assert_eq!(rig.engine.last_used_device().unwrap(), Some(second));
    rig.engine.remove_device(first).unwrap();
}
