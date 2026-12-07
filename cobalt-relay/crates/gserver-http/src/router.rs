//! HTTP router & handler for GServer (`vnsg2`) MAPI (`/phone/*`), GTSDK Auth (`/api/login/*`), and `/admin/*`.

use std::collections::BTreeMap;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::{Arc, RwLock};
use std::time::Instant;

use crate::crypto::{generate_password_salt, hash_password_salted};
use crate::http::{HttpHandler, HttpMethod, HttpRequest, HttpResponse};
use crate::json::{jobj, JsonObject, JsonValue};
use crate::md5::{
    compute_account_auth_sig, compute_guest_auth_sig, constant_time_eq_hex, md5_hex,
    verify_mapi_query_signature,
};
use crate::protocol::{
    build_version_lua, build_version_response, derive_feign_role_id, derive_numeric_userid,
    derive_pid_from_userid, AccountPersistence, AccountRecord, GameServerEntry, HttpCookieSession,
    IssuedGameHash, MapiStore, PersistedAccount, RoleSummary, ServerConfig, ServerStatus,
    VersionPolicy, COOKIE_GAME_SESSION, COOKIE_PHPSESSID,
};

fn normalize_pass_md5(raw: &str) -> String {
    if raw.len() == 32 && raw.bytes().all(|b| b.is_ascii_hexdigit()) {
        raw.to_ascii_lowercase()
    } else {
        md5_hex(raw)
    }
}

fn auth_err(ret_code: &str, msg: &str) -> HttpResponse {
    HttpResponse::json(200, &jobj! { "returnCode" => ret_code, "errornu" => "1", "message" => msg, "errordesc" => msg })
}

fn gethash_err(code: u32, desc: &str, notice: Option<&str>) -> HttpResponse {
    let mut v = jobj! { "errornu" => code.to_string(), "err_code" => code, "errordesc" => desc, "err_desc" => desc };
    if let (Some(n), JsonValue::Object(ref mut o)) = (notice, &mut v) {
        o.insert("notice", n);
    }
    HttpResponse::json(200, &v)
}

pub struct MapiService {
    config: ServerConfig,
    store: RwLock<MapiStore>,
    persistence: RwLock<Option<Arc<dyn AccountPersistence>>>,
    started_at: Instant,
    total_requests: AtomicU64,
}

impl MapiService {
    pub fn new(config: ServerConfig) -> Self {
        let store = MapiStore::new(&config);
        Self { config, store: RwLock::new(store), persistence: RwLock::new(None), started_at: Instant::now(), total_requests: AtomicU64::new(0) }
    }

    pub fn config(&self) -> &ServerConfig { &self.config }

    pub fn set_persistence(&self, backend: Arc<dyn AccountPersistence>) {
        if let Ok(mut guard) = self.persistence.write() { *guard = Some(backend); }
    }

    fn persistence_backend(&self) -> Option<Arc<dyn AccountPersistence>> {
        self.persistence.read().ok().and_then(|g| g.clone())
    }

    fn notify_persistence(&self, persisted: &PersistedAccount, is_new: bool) {
        if let Some(backend) = self.persistence_backend() {
            let _ = if is_new { backend.on_account_created(persisted) } else { backend.on_account_login(persisted) };
        }
    }

    pub fn hydrate_account(&self, acct: PersistedAccount) {
        let Ok(mut guard) = self.store.write() else { return; };
        if guard.find_account_by_pid(&acct.pid).is_some_and(|ex| acct.password_hash.is_none() && !ex.password_hash.is_empty()) {
            return;
        }
        guard.insert_account(AccountRecord {
            user_id: acct.user_id, pid: acct.pid, username: acct.username,
            password_salt: acct.password_salt.unwrap_or_default(),
            password_hash: acct.password_hash.unwrap_or_default(),
            is_guest: acct.is_guest, device_id: acct.device_id, auth_session_id: acct.auth_token,
            created_at: acct.created_at, last_login_time: acct.last_login_time,
            login_count: acct.login_count, reg_plosgn: acct.reg_plosgn,
        });
    }

    pub fn get_account_snapshot_by_pid(&self, pid: &str) -> Option<PersistedAccount> {
        self.store.read().ok()?.find_account_by_pid(pid).map(AccountRecord::to_persisted)
    }

