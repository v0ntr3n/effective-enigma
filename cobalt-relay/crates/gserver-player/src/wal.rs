use std::fmt::Write as _;
use std::fs::{self, File, OpenOptions};
use std::io::{BufRead, BufReader, Read, Seek, SeekFrom, Write};
use std::path::{Path, PathBuf};

use crate::error::{PlayerError, Result};
use crate::json::{jobj, JsonObjReader, JsonValue};
use crate::models::{Account, PlayerProfile};

pub fn crc32_ieee(bytes: &[u8]) -> u32 {
    crc32fast::hash(bytes)
}

#[derive(Clone, Debug, PartialEq)]
pub enum WalOp {
    UpsertAccount(Box<Account>),
    UpsertPlayer(Box<PlayerProfile>),
    SetCrossGuildState(JsonValue),
    Checkpoint { seq: u64 },
}

impl WalOp {
    pub fn op_tag(&self) -> &'static str {
        match self {
            Self::UpsertAccount(_) => "upsert_account",
            Self::UpsertPlayer(_) => "upsert_player",
            Self::SetCrossGuildState(_) => "set_cross_guild_state",
            Self::Checkpoint { .. } => "checkpoint",
        }
    }

    pub fn to_payload_json(&self) -> JsonValue {
        match self {
            Self::UpsertAccount(acc) => acc.to_json(),
            Self::UpsertPlayer(player) => player.to_storage_json(),
            Self::SetCrossGuildState(state) => state.clone(),
            Self::Checkpoint { seq } => jobj! { "checkpoint_seq" => *seq },
        }
    }

    pub fn from_tag_and_payload(tag: &str, payload: &JsonValue) -> Result<Self> {
        match tag {
            "upsert_account" => Ok(Self::UpsertAccount(Box::new(Account::from_json(payload)?))),
            "upsert_player" => Ok(Self::UpsertPlayer(Box::new(
                PlayerProfile::from_storage_json(payload)?,
            ))),
            "set_cross_guild_state" => Ok(Self::SetCrossGuildState(payload.clone())),
            "checkpoint" => Ok(Self::Checkpoint {
                seq: JsonObjReader::new(payload, "WalCheckpoint")?.req_u64("checkpoint_seq")?,
            }),
            other => Err(PlayerError::Json(format!("unknown WAL op '{other}'"))),
        }
    }
}

#[derive(Clone, Debug, PartialEq)]
pub struct WalRecord {
    pub seq: u64,
    pub timestamp: u64,
    pub op: WalOp,
    pub crc32: u32,
}

impl WalRecord {
    pub fn new(seq: u64, timestamp: u64, op: WalOp) -> Self {
        let payload_str = op.to_payload_json().to_json_string();
        let crc32 = Self::compute_crc32(seq, timestamp, op.op_tag(), &payload_str);
        Self {
            seq,
            timestamp,
            op,
            crc32,
        }
    }

    fn new_encoded(seq: u64, timestamp: u64, op: WalOp) -> (Self, String) {
        let op_tag = op.op_tag();
        let payload_str = op.to_payload_json().to_json_string();
        let crc32 = Self::compute_crc32(seq, timestamp, op_tag, &payload_str);
        let line = Self::format_jsonl_line(seq, timestamp, op_tag, crc32, &payload_str);
        (
            Self {
                seq,
                timestamp,
                op,
                crc32,
            },
            line,
        )
    }

    fn compute_crc32(seq: u64, timestamp: u64, op_tag: &str, payload_str: &str) -> u32 {
        let mut prefix = String::with_capacity(64);
        let _ = write!(prefix, "{seq}:{timestamp}:{op_tag}:");
        let mut hasher = crc32fast::Hasher::new();
        hasher.update(prefix.as_bytes());
        hasher.update(payload_str.as_bytes());
        hasher.finalize()
    }

    fn format_jsonl_line(
        seq: u64,
        timestamp: u64,
        op_tag: &str,
        crc32: u32,
        payload_str: &str,
    ) -> String {
        let mut line = String::with_capacity(payload_str.len() + 96);
        let _ = writeln!(
            line,
            "{{\"crc32\":{crc32},\"op\":\"{op_tag}\",\"payload\":{payload_str},\"seq\":{seq},\"ts\":{timestamp}}}"
        );
        line
    }

    pub fn to_jsonl_line(&self) -> String {
        let payload_str = self.op.to_payload_json().to_json_string();
        Self::format_jsonl_line(
            self.seq,
            self.timestamp,
            self.op.op_tag(),
            self.crc32,
            &payload_str,
        )
    }

    pub fn parse_and_verify(line_str: &str, line: usize) -> Result<Self> {
        let corrupt = |e: PlayerError| PlayerError::WalCorrupted {
            line,
            reason: e.to_string(),
        };
        let val = JsonValue::parse(line_str).map_err(corrupt)?;
        let r = JsonObjReader::new(&val, "WalRecord").map_err(corrupt)?;
        let seq = r.req_u64("seq").map_err(corrupt)?;
        let timestamp = r.req_u64("ts").map_err(corrupt)?;
        let op_tag = r.req_str("op").map_err(corrupt)?;
        let expected_crc = r.req_u32("crc32").map_err(corrupt)?;
        let payload = r.req_val("payload").map_err(corrupt)?;

        let payload_str = payload.to_json_string();
        let actual_crc = Self::compute_crc32(seq, timestamp, &op_tag, &payload_str);
        if actual_crc != expected_crc {
            return Err(PlayerError::WalCorrupted {
                line,
                reason: format!(
                    "CRC32 mismatch: expected 0x{expected_crc:08X}, computed 0x{actual_crc:08X}"
                ),
            });
        }
        let op = WalOp::from_tag_and_payload(&op_tag, payload).map_err(corrupt)?;
        Ok(Self {
            seq,
            timestamp,
            op,
            crc32: expected_crc,
        })
    }
}

