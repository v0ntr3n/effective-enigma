//! Zero-lock loader for the sanitized official VNG Tỉ Võ & Thế Giới snapshot
//! (`crates/gserver-data/src/data/official_tivo_world.json.zlib`).
//!
//! Provides:
//! - O(1) lookup of all 102 captured VNG read-only RPC payloads with dynamic timestamp rebasing
//!   relative to `now_ts` (so every scheduled mode appears open/active regardless of wall-clock date).
//! - Top 50 cross-server Fight Force leaderboard (`top.getWorldFightForceRank`) merged with local
//!   players and sorted descending.
//! - O(1) lookup of all 15 captured real cross-server formations (`Alley` Lv.230 133.7B LC, etc.)
//!   by `(server_id, pid)` or `uid`, with deterministic fallback.

use std::collections::BTreeMap;
use std::sync::OnceLock;

use gserver_gameplay::state_sync::player_json_to_amf3;
use gserver_player::json::JsonValue as PlayerJson;
use gserver_player::PlayerProfile;
use gserver_protocol::Value;
use rustc_hash::FxHashMap;

const MIN_UNIX_TS: i64 = 1_600_000_000;
const MAX_UNIX_TS: i64 = 2_100_000_000;

#[derive(Debug, Clone)]
pub struct OfficialFormationSlot {
    pub pos: u32,
    pub htid: u32,
    pub level: u32,
    pub evolve_level: u32,
    pub awake_rank: u32,
    pub dress_id: u32,
}

#[derive(Debug, Clone)]
pub struct OfficialFormationRoster {
    pub uid: u64,
    pub pid: u64,
    pub server_id: u32,
    pub slots: Vec<OfficialFormationSlot>,
}

#[derive(Debug, Default)]
pub struct TivoWorldSnapshot {
    pub base_ts: u64,
    rpcs: FxHashMap<String, PlayerJson>,
    world_rank_rows: Vec<PlayerJson>,
    formations_by_uid: FxHashMap<u64, Value>,
    formations_by_server_pid: FxHashMap<(u32, u64), Value>,
    formations_list: Vec<Value>,
    formation_rosters: Vec<OfficialFormationRoster>,
}

static GLOBAL_SNAPSHOT: OnceLock<TivoWorldSnapshot> = OnceLock::new();

