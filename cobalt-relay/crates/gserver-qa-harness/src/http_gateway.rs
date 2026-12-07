#![forbid(unsafe_code)]

use std::collections::{BTreeMap, HashMap};
use std::io::{self, Read, Write};
use std::net::{Shutdown, SocketAddr, TcpListener, TcpStream};
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::{Arc, Mutex};
use std::thread::{self, JoinHandle};
use std::time::Duration;

use crate::crypto::{md5_hex, parse_tolerant_query_params, verify_platform_url_signature, LOCAL_DEV_SIGN_KEY};

const MAX_HTTP_HEADER_BYTES: usize = 32 * 1024;

#[derive(Debug, Clone)]
pub struct HttpGatewayConfig {
    pub game_tcp_host: String,
    pub game_tcp_port: u16,
    pub sign_key: String,
    pub enforce_signature: bool,
    pub fixed_timestamp: i64,
}

impl Default for HttpGatewayConfig {
    fn default() -> Self {
        Self {
            game_tcp_host: "127.0.0.1".into(),
            game_tcp_port: 18160,
            sign_key: LOCAL_DEV_SIGN_KEY.into(),
            enforce_signature: false,
            fixed_timestamp: 1_795_500_450,
        }
    }
}

#[derive(Default)]
pub struct HttpGatewayMetrics {
    pub total_requests: AtomicU64,
    pub gethash_requests: AtomicU64,
    pub login_requests: AtomicU64,
    pub signature_failures: AtomicU64,
    pub cookie_hits: AtomicU64,
}

pub struct HttpSdkGateway {
    addr: SocketAddr,
    shutdown: Arc<AtomicBool>,
    metrics: Arc<HttpGatewayMetrics>,
    accept_thread: Option<JoinHandle<()>>,
}

impl HttpSdkGateway {
    pub fn start(bind_addr: &str, config: HttpGatewayConfig) -> io::Result<Self> {
        let listener = TcpListener::bind(bind_addr)?;
        listener.set_nonblocking(true)?;
        let addr = listener.local_addr()?;
        let shutdown = Arc::new(AtomicBool::new(false));
        let metrics = Arc::new(HttpGatewayMetrics::default());
        let sessions = Arc::new(Mutex::new(HashMap::new()));

        let (sd, mt) = (Arc::clone(&shutdown), Arc::clone(&metrics));
        let handle = thread::spawn(move || {
            while !sd.load(Ordering::Acquire) {
                match listener.accept() {
                    Ok((stream, _)) => {
                        let (cfg, m, sess) = (config.clone(), Arc::clone(&mt), Arc::clone(&sessions));
                        thread::spawn(move || { let _ = handle_http_client(stream, &cfg, &m, &sess); });
                    }
                    Err(ref e) if e.kind() == io::ErrorKind::WouldBlock => thread::sleep(Duration::from_millis(2)),
                    Err(_) if sd.load(Ordering::Acquire) => break,
                    Err(_) => thread::sleep(Duration::from_millis(5)),
                }
            }
        });

        Ok(Self { addr, shutdown, metrics, accept_thread: Some(handle) })
    }

    pub fn local_addr(&self) -> SocketAddr { self.addr }
    pub fn metrics(&self) -> &Arc<HttpGatewayMetrics> { &self.metrics }
    pub fn stop(&mut self) {
        self.shutdown.store(true, Ordering::Release);
        let _ = TcpStream::connect(self.addr);
        if let Some(h) = self.accept_thread.take() {
            let _ = h.join();
        }
    }
}

impl Drop for HttpSdkGateway {
    fn drop(&mut self) { self.stop(); }
}

