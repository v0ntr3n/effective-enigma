//! Live TCP peer stream registry, coalesced AMF3 frame encoding & non-blocking peer push fanout.

use std::io::{self, Write};
use std::net::TcpStream;
use std::sync::{Arc, Mutex};

use bytes::{Bytes, BytesMut};
use gserver_gameplay::protocol::PushPacket;
use gserver_gameplay::state_sync::dto_to_amf3;
use gserver_protocol::S2cEnvelope;

use crate::peer_tx::PeerTx;

use super::{ConnectionSession, ServerWorld};

impl ServerWorld {
    pub fn bind_peer_stream(&self, uid: u64, writer: Arc<PeerTx>) {
        let mut peers = self.peers.write();
        let list = peers.entry(uid).or_default();
        if !list.iter().any(|existing| Arc::ptr_eq(existing, &writer)) {
            list.push(writer);
        }
    }

    fn detach_peer_writer(&self, uid: u64, writer: &Arc<PeerTx>) -> (bool, usize) {
        let mut peers = self.peers.write();
        let mut removed = false;
        let mut remaining = 0usize;
        if let Some(list) = peers.get_mut(&uid) {
            let before = list.len();
            list.retain(|cur| !Arc::ptr_eq(cur, writer));
            removed = list.len() != before;
            remaining = list.len();
            if list.is_empty() {
                peers.remove(&uid);
            }
        }
        (removed, remaining)
    }

    /// Removes a specific TCP sender from `peers[uid]` when a connection re-authenticates or
    /// leaves its previous `logged_in_uid`, leaving town cleanly if no sockets remain for `uid`.
    pub fn unbind_peer_stream(&self, uid: u64, writer: &Arc<PeerTx>) {
        let (removed, remaining) = self.detach_peer_writer(uid, writer);
        if !removed || remaining > 0 {
            return;
        }
        let now_ts = Self::now_unix_secs();
        let bcasts = {
            let mut guard = self.inner.lock();
            guard.gameplay.town.leave_town(uid, now_ts).1
        };
        let pending_bcasts: Vec<(Vec<Arc<PeerTx>>, PushPacket)> = {
            let peers = self.peers.read();
            bcasts
                .into_iter()
                .filter_map(|(target_uid, pkt)| {
                    peers
                        .get(&target_uid)
                        .filter(|s| !s.is_empty())
                        .map(|streams| (streams.clone(), pkt))
                })
                .collect()
        };
        self.deliver_push_packets(pending_bcasts);
        let _ = self.db_flush.flush_sync();
    }

    /// Removes only the disconnected sender from `peers`, leaving other active sockets (such as
    /// the main socket when a `RoyalCity` secondary socket closes) connected cleanly.
    pub fn on_disconnect(&self, session: &ConnectionSession, writer: &Arc<PeerTx>) {
        if session.session_token.is_empty() && session.logged_in_uid.is_none() {
            return;
        }
        let peer_detached = session
            .logged_in_uid
            .map(|uid| (uid, self.detach_peer_writer(uid, writer)));
        let now_ts = Self::now_unix_secs();
        let bcasts = {
            let mut guard = self.inner.lock();
            if !session.session_token.is_empty() {
                if let Some(vh) = guard.session_login_hashes.remove(&session.session_token) {
                    if let Some(entry) = guard.reconnect_tickets.get_mut(&vh) {
                        entry.active_conns = entry.active_conns.saturating_sub(1);
                    }
                }
            }
            let Some((uid, (removed, remaining))) = peer_detached else {
                return;
            };
            if !removed {
                return;
            }
            let should_leave_town = remaining == 0
                || (session.is_royal_city && guard.gameplay.town.is_in_royal_city(uid));
            if !should_leave_town {
                return;
            }
            guard.gameplay.town.leave_town(uid, now_ts).1
        };
        let pending_bcasts: Vec<(Vec<Arc<PeerTx>>, PushPacket)> = {
            let peers = self.peers.read();
            bcasts
                .into_iter()
                .filter_map(|(target_uid, pkt)| {
                    peers
                        .get(&target_uid)
                        .filter(|s| !s.is_empty())
                        .map(|streams| (streams.clone(), pkt))
                })
                .collect()
        };
        self.deliver_push_packets(pending_bcasts);
        if let Some((_, (_, 0))) = peer_detached {
            let _ = self.db_flush.flush_sync();
        }
    }

