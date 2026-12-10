//! Stage A ticket authentication, reconnect state machine, character creation,
//! secondary channel login handshake, and Stage B player bootstrap RPCs.

use std::collections::{BTreeMap, BTreeSet};

use gserver_data::{protagonist_by_utid, FUNCTION_NODE_RULES, TM_FUNCTION_NODE_RULES};
use gserver_gameplay::mail::RewardEntry;
use gserver_gameplay::town::TownRoomManager;
use gserver_http::IssuedGameHash;
use gserver_player::{is_valid_battle_grid_cell, JsonValue as PlayerJson};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};
use gserver_rpc_catalog::bootstrap::{build_random_names_ret, VaConfig};

use gserver_gameplay::state_sync::{
    amf3_to_player_json, dto_to_amf3, dto_to_player_json, export_gameplay_engines_to_profile,
    export_raffle_state_to_profile, player_json_to_amf3, profile_to_gameplay_state_with_store,
    u64_to_amf3,
};

use super::gameplay_dispatch::ensure_player_loaded_in_gameplay;
use super::{
    persisted_to_player_account, ConnectionSession, HandledRpc, LoggedInRpcCtx, ServerWorld,
    WorldInner,
};

#[derive(Debug, Clone)]
pub(super) struct ReconnectTicketState {
    ticket: IssuedGameHash,
    pub(super) active_conns: usize,
    user_logged_in: bool,
    reconnect_expires_at: i64,
}

