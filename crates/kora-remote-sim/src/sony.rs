use std::net::{Ipv4Addr, SocketAddr, TcpListener, UdpSocket};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Arc, Mutex, MutexGuard};
use std::thread::{self, JoinHandle};
use std::time::Duration;

use serde_json::{Value, json};

use crate::http::{Incoming, read_request, respond};

const SCPD_PATH: &str = "/sim/ircc-scpd.xml";
const DESCRIPTION_PATH: &str = "/sim/description.xml";
const IRCC_TYPE: &str = "urn:schemas-sony-com:service:IRCC:1";

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum IrccPublication {
    Argument(String),
    NoService,
    NoAction,
    Silent,
}

#[derive(Debug, Clone)]
pub struct SonyDisplayConfig {
    pub model: String,
    pub psk: String,
    pub mac: String,
    pub control_enabled: bool,
    pub active: bool,
    pub muted: bool,
    pub ircc: IrccPublication,
    pub buttons: Vec<(String, String)>,
    pub methods: Vec<(String, String)>,
    pub keyboard_active: bool,
    pub apps: Vec<(String, String)>,
    pub inputs: Vec<(String, String, String)>,
    pub launch_error: Option<i64>,
    pub text_received: Vec<String>,
    pub launched: Vec<String>,
    pub chosen_input: Option<String>,
    pub answers_when_off: bool,
    pub wake_packets: Vec<Vec<u8>>,
}

