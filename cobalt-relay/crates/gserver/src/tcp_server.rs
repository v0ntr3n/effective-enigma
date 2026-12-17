//! Multi-threaded TCP AMF3 / `LCPacket` game server listener for GServer (`vnsg2`).

use std::io::{self, Read};
use std::net::{Shutdown, SocketAddr, TcpListener, TcpStream, ToSocketAddrs};
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::{Arc, Mutex};
use std::thread::{self, JoinHandle};
use std::time::{Duration, Instant};

use bytes::BytesMut;
use gserver_protocol::{
    C2sFrameMode, C2sParserState, ClientRxDecoder, FrameError, ProtocolError, RpcRequest,
};

use crate::peer_tx::PeerTx;
use crate::world::{ConnectionSession, ServerWorld};

const MAX_TCP_LIFECYCLE_RECORDS: usize = 2_048;
const READ_POLL_SLICE: Duration = Duration::from_millis(50);
const PARTIAL_FRAME_IDLE_TIMEOUT: Duration = Duration::from_secs(30);
const WRITE_SOCKET_TIMEOUT: Duration = Duration::from_secs(30);
const IDLE_WORKER_REAP_TICKS: u32 = 200;

/// Deterministic shutdown classification for [`TcpGameServerHandle`] client connections.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum TcpShutdownReason {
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
        max: u32,
    },
    ProtocolRejected(String),
    InvalidRpcPayload,
    WriteError(io::ErrorKind),
    ReadError {
        kind: io::ErrorKind,
        buffered_bytes: usize,
    },
    ServerShutdown,
}

/// Per-connection lifecycle record captured by [`TcpGameServerHandle`].
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct TcpConnectionRecord {
    pub conn_id: u64,
    pub peer_addr: Option<SocketAddr>,
    pub connected_at_ms: u64,
    pub last_event_at_ms: u64,
    pub closed_at_ms: u64,
    pub rx_bytes_total: u64,
    pub frames_decoded: u64,
    pub responses_sent: u64,
    pub final_parser_state: C2sParserState,
    pub shutdown_reason: TcpShutdownReason,
}

/// Structured server-wide TCP connection telemetry for `gserver`.
pub struct TcpServerTelemetry {
    pub accepted_connections: AtomicU64,
    pub active_connections: AtomicU64,
    pub clean_truncated_disconnects: AtomicU64,
    pub rejected_oversized_frames: AtomicU64,
    pub rejected_protocol_frames: AtomicU64,
    started_at: Instant,
    records: Mutex<Vec<TcpConnectionRecord>>,
}

impl Default for TcpServerTelemetry {
    fn default() -> Self {
        Self::new()
    }
}

impl TcpServerTelemetry {
    pub fn new() -> Self {
        Self {
            accepted_connections: AtomicU64::new(0),
            active_connections: AtomicU64::new(0),
            clean_truncated_disconnects: AtomicU64::new(0),
            rejected_oversized_frames: AtomicU64::new(0),
            rejected_protocol_frames: AtomicU64::new(0),
            started_at: Instant::now(),
            records: Mutex::new(Vec::new()),
        }
    }

    pub fn elapsed_ms(&self, instant: Instant) -> u64 {
        instant
            .saturating_duration_since(self.started_at)
            .as_millis() as u64
    }

    pub fn connection_records(&self) -> Vec<TcpConnectionRecord> {
        let mut out = self.records.lock().map(|g| g.clone()).unwrap_or_default();
        out.sort_by_key(|r| r.conn_id);
        out
    }

    fn push_record(&self, rec: TcpConnectionRecord) {
        if let Ok(mut guard) = self.records.lock() {
            if guard.len() >= MAX_TCP_LIFECYCLE_RECORDS {
                let drop_n = MAX_TCP_LIFECYCLE_RECORDS / 4;
                guard.drain(..drop_n);
            }
            guard.push(rec);
        }
    }
}

fn reap_finished_workers(workers: &Mutex<Vec<JoinHandle<()>>>) -> usize {
    let Ok(mut list) = workers.lock() else {
        return 0;
    };
    let mut reaped = 0usize;
    let mut idx = 0;
    while idx < list.len() {
        if list[idx].is_finished() {
            let handle = list.swap_remove(idx);
            let _ = handle.join();
            reaped += 1;
        } else {
            idx += 1;
        }
    }
    reaped
}

/// Cooperative cancellation token for server acceptors, connection workers, and test guards.
#[derive(Clone, Debug, Default)]
pub struct ShutdownSignal {
    cancelled: Arc<AtomicBool>,
}

