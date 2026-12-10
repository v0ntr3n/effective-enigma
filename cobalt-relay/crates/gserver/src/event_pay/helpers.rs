//! Zero-clone JSON accessors/mutators, 1-based O(1) static SQLite lookup tables,
//! currency deduction / triplet reward granting, and S2C push builders.

use std::collections::BTreeMap;

use gserver_player::{
    classify_template_id, BagDelta, CurrencyType, JsonValue as PlayerJson, PlayerError,
    PlayerProfile,
};
use gserver_protocol::{S2cEnvelope, Value};

use crate::bridge::{player_json_to_amf3, u64_to_amf3};
use crate::player_rpcs::{
    build_bag_delta_env, build_new_heroes_env, build_user_update_env, map_player_err,
    resync_gameplay_with_store, rpc_err, vmap, PlayerRpcSuccess, RpcCtx, RpcResult,
};

pub(super) type Triplet = (u32, u32, u64);

// ============================================================================
// Exact SQLite Database Tables (`activity.db`, `recharge_dianquan.db`,
// `recharge_current.db`, `timeMachine_recharge_current.db`, `activeTaskShop.db`,
// `activity_eightYears.db`)
// ============================================================================

pub(super) fn tm_ploy_gift_rewards(id: u32) -> &'static [Triplet] {
    const ROWS: [&[Triplet]; 31] = [
        &[
            (4, 5_310_001, 400),
            (4, 5_201_020, 25),
            (4, 5_201_012, 10),
            (4, 5_201_013, 1),
            (4, 5_201_028, 1),
        ],
        &[
            (4, 5_320_001, 400),
            (4, 5_201_021, 25),
            (4, 5_201_012, 40),
            (4, 5_201_013, 4),
            (4, 5_201_025, 2),
            (4, 5_201_027, 1),
        ],
        &[
            (4, 5_330_001, 200),
            (4, 5_201_022, 20),
            (4, 5_201_012, 100),
            (4, 5_201_013, 10),
            (4, 5_201_025, 5),
            (4, 5_201_026, 1),
        ],
        &[
            (4, 5_330_002, 200),
            (4, 5_201_023, 20),
            (4, 5_201_012, 100),
            (4, 5_201_013, 10),
            (4, 5_201_025, 5),
            (4, 5_201_026, 1),
        ],
        &[
            (4, 5_330_003, 200),
            (4, 5_201_031, 20),
            (4, 5_201_012, 100),
            (4, 5_201_013, 10),
            (4, 5_201_025, 5),
            (4, 5_201_026, 1),
        ],
        &[(4, 22_102, 10), (4, 5_209_005, 2), (4, 5_209_001, 1)],
        &[(4, 22_102, 100), (4, 5_209_005, 10), (4, 5_201_027, 1)],
        &[(4, 19_181, 400), (4, 5_209_005, 2), (4, 5_209_001, 1)],
        &[(4, 19_181, 2_500), (4, 5_209_005, 6), (4, 5_209_003, 1)],
        &[(4, 19_181, 10_000), (4, 5_209_005, 25), (4, 5_201_026, 1)],
        &[(4, 19_180, 400), (4, 5_209_005, 2), (4, 5_209_001, 1)],
        &[(4, 19_180, 2_500), (4, 5_209_005, 6), (4, 5_209_003, 1)],
        &[(4, 19_180, 10_000), (4, 5_209_005, 25), (4, 5_201_026, 1)],
        &[(4, 19_179, 650), (4, 5_209_005, 2), (4, 5_209_001, 1)],
        &[(4, 19_179, 3_700), (4, 5_209_005, 6), (4, 5_209_003, 1)],
        &[(4, 19_179, 15_000), (4, 5_209_005, 25), (4, 5_201_026, 1)],
        &[(4, 19_178, 800), (4, 5_209_005, 2), (4, 5_209_001, 1)],
        &[(4, 19_178, 5_000), (4, 5_209_005, 6), (4, 5_209_003, 1)],
        &[(4, 19_178, 20_000), (4, 5_209_005, 25), (4, 5_201_026, 1)],
        &[(4, 29_034, 10), (4, 5_209_005, 2), (4, 5_209_001, 1)],
        &[(4, 29_034, 100), (4, 5_209_005, 10), (4, 5_201_027, 1)],
        &[
            (4, 20_413, 1),
            (4, 10_015, 2_000),
            (4, 5_209_005, 2),
            (4, 5_209_001, 1),
        ],
        &[(4, 20_413, 10), (4, 5_209_005, 10), (4, 5_201_027, 1)],
        &[
            (4, 28_929, 1),
            (4, 28_722, 1),
            (4, 28_604, 1),
            (4, 10_015, 5_000),
            (4, 5_209_005, 4),
            (4, 5_209_002, 1),
        ],
        &[
            (4, 20_137, 1),
            (4, 10_015, 10_000),
            (4, 5_209_005, 6),
            (4, 5_209_003, 1),
        ],
        &[
            (4, 20_137, 2),
            (4, 28_929, 1),
            (4, 28_722, 1),
            (4, 28_604, 1),
            (4, 10_015, 15_000),
            (4, 5_209_005, 20),
            (4, 5_209_004, 1),
        ],
        &[
            (4, 20_137, 4),
            (4, 28_929, 3),
            (4, 28_722, 2),
            (4, 28_604, 2),
            (4, 10_015, 15_000),
            (4, 5_209_005, 25),
            (4, 5_201_026, 1),
        ],
        &[
            (4, 5_330_004, 200),
            (4, 5_201_032, 20),
            (4, 5_201_012, 100),
            (4, 5_201_013, 10),
            (4, 5_201_025, 5),
            (4, 5_201_026, 1),
        ],
        &[
            (4, 5_600_001, 250),
            (4, 5_201_033, 25),
            (4, 10_049, 700),
            (4, 5_201_012, 100),
            (4, 5_201_013, 10),
            (4, 5_201_025, 5),
            (4, 5_201_026, 1),
        ],
        &[
            (4, 5_330_005, 200),
            (4, 5_201_034, 20),
            (4, 5_201_012, 100),
            (4, 5_201_013, 10),
            (4, 5_201_025, 5),
            (4, 5_201_026, 1),
        ],
        &[
            (4, 5_600_002, 250),
            (4, 5_201_035, 25),
            (4, 10_049, 700),
            (4, 5_201_012, 100),
            (4, 5_201_013, 10),
            (4, 5_201_025, 5),
            (4, 5_201_026, 1),
        ],
    ];
    id.checked_sub(1)
        .and_then(|idx| ROWS.get(idx as usize))
        .copied()
        .unwrap_or(&[])
}

pub(super) struct ActDailyRow {
    pub(super) id: u32,
    pub(super) goldprice: u64,
    pub(super) reward1: &'static [Triplet],
    pub(super) reward2: &'static [Triplet],
}

pub(super) const ACT_DAILY_ROWS: &[ActDailyRow] = &[
    ActDailyRow {
        id: 1,
        goldprice: 0,
        reward1: &[(2, 0, 20)],
        reward2: &[(4, 22_102, 1), (4, 22_202, 1)],
    },
    ActDailyRow {
        id: 2,
        goldprice: 10,
        reward1: &[(4, 14_374, 1)],
        reward2: &[(2, 0, 100), (1, 0, 500_000)],
    },
    ActDailyRow {
        id: 3,
        goldprice: 20,
        reward1: &[(4, 14_374, 1)],
        reward2: &[(2, 0, 150), (1, 0, 1_000_000)],
    },
    ActDailyRow {
        id: 4,
        goldprice: 60,
        reward1: &[(4, 14_374, 1)],
        reward2: &[(2, 0, 200), (4, 21_045, 1), (4, 28_629, 1)],
    },
    ActDailyRow {
        id: 5,
        goldprice: 600,
        reward1: &[],
        reward2: &[],
    },
    ActDailyRow {
        id: 6,
        goldprice: 240,
        reward1: &[(4, 14_374, 5)],
        reward2: &[(2, 0, 300), (4, 21_045, 5), (4, 28_629, 3)],
    },
    ActDailyRow {
        id: 7,
        goldprice: 600,
        reward1: &[(4, 14_374, 10)],
        reward2: &[(2, 0, 600), (4, 21_045, 10), (4, 28_629, 5)],
    },
    ActDailyRow {
        id: 8,
        goldprice: 880,
        reward1: &[(4, 14_374, 15)],
        reward2: &[(2, 0, 900), (4, 21_045, 15), (4, 28_629, 7)],
    },
    ActDailyRow {
        id: 9,
        goldprice: 5_800,
        reward1: &[(4, 14_374, 50)],
        reward2: &[
            (2, 0, 6_000),
            (4, 21_045, 50),
            (4, 28_629, 15),
            (4, 28_672, 30),
        ],
    },
    ActDailyRow {
        id: 10,
        goldprice: 5_800,
        reward1: &[(4, 14_374, 50)],
        reward2: &[
            (2, 0, 6_000),
            (4, 21_045, 50),
            (4, 28_629, 15),
            (4, 21_046, 40),
        ],
    },
    ActDailyRow {
        id: 11,
        goldprice: 5_800,
        reward1: &[(4, 14_374, 50)],
        reward2: &[
            (2, 0, 6_000),
            (4, 21_045, 50),
            (4, 28_629, 15),
            (4, 28_070, 40),
        ],
    },
    ActDailyRow {
        id: 12,
        goldprice: 5_800,
        reward1: &[(4, 14_374, 50)],
        reward2: &[
            (2, 0, 6_000),
            (4, 21_045, 50),
            (4, 28_629, 15),
            (4, 28_660, 40),
        ],
    },
];

