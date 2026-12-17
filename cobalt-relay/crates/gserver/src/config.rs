//! Zero-dependency TOML + CLI configuration loader for `gserver`.

use std::fs;
use std::io;
use std::path::{Path, PathBuf};

use std::time::{SystemTime, UNIX_EPOCH};

use gserver_player::{StarterHeroSeed, StarterItemSeed, StarterPackConfig};

/// Formats `unix_secs` as a 14-digit `"YYYYMMDD080000"` UTC date string so 7-day open-server
/// activities (`ActStarLevelData:isopen()`, `ActStarRainData`, `OpenCarnival`) stay within
/// their active window on newly booted servers.
pub fn format_open_server_time_for_ts(unix_secs: u64) -> String {
    // Howard Hinnant's civil_from_days algorithm (UTC)
    let z = (unix_secs / 86_400) as i64 + 719_468;
    let era = if z >= 0 { z } else { z - 146_096 } / 146_097;
    let doe = (z - era * 146_097) as u64;
    let yoe = (doe - doe / 1_460 + doe / 36_524 - doe / 146_096) / 365;
    let y = (yoe as i64) + era * 400;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    let year = if m <= 2 { y + 1 } else { y };
    format!("{:04}{:02}{:02}080000", year.clamp(2020, 9999), m, d)
}

/// Normalizes legacy hardcoded `server_open_time` defaults (`"20261124080000"` / `"20261124090000"`)
/// or malformed `<14`-digit strings to today's `"YYYYMMDD080000"`.
pub fn normalize_live_server_open_time(raw: &str, now_ts: u64) -> String {
    if raw.len() < 14
        || !raw.bytes().take(14).all(|b| b.is_ascii_digit())
        || matches!(raw, "20261124080000" | "20261124090000")
    {
        format_open_server_time_for_ts(now_ts)
    } else {
        raw[..14].to_string()
    }
}

/// Unified runtime configuration for both HTTP MAPI/Auth and TCP AMF3 Game Server listeners.
#[derive(Clone, Debug)]
pub struct DaemonConfig {
    pub http_bind: String,
    pub tcp_bind: String,
    pub public_host: String,
    pub data_dir: PathBuf,
    pub db_export_dir: Option<PathBuf>,
    pub bxh_snapshot_path: Option<PathBuf>,
    pub strict_session: bool,
    pub strict_sign: bool,
    pub strict_auth_sig: bool,
    pub strict_auth_token: bool,
    pub verify_tickets: bool,
    pub strict_rpc: bool,
    pub print_bound_addrs: bool,
    pub compress_s2c_threshold: usize,
    pub starter: StarterPackConfig,
}

/// Deterministic fallback UTC timestamp (`2026-12-01T00:00:00Z`) for reproducible test configs.
pub const DEFAULT_DETERMINISTIC_NOW_TS: u64 = 1_796_000_000;

impl Default for DaemonConfig {
    fn default() -> Self {
        let now_ts = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .map(|d| d.as_secs())
            .unwrap_or(DEFAULT_DETERMINISTIC_NOW_TS);
        Self::with_open_time_ts(now_ts)
    }
}

