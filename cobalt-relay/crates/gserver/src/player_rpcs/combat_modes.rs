use std::collections::BTreeMap;
use gserver_player::{
    BagDelta, BagType, CurrencyType, JsonValue as PlayerJson, PlayerError, PlayerProfile,
    PlayerStore,
};
use gserver_protocol::{RpcRequest, Value};
use crate::bridge::{dto_to_amf3, player_json_to_amf3, u64_to_amf3};
use super::ctx::*;

const CLAN_BOSS_IDS: [u32; 5] = [600_101, 600_102, 600_103, 600_104, 600_105];
const CLAN_BOSS_MAX_HPS: [i64; 5] = [30_000, 60_000, 100_000, 160_000, 250_000];

fn animal_copy_neighbors(pos: u32) -> &'static [u32] {
    match pos {
        0 => &[1, 2, 3],
        1 => &[4],
        2 => &[5],
        3 => &[6],
        4 => &[5, 7],
        5 => &[4, 6, 8],
        6 => &[5, 9],
        7 => &[8, 10],
        8 => &[7, 9, 11],
        9 => &[8, 12],
        10 => &[11],
        11 => &[10, 12],
        12 => &[11],
        _ => &[],
    }
}

#[allow(clippy::type_complexity)]
fn p13_prepare_attacker(
    ctx: &mut RpcCtx<'_>,
) -> Option<(
    PlayerProfile,
    gserver_gameplay::player::PlayerState,
    Vec<gserver_gameplay::battle_copy::CombatUnit>,
    gserver_gameplay::protocol::DtoValue,
)> {
    resync_gameplay_with_store(ctx.store, ctx.gameplay, ctx.data_store, ctx.uid);
    let snap = ctx.store.get_player(ctx.uid)?.clone();
    let gp = ctx.gameplay.players.get(&ctx.uid).cloned().unwrap_or_else(|| {
        gserver_gameplay::player::PlayerState::new(ctx.uid, &snap.uname, snap.level)
    });
    let team1 = gserver_gameplay::battle_copy::extract_player_combat_units(&gp);
    let u1 = gserver_gameplay::battle_copy::build_user_battle_dto_with_utid(
        ctx.uid,
        &snap.uname,
        snap.utid,
        snap.level,
        snap.vip,
        snap.fc.max(gp.fight_force()),
        snap.dress_id,
    );
    Some((snap, gp, team1, u1))
}

fn p13_enrich_attack_amf3(
    sim: &gserver_gameplay::battle_copy::SimulatedBattle,
    extra_fields: Vec<(&str, Value)>,
) -> Value {
    let mut base = dto_to_amf3(&sim.server_attack_dto, false);
    let fight_ret = Value::ByteArray(sim.to_amf3_report_bytes());
    let battle_rec = Value::ByteArray(sim.to_zlib_amf3_report_bytes());
    if let Value::Object(ref mut obj) = base {
        obj.dynamic_members.push(("ret".into(), Value::String("ok".into())));
        obj.dynamic_members.push(("is_win".into(), Value::Bool(sim.is_win)));
        obj.dynamic_members.push(("result".into(), Value::Int(i32::from(sim.is_win))));
        obj.dynamic_members.push(("appraisal".into(), Value::Int(sim.appraisal as i32)));
        obj.dynamic_members.push(("fightRet".into(), fight_ret));
        obj.dynamic_members.push(("battleRecord".into(), battle_rec));
        for (k, v) in extra_fields {
            obj.dynamic_members.retain(|(ek, _)| ek != k);
            obj.dynamic_members.push((k.into(), v));
        }
        return base;
    }
    let mut assoc = vec![
        ("ret".into(), Value::String("ok".into())),
        ("brid".into(), u64_to_amf3(sim.brid)),
        ("is_win".into(), Value::Bool(sim.is_win)),
        ("result".into(), Value::Int(i32::from(sim.is_win))),
        ("appraisal".into(), Value::Int(sim.appraisal as i32)),
        ("fightRet".into(), fight_ret),
        ("battleRecord".into(), battle_rec),
    ];
    if let Value::Array { assoc: ref old_assoc, .. } = base {
        for (k, v) in old_assoc {
            if !assoc.iter().any(|(ak, _)| ak == k) {
                assoc.push((k.clone(), v.clone()));
            }
        }
    }
    for (k, v) in extra_fields {
        assoc.retain(|(ek, _)| ek != k);
        assoc.push((k.into(), v));
    }
    Value::Array { dense: Vec::new(), assoc }
}

