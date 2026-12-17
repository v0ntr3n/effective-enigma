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
                    let curve = gserver_data::authentic_exp_curve(1601);
                    let max_lv = curve.map_or(120u32, |c| c.max_level());
                    let ((lv, exp), d) = mutate_item_anywhere(p, item_id, |it| {
                        let cur_lv = va_u32_p(it, "reinforce_level", 1).max(1);
                        let next_lv = cur_lv.saturating_add(steps).min(max_lv);
                        let cur_exp = u64::from(va_u32_p(it, "reinforce_exp", 0).max(va_u32_p(it, "exp", 0)));
                        let next_exp = curve
                            .map_or(cur_exp.saturating_add(u64::from(steps) * 100), |c| {
                                c.total_exp_for_level(next_lv)
                            })
                            .max(cur_exp);
                        let next_exp_u32 = u32::try_from(next_exp).unwrap_or(u32::MAX);
                        it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(next_lv));
                        it.va_item_text.insert("reinforce_exp".into(), PlayerJson::from(next_exp_u32));
                        it.va_item_text.insert("exp".into(), PlayerJson::from(next_exp_u32));
                        (next_lv, next_exp_u32)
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
            let fp = arg_i64(req, 0).unwrap_or(0).max(0) as u8;
            let tp = arg_i64(req, 1).unwrap_or(0).max(0) as u8;
            let fs = arg_i64(req, 2).unwrap_or(1).max(1) as u8;
            let ts = arg_i64(req, 3).unwrap_or(i64::from(fs)).max(1) as u8;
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
            let mut mat_pairs: Vec<(u64, u32)> = Vec::new();
            match arg_val(req, 1) {
                Some(Value::Object(obj)) => {
                    for (k, v) in obj.dynamic_members.iter().chain(obj.sealed_members.iter()) {
                        if let Ok(mid) = k.parse::<u64>() {
                            let cnt = v.as_i64().unwrap_or(1).clamp(1, 9999) as u32;
                            mat_pairs.push((mid, cnt));
                        }
                    }
                }
                Some(Value::Array { assoc, dense }) => {
                    for (k, v) in assoc {
                        if let Ok(mid) = k.parse::<u64>() {
                            let cnt = v.as_i64().unwrap_or(1).clamp(1, 9999) as u32;
                            mat_pairs.push((mid, cnt));
                        }
                    }
                    for v in dense {
                        if let Some(mid) = v.as_i64().filter(|&x| x > 0) {
                            mat_pairs.push((mid as u64, 1));
                        }
                    }
                }
                _ => {
                    for mid in resolve_req_mat_ids(ctx.store, uid, req) {
                        mat_pairs.push((mid, 1));
                    }
                }
            }
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut exp_gain = 0u64;
                    for (mid, cnt) in &mat_pairs {
                        if *mid != item_id {
                            if let Some(gid) = resolve_bag_gid(p, *mid) {
                                let (mat, rm_d) = p.remove_item_by_gid_with_delta(gid, *cnt)?;
                                delta.merge(rm_d);
                                let q = gserver_data::AuthenticGameDb::global()
                                    .equips
                                    .get(&mat.item_template_id)
                                    .map_or(5, |r| r.quality);
                                let base_exp: u64 = match q {
                                    0..=3 => 2_000,
                                    4 => 5_000,
                                    5 => 10_000,
                                    _ => 20_000,
                                };
                                let unit_exp = base_exp
                                    .saturating_add(u64::from(va_u32_p(&mat, "reinforce_exp", 0)));
                                exp_gain = exp_gain.saturating_add(unit_exp.saturating_mul(u64::from(*cnt)));
                            }
                        }
                    }
                    if exp_gain == 0 {
                        return Err(PlayerError::InvalidParameter("no_brochure_materials".into()));
                    }
                    let ((lv, exp, up_lv), d) = mutate_item_anywhere(p, item_id, |it| {
                        let q = gserver_data::AuthenticGameDb::global()
                            .equips
                            .get(&it.item_template_id)
                            .map_or(5, |r| r.quality);
                        let curve_id: u32 = match q {
                            0..=3 => 801,
                            4 => 802,
                            5 => 803,
                            _ => 804,
                        };
                        let curve = gserver_data::authentic_exp_curve(curve_id);
                        let max_lv = curve.map_or(199u32, |c| c.max_level());
                        let cur_lv = va_u32_p(it, "reinforce_level", 1).max(1);
                        let floor_e = curve.map_or(0u64, |c| c.total_exp_for_level(cur_lv));
                        let cur_exp = u64::from(va_u32_p(it, "reinforce_exp", 0)).max(floor_e);
                        let next_exp = cur_exp.saturating_add(exp_gain);
                        let next_lv = curve
                            .map_or(cur_lv, |c| c.level_from_total_exp(next_exp, cur_lv))
                            .min(max_lv);
                        let next_exp_u32 = u32::try_from(next_exp).unwrap_or(u32::MAX);
                        it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(next_lv));
                        it.va_item_text.insert("reinforce_exp".into(), PlayerJson::from(next_exp_u32));
                        (next_lv, next_exp_u32, next_lv.saturating_sub(cur_lv))
                    })?;
                    delta.merge(d);
                    Ok((delta, (lv, exp, up_lv)))
                },
                |_, (lv, exp, up_lv)| vmap!("level" => lv as i32, "exp" => exp as i32, "upLevel" => up_lv as i32),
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
                    it.va_item_text.insert("brochure_lock".into(), PlayerJson::from(u32::from(lock)));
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
            let idx = arg_i64(req, 0).unwrap_or(0).max(0) as u32;
            let is_one_key = m == "brochureStrategy.oneKeyEvolve";
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p.va_config.get("brochure_strategy").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let out_attr = if m == "brochureStrategy.upgrade" {
                        let lv = st.get("brochure_strategy_level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32;
                        if lv >= 100 {
                            return Err(PlayerError::InvalidParameter("strategy_max_level".into()));
                        }
                        let cost = 150u64.saturating_add(u64::from(lv.saturating_sub(1)) * 65);
                        p.consume_currency(CurrencyType::Strategy, cost, now_ts)?;
                        let next_lv = lv.saturating_add(1).min(100);
                        st.insert("brochure_strategy_level".into(), PlayerJson::from(next_lv));
                        next_lv
                    } else {
                        let mut map = st.get("va_brochure_strategy").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        let cur = map.get(&idx.to_string()).and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                        if cur >= 50 {
                            return Err(PlayerError::InvalidParameter("strategy_max_evolve".into()));
                        }
                        let step = (if is_one_key { 5 } else { 1 }).min(50 - cur);
                        p.consume_currency(CurrencyType::Strategy, u64::from(step) * 10, now_ts)?;
                        let next_val = cur.saturating_add(step).min(50);
                        map.insert(idx.to_string(), PlayerJson::from(next_val));
                        st.insert("va_brochure_strategy".into(), PlayerJson::Object(map));
                        next_val
                    };
                    p.va_config.insert("brochure_strategy".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok(out_attr)
                },
                |p, new_val| {
                    if is_one_key {
                        vmap!("attr" => new_val as i32, "strategy" => p.currency(CurrencyType::Strategy))
                    } else {
                        Value::String("ok".into())
                    }
                },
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
                        let cur_lv = va_u32_p(it, "upgrade_level", 0).max(va_u32_p(it, "reinforce_level", 0));
                        let next_lv = cur_lv.saturating_add(steps).min(100);
                        let next_exp = va_u32_p(it, "reinforce_exp", 0)
                            .saturating_add(steps.saturating_mul(100));
                        it.va_item_text.insert("upgrade_level".into(), PlayerJson::from(next_lv));
                        it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(next_lv));
                        it.va_item_text.insert("reinforce_exp".into(), PlayerJson::from(next_exp));
                        (next_lv, next_exp)
                    })?;
                    Ok((d, (lv, exp)))
                },
                |_, (lv, exp)| vmap!("level" => lv as i32, "upgrade_level" => lv as i32, "exp" => exp as i32),
            )
        }

        "forge.upgradeSoulJadeStar" | "forge.upgradeSoulStoneStar" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    p.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;
                    let (next_star, d) = mutate_item_anywhere(p, item_id, |it| {
                        let next = va_u32_p(it, "star_level", 0).saturating_add(1).min(10);
                        it.va_item_text.insert("star_level".into(), PlayerJson::from(next));
                        next
                    })?;
                    Ok((d, next_star))
                },
                |_, next_star| vmap!("star" => next_star as i32, "star_level" => next_star as i32),
            )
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
            let is_directional = m.contains("directional");
            let dir_slot_1based = arg_i64(req, 1).filter(|&v| v > 0).map(|v| v as usize);
            let dir_quality = arg_i64(req, 2).filter(|&v| v > 0).map(|v| v as u32);
            let dir_attr_id = arg_i64(req, 3).filter(|&v| v > 0).map(|v| v as u32);
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::default();
                    let wash_mat_tid = 19_135u32;
                    let avail = p.inventory.count_by_template(wash_mat_tid);
                    let need = if avail >= 100 { 100 } else if avail >= 30 { 30 } else { 0 };
                    if need > 0 {
                        if let Ok((_, d_mat)) = p.remove_item_by_template_with_delta(wash_mat_tid, need) {
                            delta.merge(d_mat);
                        }
                    }
                    let ((wash_json, halo_json, power), d_item) = mutate_item_anywhere(p, item_id, |it| {
                        let next_wash_num = va_u32_p(it, "wash_num", 0).saturating_add(1);
                        let item_unlock_count = it
                            .va_item_text
                            .get("item_unlock")
                            .and_then(PlayerJson::as_object)
                            .map(|o| o.len())
                            .unwrap_or(0);
                        let num_unlocked: usize = 1
                            + usize::from(next_wash_num >= 10)
                            + usize::from(next_wash_num >= 100)
                            + usize::from(next_wash_num >= 1000)
                            + usize::from(next_wash_num >= 10000);
                        let target_len = (num_unlocked + item_unlock_count).clamp(1, 7);

                        let mut slots: Vec<PlayerJson> = it
                            .va_item_text
                            .get("wash_attr")
                            .and_then(PlayerJson::as_array)
                            .map(|a| a.to_vec())
                            .unwrap_or_default();

                        while slots.len() < target_len {
                            slots.push(PlayerJson::Object(Default::default()));
                        }

                        let mut used_ids: Vec<u32> = Vec::new();
                        for (idx, s) in slots.iter().enumerate() {
                            let is_locked = s
                                .as_object()
                                .and_then(|o| o.get("attr_lock"))
                                .and_then(PlayerJson::as_bool)
                                .unwrap_or(false);
                            let keep = if is_directional {
                                dir_slot_1based.map(|t| t != idx + 1).unwrap_or(false)
                            } else {
                                is_locked
                            };
                            if keep {
                                if let Some(aid) = s.as_object().and_then(|o| o.get("attr_id")).and_then(PlayerJson::as_u64) {
                                    used_ids.push(aid as u32);
                                }
                            }
                        }

                        for (idx, slot) in slots.iter_mut().enumerate() {
                            let is_locked = slot
                                .as_object()
                                .and_then(|o| o.get("attr_lock"))
                                .and_then(PlayerJson::as_bool)
                                .unwrap_or(false);
                            let has_attr = slot
                                .as_object()
                                .and_then(|o| o.get("attr_id"))
                                .and_then(PlayerJson::as_u64)
                                .unwrap_or(0)
                                > 0;
                            if is_directional {
                                if let Some(target_idx) = dir_slot_1based {
                                    if idx + 1 != target_idx && has_attr {
                                        continue;
                                    }
                                }
                            } else if is_locked && has_attr {
                                continue;
                            }
                            let seed = now_ts
                                .wrapping_mul(6364136223846793005)
                                .wrapping_add(item_id.wrapping_mul(1442695040888963407))
                                .wrapping_add((next_wash_num as u64).wrapping_mul(2654435761))
                                .wrapping_add((idx as u64 + 1).wrapping_mul(97));
                            let forced_id = if is_directional && dir_slot_1based == Some(idx + 1) {
                                dir_attr_id
                            } else {
                                None
                            };
                            let forced_q = if is_directional && dir_slot_1based == Some(idx + 1) {
                                dir_quality
                            } else {
                                None
                            };
                            let rolled = roll_soul_wash_slot(seed, &used_ids, forced_id, forced_q, is_locked);
                            if let Some(aid) = rolled.as_object().and_then(|o| o.get("attr_id")).and_then(PlayerJson::as_u64) {
                                used_ids.push(aid as u32);
                            }
                            *slot = rolled;
                        }

                        let (cur_h1, cur_h2) = extract_halo_pair(&it.va_item_text);
                        let inc1 = ((now_ts.wrapping_add(next_wash_num as u64) % 15) + 10) as u32;
                        let inc2 = ((now_ts.wrapping_add(item_id).wrapping_add(next_wash_num as u64) % 15) + 10) as u32;
                        let h1 = cur_h1.saturating_add(inc1).min(800);
                        let h2 = cur_h2.saturating_add(inc2).min(800);
                        let halo_json = PlayerJson::Array(vec![
                            PlayerJson::Array(vec![PlayerJson::from(170u32), PlayerJson::from(h1)]),
                            PlayerJson::Array(vec![PlayerJson::from(171u32), PlayerJson::from(h2)]),
                        ]);

                        let power: u32 = slots
                            .iter()
                            .filter_map(|s| s.as_object()?.get("attr_num")?.as_u64())
                            .map(|v| (v as u32 / 10).max(50))
                            .sum();
                        let wj = PlayerJson::Array(slots);
                        let qi_key = if is_jade { "soul_jade_qi" } else { "soul_stone_power" };
                        it.va_item_text.insert("wash_num".into(), PlayerJson::from(next_wash_num));
                        it.va_item_text.insert("wash_attr".into(), wj.clone());
                        it.va_item_text.insert("halo_attr".into(), halo_json.clone());
                        it.va_item_text.insert(qi_key.into(), PlayerJson::from(power));
                        (wj, halo_json, power)
                    })?;
                    delta.merge(d_item);
                    Ok((delta, (wash_json, halo_json, power)))
                },
                |_, (wash_json, halo_json, power)| {
                    vmap!(
                        "wash_attr" => player_json_to_amf3(&wash_json),
                        "halo_attr" => player_json_to_amf3(&halo_json),
                        "soul_stone_power" => power as i32,
                        "soul_jade_qi" => power as i32,
                        "soul_power" => power as i32,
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
            let attr_pos = arg_i64(req, 1).unwrap_or(1).max(1) as usize;
            let lock = m.starts_with("forge.lock");
            ctx.mutate_sync_ok(|p| {
                let (_, d) = mutate_item_anywhere(p, item_id, |it| {
                    if let Some(PlayerJson::Array(arr)) = it.va_item_text.get_mut("wash_attr") {
                        if let Some(PlayerJson::Object(slot)) = arr.get_mut(attr_pos.saturating_sub(1)) {
                            slot.insert("attr_lock".into(), PlayerJson::from(lock));
                        }
                    }
                    let mut locked = it
                        .va_item_text
                        .get("lock_attr")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    if lock {
                        locked.insert(attr_pos.to_string(), PlayerJson::from(1u32));
                    } else {
                        locked.remove(&attr_pos.to_string());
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
            let slot_idx = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let ((item_unlock_json, wash_json), d) = mutate_item_anywhere(p, item_id, |it| {
                        let mut item_unlock = it
                            .va_item_text
                            .get("item_unlock")
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        let mut slots: Vec<PlayerJson> = it
                            .va_item_text
                            .get("wash_attr")
                            .and_then(PlayerJson::as_array)
                            .map(|a| a.to_vec())
                            .unwrap_or_default();
                        let key = slot_idx.to_string();
                        if let std::collections::btree_map::Entry::Vacant(e) =
                            item_unlock.entry(key)
                        {
                            let used_ids: Vec<u32> = slots
                                .iter()
                                .filter_map(|s| s.as_object()?.get("attr_id")?.as_u64())
                                .map(|v| v as u32)
                                .collect();
                            let seed = now_ts.wrapping_add(item_id).wrapping_add(u64::from(slot_idx) * 31);
                            slots.push(roll_soul_wash_slot(seed, &used_ids, None, None, false));
                            e.insert(PlayerJson::from(slots.len() as u32));
                        }
                        let iu_j = PlayerJson::Object(item_unlock);
                        let w_j = PlayerJson::Array(slots);
                        it.va_item_text.insert("item_unlock".into(), iu_j.clone());
                        it.va_item_text.insert("wash_attr".into(), w_j.clone());
                        (iu_j, w_j)
                    })?;
                    Ok((d, (item_unlock_json, wash_json)))
                },
                |_, (item_unlock_json, wash_json)| {
                    vmap!(
                        "item_unlock" => player_json_to_amf3(&item_unlock_json),
                        "wash_attr" => player_json_to_amf3(&wash_json),
                    )
                },
            )
        }

        "forge.upgradeSoulJadeQiGift" | "forge.upgradeSoulPowerGift" => {
            let va_key = if m.contains("Jade") {
                "soul_jade_qi_gift_level"
            } else {
                "soul_power_gift_level"
            };
            ctx.mutate_sync_user(
                |p| {
                    let cur_lv = p
                        .va_config
                        .get(va_key)
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0) as u32;
                    if cur_lv >= 50 {
                        return Err(PlayerError::InvalidParameter("qi_gift_max".into()));
                    }
                    p.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;
                    let next_lv = cur_lv.saturating_add(1).min(50);
                    p.va_config.insert(va_key.into(), PlayerJson::from(next_lv));
                    p.recalculate_fight_force();
                    Ok(next_lv)
                },
                |_, next_lv| vmap!("ret" => "ok", "level" => next_lv as i32),
            )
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
            let fp = arg_i64(req, 0).unwrap_or(0).max(0) as u8;
            let tp = arg_i64(req, 1).unwrap_or(0).max(0) as u8;
            let fs = arg_i64(req, 2).unwrap_or(1).max(1) as u8;
            let ts = arg_i64(req, 3).unwrap_or(i64::from(fs)).max(1) as u8;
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

fn soul_xilian_range(attr_id: u32, quality: u32) -> (u32, u32) {
    let q = quality.clamp(1, 6) as usize - 1;
    let ranges: [(u32, u32); 6] = match attr_id {
        1..=5 => [
            (150, 300),
            (315, 450),
            (465, 600),
            (615, 750),
            (765, 900),
            (915, 1275),
        ],
        6..=7 => [
            (100, 200),
            (210, 300),
            (310, 400),
            (410, 500),
            (510, 600),
            (610, 850),
        ],
        8..=11 => [
            (300, 600),
            (630, 900),
            (930, 1200),
            (1230, 1500),
            (1530, 1800),
            (1830, 2550),
        ],
        12..=13 => [
            (200, 400),
            (420, 600),
            (620, 800),
            (820, 1000),
            (1020, 1200),
            (1220, 1700),
        ],
        14..=15 => [
            (250, 500),
            (525, 750),
            (775, 1000),
            (1025, 1250),
            (1275, 1500),
            (1525, 2125),
        ],
        _ => [
            (500, 1000),
            (1050, 1500),
            (1550, 2000),
            (2050, 2500),
            (2550, 3000),
            (3050, 4250),
        ],
    };
    ranges[q]
}

fn roll_soul_wash_slot(
    seed: u64,
    used_ids: &[u32],
    forced_attr_id: Option<u32>,
    forced_quality: Option<u32>,
    attr_lock: bool,
) -> PlayerJson {
    let attr_id = if let Some(fid) = forced_attr_id.filter(|&id| (1..=21).contains(&id)) {
        fid
    } else {
        let mut pick = ((seed % 21) as u32) + 1;
        for step in 0..21u32 {
            let cand = ((pick - 1 + step) % 21) + 1;
            if !used_ids.contains(&cand) {
                pick = cand;
                break;
            }
        }
        pick
    };
    let quality = forced_quality.map(|q| q.clamp(1, 6)).unwrap_or_else(|| {
        let r = (seed >> 8) % 100;
        if r < 25 {
            1
        } else if r < 50 {
            2
        } else if r < 72 {
            3
        } else if r < 88 {
            4
        } else if r < 96 {
            5
        } else {
            6
        }
    });
    let (lo, hi) = soul_xilian_range(attr_id, quality);
    let span = hi.saturating_sub(lo).saturating_add(1);
    let attr_num = lo + (((seed >> 16) as u32) % span);
    let mut obj = std::collections::BTreeMap::new();
    obj.insert("attr_id".into(), PlayerJson::from(attr_id));
    obj.insert("attr_num".into(), PlayerJson::from(attr_num));
    obj.insert("attr_type".into(), PlayerJson::from(1u32));
    obj.insert("attr_lock".into(), PlayerJson::from(attr_lock));
    PlayerJson::Object(obj)
}

fn extract_halo_pair(va_item_text: &std::collections::BTreeMap<String, PlayerJson>) -> (u32, u32) {
    let arr = match va_item_text.get("halo_attr").and_then(PlayerJson::as_array) {
        Some(a) => a,
        None => return (0, 0),
    };
    let v1 = arr
        .first()
        .and_then(PlayerJson::as_array)
        .and_then(|p| p.get(1))
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0) as u32;
    let v2 = arr
        .get(1)
        .and_then(PlayerJson::as_array)
        .and_then(|p| p.get(1))
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0) as u32;
    (v1, v2)
}