pub(super) const ACT_DAILY_SHOP_ROWS: &[(u32, u32, u32, u32, u32)] = &[
    (1, 27_941, 1, 100, 1),
    (2, 28_030, 1, 200, 1),
    (3, 28_604, 1, 300, 1),
    (4, 28_070, 10, 15, 8),
    (5, 28_672, 10, 20, 6),
    (6, 28_682, 1, 30, 4),
    (7, 28_680, 10, 15, 8),
    (8, 28_070, 10, 20, 8),
    (9, 28_672, 10, 25, 6),
    (10, 28_682, 1, 40, 4),
    (11, 28_680, 10, 20, 8),
    (12, 28_622, 1, 5, 10),
    (13, 28_623, 1, 3, 10),
    (14, 28_622, 1, 4, 5),
    (15, 28_623, 1, 2, 5),
];

const ACT_DAILY_POINT_ROWS: &[(u32, u64, u32)] = &[
    (1, 300, 21_079),
    (2, 3_500, 21_083),
    (3, 10_000, 21_080),
    (4, 20_000, 21_081),
    (5, 30_000, 21_082),
];

pub(super) struct DailyRecharge2Row {
    pub(super) id: u32,
    pub(super) goldprice: u64,
    pub(super) limit: u32,
    pub(super) reward: &'static [Triplet],
}

pub(super) const DAILY_RECHARGE2_ROWS: &[DailyRecharge2Row] = &[
    DailyRecharge2Row {
        id: 1,
        goldprice: 880,
        limit: 1,
        reward: &[(4, 19_135, 10_000), (4, 19_136, 5), (2, 0, 880)],
    },
    DailyRecharge2Row {
        id: 2,
        goldprice: 5_800,
        limit: 20,
        reward: &[(4, 19_136, 99), (4, 19_144, 20), (2, 0, 5_800)],
    },
    DailyRecharge2Row {
        id: 3,
        goldprice: 5_800,
        limit: 10,
        reward: &[(4, 19_144, 50), (4, 4_700_110, 300), (2, 0, 5_800)],
    },
    DailyRecharge2Row {
        id: 4,
        goldprice: 5_800,
        limit: 2,
        reward: &[(4, 19_135, 50_000), (2, 0, 5_800)],
    },
    DailyRecharge2Row {
        id: 5,
        goldprice: 880,
        limit: 5,
        reward: &[(4, 19_155, 30), (4, 19_136, 5), (2, 0, 880)],
    },
];

pub(super) struct WeekGiftRow {
    pub(super) id: u32,
    pub(super) min_lv: u32,
    pub(super) max_lv: u32,
    pub(super) tabs: u8,
    pub(super) kind: u8,
    pub(super) gold_cost: u64,
    pub(super) recharge_rmb: u64,
    pub(super) buy_times: u32,
    pub(super) reward: &'static [Triplet],
}