impl ShutdownSignal {
    pub fn new() -> Self {
        Self {
            cancelled: Arc::new(AtomicBool::new(false)),
        }
    }

    /// Marks this signal as cancelled. Returns `true` if this call performed the transition.
    pub fn cancel(&self) -> bool {
        !self.cancelled.swap(true, Ordering::SeqCst)
    }

    pub fn is_cancelled(&self) -> bool {
        self.cancelled.load(Ordering::SeqCst)
    }
}

/// Handle to a running TCP AMF3 game server listener.
pub struct TcpGameServerHandle {
    local_addr: SocketAddr,
    shutdown: ShutdownSignal,
    world: Arc<ServerWorld>,
    telemetry: Arc<TcpServerTelemetry>,
    accept_thread: Option<JoinHandle<()>>,
    workers: Arc<Mutex<Vec<JoinHandle<()>>>>,
}

impl TcpGameServerHandle {
    pub fn local_addr(&self) -> SocketAddr {
        self.local_addr
    }

    pub fn telemetry(&self) -> &Arc<TcpServerTelemetry> {
        &self.telemetry
    }

    pub fn shutdown_signal(&self) -> ShutdownSignal {
        self.shutdown.clone()
    }

    pub fn is_shutdown(&self) -> bool {
        self.shutdown.is_cancelled()
    }

    /// Joins and removes all completed client connection worker thread handles.
    pub fn prune_finished_workers(&self) -> usize {
        reap_finished_workers(&self.workers)
    }

    pub fn stop(&mut self) {
        if self.shutdown.cancel() {
            let _ = TcpStream::connect_timeout(&self.local_addr, Duration::from_millis(200));
        }
        if let Some(handle) = self.accept_thread.take() {
            let _ = handle.join();
        }
        let _ = self.world.drain_all_peers();
        if let Ok(mut guard) = self.workers.lock() {
            for worker in guard.drain(..) {
                let _ = worker.join();
            }
        }
    }
}

impl Drop for TcpGameServerHandle {
    fn drop(&mut self) {
        self.stop();
    }
}

/// RAII lifecycle guard for integration tests and embedded server instances.
///
/// Guarantees deterministic cancellation, live peer draining, connection worker joining,
/// tracked auxiliary task joining, and SQLite `FlushBarrier` completion on explicit
/// [`Self::shutdown`] or [`Drop`].
pub struct TestServerGuard {
    local_addr: SocketAddr,
    telemetry: Arc<TcpServerTelemetry>,
    handle: Option<TcpGameServerHandle>,
    world: Arc<ServerWorld>,
    shutdown: ShutdownSignal,
    extra_tasks: Mutex<Vec<JoinHandle<()>>>,
}

impl TestServerGuard {
    /// Spawns a TCP game server on `bind_addr` (e.g. `"127.0.0.1:0"`) wrapped in an RAII guard.
    pub fn spawn<A: ToSocketAddrs>(bind_addr: A, world: Arc<ServerWorld>) -> io::Result<Self> {
        let handle = spawn_tcp_game_server(bind_addr, Arc::clone(&world))?;
        Ok(Self::from_handle(handle, world))
    }

    /// Wraps an already-spawned [`TcpGameServerHandle`] and [`ServerWorld`] in an RAII guard.
    pub fn from_handle(handle: TcpGameServerHandle, world: Arc<ServerWorld>) -> Self {
        let local_addr = handle.local_addr();
        let telemetry = Arc::clone(handle.telemetry());
        let shutdown = handle.shutdown_signal();
        Self {
            local_addr,
            telemetry,
            handle: Some(handle),
            world,
            shutdown,
            extra_tasks: Mutex::new(Vec::new()),
        }
    }

    pub fn local_addr(&self) -> SocketAddr {
        self.local_addr
    }

    pub fn world(&self) -> &Arc<ServerWorld> {
        &self.world
    }

    pub fn telemetry(&self) -> &Arc<TcpServerTelemetry> {
        &self.telemetry
    }

    pub fn shutdown_signal(&self) -> ShutdownSignal {
        self.shutdown.clone()
    }

    /// Registers an auxiliary background thread handle so it is joined deterministically on drop.
    pub fn track_task(&self, handle: JoinHandle<()>) {
        if let Ok(mut guard) = self.extra_tasks.lock() {
            guard.push(handle);
        } else {
            let _ = handle.join();
        }
    }

    fn shutdown_in_place(&mut self) {
        self.shutdown.cancel();
        if let Some(mut handle) = self.handle.take() {
            handle.stop();
        }
        let _ = self.world.drain_all_peers();
        if let Ok(mut guard) = self.extra_tasks.lock() {
            for task in guard.drain(..) {
                let _ = task.join();
            }
        }
        let _ = self.world.flush_barrier();
    }

