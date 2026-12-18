#![allow(dead_code)]

use std::fs;
use std::io::{Read, Write};
use std::net::{SocketAddr, TcpStream};
use std::path::PathBuf;
use std::sync::atomic::{AtomicU64, Ordering};
use std::time::{Duration, Instant};

use gserver::{DaemonConfig, RunningServer};
use gserver_http::{
    compute_account_auth_sig, compute_guest_auth_sig, md5_hex, parse_json, sign_mapi_url,
    JsonValue, DEFAULT_AUTH_SECRET, DEFAULT_GTSDK_GAME_ID, VNSG2_MAPI_APP_KEY,
};
use gserver_protocol::{decode_s2c_frame_batch, RpcRequest, S2cEnvelope, ServerRxDecoder, Value};
use gserver_rpc_catalog::{validate_response_for_method, BOOTSTRAP_SEQUENCE};

static TEMP_SEQ: AtomicU64 = AtomicU64::new(1);

pub struct TempDirGuard {
    pub path: PathBuf,
}

impl TempDirGuard {
    pub fn new(label: &str) -> Self {
        let id = TEMP_SEQ.fetch_add(1, Ordering::Relaxed);
        let path = std::env::temp_dir().join(format!(
            "cobalt_relay_e2e_{label}_{}_{id}",
            std::process::id()
        ));
        let _ = fs::remove_dir_all(&path);
        fs::create_dir_all(&path).expect("create temp test dir");
        Self { path }
    }
}

impl Drop for TempDirGuard {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.path);
    }
}

pub fn boot_strict(label: &str) -> (TempDirGuard, DaemonConfig, RunningServer) {
    let dir = TempDirGuard::new(label);
    let cfg = DaemonConfig::strict_all(dir.path.clone());
    let server = RunningServer::start(cfg.clone()).expect("start strict RunningServer");
    (dir, cfg, server)
}

pub fn raw_http_get(
    addr: SocketAddr,
    target: &str,
    cookies: &[String],
) -> (u16, Vec<String>, JsonValue) {
    let mut stream = TcpStream::connect(addr).expect("connect HTTP MAPI");
    stream
        .set_read_timeout(Some(Duration::from_secs(5)))
        .unwrap();
    let mut req = format!("GET {target} HTTP/1.1\r\nHost: {addr}\r\nConnection: close\r\n");
    if !cookies.is_empty() {
        req.push_str(&format!("Cookie: {}\r\n", cookies.join("; ")));
    }
    req.push_str("\r\n");
    stream.write_all(req.as_bytes()).expect("write HTTP GET");

    let mut resp_bytes = Vec::new();
    stream.read_to_end(&mut resp_bytes).expect("read HTTP resp");
    let resp_str = String::from_utf8_lossy(&resp_bytes);
    let (head, body) = resp_str
        .split_once("\r\n\r\n")
        .expect("valid HTTP CRLFCRLF");
    let mut lines = head.lines();
    let status: u16 = lines
        .next()
        .unwrap()
        .split_whitespace()
        .nth(1)
        .unwrap()
        .parse()
        .unwrap();
    let mut set_cookies = Vec::new();
    for line in lines {
        if let Some((k, v)) = line.split_once(':') {
            if k.trim().eq_ignore_ascii_case("Set-Cookie") {
                if let Some(pair) = v.trim().split(';').next() {
                    set_cookies.push(pair.trim().to_string());
                }
            }
        }
    }
    let json =
        parse_json(body.trim()).unwrap_or_else(|e| panic!("bad JSON from {target}: {e}: {body}"));
    (status, set_cookies, json)
}

pub fn signed_mapi_target(addr: SocketAddr, path_and_query: &str, ts: i64) -> String {
    let full = sign_mapi_url(
        &format!("http://{addr}{path_and_query}"),
        ts,
        VNSG2_MAPI_APP_KEY,
    );
    full.strip_prefix(&format!("http://{addr}"))
        .unwrap()
        .to_string()
}

pub struct SimulatedGameClient {
    pub stream: TcpStream,
    pub rx: ServerRxDecoder,
    pub seq: u64,
    pub token: String,
    pub queued_pushes: Vec<S2cEnvelope>,
    pub read_timeout: Duration,
}

pub type StrictWireClient = SimulatedGameClient;

impl SimulatedGameClient {
    pub fn connect(addr: SocketAddr) -> Self {
        let read_timeout = Duration::from_secs(3);
        let stream = TcpStream::connect(addr).expect("connect TCP game server");
        stream.set_nodelay(true).unwrap();
        stream.set_read_timeout(Some(read_timeout)).unwrap();
        Self {
            stream,
            rx: ServerRxDecoder::new(),
            seq: 1,
            token: "0".into(),
            queued_pushes: Vec::new(),
            read_timeout,
        }
    }

