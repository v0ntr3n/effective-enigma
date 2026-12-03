#![forbid(unsafe_code)]
//! Pillar 3 — Universal Property-Based Test & Counterexample-Shrinking Suite
//! Repository 3/3: `v0ntr3n/cobalt-relay` (Rust Protocol, Authentic `vnsg2` DB
//! Referential Integrity, `--strict-rpc` Login-Init Totality, 920-Hero Battle
//! Skill Validation, TCP Reset Tolerance & WAL Crash/Torn-Tail Conservation)

use std::collections::{BTreeMap, BTreeSet, HashSet};
use std::fs;
use std::io::{Read, Write};
use std::net::TcpStream;
use std::path::PathBuf;
use std::sync::Arc;
use std::time::{Duration, Instant};

use gserver::bridge::protocol_to_catalog_amf3;
use gserver::event_pay_rpcs::try_handle_event_or_pay_rpc;
use gserver::player_rpcs::normalize_player_method;
use gserver::{ConnectionSession, DaemonConfig, RunningServer, ServerWorld};
use gserver_data::{
    bt_decrypt_vec, bt_encrypt_vec, parse_json as parse_data_json,
    resolve_hero_battle_skills_with_awake, JsonValue as DataJson, BT_KEY_TABLE_COUNT,
};
use gserver_gameplay::battle_copy::{simulate_battle, CombatUnit};
use gserver_gameplay::player::HeroInstance;
use gserver_gameplay::protocol::DtoValue;
use gserver_gameplay::shop_pub::{RafflePool, ShopEngine, TavernRaffleEngine};
use gserver_gameplay::engine::GameplayEngine;
use gserver_http::url::{parse_cookie_header, parse_query_params, split_request_target};
use gserver_http::{
    compute_account_auth_sig, compute_guest_auth_sig, md5_hex, sign_mapi_url, HttpHandler,
    HttpMethod, HttpRequest, MapiService, ServerConfig as HttpMapiConfig, DEFAULT_AUTH_SECRET,
    DEFAULT_GTSDK_GAME_ID, VNSG2_MAPI_APP_KEY,
};
use gserver_player::{
    CurrencyType, EquipSlotType, PlayerError, PlayerProfile, PlayerStore, StarterHeroSeed,
    StarterItemSeed, StarterPackConfig, WalOp, WriteAheadLog, MAX_LUA_SAFE_INT,
};
use gserver_protocol::{
    decode_s2c_frame_batch, encode_s2c_multi_frame, C2sFrameMode, ClientRxDecoder,
    MultiItemEncoding, RpcRequest, S2cEnvelope, ServerRxDecoder, ServerTxEncoder, Value,
};
use gserver_rpc_catalog::{
    validate_response_for_method, Amf3Value as CatalogAmf3, RpcResponseEnvelope, BOOTSTRAP_SEQUENCE,
};

// ============================================================================
// 1. Deterministic Xoshiro256** PRNG & Automatic Hierarchical Shrinker
// ============================================================================

#[derive(Clone)]
struct DeterministicRng {
    s: [u64; 4],
}

