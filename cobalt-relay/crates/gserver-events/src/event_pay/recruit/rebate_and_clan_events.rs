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
                    let today = gserver_player::utc7_day_index(now_ts);
                    let mut st = get_sub_obj(p, "cg_clan_battle");
                    let mut sr = if obj_u64(&st, "score_day_bucket", u64::MAX) == today {
                        obj_nested(&st, "scoreReward")
                    } else {
                        BTreeMap::new()
                    };
                    if obj_u64(&sr, &box_id.to_string(), 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    sr.insert(box_id.to_string(), PlayerJson::from(1u32));
                    st.insert("score_day_bucket".into(), PlayerJson::from(today));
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
                    if obj_bool(&st, "recAllBuyReward", false) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    st.insert("recAllBuyReward".into(), PlayerJson::Bool(true));
                } else {
                    let mut rec = obj_nested(&st, "rewardRecInfo");
                    let tk = ftype.to_string();
                    let mut arr = rec
                        .get(&tk)
                        .and_then(PlayerJson::as_array)
                        .map(<[PlayerJson]>::to_vec)
                        .unwrap_or_default();
                    if arr.iter().any(|x| x.as_u64() == Some(u64::from(day))) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    arr.push(PlayerJson::from(day));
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
            let row_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let select_1based_or_0 = req
                .args
                .get(1)
                .and_then(Value::as_i64)
                .filter(|&v| v >= 0)
                .map(|v| v as u32);
            let is_total_gift = row_id >= 7;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_day_rebate");
                    if is_total_gift {
                        if obj_u64(&st, "gift", 0) > 0 {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        st.insert("gift".into(), PlayerJson::from(1u32));
                        st.insert("reached".into(), PlayerJson::from(1u32));
                        let cur_r = obj_u64(&st, "raffle", 3);
                        st.insert("raffle".into(), PlayerJson::from(cur_r.saturating_add(4)));
                    } else {
                        let mut rec = obj_nested(&st, "received_days");
                        let dk = row_id.to_string();
                        if obj_u64(&rec, &dk, 0) > 0 {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        rec.insert(dk, PlayerJson::from(1u32));
                        st.insert("received_days".into(), PlayerJson::Object(rec));
                    }
                    set_sub_obj(p, "act_day_rebate", st);
                    let fallback: &[Triplet] = &[(2, 0, 200), (1, 0, 50_000)];
                    let csv_rw = gserver_gameplay::festival_rewards::lookup_recharge_rebate_rewards(
                        row_id,
                        select_1based_or_0,
                    );
                    let rw = csv_rw.as_deref().unwrap_or(fallback);
                    Ok((grant_triplets(p, rw, now_ts)?.0, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "activityRechargeRebate.getLotteryReward" => ctx.mutate_sync(
            |p| {
                // Exact 10-slot x 3-tier wheel rewards from official `activity_recharge_rebate` CSV.
                const WHEEL_TABLE: [[Triplet; 3]; 10] = [
                    [(2, 0, 188), (2, 0, 388), (2, 0, 588)],
                    [(4, 21_154, 5), (4, 21_154, 10), (4, 21_154, 15)],
                    [(4, 28_655, 1), (4, 28_655, 2), (4, 28_655, 3)],
                    [(4, 21_143, 10), (4, 21_143, 15), (4, 21_143, 20)],
                    [(4, 28_643, 10), (4, 28_643, 15), (4, 28_643, 20)],
                    [(4, 28_300, 2), (4, 28_300, 3), (4, 28_300, 5)],
                    [(4, 27_878, 1), (4, 27_878, 2), (4, 27_878, 3)],
                    [(4, 28_658, 1), (4, 28_658, 2), (4, 28_658, 3)],
                    [(4, 28_642, 1), (4, 28_642, 2), (4, 28_642, 3)],
                    [(4, 24_992, 10), (4, 24_992, 15), (4, 24_992, 20)],
                ];
                let mut st = get_sub_obj(p, "act_day_rebate");
                let cur = obj_u64(&st, "raffle", 3);
                if cur == 0 {
                    return Err(PlayerError::InvalidParameter("no_raffle_times".into()));
                }
                let spins = obj_u64(&st, "spins_used", 0).saturating_add(1);
                st.insert("raffle".into(), PlayerJson::from(cur - 1));
                st.insert("spins_used".into(), PlayerJson::from(spins));
                set_sub_obj(p, "act_day_rebate", st);
                let mix = now_ts
                    .wrapping_mul(6_364_136_223_846_793_005)
                    .wrapping_add(uid.wrapping_mul(1_442_695_040_888_963_407))
                    .wrapping_add(spins.wrapping_mul(2_654_435_761));
                let slot_idx = ((mix >> 16) % 10) as usize;
                let tier_idx = ((mix >> 24) % 3) as usize;
                let prize = WHEEL_TABLE[slot_idx][tier_idx];
                Ok((
                    grant_triplets(p, &[prize], now_ts)?.0,
                    (slot_idx as i32 + 1, tier_idx as i32 + 1),
                ))
            },
            |_, (slot_1, tier_1)| Value::dense_array(vec![Value::Int(slot_1), Value::Int(tier_1)]),
        ),

        "activitySaveGoldExchange.exchangeReward" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let cnt = req
                .args
                .get(1)
                .and_then(Value::as_i64)
                .unwrap_or(1)
                .clamp(1, 50) as u64;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_save_gold_exchange");
                let mut goods = obj_nested(&st, "goods");
                let cur_tk = obj_u64(&st, "ticket", 0);
                if cur_tk < cnt {
                    return Err(PlayerError::InvalidParameter("not_enough_ticket".into()));
                }
                let k = rid.to_string();
                goods.insert(
                    k.clone(),
                    PlayerJson::from(obj_u64(&goods, &k, 0).saturating_add(cnt)),
                );
                st.insert("ticket".into(), PlayerJson::from(cur_tk - cnt));
                st.insert("goods".into(), PlayerJson::Object(goods));
                set_sub_obj(p, "act_save_gold_exchange", st);
                Ok(grant_triplets(p, &[(4, 16_012, cnt), (1, 0, 50_000 * cnt)], now_ts)?.0)
            })
        }

        "activityAnniversary6Shop.buy" => {
            let item_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let cnt = req
                .args
                .get(1)
                .and_then(Value::as_i64)
                .unwrap_or(1)
                .clamp(1, 50) as u64;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_six_year_shop");
                let mut buys = obj_nested(&st, "buyInfo");
                let k = item_id.to_string();
                let prev = obj_u64(&buys, &k, 0);
                if prev.saturating_add(cnt) > 50 {
                    return Err(PlayerError::InvalidParameter("buy_limit_reached".into()));
                }
                p.consume_currency(CurrencyType::Gold, 100 * cnt, now_ts)?;
                buys.insert(k.clone(), PlayerJson::from(prev.saturating_add(cnt)));
                st.insert("buyInfo".into(), PlayerJson::Object(buys));
                set_sub_obj(p, "act_six_year_shop", st);
                Ok(grant_triplets(p, &[(4, 16_012, cnt), (4, 22_102, cnt)], now_ts)?.0)
            })
        }

        _ => None,
    }
}
