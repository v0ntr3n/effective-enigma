//! World-level RPC handlers: PvE chapter queries (`copy.getCopy` / `timeMachineCopy.getCopy`),
//! leaderboards (`top.*`), hero evaluations (`evaluate.*`), barrage, red envelope rain,
//! cross-server war info, and secondary gateway host grants (`SecondaryGatewayGrant`).

use std::collections::{BTreeMap, BTreeSet};

use gserver_gameplay::town::TownRoomManager;
use gserver_player::JsonValue as PlayerJson;
use gserver_protocol::{S2cEnvelope, Value};

use crate::bridge::{dto_to_amf3, player_json_to_amf3, u64_to_amf3};
use crate::bxh_snapshot::build_self_rank_entry;

use super::{ConnectionSession, HandledRpc, LoggedInRpcCtx, ServerWorld, WorldInner};

#[derive(Debug, Clone)]
pub(super) struct SecondaryGatewayGrant {
    pub(super) uid: u64,
    pub(super) pid: String,
    pub(super) is_super_map: bool,
    pub(super) token: String,
    pub(super) expires_at: u64,
}

#[derive(Debug, Clone)]
pub(super) struct HeroEvalEntry {
    eid: u32,
    sender_uid: u64,
    sender_uname: String,
    sender_utid: u32,
    message: String,
    praise: u32,
    negative: u32,
    praised_uids: BTreeSet<u64>,
}