pub(super) const ACT_WEEK_GIFT_ROWS: &[WeekGiftRow] = &[
    WeekGiftRow {
        id: 1,
        min_lv: 1,
        max_lv: 100,
        tabs: 1,
        kind: 1,
        gold_cost: 0,
        recharge_rmb: 0,
        buy_times: 1,
        reward: &[(4, 16_012, 2), (2, 0, 88), (4, 22_102, 4)],
    },
    WeekGiftRow {
        id: 2,
        min_lv: 1,
        max_lv: 100,
        tabs: 1,
        kind: 1,
        gold_cost: 128,
        recharge_rmb: 0,
        buy_times: 1,
        reward: &[
            (4, 28_002, 4),
            (4, 22_102, 3),
            (4, 22_202, 3),
            (4, 181_002, 15),
        ],
    },
    WeekGiftRow {
        id: 3,
        min_lv: 1,
        max_lv: 100,
        tabs: 1,
        kind: 1,
        gold_cost: 358,
        recharge_rmb: 0,
        buy_times: 2,
        reward: &[(4, 16_012, 2), (4, 22_102, 4), (2, 0, 88)],
    },
    WeekGiftRow {
        id: 4,
        min_lv: 1,
        max_lv: 100,
        tabs: 1,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 6,
        buy_times: 4,
        reward: &[(4, 33_006, 1), (2, 0, 888), (4, 29_237, 1)],
    },
    WeekGiftRow {
        id: 5,
        min_lv: 1,
        max_lv: 100,
        tabs: 1,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 98,
        buy_times: 3,
        reward: &[
            (4, 28_002, 4),
            (4, 22_102, 3),
            (4, 22_202, 3),
            (4, 181_002, 15),
        ],
    },
    WeekGiftRow {
        id: 6,
        min_lv: 1,
        max_lv: 100,
        tabs: 1,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 418,
        buy_times: 1,
        reward: &[(4, 114_003, 1), (4, 16_012, 8), (2, 0, 1_688)],
    },
    WeekGiftRow {
        id: 7,
        min_lv: 101,
        max_lv: 130,
        tabs: 1,
        kind: 1,
        gold_cost: 0,
        recharge_rmb: 0,
        buy_times: 1,
        reward: &[(4, 27_600, 40), (4, 10_010, 888), (2, 0, 288)],
    },
    WeekGiftRow {
        id: 8,
        min_lv: 101,
        max_lv: 130,
        tabs: 1,
        kind: 1,
        gold_cost: 128,
        recharge_rmb: 0,
        buy_times: 1,
        reward: &[
            (4, 28_002, 4),
            (4, 22_102, 3),
            (4, 22_202, 3),
            (4, 181_002, 15),
        ],
    },
    WeekGiftRow {
        id: 9,
        min_lv: 101,
        max_lv: 130,
        tabs: 1,
        kind: 1,
        gold_cost: 358,
        recharge_rmb: 0,
        buy_times: 2,
        reward: &[(4, 27_403, 10), (4, 200_003, 10), (2, 0, 188)],
    },
    WeekGiftRow {
        id: 10,
        min_lv: 101,
        max_lv: 130,
        tabs: 1,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 6,
        buy_times: 4,
        reward: &[(4, 27_600, 60), (4, 10_010, 1_888), (2, 0, 588)],
    },
    WeekGiftRow {
        id: 11,
        min_lv: 101,
        max_lv: 130,
        tabs: 1,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 98,
        buy_times: 3,
        reward: &[(4, 28_006, 2), (4, 181_002, 10), (4, 10_012, 250)],
    },
    WeekGiftRow {
        id: 12,
        min_lv: 101,
        max_lv: 130,
        tabs: 1,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 418,
        buy_times: 1,
        reward: &[(4, 27_403, 60), (4, 32_002, 1), (4, 200_003, 50)],
    },
    WeekGiftRow {
        id: 13,
        min_lv: 131,
        max_lv: 999,
        tabs: 1,
        kind: 1,
        gold_cost: 0,
        recharge_rmb: 0,
        buy_times: 1,
        reward: &[
            (4, 28_002, 4),
            (4, 22_102, 3),
            (4, 22_202, 3),
            (4, 181_002, 15),
        ],
    },
    WeekGiftRow {
        id: 14,
        min_lv: 131,
        max_lv: 999,
        tabs: 1,
        kind: 1,
        gold_cost: 128,
        recharge_rmb: 0,
        buy_times: 1,
        reward: &[(4, 200_003, 10), (4, 10_018, 10), (2, 0, 488)],
    },
    WeekGiftRow {
        id: 15,
        min_lv: 131,
        max_lv: 999,
        tabs: 1,
        kind: 1,
        gold_cost: 358,
        recharge_rmb: 0,
        buy_times: 2,
        reward: &[(4, 29_045, 4), (4, 22_102, 5), (2, 0, 288)],
    },
    WeekGiftRow {
        id: 16,
        min_lv: 131,
        max_lv: 999,
        tabs: 1,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 6,
        buy_times: 4,
        reward: &[(4, 27_507, 30), (4, 10_020, 150), (4, 10_018, 50)],
    },
    WeekGiftRow {
        id: 17,
        min_lv: 131,
        max_lv: 999,
        tabs: 1,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 98,
        buy_times: 3,
        reward: &[(4, 200_003, 50), (4, 10_018, 50), (2, 0, 1_288)],
    },
    WeekGiftRow {
        id: 18,
        min_lv: 131,
        max_lv: 999,
        tabs: 1,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 418,
        buy_times: 1,
        reward: &[(4, 29_040, 1), (4, 29_237, 1), (2, 0, 888)],
    },
    WeekGiftRow {
        id: 19,
        min_lv: 1,
        max_lv: 100,
        tabs: 2,
        kind: 1,
        gold_cost: 0,
        recharge_rmb: 0,
        buy_times: 1,
        reward: &[(4, 16_012, 2), (2, 0, 88), (4, 22_102, 4)],
    },
    WeekGiftRow {
        id: 20,
        min_lv: 1,
        max_lv: 100,
        tabs: 2,
        kind: 1,
        gold_cost: 1_288,
        recharge_rmb: 0,
        buy_times: 1,
        reward: &[
            (4, 28_002, 4),
            (4, 22_102, 3),
            (4, 22_202, 3),
            (4, 181_002, 15),
        ],
    },
    WeekGiftRow {
        id: 21,
        min_lv: 1,
        max_lv: 100,
        tabs: 2,
        kind: 1,
        gold_cost: 3_588,
        recharge_rmb: 0,
        buy_times: 2,
        reward: &[(4, 16_012, 2), (4, 22_102, 4), (2, 0, 88)],
    },
    WeekGiftRow {
        id: 22,
        min_lv: 1,
        max_lv: 100,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 30,
        buy_times: 5,
        reward: &[(4, 33_006, 1), (2, 0, 888), (4, 29_237, 1)],
    },
    WeekGiftRow {
        id: 23,
        min_lv: 1,
        max_lv: 100,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 68,
        buy_times: 4,
        reward: &[
            (4, 28_002, 4),
            (4, 22_102, 3),
            (4, 22_202, 3),
            (4, 181_002, 15),
        ],
    },
    WeekGiftRow {
        id: 24,
        min_lv: 1,
        max_lv: 100,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 168,
        buy_times: 3,
        reward: &[(4, 114_003, 1), (4, 16_012, 8), (2, 0, 1_688)],
    },
    WeekGiftRow {
        id: 25,
        min_lv: 1,
        max_lv: 100,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 268,
        buy_times: 2,
        reward: &[(4, 27_600, 40), (4, 10_010, 888), (2, 0, 288)],
    },
    WeekGiftRow {
        id: 26,
        min_lv: 1,
        max_lv: 100,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 648,
        buy_times: 1,
        reward: &[
            (4, 28_002, 4),
            (4, 22_102, 3),
            (4, 22_202, 3),
            (4, 181_002, 15),
        ],
    },
    WeekGiftRow {
        id: 27,
        min_lv: 101,
        max_lv: 130,
        tabs: 2,
        kind: 1,
        gold_cost: 0,
        recharge_rmb: 0,
        buy_times: 1,
        reward: &[(4, 27_403, 10), (4, 200_003, 10), (2, 0, 188)],
    },
    WeekGiftRow {
        id: 28,
        min_lv: 101,
        max_lv: 130,
        tabs: 2,
        kind: 1,
        gold_cost: 1_288,
        recharge_rmb: 0,
        buy_times: 1,
        reward: &[(4, 27_600, 60), (4, 10_010, 1_888), (2, 0, 588)],
    },
    WeekGiftRow {
        id: 29,
        min_lv: 101,
        max_lv: 130,
        tabs: 2,
        kind: 1,
        gold_cost: 3_588,
        recharge_rmb: 0,
        buy_times: 2,
        reward: &[(4, 28_006, 2), (4, 181_002, 10), (4, 10_012, 250)],
    },
    WeekGiftRow {
        id: 30,
        min_lv: 101,
        max_lv: 130,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 30,
        buy_times: 5,
        reward: &[(4, 27_403, 60), (4, 32_002, 1), (4, 200_003, 50)],
    },
    WeekGiftRow {
        id: 31,
        min_lv: 101,
        max_lv: 130,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 68,
        buy_times: 4,
        reward: &[
            (4, 28_002, 4),
            (4, 22_102, 3),
            (4, 22_202, 3),
            (4, 181_002, 15),
        ],
    },
    WeekGiftRow {
        id: 32,
        min_lv: 101,
        max_lv: 130,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 168,
        buy_times: 3,
        reward: &[(4, 200_003, 10), (4, 10_018, 10), (2, 0, 488)],
    },
    WeekGiftRow {
        id: 33,
        min_lv: 101,
        max_lv: 130,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 268,
        buy_times: 2,
        reward: &[(4, 29_045, 4), (4, 22_102, 5), (2, 0, 288)],
    },
    WeekGiftRow {
        id: 34,
        min_lv: 101,
        max_lv: 130,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 648,
        buy_times: 1,
        reward: &[(4, 27_507, 30), (4, 10_020, 150), (4, 10_018, 50)],
    },
    WeekGiftRow {
        id: 35,
        min_lv: 131,
        max_lv: 999,
        tabs: 2,
        kind: 1,
        gold_cost: 0,
        recharge_rmb: 0,
        buy_times: 1,
        reward: &[(4, 200_003, 50), (4, 10_018, 50), (2, 0, 1_288)],
    },
    WeekGiftRow {
        id: 36,
        min_lv: 131,
        max_lv: 999,
        tabs: 2,
        kind: 1,
        gold_cost: 1_288,
        recharge_rmb: 0,
        buy_times: 1,
        reward: &[(4, 29_040, 1), (4, 29_237, 1), (2, 0, 888)],
    },
    WeekGiftRow {
        id: 37,
        min_lv: 131,
        max_lv: 999,
        tabs: 2,
        kind: 1,
        gold_cost: 3_588,
        recharge_rmb: 0,
        buy_times: 2,
        reward: &[
            (4, 28_002, 4),
            (4, 22_102, 3),
            (4, 22_202, 3),
            (4, 181_002, 15),
        ],
    },
    WeekGiftRow {
        id: 38,
        min_lv: 131,
        max_lv: 999,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 30,
        buy_times: 5,
        reward: &[(4, 29_045, 4), (4, 22_102, 5), (2, 0, 288)],
    },
    WeekGiftRow {
        id: 39,
        min_lv: 131,
        max_lv: 999,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 68,
        buy_times: 4,
        reward: &[
            (4, 28_002, 4),
            (4, 22_102, 3),
            (4, 22_202, 3),
            (4, 181_002, 15),
        ],
    },
    WeekGiftRow {
        id: 40,
        min_lv: 131,
        max_lv: 999,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 168,
        buy_times: 3,
        reward: &[(4, 200_003, 50), (4, 10_018, 50), (2, 0, 1_288)],
    },
    WeekGiftRow {
        id: 41,
        min_lv: 131,
        max_lv: 999,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 268,
        buy_times: 2,
        reward: &[(4, 29_040, 1), (4, 29_237, 1), (2, 0, 888)],
    },
    WeekGiftRow {
        id: 42,
        min_lv: 131,
        max_lv: 999,
        tabs: 2,
        kind: 2,
        gold_cost: 0,
        recharge_rmb: 648,
        buy_times: 1,
        reward: &[(4, 29_035, 80), (4, 19_007, 200), (4, 19_008, 400)],
    },
];

pub(super) const QUARTER_REWARDS: [&[Triplet]; 4] = [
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

pub(super) const DIANQUAN_ROWS: &[(u32, u64, u32, u32)] = &[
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

pub(super) const RECHARGE_CURRENT_ROWS: &[(u32, u64, &[Triplet])] = &[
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

pub(super) const TM_RECHARGE_CURRENT_ROWS: &[(u32, u64, &[Triplet])] = &[
    (1, 240, &[(4, 19_133, 1), (4, 5_209_005, 2)]),
    (2, 600, &[(4, 19_133, 3), (4, 5_209_005, 3)]),
    (3, 2_500, &[(4, 19_133, 3), (4, 5_209_005, 10)]),
    (4, 25_000, &[(4, 19_133, 30), (4, 5_209_005, 100)]),
];

pub(super) const ACTIVE_TASK_SHOP_WARES: &[(u32, u32, u32, u32, u32)] = &[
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

pub(super) type ActiveTaskShopGiftRow = (u32, Option<u64>, u64, u32, &'static [Triplet]);
pub(super) const ACTIVE_TASK_SHOP_GIFTS: &[ActiveTaskShopGiftRow] = &[
    (1, Some(1_888), 0, 1, &[(4, 19_903, 30)]),
    (2, None, 240, 1, &[(4, 19_903, 45), (2, 0, 240)]),
    (3, None, 880, 2, &[(4, 19_903, 90), (2, 0, 880)]),
    (4, None, 1_500, 3, &[(4, 19_903, 120), (2, 0, 1_500)]),
    (5, None, 2_500, 5, &[(4, 19_903, 170), (2, 0, 2_500)]),
];

pub(super) const EIGHT_YEARS_CHARGES: &[(u32, u64, &[Triplet])] = &[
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
pub(super) fn lookup_act_daily_row(id: u32) -> Option<&'static ActDailyRow> {
    id.checked_sub(1)
        .and_then(|idx| ACT_DAILY_ROWS.get(idx as usize))
}

#[inline]
pub(super) fn lookup_act_daily_shop_row(id: u32) -> Option<&'static (u32, u32, u32, u32, u32)> {
    id.checked_sub(1)
        .and_then(|idx| ACT_DAILY_SHOP_ROWS.get(idx as usize))
}

#[inline]
pub(super) fn lookup_act_daily_point_row(id: u32) -> Option<&'static (u32, u64, u32)> {
    id.checked_sub(1)
        .and_then(|idx| ACT_DAILY_POINT_ROWS.get(idx as usize))
}

#[inline]
pub(super) fn lookup_daily_recharge2_row(id: u32) -> Option<&'static DailyRecharge2Row> {
    id.checked_sub(1)
        .and_then(|idx| DAILY_RECHARGE2_ROWS.get(idx as usize))
}

#[inline]
pub(super) fn lookup_week_gift_row(id: u32) -> Option<&'static WeekGiftRow> {
    id.checked_sub(1)
        .and_then(|idx| ACT_WEEK_GIFT_ROWS.get(idx as usize))
}

#[inline]
pub(super) fn lookup_first_gift_tier(tier: u32) -> Option<&'static (u32, u64, &'static [Triplet])> {
    tier.checked_sub(1)
        .and_then(|idx| FIRST_GIFT_TIERS.get(idx as usize))
}