pub fn route_sdk_http_request(
    target: &str,
    cookie_header: Option<&str>,
    cfg: &HttpGatewayConfig,
    metrics: &HttpGatewayMetrics,
    cookie_sessions: &Mutex<HashMap<String, String>>,
) -> (u16, Option<String>, String) {
    metrics.total_requests.fetch_add(1, Ordering::Relaxed);
    if cfg.enforce_signature && target.contains('?') {
        if let Err(err) = verify_platform_url_signature(target, &cfg.sign_key) {
            metrics.signature_failures.fetch_add(1, Ordering::Relaxed);
            return (403, None, format!("{{\"errornu\":\"1\",\"errordesc\":\"{}\"}}", json_escape(&err.to_string())));
        }
    }

    let norm_path = target.split('?').next().unwrap_or(target).trim_end_matches('/');
    let params = parse_tolerant_query_params(target);
    let incoming_phpsessid = cookie_header.and_then(|hdr| {
        hdr.split(';').find_map(|p| p.trim().strip_prefix("PHPSESSID=").filter(|v| !v.is_empty()).map(str::to_string))
    });
    if incoming_phpsessid.is_some() {
        metrics.cookie_hits.fetch_add(1, Ordering::Relaxed);
    }

    let get_param = |k: &str, def: &str| params.get(k).filter(|s| !s.is_empty()).cloned().unwrap_or_else(|| def.to_string());

    match norm_path {
        "/phone/applereview" | "/applereview" => (
            200,
            None,
            "{\"ret\":404,\"msg\":\"no data\",\"applereview\":0,\"ip\":\"127.0.0.1\",\"errornu\":\"0\",\"errordesc\":\"OK\"}".into(),
        ),
        "/phone/serverlist" | "/serverlist" => (
            200,
            None,
            format!(
                "{{\"errornu\":\"0\",\"errordesc\":\"OK\",\"root\":{{\"item\":[{{\"groupid\":\"2900161\",\"server_id\":\"game2900161\",\"name\":\"S1.LocalRustQA\",\"host\":\"{}\",\"port\":{},\"status\":1,\"hot\":1,\"new\":1,\"openDateTime\":\"2018-11-06-09-00-00\"}}]}}}}",
                json_escape(&cfg.game_tcp_host),
                cfg.game_tcp_port
            ),
        ),
        "/phone/supernotice" | "/supernotice" | "/phone/notice" | "/notice" => (
            200,
            None,
            "{\"errornu\":\"0\",\"errordesc\":\"OK\",\"data\":\"GServer Local Rust Server Ready\"}".into(),
        ),
        "/phone/getversion" | "/getversion" | "/phone/getforcefix" | "/getforcefix" => (
            200,
            None,
            "{\"errornu\":\"0\",\"errordesc\":\"OK\",\"needUpdate\":0}".into(),
        ),
        "/phone/login" | "/login" => {
            metrics.login_requests.fetch_add(1, Ordering::Relaxed);
            let userid = get_param("userid", "win32_local_0001");
            let pid = md5_hex(format!("gserver_pid_{userid}").as_bytes())[..16].to_string();
            let sess_id = md5_hex(format!("phpsess_{userid}_{}", cfg.fixed_timestamp).as_bytes());
            if let Ok(mut map) = cookie_sessions.lock() {
                map.insert(sess_id.clone(), pid.clone());
            }
            let esc = json_escape(&pid);
            (
                200,
                Some(format!("PHPSESSID={sess_id}; Path=/; HttpOnly")),
                format!("{{\"errornu\":\"0\",\"uid\":\"{esc}\",\"pid\":\"{esc}\",\"errordesc\":\"OK(1-0)\",\"newuser\":0,\"lastLoginTime\":{},\"regPlosgn\":2,\"env\":\"local\"}}", cfg.fixed_timestamp),
            )
        }
        "/phone/loginrole" | "/loginrole" => {
            let pid = resolve_pid(&params, incoming_phpsessid.as_deref(), cookie_sessions);
            (
                200,
                None,
                format!(
                    "{{\"root\":{{\"role\":[{{\"uid\":52592,\"pid\":\"{}\",\"uname\":\"LocalGeneral\",\"level\":120,\"quality\":6,\"groupid\":\"2900161\",\"groupname\":\"S1.LocalRustQA\",\"maintainflag\":0,\"vip\":10}}],\"recallOk\":0}},\"errornu\":\"0\",\"errordesc\":\"OK(1-0)\"}}",
                    json_escape(&pid)
                ),
            )
        }
        "/phone/gethash" | "/gethash" => {
            metrics.gethash_requests.fetch_add(1, Ordering::Relaxed);
            let pid = resolve_pid(&params, incoming_phpsessid.as_deref(), cookie_sessions);
            let uuid = get_param("uuid", "00000000000000000000000000000000");
            let group_id = get_param("group_id", "2900161");
            let hash = md5_hex(format!("{pid}:{group_id}:{}", cfg.fixed_timestamp).as_bytes());
            (
                200,
                None,
                format!(
                    "{{\"AMF\":3,\"b_fightLog\":1,\"canCreateUser\":1,\"canPay\":0,\"errordesc\":\"OK\",\"errornu\":\"0\",\"feignRoleId\":\"487932b\",\"host\":\"{}\",\"mergeServerTime\":1667530800,\"offset\":\"-420\",\"openDateTime\":\"2018-11-06-09-00-00\",\"pid\":\"{}\",\"plname\":\"android\",\"plosgn\":2,\"port\":{},\"ptype\":0,\"qid\":\"1243831974477471744\",\"serverID\":\"game{}\",\"timestamp\":{},\"uuid\":\"{}\",\"hash\":\"{hash}\"}}",
                    json_escape(&cfg.game_tcp_host),
                    json_escape(&pid),
                    cfg.game_tcp_port,
                    json_escape(&group_id),
                    cfg.fixed_timestamp,
                    json_escape(&uuid),
                ),
            )
        }
        _ => (200, None, "{\"errornu\":\"0\",\"errordesc\":\"OK\",\"data\":{}}".into()),
    }
}

