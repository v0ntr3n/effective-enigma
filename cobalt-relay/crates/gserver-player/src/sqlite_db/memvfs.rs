//! Instant in-memory SQLite (`memvfs`) template cloning via `sqlite3_serialize` /
//! `sqlite3_deserialize`.
//!
//! Initializes the `gserver-player` schema once per process with `PRAGMA page_size = 512;` and
//! `PRAGMA journal_mode = DELETE;` (required because SQLite's WAL header format is rejected by
//! `sqlite3_deserialize`), captures the serialized database bytes, and clones isolated writable
//! in-memory [`Connection`] instances in microseconds with `SQLITE_DESERIALIZE_RESIZEABLE`.

use std::sync::{Arc, OnceLock};

use rusqlite::{Connection, MAIN_DB};

use crate::error::Result;

use super::sql_ops::{apply_schema, db_err};

/// Minimum SQLite page size (512 bytes) to keep serialized in-memory template images compact.
pub const MEMVFS_PAGE_SIZE: u32 = 512;

/// Immutable serialized SQLite schema snapshot that clones isolated in-memory databases in
/// microseconds without disk I/O or repeated DDL execution.
#[derive(Clone, Debug)]
pub struct SqliteMemTemplate {
    bytes: Arc<[u8]>,
}

static GLOBAL_MEM_TEMPLATE: OnceLock<std::result::Result<SqliteMemTemplate, String>> =
    OnceLock::new();

impl SqliteMemTemplate {
    /// Builds a fresh serialized template containing the full `gserver-player` schema.
    pub fn build() -> Result<Self> {
        Self::build_with_seed(|_| Ok(()))
    }

    /// Builds a serialized template containing the full `gserver-player` schema plus custom seed
    /// rows inserted by `seed` before serialization.
    pub fn build_with_seed<F>(seed: F) -> Result<Self>
    where
        F: FnOnce(&mut Connection) -> Result<()>,
    {
        let mut conn =
            Connection::open_in_memory().map_err(|e| db_err("open memvfs template", e))?;
        conn.execute_batch(&format!(
            "PRAGMA page_size = {MEMVFS_PAGE_SIZE};\
             PRAGMA journal_mode = DELETE;\
             PRAGMA synchronous = OFF;\
             PRAGMA temp_store = MEMORY;"
        ))
        .map_err(|e| db_err("configure memvfs template pragmas", e))?;
        apply_schema(&conn)?;
        seed(&mut conn)?;
        conn.execute_batch(&format!(
            "PRAGMA page_size = {MEMVFS_PAGE_SIZE};\
             PRAGMA journal_mode = DELETE;\
             VACUUM;"
        ))
        .map_err(|e| db_err("vacuum memvfs template", e))?;
        let serialized = conn
            .serialize(MAIN_DB)
            .map_err(|e| db_err("serialize memvfs template", e))?;
        let bytes: Arc<[u8]> = Arc::from(&*serialized);
        Ok(Self { bytes })
    }

    /// Returns the process-wide cached schema template, initialized once on first call.
    pub fn global() -> Result<&'static Self> {
        let cached = GLOBAL_MEM_TEMPLATE.get_or_init(|| Self::build().map_err(|e| e.to_string()));
        match cached {
            Ok(tpl) => Ok(tpl),
            Err(msg) => Err(db_err("global memvfs template", msg)),
        }
    }

    /// Returns the raw serialized SQLite database image bytes.
    pub fn snapshot_bytes(&self) -> &[u8] {
        &self.bytes
    }

    /// Clones a fresh, isolated, writable in-memory [`Connection`] backed by
    /// `SQLITE_DESERIALIZE_RESIZEABLE | SQLITE_DESERIALIZE_FREEONCLOSE`.
    pub fn clone_in_memory(&self) -> rusqlite::Result<Connection> {
        let mut conn = Connection::open_in_memory()?;
        conn.deserialize_read_exact(MAIN_DB, self.bytes.as_ref(), self.bytes.len(), false)?;
        Ok(conn)
    }

    /// Clones a fresh, isolated, read-only in-memory [`Connection`] backed by
    /// `SQLITE_DESERIALIZE_READONLY | SQLITE_DESERIALIZE_FREEONCLOSE`.
    pub fn clone_in_memory_read_only(&self) -> rusqlite::Result<Connection> {
        let mut conn = Connection::open_in_memory()?;
        conn.deserialize_read_exact(MAIN_DB, self.bytes.as_ref(), self.bytes.len(), true)?;
        Ok(conn)
    }
}
