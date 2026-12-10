//! Complete persisted RPC handlers for extended equipment & gear progression subsystems:
//! TopAnimal, Brochure & BrochureStrategy, SoulJade, SoulStone, YanWu, SoulSkill,
//! BingFu, BingShu, ArmHouse, Halidom upgrades, Counsellor & CounsellorEquip,
//! Protection, TM BeastTemple, and Book star-up/reset (Main + Time Machine).

use std::collections::BTreeMap;

use gserver_player::{
    BagDelta, BagItem, BagType, CurrencyType, JsonValue as PlayerJson, PlayerError, PlayerProfile,
};
use gserver_protocol::{RpcRequest, Value};

use super::ctx::*;
use crate::bridge::player_json_to_amf3;

fn mutate_item_anywhere<T>(
    p: &mut PlayerProfile,
    item_id: u64,
    f: impl FnOnce(&mut BagItem) -> T,
) -> Result<(T, BagDelta), PlayerError> {
    if let Some(gid) = resolve_bag_gid(p, item_id) {
        if let Some(bt) = BagType::from_gid(gid) {
            if let Some(it) = p.inventory.bags.get_mut(&bt).and_then(|s| s.get_mut(&gid)) {
                let res = f(it);
                let snap = it.clone();
                p.recalculate_fight_force();
                return Ok((res, bag_delta_from_upserted(vec![snap])));
            }
        }
    }
    let equipped_res = p
        .formation
        .iter_equipped_items_mut()
        .find(|it| it.item_id == item_id || (it.gid > 0 && u64::from(it.gid) == item_id))
        .map(f);
    if let Some(res) = equipped_res {
        p.recalculate_fight_force();
        return Ok((res, BagDelta::new()));
    }
    Err(PlayerError::ItemNotFound(item_id.to_string()))
}

fn va_u32_p(it: &BagItem, key: &str, default: u32) -> u32 {
    it.va_item_text
        .get(key)
        .and_then(PlayerJson::as_u64)
        .map_or(default, |v| v as u32)
}

fn equip_nested_slot(
    p: &mut PlayerProfile,
    target_map: fn(&mut PlayerProfile) -> &mut BTreeMap<u8, BTreeMap<u8, BagItem>>,
    pos: u8,
    slot: u8,
    item_id: u64,
    now_ts: u64,
) -> Result<BagDelta, PlayerError> {
    let gid = resolve_bag_gid(p, item_id)
        .ok_or_else(|| PlayerError::ItemNotFound(item_id.to_string()))?;
    let (taken, mut delta) = p.remove_item_by_gid_with_delta(gid, 1)?;
    let mut equipped_item = taken;
    equipped_item.item_num = 1;
    let prev = target_map(p)
        .entry(pos)
        .or_default()
        .insert(slot, equipped_item);
    if let Some(old_it) = prev {
        if let Ok((_, add_d)) = p.add_item_with_delta(old_it.item_template_id, 1, now_ts) {
            delta.merge(add_d);
        }
    }
    p.recalculate_fight_force();
    Ok(delta)
}

fn unequip_nested_slot(
    p: &mut PlayerProfile,
    target_map: fn(&mut PlayerProfile) -> &mut BTreeMap<u8, BTreeMap<u8, BagItem>>,
    pos: u8,
    slot: u8,
    now_ts: u64,
) -> Result<BagDelta, PlayerError> {
    let removed = target_map(p).get_mut(&pos).and_then(|m| m.remove(&slot));
    let mut delta = BagDelta::new();
    if let Some(old_it) = removed {
        let (_, add_d) = p.add_item_with_delta(old_it.item_template_id, 1, now_ts)?;
        delta.merge(add_d);
    }
    p.recalculate_fight_force();
    Ok(delta)
}

fn transfer_nested_slot(
    p: &mut PlayerProfile,
    target_map: fn(&mut PlayerProfile) -> &mut BTreeMap<u8, BTreeMap<u8, BagItem>>,
    from_pos: u8,
    from_slot: u8,
    to_pos: u8,
    to_slot: u8,
) {
    let map = target_map(p);
    let a = map.get_mut(&from_pos).and_then(|m| m.remove(&from_slot));
    let b = map.get_mut(&to_pos).and_then(|m| m.remove(&to_slot));
    if let Some(it) = a {
        map.entry(to_pos).or_default().insert(to_slot, it);
    }
    if let Some(it) = b {
        map.entry(from_pos).or_default().insert(from_slot, it);
    }
    p.recalculate_fight_force();
}