impl DaemonConfig {
    /// Constructs a deterministic default configuration with an explicit `server_open_time`
    /// timestamp (no wall-clock reads, no env-var statics, no CWD probing).
    pub fn with_open_time_ts(now_ts: u64) -> Self {
        let starter = StarterPackConfig {
            initial_level: 10,
            initial_vip: 8,
            gold: 88_888,
            gold_bind: 50_000,
            copper: 10_000_000,
            execution: 300,
            energy: 150,
            server_open_time: format_open_server_time_for_ts(now_ts),
            default_group_id: "2900161".to_string(),
            server_id: 2900161,
            companion_heroes: vec![
                StarterHeroSeed {
                    htid: 201,
                    level: 10,
                    evolve_level: 1,
                    auto_deploy_slot: Some(2),
                },
                StarterHeroSeed {
                    htid: 406,
                    level: 10,
                    evolve_level: 1,
                    auto_deploy_slot: Some(3),
                },
            ],
            starter_items: vec![
                StarterItemSeed {
                    item_template_id: 16012,
                    count: 50,
                },
                StarterItemSeed {
                    item_template_id: 22102,
                    count: 20,
                },
                StarterItemSeed {
                    item_template_id: 22202,
                    count: 20,
                },
                StarterItemSeed {
                    item_template_id: 112_001, // Bách Luyện Kiếm (type=1 weapon)
                    count: 1,
                },
                StarterItemSeed {
                    item_template_id: 122_001, // Thanh Đồng Khôi (type=2 helmet)
                    count: 1,
                },
                StarterItemSeed {
                    item_template_id: 132_001, // Thanh Đồng Giáp (type=3 armor)
                    count: 1,
                },
                StarterItemSeed {
                    item_template_id: 142_001, // Mỹ Ngọc Liên (type=4 necklace)
                    count: 1,
                },
                StarterItemSeed {
                    item_template_id: 182_001, // Đại Uyển (type=5 horse)
                    count: 1,
                },
                StarterItemSeed {
                    item_template_id: 192_001, // Dược Ngư Ấn (type=6 book)
                    count: 1,
                },
                StarterItemSeed {
                    item_template_id: 50_101,
                    count: 160,
                },
                StarterItemSeed {
                    item_template_id: 3_113_001,
                    count: 20,
                },
                StarterItemSeed {
                    item_template_id: 17_004,
                    count: 20,
                },
            ],
            ..StarterPackConfig::default()
        };

        Self {
            http_bind: "127.0.0.1:8080".to_string(),
            tcp_bind: "127.0.0.1:8160".to_string(),
            public_host: "127.0.0.1".to_string(),
            data_dir: PathBuf::from("./data"),
            db_export_dir: None,
            bxh_snapshot_path: Some(PathBuf::from("./official_bxh_snapshot.json")),
            strict_session: true,
            strict_sign: false,
            strict_auth_sig: false,
            strict_auth_token: false,
            verify_tickets: true,
            strict_rpc: false,
            print_bound_addrs: false,
            compress_s2c_threshold: 512,
            starter,
        }
    }

    /// Constructs a fully deterministic, isolated test configuration bound to ephemeral loopback
    /// ports (`127.0.0.1:0`) with all strict verification gates enabled and zero ambient state.
    pub fn for_test(data_dir: PathBuf, now_ts: u64) -> Self {
        let mut cfg = Self {
            http_bind: "127.0.0.1:0".to_string(),
            tcp_bind: "127.0.0.1:0".to_string(),
            public_host: "127.0.0.1".to_string(),
            data_dir,
            bxh_snapshot_path: None,
            compress_s2c_threshold: 256,
            ..Self::with_open_time_ts(now_ts)
        };
        cfg.enable_strict_all();
        cfg
    }

    /// Constructs an ephemeral loopback configuration with every strict verification gate enabled.
    pub fn strict_all(data_dir: PathBuf) -> Self {
        let mut cfg = Self {
            http_bind: "127.0.0.1:0".to_string(),
            tcp_bind: "127.0.0.1:0".to_string(),
            public_host: "127.0.0.1".to_string(),
            data_dir,
            bxh_snapshot_path: None,
            compress_s2c_threshold: 256,
            ..Self::default()
        };
        cfg.enable_strict_all();
        cfg
    }

    /// Enables strict HTTP signature, auth token, session cookie, login ticket, and RPC enforcement.
    pub fn enable_strict_all(&mut self) {
        self.strict_session = true;
        self.strict_sign = true;
        self.strict_auth_sig = true;
        self.strict_auth_token = true;
        self.verify_tickets = true;
        self.strict_rpc = true;
    }

    /// Parses a flat `key = value` TOML file into `self`.
    pub fn load_toml_file(&mut self, path: impl AsRef<Path>) -> io::Result<()> {
        let content = fs::read_to_string(path)?;
        self.apply_toml_str(&content);
        Ok(())
    }