    pub fn set_mock_time(&self, unix_secs: Option<i64>) {
        if let Ok(mut guard) = self.store.write() { guard.mock_now_secs = unix_secs; }
    }

    pub fn set_version_policy(&self, policy: VersionPolicy) {
        if let Ok(mut guard) = self.store.write() { guard.version_policy = policy; }
    }

    pub fn upsert_server(&self, entry: GameServerEntry) {
        if let Ok(mut guard) = self.store.write() {
            if let Some(ex) = guard.servers.iter_mut().find(|s| s.groupid == entry.groupid) {
                *ex = entry;
            } else {
                guard.servers.push(entry);
            }
        }
    }

    pub fn set_roles_for_pid(&self, pid: impl Into<String>, roles: Vec<RoleSummary>) {
        if let Ok(mut guard) = self.store.write() { guard.roles_by_pid.insert(pid.into(), roles); }
    }

    pub fn verify_issued_game_hash(&self, hash: &str, pid: &str) -> Option<IssuedGameHash> {
        let guard = self.store.read().ok()?;
        let ticket = guard.issued_hashes.get(hash)?;
        (ticket.pid == pid && guard.now_secs() <= ticket.expires_at).then(|| ticket.clone())
    }

    pub fn consume_issued_game_hash(
        &self,
        hash: &str,
        pid: &str,
        qid: Option<&str>,
        server_id: Option<&str>,
        uuid: Option<&str>,
    ) -> Option<IssuedGameHash> {
        let mut guard = self.store.write().ok()?;
        let now = guard.now_secs();
        let ticket = guard.issued_hashes.get(hash)?.clone();
        if now > ticket.expires_at
            || ticket.pid != pid
            || (!ticket.qid.is_empty() && qid != Some(ticket.qid.as_str()))
            || !server_id.is_some_and(|sid| sid == ticket.server_id || sid == ticket.group_id)
            || (!ticket.uuid.is_empty() && uuid != Some(ticket.uuid.as_str()))
            || (ticket.uuid.is_empty() && uuid.is_some_and(|u| !u.is_empty()))
        {
            return None;
        }
        guard.issued_hashes.remove(hash)
    }

    fn check_mapi_signature(&self, req: &HttpRequest) -> Result<(), HttpResponse> {
        if !self.config.strict_sign && !req.query.contains_key("sign") {
            return Ok(());
        }
        if verify_mapi_query_signature(&req.raw_query, &self.config.accepted_app_keys) {
            Ok(())
        } else {
            Err(HttpResponse::json(200, &jobj! { "errornu" => "1", "err_code" => 403, "errordesc" => "invalid signature" }))
        }
    }

    fn issue_cookie_session(&self, store: &mut MapiStore, pid: &str, user_id: &str, uuid: &str, plname: &str) -> HttpCookieSession {
        let (now, nonce) = (store.now_secs(), store.next_nonce());
        let session_id = md5_hex(format!("gserver_sess:{pid}:{user_id}:{uuid}:{now}:{nonce}"));
        let sess = HttpCookieSession {
            session_id: session_id.clone(), pid: pid.into(), user_id: user_id.into(),
            uuid: uuid.into(), plname: plname.into(), created_at: now, expires_at: now + self.config.session_ttl_secs,
        };
        store.cookie_sessions.insert(session_id, sess.clone());
        sess
    }

    fn attach_session_cookies(&self, resp: &mut HttpResponse, session_id: &str) {
        let max_age = (self.config.session_ttl_secs > 0).then_some(self.config.session_ttl_secs as u64);
        resp.add_cookie(COOKIE_PHPSESSID, session_id, max_age);
        resp.add_cookie(COOKIE_GAME_SESSION, session_id, max_age);
    }

    #[allow(clippy::too_many_arguments)]
    fn build_sdk_auth_response(
        &self,
        store: &mut MapiStore,
        ret_code: &str,
        msg: &str,
        user_id: &str,
        pid: &str,
        sid: &str,
        account_name: &str,
        new_user: u32,
        uuid: &str,
    ) -> HttpResponse {
        let cookie_sess = self.issue_cookie_session(store, pid, user_id, uuid, "android");
        let mut resp = HttpResponse::json(200, &jobj! {
            "returnCode" => ret_code, "errornu" => "0", "errordesc" => "OK", "message" => msg,
            "userID" => user_id, "pid" => pid, "uid" => pid, "sessionID" => sid,
            "token" => sid, "accountName" => account_name, "newuser" => new_user,
        });
        self.attach_session_cookies(&mut resp, &cookie_sess.session_id);
        resp
    }