fn equip_flat_slot(
    p: &mut PlayerProfile,
    target_map: fn(&mut PlayerProfile) -> &mut BTreeMap<u8, BagItem>,
    pos: u8,
    item_id: u64,
    now_ts: u64,
) -> Result<BagDelta, PlayerError> {
    let gid = resolve_bag_gid(p, item_id)
        .ok_or_else(|| PlayerError::ItemNotFound(item_id.to_string()))?;
    let (mut taken, mut delta) = p.remove_item_by_gid_with_delta(gid, 1)?;
    taken.item_num = 1;
    if let Some(old_it) = target_map(p).insert(pos, taken) {
        if let Ok((_, add_d)) = p.add_item_with_delta(old_it.item_template_id, 1, now_ts) {
            delta.merge(add_d);
        }
    }
    p.recalculate_fight_force();
    Ok(delta)
}

fn unequip_flat_slot(
    p: &mut PlayerProfile,
    target_map: fn(&mut PlayerProfile) -> &mut BTreeMap<u8, BagItem>,
    pos: u8,
    now_ts: u64,
) -> Result<BagDelta, PlayerError> {
    let mut delta = BagDelta::new();
    if let Some(old_it) = target_map(p).remove(&pos) {
        let (_, add_d) = p.add_item_with_delta(old_it.item_template_id, 1, now_ts)?;
        delta.merge(add_d);
    }
    p.recalculate_fight_force();
    Ok(delta)
}

fn transfer_flat_slot(
    p: &mut PlayerProfile,
    target_map: fn(&mut PlayerProfile) -> &mut BTreeMap<u8, BagItem>,
    from_pos: u8,
    to_pos: u8,
) {
    let map = target_map(p);
    let a = map.remove(&from_pos);
    let b = map.remove(&to_pos);
    if let Some(it) = a {
        map.insert(to_pos, it);
    }
    if let Some(it) = b {
        map.insert(from_pos, it);
    }
    p.recalculate_fight_force();
}

