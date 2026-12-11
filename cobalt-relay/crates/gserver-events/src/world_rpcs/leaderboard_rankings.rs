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
        "top.getWorldCopyStarRank" | "top.getWorldDotaLayerRank" => {
            let is_copy = norm_world_method == "top.getWorldCopyStarRank";
            let offset = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as usize;
            let limit = req
                .args
                .get(1)
                .and_then(Value::as_i64)
                .unwrap_or(100)
                .clamp(1, 100) as usize;
            let self_profile = env.store.get_player(uid).cloned();
            let mut rows: Vec<_> = collect_all_persisted_profiles(env.store)
                .into_iter()
                .map(|p| {
                    if is_copy {
                        let (stars, chap, stage) =
                            env.gameplay.copy.player_copy_star_summary(p.uid, req_is_tm);
                        (
                            p,
                            stars,
                            vec![
                                ("star_normal", stars),
                                ("normal", chap),
                                ("normal_id", stage),
                            ],
                        )
                    } else {
                        let layer = if req_is_tm {
                            env.gameplay.tm_dota_tower.max_normal_layer(p.uid)
                        } else {
                            env.gameplay.dota_tower.max_normal_layer(p.uid)
                        };
                        (
                            p,
                            layer,
                            vec![("normal_layer", layer), ("max_layer", layer)],
                        )
                    }
                })
                .collect();
            rows.sort_by(|a, b| {
                b.1.cmp(&a.1)
                    .then_with(|| b.0.fc.cmp(&a.0.fc))
                    .then_with(|| b.0.level.cmp(&a.0.level))
            });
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
                if p.uid == uid {
                    self_entry = Some(entry.clone());
                }
                if idx >= offset && rank_obj.len() < limit {
                    rank_obj.insert(r.to_string(), entry);
                }
            }
            let self_json = self_entry.unwrap_or_else(|| {
                self_profile
                    .as_ref()
                    .map(|p| build_self_rank_entry(p, Some(1)))
                    .unwrap_or_else(PlayerJson::empty_object)
            });
            let out = BTreeMap::from([
                ("rank".to_string(), PlayerJson::Object(rank_obj)),
                ("self".to_string(), self_json),
            ]);
            ok_reply(
                req,
                env.session_token,
                player_json_to_amf3(&PlayerJson::Object(out)),
                now_i64,
            )
        }

        "top.getTMCrossGuildFightForceRank" => {
            let offset = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as usize;
            let limit = req
                .args
                .get(1)
                .and_then(Value::as_i64)
                .unwrap_or(20)
                .clamp(1, 100) as usize;
            let self_profile = env.store.get_player(uid).cloned();
            let local_profiles = collect_all_persisted_profiles(env.store);

            let mut by_guild: BTreeMap<u64, (String, u32, u64, u32, u32)> = BTreeMap::new();
            for p in &local_profiles {
                let (gid, gname, lv, icon, sid) =
                    if let Some(cg) = env.gameplay.cross_guild.get_guild_for_player(p.uid) {
                        (
                            cg.guild_id,
                            cg.guild_name.clone(),
                            cg.guild_level,
                            cg.guild_icon,
                            cg.leader_serverid,
                        )
                    } else {
                        let gid = if p.cross_guild_id > 0 {
                            p.cross_guild_id
                        } else if p.guild_id > 0 {
                            p.guild_id
                        } else {
                            10_000 + (p.uid % 10_000)
                        };
                        (
                            gid,
                            format!("Quân Đoàn {}", p.uname),
                            5u32,
                            1u32,
                            p.server_id,
                        )
                    };
                let entry = by_guild
                    .entry(gid)
                    .or_insert_with(|| (gname, lv, 0u64, sid, icon));
                entry.2 = entry.2.saturating_add(p.fc);
            }
            if by_guild.is_empty() {
                let sid = self_profile.as_ref().map_or(2_900_161, |p| p.server_id);
                by_guild.insert(
                    10_001,
                    ("Quân Đoàn Thời Không".to_string(), 5, 500_000, sid, 1),
                );
            }

            let mut guild_rows: Vec<(u64, String, u32, u64, u32, u32)> = by_guild
                .into_iter()
                .map(|(gid, (name, lv, fc, sid, icon))| (gid, name, lv, fc, sid, icon))
                .collect();
            guild_rows.sort_by(|a, b| b.3.cmp(&a.3).then_with(|| a.0.cmp(&b.0)));

            let my_gid = self_profile.as_ref().map_or(0, |p| {
                env.gameplay
                    .cross_guild
                    .get_guild_for_player(p.uid)
                    .map(|g| g.guild_id)
                    .unwrap_or_else(|| {
                        if p.cross_guild_id > 0 {
                            p.cross_guild_id
                        } else if p.guild_id > 0 {
                            p.guild_id
                        } else {
                            10_000 + (p.uid % 10_000)
                        }
                    })
            });

            let build_guild_row = |rank_num: u32,
                                   gid: u64,
                                   name: &str,
                                   lv: u32,
                                   fc: u64,
                                   sid: u32,
                                   icon: u32|
             -> PlayerJson {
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
                let gname = self_profile
                    .as_ref()
                    .map_or_else(String::new, |p| format!("Quân Đoàn {}", p.uname));
                build_guild_row(0, my_gid, &gname, 1, fc, sid, 1)
            });
            let mut out = BTreeMap::new();
            out.insert("rank".to_string(), PlayerJson::Object(rank_obj));
            out.insert("self".to_string(), self_json);
            ok_reply(
                req,
                env.session_token,
                player_json_to_amf3(&PlayerJson::Object(out)),
                now_i64,
            )
        }

        "top.getFormation" | "top.getFullPlatFormation" | "top.getWorldFormation" => {
            let mut resolved_uid: Option<u64> = req
                .args
                .get(2)
                .and_then(Value::as_i64)
                .filter(|&n| n > 0)
                .map(|n| n as u64);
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

            let target_sid = req
                .args
                .first()
                .and_then(Value::as_i64)
                .and_then(|n| u32::try_from(n).ok());
            let matched_local = resolved_uid
                .and_then(|id| env.store.get_player(id))
                .or_else(|| {
                    resolved_pid.as_ref().and_then(|pid| {
                        (*env.store)
                            .all_players()
                            .find(|p| p.pid == *pid && target_sid.is_none_or(|s| p.server_id == s))
                            .or_else(|| env.store.all_players().find(|p| p.pid == *pid))
                    })
                });

            if let Some(prof) = matched_local {
                let ret_val = player_json_to_amf3(&prof.to_vnsg2_other_position_info());
                return Some(ok_reply(req, env.session_token, ret_val, now_i64));
            }

            let snap = env.bxh_snapshot;
            let snap_uid = resolved_uid.or_else(|| {
                resolved_pid
                    .as_deref()
                    .and_then(|pid| snap.find_uid_by_pid(pid))
            });
            if let Some(suid) = snap_uid {
                if let Some(snap_form) = snap.get_other_formation(suid) {
                    return Some(ok_reply(req, env.session_token, snap_form, now_i64));
                }
            }

            let tivo_pid = resolved_pid
                .as_deref()
                .and_then(|s| s.trim().parse::<u64>().ok())
                .or_else(|| {
                    req.args
                        .get(1)
                        .and_then(Value::as_i64)
                        .filter(|&n| n > 0)
                        .map(|n| n as u64)
                });
            if let Some(world_form) = crate::tivo_world_snapshot::TivoWorldSnapshot::global()
                .get_world_formation(target_sid, tivo_pid, resolved_uid)
            {
                return Some(ok_reply(req, env.session_token, world_form, now_i64));
            }

            let parsed_guard_uid = resolved_uid.or_else(|| {
                resolved_pid
                    .as_deref()
                    .and_then(|s| s.strip_prefix("pid_").unwrap_or(s).parse::<u64>().ok())
            });
            if let Some(guard_dto) = parsed_guard_uid
                .and_then(|id| env.gameplay.arena.build_other_formation_dto(id, req_is_tm))
                .or_else(|| env.gameplay.arena.build_other_formation_dto(1, req_is_tm))
            {
                return Some(ok_reply(
                    req,
                    env.session_token,
                    dto_to_amf3(&guard_dto, true),
                    now_i64,
                ));
            }
            let fallback_val = (*env.store)
                .get_main_player(uid)
                .map(|p| player_json_to_amf3(&p.to_vnsg2_other_position_info()))
                .unwrap_or_else(Value::empty_array);
            ok_reply(req, env.session_token, fallback_val, now_i64)
        }
        _ => return None,
    };
    Some(handled)
}