#[inline]
pub(super) fn lookup_dianquan_row(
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
pub(super) fn lookup_recharge_current_row(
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
pub(super) fn lookup_active_task_shop_ware(id: u32) -> Option<&'static (u32, u32, u32, u32, u32)> {
    id.checked_sub(1)
        .and_then(|idx| ACTIVE_TASK_SHOP_WARES.get(idx as usize))
}

#[inline]
pub(super) fn lookup_active_task_shop_gift(id: u32) -> Option<&'static ActiveTaskShopGiftRow> {
    id.checked_sub(1)
        .and_then(|idx| ACTIVE_TASK_SHOP_GIFTS.get(idx as usize))
}

#[inline]
pub(super) fn lookup_eight_years_charge(
    id: u32,
) -> Option<&'static (u32, u64, &'static [Triplet])> {
    id.checked_sub(1)
        .and_then(|idx| EIGHT_YEARS_CHARGES.get(idx as usize))
}

// ============================================================================
// Common State & Mutation Helpers
// ============================================================================

#[inline]
pub(super) fn empty_json_map() -> &'static BTreeMap<String, PlayerJson> {
    static EMPTY: BTreeMap<String, PlayerJson> = BTreeMap::new();
    &EMPTY
}

#[inline]
pub(super) fn sub_obj_ref<'a>(
    profile: &'a PlayerProfile,
    key: &str,
) -> &'a BTreeMap<String, PlayerJson> {
    profile
        .event_state
        .get(key)
        .and_then(PlayerJson::as_object)
        .unwrap_or_else(|| empty_json_map())
}

#[inline]
pub(super) fn nested_ref<'a>(
    map: &'a BTreeMap<String, PlayerJson>,
    key: &str,
) -> &'a BTreeMap<String, PlayerJson> {
    map.get(key)
        .and_then(PlayerJson::as_object)
        .unwrap_or_else(|| empty_json_map())
}

#[inline]
pub(super) fn json_map_to_amf(map: &BTreeMap<String, PlayerJson>) -> Value {
    if map.is_empty() {
        Value::empty_array()
    } else {
        Value::map(map.iter().map(|(k, v)| (k.clone(), player_json_to_amf3(v))))
    }
}

#[inline]
pub(super) fn nested_amf_ref(map: &BTreeMap<String, PlayerJson>, key: &str) -> Value {
    json_map_to_amf(nested_ref(map, key))
}

#[inline]
pub(super) fn with_sub_obj_mut<R>(
    profile: &mut PlayerProfile,
    key: &str,
    f: impl FnOnce(&mut BTreeMap<String, PlayerJson>) -> R,
) -> R {
    let entry = profile
        .event_state
        .entry(key.to_owned())
        .or_insert_with(PlayerJson::empty_object);
    if entry.as_object().is_none() {
        *entry = PlayerJson::empty_object();
    }
    f(entry.as_object_mut().expect("object"))
}

#[inline]
pub(super) fn get_sub_obj(profile: &PlayerProfile, key: &str) -> BTreeMap<String, PlayerJson> {
    profile
        .event_state
        .get(key)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default()
}

#[inline]
pub(super) fn set_sub_obj(
    profile: &mut PlayerProfile,
    key: &str,
    obj: BTreeMap<String, PlayerJson>,
) {
    profile
        .event_state
        .insert(key.to_owned(), PlayerJson::Object(obj));
}

#[inline]
pub(super) fn obj_u64(map: &BTreeMap<String, PlayerJson>, key: &str, default: u64) -> u64 {
    map.get(key).and_then(PlayerJson::as_u64).unwrap_or(default)
}

#[inline]
pub(super) fn obj_bool(map: &BTreeMap<String, PlayerJson>, key: &str, default: bool) -> bool {
    map.get(key)
        .and_then(PlayerJson::as_bool)
        .unwrap_or(default)
}

#[inline]
pub(super) fn obj_nested(
    map: &BTreeMap<String, PlayerJson>,
    key: &str,
) -> BTreeMap<String, PlayerJson> {
    map.get(key)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default()
}

#[inline]
pub(super) fn json_u32_array_to_amf(v: Option<&PlayerJson>) -> Value {
    v.and_then(PlayerJson::as_array)
        .map(|arr| {
            Value::dense_array(
                arr.iter()
                    .filter_map(|x| x.as_u64().map(|n| Value::Int(n as i32)))
                    .collect(),
            )
        })
        .unwrap_or_else(Value::empty_array)
}

pub(super) fn triplets_to_amf3(triplets: &[Triplet]) -> Value {
    Value::dense_array(
        triplets
            .iter()
            .map(|&(pt, tid, qty)| {
                Value::dense_array(vec![
                    Value::Int(pt as i32),
                    Value::Int(tid as i32),
                    u64_to_amf3(qty),
                ])
            })
            .collect(),
    )
}

fn add_pass_score(profile: &mut PlayerProfile, state_key: &str, add_score: u64) {
    with_sub_obj_mut(profile, state_key, |m| {
        m.insert(
            "score".into(),
            PlayerJson::from(obj_u64(m, "score", 0).saturating_add(add_score)),
        );
    });
}

fn add_sub_currency(profile: &mut PlayerProfile, state_key: &str, field: &str, add_val: u64) {
    with_sub_obj_mut(profile, state_key, |m| {
        m.insert(
            field.into(),
            PlayerJson::from(obj_u64(m, field, 0).saturating_add(add_val)),
        );
    });
}

pub(super) fn add_eight_years_currency(profile: &mut PlayerProfile, field: &str, add_val: u64) {
    let default_base = match field {
        "edict_score" => 200,
        "year_score" => 100,
        "dinner_score" => 50,
        "lucky_ticket" => 5,
        "wheel_ticket" => 2,
        _ => 0,
    };
    with_sub_obj_mut(profile, "eight_years", |m| {
        m.insert(
            field.into(),
            PlayerJson::from(obj_u64(m, field, default_base).saturating_add(add_val)),
        );
    });
}