pub struct WriteAheadLog {
    path: PathBuf,
    file: Option<File>,
    next_seq: u64,
    size_bytes: u64,
}

#[derive(Clone, Debug, Default)]
pub struct WalScanOutcome {
    pub records: Vec<WalRecord>,
    pub truncated_corrupt_tail_bytes: u64,
    pub max_seq: u64,
}

fn open_append_end(path: &Path) -> Result<File> {
    let mut f = OpenOptions::new()
        .create(true)
        .read(true)
        .append(true)
        .open(path)?;
    f.seek(SeekFrom::End(0))?;
    Ok(f)
}

impl WriteAheadLog {
    pub fn open_and_recover(path: impl AsRef<Path>) -> Result<(Self, WalScanOutcome)> {
        let path = path.as_ref().to_path_buf();
        if let Some(parent) = path.parent() {
            fs::create_dir_all(parent)?;
        }

        let mut outcome = WalScanOutcome::default();
        let mut final_size_bytes = 0u64;
        if path.exists() {
            let file_len = fs::metadata(&path)?.len();
            let mut reader = BufReader::with_capacity(256 * 1024, File::open(&path)?);
            let (mut valid_len, mut cursor, mut line_no) = (0u64, 0u64, 0usize);
            let mut buf = Vec::with_capacity(64 * 1024);

            loop {
                buf.clear();
                let n = reader.read_until(b'\n', &mut buf)?;
                if n == 0 || *buf.last().unwrap_or(&0) != b'\n' {
                    break;
                }
                line_no += 1;
                let line_end = cursor + n as u64;
                let line_bytes = &buf[..n - 1];
                if line_bytes.iter().all(u8::is_ascii_whitespace) {
                    valid_len = line_end;
                    cursor = line_end;
                    continue;
                }
                let Ok(line_str) = std::str::from_utf8(line_bytes) else {
                    if line_end == file_len {
                        break;
                    }
                    return Err(PlayerError::WalCorrupted {
                        line: line_no,
                        reason: "invalid UTF-8 in middle of WAL".into(),
                    });
                };
                match WalRecord::parse_and_verify(line_str, line_no) {
                    Ok(rec) => {
                        outcome.max_seq = outcome.max_seq.max(rec.seq);
                        outcome.records.push(rec);
                        valid_len = line_end;
                        cursor = line_end;
                    }
                    Err(err) => {
                        let mut tail = Vec::new();
                        let _ = reader.read_to_end(&mut tail);
                        if line_end == file_len
                            || tail.iter().all(|b| *b == 0 || b.is_ascii_whitespace())
                        {
                            break;
                        }
                        return Err(err);
                    }
                }
            }
            drop(reader);

            if valid_len < file_len {
                outcome.truncated_corrupt_tail_bytes = file_len - valid_len;
                let f = OpenOptions::new().write(true).open(&path)?;
                f.set_len(valid_len)?;
                f.sync_all()?;
            }
            final_size_bytes = valid_len;
        }

        let file = open_append_end(&path)?;
        Ok((
            Self {
                path,
                file: Some(file),
                next_seq: outcome.max_seq + 1,
                size_bytes: final_size_bytes,
            },
            outcome,
        ))
    }

    pub fn next_seq(&self) -> u64 {
        self.next_seq
    }
    pub fn size_bytes(&self) -> u64 {
        self.size_bytes
    }

    pub fn append(&mut self, timestamp: u64, op: WalOp) -> Result<WalRecord> {
        let (record, line) = WalRecord::new_encoded(self.next_seq, timestamp, op);
        let fh = self
            .file
            .as_mut()
            .ok_or_else(|| PlayerError::Io(std::io::Error::other("WAL file handle closed")))?;
        fh.write_all(line.as_bytes())?;
        fh.sync_data()?;
        self.next_seq += 1;
        self.size_bytes = self.size_bytes.saturating_add(line.len() as u64);
        Ok(record)
    }

    pub fn reset_with_checkpoint(&mut self, timestamp: u64) -> Result<u64> {
        let cp_seq = self.next_seq;
        let (_, line) =
            WalRecord::new_encoded(cp_seq, timestamp, WalOp::Checkpoint { seq: cp_seq });
        let tmp_path = self.path.with_extension("wal.ckpt.tmp");
        {
            let mut tmp = OpenOptions::new()
                .create(true)
                .write(true)
                .truncate(true)
                .open(&tmp_path)?;
            tmp.write_all(line.as_bytes())?;
            tmp.sync_all()?;
        }
        let _ = self.file.take();
        if let Err(err) = fs::rename(&tmp_path, &self.path) {
            let _ = fs::remove_file(&tmp_path);
            self.file = open_append_end(&self.path).ok();
            return Err(err.into());
        }
        if let Some(dir) = self.path.parent().and_then(|p| File::open(p).ok()) {
            let _ = dir.sync_all();
        }
        self.file = Some(open_append_end(&self.path)?);
        self.next_seq = cp_seq + 1;
        self.size_bytes = line.len() as u64;
        Ok(cp_seq)
    }
}