impl TivoWorldSnapshot {
    /// Returns the process-wide decoded official VNG Tỉ Võ & Thế Giới snapshot.
    pub fn global() -> &'static Self {
        GLOBAL_SNAPSHOT.get_or_init(Self::load_embedded)
    }

    fn load_embedded() -> Self {
        let raw = gserver_data::decode_official_tivo_world_json();
        let Ok(root) = PlayerJson::parse(&raw) else {
            return Self::default();
        };
        let base_ts = root
            .get("base_ts")
            .and_then(PlayerJson::as_u64)
            .unwrap_or(1_796_997_832);
        let mut rpcs = FxHashMap::default();
        if let Some(map) = root.get("rpcs").and_then(PlayerJson::as_object) {
            for (k, v) in map {
                rpcs.insert(k.clone(), v.clone());
            }
        }

        let mut world_rank_rows = Vec::new();
        if let Some(wf) = rpcs.get("top.getWorldFightForceRank") {
            if let Some(rmap) = wf.get("rank").and_then(PlayerJson::as_object) {
                let mut pairs: Vec<(u32, PlayerJson)> = rmap
                    .iter()
                    .map(|(k, v)| (k.parse::<u32>().unwrap_or(u32::MAX), v.clone()))
                    .collect();
                pairs.sort_by_key(|(idx, _)| *idx);
                world_rank_rows = pairs.into_iter().map(|(_, v)| v).collect();
            } else if let Some(rarr) = wf.get("rank").and_then(PlayerJson::as_array) {
                world_rank_rows = rarr.to_vec();
            }
        }

        let mut formations_by_uid = FxHashMap::default();
        let mut formations_by_server_pid = FxHashMap::default();
        let mut formations_list = Vec::new();
        let mut formation_rosters = Vec::new();
        if let Some(farr) = root.get("world_formations").and_then(PlayerJson::as_array) {
            for entry in farr {
                let Some(form_json) = entry.get("formation") else {
                    continue;
                };
                let amf = player_json_to_amf3(form_json);
                let (mut uid, mut sid, mut pid) = (0u64, 0u32, 0u64);
                if let Some(meta) = entry.get("meta") {
                    uid = json_u64(meta.get("uid")).unwrap_or(0);
                    sid = json_u64(meta.get("server_id")).unwrap_or(0) as u32;
                    pid = json_u64(meta.get("pid")).unwrap_or(0);
                    if uid > 0 {
                        formations_by_uid.insert(uid, amf.clone());
                    }
                    if sid > 0 && pid > 0 {
                        formations_by_server_pid.insert((sid, pid), amf.clone());
                    }
                }
                if let Some(roster) = parse_formation_roster(form_json, uid, pid, sid) {
                    formation_rosters.push(roster);
                }
                formations_list.push(amf);
            }
        }

        Self {
            base_ts,
            rpcs,
            world_rank_rows,
            formations_by_uid,
            formations_by_server_pid,
            formations_list,
            formation_rosters,
        }
    }

    /// Raw snapshot JSON for a normalized RPC key (without timestamp rebasing).
    #[must_use]
    pub fn rpc_raw(&self, key: &str) -> Option<&PlayerJson> {
        self.rpcs.get(key)
    }

    /// Cloned snapshot JSON with all Unix timestamps in `[1_600_000_000..=2_100_000_000]`
    /// shifted by `(now_ts - base_ts)` so scheduled windows stay live & open.
    #[must_use]
    pub fn rpc_rebased(&self, key: &str, now_ts: u64) -> Option<PlayerJson> {
        let raw = self.rpcs.get(key)?;
        let delta = now_ts as i64 - self.base_ts as i64;
        Some(rebase_json_timestamps(raw, delta))
    }

    /// Lookup a real captured cross-server formation by `(server_id, pid)`, `uid`, or
    /// deterministic fallback slot so inspecting any Top 50 player returns a rich real squad.
    #[must_use]
    pub fn get_world_formation(
        &self,
        server_id: Option<u32>,
        pid: Option<u64>,
        uid: Option<u64>,
    ) -> Option<Value> {
        if let (Some(sid), Some(p)) = (server_id, pid) {
            if let Some(v) = self.formations_by_server_pid.get(&(sid, p)) {
                return Some(v.clone());
            }
        }
        if let Some(u) = uid {
            if let Some(v) = self.formations_by_uid.get(&u) {
                return Some(v.clone());
            }
        }
        if self.formations_list.is_empty() {
            return None;
        }
        let seed = uid
            .or(pid)
            .or_else(|| server_id.map(u64::from))
            .unwrap_or(0) as usize;
        Some(self.formations_list[seed % self.formations_list.len()].clone())
    }

    #[must_use]
    pub fn world_rank_rows(&self) -> &[PlayerJson] {
        &self.world_rank_rows
    }

    #[must_use]
    pub fn formation_count(&self) -> usize {
        self.formations_list.len()
    }

    #[must_use]
    pub fn formation_rosters(&self) -> &[OfficialFormationRoster] {
        &self.formation_rosters
    }

    #[must_use]
    pub fn rpc_count(&self) -> usize {
        self.rpcs.len()
    }

    /// Builds `top.getWorldFightForceRank` merging the 50 official VNG cross-server top players
    /// with local players, sorted descending by `fight_force`, re-ranked `1..=N`.
    #[must_use]
    pub fn build_world_fight_force_rank(
        &self,
        local_profiles: &[PlayerProfile],
        self_uid: u64,
        offset: usize,
        limit: usize,
    ) -> PlayerJson {
        let mut combined: Vec<(u64, u64, PlayerJson)> = Vec::new();
        let mut seen_uids: std::collections::HashSet<u64> = std::collections::HashSet::new();
        for p in local_profiles {
            seen_uids.insert(p.uid);
            combined.push((p.fc, p.uid, profile_to_world_rank_row(p, 0)));
        }
        for row in &self.world_rank_rows {
            let ruid = json_u64(row.get("uid")).unwrap_or(0);
            if ruid > 0 && seen_uids.contains(&ruid) {
                continue;
            }
            let fc = json_u64(row.get("fight_force")).unwrap_or(0);
            combined.push((fc, ruid, row.clone()));
        }
        combined.sort_by(|a, b| b.0.cmp(&a.0).then_with(|| a.1.cmp(&b.1)));

        let mut rank_obj = BTreeMap::new();
        let mut self_entry: Option<PlayerJson> = None;
        for (idx, (_, ruid, mut row)) in combined.into_iter().enumerate() {
            let r = (idx + 1) as u32;
            if let PlayerJson::Object(ref mut m) = row {
                m.insert("rank".into(), PlayerJson::from(r));
            }
            if ruid == self_uid {
                self_entry = Some(row.clone());
            }
            if idx >= offset && rank_obj.len() < limit {
                rank_obj.insert(r.to_string(), row);
            }
        }
        let self_json = self_entry.unwrap_or_else(|| {
            local_profiles
                .iter()
                .find(|p| p.uid == self_uid)
                .map(|p| profile_to_world_rank_row(p, 1))
                .unwrap_or_else(PlayerJson::empty_object)
        });
        PlayerJson::Object(BTreeMap::from([
            ("rank".to_string(), PlayerJson::Object(rank_obj)),
            ("self".to_string(), self_json),
        ]))
    }
}

