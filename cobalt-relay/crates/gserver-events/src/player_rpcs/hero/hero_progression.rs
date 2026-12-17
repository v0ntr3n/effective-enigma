use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let now_ts = ctx.now_ts;
    let _ = (uid, now_ts);
    match m {
        "dress.getInfo" => ctx.read_profile(|p| {
            Value::map(
                p.dress_info
                    .iter()
                    .map(|(id, &lv)| (id.to_string(), Value::Int(lv as i32))),
            )
        }),

        "hero.getAllHeroes" => ctx.read_profile(|p| {
            if p.heroes.is_empty() {
                Value::empty_array()
            } else {
                Value::map(
                    p.heroes
                        .iter()
                        .map(|(hid, h)| (hid.to_string(), hero_wire_amf3(h))),
                )
            }
        }),

        "hero.heroLevelUp" | "hero.levelUp" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let raw_levels_arg = req
                .args
                .get(1)
                .or_else(|| req.arg_zero().and_then(|_| req.arg_at_lua0(2)));
            let levels = match parse_optional_positive_u32(raw_levels_arg, "invalid_level_count") {
                Ok(Some(n)) => n.min(50),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    let out = p.hero_level_up_vnsg2(hid as u64, levels, now_ts)?;
                    Ok((out.bag_deltas.clone(), out))
                },
                |updated, out| {
                    let item_cost = if out.item_cost.is_empty() {
                        Value::empty_array()
                    } else {
                        Value::map(out.item_cost.iter().map(|(t, c)| (t.to_string(), Value::Int(*c as i32))))
                    };
                    vmap!(
                        "ret" => "ok", "hid" => out.hid, "oldLv" => out.old_lv as i32,
                        "newlv" => out.newlv as i32, "level" => out.newlv as i32,
                        "exp" => out.exp_delta, "itemCost" => item_cost, "fight_force" => updated.fc,
                    )
                },
            )
        }

        "hero.skillLevelUp" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let explicit_skill_id =
                match parse_optional_positive_u32(arg_val(req, 1), "invalid_skill_id") {
                    Ok(v) => v,
                    Err(code) => return rpc_err(code),
                };
            let ds = ctx.data_store;
            ctx.mutate_sync_user(
                |p| {
                    if !p.heroes.contains_key(&(hid as u64)) {
                        return Err(PlayerError::HeroNotFound(hid as u64));
                    }
                    p.consume_currency(CurrencyType::Copper, 2_000, now_ts)?;
                    let hero = p.heroes.get_mut(&(hid as u64)).expect("checked");
                    let skill_id = explicit_skill_id.unwrap_or_else(|| {
                        ds.resolve_hero_battle_skills(hero.htid, hero.awake_rank)
                            .normal_skill_id
                    });
                    if !hero.talent.contains(&skill_id) {
                        hero.talent.push(skill_id);
                    }
                    let sk_key = format!("hero_skill_lv_{}_{}", hid, skill_id);
                    let lv = p
                        .va_config
                        .get(&sk_key)
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0)
                        .saturating_add(1) as u32;
                    p.va_config.insert(sk_key, PlayerJson::from(lv));
                    p.recalculate_fight_force();
                    Ok(lv)
                },
                |_, lv| vmap!("ret" => "ok", "hid" => hid as u64, "skill_lv" => lv as i32),
            )
        }

        "evolve.doEvolve" | "evolve.oneKeyEvolve" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let one_key = m == "evolve.oneKeyEvolve";
            let mut explicit_sac_hids = Vec::new();
            if let Some(second) = req.args.get(1) {
                collect_u64_ids_from_value(second, &mut explicit_sac_hids);
            }
            let is_tm = ctx.is_tm;
            ctx.mutate_sync(
                |p| {
                    if !explicit_sac_hids.is_empty() {
                        let cur_ev = p
                            .heroes
                            .get(&(hid as u64))
                            .ok_or(PlayerError::HeroNotFound(hid as u64))?
                            .evolve_level;
                        for &shid in &explicit_sac_hids {
                            let sh = p.heroes.get(&shid).ok_or(PlayerError::HeroNotFound(shid))?;
                            if sh.is_lock != 0 {
                                return Err(PlayerError::InvalidParameter(
                                    "locked hero cannot be sacrificed".into(),
                                ));
                            }
                            if p.formation.is_hero_deployed(shid) {
                                return Err(PlayerError::InvalidParameter(
                                    "deployed hero cannot be sacrificed".into(),
                                ));
                            }
                        }
                        let need_pills = cur_ev.saturating_add(1).saturating_mul(20);
                        let avail_pills = p.inventory.count_by_template(10_010);
                        if avail_pills < u64::from(need_pills) {
                            return Err(PlayerError::InsufficientItemCount {
                                template_id: 10_010,
                                available: avail_pills,
                                required: u64::from(need_pills),
                            });
                        }
                        let ev = p.evolve_hero(hid as u64, &explicit_sac_hids, 5_000, now_ts)?;
                        let (_, d) = p.remove_item_by_template_with_delta(10_010, need_pills)?;
                        Ok((d, (ev, explicit_sac_hids)))
                    } else if is_tm {
                        let out = p.evolve_hero_tm_vnsg2(hid as u64, one_key, now_ts)?;
                        Ok((out.bag_deltas, (out.new_evolve_lv, out.del_hero_hids)))
                    } else {
                        let out = p.evolve_hero_vnsg2(hid as u64, one_key, now_ts)?;
                        Ok((out.bag_deltas, (out.new_evolve_lv, out.del_hero_hids)))
                    }
                },
                |updated, (new_ev, del_hids)| {
                    vmap!(
                        "ret" => "ok", "hid" => hid as u64,
                        "newEvolvelv" => new_ev as i32, "evolve_level" => new_ev as i32,
                        "delHeroHids" => Value::dense_array(del_hids.into_iter().map(u64_to_amf3).collect()),
                        "fight_force" => updated.fc,
                    )
                },
            )
        }

        "evolve.surmount" | "hero.upgrade" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            ctx.mutate_sync_user(
                |p| p.upgrade_hero(hid as u64, 5_000, now_ts),
                |updated, new_up| {
                    let htid = updated.heroes.get(&(hid as u64)).map_or(0, |h| h.htid);
                    vmap!(
                        "ret" => "ok", "hid" => hid as u64, "htid" => htid as i32,
                        "upgrade_level" => new_up as i32,
                        "delHeroHids" => Value::empty_array(), "fight_force" => updated.fc,
                    )
                },
            )
        }

        "hero.awake" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            ctx.mutate_sync(
                |p| {
                    let (rk, lv, d) = p.awake_hero(hid as u64, now_ts)?;
                    Ok((d, (rk, lv)))
                },
                |updated, (rk, lv)| {
                    vmap!(
                        "ret" => "ok", "hid" => hid as u64,
                        "awake_rank" => rk as i32, "awake_level" => lv as i32,
                        "delHeroHids" => Value::empty_array(), "fight_force" => updated.fc,
                    )
                },
            )
        }

        "hero.lock" | "hero.unLock" | "hero.unlock" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            ctx.mutate_quiet(|p| {
                p.set_hero_lock(hid as u64, m == "hero.lock")
                    .map(|()| Value::String("ok".into()))
            })
        }

        "herostar.levelUp"
        | "herostar.oneKeylevelUp"
        | "herostar.oneKeyLevelUp"
        | "herostar.levelUpToMax"
        | "hero.upgradeStar" => {
            let hid = arg_i64(req, 0).unwrap_or_else(|| {
                ctx.store
                    .get_player(uid)
                    .map_or(0, |p| p.protagonist_hid as i64)
            });
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let is_auto = m != "herostar.levelUp";
            ctx.mutate_sync(
                |p| {
                    let (lv, pos, d) = p.upgrade_hero_star(hid as u64, is_auto, now_ts)?;
                    Ok((d, (lv, pos)))
                },
                |_, (lv, pos)| {
                    if !is_auto {
                        Value::Bool(true)
                    } else {
                        vmap!("curPos" => pos as i32, "curLevel" => lv as i32, "failPos" => Value::empty_array())
                    }
                },
            )
        }

        "heroPill.addPill"
        | "heroPill.oneKeyAddPill"
        | "heroPill.levelUp"
        | "heroPill.promote"
        | "heroPill.inlay"
        | "heroPill.inlayOnekey"
        | "heroPill.compose"
        | "heroPill.composeOnekey" => {
            if matches!(m, "heroPill.compose" | "heroPill.composeOnekey") {
                let raw_tid = arg_i64(req, 0).unwrap_or(0).max(0) as u32;
                return ctx.mutate_sync_bag_only(
                    |p| {
                        Ok((
                            p.hero_pill_compose(raw_tid, m == "heroPill.composeOnekey", now_ts)?,
                            (),
                        ))
                    },
                    |_, ()| Value::String("ok".into()),
                );
            }
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let req_pos = arg_i64(req, 1).filter(|&v| v > 0).map(|v| v as u32);
            match m {
                "heroPill.promote" | "heroPill.levelUp" => ctx.mutate_sync(
                    |p| Ok((p.hero_pill_promote(hid as u64, now_ts)?.3, ())),
                    |_, ()| Value::empty_array(),
                ),
                "heroPill.inlayOnekey" | "heroPill.oneKeyAddPill" => ctx.mutate_sync(
                    |p| Ok((p.hero_pill_inlay_onekey(hid as u64, now_ts)?.2, ())),
                    |_, ()| Value::String("ok".into()),
                ),
                _ => ctx.mutate_sync(
                    |p| Ok((p.hero_pill_inlay(hid as u64, req_pos, now_ts)?.2, ())),
                    |_, ()| Value::String("ok".into()),
                ),
            }
        }

        "dressHero.getInfo" => ctx.read_profile(|p| {
            if p.dress_hero_info.is_empty() {
                Value::empty_array()
            } else {
                Value::dense_array(
                    p.dress_hero_info
                        .iter()
                        .map(|&id| Value::Int(id as i32))
                        .collect(),
                )
            }
        }),

        "dressHero.setDress" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let dress_id = match parse_optional_nonneg_u32(arg_val(req, 1), "invalid_dress_id") {
                Ok(opt) => opt.unwrap_or(0),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| {
                    let owns_skin = p
                        .va_config
                        .get("hero_skins")
                        .and_then(PlayerJson::as_object)
                        .is_some_and(|m| m.contains_key(&dress_id.to_string()));
                    if dress_id > 0
                        && !p.dress_hero_info.contains(&dress_id)
                        && !p.dress_info.contains_key(&dress_id)
                        && !owns_skin
                    {
                        return Err(PlayerError::InvalidParameter("dress_not_owned".into()));
                    }
                    let hero = p
                        .heroes
                        .get_mut(&(hid as u64))
                        .ok_or(PlayerError::HeroNotFound(hid as u64))?;
                    hero.dress_id = dress_id;
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "dress.wear"
        | "dress.setDress"
        | "dress.set"
        | "dress.setAttrDress"
        | "dress.strengthen"
        | "dress.reinforce"
        | "dress.reinforceOneKey" => {
            let dress_id = if matches!(m, "dress.set" | "dress.setAttrDress") {
                match parse_optional_nonneg_u32(arg_val(req, 0), "invalid_dress_id") {
                    Ok(opt) => opt.unwrap_or(0),
                    Err(code) => return rpc_err(code),
                }
            } else {
                match parse_optional_positive_u32(arg_val(req, 0), "invalid_dress_id") {
                    Ok(opt) => opt.unwrap_or(1),
                    Err(code) => return rpc_err(code),
                }
            };
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut out = (0u32, 0u64);
                    match m {
                        "dress.setAttrDress" => {
                            if dress_id > 0 && !p.dress_info.contains_key(&dress_id) {
                                return Err(PlayerError::InvalidParameter(
                                    "dress_not_owned".into(),
                                ));
                            }
                            p.attr_dress_id = dress_id;
                        }
                        "dress.reinforce" | "dress.strengthen" | "dress.reinforceOneKey" => {
                            let Some(&raw_lv) = p.dress_info.get(&dress_id) else {
                                return Err(PlayerError::InvalidParameter(
                                    "dress_not_owned".into(),
                                ));
                            };
                            let cur_lv = raw_lv.max(1);
                            if cur_lv >= 100 {
                                return Err(PlayerError::InvalidParameter(
                                    "dress_max_level".into(),
                                ));
                            }
                            let step = (if m == "dress.reinforceOneKey" { 5 } else { 1 })
                                .min(100 - cur_lv);
                            let mut need_essence = 0u32;
                            let mut need_copper = 0u64;
                            for lv in cur_lv..cur_lv + step {
                                let (e, c) = gserver_player::dress_level_cost(lv);
                                need_essence = need_essence.saturating_add(e);
                                need_copper = need_copper.saturating_add(c);
                            }
                            if p.inventory.count_by_template(10_015) < u64::from(need_essence) {
                                return Err(PlayerError::InsufficientItemCount {
                                    template_id: 10_015,
                                    available: p.inventory.count_by_template(10_015),
                                    required: u64::from(need_essence),
                                });
                            }
                            p.consume_currency(CurrencyType::Copper, need_copper, now_ts)?;
                            let (_, d) =
                                p.remove_item_by_template_with_delta(10_015, need_essence)?;
                            delta.merge(d);
                            let next_lv = cur_lv.saturating_add(step).min(100);
                            p.dress_info.insert(dress_id, next_lv);
                            out = (step, need_copper);
                        }
                        "dress.set" => {
                            if dress_id > 0 && !p.dress_info.contains_key(&dress_id) {
                                return Err(PlayerError::InvalidParameter(
                                    "dress_not_owned".into(),
                                ));
                            }
                            p.dress_id = dress_id;
                        }
                        _ => {
                            if dress_id > 0 && !p.dress_info.contains_key(&dress_id) {
                                return Err(PlayerError::InvalidParameter(
                                    "dress_not_owned".into(),
                                ));
                            }
                            p.dress_id = dress_id;
                            p.attr_dress_id = dress_id;
                        }
                    }
                    p.recalculate_fight_force();
                    Ok((delta, out))
                },
                |_, (lv, copper)| {
                    if m == "dress.reinforceOneKey" {
                        vmap!("level" => lv as i32, "copper" => copper)
                    } else {
                        Value::Bool(true)
                    }
                },
            )
        }

        "starSoul.getStarSoul" => ctx.read_profile(|p| {
            let st = p
                .va_config
                .get("star_soul_state")
                .cloned()
                .unwrap_or_else(PlayerJson::empty_object);
            let pages_val = st
                .get("pages")
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            let get_i = |k: &str| st.get(k).and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
            Value::dense_array(vec![
                pages_val,
                vmap!("angry_skill" => get_i("angry_skill"), "gift_skill" => get_i("gift_skill")),
                vmap!("reset_num" => get_i("reset_num")),
            ])
        }),

        "starSoul.upgradeStarSoul" => {
            let point_id = arg_i64(req, 0).unwrap_or(10101).max(1) as u32;
            let page_id = (point_id / 10_000).max(1);
            ctx.mutate_sync_user(
                |p| {
                    let mut st = load_json_map(p, "star_soul_state");
                    let pts = st
                        .entry("pages".into())
                        .or_insert_with(PlayerJson::empty_object)
                        .as_object_mut()
                        .expect("object")
                        .entry(page_id.to_string())
                        .or_insert_with(PlayerJson::empty_object)
                        .as_object_mut()
                        .expect("object")
                        .entry("star_soul".into())
                        .or_insert_with(PlayerJson::empty_object)
                        .as_object_mut()
                        .expect("object");
                    let cur_lv = pts
                        .get(&point_id.to_string())
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0) as u32;
                    let ss_cost = 50 + u64::from(cur_lv) * 50;
                    let cur_ss = p
                        .va_config
                        .get("_ext_star_soul")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    if cur_ss < ss_cost {
                        return Err(PlayerError::InsufficientCurrency {
                            currency: "star_soul",
                            available: cur_ss,
                            required: ss_cost,
                        });
                    }
                    p.consume_currency(
                        CurrencyType::Copper,
                        30_000 + u64::from(cur_lv) * 10_000,
                        now_ts,
                    )?;
                    p.va_config
                        .insert("_ext_star_soul".into(), PlayerJson::from(cur_ss - ss_cost));
                    pts.insert(
                        point_id.to_string(),
                        PlayerJson::from(cur_lv.saturating_add(1)),
                    );
                    p.va_config
                        .insert("star_soul_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "starSoul.setSkill" | "starSoul.unsetSkill" => {
            let skill_id = arg_i64(req, 0).unwrap_or(0).max(0) as u32;
            let val = if m == "starSoul.unsetSkill" {
                0
            } else {
                skill_id
            };
            let key = if matches!(skill_id, 2 | 5 | 8 | 11 | 14 | 17 | 20 | 23 | 26 | 29) {
                "angry_skill"
            } else {
                "gift_skill"
            };
            ctx.mutate_quiet(|p| {
                let mut st = load_json_map(p, "star_soul_state");
                st.insert(key.into(), PlayerJson::from(val));
                p.va_config
                    .insert("star_soul_state".into(), PlayerJson::Object(st));
                Ok(Value::String("ok".into()))
            })
        }

        "starSoul.resetStarSoul" => ctx.mutate_sync_user(
            |p| {
                let mut st = load_json_map(p, "star_soul_state");
                let prev_rn = st
                    .get("reset_num")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                let reset_cost = ((prev_rn + 1) * 50).min(200);
                p.consume_currency(CurrencyType::Gold, reset_cost, now_ts)?;
                let mut refund_ss = 0u64;
                if let Some(pages) = st.get("pages").and_then(PlayerJson::as_object) {
                    for pv in pages.values() {
                        if let Some(pm) = pv.as_object() {
                            if let Some(ss_map) =
                                pm.get("star_soul").and_then(PlayerJson::as_object)
                            {
                                for v in ss_map.values() {
                                    let lv = v.as_u64().unwrap_or(0);
                                    refund_ss = refund_ss
                                        .saturating_add(50 * lv.saturating_mul(lv + 1) / 2);
                                }
                            } else {
                                for v in pm.values() {
                                    let lv = v.as_u64().unwrap_or(0);
                                    refund_ss = refund_ss
                                        .saturating_add(50 * lv.saturating_mul(lv + 1) / 2);
                                }
                            }
                        }
                    }
                }
                if refund_ss > 0 {
                    let cur_ss = p
                        .va_config
                        .get("_ext_star_soul")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    p.va_config.insert(
                        "_ext_star_soul".into(),
                        PlayerJson::from(cur_ss.saturating_add(refund_ss)),
                    );
                }
                st.insert("pages".into(), PlayerJson::empty_object());
                st.insert("angry_skill".into(), PlayerJson::from(0));
                st.insert("gift_skill".into(), PlayerJson::from(0));
                st.insert(
                    "reset_num".into(),
                    PlayerJson::from(prev_rn.saturating_add(1)),
                );
                p.va_config
                    .insert("star_soul_state".into(), PlayerJson::Object(st));
                p.recalculate_fight_force();
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),

        _ => None,
    }
}
