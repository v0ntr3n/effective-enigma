//! Cross-server formations, guild presidents, extra sub-leaderboards, paginated world
//! fight-force merging, and embedded snapshot integrity tests for [`BxhSnapshot`].

use std::collections::BTreeMap;

use gserver_gameplay::state_sync::player_json_to_amf3;
use gserver_player::json::JsonValue as PlayerJson;
use gserver_player::PlayerProfile;
use gserver_protocol::amf3::Value;
use rustc_hash::FxHashMap;

use super::{
    build_self_rank_entry, compose_rank_and_self_amf3, ensure_rank_rows_server_id,
    ensure_row_server_id, json_as_pid_string, json_as_u64, sanitize_snapshot_formation,
    BxhSnapshot,
};

pub(super) fn collect_rank_rows_vec(
    rank_val: &PlayerJson,
    out_rows: &mut Vec<PlayerJson>,
    uid_by_pid: &mut FxHashMap<String, u64>,
    players_by_uid: &mut FxHashMap<u64, Value>,
) {
    let mut push_row = |entry: &PlayerJson| {
        out_rows.push(entry.clone());
        if let Some(uid) = json_as_u64(entry.get("uid")) {
            if let Some(pid) = json_as_pid_string(entry.get("pid")) {
                uid_by_pid.entry(pid).or_insert(uid);
            }
            players_by_uid
                .entry(uid)
                .or_insert_with(|| player_json_to_amf3(entry));
        }
    };
    if let Some(map) = rank_val.as_object() {
        let mut keyed: Vec<(u64, &PlayerJson)> = map
            .iter()
            .map(|(k, v)| (k.parse::<u64>().unwrap_or(u64::MAX), v))
            .collect();
        keyed.sort_by_key(|&(k, _)| k);
        for (_, v) in keyed {
            push_row(v);
        }
    } else if let Some(arr) = rank_val.as_array() {
        for v in arr {
            push_row(v);
        }
    }
}

pub(super) fn load_world_formations(root: &PlayerJson, default_sid: u32, snap: &mut BxhSnapshot) {
    let Some(arr) = root.get("world_formations").and_then(PlayerJson::as_array) else {
        return;
    };
    for item in arr {
        let Some(fval) = item.get("formation") else {
            continue;
        };
        let meta = item.get("meta");
        let uid = meta.and_then(|m| json_as_u64(m.get("uid"))).unwrap_or(0);
        let sid = meta
            .and_then(|m| json_as_u64(m.get("server_id")))
            .map(|v| v as u32)
            .unwrap_or(default_sid);
        let pid_opt = meta.and_then(|m| json_as_pid_string(m.get("pid")));

        let mut sanitized = sanitize_snapshot_formation(fval);
        if let (PlayerJson::Object(ref mut fobj), Some(meta_val)) = (&mut sanitized, meta) {
            if !fobj.contains_key("userInfo") {
                fobj.insert("userInfo".to_string(), ensure_row_server_id(meta_val, sid));
            }
        }
        let amf_val = player_json_to_amf3(&sanitized);
        if uid > 0 {
            snap.world_formations_by_uid.insert(uid, amf_val.clone());
            if let Some(meta_val) = meta {
                snap.players_amf3_by_uid
                    .entry(uid)
                    .or_insert_with(|| player_json_to_amf3(&ensure_row_server_id(meta_val, sid)));
            }
        }
        if let Some(pid) = pid_opt {
            if uid > 0 {
                snap.uid_by_pid.entry(pid.clone()).or_insert(uid);
            }
            snap.world_formations_by_srv_pid
                .insert((sid, pid.clone()), amf_val.clone());
            snap.world_formations_by_pid.entry(pid).or_insert(amf_val);
        }
    }
}

