//! Production async HTTP/1.1 server backed by `axum` + `hyper` + `tokio`,
//! preserving the exact `HttpRequest` / `HttpResponse` / `HttpHandler` / `HttpServerHandle` API
//! for `gserver-http` (`MapiService`).

use std::collections::BTreeMap;
use std::io::{self, Write};
use std::net::{SocketAddr, TcpListener as StdTcpListener, ToSocketAddrs};
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::Arc;
use std::thread::{self, JoinHandle};
use std::time::Duration;

use axum::body::{to_bytes, Body};
use axum::extract::{ConnectInfo, Request, State};
use axum::http::header::{HeaderName, HeaderValue, SET_COOKIE};
use axum::http::{Method, StatusCode, Version};
use axum::response::Response;
use axum::Router;
use tokio::sync::oneshot;

use crate::json::JsonValue;
use crate::url::{parse_cookie_header, parse_query_params, split_request_target};

const MAX_BODY_BYTES: usize = 2 * 1024 * 1024; // 2 MiB max payload

/// Supported HTTP methods.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum HttpMethod {
    Get,
    Post,
    Head,
    Options,
    Other,
}

impl HttpMethod {
    pub fn from_token(s: &str) -> Self {
        if s.eq_ignore_ascii_case("GET") {
            HttpMethod::Get
        } else if s.eq_ignore_ascii_case("POST") {
            HttpMethod::Post
        } else if s.eq_ignore_ascii_case("HEAD") {
            HttpMethod::Head
        } else if s.eq_ignore_ascii_case("OPTIONS") {
            HttpMethod::Options
        } else {
            HttpMethod::Other
        }
    }

    pub fn as_str(&self) -> &'static str {
        match self {
            HttpMethod::Get => "GET",
            HttpMethod::Post => "POST",
            HttpMethod::Head => "HEAD",
            HttpMethod::Options => "OPTIONS",
            HttpMethod::Other => "OTHER",
        }
    }
}

/// Parsed incoming HTTP/1.x request.
#[derive(Clone, Debug)]
pub struct HttpRequest {
    pub method: HttpMethod,
    pub raw_method: String,
    pub raw_target: String,
    pub path: String,
    pub raw_query: String,
    pub query: BTreeMap<String, String>,
    pub version: String,
    pub headers: BTreeMap<String, String>,
    pub cookies: BTreeMap<String, String>,
    pub body: Vec<u8>,
    pub remote_addr: Option<SocketAddr>,
}

impl HttpRequest {
    pub fn header(&self, name: &str) -> Option<&str> {
        self.headers.get(&name.to_ascii_lowercase()).map(String::as_str)
    }

    pub fn cookie(&self, name: &str) -> Option<&str> {
        self.cookies.get(name).map(String::as_str)
    }

    pub fn body_utf8(&self) -> String {
        String::from_utf8_lossy(&self.body).into_owned()
    }

    pub fn merged_params(&self) -> BTreeMap<String, String> {
        let mut params = BTreeMap::new();
        if !self.body.is_empty() {
            let ct = self.header("content-type").unwrap_or("");
            let body_str = self.body_utf8();
            let trimmed = body_str.trim();
            if ct.contains("application/json") || trimmed.starts_with('{') {
                if let Ok(JsonValue::Object(obj)) = crate::json::parse_json(trimmed) {
                    for (k, v) in obj.iter() {
                        if let Some(s) = v.as_scalar_string() {
                            params.insert(k.clone(), s);
                        }
                    }
                }
            } else {
                for (k, v) in parse_query_params(&body_str) {
                    params.insert(k, v);
                }
            }
        }
        for (k, v) in &self.query {
            params.insert(k.clone(), v.clone());
        }
        params
    }

    pub fn wants_keep_alive(&self) -> bool {
        if let Some(conn) = self.header("connection") {
            if conn.split(',').any(|t| t.trim().eq_ignore_ascii_case("close")) {
                return false;
            }
            if conn
                .split(',')
                .any(|t| t.trim().eq_ignore_ascii_case("keep-alive"))
            {
                return true;
            }
        }
        self.version.eq_ignore_ascii_case("HTTP/1.1")
    }
}

