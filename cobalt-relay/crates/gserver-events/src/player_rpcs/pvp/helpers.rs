use crate::player_rpcs::combat::p13_extract_combat_team_and_dto;
use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::player_json_to_amf3;
use gserver_player::{JsonValue as PlayerJson, PlayerProfile, PlayerStore};
use gserver_protocol::Value;
use std::collections::BTreeMap;

pub(super) const CLAN_BOSS_IDS: [u32; 5] = [600_101, 600_102, 600_103, 600_104, 600_105];
pub(super) const CLAN_BOSS_MAX_HPS: [i64; 5] = [30_000, 60_000, 100_000, 160_000, 250_000];

pub(crate) struct PvpCombatOpponent {
    pub(crate) resolved_uid: Option<u64>,
    pub(crate) team: Vec<gserver_gameplay::battle_copy::CombatUnit>,
    pub(crate) user_dto: gserver_gameplay::protocol::DtoValue,
    pub(crate) fight_force: u64,
}

pub(crate) struct PvpGuardFallback<'a> {
    pub(crate) dto_uid: u64,
    pub(crate) stronghold_id: u32,
    pub(crate) hid_base: u64,
    pub(crate) uname: &'a str,
    pub(crate) utid: Option<u32>,
    pub(crate) level: u32,
    pub(crate) fight_force: u64,
    pub(crate) dress_id: u32,
}

pub(crate) fn resolve_player_by_uid_or_pid(
    store: &PlayerStore,
    pid_or_uid: u64,
) -> Option<&PlayerProfile> {
    if pid_or_uid == 0 {
        return None;
    }
    store.get_player(pid_or_uid).or_else(|| {
        let key = pid_or_uid.to_string();
        store.all_players().find(|p| p.pid == key)
    })
}

pub(crate) fn build_pvp_combat_opponent(
    ctx: &RpcCtx<'_>,
    pid_or_uid: u64,
    player_hid_base: u64,
    guard: PvpGuardFallback<'_>,
) -> PvpCombatOpponent {
    if let Some(def_prof) = resolve_player_by_uid_or_pid(ctx.store, pid_or_uid) {
        let dto_uid = if pid_or_uid > 0 {
            pid_or_uid
        } else {
            def_prof.uid
        };
        let (_, _, mut team, user_dto) = p13_extract_combat_team_and_dto(ctx, dto_uid, def_prof);
        for (idx, unit) in team.iter_mut().enumerate() {
            unit.hid = player_hid_base + (idx as u64);
        }
        let gp_fc = ctx
            .gameplay
            .players_map(ctx.is_tm)
            .get(&def_prof.uid)
            .or_else(|| ctx.gameplay.players_map(ctx.is_tm).get(&dto_uid))
            .map_or(0, gserver_gameplay::player::PlayerState::fight_force);
        return PvpCombatOpponent {
            resolved_uid: Some(def_prof.uid),
            team,
            user_dto,
            fight_force: def_prof.fc.max(gp_fc),
        };
    }

    let lv = guard.level.max(1);
    let team =
        super::pvp_opponent::build_official_pvp_team(pid_or_uid, &guard).unwrap_or_else(|| {
            gserver_gameplay::battle_copy::build_stage_team2(
                guard.stronghold_id,
                guard.hid_base,
                lv,
            )
        });
    let user_dto = match guard.utid {
        Some(utid) => gserver_gameplay::battle_copy::build_user_battle_dto_with_utid(
            guard.dto_uid,
            guard.uname,
            utid,
            lv,
            0,
            guard.fight_force,
            guard.dress_id,
        ),
        None => gserver_gameplay::battle_copy::build_user_battle_dto(
            guard.dto_uid,
            guard.uname,
            lv,
            0,
            guard.fight_force,
            guard.dress_id,
        ),
    };
    PvpCombatOpponent {
        resolved_uid: None,
        team,
        user_dto,
        fight_force: guard.fight_force,
    }
}

pub(super) fn p13_normalize_frag_tid(raw: u32) -> u32 {
    if (183_001..=196_406).contains(&raw) {
        raw
    } else if (180_001..=182_999).contains(&raw) {
        183_001 + ((raw - 180_001) % 6)
    } else {
        183_001
    }
}

