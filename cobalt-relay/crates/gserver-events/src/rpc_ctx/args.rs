use gserver_player::{
    BagItem, BagType, JsonValue as PlayerJson, PlayerError, PlayerProfile, PlayerStore,
    SellBagEntry,
};
use gserver_protocol::{RpcRequest, Value};

pub(crate) fn arg_val(req: &RpcRequest, idx: usize) -> Option<&Value> {
    if req.arg_zero().is_some() {
        if idx == 0 {
            req.arg_zero()
        } else {
            req.arg_at_lua0(idx)
        }
    } else {
        req.args.get(idx)
    }
}

pub(crate) fn arg_i64(req: &RpcRequest, idx: usize) -> Option<i64> {
    if let Some(n) = req.args.get(idx).and_then(val_as_i64_loose) {
        return Some(n);
    }
    if idx == 0 {
        if let Some(z) = req.arg_zero() {
            return val_as_i64_loose(z);
        }
    }
    req.arg_at_lua0(idx + 1).and_then(val_as_i64_loose)
}

pub(crate) fn val_as_i64_loose(v: &Value) -> Option<i64> {
    v.as_i64()
        .or_else(|| v.as_str().and_then(|s| s.trim().parse::<i64>().ok()))
}

pub(crate) fn value_as_list(val: &Value) -> Vec<&Value> {
    match val {
        Value::Array { dense, assoc } => {
            let mut out = Vec::new();
            if let Some((_, v0)) = assoc.iter().find(|(k, _)| k == "0") {
                out.push(v0);
            }
            out.extend(dense.iter());
            let mut numeric_assoc: Vec<(usize, &Value)> = assoc
                .iter()
                .filter(|(k, _)| k.as_str() != "0")
                .filter_map(|(k, v)| k.parse::<usize>().ok().map(|idx| (idx, v)))
                .collect();
            numeric_assoc.sort_by_key(|(idx, _)| *idx);
            out.extend(numeric_assoc.into_iter().map(|(_, v)| v));
            out
        }
        Value::Object(obj) => {
            let mut keyed: Vec<(usize, &Value)> = obj
                .iter()
                .filter_map(|(k, v)| k.parse::<usize>().ok().map(|idx| (idx, v)))
                .collect();
            keyed.sort_by_key(|(idx, _)| *idx);
            if !keyed.is_empty() {
                keyed.into_iter().map(|(_, v)| v).collect()
            } else {
                obj.iter().map(|(_, v)| v).collect()
            }
        }
        _ => Vec::new(),
    }
}

pub(crate) fn collect_u64_ids_from_value(val: &Value, out: &mut Vec<u64>) {
    if let Some(n) = val_as_i64_loose(val) {
        if n > 0 {
            out.push(n as u64);
        }
        return;
    }
    for item in value_as_list(val) {
        collect_u64_ids_from_value(item, out);
    }
}

pub(crate) fn parse_target_id_list(req: &RpcRequest) -> Vec<u64> {
    let mut ids = Vec::new();
    if let Some(z) = req.arg_zero() {
        collect_u64_ids_from_value(z, &mut ids);
    }
    for v in &req.args {
        collect_u64_ids_from_value(v, &mut ids);
    }
    if ids.is_empty() {
        if let Some(raw) = &req.raw_args {
            collect_u64_ids_from_value(raw, &mut ids);
        }
    }
    ids
}

pub fn parse_optional_positive_u32(
    val: Option<&Value>,
    err_code: &str,
) -> Result<Option<u32>, String> {
    let Some(v) = val.filter(|v| !matches!(v, Value::Null | Value::Undefined)) else {
        return Ok(None);
    };
    match val_as_i64_loose(v) {
        Some(n) if n > 0 => u32::try_from(n).map(Some).map_err(|_| err_code.to_string()),
        _ => Err(err_code.to_string()),
    }
}

