use super::ctx::*;
use super::quality_tier::{decompose_kind_for_method, reborn_kind_for_method};
use crate::bridge::{player_json_to_amf3, u64_to_amf3};
use gserver_player::{
    BagDelta, BagItem, BagType, CurrencyType, JsonValue as PlayerJson, PlayerError, PlayerProfile,
    RefineryOutcome, RefinerySellKind,
};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};
use std::collections::BTreeMap;

fn has_composable_treasure_candidate(p: &PlayerProfile, cands: &[u32]) -> bool {
    let used = p
        .inventory
        .bags
        .get(&BagType::Treasure)
        .map_or(0, BTreeMap::len) as u32;
    let max_grids = p
        .inventory
        .grid_max_num
        .get(&BagType::Treasure)
        .copied()
        .unwrap_or_else(|| BagType::Treasure.default_max_grids());
    if used >= max_grids {
        return false;
    }
    cands.iter().any(|&treasure_tid| {
        let offset = treasure_tid.saturating_sub(180_000);
        if p.inventory.count_by_template(3_200_000 + offset) >= 20 {
            return true;
        }
        [
            400_000_000u32.saturating_add(offset.saturating_mul(10)),
            3_200_000u32.saturating_add(offset.saturating_mul(10)),
        ]
        .into_iter()
        .any(|base| {
            (1..=6u32)
                .filter(|&part| p.inventory.count_by_template(base.saturating_add(part)) > 0)
                .count()
                >= 3
        })
    })
}

