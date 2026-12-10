use super::ctx::*;
use super::mine::*;
use super::pvp_cross_modes::{build_pvp_combat_opponent, PvpGuardFallback};
use crate::bridge::{dto_to_amf3, player_json_to_amf3, u64_to_amf3};
use gserver_player::{
    BagDelta, BagType, CurrencyType, GodArmAction, JsonValue as PlayerJson, PlayerError,
};
use gserver_protocol::{RpcRequest, Value};
use std::collections::BTreeMap;

pub(super) fn try_handle_forge_mine_progression_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    match m {



        "forge.reinforceArm" | "forge.reinforce" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "invalid_forge_target") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let is_once = req
                .args
                .get(1)
                .and_then(|v| match v { Value::Bool(b) => Some(*b), _ => v.as_i64().map(|n| n <= 1) })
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
                        Value::map(steps.into_iter().map(|(id, st)| (id, player_json_to_amf3(&st.to_wire_json()))))
                    }
                },
            )
        }

        "forge.upgradeArmUpLevel" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "invalid_forge_target") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let levels = match parse_optional_positive_u32(arg_val(req, 1), "invalid_upgrade_levels") {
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
                    let consume = Value::map(consumed.into_iter().map(|(t, c)| (t.to_string(), Value::Int(c as i32))));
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
                let tid = k.parse::<u32>().ok().filter(|&t| t > 0).ok_or("invalid_material_tid")?;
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
                            if let Err(c) = insert_mat(k, v) { return rpc_err(c); }
                        }
                        if mat_map.is_empty() { return rpc_err("empty_material_map"); }
                    }
                    Value::Array { dense, assoc } => {
                        if !assoc.is_empty() {
                            for (k, v) in assoc {
                                if let Err(c) = insert_mat(k, v) { return rpc_err(c); }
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
                        let consume = Value::map(mat_map.iter().map(|(t, c)| (t.to_string(), Value::Int(*c as i32))));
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
                    p.consume_currency(CurrencyType::Copper, cost_copper, now_ts)?;
                    let mut new_lv = cur_lv;
                    let mut upserted = Vec::new();
                    let mut found = false;
                    for sm in p.formation.arming.values_mut() {
                        for it in sm.values_mut() {
                            if it.item_id == item_id {
                                let cur = it.va_item_text.get("reinforce_level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32;
                                new_lv = cur.saturating_add(levels).min(max_lv);
                                it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(new_lv));
                                let prev_cost = it.va_item_text.get("reinforce_cost").and_then(PlayerJson::as_u64).unwrap_or(0);
                                it.va_item_text.insert("reinforce_cost".into(), PlayerJson::from(prev_cost.saturating_add(cost_copper)));
                                found = true;
                            }
                        }
                    }
                    if !found {
                        if let Some((bt, it_ref)) = p.inventory.get_by_item_id(item_id) {
                            let gid = it_ref.gid;
                            if let Some(it) = p.inventory.bags.get_mut(&bt).and_then(|s| s.get_mut(&gid)) {
                                let cur = it.va_item_text.get("reinforce_level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32;
                                new_lv = cur.saturating_add(levels).min(max_lv);
                                it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(new_lv));
                                let prev_cost = it.va_item_text.get("reinforce_cost").and_then(PlayerJson::as_u64).unwrap_or(0);
                                it.va_item_text.insert("reinforce_cost".into(), PlayerJson::from(prev_cost.saturating_add(cost_copper)));
                                upserted.push(it.clone());
                            }
                        }
                    }
                    p.recalculate_fight_force();
                    Ok((bag_delta_from_upserted(upserted), new_lv))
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
                Some((resolve_any_item_id(p, raw_src as u64)?, resolve_any_item_id(p, raw_dst as u64)?))
            }) else {
                return rpc_err("item_not_found");
            };
            ctx.mutate_sync_ok(|p| p.arm_wash_transfer(src_id, dst_id))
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
                            Value::map([("0", Value::Int(spent_copper.min(i32::MAX as u64) as i32))]),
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
            let Ok(Some(raw_target)) = parse_optional_positive_u64(arg_val(req, 0), "item_not_found") else {
                return rpc_err("item_not_found");
            };
            let Some(item_id) = ctx.store.get_player(uid).and_then(|p| resolve_any_item_id(p, raw_target)) else {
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
                    let mask = match parse_optional_nonneg_u32(arg_val(req, 1), "invalid_lock_mask") {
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
            let num = match parse_optional_nonneg_u32(arg_val(req, 1), "invalid_reinforce_count") {
                Ok(Some(n)) => n.clamp(1, 50),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            let is_pet = m == "forge.reinforcePet";
            ctx.mutate_sync(
                |p| {
                    let (lv, exp, d) = if is_pet {
                        p.reinforce_pet_vnsg2(item_id, num, now_ts)?
                    } else {
                        p.reinforce_god_animal_vnsg2(item_id, num, now_ts)?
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
                    let (lv, exp, d) = p.upgrade_god_animal_vnsg2(item_id, &mat_pairs, num, now_ts)?;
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
                        it.va_item_text.insert("refineryLock".into(), PlayerJson::from(lock));
                        bag_upserted.push(it.clone());
                    }
                } else if let Some(it) = p
                    .formation
                    .iter_equipped_items_mut()
                    .find(|it| it.item_id == item_id)
                {
                    it.va_item_text.insert("refineryLock".into(), PlayerJson::from(lock));
                }
                Ok(())
            }) {
                return rpc_err(map_player_err(e));
            }
            let delta = bag_delta_from_upserted(bag_upserted);
            let pushes = build_bag_delta_env(&delta, is_tm, now_i64).into_iter().collect();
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

        "forge.upgradeTreasure"
        | "forge.oneKeyUpgradeTreasure"
        | "forge.evolveTreasure"
        | "forge.upgradeAwake"
        | "forge.oneKeyUpgradeAwake"
        | "awake.upgrade" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let is_treasure = m.ends_with("Treasure");
            let one_key = m.contains("oneKey");
            if is_treasure {
                ctx.mutate_sync(
                    |p| {
                        let out = p.upgrade_treasure_vnsg2(item_id, one_key, now_ts)?;
                        Ok((out.bag_deltas, out.progress_level))
                    },
                    |updated, plv| {
                        vmap!("ret" => "ok", "progress_level" => plv as i32, "level" => plv as i32, "fight_force" => updated.fc)
                    },
                )
            } else {
                ctx.mutate_sync(
                    |p| {
                        let out = p.upgrade_awake_vnsg2(item_id, one_key, now_ts)?;
                        Ok((out.bag_deltas, (out.reinforce_level, out.progress_level)))
                    },
                    |updated, (rlv, plv)| {
                        vmap!("ret" => "ok", "level" => plv as i32, "reinforce_level" => rlv as i32, "progress_level" => plv as i32, "fight_force" => updated.fc)
                    },
                )
            }
        }

        "forge.godArmOneKeyWash" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    let (wash, spent, d) = p.godarm_one_key_wash(item_id, now_ts)?;
                    Ok((d, (wash, spent)))
                },
                |_, (wash, spent)| {
                    let cost = if spent > 0 {
                        vmap!("19007" => spent as i32)
                    } else {
                        Value::map(Vec::<(&str, Value)>::new())
                    };
                    vmap!(
                        "cost" => cost,
                        "washInfo" => Value::dense_array(wash.into_iter().map(|v| Value::Int(v as i32)).collect()),
                    )
                },
            )
        }

        "forge.godArmCancelWash" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(|p| Ok((p.godarm_cancel_wash(item_id)?, ())), |_, ()| Value::String("ok".into()))
        }

        "forge.godArmLock" | "forge.godArmUnLock" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let locked = m == "forge.godArmLock";
            ctx.mutate_sync(|p| Ok((p.godarm_set_lock(item_id, locked)?, ())), |_, ()| Value::String("ok".into()))
        }

        "forge.godArmRealWash" | "forge.godArmOneKeyRealWash" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let slot_idx = arg_val(req, 1).and_then(Value::as_i64).unwrap_or(0).max(0) as usize;
            let one_key = m == "forge.godArmOneKeyRealWash";
            ctx.mutate_sync(
                |p| {
                    let (wid, used_gold, d) = p.godarm_real_wash(item_id, slot_idx, now_ts)?;
                    Ok((d, (wid, used_gold)))
                },
                |_, (wid, used_gold)| {
                    if one_key {
                        let cost = if used_gold {
                            Value::dense_array(vec![Value::Int(2), Value::Int(0), Value::Int(20)])
                        } else {
                            Value::dense_array(vec![Value::Int(4), Value::Int(19_011), Value::Int(1)])
                        };
                        vmap!(
                            "washId" => wid as i32,
                            "refreshNum" => 1,
                            "cost" => cost,
                        )
                    } else {
                        Value::Int(wid as i32)
                    }
                },
            )
        }

        "forge.godArmRealWashSave" | "forge.godArmRealWashCancel" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let slot_idx = arg_val(req, 1).and_then(Value::as_i64).unwrap_or(0).max(0) as usize;
            let save = m == "forge.godArmRealWashSave";
            ctx.mutate_sync(
                |p| Ok((p.godarm_real_wash_commit(item_id, slot_idx, save)?, ())),
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.godArmRealWashSwap" => {
            let src_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let raw_dst = arg_val(req, 1).and_then(Value::as_i64).unwrap_or(0);
            if raw_dst <= 0 {
                return rpc_err("item_not_found");
            }
            let Some(dst_id) = ctx.store.get_player(uid).and_then(|p| resolve_any_item_id(p, raw_dst as u64)) else {
                return rpc_err("item_not_found");
            };
            ctx.mutate_sync(|p| Ok((p.godarm_real_wash_swap(src_id, dst_id)?, ())), |_, ()| Value::String("ok".into()))
        }

        "forge.attachGemToGodArm" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let gem_id = arg_i64(req, 1).unwrap_or(0);
            if gem_id <= 0 {
                return rpc_err("item_not_found");
            }
            let slot_idx = arg_i64(req, 2).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| Ok((p.godarm_attach_gem(item_id, gem_id as u64, slot_idx)?, ())),
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.godArmUpgrade"
        | "forge.godArmEvolve"
        | "forge.godArmWash"
        | "forge.godArmReplaceWash"
        | "forge.godArmSaveWash"
        | "godarm.upgrade"
        | "godarm.evolve"
        | "godarm.wash"
        | "godarm.replaceWash" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let action = match m {
                "forge.godArmEvolve" | "godarm.evolve" => GodArmAction::Evolve,
                "forge.godArmWash" | "godarm.wash" => GodArmAction::Wash,
                "forge.godArmReplaceWash" | "forge.godArmSaveWash" | "godarm.replaceWash" => GodArmAction::ReplaceWash,
                _ => GodArmAction::Upgrade,
            };
            let is_ten = match arg_val(req, 1) {
                Some(Value::Bool(b)) => *b,
                other => match parse_optional_positive_u32(other, "invalid_wash_count") {
                    Ok(Some(n)) => n >= 10,
                    Ok(None) => false,
                    Err(code) => return rpc_err(code),
                },
            };
            ctx.mutate_sync(
                |p| {
                    let (j, d) = p.godarm_wash_upgrade(item_id, action, is_ten, now_ts)?;
                    Ok((d, j))
                },
                |_, j| match action {
                    GodArmAction::Wash => j
                        .get("godArm_last_wash")
                        .map(player_json_to_amf3)
                        .unwrap_or_else(|| player_json_to_amf3(&j)),
                    GodArmAction::ReplaceWash => j
                        .get("godArm_wash")
                        .map(player_json_to_amf3)
                        .unwrap_or_else(|| player_json_to_amf3(&j)),
                    _ => player_json_to_amf3(&j),
                },
            )
        }

        "forge.upgradeSpirit" | "spirit.upgrade" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    let (plv, d) = p.upgrade_spirit_vnsg2(item_id, now_ts)?;
                    Ok((d, plv))
                },
                |_, plv| vmap!("ret" => "ok", "level" => plv as i32, "progress_level" => plv as i32),
            )
        }

        "forge.reinforceSpirit"
        | "forge.reinforceSpiritOneKey"
        | "spirit.reinforce" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let mat_ids = resolve_req_mat_ids(ctx.store, uid, req);
            let default_exp = if m == "forge.reinforceSpiritOneKey" { 300 } else { 100 };
            let spirit_coin_exp = if mat_ids.is_empty() {
                let second_opt = arg_val(req, 1);
                if matches!(second_opt, Some(Value::Array { .. } | Value::Object(_))) {
                    default_exp
                } else {
                    match parse_optional_positive_u32(second_opt, "invalid_spirit_exp") {
                        Ok(Some(n)) if m == "forge.reinforceSpiritOneKey" && n <= 60 => u64::from(n) * 300,
                        Ok(Some(n)) => u64::from(n),
                        Ok(None) => default_exp,
                        Err(code) => return rpc_err(code),
                    }
                }
            } else {
                0
            };
            let prev_lv = ctx
                .store
                .get_player(uid)
                .and_then(|p| p.peek_item_anywhere(item_id).ok())
                .and_then(|(it, _)| it.va_item_text.get("reinforce_level").and_then(PlayerJson::as_u64))
                .unwrap_or(0) as u32;
            ctx.mutate_sync(
                |p| {
                    let out = p.reinforce_spirit_vnsg2(item_id, &mat_ids, spirit_coin_exp, now_ts)?;
                    let d = out.bag_deltas.clone();
                    Ok((d, out))
                },
                |_, out| {
                    vmap!(
                        "ret" => "ok",
                        "level" => out.level as i32,
                        "upLevel" => out.level.saturating_sub(prev_lv) as i32,
                        "exp" => out.exp as i32,
                        "total_exp" => out.total_exp as i32,
                    )
                },
            )
        }

        "exploreSoul.getInfo" => ctx.read_profile(|p| {
            let get_i32 = |k: &str, def: u64| p.raffle_state.get(k).and_then(PlayerJson::as_u64).unwrap_or(def) as i32;
            let cur_tid = get_i32("spirit_npc", 1).clamp(1, 5);
            let call_count = get_i32("spirit_call_count", 0);
            vmap!(
                "passTids" => Value::dense_array((1..=5).map(Value::Int).collect()),
                "points" => get_i32("spirit_points", 0),
                "failTid" => 0,
                "curTid" => cur_tid,
                "curAttackTid" => 0,
                "attackBeginTime" => 0,
                "count" => get_i32("spirit_count", 1),
                "callCount" => call_count,
                "use_free_count" => get_i32("spirit_use_free", 0),
                "npc" => cur_tid,
                "gold_times" => call_count,
            )
        }),

        "exploreSoul.call" => {
            let call_id = arg_val(req, 0).and_then(Value::as_i64).unwrap_or(4).clamp(1, 5) as u32;
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, 200, now_ts)?;
                    p.raffle_state.insert("spirit_npc".into(), PlayerJson::from(call_id));
                    let cc = p.raffle_state.get("spirit_call_count").and_then(PlayerJson::as_u64).unwrap_or(0).saturating_add(1);
                    p.raffle_state.insert("spirit_call_count".into(), PlayerJson::from(cc));
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "exploreSoul.attack" => {
            let gp = ctx.gameplay.players_map(ctx.is_tm).get(&uid).cloned().unwrap_or_else(|| {
                let p = ctx.store.get_player(uid).expect("exists");
                crate::bridge::profile_to_gameplay_state_with_store(p, Some(ctx.data_store))
            });
            let team1 = gserver_gameplay::battle_copy::extract_player_combat_units(&gp);
            let team2 = gserver_gameplay::battle_copy::build_stage_team2(300_000, 9_300_000, gp.level);
            let u1 = gserver_gameplay::battle_copy::build_user_battle_dto(uid, &gp.uname, gp.level, gp.vip, gp.fight_force(), gp.utid);
            let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(0, "PreySpirit", gp.level, 0, 100_000, 109);
            let dto = gserver_gameplay::battle_copy::build_attack_server_dto(300_000, true, &team1, &team2, u1, u2, &[]);
            rpc_ok(dto_to_amf3(&dto, false))
        }

        "exploreSoul.pass" => {
            let is_win = !matches!(arg_val(req, 0), Some(Value::Bool(false)));
            ctx.read_profile(|p| {
                let cur_tid = p.raffle_state.get("spirit_npc").and_then(PlayerJson::as_u64).unwrap_or(1).clamp(1, 5) as i32;
                vmap!("result" => is_win, "nextTid" => cur_tid)
            })
        }

        "exploreSoul.exploreNums" => {
            let req_num = match parse_optional_positive_u32(arg_val(req, 0), "invalid_explore_count") {
                Ok(Some(n)) => n.min(20),
                Ok(None) => 20,
                Err(code) => return rpc_err(code),
            };
            let is_guanyu = matches!(arg_val(req, 1), Some(Value::Bool(true)));
            ctx.mutate_sync(
                |p| {
                    let max_grids = p.inventory.grid_max_num.get(&BagType::Spirit).copied().unwrap_or_else(|| BagType::Spirit.default_max_grids());
                    let used = p.inventory.bags.get(&BagType::Spirit).map_or(0, |b| b.len() as u32);
                    let actual = req_num.min(max_grids.saturating_sub(used)).max(1);
                    let mut st = (p.raffle_state.get("spirit_npc").and_then(PlayerJson::as_u64).unwrap_or(1) as u32).clamp(1, 5);
                    let mut explore_list = Vec::with_capacity(actual as usize);
                    for _ in 0..actual {
                        if is_guanyu && st < 4 { st = 4; }
                        explore_list.push(Value::Int(st as i32));
                        st = if st >= 5 { 1 } else { st + 1 };
                    }
                    let out = p.explore_soul(actual, false, false, now_ts)?;
                    let cnt = p.raffle_state.get("spirit_count").and_then(PlayerJson::as_u64).unwrap_or(0).saturating_add(u64::from(actual));
                    p.raffle_state.insert("spirit_count".into(), PlayerJson::from(cnt));
                    let use_free = p.raffle_state.get("spirit_use_free").and_then(PlayerJson::as_u64).unwrap_or(0);
                    let d = out.bag_deltas.clone();
                    Ok((d, (out, use_free, explore_list)))
                },
                |_, (out, use_free, explore_list)| {
                    let drop_arr: Vec<Value> = out
                        .created_spirits
                        .iter()
                        .map(|i| vmap!("item" => Value::map([(i.item_template_id.to_string(), Value::Int(1))])))
                        .collect();
                    vmap!(
                        "cost" => Value::dense_array(vec![Value::dense_array(vec![Value::Int(1), u64_to_amf3(out.copper_spent)])]),
                        "useFreeCount" => use_free as i32,
                        "nextTid" => out.npc_stage as i32,
                        "drop" => Value::dense_array(drop_arr),
                        "autoCallNum" => 0,
                        "exploreList" => Value::dense_array(explore_list),
                    )
                },
            )
        }

        "exploreSoul.explore"
        | "exploreSoul.quickExplore"
        | "exploreSoul.huntSoul"
        | "exploreSoul.callHighNpc" => {
            let quick = m == "exploreSoul.quickExplore";
            let use_gold = m == "exploreSoul.callHighNpc";
            let times = if quick {
                5
            } else {
                match parse_optional_positive_u32(arg_val(req, 0), "invalid_explore_count") {
                    Ok(Some(n)) => n.min(10),
                    Ok(None) => 1,
                    Err(code) => return rpc_err(code),
                }
            };
            ctx.mutate_sync(
                |p| {
                    let out = p.explore_soul(times, quick, use_gold, now_ts)?;
                    let cnt = p.raffle_state.get("spirit_count").and_then(PlayerJson::as_u64).unwrap_or(0).saturating_add(u64::from(times));
                    p.raffle_state.insert("spirit_count".into(), PlayerJson::from(cnt));
                    let use_free = p.raffle_state.get("spirit_use_free").and_then(PlayerJson::as_u64).unwrap_or(0).saturating_add(1).min(5);
                    p.raffle_state.insert("spirit_use_free".into(), PlayerJson::from(use_free));
                    let d = out.bag_deltas.clone();
                    Ok((d, (out, use_free)))
                },
                |_, (out, use_free)| {
                    let items_arr: Vec<Value> = out.created_spirits.iter().map(|i| Value::Int(i.item_template_id as i32)).collect();
                    let mut drop_map: BTreeMap<String, i32> = BTreeMap::new();
                    for sp in &out.created_spirits {
                        *drop_map.entry(sp.item_template_id.to_string()).or_insert(0) += 1;
                    }
                    let drop_dto = vmap!("item" => Value::map(drop_map.into_iter().map(|(k, v)| (k, Value::Int(v)))));
                    vmap!(
                        "ret" => "ok",
                        "nextTid" => out.npc_stage as i32,
                        "useFreeCount" => use_free as i32,
                        "drop" => drop_dto.clone(),
                        "dropRet" => drop_dto,
                        "cost" => Value::empty_array(),
                        "explore" => Value::empty_array(),
                        "quailtyNum" => Value::empty_array(),
                        "npc" => out.npc_stage as i32,
                        "spirit_coin" => out.spirit_coin_gained,
                        "items" => Value::dense_array(items_arr),
                    )
                },
            )
        }





        "mine.getSelfInfo" | "worldMine.getMyInfo" => {
            let (state_key, is_cs) = mine_state_key(m);
            let Some(caller_snapshot) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            let shared_pits =
                load_shared_mine_pits(ctx.store, is_cs, is_tm, now_ts, Some((caller_snapshot, state_key)));
            let self_arr: Vec<Value> = shared_pits
                .values()
                .filter(|pit| pit.get("occupant_uid").and_then(PlayerJson::as_u64) == Some(uid))
                .map(|pit| build_shared_mine_pit_dto(ctx.store, pit, is_cs, state_key))
                .collect();
            let ret = if is_cs {
                vmap!("teamId" => 1, "room_id" => 1, "selfInfo" => Value::dense_array(self_arr))
            } else {
                vmap!("selfInfo" => Value::dense_array(self_arr))
            };
            rpc_ok(ret)
        }

        "mine.getMyPageInfo" | "mine.getPageInfo" | "worldMine.getMyPageInfo" | "worldMine.getPageInfo" => {
            let (state_key, is_cs) = mine_state_key(m);
            let is_my = m.ends_with(".getMyPageInfo");
            let Some(caller_snapshot) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            let shared_pits =
                load_shared_mine_pits(ctx.store, is_cs, is_tm, now_ts, Some((caller_snapshot, state_key)));
            let mut page_ids = Vec::new();
            if is_my {
                let req_field = arg_i64(req, 0).unwrap_or(1);
                let default_page = req
                    .args
                    .get(1)
                    .and_then(val_as_i64_loose)
                    .filter(|&id| id > 0)
                    .unwrap_or(if req_field == 2 { 2001 } else { 1001 });
                let first_cap = shared_pits
                    .values()
                    .filter(|pit| pit.get("occupant_uid").and_then(PlayerJson::as_u64) == Some(uid))
                    .filter_map(|pit| pit.get("page").and_then(PlayerJson::as_i64))
                    .find(|&id| id > 0 && ((req_field == 2 && id >= 2000) || (req_field != 2 && id < 2000)));
                page_ids.push(first_cap.unwrap_or(default_page));
            } else {
                if let Some(first) = req.args.first() {
                    match first {
                        Value::Array { dense, assoc } => {
                            for v in dense.iter().chain(assoc.iter().map(|(_, v)| v)) {
                                if let Some(id) = val_as_i64_loose(v).filter(|&id| id > 0) {
                                    page_ids.push(id);
                                }
                            }
                        }
                        v => {
                            if let Some(id) = val_as_i64_loose(v).filter(|&id| id > 0) {
                                page_ids.push(id);
                            }
                        }
                    }
                }
                if page_ids.is_empty() {
                    page_ids.push(1001);
                }
            }
            let out_pages = page_ids
                .into_iter()
                .map(|pid| {
                    let pos_dense: Vec<Value> = shared_pits
                        .values()
                        .filter(|pit| pit.get("page").and_then(PlayerJson::as_i64).unwrap_or(0) == pid)
                        .map(|pit| build_shared_mine_pit_dto(ctx.store, pit, is_cs, state_key))
                        .collect();
                    (pid.to_string(), Value::dense_array(pos_dense))
                })
                .collect();
            rpc_ok(Value::Array { dense: Vec::new(), assoc: out_pages })
        }

        "mine.getTechInfo" | "worldMine.getTechInfo" => {
            let (state_key, _) = mine_state_key(m);
            ctx.read_profile(|p| {
                let st = p.va_config.get(state_key);
                let cap_time = st.and_then(|v| v.get("capture_time")).and_then(PlayerJson::as_u64).unwrap_or(0);
                let opened: Vec<Value> = st
                    .and_then(|v| v.get("opened_tech"))
                    .and_then(PlayerJson::as_array)
                    .map(|arr| arr.iter().filter_map(PlayerJson::as_i64).map(|id| Value::Int(id as i32)).collect())
                    .unwrap_or_default();
                vmap!("capture_time" => cap_time, "opened_tech" => Value::dense_array(opened))
            })
        }

        "mine.openTech" | "worldMine.openTech" => {
            let (state_key, _) = mine_state_key(m);
            let tech_id = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p.va_config.get(state_key).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut opened: Vec<u32> = st
                        .get("opened_tech")
                        .and_then(PlayerJson::as_array)
                        .map(|arr| arr.iter().filter_map(PlayerJson::as_u64).map(|v| v as u32).collect())
                        .unwrap_or_default();
                    if !opened.contains(&tech_id) {
                        p.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;
                        opened.push(tech_id);
                    }
                    st.insert("opened_tech".into(), PlayerJson::Array(opened.into_iter().map(PlayerJson::from).collect()));
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "mine.quickSearch" | "worldMine.quickSearch" => {
            let (state_key, is_cs) = mine_state_key(m);
            let page_id: i64 = if arg_i64(req, 0).unwrap_or(1) == 2 { 2001 } else { 1001 };
            let Some(caller_snapshot) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            let shared_pits =
                load_shared_mine_pits(ctx.store, is_cs, is_tm, now_ts, Some((caller_snapshot, state_key)));
            let pos_dense: Vec<Value> = shared_pits
                .values()
                .filter(|pit| pit.get("page").and_then(PlayerJson::as_i64).unwrap_or(0) == page_id)
                .map(|pit| build_shared_mine_pit_dto(ctx.store, pit, is_cs, state_key))
                .collect();
            rpc_ok(vmap!(
                "ret" => "ok",
                "pageInfo" => Value::map([(page_id.to_string(), Value::dense_array(pos_dense))])
            ))
        }

        "mine.getEnemyInfo" | "worldMine.getEnemyInfo" => {
            let (state_key, _) = mine_state_key(m);
            ctx.read_profile(|p| {
                p.va_config
                    .get(state_key)
                    .and_then(|v| v.get("enemies"))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array)
            })
        }

        "mine.getAllReport" | "worldMine.getAllReport" => {
            let (state_key, _) = mine_state_key(m);
            ctx.read_profile(|p| {
                p.va_config
                    .get(state_key)
                    .and_then(|v| v.get("reports"))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array)
            })
        }

        "mine.attack"
        | "worldMine.attack"
        | "mine.grabPit"
        | "mine.robPit"
        | "mine.occupyPit"
        | "worldMine.grabPit"
        | "worldMine.robPit"
        | "worldMine.occupyPit" => {
            let (state_key, is_cs) = mine_state_key(m);
            let page = arg_i64(req, 0).unwrap_or(1001).max(1) as u32;
            let position = arg_i64(req, 1).unwrap_or(1).clamp(1, 9) as u32;
            let max_caps = if is_cs { 1usize } else { 2usize };
            let key = format!("{page}_{position}");

            let (mut shared_pits, attacker_name, attacker_pid, attacker_sid, attacker_lv, attacker_eff_fc, team1, u1) = {
                let Some(caller_ref) = ctx.store.get_player(uid) else {
                    return rpc_err("player_missing");
                };
                let pits = load_shared_mine_pits(ctx.store, is_cs, is_tm, now_ts, Some((caller_ref, state_key)));
                let (team1, gp_lv, gp_fc) = if let Some(gp) = ctx
                    .gameplay
                    .players_map(ctx.is_tm)
                    .get(&caller_ref.uid)
                    .or_else(|| ctx.gameplay.players_map(ctx.is_tm).get(&uid))
                {
                    (
                        gserver_gameplay::battle_copy::extract_player_combat_units(gp),
                        gp.level,
                        gp.fight_force(),
                    )
                } else {
                    let gp = crate::bridge::profile_to_gameplay_state_with_store(caller_ref, Some(ctx.data_store));
                    let units = gserver_gameplay::battle_copy::extract_player_combat_units(&gp);
                    (units, gp.level, gp.fight_force())
                };
                let eff_fc = caller_ref.fc.max(gp_fc);
                let dto1 = gserver_gameplay::battle_copy::build_user_battle_dto_with_utid(
                    uid,
                    &caller_ref.uname,
                    caller_ref.utid,
                    caller_ref.level,
                    caller_ref.vip,
                    eff_fc,
                    caller_ref.dress_id,
                );
                (
                    pits,
                    caller_ref.uname.clone(),
                    caller_ref.pid.parse::<i64>().unwrap_or(uid as i64).max(0) as u64,
                    caller_ref.server_id.max(1),
                    gp_lv,
                    eff_fc,
                    team1,
                    dto1,
                )
            };

            let existing_pit = shared_pits.get(&key).cloned();
            let prev_owner_uid = existing_pit
                .as_ref()
                .and_then(|pit| pit.get("occupant_uid").and_then(PlayerJson::as_u64))
                .unwrap_or(0);

            if prev_owner_uid == uid {
                return rpc_ok_ret("already_owner");
            }
            if let Some(ref pit) = existing_pit {
                let protect_until = pit.get("protect_time").and_then(PlayerJson::as_u64).unwrap_or(0);
                if prev_owner_uid > 0 && protect_until > now_ts {
                    return rpc_ok_ret("protected");
                }
            }

            let my_active_caps = shared_pits
                .values()
                .filter(|pit| pit.get("occupant_uid").and_then(PlayerJson::as_u64) == Some(uid))
                .count();
            if my_active_caps >= max_caps {
                return rpc_ok_ret("capture_limit");
            }

            let guard_spec = if let Some(pit) = existing_pit.as_ref().filter(|_| prev_owner_uid > 0) {
                let def_lv = (pit.get("level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32).max(1);
                let dfc = pit.get("fight_force").and_then(PlayerJson::as_u64).unwrap_or(1_000);
                let def_name = pit.get("uname").and_then(PlayerJson::as_str).unwrap_or("ChủMỏ");
                let def_utid = pit.get("utid").and_then(PlayerJson::as_u64).unwrap_or(1) as u32;
                PvpGuardFallback {
                    dto_uid: prev_owner_uid,
                    stronghold_id: 100_101,
                    hid_base: 8_600_000 + u64::from(position),
                    uname: def_name,
                    utid: Some(def_utid),
                    level: def_lv,
                    fight_force: dfc,
                    dress_id: 0,
                }
            } else {
                let guard_lv = attacker_lv.saturating_sub(2).max(1);
                let dfc = (attacker_eff_fc / 2).max(500);
                PvpGuardFallback {
                    dto_uid: 0,
                    stronghold_id: 100_101,
                    hid_base: 9_400_000 + u64::from(position),
                    uname: "Thủ Vệ Mỏ",
                    utid: None,
                    level: guard_lv,
                    fight_force: dfc,
                    dress_id: 0,
                }
            };
            let opp = build_pvp_combat_opponent(
                ctx,
                prev_owner_uid,
                8_500_000 + u64::from(position) * 10,
                guard_spec,
            );
            let (team2, u2, defender_fc) = (opp.team, opp.user_dto, opp.fight_force);

            let brid = ctx.gameplay.copy.alloc_brid();
            let sim = gserver_gameplay::battle_copy::simulate_battle_with_extra(
                brid,
                true,
                &team1,
                &team2,
                u1,
                u2,
                &[],
                BTreeMap::new(),
            );
            ctx.gameplay.copy.record_battle(sim.clone());

            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                p.consume_currency(CurrencyType::Execution, 5, now_ts)?;
                if sim.is_win {
                    let mut st = p.va_config.get(state_key).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let caps = st
                        .entry("captures".into())
                        .or_insert_with(PlayerJson::empty_object)
                        .as_object_mut()
                        .expect("object");
                    caps.insert(
                        key.clone(),
                        PlayerJson::Object(BTreeMap::from([
                            ("page".into(), PlayerJson::from(page)),
                            ("position".into(), PlayerJson::from(position)),
                            ("begin_time".into(), PlayerJson::from(now_ts)),
                            ("extend_num".into(), PlayerJson::from(0u32)),
                        ])),
                    );
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                }
                Ok(())
            }) {
                return rpc_err(map_player_err(e));
            }

            let mut peer_pushes = Vec::new();
            let extra = if sim.is_win {

                if prev_owner_uid > 0 && prev_owner_uid != uid && ctx.store.get_player(prev_owner_uid).is_some() {
                    let _ = ctx.store.mutate_player(prev_owner_uid, now_ts, |prev_p| {
                        let mut pst = prev_p
                            .va_config
                            .get(state_key)
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        if let Some(old_cap) = pst
                            .get_mut("captures")
                            .and_then(PlayerJson::as_object_mut)
                            .and_then(|c| c.remove(&key))
                        {
                            let bt = old_cap.get("begin_time").and_then(PlayerJson::as_u64).unwrap_or(now_ts);
                            let elapsed = now_ts.saturating_sub(bt).clamp(30, MINE_DEFAULT_DURATION_SECS);
                            prev_p.grant_currency(CurrencyType::Copper, 25_000 + elapsed.saturating_mul(50), now_ts);
                        }
                        let mut enemies = pst
                            .get("enemies")
                            .and_then(PlayerJson::as_array).map(<[PlayerJson]>::to_vec)
                            .unwrap_or_default();
                        push_capped_history(
                            &mut enemies,
                            PlayerJson::Object(BTreeMap::from([
                                ("uid".into(), PlayerJson::from(uid)),
                                ("pid".into(), PlayerJson::from(attacker_pid)),
                                ("server_id".into(), PlayerJson::from(attacker_sid)),
                                ("uname".into(), PlayerJson::from(attacker_name)),
                                ("page".into(), PlayerJson::from(page)),
                                ("position".into(), PlayerJson::from(position)),
                                ("attack_num".into(), PlayerJson::from(1u32)),
                                ("update_time".into(), PlayerJson::from(now_ts)),
                            ])),
                        );
                        pst.insert("enemies".into(), PlayerJson::Array(enemies));
                        prev_p.va_config.insert(state_key.into(), PlayerJson::Object(pst));
                        Ok(())
                    });
                }

                let dto = {
                    let updated = ctx.store.get_player(uid).expect("exists");
                    let bonus = mine_tech_bonus(updated.va_config.get(state_key));
                    if let PlayerJson::Object(rec) =
                        build_shared_pit_record(updated, uid, page, position, now_ts, 0, 0, bonus)
                    {
                        shared_pits.insert(key.clone(), rec);
                    }
                    build_mine_capture_dto_ext(
                        updated,
                        uid,
                        is_cs,
                        bonus,
                        page as i32,
                        position as i32,
                        now_ts,
                        0,
                        0,
                    )
                };
                save_shared_mine_pits(ctx.store, is_cs, is_tm, &shared_pits, now_ts);
                if prev_owner_uid > 0 && prev_owner_uid != uid {
                    peer_pushes.push((prev_owner_uid, mine_refresh_push(is_cs, is_tm, dto.clone(), now_i64)));
                }
                vec![mine_refresh_push(is_cs, is_tm, dto, now_i64)]
            } else {
                Vec::new()
            };

            let (fight_ret_bytes, battle_bytes) = sim.to_both_report_bytes();
            let is_win = sim.is_win;
            ctx.finish_sync(None, &[], true, extra, peer_pushes, false, |_| {
                vmap!(
                    "ret" => "ok",
                    "is_win" => is_win,
                    "result" => i32::from(is_win),
                    "brid" => brid,
                    "fight_force" => defender_fc,
                    "battleRecord" => Value::ByteArray(battle_bytes),
                    "fightRet" => Value::ByteArray(fight_ret_bytes),
                )
            })
        }

        "mine.endCapture" | "worldMine.endCapture" => {
            let (state_key, is_cs) = mine_state_key(m);
            let page = arg_i64(req, 0).unwrap_or(1001).max(1) as u32;
            let position = arg_i64(req, 1).unwrap_or(1).clamp(1, 9) as u32;
            let key = format!("{page}_{position}");

            let mut shared_pits = {
                let Some(caller_ref) = ctx.store.get_player(uid) else {
                    return rpc_err("player_missing");
                };
                load_shared_mine_pits(ctx.store, is_cs, is_tm, now_ts, Some((caller_ref, state_key)))
            };
            let owned_pit = shared_pits
                .get(&key)
                .filter(|pit| pit.get("occupant_uid").and_then(PlayerJson::as_u64) == Some(uid))
                .cloned();
            let Some(pit) = owned_pit else {
                return rpc_ok_ret("not_owner");
            };

            shared_pits.remove(&key);
            save_shared_mine_pits(ctx.store, is_cs, is_tm, &shared_pits, now_ts);

            let bt = pit.get("begin_time").and_then(PlayerJson::as_u64).unwrap_or(now_ts);
            let ext = pit.get("extend_num").and_then(PlayerJson::as_u64).unwrap_or(0);
            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                let mut st = p.va_config.get(state_key).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                if let Some(caps) = st.get_mut("captures").and_then(PlayerJson::as_object_mut) {
                    caps.remove(&key);
                }
                let elapsed = now_ts
                    .saturating_sub(bt)
                    .max(60)
                    .min(14_400u64.saturating_mul(ext.saturating_add(1)));
                let prev_ct = st.get("capture_time").and_then(PlayerJson::as_u64).unwrap_or(0);
                st.insert("capture_time".into(), PlayerJson::from(prev_ct.saturating_add(elapsed)));
                p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                p.grant_currency(CurrencyType::Copper, 50_000 + elapsed.saturating_mul(100), now_ts);
                Ok(())
            }) {
                return rpc_err(map_player_err(e));
            }
            let extra = vec![mine_refresh_push(
                is_cs,
                is_tm,
                build_mine_clear_dto(is_cs, page as i32, position as i32),
                now_i64,
            )];
            ctx.finish_sync(None, &[], true, extra, Vec::new(), false, |_| vmap!("ret" => "ok"))
        }

        "mine.extend" | "worldMine.extend" => {
            let (state_key, is_cs) = mine_state_key(m);
            let page = arg_i64(req, 0).unwrap_or(1001).max(1) as u32;
            let position = arg_i64(req, 1).unwrap_or(1).clamp(1, 9) as u32;
            let key = format!("{page}_{position}");

            let mut shared_pits = {
                let Some(caller_ref) = ctx.store.get_player(uid) else {
                    return rpc_err("player_missing");
                };
                load_shared_mine_pits(ctx.store, is_cs, is_tm, now_ts, Some((caller_ref, state_key)))
            };
            let Some(mut pit) = shared_pits
                .get(&key)
                .filter(|pit| pit.get("occupant_uid").and_then(PlayerJson::as_u64) == Some(uid))
                .cloned()
            else {
                return rpc_ok_ret("not_owner");
            };
            let cur_ext = pit.get("extend_num").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
            if cur_ext >= 3 {
                return rpc_ok_ret("extend_limit");
            }
            let bt_out = pit.get("begin_time").and_then(PlayerJson::as_u64).unwrap_or(now_ts);
            let next_ext = cur_ext + 1;

            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                p.consume_currency(CurrencyType::Gold, 20, now_ts)?;
                let mut st = p.va_config.get(state_key).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                let caps = st
                    .entry("captures".into())
                    .or_insert_with(PlayerJson::empty_object)
                    .as_object_mut()
                    .expect("object");
                let entry = caps
                    .entry(key.clone())
                    .or_insert_with(|| {
                        PlayerJson::Object(BTreeMap::from([
                            ("page".into(), PlayerJson::from(page)),
                            ("position".into(), PlayerJson::from(position)),
                            ("begin_time".into(), PlayerJson::from(bt_out)),
                        ]))
                    })
                    .as_object_mut()
                    .expect("object");
                entry.insert("extend_num".into(), PlayerJson::from(next_ext));
                p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                Ok(())
            }) {
                return rpc_err(map_player_err(e));
            }

            pit.insert("extend_num".into(), PlayerJson::from(next_ext));
            shared_pits.insert(key, pit);
            save_shared_mine_pits(ctx.store, is_cs, is_tm, &shared_pits, now_ts);

            let updated = ctx.store.get_player(uid).expect("exists");
            let bonus = mine_tech_bonus(updated.va_config.get(state_key));
            let dto = build_mine_capture_dto_ext(
                updated,
                uid,
                is_cs,
                bonus,
                page as i32,
                position as i32,
                bt_out,
                0,
                next_ext as i32,
            );
            let extra = vec![mine_refresh_push(is_cs, is_tm, dto, now_i64)];
            ctx.finish_sync(None, &[], true, extra, Vec::new(), false, |_| vmap!("ret" => "ok"))
        }

        "mine.getGuildMine" | "worldMine.getGuildMine" => {
            let (state_key, is_cs) = mine_state_key(m);
            let req_field = arg_i64(req, 0).unwrap_or(1);
            let Some(caller_snapshot) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            let shared_pits =
                load_shared_mine_pits(ctx.store, is_cs, is_tm, now_ts, Some((caller_snapshot, state_key)));
            let mut counts: BTreeMap<i64, i32> = BTreeMap::new();
            if caller_snapshot.guild_id > 0 {
                for pit in shared_pits.values() {
                    if pit.get("guild_id").and_then(PlayerJson::as_u64) == Some(caller_snapshot.guild_id) {
                        if let Some(page) = pit.get("page").and_then(PlayerJson::as_i64) {
                            if (req_field == 2 && page >= 2000) || (req_field != 2 && page < 2000) {
                                *counts.entry(page).or_insert(0) += 1;
                            }
                        }
                    }
                }
            }
            rpc_ok(Value::Array {
                dense: Vec::new(),
                assoc: counts.into_iter().map(|(page, cnt)| (page.to_string(), Value::Int(cnt))).collect(),
            })
        }

        "mine.getMineByUid" | "worldMine.getMineByServerIdAndPid" => {
            let (state_key, is_cs) = mine_state_key(m);
            let target_id = arg_i64(req, usize::from(is_cs))
                .filter(|&v| v > 0)
                .map_or(uid, |v| v as u64);
            let seed = ctx.store.get_player(target_id).or_else(|| ctx.store.get_player(uid));
            let shared_pits = load_shared_mine_pits(
                ctx.store,
                is_cs,
                is_tm,
                now_ts,
                seed.map(|p| (p, state_key)),
            );
            let mut arr = Vec::new();
            for pit in shared_pits.values() {
                let occ_uid = pit.get("occupant_uid").and_then(PlayerJson::as_u64).unwrap_or(0);
                let occ_pid = pit.get("pid").and_then(PlayerJson::as_u64).unwrap_or(0);
                if occ_uid == target_id || (is_cs && occ_pid == target_id) {
                    arr.push(vmap!(
                        "page" => pit.get("page").and_then(PlayerJson::as_i64).unwrap_or(1001) as i32,
                        "position" => pit.get("position").and_then(PlayerJson::as_i64).unwrap_or(1) as i32,
                    ));
                }
            }
            rpc_ok(Value::dense_array(arr))
        }

        "worldMine.getFormationData" => {
            let target_uid = arg_i64(req, 2)
                .or_else(|| arg_i64(req, 1))
                .filter(|&v| v > 0)
                .map_or(uid, |v| v as u64);
            let p = ctx
                .store
                .get_player(target_uid)
                .or_else(|| ctx.store.find_uid_by_pid(&target_uid.to_string()).and_then(|u| ctx.store.get_player(u)))
                .or_else(|| ctx.store.get_player(uid))
                .expect("exists");
            rpc_ok(player_json_to_amf3(&p.to_vnsg2_other_position_info()))
        }




        "castle.levelUp" => ctx.mutate_sync_user(
            |p| {
                p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                let next_lv = (p.va_config.get("castle_level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32).saturating_add(1);
                p.set_user_config("castle_level", PlayerJson::from(next_lv))?;
                Ok(next_lv)
            },
            |_, lv| vmap!("ret" => "ok", "level" => lv as i32),
        ),

        "copy.fetchFresherReward" => {
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            let already_done = cur.va_config.get("fresher_reward_claimed").and_then(PlayerJson::as_bool) == Some(true)
                || cur.va_config.get("fresher_reward_index").and_then(PlayerJson::as_u64).unwrap_or(0) >= 2;
            if already_done {
                ctx.gameplay.copy.set_fresher_reward_index(uid, 2);
                return rpc_err("already_claimed");
            }
            ctx.mutate_sync(
                |p| {
                    p.grant_currency(CurrencyType::Gold, 500, now_ts);
                    p.grant_currency(CurrencyType::Copper, 50_000, now_ts);
                    let (_, delta) = p.add_item_with_delta(33_014, 1, now_ts)?;
                    p.set_user_config("fresher_reward_index", PlayerJson::from(2u32))?;
                    p.set_user_config("fresher_reward_claimed", PlayerJson::Bool(true))?;
                    Ok((delta, ()))
                },
                |_, ()| vmap!("ret" => "ok", "fresherRewardIndex" => 2, "gold" => 500, "copper" => 50_000),
            )
        }

        "activityStarPlayOpen.getInfo" => ctx.read_profile(|p| {
            if p.act_star_claimed.is_empty() {
                Value::empty_array()
            } else {
                Value::map(p.act_star_claimed.iter().map(|&id| (id.to_string(), Value::Bool(true))))
            }
        }),

        "activityStarPlayOpen.receiveGift" => {
            let Some(gift_id) = parse_positive_u32_arg(req.args.first()) else { return rpc_err("invalid_gift_id") };
            let Some(tier) = ACT_STAR_GIFT_TIERS.iter().find(|t| t.id == gift_id) else { return rpc_err("invalid_gift_id") };
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            if cur.act_star_claimed.contains(&gift_id) { return rpc_err("already_claimed"); }
            if cur.level < tier.req_level { return rpc_err("level_not_enough"); }

            ctx.mutate_sync(
                |p| {
                    if p.act_star_claimed.contains(&gift_id) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    if p.level < tier.req_level {
                        return Err(PlayerError::InvalidParameter("level_not_enough".into()));
                    }
                    if tier.gold > 0 { p.grant_currency(CurrencyType::Gold, tier.gold, now_ts); }
                    if tier.copper > 0 { p.grant_currency(CurrencyType::Copper, tier.copper, now_ts); }
                    let mut delta = BagDelta::new();
                    for &(tid, count) in tier.items {
                        delta.merge(p.add_item_with_delta(tid, count, now_ts)?.1);
                    }
                    p.act_star_claimed.push(gift_id);
                    p.act_star_claimed.sort_unstable();
                    p.act_star_claimed.dedup();
                    Ok((delta, ()))
                },
                |_, ()| {
                    let mut reward_triplets = Vec::new();
                    if tier.gold > 0 {
                        reward_triplets.push(Value::dense_array(vec![Value::Int(2), Value::Int(0), u64_to_amf3(tier.gold)]));
                    }
                    if tier.copper > 0 {
                        reward_triplets.push(Value::dense_array(vec![Value::Int(1), Value::Int(0), u64_to_amf3(tier.copper)]));
                    }
                    let mut item_drop_entries = Vec::new();
                    for &(tid, count) in tier.items {
                        reward_triplets.push(Value::dense_array(vec![Value::Int(4), Value::Int(tid as i32), Value::Int(count as i32)]));
                        item_drop_entries.push((tid.to_string(), Value::Int(count as i32)));
                    }
                    vmap!(
                        "ret" => "ok",
                        "id" => gift_id as i32,
                        "reward" => Value::dense_array(reward_triplets),
                        "drop" => vmap!("gold" => tier.gold, "copper" => tier.copper, "item" => Value::map(item_drop_entries)),
                    )
                },
            )
        }

        "activityStarPlaySignOpen.getInfo" => ctx.read_profile(|p| {
            let maked = if p.act_star_sign_claimed.is_empty() {
                Value::empty_array()
            } else {
                Value::map(p.act_star_sign_claimed.iter().map(|&lv| (lv.to_string(), Value::Bool(true))))
            };
            vmap!("maked" => maked)
        }),

        "activityStarPlaySignOpen.receiveReward" => {
            let Some(req_lv) = parse_positive_u32_arg(req.args.first()).filter(|lv| ACT_STAR_SIGN_LEVELS.contains(lv)) else {
                return rpc_err("invalid_level_tier");
            };
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            if cur.act_star_sign_claimed.contains(&req_lv) { return rpc_err("already_claimed"); }
            if cur.level < req_lv { return rpc_err("level_not_enough"); }

            ctx.mutate_sync(
                |p| {
                    p.grant_currency(CurrencyType::Gold, 100, now_ts);
                    let (_, delta) = p.add_item_with_delta(17_002, 5, now_ts)?;
                    p.act_star_sign_claimed.push(req_lv);
                    p.act_star_sign_claimed.sort_unstable();
                    p.act_star_sign_claimed.dedup();
                    Ok((delta, ()))
                },
                |_, ()| {
                    vmap!(
                        "ret" => "ok",
                        "lv" => req_lv as i32,
                        "reward" => Value::dense_array(vec![
                            Value::dense_array(vec![Value::Int(2), Value::Int(0), Value::Int(100)]),
                            Value::dense_array(vec![Value::Int(4), Value::Int(17_002), Value::Int(5)]),
                        ]),
                    )
                },
            )
        }





        "soulGeneral.getInfo" => ctx.read_profile(|p| {
            let st = p.va_config.get("soul_general").and_then(PlayerJson::as_object);
            let get_i32 = |k: &str, def: i64| {
                st.and_then(|m| m.get(k)).and_then(PlayerJson::as_i64).unwrap_or(def) as i32
            };

            let cur_id = get_i32("current_id", 1).clamp(1, 5);
            vmap!(
                "current_id" => cur_id,
                "free_refresh_num" => get_i32("free_refresh_num", 0).max(0),
                "buy_refresh_num" => get_i32("buy_refresh_num", 0).max(0),
                "attack_num" => get_i32("attack_num", 0).max(0),
                "buy_attack_num" => get_i32("buy_attack_num", 0).max(0),
                "skip" => get_i32("skip", 0).clamp(0, 1),
            )
        }),

        "soulGeneral.refresh" => ctx.mutate_sync_user(
            |p| {
                let mut st = p
                    .va_config
                    .get("soul_general")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                let cur = st
                    .get("current_id")
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(1)
                    .clamp(1, 5) as u32;
                let next_id = (cur % 5) + 1;
                let free_used = st
                    .get("free_refresh_num")
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0)
                    .max(0) as u32;
                if free_used < 5 {
                    st.insert("free_refresh_num".into(), PlayerJson::from(free_used + 1));
                } else {
                    let buy_used = st
                        .get("buy_refresh_num")
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0)
                        .max(0) as u32;
                    st.insert("buy_refresh_num".into(), PlayerJson::from(buy_used + 1));
                }
                st.insert("current_id".into(), PlayerJson::from(next_id));
                p.va_config.insert("soul_general".into(), PlayerJson::Object(st));
                Ok(next_id)
            },
            |_, next_id| vmap!("ret" => "ok", "newId" => next_id as i32, "current_id" => next_id as i32),
        ),

        "soulGeneral.buyAttackNum" => {
            let add_n = arg_i64(req, 0).unwrap_or(1).clamp(1, 50) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p
                        .va_config
                        .get("soul_general")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let prev = st
                        .get("buy_attack_num")
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0)
                        .max(0) as u32;
                    st.insert("buy_attack_num".into(), PlayerJson::from(prev.saturating_add(add_n)));
                    p.va_config.insert("soul_general".into(), PlayerJson::Object(st));
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "soulGeneral.setIsSkip" => {
            let skip = arg_i64(req, 0).unwrap_or(0).clamp(0, 1) as u32;
            ctx.mutate_quiet(|p| {
                let mut st = p
                    .va_config
                    .get("soul_general")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                st.insert("skip".into(), PlayerJson::from(skip));
                p.va_config.insert("soul_general".into(), PlayerJson::Object(st));
                Ok(Value::String("ok".into()))
            })
        }

        "soulGeneral.attack" => {
            let gp = ctx.gameplay.players_map(ctx.is_tm).get(&uid).cloned().unwrap_or_else(|| {
                let p = ctx.store.get_player(uid).expect("exists");
                crate::bridge::profile_to_gameplay_state_with_store(p, Some(ctx.data_store))
            });
            let team1 = gserver_gameplay::battle_copy::extract_player_combat_units(&gp);
            let team2 = gserver_gameplay::battle_copy::build_stage_team2(300_000, 9_300_000, gp.level);
            let u1 = gserver_gameplay::battle_copy::build_user_battle_dto(
                uid, &gp.uname, gp.level, gp.vip, gp.fight_force(), gp.utid,
            );
            let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                0, "SoulGeneral", gp.level, 0, 100_000, 109,
            );
            let battle_dto = gserver_gameplay::battle_copy::build_attack_server_dto(
                300_000, true, &team1, &team2, u1, u2, &[],
            );
            let record_val = dto_to_amf3(&battle_dto, false)
                .get_field("fightStr")
                .cloned()
                .unwrap_or_else(|| Value::String(String::new()));
            ctx.mutate_sync(
                |p| {
                    let mut st = p
                        .va_config
                        .get("soul_general")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let cur = st
                        .get("current_id")
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(1)
                        .clamp(1, 5) as u32;
                    let next_id = (cur % 5) + 1;
                    let atk = st
                        .get("attack_num")
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0)
                        .max(0) as u32;
                    st.insert("attack_num".into(), PlayerJson::from(atk + 1));
                    st.insert("current_id".into(), PlayerJson::from(next_id));
                    p.va_config.insert("soul_general".into(), PlayerJson::Object(st));
                    p.grant_currency(CurrencyType::Copper, 10_000, now_ts);
                    Ok((BagDelta::new(), next_id))
                },
                |_, next_id| {
                    vmap!(
                        "ret" => "ok",
                        "state" => 1,
                        "curId" => next_id as i32,
                        "record" => record_val,
                        "drop" => vmap!("copper" => 10_000i32, "item" => Value::empty_array()),
                    )
                },
            )
        }

        "generalBook.getInfo" => ctx.read_profile(|p| {


            let books = p.va_config.get("general_book").and_then(PlayerJson::as_object);
            Value::map((1..=3u32).map(|book_id| {
                let k = book_id.to_string();
                let sub = books.and_then(|m| m.get(&k)).and_then(PlayerJson::as_object);
                let lv = sub
                    .and_then(|s| s.get("level"))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0)
                    .max(0) as i32;
                let total_exp = sub
                    .and_then(|s| s.get("total_exp"))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0)
                    .max(0) as i32;
                let star_exp = sub
                    .and_then(|s| s.get("star_exp"))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array);
                (
                    k,
                    vmap!("level" => lv, "total_exp" => total_exp, "star_exp" => star_exp),
                )
            }))
        }),

        "generalBook.levelUpUseItem" | "generalBook.levelUpByStar" => {
            let book_id = arg_i64(req, 0).unwrap_or(1).clamp(1, 3) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut books = p
                        .va_config
                        .get("general_book")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let k = book_id.to_string();
                    let mut sub = books
                        .get(&k)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let next_lv = sub
                        .get("level")
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0)
                        .max(0)
                        .saturating_add(1) as u32;
                    let next_exp = sub
                        .get("total_exp")
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0)
                        .max(0)
                        .saturating_add(100) as u32;
                    sub.insert("level".into(), PlayerJson::from(next_lv));
                    sub.insert("total_exp".into(), PlayerJson::from(next_exp));
                    books.insert(k, PlayerJson::Object(sub));
                    p.va_config.insert("general_book".into(), PlayerJson::Object(books));
                    p.recalculate_fight_force();
                    Ok((next_lv, next_exp))
                },
                |_, (lv, exp)| {
                    vmap!(
                        "ret" => "ok",
                        "level" => lv as i32,
                        "total_exp" => exp as i32,
                        "star_exp" => Value::empty_array(),
                    )
                },
            )
        }

        "job.getInfo" => ctx.read_profile(|p| {


            let st = p.va_config.get("job_state").and_then(PlayerJson::as_object);
            let job_id = st
                .and_then(|m| m.get("job"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(1)
                .max(1) as i32;
            let lv = st
                .and_then(|m| m.get("level"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(0)
                .max(0) as i32;
            let name_id = st
                .and_then(|m| m.get("name"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(i64::from(job_id))
                .max(1) as i32;
            let va_skill = st
                .and_then(|m| m.get("va_skill"))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            let va_equip = st
                .and_then(|m| m.get("va_equip"))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            vmap!(
                "job" => job_id,
                "level" => lv,
                "name" => name_id,
                "va_skill" => va_skill,
                "va_equip" => va_equip,
            )
        }),

        "job.upgrade"
        | "job.setName"
        | "job.getSkill"
        | "job.upgradeSkill"
        | "job.setSkill"
        | "job.unLoad"
        | "job.resetSkill" => {
            let a0 = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let a1 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p
                        .va_config
                        .get("job_state")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    match m {
                        "job.upgrade" => {
                            let mut job_id = st.get("job").and_then(PlayerJson::as_i64).unwrap_or(1).max(1) as u32;
                            let mut lv = st.get("level").and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                            lv += 1;
                            if lv >= 3 && job_id < 87 {
                                job_id += 1;
                                lv = 0;
                            }
                            st.insert("job".into(), PlayerJson::from(job_id));
                            st.insert("level".into(), PlayerJson::from(lv));
                            st.insert("name".into(), PlayerJson::from(job_id));
                        }
                        "job.setName" => {
                            st.insert("name".into(), PlayerJson::from(a0.min(87)));
                        }
                        "job.getSkill" | "job.upgradeSkill" => {
                            let mut sk = st
                                .get("va_skill")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            let k = a0.to_string();
                            let cur = sk.get(&k).and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                            sk.insert(k, PlayerJson::from(cur + 1));
                            st.insert("va_skill".into(), PlayerJson::Object(sk));
                        }
                        "job.setSkill" => {
                            let mut eq = st
                                .get("va_equip")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            eq.insert(a0.to_string(), PlayerJson::from(a1));
                            st.insert("va_equip".into(), PlayerJson::Object(eq));
                        }
                        "job.unLoad" => {
                            let mut eq = st
                                .get("va_equip")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            eq.remove(&a0.to_string());
                            st.insert("va_equip".into(), PlayerJson::Object(eq));
                        }
                        _ => {
                            let mut sk = st
                                .get("va_skill")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            sk.insert(a0.to_string(), PlayerJson::from(1u32));
                            st.insert("va_skill".into(), PlayerJson::Object(sk));
                        }
                    }
                    p.va_config.insert("job_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "halidom.getInfo" => ctx.read_profile(|p| {
            let st = p.va_config.get("halidom_state").and_then(PlayerJson::as_object);
            let cur = st
                .and_then(|m| m.get("current"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(1)
                .max(1) as i32;
            let info_arr: Vec<Value> = st
                .and_then(|m| m.get("halidomInfo"))
                .and_then(PlayerJson::as_object)
                .map(|m| {
                    m.iter()
                        .map(|(k, v)| {
                            let mut obj = v.as_object().cloned().unwrap_or_default();
                            let hid = obj
                                .get("halidomId")
                                .or_else(|| obj.get("id"))
                                .and_then(PlayerJson::as_u64)
                                .or_else(|| k.parse::<u64>().ok())
                                .unwrap_or(1) as u32;
                            obj.insert("halidomId".into(), PlayerJson::from(hid));
                            obj.insert("id".into(), PlayerJson::from(hid));
                            player_json_to_amf3(&PlayerJson::Object(obj))
                        })
                        .collect()
                })
                .unwrap_or_default();
            vmap!("current" => cur, "halidomInfo" => Value::dense_array(info_arr))
        }),

        "halidom.leave" | "halidom.composeHaildom" => {
            let hid = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p
                        .va_config
                        .get("halidom_state")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    if m == "halidom.leave" {
                        st.insert("current".into(), PlayerJson::from(hid));
                    } else {
                        let mut info = st
                            .get("halidomInfo")
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        info.entry(hid.to_string()).or_insert_with(|| {
                            PlayerJson::Object(BTreeMap::from([
                                ("halidomId".into(), PlayerJson::from(hid)),
                                ("id".into(), PlayerJson::from(hid)),
                                ("level".into(), PlayerJson::from(1u32)),
                                ("progress".into(), PlayerJson::from(0u32)),
                                ("va_gem".into(), PlayerJson::empty_object()),
                                ("wash_attr".into(), PlayerJson::empty_object()),
                            ]))
                        });
                        st.insert("halidomInfo".into(), PlayerJson::Object(info));
                    }
                    p.va_config.insert("halidom_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "statue.getInfo" => ctx.read_profile(|p| {
            p.va_config
                .get("statue_state")
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array)
        }),

        "statue.light" | "statue.break" | "statue.upgrade" => {
            let sid = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p
                        .va_config
                        .get("statue_state")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let k = sid.to_string();
                    let mut row = st
                        .get(&k)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_else(|| {
                            BTreeMap::from([
                                ("id".into(), PlayerJson::from(sid)),
                                ("level".into(), PlayerJson::from(0u32)),
                                ("star".into(), PlayerJson::from(0u32)),
                            ])
                        });
                    if m == "statue.upgrade" {
                        let star = row.get("star").and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                        row.insert("star".into(), PlayerJson::from(star.saturating_add(1).min(10)));
                    } else if m == "statue.light" {
                        let lv = row.get("level").and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                        let mut attr = row
                            .get("attr")
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        for (ak, step) in [("1", 500u32), ("9", 100), ("4", 60), ("5", 60)] {
                            let cur = attr.get(ak).and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                            attr.insert(ak.into(), PlayerJson::from(cur.saturating_add(step)));
                        }
                        row.insert("attr".into(), PlayerJson::Object(attr));
                        row.insert("level".into(), PlayerJson::from(lv.min(3)));
                    } else {
                        let lv = row.get("level").and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                        row.insert("level".into(), PlayerJson::from(lv.saturating_add(1).min(3)));
                    }
                    let out_json = PlayerJson::Object(row);
                    st.insert(k, out_json.clone());
                    p.va_config.insert("statue_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok(out_json)
                },
                |_, out_json| player_json_to_amf3(&out_json),
            )
        }

        "beauty.getInfo" => ctx.read_profile(|p| {
            let st = p.va_config.get("beauty_state").and_then(PlayerJson::as_object);
            let get_i32 = |k: &str, def: i64| {
                st.and_then(|m| m.get(k)).and_then(PlayerJson::as_i64).unwrap_or(def) as i32
            };
            let sub_amf = |k: &str| {
                st.and_then(|m| m.get(k))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array)
            };
            vmap!(
                "red_charm_point" => get_i32("red_charm_point", 0),
                "gold_charm_point" => get_i32("gold_charm_point", 0),
                "dark_gold_charm_point" => get_i32("dark_gold_charm_point", 0),
                "purple_gold_charm_point" => get_i32("purple_gold_charm_point", 0),
                "color_gold_charm_point" => get_i32("color_gold_charm_point", 0),
                "nirvana_gold_charm_point" => get_i32("nirvana_gold_charm_point", 0),
                "red_background_pic" => get_i32("red_background_pic", -1),
                "gold_background_pic" => get_i32("gold_background_pic", -1),
                "dark_gold_background_pic" => get_i32("dark_gold_background_pic", -1),
                "purple_gold_background_pic" => get_i32("purple_gold_background_pic", -1),
                "color_gold_background_pic" => get_i32("color_gold_background_pic", -1),
                "nirvana_gold_background_pic" => get_i32("nirvana_gold_background_pic", -1),
                "va_skill" => sub_amf("va_skill"),
                "va_reset" => sub_amf("va_reset"),
                "va_reel" => sub_amf("va_reel"),
                "keepsake_info" => sub_amf("keepsake_info"),
            )
        }),

        "beauty.upgradeReel"
        | "beauty.upgradeSkill"
        | "beauty.setBackgroud"
        | "beauty.resetSkill"
        | "beauty.forge"
        | "beauty.upgrade"
        | "beauty.star"
        | "beauty.quality" => {
            let id_arg = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            ctx.mutate_quiet(|p| {
                let mut st = p
                    .va_config
                    .get("beauty_state")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                let k = id_arg.to_string();
                match m {
                    "beauty.upgradeReel" => {
                        let mut sub = st.get("va_reel").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        let cur = sub.get(&k).and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                        sub.insert(k, PlayerJson::from(cur + 1));
                        st.insert("va_reel".into(), PlayerJson::Object(sub));
                    }
                    "beauty.upgradeSkill" => {
                        let mut sub = st.get("va_skill").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        let cur = sub.get(&k).and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                        sub.insert(k, PlayerJson::from(cur + 1));
                        st.insert("va_skill".into(), PlayerJson::Object(sub));
                    }
                    "beauty.setBackgroud" => {
                        st.insert("red_background_pic".into(), PlayerJson::from(id_arg));
                    }
                    "beauty.resetSkill" => {
                        let mut sub = st.get("va_skill").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        sub.insert(k, PlayerJson::from(0u32));
                        st.insert("va_skill".into(), PlayerJson::Object(sub));
                    }
                    _ => {
                        let mut ks = st.get("keepsake_info").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        let mut item = ks.get(&k).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        let field = match m {
                            "beauty.forge" => "forge",
                            "beauty.upgrade" => "upgrade",
                            "beauty.star" => "star",
                            _ => "up_quality_num",
                        };
                        let cur = item.get(field).and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                        item.insert(field.into(), PlayerJson::from(cur + 1));
                        ks.insert(k, PlayerJson::Object(item));
                        st.insert("keepsake_info".into(), PlayerJson::Object(ks));
                    }
                }
                p.va_config.insert("beauty_state".into(), PlayerJson::Object(st));
                Ok(Value::String("ok".into()))
            })
        }

        "newswap.getSwapCountryNum" => ctx.read_profile(|p| {
            let used = p
                .va_config
                .get("swap_country_num")
                .and_then(PlayerJson::as_i64)
                .unwrap_or(0)
                .max(0) as i32;
            Value::Int(used)
        }),

        _ => None,
    }
}