    pub fn apply_toml_str(&mut self, content: &str) {
        let Ok(root) = toml::from_str::<toml::Value>(content) else {
            return;
        };
        let Some(table) = root.as_table() else {
            return;
        };
        let mut flat = Vec::new();
        for (k, v) in table {
            if let Some(sub) = v.as_table() {
                for (sk, sv) in sub {
                    flat.push((sk.as_str(), sv));
                }
            } else {
                flat.push((k.as_str(), v));
            }
        }
        let as_bool = |v: &toml::Value| -> Option<bool> {
            v.as_bool()
                .or_else(|| v.as_integer().map(|n| n != 0))
                .or_else(|| v.as_str().map(|s| s == "true" || s == "1"))
        };
        let as_u64 = |v: &toml::Value| -> Option<u64> {
            v.as_integer()
                .and_then(|n| u64::try_from(n).ok())
                .or_else(|| v.as_str().and_then(|s| s.parse().ok()))
        };
        for (key, val) in flat {
            match key {
                "http_bind" => {
                    if let Some(s) = val.as_str() {
                        self.http_bind = s.to_string();
                    }
                }
                "tcp_bind" => {
                    if let Some(s) = val.as_str() {
                        self.tcp_bind = s.to_string();
                    }
                }
                "public_host" => {
                    if let Some(s) = val.as_str() {
                        self.public_host = s.to_string();
                    }
                }
                "data_dir" => {
                    if let Some(s) = val.as_str() {
                        self.data_dir = PathBuf::from(s);
                    }
                }
                "db_export_dir" => {
                    if let Some(s) = val.as_str().filter(|s| !s.is_empty()) {
                        self.db_export_dir = Some(PathBuf::from(s));
                    }
                }
                "bxh_snapshot_path" => {
                    if let Some(s) = val.as_str().filter(|s| !s.is_empty()) {
                        self.bxh_snapshot_path = Some(PathBuf::from(s));
                    }
                }
                "strict_session" => {
                    if let Some(b) = as_bool(val) {
                        self.strict_session = b;
                    }
                }
                "strict_sign" => {
                    if let Some(b) = as_bool(val) {
                        self.strict_sign = b;
                    }
                }
                "strict_auth_sig" => {
                    if let Some(b) = as_bool(val) {
                        self.strict_auth_sig = b;
                    }
                }
                "strict_auth_token" => {
                    if let Some(b) = as_bool(val) {
                        self.strict_auth_token = b;
                    }
                }
                "verify_tickets" => {
                    if let Some(b) = as_bool(val) {
                        self.verify_tickets = b;
                    }
                }
                "strict_rpc" => {
                    if let Some(b) = as_bool(val) {
                        self.strict_rpc = b;
                    }
                }
                "strict_all" => {
                    if let Some(b) = as_bool(val) {
                        self.strict_session = b;
                        self.strict_sign = b;
                        self.strict_auth_sig = b;
                        self.strict_auth_token = b;
                        self.verify_tickets = b;
                        self.strict_rpc = b;
                    }
                }
                "compress_s2c_threshold" => {
                    if let Some(n) = as_u64(val) {
                        self.compress_s2c_threshold = n as usize;
                    }
                }
                "starter_level" => {
                    if let Some(n) = as_u64(val) {
                        self.starter.initial_level = (n as u32).max(1);
                    }
                }
                "starter_vip" => {
                    if let Some(n) = as_u64(val) {
                        self.starter.initial_vip = n as u32;
                    }
                }
                "starter_gold" => {
                    if let Some(n) = as_u64(val) {
                        self.starter.gold = n;
                    }
                }
                "starter_gold_bind" => {
                    if let Some(n) = as_u64(val) {
                        self.starter.gold_bind = n;
                    }
                }
                "starter_copper" => {
                    if let Some(n) = as_u64(val) {
                        self.starter.copper = n;
                    }
                }
                "starter_execution" => {
                    if let Some(n) = as_u64(val) {
                        self.starter.execution = n;
                    }
                }
                "starter_energy" => {
                    if let Some(n) = as_u64(val) {
                        self.starter.energy = n;
                    }
                }
                "server_open_time" => {
                    if let Some(s) = val.as_str().filter(|s| s.len() >= 14) {
                        self.starter.server_open_time = s.to_string();
                    }
                }
                _ => {}
            }
        }
    }

    /// Parses CLI flags (`--config`, `--http-addr`, `--tcp-addr`, `--strict-all`, etc.).
    pub fn from_cli_args<I, S>(args: I) -> Result<Option<Self>, String>
    where
        I: IntoIterator<Item = S>,
        S: AsRef<str>,
    {
        Self::from_cli_args_with_base(Self::default(), args, true)
    }

