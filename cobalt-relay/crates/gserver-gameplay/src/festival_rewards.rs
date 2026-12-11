//! Authentic reward lookup parsed directly from the embedded `official_events.tsv.zlib` CSVs
//! (the exact same CSV bytes served to the Lua client via `activity.getActivityConf`) plus the
//! authentic `activity.db` VIP benefit & weekly-gift tables.

use std::collections::HashMap;
use std::sync::LazyLock;

use crate::festival_conf::{official_event_csv, split_csv_line, EventScheduleDb};

pub type RewardTriplet = (u32, u32, u64);

fn parse_triplet(token: &str) -> Option<RewardTriplet> {
    let mut parts = token.trim().split('|');
    let pt = parts.next()?.trim().parse::<u32>().ok()?;
    let tid = parts.next()?.trim().parse::<u32>().ok()?;
    let qty = parts.next()?.trim().parse::<u64>().ok()?;
    Some((pt, tid, qty))
}

fn parse_triplet_list(cell: &str) -> Vec<RewardTriplet> {
    cell.split([',', '~']).filter_map(parse_triplet).collect()
}

fn parse_u64_list(cell: &str) -> Vec<u64> {
    cell.split(',')
        .filter_map(|s| s.trim().parse::<u64>().ok())
        .collect()
}

fn parse_u32_list(cell: &str) -> Vec<u32> {
    cell.split(',')
        .filter_map(|s| s.trim().parse::<u32>().ok())
        .collect()
}

#[derive(Debug)]
struct SingleRechargeDayRow {
    charge_require: Vec<u64>,
    recharge_num: Vec<u64>,
    lv_range: Vec<u32>,
    ware_buy_type: Vec<u32>,
    rewards_by_class: HashMap<u32, Vec<RewardTriplet>>,
}

#[derive(Debug)]
struct SingleRechargeTable {
    recharge_classes: Vec<Vec<u32>>,
    rows: Vec<SingleRechargeDayRow>,
}

static SINGLE_RECHARGE_TABLE: LazyLock<SingleRechargeTable> = LazyLock::new(|| {
    let mut recharge_classes = Vec::new();
    let mut rows = Vec::new();
    let Some(csv) = official_event_csv("activity_recharge_reward") else {
        return SingleRechargeTable {
            recharge_classes,
            rows,
        };
    };
    let mut lines = csv.lines();
    let _desc = lines.next();
    let Some(header_line) = lines.next() else {
        return SingleRechargeTable {
            recharge_classes,
            rows,
        };
    };
    let _deal = lines.next();
    let Ok(cols) = split_csv_line(header_line) else {
        return SingleRechargeTable {
            recharge_classes,
            rows,
        };
    };
    let col_idx = |name: &str| cols.iter().position(|c| c.trim() == name);
    let idx_class = col_idx("recharge_class");
    let idx_req = col_idx("charge_require");
    let idx_num = col_idx("recharge_num");
    let idx_lv = col_idx("lv_range");
    let idx_buy_type = col_idx("ware_buy_type");
    let reward_cols: Vec<(u32, usize)> = cols
        .iter()
        .enumerate()
        .filter_map(|(i, c)| {
            c.trim()
                .strip_prefix("recharge_reward_")
                .and_then(|n| n.parse::<u32>().ok())
                .map(|class_id| (class_id, i))
        })
        .collect();

    for line in lines {
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let Ok(cells) = split_csv_line(trimmed) else {
            continue;
        };
        if recharge_classes.is_empty() {
            if let Some(ci) = idx_class.and_then(|i| cells.get(i)) {
                if !ci.trim().is_empty() {
                    recharge_classes = ci
                        .split(',')
                        .map(|grp| {
                            grp.split('|')
                                .filter_map(|n| n.trim().parse::<u32>().ok())
                                .collect()
                        })
                        .collect();
                }
            }
        }
        let charge_require = idx_req
            .and_then(|i| cells.get(i))
            .map(|s| parse_u64_list(s))
            .unwrap_or_default();
        let recharge_num = idx_num
            .and_then(|i| cells.get(i))
            .map(|s| parse_u64_list(s))
            .unwrap_or_default();
        let lv_range = idx_lv
            .and_then(|i| cells.get(i))
            .map(|s| parse_u32_list(s))
            .unwrap_or_default();
        let ware_buy_type = idx_buy_type
            .and_then(|i| cells.get(i))
            .map(|s| parse_u32_list(s))
            .unwrap_or_default();
        let mut rewards_by_class = HashMap::new();
        for &(class_id, col_i) in &reward_cols {
            if let Some(cell) = cells.get(col_i) {
                let list = parse_triplet_list(cell);
                if !list.is_empty() {
                    rewards_by_class.insert(class_id, list);
                }
            }
        }
        if !charge_require.is_empty() {
            rows.push(SingleRechargeDayRow {
                charge_require,
                recharge_num,
                lv_range,
                ware_buy_type,
                rewards_by_class,
            });
        }
    }
    SingleRechargeTable {
        recharge_classes,
        rows,
    }
});

