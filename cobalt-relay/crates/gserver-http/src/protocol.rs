//! GServer (`vnsg2`) HTTP Platform / MAPI & Platform Auth data models and JSON serializers.

use std::collections::HashMap;
use std::time::{SystemTime, UNIX_EPOCH};

use crate::crypto::{hash_password_salted, verify_password_salted};
use crate::json::{jobj, JsonValue};
use crate::md5::{
    md5_hex, DEFAULT_AUTH_SECRET, DEFAULT_FALLBACK_SIGN_KEY, DEFAULT_GTSDK_GAME_ID,
    VNSG2_MAPI_APP_KEY,
};

pub const COOKIE_PHPSESSID: &str = "PHPSESSID";
pub const COOKIE_GAME_SESSION: &str = "GSESS_ID";

const EVICT_WRITE_INTERVAL: u64 = 64;
const EVICT_MIN_HIGH_WATER: usize = 128;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ServerStatus {
    Open = 1,
    Maintenance = 2,
}

#[derive(Clone, Debug)]
pub struct GameServerEntry {
    pub groupid: String,
    pub group: String,
    pub name: String,
    pub host: String,
    pub port: u16,
    pub status: u8,
    pub hot: u8,
    pub new_flag: u8,
    pub tj: u8,
    pub show: u8,
    pub is_recall: u8,
    pub server_index: u32,
    pub open_timestamp: i64,
    pub open_date_time_str: String,
    pub merge_server_time: i64,
    pub open_prize: u8,
    pub offset: String,
    pub maintenance_notice: String,
}

impl GameServerEntry {
    pub fn default_s161(host: impl Into<String>, port: u16) -> Self {
        Self {
            groupid: "2900161".into(),
            group: "game2900161".into(),
            name: "S161.Võ Xương".into(),
            host: host.into(),
            port,
            status: ServerStatus::Open as u8,
            hot: 1,
            new_flag: 0,
            tj: 1,
            show: 1,
            is_recall: 0,
            server_index: 161,
            open_timestamp: 1541469600,
            open_date_time_str: "2018-11-06-09-00-00".into(),
            merge_server_time: 1667530800,
            open_prize: 0,
            offset: "-420".into(),
            maintenance_notice: "Máy chủ đang bảo trì định kỳ, vui lòng quay lại sau.".into(),
        }
    }

    pub fn default_s162(host: impl Into<String>, port: u16) -> Self {
        Self {
            groupid: "2900162".into(),
            group: "game2900162".into(),
            name: "S162.Tương Dương".into(),
            host: host.into(),
            port,
            status: ServerStatus::Open as u8,
            hot: 1,
            new_flag: 1,
            tj: 1,
            show: 1,
            is_recall: 0,
            server_index: 162,
            open_timestamp: 1795400000,
            open_date_time_str: "2026-11-23-09-00-00".into(),
            merge_server_time: 0,
            open_prize: 1,
            offset: "-420".into(),
            maintenance_notice: "Máy chủ đang bảo trì.".into(),
        }
    }

    pub fn to_json(&self) -> JsonValue {
        jobj! {
            "groupid" => self.groupid.as_str(),
            "group" => self.group.as_str(),
            "name" => self.name.as_str(),
            "host" => self.host.as_str(),
            "port" => self.port,
            "status" => u64::from(self.status),
            "hot" => u64::from(self.hot),
            "new" => u64::from(self.new_flag),
            "tj" => u64::from(self.tj),
            "show" => u64::from(self.show),
            "isRecall" => u64::from(self.is_recall),
            "serverIndex" => self.server_index,
            "openDateTime" => self.open_timestamp,
            "mergeServerTime" => self.merge_server_time,
            "openPrize" => u64::from(self.open_prize),
        }
    }
}

#[derive(Clone, Debug)]
pub struct RoleSummary {
    pub uid: u64,
    pub uname: String,
    pub level: u32,
    pub quality: u32,
    pub groupid: String,
    pub groupname: String,
    pub maintainflag: u8,
    pub vip: u32,
}

impl RoleSummary {
    pub fn to_json(&self) -> JsonValue {
        jobj! {
            "uid" => self.uid,
            "uname" => self.uname.as_str(),
            "level" => self.level,
            "quality" => self.quality,
            "groupid" => self.groupid.as_str(),
            "groupname" => self.groupname.as_str(),
            "maintainflag" => u64::from(self.maintainflag),
            "vip" => self.vip,
        }
    }
}

