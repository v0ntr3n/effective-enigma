//! Phase 4: `turmoil` VOPR Deterministic Multi-Actor Network Simulation.
//!
//! Exercises `turmoil::net` TCP transport with simulated latency, network `partition`,
//! `repair`, reconnect retry idempotency, and multi-actor concurrency against real
//! `gserver-events` PvP/cross-server RPCs (`clan_boss`, `rob_grain_ops`, `world_arena_ops`).

use std::collections::BTreeMap;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::{Arc, Mutex};
use std::time::Duration;

use gserver_data::GameDataStore;
use gserver_events::try_handle_player_rpc;
use gserver_gameplay::engine::GameplayEngine;
use gserver_gameplay::state_sync::profile_to_gameplay_state;
use gserver_player::{CurrencyType, PlayerStore, StarterPackConfig};
use gserver_protocol::{Amf3Encoder, RpcRequest, Value};
use tokio::io::{AsyncReadExt, AsyncWriteExt};

const SIM_BASE_TS: u64 = 1_795_500_000;
static TEMP_DIR_SEQ: AtomicU64 = AtomicU64::new(1);

struct RelayState {
    store: PlayerStore,
    gameplay: GameplayEngine,
    data_store: GameDataStore,
    /// Idempotency cache: `(uid, req_id) -> canonical AMF3 response frame`.
    idempotency_cache: BTreeMap<(u64, u64), Vec<u8>>,
    /// Count of fresh (non-cached) executions per method.
    fresh_exec_counts: BTreeMap<String, u32>,
    /// Deterministic logical clock advanced on each fresh request.
    logical_ts: u64,
}

fn encode_value_amf3(val: &Value) -> Vec<u8> {
    let mut enc = Amf3Encoder::new();
    enc.encode_value(val).expect("AMF3 encode");
    enc.into_bytes()
}

/// Wire frame: `[req_id: u64 LE][uid: u64 LE][method_len: u16 LE][method utf8]`.
async fn send_sim_rpc(
    stream: &mut turmoil::net::TcpStream,
    req_id: u64,
    uid: u64,
    method: &str,
) -> std::io::Result<Vec<u8>> {
    let m_bytes = method.as_bytes();
    let mut frame = Vec::with_capacity(18 + m_bytes.len());
    frame.extend_from_slice(&req_id.to_le_bytes());
    frame.extend_from_slice(&uid.to_le_bytes());
    frame.extend_from_slice(&(m_bytes.len() as u16).to_le_bytes());
    frame.extend_from_slice(m_bytes);
    stream.write_all(&frame).await?;
    stream.flush().await?;

    let mut len_buf = [0u8; 4];
    stream.read_exact(&mut len_buf).await?;
    let resp_len = u32::from_le_bytes(len_buf) as usize;
    let mut resp = vec![0u8; resp_len];
    stream.read_exact(&mut resp).await?;
    Ok(resp)
}

async fn handle_relay_conn(
    mut stream: turmoil::net::TcpStream,
    state: Arc<Mutex<RelayState>>,
) -> std::io::Result<()> {
    let mut hdr = [0u8; 18];
    loop {
        match stream.read_exact(&mut hdr).await {
            Ok(_) => {}
            Err(e) if e.kind() == std::io::ErrorKind::UnexpectedEof => return Ok(()),
            Err(e) => return Err(e),
        }
        let req_id = u64::from_le_bytes(hdr[0..8].try_into().unwrap());
        let uid = u64::from_le_bytes(hdr[8..16].try_into().unwrap());
        let method_len = u16::from_le_bytes(hdr[16..18].try_into().unwrap()) as usize;
        let mut method_buf = vec![0u8; method_len];
        stream.read_exact(&mut method_buf).await?;
        let method = String::from_utf8(method_buf).expect("valid utf8 method");

        let resp_bytes = {
            let mut guard = state.lock().expect("relay lock");
            if let Some(cached) = guard.idempotency_cache.get(&(uid, req_id)) {
                cached.clone()
            } else {
                guard.logical_ts += 1;
                let now_ts = guard.logical_ts;
                let req = RpcRequest::new(method.clone(), Vec::new(), "", method.clone());
                let st = &mut *guard;
                let payload = match try_handle_player_rpc(
                    &mut st.store,
                    &mut st.gameplay,
                    &st.data_store,
                    uid,
                    &req,
                    now_ts,
                ) {
                    Some(Ok(ok)) => encode_value_amf3(&ok.ret),
                    Some(Err(err)) => encode_value_amf3(&Value::String(format!("ERR:{err}"))),
                    None => encode_value_amf3(&Value::String("ERR:unhandled".into())),
                };
                *st.fresh_exec_counts.entry(method).or_insert(0) += 1;
                st.idempotency_cache.insert((uid, req_id), payload.clone());
                payload
            }
        };

        let len_prefix = (resp_bytes.len() as u32).to_le_bytes();
        stream.write_all(&len_prefix).await?;
        stream.write_all(&resp_bytes).await?;
        stream.flush().await?;
    }
}

