//! Async HTTP/1.1 server backed by `axum` + `tokio` for `gserver-http` (`MapiService`).

use std::borrow::Cow;
use std::collections::BTreeMap;
use std::io;
use std::net::{SocketAddr, TcpListener as StdTcpListener, ToSocketAddrs};
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::Arc;
use std::thread::{self, JoinHandle};
use std::time::Duration;

use axum::body::{to_bytes, Body};
use axum::extract::{ConnectInfo, Request, State};
use axum::http::header::{HeaderName, HeaderValue, COOKIE, SET_COOKIE};
use axum::http::{Method, StatusCode, Version};
use axum::response::Response;
use axum::Router;
use tokio::sync::oneshot;

use crate::json::JsonValue;
use crate::url::{parse_cookie_header, parse_query_params, split_request_target};

const MAX_BODY_BYTES: usize = 2 * 1024 * 1024;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum HttpMethod {
    Get,
    Post,
    Head,
    Options,
    Other,
}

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
        if name.bytes().all(|b| !b.is_ascii_uppercase()) {
            self.headers.get(name).map(String::as_str)
        } else {
            self.headers
                .get(&name.to_ascii_lowercase())
                .map(String::as_str)
        }
    }

    pub fn cookie(&self, name: &str) -> Option<&str> {
        self.cookies.get(name).map(String::as_str)
    }

    pub fn body_utf8(&self) -> String {
        String::from_utf8_lossy(&self.body).into_owned()
    }

    pub(crate) fn merged_params_cow(&self) -> Cow<'_, BTreeMap<String, String>> {
        if self.body.is_empty() {
            Cow::Borrowed(&self.query)
        } else {
            Cow::Owned(self.merged_params())
        }
    }

    pub fn merged_params(&self) -> BTreeMap<String, String> {
        if self.body.is_empty() {
            return self.query.clone();
        }
        let ct = self.header("content-type").unwrap_or("");
        let body_str = String::from_utf8_lossy(&self.body);
        let trimmed = body_str.trim();
        let is_json = trimmed.starts_with('{')
            || ct
                .as_bytes()
                .windows(b"application/json".len())
                .any(|w| w.eq_ignore_ascii_case(b"application/json"));

        let mut params = if is_json {
            let mut map = BTreeMap::new();
            if let Ok(JsonValue::Object(obj)) = crate::json::parse_json(trimmed) {
                for (k, v) in obj.into_entries() {
                    if let Some(s) = v.into_scalar_string() {
                        map.insert(k, s);
                    }
                }
            }
            map
        } else {
            parse_query_params(body_str.as_ref())
        };
        for (k, v) in &self.query {
            params.insert(k.clone(), v.clone());
        }
        params
    }
}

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
        resp.body = value.to_json_vec();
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
        let (name, value) = (name.into(), value.into());
        if let Some((_, ex)) = self
            .headers
            .iter_mut()
            .find(|(k, _)| k.eq_ignore_ascii_case(&name))
        {
            *ex = value;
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
}

pub fn status_reason(code: u16) -> &'static str {
    match code {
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

pub trait HttpHandler: Send + Sync + 'static {
    fn handle(&self, req: &HttpRequest) -> HttpResponse;

    fn is_inline_route(&self, _req: &HttpRequest) -> bool {
        false
    }
}

impl<F: Fn(&HttpRequest) -> HttpResponse + Send + Sync + 'static> HttpHandler for F {
    fn handle(&self, req: &HttpRequest) -> HttpResponse {
        (self)(req)
    }
}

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
    let _guard = ActiveConnGuard(Arc::clone(&state.active_connections));
    let (parts, body) = req.into_parts();

    let raw_method = parts.method.as_str().to_string();
    let method = match parts.method {
        Method::GET => HttpMethod::Get,
        Method::POST => HttpMethod::Post,
        Method::HEAD => HttpMethod::Head,
        Method::OPTIONS => HttpMethod::Options,
        _ => HttpMethod::Other,
    };
    if method == HttpMethod::Options {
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
        .map_or_else(|| "/".into(), |pq| pq.as_str().to_string());
    let (path, raw_query) = split_request_target(&raw_target);
    let query = parse_query_params(&raw_query);
    let version = match parts.version {
        Version::HTTP_10 => "HTTP/1.0",
        Version::HTTP_2 => "HTTP/2.0",
        _ => "HTTP/1.1",
    }
    .to_string();

    let (mut headers, mut cookies) = (BTreeMap::new(), BTreeMap::new());
    for (name, value) in &parts.headers {
        let val = value.to_str().unwrap_or("");
        if name == COOKIE {
            cookies.extend(parse_cookie_header(val));
        }
        let key = name.as_str().to_owned();
        headers
            .entry(key)
            .and_modify(|e: &mut String| {
                e.push_str(", ");
                e.push_str(val);
            })
            .or_insert_with(|| val.to_owned());
    }

    let Ok(body_bytes) = to_bytes(body, MAX_BODY_BYTES).await else {
        return Response::builder()
            .status(StatusCode::PAYLOAD_TOO_LARGE)
            .body(Body::from("Payload Too Large"))
            .unwrap_or_else(|_| Response::new(Body::empty()));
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
        body: body_bytes.to_vec(),
        remote_addr: Some(remote_addr),
    };

    let http_resp = if state.handler.is_inline_route(&http_req) {
        state.handler.handle(&http_req)
    } else {
        let handler = Arc::clone(&state.handler);
        tokio::task::spawn_blocking(move || handler.handle(&http_req))
            .await
            .unwrap_or_else(|_| HttpResponse::text(500, "internal handler error"))
    };

    let mut builder = Response::builder()
        .status(StatusCode::from_u16(http_resp.status_code).unwrap_or(StatusCode::OK))
        .header("server", "gserver-http/0.1.0");
    if let Some(hdrs) = builder.headers_mut() {
        for (k, v) in &http_resp.headers {
            if !k.eq_ignore_ascii_case("content-length") && !k.eq_ignore_ascii_case("connection") {
                if let (Ok(hn), Ok(hv)) = (
                    HeaderName::from_bytes(k.as_bytes()),
                    HeaderValue::from_str(v),
                ) {
                    hdrs.insert(hn, hv);
                }
            }
        }
        for cookie in &http_resp.set_cookies {
            if let Ok(hv) = HeaderValue::from_str(cookie) {
                hdrs.append(SET_COOKIE, hv);
            }
        }
    }

    let resp_body = if method == HttpMethod::Head {
        builder = builder.header("content-length", http_resp.body.len().to_string());
        Body::empty()
    } else {
        Body::from(http_resp.body)
    };
    builder
        .body(resp_body)
        .unwrap_or_else(|_| Response::new(Body::empty()))
}

pub fn spawn_http_server<A: ToSocketAddrs, H: HttpHandler>(
    addr: A,
    handler: Arc<H>,
    _config: HttpServerConfig,
) -> io::Result<HttpServerHandle> {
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
        .name("gserver-http-axum".into())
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
