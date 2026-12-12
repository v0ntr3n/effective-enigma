use super::*;
use crate::tivo_world_snapshot::{overlay_player_fields, TivoWorldSnapshot};
use gserver_gameplay::state_sync::u64_to_amf3;
use gserver_player::PlayerProfile;

fn build_survival_info(
    snap: &TivoWorldSnapshot,
    now_ts: u64,
    p: &PlayerProfile,
    st: &BTreeMap<String, PlayerJson>,
) -> Value {
    let Some(mut j) = snap.rpc_rebased("survival.getInfo", now_ts) else {
        return Value::empty_array();
    };
    if let PlayerJson::Object(ref mut obj) = j {
        if let Some(PlayerJson::Object(ref mut u)) = obj.get_mut("user") {
            overlay_player_fields(u, p);
            let used = st_u64(st, "atk_used", 0);
            let bought = st_u64(st, "buy_num", 0);
            u.insert(
                "challenge_num".into(),
                PlayerJson::from((30 + bought * 5).saturating_sub(used)),
            );
            u.insert("buy_num".into(), PlayerJson::from(bought));
            u.insert(
                "update_fmt_time".into(),
                PlayerJson::from(st_u64(st, "update_fmt_time", 0)),
            );
            if st_u64(st, "registered", 0) > 0 {
                u.insert("is_register".into(), PlayerJson::from(1u32));
            }
        }
    }
    player_json_to_amf3(&j)
}

fn build_survival_area_enemies(area_id: u32, p: &PlayerProfile) -> (Value, Value) {
    let mut players = Vec::with_capacity(4);
    for slot in 1..=4u32 {
        let pid = 7_300_000 + area_id * 10 + slot;
        players.push((
            slot.to_string(),
            vmap!(
                "pid" => pid as i32,
                "uid" => pid as i32,
                "server_id" => p.server_id.max(1) as i32,
                "uname" => format!("SaTrường_{area_id}_{slot}"),
                "utid" => ((slot % 6) + 1) as i32,
                "level" => p.level.max(60) as i32,
                "vip" => 6,
                "quality" => 5,
                "dress_id" => 1,
                "fight_force" => u64_to_amf3((p.fc / 2).max(120_000)),
                "hp_percent" => 10_000,
                "pos" => slot as i32,
                "area" => area_id as i32,
            ),
        ));
    }
    let special = Value::map([(
        "1".to_owned(),
        vmap!("type" => 1, "id" => 1, "area" => area_id as i32),
    )]);
    (Value::map(players), special)
}