impl ServerWorld {
    pub(super) fn try_handle_world_rpc(
        &self,
        guard: &mut WorldInner,
        session: &ConnectionSession,
        ctx: &LoggedInRpcCtx<'_>,
    ) -> Option<HandledRpc> {
        let req = ctx.req;
        let norm_world_method = ctx.norm_world_method;
        let req_is_tm = ctx.req_is_tm;
        let uid = ctx.uid;
        let now_ts = ctx.now_ts;
        let now_i64 = ctx.now_i64;

        let handled = match norm_world_method {
            "copy.getCopy" | "timeMachineCopy.getCopy" => {
                if ctx.is_tm_realm && !ctx.has_tm_profile {
                    return Some(Self::err_reply(req, "tm_user_not_created", now_i64));
                }
                let copy_is_tm = ctx.is_tm_wire_or_realm
                    || req.method.starts_with("timeMachineCopy.")
                    || norm_world_method.starts_with("timeMachineCopy.");
                let chap_id = match crate::player_rpcs::parse_optional_positive_u32(
                    req.args.first(),
                    "invalid_copy_stage",
                ) {
                    Ok(opt) => opt.unwrap_or(1001),
                    Err(code) => return Some(Self::err_reply(req, &code, now_i64)),
                };
                let gp_dto = guard.gameplay.copy.get_chapter_ext(uid, chap_id, copy_is_tm);
                let mut ret_val = dto_to_amf3(&gp_dto, true);
                // Populate `va_copy` required by `CopyInfoDataController` & `MainScene:isGuideFirstFight`!
                // Scope first-fight tutorial synthesis strictly to chapter 1001 (`100101`).
                let mut va_copy_entries: Vec<(String, Value)> = Vec::new();
                if let Some(info_map) = gp_dto.get("va_copy_info").and_then(|v| v.as_map()) {
                    for (stage_k, rec) in info_map {
                        let raw_stars = rec.get("star").and_then(|s| s.as_i64()).unwrap_or(0);
                        let stars = if !copy_is_tm && chap_id == 1001 && stage_k == "100101" && raw_stars == 0 {
                            3
                        } else {
                            raw_stars
                        };
                        let reset_num = rec.get("reset_num").and_then(|r| r.as_i64()).unwrap_or(0);
                        let pass_num = rec.get("pass").and_then(|p| p.as_i64()).unwrap_or(0);
                        let effective_pass = if pass_num > 0 { pass_num } else if stars > 0 { 1 } else { 0 };
                        let box_status = rec.get("box_status").and_then(|b| b.as_i64()).unwrap_or(0);
                        va_copy_entries.push((
                            stage_k.clone(),
                            Value::map([
                                ("reset", Value::Int(reset_num as i32)),
                                ("normal_star", Value::Int(stars as i32)),
                                ("star_status", Value::Int(0)),
                                ("pass", Value::Int(effective_pass as i32)),
                                ("box_reward", Value::Int(if box_status >= 2 { 1 } else { 0 })),
                            ]),
                        ));
                    }
                }
                if !copy_is_tm && chap_id == 1001 && !va_copy_entries.iter().any(|(k, _)| k == "100101") {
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
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "barrage.sendBarrage" => {
                let Some(profile) = guard.store.get_player(uid).cloned() else {
                    return Some(Self::err_reply(req, "player_missing", now_i64));
                };
                let msg = req.args.get(1).and_then(Value::as_str)
                    .or_else(|| req.args.first().and_then(Value::as_str))
                    .unwrap_or("").to_string();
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
                let push_env = S2cEnvelope::push("re.barrage.sendmessage", Value::map(payload)).with_time(now_i64);
                let peer_envelopes = self.peers.read().keys().copied()
                    .filter(|&peer_uid| peer_uid != uid)
                    .map(|peer_uid| (peer_uid, push_env.clone()))
                    .collect();
                let mut main_env = S2cEnvelope::ok_response(&req.callback_name, Value::Bool(true)).with_time(now_i64);
                if !session.session_token.is_empty() {
                    main_env = main_env.with_token(session.session_token.clone());
                }
                HandledRpc { caller_envelopes: vec![main_env, push_env], peer_envelopes }
            }

            "evaluate.getHeroEvaluate" => {
                let htid = match crate::player_rpcs::parse_optional_nonneg_u32(req.args.first(), "invalid_htid") {
                    Ok(opt) => opt.unwrap_or(0),
                    Err(code) => return Some(Self::err_reply(req, &code, now_i64)),
                };
                let (mut praise_eids, mut hot_evals, mut other_evals) = (Vec::new(), Vec::new(), Vec::new());
                for e in guard.evaluates.get(&htid).cloned().unwrap_or_default() {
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
                    if e.praise > 0 { hot_evals.push(item); } else { other_evals.push(item); }
                }
                Self::ok_reply(req, session, Value::map([
                    ("praiseEids", Value::dense_array(praise_eids)),
                    ("hotEvaluate", Value::dense_array(hot_evals)),
                    ("otherEvaluate", Value::dense_array(other_evals)),
                ]), now_i64)
            }

            "evaluate.doEvaluate" => {
                let Some(profile) = guard.store.get_player(uid).cloned() else {
                    return Some(Self::err_reply(req, "player_missing", now_i64));
                };
                let htid = match crate::player_rpcs::parse_optional_nonneg_u32(req.args.first(), "invalid_htid") {
                    Ok(opt) => opt.unwrap_or(0),
                    Err(code) => return Some(Self::err_reply(req, &code, now_i64)),
                };
                let msg = req.args.get(1).and_then(Value::as_str).unwrap_or("").to_string();
                guard.eval_seq += 1;
                let eid = guard.eval_seq;
                guard.evaluates.entry(htid).or_default().push(HeroEvalEntry {
                    eid,
                    sender_uid: uid,
                    sender_uname: profile.uname,
                    sender_utid: profile.utid,
                    message: msg,
                    praise: 0,
                    negative: 0,
                    praised_uids: BTreeSet::new(),
                });
                Self::ok_reply(req, session, Value::Int(eid as i32), now_i64)
            }

            "evaluate.praise" | "evaluate.negative" => {
                let Ok(Some(eid)) = crate::player_rpcs::parse_optional_positive_u32(req.args.first(), "invalid_eval_id") else {
                    return Some(Self::err_reply(req, "invalid_eval_id", now_i64));
                };
                let is_praise = norm_world_method == "evaluate.praise";
                for list in guard.evaluates.values_mut() {
                    if let Some(entry) = list.iter_mut().find(|e| e.eid == eid) {
                        if is_praise {
                            if entry.praised_uids.insert(uid) { entry.praise += 1; }
                        } else {
                            entry.negative += 1;
                        }
                        break;
                    }
                }
                Self::ok_reply(req, session, Value::String("ok".into()), now_i64)
            }

            "friend.getFriendInfo" => {
                let mut flist = Vec::new();
                if let Some(p) = session.logged_in_uid.and_then(|u| guard.store.get_player(u)) {
                    if let Some(fobj) = p.event_state.get("friends_state").and_then(|v| v.get("friends")).and_then(|v| v.as_object()) {
                        for fuid in fobj.keys().filter_map(|s| s.parse::<u64>().ok()) {
                            let fp = guard.store.get_player(fuid);
                            flist.push(Value::map([
                                ("uid", Value::Int(fuid as i32)),
                                ("uname", Value::String(fp.map_or_else(|| format!("Player{fuid}"), |x| x.uname.clone()))),
                                ("utid", Value::Int(fp.map_or(1, |x| x.utid as i32))),
                                ("level", Value::Int(fp.map_or(1, |x| x.level as i32))),
                                ("fight_force", Value::Int(fp.map_or(1000, |x| x.fc.min(i32::MAX as u64) as i32))),
                                ("status", Value::Int(1)),
                            ]));
                        }
                    }
                }
                Self::ok_reply(req, session, Value::map([
                    ("friendList", Value::dense_array(flist)),
                    ("blackList", Value::empty_array()),
                    ("todayPresentUids", Value::empty_array()),
                    ("todayReceiveTimes", Value::Int(0)),
                ]), now_i64)
            }

            "classicWar.getClassicWarInfo" => {
                let (uname, htid, fc, lv) = guard.store.get_player(uid).map_or_else(
                    || ("ChuaCong".to_string(), 1i32, 1_000u64, 1i32),
                    |p| (p.uname.clone(), p.utid.max(1) as i32, p.fc, p.level.max(1) as i32),
                );
                let time_cfg = Value::map([
                    ("period_bgn_time", u64_to_amf3(now_ts.saturating_sub(86_400))),
                    ("attack_end_time", u64_to_amf3(now_ts + 5 * 86_400)),
                    ("reward_end_time", u64_to_amf3(now_ts + 6 * 86_400)),
                    ("period_end_time", u64_to_amf3(now_ts + 7 * 86_400)),
                ]);
                Self::ok_reply(req, session, Value::map([
                    ("ret", Value::String("ok".into())), ("uname", Value::String(uname)),
                    ("htid", Value::Int(htid)), ("fight_force", u64_to_amf3(fc)),
                    ("no_reward_num", Value::Int(0)), ("rank", Value::Int(0)),
                    ("top_rank", Value::Int(0)), ("reward_num", Value::Int(0)),
                    ("buy_num", Value::Int(0)), ("point", Value::Int(0)),
                    ("team_title", Value::Int(1)), ("today_level", Value::Int(lv)),
                    ("reward_info", Value::empty_array()),
                    ("myTeamInfo", Value::map([("ret", Value::String("no".into()))])),
                    ("time_config", time_cfg),
                ]), now_i64)
            }

            "guild.getGuildList" | "guild.getGuildListByName" => {
                let offset = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as usize;
                let limit = req.args.get(1).and_then(Value::as_i64).unwrap_or(10).max(1) as usize;
                let query = (norm_world_method == "guild.getGuildListByName")
                    .then(|| req.args.get(2).and_then(Value::as_str).unwrap_or(""));
                let dto = guard.gameplay.cross_guild.get_guild_list(uid, offset, limit, query, &guard.gameplay.players);
                Self::ok_reply(req, session, dto_to_amf3(&dto, true), now_i64)
            }

            "top.get" => {
                let tab = req.args.first().and_then(Value::as_str).unwrap_or("fight_force_max");
                let self_profile = guard.store.get_player(uid);
                let ret_val = self.bxh_snapshot.build_top_get_reply_with(
                    tab,
                    self_profile,
                    || guard.store.all_players(),
                );
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "top.getWorldFightForceRank" => {
                let self_profile = guard.store.get_player(uid);
                let ret_val = self.bxh_snapshot.build_world_fight_force_reply_with(
                    self_profile,
                    || guard.store.all_players(),
                );
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "top.getUserInfo" => {
                let target_uid = if req.args.len() >= 3 {
                    req.args.get(2).and_then(Value::as_i64).or_else(|| req.args.first().and_then(Value::as_i64))
                } else {
                    req.args.first().and_then(Value::as_i64)
                }
                .filter(|&n| n >= 0)
                .unwrap_or(0) as u64;
                let resolved_uid = if target_uid == 0 {
                    req.args
                        .get(1)
                        .and_then(Value::as_str)
                        .and_then(|pid_s| {
                            self.bxh_snapshot.find_uid_by_pid(pid_s).or_else(|| {
                                guard.store.all_players().find(|p| p.pid == pid_s).map(|p| p.uid)
                            })
                        })
                        .unwrap_or(uid)
                } else {
                    target_uid
                };
                if let Some(info) = self.bxh_snapshot.get_user_info(resolved_uid) {
                    return Some(Self::ok_reply(req, session, info, now_i64));
                }
                if let Some(p) = guard.store.get_player(resolved_uid) {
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
                    return Some(Self::ok_reply(req, session, ret_val, now_i64));
                }
                Self::ok_reply(req, session, Value::empty_array(), now_i64)
            }

            "top.getWorldCopyStarRank" | "top.getWorldDotaLayerRank" => {
                let is_copy = norm_world_method == "top.getWorldCopyStarRank";
                let offset = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as usize;
                let limit = req.args.get(1).and_then(Value::as_i64).unwrap_or(100).clamp(1, 100) as usize;
                let self_profile = guard.store.get_player(uid).cloned();
                let mut rows: Vec<_> = Self::collect_all_persisted_profiles(&guard.store)
                    .into_iter()
                    .map(|p| {
                        if is_copy {
                            let (stars, chap, stage) = guard.gameplay.copy.player_copy_star_summary(p.uid, req_is_tm);
                            (p, stars, vec![("star_normal", stars), ("normal", chap), ("normal_id", stage)])
                        } else {
                            let layer = if req_is_tm {
                                guard.gameplay.tm_dota_tower.max_normal_layer(p.uid)
                            } else {
                                guard.gameplay.dota_tower.max_normal_layer(p.uid)
                            };
                            (p, layer, vec![("normal_layer", layer), ("max_layer", layer)])
                        }
                    })
                    .collect();
                rows.sort_by(|a, b| b.1.cmp(&a.1).then_with(|| b.0.fc.cmp(&a.0.fc)).then_with(|| b.0.level.cmp(&a.0.level)));
                let mut rank_obj = BTreeMap::new();
                let mut self_entry = None;
                for (idx, (p, _, fields)) in rows.into_iter().enumerate() {
                    let r = (idx + 1) as u32;
                    let mut entry = build_self_rank_entry(&p, Some(r));
                    if let PlayerJson::Object(ref mut m) = entry {
                        for (k, v) in fields {
                            m.insert(k.to_string(), PlayerJson::from(v));
                        }
                    }
                    if p.uid == uid { self_entry = Some(entry.clone()); }
                    if idx >= offset && rank_obj.len() < limit { rank_obj.insert(r.to_string(), entry); }
                }
                let self_json = self_entry.unwrap_or_else(|| {
                    self_profile.as_ref().map(|p| build_self_rank_entry(p, Some(1))).unwrap_or_else(PlayerJson::empty_object)
                });
                let out = BTreeMap::from([("rank".to_string(), PlayerJson::Object(rank_obj)), ("self".to_string(), self_json)]);
                Self::ok_reply(req, session, player_json_to_amf3(&PlayerJson::Object(out)), now_i64)
            }

            "top.getTMCrossGuildFightForceRank" => {
                let offset = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as usize;
                let limit = req.args.get(1).and_then(Value::as_i64).unwrap_or(20).clamp(1, 100) as usize;
                let self_profile = guard.store.get_player(uid).cloned();
                let local_profiles = Self::collect_all_persisted_profiles(&guard.store);

                let mut by_guild: BTreeMap<u64, (String, u32, u64, u32, u32)> = BTreeMap::new();
                for p in &local_profiles {
                    let (gid, gname, lv, icon, sid) =
                        if let Some(cg) = guard.gameplay.cross_guild.get_guild_for_player(p.uid) {
                            (cg.guild_id, cg.guild_name.clone(), cg.guild_level, cg.guild_icon, cg.leader_serverid)
                        } else {
                            let gid = if p.cross_guild_id > 0 {
                                p.cross_guild_id
                            } else if p.guild_id > 0 {
                                p.guild_id
                            } else {
                                10_000 + (p.uid % 10_000)
                            };
                            (gid, format!("Quân Đoàn {}", p.uname), 5u32, 1u32, p.server_id)
                        };
                    let entry = by_guild.entry(gid).or_insert_with(|| (gname, lv, 0u64, sid, icon));
                    entry.2 = entry.2.saturating_add(p.fc);
                }
                if by_guild.is_empty() {
                    let sid = self_profile.as_ref().map_or(2_900_161, |p| p.server_id);
                    by_guild.insert(10_001, ("Quân Đoàn Thời Không".to_string(), 5, 500_000, sid, 1));
                }

                let mut guild_rows: Vec<(u64, String, u32, u64, u32, u32)> = by_guild
                    .into_iter()
                    .map(|(gid, (name, lv, fc, sid, icon))| (gid, name, lv, fc, sid, icon))
                    .collect();
                guild_rows.sort_by(|a, b| b.3.cmp(&a.3).then_with(|| a.0.cmp(&b.0)));

                let my_gid = self_profile.as_ref().map_or(0, |p| {
                    guard.gameplay.cross_guild.get_guild_for_player(p.uid).map(|g| g.guild_id).unwrap_or_else(|| {
                        if p.cross_guild_id > 0 {
                            p.cross_guild_id
                        } else if p.guild_id > 0 {
                            p.guild_id
                        } else {
                            10_000 + (p.uid % 10_000)
                        }
                    })
                });

                let build_guild_row = |rank_num: u32, gid: u64, name: &str, lv: u32, fc: u64, sid: u32, icon: u32| -> PlayerJson {
                    let mut m = BTreeMap::new();
                    m.insert("rank".to_string(), PlayerJson::from(rank_num));
                    m.insert("guild_id".to_string(), PlayerJson::from(gid));
                    m.insert("cross_guild_id".to_string(), PlayerJson::from(gid));
                    m.insert("guild_name".to_string(), PlayerJson::from(name.to_string()));
                    m.insert("guild_level".to_string(), PlayerJson::from(lv));
                    m.insert("guild_fight_force".to_string(), PlayerJson::from(fc));
                    m.insert("fight_force".to_string(), PlayerJson::from(fc));
                    m.insert("guild_icon".to_string(), PlayerJson::from(icon.max(1)));
                    m.insert("server_id".to_string(), PlayerJson::from(sid));
                    m.insert("guild_sid".to_string(), PlayerJson::from(sid));
                    m.insert("uid".to_string(), PlayerJson::from(gid));
                    m.insert("uname".to_string(), PlayerJson::from(name.to_string()));
                    m.insert("level".to_string(), PlayerJson::from(lv));
                    m.insert("utid".to_string(), PlayerJson::from(1u32));
                    m.insert("htid".to_string(), PlayerJson::from(1u32));
                    m.insert("quality".to_string(), PlayerJson::from(5u32));
                    m.insert("dress_id".to_string(), PlayerJson::from(1u32));
                    m.insert("avatar_id".to_string(), PlayerJson::from(0u32));
                    m.insert("title_id".to_string(), PlayerJson::from(0u32));
                    m.insert("praised_num".to_string(), PlayerJson::from(0u32));
                    PlayerJson::Object(m)
                };

                let mut rank_obj = BTreeMap::new();
                let mut self_entry: Option<PlayerJson> = None;
                for (idx, (gid, name, lv, fc, sid, icon)) in guild_rows.into_iter().enumerate() {
                    let r = (idx + 1) as u32;
                    let row = build_guild_row(r, gid, &name, lv, fc, sid, icon);
                    if gid == my_gid {
                        self_entry = Some(row.clone());
                    }
                    if idx >= offset && rank_obj.len() < limit {
                        rank_obj.insert(r.to_string(), row);
                    }
                }
                let self_json = self_entry.unwrap_or_else(|| {
                    let sid = self_profile.as_ref().map_or(2_900_161, |p| p.server_id);
                    let fc = self_profile.as_ref().map_or(0, |p| p.fc);
                    let gname = self_profile.as_ref().map_or_else(String::new, |p| format!("Quân Đoàn {}", p.uname));
                    build_guild_row(0, my_gid, &gname, 1, fc, sid, 1)
                });
                let mut out = BTreeMap::new();
                out.insert("rank".to_string(), PlayerJson::Object(rank_obj));
                out.insert("self".to_string(), self_json);
                Self::ok_reply(req, session, player_json_to_amf3(&PlayerJson::Object(out)), now_i64)
            }

            "top.getFormation" | "top.getFullPlatFormation" | "top.getWorldFormation" => {
                let mut resolved_uid: Option<u64> =
                    req.args.get(2).and_then(Value::as_i64).filter(|&n| n > 0).map(|n| n as u64);
                let mut resolved_pid: Option<String> = None;
                if let Some(a1) = req.args.get(1) {
                    if let Some(s) = a1.as_str() {
                        resolved_pid = Some(s.to_string());
                    } else if let Some(n) = a1.as_i64().filter(|&n| n > 0) {
                        resolved_uid.get_or_insert(n as u64);
                    }
                }
                if resolved_uid.is_none() {
                    if let Some(a0) = req.args.first().and_then(Value::as_i64).filter(|&n| n > 0) {
                        if req.args.len() == 1 {
                            resolved_uid = Some(a0 as u64);
                        }
                    }
                }

                let target_sid = req.args.first().and_then(Value::as_i64).and_then(|n| u32::try_from(n).ok());
                let matched_local = resolved_uid
                    .and_then(|id| guard.store.get_player(id))
                    .or_else(|| {
                        resolved_pid.as_ref().and_then(|pid| {
                            guard
                                .store
                                .all_players()
                                .find(|p| p.pid == *pid && target_sid.is_none_or(|s| p.server_id == s))
                                .or_else(|| guard.store.all_players().find(|p| p.pid == *pid))
                        })
                    });

                if let Some(prof) = matched_local {
                    let ret_val = player_json_to_amf3(&prof.to_vnsg2_other_position_info());
                    return Some(Self::ok_reply(req, session, ret_val, now_i64));
                }

                let snap_uid = resolved_uid.or_else(|| {
                    resolved_pid.as_deref().and_then(|pid| self.bxh_snapshot.find_uid_by_pid(pid))
                });
                if let Some(suid) = snap_uid {
                    if let Some(snap_form) = self.bxh_snapshot.get_other_formation(suid) {
                        return Some(Self::ok_reply(req, session, snap_form, now_i64));
                    }
                }

                let parsed_guard_uid = resolved_uid.or_else(|| {
                    resolved_pid.as_deref().and_then(|s| s.strip_prefix("pid_").unwrap_or(s).parse::<u64>().ok())
                });
                if let Some(guard_dto) = parsed_guard_uid
                    .and_then(|id| guard.gameplay.arena.build_other_formation_dto(id, req_is_tm))
                    .or_else(|| guard.gameplay.arena.build_other_formation_dto(1, req_is_tm))
                {
                    return Some(Self::ok_reply(req, session, dto_to_amf3(&guard_dto, true), now_i64));
                }
                let fallback_val = guard
                    .store
                    .get_main_player(uid)
                    .map(|p| player_json_to_amf3(&p.to_vnsg2_other_position_info()))
                    .unwrap_or_else(Value::empty_array);
                Self::ok_reply(req, session, fallback_val, now_i64)
            }

            "top.getGuildPresidentInfo" | "top.getCrossGuildPresidentInfo" => {
                let target_gid = req
                    .args
                    .get(1)
                    .or_else(|| req.args.first())
                    .and_then(Value::as_i64)
                    .filter(|&n| n >= 0)
                    .unwrap_or(0) as u64;
                let local_profiles = Self::collect_all_persisted_profiles(&guard.store);
                let cg_opt = guard.gameplay.cross_guild.all_guilds().get(&target_gid);
                let leader_profile = cg_opt
                    .and_then(|cg| guard.store.get_player(cg.leader_uid).cloned())
                    .or_else(|| {
                        if cg_opt.is_some() {
                            None
                        } else {
                            local_profiles
                                .iter()
                                .find(|p| {
                                    let gid = if p.cross_guild_id > 0 {
                                        p.cross_guild_id
                                    } else if p.guild_id > 0 {
                                        p.guild_id
                                    } else {
                                        10_000 + (p.uid % 10_000)
                                    };
                                    target_gid > 0 && gid == target_gid
                                })
                                .cloned()
                        }
                    });

                let (leader_uid_resolved, entry_opt): (u64, Option<PlayerJson>) =
                    if let Some(p) = leader_profile {
                        let mut entry = build_self_rank_entry(&p, Some(1));
                        if let PlayerJson::Object(ref mut m) = entry {
                            m.insert("fight_force_max".to_string(), PlayerJson::from(p.fight_force_max.max(p.fc)));
                        }
                        (p.uid, Some(entry))
                    } else if let Some(cg) = cg_opt {
                        let ff = cg.members.get(&cg.leader_uid).map_or(500_000, |m| m.fight_force);
                        let mut m = BTreeMap::new();
                        m.insert("rank".to_string(), PlayerJson::from(1u32));
                        m.insert("uid".to_string(), PlayerJson::from(cg.leader_uid));
                        m.insert("pid".to_string(), PlayerJson::from(cg.leader_pid.clone()));
                        m.insert("server_id".to_string(), PlayerJson::from(cg.leader_serverid));
                        m.insert("uname".to_string(), PlayerJson::from(cg.leader_name.clone()));
                        m.insert("utid".to_string(), PlayerJson::from(cg.leader_utid.max(1)));
                        m.insert("htid".to_string(), PlayerJson::from(cg.leader_utid.max(1)));
                        m.insert("level".to_string(), PlayerJson::from(cg.leader_level.max(1)));
                        m.insert("vip".to_string(), PlayerJson::from(0u32));
                        m.insert("fight_force".to_string(), PlayerJson::from(ff));
                        m.insert("fight_force_max".to_string(), PlayerJson::from(ff));
                        m.insert("quality".to_string(), PlayerJson::from(5u32));
                        m.insert("dress_id".to_string(), PlayerJson::from(1u32));
                        m.insert("avatar_id".to_string(), PlayerJson::from(0u32));
                        m.insert("title_id".to_string(), PlayerJson::from(0u32));
                        m.insert("praised_num".to_string(), PlayerJson::from(0u32));
                        m.insert("guild_id".to_string(), PlayerJson::from(cg.guild_id));
                        m.insert("cross_guild_id".to_string(), PlayerJson::from(cg.guild_id));
                        m.insert("guild_name".to_string(), PlayerJson::from(cg.guild_name.clone()));
                        (cg.leader_uid, Some(PlayerJson::Object(m)))
                    } else if let Some(p) = guard.store.get_player(uid).cloned() {
                        let mut entry = build_self_rank_entry(&p, Some(1));
                        if let PlayerJson::Object(ref mut m) = entry {
                            m.insert("fight_force_max".to_string(), PlayerJson::from(p.fight_force_max.max(p.fc)));
                        }
                        (p.uid, Some(entry))
                    } else {
                        (0, None)
                    };

                if let Some(entry) = entry_opt {
                    let payload = if norm_world_method == "top.getGuildPresidentInfo" {
                        // `RanklistProxy.lua:1079-1081` & `860-862` (`onSendGetGuildLeaderInfo`)
                        // iterate `for uid, tab in pairs(ret) do data = tab end`!
                        let mut outer = BTreeMap::new();
                        outer.insert(leader_uid_resolved.to_string(), entry);
                        player_json_to_amf3(&PlayerJson::Object(outer))
                    } else {
                        // `SuperMapProxy.lua:66-70` & `onSendGetPassGuildLeaderInfo` expect flat user map
                        player_json_to_amf3(&entry)
                    };
                    return Some(Self::ok_reply(req, session, payload, now_i64));
                }
                Self::ok_reply(req, session, Value::empty_array(), now_i64)
            }

            "envelopRain.receiveGold" => {
                if let Err(e) = guard.store.mutate_player(uid, now_ts, |p| {
                    p.grant_currency(gserver_player::CurrencyType::Gold, 188, now_ts);
                    Ok(())
                }) {
                    let code = e.wire_error_code().map(ToOwned::to_owned).unwrap_or_else(|| e.to_string());
                    return Some(Self::err_reply(req, &code, now_i64));
                }
                if let Some(gp) = guard.gameplay.players_map_mut(ctx.is_tm_realm).get_mut(&uid) {
                    gp.gold = gp.gold.saturating_add(188);
                }
                Self::ok_reply(req, session, Value::Int(188), now_i64)
            }

            "worldteam.getWorldTeamInfo" => {
                let (uname, htid, fc, lv) = guard.store.get_player(uid).map_or_else(
                    || ("ChuaCong".to_string(), 1i32, 1_000u64, 1i32),
                    |p| (p.uname.clone(), p.utid.max(1) as i32, p.fc, p.level.max(1) as i32),
                );
                let time_cfg = Value::map([
                    ("period_bgn_time", u64_to_amf3(now_ts.saturating_sub(86_400))),
                    ("attack_bgn_time", u64_to_amf3(now_ts.saturating_sub(3_600))),
                    ("attack_end_time", u64_to_amf3(now_ts + 5 * 86_400)),
                    ("reward_end_time", u64_to_amf3(now_ts + 6 * 86_400)),
                    ("period_end_time", u64_to_amf3(now_ts + 7 * 86_400)),
                ]);
                Self::ok_reply(
                    req,
                    session,
                    Value::map([
                        ("ret", Value::String("ok".into())),
                        ("uname", Value::String(uname)),
                        ("htid", Value::Int(htid)),
                        ("fight_force", u64_to_amf3(fc)),
                        ("buy_num", Value::Int(0)),
                        ("gift", Value::empty_array()),
                        ("invite_time", Value::Int(0)),
                        ("point", Value::Int(0)),
                        ("reward_info", Value::empty_array()),
                        ("reward_num", Value::Int(0)),
                        ("no_reward_num", Value::Int(0)),
                        ("team_title", Value::Int(1)),
                        ("today_level", Value::Int(lv)),
                        ("top_rank", Value::Int(0)),
                        ("rank", Value::Int(0)),
                        ("myTeamInfo", Value::map([("ret", Value::String("no".into())), ("team_info", Value::empty_array())])),
                        ("time_config", time_cfg),
                    ]),
                    now_i64,
                )
            }

            "unify.getBaseInfo" | "unify.getInfo" => {
                let fc = guard.store.get_player(uid).map_or(100_000u64, |p| p.fc);
                let score_pair = vmap! { "1" => 0, "2" => 0 };
                let ret_val = vmap! {
                    "ret" => "ok",
                    "country_id" => 1,
                    "country_rank" => 1,
                    "total_rank" => 1,
                    "total_score" => 0,
                    "battle_score" => 0,
                    "occupy_score" => 0,
                    "power" => 100,
                    "fight_force" => u64_to_amf3(fc),
                    "unify_food" => 10,
                    "unify_food_time" => u64_to_amf3(now_ts),
                    "unify_decree" => 10,
                    "unify_decree_time" => u64_to_amf3(now_ts),
                    "buy_unify_food_accum" => 0,
                    "buy_unify_food_fast_accum" => 0,
                    "buy_unify_decree_accum" => 0,
                    "buy_unify_decree_fast_accum" => 0,
                    "like_use_num" => 0,
                    "country_battle_occupy_score_arr" => score_pair.clone(),
                    "country_total_score_arr" => score_pair.clone(),
                    "va_buff_score" => score_pair,
                    "va_buff_attack" => vmap! { "1" => Value::empty_array(), "2" => Value::empty_array() },
                    "va_buff_attack_user" => Value::empty_array(),
                    "va_map" => Value::empty_array(),
                    "va_safe_map" => Value::empty_array(),
                };
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "unify.getCountryInfo" => {
                let fc = guard.store.get_player(uid).map_or(100_000u64, |p| p.fc);
                let ret_val = vmap! {
                    "1" => vmap! { "fight_force" => u64_to_amf3(fc) },
                    "2" => vmap! { "fight_force" => u64_to_amf3(fc) },
                };
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "countryWar.getInfo" => {
                let (pid_s, uname_s, sid_i32) = guard.store.get_player(uid).map_or_else(
                    || ("0".to_string(), "ChuaCong".to_string(), 2_900_161i32),
                    |p| (p.pid.clone(), p.uname.clone(), p.server_id as i32),
                );
                // Populate dense city slots 1..=60: only city 1 (starter capital) belongs to
                // `country_id = 1` so `getMyNationalPowerNum`/`getMyNationalMinuteReward` only index
                // `getDbCityData()[1]`, while every `getCityInfoByCityId(id)` returns a valid entry!
                let all_city: Vec<Value> = (1..=60i32)
                    .map(|cid| {
                        let ctry = if cid == 1 { 1 } else { ((cid - 2) % 3) + 2 };
                        vmap! {
                            "city_id" => cid,
                            "country_id" => ctry,
                            "battling" => 0,
                            "can_declare" => if cid == 1 { 0 } else { 1 },
                            "can_defend" => if cid == 1 { 1 } else { 0 },
                            "declaring" => 0,
                            "defending" => 0,
                            "enemy" => if cid == 1 { 0 } else { 1 },
                            "declare_member_num" => 0,
                            "defend_member_num" => 0,
                        }
                    })
                    .collect();
                let ret_val = vmap! {
                    "user" => vmap! {
                        "country_id" => 1,
                        "city_id" => 1,
                        "score_rank" => 1,
                        "leader_pid" => pid_s.as_str(),
                        "leader_name" => uname_s.as_str(),
                        "leader_server_id" => sid_i32,
                    },
                    "allCity" => Value::dense_array(all_city),
                };
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "crossGuildCopy.getInfo" => {
                let ret_val = vmap! {
                    "canChallenge" => false,
                    "canReceiveCityId" => 0,
                    "receivedCityId" => Value::empty_array(),
                    "energy" => 100,
                    "Power" => 100,
                    "deadNum" => 0,
                    "Uid" => u64_to_amf3(uid),
                };
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "crossGuildCopy.userEnter"
            | "fodderBattle.userEnter"
            | "crossGuildWarDev.userEnter"
            | "crossCrazyWar.userEnter" => {
                let (uname_s, utid_i, lv_i, vip_i, fc_u, sid_i, dress_i, avatar_i, gid_u) =
                    guard.store.get_player(uid).map_or_else(
                        || ("ChuaCong".to_string(), 1i32, 1i32, 0i32, 100_000u64, 2_900_161i32, 1i32, 0i32, 0u64),
                        |p| {
                            let cg_id = guard
                                .gameplay
                                .cross_guild
                                .get_guild_for_player(uid)
                                .map_or(p.cross_guild_id.max(p.guild_id), |g| g.guild_id);
                            (
                                p.uname.clone(),
                                p.utid.max(1) as i32,
                                p.level.max(1) as i32,
                                p.vip as i32,
                                p.fc,
                                p.server_id as i32,
                                p.dress_id.max(1) as i32,
                                p.avatar_id as i32,
                                cg_id,
                            )
                        },
                    );
                let self_info = vmap! {
                    "BaseUserInfo" => vmap! {
                        "Uid" => u64_to_amf3(uid),
                        "Uname" => uname_s.as_str(),
                        "Utid" => utid_i,
                        "Level" => lv_i,
                        "Vip" => vip_i,
                        "FightForce" => u64_to_amf3(fc_u),
                        "ServerId" => sid_i,
                        "DressId" => dress_i,
                        "AvatarId" => avatar_i,
                        "GuildId" => u64_to_amf3(gid_u),
                    },
                    "BaseUserWarInfo" => vmap! { "Pos" => 1, "State" => 0, "Energy" => 100, "Power" => 100, "Points" => 0 },
                    "FreeReviveNum" => 0,
                    "ReviveReduction" => 0,
                };
                let ret_val = vmap! {
                    "err" => 0,
                    "ret" => "ok",
                    "BattleField" => vmap! { "MapId" => 1, "Phase" => 1 },
                    "SelfUserInfo" => self_info,
                    "UserList" => Value::empty_array(),
                    "BuildList" => Value::empty_array(),
                    "JoinGuildInfo" => Value::empty_array(),
                };
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "imperialcity.getImperialCityHost"
            | "imperialcity.getEnterInfo"
            | "crossGuildWar.getHostInfo"
            | "fodderBattle.getHostInfo"
            | "crossGuildWarDev.getHostInfo"
            | "crossCrazyWar.getHostInfo"
            | "firstRide.getHost" => {
                let is_super_map = !matches!(
                    norm_world_method,
                    "imperialcity.getImperialCityHost" | "imperialcity.getEnterInfo"
                );
                let pid_for_grant = session
                    .authenticated_pid
                    .clone()
                    .or_else(|| guard.store.get_player(uid).map(|p| p.pid.clone()))
                    .unwrap_or_default();
                guard.secondary_grants.retain(|g| now_ts <= g.expires_at);
                if !pid_for_grant.is_empty() {
                    guard.secondary_grants.push(SecondaryGatewayGrant {
                        uid,
                        pid: pid_for_grant,
                        is_super_map,
                        token: session.session_token.clone(),
                        expires_at: now_ts.saturating_add(60),
                    });
                }
                let host = if self.config.public_host.is_empty() {
                    "127.0.0.1"
                } else {
                    self.config.public_host.as_str()
                };
                let dto = TownRoomManager::imperial_city_host_dto(
                    host,
                    self.tcp_port(),
                    &session.session_token,
                );
                Self::ok_reply(req, session, dto_to_amf3(&dto, true), now_i64)
            }

            "top.getSelf" => {
                let tab = req.args.first().and_then(Value::as_str).unwrap_or("fight_force_max");
                let self_profile = guard.store.get_player(uid);
                let ret_val = self.bxh_snapshot.build_top_self_reply_with(
                    tab,
                    self_profile,
                    || guard.store.all_players(),
                );
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            _ => return None,
        };

        Some(handled)
    }
}
