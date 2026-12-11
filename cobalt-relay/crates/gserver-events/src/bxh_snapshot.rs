//! Official BXH & Arena Snapshot Loader (`official_bxh_snapshot.json`).
//!
//! Loads public leaderboard snapshots captured from the official server (`top.get`,
//! `top.getWorldFightForceRank`, `arena.enterArena`, and `formation.getOtherPositionInfo`)
//! and pre-normalizes + pre-converts rank tables, player profiles, and formations into AMF3
//! [`Value`]s + O(1) `pid -> uid` indexes at load time.

use std::collections::{BTreeMap, HashMap, HashSet};
use std::fs;
use std::path::Path;

use bytes::Bytes;
use gserver_player::json::JsonValue as PlayerJson;
use gserver_player::PlayerProfile;
use gserver_protocol::amf3::{self, Amf3Object, Value};
use rustc_hash::FxHashMap;

use gserver_gameplay::state_sync::player_json_to_amf3;

const DEFAULT_SNAPSHOT_SERVER_ID: u32 = 2_900_161;

/// Pre-indexed, pre-converted snapshot of official leaderboard & top player formations.
#[derive(Clone, Debug, Default)]
pub struct BxhSnapshot {
    top_tab_ranks_amf3: FxHashMap<String, Value>,
    top_tab_ranks_bytes: FxHashMap<String, Bytes>,
    world_fight_force_rank_amf3: Option<Value>,
    formations_amf3: FxHashMap<u64, Value>,
    formations_bytes: FxHashMap<u64, Bytes>,
    players_amf3_by_uid: FxHashMap<u64, Value>,
    uid_by_pid: FxHashMap<String, u64>,
    arena_players: Vec<SnapshotArenaPlayer>,
}

/// Summary of an arena opponent extracted from the snapshot for seeding `ArenaService`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SnapshotArenaPlayer {
    pub uid: u64,
    pub uname: String,
    pub level: u32,
    pub fight_force: u64,
    pub position: u32,
    pub htid: u32,
}

impl BxhSnapshot {
    /// Loads a snapshot JSON file if present; returns an empty snapshot when missing.
    pub fn load_optional(path: &Path) -> Result<Self, String> {
        if !path.exists() {
            return Ok(Self::default());
        }
        let raw = fs::read_to_string(path)
            .map_err(|e| format!("failed to read BXH snapshot {:?}: {e}", path))?;
        Self::from_json_str(&raw)
    }

    pub fn from_json_str(raw: &str) -> Result<Self, String> {
        let root = PlayerJson::parse(raw).map_err(|e| format!("invalid BXH snapshot JSON: {e}"))?;
        let mut snap = Self::default();
        let mut raw_players_by_uid: HashMap<u64, PlayerJson> = HashMap::new();

        if let Some(top_obj) = root.get("top").and_then(PlayerJson::as_object) {
            for (tab, tab_val) in top_obj {
                let mut index_player_entry = |entry: &PlayerJson| {
                    if let Some(uid) = json_as_u64(entry.get("uid")) {
                        if let Some(pid) = entry
                            .get("pid")
                            .and_then(PlayerJson::as_str)
                            .filter(|s| !s.is_empty())
                        {
                            snap.uid_by_pid.entry(pid.to_string()).or_insert(uid);
                        }
                        if let std::collections::hash_map::Entry::Vacant(vac) =
                            raw_players_by_uid.entry(uid)
                        {
                            let normalized =
                                ensure_row_server_id(entry, DEFAULT_SNAPSHOT_SERVER_ID);
                            snap.players_amf3_by_uid
                                .insert(uid, player_json_to_amf3(&normalized));
                            vac.insert(normalized);
                        }
                    }
                };

                if let Some(rank_map) = tab_val.get("rank").and_then(PlayerJson::as_object) {
                    for entry in rank_map.values() {
                        index_player_entry(entry);
                    }
                } else if let Some(rank_arr) = tab_val.get("rank").and_then(PlayerJson::as_array) {
                    for entry in rank_arr {
                        index_player_entry(entry);
                    }
                }

                let rank_amf3 = match tab_val.get("rank") {
                    Some(rank_val) => player_json_to_amf3(&ensure_rank_rows_server_id(
                        rank_val,
                        DEFAULT_SNAPSHOT_SERVER_ID,
                    )),
                    None => Value::empty_array(),
                };
                if let Ok(raw) = amf3::encode(&rank_amf3) {
                    snap.top_tab_ranks_bytes
                        .insert(tab.clone(), Bytes::from(raw));
                }
                snap.top_tab_ranks_amf3.insert(tab.clone(), rank_amf3);
            }
        }

        if let Some(wf) = root.get("world_fight_force") {
            if !matches!(wf, PlayerJson::Null) {
                let rank_amf3 = match wf.get("rank") {
                    Some(rank_val) => player_json_to_amf3(&ensure_rank_rows_server_id(
                        rank_val,
                        DEFAULT_SNAPSHOT_SERVER_ID,
                    )),
                    None => Value::empty_array(),
                };
                snap.world_fight_force_rank_amf3 = Some(rank_amf3);
            }
        }

        if let Some(fmap) = root.get("formations").and_then(PlayerJson::as_object) {
            for (uid_str, fval) in fmap {
                if let Ok(uid) = uid_str.parse::<u64>() {
                    let sanitized = sanitize_snapshot_formation(fval);
                    let amf_val = player_json_to_amf3(&sanitized);
                    if let Ok(raw) = amf3::encode(&amf_val) {
                        snap.formations_bytes.insert(uid, Bytes::from(raw));
                    }
                    snap.formations_amf3.insert(uid, amf_val);
                }
            }
        }

        snap.arena_players = extract_arena_players_from_json(&root, &raw_players_by_uid);
        Ok(snap)
    }

