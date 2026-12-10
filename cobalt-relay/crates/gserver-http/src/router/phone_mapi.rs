//! Native `vnsg2` client MAPI (`/phone/*`) and admin (`/admin/*`) endpoints.

use std::collections::BTreeMap;
use std::sync::atomic::Ordering;

use crate::http::{HttpMethod, HttpRequest, HttpResponse};
use crate::json::{jobj, JsonObject, JsonValue};
use crate::md5::md5_hex;
use crate::protocol::{
    build_version_lua, build_version_response, derive_feign_role_id, derive_numeric_userid,
    derive_pid_from_userid, AccountRecord, GameServerEntry, IssuedGameHash, RoleSummary,
    ServerStatus, COOKIE_GAME_SESSION, COOKIE_PHPSESSID,
};

use super::{
    json_ok, mapi_err, mapi_sig_err, param_first_trimmed, param_or, param_str, param_trimmed,
    param_trimmed_or, unwrap_resp, MapiService,
};

fn gethash_err(code: u32, desc: &str, notice: Option<&str>) -> HttpResponse {
    let mut v = jobj! {
        "errornu" => code.to_string(),
        "err_code" => code,
        "errordesc" => desc,
        "err_desc" => desc,
    };
    if let (Some(n), JsonValue::Object(ref mut o)) = (notice, &mut v) {
        o.insert("notice", n);
    }
    json_ok(v)
}

impl MapiService {
    pub(super) fn handle_admin_status(&self) -> HttpResponse {
        unwrap_resp((|| {
            let guard = self.read_store()?;
            Ok(json_ok(jobj! {
                "status" => "ok",
                "service" => "gserver-http",
                "game" => "vnsg2",
                "sdk_version" => "0.10.41",
                "uptime_secs" => self.started_at.elapsed().as_secs(),
                "total_requests" => self.total_requests.load(Ordering::Relaxed),
                "accounts_count" => guard.accounts_by_username.len(),
                "active_cookie_sessions" => guard.cookie_sessions.len(),
                "active_auth_sessions" => guard.auth_sessions.len(),
                "issued_hashes_count" => guard.issued_hashes.len(),
                "servers_count" => guard.servers.len(),
                "strict_session" => self.config.strict_session,
                "strict_sign" => self.config.strict_sign,
                "strict_auth_sig" => self.config.strict_auth_sig,
            }))
        })())
    }

    pub(super) fn handle_admin_verify_hash(&self, req: &HttpRequest) -> HttpResponse {
        let params = req.merged_params_cow();
        let hash = param_str(&params, "hash");
        let pid = param_str(&params, "pid");
        let body = match self.verify_issued_game_hash(hash, pid) {
            Some(t) => jobj! {
                "valid" => true,
                "errornu" => "0",
                "pid" => t.pid,
                "qid" => t.qid,
                "serverID" => t.server_id,
                "group_id" => t.group_id,
                "timestamp" => t.timestamp,
            },
            None => jobj! { "valid" => false, "errornu" => "1" },
        };
        json_ok(body)
    }

    pub(super) fn handle_applereview(&self, req: &HttpRequest) -> HttpResponse {
        unwrap_resp((|| {
            self.check_mapi_signature(req)?;
            let ip = req
                .remote_addr
                .map_or_else(|| "127.0.0.1".into(), |a| a.ip().to_string());
            Ok(json_ok(jobj! {
                "ret" => 404,
                "msg" => "no data",
                "applereview" => 0,
                "ip" => ip,
                "errornu" => "0",
                "errordesc" => "OK",
            }))
        })())
    }

    pub(super) fn handle_getversion(&self, req: &HttpRequest) -> HttpResponse {
        unwrap_resp((|| {
            self.check_mapi_signature(req)?;
            let guard = self.read_store()?;
            Ok(json_ok(build_version_response(
                &guard.version_policy,
                req.query.get("packageVersion").map(String::as_str),
                req.query.get("scriptVersion").map(String::as_str),
            )))
        })())
    }

    pub(super) fn handle_version_lua(&self) -> HttpResponse {
        unwrap_resp((|| {
            let guard = self.read_store()?;
            Ok(HttpResponse::text(
                200,
                build_version_lua(&guard.version_policy),
            ))
        })())
    }

