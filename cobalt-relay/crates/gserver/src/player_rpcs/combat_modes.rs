use super::ctx::*;
use crate::bridge::{dto_to_amf3, player_json_to_amf3, u64_to_amf3};
use gserver_player::{BagDelta, CurrencyType, JsonValue as PlayerJson, PlayerProfile};
use gserver_protocol::{RpcRequest, Value};
use std::collections::BTreeMap;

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

pub(super) struct PreparedAttacker {
    pub(super) level: u32,
    pub(super) fc: u64,
    pub(super) energy: u64,
    pub(super) formation: [u64; 6],
    pub(super) team1: Vec<gserver_gameplay::battle_copy::CombatUnit>,
    pub(super) u1: gserver_gameplay::protocol::DtoValue,
}

pub(super) fn p13_extract_combat_team_and_dto(
    ctx: &RpcCtx<'_>,
    target_uid: u64,
    prof: &PlayerProfile,
) -> (
    u32,
    [u64; 6],
    Vec<gserver_gameplay::battle_copy::CombatUnit>,
    gserver_gameplay::protocol::DtoValue,
) {
    if let Some(gp) = ctx
        .gameplay
        .players_map(ctx.is_tm)
        .get(&prof.uid)
        .or_else(|| ctx.gameplay.players_map(ctx.is_tm).get(&target_uid))
    {
        let team = gserver_gameplay::battle_copy::extract_player_combat_units(gp);
        let dto = gserver_gameplay::battle_copy::build_user_battle_dto_with_utid(
            target_uid,
            &prof.uname,
            prof.utid,
            prof.level,
            prof.vip,
            prof.fc.max(gp.fight_force()),
            prof.dress_id,
        );
        (gp.level, gp.roster.formation, team, dto)
    } else {
        let gp = crate::bridge::profile_to_gameplay_state_with_store(prof, Some(ctx.data_store));
        let team = gserver_gameplay::battle_copy::extract_player_combat_units(&gp);
        let dto = gserver_gameplay::battle_copy::build_user_battle_dto_with_utid(
            target_uid,
            &prof.uname,
            prof.utid,
            prof.level,
            prof.vip,
            prof.fc.max(gp.fight_force()),
            prof.dress_id,
        );
        (gp.level, gp.roster.formation, team, dto)
    }
}

pub(super) fn p13_prepare_attacker(
    ctx: &RpcCtx<'_>,
    state_key: &str,
) -> Option<(PreparedAttacker, BTreeMap<String, PlayerJson>)> {
    let prof = ctx.store.get_player(ctx.uid)?;
    let (gp_lv, formation, team1, u1) = p13_extract_combat_team_and_dto(ctx, ctx.uid, prof);
    let st = p13_load_state(prof, state_key);
    Some((
        PreparedAttacker {
            level: gp_lv.max(prof.level),
            fc: prof.fc,
            energy: prof.currency(CurrencyType::Energy),
            formation,
            team1,
            u1,
        },
        st,
    ))
}

#[inline]
pub(super) fn p13_state_ref<'a>(
    p: &'a PlayerProfile,
    key: &str,
) -> Option<&'a BTreeMap<String, PlayerJson>> {
    p.va_config.get(key).and_then(PlayerJson::as_object)
}

