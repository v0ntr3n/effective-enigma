//! Account & GTSDK Auth endpoints (`/user/register`, `/user/login`, `/user/guest` and `/api/login/*`).

use std::collections::BTreeMap;

use crate::crypto::{generate_password_salt, hash_password_salted, verify_password_salted};
use crate::http::{HttpRequest, HttpResponse};
use crate::json::jobj;
use crate::md5::{
    compute_account_auth_sig, compute_guest_auth_sig, constant_time_eq_hex, md5_hex,
    mint_unpredictable_token,
};
use crate::protocol::{
    derive_numeric_userid, derive_pid_from_userid, AccountRecord, MapiStore, PersistedAccount,
};

use super::{
    json_ok, param_first_trimmed, param_or, param_str, unwrap_resp, MapiService, RouteResult,
};

fn normalize_pass_md5(raw: &str) -> String {
    if raw.len() == 32 && raw.bytes().all(|b| b.is_ascii_hexdigit()) {
        raw.to_ascii_lowercase()
    } else {
        md5_hex(raw)
    }
}

fn auth_err(ret_code: &str, msg: &str) -> HttpResponse {
    json_ok(jobj! {
        "returnCode" => ret_code,
        "errornu" => "1",
        "message" => msg,
        "errordesc" => msg,
    })
}

fn auth_sig_err(msg: &str) -> HttpResponse {
    json_ok(jobj! { "returnCode" => "-3", "message" => msg })
}

fn derive_account_ids(seed: &str) -> (String, String) {
    let uid = derive_numeric_userid(seed);
    let pid = derive_pid_from_userid(&uid);
    (uid, pid)
}

fn mint_sid(store: &mut MapiStore, tag: &str, user_id: &str) -> (i64, String) {
    let (now, nonce) = (store.now_secs(), store.next_nonce());
    let tok = mint_unpredictable_token(&format!("{tag}:{user_id}:{now}:{nonce}"));
    let sid = format!("SID_{}{now}", &tok[..32]);
    (now, sid)
}

fn has_id_collision(store: &MapiStore, pid: &str, user_id: &str) -> bool {
    store.username_by_pid.contains_key(pid) || store.username_by_userid.contains_key(user_id)
}

fn has_account_or_collision(store: &MapiStore, uname_key: &str, pid: &str, user_id: &str) -> bool {
    store.accounts_by_username.contains_key(uname_key) || has_id_collision(store, pid, user_id)
}

struct AuthCredentialsSnapshot {
    is_guest: bool,
    salt: String,
    hash: String,
}

impl AuthCredentialsSnapshot {
    fn from_record(r: &AccountRecord) -> Self {
        Self {
            is_guest: r.is_guest,
            salt: r.password_salt.clone(),
            hash: r.password_hash.clone(),
        }
    }
}

enum AccountReadSnapshot {
    Existing(AuthCredentialsSnapshot),
    IdCollision,
    NotFound(i64),
}

impl MapiService {
    fn build_sdk_auth_response(
        &self,
        store: &mut MapiStore,
        acct: &PersistedAccount,
        ret_code: &str,
        msg: &str,
        display_name: Option<&str>,
        uuid: &str,
    ) -> HttpResponse {
        let cookie_sess =
            self.issue_cookie_session(store, &acct.pid, &acct.user_id, uuid, "android");
        let mut resp = json_ok(jobj! {
            "returnCode" => ret_code,
            "errornu" => "0",
            "errordesc" => "OK",
            "message" => msg,
            "userID" => acct.user_id.as_str(),
            "pid" => acct.pid.as_str(),
            "uid" => acct.pid.as_str(),
            "sessionID" => acct.auth_token.as_str(),
            "token" => acct.auth_token.as_str(),
            "accountName" => display_name.unwrap_or(&acct.username),
            "newuser" => u32::from(ret_code == "2"),
        });
        self.attach_session_cookies(&mut resp, &cookie_sess.session_id);
        resp
    }