/// Outgoing HTTP/1.1 response with support for multiple `Set-Cookie` headers.
#[derive(Clone, Debug)]
pub struct HttpResponse {
    pub status_code: u16,
    pub reason: &'static str,
    pub headers: Vec<(String, String)>,
    pub set_cookies: Vec<String>,
    pub body: Vec<u8>,
}

impl HttpResponse {
    pub fn new(status_code: u16, reason: &'static str) -> Self {
        Self {
            status_code,
            reason,
            headers: Vec::new(),
            set_cookies: Vec::new(),
            body: Vec::new(),
        }
    }

    pub fn json(status_code: u16, value: &JsonValue) -> Self {
        let mut resp = Self::new(status_code, status_reason(status_code));
        resp.set_header("Content-Type", "application/json; charset=utf-8");
        resp.set_header("Cache-Control", "no-store, no-cache, must-revalidate");
        resp.body = value.to_json_string().into_bytes();
        resp
    }

    pub fn html(status_code: u16, html_body: impl Into<String>) -> Self {
        let mut resp = Self::new(status_code, status_reason(status_code));
        resp.set_header("Content-Type", "text/html; charset=utf-8");
        resp.set_header("Cache-Control", "no-cache");
        resp.body = html_body.into().into_bytes();
        resp
    }

    pub fn text(status_code: u16, text_body: impl Into<String>) -> Self {
        let mut resp = Self::new(status_code, status_reason(status_code));
        resp.set_header("Content-Type", "text/plain; charset=utf-8");
        resp.body = text_body.into().into_bytes();
        resp
    }

    pub fn set_header(&mut self, name: impl Into<String>, value: impl Into<String>) {
        let name = name.into();
        let value = value.into();
        if let Some((_, existing)) = self
            .headers
            .iter_mut()
            .find(|(k, _)| k.eq_ignore_ascii_case(&name))
        {
            *existing = value;
        } else {
            self.headers.push((name, value));
        }
    }

    pub fn add_cookie(&mut self, name: &str, value: &str, max_age_secs: Option<u64>) {
        let mut header = format!("{name}={value}; Path=/; HttpOnly");
        if let Some(age) = max_age_secs {
            header.push_str(&format!("; Max-Age={age}"));
        }
        self.set_cookies.push(header);
    }

    pub fn write_to<W: Write>(
        &self,
        writer: &mut W,
        keep_alive: bool,
        head_only: bool,
    ) -> io::Result<()> {
        write!(writer, "HTTP/1.1 {} {}\r\n", self.status_code, self.reason)?;
        write!(writer, "Server: gserver-http/0.1.0\r\n")?;
        write!(writer, "Content-Length: {}\r\n", self.body.len())?;
        if keep_alive {
            write!(writer, "Connection: keep-alive\r\n")?;
        } else {
            write!(writer, "Connection: close\r\n")?;
        }
        for (k, v) in &self.headers {
            if k.eq_ignore_ascii_case("content-length") || k.eq_ignore_ascii_case("connection") {
                continue;
            }
            write!(writer, "{k}: {v}\r\n")?;
        }
        for cookie in &self.set_cookies {
            write!(writer, "Set-Cookie: {cookie}\r\n")?;
        }
        write!(writer, "\r\n")?;
        if !head_only && !self.body.is_empty() {
            writer.write_all(&self.body)?;
        }
        writer.flush()
    }
}

pub fn status_reason(code: u16) -> &'static str {
    match code {
        200 => "OK",
        201 => "Created",
        204 => "No Content",
        400 => "Bad Request",
        401 => "Unauthorized",
        403 => "Forbidden",
        404 => "Not Found",
        405 => "Method Not Allowed",
        413 => "Payload Too Large",
        500 => "Internal Server Error",
        _ => "OK",
    }
}

/// Trait implemented by HTTP request handlers (such as [`crate::router::MapiService`]).
pub trait HttpHandler: Send + Sync + 'static {
    fn handle(&self, req: &HttpRequest) -> HttpResponse;
}