fn handle_bing_collection_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
    va_key: &'static str,
) -> RpcResult {
    let action = m.split('.').nth(1).unwrap_or("");
    if action == "getInfo" {
        return ctx.read_profile(|p| {
            let Some(entries) = p.va_config.get(va_key).and_then(PlayerJson::as_object) else {
                return Value::empty_array();
            };
            let arr: Vec<Value> = entries
                .iter()
                .map(|(k, v)| {
                    let mut obj = v.as_object().cloned().unwrap_or_default();
                    let tid = obj
                        .get("tid")
                        .or_else(|| obj.get("id"))
                        .and_then(PlayerJson::as_u64)
                        .or_else(|| k.parse::<u64>().ok())
                        .unwrap_or(1) as u32;
                    obj.insert("tid".into(), PlayerJson::from(tid));
                    obj.insert("id".into(), PlayerJson::from(tid));
                    obj.entry("level".into())
                        .or_insert_with(|| PlayerJson::from(1u32));
                    obj.entry("exp".into())
                        .or_insert_with(|| PlayerJson::from(0u32));
                    obj.entry("star".into())
                        .or_insert_with(|| PlayerJson::from(0u32));
                    obj.entry("pos".into())
                        .or_insert_with(|| PlayerJson::from(0u32));
                    player_json_to_amf3(&PlayerJson::Object(obj))
                })
                .collect();
            Value::dense_array(arr)
        });
    }
    let id_or_pos = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
    let arg1 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
    ctx.mutate_sync_user(
        |p| {
            let mut entries = p
                .va_config
                .get(va_key)
                .and_then(PlayerJson::as_object)
                .cloned()
                .unwrap_or_default();
            let key = id_or_pos.to_string();
            let mut entry = entries
                .get(&key)
                .and_then(PlayerJson::as_object)
                .cloned()
                .unwrap_or_else(|| {
                    BTreeMap::from([
                        ("tid".into(), PlayerJson::from(id_or_pos)),
                        ("id".into(), PlayerJson::from(id_or_pos)),
                        ("level".into(), PlayerJson::from(1u32)),
                        ("exp".into(), PlayerJson::from(0u32)),
                        ("star".into(), PlayerJson::from(0u32)),
                        ("pos".into(), PlayerJson::from(0u32)),
                    ])
                });
            let mut lv = entry.get("level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32;
            let mut exp = entry.get("exp").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
            match action {
                "compose" => {}
                "levelUp" => {
                    let steps = arg1.clamp(1, 50);
                    lv = lv.saturating_add(steps).min(100);
                    exp = exp.saturating_add(steps.saturating_mul(100));
                    entry.insert("level".into(), PlayerJson::from(lv));
                    entry.insert("exp".into(), PlayerJson::from(exp));
                }
                "addStar" | "upgrade" => {
                    let st = entry.get("star").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    entry.insert(
                        "star".into(),
                        PlayerJson::from(st.saturating_add(1).min(10)),
                    );
                }
                "equip" => {
                    for v in entries.values_mut() {
                        if let Some(o) = v.as_object_mut() {
                            if o.get("pos").and_then(PlayerJson::as_u64) == Some(u64::from(arg1)) {
                                o.insert("pos".into(), PlayerJson::from(0u32));
                            }
                        }
                    }
                    entry.insert("pos".into(), PlayerJson::from(arg1));
                }
                "unload" => {
                    let mut unloaded = false;
                    for v in entries.values_mut() {
                        if let Some(o) = v.as_object_mut() {
                            if o.get("pos").and_then(PlayerJson::as_u64)
                                == Some(u64::from(id_or_pos))
                            {
                                o.insert("pos".into(), PlayerJson::from(0u32));
                                unloaded = true;
                            }
                        }
                    }
                    if unloaded {
                        p.va_config
                            .insert(va_key.into(), PlayerJson::Object(entries));
                        p.recalculate_fight_force();
                        return Ok((lv, exp));
                    }
                    entry.insert("pos".into(), PlayerJson::from(0u32));
                }
                "transfer" => {
                    for v in entries.values_mut() {
                        if let Some(o) = v.as_object_mut() {
                            let cur = o.get("pos").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                            if cur == id_or_pos {
                                o.insert("pos".into(), PlayerJson::from(arg1));
                            } else if cur == arg1 {
                                o.insert("pos".into(), PlayerJson::from(id_or_pos));
                            }
                        }
                    }
                    p.va_config
                        .insert(va_key.into(), PlayerJson::Object(entries));
                    p.recalculate_fight_force();
                    return Ok((lv, exp));
                }
                "reborn" => {
                    lv = 1;
                    exp = 0;
                    entry.insert("level".into(), PlayerJson::from(1u32));
                    entry.insert("exp".into(), PlayerJson::from(0u32));
                    entry.insert("star".into(), PlayerJson::from(0u32));
                }
                _ => {}
            }
            entries.insert(key, PlayerJson::Object(entry));
            p.va_config
                .insert(va_key.into(), PlayerJson::Object(entries));
            p.recalculate_fight_force();
            Ok((lv, exp))
        },
        |_, (lv, exp)| match action {
            "levelUp" => vmap!("level" => lv as i32, "exp" => exp as i32),
            "reborn" => Value::empty_array(),
            _ => Value::String("ok".into()),
        },
    )
}

pub(super) fn try_handle_gear_subsystem_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    let uid = ctx.uid;
    let now_ts = ctx.now_ts;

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
                        p.consume_currency(CurrencyType::Copper, 2_000, now_ts)?;
                        exp_gain = 100;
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
                        st.insert("brochure_strategy_level".into(), PlayerJson::from(lv.saturating_add(1).min(100)));
                    } else {
                        let mut map = st.get("va_brochure_strategy").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        let cur = map.get(&idx.to_string()).and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                        let step = if m == "brochureStrategy.oneKeyEvolve" { 5 } else { 1 };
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
            ctx.mutate_sync_ok(|p| {
                let (_, d) = mutate_item_anywhere(p, item_id, |it| {
                    let next = va_u32_p(it, "wash_pos_num", 2).saturating_add(1).min(6);
                    it.va_item_text.insert("wash_pos_num".into(), PlayerJson::from(next));
                })?;
                Ok(d)
            })
        }
        "forge.upgradeSoulJadeQiGift" | "forge.upgradeSoulPowerGift" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let gift_id = arg_i64(req, 1).unwrap_or(1).max(1).to_string();
            ctx.mutate_sync_ok(|p| {
                let (_, d) = mutate_item_anywhere(p, item_id, |it| {
                    let mut g = it
                        .va_item_text
                        .get("qi_gift")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let cur = g.get(&gift_id).and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    g.insert(gift_id, PlayerJson::from(cur.saturating_add(1).min(20)));
                    it.va_item_text.insert("qi_gift".into(), PlayerJson::Object(g));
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
        "yanWu.addYanWuSoul" | "yanWu.removeYanWuSoul" | "yanWu.transferYanWuSoul" => {
            let a0 = arg_i64(req, 0).unwrap_or(0).max(0) as u64;
            let a1 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            let a2 = arg_i64(req, 2).unwrap_or(0).max(0) as u64;
            ctx.mutate_sync_ok(|p| {
                let Some(item_id) = resolve_any_item_id(p, a0) else {
                    return Ok(BagDelta::new());
                };
                let mut delta = BagDelta::new();
                if m == "yanWu.addYanWuSoul" && a2 > 0 {
                    if let Some(gid) = resolve_bag_gid(p, a2) {
                        let (soul, d) = p.remove_item_by_gid_with_delta(gid, 1)?;
                        delta.merge(d);
                        let (_, d2) = mutate_item_anywhere(p, item_id, |it| {
                            let mut sm = it
                                .va_item_text
                                .get("yanwu_soul")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            sm.insert(a1.to_string(), PlayerJson::from(soul.item_template_id));
                            it.va_item_text.insert("yanwu_soul".into(), PlayerJson::Object(sm));
                        })?;
                        delta.merge(d2);
                    }
                } else if m == "yanWu.removeYanWuSoul" {
                    let (removed_tid, d2) = mutate_item_anywhere(p, item_id, |it| {
                        let mut sm = it
                            .va_item_text
                            .get("yanwu_soul")
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        let old = sm.remove(&a1.to_string()).and_then(|v| v.as_u64()).unwrap_or(0) as u32;
                        it.va_item_text.insert("yanwu_soul".into(), PlayerJson::Object(sm));
                        old
                    })?;
                    delta.merge(d2);
                    if removed_tid > 0 {
                        if let Ok((_, add_d)) = p.add_item_with_delta(removed_tid, 1, now_ts) {
                            delta.merge(add_d);
                        }
                    }
                }
                Ok(delta)
            })
        }
        "forge.reinforceYanWu" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let steps = arg_i64(req, 1).unwrap_or(1).clamp(1, 20) as u32;
            ctx.mutate_sync(
                |p| {
                    p.consume_currency(CurrencyType::Copper, u64::from(steps) * 2_000, now_ts)?;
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
        "forge.progressYanWu" => {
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
        "exchange.composeYanWuSoul" => {
            let frag_tid = arg_i64(req, 0).unwrap_or(0).max(0) as u32;
            let count = arg_i64(req, 1).unwrap_or(1).clamp(1, 50) as u32;
            if frag_tid == 0 {
                return rpc_err("invalid_fragment_id");
            }
            let ds = ctx.data_store;
            ctx.mutate_sync_bag_only(
                |p| Ok((p.compose_item_from_frag(frag_tid, count, Some(ds), now_ts)?.bag_deltas, ())),
                |_, ()| Value::String("ok".into()),
            )
        }

        // --- SoulSkill (Võ Kỹ) ---
        "soulSkill.addSoulSkill" | "soulSkill.addMultiSoulSkill" => {
            let pos = arg_i64(req, 0).unwrap_or(0).max(0) as u8;
            let slot = arg_i64(req, 1).unwrap_or(1).max(1) as u8;
            let raw_id = arg_i64(req, 2).unwrap_or(0);
            if raw_id <= 0 {
                return rpc_err("item_not_found");
            }
            ctx.mutate_sync_ok(|p| {
                let item_id = resolve_any_item_id(p, raw_id as u64)
                    .ok_or_else(|| PlayerError::ItemNotFound(raw_id.to_string()))?;
                equip_nested_slot(p, |pr| &mut pr.formation.soul_skill, pos, slot, item_id, now_ts)
            })
        }
        "soulSkill.removeSoulSkill" => {
            let pos = arg_i64(req, 0).unwrap_or(0).max(0) as u8;
            let slot = arg_i64(req, 1).unwrap_or(1).max(1) as u8;
            ctx.mutate_sync_ok(|p| {
                unequip_nested_slot(p, |pr| &mut pr.formation.soul_skill, pos, slot, now_ts)
            })
        }
        "forge.reinforceSoulSkill" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    p.consume_currency(CurrencyType::Copper, 3_000, now_ts)?;
                    let ((lv, exp), d) = mutate_item_anywhere(p, item_id, |it| {
                        let next_lv = va_u32_p(it, "reinforce_level", 1).saturating_add(1).min(60);
                        let next_exp = va_u32_p(it, "reinforce_exp", 0).saturating_add(100);
                        it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(next_lv));
                        it.va_item_text.insert("reinforce_exp".into(), PlayerJson::from(next_exp));
                        (next_lv, next_exp)
                    })?;
                    Ok((d, (lv, exp)))
                },
                |_, (lv, exp)| vmap!("level" => lv as i32, "exp" => exp as i32),
            )
        }
        "forge.upgradeSoulSkill" | "forge.awakeSoulSkill" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let key = if m == "forge.awakeSoulSkill" { "awake_level" } else { "star_level" };
            ctx.mutate_sync_ok(|p| {
                p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                let (_, d) = mutate_item_anywhere(p, item_id, |it| {
                    let next = va_u32_p(it, key, 0).saturating_add(1).min(10);
                    it.va_item_text.insert(key.into(), PlayerJson::from(next));
                })?;
                Ok(d)
            })
        }

        // --- BingFu & BingShu ---
        "bingfu.getInfo"
        | "bingfu.compose"
        | "bingfu.levelUp"
        | "bingfu.addStar"
        | "bingfu.equip"
        | "bingfu.unload"
        | "bingfu.transfer"
        | "bingfu.reborn" => handle_bing_collection_rpc(ctx, req, m, "bingfu_state"),

        "bingshu.getInfo"
        | "bingshu.compose"
        | "bingshu.levelUp"
        | "bingshu.upgrade"
        | "bingshu.equip"
        | "bingshu.unload"
        | "bingshu.reborn" => handle_bing_collection_rpc(ctx, req, m, "bingshu_state"),

        // --- ArmHouse (Võ Khố) ---
        "armHouse.getInfo" => ctx.read_profile(|p| {
            let st = p.va_config.get("arm_house").and_then(PlayerJson::as_object);
            let get_i = |k: &str| st.and_then(|s| s.get(k)).and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
            vmap!("exp" => get_i("exp"), "rank" => get_i("rank"), "todayExp" => get_i("todayExp"))
        }),
        "armHouse.checkUseful" => rpc_ok(Value::Bool(true)),
        "armHouse.getOneKeyLvUpItem" => rpc_ok(Value::empty_array()),
        "armHouse.levelUp" | "armHouse.onekeyLvUp" | "armHouse.forceLvUp" | "armHouse.rankUp" => {
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p.va_config.get("arm_house").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut exp = st.get("exp").and_then(PlayerJson::as_u64).unwrap_or(0);
                    let mut rank = st.get("rank").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    let mut today = st.get("todayExp").and_then(PlayerJson::as_u64).unwrap_or(0);
                    if m == "armHouse.rankUp" {
                        rank = rank.saturating_add(1).min(50);
                    } else {
                        let gain = if m == "armHouse.onekeyLvUp" { 1000 } else { 200 };
                        exp = exp.saturating_add(gain);
                        today = today.saturating_add(gain);
                    }
                    st.insert("exp".into(), PlayerJson::from(exp));
                    st.insert("rank".into(), PlayerJson::from(rank));
                    st.insert("todayExp".into(), PlayerJson::from(today));
                    p.va_config.insert("arm_house".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok((exp, rank, today))
                },
                |_, (exp, rank, today)| {
                    vmap!("exp" => exp, "rank" => rank as i32, "todayExp" => today)
                },
            )
        }

        // --- Halidom Upgrades / Wash / Gems / Reborn ---
        "halidom.reinforceHaildom"
        | "halidom.progressHaildom"
        | "halidom.washHalidom"
        | "halidom.washLock"
        | "halidom.washUnLock"
        | "halidom.rebornHalidom"
        | "halidom.addGem"
        | "halidom.removeGem"
        | "halidom.transferGem" => {
            let hid = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let a1 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            let a2 = arg_i64(req, 2).unwrap_or(0).max(0) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p.va_config.get("halidom_state").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut info = st.get("halidomInfo").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let hk = hid.to_string();
                    let mut entry = info.get(&hk).and_then(PlayerJson::as_object).cloned().unwrap_or_else(|| {
                        BTreeMap::from([
                            ("halidomId".into(), PlayerJson::from(hid)),
                            ("id".into(), PlayerJson::from(hid)),
                            ("level".into(), PlayerJson::from(1u32)),
                            ("progress".into(), PlayerJson::from(0u32)),
                            ("va_gem".into(), PlayerJson::empty_object()),
                            ("wash_attr".into(), PlayerJson::empty_object()),
                        ])
                    });
                    match m {
                        "halidom.reinforceHaildom" => {
                            let lv = entry.get("level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32;
                            entry.insert("level".into(), PlayerJson::from(lv.saturating_add(1).min(100)));
                        }
                        "halidom.progressHaildom" => {
                            let pr = entry.get("progress").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                            entry.insert("progress".into(), PlayerJson::from(pr.saturating_add(1).min(50)));
                        }
                        "halidom.washHalidom" => {
                            let mut w = entry.get("wash_attr").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                            w.insert("1".into(), PlayerJson::from(1500u32));
                            w.insert("9".into(), PlayerJson::from(250u32));
                            entry.insert("wash_attr".into(), PlayerJson::Object(w));
                        }
                        "halidom.washLock" | "halidom.washUnLock" => {
                            let mut lk = entry.get("wash_lock").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                            if m == "halidom.washLock" {
                                lk.insert(a1.to_string(), PlayerJson::from(1u32));
                            } else {
                                lk.remove(&a1.to_string());
                            }
                            entry.insert("wash_lock".into(), PlayerJson::Object(lk));
                        }
                        "halidom.rebornHalidom" => {
                            entry.insert("level".into(), PlayerJson::from(1u32));
                            entry.insert("progress".into(), PlayerJson::from(0u32));
                        }
                        "halidom.addGem" => {
                            let mut gm = entry.get("va_gem").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                            gm.insert(a1.to_string(), PlayerJson::from(a2.max(1)));
                            entry.insert("va_gem".into(), PlayerJson::Object(gm));
                        }
                        "halidom.removeGem" => {
                            let mut gm = entry.get("va_gem").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                            gm.remove(&a1.to_string());
                            entry.insert("va_gem".into(), PlayerJson::Object(gm));
                        }
                        _ => {}
                    }
                    let out = PlayerJson::Object(entry);
                    info.insert(hk, out.clone());
                    st.insert("halidomInfo".into(), PlayerJson::Object(info));
                    p.va_config.insert("halidom_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok(out)
                },
                |_, out| match m {
                    "halidom.washHalidom" => out.get("wash_attr").map(player_json_to_amf3).unwrap_or_else(Value::empty_array),
                    "halidom.rebornHalidom" => Value::empty_array(),
                    _ => Value::String("ok".into()),
                },
            )
        }

        // --- Counsellor & CounsellorEquip ---
        "counsellor.add"
        | "counsellor.remove"
        | "counsellor.addEquip"
        | "counsellor.removeEquip"
        | "counsellor.transferEquip"
        | "counsellor.receiveReturn" => {
            let a0 = arg_i64(req, 0).unwrap_or(1).max(0) as u32;
            let a1 = arg_i64(req, 1).unwrap_or(0).max(0) as u32;
            let a2 = arg_i64(req, 2).unwrap_or(0).max(0) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p.va_config.get("counsellor_state").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut slots = st.get("slots").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut equips = st.get("equips").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    match m {
                        "counsellor.add" => {
                            slots.insert(a0.to_string(), PlayerJson::from(a1));
                        }
                        "counsellor.remove" => {
                            slots.remove(&a0.to_string());
                        }
                        "counsellor.addEquip" => {
                            equips.insert(format!("{a0}_{a1}"), PlayerJson::from(a2));
                        }
                        "counsellor.removeEquip" => {
                            equips.remove(&format!("{a0}_{a1}"));
                        }
                        "counsellor.transferEquip" => {
                            let k0 = format!("{a0}_{a1}");
                            let k1 = format!("{a2}_{a1}");
                            let v0 = equips.remove(&k0);
                            let v1 = equips.remove(&k1);
                            if let Some(v) = v0 { equips.insert(k1, v); }
                            if let Some(v) = v1 { equips.insert(k0, v); }
                        }
                        _ => {}
                    }
                    st.insert("slots".into(), PlayerJson::Object(slots));
                    st.insert("equips".into(), PlayerJson::Object(equips));
                    p.va_config.insert("counsellor_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "forge.upgradeCounsellor"
        | "forge.upgradeCounsellorStar"
        | "forge.awakeCounsellor"
        | "forge.washCounsellor"
        | "forge.directionalWashCounsellor"
        | "forge.equipAttrToCounsellor"
        | "forge.unlockCounsellorWashPos"
        | "forge.upgradeCounsellorEquip"
        | "forge.upgradeCounsellorEquipStar" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                    let ((lv, exp), d) = mutate_item_anywhere(p, item_id, |it| {
                        let key = if m.contains("Star") {
                            "star_level"
                        } else if m.contains("awake") {
                            "awake_level"
                        } else {
                            "reinforce_level"
                        };
                        let next_lv = va_u32_p(it, key, if key == "reinforce_level" { 1 } else { 0 })
                            .saturating_add(1)
                            .min(100);
                        let next_exp = va_u32_p(it, "reinforce_exp", 0).saturating_add(100);
                        it.va_item_text.insert(key.into(), PlayerJson::from(next_lv));
                        it.va_item_text.insert("reinforce_exp".into(), PlayerJson::from(next_exp));
                        (next_lv, next_exp)
                    })?;
                    Ok((d, (lv, exp)))
                },
                |_, (lv, exp)| {
                    if m == "forge.upgradeCounsellorEquip" || m == "forge.upgradeCounsellor" {
                        vmap!("level" => lv as i32, "exp" => exp as i32)
                    } else {
                        Value::String("ok".into())
                    }
                },
            )
        }

        // --- Protection (Bảo Hộ Thần Thú) ---
        "protection.open" => ctx.mutate_sync_user(
            |p| {
                let slot = arg_i64(req, 0).unwrap_or(1).max(1) as u8;
                p.formation.protection.entry(slot).or_insert(None);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),
        "protection.addGodAnimal" => {
            let slot = arg_i64(req, 0).unwrap_or(1).max(1) as u8;
            let raw_id = arg_i64(req, 1).unwrap_or(0);
            if raw_id <= 0 {
                return rpc_err("item_not_found");
            }
            ctx.mutate_sync_ok(|p| {
                let item_id = resolve_any_item_id(p, raw_id as u64)
                    .ok_or_else(|| PlayerError::ItemNotFound(raw_id.to_string()))?;
                let gid = resolve_bag_gid(p, item_id)
                    .ok_or_else(|| PlayerError::ItemNotFound(item_id.to_string()))?;
                let (mut taken, mut delta) = p.remove_item_by_gid_with_delta(gid, 1)?;
                taken.item_num = 1;
                if let Some(Some(old_it)) = p.formation.protection.insert(slot, Some(taken)) {
                    if let Ok((_, add_d)) = p.add_item_with_delta(old_it.item_template_id, 1, now_ts) {
                        delta.merge(add_d);
                    }
                }
                p.recalculate_fight_force();
                Ok(delta)
            })
        }
        "protection.removeGodAnimal" => {
            let slot = arg_i64(req, 0).unwrap_or(1).max(1) as u8;
            ctx.mutate_sync_ok(|p| {
                let mut delta = BagDelta::new();
                if let Some(Some(old_it)) = p.formation.protection.insert(slot, None) {
                    let (_, add_d) = p.add_item_with_delta(old_it.item_template_id, 1, now_ts)?;
                    delta.merge(add_d);
                }
                p.recalculate_fight_force();
                Ok(delta)
            })
        }

        // --- TM BeastTemple (Đền Thần Thú TM) ---
        "beastTemple.getInfo" => ctx.read_profile(|p| {
            p.va_config
                .get("tm_beast_temple")
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array)
        }),
        "beastTemple.active"
        | "beastTemple.levelUp"
        | "beastTemple.starUp"
        | "beastTemple.giftLevelUp" => {
            let bid = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let gift_id = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p.va_config.get("tm_beast_temple").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let k = bid.to_string();
                    let mut row = st.get(&k).and_then(PlayerJson::as_object).cloned().unwrap_or_else(|| {
                        BTreeMap::from([
                            ("id".into(), PlayerJson::from(bid)),
                            ("level".into(), PlayerJson::from(1u32)),
                            ("star".into(), PlayerJson::from(0u32)),
                            ("va_gift".into(), PlayerJson::empty_object()),
                        ])
                    });
                    match m {
                        "beastTemple.active" => {}
                        "beastTemple.levelUp" => {
                            let lv = row.get("level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32;
                            row.insert("level".into(), PlayerJson::from(lv.saturating_add(1).min(100)));
                        }
                        "beastTemple.starUp" => {
                            let st_lv = row.get("star").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                            row.insert("star".into(), PlayerJson::from(st_lv.saturating_add(1).min(10)));
                        }
                        _ => {
                            let mut gm = row.get("va_gift").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                            let cur = gm.get(&gift_id.to_string()).and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                            gm.insert(gift_id.to_string(), PlayerJson::from(cur.saturating_add(1).min(20)));
                            row.insert("va_gift".into(), PlayerJson::Object(gm));
                        }
                    }
                    st.insert(k, PlayerJson::Object(row));
                    p.va_config.insert("tm_beast_temple".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        // --- Book (Đồ Giám Thần Binh / Pet / Thần Thú / Thời Trang) ---
        "book.getAllData" | "book.getBaseData" => ctx.read_profile(|p| {
            let st = p.va_config.get("book_state").and_then(PlayerJson::as_object);
            let va_tids = st.and_then(|s| s.get("va_tids")).map(player_json_to_amf3).unwrap_or_else(Value::empty_array);
            if m == "book.getBaseData" {
                return vmap!("va_tids" => va_tids);
            }
            let va_progress = st.and_then(|s| s.get("va_progress")).map(player_json_to_amf3).unwrap_or_else(Value::empty_array);
            let reset_count = st.and_then(|s| s.get("reset_count")).and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
            vmap!("va_tids" => va_tids, "va_progress" => va_progress, "reset_count" => reset_count)
        }),
        "book.promoteBook" | "book.resetBook" => {
            let book_key = arg_val(req, 0)
                .and_then(Value::as_str)
                .map(str::to_owned)
                .unwrap_or_else(|| arg_i64(req, 0).unwrap_or(1).to_string());
            let suit_id = arg_i64(req, 1).unwrap_or(1).max(1).to_string();
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p.va_config.get("book_state").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut prog = st.get("va_progress").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut cat = prog.get(&book_key).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    if m == "book.promoteBook" {
                        let cur = cat.get(&suit_id).and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                        cat.insert(suit_id, PlayerJson::from(cur.saturating_add(1).min(10)));
                    } else {
                        cat.remove(&suit_id);
                        let rc = st.get("reset_count").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                        st.insert("reset_count".into(), PlayerJson::from(rc.saturating_add(1)));
                    }
                    prog.insert(book_key, PlayerJson::Object(cat));
                    st.insert("va_progress".into(), PlayerJson::Object(prog));
                    p.va_config.insert("book_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        _ => None,
    }
}