struct VoprRunResult {
    actor_a_transcript: Vec<(&'static str, Vec<u8>)>,
    actor_b_transcript: Vec<(&'static str, Vec<u8>)>,
    fresh_exec_counts: BTreeMap<String, u32>,
    final_actor_a_json: String,
    final_actor_b_json: String,
}

fn run_turmoil_vopr_scenario(seed: u64) -> VoprRunResult {
    let seq = TEMP_DIR_SEQ.fetch_add(1, Ordering::Relaxed);
    let tmp_dir = std::env::temp_dir().join(format!(
        "cobalt_turmoil_vopr_{}_{}_{}",
        std::process::id(),
        seed,
        seq
    ));
    let _ = std::fs::remove_dir_all(&tmp_dir);
    std::fs::create_dir_all(&tmp_dir).expect("create temp dir");

    let mut store =
        PlayerStore::open(&tmp_dir, StarterPackConfig::default()).expect("open PlayerStore");
    let mut gameplay = GameplayEngine::new(seed);
    store
        .register_account("turmoil_a", "qa", "user_a", "tok_a", SIM_BASE_TS)
        .expect("register account A");
    store
        .register_account("turmoil_b", "qb", "user_b", "tok_b", SIM_BASE_TS)
        .expect("register account B");
    let uid_a = store
        .create_character("turmoil_a", "2900161", 1, "VoprActorA", SIM_BASE_TS)
        .expect("create character A")
        .uid;
    let uid_b = store
        .create_character("turmoil_b", "2900161", 1, "VoprActorB", SIM_BASE_TS)
        .expect("create character B")
        .uid;
    for uid in [uid_a, uid_b] {
        store
            .mutate_player_in_place(uid, SIM_BASE_TS, |p| {
                p.level = 80;
                p.guild_id = 777;
                p.currencies.insert(CurrencyType::Gold, 100_000);
                p.currencies.insert(CurrencyType::Copper, 2_000_000);
                p.recalculate_fight_force();
            })
            .expect("seed actor profile");
        if let Some(p) = store.get_player(uid) {
            gameplay.register_player(profile_to_gameplay_state(p));
        }
    }

    let relay_state = Arc::new(Mutex::new(RelayState {
        store,
        gameplay,
        data_store: GameDataStore::default(),
        idempotency_cache: BTreeMap::new(),
        fresh_exec_counts: BTreeMap::new(),
        logical_ts: SIM_BASE_TS,
    }));

    let mut sim = turmoil::Builder::new()
        .simulation_duration(Duration::from_secs(30))
        .min_message_latency(Duration::from_millis(5))
        .max_message_latency(Duration::from_millis(20))
        .fail_rate(0.0)
        .rng_seed(seed)
        .build();

    let relay_ref = Arc::clone(&relay_state);
    sim.host("relay", move || {
        let state = Arc::clone(&relay_ref);
        async move {
            let listener = turmoil::net::TcpListener::bind("0.0.0.0:12412").await?;
            loop {
                let (stream, _) = listener.accept().await?;
                let st = Arc::clone(&state);
                tokio::spawn(async move {
                    let _ = handle_relay_conn(stream, st).await;
                });
            }
        }
    });

    let transcript_a: Arc<Mutex<Vec<(&'static str, Vec<u8>)>>> = Arc::new(Mutex::new(Vec::new()));
    let transcript_a_ref = Arc::clone(&transcript_a);
    sim.client("actor_a", async move {
        let mut conn = turmoil::net::TcpStream::connect("relay:12412").await?;

        // 1. clan_boss: getInfo + initial attack (req_id = 1001)
        let r1 = send_sim_rpc(&mut conn, 1000, uid_a, "clanBattleBoss.getInfo").await?;
        let r2 = send_sim_rpc(&mut conn, 1001, uid_a, "clanBattleBoss.attack").await?;
        assert!(!r1.is_empty() && !r2.is_empty());

        // 2. Inject network partition between actor_a and relay
        turmoil::partition("actor_a", "relay");
        let partitioned_attempt = tokio::time::timeout(
            Duration::from_millis(120),
            send_sim_rpc(&mut conn, 1001, uid_a, "clanBattleBoss.attack"),
        )
        .await;
        assert!(
            partitioned_attempt.is_err() || partitioned_attempt.unwrap().is_err(),
            "RPC must fail or time out while partitioned"
        );
        drop(conn);

        // 3. Repair network partition, reconnect, and retry exact same req_id = 1001
        turmoil::repair("actor_a", "relay");
        let mut conn2 = turmoil::net::TcpStream::connect("relay:12412").await?;
        let r2_retry = send_sim_rpc(&mut conn2, 1001, uid_a, "clanBattleBoss.attack").await?;
        assert_eq!(
            r2, r2_retry,
            "reconnect retry with same req_id must return byte-identical idempotent response"
        );

        // 4. rob_grain_ops & world_arena_ops over repaired link
        let r3 = send_sim_rpc(&mut conn2, 1002, uid_a, "clanRobGrain.getMyInfo").await?;
        let r4 = send_sim_rpc(&mut conn2, 1003, uid_a, "worldarena.getWorldArenaState").await?;

        let mut log = transcript_a_ref.lock().unwrap();
        log.push(("clanBattleBoss.getInfo", r1));
        log.push(("clanBattleBoss.attack", r2));
        log.push(("clanBattleBoss.attack_retry", r2_retry));
        log.push(("clanRobGrain.getMyInfo", r3));
        log.push(("worldarena.getWorldArenaState", r4));
        Ok(())
    });

    let transcript_b: Arc<Mutex<Vec<(&'static str, Vec<u8>)>>> = Arc::new(Mutex::new(Vec::new()));
    let transcript_b_ref = Arc::clone(&transcript_b);
    sim.client("actor_b", async move {
        let mut conn = turmoil::net::TcpStream::connect("relay:12412").await?;
        let b1 = send_sim_rpc(&mut conn, 2000, uid_b, "clanBattleBoss.getInfo").await?;
        let b2 = send_sim_rpc(&mut conn, 2001, uid_b, "clanRobGrain.getMyInfo").await?;
        let b3 = send_sim_rpc(&mut conn, 2002, uid_b, "worldarena.getWorldArenaState").await?;
        // Duplicate retry on actor_b for world_arena_ops
        let b3_dup = send_sim_rpc(&mut conn, 2002, uid_b, "worldarena.getWorldArenaState").await?;
        assert_eq!(b3, b3_dup);

        let mut log = transcript_b_ref.lock().unwrap();
        log.push(("clanBattleBoss.getInfo", b1));
        log.push(("clanRobGrain.getMyInfo", b2));
        log.push(("worldarena.getWorldArenaState", b3));
        Ok(())
    });

    sim.run().expect("turmoil VOPR simulation must succeed");

    let guard = relay_state.lock().unwrap();
    let final_actor_a_json = guard
        .store
        .get_player(uid_a)
        .expect("actor_a")
        .to_storage_json_string();
    let final_actor_b_json = guard
        .store
        .get_player(uid_b)
        .expect("actor_b")
        .to_storage_json_string();
    let fresh_exec_counts = guard.fresh_exec_counts.clone();
    drop(guard);
    let _ = std::fs::remove_dir_all(&tmp_dir);

    let actor_a_transcript = transcript_a.lock().unwrap().clone();
    let actor_b_transcript = transcript_b.lock().unwrap().clone();
    VoprRunResult {
        actor_a_transcript,
        actor_b_transcript,
        fresh_exec_counts,
        final_actor_a_json,
        final_actor_b_json,
    }
}

#[test]
fn turmoil_vopr_partition_repair_and_retry_idempotency() {
    let res = run_turmoil_vopr_scenario(0x7052_0001_2026_D571);
    assert_eq!(res.actor_a_transcript.len(), 5);
    assert_eq!(res.actor_b_transcript.len(), 3);
    // `clanBattleBoss.attack` was sent twice (before partition + retry after repair)
    // and MUST have executed freshly exactly ONCE!
    assert_eq!(
        res.fresh_exec_counts
            .get("clanBattleBoss.attack")
            .copied()
            .unwrap_or(0),
        1,
        "clan_boss attack retry after partition/repair must be strictly idempotent"
    );
    assert_eq!(
        res.fresh_exec_counts
            .get("clanRobGrain.getMyInfo")
            .copied()
            .unwrap_or(0),
        2
    );
    assert_eq!(
        res.fresh_exec_counts
            .get("worldarena.getWorldArenaState")
            .copied()
            .unwrap_or(0),
        2
    );
}

#[test]
fn turmoil_vopr_same_seed_produces_byte_identical_replay() {
    let run_1 = run_turmoil_vopr_scenario(0xC0BA_1770_9001_5EED);
    let run_2 = run_turmoil_vopr_scenario(0xC0BA_1770_9001_5EED);

    assert_eq!(
        run_1.actor_a_transcript, run_2.actor_a_transcript,
        "turmoil VOPR actor_a wire transcript diverged on same seed"
    );
    assert_eq!(
        run_1.actor_b_transcript, run_2.actor_b_transcript,
        "turmoil VOPR actor_b wire transcript diverged on same seed"
    );
    assert_eq!(run_1.fresh_exec_counts, run_2.fresh_exec_counts);
    assert_eq!(
        run_1.final_actor_a_json.as_bytes(),
        run_2.final_actor_a_json.as_bytes(),
        "turmoil VOPR actor_a final storage JSON diverged"
    );
    assert_eq!(
        run_1.final_actor_b_json.as_bytes(),
        run_2.final_actor_b_json.as_bytes(),
        "turmoil VOPR actor_b final storage JSON diverged"
    );
}
