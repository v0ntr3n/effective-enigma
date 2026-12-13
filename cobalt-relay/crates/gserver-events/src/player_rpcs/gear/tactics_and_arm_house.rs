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

fn swap_bag_item_into_map(
    p: &mut gserver_player::PlayerProfile,
    map: &mut BTreeMap<String, PlayerJson>,
    key: String,
    raw_id: u32,
    require_gem: bool,
    now_ts: u64,
    delta: &mut BagDelta,
) -> Result<(), PlayerError> {
    let gid = resolve_bag_gid(p, u64::from(raw_id))
        .ok_or_else(|| PlayerError::ItemNotFound(raw_id.to_string()))?;
    if require_gem && gserver_player::BagType::from_gid(gid) != Some(gserver_player::BagType::Gem) {
        return Err(PlayerError::InvalidParameter("not_a_gem".into()));
    }
    let (taken, rm_d) = p.remove_item_by_gid_with_delta(gid, 1)?;
    delta.merge(rm_d);
    let old = map.get(&key).and_then(PlayerJson::as_u64);
    return_old_tid_to_bag(p, old, now_ts, delta);
    map.insert(key, PlayerJson::from(taken.item_template_id));
    Ok(())
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let now_ts = ctx.now_ts;
    let _ = (uid, now_ts);
    match m {
        "yanWu.addYanWuSoul" | "yanWu.removeYanWuSoul" | "yanWu.transferYanWuSoul" => {
            let a0 = arg_i64(req, 0).unwrap_or(0).max(0) as u64;
            let a1 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            let a2 = arg_i64(req, 2).unwrap_or(0).max(0) as u64;
            ctx.mutate_sync_ok(|p| {
                let Some(item_id) = resolve_any_item_id(p, a0) else {
                    return Ok(BagDelta::new());
                };
                let mut delta = BagDelta::new();
                if m == "yanWu.addYanWuSoul" && a2 > 0 {
                    if let Some(gid) = resolve_bag_gid(p, a2) {
                        let (soul, d) = p.remove_item_by_gid_with_delta(gid, 1)?;
                        delta.merge(d);
                        let (_, d2) = mutate_item_anywhere(p, item_id, |it| {
                            let mut sm = it
                                .va_item_text
                                .get("yanwu_soul")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            sm.insert(a1.to_string(), PlayerJson::from(soul.item_template_id));
                            it.va_item_text.insert("yanwu_soul".into(), PlayerJson::Object(sm));
                        })?;
                        delta.merge(d2);
                    }
                } else if m == "yanWu.removeYanWuSoul" {
                    let (removed_tid, d2) = mutate_item_anywhere(p, item_id, |it| {
                        let mut sm = it
                            .va_item_text
                            .get("yanwu_soul")
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        let old = sm.remove(&a1.to_string()).and_then(|v| v.as_u64()).unwrap_or(0) as u32;
                        it.va_item_text.insert("yanwu_soul".into(), PlayerJson::Object(sm));
                        old
                    })?;
                    delta.merge(d2);
                    if removed_tid > 0 {
                        if let Ok((_, add_d)) = p.add_item_with_delta(removed_tid, 1, now_ts) {
                            delta.merge(add_d);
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
                    p.consume_currency(CurrencyType::Copper, u64::from(steps) * 2_000, now_ts)?;
                    let ((lv, exp), d) = mutate_item_anywhere(p, item_id, |it| {
                        let next_lv = va_u32_p(it, "reinforce_level", 1)
                            .saturating_add(steps)
                            .min(100);
                        let next_exp = va_u32_p(it, "reinforce_exp", 0)
                            .saturating_add(steps.saturating_mul(100));
                        it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(next_lv));
                        it.va_item_text.insert("reinforce_exp".into(), PlayerJson::from(next_exp));
                        (next_lv, next_exp)
                    })?;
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
                    p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                    let (lv, d) = mutate_item_anywhere(p, item_id, |it| {
                        let next = va_u32_p(it, "progress_level", 0).saturating_add(1).min(50);
                        it.va_item_text.insert("progress_level".into(), PlayerJson::from(next));
                        next
                    })?;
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
                |p| Ok((p.compose_item_from_frag(frag_tid, count, Some(ds), now_ts)?.bag_deltas, ())),
                |_, ()| Value::String("ok".into()),
            )
        }

        // --- SoulSkill (Võ Kỹ) ---
        "soulSkill.addSoulSkill" | "soulSkill.addMultiSoulSkill" => {
            let pos = arg_i64(req, 0).unwrap_or(0).max(0) as u8;
            let slot = arg_i64(req, 1).unwrap_or(1).max(1) as u8;
            let raw_id = arg_i64(req, 2).unwrap_or(0);
            if raw_id <= 0 {
                return rpc_err("item_not_found");
            }
            ctx.mutate_sync_ok(|p| {
                let item_id = resolve_any_item_id(p, raw_id as u64)
                    .ok_or_else(|| PlayerError::ItemNotFound(raw_id.to_string()))?;
                equip_nested_slot(p, |pr| &mut pr.formation.soul_skill, pos, slot, item_id, now_ts)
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
            ctx.mutate_sync(
                |p| {
                    p.consume_currency(CurrencyType::Copper, 3_000, now_ts)?;
                    let ((lv, exp), d) = mutate_item_anywhere(p, item_id, |it| {
                        let next_lv = va_u32_p(it, "reinforce_level", 1).saturating_add(1).min(60);
                        let next_exp = va_u32_p(it, "reinforce_exp", 0).saturating_add(100);
                        it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(next_lv));
                        it.va_item_text.insert("reinforce_exp".into(), PlayerJson::from(next_exp));
                        (next_lv, next_exp)
                    })?;
                    Ok((d, (lv, exp)))
                },
                |_, (lv, exp)| vmap!("level" => lv as i32, "exp" => exp as i32),
            )
        }

        "forge.upgradeSoulSkill" | "forge.awakeSoulSkill" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let key = if m == "forge.awakeSoulSkill" { "awake_level" } else { "star_level" };
            ctx.mutate_sync_ok(|p| {
                p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                let (_, d) = mutate_item_anywhere(p, item_id, |it| {
                    let next = va_u32_p(it, key, 0).saturating_add(1).min(10);
                    it.va_item_text.insert(key.into(), PlayerJson::from(next));
                })?;
                Ok(d)
            })
        }

        // --- BingFu & BingShu ---
        "bingfu.getInfo"
        | "bingfu.compose"
        | "bingfu.levelUp"
        | "bingfu.addStar"
        | "bingfu.equip"
        | "bingfu.unload"
        | "bingfu.transfer"
        | "bingfu.reborn" => handle_bing_collection_rpc(ctx, req, m, "bingfu_state"),

        "bingshu.getInfo"
        | "bingshu.compose"
        | "bingshu.levelUp"
        | "bingshu.upgrade"
        | "bingshu.equip"
        | "bingshu.unload"
        | "bingshu.reborn" => handle_bing_collection_rpc(ctx, req, m, "bingshu_state"),

        // --- ArmHouse (Võ Khố) ---
        "armHouse.getInfo" => ctx.read_profile(|p| {
            let st = p.va_config.get("arm_house").and_then(PlayerJson::as_object);
            let get_i = |k: &str| st.and_then(|s| s.get(k)).and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
            vmap!("exp" => get_i("exp"), "rank" => get_i("rank"), "todayExp" => get_i("todayExp"))
        }),

        "armHouse.checkUseful" => rpc_ok(Value::Bool(true)),

        "armHouse.getOneKeyLvUpItem" => rpc_ok(Value::empty_array()),

        "armHouse.levelUp" | "armHouse.onekeyLvUp" | "armHouse.forceLvUp" | "armHouse.rankUp" => {
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p.va_config.get("arm_house").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut exp = st.get("exp").and_then(PlayerJson::as_u64).unwrap_or(0);
                    let mut rank = st.get("rank").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    let mut today = st.get("todayExp").and_then(PlayerJson::as_u64).unwrap_or(0);
                    if m == "armHouse.rankUp" {
                        p.consume_currency(
                            CurrencyType::Copper,
                            u64::from(rank + 1).saturating_mul(25_000),
                            now_ts,
                        )?;
                        rank = rank.saturating_add(1).min(50);
                    } else {
                        let gain = if m == "armHouse.onekeyLvUp" { 1000 } else { 200 };
                        p.consume_currency(CurrencyType::Copper, (gain / 200) * 10_000, now_ts)?;
                        exp = exp.saturating_add(gain);
                        today = today.saturating_add(gain);
                    }
                    st.insert("exp".into(), PlayerJson::from(exp));
                    st.insert("rank".into(), PlayerJson::from(rank));
                    st.insert("todayExp".into(), PlayerJson::from(today));
                    p.va_config.insert("arm_house".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok((exp, rank, today))
                },
                |_, (exp, rank, today)| {
                    vmap!("exp" => exp, "rank" => rank as i32, "todayExp" => today)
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
            let a1 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            let a2 = arg_i64(req, 2).unwrap_or(0).max(0) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut st = p.va_config.get("halidom_state").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut info = st.get("halidomInfo").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let hk = hid.to_string();
                    let mut entry = info.get(&hk).and_then(PlayerJson::as_object).cloned().unwrap_or_else(|| {
                        BTreeMap::from([
                            ("halidomId".into(), PlayerJson::from(hid)),
                            ("id".into(), PlayerJson::from(hid)),
                            ("level".into(), PlayerJson::from(1u32)),
                            ("progress".into(), PlayerJson::from(0u32)),
                            ("va_gem".into(), PlayerJson::empty_object()),
                            ("wash_attr".into(), PlayerJson::empty_object()),
                        ])
                    });
                    match m {
                        "halidom.reinforceHaildom" => {
                            let lv = entry.get("level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32;
                            p.consume_currency(CurrencyType::Copper, u64::from(lv).saturating_mul(5_000), now_ts)?;
                            entry.insert("level".into(), PlayerJson::from(lv.saturating_add(1).min(100)));
                        }
                        "halidom.progressHaildom" => {
                            let pr = entry.get("progress").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                            p.consume_currency(CurrencyType::Copper, u64::from(pr + 1).saturating_mul(15_000), now_ts)?;
                            entry.insert("progress".into(), PlayerJson::from(pr.saturating_add(1).min(50)));
                        }
                        "halidom.washHalidom" => {
                            p.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;
                            let mut w = entry.get("wash_attr").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                            w.insert("1".into(), PlayerJson::from(1500u32));
                            w.insert("9".into(), PlayerJson::from(250u32));
                            entry.insert("wash_attr".into(), PlayerJson::Object(w));
                        }
                        "halidom.washLock" | "halidom.washUnLock" => {
                            let mut lk = entry.get("wash_lock").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                            if m == "halidom.washLock" {
                                lk.insert(a1.to_string(), PlayerJson::from(1u32));
                            } else {
                                lk.remove(&a1.to_string());
                            }
                            entry.insert("wash_lock".into(), PlayerJson::Object(lk));
                        }
                        "halidom.rebornHalidom" => {
                            let old_lv = entry.get("level").and_then(PlayerJson::as_u64).unwrap_or(1);
                            let old_pr = entry.get("progress").and_then(PlayerJson::as_u64).unwrap_or(0);
                            let refund = old_lv.saturating_sub(1).saturating_mul(5_000)
                                .saturating_add(old_pr.saturating_mul(15_000));
                            if refund > 0 {
                                p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                                p.grant_currency(CurrencyType::Copper, refund, now_ts);
                            }
                            entry.insert("level".into(), PlayerJson::from(1u32));
                            entry.insert("progress".into(), PlayerJson::from(0u32));
                        }
                        "halidom.addGem" => {
                            let mut gm = entry.get("va_gem").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                            swap_bag_item_into_map(p, &mut gm, a1.to_string(), a2, true, now_ts, &mut delta)?;
                            entry.insert("va_gem".into(), PlayerJson::Object(gm));
                        }
                        "halidom.removeGem" => {
                            let mut gm = entry.get("va_gem").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                            let old = gm.remove(&a1.to_string()).and_then(|v| v.as_u64());
                            return_old_tid_to_bag(p, old, now_ts, &mut delta);
                            entry.insert("va_gem".into(), PlayerJson::Object(gm));
                        }
                        _ => {}
                    }
                    let out = PlayerJson::Object(entry);
                    info.insert(hk, out.clone());
                    st.insert("halidomInfo".into(), PlayerJson::Object(info));
                    p.va_config.insert("halidom_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok((delta, out))
                },
                |_, out| match m {
                    "halidom.washHalidom" => out.get("wash_attr").map(player_json_to_amf3).unwrap_or_else(Value::empty_array),
                    "halidom.rebornHalidom" => Value::empty_array(),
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
            let a0 = arg_i64(req, 0).unwrap_or(1).max(0) as u32;
            let a1 = arg_i64(req, 1).unwrap_or(0).max(0) as u32;
            let a2 = arg_i64(req, 2).unwrap_or(0).max(0) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut st = p.va_config.get("counsellor_state").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut slots = st.get("slots").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut equips = st.get("equips").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    match m {
                        "counsellor.add" => {
                            swap_bag_item_into_map(p, &mut slots, a0.to_string(), a1, false, now_ts, &mut delta)?;
                        }
                        "counsellor.remove" => {
                            let old = slots.remove(&a0.to_string()).and_then(|v| v.as_u64());
                            return_old_tid_to_bag(p, old, now_ts, &mut delta);
                        }
                        "counsellor.addEquip" => {
                            swap_bag_item_into_map(p, &mut equips, format!("{a0}_{a1}"), a2, false, now_ts, &mut delta)?;
                        }
                        "counsellor.removeEquip" => {
                            let old = equips.remove(&format!("{a0}_{a1}")).and_then(|v| v.as_u64());
                            return_old_tid_to_bag(p, old, now_ts, &mut delta);
                        }
                        "counsellor.transferEquip" => {
                            let k0 = format!("{a0}_{a1}");
                            let k1 = format!("{a2}_{a1}");
                            let v0 = equips.remove(&k0);
                            let v1 = equips.remove(&k1);
                            if let Some(v) = v0 { equips.insert(k1, v); }
                            if let Some(v) = v1 { equips.insert(k0, v); }
                        }
                        _ => {}
                    }
                    st.insert("slots".into(), PlayerJson::Object(slots));
                    st.insert("equips".into(), PlayerJson::Object(equips));
                    p.va_config.insert("counsellor_state".into(), PlayerJson::Object(st));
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
            ctx.mutate_sync(
                |p| {
                    p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                    let ((lv, exp), d) = mutate_item_anywhere(p, item_id, |it| {
                        let key = if m.contains("Star") {
                            "star_level"
                        } else if m.contains("awake") {
                            "awake_level"
                        } else {
                            "reinforce_level"
                        };
                        let next_lv = va_u32_p(it, key, if key == "reinforce_level" { 1 } else { 0 })
                            .saturating_add(1)
                            .min(100);
                        let next_exp = va_u32_p(it, "reinforce_exp", 0).saturating_add(100);
                        it.va_item_text.insert(key.into(), PlayerJson::from(next_lv));
                        it.va_item_text.insert("reinforce_exp".into(), PlayerJson::from(next_exp));
                        (next_lv, next_exp)
                    })?;
                    Ok((d, (lv, exp)))
                },
                |_, (lv, exp)| {
                    if m == "forge.upgradeCounsellorEquip" || m == "forge.upgradeCounsellor" {
                        vmap!("level" => lv as i32, "exp" => exp as i32)
                    } else {
                        Value::String("ok".into())
                    }
                },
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