    pub fn call_rpc(&mut self, method: &str, args: Vec<Value>, compress_c2s: bool) -> S2cEnvelope {
        self.seq += 1;
        let cb_name = if method == "user.stat" || method == "user.guideEvent" {
            method.to_string()
        } else {
            format!("{method}_{}", self.seq)
        };
        let wire = RpcRequest::new(method, args, &self.token, cb_name.clone())
            .to_lcpacket_frame(compress_c2s)
            .expect("encode 24B LCPacket");
        self.stream.write_all(&wire).expect("send C2S frame");
        self.stream.flush().unwrap();

        let mut buf = [0u8; 8192];
        loop {
            while let Some(frame) = self.rx.next_frame().expect("decode S2C 8B frame") {
                let batch = decode_s2c_frame_batch(&frame).expect("decode S2C envelope batch");
                let mut matched: Option<S2cEnvelope> = None;
                for env in batch.items {
                    if let Some(ref tok) = env.token {
                        if !tok.is_empty() && tok != "0" {
                            self.token = tok.clone();
                        }
                    }
                    if matched.is_none() && env.callback_name.as_deref() == Some(cb_name.as_str()) {
                        matched = Some(env);
                    } else {
                        self.queued_pushes.push(env);
                    }
                }
                if let Some(found) = matched {
                    assert_envelope_lua_compatible(method, &found);
                    return found;
                }
            }
            let n = self
                .stream
                .read(&mut buf)
                .expect("read S2C response bytes before timeout");
            assert!(n > 0, "unexpected EOF waiting for {cb_name}");
            self.rx.feed(&buf[..n]);
        }
    }

    pub fn call_ping(&mut self, method: &str) -> S2cEnvelope {
        let wire = RpcRequest::new(method, Vec::new(), &self.token, method)
            .to_lcpacket_frame(false)
            .unwrap();
        self.stream.write_all(&wire).unwrap();
        self.stream.flush().unwrap();
        let mut buf = [0u8; 4096];
        loop {
            while let Some(frame) = self.rx.next_frame().unwrap() {
                for env in decode_s2c_frame_batch(&frame).unwrap().items {
                    if env.err == "ping" {
                        return env;
                    }
                    self.queued_pushes.push(env);
                }
            }
            let n = self.stream.read(&mut buf).unwrap();
            assert!(n > 0);
            self.rx.feed(&buf[..n]);
        }
    }

    pub fn drain_pushes(&mut self) -> Vec<S2cEnvelope> {
        while let Some(frame) = self
            .rx
            .next_frame()
            .expect("decode buffered S2C push frame")
        {
            self.queued_pushes
                .extend(decode_s2c_frame_batch(&frame).unwrap().items);
        }
        let _ = self
            .stream
            .set_read_timeout(Some(Duration::from_millis(80)));
        let mut buf = [0u8; 8192];
        while let Ok(n) = self.stream.read(&mut buf) {
            if n == 0 {
                break;
            }
            self.rx.feed(&buf[..n]);
            while let Some(frame) = self.rx.next_frame().expect("decode S2C push frame") {
                self.queued_pushes
                    .extend(decode_s2c_frame_batch(&frame).unwrap().items);
            }
        }
        let _ = self.stream.set_read_timeout(Some(self.read_timeout));
        std::mem::take(&mut self.queued_pushes)
    }

    pub fn wait_for_push(&mut self, expected_cb: &str) -> Vec<S2cEnvelope> {
        if self
            .queued_pushes
            .iter()
            .any(|p| p.callback_name.as_deref() == Some(expected_cb))
        {
            return std::mem::take(&mut self.queued_pushes);
        }
        let _ = self
            .stream
            .set_read_timeout(Some(Duration::from_millis(50)));
        let deadline = Instant::now() + Duration::from_secs(5);
        let mut buf = [0u8; 8192];
        while Instant::now() < deadline {
            match self.stream.read(&mut buf) {
                Ok(0) => break,
                Ok(n) => {
                    self.rx.feed(&buf[..n]);
                    while let Some(frame) = self.rx.next_frame().unwrap() {
                        self.queued_pushes
                            .extend(decode_s2c_frame_batch(&frame).unwrap().items);
                    }
                    if self
                        .queued_pushes
                        .iter()
                        .any(|p| p.callback_name.as_deref() == Some(expected_cb))
                    {
                        break;
                    }
                }
                Err(_) => std::thread::sleep(Duration::from_millis(10)),
            }
        }
        let _ = self.stream.set_read_timeout(Some(self.read_timeout));
        std::mem::take(&mut self.queued_pushes)
    }