pub fn parse_optional_nonneg_u32(
    val: Option<&Value>,
    err_code: &str,
) -> Result<Option<u32>, String> {
    let Some(v) = val.filter(|v| !matches!(v, Value::Null | Value::Undefined)) else {
        return Ok(None);
    };
    match val_as_i64_loose(v) {
        Some(n) if n >= 0 => u32::try_from(n).map(Some).map_err(|_| err_code.to_string()),
        _ => Err(err_code.to_string()),
    }
}

pub(crate) fn parse_optional_positive_u64(
    val: Option<&Value>,
    err_code: &str,
) -> Result<Option<u64>, String> {
    let Some(v) = val.filter(|v| !matches!(v, Value::Null | Value::Undefined)) else {
        return Ok(None);
    };
    match val_as_i64_loose(v) {
        Some(n) if n > 0 => Ok(Some(n as u64)),
        _ => Err(err_code.to_string()),
    }
}

pub(crate) fn parse_positive_u32_arg(val: Option<&Value>) -> Option<u32> {
    val.and_then(val_as_i64_loose)
        .filter(|&n| n > 0)
        .and_then(|n| u32::try_from(n).ok())
}

pub(crate) fn parse_single_sell_entry(val: &Value) -> Result<Option<SellBagEntry>, String> {
    if let Some(gid) = parse_positive_u32_arg(Some(val)) {
        return Ok(Some(SellBagEntry::gid_only(gid)));
    }
    match val {
        Value::Array { dense, assoc } => {
            if let Some((_, v0)) = assoc.iter().find(|(k, _)| k == "0") {
                let Some(gid) = parse_positive_u32_arg(Some(v0)) else {
                    return Ok(None);
                };
                let item_id = dense
                    .first()
                    .or_else(|| assoc.iter().find(|(k, _)| k == "1").map(|(_, v)| v))
                    .and_then(val_as_i64_loose)
                    .filter(|&id| id > 0)
                    .map(|id| id as u64);
                let num_val = dense
                    .get(1)
                    .or_else(|| assoc.iter().find(|(k, _)| k == "2").map(|(_, v)| v));
                let num = parse_optional_positive_u32(num_val, "invalid_sell_quantity")?;
                Ok(Some(SellBagEntry { gid, item_id, num }))
            } else if !dense.is_empty() {
                let Some(gid) = parse_positive_u32_arg(Some(&dense[0])) else {
                    return Ok(None);
                };
                let (item_id, num) = if dense.len() >= 3 {
                    (
                        val_as_i64_loose(&dense[1])
                            .filter(|&id| id > 0)
                            .map(|id| id as u64),
                        parse_optional_positive_u32(dense.get(2), "invalid_sell_quantity")?,
                    )
                } else if dense.len() == 2 {
                    (
                        None,
                        parse_optional_positive_u32(dense.get(1), "invalid_sell_quantity")?,
                    )
                } else {
                    (None, None)
                };
                Ok(Some(SellBagEntry { gid, item_id, num }))
            } else {
                Ok(None)
            }
        }
        Value::Object(obj) => {
            let base = if obj.get("0").is_some() {
                0
            } else if obj.get("1").is_some() {
                1
            } else {
                return Ok(None);
            };
            let Some(gid) = parse_positive_u32_arg(obj.get(&base.to_string())) else {
                return Ok(None);
            };
            let item_id = obj
                .get(&(base + 1).to_string())
                .and_then(val_as_i64_loose)
                .filter(|&id| id > 0)
                .map(|id| id as u64);
            let num = parse_optional_positive_u32(
                obj.get(&(base + 2).to_string()),
                "invalid_sell_quantity",
            )?;
            Ok(Some(SellBagEntry { gid, item_id, num }))
        }
        _ => Ok(None),
    }
}

