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
        matches!(rig.engine.show_sleep_timer(id.clone()).unwrap(), RemoteSleep::Running { ends_at_ms } if ends_at_ms == ends)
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
