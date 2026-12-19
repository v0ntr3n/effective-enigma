use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    let _ = (uid, is_tm, now_ts, now_i64);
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
                let (delta, _) = crate::event_pay::grant_triplets(p, gift_triplets, now_ts)?;
                bought.push(vip_u32);
                bought.sort_unstable();
                bought.dedup();
                write_u32_set_to_va(p, "vip_gift_bought", &bought);
                Ok(delta)
            })
        }

        "user.buyAllVipGift" => ctx.mutate_sync(
            |p| {
                let max_vip = p.vip.min(16);
                let mut bought = read_u32_set_from_va(p, "vip_gift_bought");
                let unbought: Vec<u32> = (0..=max_vip)
                    .filter(|lv| !bought.contains(lv))
                    .collect();
                if unbought.is_empty() {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                let mut rem_gold = p.currency(CurrencyType::Gold);
                let mut total_gold = 0u64;
                let mut newly_bought: Vec<u32> = Vec::new();
                let min_cost = unbought
                    .iter()
                    .map(|&lv| vip_gift_gold_cost(lv))
                    .min()
                    .unwrap_or_else(|| vip_gift_gold_cost(0));
                for lv in unbought {
                    let cost = vip_gift_gold_cost(lv);
                    if rem_gold < cost {
                        continue;
                    }
                    rem_gold = rem_gold.saturating_sub(cost);
                    total_gold = total_gold.saturating_add(cost);
                    newly_bought.push(lv);
                }
                if newly_bought.is_empty() {
                    return Err(PlayerError::InsufficientCurrency {
                        currency: "gold",
                        available: p.currency(CurrencyType::Gold),
                        required: min_cost,
                    });
                }
                if total_gold > 0 {
                    p.consume_currency(CurrencyType::Gold, total_gold, now_ts)?;
                }
                let mut delta = BagDelta::new();
                for &lv in &newly_bought {
                    delta.merge(
                        crate::event_pay::grant_triplets(p, vip_gift_reward_triplets(lv), now_ts)?
                            .0,
                    );
                    bought.push(lv);
                }
                bought.sort_unstable();
                bought.dedup();
                write_u32_set_to_va(p, "vip_gift_bought", &bought);
                Ok((delta, (newly_bought, total_gold)))
            },
            |_, (newly_bought, total_gold)| {
                vmap!(
                    "bought" => Value::dense_array(
                        newly_bought.into_iter().map(|v| Value::Int(v as i32)).collect(),
                    ),
                    "total_gold" => u64_to_amf3(total_gold),
                )
            },
        ),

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
            if ctx.is_tm {
                let _ = ctx.store.migrate_stranded_tm_box_items(uid, now_ts);
            }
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
            let mut migrated_tm_deltas = BagDelta::new();
            let mut extra_pushes = Vec::new();
            if ctx.is_tm {
                if let Ok((main_d, tm_d)) = ctx.store.migrate_stranded_tm_box_items(uid, now_ts) {
                    if let Some(bp) = build_bag_delta_env(&main_d, false, ctx.now_i64) {
                        extra_pushes.push(bp);
                    }
                    migrated_tm_deltas.merge(tm_d);
                }
            }
            let out = match ctx.store.mutate_player(uid, now_ts, |p| {
                p.open_tm_treasure_box(box_index, req_count, now_ts)
            }) {
                Ok(o) => o,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            migrated_tm_deltas.merge(out.bag_deltas);
            ctx.finish_sync(
                Some(&migrated_tm_deltas),
                &out.summoned_hids,
                true,
                extra_pushes,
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
            match ctx.store.mutate_player(uid, now_ts, |p| {
                let out = if by_gold {
                    p.open_randgift_box_by_gold(chest_tid, num, now_ts)?
                } else {
                    p.open_randgift_box_by_key(chest_tid, num, now_ts)?
                };
                let drops: Vec<Value> = out.drops.iter().map(player_json_to_amf3).collect();
                Ok((out.bag_deltas, out.summoned_hids, drops))
            }) {
                Ok((delta, hids, drops)) => ctx.finish_sync(
                    Some(&delta),
                    &hids,
                    true,
                    Vec::new(),
                    Vec::new(),
                    false,
                    |_| Value::dense_array(drops),
                ),
                Err(e) => rpc_err(map_player_err(e)),
            }
        }

        "exchange.composeHero" => {
            let raw_id = arg_i64(req, 0).unwrap_or(0);
            if raw_id <= 0 {
                return rpc_err("invalid_fragment_id");
            }
            let count = match parse_optional_positive_u32(arg_val(req, 1), "invalid_compose_count") {
                Ok(Some(n)) => n.min(10_000),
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
        _ => None,
    }
}