    /// Deterministically cancels, drains, joins all workers/tasks, and flushes SQLite state.
    pub fn shutdown(mut self) {
        self.shutdown_in_place();
    }
}

impl Drop for TestServerGuard {
    fn drop(&mut self) {
        self.shutdown_in_place();
    }
}

/// Spawns the multi-threaded TCP game server accepting `LCPacket` (24B) & raw (4B) AMF3 streams.
pub fn spawn_tcp_game_server<A: ToSocketAddrs>(
    bind_addr: A,
    world: Arc<ServerWorld>,
) -> io::Result<TcpGameServerHandle> {
    let listener = TcpListener::bind(bind_addr)?;
    let local_addr = listener.local_addr()?;
    world.set_tcp_port(local_addr.port());
    listener.set_nonblocking(true)?;

    let shutdown = ShutdownSignal::new();
    let shutdown_flag = shutdown.clone();
    let world_handle = Arc::clone(&world);
    let telemetry = Arc::new(TcpServerTelemetry::new());
    let telemetry_accept = Arc::clone(&telemetry);
    let workers: Arc<Mutex<Vec<JoinHandle<()>>>> = Arc::new(Mutex::new(Vec::new()));
    let workers_accept = Arc::clone(&workers);

    let accept_thread = thread::Builder::new()
        .name("gserver-tcp-accept".into())
        .spawn(move || {
            let mut conn_seq = 0u64;
            let mut idle_ticks = 0u32;
            while !shutdown_flag.is_cancelled() {
                match listener.accept() {
                    Ok((stream, peer)) => {
                        if shutdown_flag.is_cancelled() {
                            let _ = stream.shutdown(Shutdown::Both);
                            break;
                        }
                        const MAX_ACTIVE_CONNECTIONS: u64 = 4_096;
                        if telemetry_accept.active_connections.load(Ordering::Acquire)
                            >= MAX_ACTIVE_CONNECTIONS
                        {
                            let _ = stream.shutdown(Shutdown::Both);
                            continue;
                        }
                        idle_ticks = 0;
                        conn_seq += 1;
                        telemetry_accept
                            .accepted_connections
                            .fetch_add(1, Ordering::AcqRel);
                        telemetry_accept
                            .active_connections
                            .fetch_add(1, Ordering::AcqRel);

                        // Explicitly clear Winsock2 `FIONBIO` inherited from `listener.set_nonblocking(true)`.
                        let _ = stream.set_nonblocking(false);
                        let _ = stream.set_nodelay(true);
                        let _ = stream.set_read_timeout(Some(READ_POLL_SLICE));
                        let _ = stream.set_write_timeout(Some(WRITE_SOCKET_TIMEOUT));

                        let world_clone = Arc::clone(&world);
                        let conn_shutdown = shutdown_flag.clone();
                        let tel_clone = Arc::clone(&telemetry_accept);
                        if let Ok(worker) = thread::Builder::new()
                            .name(format!("gserver-tcp-conn-{conn_seq}"))
                            .spawn(move || {
                                handle_client_connection(
                                    stream,
                                    Some(peer),
                                    conn_seq,
                                    world_clone,
                                    conn_shutdown,
                                    &tel_clone,
                                );
                                tel_clone.active_connections.fetch_sub(1, Ordering::AcqRel);
                            })
                        {
                            let _ = reap_finished_workers(&workers_accept);
                            if let Ok(mut list) = workers_accept.lock() {
                                list.push(worker);
                            }
                        } else {
                            telemetry_accept
                                .active_connections
                                .fetch_sub(1, Ordering::AcqRel);
                        }
                    }
                    Err(ref e) if e.kind() == io::ErrorKind::WouldBlock => {
                        idle_ticks = idle_ticks.wrapping_add(1);
                        if idle_ticks >= IDLE_WORKER_REAP_TICKS {
                            idle_ticks = 0;
                            let _ = reap_finished_workers(&workers_accept);
                        }
                        thread::sleep(Duration::from_millis(5));
                    }
                    Err(_) => {
                        if shutdown_flag.is_cancelled() {
                            break;
                        }
                        thread::sleep(Duration::from_millis(20));
                    }
                }
            }
        })?;

    Ok(TcpGameServerHandle {
        local_addr,
        shutdown,
        world: world_handle,
        telemetry,
        accept_thread: Some(accept_thread),
        workers,
    })
}