pub(super) fn load_guild_presidents(root: &PlayerJson, default_sid: u32, snap: &mut BxhSnapshot) {
    let Some(gmap) = root.get("guild_presidents").and_then(PlayerJson::as_object) else {
        return;
    };
    for (gid_str, nested_val) in gmap {
        let Ok(gid) = gid_str.parse::<u64>() else {
            continue;
        };
        let Some(nested_obj) = nested_val.as_object() else {
            continue;
        };
        let mut norm_nested = BTreeMap::new();
        let mut first_flat: Option<PlayerJson> = None;
        for (luid_str, lval) in nested_obj {
            let norm_leader = ensure_row_server_id(lval, default_sid);
            if first_flat.is_none() {
                first_flat = Some(norm_leader.clone());
            }
            norm_nested.insert(luid_str.clone(), norm_leader);
        }
        if let Some(flat_leader) = first_flat {
            snap.guild_presidents_nested
                .insert(gid, player_json_to_amf3(&PlayerJson::Object(norm_nested)));
            snap.guild_presidents_flat
                .insert(gid, player_json_to_amf3(&flat_leader));
        }
    }
}

pub(super) fn load_extra_ranks(root: &PlayerJson, default_sid: u32, snap: &mut BxhSnapshot) {
    let Some(emap) = root.get("extra_ranks").and_then(PlayerJson::as_object) else {
        return;
    };
    for (key, val) in emap {
        let rank_amf3 = match val.get("rank") {
            Some(rank_val) => {
                player_json_to_amf3(&ensure_rank_rows_server_id(rank_val, default_sid))
            }
            None => Value::empty_array(),
        };
        snap.extra_ranks_amf3.insert(key.clone(), rank_amf3);
    }
}

impl BxhSnapshot {
    #[inline]
    pub fn has_world_fight_force_rows(&self) -> bool {
        !self.world_fight_force_rows.is_empty()
    }

    /// Returns pre-normalized JSON rows for a `top` tab (`star_normal`, `tower`,
    /// `guild_fight_force`, etc.) so Time Machine BXH tabs can merge official + local entries.
    #[inline]
    pub fn top_tab_rank_rows(&self, tab: &str) -> &[PlayerJson] {
        self.top_tab_ranks_json
            .get(tab)
            .map(Vec::as_slice)
            .unwrap_or(&[])
    }

    /// Serves paginated `top.getWorldFightForceRank(offset, limit)` merging official
    /// `world_fight_force` rows with local players, sorted descending by `fight_force`.
    pub fn build_world_fight_force_paginated(
        &self,
        local_profiles: &[PlayerProfile],
        self_uid: u64,
        offset: usize,
        limit: usize,
    ) -> Value {
        let mut rows: Vec<(u64, u64, PlayerJson)> =
            Vec::with_capacity(self.world_fight_force_rows.len() + local_profiles.len());
        let mut seen_uids = std::collections::HashSet::new();

        for p in local_profiles {
            if seen_uids.insert(p.uid) {
                rows.push((p.fc, p.uid, build_self_rank_entry(p, None)));
            }
        }
        for entry in &self.world_fight_force_rows {
            let uid = json_as_u64(entry.get("uid")).unwrap_or(0);
            if uid == 0 || seen_uids.insert(uid) {
                let ff = json_as_u64(entry.get("fight_force"))
                    .or_else(|| json_as_u64(entry.get("fight_force_max")))
                    .unwrap_or(0);
                rows.push((ff, uid, entry.clone()));
            }
        }

        rows.sort_by(|a, b| b.0.cmp(&a.0).then_with(|| a.1.cmp(&b.1)));

        let mut rank_obj = BTreeMap::new();
        let mut self_entry: Option<PlayerJson> = None;
        for (idx, (_, uid, mut row)) in rows.into_iter().enumerate() {
            let r = (idx + 1) as u32;
            if let PlayerJson::Object(ref mut m) = row {
                m.insert("rank".to_string(), PlayerJson::from(r));
            }
            if uid == self_uid {
                self_entry = Some(row.clone());
            }
            if idx >= offset && rank_obj.len() < limit {
                rank_obj.insert(r.to_string(), row);
            }
        }

        let mut out = BTreeMap::new();
        out.insert("rank".to_string(), PlayerJson::Object(rank_obj));
        if let Some(se) = self_entry {
            out.insert("self".to_string(), se);
        } else if let Some(p) = local_profiles.iter().find(|p| p.uid == self_uid) {
            out.insert("self".to_string(), build_self_rank_entry(p, None));
        }
        player_json_to_amf3(&PlayerJson::Object(out))
    }