    pub fn is_loaded(&self) -> bool {
        !self.top_tab_ranks_amf3.is_empty()
            || !self.formations_amf3.is_empty()
            || !self.arena_players.is_empty()
            || self.world_fight_force_rank_amf3.is_some()
    }

    #[inline]
    pub fn has_top_tab(&self, tab: &str) -> bool {
        self.top_tab_ranks_amf3.contains_key(tab)
    }

    /// Returns a zero-copy pre-encoded AMF3 `Bytes` buffer for a cached leaderboard tab.
    #[inline]
    pub fn top_tab_rank_bytes(&self, tab: &str) -> Option<Bytes> {
        self.top_tab_ranks_bytes.get(tab).cloned()
    }

    /// Returns a zero-copy pre-encoded AMF3 `Bytes` buffer for a cached player formation.
    #[inline]
    pub fn formation_bytes(&self, uid: u64) -> Option<Bytes> {
        self.formations_bytes.get(&uid).cloned()
    }

    #[inline]
    pub fn has_world_fight_force(&self) -> bool {
        self.world_fight_force_rank_amf3.is_some() || self.has_top_tab("fight_force_max")
    }

    /// Serves `top.get(tab)` using pre-converted snapshot rank entries when available,
    /// only invoking `local_profiles_fn` when `tab` is absent from the snapshot.
    pub fn build_top_get_reply_with<'a, F, I>(
        &self,
        tab: &str,
        self_profile: Option<&PlayerProfile>,
        local_profiles_fn: F,
    ) -> Value
    where
        F: FnOnce() -> I,
        I: IntoIterator<Item = &'a PlayerProfile>,
    {
        if let Some(rank_amf3) = self.top_tab_ranks_amf3.get(tab) {
            return compose_rank_and_self_amf3(rank_amf3.clone(), self_profile, None);
        }

        let sorted = collect_sorted_local_profiles(tab, local_profiles_fn());
        let mut rank_obj = Amf3Object::anonymous_dynamic();
        let mut self_rank: Option<u32> = None;
        for (idx, prof) in sorted.into_iter().take(50).enumerate() {
            let r = (idx + 1) as u32;
            if self_profile.is_some_and(|sp| sp.uid == prof.uid) {
                self_rank = Some(r);
            }
            rank_obj.insert(
                r.to_string(),
                player_json_to_amf3(&build_self_rank_entry(prof, Some(r))),
            );
        }
        let rank_val = if rank_obj.dynamic_members.is_empty() {
            Value::empty_array()
        } else {
            Value::Object(rank_obj)
        };
        compose_rank_and_self_amf3(rank_val, self_profile, self_rank)
    }

    /// Serves `top.get(tab)` from a slice of local profiles.
    pub fn build_top_get_reply(
        &self,
        tab: &str,
        self_profile: Option<&PlayerProfile>,
        local_profiles: &[PlayerProfile],
    ) -> Value {
        self.build_top_get_reply_with(tab, self_profile, || local_profiles.iter())
    }

    /// Serves `top.getWorldFightForceRank`, only invoking `local_profiles_fn` when neither
    /// `world_fight_force` nor `top.fight_force_max` is present in the snapshot.
    pub fn build_world_fight_force_reply_with<'a, F, I>(
        &self,
        self_profile: Option<&PlayerProfile>,
        local_profiles_fn: F,
    ) -> Value
    where
        F: FnOnce() -> I,
        I: IntoIterator<Item = &'a PlayerProfile>,
    {
        if let Some(ref rank_amf3) = self.world_fight_force_rank_amf3 {
            return compose_rank_and_self_amf3(rank_amf3.clone(), self_profile, None);
        }
        self.build_top_get_reply_with("fight_force_max", self_profile, local_profiles_fn)
    }

    /// Serves `top.getWorldFightForceRank` from a slice of local profiles.
    pub fn build_world_fight_force_reply(
        &self,
        self_profile: Option<&PlayerProfile>,
        local_profiles: &[PlayerProfile],
    ) -> Value {
        self.build_world_fight_force_reply_with(self_profile, || local_profiles.iter())
    }

    /// Serves `top.getSelf(tab)` directly by building only the caller's `"self"` rank entry
    /// (without materializing 50 AMF3 leaderboard rows).
    pub fn build_top_self_reply_with<'a, F, I>(
        &self,
        tab: &str,
        self_profile: Option<&PlayerProfile>,
        local_profiles_fn: F,
    ) -> Value
    where
        F: FnOnce() -> I,
        I: IntoIterator<Item = &'a PlayerProfile>,
    {
        let Some(p) = self_profile else {
            return Value::empty_array();
        };
        if self.top_tab_ranks_amf3.contains_key(tab) {
            return player_json_to_amf3(&build_self_rank_entry(p, None));
        }
        let sorted = collect_sorted_local_profiles(tab, local_profiles_fn());
        let self_rank = sorted
            .into_iter()
            .take(50)
            .position(|prof| prof.uid == p.uid)
            .map(|idx| (idx + 1) as u32);
        player_json_to_amf3(&build_self_rank_entry(p, self_rank))
    }

    /// Serves `top.getUserInfo(uid)` from the pre-converted snapshot in O(1).
    pub fn get_user_info(&self, target_uid: u64) -> Option<Value> {
        self.players_amf3_by_uid.get(&target_uid).cloned()
    }

    /// Finds a captured snapshot player's `uid` by `pid` in O(1) (used by `top.getFullPlatFormation` / `tmTop.getFormation`).
    pub fn find_uid_by_pid(&self, pid: &str) -> Option<u64> {
        self.uid_by_pid.get(pid).copied()
    }

    /// Serves `formation.getOtherPositionInfo(uid)` / `top.getFormation` from the pre-sanitized
    /// and pre-converted snapshot in O(1).
    pub fn get_other_formation(&self, target_uid: u64) -> Option<Value> {
        self.formations_amf3.get(&target_uid).cloned()
    }

    /// Returns arena ladder entries extracted at load time from `top.arena` or `arena.res.top10`.
    pub fn extract_arena_players(&self) -> Vec<SnapshotArenaPlayer> {
        self.arena_players.clone()
    }
}