    pub fn call_rpc_with_raw_ordered(
        &mut self,
        method: &str,
        args: Vec<Value>,
        raw_args: Option<Value>,
        expect_trailing_user_push: Option<&str>,
    ) -> (Vec<S2cEnvelope>, usize, S2cEnvelope) {
        let _ = self.drain_pushes();
        self.seq += 1;
        let cb_name = format!("{method}_{}", self.seq);
        let mut req = RpcRequest::new(method, args, &self.token, cb_name.clone());
        req.raw_args = raw_args;
        self.stream
            .write_all(&req.to_lcpacket_frame(false).unwrap())
            .unwrap();
        self.stream.flush().unwrap();

        let (mut ordered, mut main_idx) = (Vec::new(), None);
        let mut saw_trailing = expect_trailing_user_push.is_none();
        let mut buf = [0u8; 8192];
        let deadline = Instant::now() + Duration::from_secs(3);
        while main_idx.is_none() || !saw_trailing {
            while let Some(frame) = self.rx.next_frame().unwrap() {
                for env in decode_s2c_frame_batch(&frame).unwrap().items {
                    if let Some(ref tok) = env.token {
                        if !tok.is_empty() && tok != "0" {
                            self.token = tok.clone();
                        }
                    }
                    if main_idx.is_none() && env.callback_name.as_deref() == Some(cb_name.as_str())
                    {
                        main_idx = Some(ordered.len());
                    } else if main_idx.is_some()
                        && env.callback_name.as_deref() == expect_trailing_user_push
                    {
                        saw_trailing = true;
                    }
                    ordered.push(env);
                }
            }
            if main_idx.is_some() && saw_trailing {
                break;
            }
            assert!(Instant::now() < deadline, "timed out waiting on {cb_name}");
            let _ = self
                .stream
                .set_read_timeout(Some(Duration::from_millis(250)));
            match self.stream.read(&mut buf) {
                Ok(n) if n > 0 => self.rx.feed(&buf[..n]),
                _ if main_idx.is_some() => break,
                _ => {}
            }
        }
        let _ = self.stream.set_read_timeout(Some(self.read_timeout));
        let idx = main_idx.expect("main RPC response present");
        let main_env = ordered[idx].clone();
        assert_envelope_lua_compatible(&cb_name, &main_env);
        (ordered, idx, main_env)
    }

    pub fn ok(&mut self, method: &str, args: Vec<Value>) -> Value {
        self.ok_env(method, args).ret
    }
    pub fn ok_z(&mut self, method: &str, args: Vec<Value>) -> Value {
        let env = self.call_rpc(method, args, true);
        assert_eq!(env.err, "ok", "{method} failed: {env:?}");
        env.ret
    }
    pub fn ok_env(&mut self, method: &str, args: Vec<Value>) -> S2cEnvelope {
        let env = self.call_rpc(method, args, false);
        assert_eq!(env.err, "ok", "{method} failed: {env:?}");
        env
    }
    pub fn ok_str(&mut self, method: &str, args: Vec<Value>, expected: &str) {
        let ret = self.ok(method, args);
        assert_eq!(
            ret.as_str(),
            Some(expected),
            "{method} expected ret={expected:?}, got {ret:?}"
        );
    }
    pub fn ok_all(&mut self, calls: &[(&str, Vec<Value>)]) {
        for (m, a) in calls {
            let _ = self.ok(m, a.clone());
        }
    }
    pub fn ok_methods(&mut self, methods: &[&str]) {
        for &m in methods {
            let _ = self.ok(m, Vec::new());
        }
    }
    pub fn err(&mut self, method: &str, args: Vec<Value>, expected_err: &str) -> S2cEnvelope {
        let env = self.call_rpc(method, args, false);
        assert_eq!(
            env.err, expected_err,
            "{method} expected err={expected_err:?}, got {env:?}"
        );
        env
    }
    pub fn err_all(&mut self, calls: &[(&str, Vec<Value>, &str)]) {
        for (m, a, e) in calls {
            let _ = self.err(m, a.clone(), e);
        }
    }
    pub fn fail(&mut self, method: &str, args: Vec<Value>) -> S2cEnvelope {
        let env = self.call_rpc(method, args, false);
        assert_ne!(env.err, "ok", "{method} unexpectedly succeeded: {env:?}");
        env
    }
    pub fn claim_once(&mut self, method: &str, args: Vec<Value>) -> Value {
        let ret = self.ok(method, args.clone());
        let _ = self.fail(method, args);
        ret
    }
    pub fn claim_once_all(&mut self, calls: &[(&str, Vec<Value>)]) {
        for (m, a) in calls {
            let _ = self.claim_once(m, a.clone());
        }
    }
    pub fn gm(&mut self, cmd: &str) {
        self.ok(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String(cmd.to_string())],
        );
    }
    pub fn gms(&mut self, cmds: &[&str]) {
        for &cmd in cmds {
            self.gm(cmd);
        }
    }
    pub fn run_bootstrap_from_step7(&mut self) {
        for spec in BOOTSTRAP_SEQUENCE.iter().filter(|s| s.step_order >= 7) {
            let args: Vec<Value> = match spec.method {
                "bag.bagInfo" => vec![Value::empty_array()],
                "copy.getList" | "barrage.enterRoom" | "barrage.getBarrageRecord" => {
                    vec![Value::Int(1)]
                }
                "copy.getCopy" => vec![Value::Int(1001)],
                "reward.getRewardList" => vec![Value::Int(0), Value::Int(0)],
                "user.guideEvent" => vec![Value::Int(240)],
                _ => vec![],
            };
            let resp = self.call_rpc(spec.method, args.clone(), spec.step_order % 2 == 0);
            assert_catalog_valid(spec.method, &args, &resp);
        }
    }
}