    /// Looks up a cross-server or local official formation across all 55 indexed formations
    /// by `(server_id, pid)`, `pid`, or `uid`.
    pub fn get_world_formation(
        &self,
        server_id: Option<u32>,
        pid: Option<&str>,
        uid: Option<u64>,
    ) -> Option<Value> {
        if let (Some(sid), Some(pid_s)) = (server_id, pid) {
            if let Some(v) = self
                .world_formations_by_srv_pid
                .get(&(sid, pid_s.to_string()))
            {
                return Some(v.clone());
            }
        }
        if let Some(pid_s) = pid {
            if let Some(v) = self.world_formations_by_pid.get(pid_s) {
                return Some(v.clone());
            }
            if let Some(mapped_uid) = self.uid_by_pid.get(pid_s).copied() {
                if let Some(v) = self.get_other_formation(mapped_uid) {
                    return Some(v);
                }
            }
        }
        if let Some(u) = uid {
            if let Some(v) = self.get_other_formation(u) {
                return Some(v);
            }
        }
        None
    }

    /// Serves `top.getGuildPresidentInfo` (`flat == false`) or `top.getCrossGuildPresidentInfo`
    /// (`flat == true`) for a snapshot guild ID.
    pub fn get_guild_president(&self, guild_id: u64, flat: bool) -> Option<Value> {
        if flat {
            self.guild_presidents_flat.get(&guild_id).cloned()
        } else {
            self.guild_presidents_nested.get(&guild_id).cloned()
        }
    }

    /// Serves an official sub-leaderboard from `extra_ranks` (`worldChampion_1..6`, `kingRoad`,
    /// `brochureCopy`, `guildcopy_1..3`) with `"self"` injected dynamically.
    pub fn build_extra_rank_reply(
        &self,
        key: &str,
        self_profile: Option<&PlayerProfile>,
    ) -> Option<Value> {
        let rank_amf3 = self.extra_ranks_amf3.get(key)?;
        Some(compose_rank_and_self_amf3(
            rank_amf3.clone(),
            self_profile,
            None,
        ))
    }

    #[cfg(test)]
    pub(super) fn counts(&self) -> (usize, usize, usize, usize, usize) {
        (
            self.formations_amf3.len(),
            self.world_formations_by_uid.len(),
            self.guild_presidents_nested.len(),
            self.extra_ranks_amf3.len(),
            self.world_fight_force_rows.len(),
        )
    }
}

/// Maps copy chapter (`normal`) and stage (`normal_id`) into valid `timeMachine_copy.db`
/// IDs: `timeMachine_copy` (`1001..=1150`) and `timeMachine_strongh` (`chap*100 + 1..=10`).
pub(crate) fn clamp_tm_copy_ids(raw_chap: u64, raw_stage: u64) -> (u32, u32) {
    if raw_chap == 0 && raw_stage == 0 {
        return (0, 0);
    }
    let chap = if raw_chap > 0 {
        (raw_chap as u32).clamp(1001, 1150)
    } else {
        ((raw_stage / 100) as u32).clamp(1001, 1150)
    };
    let stage_idx = if raw_stage > 0 {
        ((raw_stage % 100) as u32).clamp(1, 10)
    } else {
        10
    };
    (chap, chap * 100 + stage_idx)
}

