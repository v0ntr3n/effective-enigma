//! Bounded per-peer TCP outbound queue with slow-client eviction.
//!
//! Isolates broadcast & response producers from stalled peer sockets: each connection has a
//! dedicated writer thread fed by a bounded `mpsc::SyncSender` (`PEER_TX_MAX_FRAMES` /
//! `PEER_TX_MAX_QUEUED_BYTES`). If a peer stops reading and saturates its budget, the socket is
//! shut down immediately so server RAM remains bounded and healthy peers never stall.

use std::io::{self, Write};
use std::net::{Shutdown, TcpStream};
use std::sync::atomic::{AtomicBool, AtomicUsize, Ordering};
use std::sync::mpsc::{self, SyncSender, TrySendError};
use std::sync::{Arc, Mutex};
use std::thread::{self, JoinHandle};

use bytes::Bytes;

pub const PEER_TX_MAX_FRAMES: usize = 256;
pub const PEER_TX_MAX_QUEUED_BYTES: usize = 4 * 1024 * 1024;

enum PeerTxMsg {
    Frame(Bytes),
    Close,
}

/// Non-blocking bounded outbound channel for a single TCP client connection.
pub struct PeerTx {
    tx: SyncSender<PeerTxMsg>,
    queued_bytes: Arc<AtomicUsize>,
    closed: Arc<AtomicBool>,
    shutdown_stream: TcpStream,
    writer_handle: Mutex<Option<JoinHandle<()>>>,
}

impl PeerTx {
    pub fn spawn(conn_id: u64, stream: TcpStream) -> io::Result<Arc<Self>> {
        Self::spawn_with_limits(
            conn_id,
            stream,
            PEER_TX_MAX_FRAMES,
            PEER_TX_MAX_QUEUED_BYTES,
        )
    }

    pub fn spawn_with_limits(
        conn_id: u64,
        mut stream: TcpStream,
        max_frames: usize,
        max_queued_bytes: usize,
    ) -> io::Result<Arc<Self>> {
        let shutdown_stream = stream.try_clone()?;
        let (tx, rx) = mpsc::sync_channel::<PeerTxMsg>(max_frames.max(1));
        let queued_bytes = Arc::new(AtomicUsize::new(0));
        let closed = Arc::new(AtomicBool::new(false));

        let q_bytes_writer = Arc::clone(&queued_bytes);
        let closed_writer = Arc::clone(&closed);
        let max_bytes_guard = max_queued_bytes.max(1);
        let _ = max_bytes_guard;

        let handle = thread::Builder::new()
            .name(format!("gserver-tcp-tx-{conn_id}"))
            .spawn(move || {
                while let Ok(first) = rx.recv() {
                    match first {
                        PeerTxMsg::Close => break,
                        PeerTxMsg::Frame(bytes) => {
                            if write_frame(&mut stream, &bytes, &q_bytes_writer).is_err() {
                                closed_writer.store(true, Ordering::Release);
                                let _ = stream.shutdown(Shutdown::Both);
                                break;
                            }
                            let mut drained_close = false;
                            let mut failed = false;
                            while let Ok(next) = rx.try_recv() {
                                match next {
                                    PeerTxMsg::Close => {
                                        drained_close = true;
                                        break;
                                    }
                                    PeerTxMsg::Frame(more) => {
                                        if write_frame(&mut stream, &more, &q_bytes_writer).is_err()
                                        {
                                            failed = true;
                                            break;
                                        }
                                    }
                                }
                            }
                            if failed || stream.flush().is_err() {
                                closed_writer.store(true, Ordering::Release);
                                let _ = stream.shutdown(Shutdown::Both);
                                break;
                            }
                            if drained_close {
                                break;
                            }
                        }
                    }
                }
                closed_writer.store(true, Ordering::Release);
                // Drain remaining bytes accounting if closed abruptly.
                while let Ok(msg) = rx.try_recv() {
                    if let PeerTxMsg::Frame(b) = msg {
                        q_bytes_writer.fetch_sub(b.len(), Ordering::AcqRel);
                    }
                }
            })?;

        Ok(Arc::new(Self {
            tx,
            queued_bytes,
            closed,
            shutdown_stream,
            writer_handle: Mutex::new(Some(handle)),
        }))
    }

    pub fn is_closed(&self) -> bool {
        self.closed.load(Ordering::Acquire)
    }

    pub fn queued_bytes(&self) -> usize {
        self.queued_bytes.load(Ordering::Acquire)
    }