pub(crate) fn grant_triplets(
    profile: &mut PlayerProfile,
    triplets: &[Triplet],
    now_ts: u64,
) -> Result<(BagDelta, Vec<u64>), PlayerError> {
    let mut delta = BagDelta::new();
    let mut hids = Vec::new();
    for &(pt, tid, qty) in triplets {
        if qty == 0 {
            continue;
        }
        let mut grant = |ct: CurrencyType| {
            let _ = profile.grant_currency(ct, qty, now_ts);
        };
        match pt {
            1 => grant(CurrencyType::Copper),
            2 => grant(CurrencyType::Gold),
            3 => grant(CurrencyType::Execution),
            4 if tid >= 10_000 => {
                if let Ok((_, bt)) = classify_template_id(tid) {
                    let cur_len = profile.inventory.bags.get(&bt).map_or(0, BTreeMap::len) as u32;
                    let cur_max = profile
                        .inventory
                        .grid_max_num
                        .get(&bt)
                        .copied()
                        .unwrap_or_else(|| bt.default_max_grids());
                    if cur_len + 2 >= cur_max {
                        profile.inventory.grid_max_num.insert(bt, cur_max + 20);
                    }
                }
                delta.merge(
                    profile
                        .add_item_with_delta(tid, qty.min(u64::from(u32::MAX)) as u32, now_ts)?
                        .1,
                );
            }
            4 if (101..=999).contains(&tid) => {
                for _ in 0..qty.min(10) {
                    if !gserver_data::is_protagonist_htid(tid) {
                        if (profile.heroes.len() as u32) >= profile.max_hero_capacity() {
                            profile.hero_bag_buy_times =
                                profile.hero_bag_buy_times.saturating_add(2);
                        }
                        hids.push(profile.summon_hero(tid, 1)?);
                    }
                }
            }
            4 => {}
            5 | 100 => {
                if tid > 0 && !gserver_data::is_protagonist_htid(tid) {
                    for _ in 0..qty.min(10) {
                        if (profile.heroes.len() as u32) >= profile.max_hero_capacity() {
                            profile.hero_bag_buy_times =
                                profile.hero_bag_buy_times.saturating_add(2);
                        }
                        hids.push(profile.summon_hero(tid, 1)?);
                    }
                }
            }
            6 => grant(CurrencyType::Energy),
            7 => grant(CurrencyType::Fame),
            8 => grant(CurrencyType::GoldBind),
            9 => {
                grant(CurrencyType::Prestige);
                grant(CurrencyType::ArenaCoin);
            }
            10 | 15 => grant(CurrencyType::HeroSoul),
            11 | 17 => grant(CurrencyType::TowerCoin),
            12 => {
                grant(CurrencyType::ClanContri);
                grant(CurrencyType::GuildPoint);
            }
            13 => grant(CurrencyType::BossCoin),
            14 | 23 => {
                grant(CurrencyType::AwakeArmCoin);
                grant(CurrencyType::JewelNum);
            }
            16 => grant(CurrencyType::RebelCoin),
            18 => grant(CurrencyType::PetCoin),
            19 => grant(CurrencyType::WorldCoin),
            20 => grant(CurrencyType::LordwarCoin),
            21 => grant(CurrencyType::GodarmCoin),
            22 => grant(CurrencyType::GodanimalCoin),
            73 => add_pass_score(profile, "act_weekly", qty),
            74 => add_pass_score(profile, "act_monthly", qty),
            87 => grant(CurrencyType::VoucherCoin),
            89 => add_sub_currency(profile, "act_hunshi_xilian", "total_score", qty),
            90 => add_pass_score(profile, "act_beauty", qty),
            91 => add_sub_currency(profile, "act_secret_edict", "score", qty),
            92 => add_sub_currency(profile, "act_secret_edict", "ticket", qty),
            93 => add_sub_currency(profile, "act_secret_edict", "token", qty),
            94 => add_eight_years_currency(profile, "edict_score", qty),
            95 => add_eight_years_currency(profile, "lucky_ticket", qty),
            96 => add_eight_years_currency(profile, "year_score", qty),
            97 => add_eight_years_currency(profile, "wheel_ticket", qty),
            99 => grant(CurrencyType::TimeMachineVoucherCoin),
            101 => add_sub_currency(profile, "act_counsellor_xilian", "total_score", qty),
            102 => add_sub_currency(profile, "act_nine_years", "edict_score", qty),
            103 => add_sub_currency(profile, "act_nine_years", "lucky_ticket", qty),
            104 => add_sub_currency(profile, "act_nine_years", "lucky_item", qty),
            105 => add_sub_currency(profile, "battle_pass", "pass_score", qty),
            _ => grant(CurrencyType::Gold),
        }
    }
    Ok((delta, hids))
}

pub(super) fn mutate_grant<R>(
    ctx: &mut RpcCtx<'_>,
    f: impl FnOnce(&mut PlayerProfile) -> Result<(BagDelta, Vec<u64>, R), PlayerError>,
    make_ret: impl FnOnce(&PlayerProfile, R) -> Value,
) -> RpcResult {
    match ctx.store.mutate_player(ctx.uid, ctx.now_ts, f) {
        Ok((delta, hids, out)) => ctx.finish_sync(
            Some(&delta),
            &hids,
            true,
            Vec::new(),
            Vec::new(),
            false,
            |u| make_ret(u, out),
        ),
        Err(e) => rpc_err(map_player_err(e)),
    }
}

pub(super) fn mutate_voucher(
    ctx: &mut RpcCtx<'_>,
    tickets: &[u32],
    vip_exp: u64,
    f: impl FnOnce(&mut PlayerProfile) -> Result<(BagDelta, Vec<u64>, S2cEnvelope), PlayerError>,
) -> RpcResult {
    let now_ts = ctx.now_ts;
    let (delta, hids, mod_push) = match ctx.store.mutate_player(ctx.uid, now_ts, |p| {
        let mut d = try_consume_any_voucher_ticket(p, tickets, now_ts)?;
        record_full_recharge_with_festivals(p, vip_exp, now_ts);
        let (d_inner, hids, push) = f(p)?;
        d.merge(d_inner);
        Ok((d, hids, push))
    }) {
        Ok(res) => res,
        Err(e) => return rpc_err(map_player_err(e)),
    };
    resync_gameplay_with_store(ctx.store, ctx.gameplay, ctx.data_store, ctx.uid);
    let updated = ctx.store.get_player(ctx.uid).expect("exists");
    let pid = updated.pid.clone();
    let mut pushes = Vec::new();
    if let Some(hp) = build_new_heroes_env(updated, &hids, ctx.is_tm, ctx.now_i64) {
        pushes.push(hp);
    }
    if let Some(bp) = build_bag_delta_env(&delta, ctx.is_tm, ctx.now_i64) {
        pushes.push(bp);
    }
    pushes.push(build_user_update_env(updated, ctx.is_tm, ctx.now_i64));
    pushes.push(mod_push);
    Some(Ok(PlayerRpcSuccess {
        ret: Value::String("ok".into()),
        caller_pushes: pushes,
        peer_pushes: Vec::new(),
        refresh_roles_pid: Some(pid),
    }))
}

fn try_consume_any_voucher_ticket(
    profile: &mut PlayerProfile,
    ticket_tids: &[u32],
    now_ts: u64,
) -> Result<BagDelta, PlayerError> {
    let mut delta = BagDelta::new();
    for &tid in ticket_tids {
        if tid >= 10_000 && profile.inventory.count_by_template(tid) > 0 {
            let (_, d) = profile.remove_item_by_template_with_delta(tid, 1)?;
            delta.merge(d);
            return Ok(delta);
        }
    }
    if profile.currency(CurrencyType::VoucherCoin) >= 1 {
        profile.consume_currency(CurrencyType::VoucherCoin, 1, now_ts)?;
        return Ok(delta);
    }
    Err(PlayerError::InsufficientCurrency {
        currency: CurrencyType::VoucherCoin.vnsg2_key(),
        available: 0,
        required: 1,
    })
}

pub(super) fn record_full_recharge_with_festivals(
    profile: &mut PlayerProfile,
    gold_equiv: u64,
    now_ts: u64,
) {
    profile.record_recharge_nb(gold_equiv, now_ts);
    unlock_week_gift_by_rmb(profile, (gold_equiv / 10).max(1), now_ts);

    let mut wf = get_sub_obj(profile, "week_fund");
    let mut va_open = obj_nested(&wf, "va_open_time");
    for (idx_k, req_nb) in [("1", 300u64), ("2", 980), ("3", 3_280)] {
        if gold_equiv >= req_nb && obj_u64(&va_open, idx_k, 0) == 0 {
            va_open.insert(idx_k.into(), PlayerJson::from(now_ts));
        }
    }
    wf.insert("va_open_time".into(), PlayerJson::Object(va_open));
    set_sub_obj(profile, "week_fund", wf);

    let mut rf = get_sub_obj(profile, "recharge_fund");
    let mut va_buy = obj_nested(&rf, "va_buy");
    for (idx_k, req_nb) in [("1", 300u64), ("2", 980), ("3", 3_280)] {
        if gold_equiv >= req_nb && obj_u64(&va_buy, idx_k, 0) == 0 {
            va_buy.insert(idx_k.into(), PlayerJson::from(1u32));
        }
    }
    rf.insert("va_buy".into(), PlayerJson::Object(va_buy));
    set_sub_obj(profile, "recharge_fund", rf);

    refresh_month_fund_recharge_state(profile, gold_equiv, now_ts);

    let day_bucket = now_ts / 86_400;
    let mut sign = get_sub_obj(profile, "sign");
    let prev_today = if obj_u64(&sign, "recharge_day_bucket", u64::MAX) == day_bucket {
        obj_u64(&sign, "today_recharge_nb", 0)
    } else {
        sign.remove("va_recharge_sign");
        0
    };
    sign.insert("recharge_day_bucket".into(), PlayerJson::from(day_bucket));
    sign.insert(
        "today_recharge_nb".into(),
        PlayerJson::from(prev_today.saturating_add(gold_equiv)),
    );
    set_sub_obj(profile, "sign", sign);

    let rmb_tier = gold_equiv / 10;
    if SINGLE_RECHARGE_TIERS.contains(&rmb_tier) {
        let mut single = get_sub_obj(profile, "act_single_recharge");
        let tk = rmb_tier.to_string();
        let mut sub = obj_nested(&single, &tk);
        sub.insert(
            "max_num".into(),
            PlayerJson::from(obj_u64(&sub, "max_num", 0).saturating_add(1)),
        );
        single.insert(tk, PlayerJson::Object(sub));
        set_sub_obj(profile, "act_single_recharge", single);
    }

    let mut jbp = get_sub_obj(profile, "ju_bao_pen");
    let next_jbp_rmb = obj_u64(&jbp, "gold_num", 0).saturating_add(rmb_tier.max(1));
    let mut jbp_time = obj_nested(&jbp, "va_time");
    for (idx_k, req_rmb) in [("1", 30u64), ("2", 98), ("3", 328)] {
        if next_jbp_rmb >= req_rmb && obj_u64(&jbp_time, idx_k, 0) == 0 {
            jbp_time.insert(idx_k.into(), PlayerJson::from(now_ts));
        }
    }
    jbp.insert("gold_num".into(), PlayerJson::from(next_jbp_rmb));
    jbp.insert("va_time".into(), PlayerJson::Object(jbp_time));
    set_sub_obj(profile, "ju_bao_pen", jbp);

    let mut syf = get_sub_obj(profile, "six_year_fund");
    let mut syf_rech = obj_nested(&syf, "recharge");
    for (idx_k, req_nb) in [
        ("1", 300u64),
        ("2", 680),
        ("3", 1_280),
        ("4", 3_280),
        ("5", 6_480),
    ] {
        if gold_equiv >= req_nb && obj_u64(&syf_rech, idx_k, 0) == 0 {
            syf_rech.insert(idx_k.into(), PlayerJson::from(now_ts));
        }
    }
    syf.insert("recharge".into(), PlayerJson::Object(syf_rech));
    set_sub_obj(profile, "six_year_fund", syf);
}