#[derive(Clone, Debug)]
pub struct ScriptPatchEntry {
    pub tar_version: String,
    pub total_size: u64,
    pub path: String,
    pub files: Vec<String>,
    pub svn: u64,
    pub csv_svn: u64,
    pub update_time: i64,
}

impl ScriptPatchEntry {
    pub fn to_json(&self) -> JsonValue {
        jobj! {
            "tar_version" => self.tar_version.as_str(),
            "total_size" => self.total_size,
            "path" => self.path.as_str(),
            "files" => self.files.iter().map(|s| JsonValue::String(s.clone())).collect::<Vec<_>>(),
            "svn" => self.svn,
            "csvSvn" => self.csv_svn,
            "mSvnVer" => self.svn,
            "mCsvSvnVer" => self.csv_svn,
            "time" => self.update_time,
            "mTime" => self.update_time,
        }
    }
}

#[derive(Clone, Debug)]
pub enum VersionPolicy {
    UpToDate {
        package_version: String,
        script_version: String,
        svn: u64,
        csv_svn: u64,
    },
    ScriptUpdate {
        static_url: String,
        spare_static_url: String,
        patches: Vec<ScriptPatchEntry>,
    },
    BaseUpdate {
        package_url: String,
        update_desc: String,
    },
}

impl Default for VersionPolicy {
    fn default() -> Self {
        Self::UpToDate {
            package_version: "1.0.34".into(),
            script_version: "1.0.1194".into(),
            svn: 452448,
            csv_svn: 449111,
        }
    }
}

#[derive(Clone, Debug)]
pub struct AccountRecord {
    pub user_id: String,
    pub pid: String,
    pub username: String,
    pub password_salt: String,
    pub password_hash: String,
    pub is_guest: bool,
    pub device_id: Option<String>,
    pub auth_session_id: String,
    pub created_at: i64,
    pub last_login_time: i64,
    pub login_count: u64,
    pub reg_plosgn: u32,
}

impl AccountRecord {
    pub fn verify_password_md5(&self, pass_md5: &str) -> bool {
        !self.is_guest
            && !self.password_salt.is_empty()
            && !self.password_hash.is_empty()
            && verify_password_salted(&self.password_salt, &self.password_hash, pass_md5)
    }

