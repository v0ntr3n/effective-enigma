use super::ctx::*;
use crate::bridge::{dto_to_amf3, player_json_to_amf3, u64_to_amf3};
use gserver_player::{
    BagDelta, CurrencyType, EquipSlotType, JsonValue as PlayerJson, PlayerError, PlayerProfile,
};
use gserver_protocol::{RpcRequest, Value};
use std::collections::BTreeMap;

fn load_json_map(p: &PlayerProfile, key: &str) -> BTreeMap<String, PlayerJson> {
    p.va_config
        .get(key)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default()
}

fn ensure_skin_entry_defaults(entry: &mut BTreeMap<String, PlayerJson>, skin_id: u32) {
    entry.insert("skin_id".into(), PlayerJson::from(skin_id));
    for key in ["lv", "cur_exp", "start_lv", "star_lv", "num", "pos"] {
        entry
            .entry(key.into())
            .or_insert_with(|| PlayerJson::from(0u32));
    }
}

fn clear_skin_pos_for_slot(skins: &mut BTreeMap<String, PlayerJson>, pos: u64) {
    for obj in skins.values_mut() {
        if let Some(m_obj) = obj.as_object_mut() {
            if m_obj.get("pos").and_then(PlayerJson::as_u64) == Some(pos) {
                m_obj.insert("pos".into(), PlayerJson::from(0u32));
            }
        }
    }
}

fn enrich_arena_npc_dto(target_uid: u64, dto: gserver_gameplay::protocol::DtoValue) -> Value {
    let hydrated_bag =
        player_json_to_amf3(&gserver_player::InventoryState::new().to_vnsg2_bag_info());
    let mut base = dto_to_amf3(&dto, true);
    let uinfo = dto
        .get("userInfo")
        .and_then(|u| u.get(&target_uid.to_string()));
    let uname = uinfo
        .and_then(|u| u.get("uname"))
        .and_then(|v| v.as_str())
        .unwrap_or("ĐấuSĩ")
        .to_owned();
    let level = uinfo
        .and_then(|u| u.get("level"))
        .and_then(|v| v.as_i64())
        .unwrap_or(1) as i32;
    let fc = uinfo
        .and_then(|u| u.get("fight_force"))
        .and_then(|v| v.as_u64())
        .unwrap_or(1_000);
    let arr_hero = base
        .get_field("allHeros")
        .cloned()
        .unwrap_or_else(Value::empty_array);
    let pos = base
        .get_field("position")
        .cloned()
        .unwrap_or_else(Value::empty_array);
    if let Value::Array { ref mut assoc, .. } = base {
        for (k, v) in [
            ("uid", u64_to_amf3(target_uid)),
            ("uname", Value::String(uname)),
            ("level", Value::Int(level)),
            ("vip", Value::Int(0)),
            ("fight_force", u64_to_amf3(fc)),
            ("fc", u64_to_amf3(fc)),
            ("arrHero", arr_hero),
            ("squad", pos),
            ("littleFriend", Value::empty_array()),
            ("arrLittleFriend", Value::empty_array()),
            ("attrExtra", Value::empty_array()),
            ("pill", Value::empty_array()),
            ("bagInfo", hydrated_bag),
        ] {
            if !assoc.iter().any(|(ek, _)| ek == k) {
                assoc.push((k.to_owned(), v));
            }
        }
    }
    base
}

fn try_resolve_other_formation(
    ctx: &RpcCtx<'_>,
    caller_uid: u64,
    cand: u64,
    allow_pid_lookup: bool,
) -> Option<Value> {
    if let Some(other) = ctx.store.get_player(cand) {
        return Some(player_json_to_amf3(&other.to_vnsg2_other_position_info()));
    }
    if allow_pid_lookup {
        if let Some(by_pid) = ctx
            .store
            .all_players()
            .find(|pl| pl.pid == cand.to_string())
        {
            return Some(player_json_to_amf3(&by_pid.to_vnsg2_other_position_info()));
        }
    }
    let active_players = ctx.gameplay.players_map(ctx.is_tm);
    if let Some(npc_dto) = ctx
        .gameplay
        .arena
        .build_other_formation_dto(cand, ctx.is_tm)
    {
        return Some(enrich_arena_npc_dto(cand, npc_dto));
    }
    if active_players.contains_key(&cand) || (900_001..=900_050).contains(&cand) {
        let fb = active_players
            .get(&caller_uid)
            .cloned()
            .unwrap_or_else(|| gserver_gameplay::player::PlayerState::new(caller_uid, "Player", 1));
        let npc_dto = ctx.gameplay.arena.build_other_formation_for_target(
            &cand.to_string(),
            &fb,
            active_players,
            ctx.is_tm,
        );
        return Some(enrich_arena_npc_dto(cand, npc_dto));
    }
    None
}

