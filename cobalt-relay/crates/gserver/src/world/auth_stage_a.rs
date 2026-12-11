//! Stage A character creation, secondary channel login handshake & session lifecycle transitions.

use gserver_data::protagonist_by_utid;
use gserver_events::gameplay_dispatch::{collect_mapi_roles, ensure_player_loaded_in_gameplay};
use gserver_gameplay::mail::RewardEntry;
use gserver_gameplay::state_sync::{
    dto_to_amf3, dto_to_player_json, export_gameplay_engines_to_profile,
    export_raffle_state_to_profile, player_json_to_amf3, profile_to_gameplay_state_with_store,
    u64_to_amf3,
};
use gserver_gameplay::town::TownRoomManager;
use gserver_player::JsonValue as PlayerJson;
use gserver_protocol::{RpcRequest, Value};
use gserver_rpc_catalog::bootstrap::build_random_names_ret;

use super::{ConnectionSession, HandledRpc, ServerWorld, WorldInner};

impl ServerWorld {
    pub(super) fn is_stage_a_rpc(norm_world_method: &str) -> bool {
        matches!(
            norm_world_method,
            "user.getUserBeforLogin"
                | "user.getRandomName"
                | "user.createUser"
                | "user.userLogin"
                | "imperialcity.login"
                | "crossGuildWar.login"
                | "fodderBattle.login"
                | "crossGuildWarDev.login"
                | "crossCrazyWar.login"
                | "firstRide.login"
                | "user.stat"
                | "user.guideEvent"
        )
    }

