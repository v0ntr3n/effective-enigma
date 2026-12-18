use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let _ = (uid, is_tm, now_ts);
    match m {
        "activityActiveTaskShop.useVoucher" => {
            let gid = match parse_optional_positive_u32(arg_val(req, 0), "invalid_gift_id") {
                Ok(opt) => opt.unwrap_or(2),
                Err(code) => return rpc_err(code),
            };
            if !(2..=5).contains(&gid) {
                return rpc_err("invalid_gift_id");
            }
            let &(_, _, vip_exp, _, rw) =
                lookup_active_task_shop_gift(gid).unwrap_or(&ACTIVE_TASK_SHOP_GIFTS[1]);
            mutate_voucher(ctx, &[19_901, 19_902], vip_exp, |p| {
                fulfill_active_task_shop_gift(p, gid, rw, vip_exp, is_tm, now_ts)
            })
        }

        "activityBattlePass.recvReward" => {
            let id = match parse_optional_positive_u32(req.args.first(), "invalid_reward_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=100).contains(&id) {
                return rpc_err("invalid_reward_id");
            }
            ctx.mutate_sync_ok(|p| {
                let mut bp = get_sub_obj(p, "battle_pass");
                let (pass_id, pass_score) =
                    (obj_u64(&bp, "pass_id", 0), obj_u64(&bp, "pass_score", 500));
                if pass_score < u64::from(id) * 100 {
                    return Err(PlayerError::InvalidParameter("not enough".into()));
                }
                let mut pi = obj_nested(&bp, "pass_info");
                let k = id.to_string();
                let mut cell = obj_nested(&pi, &k);
                let (normal_done, high_done) = (
                    obj_bool(&cell, "normal", false),
                    obj_bool(&cell, "high", false),
                );
                if normal_done && (pass_id == 0 || high_done) {
                    return Err(PlayerError::InvalidParameter("have received".into()));
                }
                let mut rw = Vec::new();
                if !normal_done {
                    cell.insert("normal".into(), PlayerJson::Bool(true));
                    rw.push(match id {
                        1 => (2, 0, 100),
                        2 => (4, 22_102, 2),
                        3 => (4, 16_012, 2),
                        4 => (2, 0, 200),
                        _ => (4, 28_002, 2),
                    });
                }
                if pass_id > 0 && !high_done {
                    cell.insert("high".into(), PlayerJson::Bool(true));
                    rw.push((2, 0, 300));
                }
                pi.insert(k, PlayerJson::Object(cell));
                bp.insert("pass_info".into(), PlayerJson::Object(pi));
                set_sub_obj(p, "battle_pass", bp);
                Ok(grant_triplets(p, &rw, now_ts)?.0)
            })
        }

        "activityBattlePass.useVoucher" => {
            let prod_id = match parse_optional_positive_u32(req.args.first(), "invalid_product_id")
            {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            mutate_voucher(ctx, &[19_901, 19_902], 600, |p| {
                fulfill_battle_pass_charge(p, prod_id, &[(2, 0, 600), (4, 16_012, 5)], 600, now_ts)
            })
        }

        "crossGuildWar.useVoucher" => {
            let buy_id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_buy_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=3).contains(&buy_id) {
                return rpc_err("invalid_buy_id");
            }
            let fallback = if is_tm {
                &TM_RECHARGE_CURRENT_ROWS[0]
            } else {
                &RECHARGE_CURRENT_ROWS[0]
            };
            let &(prod_id, vip_exp, rw) =
                lookup_recharge_current_row(buy_id, is_tm).unwrap_or(fallback);
            mutate_voucher(ctx, &[19_901, 19_902], vip_exp, |p| {
                fulfill_cross_guild_war_charge(p, prod_id, rw, vip_exp, is_tm, now_ts)
            })
        }

        "activityLimit.addNum" => {
            let tid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let add = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u64;
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_limit");
                let mut prog = obj_nested(&st, "progress");
                let k = tid.to_string();
                prog.insert(
                    k.clone(),
                    PlayerJson::from(obj_u64(&prog, &k, 0).saturating_add(add)),
                );
                st.insert("progress".into(), PlayerJson::Object(prog));
                set_sub_obj(p, "act_limit", st);
                Ok(Value::String("ok".into()))
            })
        }

        "friend.requestFriend"
        | "friend.applyFriend"
        | "friend.requestFriendByName"
        | "friend.addFriend"
        | "friend.loveFriend"
        | "friend.delFriend"
        | "friend.refuseFriend"
        | "friend.addBlack"
        | "friend.blackFriend"
        | "friend.delBlack"
        | "friend.sendMsg" => {
            let target_uid = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as u64;
            if target_uid > 0 {
                let is_add = matches!(
                    m,
                    "friend.addFriend"
                        | "friend.requestFriend"
                        | "friend.applyFriend"
                        | "friend.loveFriend"
                );
                let is_del = matches!(
                    m,
                    "friend.delFriend" | "friend.addBlack" | "friend.blackFriend"
                );
                if is_add || is_del {
                    let target_key = target_uid.to_string();
                    let needs_write = ctx.store.get_player(uid).is_some_and(|p| {
                        let has = nested_ref(sub_obj_ref(p, "friends_state"), "friends")
                            .contains_key(&target_key);
                        if is_add {
                            !has
                        } else {
                            has
                        }
                    });
                    if needs_write {
                        let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                            with_sub_obj_mut(p, "friends_state", |fobj| {
                                let entry = fobj
                                    .entry("friends".into())
                                    .or_insert_with(PlayerJson::empty_object);
                                if entry.as_object().is_none() {
                                    *entry = PlayerJson::empty_object();
                                }
                                let list = entry.as_object_mut().expect("object");
                                if is_add {
                                    list.insert(target_key, PlayerJson::from(1u32));
                                } else {
                                    list.remove(&target_key);
                                }
                            });
                            Ok(())
                        });
                    }
                }
            }
            if matches!(m, "friend.addFriend" | "friend.sendMsg") {
                rpc_ok(vmap!("ret" => "ok"))
            } else {
                rpc_ok_str()
            }
        }

        "friendEnergy.presentEnergy" | "friendEnergy.presentEnergyForList" => {
            rpc_ok(vmap!("ret" => "ok"))
        }

        "friendEnergy.receiveEnergy" => ctx.mutate_sync_user(
            |p| {
                let day = gserver_player::utc7_day_index(now_ts);
                let mut st = get_sub_obj(p, "friend_energy");
                let cur = if obj_u64(&st, "day", 0) == day {
                    obj_u64(&st, "recv_count", 0)
                } else {
                    0
                };
                if cur >= 10 {
                    return Err(PlayerError::InvalidParameter("daily_limit_reached".into()));
                }
                st.insert("day".into(), PlayerJson::from(day));
                st.insert("recv_count".into(), PlayerJson::from(cur + 1));
                set_sub_obj(p, "friend_energy", st);
                p.grant_currency(CurrencyType::Energy, 10, now_ts);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),

        "friendEnergy.oneKeyReceiveAndPresent" => ctx.mutate_sync_user(
            |p| {
                let day = gserver_player::utc7_day_index(now_ts);
                let mut st = get_sub_obj(p, "friend_energy");
                let cur = if obj_u64(&st, "day", 0) == day {
                    obj_u64(&st, "recv_count", 0)
                } else {
                    0
                };
                if cur >= 10 {
                    return Err(PlayerError::InvalidParameter("daily_limit_reached".into()));
                }
                st.insert("day".into(), PlayerJson::from(day));
                st.insert("recv_count".into(), PlayerJson::from(cur + 1));
                set_sub_obj(p, "friend_energy", st);
                p.grant_currency(CurrencyType::Energy, 10, now_ts);
                Ok(())
            },
            |_, ()| Value::empty_array(),
        ),

        "juBaoPen.recieveReward" => {
            let rtype = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let day = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "ju_bao_pen");
                let mut vr = obj_nested(&st, "va_reward");
                let tk = rtype.to_string();
                let mut arr = vr
                    .get(&tk)
                    .and_then(PlayerJson::as_array)
                    .map(<[PlayerJson]>::to_vec)
                    .unwrap_or_default();
                if arr.iter().any(|x| x.as_u64() == Some(u64::from(day))) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                arr.push(PlayerJson::from(day));
                vr.insert(tk, PlayerJson::Array(arr));
                st.insert("va_reward".into(), PlayerJson::Object(vr));
                set_sub_obj(p, "ju_bao_pen", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "timeLimitRecharge.recieveReward" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "time_limit_recharge");
                let mut ri = obj_nested(&st, "recieve_info");
                let k = rid.to_string();
                if obj_u64(&ri, &k, 0) > 0 {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                ri.insert(k.clone(), PlayerJson::from(1u32));
                st.insert("recieve_info".into(), PlayerJson::Object(ri));
                set_sub_obj(p, "time_limit_recharge", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "activityRechargeCustomize.chooseRewardGift" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let sel_val = req.args.get(1).cloned().unwrap_or_else(Value::empty_array);
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_recharge_customize");
                let mut rw_info = obj_nested(&st, "reward_info");
                let mut sub = BTreeMap::new();
                for idx in 1..=16u32 {
                    let sk = idx.to_string();
                    let opt_v = sel_val.get_field(&sk).or_else(|| {
                        if let Value::Array { dense, .. } = &sel_val {
                            dense.get((idx - 1) as usize)
                        } else {
                            None
                        }
                    });
                    if let Some(n) = opt_v.and_then(val_as_i64_loose) {
                        sub.insert(sk, PlayerJson::from(n.max(0) as u64));
                    }
                }
                rw_info.insert(rid.to_string(), PlayerJson::Object(sub));
                st.insert("reward_info".into(), PlayerJson::Object(rw_info));
                set_sub_obj(p, "act_recharge_customize", st);
                Ok(Value::String("ok".into()))
            })
        }

        "activityRechargeCustomize.receiveReward" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let count = req
                .args
                .get(1)
                .and_then(val_as_i64_loose)
                .unwrap_or(1)
                .clamp(1, 100) as u64;
            let mut triplets: Vec<(u32, u32, u64)> = Vec::new();
            if let Some(Value::Array { dense, .. }) = req.args.get(2) {
                for entry in dense {
                    if let Value::Array { dense: row, .. } = entry {
                        let rtype = row.first().and_then(val_as_i64_loose).unwrap_or(0).max(0) as u32;
                        let tid = row.get(1).and_then(val_as_i64_loose).unwrap_or(0).max(0) as u32;
                        let qty = row
                            .get(2)
                            .and_then(val_as_i64_loose)
                            .unwrap_or(0)
                            .clamp(0, 100_000) as u64;
                        if rtype > 0 && qty > 0 {
                            triplets.push((rtype, tid, qty));
                        }
                    }
                }
            }
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_recharge_customize");
                let mut gi = obj_nested(&st, "get_info");
                let mut ni = obj_nested(&st, "num_info");
                let k = rid.to_string();
                let avail = obj_u64(&gi, &k, 0);
                gi.insert(k.clone(), PlayerJson::from(avail.saturating_sub(count)));
                ni.insert(k.clone(), PlayerJson::from(obj_u64(&ni, &k, 0) + count));
                st.insert("get_info".into(), PlayerJson::Object(gi));
                st.insert("num_info".into(), PlayerJson::Object(ni));
                set_sub_obj(p, "act_recharge_customize", st);
                if triplets.is_empty() {
                    Ok(grant_triplets(p, &[(2, 0, 200 * count), (4, 16_012, 2 * count)], now_ts)?.0)
                } else {
                    Ok(grant_triplets(p, &triplets, now_ts)?.0)
                }
            })
        }

        "activityTimeLimitGift.receiveReward" => {
            let cfg_idx = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let rech_idx = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_time_limit_gift");
                    let mut slots = obj_nested(&st, "slots");
                    let sk = format!("{cfg_idx}_{rech_idx}");
                    let mut slot = obj_nested(&slots, &sk);
                    if obj_u64(&slot, "recv_time", 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    slot.insert("recv_time".into(), PlayerJson::from(now_ts));
                    slots.insert(sk, PlayerJson::Object(slot));
                    st.insert("slots".into(), PlayerJson::Object(slots));
                    set_sub_obj(p, "act_time_limit_gift", st);
                    Ok((
                        grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0,
                        (),
                    ))
                },
                |_, ()| vmap!("ret" => "ok"),
            )
        }

        "activityForwardPurchase.useVoucher" => {
            let item_id = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let pay_id = req.args.get(2).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut delta = try_consume_any_voucher_ticket(p, &[19_901, 19_902], now_ts)?;
                let mut st = get_sub_obj(p, "act_forward_purchase");
                let mut va_buy = obj_nested(&st, "va_buy");
                let tk = item_id.to_string();
                let pk = pay_id.to_string();
                let mut sub = obj_nested(&va_buy, &tk);
                sub.insert(pk.clone(), PlayerJson::from(obj_u64(&sub, &pk, 0) + 1));
                va_buy.insert(tk, PlayerJson::Object(sub));
                st.insert("va_buy".into(), PlayerJson::Object(va_buy));
                set_sub_obj(p, "act_forward_purchase", st);
                delta.merge(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0);
                Ok(delta)
            })
        }

        "activityAllServerGift.recvFreeReward"
        | "activityAllServerGift.recvAllBuyReward"
        | "activityAllServerGift.recvAllBuyLimitReward"
        | "activityAllServerGift.recvTaskReward"
        | "activityAllServerGift.oneKeyRecvTaskReward"
        | "activityAllServerGift.userVoucher" => {
            let a0 = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let a1 = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut delta = gserver_player::BagDelta::new();
                let mut st = get_sub_obj(p, "act_all_server_gift");
                match m {
                    "activityAllServerGift.recvFreeReward" => {
                        let mut f = obj_nested(&st, "free");
                        if obj_u64(&f, &a0.to_string(), 0) > 0 {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        f.insert(a0.to_string(), PlayerJson::from(1u32));
                        st.insert("free".into(), PlayerJson::Object(f));
                    }
                    "activityAllServerGift.recvAllBuyReward" => {
                        if obj_bool(&st, "all_buy_reward", false) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        st.insert("all_buy_reward".into(), PlayerJson::Bool(true));
                    }
                    "activityAllServerGift.recvAllBuyLimitReward" => {
                        if obj_bool(&st, "all_buy_limit_reward", false) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        st.insert("all_buy_limit_reward".into(), PlayerJson::Bool(true));
                    }
                    "activityAllServerGift.userVoucher" => {
                        delta.merge(try_consume_any_voucher_ticket(
                            p,
                            &[19_901, 19_902],
                            now_ts,
                        )?);
                        let mut b = obj_nested(&st, "buy");
                        let dk = a0.to_string();
                        b.insert(dk.clone(), PlayerJson::from(obj_u64(&b, &dk, 0) + 1));
                        st.insert("buy".into(), PlayerJson::Object(b));
                    }
                    "activityAllServerGift.oneKeyRecvTaskReward" => {
                        let mut t = obj_nested(&st, "task");
                        let mut sub = obj_nested(&t, &a0.to_string());
                        let mut any = false;
                        for tid in 1..=10u32 {
                            if obj_u64(&sub, &tid.to_string(), 0) == 0 {
                                sub.insert(tid.to_string(), PlayerJson::from(1u32));
                                any = true;
                            }
                        }
                        if !any {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        t.insert(a0.to_string(), PlayerJson::Object(sub));
                        st.insert("task".into(), PlayerJson::Object(t));
                    }
                    _ => {
                        let mut t = obj_nested(&st, "task");
                        let mut sub = obj_nested(&t, &a0.to_string());
                        if obj_u64(&sub, &a1.to_string(), 0) > 0 {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        sub.insert(a1.to_string(), PlayerJson::from(1u32));
                        t.insert(a0.to_string(), PlayerJson::Object(sub));
                        st.insert("task".into(), PlayerJson::Object(t));
                    }
                }
                set_sub_obj(p, "act_all_server_gift", st);
                delta.merge(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0);
                Ok(delta)
            })
        }

        "halidomCollection.equipHalidom"
        | "halidomCollection.unloadHalidom"
        | "halidomCollection.recvReward"
        | "halidomCollection.recvCardDailyReward"
        | "halidomCollection.quickRecvReward"
        | "halidomCollection.useVoucher" => {
            if m == "halidomCollection.useVoucher" {
                return mutate_voucher(ctx, &[19_901, 19_902], 880, |p| {
                    fulfill_halidom_card_charge(p, 880, now_ts)
                });
            }
            if matches!(
                m,
                "halidomCollection.equipHalidom" | "halidomCollection.unloadHalidom"
            ) {
                let slot = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
                let hid = req.args.get(1).and_then(Value::as_i64).unwrap_or(0).max(0) as u64;
                return ctx.mutate_quiet(|p| {
                    let mut st = get_sub_obj(p, "halidom_idle");
                    let mut eq = obj_nested(&st, "equipped");
                    if m == "halidomCollection.equipHalidom" {
                        eq.insert(slot.to_string(), PlayerJson::from(hid));
                    } else {
                        eq.remove(&slot.to_string());
                    }
                    st.insert("equipped".into(), PlayerJson::Object(eq));
                    set_sub_obj(p, "halidom_idle", st);
                    Ok(Value::String("ok".into()))
                });
            }
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "halidom_idle");
                    if m == "halidomCollection.recvCardDailyReward" {
                        if !obj_bool(&st, "card_active", false)
                            && obj_u64(&st, "card_expire_time", 0) <= now_ts
                            && obj_u64(&st, "card_end_time", 0) <= now_ts
                        {
                            return Err(PlayerError::InvalidParameter("card_not_active".into()));
                        }
                        let today = gserver_player::utc7_day_index(now_ts);
                        if obj_u64(&st, "card_daily_day_bucket", u64::MAX) == today {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        st.insert("card_daily_day_bucket".into(), PlayerJson::from(today));
                        st.insert("card_daily_reward".into(), PlayerJson::Bool(true));
                    } else if m == "halidomCollection.quickRecvReward" {
                        let fr = obj_u64(&st, "fast_recv", 1);
                        if fr == 0 {
                            return Err(PlayerError::InvalidParameter("no_fast_recv_left".into()));
                        }
                        st.insert("fast_recv".into(), PlayerJson::from(fr - 1));
                    }
                    st.insert("last_recv_time".into(), PlayerJson::from(now_ts));
                    set_sub_obj(p, "halidom_idle", st);
                    Ok((grant_triplets(p, &[(4, 19_238, 200), (2, 0, 100)], now_ts)?.0, ()))
                },
                |_, ()| {
                    if matches!(m, "halidomCollection.recvReward" | "halidomCollection.quickRecvReward") {
                        vmap!("ret" => "ok", "last_recv_time" => u64_to_amf3(now_ts), "reward" => triplets_to_amf3(&[(4, 19_238, 200), (2, 0, 100)]))
                    } else {
                        Value::String("ok".into())
                    }
                },
            )
        }

        "crossServerRobGrain.recvWeeklyCardDailyReward"
        | "crossServerRobGrain.useVoucher"
        | "crossServerRobGrain.useVoucherByWeeklyCard" => {
            if matches!(
                m,
                "crossServerRobGrain.useVoucher" | "crossServerRobGrain.useVoucherByWeeklyCard"
            ) {
                let item_id = if m == "crossServerRobGrain.useVoucherByWeeklyCard" {
                    30
                } else {
                    req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32
                };
                return mutate_voucher(ctx, &[19_901, 19_902], 300, |p| {
                    fulfill_cross_rob_grain_charge(p, item_id, &[(2, 0, 300)], 300, is_tm, now_ts)
                });
            }
            ctx.mutate_sync_ok(|p| {
                let day_bucket = gserver_player::utc7_day_index(now_ts);
                let mut st = get_sub_obj(p, "cross_rob_grain");
                if obj_u64(&st, "card_daily_day_bucket", u64::MAX) == day_bucket {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                st.insert("card_daily_day_bucket".into(), PlayerJson::from(day_bucket));
                st.insert("card_daily_reward".into(), PlayerJson::Bool(true));
                set_sub_obj(p, "cross_rob_grain", st);
                Ok(grant_triplets(p, &[(2, 0, 150)], now_ts)?.0)
            })
        }
        _ => None,
    }
}
