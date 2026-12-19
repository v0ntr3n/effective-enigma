use super::*;

fn return_old_tid_to_bag(
    p: &mut gserver_player::PlayerProfile,
    old_tid: Option<u64>,
    now_ts: u64,
    delta: &mut BagDelta,
) {
    if let Some(t) = old_tid.filter(|&t| t > 0) {
        if let Ok((_, ret_d)) = p.add_item_with_delta(t as u32, 1, now_ts) {
            delta.merge(ret_d);
        }
    }
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let now_ts = ctx.now_ts;
    let _ = (uid, now_ts);
    match m {
        "yanWu.addYanWuSoul" | "yanWu.removeYanWuSoul" | "yanWu.transferYanWuSoul" => {
            let a0 = arg_i64(req, 0).unwrap_or(0).max(0) as u64;
            let a1 = arg_i64(req, 1).unwrap_or(0).max(0) as u64;
            let a2 = arg_i64(req, 2).unwrap_or(0).max(0) as u64;
            ctx.mutate_sync_ok(|p| {
                let Some(item_id) = resolve_any_item_id(p, a0) else {
                    return Ok(BagDelta::new());
                };
                let mut delta = BagDelta::new();
                if m == "yanWu.addYanWuSoul" {
                    let (soul_arg, slot_pos) = if a2 > 0 && a2 <= 10 && a1 > 10 {
                        (a1, a2 as u32)
                    } else if a2 > 10 {
                        (a2, a1.max(1) as u32)
                    } else {
                        (a1, a2.max(1) as u32)
                    };
                    if let Some(gid) = resolve_bag_gid(p, soul_arg) {
                        let (soul, d) = p.remove_item_by_gid_with_delta(gid, 1)?;
                        delta.merge(d);
                        let mut va_obj = PlayerJson::Object(Default::default());
                        if let PlayerJson::Object(ref mut m) = va_obj {
                            for (k, v) in &soul.va_item_text {
                                m.insert(k.clone(), v.clone());
                            }
                        }
                        let mut soul_json = PlayerJson::Object(Default::default());
                        if let PlayerJson::Object(ref mut m) = soul_json {
                            m.insert("item_id".into(), PlayerJson::from(soul.item_id));
                            m.insert(
                                "item_template_id".into(),
                                PlayerJson::from(soul.item_template_id),
                            );
                            m.insert("item_num".into(), PlayerJson::from(1u32));
                            m.insert("item_time".into(), PlayerJson::from(soul.item_time));
                            m.insert("va_item_text".into(), va_obj);
                        }
                        let (_, d2) = mutate_item_anywhere(p, item_id, |it| {
                            let mut sm = it
                                .va_item_text
                                .get("yanwu_soul")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            sm.insert(slot_pos.to_string(), soul_json);
                            it.va_item_text
                                .insert("yanwu_soul".into(), PlayerJson::Object(sm));
                        })?;
                        delta.merge(d2);
                    }
                } else if m == "yanWu.removeYanWuSoul" {
                    let slot_pos = a1.max(1) as u32;
                    let (removed_tid, d2) = mutate_item_anywhere(p, item_id, |it| {
                        let mut sm = it
                            .va_item_text
                            .get("yanwu_soul")
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        let old = sm
                            .remove(&slot_pos.to_string())
                            .and_then(|v| {
                                v.as_u64().or_else(|| {
                                    v.get("item_template_id").and_then(PlayerJson::as_u64)
                                })
                            })
                            .unwrap_or(0) as u32;
                        it.va_item_text
                            .insert("yanwu_soul".into(), PlayerJson::Object(sm));
                        old
                    })?;
                    delta.merge(d2);
                    if removed_tid > 0 {
                        if let Ok((_, add_d)) = p.add_item_with_delta(removed_tid, 1, now_ts) {
                            delta.merge(add_d);
                        }
                    }
                } else if m == "yanWu.transferYanWuSoul" {
                    let dst_arg = arg_i64(req, 1).unwrap_or(0).max(0) as u64;
                    let src_slot = arg_i64(req, 2).unwrap_or(1).max(1).to_string();
                    let dst_slot = arg_i64(req, 3).unwrap_or(1).max(1).to_string();
                    let dst_item_id = resolve_any_item_id(p, dst_arg).unwrap_or(item_id);
                    if dst_item_id == item_id {
                        if src_slot != dst_slot {
                            let (_, d2) = mutate_item_anywhere(p, item_id, |it| {
                                let mut sm = it
                                    .va_item_text
                                    .get("yanwu_soul")
                                    .and_then(PlayerJson::as_object)
                                    .cloned()
                                    .unwrap_or_default();
                                let from_v = sm.remove(&src_slot);
                                let to_v = sm.remove(&dst_slot);
                                if let Some(v) = from_v {
                                    sm.insert(dst_slot.clone(), v);
                                }
                                if let Some(v) = to_v {
                                    sm.insert(src_slot.clone(), v);
                                }
                                it.va_item_text
                                    .insert("yanwu_soul".into(), PlayerJson::Object(sm));
                            })?;
                            delta.merge(d2);
                        }
                    } else {
                        let (src_v, d_src) = mutate_item_anywhere(p, item_id, |it| {
                            let mut sm = it
                                .va_item_text
                                .get("yanwu_soul")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            let v = sm.remove(&src_slot);
                            it.va_item_text
                                .insert("yanwu_soul".into(), PlayerJson::Object(sm));
                            v
                        })?;
                        delta.merge(d_src);
                        let (dst_v, d_dst) = mutate_item_anywhere(p, dst_item_id, |it| {
                            let mut sm = it
                                .va_item_text
                                .get("yanwu_soul")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            let old = sm.remove(&dst_slot);
                            if let Some(v) = src_v {
                                sm.insert(dst_slot.clone(), v);
                            }
                            it.va_item_text
                                .insert("yanwu_soul".into(), PlayerJson::Object(sm));
                            old
                        })?;
                        delta.merge(d_dst);
                        if let Some(v) = dst_v {
                            let (_, d_back) = mutate_item_anywhere(p, item_id, |it| {
                                let mut sm = it
                                    .va_item_text
                                    .get("yanwu_soul")
                                    .and_then(PlayerJson::as_object)
                                    .cloned()
                                    .unwrap_or_default();
                                sm.insert(src_slot.clone(), v);
                                it.va_item_text
                                    .insert("yanwu_soul".into(), PlayerJson::Object(sm));
                            })?;
                            delta.merge(d_back);
                        }
                    }
                }
                Ok(delta)
            })
        }

        "forge.reinforceYanWu" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let steps = arg_i64(req, 1).unwrap_or(1).clamp(1, 20) as u32;
            ctx.mutate_sync(
                |p| {
                    let (lv, exp, d) = advance_item_db_step(
                        p,
                        item_id,
                        "yanwu_reinforce",
                        "reinforce_level",
                        100,
                        steps,
                        now_ts,
                    )?;
                    Ok((d, (lv, exp)))
                },
                |_, (lv, exp)| vmap!("level" => lv as i32, "exp" => exp as i32),
            )
        }

        "forge.progressYanWu" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    let (lv, _, d) = advance_item_db_step(
                        p,
                        item_id,
                        "yanwu_progress",
                        "progress_level",
                        20,
                        1,
                        now_ts,
                    )?;
                    Ok((d, lv))
                },
                |_, lv| vmap!("level" => lv as i32, "progress_level" => lv as i32),
            )
        }

        "exchange.composeYanWuSoul" => {
            let frag_tid = arg_i64(req, 0).unwrap_or(0).max(0) as u32;
            let count = arg_i64(req, 1).unwrap_or(1).clamp(1, 50) as u32;
            if frag_tid == 0 {
                return rpc_err("invalid_fragment_id");
            }
            let ds = ctx.data_store;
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

        // --- SoulSkill (Võ Kỹ) ---
        "soulSkill.addSoulSkill" | "soulSkill.addMultiSoulSkill" => {
            let pos = arg_i64(req, 0).unwrap_or(0).max(0) as u8;
            let (slot_opt, raw_id) = match arg_i64(req, 2) {
                Some(id) if id > 0 => (Some(arg_i64(req, 1).unwrap_or(1).max(1) as u8), id),
                _ => (None, arg_i64(req, 1).unwrap_or(0)),
            };
            if raw_id <= 0 {
                return rpc_err("item_not_found");
            }
            ctx.mutate_sync_ok(|p| {
                let item_id = resolve_any_item_id(p, raw_id as u64)
                    .ok_or_else(|| PlayerError::ItemNotFound(raw_id.to_string()))?;
                let slot = slot_opt.unwrap_or_else(|| {
                    let used = p.formation.soul_skill.get(&pos);
                    (1u8..=4)
                        .find(|s| used.is_none_or(|m| !m.contains_key(s)))
                        .unwrap_or(1)
                });
                equip_nested_slot(
                    p,
                    |pr| &mut pr.formation.soul_skill,
                    pos,
                    slot,
                    item_id,
                    now_ts,
                )
            })
        }

        "soulSkill.removeSoulSkill" => {
            let pos = arg_i64(req, 0).unwrap_or(0).max(0) as u8;
            let slot = arg_i64(req, 1).unwrap_or(1).max(1) as u8;
            ctx.mutate_sync_ok(|p| {
                unequip_nested_slot(p, |pr| &mut pr.formation.soul_skill, pos, slot, now_ts)
            })
        }

        "forge.reinforceSoulSkill" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let mat_ids = resolve_req_mat_ids(ctx.store, uid, req);
            let steps = arg_i64(req, 1).unwrap_or(1).clamp(1, 20) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    p.consume_currency(CurrencyType::Copper, u64::from(steps) * 3_000, now_ts)?;
                    for &mid in &mat_ids {
                        if mid != item_id {
                            if let Some(gid) = resolve_bag_gid(p, mid) {
                                delta.merge(p.remove_item_by_gid_with_delta(gid, 1)?.1);
                            }
                        }
                    }
                    let ((lv, exp), d) = mutate_item_anywhere(p, item_id, |it| {
                        let q = gserver_data::AuthenticGameDb::global()
                            .equips
                            .get(&it.item_template_id)
                            .map_or(6, |r| r.quality);
                        let (curve_id, max_lv): (u32, u32) = match q {
                            0..=3 => (1201, 40),
                            4 => (1202, 60),
                            5 => (1203, 80),
                            6 => (1204, 90),
                            _ => (1205, 200),
                        };
                        let curve = gserver_data::authentic_exp_curve(curve_id);
                        let cap = curve.map_or(max_lv, |c| c.max_level().min(max_lv));
                        let cur_lv = va_u32_p(it, "reinforce_level", 1).max(1);
                        let next_lv = cur_lv.saturating_add(steps).min(cap);
                        let cur_exp = u64::from(va_u32_p(it, "reinforce_exp", 0));
                        let next_exp = curve
                            .map_or(cur_exp.saturating_add(u64::from(steps) * 100), |c| {
                                c.total_exp_for_level(next_lv)
                            })
                            .max(cur_exp);
                        let next_exp_u32 = u32::try_from(next_exp).unwrap_or(u32::MAX);
                        it.va_item_text
                            .insert("reinforce_level".into(), PlayerJson::from(next_lv));
                        it.va_item_text
                            .insert("reinforce_exp".into(), PlayerJson::from(next_exp_u32));
                        (next_lv, next_exp_u32)
                    })?;
                    delta.merge(d);
                    Ok((delta, (lv, exp)))
                },
                |_, (lv, exp)| vmap!("level" => lv as i32, "exp" => exp as i32),
            )
        }

        "forge.upgradeSoulSkill" | "forge.awakeSoulSkill" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let mat_ids = resolve_req_mat_ids(ctx.store, uid, req);
            let is_awake = m == "forge.awakeSoulSkill";
            ctx.mutate_sync_ok(|p| {
                handle_soul_skill_upgrade_awake(p, item_id, is_awake, &mat_ids, now_ts)
            })
        }

        // --- BingFu & BingShu ---
        "bingfu.getInfo" | "bingfu.compose" | "bingfu.levelUp" | "bingfu.addStar"
        | "bingfu.equip" | "bingfu.unload" | "bingfu.transfer" | "bingfu.reborn" => {
            handle_bing_collection_rpc(ctx, req, m, "bingfu_state")
        }

        "bingshu.getInfo" | "bingshu.compose" | "bingshu.levelUp" | "bingshu.upgrade"
        | "bingshu.equip" | "bingshu.unload" | "bingshu.reborn" => {
            handle_bing_collection_rpc(ctx, req, m, "bingshu_state")
        }

        // --- ArmHouse (Kho Quân Nhu / Võ Khố) ---
        "armHouse.getInfo" => {
            let today_key = ctx.logical_day();
            ctx.read_profile(|p| {
                let st = p.va_config.get("arm_house").and_then(PlayerJson::as_object);
                let get_u = |k: &str| {
                    st.and_then(|s| s.get(k))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0)
                };
                let saved_day = get_u("day_key");
                let today_exp = if saved_day == today_key {
                    get_u("todayExp")
                } else {
                    0
                };
                vmap!("exp" => get_u("exp"), "rank" => get_u("rank") as i32, "todayExp" => today_exp)
            })
        }

        "armHouse.checkUseful" => rpc_ok(Value::Bool(true)),

        "armHouse.getOneKeyLvUpItem" => ctx.read_profile(|p| {
            let today_key = gserver_player::logical_day_index(now_ts);
            let st = p.va_config.get("arm_house").and_then(PlayerJson::as_object);
            let get_u = |k: &str| {
                st.and_then(|s| s.get(k))
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0)
            };
            let exp = get_u("exp");
            let rank = get_u("rank") as usize;
            let today_exp = if get_u("day_key") == today_key {
                get_u("todayExp")
            } else {
                0
            };
            let (use_items, _) = plan_arm_house_onekey(p, exp, rank, today_exp);
            if use_items.is_empty() {
                vmap!("ret" => 1i32)
            } else {
                let m: Vec<(String, Value)> = use_items
                    .into_iter()
                    .map(|(tid, cnt)| (tid.to_string(), Value::Int(cnt as i32)))
                    .collect();
                vmap!("ret" => 0i32, "useItem" => Value::Array { assoc: m, dense: Vec::new() })
            }
        }),

        "armHouse.levelUp" | "armHouse.onekeyLvUp" | "armHouse.forceLvUp" | "armHouse.rankUp" => {
            let today_key = gserver_player::logical_day_index(now_ts);
            let arg0 = arg_i64(req, 0).unwrap_or(1).max(1) as usize;
            let arg1 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut st = p
                        .va_config
                        .get("arm_house")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let mut exp = st.get("exp").and_then(PlayerJson::as_u64).unwrap_or(0);
                    let mut rank =
                        st.get("rank").and_then(PlayerJson::as_u64).unwrap_or(0) as usize;
                    let saved_day = st.get("day_key").and_then(PlayerJson::as_u64).unwrap_or(0);
                    let mut today = if saved_day == today_key {
                        st.get("todayExp").and_then(PlayerJson::as_u64).unwrap_or(0)
                    } else {
                        0
                    };
                    let mut delta = BagDelta::new();
                    let mut exp_add: u64 = 0;
                    if m == "armHouse.rankUp" {
                        if rank >= 100 {
                            return Err(PlayerError::InvalidParameter("arm_house_max_rank".into()));
                        }
                        if rank < ARM_HOUSE_STAGE_19091_COSTS.len() {
                            let need = ARM_HOUSE_STAGE_19091_COSTS[rank];
                            delta.merge(p.remove_item_by_template_with_delta(19_091, need)?.1);
                        } else {
                            p.consume_currency(CurrencyType::Copper, 500_000, now_ts)?;
                        }
                        rank += 1;
                    } else if m == "armHouse.onekeyLvUp" {
                        let (use_items, total_gain) = plan_arm_house_onekey(p, exp, rank, today);
                        if use_items.is_empty() {
                            return Ok((delta, (1i32, 0u64)));
                        }
                        for (tid, cnt) in use_items {
                            delta.merge(p.remove_item_by_template_with_delta(tid, cnt)?.1);
                        }
                        exp_add = total_gain;
                        exp = exp.saturating_add(exp_add);
                        today = today.saturating_add(exp_add).min(ARM_HOUSE_DAILY_EXP_LIMIT);
                    } else {
                        let (tid, unit_exp) = ARM_HOUSE_LEVEL_COSTS
                            .get(arg0.saturating_sub(1))
                            .copied()
                            .unwrap_or((19_090, 100));
                        let cnt = if m == "armHouse.forceLvUp" { 1 } else { arg1 };
                        delta.merge(p.remove_item_by_template_with_delta(tid, cnt)?.1);
                        let raw_gain = u64::from(cnt).saturating_mul(unit_exp);
                        let rem_today = ARM_HOUSE_DAILY_EXP_LIMIT.saturating_sub(today);
                        exp_add = if m == "armHouse.forceLvUp" {
                            raw_gain.min(rem_today)
                        } else {
                            raw_gain
                        };
                        exp = exp.saturating_add(exp_add);
                        today = today.saturating_add(exp_add).min(ARM_HOUSE_DAILY_EXP_LIMIT);
                    }
                    st.insert("exp".into(), PlayerJson::from(exp));
                    st.insert("rank".into(), PlayerJson::from(rank as u64));
                    st.insert("todayExp".into(), PlayerJson::from(today));
                    st.insert("day_key".into(), PlayerJson::from(today_key));
                    p.va_config
                        .insert("arm_house".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok((delta, (0i32, exp_add)))
                },
                |_, (ret_code, exp_add)| {
                    if m == "armHouse.onekeyLvUp" {
                        vmap!("ret" => ret_code, "expAdd" => exp_add)
                    } else {
                        Value::String("ok".into())
                    }
                },
            )
        }

        // --- Halidom Upgrades / Wash / Gems / Reborn ---
        "halidom.reinforceHaildom"
        | "halidom.progressHaildom"
        | "halidom.washHalidom"
        | "halidom.washLock"
        | "halidom.washUnLock"
        | "halidom.rebornHalidom"
        | "halidom.addGem"
        | "halidom.removeGem"
        | "halidom.transferGem" => {
            let hid = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let a1 = arg_i64(req, 1).unwrap_or(1).max(0) as u32;
            let a2 = arg_i64(req, 2).unwrap_or(0).max(0) as u32;
            let a3 = arg_i64(req, 3).unwrap_or(0).max(0) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut st = p
                        .va_config
                        .get("halidom_state")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let mut info = st
                        .get("halidomInfo")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let hk = hid.to_string();
                    let mut entry = info
                        .get(&hk)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_else(|| {
                            BTreeMap::from([
                                ("halidomId".into(), PlayerJson::from(hid)),
                                ("id".into(), PlayerJson::from(hid)),
                                ("reinforceLevel".into(), PlayerJson::from(1u32)),
                                ("reinforceExp".into(), PlayerJson::from(0u32)),
                                ("progressLevel".into(), PlayerJson::from(0u32)),
                                ("wash_num".into(), PlayerJson::from(0u32)),
                                ("va_halidom".into(), PlayerJson::empty_object()),
                                ("va_wash_attr".into(), PlayerJson::Array(Vec::new())),
                            ])
                        });
                    // Migrate legacy field names if present
                    let cur_rlv = entry
                        .get("reinforceLevel")
                        .or_else(|| entry.get("level"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(1)
                        .max(1) as u32;
                    let cur_plv = entry
                        .get("progressLevel")
                        .or_else(|| entry.get("progress"))
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0) as u32;
                    entry.insert("halidomId".into(), PlayerJson::from(hid));
                    entry.insert("id".into(), PlayerJson::from(hid));
                    entry.insert("reinforceLevel".into(), PlayerJson::from(cur_rlv));
                    entry.insert("progressLevel".into(), PlayerJson::from(cur_plv));

                    match m {
                        "halidom.reinforceHaildom" => {
                            let step = a1.clamp(1, 5);
                            let new_lv = cur_rlv.saturating_add(step).min(100);
                            let gained = new_lv.saturating_sub(cur_rlv);
                            if gained > 0 {
                                // Deduct exp items if available (10038..=10041), otherwise allow free/copper
                                for &exp_tid in &[10_041u32, 10_040, 10_039, 10_038] {
                                    if let Ok((_, rm_d)) =
                                        p.remove_item_by_template_with_delta(exp_tid, gained)
                                    {
                                        delta.merge(rm_d);
                                        break;
                                    }
                                }
                            }
                            entry.insert("reinforceLevel".into(), PlayerJson::from(new_lv));
                            entry.insert("reinforceExp".into(), PlayerJson::from(0u32));
                        }
                        "halidom.progressHaildom" => {
                            let max_prog = if hid >= 23 { 10 } else { 5 };
                            let new_pr = cur_plv.saturating_add(1).min(max_prog);
                            let copper_cost = u64::from(cur_plv + 1).saturating_mul(15_000);
                            p.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
                            entry.insert("progressLevel".into(), PlayerJson::from(new_pr));
                        }
                        "halidom.washHalidom" => {
                            p.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;
                            let wash_num = entry
                                .get("wash_num")
                                .and_then(PlayerJson::as_u64)
                                .unwrap_or(0)
                                .saturating_add(1) as u32;
                            let prev_arr = entry
                                .get("va_wash_attr")
                                .and_then(PlayerJson::as_array)
                                .map(<[_]>::to_vec)
                                .unwrap_or_default();
                            let mut next_arr = Vec::with_capacity(5);
                            for slot_idx in 0..5usize {
                                let locked = prev_arr
                                    .get(slot_idx)
                                    .and_then(PlayerJson::as_object)
                                    .and_then(|o| o.get("attr_lock"))
                                    .and_then(PlayerJson::as_bool)
                                    .unwrap_or(false);
                                if locked {
                                    if let Some(prev_item) = prev_arr.get(slot_idx) {
                                        next_arr.push(prev_item.clone());
                                        continue;
                                    }
                                }
                                let seed = (now_ts as u32)
                                    .wrapping_add(hid.wrapping_mul(31))
                                    .wrapping_add(wash_num.wrapping_mul(17))
                                    .wrapping_add((slot_idx as u32).wrapping_mul(7));
                                let attr_id = (seed % 23) + 1;
                                let attr_val = 40 + ((seed.wrapping_mul(13)) % 140);
                                next_arr.push(PlayerJson::Object(BTreeMap::from([
                                    ("attr_id".into(), PlayerJson::from(attr_id)),
                                    ("attr_value".into(), PlayerJson::from(attr_val)),
                                    ("attr_type".into(), PlayerJson::from(1u32)),
                                    ("attr_lock".into(), PlayerJson::Bool(false)),
                                ])));
                            }
                            entry.insert("wash_num".into(), PlayerJson::from(wash_num));
                            entry.insert("va_wash_attr".into(), PlayerJson::Array(next_arr));
                        }
                        "halidom.washLock" | "halidom.washUnLock" => {
                            let idx = a1.saturating_sub(1) as usize;
                            let mut arr = entry
                                .get("va_wash_attr")
                                .and_then(PlayerJson::as_array)
                                .map(<[_]>::to_vec)
                                .unwrap_or_default();
                            if let Some(PlayerJson::Object(slot_obj)) = arr.get_mut(idx) {
                                slot_obj.insert(
                                    "attr_lock".into(),
                                    PlayerJson::Bool(m == "halidom.washLock"),
                                );
                            }
                            entry.insert("va_wash_attr".into(), PlayerJson::Array(arr));
                        }
                        "halidom.rebornHalidom" => {
                            let refund = u64::from(cur_rlv.saturating_sub(1))
                                .saturating_mul(5_000)
                                .saturating_add(u64::from(cur_plv).saturating_mul(15_000));
                            if refund > 0 {
                                p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                                p.grant_currency(CurrencyType::Copper, refund, now_ts);
                            }
                            entry.insert("reinforceLevel".into(), PlayerJson::from(1u32));
                            entry.insert("reinforceExp".into(), PlayerJson::from(0u32));
                            entry.insert("progressLevel".into(), PlayerJson::from(0u32));
                        }
                        "halidom.addGem" => {
                            let gid = resolve_bag_gid(p, u64::from(a2))
                                .ok_or_else(|| PlayerError::ItemNotFound(a2.to_string()))?;
                            let (taken, rm_d) = p.remove_item_by_gid_with_delta(gid, 1)?;
                            delta.merge(rm_d);
                            let mut gm = entry
                                .get("va_halidom")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            let pos_key = a1.max(1).to_string();
                            let old_tid = gm.get(&pos_key).and_then(|v| {
                                v.as_object()
                                    .and_then(|o| o.get("item_template_id"))
                                    .and_then(PlayerJson::as_u64)
                                    .or_else(|| v.as_u64())
                            });
                            return_old_tid_to_bag(p, old_tid, now_ts, &mut delta);
                            gm.insert(
                                pos_key,
                                PlayerJson::Object(BTreeMap::from([
                                    ("item_id".into(), PlayerJson::from(taken.item_id)),
                                    (
                                        "item_template_id".into(),
                                        PlayerJson::from(taken.item_template_id),
                                    ),
                                    ("item_num".into(), PlayerJson::from(1u32)),
                                    ("va_item_text".into(), PlayerJson::empty_object()),
                                ])),
                            );
                            entry.insert("va_halidom".into(), PlayerJson::Object(gm));
                        }
                        "halidom.removeGem" => {
                            let mut gm = entry
                                .get("va_halidom")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            let pos_key = a1.max(1).to_string();
                            let old_tid = gm.remove(&pos_key).and_then(|v| {
                                v.as_object()
                                    .and_then(|o| o.get("item_template_id"))
                                    .and_then(PlayerJson::as_u64)
                                    .or_else(|| v.as_u64())
                            });
                            return_old_tid_to_bag(p, old_tid, now_ts, &mut delta);
                            entry.insert("va_halidom".into(), PlayerJson::Object(gm));
                        }
                        "halidom.transferGem" => {
                            // args: { from_hid, to_hid, from_pos, to_pos }
                            let to_hid = a1.max(1);
                            let from_pos = a2.max(1).to_string();
                            let to_pos = a3.max(1).to_string();
                            let mut from_gm = entry
                                .get("va_halidom")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            if let Some(moved_gem) = from_gm.remove(&from_pos) {
                                entry.insert("va_halidom".into(), PlayerJson::Object(from_gm));
                                if to_hid == hid {
                                    let mut same_gm = entry
                                        .get("va_halidom")
                                        .and_then(PlayerJson::as_object)
                                        .cloned()
                                        .unwrap_or_default();
                                    let displaced = same_gm.insert(to_pos, moved_gem).and_then(|v| {
                                        v.as_object()
                                            .and_then(|o| o.get("item_template_id"))
                                            .and_then(PlayerJson::as_u64)
                                            .or_else(|| v.as_u64())
                                    });
                                    return_old_tid_to_bag(p, displaced, now_ts, &mut delta);
                                    entry.insert("va_halidom".into(), PlayerJson::Object(same_gm));
                                } else {
                                    let tk = to_hid.to_string();
                                    let mut to_entry = info
                                        .get(&tk)
                                        .and_then(PlayerJson::as_object)
                                        .cloned()
                                        .unwrap_or_else(|| {
                                            BTreeMap::from([
                                                ("halidomId".into(), PlayerJson::from(to_hid)),
                                                ("id".into(), PlayerJson::from(to_hid)),
                                                ("reinforceLevel".into(), PlayerJson::from(1u32)),
                                                ("reinforceExp".into(), PlayerJson::from(0u32)),
                                                ("progressLevel".into(), PlayerJson::from(0u32)),
                                                ("wash_num".into(), PlayerJson::from(0u32)),
                                                ("va_halidom".into(), PlayerJson::empty_object()),
                                                (
                                                    "va_wash_attr".into(),
                                                    PlayerJson::Array(Vec::new()),
                                                ),
                                            ])
                                        });
                                    let mut to_gm = to_entry
                                        .get("va_halidom")
                                        .and_then(PlayerJson::as_object)
                                        .cloned()
                                        .unwrap_or_default();
                                    let displaced = to_gm.insert(to_pos, moved_gem).and_then(|v| {
                                        v.as_object()
                                            .and_then(|o| o.get("item_template_id"))
                                            .and_then(PlayerJson::as_u64)
                                            .or_else(|| v.as_u64())
                                    });
                                    return_old_tid_to_bag(p, displaced, now_ts, &mut delta);
                                    to_entry.insert("va_halidom".into(), PlayerJson::Object(to_gm));
                                    info.insert(tk, PlayerJson::Object(to_entry));
                                }
                            }
                        }
                        _ => {}
                    }
                    let out = PlayerJson::Object(entry);
                    info.insert(hk, out.clone());
                    st.insert("halidomInfo".into(), PlayerJson::Object(info));
                    p.va_config
                        .insert("halidom_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok((delta, out))
                },
                |_, out| match m {
                    "halidom.reinforceHaildom" => {
                        let new_lv = out
                            .get("reinforceLevel")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(1) as i32;
                        let exp = out
                            .get("reinforceExp")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0) as i32;
                        vmap!(
                            "newLevel" => new_lv,
                            "exp" => exp,
                            "cost" => Value::empty_array()
                        )
                    }
                    "halidom.washHalidom" => {
                        let w = out
                            .get("va_wash_attr")
                            .map(player_json_to_amf3)
                            .unwrap_or_else(Value::empty_array);
                        vmap!("wash_attr" => w)
                    }
                    _ => Value::String("ok".into()),
                },
            )
        }

        // --- Counsellor & CounsellorEquip ---
        "counsellor.add"
        | "counsellor.remove"
        | "counsellor.addEquip"
        | "counsellor.removeEquip"
        | "counsellor.transferEquip"
        | "counsellor.receiveReturn" => {
            let a0 = arg_i64(req, 0).unwrap_or(1).max(0) as u64;
            let a1 = arg_i64(req, 1).unwrap_or(0).max(0) as u64;
            let a2 = arg_i64(req, 2).unwrap_or(0).max(0) as u64;
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    match m {
                        "counsellor.add" => {
                            let pos = (a0 as u8).max(1);
                            let item_id = resolve_any_item_id(p, a1)
                                .ok_or_else(|| PlayerError::ItemNotFound(a1.to_string()))?;
                            let gid = resolve_bag_gid(p, item_id)
                                .ok_or_else(|| PlayerError::ItemNotFound(item_id.to_string()))?;
                            let (mut taken, rm_d) = p.remove_item_by_gid_with_delta(gid, 1)?;
                            delta.merge(rm_d);
                            taken.gid = 0;
                            taken.item_num = 1;
                            if let Some(old_c) = p.formation.counsellor.insert(pos, taken) {
                                if let Ok(add_d) = return_item_instance_to_bag(p, old_c) {
                                    delta.merge(add_d);
                                }
                            }
                        }
                        "counsellor.remove" => {
                            let pos = (a0 as u8).max(1);
                            if let Some(old_c) = p.formation.counsellor.remove(&pos) {
                                if let Ok(add_d) = return_item_instance_to_bag(p, old_c) {
                                    delta.merge(add_d);
                                }
                            }
                            if let Some(old_eqs) = p.formation.counsellor_equips.remove(&pos) {
                                for (_, eq) in old_eqs {
                                    if let Ok(add_d) = return_item_instance_to_bag(p, eq) {
                                        delta.merge(add_d);
                                    }
                                }
                            }
                        }
                        "counsellor.addEquip" => {
                            // Lua sends {counsellor_item_id, equip_type, equip_item_id}
                            let pos = p
                                .formation
                                .counsellor
                                .iter()
                                .find_map(|(&pos, it)| (it.item_id == a0).then_some(pos))
                                .unwrap_or((a0 as u8).max(1));
                            let eq_slot = (a1 as u8).max(1);
                            let eq_id = resolve_any_item_id(p, a2)
                                .ok_or_else(|| PlayerError::ItemNotFound(a2.to_string()))?;
                            let gid = resolve_bag_gid(p, eq_id)
                                .ok_or_else(|| PlayerError::ItemNotFound(eq_id.to_string()))?;
                            let (mut taken, rm_d) = p.remove_item_by_gid_with_delta(gid, 1)?;
                            delta.merge(rm_d);
                            taken.gid = 0;
                            taken.item_num = 1;
                            if let Some(old_eq) = p
                                .formation
                                .counsellor_equips
                                .entry(pos)
                                .or_default()
                                .insert(eq_slot, taken)
                            {
                                if let Ok(add_d) = return_item_instance_to_bag(p, old_eq) {
                                    delta.merge(add_d);
                                }
                            }
                        }
                        "counsellor.removeEquip" => {
                            // Lua sends {counsellor_item_id, equip_type}
                            let pos = p
                                .formation
                                .counsellor
                                .iter()
                                .find_map(|(&pos, it)| (it.item_id == a0).then_some(pos))
                                .unwrap_or((a0 as u8).max(1));
                            let eq_slot = (a1 as u8).max(1);
                            if let Some(old_eq) = p
                                .formation
                                .counsellor_equips
                                .get_mut(&pos)
                                .and_then(|m| m.remove(&eq_slot))
                            {
                                if let Ok(add_d) = return_item_instance_to_bag(p, old_eq) {
                                    delta.merge(add_d);
                                }
                            }
                        }
                        "counsellor.transferEquip" => {
                            // Lua sends {dst_counsellor_id, src_counsellor_id, equip_type}
                            let dst_pos = p
                                .formation
                                .counsellor
                                .iter()
                                .find_map(|(&pos, it)| (it.item_id == a0).then_some(pos))
                                .unwrap_or((a0 as u8).max(1));
                            let src_pos = p
                                .formation
                                .counsellor
                                .iter()
                                .find_map(|(&pos, it)| (it.item_id == a1).then_some(pos))
                                .unwrap_or((a1 as u8).max(1));
                            let eq_slot = (a2 as u8).max(1);
                            let moved = p
                                .formation
                                .counsellor_equips
                                .get_mut(&src_pos)
                                .and_then(|m| m.remove(&eq_slot));
                            if let Some(eq) = moved {
                                if let Some(old_dst) = p
                                    .formation
                                    .counsellor_equips
                                    .entry(dst_pos)
                                    .or_default()
                                    .insert(eq_slot, eq)
                                {
                                    if let Ok(add_d) = return_item_instance_to_bag(p, old_dst) {
                                        delta.merge(add_d);
                                    }
                                }
                            }
                        }
                        "counsellor.receiveReturn" => {
                            if let Some(cid) = resolve_any_item_id(p, a0) {
                                let (_, d) = mutate_item_anywhere(p, cid, |it| {
                                    it.va_item_text.insert(
                                        "counsellor_wash_return".into(),
                                        PlayerJson::Array(Vec::new()),
                                    );
                                })?;
                                delta.merge(d);
                            }
                        }
                        _ => {}
                    }
                    p.recalculate_fight_force();
                    Ok((delta, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.upgradeCounsellor"
        | "forge.upgradeCounsellorStar"
        | "forge.awakeCounsellor"
        | "forge.washCounsellor"
        | "forge.directionalWashCounsellor"
        | "forge.equipAttrToCounsellor"
        | "forge.unlockCounsellorWashPos"
        | "forge.upgradeCounsellorEquip"
        | "forge.upgradeCounsellorEquipStar" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let arg1 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            let arg2 = arg_i64(req, 2).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let ensure_wash_slots = |it: &mut gserver_player::BagItem| -> Vec<PlayerJson> {
                        let existing = it
                            .va_item_text
                            .get("counsellor_wash")
                            .and_then(PlayerJson::as_array)
                            .map(<[PlayerJson]>::to_vec)
                            .unwrap_or_default();
                        let mut slots = Vec::with_capacity(6);
                        for idx in 0..6usize {
                            if let Some(obj) = existing.get(idx).filter(|v| v.as_object().is_some())
                            {
                                slots.push(obj.clone());
                            } else {
                                let mut cell = BTreeMap::new();
                                cell.insert("is_lock".into(), PlayerJson::Bool(idx >= 2));
                                cell.insert("is_lock_attr".into(), PlayerJson::Bool(false));
                                slots.push(PlayerJson::Object(cell));
                            }
                        }
                        slots
                    };
                    let (out_val, d) = mutate_item_anywhere(p, item_id, |it| match m {
                        "forge.upgradeCounsellor" => {
                            let cur_lv = va_u32_p(it, "progress_level", 1);
                            let step = arg1.clamp(1, 50);
                            let next_lv = cur_lv.saturating_add(step).min(100);
                            let next_exp = va_u32_p(it, "total_exp", 0)
                                .saturating_add(step.saturating_mul(100));
                            it.va_item_text
                                .insert("progress_level".into(), PlayerJson::from(next_lv));
                            it.va_item_text
                                .insert("total_exp".into(), PlayerJson::from(next_exp));
                            Value::dense_array(vec![
                                Value::Bool(true),
                                vmap!("level" => next_lv as i32, "exp" => next_exp as i32),
                            ])
                        }
                        "forge.upgradeCounsellorEquip" => {
                            let cur_lv = va_u32_p(it, "progress_level", 0)
                                .max(va_u32_p(it, "reinforce_level", 0));
                            let step = arg1.clamp(1, 50);
                            let next_lv = cur_lv.saturating_add(step).min(100);
                            it.va_item_text
                                .insert("progress_level".into(), PlayerJson::from(next_lv));
                            it.va_item_text
                                .insert("reinforce_level".into(), PlayerJson::from(next_lv));
                            vmap!("level" => next_lv as i32)
                        }
                        "forge.upgradeCounsellorStar" | "forge.upgradeCounsellorEquipStar" => {
                            let max_star = if m == "forge.upgradeCounsellorEquipStar" {
                                25
                            } else {
                                50
                            };
                            let next_star =
                                va_u32_p(it, "star_level", 0).saturating_add(1).min(max_star);
                            it.va_item_text
                                .insert("star_level".into(), PlayerJson::from(next_star));
                            Value::String("ok".into())
                        }
                        "forge.awakeCounsellor" => {
                            let cur_aw = va_u32_p(it, "counsellor_awake", 0);
                            let next_aw = cur_aw.saturating_add(1).min(120);
                            it.va_item_text
                                .insert("counsellor_awake".into(), PlayerJson::from(next_aw));
                            Value::String("ok".into())
                        }
                        "forge.unlockCounsellorWashPos" => {
                            let mut slots = ensure_wash_slots(it);
                            let idx = (arg1 as usize).saturating_sub(1).min(5);
                            if let Some(obj) = slots[idx].as_object_mut() {
                                obj.insert("is_lock".into(), PlayerJson::Bool(false));
                            }
                            it.va_item_text
                                .insert("counsellor_wash".into(), PlayerJson::Array(slots));
                            Value::String("ok".into())
                        }
                        "forge.washCounsellor" => {
                            let slots = ensure_wash_slots(it);
                            it.va_item_text
                                .insert("counsellor_wash".into(), PlayerJson::Array(slots));
                            let mix = now_ts
                                .wrapping_mul(6_364_136_223_846_793_005)
                                .wrapping_add(item_id.wrapping_mul(2_654_435_761));
                            let attr_id = ((mix >> 16) % 9 + 1) as u32;
                            let attr_quality = ((mix >> 24) % 5 + 3) as u32; // 3..=7
                            let base_val = if attr_id <= 5 { 90u32 } else { 180u32 };
                            let attr_num = base_val.saturating_mul(attr_quality);
                            let mut tmp = BTreeMap::new();
                            tmp.insert("is_lock".into(), PlayerJson::Bool(false));
                            tmp.insert("is_lock_attr".into(), PlayerJson::Bool(false));
                            tmp.insert("attr_id".into(), PlayerJson::from(attr_id));
                            tmp.insert("attr_num".into(), PlayerJson::from(attr_num));
                            tmp.insert("attr_type".into(), PlayerJson::from(1u32));
                            tmp.insert("attr_quality".into(), PlayerJson::from(attr_quality));
                            let tmp_json = PlayerJson::Object(tmp);
                            it.va_item_text
                                .insert("wash_tmp".into(), tmp_json.clone());
                            vmap!(
                                "washTmp" => player_json_to_amf3(&tmp_json),
                                "addReturn" => Value::empty_array(),
                            )
                        }
                        "forge.equipAttrToCounsellor" => {
                            let mut slots = ensure_wash_slots(it);
                            if let Some(tmp_obj) = it
                                .va_item_text
                                .get("wash_tmp")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                            {
                                if let Some(tmp_attr_id) =
                                    tmp_obj.get("attr_id").and_then(PlayerJson::as_u64)
                                {
                                    let target_idx = slots
                                        .iter()
                                        .position(|s| {
                                            s.as_object().is_some_and(|o| {
                                                !o.get("is_lock")
                                                    .and_then(PlayerJson::as_bool)
                                                    .unwrap_or(false)
                                                    && o.get("attr_id")
                                                        .and_then(PlayerJson::as_u64)
                                                        == Some(tmp_attr_id)
                                            })
                                        })
                                        .or_else(|| {
                                            slots.iter().position(|s| {
                                                s.as_object().is_some_and(|o| {
                                                    !o.get("is_lock")
                                                        .and_then(PlayerJson::as_bool)
                                                        .unwrap_or(false)
                                                        && o.get("attr_id").is_none()
                                                })
                                            })
                                        })
                                        .unwrap_or(0);
                                    let mut placed = tmp_obj;
                                    placed.insert("is_lock".into(), PlayerJson::Bool(false));
                                    placed.insert("is_lock_attr".into(), PlayerJson::Bool(false));
                                    slots[target_idx] = PlayerJson::Object(placed);
                                }
                            }
                            it.va_item_text
                                .insert("wash_tmp".into(), PlayerJson::empty_object());
                            let wash_json = PlayerJson::Array(slots);
                            it.va_item_text
                                .insert("counsellor_wash".into(), wash_json.clone());
                            vmap!(
                                "wash" => player_json_to_amf3(&wash_json),
                                "addReturn" => Value::empty_array(),
                            )
                        }
                        "forge.directionalWashCounsellor" => {
                            let mut slots = ensure_wash_slots(it);
                            let target_idx = slots
                                .iter()
                                .position(|s| {
                                    s.as_object().is_some_and(|o| {
                                        !o.get("is_lock")
                                            .and_then(PlayerJson::as_bool)
                                            .unwrap_or(false)
                                            && o.get("attr_id").is_none()
                                    })
                                })
                                .unwrap_or(0);
                            let attr_id = arg2.clamp(1, 9);
                            let attr_quality = 6u32;
                            let attr_num = if attr_id <= 5 { 540u32 } else { 1080u32 };
                            let mut cell = BTreeMap::new();
                            cell.insert("is_lock".into(), PlayerJson::Bool(false));
                            cell.insert("is_lock_attr".into(), PlayerJson::Bool(false));
                            cell.insert("attr_id".into(), PlayerJson::from(attr_id));
                            cell.insert("attr_num".into(), PlayerJson::from(attr_num));
                            cell.insert("attr_type".into(), PlayerJson::from(1u32));
                            cell.insert("attr_quality".into(), PlayerJson::from(attr_quality));
                            slots[target_idx] = PlayerJson::Object(cell);
                            let wash_json = PlayerJson::Array(slots);
                            it.va_item_text
                                .insert("counsellor_wash".into(), wash_json.clone());
                            vmap!(
                                "wash" => player_json_to_amf3(&wash_json),
                                "addReturn" => Value::empty_array(),
                            )
                        }
                        _ => Value::String("ok".into()),
                    })?;
                    Ok((d, out_val))
                },
                |_, out_val| out_val,
            )
        }

        // --- Protection (Bảo Hộ Thần Thú) ---
        "protection.open" => ctx.mutate_sync_user(
            |p| {
                let slot = arg_i64(req, 0).unwrap_or(1).max(1) as u8;
                if !p.formation.protection.contains_key(&slot) {
                    p.consume_currency(CurrencyType::Gold, 200, now_ts)?;
                    p.formation.protection.insert(slot, None);
                }
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),

        "protection.addGodAnimal" => {
            let slot = arg_i64(req, 0).unwrap_or(1).max(1) as u8;
            let raw_id = arg_i64(req, 1).unwrap_or(0);
            if raw_id <= 0 {
                return rpc_err("item_not_found");
            }
            ctx.mutate_sync_ok(|p| {
                let item_id = resolve_any_item_id(p, raw_id as u64)
                    .ok_or_else(|| PlayerError::ItemNotFound(raw_id.to_string()))?;
                let gid = resolve_bag_gid(p, item_id)
                    .ok_or_else(|| PlayerError::ItemNotFound(item_id.to_string()))?;
                let (mut taken, mut delta) = p.remove_item_by_gid_with_delta(gid, 1)?;
                taken.gid = 0;
                taken.item_num = 1;
                if let Some(Some(old_it)) = p.formation.protection.insert(slot, Some(taken)) {
                    if let Ok(add_d) = return_item_instance_to_bag(p, old_it) {
                        delta.merge(add_d);
                    }
                }
                p.recalculate_fight_force();
                Ok(delta)
            })
        }
        _ => None,
    }
}

