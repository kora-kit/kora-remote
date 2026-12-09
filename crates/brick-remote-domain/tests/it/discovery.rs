use std::net::{Ipv4Addr, SocketAddr, UdpSocket};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex};
use std::thread::{self, JoinHandle};
use std::time::{Duration, Instant};

use brick_remote_domain::api::engine::RemoteDiscoveryEvent;
use brick_remote_sim::SonyDisplayConfig;

use crate::sony::{Rig, rig, rig_with};

const IRCC: &str = "urn:schemas-sony-com:service:IRCC:1";

struct Responder {
    port: u16,
    stop: Arc<AtomicBool>,
    thread: Option<JoinHandle<()>>,
}

impl Responder {
    fn start(answers: Vec<String>) -> Self {
        let socket = UdpSocket::bind(SocketAddr::from((Ipv4Addr::LOCALHOST, 0))).unwrap();
        socket.set_read_timeout(Some(Duration::from_millis(20))).unwrap();
        let port = socket.local_addr().unwrap().port();
        let stop = Arc::new(AtomicBool::new(false));
        let flag = stop.clone();
        let thread = thread::spawn(move || {
            let mut buffer = [0u8; 2048];
            while !flag.load(Ordering::SeqCst) {
                if let Ok((_, from)) = socket.recv_from(&mut buffer) {
                    for answer in &answers {
                        let _ = socket.send_to(answer.as_bytes(), from);
                    }
                }
            }
        });
        Self {
            port,
            stop,
            thread: Some(thread),
        }
    }
}

impl Drop for Responder {
    fn drop(&mut self) {
        self.stop.store(true, Ordering::SeqCst);
        if let Some(thread) = self.thread.take() {
            let _ = thread.join();
        }
    }
}

fn answer(location: &str, st: &str, usn: Option<&str>) -> String {
    let usn = usn.map(|usn| format!("USN: {usn}\r\n")).unwrap_or_default();
    format!("HTTP/1.1 200 OK\r\nCACHE-CONTROL: max-age=1800\r\nEXT:\r\nLOCATION: {location}\r\nST: {st}\r\n{usn}\r\n")
}

fn closed_location() -> String {
    let port = std::net::TcpListener::bind(SocketAddr::from((Ipv4Addr::LOCALHOST, 0)))
        .unwrap()
        .local_addr()
        .unwrap()
        .port();
    format!("http://127.0.0.1:{port}/d.xml")
}

fn discover(rig: &Rig) -> Vec<RemoteDiscoveryEvent> {
    let events = Arc::new(Mutex::new(Vec::new()));
    let sink = events.clone();
    rig.engine
        .discover_with(move |event| sink.lock().unwrap().push(event))
        .unwrap();
    events.lock().unwrap().clone()
}

fn on_responder(answers: Vec<String>) -> (Rig, Responder) {
    let responder = Responder::start(answers);
    let port = responder.port;
    let rig = rig_with(SonyDisplayConfig::default(), |ports| {
        ports.ssdp_target = SocketAddr::from((Ipv4Addr::LOCALHOST, port));
    });
    (rig, responder)
}

fn found(events: &[RemoteDiscoveryEvent]) -> Vec<&str> {
    events
        .iter()
        .filter_map(|event| match event {
            RemoteDiscoveryEvent::Found { candidate } => Some(candidate.name.as_str()),
            RemoteDiscoveryEvent::Finished { .. } => None,
        })
        .collect()
}

fn finished(events: &[RemoteDiscoveryEvent]) -> (u32, bool) {
    match events.last() {
        Some(RemoteDiscoveryEvent::Finished { others, limit_reached }) => (*others, *limit_reached),
        other => panic!("search did not finish last: {other:?}"),
    }
}

#[test]
fn a_display_answering_every_search_is_one_candidate_named_from_its_description() {
    let rig = rig(SonyDisplayConfig::default());
    let events = discover(&rig);
    assert_eq!(found(&events), ["SIM-DISPLAY-1"]);
    assert_eq!(finished(&events), (0, false));
}

#[test]
fn a_saved_display_is_marked_as_already_saved() {
    let rig = rig(SonyDisplayConfig::default());
    rig.engine
        .add_network_device("Lounge".into(), "sony-bravia".into(), "127.0.0.1".into(), None, None)
        .unwrap();
    let events = discover(&rig);
    assert!(matches!(&events[0], RemoteDiscoveryEvent::Found { candidate } if candidate.saved));
}

#[test]
fn an_answer_pointing_at_another_host_is_dropped_without_contacting_it() {
    let (rig, _responder) = on_responder(vec![answer(
        "http://127.0.0.9:9/d.xml",
        IRCC,
        Some("uuid:elsewhere::x"),
    )]);
    let events = discover(&rig);
    assert!(found(&events).is_empty());
    assert_eq!(finished(&events), (0, false));
}

#[test]
fn a_malformed_answer_does_not_stop_a_good_one() {
    let good = answer(&closed_location(), IRCC, Some("uuid:good-display::x"));
    let no_usn = answer(&closed_location(), IRCC, None);
    let oversized = format!(
        "{}{}",
        answer(&closed_location(), IRCC, Some("uuid:big::x")),
        "x".repeat(9000)
    );
    let (rig, _responder) = on_responder(vec![no_usn, oversized, good]);
    let events = discover(&rig);
    assert_eq!(found(&events), ["127.0.0.1"]);
}

#[test]
fn devices_no_family_recognises_are_only_counted() {
    let (rig, _responder) = on_responder(vec![answer(
        &closed_location(),
        "upnp:rootdevice",
        Some("uuid:printer::upnp:rootdevice"),
    )]);
    let events = discover(&rig);
    assert!(found(&events).is_empty());
    assert_eq!(finished(&events), (1, false));
}

#[test]
fn a_search_with_no_answers_finishes_on_time_and_finds_nothing() {
    let config = SonyDisplayConfig {
        ircc: brick_remote_sim::IrccPublication::Silent,
        ..SonyDisplayConfig::default()
    };
    let rig = rig(config);
    let started = Instant::now();
    let events = discover(&rig);
    assert!(started.elapsed() < Duration::from_millis(300 + 2 * 40 + 1000));
    assert_eq!(events.len(), 1);
    assert_eq!(finished(&events), (0, false));
}

#[test]
fn stopping_a_search_ends_it_with_finished_and_nothing_after() {
    let config = SonyDisplayConfig {
        ircc: brick_remote_sim::IrccPublication::Silent,
        ..SonyDisplayConfig::default()
    };
    let rig = Arc::new(rig_with(config, |ports| ports.search_window = Duration::from_secs(30)));
    let events = Arc::new(Mutex::new(Vec::new()));
    let (searching, sink) = (rig.clone(), events.clone());
    let started = Instant::now();
    let search = thread::spawn(move || {
        searching
            .engine
            .discover_with(move |event| sink.lock().unwrap().push(event))
            .unwrap();
    });
    thread::sleep(Duration::from_millis(200));
    rig.engine.stop_discovery().unwrap();
    search.join().unwrap();
    assert!(started.elapsed() < Duration::from_secs(2));
    let events = events.lock().unwrap().clone();
    assert_eq!(finished(&events), (0, false));
}