fn handle_client_connection(
    mut reader: TcpStream,
    peer_addr: Option<SocketAddr>,
    conn_id: u64,
    world: Arc<ServerWorld>,
    shutdown: ShutdownSignal,
    telemetry: &TcpServerTelemetry,
) {
    let connected_at = Instant::now();
    let mut last_rx_at = connected_at;
    let mut last_event_at = connected_at;

    let Ok(writer_stream) = reader.try_clone() else {
        return;
    };
    let Ok(peer_tx) = PeerTx::spawn(conn_id, writer_stream) else {
        return;
    };
    let mut rx = ClientRxDecoder::new(C2sFrameMode::Auto);
    let mut session = ConnectionSession::default();
    let mut buf = [0u8; 8192];
    let mut tx_scratch = BytesMut::with_capacity(4096);

    let mut rx_bytes_total = 0u64;
    let mut frames_decoded = 0u64;
    let mut responses_sent = 0u64;
    let mut truncated_disconnect = false;
    let mut oversized_disconnect = false;
    let mut protocol_rejected = false;

    let shutdown_reason = 'conn_loop: loop {
        if shutdown.is_cancelled() {
            break TcpShutdownReason::ServerShutdown;
        }
        match reader.read(&mut buf) {
            Ok(0) => {
                let buffered_bytes = rx.buffered_len();
                if buffered_bytes > 0 {
                    truncated_disconnect = true;
                    break TcpShutdownReason::TruncatedFrameEof { buffered_bytes };
                }
                break TcpShutdownReason::CleanClientEof;
            }
            Ok(n) => {
                let now = Instant::now();
                last_rx_at = now;
                last_event_at = now;
                rx_bytes_total += n as u64;
                rx.feed(&buf[..n]);

                loop {
                    match rx.next_frame() {
                        Ok(Some(frame)) => {
                            frames_decoded += 1;
                            let req = match RpcRequest::from_amf3_bytes(&frame.amf3_payload) {
                                Ok(r) => r,
                                Err(decode_err) => {
                                    telemetry
                                        .rejected_protocol_frames
                                        .fetch_add(1, Ordering::Release);
                                    eprintln!(
                                        "[gserver-tcp] conn={conn_id} peer={peer_addr:?}: skipping malformed AMF3 RPC payload ({}B): {decode_err}",
                                        frame.amf3_payload.len()
                                    );
                                    if let Ok((raw_val, _)) =
                                        gserver_protocol::amf3::decode(&frame.amf3_payload)
                                    {
                                        if let Some(cb) = raw_val
                                            .get_field("callback")
                                            .and_then(|c| c.get_field("callbackName"))
                                            .and_then(gserver_protocol::Value::as_str)
                                        {
                                            let err_env =
                                                gserver_protocol::S2cEnvelope::error_response(
                                                    cb,
                                                    "invalid_rpc_payload",
                                                );
                                            if let Ok(frame) = world
                                                .encode_envelopes_coalesced_into(
                                                    &[err_env],
                                                    &mut tx_scratch,
                                                )
                                            {
                                                let _ = peer_tx.try_send(frame);
                                                responses_sent += 1;
                                            }
                                        }
                                    }
                                    continue;
                                }
                            };
                            let was_logged_in = session.logged_in_uid;
                            let handled = world.handle_rpc(&mut session, &req);

                            if session.logged_in_uid != was_logged_in {
                                if let Some(old_uid) = was_logged_in {
                                    world.unbind_peer_stream(old_uid, &peer_tx);
                                }
                                if let Some(uid) = session.logged_in_uid {
                                    world.bind_peer_stream(uid, Arc::clone(&peer_tx));
                                }
                            }

                            if !handled.caller_envelopes.is_empty() {
                                let send_res = world
                                    .encode_envelopes_coalesced_into(
                                        &handled.caller_envelopes,
                                        &mut tx_scratch,
                                    )
                                    .and_then(|bytes| peer_tx.try_send(bytes));
                                match send_res {
                                    Ok(()) => {
                                        responses_sent += handled.caller_envelopes.len() as u64;
                                        last_event_at = Instant::now();
                                    }
                                    Err(err) => {
                                        world.broadcast_peer_pushes(handled.peer_envelopes);
                                        break 'conn_loop TcpShutdownReason::WriteError(err.kind());
                                    }
                                }
                            }
                            world.broadcast_peer_pushes(handled.peer_envelopes);
                        }
                        Ok(None) => break,
                        Err(ProtocolError::Frame(FrameError::BodyTooLarge {
                            body_len,
                            max_body_len,
                        })) => {
                            oversized_disconnect = true;
                            break 'conn_loop TcpShutdownReason::OversizedFrame {
                                declared: body_len,
                                max: max_body_len,
                            };
                        }
                        Err(err) => {
                            protocol_rejected = true;
                            break 'conn_loop TcpShutdownReason::ProtocolRejected(err.to_string());
                        }
                    }
                }
            }
            Err(ref e) if e.kind() == io::ErrorKind::Interrupted => continue,
            Err(ref e)
                if e.kind() == io::ErrorKind::WouldBlock || e.kind() == io::ErrorKind::TimedOut =>
            {
                if shutdown.is_cancelled() {
                    break TcpShutdownReason::ServerShutdown;
                }
                let buffered_bytes = rx.buffered_len();
                let idle = last_rx_at.elapsed();
                if buffered_bytes > 0 {
                    if idle >= PARTIAL_FRAME_IDLE_TIMEOUT {
                        truncated_disconnect = true;
                        break TcpShutdownReason::IdleTimeoutTruncatedFrame {
                            buffered_bytes,
                            idle_ms: idle.as_millis() as u64,
                        };
                    }
                } else if idle >= Duration::from_secs(300) {
                    break TcpShutdownReason::IdleTimeoutTruncatedFrame {
                        buffered_bytes: 0,
                        idle_ms: idle.as_millis() as u64,
                    };
                }
                continue;
            }
            Err(e) => {
                let buffered_bytes = rx.buffered_len();
                if buffered_bytes > 0 {
                    truncated_disconnect = true;
                }
                break TcpShutdownReason::ReadError {
                    kind: e.kind(),
                    buffered_bytes,
                };
            }
        }
    };

    world.on_disconnect(&session, &peer_tx);
    peer_tx.close_and_join();
    let _ = reader.shutdown(Shutdown::Write);

    let closed_at = Instant::now();
    telemetry.push_record(TcpConnectionRecord {
        conn_id,
        peer_addr,
        connected_at_ms: telemetry.elapsed_ms(connected_at),
        last_event_at_ms: telemetry.elapsed_ms(last_event_at),
        closed_at_ms: telemetry.elapsed_ms(closed_at),
        rx_bytes_total,
        frames_decoded,
        responses_sent,
        final_parser_state: rx.parser_state(),
        shutdown_reason,
    });

    if truncated_disconnect {
        telemetry
            .clean_truncated_disconnects
            .fetch_add(1, Ordering::Release);
    }
    if oversized_disconnect {
        telemetry
            .rejected_oversized_frames
            .fetch_add(1, Ordering::Release);
    }
    if protocol_rejected {
        telemetry
            .rejected_protocol_frames
            .fetch_add(1, Ordering::Release);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::config::{DaemonConfig, DEFAULT_DETERMINISTIC_NOW_TS};
    use gserver_http::{MapiService, ServerConfig as HttpMapiConfig};

    #[test]
    fn shutdown_signal_transitions_once_across_clones() {
        let sig = ShutdownSignal::new();
        let clone = sig.clone();
        assert!(!sig.is_cancelled());
        assert!(!clone.is_cancelled());
        assert!(sig.cancel());
        assert!(!sig.cancel());
        assert!(clone.is_cancelled());
    }

    #[test]
    fn test_server_guard_drains_connections_and_joins_tracked_tasks_on_drop() {
        let dir = std::env::temp_dir().join(format!(
            "gserver_tcp_guard_test_{}_{}",
            std::process::id(),
            std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .map(|d| d.as_nanos())
                .unwrap_or(0)
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let cfg = DaemonConfig::for_test(dir.clone(), DEFAULT_DETERMINISTIC_NOW_TS);
        let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
        let world = ServerWorld::open(cfg, mapi).expect("open world");

        let aux_done = Arc::new(AtomicBool::new(false));
        let telemetry = {
            let guard = TestServerGuard::spawn("127.0.0.1:0", Arc::clone(&world))
                .expect("spawn guarded tcp server");
            let addr = guard.local_addr();
            let _client = TcpStream::connect(addr).expect("connect test client");

            let sig = guard.shutdown_signal();
            let done_flag = Arc::clone(&aux_done);
            let aux = thread::spawn(move || {
                while !sig.is_cancelled() {
                    thread::sleep(Duration::from_millis(5));
                }
                done_flag.store(true, Ordering::SeqCst);
            });
            guard.track_task(aux);
            Arc::clone(guard.telemetry())
        };

        assert!(
            aux_done.load(Ordering::SeqCst),
            "TestServerGuard drop must cancel and join tracked background tasks"
        );
        assert_eq!(
            telemetry.active_connections.load(Ordering::Acquire),
            0,
            "all active TCP connection workers must be drained and joined on drop"
        );
        assert_eq!(world.active_peer_stream_count(), 0);
        drop(world);
        let _ = std::fs::remove_dir_all(&dir);
    }
}
