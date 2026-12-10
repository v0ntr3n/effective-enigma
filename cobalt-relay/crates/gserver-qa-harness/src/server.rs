#![forbid(unsafe_code)]

use std::fmt;
use std::io::{self, Read, Write};
use std::net::{Shutdown, SocketAddr, TcpListener, TcpStream};
use std::sync::atomic::{AtomicBool, AtomicU64, AtomicUsize, Ordering};
use std::sync::{Arc, Mutex};
use std::thread::{self, JoinHandle};
use std::time::{Duration, Instant};

use crate::amf3::{audit_lua_client_hazards, Amf3Error, Amf3Value};
use crate::framing::{
    build_ping_response, build_rpc_response, encode_server_multi_frame, encode_server_single_frame,
    DecoderParserState, FrameError, ServerRxStreamDecoder, MAX_SERVER_FRAME_BODY_LEN,
};

const MAX_LIFECYCLE_RECORDS: usize = 4_096;

#[derive(Debug, Clone)]
pub struct GameServerConfig {
    pub read_timeout: Duration,
    pub write_timeout: Duration,
    pub compress_responses: bool,
    pub server_time_sec: i64,
    pub max_frame_body_len: usize,
    pub max_decompressed_len: usize,
}

impl Default for GameServerConfig {
    fn default() -> Self {
        Self {
            read_timeout: Duration::from_millis(1500),
            write_timeout: Duration::from_millis(1500),
            compress_responses: true,
            server_time_sec: 1_795_500_450,
            max_frame_body_len: MAX_SERVER_FRAME_BODY_LEN,
            max_decompressed_len: MAX_SERVER_FRAME_BODY_LEN,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum ShutdownReason {
    CleanClientEof,
    TruncatedFrameEof {
        buffered_bytes: usize,
    },
    IdleTimeoutTruncatedFrame {
        buffered_bytes: usize,
        idle_ms: u64,
    },
    OversizedFrame {
        declared: u32,
        max: usize,
    },
    ZeroLengthFrame,
    InvalidHeaderOrChecksum,
    ZlibError,
    Amf3DepthBomb {
        depth: usize,
    },
    Amf3Malformed,
    DispatchError,
    WriteError {
        kind: io::ErrorKind,
        raw_os_error: Option<i32>,
    },
    ReadError {
        kind: io::ErrorKind,
        raw_os_error: Option<i32>,
        buffered_bytes: usize,
    },
    ServerShutdown,
}

impl fmt::Display for ShutdownReason {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::CleanClientEof => write!(f, "CleanClientEof"),
            Self::TruncatedFrameEof { buffered_bytes } => {
                write!(f, "TruncatedFrameEof(buffered={buffered_bytes}B)")
            }
            Self::IdleTimeoutTruncatedFrame {
                buffered_bytes,
                idle_ms,
            } => write!(
                f,
                "IdleTimeoutTruncatedFrame(buffered={buffered_bytes}B, idle={idle_ms}ms)"
            ),
            Self::OversizedFrame { declared, max } => {
                write!(f, "OversizedFrame(declared={declared}B, max={max}B)")
            }
            Self::ZeroLengthFrame => write!(f, "ZeroLengthFrame"),
            Self::InvalidHeaderOrChecksum => write!(f, "InvalidHeaderOrChecksum"),
            Self::ZlibError => write!(f, "ZlibError"),
            Self::Amf3DepthBomb { depth } => write!(f, "Amf3DepthBomb(depth={depth})"),
            Self::Amf3Malformed => write!(f, "Amf3Malformed"),
            Self::DispatchError => write!(f, "DispatchError"),
            Self::WriteError { kind, raw_os_error } => {
                write!(f, "WriteError(kind={kind:?}, os={raw_os_error:?})")
            }
            Self::ReadError {
                kind,
                raw_os_error,
                buffered_bytes,
            } => write!(
                f,
                "ReadError(kind={kind:?}, os={raw_os_error:?}, buffered={buffered_bytes}B)"
            ),
            Self::ServerShutdown => write!(f, "ServerShutdown"),
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ConnectionLifecycleRecord {
    pub conn_id: u64,
    pub peer_addr: Option<SocketAddr>,
    pub connected_at_ms: u64,
    pub last_event_at_ms: u64,
    pub closed_at_ms: u64,
    pub duration_ms: u64,
    pub rx_bytes_total: u64,
    pub tx_bytes_total: u64,
    pub frames_decoded: u64,
    pub frames_sent: u64,
    pub final_parser_state: DecoderParserState,
    pub shutdown_reason: ShutdownReason,
}

impl fmt::Display for ConnectionLifecycleRecord {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(
            f,
            "conn#{} peer={:?} start={}ms last_ev={}ms close={}ms dur={}ms rx={}B tx={}B frames_in={} frames_out={} state={} reason={}",
            self.conn_id, self.peer_addr, self.connected_at_ms, self.last_event_at_ms, self.closed_at_ms,
            self.duration_ms, self.rx_bytes_total, self.tx_bytes_total, self.frames_decoded, self.frames_sent,
            self.final_parser_state, self.shutdown_reason,
        )
    }
}

pub struct ServerTelemetry {
    pub accepted_connections: AtomicU64,
    pub active_connections: AtomicUsize,
    pub peak_connections: AtomicUsize,
    pub valid_rpcs_handled: AtomicU64,
    pub stat_msgs_ignored_cleanly: AtomicU64,
    pub multi_batches_sent: AtomicU64,
    pub rejected_oversized_frames: AtomicU64,
    pub rejected_zero_frames: AtomicU64,
    pub rejected_md5_frames: AtomicU64,
    pub rejected_zlib_frames: AtomicU64,
    pub rejected_amf3_depth_bombs: AtomicU64,
    pub rejected_amf3_malformed: AtomicU64,
    pub clean_truncated_disconnects: AtomicU64,
    pub lua_hazard_violations: AtomicU64,
    started_at: Instant,
    lifecycle_records: Mutex<Vec<ConnectionLifecycleRecord>>,
}

impl Default for ServerTelemetry {
    fn default() -> Self {
        Self::new()
    }
}

impl ServerTelemetry {
    pub fn new() -> Self {
        Self {
            accepted_connections: AtomicU64::new(0),
            active_connections: AtomicUsize::new(0),
            peak_connections: AtomicUsize::new(0),
            valid_rpcs_handled: AtomicU64::new(0),
            stat_msgs_ignored_cleanly: AtomicU64::new(0),
            multi_batches_sent: AtomicU64::new(0),
            rejected_oversized_frames: AtomicU64::new(0),
            rejected_zero_frames: AtomicU64::new(0),
            rejected_md5_frames: AtomicU64::new(0),
            rejected_zlib_frames: AtomicU64::new(0),
            rejected_amf3_depth_bombs: AtomicU64::new(0),
            rejected_amf3_malformed: AtomicU64::new(0),
            clean_truncated_disconnects: AtomicU64::new(0),
            lua_hazard_violations: AtomicU64::new(0),
            started_at: Instant::now(),
            lifecycle_records: Mutex::new(Vec::new()),
        }
    }

    pub fn elapsed_ms(&self, instant: Instant) -> u64 {
        instant
            .saturating_duration_since(self.started_at)
            .as_millis() as u64
    }

    pub fn connection_records(&self) -> Vec<ConnectionLifecycleRecord> {
        let mut records = self
            .lifecycle_records
            .lock()
            .map(|g| g.clone())
            .unwrap_or_default();
        records.sort_by_key(|r| r.conn_id);
        records
    }

    pub fn connection_record(&self, conn_id: u64) -> Option<ConnectionLifecycleRecord> {
        self.lifecycle_records
            .lock()
            .ok()
            .and_then(|g| g.iter().find(|r| r.conn_id == conn_id).cloned())
    }

    pub fn format_diagnostics(&self) -> String {
        let mut out = format!(
            "ServerTelemetry[accepted={} active={} peak={} rpcs={} stat={} multi={} trunc={} oversize={} zero={} md5={} zlib={} depth={} amf3={} hazards={}]",
            self.accepted_connections.load(Ordering::Acquire),
            self.active_connections.load(Ordering::Acquire),
            self.peak_connections.load(Ordering::Acquire),
            self.valid_rpcs_handled.load(Ordering::Acquire),
            self.stat_msgs_ignored_cleanly.load(Ordering::Acquire),
            self.multi_batches_sent.load(Ordering::Acquire),
            self.clean_truncated_disconnects.load(Ordering::Acquire),
            self.rejected_oversized_frames.load(Ordering::Acquire),
            self.rejected_zero_frames.load(Ordering::Acquire),
            self.rejected_md5_frames.load(Ordering::Acquire),
            self.rejected_zlib_frames.load(Ordering::Acquire),
            self.rejected_amf3_depth_bombs.load(Ordering::Acquire),
            self.rejected_amf3_malformed.load(Ordering::Acquire),
            self.lua_hazard_violations.load(Ordering::Acquire),
        );
        for rec in self.connection_records() {
            out.push_str(&format!("\n  - {rec}"));
        }
        out
    }

    fn push_lifecycle_record(&self, record: ConnectionLifecycleRecord) {
        if let Ok(mut guard) = self.lifecycle_records.lock() {
            if guard.len() >= MAX_LIFECYCLE_RECORDS {
                guard.drain(..MAX_LIFECYCLE_RECORDS / 4);
            }
            guard.push(record);
        }
    }
}

pub struct GameTcpServer {
    addr: SocketAddr,
    shutdown: Arc<AtomicBool>,
    telemetry: Arc<ServerTelemetry>,
    accept_thread: Option<JoinHandle<()>>,
    workers: Arc<Mutex<Vec<JoinHandle<()>>>>,
}

impl GameTcpServer {
    pub fn start(bind_addr: &str, config: GameServerConfig) -> io::Result<Self> {
        let listener = TcpListener::bind(bind_addr)?;
        listener.set_nonblocking(true)?;
        let addr = listener.local_addr()?;
        let shutdown = Arc::new(AtomicBool::new(false));
        let telemetry = Arc::new(ServerTelemetry::new());
        let workers: Arc<Mutex<Vec<JoinHandle<()>>>> = Arc::new(Mutex::new(Vec::new()));

        let (sd_cl, tel_cl, wk_cl) = (
            Arc::clone(&shutdown),
            Arc::clone(&telemetry),
            Arc::clone(&workers),
        );
        let handle = thread::Builder::new()
            .name("qa-game-tcp-accept".into())
            .spawn(move || {
                let mut conn_seq = 0u64;
                while !sd_cl.load(Ordering::Acquire) {
                    match listener.accept() {
                        Ok((stream, peer)) => {
                            if sd_cl.load(Ordering::Acquire) {
                                let _ = stream.shutdown(Shutdown::Both);
                                break;
                            }
                            conn_seq += 1;
                            tel_cl.accepted_connections.fetch_add(1, Ordering::AcqRel);
                            let cur = tel_cl.active_connections.fetch_add(1, Ordering::AcqRel) + 1;
                            let _ = tel_cl.peak_connections.fetch_max(cur, Ordering::AcqRel);

                            let (cfg, tel, sd) =
                                (config.clone(), Arc::clone(&tel_cl), Arc::clone(&sd_cl));
                            if let Ok(worker) = thread::Builder::new()
                                .name(format!("qa-game-conn-{conn_seq}"))
                                .spawn(move || {
                                    handle_game_client(
                                        stream,
                                        Some(peer),
                                        conn_seq,
                                        &cfg,
                                        &tel,
                                        &sd,
                                    );
                                    tel.active_connections.fetch_sub(1, Ordering::AcqRel);
                                })
                            {
                                if let Ok(mut list) = wk_cl.lock() {
                                    list.retain(|h| !h.is_finished());
                                    list.push(worker);
                                }
                            } else {
                                tel_cl.active_connections.fetch_sub(1, Ordering::AcqRel);
                            }
                        }
                        Err(ref e) if e.kind() == io::ErrorKind::WouldBlock => {
                            thread::sleep(Duration::from_millis(2))
                        }
                        Err(_) if sd_cl.load(Ordering::Acquire) => break,
                        Err(_) => thread::sleep(Duration::from_millis(5)),
                    }
                }
            })?;

        Ok(Self {
            addr,
            shutdown,
            telemetry,
            accept_thread: Some(handle),
            workers,
        })
    }

    pub fn local_addr(&self) -> SocketAddr {
        self.addr
    }
    pub fn telemetry(&self) -> &Arc<ServerTelemetry> {
        &self.telemetry
    }

    pub fn stop(&mut self) {
        if !self.shutdown.swap(true, Ordering::AcqRel) {
            let _ = TcpStream::connect_timeout(&self.addr, Duration::from_millis(100));
        }
        if let Some(h) = self.accept_thread.take() {
            let _ = h.join();
        }
        if let Ok(mut list) = self.workers.lock() {
            for worker in list.drain(..) {
                let _ = worker.join();
            }
        }
    }
}

impl Drop for GameTcpServer {
    fn drop(&mut self) {
        self.stop();
    }
}

fn handle_game_client(
    mut stream: TcpStream,
    peer_addr: Option<SocketAddr>,
    conn_seq: u64,
    cfg: &GameServerConfig,
    telemetry: &ServerTelemetry,
    shutdown: &AtomicBool,
) {
    let connected_at = Instant::now();
    let (mut last_rx_at, mut last_event_at) = (connected_at, connected_at);

    let _ = stream.set_nonblocking(false);
    let _ = stream.set_nodelay(true);
    let _ = stream.set_read_timeout(Some(
        cfg.read_timeout
            .clamp(Duration::from_millis(5), Duration::from_millis(50)),
    ));
    let _ = stream.set_write_timeout(Some(cfg.write_timeout));

    let mut decoder = ServerRxStreamDecoder::new(cfg.max_frame_body_len, cfg.max_decompressed_len);
    let mut session_token = format!("tok_vnsg2_{conn_seq:06}");
    let mut read_buf = [0u8; 8192];
    let (mut rx_bytes_total, mut tx_bytes_total, mut frames_decoded, mut frames_sent) =
        (0u64, 0u64, 0u64, 0u64);
    let (mut deferred_rejection, mut truncated_disconnect) = (None, false);

    let shutdown_reason = 'conn_loop: loop {
        if shutdown.load(Ordering::Acquire) {
            break ShutdownReason::ServerShutdown;
        }
        match stream.read(&mut read_buf) {
            Ok(0) => {
                let buffered_bytes = decoder.buffered_len();
                if buffered_bytes > 0 {
                    truncated_disconnect = true;
                    break ShutdownReason::TruncatedFrameEof { buffered_bytes };
                }
                break ShutdownReason::CleanClientEof;
            }
            Ok(n) => {
                let now = Instant::now();
                (last_rx_at, last_event_at) = (now, now);
                rx_bytes_total += n as u64;
                match decoder.push_bytes(&read_buf[..n]) {
                    Ok(packets) if packets.is_empty() => continue,
                    Ok(packets) => {
                        frames_decoded += packets.len() as u64;
                        for pkt in packets {
                            match dispatch_client_rpc(
                                &pkt.value,
                                &mut session_token,
                                conn_seq,
                                cfg,
                                telemetry,
                            ) {
                                Ok(Some(wire_out)) => {
                                    if let Err(we) = stream.write_all(&wire_out) {
                                        break 'conn_loop ShutdownReason::WriteError {
                                            kind: we.kind(),
                                            raw_os_error: we.raw_os_error(),
                                        };
                                    }
                                    tx_bytes_total += wire_out.len() as u64;
                                    frames_sent += 1;
                                    last_event_at = Instant::now();
                                }
                                Ok(None) => {}
                                Err(_) => break 'conn_loop ShutdownReason::DispatchError,
                            }
                        }
                        if let Err(fe) = stream.flush() {
                            break ShutdownReason::WriteError {
                                kind: fe.kind(),
                                raw_os_error: fe.raw_os_error(),
                            };
                        }
                    }
                    Err(err) => {
                        let reason = classify_rejection_reason(&err);
                        deferred_rejection = Some(err);
                        break reason;
                    }
                }
            }
            Err(ref e) if e.kind() == io::ErrorKind::Interrupted => continue,
            Err(ref e)
                if e.kind() == io::ErrorKind::WouldBlock || e.kind() == io::ErrorKind::TimedOut =>
            {
                if shutdown.load(Ordering::Acquire) {
                    break ShutdownReason::ServerShutdown;
                }
                let buffered_bytes = decoder.buffered_len();
                if buffered_bytes > 0 && last_rx_at.elapsed() >= cfg.read_timeout {
                    truncated_disconnect = true;
                    break ShutdownReason::IdleTimeoutTruncatedFrame {
                        buffered_bytes,
                        idle_ms: last_rx_at.elapsed().as_millis() as u64,
                    };
                }
            }
            Err(e) => {
                let buffered_bytes = decoder.buffered_len();
                truncated_disconnect = buffered_bytes > 0;
                break ShutdownReason::ReadError {
                    kind: e.kind(),
                    raw_os_error: e.raw_os_error(),
                    buffered_bytes,
                };
            }
        }
    };

    let _ = stream.flush();
    let _ = stream.shutdown(Shutdown::Write);
    let closed_at = Instant::now();
    telemetry.push_lifecycle_record(ConnectionLifecycleRecord {
        conn_id: conn_seq,
        peer_addr,
        connected_at_ms: telemetry.elapsed_ms(connected_at),
        last_event_at_ms: telemetry.elapsed_ms(last_event_at),
        closed_at_ms: telemetry.elapsed_ms(closed_at),
        duration_ms: closed_at
            .saturating_duration_since(connected_at)
            .as_millis() as u64,
        rx_bytes_total,
        tx_bytes_total,
        frames_decoded,
        frames_sent,
        final_parser_state: decoder.parser_state(),
        shutdown_reason,
    });
    if truncated_disconnect {
        telemetry
            .clean_truncated_disconnects
            .fetch_add(1, Ordering::Release);
    }
    if let Some(ref err) = deferred_rejection {
        match err {
            FrameError::OversizedBody { .. } => {
                telemetry
                    .rejected_oversized_frames
                    .fetch_add(1, Ordering::Release);
            }
            FrameError::ZeroLengthBody => {
                telemetry
                    .rejected_zero_frames
                    .fetch_add(1, Ordering::Release);
            }
            FrameError::Md5Mismatch { .. } | FrameError::InvalidClientFlags(_) => {
                telemetry
                    .rejected_md5_frames
                    .fetch_add(1, Ordering::Release);
            }
            FrameError::Zlib(_) => {
                telemetry
                    .rejected_zlib_frames
                    .fetch_add(1, Ordering::Release);
            }
            FrameError::Amf3(Amf3Error::MaxDepthExceeded { .. }) => {
                telemetry
                    .rejected_amf3_depth_bombs
                    .fetch_add(1, Ordering::Release);
            }
            FrameError::Amf3(_) => {
                telemetry
                    .rejected_amf3_malformed
                    .fetch_add(1, Ordering::Release);
            }
            _ => {}
        }
    }
}

fn classify_rejection_reason(err: &FrameError) -> ShutdownReason {
    match err {
        FrameError::OversizedBody { declared, max } => ShutdownReason::OversizedFrame {
            declared: *declared,
            max: *max,
        },
        FrameError::ZeroLengthBody => ShutdownReason::ZeroLengthFrame,
        FrameError::Md5Mismatch { .. } | FrameError::InvalidClientFlags(_) => {
            ShutdownReason::InvalidHeaderOrChecksum
        }
        FrameError::Zlib(_) => ShutdownReason::ZlibError,
        FrameError::Amf3(Amf3Error::MaxDepthExceeded { depth }) => {
            ShutdownReason::Amf3DepthBomb { depth: *depth }
        }
        FrameError::Amf3(_) => ShutdownReason::Amf3Malformed,
        FrameError::ClientSocketClosed(_) | FrameError::LuaRuntimeCrash(_) => {
            ShutdownReason::DispatchError
        }
    }
}

fn dispatch_client_rpc(
    req: &Amf3Value,
    session_token: &mut String,
    conn_seq: u64,
    cfg: &GameServerConfig,
    telemetry: &ServerTelemetry,
) -> Result<Option<Vec<u8>>, FrameError> {
    let verify = |val: &Amf3Value| {
        let h = audit_lua_client_hazards(val);
        if !h.is_empty() {
            telemetry
                .lua_hazard_violations
                .fetch_add(h.len() as u64, Ordering::Relaxed);
        }
    };
    let method = req
        .get_field("method")
        .and_then(Amf3Value::as_str)
        .unwrap_or("unknown");
    if method == "user.stat" || method == "user.guideEvent" {
        telemetry
            .stat_msgs_ignored_cleanly
            .fetch_add(1, Ordering::Relaxed);
        let resp = build_rpc_response(
            "ok",
            "dummy",
            Amf3Value::empty_lua_table(),
            None,
            Some(cfg.server_time_sec),
        );
        verify(&resp);
        return Ok(Some(encode_server_single_frame(
            &resp,
            cfg.compress_responses,
        )?));
    }
    if method == "ping" || method == "user.ping" {
        telemetry.valid_rpcs_handled.fetch_add(1, Ordering::Relaxed);
        let resp = build_ping_response(cfg.server_time_sec);
        verify(&resp);
        return Ok(Some(encode_server_single_frame(
            &resp,
            cfg.compress_responses,
        )?));
    }

    let cb = req
        .get_field("callback")
        .and_then(|c| c.get_field("callbackName"))
        .and_then(Amf3Value::as_str)
        .unwrap_or("dummy");
    telemetry.valid_rpcs_handled.fetch_add(1, Ordering::Relaxed);

    if method == "qa.multiBurst" {
        telemetry.multi_batches_sent.fetch_add(1, Ordering::Relaxed);
        let reply = build_rpc_response(
            "ok",
            cb,
            Amf3Value::anonymous_object(vec![
                ("ok", Amf3Value::Integer(1)),
                ("serverTime", Amf3Value::from_i64_auto(cfg.server_time_sec)),
            ]),
            None,
            None,
        );
        let push = build_rpc_response(
            "ok",
            "push.reward.update",
            Amf3Value::anonymous_object(vec![
                ("gold", Amf3Value::Integer(88_888)),
                ("silver", Amf3Value::from_i64_auto(1_500_000_000)),
                ("items", Amf3Value::empty_lua_table()),
            ]),
            None,
            None,
        );
        verify(&reply);
        verify(&push);
        return Ok(Some(encode_server_multi_frame(
            &[reply, push],
            Some(session_token),
            Some(cfg.server_time_sec),
            cfg.compress_responses,
            true,
        )?));
    }

    let ret = match method {
        "user.login" => {
            *session_token = format!("tok_vnsg2_{conn_seq:06}_auth");
            Amf3Value::anonymous_object(vec![
                ("res", Amf3Value::from_str("ok")),
                ("uid", Amf3Value::Integer(52_592)),
                (
                    "qid",
                    Amf3Value::from_i64_precision_safe(1_243_831_974_477_471_744),
                ),
                ("serverTime", Amf3Value::from_i64_auto(cfg.server_time_sec)),
                ("mergeServerTime", Amf3Value::from_i64_auto(1_667_530_800)),
                ("emptyBag", Amf3Value::empty_lua_table()),
            ])
        }
        "user.getUser" => Amf3Value::anonymous_object(vec![
            ("uid", Amf3Value::Integer(52_592)),
            ("uname", Amf3Value::from_str("LocalGeneral")),
            ("level", Amf3Value::Integer(120)),
            ("vip", Amf3Value::Integer(10)),
            ("gold", Amf3Value::Integer(99_999)),
            ("silver", Amf3Value::from_i64_auto(2_500_000_000)),
            ("fight_force", Amf3Value::from_i64_auto(987_654_321)),
            ("heros", Amf3Value::empty_lua_table()),
        ]),
        _ => Amf3Value::anonymous_object(vec![
            ("method", Amf3Value::from_str(method)),
            (
                "echo",
                req.get_field("args")
                    .cloned()
                    .unwrap_or_else(Amf3Value::empty_lua_table),
            ),
            ("serverTime", Amf3Value::from_i64_auto(cfg.server_time_sec)),
        ]),
    };

    let resp = build_rpc_response(
        "ok",
        cb,
        ret,
        Some(session_token),
        Some(cfg.server_time_sec),
    );
    verify(&resp);
    Ok(Some(encode_server_single_frame(
        &resp,
        cfg.compress_responses,
    )?))
}
