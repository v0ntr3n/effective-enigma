use super::*;
use crate::tivo_world_snapshot::TivoWorldSnapshot;
use gserver_gameplay::battle_copy::build_attack_server_dto;
use gserver_gameplay::state_sync::{dto_to_amf3, u64_to_amf3};
use gserver_player::PlayerProfile;
use std::collections::btree_map::Entry;

fn parse_u64_val(v: &Value) -> Option<u64> {
    v.as_i64()
        .filter(|&n| n >= 0)
        .map(|n| n as u64)
        .or_else(|| v.as_str().and_then(|s| s.parse::<u64>().ok()))
}

fn entry_pid_srv(e: &PlayerJson) -> (u64, u64) {
    (
        e.get("pid").and_then(PlayerJson::as_u64).unwrap_or(0),
        e.get("serverid").and_then(PlayerJson::as_u64).unwrap_or(0),
    )
}

fn resolve_entry(
    entry: PlayerJson,
    replaced: &BTreeMap<String, PlayerJson>,
) -> (u64, u64, PlayerJson) {
    let (ep, es) = entry_pid_srv(&entry);
    if let Some(repl) = replaced.get(&format!("{ep}&{es}")) {
        let (rp, rs) = entry_pid_srv(repl);
        (
            if rp > 0 { rp } else { ep },
            if rs > 0 { rs } else { es },
            repl.clone(),
        )
    } else {
        (ep, es, entry)
    }
}

fn guildarmy_record_win(
    p: &mut PlayerProfile,
    st: &BTreeMap<String, PlayerJson>,
    defeated: &mut BTreeMap<String, PlayerJson>,
    snap: &TivoWorldSnapshot,
    now_ts: u64,
    pid: u64,
    server_id: u64,
) -> bool {
    let key = format!("{pid}&{server_id}");
    if let Entry::Vacant(vac) = defeated.entry(key) {
        let reward_id = guildarmy_find_meta(snap, now_ts, st, pid, server_id)
            .and_then(|m| m.get("reward_id").and_then(PlayerJson::as_u64))
            .unwrap_or(5);
        vac.insert(PlayerJson::from(now_ts));
        guildarmy_grant_win_reward(p, reward_id, now_ts);
        true
    } else {
        false
    }
}

fn guildarmy_lookup_army_info(
    snap: &TivoWorldSnapshot,
    now_ts: u64,
    pid: u64,
    server_id: u64,
) -> PlayerJson {
    let key = format!("{pid}&{server_id}");
    let Some(PlayerJson::Object(mut list_map)) = snap.rpc_rebased("guildarmy.getArmyList", now_ts)
    else {
        return PlayerJson::Object(BTreeMap::new());
    };
    if let Some(exact) = list_map.remove(&key) {
        return exact;
    }
    let keys: Vec<String> = list_map.keys().cloned().collect();
    if keys.is_empty() {
        return PlayerJson::Object(BTreeMap::new());
    }
    let pick_key = &keys[(pid as usize) % keys.len()];
    let mut chosen = list_map
        .remove(pick_key)
        .unwrap_or_else(PlayerJson::empty_object);
    if let (PlayerJson::Object(ref mut obj), Some(PlayerJson::Object(info_obj))) =
        (&mut chosen, snap.rpc_rebased("guildarmy.getInfo", now_ts))
    {
        if let Some(PlayerJson::Array(army)) = info_obj.get("army") {
            if let Some(meta) = army.iter().find(|e| {
                e.get("pid").and_then(PlayerJson::as_u64) == Some(pid)
                    && e.get("serverid").and_then(PlayerJson::as_u64) == Some(server_id)
            }) {
                if let Some(lv) = meta.get("level").and_then(PlayerJson::as_u64) {
                    obj.insert("level".into(), PlayerJson::from(lv));
                }
                if let Some(dr) = meta.get("dress_id").and_then(PlayerJson::as_u64) {
                    obj.insert("dress_id".into(), PlayerJson::from(dr));
                }
            }
        }
    }
    chosen
}

fn guildarmy_enemy_fc(info: &PlayerJson) -> u64 {
    info.get("fight_force")
        .and_then(|v| {
            v.as_u64()
                .or_else(|| v.as_str().and_then(|s| s.parse::<u64>().ok()))
        })
        .unwrap_or(500_000)
}

