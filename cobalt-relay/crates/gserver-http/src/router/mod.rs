//! HTTP router & handler for GServer (`vnsg2`) MAPI (`/phone/*`), GTSDK Auth (`/api/login/*`, `/user/*`), and `/admin/*`.

mod auth;
mod phone_mapi;

use std::collections::BTreeMap;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::{Arc, RwLock, RwLockReadGuard, RwLockWriteGuard};
use std::time::Instant;

use crate::http::{HttpHandler, HttpMethod, HttpRequest, HttpResponse};
use crate::json::{jobj, JsonValue};
use crate::md5::{mint_unpredictable_token, verify_mapi_query_signature};
pub use crate::protocol::{AccountPersistence as MapiPersistence, MapiStore};
use crate::protocol::{
    AccountRecord, GameServerEntry, HttpCookieSession, IssuedGameHash, PersistedAccount,
    RoleSummary, ServerConfig, VersionPolicy, COOKIE_GAME_SESSION, COOKIE_PHPSESSID,
};

pub(super) type RouteResult<T = HttpResponse> = Result<T, HttpResponse>;

pub(super) fn unwrap_resp(res: RouteResult) -> HttpResponse {
    match res {
        Ok(resp) | Err(resp) => resp,
    }
}

pub(super) fn canonical_route_path(path: &str) -> &str {
    let trimmed = path.trim_end_matches('/');
    if trimmed.is_empty() {
        "/"
    } else {
        trimmed
    }
}

pub(super) fn param_str<'a>(map: &'a BTreeMap<String, String>, key: &str) -> &'a str {
    map.get(key).map_or("", String::as_str)
}

pub(super) fn param_or<'a>(
    map: &'a BTreeMap<String, String>,
    key: &str,
    default: &'a str,
) -> &'a str {
    map.get(key).map_or(default, String::as_str)
}

pub(super) fn param_trimmed_or<'a>(
    map: &'a BTreeMap<String, String>,
    key: &str,
    default: &'a str,
) -> &'a str {
    map.get(key).map_or(default, |s| s.trim())
}

pub(super) fn param_trimmed<'a>(map: &'a BTreeMap<String, String>, key: &str) -> &'a str {
    param_trimmed_or(map, key, "")
}

pub(super) fn param_first_trimmed<'a>(map: &'a BTreeMap<String, String>, keys: &[&str]) -> &'a str {
    keys.iter()
        .find_map(|k| map.get(*k))
        .map_or("", |s| s.trim())
}

pub(super) fn json_ok(value: JsonValue) -> HttpResponse {
    HttpResponse::json(200, &value)
}

pub(super) fn json_status(status: u16, value: JsonValue) -> HttpResponse {
    HttpResponse::json(status, &value)
}

pub(super) fn mapi_err(status: u16, desc: &str) -> HttpResponse {
    json_status(status, jobj! { "errornu" => "1", "errordesc" => desc })
}

pub(super) fn mapi_sig_err() -> HttpResponse {
    json_ok(jobj! { "errornu" => "1", "err_code" => 403, "errordesc" => "invalid signature" })
}

pub struct MapiService {
    pub(super) config: ServerConfig,
    store: RwLock<MapiStore>,
    persistence: RwLock<Option<Arc<dyn MapiPersistence>>>,
    pub(super) started_at: Instant,
    pub(super) total_requests: AtomicU64,
}

impl MapiService {
    pub fn new(config: ServerConfig) -> Self {
        let store = MapiStore::new(&config);
        Self {
            config,
            store: RwLock::new(store),
            persistence: RwLock::new(None),
            started_at: Instant::now(),
            total_requests: AtomicU64::new(0),
        }
    }

    pub fn config(&self) -> &ServerConfig {
        &self.config
    }

    pub fn set_persistence(&self, backend: Arc<dyn MapiPersistence>) {
        if let Ok(mut guard) = self.persistence.write() {
            *guard = Some(backend);
        }
    }

    fn persistence_backend(&self) -> Option<Arc<dyn MapiPersistence>> {
        self.persistence.read().ok().and_then(|g| g.clone())
    }

    pub(super) fn persisted_account_exists(&self, pid: &str, username: &str) -> bool {
        self.persistence_backend()
            .is_some_and(|b| b.account_exists_by_pid_or_username(pid, username))
    }

    pub(super) fn notify_persistence(&self, persisted: &PersistedAccount, is_new: bool) {
        if let Some(backend) = self.persistence_backend() {
            let _ = if is_new {
                backend.on_account_created(persisted)
            } else {
                backend.on_account_login(persisted)
            };
        }
    }

