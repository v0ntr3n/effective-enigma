#![forbid(unsafe_code)]
//! Nextest setup-script binary (`bake_tables`) that pre-decompresses embedded `.bin.z`/`.zlib`
//! tables once per test run into an aligned `rkyv` cache file and publishes
//! `GSERVER_BAKED_TABLES=<path>` via `$NEXTEST_ENV`.

use std::fs::{self, OpenOptions};
use std::io::Write;
use std::path::PathBuf;

use gserver_data::baked_tables::{
    build_baked_master_tables, compute_embedded_source_hash, validate_baked_file, BAKED_TABLES_ENV,
};

fn default_cache_dir() -> PathBuf {
    if let Ok(target_dir) = std::env::var("CARGO_TARGET_DIR") {
        if !target_dir.trim().is_empty() {
            return PathBuf::from(target_dir).join("nextest").join("baked");
        }
    }
    if let Ok(manifest_dir) = std::env::var("CARGO_MANIFEST_DIR") {
        let candidate = PathBuf::from(manifest_dir)
            .parent()
            .and_then(|p| p.parent())
            .map(|ws| ws.join("target").join("nextest").join("baked"));
        if let Some(dir) = candidate {
            return dir;
        }
    }
    std::env::temp_dir().join("gserver-baked-tables")
}

fn main() {
    let source_hash = compute_embedded_source_hash();
    let hash_prefix = &source_hash[..16.min(source_hash.len())];
    let cache_dir = default_cache_dir();
    fs::create_dir_all(&cache_dir).expect("create baked tables cache directory");

    let out_path = cache_dir.join(format!("master_tables_{hash_prefix}.rkyv"));
    if !validate_baked_file(&out_path) {
        let tables = build_baked_master_tables();
        let bytes = rkyv::to_bytes::<rkyv::rancor::Error>(&tables)
            .expect("serialize BakedMasterTables to rkyv bytes");

        let tmp_path = cache_dir.join(format!(
            "master_tables_{hash_prefix}.{}.tmp",
            std::process::id()
        ));
        fs::write(&tmp_path, &bytes).expect("write temporary baked rkyv archive");
        if let Err(rename_err) = fs::rename(&tmp_path, &out_path) {
            if !validate_baked_file(&out_path) {
                let _ = fs::remove_file(&tmp_path);
                panic!(
                    "failed to atomically install baked archive '{}': {rename_err}",
                    out_path.display()
                );
            }
            let _ = fs::remove_file(&tmp_path);
        }
    }

    let abs_path = fs::canonicalize(&out_path).unwrap_or(out_path);
    let path_str = abs_path.to_string_lossy();
    // Strip Windows extended-length prefix (`\\?\`) if canonicalize added it so downstream paths stay clean.
    let clean_path = path_str.strip_prefix(r"\\?\").unwrap_or(&path_str);

    if let Ok(nextest_env_path) = std::env::var("NEXTEST_ENV") {
        if !nextest_env_path.trim().is_empty() {
            let mut env_file = OpenOptions::new()
                .create(true)
                .append(true)
                .open(&nextest_env_path)
                .unwrap_or_else(|e| panic!("failed to open NEXTEST_ENV '{nextest_env_path}': {e}"));
            writeln!(env_file, "{BAKED_TABLES_ENV}={clean_path}")
                .expect("write GSERVER_BAKED_TABLES to NEXTEST_ENV");
        }
    } else {
        println!("{BAKED_TABLES_ENV}={clean_path}");
    }
}