impl Default for SonyDisplayConfig {
    fn default() -> Self {
        let buttons = [
            ("Up", "AAAAAQAAAAEAAAB0Aw=="),
            ("Down", "AAAAAQAAAAEAAAB1Aw=="),
            ("Left", "AAAAAQAAAAEAAAA0Aw=="),
            ("Right", "AAAAAQAAAAEAAAAzAw=="),
            ("Confirm", "AAAAAQAAAAEAAABlAw=="),
            ("Return", "AAAAAgAAAJcAAAAjAw=="),
            ("Home", "AAAAAQAAAAEAAABgAw=="),
        ];
        let methods = [
            ("system", "getInterfaceInformation"),
            ("system", "getSystemInformation"),
            ("system", "getPowerStatus"),
            ("system", "setPowerStatus"),
            ("system", "getRemoteControllerInfo"),
            ("audio", "setAudioVolume"),
            ("audio", "getVolumeInformation"),
            ("audio", "setAudioMute"),
            ("appControl", "setTextForm"),
            ("appControl", "getApplicationList"),
            ("appControl", "setActiveApp"),
            ("avContent", "getCurrentExternalInputsStatus"),
            ("avContent", "setPlayContent"),
        ];
        Self {
            model: "SIM-DISPLAY-1".into(),
            psk: "4321".into(),
            mac: "02:00:00:00:00:01".into(),
            control_enabled: true,
            active: true,
            muted: false,
            ircc: IrccPublication::Argument("CodeArgument".into()),
            buttons: buttons.iter().map(|(n, v)| ((*n).into(), (*v).into())).collect(),
            methods: methods.iter().map(|(s, m)| ((*s).into(), (*m).into())).collect(),
            keyboard_active: true,
            apps: vec![
                ("Sim Video".into(), "localapp://sim?auid=video".into()),
                ("Sim Music".into(), "localapp://sim?auid=music".into()),
            ],
            inputs: vec![
                ("Console".into(), "HDMI 1".into(), "extInput:hdmi?port=1".into()),
                (String::new(), "HDMI 2".into(), "extInput:hdmi?port=2".into()),
            ],
            launch_error: None,
            text_received: Vec::new(),
            launched: Vec::new(),
            chosen_input: None,
            answers_when_off: true,
            wake_packets: Vec::new(),
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Recorded {
    pub path: String,
    pub soap_action: Option<String>,
    pub psk: Option<String>,
    pub body: String,
}

struct State {
    config: SonyDisplayConfig,
    recorded: Vec<Recorded>,
}

pub struct SonyDisplay {
    http_port: u16,
    search_port: u16,
    wake_port: u16,
    state: Arc<Mutex<State>>,
    stop: Arc<AtomicBool>,
    threads: Vec<JoinHandle<()>>,
}

fn lock(state: &Mutex<State>) -> MutexGuard<'_, State> {
    match state.lock() {
        Ok(guard) => guard,
        Err(poisoned) => poisoned.into_inner(),
    }
}

impl SonyDisplay {
    pub fn start(config: SonyDisplayConfig) -> std::io::Result<Self> {
        let listener = TcpListener::bind(SocketAddr::from((Ipv4Addr::LOCALHOST, 0)))?;
        listener.set_nonblocking(true)?;
        let udp = UdpSocket::bind(SocketAddr::from((Ipv4Addr::LOCALHOST, 0)))?;
        udp.set_read_timeout(Some(Duration::from_millis(50)))?;
        let wake = UdpSocket::bind(SocketAddr::from((Ipv4Addr::LOCALHOST, 0)))?;
        wake.set_read_timeout(Some(Duration::from_millis(50)))?;
        let wake_port = wake.local_addr()?.port();
        let http_port = listener.local_addr()?.port();
        let search_port = udp.local_addr()?.port();
        let state = Arc::new(Mutex::new(State {
            config,
            recorded: Vec::new(),
        }));
        let stop = Arc::new(AtomicBool::new(false));
        let http = {
            let state = state.clone();
            let stop = stop.clone();
            thread::spawn(move || serve_http(&listener, &state, &stop))
        };
        let search = {
            let state = state.clone();
            let stop = stop.clone();
            thread::spawn(move || serve_search(&udp, http_port, &state, &stop))
        };
        let waker = {
            let state = state.clone();
            let stop = stop.clone();
            thread::spawn(move || serve_wake(&wake, &state, &stop))
        };
        Ok(Self {
            http_port,
            search_port,
            wake_port,
            state,
            stop,
            threads: vec![http, search, waker],
        })
    }

    pub fn http_port(&self) -> u16 {
        self.http_port
    }

    pub fn wake_port(&self) -> u16 {
        self.wake_port
    }

    pub fn search_port(&self) -> u16 {
        self.search_port
    }

    pub fn recorded(&self) -> Vec<Recorded> {
        lock(&self.state).recorded.clone()
    }

    pub fn update(&self, change: impl FnOnce(&mut SonyDisplayConfig)) {
        change(&mut lock(&self.state).config);
    }

    pub fn config(&self) -> SonyDisplayConfig {
        lock(&self.state).config.clone()
    }
}

impl Drop for SonyDisplay {
    fn drop(&mut self) {
        self.stop.store(true, Ordering::SeqCst);
        for thread in self.threads.drain(..) {
            let _ = thread.join();
        }
    }
}

fn serve_http(listener: &TcpListener, state: &Mutex<State>, stop: &AtomicBool) {
    while !stop.load(Ordering::SeqCst) {
        match listener.accept() {
            Ok((stream, _)) => {
                let _ = stream.set_nonblocking(false);
                let silent = {
                    let config = &lock(state).config;
                    !config.active && !config.answers_when_off
                };
                if silent {
                    continue;
                }
                if let Some(request) = read_request(&stream) {
                    let (status, content_type, body) = handle(&request, state);
                    respond(&stream, status, content_type, &body);
                }
            }
            Err(_) => thread::sleep(Duration::from_millis(5)),
        }
    }
}

fn serve_search(socket: &UdpSocket, http_port: u16, state: &Mutex<State>, stop: &AtomicBool) {
    let mut buffer = [0u8; 2048];
    while !stop.load(Ordering::SeqCst) {
        let Ok((size, from)) = socket.recv_from(&mut buffer) else {
            continue;
        };
        let text = String::from_utf8_lossy(&buffer[..size]);
        let silent = lock(state).config.ircc == IrccPublication::Silent;
        if silent || !text.starts_with("M-SEARCH * HTTP/1.1\r\n") || !text.contains("MAN: \"ssdp:discover\"") {
            continue;
        }
        let answer = format!(
            "HTTP/1.1 200 OK\r\nCACHE-CONTROL: max-age=1800\r\nEXT:\r\nLOCATION: http://127.0.0.1:{http_port}{DESCRIPTION_PATH}\r\nST: {IRCC_TYPE}\r\nUSN: uuid:sim-display::{IRCC_TYPE}\r\n\r\n"
        );
        let _ = socket.send_to(answer.as_bytes(), from);
    }
}

fn serve_wake(socket: &UdpSocket, state: &Mutex<State>, stop: &AtomicBool) {
    let mut buffer = [0u8; 512];
    while !stop.load(Ordering::SeqCst) {
        let Ok((size, _)) = socket.recv_from(&mut buffer) else {
            continue;
        };
        let packet = buffer[..size].to_vec();
        let mut state = lock(state);
        let mac: Vec<u8> = state
            .config
            .mac
            .split(':')
            .filter_map(|part| u8::from_str_radix(part, 16).ok())
            .collect();
        let mut expected = vec![0xFF; 6];
        for _ in 0..16 {
            expected.extend_from_slice(&mac);
        }
        if packet == expected {
            state.config.active = true;
        }
        state.config.wake_packets.push(packet);
    }
}

fn handle(request: &Incoming, state: &Mutex<State>) -> (u16, &'static str, Vec<u8>) {
    let mut state = lock(state);
    state.recorded.push(Recorded {
        path: request.path.clone(),
        soap_action: request.header("SOAPACTION").map(str::to_owned),
        psk: request.header("X-Auth-PSK").map(str::to_owned),
        body: String::from_utf8_lossy(&request.body).into_owned(),
    });
    let config = &mut state.config;
    match (request.method.as_str(), request.path.as_str()) {
        ("GET", DESCRIPTION_PATH) => (200, "text/xml", description(config).into_bytes()),
        ("GET", SCPD_PATH) => (200, "text/xml", scpd(config).into_bytes()),
        ("POST", "/sony/ircc") => ircc(request, config),
        ("POST", path) if path.starts_with("/sony/") => rpc(request, &path["/sony/".len()..], config),
        _ => (404, "text/plain", Vec::new()),
    }
}

fn authorized(request: &Incoming, config: &SonyDisplayConfig) -> Result<(), u16> {
    if !config.control_enabled {
        return Err(403);
    }
    if request.header("X-Auth-PSK") != Some(config.psk.as_str()) {
        return Err(401);
    }
    Ok(())
}

fn ircc(request: &Incoming, config: &SonyDisplayConfig) -> (u16, &'static str, Vec<u8>) {
    if let Err(status) = authorized(request, config) {
        return (status, "text/xml", Vec::new());
    }
    (200, "text/xml", Vec::new())
}

fn rpc(request: &Incoming, service: &str, config: &mut SonyDisplayConfig) -> (u16, &'static str, Vec<u8>) {
    let Ok(call) = serde_json::from_slice::<Value>(&request.body) else {
        return (400, "application/json", Vec::new());
    };
    let id = call.get("id").cloned().unwrap_or(Value::Null);
    let method = call
        .get("method")
        .and_then(Value::as_str)
        .unwrap_or_default()
        .to_owned();
    let known = (service == "guide" && method == "getSupportedApiInfo")
        || config.methods.iter().any(|(s, m)| s == service && *m == method);
    let reply = |value: Value| (200, "application/json", value.to_string().into_bytes());
    if !known {
        return reply(json!({ "error": [12, "no such method"], "id": id }));
    }
    let needs_auth = matches!(
        method.as_str(),
        "getSystemInformation"
            | "setPowerStatus"
            | "setAudioVolume"
            | "setAudioMute"
            | "setTextForm"
            | "getApplicationList"
            | "setActiveApp"
            | "setPlayContent"
    );
    if needs_auth && let Err(status) = authorized(request, config) {
        return reply(json!({ "error": [status, "denied"], "id": id }));
    }
    let params = call
        .get("params")
        .and_then(|p| p.get(0))
        .cloned()
        .unwrap_or(Value::Null);
    let result = match method.as_str() {
        "getInterfaceInformation" => json!([{ "modelName": config.model, "productCategory": "tv" }]),
        "getSystemInformation" => json!([{ "model": config.model, "macAddr": config.mac, "serial": "SIM-SERIAL" }]),
        "getPowerStatus" => json!([{ "status": if config.active { "active" } else { "standby" } }]),
        "setPowerStatus" => {
            config.active = params.get("status").and_then(Value::as_bool).unwrap_or(config.active);
            json!([])
        }
        "getRemoteControllerInfo" => {
            let buttons: Vec<Value> = config
                .buttons
                .iter()
                .map(|(name, value)| json!({ "name": name, "value": value }))
                .collect();
            json!([{ "bundled": true, "type": "SIM" }, buttons])
        }
        "getSupportedApiInfo" => supported(config),
        "getVolumeInformation" => json!([[{ "target": "speaker", "volume": 10, "mute": config.muted }]]),
        "setAudioMute" => {
            config.muted = params.get("status").and_then(Value::as_bool).unwrap_or(config.muted);
            json!([0])
        }
        "setTextForm" => {
            if !config.keyboard_active {
                return reply(json!({ "error": [7, "Software keyboard is not active."], "id": id }));
            }
            config.text_received.push(
                call.get("params")
                    .and_then(|p| p.get(0))
                    .and_then(Value::as_str)
                    .unwrap_or_default()
                    .to_owned(),
            );
            json!([0])
        }
        "getApplicationList" => {
            let apps: Vec<Value> = config
                .apps
                .iter()
                .map(|(title, uri)| json!({ "title": title, "uri": uri, "icon": "" }))
                .collect();
            json!([apps])
        }
        "setActiveApp" => {
            if let Some(code) = config.launch_error {
                return reply(json!({ "error": [code, "launch"], "id": id }));
            }
            config
                .launched
                .push(params.get("uri").and_then(Value::as_str).unwrap_or_default().to_owned());
            json!([])
        }
        "getCurrentExternalInputsStatus" => {
            let inputs: Vec<Value> = config
                .inputs
                .iter()
                .map(|(label, title, uri)| json!({ "label": label, "title": title, "uri": uri, "connection": true, "icon": "meta:hdmi" }))
                .collect();
            json!([inputs])
        }
        "setPlayContent" => {
            config.chosen_input = params.get("uri").and_then(Value::as_str).map(str::to_owned);
            json!([])
        }
        _ => json!([0]),
    };
    reply(json!({ "result": result, "id": id }))
}

fn supported(config: &SonyDisplayConfig) -> Value {
    let mut services: Vec<(String, Vec<Value>)> = Vec::new();
    for (service, method) in &config.methods {
        let api = json!({ "name": method, "versions": [{ "version": "1.0" }] });
        match services.iter_mut().find(|(name, _)| name == service) {
            Some((_, apis)) => apis.push(api),
            None => services.push((service.clone(), vec![api])),
        }
    }
    let services: Vec<Value> = services
        .into_iter()
        .map(|(service, apis)| json!({ "service": service, "protocols": ["xhrpost:jsonizer"], "apis": apis }))
        .collect();
    json!([services])
}

fn description(config: &SonyDisplayConfig) -> String {
    let service = if config.ircc == IrccPublication::NoService {
        String::new()
    } else {
        format!(
            "<service><serviceType>{IRCC_TYPE}</serviceType><serviceId>urn:sim:serviceId:IRCC</serviceId>\
             <SCPDURL>ircc-scpd.xml</SCPDURL><controlURL>/sony/ircc</controlURL><eventSubURL></eventSubURL></service>"
        )
    };
    format!(
        "<?xml version=\"1.0\"?><root xmlns=\"urn:schemas-upnp-org:device-1-0\"><specVersion><major>1</major>\
         <minor>0</minor></specVersion><device><deviceType>urn:schemas-upnp-org:device:Basic:1</deviceType>\
         <friendlyName>{}</friendlyName><UDN>uuid:sim-display</UDN><serviceList>{service}</serviceList>\
         </device></root>",
        config.model
    )
}

fn scpd(config: &SonyDisplayConfig) -> String {
    let action = match &config.ircc {
        IrccPublication::Argument(name) => format!(
            "<action><name>X_SendIRCC</name><argumentList><argument><name>{name}</name><direction>in</direction>\
             <relatedStateVariable>SimCodeType</relatedStateVariable></argument></argumentList></action>"
        ),
        _ => String::new(),
    };
    format!(
        "<?xml version=\"1.0\"?><scpd xmlns=\"urn:schemas-upnp-org:service-1-0\"><specVersion><major>1</major>\
         <minor>0</minor></specVersion><actionList>{action}</actionList><serviceStateTable><stateVariable \
         sendEvents=\"no\"><name>SimCodeType</name><dataType>string</dataType></stateVariable>\
         </serviceStateTable></scpd>"
    )
}