impl ServerWorld {
    pub(super) fn handle_user_login(
        &self,
        session: &mut ConnectionSession,
        req: &RpcRequest,
        req_is_tm: bool,
        now_ts: u64,
        now_i64: i64,
    ) -> HandledRpc {
        if session.is_secondary_channel {
            return Self::err_reply(req, "secondary_channel_forbidden", now_i64);
        }
        let login_tbl = req.args.first();
        let pid_opt = login_tbl.and_then(|v| v.get_field("pid")).and_then(|v| {
            v.as_str()
                .map(ToOwned::to_owned)
                .or_else(|| v.as_i64().map(|n| n.to_string()))
        });
        let pid = match pid_opt {
            Some(p) if !p.is_empty() => p,
            _ if !self.config.verify_tickets => "win32_guest_0001".to_string(),
            _ => return Self::err_reply(req, "invalid_login_hash", now_i64),
        };
        let qid_opt = login_tbl.and_then(|v| v.get_field("qid")).and_then(|v| {
            v.as_str()
                .map(ToOwned::to_owned)
                .or_else(|| v.as_i64().map(|n| n.to_string()))
        });
        let hash = login_tbl
            .and_then(|v| v.get_field("hash"))
            .and_then(Value::as_str)
            .unwrap_or("");
        let server_id_opt = login_tbl
            .and_then(|v| v.get_field("serverID"))
            .and_then(Value::as_str);
        let uuid_opt = match login_tbl.and_then(|v| v.get_field("uuid")) {
            Some(v) => v.as_str(),
            None => req.args.get(1).and_then(Value::as_str),
        };

        // Resolve MAPI ticket & account snapshot BEFORE acquiring `self.inner.lock()`
        // so `ServerWorld` never locks `MapiService` while holding `WorldInner` (AB-BA deadlock guard).
        let fresh_ticket_opt = if self.config.verify_tickets {
            self.mapi.consume_issued_game_hash(
                hash,
                &pid,
                qid_opt.as_deref(),
                server_id_opt,
                uuid_opt,
            )
        } else {
            None
        };
        let mapi_acct_opt = self.mapi.get_account_snapshot_by_pid(&pid);

        let mut guard = self.inner.lock();
        guard.store.set_tm_scope(false);

        let prev_session_hash = (!session.session_token.is_empty())
            .then(|| {
                guard
                    .session_login_hashes
                    .get(&session.session_token)
                    .cloned()
            })
            .flatten();
        if self.config.verify_tickets {
            guard
                .reconnect_tickets
                .retain(|_, st| now_i64 <= st.reconnect_expires_at);
            if let Some(fresh_ticket) = fresh_ticket_opt {
                if let Some(ref prev_h) = prev_session_hash {
                    if let Some(prev_st) = guard.reconnect_tickets.get_mut(prev_h) {
                        prev_st.active_conns = prev_st.active_conns.saturating_sub(1);
                    }
                }
                // Supersede any older cached hashes for this account when a fresh MAPI hash is issued
                guard
                    .reconnect_tickets
                    .retain(|k, st| st.ticket.pid != pid || k == hash);
                let exp = fresh_ticket.expires_at;
                guard.reconnect_tickets.insert(
                    hash.to_string(),
                    ReconnectTicketState {
                        ticket: fresh_ticket,
                        active_conns: 1,
                        user_logged_in: false,
                        reconnect_expires_at: exp,
                    },
                );
            } else {
                let same_session = prev_session_hash.as_deref() == Some(hash);
                let allowed_reconnect = !hash.is_empty()
                    && guard.reconnect_tickets.get(hash).is_some_and(|st| {
                        let t = &st.ticket;
                        let bindings_ok = now_i64 <= st.reconnect_expires_at
                            && t.pid == pid
                            && (t.qid.is_empty() || qid_opt.as_deref() == Some(t.qid.as_str()))
                            && server_id_opt
                                .is_some_and(|sid| sid == t.server_id || sid == t.group_id)
                            && if t.uuid.is_empty() {
                                uuid_opt.is_none_or(str::is_empty)
                            } else {
                                uuid_opt == Some(t.uuid.as_str())
                            };
                        bindings_ok && (same_session || st.user_logged_in || st.active_conns == 0)
                    });
                if !allowed_reconnect {
                    return Self::err_reply(req, "invalid_login_hash", now_i64);
                }
                if !same_session {
                    if let Some(ref prev_h) = prev_session_hash {
                        if let Some(prev_st) = guard.reconnect_tickets.get_mut(prev_h) {
                            prev_st.active_conns = prev_st.active_conns.saturating_sub(1);
                        }
                    }
                    if let Some(st) = guard.reconnect_tickets.get_mut(hash) {
                        st.active_conns = st.active_conns.saturating_add(1);
                        st.reconnect_expires_at = st.reconnect_expires_at.max(now_i64 + 86_400);
                    }
                }
            }
        }

        let qid = qid_opt.unwrap_or_else(|| pid.clone());
        let raw_server_id = server_id_opt.unwrap_or("game2900161");
        let group_id = raw_server_id
            .strip_prefix("game")
            .unwrap_or(raw_server_id)
            .to_string();

        // Ensure account exists in persistent store (preserving MAPI credentials if present)
        if guard.store.get_account(&pid).is_none() {
            if let Some(mapi_acct) = mapi_acct_opt {
                let acc = persisted_to_player_account(&mapi_acct, now_ts);
                let _ = guard.store.upsert_account_from_mapi(acc, now_ts);
            } else {
                let uname = format!("acct_{pid}");
                let _ = guard.store.register_account(
                    pid.clone(),
                    qid.clone(),
                    uname,
                    hash.to_string(),
                    now_ts,
                );
            }
        }

        guard.token_seq += 1;
        let tok = format!("tok_{}", guard.token_seq);
        session.authenticated_pid = Some(pid);
        session.qid = qid;
        session.group_id = if group_id.is_empty() {
            self.config.starter.default_group_id.clone()
        } else {
            group_id
        };
        if !session.session_token.is_empty() {
            guard.session_login_hashes.remove(&session.session_token);
        }
        if !hash.is_empty() {
            guard
                .session_login_hashes
                .insert(tok.clone(), hash.to_string());
        }
        session.session_token = tok.clone();
        session.logged_in_uid = None;
        session.is_royal_city = false;
        session.is_secondary_channel = false;
        session.is_tm = req_is_tm;

        let env = S2cEnvelope::ok_response(&req.callback_name, Value::String("ok".into()))
            .with_token(tok)
            .with_time(now_i64);
        HandledRpc {
            caller_envelopes: vec![env],
            peer_envelopes: Vec::new(),
        }
    }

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
                        let pending_roles = Self::collect_mapi_roles(&guard.store, &pid);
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

