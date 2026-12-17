//! Hero skin (`heroSkin.*`) RPC handlers, extracted from `skins_and_formation.rs`
//! to stay well under the Gate 1 25 KiB production file ceiling.

use super::*;

/// Authentic `skin.db::heroSkin_config.item_order` EXP per material template ID.
fn hero_skin_item_exp(tid: u32) -> u64 {
    match tid {
        18_234 => 15,
        18_235 => 3_000,
        19_062 => 20,
        19_063 => 4_000,
        19_108 => 25,
        19_109 => 10_000,
        19_141 => 30,
        19_142 => 6_000,
        _ => 15,
    }
}

/// Authentic `dress_hero.db::dress_hero.strength_item_use` EXP needed for `lv -> lv + 1`
/// across all 27 upgradeable skins (`Lv 0..=299`).
fn hero_skin_level_need_exp(lv: u32) -> u64 {
    match lv {
        0..=234 => 240 + u64::from(lv) * 24,
        235..=294 => 5_856 + u64::from(lv - 234) * 48,
        _ => 8_808 + u64::from(lv - 295) * 48,
    }
}

fn hero_skin_total_exp_for_level(lv: u32, cur_exp: u64) -> u64 {
    let mut sum = cur_exp;
    for l in 0..lv {
        sum = sum.saturating_add(hero_skin_level_need_exp(l));
    }
    sum
}

