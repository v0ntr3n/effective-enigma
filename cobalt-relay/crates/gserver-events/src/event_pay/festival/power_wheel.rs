use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    match m {
        "activityPowerWheel.buyToken" => {
            // Authentic activity_power_wheel_config.gold_cost = 5 Gold per token (item 16014).
            let count = req
                .args
                .first()
                .and_then(Value::as_i64)
                .unwrap_or(1)
                .clamp(1, 100) as u64;
            let gold_cost = count.saturating_mul(5);
            ctx.mutate_sync_ok(|p| {
                p.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
                let mut st = get_sub_obj(p, "act_power_wheel");
                st.insert(
                    "tokens_bought".into(),
                    PlayerJson::from(obj_u64(&st, "tokens_bought", 0).saturating_add(count)),
                );
                set_sub_obj(p, "act_power_wheel", st);
                let (_, delta) = p.add_item_with_delta(16_014, count as u32, now_ts)?;
                Ok(delta)
            })
        }

        "activityPowerWheel.singleWheel" | "activityPowerWheel.multiWheel" => {
            let wheel_id = req
                .args
                .first()
                .and_then(Value::as_i64)
                .unwrap_or(1)
                .clamp(1, 2) as u32;
            let spins: u64 = if m == "activityPowerWheel.multiWheel" {
                10
            } else {
                1
            };
            let default_free: u64 = if wheel_id == 1 { 5 } else { 1 };
            let tokens_per_spin: u64 = if wheel_id == 1 { 1 } else { 10 };
            let integral_per_spin: u64 = if wheel_id == 1 { 15 } else { 150 };
            let pool: [(u32, u32, u64); 5] = [
                (4, 10_301, 100),
                (1, 0, 150_000),
                (4, 10_012, 10),
                (4, 27_403, 5),
                (4, 15_005, 10),
            ];
            ctx.mutate_sync(
                |p| {
                    let today = gserver_player::utc7_day_index(now_ts);
                    let mut st = get_sub_obj(p, "act_power_wheel");
                    if obj_u64(&st, "day_bucket", u64::MAX) != today {
                        st.insert("day_bucket".into(), PlayerJson::from(today));
                        st.insert("integral_today".into(), PlayerJson::from(0u32));
                        st.insert("va_box".into(), PlayerJson::empty_object());
                        st.insert("va_free_num".into(), PlayerJson::empty_object());
                    }
                    let mut delta = BagDelta::new();
                    let wk = wheel_id.to_string();
                    let mut va_free = obj_nested(&st, "va_free_num");
                    let fn_cur = obj_u64(&va_free, &wk, default_free);
                    let used_free = spins == 1 && fn_cur > 0;
                    if used_free {
                        va_free.insert(wk.clone(), PlayerJson::from(fn_cur - 1));
                        st.insert("va_free_num".into(), PlayerJson::Object(va_free));
                    } else {
                        let need_tokens = tokens_per_spin.saturating_mul(spins);
                        if p.inventory.count_by_template(16_014) >= need_tokens {
                            let (_, d) =
                                p.remove_item_by_template_with_delta(16_014, need_tokens as u32)?;
                            delta.merge(d);
                        } else {
                            let gold_cost = need_tokens.saturating_mul(5);
                            p.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
                        }
                    }
                    let mut va_num = obj_nested(&st, "va_num");
                    let prev_spins = obj_u64(&va_num, &wk, 0);
                    va_num.insert(wk, PlayerJson::from(prev_spins.saturating_add(spins)));
                    st.insert("va_num".into(), PlayerJson::Object(va_num));
                    for k in ["integral_total", "integral_today"] {
                        st.insert(
                            k.into(),
                            PlayerJson::from(
                                obj_u64(&st, k, 0)
                                    .saturating_add(integral_per_spin.saturating_mul(spins)),
                            ),
                        );
                    }
                    let slot_idx = ((prev_spins + now_ts + u64::from(wheel_id))
                        % (pool.len() as u64)) as usize;
                    let (rt, rid, rqty) = pool[slot_idx];
                    let reward = [(rt, rid, rqty.saturating_mul(spins))];
                    set_sub_obj(p, "act_power_wheel", st);
                    let (d_rw, _) = grant_triplets(p, &reward, now_ts)?;
                    delta.merge(d_rw);
                    Ok((delta, (slot_idx as i32, reward)))
                },
                |_, (slot_idx, reward)| {
                    vmap!(
                        "id" => slot_idx,
                        "gold" => 0,
                        "reward" => triplets_to_amf3(&reward),
                    )
                },
            )
        }

        _ => None,
    }
}