fn build_costume_unlock_pushes(
    profile: &PlayerProfile,
    drop: &PlayerJson,
    is_tm: bool,
    now_i64: i64,
) -> Vec<S2cEnvelope> {
    let mut pushes = Vec::new();
    if let Some(dress_obj) = drop.get("dress").and_then(PlayerJson::as_object) {
        let cb = if is_tm {
            "re.tmDress.addDress"
        } else {
            "re.dress.addDress"
        };
        for k in dress_obj.keys() {
            if let Ok(fid) = k.parse::<i32>() {
                pushes.push(
                    S2cEnvelope::push(cb, Value::dense_array(vec![Value::Int(fid)]))
                        .with_time(now_i64),
                );
            }
        }
    }
    if let Some(dh_obj) = drop.get("dress_hero").and_then(PlayerJson::as_object) {
        let ids: Vec<Value> = dh_obj
            .keys()
            .filter_map(|k| k.parse::<i32>().ok().map(Value::Int))
            .collect();
        if !ids.is_empty() {
            let cb = if is_tm {
                "re.tmDresshero.addDress"
            } else {
                "re.dresshero.addDress"
            };
            pushes.push(S2cEnvelope::push(cb, Value::dense_array(ids)).with_time(now_i64));
        }
    }
    if let Some(sk_obj) = drop.get("hero_skin").and_then(PlayerJson::as_object) {
        let skins_cfg = profile
            .va_config
            .get("hero_skins")
            .and_then(PlayerJson::as_object);
        let mut entries = Vec::new();
        for k in sk_obj.keys() {
            if let Ok(sid) = k.parse::<i32>() {
                let num = skins_cfg
                    .and_then(|m| m.get(k))
                    .and_then(|o| o.get("num"))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0) as i32;
                entries.push((k.clone(), vmap!("skin_id" => sid, "num" => num)));
            }
        }
        if !entries.is_empty() {
            let cb = if is_tm {
                "re.tmHeroSkin.addSkin"
            } else {
                "re.heroSkin.addSkin"
            };
            pushes.push(S2cEnvelope::push(cb, Value::map(entries)).with_time(now_i64));
        }
    }
    if let Some(ht_obj) = drop.get("hero_title").and_then(PlayerJson::as_object) {
        let titles_cfg = profile
            .va_config
            .get("hero_titles")
            .and_then(PlayerJson::as_object);
        let mut entries = Vec::new();
        for k in ht_obj.keys() {
            let dup_num = titles_cfg
                .and_then(|m| m.get(k))
                .and_then(|o| o.get("last_dup"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(0) as i32;
            entries.push((k.clone(), vmap!("data" => 1, "num" => dup_num)));
        }
        if !entries.is_empty() {
            let cb = if is_tm {
                "re.tmHeroTitle.getNewHeroTitle"
            } else {
                "re.heroTitle.getNewHeroTitle"
            };
            pushes.push(S2cEnvelope::push(cb, Value::map(entries)).with_time(now_i64));
        }
    }
    pushes
}

pub(super) fn handle_refinery_decompose_or_reborn(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    let uid = ctx.uid;
    let now_ts = ctx.now_ts;
    if let Some((decomp_kind, preview_only, ret_triplets)) = decompose_kind_for_method(m) {
        let is_soul_skill = matches!(m, "soulSkill.refinery" | "refinery.refinerySoulSkill");
        let soul_skill_preview =
            is_soul_skill && arg_val(req, 1).and_then(Value::as_i64) == Some(0);
        let effective_preview = preview_only || soul_skill_preview;
        let target_ids = if matches!(m, "refinery.resolveSpirit" | "refinery.refineryGodArm") {
            let mut ids = Vec::new();
            if let Some(Value::Object(map)) = arg_val(req, 0) {
                for (k, _) in map.iter() {
                    if let Ok(id) = k.parse::<u64>() {
                        if id > 0 {
                            ids.push(id);
                        }
                    }
                }
            }
            if ids.is_empty() {
                parse_target_id_list(req)
            } else {
                ids
            }
        } else if is_soul_skill {
            let mut ids = Vec::new();
            if let Some(first) = arg_val(req, 0) {
                collect_u64_ids_from_value(first, &mut ids);
            }
            ids
        } else {
            parse_target_id_list(req)
        };
        if target_ids.is_empty() {
            return rpc_err("empty_refinery_targets");
        }
        let make_ret = |o: &RefineryOutcome| {
            if !effective_preview && !ret_triplets && m != "refinery.refineryYanWu" {
                Value::String("ok".into())
            } else {
                player_json_to_amf3(if ret_triplets {
                    &o.reward_triplets
                } else {
                    &o.reward_dict
                })
            }
        };
        if effective_preview {
            let Some(mut cloned) = ctx.store.get_player(uid).cloned() else {
                return rpc_err("player_missing");
            };
            return match cloned.refinery_decompose(decomp_kind, &target_ids, true, now_ts) {
                Ok(out) => rpc_ok(make_ret(&out)),
                Err(e) => rpc_err(map_player_err(e)),
            };
        }
        return ctx.mutate_sync(
            |p| {
                let out = p.refinery_decompose(decomp_kind, &target_ids, false, now_ts)?;
                let ret = make_ret(&out);
                Ok((out.bag_deltas, ret))
            },
            |_, ret| ret,
        );
    }

    if let Some((reborn_kind, preview_only, ret_triplets)) = reborn_kind_for_method(m) {
        let is_soul_skill = matches!(m, "soulSkill.reborn" | "refinery.rebornSoulSkill");
        let soul_skill_preview =
            is_soul_skill && arg_val(req, 1).and_then(Value::as_i64) == Some(0);
        let effective_preview = preview_only || soul_skill_preview;
        let target_ids = if is_soul_skill {
            let mut ids = Vec::new();
            if let Some(first) = arg_val(req, 0) {
                collect_u64_ids_from_value(first, &mut ids);
            }
            ids
        } else {
            parse_target_id_list(req)
        };
        let Some(&target_id) = target_ids.first() else {
            return rpc_err("invalid_reborn_target");
        };
        let keep_destiny = if is_soul_skill {
            None
        } else {
            req.args.get(1).and_then(|v| match v {
                Value::Bool(b) => Some(*b),
                _ => v.as_i64().map(|n| n != 0),
            })
        };
        let returns_dict_on_exec = matches!(m, "dress.rebornDress" | "refinery.rebornDress");
        let make_ret = |o: &RefineryOutcome| {
            if !effective_preview && !ret_triplets && !returns_dict_on_exec {
                Value::String("ok".into())
            } else {
                player_json_to_amf3(if ret_triplets {
                    &o.reward_triplets
                } else {
                    &o.reward_dict
                })
            }
        };
        if effective_preview {
            let Some(mut cloned) = ctx.store.get_player(uid).cloned() else {
                return rpc_err("player_missing");
            };
            return match cloned.refinery_reborn(reborn_kind, target_id, keep_destiny, true, now_ts)
            {
                Ok(out) => rpc_ok(make_ret(&out)),
                Err(e) => rpc_err(map_player_err(e)),
            };
        }
        return ctx.mutate_sync(
            |p| {
                let mut first_out =
                    p.refinery_reborn(reborn_kind, target_id, keep_destiny, false, now_ts)?;
                for &extra_id in target_ids.iter().skip(1) {
                    let next =
                        p.refinery_reborn(reborn_kind, extra_id, keep_destiny, false, now_ts)?;
                    first_out.bag_deltas.merge(next.bag_deltas);
                }
                let ret = make_ret(&first_out);
                Ok((first_out.bag_deltas, ret))
            },
            |_, ret| ret,
        );
    }

    None
}

#[allow(clippy::too_many_lines, clippy::cognitive_complexity)]
pub(super) fn try_handle_economy_bag_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    if let Some(res) = handle_refinery_decompose_or_reborn(ctx, req, m) {
        return Some(res);
    }

    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    match m {
        "bag.takeTmpBag" | "mine.leaveMine" | "worldMine.leaveMine" => rpc_ok_str(),
        "mine.sendResult" | "worldMine.sendResult" => rpc_ok_ret("ok"),
        "arena.getTopReports" => rpc_ok(Value::empty_array()),

        "user.changeUname" => {
            let raw_name = req.args.first().and_then(Value::as_str).unwrap_or("").trim().to_string();
            if raw_name.is_empty() || raw_name.chars().count() > 15 {
                return rpc_err("invalid_uname");
            }
            let Some(cur_profile) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            if cur_profile.uname == raw_name {
                return rpc_err("uname_unchanged");
            }
            if ctx.gameplay.players.values().any(|p| p.uid != uid && p.uname == raw_name) {
                return rpc_err("uname_used");
            }
            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                if p.uname_change_num > 0 {
                    p.consume_currency(CurrencyType::Gold, 100, now_ts)?;
                }
                p.uname = raw_name;
                p.uname_change_num = p.uname_change_num.saturating_add(1);
                Ok(())
            }) {
                return rpc_err(map_player_err(e));
            }
            ctx.finish_sync_appearance(|_| Value::String("ok".into()))
        }

        "transferSex.getInfo" => ctx.read_profile(|p| {
            vmap!("count" => p.transfer_sex_count as i32, "buy_time" => p.transfer_sex_buy_time)
        }),

        "transferSex.transSex" => {
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            if cur.transfer_sex_count >= 2 {
                return rpc_err("transfer_sex_limit_reached");
            }
            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                if p.transfer_sex_count >= 2 {
                    return Err(PlayerError::InvalidParameter("transfer_sex_limit_reached".into()));
                }
                if !is_tm {
                    p.consume_currency(CurrencyType::Gold, 500, now_ts)?;
                }
                p.utid = if p.utid % 2 == 1 { p.utid + 1 } else { p.utid.saturating_sub(1).max(1) };
                if let Some(hero) = p.heroes.get_mut(&p.protagonist_hid) {
                    hero.htid = if (1..=36).contains(&hero.htid) {
                        if hero.htid % 2 == 1 { hero.htid + 1 } else { hero.htid - 1 }
                    } else {
                        p.utid
                    };
                }
                p.transfer_sex_count = p.transfer_sex_count.saturating_add(1);
                p.transfer_sex_buy_time = now_ts;
                Ok(())
            }) {
                let code = map_player_err(e);
                return rpc_err(if code.contains("transfer_sex_limit_reached") {
                    "transfer_sex_limit_reached".into()
                } else {
                    code
                });
            }
            ctx.finish_sync_appearance(|_| Value::Bool(true))
        }

        "user.buyCopper" => {
            let count = match parse_optional_positive_u32(arg_val(req, 0), "invalid_buy_count") {
                Ok(Some(n)) => u64::from(n.min(50)),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            let unit_copper = 100_000u64;
            let cur_day = gserver_gameplay::battle_copy::utc7_day_index(now_ts);
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, 20 * count, now_ts)?;
                    p.grant_currency(CurrencyType::Copper, unit_copper * count, now_ts);
                    if p.buy_copper_time == 0
                        || gserver_gameplay::battle_copy::utc7_day_index(p.buy_copper_time)
                            != cur_day
                    {
                        p.buy_copper_accum = 0;
                    }
                    p.buy_copper_accum = p.buy_copper_accum.saturating_add(count as u32);
                    p.buy_copper_time = now_ts;
                    Ok(())
                },
                |_, ()| {
                    Value::dense_array(
                        (0..count)
                            .map(|_| Value::dense_array(vec![Value::Int(1), u64_to_amf3(unit_copper)]))
                            .collect(),
                    )
                },
            )
        }

        "user.buyExecution" | "user.addEnergy" | "user.buyStamina" => {
            let is_exec = m == "user.buyExecution";
            let count = match parse_optional_positive_u32(arg_val(req, 0), "invalid_buy_count") {
                Ok(Some(n)) => u64::from(n.min(20)),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            let cur_day = gserver_gameplay::battle_copy::utc7_day_index(now_ts);
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, 20 * count, now_ts)?;
                    if is_exec {
                        p.grant_currency(CurrencyType::Execution, 25 * count, now_ts);
                        if p.buy_execution_time == 0
                            || gserver_gameplay::battle_copy::utc7_day_index(p.buy_execution_time)
                                != cur_day
                        {
                            p.buy_execution_accum = 0;
                        }
                        p.buy_execution_accum = p.buy_execution_accum.saturating_add(count as u32);
                        p.buy_execution_time = now_ts;
                    } else {
                        p.grant_currency(CurrencyType::Energy, 10 * count, now_ts);
                    }
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "user.openHeroBag" | "user.openHeroGrid" => {
            let times = match parse_optional_positive_u32(arg_val(req, 0), "invalid_expand_count") {
                Ok(Some(n)) => n.min(10),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| p.open_hero_bag_by_gold(times, now_ts).map(|_| ()),
                |_, ()| Value::Bool(true),
            )
        }

        "user.getVipGiftInfo" => ctx.read_profile(|p| {
            let mut bought = read_u32_set_from_va(p, "vip_gift_bought");
            bought.sort_unstable();
            bought.dedup();
            Value::dense_array(bought.into_iter().map(|v| Value::Int(v as i32)).collect())
        }),

        "user.buyVipGift" => {
            let vip_lv = arg_i64(req, 0).unwrap_or(-1);
            if !(0..=16).contains(&vip_lv) {
                return rpc_err("invalid_vip_level");
            }
            let vip_u32 = vip_lv as u32;
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            if cur.vip < vip_u32 {
                return rpc_err("vip_too_low");
            }
            let mut bought = read_u32_set_from_va(cur, "vip_gift_bought");
            if bought.contains(&vip_u32) {
                return rpc_err("vip_gift_already_bought");
            }
            let cost_gold = vip_gift_gold_cost(vip_u32);
            let gift_triplets = vip_gift_reward_triplets(vip_u32);
            ctx.mutate_sync_ok(|p| {
                p.consume_currency(CurrencyType::Gold, cost_gold, now_ts)?;
                let (delta, _) = crate::event_pay_rpcs::grant_triplets(p, gift_triplets, now_ts)?;
                bought.push(vip_u32);
                bought.sort_unstable();
                bought.dedup();
                write_u32_set_to_va(p, "vip_gift_bought", &bought);
                Ok(delta)
            })
        }

        "avatar.setAvatar" | "user.headFrameChange" => {
            let frame_id = match parse_optional_nonneg_u32(arg_val(req, 0), "invalid_avatar_id") {
                Ok(opt) => opt.unwrap_or(0),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| {
                    p.avatar_id = frame_id;
                    if frame_id > 0 && !p.va_avatar.contains(&frame_id) {
                        p.va_avatar.push(frame_id);
                    }
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "bag.openGridByGold" => {
            let (bag_type, steps, _) = match parse_bag_expand_args(req, false) {
                Ok(parsed) => parsed,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| p.open_bag_grid_by_gold(bag_type, steps, now_ts).map(|_| ()),
                |_, ()| Value::String("ok".into()),
            )
        }

        "bag.openGridByItem" => {
            let (bag_type, steps, item_tid) = match parse_bag_expand_args(req, true) {
                Ok(parsed) => parsed,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| Ok(p.open_bag_grid_by_item(bag_type, item_tid, steps, now_ts)?.bag_deltas))
        }

        "bag.sellItems" | "bag.sellItem" => {
            let entries = match parse_sell_bag_entries(req) {
                Ok(list) => list,
                Err(code) => return rpc_err(code),
            };
            let ds = ctx.data_store;
            ctx.mutate_sync_ok(|p| Ok(p.sell_bag_items(&entries, Some(ds), now_ts)?.bag_deltas))
        }

        "refinery.refineryFragment" | "refinery.refinerySoul" | "refinery.refineryHeroLegend" => {
            let sell_kind = match m {
                "refinery.refinerySoul" => RefinerySellKind::Soul,
                "refinery.refineryHeroLegend" => RefinerySellKind::HeroLegend,
                _ => RefinerySellKind::Fragment,
            };
            let ids = parse_target_id_list(req);
            if ids.is_empty() {
                return rpc_err("empty_sell_list");
            }
            let ds = ctx.data_store;
            ctx.mutate_sync_ok(|p| {
                Ok(p.refinery_sell_fragments_or_props(sell_kind, &ids, Some(ds), now_ts)?.bag_deltas)
            })
        }

        "bag.useItem" | "exchange.useItemInBag" | "shop.use" => {
            let target_raw = arg_i64(req, 0).unwrap_or(0);
            if target_raw <= 0 {
                return rpc_err("invalid_gid");
            }
            let target_id = target_raw as u64;
            let Some(cur_prof) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            let Some(existing) = u32::try_from(target_id)
                .ok()
                .and_then(|g| cur_prof.inventory.get_by_gid(g))
                .or_else(|| cur_prof.inventory.get_by_item_id(target_id).map(|(_, it)| it))
                .cloned()
            else {
                return rpc_err("item_not_found");
            };
            let (a1_val, a2_val, a3_val) = (arg_val(req, 1), arg_val(req, 2), arg_val(req, 3));
            let (count, option_idx) = if let Some(a1_num) = a1_val.and_then(val_as_i64_loose) {
                if (a1_num >= 0 && a1_num as u64 == existing.item_id)
                    || (a1_num >= 1_000_000 && a2_val.is_some())
                {
                    if a1_num < 0 || a1_num as u64 != existing.item_id {
                        return rpc_err("item_id_mismatch");
                    }
                    let c = match parse_optional_positive_u32(a2_val, "invalid_item_count") {
                        Ok(Some(n)) => n,
                        Ok(None) => 1,
                        Err(code) => return rpc_err(code),
                    };
                    (c, extract_option_idx(a3_val))
                } else {
                    let c = match parse_optional_positive_u32(a1_val, "invalid_item_count") {
                        Ok(Some(n)) => n,
                        Ok(None) => 1,
                        Err(code) => return rpc_err(code),
                    };
                    (c, extract_option_idx(a2_val))
                }
            } else {
                let c = match parse_optional_positive_u32(a1_val, "invalid_item_count") {
                    Ok(Some(n)) => n,
                    Ok(None) => 1,
                    Err(code) => return rpc_err(code),
                };
                (c, extract_option_idx(a2_val))
            };
            let ds = ctx.data_store;
            let out = match ctx.store.mutate_player(uid, now_ts, |p| {
                p.use_item_in_bag(u64::from(existing.gid), count, option_idx, Some(ds), now_ts)
            }) {
                Ok(o) => o,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            let extra_pushes = ctx
                .store
                .get_player(uid)
                .map_or_else(Vec::new, |p| build_costume_unlock_pushes(p, &out.drop, is_tm, now_i64));
            ctx.finish_sync(
                Some(&out.bag_deltas),
                &out.summoned_hids,
                true,
                extra_pushes,
                Vec::new(),
                true,
                |_| player_json_to_amf3(&out.drop),
            )
        }

        "exchange.useItemInBagByTpl" => {
            let Ok(Some(tid)) = parse_optional_positive_u32(arg_val(req, 0), "invalid_item_args") else {
                return rpc_err("invalid_item_args");
            };
            let count = match parse_optional_positive_u32(arg_val(req, 1), "invalid_item_count") {
                Ok(Some(n)) => n,
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            let option_idx = extract_option_idx(arg_val(req, 2));
            let ds = ctx.data_store;
            let out = match ctx.store.mutate_player(uid, now_ts, |p| {
                p.use_item_by_tpl(tid, count, option_idx, Some(ds), now_ts)
            }) {
                Ok(o) => o,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            let extra_pushes = ctx
                .store
                .get_player(uid)
                .map_or_else(Vec::new, |p| build_costume_unlock_pushes(p, &out.drop, is_tm, now_i64));
            ctx.finish_sync(
                Some(&out.bag_deltas),
                &out.summoned_hids,
                true,
                extra_pushes,
                Vec::new(),
                false,
                |_| player_json_to_amf3(&out.drop),
            )
        }

        "exchange.getOpenBoxInfo" => ctx.read_profile(|p| player_json_to_amf3(&p.get_open_box_info())),

        "timeMachineTreasureBox.getInfo" | "treasureBox.getInfo" => {
            ctx.read_profile(|p| player_json_to_amf3(&p.get_tm_treasure_box_info()))
        }

        "timeMachineTreasureBox.openBox" | "treasureBox.openBox" => {
            let box_index = match parse_optional_positive_u32(arg_val(req, 0), "invalid_box_index")
            {
                Ok(Some(idx)) if (1..=4).contains(&idx) => idx,
                _ => return rpc_err("invalid_box_index"),
            };
            let req_count = match parse_optional_positive_u32(arg_val(req, 1), "invalid_box_count")
            {
                Ok(opt) => opt,
                Err(code) => return rpc_err(code),
            };
            let out = match ctx.store.mutate_player(uid, now_ts, |p| {
                p.open_tm_treasure_box(box_index, req_count, now_ts)
            }) {
                Ok(o) => o,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            ctx.finish_sync(
                Some(&out.bag_deltas),
                &out.summoned_hids,
                true,
                Vec::new(),
                Vec::new(),
                false,
                |_| player_json_to_amf3(&out.drop),
            )
        }

        "timeMachineTreasureBox.boxLevelUp" | "treasureBox.boxLevelUp" => {
            let box_index = match parse_optional_positive_u32(arg_val(req, 0), "invalid_box_index")
            {
                Ok(Some(idx)) if (1..=4).contains(&idx) => idx,
                _ => return rpc_err("invalid_box_index"),
            };
            match ctx
                .store
                .mutate_player(uid, now_ts, |p| p.level_up_tm_treasure_box(box_index))
            {
                Ok(_) => rpc_ok_str(),
                Err(e) => rpc_err(map_player_err(e)),
            }
        }

        "exchange.openRandgiftBoxByKey" | "exchange.openRandgiftBoxByGold" => {
            let chest_tid = match parse_optional_positive_u32(arg_val(req, 0), "invalid_box_id") {
                Ok(Some(t)) => t,
                Ok(None) => 33_001,
                Err(code) => return rpc_err(code),
            };
            let num = match parse_optional_positive_u32(arg_val(req, 1), "invalid_open_count") {
                Ok(Some(n)) => n.min(50),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            let by_gold = m == "exchange.openRandgiftBoxByGold";
            ctx.mutate_sync(
                |p| {
                    let out = if by_gold {
                        p.open_randgift_box_by_gold(chest_tid, num, now_ts)?
                    } else {
                        p.open_randgift_box_by_key(chest_tid, num, now_ts)?
                    };
                    let drops: Vec<Value> = out.drops.iter().map(player_json_to_amf3).collect();
                    Ok((out.bag_deltas, drops))
                },
                |_, drops| Value::dense_array(drops),
            )
        }

        "exchange.composeHero" => {
            let raw_id = arg_i64(req, 0).unwrap_or(0);
            if raw_id <= 0 {
                return rpc_err("invalid_fragment_id");
            }
            let count = match parse_optional_positive_u32(arg_val(req, 1), "invalid_compose_count") {
                Ok(Some(n)) => n.min(20),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            let Some(frag_tid) = u32::try_from(raw_id)
                .ok()
                .filter(|&tid| (50_001..=60_000).contains(&tid) && cur.inventory.count_by_template(tid) > 0)
                .or_else(|| {
                    u32::try_from(raw_id)
                        .ok()
                        .and_then(|g| cur.inventory.get_by_gid(g).map(|it| it.item_template_id).filter(|&tid| (50_001..=60_000).contains(&tid)))
                        .or_else(|| cur.inventory.get_by_item_id(raw_id as u64).map(|(_, it)| it.item_template_id))
                        .or_else(|| u32::try_from(raw_id).ok())
                })
            else {
                return rpc_err("invalid_fragment_id");
            };
            if !(50_001..=60_000).contains(&frag_tid) {
                return rpc_err("not_hero_fragment");
            }
            let ds = ctx.data_store;
            let out = match ctx.store.mutate_player(uid, now_ts, |p| {
                p.compose_hero_from_frag(frag_tid, count, Some(ds), now_ts)
            }) {
                Ok(o) => o,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            let first_hid = out.summoned_hids.first().copied().unwrap_or(0);
            let first_htid = out.heroes.first().map_or(0, |h| h.htid);
            let heroes_map: Vec<(String, Value)> = out
                .heroes
                .iter()
                .map(|h| (h.hid.to_string(), player_json_to_amf3(&h.to_vnsg2_hero_info())))
                .collect();
            let hids_arr: Vec<Value> = out.summoned_hids.iter().copied().map(u64_to_amf3).collect();
            ctx.finish_sync(
                Some(&out.bag_deltas),
                &out.summoned_hids,
                false,
                Vec::new(),
                Vec::new(),
                false,
                |_| {
                    vmap!(
                        "ret" => "ok",
                        "hid" => first_hid,
                        "htid" => first_htid as i32,
                        "hids" => Value::dense_array(hids_arr),
                        "heroes" => Value::map(heroes_map),
                    )
                },
            )
        }

        "exchange.composeArm"
        | "exchange.composeTreasureByFragment"
        | "exchange.composeAwake"
        | "exchange.composeGodArm"
        | "exchange.composePet"
        | "exchange.composeNormal"
        | "exchange.composeGem"
        | "exchange.composeGodAnimal"
        | "exchange.composeTopAnimal"
        | "exchange.composeBrochure"
        | "exchange.composeYanWu"
        | "exchange.composeCounsellor"
        | "exchange.composeCounsellorEquip"
        | "exchange.composeSoulStone"
        | "exchange.composeSoulJade"
        | "exchange.composeHeroLegend" => {
            let raw_id = arg_i64(req, 0).unwrap_or(0);
            if raw_id <= 0 {
                return rpc_err("invalid_fragment_id");
            }
            let count = match arg_val(req, 1) {
                Some(Value::Array { .. } | Value::Object(_)) => 1,
                other => match parse_optional_positive_u32(other, "invalid_compose_count") {
                    Ok(Some(n)) => n.min(50),
                    Ok(None) => 1,
                    Err(code) => return rpc_err(code),
                },
            };
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            let ds = ctx.data_store;
            let Some(frag_tid) = u32::try_from(raw_id)
                .ok()
                .filter(|&tid| PlayerProfile::resolve_item_frag_recipe(tid, Some(ds)).is_ok() && cur.inventory.count_by_template(tid) > 0)
                .or_else(|| {
                    u32::try_from(raw_id)
                        .ok()
                        .and_then(|g| cur.inventory.get_by_gid(g).map(|it| it.item_template_id).filter(|&tid| PlayerProfile::resolve_item_frag_recipe(tid, Some(ds)).is_ok()))
                        .or_else(|| cur.inventory.get_by_item_id(raw_id as u64).map(|(_, it)| it.item_template_id))
                        .or_else(|| u32::try_from(raw_id).ok())
                })
            else {
                return rpc_err("invalid_fragment_id");
            };
            ctx.mutate_sync_bag_only(
                |p| Ok((p.compose_item_from_frag(frag_tid, count, Some(ds), now_ts)?.bag_deltas, ())),
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.composeSoulSkill" => {
            let raw_id = arg_i64(req, 0).unwrap_or(0);
            if raw_id <= 0 {
                return rpc_err("invalid_fragment_id");
            }
            let Some(cur) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            let ds = ctx.data_store;
            let Some(target_tid) = u32::try_from(raw_id)
                .ok()
                .or_else(|| {
                    cur.inventory
                        .get_by_item_id(raw_id as u64)
                        .map(|(_, it)| it.item_template_id)
                })
            else {
                return rpc_err("invalid_fragment_id");
            };
            let mat_ids = resolve_req_mat_ids(ctx.store, uid, req);
            if PlayerProfile::resolve_item_frag_recipe(target_tid, Some(ds)).is_ok() {
                return ctx.mutate_sync_bag_only(
                    |p| Ok((p.compose_item_from_frag(target_tid, 1, Some(ds), now_ts)?.bag_deltas, ())),
                    |_, ()| Value::String("ok".into()),
                );
            }
            ctx.mutate_sync_bag_only(
                |p| {
                    let mut delta = BagDelta::new();
                    for &mid in &mat_ids {
                        if let Some(gid) = resolve_bag_gid(p, mid) {
                            delta.merge(p.remove_item_by_gid_with_delta(gid, 1)?.1);
                        }
                    }
                    let (_, add_d) = p.add_item_with_delta(target_tid, 1, now_ts)?;
                    delta.merge(add_d);
                    Ok((delta, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "exchange.composeTreasure" => {
            if let Some(v @ (Value::Array { .. } | Value::Object(_))) = arg_val(req, 0) {
                let mut ids = Vec::new();
                collect_u64_ids_from_value(v, &mut ids);
                if ids.len() == 5 {
                    return ctx.mutate_sync_bag_only(
                        |p| {
                            let out = p.merge_five_treasures(&ids, now_ts)?;
                            let ftid = out
                                .created_items
                                .first()
                                .map_or(0, |i| i.item_template_id);
                            Ok((out.bag_deltas, ftid))
                        },
                        |_, ftid| Value::Int(ftid as i32),
                    );
                }
            }
            let tid = match arg_val(req, 0) {
                Some(v @ (Value::Array { .. } | Value::Object(_))) => {
                    let mut ids = Vec::new();
                    collect_u64_ids_from_value(v, &mut ids);
                    if let Some(first_u32) = ids.into_iter().find_map(|id| u32::try_from(id).ok()) {
                        first_u32
                    } else if !value_as_list(v).is_empty() {
                        1
                    } else {
                        return rpc_err("invalid_treasure_id");
                    }
                }
                other => match parse_optional_positive_u32(other, "invalid_treasure_id") {
                    Ok(Some(t)) => t,
                    _ => return rpc_err("invalid_treasure_id"),
                },
            };
            let count = match arg_val(req, 1) {
                Some(Value::Array { .. } | Value::Object(_)) => 1,
                other => match parse_optional_positive_u32(other, "invalid_compose_count") {
                    Ok(Some(n)) => n.min(50),
                    Ok(None) => 1,
                    Err(code) => return rpc_err(code),
                },
            };
            let ds = ctx.data_store;
            ctx.mutate_sync_bag_only(
                |p| {
                    let out = if (400_000_001..=500_000_000).contains(&tid) {
                        p.compose_item_from_frag(tid, count, Some(ds), now_ts)?
                    } else {
                        p.compose_treasure(tid, count, Some(ds), now_ts)?
                    };
                    let ftid = out
                        .created_items
                        .first()
                        .map_or(0, |i| i.item_template_id);
                    Ok((out.bag_deltas, ftid))
                },
                |_, ftid| Value::Int(ftid as i32),
            )
        }

        "exchange.oneKeycomposeTreasure" | "exchange.oneKeyComposeTreasure" => {
            let ds = ctx.data_store;
            if arg_val(req, 0).is_none() {
                const CANDS: [u32; 6] = [182_001, 182_002, 182_003, 181_001, 181_002, 181_003];
                let Some(cur) = ctx.store.get_player(uid) else {
                    return rpc_err("player_missing");
                };
                if cur.has_quick_mergeable_treasures() {
                    return ctx.mutate_sync_bag_only(
                        |p| {
                            let out = p.quick_merge_five_treasures(now_ts)?;
                            let tids: Vec<Value> = out
                                .created_items
                                .iter()
                                .map(|i| Value::Int(i.item_template_id as i32))
                                .collect();
                            Ok((out.bag_deltas, tids))
                        },
                        |_, tids| Value::dense_array(tids),
                    );
                }
                if !has_composable_treasure_candidate(cur, &CANDS) {
                    return rpc_ok(Value::empty_array());
                }
                return match ctx.store.mutate_player(uid, now_ts, |p| {
                    for cand in CANDS {
                        if let Ok(out) = p.one_key_compose_treasure(cand, Some(ds), now_ts) {
                            return Ok(out);
                        }
                    }
                    Err(PlayerError::InvalidParameter("no_composable_treasure".into()))
                }) {
                    Ok(out) => {
                        let tids: Vec<Value> = out
                            .created_items
                            .iter()
                            .map(|i| Value::Int(i.item_template_id as i32))
                            .collect();
                        ctx.finish_sync_bag_only(&out.bag_deltas, |_| Value::dense_array(tids))
                    }
                    Err(PlayerError::InvalidParameter(ref msg)) if msg == "no_composable_treasure" => {
                        rpc_ok(Value::empty_array())
                    }
                    Err(e) => rpc_err(map_player_err(e)),
                };
            }
            let Ok(Some(tid)) = parse_optional_positive_u32(arg_val(req, 0), "invalid_treasure_id") else {
                return rpc_err("invalid_treasure_id");
            };
            ctx.mutate_sync_bag_only(
                |p| {
                    let out = p.one_key_compose_treasure(tid, Some(ds), now_ts)?;
                    let tids: Vec<Value> = out
                        .created_items
                        .iter()
                        .map(|i| Value::Int(i.item_template_id as i32))
                        .collect();
                    Ok((out.bag_deltas, tids))
                },
                |_, tids| Value::dense_array(tids),
            )
        }

        "exchange.quickComposeArm"
        | "exchange.quickComposeTreasure"
        | "exchange.quickComposeAwake"
        | "exchange.quickComposeGodArm"
        | "exchange.quickComposeGem"
        | "exchange.quickCompose"
        | "exchange.quickComposeYanWuSoul" => {
            let is_yanwu = m == "exchange.quickComposeYanWuSoul";
            let filter = match m {
                "exchange.quickComposeArm" => Some(BagType::Fragment),
                "exchange.quickComposeTreasure" => Some(BagType::TreasureFragment),
                "exchange.quickComposeAwake" => Some(BagType::AwakeFragment),
                "exchange.quickComposeGodArm" => Some(BagType::GodArmFragment),
                "exchange.quickComposeGem" => Some(BagType::Gem),
                "exchange.quickComposeYanWuSoul" => Some(BagType::YanWuSoul),
                _ => None,
            };
            let ds = ctx.data_store;
            ctx.mutate_sync_bag_only(
                |p| {
                    let out = p.quick_compose_from_frag(filter, Some(ds), now_ts)?;
                    let mut counts: BTreeMap<u32, i32> = BTreeMap::new();
                    for it in &out.created_items {
                        *counts.entry(it.item_template_id).or_insert(0) += it.item_num.max(1) as i32;
                    }
                    Ok((out.bag_deltas, counts))
                },
                |_, counts| {
                    if is_yanwu && counts.is_empty() {
                        Value::empty_array()
                    } else {
                        Value::map(counts.into_iter().map(|(tid, cnt)| (tid.to_string(), Value::Int(cnt))))
                    }
                },
            )
        }

        "exchange.exchangeAwake" => {
            let Ok(Some(target_tid)) = parse_optional_positive_u32(arg_val(req, 0), "invalid_awake_id") else {
                return rpc_err("invalid_awake_id");
            };
            let universal_tid = match parse_optional_nonneg_u32(arg_val(req, 1), "invalid_universal_id") {
                Ok(opt) => opt.unwrap_or(0),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| p.exchange_awake_vnsg2(target_tid, universal_tid, now_ts))
        }

        "forge.oneKeyUpgradeStar" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "invalid_item_id") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let max_star = 30u32;
            ctx.mutate_sync(
                |p| {
                    let cur_item = p.peek_item_anywhere(item_id).map(|(it, _)| it)?;
                    let cur_lv = cur_item
                        .va_item_text
                        .get("star_level")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0) as u32;
                    if cur_lv >= max_star {
                        return Err(PlayerError::InvalidParameter("already_max_star".into()));
                    }
                    let target_step = (max_star - cur_lv).min(5);
                    let mut steps = 0u32;
                    let mut total_copper = 0u64;
                    let mut avail_copper = p.currency(CurrencyType::Copper);
                    for s in 0..target_step {
                        let c = u64::from(cur_lv + s + 1) * 10_000;
                        if avail_copper < c {
                            if steps == 0 {
                                return Err(PlayerError::InsufficientCurrency {
                                    currency: CurrencyType::Copper.vnsg2_key(),
                                    available: avail_copper,
                                    required: c,
                                });
                            }
                            break;
                        }
                        avail_copper -= c;
                        total_copper = total_copper.saturating_add(c);
                        steps += 1;
                    }
                    if total_copper > 0 {
                        p.consume_currency(CurrencyType::Copper, total_copper, now_ts)?;
                    }
                    let mut ups = Vec::new();
                    let next_lv = (cur_lv + steps).min(max_star);
                    if let Some(gid) = resolve_bag_gid(p, item_id) {
                        if let Some(bt) = BagType::from_gid(gid) {
                            if let Some(it) = p.inventory.bags.get_mut(&bt).and_then(|m| m.get_mut(&gid)) {
                                it.va_item_text.insert("star_level".into(), PlayerJson::from(next_lv));
                                ups.push(it.clone());
                            }
                        }
                    } else if let Some(it) = p.formation.iter_equipped_items_mut().find(|it| it.item_id == item_id) {
                        it.va_item_text.insert("star_level".into(), PlayerJson::from(next_lv));
                    }
                    p.recalculate_fight_force();
                    Ok((bag_delta_from_upserted(ups), next_lv as i32))
                },
                |_, new_lv| Value::Int(new_lv),
            )
        }

        "exchange.quickComposeItemNormal" => {
            let ds = ctx.data_store;
            ctx.mutate_sync_bag_only(
                |p| {
                    let mut total_delta = BagDelta::new();
                    let mut composed: Vec<(u32, u32)> = Vec::new();
                    let candidate_tids: Vec<u32> = p
                        .inventory
                        .bags
                        .values()
                        .flat_map(|m| m.values())
                        .map(|it| it.item_template_id)
                        .collect::<std::collections::BTreeSet<_>>()
                        .into_iter()
                        .collect();
                    for tid in candidate_tids {
                        if let Ok((aim_tid, need)) = PlayerProfile::resolve_item_frag_recipe(tid, Some(ds)) {
                            let avail = p.inventory.count_by_template(tid);
                            let times = (avail / u64::from(need.max(1))).min(50) as u32;
                            if times > 0 {
                                if let Ok(out) = p.compose_item_from_frag(tid, times, Some(ds), now_ts) {
                                    total_delta.merge(out.bag_deltas);
                                    composed.push((aim_tid, times));
                                }
                            }
                        }
                    }
                    Ok((total_delta, composed))
                },
                |_, composed| {
                    Value::map(
                        composed
                            .into_iter()
                            .map(|(tid, cnt)| (tid.to_string(), Value::Int(cnt as i32))),
                    )
                },
            )
        }

        "bag.recvWareHouse" => rpc_ok(Value::String("ok".into())),

        "collection.getInfo" => {
            let today = (now_ts + 7 * 3600) / 86_400;
            ctx.read_profile(|p| build_collection_info_amf3(p, today))
        }

        "collection.getOtherInfo" => {
            let today = (now_ts + 7 * 3600) / 86_400;
            let target_uid = arg_i64(req, 0).filter(|&v| v > 0).map(|v| v as u64);
            if let Some(tuid) = target_uid {
                if let Some(tp) = ctx.store.get_player(tuid) {
                    return rpc_ok(build_collection_info_amf3(tp, today));
                }
            }
            ctx.read_profile(|p| build_collection_info_amf3(p, today))
        }

        "collection.unlock" => {
            let Some(col_type) = arg_i64(req, 0).filter(|&v| (1..=10).contains(&v)) else {
                return rpc_ok(Value::String("type error".into()));
            };
            let Some(entry_id) = arg_i64(req, 1).filter(|&v| v > 0) else {
                return rpc_ok(Value::String("can not unlock".into()));
            };
            let type_key = col_type.to_string();
            let entry_key = entry_id.to_string();
            ctx.mutate_sync(
                |p| {
                    let root = ensure_collection_state_obj(p);
                    let unlocked = root
                        .entry("unlocked".to_owned())
                        .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
                    let unlocked_map = match unlocked {
                        PlayerJson::Object(m) => m,
                        _ => {
                            *unlocked = PlayerJson::Object(BTreeMap::new());
                            match unlocked {
                                PlayerJson::Object(m) => m,
                                _ => unreachable!(),
                            }
                        }
                    };
                    let bucket = unlocked_map
                        .entry(type_key.clone())
                        .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
                    if !matches!(bucket, PlayerJson::Object(_)) {
                        *bucket = PlayerJson::Object(BTreeMap::new());
                    }
                    let already = bucket
                        .as_object()
                        .and_then(|m| m.get(&entry_key))
                        .and_then(PlayerJson::as_bool)
                        .unwrap_or(false);
                    if already {
                        return Ok((gserver_player::BagDelta::default(), "already unlocked"));
                    }
                    if let PlayerJson::Object(m) = bucket {
                        m.insert(entry_key.clone(), PlayerJson::Bool(true));
                    }
                    if is_tm {
                        p.grant_currency(CurrencyType::Copper, 20_000, now_ts);
                    } else {
                        p.grant_currency(CurrencyType::Gold, 200, now_ts);
                    }
                    Ok((gserver_player::BagDelta::default(), "ok"))
                },
                |_, status| Value::String(status.into()),
            )
        }

        "collection.getScoreReward" => {
            let page = arg_i64(req, 0).unwrap_or(1).clamp(1, 5);
            let Some(idx) = arg_i64(req, 1).filter(|&v| v > 0) else {
                return rpc_ok(Value::String("index error".into()));
            };
            let page_key = format!("page_{page}");
            let idx_key = idx.to_string();
            ctx.mutate_sync(
                |p| {
                    let root = ensure_collection_state_obj(p);
                    let status_val = root
                        .entry("scoreRewardStatus".to_owned())
                        .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
                    if !matches!(status_val, PlayerJson::Object(_)) {
                        *status_val = PlayerJson::Object(BTreeMap::new());
                    }
                    let pages = match status_val {
                        PlayerJson::Object(m) => m,
                        _ => unreachable!(),
                    };
                    let page_val = pages
                        .entry(page_key.clone())
                        .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
                    if !matches!(page_val, PlayerJson::Object(_)) {
                        *page_val = PlayerJson::Object(BTreeMap::new());
                    }
                    if page_val
                        .as_object()
                        .and_then(|m| m.get(&idx_key))
                        .and_then(PlayerJson::as_bool)
                        .unwrap_or(false)
                    {
                        return Ok((gserver_player::BagDelta::default(), "already got"));
                    }
                    if let PlayerJson::Object(m) = page_val {
                        m.insert(idx_key.clone(), PlayerJson::Bool(true));
                    }
                    if is_tm {
                        p.grant_currency(CurrencyType::Copper, 50_000, now_ts);
                    } else {
                        p.grant_currency(CurrencyType::Gold, 1_000, now_ts);
                    }
                    Ok((gserver_player::BagDelta::default(), "ok"))
                },
                |_, status| Value::String(status.into()),
            )
        }

        "collection.getLikeReward" => {
            let idx_key = arg_i64(req, 1)
                .or_else(|| arg_i64(req, 0))
                .unwrap_or(1)
                .max(1)
                .to_string();
            ctx.mutate_sync(
                |p| {
                    let root = ensure_collection_state_obj(p);
                    let liked_val = root
                        .entry("likedRewardStatus".to_owned())
                        .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
                    if !matches!(liked_val, PlayerJson::Object(_)) {
                        *liked_val = PlayerJson::Object(BTreeMap::new());
                    }
                    if liked_val
                        .as_object()
                        .and_then(|m| m.get(&idx_key))
                        .and_then(PlayerJson::as_bool)
                        .unwrap_or(false)
                    {
                        return Ok((gserver_player::BagDelta::default(), "already got"));
                    }
                    if let PlayerJson::Object(m) = liked_val {
                        m.insert(idx_key.clone(), PlayerJson::Bool(true));
                    }
                    let (_, delta) = p.add_item_with_delta(18_234, 40, now_ts)?;
                    Ok((delta, "ok"))
                },
                |_, status| Value::String(status.into()),
            )
        }

        "collection.like" => {
            let today = (now_ts + 7 * 3600) / 86_400;
            let target_uid = arg_i64(req, 0).filter(|&v| v > 0).map(|v| v as u64);
            let res = ctx.mutate_sync(
                |p| {
                    let root = ensure_collection_state_obj(p);
                    let last_day = root
                        .get("likeDay")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    let mut today_num = if last_day == today {
                        root.get("todayLikeNum")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0)
                    } else {
                        0
                    };
                    if today_num >= 10 {
                        return Ok((gserver_player::BagDelta::default(), "times limit"));
                    }
                    today_num += 1;
                    let liked_num = root
                        .get("likedNum")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0)
                        .saturating_add(1);
                    root.insert("likeDay".into(), PlayerJson::from(today));
                    root.insert("todayLikeNum".into(), PlayerJson::from(today_num));
                    if target_uid.is_none() || target_uid == Some(uid) {
                        root.insert("likedNum".into(), PlayerJson::from(liked_num));
                    }
                    Ok((gserver_player::BagDelta::default(), "ok"))
                },
                |_, status| Value::String(status.into()),
            );
            if let (Some(Ok(ref ok)), Some(tuid)) = (&res, target_uid) {
                if ok.ret.as_str() == Some("ok") && tuid != uid {
                    let _ = ctx.store.mutate_player(tuid, now_ts, |tp| {
                        let root = ensure_collection_state_obj(tp);
                        let liked_num = root
                            .get("likedNum")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0)
                            .saturating_add(1);
                        root.insert("likedNum".into(), PlayerJson::from(liked_num));
                        Ok(())
                    });
                }
            }
            res
        }

        "praise.getPraiseInfo" => {
            let today = (now_ts + 7 * 3600) / 86_400;
            ctx.read_profile(|p| build_praise_info_amf3(p, today))
        }

        "praise.doPraise" | "praise.doPraiseFPFF" | "praise.doPraiseWFF" => {
            let today = (now_ts + 7 * 3600) / 86_400;
            let is_cross = m != "praise.doPraise";
            let para_type = if is_cross {
                "all_platform".to_owned()
            } else {
                req.args
                    .first()
                    .and_then(Value::as_str)
                    .unwrap_or("fight_force")
                    .to_owned()
            };
            let target_uid = if is_cross {
                0u64
            } else {
                arg_i64(req, 1).filter(|&v| v > 0).unwrap_or(0) as u64
            };
            let target_sid = if is_cross {
                arg_i64(req, 0).unwrap_or(0).max(0) as u32
            } else {
                0u32
            };
            let target_pid = if is_cross {
                req.args
                    .get(1)
                    .map(|v| match v {
                        Value::String(s) => s.clone(),
                        Value::Int(i) => i.to_string(),
                        Value::Double(d) => (*d as i64).to_string(),
                        _ => String::new(),
                    })
                    .unwrap_or_default()
            } else {
                String::new()
            };
            let res = ctx.mutate_sync(
                |p| {
                    let root = ensure_praise_state_obj(p, today);
                    let cur_num = root
                        .get("praise_num")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    if cur_num >= 5 {
                        return Ok((gserver_player::BagDelta::default(), "times limit"));
                    }
                    if is_cross {
                        let wff = root
                            .entry("va_wff_praise".to_owned())
                            .or_insert_with(|| PlayerJson::Array(Vec::new()));
                        if !matches!(wff, PlayerJson::Array(_)) {
                            *wff = PlayerJson::Array(Vec::new());
                        }
                        if let PlayerJson::Array(arr) = wff {
                            let dup = arr.iter().any(|row| {
                                row.as_array().is_some_and(|pair| {
                                    pair.first().and_then(PlayerJson::as_u64)
                                        == Some(u64::from(target_sid))
                                        && pair.get(1).and_then(PlayerJson::as_str)
                                            == Some(target_pid.as_str())
                                })
                            });
                            if dup {
                                return Ok((
                                    gserver_player::BagDelta::default(),
                                    "already praised",
                                ));
                            }
                            arr.push(PlayerJson::Array(vec![
                                PlayerJson::from(target_sid),
                                PlayerJson::from(target_pid.clone()),
                            ]));
                        }
                    } else {
                        let vp = root
                            .entry("va_praise".to_owned())
                            .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
                        if !matches!(vp, PlayerJson::Object(_)) {
                            *vp = PlayerJson::Object(BTreeMap::new());
                        }
                        if let PlayerJson::Object(vp_map) = vp {
                            let list = vp_map
                                .entry(para_type.clone())
                                .or_insert_with(|| PlayerJson::Array(Vec::new()));
                            if !matches!(list, PlayerJson::Array(_)) {
                                *list = PlayerJson::Array(Vec::new());
                            }
                            if let PlayerJson::Array(arr) = list {
                                if arr
                                    .iter()
                                    .any(|v| v.as_u64() == Some(target_uid))
                                {
                                    return Ok((
                                        gserver_player::BagDelta::default(),
                                        "already praised",
                                    ));
                                }
                                arr.push(PlayerJson::from(target_uid));
                            }
                        }
                    }
                    root.insert("praise_num".into(), PlayerJson::from(cur_num + 1));
                    let reward_copper = u64::from(p.level.max(1)).saturating_mul(2_000);
                    let _ = p.grant_currency(CurrencyType::Copper, reward_copper, now_ts);
                    Ok((gserver_player::BagDelta::default(), "ok"))
                },
                |_, status| Value::String(status.into()),
            );
            if let Some(Ok(ref ok)) = res {
                if ok.ret.as_str() == Some("ok") {
                    if is_cross {
                        let matching_uid = ctx
                            .store
                            .all_players()
                            .find(|p| p.pid == target_pid && (target_sid == 0 || p.server_id == target_sid))
                            .map(|p| p.uid);
                        if let Some(tuid) = matching_uid {
                            bump_player_praised_num(ctx.store, tuid, now_ts);
                        } else {
                            let kv_key = format!("sp:{target_sid}:{target_pid}");
                            increment_praise_count_kv(ctx.store, &kv_key, now_ts);
                        }
                    } else if target_uid > 0 {
                        if ctx.store.get_player(target_uid).is_some() {
                            bump_player_praised_num(ctx.store, target_uid, now_ts);
                        } else {
                            let kv_key = format!("uid:{target_uid}");
                            increment_praise_count_kv(ctx.store, &kv_key, now_ts);
                        }
                    }
                }
            }
            res
        }

        "worldChampion.getInfo" | "worldChampion.getPageInfo" => {
            let today = (now_ts + 7 * 3600) / 86_400;
            ctx.read_profile(|p| {
                let (praise_num, va_praise) = read_world_champion_praise_amf3(p, today);
                Value::map([
                    ("ret", Value::String("ok".into())),
                    ("stage", Value::Int(1)),
                    ("round", Value::Int(1)),
                    ("rank", Value::Int(1)),
                    ("score", Value::Int(1000)),
                    ("win_num", Value::Int(0)),
                    ("atk_num", Value::Int(5)),
                    ("buy_num", Value::Int(0)),
                    ("end_time", Value::Int(now_ts.saturating_add(7 * 86_400) as i32)),
                    ("begin_time", Value::Int(0)),
                    ("grade", Value::Int(1)),
                    ("pos", Value::Int(1)),
                    ("status", Value::Int(1)),
                    ("support_pos", Value::Int(0)),
                    ("can_challenge", Value::Int(1)),
                    ("praise_use_num", Value::Int(praise_num)),
                    ("va_praise", va_praise),
                    ("va_info", Value::empty_array()),
                    ("list", Value::empty_array()),
                ])
            })
        }

        "worldChampion.doPraise" => {
            let today = (now_ts + 7 * 3600) / 86_400;
            let target_sid = arg_i64(req, 0).unwrap_or(0).max(0) as u32;
            let target_pid = req
                .args
                .get(1)
                .map(|v| match v {
                    Value::String(s) => s.clone(),
                    Value::Int(i) => i.to_string(),
                    Value::Double(d) => (*d as i64).to_string(),
                    _ => String::new(),
                })
                .unwrap_or_default();
            let res = ctx.mutate_sync(
                |p| {
                    let root = ensure_wc_praise_obj(p, today);
                    let cur_num = root
                        .get("praise_use_num")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    if cur_num >= 5 {
                        return Ok((gserver_player::BagDelta::default(), "times limit"));
                    }
                    let arr_val = root
                        .entry("va_praise".to_owned())
                        .or_insert_with(|| PlayerJson::Array(Vec::new()));
                    if !matches!(arr_val, PlayerJson::Array(_)) {
                        *arr_val = PlayerJson::Array(Vec::new());
                    }
                    if let PlayerJson::Array(arr) = arr_val {
                        arr.push(PlayerJson::Array(vec![
                            PlayerJson::from(target_sid),
                            PlayerJson::from(target_pid.clone()),
                        ]));
                    }
                    root.insert("praise_use_num".into(), PlayerJson::from(cur_num + 1));
                    let _ = p.grant_currency(CurrencyType::Copper, 50_000, now_ts);
                    Ok((gserver_player::BagDelta::default(), "ok"))
                },
                |_, status| Value::String(status.into()),
            );
            if let Some(Ok(ref ok)) = res {
                if ok.ret.as_str() == Some("ok") && !target_pid.is_empty() {
                    let kv_key = format!("sp:{target_sid}:{target_pid}");
                    increment_praise_count_kv(ctx.store, &kv_key, now_ts);
                }
            }
            res
        }

        "forge.armEvolve" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "invalid_item_id") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                let mut ups = Vec::new();
                let evolve_it = |it: &mut BagItem| {
                    let old_tid = it.item_template_id;
                    if let Some(new_tid) = gserver_data::equip_progression::next_evolution_tid(
                        old_tid,
                        gserver_data::equip_progression::EquipTransition::Evolve,
                    ) {
                        it.va_item_text
                            .insert("to_evolve".into(), PlayerJson::from(old_tid));
                        it.item_template_id = new_tid;
                    }
                    let cur = it
                        .va_item_text
                        .get("evolve_level")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0) as u32;
                    it.va_item_text
                        .insert("evolve_level".into(), PlayerJson::from(cur.saturating_add(1)));
                };
                if let Some(gid) = resolve_bag_gid(p, item_id) {
                    if let Some(bt) = BagType::from_gid(gid) {
                        if let Some(it) = p.inventory.bags.get_mut(&bt).and_then(|s| s.get_mut(&gid)) {
                            evolve_it(it);
                            ups.push(it.clone());
                        }
                    }
                } else if let Some(it) = p.formation.iter_equipped_items_mut().find(|it| it.item_id == item_id) {
                    evolve_it(it);
                } else {
                    return Err(PlayerError::ItemNotFound(item_id.to_string()));
                }
                p.recalculate_fight_force();
                Ok(bag_delta_from_upserted(ups))
            })
        }

        "forge.upgradeStar"
        | "forge.upgradeStarAwake"
        | "forge.upgradeStarTreasure" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "invalid_item_id") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                let cur_lv = p
                    .peek_item_anywhere(item_id)
                    .map(|(it, _)| {
                        it.va_item_text
                            .get("star_level")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0) as u32
                    })?;
                if cur_lv >= 30 {
                    return Err(PlayerError::InvalidParameter("already_max_star".into()));
                }
                Ok(bag_delta_from_upserted(bump_item_va_u32_anywhere(p, item_id, "star_level")?))
            })
        }

        "ploy.getInfo" => ctx.read_profile(|p| {
            let state = p.va_config.get("tm_ploy").and_then(PlayerJson::as_object);
            let ploys = state
                .and_then(|s| s.get("ploys"))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            let raw_slot = state.and_then(|s| s.get("slot")).and_then(PlayerJson::as_object);
            let slot_entries: Vec<(String, Value)> = (1..=5u32)
                .map(|idx| {
                    let k = idx.to_string();
                    let pid = raw_slot
                        .and_then(|m| m.get(&k))
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0)
                        .max(0) as i32;
                    (k, Value::Int(pid))
                })
                .collect();
            let slot_val = Value::map(slot_entries);
            vmap!("ploys" => ploys, "slot" => slot_val.clone(), "slots" => slot_val)
        }),

        "ploy.getPloy" | "ploy.upgradePloy" | "ploy.equipPloy" | "ploy.removePloy" | "ploy.transPloy" => {
            let a0 = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let a1 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut root = p.va_config.get("tm_ploy").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut ploys = root.get("ploys").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut slot = root.get("slot").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    match m {
                        "ploy.getPloy" => {
                            ploys.entry(a0.to_string()).or_insert_with(|| PlayerJson::from(0u32));
                        }
                        "ploy.upgradePloy" => {
                            let cur = ploys.get(&a0.to_string()).and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
                            ploys.insert(a0.to_string(), PlayerJson::from(cur.saturating_add(1).min(50)));
                        }
                        "ploy.equipPloy" => {
                            let a1_i = i64::from(a1);
                            slot.retain(|_, v| v.as_i64() != Some(a1_i));
                            slot.insert(a0.to_string(), PlayerJson::from(a1));
                        }
                        "ploy.removePloy" => {
                            slot.remove(&a0.to_string());
                        }
                        _ => {
                            let v0 = slot.remove(&a0.to_string());
                            let v1 = slot.remove(&a1.to_string());
                            if let Some(val) = v0 {
                                slot.insert(a1.to_string(), val);
                            }
                            if let Some(val) = v1 {
                                slot.insert(a0.to_string(), val);
                            }
                        }
                    }
                    root.insert("ploys".into(), PlayerJson::Object(ploys));
                    root.insert("slot".into(), PlayerJson::Object(slot));
                    p.va_config.insert("tm_ploy".into(), PlayerJson::Object(root));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "greatSeal.getInfo" => ctx.read_profile(|p| {
            let Some(seals) = p.va_config.get("great_seal").and_then(PlayerJson::as_object) else {
                return Value::empty_array();
            };
            let arr: Vec<Value> = seals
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
                    obj.entry("exp".into()).or_insert_with(|| PlayerJson::from(0u32));
                    player_json_to_amf3(&PlayerJson::Object(obj))
                })
                .collect();
            Value::dense_array(arr)
        }),

        "greatSeal.compose"
        | "greatSeal.levelUp"
        | "greatSeal.addStar"
        | "greatSeal.equip"
        | "greatSeal.unload"
        | "greatSeal.transfer"
        | "greatSeal.reborn" => {
            let seal_id = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let pos_or_cnt = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut seals = p.va_config.get("great_seal").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let key = seal_id.to_string();
                    let mut entry = seals.get(&key).and_then(PlayerJson::as_object).cloned().unwrap_or_else(|| {
                        BTreeMap::from([
                            ("tid".into(), PlayerJson::from(seal_id)),
                            ("id".into(), PlayerJson::from(seal_id)),
                            ("level".into(), PlayerJson::from(1u32)),
                            ("exp".into(), PlayerJson::from(0u32)),
                            ("star".into(), PlayerJson::from(0u32)),
                            ("pos".into(), PlayerJson::from(0u32)),
                        ])
                    });
                    entry.insert("tid".into(), PlayerJson::from(seal_id));
                    entry.insert("id".into(), PlayerJson::from(seal_id));
                    let mut out_lv_exp: (u32, u32) = (
                        entry.get("level").and_then(PlayerJson::as_i64).unwrap_or(1) as u32,
                        entry.get("exp").and_then(PlayerJson::as_i64).unwrap_or(0) as u32,
                    );
                    match m {
                        "greatSeal.compose" => {}
                        "greatSeal.levelUp" => {
                            let step = pos_or_cnt.clamp(1, 50);
                            let lv = out_lv_exp.0.saturating_add(step).min(100);
                            let exp = out_lv_exp.1.saturating_add(step.saturating_mul(100));
                            entry.insert("level".into(), PlayerJson::from(lv));
                            entry.insert("exp".into(), PlayerJson::from(exp));
                            out_lv_exp = (lv, exp);
                        }
                        "greatSeal.addStar" => {
                            let st = entry.get("star").and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
                            entry.insert("star".into(), PlayerJson::from(st.saturating_add(1).min(10)));
                        }
                        "greatSeal.equip" => {
                            entry.insert("pos".into(), PlayerJson::from(pos_or_cnt));
                        }
                        "greatSeal.transfer" => {
                            let mut moved = false;
                            for v in seals.values_mut() {
                                if let Some(obj) = v.as_object_mut() {
                                    let cur_p = obj.get("pos").and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
                                    if cur_p == seal_id {
                                        obj.insert("pos".into(), PlayerJson::from(pos_or_cnt));
                                        moved = true;
                                    } else if cur_p == pos_or_cnt {
                                        obj.insert("pos".into(), PlayerJson::from(seal_id));
                                    }
                                }
                            }
                            if moved {
                                p.va_config.insert("great_seal".into(), PlayerJson::Object(seals));
                                p.recalculate_fight_force();
                                return Ok(out_lv_exp);
                            }
                            entry.insert("pos".into(), PlayerJson::from(pos_or_cnt));
                        }
                        "greatSeal.unload" => {
                            let mut unloaded = false;
                            for v in seals.values_mut() {
                                if let Some(obj) = v.as_object_mut() {
                                    if obj.get("pos").and_then(PlayerJson::as_i64).unwrap_or(0) as u32 == seal_id {
                                        obj.insert("pos".into(), PlayerJson::from(0u32));
                                        unloaded = true;
                                    }
                                }
                            }
                            if unloaded {
                                p.va_config.insert("great_seal".into(), PlayerJson::Object(seals));
                                p.recalculate_fight_force();
                                return Ok(out_lv_exp);
                            }
                            entry.insert("pos".into(), PlayerJson::from(0u32));
                        }
                        _ => {
                            entry.insert("level".into(), PlayerJson::from(1u32));
                            entry.insert("exp".into(), PlayerJson::from(0u32));
                            entry.insert("star".into(), PlayerJson::from(0u32));
                            out_lv_exp = (1, 0);
                        }
                    }
                    seals.insert(key, PlayerJson::Object(entry));
                    p.va_config.insert("great_seal".into(), PlayerJson::Object(seals));
                    p.recalculate_fight_force();
                    Ok(out_lv_exp)
                },
                |_, (lv, exp)| match m {
                    "greatSeal.levelUp" => vmap!("level" => lv as i32, "exp" => exp as i32),
                    "greatSeal.reborn" => Value::empty_array(),
                    _ => Value::String("ok".into()),
                },
            )
        }

        _ => None,
    }
}