/// Returns the official CSV per-tier claim limit (`recharge_num`) for `Nạp Đơn` (`activity_recharge_reward`).
/// Clamping `max_num` to this limit ensures `i.max_num <= c` in Lua `getSingleRechargeStateByNum`.
pub fn lookup_single_recharge_limit(req_rmb: u64) -> u64 {
    let table = &*SINGLE_RECHARGE_TABLE;
    if let Some(row) = table.rows.first() {
        if let Some(idx) = row.charge_require.iter().position(|&r| r == req_rmb) {
            if let Some(&lim) = row.recharge_num.get(idx) {
                if lim > 0 {
                    return lim;
                }
            }
        }
    }
    6
}

/// Resolves exact `Nạp Đơn` (`activity_recharge_reward`) triplets for `(req_rmb, player_level, now_ts, select_0based)`.
pub fn lookup_single_recharge_rewards(
    req_rmb: u64,
    player_level: u32,
    now_ts: u64,
    select_0based: Option<usize>,
) -> Option<Vec<RewardTriplet>> {
    let table = &*SINGLE_RECHARGE_TABLE;
    if table.rows.is_empty() {
        return None;
    }
    let eff_day = EventScheduleDb::vn_day_bucket(now_ts);
    let dur = i64::from((table.rows.len() as u32).max(1));
    let day_idx = eff_day.rem_euclid(dur) as usize;
    let row = table.rows.get(day_idx).or_else(|| table.rows.first())?;
    let tier_idx = row.charge_require.iter().position(|&r| r == req_rmb)?;
    let grade_count = row
        .lv_range
        .iter()
        .filter(|&&lv| lv <= player_level)
        .count()
        .max(1);
    let grade_idx = (grade_count - 1).min(table.recharge_classes.len().saturating_sub(1));
    let class_id = table
        .recharge_classes
        .get(grade_idx)
        .and_then(|g| g.get(tier_idx))
        .copied()
        .unwrap_or((tier_idx + 1) as u32);
    let list = row.rewards_by_class.get(&class_id)?;
    let buy_type = row.ware_buy_type.get(tier_idx).copied().unwrap_or(1);
    if buy_type == 2 {
        let pick = select_0based.unwrap_or(0).min(list.len().saturating_sub(1));
        Some(vec![list[pick]])
    } else {
        Some(list.clone())
    }
}

#[derive(Debug)]
struct KeyedRewardRow {
    ware_buy_type: u32,
    rewards: Vec<RewardTriplet>,
}

