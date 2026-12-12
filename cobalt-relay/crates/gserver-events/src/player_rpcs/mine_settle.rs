//! Official `mine` (`source = 40`) & `worldMine` (`source = 225`) settlement formulas,
//! Bá Lệnh / extra-chest calculation, quick search, report logging, and Reward Center delivery.

use std::collections::BTreeMap;

use gserver_gameplay::engine::GameplayEngine;
use gserver_gameplay::mail::RewardEntry;
use gserver_gameplay::state_sync::{dto_to_amf3, export_gameplay_engines_to_profile};
use gserver_player::{JsonValue as PlayerJson, PlayerProfile, PlayerStore};
use gserver_protocol::{S2cEnvelope, Value};

use super::mine::{
    apply_mine_tech_bonus, mine_settle_copper_reward, mine_tech_bonus, pit_max_duration_secs,
    MINE_DEFAULT_DURATION_SECS,
};
use crate::rpc_ctx::vmap;

/// Official `reward_center` source IDs (`common.db::reward_center` / `mod_reward.lua`).
pub const REWARD_SOURCE_MINE_CAPTURE: u32 = 40;
pub const REWARD_SOURCE_WORLD_MINE_CAPTURE: u32 = 225;

#[derive(Debug, Clone, Copy)]
pub(super) struct SettledMineCapture {
    pub(super) is_cs: bool,
    pub(super) page: u32,
    pub(super) pos: u32,
    pub(super) elapsed: u64,
    pub(super) bonus_bps: i32,
}

/// Official `mineCs.db::mineCs_page` template ID lookup for `(page, position)` (`1..=5`).
pub(super) fn mine_cs_template_id(page: u32, pos: u32) -> u32 {
    let idx = pos.saturating_sub(1).min(4) as usize;
    let row: [u32; 5] = match page {
        1001..=1002 => [7, 7, 8, 6, 5],
        1003..=1010 => [6, 5, 7, 5, 4],
        1011..=1050 => [5, 5, 6, 4, 3],
        1051..=1100 => [4, 3, 5, 3, 2],
        1101..=1200 => [3, 2, 4, 1, 1],
        _ => [2, 1, 3, 1, 1],
    };
    row[idx]
}

/// Official `mineCs.db::mineCs_prop` specs: `(base_reward_per_15h, box_tid, capture_gold, longer_limit)`.
pub(super) fn mine_cs_prop_spec(tid: u32) -> (u64, u32, u64, u32) {
    match tid {
        1 => (500, 34_018, 0, 2),
        2 => (600, 34_018, 5, 2),
        3 => (700, 34_019, 10, 2),
        4 => (800, 34_019, 20, 2),
        5 => (900, 34_020, 30, 2),
        6 => (1_000, 34_020, 40, 2),
        7 => (1_100, 34_021, 50, 2),
        _ => (1_200, 34_021, 50, 2),
    }
}

/// Computes official Bá Lệnh (`LordwarCoin`, type `32`) payout for `worldMine`:
/// `floor((elapsed_secs / 3600) * (base_reward / 15) * (1 + bonus_bps / 10000))`.
pub(super) fn world_mine_ba_lenh_reward(
    page: u32,
    pos: u32,
    elapsed_secs: u64,
    bonus_bps: i32,
) -> u64 {
    let (base_reward, _, _, _) = mine_cs_prop_spec(mine_cs_template_id(page, pos));
    let raw = elapsed_secs.saturating_mul(base_reward) / (3_600 * 15);
    apply_mine_tech_bonus(raw.max(10), bonus_bps)
}

/// Official `mine.db::mine_page` template ID lookup for `(page, position)` (`1..=9`).
pub(super) fn mine_template_id(page: u32, pos: u32) -> u32 {
    let idx = pos.saturating_sub(1).min(8) as usize;
    let row: [u32; 9] = match page {
        1001..=1002 => [6, 5, 5, 4, 3, 2, 2, 2, 2],
        1003..=1010 => [5, 4, 4, 3, 2, 2, 2, 2, 2],
        1011..=1020 => [4, 3, 3, 2, 2, 2, 2, 2, 2],
        1021..=1050 => [3, 3, 2, 2, 2, 2, 2, 2, 2],
        1051..=1800 => [3, 2, 1, 1, 1, 1, 1, 1, 1],
        2001..=2002 => [11, 10, 10, 9, 8, 7, 7, 7, 7],
        2003..=2010 => [10, 9, 8, 8, 7, 12, 12, 12, 12],
        2011..=2050 => [9, 8, 8, 7, 7, 12, 12, 12, 12],
        _ if page >= 2000 => [8, 7, 7, 7, 7, 12, 12, 12, 12],
        _ => [3, 2, 1, 1, 1, 1, 1, 1, 1],
    };
    row[idx]
}