pub(crate) fn parse_sell_bag_entries(req: &RpcRequest) -> Result<Vec<SellBagEntry>, String> {
    let mut entries = Vec::new();
    if let Some(z) = req.arg_zero() {
        if let Some(gid) = parse_positive_u32_arg(Some(z)) {
            let item_id = req
                .arg_at_lua0(1)
                .and_then(val_as_i64_loose)
                .filter(|&id| id > 0)
                .map(|id| id as u64);
            let num = parse_optional_positive_u32(req.arg_at_lua0(2), "invalid_sell_quantity")?;
            return Ok(vec![SellBagEntry { gid, item_id, num }]);
        }
        if let Some(e) = parse_single_sell_entry(z)? {
            entries.push(e);
        } else if !matches!(z, Value::Null | Value::Undefined) {
            return Err("invalid_sell_entry".to_string());
        }
    }
    if let Some(first) = req.args.first() {
        match first {
            Value::Array { dense, assoc } => {
                if assoc
                    .iter()
                    .find(|(k, _)| k == "0")
                    .and_then(|(_, v)| val_as_i64_loose(v))
                    .is_some()
                {
                    entries.push(
                        parse_single_sell_entry(first)?
                            .ok_or_else(|| "invalid_sell_entry".to_string())?,
                    );
                    return Ok(entries);
                }
                let mut assoc_keyed: Vec<(usize, &Value)> = assoc
                    .iter()
                    .map(|(k, v)| {
                        k.parse::<usize>()
                            .map(|idx| (idx, v))
                            .map_err(|_| "invalid_sell_entry".to_string())
                    })
                    .collect::<Result<_, _>>()?;
                assoc_keyed.sort_by_key(|(idx, _)| *idx);
                for (_, v) in assoc_keyed {
                    entries.push(
                        parse_single_sell_entry(v)?
                            .ok_or_else(|| "invalid_sell_entry".to_string())?,
                    );
                }
                for item in dense {
                    entries.push(
                        parse_single_sell_entry(item)?
                            .ok_or_else(|| "invalid_sell_entry".to_string())?,
                    );
                }
                if !entries.is_empty() {
                    return Ok(entries);
                }
            }
            Value::Object(obj) => {
                if obj.get("0").and_then(val_as_i64_loose).is_some() {
                    if let Some(single) = parse_single_sell_entry(first)? {
                        entries.push(single);
                        return Ok(entries);
                    }
                }
                let mut keyed: Vec<(usize, &Value)> = obj
                    .iter()
                    .map(|(k, v)| {
                        k.parse::<usize>()
                            .map(|idx| (idx, v))
                            .map_err(|_| "invalid_sell_entry".to_string())
                    })
                    .collect::<Result<_, _>>()?;
                keyed.sort_by_key(|(idx, _)| *idx);
                for (_, item) in keyed {
                    entries.push(
                        parse_single_sell_entry(item)?
                            .ok_or_else(|| "invalid_sell_entry".to_string())?,
                    );
                }
                if !entries.is_empty() {
                    return Ok(entries);
                }
            }
            _ => {
                let Some(gid) = parse_optional_positive_u32(Some(first), "invalid_sell_entry")?
                else {
                    return Err("invalid_sell_entry".to_string());
                };
                let (item_id, raw_num) = if req.args.len() >= 3 {
                    (
                        req.args
                            .get(1)
                            .and_then(val_as_i64_loose)
                            .filter(|&id| id > 0)
                            .map(|id| id as u64),
                        req.args.get(2),
                    )
                } else if req.args.len() == 2 {
                    (None, req.args.get(1))
                } else {
                    (None, None)
                };
                let num = parse_optional_positive_u32(raw_num, "invalid_sell_quantity")?;
                entries.push(SellBagEntry { gid, item_id, num });
            }
        }
    }
    if entries.is_empty() {
        Err("empty_sell_list".to_string())
    } else {
        Ok(entries)
    }
}

pub(crate) fn resolve_bag_type_from_val(v: &Value) -> Option<BagType> {
    if let Some(s) = v.as_str() {
        return BagType::from_key(s);
    }
    let u = parse_positive_u32_arg(Some(v))?;
    BagType::ALL
        .into_iter()
        .find(|b| b.bag_db_id() == u)
        .or(if u == 1 { Some(BagType::Arm) } else { None })
}

