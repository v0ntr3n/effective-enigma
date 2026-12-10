use super::*;

#[allow(clippy::too_many_arguments)]
pub(super) fn apply_buy_type_high(
    p: &mut PlayerProfile,
    params: &InstantBuyParams,
    target_id: u32,
    gold_equiv: u64,
    effective_is_tm: bool,
    now_ts: u64,
    now_i64: i64,
    out: &mut InstantBuyOutcome,
) -> Result<(), PlayerError> {
    let push_normal = |cb: &str, id: u32| {
        S2cEnvelope::push(
            cb,
            vmap!("id" => id as i32, "vipExp" => gold_equiv, "voucherNum" => 0),
        )
        .with_time(now_i64)
    };
    let _ = &push_normal;
    match params.buy_type {
        19 => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(2, 0, gold_equiv), (4, 16_012, 3)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            let mut st = get_sub_obj(p, "clean_battle_boss");
            let k = target_id.to_string();
            let mut bn = obj_nested(&st, "buy_num");
            bn.insert(k.clone(), PlayerJson::from(obj_u64(&bn, &k, 0) + 1));
            let mut bg = obj_nested(&st, "buy_gift_info");
            bg.insert(k.clone(), PlayerJson::from(obj_u64(&bg, &k, 0) + 1));
            st.insert("buy_num".into(), PlayerJson::Object(bn));
            st.insert("buy_gift_info".into(), PlayerJson::Object(bg));
            set_sub_obj(p, "clean_battle_boss", st);
            let cb = if effective_is_tm {
                "tmCrossGuildClanBattleBoss.buy"
            } else {
                "CrossGuildClanBattleBoss.buy"
            };
            out.module_pushes.push(
                S2cEnvelope::push(
                    cb,
                    vmap!("id" => target_id as i32, "exp" => gold_equiv, "voucher_num" => 0),
                )
                .with_time(now_i64),
            );
        }
        20 => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(91, 0, 50), (2, 0, gold_equiv)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            let mut st = get_sub_obj(p, "act_secret_edict");
            let mut gi = obj_nested(&st, "gift_info");
            let k = target_id.to_string();
            gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
            st.insert("gift_info".into(), PlayerJson::Object(gi));
            st.insert(
                "gift_buy_count".into(),
                PlayerJson::from(obj_u64(&st, "gift_buy_count", 0) + 1),
            );
            set_sub_obj(p, "act_secret_edict", st);
            out.module_pushes
                .push(push_normal("activitySecretEdict.pushNormalPay", target_id));
        }
        21 => {
            let (d, hids, push, rw) =
                fulfill_eight_years_charge(p, target_id, gold_equiv, effective_is_tm, now_ts)?;
            out.delta.merge(d);
            out.summoned_hids.extend(hids);
            out.granted_triplets.extend_from_slice(rw);
            out.module_pushes.push(push);
        }
        22 => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(2, 0, gold_equiv), (4, 16_012, 3)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            let mut st = get_sub_obj(p, "act_dream");
            let cur = obj_u64(&st, "curReward", 1).max(1);
            st.insert("curReward".into(), PlayerJson::from(cur + 1));
            set_sub_obj(p, "act_dream", st);
            out.module_pushes
                .push(push_normal("activityDream.update", target_id));
        }
        23 => {
            if target_id == 30 {
                out.unlocked_tm_high_fund = true;
                p.grant_currency(CurrencyType::Gold, gold_equiv, now_ts);
                out.granted_triplets.push((2, 0, gold_equiv));
            } else {
                out.paid_tm_trader_gift = Some(target_id);
                let rw = if !params.row_triplets.is_empty() {
                    params.row_triplets.clone()
                } else {
                    vec![(2, 0, gold_equiv)]
                };
                out.apply_rw(p, &rw, now_ts)?;
            }
            out.module_pushes
                .push(push_normal("timeMachine.pushNormalPay", target_id));
        }
        24 => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(101, 0, 50), (2, 0, gold_equiv)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            let mut st = get_sub_obj(p, "act_counsellor_xilian");
            let charge_vnd = p.gold_recharge_accum_all.saturating_mul(400);
            st.insert("charge_num".into(), PlayerJson::from(charge_vnd));
            let cb = if target_id == 50 {
                st.insert("fund_high".into(), PlayerJson::Bool(true));
                "activityCounsellorXiLian.activityFundPay"
            } else {
                let mut gl = obj_nested(&st, "gift_list");
                let k = target_id.to_string();
                gl.insert(k.clone(), PlayerJson::from(obj_u64(&gl, &k, 0) + 1));
                st.insert("gift_list".into(), PlayerJson::Object(gl));
                "activityCounsellorXiLian.pushNormalPay"
            };
            set_sub_obj(p, "act_counsellor_xilian", st);
            out.module_pushes.push(
                S2cEnvelope::push(
                    cb,
                    vmap!(
                        "id" => target_id as i32,
                        "vipExp" => gold_equiv,
                        "charge_num" => u64_to_amf3(charge_vnd),
                        "voucherNum" => 0,
                    ),
                )
                .with_time(now_i64),
            );
        }
        26 => {
            let db_rw = tm_ploy_gift_rewards(target_id);
            let rw = if !db_rw.is_empty() {
                db_rw.to_vec()
            } else if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(2, 0, gold_equiv)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            let mut buy_info = p
                .va_config
                .get("tm_ploy_gift_buy_info")
                .and_then(PlayerJson::as_object)
                .cloned()
                .unwrap_or_default();
            let k = target_id.to_string();
            let prev = buy_info.get(&k).and_then(PlayerJson::as_i64).unwrap_or(0);
            buy_info.insert(k, PlayerJson::from((prev + 1) as u64));
            p.va_config
                .insert("tm_ploy_gift_buy_info".into(), PlayerJson::Object(buy_info));
            out.module_pushes
                .push(push_normal("re.TMPloyGift.pushNormalPay", target_id));
        }
        28 => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(102, 0, 50), (2, 0, gold_equiv)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            let mut st = get_sub_obj(p, "act_nine_years");
            let mut gi = obj_nested(&st, "gift_info");
            let k = target_id.to_string();
            gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
            st.insert("gift_info".into(), PlayerJson::Object(gi));
            apply_nine_years_unlock(&mut st, target_id);
            set_sub_obj(p, "act_nine_years", st);
            out.module_pushes
                .push(push_normal("activity9Years.pushNormalPay", target_id));
        }
        29 => {
            let pass_id = target_id.max(1);
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(2, 0, gold_equiv), (4, 16_012, 5)]
            };
            let (d, hids, push) = fulfill_battle_pass_charge(p, pass_id, &rw, gold_equiv, now_ts)?;
            out.delta.merge(d);
            out.summoned_hids.extend(hids);
            out.granted_triplets.extend_from_slice(&rw);
            out.module_pushes.push(push);
        }
        30 => {
            let day = target_id.clamp(1, 7);
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(2, 0, gold_equiv), (4, 16_012, 3)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            let mut st = get_sub_obj(p, "act_all_server_gift");
            let mut buy = obj_nested(&st, "buy");
            let mut all_num = obj_nested(&st, "all_buy_num");
            let dk = day.to_string();
            buy.insert(dk.clone(), PlayerJson::from(obj_u64(&buy, &dk, 0) + 1));
            all_num.insert(dk.clone(), PlayerJson::from(obj_u64(&all_num, &dk, 10) + 1));
            st.insert("buy".into(), PlayerJson::Object(buy));
            st.insert("all_buy_num".into(), PlayerJson::Object(all_num.clone()));
            set_sub_obj(p, "act_all_server_gift", st);
            let all_amf = Value::map((1..=7u32).map(|d| {
                let k = d.to_string();
                (k.clone(), Value::Int(obj_u64(&all_num, &k, 10) as i32))
            }));
            out.module_pushes.push(
                S2cEnvelope::push(
                    "re.activityAllServerGift.buyGift",
                    vmap!(
                        "day" => day as i32,
                        "vip_exp" => gold_equiv,
                        "all_buy_num" => all_amf,
                        "voucher" => 0,
                    ),
                )
                .with_time(now_i64),
            );
        }
        32 => {
            let (d, hids, push) = fulfill_halidom_card_charge(p, gold_equiv, now_ts)?;
            out.delta.merge(d);
            out.summoned_hids.extend(hids);
            out.granted_triplets.extend_from_slice(HALIDOM_CARD_REWARD);
            out.module_pushes.push(push);
        }
        33 => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(4, 19_207, 5), (2, 0, gold_equiv)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            out.top_animal_pay = Some((target_id, gold_equiv));
            out.module_pushes.push(
                S2cEnvelope::push(
                    "activityTopAnimalRecruit.pushNormalPay",
                    vmap!(
                        "exp" => gold_equiv,
                        "index" => target_id as i32,
                        "rechargeNum" => p.gold_recharge_accum_all,
                        "reward" => triplets_to_amf3(&rw),
                        "voucherNum" => 0,
                    ),
                )
                .with_time(now_i64),
            );
        }
        34 => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(2, 0, gold_equiv), (4, 19_207, 3)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            let mut st = get_sub_obj(p, "act_top_animal_recharge");
            let mut rech = obj_nested(&st, "recharge");
            let k = target_id.to_string();
            rech.insert(k.clone(), PlayerJson::from(obj_u64(&rech, &k, 0) + 1));
            st.insert("recharge".into(), PlayerJson::Object(rech));
            set_sub_obj(p, "act_top_animal_recharge", st);
            out.module_pushes
                .push(push_normal("activityTopAnimalRecharge.update", target_id));
        }
        6 => {
            let fund_type = target_id.clamp(1, 4);
            let push =
                fulfill_multiple_funds_charge(p, fund_type, 1, gold_equiv, effective_is_tm, now_ts);
            out.granted_triplets.push((2, 0, gold_equiv));
            out.module_pushes.push(push);
        }
        35..=42 => {
            match params.buy_type {
                36 => {
                    let (cfg_idx, rech_idx) = if target_id >= 10 {
                        ((target_id / 10).max(1), (target_id % 10).max(1))
                    } else {
                        (1, target_id.max(1))
                    };
                    let mut st = get_sub_obj(p, "act_time_limit_gift");
                    let mut slots = obj_nested(&st, "slots");
                    let sk = format!("{cfg_idx}_{rech_idx}");
                    let mut slot = obj_nested(&slots, &sk);
                    slot.insert("recharge_time".into(), PlayerJson::from(now_ts));
                    slot.insert(
                        "recv_over_time".into(),
                        PlayerJson::from(now_ts.saturating_add(7 * 86_400)),
                    );
                    slots.insert(sk, PlayerJson::Object(slot));
                    st.insert("slots".into(), PlayerJson::Object(slots));
                    set_sub_obj(p, "act_time_limit_gift", st);
                }
                37 => {
                    let mut rf = get_sub_obj(p, "recharge_fund");
                    let mut vb = obj_nested(&rf, "va_buy");
                    let k = target_id.to_string();
                    vb.insert(k.clone(), PlayerJson::from(obj_u64(&vb, &k, 0) + 1));
                    rf.insert("va_buy".into(), PlayerJson::Object(vb));
                    set_sub_obj(p, "recharge_fund", rf);
                }
                38 => {
                    let mut st = get_sub_obj(p, "act_recharge_customize");
                    let mut gi = obj_nested(&st, "get_info");
                    let k = target_id.to_string();
                    gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
                    st.insert("get_info".into(), PlayerJson::Object(gi));
                    set_sub_obj(p, "act_recharge_customize", st);
                }
                39 => {
                    let mut st = get_sub_obj(p, "time_limit_recharge");
                    let mut gi = obj_nested(&st, "get_info");
                    let k = target_id.to_string();
                    gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
                    st.insert("get_info".into(), PlayerJson::Object(gi));
                    set_sub_obj(p, "time_limit_recharge", st);
                }
                40 => {
                    let mut st = get_sub_obj(p, "act_recharge_gift_draw");
                    let mut gl = obj_nested(&st, "gift_list");
                    let mut dg = obj_nested(&st, "digit");
                    let k = target_id.to_string();
                    gl.insert(k.clone(), PlayerJson::from(2u32));
                    dg.entry(k)
                        .or_insert_with(|| PlayerJson::from(format!("{:04}", 1000 + target_id)));
                    st.insert("gift_list".into(), PlayerJson::Object(gl));
                    st.insert("digit".into(), PlayerJson::Object(dg));
                    set_sub_obj(p, "act_recharge_gift_draw", st);
                }
                _ => {}
            }
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(2, 0, gold_equiv)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            out.show_gain_popup = true;
        }
        _ => {
            let rw = if !params.row_triplets.is_empty() {
                params.row_triplets.clone()
            } else {
                vec![(2, 0, gold_equiv)]
            };
            out.apply_rw(p, &rw, now_ts)?;
            out.show_gain_popup = true;
        }
    }
    Ok(())
}