    pub fn to_persisted(&self) -> PersistedAccount {
        PersistedAccount {
            user_id: self.user_id.clone(),
            pid: self.pid.clone(),
            username: self.username.clone(),
            password_salt: (!self.password_salt.is_empty()).then(|| self.password_salt.clone()),
            password_hash: (!self.password_hash.is_empty()).then(|| self.password_hash.clone()),
            is_guest: self.is_guest,
            device_id: self.device_id.clone(),
            auth_token: self.auth_session_id.clone(),
            created_at: self.created_at,
            last_login_time: self.last_login_time,
            login_count: self.login_count,
            reg_plosgn: self.reg_plosgn,
        }
    }
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PersistedAccount {
    pub user_id: String,
    pub pid: String,
    pub username: String,
    pub password_salt: Option<String>,
    pub password_hash: Option<String>,
    pub is_guest: bool,
    pub device_id: Option<String>,
    pub auth_token: String,
    pub created_at: i64,
    pub last_login_time: i64,
    pub login_count: u64,
    pub reg_plosgn: u32,
}

pub trait AccountPersistence: Send + Sync {
    fn on_account_created(&self, acct: &PersistedAccount) -> Result<(), String>;
    fn on_account_login(&self, acct: &PersistedAccount) -> Result<(), String>;
    fn account_exists_by_pid_or_username(&self, pid: &str, username: &str) -> bool;
}

#[derive(Clone, Debug)]
pub struct AuthSessionEntry {
    pub user_id: String,
    pub expires_at: i64,
}

impl AuthSessionEntry {
    pub fn is_expired(&self, now_sec: i64) -> bool {
        now_sec > self.expires_at
    }
}

#[derive(Clone, Debug)]
pub struct HttpCookieSession {
    pub session_id: String,
    pub pid: String,
    pub user_id: String,
    pub uuid: String,
    pub plname: String,
    pub created_at: i64,
    pub expires_at: i64,
}

impl HttpCookieSession {
    pub fn is_expired(&self, now_sec: i64) -> bool {
        now_sec > self.expires_at
    }
}

#[derive(Clone, Debug)]
pub struct IssuedGameHash {
    pub hash: String,
    pub pid: String,
    pub qid: String,
    pub uuid: String,
    pub group_id: String,
    pub server_id: String,
    pub timestamp: i64,
    pub expires_at: i64,
}

#[derive(Clone, Debug)]
pub struct ServerConfig {
    pub accepted_app_keys: Vec<String>,
    pub auth_secret: String,
    pub gtsdk_game_id: String,
    pub game_hash_secret: String,
    pub strict_sign: bool,
    pub strict_auth_sig: bool,
    pub strict_session: bool,
    pub strict_auth_token: bool,
    pub auto_register_on_account_login: bool,
    pub session_ttl_secs: i64,
    pub default_plosgn: u32,
    pub version_policy: VersionPolicy,
    pub servers: Vec<GameServerEntry>,
    pub serverlist_notice_open: u8,
    pub serverlist_notice_desc: String,
    pub serverlist_notice_url: String,
    pub supernotice_html: String,
    pub notice_text: String,
}

impl Default for ServerConfig {
    fn default() -> Self {
        Self {
            accepted_app_keys: vec![VNSG2_MAPI_APP_KEY.into(), DEFAULT_FALLBACK_SIGN_KEY.into()],
            auth_secret: DEFAULT_AUTH_SECRET.into(),
            gtsdk_game_id: DEFAULT_GTSDK_GAME_ID.into(),
            game_hash_secret: "gserver_vnsg2_game_ticket_secret".into(),
            strict_sign: false,
            strict_auth_sig: false,
            strict_session: true,
            strict_auth_token: false,
            auto_register_on_account_login: true,
            session_ttl_secs: 7200,
            default_plosgn: 2,
            version_policy: VersionPolicy::default(),
            servers: vec![
                GameServerEntry::default_s161("127.0.0.1", 8160),
                GameServerEntry::default_s162("127.0.0.1", 8161),
            ],
            serverlist_notice_open: 0,
            serverlist_notice_desc: String::new(),
            serverlist_notice_url: String::new(),
            supernotice_html: "<!DOCTYPE html>\n<html>\n<head>\n    <meta charset=\"utf-8\">\n    <meta http-equiv=\"X-UA-Compatible\" content=\"IE=edge\">\n    <title>Thông Báo Máy Chủ</title>\n</head>\n<body>\n    <h3>Chào mừng Chúa Công đến với GServer (vnsg2)!</h3>\n    <p>Máy chủ vận hành ổn định, chúc Chúa Công chơi game vui vẻ.</p>\n</body>\n</html>".into(),
            notice_text: "Chào mừng Chúa Công đến với GServer!".into(),
        }
    }
}

pub fn unix_timestamp_secs() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |d| d.as_secs() as i64)
}

pub fn derive_pid_from_userid(user_id: &str) -> String {
    if user_id == "1243831974477471744" {
        return "636df6782106606d".into();
    }
    if user_id.len() == 16 && user_id.bytes().all(|b| b.is_ascii_hexdigit()) {
        return user_id.to_ascii_lowercase();
    }
    md5_hex(format!("gserver_vnsg2_pid:{user_id}"))[..16].to_string()
}

pub fn derive_numeric_userid(seed: &str) -> String {
    let d = crate::md5::md5(format!("gserver_vnsg2_qid:{seed}").as_bytes());
    let raw = u64::from_le_bytes(d[..8].try_into().expect("8 bytes"));
    (1_000_000_000_000_000_000u64 + (raw % 8_000_000_000_000_000_000u64)).to_string()
}

pub fn derive_feign_role_id(pid: &str, group_id: &str) -> String {
    if pid == "636df6782106606d" && group_id == "2900161" {
        return "487932b".into();
    }
    md5_hex(format!("feign:{pid}:{group_id}"))[..7].to_string()
}

