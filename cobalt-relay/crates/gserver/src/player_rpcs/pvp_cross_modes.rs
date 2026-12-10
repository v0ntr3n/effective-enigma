use super::combat_modes::{
    p13_extract_combat_team_and_dto, p13_load_state, p13_prepare_attacker, p13_state_ref,
    PreparedAttacker,
};
use super::ctx::*;
use crate::bridge::{dto_to_amf3, player_json_to_amf3};
use gserver_player::{
    BagDelta, BagType, CurrencyType, JsonValue as PlayerJson, PlayerError, PlayerProfile,
    PlayerStore,
};
use gserver_protocol::{RpcRequest, Value};
use std::collections::BTreeMap;

const CLAN_BOSS_IDS: [u32; 5] = [600_101, 600_102, 600_103, 600_104, 600_105];
const CLAN_BOSS_MAX_HPS: [i64; 5] = [30_000, 60_000, 100_000, 160_000, 250_000];

pub(super) struct PvpCombatOpponent {
    pub(super) resolved_uid: Option<u64>,
    pub(super) team: Vec<gserver_gameplay::battle_copy::CombatUnit>,
    pub(super) user_dto: gserver_gameplay::protocol::DtoValue,
    pub(super) fight_force: u64,
}

pub(super) struct PvpGuardFallback<'a> {
    pub(super) dto_uid: u64,
    pub(super) stronghold_id: u32,
    pub(super) hid_base: u64,
    pub(super) uname: &'a str,
    pub(super) utid: Option<u32>,
    pub(super) level: u32,
    pub(super) fight_force: u64,
    pub(super) dress_id: u32,
}