const ARM_HOUSE_DAILY_EXP_LIMIT: u64 = 10_000_000;
const ARM_HOUSE_STAGE_19091_COSTS: [u32; 15] = [
    10, 20, 25, 35, 45, 50, 60, 65, 75, 85, 90, 100, 105, 115, 125,
];
const ARM_HOUSE_STAGE_CUM_EXP: [u64; 16] = [
    695_000,
    2_135_000,
    4_330_000,
    7_315_000,
    11_115_000,
    15_760_000,
    21_270_000,
    27_680_000,
    35_020_000,
    43_300_000,
    52_560_000,
    62_835_000,
    74_150_000,
    86_530_000,
    100_000_000,
    113_705_000,
];
const ARM_HOUSE_LEVEL_COSTS: [(u32, u64); 67] = [
    (19034, 250),
    (19035, 250),
    (18201, 250),
    (18211, 100),
    (18215, 100),
    (18216, 100),
    (18219, 100),
    (18220, 100),
    (18221, 100),
    (18222, 100),
    (19025, 250),
    (19014, 100),
    (19016, 100),
    (10031, 100),
    (10043, 250),
    (10044, 250),
    (19090, 100),
    (18234, 250),
    (18236, 250),
    (19032, 250),
    (19033, 100),
    (19046, 250),
    (19065, 250),
    (19094, 250),
    (19095, 250),
    (19038, 250),
    (19039, 250),
    (19040, 250),
    (19041, 250),
    (18235, 45000),
    (18237, 45000),
    (18241, 45000),
    (19042, 45000),
    (19047, 45000),
    (19085, 45000),
    (19102, 250),
    (19062, 250),
    (19071, 250),
    (19083, 250),
    (19084, 250),
    (19087, 250),
    (19088, 250),
    (19092, 250),
    (19075, 250),
    (19076, 250),
    (19077, 250),
    (19078, 250),
    (19103, 45000),
    (19063, 45000),
    (19072, 45000),
    (19079, 45000),
    (19085, 45000),
    (19130, 250),
    (19128, 250),
    (19125, 250),
    (19118, 250),
    (19115, 250),
    (19111, 250),
    (19105, 250),
    (19108, 250),
    (19109, 90000),
    (19131, 45000),
    (19119, 45000),
    (19116, 45000),
    (19106, 45000),
    (19112, 45000),
    (19091, 1000),
];