pub(crate) fn parse_bag_expand_args(
    req: &RpcRequest,
    allow_item_tid: bool,
) -> Result<(BagType, u32, Option<u32>), String> {
    let a0 = req.arg_zero().or_else(|| req.args.first());
    let a1 = arg_val(req, 1);
    let a2 = arg_val(req, 2);

    if let Some(bt) = a1.and_then(|v| v.as_str().and_then(BagType::from_key)) {
        let raw_n = parse_optional_positive_u32(a0, "invalid_expand_count")?.unwrap_or(5);
        let step_sz = bt.buy_storage_step().unwrap_or(5).max(1);
        let steps = if raw_n >= step_sz {
            (raw_n / step_sz).max(1)
        } else {
            raw_n
        };
        let item_tid = if allow_item_tid {
            parse_optional_positive_u32(a2, "invalid_item_tid")?.filter(|&t| t >= 10_000)
        } else {
            None
        };
        return Ok((bt, steps, item_tid));
    }
    if let Some(bt) = a0.and_then(resolve_bag_type_from_val) {
        let n1 = parse_optional_positive_u32(a1, "invalid_expand_count")?.unwrap_or(1);
        if allow_item_tid && n1 >= 10_000 {
            let steps = parse_optional_positive_u32(a2, "invalid_expand_count")?
                .unwrap_or(1)
                .min(20);
            return Ok((bt, steps, Some(n1)));
        }
        return Ok((bt, n1.min(20), None));
    }
    let Some(bt) = a1.and_then(resolve_bag_type_from_val) else {
        return Err("invalid_bag_type".to_string());
    };
    let raw_n = parse_optional_positive_u32(a0, "invalid_expand_count")?.unwrap_or(1);
    let step_sz = bt.buy_storage_step().unwrap_or(5).max(1);
    let steps = if raw_n >= step_sz {
        (raw_n / step_sz).max(1)
    } else {
        raw_n
    };
    Ok((bt, steps, None))
}

pub(crate) fn extract_option_idx(val: Option<&Value>) -> Option<usize> {
    let v = val?;
    if let Some(idx) = val_as_i64_loose(v).and_then(|n| usize::try_from(n).ok()) {
        return Some(idx);
    }
    match v {
        Value::Array { dense, assoc } => assoc
            .iter()
            .find(|(k, _)| k == "0")
            .map(|(_, v0)| v0)
            .or_else(|| dense.first())
            .and_then(val_as_i64_loose)
            .and_then(|n| usize::try_from(n).ok()),
        Value::Object(obj) => obj
            .get("0")
            .or_else(|| obj.get("1"))
            .or_else(|| obj.get("chooseIdx"))
            .and_then(val_as_i64_loose)
            .and_then(|n| usize::try_from(n).ok()),
        _ => None,
    }
}

pub(crate) fn parse_hid_and_slot(
    args: &[Value],
    max_slot: u64,
    allow_zero_hid: bool,
) -> Result<(u64, u8), String> {
    let a = args
        .first()
        .and_then(val_as_i64_loose)
        .ok_or_else(|| "missing_first_arg".to_string())?;
    let b = args
        .get(1)
        .and_then(val_as_i64_loose)
        .ok_or_else(|| "missing_second_arg".to_string())?;
    if a < 0 || b < 0 {
        return Err("negative_formation_arg".to_string());
    }
    let (ua, ub) = (a as u64, b as u64);
    if (1..=max_slot).contains(&ub) && (ua > max_slot || (allow_zero_hid && ua == 0)) {
        Ok((ua, ub as u8))
    } else if (1..=max_slot).contains(&ua) && (ub > max_slot || (allow_zero_hid && ub == 0)) {
        Ok((ub, ua as u8))
    } else {
        Err("invalid_formation_slot".to_string())
    }
}

pub(crate) fn resolve_bag_gid(profile: &PlayerProfile, gid_or_item_id: u64) -> Option<u32> {
    if let Ok(gid_u32) = u32::try_from(gid_or_item_id) {
        if profile.inventory.get_by_gid(gid_u32).is_some() {
            return Some(gid_u32);
        }
    }
    profile
        .inventory
        .get_by_item_id(gid_or_item_id)
        .map(|(_, it)| it.gid)
}