pub(super) fn resolve_player_by_uid_or_pid(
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

pub(super) fn build_pvp_combat_opponent(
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

fn p13_normalize_frag_tid(raw: u32) -> u32 {
    if (183_001..=196_406).contains(&raw) {
        raw
    } else if (180_001..=182_999).contains(&raw) {
        183_001 + ((raw - 180_001) % 6)
    } else {
        183_001
    }
}

fn build_trial_road_map_json(base_fc: u64, base_lv: u32) -> PlayerJson {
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

fn trial_road_reward_data_amf3(va_task: Option<&PlayerJson>) -> Value {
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

fn build_trial_road_info_value(st: &BTreeMap<String, PlayerJson>, now_ts: u64) -> Value {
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

fn load_clan_boss_kv(store: &PlayerStore, is_tm: bool) -> BTreeMap<String, PlayerJson> {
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

fn save_clan_boss_kv(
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

fn ensure_guild_boss_entry(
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

#[allow(clippy::too_many_lines, clippy::cognitive_complexity)]
pub(super) fn try_handle_pvp_cross_modes_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    if matches!(m, "CGCBBoss.getBaseInfo" | "cGCBBoss.getBaseInfo")
        && !ctx
            .store
            .get_player(ctx.uid)
            .is_some_and(|p| p.event_state.contains_key("clean_battle_boss"))
    {
        return None;
    }

    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;

    if let Some(sub) = m.strip_prefix("trialRoad.") {
        let state_key = if is_tm {
            "trial_road_state_tm"
        } else {
            "trial_road_state_main"
        };
        return match sub {
            "getInfo" => {
                let Some(p) = ctx.store.get_player(uid) else {
                    return rpc_err("player_missing");
                };
                if let Some(st) = p13_state_ref(p, state_key).filter(|st| st.contains_key("va_map"))
                {
                    return rpc_ok(build_trial_road_info_value(st, now_ts));
                }
                ctx.mutate_quiet(|p| {
                    let mut st = p13_load_state(p, state_key);
                    if !st.contains_key("va_map") {
                        st.insert("va_map".into(), build_trial_road_map_json(p.fc, p.level));
                        st.insert("hp".into(), PlayerJson::from(3u32));
                        st.insert(
                            "va_task".into(),
                            PlayerJson::Object(BTreeMap::from([
                                ("typeData".into(), PlayerJson::empty_object()),
                                ("rewardData".into(), PlayerJson::empty_object()),
                            ])),
                        );
                    }
                    let ret = build_trial_road_info_value(&st, now_ts);
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    Ok(ret)
                })
            }
            "getEnemyInfo" => {
                let road_id = arg_i64(req, 0).unwrap_or(1).clamp(1, 3) as u32;
                let pos = arg_i64(req, 1).unwrap_or(1).clamp(1, 5) as u32;
                ctx.read_profile(|p| {
                    let st = p13_load_state(p, state_key);
                    let node = st
                        .get("va_map")
                        .and_then(|m| m.get(&road_id.to_string()))
                        .and_then(|r| r.get(&pos.to_string()));
                    let htid = node
                        .and_then(|n| n.get("htid"))
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(10_001) as i32;
                    let ev = node
                        .and_then(|n| n.get("evolve_level"))
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(1) as i32;
                    let sc = node
                        .and_then(|n| n.get("score"))
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(100) as i32;
                    vmap!(
                        "errCode" => "ok",
                        "data" => vmap!(
                            "score" => sc,
                            "formation" => Value::map([(
                                "1".to_string(),
                                vmap!("htid" => htid, "evolve_level" => ev, "dress_id" => 1),
                            )]),
                        ),
                    )
                })
            }
            "attack" => {
                let road_id = arg_i64(req, 0).unwrap_or(1) as u32;
                let pos = arg_i64(req, 1).unwrap_or(1) as u32;
                if !(1..=3).contains(&road_id) || !(1..=5).contains(&pos) {
                    return rpc_err("invalid_trial_target");
                }
                let Some((atk, mut st)) = p13_prepare_attacker(ctx, state_key) else {
                    return rpc_err("player_missing");
                };
                let PreparedAttacker {
                    level: atk_lv,
                    fc: atk_fc,
                    team1,
                    u1,
                    ..
                } = atk;
                if !st.contains_key("va_map") {
                    st.insert("va_map".into(), build_trial_road_map_json(atk_fc, atk_lv));
                }
                let hp = st
                    .get("hp")
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(3)
                    .max(0) as u32;
                if hp == 0 {
                    return rpc_err("trial_no_hp");
                }
                let old_map_json = st
                    .get("va_map")
                    .cloned()
                    .unwrap_or_else(|| build_trial_road_map_json(atk_fc, atk_lv));
                if pos > 1 {
                    let prev_pass = old_map_json
                        .get(&road_id.to_string())
                        .and_then(|r| r.get(&(pos - 1).to_string()))
                        .and_then(|n| n.get("is_pass"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    if prev_pass == 0 {
                        return rpc_err("trial_pos_locked");
                    }
                }

                let default_node_uid = u64::from(900_000 + road_id * 10 + pos);
                let node_uid_or_pid = old_map_json
                    .get(&road_id.to_string())
                    .and_then(|r| r.get(&pos.to_string()))
                    .and_then(|n| n.get("uid").or_else(|| n.get("pid")))
                    .and_then(PlayerJson::as_u64)
                    .filter(|&id| id != uid)
                    .unwrap_or(default_node_uid);
                let monster_lv = (road_id * 4 + pos * 3).max(1);
                let strongh_id = 520_000 + road_id * 100 + pos;
                let hid_base = 94_000_000 + u64::from(road_id * 10 + pos) * 10;
                let guard_name = format!("ThíLuyện_{road_id}_{pos}");
                let opp = build_pvp_combat_opponent(
                    ctx,
                    node_uid_or_pid,
                    hid_base,
                    PvpGuardFallback {
                        dto_uid: default_node_uid,
                        stronghold_id: strongh_id,
                        hid_base,
                        uname: &guard_name,
                        utid: None,
                        level: monster_lv,
                        fight_force: u64::from(monster_lv) * 3_000,
                        dress_id: 1,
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
                ctx.gameplay.copy.record_battle(sim.clone());

                let is_win = sim.is_win;
                let prev_score = st.get("score").and_then(PlayerJson::as_i64).unwrap_or(0);
                let score_change: i32 = if is_win { 100 } else { -40 };
                let new_score = (prev_score + i64::from(score_change)).max(0) as i32;
                let new_hp = if is_win { hp } else { hp.saturating_sub(1) };

                let mut new_map_json = old_map_json.clone();
                if is_win {
                    if let Some(node) = new_map_json
                        .as_object_mut()
                        .and_then(|m| m.get_mut(&road_id.to_string()))
                        .and_then(PlayerJson::as_object_mut)
                        .and_then(|r| r.get_mut(&pos.to_string()))
                        .and_then(PlayerJson::as_object_mut)
                    {
                        node.insert("status".into(), PlayerJson::from(1u32));
                        node.insert("is_pass".into(), PlayerJson::from(1u32));
                    }
                }

                let mut task_obj = st
                    .get("va_task")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                let mut type_data = task_obj
                    .get("typeData")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                let read_cnt = |m: &BTreeMap<String, PlayerJson>, k: &str| {
                    m.get(k)
                        .and_then(|v| {
                            v.as_u64()
                                .or_else(|| v.get("num").and_then(PlayerJson::as_u64))
                        })
                        .unwrap_or(0)
                };
                let atk_cnt = read_cnt(&type_data, "1") + 1;
                type_data.insert(
                    "1".into(),
                    PlayerJson::Object(BTreeMap::from([("num".into(), PlayerJson::from(atk_cnt))])),
                );
                if is_win {
                    let win_cnt = read_cnt(&type_data, "2") + 1;
                    type_data.insert(
                        "2".into(),
                        PlayerJson::Object(BTreeMap::from([(
                            "num".into(),
                            PlayerJson::from(win_cnt),
                        )])),
                    );
                }
                task_obj.insert("typeData".into(), PlayerJson::Object(type_data.clone()));
                task_obj
                    .entry("rewardData".into())
                    .or_insert_with(|| PlayerJson::Array(Vec::new()));

                let mut records = st
                    .get("records")
                    .and_then(PlayerJson::as_array)
                    .map(<[PlayerJson]>::to_vec)
                    .unwrap_or_default();
                push_capped_history(
                    &mut records,
                    PlayerJson::Object(BTreeMap::from([
                        ("brid".into(), PlayerJson::from(brid)),
                        ("scoreChange".into(), PlayerJson::from(score_change)),
                        ("time".into(), PlayerJson::from(now_ts)),
                        ("result".into(), PlayerJson::from(i32::from(is_win))),
                    ])),
                );

                st.insert("score".into(), PlayerJson::from(new_score));
                st.insert("hp".into(), PlayerJson::from(new_hp));
                st.insert("attack_time".into(), PlayerJson::from(now_ts));
                st.insert("va_map".into(), new_map_json.clone());
                st.insert("va_task".into(), PlayerJson::Object(task_obj.clone()));
                st.insert("records".into(), PlayerJson::Array(records));

                let copper_gain = if is_win { 5_000u64 } else { 0 };
                if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    if copper_gain > 0 {
                        p.grant_currency(CurrencyType::Copper, copper_gain, now_ts);
                    }
                    Ok(())
                }) {
                    return rpc_err(map_player_err(e));
                }

                let (fight_ret, battle_zlib) = sim.to_both_report_bytes();
                let va_task_val = vmap!(
                    "typeData" => player_json_to_amf3(&PlayerJson::Object(type_data)),
                    "rewardData" => trial_road_reward_data_amf3(Some(&PlayerJson::Object(task_obj))),
                );
                ctx.finish_sync(
                    None,
                    &[],
                    copper_gain > 0,
                    Vec::new(),
                    Vec::new(),
                    false,
                    |_| {
                        vmap!(
                            "errCode" => "ok",
                            "result" => i32::from(is_win),
                            "is_win" => is_win,
                            "hp" => new_hp as i32,
                            "score" => new_score,
                            "scoreChange" => score_change,
                            "brid" => brid,
                            "battle" => Value::ByteArray(battle_zlib.clone()),
                            "battleRecord" => Value::ByteArray(battle_zlib),
                            "fightRet" => Value::ByteArray(fight_ret),
                            "addFirst" => 0,
                            "va_map_arr" => Value::dense_array(vec![
                                player_json_to_amf3(&old_map_json),
                                player_json_to_amf3(&new_map_json),
                            ]),
                            "va_task" => va_task_val,
                        )
                    },
                )
            }
            "refresh" | "repel" => {
                let is_repel = sub == "repel";
                ctx.mutate_quiet(|p| {
                    let mut st = p13_load_state(p, state_key);
                    let map_json = build_trial_road_map_json(p.fc, p.level);
                    st.insert("va_map".into(), map_json.clone());
                    if is_repel {
                        st.insert("hp".into(), PlayerJson::from(3u32));
                        let rf = st
                            .get("repel_free_num")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0);
                        st.insert("repel_free_num".into(), PlayerJson::from(rf + 1));
                    } else {
                        let rf = st
                            .get("refresh_free_num")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0);
                        st.insert("refresh_free_num".into(), PlayerJson::from(rf + 1));
                        st.insert("refresh_enemy_time".into(), PlayerJson::from(now_ts));
                    }
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    Ok(vmap!("errCode" => "ok", "va_map" => player_json_to_amf3(&map_json)))
                })
            }
            "getTaskList" => ctx.read_profile(|p| {
                let st = p13_load_state(p, state_key);
                let td = st
                    .get("va_task")
                    .and_then(|t| t.get("typeData"))
                    .filter(|v| v.as_object().is_some_and(|m| !m.is_empty()))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array);
                let rd = trial_road_reward_data_amf3(st.get("va_task"));
                vmap!("errCode" => "ok", "va_task" => vmap!("typeData" => td, "rewardData" => rd))
            }),
            "recieveTaskReward" => {
                let task_id = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
                ctx.mutate_sync_user(
                    |p| {
                        let mut st = p13_load_state(p, state_key);
                        let task_obj = st
                            .entry("va_task".into())
                            .or_insert_with(PlayerJson::empty_object)
                            .as_object_mut()
                            .expect("obj");
                        let mut claimed: Vec<u32> = match task_obj.get("rewardData") {
                            Some(PlayerJson::Array(arr)) => arr
                                .iter()
                                .filter_map(PlayerJson::as_u64)
                                .map(|v| v as u32)
                                .collect(),
                            Some(PlayerJson::Object(map)) => {
                                map.keys().filter_map(|k| k.parse::<u32>().ok()).collect()
                            }
                            _ => Vec::new(),
                        };
                        if claimed.contains(&task_id) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        claimed.push(task_id);
                        task_obj.insert(
                            "rewardData".into(),
                            PlayerJson::Array(claimed.into_iter().map(PlayerJson::from).collect()),
                        );
                        p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                        p.grant_currency(CurrencyType::Copper, 10_000, now_ts);
                        Ok(())
                    },
                    |_, ()| Value::String("ok".into()),
                )
            }
            "getScoreRecord" => ctx.read_profile(|p| {
                p13_load_state(p, state_key)
                    .get("records")
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array)
            }),
            "getRankList" => {
                let mut rows: Vec<(i64, Value)> = ctx
                    .store
                    .all_players()
                    .map(|p| {
                        let sc = p13_load_state(p, state_key)
                            .get("score")
                            .and_then(PlayerJson::as_i64)
                            .unwrap_or(0);
                        (
                            sc,
                            vmap!(
                                "uid" => p.uid,
                                "pid" => p.pid.parse::<i64>().unwrap_or(p.uid as i64).max(0) as u64,
                                "server_id" => p.server_id as i32,
                                "uname" => p.uname.clone(),
                                "utid" => p.utid as i32,
                                "level" => p.level as i32,
                                "fight_force" => p.fc,
                                "score" => sc as i32,
                            ),
                        )
                    })
                    .collect();
                rows.sort_by_key(|a| std::cmp::Reverse(a.0));
                let my_rank = rows
                    .iter()
                    .position(|(_, v)| {
                        v.get_field("uid").and_then(Value::as_i64) == Some(uid as i64)
                    })
                    .map_or(1, |i| i + 1) as i32;
                let list: Vec<Value> = rows
                    .into_iter()
                    .enumerate()
                    .map(|(i, (_, mut v))| {
                        if let Value::Array { ref mut assoc, .. } = v {
                            assoc.push(("rank".into(), Value::Int((i + 1) as i32)));
                        }
                        v
                    })
                    .collect();
                rpc_ok(vmap!("myRank" => my_rank, "list" => Value::dense_array(list)))
            }
            "getRankEnemyInfo" => {
                let target_uid = arg_i64(req, 1)
                    .or_else(|| arg_i64(req, 0))
                    .unwrap_or(uid as i64)
                    .max(1) as u64;
                let target_p = resolve_player_by_uid_or_pid(ctx.store, target_uid)
                    .or_else(|| ctx.store.get_player(uid));
                let Some(tp) = target_p else {
                    return rpc_err("player_missing");
                };
                let dto = player_json_to_amf3(&tp.to_vnsg2_other_position_info());
                rpc_ok(vmap!("errCode" => "ok", "data" => dto))
            }
            _ => None,
        };
    }

    let frag_sub = m
        .strip_prefix("fragseize.")
        .map(|s| ("frag", s))
        .or_else(|| m.strip_prefix("robtreasure.").map(|s| ("robtreas", s)))
        .or_else(|| m.strip_prefix("rob.").map(|s| ("plunder", s)));

    if let Some((ns, sub)) = frag_sub {
        let state_key = if is_tm {
            "fragseize_state_tm"
        } else {
            "fragseize_state_main"
        };
        return match (ns, sub) {
            ("plunder", "getBaseData") => ctx.read_profile(|p| {
                let st = p13_load_state(p, state_key);
                let buy = st.get("buy_rob_times").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                let used = st.get("rob_used").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                let limit = 15i32;
                let avail = (limit + buy * 5 - used).max(0);
                vmap!(
                    "rob_limit" => limit,
                    "buy_rob_times" => buy,
                    "available_rob_times" => avail,
                )
            }),
            ("plunder", "enterCastle" | "leaveCastle") => rpc_ok_str(),
            ("plunder", "buyRobTimes") => {
                let cnt = arg_i64(req, 0).unwrap_or(1).clamp(1, 20) as u64;
                ctx.mutate_sync_user(
                    |p| {
                        p.consume_currency(CurrencyType::Gold, 20 * cnt, now_ts)?;
                        let mut st = p13_load_state(p, state_key);
                        let buy = st.get("buy_rob_times").and_then(PlayerJson::as_u64).unwrap_or(0);
                        st.insert("buy_rob_times".into(), PlayerJson::from(buy + cnt));
                        p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                        Ok(())
                    },
                    |_, ()| Value::String("ok".into()),
                )
            }
            ("plunder", "getBattleRecord") => ctx.read_profile(|p| {
                p13_load_state(p, state_key)
                    .get("battle_records")
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array)
            }),
            ("plunder", "search") => {
                let peers: Vec<Value> = ctx
                    .store
                    .all_players()
                    .filter(|p| p.uid != uid)
                    .take(3)
                    .map(|p| {
                        vmap!(
                            "uid" => p.uid,
                            "uname" => p.uname.clone(),
                            "utid" => p.utid as i32,
                            "level" => p.level as i32,
                            "fight_force" => p.fc,
                            "copper" => 12_000,
                            "frag_id" => 183_001,
                        )
                    })
                    .collect();
                let target = peers.into_iter().next().unwrap_or_else(|| {
                    vmap!(
                        "uid" => 950_001,
                        "uname" => "ThươngĐộiThủVệ",
                        "utid" => 1,
                        "level" => 10,
                        "fight_force" => 5_000,
                        "copper" => 10_000,
                        "frag_id" => 183_001,
                    )
                });
                rpc_ok(target)
            }
            (_, "getInfo" | "getBaseData") => ctx.read_profile(|p| {
                let st = p13_load_state(p, state_key);
                let avoid_until = st.get("avoid_until").and_then(PlayerJson::as_u64).unwrap_or(0);
                let frag_entries: Vec<(String, Value)> = p
                    .inventory
                    .bags
                    .get(&BagType::TreasureFragment)
                    .map(|m| {
                        m.values()
                            .map(|it| (it.item_template_id.to_string(), Value::Int(it.item_num as i32)))
                            .collect()
                    })
                    .unwrap_or_default();
                vmap!(
                    "ret" => "ok",
                    "avoid_time" => avoid_until,
                    "free_avoid_num" => st.get("free_avoid_num").and_then(PlayerJson::as_i64).unwrap_or(0) as i32,
                    "gold_avoid_num" => st.get("gold_avoid_num").and_then(PlayerJson::as_i64).unwrap_or(0) as i32,
                    "rob_num" => st.get("rob_used").and_then(PlayerJson::as_i64).unwrap_or(0) as i32,
                    "frag_list" => if frag_entries.is_empty() {
                        Value::empty_array()
                    } else {
                        Value::map(frag_entries)
                    },
                )
            }),
            (_, "getRecList" | "getTargetList" | "getEnemyList" | "getRobTreasureList") => {
                let frag_tid = p13_normalize_frag_tid(arg_i64(req, 0).unwrap_or(183_001).max(0) as u32);
                let mut list: Vec<Value> = ctx
                    .store
                    .all_players()
                    .filter(|p| {
                        if p.uid == uid {
                            return false;
                        }
                        let avoid = p13_load_state(p, state_key)
                            .get("avoid_until")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0);
                        avoid <= now_ts
                    })
                    .take(4)
                    .map(|p| {
                        vmap!(
                            "uid" => p.uid,
                            "uname" => p.uname.clone(),
                            "utid" => p.utid as i32,
                            "level" => p.level as i32,
                            "vip" => p.vip as i32,
                            "fight_force" => p.fc,
                            "is_npc" => 0,
                            "ratio" => 80,
                            "frag_id" => frag_tid as i32,
                        )
                    })
                    .collect();
                for npc_idx in 1..=3u32 {
                    list.push(vmap!(
                        "uid" => (950_100 + npc_idx) as i32,
                        "uname" => format!("ĐoạtBảoNPC_{npc_idx}"),
                        "utid" => 1,
                        "level" => (10 + npc_idx * 2) as i32,
                        "vip" => 0,
                        "fight_force" => (4_000 + npc_idx * 1_500) as i32,
                        "is_npc" => 1,
                        "ratio" => 100,
                        "frag_id" => frag_tid as i32,
                    ));
                }
                rpc_ok(Value::dense_array(list))
            }
            (
                _,
                "seize" | "rob" | "attack" | "robTreasure" | "robTreasureNum" | "quickRob" | "startRob"
                | "revenge",
            ) => {
                let a0 = arg_i64(req, 0).unwrap_or(0).max(0) as u64;
                let a1 = arg_i64(req, 1).unwrap_or(0).max(0) as u64;
                let (target_uid, frag_tid) = if (180_001..=196_406).contains(&(a0 as u32)) && a1 > 0 {
                    (a1, p13_normalize_frag_tid(a0 as u32))
                } else {
                    let ft = if a1 > 0 {
                        p13_normalize_frag_tid(a1 as u32)
                    } else if (180_001..=196_406).contains(&(a0 as u32)) {
                        p13_normalize_frag_tid(a0 as u32)
                    } else {
                        183_001
                    };
                    let tu = if (180_001..=196_406).contains(&(a0 as u32)) && a1 == 0 {
                        950_101
                    } else if a0 > 0 {
                        a0
                    } else {
                        950_101
                    };
                    (tu, ft)
                };
                if target_uid == uid {
                    return rpc_err("cannot_rob_self");
                }
                let rob_times = if matches!(sub, "robTreasureNum" | "quickRob") {
                    arg_i64(req, 2).unwrap_or(1).clamp(1, 5) as u32
                } else {
                    1
                };

                let Some((atk, st)) = p13_prepare_attacker(ctx, state_key) else {
                    return rpc_err("player_missing");
                };
                let PreparedAttacker { level: atk_lv, energy: atk_energy, team1, u1, .. } = atk;
                if ns == "plunder" {
                    let buy = st.get("buy_rob_times").and_then(PlayerJson::as_i64).unwrap_or(0);
                    let used = st.get("rob_used").and_then(PlayerJson::as_i64).unwrap_or(0);
                    if 15 + buy * 5 - used <= 0 {
                        return rpc_err("no_rob_times");
                    }
                } else if atk_energy < 2 * u64::from(rob_times) {
                    return rpc_err("insufficient_currency:energy");
                }

                if let Some(def_p) = resolve_player_by_uid_or_pid(ctx.store, target_uid) {
                    if def_p.uid == uid {
                        return rpc_err("cannot_rob_self");
                    }
                    let avoid_until = p13_state_ref(def_p, state_key)
                        .and_then(|m| m.get("avoid_until"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    if avoid_until > now_ts {
                        return rpc_err("target_in_avoid_war");
                    }
                }

                let npc_lv = atk_lv.saturating_sub(1).max(1);
                let opp = build_pvp_combat_opponent(
                    ctx,
                    target_uid,
                    95_000_000,
                    PvpGuardFallback {
                        dto_uid: target_uid,
                        stronghold_id: 100_102,
                        hid_base: 95_100_000,
                        uname: "Đoạt Bảo Thủ Vệ",
                        utid: None,
                        level: npc_lv,
                        fight_force: u64::from(npc_lv) * 2_000,
                        dress_id: 0,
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
                ctx.gameplay.copy.record_battle(sim.clone());

                let is_win = sim.is_win;
                if is_win {
                    if let Some(real_def_uid) = opp.resolved_uid {
                        let _ = ctx.store.mutate_player(real_def_uid, now_ts, |tp| {
                            if tp.inventory.count_by_template(frag_tid) > 0 {
                                let _ = tp.remove_item_by_template_with_delta(frag_tid, 1);
                            }
                            Ok(())
                        });
                    }
                }

                let copper_gain = if is_win { 3_500 * u64::from(rob_times) } else { 500 };
                let exp_gain = 120 * u64::from(rob_times);
                let (raw_rep, zlib_rep) = sim.to_both_report_bytes();
                let fight_ret = Value::ByteArray(raw_rep);
                let battle_rec = Value::ByteArray(zlib_rep);

                ctx.mutate_sync(
                    |p| {
                        if ns == "plunder" {
                            let mut pst = p13_load_state(p, state_key);
                            let used = pst.get("rob_used").and_then(PlayerJson::as_u64).unwrap_or(0);
                            pst.insert("rob_used".into(), PlayerJson::from(used + 1));
                            let mut recs = pst
                                .get("battle_records")
                                .and_then(PlayerJson::as_array)
                                .map(<[PlayerJson]>::to_vec)
                                .unwrap_or_default();
                            push_capped_history(
                                &mut recs,
                                PlayerJson::Object(BTreeMap::from([
                                    ("brid".into(), PlayerJson::from(brid)),
                                    ("target_uid".into(), PlayerJson::from(target_uid)),
                                    ("is_win".into(), PlayerJson::from(is_win)),
                                    ("time".into(), PlayerJson::from(now_ts)),
                                ])),
                            );
                            pst.insert("battle_records".into(), PlayerJson::Array(recs));
                            p.va_config.insert(state_key.into(), PlayerJson::Object(pst));
                        } else {
                            p.consume_currency(CurrencyType::Energy, 2 * u64::from(rob_times), now_ts)?;
                            let mut pst = p13_load_state(p, state_key);
                            let used = pst.get("rob_used").and_then(PlayerJson::as_u64).unwrap_or(0);
                            pst.insert("rob_used".into(), PlayerJson::from(used + u64::from(rob_times)));
                            p.va_config.insert(state_key.into(), PlayerJson::Object(pst));
                        }
                        p.grant_currency(CurrencyType::Copper, copper_gain, now_ts);
                        let mut delta = BagDelta::new();
                        if is_win {
                            delta = p.add_item_with_delta(frag_tid, 1, now_ts)?.1;
                        }
                        Ok((delta, ()))
                    },
                    |_, ()| {
                        let drop = if is_win {
                            Value::dense_array(vec![Value::dense_array(vec![
                                Value::Int(4),
                                Value::Int(frag_tid as i32),
                                Value::Int(1),
                            ])])
                        } else {
                            Value::empty_array()
                        };
                        vmap!(
                            "ret" => "ok",
                            "is_win" => is_win,
                            "result" => i32::from(is_win),
                            "isRobSuccess" => is_win,
                            "frag_id" => if is_win { frag_tid as i32 } else { 0 },
                            "copper" => copper_gain,
                            "exp" => exp_gain,
                            "appraisal" => sim.appraisal as i32,
                            "drop" => drop,
                            "brid" => brid,
                            "fightRet" => fight_ret,
                            "battleRecord" => battle_rec,
                        )
                    },
                )
            }
            (_, "fuse" | "compose") => {
                let raw_tid = arg_i64(req, 0).unwrap_or(180_001).max(1) as u32;
                let treas_tid = if (180_001..=182_999).contains(&raw_tid) { raw_tid } else { 180_001 };
                let frag_base = p13_normalize_frag_tid(treas_tid);
                ctx.mutate_sync(
                    |p| {
                        if p.inventory.count_by_template(frag_base) == 0 {
                            return Err(PlayerError::InsufficientItemCount {
                                template_id: frag_base,
                                available: 0,
                                required: 1,
                            });
                        }
                        let (_, mut d) = p.remove_item_by_template_with_delta(frag_base, 1)?;
                        let (_, d_add) = p.add_item_with_delta(treas_tid, 1, now_ts)?;
                        d.merge(d_add);
                        Ok((d, ()))
                    },
                    |_, ()| vmap!("ret" => "ok", "item_template_id" => treas_tid as i32),
                )
            }
            (_, "refuseWar" | "avoid") => {
                let use_gold = arg_i64(req, 0).unwrap_or(0) != 0;
                ctx.mutate_sync_user(
                    |p| {
                        if use_gold {
                            p.consume_currency(CurrencyType::Gold, 20, now_ts)?;
                        }
                        let mut st = p13_load_state(p, state_key);
                        st.insert("avoid_until".into(), PlayerJson::from(now_ts + 3_600));
                        p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                        Ok(())
                    },
                    |_, ()| vmap!("ret" => "ok", "avoid_time" => now_ts + 3_600),
                )
            }
            (_, "sendResult") => rpc_ok_str(),
            _ => None,
        };
    }

    let boss_sub = m
        .strip_prefix("clanBattleBoss.")
        .or_else(|| m.strip_prefix("CGCBBoss."))
        .or_else(|| m.strip_prefix("cGCBBoss."));

    if let Some(sub) = boss_sub {
        let p_state_key = if is_tm {
            "clan_battle_boss_pstate_tm"
        } else {
            "clan_battle_boss_pstate_main"
        };
        let eff_guild_id = {
            let Some(caller_ref) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            if is_tm {
                caller_ref.cross_guild_id.max(caller_ref.guild_id).max(1)
            } else {
                caller_ref.guild_id.max(caller_ref.cross_guild_id).max(1)
            }
        };
        let guild_key = eff_guild_id.to_string();

        return match sub {
            "getInfo" | "getBaseInfo" => {
                let mut kv_root = load_clan_boss_kv(ctx.store, is_tm);
                let (g_entry, inserted) = ensure_guild_boss_entry(&mut kv_root, &guild_key);
                if inserted {
                    save_clan_boss_kv(ctx.store, is_tm, &kv_root, now_ts);
                }

                let active_boss_id = g_entry
                    .get("active_boss_id")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(u64::from(CLAN_BOSS_IDS[0]))
                    as u32;
                let boss_idx = CLAN_BOSS_IDS
                    .iter()
                    .position(|&b| b == active_boss_id)
                    .unwrap_or(0);
                let max_hp = CLAN_BOSS_MAX_HPS[boss_idx];
                let hp_obj = g_entry.get("boss_hp").and_then(PlayerJson::as_object);
                let cur_hp = hp_obj
                    .and_then(|m| m.get(&active_boss_id.to_string()))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(max_hp);
                let total_damage = g_entry
                    .get("total_damage")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                let guild_integral = g_entry
                    .get("integral")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                let my_damage = g_entry
                    .get("member_damage")
                    .and_then(|m| m.get(&uid.to_string()))
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);

                let caller_snap = ctx.store.get_player(uid).expect("checked");
                let pst = p13_state_ref(caller_snap, p_state_key);
                let used = pst
                    .and_then(|m| m.get("used"))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0) as i32;
                let vip_buy = pst
                    .and_then(|m| m.get("vip_buy"))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0) as i32;
                let free = 5i32;
                let all = (free + vip_buy - used).max(0);
                let my_integral = pst
                    .and_then(|m| m.get("integral"))
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(my_damage / 10);

                let bosses_entries: Vec<(String, Value)> = CLAN_BOSS_IDS
                    .iter()
                    .enumerate()
                    .map(|(idx, &bid)| {
                        let mhp = CLAN_BOSS_MAX_HPS[idx];
                        let chp = hp_obj
                            .and_then(|m| m.get(&bid.to_string()))
                            .and_then(PlayerJson::as_i64)
                            .unwrap_or(mhp);
                        (
                            bid.to_string(),
                            vmap!(
                                "boss_id" => bid as i32,
                                "cur_hp" => chp as u64,
                                "max_hp" => mhp as u64,
                                "is_dead" => chp <= 0,
                            ),
                        )
                    })
                    .collect();

                rpc_ok(vmap!(
                    "ret" => "ok",
                    "guild_id" => eff_guild_id,
                    "boss_id" => active_boss_id as i32,
                    "boss_index" => (boss_idx + 1) as i32,
                    "cur_hp" => cur_hp.max(0) as u64,
                    "max_hp" => max_hp as u64,
                    "total_damage" => total_damage,
                    "my_damage" => my_damage,
                    "integral" => my_integral,
                    "self_rank" => 1,
                    "self_rank_in_guild" => 1,
                    "lastRefreshRobListTime" => now_ts,
                    "lastRefreshRevengeListTime" => now_ts,
                    "buff" => Value::empty_array(),
                    "boss_num" => vmap!("all" => all, "free" => free, "vip_buy" => vip_buy, "gift" => 0, "used" => used),
                    "plunder_num" => vmap!("all" => 5, "free" => 5, "vip_buy" => 0, "gift" => 0, "used" => 0),
                    "revenge_num" => vmap!("all" => 5, "free" => 5, "vip_buy" => 0, "gift" => 0, "used" => 0),
                    "cross_guild" => vmap!("guild_id" => eff_guild_id, "integral" => guild_integral, "buff" => Value::empty_array()),
                    "match_cross_guild" => vmap!("guild_id" => eff_guild_id + 1, "integral" => 0, "buff" => Value::empty_array()),
                    "buy_num" => caller_snap.event_state.get("clean_battle_boss").and_then(PlayerJson::as_object).and_then(|m| m.get("buy_num")).map_or_else(Value::empty_array, player_json_to_amf3),
                    "buy_gift_info" => caller_snap.event_state.get("clean_battle_boss").and_then(PlayerJson::as_object).and_then(|m| m.get("buy_gift_info")).map_or_else(Value::empty_array, player_json_to_amf3),
                    "bosses" => Value::map(bosses_entries),
                ))
            }
            "attack" | "attackBoss" | "attackNpc" | "quickAttack" => {
                let Some((atk, pst)) = p13_prepare_attacker(ctx, p_state_key) else {
                    return rpc_err("player_missing");
                };
                let PreparedAttacker { team1, u1, .. } = atk;
                let used = pst.get("used").and_then(PlayerJson::as_i64).unwrap_or(0);
                let vip_buy = pst.get("vip_buy").and_then(PlayerJson::as_i64).unwrap_or(0);
                if 5 + vip_buy - used <= 0 {
                    return rpc_err("no_boss_challenge_times");
                }

                let mut kv_root = load_clan_boss_kv(ctx.store, is_tm);
                let (mut g_entry, _) = ensure_guild_boss_entry(&mut kv_root, &guild_key);
                let mut hp_map = g_entry
                    .get("boss_hp")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();

                let first_alive_idx = CLAN_BOSS_IDS
                    .iter()
                    .enumerate()
                    .find(|&(idx, &bid)| {
                        hp_map
                            .get(&bid.to_string())
                            .and_then(PlayerJson::as_i64)
                            .unwrap_or(CLAN_BOSS_MAX_HPS[idx])
                            > 0
                    })
                    .map(|(idx, _)| idx);
                let Some(boss_idx) = first_alive_idx else {
                    return rpc_err("all_clan_bosses_defeated");
                };
                let active_boss_id = CLAN_BOSS_IDS[boss_idx];

                if let Some(raw_bid) = arg_i64(req, 0).filter(|&v| v > 0) {
                    let req_bid = if (1..=5).contains(&raw_bid) {
                        CLAN_BOSS_IDS[(raw_bid - 1) as usize]
                    } else {
                        raw_bid as u32
                    };
                    if CLAN_BOSS_IDS.contains(&req_bid) && req_bid != active_boss_id {
                        return rpc_err("clan_boss_locked_or_defeated");
                    }
                }

                let max_hp = CLAN_BOSS_MAX_HPS[boss_idx];
                let cur_hp_before = hp_map
                    .get(&active_boss_id.to_string())
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(max_hp)
                    .clamp(1, max_hp);

                let boss_hid = 96_600_101 + boss_idx as u64;
                let boss_lv = (20 + boss_idx as u32 * 15).max(1);
                let mut boss_unit = gserver_gameplay::battle_copy::CombatUnit::monster(
                    boss_hid,
                    active_boss_id,
                    1,
                    boss_lv,
                );
                boss_unit.max_hp = max_hp;
                boss_unit.cur_hp = cur_hp_before;

                let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                    0,
                    &format!("BossQuânĐoàn_{active_boss_id}"),
                    boss_lv,
                    0,
                    max_hp as u64,
                    0,
                );
                let brid = ctx.gameplay.copy.alloc_brid();
                let team2 = vec![boss_unit];
                let sim = gserver_gameplay::battle_copy::simulate_battle_with_extra(
                    brid,
                    false,
                    &team1,
                    &team2,
                    u1,
                    u2,
                    &[],
                    BTreeMap::new(),
                );
                ctx.gameplay.copy.record_battle(sim.clone());

                let raw_dmg: i64 = sim
                    .steps
                    .iter()
                    .filter(|s| s.defender_hid == boss_hid)
                    .map(|s| s.damage)
                    .sum();
                let damage_dealt = raw_dmg.clamp(1, cur_hp_before) as u64;
                let cur_hp_after = (cur_hp_before - damage_dealt as i64).max(0);
                let is_kill = cur_hp_after == 0;
                let next_active_boss = if is_kill && boss_idx + 1 < CLAN_BOSS_IDS.len() {
                    CLAN_BOSS_IDS[boss_idx + 1]
                } else {
                    active_boss_id
                };

                hp_map.insert(active_boss_id.to_string(), PlayerJson::from(cur_hp_after));
                let prev_total = g_entry
                    .get("total_damage")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                let new_total = prev_total.saturating_add(damage_dealt);
                let add_integral = (damage_dealt / 10).max(10) + if is_kill { 500 } else { 0 };
                let prev_g_int = g_entry
                    .get("integral")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);

                let mut member_dmg = g_entry
                    .get("member_damage")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                let my_new_dmg = member_dmg
                    .get(&uid.to_string())
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0)
                    .saturating_add(damage_dealt);
                member_dmg.insert(uid.to_string(), PlayerJson::from(my_new_dmg));

                g_entry.insert("active_boss_id".into(), PlayerJson::from(next_active_boss));
                g_entry.insert("boss_hp".into(), PlayerJson::Object(hp_map));
                g_entry.insert("total_damage".into(), PlayerJson::from(new_total));
                g_entry.insert(
                    "integral".into(),
                    PlayerJson::from(prev_g_int + add_integral),
                );
                g_entry.insert("member_damage".into(), PlayerJson::Object(member_dmg));
                kv_root.insert(guild_key, PlayerJson::Object(g_entry));
                save_clan_boss_kv(ctx.store, is_tm, &kv_root, now_ts);

                let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                    let mut st = p13_load_state(p, p_state_key);
                    st.insert("used".into(), PlayerJson::from(used + 1));
                    let prev_int = st.get("integral").and_then(PlayerJson::as_u64).unwrap_or(0);
                    st.insert("integral".into(), PlayerJson::from(prev_int + add_integral));
                    st.insert("last_damage".into(), PlayerJson::from(damage_dealt));
                    p.va_config
                        .insert(p_state_key.into(), PlayerJson::Object(st));
                    p.grant_currency(
                        CurrencyType::ClanContri,
                        100 + if is_kill { 300 } else { 0 },
                        now_ts,
                    );
                    p.grant_currency(CurrencyType::Copper, 10_000, now_ts);
                    Ok(())
                });

                let (fight_ret, battle_zlib) = sim.to_both_report_bytes();
                let atk_amf = dto_to_amf3(&sim.server_attack_dto, false);
                let user_info = atk_amf
                    .get_field("userInfo")
                    .cloned()
                    .unwrap_or_else(Value::empty_array);
                let battle_info = atk_amf
                    .get_field("battleInfo")
                    .cloned()
                    .unwrap_or_else(Value::empty_array);

                ctx.finish_sync(None, &[], true, Vec::new(), Vec::new(), false, |_| {
                    vmap!(
                        "ret" => "ok",
                        "boss_id" => active_boss_id as i32,
                        "next_boss_id" => next_active_boss as i32,
                        "cur_hp" => cur_hp_after as u64,
                        "max_hp" => max_hp as u64,
                        "damage" => damage_dealt,
                        "total_damage" => new_total,
                        "my_damage" => my_new_dmg,
                        "is_kill" => is_kill,
                        "is_win" => is_kill || sim.is_win,
                        "result" => i32::from(is_kill || sim.is_win),
                        "addIntegral" => add_integral,
                        "brid" => brid,
                        "userInfo" => user_info,
                        "battleInfo" => battle_info,
                        "fightReport" => Value::ByteArray(battle_zlib.clone()),
                        "battleRecord" => Value::ByteArray(battle_zlib),
                        "fightRet" => Value::ByteArray(fight_ret),
                    )
                })
            }
            "pass" => ctx.read_profile(|p| {
                let st = p13_load_state(p, p_state_key);
                let dmg = st
                    .get("last_damage")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                let score = st.get("integral").and_then(PlayerJson::as_u64).unwrap_or(0);
                vmap!("ret" => "ok", "damage" => dmg, "score" => score)
            }),
            "buyNum" => {
                let cnt = arg_i64(req, 1)
                    .or_else(|| arg_i64(req, 0))
                    .unwrap_or(1)
                    .clamp(1, 20) as u64;
                ctx.mutate_sync_user(
                    |p| {
                        p.consume_currency(CurrencyType::Gold, 30 * cnt, now_ts)?;
                        let mut st = p13_load_state(p, p_state_key);
                        let vb = st.get("vip_buy").and_then(PlayerJson::as_u64).unwrap_or(0);
                        st.insert("vip_buy".into(), PlayerJson::from(vb + cnt));
                        p.va_config
                            .insert(p_state_key.into(), PlayerJson::Object(st));
                        Ok(())
                    },
                    |_, ()| Value::String("ok".into()),
                )
            }
            "useVoucher" | "useBuyGift" => rpc_ok_str(),
            "getRankList" | "getUserRankList" | "getGuildRankList" => {
                let kv_root = load_clan_boss_kv(ctx.store, is_tm);
                let member_dmg = kv_root
                    .get(&guild_key)
                    .and_then(|g| g.get("member_damage"))
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                let mut rows: Vec<(u64, Value)> = member_dmg
                    .iter()
                    .filter_map(|(u_str, d_val)| {
                        let m_uid = u_str.parse::<u64>().ok()?;
                        let dmg = d_val.as_u64().unwrap_or(0);
                        let p = ctx.store.get_player(m_uid)?;
                        Some((
                            dmg,
                            vmap!(
                                "uid" => m_uid,
                                "uname" => p.uname.clone(),
                                "utid" => p.utid as i32,
                                "level" => p.level as i32,
                                "fight_force" => p.fc,
                                "damage" => dmg,
                                "integral" => dmg / 10,
                            ),
                        ))
                    })
                    .collect();
                rows.sort_by_key(|a| std::cmp::Reverse(a.0));
                let list: Vec<Value> = rows
                    .into_iter()
                    .enumerate()
                    .map(|(idx, (_, mut v))| {
                        if let Value::Array { ref mut assoc, .. } = v {
                            assoc.push(("rank".into(), Value::Int((idx + 1) as i32)));
                        }
                        v
                    })
                    .collect();
                rpc_ok(Value::dense_array(list))
            }
            "getPvpList" => {
                rpc_ok(vmap!("lastRefreshTime" => now_ts, "data" => Value::empty_array()))
            }
            "getPvpRecords" => rpc_ok(Value::empty_array()),
            "attackUser" => {
                let target_pid_or_uid = arg_i64(req, 2).unwrap_or(960_001).max(1) as u64;
                let Some((atk, _)) = p13_prepare_attacker(ctx, p_state_key) else {
                    return rpc_err("player_missing");
                };
                let PreparedAttacker {
                    level: atk_lv,
                    team1,
                    u1,
                    ..
                } = atk;
                let opp = build_pvp_combat_opponent(
                    ctx,
                    target_pid_or_uid,
                    96_800_000,
                    PvpGuardFallback {
                        dto_uid: target_pid_or_uid,
                        stronghold_id: 100_101,
                        hid_base: 96_800_000,
                        uname: "ĐốiThủQuânĐoàn",
                        utid: None,
                        level: atk_lv.max(1),
                        fight_force: 5_000,
                        dress_id: 0,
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
                ctx.gameplay.copy.record_battle(sim.clone());
                let is_win = sim.is_win;
                let add_int = if is_win { 50 } else { 10 };
                let (fight_ret, battle_zlib) = sim.to_both_report_bytes();
                rpc_ok(vmap!(
                    "ret" => "ok",
                    "is_win" => is_win,
                    "result" => i32::from(is_win),
                    "addIntegral" => add_int,
                    "integral_2" => 100,
                    "subIntegral" => if is_win { 25 } else { 0 },
                    "brid" => brid,
                    "battle" => Value::ByteArray(battle_zlib.clone()),
                    "battleRecord" => Value::ByteArray(battle_zlib),
                    "fightRet" => Value::ByteArray(fight_ret),
                ))
            }
            _ => None,
        };
    }

    None
}
