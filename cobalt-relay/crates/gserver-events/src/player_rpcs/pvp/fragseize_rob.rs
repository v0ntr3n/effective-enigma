use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let _ = (uid, is_tm, now_ts);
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
                        p.grant_authentic_exp(exp_gain);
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
                ctx.mutate_sync(
                    |p| {
                        let mut delta = BagDelta::new();
                        if use_gold {
                            p.consume_currency(CurrencyType::Gold, 20, now_ts)?;
                        } else {
                            delta = p.remove_item_by_template_with_delta(16_016, 1)?.1;
                        }
                        let mut st = p13_load_state(p, state_key);
                        st.insert("avoid_until".into(), PlayerJson::from(now_ts + 3_600));
                        p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                        Ok((delta, ()))
                    },
                    |_, ()| vmap!("ret" => "ok", "avoid_time" => now_ts + 3_600),
                )
            }
            (_, "sendResult") => rpc_ok_str(),
            _ => None,
        };
    }

    None
}
