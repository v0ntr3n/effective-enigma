use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    let _ = (uid, is_tm, now_ts, now_i64);
    match m {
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
            let Some(cur) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            let ds = ctx.data_store;
            let Some(frag_tid) = u32::try_from(raw_id)
                .ok()
                .filter(|&tid| {
                    PlayerProfile::resolve_item_frag_recipe(tid, Some(ds)).is_ok()
                        && cur.inventory.count_by_template(tid) > 0
                })
                .or_else(|| {
                    u32::try_from(raw_id)
                        .ok()
                        .and_then(|g| {
                            cur.inventory
                                .get_by_gid(g)
                                .map(|it| it.item_template_id)
                                .filter(|&tid| {
                                    PlayerProfile::resolve_item_frag_recipe(tid, Some(ds)).is_ok()
                                })
                        })
                        .or_else(|| {
                            cur.inventory
                                .get_by_item_id(raw_id as u64)
                                .map(|(_, it)| it.item_template_id)
                        })
                        .or_else(|| u32::try_from(raw_id).ok())
                })
            else {
                return rpc_err("invalid_fragment_id");
            };
            ctx.mutate_sync_bag_only(
                |p| {
                    Ok((
                        p.compose_item_from_frag(frag_tid, count, Some(ds), now_ts)?
                            .bag_deltas,
                        (),
                    ))
                },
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
            let Some(target_tid) = u32::try_from(raw_id).ok().or_else(|| {
                cur.inventory
                    .get_by_item_id(raw_id as u64)
                    .map(|(_, it)| it.item_template_id)
            }) else {
                return rpc_err("invalid_fragment_id");
            };
            let mat_ids = resolve_req_mat_ids(ctx.store, uid, req);
            if PlayerProfile::resolve_item_frag_recipe(target_tid, Some(ds)).is_ok() {
                return ctx.mutate_sync_bag_only(
                    |p| {
                        Ok((
                            p.compose_item_from_frag(target_tid, 1, Some(ds), now_ts)?
                                .bag_deltas,
                            (),
                        ))
                    },
                    |_, ()| Value::String("ok".into()),
                );
            }
            if mat_ids.is_empty() {
                return rpc_err("missing_compose_materials");
            }
            ctx.mutate_sync_bag_only(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut consumed = 0u32;
                    for &mid in &mat_ids {
                        if let Some(gid) = resolve_bag_gid(p, mid) {
                            delta.merge(p.remove_item_by_gid_with_delta(gid, 1)?.1);
                            consumed += 1;
                        }
                    }
                    if consumed == 0 {
                        return Err(PlayerError::InvalidParameter(
                            "missing_compose_materials".into(),
                        ));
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
                            let ftid = out.created_items.first().map_or(0, |i| i.item_template_id);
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
                    let ftid = out.created_items.first().map_or(0, |i| i.item_template_id);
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
                    Err(PlayerError::InvalidParameter(
                        "no_composable_treasure".into(),
                    ))
                }) {
                    Ok(out) => {
                        let tids: Vec<Value> = out
                            .created_items
                            .iter()
                            .map(|i| Value::Int(i.item_template_id as i32))
                            .collect();
                        ctx.finish_sync_bag_only(&out.bag_deltas, |_| Value::dense_array(tids))
                    }
                    Err(PlayerError::InvalidParameter(ref msg))
                        if msg == "no_composable_treasure" =>
                    {
                        rpc_ok(Value::empty_array())
                    }
                    Err(e) => rpc_err(map_player_err(e)),
                };
            }
            let Ok(Some(tid)) = parse_optional_positive_u32(arg_val(req, 0), "invalid_treasure_id")
            else {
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
                        *counts.entry(it.item_template_id).or_insert(0) +=
                            it.item_num.max(1) as i32;
                    }
                    Ok((out.bag_deltas, counts))
                },
                |_, counts| {
                    if is_yanwu && counts.is_empty() {
                        Value::empty_array()
                    } else {
                        Value::map(
                            counts
                                .into_iter()
                                .map(|(tid, cnt)| (tid.to_string(), Value::Int(cnt))),
                        )
                    }
                },
            )
        }

        "exchange.exchangeAwake" => {
            let Ok(Some(target_tid)) =
                parse_optional_positive_u32(arg_val(req, 0), "invalid_awake_id")
            else {
                return rpc_err("invalid_awake_id");
            };
            let universal_tid =
                match parse_optional_nonneg_u32(arg_val(req, 1), "invalid_universal_id") {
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
                    let mut avail_21 = p.inventory.count_by_template(10_021);
                    let mut avail_22 = p.inventory.count_by_template(10_022);
                    for s in 0..target_step {
                        let c = u64::from(cur_lv + s + 1) * 10_000;
                        if avail_21 < 15 {
                            if steps == 0 {
                                return Err(PlayerError::InsufficientItemCount {
                                    template_id: 10_021,
                                    required: 15,
                                    available: avail_21,
                                });
                            }
                            break;
                        }
                        if avail_22 < 5 {
                            if steps == 0 {
                                return Err(PlayerError::InsufficientItemCount {
                                    template_id: 10_022,
                                    required: 5,
                                    available: avail_22,
                                });
                            }
                            break;
                        }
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
                        avail_21 -= 15;
                        avail_22 -= 5;
                        avail_copper -= c;
                        total_copper = total_copper.saturating_add(c);
                        steps += 1;
                    }
                    let mut delta = BagDelta::new();
                    delta.merge(p.remove_item_by_template_with_delta(10_021, steps * 15)?.1);
                    delta.merge(p.remove_item_by_template_with_delta(10_022, steps * 5)?.1);
                    if total_copper > 0 {
                        p.consume_currency(CurrencyType::Copper, total_copper, now_ts)?;
                    }
                    let mut ups = Vec::new();
                    let next_lv = (cur_lv + steps).min(max_star);
                    if let Some(gid) = resolve_bag_gid(p, item_id) {
                        if let Some(bt) = BagType::from_gid(gid) {
                            if let Some(it) =
                                p.inventory.bags.get_mut(&bt).and_then(|m| m.get_mut(&gid))
                            {
                                it.va_item_text
                                    .insert("star_level".into(), PlayerJson::from(next_lv));
                                ups.push(it.clone());
                            }
                        }
                    } else if let Some(it) = p
                        .formation
                        .iter_equipped_items_mut()
                        .find(|it| it.item_id == item_id)
                    {
                        it.va_item_text
                            .insert("star_level".into(), PlayerJson::from(next_lv));
                    }
                    p.recalculate_fight_force();
                    delta.merge(bag_delta_from_upserted(ups));
                    Ok((delta, next_lv as i32))
                },
                |_, new_lv| Value::Int(new_lv),
            )
        }

        "exchange.quickComposeItemNormal" => {
            let ds = ctx.data_store;
            let requested_tids: Vec<u32> = match arg_val(req, 0) {
                Some(Value::Array { dense, assoc }) => dense
                    .iter()
                    .chain(assoc.iter().map(|(_, v)| v))
                    .filter_map(val_as_i64_loose)
                    .filter(|&v| v > 0)
                    .filter_map(|v| u32::try_from(v).ok())
                    .collect(),
                Some(Value::Object(obj)) => obj
                    .dynamic_members
                    .iter()
                    .filter_map(|(_, v)| val_as_i64_loose(v))
                    .filter(|&v| v > 0)
                    .filter_map(|v| u32::try_from(v).ok())
                    .collect(),
                Some(v) => val_as_i64_loose(v)
                    .filter(|&n| n > 0)
                    .and_then(|n| u32::try_from(n).ok())
                    .into_iter()
                    .collect(),
                None => Vec::new(),
            };
            ctx.mutate_sync_bag_only(
                |p| {
                    let mut total_delta = BagDelta::new();
                    let mut composed: Vec<(u32, u32)> = Vec::new();
                    let candidate_tids: Vec<u32> = if !requested_tids.is_empty() {
                        requested_tids
                            .iter()
                            .copied()
                            .collect::<std::collections::BTreeSet<_>>()
                            .into_iter()
                            .collect()
                    } else {
                        p.inventory
                            .bags
                            .values()
                            .flat_map(|m| m.values())
                            .map(|it| it.item_template_id)
                            .collect::<std::collections::BTreeSet<_>>()
                            .into_iter()
                            .collect()
                    };
                    for tid in candidate_tids {
                        if let Ok((aim_tid, need)) =
                            PlayerProfile::resolve_item_frag_recipe(tid, Some(ds))
                        {
                            let avail = p.inventory.count_by_template(tid);
                            let times = (avail / u64::from(need.max(1))).min(50) as u32;
                            if times > 0 {
                                if let Ok(out) =
                                    p.compose_item_from_frag(tid, times, Some(ds), now_ts)
                                {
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
            let today = gserver_player::logical_day_index(now_ts);
            ctx.read_profile(|p| build_collection_info_amf3(p, today))
        }

        "collection.getOtherInfo" => {
            let today = gserver_player::logical_day_index(now_ts);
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
        _ => None,
    }
}
