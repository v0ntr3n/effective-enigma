use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let now_ts = ctx.now_ts;
    let _ = (uid, now_ts);
    match m {
        "heroTitle.getAllHeroTitle" => ctx.read_profile(|p| {
            let title_data = p
                .va_config
                .get("hero_titles")
                .and_then(PlayerJson::as_object)
                .filter(|m| !m.is_empty())
                .map(|m| {
                    Value::map(m.iter().map(|(k, v)| {
                        let data = v.get("data").and_then(PlayerJson::as_i64).unwrap_or(1) as i32;
                        let time = v.get("time").and_then(PlayerJson::as_i64).unwrap_or(0);
                        (k.clone(), vmap!("data" => data, "time" => time as u64))
                    }))
                })
                .unwrap_or_else(Value::empty_array);
            let read_eq = |cfg_key: &str| {
                p.va_config
                    .get(cfg_key)
                    .filter(|v| v.as_object().is_some_and(|m| !m.is_empty()))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array)
            };
            vmap!(
                "titleData" => title_data,
                "equipTitle" => read_eq("hero_title_equip"),
                "equipAttrTitle" => read_eq("hero_title_equip_attr"),
            )
        }),

        "heroTitle.activate" | "heroTitle.equip" | "heroTitle.equipAttr" => {
            let title_id = arg_i64(req, 0).unwrap_or(0).max(0) as u32;
            ctx.mutate_sync_user(
                |p| {
                    if title_id > 0 {
                        let key = title_id.to_string();
                        let mut titles = load_json_map(p, "hero_titles");
                        let mut entry = titles
                            .get(&key)
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        entry.insert("data".into(), PlayerJson::from(1u32));
                        if m == "heroTitle.activate" {
                            entry.insert("time".into(), PlayerJson::from(now_ts));
                        } else {
                            entry
                                .entry("time".into())
                                .or_insert_with(|| PlayerJson::from(now_ts));
                        }
                        titles.insert(key, PlayerJson::Object(entry));
                        p.va_config
                            .insert("hero_titles".into(), PlayerJson::Object(titles));
                        if m == "heroTitle.equip" || m == "heroTitle.equipAttr" {
                            let cfg_key = if m == "heroTitle.equip" {
                                "hero_title_equip"
                            } else {
                                "hero_title_equip_attr"
                            };
                            let mut eq = load_json_map(p, cfg_key);
                            eq.insert("1".into(), PlayerJson::from(title_id));
                            p.va_config.insert(cfg_key.into(), PlayerJson::Object(eq));
                        }
                        p.recalculate_fight_force();
                    }
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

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
                    let mut skins = load_json_map(p, "hero_skins");
                    let key = skin_id.to_string();
                    let mut entry = skins
                        .get(&key)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let cur_lv = entry.get("lv").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    let next_lv = cur_lv.saturating_add(total_cnt.max(1)).min(100);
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
                    let mut entry = skins.get(&key).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let cur_star = entry.get("start_lv").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    if cur_star >= 5 {
                        return Err(PlayerError::InvalidParameter("skin_max_star".into()));
                    }
                    let next_star = cur_star.saturating_add(1);
                    let next_num = (entry.get("num").and_then(PlayerJson::as_u64).unwrap_or(0) as u32).saturating_sub(1);
                    ensure_skin_entry_defaults(&mut entry, skin_id);
                    entry.insert("start_lv".into(), PlayerJson::from(next_star));
                    entry.insert("star_lv".into(), PlayerJson::from(next_star));
                    entry.insert("num".into(), PlayerJson::from(next_num));
                    skins.insert(key, PlayerJson::Object(entry));
                    p.va_config.insert("hero_skins".into(), PlayerJson::Object(skins));
                    p.recalculate_fight_force();
                    Ok((next_star, next_num))
                },
                |_, (next_star, next_num)| {
                    vmap!("star_lv" => next_star as i32, "start_lv" => next_star as i32, "num" => next_num as i32)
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
                    if let Some(PlayerJson::Object(ref mut entry)) =
                        skins.get_mut(&skin_id.to_string())
                    {
                        let lv = entry.get("lv").and_then(PlayerJson::as_u64).unwrap_or(0);
                        for k in ["lv", "cur_exp", "start_lv", "star_lv"] {
                            entry.insert(k.into(), PlayerJson::from(0u32));
                        }
                        if lv > 0 {
                            p.grant_currency(CurrencyType::Copper, lv * 10_000, now_ts);
                        }
                    }
                    p.va_config
                        .insert("hero_skins".into(), PlayerJson::Object(skins));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "formationBook.levelUp" | "formationBook.useFormationBook" | "formationBook.reset" => {
            let book_id = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let count = arg_i64(req, 1).unwrap_or(1).clamp(1, 20) as u32;
            ctx.mutate_sync_user(
                |p| {
                    match m {
                        "formationBook.levelUp" => {
                            let lv = p
                                .formation
                                .formation_book
                                .lv_info
                                .entry(book_id)
                                .or_insert(0);
                            *lv = lv.saturating_add(count).min(100);
                        }
                        "formationBook.useFormationBook" => {
                            p.formation.formation_book.cur_use = book_id;
                            p.formation
                                .formation_book
                                .lv_info
                                .entry(book_id)
                                .or_insert(1);
                        }
                        _ => {
                            p.formation.formation_book.lv_info.remove(&book_id);
                            if p.formation.formation_book.cur_use == book_id {
                                p.formation.formation_book.cur_use = 0;
                            }
                        }
                    }
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "formation.getHeroes" | "formation.getSquad" | "formation.getExtra" => {
            let is_extra = m == "formation.getExtra";
            ctx.read_profile(|p| {
                let (max_slot, map) = if is_extra {
                    (12u8, &p.formation.partner)
                } else {
                    (6u8, &p.formation.position)
                };
                Value::dense_array(
                    (1..=max_slot)
                        .map(|slot| {
                            let hid = map.get(&slot).copied().unwrap_or(0);
                            u64_to_amf3(if hid > 0 && p.heroes.contains_key(&hid) {
                                hid
                            } else {
                                0
                            })
                        })
                        .collect(),
                )
            })
        }

        "formation.getOtherPositionInfo" | "formation.getOtherServerPositionInfo" => {
            let (a0, a1) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0));
            if m == "formation.getOtherServerPositionInfo" {
                if a0 <= 0 && a1 <= 0 {
                    return rpc_err("invalid_target_uid");
                }
                for cand in [a1, a0].into_iter().filter(|&v| v > 0).map(|v| v as u64) {
                    if let Some(val) = try_resolve_other_formation(ctx, uid, cand, true) {
                        return rpc_ok(val);
                    }
                }
                let fallback_uid = if a1 > 0 { a1 as u64 } else { a0 as u64 };
                if let Ok(mut synth_profile) = PlayerProfile::new_character(
                    fallback_uid,
                    fallback_uid.to_string(),
                    "2900161",
                    1,
                    format!("Player_{fallback_uid}"),
                    now_ts,
                    &gserver_player::StarterPackConfig::default(),
                ) {
                    synth_profile.dress_id = 0;
                    return rpc_ok(player_json_to_amf3(
                        &synth_profile.to_vnsg2_other_position_info(),
                    ));
                }
            }
            if a0 <= 0 {
                return rpc_err("invalid_target_uid");
            }
            if let Some(val) = try_resolve_other_formation(ctx, uid, a0 as u64, false) {
                return rpc_ok(val);
            }
            rpc_err("target_player_not_found")
        }

        "formation.setHeroToPosition" => {
            let (hid, slot) = match parse_hid_and_slot(&req.args, 6, false) {
                Ok(pair) => pair,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| p.set_hero_to_position(slot, hid).map(|_| ()),
                |_, ()| Value::Bool(true),
            )
        }

        "formation.unsetHeroFromPosition" => {
            let slot_i64 = arg_i64(req, 0).unwrap_or(0);
            if !(1..=6).contains(&slot_i64) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync(
                |p| Ok((p.unset_hero_from_position(slot_i64 as u8)?.1, ())),
                |_, ()| Value::Bool(true),
            )
        }

        "formation.transHero" => {
            let (sa, sb) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0));
            if !(1..=6).contains(&sa) || !(1..=6).contains(&sb) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync_user(
                |p| p.trans_hero(sa as u8, sb as u8),
                |_, ()| Value::Bool(true),
            )
        }

        "formation.set" => {
            let Some(first) = req.args.first() else {
                return rpc_err("missing_grid_formation");
            };
            let mut grid_map: BTreeMap<u8, u64> = BTreeMap::new();
            match first {
                Value::Array { dense, assoc } => {
                    for (idx, v) in dense.iter().enumerate() {
                        if let Some(hid) = val_as_i64_loose(v).filter(|&h| h > 0) {
                            let Ok(cell) = u8::try_from(idx + 1) else {
                                return rpc_err("invalid_grid_formation");
                            };
                            grid_map.insert(cell, hid as u64);
                        }
                    }
                    for (k, v) in assoc {
                        if let Some(hid) = val_as_i64_loose(v).filter(|&h| h > 0) {
                            grid_map.insert(k.parse().unwrap_or(0), hid as u64);
                        }
                    }
                }
                Value::Object(obj) => {
                    for (k, v) in obj.iter() {
                        if let Some(hid) = val_as_i64_loose(v).filter(|&h| h > 0) {
                            grid_map.insert(k.parse().unwrap_or(0), hid as u64);
                        }
                    }
                }
                _ => return rpc_err("invalid_grid_formation"),
            }
            ctx.mutate_quiet(|p| {
                p.set_grid_formation(grid_map)
                    .map(|()| Value::String("ok".into()))
            })
        }

        "formation.openPartner" | "formation.openBuddy" => {
            let is_partner = m == "formation.openPartner";
            let max_s = if is_partner { 12 } else { 8 };
            let slot = arg_i64(req, 0).unwrap_or(0);
            if !(1..=max_s).contains(&slot) {
                return rpc_err("invalid_formation_slot");
            }
            // Authentic `current_config.db` (`union_open_gold = 500|7~1000|8~1500|9~2000|10~0|11~0|12`)
            // and `buddy.db` (`open_cost` gold column for slots 1..=4).
            let gold_cost: u64 = if is_partner {
                match slot {
                    7 => 500,
                    8 => 1_000,
                    9 => 1_500,
                    10 => 2_000,
                    _ => 0,
                }
            } else {
                match slot {
                    1 => 2_000,
                    2 => 2_500,
                    3 => 3_000,
                    4 => 4_000,
                    _ => 0,
                }
            };
            ctx.mutate_sync_user(
                |p| {
                    if is_partner {
                        p.open_partner(slot as u8, gold_cost, now_ts)?;
                    } else {
                        p.open_buddy(slot as u8, gold_cost, now_ts)?;
                    }
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "formation.setPartner" | "formation.setBuddy" => {
            let is_partner = m == "formation.setPartner";
            let (hid, slot) =
                match parse_hid_and_slot(&req.args, if is_partner { 12 } else { 8 }, true) {
                    Ok(pair) => pair,
                    Err(code) => return rpc_err(code),
                };
            ctx.mutate_sync_user(
                |p| {
                    if is_partner {
                        p.set_partner(slot, hid)?;
                    } else {
                        p.set_buddy(slot, hid)?;
                    }
                    Ok(())
                },
                |_, ()| Value::Bool(true),
            )
        }

        "formation.unsetMultiPartner" => {
            let mut slots = Vec::new();
            if let Some(Value::Array { dense, .. }) = req.args.first() {
                for v in dense {
                    if let Some(s) = val_as_i64_loose(v) {
                        if !(1..=12).contains(&s) {
                            return rpc_err("invalid_formation_slot");
                        }
                        slots.push(s as u8);
                    }
                }
            }
            ctx.mutate_sync_user(
                |p| {
                    p.unset_multi_partner((!slots.is_empty()).then_some(slots.as_slice()))?;
                    Ok(())
                },
                |_, ()| Value::Bool(true),
            )
        }

        "formation.buddyLvUp" => {
            let slot = arg_i64(req, 0).unwrap_or(1);
            if !(1..=8).contains(&slot) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync_user(
                |p| p.buddy_lv_up(slot as u8, 10_000, now_ts),
                |_, _lv| Value::String("ok".into()),
            )
        }
        _ => None,
    }
}
