use super::*;
use crate::tivo_world_snapshot::{overlay_player_fields, TivoWorldSnapshot};
use gserver_gameplay::state_sync::u64_to_amf3;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let snap = TivoWorldSnapshot::global();
    match m {
        // ====================================================================
        // 1. worldarena (Đỉnh Phong Đối Quyết)
        // ====================================================================
        "worldarena.getWorldArenaState" => {
            ctx.read_profile(|p| snap_with_self("worldarena.getWorldArenaState", p, now_ts))
        }
        "worldarena.getWorldArenaInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_worldarena");
            let Some(mut j) = snap.rpc_rebased("worldarena.getWorldArenaInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                overlay_player_fields(obj, p);
                let atk_used = st_u64(&st, "atk_used", 0);
                let buy_num = st_u64(&st, "buy_num", 0);
                let wins = st_u64(&st, "wins", 0);
                let left = (10u64 + buy_num * 5).saturating_sub(atk_used);
                obj.insert("atk_num".into(), PlayerJson::from(left));
                obj.insert("buy_atk_num".into(), PlayerJson::from(buy_num));
                obj.insert("kill_num".into(), PlayerJson::from(wins));
                obj.insert("conti_num".into(), PlayerJson::from(wins));
                obj.insert("max_conti_num".into(), PlayerJson::from(wins));
                obj.insert("stage".into(), PlayerJson::from("attack"));
            }
            player_json_to_amf3(&j)
        }),
        "worldarena.getAllRank" | "worldarena.getRankList" => {
            ctx.read_profile(|p| {
                let Some(mut j) = snap
                    .rpc_rebased("worldarena.getAllRank", now_ts)
                    .or_else(|| snap.rpc_rebased("worldperson.getRankList", now_ts))
                else {
                    return Value::empty_array();
                };
                if let PlayerJson::Object(ref mut obj) = j {
                    overlay_player_fields(obj, p);
                }
                player_json_to_amf3(&j)
            })
        }
        "worldarena.getRecordList" => {
            ctx.read_profile(|p| snap_with_self("worldarena.getRecordList", p, now_ts))
        }
        "worldarena.getAccountData" => {
            ctx.read_profile(|p| snap_with_self("worldarena.getAccountData", p, now_ts))
        }
        "worldarena.getFormation" => rpc_ok(formation_for_args(ctx, req)),
        "worldarena.leaveWorldArena"
        | "worldarena.signUp"
        | "worldarena.updateFmt"
        | "worldarena.reset" => rpc_ok_str(),
        "worldarena.buyAtkNum" => {
            let cnt = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 20);
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, cnt * 50, now_ts)?;
                    let mut st = get_mode_state(p, "tivo_worldarena");
                    let cur = st_u64(&st, "buy_num", 0);
                    st.insert("buy_num".into(), PlayerJson::from(cur + cnt));
                    save_mode_state(p, "tivo_worldarena", st);
                    Ok(cur + cnt)
                },
                |_, bn| vmap!("ret" => "ok", "buy_atk_num" => bn as i32),
            )
        }
        "worldarena.attack" => {
            let target = arg_u64_loose(req, 1).or_else(|| arg_u64_loose(req, 0)).unwrap_or(0);
            let Some(btl) = run_tivo_battle(ctx, target, 710_001, "ĐỉnhPhong_CaoThủ", 120, 800_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldarena");
                    let used = st_u64(&st, "atk_used", 0);
                    let bought = st_u64(&st, "buy_num", 0);
                    if used >= 10 + bought * 5 {
                        return Err(PlayerError::InvalidParameter("no_atk_num".into()));
                    }
                    st.insert("atk_used".into(), PlayerJson::from(used + 1));
                    let wins = st_u64(&st, "wins", 0) + u64::from(btl.is_win);
                    st.insert("wins".into(), PlayerJson::from(wins));
                    save_mode_state(p, "tivo_worldarena", st);
                    p.grant_currency(CurrencyType::Gold, if btl.is_win { 50 } else { 20 }, now_ts);
                    p.grant_currency(CurrencyType::Copper, 50_000, now_ts);
                    Ok(wins)
                },
                |_, wins| {
                    vmap!(
                        "ret" => "ok",
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "fightStr" => btl.fight_amf.clone(),
                        "kill_num" => wins as i32,
                        "conti_num" => wins as i32,
                    )
                },
            )
        }
        "worldarena.fetchReward" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldarena");
                    claim_mode_id(&mut st, "rewards", rid)?;
                    save_mode_state(p, "tivo_worldarena", st);
                    p.grant_currency(CurrencyType::Gold, 150, now_ts);
                    p.grant_currency(CurrencyType::Copper, 100_000, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        // ====================================================================
        // 2. contest (Đấu Lôi Đài)
        // ====================================================================
        "contest.getContestInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_contest");
            let Some(mut j) = snap.rpc_rebased("contest.getContestInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                overlay_player_fields(obj, p);
                if let Some(sp) = st.get("support_pos").and_then(PlayerJson::as_u64) {
                    obj.insert("support_pos".into(), PlayerJson::from(sp));
                }
                if st_u64(&st, "signed_up", 0) > 0 {
                    obj.insert("pos".into(), PlayerJson::from(1u32));
                }
            }
            player_json_to_amf3(&j)
        }),
        "contest.enterContest" | "contest.leaveContest" | "contest.updateFightInfo" => {
            rpc_ok_str()
        }
        "contest.getPageInfo" => rpc_ok(snap_amf("contest.getPageInfo(1)", now_ts)),
        "contest.getAuditionRecord" | "contest.getPromotionReport" => {
            rpc_ok(snap_amf("contest.getAuditionRecord", now_ts))
        }
        "contest.getPromotionInfo" => rpc_ok(snap_amf("contest.getPromotionInfo", now_ts)),
        "contest.getTempleInfo" => rpc_ok(snap_amf("contest.getTempleInfo", now_ts)),
        "contest.getBattleDataOfUser" => rpc_ok(formation_for_args(ctx, req)),
        "contest.getMySupport" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_contest");
            vmap!("support_pos" => st_u64(&st, "support_pos", 0) as i32)
        }),
        "contest.signUp" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_contest");
                st.insert("signed_up".into(), PlayerJson::from(1u32));
                save_mode_state(p, "tivo_contest", st);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),
        "contest.support" | "contest.cheer" => {
            let pos = arg_u64_loose(req, 0).unwrap_or(1);
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_contest");
                    st.insert("support_pos".into(), PlayerJson::from(pos));
                    save_mode_state(p, "tivo_contest", st);
                    p.grant_currency(CurrencyType::Copper, 30_000, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "contest.worship" => ctx.mutate_sync_user(
            |p| {
                let today = gserver_player::utc7_day_index(now_ts);
                let mut st = get_mode_state(p, "tivo_contest");
                if st_u64(&st, "worship_day", u64::MAX) == today {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                st.insert("worship_day".into(), PlayerJson::from(today));
                save_mode_state(p, "tivo_contest", st);
                p.grant_currency(CurrencyType::Gold, 50, now_ts);
                p.grant_currency(CurrencyType::Copper, 50_000, now_ts);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),
        "contest.challenge" | "contest.attack" => {
            let target = arg_u64_loose(req, 0).unwrap_or(0);
            let Some(btl) = run_tivo_battle(ctx, target, 710_002, "LôiĐài_ĐốiThủ", 110, 600_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_contest");
                    let wins = st_u64(&st, "wins", 0) + u64::from(btl.is_win);
                    st.insert("wins".into(), PlayerJson::from(wins));
                    save_mode_state(p, "tivo_contest", st);
                    p.grant_currency(CurrencyType::Gold, if btl.is_win { 60 } else { 20 }, now_ts);
                    p.grant_currency(CurrencyType::Copper, 50_000, now_ts);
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

        // ====================================================================
        // 3. lordwar (Quần Hùng Tranh Bá)
        // ====================================================================
        "lordwar.getLordInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_lordwar");
            let Some(mut j) = snap.rpc_rebased("lordwar.getLordInfo", now_ts) else {
                return vmap!("ret" => "ok", "round" => 0, "worship_time" => 0, "room_id" => 1, "team_id" => 1);
            };
            if let PlayerJson::Object(ref mut obj) = j {
                if let Some(wt) = st.get("worship_time").and_then(PlayerJson::as_u64) {
                    obj.insert("worship_time".into(), PlayerJson::from(wt));
                }
            }
            player_json_to_amf3(&j)
        }),
        "lordwar.enterLordwar"
        | "lordwar.leaveLordwar"
        | "lordwar.updateFightInfo"
        | "lordwar.clearFmtCd" => rpc_ok_str(),
        "lordwar.getPromotionInfo" => rpc_ok(snap_amf("lordwar.getPromotionInfo", now_ts)),
        "lordwar.getTempleInfo" => rpc_ok(snap_amf("lordwar.getTempleInfo", now_ts)),
        "lordwar.getMyteamInfo" => rpc_ok(snap_amf("lordwar.getMyteamInfo", now_ts)),
        "lordwar.getMyRecord" => rpc_ok(snap_amf("lordwar.getMyRecord", now_ts)),
        "lordwar.getMySupport" => rpc_ok(snap_amf("lordwar.getMySupport", now_ts)),
        "lordwar.getSupportSucTop" => rpc_ok(snap_amf("lordwar.getSupportSucTop(0)", now_ts)),
        "lordwar.register" | "lordwar.signUp" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_lordwar");
                st.insert("registered".into(), PlayerJson::from(1u32));
                save_mode_state(p, "tivo_lordwar", st);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),
        "lordwar.support" | "lordwar.cheer" => {
            let tid = arg_u64_loose(req, 0).unwrap_or(1);
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_lordwar");
                    st.insert("support_id".into(), PlayerJson::from(tid));
                    save_mode_state(p, "tivo_lordwar", st);
                    p.grant_currency(CurrencyType::Copper, 30_000, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "lordwar.worship" => ctx.mutate_sync_user(
            |p| {
                let today = gserver_player::utc7_day_index(now_ts);
                let mut st = get_mode_state(p, "tivo_lordwar");
                if st_u64(&st, "worship_day", u64::MAX) == today {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                st.insert("worship_day".into(), PlayerJson::from(today));
                st.insert("worship_time".into(), PlayerJson::from(now_ts));
                save_mode_state(p, "tivo_lordwar", st);
                p.grant_currency(CurrencyType::Gold, 60, now_ts);
                p.grant_currency(CurrencyType::Copper, 60_000, now_ts);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),

        // ====================================================================
        // 4. worldRank (Vương Giả Đỉnh)
        // ====================================================================
        "worldRank.getInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_worldrank");
            let Some(mut j) = snap.rpc_rebased("worldRank.getInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                let score = st_u64(&st, "score", 0);
                let point = st_u64(&st, "point", 0);
                obj.insert("score".into(), PlayerJson::from(score));
                obj.insert("max_score".into(), PlayerJson::from(score));
                obj.insert("point".into(), PlayerJson::from(point));
                obj.insert("is_skip".into(), PlayerJson::from(st_u64(&st, "is_skip", 0)));
                let daily_ids: Vec<PlayerJson> = st_obj(&st, "daily_tasks")
                    .keys()
                    .filter_map(|k| k.parse::<u32>().ok().map(PlayerJson::from))
                    .collect();
                obj.insert(
                    "task_info".into(),
                    PlayerJson::Object(BTreeMap::from([
                        ("atk_num".into(), PlayerJson::from(st_u64(&st, "atk_num", 0))),
                        ("suc_num".into(), PlayerJson::from(st_u64(&st, "suc_num", 0))),
                        ("atk_num_today".into(), PlayerJson::from(st_u64(&st, "atk_num", 0))),
                        ("suc_num_today".into(), PlayerJson::from(st_u64(&st, "suc_num", 0))),
                        (
                            "rewarded".into(),
                            PlayerJson::Object(BTreeMap::from([
                                ("daily".into(), PlayerJson::Array(daily_ids)),
                                ("forever".into(), PlayerJson::Array(Vec::new())),
                            ])),
                        ),
                    ])),
                );
            }
            player_json_to_amf3(&j)
        }),
        "worldRank.getAllSkillInfo" => rpc_ok(snap_amf("worldRank.getAllSkillInfo", now_ts)),
        "worldRank.getRankList" => {
            ctx.read_profile(|p| snap_with_self("worldRank.getRankList(1)", p, now_ts))
        }
        "worldRank.getTopUser" => rpc_ok(snap_amf("worldRank.getTopUser(1)", now_ts)),
        "worldRank.getTopUserHis" => rpc_ok(snap_amf("worldRank.getTopUserHis(1)", now_ts)),
        "worldRank.getTeamInfo" => rpc_ok(snap_amf("seperateTeam.getServerInfo(1)", now_ts)),
        "worldRank.setIsSkip" => {
            let flag = req.args.first().and_then(Value::as_i64).unwrap_or(0).clamp(0, 1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldrank");
                    st.insert("is_skip".into(), PlayerJson::from(flag));
                    save_mode_state(p, "tivo_worldrank", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "worldRank.promoteSkill" => ctx.mutate_sync_user(
            |p| {
                p.consume_currency(CurrencyType::Copper, 50_000, now_ts)?;
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),
        "worldRank.buyAtkNum" => {
            let cnt = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 20);
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, cnt * 50, now_ts)?;
                    let mut st = get_mode_state(p, "tivo_worldrank");
                    st.insert("buy_num".into(), PlayerJson::from(st_u64(&st, "buy_num", 0) + cnt));
                    save_mode_state(p, "tivo_worldrank", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "worldRank.match" | "worldRank.attack" => {
            let Some(btl) = run_tivo_battle(ctx, 0, 710_003, "VươngGiả_ĐốiThủ", 120, 700_000) else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldrank");
                    let sc = st_u64(&st, "score", 0) + if btl.is_win { 30 } else { 10 };
                    let pt = st_u64(&st, "point", 0) + if btl.is_win { 20 } else { 5 };
                    st.insert("score".into(), PlayerJson::from(sc));
                    st.insert("point".into(), PlayerJson::from(pt));
                    st.insert("atk_num".into(), PlayerJson::from(st_u64(&st, "atk_num", 0) + 1));
                    st.insert(
                        "suc_num".into(),
                        PlayerJson::from(st_u64(&st, "suc_num", 0) + u64::from(btl.is_win)),
                    );
                    save_mode_state(p, "tivo_worldrank", st);
                    p.grant_currency(CurrencyType::Gold, 40, now_ts);
                    p.grant_currency(CurrencyType::Copper, 40_000, now_ts);
                    Ok((sc, pt))
                },
                |_, (sc, pt)| {
                    vmap!(
                        "ret" => "ok",
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "fightStr" => btl.fight_amf.clone(),
                        "score" => sc as i32,
                        "point" => pt as i32,
                    )
                },
            )
        }
        "worldRank.recvTaskReward" | "worldRank.fetchTaskReward" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldrank");
                    claim_mode_id(&mut st, "daily_tasks", rid)?;
                    save_mode_state(p, "tivo_worldrank", st);
                    p.grant_currency(CurrencyType::Gold, 100, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "worldRank.recvDailyReward" | "worldRank.fetchRankReward" => ctx.mutate_sync_user(
            |p| {
                let today = gserver_player::utc7_day_index(now_ts);
                let mut st = get_mode_state(p, "tivo_worldrank");
                if st_u64(&st, "rank_rw_day", u64::MAX) == today {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                st.insert("rank_rw_day".into(), PlayerJson::from(today));
                save_mode_state(p, "tivo_worldrank", st);
                p.grant_currency(CurrencyType::Gold, 150, now_ts);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),

        _ => None,
    }
}