// ============================================================================
// Module State Builders & Mutators
// ============================================================================

pub(super) struct NormalizedDailyState {
    day_bucket: u64,
    week_bucket: u64,
    month_bucket: u64,
    daily_bought: BTreeMap<String, PlayerJson>,
    weekly_bought: BTreeMap<String, PlayerJson>,
    monthly_bought: BTreeMap<String, PlayerJson>,
    prebuy_until_day: u64,
    day_rec_num: u64,
    day_counted_bucket: u64,
    pub(super) redeem: BTreeMap<String, PlayerJson>,
    pub(super) recharge_sum: u64,
    pub(super) point_claimed: BTreeMap<String, PlayerJson>,
}

impl NormalizedDailyState {
    pub(super) fn load(profile: &PlayerProfile, now_ts: u64) -> Self {
        let (day_bucket, week_bucket, month_bucket) = (
            now_ts / 86_400,
            now_ts / (7 * 86_400),
            now_ts / (30 * 86_400),
        );
        let raw = sub_obj_ref(profile, "daily_discount");
        let same_day = obj_u64(raw, "day_bucket", u64::MAX) == day_bucket;
        let same_week = obj_u64(raw, "week_bucket", u64::MAX) == week_bucket;
        let same_month = obj_u64(raw, "month_bucket", u64::MAX) == month_bucket;
        Self {
            day_bucket,
            week_bucket,
            month_bucket,
            daily_bought: if same_day {
                obj_nested(raw, "daily_bought")
            } else {
                BTreeMap::new()
            },
            weekly_bought: if same_week {
                obj_nested(raw, "weekly_bought")
            } else {
                BTreeMap::new()
            },
            monthly_bought: if same_month {
                obj_nested(raw, "monthly_bought")
            } else {
                BTreeMap::new()
            },
            prebuy_until_day: obj_u64(raw, "prebuy_until_day", 0),
            day_rec_num: obj_u64(raw, "day_rec_num", 0),
            day_counted_bucket: obj_u64(raw, "day_counted_bucket", 0),
            redeem: if same_month {
                obj_nested(raw, "redeem")
            } else {
                BTreeMap::new()
            },
            recharge_sum: if same_month {
                obj_u64(raw, "recharge_sum", 0)
            } else {
                0
            },
            point_claimed: if same_month {
                obj_nested(raw, "point_claimed")
            } else {
                BTreeMap::new()
            },
        }
    }

    pub(super) fn is_prebuy_active(&self) -> bool {
        self.prebuy_until_day > 0 && self.day_bucket <= self.prebuy_until_day
    }

    pub(super) fn is_bought(&self, id: u32) -> bool {
        let k = id.to_string();
        match id {
            1..=4 => obj_u64(&self.daily_bought, &k, 0) > 0,
            5 => self.is_prebuy_active(),
            6..=8 => obj_u64(&self.weekly_bought, &k, 0) > 0,
            9..=12 => obj_u64(&self.monthly_bought, &k, 0) > 0,
            _ => false,
        }
    }

    pub(super) fn mark_bought(&mut self, id: u32) {
        let k = id.to_string();
        match id {
            1..=4 => {
                self.daily_bought.insert(k, PlayerJson::from(1u32));
            }
            5 => self.prebuy_until_day = self.day_bucket + 7,
            6..=8 => {
                self.weekly_bought.insert(k, PlayerJson::from(1u32));
            }
            9..=12 => {
                self.monthly_bought.insert(k, PlayerJson::from(1u32));
            }
            _ => {}
        }
    }

    pub(super) fn maybe_bump_day_rec_num(&mut self, force_on_onekey: bool) {
        if ((1..=4).all(|id| self.is_bought(id)) || force_on_onekey)
            && self.day_counted_bucket != self.day_bucket
        {
            self.day_rec_num = self.day_rec_num.saturating_add(1);
            self.day_counted_bucket = self.day_bucket;
        }
    }

    pub(super) fn can_rec_map(&self) -> Vec<(String, Value)> {
        let mut out = Vec::new();
        if !self.is_bought(1) {
            out.push(("1".into(), Value::Int(1)));
        }
        if self.is_prebuy_active() {
            for id in 2..=4u32 {
                if !self.is_bought(id) {
                    out.push((id.to_string(), Value::Int(1)));
                }
            }
        }
        out
    }

    pub(super) fn save(self, profile: &mut PlayerProfile) {
        set_sub_obj(
            profile,
            "daily_discount",
            BTreeMap::from([
                ("day_bucket".into(), PlayerJson::from(self.day_bucket)),
                ("week_bucket".into(), PlayerJson::from(self.week_bucket)),
                ("month_bucket".into(), PlayerJson::from(self.month_bucket)),
                ("daily_bought".into(), PlayerJson::Object(self.daily_bought)),
                (
                    "weekly_bought".into(),
                    PlayerJson::Object(self.weekly_bought),
                ),
                (
                    "monthly_bought".into(),
                    PlayerJson::Object(self.monthly_bought),
                ),
                (
                    "prebuy_until_day".into(),
                    PlayerJson::from(self.prebuy_until_day),
                ),
                ("day_rec_num".into(), PlayerJson::from(self.day_rec_num)),
                (
                    "day_counted_bucket".into(),
                    PlayerJson::from(self.day_counted_bucket),
                ),
                ("redeem".into(), PlayerJson::Object(self.redeem)),
                ("recharge_sum".into(), PlayerJson::from(self.recharge_sum)),
                (
                    "point_claimed".into(),
                    PlayerJson::Object(self.point_claimed),
                ),
            ]),
        );
    }

    pub(super) fn to_get_info_value(&self) -> Value {
        let prod: Vec<(String, Value)> = (1..=12u32)
            .filter(|&id| id != 5 && self.is_bought(id))
            .map(|id| (id.to_string(), Value::Int(1)))
            .collect();
        let can_rec = self.can_rec_map();
        let redeem: Vec<(String, Value)> = self
            .redeem
            .iter()
            .filter_map(|(k, v)| v.as_u64().map(|n| (k.clone(), Value::Int(n as i32))))
            .collect();
        let pt_entries: Vec<(String, Value)> = ACT_DAILY_POINT_ROWS
            .iter()
            .map(|&(mid, req_pt, _)| {
                let k = mid.to_string();
                let st = if obj_u64(&self.point_claimed, &k, 0) == 3 {
                    3
                } else if self.recharge_sum >= req_pt {
                    2
                } else {
                    1
                };
                (k, Value::Int(st))
            })
            .collect();
        let map_or_empty = |v: Vec<(String, Value)>| {
            if v.is_empty() {
                Value::empty_array()
            } else {
                Value::map(v)
            }
        };
        vmap!(
            "productBuy" => map_or_empty(prod),
            "canRecDayPreBuy" => map_or_empty(can_rec),
            "redeem" => map_or_empty(redeem),
            "canDayPreBuy" => !self.is_prebuy_active(),
            "dayRecNum" => self.day_rec_num as i32,
            "dayPreBuyTomorrow" => false,
            "rechargeSum" => self.recharge_sum,
            "rechargePointRec" => Value::map(pt_entries),
        )
    }
}

pub(super) fn is_card_pass_recharged(profile: &PlayerProfile, state_key: &str) -> bool {
    obj_u64(sub_obj_ref(profile, state_key), "recharge", 0) == 1
}