fn build_worldperson_enemies(
    snap: &TivoWorldSnapshot,
    now_ts: u64,
    defeated_mask: u64,
) -> PlayerJson {
    let mut arr = snap
        .rpc_rebased("worldperson.getInfo", now_ts)
        .and_then(|j| match j {
            PlayerJson::Object(mut obj) => obj.remove("enemies"),
            _ => None,
        })
        .and_then(|v| v.as_array().map(<[PlayerJson]>::to_vec))
        .unwrap_or_default();
    for (idx, item) in arr.iter_mut().enumerate() {
        if let PlayerJson::Object(ref mut obj) = item {
            let def = (defeated_mask & (1u64 << idx)) != 0;
            obj.insert("defeat".into(), PlayerJson::Bool(def));
        }
    }
    PlayerJson::Array(arr)
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let snap = TivoWorldSnapshot::global();
    match m {
        // ====================================================================
        // 1. survival (Bách Chiến Sa Trường)
        // ====================================================================
        "survival.getInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_survival");
            build_survival_info(snap, now_ts, p, &st)
        }),
        "survival.enterSurvival" | "survival.leaveSurvival" => rpc_ok_str(),
        "survival.register" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_survival");
                st.insert("registered".into(), PlayerJson::from(1u32));
                save_mode_state(p, "tivo_survival", st);
                Ok(())
            },
            |p, ()| {
                let st = get_mode_state(p, "tivo_survival");
                build_survival_info(snap, now_ts, p, &st)
            },
        ),
        "survival.updateFmt" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_survival");
                st.insert("update_fmt_time".into(), PlayerJson::from(now_ts));
                save_mode_state(p, "tivo_survival", st);
                Ok(())
            },
            |_, ()| vmap!("result" => "OK", "update_fmt_time" => u64_to_amf3(now_ts)),
        ),
        "survival.getBuff" => rpc_ok(vmap!(
            "result" => true,
            "buff" => Value::empty_array(),
        )),
        "survival.getDetailInfo" => rpc_ok(formation_for_args(ctx, req)),
        "survival.getEnemyInfo" => {
            let area_id = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 20) as u32;
            ctx.read_profile(|p| {
                let (player, special) = build_survival_area_enemies(area_id, p);
                vmap!("player" => player, "special" => special)
            })
        }
        "survival.buyChallengeNum" => {
            let cnt = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 20);
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, cnt * 50, now_ts)?;
                    let mut st = get_mode_state(p, "tivo_survival");
                    st.insert(
                        "buy_num".into(),
                        PlayerJson::from(st_u64(&st, "buy_num", 0) + cnt),
                    );
                    save_mode_state(p, "tivo_survival", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "survival.challenge" | "survival.attack" => {
            // Lua sends {serverId, pid, areaId, position}; fall back to arg[0] for shorthand callers.
            let area_id = arg_u64_loose(req, 2)
                .or_else(|| arg_u64_loose(req, 0))
                .unwrap_or(1)
                .clamp(1, 20) as u32;
            let Some(btl) = run_tivo_battle(ctx, 0, 710_004, "SaTrường_Tướng", 115, 650_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_survival");
                    st.insert(
                        "atk_used".into(),
                        PlayerJson::from(st_u64(&st, "atk_used", 0) + 1),
                    );
                    save_mode_state(p, "tivo_survival", st);
                    p.grant_currency(CurrencyType::Gold, 50, now_ts);
                    p.grant_currency(CurrencyType::Copper, 60_000, now_ts);
                    Ok(())
                },
                |p, ()| {
                    let (enemy, special) = build_survival_area_enemies(area_id, p);
                    vmap!(
                        "ret" => "ok",
                        "result" => btl.is_win,
                        "battle" => btl.fight_amf.clone(),
                        "fightStr" => btl.fight_amf.clone(),
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "enemy" => enemy,
                        "special" => special,
                        "buff" => Value::empty_array(),
                    )
                },
            )
        }
        "survival.fetchReward" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_survival");
                    claim_mode_id(&mut st, "rewards", rid)?;
                    save_mode_state(p, "tivo_survival", st);
                    p.grant_currency(CurrencyType::Gold, 120, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        // ====================================================================
        // 2. worldperson (Đối Quyết Liên SV)
        // ====================================================================
        "worldperson.getInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_worldperson");
            let Some(mut j) = snap.rpc_rebased("worldperson.getInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                let used = st_u64(&st, "atk_used", 0);
                let bought = st_u64(&st, "buy_num", 0);
                let mask = st_u64(&st, "defeated_mask", 0);
                // Lua CrossBattleData:resetRewardInfo checks map keys (`tonumber(k) == e.need_num`).
                let mut win_rewards = BTreeMap::new();
                for k in st_obj(&st, "win_rewards").keys() {
                    if k.parse::<u32>().is_ok() {
                        win_rewards.insert(k.clone(), PlayerJson::Bool(true));
                    }
                }
                obj.insert("stage".into(), PlayerJson::from("attack"));
                obj.insert("score".into(), PlayerJson::from(st_u64(&st, "score", 0)));
                obj.insert(
                    "win_num".into(),
                    PlayerJson::from(st_u64(&st, "win_num", 0)),
                );
                obj.insert(
                    "atk_num".into(),
                    PlayerJson::from((20 + bought * 5).saturating_sub(used)),
                );
                obj.insert("buy_atk_num".into(), PlayerJson::from(bought));
                obj.insert(
                    "is_angry".into(),
                    PlayerJson::from(st_u64(&st, "is_angry", 0)),
                );
                obj.insert(
                    "fetch_win_reward_info".into(),
                    PlayerJson::Object(win_rewards),
                );
                obj.insert(
                    "enemies".into(),
                    build_worldperson_enemies(snap, now_ts, mask),
                );
            }
            player_json_to_amf3(&j)
        }),
        "worldperson.getRankList" => {
            ctx.read_profile(|p| snap_with_self("worldperson.getRankList", p, now_ts))
        }
        "worldperson.getFormation" => rpc_ok(formation_for_args(ctx, req)),
        "worldperson.refreshEnemies" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_worldperson");
                st.insert("defeated_mask".into(), PlayerJson::from(0u32));
                save_mode_state(p, "tivo_worldperson", st);
                Ok(())
            },
            |_, ()| player_json_to_amf3(&build_worldperson_enemies(snap, now_ts, 0)),
        ),
        "worldperson.angry" => ctx.mutate_sync_user(
            |p| {
                p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                let mut st = get_mode_state(p, "tivo_worldperson");
                st.insert("is_angry".into(), PlayerJson::from(1u32));
                save_mode_state(p, "tivo_worldperson", st);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),
        "worldperson.buyAttackNum" | "worldperson.buyAtkNum" => {
            let cnt = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 20);
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, cnt * 50, now_ts)?;
                    let mut st = get_mode_state(p, "tivo_worldperson");
                    st.insert(
                        "buy_num".into(),
                        PlayerJson::from(st_u64(&st, "buy_num", 0) + cnt),
                    );
                    save_mode_state(p, "tivo_worldperson", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "worldperson.attack" => {
            // Lua passes 0-based `enemy_index` (`0`/`1`/`2`) as `arg[0]`.
            let enemy_idx = req
                .args
                .first()
                .and_then(Value::as_i64)
                .unwrap_or(0)
                .clamp(0, 2) as u32;
            let Some(btl) = run_tivo_battle(ctx, 0, 710_005, "ĐốiQuyết_ĐốiThủ", 120, 750_000)
            else {
                return rpc_err("player_not_found");
            };
            let delta_score = if btl.is_win { 50u64 } else { 15u64 };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldperson");
                    st.insert(
                        "atk_used".into(),
                        PlayerJson::from(st_u64(&st, "atk_used", 0) + 1),
                    );
                    let sc = st_u64(&st, "score", 0) + delta_score;
                    let wn = st_u64(&st, "win_num", 0) + u64::from(btl.is_win);
                    let mut mask = st_u64(&st, "defeated_mask", 0);
                    if btl.is_win {
                        mask |= 1u64 << enemy_idx;
                    }
                    st.insert("score".into(), PlayerJson::from(sc));
                    st.insert("win_num".into(), PlayerJson::from(wn));
                    st.insert("defeated_mask".into(), PlayerJson::from(mask));
                    save_mode_state(p, "tivo_worldperson", st);
                    p.grant_currency(CurrencyType::WorldPersonScore, delta_score, now_ts);
                    p.grant_currency(CurrencyType::Gold, 50, now_ts);
                    p.grant_currency(CurrencyType::Copper, 50_000, now_ts);
                    Ok((wn, mask))
                },
                |_, (wn, mask)| {
                    let enemies = build_worldperson_enemies(snap, now_ts, mask);
                    vmap!(
                        "ret" => "ok",
                        "win" => btl.is_win,
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "battle_record" => btl.fight_amf.clone(),
                        "fightStr" => btl.fight_amf.clone(),
                        "data" => vmap!("battle_record" => btl.fight_amf.clone()),
                        "score" => delta_score as i32,
                        "win_num" => wn as i32,
                        "formation" => Value::empty_array(),
                        "enemies" => player_json_to_amf3(&enemies),
                    )
                },
            )
        }
        "worldperson.receiveBox" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_worldperson");
                st.insert("defeated_mask".into(), PlayerJson::from(0u32));
                save_mode_state(p, "tivo_worldperson", st);
                p.grant_currency(CurrencyType::WorldPersonScore, 100, now_ts);
                p.grant_currency(CurrencyType::Gold, 100, now_ts);
                Ok(())
            },
            |_, ()| {
                let fresh = build_worldperson_enemies(snap, now_ts, 0);
                vmap!(
                    "ret" => "ok",
                    "enemies" => player_json_to_amf3(&fresh),
                )
            },
        ),
        "worldperson.fetchWinReward" | "worldperson.fetchReward" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldperson");
                    claim_mode_id(&mut st, "win_rewards", rid)?;
                    save_mode_state(p, "tivo_worldperson", st);
                    p.grant_currency(CurrencyType::Gold, 120, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        _ => None,
    }
}
