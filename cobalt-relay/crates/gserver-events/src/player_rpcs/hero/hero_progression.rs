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
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut out = (0u32, 0u64);
                    match m {
                        "dress.setAttrDress" => p.attr_dress_id = dress_id,
                        "dress.reinforce" | "dress.reinforceOneKey" => {
                            let cur_lv = (*p.dress_info.get(&dress_id).unwrap_or(&1)).max(1);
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
                                return Err(PlayerError::InvalidParameter(
                                    "insufficient_fashion_essence".into(),
                                ));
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
                            p.dress_id = dress_id;
                            if dress_id > 0 {
                                p.dress_info.entry(dress_id).or_insert(1);
                            }
                        }
                        _ => {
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
                    p.consume_currency(
                        CurrencyType::Copper,
                        30_000 + u64::from(cur_lv) * 10_000,
                        now_ts,
                    )?;
                    let ss_cost = 50 + u64::from(cur_lv) * 50;
                    if let Some(cur_ss) = p
                        .va_config
                        .get("_ext_star_soul")
                        .and_then(PlayerJson::as_u64)
                        .filter(|&s| s >= ss_cost)
                    {
                        p.va_config
                            .insert("_ext_star_soul".into(), PlayerJson::from(cur_ss - ss_cost));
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
                            for v in pm.values() {
                                refund_ss = refund_ss
                                    .saturating_add(v.as_u64().unwrap_or(0).saturating_mul(500));
                            }
                        } else {
                            refund_ss = refund_ss
                                .saturating_add(pv.as_u64().unwrap_or(0).saturating_mul(500));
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
            let is_one_key = m == "destiny.oneKeyAddNode";
            ctx.mutate_sync(
                |p| {
                    let cur = p.destiny.max(0);
                    let target = if is_one_key {
                        if req_node > cur {
                            req_node.min(cur.saturating_add(10))
                        } else {
                            cur.saturating_add(5)
                        }
                    } else if req_node > cur {
                        req_node
                    } else {
                        cur.saturating_add(1)
                    };
                    let want_steps = (target - cur).max(1) as u32;
                    let mut lit = 0u32;
                    let mut delta = BagDelta::new();
                    for _ in 0..want_steps {
                        if p.destiny_star >= 1 {
                            p.destiny_star -= 1;
                            lit += 1;
                        } else if p.inventory.count_by_template(10_015) >= 1 {
                            delta.merge(p.remove_item_by_template_with_delta(10_015, 1)?.1);
                            lit += 1;
                        } else {
                            break;
                        }
                    }
                    if lit == 0 {
                        return Err(PlayerError::InvalidParameter(
                            "not_enough_destiny_star".into(),
                        ));
                    }
                    p.destiny = cur.saturating_add(lit as i32);
                    p.grant_currency(CurrencyType::Copper, u64::from(lit) * 10_000, now_ts);
                    p.grant_currency(CurrencyType::Gold, u64::from(lit) * 10, now_ts);
                    // Upgrade protagonist `utid`/`htid` at astrolabe quality milestones (12 / 24 / 48).
                    let tier_idx = if p.destiny >= 48 {
                        3usize
                    } else if p.destiny >= 24 {
                        2
                    } else if p.destiny >= 12 {
                        1
                    } else {
                        0
                    };
                    if tier_idx > 0 {
                        if let Some(proto) = gserver_data::PROTAGONISTS
                            .iter()
                            .find(|pr| pr.quality_htids.contains(&p.utid))
                        {
                            let cur_idx = proto
                                .quality_htids
                                .iter()
                                .position(|&id| id == p.utid)
                                .unwrap_or(0);
                            if tier_idx > cur_idx {
                                if let Some(&new_htid) = proto.quality_htids.get(tier_idx) {
                                    p.utid = new_htid;
                                    if let Some(ph) = p.heroes.get_mut(&p.protagonist_hid) {
                                        ph.htid = new_htid;
                                    }
                                }
                            }
                        }
                    }
                    p.recalculate_fight_force();
                    Ok((delta, (p.destiny, p.destiny_star)))
                },
                |_, (dest, star)| {
                    if is_one_key {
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