fn ensure_collection_state_obj(
    p: &mut gserver_player::PlayerProfile,
) -> &mut BTreeMap<String, PlayerJson> {
    let entry = p
        .va_config
        .entry("collection_state".to_owned())
        .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
    if !matches!(entry, PlayerJson::Object(_)) {
        *entry = PlayerJson::Object(BTreeMap::new());
    }
    match entry {
        PlayerJson::Object(m) => m,
        _ => unreachable!(),
    }
}

fn build_collection_info_amf3(p: &gserver_player::PlayerProfile, today: u64) -> Value {
    let root = p
        .va_config
        .get("collection_state")
        .and_then(PlayerJson::as_object);
    let unlocked = root
        .and_then(|r| r.get("unlocked"))
        .and_then(PlayerJson::as_object);
    let score_pages = root
        .and_then(|r| r.get("scoreRewardStatus"))
        .and_then(PlayerJson::as_object);
    let liked_status = root
        .and_then(|r| r.get("likedRewardStatus"))
        .and_then(PlayerJson::as_object);
    let liked_num = root
        .and_then(|r| r.get("likedNum"))
        .and_then(PlayerJson::as_i64)
        .unwrap_or(0) as i32;
    let like_day = root
        .and_then(|r| r.get("likeDay"))
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0);
    let today_like = if like_day == today {
        root.and_then(|r| r.get("todayLikeNum"))
            .and_then(PlayerJson::as_i64)
            .unwrap_or(0) as i32
    } else {
        0
    };

    let mut entries: Vec<(String, Value)> = (1..=10u32)
        .map(|i| {
            let k = i.to_string();
            let v = unlocked
                .and_then(|u| u.get(&k))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            (k, v)
        })
        .collect();
    let pages = Value::map((1..=5u32).map(|i| {
        let pk = format!("page_{i}");
        let v = score_pages
            .and_then(|sp| sp.get(&pk))
            .map(player_json_to_amf3)
            .unwrap_or_else(Value::empty_array);
        (pk, v)
    }));
    let liked_amf = liked_status
        .map(|m| player_json_to_amf3(&PlayerJson::Object(m.clone())))
        .unwrap_or_else(Value::empty_array);
    entries.extend([
        ("scoreRewardStatus".into(), pages),
        ("likedRewardStatus".into(), liked_amf),
        ("likedNum".into(), Value::Int(liked_num)),
        ("todayLikeNum".into(), Value::Int(today_like)),
    ]);
    Value::map(entries)
}

