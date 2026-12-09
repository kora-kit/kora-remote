use brick_remote_domain::api::engine::{RemoteCompatibility, RemoteConnection, RemoteEngine};
use brick_remote_sim::SonyDisplayConfig;

use crate::open;
use crate::sony::paired;

fn check(engine: &RemoteEngine, family: &str, emitter: bool) -> RemoteCompatibility {
    engine.check_compatibility(family.into(), emitter).unwrap()
}

#[test]
fn every_feature_listed_for_sony_works_on_a_fully_capable_display() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    let answer = check(&rig.engine, "sony-bravia", false);
    assert_eq!(answer.route, "network");
    let RemoteConnection::Ready {
        keys,
        text,
        apps,
        inputs,
        ..
    } = rig.engine.open_connection(id).unwrap()
    else {
        panic!("display was not ready");
    };
    for feature in &answer.features {
        let works = match feature.as_str() {
            "keys" => !keys.is_empty(),
            "text" => text,
            "apps" => apps,
            "inputs" => inputs,
            "wake" => true,
            other => panic!("unexpected feature {other}"),
        };
        assert!(works, "{feature} is listed but does not work");
    }
    assert!(answer.features.iter().all(|feature| !answer.gaps.contains(feature)));
}

#[test]
fn a_family_waiting_on_a_ruling_is_never_listed_as_supported() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let families = engine.list_families().unwrap();
    let roku = families.iter().find(|family| family.id == "roku").unwrap();
    assert_eq!(roku.support, "not_yet");
    let answer = check(&engine, "roku", false);
    assert_eq!(answer.route, "none");
    assert!(answer.features.is_empty());
    assert!(answer.gaps.contains(&"not_yet_supported".to_owned()));
}

#[test]
fn infrared_is_offered_only_when_the_phone_has_an_emitter() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    for family in ["other", "lg-webos"] {
        let with = check(&engine, family, true);
        assert_eq!(with.route, "infrared");
        assert_eq!(with.features, ["keys"]);
        assert_eq!(with.steps, ["import_code_file"]);
        let without = check(&engine, family, false);
        assert_eq!(without.route, "none");
        assert!(without.gaps.contains(&"no_emitter".to_owned()));
    }
}

#[test]
fn an_unknown_family_is_refused() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    let failure = engine.check_compatibility("toaster".into(), true).unwrap_err();
    assert_eq!(failure.code, "remote.unknown_family");
}

#[test]
fn bridge_families_offer_keys_text_and_apps_over_the_network_with_or_without_an_emitter() {
    let dir = tempfile::tempdir().unwrap();
    let engine = open(&dir, 1).unwrap();
    for family in ["fire-tv", "android-tv", "google-tv"] {
        for emitter in [false, true] {
            let answer = check(&engine, family, emitter);
            assert_eq!(answer.route, "network");
            assert_eq!(answer.features, ["keys", "text", "apps"]);
            assert!(answer.steps.contains(&"accept_on_device".to_owned()));
        }
    }
    assert!(
        !check(&engine, "fire-tv", false)
            .gaps
            .contains(&"older_android_needs_computer".to_owned())
    );
    assert!(
        check(&engine, "google-tv", false)
            .gaps
            .contains(&"older_android_needs_computer".to_owned())
    );
}