    fn sign_in_existing_in_store(
        &self,
        store: &mut MapiStore,
        uname_key: &str,
        tag: &str,
        display_name_override: Option<&str>,
        uuid: &str,
    ) -> Option<(HttpResponse, PersistedAccount)> {
        let existing = store.accounts_by_username.get(uname_key)?.clone();
        let (now, nonce) = (store.now_secs(), store.next_nonce());
        let sid = format!("SID_{}{now}", md5_hex(format!("{tag}:{}:{now}:{nonce}", existing.user_id)));
        store.auth_sessions.insert(sid.clone(), existing.user_id.clone());
        let persisted = if let Some(acct_mut) = store.accounts_by_username.get_mut(uname_key) {
            acct_mut.auth_session_id = sid.clone();
            acct_mut.last_login_time = now;
            acct_mut.login_count += 1;
            acct_mut.to_persisted()
        } else {
            existing.to_persisted()
        };
        let resp = self.build_sdk_auth_response(
            store, "1", "OK", &existing.user_id, &existing.pid, &sid,
            display_name_override.unwrap_or(&existing.username), 0, uuid,
        );
        Some((resp, persisted))
    }

    fn handle_admin_status(&self) -> HttpResponse {
        let Ok(guard) = self.store.read() else { return HttpResponse::text(500, "store lock poisoned"); };
        HttpResponse::json(200, &jobj! {
            "status" => "ok", "service" => "gserver-http", "game" => "vnsg2", "sdk_version" => "0.10.41",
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
        })
    }

    fn handle_admin_verify_hash(&self, req: &HttpRequest) -> HttpResponse {
        let params = req.merged_params();
        let hash = params.get("hash").map_or("", String::as_str);
        let pid = params.get("pid").map_or("", String::as_str);
        let body = match self.verify_issued_game_hash(hash, pid) {
            Some(t) => jobj! { "valid" => true, "errornu" => "0", "pid" => t.pid, "qid" => t.qid, "serverID" => t.server_id, "group_id" => t.group_id, "timestamp" => t.timestamp },
            None => jobj! { "valid" => false, "errornu" => "1" },
        };
        HttpResponse::json(200, &body)
    }

    fn handle_applereview(&self, req: &HttpRequest) -> HttpResponse {
        if let Err(resp) = self.check_mapi_signature(req) { return resp; }
        let ip = req.remote_addr.map_or_else(|| "127.0.0.1".into(), |a| a.ip().to_string());
        HttpResponse::json(200, &jobj! { "ret" => 404, "msg" => "no data", "applereview" => 0, "ip" => ip, "errornu" => "0", "errordesc" => "OK" })
    }

    fn handle_getversion(&self, req: &HttpRequest) -> HttpResponse {
        if let Err(resp) = self.check_mapi_signature(req) { return resp; }
        let Ok(guard) = self.store.read() else { return HttpResponse::text(500, "store lock poisoned"); };
        HttpResponse::json(200, &build_version_response(&guard.version_policy, req.query.get("packageVersion").map(String::as_str), req.query.get("scriptVersion").map(String::as_str)))
    }

    fn handle_version_lua(&self) -> HttpResponse {
        let Ok(guard) = self.store.read() else { return HttpResponse::text(500, "store lock poisoned"); };
        HttpResponse::text(200, build_version_lua(&guard.version_policy))
    }

    fn handle_serverlist(&self, req: &HttpRequest) -> HttpResponse {
        if let Err(resp) = self.check_mapi_signature(req) { return resp; }
        let Ok(guard) = self.store.read() else { return HttpResponse::text(500, "store lock poisoned"); };
        let items: Vec<JsonValue> = guard.servers.iter().map(GameServerEntry::to_json).collect();
        HttpResponse::json(200, &jobj! {
            "errornu" => "0", "errordesc" => "OK",
            "root" => jobj! {
                "item" => items,
                "notice" => jobj! {
                    "open" => u64::from(self.config.serverlist_notice_open),
                    "desc" => self.config.serverlist_notice_desc.as_str(),
                    "url" => self.config.serverlist_notice_url.as_str(),
                },
            },
        })
    }