#[derive(Clone, Debug)]
pub struct TestTicket {
    pub pid: String,
    pub qid: String,
    pub uuid: String,
    pub server_id: String,
    pub hash: String,
    pub host: String,
    pub port: u16,
}

pub type StrictTicket = TestTicket;

impl TestTicket {
    pub fn login_map(&self) -> Value {
        Value::map([
            ("AMF", Value::Int(3)),
            ("pid", Value::String(self.pid.clone())),
            ("qid", Value::String(self.qid.clone())),
            ("hash", Value::String(self.hash.clone())),
            ("serverID", Value::String(self.server_id.clone())),
            ("uuid", Value::String(self.uuid.clone())),
        ])
    }
}

fn finish_mapi_ticket(
    http_addr: SocketAddr,
    user_id: &str,
    session_id: &str,
    group_id: &str,
    uuid_tag: &str,
    ts_base: i64,
    verify_cookie_102: bool,
) -> TestTicket {
    let login_target = signed_mapi_target(
        http_addr,
        &format!("/phone/login/?pl=android_vnsg2&gn=vnsg2&os=win32&userid={user_id}&sessionid={session_id}"),
        ts_base,
    );
    let (st, cookies, login_json) = raw_http_get(http_addr, &login_target, &[]);
    assert_eq!(st, 200);
    let pid = login_json
        .get("pid")
        .and_then(JsonValue::as_scalar_string)
        .unwrap();
    let gethash_target = signed_mapi_target(
        http_addr,
        &format!("/phone/gethash/?pl=android_vnsg2&gn=vnsg2&pid={pid}&group_id={group_id}&uuid=uuid_{uuid_tag}"),
        ts_base + 1,
    );
    if verify_cookie_102 {
        assert!(
            !cookies.is_empty(),
            "/phone/login must issue session cookies"
        );
        let (_, _, err_json) = raw_http_get(http_addr, &gethash_target, &[]);
        assert_eq!(
            err_json.get("errornu").and_then(JsonValue::as_str),
            Some("102")
        );
    }
    let (_, _, hj) = raw_http_get(http_addr, &gethash_target, &cookies);
    assert_eq!(hj.get("errornu").and_then(JsonValue::as_str), Some("0"));
    TestTicket {
        pid,
        qid: hj.get("qid").and_then(JsonValue::as_scalar_string).unwrap(),
        uuid: hj
            .get("uuid")
            .and_then(JsonValue::as_str)
            .unwrap()
            .to_string(),
        server_id: hj
            .get("serverID")
            .and_then(JsonValue::as_str)
            .unwrap()
            .to_string(),
        hash: hj
            .get("hash")
            .and_then(JsonValue::as_str)
            .unwrap()
            .to_string(),
        host: hj
            .get("host")
            .and_then(JsonValue::as_str)
            .unwrap_or("127.0.0.1")
            .to_string(),
        port: hj.get("port").and_then(JsonValue::as_u64).unwrap() as u16,
    }
}

pub fn http_authenticate_guest(
    http_addr: SocketAddr,
    device_id: &str,
    verify_cookie_102: bool,
) -> TestTicket {
    let (_, _, gj) = raw_http_get(
        http_addr,
        &format!("/api/login/createUser/guest?deviceID={device_id}&gameID=GCLIENT"),
        &[],
    );
    finish_mapi_ticket(
        http_addr,
        gj.get("userID").and_then(JsonValue::as_str).unwrap(),
        gj.get("sessionID").and_then(JsonValue::as_str).unwrap(),
        "2900161",
        device_id,
        1_795_500_500,
        verify_cookie_102,
    )
}