/// Official `mine.db::mine_prop.box` chest TID for each pit template ID (`1..=12`).
pub(super) fn mine_prop_box_tid(tid: u32) -> u32 {
    match tid {
        1 => 34_001,
        2 => 34_002,
        3 | 12 => 34_003,
        4 | 7 => 34_004,
        5 | 8 => 34_005,
        6 | 9 => 34_006,
        10 => 34_007,
        11 => 34_008,
        _ => 34_001,
    }
}

/// Returns `8h / 16h / 24h` extra chest `(item_tid, qty)` earned for `elapsed_secs`.
pub(super) fn mine_extra_chest(
    is_cs: bool,
    page: u32,
    pos: u32,
    elapsed_secs: u64,
) -> Option<(u32, u32)> {
    let qty = ((elapsed_secs / MINE_DEFAULT_DURATION_SECS) as u32).min(3);
    if qty == 0 {
        return None;
    }
    let tid = if is_cs {
        mine_cs_prop_spec(mine_cs_template_id(page, pos)).1
    } else {
        mine_prop_box_tid(mine_template_id(page, pos))
    };
    Some((tid, qty))
}

/// Finds the first `mine_page` in `field` (`1`: `1001..=1800`, `2`: `2001..=2100`)
/// having an unoccupied pit of template `mine_tid` (or any unoccupied pit if `mine_tid == 0`).
pub(super) fn mine_quick_search_page(
    shared_pits: &BTreeMap<String, BTreeMap<String, PlayerJson>>,
    field: i64,
    mine_tid: u32,
) -> i64 {
    let (lo, hi): (u32, u32) = if field == 2 {
        match mine_tid {
            11 => (2001, 2002),
            10 => (2001, 2010),
            9 => (2001, 2050),
            12 => (2003, 2100),
            _ => (2001, 2100),
        }
    } else {
        match mine_tid {
            6 => (1001, 1002),
            5 => (1001, 1010),
            4 => (1001, 1020),
            1 => (1051, 1800),
            _ => (1001, 1800),
        }
    };
    for page in lo..=hi {
        for pos in 1..=9u32 {
            if mine_tid == 0 || mine_template_id(page, pos) == mine_tid {
                let k = format!("{page}_{pos}");
                if !shared_pits.contains_key(&k) {
                    return page as i64;
                }
            }
        }
    }
    lo as i64
}

/// Finds the first `mineCs_page` (`1001..=1500`) having an unoccupied pit of template `mine_tid`
/// (or any unoccupied pit if `mine_tid == 0`).
pub(super) fn mine_cs_quick_search_page(
    shared_pits: &BTreeMap<String, BTreeMap<String, PlayerJson>>,
    mine_tid: u32,
) -> i64 {
    let ranges: &[(u32, u32)] = match mine_tid {
        8 => &[(1001, 1002)],
        7 => &[(1001, 1010)],
        6 => &[(1001, 1050)],
        5 => &[(1001, 1100)],
        4 => &[(1003, 1200)],
        3 => &[(1011, 1500)],
        2 => &[(1051, 1500)],
        1 => &[(1101, 1500)],
        _ => &[(1001, 1500)],
    };
    let mut fallback = ranges[0].0 as i64;
    for &(lo, hi) in ranges {
        for page in lo..=hi {
            for pos in 1..=5u32 {
                if mine_tid == 0 || mine_cs_template_id(page, pos) == mine_tid {
                    fallback = page as i64;
                    let k = format!("{page}_{pos}");
                    if !shared_pits.contains_key(&k) {
                        return page as i64;
                    }
                }
            }
        }
    }
    fallback
}

/// Parameters for recording a battle/capture report in `va_config[state_key]["reports"]`.
pub(super) struct MineReportSpec<'a> {
    pub(super) is_win: bool,
    pub(super) attack_uname: &'a str,
    pub(super) attack_utid: u32,
    pub(super) attack_sid: u32,
    pub(super) defend_uname: &'a str,
    pub(super) defend_utid: u32,
    pub(super) defend_sid: u32,
    pub(super) page: u32,
    pub(super) position: u32,
    pub(super) now_ts: u64,
}

