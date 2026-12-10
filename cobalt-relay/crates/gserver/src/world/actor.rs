//! Sharded Actor-per-Player RPC router with monotonic `(session_epoch, seq_id)` replay dedupe (#12, #13).
//!
//! Each online [`PlayerRealmKey`] `(uid, is_tm)` owns a dedicated Tokio actor task fed by a bounded
//! `mpsc` mailbox (`MAILBOX_CAPACITY = 256`). Routing hashes the key across `ACTOR_SHARDS = 64`
//! independent `parking_lot::RwLock` shards so concurrent players never contend on a single map lock,
//! and no lock is ever held across an `.await` point (`clippy::await_holding_lock = "deny"`).

use std::collections::{HashMap, VecDeque};
use std::sync::Arc;

use gserver_gameplay::state_sync::PlayerRealmKey;
use parking_lot::RwLock as FastRwLock;
use tokio::runtime::{Builder, Runtime};
use tokio::sync::{mpsc, oneshot};

use super::HandledRpc;

const ACTOR_SHARDS: usize = 64;
const MAILBOX_CAPACITY: usize = 256;
const MAX_REPLAY_DEDUPE_CACHE: usize = 64;

type ActorWorkFn = Box<dyn FnOnce() -> HandledRpc + Send + 'static>;

struct ActorCommand {
    epoch_seq: Option<(u64, u64)>,
    work: ActorWorkFn,
    reply_tx: oneshot::Sender<HandledRpc>,
}

struct ActorReplayCache {
    highest_epoch: u64,
    order: VecDeque<(u64, u64)>,
    entries: HashMap<(u64, u64), HandledRpc>,
}

impl ActorReplayCache {
    fn new() -> Self {
        Self {
            highest_epoch: 0,
            order: VecDeque::with_capacity(MAX_REPLAY_DEDUPE_CACHE),
            entries: HashMap::with_capacity(MAX_REPLAY_DEDUPE_CACHE),
        }
    }

    fn lookup(&self, epoch: u64, seq: u64) -> Option<HandledRpc> {
        self.entries.get(&(epoch, seq)).cloned()
    }

    fn record(&mut self, epoch: u64, seq: u64, reply: &HandledRpc) {
        if epoch > self.highest_epoch {
            self.highest_epoch = epoch;
            self.order.clear();
            self.entries.clear();
        } else if epoch < self.highest_epoch {
            return;
        }
        let key = (epoch, seq);
        if self.entries.contains_key(&key) {
            return;
        }
        if self.order.len() >= MAX_REPLAY_DEDUPE_CACHE {
            if let Some(evicted) = self.order.pop_front() {
                self.entries.remove(&evicted);
            }
        }
        self.order.push_back(key);
        self.entries.insert(key, reply.clone());
    }
}

async fn run_player_actor(mut rx: mpsc::Receiver<ActorCommand>) {
    let mut replay_cache = ActorReplayCache::new();
    while let Some(cmd) = rx.recv().await {
        if let Some((epoch, seq)) = cmd.epoch_seq {
            if let Some(cached) = replay_cache.lookup(epoch, seq) {
                let _ = cmd.reply_tx.send(cached);
                continue;
            }
            let result = (cmd.work)();
            replay_cache.record(epoch, seq, &result);
            let _ = cmd.reply_tx.send(result);
        } else {
            let result = (cmd.work)();
            let _ = cmd.reply_tx.send(result);
        }
    }
}

/// 64-shard actor directory mapping `(uid, is_tm)` to per-player Tokio `mpsc` mailboxes.
pub(crate) struct ShardedActorRouter {
    runtime: Arc<Runtime>,
    shards: [FastRwLock<HashMap<PlayerRealmKey, mpsc::Sender<ActorCommand>>>; ACTOR_SHARDS],
}

impl ShardedActorRouter {
    pub(crate) fn new() -> Result<Self, String> {
        let runtime = Builder::new_multi_thread()
            .worker_threads(2)
            .thread_name("gserver-actor")
            .enable_time()
            .build()
            .map_err(|e| format!("failed to start sharded actor Tokio runtime: {e}"))?;
        let shards = std::array::from_fn(|_| FastRwLock::new(HashMap::new()));
        Ok(Self {
            runtime: Arc::new(runtime),
            shards,
        })
    }

