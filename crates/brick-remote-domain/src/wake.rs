use std::net::{IpAddr, Ipv4Addr, ToSocketAddrs};
use std::thread;
use std::time::Instant;

use brick_engine::{Command, CommandBus, CommandError, SharedStore};
use brick_remote_codec::sony::{self, Call, Failure, Rpc, Stage};
use brick_remote_net::{broadcast_for, send_broadcast};

use crate::control::load;
use crate::rejection::Rejection;
use crate::sony::{SonyClient, SonyPorts};

const MAGIC_ROUNDS: usize = 3;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Wake {
    Ready,
    GaveUp,
}

pub struct WakeDevice {
    pub device_id: String,
}

impl Command for WakeDevice {
    const NAME: &'static str = "remote.device.wake";
    type Output = Wake;
}

pub fn register(bus: &mut CommandBus, store: &SharedStore, ports: SonyPorts) -> Result<(), CommandError> {
    let s = store.clone();
    bus.register(move |command: WakeDevice| wake(&s, &command.device_id, ports))?;
    Ok(())
}

fn ipv4_of(address: &str) -> Option<Ipv4Addr> {
    (address, 0).to_socket_addrs().ok()?.find_map(|addr| match addr.ip() {
        IpAddr::V4(ip) => Some(ip),
        IpAddr::V6(_) => None,
    })
}

fn wake(store: &SharedStore, device_id: &str, ports: SonyPorts) -> Result<Wake, CommandError> {
    type C = WakeDevice;
    let target = load::<C>(store, device_id)?;
    let secret = target.secret.ok_or_else(|| Rejection::NotPaired.error::<C>())?;
    let hardware_address = target
        .hardware_address
        .ok_or_else(|| Rejection::NoHardwareAddress.error::<C>())?;
    let packet = sony::magic_packet(&hardware_address).ok_or_else(|| Rejection::NoHardwareAddress.error::<C>())?;
    let client = SonyClient::new(&target.address, ports, Some(&secret), Stage::Paired);
    let turn_on = || client.call(&Rpc::set_power_status(true), Call::Power).is_ok();
    let woke_from_standby = matches!(client.is_active(), Ok(false) | Err(Failure::Asleep)) && turn_on();
    if !woke_from_standby {
        let broadcast = ports
            .wake_broadcast
            .or_else(|| ipv4_of(&target.address).and_then(broadcast_for))
            .ok_or_else(|| Rejection::Unreachable.error::<C>())?;
        for round in 0..MAGIC_ROUNDS {
            if round > 0 {
                thread::sleep(ports.wake_gap);
            }
            send_broadcast(broadcast, &ports.wake_ports, &packet);
        }
    }
    let started = Instant::now();
    while started.elapsed() < ports.wake_timeout {
        if matches!(client.is_active(), Ok(true)) {
            if !woke_from_standby {
                turn_on();
            }
            return Ok(Wake::Ready);
        }
        thread::sleep(ports.wake_poll);
    }
    Ok(Wake::GaveUp)
}
