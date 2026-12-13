use super::*;

pub(super) fn try_handle(env: &mut WorldRpcEnv<'_>) -> Option<WorldRpcOutput> {
    let req = env.req;
    let norm_world_method = env.norm_world_method;
    let req_is_tm = env.req_is_tm;
    let uid = env.uid;
    let now_ts = env.now_ts;
    let now_i64 = env.now_i64;
    let _ = (req, req_is_tm, uid, now_ts, now_i64);
    let handled = match norm_world_method {
        "copy.getCopy" | "timeMachineCopy.getCopy" => {
            if env.is_tm_realm && !env.has_tm_profile {
                return Some(err_reply(req, "tm_user_not_created", now_i64));
            }
            let copy_is_tm = env.is_tm_wire_or_realm
                || req.method.starts_with("timeMachineCopy.")
                || norm_world_method.starts_with("timeMachineCopy.");
            let chap_id =
                match crate::parse_optional_positive_u32(req.args.first(), "invalid_copy_stage") {
                    Ok(opt) => opt.unwrap_or(1001),
                    Err(code) => return Some(err_reply(req, &code, now_i64)),
                };
            let gp_dto = env.gameplay.copy.get_chapter_ext(uid, chap_id, copy_is_tm);
            let mut ret_val = dto_to_amf3(&gp_dto, true);
            // Populate `va_copy` required by `CopyInfoDataController` & `MainScene:isGuideFirstFight`!
            // Scope first-fight tutorial synthesis strictly to chapter 1001 (`100101`).
            let mut va_copy_entries: Vec<(String, Value)> = Vec::new();
            if let Some(info_map) = gp_dto.get("va_copy_info").and_then(|v| v.as_map()) {
                for (stage_k, rec) in info_map {
                    let raw_stars = rec.get("star").and_then(|s| s.as_i64()).unwrap_or(0);
                    let stars = if !copy_is_tm
                        && chap_id == 1001
                        && stage_k == "100101"
                        && raw_stars == 0
                    {
                        3
                    } else {
                        raw_stars
                    };
                    let reset_num = rec.get("reset_num").and_then(|r| r.as_i64()).unwrap_or(0);
                    let pass_num = rec.get("pass").and_then(|p| p.as_i64()).unwrap_or(0);
                    let effective_pass = if pass_num > 0 {
                        pass_num
                    } else if stars > 0 {
                        1
                    } else {
                        0
                    };
                    let box_status = rec.get("box_status").and_then(|b| b.as_i64()).unwrap_or(0);
                    let star_status = gp_dto
                        .get("va_copy")
                        .and_then(|m| m.get(stage_k))
                        .and_then(|s| s.get("star_status"))
                        .and_then(|v| v.as_i64())
                        .or_else(|| rec.get("star_status").and_then(|v| v.as_i64()))
                        .unwrap_or(0);
                    va_copy_entries.push((
                        stage_k.clone(),
                        Value::map([
                            ("reset", Value::Int(reset_num as i32)),
                            ("normal_star", Value::Int(stars as i32)),
                            ("star_status", Value::Int(star_status as i32)),
                            ("pass", Value::Int(effective_pass as i32)),
                            (
                                "box_reward",
                                Value::Int(if box_status >= 2 { 1 } else { 0 }),
                            ),
                        ]),
                    ));
                }
            }
            if !copy_is_tm && chap_id == 1001 && !va_copy_entries.iter().any(|(k, _)| k == "100101")
            {
                va_copy_entries.push((
                    "100101".to_string(),
                    Value::map([
                        ("reset", Value::Int(0)),
                        ("normal_star", Value::Int(3)),
                        ("star_status", Value::Int(0)),
                        ("pass", Value::Int(1)),
                        ("box_reward", Value::Int(0)),
                    ]),
                ));
            }
            if let Value::Object(ref mut obj) = ret_val {
                obj.insert("va_copy", Value::map(va_copy_entries));
            }
            ok_reply(req, env.session_token, ret_val, now_i64)
        }

        "barrage.sendBarrage" => {
            let Some(profile) = env.store.get_player(uid).cloned() else {
                return Some(err_reply(req, "player_missing", now_i64));
            };
            let msg = req
                .args
                .get(1)
                .and_then(Value::as_str)
                .or_else(|| req.args.first().and_then(Value::as_str))
                .unwrap_or("")
                .to_string();
            let mut payload = vec![
                ("sender_uname", Value::String(profile.uname.clone())),
                ("sender_uid", u64_to_amf3(uid)),
                ("sender_utid", Value::Int(profile.utid as i32)),
                ("server_id", Value::Int(profile.server_id as i32)),
                ("group_id", Value::String(profile.group_id.clone())),
                ("guild_id", Value::Int(0)),
                ("message", Value::String(msg)),
            ];
            if profile.dress_id > 0 {
                payload.push(("dress_id", Value::Int(profile.dress_id as i32)));
            }
            let push_env =
                S2cEnvelope::push("re.barrage.sendmessage", Value::map(payload)).with_time(now_i64);
            let peer_envelopes = env
                .online_peer_uids
                .iter()
                .copied()
                .filter(|&peer_uid| peer_uid != uid)
                .map(|peer_uid| (peer_uid, push_env.clone()))
                .collect();
            let mut main_env =
                S2cEnvelope::ok_response(&req.callback_name, Value::Bool(true)).with_time(now_i64);
            if !env.session_token.is_empty() {
                main_env = main_env.with_token(env.session_token.to_string());
            }
            WorldRpcOutput {
                caller_envelopes: vec![main_env, push_env],
                peer_envelopes,
            }
        }

        "evaluate.getHeroEvaluate" => {
            let htid = match crate::parse_optional_nonneg_u32(req.args.first(), "invalid_htid") {
                Ok(opt) => opt.unwrap_or(0),
                Err(code) => return Some(err_reply(req, &code, now_i64)),
            };
            let (mut praise_eids, mut hot_evals, mut other_evals) =
                (Vec::new(), Vec::new(), Vec::new());
            for e in env.evaluates.get(&htid).cloned().unwrap_or_default() {
                if e.praised_uids.contains(&uid) {
                    praise_eids.push(Value::Int(e.eid as i32));
                }
                let va_msg = Value::map([
                    ("message", Value::String(e.message)),
                    ("sender_uid", u64_to_amf3(e.sender_uid)),
                    ("sender_uname", Value::String(e.sender_uname)),
                    ("sender_utid", Value::Int(e.sender_utid as i32)),
                ]);
                let item = Value::map([
                    ("eid", Value::Int(e.eid as i32)),
                    ("praise", Value::Int(e.praise as i32)),
                    ("negative", Value::Int(e.negative as i32)),
                    ("va_message", va_msg),
                ]);
                if e.praise > 0 {
                    hot_evals.push(item);
                } else {
                    other_evals.push(item);
                }
            }
            ok_reply(
                req,
                env.session_token,
                Value::map([
                    ("praiseEids", Value::dense_array(praise_eids)),
                    ("hotEvaluate", Value::dense_array(hot_evals)),
                    ("otherEvaluate", Value::dense_array(other_evals)),
                ]),
                now_i64,
            )
        }

        "evaluate.doEvaluate" => {
            let Some(profile) = env.store.get_player(uid).cloned() else {
                return Some(err_reply(req, "player_missing", now_i64));
            };
            let htid = match crate::parse_optional_nonneg_u32(req.args.first(), "invalid_htid") {
                Ok(opt) => opt.unwrap_or(0),
                Err(code) => return Some(err_reply(req, &code, now_i64)),
            };
            let msg = req
                .args
                .get(1)
                .and_then(Value::as_str)
                .unwrap_or("")
                .to_string();
            (*env.eval_seq) += 1;
            let eid = *env.eval_seq;
            (*env.evaluates)
                .entry(htid)
                .or_default()
                .push(HeroEvalEntry {
                    eid,
                    sender_uid: uid,
                    sender_uname: profile.uname,
                    sender_utid: profile.utid,
                    message: msg,
                    praise: 0,
                    negative: 0,
                    praised_uids: BTreeSet::new(),
                });
            ok_reply(req, env.session_token, Value::Int(eid as i32), now_i64)
        }

        "evaluate.praise" | "evaluate.negative" => {
            let Ok(Some(eid)) =
                crate::parse_optional_positive_u32(req.args.first(), "invalid_eval_id")
            else {
                return Some(err_reply(req, "invalid_eval_id", now_i64));
            };
            let is_praise = norm_world_method == "evaluate.praise";
            for list in env.evaluates.values_mut() {
                if let Some(entry) = list.iter_mut().find(|e| e.eid == eid) {
                    if is_praise {
                        if entry.praised_uids.insert(uid) {
                            entry.praise += 1;
                        }
                    } else {
                        entry.negative += 1;
                    }
                    break;
                }
            }
            ok_reply(req, env.session_token, Value::String("ok".into()), now_i64)
        }

        "friend.getFriendInfo" => {
            let mut flist = Vec::new();
            if let Some(p) = env.store.get_player(uid) {
                if let Some(fobj) = p
                    .event_state
                    .get("friends_state")
                    .and_then(|v| v.get("friends"))
                    .and_then(|v| v.as_object())
                {
                    for fuid in fobj.keys().filter_map(|s| s.parse::<u64>().ok()) {
                        let fp = env.store.get_player(fuid);
                        flist.push(Value::map([
                            ("uid", Value::Int(fuid as i32)),
                            (
                                "uname",
                                Value::String(
                                    fp.map_or_else(|| format!("Player{fuid}"), |x| x.uname.clone()),
                                ),
                            ),
                            ("utid", Value::Int(fp.map_or(1, |x| x.utid as i32))),
                            ("level", Value::Int(fp.map_or(1, |x| x.level as i32))),
                            (
                                "fight_force",
                                Value::Int(fp.map_or(1000, |x| x.fc.min(i32::MAX as u64) as i32)),
                            ),
                            ("status", Value::Int(1)),
                        ]));
                    }
                }
            }
            ok_reply(
                req,
                env.session_token,
                Value::map([
                    ("friendList", Value::dense_array(flist)),
                    ("blackList", Value::empty_array()),
                    ("todayPresentUids", Value::empty_array()),
                    ("todayReceiveTimes", Value::Int(0)),
                ]),
                now_i64,
            )
        }

        "classicWar.getClassicWarInfo" => {
            let (uname, htid, fc, lv) = env.store.get_player(uid).map_or_else(
                || ("ChuaCong".to_string(), 1i32, 1_000u64, 1i32),
                |p| {
                    (
                        p.uname.clone(),
                        p.utid.max(1) as i32,
                        p.fc,
                        p.level.max(1) as i32,
                    )
                },
            );
            let time_cfg = Value::map([
                (
                    "period_bgn_time",
                    u64_to_amf3(now_ts.saturating_sub(86_400)),
                ),
                ("attack_end_time", u64_to_amf3(now_ts + 5 * 86_400)),
                ("reward_end_time", u64_to_amf3(now_ts + 6 * 86_400)),
                ("period_end_time", u64_to_amf3(now_ts + 7 * 86_400)),
            ]);
            ok_reply(
                req,
                env.session_token,
                Value::map([
                    ("ret", Value::String("ok".into())),
                    ("uname", Value::String(uname)),
                    ("htid", Value::Int(htid)),
                    ("fight_force", u64_to_amf3(fc)),
                    ("no_reward_num", Value::Int(0)),
                    ("rank", Value::Int(0)),
                    ("top_rank", Value::Int(0)),
                    ("reward_num", Value::Int(0)),
                    ("buy_num", Value::Int(0)),
                    ("point", Value::Int(0)),
                    ("team_title", Value::Int(1)),
                    ("today_level", Value::Int(lv)),
                    ("reward_info", Value::empty_array()),
                    (
                        "myTeamInfo",
                        Value::map([("ret", Value::String("no".into()))]),
                    ),
                    ("time_config", time_cfg),
                ]),
                now_i64,
            )
        }

        "guild.getGuildList" | "guild.getGuildListByName" => {
            let offset = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as usize;
            let limit = req.args.get(1).and_then(Value::as_i64).unwrap_or(10).max(1) as usize;
            let query = (norm_world_method == "guild.getGuildListByName")
                .then(|| req.args.get(2).and_then(Value::as_str).unwrap_or(""));
            let dto = env.gameplay.cross_guild.get_guild_list(
                uid,
                offset,
                limit,
                query,
                &env.gameplay.players,
            );
            ok_reply(req, env.session_token, dto_to_amf3(&dto, true), now_i64)
        }

        "top.get" => {
            let tab = req
                .args
                .first()
                .and_then(Value::as_str)
                .unwrap_or("fight_force_max");
            let self_profile = env.store.get_player(uid);
            let mut ret_val = env
                .bxh_snapshot
                .build_top_get_reply_with(tab, self_profile, || env.store.all_players());
            let praise_counts = crate::load_praise_counts(&(*env.store));
            apply_praise_counts_to_rank_amf3(&mut ret_val, &praise_counts);
            ok_reply(req, env.session_token, ret_val, now_i64)
        }

        "top.getWorldFightForceRank" => {
            let offset = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as usize;
            let limit = req
                .args
                .get(1)
                .and_then(Value::as_i64)
                .unwrap_or(50)
                .clamp(1, 100) as usize;
            let tivo = crate::tivo_world_snapshot::TivoWorldSnapshot::global();
            let mut ret_val = if env.bxh_snapshot.has_world_fight_force_rows() {
                let locals = collect_all_persisted_profiles(env.store);
                env.bxh_snapshot
                    .build_world_fight_force_paginated(&locals, uid, offset, limit)
            } else if !tivo.world_rank_rows().is_empty() {
                let locals = collect_all_persisted_profiles(env.store);
                let json = tivo.build_world_fight_force_rank(&locals, uid, offset, limit);
                player_json_to_amf3(&json)
            } else {
                let self_profile = env.store.get_player(uid);
                env.bxh_snapshot
                    .build_world_fight_force_reply_with(self_profile, || env.store.all_players())
            };
            let praise_counts = crate::load_praise_counts(&(*env.store));
            apply_praise_counts_to_rank_amf3(&mut ret_val, &praise_counts);
            ok_reply(req, env.session_token, ret_val, now_i64)
        }

        "top.getUserInfo" => {
            let target_uid = if req.args.len() >= 3 {
                req.args
                    .get(2)
                    .and_then(Value::as_i64)
                    .or_else(|| req.args.first().and_then(Value::as_i64))
            } else {
                req.args.first().and_then(Value::as_i64)
            }
            .filter(|&n| n >= 0)
            .unwrap_or(0) as u64;
            let snap = env.bxh_snapshot;
            let resolved_uid = if target_uid == 0 {
                req.args
                    .get(1)
                    .and_then(Value::as_str)
                    .and_then(|pid_s| {
                        snap.find_uid_by_pid(pid_s).or_else(|| {
                            (*env.store)
                                .all_players()
                                .find(|p| p.pid == pid_s)
                                .map(|p| p.uid)
                        })
                    })
                    .unwrap_or(uid)
            } else {
                target_uid
            };
            if let Some(info) = snap.get_user_info(resolved_uid) {
                return Some(ok_reply(req, env.session_token, info, now_i64));
            }
            if let Some(p) = env.store.get_player(resolved_uid) {
                let ret_val = Value::map([
                    ("uid", u64_to_amf3(p.uid)),
                    ("pid", Value::String(p.pid.clone())),
                    ("server_id", Value::Int(p.server_id as i32)),
                    ("uname", Value::String(p.uname.clone())),
                    ("level", Value::Int(p.level as i32)),
                    ("vip", Value::Int(p.vip as i32)),
                    ("fight_force", u64_to_amf3(p.fc)),
                    ("utid", Value::Int(p.utid as i32)),
                    ("htid", Value::Int(p.utid as i32)),
                    ("dress_id", Value::Int(p.dress_id as i32)),
                    ("avatar_id", Value::Int(p.avatar_id as i32)),
                    ("guild_id", u64_to_amf3(p.guild_id)),
                ]);
                return Some(ok_reply(req, env.session_token, ret_val, now_i64));
            }
            ok_reply(req, env.session_token, Value::empty_array(), now_i64)
        }
        _ => return None,
    };
    Some(handled)
}