pub fn parse_formation_roster(
    form_json: &PlayerJson,
    uid: u64,
    pid: u64,
    server_id: u32,
) -> Option<OfficialFormationRoster> {
    let pos_map = form_json.get("position")?.as_object()?;
    let all_heros = form_json.get("allHeros")?.as_object()?;
    let mut keyed: Vec<(u32, u64)> = pos_map
        .iter()
        .filter_map(|(k, v)| {
            let slot_1 = k.parse::<u32>().ok()?;
            let hid = json_u64(Some(v))?;
            if (1..=6).contains(&slot_1) && hid > 0 {
                Some((slot_1, hid))
            } else {
                None
            }
        })
        .collect();
    keyed.sort_by_key(|&(slot_1, _)| slot_1);

    let mut slots = Vec::with_capacity(6);
    let mut seen_htids: Vec<u32> = Vec::with_capacity(6);
    for (slot_1, hid) in keyed {
        let hid_key = hid.to_string();
        let Some(hero) = all_heros.get(&hid_key) else {
            continue;
        };
        let htid = json_u64(hero.get("htid")).unwrap_or(0) as u32;
        if htid == 0 || htid > 20_000 || seen_htids.contains(&htid) {
            continue;
        }
        if !gserver_data::is_protagonist_htid(htid)
            && gserver_data::hero_skill_entry_by_htid(htid).is_none()
            && gserver_data::find_inherited_tier_skill_entry(htid).is_none()
        {
            continue;
        }
        seen_htids.push(htid);
        slots.push(OfficialFormationSlot {
            pos: slot_1.saturating_sub(1).min(5),
            htid,
            level: json_u64(hero.get("level")).unwrap_or(100).clamp(1, 250) as u32,
            evolve_level: json_u64(hero.get("evolve_level")).unwrap_or(5).min(25) as u32,
            awake_rank: json_u64(hero.get("awake_rank")).unwrap_or(0).min(6) as u32,
            dress_id: json_u64(hero.get("dress_id")).unwrap_or(0) as u32,
        });
        if slots.len() >= 6 {
            break;
        }
    }
    if slots.is_empty() {
        return None;
    }
    Some(OfficialFormationRoster {
        uid,
        pid,
        server_id,
        slots,
    })
}

pub fn json_u64(v: Option<&PlayerJson>) -> Option<u64> {
    let val = v?;
    val.as_u64()
        .or_else(|| val.as_i64().and_then(|n| u64::try_from(n).ok()))
        .or_else(|| val.as_f64().filter(|f| *f >= 0.0).map(|f| f as u64))
        .or_else(|| val.as_str().and_then(|s| s.trim().parse::<u64>().ok()))
}