fn guildarmy_grant_win_reward(p: &mut PlayerProfile, reward_id: u64, now_ts: u64) {
    p.grant_currency(CurrencyType::Fame, 150, now_ts);
    let _ = match reward_id {
        1 => p.grant_currency(CurrencyType::Copper, 100_000, now_ts),
        2 | 5 => p.grant_currency(CurrencyType::Copper, 200_000, now_ts),
        3 | 6 => p.grant_currency(CurrencyType::Copper, 300_000, now_ts),
        4 | 7 => p.grant_currency(CurrencyType::Copper, 500_000, now_ts),
        8 => p.grant_currency(CurrencyType::Copper, 1_000_000, now_ts),
        9..=12 => p.grant_currency(CurrencyType::Gold, 20, now_ts),
        _ => p.grant_currency(CurrencyType::Copper, 200_000, now_ts),
    };
}

fn guildarmy_find_meta(
    snap: &TivoWorldSnapshot,
    now_ts: u64,
    st: &BTreeMap<String, PlayerJson>,
    pid: u64,
    server_id: u64,
) -> Option<PlayerJson> {
    let key = format!("{pid}&{server_id}");
    for repl in st_obj(st, "replaced").values() {
        if repl.get("pid").and_then(PlayerJson::as_u64) == Some(pid)
            && repl.get("serverid").and_then(PlayerJson::as_u64) == Some(server_id)
        {
            return Some(repl.clone());
        }
    }
    let Some(PlayerJson::Object(info_obj)) = snap.rpc_rebased("guildarmy.getInfo", now_ts) else {
        return None;
    };
    let Some(PlayerJson::Array(army)) = info_obj.get("army") else {
        return None;
    };
    army.iter()
        .find(|e| {
            let ep = e.get("pid").and_then(PlayerJson::as_u64).unwrap_or(0);
            let es = e.get("serverid").and_then(PlayerJson::as_u64).unwrap_or(0);
            format!("{ep}&{es}") == key
        })
        .cloned()
}

fn parse_u32_id_list(arg: Option<&Value>) -> Vec<u32> {
    let mut out = Vec::new();
    match arg {
        Some(Value::Array { dense, assoc }) => {
            for v in dense {
                if let Some(n) = parse_u64_val(v).filter(|&n| n > 0) {
                    out.push(n as u32);
                }
            }
            for (_, v) in assoc {
                if let Some(n) = parse_u64_val(v).filter(|&n| n > 0) {
                    out.push(n as u32);
                }
            }
        }
        Some(Value::Object(obj)) => {
            for (_, v) in &obj.dynamic_members {
                if let Some(n) = parse_u64_val(v).filter(|&n| n > 0) {
                    out.push(n as u32);
                }
            }
        }
        Some(v) => {
            if let Some(n) = parse_u64_val(v).filter(|&n| n > 0) {
                out.push(n as u32);
            }
        }
        None => {}
    }
    out
}

