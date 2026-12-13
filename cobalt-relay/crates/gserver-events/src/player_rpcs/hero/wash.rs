use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    match m {
        "wash.getInfo" => rpc_ok(Value::empty_array()),
        "wash.getBox" => rpc_ok_str(),
        "wash.doWash" | "wash.wash" | "wash.oneKeyWash" | "wash.save" | "wash.replaceWash"
        | "wash.cancel" | "wash.transferWash" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let slot_idx = arg_i64(req, 1).unwrap_or(0).clamp(0, 3) as u32;
            let slot_key = slot_idx.to_string();
            if m == "wash.cancel" {
                return ctx.mutate_sync_user(
                    |p| {
                        let h = p
                            .heroes
                            .get_mut(&(hid as u64))
                            .ok_or(PlayerError::HeroNotFound(hid as u64))?;
                        h.va_last_wash.remove(&slot_key);
                        Ok(())
                    },
                    |_, ()| Value::String("ok".into()),
                );
            }
            if m == "wash.transferWash" {
                let to_hid = arg_i64(req, 1).unwrap_or(0);
                let mut slots: Vec<String> = match arg_val(req, 2) {
                    Some(Value::Array { dense, assoc }) => dense
                        .iter()
                        .chain(assoc.iter().map(|(_, v)| v))
                        .filter_map(val_as_i64_loose)
                        .map(|s| s.clamp(0, 3).to_string())
                        .collect(),
                    _ => Vec::new(),
                };
                if slots.is_empty() {
                    slots.push("0".into());
                }
                return ctx.mutate_sync_user(
                    |p| {
                        let (fh, th) = (hid as u64, to_hid as u64);
                        if !p.heroes.contains_key(&fh) {
                            return Err(PlayerError::HeroNotFound(fh));
                        }
                        if to_hid > 0 && th != fh {
                            if !p.heroes.contains_key(&th) {
                                return Err(PlayerError::HeroNotFound(th));
                            }
                            let gold_cost = 50u64.saturating_mul(slots.len() as u64);
                            p.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
                            let mut swapped = Vec::with_capacity(slots.len());
                            for sk in &slots {
                                let a =
                                    p.heroes.get_mut(&fh).and_then(|h| h.va_use_wash.remove(sk));
                                let b =
                                    p.heroes.get_mut(&th).and_then(|h| h.va_use_wash.remove(sk));
                                swapped.push((sk.clone(), a, b));
                            }
                            for (sk, a, b) in swapped {
                                if let Some(v) = b {
                                    p.heroes
                                        .get_mut(&fh)
                                        .expect("fh")
                                        .va_use_wash
                                        .insert(sk.clone(), v);
                                }
                                if let Some(v) = a {
                                    p.heroes.get_mut(&th).expect("th").va_use_wash.insert(sk, v);
                                }
                            }
                        }
                        p.recalculate_fight_force();
                        Ok(())
                    },
                    |_, ()| Value::String("ok".into()),
                );
            }
            if matches!(m, "wash.save" | "wash.replaceWash") {
                return ctx.mutate_sync_user(
                    |p| {
                        let h = p
                            .heroes
                            .get_mut(&(hid as u64))
                            .ok_or(PlayerError::HeroNotFound(hid as u64))?;
                        if let Some(v) = h.va_last_wash.remove(&slot_key) {
                            h.va_use_wash.insert(slot_key.clone(), v);
                        } else {
                            for (k, v) in std::mem::take(&mut h.va_last_wash) {
                                h.va_use_wash.insert(k, v);
                            }
                        }
                        p.recalculate_fight_force();
                        Ok(())
                    },
                    |_, ()| Value::String("ok".into()),
                );
            }
            let is_one_key = m == "wash.oneKeyWash";
            let target_star = if is_one_key {
                arg_i64(req, 2).unwrap_or(5).clamp(1, 10) as u32
            } else {
                0
            };
            let use_gold = arg_i64(req, if is_one_key { 3 } else { 2 }).unwrap_or(0) != 0;
            ctx.mutate_sync(
                |p| {
                    if !p.heroes.contains_key(&(hid as u64)) {
                        return Err(PlayerError::HeroNotFound(hid as u64));
                    }
                    let mut delta = BagDelta::new();
                    let runs = if is_one_key { 5u32 } else { 1u32 };
                    let mut wash_num = 0u32;
                    let mut last_id = 103u32;
                    let mut cost_pt = 15u32;
                    let mut cost_tid = 0u32;
                    let mut cost_qty = 0u64;
                    let soul_per = if slot_idx == 0 { 50u64 } else { 100u64 };
                    for i in 0..runs {
                        if use_gold {
                            p.consume_currency(CurrencyType::Gold, 10, now_ts)?;
                            cost_pt = 2;
                            cost_tid = 0;
                            cost_qty += 10;
                        } else if p.inventory.count_by_template(10_030) >= 1 {
                            delta.merge(p.remove_item_by_template_with_delta(10_030, 1)?.1);
                            cost_pt = 4;
                            cost_tid = 10_030;
                            cost_qty += 1;
                        } else if p.inventory.count_by_template(19_070) >= 1 {
                            delta.merge(p.remove_item_by_template_with_delta(19_070, 1)?.1);
                            cost_pt = 4;
                            cost_tid = 19_070;
                            cost_qty += 1;
                        } else if p.currency(CurrencyType::HeroSoul) >= soul_per {
                            p.consume_currency(CurrencyType::HeroSoul, soul_per, now_ts)?;
                            cost_pt = 15;
                            cost_tid = 0;
                            cost_qty += soul_per;
                        } else {
                            if wash_num == 0 {
                                return Err(PlayerError::InsufficientItemCount {
                                    template_id: 10_030,
                                    available: p.inventory.count_by_template(10_030),
                                    required: 1,
                                });
                            }
                            break;
                        }
                        let h = p.heroes.get_mut(&(hid as u64)).expect("verified");
                        h.wash_times = h.wash_times.saturating_add(1);
                        let pool = ((h.wash_times + slot_idx + i) % 12) + 1;
                        let star =
                            (((h.wash_times + i) % 5) + 1).max(if is_one_key && i + 1 == runs {
                                target_star.min(5)
                            } else {
                                1
                            });
                        last_id = pool * 100 + star;
                        h.va_last_wash
                            .insert(slot_key.clone(), PlayerJson::from(last_id));
                        let prev_cnt = h
                            .va_wash_count
                            .get(&slot_key)
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0);
                        h.va_wash_count
                            .insert(slot_key.clone(), PlayerJson::from(prev_cnt + 1));
                        wash_num += 1;
                        if is_one_key && star >= target_star {
                            break;
                        }
                    }
                    Ok((delta, (wash_num, last_id, cost_pt, cost_tid, cost_qty)))
                },
                |_, (wash_num, last_id, cost_pt, cost_tid, cost_qty)| {
                    if is_one_key {
                        let inner = Value::map([(cost_tid.to_string(), u64_to_amf3(cost_qty))]);
                        let cost = Value::map([(cost_pt.to_string(), inner)]);
                        vmap!(
                            "washNum" => wash_num as i32,
                            "lastWashId" => last_id as i32,
                            "cost" => cost,
                        )
                    } else {
                        Value::Int(last_id as i32)
                    }
                },
            )
        }
        _ => None,
    }
}
