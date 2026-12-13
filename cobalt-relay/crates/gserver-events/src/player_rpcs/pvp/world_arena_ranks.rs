//! Opponent metadata lookup, battle record persistence, and rank/account payload builders
//! for Đỉnh Phong PK (`worldarena.*`).

use std::collections::{BTreeMap, HashSet};

use gserver_player::{JsonValue as PlayerJson, PlayerProfile};

use crate::tivo_world_snapshot::{json_u64, TivoWorldSnapshot};

use super::st_u64;

const MAX_SAVED_WORLDARENA_RECORDS: usize = 20;

#[derive(Debug, Clone)]
pub(super) struct WorldArenaTargetMeta {
    pub(super) uname: String,
    pub(super) utid: u32,
    pub(super) level: u32,
    pub(super) fight_force: u64,
    pub(super) dress_id: u32,
    pub(super) server_id: u32,
    pub(super) server_name: String,
    pub(super) pid: u64,
    pub(super) rank: u64,
}

impl Default for WorldArenaTargetMeta {
    fn default() -> Self {
        Self {
            uname: "ĐỉnhPhong_CaoThủ".to_owned(),
            utid: 17,
            level: 120,
            fight_force: 800_000,
            dress_id: 1,
            server_id: 2_900_161,
            server_name: "s161".to_owned(),
            pid: 7_100_001,
            rank: 100,
        }
    }
}

fn server_name_from_id(server_id: u32) -> String {
    if server_id > 0 {
        format!("s{}", server_id % 10_000)
    } else {
        "s1".to_owned()
    }
}

fn extract_target_meta(rk: &str, entry: &PlayerJson) -> WorldArenaTargetMeta {
    let server_id = json_u64(entry.get("server_id")).unwrap_or(2_900_161) as u32;
    let server_name = entry
        .get("server_name")
        .and_then(PlayerJson::as_str)
        .filter(|s| !s.is_empty())
        .map(str::to_owned)
        .unwrap_or_else(|| server_name_from_id(server_id));
    let uname = entry
        .get("uname")
        .and_then(PlayerJson::as_str)
        .filter(|s| !s.is_empty())
        .unwrap_or("ĐỉnhPhong_CaoThủ")
        .to_owned();
    let utid = json_u64(entry.get("utid"))
        .or_else(|| json_u64(entry.get("htid")))
        .unwrap_or(17)
        .max(1) as u32;
    let level = json_u64(entry.get("level")).unwrap_or(120).clamp(1, 250) as u32;
    let fight_force = json_u64(entry.get("fight_force"))
        .unwrap_or(800_000)
        .max(50_000);
    let dress_id = json_u64(entry.get("dress"))
        .or_else(|| json_u64(entry.get("dress_id")))
        .unwrap_or(1)
        .max(1) as u32;
    let pid = json_u64(entry.get("pid")).unwrap_or(0);
    let rank = rk
        .parse::<u64>()
        .ok()
        .or_else(|| json_u64(entry.get("rank")))
        .unwrap_or(100);
    WorldArenaTargetMeta {
        uname,
        utid,
        level,
        fight_force,
        dress_id,
        server_id,
        server_name,
        pid,
        rank,
    }
}

/// Resolves the target opponent's authentic metadata (`uname`, `utid`, `level`, `fight_force`,
/// `dress_id`, `server_id`, `rank`) from `worldarena` player maps before running combat.
pub(super) fn resolve_worldarena_target(
    players: &BTreeMap<String, PlayerJson>,
    top_players: &BTreeMap<String, PlayerJson>,
    target_pid_str: &str,
    target_pid_u64: u64,
    target_server_id: Option<u32>,
) -> WorldArenaTargetMeta {
    let matches_entry = |entry: &PlayerJson| -> bool {
        if entry.get("self").and_then(PlayerJson::as_u64) == Some(1) {
            return false;
        }
        let ep_str = entry.get("pid").and_then(|v| {
            v.as_str()
                .map(str::to_owned)
                .or_else(|| json_u64(Some(v)).map(|n| n.to_string()))
        });
        let ep_u64 = json_u64(entry.get("pid")).unwrap_or(0);
        let pid_ok = (!target_pid_str.is_empty() && ep_str.as_deref() == Some(target_pid_str))
            || (target_pid_u64 > 0 && ep_u64 == target_pid_u64);
        if !pid_ok {
            return false;
        }
        if let Some(sid) = target_server_id {
            let esid = json_u64(entry.get("server_id")).unwrap_or(0) as u32;
            if esid > 0 && esid != sid {
                return false;
            }
        }
        true
    };

    for map in [players, top_players] {
        if let Some((rk, entry)) = map.iter().find(|(_, e)| matches_entry(e)) {
            return extract_target_meta(rk, entry);
        }
    }
    // Retry without server_id restriction if only pid matched.
    if target_server_id.is_some() {
        return resolve_worldarena_target(
            players,
            top_players,
            target_pid_str,
            target_pid_u64,
            None,
        );
    }
    for map in [players, top_players] {
        if let Some((rk, entry)) = map
            .iter()
            .find(|(_, e)| e.get("self").and_then(PlayerJson::as_u64) != Some(1))
        {
            return extract_target_meta(rk, entry);
        }
    }
    WorldArenaTargetMeta::default()
}

