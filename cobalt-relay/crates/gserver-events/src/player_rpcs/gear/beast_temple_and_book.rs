use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let now_ts = ctx.now_ts;
    let _ = (uid, now_ts);
    match m {
        "protection.removeGodAnimal" => {
            let slot = arg_i64(req, 0).unwrap_or(1).max(1) as u8;
            ctx.mutate_sync_ok(|p| {
                let mut delta = BagDelta::new();
                if let Some(Some(old_it)) = p.formation.protection.insert(slot, None) {
                    delta.merge(return_item_instance_to_bag(p, old_it)?);
                }
                p.recalculate_fight_force();
                Ok(delta)
            })
        }

        // --- TM BeastTemple (Đền Thần Thú TM) ---
        "beastTemple.getInfo" => ctx.read_profile(|p| {
            p.va_config
                .get("tm_beast_temple")
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array)
        }),

        "beastTemple.active"
        | "beastTemple.levelUp"
        | "beastTemple.starUp"
        | "beastTemple.giftLevelUp" => {
            let bid = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let gift_id = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let delta = BagDelta::new();
                    let mut st = p
                        .va_config
                        .get("tm_beast_temple")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let k = bid.to_string();
                    let mut row = st
                        .get(&k)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_else(|| {
                            BTreeMap::from([
                                ("id".into(), PlayerJson::from(bid)),
                                ("level".into(), PlayerJson::from(1u32)),
                                ("star".into(), PlayerJson::from(0u32)),
                                ("va_gift".into(), PlayerJson::empty_object()),
                            ])
                        });
                    match m {
                        "beastTemple.active" => {
                            p.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;
                        }
                        "beastTemple.levelUp" => {
                            let lv =
                                row.get("level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32;
                            p.consume_currency(
                                CurrencyType::Copper,
                                u64::from(lv).saturating_mul(5_000),
                                now_ts,
                            )?;
                            row.insert(
                                "level".into(),
                                PlayerJson::from(lv.saturating_add(1).min(100)),
                            );
                        }
                        "beastTemple.starUp" => {
                            let st_lv =
                                row.get("star").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                            p.consume_currency(
                                CurrencyType::Copper,
                                u64::from(st_lv + 1).saturating_mul(20_000),
                                now_ts,
                            )?;
                            row.insert(
                                "star".into(),
                                PlayerJson::from(st_lv.saturating_add(1).min(10)),
                            );
                        }
                        _ => {
                            let mut gm = row
                                .get("va_gift")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            let cur = gm
                                .get(&gift_id.to_string())
                                .and_then(PlayerJson::as_u64)
                                .unwrap_or(0) as u32;
                            p.consume_currency(
                                CurrencyType::Copper,
                                u64::from(cur + 1).saturating_mul(10_000),
                                now_ts,
                            )?;
                            gm.insert(
                                gift_id.to_string(),
                                PlayerJson::from(cur.saturating_add(1).min(20)),
                            );
                            row.insert("va_gift".into(), PlayerJson::Object(gm));
                        }
                    }
                    st.insert(k, PlayerJson::Object(row));
                    p.va_config
                        .insert("tm_beast_temple".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok((delta, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        // --- Book (Đồ Giám Thần Binh / Pet / Thần Thú / Thời Trang) ---
        "book.getAllData" | "book.getBaseData" => ctx.read_profile(|p| {
            let st = p
                .va_config
                .get("book_state")
                .and_then(PlayerJson::as_object);
            let va_tids = st
                .and_then(|s| s.get("va_tids"))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            if m == "book.getBaseData" {
                return vmap!("va_tids" => va_tids);
            }
            let va_progress = st
                .and_then(|s| s.get("va_progress"))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            let reset_count = st
                .and_then(|s| s.get("reset_count"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(0) as i32;
            vmap!("va_tids" => va_tids, "va_progress" => va_progress, "reset_count" => reset_count)
        }),

        "book.promoteBook" | "book.resetBook" => {
            let book_key = arg_val(req, 0)
                .and_then(Value::as_str)
                .map(str::to_owned)
                .unwrap_or_else(|| arg_i64(req, 0).unwrap_or(1).to_string());
            let suit_id_u32 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            let suit_id = suit_id_u32.to_string();
            let db_kind = match book_key.to_ascii_lowercase().as_str() {
                "pet" | "2" => "book_pet",
                "spirit" | "3" => "book_spirit",
                _ => "book_godarm",
            };
            ctx.mutate_sync(
                |p| {
                    let mut delta = BagDelta::new();
                    let mut st = p
                        .va_config
                        .get("book_state")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let mut prog = st
                        .get("va_progress")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let mut cat = prog
                        .get(&book_key)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let db = gserver_data::progression_costs::progression_costs_db();
                    if m == "book.promoteBook" {
                        let cur =
                            cat.get(&suit_id).and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                        let cap = if let Some((meta, step)) =
                            db.step(false, db_kind, suit_id_u32, cur)
                        {
                            if cur >= meta.max_step {
                                return Err(PlayerError::InvalidParameter("book_max_star".into()));
                            }
                            delta.merge(p.consume_progression_step(step, None, 0, now_ts)?);
                            meta.max_step
                        } else {
                            p.consume_currency(
                                CurrencyType::Copper,
                                u64::from(cur + 1).saturating_mul(15_000),
                                now_ts,
                            )?;
                            10
                        };
                        cat.insert(suit_id, PlayerJson::from(cur.saturating_add(1).min(cap)));
                    } else {
                        let old = cat.remove(&suit_id).and_then(|v| v.as_u64()).unwrap_or(0) as u32;
                        if old > 0 {
                            p.consume_currency(CurrencyType::Gold, 500, now_ts)?;
                            if let Some((_, steps)) = db.schedule(false, db_kind, suit_id_u32) {
                                for step in steps.iter().take(old as usize) {
                                    if step.copper > 0 {
                                        p.grant_currency(CurrencyType::Copper, step.copper, now_ts);
                                    }
                                    for &(tid, qty) in &step.items {
                                        if tid > 0 && qty > 0 {
                                            delta.merge(p.add_item_with_delta(tid, qty, now_ts)?.1);
                                        }
                                    }
                                }
                            } else {
                                p.grant_currency(
                                    CurrencyType::Copper,
                                    u64::from(old) * 10_000,
                                    now_ts,
                                );
                            }
                        }
                        let rc = st
                            .get("reset_count")
                            .and_then(PlayerJson::as_u64)
                            .unwrap_or(0) as u32;
                        st.insert("reset_count".into(), PlayerJson::from(rc.saturating_add(1)));
                    }
                    prog.insert(book_key, PlayerJson::Object(cat));
                    st.insert("va_progress".into(), PlayerJson::Object(prog));
                    p.va_config
                        .insert("book_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok((delta, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        _ => None,
    }
}
