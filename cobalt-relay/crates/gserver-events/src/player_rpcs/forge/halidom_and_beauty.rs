use super::*;
use gserver_player::PlayerProfile;

fn deduct_item_copper(
    p: &mut PlayerProfile,
    tid: u32,
    qty: u32,
    copper: u64,
    now_ts: u64,
    delta: &mut BagDelta,
) -> Result<(), PlayerError> {
    let avail = p.inventory.count_by_template(tid);
    if avail < u64::from(qty) {
        return Err(PlayerError::InsufficientItemCount {
            template_id: tid,
            available: avail,
            required: u64::from(qty),
        });
    }
    if copper > 0 {
        p.consume_currency(CurrencyType::Copper, copper, now_ts)?;
    }
    if qty > 0 {
        delta.merge(p.remove_item_by_template_with_delta(tid, qty)?.1);
    }
    Ok(())
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    let _ = (uid, is_tm, now_ts, now_i64);
    match m {
        "generalBook.levelUpUseItem" | "generalBook.levelUpByStar" => {
            let book_id = arg_i64(req, 0).unwrap_or(1).clamp(1, 3) as u32;
            let cost_tid = if m == "generalBook.levelUpUseItem" {
                15_005u32
            } else {
                10_010u32
            };
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    deduct_item_copper(p, cost_tid, 10, 10_000, now_ts, &mut delta)?;
                    let mut books = p
                        .va_config
                        .get("general_book")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let k = book_id.to_string();
                    let mut sub = books
                        .get(&k)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let next_lv = sub
                        .get("level")
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0)
                        .max(0)
                        .saturating_add(1) as u32;
                    let next_exp = sub
                        .get("total_exp")
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0)
                        .max(0)
                        .saturating_add(100) as u32;
                    sub.insert("level".into(), PlayerJson::from(next_lv));
                    sub.insert("total_exp".into(), PlayerJson::from(next_exp));
                    books.insert(k, PlayerJson::Object(sub));
                    p.va_config
                        .insert("general_book".into(), PlayerJson::Object(books));
                    p.recalculate_fight_force();
                    Ok((delta, (next_lv, next_exp)))
                },
                |_, (lv, exp)| {
                    vmap!(
                        "ret" => "ok",
                        "level" => lv as i32,
                        "total_exp" => exp as i32,
                        "star_exp" => Value::empty_array(),
                    )
                },
            )
        }

        "job.getInfo" => ctx.read_profile(|p| {
            let st = p.va_config.get("job_state").and_then(PlayerJson::as_object);
            let job_id = st
                .and_then(|m| m.get("job"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(1)
                .max(1) as i32;
            let lv = st
                .and_then(|m| m.get("level"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(0)
                .max(0) as i32;
            let name_id = st
                .and_then(|m| m.get("name"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(i64::from(job_id))
                .max(1) as i32;
            let va_skill = st
                .and_then(|m| m.get("va_skill"))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            let va_equip = st
                .and_then(|m| m.get("va_equip"))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            vmap!(
                "job" => job_id,
                "level" => lv,
                "name" => name_id,
                "va_skill" => va_skill,
                "va_equip" => va_equip,
            )
        }),

        "job.upgrade" | "job.setName" | "job.getSkill" | "job.upgradeSkill" | "job.setSkill"
        | "job.unLoad" | "job.resetSkill" => {
            let a0 = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let a1 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut st = p
                        .va_config
                        .get("job_state")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    match m {
                        "job.upgrade" => {
                            let mut job_id = st
                                .get("job")
                                .and_then(PlayerJson::as_i64)
                                .unwrap_or(1)
                                .max(1) as u32;
                            let mut lv = st
                                .get("level")
                                .and_then(PlayerJson::as_i64)
                                .unwrap_or(0)
                                .max(0) as u32;
                            let need = 25u32.saturating_add(lv.saturating_mul(5));
                            deduct_item_copper(p, 19_066, need, 20_000, now_ts, &mut delta)?;
                            lv += 1;
                            if lv >= 3 && job_id < 87 {
                                job_id += 1;
                                lv = 0;
                            }
                            st.insert("job".into(), PlayerJson::from(job_id));
                            st.insert("level".into(), PlayerJson::from(lv));
                            st.insert("name".into(), PlayerJson::from(job_id));
                        }
                        "job.setName" => {
                            st.insert("name".into(), PlayerJson::from(a0.min(87)));
                        }
                        "job.getSkill" | "job.upgradeSkill" => {
                            let mut sk = st
                                .get("va_skill")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            let k = a0.to_string();
                            let cur =
                                sk.get(&k).and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                            let frag_tid = if a0 >= 1_800_001 {
                                1_850_001 + (a0 - 1_800_001).min(999)
                            } else {
                                1_850_001
                            };
                            deduct_item_copper(p, frag_tid, (cur + 1) * 50, 0, now_ts, &mut delta)?;
                            sk.insert(k, PlayerJson::from(cur + 1));
                            st.insert("va_skill".into(), PlayerJson::Object(sk));
                        }
                        "job.setSkill" => {
                            let mut eq = st
                                .get("va_equip")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            eq.insert(a0.to_string(), PlayerJson::from(a1));
                            st.insert("va_equip".into(), PlayerJson::Object(eq));
                        }
                        "job.unLoad" => {
                            let mut eq = st
                                .get("va_equip")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            eq.remove(&a0.to_string());
                            st.insert("va_equip".into(), PlayerJson::Object(eq));
                        }
                        _ => {
                            p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                            let mut sk = st
                                .get("va_skill")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            sk.insert(a0.to_string(), PlayerJson::from(1u32));
                            st.insert("va_skill".into(), PlayerJson::Object(sk));
                        }
                    }
                    p.va_config
                        .insert("job_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok((delta, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "halidom.getInfo" => ctx.read_profile(|p| {
            let st = p
                .va_config
                .get("halidom_state")
                .and_then(PlayerJson::as_object);
            let cur = st
                .and_then(|m| m.get("current"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(1)
                .max(1) as i32;
            let info_arr: Vec<Value> = st
                .and_then(|m| m.get("halidomInfo"))
                .and_then(PlayerJson::as_object)
                .map(|m| {
                    m.iter()
                        .map(|(k, v)| {
                            let mut obj = v.as_object().cloned().unwrap_or_default();
                            let hid = obj
                                .get("halidomId")
                                .or_else(|| obj.get("id"))
                                .and_then(PlayerJson::as_u64)
                                .or_else(|| k.parse::<u64>().ok())
                                .unwrap_or(1) as u32;
                            let r_lv = obj
                                .get("reinforceLevel")
                                .or_else(|| obj.get("level"))
                                .and_then(PlayerJson::as_u64)
                                .unwrap_or(1)
                                .max(1) as u32;
                            let r_exp = obj
                                .get("reinforceExp")
                                .and_then(PlayerJson::as_u64)
                                .unwrap_or(0);
                            let p_lv = obj
                                .get("progressLevel")
                                .or_else(|| obj.get("progress"))
                                .and_then(PlayerJson::as_u64)
                                .unwrap_or(0) as u32;
                            let w_num = obj
                                .get("wash_num")
                                .and_then(PlayerJson::as_u64)
                                .unwrap_or(0) as u32;
                            obj.insert("halidomId".into(), PlayerJson::from(hid));
                            obj.insert("id".into(), PlayerJson::from(hid));
                            obj.insert("reinforceLevel".into(), PlayerJson::from(r_lv));
                            obj.insert("reinforceExp".into(), PlayerJson::from(r_exp));
                            obj.insert("progressLevel".into(), PlayerJson::from(p_lv));
                            obj.insert("wash_num".into(), PlayerJson::from(w_num));
                            if !obj.contains_key("va_halidom") {
                                obj.insert("va_halidom".into(), PlayerJson::empty_object());
                            }
                            if !obj.contains_key("va_wash_attr") {
                                obj.insert("va_wash_attr".into(), PlayerJson::Array(Vec::new()));
                            }
                            player_json_to_amf3(&PlayerJson::Object(obj))
                        })
                        .collect()
                })
                .unwrap_or_default();
            vmap!("current" => cur, "halidomInfo" => Value::dense_array(info_arr))
        }),

        "halidom.leave" | "halidom.composeHaildom" => {
            let hid = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut st = p
                        .va_config
                        .get("halidom_state")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    if m == "halidom.leave" {
                        st.insert("current".into(), PlayerJson::from(hid));
                    } else {
                        let frag_tid = 900_000 + hid.min(999);
                        let frag_qty = match hid {
                            1..=2 => 20,
                            3..=8 => 40,
                            9..=14 => 60,
                            15..=22 => 80,
                            _ => 100,
                        };
                        deduct_item_copper(p, frag_tid, frag_qty, 0, now_ts, &mut delta)?;
                        let mut info = st
                            .get("halidomInfo")
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        info.entry(hid.to_string()).or_insert_with(|| {
                            PlayerJson::Object(BTreeMap::from([
                                ("halidomId".into(), PlayerJson::from(hid)),
                                ("id".into(), PlayerJson::from(hid)),
                                ("reinforceLevel".into(), PlayerJson::from(1u32)),
                                ("reinforceExp".into(), PlayerJson::from(0u32)),
                                ("progressLevel".into(), PlayerJson::from(0u32)),
                                ("wash_num".into(), PlayerJson::from(0u32)),
                                ("va_halidom".into(), PlayerJson::empty_object()),
                                ("va_wash_attr".into(), PlayerJson::Array(Vec::new())),
                            ]))
                        });
                        st.insert("halidomInfo".into(), PlayerJson::Object(info));
                    }
                    p.va_config
                        .insert("halidom_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok((delta, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "statue.getInfo" => ctx.read_profile(|p| {
            p.va_config
                .get("statue_state")
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array)
        }),

        "statue.light" | "statue.break" | "statue.upgrade" => {
            let sid = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut st = p
                        .va_config
                        .get("statue_state")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let k = sid.to_string();
                    let mut row = st
                        .get(&k)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_else(|| {
                            BTreeMap::from([
                                ("id".into(), PlayerJson::from(sid)),
                                ("level".into(), PlayerJson::from(0u32)),
                                ("star".into(), PlayerJson::from(0u32)),
                            ])
                        });
                    let frag_tid = 1_610_000 + sid.min(999);
                    if m == "statue.upgrade" {
                        let star = row
                            .get("star")
                            .and_then(PlayerJson::as_i64)
                            .unwrap_or(0)
                            .max(0) as u32;
                        deduct_item_copper(
                            p,
                            frag_tid,
                            (star + 1) * 50,
                            u64::from(star + 1) * 15_000,
                            now_ts,
                            &mut delta,
                        )?;
                        row.insert(
                            "star".into(),
                            PlayerJson::from(star.saturating_add(1).min(10)),
                        );
                    } else if m == "statue.light" {
                        deduct_item_copper(p, 19_049, 1, 10_000, now_ts, &mut delta)?;
                        let lv = row
                            .get("level")
                            .and_then(PlayerJson::as_i64)
                            .unwrap_or(0)
                            .max(0) as u32;
                        let mut attr = row
                            .get("attr")
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        for (ak, step) in [("1", 500u32), ("9", 100), ("4", 60), ("5", 60)] {
                            let cur = attr.get(ak).and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                            attr.insert(ak.into(), PlayerJson::from(cur.saturating_add(step)));
                        }
                        row.insert("attr".into(), PlayerJson::Object(attr));
                        row.insert("level".into(), PlayerJson::from(lv.min(3)));
                    } else {
                        let lv = row
                            .get("level")
                            .and_then(PlayerJson::as_i64)
                            .unwrap_or(0)
                            .max(0) as u32;
                        deduct_item_copper(
                            p,
                            frag_tid,
                            (lv + 1) * 50,
                            u64::from(lv + 1) * 20_000,
                            now_ts,
                            &mut delta,
                        )?;
                        row.insert(
                            "level".into(),
                            PlayerJson::from(lv.saturating_add(1).min(3)),
                        );
                    }
                    let out_json = PlayerJson::Object(row);
                    st.insert(k, out_json.clone());
                    p.va_config
                        .insert("statue_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok((delta, out_json))
                },
                |_, out_json| player_json_to_amf3(&out_json),
            )
        }

        "beauty.getInfo" => ctx.read_profile(|p| {
            let st = p
                .va_config
                .get("beauty_state")
                .and_then(PlayerJson::as_object);
            let get_i32 = |k: &str, def: i64| {
                st.and_then(|m| m.get(k))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(def) as i32
            };
            let sub_amf = |k: &str| {
                st.and_then(|m| m.get(k))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array)
            };
            vmap!(
                "red_charm_point" => get_i32("red_charm_point", 0),
                "gold_charm_point" => get_i32("gold_charm_point", 0),
                "dark_gold_charm_point" => get_i32("dark_gold_charm_point", 0),
                "purple_gold_charm_point" => get_i32("purple_gold_charm_point", 0),
                "color_gold_charm_point" => get_i32("color_gold_charm_point", 0),
                "nirvana_gold_charm_point" => get_i32("nirvana_gold_charm_point", 0),
                "red_background_pic" => get_i32("red_background_pic", -1),
                "gold_background_pic" => get_i32("gold_background_pic", -1),
                "dark_gold_background_pic" => get_i32("dark_gold_background_pic", -1),
                "purple_gold_background_pic" => get_i32("purple_gold_background_pic", -1),
                "color_gold_background_pic" => get_i32("color_gold_background_pic", -1),
                "nirvana_gold_background_pic" => get_i32("nirvana_gold_background_pic", -1),
                "va_skill" => sub_amf("va_skill"),
                "va_reset" => sub_amf("va_reset"),
                "va_reel" => sub_amf("va_reel"),
                "keepsake_info" => sub_amf("keepsake_info"),
            )
        }),

        "beauty.upgradeReel"
        | "beauty.upgradeSkill"
        | "beauty.setBackgroud"
        | "beauty.resetSkill"
        | "beauty.forge"
        | "beauty.upgrade"
        | "beauty.star"
        | "beauty.quality" => {
            let id_arg = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut st = p
                        .va_config
                        .get("beauty_state")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let k = id_arg.to_string();
                    match m {
                        "beauty.upgradeReel" => {
                            let mut sub = st
                                .get("va_reel")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            let cur =
                                sub.get(&k).and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                            deduct_item_copper(
                                p,
                                15_200,
                                (cur + 1) * 10,
                                u64::from(cur + 1) * 10_000,
                                now_ts,
                                &mut delta,
                            )?;
                            sub.insert(k, PlayerJson::from(cur + 1));
                            st.insert("va_reel".into(), PlayerJson::Object(sub));
                        }
                        "beauty.upgradeSkill" => {
                            let mut sub = st
                                .get("va_skill")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            let cur =
                                sub.get(&k).and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                            deduct_item_copper(
                                p,
                                15_200,
                                (cur + 1) * 10,
                                u64::from(cur + 1) * 10_000,
                                now_ts,
                                &mut delta,
                            )?;
                            sub.insert(k, PlayerJson::from(cur + 1));
                            st.insert("va_skill".into(), PlayerJson::Object(sub));
                        }
                        "beauty.setBackgroud" => {
                            st.insert("red_background_pic".into(), PlayerJson::from(id_arg));
                        }
                        "beauty.resetSkill" => {
                            let mut sub = st
                                .get("va_skill")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            let old = sub.get(&k).and_then(PlayerJson::as_u64).unwrap_or(0);
                            if old > 0 {
                                p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                                p.grant_currency(CurrencyType::Copper, old * 5_000, now_ts);
                            }
                            sub.insert(k, PlayerJson::from(0u32));
                            st.insert("va_skill".into(), PlayerJson::Object(sub));
                        }
                        _ => {
                            let mut ks = st
                                .get("keepsake_info")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            let mut item = ks
                                .get(&k)
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            let field = match m {
                                "beauty.forge" => "forge",
                                "beauty.upgrade" => "upgrade",
                                "beauty.star" => "star",
                                _ => "up_quality_num",
                            };
                            let cur = item
                                .get(field)
                                .and_then(PlayerJson::as_i64)
                                .unwrap_or(0)
                                .max(0) as u32;
                            deduct_item_copper(
                                p,
                                15_306,
                                (cur + 1) * 5,
                                u64::from(cur + 1) * 10_000,
                                now_ts,
                                &mut delta,
                            )?;
                            item.insert(field.into(), PlayerJson::from(cur + 1));
                            ks.insert(k, PlayerJson::Object(item));
                            st.insert("keepsake_info".into(), PlayerJson::Object(ks));
                        }
                    }
                    p.va_config
                        .insert("beauty_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok((delta, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "newswap.getSwapCountryNum" => ctx.read_profile(|p| {
            let used = p
                .va_config
                .get("swap_country_num")
                .and_then(PlayerJson::as_i64)
                .unwrap_or(0)
                .max(0) as i32;
            Value::Int(used)
        }),
        _ => None,
    }
}
