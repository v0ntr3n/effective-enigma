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
        "top.getGuildPresidentInfo" | "top.getCrossGuildPresidentInfo" => {
            let target_gid = req
                .args
                .get(1)
                .or_else(|| req.args.first())
                .and_then(Value::as_i64)
                .filter(|&n| n >= 0)
                .unwrap_or(0) as u64;
            let flat = norm_world_method != "top.getGuildPresidentInfo";
            if target_gid > 0 {
                if let Some(pres) = env.bxh_snapshot.get_guild_president(target_gid, flat) {
                    return Some(ok_reply(req, env.session_token, pres, now_i64));
                }
            }
            let local_profiles = collect_all_persisted_profiles(env.store);
            let cg_opt = env.gameplay.cross_guild.all_guilds().get(&target_gid);
            let leader_profile = cg_opt
                .and_then(|cg| env.store.get_player(cg.leader_uid).cloned())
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
                        m.insert(
                            "fight_force_max".to_string(),
                            PlayerJson::from(p.fight_force_max.max(p.fc)),
                        );
                    }
                    (p.uid, Some(entry))
                } else if let Some(cg) = cg_opt {
                    let ff = cg
                        .members
                        .get(&cg.leader_uid)
                        .map_or(500_000, |m| m.fight_force);
                    let mut m = BTreeMap::new();
                    m.insert("rank".to_string(), PlayerJson::from(1u32));
                    m.insert("uid".to_string(), PlayerJson::from(cg.leader_uid));
                    m.insert("pid".to_string(), PlayerJson::from(cg.leader_pid.clone()));
                    m.insert(
                        "server_id".to_string(),
                        PlayerJson::from(cg.leader_serverid),
                    );
                    m.insert(
                        "uname".to_string(),
                        PlayerJson::from(cg.leader_name.clone()),
                    );
                    m.insert("utid".to_string(), PlayerJson::from(cg.leader_utid.max(1)));
                    m.insert("htid".to_string(), PlayerJson::from(cg.leader_utid.max(1)));
                    m.insert(
                        "level".to_string(),
                        PlayerJson::from(cg.leader_level.max(1)),
                    );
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
                    m.insert(
                        "guild_name".to_string(),
                        PlayerJson::from(cg.guild_name.clone()),
                    );
                    (cg.leader_uid, Some(PlayerJson::Object(m)))
                } else if let Some(p) = env.store.get_player(uid).cloned() {
                    let mut entry = build_self_rank_entry(&p, Some(1));
                    if let PlayerJson::Object(ref mut m) = entry {
                        m.insert(
                            "fight_force_max".to_string(),
                            PlayerJson::from(p.fight_force_max.max(p.fc)),
                        );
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
                return Some(ok_reply(req, env.session_token, payload, now_i64));
            }
            ok_reply(req, env.session_token, Value::empty_array(), now_i64)
        }

        "envelopRain.receiveGold" => {
            if let Err(e) = env.store.mutate_player(uid, now_ts, |p| {
                p.grant_currency(gserver_player::CurrencyType::Gold, 188, now_ts);
                Ok(())
            }) {
                let code = e
                    .wire_error_code()
                    .map(ToOwned::to_owned)
                    .unwrap_or_else(|| e.to_string());
                return Some(err_reply(req, &code, now_i64));
            }
            if let Some(gp) = env.gameplay.players_map_mut(env.is_tm_realm).get_mut(&uid) {
                gp.gold = gp.gold.saturating_add(188);
            }
            ok_reply(req, env.session_token, Value::Int(188), now_i64)
        }

        "worldteam.getWorldTeamInfo" => {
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
                ("attack_bgn_time", u64_to_amf3(now_ts.saturating_sub(3_600))),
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
                    (
                        "myTeamInfo",
                        Value::map([
                            ("ret", Value::String("no".into())),
                            ("team_info", Value::empty_array()),
                        ]),
                    ),
                    ("time_config", time_cfg),
                ]),
                now_i64,
            )
        }

        "unify.getBaseInfo" | "unify.getInfo" => {
            let (fc, st) = env.store.get_player(uid).map_or_else(
                || (100_000u64, BTreeMap::new()),
                |p| {
                    let m = p
                        .event_state
                        .get("unify_world")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    (p.fc, m)
                },
            );
            let get_i = |k: &str, def: i32| {
                st.get(k)
                    .and_then(PlayerJson::as_u64)
                    .map_or(def, |v| v as i32)
            };
            let battle_score = get_i("battle_score", 0);
            let occupy_score = get_i("occupy_score", 0);
            let total_score = battle_score.saturating_add(occupy_score);
            let mut va_map = st
                .get("va_map")
                .and_then(PlayerJson::as_object)
                .cloned()
                .unwrap_or_default();
            // `UnifyWorldData:mapping` expects 1-based numeric keys ("1".."12") per UNIFY_WORLD_CITY_MAPPING.
            va_map.retain(|_, v| {
                v.as_object()
                    .is_some_and(|o| !o.is_empty() && o.keys().all(|k| k.parse::<u32>().is_ok()))
            });
            for cid in 1..=30u32 {
                va_map.entry(cid.to_string()).or_insert_with(|| {
                    PlayerJson::Object(BTreeMap::from([("1".into(), PlayerJson::from(1u32))]))
                });
            }
            let score_pair = vmap! { "1" => total_score, "2" => 0 };
            let ret_val = vmap! {
                "ret" => "ok",
                "country_id" => 1,
                "country_rank" => 1,
                "total_rank" => 1,
                "total_score" => total_score,
                "battle_score" => battle_score,
                "occupy_score" => occupy_score,
                "power" => get_i("power", 100),
                "fight_force" => u64_to_amf3(fc),
                "unify_food" => get_i("unify_food", 10),
                "unify_food_time" => u64_to_amf3(now_ts),
                "unify_decree" => get_i("unify_decree", 10),
                "unify_decree_time" => u64_to_amf3(now_ts),
                "buy_unify_food_accum" => get_i("buy_unify_food_accum", 0),
                "buy_unify_food_fast_accum" => 0,
                "buy_unify_decree_accum" => get_i("buy_unify_decree_accum", 0),
                "buy_unify_decree_fast_accum" => 0,
                "like_use_num" => get_i("like_use_num", 0),
                "country_battle_occupy_score_arr" => score_pair.clone(),
                "country_total_score_arr" => score_pair.clone(),
                "va_buff_score" => score_pair,
                "va_buff_attack" => vmap! { "1" => Value::empty_array(), "2" => Value::empty_array() },
                "va_buff_attack_user" => Value::empty_array(),
                "va_map" => player_json_to_amf3(&PlayerJson::Object(va_map)),
                "va_safe_map" => Value::empty_array(),
            };
            ok_reply(req, env.session_token, ret_val, now_i64)
        }

        "unify.attack" => {
            let city_id = req
                .args
                .first()
                .and_then(Value::as_i64)
                .filter(|&n| n > 0)
                .unwrap_or(1) as u32;
            let (cur_power, cur_decree) = env.store.get_player(uid).map_or((100u32, 10u32), |p| {
                let m = p
                    .event_state
                    .get("unify_world")
                    .and_then(PlayerJson::as_object);
                let pw = m
                    .and_then(|s| s.get("power"))
                    .and_then(PlayerJson::as_u64)
                    .map_or(100, |v| v as u32);
                let dc = m
                    .and_then(|s| s.get("unify_decree"))
                    .and_then(PlayerJson::as_u64)
                    .map_or(10, |v| v as u32);
                (pw, dc)
            });
            if cur_power == 0 {
                return Some(ok_reply(
                    req,
                    env.session_token,
                    vmap! { "ret" => "low_power" },
                    now_i64,
                ));
            }
            if cur_decree == 0 {
                return Some(ok_reply(
                    req,
                    env.session_token,
                    vmap! { "ret" => "no_decree" },
                    now_i64,
                ));
            }
            let btl_opt = {
                let mut rpc_ctx = crate::rpc_ctx::RpcCtx {
                    store: env.store,
                    gameplay: env.gameplay,
                    data_store: env.data_store,
                    uid,
                    is_tm: env.is_tm_realm,
                    now_ts,
                    now_i64,
                };
                crate::player_rpcs::pvp::run_tivo_battle_with_opponent(
                    &mut rpc_ctx,
                    0,
                    710_000 + (city_id % 100),
                    "Thủ Thành Quân",
                    None,
                    90,
                    200_000,
                    1,
                )
            };
            let Some(btl) = btl_opt else {
                return Some(err_reply(req, "player_not_found", now_i64));
            };
            let new_power = if btl.is_win {
                cur_power.saturating_sub(10).max(10)
            } else {
                0
            };
            let new_decree = cur_decree.saturating_sub(1);
            let _ = env.store.mutate_player_in_place(uid, now_ts, |p| {
                let mut st = p
                    .event_state
                    .get("unify_world")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                st.insert("power".into(), PlayerJson::from(new_power));
                st.insert("unify_decree".into(), PlayerJson::from(new_decree));
                if btl.is_win {
                    let bs = st
                        .get("battle_score")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0)
                        .saturating_add(100);
                    st.insert("battle_score".into(), PlayerJson::from(bs));
                    let mut va_map = st
                        .get("va_map")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    va_map.insert(
                        city_id.to_string(),
                        PlayerJson::Object(BTreeMap::from([
                            ("1".into(), PlayerJson::from(0u32)),
                            ("2".into(), PlayerJson::from(p.server_id)),
                            ("3".into(), PlayerJson::from(p.pid.clone())),
                            ("4".into(), PlayerJson::from(1u32)),
                            ("5".into(), PlayerJson::from(p.fc)),
                            ("6".into(), PlayerJson::from(now_ts)),
                            ("7".into(), PlayerJson::from(new_power)),
                            ("8".into(), PlayerJson::from(p.uname.clone())),
                            ("9".into(), PlayerJson::from(p.level)),
                            ("10".into(), PlayerJson::from(p.utid.max(1))),
                            ("11".into(), PlayerJson::from(p.dress_id.max(1))),
                            ("12".into(), PlayerJson::from(p.avatar_id)),
                        ])),
                    );
                    st.insert("va_map".into(), PlayerJson::Object(va_map));
                }
                p.event_state
                    .insert("unify_world".into(), PlayerJson::Object(st));
            });
            ok_reply(
                req,
                env.session_token,
                vmap! {
                    "ret" => "ok",
                    "result" => i32::from(btl.is_win),
                    "power" => new_power as i32,
                    "time" => u64_to_amf3(now_ts),
                    "brid" => u64_to_amf3(btl.brid),
                    "appraisal" => btl.appraisal.as_str(),
                    "battleRecord" => btl.fight_amf.clone(),
                    "fightStr" => btl.fight_amf,
                },
                now_i64,
            )
        }

        "unify.getCountryInfo" => {
            let fc = env.store.get_player(uid).map_or(100_000u64, |p| p.fc);
            let ret_val = vmap! {
                "1" => vmap! { "fight_force" => u64_to_amf3(fc) },
                "2" => vmap! { "fight_force" => u64_to_amf3(fc) },
            };
            ok_reply(req, env.session_token, ret_val, now_i64)
        }

        "countryWar.getInfo" => {
            let (pid_s, uname_s, sid_i32) = env.store.get_player(uid).map_or_else(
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
            ok_reply(req, env.session_token, ret_val, now_i64)
        }

        "crossGuildCopy.getInfo" => {
            let ret_val = vmap! {
                "canChallenge" => true,
                "canReceiveCityId" => 0,
                "receivedCityId" => Value::empty_array(),
                "energy" => 100,
                "Power" => 100,
                "deadNum" => 0,
                "Uid" => u64_to_amf3(uid),
            };
            ok_reply(req, env.session_token, ret_val, now_i64)
        }

        "crossGuildCopy.userEnter"
        | "fodderBattle.userEnter"
        | "crossGuildWarDev.userEnter"
        | "crossCrazyWar.userEnter" => {
            let (uname_s, utid_i, lv_i, vip_i, fc_u, sid_i, dress_i, avatar_i, gid_u) =
                env.store.get_player(uid).map_or_else(
                    || {
                        (
                            "ChuaCong".to_string(),
                            1i32,
                            1i32,
                            0i32,
                            100_000u64,
                            2_900_161i32,
                            1i32,
                            0i32,
                            0u64,
                        )
                    },
                    |p| {
                        let cg_id = env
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
            ok_reply(req, env.session_token, ret_val, now_i64)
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
            let pid_for_grant = env
                .authenticated_pid
                .map(ToOwned::to_owned)
                .or_else(|| env.store.get_player(uid).map(|p| p.pid.clone()))
                .unwrap_or_default();
            env.secondary_grants.retain(|g| now_ts <= g.expires_at);
            if !pid_for_grant.is_empty() {
                env.secondary_grants.push(SecondaryGatewayGrant {
                    uid,
                    pid: pid_for_grant,
                    is_super_map,
                    token: env.session_token.to_string(),
                    expires_at: now_ts.saturating_add(60),
                });
            }
            let host = if env.public_host.is_empty() {
                "127.0.0.1"
            } else {
                env.public_host
            };
            let dto = TownRoomManager::imperial_city_host_dto(
                host,
                env.bound_tcp_port,
                env.session_token,
            );
            ok_reply(req, env.session_token, dto_to_amf3(&dto, true), now_i64)
        }

        "heroLegend.getInfo" => {
            let ids: Vec<Value> = (*env.store)
                .get_player(uid)
                .and_then(|p| p.raffle_state.get("hero_legend_books"))
                .and_then(PlayerJson::as_array)
                .map(|arr| {
                    arr.iter()
                        .filter_map(PlayerJson::as_u64)
                        .map(|id| Value::Int(id as i32))
                        .collect()
                })
                .unwrap_or_default();
            ok_reply(req, env.session_token, Value::dense_array(ids), now_i64)
        }
        _ => return None,
    };
    Some(handled)
}
