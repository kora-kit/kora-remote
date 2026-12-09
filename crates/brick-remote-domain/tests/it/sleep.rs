use std::thread;
use std::time::Duration;

use brick_remote_domain::api::engine::{RemoteEngine, RemoteSleep};
use brick_remote_sim::{SonyDisplay, SonyDisplayConfig};

use crate::path;
use crate::sony::{paired, ports};

fn power_commands(display: &SonyDisplay) -> usize {
    display
        .recorded()
        .iter()
        .filter(|call| call.body.contains("setPowerStatus"))
        .count()
}

fn wait_for_end(engine: &RemoteEngine, id: &str) -> RemoteSleep {
    for _ in 0..40 {
        let status = engine.show_sleep_timer(id.into()).unwrap();
        if !matches!(status, RemoteSleep::Running { .. }) {
            return status;
        }
        thread::sleep(Duration::from_millis(50));
    }
    panic!("the timer never ended");
}

#[test]
fn a_timer_that_ends_turns_the_display_off_with_exactly_one_command() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    let ends = rig.engine.set_sleep_timer(id.clone(), 1).unwrap();
    assert!(
        matches!(rig.engine.show_sleep_timer(id.clone()).unwrap(), RemoteSleep::Running { ends_at_ms, by_app: false } if ends_at_ms == ends)
    );
    assert_eq!(wait_for_end(&rig.engine, &id), RemoteSleep::Sent);
    thread::sleep(Duration::from_millis(300));
    assert_eq!(power_commands(&rig.display), 1);
    assert!(!rig.display.config().active);
}

#[test]
fn a_cancelled_or_replaced_timer_sends_nothing_early() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    rig.engine.set_sleep_timer(id.clone(), 1).unwrap();
    rig.engine.cancel_sleep_timer(id.clone()).unwrap();
    rig.engine.set_sleep_timer(id.clone(), 3).unwrap();
    thread::sleep(Duration::from_millis(400));
    assert_eq!(power_commands(&rig.display), 0);
    rig.engine.cancel_sleep_timer(id.clone()).unwrap();
    thread::sleep(Duration::from_millis(500));
    assert_eq!(power_commands(&rig.display), 0);
    assert_eq!(rig.engine.show_sleep_timer(id).unwrap(), RemoteSleep::None);
}

#[test]
fn removing_the_device_stops_its_timer() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    rig.engine.set_sleep_timer(id.clone(), 1).unwrap();
    rig.engine.remove_device(id).unwrap();
    thread::sleep(Duration::from_millis(600));
    assert_eq!(power_commands(&rig.display), 0);
}

#[test]
fn a_display_turned_off_in_the_meantime_gets_no_command() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    rig.engine.set_sleep_timer(id.clone(), 1).unwrap();
    rig.display.update(|config| config.active = false);
    assert_eq!(wait_for_end(&rig.engine, &id), RemoteSleep::AlreadyOff);
    assert_eq!(power_commands(&rig.display), 0);
}

#[test]
fn times_outside_one_to_two_hundred_forty_minutes_are_refused() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    for minutes in [0, 241] {
        let failure = rig.engine.set_sleep_timer(id.clone(), minutes).unwrap_err();
        assert_eq!(failure.code, "remote.invalid_time");
    }
    assert_eq!(rig.engine.cancel_sleep_timer(id).unwrap_err().code, "remote.no_timer");
}

#[test]
fn a_timer_left_when_the_app_closed_is_reported_as_not_sent() {
    let (rig, id) = paired(SonyDisplayConfig::default());
    rig.engine.set_sleep_timer(id.clone(), 200).unwrap();
    let database = path(&rig.dir);
    let ports = ports(&rig.display);
    drop(rig.engine);
    let reopened = RemoteEngine::open_with_ports(&database, &[1; 32], ports).unwrap();
    assert_eq!(reopened.show_sleep_timer(id.clone()).unwrap(), RemoteSleep::AppClosed);
    reopened.dismiss_sleep_outcome(id.clone()).unwrap();
    assert_eq!(reopened.show_sleep_timer(id).unwrap(), RemoteSleep::None);
    assert_eq!(power_commands(&rig.display), 0);
}

fn infrared_device(engine: &RemoteEngine, key: &str) -> String {
    use brick_remote_domain::api::engine::{RemoteCarrierRange, RemoteEnteredCode, RemoteImport};
    let codes = vec![RemoteEnteredCode {
        key: key.into(),
        text: "5000 0000 0000 0001 0003 0010".into(),
    }];
    let emitter = vec![RemoteCarrierRange {
        min_hz: 30_000,
        max_hz: 40_000,
    }];
    let RemoteImport::Imported { code_set } = engine
        .create_code_set(
            "Fan".into(),
            "other".into(),
            String::new(),
            String::new(),
            codes,
            Some(emitter),
        )
        .unwrap()
    else {
        panic!("not created");
    };
    engine.add_infrared_device("Fan".into(), code_set.id).unwrap().id
}

#[test]
fn an_infrared_timer_runs_until_the_app_reports_how_it_ended() {
    use brick_remote_domain::api::engine::RemoteSleepEnd;
    let dir = tempfile::tempdir().unwrap();
    let engine = crate::open(&dir, 1).unwrap();
    let fan = infrared_device(&engine, "power_off");
    engine.set_sleep_timer(fan.clone(), 1).unwrap();
    assert!(matches!(
        engine.show_sleep_timer(fan.clone()).unwrap(),
        RemoteSleep::Running { by_app: true, .. }
    ));
    engine.finish_sleep_timer(fan.clone(), RemoteSleepEnd::Sent).unwrap();
    assert_eq!(engine.show_sleep_timer(fan.clone()).unwrap(), RemoteSleep::Sent);
    let again = engine.finish_sleep_timer(fan, RemoteSleepEnd::Sent).unwrap_err();
    assert_eq!(again.code, "remote.no_timer");
    let toggle_only = infrared_device(&engine, "power_toggle");
    let refused = engine.set_sleep_timer(toggle_only, 1).unwrap_err();
    assert_eq!(refused.code, "remote.unsupported_key");
}

#[test]
fn leaving_the_remote_ends_the_timer_without_sending() {
    use brick_remote_domain::api::engine::RemoteSleepEnd;
    let (rig, id) = paired(SonyDisplayConfig::default());
    rig.engine.set_sleep_timer(id.clone(), 1).unwrap();
    rig.engine.finish_sleep_timer(id.clone(), RemoteSleepEnd::Left).unwrap();
    assert_eq!(rig.engine.show_sleep_timer(id).unwrap(), RemoteSleep::AppClosed);
    thread::sleep(Duration::from_millis(500));
    assert_eq!(power_commands(&rig.display), 0);
}