fn plan_arm_house_onekey(
    p: &gserver_player::PlayerProfile,
    exp: u64,
    rank: usize,
    today_exp: u64,
) -> (Vec<(u32, u32)>, u64) {
    let rem_today = ARM_HOUSE_DAILY_EXP_LIMIT.saturating_sub(today_exp);
    let stage_cap = ARM_HOUSE_STAGE_CUM_EXP
        .get(rank)
        .copied()
        .unwrap_or_else(|| {
            113_705_000u64
                .saturating_add((rank.saturating_sub(15) as u64).saturating_mul(15_000_000))
        });
    let rem_stage = stage_cap.saturating_sub(exp);
    let mut need = rem_today.min(rem_stage);
    if need == 0 {
        return (Vec::new(), 0);
    }
    let mut out = Vec::new();
    let mut used_tids = std::collections::BTreeSet::new();
    let mut total_gain = 0u64;
    for &(tid, unit_exp) in &ARM_HOUSE_LEVEL_COSTS {
        if need == 0 {
            break;
        }
        if !used_tids.insert(tid) || unit_exp == 0 {
            continue;
        }
        let avail = p.inventory.count_by_template(tid);
        if avail == 0 {
            continue;
        }
        let max_cnt = need.div_ceil(unit_exp).min(avail).min(u64::from(u32::MAX)) as u32;
        if max_cnt == 0 {
            continue;
        }
        let gain = u64::from(max_cnt).saturating_mul(unit_exp);
        out.push((tid, max_cnt));
        total_gain = total_gain.saturating_add(gain);
        need = need.saturating_sub(gain);
    }
    (out, total_gain)
}