    fn handle_notice(&self, req: &HttpRequest, is_super: bool) -> HttpResponse {
        if let Err(resp) = self.check_mapi_signature(req) { return resp; }
        if req.query.get("format").map(String::as_str) == Some("html") {
            return HttpResponse::html(200, self.config.supernotice_html.clone());
        }
        let return_type = req.query.get("returntype").map_or(if is_super { "tpl" } else { "sgstr" }, String::as_str);
        let body = if is_super || return_type == "tpl" {
            jobj! { "errornu" => "0", "errordesc" => "OK", "data" => self.config.supernotice_html.as_str() }
        } else {
            jobj! { "errornu" => "0", "errordesc" => "OK", "data" => self.config.notice_text.as_str(), "notice" => self.config.notice_text.as_str() }
        };
        HttpResponse::json(200, &body)
    }

    fn handle_account_auth(&self, req: &HttpRequest) -> HttpResponse {
        let params = req.merged_params();
        let username = params.get("u").or_else(|| params.get("username")).map_or("", |s| s.trim());
        let raw_pass = params.get("p").cloned().or_else(|| params.get("password").map(md5_hex)).unwrap_or_default();
        let timestamp = params.get("timestamp").map_or("0", String::as_str);
        let game_id = params.get("gameID").map_or(self.config.gtsdk_game_id.as_str(), String::as_str);

        if username.is_empty() || raw_pass.is_empty() {
            return auth_err("-1", "Missing username or password");
        }
        let pass_md5 = normalize_pass_md5(&raw_pass);
        if self.config.strict_auth_sig || params.contains_key("sig") {
            let Some(sig) = params.get("sig") else {
                return HttpResponse::json(200, &jobj! { "returnCode" => "-3", "message" => "Missing Platform signature" });
            };
            if !constant_time_eq_hex(sig, &compute_account_auth_sig(&self.config.auth_secret, game_id, username, &pass_md5, timestamp)) {
                return HttpResponse::json(200, &jobj! { "returnCode" => "-3", "message" => "Invalid Platform signature" });
            }
        }

        let uname_key = username.to_ascii_lowercase();
        let derived_user_id = derive_numeric_userid(&uname_key);
        let derived_pid = derive_pid_from_userid(&derived_user_id);

        let try_existing = |store: &mut MapiStore| -> Option<Result<(HttpResponse, PersistedAccount), HttpResponse>> {
            if let Some(existing) = store.accounts_by_username.get(&uname_key) {
                if !existing.verify_password_md5(&pass_md5) {
                    return Some(Err(auth_err("-1", "Invalid username or password")));
                }
                return self.sign_in_existing_in_store(store, &uname_key, "acct", None, "").map(Ok);
            }
            if store.username_by_pid.contains_key(&derived_pid) || store.username_by_userid.contains_key(&derived_user_id) {
                return Some(Err(auth_err("-1", "Invalid username or password")));
            }
            None
        };

        {
            let Ok(mut store) = self.store.write() else { return HttpResponse::text(500, "store lock poisoned"); };
            if let Some(res) = try_existing(&mut store) {
                drop(store);
                return match res {
                    Ok((resp, persisted)) => { self.notify_persistence(&persisted, false); resp }
                    Err(err_resp) => err_resp,
                };
            }
        }

        if !self.config.auto_register_on_account_login {
            return auth_err("-1", "Account does not exist");
        }
        if self.persistence_backend().is_some_and(|b| b.account_exists_by_pid_or_username(&derived_pid, username)) {
            return auth_err("-1", "Invalid username or password");
        }

        let (resp, persisted, is_new) = {
            let Ok(mut store) = self.store.write() else { return HttpResponse::text(500, "store lock poisoned"); };
            if let Some(res) = try_existing(&mut store) {
                match res {
                    Ok((r, p)) => (r, p, false),
                    Err(err_resp) => return err_resp,
                }
            } else {
                let (now, nonce) = (store.now_secs(), store.next_nonce());
                let sid = format!("SID_{}{now}", md5_hex(format!("acct_new:{derived_user_id}:{now}:{nonce}")));
                let salt = generate_password_salt(&derived_pid, now, nonce);
                let acct = AccountRecord {
                    user_id: derived_user_id.clone(), pid: derived_pid.clone(), username: username.to_string(),
                    password_salt: salt.clone(), password_hash: hash_password_salted(&salt, &pass_md5),
                    is_guest: false, device_id: None, auth_session_id: sid.clone(),
                    created_at: now, last_login_time: now, login_count: 1, reg_plosgn: self.config.default_plosgn,
                };
                let persisted = acct.to_persisted();
                store.insert_account(acct);
                let resp = self.build_sdk_auth_response(&mut store, "2", "Account registered and signed in", &derived_user_id, &derived_pid, &sid, username, 1, "");
                (resp, persisted, true)
            }
        };
        self.notify_persistence(&persisted, is_new);
        resp
    }