fn collect_sorted_local_profiles<'a, I>(tab: &str, local_profiles: I) -> Vec<&'a PlayerProfile>
where
    I: IntoIterator<Item = &'a PlayerProfile>,
{
    let mut sorted: Vec<&'a PlayerProfile> = local_profiles.into_iter().collect();
    match tab {
        "level" => sorted.sort_by(|a, b| b.level.cmp(&a.level).then_with(|| b.fc.cmp(&a.fc))),
        _ => sorted.sort_by(|a, b| b.fc.cmp(&a.fc).then_with(|| b.level.cmp(&a.level))),
    }
    sorted
}

fn compose_rank_and_self_amf3(
    rank_amf3: Value,
    self_profile: Option<&PlayerProfile>,
    self_rank: Option<u32>,
) -> Value {
    let mut out = Amf3Object::anonymous_dynamic();
    out.insert("rank", rank_amf3);
    if let Some(p) = self_profile {
        out.insert(
            "self",
            player_json_to_amf3(&build_self_rank_entry(p, self_rank)),
        );
    }
    Value::Object(out)
}

fn extract_arena_players_from_json(
    root: &PlayerJson,
    players_by_uid: &HashMap<u64, PlayerJson>,
) -> Vec<SnapshotArenaPlayer> {
    let mut out = Vec::new();
    let mut seen = HashSet::new();

    if let Some(rank_map) = root
        .get("top")
        .and_then(|t| t.get("arena"))
        .and_then(|a| a.get("rank"))
        .and_then(PlayerJson::as_object)
    {
        for (pos_str, entry) in rank_map {
            if let (Ok(pos), Some(uid)) = (pos_str.parse::<u32>(), json_as_u64(entry.get("uid"))) {
                if pos > 0 && seen.insert(uid) {
                    out.push(build_snapshot_arena_player(uid, pos, entry, players_by_uid));
                }
            }
        }
    }

    if let Some(res) = root.get("arena").and_then(|a| a.get("res")) {
        for key in ["top10", "opponents"] {
            if let Some(arr) = res.get(key).and_then(PlayerJson::as_array) {
                for entry in arr {
                    let uid = json_as_u64(entry.get("uid")).unwrap_or(0);
                    let pos = json_as_u64(entry.get("position")).unwrap_or(0) as u32;
                    if uid > 0 && pos > 0 && seen.insert(uid) {
                        out.push(build_snapshot_arena_player(uid, pos, entry, players_by_uid));
                    }
                }
            }
        }
    }

    out.sort_by_key(|p| p.position);
    out
}