const PRAISE_COUNTS_KV_KEY: &str = "praise_counts_v1";

pub(crate) fn load_praise_counts(store: &gserver_player::PlayerStore) -> BTreeMap<String, u64> {
    let Ok(Some(raw)) = store.get_kv_json(PRAISE_COUNTS_KV_KEY) else {
        return BTreeMap::new();
    };
    let Ok(PlayerJson::Object(map)) = gserver_player::JsonValue::parse(&raw) else {
        return BTreeMap::new();
    };
    map.into_iter()
        .filter_map(|(k, v)| v.as_u64().map(|n| (k, n)))
        .collect()
}

fn increment_praise_count_kv(store: &mut gserver_player::PlayerStore, key: &str, now_ts: u64) {
    let mut counts = load_praise_counts(store);
    let next = counts.get(key).copied().unwrap_or(0).saturating_add(1);
    counts.insert(key.to_owned(), next);
    let obj: BTreeMap<String, PlayerJson> = counts
        .into_iter()
        .map(|(k, v)| (k, PlayerJson::from(v)))
        .collect();
    let payload = PlayerJson::Object(obj).to_json_string();
    let _ = store.set_kv_json(PRAISE_COUNTS_KV_KEY, &payload, now_ts);
}

fn bump_player_praised_num(store: &mut gserver_player::PlayerStore, target_uid: u64, now_ts: u64) {
    if store.get_player(target_uid).is_none() {
        return;
    }
    let _ = store.mutate_player(target_uid, now_ts, |tp| {
        let cur = tp
            .va_config
            .get("praised_num")
            .and_then(PlayerJson::as_u64)
            .unwrap_or(0);
        tp.va_config.insert(
            "praised_num".into(),
            PlayerJson::from(cur.saturating_add(1)),
        );
        Ok(())
    });
}

