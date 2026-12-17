use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    let _ = (uid, is_tm, now_ts, now_i64);
    match m {
        "forge.upgradeTreasure"
        | "forge.oneKeyUpgradeTreasure"
        | "forge.evolveTreasure"
        | "forge.upgradeAwake"
        | "forge.oneKeyUpgradeAwake"
        | "awake.upgrade" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let is_treasure = m.ends_with("Treasure");
            let one_key = m.contains("oneKey");
            if is_treasure {
                ctx.mutate_sync(
                    |p| {
                        let out = p.upgrade_treasure_vnsg2(item_id, one_key, now_ts)?;
                        Ok((out.bag_deltas, out.progress_level))
                    },
                    |updated, plv| {
                        vmap!("ret" => "ok", "progress_level" => plv as i32, "level" => plv as i32, "fight_force" => updated.fc)
                    },
                )
            } else {
                ctx.mutate_sync(
                    |p| {
                        let out = p.upgrade_awake_vnsg2(item_id, one_key, now_ts)?;
                        Ok((out.bag_deltas, (out.reinforce_level, out.progress_level)))
                    },
                    |updated, (rlv, plv)| {
                        vmap!("ret" => "ok", "level" => plv as i32, "reinforce_level" => rlv as i32, "progress_level" => plv as i32, "fight_force" => updated.fc)
                    },
                )
            }
        }

        "forge.godArmOneKeyWash" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    let (wash, spent, d) = p.godarm_one_key_wash(item_id, now_ts)?;
                    Ok((d, (wash, spent)))
                },
                |_, (wash, spent)| {
                    let cost = if spent > 0 {
                        vmap!("19007" => spent as i32)
                    } else {
                        Value::map(Vec::<(&str, Value)>::new())
                    };
                    vmap!(
                        "cost" => cost,
                        "washInfo" => Value::dense_array(wash.into_iter().map(|v| Value::Int(v as i32)).collect()),
                    )
                },
            )
        }

        "forge.godArmCancelWash" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| Ok((p.godarm_cancel_wash(item_id)?, ())),
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.godArmLock" | "forge.godArmUnLock" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let locked = m == "forge.godArmLock";
            ctx.mutate_sync(
                |p| Ok((p.godarm_set_lock(item_id, locked)?, ())),
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.godArmRealWash" | "forge.godArmOneKeyRealWash" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let slot_idx = arg_val(req, 1).and_then(Value::as_i64).unwrap_or(0).max(0) as usize;
            let one_key = m == "forge.godArmOneKeyRealWash";
            ctx.mutate_sync(
                |p| {
                    let (wid, used_gold, d) = p.godarm_real_wash(item_id, slot_idx, now_ts)?;
                    Ok((d, (wid, used_gold)))
                },
                |_, (wid, used_gold)| {
                    if one_key {
                        let cost = if used_gold {
                            Value::dense_array(vec![Value::Int(2), Value::Int(0), Value::Int(20)])
                        } else {
                            Value::dense_array(vec![
                                Value::Int(4),
                                Value::Int(19_011),
                                Value::Int(1),
                            ])
                        };
                        vmap!(
                            "washId" => wid as i32,
                            "refreshNum" => 1,
                            "cost" => cost,
                        )
                    } else {
                        Value::Int(wid as i32)
                    }
                },
            )
        }

        "forge.godArmRealWashSave" | "forge.godArmRealWashCancel" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let slot_idx = arg_val(req, 1).and_then(Value::as_i64).unwrap_or(0).max(0) as usize;
            let save = m == "forge.godArmRealWashSave";
            ctx.mutate_sync(
                |p| Ok((p.godarm_real_wash_commit(item_id, slot_idx, save)?, ())),
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.godArmRealWashSwap" => {
            let src_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let raw_dst = arg_val(req, 1).and_then(Value::as_i64).unwrap_or(0);
            if raw_dst <= 0 {
                return rpc_err("item_not_found");
            }
            let Some(dst_id) = ctx
                .store
                .get_player(uid)
                .and_then(|p| resolve_any_item_id(p, raw_dst as u64))
            else {
                return rpc_err("item_not_found");
            };
            ctx.mutate_sync(
                |p| Ok((p.godarm_real_wash_swap(src_id, dst_id, now_ts)?, ())),
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.attachGemToGodArm" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let gem_id = arg_i64(req, 1).unwrap_or(0);
            if gem_id <= 0 {
                return rpc_err("item_not_found");
            }
            let slot_idx = arg_i64(req, 2).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    Ok((
                        p.godarm_attach_gem(item_id, gem_id as u64, slot_idx, now_ts)?,
                        (),
                    ))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.godArmUpgrade"
        | "forge.godArmEvolve"
        | "forge.godArmWash"
        | "forge.godArmReplaceWash"
        | "forge.godArmSaveWash"
        | "godarm.upgrade"
        | "godarm.evolve"
        | "godarm.wash"
        | "godarm.replaceWash" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let action = match m {
                "forge.godArmEvolve" | "godarm.evolve" => GodArmAction::Evolve,
                "forge.godArmWash" | "godarm.wash" => GodArmAction::Wash,
                "forge.godArmReplaceWash" | "forge.godArmSaveWash" | "godarm.replaceWash" => {
                    GodArmAction::ReplaceWash
                }
                _ => GodArmAction::Upgrade,
            };
            let is_ten = match arg_val(req, 1) {
                Some(Value::Bool(b)) => *b,
                other => match parse_optional_positive_u32(other, "invalid_wash_count") {
                    Ok(Some(n)) => n >= 10,
                    Ok(None) => false,
                    Err(code) => return rpc_err(code),
                },
            };
            ctx.mutate_sync(
                |p| {
                    let (j, d) = p.godarm_wash_upgrade(item_id, action, is_ten, now_ts)?;
                    Ok((d, j))
                },
                |_, j| match action {
                    GodArmAction::Wash => j
                        .get("godArm_last_wash")
                        .map(player_json_to_amf3)
                        .unwrap_or_else(|| player_json_to_amf3(&j)),
                    GodArmAction::ReplaceWash => j
                        .get("godArm_wash")
                        .map(player_json_to_amf3)
                        .unwrap_or_else(|| player_json_to_amf3(&j)),
                    _ => player_json_to_amf3(&j),
                },
            )
        }

        "forge.upgradeSpirit" | "spirit.upgrade" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    let (plv, d) = p.upgrade_spirit_vnsg2(item_id, now_ts)?;
                    Ok((d, plv))
                },
                |_, plv| vmap!("ret" => "ok", "level" => plv as i32, "progress_level" => plv as i32),
            )
        }

        "forge.reinforceSpirit" | "forge.reinforceSpiritOneKey" | "spirit.reinforce" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let is_one_key = m == "forge.reinforceSpiritOneKey";
            let mat_ids = if is_one_key {
                Vec::new()
            } else {
                resolve_req_mat_ids(ctx.store, uid, req)
            };
            let (prev_lv, prev_exp, item_tid) = ctx
                .store
                .get_player(uid)
                .and_then(|p| p.peek_item_anywhere(item_id).ok())
                .map(|(it, _)| {
                    let lv = it
                        .va_item_text
                        .get("reinforce_level")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(1)
                        .max(1) as u32;
                    let exp = it
                        .va_item_text
                        .get("reinforce_exp")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    (lv, exp, it.item_template_id)
                })
                .unwrap_or((1, 0, 205_001));
            let spirit_coin_exp = if is_one_key {
                let up_levels =
                    match parse_optional_positive_u32(arg_val(req, 1), "invalid_spirit_exp") {
                        Ok(Some(n)) => n.clamp(1, 149),
                        Ok(None) => 1,
                        Err(code) => return rpc_err(code),
                    };
                let curve_id = gserver_player::PlayerProfile::spirit_exp_curve_id(item_tid);
                if let Some(curve) = gserver_data::authentic_exp_curve(curve_id) {
                    let target_lv = prev_lv.saturating_add(up_levels).min(curve.max_level());
                    let cur_floor = prev_exp.max(curve.total_exp_for_level(prev_lv));
                    curve
                        .total_exp_for_level(target_lv)
                        .saturating_sub(cur_floor)
                        .max(1)
                } else {
                    u64::from(up_levels) * 1_000
                }
            } else if mat_ids.is_empty() {
                match parse_optional_positive_u32(arg_val(req, 1), "invalid_spirit_exp") {
                    Ok(Some(n)) => u64::from(n),
                    Ok(None) => 100,
                    Err(code) => return rpc_err(code),
                }
            } else {
                0
            };
            ctx.mutate_sync(
                |p| {
                    let out =
                        p.reinforce_spirit_vnsg2(item_id, &mat_ids, spirit_coin_exp, now_ts)?;
                    let d = out.bag_deltas.clone();
                    Ok((d, out))
                },
                |_, out| {
                    vmap!(
                        "ret" => "ok",
                        "level" => out.level as i32,
                        "upLevel" => out.level.saturating_sub(prev_lv) as i32,
                        "exp" => out.exp as i32,
                        "total_exp" => out.total_exp as i32,
                    )
                },
            )
        }

        "exploreSoul.getInfo" => ctx.read_profile(|p| {
            let get_i32 = |k: &str, def: u64| {
                p.raffle_state
                    .get(k)
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(def) as i32
            };
            let cur_tid = get_i32("spirit_npc", 1).clamp(1, 5);
            let call_count = get_i32("spirit_call_count", 0);
            vmap!(
                "passTids" => Value::dense_array((1..=5).map(Value::Int).collect()),
                "points" => get_i32("spirit_points", 0),
                "failTid" => 0,
                "curTid" => cur_tid,
                "curAttackTid" => 0,
                "attackBeginTime" => 0,
                "count" => get_i32("spirit_count", 1),
                "callCount" => call_count,
                "use_free_count" => get_i32("spirit_use_free", 0),
                "npc" => cur_tid,
                "gold_times" => call_count,
            )
        }),

        "exploreSoul.call" => {
            let call_id = arg_val(req, 0)
                .and_then(Value::as_i64)
                .unwrap_or(4)
                .clamp(1, 5) as u32;
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, 200, now_ts)?;
                    p.raffle_state
                        .insert("spirit_npc".into(), PlayerJson::from(call_id));
                    let cc = p
                        .raffle_state
                        .get("spirit_call_count")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0)
                        .saturating_add(1);
                    p.raffle_state
                        .insert("spirit_call_count".into(), PlayerJson::from(cc));
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "exploreSoul.attack" => {
            let gp = ctx
                .gameplay
                .players_map(ctx.is_tm)
                .get(&uid)
                .cloned()
                .unwrap_or_else(|| {
                    let p = ctx.store.get_player(uid).expect("exists");
                    gserver_gameplay::state_sync::profile_to_gameplay_state_with_store(
                        p,
                        Some(ctx.data_store),
                    )
                });
            let team1 = gserver_gameplay::battle_copy::extract_player_combat_units(&gp);
            let team2 =
                gserver_gameplay::battle_copy::build_stage_team2(300_000, 9_300_000, gp.level);
            let u1 = gserver_gameplay::battle_copy::build_user_battle_dto(
                uid,
                &gp.uname,
                gp.level,
                gp.vip,
                gp.fight_force(),
                gp.utid,
            );
            let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                0,
                "PreySpirit",
                gp.level,
                0,
                100_000,
                109,
            );
            let dto = gserver_gameplay::battle_copy::build_attack_server_dto(
                300_000,
                true,
                &team1,
                &team2,
                u1,
                u2,
                &[],
            );
            rpc_ok(dto_to_amf3(&dto, false))
        }

        "exploreSoul.pass" => {
            let is_win = !matches!(arg_val(req, 0), Some(Value::Bool(false)));
            ctx.read_profile(|p| {
                let cur_tid = p
                    .raffle_state
                    .get("spirit_npc")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(1)
                    .clamp(1, 5) as i32;
                vmap!("result" => is_win, "nextTid" => cur_tid)
            })
        }

        "exploreSoul.exploreNums" => {
            let req_num =
                match parse_optional_positive_u32(arg_val(req, 0), "invalid_explore_count") {
                    Ok(Some(n)) => n.min(20),
                    Ok(None) => 20,
                    Err(code) => return rpc_err(code),
                };
            let is_guanyu = matches!(arg_val(req, 1), Some(Value::Bool(true)));
            ctx.mutate_sync(
                |p| {
                    let max_grids = p.inventory.grid_max_num.get(&BagType::Spirit).copied().unwrap_or_else(|| BagType::Spirit.default_max_grids());
                    let used = p.inventory.bags.get(&BagType::Spirit).map_or(0, |b| b.len() as u32);
                    let actual = req_num.min(max_grids.saturating_sub(used)).max(1);
                    let mut st = (p.raffle_state.get("spirit_npc").and_then(PlayerJson::as_u64).unwrap_or(1) as u32).clamp(1, 5);
                    let mut explore_list = Vec::with_capacity(actual as usize);
                    for _ in 0..actual {
                        if is_guanyu && st < 4 { st = 4; }
                        explore_list.push(Value::Int(st as i32));
                        st = if st >= 5 { 1 } else { st + 1 };
                    }
                    let out = p.explore_soul(actual, false, false, now_ts)?;
                    let cnt = p.raffle_state.get("spirit_count").and_then(PlayerJson::as_u64).unwrap_or(0).saturating_add(u64::from(actual));
                    p.raffle_state.insert("spirit_count".into(), PlayerJson::from(cnt));
                    let use_free = p.raffle_state.get("spirit_use_free").and_then(PlayerJson::as_u64).unwrap_or(0);
                    let d = out.bag_deltas.clone();
                    Ok((d, (out, use_free, explore_list)))
                },
                |_, (out, use_free, explore_list)| {
                    let drop_arr: Vec<Value> = out
                        .created_spirits
                        .iter()
                        .map(|i| vmap!("item" => Value::map([(i.item_template_id.to_string(), Value::Int(1))])))
                        .collect();
                    vmap!(
                        "cost" => Value::dense_array(vec![Value::dense_array(vec![Value::Int(1), u64_to_amf3(out.copper_spent)])]),
                        "useFreeCount" => use_free as i32,
                        "nextTid" => out.npc_stage as i32,
                        "drop" => Value::dense_array(drop_arr),
                        "autoCallNum" => 0,
                        "exploreList" => Value::dense_array(explore_list),
                    )
                },
            )
        }

        "exploreSoul.explore"
        | "exploreSoul.quickExplore"
        | "exploreSoul.huntSoul"
        | "exploreSoul.callHighNpc" => {
            let quick = m == "exploreSoul.quickExplore";
            let use_gold = m == "exploreSoul.callHighNpc";
            let times = if quick {
                5
            } else {
                match parse_optional_positive_u32(arg_val(req, 0), "invalid_explore_count") {
                    Ok(Some(n)) => n.min(10),
                    Ok(None) => 1,
                    Err(code) => return rpc_err(code),
                }
            };
            ctx.mutate_sync(
                |p| {
                    let out = p.explore_soul(times, quick, use_gold, now_ts)?;
                    let cnt = p.raffle_state.get("spirit_count").and_then(PlayerJson::as_u64).unwrap_or(0).saturating_add(u64::from(times));
                    p.raffle_state.insert("spirit_count".into(), PlayerJson::from(cnt));
                    let use_free = p.raffle_state.get("spirit_use_free").and_then(PlayerJson::as_u64).unwrap_or(0).saturating_add(1).min(5);
                    p.raffle_state.insert("spirit_use_free".into(), PlayerJson::from(use_free));
                    let d = out.bag_deltas.clone();
                    Ok((d, (out, use_free)))
                },
                |_, (out, use_free)| {
                    let items_arr: Vec<Value> = out.created_spirits.iter().map(|i| Value::Int(i.item_template_id as i32)).collect();
                    let mut drop_map: BTreeMap<String, i32> = BTreeMap::new();
                    for sp in &out.created_spirits {
                        *drop_map.entry(sp.item_template_id.to_string()).or_insert(0) += 1;
                    }
                    let drop_dto = vmap!("item" => Value::map(drop_map.into_iter().map(|(k, v)| (k, Value::Int(v)))));
                    vmap!(
                        "ret" => "ok",
                        "nextTid" => out.npc_stage as i32,
                        "useFreeCount" => use_free as i32,
                        "drop" => drop_dto.clone(),
                        "dropRet" => drop_dto,
                        "cost" => Value::empty_array(),
                        "explore" => Value::empty_array(),
                        "quailtyNum" => Value::empty_array(),
                        "npc" => out.npc_stage as i32,
                        "spirit_coin" => out.spirit_coin_gained,
                        "items" => Value::dense_array(items_arr),
                    )
                },
            )
        }

        "mine.getSelfInfo" | "worldMine.getMyInfo" => {
            let (state_key, is_cs) = mine_state_key(m);
            let settle_pushes = settle_expired_mine_captures_if_needed(
                ctx.store,
                ctx.gameplay,
                uid,
                is_tm,
                state_key,
                now_ts,
            );
            let Some(caller_snapshot) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            let shared_pits = load_shared_mine_pits(
                ctx.store,
                is_cs,
                is_tm,
                now_ts,
                Some((caller_snapshot, state_key)),
            );
            let self_arr: Vec<Value> = shared_pits
                .values()
                .filter(|pit| pit.get("occupant_uid").and_then(PlayerJson::as_u64) == Some(uid))
                .map(|pit| {
                    build_shared_mine_pit_dto(ctx.store, ctx.gameplay, pit, is_cs, state_key)
                })
                .collect();
            let ret = if is_cs {
                vmap!("teamId" => 1, "room_id" => 1, "selfInfo" => Value::dense_array(self_arr))
            } else {
                vmap!("selfInfo" => Value::dense_array(self_arr))
            };
            rpc_ok_with_pushes(ret, settle_pushes)
        }
        _ => None,
    }
}