/// Computes `(tid, qty)` items refunded on `heroSkin.reborn` / `rebornCostShow`.
fn hero_skin_reborn_items(entry: &BTreeMap<String, PlayerJson>) -> Vec<(u32, u32)> {
    if let Some(spent) = entry.get("spent_items").and_then(PlayerJson::as_object) {
        let items: Vec<(u32, u32)> = spent
            .iter()
            .filter_map(|(k, v)| {
                let tid = k.parse::<u32>().ok()?;
                let qty = v.as_u64()? as u32;
                (tid > 0 && qty > 0).then_some((tid, qty))
            })
            .collect();
        if !items.is_empty() {
            return items;
        }
    }
    let lv = entry.get("lv").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
    let cur_exp = entry
        .get("cur_exp")
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0);
    let mut rem = hero_skin_total_exp_for_level(lv, cur_exp);
    if rem == 0 {
        return Vec::new();
    }
    let mut out = Vec::new();
    let big = (rem / 3_000) as u32;
    if big > 0 {
        out.push((18_235, big));
        rem %= 3_000;
    }
    let small = rem.div_ceil(15) as u32;
    if small > 0 {
        out.push((18_234, small));
    }
    out
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    match m {
        "heroSkin.getAllHeroSkin" => ctx.read_profile(|p| {
            let skins = load_json_map(p, "hero_skins");
            if skins.is_empty() {
                return Value::empty_array();
            }
            let list: Vec<Value> = skins
                .iter()
                .filter_map(|(k, v)| {
                    let sid = v
                        .get("skin_id")
                        .and_then(PlayerJson::as_i64)
                        .or_else(|| k.parse::<i64>().ok())? as i32;
                    let get_i = |f: &str| v.get(f).and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                    let start_lv = get_i("start_lv");
                    Some(vmap!(
                        "skin_id" => sid, "lv" => get_i("lv"), "cur_exp" => get_i("cur_exp"),
                        "start_lv" => start_lv, "star_lv" => start_lv,
                        "num" => get_i("num"), "pos" => get_i("pos"),
                    ))
                })
                .collect();
            if list.is_empty() {
                Value::empty_array()
            } else {
                Value::dense_array(list)
            }
        }),

        "heroSkin.setHeroSkin" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let skin_id = arg_i64(req, 1).unwrap_or(0).max(0) as u32;
            let mode = arg_i64(req, 2).unwrap_or(2);
            ctx.mutate_sync_user(
                |p| {
                    if !p.heroes.contains_key(&(hid as u64)) {
                        return Err(PlayerError::HeroNotFound(hid as u64));
                    }
                    let form_pos = p
                        .formation
                        .position
                        .iter()
                        .find_map(|(&slot, &h)| (h == hid as u64).then_some(u64::from(slot)))
                        .unwrap_or(1);
                    if mode == 2 {
                        if let Some(hero) = p.heroes.get_mut(&(hid as u64)) {
                            hero.dress_id = skin_id;
                        }
                    }
                    if mode == 1 {
                        let mut skins = load_json_map(p, "hero_skins");
                        clear_skin_pos_for_slot(&mut skins, form_pos);
                        if (1..=6).contains(&form_pos) {
                            p.formation.attr_skins.remove(&(form_pos as u8));
                        }
                        if skin_id > 0 {
                            let key = skin_id.to_string();
                            let mut entry = skins
                                .get(&key)
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            ensure_skin_entry_defaults(&mut entry, skin_id);
                            entry.insert("pos".into(), PlayerJson::from(form_pos));
                            p.formation.attr_skins.retain(|_, &mut sid| sid != skin_id);
                            if (1..=6).contains(&form_pos) {
                                p.formation.attr_skins.insert(form_pos as u8, skin_id);
                            }
                            skins.insert(key, PlayerJson::Object(entry));
                        }
                        p.va_config
                            .insert("hero_skins".into(), PlayerJson::Object(skins));
                    } else if skin_id > 0 {
                        let mut skins = load_json_map(p, "hero_skins");
                        let key = skin_id.to_string();
                        let mut entry = skins
                            .get(&key)
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        ensure_skin_entry_defaults(&mut entry, skin_id);
                        skins.insert(key, PlayerJson::Object(entry));
                        p.va_config
                            .insert("hero_skins".into(), PlayerJson::Object(skins));
                    }
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "heroSkin.removeAllUsed" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            ctx.mutate_sync_user(
                |p| {
                    let hero = p
                        .heroes
                        .get_mut(&(hid as u64))
                        .ok_or(PlayerError::HeroNotFound(hid as u64))?;
                    hero.dress_id = 0;
                    if let Some(pos) = p
                        .formation
                        .position
                        .iter()
                        .find_map(|(&slot, &h)| (h == hid as u64).then_some(u64::from(slot)))
                    {
                        p.formation.attr_skins.remove(&(pos as u8));
                        let mut skins = load_json_map(p, "hero_skins");
                        if !skins.is_empty() {
                            clear_skin_pos_for_slot(&mut skins, pos);
                            p.va_config
                                .insert("hero_skins".into(), PlayerJson::Object(skins));
                        }
                    }
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| vmap!("ret" => "ok", "dress_id" => 0),
            )
        }

        "heroSkin.upgrade" => {
            let skin_id = arg_i64(req, 0).unwrap_or(0).max(1) as u32;
            let mut mat_items: Vec<(u32, u32)> = Vec::new();
            match arg_val(req, 1) {
                Some(Value::Array { assoc, .. }) => {
                    for (k, v) in assoc {
                        if let (Ok(tid), Some(cnt)) = (k.parse::<u32>(), val_as_i64_loose(v)) {
                            if tid > 0 && cnt > 0 {
                                mat_items.push((tid, cnt as u32));
                            }
                        }
                    }
                }
                Some(Value::Object(obj)) => {
                    for (k, v) in obj.iter() {
                        if let (Ok(tid), Some(cnt)) = (k.parse::<u32>(), val_as_i64_loose(v)) {
                            if tid > 0 && cnt > 0 {
                                mat_items.push((tid, cnt as u32));
                            }
                        }
                    }
                }
                _ => {}
            }
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut gained_exp = 0u64;
                    let mut consumed: Vec<(u32, u32)> = Vec::new();
                    for &(tid, cnt) in &mat_items {
                        if p.inventory.count_by_template(tid) >= u64::from(cnt) {
                            let (_, d) = p.remove_item_by_template_with_delta(tid, cnt)?;
                            delta.merge(d);
                            gained_exp = gained_exp.saturating_add(
                                hero_skin_item_exp(tid).saturating_mul(u64::from(cnt)),
                            );
                            consumed.push((tid, cnt));
                        }
                    }
                    if gained_exp == 0 {
                        return Err(PlayerError::InvalidParameter(
                            "insufficient_skin_materials".into(),
                        ));
                    }
                    let mut skins = load_json_map(p, "hero_skins");
                    let key = skin_id.to_string();
                    let mut entry = skins
                        .get(&key)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let mut lv = entry.get("lv").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    let mut cur_exp = entry
                        .get("cur_exp")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0)
                        .saturating_add(gained_exp);
                    while lv < 300 {
                        let need = hero_skin_level_need_exp(lv);
                        if cur_exp < need {
                            break;
                        }
                        cur_exp -= need;
                        lv += 1;
                    }
                    if lv >= 300 {
                        cur_exp = 0;
                    }
                    let mut spent = entry
                        .get("spent_items")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    for (tid, cnt) in consumed {
                        let tk = tid.to_string();
                        let prev = spent.get(&tk).and_then(PlayerJson::as_u64).unwrap_or(0);
                        spent.insert(tk, PlayerJson::from(prev.saturating_add(u64::from(cnt))));
                    }
                    ensure_skin_entry_defaults(&mut entry, skin_id);
                    entry.insert("lv".into(), PlayerJson::from(lv));
                    entry.insert("cur_exp".into(), PlayerJson::from(cur_exp));
                    entry.insert("spent_items".into(), PlayerJson::Object(spent));
                    skins.insert(key, PlayerJson::Object(entry));
                    p.va_config
                        .insert("hero_skins".into(), PlayerJson::Object(skins));
                    p.recalculate_fight_force();
                    Ok((delta, (lv, cur_exp)))
                },
                |_, (next_lv, cur_exp)| vmap!("lv" => next_lv as i32, "cur_exp" => cur_exp as i32),
            )
        }

        "heroSkin.upgradeStar" => {
            let skin_id = arg_i64(req, 0).unwrap_or(0).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut skins = load_json_map(p, "hero_skins");
                    let key = skin_id.to_string();
                    let mut entry = skins
                        .get(&key)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let cur_star = entry
                        .get("start_lv")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0) as u32;
                    if cur_star >= 10 {
                        return Err(PlayerError::InvalidParameter("skin_max_star".into()));
                    }
                    let cur_num = entry.get("num").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    if cur_num == 0 {
                        return Err(PlayerError::InvalidParameter(
                            "insufficient_skin_copies".into(),
                        ));
                    }
                    let next_star = cur_star.saturating_add(1);
                    let next_num = cur_num - 1;
                    ensure_skin_entry_defaults(&mut entry, skin_id);
                    entry.insert("start_lv".into(), PlayerJson::from(next_star));
                    entry.insert("star_lv".into(), PlayerJson::from(next_star));
                    entry.insert("num".into(), PlayerJson::from(next_num));
                    skins.insert(key, PlayerJson::Object(entry));
                    p.va_config
                        .insert("hero_skins".into(), PlayerJson::Object(skins));
                    p.recalculate_fight_force();
                    Ok((next_star, next_num))
                },
                |_, (next_star, next_num)| {
                    vmap!(
                        "star_lv" => next_star as i32,
                        "start_lv" => next_star as i32,
                        "num" => next_num as i32,
                    )
                },
            )
        }

        "heroSkin.rebornCostShow" => {
            let skin_id = arg_i64(req, 0).unwrap_or(0).max(1) as u32;
            ctx.read_profile(|p| {
                let Some(entry) = p
                    .va_config
                    .get("hero_skins")
                    .and_then(|s| s.get(&skin_id.to_string()))
                    .and_then(PlayerJson::as_object)
                else {
                    return Value::empty_array();
                };
                let refund = hero_skin_reborn_items(entry);
                if refund.is_empty() {
                    Value::empty_array()
                } else {
                    Value::dense_array(
                        refund
                            .into_iter()
                            .map(|(tid, qty)| {
                                Value::dense_array(vec![
                                    Value::Int(4),
                                    Value::Int(tid as i32),
                                    Value::Int(qty as i32),
                                ])
                            })
                            .collect(),
                    )
                }
            })
        }

        "heroSkin.reborn" => {
            let skin_id = arg_i64(req, 0).unwrap_or(0).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut skins = load_json_map(p, "hero_skins");
                    let Some(PlayerJson::Object(ref mut entry)) =
                        skins.get_mut(&skin_id.to_string())
                    else {
                        return Err(PlayerError::InvalidParameter("skin_not_owned".into()));
                    };
                    let lv = entry.get("lv").and_then(PlayerJson::as_u64).unwrap_or(0);
                    let cur_exp = entry
                        .get("cur_exp")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    let star = entry
                        .get("start_lv")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0)
                        .max(
                            entry
                                .get("star_lv")
                                .and_then(PlayerJson::as_u64)
                                .unwrap_or(0),
                        );
                    let refund = hero_skin_reborn_items(entry);
                    if lv == 0 && cur_exp == 0 && star == 0 && refund.is_empty() {
                        return Err(PlayerError::InvalidParameter(
                            "skin_nothing_to_reborn".into(),
                        ));
                    }
                    // Authentic skin.db heroSkin_config.reborn_cost = 2|0|100 (100 Gold).
                    p.consume_currency(CurrencyType::Gold, 100, now_ts)?;
                    for k in ["lv", "cur_exp", "start_lv", "star_lv"] {
                        entry.insert(k.into(), PlayerJson::from(0u32));
                    }
                    entry.remove("spent_items");
                    if star > 0 {
                        let cur_n = entry.get("num").and_then(PlayerJson::as_u64).unwrap_or(0);
                        entry.insert("num".into(), PlayerJson::from(cur_n.saturating_add(star)));
                    }
                    let mut delta = BagDelta::new();
                    for (tid, qty) in refund {
                        let (_, d) = p.add_item_with_delta(tid, qty, now_ts)?;
                        delta.merge(d);
                    }
                    p.va_config
                        .insert("hero_skins".into(), PlayerJson::Object(skins));
                    p.recalculate_fight_force();
                    Ok((delta, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        _ => None,
    }
}
