use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let _ = (uid, is_tm, now_ts);
    if let Some(sub) = m.strip_prefix("animalCopy.") {
        let state_key = if is_tm {
            "animal_copy_state_tm"
        } else {
            "animal_copy_state_main"
        };
        return match sub {
            "getInfo" => ctx.read_profile(|p| {
                let st = p13_load_state(p, state_key);
                let get_i = |k: &str, d: i32| {
                    st.get(k)
                        .and_then(PlayerJson::as_i64)
                        .map_or(d, |v| v as i32)
                };
                let va_box = st
                    .get("va_box")
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array);
                vmap!(
                    "reset_num" => get_i("reset_num", 0),
                    "challenge_num" => get_i("challenge_num", 5),
                    "pass_layer" => get_i("pass_layer", 0),
                    "cur_layer" => get_i("cur_layer", 1),
                    "cur_pos" => get_i("cur_pos", 0),
                    "challenge_buy_num" => get_i("challenge_buy_num", 0),
                    "va_box" => va_box,
                    "is_skip" => get_i("is_skip", 0),
                )
            }),
            "enterLayerEnemy" => {
                let layer = arg_i64(req, 0).unwrap_or(1) as u32;
                if !(1..=4).contains(&layer) {
                    return rpc_err("invalid_animal_layer");
                }
                let Some(snap) = ctx.store.get_player(uid) else {
                    return rpc_err("player_missing");
                };
                let st = p13_state_ref(snap, state_key);
                let pass_layer = st
                    .and_then(|m| m.get("pass_layer"))
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0) as u32;
                if layer > pass_layer + 1 {
                    return rpc_err("animal_layer_locked");
                }
                let layer_key = layer.to_string();
                let passed_slice = st
                    .and_then(|m| m.get("passed_nodes"))
                    .and_then(|m| m.get(&layer_key))
                    .and_then(PlayerJson::as_array);
                let entries: Vec<(String, Value)> = (1..=12u32)
                    .map(|pos| {
                        let is_pass = i32::from(
                            passed_slice
                                .is_some_and(|arr| arr.iter().any(|v| v.as_u64() == Some(u64::from(pos)))),
                        );
                        let max_hp = (1_500 + layer * 1_000 + pos * 250) as i32;
                        let cur_hp = if is_pass == 1 { 0 } else { max_hp };
                        (
                            pos.to_string(),
                            vmap!(
                                "pos" => pos as i32,
                                "layer" => layer as i32,
                                "is_pass" => is_pass,
                                "max_hp" => max_hp,
                                "cur_hp" => cur_hp,
                                "va_extra" => vmap!(
                                    "uid" => (930_000 + layer * 100 + pos) as i32,
                                    "uname" => format!("ThầnThúVệ_{layer}_{pos}"),
                                    "utid" => 1,
                                    "dress_id" => 0,
                                    "level" => (layer * 10 + pos * 2) as i32,
                                    "quality" => 5,
                                    "vip" => 3,
                                    "fight_force" => u64::from(layer) * 10_000 + u64::from(pos) * 2_000,
                                    "server_id" => 1,
                                ),
                            ),
                        )
                    })
                    .collect();
                rpc_ok(Value::map(entries))
            }
            "attack" => {
                let layer = arg_i64(req, 0).unwrap_or(1) as u32;
                let pos = arg_i64(req, 1).unwrap_or(1) as u32;
                if !(1..=4).contains(&layer) || !(1..=12).contains(&pos) {
                    return rpc_err("invalid_animal_target");
                }
                let Some((atk, st)) = p13_prepare_attacker(ctx, state_key) else {
                    return rpc_err("player_missing");
                };
                let PreparedAttacker { team1, u1, .. } = atk;
                let pass_layer = st
                    .get("pass_layer")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0) as u32;
                if layer > pass_layer + 1 {
                    return rpc_err("animal_layer_locked");
                }
                let challenge_num = st
                    .get("challenge_num")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(5);
                if challenge_num == 0 {
                    return rpc_err("no_challenge_times");
                }
                let passed_vec: Vec<u32> = st
                    .get("passed_nodes")
                    .and_then(|m| m.get(&layer.to_string()))
                    .and_then(PlayerJson::as_array)
                    .map(|a| {
                        a.iter()
                            .filter_map(PlayerJson::as_u64)
                            .map(|v| v as u32)
                            .collect()
                    })
                    .unwrap_or_default();
                let reachable = if passed_vec.is_empty() {
                    animal_copy_neighbors(0).contains(&pos)
                } else {
                    passed_vec.contains(&pos)
                        || passed_vec
                            .iter()
                            .any(|&pnode| animal_copy_neighbors(pnode).contains(&pos))
                };
                if !reachable {
                    return rpc_err("animal_pos_locked");
                }

                let strongh_id = 510_000 + layer * 100 + pos;
                let monster_lv = (layer * 6 + pos).max(1);
                let team2 = gserver_gameplay::battle_copy::build_stage_team2(
                    strongh_id,
                    93_000_000 + u64::from(layer * 100 + pos) * 10,
                    monster_lv,
                );
                let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                    0,
                    "Thần Thú Thủ Vệ",
                    monster_lv,
                    0,
                    u64::from(monster_lv) * 3_500,
                    0,
                );
                let brid = ctx.gameplay.copy.alloc_brid();
                let sim = gserver_gameplay::battle_copy::simulate_battle_with_extra(
                    brid,
                    false,
                    &team1,
                    &team2,
                    u1,
                    u2,
                    &[],
                    BTreeMap::new(),
                );
                ctx.gameplay.copy.record_battle(sim.clone());
                let is_win = sim.is_win;
                let rem_hp: i32 = if is_win {
                    0
                } else {
                    team2.iter().map(|u| u.max_hp as i32).sum::<i32>().max(1) / 2
                };
                let (raw_rep, zlib_rep) = sim.to_both_report_bytes();
                let fight_ret = Value::ByteArray(raw_rep);
                let battle_rec = Value::ByteArray(zlib_rep);

                ctx.mutate_sync(
                    |p| {
                        let mut pst = p13_load_state(p, state_key);
                        let mut delta = BagDelta::new();
                        if is_win {
                            let mut pnodes = passed_vec.clone();
                            if !pnodes.contains(&pos) {
                                pnodes.push(pos);
                            }
                            let nodes_root = pst
                                .entry("passed_nodes".into())
                                .or_insert_with(PlayerJson::empty_object)
                                .as_object_mut()
                                .expect("obj");
                            nodes_root.insert(
                                layer.to_string(),
                                PlayerJson::Array(
                                    pnodes.into_iter().map(PlayerJson::from).collect(),
                                ),
                            );
                            pst.insert("cur_layer".into(), PlayerJson::from(layer));
                            pst.insert("cur_pos".into(), PlayerJson::from(pos));
                            if pos >= 10 {
                                pst.insert(
                                    "pass_layer".into(),
                                    PlayerJson::from(pass_layer.max(layer)),
                                );
                            }
                            p.grant_currency(
                                CurrencyType::GodanimalCoin,
                                50 * u64::from(layer),
                                now_ts,
                            );
                            delta = p.add_item_with_delta(18_001, 2, now_ts)?.1;
                        } else {
                            pst.insert(
                                "challenge_num".into(),
                                PlayerJson::from(challenge_num.saturating_sub(1)),
                            );
                        }
                        p.va_config
                            .insert(state_key.into(), PlayerJson::Object(pst));
                        Ok((delta, ()))
                    },
                    |_, ()| {
                        vmap!(
                            "ret" => "ok",
                            "result" => i32::from(is_win),
                            "is_win" => is_win,
                            "cur_hp" => rem_hp,
                            "brid" => brid,
                            "battleRecord" => battle_rec,
                            "fightRet" => fight_ret,
                        )
                    },
                )
            }
            "openBox" => {
                let layer = arg_i64(req, 0).unwrap_or(1).clamp(1, 4) as u32;
                let times = arg_i64(req, 1).unwrap_or(1).clamp(1, 10) as u32;
                let pass_layer = {
                    let Some(snap) = ctx.store.get_player(uid) else {
                        return rpc_err("player_missing");
                    };
                    p13_state_ref(snap, state_key)
                        .and_then(|st| st.get("pass_layer"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0) as u32
                };
                if layer > pass_layer {
                    return rpc_err("animal_box_locked");
                }
                let qty = 5 * times;
                ctx.mutate_sync(
                    |p| {
                        let mut pst = p13_load_state(p, state_key);
                        let vbox = pst
                            .entry("va_box".into())
                            .or_insert_with(PlayerJson::empty_object)
                            .as_object_mut()
                            .expect("obj");
                        let prev = vbox
                            .get(&layer.to_string())
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0);
                        let next = prev.saturating_add(u64::from(times));
                        if next > 5 {
                            return Err(gserver_player::PlayerError::InvalidParameter(
                                "animal_box_limit".into(),
                            ));
                        }
                        let paid = next
                            .saturating_sub(1)
                            .saturating_sub(prev.saturating_sub(1));
                        if paid > 0 {
                            p.consume_currency(CurrencyType::Gold, 50 * paid, now_ts)?;
                        }
                        vbox.insert(layer.to_string(), PlayerJson::from(next));
                        p.va_config
                            .insert(state_key.into(), PlayerJson::Object(pst));
                        let (_, d) = p.add_item_with_delta(18_001, qty, now_ts)?;
                        Ok((d, ()))
                    },
                    |_, ()| {
                        vmap!(
                            "copper" => 0,
                            "item" => Value::map([("18001".to_string(), Value::Int(qty as i32))]),
                        )
                    },
                )
            }
            "reset" => ctx.mutate_sync_user(
                |p| {
                    let mut st = p13_load_state(p, state_key);
                    let r = st
                        .get("reset_num")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    if r >= 2 {
                        return Err(gserver_player::PlayerError::InvalidParameter(
                            "reset_limit".into(),
                        ));
                    }
                    if r > 0 {
                        p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                    }
                    st.insert("reset_num".into(), PlayerJson::from(r + 1));
                    st.insert("cur_layer".into(), PlayerJson::from(1u32));
                    st.insert("cur_pos".into(), PlayerJson::from(0u32));
                    st.insert("pass_layer".into(), PlayerJson::from(0u32));
                    st.insert("challenge_num".into(), PlayerJson::from(5u32));
                    st.insert("challenge_buy_num".into(), PlayerJson::from(0u32));
                    st.remove("va_box");
                    st.remove("passed_nodes");
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            ),
            "buyChallengeNum" => {
                let cnt = arg_i64(req, 0).unwrap_or(1).clamp(1, 20) as u64;
                ctx.mutate_sync_user(
                    |p| {
                        p.consume_currency(CurrencyType::Gold, 25 * cnt, now_ts)?;
                        let mut st = p13_load_state(p, state_key);
                        let cur = st
                            .get("challenge_num")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(5);
                        let bought = st
                            .get("challenge_buy_num")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0);
                        st.insert("challenge_num".into(), PlayerJson::from(cur + cnt));
                        st.insert("challenge_buy_num".into(), PlayerJson::from(bought + cnt));
                        p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                        Ok(())
                    },
                    |_, ()| Value::String("ok".into()),
                )
            }
            "setIsSkip" => {
                let skip = arg_i64(req, 0).unwrap_or(1).clamp(0, 1) as u32;
                ctx.mutate_quiet(|p| {
                    let mut st = p13_load_state(p, state_key);
                    st.insert("is_skip".into(), PlayerJson::from(skip));
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    Ok(Value::String("ok".into()))
                })
            }
            _ => None,
        };
    }

    None
}