    /// Enqueues a pre-encoded wire frame without blocking; disconnects slow peers on saturation.
    pub fn try_send(&self, frame: Bytes) -> io::Result<()> {
        self.try_send_with_byte_cap(frame, PEER_TX_MAX_QUEUED_BYTES)
    }

    pub fn try_send_with_byte_cap(&self, frame: Bytes, max_queued_bytes: usize) -> io::Result<()> {
        if frame.is_empty() {
            return Ok(());
        }
        if self.is_closed() {
            return Err(io::Error::new(
                io::ErrorKind::BrokenPipe,
                "peer outbound writer closed",
            ));
        }
        let len = frame.len();
        let prev = self.queued_bytes.fetch_add(len, Ordering::AcqRel);
        if prev.saturating_add(len) > max_queued_bytes {
            self.queued_bytes.fetch_sub(len, Ordering::AcqRel);
            self.abort_slow_peer();
            return Err(io::Error::new(
                io::ErrorKind::WouldBlock,
                "slow peer outbound byte budget exceeded",
            ));
        }
        match self.tx.try_send(PeerTxMsg::Frame(frame)) {
            Ok(()) => Ok(()),
            Err(TrySendError::Full(_)) => {
                self.queued_bytes.fetch_sub(len, Ordering::AcqRel);
                self.abort_slow_peer();
                Err(io::Error::new(
                    io::ErrorKind::WouldBlock,
                    "slow peer outbound frame queue full",
                ))
            }
            Err(TrySendError::Disconnected(_)) => {
                self.queued_bytes.fetch_sub(len, Ordering::AcqRel);
                self.closed.store(true, Ordering::Release);
                Err(io::Error::new(
                    io::ErrorKind::BrokenPipe,
                    "peer outbound writer disconnected",
                ))
            }
        }
    }

    pub fn abort_slow_peer(&self) {
        self.closed.store(true, Ordering::Release);
        let _ = self.shutdown_stream.shutdown(Shutdown::Both);
        let _ = self.tx.try_send(PeerTxMsg::Close);
    }

    /// Flushes remaining queued frames (if peer is healthy) and joins the writer thread.
    pub fn close_and_join(&self) {
        let was_closed = self.closed.swap(true, Ordering::AcqRel);
        if was_closed {
            let _ = self.shutdown_stream.shutdown(Shutdown::Both);
            let _ = self.tx.try_send(PeerTxMsg::Close);
        } else if self.tx.try_send(PeerTxMsg::Close).is_err() {
            let _ = self.shutdown_stream.shutdown(Shutdown::Both);
        }
        if let Ok(mut guard) = self.writer_handle.lock() {
            if let Some(handle) = guard.take() {
                let _ = handle.join();
            }
        }
    }
}

fn write_frame(
    stream: &mut TcpStream,
    bytes: &Bytes,
    queued_bytes: &AtomicUsize,
) -> io::Result<()> {
    let res = stream.write_all(bytes);
    queued_bytes.fetch_sub(bytes.len(), Ordering::AcqRel);
    res
}

impl Drop for PeerTx {
    fn drop(&mut self) {
        self.close_and_join();
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::net::TcpListener;
    use std::time::{Duration, Instant};

    #[test]
    fn slow_peer_saturates_bounded_queue_without_blocking_and_disconnects() {
        let listener = TcpListener::bind("127.0.0.1:0").expect("bind loopback");
        let addr = listener.local_addr().expect("local addr");
        let _stalled_client = TcpStream::connect(addr).expect("connect slow peer");
        let (server_side, _) = listener.accept().expect("accept slow peer");
        let _ = server_side.set_write_timeout(Some(Duration::from_secs(5)));

        let peer_tx = PeerTx::spawn_with_limits(99, server_side, 8, 64 * 1024).expect("spawn");
        let chunk = Bytes::from(vec![0xABu8; 32 * 1024]);

        let started = Instant::now();
        let mut rejected = false;
        for _ in 0..128 {
            if peer_tx
                .try_send_with_byte_cap(chunk.clone(), 64 * 1024)
                .is_err()
            {
                rejected = true;
                break;
            }
        }
        assert!(
            rejected,
            "slow peer must be rejected once outbound byte/frame budget saturates"
        );
        assert!(
            started.elapsed() < Duration::from_secs(1),
            "bounded try_send must never block caller thread on slow peer"
        );
        assert!(peer_tx.is_closed());
        assert!(peer_tx.queued_bytes() <= 64 * 1024);
        peer_tx.close_and_join();
    }
}
