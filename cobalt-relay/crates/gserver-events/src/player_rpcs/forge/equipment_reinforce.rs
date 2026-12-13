use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    let _ = (uid, is_tm, now_ts, now_i64);
    match m {
        "forge.reinforceArm" | "forge.reinforce" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "invalid_forge_target") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let is_once = req
                .args
                .get(1)
                .and_then(|v| match v {
                    Value::Bool(b) => Some(*b),
                    _ => v.as_i64().map(|n| n <= 1),
                })
                .unwrap_or(true);
            ctx.mutate_sync(
                |p| {
                    let out = p.reinforce_arm_vnsg2(item_id, is_once, now_ts)?;
                    let d = out.bag_deltas.clone();
                    Ok((d, out))
                },
                |updated, out| {
                    vmap!(
                        "ret" => "ok",
                        "level" => out.level as i32,
                        "upLevel" => out.up_level as i32,
                        "up_level" => out.up_level as i32,
                        "reinforce_level" => out.level as i32,
                        "cost_copper" => out.cost_copper,
                        "fight_force" => updated.fc,
                    )
                },
            )
        }

        "forge.autoReinforceArm" | "forge.autoReinforceAll" => {
            let squad_pos = arg_i64(req, 0).unwrap_or(1);
            if !(1..=6).contains(&squad_pos) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync_user(
                |p| p.auto_reinforce_arm_vnsg2(squad_pos as u8, now_ts),
                |_, steps| {
                    if steps.is_empty() {
                        Value::empty_array()
                    } else {
                        Value::map(
                            steps
                                .into_iter()
                                .map(|(id, st)| (id, player_json_to_amf3(&st.to_wire_json()))),
                        )
                    }
                },
            )
        }

        "forge.upgradeArmUpLevel" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "invalid_forge_target") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let levels =
                match parse_optional_positive_u32(arg_val(req, 1), "invalid_upgrade_levels") {
                    Ok(Some(n)) => n.min(20),
                    Ok(None) => 1,
                    Err(code) => return rpc_err(code),
                };
            ctx.mutate_sync(
                |p| {
                    let (out, consumed) = p.upgrade_arm_levels_vnsg2(item_id, levels, now_ts)?;
                    let d = out.bag_deltas.clone();
                    Ok((d, (out, consumed)))
                },
                |updated, (out, consumed)| {
                    let consume = Value::map(
                        consumed
                            .into_iter()
                            .map(|(t, c)| (t.to_string(), Value::Int(c as i32))),
                    );
                    vmap!(
                        "ret" => "ok",
                        "level" => out.level as i32,
                        "exp" => out.exp as i32,
                        "consume" => consume,
                        "fight_force" => updated.fc,
                    )
                },
            )
        }

        "forge.upgradeArm" | "forge.upgrade" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "invalid_forge_target") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let mut mat_map: BTreeMap<u32, u32> = BTreeMap::new();
            let second_opt = arg_val(req, 1);
            let mut insert_mat = |k: &str, v: &Value| -> Result<(), &'static str> {
                let tid = k
                    .parse::<u32>()
                    .ok()
                    .filter(|&t| t > 0)
                    .ok_or("invalid_material_tid")?;
                let cnt = parse_optional_positive_u32(Some(v), "invalid_material_count")
                    .ok()
                    .flatten()
                    .ok_or("invalid_material_count")?;
                mat_map.insert(tid, cnt);
                Ok(())
            };
            if let Some(second) = second_opt {
                match second {
                    Value::Object(obj) => {
                        for (k, v) in obj.iter() {
                            if let Err(c) = insert_mat(k, v) {
                                return rpc_err(c);
                            }
                        }
                        if mat_map.is_empty() {
                            return rpc_err("empty_material_map");
                        }
                    }
                    Value::Array { dense, assoc } => {
                        if !assoc.is_empty() {
                            for (k, v) in assoc {
                                if let Err(c) = insert_mat(k, v) {
                                    return rpc_err(c);
                                }
                            }
                        } else if !dense.is_empty() || assoc.is_empty() {
                            return rpc_err("invalid_upgrade_levels");
                        }
                    }
                    _ => {}
                }
            }
            if !mat_map.is_empty() {
                return ctx.mutate_sync(
                    |p| {
                        let out = p.upgrade_arm_vnsg2(item_id, &mat_map, now_ts)?;
                        let d = out.bag_deltas.clone();
                        Ok((d, out))
                    },
                    |updated, out| {
                        let consume = Value::map(
                            mat_map
                                .iter()
                                .map(|(t, c)| (t.to_string(), Value::Int(*c as i32))),
                        );
                        vmap!(
                            "ret" => "ok",
                            "level" => out.level as i32,
                            "exp" => out.exp as i32,
                            "consume" => consume,
                            "fight_force" => updated.fc,
                        )
                    },
                );
            }
            let levels = match parse_optional_positive_u32(second_opt, "invalid_upgrade_levels") {
                Ok(Some(n)) => n.min(20),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            let cost_copper = u64::from(levels) * 1_500;
            ctx.mutate_sync(
                |p| {
                    let (snap, _) = p.peek_item_anywhere(item_id)?;
                    let (cls, _) = gserver_player::classify_template_id(snap.item_template_id)?;
                    if cls != gserver_player::ItemClass::Arm {
                        return Err(PlayerError::InvalidParameter("not_an_arm".into()));
                    }
                    let max_lv = (p.level * 2).max(20);
                    let cur_lv = snap
                        .va_item_text
                        .get("reinforce_level")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(1) as u32;
                    if cur_lv >= max_lv {
                        return Err(PlayerError::InvalidParameter("already_max_level".into()));
                    }
                    let need_stones = levels.saturating_mul(2);
                    let avail_stones = p.inventory.count_by_template(10_201);
                    if avail_stones < u64::from(need_stones) {
                        return Err(PlayerError::InsufficientItemCount {
                            template_id: 10_201,
                            required: u64::from(need_stones),
                            available: avail_stones,
                        });
                    }
                    p.consume_currency(CurrencyType::Copper, cost_copper, now_ts)?;
                    let mut delta = p.remove_item_by_template_with_delta(10_201, need_stones)?.1;
                    let mut new_lv = cur_lv;
                    let mut upserted = Vec::new();
                    let mut found = false;
                    for sm in p.formation.arming.values_mut() {
                        for it in sm.values_mut() {
                            if it.item_id == item_id {
                                let cur = it
                                    .va_item_text
                                    .get("reinforce_level")
                                    .and_then(PlayerJson::as_u64)
                                    .unwrap_or(1) as u32;
                                new_lv = cur.saturating_add(levels).min(max_lv);
                                it.va_item_text
                                    .insert("reinforce_level".into(), PlayerJson::from(new_lv));
                                let prev_cost = it
                                    .va_item_text
                                    .get("reinforce_cost")
                                    .and_then(PlayerJson::as_u64)
                                    .unwrap_or(0);
                                it.va_item_text.insert(
                                    "reinforce_cost".into(),
                                    PlayerJson::from(prev_cost.saturating_add(cost_copper)),
                                );
                                found = true;
                            }
                        }
                    }
                    if !found {
                        if let Some((bt, it_ref)) = p.inventory.get_by_item_id(item_id) {
                            let gid = it_ref.gid;
                            if let Some(it) =
                                p.inventory.bags.get_mut(&bt).and_then(|s| s.get_mut(&gid))
                            {
                                let cur = it
                                    .va_item_text
                                    .get("reinforce_level")
                                    .and_then(PlayerJson::as_u64)
                                    .unwrap_or(1) as u32;
                                new_lv = cur.saturating_add(levels).min(max_lv);
                                it.va_item_text
                                    .insert("reinforce_level".into(), PlayerJson::from(new_lv));
                                let prev_cost = it
                                    .va_item_text
                                    .get("reinforce_cost")
                                    .and_then(PlayerJson::as_u64)
                                    .unwrap_or(0);
                                it.va_item_text.insert(
                                    "reinforce_cost".into(),
                                    PlayerJson::from(prev_cost.saturating_add(cost_copper)),
                                );
                                upserted.push(it.clone());
                            }
                        }
                    }
                    p.recalculate_fight_force();
                    delta.merge(bag_delta_from_upserted(upserted));
                    Ok((delta, new_lv))
                },
                |updated, lv| {
                    vmap!(
                        "ret" => "ok",
                        "level" => lv as i32,
                        "reinforce_level" => lv as i32,
                        "cost_copper" => cost_copper,
                        "fight_force" => updated.fc,
                    )
                },
            )
        }

        "forge.armWashCancel" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_bag_only(
                |p| Ok((p.arm_wash_cancel(item_id)?, ())),
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.armWashTransfer" => {
            let (raw_src, raw_dst) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0));
            if raw_src <= 0 || raw_dst <= 0 {
                return rpc_err("item_not_found");
            }
            let Some((src_id, dst_id)) = ctx.store.get_player(uid).and_then(|p| {
                Some((
                    resolve_any_item_id(p, raw_src as u64)?,
                    resolve_any_item_id(p, raw_dst as u64)?,
                ))
            }) else {
                return rpc_err("item_not_found");
            };
            ctx.mutate_sync_ok(|p| p.arm_wash_transfer(src_id, dst_id, now_ts))
        }

        "forge.armOneKeyWash" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let target_star = arg_i64(req, 1).unwrap_or(5).clamp(1, 10) as u32;
            let use_gold = arg_i64(req, 2).is_some_and(|v| v > 0);
            ctx.mutate_sync(
                |p| {
                    let (last_wid, rolls, spent_15103, spent_copper, spent_gold, d) =
                        p.arm_one_key_wash(item_id, target_star, use_gold, now_ts)?;
                    Ok((d, (last_wid, rolls, spent_15103, spent_copper, spent_gold)))
                },
                |_, (last_wid, rolls, spent_15103, spent_copper, spent_gold)| {
                    let mut cost_entries: Vec<(String, Value)> = Vec::new();
                    if spent_15103 > 0 {
                        cost_entries.push((
                            "4".into(),
                            Value::map([("15103", Value::Int(spent_15103 as i32))]),
                        ));
                    }
                    if spent_copper > 0 {
                        cost_entries.push((
                            "1".into(),
                            Value::map([(
                                "0",
                                Value::Int(spent_copper.min(i32::MAX as u64) as i32),
                            )]),
                        ));
                    }
                    if spent_gold > 0 {
                        cost_entries.push((
                            "2".into(),
                            Value::map([("0", Value::Int(spent_gold.min(i32::MAX as u64) as i32))]),
                        ));
                    }
                    vmap!(
                        "cost" => Value::map(cost_entries),
                        "washNum" => rolls as i32,
                        "lastWashId" => last_wid as i32,
                    )
                },
            )
        }

        "forge.armWashRefresh" | "forge.armWashApply" | "forge.wash" => {
            let Ok(Some(raw_target)) =
                parse_optional_positive_u64(arg_val(req, 0), "item_not_found")
            else {
                return rpc_err("item_not_found");
            };
            let Some(item_id) = ctx
                .store
                .get_player(uid)
                .and_then(|p| resolve_any_item_id(p, raw_target))
            else {
                return rpc_err("item_not_found");
            };
            let apply = m == "forge.armWashApply";
            let (lock_mask, use_gold) = match m {
                "forge.armWashRefresh" => {
                    let cost_type = arg_i64(req, 1).unwrap_or(0);
                    if req.args.len() <= 2 && arg_val(req, 2).is_none() {
                        (0u32, cost_type > 0)
                    } else {
                        (cost_type.max(0) as u32, arg_i64(req, 2).unwrap_or(0) > 0)
                    }
                }
                _ => {
                    let mask = match parse_optional_nonneg_u32(arg_val(req, 1), "invalid_lock_mask")
                    {
                        Ok(opt) => opt.unwrap_or(0),
                        Err(code) => return rpc_err(code),
                    };
                    (mask, arg_i64(req, 2).unwrap_or(0) != 0)
                }
            };
            ctx.mutate_sync(
                |p| {
                    let (wid, wj, d) = p.arm_wash(item_id, apply, lock_mask, use_gold, now_ts)?;
                    Ok((d, (wid, wj)))
                },
                |_, (wid, wj)| {
                    if apply {
                        Value::String("ok".into())
                    } else if m == "forge.armWashRefresh" {
                        Value::Int(wid as i32)
                    } else {
                        player_json_to_amf3(&wj)
                    }
                },
            )
        }

        "forge.upgradeRune" | "forge.breakPet" | "forge.upgradeStarGodAnimal" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                Ok(match m {
                    "forge.upgradeRune" => p.upgrade_rune_vnsg2(item_id, now_ts)?.1,
                    "forge.breakPet" => p.break_pet_vnsg2(item_id, now_ts)?.1,
                    _ => p.upgrade_star_god_animal_vnsg2(item_id, now_ts)?.1,
                })
            })
        }

        "forge.reinforcePet" | "forge.reinforceGodAnimal" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let mut mat_pairs: Vec<(u64, u32)> = Vec::new();
            let num = match arg_val(req, 1) {
                Some(v @ (Value::Array { .. } | Value::Object(_))) => {
                    for entry in &value_as_list(v) {
                        let parts = value_as_list(entry);
                        if parts.len() >= 2 {
                            let mid = val_as_i64_loose(parts[0]).unwrap_or(0).max(0) as u64;
                            let cnt = val_as_i64_loose(parts[1]).unwrap_or(1).max(1) as u32;
                            if mid > 0 {
                                mat_pairs.push((mid, cnt));
                            }
                        } else {
                            let mid = val_as_i64_loose(entry).unwrap_or(0).max(0) as u64;
                            if mid > 0 {
                                mat_pairs.push((mid, 1));
                            }
                        }
                    }
                    1
                }
                other => match parse_optional_nonneg_u32(other, "invalid_reinforce_count") {
                    Ok(Some(n)) => n.clamp(1, 50),
                    Ok(None) => 1,
                    Err(code) => return rpc_err(code),
                },
            };
            let is_pet = m == "forge.reinforcePet";
            ctx.mutate_sync(
                |p| {
                    let (lv, exp, d) = if is_pet {
                        p.reinforce_pet_vnsg2(item_id, &mat_pairs, num, now_ts)?
                    } else {
                        p.reinforce_god_animal_vnsg2(item_id, &mat_pairs, num, now_ts)?
                    };
                    Ok((d, (lv, exp)))
                },
                |_, (lv, exp)| vmap!("newlv" => lv as i32, "exp" => exp, "itemCost" => Value::empty_array()),
            )
        }

        "forge.upgradePet" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    let (lv, d) = p.upgrade_pet_vnsg2(item_id, now_ts)?;
                    Ok((d, lv))
                },
                |_, lv| Value::Int(lv as i32),
            )
        }

        "forge.upgradeGodAnimal" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let mut mat_pairs: Vec<(u64, u32)> = Vec::new();
            let num = match arg_val(req, 1) {
                Some(v @ (Value::Array { .. } | Value::Object(_))) => {
                    let entries = value_as_list(v);
                    let mut total: u64 = 0;
                    for entry in &entries {
                        let parts = value_as_list(entry);
                        if parts.len() >= 2 {
                            let mid = val_as_i64_loose(parts[0]).unwrap_or(0).max(0) as u64;
                            let cnt = val_as_i64_loose(parts[1]).unwrap_or(1).max(1) as u32;
                            if mid > 0 {
                                mat_pairs.push((mid, cnt));
                            }
                            total = total.saturating_add(u64::from(cnt));
                        } else {
                            let val = val_as_i64_loose(entry).unwrap_or(0).max(0) as u64;
                            if val > 0 {
                                mat_pairs.push((val, 1));
                            }
                            total = total.saturating_add(1);
                        }
                    }
                    total.max(entries.len().max(1) as u64).min(50) as u32
                }
                other => match parse_optional_positive_u32(other, "invalid_upgrade_count") {
                    Ok(Some(n)) => n.min(50),
                    Ok(None) => 1,
                    Err(code) => return rpc_err(code),
                },
            };
            ctx.mutate_sync(
                |p| {
                    let (lv, exp, d) =
                        p.upgrade_god_animal_vnsg2(item_id, &mat_pairs, num, now_ts)?;
                    Ok((d, (lv, exp)))
                },
                |_, (lv, exp)| vmap!("newlv" => lv as i32, "exp" => exp),
            )
        }

        "forge.armRefineryLock" | "forge.armRefineryUnLock" => {
            let raw_target = arg_i64(req, 0).unwrap_or(0);
            if raw_target <= 0 {
                return rpc_err("item_not_found");
            }
            let lock = m == "forge.armRefineryLock";
            let mut bag_upserted = Vec::new();
            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                let item_id = resolve_any_item_id(p, raw_target as u64)
                    .ok_or_else(|| PlayerError::ItemNotFound("lock target missing".into()))?;
                if let Some((bt, it_ref)) = p.inventory.get_by_item_id(item_id) {
                    let gid = it_ref.gid;
                    if let Some(it) = p.inventory.bags.get_mut(&bt).and_then(|s| s.get_mut(&gid)) {
                        it.va_item_text
                            .insert("refineryLock".into(), PlayerJson::from(lock));
                        bag_upserted.push(it.clone());
                    }
                } else if let Some(it) = p
                    .formation
                    .iter_equipped_items_mut()
                    .find(|it| it.item_id == item_id)
                {
                    it.va_item_text
                        .insert("refineryLock".into(), PlayerJson::from(lock));
                }
                Ok(())
            }) {
                return rpc_err(map_player_err(e));
            }
            let delta = bag_delta_from_upserted(bag_upserted);
            let pushes = build_bag_delta_env(&delta, is_tm, now_i64)
                .into_iter()
                .collect();
            Some(Ok(PlayerRpcSuccess {
                ret: Value::String("ok".into()),
                caller_pushes: pushes,
                peer_pushes: Vec::new(),
                refresh_roles_pid: None,
            }))
        }

        "forge.reinforceTreasure" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let mat_ids = resolve_req_mat_ids(ctx.store, uid, req);
            ctx.mutate_sync(
                |p| {
                    let out = p.reinforce_treasure_vnsg2(item_id, &mat_ids, now_ts)?;
                    let d = out.bag_deltas.clone();
                    Ok((d, out))
                },
                |updated, out| {
                    vmap!(
                        "ret" => "ok",
                        "level" => out.level as i32,
                        "upLevel" => out.up_level as i32,
                        "up_level" => out.up_level as i32,
                        "exp" => out.exp as i32,
                        "fight_force" => updated.fc,
                    )
                },
            )
        }
        _ => None,
    }
}