/// Persists a `worldarena.attack` battle record into `st["my_records"]` in the exact
/// `worldarena.getRecordList["my"]` schema so Chiến Báo displays the match and replays `brid`.
#[allow(clippy::too_many_arguments)]
pub(super) fn append_worldarena_record(
    st: &mut BTreeMap<String, PlayerJson>,
    p: &PlayerProfile,
    target: &WorldArenaTargetMeta,
    attacker_rank: u64,
    attacker_conti: u64,
    is_win: bool,
    brid: u64,
    now_ts: u64,
) {
    let my_pid = p.pid.parse::<u64>().unwrap_or(p.uid);
    let my_utid = p.utid.max(1);
    let rec = PlayerJson::Object(BTreeMap::from([
        ("attacker_server_id".into(), PlayerJson::from(p.server_id)),
        (
            "attacker_server_name".into(),
            PlayerJson::from(server_name_from_id(p.server_id)),
        ),
        ("attacker_pid".into(), PlayerJson::from(my_pid)),
        ("attacker_uname".into(), PlayerJson::from(p.uname.clone())),
        ("attacker_utid".into(), PlayerJson::from(my_utid)),
        ("attacker_htid".into(), PlayerJson::from(my_utid)),
        ("attacker_rank".into(), PlayerJson::from(attacker_rank)),
        ("attacker_conti".into(), PlayerJson::from(attacker_conti)),
        ("attacker_terminal_conti".into(), PlayerJson::from(0u32)),
        (
            "defender_server_id".into(),
            PlayerJson::from(target.server_id),
        ),
        (
            "defender_server_name".into(),
            PlayerJson::from(target.server_name.clone()),
        ),
        ("defender_pid".into(), PlayerJson::from(target.pid)),
        (
            "defender_uname".into(),
            PlayerJson::from(target.uname.clone()),
        ),
        ("defender_utid".into(), PlayerJson::from(target.utid)),
        ("defender_htid".into(), PlayerJson::from(target.utid)),
        ("defender_rank".into(), PlayerJson::from(target.rank)),
        ("defender_conti".into(), PlayerJson::from(0u32)),
        ("defender_terminal_conti".into(), PlayerJson::from(0u32)),
        ("attack_time".into(), PlayerJson::from(now_ts)),
        ("result".into(), PlayerJson::from(u32::from(is_win))),
        ("brid".into(), PlayerJson::from(brid)),
        ("side".into(), PlayerJson::from(1u32)),
    ]));

    let mut records = st
        .get("my_records")
        .and_then(PlayerJson::as_array)
        .map(<[PlayerJson]>::to_vec)
        .unwrap_or_default();
    records.insert(0, rec);
    records.truncate(MAX_SAVED_WORLDARENA_RECORDS);
    st.insert("my_records".into(), PlayerJson::Array(records));
}

pub(super) fn build_worldarena_record_list(
    snap: &TivoWorldSnapshot,
    now_ts: u64,
    st: &BTreeMap<String, PlayerJson>,
) -> PlayerJson {
    let mut my_list = st
        .get("my_records")
        .and_then(PlayerJson::as_array)
        .map(<[PlayerJson]>::to_vec)
        .unwrap_or_default();
    let mut conti_list = Vec::new();
    if let Some(PlayerJson::Object(obj)) = snap.rpc_rebased("worldarena.getRecordList", now_ts) {
        if let Some(arr) = obj.get("my").and_then(PlayerJson::as_array) {
            my_list.extend(arr.iter().cloned());
        }
        if let Some(arr) = obj.get("conti").and_then(PlayerJson::as_array) {
            conti_list = arr.to_vec();
        }
    }
    my_list.truncate(MAX_SAVED_WORLDARENA_RECORDS + 10);
    PlayerJson::Object(BTreeMap::from([
        ("my".into(), PlayerJson::Array(my_list)),
        ("conti".into(), PlayerJson::Array(conti_list)),
    ]))
}

