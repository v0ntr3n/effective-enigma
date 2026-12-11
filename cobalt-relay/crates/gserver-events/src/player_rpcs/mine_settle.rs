//! Official `mine` (`source = 40`) & `worldMine` (`source = 225`) settlement formulas,
//! Bá Lệnh / extra-chest calculation, quick search, report logging, and Reward Center delivery.

use std::collections::BTreeMap;

use gserver_gameplay::engine::GameplayEngine;
use gserver_gameplay::mail::RewardEntry;
use gserver_gameplay::state_sync::{dto_to_amf3, export_gameplay_engines_to_profile};
use gserver_player::{CurrencyType, JsonValue as PlayerJson, PlayerProfile, PlayerStore};
use gserver_protocol::S2cEnvelope;

use super::mine::{
    apply_mine_tech_bonus, mine_settle_copper_reward, mine_tech_bonus, pit_max_duration_secs,
    MINE_DEFAULT_DURATION_SECS,
};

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
    } else if page >= 2000 {
        match pos {
            1 => 34_004,
            2 => 34_005,
            3 => 34_006,
            4 => 34_007,
            _ => 34_008,
        }
    } else {
        match pos {
            1 => 34_001,
            2 => 34_002,
            3 => 34_003,
            4 => 34_004,
            5 => 34_005,
            _ => 34_006,
        }
    };
    Some((tid, qty))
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

/// Appends a capped battle/capture report entry into `va_config[state_key]["reports"]`
/// so `Thông Tin Chiếm` (`getAllReport`) reflects real capture history.
pub(super) fn push_mine_report(
    st: &mut BTreeMap<String, PlayerJson>,
    is_win: bool,
    opponent_name: &str,
    opponent_sid: u32,
    page: u32,
    position: u32,
    now_ts: u64,
) {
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
    reports.insert(
        0,
        PlayerJson::Object(BTreeMap::from([
            ("id".into(), PlayerJson::from(next_id)),
            ("page".into(), PlayerJson::from(page)),
            ("position".into(), PlayerJson::from(position)),
            ("uname".into(), PlayerJson::from(opponent_name)),
            ("a_server_id".into(), PlayerJson::from(opponent_sid.max(1))),
            ("level".into(), PlayerJson::from(1u32)),
            ("result".into(), PlayerJson::from(u32::from(is_win))),
            ("time".into(), PlayerJson::from(now_ts)),
        ])),
    );
    reports.truncate(30);
    st.insert("reports".into(), PlayerJson::Array(reports));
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
    let mut total_copper = 0u64;
    let mut settled = Vec::with_capacity(expired_entries.len());
    if let Some(caps) = st.get_mut("captures").and_then(PlayerJson::as_object_mut) {
        for (k, page, pos, dur) in expired_entries {
            if caps.remove(&k).is_some() {
                settled_secs = settled_secs.saturating_add(dur);
                if !is_cs {
                    total_copper = total_copper
                        .saturating_add(mine_settle_copper_reward(dur, 50_000, 100, bonus_bps));
                }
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
        if total_copper > 0 {
            p.grant_currency(CurrencyType::Copper, total_copper, now_ts);
        }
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
            let copper = mine_settle_copper_reward(s.elapsed.max(60), 50_000, 100, s.bonus_bps);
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