    pub(super) fn handle_serverlist(&self, req: &HttpRequest) -> HttpResponse {
        unwrap_resp((|| {
            self.check_mapi_signature(req)?;
            let items: Vec<JsonValue> = self
                .read_store()?
                .servers
                .iter()
                .map(GameServerEntry::to_json)
                .collect();
            Ok(json_ok(jobj! {
                "errornu" => "0",
                "errordesc" => "OK",
                "root" => jobj! {
                    "item" => items,
                    "notice" => jobj! {
                        "open" => u64::from(self.config.serverlist_notice_open),
                        "desc" => self.config.serverlist_notice_desc.as_str(),
                        "url" => self.config.serverlist_notice_url.as_str(),
                    },
                },
            }))
        })())
    }

    pub(super) fn handle_notice(&self, req: &HttpRequest, is_super: bool) -> HttpResponse {
        unwrap_resp((|| {
            self.check_mapi_signature(req)?;
            if param_str(&req.query, "format") == "html" {
                return Ok(HttpResponse::html(
                    200,
                    self.config.supernotice_html.clone(),
                ));
            }
            let return_type = param_or(
                &req.query,
                "returntype",
                if is_super { "tpl" } else { "sgstr" },
            );
            let body = if is_super || return_type == "tpl" {
                jobj! {
                    "errornu" => "0",
                    "errordesc" => "OK",
                    "data" => self.config.supernotice_html.as_str(),
                }
            } else {
                jobj! {
                    "errornu" => "0",
                    "errordesc" => "OK",
                    "data" => self.config.notice_text.as_str(),
                    "notice" => self.config.notice_text.as_str(),
                }
            };
            Ok(json_ok(body))
        })())
    }

    pub(super) fn handle_phone_login(&self, req: &HttpRequest) -> HttpResponse {
        let params = req.merged_params_cow();
        if !params.contains_key("userid") && !req.query.contains_key("sign") {
            if params.contains_key("username") || params.contains_key("u") {
                return self.handle_account_auth(req);
            }
            if param_str(&params, "guest") == "1" || params.contains_key("deviceID") {
                return self.handle_guest_auth(req);
            }
        }
        unwrap_resp((|| {
            self.check_mapi_signature(req)?;
            if self.config.strict_sign && req.method == HttpMethod::Post && !req.body.is_empty() {
                return Ok(mapi_sig_err());
            }

            let src: &BTreeMap<String, String> = if self.config.strict_sign {
                &req.query
            } else {
                params.as_ref()
            };
            let user_id = param_trimmed(src, "userid");
            let session_id = param_trimmed(src, "sessionid");
            let uuid = param_first_trimmed(src, &["uuid", "bind"]);
            let plname = param_or(src, "pl", "android");

            if user_id.is_empty() || session_id.is_empty() {
                return Ok(mapi_err(200, "missing userid or sessionid"));
            }

            let derived_pid = derive_pid_from_userid(user_id);
            let fallback_uname = format!("acct_{user_id}");
            let needs_store_check = {
                let store = self.read_store()?;
                !store.username_by_userid.contains_key(user_id)
                    && !store.username_by_pid.contains_key(user_id)
                    && !store.username_by_pid.contains_key(&derived_pid)
            };
            if needs_store_check && self.persisted_account_exists(&derived_pid, &fallback_uname) {
                return Ok(mapi_err(401, "account already exists"));
            }

            let (resp, persisted, is_new) = {
                let mut store = self.write_store()?;
                let now = store.now_secs();
                if self.config.strict_auth_token {
                    let resolved_uid = store
                        .find_account_by_pid(user_id)
                        .map(|a| a.user_id.clone());
                    let valid = store.auth_sessions.get(session_id).is_some_and(|entry| {
                        !entry.is_expired(now)
                            && (entry.user_id == user_id
                                || resolved_uid.as_deref() == Some(entry.user_id.as_str()))
                    });
                    if !valid {
                        return Ok(mapi_err(401, "invalid or expired Platform sessionid"));
                    }
                }

                let auth_exp = store.session_expires_at(now);
                let (pid, new_user_flag, prev_login_time, reg_plosgn, persisted, is_new, old_sid) =
                    if let Some(acct) = store.find_account_by_userid_or_pid_mut(user_id) {
                        let prev = acct.last_login_time;
                        acct.last_login_time = now;
                        acct.login_count += 1;
                        let replaced_sid =
                            std::mem::replace(&mut acct.auth_session_id, session_id.to_string());
                        (
                            acct.pid.clone(),
                            0u64,
                            prev,
                            acct.reg_plosgn,
                            acct.to_persisted(),
                            false,
                            Some(replaced_sid),
                        )
                    } else {
                        let acct = AccountRecord {
                            user_id: user_id.to_string(),
                            pid: derived_pid.clone(),
                            username: fallback_uname,
                            password_salt: String::new(),
                            password_hash: String::new(),
                            is_guest: user_id.starts_with("win32_guest"),
                            device_id: (!uuid.is_empty()).then(|| uuid.to_string()),
                            auth_session_id: session_id.to_string(),
                            created_at: now,
                            last_login_time: now,
                            login_count: 1,
                            reg_plosgn: self.config.default_plosgn,
                        };
                        let p = acct.to_persisted();
                        store.insert_account_with_expiry(acct, auth_exp);
                        (
                            derived_pid,
                            1u64,
                            now,
                            self.config.default_plosgn,
                            p,
                            true,
                            None,
                        )
                    };

                if let Some(prev_sid) = old_sid {
                    if !prev_sid.is_empty() && prev_sid != session_id {
                        store.auth_sessions.remove(&prev_sid);
                    }
                }
                store.record_auth_session(
                    session_id.to_string(),
                    user_id.to_string(),
                    auth_exp,
                    now,
                );
                let cookie_sess =
                    self.issue_cookie_session(&mut store, &pid, user_id, uuid, plname);
                drop(store);

                let mut resp = json_ok(jobj! {
                    "errornu" => "0",
                    "uid" => pid.as_str(),
                    "pid" => pid.as_str(),
                    "errordesc" => "OK(1-0)",
                    "newuser" => new_user_flag,
                    "lastLoginTime" => prev_login_time,
                    "regPlosgn" => reg_plosgn,
                    "env" => "online",
                });
                self.attach_session_cookies(&mut resp, &cookie_sess.session_id);
                (resp, persisted, is_new)
            };
            self.notify_persistence(&persisted, is_new);
            Ok(resp)
        })())
    }