    /// Serializes an [`S2cEnvelope`] into AMF3 once and frames it into an 8-byte S2C wire packet.
    pub fn encode_framed_envelope(&self, env: &S2cEnvelope) -> Result<Vec<u8>, String> {
        let raw = env.to_amf3_bytes().map_err(|e| e.to_string())?;
        let compress = raw.len() >= self.config.compress_s2c_threshold;
        self.tx_encoder
            .encode_single(&raw, compress)
            .map_err(|e| e.to_string())
    }

    fn write_raw_frame_io(
        &self,
        stream_arc: &Arc<Mutex<TcpStream>>,
        bytes: &[u8],
    ) -> io::Result<()> {
        let mut guard = stream_arc
            .lock()
            .map_err(|_| io::Error::other("poisoned TCP stream mutex"))?;
        guard.write_all(bytes)?;
        guard.flush()
    }

    /// Writes pre-encoded 8-byte framed S2C bytes directly to a client socket.
    pub fn write_raw_frame(
        &self,
        stream_arc: &Arc<Mutex<TcpStream>>,
        bytes: &[u8],
    ) -> Result<(), String> {
        self.write_raw_frame_io(stream_arc, bytes)
            .map_err(|e| e.to_string())
    }

    /// Writes a single S2C 8-byte framed envelope to a client socket, auto-compressing large payloads.
    pub fn write_envelope(
        &self,
        stream_arc: &Arc<Mutex<TcpStream>>,
        env: &S2cEnvelope,
    ) -> io::Result<()> {
        let bytes = self
            .encode_framed_envelope(env)
            .map_err(|e| io::Error::new(io::ErrorKind::InvalidData, e))?;
        self.write_raw_frame_io(stream_arc, &bytes)
    }

    /// Encodes all caller S2C envelopes into a single contiguous buffer and flushes in one syscall.
    pub fn write_envelopes_coalesced(
        &self,
        stream_arc: &Arc<Mutex<TcpStream>>,
        envs: &[S2cEnvelope],
    ) -> io::Result<usize> {
        if envs.is_empty() {
            return Ok(0);
        }
        if envs.len() == 1 {
            self.write_envelope(stream_arc, &envs[0])?;
            return Ok(1);
        }
        let mut coalesced = Vec::with_capacity(envs.len() * 128);
        for env in envs {
            let frame = self
                .encode_framed_envelope(env)
                .map_err(|e| io::Error::new(io::ErrorKind::InvalidData, e))?;
            coalesced.extend_from_slice(&frame);
        }
        self.write_raw_frame_io(stream_arc, &coalesced)?;
        Ok(envs.len())
    }

    /// Encodes all caller S2C envelopes into a reusable `BytesMut` scratch buffer and freezes it
    /// into a contiguous `Bytes` slice for zero-copy handoff to [`PeerTx`].
    pub fn encode_envelopes_coalesced_into(
        &self,
        envs: &[S2cEnvelope],
        scratch: &mut BytesMut,
    ) -> io::Result<Bytes> {
        scratch.clear();
        for env in envs {
            let raw = env
                .to_amf3_bytes()
                .map_err(|e| io::Error::new(io::ErrorKind::InvalidData, e.to_string()))?;
            let compress = raw.len() >= self.config.compress_s2c_threshold;
            if !compress {
                let len_u32 = u32::try_from(raw.len()).map_err(|_| {
                    io::Error::new(io::ErrorKind::InvalidData, "S2C payload length overflow")
                })?;
                scratch.reserve(8 + raw.len());
                scratch.extend_from_slice(&len_u32.to_be_bytes());
                scratch.extend_from_slice(&[0u8, 0u8, 0u8, 0u8]);
                scratch.extend_from_slice(&raw);
            } else {
                let frame = self
                    .tx_encoder
                    .encode_single(&raw, true)
                    .map_err(|e| io::Error::new(io::ErrorKind::InvalidData, e.to_string()))?;
                scratch.extend_from_slice(&frame);
            }
        }
        Ok(scratch.split().freeze())
    }