    fn insert_regular_account(
        &self,
        store: &mut MapiStore,
        tag: &str,
        username: &str,
        (password_salt, password_hash): (String, String),
        uuid: &str,
        msg: &str,
    ) -> (HttpResponse, PersistedAccount) {
        let (user_id, pid) = derive_account_ids(&username.to_ascii_lowercase());
        let (now, sid) = mint_sid(store, tag, &user_id);
        let acct = AccountRecord {
            user_id,
            pid,
            username: username.to_string(),
            password_salt,
            password_hash,
            is_guest: false,
            device_id: (!uuid.is_empty()).then(|| uuid.to_owned()),
            auth_session_id: sid,
            created_at: now,
            last_login_time: now,
            login_count: 1,
            reg_plosgn: self.config.default_plosgn,
        };
        let persisted = acct.to_persisted();
        let exp = store.session_expires_at(now);
        store.insert_account_with_expiry(acct, exp);
        let resp = self.build_sdk_auth_response(store, &persisted, "2", msg, Some(username), uuid);
        (resp, persisted)
    }

    fn insert_guest_account(
        &self,
        store: &mut MapiStore,
        device_id: &str,
    ) -> (HttpResponse, PersistedAccount) {
        let guest_uname = format!("guest_{}", &md5_hex(device_id)[..12]);
        let (user_id, pid) = derive_account_ids(&format!("guest:{device_id}"));
        let (now, sid) = mint_sid(store, "guest_new", &user_id);
        let acct = AccountRecord {
            user_id,
            pid,
            username: guest_uname,
            password_salt: String::new(),
            password_hash: String::new(),
            is_guest: true,
            device_id: Some(device_id.to_string()),
            auth_session_id: sid,
            created_at: now,
            last_login_time: now,
            login_count: 1,
            reg_plosgn: self.config.default_plosgn,
        };
        let persisted = acct.to_persisted();
        let exp = store.session_expires_at(now);
        store.insert_account_with_expiry(acct, exp);
        let resp = self.build_sdk_auth_response(
            store,
            &persisted,
            "2",
            "Guest created",
            Some("Guest"),
            device_id,
        );
        (resp, persisted)
    }

    fn sign_in_existing_in_store(
        &self,
        store: &mut MapiStore,
        uname_key: &str,
        tag: &str,
        display_name_override: Option<&str>,
        uuid: &str,
    ) -> Option<(HttpResponse, PersistedAccount)> {
        let (prev_sid, user_id) = {
            let ex = store.accounts_by_username.get(uname_key)?;
            (ex.auth_session_id.clone(), ex.user_id.clone())
        };
        let (now, sid) = mint_sid(store, tag, &user_id);
        let expires_at = store.session_expires_at(now);
        if !prev_sid.is_empty() && prev_sid != sid {
            store.auth_sessions.remove(&prev_sid);
        }
        store.record_auth_session(sid.clone(), user_id, expires_at, now);
        let acct_mut = store.accounts_by_username.get_mut(uname_key)?;
        acct_mut.auth_session_id = sid;
        acct_mut.last_login_time = now;
        acct_mut.login_count += 1;
        let persisted = acct_mut.to_persisted();
        let resp =
            self.build_sdk_auth_response(store, &persisted, "1", "OK", display_name_override, uuid);
        Some((resp, persisted))
    }

    fn verify_platform_sig(
        &self,
        params: &BTreeMap<String, String>,
        missing_msg: &str,
        invalid_msg: &str,
        expected_sig: impl FnOnce() -> String,
    ) -> RouteResult<()> {
        if !self.config.strict_auth_sig && !params.contains_key("sig") {
            return Ok(());
        }
        let Some(sig) = params.get("sig") else {
            return Err(auth_sig_err(missing_msg));
        };
        if !constant_time_eq_hex(sig, &expected_sig()) {
            return Err(auth_sig_err(invalid_msg));
        }
        Ok(())
    }

