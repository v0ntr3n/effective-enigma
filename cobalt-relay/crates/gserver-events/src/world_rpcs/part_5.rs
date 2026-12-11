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
        "heroLegendCopy.sweep" => {
            let chap_id_i64 = req.args.first().and_then(Value::as_i64).unwrap_or(7001);
            if !(1..=9999).contains(&chap_id_i64) {
                return Some(err_reply(req, "invalid_chapter_id", now_i64));
            }
            let chap_id = chap_id_i64 as u32;
            let Some(base_sid) = chap_id.checked_mul(100) else {
                return Some(err_reply(req, "invalid_chapter_id", now_i64));
            };
            let strongh_id = req
                .args
                .get(1)
                .and_then(Value::as_i64)
                .and_then(|v| u32::try_from(v).ok())
                .unwrap_or(base_sid + 1);
            let times = req
                .args
                .get(2)
                .and_then(Value::as_i64)
                .unwrap_or(1)
                .clamp(1, 5) as u32;
            let day_key = now_ts.saturating_add(7 * 3_600) / 86_400;
            let mut err_out: Option<&'static str> = None;
            let mut_res = env.store.mutate_player(uid, now_ts, |p| {
                let mut st = load_hero_legend_copy_state(Some(p), day_key);
                let cleared = st
                    .chapters
                    .get(&chap_id)
                    .and_then(|ch| ch.stronghs.get(&strongh_id))
                    .is_some_and(|s| s.is_pass);
                if !cleared {
                    err_out = Some("stage_not_cleared");
                    return Ok(());
                }
                if st.attack_num.saturating_add(times) > 5 {
                    err_out = Some("hero_legend_copy_no_attempts");
                    return Ok(());
                }
                st.attack_num = st.attack_num.saturating_add(times);
                save_hero_legend_copy_state(p, &st);
                p.grant_currency(CurrencyType::HeroLegendCoin, u64::from(times) * 50, now_ts);
                p.grant_currency(CurrencyType::Copper, u64::from(times) * 15_000, now_ts);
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
                            ("drop", Value::empty_array()),
                            ("copper", Value::Int((times * 15_000) as i32)),
                        ]),
                        now_i64,
                    );
                    if let Some(p) = env.store.get_player(uid) {
                        reply.caller_envelopes.push(crate::build_user_update_env(
                            p,
                            env.is_tm_realm,
                            now_i64,
                        ));
                    }
                    env.gameplay.daily_task.ensure_day(uid, now_ts);
                    if let Some(tp) = env.gameplay.daily_task.record_progress_push(uid, 42, times) {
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

        "heroLegendCopy.fetchPrize" => {
            let chap_id_i64 = req.args.first().and_then(Value::as_i64).unwrap_or(7001);
            if !(1..=9999).contains(&chap_id_i64) {
                return Some(err_reply(req, "invalid_chapter_id", now_i64));
            }
            let chap_id = chap_id_i64 as u32;
            let box_idx_i64 = req.args.get(1).and_then(Value::as_i64).unwrap_or(-1);
            if !(0..=2).contains(&box_idx_i64) {
                return Some(err_reply(req, "invalid_prize_index", now_i64));
            }
            let box_idx = box_idx_i64 as u32;
            let need_stars = (box_idx + 1) * 3;
            let day_key = now_ts.saturating_add(7 * 3_600) / 86_400;
            let mut err_out: Option<&'static str> = None;
            let mut_res = env.store.mutate_player(uid, now_ts, |p| {
                let mut st = load_hero_legend_copy_state(Some(p), day_key);
                let ch = st.chapters.entry(chap_id).or_default();
                if ch.star < need_stars {
                    err_out = Some("not_enough_stars");
                    return Ok(());
                }
                let bit = 1u32 << box_idx;
                if ch.prize & bit != 0 {
                    err_out = Some("already_claimed");
                    return Ok(());
                }
                ch.prize |= bit;
                save_hero_legend_copy_state(p, &st);
                p.grant_currency(CurrencyType::Gold, 50, now_ts);
                p.grant_currency(CurrencyType::HeroLegendCoin, 100, now_ts);
                Ok(())
            });
            if let Some(code) = err_out {
                return Some(err_reply(req, code, now_i64));
            }
            match mut_res {
                Ok(()) => {
                    let mut reply =
                        ok_reply(req, env.session_token, Value::String("ok".into()), now_i64);
                    if let Some(p) = env.store.get_player(uid) {
                        reply.caller_envelopes.push(crate::build_user_update_env(
                            p,
                            env.is_tm_realm,
                            now_i64,
                        ));
                    }
                    reply
                }
                Err(e) => err_reply(req, &e.to_string(), now_i64),
            }
        }

        "heroLegendCopy.fetchBoxReward" => {
            let strongh_id_i64 = req.args.first().and_then(Value::as_i64).unwrap_or(0);
            let strongh_id = u32::try_from(strongh_id_i64).unwrap_or(0);
            let chap_id = strongh_id / 100;
            if !(1..=9999).contains(&chap_id) || !(1..=10).contains(&(strongh_id % 100)) {
                return Some(err_reply(req, "invalid_stronghold_id", now_i64));
            }
            let day_key = now_ts.saturating_add(7 * 3_600) / 86_400;
            let mut err_out: Option<&'static str> = None;
            let mut_res = env.store.mutate_player(uid, now_ts, |p| {
                let mut st = load_hero_legend_copy_state(Some(p), day_key);
                let ch = st.chapters.entry(chap_id).or_default();
                let s = ch.stronghs.entry(strongh_id).or_default();
                if !s.is_pass {
                    err_out = Some("stage_not_cleared");
                    return Ok(());
                }
                if s.box_reward {
                    err_out = Some("already_claimed");
                    return Ok(());
                }
                s.box_reward = true;
                save_hero_legend_copy_state(p, &st);
                p.grant_currency(CurrencyType::Gold, 30, now_ts);
                p.grant_currency(CurrencyType::HeroLegendCoin, 50, now_ts);
                Ok(())
            });
            if let Some(code) = err_out {
                return Some(err_reply(req, code, now_i64));
            }
            match mut_res {
                Ok(()) => {
                    let mut reply =
                        ok_reply(req, env.session_token, Value::String("ok".into()), now_i64);
                    if let Some(p) = env.store.get_player(uid) {
                        reply.caller_envelopes.push(crate::build_user_update_env(
                            p,
                            env.is_tm_realm,
                            now_i64,
                        ));
                    }
                    reply
                }
                Err(e) => err_reply(req, &e.to_string(), now_i64),
            }
        }

        "top.getSelf" => {
            let tab = req
                .args
                .first()
                .and_then(Value::as_str)
                .unwrap_or("fight_force_max");
            let self_profile = env.store.get_player(uid);
            let ret_val = env
                .bxh_snapshot
                .build_top_self_reply_with(tab, self_profile, || env.store.all_players());
            ok_reply(req, env.session_token, ret_val, now_i64)
        }
        _ => return None,
    };
    Some(handled)
}