pub(super) fn build_trial_road_map_json(base_fc: u64, base_lv: u32) -> PlayerJson {
    let mut roads = BTreeMap::new();
    let hero_htids = [10_001u32, 10_002, 10_101, 10_201, 10_301];
    // Authentic TrialRoadConst: TRIALROAD_NUM = 4, TRIALROAD_POSNUM = 3 (Panel_1_1..Panel_4_3).
    for road_id in 1..=4u32 {
        let mut positions = BTreeMap::new();
        for pos in 1..=3u32 {
            let htid = hero_htids[((road_id + pos) as usize) % hero_htids.len()];
            let scale = u64::from(road_id) * 15 + u64::from(pos) * 10;
            let fc = ((base_fc.max(5_000) * scale) / 100).max(1_000);
            positions.insert(
                pos.to_string(),
                PlayerJson::Object(BTreeMap::from([
                    ("roadId".into(), PlayerJson::from(road_id)),
                    ("pos".into(), PlayerJson::from(pos)),
                    ("status".into(), PlayerJson::from(0u32)),
                    ("is_pass".into(), PlayerJson::from(0u32)),
                    ("serverId".into(), PlayerJson::from(1u32)),
                    ("pid".into(), PlayerJson::from(900_000 + road_id * 10 + pos)),
                    ("uid".into(), PlayerJson::from(900_000 + road_id * 10 + pos)),
                    (
                        "uname".into(),
                        PlayerJson::from(format!("ThíLuyện_{road_id}_{pos}")),
                    ),
                    ("utid".into(), PlayerJson::from(1u32)),
                    ("htid".into(), PlayerJson::from(htid)),
                    ("dress_id".into(), PlayerJson::from(1u32)),
                    ("level".into(), PlayerJson::from(base_lv.max(1))),
                    ("evolve_level".into(), PlayerJson::from(pos)),
                    ("fight_force".into(), PlayerJson::from(fc)),
                    ("score".into(), PlayerJson::from(80 + pos * 20)),
                ])),
            );
        }
        roads.insert(road_id.to_string(), PlayerJson::Object(positions));
    }
    PlayerJson::Object(roads)
}

pub(super) fn trial_road_reward_data_amf3(va_task: Option<&PlayerJson>) -> Value {
    let Some(rd) = va_task.and_then(|t| t.get("rewardData")) else {
        return Value::empty_array();
    };
    if let Some(arr) = rd.as_array() {
        let ids: Vec<Value> = arr
            .iter()
            .filter_map(PlayerJson::as_u64)
            .map(|v| Value::Int(v as i32))
            .collect();
        return if ids.is_empty() {
            Value::empty_array()
        } else {
            Value::dense_array(ids)
        };
    }
    if let Some(map) = rd.as_object() {
        let ids: Vec<Value> = map
            .keys()
            .filter_map(|k| k.parse::<i32>().ok())
            .map(Value::Int)
            .collect();
        return if ids.is_empty() {
            Value::empty_array()
        } else {
            Value::dense_array(ids)
        };
    }
    Value::empty_array()
}

pub(super) fn sanitize_trial_road_map_json(raw: &PlayerJson) -> PlayerJson {
    let mut clean_roads = BTreeMap::new();
    let fallback = build_trial_road_map_json(50_000, 60);
    for road_id in 1..=4u32 {
        let rk = road_id.to_string();
        let src_road = raw.get(&rk).and_then(PlayerJson::as_object);
        let fb_road = fallback.get(&rk).and_then(PlayerJson::as_object);
        let mut clean_pos = BTreeMap::new();
        for pos in 1..=3u32 {
            let pk = pos.to_string();
            if let Some(cell) = src_road
                .and_then(|r| r.get(&pk))
                .or_else(|| fb_road.and_then(|r| r.get(&pk)))
            {
                clean_pos.insert(pk, cell.clone());
            }
        }
        clean_roads.insert(rk, PlayerJson::Object(clean_pos));
    }
    PlayerJson::Object(clean_roads)
}

pub(super) fn build_trial_road_info_value(st: &BTreeMap<String, PlayerJson>, now_ts: u64) -> Value {
    let get_i = |k: &str, d: i32| {
        st.get(k)
            .and_then(PlayerJson::as_i64)
            .map_or(d, |v| v as i32)
    };
    let va_map = st
        .get("va_map")
        .map(|raw| player_json_to_amf3(&sanitize_trial_road_map_json(raw)))
        .unwrap_or_else(Value::empty_array);
    let type_data = st
        .get("va_task")
        .and_then(|t| t.get("typeData"))
        .filter(|v| v.as_object().is_some_and(|m| !m.is_empty()))
        .map(player_json_to_amf3)
        .unwrap_or_else(Value::empty_array);
    let reward_data = trial_road_reward_data_amf3(st.get("va_task"));
    vmap!(
        "errCode" => "ok",
        "begin_time" => now_ts.saturating_sub(86_400),
        "score" => get_i("score", 0),
        "last_score" => get_i("last_score", 0),
        "hp" => get_i("hp", 3),
        "attack_time" => st.get("attack_time").and_then(PlayerJson::as_u64).unwrap_or(0),
        "refresh_enemy_time" => st.get("refresh_enemy_time").and_then(PlayerJson::as_u64).unwrap_or(0),
        "refresh_free_num" => get_i("refresh_free_num", 0),
        "repel_free_num" => get_i("repel_free_num", 0),
        "repel_pay_num" => get_i("repel_pay_num", 0),
        "va_map" => va_map,
        "va_task" => vmap!("typeData" => type_data, "rewardData" => reward_data),
    )
}

