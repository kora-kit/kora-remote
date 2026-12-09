use std::io::{Read, Write};
use std::net::{Ipv4Addr, SocketAddr, TcpListener, TcpStream};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex, MutexGuard};
use std::thread::{self, JoinHandle};
use std::time::Duration;

use rsa::{BoxedUint, Pkcs1v15Sign, PublicKey};

const CNXN: u32 = u32::from_le_bytes(*b"CNXN");
const AUTH: u32 = u32::from_le_bytes(*b"AUTH");
const OPEN: u32 = u32::from_le_bytes(*b"OPEN");
const OKAY: u32 = u32::from_le_bytes(*b"OKAY");
const WRTE: u32 = u32::from_le_bytes(*b"WRTE");
const CLSE: u32 = u32::from_le_bytes(*b"CLSE");
const STLS: u32 = u32::from_le_bytes(*b"STLS");
const APP_LIST: &str = "cmd package query-activities";

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SeenMessage {
    pub command: [u8; 4],
    pub length: usize,
    pub check_word_ok: bool,
    pub checksum_ok: bool,
    pub before_connect: bool,
    pub stream_writes_without_ready: bool,
}

#[derive(Debug, Clone)]
pub struct AdbDeviceConfig {
    pub serial: String,
    pub version: u32,
    pub debugging: bool,
    pub approve: bool,
    pub tls: bool,
    pub corrupt_connect: bool,
    pub known_keys: Vec<String>,
    pub app_list_output: Vec<u8>,
    pub refused_commands: Vec<String>,
    pub key_output: Vec<u8>,
    pub commands: Vec<String>,
    pub seen: Vec<SeenMessage>,
    pub challenges: usize,
    pub signatures: usize,
    pub public_keys: usize,
}

impl Default for AdbDeviceConfig {
    fn default() -> Self {
        Self {
            serial: "SIM0001".into(),
            version: SKIPS_SUM,
            debugging: true,
            approve: true,
            tls: false,
            corrupt_connect: false,
            known_keys: Vec::new(),
            app_list_output: b"com.example.films/.Main\ncom.example.music/com.example.music.Start\n".to_vec(),
            refused_commands: Vec::new(),
            key_output: Vec::new(),
            commands: Vec::new(),
            seen: Vec::new(),
            challenges: 0,
            signatures: 0,
            public_keys: 0,
        }
    }
}

pub struct AdbDevice {
    address: SocketAddr,
    config: Arc<Mutex<AdbDeviceConfig>>,
    stop: Arc<AtomicBool>,
    thread: Option<JoinHandle<()>>,
}

fn locked<T>(mutex: &Mutex<T>) -> MutexGuard<'_, T> {
    match mutex.lock() {
        Ok(guard) => guard,
        Err(poisoned) => poisoned.into_inner(),
    }
}

const SKIPS_SUM: u32 = 0x0100_0001;

fn byte_sum(payload: &[u8]) -> u32 {
    payload.iter().map(|&byte| u32::from(byte)).sum()
}

fn message(command: u32, arg0: u32, arg1: u32, payload: &[u8], corrupt: bool) -> Vec<u8> {
    let length = u32::try_from(payload.len()).unwrap_or(0);
    let check = if corrupt { command } else { !command };
    let mut bytes = Vec::new();
    for value in [command, arg0, arg1, length, 0x5A5A_5A5A, check] {
        bytes.extend_from_slice(&value.to_le_bytes());
    }
    bytes.extend_from_slice(payload);
    bytes
}

fn decode_base64(text: &str) -> Option<Vec<u8>> {
    let value = |c: u8| match c {
        b'A'..=b'Z' => Some(c - b'A'),
        b'a'..=b'z' => Some(c - b'a' + 26),
        b'0'..=b'9' => Some(c - b'0' + 52),
        b'+' => Some(62),
        b'/' => Some(63),
        _ => None,
    };
    let mut bytes = Vec::new();
    for chunk in text.as_bytes().chunks(4) {
        let mut group = 0u32;
        let mut count = 0usize;
        for &c in chunk {
            if c == b'=' {
                break;
            }
            group = (group << 6) | u32::from(value(c)?);
            count += 1;
        }
        group <<= 6 * (4 - count);
        for index in 0..count.saturating_sub(1) {
            bytes.push((group >> (16 - 8 * index)) as u8);
        }
    }
    Some(bytes)
}