fn ensure_praise_state_obj(
    p: &mut gserver_player::PlayerProfile,
    today: u64,
) -> &mut BTreeMap<String, PlayerJson> {
    let entry = p
        .va_config
        .entry("praise_state".to_owned())
        .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
    let needs_reset = entry
        .as_object()
        .and_then(|m| m.get("day"))
        .and_then(PlayerJson::as_u64)
        != Some(today);
    if needs_reset {
        *entry = PlayerJson::Object(BTreeMap::from([
            ("day".into(), PlayerJson::from(today)),
            ("praise_num".into(), PlayerJson::from(0u32)),
            ("va_praise".into(), PlayerJson::Object(BTreeMap::new())),
            ("va_wff_praise".into(), PlayerJson::Array(Vec::new())),
        ]));
    }
    match entry {
        PlayerJson::Object(m) => m,
        _ => unreachable!(),
    }
}

fn build_praise_info_amf3(p: &gserver_player::PlayerProfile, today: u64) -> Value {
    let root = p
        .va_config
        .get("praise_state")
        .and_then(PlayerJson::as_object);
    let same_day = root.and_then(|m| m.get("day")).and_then(PlayerJson::as_u64) == Some(today);
    if !same_day {
        return Value::map([
            ("praise_num", Value::Int(0)),
            ("va_praise", Value::empty_array()),
            ("va_wff_praise", Value::empty_array()),
        ]);
    }
    let m = root.expect("verified");
    let praise_num = m
        .get("praise_num")
        .and_then(PlayerJson::as_i64)
        .unwrap_or(0) as i32;
    let va_praise = m
        .get("va_praise")
        .map(player_json_to_amf3)
        .unwrap_or_else(Value::empty_array);
    let va_wff = m
        .get("va_wff_praise")
        .map(player_json_to_amf3)
        .unwrap_or_else(Value::empty_array);
    Value::map([
        ("praise_num", Value::Int(praise_num)),
        ("va_praise", va_praise),
        ("va_wff_praise", va_wff),
    ])
}