    pub(super) fn handle_loginrole(&self, req: &HttpRequest) -> HttpResponse {
        unwrap_resp((|| {
            self.check_mapi_signature(req)?;
            let pid = param_str(&req.query, "pid");
            let roles: Vec<JsonValue> = self
                .read_store()?
                .roles_by_pid
                .get(pid)
                .map(|l| l.iter().map(RoleSummary::to_json).collect())
                .unwrap_or_default();
            Ok(json_ok(jobj! {
                "root" => jobj! { "role" => roles, "recallOk" => 0 },
                "errornu" => "0",
                "errordesc" => "OK(1-0)",
            }))
        })())
    }

    pub(super) fn handle_gethash(&self, req: &HttpRequest) -> HttpResponse {
        unwrap_resp((|| {
            self.check_mapi_signature(req)?;
            let pid = param_trimmed(&req.query, "pid");
            let uuid = param_trimmed(&req.query, "uuid");
            let plname = param_trimmed_or(&req.query, "pl", "android");
            let group_id = param_first_trimmed(&req.query, &["group_id", "serverID"]);

            if pid.is_empty() {
                return Ok(gethash_err(103, "no user", None));
            }
            let cookies = [
                req.cookie(COOKIE_PHPSESSID),
                req.cookie(COOKIE_GAME_SESSION),
            ];
            if self.config.strict_session && cookies[0].is_none() && cookies[1].is_none() {
                return Ok(gethash_err(102, "session time out", None));
            }

            let (server, qid, plosgn) = {
                let store = self.read_store()?;
                let now = store.now_secs();
                let bound_qid = cookies.into_iter().flatten().find_map(|tok| {
                    let sess = store.cookie_sessions.get(tok)?;
                    (sess.pid == pid && (!self.config.strict_session || !sess.is_expired(now)))
                        .then(|| sess.user_id.clone())
                });
                if self.config.strict_session && bound_qid.is_none() {
                    return Ok(gethash_err(102, "session time out", None));
                }

                let Some(server) = store
                    .servers
                    .iter()
                    .find(|s| s.groupid == group_id || s.group == group_id)
                    .cloned()
                else {
                    return Ok(gethash_err(101, "no group msg", None));
                };
                if server.status == ServerStatus::Maintenance as u8 {
                    return Ok(gethash_err(
                        104,
                        "maintain is open",
                        Some(&server.maintenance_notice),
                    ));
                }

                let acct = store.find_account_by_pid(pid);
                let qid = bound_qid
                    .or_else(|| acct.map(|a| a.user_id.clone()))
                    .unwrap_or_else(|| derive_numeric_userid(pid));
                let plosgn = acct.map_or(self.config.default_plosgn, |a| a.reg_plosgn);
                (server, qid, plosgn)
            };

            let (now, hash) = {
                let mut store = self.write_store()?;
                let now = store.now_secs();
                let nonce = store.next_nonce();
                let hash = md5_hex(format!(
                    "gethash:{pid}:{}:{now}:{uuid}:{nonce}:{}",
                    server.group, self.config.game_hash_secret
                ));
                store.record_issued_hash(
                    IssuedGameHash {
                        hash: hash.clone(),
                        pid: pid.into(),
                        qid: qid.clone(),
                        uuid: uuid.into(),
                        group_id: server.groupid.clone(),
                        server_id: server.group.clone(),
                        timestamp: now,
                        expires_at: now + 600,
                    },
                    now,
                );
                (now, hash)
            };

            Ok(json_ok(jobj! {
                "AMF" => 3,
                "b_fightLog" => 1,
                "canCreateUser" => 1,
                "canPay" => 1,
                "errordesc" => "OK",
                "errornu" => "0",
                "feignRoleId" => derive_feign_role_id(pid, &server.groupid),
                "host" => server.host,
                "mergeServerTime" => server.merge_server_time,
                "offset" => server.offset,
                "openDateTime" => server.open_date_time_str,
                "pid" => pid,
                "plname" => plname,
                "plosgn" => plosgn,
                "port" => server.port,
                "ptype" => 0,
                "qid" => qid,
                "serverID" => server.group,
                "timestamp" => now,
                "uuid" => uuid,
                "hash" => hash,
            }))
        })())
    }