fn build_snapshot_arena_player(
    uid: u64,
    pos: u32,
    entry: &PlayerJson,
    players_by_uid: &HashMap<u64, PlayerJson>,
) -> SnapshotArenaPlayer {
    let uname = entry
        .get("uname")
        .and_then(PlayerJson::as_str)
        .unwrap_or("Hero")
        .to_string();
    let level = json_as_u64(entry.get("level")).unwrap_or(1) as u32;
    let fight_force = json_as_u64(entry.get("fight_force")).unwrap_or(10_000);
    let htid = json_as_u64(entry.get("htid"))
        .or_else(|| json_as_u64(entry.get("utid")))
        .or_else(|| {
            players_by_uid
                .get(&uid)
                .and_then(|p| json_as_u64(p.get("htid")).or_else(|| json_as_u64(p.get("utid"))))
        })
        .unwrap_or(310) as u32;
    SnapshotArenaPlayer {
        uid,
        uname,
        level,
        fight_force,
        position: pos,
        htid,
    }
}

fn json_as_u64(v: Option<&PlayerJson>) -> Option<u64> {
    match v? {
        PlayerJson::UInt(n) => Some(*n),
        PlayerJson::Int(n) if *n >= 0 => Some(*n as u64),
        PlayerJson::Float(f) if *f >= 0.0 => Some(*f as u64),
        PlayerJson::Str(s) => s.parse::<u64>().ok(),
        _ => None,
    }
}

fn ensure_row_server_id(row: &PlayerJson, default_server_id: u32) -> PlayerJson {
    let mut cloned = row.clone();
    if let PlayerJson::Object(ref mut m) = cloned {
        if json_as_u64(m.get("server_id")).is_none() {
            m.insert("server_id".to_string(), PlayerJson::from(default_server_id));
        }
    }
    cloned
}

fn ensure_rank_rows_server_id(rank_val: &PlayerJson, default_server_id: u32) -> PlayerJson {
    match rank_val {
        PlayerJson::Object(map) => {
            let mut out = BTreeMap::new();
            for (k, v) in map {
                out.insert(k.clone(), ensure_row_server_id(v, default_server_id));
            }
            PlayerJson::Object(out)
        }
        PlayerJson::Array(arr) => PlayerJson::Array(
            arr.iter()
                .map(|v| ensure_row_server_id(v, default_server_id))
                .collect(),
        ),
        other => other.clone(),
    }
}

fn empty_subslot_json(count: u8) -> PlayerJson {
    let mut m = BTreeMap::new();
    for i in 1..=count {
        m.insert(i.to_string(), PlayerJson::Object(BTreeMap::new()));
    }
    PlayerJson::Object(m)
}

