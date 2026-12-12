use super::*;
use crate::tivo_world_snapshot::TivoWorldSnapshot;
use gserver_gameplay::state_sync::u64_to_amf3;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let snap = TivoWorldSnapshot::global();
    match m {
        // ====================================================================
        // worldRank (Vương Giả Đỉnh)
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
                obj.insert(
                    "open_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(3_600)),
                );
                obj.insert("end_time".into(), PlayerJson::from(now_ts + 5 * 86_400));
                obj.insert(
                    "begin_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(3_600)),
                );
                obj.insert(
                    "match_bgn_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(3_600)),
                );
                obj.insert(
                    "match_end_time".into(),
                    PlayerJson::from(now_ts + 5 * 86_400),
                );
                obj.insert(
                    "is_skip".into(),
                    PlayerJson::from(st_u64(&st, "is_skip", 0)),
                );
                let daily_ids: Vec<PlayerJson> = st_obj(&st, "daily_tasks")
                    .keys()
                    .filter_map(|k| k.parse::<u32>().ok().map(PlayerJson::from))
                    .collect();
                obj.insert(
                    "task_info".into(),
                    PlayerJson::Object(BTreeMap::from([
                        (
                            "atk_num".into(),
                            PlayerJson::from(st_u64(&st, "atk_num", 0)),
                        ),
                        (
                            "suc_num".into(),
                            PlayerJson::from(st_u64(&st, "suc_num", 0)),
                        ),
                        (
                            "atk_num_today".into(),
                            PlayerJson::from(st_u64(&st, "atk_num", 0)),
                        ),
                        (
                            "suc_num_today".into(),
                            PlayerJson::from(st_u64(&st, "suc_num", 0)),
                        ),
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
        "worldRank.getAllSkillInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_worldrank");
            let mut skills = snap
                .rpc_rebased("worldRank.getAllSkillInfo", now_ts)
                .and_then(|j| j.as_object().cloned())
                .unwrap_or_default();
            for (k, v) in st_obj(&st, "skills") {
                skills.insert(k, v);
            }
            player_json_to_amf3(&PlayerJson::Object(skills))
        }),
        "worldRank.getRankList" => {
            ctx.read_profile(|p| snap_with_self("worldRank.getRankList(1)", p, now_ts))
        }
        "worldRank.getTopUser" => rpc_ok(snap_amf("worldRank.getTopUser(1)", now_ts)),
        "worldRank.getTopUserHis" => rpc_ok(snap_amf("worldRank.getTopUserHis(1)", now_ts)),
        "worldRank.getTeamInfo" => rpc_ok(snap_amf("seperateTeam.getServerInfo(1)", now_ts)),
        "worldRank.getTopBrid" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_worldrank");
            st.get("top_brids")
                .and_then(PlayerJson::as_array)
                .map(|arr| Value::dense_array(arr.iter().map(player_json_to_amf3).collect()))
                .unwrap_or_else(Value::empty_array)
        }),
        "worldRank.setIsSkip" => {
            let flag = req
                .args
                .first()
                .and_then(Value::as_i64)
                .unwrap_or(0)
                .clamp(0, 1) as u32;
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
        "worldRank.promoteSkill" => {
            let skill_id = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 8) as u32;
            let cost_type = arg_u64_loose(req, 1).unwrap_or(1);
            let cost_val = arg_u64_loose(req, 2).unwrap_or(1).clamp(1, 10_000);
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldrank");
                    if cost_type == 2 {
                        p.consume_currency(CurrencyType::Gold, cost_val.min(500) * 10, now_ts)?;
                    } else {
                        let cur_pt = st_u64(&st, "point", 0);
                        st.insert(
                            "point".into(),
                            PlayerJson::from(cur_pt.saturating_sub(cost_val)),
                        );
                    }
                    let mut skills = st_obj(&st, "skills");
                    let k = skill_id.to_string();
                    let cur_entry = skills
                        .get(&k)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let mut lv = st_u64(&cur_entry, "level", 0);
                    let mut exp = st_u64(&cur_entry, "exp", 0).saturating_add(cost_val * 100);
                    while exp >= 1_000 {
                        exp -= 1_000;
                        lv = lv.saturating_add(1);
                    }
                    skills.insert(
                        k,
                        PlayerJson::Object(BTreeMap::from([
                            ("level".into(), PlayerJson::from(lv)),
                            ("exp".into(), PlayerJson::from(exp)),
                        ])),
                    );
                    st.insert("skills".into(), PlayerJson::Object(skills));
                    save_mode_state(p, "tivo_worldrank", st);
                    Ok((lv, exp))
                },
                |_, (lv, exp)| {
                    Value::map([(
                        skill_id.to_string(),
                        vmap!("level" => lv as i32, "exp" => exp as i32),
                    )])
                },
            )
        }
        "worldRank.buyAtkNum" => {
            let cnt = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 20);
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, cnt * 50, now_ts)?;
                    let mut st = get_mode_state(p, "tivo_worldrank");
                    st.insert(
                        "buy_num".into(),
                        PlayerJson::from(st_u64(&st, "buy_num", 0) + cnt),
                    );
                    save_mode_state(p, "tivo_worldrank", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "worldRank.match" | "worldRank.attack" => {
            let Some(btl) = run_tivo_battle(ctx, 0, 710_003, "VươngGiả_ĐốiThủ", 120, 700_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldrank");
                    let sc = st_u64(&st, "score", 0) + if btl.is_win { 30 } else { 10 };
                    let pt = st_u64(&st, "point", 0) + if btl.is_win { 20 } else { 5 };
                    st.insert("score".into(), PlayerJson::from(sc));
                    st.insert("point".into(), PlayerJson::from(pt));
                    st.insert(
                        "atk_num".into(),
                        PlayerJson::from(st_u64(&st, "atk_num", 0) + 1),
                    );
                    st.insert(
                        "suc_num".into(),
                        PlayerJson::from(st_u64(&st, "suc_num", 0) + u64::from(btl.is_win)),
                    );
                    let mut brids = st
                        .get("top_brids")
                        .and_then(PlayerJson::as_array)
                        .map(<[PlayerJson]>::to_vec)
                        .unwrap_or_default();
                    brids.insert(
                        0,
                        PlayerJson::Object(BTreeMap::from([
                            ("brid".into(), PlayerJson::from(btl.brid)),
                            ("time".into(), PlayerJson::from(now_ts)),
                            ("result".into(), PlayerJson::from(u32::from(btl.is_win))),
                            ("uname".into(), PlayerJson::from("VươngGiả_ĐốiThủ")),
                            ("server_id".into(), PlayerJson::from(2_900_161u32)),
                            ("score".into(), PlayerJson::from(sc)),
                        ])),
                    );
                    brids.truncate(20);
                    st.insert("top_brids".into(), PlayerJson::Array(brids));
                    save_mode_state(p, "tivo_worldrank", st);
                    p.grant_currency(CurrencyType::Gold, 40, now_ts);
                    p.grant_currency(CurrencyType::Copper, 40_000, now_ts);
                    Ok((sc, pt))
                },
                |_, (sc, pt)| {
                    let inner_rank = 50i32.saturating_sub((sc / 30) as i32).max(1);
                    let cross_rank = 90i32.saturating_sub((sc / 30) as i32).max(1);
                    vmap!(
                        "ret" => "ok",
                        "result" => btl.is_win,
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "battleRecord" => btl.fight_amf.clone(),
                        "fightStr" => btl.fight_amf.clone(),
                        "score" => sc as i32,
                        "point" => pt as i32,
                        "newInnerRank" => inner_rank,
                        "newCrossRank" => cross_rank,
                        "percentScore" => 0,
                        "formation" => Value::empty_array(),
                        "player" => vmap!(
                            "score" => sc.saturating_sub(10) as i32,
                            "server_id" => 2_900_161,
                            "va_extra" => vmap!(
                                "uname" => "VươngGiả_ĐốiThủ",
                                "quality" => 5,
                                "fight_force" => 700_000,
                                "utid" => 17,
                                "dress_id" => 1,
                            ),
                        ),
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
