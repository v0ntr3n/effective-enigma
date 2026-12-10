use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let now_ts = ctx.now_ts;
    let _ = (uid, now_ts);
    match m {
        "wash.getInfo" | "dress.getInfo" => rpc_ok(Value::empty_array()),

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
                    hero.hero_star_level = hero.hero_star_level.saturating_add(1);
                    let lv = hero.hero_star_level;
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
                        let ev = p.evolve_hero(hid as u64, &explicit_sac_hids, 5_000, now_ts)?;
                        Ok((BagDelta::new(), (ev, explicit_sac_hids)))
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
                    vmap!(
                        "ret" => "ok", "hid" => hid as u64, "upgrade_level" => new_up as i32,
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

        "wash.doWash" | "wash.wash" | "wash.oneKeyWash" | "wash.save" | "wash.replaceWash"
        | "wash.cancel" | "wash.transferWash" | "wash.getBox" => {
            if matches!(m, "wash.cancel" | "wash.getBox") {
                return rpc_ok_str();
            }
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            if m == "wash.transferWash" {
                let to_hid = arg_i64(req, 1).unwrap_or(0);
                return ctx.mutate_sync_user(
                    |p| {
                        let from_wash = p
                            .heroes
                            .get(&(hid as u64))
                            .ok_or(PlayerError::HeroNotFound(hid as u64))?
                            .va_use_wash
                            .clone();
                        let target_hid = if to_hid > 0 && to_hid != hid {
                            p.heroes.get_mut(&(to_hid as u64)).map(|dst| {
                                dst.va_use_wash.extend(from_wash);
                                to_hid as u64
                            })
                        } else {
                            Some(hid as u64)
                        };
                        let wj = target_hid
                            .and_then(|id| p.heroes.get(&id))
                            .and_then(|h| {
                                h.to_vnsg2_hero_info().get("va_hero")?.get("wash").cloned()
                            })
                            .unwrap_or_else(PlayerJson::empty_object);
                        p.recalculate_fight_force();
                        Ok(wj)
                    },
                    |_, wj| player_json_to_amf3(&wj),
                );
            }
            let apply_replace = matches!(m, "wash.save" | "wash.replaceWash");
            let times = if m == "wash.oneKeyWash" {
                5
            } else {
                match arg_val(req, 1) {
                    Some(Value::Array { .. } | Value::Object(_)) => 1,
                    Some(v) if val_as_i64_loose(v) == Some(0) => 1,
                    other => match parse_optional_positive_u32(other, "invalid_wash_times") {
                        Ok(Some(n)) => n.min(10),
                        Ok(None) => 1,
                        Err(code) => return rpc_err(code),
                    },
                }
            };
            let use_gold = arg_i64(req, 2).unwrap_or(0) != 0;
            ctx.mutate_sync(
                |p| {
                    let (wj, d) =
                        p.wash_hero(hid as u64, times, apply_replace, use_gold, now_ts)?;
                    Ok((d, wj))
                },
                |_, wj| player_json_to_amf3(&wj),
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
                    let hero = p
                        .heroes
                        .get_mut(&(hid as u64))
                        .ok_or(PlayerError::HeroNotFound(hid as u64))?;
                    hero.dress_id = dress_id;
                    if dress_id > 0 && !p.dress_hero_info.contains(&dress_id) {
                        p.dress_hero_info.push(dress_id);
                    }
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
            ctx.mutate_sync_user(
                |p| {
                    let mut out = (0u32, 0u64);
                    match m {
                        "dress.setAttrDress" => p.attr_dress_id = dress_id,
                        "dress.reinforce" | "dress.reinforceOneKey" => {
                            let cur_lv = *p.dress_info.get(&dress_id).unwrap_or(&0);
                            if cur_lv >= 100 {
                                return Err(PlayerError::InvalidParameter(
                                    "dress_max_level".into(),
                                ));
                            }
                            let step = (if m == "dress.reinforceOneKey" { 5 } else { 1 })
                                .min(100 - cur_lv);
                            let cost = u64::from(step) * 10_000;
                            p.consume_currency(CurrencyType::Copper, cost, now_ts)?;
                            let lv = p.dress_info.entry(dress_id).or_insert(0);
                            *lv = (*lv).saturating_add(step).min(100);
                            out = (*lv, cost);
                        }
                        "dress.set" => {
                            p.dress_id = dress_id;
                            if dress_id > 0 {
                                p.dress_info.entry(dress_id).or_insert(1);
                            }
                        }
                        _ => {
                            p.dress_id = dress_id;
                            p.attr_dress_id = dress_id;
                            if dress_id > 0 {
                                let lv = p.dress_info.entry(dress_id).or_insert(1);
                                *lv = (*lv).saturating_add(1).min(100);
                            }
                        }
                    }
                    p.recalculate_fight_force();
                    Ok(out)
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
                    p.consume_currency(
                        CurrencyType::Copper,
                        30_000 + u64::from(cur_lv) * 10_000,
                        now_ts,
                    )?;
                    let ss_cost = 50 + u64::from(cur_lv) * 50;
                    if let Some(cur_ss) = p
                        .va_config
                        .get("star_soul")
                        .and_then(PlayerJson::as_u64)
                        .filter(|&s| s >= ss_cost)
                    {
                        p.va_config
                            .insert("star_soul".into(), PlayerJson::from(cur_ss - ss_cost));
                    }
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
                let rn = st
                    .get("reset_num")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0)
                    .saturating_add(1);
                p.consume_currency(CurrencyType::Gold, 200, now_ts)?;
                st.insert("pages".into(), PlayerJson::empty_object());
                st.insert("angry_skill".into(), PlayerJson::from(0));
                st.insert("gift_skill".into(), PlayerJson::from(0));
                st.insert("reset_num".into(), PlayerJson::from(rn));
                p.va_config
                    .insert("star_soul_state".into(), PlayerJson::Object(st));
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),

        "destiny.getDestinyInfo" | "newDestiny.getDestinyInfo" => ctx.read_profile(|p| {
            let assoc = if p.destiny > 0 {
                vec![("1".into(), Value::Int(p.destiny))]
            } else {
                Vec::new()
            };
            Value::Array {
                dense: Vec::new(),
                assoc,
            }
        }),

        "destiny.addNode" | "destiny.oneKeyAddNode" | "newDestiny.addNode" => {
            let req_node = arg_i64(req, 0).unwrap_or(0).max(0) as i32;
            let step = if m == "destiny.oneKeyAddNode" {
                5u32
            } else {
                1u32
            };
            ctx.mutate_sync_user(
                |p| {
                    p.destiny = if req_node > 0 {
                        p.destiny.max(req_node)
                    } else {
                        p.destiny.saturating_add(step as i32)
                    };
                    p.destiny_star = p.destiny_star.saturating_add(step);
                    p.recalculate_fight_force();
                    Ok((p.destiny, p.destiny_star))
                },
                |_, (dest, star)| {
                    if m == "destiny.oneKeyAddNode" {
                        Value::Int(dest)
                    } else {
                        vmap!("ret" => "ok", "destiny" => dest, "destiny_star" => star as i32)
                    }
                },
            )
        }
        _ => None,
    }
}
