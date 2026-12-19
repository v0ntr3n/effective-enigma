use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let _ = (uid, is_tm, now_ts);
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
                            let jf = |k: &str| {
                                node.and_then(|n| n.get(k))
                                    .and_then(PlayerJson::as_i64)
                                    .unwrap_or(0) as i32
                            };
                            (
                                sid.to_string(),
                                vmap!(
                                    "va_is_pass" => jf("va_is_pass"),
                                    "va_star_status" => jf("va_star_status"),
                                    "va_strongh_box_reward" => jf("va_strongh_box_reward"),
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
                        let ch_obj = ensure_ch_mut(&mut st, ch);
                        let cur_star =
                            ch_obj.get("star").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                        let req_stars = (box_idx + 1) * 4;
                        if cur_star < req_stars {
                            return Err(gserver_player::PlayerError::InvalidParameter(
                                "not_enough_stars".into(),
                            ));
                        }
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
                        let ch_obj = ensure_ch_mut(&mut st, ch);
                        let sh = ensure_sh_mut(ch_obj, sid);
                        if sh
                            .get("va_is_pass")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0)
                            == 0
                        {
                            return Err(gserver_player::PlayerError::InvalidParameter(
                                "stronghold_not_passed".into(),
                            ));
                        }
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
                            p.consume_currency(CurrencyType::Execution, 5, now_ts)?;
                            let cur_left = pst.get("left_num").and_then(PlayerJson::as_u64).unwrap_or(3);
                            pst.insert("left_num".into(), PlayerJson::from(cur_left.saturating_sub(1)));
                            let ch_obj = ensure_ch_mut(&mut pst, ch);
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
                            let prev_pass = ch_obj
                                .get("is_pass")
                                .and_then(PlayerJson::as_u64)
                                .unwrap_or(0);
                            ch_obj.insert("star".into(), PlayerJson::from(total_stars));
                            ch_obj.insert("is_pass".into(), PlayerJson::from(u32::from(all_passed)));
                            p.grant_currency(CurrencyType::Copper, copper_gain, now_ts);
                            let stage_exp = u64::from(
                                gserver_data::authentic_stage(sid, is_tm)
                                    .map_or(20, |s| s.exp_lv.max(1)),
                            )
                            .saturating_mul(u64::from(p.level.max(1)));
                            p.grant_authentic_exp(stage_exp);
                            delta = p.add_item_with_delta(reward_tid, item_qty, now_ts)?.1;
                            if all_passed && prev_pass == 0 {
                                grant_themed_copy_first_pass(p, ch, now_ts, &mut delta)?;
                            }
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
                let total_copper = copper_each * u64::from(actual);
                let is_assistant = sub == "sweepByAssistant";
                ctx.mutate_sync(
                    |p| {
                        p.consume_currency(CurrencyType::Execution, 5 * u64::from(actual), now_ts)?;
                        let mut pst = p13_load_state(p, &state_key);
                        pst.insert(
                            "left_num".into(),
                            PlayerJson::from(left.saturating_sub(actual)),
                        );
                        p.va_config
                            .insert(state_key.clone(), PlayerJson::Object(pst));
                        p.grant_currency(CurrencyType::Copper, total_copper, now_ts);
                        let stage_exp = u64::from(
                            gserver_data::authentic_stage(sid, is_tm)
                                .map_or(20, |s| s.exp_lv.max(1)),
                        )
                        .saturating_mul(u64::from(p.level.max(1)))
                        .saturating_mul(u64::from(actual));
                        p.grant_authentic_exp(stage_exp);
                        let (_, d) = p.add_item_with_delta(reward_tid, actual, now_ts)?;
                        Ok((d, ()))
                    },
                    |_, ()| {
                        let combined_drop = vmap!(
                            "copper" => total_copper,
                            "item" => Value::map([(reward_tid.to_string(), Value::Int(actual as i32))]),
                        );
                        if is_assistant {
                            vmap!(
                                "sweep_num" => actual as i32,
                                "drop" => combined_drop,
                                "use_item" => 0,
                                "buy_num" => 0,
                            )
                        } else {
                            Value::dense_array(vec![combined_drop])
                        }
                    },
                )
            }
            _ => None,
        };
    }

    if let Some(sub) = m.strip_prefix("godarmMonster.") {
        let state_key = if is_tm {
            "godarm_monster_state_tm"
        } else {
            "godarm_monster_state_main"
        };
        let today = gserver_player::utc7_day_index(now_ts);
        let load_daily = |p: &gserver_player::PlayerProfile| {
            let mut st = p13_load_state(p, state_key);
            let saved_day = st
                .get("day")
                .and_then(PlayerJson::as_u64)
                .unwrap_or(u64::MAX);
            if saved_day != today {
                st.insert("day".into(), PlayerJson::from(today));
                st.insert("attack_count".into(), PlayerJson::from(0u64));
                st.insert("buy_count".into(), PlayerJson::from(0u64));
            }
            st
        };
        return match sub {
            "getInfo" => ctx.read_profile(|p| {
                let st = load_daily(p);
                let jf = |k: &str| st.get(k).and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                vmap!(
                    "total_count" => jf("total_count"),
                    "max_layer" => jf("max_layer"),
                    "buy_count" => jf("buy_count"),
                    "attack_count" => jf("attack_count"),
                    "last_layer" => jf("last_layer"),
                )
            }),
            "buyAttackNum" => {
                let cnt = arg_i64(req, 0).unwrap_or(1).clamp(1, 100) as u64;
                ctx.mutate_sync_user(
                    |p| {
                        p.consume_currency(CurrencyType::Gold, 20 * cnt, now_ts)?;
                        let mut st = load_daily(p);
                        let buy = st.get("buy_count").and_then(PlayerJson::as_u64).unwrap_or(0);
                        st.insert("buy_count".into(), PlayerJson::from(buy + cnt));
                        p.va_config
                            .insert(state_key.to_owned(), PlayerJson::Object(st));
                        Ok(())
                    },
                    |_, ()| Value::String("ok".into()),
                )
            }
            "attack" => {
                let layer_id = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
                let Some((atk, _)) = p13_prepare_attacker(ctx, state_key) else {
                    return rpc_err("player_missing");
                };
                let PreparedAttacker { team1, u1, .. } = atk;
                let layer_cfg = super::godarm_monster_table::godarm_monster_layer(layer_id);
                let sid = layer_cfg
                    .map(|c| c.strongh_id)
                    .unwrap_or(500_000 + layer_id);
                let boss_name = layer_cfg
                    .map(|c| c.boss_name)
                    .unwrap_or("Thần Binh Thủ Vệ");
                let monster_lv = (layer_id * 3 + 25).min(200);
                let team2 = gserver_gameplay::battle_copy::build_stage_team2(
                    sid,
                    96_000_000 + u64::from(layer_id) * 10,
                    monster_lv,
                );
                let extra_monsters = gserver_gameplay::battle_copy::build_stage_extra_monsters(
                    sid, &team1, monster_lv,
                );
                let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                    0,
                    boss_name,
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
                    extra_monsters,
                );
                ctx.gameplay.copy.record_battle(sim.clone());
                rpc_ok(p13_enrich_attack_amf3(
                    &sim,
                    vec![("layer_id", Value::Int(layer_id as i32))],
                ))
            }
            "pass" | "sweep" | "sweepByAssistant" => {
                let layer_id = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
                let times = if sub == "pass" {
                    1u32
                } else {
                    arg_i64(req, 1).unwrap_or(1).clamp(1, 10_000) as u32
                };
                let layer_cfg = super::godarm_monster_table::godarm_monster_layer(layer_id);
                ctx.mutate_sync(
                    |p| {
                        let mut st = load_daily(p);
                        let prev_max = st.get("max_layer").and_then(PlayerJson::as_u64).unwrap_or(0)
                            as u32;
                        let is_first = sub == "pass" && layer_id > prev_max;
                        let atk_cnt = st
                            .get("attack_count")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0);
                        let tot_cnt = st
                            .get("total_count")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0);
                        st.insert(
                            "max_layer".into(),
                            PlayerJson::from(prev_max.max(layer_id)),
                        );
                        st.insert("last_layer".into(), PlayerJson::from(layer_id));
                        st.insert(
                            "attack_count".into(),
                            PlayerJson::from(atk_cnt + u64::from(times)),
                        );
                        st.insert(
                            "total_count".into(),
                            PlayerJson::from(tot_cnt + u64::from(times)),
                        );
                        p.va_config
                            .insert(state_key.to_owned(), PlayerJson::Object(st));
                        let mut delta = BagDelta::new();
                        if let Some(cfg) = layer_cfg {
                            if is_first {
                                for &(rtype, tid, qty) in cfg.first_rewards {
                                    if rtype == 33 {
                                        p.grant_currency(
                                            CurrencyType::GodarmCoin,
                                            u64::from(qty),
                                            now_ts,
                                        );
                                    } else if rtype == 4 && tid > 0 && qty > 0 {
                                        if let Ok((_, d)) = p.add_item_with_delta(tid, qty, now_ts) {
                                            delta.merge(d);
                                        }
                                    }
                                }
                            }
                            for &(rtype, tid, qty) in cfg.normal_rewards {
                                let total_qty = qty.saturating_mul(times);
                                if rtype == 33 {
                                    p.grant_currency(
                                        CurrencyType::GodarmCoin,
                                        u64::from(total_qty),
                                        now_ts,
                                    );
                                } else if rtype == 4 && tid > 0 && total_qty > 0 {
                                    if let Ok((_, d)) =
                                        p.add_item_with_delta(tid, total_qty, now_ts)
                                    {
                                        delta.merge(d);
                                    }
                                }
                            }
                        } else {
                            let coin = u64::from(times) * (50 + u64::from(layer_id) * 10)
                                + if is_first { 100 } else { 0 };
                            p.grant_currency(CurrencyType::GodarmCoin, coin, now_ts);
                            let (_, d) = p.add_item_with_delta(19_007, times, now_ts)?;
                            delta.merge(d);
                        }
                        Ok((delta, ()))
                    },
                    |_, ()| Value::String("ok".into()),
                )
            }
            _ => None,
        };
    }

    None
}