pub fn rebase_json_timestamps(v: &PlayerJson, delta: i64) -> PlayerJson {
    if delta == 0 {
        return v.clone();
    }
    match v {
        PlayerJson::Object(map) => {
            let mut out = BTreeMap::new();
            for (k, val) in map {
                out.insert(k.clone(), rebase_json_timestamps(val, delta));
            }
            PlayerJson::Object(out)
        }
        PlayerJson::Array(arr) => PlayerJson::Array(
            arr.iter()
                .map(|item| rebase_json_timestamps(item, delta))
                .collect(),
        ),
        other => {
            if let Some(iv) = other.as_i64() {
                if (MIN_UNIX_TS..=MAX_UNIX_TS).contains(&iv) {
                    return PlayerJson::from(iv.saturating_add(delta).max(1) as u64);
                }
            } else if let Some(fv) = other.as_f64() {
                let iv = fv as i64;
                if (fv - iv as f64).abs() < 0.001 && (MIN_UNIX_TS..=MAX_UNIX_TS).contains(&iv) {
                    return PlayerJson::from(iv.saturating_add(delta).max(1) as u64);
                }
            }
            other.clone()
        }
    }
}

/// Overlay local player identity fields onto a cloned snapshot object when present.
pub fn overlay_player_fields(obj: &mut BTreeMap<String, PlayerJson>, p: &PlayerProfile) {
    let pid_u64 = p.pid.parse::<u64>().unwrap_or(p.uid);
    if obj.contains_key("uid") {
        obj.insert("uid".into(), PlayerJson::from(p.uid));
    }
    if obj.contains_key("pid") {
        obj.insert("pid".into(), PlayerJson::from(pid_u64));
    }
    if obj.contains_key("uname") {
        obj.insert("uname".into(), PlayerJson::from(p.uname.clone()));
    }
    if obj.contains_key("level") {
        obj.insert("level".into(), PlayerJson::from(p.level.max(1)));
    }
    if obj.contains_key("vip") {
        obj.insert("vip".into(), PlayerJson::from(p.vip));
    }
    if obj.contains_key("utid") {
        obj.insert("utid".into(), PlayerJson::from(p.utid.max(1)));
    }
    if obj.contains_key("htid") {
        obj.insert("htid".into(), PlayerJson::from(p.utid.max(1)));
    }
    if obj.contains_key("dress_id") {
        obj.insert("dress_id".into(), PlayerJson::from(p.dress_id.max(1)));
    }
    if obj.contains_key("server_id") {
        obj.insert("server_id".into(), PlayerJson::from(p.server_id));
    }
    if let Some(ff) = obj.get("fight_force") {
        if ff.as_str().is_some() {
            obj.insert("fight_force".into(), PlayerJson::from(p.fc.to_string()));
        } else {
            obj.insert("fight_force".into(), PlayerJson::from(p.fc));
        }
    }
}

pub fn profile_to_world_rank_row(p: &PlayerProfile, rank: u32) -> PlayerJson {
    let pid_u64 = p.pid.parse::<u64>().unwrap_or(p.uid);
    let mut m = BTreeMap::new();
    m.insert("rank".into(), PlayerJson::from(rank));
    m.insert("uid".into(), PlayerJson::from(p.uid));
    m.insert("server_id".into(), PlayerJson::from(p.server_id));
    m.insert("pid".into(), PlayerJson::from(pid_u64));
    m.insert("vip".into(), PlayerJson::from(p.vip));
    m.insert("uname".into(), PlayerJson::from(p.uname.clone()));
    m.insert("guild_id".into(), PlayerJson::from(p.guild_id));
    m.insert("level".into(), PlayerJson::from(p.level.max(1)));
    m.insert("fight_force".into(), PlayerJson::from(p.fc));
    m.insert("utid".into(), PlayerJson::from(p.utid.max(1)));
    m.insert("htid".into(), PlayerJson::from(p.utid.max(1)));
    m.insert("dress_id".into(), PlayerJson::from(p.dress_id.max(1)));
    m.insert("avatar_id".into(), PlayerJson::from(p.avatar_id));
    m.insert("quality".into(), PlayerJson::from(5u32));
    m.insert("guild_name".into(), PlayerJson::from(String::new()));
    m.insert("guild_icon".into(), PlayerJson::from(1u32));
    m.insert("title_id".into(), PlayerJson::from(0u32));
    m.insert("praised_num".into(), PlayerJson::from(0u32));
    PlayerJson::Object(m)
}
