use crate::event_pay::helpers::Triplet;

use super::tables_daily::{
    ActDailyRow, DailyRecharge2Row, WeekGiftRow, ACT_DAILY_POINT_ROWS, ACT_DAILY_ROWS,
    ACT_DAILY_SHOP_ROWS, DAILY_RECHARGE2_ROWS,
};
use super::tables_week_gift::ACT_WEEK_GIFT_ROWS;

pub(crate) const QUARTER_REWARDS: [&[Triplet]; 4] = [
    &[(4, 21_150, 3), (4, 28_036, 1), (4, 20_706, 1)],
    &[(4, 28_036, 1), (4, 28_634, 3), (4, 20_911, 1)],
    &[(4, 29_035, 20), (4, 21_000, 5), (2, 0, 1_000)],
    &[(4, 27_895, 10), (4, 21_000, 5), (2, 0, 500)],
];

const FIRST_GIFT_TIERS: &[(u32, u64, &[Triplet])] = &[
    (1, 60, &[(4, 27_501, 1), (4, 22_202, 2), (4, 22_102, 2)]),
    (2, 980, &[(4, 115_003, 1), (4, 22_202, 5), (4, 17_004, 5)]),
    (3, 2_880, &[(4, 28_937, 1), (4, 29_004, 1), (4, 22_102, 5)]),
];

pub(crate) const DIANQUAN_ROWS: &[(u32, u64, u32, u32)] = &[
    (1, 60, 2701, 2601),
    (2, 300, 2702, 2602),
    (3, 680, 2703, 2603),
    (4, 980, 2704, 2604),
    (5, 1_680, 2705, 2605),
    (6, 2_680, 2706, 2606),
    (7, 4_180, 2707, 2607),
    (8, 6_480, 2708, 2608),
    (9, 20_000, 2709, 2609),
    (10, 200_000, 2710, 2610),
];

pub(crate) const RECHARGE_CURRENT_ROWS: &[(u32, u64, &[Triplet])] = &[
    (1, 240, &[(4, 19_133, 1), (4, 19_135, 3_000), (2, 0, 240)]),
    (
        2,
        1_500,
        &[(4, 19_133, 3), (4, 19_135, 15_000), (2, 0, 1_500)],
    ),
    (3, 5_800, &[(4, 19_133, 3), (4, 19_136, 50), (2, 0, 5_800)]),
    (
        4,
        58_000,
        &[(4, 19_133, 30), (4, 19_136, 500), (2, 0, 58_000)],
    ),
];

pub(crate) const TM_RECHARGE_CURRENT_ROWS: &[(u32, u64, &[Triplet])] = &[
    (1, 240, &[(4, 19_133, 1), (4, 5_209_005, 2)]),
    (2, 600, &[(4, 19_133, 3), (4, 5_209_005, 3)]),
    (3, 2_500, &[(4, 19_133, 3), (4, 5_209_005, 10)]),
    (4, 25_000, &[(4, 19_133, 30), (4, 5_209_005, 100)]),
];

pub(crate) const ACTIVE_TASK_SHOP_WARES: &[(u32, u32, u32, u32, u32)] = &[
    (1, 19_903, 20, 10, 1),
    (2, 39_238, 10, 50, 1),
    (3, 19_144, 2, 10, 1),
    (4, 19_903, 30, 15, 1),
    (5, 39_238, 20, 100, 1),
    (6, 19_144, 4, 10, 1),
    (7, 4_700_110, 20, 80, 5),
    (8, 39_238, 40, 150, 1),
    (9, 19_144, 6, 10, 1),
    (10, 19_136, 5, 40, 2),
    (11, 39_238, 80, 200, 1),
    (12, 19_144, 8, 10, 1),
    (13, 19_136, 15, 120, 6),
    (14, 20_080, 80, 250, 1),
    (15, 19_144, 10, 10, 1),
];