pub fn strict_auth_guest(http_addr: SocketAddr, device_id: &str) -> StrictTicket {
    let ts = "1795501000";
    let sig = compute_guest_auth_sig(DEFAULT_AUTH_SECRET, DEFAULT_GTSDK_GAME_ID, device_id, ts);
    let (_, _, gj) = raw_http_get(
        http_addr,
        &format!("/api/login/createUser/guest?deviceID={device_id}&gameID={DEFAULT_GTSDK_GAME_ID}&timestamp={ts}&sig={sig}"),
        &[],
    );
    assert_eq!(gj.get("errornu").and_then(JsonValue::as_str), Some("0"));
    finish_mapi_ticket(
        http_addr,
        gj.get("userID").and_then(JsonValue::as_str).unwrap(),
        gj.get("sessionID").and_then(JsonValue::as_str).unwrap(),
        "2900161",
        device_id,
        1_795_501_000,
        false,
    )
}

pub fn strict_auth_account(
    http_addr: SocketAddr,
    username: &str,
    plaintext_pw: &str,
) -> StrictTicket {
    strict_auth_account_for_group(http_addr, username, plaintext_pw, "2900161")
}

pub fn strict_auth_account_for_group(
    http_addr: SocketAddr,
    username: &str,
    plaintext_pw: &str,
    group_id: &str,
) -> StrictTicket {
    let ts = "1795501010";
    let pw_md5 = md5_hex(plaintext_pw);
    let sig = compute_account_auth_sig(
        DEFAULT_AUTH_SECRET,
        DEFAULT_GTSDK_GAME_ID,
        username,
        &pw_md5,
        ts,
    );
    let (_, _, aj) = raw_http_get(
        http_addr,
        &format!("/api/login/auth/account?u={username}&p={pw_md5}&gameID={DEFAULT_GTSDK_GAME_ID}&timestamp={ts}&sig={sig}"),
        &[],
    );
    assert_eq!(aj.get("errornu").and_then(JsonValue::as_str), Some("0"));
    finish_mapi_ticket(
        http_addr,
        aj.get("userID").and_then(JsonValue::as_str).unwrap(),
        aj.get("sessionID").and_then(JsonValue::as_str).unwrap(),
        group_id,
        username,
        1_795_501_010,
        false,
    )
}

pub fn wave2_login_and_enter(
    http_addr: SocketAddr,
    tcp_addr: SocketAddr,
    device_id: &str,
    utid: i32,
    uname: &str,
    existing_uid: Option<u64>,
) -> (StrictWireClient, u64, String) {
    let ticket = strict_auth_guest(http_addr, device_id);
    let pid = ticket.pid.clone();
    let mut client = StrictWireClient::connect(tcp_addr);
    client.ok(
        "user.login",
        vec![
            ticket.login_map(),
            Value::String(ticket.uuid),
            Value::String("1.0.1194".into()),
        ],
    );
    let uid = match existing_uid {
        Some(u) => u,
        None => {
            client.ok(
                "user.createUser",
                vec![Value::Int(utid), Value::String(uname.to_string())],
            );
            client
                .ok("user.getUserBeforLogin", vec![])
                .i64("uid")
                .unwrap() as u64
        }
    };
    client.ok("user.userLogin", vec![Value::Int(uid as i32)]);
    (client, uid, pid)
}

pub fn strict_login_or_create_on_server(
    http_addr: SocketAddr,
    tcp_addr: SocketAddr,
    acct_name: &str,
    server_id_str: &str,
    char_name: &str,
) -> (StrictWireClient, u64, String) {
    let group_id = server_id_str.strip_prefix("game").unwrap_or(server_id_str);
    let ticket = strict_auth_account_for_group(http_addr, acct_name, "TamQuoc@2026", group_id);
    let pid = ticket.pid.clone();
    let mut client = StrictWireClient::connect(tcp_addr);
    client.ok("user.login", vec![ticket.login_map()]);
    if client
        .ok("user.getUserBeforLogin", vec![])
        .i64("uid")
        .is_none()
    {
        client.ok_str(
            "user.createUser",
            vec![Value::Int(1), Value::String(char_name.into())],
            "ok",
        );
    }
    let uid = client
        .ok("user.getUserBeforLogin", vec![])
        .i64("uid")
        .expect("uid present") as u64;
    client.ok_str("user.userLogin", vec![Value::Int(uid as i32)], "ok");
    (client, uid, pid)
}

/// Largest integer magnitude a Lua 5.1 `number` (IEEE-754 double) represents exactly (2^53).
pub const LUA_EXACT_INT_MAX: f64 = 9_007_199_254_740_992.0;

fn amf3_key_is_integral(key: &str) -> bool {
    !key.is_empty() && key.bytes().all(|b| b.is_ascii_digit()) && key.parse::<i64>().is_ok()
}