    /// Parses CLI flags onto an explicitly injected `base` configuration, optionally disabling
    /// ambient CWD `server.toml` auto-discovery for deterministic parallel tests.
    pub fn from_cli_args_with_base<I, S>(
        mut cfg: Self,
        args: I,
        auto_load_cwd_toml: bool,
    ) -> Result<Option<Self>, String>
    where
        I: IntoIterator<Item = S>,
        S: AsRef<str>,
    {
        let vec: Vec<String> = args.into_iter().map(|s| s.as_ref().to_string()).collect();

        // First pass: check --config if provided, or auto-load server.toml if present in CWD
        let mut idx = 0;
        let mut loaded_explicit = false;
        while idx < vec.len() {
            if vec[idx] == "--help" || vec[idx] == "-h" {
                return Ok(None);
            }
            if vec[idx] == "--config" {
                let path = vec
                    .get(idx + 1)
                    .ok_or_else(|| "missing value for --config".to_string())?;
                cfg.load_toml_file(path)
                    .map_err(|e| format!("failed to read config '{path}': {e}"))?;
                loaded_explicit = true;
                idx += 2;
                continue;
            }
            idx += 1;
        }
        if auto_load_cwd_toml && !loaded_explicit && Path::new("server.toml").exists() {
            let _ = cfg.load_toml_file("server.toml");
        }

        // Second pass: apply CLI overrides
        idx = 0;
        while idx < vec.len() {
            match vec[idx].as_str() {
                "--config" => idx += 2,
                "--http-addr" | "--http-bind" => {
                    cfg.http_bind = vec.get(idx + 1).ok_or("missing --http-addr value")?.clone();
                    idx += 2;
                }
                "--tcp-addr" | "--tcp-bind" => {
                    cfg.tcp_bind = vec.get(idx + 1).ok_or("missing --tcp-addr value")?.clone();
                    idx += 2;
                }
                "--public-host" => {
                    cfg.public_host = vec
                        .get(idx + 1)
                        .ok_or("missing --public-host value")?
                        .clone();
                    idx += 2;
                }
                "--data-dir" => {
                    cfg.data_dir =
                        PathBuf::from(vec.get(idx + 1).ok_or("missing --data-dir value")?);
                    idx += 2;
                }
                "--db-export-dir" => {
                    cfg.db_export_dir = Some(PathBuf::from(
                        vec.get(idx + 1).ok_or("missing --db-export-dir value")?,
                    ));
                    idx += 2;
                }
                "--strict-all" => {
                    cfg.enable_strict_all();
                    idx += 1;
                }
                "--strict-sign" => {
                    cfg.strict_sign = true;
                    idx += 1;
                }
                "--strict-auth-sig" => {
                    cfg.strict_auth_sig = true;
                    idx += 1;
                }
                "--strict-auth-token" => {
                    cfg.strict_auth_token = true;
                    idx += 1;
                }
                "--strict-rpc" => {
                    cfg.strict_rpc = true;
                    idx += 1;
                }
                "--print-bound-addrs" => {
                    cfg.print_bound_addrs = true;
                    idx += 1;
                }
                "--no-strict-session" => {
                    cfg.strict_session = false;
                    idx += 1;
                }
                "--no-verify-tickets" => {
                    cfg.verify_tickets = false;
                    idx += 1;
                }
                other => return Err(format!("unknown CLI flag: {other}")),
            }
        }

        Ok(Some(cfg))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn for_test_config_is_deterministic_ephemeral_and_strict() {
        let a = DaemonConfig::for_test(PathBuf::from("/tmp/a"), DEFAULT_DETERMINISTIC_NOW_TS);
        let b = DaemonConfig::for_test(PathBuf::from("/tmp/a"), DEFAULT_DETERMINISTIC_NOW_TS);
        assert_eq!(a.http_bind, "127.0.0.1:0");
        assert_eq!(a.tcp_bind, "127.0.0.1:0");
        assert_eq!(a.starter.server_open_time, b.starter.server_open_time);
        assert!(a.strict_session && a.strict_sign && a.strict_auth_sig && a.strict_auth_token);
        assert!(a.verify_tickets && a.strict_rpc);
        assert!(a.bxh_snapshot_path.is_none());
    }

    #[test]
    fn from_cli_args_with_base_skips_ambient_cwd_toml_when_disabled() {
        let base = DaemonConfig::for_test(PathBuf::from("/tmp/iso"), 1_700_000_000);
        let parsed = DaemonConfig::from_cli_args_with_base(
            base,
            ["--public-host", "127.0.0.2", "--no-verify-tickets"],
            false,
        )
        .expect("parse cli")
        .expect("not help");
        assert_eq!(parsed.public_host, "127.0.0.2");
        assert_eq!(parsed.http_bind, "127.0.0.1:0");
        assert_eq!(parsed.tcp_bind, "127.0.0.1:0");
        assert!(!parsed.verify_tickets);
        assert_eq!(
            parsed.starter.server_open_time,
            format_open_server_time_for_ts(1_700_000_000)
        );
    }
}