    pub(super) fn handle_auxiliary_phone(&self, req: &HttpRequest, path: &str) -> HttpResponse {
        match path {
            "/phone/platform/getPlatformUserInfo" => self.handle_generic_ok(
                req,
                "success",
                &[(
                    "data",
                    jobj! {
                        "idcardStatus" => 1,
                        "isForceRealName" => 0,
                        "is_fastreg" => 0,
                        "isAdult" => 1,
                        "isBindPhone" => 1,
                        "isConcern" => 0,
                        "isFastUser" => 0,
                    },
                )],
            ),
            "/phone/helper/getagreeversion" => self.handle_generic_ok(
                req,
                "OK",
                &[(
                    "data",
                    jobj! {
                        "status" => 0,
                        "version" => "1.0",
                        "newUserAgree" => "",
                        "newUserPrivacy" => "",
                        "userChildPrivacy" => "",
                    },
                )],
            ),
            "/phone/addiction/getaddiction" | "/phone/addiction/clear" => {
                self.handle_generic_ok(req, "OK", &[("limit_time", JsonValue::from(0))])
            }
            _ => self.handle_generic_ok(req, "OK", &[("data", JsonValue::object())]),
        }
    }

    fn handle_generic_ok(
        &self,
        req: &HttpRequest,
        desc: &str,
        extra: &[(&str, JsonValue)],
    ) -> HttpResponse {
        unwrap_resp((|| {
            self.check_mapi_signature(req)?;
            let mut obj = JsonObject::with_capacity(2 + extra.len());
            obj.insert("errornu", "0");
            obj.insert("errordesc", desc);
            for (k, v) in extra {
                obj.insert(*k, v.clone());
            }
            Ok(json_ok(JsonValue::Object(obj)))
        })())
    }
}
