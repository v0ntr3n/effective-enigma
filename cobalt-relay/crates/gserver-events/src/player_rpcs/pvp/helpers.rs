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
        gserver_gameplay::battle_copy::build_stage_team2(guard.stronghold_id, guard.hid_base, lv);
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
    for road_id in 1..=3u32 {
        let mut positions = BTreeMap::new();
        for pos in 1..=5u32 {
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

pub(super) fn build_trial_road_info_value(st: &BTreeMap<String, PlayerJson>, now_ts: u64) -> Value {
    let get_i = |k: &str, d: i32| {
        st.get(k)
            .and_then(PlayerJson::as_i64)
            .map_or(d, |v| v as i32)
    };
    let va_map = st
        .get("va_map")
        .map(player_json_to_amf3)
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