    pub(super) fn read_store(&self) -> RouteResult<RwLockReadGuard<'_, MapiStore>> {
        self.store
            .read()
            .map_err(|_| HttpResponse::text(500, "store lock poisoned"))
    }

    pub(super) fn write_store(&self) -> RouteResult<RwLockWriteGuard<'_, MapiStore>> {
        self.store
            .write()
            .map_err(|_| HttpResponse::text(500, "store lock poisoned"))
    }

    pub fn hydrate_account(&self, acct: PersistedAccount) {
        let Ok(mut guard) = self.store.write() else {
            return;
        };
        if guard
            .find_account_by_pid(&acct.pid)
            .is_some_and(|ex| acct.password_hash.is_none() && !ex.password_hash.is_empty())
        {
            return;
        }
        guard.insert_account(AccountRecord {
            user_id: acct.user_id,
            pid: acct.pid,
            username: acct.username,
            password_salt: acct.password_salt.unwrap_or_default(),
            password_hash: acct.password_hash.unwrap_or_default(),
            is_guest: acct.is_guest,
            device_id: acct.device_id,
            auth_session_id: acct.auth_token,
            created_at: acct.created_at,
            last_login_time: acct.last_login_time,
            login_count: acct.login_count,
            reg_plosgn: acct.reg_plosgn,
        });
    }

    pub fn get_account_snapshot_by_pid(&self, pid: &str) -> Option<PersistedAccount> {
        self.store
            .read()
            .ok()?
            .find_account_by_pid(pid)
            .map(AccountRecord::to_persisted)
    }

    pub fn set_mock_time(&self, unix_secs: Option<i64>) {
        if let Ok(mut guard) = self.store.write() {
            guard.mock_now_secs = unix_secs;
        }
    }

    pub fn set_version_policy(&self, policy: VersionPolicy) {
        if let Ok(mut guard) = self.store.write() {
            guard.version_policy = policy;
        }
    }

    pub fn upsert_server(&self, entry: GameServerEntry) {
        if let Ok(mut guard) = self.store.write() {
            if let Some(ex) = guard
                .servers
                .iter_mut()
                .find(|s| s.groupid == entry.groupid)
            {
                *ex = entry;
            } else {
                guard.servers.push(entry);
            }
        }
    }

    pub fn set_roles_for_pid(&self, pid: impl Into<String>, roles: Vec<RoleSummary>) {
        if let Ok(mut guard) = self.store.write() {
            guard.roles_by_pid.insert(pid.into(), roles);
        }
    }

    pub fn evict_expired_sessions(&self) {
        if let Ok(mut guard) = self.store.write() {
            let now = guard.now_secs();
            guard.evict_expired(now);
        }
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
            guard.maybe_evict_expired(now);
            return None;
        }
        let removed = guard.issued_hashes.remove(hash);
        guard.maybe_evict_expired(now);
        removed
    }

    pub(super) fn check_mapi_signature(&self, req: &HttpRequest) -> RouteResult<()> {
        if !self.config.strict_sign && !req.query.contains_key("sign") {
            return Ok(());
        }
        if verify_mapi_query_signature(&req.raw_query, &self.config.accepted_app_keys) {
            Ok(())
        } else {
            Err(mapi_sig_err())
        }
    }

    pub(super) fn issue_cookie_session(
        &self,
        store: &mut MapiStore,
        pid: &str,
        user_id: &str,
        uuid: &str,
        plname: &str,
    ) -> HttpCookieSession {
        let (now, nonce) = (store.now_secs(), store.next_nonce());
        let session_id = mint_unpredictable_token(&format!(
            "gserver_sess:{pid}:{user_id}:{uuid}:{now}:{nonce}"
        ));
        let sess = HttpCookieSession {
            session_id,
            pid: pid.into(),
            user_id: user_id.into(),
            uuid: uuid.into(),
            plname: plname.into(),
            created_at: now,
            expires_at: store.session_expires_at(now),
        };
        store.record_cookie_session(sess.clone(), now);
        sess
    }

    pub(super) fn attach_session_cookies(&self, resp: &mut HttpResponse, session_id: &str) {
        let max_age =
            (self.config.session_ttl_secs > 0).then_some(self.config.session_ttl_secs as u64);
        resp.add_cookie(COOKIE_PHPSESSID, session_id, max_age);
        resp.add_cookie(COOKIE_GAME_SESSION, session_id, max_age);
    }
}

impl HttpHandler for MapiService {
    fn is_inline_route(&self, req: &HttpRequest) -> bool {
        if !matches!(
            req.method,
            HttpMethod::Get | HttpMethod::Post | HttpMethod::Head
        ) {
            return true;
        }
        matches!(
            canonical_route_path(&req.path),
            "/" | "/health"
                | "/admin/status"
                | "/version.lua"
                | "/scripts/version.lua"
                | "/phone/applereview"
                | "/phone/notice"
                | "/phone/supernotice"
                | "/phone/serverlist"
                | "/phone/getversion"
        )
    }

    fn handle(&self, req: &HttpRequest) -> HttpResponse {
        self.total_requests.fetch_add(1, Ordering::Relaxed);
        if !matches!(
            req.method,
            HttpMethod::Get | HttpMethod::Post | HttpMethod::Head
        ) {
            return mapi_err(405, "method not allowed");
        }

        let path = canonical_route_path(&req.path);
        match path {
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
            "/api/login/auth/account" | "/api/login/login" | "/user/login" => {
                self.handle_account_auth(req)
            }
            "/api/login/createUser/guest" | "/phone/guest" | "/user/guest" => {
                self.handle_guest_auth(req)
            }
            "/api/login/register" | "/phone/register" | "/user/register" => {
                self.handle_register(req)
            }
            "/phone/platform/getPlatformUserInfo"
            | "/phone/helper/getagreeversion"
            | "/phone/addiction/getaddiction"
            | "/phone/addiction/clear"
            | "/phone/userinfo"
            | "/phone/innerbrowse"
            | "/phone/question"
            | "/phone/getforcefix" => self.handle_auxiliary_phone(req, path),
            _ => json_status(
                404,
                jobj! {
                    "errornu" => "1",
                    "ret" => 404,
                    "errordesc" => format!("unknown endpoint: {path}"),
                },
            ),
        }
    }
}
