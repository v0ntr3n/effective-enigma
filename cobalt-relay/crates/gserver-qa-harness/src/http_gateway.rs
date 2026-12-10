#![forbid(unsafe_code)]

use std::collections::{BTreeMap, HashMap};
use std::io::{self, Read, Write};
use std::net::{Shutdown, SocketAddr, TcpListener, TcpStream};
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::{Arc, Mutex};
use std::thread::{self, JoinHandle};
use std::time::Duration;

use gserver_http::http::status_reason;
use gserver_http::url::{parse_cookie_header, split_request_target};
use gserver_http::{COOKIE_GAME_SESSION, COOKIE_PHPSESSID};

use crate::crypto::{
    md5_hex, parse_tolerant_query_params, verify_platform_url_signature, LOCAL_DEV_SIGN_KEY,
};

const MAX_HTTP_HEADER_BYTES: usize = 32 * 1024;

#[derive(Debug, Clone)]
pub struct HttpGatewayConfig {
    pub game_tcp_host: String,
    pub game_tcp_port: u16,
    pub sign_key: String,
    pub enforce_signature: bool,
    pub strict_session: bool,
    pub fixed_timestamp: i64,
}

impl Default for HttpGatewayConfig {
    fn default() -> Self {
        Self {
            game_tcp_host: "127.0.0.1".into(),
            game_tcp_port: 18160,
            sign_key: LOCAL_DEV_SIGN_KEY.into(),
            enforce_signature: false,
            strict_session: false,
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
    pub session_timeouts: AtomicU64,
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
                        let (cfg, m, sess) =
                            (config.clone(), Arc::clone(&mt), Arc::clone(&sessions));
                        thread::spawn(move || {
                            let _ = handle_http_client(stream, &cfg, &m, &sess);
                        });
                    }
                    Err(ref e) if e.kind() == io::ErrorKind::WouldBlock => {
                        thread::sleep(Duration::from_millis(2));
                    }
                    Err(_) if sd.load(Ordering::Acquire) => break,
                    Err(_) => thread::sleep(Duration::from_millis(5)),
                }
            }
        });

        Ok(Self {
            addr,
            shutdown,
            metrics,
            accept_thread: Some(handle),
        })
    }

    pub fn local_addr(&self) -> SocketAddr {
        self.addr
    }

    pub fn metrics(&self) -> &Arc<HttpGatewayMetrics> {
        &self.metrics
    }

    pub fn stop(&mut self) {
        self.shutdown.store(true, Ordering::Release);
        let _ = TcpStream::connect(self.addr);
        if let Some(h) = self.accept_thread.take() {
            let _ = h.join();
        }
    }
}

impl Drop for HttpSdkGateway {
    fn drop(&mut self) {
        self.stop();
    }
}

pub fn route_sdk_http_request(
    target: &str,
    cookie_header: Option<&str>,
    cfg: &HttpGatewayConfig,
    metrics: &HttpGatewayMetrics,
    cookie_sessions: &Mutex<HashMap<String, String>>,
) -> (u16, Option<String>, String) {
    metrics.total_requests.fetch_add(1, Ordering::Relaxed);
    let target_no_frag = target.split('#').next().unwrap_or(target);
    let (norm_path, _raw_query) = split_request_target(target_no_frag);

    if cfg.enforce_signature {
        let sig_input = if target_no_frag.contains('?') {
            target_no_frag
        } else {
            ""
        };
        if let Err(err) = verify_platform_url_signature(sig_input, &cfg.sign_key) {
            metrics.signature_failures.fetch_add(1, Ordering::Relaxed);
            return (
                200,
                None,
                format!(
                    "{{\"errornu\":\"1\",\"err_code\":403,\"errordesc\":\"{}\"}}",
                    json_escape(&err.to_string())
                ),
            );
        }
    }

    let params = parse_tolerant_query_params(target_no_frag);
    let incoming_sessid = cookie_header.and_then(|hdr| {
        let parsed = parse_cookie_header(hdr);
        parsed
            .get(COOKIE_PHPSESSID)
            .or_else(|| parsed.get(COOKIE_GAME_SESSION))
            .filter(|v| !v.is_empty())
            .cloned()
    });
    if incoming_sessid.is_some() {
        metrics.cookie_hits.fetch_add(1, Ordering::Relaxed);
    }

    let get_param = |k: &str, def: &str| {
        params
            .get(k)
            .filter(|s| !s.is_empty())
            .cloned()
            .unwrap_or_else(|| def.to_string())
    };

    match norm_path.as_str() {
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
            "{\"errornu\":\"0\",\"errordesc\":\"OK\",\"data\":\"GServer Local Rust Server Ready\"}"
                .into(),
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
                format!(
                    "{{\"errornu\":\"0\",\"uid\":\"{esc}\",\"pid\":\"{esc}\",\"errordesc\":\"OK(1-0)\",\"newuser\":0,\"lastLoginTime\":{},\"regPlosgn\":2,\"env\":\"local\"}}",
                    cfg.fixed_timestamp
                ),
            )
        }
        "/phone/loginrole" | "/loginrole" => {
            let pid = resolve_pid(&params, incoming_sessid.as_deref(), cookie_sessions);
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
            let pid = if cfg.strict_session {
                let bound_pid = incoming_sessid.as_deref().and_then(|sid| {
                    cookie_sessions
                        .lock()
                        .unwrap_or_else(|e| e.into_inner())
                        .get(sid)
                        .cloned()
                });
                let query_pid = params
                    .get("pid")
                    .map(|s| s.trim())
                    .filter(|s| !s.is_empty());
                match (bound_pid, query_pid) {
                    (Some(saved), None) => saved,
                    (Some(saved), Some(qp)) if saved == qp => saved,
                    _ => {
                        metrics.session_timeouts.fetch_add(1, Ordering::Relaxed);
                        return (
                            200,
                            None,
                            "{\"errornu\":\"102\",\"err_code\":102,\"errordesc\":\"session time out\",\"err_desc\":\"session time out\"}".into(),
                        );
                    }
                }
            } else {
                resolve_pid(&params, incoming_sessid.as_deref(), cookie_sessions)
            };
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
        _ => (
            200,
            None,
            "{\"errornu\":\"0\",\"errordesc\":\"OK\",\"data\":{}}".into(),
        ),
    }
}

