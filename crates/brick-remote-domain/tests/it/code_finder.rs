use brick_remote_codec::ir::{Frame, Protocol, decode};
use brick_remote_domain::api::engine::{RemoteCarrierRange, RemoteEngine};

use crate::open;

const EMITTER: [RemoteCarrierRange; 1] = [RemoteCarrierRange {
    min_hz: 30_000,
    max_hz: 40_000,
}];

const HIGH_ONLY: [RemoteCarrierRange; 1] = [RemoteCarrierRange {
    min_hz: 50_000,
    max_hz: 60_000,
}];

fn engine() -> (tempfile::TempDir, RemoteEngine) {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    (dir, engine)
}

fn code(result: Result<impl std::fmt::Debug, brick_remote_domain::api::engine::RemoteFailure>) -> String {
    result.unwrap_err().code
}

#[test]
fn a_projector_finds_the_bundled_set_marked_unverified_with_a_sendable_test_key() {
    let (_dir, engine) = engine();
    let found = engine
        .list_code_candidates("projector".into(), Some(EMITTER.to_vec()))
        .unwrap();
    let first = &found[0];
    assert!(!first.verified);
    assert_eq!(first.code_set.licence, "CC0-1.0");
    assert!(first.code_set.source.contains("unverified"));
    let test = first.code_set.codes.iter().find(|c| c.key == first.test_key).unwrap();
    assert!(test.unsendable.is_none());
}

#[test]
fn a_test_press_sends_the_stated_nec_code_and_stores_nothing() {
    let (_dir, engine) = engine();
    let first = engine
        .list_code_candidates("projector".into(), Some(EMITTER.to_vec()))
        .unwrap()
        .remove(0);
    let frame = engine
        .encode_key(first.code_set.id.clone(), "power_toggle".into(), EMITTER.to_vec())
        .unwrap();
    let decoded = decode(&Frame {
        carrier_hz: frame.carrier_hz,
        pattern: frame.pattern,
    });
    assert_eq!(
        decoded.map(|(protocol, _)| protocol),
        Some(Protocol::Nec {
            address: 0x32,
            command: 0x81
        })
    );
    assert!(engine.list_devices().unwrap().is_empty());
}

#[test]
fn a_kind_without_bundled_sets_and_a_phone_without_an_emitter_are_told_so() {
    let (_dir, engine) = engine();
    assert_eq!(
        code(engine.list_code_candidates("tv".into(), Some(EMITTER.to_vec()))),
        "remote.no_bundled_sets"
    );
    assert_eq!(
        code(engine.list_code_candidates("projector".into(), None)),
        "remote.no_emitter"
    );
}

#[test]
fn a_set_this_phone_cannot_send_is_never_proposed() {
    let (_dir, engine) = engine();
    assert_eq!(
        code(engine.list_code_candidates("projector".into(), Some(HIGH_ONLY.to_vec()))),
        "remote.no_bundled_sets"
    );
}

#[test]
fn saving_a_device_keeps_its_own_copy_that_exports_with_source_and_licence() {
    let (_dir, engine) = engine();
    let first = engine
        .list_code_candidates("projector".into(), Some(EMITTER.to_vec()))
        .unwrap()
        .remove(0);
    let one = engine
        .add_infrared_device("Beamer".into(), first.code_set.id.clone())
        .unwrap();
    let two = engine.add_infrared_device("Attic".into(), first.code_set.id).unwrap();
    let set_of = |device: &brick_remote_domain::api::engine::RemoteDevice| device.ir_code_set_id.clone().unwrap();
    assert_eq!(set_of(&one), set_of(&two));
    assert!(!set_of(&one).starts_with("bundled:"));
    let exported = String::from_utf8(engine.export_code_set(set_of(&one)).unwrap()).unwrap();
    assert!(exported.contains("CC0-1.0"));
    assert!(exported.contains("projector-set-1"));
}
