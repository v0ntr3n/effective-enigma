use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    let _ = (uid, is_tm, now_ts, now_i64);
    match m {
        "mine.extend" | "worldMine.extend" => {
            let (state_key, is_cs) = mine_state_key(m);
            let page = arg_i64(req, 0).unwrap_or(1001).max(1) as u32;
            let position = arg_i64(req, 1).unwrap_or(1).clamp(1, 9) as u32;
            let key = format!("{page}_{position}");
            let mut extra = settle_expired_mine_captures_if_needed(
                ctx.store,
                ctx.gameplay,
                uid,
                is_tm,
                state_key,
                now_ts,
            );

            let mut shared_pits = {
                let Some(caller_ref) = ctx.store.get_player(uid) else {
                    return rpc_err("player_missing");
                };
                load_shared_mine_pits(ctx.store, is_cs, is_tm, now_ts, Some((caller_ref, state_key)))
            };
            let Some(mut pit) = shared_pits
                .get(&key)
                .filter(|pit| pit.get("occupant_uid").and_then(PlayerJson::as_u64) == Some(uid))
                .cloned()
            else {
                return rpc_ok_with_pushes(vmap!("ret" => "not_owner"), extra);
            };
            let cur_ext = pit.get("extend_num").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
            let max_ext = if is_cs {
                mine_cs_prop_spec(mine_cs_template_id(page, position)).3
            } else {
                2
            };
            if cur_ext >= max_ext {
                return rpc_ok_with_pushes(vmap!("ret" => "extend_limit"), extra);
            }
            let bt_out = pit.get("begin_time").and_then(PlayerJson::as_u64).unwrap_or(now_ts);
            let next_ext = cur_ext + 1;

            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                // Authentic `mine.db:mine_prop.longer_cost = 1|10~4|20` + `win_execution_cost = 14|5`.
                let gold_cost = if cur_ext == 0 { 10 } else { 20 };
                p.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
                p.consume_currency(CurrencyType::Execution, 5, now_ts)?;
                let mut st = p.va_config.get(state_key).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                let caps = st
                    .entry("captures".into())
                    .or_insert_with(PlayerJson::empty_object)
                    .as_object_mut()
                    .expect("object");
                let entry = caps
                    .entry(key.clone())
                    .or_insert_with(|| {
                        PlayerJson::Object(BTreeMap::from([
                            ("page".into(), PlayerJson::from(page)),
                            ("position".into(), PlayerJson::from(position)),
                            ("begin_time".into(), PlayerJson::from(bt_out)),
                        ]))
                    })
                    .as_object_mut()
                    .expect("object");
                entry.insert("extend_num".into(), PlayerJson::from(next_ext));
                p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                Ok(())
            }) {
                return rpc_err(map_player_err(e));
            }

            pit.insert("extend_num".into(), PlayerJson::from(next_ext));
            shared_pits.insert(key, pit);
            save_shared_mine_pits(ctx.store, is_cs, is_tm, &shared_pits, now_ts);

            let updated = ctx.store.get_player(uid).expect("exists");
            let bonus = mine_tech_bonus(updated.va_config.get(state_key));
            let dto = build_mine_capture_dto_ext(
                updated,
                ctx.gameplay,
                uid,
                is_cs,
                bonus,
                page as i32,
                position as i32,
                bt_out,
                0,
                next_ext as i32,
            );
            extra.push(mine_refresh_push(is_cs, is_tm, dto, now_i64));
            ctx.finish_sync(None, &[], true, extra, Vec::new(), false, |_| vmap!("ret" => "ok"))
        }

        "mine.getGuildMine" | "worldMine.getGuildMine" => {
            let (state_key, is_cs) = mine_state_key(m);
            let req_field = arg_i64(req, 0).unwrap_or(1);
            let Some(caller_snapshot) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            let eff_guild = caller_snapshot.guild_id.max(caller_snapshot.cross_guild_id);
            let shared_pits =
                load_shared_mine_pits(ctx.store, is_cs, is_tm, now_ts, Some((caller_snapshot, state_key)));
            let mut counts: BTreeMap<i64, i32> = BTreeMap::new();
            if eff_guild > 0 {
                for pit in shared_pits.values() {
                    if pit.get("guild_id").and_then(PlayerJson::as_u64) == Some(eff_guild) {
                        if let Some(page) = pit.get("page").and_then(PlayerJson::as_i64) {
                            if is_cs || (req_field == 2 && page >= 2000) || (req_field != 2 && page < 2000) {
                                *counts.entry(page).or_insert(0) += 1;
                            }
                        }
                    }
                }
            }
            rpc_ok(Value::Array {
                dense: Vec::new(),
                assoc: counts.into_iter().map(|(page, cnt)| (page.to_string(), Value::Int(cnt))).collect(),
            })
        }

        "mine.getMineByUid" | "worldMine.getMineByServerIdAndPid" => {
            let (state_key, is_cs) = mine_state_key(m);
            let target_arg = req.args.get(usize::from(is_cs));
            let target_pid_str = target_arg.and_then(|v| match v {
                Value::String(s) if !s.is_empty() && s != "0" => Some(s.clone()),
                _ => val_as_i64_loose(v).filter(|&n| n > 0).map(|n| n.to_string()),
            });
            let target_uid = target_arg
                .and_then(val_as_i64_loose)
                .filter(|&v| v > 0)
                .map(|v| v as u64)
                .or_else(|| target_pid_str.as_deref().and_then(|p| ctx.store.find_uid_by_pid(p)))
                .unwrap_or(uid);
            let seed = ctx.store.get_player(target_uid).or_else(|| ctx.store.get_player(uid));
            let shared_pits = load_shared_mine_pits(
                ctx.store,
                is_cs,
                is_tm,
                now_ts,
                seed.map(|p| (p, state_key)),
            );
            let mut arr = Vec::new();
            for pit in shared_pits.values() {
                let occ_uid = pit.get("occupant_uid").and_then(PlayerJson::as_u64).unwrap_or(0);
                let occ_pid = pit
                    .get("pid")
                    .and_then(PlayerJson::as_str)
                    .map(str::to_owned)
                    .or_else(|| pit.get("pid").and_then(PlayerJson::as_u64).map(|n| n.to_string()))
                    .unwrap_or_default();
                let pid_match = is_cs
                    && target_pid_str
                        .as_deref()
                        .is_some_and(|want| !occ_pid.is_empty() && occ_pid == want);
                if occ_uid == target_uid || pid_match {
                    arr.push(vmap!(
                        "page" => pit.get("page").and_then(PlayerJson::as_i64).unwrap_or(1001) as i32,
                        "position" => pit.get("position").and_then(PlayerJson::as_i64).unwrap_or(1) as i32,
                    ));
                }
            }
            rpc_ok(Value::dense_array(arr))
        }

        "worldMine.getFormationData" => {
            let target_uid = arg_i64(req, 2)
                .or_else(|| arg_i64(req, 1))
                .filter(|&v| v > 0)
                .map_or(uid, |v| v as u64);
            let p = ctx
                .store
                .get_player(target_uid)
                .or_else(|| ctx.store.find_uid_by_pid(&target_uid.to_string()).and_then(|u| ctx.store.get_player(u)))
                .or_else(|| ctx.store.get_player(uid))
                .expect("exists");
            rpc_ok(player_json_to_amf3(&p.to_vnsg2_other_position_info()))
        }

        "castle.levelUp" => ctx.mutate_sync_user(
            |p| {
                p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                let next_lv = (p.va_config.get("castle_level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32).saturating_add(1);
                p.set_user_config("castle_level", PlayerJson::from(next_lv))?;
                Ok(next_lv)
            },
            |_, lv| vmap!("ret" => "ok", "level" => lv as i32),
        ),

        "copy.fetchFresherReward" => {
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            let already_done = cur.va_config.get("fresher_reward_claimed").and_then(PlayerJson::as_bool) == Some(true)
                || cur.va_config.get("fresher_reward_index").and_then(PlayerJson::as_u64).unwrap_or(0) >= 2;
            if already_done {
                ctx.gameplay.copy.set_fresher_reward_index(uid, 2);
                return rpc_err("already_claimed");
            }
            ctx.mutate_sync(
                |p| {
                    p.grant_currency(CurrencyType::Gold, 500, now_ts);
                    p.grant_currency(CurrencyType::Copper, 50_000, now_ts);
                    let (_, delta) = p.add_item_with_delta(33_014, 1, now_ts)?;
                    p.set_user_config("fresher_reward_index", PlayerJson::from(2u32))?;
                    p.set_user_config("fresher_reward_claimed", PlayerJson::Bool(true))?;
                    Ok((delta, ()))
                },
                |_, ()| vmap!("ret" => "ok", "fresherRewardIndex" => 2, "gold" => 500, "copper" => 50_000),
            )
        }

        "activityStarPlayOpen.getInfo" => ctx.read_profile(|p| {
            if p.act_star_claimed.is_empty() {
                Value::empty_array()
            } else {
                Value::map(p.act_star_claimed.iter().map(|&id| (id.to_string(), Value::Bool(true))))
            }
        }),

        "activityStarPlayOpen.receiveGift" => {
            let Some(gift_id) = parse_positive_u32_arg(req.args.first()) else { return rpc_err("invalid_gift_id") };
            let Some(tier) = ACT_STAR_GIFT_TIERS.iter().find(|t| t.id == gift_id) else { return rpc_err("invalid_gift_id") };
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            if cur.act_star_claimed.contains(&gift_id) { return rpc_err("already_claimed"); }
            if cur.level < tier.req_level { return rpc_err("level_not_enough"); }

            ctx.mutate_sync(
                |p| {
                    if p.act_star_claimed.contains(&gift_id) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    if p.level < tier.req_level {
                        return Err(PlayerError::InvalidParameter("level_not_enough".into()));
                    }
                    if tier.gold > 0 { p.grant_currency(CurrencyType::Gold, tier.gold, now_ts); }
                    if tier.copper > 0 { p.grant_currency(CurrencyType::Copper, tier.copper, now_ts); }
                    let mut delta = BagDelta::new();
                    for &(tid, count) in tier.items {
                        delta.merge(p.add_item_with_delta(tid, count, now_ts)?.1);
                    }
                    p.act_star_claimed.push(gift_id);
                    p.act_star_claimed.sort_unstable();
                    p.act_star_claimed.dedup();
                    Ok((delta, ()))
                },
                |_, ()| {
                    let mut reward_triplets = Vec::new();
                    if tier.gold > 0 {
                        reward_triplets.push(Value::dense_array(vec![Value::Int(2), Value::Int(0), u64_to_amf3(tier.gold)]));
                    }
                    if tier.copper > 0 {
                        reward_triplets.push(Value::dense_array(vec![Value::Int(1), Value::Int(0), u64_to_amf3(tier.copper)]));
                    }
                    let mut item_drop_entries = Vec::new();
                    for &(tid, count) in tier.items {
                        reward_triplets.push(Value::dense_array(vec![Value::Int(4), Value::Int(tid as i32), Value::Int(count as i32)]));
                        item_drop_entries.push((tid.to_string(), Value::Int(count as i32)));
                    }
                    vmap!(
                        "ret" => "ok",
                        "id" => gift_id as i32,
                        "reward" => Value::dense_array(reward_triplets),
                        "drop" => vmap!("gold" => tier.gold, "copper" => tier.copper, "item" => Value::map(item_drop_entries)),
                    )
                },
            )
        }

        "activityStarPlaySignOpen.getInfo" => ctx.read_profile(|p| {
            let maked = if p.act_star_sign_claimed.is_empty() {
                Value::empty_array()
            } else {
                Value::map(p.act_star_sign_claimed.iter().map(|&lv| (lv.to_string(), Value::Bool(true))))
            };
            vmap!("maked" => maked)
        }),

        "activityStarPlaySignOpen.receiveReward" => {
            let Some(&(req_lv, gift_tid)) = parse_positive_u32_arg(req.args.first())
                .and_then(|lv| ACT_STAR_SIGN_TIERS.iter().find(|&&(t_lv, _)| t_lv == lv))
            else {
                return rpc_err("invalid_level_tier");
            };
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            if cur.act_star_sign_claimed.contains(&req_lv) { return rpc_err("already_claimed"); }
            if cur.level < req_lv { return rpc_err("level_not_enough"); }

            ctx.mutate_sync(
                |p| {
                    let (_, delta) = p.add_item_with_delta(gift_tid, 1, now_ts)?;
                    p.act_star_sign_claimed.push(req_lv);
                    p.act_star_sign_claimed.sort_unstable();
                    p.act_star_sign_claimed.dedup();
                    Ok((delta, ()))
                },
                |_, ()| {
                    vmap!(
                        "ret" => "ok",
                        "lv" => req_lv as i32,
                        "reward" => Value::dense_array(vec![
                            Value::dense_array(vec![Value::Int(4), Value::Int(gift_tid as i32), Value::Int(1)]),
                        ]),
                    )
                },
            )
        }

        "soulGeneral.getInfo" => ctx.read_profile(|p| {
            let today_key = gserver_player::logical_day_index(now_ts);
            let st = p.va_config.get("soul_general").and_then(PlayerJson::as_object);
            let get_i32 = |k: &str, def: i64| {
                st.and_then(|m| m.get(k)).and_then(PlayerJson::as_i64).unwrap_or(def) as i32
            };
            let same_day = st.and_then(|m| m.get("day_key")).and_then(PlayerJson::as_u64).unwrap_or(0) == today_key;
            let cur_id = get_i32("current_id", 1).clamp(1, 5);
            vmap!(
                "current_id" => cur_id,
                "free_refresh_num" => if same_day { get_i32("free_refresh_num", 0).max(0) } else { 0 },
                "buy_refresh_num" => if same_day { get_i32("buy_refresh_num", 0).max(0) } else { 0 },
                "attack_num" => if same_day { get_i32("attack_num", 0).max(0) } else { 0 },
                "buy_attack_num" => if same_day { get_i32("buy_attack_num", 0).max(0) } else { 0 },
                "skip" => get_i32("skip", 0).clamp(0, 1),
            )
        }),

        "soulGeneral.refresh" => ctx.mutate_sync_user(
            |p| {
                let today_key = gserver_player::logical_day_index(now_ts);
                let mut st = p
                    .va_config
                    .get("soul_general")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                if st.get("day_key").and_then(PlayerJson::as_u64).unwrap_or(0) != today_key {
                    st.insert("free_refresh_num".into(), PlayerJson::from(0u32));
                    st.insert("buy_refresh_num".into(), PlayerJson::from(0u32));
                    st.insert("attack_num".into(), PlayerJson::from(0u32));
                    st.insert("buy_attack_num".into(), PlayerJson::from(0u32));
                    st.insert("day_key".into(), PlayerJson::from(today_key));
                }
                let free_used = st.get("free_refresh_num").and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                let buy_used = st.get("buy_refresh_num").and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                let total_after = free_used.saturating_add(buy_used).saturating_add(1);
                if free_used < 5 {
                    st.insert("free_refresh_num".into(), PlayerJson::from(free_used + 1));
                } else {
                    // Authentic soul_generals.db::soul_generals_config.refresh_cost
                    let gold_cost = if buy_used < 5 {
                        50
                    } else if buy_used < 15 {
                        75
                    } else {
                        100
                    };
                    p.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
                    st.insert("buy_refresh_num".into(), PlayerJson::from(buy_used + 1));
                }
                // Authentic soul_generals.db::refresh_count = [10, 20, 30] guarantees Red (id=5)
                let next_id: u32 = if matches!(total_after, 10 | 20 | 30) {
                    5
                } else {
                    let seed = now_ts
                        .wrapping_mul(6364136223846793005)
                        .wrapping_add(u64::from(total_after).wrapping_mul(1442695040888963407))
                        .wrapping_add(uid);
                    let roll = (seed % 10_000) as u32;
                    if roll < 4300 {
                        1
                    } else if roll < 7100 {
                        2
                    } else if roll < 8700 {
                        3
                    } else if roll < 9600 {
                        4
                    } else {
                        5
                    }
                };
                st.insert("current_id".into(), PlayerJson::from(next_id));
                p.va_config.insert("soul_general".into(), PlayerJson::Object(st));
                Ok(next_id)
            },
            |_, next_id| vmap!("ret" => "ok", "newId" => next_id as i32, "current_id" => next_id as i32),
        ),

        "soulGeneral.buyAttackNum" => {
            let add_n = arg_i64(req, 0).unwrap_or(1).clamp(1, 50) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let today_key = gserver_player::logical_day_index(now_ts);
                    let mut st = p
                        .va_config
                        .get("soul_general")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    if st.get("day_key").and_then(PlayerJson::as_u64).unwrap_or(0) != today_key {
                        st.insert("free_refresh_num".into(), PlayerJson::from(0u32));
                        st.insert("buy_refresh_num".into(), PlayerJson::from(0u32));
                        st.insert("attack_num".into(), PlayerJson::from(0u32));
                        st.insert("buy_attack_num".into(), PlayerJson::from(0u32));
                        st.insert("day_key".into(), PlayerJson::from(today_key));
                    }
                    let prev = st.get("buy_attack_num").and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                    let gold_cost: u64 = (0..add_n)
                        .map(|i| (100 + u64::from(prev.saturating_add(i)) * 50).min(300))
                        .sum();
                    p.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
                    st.insert("buy_attack_num".into(), PlayerJson::from(prev.saturating_add(add_n)));
                    p.va_config.insert("soul_general".into(), PlayerJson::Object(st));
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "soulGeneral.setIsSkip" => {
            let skip = arg_i64(req, 0).unwrap_or(0).clamp(0, 1) as u32;
            ctx.mutate_quiet(|p| {
                let mut st = p
                    .va_config
                    .get("soul_general")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                st.insert("skip".into(), PlayerJson::from(skip));
                p.va_config.insert("soul_general".into(), PlayerJson::Object(st));
                Ok(Value::String("ok".into()))
            })
        }

        "soulGeneral.attack" => {
            let gp = ctx.gameplay.players_map(ctx.is_tm).get(&uid).cloned().unwrap_or_else(|| {
                let p = ctx.store.get_player(uid).expect("exists");
                gserver_gameplay::state_sync::profile_to_gameplay_state_with_store(p, Some(ctx.data_store))
            });
            let team1 = gserver_gameplay::battle_copy::extract_player_combat_units(&gp);
            let team2 = gserver_gameplay::battle_copy::build_stage_team2(300_000, 9_300_000, gp.level);
            let u1 = gserver_gameplay::battle_copy::build_user_battle_dto(
                uid, &gp.uname, gp.level, gp.vip, gp.fight_force(), gp.utid,
            );
            let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                0, "SoulGeneral", gp.level, 0, 100_000, 109,
            );
            let battle_dto = gserver_gameplay::battle_copy::build_attack_server_dto(
                300_000, true, &team1, &team2, u1, u2, &[],
            );
            let record_val = dto_to_amf3(&battle_dto, false)
                .get_field("fightStr")
                .cloned()
                .unwrap_or_else(|| Value::String(String::new()));
            ctx.mutate_sync(
                |p| {
                    let today_key = gserver_player::logical_day_index(now_ts);
                    let mut st = p
                        .va_config
                        .get("soul_general")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    if st.get("day_key").and_then(PlayerJson::as_u64).unwrap_or(0) != today_key {
                        st.insert("free_refresh_num".into(), PlayerJson::from(0u32));
                        st.insert("buy_refresh_num".into(), PlayerJson::from(0u32));
                        st.insert("attack_num".into(), PlayerJson::from(0u32));
                        st.insert("buy_attack_num".into(), PlayerJson::from(0u32));
                        st.insert("day_key".into(), PlayerJson::from(today_key));
                    }
                    let atk = st.get("attack_num").and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                    let buy_atk = st.get("buy_attack_num").and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                    if atk >= 3u32.saturating_add(buy_atk) {
                        return Err(PlayerError::InvalidParameter("soul_general_no_attack_times".into()));
                    }
                    let cur = st.get("current_id").and_then(PlayerJson::as_i64).unwrap_or(1).clamp(1, 5) as u32;
                    let next_id = (cur % 5) + 1;
                    st.insert("attack_num".into(), PlayerJson::from(atk + 1));
                    st.insert("current_id".into(), PlayerJson::from(next_id));
                    p.va_config.insert("soul_general".into(), PlayerJson::Object(st));

                    let copper = u64::from(cur) * 20_000;
                    p.grant_currency(CurrencyType::Copper, copper, now_ts);
                    // Authentic soul_generals.db show_drops1 (<125) / show_drops2 (>=125)
                    let mut delta = BagDelta::new();
                    let mut drop_items: Vec<(u32, u32)> = vec![
                        (10_043, cur.saturating_mul(10)),
                        (10_044, cur.saturating_mul(5)),
                    ];
                    if p.level >= 125 {
                        drop_items.push((19_034, cur.saturating_mul(2)));
                        drop_items.push((19_035, cur.saturating_mul(2)));
                        drop_items.push((19_094, cur));
                        drop_items.push((19_095, cur));
                    }
                    for &(tid, qty) in &drop_items {
                        delta.merge(p.add_item_with_delta(tid, qty, now_ts)?.1);
                    }
                    Ok((delta, (next_id, copper, drop_items)))
                },
                |_, (next_id, copper, drop_items)| {
                    let item_map: Vec<(String, Value)> = drop_items
                        .into_iter()
                        .map(|(tid, qty)| (tid.to_string(), Value::Int(qty as i32)))
                        .collect();
                    vmap!(
                        "ret" => "ok",
                        "state" => 1,
                        "curId" => next_id as i32,
                        "record" => record_val,
                        "drop" => vmap!("copper" => copper as i32, "item" => Value::Array { assoc: item_map, dense: Vec::new() }),
                    )
                },
            )
        }

        "generalBook.getInfo" => ctx.read_profile(|p| {


            let books = p.va_config.get("general_book").and_then(PlayerJson::as_object);
            Value::map((1..=3u32).map(|book_id| {
                let k = book_id.to_string();
                let sub = books.and_then(|m| m.get(&k)).and_then(PlayerJson::as_object);
                let lv = sub
                    .and_then(|s| s.get("level"))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0)
                    .max(0) as i32;
                let total_exp = sub
                    .and_then(|s| s.get("total_exp"))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0)
                    .max(0) as i32;
                let star_exp = sub
                    .and_then(|s| s.get("star_exp"))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array);
                (
                    k,
                    vmap!("level" => lv, "total_exp" => total_exp, "star_exp" => star_exp),
                )
            }))
        }),
        _ => None,
    }
}
