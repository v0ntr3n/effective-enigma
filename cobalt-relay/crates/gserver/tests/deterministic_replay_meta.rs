//! Pillar 4: Deterministic Replay Meta-Test (CI Determinism Gate).
//!
//! Runs a multi-step seeded gameplay simulation TWICE independently with the exact
//! same seed and fixed logical clock, asserting **byte-for-byte identical** event
//! traces (AMF3 wire payloads + push packets + wire_vnsg2 snapshots + storage_serde
//! persistence bytes).
//!
//! Any accidental `SystemTime::now()`, unseeded `HashMap` iteration order, or
//! non-deterministic RNG leaking into `PlayerProfile`, `GameplayEngine`, `state_sync`,
//! or `gserver-protocol` AMF3 encoding immediately fails this gate.

use gserver_gameplay::engine::GameplayEngine;
use gserver_gameplay::protocol::{DtoValue, PushPacket, RpcRequest, RpcResponse};
use gserver_gameplay::state_sync::{
    dto_to_amf3, export_gameplay_engines_to_profile, import_gameplay_engines_from_profile,
    profile_to_gameplay_state_with_realm, sync_gameplay_back_to_profile,
};
use gserver_player::bag::BagType;
use gserver_player::{CurrencyType, PlayerProfile, StarterPackConfig, UseItemEffect};
use gserver_protocol::Amf3Encoder;

const BASE_TS: u64 = 1_795_500_000;
const MAIN_UID: u64 = 91_001;
const SIM_STEPS: usize = 80;
const CONSUMABLE_TID: u32 = 10_012;
const WASH_STONE_TID: u32 = 15_103;

/// Deterministic SplitMix64 PRNG so the driver itself has zero ambient entropy.
struct SplitMix64(u64);

impl SplitMix64 {
    const fn new(seed: u64) -> Self {
        Self(seed)
    }

    fn next_u64(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9e37_79b9_7f4a_7c15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xbf58_476d_1ce4_e5b9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94d0_49bb_1331_11eb);
        z ^ (z >> 31)
    }

    fn range(&mut self, lo: u64, hi: u64) -> u64 {
        if hi <= lo {
            return lo;
        }
        lo + (self.next_u64() % (hi - lo + 1))
    }
}

fn encode_dto_amf3_bytes(dto: &DtoValue) -> Vec<u8> {
    let val = dto_to_amf3(dto, false);
    let mut enc = Amf3Encoder::new();
    enc.encode_value(&val).expect("AMF3 encode");
    enc.into_bytes()
}

fn encode_response_and_pushes(resp: &RpcResponse, pushes: &[PushPacket]) -> Vec<u8> {
    let mut buf = Vec::new();
    buf.extend_from_slice(resp.err.as_bytes());
    buf.push(0x1E);
    buf.extend_from_slice(&encode_dto_amf3_bytes(&resp.ret));
    buf.push(0x1F);
    for p in pushes {
        buf.extend_from_slice(p.callback_name.as_bytes());
        buf.push(0x1E);
        buf.extend_from_slice(&encode_dto_amf3_bytes(&p.ret));
        buf.push(0x1F);
    }
    buf
}

#[derive(Debug, PartialEq, Eq)]
struct StepTrace {
    step: usize,
    op: &'static str,
    wire_bytes: Vec<u8>,
    user_update_json: String,
}

#[derive(Debug, PartialEq, Eq)]
struct SimulationReport {
    steps: Vec<StepTrace>,
    final_main_storage_json: String,
    final_tm_storage_json: String,
    final_main_get_user_json: String,
    final_main_bag_json: String,
}

fn authentic_arm_tid() -> u32 {
    gserver_data::AuthenticGameDb::global()
        .equips
        .keys()
        .copied()
        .find(|&tid| (100_001..=180_000).contains(&tid))
        .unwrap_or(101_001)
}

