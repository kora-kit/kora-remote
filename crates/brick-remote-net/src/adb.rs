use std::io::{ErrorKind, Read, Write};
use std::net::{SocketAddr, TcpStream};
use std::time::{Duration, Instant};

use brick_remote_codec::adb::{
    self, AUTH_PUBLIC_KEY, AUTH_SIGNATURE, AUTH_TOKEN, DeviceIdentity, HEADER_BYTES, Header, Kind, MAX_PAYLOAD,
    MAX_PAYLOAD_BEFORE_CONNECT, ProtocolError,
};

pub const CONNECT_TIMEOUT: Duration = Duration::from_secs(5);
pub const APPROVAL_TIMEOUT: Duration = Duration::from_secs(60);
pub const COMMAND_TIMEOUT: Duration = Duration::from_secs(3);
pub const MAX_OUTPUT: usize = 1024 * 1024;

pub trait Signer {
    fn sign(&self, token: &[u8]) -> Option<Vec<u8>>;
    fn public_key(&self) -> Option<Vec<u8>>;
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum AdbFailure {
    Unreachable,
    ClosedBeforeConnect,
    NotApproved,
    Protocol,
    UnsupportedDevice,
    NeedsCodePairing,
    Rejected,
    Timeout,
    KeyUnavailable,
}

impl From<ProtocolError> for AdbFailure {
    fn from(_: ProtocolError) -> Self {
        Self::Protocol
    }
}

pub struct AdbLink {
    stream: TcpStream,
    max_payload: u32,
    next_id: u32,
    version: u32,
    identity: DeviceIdentity,
}

struct Message {
    header: Header,
    payload: Vec<u8>,
}

fn io_failure(error: &std::io::Error, waiting: AdbFailure) -> AdbFailure {
    match error.kind() {
        ErrorKind::WouldBlock | ErrorKind::TimedOut => waiting,
        ErrorKind::UnexpectedEof | ErrorKind::ConnectionReset | ErrorKind::ConnectionAborted => {
            AdbFailure::ClosedBeforeConnect
        }
        _ => AdbFailure::Unreachable,
    }
}

fn send(stream: &mut TcpStream, kind: Kind, args: (u32, u32), payload: &[u8], version: u32) -> Result<(), AdbFailure> {
    stream
        .write_all(&adb::encode(kind, args.0, args.1, payload, version))
        .map_err(|_| AdbFailure::Unreachable)
}

fn receive(stream: &mut TcpStream, waiting: AdbFailure) -> Result<Message, AdbFailure> {
    let mut bytes = [0u8; HEADER_BYTES];
    stream
        .read_exact(&mut bytes)
        .map_err(|error| io_failure(&error, waiting))?;
    let header = adb::read_header(&bytes, MAX_PAYLOAD)?;
    let mut payload = vec![0u8; usize::try_from(header.length).map_err(|_| AdbFailure::Protocol)?];
    stream
        .read_exact(&mut payload)
        .map_err(|error| io_failure(&error, AdbFailure::Protocol))?;
    adb::check_payload(&header, &payload)?;
    Ok(Message { header, payload })
}

impl AdbLink {
    pub fn connect(address: SocketAddr, signer: &dyn Signer, approval: Option<Duration>) -> Result<Self, AdbFailure> {
        let mut stream = TcpStream::connect_timeout(&address, CONNECT_TIMEOUT).map_err(|_| AdbFailure::Unreachable)?;
        stream.set_nodelay(true).map_err(|_| AdbFailure::Unreachable)?;
        let mut deadline = Instant::now() + CONNECT_TIMEOUT;
        let mut waiting = AdbFailure::Unreachable;
        let before = adb::ORIGINAL_VERSION;
        send(
            &mut stream,
            Kind::Connect,
            (adb::VERSION, MAX_PAYLOAD),
            adb::HOST_IDENTITY,
            before,
        )?;
        let (mut signed, mut offered) = (false, false);
        loop {
            let left = deadline.saturating_duration_since(Instant::now());
            if left.is_zero() {
                return Err(waiting);
            }
            stream
                .set_read_timeout(Some(left))
                .map_err(|_| AdbFailure::Unreachable)?;
            let message = receive(&mut stream, waiting)?;
            match message.header.kind {
                Kind::Auth if message.header.arg0 == AUTH_TOKEN => {
                    if message.payload.len() != adb::TOKEN_BYTES {
                        return Err(AdbFailure::Protocol);
                    }
                    if !signed {
                        signed = true;
                        let signature = signer.sign(&message.payload).ok_or(AdbFailure::KeyUnavailable)?;
                        send(&mut stream, Kind::Auth, (AUTH_SIGNATURE, 0), &signature, before)?;
                    } else if !offered {
                        let Some(approval) = approval else {
                            return Err(AdbFailure::NotApproved);
                        };
                        offered = true;
                        let key = signer.public_key().ok_or(AdbFailure::KeyUnavailable)?;
                        if key.len() > MAX_PAYLOAD_BEFORE_CONNECT {
                            return Err(AdbFailure::KeyUnavailable);
                        }
                        send(&mut stream, Kind::Auth, (AUTH_PUBLIC_KEY, 0), &key, before)?;
                        deadline = Instant::now() + approval;
                        waiting = AdbFailure::NotApproved;
                    } else {
                        return Err(AdbFailure::NotApproved);
                    }
                }
                Kind::Connect => {
                    let (version, max_payload) = (message.header.arg0, message.header.arg1);
                    if !adb::supported_device(version, max_payload) {
                        return Err(AdbFailure::UnsupportedDevice);
                    }
                    let identity = adb::read_identity(&message.payload).ok_or(AdbFailure::Protocol)?;
                    return Ok(Self {
                        stream,
                        max_payload: max_payload.min(MAX_PAYLOAD),
                        next_id: 1,
                        version: adb::version_in_use(version),
                        identity,
                    });
                }
                Kind::StartTls => return Err(AdbFailure::NeedsCodePairing),
                _ => {}
            }
        }
    }

    pub fn identity(&self) -> &DeviceIdentity {
        &self.identity
    }

    pub fn run(&mut self, command: &str) -> Result<Vec<u8>, AdbFailure> {
        let service = adb::shell(command);
        if service.len() > usize::try_from(self.max_payload).unwrap_or(usize::MAX) {
            return Err(AdbFailure::Rejected);
        }
        let local = self.next_id;
        self.next_id = self.next_id.checked_add(1).unwrap_or(1);
        self.stream
            .set_read_timeout(Some(COMMAND_TIMEOUT))
            .map_err(|_| AdbFailure::Unreachable)?;
        send(&mut self.stream, Kind::Open, (local, 0), &service, self.version)?;
        let mut remote = None;
        let mut output = Vec::new();
        loop {
            let message = receive(&mut self.stream, AdbFailure::Timeout).map_err(|failure| match failure {
                AdbFailure::ClosedBeforeConnect => AdbFailure::Unreachable,
                other => other,
            })?;
            let header = message.header;
            if header.arg1 != local {
                continue;
            }
            match (header.kind, remote) {
                (Kind::Ready, None) => remote = Some(header.arg0),
                (Kind::Close, None) => return Err(AdbFailure::Rejected),
                (Kind::Write, Some(id)) if id == header.arg0 => {
                    if output.len() + message.payload.len() > MAX_OUTPUT {
                        return Err(AdbFailure::Protocol);
                    }
                    output.extend_from_slice(&message.payload);
                    send(&mut self.stream, Kind::Ready, (local, id), &[], self.version)?;
                }
                (Kind::Close, Some(id)) if id == header.arg0 => return Ok(output),
                _ => {}
            }
        }
    }
}
