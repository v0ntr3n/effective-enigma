//! Complete persisted RPC handlers for extended equipment & gear progression subsystems:
//! TopAnimal, Brochure & BrochureStrategy, SoulJade, SoulStone, YanWu, SoulSkill,
//! BingFu, BingShu, ArmHouse, Halidom upgrades, Counsellor & CounsellorEquip,
//! Protection, TM BeastTemple, and Book star-up/reset (Main + Time Machine).

use std::collections::BTreeMap;

use gserver_player::{
    BagDelta, BagItem, BagType, CurrencyType, JsonValue as PlayerJson, PlayerError, PlayerProfile,
};
use gserver_protocol::{RpcRequest, Value};

use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::player_json_to_amf3;

pub(super) fn mutate_item_anywhere<T>(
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

pub(super) fn va_u32_p(it: &BagItem, key: &str, default: u32) -> u32 {
    it.va_item_text
        .get(key)
        .and_then(PlayerJson::as_u64)
        .map_or(default, |v| v as u32)
}

pub(super) fn return_item_instance_to_bag(
    p: &mut PlayerProfile,
    mut old_it: BagItem,
) -> Result<BagDelta, PlayerError> {
    old_it.gid = 0;
    old_it.item_num = old_it.item_num.max(1);
    let inserted = p.inventory.insert_instance(old_it)?;
    let mut delta = BagDelta::new();
    delta.record_item(inserted);
    Ok(delta)
}

pub(super) fn equip_nested_slot(
    p: &mut PlayerProfile,
    target_map: fn(&mut PlayerProfile) -> &mut BTreeMap<u8, BTreeMap<u8, BagItem>>,
    pos: u8,
    slot: u8,
    item_id: u64,
    _now_ts: u64,
) -> Result<BagDelta, PlayerError> {
    let gid = resolve_bag_gid(p, item_id)
        .ok_or_else(|| PlayerError::ItemNotFound(item_id.to_string()))?;
    let (taken, mut delta) = p.remove_item_by_gid_with_delta(gid, 1)?;
    let mut equipped_item = taken;
    equipped_item.gid = 0;
    equipped_item.item_num = 1;
    let prev = target_map(p)
        .entry(pos)
        .or_default()
        .insert(slot, equipped_item);
    if let Some(old_it) = prev {
        if let Ok(add_d) = return_item_instance_to_bag(p, old_it) {
            delta.merge(add_d);
        }
    }
    p.recalculate_fight_force();
    Ok(delta)
}

pub(super) fn unequip_nested_slot(
    p: &mut PlayerProfile,
    target_map: fn(&mut PlayerProfile) -> &mut BTreeMap<u8, BTreeMap<u8, BagItem>>,
    pos: u8,
    slot: u8,
    _now_ts: u64,
) -> Result<BagDelta, PlayerError> {
    let removed = target_map(p).get_mut(&pos).and_then(|m| m.remove(&slot));
    let mut delta = BagDelta::new();
    if let Some(old_it) = removed {
        delta.merge(return_item_instance_to_bag(p, old_it)?);
    }
    p.recalculate_fight_force();
    Ok(delta)
}

pub(super) fn transfer_nested_slot(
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

pub(super) fn equip_flat_slot(
    p: &mut PlayerProfile,
    target_map: fn(&mut PlayerProfile) -> &mut BTreeMap<u8, BagItem>,
    pos: u8,
    item_id: u64,
    _now_ts: u64,
) -> Result<BagDelta, PlayerError> {
    let gid = resolve_bag_gid(p, item_id)
        .ok_or_else(|| PlayerError::ItemNotFound(item_id.to_string()))?;
    let (mut taken, mut delta) = p.remove_item_by_gid_with_delta(gid, 1)?;
    taken.gid = 0;
    taken.item_num = 1;
    if let Some(old_it) = target_map(p).insert(pos, taken) {
        if let Ok(add_d) = return_item_instance_to_bag(p, old_it) {
            delta.merge(add_d);
        }
    }
    p.recalculate_fight_force();
    Ok(delta)
}

pub(super) fn unequip_flat_slot(
    p: &mut PlayerProfile,
    target_map: fn(&mut PlayerProfile) -> &mut BTreeMap<u8, BagItem>,
    pos: u8,
    _now_ts: u64,
) -> Result<BagDelta, PlayerError> {
    let mut delta = BagDelta::new();
    if let Some(old_it) = target_map(p).remove(&pos) {
        delta.merge(return_item_instance_to_bag(p, old_it)?);
    }
    p.recalculate_fight_force();
    Ok(delta)
}

pub(super) fn transfer_flat_slot(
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

pub(super) fn handle_bing_collection_rpc(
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
    let now_ts = ctx.now_ts;
    let id_or_pos = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
    let arg1 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
    let is_bingshu = va_key == "bingshu_state";
    ctx.mutate_sync(
        |p| {
            let mut delta = BagDelta::new();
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
            let db = gserver_data::progression_costs::progression_costs_db();
            match action {
                "compose" => {
                    let kind = if is_bingshu { "bingshu_compose" } else { "bingfu_compose" };
                    if let Some((_, step)) = db.step(false, kind, id_or_pos, 0) {
                        delta.merge(p.consume_progression_step(step, None, 0, now_ts)?);
                    } else {
                        p.consume_currency(CurrencyType::Copper, 20_000, now_ts)?;
                    }
                }
                "levelUp" => {
                    let steps = arg1.clamp(1, 50);
                    let (curve_id, max_lv): (u32, u32) = if is_bingshu {
                        (1304, 210)
                    } else {
                        (1004, 150)
                    };
                    let cur_lv = lv.max(1);
                    let new_lv = cur_lv.saturating_add(steps).min(max_lv);
                    let actual_steps = new_lv.saturating_sub(cur_lv);
                    if actual_steps > 0 {
                        p.consume_currency(
                            CurrencyType::Copper,
                            u64::from(actual_steps).saturating_mul(5_000),
                            now_ts,
                        )?;
                        if let Some(mat_tid) = [10_046u32, 10_047, 10_048, 10_049]
                            .into_iter()
                            .find(|&t| p.inventory.count_by_template(t) > 0)
                        {
                            let take =
                                (p.inventory.count_by_template(mat_tid) as u32).min(actual_steps);
                            if take > 0 {
                                delta.merge(
                                    p.remove_item_by_template_with_delta(mat_tid, take)?.1,
                                );
                            }
                        }
                        lv = new_lv;
                        let curve = gserver_data::authentic_exp_curve(curve_id);
                        let target_exp = curve
                            .map_or(
                                u64::from(exp).saturating_add(u64::from(actual_steps) * 100),
                                |c| c.total_exp_for_level(lv),
                            )
                            .max(u64::from(exp));
                        exp = u32::try_from(target_exp).unwrap_or(u32::MAX);
                        entry.insert("level".into(), PlayerJson::from(lv));
                        entry.insert("exp".into(), PlayerJson::from(exp));
                    }
                }
                "addStar" | "upgrade" => {
                    let st = entry.get("star").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    let kind = if is_bingshu { "bingshu_step" } else { "bingfu_star" };
                    let cap = if let Some((meta, step)) = db.step(false, kind, id_or_pos, st) {
                        if st >= meta.max_step {
                            return Err(PlayerError::InvalidParameter("bing_star_max".into()));
                        }
                        delta.merge(p.consume_progression_step(step, None, 0, now_ts)?);
                        meta.max_step
                    } else {
                        p.consume_currency(
                            CurrencyType::Copper,
                            u64::from(st + 1).saturating_mul(15_000),
                            now_ts,
                        )?;
                        if is_bingshu { 60 } else { 5 }
                    };
                    entry.insert(
                        "star".into(),
                        PlayerJson::from(st.saturating_add(1).min(cap)),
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
                    if (1..=6).contains(&arg1) {
                        let f_map = if is_bingshu {
                            &mut p.formation.bingshu
                        } else {
                            &mut p.formation.bingfu
                        };
                        f_map.retain(|_, &mut v| v != id_or_pos);
                        f_map.insert(arg1 as u8, id_or_pos);
                    }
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
                    let f_map = if is_bingshu {
                        &mut p.formation.bingshu
                    } else {
                        &mut p.formation.bingfu
                    };
                    if (1..=6).contains(&id_or_pos) {
                        f_map.remove(&(id_or_pos as u8));
                    } else {
                        f_map.retain(|_, &mut v| v != id_or_pos);
                    }
                    if unloaded {
                        p.va_config
                            .insert(va_key.into(), PlayerJson::Object(entries));
                        p.recalculate_fight_force();
                        return Ok((delta, (lv, exp)));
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
                    if (1..=6).contains(&id_or_pos) && (1..=6).contains(&arg1) {
                        let f_map = if is_bingshu {
                            &mut p.formation.bingshu
                        } else {
                            &mut p.formation.bingfu
                        };
                        let a = f_map.remove(&(id_or_pos as u8));
                        let b = f_map.remove(&(arg1 as u8));
                        if let Some(v) = a {
                            f_map.insert(arg1 as u8, v);
                        }
                        if let Some(v) = b {
                            f_map.insert(id_or_pos as u8, v);
                        }
                    }
                    p.va_config
                        .insert(va_key.into(), PlayerJson::Object(entries));
                    p.recalculate_fight_force();
                    return Ok((delta, (lv, exp)));
                }
                "reborn" => {
                    let old_star = entry.get("star").and_then(PlayerJson::as_u64).unwrap_or(0);
                    let refund = u64::from(lv.saturating_sub(1))
                        .saturating_mul(5_000)
                        .saturating_add(old_star.saturating_mul(15_000));
                    if refund > 0 {
                        p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                        p.grant_currency(CurrencyType::Copper, refund, now_ts);
                    }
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
            Ok((delta, (lv, exp)))
        },
        |p, (lv, exp)| match action {
            "levelUp" if is_bingshu => {
                vmap!("info" => vmap!("level" => lv as i32, "exp" => exp as i32), "level" => lv as i32, "exp" => exp as i32)
            }
            "levelUp" => vmap!("level" => lv as i32, "exp" => exp as i32),
            "reborn" => vmap!("ret" => "ok"),
            "compose" if !is_bingshu => Value::String("ok".into()),
            "compose" => {
                let key = id_or_pos.to_string();
                if let Some(entry) = p.va_config.get(va_key).and_then(|v| v.get(&key)) {
                    player_json_to_amf3(entry)
                } else {
                    vmap!("id" => id_or_pos as i32, "level" => 1i32, "exp" => 0i32, "star" => 0i32, "pos" => 0i32)
                }
            }
            _ => Value::String("ok".into()),
        },
    )
}