fn run_seeded_simulation(seed: u64) -> SimulationReport {
    let mut rng = SplitMix64::new(seed);
    let mut now_ts = BASE_TS;

    // 1. Initialize deterministic Mainline & Time Machine profiles
    let mut main_profile = PlayerProfile::new_character(
        MAIN_UID,
        "dst_replay_pid",
        "2900161",
        1,
        "ReplayHero",
        now_ts,
        &StarterPackConfig::default(),
    )
    .expect("new_character mainline");
    main_profile.level = 60;
    main_profile.currencies.insert(CurrencyType::Gold, 250_000);
    main_profile
        .currencies
        .insert(CurrencyType::Copper, 5_000_000);
    main_profile
        .currencies
        .insert(CurrencyType::TowerCoin, 20_000);
    main_profile.rollover_daily_if_needed(now_ts);

    let mut tm_profile = PlayerProfile::new_character(
        MAIN_UID,
        "dst_replay_pid",
        "2900161",
        1,
        "ReplayHero",
        now_ts,
        &StarterPackConfig::default(),
    )
    .expect("new_character tm");
    tm_profile.va_config.insert(
        "is_tm_profile".into(),
        gserver_player::JsonValue::Bool(true),
    );
    tm_profile.level = 30;
    tm_profile.currencies.insert(CurrencyType::Gold, 100_000);
    tm_profile
        .currencies
        .insert(CurrencyType::Copper, 2_000_000);
    tm_profile.rollover_daily_if_needed(now_ts);

    // Seed an authentic arm item & wash stones for forge/wash steps
    let arm_tid = authentic_arm_tid();
    let arm_items = main_profile
        .add_item(arm_tid, 1, now_ts)
        .expect("add arm item");
    let arm_item_id = arm_items[0].item_id;
    main_profile
        .add_item(WASH_STONE_TID, 20, now_ts)
        .expect("add wash stones");
    main_profile
        .add_item(CONSUMABLE_TID, 30, now_ts)
        .expect("add consumables");

    // 2. Initialize GameplayEngine with explicit seed & hydrate both realms
    let mut engine = GameplayEngine::new(seed);
    engine.register_player(profile_to_gameplay_state_with_realm(
        &main_profile,
        None,
        false,
    ));
    engine.register_player(profile_to_gameplay_state_with_realm(
        &tm_profile,
        None,
        true,
    ));

    let mut steps = Vec::with_capacity(SIM_STEPS);
    let mut has_pending_wash = false;

    for step in 0..SIM_STEPS {
        now_ts = now_ts.saturating_add(rng.range(1, 30));
        let action = rng.range(0, 11);

        let (op, wire_bytes) = match action {
            0 => {
                // Currency grant
                let amount = rng.range(100, 10_000);
                main_profile.grant_currency(CurrencyType::Gold, amount, now_ts);
                ("grant_gold", amount.to_le_bytes().to_vec())
            }
            1 => {
                // Bag expand if within limit
                let cur_times = main_profile
                    .inventory
                    .grid_open_times
                    .get(&BagType::Arm)
                    .copied()
                    .unwrap_or(0);
                let limit = BagType::Arm.buy_storage_limit().unwrap_or(40);
                if cur_times < limit {
                    let out = main_profile
                        .open_bag_grid_by_gold(BagType::Arm, 1, now_ts)
                        .expect("expand bag");
                    ("expand_bag", out.new_max_grids.to_le_bytes().to_vec())
                } else {
                    ("expand_bag_capped", Vec::new())
                }
            }
            2 => {
                // Use consumable item if available
                let maybe_gid = main_profile
                    .inventory
                    .bags
                    .get(&BagType::Item)
                    .and_then(|sub| {
                        sub.values()
                            .find(|it| it.item_template_id == CONSUMABLE_TID && it.item_num >= 1)
                            .map(|it| it.gid)
                    });
                if let Some(gid) = maybe_gid {
                    let out = main_profile
                        .use_item(
                            gid,
                            1,
                            UseItemEffect::GrantCurrency {
                                currency: CurrencyType::Copper,
                                amount_per_item: 500,
                            },
                            now_ts,
                        )
                        .expect("use consumable");
                    ("use_item", out.daily_used_total.to_le_bytes().to_vec())
                } else {
                    main_profile
                        .add_item(CONSUMABLE_TID, 5, now_ts)
                        .expect("restock consumable");
                    ("restock_item", vec![5])
                }
            }
            3 => {
                // Arm reinforce
                if let Ok(out) = main_profile.reinforce_arm_vnsg2(arm_item_id, true, now_ts) {
                    ("reinforce_arm", out.level.to_le_bytes().to_vec())
                } else {
                    ("reinforce_arm_capped", Vec::new())
                }
            }
            4 => {
                // Arm wash / replace
                let apply_replace = has_pending_wash && rng.next_u64().is_multiple_of(2);
                let use_gold = rng.next_u64().is_multiple_of(2);
                let (wash_id, _, _) = main_profile
                    .arm_wash(arm_item_id, apply_replace, 0, use_gold, now_ts)
                    .expect("arm_wash");
                has_pending_wash = !apply_replace;
                ("arm_wash", wash_id.to_le_bytes().to_vec())
            }
            5 => {
                // Mainline Tavern multi-raffle (exercises GameplayEngine seeded RNG)
                let req = RpcRequest::new("raffle.multiRaffle", vec![DtoValue::from(1u32)], 1);
                let out = engine.dispatch_in_realm(MAIN_UID, false, &req, now_ts);
                (
                    "raffle_main",
                    encode_response_and_pushes(&out.response, &out.client_pushes),
                )
            }
            6 => {
                // Time Machine Tavern multi-raffle (exercises TM isolation + seeded RNG)
                let req = RpcRequest::new("tmRaffle.multiRaffle", vec![DtoValue::from(1u32)], 1);
                let out = engine.dispatch_in_realm(MAIN_UID, true, &req, now_ts);
                (
                    "raffle_tm",
                    encode_response_and_pushes(&out.response, &out.client_pushes),
                )
            }
            7 => {
                // Daily task + sign info RPCs
                let req = RpcRequest::new("dailytask.getInfo", vec![], 1);
                let out = engine.dispatch_in_realm(MAIN_UID, false, &req, now_ts);
                (
                    "dailytask_info",
                    encode_response_and_pushes(&out.response, &out.client_pushes),
                )
            }
            8 => {
                // Arena info RPC
                let req = RpcRequest::new("arena.getArenaInfo", vec![], 1);
                let out = engine.dispatch_in_realm(MAIN_UID, false, &req, now_ts);
                (
                    "arena_info",
                    encode_response_and_pushes(&out.response, &out.client_pushes),
                )
            }
            9 => {
                // Mail list RPC
                let req = RpcRequest::new("mail.getMailList", vec![], 1);
                let out = engine.dispatch_in_realm(MAIN_UID, false, &req, now_ts);
                (
                    "mail_list",
                    encode_response_and_pushes(&out.response, &out.client_pushes),
                )
            }
            10 => {
                // Full bidirectional state_sync roundtrip
                let gp = engine.players[&MAIN_UID].clone();
                sync_gameplay_back_to_profile(&gp, &mut main_profile, now_ts);
                export_gameplay_engines_to_profile(&engine, MAIN_UID, &mut main_profile);
                import_gameplay_engines_from_profile(&mut engine, &main_profile);
                (
                    "state_sync_roundtrip",
                    main_profile.to_storage_json_string().into_bytes(),
                )
            }
            _ => {
                // UTC+7 daily rollover across profile + GameplayEngine
                now_ts = now_ts.saturating_add(86_400);
                let rolled = main_profile.rollover_daily_if_needed(now_ts);
                let pushes = engine.rollover_player_daily(MAIN_UID, false, now_ts);
                let mut bytes = vec![u8::from(rolled)];
                for p in &pushes {
                    bytes.extend_from_slice(p.callback_name.as_bytes());
                    bytes.extend_from_slice(&encode_dto_amf3_bytes(&p.ret));
                }
                ("daily_rollover", bytes)
            }
        };

        steps.push(StepTrace {
            step,
            op,
            wire_bytes,
            user_update_json: main_profile.to_vnsg2_user_update().to_json_string(),
        });
    }

    // Final sync of both realms back to their profiles
    let main_gp = engine.players[&MAIN_UID].clone();
    sync_gameplay_back_to_profile(&main_gp, &mut main_profile, now_ts);
    export_gameplay_engines_to_profile(&engine, MAIN_UID, &mut main_profile);

    let tm_gp = engine.tm_players[&MAIN_UID].clone();
    sync_gameplay_back_to_profile(&tm_gp, &mut tm_profile, now_ts);
    export_gameplay_engines_to_profile(&engine, MAIN_UID, &mut tm_profile);

    SimulationReport {
        steps,
        final_main_storage_json: main_profile.to_storage_json_string(),
        final_tm_storage_json: tm_profile.to_storage_json_string(),
        final_main_get_user_json: main_profile.to_vnsg2_get_user().to_json_string(),
        final_main_bag_json: main_profile.inventory.to_vnsg2_bag_info().to_json_string(),
    }
}

