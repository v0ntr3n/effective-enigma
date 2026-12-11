use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    match m {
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
        | "activityActiveCelebration.useVoucher"
        | "activityTopAnimalRecharge.useVoucher" => {
            let arg_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let arg1_str = req.args.get(1).and_then(Value::as_str).map(str::to_owned);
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
                    | "activityCounsellorXiLian.buyFreeGift"
            );
            let uses_canonical_gate = matches!(
                m,
                "activityBusinessman.receiveAllBenefit"
                    | "activityBusinessman.receiveRechargeGold"
                    | "activity4YearBonFire.receiveServerReward"
                    | "activityHunShiXiLianAct.recvScoreBox"
                    | "activityCounsellorXiLian.recvScoreBox"
                    | "activitySaveGoldExchange.getTaskReward"
            );
            let is_voucher = m.ends_with(".useVoucher");
            ctx.mutate_sync(
                |p| {
                    let mut delta = gserver_player::BagDelta::new();
                    if is_voucher {
                        delta.merge(try_consume_any_voucher_ticket(
                            p,
                            &[19_901, 19_902],
                            now_ts,
                        )?);
                    }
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
                    let mut next = 1u64;
                    if !uses_canonical_gate {
                        let mut all_rot = get_sub_obj(p, "rotating_event_state");
                        let mut ev = obj_nested(&all_rot, prefix);
                        if !is_rep && ev.contains_key(&ckey) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        next = obj_u64(&ev, &ckey, 0).saturating_add(1);
                        ev.insert(ckey.clone(), PlayerJson::from(next));
                        all_rot.insert(prefix.into(), PlayerJson::Object(ev));
                        set_sub_obj(p, "rotating_event_state", all_rot);
                    }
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
                            let k = arg_id.to_string();
                            if obj_bool(&va, &k, false) {
                                return Err(PlayerError::InvalidParameter(
                                    "already_claimed".into(),
                                ));
                            }
                            va.insert(k, PlayerJson::Bool(true));
                            bm.insert("va_all".into(), PlayerJson::Object(va));
                            set_sub_obj(p, "act_businessman", bm);
                        }
                        "activityBusinessman.receiveRechargeGold" => {
                            let mut bm = get_sub_obj(p, "act_businessman");
                            if obj_u64(&bm, "recharge_id", 0) == 0
                                && obj_bool(&bm, "recharge_gold_claimed", false)
                            {
                                return Err(PlayerError::InvalidParameter(
                                    "already_claimed".into(),
                                ));
                            }
                            bm.insert("recharge_id".into(), PlayerJson::from(0u32));
                            bm.insert("recharge_num".into(), PlayerJson::from(0u32));
                            bm.insert("schedule".into(), PlayerJson::from(0u32));
                            bm.insert("recharge_gold_claimed".into(), PlayerJson::Bool(true));
                            set_sub_obj(p, "act_businessman", bm);
                        }
                        "activity4YearBonFire.random" => {
                            let mut bf = get_sub_obj(p, "act_4year_bonfire");
                            bf.insert(
                                "num".into(),
                                PlayerJson::from(obj_u64(&bf, "num", 0).saturating_add(1)),
                            );
                            bf.insert(
                                "total_num".into(),
                                PlayerJson::from(obj_u64(&bf, "total_num", 0).saturating_add(1)),
                            );
                            set_sub_obj(p, "act_4year_bonfire", bf);
                        }
                        "activity4YearBonFire.receiveServerReward" => {
                            let mut bf = get_sub_obj(p, "act_4year_bonfire");
                            let mut sr = obj_nested(&bf, "va_server_reward");
                            let k = arg_id.to_string();
                            if obj_u64(&sr, &k, 0) > 0 {
                                return Err(PlayerError::InvalidParameter(
                                    "already_claimed".into(),
                                ));
                            }
                            sr.insert(k, PlayerJson::from(1u32));
                            bf.insert("va_server_reward".into(), PlayerJson::Object(sr));
                            set_sub_obj(p, "act_4year_bonfire", bf);
                        }
                        "activitySaveGoldExchange.getReward"
                        | "activitySaveGoldExchange.getTaskReward" => {
                            let mut st = get_sub_obj(p, "act_save_gold_exchange");
                            if m == "activitySaveGoldExchange.getReward" {
                                let mut rw = obj_nested(&st, "reward");
                                rw.insert(arg_id.to_string(), PlayerJson::from(1u32));
                                st.insert("reward".into(), PlayerJson::Object(rw));
                            } else {
                                let today = gserver_player::utc7_day_index(now_ts);
                                let mut tk = if obj_u64(&st, "task_day_bucket", u64::MAX) == today {
                                    obj_nested(&st, "task")
                                } else {
                                    BTreeMap::new()
                                };
                                let k = arg_id.to_string();
                                if obj_u64(&obj_nested(&tk, &k), "status", 0) >= 1 {
                                    return Err(PlayerError::InvalidParameter(
                                        "already_claimed".into(),
                                    ));
                                }
                                tk.insert(
                                    k,
                                    PlayerJson::Object(BTreeMap::from([
                                        ("rate".into(), PlayerJson::from(1u32)),
                                        ("status".into(), PlayerJson::from(1u32)),
                                    ])),
                                );
                                st.insert("task_day_bucket".into(), PlayerJson::from(today));
                                st.insert("task".into(), PlayerJson::Object(tk));
                                st.insert(
                                    "ticket".into(),
                                    PlayerJson::from(obj_u64(&st, "ticket", 0).saturating_add(5)),
                                );
                            }
                            set_sub_obj(p, "act_save_gold_exchange", st);
                        }
                        "festivalActivity.receiveReward" => {
                            let mut st = get_sub_obj(p, "act_festival_activity");
                            let gk = arg_id.to_string();
                            let mut grp = obj_nested(&st, &gk);
                            let bname = match arg1_str.as_deref() {
                                Some("recharge") | Some("va_recharge") => "va_recharge",
                                Some("task") | Some("va_task") => "va_task",
                                Some("shop") | Some("va_shop") | Some("discount")
                                | Some("va_discount") => "va_discount",
                                Some("exchange") | Some("va_exchange") => "va_exchange",
                                _ => "va_login",
                            };
                            let mut sub = obj_nested(&grp, bname);
                            let rid = arg3_id.or(arg2_id).unwrap_or(1);
                            let rk = rid.to_string();
                            if bname == "va_recharge" {
                                let mut rsub = obj_nested(&sub, &rk);
                                let prev_recv = obj_u64(&rsub, "received_num", 0);
                                let prev_rech = obj_u64(&rsub, "recharged_num", 0).max(1);
                                rsub.insert(
                                    "received_num".into(),
                                    PlayerJson::from(prev_recv.saturating_add(1)),
                                );
                                rsub.insert(
                                    "recharged_num".into(),
                                    PlayerJson::from(prev_rech.max(prev_recv + 1)),
                                );
                                sub.insert(rk.clone(), PlayerJson::Object(rsub));
                            } else {
                                sub.insert(rk.clone(), PlayerJson::from(1u32));
                            }
                            grp.insert(bname.into(), PlayerJson::Object(sub));
                            st.insert(gk, PlayerJson::Object(grp));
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
                                let box_id = arg2_id.unwrap_or(arg_id);
                                let sk = box_id.to_string();
                                if obj_u64(&sb, &sk, 0) > 0 {
                                    return Err(PlayerError::InvalidParameter(
                                        "already_claimed".into(),
                                    ));
                                }
                                sb.insert(sk, PlayerJson::from(1u32));
                                let next_box = box_id.saturating_add(1);
                                if next_box > 5 {
                                    sb.clear();
                                    st.insert("next_box_id".into(), PlayerJson::from(1u32));
                                    st.insert(
                                        "score_box_round".into(),
                                        PlayerJson::from(
                                            obj_u64(&st, "score_box_round", 1).max(1) + 1,
                                        ),
                                    );
                                } else {
                                    st.insert("next_box_id".into(), PlayerJson::from(next_box));
                                }
                                st.insert(
                                    "use_score".into(),
                                    PlayerJson::from(
                                        obj_u64(&st, "use_score", 0).saturating_add(100),
                                    ),
                                );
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
                    let (rw_delta, _) =
                        grant_triplets(p, &[(2, 0, 150), (1, 0, 100_000), (4, 16_012, 1)], now_ts)?;
                    delta.merge(rw_delta);
                    Ok((delta, next))
                },
                |_, next_cnt| {
                    if m == "activityAnniversary6SignIn.receiveSignRewards" {
                        vmap!("ret" => "ok")
                    } else if m == "activity4YearBonFire.random" {
                        let step = (((now_ts.wrapping_add(next_cnt)) % 6) + 1) as i32;
                        vmap!("step" => step)
                    } else {
                        Value::String("ok".into())
                    }
                },
            )
        }
        _ => None,
    }
}