pub(crate) fn resolve_any_item_id(profile: &PlayerProfile, item_id_or_gid: u64) -> Option<u64> {
    if let Some(it) = profile.formation.iter_equipped_items().find(|it| {
        it.item_id == item_id_or_gid || (it.gid > 0 && u64::from(it.gid) == item_id_or_gid)
    }) {
        return Some(it.item_id);
    }
    if let Some((_, it)) = profile.inventory.get_by_item_id(item_id_or_gid) {
        return Some(it.item_id);
    }
    u32::try_from(item_id_or_gid)
        .ok()
        .and_then(|gid| profile.inventory.get_by_gid(gid))
        .map(|it| it.item_id)
}

pub(crate) fn resolve_req_item_id(
    store: &PlayerStore,
    uid: u64,
    req: &RpcRequest,
    invalid_err: &str,
) -> Result<u64, String> {
    let raw = arg_i64(req, 0).unwrap_or(0);
    if raw <= 0 {
        return Err(invalid_err.to_string());
    }
    store
        .get_player(uid)
        .and_then(|p| resolve_any_item_id(p, raw as u64))
        .ok_or_else(|| "item_not_found".to_string())
}

pub(crate) fn resolve_req_mat_ids(store: &PlayerStore, uid: u64, req: &RpcRequest) -> Vec<u64> {
    let mut mat_ids = Vec::new();
    if let Some(second) = arg_val(req, 1) {
        collect_u64_ids_from_value(second, &mut mat_ids);
    }
    if let Some(cur) = store.get_player(uid) {
        mat_ids = mat_ids
            .into_iter()
            .filter_map(|id| resolve_any_item_id(cur, id))
            .collect();
    }
    mat_ids
}

pub(crate) fn bump_item_va_u32_anywhere(
    p: &mut PlayerProfile,
    tid_u64: u64,
    field_key: &str,
) -> Result<Vec<BagItem>, PlayerError> {
    let mut bag_upserted = Vec::new();
    let mut found = false;
    if let Some(gid) = resolve_bag_gid(p, tid_u64) {
        if let Some(bt) = BagType::from_gid(gid) {
            if let Some(it) = p.inventory.bags.get_mut(&bt).and_then(|s| s.get_mut(&gid)) {
                let cur = it
                    .va_item_text
                    .get(field_key)
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0) as u32;
                it.va_item_text
                    .insert(field_key.into(), PlayerJson::from(cur.saturating_add(1)));
                bag_upserted.push(it.clone());
                found = true;
            }
        }
    }
    if !found {
        for it in p.formation.iter_equipped_items_mut() {
            if it.item_id == tid_u64 || (it.gid > 0 && u64::from(it.gid) == tid_u64) {
                let cur = it
                    .va_item_text
                    .get(field_key)
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0) as u32;
                it.va_item_text
                    .insert(field_key.into(), PlayerJson::from(cur.saturating_add(1)));
                found = true;
            }
        }
    }
    if !found {
        return Err(PlayerError::ItemNotFound(tid_u64.to_string()));
    }
    p.recalculate_fight_force();
    Ok(bag_upserted)
}

pub(crate) fn read_u32_set_from_va(profile: &PlayerProfile, key: &str) -> Vec<u32> {
    profile
        .va_config
        .get(key)
        .and_then(PlayerJson::as_array)
        .map(|arr| {
            arr.iter()
                .filter_map(|x| x.as_u64().and_then(|n| u32::try_from(n).ok()))
                .collect()
        })
        .unwrap_or_default()
}

pub(crate) fn write_u32_set_to_va(profile: &mut PlayerProfile, key: &str, vals: &[u32]) {
    let arr = vals.iter().map(|&n| PlayerJson::from(n)).collect();
    let _ = profile.set_user_config(key, PlayerJson::Array(arr));
}
