use std::sync::{Arc, Mutex};
use std::thread;
use std::time::Duration;

use brick_remote_codec::ir::{Frame, Protocol, decode};
use brick_remote_domain::api::engine::{RemoteCarrierRange, RemoteCodeSet, RemoteEngine, RemoteImport, RemoteIrFrame};
use brick_remote_sim::SonyDisplayConfig;

use crate::open;
use crate::sony::rig;

const EMITTER: [RemoteCarrierRange; 1] = [RemoteCarrierRange {
    min_hz: 30_000,
    max_hz: 40_000,
}];

const SET: &str = r#"{
  "format": "brick-remote-ircodes",
  "schema_version": 1,
  "name": "Bedroom projector",
  "device_kind": "projector",
  "source": "Measured from my own remote",
  "licence": "CC0-1.0",
  "codes": [
    {"key": "power_toggle", "protocol": "nec", "address": 4, "command": 8},
    {"key": "volume_up", "protocol": "rc5", "address": 3, "command": 16},
    {"key": "select", "protocol": "raw", "carrier_hz": 56000, "pattern": [2400, 600, 1200]}
  ]
}"#;

fn import(engine: &RemoteEngine, bytes: &[u8]) -> RemoteImport {
    engine.import_code_set(bytes.to_vec(), Some(EMITTER.to_vec())).unwrap()
}

pub(crate) fn imported(engine: &RemoteEngine) -> RemoteCodeSet {
    match import(engine, SET.as_bytes()) {
        RemoteImport::Imported { code_set } => code_set,
        other => panic!("{other:?}"),
    }
}

fn decoded(frame: &RemoteIrFrame) -> (Protocol, bool) {
    decode(&Frame {
        carrier_hz: frame.carrier_hz,
        pattern: frame.pattern.clone(),
    })
    .unwrap()
}

#[test]
fn an_exported_set_imports_back_as_the_same_set() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let set = imported(&engine);
    let exported = engine.export_code_set(set.id.clone()).unwrap();
    match import(&engine, &exported) {
        RemoteImport::AlreadyPresent { code_set } => assert_eq!(code_set, set),
        other => panic!("{other:?}"),
    }
    let other = tempfile::tempdir().unwrap();
    let fresh = open(&other, 1).unwrap();
    match import(&fresh, &exported) {
        RemoteImport::Imported { code_set } => {
            assert_eq!(
                (code_set.name, code_set.source, code_set.licence, code_set.codes),
                (set.name, set.source, set.licence, set.codes)
            );
        }
        other => panic!("{other:?}"),
    }
}

#[test]
fn a_file_with_one_bad_code_imports_nothing_and_names_it() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let bad = SET.replace("\"command\": 16", "\"command\": 300");
    assert_eq!(
        import(&engine, bad.as_bytes()),
        RemoteImport::Invalid {
            code: Some(1),
            field: "command".into()
        }
    );
    assert!(matches!(import(&engine, SET.as_bytes()), RemoteImport::Imported { .. }));
}

#[test]
fn a_phone_without_an_emitter_cannot_import() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let failure = engine.import_code_set(SET.as_bytes().to_vec(), None).unwrap_err();
    assert_eq!(failure.code, "remote.no_emitter");
}

#[test]
fn a_set_the_emitter_can_send_none_of_is_refused() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let narrow = vec![RemoteCarrierRange {
        min_hz: 20_000,
        max_hz: 21_000,
    }];
    let failure = engine
        .import_code_set(SET.as_bytes().to_vec(), Some(narrow))
        .unwrap_err();
    assert_eq!(failure.code, "remote.no_sendable_codes");
}

#[test]
fn a_code_outside_the_emitter_range_is_shown_unavailable_and_never_encoded() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let set = imported(&engine);
    let select = set.codes.iter().find(|code| code.key == "select").unwrap();
    assert_eq!(select.unsendable.as_deref(), Some("remote.carrier_out_of_range"));
    let failure = engine
        .encode_key(set.id, "select".into(), EMITTER.to_vec())
        .unwrap_err();
    assert_eq!(failure.code, "remote.carrier_out_of_range");
}

