use super::*;
use crate::tivo_world_snapshot::{overlay_player_fields, TivoWorldSnapshot};
use gserver_gameplay::state_sync::u64_to_amf3;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let snap = TivoWorldSnapshot::global();
    match m {
        // ====================================================================
        // 5. survival (Bách Chiến Sa Trường)
        // ====================================================================
        "survival.getInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_survival");
            let Some(mut j) = snap.rpc_rebased("survival.getInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                if let Some(PlayerJson::Object(ref mut u)) = obj.get_mut("user") {
                    overlay_player_fields(u, p);
                    let used = st_u64(&st, "atk_used", 0);
                    let bought = st_u64(&st, "buy_num", 0);
                    u.insert(
                        "challenge_num".into(),
                        PlayerJson::from((30 + bought * 5).saturating_sub(used)),
                    );
                    u.insert("buy_num".into(), PlayerJson::from(bought));
                }
            }
            player_json_to_amf3(&j)
        }),
        "survival.enterSurvival"
        | "survival.leaveSurvival"
        | "survival.register"
        | "survival.updateFmt" => rpc_ok_str(),
        "survival.getBuff" => rpc_ok(snap_amf("survival.getBuff", now_ts)),
        "survival.getDetailInfo" | "survival.getEnemyInfo" => rpc_ok(formation_for_args(ctx, req)),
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
        // 6. worldperson (Đối Quyết Liên SV)
        // ====================================================================
        "worldperson.getInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_worldperson");
            let Some(mut j) = snap.rpc_rebased("worldperson.getInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                let used = st_u64(&st, "atk_used", 0);
                let bought = st_u64(&st, "buy_num", 0);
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
            }
            player_json_to_amf3(&j)
        }),
        "worldperson.getRankList" => {
            ctx.read_profile(|p| snap_with_self("worldperson.getRankList", p, now_ts))
        }
        "worldperson.getFormation" => rpc_ok(formation_for_args(ctx, req)),
        "worldperson.refreshEnemies" => {
            let enemies = snap
                .rpc_rebased("worldperson.getInfo", now_ts)
                .and_then(|j| match j {
                    PlayerJson::Object(mut obj) => obj.remove("enemies"),
                    _ => None,
                })
                .map(|e| player_json_to_amf3(&e))
                .unwrap_or_else(Value::empty_array);
            rpc_ok(enemies)
        }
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
            let target = arg_u64_loose(req, 1)
                .or_else(|| arg_u64_loose(req, 0))
                .unwrap_or(0);
            let Some(btl) = run_tivo_battle(ctx, target, 710_005, "ĐốiQuyết_ĐốiThủ", 120, 750_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldperson");
                    st.insert(
                        "atk_used".into(),
                        PlayerJson::from(st_u64(&st, "atk_used", 0) + 1),
                    );
                    let sc = st_u64(&st, "score", 0) + if btl.is_win { 50 } else { 15 };
                    let wn = st_u64(&st, "win_num", 0) + u64::from(btl.is_win);
                    st.insert("score".into(), PlayerJson::from(sc));
                    st.insert("win_num".into(), PlayerJson::from(wn));
                    save_mode_state(p, "tivo_worldperson", st);
                    p.grant_currency(CurrencyType::Gold, 50, now_ts);
                    p.grant_currency(CurrencyType::Copper, 50_000, now_ts);
                    Ok((sc, wn))
                },
                |_, (sc, wn)| {
                    vmap!(
                        "ret" => "ok",
                        "win" => btl.is_win,
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "fightStr" => btl.fight_amf.clone(),
                        "score" => sc as i32,
                        "win_num" => wn as i32,
                    )
                },
            )
        }
        "worldperson.fetchWinReward" | "worldperson.receiveBox" | "worldperson.fetchReward" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldperson");
                    claim_mode_id(&mut st, "rewards", rid)?;
                    save_mode_state(p, "tivo_worldperson", st);
                    p.grant_currency(CurrencyType::Gold, 120, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        // ====================================================================
        // 7. twinsBattle (Song Hùng Tranh Bá)
        // ====================================================================
        "twinsBattle.getBaseInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_twins");
            let Some(mut j) = snap.rpc_rebased("twinsBattle.getBaseInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                let claimed = st_obj(&st, "tasks");
                if let Some(PlayerJson::Object(ref mut tasks)) = obj.get_mut("tasks") {
                    for (tk, tv) in tasks.iter_mut() {
                        if let PlayerJson::Object(ref mut cell) = tv {
                            if st_u64(&claimed, tk, 0) > 0 {
                                cell.insert("done".into(), PlayerJson::from(1u32));
                                cell.insert("gotten".into(), PlayerJson::from(1u32));
                            }
                        }
                    }
                }
            }
            player_json_to_amf3(&j)
        }),
        "twinsBattle.getEnterInfo" => {
            ctx.read_profile(|p| snap_with_self("twinsBattle.getEnterInfo", p, now_ts))
        }
        "twinsBattle.getRankList" => {
            ctx.read_profile(|p| snap_with_self("twinsBattle.getRankList", p, now_ts))
        }
        "twinsBattle.getReports" => rpc_ok(snap_amf("twinsBattle.getReports", now_ts)),
        "twinsBattle.getPlayerFormation" | "twinsBattle.getEnemyFormation" => {
            rpc_ok(formation_for_args(ctx, req))
        }
        "twinsBattle.getInviteList" => rpc_ok(Value::empty_array()),
        "twinsBattle.createTeam"
        | "twinsBattle.enterTeam"
        | "twinsBattle.leaveTeam"
        | "twinsBattle.leaveTeamAfterReg"
        | "twinsBattle.ready"
        | "twinsBattle.regTeam"
        | "twinsBattle.changeFormation"
        | "twinsBattle.autoInviteRobot" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_twins");
                if m == "twinsBattle.autoInviteRobot" {
                    st.insert("has_robot".into(), PlayerJson::from(1u32));
                }
                save_mode_state(p, "tivo_twins", st);
                Ok(())
            },
            |_, ()| vmap!("ret" => "ok", "tid" => 10001),
        ),
        "twinsBattle.attack" | "twinsBattle.sweep" => {
            let Some(btl) = run_tivo_battle(ctx, 0, 710_006, "SongHùng_Boss", 110, 600_000) else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_twins");
                    let pt = st_u64(&st, "point", 0) + 100;
                    st.insert("point".into(), PlayerJson::from(pt));
                    save_mode_state(p, "tivo_twins", st);
                    p.grant_currency(CurrencyType::Gold, 60, now_ts);
                    p.grant_currency(CurrencyType::Copper, 80_000, now_ts);
                    Ok(pt)
                },
                |_, pt| {
                    vmap!(
                        "ret" => "ok",
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "fightStr" => btl.fight_amf.clone(),
                        "point" => pt as i32,
                    )
                },
            )
        }
        "twinsBattle.fetchTaskReward" | "twinsBattle.fetchTaskRewardOneKey" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(2001) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_twins");
                    if m == "twinsBattle.fetchTaskRewardOneKey" {
                        let mut claimed = st_obj(&st, "tasks");
                        let mut any = false;
                        for tid in 2001..=2008u32 {
                            let tk = tid.to_string();
                            if st_u64(&claimed, &tk, 0) == 0 {
                                claimed.insert(tk, PlayerJson::from(1u32));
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
                    save_mode_state(p, "tivo_twins", st);
                    p.grant_currency(CurrencyType::Gold, 150, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        // ====================================================================
        // 8. worldTrinity (Tam Quốc Kích Đấu) & 9. worldteam (Tổ Đội Liên SV)
        // ====================================================================
        "worldTrinity.getNoticeInfo" => rpc_ok(snap_amf("worldTrinity.getNoticeInfo", now_ts)),
        "worldTrinity.getBaseInfo" => ctx.read_profile(|p| {
            let Some(mut j) = snap.rpc_rebased("worldTrinity.getBaseInfo", now_ts) else {
                return vmap!("ret" => "ok");
            };
            if let PlayerJson::Object(ref mut obj) = j {
                obj.insert("ret".into(), PlayerJson::from("ok"));
                overlay_player_fields(obj, p);
            }
            player_json_to_amf3(&j)
        }),
        "worldTrinity.getRankList" => rpc_ok(snap_amf("worldTrinity.getRankList", now_ts)),
        "worldTrinity.getPromotionInfo" => {
            rpc_ok(snap_amf("worldTrinity.getPromotionInfo", now_ts))
        }
        "worldTrinity.getSupportList" => rpc_ok(snap_amf("worldTrinity.getSupportList", now_ts)),
        "worldTrinity.getBattleList" => rpc_ok(snap_amf("worldTrinity.getBattleList(1)", now_ts)),
        "worldTrinity.getTeamFormation"
        | "worldTrinity.getTeamFormationByTid"
        | "worldTrinity.getUserFormationInfo"
        | "worldTrinity.getOtherTeamFormation" => rpc_ok(formation_for_args(ctx, req)),
        "worldTrinity.createTeam"
        | "worldTrinity.enterRoom"
        | "worldTrinity.leave"
        | "worldTrinity.quitTeam"
        | "worldTrinity.ready"
        | "worldTrinity.register"
        | "worldTrinity.autoInviteRobot"
        | "worldTrinity.support" => rpc_ok(vmap!("ret" => "ok", "tid" => 20001)),
        "worldTrinity.matchEnemy" | "worldTrinity.attack" => {
            let Some(btl) = run_tivo_battle(ctx, 0, 710_007, "KíchĐấu_Đội", 120, 750_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    p.grant_currency(CurrencyType::Gold, 60, now_ts);
                    p.grant_currency(CurrencyType::Copper, 60_000, now_ts);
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

        "worldteam.getWorldTeamInfo" => ctx.read_profile(|p| {
            let Some(mut j) = snap.rpc_rebased("worldteam.getWorldTeamInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                overlay_player_fields(obj, p);
                obj.insert("today_level".into(), PlayerJson::from(p.level.max(1)));
            }
            player_json_to_amf3(&j)
        }),
        "worldteam.getRankList" => {
            ctx.read_profile(|p| snap_with_self("worldteam.getRankList", p, now_ts))
        }
        "worldteam.getFormation" => rpc_ok(formation_for_args(ctx, req)),
        "worldteam.createTeam" | "worldteam.autoInviteRobot" => {
            rpc_ok(vmap!("ret" => "ok", "tid" => 30001))
        }
        "worldteam.attack" => {
            let Some(btl) = run_tivo_battle(ctx, 0, 710_008, "TổĐội_ĐốiThủ", 120, 750_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    p.grant_currency(CurrencyType::Gold, 60, now_ts);
                    p.grant_currency(CurrencyType::Copper, 60_000, now_ts);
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
        "worldteam.fetchReward" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldteam");
                    claim_mode_id(&mut st, "rewards", rid)?;
                    save_mode_state(p, "tivo_worldteam", st);
                    p.grant_currency(CurrencyType::Gold, 120, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        _ => None,
    }
}