fn verifies(key_text: &str, token: &[u8], signature: &[u8]) -> bool {
    let Some(encoded) = key_text.split(' ').next() else {
        return false;
    };
    let Some(record) = decode_base64(encoded) else {
        return false;
    };
    if record.len() != 524 {
        return false;
    }
    let mut modulus: Vec<u8> = record[8..264].to_vec();
    modulus.reverse();
    let exponent = u32::from_le_bytes([record[520], record[521], record[522], record[523]]);
    let Ok(key) = PublicKey::new(
        BoxedUint::from_be_slice_vartime(&modulus),
        BoxedUint::from(u64::from(exponent)),
    ) else {
        return false;
    };
    key.verify(Pkcs1v15Sign::new::<sha1::Sha1>(), token, signature).is_ok()
}

struct Session<'a> {
    stream: TcpStream,
    config: &'a Mutex<AdbDeviceConfig>,
    token: [u8; 20],
    connected: bool,
    awaiting_ready: bool,
    next_id: u32,
}

impl Session<'_> {
    fn send(&mut self, command: u32, arg0: u32, arg1: u32, payload: &[u8]) -> bool {
        let corrupt = command == CNXN && locked(self.config).corrupt_connect;
        self.stream
            .write_all(&message(command, arg0, arg1, payload, corrupt))
            .is_ok()
    }

    fn challenge(&mut self) -> bool {
        let mut config = locked(self.config);
        config.challenges += 1;
        let count = config.challenges;
        drop(config);
        for (index, byte) in self.token.iter_mut().enumerate() {
            *byte = (index as u8).wrapping_mul(31).wrapping_add(count as u8);
        }
        let token = self.token;
        self.send(AUTH, 1, 0, &token)
    }

    fn accept(&mut self) -> bool {
        self.connected = true;
        let config = locked(self.config);
        let identity = format!("device:{}:ro.product.name=sim;", config.serial);
        let version = config.version;
        drop(config);
        self.send(CNXN, version, 262_144, identity.as_bytes())
    }

    fn read(&mut self) -> Option<(u32, u32, u32, Vec<u8>)> {
        let mut header = [0u8; 24];
        self.stream.read_exact(&mut header).ok()?;
        let word =
            |i: usize| u32::from_le_bytes([header[i * 4], header[i * 4 + 1], header[i * 4 + 2], header[i * 4 + 3]]);
        let length = usize::try_from(word(3)).ok()?;
        if length > 1024 * 1024 {
            return None;
        }
        let mut payload = vec![0; length];
        self.stream.read_exact(&mut payload).ok()?;
        let command = word(0);
        let writes_without_ready = command == WRTE && self.awaiting_ready;
        let mut config = locked(self.config);
        let sums = !self.connected || config.version < SKIPS_SUM;
        let expected = if sums { byte_sum(&payload) } else { 0 };
        config.seen.push(SeenMessage {
            command: command.to_le_bytes(),
            length,
            check_word_ok: word(5) == !command,
            checksum_ok: word(4) == expected,
            before_connect: !self.connected,
            stream_writes_without_ready: writes_without_ready,
        });
        Some((command, word(1), word(2), payload))
    }

    fn shell(&mut self, local: u32, payload: &[u8]) -> bool {
        let text = String::from_utf8_lossy(payload);
        let Some(command) = text.trim_end_matches('\0').strip_prefix("shell:") else {
            return self.send(CLSE, 0, local, &[]);
        };
        let command = command.to_owned();
        let mut config = locked(self.config);
        config.commands.push(command.clone());
        let refused = config.refused_commands.iter().any(|prefix| command.starts_with(prefix));
        let output = if command.starts_with(APP_LIST) {
            config.app_list_output.clone()
        } else if command.starts_with("input ") {
            config.key_output.clone()
        } else if command.starts_with("am start") {
            b"Starting: Intent".to_vec()
        } else {
            Vec::new()
        };
        drop(config);
        if refused {
            return self.send(CLSE, 0, local, &[]);
        }
        self.next_id += 1;
        let remote = self.next_id;
        if !self.send(OKAY, remote, local, &[]) {
            return false;
        }
        if !output.is_empty() {
            if !self.send(WRTE, remote, local, &output) {
                return false;
            }
            self.awaiting_ready = true;
            match self.read() {
                Some((OKAY, _, _, _)) => self.awaiting_ready = false,
                _ => return false,
            }
        }
        self.send(CLSE, remote, local, &[])
    }

    fn serve(&mut self) {
        while let Some((command, arg0, arg1, payload)) = self.read() {
            let ok = match command {
                CNXN if !self.connected => {
                    if locked(self.config).tls {
                        self.send(STLS, 0x0100_0000, 0, &[]);
                        return;
                    }
                    self.challenge()
                }
                AUTH if arg0 == 2 => {
                    let mut config = locked(self.config);
                    config.signatures += 1;
                    let known = config.known_keys.iter().any(|key| verifies(key, &self.token, &payload));
                    drop(config);
                    if known { self.accept() } else { self.challenge() }
                }
                AUTH if arg0 == 3 => {
                    let mut config = locked(self.config);
                    config.public_keys += 1;
                    let approve = config.approve;
                    if approve {
                        let text = String::from_utf8_lossy(&payload).trim_end_matches('\0').to_owned();
                        config.known_keys.push(text);
                    }
                    drop(config);
                    !approve || self.accept()
                }
                OPEN if self.connected => self.shell(arg0, &payload),
                _ => {
                    let _ = arg1;
                    true
                }
            };
            if !ok {
                return;
            }
        }
    }
}