fn sanitize_snapshot_formation(fval: &PlayerJson) -> PlayerJson {
    let mut cloned = fval.clone();
    let PlayerJson::Object(ref mut root) = cloned else {
        return cloned;
    };
    let all_heros_keys: HashSet<String> = root
        .get("allHeros")
        .and_then(PlayerJson::as_object)
        .map(|m| m.keys().cloned().collect())
        .unwrap_or_default();

    if let Some(pos_val) = root.get("position").cloned() {
        let mut new_pos = BTreeMap::new();
        match pos_val {
            PlayerJson::Object(map) => {
                for (k, v) in map {
                    let hid = json_as_u64(Some(&v)).unwrap_or(0);
                    if hid > 0
                        && (all_heros_keys.is_empty() || all_heros_keys.contains(&hid.to_string()))
                    {
                        let slot_key = if k == "0" { "1".to_string() } else { k };
                        new_pos.insert(slot_key, PlayerJson::from(hid));
                    }
                }
            }
            PlayerJson::Array(arr) => {
                for (idx, v) in arr.iter().enumerate() {
                    let hid = json_as_u64(Some(v)).unwrap_or(0);
                    if hid > 0
                        && (all_heros_keys.is_empty() || all_heros_keys.contains(&hid.to_string()))
                    {
                        new_pos.insert((idx + 1).to_string(), PlayerJson::from(hid));
                    }
                }
            }
            _ => {}
        }
        root.insert("position".to_string(), PlayerJson::Object(new_pos));
    }

    if let Some(PlayerJson::Object(ref mut heroes)) = root.get_mut("allHeros") {
        for hval in heroes.values_mut() {
            if let PlayerJson::Object(ref mut hm) = hval {
                hm.entry("equip".to_string())
                    .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
                hm.entry("spirit".to_string())
                    .or_insert_with(|| empty_subslot_json(6));
                hm.entry("yanWu".to_string())
                    .or_insert_with(|| empty_subslot_json(4));
                hm.entry("brochure".to_string())
                    .or_insert_with(|| empty_subslot_json(6));
                hm.entry("arrSkill".to_string())
                    .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
                let attr_entry = hm
                    .entry("heroAttr".to_string())
                    .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
                if let PlayerJson::Object(ref mut attrs) = attr_entry {
                    for (num_key, prop_key) in [
                        ("1", "hpBase"),
                        ("4", "meleeDefBase"),
                        ("5", "magicDefBase"),
                        ("9", "generalAtkBase"),
                    ] {
                        if let Some(val) = attrs.remove(num_key) {
                            attrs.entry(prop_key.to_string()).or_insert(val);
                        }
                    }
                }
            }
        }
    }

    for key in [
        "partner",
        "buddy",
        "godanimal",
        "topanimal",
        "bingfu",
        "bingshu",
        "jobSkill",
        "arrCounsellor",
    ] {
        root.entry(key.to_string())
            .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
    }
    root.entry("soulStone".to_string())
        .or_insert_with(|| empty_subslot_json(6));
    root.entry("soulJade".to_string())
        .or_insert_with(|| empty_subslot_json(6));
    root.entry("morePowerOpenCount".to_string())
        .or_insert_with(|| PlayerJson::from(0u32));
    root.entry("morale".to_string())
        .or_insert_with(|| PlayerJson::from(0u32));

    cloned
}

