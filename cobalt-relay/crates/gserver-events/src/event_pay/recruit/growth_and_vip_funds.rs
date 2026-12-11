use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let _ = (uid, is_tm, now_ts);
    match m {
        "multipleFunds.getInfo" => {
            let fund_type = match parse_optional_positive_u32(arg_val(req, 0), "invalid_fund_type")
            {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=4).contains(&fund_type) {
                return rpc_err("invalid_fund_type");
            }
            ctx.read_profile(|p| {
                let mf = sub_obj_ref(p, "multiple_funds");
                Value::map((1..=6u32).map(|stage| {
                    (
                        stage.to_string(),
                        vmap!(
                            "is_recharge" => obj_u64(mf, &format!("{fund_type}_{stage}_recharged"), 0) as i32,
                            "va_free_info" => nested_amf_ref(mf, &format!("{fund_type}_{stage}_free")),
                            "va_recharge_info" => nested_amf_ref(mf, &format!("{fund_type}_{stage}_rech")),
                        ),
                    )
                }))
            })
        }

        // ====================================================================
        // Card Passes (`[tm]activityWeekly.*`, `[tm]activityMonthly.*`, `[tm]activityBeauty.*`)
        // ====================================================================
        "activityWeekly.recTaskReward"
        | "activityMonthly.recTaskReward"
        | "activityBeauty.recTaskReward" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_task_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let (sk, coin_pt, per_task, max_id, pill_tid) = match m {
                "activityWeekly.recTaskReward" => ("act_weekly", 73u32, 50u64, 3u32, 22_102u32),
                "activityMonthly.recTaskReward" => ("act_monthly", 74u32, 150u64, 10u32, 22_202u32),
                _ => ("act_beauty", 90u32, 150u64, 10u32, 16_012u32),
            };
            if !(1..=max_id).contains(&id) {
                return rpc_err("invalid_task_id");
            }
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, sk);
                let mut vt = obj_nested(&st, "vaTask");
                let k = id.to_string();
                if obj_bool(&vt, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                vt.insert(k, PlayerJson::Bool(true));
                st.insert("vaTask".into(), PlayerJson::Object(vt));
                set_sub_obj(p, sk, st);
                Ok(grant_triplets(p, &[(coin_pt, 0, per_task), (4, pill_tid, 2)], now_ts)?.0)
            })
        }

        "activityWeekly.recScoreReward"
        | "activityMonthly.recScoreReward"
        | "activityBeauty.recScoreReward" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_score_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let (sk, max_id) = match m {
                "activityWeekly.recScoreReward" => ("act_weekly", 5u32),
                "activityMonthly.recScoreReward" => ("act_monthly", 15u32),
                _ => ("act_beauty", 15u32),
            };
            if !(1..=max_id).contains(&id) {
                return rpc_err("invalid_score_id");
            }
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, sk);
                if obj_u64(&st, "recharge", 0) == 0 {
                    return Err(PlayerError::InvalidParameter("pass_not_recharged".into()));
                }
                if obj_u64(&st, "score", 0) < u64::from(id) * 100 {
                    return Err(PlayerError::InvalidParameter("score_not_enough".into()));
                }
                let mut vs = obj_nested(&st, "vaScore");
                let k = id.to_string();
                if obj_bool(&vs, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                vs.insert(k, PlayerJson::Bool(true));
                st.insert("vaScore".into(), PlayerJson::Object(vs));
                set_sub_obj(p, sk, st);
                let rw: &[Triplet] = match id {
                    1 => &[(2, 0, 150)],
                    2 => &[(4, 16_012, 2)],
                    _ => &[(4, 28_002, 2)],
                };
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        "activityWeekly.oneKeyRec" | "activityMonthly.oneKeyRec" | "activityBeauty.oneKeyRec" => {
            let (sk, coin_pt, per_task, max_score_id) = match m {
                "activityWeekly.oneKeyRec" => ("act_weekly", 73u32, 50u64, 5u32),
                "activityMonthly.oneKeyRec" => ("act_monthly", 74u32, 150u64, 15u32),
                _ => ("act_beauty", 90u32, 150u64, 15u32),
            };
            ctx.mutate_sync_ok(|p| {
                let mut delta = BagDelta::new();
                let mut st = get_sub_obj(p, sk);
                let mut vt = obj_nested(&st, "vaTask");
                let mut rw = Vec::new();
                for id in 1..=3u32 {
                    let k = id.to_string();
                    if !obj_bool(&vt, &k, false) {
                        vt.insert(k, PlayerJson::Bool(true));
                        rw.push((coin_pt, 0, per_task));
                        rw.push((4, 22_102, 2));
                    }
                }
                st.insert("vaTask".into(), PlayerJson::Object(vt));
                set_sub_obj(p, sk, st);
                if !rw.is_empty() {
                    delta.merge(grant_triplets(p, &rw, now_ts)?.0);
                }
                let mut st2 = get_sub_obj(p, sk);
                if obj_u64(&st2, "recharge", 0) == 1 {
                    let sc = obj_u64(&st2, "score", 0);
                    let mut vs = obj_nested(&st2, "vaScore");
                    let mut srw = Vec::new();
                    for id in 1..=max_score_id {
                        let k = id.to_string();
                        if sc >= u64::from(id) * 100 && !obj_bool(&vs, &k, false) {
                            vs.insert(k, PlayerJson::Bool(true));
                            srw.push((2, 0, 100));
                        }
                    }
                    st2.insert("vaScore".into(), PlayerJson::Object(vs));
                    set_sub_obj(p, sk, st2);
                    if !srw.is_empty() {
                        delta.merge(grant_triplets(p, &srw, now_ts)?.0);
                    }
                }
                Ok(delta)
            })
        }

        // ====================================================================
        // VIP Benefits, Growth & Funds
        // ====================================================================
        "vipBenefit.makeDailyBenefit" | "vipBenefit.makeWeeklyBenefit" => {
            let vip_req = match parse_optional_nonneg_u32(arg_val(req, 0), "invalid_vip_level") {
                Ok(opt) => opt.unwrap_or(0),
                Err(code) => return rpc_err(code),
            };
            if vip_req > 16 {
                return rpc_err("invalid_vip_level");
            }
            let is_daily = m == "vipBenefit.makeDailyBenefit";
            ctx.mutate_sync_ok(|p| {
                if p.vip < vip_req {
                    return Err(PlayerError::InvalidParameter("vip_too_low".into()));
                }
                let day_bucket = gserver_player::utc7_day_index(now_ts);
                let week_bucket = gserver_player::utc7_week_index(now_ts);
                let mut vb = get_sub_obj(p, "vip_benefit");
                let arr_key = if is_daily { "daily" } else { "weekly" };
                let same_period = if is_daily {
                    obj_u64(&vb, "day_bucket", u64::MAX) == day_bucket
                } else {
                    obj_u64(&vb, "week_bucket", u64::MAX) == week_bucket
                };
                let mut arr = if same_period {
                    vb.get(arr_key)
                        .and_then(PlayerJson::as_array)
                        .map(<[PlayerJson]>::to_vec)
                        .unwrap_or_default()
                } else {
                    Vec::new()
                };
                if arr.iter().any(|v| v.as_u64() == Some(u64::from(vip_req))) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                let rw = if is_daily {
                    gserver_gameplay::festival_rewards::lookup_vip_daily_benefit(vip_req)
                } else {
                    let (sale_gold, pkg_rw) =
                        gserver_gameplay::festival_rewards::lookup_vip_weekly_package(vip_req);
                    if sale_gold > 0 {
                        p.consume_currency(CurrencyType::Gold, sale_gold, now_ts)?;
                    }
                    pkg_rw
                };
                let (delta, _) = grant_triplets(p, rw, now_ts)?;
                arr.push(PlayerJson::from(vip_req));
                if is_daily {
                    vb.insert("day_bucket".into(), PlayerJson::from(day_bucket));
                } else {
                    vb.insert("week_bucket".into(), PlayerJson::from(week_bucket));
                }
                vb.insert(arr_key.into(), PlayerJson::Array(arr));
                set_sub_obj(p, "vip_benefit", vb);
                Ok(delta)
            })
        }

        "vipBenefit.makeAllDailyBenefit" => ctx.mutate_sync(
            |p| {
                let day_bucket = gserver_player::utc7_day_index(now_ts);
                let mut vb = get_sub_obj(p, "vip_benefit");
                let mut arr = if obj_u64(&vb, "day_bucket", u64::MAX) == day_bucket {
                    vb.get("daily")
                        .and_then(PlayerJson::as_array)
                        .map(<[PlayerJson]>::to_vec)
                        .unwrap_or_default()
                } else {
                    Vec::new()
                };
                let max_vip = p.vip.min(16);
                let mut newly_claimed: Vec<u32> = Vec::new();
                let mut delta = BagDelta::new();
                for vip_lv in 0..=max_vip {
                    if arr.iter().any(|v| v.as_u64() == Some(u64::from(vip_lv))) {
                        continue;
                    }
                    let rw = gserver_gameplay::festival_rewards::lookup_vip_daily_benefit(vip_lv);
                    delta.merge(grant_triplets(p, rw, now_ts)?.0);
                    arr.push(PlayerJson::from(vip_lv));
                    newly_claimed.push(vip_lv);
                }
                if newly_claimed.is_empty() {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                vb.insert("day_bucket".into(), PlayerJson::from(day_bucket));
                vb.insert("daily".into(), PlayerJson::Array(arr));
                set_sub_obj(p, "vip_benefit", vb);
                Ok((delta, newly_claimed))
            },
            |_, claimed| {
                vmap!(
                    "claimed" => Value::dense_array(
                        claimed.into_iter().map(|v| Value::Int(v as i32)).collect(),
                    )
                )
            },
        ),

        "weekGift.buy" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_gift_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let Some((cost_gold, buy_limit, rw)) =
                gserver_gameplay::festival_rewards::lookup_vip_weekly_gift(id)
            else {
                return rpc_err("invalid_gift_id");
            };
            ctx.mutate_sync_ok(|p| {
                let week_bucket = gserver_player::utc7_week_index(now_ts);
                let mut vb = get_sub_obj(p, "vip_benefit");
                let mut bi = if obj_u64(&vb, "week_gift_bucket", u64::MAX) == week_bucket {
                    obj_nested(&vb, "week_gift_buy")
                } else {
                    BTreeMap::new()
                };
                let k = id.to_string();
                let bought = obj_u64(&bi, &k, 0);
                if bought >= buy_limit {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                p.consume_currency(CurrencyType::Gold, cost_gold, now_ts)?;
                let (d, _) = grant_triplets(p, rw, now_ts)?;
                bi.insert(k, PlayerJson::from(bought + 1));
                vb.insert("week_gift_bucket".into(), PlayerJson::from(week_bucket));
                vb.insert("week_gift_buy".into(), PlayerJson::Object(bi));
                set_sub_obj(p, "vip_benefit", vb);
                Ok(d)
            })
        }

        "growUp.make" => {
            let req_lv = match parse_optional_positive_u32(arg_val(req, 0), "invalid_level") {
                Ok(opt) => opt.unwrap_or(7),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                if p.level < req_lv {
                    return Err(PlayerError::InvalidParameter("level_not_enough".into()));
                }
                let mut gu = get_sub_obj(p, "grow_up");
                let mut arr = gu
                    .get("claimed")
                    .and_then(PlayerJson::as_array)
                    .map(<[PlayerJson]>::to_vec)
                    .unwrap_or_default();
                if arr.iter().any(|v| v.as_u64() == Some(u64::from(req_lv))) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                arr.push(PlayerJson::from(req_lv));
                gu.insert("claimed".into(), PlayerJson::Array(arr));
                set_sub_obj(p, "grow_up", gu);
                Ok(grant_triplets(p, &[(2, 0, 150), (1, 0, 50_000), (4, 22_102, 2)], now_ts)?.0)
            })
        }

        "growth.buy" => ctx.mutate_sync_user(
            |p| {
                if p.vip < 3 {
                    return Err(PlayerError::InvalidParameter("vip_too_low".into()));
                }
                let mut gr = get_sub_obj(p, "growth_fund");
                if obj_u64(&gr, "is_buy", 0) == 1 {
                    return Err(PlayerError::InvalidParameter("already_bought".into()));
                }
                p.consume_currency(CurrencyType::Gold, 500, now_ts)?;
                gr.insert("is_buy".into(), PlayerJson::from(1u32));
                set_sub_obj(p, "growth_fund", gr);
                Ok(())
            },
            |_, ()| Value::Int(501),
        ),

        "growth.receiveReward" => {
            let rtype = match parse_optional_nonneg_u32(arg_val(req, 0), "invalid_reward_type") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if rtype > 2 {
                return rpc_err("invalid_reward_type");
            }
            let id = match parse_optional_positive_u32(arg_val(req, 1), "invalid_reward_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                let mut gr = get_sub_obj(p, "growth_fund");
                let k = id.to_string();
                let delta = if rtype == 1 {
                    if obj_u64(&gr, "is_buy", 0) == 0 {
                        return Err(PlayerError::InvalidParameter("growth_not_bought".into()));
                    }
                    let mut vg = obj_nested(&gr, "va_gold");
                    if obj_u64(&vg, &k, 0) == 1 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let gold_rw = match id {
                        1 => 500,
                        2 | 3 => 1_000,
                        4 | 5 => 1_500,
                        _ => 2_000,
                    };
                    p.grant_currency(CurrencyType::Gold, gold_rw, now_ts);
                    vg.insert(k, PlayerJson::from(1u32));
                    gr.insert("va_gold".into(), PlayerJson::Object(vg));
                    BagDelta::new()
                } else {
                    let mut vb = obj_nested(&gr, "va_benefit");
                    if obj_u64(&vb, &k, 0) == 1 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let (d, _) = grant_triplets(p, &[(2, 0, 200), (4, 22_102, 5)], now_ts)?;
                    vb.insert(k, PlayerJson::from(1u32));
                    gr.insert("va_benefit".into(), PlayerJson::Object(vb));
                    d
                };
                set_sub_obj(p, "growth_fund", gr);
                Ok(delta)
            })
        }

        "firstWeek.recReward" => {
            let day_arg = arg_val(req, 1).or_else(|| arg_val(req, 0));
            let day = match parse_optional_positive_u32(day_arg, "invalid_day") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=7).contains(&day) {
                return rpc_err("invalid_day");
            }
            ctx.mutate_sync_ok(|p| {
                let mut fw = get_sub_obj(p, "first_week");
                let mut vr = obj_nested(&fw, "va_reward");
                let k = day.to_string();
                if obj_u64(&vr, &k, 0) > 0 {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                vr.insert(k, PlayerJson::from(now_ts));
                let all_7 = (1..=7u32).all(|d| obj_u64(&vr, &d.to_string(), 0) > 0);
                fw.insert("va_reward".into(), PlayerJson::Object(vr));
                if all_7 {
                    fw.insert("reward_time".into(), PlayerJson::from(now_ts));
                }
                set_sub_obj(p, "first_week", fw);
                Ok(grant_triplets(p, &[(4, 28_002, 2), (4, 16_001, 10)], now_ts)?.0)
            })
        }

        "activityMonthFund.recReward" => {
            let day = match parse_optional_positive_u32(arg_val(req, 0), "invalid_day") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let reward_id = match parse_optional_positive_u32(arg_val(req, 1), "invalid_reward_id")
            {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=2).contains(&reward_id) {
                return rpc_err("invalid_reward_id");
            }
            ctx.mutate_sync_ok(|p| {
                let mut mf = get_sub_obj(p, "month_fund");
                let mut va_rec = obj_nested(&mf, "va_rec_info");
                let rk = reward_id.to_string();
                let mut sub = obj_nested(&va_rec, &rk);
                let dk = day.to_string();
                if sub.contains_key(&dk) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                sub.insert(dk, PlayerJson::from(day));
                va_rec.insert(rk, PlayerJson::Object(sub));
                mf.insert("va_rec_info".into(), PlayerJson::Object(va_rec));
                set_sub_obj(p, "month_fund", mf);
                let rw: &[Triplet] = if reward_id == 1 {
                    &[(2, 0, 100), (4, 22_102, 2)]
                } else {
                    &[(2, 0, 300), (4, 16_012, 2)]
                };
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        "activityMonthFund.recAllReward" => ctx.mutate_sync_ok(|p| {
            let mut mf = get_sub_obj(p, "month_fund");
            if obj_u64(&mf, "box_reward", 0) > 0 {
                return Err(PlayerError::InvalidParameter("already_claimed".into()));
            }
            mf.insert("box_reward".into(), PlayerJson::from(now_ts));
            set_sub_obj(p, "month_fund", mf);
            Ok(grant_triplets(p, &[(2, 0, 500), (4, 28_002, 2)], now_ts)?.0)
        }),

        "activityWeekFund.fetchReward" | "activityWeekFund.fetchAllReward" => {
            let ftype = match parse_optional_positive_u32(arg_val(req, 0), "invalid_fund_type") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=3).contains(&ftype) {
                return rpc_err("invalid_fund_type");
            }
            let day = match parse_optional_positive_u32(arg_val(req, 1), "invalid_day") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=7).contains(&day) {
                return rpc_err("invalid_day");
            }
            let is_box = m == "activityWeekFund.fetchAllReward";
            ctx.mutate_sync_ok(|p| {
                let mut wf = get_sub_obj(p, "week_fund");
                if is_box {
                    if obj_u64(&wf, "all_reward", 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    wf.insert("all_reward".into(), PlayerJson::from(1u32));
                } else {
                    let mut vr = obj_nested(&wf, "va_reward");
                    let tk = ftype.to_string();
                    let mut sub = obj_nested(&vr, &tk);
                    let dk = day.to_string();
                    if sub.contains_key(&dk) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    sub.insert(dk, PlayerJson::from(1u32));
                    vr.insert(tk, PlayerJson::Object(sub));
                    wf.insert("va_reward".into(), PlayerJson::Object(vr));
                }
                set_sub_obj(p, "week_fund", wf);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "activityRechargeFund.recieveReward" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_reward_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=3).contains(&id) {
                return rpc_err("invalid_reward_id");
            }
            ctx.mutate_sync_user(
                |p| {
                    let mut rf = get_sub_obj(p, "recharge_fund");
                    let mut vr = obj_nested(&rf, "va_receive");
                    let k = id.to_string();
                    let cur = obj_u64(&vr, &k, 0);
                    if cur >= 10 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    vr.insert(k, PlayerJson::from(cur + 1));
                    rf.insert("va_receive".into(), PlayerJson::Object(vr));
                    set_sub_obj(p, "recharge_fund", rf);
                    let gold_rw = match id {
                        1 => 100,
                        2 => 300,
                        _ => 800,
                    };
                    p.grant_currency(CurrencyType::Gold, gold_rw, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        _ => None,
    }
}
