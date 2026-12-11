use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    match m {
        "mine.quickSearch" | "worldMine.quickSearch" => {
            let (state_key, is_cs) = mine_state_key(m);
            let Some(caller_snapshot) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            let shared_pits = load_shared_mine_pits(
                ctx.store,
                is_cs,
                is_tm,
                now_ts,
                Some((caller_snapshot, state_key)),
            );
            let page_id: i64 = if is_cs {
                let mine_tid = arg_i64(req, 1).unwrap_or(0).max(0) as u32;
                mine_cs_quick_search_page(&shared_pits, mine_tid)
            } else if arg_i64(req, 0).unwrap_or(1) == 2 {
                2001
            } else {
                1001
            };
            let pos_dense: Vec<Value> = shared_pits
                .values()
                .filter(|pit| pit.get("page").and_then(PlayerJson::as_i64).unwrap_or(0) == page_id)
                .map(|pit| build_shared_mine_pit_dto(ctx.store, pit, is_cs, state_key))
                .collect();
            rpc_ok(vmap!(
                "ret" => "ok",
                "pageInfo" => Value::map([(page_id.to_string(), Value::dense_array(pos_dense))])
            ))
        }

        "mine.getEnemyInfo" | "worldMine.getEnemyInfo" => {
            let (state_key, _) = mine_state_key(m);
            ctx.read_profile(|p| {
                p.va_config
                    .get(state_key)
                    .and_then(|v| v.get("enemies"))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array)
            })
        }

        "mine.getAllReport" | "worldMine.getAllReport" => {
            let (state_key, _) = mine_state_key(m);
            ctx.read_profile(|p| {
                p.va_config
                    .get(state_key)
                    .and_then(|v| v.get("reports"))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array)
            })
        }

        "mine.endCapture" | "worldMine.endCapture" => {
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
                load_shared_mine_pits(
                    ctx.store,
                    is_cs,
                    is_tm,
                    now_ts,
                    Some((caller_ref, state_key)),
                )
            };
            let owned_pit = shared_pits
                .get(&key)
                .filter(|pit| pit.get("occupant_uid").and_then(PlayerJson::as_u64) == Some(uid))
                .cloned();
            let Some(pit) = owned_pit else {
                return rpc_ok_with_pushes(vmap!("ret" => "not_owner"), extra);
            };

            shared_pits.remove(&key);
            save_shared_mine_pits(ctx.store, is_cs, is_tm, &shared_pits, now_ts);

            let bt = pit
                .get("begin_time")
                .and_then(PlayerJson::as_u64)
                .unwrap_or(now_ts);
            let ext = pit
                .get("extend_num")
                .and_then(PlayerJson::as_u64)
                .unwrap_or(0);
            let settled_cap = match ctx.store.mutate_player(uid, now_ts, |p| {
                let bonus_bps = mine_tech_bonus(p.va_config.get(state_key));
                let mut st = p
                    .va_config
                    .get(state_key)
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                if let Some(caps) = st.get_mut("captures").and_then(PlayerJson::as_object_mut) {
                    caps.remove(&key);
                }
                let elapsed = now_ts.saturating_sub(bt).min(pit_max_duration_secs(ext));
                let prev_ct = st
                    .get("capture_time")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                st.insert(
                    "capture_time".into(),
                    PlayerJson::from(prev_ct.saturating_add(elapsed)),
                );
                p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                if !is_cs {
                    p.grant_currency(
                        CurrencyType::Copper,
                        mine_settle_copper_reward(elapsed.max(60), 50_000, 100, bonus_bps),
                        now_ts,
                    );
                }
                Ok(SettledMineCapture {
                    is_cs,
                    page,
                    pos: position,
                    elapsed,
                    bonus_bps,
                })
            }) {
                Ok(sc) => sc,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            extra.extend(deliver_mine_settlements_to_reward_center(
                ctx.store,
                ctx.gameplay,
                uid,
                is_tm,
                &[settled_cap],
                now_ts,
            ));
            extra.push(mine_refresh_push(
                is_cs,
                is_tm,
                build_mine_clear_dto(is_cs, page as i32, position as i32),
                now_i64,
            ));
            ctx.finish_sync(
                None,
                &[],
                true,
                extra,
                Vec::new(),
                false,
                |_| vmap!("ret" => "ok"),
            )
        }
        _ => None,
    }
}