pub(super) fn build_quarter_info_value(profile: &PlayerProfile, now_ts: u64) -> Value {
    let day_bucket = now_ts / 86_400;
    let q = sub_obj_ref(profile, "act_quarter");
    let (buy_time, end_time) = (obj_u64(q, "buy_time", 0), obj_u64(q, "end_time", 0));
    let is_active = end_time > now_ts;
    let (weekly_active, monthly_active) = (
        is_card_pass_recharged(profile, "act_weekly"),
        is_card_pass_recharged(profile, "act_monthly"),
    );
    let rec_map = if obj_u64(q, "rec_day_bucket", u64::MAX) == day_bucket {
        nested_ref(q, "reward_rec")
    } else {
        empty_json_map()
    };
    let mut status_entries = Vec::with_capacity(4);
    let mut rec_entries = Vec::new();
    for idx in 1..=4u32 {
        let k = idx.to_string();
        let unlocked = match idx {
            1 => is_active,
            2 => is_active && weekly_active && monthly_active,
            3 => is_active && monthly_active,
            _ => is_active && weekly_active,
        };
        let claimed = obj_bool(rec_map, &k, false);
        if claimed {
            rec_entries.push((k.clone(), Value::Int(1)));
        }
        status_entries.push((
            k,
            Value::Int(if !unlocked {
                2
            } else if claimed {
                1
            } else {
                3
            }),
        ));
    }
    let rec_val = if rec_entries.is_empty() {
        Value::empty_array()
    } else {
        Value::map(rec_entries)
    };
    vmap!(
        "buyTime" => buy_time,
        "endTime" => end_time,
        "activeTime" => buy_time,
        "isActive" => is_active,
        "tag" => 1,
        "canWeekRec" => is_active && weekly_active,
        "canMonthRec" => is_active && monthly_active,
        "rewardStatus" => Value::map(status_entries),
        "rewardRec" => rec_val,
    )
}

pub(super) fn is_week_gift_state_ready(profile: &PlayerProfile, now_ts: u64) -> bool {
    let Some(wg) = profile
        .event_state
        .get("act_week_gift")
        .and_then(PlayerJson::as_object)
    else {
        return false;
    };
    let fallback_lv = u64::from(profile.level.max(1));
    for (tab, bkey, lkey, gkey, bucket) in [
        (1u8, "day_bucket", "day_level", "day_gift", now_ts / 86_400),
        (
            2u8,
            "week_bucket",
            "week_level",
            "week_gift",
            now_ts / (7 * 86_400),
        ),
    ] {
        if obj_u64(wg, bkey, u64::MAX) != bucket {
            return false;
        }
        let Some(gm) = wg.get(gkey).and_then(PlayerJson::as_object) else {
            return false;
        };
        let lv = obj_u64(wg, lkey, fallback_lv) as u32;
        for r in ACT_WEEK_GIFT_ROWS.iter().filter(|r| {
            r.tabs == tab && r.kind == 1 && r.gold_cost == 0 && (r.min_lv..=r.max_lv).contains(&lv)
        }) {
            if !gm.contains_key(&r.id.to_string()) {
                return false;
            }
        }
    }
    true
}

pub(super) fn ensure_week_gift_state(
    profile: &mut PlayerProfile,
    now_ts: u64,
) -> BTreeMap<String, PlayerJson> {
    let lv = profile.level.max(1);
    with_sub_obj_mut(profile, "act_week_gift", |wg| {
        for (tab, bkey, lkey, gkey, bucket) in [
            (1u8, "day_bucket", "day_level", "day_gift", now_ts / 86_400),
            (
                2u8,
                "week_bucket",
                "week_level",
                "week_gift",
                now_ts / (7 * 86_400),
            ),
        ] {
            if obj_u64(wg, bkey, u64::MAX) != bucket {
                wg.insert(bkey.into(), PlayerJson::from(bucket));
                wg.insert(lkey.into(), PlayerJson::from(lv));
                let mut gm = BTreeMap::new();
                for r in ACT_WEEK_GIFT_ROWS.iter().filter(|r| {
                    r.tabs == tab
                        && r.kind == 1
                        && r.gold_cost == 0
                        && (r.min_lv..=r.max_lv).contains(&lv)
                }) {
                    gm.insert(
                        r.id.to_string(),
                        PlayerJson::Object(BTreeMap::from([
                            ("received_num".into(), PlayerJson::from(0u32)),
                            ("total".into(), PlayerJson::from(1u32)),
                        ])),
                    );
                }
                wg.insert(gkey.into(), PlayerJson::Object(gm));
            } else {
                let eff_lv = obj_u64(wg, lkey, u64::from(lv)) as u32;
                let entry = wg
                    .entry(gkey.into())
                    .or_insert_with(PlayerJson::empty_object);
                if entry.as_object().is_none() {
                    *entry = PlayerJson::empty_object();
                }
                let gm = entry.as_object_mut().expect("object");
                for r in ACT_WEEK_GIFT_ROWS.iter().filter(|r| {
                    r.tabs == tab
                        && r.kind == 1
                        && r.gold_cost == 0
                        && (r.min_lv..=r.max_lv).contains(&eff_lv)
                }) {
                    gm.entry(r.id.to_string()).or_insert_with(|| {
                        PlayerJson::Object(BTreeMap::from([
                            ("received_num".into(), PlayerJson::from(0u32)),
                            ("total".into(), PlayerJson::from(1u32)),
                        ]))
                    });
                }
            }
        }
        wg.clone()
    })
}

fn unlock_week_gift_by_rmb(profile: &mut PlayerProfile, rmb: u64, now_ts: u64) {
    let mut wg = ensure_week_gift_state(profile, now_ts);
    let def_lv = u64::from(profile.level.max(1));
    for (tab, lkey, gkey) in [
        (1u8, "day_level", "day_gift"),
        (2u8, "week_level", "week_gift"),
    ] {
        let lv = obj_u64(&wg, lkey, def_lv) as u32;
        let mut gm = obj_nested(&wg, gkey);
        for r in ACT_WEEK_GIFT_ROWS.iter().filter(|r| {
            r.tabs == tab
                && r.kind == 2
                && (r.min_lv..=r.max_lv).contains(&lv)
                && rmb >= r.recharge_rmb
        }) {
            let k = r.id.to_string();
            let mut cell = obj_nested(&gm, &k);
            let (rec, tot) = (
                obj_u64(&cell, "received_num", 0),
                obj_u64(&cell, "total", 0),
            );
            if tot < u64::from(r.buy_times) {
                cell.insert("received_num".into(), PlayerJson::from(rec));
                cell.insert("total".into(), PlayerJson::from(tot + 1));
                gm.insert(k, PlayerJson::Object(cell));
            }
        }
        wg.insert(gkey.into(), PlayerJson::Object(gm));
    }
    set_sub_obj(profile, "act_week_gift", wg);
}

pub(super) fn build_week_gift_info_value(
    wg: &BTreeMap<String, PlayerJson>,
    fallback_lv: u32,
) -> Value {
    let day_lv = obj_u64(wg, "day_level", u64::from(fallback_lv)) as i32;
    let week_lv = obj_u64(wg, "week_level", u64::from(fallback_lv)) as i32;
    let dg = nested_amf_ref(wg, "day_gift");
    let wgm = nested_amf_ref(wg, "week_gift");
    vmap!("day_level" => day_lv, "week_level" => week_lv, "day_gift" => dg.clone(), "week_gift" => wgm.clone(), "1" => dg, "2" => wgm)
}

fn has_active_month_card_slot(profile: &PlayerProfile, slot: u32, now_ts: u64) -> bool {
    let mc = sub_obj_ref(profile, "month_cards");
    let card = match slot {
        1 => nested_ref(mc, "1"),
        2 => nested_ref(mc, "2"),
        _ => nested_ref(mc, &slot.to_string()),
    };
    obj_u64(card, "end_time", 0) > now_ts
}

pub(super) fn refresh_month_fund_recharge_state(
    profile: &mut PlayerProfile,
    gold_equiv: u64,
    now_ts: u64,
) {
    let mut mf = get_sub_obj(profile, "month_fund");
    let mut va_rt = obj_nested(&mf, "va_recharge_time");
    for (slot, req_nb) in [(1u32, 60u64), (2u32, 600u64)] {
        let k = slot.to_string();
        let cur = obj_u64(&va_rt, &k, 0);
        if cur == 3 {
            continue;
        }
        let card_bought = has_active_month_card_slot(profile, slot, now_ts);
        let rech_met = gold_equiv >= req_nb || profile.gold_recharge_accum_all >= req_nb;
        let next = match (card_bought, rech_met) {
            (true, true) => 3,
            (true, false) => 2,
            (false, true) => 1,
            (false, false) => cur,
        };
        if next > 0 {
            va_rt.insert(k, PlayerJson::from(next));
        }
    }
    mf.insert("va_recharge_time".into(), PlayerJson::Object(va_rt));
    set_sub_obj(profile, "month_fund", mf);
}

