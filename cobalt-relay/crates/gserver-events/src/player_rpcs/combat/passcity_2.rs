use super::*;

pub(super) fn try_handle(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    sub: &str,
    state_key: &str,
) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let _ = (uid, is_tm, now_ts, req, state_key);
    match sub {
        "attackEliteNPC" | "passEliteNPC" => {
            let Some((atk, st)) = p13_prepare_attacker(ctx, state_key) else {
                return rpc_err("player_missing");
            };
            let PreparedAttacker { team1, u1, .. } = atk;
            let max_layer = st
                .get("max_layer")
                .and_then(PlayerJson::as_u64)
                .unwrap_or(0) as u32;
            let elite_cur = st
                .get("elite_cur_layer")
                .and_then(PlayerJson::as_u64)
                .unwrap_or(0) as u32;
            let elite_max = ((max_layer / 6).max(u32::from(max_layer > 0))).min(20);
            let req_elite = arg_i64(req, 0)
                .filter(|&v| v > 0)
                .map(|v| {
                    let u = v as u32;
                    if u > 40_000 {
                        u - 40_000
                    } else {
                        u
                    }
                })
                .unwrap_or_else(|| elite_cur.saturating_add(1));
            if req_elite == 0
                || req_elite > 20
                || req_elite > elite_cur.saturating_add(1)
                || req_elite > elite_max.max(1)
                || max_layer == 0
            {
                return rpc_err("passcity_elite_locked");
            }
            let strongh_id = 40_000 + req_elite;
            let monster_lv = (req_elite * 5).max(1);
            let team2 = gserver_gameplay::battle_copy::build_stage_team2(
                strongh_id,
                91_500_000 + u64::from(req_elite) * 10,
                monster_lv,
            );
            let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                0,
                "Tinh Anh Thủ Quan",
                monster_lv,
                0,
                u64::from(req_elite) * 15_000,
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
            if sub == "attackEliteNPC" {
                return rpc_ok(p13_enrich_attack_amf3(
                    &sim,
                    vec![("elite_id", Value::Int(req_elite as i32))],
                ));
            }
            let is_win = sim.is_win;
            let (raw_rep, zlib_rep) = sim.to_both_report_bytes();
            let fight_ret = Value::ByteArray(raw_rep);
            let battle_rec = Value::ByteArray(zlib_rep);
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    if is_win {
                        let mut pst = p13_load_state(p, state_key);
                        let used = pst
                            .get("elite_attack_num")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0);
                        let bought = pst
                            .get("elite_buy_attack_num")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0);
                        if used >= 3 + bought {
                            return Err(gserver_player::PlayerError::InvalidParameter(
                                "no_attack_times".into(),
                            ));
                        }
                        pst.insert(
                            "elite_cur_layer".into(),
                            PlayerJson::from(req_elite.max(elite_cur)),
                        );
                        pst.insert("elite_attack_num".into(), PlayerJson::from(used + 1));
                        p.va_config
                            .insert(state_key.into(), PlayerJson::Object(pst));
                        delta = p.add_item_with_delta(19_033, 6, now_ts)?.1;
                    }
                    Ok((delta, ()))
                },
                |_, ()| {
                    vmap!(
                        "ret" => "ok",
                        "is_win" => is_win,
                        "battle_Result" => i32::from(is_win),
                        "battle_result" => i32::from(is_win),
                        "drop" => if is_win {
                            Value::dense_array(vec![Value::dense_array(vec![
                                Value::Int(4),
                                Value::Int(19_033),
                                Value::Int(6),
                            ])])
                        } else {
                            Value::empty_array()
                        },
                        "brid" => brid,
                        "fightRet" => fight_ret,
                        "battleRecord" => battle_rec,
                    )
                },
            )
        }

        "endBattle" => ctx.mutate_quiet(|p| {
            let mut st = p13_load_state(p, state_key);
            st.insert("stage".into(), PlayerJson::from(2u32));
            st.insert("now_layer".into(), PlayerJson::from(0u32));
            st.insert("end_layer".into(), PlayerJson::from(0u32));
            st.remove("opened_boxes");
            st.remove("hero_hp");
            st.remove("hero_rage");
            p.va_config.insert(state_key.into(), PlayerJson::Object(st));
            Ok(vmap!(
                "end_reward" => Value::empty_array(),
                "attack_drop" => Value::empty_array(),
                "box_drop" => Value::empty_array(),
                "attack_reward" => Value::empty_array(),
            ))
        }),

        "sweep" | "sweepByAssistant" => {
            let is_assist = sub == "sweepByAssistant";
            let (now_layer, max_layer) = {
                let Some(snap) = ctx.store.get_player(uid) else {
                    return rpc_err("player_missing");
                };
                let st = p13_state_ref(snap, state_key);
                (
                    st.and_then(|s| s.get("now_layer"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0),
                    st.and_then(|s| s.get("max_layer"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0),
                )
            };
            if max_layer == 0 {
                return rpc_err("passcity_not_cleared");
            }
            if now_layer >= max_layer {
                return rpc_err("already_swept");
            }
            let swept_layers = max_layer - now_layer;
            let pet_coin = 30 * swept_layers;
            let copper = 3_000 * swept_layers;
            ctx.mutate_sync_user(
                |p| {
                    let mut pst = p13_load_state(p, state_key);
                    pst.insert("now_layer".into(), PlayerJson::from(max_layer));
                    let mut opened: Vec<u64> = pst
                        .get("opened_boxes")
                        .and_then(PlayerJson::as_array)
                        .map(|a| a.iter().filter_map(PlayerJson::as_u64).collect())
                        .unwrap_or_default();
                    for fl in (6..=max_layer).step_by(6) {
                        if !opened.contains(&fl) {
                            opened.push(fl);
                        }
                    }
                    pst.insert(
                        "opened_boxes".into(),
                        PlayerJson::Array(opened.into_iter().map(PlayerJson::from).collect()),
                    );
                    p.va_config
                        .insert(state_key.into(), PlayerJson::Object(pst));
                    p.grant_currency(CurrencyType::PetCoin, pet_coin, now_ts);
                    p.grant_currency(CurrencyType::Copper, copper, now_ts);
                    Ok(())
                },
                |_, ()| {
                    let reward_arr = Value::dense_array(vec![
                        Value::dense_array(vec![
                            Value::Int(28),
                            Value::Int(0),
                            u64_to_amf3(pet_coin),
                        ]),
                        Value::dense_array(vec![Value::Int(1), Value::Int(0), u64_to_amf3(copper)]),
                    ]);
                    if is_assist {
                        vmap!("today" => 1, "yesterday" => 0, "reward" => reward_arr)
                    } else {
                        vmap!(
                            "ret" => "ok",
                            "point" => max_layer as i32,
                            "layer_drop" => reward_arr,
                            "box_drop" => Value::empty_array(),
                        )
                    }
                },
            )
        }

        "sweepEliteNPC" | "sweepEliteNpcByAssistant" => {
            let is_assist = sub == "sweepEliteNpcByAssistant";
            let cnt = arg_i64(req, 1)
                .or_else(|| arg_i64(req, 0))
                .unwrap_or(1)
                .clamp(1, 10) as u32;
            let (elite_cur, elite_used, elite_bought) = {
                let Some(snap) = ctx.store.get_player(uid) else {
                    return rpc_err("player_missing");
                };
                let st = p13_state_ref(snap, state_key);
                (
                    st.and_then(|s| s.get("elite_cur_layer"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0),
                    st.and_then(|s| s.get("elite_attack_num"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0),
                    st.and_then(|s| s.get("elite_buy_attack_num"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0),
                )
            };
            if elite_cur == 0 {
                return rpc_err("passcity_elite_not_cleared");
            }
            let rem = (3 + elite_bought).saturating_sub(elite_used);
            if rem == 0 {
                return rpc_err("no_attack_times");
            }
            let actual = cnt.min(rem as u32);
            ctx.mutate_sync(
                |p| {
                    let mut pst = p13_load_state(p, state_key);
                    pst.insert(
                        "elite_attack_num".into(),
                        PlayerJson::from(elite_used + u64::from(actual)),
                    );
                    p.va_config
                        .insert(state_key.into(), PlayerJson::Object(pst));
                    let (_, d) = p.add_item_with_delta(19_033, 6 * actual, now_ts)?;
                    Ok((d, ()))
                },
                |_, ()| {
                    let drop = Value::dense_array(vec![Value::dense_array(vec![
                        Value::Int(4),
                        Value::Int(19_033),
                        Value::Int((6 * actual) as i32),
                    ])]);
                    if is_assist {
                        vmap!("num" => actual as i32, "gold" => 0, "drop" => drop)
                    } else {
                        vmap!("ret" => "ok", "drop" => drop)
                    }
                },
            )
        }
        _ => None,
    }
}
