use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    let _ = (uid, is_tm, now_ts, now_i64);
    match m {
        "ploy.getPloy" | "ploy.upgradePloy" | "ploy.equipPloy" | "ploy.removePloy"
        | "ploy.transPloy" => {
            let a0 = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let a1 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut root = p
                        .va_config
                        .get("tm_ploy")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let mut ploys = root
                        .get("ploys")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let mut slot = root
                        .get("slot")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let db = gserver_data::progression_costs::progression_costs_db();
                    let fallback_frag = 5_300_000 + a0.clamp(1, 9) * 10_000 + 1;
                    match m {
                        "ploy.getPloy" => {
                            let step_cost = db
                                .step(false, "ploy_compose", a0, 0)
                                .map(|(_, s)| s.clone())
                                .unwrap_or_else(|| {
                                    gserver_data::progression_costs::ProgressionStep {
                                        items: vec![(fallback_frag, 50)],
                                        copper: 0,
                                        gold: 0,
                                        extra: Vec::new(),
                                    }
                                });
                            delta.merge(p.consume_progression_step(&step_cost, None, 0, now_ts)?);
                            ploys
                                .entry(a0.to_string())
                                .or_insert_with(|| PlayerJson::from(0u32));
                        }
                        "ploy.upgradePloy" => {
                            let cur = ploys
                                .get(&a0.to_string())
                                .and_then(PlayerJson::as_i64)
                                .unwrap_or(0) as u32;
                            let (max_lv, step_cost) = if let Some((meta, s)) =
                                db.step(false, "ploy_star", a0, cur)
                            {
                                (meta.max_step, s.clone())
                            } else if cur >= 5 {
                                return Err(PlayerError::InvalidParameter("ploy_max_level".into()));
                            } else {
                                (
                                    5,
                                    gserver_data::progression_costs::ProgressionStep {
                                        items: vec![(
                                            fallback_frag,
                                            80u32.saturating_add(cur.saturating_mul(40)),
                                        )],
                                        copper: 0,
                                        gold: 0,
                                        extra: Vec::new(),
                                    },
                                )
                            };
                            if cur >= max_lv {
                                return Err(PlayerError::InvalidParameter("ploy_max_level".into()));
                            }
                            delta.merge(p.consume_progression_step(&step_cost, None, 0, now_ts)?);
                            ploys.insert(
                                a0.to_string(),
                                PlayerJson::from(cur.saturating_add(1).min(max_lv)),
                            );
                        }
                        "ploy.equipPloy" => {
                            let a1_i = i64::from(a1);
                            slot.retain(|_, v| v.as_i64() != Some(a1_i));
                            slot.insert(a0.to_string(), PlayerJson::from(a1));
                        }
                        "ploy.removePloy" => {
                            slot.remove(&a0.to_string());
                        }
                        _ => {
                            let v0 = slot.remove(&a0.to_string());
                            let v1 = slot.remove(&a1.to_string());
                            if let Some(val) = v0 {
                                slot.insert(a1.to_string(), val);
                            }
                            if let Some(val) = v1 {
                                slot.insert(a0.to_string(), val);
                            }
                        }
                    }
                    root.insert("ploys".into(), PlayerJson::Object(ploys));
                    root.insert("slot".into(), PlayerJson::Object(slot));
                    p.va_config
                        .insert("tm_ploy".into(), PlayerJson::Object(root));
                    p.recalculate_fight_force();
                    Ok((delta, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "greatSeal.getInfo" => ctx.read_profile(|p| {
            let Some(seals) = p
                .va_config
                .get("great_seal")
                .and_then(PlayerJson::as_object)
            else {
                return Value::empty_array();
            };
            let arr: Vec<Value> = seals
                .iter()
                .map(|(k, v)| {
                    let mut obj = v.as_object().cloned().unwrap_or_default();
                    let tid = obj
                        .get("tid")
                        .or_else(|| obj.get("id"))
                        .and_then(PlayerJson::as_u64)
                        .or_else(|| k.parse::<u64>().ok())
                        .unwrap_or(1) as u32;
                    obj.insert("tid".into(), PlayerJson::from(tid));
                    obj.insert("id".into(), PlayerJson::from(tid));
                    obj.entry("exp".into())
                        .or_insert_with(|| PlayerJson::from(0u32));
                    player_json_to_amf3(&PlayerJson::Object(obj))
                })
                .collect();
            Value::dense_array(arr)
        }),

        "greatSeal.compose" | "greatSeal.levelUp" | "greatSeal.addStar" | "greatSeal.equip"
        | "greatSeal.unload" | "greatSeal.transfer" | "greatSeal.reborn" => {
            let seal_id = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let pos_or_cnt = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut seals = p
                        .va_config
                        .get("great_seal")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let key = seal_id.to_string();
                    let mut entry = seals
                        .get(&key)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_else(|| {
                            BTreeMap::from([
                                ("tid".into(), PlayerJson::from(seal_id)),
                                ("id".into(), PlayerJson::from(seal_id)),
                                ("level".into(), PlayerJson::from(1u32)),
                                ("exp".into(), PlayerJson::from(0u32)),
                                ("star".into(), PlayerJson::from(0u32)),
                                ("pos".into(), PlayerJson::from(0u32)),
                            ])
                        });
                    entry.insert("tid".into(), PlayerJson::from(seal_id));
                    entry.insert("id".into(), PlayerJson::from(seal_id));
                    let mut out_lv_exp: (u32, u32) = (
                        entry.get("level").and_then(PlayerJson::as_i64).unwrap_or(1) as u32,
                        entry.get("exp").and_then(PlayerJson::as_i64).unwrap_or(0) as u32,
                    );
                    let db = gserver_data::progression_costs::progression_costs_db();
                    let fallback_frag = 5_600_000 + seal_id.min(999);
                    match m {
                        "greatSeal.compose" => {
                            let step_cost = db
                                .step(false, "greatseal_compose", seal_id, 0)
                                .map(|(_, s)| s.clone())
                                .unwrap_or_else(|| gserver_data::progression_costs::ProgressionStep {
                                    items: vec![(fallback_frag, 100)],
                                    copper: 0,
                                    gold: 0,
                                    extra: Vec::new(),
                                });
                            delta.merge(p.consume_progression_step(&step_cost, None, 0, now_ts)?);
                        }
                        "greatSeal.levelUp" => {
                            let step = pos_or_cnt.clamp(1, 50);
                            p.consume_currency(
                                CurrencyType::Copper,
                                u64::from(step).saturating_mul(5_000),
                                now_ts,
                            )?;
                            if let Some(mat_tid) = [10_046u32, 10_047, 10_048, 10_049]
                                .into_iter()
                                .find(|&t| p.inventory.count_by_template(t) > 0)
                            {
                                let take = (p.inventory.count_by_template(mat_tid) as u32).min(step);
                                if take > 0 {
                                    delta.merge(p.remove_item_by_template_with_delta(mat_tid, take)?.1);
                                }
                            }
                            let curve = gserver_data::authentic_exp_curve(1701)
                                .or_else(|| gserver_data::authentic_exp_curve(1501));
                            let cap = curve.map_or(150u32, |c| c.max_level().min(150));
                            let lv = out_lv_exp.0.max(1).saturating_add(step).min(cap);
                            let target_exp = curve
                                .map_or(u64::from(out_lv_exp.1).saturating_add(u64::from(step) * 100), |c| {
                                    c.total_exp_for_level(lv)
                                })
                                .max(u64::from(out_lv_exp.1));
                            let exp = u32::try_from(target_exp).unwrap_or(u32::MAX);
                            entry.insert("level".into(), PlayerJson::from(lv));
                            entry.insert("exp".into(), PlayerJson::from(exp));
                            out_lv_exp = (lv, exp);
                        }
                        "greatSeal.addStar" => {
                            let st =
                                entry.get("star").and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
                            let (max_star, step_cost) = if let Some((meta, s)) =
                                db.step(false, "greatseal_star", seal_id, st)
                            {
                                (meta.max_step, s.clone())
                            } else if st >= 5 {
                                return Err(PlayerError::InvalidParameter("seal_star_max".into()));
                            } else {
                                (
                                    5,
                                    gserver_data::progression_costs::ProgressionStep {
                                        items: vec![(
                                            fallback_frag,
                                            st.saturating_add(1).saturating_mul(50),
                                        )],
                                        copper: u64::from(st + 1).saturating_mul(1_500_000),
                                        gold: 0,
                                        extra: Vec::new(),
                                    },
                                )
                            };
                            if st >= max_star {
                                return Err(PlayerError::InvalidParameter("seal_star_max".into()));
                            }
                            delta.merge(p.consume_progression_step(&step_cost, None, 0, now_ts)?);
                            entry.insert(
                                "star".into(),
                                PlayerJson::from(st.saturating_add(1).min(max_star)),
                            );
                        }
                        "greatSeal.equip" => {
                            if pos_or_cnt > 0 {
                                for v in seals.values_mut() {
                                    if let Some(obj) = v.as_object_mut() {
                                        if obj.get("pos").and_then(PlayerJson::as_i64).unwrap_or(0)
                                            as u32
                                            == pos_or_cnt
                                        {
                                            obj.insert("pos".into(), PlayerJson::from(0u32));
                                        }
                                    }
                                }
                            }
                            entry.insert("pos".into(), PlayerJson::from(pos_or_cnt));
                        }
                        "greatSeal.transfer" => {
                            let mut moved = false;
                            for v in seals.values_mut() {
                                if let Some(obj) = v.as_object_mut() {
                                    let cur_p =
                                        obj.get("pos").and_then(PlayerJson::as_i64).unwrap_or(0)
                                            as u32;
                                    if cur_p == seal_id {
                                        obj.insert("pos".into(), PlayerJson::from(pos_or_cnt));
                                        moved = true;
                                    } else if cur_p == pos_or_cnt {
                                        obj.insert("pos".into(), PlayerJson::from(seal_id));
                                    }
                                }
                            }
                            if moved {
                                p.va_config
                                    .insert("great_seal".into(), PlayerJson::Object(seals));
                                p.recalculate_fight_force();
                                return Ok((delta, out_lv_exp));
                            }
                            entry.insert("pos".into(), PlayerJson::from(pos_or_cnt));
                        }
                        "greatSeal.unload" => {
                            let mut unloaded = false;
                            for v in seals.values_mut() {
                                if let Some(obj) = v.as_object_mut() {
                                    if obj.get("pos").and_then(PlayerJson::as_i64).unwrap_or(0)
                                        as u32
                                        == seal_id
                                    {
                                        obj.insert("pos".into(), PlayerJson::from(0u32));
                                        unloaded = true;
                                    }
                                }
                            }
                            if unloaded {
                                p.va_config
                                    .insert("great_seal".into(), PlayerJson::Object(seals));
                                p.recalculate_fight_force();
                                return Ok((delta, out_lv_exp));
                            }
                            entry.insert("pos".into(), PlayerJson::from(0u32));
                        }
                        _ => {
                            let old_st =
                                entry.get("star").and_then(PlayerJson::as_u64).unwrap_or(0);
                            let refund = u64::from(out_lv_exp.0.saturating_sub(1))
                                .saturating_mul(5_000)
                                .saturating_add(old_st.saturating_mul(15_000));
                            if refund > 0 {
                                p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                                p.grant_currency(CurrencyType::Copper, refund, now_ts);
                            }
                            entry.insert("level".into(), PlayerJson::from(1u32));
                            entry.insert("exp".into(), PlayerJson::from(0u32));
                            entry.insert("star".into(), PlayerJson::from(0u32));
                            out_lv_exp = (1, 0);
                        }
                    }
                    seals.insert(key, PlayerJson::Object(entry));
                    p.va_config
                        .insert("great_seal".into(), PlayerJson::Object(seals));
                    p.recalculate_fight_force();
                    Ok((delta, out_lv_exp))
                },
                |p, (lv, exp)| match m {
                    "greatSeal.levelUp" => vmap!("level" => lv as i32, "exp" => exp as i32),
                    "greatSeal.reborn" => vmap!("ret" => "ok"),
                    "greatSeal.compose" => {
                        let key = seal_id.to_string();
                        if let Some(entry) = p
                            .va_config
                            .get("great_seal")
                            .and_then(|v| v.get(&key))
                        {
                            player_json_to_amf3(entry)
                        } else {
                            vmap!("id" => seal_id as i32, "level" => 1i32, "exp" => 0i32, "star" => 0i32, "pos" => 0i32)
                        }
                    }
                    _ => Value::String("ok".into()),
                },
            )
        }
        _ => None,
    }
}