impl<F> HttpHandler for F
where
    F: Fn(&HttpRequest) -> HttpResponse + Send + Sync + 'static,
{
    fn handle(&self, req: &HttpRequest) -> HttpResponse {
        (self)(req)
    }
}

/// Handle to a running `axum` HTTP/1.1 server with clean graceful shutdown on drop.
pub struct HttpServerHandle {
    local_addr: SocketAddr,
    active_connections: Arc<AtomicU64>,
    shutdown_tx: Option<oneshot::Sender<()>>,
    server_thread: Option<JoinHandle<()>>,
}

impl HttpServerHandle {
    pub fn local_addr(&self) -> SocketAddr {
        self.local_addr
    }

    pub fn base_url(&self) -> String {
        format!("http://{}", self.local_addr)
    }

    pub fn active_connections(&self) -> u64 {
        self.active_connections.load(Ordering::Relaxed)
    }

    pub fn shutdown(&mut self) {
        if let Some(tx) = self.shutdown_tx.take() {
            let _ = tx.send(());
        }
        if let Some(handle) = self.server_thread.take() {
            let _ = handle.join();
        }
    }
}

impl Drop for HttpServerHandle {
    fn drop(&mut self) {
        self.shutdown();
    }
}

/// HTTP/1.1 server configuration.
#[derive(Clone, Debug)]
pub struct HttpServerConfig {
    pub keep_alive_timeout: Duration,
    pub max_requests_per_connection: usize,
}

impl Default for HttpServerConfig {
    fn default() -> Self {
        Self {
            keep_alive_timeout: Duration::from_secs(5),
            max_requests_per_connection: 100,
        }
    }
}

struct AppState<H: HttpHandler> {
    handler: Arc<H>,
    active_connections: Arc<AtomicU64>,
}

async fn handle_axum_request<H: HttpHandler>(
    State(state): State<Arc<AppState<H>>>,
    ConnectInfo(remote_addr): ConnectInfo<SocketAddr>,
    req: Request,
) -> Response {
    struct ActiveConnGuard(Arc<AtomicU64>);
    impl Drop for ActiveConnGuard {
        fn drop(&mut self) {
            self.0.fetch_sub(1, Ordering::Relaxed);
        }
    }
    state.active_connections.fetch_add(1, Ordering::Relaxed);
    let _active_guard = ActiveConnGuard(Arc::clone(&state.active_connections));
    let (parts, body) = req.into_parts();

    let raw_method = parts.method.as_str().to_string();
    let method = match parts.method {
        Method::GET => HttpMethod::Get,
        Method::POST => HttpMethod::Post,
        Method::HEAD => HttpMethod::Head,
        Method::OPTIONS => HttpMethod::Options,
        _ => HttpMethod::Other,
    };
    let head_only = method == HttpMethod::Head;
    if method == HttpMethod::Options {
        state.active_connections.fetch_sub(1, Ordering::Relaxed);
        return Response::builder()
            .status(StatusCode::NO_CONTENT)
            .header("server", "gserver-http/0.1.0")
            .header("allow", "GET, POST, HEAD, OPTIONS")
            .header("access-control-allow-origin", "*")
            .header("access-control-allow-methods", "GET, POST, HEAD, OPTIONS")
            .header("access-control-allow-headers", "Content-Type, Cookie")
            .body(Body::empty())
            .unwrap_or_else(|_| Response::new(Body::empty()));
    }

    let raw_target = parts
        .uri
        .path_and_query()
        .map(|pq| pq.as_str().to_string())
        .unwrap_or_else(|| "/".to_string());
    let (path, raw_query) = split_request_target(&raw_target);
    let query = parse_query_params(&raw_query);

    let version = match parts.version {
        Version::HTTP_10 => "HTTP/1.0".to_string(),
        Version::HTTP_11 => "HTTP/1.1".to_string(),
        Version::HTTP_2 => "HTTP/2.0".to_string(),
        _ => "HTTP/1.1".to_string(),
    };

    let mut headers = BTreeMap::new();
    let mut cookies = BTreeMap::new();
    for (name, value) in &parts.headers {
        let key = name.as_str().to_ascii_lowercase();
        let val = value.to_str().unwrap_or("").to_string();
        if key == "cookie" {
            for (ck, cv) in parse_cookie_header(&val) {
                cookies.insert(ck, cv);
            }
        }
        headers
            .entry(key)
            .and_modify(|e: &mut String| {
                e.push_str(", ");
                e.push_str(&val);
            })
            .or_insert(val);
    }

    let body_bytes = match to_bytes(body, MAX_BODY_BYTES).await {
        Ok(b) => b.to_vec(),
        Err(_) => {
            state.active_connections.fetch_sub(1, Ordering::Relaxed);
            return Response::builder()
                .status(StatusCode::PAYLOAD_TOO_LARGE)
                .body(Body::from("Payload Too Large"))
                .unwrap_or_else(|_| Response::new(Body::empty()));
        }
    };

    let http_req = HttpRequest {
        method,
        raw_method,
        raw_target,
        path,
        raw_query,
        query,
        version,
        headers,
        cookies,
        body: body_bytes,
        remote_addr: Some(remote_addr),
    };

    let handler = Arc::clone(&state.handler);
    let http_resp = tokio::task::spawn_blocking(move || handler.handle(&http_req))
        .await
        .unwrap_or_else(|_| HttpResponse::text(500, "internal handler error"));

    let status = StatusCode::from_u16(http_resp.status_code).unwrap_or(StatusCode::OK);
    let mut builder = Response::builder()
        .status(status)
        .header("server", "gserver-http/0.1.0");
    if let Some(hdrs) = builder.headers_mut() {
        for (k, v) in &http_resp.headers {
            if k.eq_ignore_ascii_case("content-length") || k.eq_ignore_ascii_case("connection") {
                continue;
            }
            if let (Ok(hn), Ok(hv)) = (
                HeaderName::from_bytes(k.as_bytes()),
                HeaderValue::from_str(v),
            ) {
                hdrs.insert(hn, hv);
            }
        }
        for cookie in &http_resp.set_cookies {
            if let Ok(hv) = HeaderValue::from_str(cookie) {
                hdrs.append(SET_COOKIE, hv);
            }
        }
    }

    let body_len = http_resp.body.len();
    let resp_body = if head_only {
        builder = builder.header("content-length", body_len.to_string());
        Body::empty()
    } else {
        Body::from(http_resp.body)
    };
    builder
        .body(resp_body)
        .unwrap_or_else(|_| Response::new(Body::empty()))
}

