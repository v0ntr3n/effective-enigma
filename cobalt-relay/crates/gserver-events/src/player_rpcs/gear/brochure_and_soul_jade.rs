use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let now_ts = ctx.now_ts;
    let _ = (uid, now_ts);
    match m {
        // --- TopAnimal ---
        "forge.reinforceTopAnimal" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let steps = arg_i64(req, 1).unwrap_or(1).clamp(1, 50) as u32;
            ctx.mutate_sync(
                |p| {
                    p.consume_currency(CurrencyType::Copper, u64::from(steps) * 1_000, now_ts)?;
                    let ((lv, exp), d) = mutate_item_anywhere(p, item_id, |it| {
                        let cur_exp = va_u32_p(it, "reinforce_exp", 0).max(va_u32_p(it, "exp", 0));
                        let next_exp = cur_exp.saturating_add(steps.saturating_mul(100));
                        let cur_lv = va_u32_p(it, "reinforce_level", 1);
                        let next_lv = cur_lv.max(1 + next_exp / 100).min(200);
                        it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(next_lv));
                        it.va_item_text.insert("reinforce_exp".into(), PlayerJson::from(next_exp));
                        it.va_item_text.insert("exp".into(), PlayerJson::from(next_exp));
                        (next_lv, next_exp)
                    })?;
                    Ok((d, (lv, exp)))
                },
                |_, (lv, exp)| vmap!("newlv" => lv as i32, "exp" => exp as i32, "itemCost" => Value::empty_array()),
            )
        }

        "forge.upgradeStarTopAnimal" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                let (_, d) = mutate_item_anywhere(p, item_id, |it| {
                    let next = va_u32_p(it, "star_level", 0).saturating_add(1).min(10);
                    it.va_item_text.insert("star_level".into(), PlayerJson::from(next));
                })?;
                Ok(d)
            })
        }

        // --- Brochure & BrochureStrategy ---
        "brochure.addBrochure" => {
            let pos = arg_i64(req, 0).unwrap_or(0).max(0) as u8;
            let slot = arg_i64(req, 1).unwrap_or(1).max(1) as u8;
            let raw_id = arg_i64(req, 2).unwrap_or(0);
            if raw_id <= 0 {
                return rpc_err("item_not_found");
            }
            ctx.mutate_sync_ok(|p| {
                let item_id = resolve_any_item_id(p, raw_id as u64)
                    .ok_or_else(|| PlayerError::ItemNotFound(raw_id.to_string()))?;
                equip_nested_slot(p, |pr| &mut pr.formation.brochure, pos, slot, item_id, now_ts)
            })
        }

        "brochure.removeBrochure" => {
            let pos = arg_i64(req, 0).unwrap_or(0).max(0) as u8;
            let slot = arg_i64(req, 1).unwrap_or(1).max(1) as u8;
            ctx.mutate_sync_ok(|p| {
                unequip_nested_slot(p, |pr| &mut pr.formation.brochure, pos, slot, now_ts)
            })
        }

        "brochure.transferBrochure" => {
            let (fp, fs) = (
                arg_i64(req, 0).unwrap_or(0).max(0) as u8,
                arg_i64(req, 1).unwrap_or(1).max(1) as u8,
            );
            let (tp, ts) = (
                arg_i64(req, 2).unwrap_or(0).max(0) as u8,
                arg_i64(req, 3).unwrap_or(1).max(1) as u8,
            );
            ctx.mutate_sync_user(
                |p| {
                    transfer_nested_slot(p, |pr| &mut pr.formation.brochure, fp, fs, tp, ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.reinforceBrochure" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let mat_ids = resolve_req_mat_ids(ctx.store, uid, req);
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut exp_gain = 0u32;
                    for &mid in &mat_ids {
                        if mid != item_id {
                            if let Some(gid) = resolve_bag_gid(p, mid) {
                                delta.merge(p.remove_item_by_gid_with_delta(gid, 1)?.1);
                                exp_gain = exp_gain.saturating_add(100);
                            }
                        }
                    }
                    if exp_gain == 0 {
                        return Err(PlayerError::InvalidParameter("no_brochure_materials".into()));
                    }
                    let ((lv, exp), d) = mutate_item_anywhere(p, item_id, |it| {
                        let next_exp = va_u32_p(it, "reinforce_exp", 0).saturating_add(exp_gain);
                        let next_lv = va_u32_p(it, "reinforce_level", 1)
                            .max(1 + next_exp / 100)
                            .min(100);
                        it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(next_lv));
                        it.va_item_text.insert("reinforce_exp".into(), PlayerJson::from(next_exp));
                        (next_lv, next_exp)
                    })?;
                    delta.merge(d);
                    Ok((delta, (lv, exp)))
                },
                |_, (lv, exp)| vmap!("level" => lv as i32, "exp" => exp as i32),
            )
        }

        "forge.upgradeBrochure" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                    let (lv, d) = mutate_item_anywhere(p, item_id, |it| {
                        let next = va_u32_p(it, "progress_level", 0).saturating_add(1).min(50);
                        it.va_item_text.insert("progress_level".into(), PlayerJson::from(next));
                        next
                    })?;
                    Ok((d, lv))
                },
                |_, lv| vmap!("level" => lv as i32, "progress_level" => lv as i32),
            )
        }

        "forge.brochureLock" | "forge.brochureUnLock" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let lock = m == "forge.brochureLock";
            ctx.mutate_sync_ok(|p| {
                let (_, d) = mutate_item_anywhere(p, item_id, |it| {
                    it.va_item_text.insert("refineryLock".into(), PlayerJson::from(lock));
                    it.va_item_text.insert("lock".into(), PlayerJson::from(u32::from(lock)));
                })?;
                Ok(d)
            })
        }

        "brochureStrategy.getInfo" => ctx.read_profile(|p| {
            let st = p.va_config.get("brochure_strategy").and_then(PlayerJson::as_object);
            let lv = st.and_then(|s| s.get("brochure_strategy_level")).and_then(PlayerJson::as_i64).unwrap_or(1) as i32;
            let va = st.and_then(|s| s.get("va_brochure_strategy")).map(player_json_to_amf3).unwrap_or_else(Value::empty_array);
            let got = st.and_then(|s| s.get("va_get_brochure_strategy")).map(player_json_to_amf3).unwrap_or_else(Value::empty_array);
            vmap!("brochure_strategy_level" => lv, "va_brochure_strategy" => va, "va_get_brochure_strategy" => got)
        }),

        "brochureStrategy.evolve" | "brochureStrategy.oneKeyEvolve" | "brochureStrategy.upgrade" => {
            let idx = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p.va_config.get("brochure_strategy").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    if m == "brochureStrategy.upgrade" {
                        let lv = st.get("brochure_strategy_level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32;
                        if lv >= 100 {
                            return Err(PlayerError::InvalidParameter("strategy_max_level".into()));
                        }
                        let cost = 150u64.saturating_add(u64::from(lv.saturating_sub(1)) * 65);
                        p.consume_currency(CurrencyType::Strategy, cost, now_ts)?;
                        st.insert("brochure_strategy_level".into(), PlayerJson::from(lv.saturating_add(1).min(100)));
                    } else {
                        let mut map = st.get("va_brochure_strategy").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        let cur = map.get(&idx.to_string()).and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                        if cur >= 50 {
                            return Err(PlayerError::InvalidParameter("strategy_max_evolve".into()));
                        }
                        let step = (if m == "brochureStrategy.oneKeyEvolve" { 5 } else { 1 }).min(50 - cur);
                        p.consume_currency(CurrencyType::Strategy, u64::from(step) * 10, now_ts)?;
                        p.consume_currency(CurrencyType::Copper, u64::from(step) * 5_000, now_ts)?;
                        map.insert(idx.to_string(), PlayerJson::from(cur.saturating_add(step).min(50)));
                        st.insert("va_brochure_strategy".into(), PlayerJson::Object(map));
                    }
                    p.va_config.insert("brochure_strategy".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        // --- SoulJade & SoulStone ---
        "soulJade.add" | "soulStone.add" => {
            let pos = arg_i64(req, 0).unwrap_or(0).max(0) as u8;
            let raw_id = arg_i64(req, 1).unwrap_or(0);
            if raw_id <= 0 {
                return rpc_err("item_not_found");
            }
            let is_jade = m.starts_with("soulJade");
            ctx.mutate_sync_ok(|p| {
                let item_id = resolve_any_item_id(p, raw_id as u64)
                    .ok_or_else(|| PlayerError::ItemNotFound(raw_id.to_string()))?;
                if is_jade {
                    equip_flat_slot(p, |pr| &mut pr.formation.soul_jade, pos, item_id, now_ts)
                } else {
                    equip_flat_slot(p, |pr| &mut pr.formation.soul_stone, pos, item_id, now_ts)
                }
            })
        }

        "soulJade.remove" | "soulStone.remove" => {
            let pos = arg_i64(req, 0).unwrap_or(0).max(0) as u8;
            let is_jade = m.starts_with("soulJade");
            ctx.mutate_sync_ok(|p| {
                if is_jade {
                    unequip_flat_slot(p, |pr| &mut pr.formation.soul_jade, pos, now_ts)
                } else {
                    unequip_flat_slot(p, |pr| &mut pr.formation.soul_stone, pos, now_ts)
                }
            })
        }

        "soulJade.transfer" | "soulStone.transfer" => {
            let from_pos = arg_i64(req, 0).unwrap_or(0).max(0) as u8;
            let to_pos = arg_i64(req, 1).unwrap_or(0).max(0) as u8;
            let is_jade = m.starts_with("soulJade");
            ctx.mutate_sync_user(
                |p| {
                    if is_jade {
                        transfer_flat_slot(p, |pr| &mut pr.formation.soul_jade, from_pos, to_pos);
                    } else {
                        transfer_flat_slot(p, |pr| &mut pr.formation.soul_stone, from_pos, to_pos);
                    }
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.upgradeSoulJade" | "forge.upgradeSoulStone" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let steps = arg_i64(req, 1).unwrap_or(1).clamp(1, 20) as u32;
            ctx.mutate_sync(
                |p| {
                    p.consume_currency(CurrencyType::Copper, u64::from(steps) * 5_000, now_ts)?;
                    let ((lv, exp), d) = mutate_item_anywhere(p, item_id, |it| {
                        let next_lv = va_u32_p(it, "reinforce_level", 1)
                            .saturating_add(steps)
                            .min(100);
                        let next_exp = va_u32_p(it, "reinforce_exp", 0)
                            .saturating_add(steps.saturating_mul(100));
                        it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(next_lv));
                        it.va_item_text.insert("reinforce_exp".into(), PlayerJson::from(next_exp));
                        (next_lv, next_exp)
                    })?;
                    Ok((d, (lv, exp)))
                },
                |_, (lv, exp)| vmap!("level" => lv as i32, "exp" => exp as i32),
            )
        }

        "forge.upgradeSoulJadeStar" | "forge.upgradeSoulStoneStar" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                p.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;
                let (_, d) = mutate_item_anywhere(p, item_id, |it| {
                    let next = va_u32_p(it, "star_level", 0).saturating_add(1).min(10);
                    it.va_item_text.insert("star_level".into(), PlayerJson::from(next));
                })?;
                Ok(d)
            })
        }

        "forge.washSoulJade"
        | "forge.directionalWashSoulJade"
        | "forge.washSoulStone"
        | "forge.directionalWashSoulStone" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let is_jade = m.contains("Jade");
            ctx.mutate_sync(
                |p| {
                    p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                    let ((wash_json, qi), d) = mutate_item_anywhere(p, item_id, |it| {
                        let locked = it
                            .va_item_text
                            .get("lock_attr")
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        let mut wash = it
                            .va_item_text
                            .get("wash_attr")
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        let base_vals = [("1", 1200u32), ("9", 180), ("4", 120), ("5", 120)];
                        for (idx, (ak, bv)) in base_vals.iter().enumerate() {
                            let sk = (idx + 1).to_string();
                            if locked.get(&sk).and_then(PlayerJson::as_u64).unwrap_or(0) == 0 {
                                let bonus = ((now_ts.wrapping_add(item_id).wrapping_add(idx as u64 * 17)) % 500) as u32;
                                wash.insert((*ak).into(), PlayerJson::from(bv.saturating_add(bonus)));
                            }
                        }
                        let qi_key = if is_jade { "soul_jade_qi" } else { "soul_power" };
                        let qi = va_u32_p(it, qi_key, 0).saturating_add(50);
                        let wj = PlayerJson::Object(wash);
                        it.va_item_text.insert("wash_attr".into(), wj.clone());
                        it.va_item_text.insert(qi_key.into(), PlayerJson::from(qi));
                        (wj, qi)
                    })?;
                    Ok((d, (wash_json, qi)))
                },
                |_, (wash_json, qi)| {
                    vmap!(
                        "wash_attr" => player_json_to_amf3(&wash_json),
                        "soul_jade_qi" => qi as i32,
                        "soul_power" => qi as i32,
                    )
                },
            )
        }

        "forge.lockSoulJadeAttr"
        | "forge.unlockSoulJadeAttr"
        | "forge.lockSoulStoneAttr"
        | "forge.unlockSoulStoneAttr" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let attr_pos = arg_i64(req, 1).unwrap_or(1).max(1).to_string();
            let lock = m.starts_with("forge.lock");
            ctx.mutate_sync_ok(|p| {
                let (_, d) = mutate_item_anywhere(p, item_id, |it| {
                    let mut locked = it
                        .va_item_text
                        .get("lock_attr")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    if lock {
                        locked.insert(attr_pos, PlayerJson::from(1u32));
                    } else {
                        locked.remove(&attr_pos);
                    }
                    it.va_item_text.insert("lock_attr".into(), PlayerJson::Object(locked));
                })?;
                Ok(d)
            })
        }

        "forge.unlockSoulJadeWashPositionByItem" | "forge.unlockSoulStoneWashPositionByItem" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let req_tid = arg_i64(req, 1).filter(|&v| v > 0).map(|v| v as u32);
            let default_tid = if m.contains("Jade") { 19_135u32 } else { 19_125u32 };
            ctx.mutate_sync_ok(|p| {
                let (snap, _) = p.peek_item_anywhere(item_id)?;
                if va_u32_p(&snap, "wash_pos_num", 2) >= 6 {
                    return Err(PlayerError::InvalidParameter("wash_pos_max".into()));
                }
                let cost_tid = req_tid.unwrap_or(default_tid);
                let avail = p.inventory.count_by_template(cost_tid);
                if avail < 1 {
                    return Err(PlayerError::InsufficientItemCount {
                        template_id: cost_tid,
                        available: avail,
                        required: 1,
                    });
                }
                let mut delta = p.remove_item_by_template_with_delta(cost_tid, 1)?.1;
                let (_, d) = mutate_item_anywhere(p, item_id, |it| {
                    let next = va_u32_p(it, "wash_pos_num", 2).saturating_add(1).min(6);
                    it.va_item_text.insert("wash_pos_num".into(), PlayerJson::from(next));
                })?;
                delta.merge(d);
                Ok(delta)
            })
        }

        "forge.upgradeSoulJadeQiGift" | "forge.upgradeSoulPowerGift" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let gift_id = arg_i64(req, 1).unwrap_or(1).max(1).to_string();
            let qi_key = if m.contains("Jade") { "soul_jade_qi" } else { "soul_power" };
            ctx.mutate_sync_ok(|p| {
                let (snap, _) = p.peek_item_anywhere(item_id)?;
                let cur_lv = snap
                    .va_item_text
                    .get("qi_gift")
                    .and_then(PlayerJson::as_object)
                    .and_then(|g| g.get(&gift_id))
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0) as u32;
                if cur_lv >= 20 {
                    return Err(PlayerError::InvalidParameter("qi_gift_max".into()));
                }
                let need_qi = cur_lv.saturating_add(1).saturating_mul(50);
                let cur_qi = va_u32_p(&snap, qi_key, 0);
                if cur_qi < need_qi {
                    return Err(PlayerError::InsufficientCurrency {
                        currency: qi_key,
                        available: u64::from(cur_qi),
                        required: u64::from(need_qi),
                    });
                }
                p.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;
                let (_, d) = mutate_item_anywhere(p, item_id, |it| {
                    let mut g = it
                        .va_item_text
                        .get("qi_gift")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    g.insert(gift_id, PlayerJson::from(cur_lv.saturating_add(1).min(20)));
                    it.va_item_text.insert("qi_gift".into(), PlayerJson::Object(g));
                    it.va_item_text.insert(qi_key.into(), PlayerJson::from(cur_qi - need_qi));
                })?;
                Ok(d)
            })
        }

        // --- YanWu (Diễn Võ) ---
        "yanWu.add" => {
            let pos = arg_i64(req, 0).unwrap_or(0).max(0) as u8;
            let slot = arg_i64(req, 1).unwrap_or(1).max(1) as u8;
            let raw_id = arg_i64(req, 2).unwrap_or(0);
            if raw_id <= 0 {
                return rpc_err("item_not_found");
            }
            ctx.mutate_sync_ok(|p| {
                let item_id = resolve_any_item_id(p, raw_id as u64)
                    .ok_or_else(|| PlayerError::ItemNotFound(raw_id.to_string()))?;
                equip_nested_slot(p, |pr| &mut pr.formation.yan_wu, pos, slot, item_id, now_ts)
            })
        }

        "yanWu.remove" => {
            let pos = arg_i64(req, 0).unwrap_or(0).max(0) as u8;
            let slot = arg_i64(req, 1).unwrap_or(1).max(1) as u8;
            ctx.mutate_sync_ok(|p| {
                unequip_nested_slot(p, |pr| &mut pr.formation.yan_wu, pos, slot, now_ts)
            })
        }

        "yanWu.transfer" => {
            let (fp, fs) = (
                arg_i64(req, 0).unwrap_or(0).max(0) as u8,
                arg_i64(req, 1).unwrap_or(1).max(1) as u8,
            );
            let (tp, ts) = (
                arg_i64(req, 2).unwrap_or(0).max(0) as u8,
                arg_i64(req, 3).unwrap_or(1).max(1) as u8,
            );
            ctx.mutate_sync_user(
                |p| {
                    transfer_nested_slot(p, |pr| &mut pr.formation.yan_wu, fp, fs, tp, ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        _ => None,
    }
}