fn ensure_wc_praise_obj(
    p: &mut gserver_player::PlayerProfile,
    today: u64,
) -> &mut BTreeMap<String, PlayerJson> {
    let entry = p
        .va_config
        .entry("world_champion_praise".to_owned())
        .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
    let needs_reset = entry
        .as_object()
        .and_then(|m| m.get("day"))
        .and_then(PlayerJson::as_u64)
        != Some(today);
    if needs_reset {
        *entry = PlayerJson::Object(BTreeMap::from([
            ("day".into(), PlayerJson::from(today)),
            ("praise_use_num".into(), PlayerJson::from(0u32)),
            ("va_praise".into(), PlayerJson::Array(Vec::new())),
        ]));
    }
    match entry {
        PlayerJson::Object(m) => m,
        _ => unreachable!(),
    }
}

fn read_world_champion_praise_amf3(p: &gserver_player::PlayerProfile, today: u64) -> (i32, Value) {
    let Some(m) = p
        .va_config
        .get("world_champion_praise")
        .and_then(PlayerJson::as_object)
    else {
        return (0, Value::empty_array());
    };
    if m.get("day").and_then(PlayerJson::as_u64) != Some(today) {
        return (0, Value::empty_array());
    }
    let num = m
        .get("praise_use_num")
        .and_then(PlayerJson::as_i64)
        .unwrap_or(0) as i32;
    let arr = m
        .get("va_praise")
        .map(player_json_to_amf3)
        .unwrap_or_else(Value::empty_array);
    (num, arr)
}