/// Starts an async `axum` HTTP/1.1 server bound to `addr` (`"127.0.0.1:0"`, `"0.0.0.0:8080"`, etc.).
pub fn spawn_http_server<A, H>(
    addr: A,
    handler: Arc<H>,
    _config: HttpServerConfig,
) -> io::Result<HttpServerHandle>
where
    A: ToSocketAddrs,
    H: HttpHandler,
{
    let std_listener = StdTcpListener::bind(addr)?;
    std_listener.set_nonblocking(true)?;
    let local_addr = std_listener.local_addr()?;

    let active_connections = Arc::new(AtomicU64::new(0));
    let state = Arc::new(AppState {
        handler,
        active_connections: Arc::clone(&active_connections),
    });
    let (shutdown_tx, shutdown_rx) = oneshot::channel::<()>();

    let server_thread = thread::Builder::new()
        .name("gserver-http-axum".to_string())
        .spawn(move || {
            let Ok(rt) = tokio::runtime::Builder::new_multi_thread()
                .worker_threads(2)
                .enable_all()
                .build()
            else {
                return;
            };
            rt.block_on(async move {
                let Ok(listener) = tokio::net::TcpListener::from_std(std_listener) else {
                    return;
                };
                let app = Router::new()
                    .fallback(handle_axum_request::<H>)
                    .with_state(state);
                let _ = axum::serve(
                    listener,
                    app.into_make_service_with_connect_info::<SocketAddr>(),
                )
                .with_graceful_shutdown(async move {
                    let _ = shutdown_rx.await;
                })
                .await;
            });
        })?;

    Ok(HttpServerHandle {
        local_addr,
        active_connections,
        shutdown_tx: Some(shutdown_tx),
        server_thread: Some(server_thread),
    })
}
