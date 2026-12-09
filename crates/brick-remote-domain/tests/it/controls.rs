use std::thread::sleep;
use std::time::Duration;

use brick_remote_domain::api::engine::{RemoteConnection, RemoteLaunch, RemoteListed};
use brick_remote_sim::SonyDisplayConfig;

use crate::sony::{Rig, paired, sent_after};

fn code<T>(result: Result<T, brick_remote_domain::api::engine::RemoteFailure>) -> Option<String> {
    result.err().map(|failure| failure.code)
}

fn arrow_requests(rig: &Rig, before: usize) -> usize {
    sent_after(rig, before)
        .iter()
        .filter(|request| request.path == "/sony/ircc")
        .count()
}

fn apps(rig: &Rig, id: &str) -> Vec<RemoteListed> {
    rig.engine.list_apps(id.into()).unwrap()
}

#[test]
fn holding_an_arrow_repeats_until_release_and_nothing_follows_the_release() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    let before = rig.display.recorded().len();
    rig.engine.hold_key(id.clone(), "up".into()).unwrap();
    sleep(Duration::from_millis(230));
    rig.engine.release_key(id.clone(), "up".into()).unwrap();
    let at_release = arrow_requests(&rig, before);
    assert!(at_release >= 3, "{at_release}");
    sleep(Duration::from_millis(200));
    assert_eq!(arrow_requests(&rig, before), at_release);
}

#[test]
fn a_hold_without_release_stops_by_itself_at_the_cap() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    let before = rig.display.recorded().len();
    rig.engine.hold_key(id.clone(), "down".into()).unwrap();
    sleep(Duration::from_millis(900));
    let after_cap = arrow_requests(&rig, before);
    sleep(Duration::from_millis(300));
    assert_eq!(arrow_requests(&rig, before), after_cap);
    assert!(after_cap <= 14, "{after_cap}");
    assert_eq!(
        code(rig.engine.release_key(id, "down".into())).as_deref(),
        Some("remote.not_held")
    );
}

#[test]
fn closing_the_connection_ends_a_hold() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    let before = rig.display.recorded().len();
    rig.engine.hold_key(id.clone(), "left".into()).unwrap();
    rig.engine.close_connection(id).unwrap();
    let at_close = arrow_requests(&rig, before);
    sleep(Duration::from_millis(200));
    assert_eq!(arrow_requests(&rig, before), at_close);
}

#[test]
fn holding_select_sends_one_press_and_does_not_repeat() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    let before = rig.display.recorded().len();
    rig.engine.hold_key(id.clone(), "select".into()).unwrap();
    sleep(Duration::from_millis(200));
    rig.engine.release_key(id, "select".into()).unwrap();
    assert_eq!(arrow_requests(&rig, before), 1);
}

#[test]
fn releasing_a_key_that_is_not_held_is_reported() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    assert_eq!(
        code(rig.engine.release_key(id, "up".into())).as_deref(),
        Some("remote.not_held")
    );
}

#[test]
fn text_reaches_the_display_without_control_characters() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    rig.engine.send_text(id, "héllo\u{7}\nworld".into()).unwrap();
    assert_eq!(rig.display.config().text_received, ["héllo\nworld"]);
}

#[test]
fn text_without_an_active_keyboard_says_there_is_no_text_field() {
    let config = SonyDisplayConfig {
        keyboard_active: false,
        ..SonyDisplayConfig::default()
    };
    let (rig, id) = paired(config);
    assert_eq!(
        code(rig.engine.send_text(id, "hi".into())).as_deref(),
        Some("remote.no_text_field")
    );
}

#[test]
fn empty_or_overlong_text_is_refused_before_sending() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    let before = rig.display.recorded().len();
    for text in [String::new(), "\u{1}".into(), "x".repeat(1001)] {
        assert_eq!(
            code(rig.engine.send_text(id.clone(), text)).as_deref(),
            Some("remote.invalid_text")
        );
    }
    assert!(sent_after(&rig, before).is_empty());
}

#[test]
fn apps_are_listed_by_their_names_and_launch_by_their_listed_reference() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    let listed = apps(&rig, &id);
    assert_eq!(
        listed.iter().map(|app| app.name.as_str()).collect::<Vec<_>>(),
        ["Sim Video", "Sim Music"]
    );
    let launch = rig.engine.launch_app(id, listed[1].reference.clone()).unwrap();
    assert_eq!(launch, RemoteLaunch::Launched);
    assert_eq!(rig.display.config().launched, ["localapp://sim?auid=music"]);
}

#[test]
fn a_reference_the_display_did_not_list_is_never_sent() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    apps(&rig, &id);
    let before = rig.display.recorded().len();
    assert_eq!(
        code(rig.engine.launch_app(
            id.clone(),
            "localapp://webappruntime?url=http%3A%2F%2Fexample.com".into()
        ))
        .as_deref(),
        Some("remote.not_listed")
    );
    assert_eq!(
        code(rig.engine.choose_input(id, "extInput:hdmi?port=9".into())).as_deref(),
        Some("remote.not_listed")
    );
    assert!(sent_after(&rig, before).is_empty());
}

#[test]
fn a_launch_the_display_cannot_confirm_is_requested_and_a_refused_one_fails() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    let reference = apps(&rig, &id)[0].reference.clone();
    rig.display.update(|config| config.launch_error = Some(41402));
    assert_eq!(
        rig.engine.launch_app(id.clone(), reference.clone()).unwrap(),
        RemoteLaunch::Requested
    );
    rig.display.update(|config| config.launch_error = Some(41401));
    assert_eq!(
        code(rig.engine.launch_app(id, reference)).as_deref(),
        Some("remote.launch_failed")
    );
}

#[test]
fn inputs_show_the_user_label_when_set_and_switching_sends_the_listed_reference() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    let inputs = rig.engine.list_inputs(id.clone()).unwrap();
    assert_eq!(
        inputs.iter().map(|input| input.name.as_str()).collect::<Vec<_>>(),
        ["Console", "HDMI 2"]
    );
    rig.engine.choose_input(id, inputs[1].reference.clone()).unwrap();
    assert_eq!(
        rig.display.config().chosen_input.as_deref(),
        Some("extInput:hdmi?port=2")
    );
}

#[test]
fn a_display_without_the_app_list_offers_no_apps() {
    let mut config = SonyDisplayConfig::default();
    config.methods.retain(|(_, method)| method != "getApplicationList");
    let (rig, id) = paired(config);
    let RemoteConnection::Ready { apps, text, .. } = rig.engine.open_connection(id.clone()).unwrap() else {
        panic!("not ready");
    };
    assert!(!apps && text);
    let before = rig.display.recorded().len();
    assert_eq!(code(rig.engine.list_apps(id)).as_deref(), Some("remote.unsupported"));
    assert!(sent_after(&rig, before).is_empty());
}