    fn handle_register(&self, req: &HttpRequest) -> HttpResponse {
        let params = req.merged_params();
        let username = params.get("username").or_else(|| params.get("u")).map_or("", |s| s.trim());
        let raw_pw = params.get("password").or_else(|| params.get("p")).cloned().unwrap_or_default();
        if !(3..=64).contains(&username.len()) || raw_pw.is_empty() {
            return auth_err("-1", "Username (3..64 chars) and password are required");
        }

        let pass_md5 = normalize_pass_md5(&raw_pw);
        let uname_key = username.to_ascii_lowercase();
        let user_id = derive_numeric_userid(&uname_key);
        let pid = derive_pid_from_userid(&user_id);

        if self.persistence_backend().is_some_and(|b| b.account_exists_by_pid_or_username(&pid, username)) {
            return auth_err("-2", "Username already exists");
        }

        let uuid = params.get("uuid").cloned().unwrap_or_default();
        let (resp, persisted) = {
            let Ok(mut store) = self.store.write() else { return HttpResponse::text(500, "store lock poisoned"); };
            if store.accounts_by_username.contains_key(&uname_key)
                || store.username_by_pid.contains_key(&pid)
                || store.username_by_userid.contains_key(&user_id)
            {
                return auth_err("-2", "Username already exists");
            }
            let (now, nonce) = (store.now_secs(), store.next_nonce());
            let sid = format!("SID_{}{now}", md5_hex(format!("reg:{user_id}:{now}:{nonce}")));
            let salt = generate_password_salt(&pid, now, nonce);
            let acct = AccountRecord {
                user_id: user_id.clone(), pid: pid.clone(), username: username.to_string(),
                password_salt: salt.clone(), password_hash: hash_password_salted(&salt, &pass_md5),
                is_guest: false, device_id: (!uuid.is_empty()).then(|| uuid.clone()), auth_session_id: sid.clone(),
                created_at: now, last_login_time: now, login_count: 1, reg_plosgn: self.config.default_plosgn,
            };
            let persisted = acct.to_persisted();
            store.insert_account(acct);
            let resp = self.build_sdk_auth_response(&mut store, "2", "Registered", &user_id, &pid, &sid, username, 1, &uuid);
            (resp, persisted)
        };
        self.notify_persistence(&persisted, true);
        resp
    }

