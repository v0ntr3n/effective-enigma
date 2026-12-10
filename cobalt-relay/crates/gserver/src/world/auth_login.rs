//! Stage A login ticket verification and reconnect ticket state machine.

use gserver_http::IssuedGameHash;
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use super::{persisted_to_player_account, ConnectionSession, HandledRpc, ServerWorld};

#[derive(Debug, Clone)]
pub(crate) struct ReconnectTicketState {
    pub(super) ticket: IssuedGameHash,
    pub(super) active_conns: usize,
    pub(super) user_logged_in: bool,
    pub(super) reconnect_expires_at: i64,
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
}