pub(super) fn p13_enrich_attack_amf3(
    sim: &gserver_gameplay::battle_copy::SimulatedBattle,
    extra_fields: Vec<(&str, Value)>,
) -> Value {
    let mut base = dto_to_amf3(&sim.server_attack_dto, false);
    let (raw_rep, zlib_rep) = sim.to_both_report_bytes();
    let fight_ret = Value::ByteArray(raw_rep);
    let battle_rec = Value::ByteArray(zlib_rep);
    if let Value::Object(ref mut obj) = base {
        obj.dynamic_members
            .push(("ret".into(), Value::String("ok".into())));
        obj.dynamic_members
            .push(("is_win".into(), Value::Bool(sim.is_win)));
        obj.dynamic_members
            .push(("result".into(), Value::Int(i32::from(sim.is_win))));
        obj.dynamic_members
            .push(("appraisal".into(), Value::Int(sim.appraisal as i32)));
        obj.dynamic_members.push(("fightRet".into(), fight_ret));
        obj.dynamic_members
            .push(("battleRecord".into(), battle_rec));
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
    if let Value::Array {
        assoc: ref old_assoc,
        ..
    } = base
    {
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
    Value::Array {
        dense: Vec::new(),
        assoc,
    }
}

pub(super) fn p13_load_state(p: &PlayerProfile, key: &str) -> BTreeMap<String, PlayerJson> {
    p.va_config
        .get(key)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default()
}

fn build_passcity_info_value(p: &PlayerProfile, state_key: &str) -> Value {
    let st = p13_load_state(p, state_key);
    let get_i32 = |k: &str, d: i32| {
        st.get(k)
            .and_then(PlayerJson::as_i64)
            .map_or(d, |v| v as i32)
    };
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
    let mut arr_hero_hids = Vec::new();
    for (&slot, &hid) in &p.formation.position {
        if hid == 0 {
            continue;
        }
        let Some(h) = p.heroes.get(&hid) else {
            continue;
        };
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
        let hp_pct = ((cur_hp.saturating_mul(100)) / max_hp).clamp(0, 100) as i32;
        let hero_fc = (stats.max_hp / 5 + stats.effective_atk * 4 + stats.pdef * 2 + stats.mdef * 2)
            .max(1) as u64;
        arr_hero_hids.push(u64_to_amf3(hid));
        arr_hero_entries.push(vmap!(
            "hid" => hid,
            "htid" => h.htid as i32,
            "level" => h.level as i32,
            "evolve_level" => h.evolve_level as i32,
            "hero_fight_force" => hero_fc,
            "hpPercent" => hp_pct,
            "curHp" => cur_hp as u64,
            "currHp" => cur_hp as u64,
            "maxHp" => max_hp as u64,
            "curRage" => cur_rage,
            "maxRage" => 100i32,
            "position" => (slot.saturating_sub(1)) as i32,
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
        "end_layer" => get_i32("end_layer", 0),
        "va_list" => Value::dense_array(arr_hero_hids),
        "va_position" => st
            .get("va_position")
            .map(player_json_to_amf3)
            .unwrap_or_else(Value::empty_array),
        "va_team" => vmap!("arrHero" => Value::dense_array(arr_hero_entries)),
        "va_box" => Value::dense_array(va_box_arr),
    )
}

#[allow(clippy::too_many_lines, clippy::cognitive_complexity)]
pub(super) fn try_handle_pve_combat_modes_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;

    if let Some(sub) = m.strip_prefix("passcity.") {
        let state_key = if is_tm {
            "passcity_state_tm"
        } else {
            "passcity_state_main"
        };
        return match sub {
            "getInfo" => ctx.read_profile(|p| build_passcity_info_value(p, state_key)),
            "gotoBattle" => ctx.mutate_quiet(|p| {
                let mut st = p13_load_state(p, state_key);
                let begin = st
                    .get("begin_layer")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                let atk_num = st
                    .get("attack_num")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0)
                    .saturating_add(1);
                st.insert("stage".into(), PlayerJson::from(1u32));
                st.insert("attack_num".into(), PlayerJson::from(atk_num));
                st.insert("now_layer".into(), PlayerJson::from(begin));
                st.insert("end_layer".into(), PlayerJson::from(0u32));
                st.remove("opened_boxes");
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
                    let free_used = st
                        .get("recover_num_free")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    if free_used == 0 {
                        st.insert("recover_num_free".into(), PlayerJson::from(1u32));
                    } else {
                        p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                        let paid = st
                            .get("recover_num")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0);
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
                        let field = if is_elite {
                            "elite_buy_attack_num"
                        } else {
                            "buy_attack_num"
                        };
                        let prev = st.get(field).and_then(PlayerJson::as_u64).unwrap_or(0);
                        st.insert(field.into(), PlayerJson::from(prev + cnt));
                        p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                        Ok(())
                    },
                    |_, ()| Value::String("ok".into()),
                )
            }
            "attack" | "pass" => {
                let Some((atk, st)) = p13_prepare_attacker(ctx, state_key) else {
                    return rpc_err("player_missing");
                };
                let PreparedAttacker {
                    formation,
                    mut team1,
                    u1,
                    ..
                } = atk;
                let now_layer = st
                    .get("now_layer")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0) as u32;
                let expected_layer = now_layer.saturating_add(1);
                if expected_layer > 420 {
                    return rpc_err("passcity_all_cleared");
                }
                let req_layer = arg_i64(req, 0)
                    .filter(|&v| v > 0)
                    .map(|v| {
                        let u = v as u32;
                        if u > 400_000 {
                            u - 400_000
                        } else {
                            u
                        }
                    })
                    .unwrap_or(expected_layer);
                if req_layer != expected_layer || !(1..=420).contains(&req_layer) {
                    return rpc_err("passcity_stage_locked");
                }

                if let Some(hp_obj) = st.get("hero_hp").and_then(PlayerJson::as_object) {
                    for u in &mut team1 {
                        if let Some(saved) =
                            hp_obj.get(&u.hid.to_string()).and_then(PlayerJson::as_i64)
                        {
                            u.cur_hp = saved.clamp(0, u.max_hp);
                        }
                    }
                }
                if let Some(rg_obj) = st.get("hero_rage").and_then(PlayerJson::as_object) {
                    for u in &mut team1 {
                        if let Some(saved) =
                            rg_obj.get(&u.hid.to_string()).and_then(PlayerJson::as_i64)
                        {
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
                    strongh_id, &team1, monster_lv,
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
                        pst.insert(
                            "last_sim_rage".into(),
                            PlayerJson::Object(post_rage.clone()),
                        );
                        p.va_config
                            .insert(state_key.into(), PlayerJson::Object(pst));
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

                let (effective_win, final_hp, final_rage) =
                    if st.get("last_sim_layer").and_then(PlayerJson::as_u64)
                        == Some(u64::from(req_layer))
                    {
                        let w = st
                            .get("last_sim_win")
                            .and_then(PlayerJson::as_bool)
                            .unwrap_or(sim.is_win);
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
                        let prev_max = pst
                            .get("max_layer")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0) as u32;
                        let new_max = prev_max.max(req_layer);
                        pst.insert("max_layer".into(), PlayerJson::from(new_max));
                        pst.insert(
                            "elite_max_layer".into(),
                            PlayerJson::from((new_max / 6).clamp(1, 20)),
                        );
                        p.grant_currency(CurrencyType::PetCoin, pet_coin, now_ts);
                        p.grant_currency(CurrencyType::Copper, copper, now_ts);
                    }
                    p.va_config
                        .insert(state_key.into(), PlayerJson::Object(pst));
                    Ok(())
                }) {
                    return rpc_err(map_player_err(e));
                }

                let state_entries: Vec<(String, Value)> = formation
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
                        Value::dense_array(vec![
                            Value::Int(28),
                            Value::Int(0),
                            u64_to_amf3(pet_coin),
                        ]),
                        Value::dense_array(vec![Value::Int(1), Value::Int(0), u64_to_amf3(copper)]),
                    ])
                } else {
                    Value::empty_array()
                };
                let (raw_rep, zlib_rep) = sim.to_both_report_bytes();
                let fight_ret = Value::ByteArray(raw_rep);
                let battle_rec = Value::ByteArray(zlib_rep);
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
                let (box_layer, mut opened) = {
                    let Some(snap) = ctx.store.get_player(uid) else {
                        return rpc_err("player_missing");
                    };
                    let st = p13_state_ref(snap, state_key);
                    let now_layer = st
                        .and_then(|m| m.get("now_layer"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0) as u32;
                    let box_layer = arg_i64(req, 0)
                        .filter(|&v| v > 0)
                        .map(|v| v as u32)
                        .unwrap_or(now_layer);
                    if box_layer == 0 || box_layer > now_layer || !box_layer.is_multiple_of(6) {
                        return rpc_err("passcity_box_locked");
                    }
                    let opened: Vec<u32> = st
                        .and_then(|m| m.get("opened_boxes"))
                        .and_then(PlayerJson::as_array)
                        .map(|a| {
                            a.iter()
                                .filter_map(PlayerJson::as_u64)
                                .map(|v| v as u32)
                                .collect()
                        })
                        .unwrap_or_default();
                    (box_layer, opened)
                };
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
                let Some((atk, st)) = p13_prepare_attacker(ctx, state_key) else {
                    return rpc_err("player_missing");
                };
                let PreparedAttacker { team1, u1, .. } = atk;
                let max_layer = st
                    .get("max_layer")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0) as u32;
                let elite_cur = st
                    .get("elite_cur_layer")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0) as u32;
                let elite_max = ((max_layer / 6).max(u32::from(max_layer > 0))).min(20);
                let req_elite = arg_i64(req, 0)
                    .filter(|&v| v > 0)
                    .map(|v| {
                        let u = v as u32;
                        if u > 40_000 {
                            u - 40_000
                        } else {
                            u
                        }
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
                let (raw_rep, zlib_rep) = sim.to_both_report_bytes();
                let fight_ret = Value::ByteArray(raw_rep);
                let battle_rec = Value::ByteArray(zlib_rep);
                ctx.mutate_sync(
                    |p| {
                        let mut delta = BagDelta::new();
                        if is_win {
                            let mut pst = p13_load_state(p, state_key);
                            pst.insert(
                                "elite_cur_layer".into(),
                                PlayerJson::from(req_elite.max(elite_cur)),
                            );
                            let used = pst
                                .get("elite_attack_num")
                                .and_then(PlayerJson::as_u64)
                                .unwrap_or(0);
                            pst.insert("elite_attack_num".into(), PlayerJson::from(used + 1));
                            p.va_config
                                .insert(state_key.into(), PlayerJson::Object(pst));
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
                st.insert("stage".into(), PlayerJson::from(2u32));
                st.insert("now_layer".into(), PlayerJson::from(0u32));
                st.insert("end_layer".into(), PlayerJson::from(0u32));
                st.remove("opened_boxes");
                st.remove("hero_hp");
                st.remove("hero_rage");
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
                let max_layer = {
                    let Some(snap) = ctx.store.get_player(uid) else {
                        return rpc_err("player_missing");
                    };
                    p13_state_ref(snap, state_key)
                        .and_then(|st| st.get("max_layer"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0)
                };
                if max_layer == 0 {
                    return rpc_err("passcity_not_cleared");
                }
                let pet_coin = 30 * max_layer;
                let copper = 3_000 * max_layer;
                ctx.mutate_sync_user(
                    |p| {
                        let mut pst = p13_load_state(p, state_key);
                        pst.insert("now_layer".into(), PlayerJson::from(max_layer));
                        let mut opened: Vec<u64> = pst
                            .get("opened_boxes")
                            .and_then(PlayerJson::as_array)
                            .map(|a| a.iter().filter_map(PlayerJson::as_u64).collect())
                            .unwrap_or_default();
                        for fl in (6..=max_layer).step_by(6) {
                            if !opened.contains(&fl) {
                                opened.push(fl);
                            }
                        }
                        pst.insert(
                            "opened_boxes".into(),
                            PlayerJson::Array(opened.into_iter().map(PlayerJson::from).collect()),
                        );
                        p.va_config
                            .insert(state_key.into(), PlayerJson::Object(pst));
                        p.grant_currency(CurrencyType::PetCoin, pet_coin, now_ts);
                        p.grant_currency(CurrencyType::Copper, copper, now_ts);
                        Ok(())
                    },
                    |_, ()| {
                        let reward_arr = Value::dense_array(vec![
                            Value::dense_array(vec![
                                Value::Int(28),
                                Value::Int(0),
                                u64_to_amf3(pet_coin),
                            ]),
                            Value::dense_array(vec![
                                Value::Int(1),
                                Value::Int(0),
                                u64_to_amf3(copper),
                            ]),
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
                let cnt = arg_i64(req, 1)
                    .or_else(|| arg_i64(req, 0))
                    .unwrap_or(1)
                    .clamp(1, 10) as u32;
                let elite_cur = {
                    let Some(snap) = ctx.store.get_player(uid) else {
                        return rpc_err("player_missing");
                    };
                    p13_state_ref(snap, state_key)
                        .and_then(|st| st.get("elite_cur_layer"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0)
                };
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
                        let star =
                            ch_v.get("star").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                        let prize =
                            ch_v.get("prize").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                        let is_pass = ch_v
                            .get("is_pass")
                            .and_then(PlayerJson::as_i64)
                            .unwrap_or(0) as i32;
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
                let ch =
                    norm_chapter(arg_i64(req, 0).unwrap_or(i64::from(ch_base))).unwrap_or(ch_base);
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
                        p.va_config
                            .insert(state_key.clone(), PlayerJson::Object(st));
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
                        let prev_mask = ch_obj
                            .get("prize")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0) as u32;
                        if (prev_mask & (1 << box_idx)) != 0 {
                            return Err(gserver_player::PlayerError::InvalidParameter(
                                "already_claimed".into(),
                            ));
                        }
                        ch_obj.insert("prize".into(), PlayerJson::from(prev_mask | (1 << box_idx)));
                        p.va_config
                            .insert(state_key.clone(), PlayerJson::Object(st));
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
                        if sh
                            .get("va_strongh_box_reward")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0)
                            > 0
                        {
                            return Err(gserver_player::PlayerError::InvalidParameter(
                                "already_claimed".into(),
                            ));
                        }
                        sh.insert("va_strongh_box_reward".into(), PlayerJson::from(1u32));
                        p.va_config
                            .insert(state_key.clone(), PlayerJson::Object(st));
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

                let Some((atk, st)) = p13_prepare_attacker(ctx, &state_key) else {
                    return rpc_err("player_missing");
                };
                let PreparedAttacker { team1, u1, .. } = atk;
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
                    sid, &team1, monster_lv,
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

                let (sim_eval_mask, _) =
                    gserver_gameplay::battle_copy::evaluate_stage_stars(sid, &sim.telemetry);
                if sub == "attack" {
                    let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                        let mut pst = p13_load_state(p, &state_key);
                        pst.insert("last_sim_sid".into(), PlayerJson::from(sid));
                        pst.insert("last_sim_win".into(), PlayerJson::from(sim.is_win));
                        pst.insert("last_sim_mask".into(), PlayerJson::from(sim_eval_mask));
                        p.va_config
                            .insert(state_key.clone(), PlayerJson::Object(pst));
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

                let client_tele = req
                    .args
                    .get(2)
                    .and_then(|v| match v {
                        Value::ByteArray(b) | Value::ByteString(b) if !b.is_empty() => {
                            Some(b.as_slice())
                        }
                        Value::String(s) if !s.is_empty() => Some(s.as_bytes()),
                        _ => None,
                    })
                    .and_then(gserver_gameplay::battle_copy::parse_client_fight_report_telemetry);

                let (is_win, star_mask) = if let Some(tele) = client_tele {
                    let (mask, _) = gserver_gameplay::battle_copy::evaluate_stage_stars(sid, &tele);
                    (tele.is_win, mask)
                } else if st.get("last_sim_sid").and_then(PlayerJson::as_u64)
                    == Some(u64::from(sid))
                {
                    let w = st
                        .get("last_sim_win")
                        .and_then(PlayerJson::as_bool)
                        .unwrap_or(sim.is_win);
                    let m = st
                        .get("last_sim_mask")
                        .and_then(PlayerJson::as_u64)
                        .map_or(sim_eval_mask, |v| v as u32);
                    (w, if w { m.max(1) & 0b111 } else { 0 })
                } else {
                    (
                        sim.is_win,
                        if sim.is_win { sim_eval_mask.max(1) } else { 0 },
                    )
                };
                let copper_gain = 3_000 + u64::from(ch_offset) * 1_000 + u64::from(sh_idx) * 500;
                let item_qty = 1 + (sh_idx / 4);
                let (raw_rep, zlib_rep) = sim.to_both_report_bytes();
                let fight_ret = Value::ByteArray(raw_rep);
                let battle_rec = Value::ByteArray(zlib_rep);

                ctx.mutate_sync(
                    |p| {
                        let mut pst = p13_load_state(p, &state_key);
                        pst.remove("last_sim_sid");
                        pst.remove("last_sim_win");
                        pst.remove("last_sim_mask");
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
                let (is_passed, left) = {
                    let Some(snap) = ctx.store.get_player(uid) else {
                        return rpc_err("player_missing");
                    };
                    let st = p13_state_ref(snap, &state_key);
                    let passed = st
                        .and_then(|m| m.get("chapters"))
                        .and_then(|c| c.get(&ch.to_string()))
                        .and_then(|c| c.get("strongholds"))
                        .and_then(|s| s.get(&sid.to_string()))
                        .and_then(|s| s.get("va_is_pass"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    let left = st
                        .and_then(|m| m.get("left_num"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(3) as u32;
                    (passed, left)
                };
                if is_passed == 0 {
                    return rpc_err("stronghold_not_passed");
                }
                if left == 0 {
                    return rpc_err("no_attack_times");
                }
                let actual = cnt.min(left).max(1);
                let copper_each = 3_000u64 + u64::from(ch - ch_base) * 1_000;
                ctx.mutate_sync(
                    |p| {
                        let mut pst = p13_load_state(p, &state_key);
                        pst.insert(
                            "left_num".into(),
                            PlayerJson::from(left.saturating_sub(actual)),
                        );
                        p.va_config
                            .insert(state_key.clone(), PlayerJson::Object(pst));
                        p.grant_currency(
                            CurrencyType::Copper,
                            copper_each * u64::from(actual),
                            now_ts,
                        );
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
        let state_key = if is_tm {
            "animal_copy_state_tm"
        } else {
            "animal_copy_state_main"
        };
        return match sub {
            "getInfo" => ctx.read_profile(|p| {
                let st = p13_load_state(p, state_key);
                let get_i = |k: &str, d: i32| {
                    st.get(k)
                        .and_then(PlayerJson::as_i64)
                        .map_or(d, |v| v as i32)
                };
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
                let Some(snap) = ctx.store.get_player(uid) else {
                    return rpc_err("player_missing");
                };
                let st = p13_state_ref(snap, state_key);
                let pass_layer = st
                    .and_then(|m| m.get("pass_layer"))
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0) as u32;
                if layer > pass_layer + 1 {
                    return rpc_err("animal_layer_locked");
                }
                let layer_key = layer.to_string();
                let passed_slice = st
                    .and_then(|m| m.get("passed_nodes"))
                    .and_then(|m| m.get(&layer_key))
                    .and_then(PlayerJson::as_array);
                let entries: Vec<(String, Value)> = (1..=12u32)
                    .map(|pos| {
                        let is_pass = i32::from(
                            passed_slice
                                .is_some_and(|arr| arr.iter().any(|v| v.as_u64() == Some(u64::from(pos)))),
                        );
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
                let Some((atk, st)) = p13_prepare_attacker(ctx, state_key) else {
                    return rpc_err("player_missing");
                };
                let PreparedAttacker { team1, u1, .. } = atk;
                let pass_layer = st
                    .get("pass_layer")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0) as u32;
                if layer > pass_layer + 1 {
                    return rpc_err("animal_layer_locked");
                }
                let challenge_num = st
                    .get("challenge_num")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(5);
                if challenge_num == 0 {
                    return rpc_err("no_challenge_times");
                }
                let passed_vec: Vec<u32> = st
                    .get("passed_nodes")
                    .and_then(|m| m.get(&layer.to_string()))
                    .and_then(PlayerJson::as_array)
                    .map(|a| {
                        a.iter()
                            .filter_map(PlayerJson::as_u64)
                            .map(|v| v as u32)
                            .collect()
                    })
                    .unwrap_or_default();
                let reachable = if passed_vec.is_empty() {
                    animal_copy_neighbors(0).contains(&pos)
                } else {
                    passed_vec.contains(&pos)
                        || passed_vec
                            .iter()
                            .any(|&pnode| animal_copy_neighbors(pnode).contains(&pos))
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
                let (raw_rep, zlib_rep) = sim.to_both_report_bytes();
                let fight_ret = Value::ByteArray(raw_rep);
                let battle_rec = Value::ByteArray(zlib_rep);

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
                                PlayerJson::Array(
                                    pnodes.into_iter().map(PlayerJson::from).collect(),
                                ),
                            );
                            pst.insert("cur_layer".into(), PlayerJson::from(layer));
                            pst.insert("cur_pos".into(), PlayerJson::from(pos));
                            if pos >= 10 {
                                pst.insert(
                                    "pass_layer".into(),
                                    PlayerJson::from(pass_layer.max(layer)),
                                );
                            }
                            p.grant_currency(
                                CurrencyType::GodanimalCoin,
                                50 * u64::from(layer),
                                now_ts,
                            );
                            delta = p.add_item_with_delta(18_001, 2, now_ts)?.1;
                        } else {
                            pst.insert(
                                "challenge_num".into(),
                                PlayerJson::from(challenge_num.saturating_sub(1)),
                            );
                        }
                        p.va_config
                            .insert(state_key.into(), PlayerJson::Object(pst));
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
                let pass_layer = {
                    let Some(snap) = ctx.store.get_player(uid) else {
                        return rpc_err("player_missing");
                    };
                    p13_state_ref(snap, state_key)
                        .and_then(|st| st.get("pass_layer"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0) as u32
                };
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
                        let prev = vbox
                            .get(&layer.to_string())
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0);
                        vbox.insert(layer.to_string(), PlayerJson::from(prev + u64::from(times)));
                        p.va_config
                            .insert(state_key.into(), PlayerJson::Object(pst));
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
                let r = st
                    .get("reset_num")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                st.insert("reset_num".into(), PlayerJson::from(r + 1));
                st.insert("cur_layer".into(), PlayerJson::from(1u32));
                st.insert("cur_pos".into(), PlayerJson::from(0u32));
                st.insert("pass_layer".into(), PlayerJson::from(0u32));
                st.insert("challenge_num".into(), PlayerJson::from(5u32));
                st.insert("challenge_buy_num".into(), PlayerJson::from(0u32));
                st.remove("va_box");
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
                        let cur = st
                            .get("challenge_num")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(5);
                        let bought = st
                            .get("challenge_buy_num")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0);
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

    None
}