fn parse_simple_csv_table(
    event_key: &str,
    key_col: &str,
    reward_col: &str,
    buy_type_col: Option<&str>,
) -> HashMap<u64, KeyedRewardRow> {
    let mut map = HashMap::new();
    let Some(csv) = official_event_csv(event_key) else {
        return map;
    };
    let mut lines = csv.lines();
    let _desc = lines.next();
    let Some(header_line) = lines.next() else {
        return map;
    };
    let _deal = lines.next();
    let Ok(cols) = split_csv_line(header_line) else {
        return map;
    };
    let Some(k_idx) = cols.iter().position(|c| c.trim() == key_col) else {
        return map;
    };
    let Some(r_idx) = cols.iter().position(|c| c.trim() == reward_col) else {
        return map;
    };
    let bt_idx = buy_type_col.and_then(|n| cols.iter().position(|c| c.trim() == n));
    for line in lines {
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let Ok(cells) = split_csv_line(trimmed) else {
            continue;
        };
        let Some(k) = cells.get(k_idx).and_then(|s| s.trim().parse::<u64>().ok()) else {
            continue;
        };
        let Some(r_cell) = cells.get(r_idx) else {
            continue;
        };
        let rewards = parse_triplet_list(r_cell);
        if rewards.is_empty() {
            continue;
        }
        let ware_buy_type = bt_idx
            .and_then(|i| cells.get(i))
            .and_then(|s| s.trim().parse::<u32>().ok())
            .unwrap_or(1);
        map.entry(k).or_insert(KeyedRewardRow {
            ware_buy_type,
            rewards,
        });
    }
    map
}

static ACCUM_RECHARGE_TABLE: LazyLock<HashMap<u64, KeyedRewardRow>> = LazyLock::new(|| {
    parse_simple_csv_table(
        "activity_recharge",
        "recharge",
        "reward",
        Some("ware_buy_type"),
    )
});

static CONSUME_TABLE: LazyLock<HashMap<u64, KeyedRewardRow>> =
    LazyLock::new(|| parse_simple_csv_table("activity_consume", "consume", "reward", None));

static LOGIN_REWARD_TABLE: LazyLock<HashMap<u64, KeyedRewardRow>> = LazyLock::new(|| {
    parse_simple_csv_table(
        "activity_login_reward",
        "days",
        "reward",
        Some("ware_buy_type"),
    )
});

static RECHARGE_REBATE_TABLE: LazyLock<HashMap<u64, KeyedRewardRow>> = LazyLock::new(|| {
    parse_simple_csv_table(
        "activity_recharge_rebate",
        "id",
        "reward",
        Some("reward_type"),
    )
});

fn select_from_row(row: &KeyedRewardRow, select_0based: Option<usize>) -> Vec<RewardTriplet> {
    if row.ware_buy_type == 2 {
        let pick = select_0based
            .unwrap_or(0)
            .min(row.rewards.len().saturating_sub(1));
        vec![row.rewards[pick]]
    } else {
        row.rewards.clone()
    }
}

/// Resolves exact `Hoàn trả nạp` (`activity_recharge`) triplets for `(req_rmb, select_0based)`.
pub fn lookup_accum_recharge_rewards(
    req_rmb: u64,
    select_0based: Option<usize>,
) -> Option<Vec<RewardTriplet>> {
    ACCUM_RECHARGE_TABLE
        .get(&req_rmb)
        .map(|row| select_from_row(row, select_0based))
}

/// Resolves exact `Tích lũy tiêu phí` (`activity_consume`) triplets for `req_consume`.
pub fn lookup_consume_rewards(req_consume: u64) -> Option<Vec<RewardTriplet>> {
    CONSUME_TABLE
        .get(&req_consume)
        .map(|row| row.rewards.clone())
}

/// Resolves exact `Tích lũy đăng nhập` (`activity_login_reward`) triplets for `(day, select_0based)`.
pub fn lookup_login_reward_rewards(
    day: u32,
    select_0based: Option<usize>,
) -> Option<Vec<RewardTriplet>> {
    LOGIN_REWARD_TABLE
        .get(&u64::from(day))
        .map(|row| select_from_row(row, select_0based))
}