#[test]
fn deterministic_replay_meta_same_seed_produces_byte_identical_trace_and_state() {
    for &seed in &[0xC0BA_1720_2604_D571u64, 0x1337_CAFE_BABE_4242u64] {
        let run_a = run_seeded_simulation(seed);
        let run_b = run_seeded_simulation(seed);

        assert_eq!(run_a.steps.len(), SIM_STEPS);
        assert_eq!(run_b.steps.len(), SIM_STEPS);

        for (a, b) in run_a.steps.iter().zip(run_b.steps.iter()) {
            assert_eq!(a.op, b.op, "seed={seed:#x} step={} op diverged", a.step);
            assert_eq!(
                a.wire_bytes, b.wire_bytes,
                "seed={seed:#x} step={} op={} AMF3/event wire bytes diverged (non-determinism detected!)",
                a.step, a.op
            );
            assert_eq!(
                a.user_update_json, b.user_update_json,
                "seed={seed:#x} step={} op={} user_update JSON diverged",
                a.step, a.op
            );
        }

        assert_eq!(
            run_a.final_main_storage_json.as_bytes(),
            run_b.final_main_storage_json.as_bytes(),
            "seed={seed:#x} final Mainline storage_serde bytes diverged"
        );
        assert_eq!(
            run_a.final_tm_storage_json.as_bytes(),
            run_b.final_tm_storage_json.as_bytes(),
            "seed={seed:#x} final Time Machine storage_serde bytes diverged"
        );
        assert_eq!(
            run_a.final_main_get_user_json.as_bytes(),
            run_b.final_main_get_user_json.as_bytes(),
            "seed={seed:#x} final getUser JSON bytes diverged"
        );
        assert_eq!(
            run_a.final_main_bag_json.as_bytes(),
            run_b.final_main_bag_json.as_bytes(),
            "seed={seed:#x} final bagInfo JSON bytes diverged"
        );
    }
}

#[test]
fn deterministic_replay_meta_different_seeds_diverge() {
    let run_a = run_seeded_simulation(0xC0BA_1720_2604_D571);
    let run_b = run_seeded_simulation(0xC0BA_1720_2604_D571 ^ 0xDEAD_BEEF_1234_5678);
    assert_ne!(
        run_a.steps, run_b.steps,
        "different seeds must produce distinct simulation traces"
    );
}
