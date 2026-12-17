use super::*;

pub(super) fn try_handle(env: &mut WorldRpcEnv<'_>) -> Option<WorldRpcOutput> {
    let req = env.req;
    let norm_world_method = env.norm_world_method;
    let req_is_tm = env.req_is_tm;
    let uid = env.uid;
    let now_ts = env.now_ts;
    let now_i64 = env.now_i64;
    let _ = (req, req_is_tm, uid, now_ts, now_i64);
    let handled = match norm_world_method {
        "heroLegend.open" => {
            let book_id = req.args.first().and_then(Value::as_i64).unwrap_or(0);
            if !(1..=5000).contains(&book_id) {
                return Some(err_reply(req, "invalid_hero_legend_id", now_i64));
            }
            let res = env.store.mutate_player(uid, now_ts, |p| {
                let mut set: BTreeSet<u64> = p
                    .raffle_state
                    .get("hero_legend_books")
                    .and_then(PlayerJson::as_array)
                    .map(|arr| arr.iter().filter_map(PlayerJson::as_u64).collect())
                    .unwrap_or_default();
                set.insert(book_id as u64);
                p.raffle_state.insert(
                    "hero_legend_books".to_owned(),
                    PlayerJson::Array(set.into_iter().map(PlayerJson::from).collect()),
                );
                p.recalculate_fight_force();
                Ok(())
            });
            match res {
                Ok(()) => ok_reply(req, env.session_token, Value::String("ok".into()), now_i64),
                Err(e) => err_reply(req, &e.to_string(), now_i64),
            }
        }

        "heroLegendCopy.getList" => {
            let day_key = gserver_player::logical_day_index(now_ts);
            let st = load_hero_legend_copy_state(env.store.get_player(uid), day_key);
            let mut copy_entries = Vec::new();
            for (chap_id, ch) in &st.chapters {
                copy_entries.push((
                    chap_id.to_string(),
                    Value::map([
                        ("star", Value::Int(ch.star as i32)),
                        ("prize", Value::Int(ch.prize as i32)),
                        ("is_pass", Value::Int(i32::from(ch.is_pass))),
                    ]),
                ));
            }
            let left = 5u32.saturating_sub(st.attack_num);
            let ret = Value::map([
                ("buy_num", Value::Int(0)),
                ("left_num", Value::Int(left as i32)),
                ("attack_num", Value::Int(st.attack_num as i32)),
                ("copyData", Value::map(copy_entries)),
            ]);
            ok_reply(req, env.session_token, ret, now_i64)
        }

        "heroLegendCopy.getCopy" => {
            let chap_id_i64 = req.args.first().and_then(Value::as_i64).unwrap_or(7001);
            if !(1..=9999).contains(&chap_id_i64) {
                return Some(err_reply(req, "invalid_chapter_id", now_i64));
            }
            let chap_id = chap_id_i64 as u32;
            let Some(base_sid) = chap_id.checked_mul(100) else {
                return Some(err_reply(req, "invalid_chapter_id", now_i64));
            };
            let day_key = gserver_player::logical_day_index(now_ts);
            let st = load_hero_legend_copy_state(env.store.get_player(uid), day_key);
            let mut stronghs = st
                .chapters
                .get(&chap_id)
                .map(|c| c.stronghs.clone())
                .unwrap_or_default();
            for offset in 1..=4u32 {
                stronghs.entry(base_sid.saturating_add(offset)).or_default();
            }
            let va_entries: Vec<(String, Value)> = stronghs
                .into_iter()
                .map(|(sid, s)| {
                    (
                        sid.to_string(),
                        Value::map([
                            ("va_is_pass", Value::Int(i32::from(s.is_pass))),
                            ("va_star_status", Value::Int(s.star_status as i32)),
                            ("va_strongh_box_reward", Value::Int(i32::from(s.box_reward))),
                        ]),
                    )
                })
                .collect();
            ok_reply(
                req,
                env.session_token,
                Value::map([("va_copy", Value::map(va_entries))]),
                now_i64,
            )
        }

        "heroLegendCopy.attack" => {
            let chap_id_i64 = req.args.first().and_then(Value::as_i64).unwrap_or(7001);
            if !(1..=9999).contains(&chap_id_i64) {
                return Some(err_reply(req, "invalid_chapter_id", now_i64));
            }
            let chap_id = chap_id_i64 as u32;
            let Some(base_sid) = chap_id.checked_mul(100) else {
                return Some(err_reply(req, "invalid_chapter_id", now_i64));
            };
            let strongh_id_i64 = req
                .args
                .get(1)
                .and_then(Value::as_i64)
                .unwrap_or(i64::from(base_sid + 1));
            let strongh_id = u32::try_from(strongh_id_i64).unwrap_or(0);
            if !(base_sid + 1..=base_sid + 10).contains(&strongh_id) {
                return Some(err_reply(req, "invalid_stronghold_id", now_i64));
            }
            let day_key = gserver_player::logical_day_index(now_ts);
            let st = load_hero_legend_copy_state(env.store.get_player(uid), day_key);
            if st.attack_num >= 5 {
                return Some(err_reply(req, "hero_legend_copy_no_attempts", now_i64));
            }
            let Some(prof) = env.store.get_player(uid).cloned() else {
                return Some(err_reply(req, "player_missing", now_i64));
            };
            let gp_player = profile_to_gameplay_state_with_store(&prof, Some(env.data_store));
            let cur_sig = (
                prof.revision,
                prof.currency(CurrencyType::Execution),
                prof.currency(CurrencyType::Energy),
                prof.currency(CurrencyType::Gold),
                prof.currency(CurrencyType::Copper),
            );
            env.gameplay.players.insert(uid, gp_player.clone());
            env.hydrated_revisions.insert((uid, false), cur_sig);
            let mlv = ((chap_id.saturating_sub(7001)) * 2 + (strongh_id % 100).max(1) + 40).max(1);
            let (battle_dto, sim_telemetry) = env
                .gameplay
                .copy
                .attack_custom_stage_with_telemetry(&gp_player, strongh_id, mlv);
            let (sim_mask, _) =
                gserver_gameplay::battle_copy::evaluate_stage_stars(strongh_id, &sim_telemetry);
            let _ = env.store.mutate_player(uid, now_ts, |p| {
                p.va_config.insert(
                    "hero_legend_last_sim".into(),
                    PlayerJson::Object(BTreeMap::from([
                        ("sid".into(), PlayerJson::from(strongh_id)),
                        ("win".into(), PlayerJson::from(sim_telemetry.is_win)),
                        ("mask".into(), PlayerJson::from(sim_mask)),
                    ])),
                );
                Ok(())
            });
            ok_reply(
                req,
                env.session_token,
                dto_to_amf3(&battle_dto, true),
                now_i64,
            )
        }

        "heroLegendCopy.pass" => {
            let chap_id_i64 = req.args.first().and_then(Value::as_i64).unwrap_or(7001);
            if !(1..=9999).contains(&chap_id_i64) {
                return Some(err_reply(req, "invalid_chapter_id", now_i64));
            }
            let chap_id = chap_id_i64 as u32;
            let Some(base_sid) = chap_id.checked_mul(100) else {
                return Some(err_reply(req, "invalid_chapter_id", now_i64));
            };
            let strongh_id_i64 = req
                .args
                .get(1)
                .and_then(Value::as_i64)
                .unwrap_or(i64::from(base_sid + 1));
            let strongh_id = u32::try_from(strongh_id_i64).unwrap_or(0);
            if !(base_sid + 1..=base_sid + 10).contains(&strongh_id) {
                return Some(err_reply(req, "invalid_stronghold_id", now_i64));
            }
            let (is_win, star_bits) = if let Some(explicit_bits) = req
                .args
                .get(2)
                .and_then(Value::as_i64)
                .filter(|&v| (1..=7).contains(&v))
            {
                (true, explicit_bits as u32)
            } else if let Some(report_bytes) = req.args.get(2).and_then(|v| match v {
                Value::ByteArray(b) | Value::ByteString(b) if !b.is_empty() => Some(b.as_slice()),
                Value::String(s) if !s.is_empty() => Some(s.as_bytes()),
                _ => None,
            }) {
                if let Some(tele) =
                    gserver_gameplay::battle_copy::parse_client_fight_report_telemetry(report_bytes)
                {
                    let (mask, _) =
                        gserver_gameplay::battle_copy::evaluate_stage_stars(strongh_id, &tele);
                    (tele.is_win, mask)
                } else {
                    let last = (*env.store)
                        .get_player(uid)
                        .and_then(|p| p.va_config.get("hero_legend_last_sim"));
                    if last.and_then(|v| v.get("sid")).and_then(PlayerJson::as_u64)
                        == Some(u64::from(strongh_id))
                    {
                        let w = last
                            .and_then(|v| v.get("win"))
                            .and_then(PlayerJson::as_bool)
                            .unwrap_or(true);
                        let m = last
                            .and_then(|v| v.get("mask"))
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(1) as u32;
                        (w, m)
                    } else {
                        (true, 1)
                    }
                }
            } else {
                let last = (*env.store)
                    .get_player(uid)
                    .and_then(|p| p.va_config.get("hero_legend_last_sim"));
                if last.and_then(|v| v.get("sid")).and_then(PlayerJson::as_u64)
                    == Some(u64::from(strongh_id))
                {
                    let w = last
                        .and_then(|v| v.get("win"))
                        .and_then(PlayerJson::as_bool)
                        .unwrap_or(true);
                    let m = last
                        .and_then(|v| v.get("mask"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(1) as u32;
                    (w, m)
                } else {
                    (true, 1)
                }
            };
            if !is_win {
                return Some(ok_reply(
                    req,
                    env.session_token,
                    Value::map([
                        ("battle_result", Value::Int(0)),
                        ("star_status", Value::Int(0)),
                        ("drop", Value::empty_array()),
                    ]),
                    now_i64,
                ));
            }
            let star_bits = star_bits.max(1) & 0b111;
            let day_key = gserver_player::logical_day_index(now_ts);
            let mut res_star = star_bits;
            let mut err_out: Option<&'static str> = None;
            let mut fp_delta = gserver_player::BagDelta::new();
            let mut_res = env.store.mutate_player(uid, now_ts, |p| {
                p.va_config.remove("hero_legend_last_sim");
                let mut st = load_hero_legend_copy_state(Some(p), day_key);
                if st.attack_num >= 5 {
                    err_out = Some("hero_legend_copy_no_attempts");
                    return Ok(());
                }
                st.attack_num = st.attack_num.saturating_add(1);
                let ch = st.chapters.entry(chap_id).or_default();
                let was_passed = ch.is_pass;
                let s = ch.stronghs.entry(strongh_id).or_default();
                s.is_pass = true;
                s.star_status |= star_bits;
                res_star = s.star_status;
                ch.star = ch
                    .stronghs
                    .values()
                    .map(|it| (it.star_status & 0b111).count_ones())
                    .sum();
                let mut newly_passed = false;
                if strongh_id % 100 >= 4
                    || ch.stronghs.values().filter(|it| it.is_pass).count() >= 4
                {
                    ch.is_pass = true;
                    newly_passed = !was_passed;
                    let next_chap = chap_id.saturating_add(1);
                    if next_chap <= 7050 {
                        st.chapters.entry(next_chap).or_default();
                    }
                }
                save_hero_legend_copy_state(p, &st);
                p.grant_currency(CurrencyType::HeroLegendCoin, 50, now_ts);
                p.grant_currency(CurrencyType::Copper, 15_000, now_ts);
                if newly_passed {
                    crate::rpc_ctx::grant_themed_copy_first_pass(
                        p,
                        chap_id,
                        now_ts,
                        &mut fp_delta,
                    )?;
                }
                Ok(())
            });
            if let Some(code) = err_out {
                return Some(err_reply(req, code, now_i64));
            }
            match mut_res {
                Ok(()) => {
                    let mut reply = ok_reply(
                        req,
                        env.session_token,
                        Value::map([
                            ("battle_result", Value::Int(1)),
                            ("star_status", Value::Int(res_star as i32)),
                            ("drop", Value::empty_array()),
                        ]),
                        now_i64,
                    );
                    if let Some(bag_env) =
                        crate::rpc_ctx::build_bag_delta_env(&fp_delta, env.is_tm_realm, now_i64)
                    {
                        reply.caller_envelopes.push(bag_env);
                    }
                    if let Some(p) = env.store.get_player(uid) {
                        reply.caller_envelopes.push(crate::build_user_update_env(
                            p,
                            env.is_tm_realm,
                            now_i64,
                        ));
                    }
                    env.gameplay.daily_task.ensure_day(uid, now_ts);
                    if let Some(tp) = env.gameplay.daily_task.record_progress_push(uid, 42, 1) {
                        reply.caller_envelopes.push(
                            S2cEnvelope::push("dailytask.updateTask", dto_to_amf3(&tp.ret, true))
                                .with_time(now_i64),
                        );
                        if let Some(exp) = env.gameplay.daily_task.export_player_state(uid) {
                            let exp_json = gserver_gameplay::state_sync::dto_to_player_json(&exp);
                            let _ = env.store.mutate_player(uid, now_ts, |p| {
                                p.raffle_state.insert("gp_daily_task".to_owned(), exp_json);
                                Ok(())
                            });
                        }
                    }
                    reply
                }
                Err(e) => err_reply(req, &e.to_string(), now_i64),
            }
        }
        _ => return None,
    };
    Some(handled)
}