/// Resolves exact `Hoàn trả mỗi ngày` (`activity_recharge_rebate`) triplets for `(row_id, select_1based_or_0)`.
/// Note: `ActDayRebateProxy` sends `1..=N` (1-based) for daily choice rows (`reward_type == 2`),
/// and `0` for row 7 total gift (`reward_type == 1`).
pub fn lookup_recharge_rebate_rewards(
    row_id: u32,
    select_1based_or_0: Option<u32>,
) -> Option<Vec<RewardTriplet>> {
    let row = RECHARGE_REBATE_TABLE.get(&u64::from(row_id))?;
    let idx0 = select_1based_or_0
        .and_then(|v| v.checked_sub(1))
        .map(|v| v as usize);
    Some(select_from_row(row, idx0))
}

/// Authentic `activity.db:activity_vip_benefit` daily rewards for VIP `0..=16`.
pub fn lookup_vip_daily_benefit(vip_lv: u32) -> &'static [RewardTriplet] {
    const TABLE: [&[RewardTriplet]; 17] = [
        &[(1, 0, 10_000)],
        &[(1, 0, 20_000), (4, 16_001, 1)],
        &[(1, 0, 30_000), (4, 16_001, 2)],
        &[(1, 0, 40_000), (4, 16_001, 3), (4, 17_002, 1)],
        &[(1, 0, 50_000), (4, 16_001, 4), (4, 17_002, 2)],
        &[
            (1, 0, 60_000),
            (4, 16_001, 5),
            (4, 17_002, 3),
            (4, 10_203, 1),
        ],
        &[
            (1, 0, 70_000),
            (4, 16_001, 6),
            (4, 17_002, 4),
            (4, 10_203, 2),
            (4, 10_029, 1),
        ],
        &[
            (1, 0, 80_000),
            (4, 16_001, 6),
            (4, 17_002, 5),
            (4, 10_203, 3),
            (4, 10_029, 1),
            (4, 10_012, 2),
        ],
        &[
            (1, 0, 90_000),
            (4, 16_001, 7),
            (4, 17_002, 6),
            (4, 10_203, 4),
            (4, 10_029, 1),
            (4, 10_012, 2),
            (4, 10_031, 1),
            (4, 18_006, 1),
        ],
        &[
            (1, 0, 100_000),
            (4, 16_001, 7),
            (4, 17_002, 6),
            (4, 10_203, 5),
            (4, 10_029, 2),
            (4, 10_012, 4),
            (4, 10_031, 1),
            (4, 18_006, 2),
        ],
        &[
            (1, 0, 110_000),
            (4, 16_001, 8),
            (4, 17_002, 7),
            (4, 10_203, 6),
            (4, 10_029, 2),
            (4, 10_012, 4),
            (4, 10_031, 1),
            (4, 18_006, 2),
            (4, 19_011, 1),
        ],
        &[
            (1, 0, 120_000),
            (4, 16_001, 8),
            (4, 17_002, 7),
            (4, 10_203, 7),
            (4, 10_029, 2),
            (4, 10_012, 6),
            (4, 10_031, 1),
            (4, 18_006, 3),
            (4, 19_011, 1),
        ],
        &[
            (1, 0, 130_000),
            (4, 16_001, 9),
            (4, 17_002, 8),
            (4, 10_203, 8),
            (4, 10_029, 2),
            (4, 10_012, 6),
            (4, 10_031, 2),
            (4, 18_006, 4),
            (4, 19_011, 2),
            (4, 10_021, 1),
        ],
        &[
            (1, 0, 140_000),
            (4, 16_001, 9),
            (4, 17_002, 8),
            (4, 10_203, 8),
            (4, 10_029, 2),
            (4, 10_012, 8),
            (4, 10_031, 2),
            (4, 18_006, 5),
            (4, 19_011, 2),
            (4, 10_021, 2),
        ],
        &[
            (1, 0, 150_000),
            (4, 16_001, 10),
            (4, 17_002, 9),
            (4, 10_203, 9),
            (4, 10_029, 2),
            (4, 10_012, 8),
            (4, 10_031, 2),
            (4, 18_006, 6),
            (4, 19_011, 3),
            (4, 10_021, 2),
        ],
        &[
            (1, 0, 180_000),
            (4, 16_001, 10),
            (4, 17_002, 9),
            (4, 10_203, 9),
            (4, 10_029, 2),
            (4, 10_012, 9),
            (4, 10_031, 2),
            (4, 18_006, 7),
            (4, 19_011, 3),
            (4, 10_021, 3),
        ],
        &[
            (1, 0, 200_000),
            (4, 16_001, 10),
            (4, 17_002, 10),
            (4, 10_203, 10),
            (4, 10_029, 2),
            (4, 10_012, 10),
            (4, 10_031, 2),
            (4, 18_006, 8),
            (4, 19_011, 4),
            (4, 10_021, 4),
        ],
    ];
    TABLE.get(vip_lv as usize).copied().unwrap_or(TABLE[16])
}

