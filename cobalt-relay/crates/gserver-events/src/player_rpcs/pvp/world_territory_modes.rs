use super::*;
use crate::tivo_world_snapshot::{overlay_player_fields, TivoWorldSnapshot};
use gserver_gameplay::state_sync::u64_to_amf3;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let snap = TivoWorldSnapshot::global();
    match m {
        // ====================================================================
        // 1. seperateTeam (Cross-Server Zone Divisions 1/2/3)
        // ====================================================================
        "seperateTeam.getServerInfo" => {
            let zone = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 3);
            let key = format!("seperateTeam.getServerInfo({zone})");
            rpc_ok(snap_amf(&key, now_ts))
        }

        // ====================================================================
        // 2. guildarmy (Địch Thế Giới / Man Tộc)
        // ====================================================================
        "guildarmy.getInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "world_guildarmy");
            let Some(mut j) = snap.rpc_rebased("guildarmy.getInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                if let Some(PlayerJson::Object(ref mut u)) = obj.get_mut("user") {
                    overlay_player_fields(u, p);
                    let used = st_u64(&st, "atk_used", 0);
                    let bought = st_u64(&st, "buy_num", 0);
                    u.insert(
                        "atk_num".into(),
                        PlayerJson::from((10 + bought * 5).saturating_sub(used)),
                    );
                    u.insert("buy_num".into(), PlayerJson::from(bought));
                }
            }
            player_json_to_amf3(&j)
        }),
        "guildarmy.getArmyList" | "guildarmy.getNewArmy" => {
            rpc_ok(snap_amf("guildarmy.getArmyList", now_ts))
        }
        "guildarmy.buyAtkNum" => {
            let cnt = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 20);
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, cnt * 50, now_ts)?;
                    let mut st = get_mode_state(p, "world_guildarmy");
                    st.insert(
                        "buy_num".into(),
                        PlayerJson::from(st_u64(&st, "buy_num", 0) + cnt),
                    );
                    save_mode_state(p, "world_guildarmy", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "guildarmy.attack" | "guildarmy.sweep" | "guildarmy.sweepNew" => {
            let is_sweep = m != "guildarmy.attack";
            let btl = if is_sweep {
                None
            } else {
                run_tivo_battle(ctx, 0, 720_001, "ManTộc_Quân", 100, 500_000)
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_guildarmy");
                    st.insert(
                        "atk_used".into(),
                        PlayerJson::from(st_u64(&st, "atk_used", 0) + 1),
                    );
                    save_mode_state(p, "world_guildarmy", st);
                    p.grant_currency(CurrencyType::Gold, 40, now_ts);
                    p.grant_currency(CurrencyType::Copper, 80_000, now_ts);
                    Ok(())
                },
                |_, ()| {
                    if let Some(ref b) = btl {
                        vmap!(
                            "ret" => "ok",
                            "brid" => u64_to_amf3(b.brid),
                            "appraisal" => b.appraisal.as_str(),
                            "fightStr" => b.fight_amf.clone(),
                        )
                    } else {
                        vmap!("ret" => "ok", "copper" => 80_000, "gold" => 40)
                    }
                },
            )
        }

        // ====================================================================
        // 3. huntDeer (Quần Hùng Trục Lộc / Săn Hươu)
        // ====================================================================
        "huntDeer.getInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "world_huntdeer");
            let Some(mut j) = snap.rpc_rebased("huntDeer.getInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                obj.insert(
                    "attack_num".into(),
                    PlayerJson::from(st_u64(&st, "attack_num", 0)),
                );
                obj.insert(
                    "suc_num".into(),
                    PlayerJson::from(st_u64(&st, "suc_num", 0)),
                );
                obj.insert(
                    "chase_num".into(),
                    PlayerJson::from(st_u64(&st, "chase_num", 5)),
                );
                obj.insert(
                    "buy_chase_num".into(),
                    PlayerJson::from(st_u64(&st, "buy_chase_num", 0)),
                );
                let claimed_ids: Vec<PlayerJson> = st_obj(&st, "tasks")
                    .keys()
                    .filter_map(|k| k.parse::<u32>().ok().map(PlayerJson::from))
                    .collect();
                obj.insert("va_task".into(), PlayerJson::Array(claimed_ids));
            }
            player_json_to_amf3(&j)
        }),
        "huntDeer.enterHall" => rpc_ok(vmap!(
            "city_id" => 1,
            "position" => 1,
            "converge_city_id" => 1,
            "score" => 0,
            "score_guild" => 0,
            "arr_city" => Value::empty_array(),
            "va_enemy" => Value::empty_array(),
        )),
        "huntDeer.leave" | "huntDeer.converge" => rpc_ok_str(),
        "huntDeer.getCityGuildInfo" => rpc_ok(snap_amf("huntDeer.getCityGuildInfo", now_ts)),
        "huntDeer.getUserRankList" => {
            ctx.read_profile(|p| snap_with_self("huntDeer.getUserRankList", p, now_ts))
        }
        "huntDeer.getGuildRankList" | "huntDeer.getCityGuildRankList" => {
            ctx.read_profile(|p| snap_with_self("huntDeer.getGuildRankList", p, now_ts))
        }
        "huntDeer.getTop" => ctx.read_profile(|p| snap_with_self("huntDeer.getTop", p, now_ts)),
        "huntDeer.getMemberInfo" => rpc_ok(snap_amf("huntDeer.getMemberInfo", now_ts)),
        "huntDeer.getSelfBr" => rpc_ok(snap_amf("huntDeer.getSelfBr", now_ts)),
        "huntDeer.enterCity" | "huntDeer.getPositionInfo" | "huntDeer.getEnemyInfo" => {
            let city_id = arg_u64_loose(req, 0).unwrap_or(1) as i32;
            rpc_ok(vmap!(
                "ret" => "ok",
                "city_id" => city_id,
                "position_list" => Value::empty_array(),
            ))
        }
        "huntDeer.refreshEnemy" => {
            rpc_ok(vmap!("ret" => "ok", "enemy_list" => Value::empty_array()))
        }
        "huntDeer.buyChaseNum" => {
            let cnt = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 20);
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, cnt * 50, now_ts)?;
                    let mut st = get_mode_state(p, "world_huntdeer");
                    st.insert(
                        "buy_chase_num".into(),
                        PlayerJson::from(st_u64(&st, "buy_chase_num", 0) + cnt),
                    );
                    st.insert(
                        "chase_num".into(),
                        PlayerJson::from(st_u64(&st, "chase_num", 5) + cnt * 5),
                    );
                    save_mode_state(p, "world_huntdeer", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "huntDeer.attack" | "huntDeer.sweepEnemy" => {
            let Some(btl) = run_tivo_battle(ctx, 0, 720_002, "TrụcLộc_Địch", 115, 650_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_huntdeer");
                    st.insert(
                        "attack_num".into(),
                        PlayerJson::from(st_u64(&st, "attack_num", 0) + 1),
                    );
                    st.insert(
                        "suc_num".into(),
                        PlayerJson::from(st_u64(&st, "suc_num", 0) + u64::from(btl.is_win)),
                    );
                    save_mode_state(p, "world_huntdeer", st);
                    p.grant_currency(CurrencyType::Gold, 50, now_ts);
                    p.grant_currency(CurrencyType::Copper, 75_000, now_ts);
                    Ok(())
                },
                |_, ()| {
                    vmap!(
                        "ret" => "ok",
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "fightStr" => btl.fight_amf.clone(),
                    )
                },
            )
        }
        "huntDeer.receiveTaskReward" | "huntDeer.oneKeyReceiveTaskReward" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_huntdeer");
                    if m == "huntDeer.oneKeyReceiveTaskReward" {
                        let mut claimed = st_obj(&st, "tasks");
                        let mut any = false;
                        for id in 1..=12u32 {
                            let k = id.to_string();
                            if st_u64(&claimed, &k, 0) == 0 {
                                claimed.insert(k, PlayerJson::from(1u32));
                                any = true;
                            }
                        }
                        if !any {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        st.insert("tasks".into(), PlayerJson::Object(claimed));
                    } else {
                        claim_mode_id(&mut st, "tasks", rid)?;
                    }
                    save_mode_state(p, "world_huntdeer", st);
                    p.grant_currency(CurrencyType::Gold, 100, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        // ====================================================================
        // 4. guildWar (Quân Đoàn Chiến)
        // ====================================================================
        "guildWar.getCityList" => rpc_ok(snap_amf("guildWar.getCityList", now_ts)),
        "guildWar.getBaseData" => rpc_ok(snap_amf("guildWar.getBaseData", now_ts)),
        "guildWar.getAllSignupNum" => rpc_ok(snap_amf("guildWar.getAllSignupNum", now_ts)),
        "guildWar.enterHall" | "guildWar.leaveHall" | "guildWar.enter" | "guildWar.leave"
        | "guildWar.inspirate" => rpc_ok_str(),
        "guildWar.signUp" => {
            let city_id = arg_u64_loose(req, 0).unwrap_or(1);
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_guildwar");
                    let mut signed = st_obj(&st, "signed");
                    signed.insert(city_id.to_string(), PlayerJson::from(1u32));
                    st.insert("signed".into(), PlayerJson::Object(signed));
                    save_mode_state(p, "world_guildwar", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "guildWar.receiveReward" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_guildwar");
                    claim_mode_id(&mut st, "rewards", rid)?;
                    save_mode_state(p, "world_guildwar", st);
                    p.grant_currency(CurrencyType::Gold, 100, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        _ => None,
    }
}