impl AdbDevice {
    pub fn start(config: AdbDeviceConfig) -> Self {
        let listener = TcpListener::bind((Ipv4Addr::LOCALHOST, 0)).ok();
        let address = listener
            .as_ref()
            .and_then(|l| l.local_addr().ok())
            .unwrap_or_else(|| SocketAddr::from((Ipv4Addr::LOCALHOST, 9)));
        let config = Arc::new(Mutex::new(config));
        let stop = Arc::new(AtomicBool::new(false));
        let (shared, stopped) = (config.clone(), stop.clone());
        let thread = listener.map(|listener| {
            thread::spawn(move || {
                let _ = listener.set_nonblocking(true);
                while !stopped.load(Ordering::SeqCst) {
                    match listener.accept() {
                        Ok((stream, _)) => {
                            let _ = stream.set_nonblocking(false);
                            if !locked(&shared).debugging {
                                drop(stream);
                                continue;
                            }
                            let shared = shared.clone();
                            thread::spawn(move || {
                                let _ = stream.set_read_timeout(Some(Duration::from_secs(70)));
                                let mut session = Session {
                                    stream,
                                    config: &shared,
                                    token: [0; 20],
                                    connected: false,
                                    awaiting_ready: false,
                                    next_id: 100,
                                };
                                session.serve();
                            });
                        }
                        Err(_) => thread::sleep(Duration::from_millis(10)),
                    }
                }
            })
        });
        Self {
            address,
            config,
            stop,
            thread,
        }
    }

    pub fn address(&self) -> SocketAddr {
        self.address
    }

    pub fn config(&self) -> AdbDeviceConfig {
        locked(&self.config).clone()
    }

    pub fn update(&self, change: impl FnOnce(&mut AdbDeviceConfig)) {
        change(&mut locked(&self.config));
    }
}

impl Drop for AdbDevice {
    fn drop(&mut self) {
        self.stop.store(true, Ordering::SeqCst);
        if let Some(thread) = self.thread.take() {
            let _ = thread.join();
        }
    }
}