pub fn build_self_rank_entry(p: &PlayerProfile, rank: Option<u32>) -> PlayerJson {
    let mut m = BTreeMap::new();
    if let Some(r) = rank {
        m.insert("rank".to_string(), PlayerJson::from(r));
    }
    m.insert("uid".to_string(), PlayerJson::from(p.uid));
    m.insert("pid".to_string(), PlayerJson::from(p.pid.clone()));
    m.insert("server_id".to_string(), PlayerJson::from(p.server_id));
    m.insert("uname".to_string(), PlayerJson::from(p.uname.clone()));
    m.insert("utid".to_string(), PlayerJson::from(p.utid));
    m.insert("htid".to_string(), PlayerJson::from(p.utid));
    m.insert("level".to_string(), PlayerJson::from(p.level));
    m.insert("vip".to_string(), PlayerJson::from(p.vip));
    m.insert("fight_force".to_string(), PlayerJson::from(p.fc));
    m.insert("quality".to_string(), PlayerJson::from(2u32));
    m.insert("dress_id".to_string(), PlayerJson::from(p.dress_id.max(1)));
    m.insert("avatar_id".to_string(), PlayerJson::from(p.avatar_id));
    m.insert("title_id".to_string(), PlayerJson::from(0u32));
    let praised_num = p
        .va_config
        .get("praised_num")
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0) as u32;
    m.insert("praised_num".to_string(), PlayerJson::from(praised_num));
    m.insert(
        "guild_id".to_string(),
        PlayerJson::from(if p.guild_id > 0 {
            p.guild_id
        } else {
            p.cross_guild_id
        }),
    );
    m.insert(
        "cross_guild_id".to_string(),
        PlayerJson::from(p.cross_guild_id),
    );
    m.insert("guild_name".to_string(), PlayerJson::from(""));
    m.insert("star_normal".to_string(), PlayerJson::from(0u32));
    m.insert("normal".to_string(), PlayerJson::from(0u32));
    m.insert("normal_id".to_string(), PlayerJson::from(0u32));
    m.insert("normal_layer".to_string(), PlayerJson::from(0u32));
    m.insert("max_layer".to_string(), PlayerJson::from(0u32));
    PlayerJson::Object(m)
}

#[cfg(test)]
mod tests {
    use super::*;
    use gserver_player::StarterPackConfig;

    #[test]
    fn snapshot_preindexes_pid_amf3_and_skips_local_scan_on_cached_tabs() {
        let raw = r#"{
            "top": {
                "fight_force_max": {
                    "rank": {
                        "1": { "uid": 700001, "pid": "pid_snap_top1", "uname": "TopHero", "level": 120, "fight_force": 999999, "utid": 1 }
                    }
                },
                "arena": {
                    "rank": {
                        "1": { "uid": 700001, "pid": "pid_snap_top1", "uname": "TopHero", "level": 120, "fight_force": 999999, "htid": 201 }
                    }
                }
            },
            "formations": {
                "700001": {
                    "position": [70000101, 0, 0, 0, 0, 0],
                    "allHeros": {
                        "70000101": { "hid": 70000101, "htid": 1, "level": 120, "heroAttr": { "1": 50000 } }
                    }
                }
            }
        }"#;
        let snap = BxhSnapshot::from_json_str(raw).expect("parse BXH snapshot");
        assert!(snap.is_loaded());
        assert_eq!(snap.find_uid_by_pid("pid_snap_top1"), Some(700001));
        assert_eq!(snap.find_uid_by_pid("missing_pid"), None);

        let uinfo = snap.get_user_info(700001).expect("cached user info");
        assert_eq!(
            uinfo.get_field("server_id").and_then(Value::as_i64),
            Some(2_900_161)
        );

        let form = snap.get_other_formation(700001).expect("cached formation");
        assert_eq!(
            form.get_field("position")
                .and_then(|p| p.get_field("1"))
                .and_then(Value::as_i64),
            Some(70000101)
        );
        assert!(form
            .get_field("allHeros")
            .and_then(|h| h.get_field("70000101"))
            .and_then(|h| h.get_field("heroAttr"))
            .and_then(|a| a.get_field("hpBase"))
            .is_some());

        let caller = PlayerProfile::new_character(
            800_001,
            "pid_caller",
            "2900161",
            1,
            "CallerVN",
            1_795_500_000,
            &StarterPackConfig::default(),
        )
        .expect("new_character");

        // Cached tab MUST NOT invoke local_profiles_fn
        let reply = snap.build_top_get_reply_with(
            "fight_force_max",
            Some(&caller),
            || -> std::slice::Iter<'_, PlayerProfile> {
                panic!("local_profiles_fn must not be invoked when snapshot serves tab");
            },
        );
        assert!(reply
            .get_field("rank")
            .and_then(|r| r.get_field("1"))
            .is_some());
        assert_eq!(
            reply
                .get_field("self")
                .and_then(|s| s.get_field("uid"))
                .and_then(Value::as_i64),
            Some(800_001)
        );

        // Uncached tab computes self rank directly
        let local_list = [caller.clone()];
        let self_only =
            snap.build_top_self_reply_with("level", Some(&caller), || local_list.iter());
        assert_eq!(self_only.get_field("rank").and_then(Value::as_i64), Some(1));
        assert_eq!(
            self_only.get_field("uid").and_then(Value::as_i64),
            Some(800_001)
        );
    }
}
