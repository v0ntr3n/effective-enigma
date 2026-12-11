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
        "getInfo" => ctx.read_profile(|p| build_passcity_info_value(p, state_key)),

        "gotoBattle" => {
            let pos_arg = arg_val(req, 0).cloned();
            let req_begin = arg_i64(req, 1).filter(|&v| v >= 0).map(|v| v as u64);
            ctx.mutate_quiet(|p| {
                let mut st = p13_load_state(p, state_key);
                let cur_atk = st
                    .get("attack_num")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                let buy_atk = st
                    .get("buy_attack_num")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                if cur_atk > buy_atk {
                    return Err(gserver_player::PlayerError::InvalidParameter(
                        "no_attack_times".into(),
                    ));
                }
                let max_layer = st
                    .get("max_layer")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                let saved_begin = st
                    .get("begin_layer")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                let begin = req_begin.unwrap_or(saved_begin).min(max_layer);
                if let Some(ref pv) = pos_arg {
                    let pos_ids: Vec<PlayerJson> = value_as_list(pv)
                        .into_iter()
                        .filter_map(val_as_i64_loose)
                        .map(PlayerJson::from)
                        .collect();
                    if !pos_ids.is_empty() {
                        st.insert("va_position".into(), PlayerJson::Array(pos_ids));
                    }
                }
                st.insert("stage".into(), PlayerJson::from(1u32));
                st.insert("attack_num".into(), PlayerJson::from(cur_atk + 1));
                st.insert("begin_layer".into(), PlayerJson::from(begin));
                st.insert("now_layer".into(), PlayerJson::from(begin));
                st.insert("end_layer".into(), PlayerJson::from(0u32));
                st.remove("opened_boxes");
                st.remove("hero_hp");
                st.remove("hero_rage");
                st.remove("last_sim_layer");
                st.remove("last_sim_win");
                p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                Ok(build_passcity_info_value(p, state_key))
            })
        }

        "changePosition" => {
            let pos_val = arg_val(req, 0).cloned().unwrap_or_else(Value::empty_array);
            ctx.mutate_quiet(|p| {
                let mut st = p13_load_state(p, state_key);
                let pos_ids: Vec<PlayerJson> = value_as_list(&pos_val)
                    .into_iter()
                    .filter_map(val_as_i64_loose)
                    .map(PlayerJson::from)
                    .collect();
                st.insert("va_position".into(), PlayerJson::Array(pos_ids));
                p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                Ok(Value::String("ok".into()))
            })
        }

        "recover" => ctx.mutate_sync_user(
            |p| {
                let mut st = p13_load_state(p, state_key);
                let free_used = st
                    .get("recover_num_free")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                if free_used == 0 {
                    st.insert("recover_num_free".into(), PlayerJson::from(1u32));
                } else {
                    p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                    let paid = st
                        .get("recover_num")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    st.insert("recover_num".into(), PlayerJson::from(paid + 1));
                }
                st.remove("hero_hp");
                st.remove("hero_rage");
                p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),

        "buyAttackNum" | "buyEliteAttackNum" => {
            let is_elite = sub == "buyEliteAttackNum";
            let cnt = arg_i64(req, 0).unwrap_or(1).clamp(1, 20) as u64;
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, 30 * cnt, now_ts)?;
                    let mut st = p13_load_state(p, state_key);
                    let field = if is_elite {
                        "elite_buy_attack_num"
                    } else {
                        "buy_attack_num"
                    };
                    let prev = st.get(field).and_then(PlayerJson::as_u64).unwrap_or(0);
                    st.insert(field.into(), PlayerJson::from(prev + cnt));
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "attack" | "pass" => {
            let Some((atk, st)) = p13_prepare_attacker(ctx, state_key) else {
                return rpc_err("player_missing");
            };
            let PreparedAttacker {
                formation,
                mut team1,
                u1,
                ..
            } = atk;
            let now_layer = st
                .get("now_layer")
                .and_then(PlayerJson::as_u64)
                .unwrap_or(0) as u32;
            let expected_layer = now_layer.saturating_add(1);
            if expected_layer > 420 {
                return rpc_err("passcity_all_cleared");
            }
            let req_layer = arg_i64(req, 0)
                .filter(|&v| v > 0)
                .map(|v| {
                    let u = v as u32;
                    if u > 400_000 {
                        u - 400_000
                    } else {
                        u
                    }
                })
                .unwrap_or(expected_layer);
            if req_layer != expected_layer || !(1..=420).contains(&req_layer) {
                return rpc_err("passcity_stage_locked");
            }

            if let Some(hp_obj) = st.get("hero_hp").and_then(PlayerJson::as_object) {
                for u in &mut team1 {
                    if let Some(saved) = hp_obj.get(&u.hid.to_string()).and_then(PlayerJson::as_i64)
                    {
                        u.cur_hp = saved.clamp(0, u.max_hp);
                    }
                }
            }
            if let Some(rg_obj) = st.get("hero_rage").and_then(PlayerJson::as_object) {
                for u in &mut team1 {
                    if let Some(saved) = rg_obj.get(&u.hid.to_string()).and_then(PlayerJson::as_i64)
                    {
                        u.cur_rage = (saved as i32).clamp(0, u.max_rage);
                    }
                }
            }

            let strongh_id = 400_000 + req_layer;
            let monster_lv = (req_layer / 2 + 1).max(1);
            let team2 = gserver_gameplay::battle_copy::build_stage_team2(
                strongh_id,
                91_000_000 + u64::from(req_layer) * 10,
                monster_lv,
            );
            let extra_monsters = gserver_gameplay::battle_copy::build_stage_extra_monsters(
                strongh_id, &team1, monster_lv,
            );
            let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                0,
                "Thủ Quan Tướng",
                monster_lv,
                0,
                u64::from(req_layer) * 3_500,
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
                extra_monsters,
            );
            ctx.gameplay.copy.record_battle(sim.clone());

            let mut post_hp = BTreeMap::new();
            let mut post_rage = BTreeMap::new();
            for u in &team1 {
                let mut hp_after = u.cur_hp;
                for step in &sim.steps {
                    if step.defender_hid == u.hid {
                        hp_after = step.defender_hp_after.max(0);
                    }
                }
                post_hp.insert(u.hid.to_string(), PlayerJson::from(hp_after));
                post_rage.insert(u.hid.to_string(), PlayerJson::from(u.cur_rage));
            }

            if sub == "attack" {
                let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                    let mut pst = p13_load_state(p, state_key);
                    pst.insert("last_sim_layer".into(), PlayerJson::from(req_layer));
                    pst.insert("last_sim_win".into(), PlayerJson::from(sim.is_win));
                    pst.insert("last_sim_hp".into(), PlayerJson::Object(post_hp.clone()));
                    pst.insert(
                        "last_sim_rage".into(),
                        PlayerJson::Object(post_rage.clone()),
                    );
                    p.va_config
                        .insert(state_key.into(), PlayerJson::Object(pst));
                    Ok(())
                });
                return rpc_ok(p13_enrich_attack_amf3(
                    &sim,
                    vec![
                        ("layer", Value::Int(req_layer as i32)),
                        ("strongh_id", Value::Int(strongh_id as i32)),
                    ],
                ));
            }

            let (effective_win, final_hp, final_rage) =
                if st.get("last_sim_layer").and_then(PlayerJson::as_u64)
                    == Some(u64::from(req_layer))
                {
                    let w = st
                        .get("last_sim_win")
                        .and_then(PlayerJson::as_bool)
                        .unwrap_or(sim.is_win);
                    let h = st
                        .get("last_sim_hp")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or(post_hp);
                    let r = st
                        .get("last_sim_rage")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or(post_rage);
                    (w, h, r)
                } else {
                    (sim.is_win, post_hp, post_rage)
                };

            let pet_coin = 24 + u64::from(req_layer) * 4;
            let copper = 2_500 + u64::from(req_layer) * 500;
            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                let mut pst = p13_load_state(p, state_key);
                pst.insert("hero_hp".into(), PlayerJson::Object(final_hp.clone()));
                pst.insert("hero_rage".into(), PlayerJson::Object(final_rage.clone()));
                pst.remove("last_sim_layer");
                pst.remove("last_sim_win");
                if effective_win {
                    pst.insert("now_layer".into(), PlayerJson::from(req_layer));
                    let prev_max = pst
                        .get("max_layer")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0) as u32;
                    let new_max = prev_max.max(req_layer);
                    pst.insert("max_layer".into(), PlayerJson::from(new_max));
                    pst.insert(
                        "elite_max_layer".into(),
                        PlayerJson::from((new_max / 6).clamp(1, 20)),
                    );
                    p.grant_currency(CurrencyType::PetCoin, pet_coin, now_ts);
                    p.grant_currency(CurrencyType::Copper, copper, now_ts);
                }
                p.va_config
                    .insert(state_key.into(), PlayerJson::Object(pst));
                Ok(())
            }) {
                return rpc_err(map_player_err(e));
            }

            let state_entries: Vec<(String, Value)> = formation
                .iter()
                .copied()
                .filter(|&h| h != 0)
                .map(|hid| {
                    let chp = final_hp
                        .get(&hid.to_string())
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(1_000)
                        .max(0) as u64;
                    let crg = final_rage
                        .get(&hid.to_string())
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(50) as i32;
                    (hid.to_string(), vmap!("curHp" => chp, "curRage" => crg))
                })
                .collect();
            let drop = if effective_win {
                Value::dense_array(vec![
                    Value::dense_array(vec![Value::Int(28), Value::Int(0), u64_to_amf3(pet_coin)]),
                    Value::dense_array(vec![Value::Int(1), Value::Int(0), u64_to_amf3(copper)]),
                ])
            } else {
                Value::empty_array()
            };
            let (raw_rep, zlib_rep) = sim.to_both_report_bytes();
            let fight_ret = Value::ByteArray(raw_rep);
            let battle_rec = Value::ByteArray(zlib_rep);
            ctx.finish_sync(None, &[], effective_win, Vec::new(), Vec::new(), false, |_| {
                    vmap!(
                        "ret" => "ok",
                        "is_win" => effective_win,
                        "battle_Result" => i32::from(effective_win),
                        "battle_result" => i32::from(effective_win),
                        "now_layer" => if effective_win { req_layer as i32 } else { now_layer as i32 },
                        "drop" => drop,
                        "state" => Value::map(state_entries),
                        "brid" => brid,
                        "fightRet" => fight_ret,
                        "battleRecord" => battle_rec,
                    )
                })
        }

        "openBox" => {
            let (box_layer, mut opened) = {
                let Some(snap) = ctx.store.get_player(uid) else {
                    return rpc_err("player_missing");
                };
                let st = p13_state_ref(snap, state_key);
                let now_layer = st
                    .and_then(|m| m.get("now_layer"))
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0) as u32;
                let box_layer = arg_i64(req, 0)
                    .filter(|&v| v > 0)
                    .map(|v| v as u32)
                    .unwrap_or(now_layer);
                if box_layer == 0 || box_layer > now_layer || !box_layer.is_multiple_of(6) {
                    return rpc_err("passcity_box_locked");
                }
                let opened: Vec<u32> = st
                    .and_then(|m| m.get("opened_boxes"))
                    .and_then(PlayerJson::as_array)
                    .map(|a| {
                        a.iter()
                            .filter_map(PlayerJson::as_u64)
                            .map(|v| v as u32)
                            .collect()
                    })
                    .unwrap_or_default();
                (box_layer, opened)
            };
            if opened.contains(&box_layer) {
                return rpc_err("passcity_box_already_opened");
            }
            opened.push(box_layer);
            let pet_coin = 60 + u64::from(box_layer) * 10;
            ctx.mutate_sync(
                    |p| {
                        let mut pst = p13_load_state(p, state_key);
                        pst.insert(
                            "opened_boxes".into(),
                            PlayerJson::Array(opened.iter().copied().map(PlayerJson::from).collect()),
                        );
                        p.va_config.insert(state_key.into(), PlayerJson::Object(pst));
                        p.grant_currency(CurrencyType::PetCoin, pet_coin, now_ts);
                        let (_, delta) = p.add_item_with_delta(19_033, 2, now_ts)?;
                        Ok((delta, ()))
                    },
                    |_, ()| {
                        vmap!(
                            "ret" => "ok",
                            "drop" => Value::dense_array(vec![
                                Value::dense_array(vec![Value::Int(28), Value::Int(0), u64_to_amf3(pet_coin)]),
                                Value::dense_array(vec![Value::Int(4), Value::Int(19_033), Value::Int(2)]),
                            ]),
                        )
                    },
                )
        }
        _ => None,
    }
}