    fn handle_guest_auth(&self, req: &HttpRequest) -> HttpResponse {
        let params = req.merged_params();
        let device_id = params.get("deviceID").or_else(|| params.get("uuid")).map_or("", |s| s.trim());
        let timestamp = params.get("timestamp").map_or("0", String::as_str);
        let game_id = params.get("gameID").map_or(self.config.gtsdk_game_id.as_str(), String::as_str);

        if device_id.is_empty() {
            return auth_err("-1", "Missing deviceID");
        }
        if self.config.strict_auth_sig || params.contains_key("sig") {
            let Some(sig) = params.get("sig") else {
                return HttpResponse::json(200, &jobj! { "returnCode" => "-3", "message" => "Missing Platform guest signature" });
            };
            if !constant_time_eq_hex(sig, &compute_guest_auth_sig(&self.config.auth_secret, game_id, device_id, timestamp)) {
                return HttpResponse::json(200, &jobj! { "returnCode" => "-3", "message" => "Invalid Platform guest signature" });
            }
        }

        let (resp, persisted, is_new) = {
            let Ok(mut store) = self.store.write() else { return HttpResponse::text(500, "store lock poisoned"); };
            if let Some(existing_uid) = store.guest_userid_by_device.get(device_id).cloned() {
                let Some(uname_key) = store.username_by_userid.get(&existing_uid).cloned() else {
                    return HttpResponse::text(500, "guest username index mismatch");
                };
                let Some((resp, persisted)) = self.sign_in_existing_in_store(&mut store, &uname_key, "guest", Some("Guest"), device_id) else {
                    return HttpResponse::text(500, "guest account index mismatch");
                };
                (resp, persisted, false)
            } else {
                let (now, nonce) = (store.now_secs(), store.next_nonce());
                let guest_uname = format!("guest_{}", &md5_hex(device_id)[..12]);
                let user_id = derive_numeric_userid(&format!("guest:{device_id}"));
                let pid = derive_pid_from_userid(&user_id);
                let sid = format!("SID_{}{now}", md5_hex(format!("guest_new:{user_id}:{now}:{nonce}")));
                let acct = AccountRecord {
                    user_id: user_id.clone(), pid: pid.clone(), username: guest_uname,
                    password_salt: String::new(), password_hash: String::new(), is_guest: true,
                    device_id: Some(device_id.to_string()), auth_session_id: sid.clone(),
                    created_at: now, last_login_time: now, login_count: 1, reg_plosgn: self.config.default_plosgn,
                };
                let persisted = acct.to_persisted();
                store.insert_account(acct);
                let resp = self.build_sdk_auth_response(&mut store, "2", "Guest created", &user_id, &pid, &sid, "Guest", 1, device_id);
                (resp, persisted, true)
            }
        };
        self.notify_persistence(&persisted, is_new);
        resp
    }

    fn handle_phone_login(&self, req: &HttpRequest) -> HttpResponse {
        let params = req.merged_params();
        if !params.contains_key("userid") && !req.query.contains_key("sign") {
            if params.contains_key("username") || params.contains_key("u") { return self.handle_account_auth(req); }
            if params.get("guest").map(String::as_str) == Some("1") || params.contains_key("deviceID") { return self.handle_guest_auth(req); }
        }
        if let Err(resp) = self.check_mapi_signature(req) { return resp; }
        if self.config.strict_sign && req.method == HttpMethod::Post && !req.body.is_empty() {
            return HttpResponse::json(200, &jobj! { "errornu" => "1", "err_code" => 403, "errordesc" => "invalid signature" });
        }

        let src = if self.config.strict_sign { &req.query } else { &params };
        let user_id = src.get("userid").map_or("", |s| s.trim());
        let session_id = src.get("sessionid").map_or("", |s| s.trim());
        let uuid = src.get("uuid").or_else(|| src.get("bind")).map_or("", |s| s.trim());
        let plname = src.get("pl").map_or("android", String::as_str);

        if user_id.is_empty() || session_id.is_empty() {
            return HttpResponse::json(200, &jobj! { "errornu" => "1", "errordesc" => "missing userid or sessionid" });
        }

        let derived_pid = derive_pid_from_userid(user_id);
        let fallback_uname = format!("acct_{user_id}");
        let needs_store_check = {
            let Ok(store) = self.store.read() else { return HttpResponse::text(500, "store lock poisoned"); };
            !store.username_by_userid.contains_key(user_id)
                && !store.username_by_pid.contains_key(user_id)
                && !store.username_by_pid.contains_key(&derived_pid)
        };
        if needs_store_check && self.persistence_backend().is_some_and(|b| b.account_exists_by_pid_or_username(&derived_pid, &fallback_uname)) {
            return HttpResponse::json(401, &jobj! { "errornu" => "1", "errordesc" => "account already exists" });
        }

        let (resp, persisted, is_new) = {
            let Ok(mut store) = self.store.write() else { return HttpResponse::text(500, "store lock poisoned"); };
            if self.config.strict_auth_token {
                let resolved_uid = store.find_account_by_pid(user_id).map(|a| a.user_id.clone());
                let valid = store.auth_sessions.get(session_id).is_some_and(|b| b == user_id || resolved_uid.as_deref() == Some(b.as_str()));
                if !valid {
                    return HttpResponse::json(401, &jobj! { "errornu" => "1", "errordesc" => "invalid or expired Platform sessionid" });
                }
            }

            let now = store.now_secs();
            let (pid, new_user_flag, prev_login_time, reg_plosgn, persisted, is_new) =
                if let Some(acct) = store.find_account_by_userid_or_pid_mut(user_id) {
                    let prev = acct.last_login_time;
                    acct.last_login_time = now;
                    acct.login_count += 1;
                    acct.auth_session_id = session_id.to_string();
                    (acct.pid.clone(), 0u64, prev, acct.reg_plosgn, acct.to_persisted(), false)
                } else {
                    let acct = AccountRecord {
                        user_id: user_id.to_string(), pid: derived_pid.clone(), username: fallback_uname,
                        password_salt: String::new(), password_hash: String::new(),
                        is_guest: user_id.starts_with("win32_guest"),
                        device_id: (!uuid.is_empty()).then(|| uuid.to_string()),
                        auth_session_id: session_id.to_string(),
                        created_at: now, last_login_time: now, login_count: 1, reg_plosgn: self.config.default_plosgn,
                    };
                    let p = acct.to_persisted();
                    store.insert_account(acct);
                    (derived_pid, 1u64, now, self.config.default_plosgn, p, true)
                };

            store.auth_sessions.insert(session_id.to_string(), user_id.to_string());
            let cookie_sess = self.issue_cookie_session(&mut store, &pid, user_id, uuid, plname);
            let mut resp = HttpResponse::json(200, &jobj! {
                "errornu" => "0", "uid" => pid.as_str(), "pid" => pid.as_str(), "errordesc" => "OK(1-0)",
                "newuser" => new_user_flag, "lastLoginTime" => prev_login_time, "regPlosgn" => reg_plosgn, "env" => "online",
            });
            self.attach_session_cookies(&mut resp, &cookie_sess.session_id);
            (resp, persisted, is_new)
        };
        self.notify_persistence(&persisted, is_new);
        resp
    }