    pub(super) fn try_handle_logged_in_bootstrap_rpc(
        &self,
        guard: &mut WorldInner,
        session: &ConnectionSession,
        ctx: &LoggedInRpcCtx<'_>,
    ) -> Option<HandledRpc> {
        let req = ctx.req;
        let uid = ctx.uid;
        let now_ts = ctx.now_ts;
        let now_i64 = ctx.now_i64;
        let missing_player_err = ctx.missing_player_err;

        let handled = match ctx.norm_world_method {
            "user.getUser" | "user.enter" => {
                let is_enter = ctx.norm_world_method == "user.enter";
                if is_enter && ctx.req_is_tm && !ctx.has_tm_profile {
                    return Some(Self::ok_reply(
                        req,
                        session,
                        Value::map([("ret", Value::String("no_user".into()))]),
                        now_i64,
                    ));
                }
                let Some(profile) = guard.store.get_player(uid) else {
                    return Some(Self::err_reply(req, missing_player_err, now_i64));
                };
                let cur_day = gserver_gameplay::battle_copy::utc7_day_index(now_ts);
                let stale_copper = profile.buy_copper_accum > 0
                    && (profile.buy_copper_time == 0
                        || gserver_gameplay::battle_copy::utc7_day_index(profile.buy_copper_time)
                            != cur_day);
                let stale_exec = profile.buy_execution_accum > 0
                    && (profile.buy_execution_time == 0
                        || gserver_gameplay::battle_copy::utc7_day_index(
                            profile.buy_execution_time,
                        ) != cur_day);
                if stale_copper || stale_exec {
                    let _ = guard.store.mutate_player(uid, now_ts, |p| {
                        if stale_copper {
                            p.buy_copper_accum = 0;
                        }
                        if stale_exec {
                            p.buy_execution_accum = 0;
                        }
                        Ok(())
                    });
                }
                let Some(profile) = guard.store.get_player(uid) else {
                    return Some(Self::err_reply(req, missing_player_err, now_i64));
                };
                let live_cg_id = guard
                    .gameplay
                    .cross_guild
                    .get_guild_for_player(uid)
                    .map_or(0, |g| g.guild_id);
                let live_sot = crate::config::normalize_live_server_open_time(
                    &profile.server_open_time,
                    now_ts,
                );
                let mut user_json = profile.to_vnsg2_get_user();
                if let PlayerJson::Object(ref mut map) = user_json {
                    map.insert("server_open_time".to_string(), PlayerJson::Str(live_sot));
                    map.insert(
                        "fight_force_max".to_string(),
                        PlayerJson::UInt(profile.fight_force_max),
                    );
                    map.insert("guild_id".to_string(), PlayerJson::from(live_cg_id));
                    map.insert("cross_guild_id".to_string(), PlayerJson::from(live_cg_id));
                    map.insert(
                        "tm_cross_guild_id".to_string(),
                        PlayerJson::from(live_cg_id),
                    );
                    map.insert(
                        "open_carnival3_info".to_string(),
                        PlayerJson::Object(BTreeMap::from([(
                            "time".to_string(),
                            PlayerJson::from(profile.create_time.max(1)),
                        )])),
                    );
                    map.remove("hero_position_map");
                    map.remove("hero_partner_map");
                    if is_enter {
                        map.insert("ret".to_string(), PlayerJson::Str("ok".to_string()));
                    }
                }
                Self::ok_reply(req, session, player_json_to_amf3(&user_json), now_i64)
            }

            "switchfunc.getSwitch"
            | "switchFunc.getSwitch"
            | "tmSwitchFunc.getSwitch"
            | "tmswitchfunc.getSwitch" => {
                let Some(profile) = guard.store.get_player(uid) else {
                    return Some(Self::err_reply(req, missing_player_err, now_i64));
                };
                let player_lv = profile.level;
                let cleared = guard
                    .gameplay
                    .copy
                    .cleared_stage_ids(uid, ctx.is_tm_wire_or_realm);

                // Switch 163 ("Chức vị", require_lv = 115 in function_node.db) unlocks dynamically
                // via `FUNCTION_NODE_RULES` once `player_lv >= 115`.
                let mut unlocked_set: BTreeSet<u32> = [
                    1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 14, 15, 16, 18, 20, 24, 25, 30, 31, 32,
                    35, 36, 44, 48, 49, 51, 56, 57, 58, 62, 67, 122, 129, 168, 186, 200, 203, 209,
                    220, 221, 237, 239, 242, 244, 246, 247, 249, 250, 251, 252, 253, 254, 256, 262,
                ]
                .into_iter()
                .collect();

                let rules: &[(u32, u32, u32)] = if ctx.is_tm_wire_or_realm {
                    *TM_FUNCTION_NODE_RULES
                } else {
                    *FUNCTION_NODE_RULES
                };
                for &(node_id, req_lv, req_strongh) in rules {
                    let lv_ok = req_lv > 0 && req_lv < 999 && player_lv >= req_lv;
                    let stage_ok = req_strongh > 0 && cleared.contains(&req_strongh);
                    if lv_ok || stage_ok {
                        unlocked_set.insert(node_id);
                    }
                }

                let unlocked = Value::dense_array(
                    unlocked_set
                        .into_iter()
                        .map(|id| Value::Int(id as i32))
                        .collect(),
                );
                Self::ok_reply(req, session, unlocked, now_i64)
            }

            "user.getVaConfig" => {
                let Some(profile) = guard.store.get_player(uid) else {
                    return Some(Self::err_reply(req, missing_player_err, now_i64));
                };
                // Start from `VaConfig::default()` (`guide_id = 240`, `is_first_fighten = true`, etc.)
                // and overlay any custom keys stored in `profile.va_config`!
                let mut base = VaConfig::default().to_amf3();
                if let Value::Object(ref mut obj) = base {
                    for (k, v) in &profile.va_config {
                        obj.insert(k.clone(), player_json_to_amf3(v));
                    }
                }
                Self::ok_reply(req, session, base, now_i64)
            }

            "user.setVaConfig" => {
                let Some(k) = req.args.first().and_then(Value::as_str) else {
                    return Some(Self::err_reply(req, "missing_vaconfig_key", now_i64));
                };
                let Some(v) = req.args.get(1) else {
                    return Some(Self::err_reply(req, "missing_vaconfig_val", now_i64));
                };
                let key_owned = k.to_string();
                let pj = amf3_to_player_json(v);
                if let Err(e) = guard
                    .store
                    .mutate_player(uid, now_ts, |p| p.set_user_config(key_owned, pj))
                {
                    let code = e
                        .wire_error_code()
                        .map(ToOwned::to_owned)
                        .unwrap_or_else(|| format!("vaconfig_failed:{e}"));
                    return Some(Self::err_reply(req, &code, now_i64));
                }
                Self::ok_reply(req, session, Value::String("ok".into()), now_i64)
            }

            "formation.get" => {
                let Some(profile) = guard.store.get_player(uid) else {
                    return Some(Self::err_reply(req, missing_player_err, now_i64));
                };
                // `FormationPanel.lua:20` ONLY renders the 6 visible cells `pos_list = {2, 3, 5, 6, 8, 9}`
                // (`DEFAULT_CELLS = [3, 6, 9, 2, 5, 8]`), and every hid must exist in `allHeros`!
                const DEFAULT_CELLS: [u8; 6] = [3, 6, 9, 2, 5, 8];
                let mut used_cells: BTreeMap<u8, u64> = BTreeMap::new();
                let mut unplaced_hids: Vec<u64> = Vec::new();
                for (&cell, &hid) in &profile.formation.grid_formation {
                    if hid > 0 && profile.heroes.contains_key(&hid) {
                        if is_valid_battle_grid_cell(cell) && !used_cells.contains_key(&cell) {
                            used_cells.insert(cell, hid);
                        } else {
                            unplaced_hids.push(hid);
                        }
                    }
                }
                for hid in unplaced_hids {
                    if let Some(&free_cell) =
                        DEFAULT_CELLS.iter().find(|c| !used_cells.contains_key(c))
                    {
                        used_cells.insert(free_cell, hid);
                    }
                }
                if used_cells.is_empty() {
                    for (idx, slot) in (1..=6u8).enumerate() {
                        if let Some(&hid) = profile.formation.position.get(&slot) {
                            if hid > 0 && profile.heroes.contains_key(&hid) {
                                used_cells.insert(DEFAULT_CELLS[idx], hid);
                            }
                        }
                    }
                }
                let grid_entries: Vec<(String, Value)> = used_cells
                    .into_iter()
                    .map(|(cell, hid)| (cell.to_string(), u64_to_amf3(hid)))
                    .collect();
                let formation_val = if grid_entries.is_empty() {
                    Value::empty_array()
                } else {
                    Value::map(grid_entries.clone())
                };
                let grid_val = if grid_entries.is_empty() {
                    Value::empty_array()
                } else {
                    Value::map(grid_entries)
                };
                let ret_val =
                    Value::map([("formation", formation_val), ("grid_formation", grid_val)]);
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "formation.getPositionInfo" => {
                let Some(profile) = guard.store.get_player(uid) else {
                    return Some(Self::err_reply(req, missing_player_err, now_i64));
                };
                let mut pos_json = profile.formation.to_vnsg2_position_info(&profile.heroes);
                // Keep `position` occupied-only (no 0 entries, because HeroFormationData.lua:185-188
                // iterates `pairs(self["position"])` without skipping hid == 0)
                // AND ensure `allHeros` contains every hero in `profile.heroes`!
                if let PlayerJson::Object(ref mut map) = pos_json {
                    let mut heros_map = BTreeMap::new();
                    for (&hid, hero) in &profile.heroes {
                        heros_map.insert(hid.to_string(), hero.to_vnsg2_hero_info());
                    }
                    map.insert("allHeros".to_string(), PlayerJson::Object(heros_map));
                }
                let ret_val = player_json_to_amf3(&pos_json);
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            "bag.bagInfo" => {
                let Some(profile) = guard.store.get_player(uid) else {
                    return Some(Self::err_reply(req, missing_player_err, now_i64));
                };
                let bag_json = if ctx.is_tm_wire_or_realm {
                    profile.inventory.to_vnsg2_tm_bag_info()
                } else {
                    profile.inventory.to_vnsg2_bag_info()
                };
                let ret_val = player_json_to_amf3(&bag_json);
                Self::ok_reply(req, session, ret_val, now_i64)
            }

            _ => return None,
        };

        Some(handled)
    }
}
