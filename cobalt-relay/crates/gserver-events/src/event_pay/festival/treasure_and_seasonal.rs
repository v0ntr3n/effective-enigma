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
        "activityHeroesTreasure.openTreasureChestByGold" | "activityHeroesTreasure.openTreasureChestByKey" => {
            let loc = req.args.get(1).or_else(|| req.args.first()).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_heroes_treasure");
                    let mut prizes = obj_nested(&st, "prize_info");
                    let k = loc.to_string();
                    if prizes.contains_key(&k) {
                        return Err(PlayerError::InvalidParameter("already_opened".into()));
                    }
                    let is_ult = prizes.len() >= 8;
                    prizes.insert(k, PlayerJson::from(1u32));
                    st.insert("prize_info".into(), PlayerJson::Object(prizes));
                    if m == "activityHeroesTreasure.openTreasureChestByGold" {
                        st.insert("buy_num".into(), PlayerJson::from(obj_u64(&st, "buy_num", 0).saturating_add(1)));
                    }
                    set_sub_obj(p, "act_heroes_treasure", st);
                    Ok((grant_triplets(p, &[(2, 0, 150), (4, 16_012, 1)], now_ts)?.0, is_ult))
                },
                |_, is_ult| {
                    vmap!(
                        "location" => loc as i32,
                        "info" => Value::dense_array(vec![Value::Int(2), Value::Int(0), Value::Int(150)]),
                        "is_ultimate" => is_ult,
                    )
                },
            )
        }

        "activityHeroesTreasure.quickOpenTreasureChest" => ctx.mutate_sync(
            |p| {
                let mut st = get_sub_obj(p, "act_heroes_treasure");
                let mut prizes = obj_nested(&st, "prize_info");
                let mut opened = Vec::new();
                for loc in 1..=16u32 {
                    if opened.len() >= 3 {
                        break;
                    }
                    if let std::collections::btree_map::Entry::Vacant(e) = prizes.entry(loc.to_string()) {
                        e.insert(PlayerJson::from(1u32));
                        opened.push(loc);
                    }
                }
                if opened.is_empty() {
                    return Err(PlayerError::InvalidParameter("layer_already_cleared".into()));
                }
                st.insert("prize_info".into(), PlayerJson::Object(prizes));
                st.insert("buy_num".into(), PlayerJson::from(obj_u64(&st, "buy_num", 0).saturating_add(opened.len() as u64)));
                set_sub_obj(p, "act_heroes_treasure", st);
                let (d, _) = grant_triplets(p, &[(2, 0, (150 * opened.len()) as u64)], now_ts)?;
                Ok((d, opened))
            },
            |_, opened| {
                Value::dense_array(
                    opened
                        .into_iter()
                        .map(|loc| {
                            vmap!(
                                "location" => loc as i32,
                                "info" => Value::dense_array(vec![Value::Int(2), Value::Int(0), Value::Int(150)]),
                                "is_ultimate" => false,
                            )
                        })
                        .collect(),
                )
            },
        ),

        "activityPowerWheel.buyToken" => {
            let count = req.args.first().and_then(Value::as_i64).unwrap_or(1).clamp(1, 100) as u64;
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_power_wheel");
                st.insert("tokens_bought".into(), PlayerJson::from(obj_u64(&st, "tokens_bought", 0).saturating_add(count)));
                set_sub_obj(p, "act_power_wheel", st);
                Ok(Value::String("ok".into()))
            })
        }

        "activityPowerWheel.singleWheel" | "activityPowerWheel.multiWheel" => {
            let wheel_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).clamp(1, 2) as u32;
            let spins: u64 = if m == "activityPowerWheel.multiWheel" { 10 } else { 1 };
            ctx.mutate_sync(
                |p| {
                    let today = gserver_player::utc7_day_index(now_ts);
                    let mut st = get_sub_obj(p, "act_power_wheel");
                    if obj_u64(&st, "day_bucket", u64::MAX) != today {
                        st.insert("day_bucket".into(), PlayerJson::from(today));
                        st.insert("integral_today".into(), PlayerJson::from(0u32));
                        st.insert("va_box".into(), PlayerJson::empty_object());
                    }
                    for k in ["integral_total", "integral_today"] {
                        st.insert(k.into(), PlayerJson::from(obj_u64(&st, k, 0).saturating_add(10 * spins)));
                    }
                    let mut va_num = obj_nested(&st, "va_num");
                    let wk = wheel_id.to_string();
                    va_num.insert(wk.clone(), PlayerJson::from(obj_u64(&va_num, &wk, 0).saturating_add(spins)));
                    st.insert("va_num".into(), PlayerJson::Object(va_num));
                    if spins == 1 {
                        let mut va_free = obj_nested(&st, "va_free_num");
                        let fn_cur = obj_u64(&va_free, &wk, 1);
                        if fn_cur > 0 {
                            va_free.insert(wk, PlayerJson::from(fn_cur - 1));
                            st.insert("va_free_num".into(), PlayerJson::Object(va_free));
                        }
                    }
                    set_sub_obj(p, "act_power_wheel", st);
                    Ok((grant_triplets(p, &[(2, 0, 100 * spins)], now_ts)?.0, ()))
                },
                |_, ()| vmap!("id" => 0, "gold" => 0, "reward" => triplets_to_amf3(&[(2, 0, 100 * spins)])),
            )
        }

        "activitySecretEdict.sign"
        | "activitySecretEdict.supSign"
        | "activitySecretEdict.continueRecvSignReawrd"
        | "activitySecretEdict.recvEdictReward"
        | "activitySecretEdict.oneKeyRecvEdictReward"
        | "activitySecretEdict.recvGiftReward"
        | "activitySecretEdict.oneKeyRecvGiftReawrd"
        | "activitySecretEdict.recvTaskReward"
        | "activitySecretEdict.useVoucher" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let arg1 = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let bucket = match m {
                "activitySecretEdict.sign" | "activitySecretEdict.supSign" | "activitySecretEdict.continueRecvSignReawrd" => "sign_info",
                "activitySecretEdict.recvEdictReward" | "activitySecretEdict.oneKeyRecvEdictReward" => "edict_info",
                "activitySecretEdict.recvTaskReward" => "task_info",
                "activitySecretEdict.useVoucher" => "gift_info",
                _ => "gift_recv_reward",
            };
            ctx.mutate_sync_ok(|p| {
                let mut delta = gserver_player::BagDelta::new();
                let mut st = get_sub_obj(p, "act_secret_edict");
                let mut sub = obj_nested(&st, bucket);
                let k = rid.to_string();
                match m {
                    "activitySecretEdict.sign" | "activitySecretEdict.supSign" => {
                        let mut cell = obj_nested(&sub, &k);
                        if obj_bool(&cell, "sign", false) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        cell.insert("sign".into(), PlayerJson::Bool(true));
                        cell.entry("rare".into()).or_insert(PlayerJson::Bool(false));
                        sub.insert(k, PlayerJson::Object(cell));
                    }
                    "activitySecretEdict.continueRecvSignReawrd" => {
                        let mut cell = obj_nested(&sub, &k);
                        if obj_bool(&cell, "rare", false) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        cell.entry("sign".into()).or_insert(PlayerJson::Bool(true));
                        cell.insert("rare".into(), PlayerJson::Bool(true));
                        sub.insert(k, PlayerJson::Object(cell));
                    }
                    "activitySecretEdict.recvEdictReward" => {
                        let gi = obj_nested(&st, "gift_info");
                        let has_rare = obj_u64(&gi, "2", 0) > 0;
                        let has_super = obj_u64(&gi, "3", 0) > 0;
                        let mut cell = obj_nested(&sub, &k);
                        let tier = match arg1 { 2 => "rare", 3 => "super", _ => "normal" };
                        if (tier == "rare" && !has_rare) || (tier == "super" && !has_super) {
                            return Err(PlayerError::InvalidParameter("edict_not_unlocked".into()));
                        }
                        if obj_bool(&cell, tier, false) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        cell.insert(tier.into(), PlayerJson::Bool(true));
                        cell.entry("normal".into()).or_insert(PlayerJson::Bool(false));
                        cell.entry("rare".into()).or_insert(PlayerJson::Bool(false));
                        sub.insert(k, PlayerJson::Object(cell));
                    }
                    "activitySecretEdict.oneKeyRecvEdictReward" => {
                        let gi = obj_nested(&st, "gift_info");
                        let has_rare = obj_u64(&gi, "2", 0) > 0;
                        let has_super = obj_u64(&gi, "3", 0) > 0;
                        let mut any = false;
                        for pid in 1..=15u32 {
                            let pk = pid.to_string();
                            let mut cell = obj_nested(&sub, &pk);
                            cell.entry("normal".into()).or_insert(PlayerJson::Bool(false));
                            cell.entry("rare".into()).or_insert(PlayerJson::Bool(false));
                            cell.entry("super".into()).or_insert(PlayerJson::Bool(false));
                            if !obj_bool(&cell, "normal", false) {
                                cell.insert("normal".into(), PlayerJson::Bool(true));
                                any = true;
                            }
                            if has_rare && !obj_bool(&cell, "rare", false) {
                                cell.insert("rare".into(), PlayerJson::Bool(true));
                                any = true;
                            }
                            if has_super && !obj_bool(&cell, "super", false) {
                                cell.insert("super".into(), PlayerJson::Bool(true));
                                any = true;
                            }
                            sub.insert(pk, PlayerJson::Object(cell));
                        }
                        if !any {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                    }
                    "activitySecretEdict.recvTaskReward" => {
                        let today = gserver_player::utc7_day_index(now_ts);
                        if obj_u64(&st, "task_day_bucket", u64::MAX) != today {
                            sub.clear();
                            st.insert("task_day_bucket".into(), PlayerJson::from(today));
                        }
                        let mut cell = obj_nested(&sub, &k);
                        if obj_u64(&cell, "status", 0) >= 3 {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        let (goal, pts) = crate::gameplay_dispatch::SECRET_EDICT_TASKS
                            .iter()
                            .find(|&&(id, _, _)| id == rid)
                            .map_or((1, 50), |&(_, g, s)| (g, s));
                        let cur_rate = obj_u64(&cell, "rate", 0).max(u64::from(goal));
                        cell.insert("rate".into(), PlayerJson::from(cur_rate));
                        cell.insert("status".into(), PlayerJson::from(3u32));
                        sub.insert(k, PlayerJson::Object(cell));
                        st.insert(
                            "score".into(),
                            PlayerJson::from(obj_u64(&st, "score", 0).saturating_add(pts)),
                        );
                    }
                    "activitySecretEdict.useVoucher" => {
                        if obj_u64(&sub, &k, 0) > 0 {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        delta.merge(try_consume_any_voucher_ticket(
                            p,
                            &[19_901, 19_902],
                            now_ts,
                        )?);
                        sub.insert(k, PlayerJson::from(1u32));
                        st.insert("gift_buy_count".into(), PlayerJson::from(obj_u64(&st, "gift_buy_count", 0).saturating_add(1)));
                    }
                    "activitySecretEdict.oneKeyRecvGiftReawrd" => {
                        let mut any = false;
                        for gid in 1..=3u32 {
                            let gk = gid.to_string();
                            if !obj_bool(&sub, &gk, false) && obj_u64(&sub, &gk, 0) == 0 {
                                sub.insert(gk, PlayerJson::Bool(true));
                                any = true;
                            }
                        }
                        if !any {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                    }
                    _ => {
                        if obj_bool(&sub, &k, false) || obj_u64(&sub, &k, 0) > 0 {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        sub.insert(k, PlayerJson::Bool(true));
                    }
                }
                st.insert(bucket.into(), PlayerJson::Object(sub));
                st.insert("score".into(), PlayerJson::from(obj_u64(&st, "score", 0).saturating_add(20)));
                set_sub_obj(p, "act_secret_edict", st);
                delta.merge(grant_triplets(p, &[(2, 0, 150), (1, 0, 100_000)], now_ts)?.0);
                Ok(delta)
            })
        }

        "activityFestivalFireworks.exchangeFireworks"
        | "activityFestivalFireworks.setFireworks"
        | "activityFestivalFireworks.receiveFireworksReward"
        | "activityFestivalFireworks.seekFireworks" => {
            let id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let count = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).clamp(1, 50) as u64;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_festival_fireworks");
                    let k = id.to_string();
                    match m {
                        "activityFestivalFireworks.exchangeFireworks" => {
                            let mut ex = obj_nested(&st, "exchange");
                            ex.insert(k.clone(), PlayerJson::from(obj_u64(&ex, &k, 0).saturating_add(count)));
                            st.insert("exchange".into(), PlayerJson::Object(ex));
                        }
                        "activityFestivalFireworks.setFireworks" => {
                            let mut sl = obj_nested(&st, "set_log");
                            sl.insert(k.clone(), PlayerJson::from(obj_u64(&sl, &k, 0).saturating_add(count)));
                            st.insert("set_log".into(), PlayerJson::Object(sl));
                        }
                        "activityFestivalFireworks.receiveFireworksReward" => {
                            st.insert("recv_times".into(), PlayerJson::from(obj_u64(&st, "recv_times", 0).saturating_add(1)));
                            st.insert("unrecv".into(), PlayerJson::empty_object());
                        }
                        _ => {}
                    }
                    set_sub_obj(p, "act_festival_fireworks", st);
                    Ok((grant_triplets(p, &[(2, 0, 100), (1, 0, 50_000)], now_ts)?.0, ()))
                },
                |_, ()| {
                    if m == "activityFestivalFireworks.setFireworks" {
                        vmap!("reward" => triplets_to_amf3(&[(2, 0, 100)]))
                    } else {
                        Value::String("ok".into())
                    }
                },
            )
        }

        "activityFestivalValentine.singleBuy" | "activityFestivalValentine.multiBuy" => {
            let draws: u64 = if m == "activityFestivalValentine.multiBuy" { 10 } else { 1 };
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_festival_valentine");
                    let new_pt = obj_u64(&st, "point", 0).saturating_add(10 * draws);
                    st.insert("point".into(), PlayerJson::from(new_pt));
                    set_sub_obj(p, "act_festival_valentine", st);
                    Ok((grant_triplets(p, &[(2, 0, 100 * draws)], now_ts)?.0, new_pt))
                },
                |_, pt| {
                    let reward_ids: Vec<Value> = (0..draws)
                        .map(|i| Value::Int(((pt + i) % 8) as i32))
                        .collect();
                    vmap!(
                        "love_num" => u64_to_amf3(pt),
                        "love_num_total" => u64_to_amf3(pt),
                        "crit_num" => 1,
                        "reward_id" => Value::dense_array(reward_ids),
                        "point" => u64_to_amf3(pt),
                        "reward" => triplets_to_amf3(&[(2, 0, 100 * draws)]),
                    )
                },
            )
        }

        "festivalYuanXiao.make" | "festivalYuanXiao.buy" | "festivalYuanXiao.receiveBox" | "festivalYuanXiao.receiveRecharge" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(0) as u32;
            let count = req.args.get(2).or_else(|| req.args.get(1)).and_then(Value::as_i64).unwrap_or(1).clamp(1, 50) as u64;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_festival_yuanxiao");
                let k = rid.to_string();
                match m {
                    "festivalYuanXiao.make" => {
                        st.insert("point".into(), PlayerJson::from(obj_u64(&st, "point", 0).saturating_add(10 * count)));
                    }
                    "festivalYuanXiao.buy" => {
                        let mut vb = obj_nested(&st, "va_buy");
                        vb.insert(k.clone(), PlayerJson::from(obj_u64(&vb, &k, 0).saturating_add(count)));
                        st.insert("va_buy".into(), PlayerJson::Object(vb));
                    }
                    "festivalYuanXiao.receiveBox" => {
                        let mut vx = obj_nested(&st, "va_box");
                        if vx.contains_key(&k) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        vx.insert(k, PlayerJson::from(rid));
                        st.insert("va_box".into(), PlayerJson::Object(vx));
                    }
                    _ => {
                        let mut vr = obj_nested(&st, "va_receive");
                        let cap = obj_u64(&obj_nested(&st, "va_recharge"), &k, 0).max(1);
                        let cur = obj_u64(&vr, &k, 0);
                        if cur >= cap {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        vr.insert(k, PlayerJson::from(cur.saturating_add(1)));
                        st.insert("va_receive".into(), PlayerJson::Object(vr));
                    }
                }
                set_sub_obj(p, "act_festival_yuanxiao", st);
                Ok(grant_triplets(p, &[(2, 0, 150), (1, 0, 50_000)], now_ts)?.0)
            })
        }

        "activityJigsaw.giveLove" | "activityJigsaw.openLetter" | "activityJigsaw.recieveReward" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            const JIGSAW_RW: &[Triplet] = &[(2, 0, 150), (1, 0, 50_000)];
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_jigsaw");
                    match m {
                        "activityJigsaw.giveLove" => {
                            st.insert("love".into(), PlayerJson::from(obj_u64(&st, "love", 0).saturating_add(1)));
                            st.insert("love_time".into(), PlayerJson::from(now_ts));
                        }
                        "activityJigsaw.openLetter" => {
                            if obj_u64(&st, "lettreId", 0) > 0 {
                                return Err(PlayerError::InvalidParameter("already_claimed".into()));
                            }
                            st.insert("lettreId".into(), PlayerJson::from(rid));
                        }
                        _ => {
                            let mut recv = obj_nested(&st, "received");
                            let k = rid.to_string();
                            if recv.contains_key(&k) {
                                return Err(PlayerError::InvalidParameter("already_claimed".into()));
                            }
                            recv.insert(k, PlayerJson::from(1u32));
                            st.insert("received".into(), PlayerJson::Object(recv));
                        }
                    }
                    set_sub_obj(p, "act_jigsaw", st);
                    Ok((grant_triplets(p, JIGSAW_RW, now_ts)?.0, ()))
                },
                |_, ()| match m {
                    "activityJigsaw.openLetter" => Value::Int(rid as i32),
                    "activityJigsaw.recieveReward" => triplets_to_amf3(JIGSAW_RW),
                    _ => Value::String("ok".into()),
                },
            )
        }

        "activityRareTreasure.exchangeByDailyScore" => ctx.mutate_sync_ok(|p| {
            let today = gserver_player::utc7_day_index(now_ts);
            let mut st = get_sub_obj(p, "act_rare_treasure");
            let prev_pos = if obj_u64(&st, "daily_score_day", u64::MAX) == today {
                obj_u64(&st, "daily_score_pos", 0)
            } else {
                0
            };
            let pos = prev_pos.saturating_add(1);
            let coin = obj_u64(&st, "coin", 0).saturating_add(1);
            st.insert("daily_score_day".into(), PlayerJson::from(today));
            st.insert("daily_score_pos".into(), PlayerJson::from(pos));
            st.insert("coin".into(), PlayerJson::from(coin));
            set_sub_obj(p, "act_rare_treasure", st);
            Ok(grant_triplets(p, &[(2, 0, 100)], now_ts)?.0)
        }),

        "activityRareTreasure.generatePool" | "activityRareTreasure.reset" => ctx.mutate_quiet(|p| {
            let mut st = get_sub_obj(p, "act_rare_treasure");
            if m == "activityRareTreasure.generatePool" {
                st.insert("pool_generate".into(), PlayerJson::from(1u32));
            } else {
                st.insert("reset_count".into(), PlayerJson::from(obj_u64(&st, "reset_count", 0).saturating_add(1)));
                st.insert("pool_generate".into(), PlayerJson::from(0u32));
                st.insert("pool".into(), PlayerJson::empty_object());
                st.insert("received".into(), PlayerJson::empty_object());
            }
            set_sub_obj(p, "act_rare_treasure", st);
            Ok(Value::String("ok".into()))
        }),
        _ => None,
    }
}