#[derive(Clone)]
struct WaRankRow {
    is_self: bool,
    uid: u64,
    pid: u64,
    uname: String,
    utid: u32,
    level: u32,
    vip: u32,
    dress_id: u32,
    avatar_id: u32,
    title_id: u32,
    quality: u32,
    server_id: u32,
    server_name: String,
    fight_force: u64,
    kill_num: u64,
    max_conti_num: u64,
    explicit_pos: Option<u64>,
}

impl WaRankRow {
    fn to_json(&self, rank: u32) -> PlayerJson {
        PlayerJson::Object(BTreeMap::from([
            ("rank".into(), PlayerJson::from(rank)),
            ("uid".into(), PlayerJson::from(self.uid)),
            ("pid".into(), PlayerJson::from(self.pid)),
            ("uname".into(), PlayerJson::from(self.uname.clone())),
            ("utid".into(), PlayerJson::from(self.utid)),
            ("htid".into(), PlayerJson::from(self.utid)),
            ("level".into(), PlayerJson::from(self.level)),
            ("vip".into(), PlayerJson::from(self.vip)),
            ("dress_id".into(), PlayerJson::from(self.dress_id)),
            ("dress".into(), PlayerJson::from(self.dress_id)),
            ("avatar_id".into(), PlayerJson::from(self.avatar_id)),
            ("title_id".into(), PlayerJson::from(self.title_id)),
            ("quality".into(), PlayerJson::from(self.quality)),
            ("server_id".into(), PlayerJson::from(self.server_id)),
            (
                "server_name".into(),
                PlayerJson::from(self.server_name.clone()),
            ),
            ("fight_force".into(), PlayerJson::from(self.fight_force)),
            ("kill_num".into(), PlayerJson::from(self.kill_num)),
            ("max_conti_num".into(), PlayerJson::from(self.max_conti_num)),
        ]))
    }
}