    fn snapshot_account_for_auth(
        &self,
        uname_key: &str,
        derived_pid: &str,
        derived_user_id: &str,
    ) -> RouteResult<AccountReadSnapshot> {
        let store = self.read_store()?;
        if let Some(existing) = store.accounts_by_username.get(uname_key) {
            return Ok(AccountReadSnapshot::Existing(
                AuthCredentialsSnapshot::from_record(existing),
            ));
        }
        if has_id_collision(&store, derived_pid, derived_user_id) {
            return Ok(AccountReadSnapshot::IdCollision);
        }
        Ok(AccountReadSnapshot::NotFound(store.now_secs()))
    }

    fn verify_and_commit_existing_login(
        &self,
        uname_key: &str,
        pass_md5: &str,
        snap: &AuthCredentialsSnapshot,
    ) -> RouteResult {
        if snap.is_guest
            || snap.salt.is_empty()
            || snap.hash.is_empty()
            || !verify_password_salted(&snap.salt, &snap.hash, pass_md5)
        {
            return Ok(auth_err("-1", "Invalid username or password"));
        }
        let (resp, persisted) = {
            let mut store = self.write_store()?;
            let Some(curr) = store.accounts_by_username.get(uname_key) else {
                return Ok(auth_err("-1", "Account does not exist"));
            };
            if curr.is_guest || curr.password_salt != snap.salt || curr.password_hash != snap.hash {
                return Ok(auth_err("-1", "Invalid username or password"));
            }
            let Some(signed_in) =
                self.sign_in_existing_in_store(&mut store, uname_key, "acct", None, "")
            else {
                return Ok(auth_err("-1", "Account does not exist"));
            };
            signed_in
        };
        self.notify_persistence(&persisted, false);
        Ok(resp)
    }

    pub(super) fn handle_account_auth(&self, req: &HttpRequest) -> HttpResponse {
        unwrap_resp((|| {
            let params = req.merged_params_cow();
            let username = param_first_trimmed(&params, &["u", "username"]);
            let raw_pass = params
                .get("p")
                .cloned()
                .or_else(|| params.get("password").map(md5_hex))
                .unwrap_or_default();
            if username.is_empty() || raw_pass.is_empty() {
                return Ok(auth_err("-1", "Missing username or password"));
            }
            let pass_md5 = normalize_pass_md5(&raw_pass);
            let ts = param_or(&params, "timestamp", "0");
            let gid = param_or(&params, "gameID", &self.config.gtsdk_game_id);
            self.verify_platform_sig(
                &params,
                "Missing Platform signature",
                "Invalid Platform signature",
                || compute_account_auth_sig(&self.config.auth_secret, gid, username, &pass_md5, ts),
            )?;

            let uname_key = username.to_ascii_lowercase();
            let (derived_uid, derived_pid) = derive_account_ids(&uname_key);

            let snap_now =
                match self.snapshot_account_for_auth(&uname_key, &derived_pid, &derived_uid)? {
                    AccountReadSnapshot::Existing(snap) => {
                        return self.verify_and_commit_existing_login(&uname_key, &pass_md5, &snap);
                    }
                    AccountReadSnapshot::IdCollision => {
                        return Ok(auth_err("-1", "Invalid username or password"));
                    }
                    AccountReadSnapshot::NotFound(now) => now,
                };

            if !self.config.auto_register_on_account_login {
                return Ok(auth_err("-1", "Account does not exist"));
            }
            if self.persisted_account_exists(&derived_pid, username) {
                return Ok(auth_err("-1", "Invalid username or password"));
            }

            let pre_salt = generate_password_salt(&derived_pid, snap_now, 0);
            let pre_hash = hash_password_salted(&pre_salt, &pass_md5);

            enum CommitAutoReg {
                Created(HttpResponse, Box<PersistedAccount>),
                Raced(AuthCredentialsSnapshot),
                Conflict,
            }

            let outcome = {
                let mut store = self.write_store()?;
                if let Some(raced) = store.accounts_by_username.get(&uname_key) {
                    CommitAutoReg::Raced(AuthCredentialsSnapshot::from_record(raced))
                } else if has_id_collision(&store, &derived_pid, &derived_uid) {
                    CommitAutoReg::Conflict
                } else {
                    let (resp, persisted) = self.insert_regular_account(
                        &mut store,
                        "acct_new",
                        username,
                        (pre_salt, pre_hash),
                        "",
                        "Account registered and signed in",
                    );
                    CommitAutoReg::Created(resp, Box::new(persisted))
                }
            };

            match outcome {
                CommitAutoReg::Created(resp, persisted) => {
                    self.notify_persistence(&persisted, true);
                    Ok(resp)
                }
                CommitAutoReg::Raced(snap) => {
                    self.verify_and_commit_existing_login(&uname_key, &pass_md5, &snap)
                }
                CommitAutoReg::Conflict => Ok(auth_err("-1", "Invalid username or password")),
            }
        })())
    }