/// Known optional map keys where Lua 5.1 explicitly checks `if tbl.<key> then ... end`
/// or where official BXH snapshots carry JSON `null` for unguilded players.
/// Every other map key (and every dense-array element) must never be `Null`/`Undefined`.
const ALLOWED_NULLABLE_MAP_KEYS: &[&str] = &["cart", "guild_icon", "guild_name"];

fn amf3_check_members(members: &[(String, Value)], path: &str, seen: &mut Vec<String>) {
    for (key, member) in members {
        assert!(
            !seen.iter().any(|k| k == key),
            "AMF3/Lua compat: duplicate key {key:?} at {path}"
        );
        seen.push(key.clone());
        let child = format!("{path}.{key}");
        assert!(
            !matches!(member, Value::Undefined),
            "AMF3/Lua compat: unexpected Undefined at {child}"
        );
        if matches!(member, Value::Null) {
            assert!(
                ALLOWED_NULLABLE_MAP_KEYS.contains(&key.as_str()),
                "AMF3/Lua compat: unexpected Null at {child} (Lua 5.1 decodes it as nil and silently drops the key)"
            );
            continue;
        }
        assert_amf3_lua_compatible(member, &child);
    }
}

/// Recursively asserts that an S2C AMF3 payload is safe for the Lua 5.1 client:
/// - no NaN / +-Infinity doubles (or Date values);
/// - no double beyond the exact f64 integer range (2^53) unless the server stringified it;
/// - no `Null`/`Undefined` nested inside Lua-consumed map/array payloads (a nil table value
///   drops the key and punches holes into `#t`);
/// - dense arrays are 1-based and gap-free in Lua: no hole values, and no extra associative
///   members whose integer-like key would collide with or leave a gap in `1..=n`;
/// - no duplicate keys inside one object / associative portion.
///
/// A top-level `Null` is allowed (bare acknowledgement); only nested nulls are rejected.
pub fn assert_amf3_lua_compatible(val: &Value, path: &str) {
    match val {
        Value::Double(f) => {
            assert!(
                f.is_finite(),
                "AMF3/Lua compat: non-finite float {f} at {path}"
            );
            assert!(
                f.abs() <= LUA_EXACT_INT_MAX,
                "AMF3/Lua compat: number {f} at {path} exceeds exact f64 integer range 2^53; stringify it"
            );
        }
        Value::Date(ms) => {
            assert!(
                ms.is_finite(),
                "AMF3/Lua compat: non-finite Date {ms} at {path}"
            );
        }
        Value::Array { dense, assoc } => {
            for (i, item) in dense.iter().enumerate() {
                let lua_idx = i + 1;
                let child = format!("{path}[{lua_idx}]");
                assert!(
                    !matches!(item, Value::Null | Value::Undefined),
                    "AMF3/Lua compat: hole (Null/Undefined) in dense array at {child}; Lua `#` would truncate"
                );
                assert_amf3_lua_compatible(item, &child);
            }
            for (key, _) in assoc {
                if amf3_key_is_integral(key) {
                    let n: i64 = key.parse().unwrap_or(0);
                    assert!(
                        n >= 1 && (dense.is_empty() || n > dense.len() as i64),
                        "AMF3/Lua compat: assoc key {key:?} at {path} collides with 1-based dense range 1..={} (0-based or duplicate index)",
                        dense.len()
                    );
                }
            }
            let mut seen = Vec::new();
            amf3_check_members(assoc, path, &mut seen);
        }
        Value::Object(obj) => {
            let mut seen = Vec::new();
            amf3_check_members(&obj.sealed_members, path, &mut seen);
            amf3_check_members(&obj.dynamic_members, path, &mut seen);
            if let Some(ext) = &obj.externalized {
                assert_amf3_lua_compatible(ext, &format!("{path}.<externalized>"));
            }
        }
        _ => {}
    }
}

/// Validates one S2C envelope payload (`ret` of an `ok` response or push) for Lua 5.1 compatibility.
pub fn assert_envelope_lua_compatible(method: &str, env: &S2cEnvelope) {
    if env.err == "ok" {
        assert_amf3_lua_compatible(&env.ret, &format!("{method}.ret"));
    }
}
pub fn assert_catalog_valid(method: &str, args: &[Value], env: &S2cEnvelope) {
    let mut normalized_env;
    let target = if env.time.is_some() {
        env
    } else {
        normalized_env = env.clone();
        normalized_env.time = Some(1_795_501_000);
        &normalized_env
    };
    assert_envelope_lua_compatible(method, env);
    if let Err(violations) = validate_response_for_method(method, args, target, true) {
        panic!("Lua schema violation(s) on {method}: {violations:#?}");
    }
}