#[test]
fn a_test_press_sends_one_frame_and_saves_nothing_until_the_device_is_added() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let set = imported(&engine);
    let frame = engine
        .encode_key(set.id.clone(), "power_toggle".into(), EMITTER.to_vec())
        .unwrap();
    assert_eq!(decoded(&frame).0, Protocol::Nec { address: 4, command: 8 });
    assert!(engine.list_devices().unwrap().is_empty());
    let device = engine.add_infrared_device("Projector".into(), set.id.clone()).unwrap();
    assert_eq!(device.ir_code_set_id, Some(set.id));
    assert_eq!(engine.list_devices().unwrap().len(), 1);
}

#[test]
fn separate_rc5_presses_flip_the_toggle_bit() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let set = imported(&engine);
    let press = || {
        decoded(
            &engine
                .encode_key(set.id.clone(), "volume_up".into(), EMITTER.to_vec())
                .unwrap(),
        )
    };
    let (first, second) = (press(), press());
    assert_eq!(first.0, second.0);
    assert_ne!(first.1, second.1);
}

pub(crate) fn hold_for(engine: &RemoteEngine, set: &str, key: &str, held: Duration) -> (Vec<RemoteIrFrame>, usize) {
    let frames = Arc::new(Mutex::new(Vec::new()));
    let sink = frames.clone();
    engine
        .hold_infrared_with(set.into(), key.into(), EMITTER.to_vec(), move |frame| {
            sink.lock().unwrap().push(frame);
        })
        .unwrap();
    thread::sleep(held);
    engine.release_infrared(set.into()).unwrap();
    let at_release = frames.lock().unwrap().len();
    thread::sleep(Duration::from_millis(300));
    let frames = frames.lock().unwrap().clone();
    (frames, at_release)
}

#[test]
fn an_nec_hold_sends_one_frame_then_only_repeat_forms_and_nothing_after_release() {
    let rig = rig(SonyDisplayConfig::default());
    let set = imported(&rig.engine);
    let (frames, at_release) = hold_for(&rig.engine, &set.id, "power_toggle", Duration::from_millis(400));
    assert_eq!(frames.len(), at_release);
    assert!(frames.len() >= 3);
    assert_eq!(decoded(&frames[0]).0, Protocol::Nec { address: 4, command: 8 });
    assert!(frames[1..].iter().all(|frame| frame.pattern.len() == 3));
}

#[test]
fn frames_within_one_rc5_hold_keep_one_toggle() {
    let rig = rig(SonyDisplayConfig::default());
    let set = imported(&rig.engine);
    let (frames, _) = hold_for(&rig.engine, &set.id, "volume_up", Duration::from_millis(400));
    assert!(frames.len() >= 3);
    let toggles: Vec<bool> = frames.iter().map(|frame| decoded(frame).1).collect();
    assert!(toggles.iter().all(|&toggle| toggle == toggles[0]));
}

#[test]
fn a_hold_stops_by_itself_at_the_cap() {
    let rig = rig(SonyDisplayConfig::default());
    let set = imported(&rig.engine);
    let frames = Arc::new(Mutex::new(0usize));
    let sink = frames.clone();
    rig.engine
        .hold_infrared_with(set.id.clone(), "power_toggle".into(), EMITTER.to_vec(), move |_| {
            *sink.lock().unwrap() += 1;
        })
        .unwrap();
    thread::sleep(Duration::from_millis(1000));
    let after_cap = *frames.lock().unwrap();
    thread::sleep(Duration::from_millis(300));
    assert_eq!(*frames.lock().unwrap(), after_cap);
    assert!(after_cap <= 600 / 108 + 2);
}