    #[inline]
    fn shard_index(key: PlayerRealmKey) -> usize {
        let mixed = key
            .uid
            .wrapping_mul(0x9E37_79B9_7F4A_7C15)
            .wrapping_add(u64::from(key.is_tm));
        ((mixed >> 32) ^ mixed) as usize & (ACTOR_SHARDS - 1)
    }

    fn get_or_spawn_mailbox(&self, key: PlayerRealmKey) -> mpsc::Sender<ActorCommand> {
        let idx = Self::shard_index(key);
        {
            let read = self.shards[idx].read();
            if let Some(tx) = read.get(&key) {
                if !tx.is_closed() {
                    return tx.clone();
                }
            }
        }
        let mut write = self.shards[idx].write();
        if let Some(tx) = write.get(&key) {
            if !tx.is_closed() {
                return tx.clone();
            }
        }
        let (tx, rx) = mpsc::channel(MAILBOX_CAPACITY);
        self.runtime.spawn(run_player_actor(rx));
        write.insert(key, tx.clone());
        tx
    }

    /// Dispatches a player-scoped RPC through its dedicated actor mailbox with optional
    /// `(session_epoch, seq_id)` replay deduplication.
    pub(crate) fn dispatch_sync(
        &self,
        key: PlayerRealmKey,
        epoch_seq: Option<(u64, u64)>,
        work: impl FnOnce() -> HandledRpc + Send + 'static,
    ) -> HandledRpc {
        let tx = self.get_or_spawn_mailbox(key);
        let (reply_tx, reply_rx) = oneshot::channel();
        let cmd = ActorCommand {
            epoch_seq,
            work: Box::new(work),
            reply_tx,
        };
        if tx.blocking_send(cmd).is_err() {
            return HandledRpc {
                caller_envelopes: Vec::new(),
                peer_envelopes: Vec::new(),
            };
        }
        reply_rx.blocking_recv().unwrap_or(HandledRpc {
            caller_envelopes: Vec::new(),
            peer_envelopes: Vec::new(),
        })
    }

    /// Evicts and terminates the actor for `(uid, is_tm)` when its session disconnects.
    pub(crate) fn evict_player(&self, uid: u64) {
        for is_tm in [false, true] {
            let key = PlayerRealmKey::new(uid, is_tm);
            let idx = Self::shard_index(key);
            self.shards[idx].write().remove(&key);
        }
    }

    /// Returns the total number of active per-player actors across all 64 shards.
    #[cfg(test)]
    pub(crate) fn active_actor_count(&self) -> usize {
        self.shards.iter().map(|s| s.read().len()).sum()
    }
}

#[cfg(test)]
mod tests {
    use std::sync::atomic::{AtomicUsize, Ordering};
    use std::sync::Arc;

    use gserver_protocol::{S2cEnvelope, Value};

    use super::*;

    #[test]
    fn sharded_actor_deduplicates_replayed_epoch_seq_and_evicts_cleanly() {
        let router = ShardedActorRouter::new().expect("actor router");
        let key = PlayerRealmKey::new(1001, false);
        let exec_count = Arc::new(AtomicUsize::new(0));

        for _ in 0..3 {
            let cnt = Arc::clone(&exec_count);
            let res = router.dispatch_sync(key, Some((1, 42)), move || {
                let n = cnt.fetch_add(1, Ordering::SeqCst) + 1;
                HandledRpc {
                    caller_envelopes: vec![S2cEnvelope::ok_response(
                        "shop.buy_42",
                        Value::Int(n as i32),
                    )],
                    peer_envelopes: Vec::new(),
                }
            });
            assert_eq!(res.caller_envelopes.len(), 1);
            assert_eq!(res.caller_envelopes[0].ret, Value::Int(1));
        }
        assert_eq!(
            exec_count.load(Ordering::SeqCst),
            1,
            "replayed (epoch=1, seq=42) must execute mutation exactly once"
        );
        assert_eq!(router.active_actor_count(), 1);

        // New epoch invalidates old dedupe entries and executes fresh
        let cnt = Arc::clone(&exec_count);
        let res2 = router.dispatch_sync(key, Some((2, 1)), move || {
            let n = cnt.fetch_add(1, Ordering::SeqCst) + 1;
            HandledRpc {
                caller_envelopes: vec![S2cEnvelope::ok_response(
                    "shop.buy_1",
                    Value::Int(n as i32),
                )],
                peer_envelopes: Vec::new(),
            }
        });
        assert_eq!(res2.caller_envelopes[0].ret, Value::Int(2));

        router.evict_player(1001);
        assert_eq!(router.active_actor_count(), 0);
    }
}