pub fn parse_copper(user_ret: &Value) -> u64 {
    user_ret
        .get_field("copper")
        .and_then(|v| {
            v.as_str()
                .and_then(|s| s.parse().ok())
                .or_else(|| v.as_i64().map(|n| n as u64))
        })
        .expect("numeric copper in user.getUser")
}

pub fn sum_bag_template_count(bag_ret: &Value, sub_bag: &str, target_tid: i64) -> i64 {
    let Some(Value::Object(map)) = bag_ret.get_field(sub_bag) else {
        return 0;
    };
    map.iter()
        .filter(|(_, slot)| slot.i64("item_template_id") == Some(target_tid))
        .map(|(_, slot)| slot.i64("item_num").unwrap_or(0))
        .sum()
}

pub fn find_bag_entry_by_tid(
    bag_ret: &Value,
    sub_bag: &str,
    target_tid: i64,
) -> Option<(i32, i64)> {
    let Value::Object(map) = bag_ret.get_field(sub_bag)? else {
        return None;
    };
    for (gid_str, slot) in map.iter() {
        if slot.i64("item_template_id") == Some(target_tid) {
            return Some((gid_str.parse().ok()?, slot.i64("item_id").unwrap_or(0)));
        }
    }
    None
}

pub fn pick_first_shop_offer(shop_ret: &Value) -> (String, i32, i32) {
    let gk = match shop_ret.get_field("goods_key") {
        Some(Value::String(s)) => s.clone(),
        Some(Value::Int(n)) => n.to_string(),
        Some(Value::Double(f)) => (*f as i64).to_string(),
        _ => "0".to_string(),
    };
    let Value::Object(gl) = shop_ret.get_field("goods_list").expect("goods_list map") else {
        panic!("expected goods_list object");
    };
    let (_, first) = gl.iter().next().expect("non-empty goods_list");
    let idx = first.i64("idx").unwrap_or(1) as i32;
    let id = first.i64("id").unwrap_or(i64::from(idx)) as i32;
    (gk, idx, id)
}

pub fn val_bool(v: &Value) -> Option<bool> {
    if let Value::Bool(b) = v {
        Some(*b)
    } else {
        None
    }
}

pub fn val_dense(v: &Value) -> Option<&[Value]> {
    if let Value::Array { dense, .. } = v {
        Some(dense.as_slice())
    } else {
        None
    }
}

pub trait IntoTestVal {
    fn into_tval(self) -> Value;
}
impl IntoTestVal for Value {
    fn into_tval(self) -> Value {
        self
    }
}
impl IntoTestVal for i32 {
    fn into_tval(self) -> Value {
        Value::Int(self)
    }
}
impl IntoTestVal for f64 {
    fn into_tval(self) -> Value {
        Value::Double(self)
    }
}
impl IntoTestVal for bool {
    fn into_tval(self) -> Value {
        Value::Bool(self)
    }
}
impl IntoTestVal for &str {
    fn into_tval(self) -> Value {
        Value::String(self.to_string())
    }
}
impl IntoTestVal for String {
    fn into_tval(self) -> Value {
        Value::String(self)
    }
}
impl IntoTestVal for &String {
    fn into_tval(self) -> Value {
        Value::String(self.clone())
    }
}

pub trait ValExt {
    fn i64(&self, field: &str) -> Option<i64>;
    fn str_f(&self, field: &str) -> Option<&str>;
    fn bool_f(&self, field: &str) -> Option<bool>;
}

impl ValExt for Value {
    fn i64(&self, field: &str) -> Option<i64> {
        self.get_field(field).and_then(Value::as_i64)
    }
    fn str_f(&self, field: &str) -> Option<&str> {
        self.get_field(field).and_then(Value::as_str)
    }
    fn bool_f(&self, field: &str) -> Option<bool> {
        self.get_field(field).and_then(val_bool)
    }
}

#[macro_export]
macro_rules! vargs {
    () => { ::std::vec::Vec::<gserver_protocol::Value>::new() };
    ($($x:expr),+ $(,)?) => { vec![$($crate::common::IntoTestVal::into_tval($x)),+] };
}

#[macro_export]
macro_rules! tdense {
    () => { gserver_protocol::Value::dense_array(::std::vec::Vec::new()) };
    ($($x:expr),+ $(,)?) => {
        gserver_protocol::Value::dense_array(vec![$($crate::common::IntoTestVal::into_tval($x)),+])
    };
}

#[macro_export]
macro_rules! tmap {
    ($($k:expr => $v:expr),* $(,)?) => {
        gserver_protocol::Value::map([$(($k, $crate::common::IntoTestVal::into_tval($v))),*])
    };
}