pub(super) fn build_month_card_info_value(profile: &PlayerProfile, now_ts: u64) -> Value {
    let mc = sub_obj_ref(profile, "month_cards");
    let entries: Vec<(String, Value)> = [(1u32, "1"), (2u32, "2")]
        .into_iter()
        .filter_map(|(slot, slot_k)| {
            let card = mc.get(slot_k).and_then(PlayerJson::as_object)?;
            let end_time = obj_u64(card, "end_time", 0);
            (end_time > now_ts).then(|| {
                let card_id = obj_u64(card, "card_id", u64::from(slot)) as i32;
                let receive_time = obj_u64(card, "receive_time", 0);
                (card_id.to_string(), vmap!("card_id" => card_id, "end_time" => end_time, "receive_time" => receive_time))
            })
        })
        .collect();
    if entries.is_empty() {
        Value::empty_array()
    } else {
        Value::map(entries)
    }
}

const SINGLE_RECHARGE_TIERS: &[u64] = &[
    6, 8, 20, 30, 40, 68, 80, 98, 128, 168, 198, 200, 328, 400, 600, 648, 998, 1998, 2000,
];

pub(super) fn build_single_recharge_value(profile: &PlayerProfile) -> Value {
    let single = sub_obj_ref(profile, "act_single_recharge");
    let mut entries = vec![("level".to_string(), Value::Int(profile.level.max(1) as i32))];
    let mut seen = std::collections::BTreeSet::new();
    for &req_rmb in SINGLE_RECHARGE_TIERS {
        let k = req_rmb.to_string();
        seen.insert(k.clone());
        let sub = nested_ref(single, &k);
        entries.push((
            k,
            vmap!(
                "max_num" => obj_u64(sub, "max_num", 0) as i32,
                "now_num" => obj_u64(sub, "now_num", 0) as i32,
            ),
        ));
    }
    for (k, v) in single {
        if !seen.contains(k) {
            if let Some(sub) = v.as_object() {
                entries.push((
                    k.clone(),
                    vmap!(
                        "max_num" => obj_u64(sub, "max_num", 0) as i32,
                        "now_num" => obj_u64(sub, "now_num", 0) as i32,
                    ),
                ));
            }
        }
    }
    Value::map(entries)
}

pub(super) fn build_sign_info_value(profile: &PlayerProfile, now_ts: u64) -> Value {
    let day_bucket = now_ts / 86_400;
    let sign = sub_obj_ref(profile, "sign");
    let sign_num = obj_u64(sign, "sign_num", 0) as i32;
    let last_sign_time = obj_u64(sign, "last_sign_time", 0);
    let vip_sign_time = obj_u64(sign, "vip_sign_time", 0);
    let same_vip_day = vip_sign_time > 0 && (vip_sign_time / 86_400) == day_bucket;
    let last_vip_multi = if same_vip_day || vip_sign_time == 0 {
        obj_u64(sign, "last_sign_vip_multi", 0) as i32
    } else {
        0
    };
    let rech_sign_num = obj_u64(sign, "recharge_sign_num", 0) as i32;
    let last_rech_sign_time = obj_u64(sign, "last_recharge_sign_time", 0);
    let same_rech_day = obj_u64(sign, "recharge_day_bucket", u64::MAX) == day_bucket;
    let today_nb = if same_rech_day {
        obj_u64(sign, "today_recharge_nb", 0)
    } else {
        0
    };
    let today_rmb = today_nb / 10;
    let prev_va_rs = if same_rech_day {
        nested_ref(sign, "va_recharge_sign")
    } else {
        empty_json_map()
    };
    let mut va_rs_map: BTreeMap<String, Value> = prev_va_rs
        .iter()
        .filter_map(|(k, v)| v.as_bool().map(|c| (k.clone(), Value::Bool(c))))
        .collect();
    for tier in [8u64, 40, 100] {
        let k = tier.to_string();
        if !va_rs_map.contains_key(&k) && today_nb >= tier {
            va_rs_map.insert(k, Value::Bool(false));
        }
    }
    let va_rs_val = if va_rs_map.is_empty() {
        Value::empty_array()
    } else {
        Value::map(va_rs_map)
    };
    let lv = profile.level.max(1) as i32;
    vmap!(
        "uid" => profile.uid,
        "sign_num" => sign_num,
        "acc_num" => sign_num,
        "last_sign_time" => last_sign_time,
        "sign_time" => last_sign_time,
        "last_sign_vip_multi" => last_vip_multi,
        "vip_multi" => last_vip_multi,
        "level_sign" => lv,
        "level_recharge" => lv,
        "recharge_sign_num" => rech_sign_num,
        "last_recharge_sign_time" => last_rech_sign_time,
        "vip_sign_time" => vip_sign_time,
        "rechargeRmb" => today_rmb,
        "today_gold_all" => today_nb,
        "acc_got" => json_u32_array_to_amf(sign.get("acc_got")),
        "va_sign" => Value::empty_array(),
        "va_recharge_sign" => va_rs_val,
    )
}

pub(super) fn build_active_task_shop_shop_info(profile: &PlayerProfile) -> Value {
    let m = sub_obj_ref(profile, "active_task_shop");
    let ex_rounds = nested_ref(m, "exchange_shop");
    let round_entries: Vec<(String, Value)> = (1..=2u32)
        .map(|r| {
            let rk = r.to_string();
            let r_obj = nested_ref(ex_rounds, &rk);
            (rk, vmap!("use_coin" => obj_u64(r_obj, "use_coin", 0) as i32, "goods_list" => nested_amf_ref(r_obj, "goods_list")))
        })
        .collect();
    vmap!(
        "cur_round" => obj_u64(m, "cur_round", 1).max(1) as i32,
        "exchange_shop" => Value::map(round_entries),
        "active_shop" => nested_amf_ref(m, "active_shop"),
    )
}

pub(super) fn build_eight_years_info(profile: &PlayerProfile, now_ts: u64) -> Value {
    let m = sub_obj_ref(profile, "eight_years");
    let mut sign_info_map = obj_nested(m, "sign_info");
    for day in 1..=7u32 {
        let dk = day.to_string();
        let mut cell = obj_nested(&sign_info_map, &dk);
        cell.entry("sign".into()).or_insert(PlayerJson::from(false));
        cell.entry("rare".into()).or_insert(PlayerJson::from(false));
        sign_info_map.insert(dk, PlayerJson::Object(cell));
    }
    let mut edict_info_map = obj_nested(m, "edict_info");
    for pid in 1..=15u32 {
        let pk = pid.to_string();
        let mut cell = obj_nested(&edict_info_map, &pk);
        cell.entry("normal".into())
            .or_insert(PlayerJson::from(false));
        cell.entry("rare".into()).or_insert(PlayerJson::from(false));
        cell.entry("super".into())
            .or_insert(PlayerJson::from(false));
        edict_info_map.insert(pk, PlayerJson::Object(cell));
    }
    let mut gift_map = obj_nested(m, "gift_info");
    if obj_u64(m, "free_gift_day", u64::MAX) != now_ts / 86_400 {
        gift_map.insert("4".into(), PlayerJson::from(0u32));
    }
    for gid in 1..=12u32 {
        gift_map
            .entry(gid.to_string())
            .or_insert_with(|| PlayerJson::from(0u32));
    }
    let task_claimed = nested_ref(m, "task_claimed");
    let task_entries: Vec<(String, Value)> = (1..=15u32)
        .map(|tid| {
            let tk = tid.to_string();
            let st = if obj_bool(task_claimed, &tk, false) {
                3
            } else {
                1
            };
            (tk, vmap!("rate" => 0, "status" => st))
        })
        .collect();
    let dinner_score = obj_u64(m, "dinner_score", 50) as i32;
    vmap!(
        "act_day" => 1,
        "sign" => vmap!("act_day" => 1, "sign_info" => player_json_to_amf3(&PlayerJson::Object(sign_info_map))),
        "edict" => vmap!("edict_score" => obj_u64(m, "edict_score", 200) as i32, "edict_info" => player_json_to_amf3(&PlayerJson::Object(edict_info_map))),
        "lucky" => vmap!(
            "lucky_draw_times" => 1,
            "lucky_ticket" => obj_u64(m, "lucky_ticket", 5) as i32,
            "lucky_ticket_buy" => obj_u64(m, "lucky_ticket_buy", 0) as i32,
            "lucky_num" => obj_u64(m, "lucky_num", 3) as i32,
            "lucky_daily_reward" => obj_bool(m, "lucky_daily_reward", false),
        ),
        "lucky_reward" => vmap!("lucky_ticket_total" => obj_u64(m, "lucky_ticket_total", 5) as i32, "lucky_reward" => nested_amf_ref(m, "lucky_reward")),
        "year" => vmap!("year_score" => obj_u64(m, "year_score", 100) as i32, "year_exchange_info" => nested_amf_ref(m, "year_exchange_info")),
        "dinner" => vmap!("dinner_score" => dinner_score, "world_score" => 10_000 + dinner_score, "dinner_info" => nested_amf_ref(m, "dinner_info")),
        "wheel" => vmap!("wheel_ticket" => obj_u64(m, "wheel_ticket", 2) as i32, "wheel_num" => obj_u64(m, "wheel_num", 0) as i32, "wheel_reward" => nested_amf_ref(m, "wheel_reward")),
        "gift_info" => player_json_to_amf3(&PlayerJson::Object(gift_map)),
        "task_info" => Value::map(task_entries),
    )
}