/// Appends a capped battle/capture report entry into `va_config[state_key]["reports"]`
/// with all fields required by `MineReportItem:setData` & `MineCsReportItem:setData`.
pub(super) fn push_mine_report(st: &mut BTreeMap<String, PlayerJson>, spec: MineReportSpec<'_>) {
    let mut reports = st
        .get("reports")
        .and_then(PlayerJson::as_array)
        .map(<[PlayerJson]>::to_vec)
        .unwrap_or_default();
    let next_id = reports
        .first()
        .and_then(|r| r.get("id"))
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0)
        .saturating_add(1);
    let atk_utid = spec.attack_utid.max(1);
    let def_utid = spec.defend_utid.max(1);
    let atk_sid = spec.attack_sid.max(1);
    let def_sid = spec.defend_sid.max(1);
    reports.insert(
        0,
        PlayerJson::Object(BTreeMap::from([
            ("id".into(), PlayerJson::from(next_id)),
            ("page".into(), PlayerJson::from(spec.page)),
            ("position".into(), PlayerJson::from(spec.position)),
            ("attack_time".into(), PlayerJson::from(spec.now_ts)),
            ("attack_uname".into(), PlayerJson::from(spec.attack_uname)),
            ("attack_utid".into(), PlayerJson::from(atk_utid)),
            ("attack_serverid".into(), PlayerJson::from(atk_sid)),
            ("defend_uname".into(), PlayerJson::from(spec.defend_uname)),
            ("defend_utid".into(), PlayerJson::from(def_utid)),
            ("defend_serverid".into(), PlayerJson::from(def_sid)),
            ("uname".into(), PlayerJson::from(spec.defend_uname)),
            ("a_server_id".into(), PlayerJson::from(def_sid)),
            ("level".into(), PlayerJson::from(1u32)),
            ("result".into(), PlayerJson::from(u32::from(spec.is_win))),
            ("time".into(), PlayerJson::from(spec.now_ts)),
        ])),
    );
    reports.truncate(30);
    st.insert("reports".into(), PlayerJson::Array(reports));
}

/// Converts persisted `reports` into AMF3, backfilling canonical fields on legacy rows.
pub(super) fn normalize_mine_reports_amf3(p: &PlayerProfile, state_key: &str) -> Value {
    let Some(arr) = p
        .va_config
        .get(state_key)
        .and_then(|v| v.get("reports"))
        .and_then(PlayerJson::as_array)
    else {
        return Value::empty_array();
    };
    let my_utid = p.utid.max(1) as i32;
    let my_sid = p.server_id.max(1) as i32;
    let out: Vec<Value> = arr
        .iter()
        .enumerate()
        .map(|(idx, r)| {
            let id = r
                .get("id")
                .and_then(PlayerJson::as_i64)
                .unwrap_or((idx + 1) as i64);
            let page = r.get("page").and_then(PlayerJson::as_i64).unwrap_or(1001) as i32;
            let position = r
                .get("position")
                .and_then(PlayerJson::as_i64)
                .unwrap_or(1)
                .clamp(1, 9) as i32;
            let attack_time = r
                .get("attack_time")
                .or_else(|| r.get("time"))
                .and_then(PlayerJson::as_u64)
                .unwrap_or(0);
            let result = r.get("result").and_then(PlayerJson::as_i64).unwrap_or(1) as i32;
            let legacy_opp = r
                .get("uname")
                .and_then(PlayerJson::as_str)
                .unwrap_or("Thủ Vệ Mỏ");
            let legacy_sid = r
                .get("a_server_id")
                .and_then(PlayerJson::as_i64)
                .unwrap_or(i64::from(my_sid))
                .max(1) as i32;
            let attack_uname = r
                .get("attack_uname")
                .and_then(PlayerJson::as_str)
                .unwrap_or(if result != 0 {
                    p.uname.as_str()
                } else {
                    legacy_opp
                })
                .to_owned();
            let defend_uname = r
                .get("defend_uname")
                .and_then(PlayerJson::as_str)
                .unwrap_or(if result != 0 {
                    legacy_opp
                } else {
                    p.uname.as_str()
                })
                .to_owned();
            let attack_utid = r
                .get("attack_utid")
                .and_then(PlayerJson::as_i64)
                .filter(|&v| v > 0)
                .map_or(if result != 0 { my_utid } else { 1 }, |v| v as i32);
            let defend_utid = r
                .get("defend_utid")
                .and_then(PlayerJson::as_i64)
                .filter(|&v| v > 0)
                .map_or(if result != 0 { 2 } else { my_utid }, |v| v as i32);
            let attack_sid = r
                .get("attack_serverid")
                .and_then(PlayerJson::as_i64)
                .filter(|&v| v > 0)
                .map_or(if result != 0 { my_sid } else { legacy_sid }, |v| v as i32);
            let defend_sid = r
                .get("defend_serverid")
                .and_then(PlayerJson::as_i64)
                .filter(|&v| v > 0)
                .map_or(if result != 0 { legacy_sid } else { my_sid }, |v| v as i32);
            vmap!(
                "id" => id as i32,
                "page" => page,
                "position" => position,
                "attack_time" => attack_time,
                "attack_uname" => attack_uname,
                "attack_utid" => attack_utid,
                "attack_serverid" => attack_sid,
                "defend_uname" => defend_uname,
                "defend_utid" => defend_utid,
                "defend_serverid" => defend_sid,
                "result" => result,
                "time" => attack_time,
            )
        })
        .collect();
    Value::dense_array(out)
}