fn resolve_pid(params: &BTreeMap<String, String>, phpsessid: Option<&str>, cookie_sessions: &Mutex<HashMap<String, String>>) -> String {
    if let Some(p) = params.get("pid").filter(|s| !s.is_empty()) {
        return p.clone();
    }
    if let Some(sid) = phpsessid {
        if let Ok(map) = cookie_sessions.lock() {
            if let Some(saved) = map.get(sid) {
                return saved.clone();
            }
        }
    }
    "636df6782106606d".into()
}

fn handle_http_client(
    mut stream: TcpStream,
    cfg: &HttpGatewayConfig,
    metrics: &HttpGatewayMetrics,
    cookie_sessions: &Mutex<HashMap<String, String>>,
) -> io::Result<()> {
    stream.set_nonblocking(false)?;
    let _ = stream.set_nodelay(true);
    stream.set_read_timeout(Some(Duration::from_secs(3)))?;
    stream.set_write_timeout(Some(Duration::from_secs(3)))?;

    let (mut req_buf, mut chunk) = (Vec::with_capacity(1024), [0u8; 2048]);
    loop {
        match stream.read(&mut chunk) {
            Ok(0) => return Ok(()),
            Ok(n) => {
                req_buf.extend_from_slice(&chunk[..n]);
                if req_buf.windows(4).any(|w| w == b"\r\n\r\n") || req_buf.len() >= MAX_HTTP_HEADER_BYTES {
                    break;
                }
            }
            Err(ref e) if e.kind() == io::ErrorKind::Interrupted => continue,
            Err(e) => return Err(e),
        }
    }

    let req_str = String::from_utf8_lossy(&req_buf);
    let mut lines = req_str.lines();
    let Some(req_line) = lines.next() else { return Ok(()); };
    let target = req_line.split_whitespace().nth(1).unwrap_or("/");
    let cookie_hdr = lines
        .take_while(|l| !l.is_empty())
        .filter_map(|l| l.split_once(':'))
        .find(|(k, _)| k.trim().eq_ignore_ascii_case("cookie"))
        .map(|(_, v)| v.trim().to_string());

    let (status, set_cookie, body) = route_sdk_http_request(target, cookie_hdr.as_deref(), cfg, metrics, cookie_sessions);
    let status_text = if status == 200 { "OK" } else { "Forbidden" };
    let cookie_line = set_cookie.map_or_else(String::new, |sc| format!("Set-Cookie: {sc}\r\n"));
    let resp = format!(
        "HTTP/1.1 {status} {status_text}\r\nContent-Type: application/json; charset=utf-8\r\nContent-Length: {}\r\nConnection: close\r\n{cookie_line}\r\n{body}",
        body.len()
    );
    stream.write_all(resp.as_bytes())?;
    stream.flush()?;
    let _ = stream.shutdown(Shutdown::Write);
    Ok(())
}

fn json_escape(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            other => out.push(other),
        }
    }
    out
}
