#![forbid(unsafe_code)]

pub mod adb;

use std::net::{Ipv4Addr, SocketAddr, UdpSocket};
use std::time::{Duration, Instant};

use brick_remote_codec::HttpUrl;
use ureq::Agent;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum NetError {
    Unreachable,
    Timeout,
    TooLarge,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Reply {
    pub status: u16,
    pub body: Vec<u8>,
}

#[derive(Debug, Clone)]
pub struct Request<'a> {
    pub url: &'a HttpUrl,
    pub headers: &'a [(&'a str, &'a str)],
    pub body: Option<&'a [u8]>,
    pub timeout: Duration,
    pub limit: usize,
}

pub fn send(request: &Request<'_>) -> Result<Reply, NetError> {
    let agent: Agent = Agent::config_builder()
        .timeout_global(Some(request.timeout))
        .http_status_as_error(false)
        .proxy(None)
        .max_redirects(0)
        .build()
        .into();
    let url = request.url.to_url();
    let result = match request.body {
        Some(body) => {
            let mut builder = agent.post(&url);
            for (name, value) in request.headers {
                builder = builder.header(*name, *value);
            }
            builder.send(body)
        }
        None => {
            let mut builder = agent.get(&url);
            for (name, value) in request.headers {
                builder = builder.header(*name, *value);
            }
            builder.call()
        }
    };
    let mut response = result.map_err(map_error)?;
    let status = response.status().as_u16();
    let body = response
        .body_mut()
        .with_config()
        .limit(u64::try_from(request.limit).unwrap_or(u64::MAX))
        .read_to_vec()
        .map_err(map_error)?;
    Ok(Reply { status, body })
}

fn map_error(error: ureq::Error) -> NetError {
    match error {
        ureq::Error::Timeout(_) => NetError::Timeout,
        ureq::Error::BodyExceedsLimit(_) => NetError::TooLarge,
        ureq::Error::Io(io) if io.kind() == std::io::ErrorKind::TimedOut => NetError::Timeout,
        ureq::Error::Io(io) if io.kind() == std::io::ErrorKind::WouldBlock => NetError::Timeout,
        _ => NetError::Unreachable,
    }
}

pub fn unicast_search(target: SocketAddr, payload: &[u8], wait: Duration, limit: usize) -> Option<Vec<u8>> {
    let socket = UdpSocket::bind(SocketAddr::from((Ipv4Addr::UNSPECIFIED, 0))).ok()?;
    socket.send_to(payload, target).ok()?;
    let deadline = Instant::now() + wait;
    let mut buffer = vec![0; limit];
    loop {
        let remaining = deadline.checked_duration_since(Instant::now())?;
        socket
            .set_read_timeout(Some(remaining.max(Duration::from_millis(1))))
            .ok()?;
        let (size, from) = socket.recv_from(&mut buffer).ok()?;
        if from.ip() == target.ip() {
            buffer.truncate(size);
            return Some(buffer);
        }
    }
}

pub fn broadcast_for(device: Ipv4Addr) -> Option<Ipv4Addr> {
    if_addrs::get_if_addrs()
        .ok()?
        .into_iter()
        .find_map(|interface| match interface.addr {
            if_addrs::IfAddr::V4(v4) if !v4.ip.is_loopback() => {
                let mask = u32::from(v4.netmask);
                let same_network = u32::from(v4.ip) & mask == u32::from(device) & mask;
                same_network.then(|| v4.broadcast.unwrap_or_else(|| Ipv4Addr::from(u32::from(v4.ip) | !mask)))
            }
            _ => None,
        })
}

pub fn send_broadcast(target: Ipv4Addr, ports: &[u16], payload: &[u8]) -> bool {
    let Ok(socket) = UdpSocket::bind(SocketAddr::from((Ipv4Addr::UNSPECIFIED, 0))) else {
        return false;
    };
    if socket.set_broadcast(true).is_err() {
        return false;
    }
    let mut sent = false;
    for port in ports {
        sent |= socket.send_to(payload, SocketAddr::from((target, *port))).is_ok();
    }
    sent
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum SearchError {
    Denied,
    Unavailable,
}

fn search_error(error: &std::io::Error) -> SearchError {
    if error.kind() == std::io::ErrorKind::PermissionDenied {
        SearchError::Denied
    } else {
        SearchError::Unavailable
    }
}

pub struct SearchSocket(UdpSocket);

impl SearchSocket {
    pub fn open() -> Result<Self, SearchError> {
        let socket = UdpSocket::bind(SocketAddr::from((Ipv4Addr::UNSPECIFIED, 0))).map_err(|e| search_error(&e))?;
        socket.set_multicast_ttl_v4(2).map_err(|e| search_error(&e))?;
        Ok(Self(socket))
    }

    pub fn send(&self, payload: &[u8], target: SocketAddr) -> Result<(), SearchError> {
        self.0.send_to(payload, target).map(drop).map_err(|e| search_error(&e))
    }

    pub fn receive(&self, wait: Duration, limit: usize) -> Option<(Vec<u8>, Ipv4Addr)> {
        self.0.set_read_timeout(Some(wait.max(Duration::from_millis(1)))).ok()?;
        let mut buffer = vec![0u8; limit + 1];
        let (size, from) = self.0.recv_from(&mut buffer).ok()?;
        let std::net::IpAddr::V4(ip) = from.ip() else {
            return Some((Vec::new(), Ipv4Addr::UNSPECIFIED));
        };
        buffer.truncate(size);
        Some((buffer, ip))
    }
}

pub fn has_local_network() -> bool {
    if_addrs::get_if_addrs().is_ok_and(|interfaces| {
        interfaces
            .iter()
            .any(|interface| matches!(&interface.addr, if_addrs::IfAddr::V4(v4) if !v4.ip.is_loopback()))
    })
}