fn resolve_pid(
    params: &BTreeMap<String, String>,
    sessid: Option<&str>,
    cookie_sessions: &Mutex<HashMap<String, String>>,
) -> String {
    if let Some(p) = params.get("pid").filter(|s| !s.is_empty()) {
        return p.clone();
    }
    if let Some(sid) = sessid {
        if let Ok(map) = cookie_sessions.lock() {
            if let Some(saved) = map.get(sid) {
                return saved.clone();
            }
        }
    }
    "636df6782106606d".into()
}

fn read_http_request_head<R: Read>(reader: &mut R) -> io::Result<Option<Vec<u8>>> {
    let (mut req_buf, mut chunk) = (Vec::with_capacity(1024), [0u8; 2048]);
    loop {
        match reader.read(&mut chunk) {
            Ok(0) => {
                return Ok((!req_buf.is_empty()).then_some(req_buf));
            }
            Ok(n) => {
                let scan_from = req_buf.len().saturating_sub(3);
                let take = n.min(MAX_HTTP_HEADER_BYTES.saturating_sub(req_buf.len()));
                req_buf.extend_from_slice(&chunk[..take]);
                if req_buf[scan_from..].windows(4).any(|w| w == b"\r\n\r\n")
                    || req_buf.len() >= MAX_HTTP_HEADER_BYTES
                {
                    return Ok(Some(req_buf));
                }
            }
            Err(ref e) if e.kind() == io::ErrorKind::Interrupted => continue,
            Err(e) => return Err(e),
        }
    }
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

    let Some(req_buf) = read_http_request_head(&mut stream)? else {
        return Ok(());
    };

    let req_str = String::from_utf8_lossy(&req_buf);
    let mut lines = req_str.lines();
    let Some(req_line) = lines.next() else {
        return Ok(());
    };
    let target = req_line.split_whitespace().nth(1).unwrap_or("/");
    let cookie_hdr = lines
        .take_while(|l| !l.is_empty())
        .filter_map(|l| l.split_once(':'))
        .find(|(k, _)| k.trim().eq_ignore_ascii_case("cookie"))
        .map(|(_, v)| v.trim().to_string());

    let (status, set_cookie, body) = route_sdk_http_request(
        target,
        cookie_hdr.as_deref(),
        cfg,
        metrics,
        cookie_sessions,
    );
    let status_text = status_reason(status);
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

#[cfg(test)]
mod tests {
    use super::*;
    use crate::crypto::sign_platform_url;
    use gserver_http::{parse_json, JsonValue};

    struct OneByteReader<'a> {
        data: &'a [u8],
        pos: usize,
    }

    impl Read for OneByteReader<'_> {
        fn read(&mut self, buf: &mut [u8]) -> io::Result<usize> {
            if self.pos >= self.data.len() || buf.is_empty() {
                return Ok(0);
            }
            buf[0] = self.data[self.pos];
            self.pos += 1;
            Ok(1)
        }
    }

    #[test]
    fn incremental_header_reader_handles_1byte_fragmented_crlf_and_cap() {
        let raw = b"GET /phone/getversion/ HTTP/1.1\r\nHost: 127.0.0.1\r\nCookie: PHPSESSID=abc\r\n\r\nTRAILING_IGNORED";
        let mut r = OneByteReader { data: raw, pos: 0 };
        let head = read_http_request_head(&mut r)
            .expect("io ok")
            .expect("non-empty head");
        assert!(head.ends_with(b"\r\n\r\n"));
        assert!(!head.ends_with(b"TRAILING_IGNORED"));

        let oversized = vec![b'A'; MAX_HTTP_HEADER_BYTES + 4096];
        let mut slice = oversized.as_slice();
        let capped = read_http_request_head(&mut slice)
            .expect("io ok")
            .expect("capped head");
        assert_eq!(capped.len(), MAX_HTTP_HEADER_BYTES);
    }

    #[test]
    fn mapi_signature_and_strict_session_contracts_emit_http_200_dual_error_fields() {
        let cfg = HttpGatewayConfig {
            enforce_signature: true,
            strict_session: true,
            ..HttpGatewayConfig::default()
        };
        let metrics = HttpGatewayMetrics::default();
        let sessions = Mutex::new(HashMap::new());

        // 1. Unsigned or tampered request returns HTTP 200 with errornu="1" and err_code=403
        for bad_target in [
            "/phone/getversion/",
            "/phone/getversion?time=1795500450&sign=00000000000000000000000000000000",
        ] {
            let (status, _, body) =
                route_sdk_http_request(bad_target, None, &cfg, &metrics, &sessions);
            assert_eq!(status, 200);
            let j = parse_json(&body).expect("valid error JSON");
            assert_eq!(j.get("errornu").and_then(JsonValue::as_str), Some("1"));
            assert_eq!(j.get("err_code").and_then(JsonValue::as_i64), Some(403));
        }
        assert_eq!(metrics.signature_failures.load(Ordering::Relaxed), 2);

        // 2. Trailing/multiple slash normalization + login issues PHPSESSID
        let login_url = sign_platform_url(
            "//phone//login///?userid=1243831974477471744&sessionid=SID_1&pl=android&gn=vnsg2",
            1_795_500_447,
            &cfg.sign_key,
        );
        let (st_login, set_cookie, login_body) =
            route_sdk_http_request(&login_url, None, &cfg, &metrics, &sessions);
        assert_eq!(st_login, 200);
        let login_json = parse_json(&login_body).expect("valid login JSON");
        let issued_pid = login_json
            .get("pid")
            .and_then(JsonValue::as_str)
            .expect("pid")
            .to_string();
        let cookie_pair = set_cookie
            .expect("Set-Cookie")
            .split(';')
            .next()
            .expect("cookie pair")
            .to_string();

        // 3. Strict-session /phone/gethash without cookie -> HTTP 200 dual errornu="102" + err_code=102
        let gethash_signed = sign_platform_url(
            &format!("/phone/gethash///?pid={issued_pid}&uuid=u1&group_id=2900161"),
            1_795_500_451,
            &cfg.sign_key,
        );
        let (st_no_cookie, _, body_no_cookie) =
            route_sdk_http_request(&gethash_signed, None, &cfg, &metrics, &sessions);
        assert_eq!(st_no_cookie, 200);
        let j102 = parse_json(&body_no_cookie).expect("valid 102 JSON");
        assert_eq!(j102.get("errornu").and_then(JsonValue::as_str), Some("102"));
        assert_eq!(j102.get("err_code").and_then(JsonValue::as_i64), Some(102));

        // 4. Strict-session /phone/gethash with wrong pid for cookie -> HTTP 200 dual 102
        let gethash_wrong_pid = sign_platform_url(
            "/phone/gethash/?pid=deadbeef00001111&uuid=u1&group_id=2900161",
            1_795_500_451,
            &cfg.sign_key,
        );
        let (st_mismatch, _, body_mismatch) = route_sdk_http_request(
            &gethash_wrong_pid,
            Some(&cookie_pair),
            &cfg,
            &metrics,
            &sessions,
        );
        assert_eq!(st_mismatch, 200);
        let j_mis = parse_json(&body_mismatch).expect("valid 102 JSON");
        assert_eq!(
            j_mis.get("errornu").and_then(JsonValue::as_str),
            Some("102")
        );
        assert_eq!(j_mis.get("err_code").and_then(JsonValue::as_i64), Some(102));

        // 5. Strict-session /phone/gethash with valid cookie (or GSESS_ID) succeeds
        let gsess_cookie = cookie_pair.replacen("PHPSESSID=", "GSESS_ID=", 1);
        let (st_ok, _, body_ok) = route_sdk_http_request(
            &gethash_signed,
            Some(&gsess_cookie),
            &cfg,
            &metrics,
            &sessions,
        );
        assert_eq!(st_ok, 200);
        let j_ok = parse_json(&body_ok).expect("valid ok JSON");
        assert_eq!(j_ok.get("errornu").and_then(JsonValue::as_str), Some("0"));
        assert_eq!(
            j_ok.get("pid").and_then(JsonValue::as_str),
            Some(issued_pid.as_str())
        );
    }
}
