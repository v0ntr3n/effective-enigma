//! Hero skin (`heroSkin.*`) RPC handlers, extracted from `skins_and_formation.rs`
//! to stay well under the Gate 1 25 KiB production file ceiling.

use super::*;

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
                    if skin_id > 0 {
                        let mut skins = load_json_map(p, "hero_skins");
                        if mode == 1 {
                            clear_skin_pos_for_slot(&mut skins, form_pos);
                        }
                        let key = skin_id.to_string();
                        let mut entry = skins
                            .get(&key)
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        ensure_skin_entry_defaults(&mut entry, skin_id);
                        if mode == 1 {
                            entry.insert("pos".into(), PlayerJson::from(form_pos));
                            p.formation.attr_skins.retain(|_, &mut sid| sid != skin_id);
                            if (1..=6).contains(&form_pos) {
                                p.formation.attr_skins.insert(form_pos as u8, skin_id);
                            }
                        }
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
                    let mut total_cnt = 0u32;
                    for (tid, cnt) in &mat_items {
                        if p.inventory.count_by_template(*tid) >= u64::from(*cnt) {
                            let (_, d) = p.remove_item_by_template_with_delta(*tid, *cnt)?;
                            delta.merge(d);
                            total_cnt = total_cnt.saturating_add(*cnt);
                        }
                    }
                    if total_cnt == 0 {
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
                    let cur_lv = entry.get("lv").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    let next_lv = cur_lv.saturating_add(total_cnt).min(100);
                    ensure_skin_entry_defaults(&mut entry, skin_id);
                    entry.insert("lv".into(), PlayerJson::from(next_lv));
                    entry.insert("cur_exp".into(), PlayerJson::from(0u32));
                    skins.insert(key, PlayerJson::Object(entry));
                    p.va_config
                        .insert("hero_skins".into(), PlayerJson::Object(skins));
                    p.recalculate_fight_force();
                    Ok((delta, next_lv))
                },
                |_, next_lv| vmap!("lv" => next_lv as i32, "cur_exp" => 0),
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
                    if cur_star >= 5 {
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
                let lv = p
                    .va_config
                    .get("hero_skins")
                    .and_then(|s| s.get(&skin_id.to_string()))
                    .and_then(|o| o.get("lv"))
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                if lv == 0 {
                    Value::empty_array()
                } else {
                    Value::dense_array(vec![Value::dense_array(vec![
                        Value::Int(1),
                        Value::Int(0),
                        Value::Int((lv * 10_000) as i32),
                    ])])
                }
            })
        }

        "heroSkin.reborn" => {
            let skin_id = arg_i64(req, 0).unwrap_or(0).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut skins = load_json_map(p, "hero_skins");
                    let Some(PlayerJson::Object(ref mut entry)) =
                        skins.get_mut(&skin_id.to_string())
                    else {
                        return Err(PlayerError::InvalidParameter("skin_not_owned".into()));
                    };
                    let lv = entry.get("lv").and_then(PlayerJson::as_u64).unwrap_or(0);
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
                    if lv == 0 && star == 0 {
                        return Err(PlayerError::InvalidParameter(
                            "skin_nothing_to_reborn".into(),
                        ));
                    }
                    p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                    for k in ["lv", "cur_exp", "start_lv", "star_lv"] {
                        entry.insert(k.into(), PlayerJson::from(0u32));
                    }
                    if star > 0 {
                        let cur_n = entry.get("num").and_then(PlayerJson::as_u64).unwrap_or(0);
                        entry.insert("num".into(), PlayerJson::from(cur_n.saturating_add(star)));
                    }
                    if lv > 0 {
                        p.grant_currency(CurrencyType::Copper, lv * 10_000, now_ts);
                    }
                    p.va_config
                        .insert("hero_skins".into(), PlayerJson::Object(skins));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        _ => None,
    }
}