fn has_expired_mine_capture(p: &PlayerProfile, state_key: &str, now_ts: u64) -> bool {
    let Some(caps) = p
        .va_config
        .get(state_key)
        .and_then(|v| v.get("captures"))
        .and_then(PlayerJson::as_object)
    else {
        return false;
    };
    caps.values().any(|cap| {
        let bt = cap
            .get("begin_time")
            .and_then(PlayerJson::as_u64)
            .unwrap_or(0);
        let ext = cap
            .get("extend_num")
            .and_then(PlayerJson::as_u64)
            .unwrap_or(0);
        bt > 0 && now_ts >= bt.saturating_add(pit_max_duration_secs(ext))
    })
}

/// Settles all expired mine captures in `p.va_config[state_key]["captures"]` strictly once.
pub(super) fn settle_expired_mine_captures_in_profile(
    p: &mut PlayerProfile,
    state_key: &str,
    now_ts: u64,
) -> Vec<SettledMineCapture> {
    if !has_expired_mine_capture(p, state_key, now_ts) {
        return Vec::new();
    }
    let Some(mut st) = p
        .va_config
        .get(state_key)
        .and_then(PlayerJson::as_object)
        .cloned()
    else {
        return Vec::new();
    };
    let is_cs = state_key == "world_mine_state";
    let bonus_bps = mine_tech_bonus(p.va_config.get(state_key));
    let mut expired_entries: Vec<(String, u32, u32, u64)> = Vec::new();
    if let Some(caps) = st.get("captures").and_then(PlayerJson::as_object) {
        for (k, cap) in caps {
            let bt = cap
                .get("begin_time")
                .and_then(PlayerJson::as_u64)
                .unwrap_or(0);
            let ext = cap
                .get("extend_num")
                .and_then(PlayerJson::as_u64)
                .unwrap_or(0);
            let dur = pit_max_duration_secs(ext);
            if bt > 0 && now_ts >= bt.saturating_add(dur) {
                let page = cap.get("page").and_then(PlayerJson::as_u64).unwrap_or(1001) as u32;
                let pos = cap
                    .get("position")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(1) as u32;
                expired_entries.push((k.clone(), page, pos, dur));
            }
        }
    }
    if expired_entries.is_empty() {
        return Vec::new();
    }
    let mut settled_secs = 0u64;
    let mut settled = Vec::with_capacity(expired_entries.len());
    if let Some(caps) = st.get_mut("captures").and_then(PlayerJson::as_object_mut) {
        for (k, page, pos, dur) in expired_entries {
            if caps.remove(&k).is_some() {
                settled_secs = settled_secs.saturating_add(dur);
                settled.push(SettledMineCapture {
                    is_cs,
                    page,
                    pos,
                    elapsed: dur,
                    bonus_bps,
                });
            }
        }
    }
    if settled_secs > 0 {
        let prev_ct = st
            .get("capture_time")
            .and_then(PlayerJson::as_u64)
            .unwrap_or(0);
        st.insert(
            "capture_time".into(),
            PlayerJson::from(prev_ct.saturating_add(settled_secs)),
        );
        p.va_config.insert(state_key.into(), PlayerJson::Object(st));
    }
    settled
}