    fn handle_loginrole(&self, req: &HttpRequest) -> HttpResponse {
        if let Err(resp) = self.check_mapi_signature(req) { return resp; }
        let pid = req.query.get("pid").map_or("", String::as_str);
        let Ok(guard) = self.store.read() else { return HttpResponse::text(500, "store lock poisoned"); };
        let roles: Vec<JsonValue> = guard.roles_by_pid.get(pid).map(|l| l.iter().map(RoleSummary::to_json).collect()).unwrap_or_default();
        HttpResponse::json(200, &jobj! {
            "root" => jobj! { "role" => roles, "recallOk" => 0 },
            "errornu" => "0", "errordesc" => "OK(1-0)",
        })
    }

    fn handle_gethash(&self, req: &HttpRequest) -> HttpResponse {
        if let Err(resp) = self.check_mapi_signature(req) { return resp; }
        let pid = req.query.get("pid").map_or("", |s| s.trim());
        let uuid = req.query.get("uuid").map_or("", |s| s.trim());
        let plname = req.query.get("pl").map_or("android", |s| s.trim());
        let group_id = req.query.get("group_id").or_else(|| req.query.get("serverID")).map_or("", |s| s.trim());

        if pid.is_empty() {
            return gethash_err(103, "no user", None);
        }
        let Ok(mut store) = self.store.write() else { return HttpResponse::text(500, "store lock poisoned"); };
        let now = store.now_secs();
        let cookies = [req.cookie(COOKIE_PHPSESSID), req.cookie(COOKIE_GAME_SESSION)];

        let bound_qid = cookies.into_iter().flatten().find_map(|tok| {
            let sess = store.cookie_sessions.get(tok)?;
            (sess.pid == pid && (!self.config.strict_session || !sess.is_expired(now))).then(|| sess.user_id.clone())
        });
        if self.config.strict_session && bound_qid.is_none() {
            return gethash_err(102, "session time out", None);
        }

        let Some(server) = store.servers.iter().find(|s| s.groupid == group_id || s.group == group_id).cloned() else {
            return gethash_err(101, "no group msg", None);
        };
        if server.status == ServerStatus::Maintenance as u8 {
            return gethash_err(104, "maintain is open", Some(&server.maintenance_notice));
        }

        let qid = bound_qid
            .or_else(|| store.find_account_by_pid(pid).map(|a| a.user_id.clone()))
            .unwrap_or_else(|| derive_numeric_userid(pid));
        let plosgn = store.find_account_by_pid(pid).map_or(self.config.default_plosgn, |a| a.reg_plosgn);
        let nonce = store.next_nonce();
        let hash = md5_hex(format!("gethash:{pid}:{}:{now}:{uuid}:{nonce}:{}", server.group, self.config.game_hash_secret));

        store.issued_hashes.insert(hash.clone(), IssuedGameHash {
            hash: hash.clone(), pid: pid.into(), qid: qid.clone(), uuid: uuid.into(),
            group_id: server.groupid.clone(), server_id: server.group.clone(),
            timestamp: now, expires_at: now + 600,
        });

        HttpResponse::json(200, &jobj! {
            "AMF" => 3, "b_fightLog" => 1, "canCreateUser" => 1, "canPay" => 1,
            "errordesc" => "OK", "errornu" => "0", "feignRoleId" => derive_feign_role_id(pid, &server.groupid),
            "host" => server.host, "mergeServerTime" => server.merge_server_time, "offset" => server.offset,
            "openDateTime" => server.open_date_time_str, "pid" => pid, "plname" => plname, "plosgn" => plosgn,
            "port" => server.port, "ptype" => 0, "qid" => qid, "serverID" => server.group,
            "timestamp" => now, "uuid" => uuid, "hash" => hash,
        })
    }