pub(crate) type ActiveTaskShopGiftRow = (u32, Option<u64>, u64, u32, &'static [Triplet]);
pub(crate) const ACTIVE_TASK_SHOP_GIFTS: &[ActiveTaskShopGiftRow] = &[
    (1, Some(1_888), 0, 1, &[(4, 19_903, 30)]),
    (2, None, 240, 1, &[(4, 19_903, 45), (2, 0, 240)]),
    (3, None, 880, 2, &[(4, 19_903, 90), (2, 0, 880)]),
    (4, None, 1_500, 3, &[(4, 19_903, 120), (2, 0, 1_500)]),
    (5, None, 2_500, 5, &[(4, 19_903, 170), (2, 0, 2_500)]),
    (6, None, 5_800, 10, &[(4, 19_903, 330), (2, 0, 5_800)]),
];

pub(crate) const EIGHT_YEARS_CHARGES: &[(u32, u64, &[Triplet])] = &[
    (1, 880, &[]),
    (2, 240, &[]),
    (3, 1_500, &[]),
    (4, 0, &[(95, 0, 1), (2, 0, 188)]),
    (5, 240, &[(2, 0, 240), (95, 0, 6), (4, 20_911, 1)]),
    (
        6,
        880,
        &[
            (2, 0, 880),
            (95, 0, 19),
            (4, 20_344, 1),
            (4, 19_129, 2),
            (4, 20_911, 3),
        ],
    ),
    (
        7,
        1_500,
        &[
            (2, 0, 1_500),
            (95, 0, 33),
            (4, 20_344, 2),
            (4, 19_129, 4),
            (4, 20_911, 5),
        ],
    ),
    (
        8,
        5_800,
        &[
            (2, 0, 5_800),
            (95, 0, 130),
            (4, 20_344, 6),
            (4, 19_129, 12),
            (4, 20_911, 20),
        ],
    ),
    (9, 240, &[(2, 0, 240), (97, 0, 1), (4, 20_911, 1)]),
    (
        10,
        880,
        &[
            (2, 0, 880),
            (97, 0, 3),
            (4, 20_344, 1),
            (4, 19_129, 2),
            (4, 20_911, 3),
        ],
    ),
    (
        11,
        1_500,
        &[
            (2, 0, 1_500),
            (97, 0, 5),
            (4, 20_344, 2),
            (4, 19_129, 4),
            (4, 20_911, 5),
        ],
    ),
    (
        12,
        5_800,
        &[
            (2, 0, 5_800),
            (97, 0, 21),
            (4, 20_344, 6),
            (4, 19_129, 12),
            (4, 20_911, 20),
        ],
    ),
];

#[inline]
pub(crate) fn lookup_act_daily_row(id: u32) -> Option<&'static ActDailyRow> {
    id.checked_sub(1)
        .and_then(|idx| ACT_DAILY_ROWS.get(idx as usize))
}

#[inline]
pub(crate) fn lookup_act_daily_shop_row(id: u32) -> Option<&'static (u32, u32, u32, u32, u32)> {
    id.checked_sub(1)
        .and_then(|idx| ACT_DAILY_SHOP_ROWS.get(idx as usize))
}

#[inline]
pub(crate) fn lookup_act_daily_point_row(id: u32) -> Option<&'static (u32, u64, u32)> {
    id.checked_sub(1)
        .and_then(|idx| ACT_DAILY_POINT_ROWS.get(idx as usize))
}

#[inline]
pub(crate) fn lookup_daily_recharge2_row(id: u32) -> Option<&'static DailyRecharge2Row> {
    id.checked_sub(1)
        .and_then(|idx| DAILY_RECHARGE2_ROWS.get(idx as usize))
}

#[inline]
pub(crate) fn lookup_week_gift_row(id: u32) -> Option<&'static WeekGiftRow> {
    id.checked_sub(1)
        .and_then(|idx| ACT_WEEK_GIFT_ROWS.get(idx as usize))
}

#[inline]
pub(crate) fn lookup_first_gift_tier(tier: u32) -> Option<&'static (u32, u64, &'static [Triplet])> {
    tier.checked_sub(1)
        .and_then(|idx| FIRST_GIFT_TIERS.get(idx as usize))
}

#[inline]
pub(crate) fn lookup_dianquan_row(
    item_id: u32,
    pay_id: u32,
) -> Option<&'static (u32, u64, u32, u32)> {
    let len = DIANQUAN_ROWS.len();
    [
        item_id.checked_sub(1),
        pay_id.checked_sub(2701),
        pay_id.checked_sub(2601),
    ]
    .into_iter()
    .flatten()
    .map(|idx| idx as usize)
    .filter(|&idx| idx < len)
    .min()
    .map(|idx| &DIANQUAN_ROWS[idx])
}

#[inline]
pub(crate) fn lookup_recharge_current_row(
    id: u32,
    is_tm: bool,
) -> Option<&'static (u32, u64, &'static [Triplet])> {
    let rows = if is_tm {
        TM_RECHARGE_CURRENT_ROWS
    } else {
        RECHARGE_CURRENT_ROWS
    };
    id.checked_sub(1).and_then(|idx| rows.get(idx as usize))
}

#[inline]
pub(crate) fn lookup_active_task_shop_ware(id: u32) -> Option<&'static (u32, u32, u32, u32, u32)> {
    id.checked_sub(1)
        .and_then(|idx| ACTIVE_TASK_SHOP_WARES.get(idx as usize))
}

#[inline]
pub(crate) fn lookup_active_task_shop_gift(id: u32) -> Option<&'static ActiveTaskShopGiftRow> {
    id.checked_sub(1)
        .and_then(|idx| ACTIVE_TASK_SHOP_GIFTS.get(idx as usize))
}

#[inline]
pub(crate) fn lookup_eight_years_charge(
    id: u32,
) -> Option<&'static (u32, u64, &'static [Triplet])> {
    id.checked_sub(1)
        .and_then(|idx| EIGHT_YEARS_CHARGES.get(idx as usize))
}
