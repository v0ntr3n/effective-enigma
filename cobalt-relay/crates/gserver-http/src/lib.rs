#![forbid(unsafe_code)]
//! HTTP Platform / MAPI and GTSDK Authentication server for **GServer (`vnsg2`)**.

pub mod crypto;
pub mod http;
pub mod json;
pub mod md5;
pub mod protocol;
pub mod router;
pub mod url;

use std::io;
use std::net::ToSocketAddrs;
use std::sync::Arc;

pub use crypto::{
    generate_password_salt, hash_password_salted, hmac_sha256, sha256, sha256_hex,
    verify_password_salted,
};
pub use http::{
    spawn_http_server, HttpHandler, HttpMethod, HttpRequest, HttpResponse, HttpServerConfig,
    HttpServerHandle,
};
pub use json::{parse_json, JsonNumber, JsonObject, JsonParseError, JsonValue};
pub use md5::{
    compute_account_auth_sig, compute_guest_auth_sig, compute_mapi_signature, hmac_md5,
    hmac_md5_hex, md5, md5_hex, sign_mapi_url, sort_url_params, verify_mapi_query_signature,
    DEFAULT_AUTH_SECRET, DEFAULT_FALLBACK_SIGN_KEY, DEFAULT_GTSDK_GAME_ID, VNSG2_MAPI_APP_KEY,
};
pub use protocol::{
    AccountPersistence, AccountRecord, AuthSessionEntry, GameServerEntry, HttpCookieSession,
    IssuedGameHash, PersistedAccount, RoleSummary, ScriptPatchEntry, ServerConfig, ServerStatus,
    VersionPolicy, COOKIE_GAME_SESSION, COOKIE_PHPSESSID,
};
pub use router::MapiService;

pub fn start_mapi_server<A: ToSocketAddrs>(
    addr: A,
    config: ServerConfig,
) -> io::Result<(Arc<MapiService>, HttpServerHandle)> {
    let service = Arc::new(MapiService::new(config));
    let handle = spawn_http_server(addr, Arc::clone(&service), HttpServerConfig::default())?;
    Ok((service, handle))
}