    pub(super) fn handle_stage_a_rpc(
        &self,
        session: &mut ConnectionSession,
        req: &RpcRequest,
        norm_world_method: &str,
        req_is_tm: bool,
        now_ts: u64,
        now_i64: i64,
    ) -> HandledRpc {
        let mut guard = self.inner.lock();
        guard.store.set_tm_scope(false);

        match norm_world_method {
            "user.getUserBeforLogin" => {
                let Some(ref pid) = session.authenticated_pid else {
                    return Self::err_reply(req, "not_authenticated", now_i64);
                };
                if session.is_secondary_channel {
                    return Self::err_reply(req, "secondary_channel_forbidden", now_i64);
                }
                if self.config.strict_session
                    && !session.session_token.is_empty()
                    && req.token != session.session_token
                {
                    return Self::err_reply(req, "invalid_session_token", now_i64);
                }
                if req_is_tm {
                    session.is_tm = true;
                }
                let ret_val = match guard.store.get_player_for_account(pid, &session.group_id) {
                    Some(profile) => player_json_to_amf3(&profile.to_vnsg2_user_before_login()),
                    None => Value::empty_array(),
                };
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "user.getRandomName" => {
                if session.is_secondary_channel {
                    return Self::err_reply(req, "secondary_channel_forbidden", now_i64);
                }
                if self.config.strict_session
                    && !session.session_token.is_empty()
                    && req.token != session.session_token
                {
                    return Self::err_reply(req, "invalid_session_token", now_i64);
                }
                if req_is_tm {
                    session.is_tm = true;
                }
                let count = req
                    .args
                    .first()
                    .and_then(Value::as_i64)
                    .unwrap_or(10)
                    .clamp(1, 20) as usize;
                let gender = req.args.get(1).and_then(Value::as_i64).unwrap_or(1);
                let ret_val = build_random_names_ret(count, gender);
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "user.createUser" if req_is_tm && session.logged_in_uid.is_some() => {
                let Some(uid) = session.logged_in_uid else {
                    return Self::err_reply(req, "not_authenticated", now_i64);
                };
                if session.is_secondary_channel {
                    return Self::err_reply(req, "secondary_channel_forbidden", now_i64);
                }
                if self.config.strict_session
                    && !session.session_token.is_empty()
                    && req.token != session.session_token
                {
                    return Self::err_reply(req, "invalid_session_token", now_i64);
                }
                let arg0 = req
                    .args
                    .first()
                    .and_then(Value::as_i64)
                    .and_then(|n| u32::try_from(n).ok());
                let arg1 = req
                    .args
                    .get(1)
                    .and_then(Value::as_i64)
                    .and_then(|n| u32::try_from(n).ok());
                let htid = match (arg0, arg1) {
                    (Some(1 | 2), Some(id)) if id > 2 => id,
                    (Some(id), _) if id > 0 => id,
                    _ => return Self::err_reply(req, "invalid_htid", now_i64),
                };
                let tm_char = match guard.store.create_tm_character(uid, htid, now_ts) {
                    Ok(tp) => tp,
                    Err(e) => {
                        let code = e
                            .wire_error_code()
                            .map(ToOwned::to_owned)
                            .unwrap_or_else(|| e.to_string());
                        return Self::err_reply(req, &code, now_i64);
                    }
                };
                guard.gameplay.reset_tm_subsystems_for_player(uid);
                let gp_tm = profile_to_gameplay_state_with_store(&tm_char, Some(&self.data_store));
                guard.gameplay.register_player(gp_tm);
                session.is_tm = true;
                Self::ok_reply(req, session, Value::String("ok".to_string()), now_i64)
            }

            "user.createUser" => {
                let Some(pid) = session.authenticated_pid.clone() else {
                    return Self::err_reply(req, "not_authenticated", now_i64);
                };
                if session.is_secondary_channel {
                    return Self::err_reply(req, "secondary_channel_forbidden", now_i64);
                }
                if self.config.strict_session
                    && !session.session_token.is_empty()
                    && req.token != session.session_token
                {
                    return Self::err_reply(req, "invalid_session_token", now_i64);
                }
                let utid = match req.args.first() {
                    None | Some(Value::Null | Value::Undefined) => 1u32,
                    Some(v) => match v.as_i64().and_then(|n| u32::try_from(n).ok()) {
                        Some(u) if u > 0 => u,
                        _ => return Self::err_reply(req, "invalid_utid", now_i64),
                    },
                };
                if protagonist_by_utid(utid).is_none() {
                    return Self::err_reply(req, "invalid_utid", now_i64);
                }
                let uname = req
                    .args
                    .get(1)
                    .and_then(Value::as_str)
                    .unwrap_or("")
                    .trim()
                    .to_string();
                let norm_gid = session
                    .group_id
                    .strip_prefix("game")
                    .unwrap_or(&session.group_id);
                if guard.store.all_players().any(|p| {
                    let pg = p.group_id.strip_prefix("game").unwrap_or(&p.group_id);
                    pg == norm_gid && p.uname == uname
                }) {
                    return Self::ok_reply(
                        req,
                        session,
                        Value::String("name_used".to_string()),
                        now_i64,
                    );
                }

                match guard
                    .store
                    .create_character(&pid, &session.group_id, utid, &uname, now_ts)
                {
                    Ok(profile) => {
                        let uid = profile.uid;
                        // Persist default tutorial completion (`guide_id = 240`) so `MainLoading` reaches 100% cleanly!
                        let _ = guard.store.mutate_player(uid, now_ts, |p| {
                            p.set_user_config("guide_id", PlayerJson::Int(240))?;
                            p.set_user_config("is_first_fighten", PlayerJson::Bool(true))?;
                            p.set_user_config(
                                "opened_copy_chapters",
                                PlayerJson::Array(vec![PlayerJson::Int(1001)]),
                            )
                        });
                        if let Some(updated) = guard.store.get_main_player(uid) {
                            let gp = profile_to_gameplay_state_with_store(
                                updated,
                                Some(&self.data_store),
                            );
                            guard.gameplay.register_player(gp);
                        }
                        // Seed welcome starter gift in MailBox & Reward Center (`reward.getRewardList`)
                        let _ = guard.gameplay.mail_center.send_system_mail(
                            uid,
                            0,
                            "Quà Chào Mừng Chúa Công GServer",
                            "Chúc Chúa Công chinh phạt Tam Quốc bách chiến bách thắng!",
                            vec![
                                RewardEntry::Gold(10_000),
                                RewardEntry::Item {
                                    tid: 16012,
                                    qty: 10,
                                },
                            ],
                            now_ts,
                        );
                        let WorldInner {
                            ref mut store,
                            ref gameplay,
                            ..
                        } = *guard;
                        let copy_prog =
                            dto_to_player_json(&gameplay.copy.export_player_progress(uid));
                        let raffle_opt = gameplay.raffle.export_state(uid);
                        let _ = store.mutate_player(uid, now_ts, |prof| {
                            if let PlayerJson::Object(cp_map) = copy_prog {
                                prof.copy_progress = cp_map;
                            }
                            if let Some(ref rst) = raffle_opt {
                                export_raffle_state_to_profile(rst, prof);
                            }
                            export_gameplay_engines_to_profile(gameplay, uid, prof);
                            Ok(())
                        });
                        if req_is_tm {
                            if let Ok(tm_char) = guard.store.create_tm_character(uid, 102, now_ts) {
                                guard.gameplay.reset_tm_subsystems_for_player(uid);
                                let gp_tm = profile_to_gameplay_state_with_store(
                                    &tm_char,
                                    Some(&self.data_store),
                                );
                                guard.gameplay.register_player(gp_tm);
                            }
                            session.is_tm = true;
                        } else {
                            session.is_tm = false;
                        }
                        let pending_roles = collect_mapi_roles(&guard.store, &pid);
                        drop(guard);
                        if let Some((r_pid, roles)) = pending_roles {
                            self.mapi.set_roles_for_pid(r_pid, roles);
                        }
                        Self::ok_reply(req, session, Value::String("ok".into()), now_i64)
                    }
                    Err(e) => Self::err_reply(req, &format!("create_failed:{e}"), now_i64),
                }
            }

            "user.userLogin" => {
                let Some(pid) = session.authenticated_pid.clone() else {
                    return Self::err_reply(req, "not_authenticated", now_i64);
                };
                if session.is_secondary_channel {
                    return Self::err_reply(req, "secondary_channel_forbidden", now_i64);
                }
                if self.config.strict_session
                    && !session.session_token.is_empty()
                    && req.token != session.session_token
                {
                    return Self::err_reply(req, "invalid_session_token", now_i64);
                }
                let requested_uid = match req.args.first() {
                    None | Some(Value::Null | Value::Undefined) => 0u64,
                    Some(v) => match v
                        .as_i64()
                        .or_else(|| v.as_str().and_then(|s| s.trim().parse::<i64>().ok()))
                    {
                        Some(n) if n >= 0 => n as u64,
                        _ => return Self::err_reply(req, "forbidden_uid", now_i64),
                    },
                };
                let resolved_uid = if requested_uid > 0 {
                    let Some(player) = guard.store.get_player(requested_uid) else {
                        return Self::err_reply(req, "forbidden_uid", now_i64);
                    };
                    let session_group = session
                        .group_id
                        .strip_prefix("game")
                        .unwrap_or(&session.group_id);
                    let player_group = player
                        .group_id
                        .strip_prefix("game")
                        .unwrap_or(&player.group_id);
                    if player.pid != pid
                        || (!session_group.is_empty() && player_group != session_group)
                    {
                        return Self::err_reply(req, "forbidden_uid", now_i64);
                    }
                    requested_uid
                } else {
                    guard
                        .store
                        .get_player_for_account(&pid, &session.group_id)
                        .map(|p| p.uid)
                        .unwrap_or(0)
                };

                // Run UTC+7 daily rollover BEFORE `record_user_login` overwrites `last_login_time`
                // so pre-patch legacy profiles (without `last_daily_reset_day`) still detect that
                // their previous login/creation belonged to an earlier UTC+7 day.
                if resolved_uid > 0
                    && guard.store.get_main_player(resolved_uid).is_some()
                    && !guard
                        .store
                        .get_account(&pid)
                        .is_some_and(|a| a.is_banned(now_ts))
                {
                    self.ensure_player_daily_rollover_all_realms(&mut guard, resolved_uid, now_ts);
                }

                match guard.store.record_user_login(resolved_uid, now_ts) {
                    Ok(status_str) => {
                        if status_str == "ok" {
                            session.logged_in_uid = Some(resolved_uid);
                            if let Some(vh) = guard
                                .session_login_hashes
                                .get(&session.session_token)
                                .cloned()
                            {
                                if let Some(st) = guard.reconnect_tickets.get_mut(&vh) {
                                    st.user_logged_in = true;
                                    st.reconnect_expires_at =
                                        st.reconnect_expires_at.max(now_i64 + 86_400);
                                }
                            }
                            session.is_tm = req_is_tm;
                            let WorldInner {
                                ref store,
                                ref mut gameplay,
                                ..
                            } = *guard;
                            ensure_player_loaded_in_gameplay(
                                store,
                                gameplay,
                                &self.data_store,
                                resolved_uid,
                            );
                        }
                        Self::ok_reply(req, session, Value::String(status_str), now_i64)
                    }
                    Err(_) => Self::ok_reply(req, session, Value::String("fail".into()), now_i64),
                }
            }

            "imperialcity.login"
            | "crossGuildWar.login"
            | "fodderBattle.login"
            | "crossGuildWarDev.login"
            | "crossCrazyWar.login"
            | "firstRide.login" => {
                let is_super_map = norm_world_method != "imperialcity.login";
                let server_id_str = req
                    .args
                    .first()
                    .and_then(|v| {
                        v.as_str()
                            .map(ToOwned::to_owned)
                            .or_else(|| v.as_i64().map(|n| n.to_string()))
                    })
                    .unwrap_or_else(|| self.config.starter.default_group_id.clone());
                let group_id = server_id_str.strip_prefix("game").unwrap_or(&server_id_str);
                let pid_arg = req
                    .args
                    .get(1)
                    .and_then(|v| {
                        v.as_str()
                            .map(ToOwned::to_owned)
                            .or_else(|| v.as_i64().map(|n| n.to_string()))
                    })
                    .unwrap_or_default();
                let explicit_uid_arg = match req.args.get(2) {
                    None | Some(Value::Null | Value::Undefined) => None,
                    Some(v) => match v.as_i64().and_then(|n| u64::try_from(n).ok()) {
                        Some(u) if u > 0 => Some(u),
                        _ => return Self::err_reply(req, "not_authenticated", now_i64),
                    },
                };

                let matched = if let Some(cur_uid) = session.logged_in_uid {
                    if self.config.strict_session
                        && !session.session_token.is_empty()
                        && req.token != session.session_token
                    {
                        return Self::err_reply(req, "invalid_session_token", now_i64);
                    }
                    guard
                        .store
                        .get_player(cur_uid)
                        .cloned()
                        .filter(|p| pid_arg.is_empty() || p.pid == pid_arg)
                } else {
                    if pid_arg.is_empty() {
                        return Self::err_reply(req, "not_authenticated", now_i64);
                    }
                    if session
                        .authenticated_pid
                        .as_deref()
                        .is_some_and(|auth_pid| auth_pid != pid_arg)
                    {
                        return Self::err_reply(req, "not_authenticated", now_i64);
                    }
                    let prof_opt = guard
                        .store
                        .get_player_for_account(&pid_arg, group_id)
                        .cloned()
                        .or_else(|| {
                            guard
                                .store
                                .all_players()
                                .find(|p| p.pid == pid_arg)
                                .cloned()
                        });
                    let Some(prof) = prof_opt else {
                        return Self::err_reply(req, "not_authenticated", now_i64);
                    };
                    if let Some(uid_check) = explicit_uid_arg {
                        if uid_check != prof.uid {
                            return Self::err_reply(req, "not_authenticated", now_i64);
                        }
                    }

                    guard.secondary_grants.retain(|g| now_ts <= g.expires_at);
                    let has_active_primary = self
                        .peers
                        .read()
                        .get(&prof.uid)
                        .is_some_and(|streams| !streams.is_empty());
                    if !has_active_primary {
                        return Self::err_reply(req, "not_authenticated", now_i64);
                    }
                    let grant_idx = guard.secondary_grants.iter().position(|g| {
                        g.uid == prof.uid
                            && g.pid == prof.pid
                            && g.is_super_map == is_super_map
                            && (req.token.is_empty() || req.token == "0" || req.token == g.token)
                    });
                    let Some(idx) = grant_idx else {
                        return Self::err_reply(req, "not_authenticated", now_i64);
                    };
                    guard.secondary_grants.swap_remove(idx);
                    Some(prof)
                };

                let Some(prof) = matched else {
                    return Self::ok_reply(
                        req,
                        session,
                        Value::map([("ret", Value::String("fail".into()))]),
                        now_i64,
                    );
                };

                let resolved_uid = prof.uid;
                {
                    let WorldInner {
                        ref store,
                        ref mut gameplay,
                        ..
                    } = *guard;
                    ensure_player_loaded_in_gameplay(
                        store,
                        gameplay,
                        &self.data_store,
                        resolved_uid,
                    );
                }

                if session.logged_in_uid.is_none() {
                    session.authenticated_pid = Some(prof.pid.clone());
                    session.group_id = prof.group_id.clone();
                    session.logged_in_uid = Some(resolved_uid);
                    session.is_secondary_channel = true;
                    if !is_super_map {
                        session.is_royal_city = true;
                    }
                }
                if session.session_token.is_empty() {
                    guard.token_seq += 1;
                    session.session_token = format!("tok_{}", guard.token_seq);
                }
                if req_is_tm || req.method.starts_with("tm") {
                    session.is_tm = true;
                }
                let ret_val = if is_super_map {
                    Value::map([
                        ("ret", Value::String("ok".into())),
                        ("uid", u64_to_amf3(resolved_uid)),
                        ("server_id", Value::Int(prof.server_id as i32)),
                    ])
                } else {
                    dto_to_amf3(
                        &TownRoomManager::imperial_city_login_dto(resolved_uid, &server_id_str),
                        true,
                    )
                };
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "user.stat" | "user.guideEvent" => {
                Self::ok_reply(req, session, Value::String("ok".into()), now_i64)
            }

            _ => Self::err_reply(req, "unsupported_method", now_i64),
        }
    }

    /// Applies Pillar 2.2.3 strict `session.is_tm` lifecycle transitions and handles `user.leave` / `tmUser.leave`:
    /// - `tmUser.enter` -> `session.is_tm = true`
    /// - `user.enter`, Mainline `user.getUser`, `tmUser.leave`/`user.leave`, Mainline `user.userLogin` -> `session.is_tm = false`
    /// - NEVER flip `session.is_tm` on `tmTimeMachine.getInfo`, `tmChat.*CrossGuild*`, `newYearGift.leave`,
    ///   or unprefixed `NetConst_TM` RPCs (`newDestiny.*`, `user.setVaConfig`, `formation.*`, `hero.*`, `bag.*`, etc.)!
    pub(super) fn apply_logged_in_session_lifecycle(
        session: &mut ConnectionSession,
        req: &RpcRequest,
        norm_world_method: &str,
        req_is_tm: bool,
        now_i64: i64,
    ) -> Option<HandledRpc> {
        if norm_world_method == "user.leave" {
            session.is_tm = false;
            return Some(Self::ok_reply(
                req,
                session,
                Value::String("ok".into()),
                now_i64,
            ));
        }
        if norm_world_method == "user.enter" {
            session.is_tm = req_is_tm;
        } else if norm_world_method == "user.getUser" && !req_is_tm {
            session.is_tm = false;
        }
        None
    }
}