    fn handle_generic_ok(&self, req: &HttpRequest, desc: &str, extra: BTreeMap<&str, JsonValue>) -> HttpResponse {
        if let Err(resp) = self.check_mapi_signature(req) { return resp; }
        let mut obj = JsonObject::new();
        obj.insert("errornu", "0");
        obj.insert("errordesc", desc);
        for (k, v) in extra { obj.insert(k, v); }
        HttpResponse::json(200, &JsonValue::Object(obj))
    }
}

impl HttpHandler for MapiService {
    fn handle(&self, req: &HttpRequest) -> HttpResponse {
        self.total_requests.fetch_add(1, Ordering::Relaxed);
        if !matches!(req.method, HttpMethod::Get | HttpMethod::Post | HttpMethod::Head) {
            return HttpResponse::json(405, &jobj! { "errornu" => "1", "errordesc" => "method not allowed" });
        }

        match req.path.as_str() {
            "/" | "/admin/status" | "/health" => self.handle_admin_status(),
            "/admin/verify_hash" => self.handle_admin_verify_hash(req),
            "/phone/applereview" => self.handle_applereview(req),
            "/phone/getversion" => self.handle_getversion(req),
            "/version.lua" | "/scripts/version.lua" => self.handle_version_lua(),
            "/phone/serverlist" => self.handle_serverlist(req),
            "/phone/notice" => self.handle_notice(req, false),
            "/phone/supernotice" => self.handle_notice(req, true),
            "/phone/login" => self.handle_phone_login(req),
            "/phone/loginrole" => self.handle_loginrole(req),
            "/phone/gethash" => self.handle_gethash(req),
            "/api/login/auth/account" | "/api/login/login" => self.handle_account_auth(req),
            "/api/login/createUser/guest" | "/phone/guest" => self.handle_guest_auth(req),
            "/api/login/register" | "/phone/register" => self.handle_register(req),
            "/phone/platform/getPlatformUserInfo" => self.handle_generic_ok(req, "success", BTreeMap::from([(
                "data",
                jobj! { "idcardStatus" => 1, "isForceRealName" => 0, "is_fastreg" => 0, "isAdult" => 1, "isBindPhone" => 1, "isConcern" => 0, "isFastUser" => 0 },
            )])),
            "/phone/helper/getagreeversion" => self.handle_generic_ok(req, "OK", BTreeMap::from([(
                "data",
                jobj! { "status" => 0, "version" => "1.0", "newUserAgree" => "", "newUserPrivacy" => "", "userChildPrivacy" => "" },
            )])),
            "/phone/addiction/getaddiction" | "/phone/addiction/clear" => {
                self.handle_generic_ok(req, "OK", BTreeMap::from([("limit_time", JsonValue::from(0))]))
            }
            "/phone/userinfo" | "/phone/innerbrowse" | "/phone/question" | "/phone/getforcefix" => {
                self.handle_generic_ok(req, "OK", BTreeMap::from([("data", JsonValue::object())]))
            }
            _ => HttpResponse::json(404, &jobj! { "errornu" => "1", "ret" => 404, "errordesc" => format!("unknown endpoint: {}", req.path) }),
        }
    }
}
