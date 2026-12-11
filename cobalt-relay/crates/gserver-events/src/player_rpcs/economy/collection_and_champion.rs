use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    let _ = (uid, is_tm, now_ts, now_i64);
    match m {
        "collection.getScoreReward" => {
            let page = arg_i64(req, 0).unwrap_or(1).clamp(1, 5);
            let Some(idx) = arg_i64(req, 1).filter(|&v| (1..=20).contains(&v)) else {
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
            let Some(idx) = arg_i64(req, 1)
                .or_else(|| arg_i64(req, 0))
                .filter(|&v| (1..=20).contains(&v))
            else {
                return rpc_ok(Value::String("index error".into()));
            };
            let idx_key = idx.to_string();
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
                                if arr.iter().any(|v| v.as_u64() == Some(target_uid)) {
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
                            .find(|p| {
                                p.pid == target_pid
                                    && (target_sid == 0 || p.server_id == target_sid)
                            })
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

        "worldChampion.getPromotionInfo" | "worldChampion.getTempleInfo" => {
            let snap_key = if m == "worldChampion.getPromotionInfo" {
                "worldChampion.getPromotionInfo(1)"
            } else {
                "worldChampion.getTempleInfo"
            };
            let val = crate::tivo_world_snapshot::TivoWorldSnapshot::global()
                .rpc_rebased(snap_key, now_ts)
                .map(|j| gserver_gameplay::state_sync::player_json_to_amf3(&j))
                .unwrap_or_else(Value::empty_array);
            rpc_ok(val)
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
                    (
                        "end_time",
                        Value::Int(now_ts.saturating_add(7 * 86_400) as i32),
                    ),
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
                let cur_ev = p.peek_item_anywhere(item_id).map(|(it, _)| {
                    it.va_item_text
                        .get("evolve_level")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0) as u32
                })?;
                p.consume_currency(
                    CurrencyType::Copper,
                    20_000u64.saturating_mul(u64::from(cur_ev + 1)),
                    now_ts,
                )?;
                let mut delta = BagDelta::new();
                if p.inventory.count_by_template(10_012) >= 5 {
                    delta.merge(p.remove_item_by_template_with_delta(10_012, 5)?.1);
                }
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
                    it.va_item_text.insert(
                        "evolve_level".into(),
                        PlayerJson::from(cur.saturating_add(1)),
                    );
                };
                if let Some(gid) = resolve_bag_gid(p, item_id) {
                    if let Some(bt) = BagType::from_gid(gid) {
                        if let Some(it) =
                            p.inventory.bags.get_mut(&bt).and_then(|s| s.get_mut(&gid))
                        {
                            evolve_it(it);
                            ups.push(it.clone());
                        }
                    }
                } else if let Some(it) = p
                    .formation
                    .iter_equipped_items_mut()
                    .find(|it| it.item_id == item_id)
                {
                    evolve_it(it);
                } else {
                    return Err(PlayerError::ItemNotFound(item_id.to_string()));
                }
                p.recalculate_fight_force();
                delta.merge(bag_delta_from_upserted(ups));
                Ok(delta)
            })
        }

        "forge.upgradeStar" | "forge.upgradeStarAwake" | "forge.upgradeStarTreasure" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "invalid_item_id") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                let cur_lv = p.peek_item_anywhere(item_id).map(|(it, _)| {
                    it.va_item_text
                        .get("star_level")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0) as u32
                })?;
                if cur_lv >= 30 {
                    return Err(PlayerError::InvalidParameter("already_max_star".into()));
                }
                p.consume_currency(
                    CurrencyType::Copper,
                    10_000u64.saturating_mul(u64::from(cur_lv + 1)),
                    now_ts,
                )?;
                let mut delta = BagDelta::new();
                if p.inventory.count_by_template(10_012) >= 2 {
                    delta.merge(p.remove_item_by_template_with_delta(10_012, 2)?.1);
                }
                delta.merge(bag_delta_from_upserted(bump_item_va_u32_anywhere(
                    p,
                    item_id,
                    "star_level",
                )?));
                p.recalculate_fight_force();
                Ok(delta)
            })
        }

        "ploy.getInfo" => ctx.read_profile(|p| {
            let state = p.va_config.get("tm_ploy").and_then(PlayerJson::as_object);
            let ploys = state
                .and_then(|s| s.get("ploys"))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            let raw_slot = state
                .and_then(|s| s.get("slot"))
                .and_then(PlayerJson::as_object);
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
        _ => None,
    }
}
