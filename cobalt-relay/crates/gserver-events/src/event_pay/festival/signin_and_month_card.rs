use super::*;

pub(super) fn try_handle(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
    prev_tm_scope: bool,
) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    let _ = (uid, is_tm, now_ts, now_i64, prev_tm_scope);
    match m {
        "sign.gainRechargeSignReward" => {
            let raw_tier =
                match parse_optional_positive_u64(arg_val(req, 0), "invalid_recharge_sign_tier") {
                    Ok(opt) => opt.unwrap_or(8),
                    Err(code) => return rpc_err(code),
                };
            let req_nb = match raw_tier {
                1 | 8 => 8,
                2 | 40 => 40,
                3 | 100 => 100,
                other => other,
            };
            ctx.mutate_sync(
                |p| {
                    let day_bucket = gserver_player::utc7_day_index(now_ts);
                    let mut sign = get_sub_obj(p, "sign");
                    let has_recorded_bucket = sign.contains_key("recharge_day_bucket");
                    let same_day = obj_u64(&sign, "recharge_day_bucket", u64::MAX) == day_bucket;
                    let today_nb = if same_day {
                        obj_u64(&sign, "today_recharge_nb", 0)
                    } else {
                        0
                    };
                    let effective_nb = if has_recorded_bucket {
                        today_nb
                    } else if gserver_player::utc7_day_index(p.create_time) == day_bucket {
                        today_nb.max(p.gold_recharge_accum_all)
                    } else {
                        0
                    };
                    if effective_nb < req_nb {
                        return Err(PlayerError::InvalidParameter("recharge_not_enough".into()));
                    }
                    let mut va_rs = if same_day {
                        obj_nested(&sign, "va_recharge_sign")
                    } else {
                        BTreeMap::new()
                    };
                    let k = req_nb.to_string();
                    if obj_bool(&va_rs, &k, false) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    va_rs.insert(k, PlayerJson::Bool(true));
                    for t in [8u64, 40, 100] {
                        if effective_nb >= t {
                            va_rs
                                .entry(t.to_string())
                                .or_insert(PlayerJson::Bool(false));
                        }
                    }
                    sign.insert("recharge_day_bucket".into(), PlayerJson::from(day_bucket));
                    sign.insert("today_recharge_nb".into(), PlayerJson::from(today_nb));
                    sign.insert("va_recharge_sign".into(), PlayerJson::Object(va_rs));
                    sign.insert(
                        "recharge_sign_num".into(),
                        PlayerJson::from(obj_u64(&sign, "recharge_sign_num", 0) + 1),
                    );
                    sign.insert("last_recharge_sign_time".into(), PlayerJson::from(now_ts));
                    set_sub_obj(p, "sign", sign);
                    let rw: &[Triplet] = match req_nb {
                        8 => &[(2, 0, 100), (4, 22_102, 2)],
                        40 => &[(2, 0, 200), (4, 16_012, 2)],
                        _ => &[(2, 0, 500), (4, 28_002, 1)],
                    };
                    Ok((grant_triplets(p, rw, now_ts)?.0, ()))
                },
                |_, ()| vmap!("ret" => "ok", "tier" => req_nb),
            )
        }

        "superSign.sign" | "superCheckin.sign" => {
            let default_day = ((gserver_player::utc7_day_index(now_ts) % 30) + 1) as u32;
            let day = match parse_optional_positive_u32(arg_val(req, 0), "invalid_day") {
                Ok(opt) => opt.unwrap_or(default_day),
                Err(code) => return rpc_err(code),
            };
            if !(1..=31).contains(&day) {
                return rpc_err("invalid_day");
            }
            ctx.mutate_sync_ok(|p| {
                let cycle = gserver_player::utc7_month_index(now_ts);
                let mut ss = get_sub_obj(p, "super_sign");
                if obj_u64(&ss, "cycle", cycle) != cycle {
                    ss.insert("signed".into(), PlayerJson::empty_object());
                    ss.insert("acc_claimed".into(), PlayerJson::empty_object());
                    ss.insert("sign_count".into(), PlayerJson::from(0u32));
                }
                ss.insert("cycle".into(), PlayerJson::from(cycle));
                let mut signed = obj_nested(&ss, "signed");
                let k = day.to_string();
                if obj_u64(&signed, &k, 0) > 0 || obj_bool(&signed, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_signed".into()));
                }
                let flag = if day < default_day { 2u32 } else { 1u32 };
                signed.insert(k, PlayerJson::from(flag));
                let cnt = signed.len() as u64;
                ss.insert("signed".into(), PlayerJson::Object(signed));
                ss.insert("sign_count".into(), PlayerJson::from(cnt));
                set_sub_obj(p, "super_sign", ss);
                Ok(grant_triplets(p, &[(2, 0, 100), (4, 22_102, 1)], now_ts)?.0)
            })
        }

        "superSign.receiveAccReward" | "superCheckin.fetchReward" => {
            let explicit_id = req
                .args
                .first()
                .and_then(Value::as_i64)
                .filter(|&v| v > 0)
                .map(|v| v as u32);
            ctx.mutate_sync_ok(|p| {
                let cycle = gserver_player::utc7_month_index(now_ts);
                let mut ss = get_sub_obj(p, "super_sign");
                if obj_u64(&ss, "cycle", cycle) != cycle {
                    ss.insert("signed".into(), PlayerJson::empty_object());
                    ss.insert("acc_claimed".into(), PlayerJson::empty_object());
                    ss.insert("sign_count".into(), PlayerJson::from(0u32));
                }
                ss.insert("cycle".into(), PlayerJson::from(cycle));
                let mut acc = obj_nested(&ss, "acc_claimed");
                let box_id = match explicit_id {
                    Some(id) => id,
                    None => (1..=10u32)
                        .find(|id| {
                            !obj_bool(&acc, &id.to_string(), false)
                                && obj_u64(&acc, &id.to_string(), 0) == 0
                        })
                        .ok_or_else(|| PlayerError::InvalidParameter("already_claimed".into()))?,
                };
                let k = box_id.to_string();
                if obj_bool(&acc, &k, false) || obj_u64(&acc, &k, 0) > 0 {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                acc.insert(k, PlayerJson::Bool(true));
                ss.insert("acc_claimed".into(), PlayerJson::Object(acc));
                set_sub_obj(p, "super_sign", ss);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "monthCard.receiveReward" => {
            let req_card_id = match parse_optional_positive_u64(arg_val(req, 0), "invalid_card_id")
            {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| {
                    let day_bucket = gserver_player::utc7_day_index(now_ts);
                    let mut mc = get_sub_obj(p, "month_cards");
                    let slot_k = ["1", "2"]
                        .into_iter()
                        .find(|&slot| {
                            mc.get(slot)
                                .and_then(PlayerJson::as_object)
                                .is_some_and(|card| {
                                    obj_u64(card, "card_id", 0) == req_card_id
                                        || obj_u64(card, "slot", 0) == req_card_id
                                })
                        })
                        .ok_or_else(|| {
                            PlayerError::InvalidParameter("month_card_not_bought".into())
                        })?
                        .to_string();
                    let mut card = obj_nested(&mc, &slot_k);
                    if obj_u64(&card, "end_time", 0) <= now_ts {
                        return Err(PlayerError::InvalidParameter("month_card_expired".into()));
                    }
                    let prev_rec = obj_u64(&card, "receive_time", 0);
                    if prev_rec > 0 && gserver_player::utc7_day_index(prev_rec) == day_bucket {
                        return Err(PlayerError::InvalidParameter(
                            "already_claimed_today".into(),
                        ));
                    }
                    let daily_rw =
                        obj_u64(&card, "daily_reward", if slot_k == "2" { 200 } else { 150 });
                    p.grant_currency(CurrencyType::Gold, daily_rw, now_ts);
                    card.insert("receive_time".into(), PlayerJson::from(now_ts));
                    mc.insert(slot_k, PlayerJson::Object(card));
                    set_sub_obj(p, "month_cards", mc);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "loginReward.make" | "loginReward_1.make" | "mergeLoginReward.make" => {
            let day = match parse_optional_positive_u32(arg_val(req, 0), "invalid_day") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=7).contains(&day) {
                return rpc_err("invalid_day");
            }
            let select_idx = arg_val(req, 1)
                .and_then(Value::as_i64)
                .filter(|&v| v >= 0)
                .map(|v| v as usize);
            ctx.mutate_sync_ok(|p| {
                let mut lr = get_sub_obj(p, "login_reward");
                let mut maked = lr
                    .get("maked")
                    .and_then(PlayerJson::as_array)
                    .map(<[PlayerJson]>::to_vec)
                    .unwrap_or_default();
                if maked.iter().any(|v| v.as_u64() == Some(u64::from(day))) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                maked.push(PlayerJson::from(day));
                lr.insert("login_num".into(), PlayerJson::from(7u32));
                lr.insert("maked".into(), PlayerJson::Array(maked));
                set_sub_obj(p, "login_reward", lr);
                let fallback: &[Triplet] = match day {
                    1 => &[(2, 0, 100), (4, 22_102, 2)],
                    2 => &[(2, 0, 150), (4, 22_202, 2)],
                    3 => &[(2, 0, 200), (4, 16_012, 2)],
                    4 => &[(2, 0, 250), (4, 17_004, 5)],
                    5 => &[(2, 0, 300), (4, 10_204, 20)],
                    6 => &[(2, 0, 400), (4, 15_005, 200)],
                    _ => &[(2, 0, 500), (4, 28_002, 2)],
                };
                let csv_rw = gserver_gameplay::festival_rewards::lookup_login_reward_rewards(
                    day, select_idx,
                );
                let rw = csv_rw.as_deref().unwrap_or(fallback);
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        "activity8Years.buyFreeGift" => {
            crate::event_pay::helpers::handle_eight_years_buy_free_gift(ctx, req)
        }

        "activity8Years.sign"
        | "activity8Years.supSign"
        | "activity8Years.continueRecvSignReawrd"
        | "activity8Years.recvEdictReward"
        | "activity8Years.oneKeyRecvEdictReward"
        | "activity8Years.recvLuckyDailyReward"
        | "activity8Years.exchangeYearShop"
        | "activity8Years.commitDinnerScore"
        | "activity8Years.recvDinnerReward"
        | "activity8Years.recvLuckyReward"
        | "activity8Years.recvWheelReward"
        | "activity8Years.recvTaskReward" => {
            let arg_id = if matches!(
                m,
                "activity8Years.oneKeyRecvEdictReward" | "activity8Years.recvLuckyDailyReward"
            ) {
                1
            } else {
                match parse_optional_positive_u32(arg_val(req, 0), "invalid_arg_id") {
                    Ok(opt) => opt.unwrap_or(1),
                    Err(code) => return rpc_err(code),
                }
            };
            let arg1 = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut ey = get_sub_obj(p, "eight_years");
                let gi = obj_nested(&ey, "gift_info");
                let has_high_sign =
                    obj_u64(&gi, "1", 0) > 0 || obj_bool(&ey, "high_sign_unlocked", false);
                let has_rare_edict =
                    obj_u64(&gi, "2", 0) > 0 || obj_bool(&ey, "high_edict_unlocked", false);
                let has_super_edict =
                    obj_u64(&gi, "3", 0) > 0 || obj_bool(&ey, "super_edict_unlocked", false);
                let k = arg_id.to_string();
                let mut rewards: Vec<Triplet> = Vec::new();
                match m {
                    "activity8Years.sign" | "activity8Years.supSign" => {
                        let mut si = obj_nested(&ey, "sign_info");
                        let mut cell = obj_nested(&si, &k);
                        if obj_bool(&cell, "sign", false)
                            && (!has_high_sign || obj_bool(&cell, "rare", false))
                        {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        if !obj_bool(&cell, "sign", false) {
                            rewards.extend_from_slice(eight_years_sign_reward(arg_id, false));
                        }
                        cell.insert("sign".into(), PlayerJson::Bool(true));
                        if has_high_sign {
                            if !obj_bool(&cell, "rare", false) {
                                rewards.extend_from_slice(eight_years_sign_reward(arg_id, true));
                            }
                            cell.insert("rare".into(), PlayerJson::Bool(true));
                        } else {
                            cell.entry("rare".into()).or_insert(PlayerJson::Bool(false));
                        }
                        si.insert(k, PlayerJson::Object(cell));
                        ey.insert("sign_info".into(), PlayerJson::Object(si));
                    }
                    "activity8Years.continueRecvSignReawrd" => {
                        let mut si = obj_nested(&ey, "sign_info");
                        let mut cell = obj_nested(&si, &k);
                        if obj_bool(&cell, "rare", false) {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        cell.entry("sign".into()).or_insert(PlayerJson::Bool(true));
                        cell.insert("rare".into(), PlayerJson::Bool(true));
                        si.insert(k, PlayerJson::Object(cell));
                        ey.insert("sign_info".into(), PlayerJson::Object(si));
                        rewards.extend_from_slice(eight_years_sign_reward(arg_id, true));
                    }
                    "activity8Years.recvEdictReward" => {
                        let mut ei = obj_nested(&ey, "edict_info");
                        let mut cell = obj_nested(&ei, &k);
                        let tier = match arg1 {
                            2 => "rare",
                            3 => "super",
                            _ => "normal",
                        };
                        if obj_bool(&cell, tier, false) {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        cell.entry("normal".into())
                            .or_insert(PlayerJson::Bool(false));
                        cell.entry("rare".into()).or_insert(PlayerJson::Bool(false));
                        cell.entry("super".into())
                            .or_insert(PlayerJson::Bool(false));
                        cell.insert(tier.into(), PlayerJson::Bool(true));
                        ei.insert(k, PlayerJson::Object(cell));
                        ey.insert("edict_info".into(), PlayerJson::Object(ei));
                        rewards.extend_from_slice(eight_years_war_reward(arg_id, arg1));
                    }
                    "activity8Years.oneKeyRecvEdictReward" => {
                        let edict_score = obj_u64(&ey, "edict_score", 200);
                        let mut ei = obj_nested(&ey, "edict_info");
                        let mut any = false;
                        for pid in 1..=15u32 {
                            if u64::from(pid) * 100 > edict_score {
                                break;
                            }
                            let pk = pid.to_string();
                            let mut cell = obj_nested(&ei, &pk);
                            cell.entry("normal".into())
                                .or_insert(PlayerJson::Bool(false));
                            cell.entry("rare".into()).or_insert(PlayerJson::Bool(false));
                            cell.entry("super".into())
                                .or_insert(PlayerJson::Bool(false));
                            if !obj_bool(&cell, "normal", false) {
                                cell.insert("normal".into(), PlayerJson::Bool(true));
                                rewards.extend_from_slice(eight_years_war_reward(pid, 1));
                                any = true;
                            }
                            if has_rare_edict && !obj_bool(&cell, "rare", false) {
                                cell.insert("rare".into(), PlayerJson::Bool(true));
                                rewards.extend_from_slice(eight_years_war_reward(pid, 2));
                                any = true;
                            }
                            if has_super_edict && !obj_bool(&cell, "super", false) {
                                cell.insert("super".into(), PlayerJson::Bool(true));
                                rewards.extend_from_slice(eight_years_war_reward(pid, 3));
                                any = true;
                            }
                            ei.insert(pk, PlayerJson::Object(cell));
                        }
                        if !any {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        ey.insert("edict_info".into(), PlayerJson::Object(ei));
                    }
                    "activity8Years.recvLuckyDailyReward" => {
                        let day_bucket = gserver_player::utc7_day_index(now_ts);
                        if obj_u64(&ey, "lucky_daily_day", u64::MAX) == day_bucket
                            && obj_bool(&ey, "lucky_daily_reward", false)
                        {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        ey.insert("lucky_daily_day".into(), PlayerJson::from(day_bucket));
                        ey.insert("lucky_daily_reward".into(), PlayerJson::Bool(true));
                        rewards.push((96, 0, 25));
                    }
                    "activity8Years.exchangeYearShop" => {
                        let qty = u64::from(arg1);
                        let (unit_cost, (pt, tid, unit_qty)) = eight_years_exchange_row(arg_id);
                        let cur_score = obj_u64(&ey, "year_score", 100);
                        ey.insert(
                            "year_score".into(),
                            PlayerJson::from(cur_score.saturating_sub(unit_cost.saturating_mul(qty))),
                        );
                        let mut ye = obj_nested(&ey, "year_exchange_info");
                        ye.insert(
                            k.clone(),
                            PlayerJson::from(obj_u64(&ye, &k, 0).saturating_add(qty)),
                        );
                        ey.insert("year_exchange_info".into(), PlayerJson::Object(ye));
                        rewards.push((pt, tid, unit_qty.saturating_mul(qty)));
                    }
                    "activity8Years.commitDinnerScore" => {
                        ey.insert(
                            "dinner_score".into(),
                            PlayerJson::from(
                                obj_u64(&ey, "dinner_score", 50)
                                    .saturating_add(10 * u64::from(arg_id)),
                            ),
                        );
                        rewards.extend_from_slice(&[(4, 19_007, u64::from(arg_id)), (4, 10_010, 10 * u64::from(arg_id))]);
                    }
                    "activity8Years.recvDinnerReward" => {
                        let mut di = obj_nested(&ey, "dinner_info");
                        if obj_bool(&di, &k, false) {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        di.insert(k, PlayerJson::Bool(true));
                        ey.insert("dinner_info".into(), PlayerJson::Object(di));
                        rewards.extend_from_slice(eight_years_banquet_reward(arg_id));
                    }
                    "activity8Years.recvLuckyReward" => {
                        let mut lr = obj_nested(&ey, "lucky_reward");
                        if obj_bool(&lr, &k, false) {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        lr.insert(k, PlayerJson::Bool(true));
                        ey.insert("lucky_reward".into(), PlayerJson::Object(lr));
                        rewards.extend_from_slice(eight_years_lucky_gift_reward(arg_id));
                    }
                    "activity8Years.recvWheelReward" => {
                        let mut wr = obj_nested(&ey, "wheel_reward");
                        if obj_bool(&wr, &k, false) {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        wr.insert(k, PlayerJson::Bool(true));
                        ey.insert("wheel_reward".into(), PlayerJson::Object(wr));
                        let idx = (arg_id as usize).saturating_sub(1).min(EIGHT_YEARS_TURNTABLE_MILESTONES.len() - 1);
                        rewards.push(EIGHT_YEARS_TURNTABLE_MILESTONES[idx]);
                    }
                    "activity8Years.recvTaskReward" => {
                        let day_bucket = gserver_player::utc7_day_index(now_ts);
                        let mut tc = if obj_u64(&ey, "task_day_bucket", u64::MAX) == day_bucket {
                            obj_nested(&ey, "task_claimed")
                        } else {
                            BTreeMap::new()
                        };
                        if obj_bool(&tc, &k, false) {
                            return Err(PlayerError::InvalidParameter("have received".into()));
                        }
                        tc.insert(k, PlayerJson::Bool(true));
                        ey.insert("task_day_bucket".into(), PlayerJson::from(day_bucket));
                        ey.insert("task_claimed".into(), PlayerJson::Object(tc));
                        rewards.extend_from_slice(eight_years_task_reward(arg_id));
                    }
                    _ => {
                        rewards.extend_from_slice(&[(2, 0, 100), (4, 22_102, 2)]);
                    }
                }
                set_sub_obj(p, "eight_years", ey);
                Ok(grant_triplets(p, &rewards, now_ts)?.0)
            })
        }
        _ => None,
    }
}