pub(super) fn load_clan_boss_kv(store: &PlayerStore, is_tm: bool) -> BTreeMap<String, PlayerJson> {
    let key = if is_tm {
        "shared_clan_battle_boss_v1_tm"
    } else {
        "shared_clan_battle_boss_v1_main"
    };
    if let Ok(Some(raw)) = store.get_kv_json(key) {
        if let Ok(PlayerJson::Object(map)) = PlayerJson::parse(&raw) {
            return map;
        }
    }
    BTreeMap::new()
}

pub(super) fn save_clan_boss_kv(
    store: &mut PlayerStore,
    is_tm: bool,
    root: &BTreeMap<String, PlayerJson>,
    now_ts: u64,
) {
    let key = if is_tm {
        "shared_clan_battle_boss_v1_tm"
    } else {
        "shared_clan_battle_boss_v1_main"
    };
    let _ = store.set_kv_json(
        key,
        &PlayerJson::Object(root.clone()).to_json_string(),
        now_ts,
    );
}

pub(super) fn ensure_guild_boss_entry(
    root: &mut BTreeMap<String, PlayerJson>,
    guild_key: &str,
) -> (BTreeMap<String, PlayerJson>, bool) {
    if let Some(obj) = root.get(guild_key).and_then(PlayerJson::as_object) {
        return (obj.clone(), false);
    }
    let mut hp_map = BTreeMap::new();
    for (idx, &bid) in CLAN_BOSS_IDS.iter().enumerate() {
        hp_map.insert(bid.to_string(), PlayerJson::from(CLAN_BOSS_MAX_HPS[idx]));
    }
    let fresh = BTreeMap::from([
        ("active_boss_id".into(), PlayerJson::from(CLAN_BOSS_IDS[0])),
        ("total_damage".into(), PlayerJson::from(0u64)),
        ("integral".into(), PlayerJson::from(0u64)),
        ("boss_hp".into(), PlayerJson::Object(hp_map)),
        ("member_damage".into(), PlayerJson::empty_object()),
    ]);
    root.insert(guild_key.to_string(), PlayerJson::Object(fresh.clone()));
    (fresh, true)
}

pub(crate) struct TivoBattleResult {
    pub(crate) brid: u64,
    pub(crate) is_win: bool,
    pub(crate) fight_amf: Value,
    pub(crate) appraisal: String,
}

/// Runs a deterministic authentic battle against a local/cross-server/NPC opponent
/// and records the battle replay on `ctx.gameplay.copy`.
pub(crate) fn run_tivo_battle(
    ctx: &mut RpcCtx<'_>,
    target_uid_or_pid: u64,
    strongh_id: u32,
    label: &str,
    default_lv: u32,
    default_fc: u64,
) -> Option<TivoBattleResult> {
    run_tivo_battle_with_opponent(
        ctx,
        target_uid_or_pid,
        strongh_id,
        label,
        None,
        default_lv,
        default_fc,
        1,
    )
}

#[allow(clippy::too_many_arguments)]
pub(crate) fn run_tivo_battle_with_opponent(
    ctx: &mut RpcCtx<'_>,
    target_uid_or_pid: u64,
    strongh_id: u32,
    label: &str,
    utid: Option<u32>,
    default_lv: u32,
    default_fc: u64,
    dress_id: u32,
) -> Option<TivoBattleResult> {
    let (crate::player_rpcs::combat::PreparedAttacker { team1, u1, .. }, _) =
        crate::player_rpcs::combat::p13_prepare_attacker(ctx, "tivo_tmp")?;
    let hid_base = 96_000_000u64.saturating_add(u64::from(strongh_id % 100_000) * 10);
    let dto_uid = if target_uid_or_pid > 0 && target_uid_or_pid != ctx.uid {
        target_uid_or_pid
    } else {
        950_000 + u64::from(strongh_id % 10_000)
    };
    let opp = build_pvp_combat_opponent(
        ctx,
        dto_uid,
        hid_base,
        PvpGuardFallback {
            dto_uid,
            stronghold_id: strongh_id,
            hid_base,
            uname: label,
            utid,
            level: default_lv.max(1),
            fight_force: default_fc.max(100),
            dress_id: dress_id.max(1),
        },
    );
    let brid = ctx.gameplay.copy.alloc_brid();
    let sim = gserver_gameplay::battle_copy::simulate_battle_with_extra(
        brid,
        true,
        &team1,
        &opp.team,
        u1,
        opp.user_dto,
        &[],
        BTreeMap::new(),
    );
    let is_win = sim.is_win;
    let appraisal = if is_win { "S" } else { "F" }.to_owned();
    let (_fight_ret, battle_zlib) = sim.to_both_report_bytes();
    let fight_amf = Value::ByteArray(battle_zlib);
    ctx.gameplay.copy.record_battle(sim);
    Some(TivoBattleResult {
        brid,
        is_win,
        fight_amf,
        appraisal,
    })
}