fn p13_load_state(p: &PlayerProfile, key: &str) -> BTreeMap<String, PlayerJson> {
    p.va_config
        .get(key)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default()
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

fn build_passcity_info_value(p: &PlayerProfile, state_key: &str) -> Value {
    let st = p13_load_state(p, state_key);
    let get_i32 = |k: &str, d: i32| st.get(k).and_then(PlayerJson::as_i64).map_or(d, |v| v as i32);
    let now_layer = get_i32("now_layer", 0);
    let max_layer = get_i32("max_layer", 0).max(now_layer);
    let saved_hp = st
        .get("hero_hp")
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default();
    let saved_rage = st
        .get("hero_rage")
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default();

    let mut arr_hero_entries = Vec::new();
    for (&slot, &hid) in &p.formation.position {
        if hid == 0 { continue; }
        let Some(h) = p.heroes.get(&hid) else { continue };
        let stats = p.compute_single_hero_combat_stats(h);
        let max_hp = stats.max_hp.max(1);
        let cur_hp = saved_hp
            .get(&hid.to_string())
            .and_then(PlayerJson::as_i64)
            .unwrap_or(max_hp)
            .clamp(0, max_hp);
        let cur_rage = saved_rage
            .get(&hid.to_string())
            .and_then(PlayerJson::as_i64)
            .unwrap_or(50)
            .clamp(0, 100) as i32;
        arr_hero_entries.push((
            slot.to_string(),
            vmap!(
                "hid" => hid,
                "htid" => h.htid as i32,
                "level" => h.level as i32,
                "evolve_level" => h.evolve_level as i32,
                "curHp" => cur_hp as u64,
                "currHp" => cur_hp as u64,
                "maxHp" => max_hp as u64,
                "curRage" => cur_rage,
                "position" => (slot.saturating_sub(1)) as i32,
            ),
        ));
    }
    let va_box_arr: Vec<Value> = st
        .get("opened_boxes")
        .and_then(PlayerJson::as_array)
        .map(|a| {
            a.iter()
                .filter_map(PlayerJson::as_i64)
                .map(|v| Value::Int(v as i32))
                .collect()
        })
        .unwrap_or_default();

    vmap!(
        "max_no_kill_layer" => max_layer,
        "max_layer" => max_layer,
        "begin_layer" => get_i32("begin_layer", 0),
        "now_layer" => now_layer,
        "stage" => get_i32("stage", 2),
        "attack_num" => get_i32("attack_num", 0),
        "recover_num" => get_i32("recover_num", 0),
        "recover_num_free" => get_i32("recover_num_free", 0),
        "buy_attack_num" => get_i32("buy_attack_num", 0),
        "elite_attack_num" => get_i32("elite_attack_num", 0),
        "elite_buy_attack_num" => get_i32("elite_buy_attack_num", 0),
        "elite_max_layer" => get_i32("elite_max_layer", (max_layer / 6).clamp(1, 20)),
        "elite_cur_layer" => get_i32("elite_cur_layer", 0),
        "end_layer" => max_layer,
        "va_list" => Value::empty_array(),
        "va_position" => st
            .get("va_position")
            .map(player_json_to_amf3)
            .unwrap_or_else(Value::empty_array),
        "va_team" => vmap!("arrHero" => Value::map(arr_hero_entries)),
        "va_box" => Value::dense_array(va_box_arr),
    )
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
                    ("uname".into(), PlayerJson::from(format!("ThíLuyện_{road_id}_{pos}"))),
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
    let _ = store.set_kv_json(key, &PlayerJson::Object(root.clone()).to_json_string(), now_ts);
}

fn ensure_guild_boss_entry(
    root: &mut BTreeMap<String, PlayerJson>,
    guild_key: &str,
) -> BTreeMap<String, PlayerJson> {
    if let Some(obj) = root.get(guild_key).and_then(PlayerJson::as_object) {
        return obj.clone();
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
    fresh
}

#[allow(clippy::too_many_lines, clippy::cognitive_complexity)]
pub(crate) fn try_handle_pillar13_combat_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> Option<Result<PlayerRpcSuccess, String>> {
    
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

    
    
    
    if let Some(sub) = m.strip_prefix("passcity.") {
        let state_key = if is_tm { "passcity_state_tm" } else { "passcity_state_main" };
        return match sub {
            "getInfo" => ctx.read_profile(|p| build_passcity_info_value(p, state_key)),
            "gotoBattle" => ctx.mutate_quiet(|p| {
                let mut st = p13_load_state(p, state_key);
                let begin = st.get("begin_layer").and_then(PlayerJson::as_u64).unwrap_or(0);
                st.insert("stage".into(), PlayerJson::from(2u32));
                st.insert("now_layer".into(), PlayerJson::from(begin));
                st.remove("hero_hp");
                st.remove("hero_rage");
                st.remove("last_sim_layer");
                st.remove("last_sim_win");
                p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                Ok(build_passcity_info_value(p, state_key))
            }),
            "changePosition" => {
                let pos_val = arg_val(req, 0).cloned().unwrap_or_else(Value::empty_array);
                ctx.mutate_quiet(|p| {
                    let mut st = p13_load_state(p, state_key);
                    let pos_ids: Vec<PlayerJson> = value_as_list(&pos_val)
                        .into_iter()
                        .filter_map(val_as_i64_loose)
                        .map(PlayerJson::from)
                        .collect();
                    st.insert("va_position".into(), PlayerJson::Array(pos_ids));
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    Ok(Value::String("ok".into()))
                })
            }
            "recover" => ctx.mutate_sync_user(
                |p| {
                    let mut st = p13_load_state(p, state_key);
                    let free_used = st.get("recover_num_free").and_then(PlayerJson::as_u64).unwrap_or(0);
                    if free_used == 0 {
                        st.insert("recover_num_free".into(), PlayerJson::from(1u32));
                    } else {
                        p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                        let paid = st.get("recover_num").and_then(PlayerJson::as_u64).unwrap_or(0);
                        st.insert("recover_num".into(), PlayerJson::from(paid + 1));
                    }
                    st.remove("hero_hp");
                    st.remove("hero_rage");
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            ),
            "buyAttackNum" | "buyEliteAttackNum" => {
                let is_elite = sub == "buyEliteAttackNum";
                let cnt = arg_i64(req, 0).unwrap_or(1).clamp(1, 20) as u64;
                ctx.mutate_sync_user(
                    |p| {
                        p.consume_currency(CurrencyType::Gold, 30 * cnt, now_ts)?;
                        let mut st = p13_load_state(p, state_key);
                        let field = if is_elite { "elite_buy_attack_num" } else { "buy_attack_num" };
                        let prev = st.get(field).and_then(PlayerJson::as_u64).unwrap_or(0);
                        st.insert(field.into(), PlayerJson::from(prev + cnt));
                        p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                        Ok(())
                    },
                    |_, ()| Value::String("ok".into()),
                )
            }
            "attack" | "pass" => {
                let Some((snap, gp, mut team1, u1)) = p13_prepare_attacker(ctx) else {
                    return rpc_err("player_missing");
                };
                let st = p13_load_state(&snap, state_key);
                let now_layer = st.get("now_layer").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                let expected_layer = now_layer.saturating_add(1);
                if expected_layer > 420 {
                    return rpc_err("passcity_all_cleared");
                }
                let req_layer = arg_i64(req, 0)
                    .filter(|&v| v > 0)
                    .map(|v| {
                        let u = v as u32;
                        if u > 400_000 { u - 400_000 } else { u }
                    })
                    .unwrap_or(expected_layer);
                if req_layer != expected_layer || !(1..=420).contains(&req_layer) {
                    return rpc_err("passcity_stage_locked");
                }

                
                if let Some(hp_obj) = st.get("hero_hp").and_then(PlayerJson::as_object) {
                    for u in &mut team1 {
                        if let Some(saved) = hp_obj.get(&u.hid.to_string()).and_then(PlayerJson::as_i64) {
                            u.cur_hp = saved.clamp(0, u.max_hp);
                        }
                    }
                }
                if let Some(rg_obj) = st.get("hero_rage").and_then(PlayerJson::as_object) {
                    for u in &mut team1 {
                        if let Some(saved) = rg_obj.get(&u.hid.to_string()).and_then(PlayerJson::as_i64) {
                            u.cur_rage = (saved as i32).clamp(0, u.max_rage);
                        }
                    }
                }

                let strongh_id = 400_000 + req_layer;
                let monster_lv = (req_layer / 2 + 1).max(1);
                let team2 = gserver_gameplay::battle_copy::build_stage_team2(
                    strongh_id,
                    91_000_000 + u64::from(req_layer) * 10,
                    monster_lv,
                );
                let extra_monsters = gserver_gameplay::battle_copy::build_stage_extra_monsters(
                    strongh_id,
                    &team1,
                    monster_lv,
                );
                let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                    0,
                    "Thủ Quan Tướng",
                    monster_lv,
                    0,
                    u64::from(req_layer) * 3_500,
                    0,
                );
                let brid = ctx.gameplay.copy.alloc_brid();
                let sim = gserver_gameplay::battle_copy::simulate_battle_with_extra(
                    brid,
                    false,
                    &team1,
                    &team2,
                    u1,
                    u2,
                    &[],
                    extra_monsters,
                );
                ctx.gameplay.copy.record_battle(sim.clone());

                
                let mut post_hp = BTreeMap::new();
                let mut post_rage = BTreeMap::new();
                for u in &team1 {
                    let mut hp_after = u.cur_hp;
                    for step in &sim.steps {
                        if step.defender_hid == u.hid {
                            hp_after = step.defender_hp_after.max(0);
                        }
                    }
                    post_hp.insert(u.hid.to_string(), PlayerJson::from(hp_after));
                    post_rage.insert(u.hid.to_string(), PlayerJson::from(u.cur_rage));
                }

                if sub == "attack" {
                    let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                        let mut pst = p13_load_state(p, state_key);
                        pst.insert("last_sim_layer".into(), PlayerJson::from(req_layer));
                        pst.insert("last_sim_win".into(), PlayerJson::from(sim.is_win));
                        pst.insert("last_sim_hp".into(), PlayerJson::Object(post_hp.clone()));
                        pst.insert("last_sim_rage".into(), PlayerJson::Object(post_rage.clone()));
                        p.va_config.insert(state_key.into(), PlayerJson::Object(pst));
                        Ok(())
                    });
                    return rpc_ok(p13_enrich_attack_amf3(
                        &sim,
                        vec![
                            ("layer", Value::Int(req_layer as i32)),
                            ("strongh_id", Value::Int(strongh_id as i32)),
                        ],
                    ));
                }

                
                let (effective_win, final_hp, final_rage) = if st
                    .get("last_sim_layer")
                    .and_then(PlayerJson::as_u64)
                    == Some(u64::from(req_layer))
                {
                    let w = st.get("last_sim_win").and_then(PlayerJson::as_bool).unwrap_or(sim.is_win);
                    let h = st
                        .get("last_sim_hp")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or(post_hp);
                    let r = st
                        .get("last_sim_rage")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or(post_rage);
                    (w, h, r)
                } else {
                    (sim.is_win, post_hp, post_rage)
                };

                let pet_coin = 24 + u64::from(req_layer) * 4;
                let copper = 2_500 + u64::from(req_layer) * 500;
                if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                    let mut pst = p13_load_state(p, state_key);
                    pst.insert("hero_hp".into(), PlayerJson::Object(final_hp.clone()));
                    pst.insert("hero_rage".into(), PlayerJson::Object(final_rage.clone()));
                    pst.remove("last_sim_layer");
                    pst.remove("last_sim_win");
                    if effective_win {
                        pst.insert("now_layer".into(), PlayerJson::from(req_layer));
                        let prev_max = pst.get("max_layer").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                        let new_max = prev_max.max(req_layer);
                        pst.insert("max_layer".into(), PlayerJson::from(new_max));
                        pst.insert(
                            "elite_max_layer".into(),
                            PlayerJson::from((new_max / 6).clamp(1, 20)),
                        );
                        p.grant_currency(CurrencyType::PetCoin, pet_coin, now_ts);
                        p.grant_currency(CurrencyType::Copper, copper, now_ts);
                    }
                    p.va_config.insert(state_key.into(), PlayerJson::Object(pst));
                    Ok(())
                }) {
                    return rpc_err(map_player_err(e));
                }

                let state_entries: Vec<(String, Value)> = gp
                    .roster
                    .formation
                    .iter()
                    .copied()
                    .filter(|&h| h != 0)
                    .map(|hid| {
                        let chp = final_hp
                            .get(&hid.to_string())
                            .and_then(PlayerJson::as_i64)
                            .unwrap_or(1_000)
                            .max(0) as u64;
                        let crg = final_rage
                            .get(&hid.to_string())
                            .and_then(PlayerJson::as_i64)
                            .unwrap_or(50) as i32;
                        (hid.to_string(), vmap!("curHp" => chp, "curRage" => crg))
                    })
                    .collect();
                let drop = if effective_win {
                    Value::dense_array(vec![
                        Value::dense_array(vec![Value::Int(28), Value::Int(0), u64_to_amf3(pet_coin)]),
                        Value::dense_array(vec![Value::Int(1), Value::Int(0), u64_to_amf3(copper)]),
                    ])
                } else {
                    Value::empty_array()
                };
                let fight_ret = Value::ByteArray(sim.to_amf3_report_bytes());
                let battle_rec = Value::ByteArray(sim.to_zlib_amf3_report_bytes());
                ctx.finish_sync(None, &[], effective_win, Vec::new(), Vec::new(), false, |_| {
                    vmap!(
                        "ret" => "ok",
                        "is_win" => effective_win,
                        "battle_Result" => i32::from(effective_win),
                        "battle_result" => i32::from(effective_win),
                        "now_layer" => if effective_win { req_layer as i32 } else { now_layer as i32 },
                        "drop" => drop,
                        "state" => Value::map(state_entries),
                        "brid" => brid,
                        "fightRet" => fight_ret,
                        "battleRecord" => battle_rec,
                    )
                })
            }
            "openBox" => {
                let Some(snap) = ctx.store.get_player(uid).cloned() else {
                    return rpc_err("player_missing");
                };
                let st = p13_load_state(&snap, state_key);
                let now_layer = st.get("now_layer").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                let box_layer = arg_i64(req, 0)
                    .filter(|&v| v > 0)
                    .map(|v| v as u32)
                    .unwrap_or(now_layer);
                if box_layer == 0 || box_layer > now_layer || !box_layer.is_multiple_of(6) {
                    return rpc_err("passcity_box_locked");
                }
                let mut opened: Vec<u32> = st
                    .get("opened_boxes")
                    .and_then(PlayerJson::as_array)
                    .map(|a| a.iter().filter_map(PlayerJson::as_u64).map(|v| v as u32).collect())
                    .unwrap_or_default();
                if opened.contains(&box_layer) {
                    return rpc_err("passcity_box_already_opened");
                }
                opened.push(box_layer);
                let pet_coin = 60 + u64::from(box_layer) * 10;
                ctx.mutate_sync(
                    |p| {
                        let mut pst = p13_load_state(p, state_key);
                        pst.insert(
                            "opened_boxes".into(),
                            PlayerJson::Array(opened.iter().copied().map(PlayerJson::from).collect()),
                        );
                        p.va_config.insert(state_key.into(), PlayerJson::Object(pst));
                        p.grant_currency(CurrencyType::PetCoin, pet_coin, now_ts);
                        let (_, delta) = p.add_item_with_delta(19_033, 2, now_ts)?;
                        Ok((delta, ()))
                    },
                    |_, ()| {
                        vmap!(
                            "ret" => "ok",
                            "drop" => Value::dense_array(vec![
                                Value::dense_array(vec![Value::Int(28), Value::Int(0), u64_to_amf3(pet_coin)]),
                                Value::dense_array(vec![Value::Int(4), Value::Int(19_033), Value::Int(2)]),
                            ]),
                        )
                    },
                )
            }
            "attackEliteNPC" | "passEliteNPC" => {
                let Some((snap, _gp, team1, u1)) = p13_prepare_attacker(ctx) else {
                    return rpc_err("player_missing");
                };
                let st = p13_load_state(&snap, state_key);
                let max_layer = st.get("max_layer").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                let elite_cur = st.get("elite_cur_layer").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                let elite_max = ((max_layer / 6).max(u32::from(max_layer > 0))).min(20);
                let req_elite = arg_i64(req, 0)
                    .filter(|&v| v > 0)
                    .map(|v| {
                        let u = v as u32;
                        if u > 40_000 { u - 40_000 } else { u }
                    })
                    .unwrap_or_else(|| elite_cur.saturating_add(1));
                if req_elite == 0
                    || req_elite > 20
                    || req_elite > elite_cur.saturating_add(1)
                    || req_elite > elite_max.max(1)
                    || max_layer == 0
                {
                    return rpc_err("passcity_elite_locked");
                }
                let strongh_id = 40_000 + req_elite;
                let monster_lv = (req_elite * 5).max(1);
                let team2 = gserver_gameplay::battle_copy::build_stage_team2(
                    strongh_id,
                    91_500_000 + u64::from(req_elite) * 10,
                    monster_lv,
                );
                let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                    0,
                    "Tinh Anh Thủ Quan",
                    monster_lv,
                    0,
                    u64::from(req_elite) * 15_000,
                    0,
                );
                let brid = ctx.gameplay.copy.alloc_brid();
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
                if sub == "attackEliteNPC" {
                    return rpc_ok(p13_enrich_attack_amf3(
                        &sim,
                        vec![("elite_id", Value::Int(req_elite as i32))],
                    ));
                }
                let is_win = sim.is_win;
                let fight_ret = Value::ByteArray(sim.to_amf3_report_bytes());
                let battle_rec = Value::ByteArray(sim.to_zlib_amf3_report_bytes());
                ctx.mutate_sync(
                    |p| {
                        let mut delta = BagDelta::new();
                        if is_win {
                            let mut pst = p13_load_state(p, state_key);
                            pst.insert("elite_cur_layer".into(), PlayerJson::from(req_elite.max(elite_cur)));
                            let used = pst.get("elite_attack_num").and_then(PlayerJson::as_u64).unwrap_or(0);
                            pst.insert("elite_attack_num".into(), PlayerJson::from(used + 1));
                            p.va_config.insert(state_key.into(), PlayerJson::Object(pst));
                            delta = p.add_item_with_delta(19_033, 6, now_ts)?.1;
                        }
                        Ok((delta, ()))
                    },
                    |_, ()| {
                        vmap!(
                            "ret" => "ok",
                            "is_win" => is_win,
                            "battle_Result" => i32::from(is_win),
                            "battle_result" => i32::from(is_win),
                            "drop" => if is_win {
                                Value::dense_array(vec![Value::dense_array(vec![
                                    Value::Int(4),
                                    Value::Int(19_033),
                                    Value::Int(6),
                                ])])
                            } else {
                                Value::empty_array()
                            },
                            "brid" => brid,
                            "fightRet" => fight_ret,
                            "battleRecord" => battle_rec,
                        )
                    },
                )
            }
            "endBattle" => ctx.mutate_quiet(|p| {
                let mut st = p13_load_state(p, state_key);
                st.insert("stage".into(), PlayerJson::from(1u32));
                p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                Ok(vmap!(
                    "end_reward" => Value::empty_array(),
                    "attack_drop" => Value::empty_array(),
                    "box_drop" => Value::empty_array(),
                    "attack_reward" => Value::empty_array(),
                ))
            }),
            "sweep" | "sweepByAssistant" => {
                let is_assist = sub == "sweepByAssistant";
                let Some(snap) = ctx.store.get_player(uid).cloned() else {
                    return rpc_err("player_missing");
                };
                let st = p13_load_state(&snap, state_key);
                let max_layer = st.get("max_layer").and_then(PlayerJson::as_u64).unwrap_or(0);
                if max_layer == 0 {
                    return rpc_err("passcity_not_cleared");
                }
                let pet_coin = 30 * max_layer;
                let copper = 3_000 * max_layer;
                ctx.mutate_sync_user(
                    |p| {
                        let mut pst = p13_load_state(p, state_key);
                        pst.insert("now_layer".into(), PlayerJson::from(max_layer));
                        p.va_config.insert(state_key.into(), PlayerJson::Object(pst));
                        p.grant_currency(CurrencyType::PetCoin, pet_coin, now_ts);
                        p.grant_currency(CurrencyType::Copper, copper, now_ts);
                        Ok(())
                    },
                    |_, ()| {
                        let reward_arr = Value::dense_array(vec![
                            Value::dense_array(vec![Value::Int(28), Value::Int(0), u64_to_amf3(pet_coin)]),
                            Value::dense_array(vec![Value::Int(1), Value::Int(0), u64_to_amf3(copper)]),
                        ]);
                        if is_assist {
                            vmap!("today" => 1, "yesterday" => 0, "reward" => reward_arr)
                        } else {
                            vmap!(
                                "ret" => "ok",
                                "point" => max_layer as i32,
                                "layer_drop" => reward_arr,
                                "box_drop" => Value::empty_array(),
                            )
                        }
                    },
                )
            }
            "sweepEliteNPC" | "sweepEliteNpcByAssistant" => {
                let is_assist = sub == "sweepEliteNpcByAssistant";
                let cnt = arg_i64(req, 0).unwrap_or(1).clamp(1, 10) as u32;
                let Some(snap) = ctx.store.get_player(uid).cloned() else {
                    return rpc_err("player_missing");
                };
                let st = p13_load_state(&snap, state_key);
                let elite_cur = st.get("elite_cur_layer").and_then(PlayerJson::as_u64).unwrap_or(0);
                if elite_cur == 0 {
                    return rpc_err("passcity_elite_not_cleared");
                }
                ctx.mutate_sync(
                    |p| {
                        let (_, d) = p.add_item_with_delta(19_033, 6 * cnt, now_ts)?;
                        Ok((d, ()))
                    },
                    |_, ()| {
                        let drop = Value::dense_array(vec![Value::dense_array(vec![
                            Value::Int(4),
                            Value::Int(19_033),
                            Value::Int((6 * cnt) as i32),
                        ])]);
                        if is_assist {
                            vmap!("num" => cnt as i32, "gold" => 0, "drop" => drop)
                        } else {
                            vmap!("ret" => "ok", "drop" => drop)
                        }
                    },
                )
            }
            _ => None,
        };
    }

    
    
    
    let copy_cfg = if let Some(sub) = m.strip_prefix("pillCopy.") {
        Some(("pill_copy", sub, 9_001u32, 20u32, 1_200_101u32))
    } else if let Some(sub) = m.strip_prefix("statueCopy.") {
        Some(("statue_copy", sub, 13_001u32, 16u32, 19_049u32))
    } else {
        m.strip_prefix("darkGoldCopy.")
            .map(|sub| ("dark_gold_copy", sub, 12_001u32, 16u32, 19_029u32))
    };

    if let Some((mode_tag, sub, ch_base, ch_count, reward_tid)) = copy_cfg {
        let state_key = if is_tm {
            format!("{mode_tag}_state_tm")
        } else {
            format!("{mode_tag}_state_main")
        };
        let norm_chapter = |raw: i64| -> Option<u32> {
            if (i64::from(ch_base)..i64::from(ch_base + ch_count)).contains(&raw) {
                Some(raw as u32)
            } else if (1..=i64::from(ch_count)).contains(&raw) {
                Some(ch_base + (raw as u32) - 1)
            } else {
                None
            }
        };
        let norm_strongh = |ch: u32, raw: i64| -> Option<u32> {
            let base = ch * 100;
            if (i64::from(base + 1)..=i64::from(base + 4)).contains(&raw) {
                Some(raw as u32)
            } else if (1..=4).contains(&raw) {
                Some(base + (raw as u32))
            } else {
                None
            }
        };

        return match sub {
            "getBaseInfo" => ctx.read_profile(|p| {
                let st = p13_load_state(p, &state_key);
                let buy_num = st.get("buy_num").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                let left_num = st.get("left_num").and_then(PlayerJson::as_i64).unwrap_or(3) as i32;
                let chapters = st.get("chapters").and_then(PlayerJson::as_object);
                let mut va_copy = Vec::new();
                if let Some(ch_map) = chapters {
                    for (ch_k, ch_v) in ch_map {
                        let star = ch_v.get("star").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                        let prize = ch_v.get("prize").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                        let is_pass = ch_v.get("is_pass").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                        va_copy.push((
                            ch_k.clone(),
                            vmap!("star" => star, "prize" => prize, "is_pass" => is_pass),
                        ));
                    }
                }
                vmap!(
                    "buy_num" => buy_num,
                    "left_num" => left_num,
                    "va_copy" => if va_copy.is_empty() {
                        Value::empty_array()
                    } else {
                        Value::map(va_copy)
                    },
                )
            }),
            "getCopy" => {
                let ch = norm_chapter(arg_i64(req, 0).unwrap_or(i64::from(ch_base))).unwrap_or(ch_base);
                ctx.read_profile(|p| {
                    let st = p13_load_state(p, &state_key);
                    let sh_map = st
                        .get("chapters")
                        .and_then(|c| c.get(&ch.to_string()))
                        .and_then(|c| c.get("strongholds"))
                        .and_then(PlayerJson::as_object);
                    let entries: Vec<(String, Value)> = (1..=4u32)
                        .map(|idx| {
                            let sid = ch * 100 + idx;
                            let node = sh_map.and_then(|m| m.get(&sid.to_string()));
                            let is_pass = node
                                .and_then(|n| n.get("va_is_pass"))
                                .and_then(PlayerJson::as_i64)
                                .unwrap_or(0) as i32;
                            let star_status = node
                                .and_then(|n| n.get("va_star_status"))
                                .and_then(PlayerJson::as_i64)
                                .unwrap_or(0) as i32;
                            let box_rw = node
                                .and_then(|n| n.get("va_strongh_box_reward"))
                                .and_then(PlayerJson::as_i64)
                                .unwrap_or(0) as i32;
                            (
                                sid.to_string(),
                                vmap!(
                                    "va_is_pass" => is_pass,
                                    "va_star_status" => star_status,
                                    "va_strongh_box_reward" => box_rw,
                                ),
                            )
                        })
                        .collect();
                    vmap!("va_copy" => Value::map(entries))
                })
            }
            "buyAttackTimes" => {
                let cnt = arg_i64(req, 0).unwrap_or(1).clamp(1, 20) as u64;
                ctx.mutate_sync_user(
                    |p| {
                        p.consume_currency(CurrencyType::Gold, 20 * cnt, now_ts)?;
                        let mut st = p13_load_state(p, &state_key);
                        let buy = st.get("buy_num").and_then(PlayerJson::as_u64).unwrap_or(0);
                        let left = st.get("left_num").and_then(PlayerJson::as_u64).unwrap_or(3);
                        st.insert("buy_num".into(), PlayerJson::from(buy + cnt));
                        st.insert("left_num".into(), PlayerJson::from(left + cnt));
                        p.va_config.insert(state_key.clone(), PlayerJson::Object(st));
                        Ok(())
                    },
                    |_, ()| Value::String("ok".into()),
                )
            }
            "fetchPrize" => {
                let Some(ch) = norm_chapter(arg_i64(req, 0).unwrap_or(i64::from(ch_base))) else {
                    return rpc_err("invalid_chapter_id");
                };
                let box_idx = arg_i64(req, 1).unwrap_or(0).clamp(0, 2) as u32;
                ctx.mutate_sync(
                    |p| {
                        let mut st = p13_load_state(p, &state_key);
                        let chapters = st
                            .entry("chapters".into())
                            .or_insert_with(PlayerJson::empty_object)
                            .as_object_mut()
                            .expect("obj");
                        let ch_obj = chapters
                            .entry(ch.to_string())
                            .or_insert_with(PlayerJson::empty_object)
                            .as_object_mut()
                            .expect("obj");
                        let prev_mask = ch_obj.get("prize").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                        ch_obj.insert("prize".into(), PlayerJson::from(prev_mask | (1 << box_idx)));
                        p.va_config.insert(state_key.clone(), PlayerJson::Object(st));
                        let (_, d) = p.add_item_with_delta(reward_tid, 2, now_ts)?;
                        Ok((d, ()))
                    },
                    |_, ()| Value::String("ok".into()),
                )
            }
            "fetchBoxReward" => {
                let raw_sid = arg_i64(req, 0).unwrap_or(i64::from(ch_base * 100 + 4));
                let ch = norm_chapter(raw_sid / 100).unwrap_or(ch_base);
                let sid = norm_strongh(ch, raw_sid).unwrap_or(ch * 100 + 4);
                ctx.mutate_sync(
                    |p| {
                        let mut st = p13_load_state(p, &state_key);
                        let chapters = st
                            .entry("chapters".into())
                            .or_insert_with(PlayerJson::empty_object)
                            .as_object_mut()
                            .expect("obj");
                        let ch_obj = chapters
                            .entry(ch.to_string())
                            .or_insert_with(PlayerJson::empty_object)
                            .as_object_mut()
                            .expect("obj");
                        let shs = ch_obj
                            .entry("strongholds".into())
                            .or_insert_with(PlayerJson::empty_object)
                            .as_object_mut()
                            .expect("obj");
                        let sh = shs
                            .entry(sid.to_string())
                            .or_insert_with(PlayerJson::empty_object)
                            .as_object_mut()
                            .expect("obj");
                        sh.insert("va_strongh_box_reward".into(), PlayerJson::from(1u32));
                        p.va_config.insert(state_key.clone(), PlayerJson::Object(st));
                        let (_, d) = p.add_item_with_delta(reward_tid, 1, now_ts)?;
                        Ok((d, ()))
                    },
                    |_, ()| Value::String("ok".into()),
                )
            }
            "attack" | "pass" => {
                
                let a0 = arg_i64(req, 0).unwrap_or(i64::from(ch_base));
                let (ch, sid) = if a0 >= i64::from(ch_base * 100) {
                    let c = (a0 / 100) as u32;
                    let Some(nc) = norm_chapter(i64::from(c)) else {
                        return rpc_err("invalid_chapter_id");
                    };
                    let Some(ns) = norm_strongh(nc, a0) else {
                        return rpc_err("invalid_stronghold_id");
                    };
                    (nc, ns)
                } else {
                    let Some(nc) = norm_chapter(a0) else {
                        return rpc_err("invalid_chapter_id");
                    };
                    let raw_s = arg_i64(req, 1).unwrap_or(1);
                    let Some(ns) = norm_strongh(nc, raw_s) else {
                        return rpc_err("invalid_stronghold_id");
                    };
                    (nc, ns)
                };

                let Some((snap, _gp, team1, u1)) = p13_prepare_attacker(ctx) else {
                    return rpc_err("player_missing");
                };
                let st = p13_load_state(&snap, &state_key);
                let left_num = st.get("left_num").and_then(PlayerJson::as_u64).unwrap_or(3);
                if left_num == 0 {
                    return rpc_err("no_attack_times");
                }
                
                if ch > ch_base {
                    let prev_passed = st
                        .get("chapters")
                        .and_then(|c| c.get(&(ch - 1).to_string()))
                        .and_then(|c| c.get("is_pass"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    if prev_passed == 0 {
                        return rpc_err("chapter_locked");
                    }
                }
                
                let sh_idx = sid % 100;
                if sh_idx > 1 {
                    let prev_sid = sid - 1;
                    let prev_sh_passed = st
                        .get("chapters")
                        .and_then(|c| c.get(&ch.to_string()))
                        .and_then(|c| c.get("strongholds"))
                        .and_then(|s| s.get(&prev_sid.to_string()))
                        .and_then(|s| s.get("va_is_pass"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    if prev_sh_passed == 0 {
                        return rpc_err("stronghold_locked");
                    }
                }

                let ch_offset = ch - ch_base;
                let monster_lv = (ch_offset * 4 + sh_idx * 2 + 1).max(1);
                let team2 = gserver_gameplay::battle_copy::build_stage_team2(
                    sid,
                    92_000_000 + u64::from(sid) * 10,
                    monster_lv,
                );
                let extra_monsters = gserver_gameplay::battle_copy::build_stage_extra_monsters(
                    sid,
                    &team1,
                    monster_lv,
                );
                let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                    0,
                    "Phó Bản Thủ Vệ",
                    monster_lv,
                    0,
                    u64::from(monster_lv) * 4_000,
                    0,
                );
                let brid = ctx.gameplay.copy.alloc_brid();
                let sim = gserver_gameplay::battle_copy::simulate_battle_with_extra(
                    brid,
                    false,
                    &team1,
                    &team2,
                    u1,
                    u2,
                    &[],
                    extra_monsters,
                );
                ctx.gameplay.copy.record_battle(sim.clone());

                if sub == "attack" {
                    let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                        let mut pst = p13_load_state(p, &state_key);
                        pst.insert("last_sim_sid".into(), PlayerJson::from(sid));
                        pst.insert("last_sim_win".into(), PlayerJson::from(sim.is_win));
                        pst.insert("last_sim_stars".into(), PlayerJson::from(sim.stars));
                        p.va_config.insert(state_key.clone(), PlayerJson::Object(pst));
                        Ok(())
                    });
                    return rpc_ok(p13_enrich_attack_amf3(
                        &sim,
                        vec![
                            ("chapter_id", Value::Int(ch as i32)),
                            ("strongh_id", Value::Int(sid as i32)),
                        ],
                    ));
                }

                let (is_win, stars) = if st.get("last_sim_sid").and_then(PlayerJson::as_u64) == Some(u64::from(sid)) {
                    (
                        st.get("last_sim_win").and_then(PlayerJson::as_bool).unwrap_or(sim.is_win),
                        st.get("last_sim_stars").and_then(PlayerJson::as_u64).map_or(sim.stars, |v| v as u32),
                    )
                } else {
                    (sim.is_win, sim.stars)
                };
                let star_mask = if is_win { ((1u32 << stars.clamp(1, 3)) - 1).min(7) } else { 0 };
                let copper_gain = 3_000 + u64::from(ch_offset) * 1_000 + u64::from(sh_idx) * 500;
                let item_qty = 1 + (sh_idx / 4);
                let fight_ret = Value::ByteArray(sim.to_amf3_report_bytes());
                let battle_rec = Value::ByteArray(sim.to_zlib_amf3_report_bytes());

                ctx.mutate_sync(
                    |p| {
                        let mut pst = p13_load_state(p, &state_key);
                        pst.remove("last_sim_sid");
                        pst.remove("last_sim_win");
                        let mut delta = BagDelta::new();
                        if is_win {
                            let cur_left = pst.get("left_num").and_then(PlayerJson::as_u64).unwrap_or(3);
                            pst.insert("left_num".into(), PlayerJson::from(cur_left.saturating_sub(1)));
                            let chapters = pst
                                .entry("chapters".into())
                                .or_insert_with(PlayerJson::empty_object)
                                .as_object_mut()
                                .expect("obj");
                            let ch_obj = chapters
                                .entry(ch.to_string())
                                .or_insert_with(PlayerJson::empty_object)
                                .as_object_mut()
                                .expect("obj");
                            let shs = ch_obj
                                .entry("strongholds".into())
                                .or_insert_with(PlayerJson::empty_object)
                                .as_object_mut()
                                .expect("obj");
                            let sh = shs
                                .entry(sid.to_string())
                                .or_insert_with(PlayerJson::empty_object)
                                .as_object_mut()
                                .expect("obj");
                            let prev_mask = sh.get("va_star_status").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                            sh.insert("va_is_pass".into(), PlayerJson::from(1u32));
                            sh.insert("va_star_status".into(), PlayerJson::from(prev_mask | star_mask));
                            sh.entry("va_strongh_box_reward".into()).or_insert(PlayerJson::Int(0));

                            let mut total_stars = 0u32;
                            let mut all_passed = true;
                            for idx in 1..=4u32 {
                                let k = (ch * 100 + idx).to_string();
                                let passed_i = shs
                                    .get(&k)
                                    .and_then(|n| n.get("va_is_pass"))
                                    .and_then(PlayerJson::as_u64)
                                    .unwrap_or(0);
                                let mask_i = shs
                                    .get(&k)
                                    .and_then(|n| n.get("va_star_status"))
                                    .and_then(PlayerJson::as_u64)
                                    .unwrap_or(0) as u32;
                                total_stars += mask_i.count_ones();
                                if passed_i == 0 {
                                    all_passed = false;
                                }
                            }
                            ch_obj.insert("star".into(), PlayerJson::from(total_stars));
                            ch_obj.insert("is_pass".into(), PlayerJson::from(u32::from(all_passed)));
                            p.grant_currency(CurrencyType::Copper, copper_gain, now_ts);
                            delta = p.add_item_with_delta(reward_tid, item_qty, now_ts)?.1;
                        }
                        p.va_config.insert(state_key.clone(), PlayerJson::Object(pst));
                        Ok((delta, ()))
                    },
                    |_, ()| {
                        let drop = if is_win {
                            vmap!(
                                "copper" => copper_gain,
                                "item" => Value::map([(reward_tid.to_string(), Value::Int(item_qty as i32))]),
                            )
                        } else {
                            vmap!("copper" => 0, "item" => Value::empty_array())
                        };
                        vmap!(
                            "ret" => "ok",
                            "is_win" => is_win,
                            "battle_result" => i32::from(is_win),
                            "star_status" => star_mask as i32,
                            "drop" => drop,
                            "brid" => brid,
                            "fightRet" => fight_ret,
                            "battleRecord" => battle_rec,
                        )
                    },
                )
            }
            "sweep" | "sweepByAssistant" => {
                let Some(ch) = norm_chapter(arg_i64(req, 0).unwrap_or(i64::from(ch_base))) else {
                    return rpc_err("invalid_chapter_id");
                };
                let Some(sid) = norm_strongh(ch, arg_i64(req, 1).unwrap_or(1)) else {
                    return rpc_err("invalid_stronghold_id");
                };
                let cnt = arg_i64(req, 2).unwrap_or(1).clamp(1, 10) as u32;
                let Some(snap) = ctx.store.get_player(uid).cloned() else {
                    return rpc_err("player_missing");
                };
                let st = p13_load_state(&snap, &state_key);
                let is_passed = st
                    .get("chapters")
                    .and_then(|c| c.get(&ch.to_string()))
                    .and_then(|c| c.get("strongholds"))
                    .and_then(|s| s.get(&sid.to_string()))
                    .and_then(|s| s.get("va_is_pass"))
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                if is_passed == 0 {
                    return rpc_err("stronghold_not_passed");
                }
                let left = st.get("left_num").and_then(PlayerJson::as_u64).unwrap_or(3) as u32;
                if left == 0 {
                    return rpc_err("no_attack_times");
                }
                let actual = cnt.min(left).max(1);
                let copper_each = 3_000u64 + u64::from(ch - ch_base) * 1_000;
                ctx.mutate_sync(
                    |p| {
                        let mut pst = p13_load_state(p, &state_key);
                        pst.insert("left_num".into(), PlayerJson::from(left.saturating_sub(actual)));
                        p.va_config.insert(state_key.clone(), PlayerJson::Object(pst));
                        p.grant_currency(CurrencyType::Copper, copper_each * u64::from(actual), now_ts);
                        let (_, d) = p.add_item_with_delta(reward_tid, actual, now_ts)?;
                        Ok((d, ()))
                    },
                    |_, ()| {
                        let drops: Vec<Value> = (0..actual)
                            .map(|_| {
                                vmap!(
                                    "copper" => copper_each,
                                    "item" => Value::map([(reward_tid.to_string(), Value::Int(1))]),
                                )
                            })
                            .collect();
                        Value::dense_array(drops)
                    },
                )
            }
            _ => None,
        };
    }

    
    
    
    if let Some(sub) = m.strip_prefix("animalCopy.") {
        let state_key = if is_tm { "animal_copy_state_tm" } else { "animal_copy_state_main" };
        return match sub {
            "getInfo" => ctx.read_profile(|p| {
                let st = p13_load_state(p, state_key);
                let get_i = |k: &str, d: i32| st.get(k).and_then(PlayerJson::as_i64).map_or(d, |v| v as i32);
                let va_box = st
                    .get("va_box")
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array);
                vmap!(
                    "reset_num" => get_i("reset_num", 0),
                    "challenge_num" => get_i("challenge_num", 5),
                    "pass_layer" => get_i("pass_layer", 0),
                    "cur_layer" => get_i("cur_layer", 1),
                    "cur_pos" => get_i("cur_pos", 0),
                    "challenge_buy_num" => get_i("challenge_buy_num", 0),
                    "va_box" => va_box,
                    "is_skip" => get_i("is_skip", 0),
                )
            }),
            "enterLayerEnemy" => {
                let layer = arg_i64(req, 0).unwrap_or(1) as u32;
                if !(1..=4).contains(&layer) {
                    return rpc_err("invalid_animal_layer");
                }
                let Some(snap) = ctx.store.get_player(uid).cloned() else {
                    return rpc_err("player_missing");
                };
                let st = p13_load_state(&snap, state_key);
                let pass_layer = st.get("pass_layer").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                if layer > pass_layer + 1 {
                    return rpc_err("animal_layer_locked");
                }
                let passed_map = st
                    .get("passed_nodes")
                    .and_then(|m| m.get(&layer.to_string()))
                    .and_then(PlayerJson::as_array).map(<[PlayerJson]>::to_vec)
                    .unwrap_or_default();
                let entries: Vec<(String, Value)> = (1..=12u32)
                    .map(|pos| {
                        let is_pass = i32::from(passed_map.iter().any(|v| v.as_u64() == Some(u64::from(pos))));
                        let max_hp = (1_500 + layer * 1_000 + pos * 250) as i32;
                        let cur_hp = if is_pass == 1 { 0 } else { max_hp };
                        (
                            pos.to_string(),
                            vmap!(
                                "pos" => pos as i32,
                                "layer" => layer as i32,
                                "is_pass" => is_pass,
                                "max_hp" => max_hp,
                                "cur_hp" => cur_hp,
                                "va_extra" => vmap!(
                                    "uid" => (930_000 + layer * 100 + pos) as i32,
                                    "uname" => format!("ThầnThúVệ_{layer}_{pos}"),
                                    "utid" => 1,
                                    "dress_id" => 0,
                                    "level" => (layer * 10 + pos * 2) as i32,
                                    "quality" => 5,
                                    "vip" => 3,
                                    "fight_force" => u64::from(layer) * 10_000 + u64::from(pos) * 2_000,
                                    "server_id" => 1,
                                ),
                            ),
                        )
                    })
                    .collect();
                rpc_ok(Value::map(entries))
            }
            "attack" => {
                let layer = arg_i64(req, 0).unwrap_or(1) as u32;
                let pos = arg_i64(req, 1).unwrap_or(1) as u32;
                if !(1..=4).contains(&layer) || !(1..=12).contains(&pos) {
                    return rpc_err("invalid_animal_target");
                }
                let Some((snap, _gp, team1, u1)) = p13_prepare_attacker(ctx) else {
                    return rpc_err("player_missing");
                };
                let st = p13_load_state(&snap, state_key);
                let pass_layer = st.get("pass_layer").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                if layer > pass_layer + 1 {
                    return rpc_err("animal_layer_locked");
                }
                let challenge_num = st.get("challenge_num").and_then(PlayerJson::as_u64).unwrap_or(5);
                if challenge_num == 0 {
                    return rpc_err("no_challenge_times");
                }
                let passed_vec: Vec<u32> = st
                    .get("passed_nodes")
                    .and_then(|m| m.get(&layer.to_string()))
                    .and_then(PlayerJson::as_array)
                    .map(|a| a.iter().filter_map(PlayerJson::as_u64).map(|v| v as u32).collect())
                    .unwrap_or_default();
                let reachable = if passed_vec.is_empty() {
                    animal_copy_neighbors(0).contains(&pos)
                } else {
                    passed_vec.contains(&pos)
                        || passed_vec.iter().any(|&pnode| animal_copy_neighbors(pnode).contains(&pos))
                };
                if !reachable {
                    return rpc_err("animal_pos_locked");
                }

                let strongh_id = 510_000 + layer * 100 + pos;
                let monster_lv = (layer * 6 + pos).max(1);
                let team2 = gserver_gameplay::battle_copy::build_stage_team2(
                    strongh_id,
                    93_000_000 + u64::from(layer * 100 + pos) * 10,
                    monster_lv,
                );
                let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                    0,
                    "Thần Thú Thủ Vệ",
                    monster_lv,
                    0,
                    u64::from(monster_lv) * 3_500,
                    0,
                );
                let brid = ctx.gameplay.copy.alloc_brid();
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
                let is_win = sim.is_win;
                let rem_hp: i32 = if is_win {
                    0
                } else {
                    team2.iter().map(|u| u.max_hp as i32).sum::<i32>().max(1) / 2
                };
                let fight_ret = Value::ByteArray(sim.to_amf3_report_bytes());
                let battle_rec = Value::ByteArray(sim.to_zlib_amf3_report_bytes());

                ctx.mutate_sync(
                    |p| {
                        let mut pst = p13_load_state(p, state_key);
                        let mut delta = BagDelta::new();
                        if is_win {
                            let mut pnodes = passed_vec.clone();
                            if !pnodes.contains(&pos) {
                                pnodes.push(pos);
                            }
                            let nodes_root = pst
                                .entry("passed_nodes".into())
                                .or_insert_with(PlayerJson::empty_object)
                                .as_object_mut()
                                .expect("obj");
                            nodes_root.insert(
                                layer.to_string(),
                                PlayerJson::Array(pnodes.into_iter().map(PlayerJson::from).collect()),
                            );
                            pst.insert("cur_layer".into(), PlayerJson::from(layer));
                            pst.insert("cur_pos".into(), PlayerJson::from(pos));
                            if pos >= 10 {
                                pst.insert("pass_layer".into(), PlayerJson::from(pass_layer.max(layer)));
                            }
                            p.grant_currency(CurrencyType::GodanimalCoin, 50 * u64::from(layer), now_ts);
                            delta = p.add_item_with_delta(18_001, 2, now_ts)?.1;
                        } else {
                            pst.insert(
                                "challenge_num".into(),
                                PlayerJson::from(challenge_num.saturating_sub(1)),
                            );
                        }
                        p.va_config.insert(state_key.into(), PlayerJson::Object(pst));
                        Ok((delta, ()))
                    },
                    |_, ()| {
                        vmap!(
                            "ret" => "ok",
                            "result" => i32::from(is_win),
                            "is_win" => is_win,
                            "cur_hp" => rem_hp,
                            "brid" => brid,
                            "battleRecord" => battle_rec,
                            "fightRet" => fight_ret,
                        )
                    },
                )
            }
            "openBox" => {
                let layer = arg_i64(req, 0).unwrap_or(1).clamp(1, 4) as u32;
                let times = arg_i64(req, 1).unwrap_or(1).clamp(1, 10) as u32;
                let Some(snap) = ctx.store.get_player(uid).cloned() else {
                    return rpc_err("player_missing");
                };
                let st = p13_load_state(&snap, state_key);
                let pass_layer = st.get("pass_layer").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                if layer > pass_layer {
                    return rpc_err("animal_box_locked");
                }
                let qty = 5 * times;
                ctx.mutate_sync(
                    |p| {
                        let mut pst = p13_load_state(p, state_key);
                        let vbox = pst
                            .entry("va_box".into())
                            .or_insert_with(PlayerJson::empty_object)
                            .as_object_mut()
                            .expect("obj");
                        let prev = vbox.get(&layer.to_string()).and_then(PlayerJson::as_u64).unwrap_or(0);
                        vbox.insert(layer.to_string(), PlayerJson::from(prev + u64::from(times)));
                        p.va_config.insert(state_key.into(), PlayerJson::Object(pst));
                        let (_, d) = p.add_item_with_delta(18_001, qty, now_ts)?;
                        Ok((d, ()))
                    },
                    |_, ()| {
                        vmap!(
                            "copper" => 0,
                            "item" => Value::map([("18001".to_string(), Value::Int(qty as i32))]),
                        )
                    },
                )
            }
            "reset" => ctx.mutate_quiet(|p| {
                let mut st = p13_load_state(p, state_key);
                let r = st.get("reset_num").and_then(PlayerJson::as_u64).unwrap_or(0);
                st.insert("reset_num".into(), PlayerJson::from(r + 1));
                st.insert("cur_layer".into(), PlayerJson::from(1u32));
                st.insert("cur_pos".into(), PlayerJson::from(0u32));
                st.insert("challenge_num".into(), PlayerJson::from(5u32));
                st.remove("passed_nodes");
                p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                Ok(Value::String("ok".into()))
            }),
            "buyChallengeNum" => {
                let cnt = arg_i64(req, 0).unwrap_or(1).clamp(1, 20) as u64;
                ctx.mutate_sync_user(
                    |p| {
                        p.consume_currency(CurrencyType::Gold, 25 * cnt, now_ts)?;
                        let mut st = p13_load_state(p, state_key);
                        let cur = st.get("challenge_num").and_then(PlayerJson::as_u64).unwrap_or(5);
                        let bought = st.get("challenge_buy_num").and_then(PlayerJson::as_u64).unwrap_or(0);
                        st.insert("challenge_num".into(), PlayerJson::from(cur + cnt));
                        st.insert("challenge_buy_num".into(), PlayerJson::from(bought + cnt));
                        p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                        Ok(())
                    },
                    |_, ()| Value::String("ok".into()),
                )
            }
            "setIsSkip" => {
                let skip = arg_i64(req, 0).unwrap_or(1).clamp(0, 1) as u32;
                ctx.mutate_quiet(|p| {
                    let mut st = p13_load_state(p, state_key);
                    st.insert("is_skip".into(), PlayerJson::from(skip));
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    Ok(Value::String("ok".into()))
                })
            }
            _ => None,
        };
    }

    
    
    
    if let Some(sub) = m.strip_prefix("trialRoad.") {
        let state_key = if is_tm { "trial_road_state_tm" } else { "trial_road_state_main" };
        return match sub {
            "getInfo" => ctx.mutate_quiet(|p| {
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
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st.clone()));
                }
                let get_i = |k: &str, d: i32| st.get(k).and_then(PlayerJson::as_i64).map_or(d, |v| v as i32);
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
                let reward_data = st
                    .get("va_task")
                    .and_then(|t| t.get("rewardData"))
                    .filter(|v| v.as_object().is_some_and(|m| !m.is_empty()))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array);
                Ok(vmap!(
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
                ))
            }),
            "getEnemyInfo" => {
                let road_id = arg_i64(req, 0).unwrap_or(1).clamp(1, 3) as u32;
                let pos = arg_i64(req, 1).unwrap_or(1).clamp(1, 5) as u32;
                ctx.read_profile(|p| {
                    let st = p13_load_state(p, state_key);
                    let node = st
                        .get("va_map")
                        .and_then(|m| m.get(&road_id.to_string()))
                        .and_then(|r| r.get(&pos.to_string()));
                    let htid = node.and_then(|n| n.get("htid")).and_then(PlayerJson::as_i64).unwrap_or(10_001) as i32;
                    let ev = node.and_then(|n| n.get("evolve_level")).and_then(PlayerJson::as_i64).unwrap_or(1) as i32;
                    let sc = node.and_then(|n| n.get("score")).and_then(PlayerJson::as_i64).unwrap_or(100) as i32;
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
                let Some((snap, _gp, team1, u1)) = p13_prepare_attacker(ctx) else {
                    return rpc_err("player_missing");
                };
                let mut st = p13_load_state(&snap, state_key);
                if !st.contains_key("va_map") {
                    st.insert("va_map".into(), build_trial_road_map_json(snap.fc, snap.level));
                }
                let hp = st.get("hp").and_then(PlayerJson::as_i64).unwrap_or(3).max(0) as u32;
                if hp == 0 {
                    return rpc_err("trial_no_hp");
                }
                let old_map_json = st.get("va_map").cloned().unwrap_or_else(|| build_trial_road_map_json(snap.fc, snap.level));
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

                let monster_lv = (road_id * 4 + pos * 3).max(1);
                let strongh_id = 520_000 + road_id * 100 + pos;
                let team2 = gserver_gameplay::battle_copy::build_stage_team2(
                    strongh_id,
                    94_000_000 + u64::from(road_id * 10 + pos) * 10,
                    monster_lv,
                );
                let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                    (900_000 + road_id * 10 + pos) as u64,
                    &format!("ThíLuyện_{road_id}_{pos}"),
                    monster_lv,
                    0,
                    u64::from(monster_lv) * 3_000,
                    1,
                );
                let brid = ctx.gameplay.copy.alloc_brid();
                let sim = gserver_gameplay::battle_copy::simulate_battle_with_extra(
                    brid,
                    true,
                    &team1,
                    &team2,
                    u1,
                    u2,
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
                let atk_cnt = type_data.get("1").and_then(PlayerJson::as_u64).unwrap_or(0) + 1;
                type_data.insert("1".into(), PlayerJson::from(atk_cnt));
                if is_win {
                    let win_cnt = type_data.get("2").and_then(PlayerJson::as_u64).unwrap_or(0) + 1;
                    type_data.insert("2".into(), PlayerJson::from(win_cnt));
                }
                task_obj.insert("typeData".into(), PlayerJson::Object(type_data.clone()));
                task_obj.entry("rewardData".into()).or_insert_with(PlayerJson::empty_object);

                let mut records = st
                    .get("records")
                    .and_then(PlayerJson::as_array).map(<[PlayerJson]>::to_vec)
                    .unwrap_or_default();
                records.push(PlayerJson::Object(BTreeMap::from([
                    ("brid".into(), PlayerJson::from(brid)),
                    ("scoreChange".into(), PlayerJson::from(score_change)),
                    ("time".into(), PlayerJson::from(now_ts)),
                    ("result".into(), PlayerJson::from(i32::from(is_win))),
                ])));

                st.insert("score".into(), PlayerJson::from(new_score));
                st.insert("hp".into(), PlayerJson::from(new_hp));
                st.insert("attack_time".into(), PlayerJson::from(now_ts));
                st.insert("va_map".into(), new_map_json.clone());
                st.insert("va_task".into(), PlayerJson::Object(task_obj.clone()));
                st.insert("records".into(), PlayerJson::Array(records));

                let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    if is_win {
                        p.grant_currency(CurrencyType::Copper, 5_000, now_ts);
                    }
                    Ok(())
                });

                let battle_zlib = sim.to_zlib_amf3_report_bytes();
                let fight_ret = sim.to_amf3_report_bytes();
                let va_task_val = vmap!(
                    "typeData" => player_json_to_amf3(&PlayerJson::Object(type_data)),
                    "rewardData" => task_obj
                        .get("rewardData")
                        .filter(|v| v.as_object().is_some_and(|m| !m.is_empty()))
                        .map(player_json_to_amf3)
                        .unwrap_or_else(Value::empty_array),
                );
                rpc_ok(vmap!(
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
                ))
            }
            "refresh" | "repel" => {
                let is_repel = sub == "repel";
                ctx.mutate_quiet(|p| {
                    let mut st = p13_load_state(p, state_key);
                    let map_json = build_trial_road_map_json(p.fc, p.level);
                    st.insert("va_map".into(), map_json.clone());
                    if is_repel {
                        st.insert("hp".into(), PlayerJson::from(3u32));
                        let rf = st.get("repel_free_num").and_then(PlayerJson::as_u64).unwrap_or(0);
                        st.insert("repel_free_num".into(), PlayerJson::from(rf + 1));
                    } else {
                        let rf = st.get("refresh_free_num").and_then(PlayerJson::as_u64).unwrap_or(0);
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
                let rd = st
                    .get("va_task")
                    .and_then(|t| t.get("rewardData"))
                    .filter(|v| v.as_object().is_some_and(|m| !m.is_empty()))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array);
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
                        let rd = task_obj
                            .entry("rewardData".into())
                            .or_insert_with(PlayerJson::empty_object)
                            .as_object_mut()
                            .expect("obj");
                        rd.insert(task_id.to_string(), PlayerJson::from(1u32));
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
                    .position(|(_, v)| v.get_field("uid").and_then(Value::as_i64) == Some(uid as i64))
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
                let target_p = ctx
                    .store
                    .get_player(target_uid)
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
        let state_key = if is_tm { "fragseize_state_tm" } else { "fragseize_state_main" };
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

                let Some((snap, gp_attacker, team1, u1)) = p13_prepare_attacker(ctx) else {
                    return rpc_err("player_missing");
                };
                if ns == "plunder" {
                    let st = p13_load_state(&snap, state_key);
                    let buy = st.get("buy_rob_times").and_then(PlayerJson::as_i64).unwrap_or(0);
                    let used = st.get("rob_used").and_then(PlayerJson::as_i64).unwrap_or(0);
                    if 15 + buy * 5 - used <= 0 {
                        return rpc_err("no_rob_times");
                    }
                } else if snap.currency(CurrencyType::Energy) < 2 * u64::from(rob_times) {
                    return rpc_err("insufficient_currency:energy");
                }

                
                let (team2, u2, target_is_real_player) =
                    if let Some(def_p) = ctx.store.get_player(target_uid).cloned() {
                        let avoid_until = p13_load_state(&def_p, state_key)
                            .get("avoid_until")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0);
                        if avoid_until > now_ts {
                            return rpc_err("target_in_avoid_war");
                        }
                        resync_gameplay_with_store(ctx.store, ctx.gameplay, ctx.data_store, target_uid);
                        let gp_def = ctx.gameplay.players.get(&target_uid).cloned().unwrap_or_else(|| {
                            gserver_gameplay::player::PlayerState::new(target_uid, &def_p.uname, def_p.level)
                        });
                        let mut t2 = gserver_gameplay::battle_copy::extract_player_combat_units(&gp_def);
                        for (idx, u) in t2.iter_mut().enumerate() {
                            u.hid = 95_000_000 + (idx as u64);
                        }
                        let dto2 = gserver_gameplay::battle_copy::build_user_battle_dto_with_utid(
                            target_uid,
                            &def_p.uname,
                            def_p.utid,
                            def_p.level,
                            def_p.vip,
                            def_p.fc.max(gp_def.fight_force()),
                            def_p.dress_id,
                        );
                        (t2, dto2, true)
                    } else {
                        let npc_lv = gp_attacker.level.saturating_sub(1).max(1);
                        let t2 = gserver_gameplay::battle_copy::build_stage_team2(
                            100_102,
                            95_100_000,
                            npc_lv,
                        );
                        let dto2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                            target_uid,
                            "Đoạt Bảo Thủ Vệ",
                            npc_lv,
                            0,
                            u64::from(npc_lv) * 2_000,
                            0,
                        );
                        (t2, dto2, false)
                    };

                let brid = ctx.gameplay.copy.alloc_brid();
                let sim = gserver_gameplay::battle_copy::simulate_battle_with_extra(
                    brid,
                    true,
                    &team1,
                    &team2,
                    u1,
                    u2,
                    &[],
                    BTreeMap::new(),
                );
                ctx.gameplay.copy.record_battle(sim.clone());

                let is_win = sim.is_win;
                
                if is_win && target_is_real_player {
                    let _ = ctx.store.mutate_player(target_uid, now_ts, |tp| {
                        if tp.inventory.count_by_template(frag_tid) > 0 {
                            let _ = tp.remove_item_by_template_with_delta(frag_tid, 1);
                        }
                        Ok(())
                    });
                }

                let copper_gain = if is_win { 3_500 * u64::from(rob_times) } else { 500 };
                let exp_gain = 120 * u64::from(rob_times);
                let fight_ret = Value::ByteArray(sim.to_amf3_report_bytes());
                let battle_rec = Value::ByteArray(sim.to_zlib_amf3_report_bytes());

                ctx.mutate_sync(
                    |p| {
                        if ns == "plunder" {
                            let mut pst = p13_load_state(p, state_key);
                            let used = pst.get("rob_used").and_then(PlayerJson::as_u64).unwrap_or(0);
                            pst.insert("rob_used".into(), PlayerJson::from(used + 1));
                            let mut recs = pst
                                .get("battle_records")
                                .and_then(PlayerJson::as_array).map(<[PlayerJson]>::to_vec)
                                .unwrap_or_default();
                            recs.push(PlayerJson::Object(BTreeMap::from([
                                ("brid".into(), PlayerJson::from(brid)),
                                ("target_uid".into(), PlayerJson::from(target_uid)),
                                ("is_win".into(), PlayerJson::from(is_win)),
                                ("time".into(), PlayerJson::from(now_ts)),
                            ])));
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
        let Some(caller_snap) = ctx.store.get_player(uid).cloned() else {
            return rpc_err("player_missing");
        };
        let eff_guild_id = if is_tm {
            caller_snap.cross_guild_id.max(caller_snap.guild_id).max(1)
        } else {
            caller_snap.guild_id.max(caller_snap.cross_guild_id).max(1)
        };
        let guild_key = eff_guild_id.to_string();

        return match sub {
            "getInfo" | "getBaseInfo" => {
                let mut kv_root = load_clan_boss_kv(ctx.store, is_tm);
                let g_entry = ensure_guild_boss_entry(&mut kv_root, &guild_key);
                save_clan_boss_kv(ctx.store, is_tm, &kv_root, now_ts);

                let active_boss_id = g_entry
                    .get("active_boss_id")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(u64::from(CLAN_BOSS_IDS[0])) as u32;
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

                let pst = p13_load_state(&caller_snap, p_state_key);
                let used = pst.get("used").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                let vip_buy = pst.get("vip_buy").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                let free = 5i32;
                let all = (free + vip_buy - used).max(0);
                let my_integral = pst.get("integral").and_then(PlayerJson::as_u64).unwrap_or(my_damage / 10);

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
                let Some((snap, _gp, team1, u1)) = p13_prepare_attacker(ctx) else {
                    return rpc_err("player_missing");
                };
                let pst = p13_load_state(&snap, p_state_key);
                let used = pst.get("used").and_then(PlayerJson::as_i64).unwrap_or(0);
                let vip_buy = pst.get("vip_buy").and_then(PlayerJson::as_i64).unwrap_or(0);
                if 5 + vip_buy - used <= 0 {
                    return rpc_err("no_boss_challenge_times");
                }

                let mut kv_root = load_clan_boss_kv(ctx.store, is_tm);
                let mut g_entry = ensure_guild_boss_entry(&mut kv_root, &guild_key);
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
                let prev_total = g_entry.get("total_damage").and_then(PlayerJson::as_u64).unwrap_or(0);
                let new_total = prev_total.saturating_add(damage_dealt);
                let add_integral = (damage_dealt / 10).max(10) + if is_kill { 500 } else { 0 };
                let prev_g_int = g_entry.get("integral").and_then(PlayerJson::as_u64).unwrap_or(0);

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
                g_entry.insert("integral".into(), PlayerJson::from(prev_g_int + add_integral));
                g_entry.insert("member_damage".into(), PlayerJson::Object(member_dmg));
                kv_root.insert(guild_key, PlayerJson::Object(g_entry));
                save_clan_boss_kv(ctx.store, is_tm, &kv_root, now_ts);

                let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                    let mut st = p13_load_state(p, p_state_key);
                    st.insert("used".into(), PlayerJson::from(used + 1));
                    let prev_int = st.get("integral").and_then(PlayerJson::as_u64).unwrap_or(0);
                    st.insert("integral".into(), PlayerJson::from(prev_int + add_integral));
                    st.insert("last_damage".into(), PlayerJson::from(damage_dealt));
                    p.va_config.insert(p_state_key.into(), PlayerJson::Object(st));
                    p.grant_currency(CurrencyType::ClanContri, 100 + if is_kill { 300 } else { 0 }, now_ts);
                    p.grant_currency(CurrencyType::Copper, 10_000, now_ts);
                    Ok(())
                });

                let battle_zlib = sim.to_zlib_amf3_report_bytes();
                let fight_ret = sim.to_amf3_report_bytes();
                let atk_amf = dto_to_amf3(&sim.server_attack_dto, false);
                let user_info = atk_amf.get_field("userInfo").cloned().unwrap_or_else(Value::empty_array);
                let battle_info = atk_amf.get_field("battleInfo").cloned().unwrap_or_else(Value::empty_array);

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
                let dmg = st.get("last_damage").and_then(PlayerJson::as_u64).unwrap_or(0);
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
                        p.va_config.insert(p_state_key.into(), PlayerJson::Object(st));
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
            "getPvpList" => rpc_ok(vmap!("lastRefreshTime" => now_ts, "data" => Value::empty_array())),
            "getPvpRecords" => rpc_ok(Value::empty_array()),
            "attackUser" => {
                let target_pid_or_uid = arg_i64(req, 2).unwrap_or(960_001).max(1) as u64;
                let Some((_snap, gp_atk, team1, u1)) = p13_prepare_attacker(ctx) else {
                    return rpc_err("player_missing");
                };
                let (team2, u2) = if let Some(tp) = ctx.store.get_player(target_pid_or_uid).cloned() {
                    resync_gameplay_with_store(ctx.store, ctx.gameplay, ctx.data_store, target_pid_or_uid);
                    let gp_def = ctx
                        .gameplay
                        .players
                        .get(&target_pid_or_uid)
                        .cloned()
                        .unwrap_or_else(|| {
                            gserver_gameplay::player::PlayerState::new(target_pid_or_uid, &tp.uname, tp.level)
                        });
                    let mut t2 = gserver_gameplay::battle_copy::extract_player_combat_units(&gp_def);
                    for (idx, u) in t2.iter_mut().enumerate() {
                        u.hid = 96_800_000 + idx as u64;
                    }
                    let dto2 = gserver_gameplay::battle_copy::build_user_battle_dto_with_utid(
                        target_pid_or_uid,
                        &tp.uname,
                        tp.utid,
                        tp.level,
                        tp.vip,
                        tp.fc.max(gp_def.fight_force()),
                        tp.dress_id,
                    );
                    (t2, dto2)
                } else {
                    let lv = gp_atk.level.max(1);
                    (
                        gserver_gameplay::battle_copy::build_stage_team2(100_101, 96_800_000, lv),
                        gserver_gameplay::battle_copy::build_user_battle_dto(
                            target_pid_or_uid,
                            "ĐốiThủQuânĐoàn",
                            lv,
                            0,
                            5_000,
                            0,
                        ),
                    )
                };
                let brid = ctx.gameplay.copy.alloc_brid();
                let sim = gserver_gameplay::battle_copy::simulate_battle_with_extra(
                    brid,
                    true,
                    &team1,
                    &team2,
                    u1,
                    u2,
                    &[],
                    BTreeMap::new(),
                );
                ctx.gameplay.copy.record_battle(sim.clone());
                let is_win = sim.is_win;
                let add_int = if is_win { 50 } else { 10 };
                let battle_zlib = sim.to_zlib_amf3_report_bytes();
                let fight_ret = sim.to_amf3_report_bytes();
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