    fn evict_dead_peer_streams(&self, dead: &[Arc<PeerTx>]) {
        if dead.is_empty() {
            return;
        }
        let mut peers = self.peers.write();
        peers.retain(|_, list| {
            list.retain(|s| !dead.iter().any(|d| Arc::ptr_eq(s, d)));
            !list.is_empty()
        });
    }

    fn deliver_push_packets(&self, deliveries: Vec<(Vec<Arc<PeerTx>>, PushPacket)>) {
        if deliveries.is_empty() {
            return;
        }
        let envelopes = deliveries
            .into_iter()
            .map(|(streams, pkt)| {
                let env = S2cEnvelope::push(pkt.callback_name, dto_to_amf3(&pkt.ret, true))
                    .with_time(pkt.time as i64);
                (streams, env)
            })
            .collect();
        self.deliver_encoded_envelopes(envelopes);
    }

    fn deliver_encoded_envelopes(&self, deliveries: Vec<(Vec<Arc<PeerTx>>, S2cEnvelope)>) {
        let mut encoded_cache: Vec<(S2cEnvelope, Bytes)> = Vec::new();
        let mut dead_peers: Vec<Arc<PeerTx>> = Vec::new();
        for (peers, env) in deliveries {
            let payload: Bytes = if let Some((_, bytes)) = encoded_cache
                .iter()
                .find(|(cached_env, _)| *cached_env == env)
            {
                bytes.clone()
            } else {
                let Ok(raw) = self.encode_framed_envelope(&env) else {
                    continue;
                };
                let frozen = Bytes::from(raw);
                encoded_cache.push((env, frozen.clone()));
                frozen
            };
            for peer_tx in peers {
                if peer_tx.try_send(payload.clone()).is_err() {
                    dead_peers.push(peer_tx);
                }
            }
        }
        self.evict_dead_peer_streams(&dead_peers);
    }

    /// Returns the total number of live outbound [`PeerTx`] streams registered across all players.
    pub fn active_peer_stream_count(&self) -> usize {
        self.peers.read().values().map(Vec::len).sum()
    }

    /// Deterministically detaches, closes, and joins every active outbound [`PeerTx`] writer
    /// thread without holding `self.peers` across socket shutdown or thread joins.
    pub fn drain_all_peers(&self) -> usize {
        let drained = {
            let mut peers = self.peers.write();
            std::mem::take(&mut *peers)
        };
        let streams: Vec<Arc<PeerTx>> = drained.into_values().flatten().collect();
        let count = streams.len();
        for peer_tx in &streams {
            peer_tx.abort_slow_peer();
        }
        for peer_tx in streams {
            peer_tx.close_and_join();
        }
        count
    }

    /// Delivers queued peer pushes across active TCP connections, encoding each distinct envelope once
    /// and enqueueing non-blockingly into each peer's bounded [`PeerTx`] without acquiring `self.inner`.
    pub fn broadcast_peer_pushes(&self, peer_envelopes: Vec<(u64, S2cEnvelope)>) {
        if peer_envelopes.is_empty() {
            return;
        }
        let deliveries: Vec<(Vec<Arc<PeerTx>>, S2cEnvelope)> = {
            let peers = self.peers.read();
            peer_envelopes
                .into_iter()
                .filter_map(|(target_uid, env)| {
                    peers
                        .get(&target_uid)
                        .filter(|s| !s.is_empty())
                        .map(|streams| (streams.clone(), env))
                })
                .collect()
        };
        self.deliver_encoded_envelopes(deliveries);
    }
}