/// Authentic `activity.db:activity_vip_benefit` weekly VIP package `(sale_price_gold, rewards)` for VIP `0..=16`.
pub fn lookup_vip_weekly_package(vip_lv: u32) -> (u64, &'static [RewardTriplet]) {
    const TABLE: [(u64, &[RewardTriplet]); 17] = [
        (250, &[(1, 0, 500_000)]),
        (250, &[(4, 22_102, 10)]),
        (250, &[(4, 22_202, 10)]),
        (250, &[(4, 33_003, 10)]),
        (100, &[(4, 10_010, 200)]),
        (250, &[(4, 10_012, 100)]),
        (250, &[(4, 15_005, 100)]),
        (500, &[(15, 0, 1_000)]),
        (500, &[(4, 10_204, 50)]),
        (750, &[(1, 0, 1_500_000)]),
        (625, &[(4, 10_012, 250)]),
        (625, &[(4, 15_005, 250)]),
        (750, &[(15, 0, 1_500)]),
        (750, &[(1, 0, 1_500_000)]),
        (625, &[(4, 10_012, 250)]),
        (625, &[(4, 15_005, 250)]),
        (750, &[(15, 0, 1_500)]),
    ];
    TABLE.get(vip_lv as usize).copied().unwrap_or(TABLE[16])
}

/// Authentic `mission.db:mission_daily` `exp_reward[2]` per-level protagonist EXP multiplier
/// (`exp = exp_reward[1] + level * exp_reward[2]`, `exp_reward[1] == 0` for all 46 rows).
pub fn lookup_daily_task_exp_per_level(task_id: u32) -> u64 {
    match task_id {
        1 | 3 | 14 | 17 | 19 => 50,
        4 | 7 | 12 | 16 | 21 | 22 | 26..=32 | 34 | 35 => 30,
        20 => 10,
        2 | 5 | 6 | 8..=11 | 13 | 15 | 18 | 23..=25 | 33 | 36..=46 => 40,
        _ => 30,
    }
}

/// Authentic `activity.db:vip_weeklyGift` `(gold_cost, buy_limit, rewards)` for IDs `1..=13`.
pub fn lookup_vip_weekly_gift(id: u32) -> Option<(u64, u64, &'static [RewardTriplet])> {
    const TABLE: [(u64, u64, &[RewardTriplet]); 13] = [
        (100, 1, &[(1, 0, 200_000)]),
        (125, 1, &[(4, 22_202, 5)]),
        (125, 1, &[(4, 22_102, 5)]),
        (240, 1, &[(4, 17_004, 5)]),
        (320, 2, &[(4, 10_204, 20)]),
        (250, 1, &[(1, 0, 500_000)]),
        (80, 2, &[(4, 10_014, 200)]),
        (200, 2, &[(4, 10_012, 50)]),
        (500, 1, &[(1, 0, 1_000_000)]),
        (160, 2, &[(4, 15_005, 100)]),
        (750, 1, &[(1, 0, 1_500_000)]),
        (1_000, 1, &[(1, 0, 2_000_000)]),
        (400, 1, &[(4, 17_004, 10)]),
    ];
    id.checked_sub(1)
        .and_then(|i| TABLE.get(i as usize).copied())
}