fn collect_rank_rows(
    snap: &TivoWorldSnapshot,
    players: &BTreeMap<String, PlayerJson>,
    top_players: &BTreeMap<String, PlayerJson>,
    p: &PlayerProfile,
    st: &BTreeMap<String, PlayerJson>,
    cur_rank: Option<u64>,
) -> Vec<WaRankRow> {
    let mut rows: Vec<WaRankRow> = Vec::with_capacity(64);
    let mut seen_pids: HashSet<u64> = HashSet::new();
    let mut seen_names: HashSet<String> = HashSet::new();

    let my_pid = p.pid.parse::<u64>().unwrap_or(p.uid);
    let my_wins = st_u64(st, "wins", 0);
    let my_max_conti = st_u64(st, "max_conti_num", my_wins);

    let mut push_from_json = |entry: &PlayerJson, explicit_pos: Option<u64>, max_rows: usize| {
        if rows.len() >= max_rows {
            return;
        }
        if entry.get("self").and_then(PlayerJson::as_u64) == Some(1) {
            return;
        }
        let pid = json_u64(entry.get("pid")).unwrap_or(0);
        let uname = entry
            .get("uname")
            .and_then(PlayerJson::as_str)
            .unwrap_or("")
            .to_owned();
        if uname.is_empty() || (pid > 0 && pid == my_pid) || uname == p.uname {
            return;
        }
        if (pid > 0 && !seen_pids.insert(pid)) || !seen_names.insert(uname.clone()) {
            return;
        }
        let server_id = json_u64(entry.get("server_id")).unwrap_or(2_900_161) as u32;
        let server_name = entry
            .get("server_name")
            .and_then(PlayerJson::as_str)
            .filter(|s| !s.is_empty())
            .map(str::to_owned)
            .unwrap_or_else(|| server_name_from_id(server_id));
        let utid = json_u64(entry.get("utid"))
            .or_else(|| json_u64(entry.get("htid")))
            .unwrap_or(17)
            .max(1) as u32;
        let dress_id = json_u64(entry.get("dress"))
            .or_else(|| json_u64(entry.get("dress_id")))
            .unwrap_or(1)
            .max(1) as u32;
        let idx = rows.len() as u64;
        let default_kill = 120u64.saturating_sub(idx * 2).max(5);
        let default_conti = 28u64.saturating_sub(idx / 2).max(2);
        rows.push(WaRankRow {
            is_self: false,
            uid: json_u64(entry.get("uid")).unwrap_or(pid),
            pid,
            uname,
            utid,
            level: json_u64(entry.get("level")).unwrap_or(180).max(1) as u32,
            vip: json_u64(entry.get("vip")).unwrap_or(10) as u32,
            dress_id,
            avatar_id: json_u64(entry.get("avatar_id")).unwrap_or(0) as u32,
            title_id: json_u64(entry.get("title_id")).unwrap_or(0) as u32,
            quality: json_u64(entry.get("quality")).unwrap_or(7) as u32,
            server_id,
            server_name,
            fight_force: json_u64(entry.get("fight_force")).unwrap_or(50_000_000),
            kill_num: json_u64(entry.get("kill_num")).unwrap_or(default_kill),
            max_conti_num: json_u64(entry.get("max_conti_num")).unwrap_or(default_conti),
            explicit_pos,
        });
    };

    for rank_i in 1..=3u64 {
        if let Some(entry) = top_players.get(&rank_i.to_string()) {
            push_from_json(entry, Some(rank_i), 49);
        }
    }
    for (rk, entry) in players {
        push_from_json(entry, rk.parse::<u64>().ok(), 49);
    }
    for entry in snap.world_rank_rows() {
        push_from_json(entry, None, 49);
    }

    rows.push(WaRankRow {
        is_self: true,
        uid: p.uid,
        pid: my_pid,
        uname: p.uname.clone(),
        utid: p.utid.max(1),
        level: p.level.max(1),
        vip: p.vip,
        dress_id: p.dress_id.max(1),
        avatar_id: p.avatar_id,
        title_id: 0,
        quality: 5,
        server_id: p.server_id,
        server_name: server_name_from_id(p.server_id),
        fight_force: p.fc,
        kill_num: my_wins,
        max_conti_num: my_max_conti,
        explicit_pos: cur_rank,
    });
    rows
}

fn sort_rows_for_tab(rows: &mut [WaRankRow], tab: &str) {
    match tab {
        "kill" => rows.sort_by(|a, b| {
            b.kill_num
                .cmp(&a.kill_num)
                .then_with(|| b.fight_force.cmp(&a.fight_force))
                .then_with(|| a.pid.cmp(&b.pid))
        }),
        "conti" => rows.sort_by(|a, b| {
            b.max_conti_num
                .cmp(&a.max_conti_num)
                .then_with(|| b.kill_num.cmp(&a.kill_num))
                .then_with(|| b.fight_force.cmp(&a.fight_force))
                .then_with(|| a.pid.cmp(&b.pid))
        }),
        _ => rows.sort_by(|a, b| {
            let a_top = a.explicit_pos.filter(|&r| r <= 3).unwrap_or(u64::MAX);
            let b_top = b.explicit_pos.filter(|&r| r <= 3).unwrap_or(u64::MAX);
            a_top
                .cmp(&b_top)
                .then_with(|| b.fight_force.cmp(&a.fight_force))
                .then_with(|| a.pid.cmp(&b.pid))
        }),
    }
}

pub(super) fn build_worldarena_all_rank(
    snap: &TivoWorldSnapshot,
    players: &BTreeMap<String, PlayerJson>,
    top_players: &BTreeMap<String, PlayerJson>,
    p: &PlayerProfile,
    st: &BTreeMap<String, PlayerJson>,
    cur_rank: Option<u64>,
) -> PlayerJson {
    let base_rows = collect_rank_rows(snap, players, top_players, p, st, cur_rank);
    let rank_of = |tab: &str| -> u32 {
        let mut r = base_rows.clone();
        sort_rows_for_tab(&mut r, tab);
        r.iter()
            .position(|row| row.is_self)
            .map(|idx| (idx + 1) as u32)
            .unwrap_or(1)
    };
    let pos_rank = cur_rank
        .filter(|&r| r > 0)
        .map(|r| r as u32)
        .unwrap_or_else(|| rank_of("pos"));
    let kill_rank = rank_of("kill");
    let conti_rank = rank_of("conti");

    PlayerJson::Object(BTreeMap::from([
        ("pos_rank".into(), PlayerJson::from(pos_rank)),
        ("kill_rank".into(), PlayerJson::from(kill_rank)),
        ("conti_rank".into(), PlayerJson::from(conti_rank)),
    ]))
}