    pub(super) fn handle_register(&self, req: &HttpRequest) -> HttpResponse {
        unwrap_resp((|| {
            let params = req.merged_params_cow();
            let username = param_first_trimmed(&params, &["username", "u"]);
            let raw_pw = params
                .get("password")
                .or_else(|| params.get("p"))
                .map_or("", String::as_str);
            if !(3..=64).contains(&username.len()) || raw_pw.is_empty() {
                return Ok(auth_err(
                    "-1",
                    "Username (3..64 chars) and password are required",
                ));
            }

            let pass_md5 = normalize_pass_md5(raw_pw);
            let uname_key = username.to_ascii_lowercase();
            let (user_id, pid) = derive_account_ids(&uname_key);

            let snap_now = {
                let store = self.read_store()?;
                if has_account_or_collision(&store, &uname_key, &pid, &user_id) {
                    return Ok(auth_err("-2", "Username already exists"));
                }
                store.now_secs()
            };
            if self.persisted_account_exists(&pid, username) {
                return Ok(auth_err("-2", "Username already exists"));
            }

            let salt = generate_password_salt(&pid, snap_now, 0);
            let password_hash = hash_password_salted(&salt, &pass_md5);
            let uuid = param_str(&params, "uuid");

            let (resp, persisted) = {
                let mut store = self.write_store()?;
                if has_account_or_collision(&store, &uname_key, &pid, &user_id) {
                    return Ok(auth_err("-2", "Username already exists"));
                }
                self.insert_regular_account(
                    &mut store,
                    "reg",
                    username,
                    (salt, password_hash),
                    uuid,
                    "Registered",
                )
            };
            self.notify_persistence(&persisted, true);
            Ok(resp)
        })())
    }

    pub(super) fn handle_guest_auth(&self, req: &HttpRequest) -> HttpResponse {
        unwrap_resp((|| {
            let params = req.merged_params_cow();
            let device_id = param_first_trimmed(&params, &["deviceID", "uuid"]);
            if device_id.is_empty() {
                return Ok(auth_err("-1", "Missing deviceID"));
            }
            let ts = param_or(&params, "timestamp", "0");
            let gid = param_or(&params, "gameID", &self.config.gtsdk_game_id);
            self.verify_platform_sig(
                &params,
                "Missing Platform guest signature",
                "Invalid Platform guest signature",
                || compute_guest_auth_sig(&self.config.auth_secret, gid, device_id, ts),
            )?;

            let (resp, persisted, is_new) = {
                let mut store = self.write_store()?;
                if let Some(existing_uid) = store.guest_userid_by_device.get(device_id).cloned() {
                    let Some(uname_key) = store.username_by_userid.get(&existing_uid).cloned()
                    else {
                        return Ok(HttpResponse::text(500, "guest username index mismatch"));
                    };
                    let Some((resp, persisted)) = self.sign_in_existing_in_store(
                        &mut store,
                        &uname_key,
                        "guest",
                        Some("Guest"),
                        device_id,
                    ) else {
                        return Ok(HttpResponse::text(500, "guest account index mismatch"));
                    };
                    (resp, persisted, false)
                } else {
                    let (resp, persisted) = self.insert_guest_account(&mut store, device_id);
                    (resp, persisted, true)
                }
            };
            self.notify_persistence(&persisted, is_new);
            Ok(resp)
        })())
    }
}
