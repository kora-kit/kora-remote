use std::net::{Ipv4Addr, SocketAddr, UdpSocket};
use std::time::Duration;

use brick_remote_domain::api::engine::{RemoteConnection, RemoteWake};
use brick_remote_sim::SonyDisplayConfig;

use crate::sony::{Rig, rig_with};

const MAC: &str = "02:00:00:00:00:01";

fn magic() -> Vec<u8> {
    let mac = [0x02, 0, 0, 0, 0, 0x01];
    let mut packet = vec![0xFF; 6];
    for _ in 0..16 {
        packet.extend_from_slice(&mac);
    }
    packet
}

fn listener() -> UdpSocket {
    let socket = UdpSocket::bind(SocketAddr::from((Ipv4Addr::LOCALHOST, 0))).unwrap();
    socket.set_read_timeout(Some(Duration::from_millis(100))).unwrap();
    socket
}

fn received(socket: &UdpSocket) -> Vec<Vec<u8>> {
    let mut buffer = [0u8; 512];
    let mut packets = Vec::new();
    while let Ok((size, _)) = socket.recv_from(&mut buffer) {
        packets.push(buffer[..size].to_vec());
    }
    packets
}

fn paired_with(config: SonyDisplayConfig, second_port: u16) -> (Rig, String) {
    let rig = rig_with(config, |ports| ports.wake_ports[1] = second_port);
    let id = rig
        .engine
        .add_network_device("Lounge".into(), "sony-bravia".into(), "127.0.0.1".into(), None, None)
        .unwrap()
        .id;
    rig.engine.complete_pairing(id.clone(), "4321".into()).unwrap();
    (rig, id)
}

fn sleeping_silently() -> SonyDisplayConfig {
    SonyDisplayConfig {
        mac: MAC.into(),
        answers_when_off: false,
        ..SonyDisplayConfig::default()
    }
}

#[test]
fn a_silent_display_is_woken_by_magic_packets_on_both_wake_ports_only() {
    let other = listener();
    let (rig, id) = paired_with(sleeping_silently(), other.local_addr().unwrap().port());
    rig.display.update(|config| config.active = false);
    assert_eq!(
        rig.engine.open_connection(id.clone()).unwrap(),
        RemoteConnection::Unreachable { can_wake: true }
    );
    assert_eq!(rig.engine.wake_device(id.clone()).unwrap(), RemoteWake::Ready);
    let at_display = rig.display.config().wake_packets;
    let at_other = received(&other);
    assert_eq!(at_display.len(), 3);
    assert_eq!(at_other.len(), 3);
    assert!(at_display.iter().chain(&at_other).all(|packet| *packet == magic()));
    assert!(matches!(
        rig.engine.open_connection(id).unwrap(),
        RemoteConnection::Ready { .. }
    ));
}

#[test]
fn a_display_in_standby_is_turned_on_without_magic_packets() {
    let other = listener();
    let (rig, id) = paired_with(SonyDisplayConfig::default(), other.local_addr().unwrap().port());
    rig.display.update(|config| config.active = false);
    assert_eq!(rig.engine.wake_device(id).unwrap(), RemoteWake::Ready);
    assert!(rig.display.config().active);
    assert!(rig.display.config().wake_packets.is_empty());
    assert!(received(&other).is_empty());
}

#[test]
fn a_display_that_never_answers_gives_up() {
    let other = listener();
    let config = SonyDisplayConfig {
        mac: "02:00:00:00:00:99".into(),
        ..sleeping_silently()
    };
    let (rig, id) = paired_with(config, other.local_addr().unwrap().port());
    rig.display.update(|config| {
        config.mac = MAC.into();
        config.active = false;
    });
    assert_eq!(rig.engine.wake_device(id).unwrap(), RemoteWake::GaveUp);
}

#[test]
fn a_display_without_a_known_hardware_address_cannot_be_woken() {
    let config = SonyDisplayConfig {
        mac: String::new(),
        ..SonyDisplayConfig::default()
    };
    let (rig, id) = paired_with(config, 9);
    assert_eq!(
        rig.engine.wake_device(id).err().map(|failure| failure.code).as_deref(),
        Some("remote.no_hardware_address")
    );
}