pub(super) fn get_mode_state(p: &PlayerProfile, key: &str) -> BTreeMap<String, PlayerJson> {
    p.event_state
        .get(key)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default()
}

pub(super) fn save_mode_state(p: &mut PlayerProfile, key: &str, st: BTreeMap<String, PlayerJson>) {
    p.event_state.insert(key.to_owned(), PlayerJson::Object(st));
}

pub(super) fn st_u64(st: &BTreeMap<String, PlayerJson>, k: &str, def: u64) -> u64 {
    st.get(k)
        .and_then(|v| {
            v.as_u64()
                .or_else(|| v.as_i64().and_then(|n| u64::try_from(n).ok()))
        })
        .unwrap_or(def)
}

pub(super) fn st_obj(st: &BTreeMap<String, PlayerJson>, k: &str) -> BTreeMap<String, PlayerJson> {
    st.get(k)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default()
}

pub(super) fn arg_u64_loose(req: &gserver_protocol::RpcRequest, idx: usize) -> Option<u64> {
    let v = req.args.get(idx)?;
    v.as_i64().filter(|&n| n > 0).map(|n| n as u64).or_else(|| {
        v.as_str()
            .and_then(|s| s.trim().parse::<u64>().ok())
            .filter(|&n| n > 0)
    })
}

pub(super) fn snap_amf(key: &str, now_ts: u64) -> Value {
    crate::tivo_world_snapshot::TivoWorldSnapshot::global()
        .rpc_rebased(key, now_ts)
        .map(|j| player_json_to_amf3(&j))
        .unwrap_or_else(Value::empty_array)
}

pub(super) fn snap_with_self(key: &str, p: &PlayerProfile, now_ts: u64) -> Value {
    let Some(mut j) =
        crate::tivo_world_snapshot::TivoWorldSnapshot::global().rpc_rebased(key, now_ts)
    else {
        return Value::empty_array();
    };
    if let PlayerJson::Object(ref mut m) = j {
        crate::tivo_world_snapshot::overlay_player_fields(m, p);
        for sub_k in [
            "self",
            "self_rank",
            "my_rank",
            "myRank",
            "user",
            "myInfo",
            "user_self_rank",
        ] {
            if let Some(PlayerJson::Object(ref mut sub)) = m.get_mut(sub_k) {
                crate::tivo_world_snapshot::overlay_player_fields(sub, p);
            }
        }
    }
    player_json_to_amf3(&j)
}

pub(super) fn formation_for_args(ctx: &RpcCtx<'_>, req: &gserver_protocol::RpcRequest) -> Value {
    let a0 = arg_u64_loose(req, 0);
    let a1 = arg_u64_loose(req, 1);
    let a2 = arg_u64_loose(req, 2);
    let (sid, pid, tuid) = if req.args.len() >= 3 {
        (a0.map(|v| v as u32), a1, a2)
    } else if req.args.len() == 2 {
        (a0.map(|v| v as u32), a1, None)
    } else {
        (None, None, a0)
    };
    if let Some(u) = tuid.and_then(|id| ctx.store.get_player(id)) {
        return player_json_to_amf3(&u.to_vnsg2_other_position_info());
    }
    crate::tivo_world_snapshot::TivoWorldSnapshot::global()
        .get_world_formation(sid, pid, tuid)
        .or_else(|| {
            ctx.store
                .get_player(ctx.uid)
                .map(|p| player_json_to_amf3(&p.to_vnsg2_other_position_info()))
        })
        .unwrap_or_else(Value::empty_array)
}

pub(super) fn claim_mode_id(
    st: &mut BTreeMap<String, PlayerJson>,
    bucket: &str,
    id: u32,
) -> Result<(), gserver_player::PlayerError> {
    let mut map = st_obj(st, bucket);
    let k = id.to_string();
    if st_u64(&map, &k, 0) > 0 {
        return Err(gserver_player::PlayerError::InvalidParameter(
            "already_claimed".into(),
        ));
    }
    map.insert(k, PlayerJson::from(1u32));
    st.insert(bucket.to_owned(), PlayerJson::Object(map));
    Ok(())
}