/// Fast in-process `ServerWorld` test client with deterministic timestamps (`handle_rpc_at`)
/// and cold SQLite restart support for universal invariant testing.
pub struct DirectWorldClient {
    pub world: std::sync::Arc<gserver::ServerWorld>,
    pub session: gserver::ConnectionSession,
    pub seq: u64,
}

pub fn direct_cfg(data_dir: PathBuf) -> DaemonConfig {
    let mut cfg = DaemonConfig {
        data_dir,
        verify_tickets: false,
        bxh_snapshot_path: None,
        strict_session: false,
        strict_sign: false,
        strict_auth_sig: false,
        strict_auth_token: false,
        ..DaemonConfig::default()
    };
    cfg.starter.initial_level = 120;
    cfg.starter.initial_vip = 15;
    cfg.starter.gold = 500_000;
    cfg.starter.copper = 50_000_000;
    cfg
}

impl DirectWorldClient {
    pub fn open(cfg: DaemonConfig) -> Self {
        let mapi = std::sync::Arc::new(gserver_http::MapiService::new(
            gserver_http::ServerConfig::default(),
        ));
        let world = gserver::ServerWorld::open(cfg, mapi).expect("open ServerWorld");
        Self {
            world,
            session: gserver::ConnectionSession::default(),
            seq: 0,
        }
    }

    pub fn call_handled(&mut self, method: &str, args: Vec<Value>, ts: u64) -> gserver::HandledRpc {
        self.seq += 1;
        let cb = format!("{method}_{}", self.seq);
        let req = RpcRequest::new(method, args, self.session.session_token.clone(), cb);
        self.world.handle_rpc_at(&mut self.session, &req, ts)
    }

    pub fn call_raw(
        &mut self,
        method: &str,
        args: Vec<Value>,
        ts: u64,
    ) -> (String, Value, Vec<S2cEnvelope>) {
        self.seq += 1;
        let cb = format!("{method}_{}", self.seq);
        let req = RpcRequest::new(method, args, self.session.session_token.clone(), cb.clone());
        let out = self.world.handle_rpc_at(&mut self.session, &req, ts);
        for env in &out.caller_envelopes {
            assert_envelope_lua_compatible(env.callback_name.as_deref().unwrap_or(method), env);
        }
        let main = out
            .caller_envelopes
            .iter()
            .find(|e| e.callback_name.as_deref() == Some(cb.as_str()))
            .or_else(|| out.caller_envelopes.first())
            .cloned()
            .unwrap_or_else(|| panic!("missing response envelope for {method}"));
        (main.err, main.ret, out.caller_envelopes)
    }

    pub fn ok(&mut self, method: &str, args: Vec<Value>, ts: u64) -> Value {
        let (err, ret, _) = self.call_raw(method, args, ts);
        assert_eq!(
            err, "ok",
            "{method} expected ok, got err={err:?} ret={ret:?}"
        );
        ret
    }

    pub fn ok_with_envs(
        &mut self,
        method: &str,
        args: Vec<Value>,
        ts: u64,
    ) -> (Value, Vec<S2cEnvelope>) {
        let (err, ret, envs) = self.call_raw(method, args, ts);
        assert_eq!(
            err, "ok",
            "{method} expected ok, got err={err:?} ret={ret:?}"
        );
        (ret, envs)
    }

    pub fn err(&mut self, method: &str, args: Vec<Value>, ts: u64) -> String {
        let (err, ret, _) = self.call_raw(method, args, ts);
        assert_ne!(
            err, "ok",
            "{method} expected error, got ok with ret={ret:?}"
        );
        err
    }

    pub fn login_new(&mut self, pid: &str, uname: &str, ts: u64) -> u64 {
        self.ok(
            "user.login",
            vec![Value::map([
                ("pid", Value::String(pid.into())),
                ("serverID", Value::String("game2900161".into())),
            ])],
            ts,
        );
        self.ok(
            "user.createUser",
            vec![Value::Int(1), Value::String(uname.into())],
            ts + 1,
        );
        let b4 = self.ok("user.getUserBeforLogin", vec![], ts + 2);
        let uid = b4
            .get_field("uid")
            .and_then(Value::as_i64)
            .expect("uid from getUserBeforLogin") as u64;
        self.ok("user.userLogin", vec![Value::Int(uid as i32)], ts + 3);
        uid
    }

    pub fn relogin(&mut self, pid: &str, uid: u64, ts: u64) {
        self.ok(
            "user.login",
            vec![Value::map([
                ("pid", Value::String(pid.into())),
                ("serverID", Value::String("game2900161".into())),
            ])],
            ts,
        );
        self.ok("user.userLogin", vec![Value::Int(uid as i32)], ts + 1);
    }

    pub fn flush(&self) {
        self.world.flush_persistence().expect("flush SQLite");
    }
}