fn parse_pid_srv_pairs(arg: Option<&Value>) -> Vec<(u64, u64)> {
    let mut out = Vec::new();
    let extract_pair = |entry: &Value| -> Option<(u64, u64)> {
        match entry {
            Value::Array { dense, .. } if dense.len() >= 2 => {
                Some((parse_u64_val(&dense[0])?, parse_u64_val(&dense[1])?))
            }
            Value::Object(_) => {
                let p = entry
                    .get_field("0")
                    .or_else(|| entry.get_field("1"))
                    .or_else(|| entry.get_field("pid"))
                    .and_then(parse_u64_val)?;
                let s = entry
                    .get_field("1")
                    .or_else(|| entry.get_field("2"))
                    .or_else(|| entry.get_field("serverid"))
                    .and_then(parse_u64_val)?;
                Some((p, s))
            }
            _ => None,
        }
    };
    match arg {
        Some(Value::Array { dense, assoc }) => {
            for v in dense {
                if let Some(pair) = extract_pair(v) {
                    out.push(pair);
                }
            }
            for (_, v) in assoc {
                if let Some(pair) = extract_pair(v) {
                    out.push(pair);
                }
            }
        }
        Some(Value::Object(obj)) => {
            for (_, v) in &obj.dynamic_members {
                if let Some(pair) = extract_pair(v) {
                    out.push(pair);
                }
            }
        }
        _ => {}
    }
    out
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let snap = TivoWorldSnapshot::global();
    match m {
        "guildarmy.getInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "world_guildarmy");
            let Some(mut j) = snap.rpc_rebased("guildarmy.getInfo", now_ts) else {
                return Value::empty_array();
            };
            let defeated = st_obj(&st, "defeated");
            let replaced = st_obj(&st, "replaced");
            if let PlayerJson::Object(ref mut obj) = j {
                let mut claimed_ids: Vec<u32> = st_obj(&st, "score_rewards")
                    .keys()
                    .filter_map(|k| k.parse::<u32>().ok())
                    .collect();
                claimed_ids.sort_unstable();
                let mut u = BTreeMap::new();
                u.insert("score".into(), PlayerJson::from(st_u64(&st, "score", 0)));
                u.insert(
                    "stop_num".into(),
                    PlayerJson::from(st_u64(&st, "stop_num", 0)),
                );
                u.insert(
                    "va_score_reward".into(),
                    PlayerJson::Array(claimed_ids.into_iter().map(PlayerJson::from).collect()),
                );
                obj.insert("user".into(), PlayerJson::Object(u));

                if let Some(PlayerJson::Array(raw_army)) = obj.remove("army") {
                    let filtered = raw_army
                        .into_iter()
                        .filter_map(|entry| {
                            let (tp, ts, resolved) = resolve_entry(entry, &replaced);
                            (!defeated.contains_key(&format!("{tp}&{ts}"))).then_some(resolved)
                        })
                        .collect();
                    obj.insert("army".into(), PlayerJson::Array(filtered));
                }
            }
            player_json_to_amf3(&j)
        }),
        "guildarmy.getArmyList" | "guildarmy.getNewArmy" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "world_guildarmy");
            let replaced = st_obj(&st, "replaced");
            let mut out = BTreeMap::new();
            if let Some(PlayerJson::Object(info_obj)) =
                snap.rpc_rebased("guildarmy.getInfo", now_ts)
            {
                if let Some(PlayerJson::Array(army)) = info_obj.get("army") {
                    for entry in army {
                        let (tp, ts, _) = resolve_entry(entry.clone(), &replaced);
                        out.insert(
                            format!("{tp}&{ts}"),
                            guildarmy_lookup_army_info(snap, now_ts, tp, ts),
                        );
                    }
                }
            }
            player_json_to_amf3(&PlayerJson::Object(out))
        }),
        "guildarmy.getArmyInfo" => {
            let pid = arg_u64_loose(req, 0).unwrap_or(0);
            let server_id = arg_u64_loose(req, 1).unwrap_or(0);
            let info = guildarmy_lookup_army_info(snap, now_ts, pid, server_id);
            rpc_ok(player_json_to_amf3(&info))
        }
        "guildarmy.buyAtkNum" => {
            let cnt = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 20);
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, cnt * 50, now_ts)?;
                    let mut st = get_mode_state(p, "world_guildarmy");
                    st.insert(
                        "buy_num".into(),
                        PlayerJson::from(st_u64(&st, "buy_num", 0) + cnt),
                    );
                    save_mode_state(p, "world_guildarmy", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "guildarmy.attack" => {
            let pid = arg_u64_loose(req, 0).unwrap_or(0);
            let server_id = arg_u64_loose(req, 1).unwrap_or(0);
            let Some((att, _)) = p13_prepare_attacker(ctx, "guildarmy_atk") else {
                return rpc_err("player_not_found");
            };
            let enemy_info = guildarmy_lookup_army_info(snap, now_ts, pid, server_id);
            let enemy_lv = enemy_info
                .get("level")
                .and_then(PlayerJson::as_u64)
                .unwrap_or(100) as u32;
            let enemy_fc = guildarmy_enemy_fc(&enemy_info);
            let enemy_dress = enemy_info
                .get("dress_id")
                .and_then(PlayerJson::as_u64)
                .unwrap_or(0) as u32;
            let enemy_name = enemy_info
                .get("uname")
                .and_then(PlayerJson::as_str)
                .unwrap_or("Địch Thế Giới");
            let opp = build_pvp_combat_opponent(
                ctx,
                0,
                720_001,
                PvpGuardFallback {
                    dto_uid: pid.max(720_001),
                    stronghold_id: 100_101,
                    hid_base: 720_001,
                    uname: enemy_name,
                    utid: None,
                    level: enemy_lv.max(1),
                    fight_force: enemy_fc,
                    dress_id: enemy_dress,
                },
            );
            let brid = ctx.gameplay.copy.alloc_brid();
            let dto = build_attack_server_dto(
                brid,
                true,
                &att.team1,
                &opp.team,
                att.u1,
                opp.user_dto,
                &[],
            );
            rpc_ok(dto_to_amf3(&dto, true))
        }
        "guildarmy.pass" => {
            let pid = arg_u64_loose(req, 0).unwrap_or(0);
            let server_id = arg_u64_loose(req, 1).unwrap_or(0);
            let is_win = req.args.get(2).is_some_and(|v| {
                !matches!(v, Value::Null | Value::Undefined) && v.as_str() != Some("")
            });
            if !is_win {
                return rpc_ok(vmap!("battle_result" => 0));
            }
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_guildarmy");
                    let mut defeated = st_obj(&st, "defeated");
                    if guildarmy_record_win(p, &st, &mut defeated, snap, now_ts, pid, server_id) {
                        st.insert("defeated".into(), PlayerJson::Object(defeated));
                        st.insert(
                            "score".into(),
                            PlayerJson::from(st_u64(&st, "score", 0) + 10),
                        );
                        save_mode_state(p, "world_guildarmy", st);
                    }
                    Ok(())
                },
                |_, ()| vmap!("battle_result" => 1),
            )
        }
        "guildarmy.stopWar" => {
            let pid = arg_u64_loose(req, 0).unwrap_or(0);
            let server_id = arg_u64_loose(req, 1).unwrap_or(2900161);
            let old_key = format!("{pid}&{server_id}");
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_guildarmy");
                    let stop_num = st_u64(&st, "stop_num", 0);
                    if stop_num < 10 {
                        p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                    } else {
                        let extra = stop_num - 10;
                        let gold_cost = match extra {
                            0..=2 => 10,
                            3..=5 => 15,
                            6..=9 => 20,
                            10..=14 => 30,
                            _ => 50,
                        };
                        p.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
                    }
                    let next_stop = stop_num + 1;
                    st.insert("stop_num".into(), PlayerJson::from(next_stop));
                    let new_pid = pid.wrapping_add(100_000 + next_stop);
                    let mut new_entry = guildarmy_find_meta(snap, now_ts, &st, pid, server_id)
                        .unwrap_or_else(|| {
                            let mut m = BTreeMap::new();
                            m.insert("serverid".into(), PlayerJson::from(server_id));
                            m.insert("servername".into(), PlayerJson::from("s161"));
                            m.insert("uname".into(), PlayerJson::from("Địch Mới"));
                            m.insert("quality".into(), PlayerJson::from(6u32));
                            m.insert("utid".into(), PlayerJson::from(13u32));
                            m.insert("dress_id".into(), PlayerJson::from(50u32));
                            m.insert("level".into(), PlayerJson::from(110u32));
                            m.insert("reward_id".into(), PlayerJson::from(5u32));
                            PlayerJson::Object(m)
                        });
                    if let PlayerJson::Object(ref mut m) = new_entry {
                        m.insert("pid".into(), PlayerJson::from(new_pid));
                        m.insert("serverid".into(), PlayerJson::from(server_id));
                        m.insert("attack_time".into(), PlayerJson::from(0u32));
                        m.insert("first".into(), PlayerJson::from(0u32));
                    }
                    let mut replaced = st_obj(&st, "replaced");
                    replaced.insert(old_key.clone(), new_entry.clone());
                    st.insert("replaced".into(), PlayerJson::Object(replaced));
                    save_mode_state(p, "world_guildarmy", st);

                    let formation_date =
                        guildarmy_lookup_army_info(snap, now_ts, new_pid, server_id);
                    if let PlayerJson::Object(ref mut m) = new_entry {
                        // Exact Lua typo read by ManPVPTrucePanel:stopWarTip (`mod_legionBattle.lua:1925`)
                        m.insert("formation_date".into(), formation_date);
                    }
                    Ok(new_entry)
                },
                |_, new_entry| player_json_to_amf3(&new_entry),
            )
        }
        "guildarmy.receiveScoreReward" => {
            let ids = parse_u32_id_list(req.args.first());
            if ids.is_empty() {
                return rpc_err("invalid_reward_id");
            }
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_guildarmy");
                    let mut claimed = 0u64;
                    for id in ids {
                        if claim_mode_id(&mut st, "score_rewards", id).is_ok() {
                            claimed += 1;
                        }
                    }
                    if claimed == 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    save_mode_state(p, "world_guildarmy", st);
                    p.grant_currency(CurrencyType::Fame, claimed * 200, now_ts);
                    p.grant_currency(CurrencyType::Prestige, claimed * 1_000, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "guildarmy.sweep" => {
            let pid = arg_u64_loose(req, 0).unwrap_or(0);
            let server_id = arg_u64_loose(req, 1).unwrap_or(0);
            let enemy_info = guildarmy_lookup_army_info(snap, now_ts, pid, server_id);
            let enemy_fc = guildarmy_enemy_fc(&enemy_info);
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_guildarmy");
                    let mut defeated = st_obj(&st, "defeated");
                    if guildarmy_record_win(p, &st, &mut defeated, snap, now_ts, pid, server_id) {
                        st.insert("defeated".into(), PlayerJson::Object(defeated));
                        st.insert(
                            "score".into(),
                            PlayerJson::from(st_u64(&st, "score", 0) + 10),
                        );
                        save_mode_state(p, "world_guildarmy", st);
                    }
                    Ok(p.fc)
                },
                |_, my_fc| {
                    vmap!(
                        "battle_result" => 1,
                        "fightForce" => Value::dense_array(vec![
                            u64_to_amf3(my_fc),
                            u64_to_amf3(enemy_fc),
                        ]),
                    )
                },
            )
        }
        "guildarmy.sweepNew" | "guildarmy.sweepGroups" => {
            let requested = if m == "guildarmy.sweepGroups" {
                parse_pid_srv_pairs(req.args.first())
            } else {
                Vec::new()
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_guildarmy");
                    let mut defeated = st_obj(&st, "defeated");
                    let replaced = st_obj(&st, "replaced");
                    let targets: Vec<(u64, u64)> = if !requested.is_empty() {
                        requested.clone()
                    } else if let Some(PlayerJson::Object(info_obj)) =
                        snap.rpc_rebased("guildarmy.getInfo", now_ts)
                    {
                        info_obj
                            .get("army")
                            .and_then(PlayerJson::as_array)
                            .map(|arr| {
                                arr.iter()
                                    .filter_map(|e| {
                                        let (tp, ts, _) = resolve_entry(e.clone(), &replaced);
                                        (tp > 0 && !defeated.contains_key(&format!("{tp}&{ts}")))
                                            .then_some((tp, ts))
                                    })
                                    .collect()
                            })
                            .unwrap_or_default()
                    } else {
                        Vec::new()
                    };

                    let mut nested: BTreeMap<String, BTreeMap<String, PlayerJson>> =
                        BTreeMap::new();
                    let mut wins = 0u64;
                    for (tp, ts) in targets {
                        if guildarmy_record_win(p, &st, &mut defeated, snap, now_ts, tp, ts) {
                            wins += 1;
                        }
                        let mut cell = BTreeMap::new();
                        cell.insert("battle_result".into(), PlayerJson::from(1u32));
                        nested
                            .entry(tp.to_string())
                            .or_default()
                            .insert(ts.to_string(), PlayerJson::Object(cell));
                    }
                    if wins > 0 {
                        st.insert("defeated".into(), PlayerJson::Object(defeated));
                        st.insert(
                            "score".into(),
                            PlayerJson::from(st_u64(&st, "score", 0) + wins * 10),
                        );
                        save_mode_state(p, "world_guildarmy", st);
                    }
                    let root = nested
                        .into_iter()
                        .map(|(pk, sm)| (pk, PlayerJson::Object(sm)))
                        .collect();
                    Ok(PlayerJson::Object(root))
                },
                |_, out_json| player_json_to_amf3(&out_json),
            )
        }
        _ => None,
    }
}