pub(super) fn build_worldarena_rank_list(
    snap: &TivoWorldSnapshot,
    players: &BTreeMap<String, PlayerJson>,
    top_players: &BTreeMap<String, PlayerJson>,
    p: &PlayerProfile,
    st: &BTreeMap<String, PlayerJson>,
    cur_rank: Option<u64>,
    tab: &str,
) -> PlayerJson {
    let mut rows = collect_rank_rows(snap, players, top_players, p, st, cur_rank);
    sort_rows_for_tab(&mut rows, tab);

    let mut rank_map = BTreeMap::new();
    let mut self_json: Option<PlayerJson> = None;
    for (idx, row) in rows.iter().enumerate() {
        let r = (idx + 1) as u32;
        if row.is_self {
            let eff_r = if tab != "kill" && tab != "conti" {
                cur_rank.filter(|&cr| cr > 0).map_or(r, |cr| cr as u32)
            } else {
                r
            };
            self_json = Some(row.to_json(eff_r));
        }
        if idx < 50 {
            rank_map.insert(r.to_string(), row.to_json(r));
        }
    }

    let self_entry = self_json.unwrap_or_else(|| {
        let fallback_rank = cur_rank.unwrap_or(1).max(1) as u32;
        rows.iter()
            .find(|r| r.is_self)
            .map(|r| r.to_json(fallback_rank))
            .unwrap_or_else(PlayerJson::empty_object)
    });

    PlayerJson::Object(BTreeMap::from([
        ("rank".into(), PlayerJson::Object(rank_map)),
        ("self".into(), self_entry),
    ]))
}

pub(super) fn build_worldarena_account_data(
    top_players: &BTreeMap<String, PlayerJson>,
    p: &PlayerProfile,
    st: &BTreeMap<String, PlayerJson>,
    cur_rank: Option<u64>,
) -> PlayerJson {
    let mut top_list = BTreeMap::new();
    for rank_i in 1..=3u32 {
        let rk = rank_i.to_string();
        if let Some(entry) = top_players.get(&rk) {
            let meta = extract_target_meta(&rk, entry);
            top_list.insert(
                rk,
                PlayerJson::Object(BTreeMap::from([
                    ("utid".into(), PlayerJson::from(meta.utid)),
                    ("htid".into(), PlayerJson::from(meta.utid)),
                    ("dress".into(), PlayerJson::from(meta.dress_id)),
                    ("dress_id".into(), PlayerJson::from(meta.dress_id)),
                    ("uname".into(), PlayerJson::from(meta.uname)),
                    ("fight_force".into(), PlayerJson::from(meta.fight_force)),
                    ("server_name".into(), PlayerJson::from(meta.server_name)),
                    ("server_id".into(), PlayerJson::from(meta.server_id)),
                    ("level".into(), PlayerJson::from(meta.level)),
                    ("pid".into(), PlayerJson::from(meta.pid)),
                ])),
            );
        }
    }

    let wins = st_u64(st, "wins", 0);
    let max_conti = st_u64(st, "max_conti_num", wins);
    let self_rank = cur_rank.unwrap_or(100).max(1);
    let my_utid = p.utid.max(1);
    let my_dress = p.dress_id.max(1);

    let self_obj = PlayerJson::Object(BTreeMap::from([
        ("rank".into(), PlayerJson::from(self_rank)),
        ("uname".into(), PlayerJson::from(p.uname.clone())),
        ("dress".into(), PlayerJson::from(my_dress)),
        ("dress_id".into(), PlayerJson::from(my_dress)),
        ("utid".into(), PlayerJson::from(my_utid)),
        ("htid".into(), PlayerJson::from(my_utid)),
        ("fight_force".into(), PlayerJson::from(p.fc)),
        ("kill_num".into(), PlayerJson::from(wins)),
        ("max_conti_num".into(), PlayerJson::from(max_conti)),
    ]));

    PlayerJson::Object(BTreeMap::from([
        ("topList".into(), PlayerJson::Object(top_list)),
        ("self".into(), self_obj),
    ]))
}