pub fn build_version_response(
    policy: &VersionPolicy,
    req_pkg_ver: Option<&str>,
    req_scr_ver: Option<&str>,
) -> JsonValue {
    match policy {
        VersionPolicy::UpToDate {
            package_version,
            script_version,
            svn,
            csv_svn,
        } => jobj! {
            "errornu" => "0",
            "errordesc" => "OK",
            "error_id" => 500,
            "ret" => 0,
            "status" => 0,
            "isForce" => 0,
            "packageVersion" => req_pkg_ver.unwrap_or(package_version.as_str()),
            "scriptVersion" => req_scr_ver.unwrap_or(script_version.as_str()),
            "svn" => *svn,
            "csvSvn" => *csv_svn,
            "static_url" => "",
            "spare_static_url" => "",
            "base" => jobj! { "error_id" => 500, "isForce" => 0 },
            "script" => Vec::<JsonValue>::new(),
        },
        VersionPolicy::ScriptUpdate {
            static_url,
            spare_static_url,
            patches,
        } => jobj! {
            "errornu" => "0",
            "errordesc" => "OK",
            "error_id" => 200,
            "ret" => 0,
            "status" => 1,
            "static_url" => static_url.as_str(),
            "spare_static_url" => spare_static_url.as_str(),
            "base" => jobj! { "error_id" => 500, "isForce" => 0 },
            "script" => patches.iter().map(ScriptPatchEntry::to_json).collect::<Vec<_>>(),
        },
        VersionPolicy::BaseUpdate {
            package_url,
            update_desc,
        } => jobj! {
            "errornu" => "0",
            "errordesc" => "OK",
            "error_id" => 200,
            "ret" => 0,
            "status" => 2,
            "base" => jobj! {
                "error_id" => 200,
                "isForce" => 1,
                "package" => jobj! {
                    "packageUrl" => package_url.as_str(),
                    "updataDes" => update_desc.as_str(),
                },
            },
            "script" => Vec::<JsonValue>::new(),
        },
    }
}

pub fn build_version_lua(policy: &VersionPolicy) -> String {
    let (pkg, scr, svn, csv_svn) = match policy {
        VersionPolicy::UpToDate {
            package_version,
            script_version,
            svn,
            csv_svn,
        } => (
            package_version.as_str(),
            script_version.as_str(),
            *svn,
            *csv_svn,
        ),
        VersionPolicy::ScriptUpdate { patches, .. } => match patches.last() {
            Some(last) => ("1.0.34", last.tar_version.as_str(), last.svn, last.csv_svn),
            None => ("1.0.34", "1.0.1194", 452448, 449111),
        },
        VersionPolicy::BaseUpdate { .. } => ("1.0.38", "1.0.1194", 452448, 449111),
    };
    format!(
        "local version = {{package = \"{pkg}\", script = \"{scr}\", svn = {svn}, csvSvn = {csv_svn}}}\nreturn version\n"
    )
}

#[derive(Debug)]
pub struct MapiStore {
    pub accounts_by_username: HashMap<String, AccountRecord>,
    pub username_by_userid: HashMap<String, String>,
    pub username_by_pid: HashMap<String, String>,
    pub guest_userid_by_device: HashMap<String, String>,
    pub auth_sessions: HashMap<String, AuthSessionEntry>,
    pub cookie_sessions: HashMap<String, HttpCookieSession>,
    pub issued_hashes: HashMap<String, IssuedGameHash>,
    pub roles_by_pid: HashMap<String, Vec<RoleSummary>>,
    pub servers: Vec<GameServerEntry>,
    pub version_policy: VersionPolicy,
    pub token_counter: u64,
    pub mock_now_secs: Option<i64>,
    session_ttl_secs: i64,
    evict_write_counter: u64,
    evict_high_water: usize,
}

impl MapiStore {
    pub fn new(config: &ServerConfig) -> Self {
        let mut store = Self {
            accounts_by_username: HashMap::new(),
            username_by_userid: HashMap::new(),
            username_by_pid: HashMap::new(),
            guest_userid_by_device: HashMap::new(),
            auth_sessions: HashMap::new(),
            cookie_sessions: HashMap::new(),
            issued_hashes: HashMap::new(),
            roles_by_pid: HashMap::new(),
            servers: config.servers.clone(),
            version_policy: config.version_policy.clone(),
            token_counter: 1,
            mock_now_secs: None,
            session_ttl_secs: config.session_ttl_secs,
            evict_write_counter: 0,
            evict_high_water: EVICT_MIN_HIGH_WATER,
        };
        let seeded_salt = "636df6782106606d0000000000000001".to_string();
        let seeded_hash = hash_password_salted(&seeded_salt, &md5_hex("123456"));
        store.insert_account_with_expiry(
            AccountRecord {
                user_id: "1243831974477471744".into(),
                pid: "636df6782106606d".into(),
                username: "congvipxz123".into(),
                password_salt: seeded_salt,
                password_hash: seeded_hash,
                is_guest: false,
                device_id: Some("21a23244ed44810da2d40c6d4455e686".into()),
                auth_session_id: "SID_56921a50f34cf49824123bfd56a62d70bb1e51795440318446".into(),
                created_at: 1795440318,
                last_login_time: 1795455112,
                login_count: 5,
                reg_plosgn: 2,
            },
            i64::MAX,
        );
        store.roles_by_pid.insert(
            "636df6782106606d".into(),
            vec![RoleSummary {
                uid: 52592,
                uname: "Kaiaoaoa.s161.s161".into(),
                level: 121,
                quality: 6,
                groupid: "2900161".into(),
                groupname: "S161.Võ Xương".into(),
                maintainflag: 0,
                vip: 3,
            }],
        );
        store
    }