/// Delivers settled `mine` (`source = 40`) / `worldMine` (`source = 225`) rewards into Reward Center.
pub(super) fn deliver_mine_settlements_to_reward_center(
    store: &mut PlayerStore,
    gameplay: &mut GameplayEngine,
    uid: u64,
    is_tm: bool,
    settled: &[SettledMineCapture],
    now_ts: u64,
) -> Vec<S2cEnvelope> {
    if settled.is_empty() {
        return Vec::new();
    }
    let now_i64 = now_ts as i64;
    let mut out_pushes = Vec::new();
    for s in settled {
        if s.elapsed == 0 {
            continue;
        }
        let (source, title, content, mut entries) = if s.is_cs {
            let ba_lenh = world_mine_ba_lenh_reward(s.page, s.pos, s.elapsed, s.bonus_bps);
            (
                REWARD_SOURCE_WORLD_MINE_CAPTURE,
                "Thưởng Đoạt Thành".to_owned(),
                format!(
                    "Kết toán Đoạt Thành ({} giờ): nhận {ba_lenh} Bá Lệnh cùng rương thưởng thêm!",
                    s.elapsed / 3_600
                ),
                vec![RewardEntry::LordwarCoin(ba_lenh)],
            )
        } else {
            let copper = mine_settle_copper_reward(s.elapsed, 50_000, 100, s.bonus_bps);
            (
                REWARD_SOURCE_MINE_CAPTURE,
                "Thưởng Mỏ Tài Nguyên".to_owned(),
                format!(
                    "Kết toán Mỏ Tài Nguyên ({} giờ): nhận thưởng Bạc cùng rương đào mỏ!",
                    s.elapsed / 3_600
                ),
                vec![RewardEntry::Copper(copper as i64)],
            )
        };
        if let Some((chest_tid, qty)) = mine_extra_chest(s.is_cs, s.page, s.pos, s.elapsed) {
            entries.push(RewardEntry::Item {
                tid: chest_tid,
                qty,
            });
        }
        let pkts = gameplay.mail_center.send_reward_bundle(
            uid, is_tm, source, title, content, entries, 0, s.elapsed, now_ts,
        );
        for pkt in pkts {
            out_pushes.push(
                S2cEnvelope::push(pkt.callback_name, dto_to_amf3(&pkt.ret, true))
                    .with_time(now_i64),
            );
        }
    }
    let _ = store.mutate_player_in_place(uid, now_ts, |profile| {
        export_gameplay_engines_to_profile(gameplay, uid, profile);
    });
    out_pushes
}

/// Settles any expired mine captures for `uid` into persisted `capture_time` + Reward Center.
pub(super) fn settle_expired_mine_captures_if_needed(
    store: &mut PlayerStore,
    gameplay: &mut GameplayEngine,
    uid: u64,
    is_tm: bool,
    state_key: &str,
    now_ts: u64,
) -> Vec<S2cEnvelope> {
    let needs_settle = store
        .get_player(uid)
        .is_some_and(|p| has_expired_mine_capture(p, state_key, now_ts));
    if !needs_settle {
        return Vec::new();
    }
    let settled = store
        .mutate_player(uid, now_ts, |p| {
            Ok(settle_expired_mine_captures_in_profile(
                p, state_key, now_ts,
            ))
        })
        .unwrap_or_default();
    deliver_mine_settlements_to_reward_center(store, gameplay, uid, is_tm, &settled, now_ts)
}

/// Called by UTC+7 daily rollover to settle any expired `mine_state` & `world_mine_state` captures.
pub fn settle_all_expired_mines_for_rollover(
    store: &mut PlayerStore,
    gameplay: &mut GameplayEngine,
    uid: u64,
    is_tm: bool,
    now_ts: u64,
) -> Vec<S2cEnvelope> {
    let mut pushes =
        settle_expired_mine_captures_if_needed(store, gameplay, uid, is_tm, "mine_state", now_ts);
    pushes.extend(settle_expired_mine_captures_if_needed(
        store,
        gameplay,
        uid,
        is_tm,
        "world_mine_state",
        now_ts,
    ));
    pushes
}
