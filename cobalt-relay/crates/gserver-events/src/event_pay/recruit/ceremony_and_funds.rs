use super::*;
use crate::event_pay::helpers::festival_ceremony_effective;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    match m {
        "multipleFunds.receiveReward" | "multipleFunds.receiveAllReward" => {
            let fund_type = match parse_optional_positive_u32(arg_val(req, 0), "invalid_fund_type")
            {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=4).contains(&fund_type) {
                return rpc_err("invalid_fund_type");
            }
            let is_all = m == "multipleFunds.receiveAllReward";
            let arg1 = arg_val(req, 1)
                .and_then(Value::as_i64)
                .filter(|&v| v > 0)
                .map(|v| v as u32);
            let arg2 = arg_val(req, 2)
                .and_then(Value::as_i64)
                .filter(|&v| v > 0)
                .map(|v| v as u32);
            let arg3 = arg_val(req, 3)
                .and_then(Value::as_i64)
                .filter(|&v| v > 0)
                .map(|v| v as u32);
            ctx.mutate_sync_user(
                |p| {
                    let mut mf = get_sub_obj(p, "multiple_funds");
                    if is_all {
                        let stages: std::ops::RangeInclusive<u32> = match arg1 {
                            Some(s) if (1..=6).contains(&s) => s..=s,
                            _ => 1..=6,
                        };
                        let mut claimed = 0u64;
                        for stg in stages {
                            let is_rech =
                                obj_u64(&mf, &format!("{fund_type}_{stg}_recharged"), 0) > 0;
                            for (suf, enabled) in [("free", true), ("rech", is_rech)] {
                                if !enabled {
                                    continue;
                                }
                                let bk = format!("{fund_type}_{stg}_{suf}");
                                let mut bm = obj_nested(&mf, &bk);
                                for id in 1..=10u32 {
                                    let k = id.to_string();
                                    if obj_u64(&bm, &k, 0) < 3 {
                                        bm.insert(k, PlayerJson::from(3u32));
                                        claimed += 1;
                                    }
                                }
                                mf.insert(bk, PlayerJson::Object(bm));
                            }
                        }
                        if claimed == 0 {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        set_sub_obj(p, "multiple_funds", mf);
                        p.grant_currency(CurrencyType::Gold, 200 * claimed.min(20), now_ts);
                        return Ok(());
                    }
                    let (stage, id, want_rech) = if let Some(id_arg) = arg2 {
                        (arg1.unwrap_or(1).clamp(1, 6), id_arg, arg3 == Some(2))
                    } else {
                        (1, arg1.unwrap_or(1), false)
                    };
                    let is_rech_unlocked =
                        obj_u64(&mf, &format!("{fund_type}_{stage}_recharged"), 0) > 0;
                    let fk = format!("{fund_type}_{stage}_free");
                    let rk = format!("{fund_type}_{stage}_rech");
                    let k = id.to_string();
                    let use_rech = want_rech
                        || (is_rech_unlocked && obj_u64(&obj_nested(&mf, &fk), &k, 0) >= 3);
                    let bucket_k = if use_rech { rk } else { fk };
                    let mut fi = obj_nested(&mf, &bucket_k);
                    if obj_u64(&fi, &k, 0) >= 3 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    fi.insert(k, PlayerJson::from(3u32));
                    mf.insert(bucket_k, PlayerJson::Object(fi));
                    set_sub_obj(p, "multiple_funds", mf);
                    p.grant_currency(CurrencyType::Gold, 200, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "multipleFunds.useVoucher" => {
            let fund_type = match parse_optional_positive_u32(arg_val(req, 0), "invalid_fund_type")
            {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=4).contains(&fund_type) {
                return rpc_err("invalid_fund_type");
            }
            let stage = match parse_optional_positive_u32(arg_val(req, 1), "invalid_stage") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=6).contains(&stage) {
                return rpc_err("invalid_stage");
            }
            mutate_voucher(ctx, &[19_901, 19_902], 600, |p| {
                let push = fulfill_multiple_funds_charge(p, fund_type, stage, 600, is_tm, now_ts);
                Ok((BagDelta::new(), Vec::new(), push))
            })
        }

        "activityFestivalCeremony.fetchRechargeReward"
        | "activityFestivalCeremony.fetchScoreReward"
        | "activityFestivalCeremony.oneKeyFetchReward" => {
            let arg_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let (score_num, rech_num, dt_time, gold_spent, mut vs, mut vr) =
                    festival_ceremony_effective(p, now_ts);
                if m == "activityFestivalCeremony.oneKeyFetchReward" {
                    let max_lv = ((score_num / 4_000) as u32).min(30);
                    let mut claimed_any = false;
                    for lv in 1..=max_lv {
                        let lk = lv.to_string();
                        if obj_u64(&vs, &lk, 0) == 0 {
                            vs.insert(lk.clone(), PlayerJson::from(1u32));
                            claimed_any = true;
                        }
                        if rech_num >= 8_000 && obj_u64(&vr, &lk, 0) == 0 {
                            vr.insert(lk, PlayerJson::from(1u32));
                            claimed_any = true;
                        }
                    }
                    if !claimed_any {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                } else if m == "activityFestivalCeremony.fetchRechargeReward" {
                    let k = arg_id.to_string();
                    if obj_u64(&vr, &k, 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    vr.insert(k, PlayerJson::from(1u32));
                } else {
                    let k = arg_id.to_string();
                    if obj_u64(&vs, &k, 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    vs.insert(k, PlayerJson::from(1u32));
                }
                let mut st = get_sub_obj(p, "act_festival_ceremony");
                st.insert("score_num".into(), PlayerJson::from(score_num));
                st.insert("recharge_num".into(), PlayerJson::from(rech_num));
                st.insert("dt_score_time".into(), PlayerJson::from(dt_time));
                st.insert("last_consume_gold".into(), PlayerJson::from(gold_spent));
                st.insert("va_score".into(), PlayerJson::Object(vs));
                st.insert("va_recharge".into(), PlayerJson::Object(vr));
                set_sub_obj(p, "act_festival_ceremony", st);
                let mut all_rot = get_sub_obj(p, "rotating_event_state");
                if all_rot.remove("activityFestivalCeremony").is_some() {
                    set_sub_obj(p, "rotating_event_state", all_rot);
                }
                Ok(grant_triplets(p, &[(2, 0, 150), (1, 0, 100_000), (4, 16_012, 1)], now_ts)?.0)
            })
        }

        "activityActiveCelebration.recReward" | "activityActiveCelebration.recAllReward" => {
            let arg_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let arg2_id = req
                .args
                .get(1)
                .and_then(Value::as_i64)
                .filter(|&v| v > 0)
                .map(|v| v as u32);
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_active_celebration");
                let mut fr = obj_nested(&st, "freeReward");
                let mut rr = obj_nested(&st, "rechargeReward");
                if m == "activityActiveCelebration.recAllReward" {
                    let mut any = false;
                    for id in 1..=35u32 {
                        let ik = id.to_string();
                        if obj_u64(&fr, &ik, 0) < 3 {
                            fr.insert(ik.clone(), PlayerJson::from(3u32));
                            any = true;
                        }
                        if obj_u64(&rr, &ik, 0) < 3 {
                            rr.insert(ik, PlayerJson::from(3u32));
                            any = true;
                        }
                    }
                    if !any {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                } else {
                    let rk = arg2_id.unwrap_or(arg_id).to_string();
                    let target = if arg_id == 2 { &mut rr } else { &mut fr };
                    if obj_u64(target, &rk, 0) >= 3 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    target.insert(rk, PlayerJson::from(3u32));
                }
                st.insert("freeReward".into(), PlayerJson::Object(fr));
                st.insert("rechargeReward".into(), PlayerJson::Object(rr));
                set_sub_obj(p, "act_active_celebration", st);
                Ok(grant_triplets(p, &[(2, 0, 150), (1, 0, 100_000), (4, 16_012, 1)], now_ts)?.0)
            })
        }

        _ => None,
    }
}