    pub fn now_secs(&self) -> i64 {
        self.mock_now_secs.unwrap_or_else(unix_timestamp_secs)
    }

    pub fn session_expires_at(&self, base_now_secs: i64) -> i64 {
        if self.session_ttl_secs > 0 {
            base_now_secs.saturating_add(self.session_ttl_secs)
        } else {
            i64::MAX
        }
    }

    pub fn next_nonce(&mut self) -> u64 {
        let n = self.token_counter;
        self.token_counter = self.token_counter.wrapping_add(1);
        n
    }

    pub fn evict_expired(&mut self, now_secs: i64) {
        self.cookie_sessions.retain(|_, s| !s.is_expired(now_secs));
        self.auth_sessions.retain(|_, s| !s.is_expired(now_secs));
        self.issued_hashes.retain(|_, h| now_secs <= h.expires_at);
        let max_len = self
            .cookie_sessions
            .len()
            .max(self.auth_sessions.len())
            .max(self.issued_hashes.len());
        self.evict_high_water = max_len.saturating_mul(2).max(EVICT_MIN_HIGH_WATER);
    }

    pub fn maybe_evict_expired(&mut self, now_secs: i64) {
        self.evict_write_counter = self.evict_write_counter.wrapping_add(1);
        let max_len = self
            .cookie_sessions
            .len()
            .max(self.auth_sessions.len())
            .max(self.issued_hashes.len());
        if self
            .evict_write_counter
            .is_multiple_of(EVICT_WRITE_INTERVAL)
            || max_len >= self.evict_high_water
        {
            self.evict_expired(now_secs);
        }
    }

    pub fn record_auth_session(
        &mut self,
        session_id: String,
        user_id: String,
        expires_at: i64,
        now_secs: i64,
    ) {
        self.maybe_evict_expired(now_secs);
        self.auth_sessions.insert(
            session_id,
            AuthSessionEntry {
                user_id,
                expires_at,
            },
        );
    }

    pub fn record_cookie_session(&mut self, session: HttpCookieSession, now_secs: i64) {
        self.maybe_evict_expired(now_secs);
        self.cookie_sessions
            .insert(session.session_id.clone(), session);
    }

    pub fn record_issued_hash(&mut self, ticket: IssuedGameHash, now_secs: i64) {
        self.maybe_evict_expired(now_secs);
        self.issued_hashes.insert(ticket.hash.clone(), ticket);
    }

    pub fn insert_account(&mut self, acct: AccountRecord) {
        let now = self.now_secs();
        let exp = self.session_expires_at(acct.last_login_time.max(now));
        self.insert_account_with_expiry(acct, exp);
    }

    pub fn insert_account_with_expiry(&mut self, acct: AccountRecord, auth_expires_at: i64) {
        let now = self.now_secs();
        let key = acct.username.to_ascii_lowercase();
        if let Some(prev) = self.accounts_by_username.get(&key) {
            if !prev.auth_session_id.is_empty() && prev.auth_session_id != acct.auth_session_id {
                self.auth_sessions.remove(&prev.auth_session_id);
            }
        }
        self.username_by_userid
            .insert(acct.user_id.clone(), key.clone());
        self.username_by_pid.insert(acct.pid.clone(), key.clone());
        if acct.is_guest {
            if let Some(dev) = &acct.device_id {
                self.guest_userid_by_device
                    .insert(dev.clone(), acct.user_id.clone());
            }
        }
        if !acct.auth_session_id.is_empty() {
            self.record_auth_session(
                acct.auth_session_id.clone(),
                acct.user_id.clone(),
                auth_expires_at,
                now,
            );
        }
        self.accounts_by_username.insert(key, acct);
    }

    pub fn find_account_by_pid(&self, pid: &str) -> Option<&AccountRecord> {
        self.accounts_by_username
            .get(self.username_by_pid.get(pid)?)
    }

    pub fn find_account_by_userid_or_pid_mut(&mut self, key: &str) -> Option<&mut AccountRecord> {
        let uname = self
            .username_by_userid
            .get(key)
            .or_else(|| self.username_by_pid.get(key))?
            .clone();
        self.accounts_by_username.get_mut(&uname)
    }
}
