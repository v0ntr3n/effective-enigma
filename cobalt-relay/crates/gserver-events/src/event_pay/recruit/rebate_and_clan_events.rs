use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let _ = (uid, is_tm, now_ts);
    match m {
        "CGClanBattle.receiveScoreReward"
        | "CGClanBattle.useVoucher"
        | "CGClanBattle.getRank"
        | "CGClanBattle.getScoreRankAll"
        | "CGClanBattle.getOpponentMemberInfo"
        | "CGClanBattle.getTopMvp"
        | "CGClanBattle.getGuildInfo" => match m {
            "CGClanBattle.receiveScoreReward" => {
                let box_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
                ctx.mutate_sync_ok(|p| {
                    let mut st = get_sub_obj(p, "cg_clan_battle");
                    let mut sr = obj_nested(&st, "scoreReward");
                    sr.insert(box_id.to_string(), PlayerJson::from(1u32));
                    st.insert("scoreReward".into(), PlayerJson::Object(sr));
                    set_sub_obj(p, "cg_clan_battle", st);
                    Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
                })
            }
            "CGClanBattle.useVoucher" => {
                let gid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
                mutate_voucher(ctx, &[19_901, 19_902], 300, |p| {
                    fulfill_cg_clan_battle_charge(
                        p,
                        gid,
                        &[(2, 0, 300), (4, 16_012, 3)],
                        300,
                        now_ts,
                    )
                })
            }
            _ => rpc_ok(Value::empty_array()),
        },

        "activitySixYearFund.recReward"
        | "activitySixYearFund.recAllBuyReward"
        | "activityAnniversary6Fund.recReward"
        | "activityAnniversary6Fund.recAllBuyRewrad"
        | "activityAnniversary6Fund.recAllBuyReward" => {
            let ftype = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let day = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let is_all_buy = m.ends_with(".recAllBuyReward") || m.ends_with(".recAllBuyRewrad");
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "six_year_fund");
                if is_all_buy {
                    st.insert("recAllBuyReward".into(), PlayerJson::Bool(true));
                } else {
                    let mut rec = obj_nested(&st, "rewardRecInfo");
                    let tk = ftype.to_string();
                    let mut arr = rec
                        .get(&tk)
                        .and_then(PlayerJson::as_array)
                        .map(<[PlayerJson]>::to_vec)
                        .unwrap_or_default();
                    if !arr.iter().any(|x| x.as_u64() == Some(u64::from(day))) {
                        arr.push(PlayerJson::from(day));
                    }
                    rec.insert(tk, PlayerJson::Array(arr));
                    st.insert("rewardRecInfo".into(), PlayerJson::Object(rec));
                }
                set_sub_obj(p, "six_year_fund", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "activityBusinessman.buyDiscount" => {
            let item_idx = req
                .args
                .first()
                .and_then(Value::as_i64)
                .unwrap_or(1)
                .clamp(1, 12) as u32;
            let num = req
                .args
                .get(1)
                .and_then(Value::as_i64)
                .unwrap_or(1)
                .clamp(1, 99) as u32;
            ctx.mutate_sync(
                |p| {
                    let gold_cost = u64::from(num).saturating_mul(50);
                    p.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
                    let mut bm = get_sub_obj(p, "act_businessman");
                    let next_all = obj_u64(&bm, "all_num", 0).saturating_add(u64::from(num));
                    bm.insert("all_num".into(), PlayerJson::from(next_all));
                    let dk = format!("discount_num_{item_idx}");
                    let next_d = obj_u64(&bm, &dk, 0).saturating_add(u64::from(num));
                    bm.insert(dk, PlayerJson::from(next_d));
                    let mut all_slots = [0i32; 12];
                    for (idx, slot) in all_slots.iter_mut().enumerate() {
                        let k = format!("discount_num_{}", idx + 1);
                        *slot = obj_u64(&bm, &k, 0) as i32;
                    }
                    let recharge_id = obj_u64(&bm, "recharge_id", 0) as i32;
                    let schedule_full = obj_u64(&bm, "schedule_full_time", 0);
                    set_sub_obj(p, "act_businessman", bm);
                    let (d, _) = grant_triplets(p, &[(4, 16_012, u64::from(num))], now_ts)?;
                    Ok((d, (next_all, recharge_id, schedule_full, all_slots)))
                },
                |_, (next_all, recharge_id, schedule_full, all_slots)| {
                    let mut m_entries = vec![
                        ("all_num".to_string(), Value::Int(next_all as i32)),
                        ("recharge_id".to_string(), Value::Int(recharge_id)),
                        ("schedule_full_time".to_string(), u64_to_amf3(schedule_full)),
                    ];
                    for (idx, v) in all_slots.into_iter().enumerate() {
                        m_entries.push((format!("discount_num_{}", idx + 1), Value::Int(v)));
                    }
                    Value::map(m_entries)
                },
            )
        }

        "activityRechargeRebate.recieveReward" => {
            let day = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_day_rebate");
                    let mut rec = obj_nested(&st, "received_days");
                    let dk = day.to_string();
                    if obj_u64(&rec, &dk, 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    rec.insert(dk, PlayerJson::from(1u32));
                    st.insert("received_days".into(), PlayerJson::Object(rec));
                    set_sub_obj(p, "act_day_rebate", st);
                    Ok((
                        grant_triplets(p, &[(2, 0, 200), (1, 0, 50_000)], now_ts)?.0,
                        (),
                    ))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "activityRechargeRebate.getLotteryReward" => ctx.mutate_sync(
            |p| {
                let mut st = get_sub_obj(p, "act_day_rebate");
                let cur = obj_u64(&st, "raffle", 3);
                if cur > 0 {
                    st.insert("raffle".into(), PlayerJson::from(cur - 1));
                }
                set_sub_obj(p, "act_day_rebate", st);
                Ok((grant_triplets(p, &[(2, 0, 100)], now_ts)?.0, ()))
            },
            |_, ()| Value::dense_array(vec![Value::Int(1), Value::Int(100)]),
        ),

        "activitytask.recieveReward"
        | "activitySignInJoy.sign"
        | "activitySignInJoy.addUpSign"
        | "activityAnniversary6SignIn.receiveSignRewards"
        | "activityFestivalReturn.receiveReward"
        | "activitySaveGoldExchange.getReward"
        | "activitySaveGoldExchange.getTaskReward"
        | "activitySevenStar.recReward"
        | "activityBusinessman.receiveAllBenefit"
        | "activityBusinessman.receiveRechargeGold"
        | "activity4YearBonFire.random"
        | "activity4YearBonFire.receiveServerReward"
        | "activityFestivalCeremony.fetchRechargeReward"
        | "activityFestivalCeremony.fetchScoreReward"
        | "activityFestivalCeremony.oneKeyFetchReward"
        | "festivalActivity.receiveReward"
        | "activityDream.receiveReward"
        | "activityDream.useVoucher"
        | "activityHunShiXiLianAct.recvScoreBox"
        | "activityHunShiXiLianAct.recvTaskReward"
        | "activityHunShiXiLianAct.useVoucher"
        | "activityCounsellorXiLian.recvScoreBox"
        | "activityCounsellorXiLian.recvTaskReward"
        | "activityCounsellorXiLian.buyFreeGift"
        | "activityCounsellorXiLian.useVoucher"
        | "activityCounsellorXiLian.recvFundReward"
        | "activityCounsellorXiLian.recvChargeReward"
        | "activityRechargeGiftDraw.receiveDailyBox"
        | "activityRechargeGiftDraw.receiveGiftReward"
        | "activityRechargeGiftDraw.receiveFinalReward"
        | "activityActiveCelebration.recReward"
        | "activityActiveCelebration.recAllReward"
        | "activityActiveCelebration.useVoucher"
        | "activityTopAnimalRecharge.useVoucher" => {
            let arg_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let arg1_str = req
                .args
                .get(1)
                .and_then(Value::as_str)
                .map(ToOwned::to_owned);
            let arg2_id = req
                .args
                .get(1)
                .and_then(Value::as_i64)
                .filter(|&v| v > 0)
                .map(|v| v as u32);
            let arg3_id = req
                .args
                .get(2)
                .and_then(Value::as_i64)
                .filter(|&v| v > 0)
                .map(|v| v as u32);
            let prefix = m.split('.').next().unwrap_or(m);
            let is_rep = matches!(
                m,
                "activity4YearBonFire.random"
                    | "activityTopAnimalRecharge.useVoucher"
                    | "activityHunShiXiLianAct.useVoucher"
                    | "activityCounsellorXiLian.useVoucher"
            );
            ctx.mutate_sync(
                |p| {
                    let mut all_rot = get_sub_obj(p, "rotating_event_state");
                    let mut ev = obj_nested(&all_rot, prefix);
                    let ckey = if m == "festivalActivity.receiveReward" {
                        let tname = arg1_str.as_deref().unwrap_or("login");
                        let rid = arg3_id.or(arg2_id).unwrap_or(1);
                        format!("{m}_{arg_id}_{tname}_{rid}")
                    } else if let Some(a2) = arg2_id {
                        if matches!(
                            m,
                            "activityActiveCelebration.recReward"
                                | "activitytask.recieveReward"
                                | "activityHunShiXiLianAct.recvScoreBox"
                                | "activityCounsellorXiLian.recvScoreBox"
                                | "activityCounsellorXiLian.recvFundReward"
                        ) {
                            format!("{m}_{arg_id}_{a2}")
                        } else {
                            format!("{m}_{arg_id}")
                        }
                    } else {
                        format!("{m}_{arg_id}")
                    };
                    if !is_rep && ev.contains_key(&ckey) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let next = obj_u64(&ev, &ckey, 0).saturating_add(1);
                    ev.insert(ckey.clone(), PlayerJson::from(next));
                    all_rot.insert(prefix.into(), PlayerJson::Object(ev));
                    set_sub_obj(p, "rotating_event_state", all_rot);
                    match m {
                        "activityDream.receiveReward" | "activityDream.useVoucher" => {
                            let mut dr = get_sub_obj(p, "act_dream");
                            dr.insert(
                                "curReward".into(),
                                PlayerJson::from(obj_u64(&dr, "curReward", 1).max(1) + 1),
                            );
                            set_sub_obj(p, "act_dream", dr);
                        }
                        "activityBusinessman.receiveAllBenefit" => {
                            let mut bm = get_sub_obj(p, "act_businessman");
                            let mut va = obj_nested(&bm, "va_all");
                            va.insert(arg_id.to_string(), PlayerJson::Bool(true));
                            bm.insert("va_all".into(), PlayerJson::Object(va));
                            set_sub_obj(p, "act_businessman", bm);
                        }
                        "festivalActivity.receiveReward" => {
                            let mut st = get_sub_obj(p, "act_festival_activity");
                            let gk = arg_id.to_string();
                            let mut grp = obj_nested(&st, &gk);
                            let bname = match arg1_str.as_deref() {
                                Some("recharge") | Some("va_recharge") => "va_recharge",
                                Some("task") | Some("va_task") => "va_task",
                                Some("shop") | Some("va_shop") => "va_shop",
                                _ => "va_login",
                            };
                            let mut sub = obj_nested(&grp, bname);
                            let rid = arg3_id.or(arg2_id).unwrap_or(1);
                            sub.insert(rid.to_string(), PlayerJson::from(1u32));
                            grp.insert(bname.into(), PlayerJson::Object(sub));
                            st.insert(gk, PlayerJson::Object(grp));
                            let mut top_sub = obj_nested(&st, bname);
                            top_sub.insert(rid.to_string(), PlayerJson::from(1u32));
                            st.insert(bname.into(), PlayerJson::Object(top_sub));
                            set_sub_obj(p, "act_festival_activity", st);
                        }
                        "activityRechargeGiftDraw.receiveDailyBox" => {
                            let mut st = get_sub_obj(p, "act_recharge_gift_draw");
                            st.insert("daily_box".into(), PlayerJson::from(2u32));
                            set_sub_obj(p, "act_recharge_gift_draw", st);
                        }
                        "activityRechargeGiftDraw.receiveGiftReward" => {
                            let mut st = get_sub_obj(p, "act_recharge_gift_draw");
                            let mut gl = obj_nested(&st, "gift_list");
                            gl.insert(arg_id.to_string(), PlayerJson::from(3u32));
                            st.insert("gift_list".into(), PlayerJson::Object(gl));
                            set_sub_obj(p, "act_recharge_gift_draw", st);
                        }
                        "activityRechargeGiftDraw.receiveFinalReward" => {
                            let mut st = get_sub_obj(p, "act_recharge_gift_draw");
                            let mut rs = obj_nested(&st, "reward_status");
                            rs.insert(arg_id.to_string(), PlayerJson::from(3u32));
                            st.insert("reward_status".into(), PlayerJson::Object(rs));
                            set_sub_obj(p, "act_recharge_gift_draw", st);
                        }
                        "activityActiveCelebration.recReward"
                        | "activityActiveCelebration.recAllReward" => {
                            let mut st = get_sub_obj(p, "act_active_celebration");
                            let mut fr = obj_nested(&st, "freeReward");
                            let mut rr = obj_nested(&st, "rechargeReward");
                            if m == "activityActiveCelebration.recAllReward" {
                                for id in 1..=10u32 {
                                    fr.insert(id.to_string(), PlayerJson::from(3u32));
                                    rr.insert(id.to_string(), PlayerJson::from(3u32));
                                }
                            } else {
                                let rk = arg2_id.unwrap_or(arg_id).to_string();
                                if arg_id == 2 {
                                    rr.insert(rk, PlayerJson::from(3u32));
                                } else {
                                    fr.insert(rk, PlayerJson::from(3u32));
                                }
                            }
                            st.insert("freeReward".into(), PlayerJson::Object(fr));
                            st.insert("rechargeReward".into(), PlayerJson::Object(rr));
                            set_sub_obj(p, "act_active_celebration", st);
                        }
                        "activityTopAnimalRecharge.useVoucher" => {
                            let mut st = get_sub_obj(p, "act_top_animal_recharge");
                            let mut rc = obj_nested(&st, "recharge");
                            let rk = arg_id.to_string();
                            rc.insert(
                                rk.clone(),
                                PlayerJson::from(obj_u64(&rc, &rk, 0).saturating_add(1)),
                            );
                            st.insert("recharge".into(), PlayerJson::Object(rc));
                            set_sub_obj(p, "act_top_animal_recharge", st);
                        }
                        "activityHunShiXiLianAct.recvScoreBox"
                        | "activityHunShiXiLianAct.recvTaskReward"
                        | "activityHunShiXiLianAct.useVoucher"
                        | "activityCounsellorXiLian.recvScoreBox"
                        | "activityCounsellorXiLian.recvTaskReward"
                        | "activityCounsellorXiLian.buyFreeGift"
                        | "activityCounsellorXiLian.useVoucher"
                        | "activityCounsellorXiLian.recvFundReward"
                        | "activityCounsellorXiLian.recvChargeReward" => {
                            let state_key = if m.starts_with("activityHunShi") {
                                "act_hunshi_xilian"
                            } else {
                                "act_counsellor_xilian"
                            };
                            let mut st = get_sub_obj(p, state_key);
                            if m.ends_with(".recvScoreBox") {
                                let mut sb = obj_nested(&st, "score_box_list");
                                let sk = arg2_id.unwrap_or(arg_id).to_string();
                                sb.insert(sk, PlayerJson::from(1u32));
                                st.insert("score_box_list".into(), PlayerJson::Object(sb));
                            } else if m.ends_with(".recvTaskReward") {
                                let mut tl = obj_nested(&st, "task_list");
                                let mut cell = BTreeMap::new();
                                cell.insert("rate".into(), PlayerJson::from(1u32));
                                cell.insert("status".into(), PlayerJson::from(3u32));
                                tl.insert(arg_id.to_string(), PlayerJson::Object(cell));
                                st.insert("task_list".into(), PlayerJson::Object(tl));
                            } else if m.ends_with(".buyFreeGift") || m.ends_with(".useVoucher") {
                                let mut gl = obj_nested(&st, "gift_list");
                                let gk = arg_id.to_string();
                                gl.insert(
                                    gk.clone(),
                                    PlayerJson::from(obj_u64(&gl, &gk, 0).saturating_add(1)),
                                );
                                st.insert("gift_list".into(), PlayerJson::Object(gl));
                            } else if m.ends_with(".recvFundReward") {
                                let mut fi = obj_nested(&st, "fund_info");
                                let fk = arg_id.to_string();
                                let mut fsub = obj_nested(&fi, &fk);
                                let rk = arg2_id.unwrap_or(1).to_string();
                                fsub.insert(rk, PlayerJson::Bool(true));
                                fi.insert(fk, PlayerJson::Object(fsub));
                                st.insert("fund_info".into(), PlayerJson::Object(fi));
                            } else if m.ends_with(".recvChargeReward") {
                                let mut cl = obj_nested(&st, "charge_list");
                                cl.insert(arg_id.to_string(), PlayerJson::Bool(true));
                                st.insert("charge_list".into(), PlayerJson::Object(cl));
                            }
                            set_sub_obj(p, state_key, st);
                        }
                        _ => {}
                    }
                    let mut claims = get_sub_obj(p, "rotating_event_claims");
                    claims.insert(ckey, PlayerJson::from(next));
                    set_sub_obj(p, "rotating_event_claims", claims);
                    Ok((
                        grant_triplets(p, &[(2, 0, 150), (1, 0, 100_000), (4, 16_012, 1)], now_ts)?
                            .0,
                        (),
                    ))
                },
                |_, ()| {
                    if m == "activityAnniversary6SignIn.receiveSignRewards" {
                        vmap!("ret" => "ok")
                    } else {
                        Value::String("ok".into())
                    }
                },
            )
        }
        _ => None,
    }
}