#[allow(clippy::too_many_lines, clippy::cognitive_complexity)]
pub(super) fn try_handle_hero_formation_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    let uid = ctx.uid;
    let now_ts = ctx.now_ts;
    match m {
        "wash.getInfo" | "dress.getInfo" => rpc_ok(Value::empty_array()),

        "hero.getAllHeroes" => ctx.read_profile(|p| {
            if p.heroes.is_empty() {
                Value::empty_array()
            } else {
                Value::map(p.heroes.iter().map(|(hid, h)| (hid.to_string(), hero_wire_amf3(h))))
            }
        }),

        "hero.heroLevelUp" | "hero.levelUp" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let raw_levels_arg = req.args.get(1).or_else(|| req.arg_zero().and_then(|_| req.arg_at_lua0(2)));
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
            let explicit_skill_id = match parse_optional_positive_u32(arg_val(req, 1), "invalid_skill_id") {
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
                        ds.resolve_hero_battle_skills(hero.htid, hero.awake_rank).normal_skill_id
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
            ctx.mutate_quiet(|p| p.set_hero_lock(hid as u64, m == "hero.lock").map(|()| Value::String("ok".into())))
        }

        "herostar.levelUp"
        | "herostar.oneKeylevelUp"
        | "herostar.oneKeyLevelUp"
        | "herostar.levelUpToMax"
        | "hero.upgradeStar" => {
            let hid = arg_i64(req, 0).unwrap_or_else(|| {
                ctx.store.get_player(uid).map_or(0, |p| p.protagonist_hid as i64)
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

        "wash.doWash"
        | "wash.wash"
        | "wash.oneKeyWash"
        | "wash.save"
        | "wash.replaceWash"
        | "wash.cancel"
        | "wash.transferWash"
        | "wash.getBox" => {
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
                            .and_then(|h| h.to_vnsg2_hero_info().get("va_hero")?.get("wash").cloned())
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
                    let (wj, d) = p.wash_hero(hid as u64, times, apply_replace, use_gold, now_ts)?;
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
                    |p| Ok((p.hero_pill_compose(raw_tid, m == "heroPill.composeOnekey", now_ts)?, ())),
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
                Value::dense_array(p.dress_hero_info.iter().map(|&id| Value::Int(id as i32)).collect())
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
                    let hero = p.heroes.get_mut(&(hid as u64)).ok_or(PlayerError::HeroNotFound(hid as u64))?;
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
                                return Err(PlayerError::InvalidParameter("dress_max_level".into()));
                            }
                            let step = (if m == "dress.reinforceOneKey" { 5 } else { 1 }).min(100 - cur_lv);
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
            let st = p.va_config.get("star_soul_state").cloned().unwrap_or_else(PlayerJson::empty_object);
            let pages_val = st.get("pages").map(player_json_to_amf3).unwrap_or_else(Value::empty_array);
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
                    let cur_lv = pts.get(&point_id.to_string()).and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    p.consume_currency(CurrencyType::Copper, 30_000 + u64::from(cur_lv) * 10_000, now_ts)?;
                    let ss_cost = 50 + u64::from(cur_lv) * 50;
                    if let Some(cur_ss) = p.va_config.get("star_soul").and_then(PlayerJson::as_u64).filter(|&s| s >= ss_cost) {
                        p.va_config.insert("star_soul".into(), PlayerJson::from(cur_ss - ss_cost));
                    }
                    pts.insert(point_id.to_string(), PlayerJson::from(cur_lv.saturating_add(1)));
                    p.va_config.insert("star_soul_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "starSoul.setSkill" | "starSoul.unsetSkill" => {
            let skill_id = arg_i64(req, 0).unwrap_or(0).max(0) as u32;
            let val = if m == "starSoul.unsetSkill" { 0 } else { skill_id };
            let key = if matches!(skill_id, 2 | 5 | 8 | 11 | 14 | 17 | 20 | 23 | 26 | 29) {
                "angry_skill"
            } else {
                "gift_skill"
            };
            ctx.mutate_quiet(|p| {
                let mut st = load_json_map(p, "star_soul_state");
                st.insert(key.into(), PlayerJson::from(val));
                p.va_config.insert("star_soul_state".into(), PlayerJson::Object(st));
                Ok(Value::String("ok".into()))
            })
        }

        "starSoul.resetStarSoul" => ctx.mutate_sync_user(
            |p| {
                let mut st = load_json_map(p, "star_soul_state");
                let rn = st.get("reset_num").and_then(PlayerJson::as_u64).unwrap_or(0).saturating_add(1);
                p.consume_currency(CurrencyType::Gold, 200, now_ts)?;
                st.insert("pages".into(), PlayerJson::empty_object());
                st.insert("angry_skill".into(), PlayerJson::from(0));
                st.insert("gift_skill".into(), PlayerJson::from(0));
                st.insert("reset_num".into(), PlayerJson::from(rn));
                p.va_config.insert("star_soul_state".into(), PlayerJson::Object(st));
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),

        "destiny.getDestinyInfo" | "newDestiny.getDestinyInfo" => ctx.read_profile(|p| {
            let assoc = if p.destiny > 0 { vec![("1".into(), Value::Int(p.destiny))] } else { Vec::new() };
            Value::Array { dense: Vec::new(), assoc }
        }),

        "destiny.addNode" | "destiny.oneKeyAddNode" | "newDestiny.addNode" => {
            let req_node = arg_i64(req, 0).unwrap_or(0).max(0) as i32;
            let step = if m == "destiny.oneKeyAddNode" { 5u32 } else { 1u32 };
            ctx.mutate_sync_user(
                |p| {
                    p.destiny = if req_node > 0 { p.destiny.max(req_node) } else { p.destiny.saturating_add(step as i32) };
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
                        let mut entry = titles.get(&key).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        entry.insert("data".into(), PlayerJson::from(1u32));
                        if m == "heroTitle.activate" {
                            entry.insert("time".into(), PlayerJson::from(now_ts));
                        } else {
                            entry.entry("time".into()).or_insert_with(|| PlayerJson::from(now_ts));
                        }
                        titles.insert(key, PlayerJson::Object(entry));
                        p.va_config.insert("hero_titles".into(), PlayerJson::Object(titles));
                        if m == "heroTitle.equip" || m == "heroTitle.equipAttr" {
                            let cfg_key = if m == "heroTitle.equip" { "hero_title_equip" } else { "hero_title_equip_attr" };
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
                    let sid = v.get("skin_id").and_then(PlayerJson::as_i64).or_else(|| k.parse::<i64>().ok())? as i32;
                    let get_i = |f: &str| v.get(f).and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                    let start_lv = get_i("start_lv");
                    Some(vmap!(
                        "skin_id" => sid, "lv" => get_i("lv"), "cur_exp" => get_i("cur_exp"),
                        "start_lv" => start_lv, "star_lv" => start_lv,
                        "num" => get_i("num"), "pos" => get_i("pos"),
                    ))
                })
                .collect();
            if list.is_empty() { Value::empty_array() } else { Value::dense_array(list) }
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
                        let mut entry = skins.get(&key).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        ensure_skin_entry_defaults(&mut entry, skin_id);
                        if mode == 1 {
                            entry.insert("pos".into(), PlayerJson::from(form_pos));
                        }
                        skins.insert(key, PlayerJson::Object(entry));
                        p.va_config.insert("hero_skins".into(), PlayerJson::Object(skins));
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
                    let hero = p.heroes.get_mut(&(hid as u64)).ok_or(PlayerError::HeroNotFound(hid as u64))?;
                    hero.dress_id = 0;
                    if let Some(pos) = p.formation.position.iter().find_map(|(&slot, &h)| (h == hid as u64).then_some(u64::from(slot))) {
                        let mut skins = load_json_map(p, "hero_skins");
                        if !skins.is_empty() {
                            clear_skin_pos_for_slot(&mut skins, pos);
                            p.va_config.insert("hero_skins".into(), PlayerJson::Object(skins));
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
                    let mut entry = skins.get(&key).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let cur_lv = entry.get("lv").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    let next_lv = cur_lv.saturating_add(total_cnt.max(1)).min(100);
                    ensure_skin_entry_defaults(&mut entry, skin_id);
                    entry.insert("lv".into(), PlayerJson::from(next_lv));
                    entry.insert("cur_exp".into(), PlayerJson::from(0u32));
                    skins.insert(key, PlayerJson::Object(entry));
                    p.va_config.insert("hero_skins".into(), PlayerJson::Object(skins));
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
                        Value::Int(1), Value::Int(0), Value::Int((lv * 10_000) as i32),
                    ])])
                }
            })
        }

        "heroSkin.reborn" => {
            let skin_id = arg_i64(req, 0).unwrap_or(0).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut skins = load_json_map(p, "hero_skins");
                    if let Some(PlayerJson::Object(ref mut entry)) = skins.get_mut(&skin_id.to_string()) {
                        let lv = entry.get("lv").and_then(PlayerJson::as_u64).unwrap_or(0);
                        for k in ["lv", "cur_exp", "start_lv", "star_lv"] {
                            entry.insert(k.into(), PlayerJson::from(0u32));
                        }
                        if lv > 0 {
                            p.grant_currency(CurrencyType::Copper, lv * 10_000, now_ts);
                        }
                    }
                    p.va_config.insert("hero_skins".into(), PlayerJson::Object(skins));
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
                            let lv = p.formation.formation_book.lv_info.entry(book_id).or_insert(0);
                            *lv = lv.saturating_add(count).min(100);
                        }
                        "formationBook.useFormationBook" => {
                            p.formation.formation_book.cur_use = book_id;
                            p.formation.formation_book.lv_info.entry(book_id).or_insert(1);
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
                let (max_slot, map) = if is_extra { (8u8, &p.formation.partner) } else { (6u8, &p.formation.position) };
                Value::dense_array(
                    (1..=max_slot)
                        .map(|slot| {
                            let hid = map.get(&slot).copied().unwrap_or(0);
                            u64_to_amf3(if hid > 0 && p.heroes.contains_key(&hid) { hid } else { 0 })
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
                    return rpc_ok(player_json_to_amf3(&synth_profile.to_vnsg2_other_position_info()));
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
            ctx.mutate_sync_user(|p| p.set_hero_to_position(slot, hid).map(|_| ()), |_, ()| Value::Bool(true))
        }

        "formation.unsetHeroFromPosition" => {
            let slot_i64 = arg_i64(req, 0).unwrap_or(0);
            if !(1..=6).contains(&slot_i64) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync(|p| Ok((p.unset_hero_from_position(slot_i64 as u8)?.1, ())), |_, ()| Value::Bool(true))
        }

        "formation.transHero" => {
            let (sa, sb) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0));
            if !(1..=6).contains(&sa) || !(1..=6).contains(&sb) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync_user(|p| p.trans_hero(sa as u8, sb as u8), |_, ()| Value::Bool(true))
        }

        "formation.set" => {
            let Some(first) = req.args.first() else { return rpc_err("missing_grid_formation") };
            let mut grid_map: BTreeMap<u8, u64> = BTreeMap::new();
            match first {
                Value::Array { dense, assoc } => {
                    for (idx, v) in dense.iter().enumerate() {
                        if let Some(hid) = val_as_i64_loose(v).filter(|&h| h > 0) {
                            let Ok(cell) = u8::try_from(idx + 1) else { return rpc_err("invalid_grid_formation") };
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
            ctx.mutate_quiet(|p| p.set_grid_formation(grid_map).map(|()| Value::String("ok".into())))
        }

        "formation.openPartner" | "formation.openBuddy" => {
            let is_partner = m == "formation.openPartner";
            let max_s = if is_partner { 12 } else { 8 };
            let slot = arg_i64(req, 0).unwrap_or(0);
            if !(1..=max_s).contains(&slot) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_quiet(|p| {
                if is_partner { p.open_partner(slot as u8, 0, now_ts)?; } else { p.open_buddy(slot as u8, 0, now_ts)?; }
                Ok(Value::String("ok".into()))
            })
        }

        "formation.setPartner" | "formation.setBuddy" => {
            let is_partner = m == "formation.setPartner";
            let (hid, slot) = match parse_hid_and_slot(&req.args, if is_partner { 12 } else { 8 }, true) {
                Ok(pair) => pair,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_quiet(|p| {
                if is_partner { p.set_partner(slot, hid)?; } else { p.set_buddy(slot, hid)?; }
                Ok(Value::Bool(true))
            })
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
            ctx.mutate_quiet(|p| {
                p.unset_multi_partner((!slots.is_empty()).then_some(slots.as_slice()))?;
                Ok(Value::Bool(true))
            })
        }

        "formation.buddyLvUp" => {
            let slot = arg_i64(req, 0).unwrap_or(1);
            if !(1..=8).contains(&slot) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync_user(|p| p.buddy_lv_up(slot as u8, 10_000, now_ts), |_, _lv| Value::String("ok".into()))
        }

        "formation.rebornBuddy" => {
            let slot = arg_i64(req, 0).unwrap_or(1);
            if !(1..=8).contains(&slot) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync_user(|p| Ok(p.reborn_buddy(slot as u8, 20, now_ts)?.1), |_, _refund| Value::String("ok".into()))
        }

        "formation.activateMorePower" | "formation.morePowerAutoLvUp" => ctx.mutate_sync_user(
            |p| {
                p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                p.formation.more_power_open_count = p.formation.more_power_open_count.saturating_add(1).min(12);
                p.recalculate_fight_force();
                Ok(p.formation.more_power_open_count)
            },
            |_, lv| vmap!("ret" => "ok", "morePowerOpenCount" => lv as i32, "partner" => Value::empty_array()),
        ),

        "formation.addArming" | "hero.addArming" => {
            let (sq, es_raw, id) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0), arg_i64(req, 2).unwrap_or(0));
            if !(1..=6).contains(&sq) || !(1..=9).contains(&es_raw) || id <= 0 {
                return rpc_err("invalid_equip_args");
            }
            let es = match EquipSlotType::from_u8(es_raw as u8) {
                Ok(e) => e,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            ctx.mutate_sync(|p| Ok((p.add_arming(sq as u8, es, id as u64)?.1, ())), |u, ()| vmap!("ret" => "ok", "fight_force" => u.fc))
        }

        "formation.addMultiArming" | "hero.addMultiArming" => {
            if let Some(first @ (Value::Array { .. } | Value::Object(_))) = arg_val(req, 0) {
                let mut triples = Vec::new();
                for entry in value_as_list(first) {
                    let parts = value_as_list(entry);
                    if parts.len() >= 3 {
                        let (pos, arm_type, item_id) = (
                            val_as_i64_loose(parts[0]).unwrap_or(0),
                            val_as_i64_loose(parts[1]).unwrap_or(0),
                            val_as_i64_loose(parts[2]).unwrap_or(0),
                        );
                        if !(1..=6).contains(&pos) || item_id <= 0 {
                            continue;
                        }
                        let Ok(slot_u8) = u8::try_from(arm_type) else { return rpc_err("invalid_equip_args") };
                        let es = match EquipSlotType::from_u8(slot_u8) {
                            Ok(e) => e,
                            Err(err) => return rpc_err(map_player_err(err)),
                        };
                        triples.push((pos as u8, es, item_id as u64));
                    }
                }
                if triples.is_empty() {
                    return rpc_err("empty_arming_list");
                }
                return ctx.mutate_sync_ok(|p| {
                    let mut delta = BagDelta::new();
                    for (pos, es, item_id) in triples {
                        delta.merge(p.add_arming(pos, es, item_id)?.1);
                    }
                    Ok(delta)
                });
            }
            let sq = arg_i64(req, 0).unwrap_or(0);
            if !(1..=6).contains(&sq) {
                return rpc_err("invalid_formation_slot");
            }
            let mut pairs = Vec::new();
            let mut parse_kv = |k: u8, v: &Value| -> Result<(), String> {
                let es = EquipSlotType::from_u8(k).map_err(map_player_err)?;
                if let Some(id) = val_as_i64_loose(v).filter(|&x| x > 0) {
                    pairs.push((es, id as u64));
                }
                Ok(())
            };
            if let Some(Value::Array { dense, assoc }) = req.args.get(1) {
                for (idx, v) in dense.iter().enumerate() {
                    if val_as_i64_loose(v).is_some_and(|x| x > 0) {
                        let Ok(s) = u8::try_from(idx + 1) else { return rpc_err("invalid_equip_args") };
                        if let Err(c) = parse_kv(s, v) { return rpc_err(c); }
                    }
                }
                for (k, v) in assoc {
                    if let Err(c) = parse_kv(k.parse().unwrap_or(0), v) { return rpc_err(c); }
                }
            } else if let Some(Value::Object(obj)) = req.args.get(1) {
                for (k, v) in obj.iter() {
                    if let Err(c) = parse_kv(k.parse().unwrap_or(0), v) { return rpc_err(c); }
                }
            }
            if pairs.is_empty() {
                return rpc_err("empty_arming_list");
            }
            ctx.mutate_sync_ok(|p| Ok(p.add_multi_arming(sq as u8, &pairs)?.1))
        }

        "formation.removeArming" | "hero.removeArming" => {
            let (sq, es_raw) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0));
            if !(1..=6).contains(&sq) || !(1..=9).contains(&es_raw) {
                return rpc_err("invalid_equip_args");
            }
            let es = match EquipSlotType::from_u8(es_raw as u8) {
                Ok(e) => e,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            ctx.mutate_sync(
                |p| {
                    let (it, d) = p.remove_arming(sq as u8, es)?;
                    Ok((d, it.gid))
                },
                |u, gid| vmap!("ret" => "ok", "gid" => gid as i32, "fight_force" => u.fc),
            )
        }

        "formation.transferArming" | "hero.transferArming" => {
            let (from_s, to_s, es_raw) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0), arg_i64(req, 2).unwrap_or(1));
            if !(1..=6).contains(&from_s) || !(1..=6).contains(&to_s) || !(1..=9).contains(&es_raw) {
                return rpc_err("invalid_equip_args");
            }
            let es = match EquipSlotType::from_u8(es_raw as u8) {
                Ok(e) => e,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            ctx.mutate_sync_user(|p| p.transfer_arming(from_s as u8, to_s as u8, es), |_, ()| Value::String("ok".into()))
        }

        "spirit.addSpirit" | "formation.addSpirit" => {
            let (sq, pos, id) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0), arg_i64(req, 2).unwrap_or(0));
            if !(1..=6).contains(&sq) || !(1..=8).contains(&pos) || id <= 0 {
                return rpc_err("invalid_spirit_args");
            }
            ctx.mutate_sync_ok(|p| Ok(p.add_spirit(sq as u8, pos as u8, id as u64)?.1))
        }

        "spirit.addMultiSpirit" | "formation.addMultiSpirit" => {
            if let Some(first @ (Value::Array { .. } | Value::Object(_))) = arg_val(req, 0) {
                let mut triples = Vec::new();
                for entry in value_as_list(first) {
                    let parts = value_as_list(entry);
                    if parts.len() >= 3 {
                        let (pos, sp_pos, id) = (
                            val_as_i64_loose(parts[0]).unwrap_or(0),
                            val_as_i64_loose(parts[1]).unwrap_or(0),
                            val_as_i64_loose(parts[2]).unwrap_or(0),
                        );
                        if (1..=6).contains(&pos) && (1..=8).contains(&sp_pos) && id > 0 {
                            triples.push((pos as u8, sp_pos as u8, id as u64));
                        }
                    }
                }
                if triples.is_empty() {
                    return rpc_err("empty_spirit_list");
                }
                return ctx.mutate_sync_ok(|p| {
                    let mut delta = BagDelta::new();
                    for (pos, sp_pos, id) in triples {
                        delta.merge(p.add_spirit(pos, sp_pos, id)?.1);
                    }
                    Ok(delta)
                });
            }
            let sq = arg_i64(req, 0).unwrap_or(0);
            if !(1..=6).contains(&sq) {
                return rpc_err("invalid_formation_slot");
            }
            let mut pairs = Vec::new();
            if let Some(Value::Array { dense, assoc }) = req.args.get(1) {
                for (idx, v) in dense.iter().enumerate() {
                    if let Some(id) = val_as_i64_loose(v).filter(|&x| x > 0) {
                        let Ok(pos) = u8::try_from(idx + 1) else { return rpc_err("invalid_spirit_args") };
                        pairs.push((pos, id as u64));
                    }
                }
                for (k, v) in assoc {
                    if let (Ok(pos), Some(id)) = (k.parse::<u8>(), val_as_i64_loose(v).filter(|&x| x > 0)) {
                        pairs.push((pos, id as u64));
                    }
                }
            } else if let Some(Value::Object(obj)) = req.args.get(1) {
                for (k, v) in obj.iter() {
                    if let (Ok(pos), Some(id)) = (k.parse::<u8>(), val_as_i64_loose(v).filter(|&x| x > 0)) {
                        pairs.push((pos, id as u64));
                    }
                }
            }
            if pairs.is_empty() {
                return rpc_err("empty_spirit_list");
            }
            ctx.mutate_sync_ok(|p| Ok(p.add_multi_spirit(sq as u8, &pairs)?.1))
        }

        "spirit.removeSpirit" | "formation.removeSpirit" => {
            let (sq, pos) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0));
            if !(1..=6).contains(&sq) || !(1..=8).contains(&pos) {
                return rpc_err("invalid_spirit_args");
            }
            ctx.mutate_sync_ok(|p| Ok(p.remove_spirit(sq as u8, pos as u8)?.1))
        }

        "spirit.transferSpirit" | "formation.transferSpirit" => {
            let (from_sq, to_sq) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0));
            let from_pos = arg_i64(req, 2).unwrap_or(1);
            let to_pos = arg_i64(req, 3).unwrap_or(from_pos);
            if !(1..=6).contains(&from_sq)
                || !(1..=6).contains(&to_sq)
                || !(1..=8).contains(&from_pos)
                || !(1..=8).contains(&to_pos)
            {
                return rpc_err("invalid_spirit_args");
            }
            ctx.mutate_sync_user(
                |p| p.transfer_spirit(from_sq as u8, to_sq as u8, from_pos as u8, to_pos as u8),
                |_, ()| Value::String("ok".into()),
            )
        }

        "formation.addGodAnimal"
        | "godanimal.addGodAnimal"
        | "formation.addTopAnimal"
        | "topanimal.addTopAnimal" => {
            let is_top = m.ends_with("TopAnimal");
            let err_code = if is_top { "invalid_top_animal_args" } else { "invalid_god_animal_args" };
            let (a0, a1) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0));
            let (slot, id) = if (1..=6).contains(&a0) && a1 > 6 {
                (a0, a1)
            } else if (1..=6).contains(&a1) && a0 > 0 {
                (a1, a0)
            } else {
                (a0, a1)
            };
            if !(1..=6).contains(&slot) || id <= 0 {
                return rpc_err(err_code);
            }
            ctx.mutate_sync_ok(|p| {
                Ok(if is_top { p.add_top_animal(slot as u8, id as u64)?.1 } else { p.add_god_animal(slot as u8, id as u64)?.1 })
            })
        }

        "formation.removeGodAnimal"
        | "godanimal.removeGodAnimal"
        | "formation.removeTopAnimal"
        | "topanimal.removeTopAnimal" => {
            let is_top = m.ends_with("TopAnimal");
            let err_code = if is_top { "invalid_top_animal_args" } else { "invalid_god_animal_args" };
            let slot = arg_i64(req, 0).unwrap_or(0);
            if !(1..=6).contains(&slot) {
                return rpc_err(err_code);
            }
            ctx.mutate_sync_ok(|p| {
                Ok(if is_top { p.remove_top_animal(slot as u8)?.1 } else { p.remove_god_animal(slot as u8)?.1 })
            })
        }

        _ => None,
    }
}