/// Strips any trailing `.s<digits>` (case-insensitive) server suffixes from merged-server
/// names (e.g. `"ARIES.s170.s170"` -> `("ARIES", Some(170))`, `"Galaxy.s163"` ->
/// `("Galaxy", Some(163))`), returning the clean base name and leftmost valid server index.
pub(crate) fn strip_trailing_server_suffixes(raw: &str) -> (&str, Option<u32>) {
    let mut cur = raw.trim_end();
    let mut parsed_srv: Option<u32> = None;
    while let Some(dot_idx) = cur.rfind('.') {
        let suffix = &cur[dot_idx + 1..];
        let Some(digits) = suffix
            .strip_prefix('s')
            .or_else(|| suffix.strip_prefix('S'))
        else {
            break;
        };
        if digits.is_empty() || !digits.bytes().all(|b| b.is_ascii_digit()) {
            break;
        }
        let candidate = &cur[..dot_idx];
        if candidate.is_empty() {
            break;
        }
        if let Ok(n) = digits.parse::<u32>() {
            if (1..=9_999).contains(&n) {
                parsed_srv = Some(n);
            }
        }
        cur = candidate;
    }
    (cur, parsed_srv)
}

/// Cleans trailing `.s<digits>` suffixes from TM ranklist row names so TM UI appending
/// `.s{server_id % 10000}` never double-suffixes.
pub(crate) fn sanitize_tm_row_names(m: &mut BTreeMap<String, PlayerJson>) {
    if let Some(raw_uname) = m.get("uname").and_then(PlayerJson::as_str) {
        let (clean, parsed_srv) = strip_trailing_server_suffixes(raw_uname);
        if clean.len() != raw_uname.len() {
            let clean_owned = clean.to_string();
            m.insert("uname".to_string(), PlayerJson::from(clean_owned));
            if let Some(n) = parsed_srv {
                m.insert("server_id".to_string(), PlayerJson::from(2_900_000 + n));
            }
        }
    }
    if let Some(raw_gname) = m.get("guild_name").and_then(PlayerJson::as_str) {
        let (clean, _) = strip_trailing_server_suffixes(raw_gname);
        if clean.len() != raw_gname.len() {
            let clean_owned = clean.to_string();
            m.insert("guild_name".to_string(), PlayerJson::from(clean_owned));
        }
    }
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

        let local_list = [caller.clone()];
        let self_only =
            snap.build_top_self_reply_with("level", Some(&caller), || local_list.iter());
        assert_eq!(self_only.get_field("rank").and_then(Value::as_i64), Some(1));
        assert_eq!(
            self_only.get_field("uid").and_then(Value::as_i64),
            Some(800_001)
        );
    }

    #[test]
    fn embedded_official_bxh_snapshot_loads_all_tables_and_contains_no_pii() {
        let raw = gserver_data::decode_official_bxh_json();
        for forbidden in [
            "access_token",
            "session_key",
            "password",
            "openid",
            "@gmail.com",
        ] {
            assert!(
                !raw.contains(forbidden),
                "official_bxh.json.zlib must not contain PII token {forbidden:?}"
            );
        }

        let snap = BxhSnapshot::load_embedded();
        assert!(snap.is_loaded());

        for tab in [
            "fight_force_max",
            "level",
            "guild_fight_force",
            "star_normal",
            "arena",
            "tower",
            "passCity",
        ] {
            assert!(snap.has_top_tab(tab), "missing top tab {tab}");
            assert_eq!(
                snap.top_tab_rank_rows(tab).len(),
                50,
                "top tab {tab} must have 50 official rows"
            );
        }

        let (local_forms, world_forms, presidents, extras, wff_rows) = snap.counts();
        assert_eq!(local_forms, 30, "30 official server formations");
        assert_eq!(world_forms, 25, "25 cross-server formations");
        assert_eq!(local_forms + world_forms, 55, "55 total formations");
        assert_eq!(presidents, 15, "15 official guild presidents");
        assert_eq!(extras, 11, "11 extra sub-leaderboards");
        assert_eq!(wff_rows, 50, "50 world_fight_force rows");

        // Cross-server formation lookup by (server_id, pid) & uid
        assert!(snap
            .get_world_formation(Some(2_900_507), Some("7464361"), None)
            .is_some());
        assert!(snap
            .get_world_formation(None, None, Some(321_941))
            .is_some());
        assert!(snap.get_other_formation(83_281).is_some());

        // Guild president lookup (nested vs flat)
        assert!(snap.get_guild_president(19_522, false).is_some());
        let flat_pres = snap
            .get_guild_president(19_522, true)
            .expect("flat president for guild 19522");
        assert_eq!(
            flat_pres.get_field("uid").and_then(Value::as_i64),
            Some(190_318)
        );

        // Extra ranks & paginated world_fight_force merge with local player
        let caller = PlayerProfile::new_character(
            999_001,
            "pid_bxh_caller",
            "2900161",
            1,
            "TestBXH",
            1_797_120_600,
            &StarterPackConfig::default(),
        )
        .expect("caller");
        for key in [
            "worldChampion_1",
            "worldChampion_2",
            "worldChampion_3",
            "worldChampion_4",
            "worldChampion_5",
            "worldChampion_6",
            "kingRoad",
            "brochureCopy",
            "guildcopy_1",
            "guildcopy_2",
            "guildcopy_3",
        ] {
            let r = snap
                .build_extra_rank_reply(key, Some(&caller))
                .unwrap_or_else(|| panic!("missing extra rank {key}"));
            assert!(r.get_field("rank").is_some(), "{key} missing rank");
            assert!(r.get_field("self").is_some(), "{key} missing self");
        }

        let paged = snap.build_world_fight_force_paginated(&[caller], 999_001, 0, 20);
        assert!(paged
            .get_field("rank")
            .and_then(|r| r.get_field("1"))
            .is_some());
        assert!(paged
            .get_field("rank")
            .and_then(|r| r.get_field("20"))
            .is_some());
        assert!(paged
            .get_field("rank")
            .and_then(|r| r.get_field("21"))
            .is_none());
        assert_eq!(
            paged
                .get_field("self")
                .and_then(|s| s.get_field("uid"))
                .and_then(Value::as_i64),
            Some(999_001)
        );
    }

    #[test]
    fn tm_copy_ids_clamp_mainline_1204_into_timemachine_copy_db_bounds() {
        assert_eq!(clamp_tm_copy_ids(0, 0), (0, 0));
        assert_eq!(clamp_tm_copy_ids(1204, 120_410), (1150, 115_010));
        assert_eq!(clamp_tm_copy_ids(1150, 115_007), (1150, 115_007));
        assert_eq!(clamp_tm_copy_ids(1001, 100_101), (1001, 100_101));
        assert_eq!(clamp_tm_copy_ids(999, 0), (1001, 100_110));
        assert_eq!(clamp_tm_copy_ids(0, 120_405), (1150, 115_005));
    }

    #[test]
    fn strip_trailing_server_suffixes_removes_single_and_double_suffixes() {
        assert_eq!(strip_trailing_server_suffixes("SHOW"), ("SHOW", None));
        assert_eq!(
            strip_trailing_server_suffixes("Galaxy.s163"),
            ("Galaxy", Some(163))
        );
        assert_eq!(
            strip_trailing_server_suffixes("ARIES.s170.s170"),
            ("ARIES", Some(170))
        );
        assert_eq!(
            strip_trailing_server_suffixes("TMGJun.s170.s17"),
            ("TMGJun", Some(170))
        );
        assert_eq!(strip_trailing_server_suffixes("V.I.P"), ("V.I.P", None));
        assert_eq!(strip_trailing_server_suffixes(".s161"), (".s161", None));
    }
}
