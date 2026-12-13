use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    let _ = (uid, is_tm, now_ts, now_i64);
    match m {
        "mine.getMyPageInfo"
        | "mine.getPageInfo"
        | "worldMine.getMyPageInfo"
        | "worldMine.getPageInfo" => {
            let (state_key, is_cs) = mine_state_key(m);
            let is_my = m.ends_with(".getMyPageInfo");
            let settle_pushes = settle_expired_mine_captures_if_needed(
                ctx.store,
                ctx.gameplay,
                uid,
                is_tm,
                state_key,
                now_ts,
            );
            let Some(caller_snapshot) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            let shared_pits = load_shared_mine_pits(
                ctx.store,
                is_cs,
                is_tm,
                now_ts,
                Some((caller_snapshot, state_key)),
            );
            let mut page_ids = Vec::new();
            if is_my {
                let req_field = arg_i64(req, 0).unwrap_or(1);
                let default_page = req
                    .args
                    .get(1)
                    .and_then(val_as_i64_loose)
                    .filter(|&id| id > 0)
                    .unwrap_or(if req_field == 2 { 2001 } else { 1001 });
                let first_cap = shared_pits
                    .values()
                    .filter(|pit| pit.get("occupant_uid").and_then(PlayerJson::as_u64) == Some(uid))
                    .filter_map(|pit| pit.get("page").and_then(PlayerJson::as_i64))
                    .find(|&id| {
                        id > 0 && ((req_field == 2 && id >= 2000) || (req_field != 2 && id < 2000))
                    });
                page_ids.push(first_cap.unwrap_or(default_page));
            } else {
                if let Some(first) = req.args.first() {
                    match first {
                        Value::Array { dense, assoc } => {
                            for v in dense.iter().chain(assoc.iter().map(|(_, v)| v)) {
                                if let Some(id) = val_as_i64_loose(v).filter(|&id| id > 0) {
                                    page_ids.push(id);
                                }
                            }
                        }
                        v => {
                            if let Some(id) = val_as_i64_loose(v).filter(|&id| id > 0) {
                                page_ids.push(id);
                            }
                        }
                    }
                }
                if page_ids.is_empty() {
                    page_ids.push(1001);
                }
            }
            let out_pages = page_ids
                .into_iter()
                .map(|pid| {
                    let pos_dense: Vec<Value> = shared_pits
                        .values()
                        .filter(|pit| {
                            pit.get("page").and_then(PlayerJson::as_i64).unwrap_or(0) == pid
                        })
                        .map(|pit| {
                            build_shared_mine_pit_dto(
                                ctx.store,
                                ctx.gameplay,
                                pit,
                                is_cs,
                                state_key,
                            )
                        })
                        .collect();
                    (pid.to_string(), Value::dense_array(pos_dense))
                })
                .collect();
            rpc_ok_with_pushes(
                Value::Array {
                    dense: Vec::new(),
                    assoc: out_pages,
                },
                settle_pushes,
            )
        }

        "mine.getTechInfo" | "worldMine.getTechInfo" => {
            let (state_key, _) = mine_state_key(m);
            let settle_pushes = settle_expired_mine_captures_if_needed(
                ctx.store,
                ctx.gameplay,
                uid,
                is_tm,
                state_key,
                now_ts,
            );
            let Some(p) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            let st = p.va_config.get(state_key);
            let cap_time = st
                .and_then(|v| v.get("capture_time"))
                .and_then(PlayerJson::as_u64)
                .unwrap_or(0);
            let opened: Vec<Value> = st
                .and_then(|v| v.get("opened_tech"))
                .and_then(PlayerJson::as_array)
                .map(|arr| {
                    arr.iter()
                        .filter_map(PlayerJson::as_i64)
                        .map(|id| Value::Int(id as i32))
                        .collect()
                })
                .unwrap_or_default();
            rpc_ok_with_pushes(
                vmap!("capture_time" => cap_time, "opened_tech" => Value::dense_array(opened)),
                settle_pushes,
            )
        }

        "mine.openTech" | "worldMine.openTech" => {
            let (state_key, _) = mine_state_key(m);
            let tech_id = arg_i64(req, 0).unwrap_or(1).clamp(1, 6) as u32;
            let _ = settle_expired_mine_captures_if_needed(
                ctx.store,
                ctx.gameplay,
                uid,
                is_tm,
                state_key,
                now_ts,
            );
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p
                        .va_config
                        .get(state_key)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let mut opened: Vec<u32> = st
                        .get("opened_tech")
                        .and_then(PlayerJson::as_array)
                        .map(|arr| {
                            arr.iter()
                                .filter_map(PlayerJson::as_u64)
                                .map(|v| v as u32)
                                .collect()
                        })
                        .unwrap_or_default();
                    if !opened.contains(&tech_id) {
                        // Authentic mine.db::mine_tech.cost = 2|200 (200 Gold)
                        p.consume_currency(CurrencyType::Gold, 200, now_ts)?;
                        opened.push(tech_id);
                        opened.sort_unstable();
                    }
                    st.insert(
                        "opened_tech".into(),
                        PlayerJson::Array(opened.into_iter().map(PlayerJson::from).collect()),
                    );
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "mine.attack"
        | "worldMine.attack"
        | "mine.grabPit"
        | "mine.robPit"
        | "mine.occupyPit"
        | "worldMine.grabPit"
        | "worldMine.robPit"
        | "worldMine.occupyPit" => {
            let (state_key, is_cs) = mine_state_key(m);
            let page = arg_i64(req, 0).unwrap_or(1001).max(1) as u32;
            let position = arg_i64(req, 1).unwrap_or(1).clamp(1, 9) as u32;
            let key = format!("{page}_{position}");
            let settle_pushes = settle_expired_mine_captures_if_needed(
                ctx.store,
                ctx.gameplay,
                uid,
                is_tm,
                state_key,
                now_ts,
            );

            let (
                mut shared_pits,
                attacker_name,
                attacker_pid,
                attacker_sid,
                attacker_utid,
                attacker_lv,
                attacker_eff_fc,
                team1,
                u1,
            ) = {
                let Some(caller_ref) = ctx.store.get_player(uid) else {
                    return rpc_err("player_missing");
                };
                let pits = load_shared_mine_pits(
                    ctx.store,
                    is_cs,
                    is_tm,
                    now_ts,
                    Some((caller_ref, state_key)),
                );
                let (team1, gp_lv, gp_fc) = if let Some(gp) = ctx
                    .gameplay
                    .players_map(ctx.is_tm)
                    .get(&caller_ref.uid)
                    .or_else(|| ctx.gameplay.players_map(ctx.is_tm).get(&uid))
                {
                    (
                        gserver_gameplay::battle_copy::extract_player_combat_units(gp),
                        gp.level,
                        gp.fight_force(),
                    )
                } else {
                    let gp = gserver_gameplay::state_sync::profile_to_gameplay_state_with_store(
                        caller_ref,
                        Some(ctx.data_store),
                    );
                    let units = gserver_gameplay::battle_copy::extract_player_combat_units(&gp);
                    (units, gp.level, gp.fight_force())
                };
                let eff_fc = caller_ref.fc.max(gp_fc);
                let dto1 = gserver_gameplay::battle_copy::build_user_battle_dto_with_utid(
                    uid,
                    &caller_ref.uname,
                    caller_ref.utid,
                    caller_ref.level,
                    caller_ref.vip,
                    eff_fc,
                    caller_ref.dress_id,
                );
                (
                    pits,
                    caller_ref.uname.clone(),
                    caller_ref.pid.parse::<i64>().unwrap_or(uid as i64).max(0) as u64,
                    caller_ref.server_id.max(1),
                    caller_ref.utid.max(1),
                    gp_lv,
                    eff_fc,
                    team1,
                    dto1,
                )
            };

            let existing_pit = shared_pits.get(&key).cloned();
            let prev_owner_uid = existing_pit
                .as_ref()
                .and_then(|pit| pit.get("occupant_uid").and_then(PlayerJson::as_u64))
                .unwrap_or(0);

            if prev_owner_uid == uid {
                return rpc_ok_ret("already_owner");
            }
            if let Some(ref pit) = existing_pit {
                let protect_until = pit
                    .get("protect_time")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                if prev_owner_uid > 0 && protect_until > now_ts {
                    return rpc_ok_ret("protected");
                }
            }

            let target_gold_zone = page >= 2000;
            let my_zone_caps = shared_pits
                .values()
                .filter(|pit| {
                    pit.get("occupant_uid").and_then(PlayerJson::as_u64) == Some(uid)
                        && (is_cs
                            || (pit.get("page").and_then(PlayerJson::as_u64).unwrap_or(0) >= 2000)
                                == target_gold_zone)
                })
                .count();
            if my_zone_caps >= 1 {
                return rpc_ok_ret("capture_limit");
            }

            let guard_spec = if let Some(pit) = existing_pit.as_ref().filter(|_| prev_owner_uid > 0)
            {
                let def_lv =
                    (pit.get("level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32).max(1);
                let dfc = pit
                    .get("fight_force")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(1_000);
                let def_name = pit
                    .get("uname")
                    .and_then(PlayerJson::as_str)
                    .unwrap_or("ChủMỏ");
                let def_utid = pit.get("utid").and_then(PlayerJson::as_u64).unwrap_or(1) as u32;
                PvpGuardFallback {
                    dto_uid: prev_owner_uid,
                    stronghold_id: 100_101,
                    hid_base: 8_600_000 + u64::from(position),
                    uname: def_name,
                    utid: Some(def_utid),
                    level: def_lv,
                    fight_force: dfc,
                    dress_id: 0,
                }
            } else {
                let guard_lv = attacker_lv.saturating_sub(2).max(1);
                let dfc = (attacker_eff_fc / 2).max(500);
                PvpGuardFallback {
                    dto_uid: 0,
                    stronghold_id: 100_101,
                    hid_base: 9_400_000 + u64::from(position),
                    uname: "Thủ Vệ Mỏ",
                    utid: None,
                    level: guard_lv,
                    fight_force: dfc,
                    dress_id: 0,
                }
            };
            let opp = build_pvp_combat_opponent(
                ctx,
                prev_owner_uid,
                8_500_000 + u64::from(position) * 10,
                guard_spec,
            );
            let (team2, u2, defender_fc) = (opp.team, opp.user_dto, opp.fight_force);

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

            let capture_gold = if is_cs {
                mine_cs_prop_spec(mine_cs_template_id(page, position)).2
            } else if page >= 2000 {
                50
            } else {
                0
            };
            let def_name_for_rep = existing_pit
                .as_ref()
                .and_then(|pit| pit.get("uname").and_then(PlayerJson::as_str))
                .unwrap_or(if is_cs {
                    "Thủ Vệ Thành"
                } else {
                    "Thủ Vệ Mỏ"
                })
                .to_owned();
            let def_utid_for_rep = existing_pit
                .as_ref()
                .and_then(|pit| pit.get("utid").and_then(PlayerJson::as_u64))
                .unwrap_or(2)
                .max(1) as u32;
            let def_sid_for_rep = existing_pit
                .as_ref()
                .and_then(|pit| pit.get("server_id").and_then(PlayerJson::as_u64))
                .unwrap_or(u64::from(attacker_sid)) as u32;
            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                p.consume_currency(CurrencyType::Execution, 5, now_ts)?;
                if capture_gold > 0 {
                    p.consume_currency(CurrencyType::Gold, capture_gold, now_ts)?;
                }
                // Authentic `mine.db:mine_prop.exp_reward = 0\~20` (`20 * level`), matching `mod_mine.lua:193`.
                let mine_exp = 20u64.saturating_mul(u64::from(p.level.max(1)));
                p.grant_authentic_exp(mine_exp);
                let mut st = p
                    .va_config
                    .get(state_key)
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                if sim.is_win {
                    let caps = st
                        .entry("captures".into())
                        .or_insert_with(PlayerJson::empty_object)
                        .as_object_mut()
                        .expect("object");
                    caps.insert(
                        key.clone(),
                        PlayerJson::Object(BTreeMap::from([
                            ("page".into(), PlayerJson::from(page)),
                            ("position".into(), PlayerJson::from(position)),
                            ("begin_time".into(), PlayerJson::from(now_ts)),
                            ("extend_num".into(), PlayerJson::from(0u32)),
                        ])),
                    );
                }
                push_mine_report(
                    &mut st,
                    MineReportSpec {
                        is_win: sim.is_win,
                        attack_uname: &attacker_name,
                        attack_utid: attacker_utid,
                        attack_sid: attacker_sid,
                        defend_uname: &def_name_for_rep,
                        defend_utid: def_utid_for_rep,
                        defend_sid: def_sid_for_rep,
                        page,
                        position,
                        now_ts,
                    },
                );
                p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                Ok(())
            }) {
                return rpc_err(map_player_err(e));
            }

            let mut peer_pushes = Vec::new();
            let mut extra = settle_pushes;
            if sim.is_win {
                if prev_owner_uid > 0
                    && prev_owner_uid != uid
                    && ctx.store.get_player(prev_owner_uid).is_some()
                {
                    let prev_settled = ctx
                        .store
                        .mutate_player(prev_owner_uid, now_ts, |prev_p| {
                            let mut settled =
                                settle_expired_mine_captures_in_profile(prev_p, state_key, now_ts);
                            let bonus_bps = mine_tech_bonus(prev_p.va_config.get(state_key));
                            let mut pst = prev_p
                                .va_config
                                .get(state_key)
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            if let Some(old_cap) = pst
                                .get_mut("captures")
                                .and_then(PlayerJson::as_object_mut)
                                .and_then(|c| c.remove(&key))
                            {
                                let bt = old_cap
                                    .get("begin_time")
                                    .and_then(PlayerJson::as_u64)
                                    .unwrap_or(now_ts);
                                let ext = old_cap
                                    .get("extend_num")
                                    .and_then(PlayerJson::as_u64)
                                    .unwrap_or(0);
                                let elapsed =
                                    now_ts.saturating_sub(bt).min(pit_max_duration_secs(ext));
                                let prev_ct = pst
                                    .get("capture_time")
                                    .and_then(PlayerJson::as_u64)
                                    .unwrap_or(0);
                                pst.insert(
                                    "capture_time".into(),
                                    PlayerJson::from(prev_ct.saturating_add(elapsed)),
                                );
                                settled.push(SettledMineCapture {
                                    is_cs,
                                    page,
                                    pos: position,
                                    elapsed,
                                    bonus_bps,
                                });
                            }
                            let mut enemies = pst
                                .get("enemies")
                                .and_then(PlayerJson::as_array)
                                .map(<[PlayerJson]>::to_vec)
                                .unwrap_or_default();
                            push_capped_history(
                                &mut enemies,
                                PlayerJson::Object(BTreeMap::from([
                                    ("uid".into(), PlayerJson::from(uid)),
                                    ("pid".into(), PlayerJson::from(attacker_pid)),
                                    ("server_id".into(), PlayerJson::from(attacker_sid)),
                                    ("uname".into(), PlayerJson::from(attacker_name.clone())),
                                    ("page".into(), PlayerJson::from(page)),
                                    ("position".into(), PlayerJson::from(position)),
                                    ("attack_num".into(), PlayerJson::from(1u32)),
                                    ("update_time".into(), PlayerJson::from(now_ts)),
                                ])),
                            );
                            pst.insert("enemies".into(), PlayerJson::Array(enemies));
                            let prev_uname = prev_p.uname.clone();
                            let prev_utid = prev_p.utid.max(1);
                            let prev_sid = prev_p.server_id.max(1);
                            push_mine_report(
                                &mut pst,
                                MineReportSpec {
                                    is_win: false,
                                    attack_uname: &attacker_name,
                                    attack_utid: attacker_utid,
                                    attack_sid: attacker_sid,
                                    defend_uname: &prev_uname,
                                    defend_utid: prev_utid,
                                    defend_sid: prev_sid,
                                    page,
                                    position,
                                    now_ts,
                                },
                            );
                            prev_p
                                .va_config
                                .insert(state_key.into(), PlayerJson::Object(pst));
                            Ok(settled)
                        })
                        .unwrap_or_default();
                    for env in deliver_mine_settlements_to_reward_center(
                        ctx.store,
                        ctx.gameplay,
                        prev_owner_uid,
                        is_tm,
                        &prev_settled,
                        now_ts,
                    ) {
                        peer_pushes.push((prev_owner_uid, env));
                    }
                }

                let dto = {
                    let updated = ctx.store.get_player(uid).expect("exists");
                    let bonus = mine_tech_bonus(updated.va_config.get(state_key));
                    if let PlayerJson::Object(rec) =
                        build_shared_pit_record(updated, uid, page, position, now_ts, 0, 0, bonus)
                    {
                        shared_pits.insert(key.clone(), rec);
                    }
                    build_mine_capture_dto_ext(
                        updated,
                        ctx.gameplay,
                        uid,
                        is_cs,
                        bonus,
                        page as i32,
                        position as i32,
                        now_ts,
                        0,
                        0,
                    )
                };
                save_shared_mine_pits(ctx.store, is_cs, is_tm, &shared_pits, now_ts);
                if prev_owner_uid > 0 && prev_owner_uid != uid {
                    peer_pushes.push((
                        prev_owner_uid,
                        mine_refresh_push(is_cs, is_tm, dto.clone(), now_i64),
                    ));
                }
                extra.push(mine_refresh_push(is_cs, is_tm, dto, now_i64));
            }

            let (fight_ret_bytes, battle_bytes) = sim.to_both_report_bytes();
            let is_win = sim.is_win;
            ctx.finish_sync(None, &[], true, extra, peer_pushes, false, |_| {
                vmap!(
                    "ret" => "ok",
                    "is_win" => is_win,
                    "result" => i32::from(is_win),
                    "brid" => brid,
                    "fight_force" => defender_fc,
                    "battleRecord" => Value::ByteArray(battle_bytes),
                    "fightRet" => Value::ByteArray(fight_ret_bytes),
                )
            })
        }
        _ => None,
    }
}
