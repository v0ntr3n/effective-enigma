use std::collections::BTreeMap;
use gserver_player::{
    BagDelta, BagType, CurrencyType, EquipSlotType,
    JsonValue as PlayerJson, PlayerError, PlayerProfile, RefinerySellKind,
};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};
use crate::bridge::{dto_to_amf3, player_json_to_amf3, u64_to_amf3};
use super::ctx::*;
use super::mine::*;

fn build_costume_unlock_pushes(
    profile: &PlayerProfile,
    drop: &PlayerJson,
    is_tm: bool,
    now_i64: i64,
) -> Vec<S2cEnvelope> {
    let mut pushes = Vec::new();
    if let Some(dress_obj) = drop.get("dress").and_then(PlayerJson::as_object) {
        let cb = if is_tm { "re.tmDress.addDress" } else { "re.dress.addDress" };
        for k in dress_obj.keys() {
            if let Ok(fid) = k.parse::<i32>() {
                pushes.push(
                    S2cEnvelope::push(cb, Value::dense_array(vec![Value::Int(fid)])).with_time(now_i64),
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
            let cb = if is_tm { "re.tmDresshero.addDress" } else { "re.dresshero.addDress" };
            pushes.push(S2cEnvelope::push(cb, Value::dense_array(ids)).with_time(now_i64));
        }
    }
    if let Some(sk_obj) = drop.get("hero_skin").and_then(PlayerJson::as_object) {
        let skins_cfg = profile.va_config.get("hero_skins").and_then(PlayerJson::as_object);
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
            let cb = if is_tm { "re.tmHeroSkin.addSkin" } else { "re.heroSkin.addSkin" };
            pushes.push(S2cEnvelope::push(cb, Value::map(entries)).with_time(now_i64));
        }
    }
    if let Some(ht_obj) = drop.get("hero_title").and_then(PlayerJson::as_object) {
        let titles_cfg = profile.va_config.get("hero_titles").and_then(PlayerJson::as_object);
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

pub(super) fn try_handle_economy_bag_hero_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    match m {
        "bag.takeTmpBag" | "mine.leaveMine" | "worldMine.leaveMine" => rpc_ok_str(),
        "mine.sendResult" | "worldMine.sendResult" => rpc_ok_ret("ok"),
        "wash.getInfo"
        | "dress.getInfo"
        | "arena.getTopReports" => rpc_ok(Value::empty_array()),

        
        
        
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
            resync_gameplay_with_store(ctx.store, ctx.gameplay, ctx.data_store, uid);
            let peer_pushes = collect_town_peer_pushes(ctx.gameplay, uid, now_ts, now_i64);
            ctx.finish_sync(None, &[], true, Vec::new(), peer_pushes, true, |_| Value::String("ok".into()))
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
            resync_gameplay_with_store(ctx.store, ctx.gameplay, ctx.data_store, uid);
            let peer_pushes = collect_town_peer_pushes(ctx.gameplay, uid, now_ts, now_i64);
            ctx.finish_sync(None, &[], true, Vec::new(), peer_pushes, true, |_| Value::Bool(true))
        }

        "user.buyCopper" => {
            let count = match parse_optional_positive_u32(arg_val(req, 0), "invalid_buy_count") {
                Ok(Some(n)) => u64::from(n.min(50)),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            let unit_copper = 100_000u64;
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, 20 * count, now_ts)?;
                    p.grant_currency(CurrencyType::Copper, unit_copper * count, now_ts);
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
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, 20 * count, now_ts)?;
                    if is_exec {
                        p.grant_currency(CurrencyType::Execution, 25 * count, now_ts);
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
        | "exchange.composeHeroLegend"
        | "forge.composeSoulSkill" => {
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

        "exchange.composeTreasure" => {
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
                    let first = out.created_items.first().map_or((0, 0, 0), |i| (i.item_template_id, i.gid, i.item_id));
                    Ok((out.bag_deltas, first))
                },
                |_, (ftid, fgid, fid)| {
                    vmap!("ret" => "ok", "item_template_id" => ftid as i32, "gid" => fgid as i32, "item_id" => fid)
                },
            )
        }

        "exchange.oneKeycomposeTreasure" | "exchange.oneKeyComposeTreasure" => {
            let ds = ctx.data_store;
            if arg_val(req, 0).is_none() {
                let mut found_out = None;
                let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                    for cand in [182_001u32, 182_002, 182_003, 181_001, 181_002, 181_003] {
                        if let Ok(out) = p.one_key_compose_treasure(cand, Some(ds), now_ts) {
                            found_out = Some(out);
                            break;
                        }
                    }
                    Ok(())
                });
                let Some(out) = found_out else {
                    return rpc_ok(vmap!("ret" => "ok", "num" => 0, "gid" => 0));
                };
                let count = out.created_items.len() as i32;
                let fgid = out.created_items.first().map_or(0, |i| i.gid as i32);
                return ctx.finish_sync(Some(&out.bag_deltas), &[], false, Vec::new(), Vec::new(), false, |_| {
                    vmap!("ret" => "ok", "num" => count, "gid" => fgid)
                });
            }
            let Ok(Some(tid)) = parse_optional_positive_u32(arg_val(req, 0), "invalid_treasure_id") else {
                return rpc_err("invalid_treasure_id");
            };
            ctx.mutate_sync_bag_only(
                |p| {
                    let out = p.one_key_compose_treasure(tid, Some(ds), now_ts)?;
                    let info = (out.created_items.len() as i32, out.created_items.first().map_or(0, |i| i.gid as i32));
                    Ok((out.bag_deltas, info))
                },
                |_, (num, gid)| vmap!("ret" => "ok", "num" => num, "gid" => gid),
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
                    let d = out.bag_deltas.clone();
                    Ok((d, out))
                },
                |updated, out| {
                    let item_cost = if out.item_cost.is_empty() {
                        Value::empty_array()
                    } else {
                        Value::map(out.item_cost.iter().map(|(t, c)| (t.to_string(), Value::Int(*c as i32))))
                    };
                    vmap!(
                        "ret" => "ok",
                        "hid" => out.hid,
                        "oldLv" => out.old_lv as i32,
                        "newlv" => out.newlv as i32,
                        "level" => out.newlv as i32,
                        "exp" => out.exp,
                        "itemCost" => item_cost,
                        "fight_force" => updated.fc,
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
            ctx.mutate_sync(
                |p| {
                    if !explicit_sac_hids.is_empty() {
                        let ev = p.evolve_hero(hid as u64, &explicit_sac_hids, 5_000, now_ts)?;
                        Ok((BagDelta::new(), (ev, explicit_sac_hids)))
                    } else {
                        let out = p.evolve_hero_vnsg2(hid as u64, one_key, now_ts)?;
                        Ok((out.bag_deltas, (out.new_evolve_lv, out.del_hero_hids)))
                    }
                },
                |updated, (new_ev, del_hids)| {
                    vmap!(
                        "ret" => "ok",
                        "hid" => hid as u64,
                        "newEvolvelv" => new_ev as i32,
                        "evolve_level" => new_ev as i32,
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
                        "ret" => "ok",
                        "hid" => hid as u64,
                        "upgrade_level" => new_up as i32,
                        "delHeroHids" => Value::empty_array(),
                        "fight_force" => updated.fc,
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
                        "ret" => "ok",
                        "hid" => hid as u64,
                        "awake_rank" => rk as i32,
                        "awake_level" => lv as i32,
                        "delHeroHids" => Value::empty_array(),
                        "fight_force" => updated.fc,
                    )
                },
            )
        }

        "hero.lock" | "hero.unLock" | "hero.unlock" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let lock = m == "hero.lock";
            ctx.mutate_quiet(|p| p.set_hero_lock(hid as u64, lock).map(|()| Value::String("ok".into())))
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
                            if let Some(dst) = p.heroes.get_mut(&(to_hid as u64)) {
                                dst.va_use_wash.extend(from_wash);
                                Some(to_hid as u64)
                            } else {
                                None
                            }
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
                let one_key = m == "heroPill.composeOnekey";
                return ctx.mutate_sync_bag_only(
                    |p| {
                        let d = p.hero_pill_compose(raw_tid, one_key, now_ts)?;
                        Ok((d, ()))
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
                    |p| {
                        let (_, _, _, d) = p.hero_pill_promote(hid as u64, now_ts)?;
                        Ok((d, ()))
                    },
                    |_, ()| Value::empty_array(),
                ),
                "heroPill.inlayOnekey" | "heroPill.oneKeyAddPill" => ctx.mutate_sync(
                    |p| {
                        let (_, _, d) = p.hero_pill_inlay_onekey(hid as u64, now_ts)?;
                        Ok((d, ()))
                    },
                    |_, ()| Value::String("ok".into()),
                ),
                _ => ctx.mutate_sync(
                    |p| {
                        let (_, _, d) = p.hero_pill_inlay(hid as u64, req_pos, now_ts)?;
                        Ok((d, ()))
                    },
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
                            let step = if m == "dress.reinforceOneKey" { 5 } else { 1 };
                            let cost = u64::from(step) * 10_000;
                            p.consume_currency(CurrencyType::Copper, cost, now_ts)?;
                            let lv = p.dress_info.entry(dress_id).or_insert(0);
                            *lv = (*lv).saturating_add(step);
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
                                let lv = p.dress_info.entry(dress_id).or_insert(0);
                                *lv = (*lv).saturating_add(1);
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
            let angry = st.get("angry_skill").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
            let gift = st.get("gift_skill").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
            let reset_num = st.get("reset_num").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
            Value::dense_array(vec![
                pages_val,
                vmap!("angry_skill" => angry, "gift_skill" => gift),
                vmap!("reset_num" => reset_num),
            ])
        }),

        "starSoul.upgradeStarSoul" => {
            let point_id = arg_i64(req, 0).unwrap_or(10101).max(1) as u32;
            let page_id = (point_id / 10_000).max(1);
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p.va_config.get("star_soul_state").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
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
                let mut st = p.va_config.get("star_soul_state").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                st.insert(key.into(), PlayerJson::from(val));
                p.va_config.insert("star_soul_state".into(), PlayerJson::Object(st));
                Ok(Value::String("ok".into()))
            })
        }

        "starSoul.resetStarSoul" => ctx.mutate_sync_user(
            |p| {
                let mut st = p.va_config.get("star_soul_state").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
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
            let mut out: Vec<(String, Value)> = Vec::new();
            if p.destiny > 0 {
                out.push(("1".into(), Value::Int(p.destiny)));
            }
            Value::Array { dense: Vec::new(), assoc: out }
        }),
        "forge.oneKeyUpgradeStar"
        | "exchange.quickComposeItemNormal"
        | "bag.recvWareHouse"
        | "collection.unlock"
        | "collection.getScoreReward"
        | "collection.getLikeReward"
        | "collection.like" => rpc_ok(Value::String("ok".into())),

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
            let equip_title = p
                .va_config
                .get("hero_title_equip")
                .filter(|v| v.as_object().is_some_and(|m| !m.is_empty()))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            let equip_attr_title = p
                .va_config
                .get("hero_title_equip_attr")
                .filter(|v| v.as_object().is_some_and(|m| !m.is_empty()))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            vmap!(
                "titleData" => title_data,
                "equipTitle" => equip_title,
                "equipAttrTitle" => equip_attr_title,
            )
        }),

        "heroTitle.activate" | "heroTitle.equip" | "heroTitle.equipAttr" => {
            let title_id = arg_i64(req, 0).unwrap_or(0).max(0) as u32;
            ctx.mutate_sync_user(
                |p| {
                    if title_id > 0 {
                        let key = title_id.to_string();
                        let mut titles = p
                            .va_config
                            .get("hero_titles")
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        let mut entry = titles
                            .get(&key)
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        entry.insert("data".into(), PlayerJson::from(1u32));
                        if m == "heroTitle.activate" {
                            entry.insert("time".into(), PlayerJson::from(now_ts));
                        } else {
                            entry.entry("time".into()).or_insert_with(|| PlayerJson::from(now_ts));
                        }
                        titles.insert(key, PlayerJson::Object(entry));
                        p.va_config.insert("hero_titles".into(), PlayerJson::Object(titles));
                        if m == "heroTitle.equip" || m == "heroTitle.equipAttr" {
                            let cfg_key = if m == "heroTitle.equip" {
                                "hero_title_equip"
                            } else {
                                "hero_title_equip_attr"
                            };
                            let mut eq = p
                                .va_config
                                .get(cfg_key)
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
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
            let Some(skins) = p
                .va_config
                .get("hero_skins")
                .and_then(PlayerJson::as_object)
                .filter(|m| !m.is_empty())
            else {
                return Value::empty_array();
            };
            let list: Vec<Value> = skins
                .iter()
                .filter_map(|(k, v)| {
                    let sid = v
                        .get("skin_id")
                        .and_then(PlayerJson::as_i64)
                        .or_else(|| k.parse::<i64>().ok())? as i32;
                    let lv = v.get("lv").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                    let cur_exp = v.get("cur_exp").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                    let start_lv = v.get("start_lv").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                    let num = v.get("num").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                    let pos = v.get("pos").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                    Some(vmap!(
                        "skin_id" => sid,
                        "lv" => lv,
                        "cur_exp" => cur_exp,
                        "start_lv" => start_lv,
                        "star_lv" => start_lv,
                        "num" => num,
                        "pos" => pos,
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
                        let mut skins = p
                            .va_config
                            .get("hero_skins")
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        if mode == 1 {
                            for obj in skins.values_mut() {
                                if let PlayerJson::Object(ref mut m_obj) = obj {
                                    if m_obj.get("pos").and_then(PlayerJson::as_u64) == Some(form_pos) {
                                        m_obj.insert("pos".into(), PlayerJson::from(0u32));
                                    }
                                }
                            }
                        }
                        let key = skin_id.to_string();
                        let mut entry = skins
                            .get(&key)
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        entry.insert("skin_id".into(), PlayerJson::from(skin_id));
                        entry.entry("lv".into()).or_insert_with(|| PlayerJson::from(0u32));
                        entry.entry("cur_exp".into()).or_insert_with(|| PlayerJson::from(0u32));
                        entry.entry("start_lv".into()).or_insert_with(|| PlayerJson::from(0u32));
                        entry.entry("star_lv".into()).or_insert_with(|| PlayerJson::from(0u32));
                        entry.entry("num".into()).or_insert_with(|| PlayerJson::from(0u32));
                        if mode == 1 {
                            entry.insert("pos".into(), PlayerJson::from(form_pos));
                        } else {
                            entry.entry("pos".into()).or_insert_with(|| PlayerJson::from(0u32));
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
                    let form_pos = p
                        .formation
                        .position
                        .iter()
                        .find_map(|(&slot, &h)| (h == hid as u64).then_some(u64::from(slot)));
                    if let Some(pos) = form_pos {
                        if let Some(mut skins) = p.va_config.get("hero_skins").and_then(PlayerJson::as_object).cloned() {
                            for obj in skins.values_mut() {
                                if let PlayerJson::Object(ref mut m_obj) = obj {
                                    if m_obj.get("pos").and_then(PlayerJson::as_u64) == Some(pos) {
                                        m_obj.insert("pos".into(), PlayerJson::from(0u32));
                                    }
                                }
                            }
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
                    let mut skins = p
                        .va_config
                        .get("hero_skins")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let key = skin_id.to_string();
                    let mut entry = skins
                        .get(&key)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let cur_lv = entry.get("lv").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    let next_lv = cur_lv.saturating_add(total_cnt.max(1));
                    entry.insert("skin_id".into(), PlayerJson::from(skin_id));
                    entry.insert("lv".into(), PlayerJson::from(next_lv));
                    entry.insert("cur_exp".into(), PlayerJson::from(0u32));
                    entry.entry("start_lv".into()).or_insert_with(|| PlayerJson::from(0u32));
                    entry.entry("star_lv".into()).or_insert_with(|| PlayerJson::from(0u32));
                    entry.entry("num".into()).or_insert_with(|| PlayerJson::from(0u32));
                    entry.entry("pos".into()).or_insert_with(|| PlayerJson::from(0u32));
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
                    let mut skins = p
                        .va_config
                        .get("hero_skins")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let key = skin_id.to_string();
                    let mut entry = skins
                        .get(&key)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let cur_star = entry.get("start_lv").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    let cur_num = entry.get("num").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    let next_star = cur_star.saturating_add(1);
                    let next_num = cur_num.saturating_sub(1);
                    entry.insert("skin_id".into(), PlayerJson::from(skin_id));
                    entry.insert("start_lv".into(), PlayerJson::from(next_star));
                    entry.insert("star_lv".into(), PlayerJson::from(next_star));
                    entry.insert("num".into(), PlayerJson::from(next_num));
                    entry.entry("lv".into()).or_insert_with(|| PlayerJson::from(0u32));
                    entry.entry("cur_exp".into()).or_insert_with(|| PlayerJson::from(0u32));
                    entry.entry("pos".into()).or_insert_with(|| PlayerJson::from(0u32));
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
                    let mut skins = p
                        .va_config
                        .get("hero_skins")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let key = skin_id.to_string();
                    if let Some(PlayerJson::Object(ref mut entry)) = skins.get_mut(&key) {
                        let lv = entry.get("lv").and_then(PlayerJson::as_u64).unwrap_or(0);
                        entry.insert("lv".into(), PlayerJson::from(0u32));
                        entry.insert("cur_exp".into(), PlayerJson::from(0u32));
                        entry.insert("start_lv".into(), PlayerJson::from(0u32));
                        entry.insert("star_lv".into(), PlayerJson::from(0u32));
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

        "formationBook.levelUp" | "formationBook.useFormationBook" | "formationBook.reset" => {
            let book_id = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    match m {
                        "formationBook.levelUp" => {
                            let lv = p.formation.formation_book.lv_info.entry(book_id).or_insert(0);
                            *lv = lv.saturating_add(1);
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
                            ploys.entry(a0.to_string()).or_insert_with(|| PlayerJson::from(1u32));
                        }
                        "ploy.upgradePloy" => {
                            let cur = ploys.get(&a0.to_string()).and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
                            ploys.insert(a0.to_string(), PlayerJson::from(cur.saturating_add(1)));
                        }
                        "ploy.equipPloy" => {
                            slot.insert(a0.to_string(), PlayerJson::from(a1));
                        }
                        "ploy.removePloy" => {
                            slot.remove(&a0.to_string());
                        }
                        _ => {
                            if let Some(val) = slot.remove(&a0.to_string()) {
                                slot.insert(a1.to_string(), val);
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
            p.va_config.get("great_seal").map(player_json_to_amf3).unwrap_or_else(Value::empty_array)
        }),

        "greatSeal.compose"
        | "greatSeal.levelUp"
        | "greatSeal.addStar"
        | "greatSeal.equip"
        | "greatSeal.unload"
        | "greatSeal.transfer"
        | "greatSeal.reborn" => {
            let seal_id = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let pos = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut seals = p.va_config.get("great_seal").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let key = seal_id.to_string();
                    let mut entry = seals.get(&key).and_then(PlayerJson::as_object).cloned().unwrap_or_else(|| {
                        BTreeMap::from([
                            ("id".into(), PlayerJson::from(seal_id)),
                            ("level".into(), PlayerJson::from(1u32)),
                            ("star".into(), PlayerJson::from(0u32)),
                            ("pos".into(), PlayerJson::from(0u32)),
                        ])
                    });
                    match m {
                        "greatSeal.compose" => {}
                        "greatSeal.levelUp" => {
                            let lv = entry.get("level").and_then(PlayerJson::as_i64).unwrap_or(1) as u32;
                            entry.insert("level".into(), PlayerJson::from(lv.saturating_add(1)));
                        }
                        "greatSeal.addStar" => {
                            let st = entry.get("star").and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
                            entry.insert("star".into(), PlayerJson::from(st.saturating_add(1)));
                        }
                        "greatSeal.equip" => {
                            entry.insert("pos".into(), PlayerJson::from(pos));
                        }
                        "greatSeal.transfer" => {
                            let mut moved = false;
                            for v in seals.values_mut() {
                                if let Some(obj) = v.as_object_mut() {
                                    let cur_p = obj.get("pos").and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
                                    if cur_p == seal_id {
                                        obj.insert("pos".into(), PlayerJson::from(pos));
                                        moved = true;
                                    } else if cur_p == pos {
                                        obj.insert("pos".into(), PlayerJson::from(seal_id));
                                    }
                                }
                            }
                            if moved {
                                p.va_config.insert("great_seal".into(), PlayerJson::Object(seals));
                                p.recalculate_fight_force();
                                return Ok(());
                            }
                            entry.insert("pos".into(), PlayerJson::from(pos));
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
                                return Ok(());
                            }
                            entry.insert("pos".into(), PlayerJson::from(0u32));
                        }
                        _ => {
                            entry.insert("level".into(), PlayerJson::from(1u32));
                            entry.insert("star".into(), PlayerJson::from(0u32));
                        }
                    }
                    seals.insert(key, PlayerJson::Object(entry));
                    p.va_config.insert("great_seal".into(), PlayerJson::Object(seals));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.armEvolve"
        | "forge.upgradeStar"
        | "forge.upgradeStarAwake"
        | "forge.upgradeStarTreasure" => {
            let target = arg_i64(req, 0).unwrap_or(0);
            if target <= 0 {
                return rpc_err("invalid_item_id");
            }
            let field_key = if m == "forge.armEvolve" { "evolve_level" } else { "star_level" };
            ctx.mutate_sync_ok(|p| Ok(bag_delta_from_upserted(bump_item_va_u32_anywhere(p, target as u64, field_key)?)))
        }

        
        
        
        "formation.getHeroes" | "formation.getSquad" | "formation.getExtra" => {
            let is_extra = m == "formation.getExtra";
            ctx.read_profile(|p| {
                let (max_slot, map) = if is_extra {
                    (8u8, &p.formation.partner)
                } else {
                    (6u8, &p.formation.position)
                };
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
            let a0 = arg_i64(req, 0).unwrap_or(0);
            let a1 = arg_i64(req, 1).unwrap_or(0);
            let build_other_amf = |other: &PlayerProfile| -> Value {
                player_json_to_amf3(&other.to_vnsg2_other_position_info())
            };
            let enrich_arena_npc_dto = |target_uid: u64, dto: gserver_gameplay::protocol::DtoValue| -> Value {
                let hydrated_bag = player_json_to_amf3(&gserver_player::InventoryState::new().to_vnsg2_bag_info());
                let mut base = dto_to_amf3(&dto, true);
                let uname = dto
                    .get("userInfo")
                    .and_then(|u| u.get(&target_uid.to_string()))
                    .and_then(|u| u.get("uname"))
                    .and_then(|v| v.as_str())
                    .unwrap_or("ĐấuSĩ")
                    .to_owned();
                let level = dto
                    .get("userInfo")
                    .and_then(|u| u.get(&target_uid.to_string()))
                    .and_then(|u| u.get("level"))
                    .and_then(|v| v.as_i64())
                    .unwrap_or(1) as i32;
                let fc = dto
                    .get("userInfo")
                    .and_then(|u| u.get(&target_uid.to_string()))
                    .and_then(|u| u.get("fight_force"))
                    .and_then(|v| v.as_u64())
                    .unwrap_or(1_000);
                let arr_hero = base.get_field("allHeros").cloned().unwrap_or_else(Value::empty_array);
                let pos = base.get_field("position").cloned().unwrap_or_else(Value::empty_array);
                if let Value::Array { ref mut assoc, .. } = base {
                    for (k, v) in [
                        ("uid".to_owned(), u64_to_amf3(target_uid)),
                        ("uname".to_owned(), Value::String(uname)),
                        ("level".to_owned(), Value::Int(level)),
                        ("vip".to_owned(), Value::Int(0)),
                        ("fight_force".to_owned(), u64_to_amf3(fc)),
                        ("fc".to_owned(), u64_to_amf3(fc)),
                        ("arrHero".to_owned(), arr_hero),
                        ("squad".to_owned(), pos),
                        ("littleFriend".to_owned(), Value::empty_array()),
                        ("arrLittleFriend".to_owned(), Value::empty_array()),
                        ("attrExtra".to_owned(), Value::empty_array()),
                        ("pill".to_owned(), Value::empty_array()),
                        ("bagInfo".to_owned(), hydrated_bag),
                    ] {
                        if !assoc.iter().any(|(ek, _)| ek == &k) {
                            assoc.push((k, v));
                        }
                    }
                }
                base
            };
            if m == "formation.getOtherServerPositionInfo" {
                if a0 <= 0 && a1 <= 0 {
                    return rpc_err("invalid_target_uid");
                }
                
                let candidate_uids: Vec<u64> = [a1, a0]
                    .into_iter()
                    .filter(|&v| v > 0)
                    .map(|v| v as u64)
                    .collect();
                for cand in &candidate_uids {
                    if let Some(other) = ctx.store.get_player(*cand) {
                        return rpc_ok(build_other_amf(other));
                    }
                    if let Some(by_pid) = ctx.store.all_players().find(|pl| pl.pid == cand.to_string()) {
                        return rpc_ok(build_other_amf(by_pid));
                    }
                    let active_players = ctx.gameplay.players_map(ctx.is_tm);
                    if let Some(npc_dto) = ctx.gameplay.arena.build_other_formation_dto(*cand, ctx.is_tm) {
                        return rpc_ok(enrich_arena_npc_dto(*cand, npc_dto));
                    }
                    if active_players.contains_key(cand) || (900_001..=900_050).contains(cand) {
                        let fb = active_players.get(&uid).cloned().unwrap_or_else(|| gserver_gameplay::player::PlayerState::new(uid, "Player", 1));
                        let npc_dto = ctx.gameplay.arena.build_other_formation_for_target(&cand.to_string(), &fb, active_players, ctx.is_tm);
                        return rpc_ok(enrich_arena_npc_dto(*cand, npc_dto));
                    }
                }
                let fallback_uid = if a1 > 0 { a1 as u64 } else { a0 as u64 };
                let synth = PlayerProfile::new_character(
                    fallback_uid,
                    fallback_uid.to_string(),
                    "2900161",
                    1,
                    format!("Player_{fallback_uid}"),
                    now_ts,
                    &gserver_player::StarterPackConfig::default(),
                );
                if let Ok(mut synth_profile) = synth {
                    synth_profile.dress_id = 0;
                    return rpc_ok(build_other_amf(&synth_profile));
                }
            }
            if a0 <= 0 {
                return rpc_err("invalid_target_uid");
            }
            let target_uid = a0 as u64;
            if let Some(other) = ctx.store.get_player(target_uid) {
                return rpc_ok(build_other_amf(other));
            }
            let active_players = ctx.gameplay.players_map(ctx.is_tm);
            if let Some(npc_dto) = ctx.gameplay.arena.build_other_formation_dto(target_uid, ctx.is_tm) {
                return rpc_ok(enrich_arena_npc_dto(target_uid, npc_dto));
            }
            if active_players.contains_key(&target_uid) || (900_001..=900_050).contains(&target_uid) {
                let fb = active_players.get(&uid).cloned().unwrap_or_else(|| gserver_gameplay::player::PlayerState::new(uid, "Player", 1));
                let npc_dto = ctx.gameplay.arena.build_other_formation_for_target(&target_uid.to_string(), &fb, active_players, ctx.is_tm);
                return rpc_ok(enrich_arena_npc_dto(target_uid, npc_dto));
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
                if is_partner {
                    p.open_partner(slot as u8, 0, now_ts)?;
                } else {
                    p.open_buddy(slot as u8, 0, now_ts)?;
                }
                Ok(Value::String("ok".into()))
            })
        }

        "formation.setPartner" | "formation.setBuddy" => {
            let is_partner = m == "formation.setPartner";
            let max_s = if is_partner { 12 } else { 8 };
            let (hid, slot) = match parse_hid_and_slot(&req.args, max_s, true) {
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
            ctx.mutate_sync_user(
                |p| p.buddy_lv_up(slot as u8, 10_000, now_ts),
                |_, lv| vmap!("ret" => "ok", "level" => lv as i32),
            )
        }

        "formation.rebornBuddy" => {
            let slot = arg_i64(req, 0).unwrap_or(1);
            if !(1..=8).contains(&slot) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync_user(
                |p| Ok(p.reborn_buddy(slot as u8, 20, now_ts)?.1),
                |_, refund| vmap!("ret" => "ok", "copper" => refund),
            )
        }

        "formation.activateMorePower" | "formation.morePowerAutoLvUp" => ctx.mutate_sync_user(
            |p| {
                p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                p.formation.more_power_open_count = p.formation.more_power_open_count.saturating_add(1).min(12);
                p.recalculate_fight_force();
                Ok(p.formation.more_power_open_count)
            },
            |_, lv| vmap!("ret" => "ok", "morePowerOpenCount" => lv as i32),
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
            ctx.mutate_sync(
                |p| Ok((p.add_arming(sq as u8, es, id as u64)?.1, ())),
                |u, ()| vmap!("ret" => "ok", "fight_force" => u.fc),
            )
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
            let (from_s, to_s, es_raw) = (
                arg_i64(req, 0).unwrap_or(0),
                arg_i64(req, 1).unwrap_or(0),
                arg_i64(req, 2).unwrap_or(1),
            );
            if !(1..=6).contains(&from_s) || !(1..=6).contains(&to_s) || !(1..=9).contains(&es_raw) {
                return rpc_err("invalid_equip_args");
            }
            let es = match EquipSlotType::from_u8(es_raw as u8) {
                Ok(e) => e,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            ctx.mutate_sync_user(
                |p| p.transfer_arming(from_s as u8, to_s as u8, es),
                |_, ()| Value::String("ok".into()),
            )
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
            let from_sq = arg_i64(req, 0).unwrap_or(0);
            let to_sq = arg_i64(req, 1).unwrap_or(0);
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
                Ok(if is_top {
                    p.add_top_animal(slot as u8, id as u64)?.1
                } else {
                    p.add_god_animal(slot as u8, id as u64)?.1
                })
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
                Ok(if is_top {
                    p.remove_top_animal(slot as u8)?.1
                } else {
                    p.remove_god_animal(slot as u8)?.1
                })
            })
        }

        _ => None,
    }
}
