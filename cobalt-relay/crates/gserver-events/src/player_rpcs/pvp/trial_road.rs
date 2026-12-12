use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let _ = (uid, is_tm, now_ts);
    if let Some(sub) = m.strip_prefix("trialRoad.") {
        let state_key = if is_tm {
            "trial_road_state_tm"
        } else {
            "trial_road_state_main"
        };
        return match sub {
            "getInfo" => {
                let Some(p) = ctx.store.get_player(uid) else {
                    return rpc_err("player_missing");
                };
                if let Some(st) = p13_state_ref(p, state_key).filter(|st| st.contains_key("va_map"))
                {
                    return rpc_ok(build_trial_road_info_value(st, now_ts));
                }
                ctx.mutate_quiet(|p| {
                    let mut st = p13_load_state(p, state_key);
                    if !st.contains_key("va_map") {
                        st.insert("va_map".into(), build_trial_road_map_json(p.fc, p.level));
                        st.insert("hp".into(), PlayerJson::from(3u32));
                        st.insert(
                            "va_task".into(),
                            PlayerJson::Object(BTreeMap::from([
                                ("typeData".into(), PlayerJson::empty_object()),
                                ("rewardData".into(), PlayerJson::empty_object()),
                            ])),
                        );
                    }
                    let ret = build_trial_road_info_value(&st, now_ts);
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    Ok(ret)
                })
            }
            "getEnemyInfo" => {
                let road_id = arg_i64(req, 0).unwrap_or(1).clamp(1, 4) as u32;
                let pos = arg_i64(req, 1).unwrap_or(1).clamp(1, 3) as u32;
                ctx.read_profile(|p| {
                    let st = p13_load_state(p, state_key);
                    let node = st
                        .get("va_map")
                        .and_then(|m| m.get(&road_id.to_string()))
                        .and_then(|r| r.get(&pos.to_string()));
                    let htid = node
                        .and_then(|n| n.get("htid"))
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(10_001) as i32;
                    let ev = node
                        .and_then(|n| n.get("evolve_level"))
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(1) as i32;
                    let sc = node
                        .and_then(|n| n.get("score"))
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(100) as i32;
                    vmap!(
                        "errCode" => "ok",
                        "data" => vmap!(
                            "score" => sc,
                            "formation" => Value::map([(
                                "1".to_string(),
                                vmap!("htid" => htid, "evolve_level" => ev, "dress_id" => 1),
                            )]),
                        ),
                    )
                })
            }
            "attack" => {
                let road_id = arg_i64(req, 0).unwrap_or(1) as u32;
                let pos = arg_i64(req, 1).unwrap_or(1) as u32;
                if !(1..=4).contains(&road_id) || !(1..=3).contains(&pos) {
                    return rpc_err("invalid_trial_target");
                }
                let Some((atk, mut st)) = p13_prepare_attacker(ctx, state_key) else {
                    return rpc_err("player_missing");
                };
                let PreparedAttacker {
                    level: atk_lv,
                    fc: atk_fc,
                    team1,
                    u1,
                    ..
                } = atk;
                if !st.contains_key("va_map") {
                    st.insert("va_map".into(), build_trial_road_map_json(atk_fc, atk_lv));
                }
                let hp = st
                    .get("hp")
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(3)
                    .max(0) as u32;
                if hp == 0 {
                    return rpc_err("trial_no_hp");
                }
                let old_map_json = st
                    .get("va_map")
                    .map(sanitize_trial_road_map_json)
                    .unwrap_or_else(|| build_trial_road_map_json(atk_fc, atk_lv));
                let cur_pass = old_map_json
                    .get(&road_id.to_string())
                    .and_then(|r| r.get(&pos.to_string()))
                    .and_then(|n| n.get("is_pass"))
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                if cur_pass != 0 {
                    return rpc_err("trial_already_passed");
                }
                if pos > 1 {
                    let prev_pass = old_map_json
                        .get(&road_id.to_string())
                        .and_then(|r| r.get(&(pos - 1).to_string()))
                        .and_then(|n| n.get("is_pass"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    if prev_pass == 0 {
                        return rpc_err("trial_pos_locked");
                    }
                }

                let default_node_uid = u64::from(900_000 + road_id * 10 + pos);
                let node_uid_or_pid = old_map_json
                    .get(&road_id.to_string())
                    .and_then(|r| r.get(&pos.to_string()))
                    .and_then(|n| n.get("uid").or_else(|| n.get("pid")))
                    .and_then(PlayerJson::as_u64)
                    .filter(|&id| id != uid)
                    .unwrap_or(default_node_uid);
                let monster_lv = (road_id * 4 + pos * 3).max(1);
                let strongh_id = 520_000 + road_id * 100 + pos;
                let hid_base = 94_000_000 + u64::from(road_id * 10 + pos) * 10;
                let guard_name = format!("ThíLuyện_{road_id}_{pos}");
                let opp = build_pvp_combat_opponent(
                    ctx,
                    node_uid_or_pid,
                    hid_base,
                    PvpGuardFallback {
                        dto_uid: default_node_uid,
                        stronghold_id: strongh_id,
                        hid_base,
                        uname: &guard_name,
                        utid: None,
                        level: monster_lv,
                        fight_force: u64::from(monster_lv) * 3_000,
                        dress_id: 1,
                    },
                );
                let brid = ctx.gameplay.copy.alloc_brid();
                let sim = gserver_gameplay::battle_copy::simulate_battle_with_extra(
                    brid,
                    true,
                    &team1,
                    &opp.team,
                    u1,
                    opp.user_dto,
                    &[],
                    BTreeMap::new(),
                );
                ctx.gameplay.copy.record_battle(sim.clone());

                let is_win = sim.is_win;
                let prev_score = st.get("score").and_then(PlayerJson::as_i64).unwrap_or(0);
                let score_change: i32 = if is_win { 100 } else { -40 };
                let new_score = (prev_score + i64::from(score_change)).max(0) as i32;
                let new_hp = if is_win { hp } else { hp.saturating_sub(1) };

                let mut new_map_json = old_map_json.clone();
                if is_win {
                    if let Some(node) = new_map_json
                        .as_object_mut()
                        .and_then(|m| m.get_mut(&road_id.to_string()))
                        .and_then(PlayerJson::as_object_mut)
                        .and_then(|r| r.get_mut(&pos.to_string()))
                        .and_then(PlayerJson::as_object_mut)
                    {
                        node.insert("status".into(), PlayerJson::from(1u32));
                        node.insert("is_pass".into(), PlayerJson::from(1u32));
                    }
                }

                let mut task_obj = st
                    .get("va_task")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                let mut type_data = task_obj
                    .get("typeData")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                let read_cnt = |m: &BTreeMap<String, PlayerJson>, k: &str| {
                    m.get(k)
                        .and_then(|v| {
                            v.as_u64()
                                .or_else(|| v.get("num").and_then(PlayerJson::as_u64))
                        })
                        .unwrap_or(0)
                };
                let atk_cnt = read_cnt(&type_data, "1") + 1;
                type_data.insert(
                    "1".into(),
                    PlayerJson::Object(BTreeMap::from([("num".into(), PlayerJson::from(atk_cnt))])),
                );
                if is_win {
                    let win_cnt = read_cnt(&type_data, "2") + 1;
                    type_data.insert(
                        "2".into(),
                        PlayerJson::Object(BTreeMap::from([(
                            "num".into(),
                            PlayerJson::from(win_cnt),
                        )])),
                    );
                }
                task_obj.insert("typeData".into(), PlayerJson::Object(type_data.clone()));
                task_obj
                    .entry("rewardData".into())
                    .or_insert_with(|| PlayerJson::Array(Vec::new()));

                let mut records = st
                    .get("records")
                    .and_then(PlayerJson::as_array)
                    .map(<[PlayerJson]>::to_vec)
                    .unwrap_or_default();
                push_capped_history(
                    &mut records,
                    PlayerJson::Object(BTreeMap::from([
                        ("brid".into(), PlayerJson::from(brid)),
                        ("scoreChange".into(), PlayerJson::from(score_change)),
                        ("time".into(), PlayerJson::from(now_ts)),
                        ("result".into(), PlayerJson::from(i32::from(is_win))),
                    ])),
                );

                st.insert("score".into(), PlayerJson::from(new_score));
                st.insert("hp".into(), PlayerJson::from(new_hp));
                st.insert("attack_time".into(), PlayerJson::from(now_ts));
                st.insert("va_map".into(), new_map_json.clone());
                st.insert("va_task".into(), PlayerJson::Object(task_obj.clone()));
                st.insert("records".into(), PlayerJson::Array(records));

                let copper_gain = if is_win { 5_000u64 } else { 0 };
                if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    if copper_gain > 0 {
                        p.grant_currency(CurrencyType::Copper, copper_gain, now_ts);
                    }
                    Ok(())
                }) {
                    return rpc_err(map_player_err(e));
                }

                let (fight_ret, battle_zlib) = sim.to_both_report_bytes();
                let va_task_val = vmap!(
                    "typeData" => player_json_to_amf3(&PlayerJson::Object(type_data)),
                    "rewardData" => trial_road_reward_data_amf3(Some(&PlayerJson::Object(task_obj))),
                );
                ctx.finish_sync(
                    None,
                    &[],
                    copper_gain > 0,
                    Vec::new(),
                    Vec::new(),
                    false,
                    |_| {
                        vmap!(
                            "errCode" => "ok",
                            "result" => i32::from(is_win),
                            "is_win" => is_win,
                            "hp" => new_hp as i32,
                            "score" => new_score,
                            "scoreChange" => score_change,
                            "brid" => brid,
                            "battle" => Value::ByteArray(battle_zlib.clone()),
                            "battleRecord" => Value::ByteArray(battle_zlib),
                            "fightRet" => Value::ByteArray(fight_ret),
                            "addFirst" => 0,
                            "va_map_arr" => Value::dense_array(vec![
                                player_json_to_amf3(&old_map_json),
                                player_json_to_amf3(&new_map_json),
                            ]),
                            "va_task" => va_task_val,
                        )
                    },
                )
            }
            "refresh" | "repel" => {
                let is_repel = sub == "repel";
                ctx.mutate_sync_user(
                    |p| {
                        let mut st = p13_load_state(p, state_key);
                        if is_repel {
                            let rf = st
                                .get("repel_free_num")
                                .and_then(PlayerJson::as_u64)
                                .unwrap_or(0);
                            if rf == 0 {
                                st.insert("repel_free_num".into(), PlayerJson::from(1u32));
                            } else {
                                p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                                let pay = st
                                    .get("repel_pay_num")
                                    .and_then(PlayerJson::as_u64)
                                    .unwrap_or(0);
                                st.insert("repel_pay_num".into(), PlayerJson::from(pay + 1));
                            }
                            st.insert("hp".into(), PlayerJson::from(3u32));
                        } else {
                            let rf = st
                                .get("refresh_free_num")
                                .and_then(PlayerJson::as_u64)
                                .unwrap_or(0);
                            if rf == 0 {
                                st.insert("refresh_free_num".into(), PlayerJson::from(1u32));
                            } else {
                                p.consume_currency(CurrencyType::Gold, 20, now_ts)?;
                                st.insert("refresh_free_num".into(), PlayerJson::from(rf + 1));
                            }
                            st.insert("refresh_enemy_time".into(), PlayerJson::from(now_ts));
                        }
                        let map_json = build_trial_road_map_json(p.fc, p.level);
                        st.insert("va_map".into(), map_json.clone());
                        p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                        Ok(map_json)
                    },
                    |_, map_json| {
                        vmap!("errCode" => "ok", "va_map" => player_json_to_amf3(&map_json))
                    },
                )
            }
            "getTaskList" => ctx.read_profile(|p| {
                let st = p13_load_state(p, state_key);
                let td = st
                    .get("va_task")
                    .and_then(|t| t.get("typeData"))
                    .filter(|v| v.as_object().is_some_and(|m| !m.is_empty()))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array);
                let rd = trial_road_reward_data_amf3(st.get("va_task"));
                vmap!("errCode" => "ok", "va_task" => vmap!("typeData" => td, "rewardData" => rd))
            }),
            "recieveTaskReward" => {
                let task_id = arg_i64(req, 0).unwrap_or(0);
                if !(1..=20).contains(&task_id) {
                    return rpc_err("invalid_task_id");
                }
                let task_id = task_id as u32;
                ctx.mutate_sync_user(
                    |p| {
                        let mut st = p13_load_state(p, state_key);
                        let task_obj = st
                            .entry("va_task".into())
                            .or_insert_with(PlayerJson::empty_object)
                            .as_object_mut()
                            .expect("obj");
                        let total_progress: u64 = task_obj
                            .get("typeData")
                            .and_then(PlayerJson::as_object)
                            .map(|m| {
                                m.values()
                                    .filter_map(|v| {
                                        v.as_u64()
                                            .or_else(|| v.get("num").and_then(PlayerJson::as_u64))
                                    })
                                    .sum()
                            })
                            .unwrap_or(0);
                        if total_progress == 0 {
                            return Err(PlayerError::InvalidParameter("task_not_completed".into()));
                        }
                        let mut claimed: Vec<u32> = match task_obj.get("rewardData") {
                            Some(PlayerJson::Array(arr)) => arr
                                .iter()
                                .filter_map(PlayerJson::as_u64)
                                .map(|v| v as u32)
                                .collect(),
                            Some(PlayerJson::Object(map)) => {
                                map.keys().filter_map(|k| k.parse::<u32>().ok()).collect()
                            }
                            _ => Vec::new(),
                        };
                        if claimed.contains(&task_id) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        claimed.push(task_id);
                        task_obj.insert(
                            "rewardData".into(),
                            PlayerJson::Array(claimed.into_iter().map(PlayerJson::from).collect()),
                        );
                        p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                        p.grant_currency(CurrencyType::Copper, 10_000, now_ts);
                        Ok(())
                    },
                    |_, ()| Value::String("ok".into()),
                )
            }
            "getScoreRecord" => ctx.read_profile(|p| {
                p13_load_state(p, state_key)
                    .get("records")
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array)
            }),
            "getRankList" => {
                let mut rows: Vec<(i64, Value)> = ctx
                    .store
                    .all_players()
                    .map(|p| {
                        let sc = p13_load_state(p, state_key)
                            .get("score")
                            .and_then(PlayerJson::as_i64)
                            .unwrap_or(0);
                        (
                            sc,
                            vmap!(
                                "uid" => p.uid,
                                "pid" => p.pid.parse::<i64>().unwrap_or(p.uid as i64).max(0) as u64,
                                "server_id" => p.server_id as i32,
                                "uname" => p.uname.clone(),
                                "utid" => p.utid as i32,
                                "level" => p.level as i32,
                                "fight_force" => p.fc,
                                "score" => sc as i32,
                            ),
                        )
                    })
                    .collect();
                rows.sort_by_key(|a| std::cmp::Reverse(a.0));
                let my_rank = rows
                    .iter()
                    .position(|(_, v)| {
                        v.get_field("uid").and_then(Value::as_i64) == Some(uid as i64)
                    })
                    .map_or(1, |i| i + 1) as i32;
                let list: Vec<Value> = rows
                    .into_iter()
                    .enumerate()
                    .map(|(i, (_, mut v))| {
                        if let Value::Array { ref mut assoc, .. } = v {
                            assoc.push(("rank".into(), Value::Int((i + 1) as i32)));
                        }
                        v
                    })
                    .collect();
                rpc_ok(vmap!("myRank" => my_rank, "list" => Value::dense_array(list)))
            }
            "getRankEnemyInfo" => {
                let target_uid = arg_i64(req, 1)
                    .or_else(|| arg_i64(req, 0))
                    .unwrap_or(uid as i64)
                    .max(1) as u64;
                let target_p = resolve_player_by_uid_or_pid(ctx.store, target_uid)
                    .or_else(|| ctx.store.get_player(uid));
                let Some(tp) = target_p else {
                    return rpc_err("player_missing");
                };
                let dto = player_json_to_amf3(&tp.to_vnsg2_other_position_info());
                rpc_ok(vmap!("errCode" => "ok", "data" => dto))
            }
            _ => None,
        };
    }

    None
}