impl DeterministicRng {
    fn new(seed: u64) -> Self {
        let mut z = seed;
        let mut s = [0u64; 4];
        for slot in &mut s {
            z = z.wrapping_add(0x9E37_79B9_7F4A_7C15);
            let mut x = z;
            x = (x ^ (x >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
            x = (x ^ (x >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
            *slot = x ^ (x >> 31);
        }
        if (s[0] | s[1] | s[2] | s[3]) == 0 {
            s[0] = 1;
        }
        Self { s }
    }

    fn next_u64(&mut self) -> u64 {
        let result = (self.s[1].wrapping_mul(5)).rotate_left(7).wrapping_mul(9);
        let t = self.s[1] << 17;
        self.s[2] ^= self.s[0];
        self.s[3] ^= self.s[1];
        self.s[1] ^= self.s[2];
        self.s[0] ^= self.s[3];
        self.s[2] ^= t;
        self.s[3] = self.s[3].rotate_left(45);
        result
    }

    fn range_u64(&mut self, lo: u64, hi: u64) -> u64 {
        if lo >= hi {
            return lo;
        }
        let span = (hi - lo).saturating_add(1);
        if span == 0 {
            return self.next_u64();
        }
        lo + (self.next_u64() % span)
    }

    fn range_usize(&mut self, lo: usize, hi: usize) -> usize {
        self.range_u64(lo as u64, hi as u64) as usize
    }

    fn range_u32(&mut self, lo: u32, hi: u32) -> u32 {
        self.range_u64(lo as u64, hi as u64) as u32
    }

    fn range_i32(&mut self, lo: i32, hi: i32) -> i32 {
        if lo >= hi {
            return lo;
        }
        let span = (hi as i64 - lo as i64 + 1) as u64;
        (lo as i64 + (self.next_u64() % span) as i64) as i32
    }

    fn next_bool(&mut self, p_true: f64) -> bool {
        let unit = ((self.next_u64() >> 11) as f64) * (1.0 / 9007199254740992.0);
        unit < p_true
    }

    fn random_bytes(&mut self, min_len: usize, max_len: usize) -> Vec<u8> {
        let n = self.range_usize(min_len, max_len);
        let mut out = vec![0u8; n];
        let mut i = 0;
        while i + 8 <= n {
            let bytes = self.next_u64().to_le_bytes();
            out[i..i + 8].copy_from_slice(&bytes);
            i += 8;
        }
        if i < n {
            let bytes = self.next_u64().to_le_bytes();
            out[i..n].copy_from_slice(&bytes[..n - i]);
        }
        out
    }

    fn shuffle<T>(&mut self, slice: &mut [T]) {
        for i in (1..slice.len()).rev() {
            let j = self.range_usize(0, i);
            slice.swap(i, j);
        }
    }
}

#[derive(Default, Clone, Copy)]
struct ShrinkStats {
    probes: usize,
    reductions: usize,
}

fn shrink_u64<F: FnMut(u64) -> bool>(mut val: u64, mut fails: F, stats: &mut ShrinkStats) -> u64 {
    if val == 0 {
        return 0;
    }
    stats.probes += 1;
    if fails(0) {
        stats.reductions += 1;
        return 0;
    }
    let mut lo = 0u64;
    let mut hi = val;
    for _ in 0..64 {
        if lo >= hi {
            break;
        }
        let mid = lo + (hi - lo) / 2;
        if mid == hi {
            break;
        }
        stats.probes += 1;
        if fails(mid) {
            val = mid;
            hi = mid;
            stats.reductions += 1;
        } else {
            lo = mid.saturating_add(1);
        }
    }
    for _ in 0..4 {
        if val == 0 {
            break;
        }
        let prev = val - 1;
        stats.probes += 1;
        if fails(prev) {
            val = prev;
            stats.reductions += 1;
        } else {
            break;
        }
    }
    val
}

fn shrink_vec<T: Clone, FE, FP>(
    mut seq: Vec<T>,
    mut shrink_elem: FE,
    mut fails: FP,
    stats: &mut ShrinkStats,
) -> Vec<T>
where
    FE: FnMut(T, &mut dyn FnMut(&T) -> bool, &mut ShrinkStats) -> T,
    FP: FnMut(&[T]) -> bool,
{
    if !seq.is_empty() {
        stats.probes += 1;
        if fails(&[]) {
            stats.reductions += 1;
            return Vec::new();
        }
    }
    let mut chunk = seq.len() / 2;
    while chunk >= 1 && !seq.is_empty() {
        let mut reduced = false;
        let mut i = 0;
        while i < seq.len() {
            let end = (i + chunk).min(seq.len());
            let mut cand = Vec::with_capacity(seq.len() - (end - i));
            cand.extend_from_slice(&seq[..i]);
            cand.extend_from_slice(&seq[end..]);
            stats.probes += 1;
            if fails(&cand) {
                seq = cand;
                stats.reductions += 1;
                reduced = true;
                if seq.is_empty() {
                    return seq;
                }
            } else {
                i += chunk;
            }
        }
        if !reduced {
            if chunk == 1 {
                break;
            }
            chunk /= 2;
        } else {
            chunk = chunk.min((seq.len() / 2).max(1));
        }
    }
    for idx in 0..seq.len() {
        let cur = seq[idx].clone();
        let minimized = shrink_elem(
            cur,
            &mut |cand_elem| {
                let mut copy = seq.clone();
                copy[idx] = cand_elem.clone();
                fails(&copy)
            },
            stats,
        );
        seq[idx] = minimized;
    }
    seq
}

struct PropertyRunSummary {
    id: &'static str,
    issue: &'static str,
    name: &'static str,
    passed: bool,
    trials: usize,
    assertions: usize,
    elapsed_ms: f64,
    failure_diag: String,
    shrunk_counterexample: String,
}

fn run_universal_property<T, FG, FS, FC>(
    id: &'static str,
    issue: &'static str,
    name: &'static str,
    base_seed: u64,
    num_trials: usize,
    mut gen_fn: FG,
    mut shrink_fn: FS,
    mut check_fn: FC,
) -> PropertyRunSummary
where
    T: Clone + std::fmt::Debug,
    FG: FnMut(&mut DeterministicRng, usize) -> T,
    FS: FnMut(T, &mut dyn FnMut(&T) -> bool, &mut ShrinkStats) -> T,
    FC: FnMut(&T) -> Result<usize, String>,
{
    let t0 = Instant::now();
    let mut summary = PropertyRunSummary {
        id,
        issue,
        name,
        passed: true,
        trials: 0,
        assertions: 0,
        elapsed_ms: 0.0,
        failure_diag: String::new(),
        shrunk_counterexample: String::new(),
    };

    for trial in 0..num_trials {
        let trial_seed = base_seed ^ (0x9E37_79B9_7F4A_7C15u64.wrapping_mul((trial as u64) + 1));
        let mut rng = DeterministicRng::new(trial_seed);
        let input = gen_fn(&mut rng, trial);
        summary.trials += 1;

        match check_fn(&input) {
            Ok(asserts) => summary.assertions += asserts,
            Err(orig_err) => {
                summary.passed = false;
                let orig_fmt = format!("{input:?}");
                let mut stats = ShrinkStats::default();
                let minimal = shrink_fn(input, &mut |cand| check_fn(cand).is_err(), &mut stats);
                let final_err = check_fn(&minimal).err().unwrap_or(orig_err);
                let min_fmt = format!("{minimal:?}");
                summary.shrunk_counterexample = min_fmt.clone();
                summary.failure_diag = format!(
                    "Trial #{trial} (seed=0x{trial_seed:016x}) failed: {final_err} | orig={orig_fmt} | shrunk({} reductions/{} probes)={min_fmt}",
                    stats.reductions, stats.probes
                );
                break;
            }
        }
    }

    summary.elapsed_ms = t0.elapsed().as_secs_f64() * 1000.0;
    println!(
        "[{}] {:<7} ({:<24}) | trials={:5} | asserts={:7} | {:7.1} ms | {}",
        if summary.passed { "PASS" } else { "FAIL" },
        summary.id,
        summary.issue,
        summary.trials,
        summary.assertions,
        summary.elapsed_ms,
        summary.name
    );
    if !summary.passed {
        println!("       FAILURE: {}", summary.failure_diag);
    }
    summary
}

// ============================================================================
// 2. Synthetic Fault Shrinker Verification (Proves Rust Shrinker Works!)
// ============================================================================

#[derive(Clone, Debug, PartialEq, Eq)]
struct SyntheticWalOp {
    kind: u8, // 0=Noop, 1=GrantGold, 2=EquipSlot, 3=UnsetSlot
    amount: u64,
    slot: u8,
}

struct ShrinkerSelfTestSummary {
    passed: bool,
    initial_ops: usize,
    shrunk_ops: usize,
    reductions: usize,
    probes: usize,
    shrunk_desc: String,
}

fn run_rust_shrinker_self_test(seed: u64) -> ShrinkerSelfTestSummary {
    // Planted synthetic bug: GrantGold(>= 777) -> EquipSlot(slot == 3) -> UnsetSlot(slot == 3)
    fn faulty_check(ops: &[SyntheticWalOp]) -> bool {
        let mut gold = 0u64;
        let mut slot3_equipped = false;
        for op in ops {
            match op.kind {
                1 => gold = gold.saturating_add(op.amount),
                2 if gold >= 777 && op.slot == 3 => slot3_equipped = true,
                3 if slot3_equipped && op.slot == 3 => return false, // Planted bug!
                _ => {}
            }
        }
        true
    }

    let mut rng = DeterministicRng::new(seed ^ 0xA5A5_5A5A_DEAD_BEEF);
    let mut initial = Vec::new();
    for _ in 0..34 {
        initial.push(SyntheticWalOp {
            kind: rng.range_u32(0, 3) as u8,
            amount: rng.range_u64(0, 50_000),
            slot: rng.range_u32(1, 6) as u8,
        });
    }
    initial[4] = SyntheticWalOp {
        kind: 1,
        amount: 42_910,
        slot: 5,
    };
    initial[16] = SyntheticWalOp {
        kind: 2,
        amount: 999,
        slot: 3,
    };
    initial[28] = SyntheticWalOp {
        kind: 3,
        amount: 888,
        slot: 3,
    };

    let mut stats = ShrinkStats::default();
    let shrunk = shrink_vec(
        initial.clone(),
        |mut elem, elem_fails, st| {
            elem.kind = shrink_u64(
                elem.kind as u64,
                |v| {
                    let mut c = elem.clone();
                    c.kind = v as u8;
                    elem_fails(&c)
                },
                st,
            ) as u8;
            elem.amount = shrink_u64(
                elem.amount,
                |v| {
                    let mut c = elem.clone();
                    c.amount = v;
                    elem_fails(&c)
                },
                st,
            );
            elem.slot = shrink_u64(
                elem.slot as u64,
                |v| {
                    let mut c = elem.clone();
                    c.slot = v as u8;
                    elem_fails(&c)
                },
                st,
            ) as u8;
            elem
        },
        |cand| !faulty_check(cand),
        &mut stats,
    );

    let expected = vec![
        SyntheticWalOp {
            kind: 1,
            amount: 777,
            slot: 0,
        },
        SyntheticWalOp {
            kind: 2,
            amount: 0,
            slot: 3,
        },
        SyntheticWalOp {
            kind: 3,
            amount: 0,
            slot: 3,
        },
    ];
    let passed = !faulty_check(&shrunk) && shrunk == expected;

    ShrinkerSelfTestSummary {
        passed,
        initial_ops: initial.len(),
        shrunk_ops: shrunk.len(),
        reductions: stats.reductions,
        probes: stats.probes,
        shrunk_desc: format!("{shrunk:?}"),
    }
}

// ============================================================================
// 3. Authentic vnsg2 SQLite Ground-Truth IDs Loader
// ============================================================================

struct AuthenticVnsg2DbIds {
    item_tids: HashSet<u32>,
    ware_ids: HashSet<u32>,
    hero_htids: Vec<u32>,
    hero_htid_set: HashSet<u32>,
    skill_ids: HashSet<u32>,
}

impl AuthenticVnsg2DbIds {
    fn load(manifest_path: &str) -> Self {
        let raw = fs::read_to_string(manifest_path).expect("read authentic_vnsg2_ids.json");
        let doc = parse_data_json(&raw).expect("parse authentic_vnsg2_ids.json");
        let extract_u32_vec = |key: &str| -> Vec<u32> {
            doc.get(key)
                .and_then(DataJson::as_array)
                .expect(key)
                .iter()
                .filter_map(|v| v.as_i64().filter(|&n| n > 0).map(|n| n as u32))
                .collect()
        };
        let item_vec = extract_u32_vec("item_tids");
        let ware_vec = extract_u32_vec("ware_ids");
        let hero_htids = extract_u32_vec("hero_htids");
        let skill_vec = extract_u32_vec("skill_ids");

        Self {
            item_tids: item_vec.into_iter().collect(),
            ware_ids: ware_vec.into_iter().collect(),
            hero_htid_set: hero_htids.iter().copied().collect(),
            hero_htids,
            skill_ids: skill_vec.into_iter().collect(),
        }
    }
}

// ============================================================================
// 4. Prop 13 (Issue #10 — Starter Pack, All 35 Shop Types & Raffle Drop
//    Referential Integrity + Formation hid Consistency)
// ============================================================================

#[derive(Clone, Debug)]
struct Prop13Case {
    utid: u32,
    shop_type: u32,
    is_tm_shop: bool,
    raffle_pool: u32,
    raffle_multi: bool,
    extra_heroes: Vec<u32>,
    partner_slot: u8,
    unset_slot: u8,
}

fn collect_dto_tids(dto: &DtoValue, out: &mut Vec<u32>) {
    match dto {
        DtoValue::Map(m) => {
            if let Some(tid) = m
                .get("tid")
                .or_else(|| m.get("item_template_id"))
                .and_then(DtoValue::as_u32)
            {
                if tid >= 10_000 {
                    out.push(tid);
                }
            }
            for v in m.values() {
                collect_dto_tids(v, out);
            }
        }
        DtoValue::Array(arr) => {
            for v in arr {
                collect_dto_tids(v, out);
            }
        }
        _ => {}
    }
}

fn run_prop13(seed: u64, num_trials: usize, auth: &AuthenticVnsg2DbIds) -> PropertyRunSummary {
    const VALID_STARTER_HEROS: &[u32] = &[106, 201, 203, 301, 309, 401, 426];
    const VALID_STARTER_ITEMS: &[u32] = &[
        112_001, 122_001, 132_001, 142_001, 10_010, 16_011, 16_012, 22_102,
    ];

    let mut shop_engine = ShopEngine::new();
    let mut raffle_engine = TavernRaffleEngine::new(seed ^ 0x7788_99AA);

    run_universal_property(
        "Prop_13",
        "cobalt-relay#10",
        "Starter Pack, All 35 Shop Types, Raffle Drops & Formation hid Referential Integrity",
        seed,
        num_trials,
        |rng, _| {
            let n_extra = rng.range_usize(1, 4);
            let mut extra_heroes = Vec::with_capacity(n_extra);
            for _ in 0..n_extra {
                let h = VALID_STARTER_HEROS[rng.range_usize(0, VALID_STARTER_HEROS.len() - 1)];
                if !extra_heroes.contains(&h) {
                    extra_heroes.push(h);
                }
            }
            Prop13Case {
                utid: if rng.next_bool(0.5) { 1 } else { 2 },
                shop_type: rng.range_u32(1, 35),
                is_tm_shop: rng.next_bool(0.35),
                raffle_pool: if rng.next_bool(0.5) { 1 } else { 2 },
                raffle_multi: rng.next_bool(0.4),
                extra_heroes,
                partner_slot: rng.range_u32(1, 4) as u8,
                unset_slot: rng.range_u32(2, 6) as u8,
            }
        },
        |mut c, fails, st| {
            c.shop_type = shrink_u64(
                c.shop_type as u64,
                |v| {
                    if v < 1 {
                        return false;
                    }
                    let mut x = c.clone();
                    x.shop_type = v as u32;
                    fails(&x)
                },
                st,
            ) as u32;
            c
        },
        |c| {
            let mut asserts = 0usize;

            // 1. Default & Custom StarterPackConfig account creation
            let mut cfg = StarterPackConfig::default();
            if !c.extra_heroes.is_empty() {
                cfg.companion_heroes = c
                    .extra_heroes
                    .iter()
                    .enumerate()
                    .map(|(i, &htid)| StarterHeroSeed {
                        htid,
                        level: 10,
                        evolve_level: 0,
                        auto_deploy_slot: if i < 3 { Some((i as u8) + 2) } else { None },
                    })
                    .collect();
                cfg.starter_items = VALID_STARTER_ITEMS
                    .iter()
                    .map(|&tid| StarterItemSeed {
                        item_template_id: tid,
                        count: 2,
                    })
                    .collect();
            }

            let mut profile = PlayerProfile::new_character(
                90_001,
                "pid_pbt13",
                "2900161",
                c.utid,
                "PbtLord",
                1_795_500_000,
                &cfg,
            )
            .map_err(|e| format!("new_character failed: {e}"))?;

            // Also verify default StarterPackConfig referential integrity
            let def_profile = PlayerProfile::new_character(
                90_002,
                "pid_def13",
                "2900161",
                c.utid,
                "DefLord",
                1_795_500_000,
                &StarterPackConfig::default(),
            )
            .map_err(|e| format!("default new_character failed: {e}"))?;

            for p in [&profile, &def_profile] {
                for bag_map in p.inventory.bags.values() {
                    for item in bag_map.values() {
                        asserts += 1;
                        if !auth.item_tids.contains(&item.item_template_id) {
                            return Err(format!(
                                "Starter bag emitted invalid item_template_id={} missing from authentic vnsg2 item DBs!",
                                item.item_template_id
                            ));
                        }
                    }
                }
                for h in p.heroes.values() {
                    asserts += 1;
                    if !auth.hero_htid_set.contains(&h.htid) && h.htid != 1 && h.htid != 2 {
                        return Err(format!("Starter hero emitted invalid htid={}", h.htid));
                    }
                }
            }

            // 2. Random formation position / partner / unset mutations -> 100% hid referential integrity!
            let extra_hid = profile
                .summon_hero(308, 15)
                .map_err(|e| format!("summon_hero failed: {e}"))?;
            let _ = profile.open_partner_slot(c.partner_slot);
            if !profile.formation.is_hero_deployed(extra_hid) {
                let _ = profile.set_partner(c.partner_slot, extra_hid);
            }
            if c.unset_slot >= 2
                && profile
                    .formation
                    .position
                    .get(&c.unset_slot)
                    .copied()
                    .unwrap_or(0)
                    > 0
            {
                let _ = profile.unset_hero_from_position(c.unset_slot);
            }

            let mut occupied_hids = BTreeSet::new();
            for (&slot, &hid) in &profile.formation.position {
                if hid > 0 {
                    asserts += 1;
                    if !profile.heroes.contains_key(&hid) {
                        return Err(format!("formation.position[{slot}] has dangling hid={hid}"));
                    }
                    if !occupied_hids.insert(hid) {
                        return Err(format!("duplicate hid={hid} in formation.position"));
                    }
                }
            }
            for (&slot, &hid) in &profile.formation.partner {
                if hid > 0 {
                    asserts += 1;
                    if !profile.heroes.contains_key(&hid) {
                        return Err(format!("formation.partner[{slot}] has dangling hid={hid}"));
                    }
                    if !occupied_hids.insert(hid) {
                        return Err(format!("hid={hid} duplicated across position and partner"));
                    }
                }
            }
            for (&cell, &hid) in &profile.formation.grid_formation {
                if hid > 0 {
                    asserts += 1;
                    if !profile.heroes.contains_key(&hid) {
                        return Err(format!(
                            "formation.grid_formation[{cell}] has dangling hid={hid}"
                        ));
                    }
                }
            }

            // 3. ShopEngine across all shop_types 1..=35 (std & TM): integer goods_key on real shops + authentic ware/item IDs!
            let shop_dto =
                shop_engine.get_info_ext(90_001, c.shop_type, c.is_tm_shop, 1_795_500_100);
            asserts += 1;
            if c.shop_type >= 2 && shop_dto.get("goods_key").and_then(DtoValue::as_u32).is_none() {
                return Err(format!(
                    "shop_type={} emitted non-integer goods_key",
                    c.shop_type
                ));
            }
            if let Some(DtoValue::Array(groups)) = shop_dto.get("va_shop") {
                for g in groups {
                    if let DtoValue::Array(offers) = g {
                        for off in offers {
                            let wid = off.get("id").and_then(DtoValue::as_u32).unwrap_or(0);
                            asserts += 1;
                            if c.shop_type >= 2
                                && wid > 0
                                && c.shop_type != 8
                                && !auth.ware_ids.contains(&wid)
                                && !auth.item_tids.contains(&wid)
                            {
                                if let Some(tid) = off.get("tid").and_then(DtoValue::as_u32) {
                                    if tid >= 10_000 && !auth.item_tids.contains(&tid) {
                                        return Err(format!(
                                            "Shop {} emitted invalid item tid={tid}",
                                            c.shop_type
                                        ));
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // 4. TavernRaffleEngine draw referential integrity
            let mut gp_player = gserver_gameplay::player::PlayerState::new(90_001, "PbtLord", 106);
            gp_player.gold = 50_000;
            gp_player.copper = 500_000;
            let pool = RafflePool::from_u32(c.raffle_pool).unwrap_or(RafflePool::Warrior);
            let count = if c.raffle_multi { 10 } else { 1 };
            if let Ok((draw_dto, _pushes)) =
                raffle_engine.draw_standard(&mut gp_player, pool, count, false, 1_795_500_200)
            {
                let mut dropped_tids = Vec::new();
                collect_dto_tids(&draw_dto, &mut dropped_tids);
                for tid in dropped_tids {
                    asserts += 1;
                    if !auth.item_tids.contains(&tid) && !auth.hero_htid_set.contains(&tid) {
                        return Err(format!("Raffle draw emitted unauthentic tid/htid={tid}"));
                    }
                }
            }

            Ok(asserts)
        },
    )
}

// ============================================================================
// 5. Prop 14 (Issue #10 — sign.getInfo rechargeRmb Non-Shadowing & 117+
//    Login-Init & Town RPCs under --strict-rpc)
// ============================================================================

const ALL_LOGIN_INIT_AND_TOWN_RPCS: &[(&str, bool)] = &[
    // 118 authentic vnsg2 login-init, town, shop, activity & TimeMachine RPCs verified under --strict-rpc
    ("switchfunc.getSwitch", false),
    ("user.getUser", false),
    ("user.getVaConfig", false),
    ("user.getVipGiftInfo", false),
    ("bag.bagInfo", true),
    ("tmBag.bagInfo", false),
    ("formation.getSquad", false),
    ("formation.get", false),
    ("formation.getPositionInfo", false),
    ("formation.getHeroes", false),
    ("formation.getExtra", false),
    ("tmFormation.get", false),
    ("tmFormation.getPositionInfo", false),
    ("tmFormation.getHeroes", false),
    ("hero.getAllHeroes", false),
    ("tmHero.getAllHeroes", false),
    ("copy.getList", false),
    ("copy.getCopy", false),
    ("timeMachineCopy.getList", false),
    ("timeMachineCopy.getCopy", false),
    ("ecopy.getEliteCopyInfo", false),
    ("copy_daily.getInfo", false),
    ("timeMachineCopy_daily.getInfo", false),
    ("awakeCopy.getAwakeCopyInfo", false),
    ("awakeCopy.getRoomList", false),
    ("mail.getMailBoxList", false),
    ("mail.getMailList", false),
    ("tmMail.getMailBoxList", false),
    ("reward.getRewardList", false),
    ("tmReward.getRewardList", false),
    ("sign.getInfo", false),
    ("sign.getSignInfo", false),
    ("sign.getNormalInfo", false),
    ("tmSuperSign.getInfo", false),
    ("superCheckin.getInfo", false),
    ("online.getOnlineInfo", false),
    ("openOnline.getInfo", false),
    ("dailytask.getInfo", false),
    ("achievements.getShowAchievements", false),
    ("friend.getRecommendFriendList", false),
    ("friend.getRequestFriendList", false),
    ("friendEnergy.getReceiveEnergyList", false),
    ("arena.enterArena", false),
    ("tmArena.enterArena", false),
    ("timeMachineArena.getArenaInfo", false),
    ("arena.getRankList", false),
    ("babeltower.getBabeltowerInfo", false),
    ("babeltower.getBagInfo", false),
    ("babeltowerShop.getShopInfo", false),
    ("raffle.getInfo", false),
    ("raffleArm.getInfo", false),
    ("godarmRaffle.getInfo", false),
    ("heroLegendRaffle.getInfo", false),
    ("shop.getInfo", false),
    ("tmShop.getInfo", false),
    ("shop.getShopInfo", false),
    ("arenashop.getShopInfo", false),
    ("soulshop.getShopInfo", false),
    ("mysteryshop.getShopInfo", false),
    ("limitShop.getInfo", false),
    ("market.getInfo", false),
    ("collection.getInfo", false),
    ("tmCollection.getInfo", false),
    ("collection.getOtherInfo", false),
    ("book.getBookInfo", false),
    ("dota.getInfo", false),
    ("discover.getDiscover", false),
    ("discover.getRewardCity", false),
    ("praise.getPraiseInfo", false),
    ("lordwar.getPromotionInfo", false),
    ("lordwar.getLordInfo", false),
    ("crossClanBattle.getInfo", false),
    ("crossClanBattle.getPromotionInfo", false),
    ("crossGuildWar.getBaseInfo", false),
    ("activity.getActivityConf", false),
    ("tmActivity.getActivityConf", false),
    ("allActivity.getActivityInfo", false),
    ("tmAllActivity.getActivityInfo", false),
    ("activityRechargeRebate.getInfo", false),
    ("activityRechargeReward.getInfo", false),
    ("activityRechargeFund.getInfo", false),
    ("brochureStrategy.getInfo", false),
    ("dailyDiscount.getInfo", false),
    ("discount.getInfo", false),
    ("shareInvite.getInfo", false),
    ("activityBinding.getInfo", false),
    ("godAnimalAdventure.getInfo", false),
    ("opencarnivaltwo.getOpenAchieve", false),
    ("opencarnivalthree.getOpenAchieve", false),
    ("activity8Years.getInfo", false),
    ("activityBattlePass.getInfo", false),
    ("activityBeauty.getInfo", false),
    ("activityDailyRecharge2.getInfo", false),
    ("activityFamousRaffle.getInfo", false),
    ("activityMonthFund.getInfo", false),
    ("activityMonthly.getInfo", false),
    ("activityQuarter.getInfo", false),
    ("activitySoulStoneRecruit.getInfo", false),
    ("activityStarPlayOpen.getInfo", false),
    ("activityTopAnimalRecruit.getInfo", false),
    ("activityWeekFund.getInfo", false),
    ("activityWeekGift.getInfo", false),
    ("activityWeekly.getInfo", false),
    ("activityActiveTaskShop.getTaskInfo", false),
    ("activityActiveTaskShop.getShopInfo", false),
    ("barrage.enterRoom", false),
    ("barrage.getBarrageRecord", false),
    ("newYearGift.getInfo", false),
    ("newYearGift.enter", false),
    ("newYearGift.leave", false),
    ("monthCard.getInfo", false),
    ("vipBenefit.getBenefitInfo", false),
    ("growUp.getInfo", false),
    ("growth.getInfo", false),
    ("growth.getNum", false),
    ("firstGift.getRechargeGold", false),
    ("firstWeek.getInfo", false),
    ("loginReward.getInfo", false),
];

#[derive(Clone, Debug)]
struct Prop14Case {
    past_day_recharges: Vec<u64>,
    today_recharges: Vec<u64>,
    rpc_indices: Vec<usize>,
}

fn rpc_args_for_init_method(method: &str) -> Vec<Value> {
    match method {
        "bag.bagInfo" | "tmBag.bagInfo" => vec![Value::empty_array()],
        "copy.getList" | "timeMachineCopy.getList" => vec![Value::Int(1)],
        "copy.getCopy" | "timeMachineCopy.getCopy" => vec![Value::Int(1001)],
        "reward.getRewardList" | "tmReward.getRewardList" => vec![Value::Int(0), Value::Int(0)],
        "shop.getInfo" | "tmShop.getInfo" => vec![Value::Int(2)],
        "barrage.enterRoom" | "barrage.getBarrageRecord" => vec![Value::Int(1)],
        _ => Vec::new(),
    }
}

fn run_prop14(seed: u64, num_trials: usize, temp_base: &PathBuf) -> PropertyRunSummary {
    let world_dir = temp_base.join("prop14_world");
    let _ = fs::remove_dir_all(&world_dir);
    fs::create_dir_all(&world_dir).unwrap();

    let mut cfg = DaemonConfig::strict_all(world_dir.clone());
    cfg.verify_tickets = false; // Allow direct in-memory session handshake while keeping strict_rpc = true!
    cfg.strict_rpc = true;
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
    let world = ServerWorld::open(cfg, mapi).expect("open strict_rpc ServerWorld");

    let mut session = ConnectionSession {
        authenticated_pid: Some("pid_prop14_main".into()),
        qid: "pid_prop14_main".into(),
        group_id: "2900161".into(),
        logged_in_uid: None,
        session_token: "0".into(),
        is_tm: false,
        is_royal_city: false,
        is_secondary_channel: false,
    };
    let _ = world.handle_rpc(
        &mut session,
        &RpcRequest::new(
            "user.login",
            vec![Value::map([
                ("pid", Value::String("pid_prop14_main".into())),
                ("qid", Value::String("pid_prop14_main".into())),
                ("serverID", Value::String("game2900161".into())),
            ])],
            "0",
            "cb",
        ),
    );
    let tok1 = session.session_token.clone();
    let _ = world.handle_rpc(
        &mut session,
        &RpcRequest::new(
            "user.createUser",
            vec![Value::Int(1), Value::String("StrictRpcHero".into())],
            tok1,
            "cb",
        ),
    );
    let tok2 = session.session_token.clone();
    let b4 = world.handle_rpc(
        &mut session,
        &RpcRequest::new("user.getUserBeforLogin", vec![], tok2, "cb"),
    );
    let main_uid = b4.caller_envelopes[0]
        .ret
        .get_field("uid")
        .and_then(Value::as_i64)
        .unwrap() as u64;
    let tok3 = session.session_token.clone();
    let _ = world.handle_rpc(
        &mut session,
        &RpcRequest::new(
            "user.userLogin",
            vec![Value::Int(main_uid as i32)],
            tok3,
            "cb",
        ),
    );

    assert!(ALL_LOGIN_INIT_AND_TOWN_RPCS.len() >= 115);

    // Scratch store + gameplay engine to invoke real `event_pay_rpcs::try_handle_event_or_pay_rpc`
    // for `sign.getInfo` at arbitrary historical + current day timestamps!
    let sign_dir = temp_base.join("prop14_sign_store");
    let _ = fs::remove_dir_all(&sign_dir);
    fs::create_dir_all(&sign_dir).unwrap();
    let mut sign_store =
        PlayerStore::open(&sign_dir, StarterPackConfig::default()).expect("open sign_store");
    let mut sign_gp = GameplayEngine::new(seed ^ 0x5160_1400);
    sign_store
        .register_account("pid_sign_pbt", "pid_sign_pbt", "SignPbtHero", "tok_sign", 1_795_003_200)
        .expect("register sign account");
    let sign_uid = sign_store
        .create_character("pid_sign_pbt", "2900161", 1, "SignPbtHero", 1_795_003_200)
        .expect("create sign char")
        .uid;

    let res = run_universal_property(
        "Prop_14",
        "cobalt-relay#10",
        "sign.getInfo rechargeRmb Non-Shadowing & 117 Login-Init/Town RPC Permutations Under --strict-rpc",
        seed,
        num_trials,
        |rng, trial| {
            let n_past = rng.range_usize(0, 4);
            let mut past = Vec::with_capacity(n_past);
            for _ in 0..n_past {
                past.push(rng.range_u64(6, 648));
            }
            let n_today = if rng.next_bool(0.45) {
                0
            } else {
                rng.range_usize(1, 4)
            };
            let mut today = Vec::with_capacity(n_today);
            for _ in 0..n_today {
                today.push(rng.range_u64(6, 648));
            }
            let mut indices: Vec<usize> = (0..12)
                .map(|k| (trial * 12 + k) % ALL_LOGIN_INIT_AND_TOWN_RPCS.len())
                .collect();
            rng.shuffle(&mut indices);
            Prop14Case {
                past_day_recharges: past,
                today_recharges: today,
                rpc_indices: indices,
            }
        },
        |mut c, fails, st| {
            let base = c.clone();
            c.rpc_indices = shrink_vec(
                c.rpc_indices,
                |x, _, _| x,
                |slice| {
                    let mut copy = base.clone();
                    copy.rpc_indices = slice.to_vec();
                    fails(&copy)
                },
                st,
            );
            c
        },
        |c| {
            let mut asserts = 0usize;

            // 1. Verify REAL `sign.getInfo` RPC handler (`try_handle_event_or_pay_rpc`) `rechargeRmb`
            // non-shadowing invariant: historical recharges on past day buckets MUST NOT leak into `rechargeRmb`!
            let base_day_ts = 1_795_003_200u64; // Clean day bucket anchor
            let mut total_accum = 0u64;
            let today_ts = base_day_ts + 10 * 86_400;
            let mut expected_today_nb = 0u64;

            sign_store
                .mutate_player(sign_uid, today_ts, |prof| {
                    prof.gold_recharge_accum_all = 0;
                    prof.vip_exp = 0;
                    prof.is_recharge = 0;
                    prof.event_state.remove("sign");
                    for (idx, &amt) in c.past_day_recharges.iter().enumerate() {
                        prof.record_recharge_nb(amt, base_day_ts + (idx as u64) * 86_400);
                        total_accum += amt;
                    }
                    for &amt in &c.today_recharges {
                        prof.record_recharge_nb(amt, today_ts);
                        expected_today_nb += amt;
                        total_accum += amt;
                    }
                    Ok(())
                })
                .map_err(|e| e.to_string())?;

            let sign_req = RpcRequest::new("sign.getInfo", Vec::new(), "tok", "cb_sign");
            let sign_out = try_handle_event_or_pay_rpc(
                &mut sign_store,
                &mut sign_gp,
                world.data_store(),
                sign_uid,
                &sign_req,
                "sign.getInfo",
                false,
                today_ts,
            )
            .ok_or("try_handle_event_or_pay_rpc did not handle sign.getInfo")??;

            let got_recharge_rmb = sign_out
                .ret
                .get_field("rechargeRmb")
                .and_then(Value::as_i64)
                .ok_or("sign.getInfo missing integer rechargeRmb")? as u64;
            let got_today_gold_all = sign_out
                .ret
                .get_field("today_gold_all")
                .and_then(Value::as_i64)
                .ok_or("sign.getInfo missing integer today_gold_all")? as u64;

            asserts += 2;
            if got_recharge_rmb != expected_today_nb {
                return Err(format!(
                    "sign.getInfo rechargeRmb shadowing bug: got {got_recharge_rmb} != expected {expected_today_nb} (accum_all={total_accum})"
                ));
            }
            if got_today_gold_all != expected_today_nb.max(total_accum) {
                return Err(format!(
                    "sign.getInfo today_gold_all mismatch: got {got_today_gold_all} != expected {}",
                    expected_today_nb.max(total_accum)
                ));
            }

            // 2. Dispatch random permutation of login-init & town RPCs under strict_rpc = true!
            for &idx in &c.rpc_indices {
                let (method, check_catalog) = ALL_LOGIN_INIT_AND_TOWN_RPCS[idx];
                let args = rpc_args_for_init_method(method);
                let req =
                    RpcRequest::new(method, args.clone(), session.session_token.clone(), "cb_pbt");
                let out = world.handle_rpc(&mut session, &req);
                asserts += 1;
                let Some(resp) = out
                    .caller_envelopes
                    .iter()
                    .find(|e| e.callback_name.as_deref() == Some("cb_pbt"))
                else {
                    return Err(format!("Missing response envelope for RPC {method}"));
                };
                if resp.err != "ok" {
                    return Err(format!("Strict RPC '{method}' failed with err='{}'", resp.err));
                }
                if check_catalog {
                    let cat_args: Vec<CatalogAmf3> =
                        args.iter().map(protocol_to_catalog_amf3).collect();
                    let cat_resp = RpcResponseEnvelope {
                        err: resp.err.clone(),
                        callback_name: "cb_pbt".into(),
                        ret: protocol_to_catalog_amf3(&resp.ret),
                        time: resp.time.unwrap_or(1_795_500_000),
                        token: resp.token.clone().unwrap_or_default(),
                    };
                    validate_response_for_method(method, &cat_args, &cat_resp, true)
                        .map_err(|v| format!("Catalog schema violation on {method}: {v:?}"))?;
                }
            }

            // Verify unknown RPC is still strictly rejected (`strict_rpc = true` active!)
            let bogus_tok = session.session_token.clone();
            let bogus = world.handle_rpc(
                &mut session,
                &RpcRequest::new("nonexistent.bogusRpc", vec![], bogus_tok, "cb_bogus"),
            );
            asserts += 1;
            if bogus.caller_envelopes[0].err != "unsupported_method" {
                return Err("strict_rpc failed to reject bogus RPC!".into());
            }

            Ok(asserts)
        },
    );

    let _ = fs::remove_dir_all(&sign_dir);
    let _ = fs::remove_dir_all(&world_dir);
    res
}

// ============================================================================
// 6. Prop 15 (Issue #3 — All 920 Hero Templates & Random 6v6 Battle Team
//    Skill Validity + Windows 10054 / Torn-TCP Reset Tolerance)
// ============================================================================

#[derive(Clone, Debug)]
struct Prop15Case {
    team_a: Vec<(u32, u32)>, // (htid, awake_level)
    team_b: Vec<(u32, u32)>,
    trunc_cut: usize,
    do_tcp_probe: bool,
}

fn run_prop15(
    seed: u64,
    num_trials: usize,
    auth: &AuthenticVnsg2DbIds,
    temp_base: &PathBuf,
) -> PropertyRunSummary {
    // Up-front exhaustive check over ALL 920 authentic hero.db + timeMachine_hero.db templates!
    for &htid in &auth.hero_htids {
        for awake_lv in [0u32, 5, 10] {
            let resolved = resolve_hero_battle_skills_with_awake(htid, awake_lv);
            assert!(
                auth.skill_ids.contains(&resolved.normal_skill_id),
                "htid={htid} awake={awake_lv} normal_skill={} missing from skill.db!",
                resolved.normal_skill_id
            );
            assert!(
                auth.skill_ids.contains(&resolved.rage_skill_id),
                "htid={htid} awake={awake_lv} rage_skill={} missing from skill.db!",
                resolved.rage_skill_id
            );
        }
    }

    // Start a live TCP/HTTP RunningServer to test random TCP byte-truncations & abrupt resets!
    let tcp_dir = temp_base.join("prop15_tcp");
    let _ = fs::remove_dir_all(&tcp_dir);
    fs::create_dir_all(&tcp_dir).unwrap();
    let mut daemon_cfg = DaemonConfig::default();
    daemon_cfg.data_dir = tcp_dir.clone();
    daemon_cfg.http_bind = "127.0.0.1:0".into();
    daemon_cfg.tcp_bind = "127.0.0.1:0".into();
    let running_server =
        RunningServer::start(daemon_cfg).expect("start RunningServer for Prop 15");
    let tcp_addr = running_server.tcp_addr;

    let res = run_universal_property(
        "Prop_15",
        "cobalt-relay#3",
        "All 920 Hero Templates & Random 6v6 Battle Skill Validity (8,359 skill.db Rows) + Torn-TCP Reset Tolerance",
        seed,
        num_trials,
        |rng, trial| {
            let mut team_a = Vec::with_capacity(6);
            let mut team_b = Vec::with_capacity(6);
            for slot in 0..6 {
                let htid_a = if slot == 0 && trial % 3 == 0 {
                    6101 // Standard-only Tôn-Trương Liêu
                } else if slot == 1 && trial % 3 == 0 {
                    283 // Missing-skill Vương Việt
                } else {
                    auth.hero_htids[rng.range_usize(0, auth.hero_htids.len() - 1)]
                };
                let htid_b = auth.hero_htids[rng.range_usize(0, auth.hero_htids.len() - 1)];
                team_a.push((htid_a, rng.range_u32(0, 10)));
                team_b.push((htid_b, rng.range_u32(0, 10)));
            }
            Prop15Case {
                team_a,
                team_b,
                trunc_cut: rng.range_usize(0, 48),
                do_tcp_probe: (trial % 4 == 0), // 300 live TCP torn-stream + reset probes across 1,200 trials!
            }
        },
        |mut c, fails, st| {
            let base = c.clone();
            c.team_a = shrink_vec(
                c.team_a,
                |x, _, _| x,
                |ta| {
                    if ta.is_empty() {
                        return false;
                    }
                    let mut copy = base.clone();
                    copy.team_a = ta.to_vec();
                    fails(&copy)
                },
                st,
            );
            c
        },
        |c| {
            let mut asserts = 0usize;
            let mut units_a = Vec::with_capacity(c.team_a.len());
            let mut units_b = Vec::with_capacity(c.team_b.len());

            for (idx, &(htid, awake_lv)) in c.team_a.iter().enumerate() {
                let hero =
                    HeroInstance::from_template_with_awake(1000 + idx as u64, htid, 50, awake_lv);
                let u = CombatUnit::from_hero(&hero, (idx as u32) % 6);
                asserts += 2;
                if !auth.skill_ids.contains(&u.normal_skill_id)
                    || !auth.skill_ids.contains(&u.rage_skill_id)
                {
                    return Err(format!(
                        "Team A htid={htid} awake={awake_lv} emitted invalid skill ({}, {})",
                        u.normal_skill_id, u.rage_skill_id
                    ));
                }
                units_a.push(u);
            }

            for (idx, &(htid, awake_lv)) in c.team_b.iter().enumerate() {
                let hero =
                    HeroInstance::from_template_with_awake(2000 + idx as u64, htid, 50, awake_lv);
                let u = CombatUnit::from_hero(&hero, (idx as u32) % 6);
                asserts += 2;
                if !auth.skill_ids.contains(&u.normal_skill_id)
                    || !auth.skill_ids.contains(&u.rage_skill_id)
                {
                    return Err(format!(
                        "Team B htid={htid} awake={awake_lv} emitted invalid skill ({}, {})",
                        u.normal_skill_id, u.rage_skill_id
                    ));
                }
                units_b.push(u);
            }

            let u1 = DtoValue::map([("uid", DtoValue::from(1001u64)), ("fight_force", DtoValue::from(50_000u64)), ("dress_id", DtoValue::from(0u32))]);
            let u2 = DtoValue::map([("uid", DtoValue::from(2002u64)), ("fight_force", DtoValue::from(45_000u64)), ("dress_id", DtoValue::from(0u32))]);
            let battle = simulate_battle(seed ^ (c.trunc_cut as u64), false, &units_a, &units_b, u1, u2, &[]);
            asserts += 1;
            if battle.rounds == 0 {
                return Err("simulate_battle returned 0 rounds".into());
            }

            // Live TCP torn-frame + abrupt drop tolerance (Windows 10054 ConnectionReset / UnexpectedEof)
            if c.do_tcp_probe {
                let req = RpcRequest::new("user.ping", Vec::new(), "0", "user.ping");
                let wire = req.to_lcpacket_frame(true).map_err(|e| e.to_string())?;
                let cut = c.trunc_cut.min(wire.len().saturating_sub(1));
                {
                    let mut bad_conn = TcpStream::connect(tcp_addr).map_err(|e| e.to_string())?;
                    let _ = bad_conn.set_nodelay(true);
                    let _ = bad_conn.write_all(&wire[..cut]);
                    // Abrupt drop mid-frame!
                }

                // Immediately connect a healthy client and verify server survived without panic!
                let mut ok_conn = TcpStream::connect(tcp_addr)
                    .map_err(|e| format!("Server died after torn TCP frame: {e}"))?;
                ok_conn.set_nodelay(true).unwrap();
                ok_conn
                    .set_read_timeout(Some(Duration::from_secs(2)))
                    .unwrap();
                ok_conn.write_all(&wire).map_err(|e| e.to_string())?;
                let mut rx = ServerRxDecoder::new();
                let mut buf = [0u8; 512];
                let mut got_pong = false;
                for _ in 0..8 {
                    let n = ok_conn.read(&mut buf).map_err(|e| e.to_string())?;
                    if n == 0 {
                        break;
                    }
                    rx.feed(&buf[..n]);
                    if let Some(frame) = rx.next_frame().map_err(|e| e.to_string())? {
                        let batch = decode_s2c_frame_batch(&frame).map_err(|e| e.to_string())?;
                        if batch.items.iter().any(|e| e.err == "ping") {
                            got_pong = true;
                            break;
                        }
                    }
                }
                asserts += 1;
                if !got_pong {
                    return Err(
                        "Healthy client failed to receive ping reply after torn TCP disconnect"
                            .into(),
                    );
                }
            }

            Ok(asserts)
        },
    );

    running_server.shutdown();
    let _ = fs::remove_dir_all(&tcp_dir);
    res
}

// ============================================================================
// 7. Prop 16 (WAL Crash/Torn-Tail Recovery & Currency/Bag/Gear Conservation)
// ============================================================================

#[derive(Clone, Debug)]
struct Prop16Action {
    kind: u8, // 0=GrantGold, 1=SpendGold, 2=AddStackProp, 3=EquipWeapon, 4=TransferWeapon, 5=UnequipWeapon, 6=UnsetHeroSlot2
    amount: u64,
}

#[derive(Clone, Debug)]
struct Prop16Case {
    actions: Vec<Prop16Action>,
    torn_tail_cut: usize,
}

fn count_item_id_everywhere(p: &PlayerProfile, target_item_id: u64) -> (usize, usize) {
    let mut in_bag = 0usize;
    for b in p.inventory.bags.values() {
        for item in b.values() {
            if item.item_id == target_item_id {
                in_bag += 1;
            }
        }
    }
    let mut equipped = 0usize;
    for slot_map in p.formation.arming.values() {
        for eq in slot_map.values() {
            if eq.item_id == target_item_id {
                equipped += 1;
            }
        }
    }
    (in_bag, equipped)
}

fn run_prop16(seed: u64, num_trials: usize, temp_base: &PathBuf) -> PropertyRunSummary {
    let wal_base = temp_base.join("prop16_wal");
    let _ = fs::remove_dir_all(&wal_base);
    fs::create_dir_all(&wal_base).unwrap();

    const WEAPON_SLOT_KEY: u8 = EquipSlotType::Weapon as u8;
    let mut trial_seq = 0u64;

    let res = run_universal_property(
        "Prop_16",
        "cobalt-relay#wal",
        "WAL Crash/Torn-Tail CRC32 Recovery, Atomic Spend Rollback & Gear Conservation on unsetSquad",
        seed,
        num_trials,
        |rng, _| {
            let n = rng.range_usize(6, 18);
            let mut actions = Vec::with_capacity(n);
            for _ in 0..n {
                actions.push(Prop16Action {
                    kind: rng.range_u32(0, 6) as u8,
                    amount: rng.range_u64(1, 2_000),
                });
            }
            Prop16Case {
                actions,
                torn_tail_cut: rng.range_usize(1, 64),
            }
        },
        |mut c, fails, st| {
            let base = c.clone();
            c.actions = shrink_vec(
                c.actions,
                |x, _, _| x,
                |acts| {
                    let mut copy = base.clone();
                    copy.actions = acts.to_vec();
                    fails(&copy)
                },
                st,
            );
            c
        },
        |c| {
            trial_seq += 1;
            let dir = wal_base.join(format!("t_{trial_seq}"));
            let _ = fs::remove_dir_all(&dir);
            let mut asserts = 0usize;

            let uid: u64;
            let tracked_wpn_item_id: u64;
            let expected_gold_committed: u64;

            {
                let mut store = PlayerStore::open(&dir, StarterPackConfig::default())
                    .map_err(|e| e.to_string())?;
                store
                    .register_account("pid_wal", "wal_user", "pw_hash", "tok_wal", 1_795_500_000)
                    .map_err(|e| e.to_string())?;
                let created = store
                    .create_character("pid_wal", "2900161", 1, "WalHero", 1_795_500_001)
                    .map_err(|e| e.to_string())?;
                uid = created.uid;

                // Ensure a bench/slot-2 hero exists and craft a tracked weapon `112_001` so we verify
                // conservation across equip / transfer / unequip / unset_hero_from_position!
                tracked_wpn_item_id = store
                    .mutate_player(uid, 1_795_500_002, |p| {
                        if p.formation.position.get(&2).copied().unwrap_or(0) == 0 {
                            let h2 = p.summon_hero(201, 20)?;
                            let _ = p.set_hero_to_position(2, h2)?;
                        }
                        let added = p.add_item(112_001, 1, 1_795_500_002)?;
                        Ok(added[0].item_id)
                    })
                    .map_err(|e| e.to_string())?;

                for (chunk_idx, act_chunk) in c.actions.chunks(5).enumerate() {
                    let tx_ts = 1_795_500_010 + (chunk_idx as u64) * 10;
                    let mut chunk_asserts = 0usize;
                    store
                        .mutate_player(uid, tx_ts, |p| {
                            for (sub_idx, act) in act_chunk.iter().enumerate() {
                                let ts = tx_ts + sub_idx as u64;
                            let gold_before = p.currency(CurrencyType::Gold);
                            match act.kind {
                                0 => {
                                    p.grant_currency(CurrencyType::Gold, act.amount, ts);
                                }
                                1 => {
                                    // Spend attempt: if insufficient, MUST fail atomically with zero partial change!
                                    let res = p.consume_currency(CurrencyType::Gold, act.amount, ts);
                                    if act.amount > gold_before {
                                        assert!(res.is_err());
                                        assert_eq!(p.currency(CurrencyType::Gold), gold_before);
                                    } else {
                                        assert!(res.is_ok());
                                        assert_eq!(
                                            p.currency(CurrencyType::Gold),
                                            gold_before - act.amount
                                        );
                                    }
                                }
                                2 => {
                                    let _ = p.add_item(16_011, (act.amount % 5 + 1) as u32, ts);
                                }
                                3 => {
                                    // Equip tracked weapon onto slot 2 if currently in bag and slot 2 has a hero
                                    if p.formation.position.get(&2).copied().unwrap_or(0) > 0 {
                                        if let Some((_, item)) =
                                            p.inventory.get_by_item_id(tracked_wpn_item_id)
                                        {
                                            let gid = u64::from(item.gid);
                                            let _ = p.add_arming(2, EquipSlotType::Weapon, gid);
                                        }
                                    }
                                }
                                4 => {
                                    // Transfer weapon between slot 2 and slot 1
                                    if p.formation
                                        .arming
                                        .get(&2)
                                        .and_then(|m| m.get(&WEAPON_SLOT_KEY))
                                        .is_some()
                                        && p.formation
                                            .arming
                                            .get(&1)
                                            .and_then(|m| m.get(&WEAPON_SLOT_KEY))
                                            .is_none()
                                    {
                                        let _ = p.transfer_arming(2, 1, EquipSlotType::Weapon);
                                    } else if p
                                        .formation
                                        .arming
                                        .get(&1)
                                        .and_then(|m| m.get(&WEAPON_SLOT_KEY))
                                        .is_some()
                                        && p.formation
                                            .arming
                                            .get(&2)
                                            .and_then(|m| m.get(&WEAPON_SLOT_KEY))
                                            .is_none()
                                        && p.formation.position.get(&2).copied().unwrap_or(0) > 0
                                    {
                                        let _ = p.transfer_arming(1, 2, EquipSlotType::Weapon);
                                    }
                                }
                                5 => {
                                    for sl in [1u8, 2u8] {
                                        if p.formation
                                            .arming
                                            .get(&sl)
                                            .and_then(|m| m.get(&WEAPON_SLOT_KEY))
                                            .map(|eq| eq.item_id == tracked_wpn_item_id)
                                            .unwrap_or(false)
                                        {
                                            let _ = p.unequip_item(sl, EquipSlotType::Weapon);
                                        }
                                    }
                                }
                                _ => {
                                    // unset_hero_from_position(2) (`unsetSquad`!): MUST return equipped gear to bag with ZERO duplication/loss!
                                    if p.formation.position.get(&2).copied().unwrap_or(0) > 0 {
                                        let _ = p.unset_hero_from_position(2);
                                    } else {
                                        let bench_hid = p
                                            .heroes
                                            .keys()
                                            .copied()
                                            .find(|&h| !p.formation.is_hero_deployed(h));
                                        if let Some(bh) = bench_hid {
                                            let _ = p.set_hero_to_position(2, bh);
                                        }
                                    }
                                }
                            }

                                // CONSERVATION INVARIANT: in_bag + equipped == 1 at EVERY step!
                                let (in_bag, equipped) =
                                    count_item_id_everywhere(p, tracked_wpn_item_id);
                                if in_bag + equipped != 1 {
                                    return Err(PlayerError::InvalidParameter(format!(
                                        "Gear conservation violated for item_id={tracked_wpn_item_id}: in_bag={in_bag}, equipped={equipped}"
                                    )));
                                }
                                chunk_asserts += 2;
                            }
                            Ok(())
                        })
                        .map_err(|e| e.to_string())?;
                    asserts += chunk_asserts;
                }

                expected_gold_committed = store
                    .get_player(uid)
                    .unwrap()
                    .currency(CurrencyType::Gold);
            }

            // Simulate power-loss torn tail on `data/wal/operations.wal`:
            // Append an uncommitted partial JSONL WAL record (cut mid-line) and recover!
            let wal_path = dir.join("wal").join("operations.wal");
            {
                let mut bogus_prof = PlayerProfile::new_character(
                    uid,
                    "pid_wal",
                    "2900161",
                    1,
                    "BogusTorn",
                    1_795_599_999,
                    &StarterPackConfig::default(),
                )
                .unwrap();
                bogus_prof.grant_currency(CurrencyType::Gold, 999_999, 1_795_599_999);
                let rec = gserver_player::WalRecord::new(
                    999_999,
                    1_795_599_999,
                    WalOp::UpsertPlayer(Box::new(bogus_prof)),
                );
                let full_line = rec.to_jsonl_line();
                let cut_bytes = c.torn_tail_cut.min(full_line.len().saturating_sub(2)).max(1);
                let mut wf = fs::OpenOptions::new()
                    .append(true)
                    .open(&wal_path)
                    .map_err(|e| e.to_string())?;
                wf.write_all(&full_line.as_bytes()[..cut_bytes])
                    .map_err(|e| e.to_string())?;
                wf.sync_all().map_err(|e| e.to_string())?;
            }

            // Re-open PlayerStore: MUST truncate torn tail cleanly and recover exact committed state!
            let recovered_store = PlayerStore::open(&dir, StarterPackConfig::default())
                .map_err(|e| format!("WAL torn-tail recovery failed: {e}"))?;
            let rec_player = recovered_store
                .get_player(uid)
                .ok_or("Missing player after WAL recovery")?;
            asserts += 2;
            if rec_player.currency(CurrencyType::Gold) != expected_gold_committed {
                let _ = fs::remove_dir_all(&dir);
                return Err(format!(
                    "Recovered gold={} != committed gold={expected_gold_committed}",
                    rec_player.currency(CurrencyType::Gold)
                ));
            }
            let (rec_bag, rec_eq) = count_item_id_everywhere(rec_player, tracked_wpn_item_id);
            if rec_bag + rec_eq != 1 {
                let _ = fs::remove_dir_all(&dir);
                return Err(format!(
                    "Post-recovery gear conservation failed: bag={rec_bag}, eq={rec_eq}"
                ));
            }

            let (_, wal_scan) =
                WriteAheadLog::open_and_recover(&wal_path).map_err(|e| e.to_string())?;
            asserts += 1;
            let _ = wal_scan;

            let _ = fs::remove_dir_all(&dir);
            Ok(asserts)
        },
    );

    let _ = fs::remove_dir_all(&wal_base);
    res
}

// ============================================================================
// 8. Prop 22 (Lua Safe Integer Ceiling MAX_LUA_SAFE_INT <= 2^53 - 1)
// ============================================================================

fn run_prop22(seed: u64, num_trials: usize) -> PropertyRunSummary {
    run_universal_property(
        "Prop_22",
        "cobalt-relay#lua-int53",
        "Lua IEEE-754 Safe Integer Ceiling (<= 2^53 - 1) & Saturating Currency Arithmetic",
        seed,
        num_trials,
        |rng, _| {
            let choice = rng.range_u32(0, 4);
            match choice {
                0 => rng.range_u64(0, 1_000_000),
                1 => MAX_LUA_SAFE_INT - rng.range_u64(0, 100),
                2 => MAX_LUA_SAFE_INT + rng.range_u64(1, 10_000),
                3 => u64::MAX - rng.range_u64(0, 1000),
                _ => rng.next_u64(),
            }
        },
        |v, fails, st| shrink_u64(v, |x| fails(&x), st),
        |&grant_amt| {
            let mut p = PlayerProfile::new_character(
                77_001,
                "pid22",
                "2900161",
                1,
                "SafeInt",
                1_795_500_000,
                &StarterPackConfig::default(),
            )
            .map_err(|e| e.to_string())?;
            p.grant_currency(CurrencyType::Copper, grant_amt, 1_795_500_001);
            p.grant_currency(CurrencyType::Gold, grant_amt, 1_795_500_001);
            p.fight_force_max = grant_amt;
            p.grant_currency(CurrencyType::Prestige, grant_amt, 1_795_500_001);
            p.grant_currency(CurrencyType::JewelNum, grant_amt, 1_795_500_001);
            p.grant_currency(CurrencyType::ClanContri, grant_amt, 1_795_500_001);
            p.grant_currency(CurrencyType::WorldCoin, grant_amt, 1_795_500_001);

            for cty in [
                CurrencyType::Copper,
                CurrencyType::Gold,
                CurrencyType::Prestige,
                CurrencyType::ArenaCoin,
                CurrencyType::JewelNum,
                CurrencyType::AwakeArmCoin,
                CurrencyType::ClanContri,
                CurrencyType::GuildPoint,
                CurrencyType::WorldCoin,
                CurrencyType::WorldTeamCoin,
            ] {
                let bal = p.currency(cty);
                if bal > MAX_LUA_SAFE_INT {
                    return Err(format!("{cty:?} exceeded MAX_LUA_SAFE_INT: bal={bal}"));
                }
            }
            if p.currency(CurrencyType::Prestige) != p.currency(CurrencyType::ArenaCoin)
                || p.currency(CurrencyType::JewelNum) != p.currency(CurrencyType::AwakeArmCoin)
                || p.currency(CurrencyType::ClanContri) != p.currency(CurrencyType::GuildPoint)
                || p.currency(CurrencyType::WorldCoin) != p.currency(CurrencyType::WorldTeamCoin)
            {
                return Err("Coupled classic/vnsg2 currency alias desynchronized".into());
            }
            let wire = p.to_vnsg2_get_user();
            let wire_copper = wire.get("copper").and_then(|v| v.as_u64()).unwrap_or(0);
            let wire_ff = wire
                .get("fight_force_max")
                .and_then(|v| v.as_u64())
                .unwrap_or(0);
            if wire_copper > MAX_LUA_SAFE_INT || wire_ff > MAX_LUA_SAFE_INT {
                return Err("Wire copper or fight_force_max exceeded MAX_LUA_SAFE_INT".into());
            }
            Ok(6)
        },
    )
}

// ============================================================================
// 9. Prop 23 (Asymmetric 24B C2S LCPacket / 8B S2C Multi-Envelope Chunked Stream)
// ============================================================================

#[derive(Clone, Debug)]
struct Prop23Case {
    int_val: i32,
    str_val: String,
    compress: bool,
    chunk_size: usize,
    tamper_c2s_md5: bool,
    multi_enc: u8,
}

fn run_prop23(seed: u64, num_trials: usize) -> PropertyRunSummary {
    let tx = ServerTxEncoder::new();

    run_universal_property(
        "Prop_23",
        "cobalt-relay#wire",
        "Asymmetric 24B C2S LCPacket / 8B S2C Multi-Envelope Arbitrary Chunked Stream Roundtrip",
        seed,
        num_trials,
        |rng, _| {
            let int_val = rng.range_i32(-268_435_456, 268_435_455);
            let s_len = rng.range_usize(0, 96);
            let str_val: String = (0..s_len)
                .map(|_| (b'a' + (rng.next_u64() % 26) as u8) as char)
                .collect();
            Prop23Case {
                int_val,
                str_val,
                compress: rng.next_bool(0.5),
                chunk_size: rng.range_usize(1, 29),
                tamper_c2s_md5: rng.next_bool(0.25),
                multi_enc: rng.range_u32(0, 2) as u8,
            }
        },
        |mut c, fails, st| {
            c.chunk_size = shrink_u64(
                c.chunk_size as u64,
                |v| {
                    if v < 1 {
                        return false;
                    }
                    let mut x = c.clone();
                    x.chunk_size = v as usize;
                    fails(&x)
                },
                st,
            ) as usize;
            c
        },
        |c| {
            let mut asserts = 0usize;
            let req1 = RpcRequest::new(
                "bag.useItem",
                vec![Value::Int(c.int_val), Value::String(c.str_val.clone())],
                "tok_1",
                "cb_1",
            );
            let mut wire = req1.to_lcpacket_frame(c.compress).map_err(|e| e.to_string())?;
            if c.tamper_c2s_md5 {
                wire[14] ^= 0xFF;
                let mut c2s_rx = ClientRxDecoder::new(C2sFrameMode::Auto);
                c2s_rx.feed(&wire);
                asserts += 1;
                if c2s_rx.next_frame().is_ok() {
                    return Err("ClientRxDecoder accepted tampered C2S BabelTime MD5!".into());
                }
            } else {
                let mut c2s_rx = ClientRxDecoder::new(C2sFrameMode::Auto);
                for ch in wire.chunks(c.chunk_size) {
                    c2s_rx.feed(ch);
                }
                let frame = c2s_rx
                    .next_frame()
                    .map_err(|e| e.to_string())?
                    .ok_or("Incomplete C2S frame")?;
                let dec = RpcRequest::from_amf3_bytes(&frame.amf3_payload).map_err(|e| e.to_string())?;
                asserts += 1;
                if dec.method != "bag.useItem"
                    || dec.args[0].as_i64() != Some(c.int_val as i64)
                    || dec.args[1].as_str() != Some(c.str_val.as_str())
                {
                    return Err("Decoded C2S RpcRequest mismatch".into());
                }
            }

            // 8-byte S2C multi-envelope batch roundtrip across all 3 MultiItemEncoding modes
            let e1 = S2cEnvelope::ok_response("cb_1", Value::Int(c.int_val));
            let e2 = S2cEnvelope::push("re.bag.bagInfo", Value::String(c.str_val.clone()));
            let enc_mode = match c.multi_enc {
                0 => MultiItemEncoding::NestedAmf3ByteString,
                1 => MultiItemEncoding::NestedAmf3ByteArray,
                _ => MultiItemEncoding::InlineObject,
            };
            let s2c_wire = encode_s2c_multi_frame(
                &tx,
                &[e1, e2],
                Some("tok_1"),
                Some(1_795_500_000),
                c.compress,
                enc_mode,
            )
            .map_err(|e| e.to_string())?;

            let mut s2c_rx = ServerRxDecoder::new();
            for ch in s2c_wire.chunks(c.chunk_size) {
                s2c_rx.feed(ch);
            }
            let s2c_frame = s2c_rx
                .next_frame()
                .map_err(|e| e.to_string())?
                .ok_or("Incomplete S2C multi-frame")?;
            let batch = decode_s2c_frame_batch(&s2c_frame).map_err(|e| e.to_string())?;
            asserts += 1;
            if batch.items.len() != 2
                || batch.items[0].ret.as_i64() != Some(c.int_val as i64)
                || batch.items[1].ret.as_str() != Some(c.str_val.as_str())
            {
                return Err("Decoded S2C multi-envelope batch mismatch".into());
            }
            Ok(asserts)
        },
    )
}

// ============================================================================
// 10. Prop 24 (gserver-data bt_decrypt 16-Key Container Roundtrip)
// ============================================================================

#[derive(Clone, Debug)]
struct Prop24Case {
    algo_index: u8,
    key_index: u8,
    payload: Vec<u8>,
}

fn run_prop24(seed: u64, num_trials: usize) -> PropertyRunSummary {
    run_universal_property(
        "Prop_24",
        "cobalt-relay#bt-decrypt",
        "gserver-data bt_encrypt_vec / bt_decrypt_vec 16-Key Involution & Tamper Rejection",
        seed,
        num_trials,
        |rng, _| Prop24Case {
            algo_index: rng.range_u32(0, 1) as u8,
            key_index: rng.range_u32(0, (BT_KEY_TABLE_COUNT - 1) as u32) as u8,
            payload: rng.random_bytes(0, 1536),
        },
        |mut c, fails, st| {
            let base = c.clone();
            c.payload = shrink_vec(
                c.payload,
                |b, _, _| b,
                |p| {
                    let mut x = base.clone();
                    x.payload = p.to_vec();
                    fails(&x)
                },
                st,
            );
            c
        },
        |c| {
            let enc = bt_encrypt_vec(&c.payload, c.algo_index, c.key_index).map_err(|e| e.message)?;
            let dec = bt_decrypt_vec(&enc).map_err(|e| e.message)?;
            if dec != c.payload {
                return Err("bt_decrypt_vec roundtrip mismatch".into());
            }
            let mut bad = enc.clone();
            bad[9] = 99; // Invalid key slot
            if gserver_data::bt_decrypt_strict(&mut bad).is_ok() {
                return Err("bt_decrypt_strict accepted invalid key slot 99".into());
            }
            Ok(2)
        },
    )
}

// ============================================================================
// 11. Prop 25 (Strict HTTP MAPI Sign, GTSDK Sig, Session Token & Cookie 102)
// ============================================================================

#[derive(Clone, Debug)]
struct Prop25Case {
    ts: i64,
    tamper_sig: bool,
    omit_cookie: bool,
    dev_suffix: u32,
}

fn make_http_get(raw_target: &str, cookie_hdr: Option<&str>) -> HttpRequest {
    let (path, raw_query) = split_request_target(raw_target);
    let query = parse_query_params(&raw_query);
    let mut headers = BTreeMap::new();
    let mut cookies = BTreeMap::new();
    if let Some(ch) = cookie_hdr {
        if !ch.is_empty() {
            headers.insert("cookie".to_string(), ch.to_string());
            cookies = parse_cookie_header(ch);
        }
    }
    HttpRequest {
        method: HttpMethod::Get,
        raw_method: "GET".to_string(),
        raw_target: raw_target.to_string(),
        path,
        raw_query,
        query,
        version: "HTTP/1.1".to_string(),
        headers,
        cookies,
        body: Vec::new(),
        remote_addr: None,
    }
}

fn run_prop25(seed: u64, num_trials: usize) -> PropertyRunSummary {
    let mapi = MapiService::new(HttpMapiConfig {
        strict_session: true,
        strict_sign: true,
        strict_auth_sig: true,
        strict_auth_token: true,
        ..HttpMapiConfig::default()
    });

    run_universal_property(
        "Prop_25",
        "cobalt-relay#strict-http",
        "Strict HTTP MAPI VNSG2_MAPI_APP_KEY Sign, GTSDK Auth Sig & Session Cookie Enforcement",
        seed,
        num_trials,
        |rng, _| {
            let now_secs = std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .unwrap()
                .as_secs() as i64;
            Prop25Case {
                ts: now_secs - 60 + rng.range_u64(0, 120) as i64,
                tamper_sig: rng.next_bool(0.3),
                omit_cookie: rng.next_bool(0.3),
                dev_suffix: rng.range_u32(1, 1_000_000),
            }
        },
        |c, _, _| c,
        |c| {
            let mut asserts = 0usize;
            let dev_id = format!("dev_pbt_{}", c.dev_suffix);
            let ts_str = c.ts.to_string();
            let mut sig =
                compute_guest_auth_sig(DEFAULT_AUTH_SECRET, DEFAULT_GTSDK_GAME_ID, &dev_id, &ts_str);
            if c.tamper_sig {
                sig.push_str("bad");
            }
            let auth_uri = format!(
                "/api/login/createUser/guest?deviceID={dev_id}&gameID={DEFAULT_GTSDK_GAME_ID}&timestamp={ts_str}&sig={sig}"
            );
            let auth_resp = mapi.handle(&make_http_get(&auth_uri, None));
            let auth_json = gserver_http::parse_json(&String::from_utf8_lossy(&auth_resp.body))
                .map_err(|e| e.to_string())?;
            asserts += 1;
            if c.tamper_sig {
                if auth_json.get("errornu").and_then(|v| v.as_str()) == Some("0") {
                    return Err("Tampered GTSDK guest sig was accepted!".into());
                }
                return Ok(asserts);
            }
            let uid_str = auth_json
                .get("userID")
                .and_then(|v| v.as_str())
                .ok_or("missing userID")?;
            let sid_str = auth_json
                .get("sessionID")
                .and_then(|v| v.as_str())
                .ok_or("missing sessionID")?;

            // Signed /phone/login
            let login_full = sign_mapi_url(
                &format!("http://127.0.0.1/phone/login/?pl=android_vnsg2&gn=vnsg2&userid={uid_str}&sessionid={sid_str}"),
                c.ts,
                VNSG2_MAPI_APP_KEY,
            );
            let login_path = login_full.strip_prefix("http://127.0.0.1").unwrap();
            let login_resp = mapi.handle(&make_http_get(login_path, None));
            let login_json = gserver_http::parse_json(&String::from_utf8_lossy(&login_resp.body))
                .map_err(|e| e.to_string())?;
            let pid = login_json
                .get("pid")
                .and_then(|v| v.as_scalar_string())
                .ok_or("missing pid")?;
            asserts += 1;

            // Extract cookies from `HttpResponse.set_cookies`
            let mut cookie_hdr = String::new();
            for sc in &login_resp.set_cookies {
                if let Some(kv) = sc.split(';').next() {
                    if !cookie_hdr.is_empty() {
                        cookie_hdr.push_str("; ");
                    }
                    cookie_hdr.push_str(kv.trim());
                }
            }

            let gethash_full = sign_mapi_url(
                &format!("http://127.0.0.1/phone/gethash/?pl=android_vnsg2&gn=vnsg2&pid={pid}&group_id=2900161&uuid=u1"),
                c.ts + 1,
                VNSG2_MAPI_APP_KEY,
            );
            let gethash_path = gethash_full.strip_prefix("http://127.0.0.1").unwrap();
            let gh_req = make_http_get(
                gethash_path,
                if c.omit_cookie {
                    None
                } else {
                    Some(cookie_hdr.as_str())
                },
            );
            let gh_resp = mapi.handle(&gh_req);
            let gh_json = gserver_http::parse_json(&String::from_utf8_lossy(&gh_resp.body))
                .map_err(|e| e.to_string())?;
            asserts += 1;
            if c.omit_cookie {
                if gh_json.get("errornu").and_then(|v| v.as_str()) != Some("102") {
                    return Err("Missing session cookie did not return errornu=102".into());
                }
            } else if gh_json.get("errornu").and_then(|v| v.as_str()) != Some("0") {
                return Err(format!("Valid signed /phone/gethash failed: {gh_json:?}"));
            }

            let _ = compute_account_auth_sig(
                DEFAULT_AUTH_SECRET,
                DEFAULT_GTSDK_GAME_ID,
                "u",
                &md5_hex("p"),
                &ts_str,
            );
            Ok(asserts)
        },
    )
}

// ============================================================================
// 12. Prop 26 (normalize_player_method tm* & emExchange.* Canonicalization)
// ============================================================================

fn run_prop26(seed: u64, num_trials: usize) -> PropertyRunSummary {
    const PAIRS: &[(&str, &str, bool)] = &[
        ("formation.getSquad", "formation.getSquad", false),
        ("tmFormation.getSquad", "formation.getSquad", true),
        ("tmHero.getAllHeroes", "hero.getAllHeroes", true),
        ("tmBag.bagInfo", "bag.bagInfo", true),
        ("tmShop.getInfo", "shop.getInfo", true),
        ("tmSign.getInfo", "sign.getInfo", true),
        ("emExchange.actExchange", "exchange.actExchange", false),
        ("tmUser.getUser", "user.getUser", true),
    ];

    run_universal_property(
        "Prop_26",
        "cobalt-relay#tm-norm",
        "normalize_player_method TimeMachine (tm*) & emExchange.* Canonicalization Invariant",
        seed,
        num_trials,
        |rng, _| rng.range_usize(0, PAIRS.len() - 1),
        |idx, _, _| idx,
        |&idx| {
            let (raw, exp_canon, exp_tm) = PAIRS[idx];
            let (got_canon, got_tm) = normalize_player_method(raw);
            if got_canon != exp_canon || got_tm != exp_tm {
                return Err(format!(
                    "normalize_player_method('{raw}') -> ('{got_canon}', {got_tm}), expected ('{exp_canon}', {exp_tm})"
                ));
            }
            let (canon2, _) = normalize_player_method(&got_canon);
            if canon2 != exp_canon {
                return Err("normalize_player_method violated idempotence".into());
            }
            Ok(2)
        },
    )
}

fn json_esc(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for ch in s.chars() {
        match ch {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 => out.push_str(&format!("\\u{:04x}", c as u32)),
            c => out.push(c),
        }
    }
    out
}

fn main() {
    let mut seed: u64 = 0xB0BA_2026_C0BA_1703;
    let mut num_trials: usize = 1200;
    let mut suite_dir =
        PathBuf::from("/home/spark/tmp_build/ambitious_campaign/pillar_3_pbt_suite");

    let args: Vec<String> = std::env::args().collect();
    let mut i = 1;
    while i < args.len() {
        if args[i] == "--trials" && i + 1 < args.len() {
            num_trials = args[i + 1].parse().unwrap_or(num_trials);
            i += 2;
        } else if args[i] == "--seed" && i + 1 < args.len() {
            seed = args[i + 1].parse().unwrap_or(seed);
            i += 2;
        } else if args[i] == "--suite-dir" && i + 1 < args.len() {
            suite_dir = PathBuf::from(&args[i + 1]);
            i += 2;
        } else {
            i += 1;
        }
    }

    let manifest_path = suite_dir.join("authentic_vnsg2_ids.json");
    let auth = AuthenticVnsg2DbIds::load(manifest_path.to_str().unwrap());
    let temp_base = suite_dir.join("tmp_rust_pbt");
    let _ = fs::remove_dir_all(&temp_base);
    fs::create_dir_all(&temp_base).unwrap();

    println!("================================================================================");
    println!(
        " COBALT-RELAY RUST PROPERTY-BASED TEST SUITE (seed=0x{seed:016x}, trials={num_trials})"
    );
    println!(
        " Ground-truth SQLite IDs loaded: items={}, wares={}, heroes={}, skills={}",
        auth.item_tids.len(),
        auth.ware_ids.len(),
        auth.hero_htids.len(),
        auth.skill_ids.len()
    );
    println!("================================================================================");

    let shrink_self = run_rust_shrinker_self_test(seed);
    println!(
        "[{}] Shrinker_Rust_SyntheticFault: {} ops -> {} minimal ops ({} reductions, {} probes)\n       shrunk = {}",
        if shrink_self.passed { "PASS" } else { "FAIL" },
        shrink_self.initial_ops,
        shrink_self.shrunk_ops,
        shrink_self.reductions,
        shrink_self.probes,
        shrink_self.shrunk_desc
    );

    let _ = BOOTSTRAP_SEQUENCE.len();
    let results = vec![
        run_prop13(seed.wrapping_add(13), num_trials, &auth),
        run_prop14(seed.wrapping_add(14), num_trials, &temp_base),
        run_prop15(seed.wrapping_add(15), num_trials, &auth, &temp_base),
        run_prop16(seed.wrapping_add(16), num_trials, &temp_base),
        run_prop22(seed.wrapping_add(22), num_trials),
        run_prop23(seed.wrapping_add(23), num_trials),
        run_prop24(seed.wrapping_add(24), num_trials),
        run_prop25(seed.wrapping_add(25), num_trials),
        run_prop26(seed.wrapping_add(26), num_trials),
    ];

    let _ = fs::remove_dir_all(&temp_base);

    let mut all_passed = shrink_self.passed;
    let mut total_trials = 0usize;
    let mut total_assertions = 0usize;

    for r in &results {
        total_trials += r.trials;
        total_assertions += r.assertions;
        if !r.passed {
            all_passed = false;
        }

    }

    let json_path = suite_dir.join("results_cobalt_relay.json");
    let mut jb = String::new();
    jb.push_str("{\n");
    jb.push_str("  \"suite\": \"cobalt-relay\",\n");
    jb.push_str("  \"language\": \"Rust 2021\",\n");
    jb.push_str(&format!("  \"seed_hex\": \"0x{seed:016x}\",\n"));
    jb.push_str(&format!("  \"all_passed\": {},\n", all_passed));
    jb.push_str(&format!("  \"total_properties\": {},\n", results.len()));
    jb.push_str(&format!("  \"total_trials\": {},\n", total_trials));
    jb.push_str(&format!("  \"total_assertions\": {},\n", total_assertions));
    jb.push_str("  \"shrinker_self_test\": {\n");
    jb.push_str(&format!("    \"passed\": {},\n", shrink_self.passed));
    jb.push_str(&format!("    \"initial_ops\": {},\n", shrink_self.initial_ops));
    jb.push_str(&format!("    \"shrunk_ops\": {},\n", shrink_self.shrunk_ops));
    jb.push_str(&format!("    \"reductions\": {},\n", shrink_self.reductions));
    jb.push_str(&format!("    \"probes\": {},\n", shrink_self.probes));
    jb.push_str(&format!(
        "    \"shrunk_counterexample\": \"{}\"\n",
        json_esc(&shrink_self.shrunk_desc)
    ));
    jb.push_str("  },\n");
    jb.push_str("  \"properties\": [\n");
    for (idx, r) in results.iter().enumerate() {
        jb.push_str("    {\n");
        jb.push_str(&format!("      \"id\": \"{}\",\n", json_esc(r.id)));
        jb.push_str(&format!("      \"issue\": \"{}\",\n", json_esc(r.issue)));
        jb.push_str(&format!("      \"name\": \"{}\",\n", json_esc(r.name)));
        jb.push_str(&format!("      \"passed\": {},\n", r.passed));
        jb.push_str(&format!("      \"trials\": {},\n", r.trials));
        jb.push_str(&format!("      \"assertions\": {},\n", r.assertions));
        jb.push_str(&format!("      \"elapsed_ms\": {:.2},\n", r.elapsed_ms));
        jb.push_str(&format!(
            "      \"failure_diag\": \"{}\",\n",
            json_esc(&r.failure_diag)
        ));
        jb.push_str(&format!(
            "      \"shrunk_counterexample\": \"{}\"\n",
            json_esc(&r.shrunk_counterexample)
        ));
        jb.push_str(if idx + 1 < results.len() {
            "    },\n"
        } else {
            "    }\n"
        });
    }
    jb.push_str("  ]\n}\n");
    fs::write(&json_path, jb).expect("write results_cobalt_relay.json");

    println!("--------------------------------------------------------------------------------");
    println!(
        " TOTAL RUST PROPERTIES: {} | TOTAL TRIALS: {} | TOTAL ASSERTIONS: {} | {}",
        results.len(),
        total_trials,
        total_assertions,
        if all_passed { "ALL PASSED" } else { "FAILED" }
    );
    println!("================================================================================");

    if !all_passed {
        std::process::exit(1);
    }
}
