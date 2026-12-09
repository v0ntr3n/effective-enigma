//! Stateful `Hoạt động`, Welfare, Card Pass, Fund, Sign-In, Month Card, and Universal 1-Click
//! `[tm]pay.instantBuy` RPC handlers backed by durable `PlayerStore` WAL + atomic JSON persistence.

use std::collections::BTreeMap;

use gserver_data::GameDataStore;
use gserver_gameplay::engine::GameplayEngine;
use gserver_player::{
    classify_template_id, BagDelta, CurrencyType, JsonValue as PlayerJson, PlayerError,
    PlayerProfile, PlayerStore,
};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use crate::bridge::{dto_to_amf3, player_json_to_amf3, u64_to_amf3};
use crate::player_rpcs::{
    arg_val, build_bag_delta_env, build_new_heroes_env, build_user_update_env, map_player_err,
    parse_optional_nonneg_u32, parse_optional_positive_u32, parse_optional_positive_u64,
    resync_gameplay_with_store, rpc_err, rpc_ok, rpc_ok_str, val_as_i64_loose, vmap,
    PlayerRpcSuccess, RpcCtx, RpcResult,
};

type Triplet = (u32, u32, u64);

// ============================================================================
// Exact SQLite Database Tables (`activity.db`, `recharge_dianquan.db`,
// `recharge_current.db`, `timeMachine_recharge_current.db`, `activeTaskShop.db`,
// `activity_eightYears.db`)
// ============================================================================

fn tm_ploy_gift_rewards(id: u32) -> &'static [Triplet] {
    const ROWS: [&[Triplet]; 31] = [
        &[(4, 5_310_001, 400), (4, 5_201_020, 25), (4, 5_201_012, 10), (4, 5_201_013, 1), (4, 5_201_028, 1)],
        &[(4, 5_320_001, 400), (4, 5_201_021, 25), (4, 5_201_012, 40), (4, 5_201_013, 4), (4, 5_201_025, 2), (4, 5_201_027, 1)],
        &[(4, 5_330_001, 200), (4, 5_201_022, 20), (4, 5_201_012, 100), (4, 5_201_013, 10), (4, 5_201_025, 5), (4, 5_201_026, 1)],
        &[(4, 5_330_002, 200), (4, 5_201_023, 20), (4, 5_201_012, 100), (4, 5_201_013, 10), (4, 5_201_025, 5), (4, 5_201_026, 1)],
        &[(4, 5_330_003, 200), (4, 5_201_031, 20), (4, 5_201_012, 100), (4, 5_201_013, 10), (4, 5_201_025, 5), (4, 5_201_026, 1)],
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
        &[(4, 20_413, 1), (4, 10_015, 2_000), (4, 5_209_005, 2), (4, 5_209_001, 1)],
        &[(4, 20_413, 10), (4, 5_209_005, 10), (4, 5_201_027, 1)],
        &[(4, 28_929, 1), (4, 28_722, 1), (4, 28_604, 1), (4, 10_015, 5_000), (4, 5_209_005, 4), (4, 5_209_002, 1)],
        &[(4, 20_137, 1), (4, 10_015, 10_000), (4, 5_209_005, 6), (4, 5_209_003, 1)],
        &[(4, 20_137, 2), (4, 28_929, 1), (4, 28_722, 1), (4, 28_604, 1), (4, 10_015, 15_000), (4, 5_209_005, 20), (4, 5_209_004, 1)],
        &[(4, 20_137, 4), (4, 28_929, 3), (4, 28_722, 2), (4, 28_604, 2), (4, 10_015, 15_000), (4, 5_209_005, 25), (4, 5_201_026, 1)],
        &[(4, 5_330_004, 200), (4, 5_201_032, 20), (4, 5_201_012, 100), (4, 5_201_013, 10), (4, 5_201_025, 5), (4, 5_201_026, 1)],
        &[(4, 5_600_001, 250), (4, 5_201_033, 25), (4, 10_049, 700), (4, 5_201_012, 100), (4, 5_201_013, 10), (4, 5_201_025, 5), (4, 5_201_026, 1)],
        &[(4, 5_330_005, 200), (4, 5_201_034, 20), (4, 5_201_012, 100), (4, 5_201_013, 10), (4, 5_201_025, 5), (4, 5_201_026, 1)],
        &[(4, 5_600_002, 250), (4, 5_201_035, 25), (4, 10_049, 700), (4, 5_201_012, 100), (4, 5_201_013, 10), (4, 5_201_025, 5), (4, 5_201_026, 1)],
    ];
    id.checked_sub(1).and_then(|idx| ROWS.get(idx as usize)).copied().unwrap_or(&[])
}

struct ActDailyRow {
    id: u32,
    goldprice: u64,
    reward1: &'static [Triplet],
    reward2: &'static [Triplet],
}

const ACT_DAILY_ROWS: &[ActDailyRow] = &[
    ActDailyRow { id: 1, goldprice: 0, reward1: &[(2, 0, 20)], reward2: &[(4, 22_102, 1), (4, 22_202, 1)] },
    ActDailyRow { id: 2, goldprice: 10, reward1: &[(4, 14_374, 1)], reward2: &[(2, 0, 100), (1, 0, 500_000)] },
    ActDailyRow { id: 3, goldprice: 20, reward1: &[(4, 14_374, 1)], reward2: &[(2, 0, 150), (1, 0, 1_000_000)] },
    ActDailyRow { id: 4, goldprice: 60, reward1: &[(4, 14_374, 1)], reward2: &[(2, 0, 200), (4, 21_045, 1), (4, 28_629, 1)] },
    ActDailyRow { id: 5, goldprice: 600, reward1: &[], reward2: &[] },
    ActDailyRow { id: 6, goldprice: 240, reward1: &[(4, 14_374, 5)], reward2: &[(2, 0, 300), (4, 21_045, 5), (4, 28_629, 3)] },
    ActDailyRow { id: 7, goldprice: 600, reward1: &[(4, 14_374, 10)], reward2: &[(2, 0, 600), (4, 21_045, 10), (4, 28_629, 5)] },
    ActDailyRow { id: 8, goldprice: 880, reward1: &[(4, 14_374, 15)], reward2: &[(2, 0, 900), (4, 21_045, 15), (4, 28_629, 7)] },
    ActDailyRow { id: 9, goldprice: 5_800, reward1: &[(4, 14_374, 50)], reward2: &[(2, 0, 6_000), (4, 21_045, 50), (4, 28_629, 15), (4, 28_672, 30)] },
    ActDailyRow { id: 10, goldprice: 5_800, reward1: &[(4, 14_374, 50)], reward2: &[(2, 0, 6_000), (4, 21_045, 50), (4, 28_629, 15), (4, 21_046, 40)] },
    ActDailyRow { id: 11, goldprice: 5_800, reward1: &[(4, 14_374, 50)], reward2: &[(2, 0, 6_000), (4, 21_045, 50), (4, 28_629, 15), (4, 28_070, 40)] },
    ActDailyRow { id: 12, goldprice: 5_800, reward1: &[(4, 14_374, 50)], reward2: &[(2, 0, 6_000), (4, 21_045, 50), (4, 28_629, 15), (4, 28_660, 40)] },
];

const ACT_DAILY_SHOP_ROWS: &[(u32, u32, u32, u32, u32)] = &[
    (1, 27_941, 1, 100, 1), (2, 28_030, 1, 200, 1), (3, 28_604, 1, 300, 1),
    (4, 28_070, 10, 15, 8), (5, 28_672, 10, 20, 6), (6, 28_682, 1, 30, 4),
    (7, 28_680, 10, 15, 8), (8, 28_070, 10, 20, 8), (9, 28_672, 10, 25, 6),
    (10, 28_682, 1, 40, 4), (11, 28_680, 10, 20, 8), (12, 28_622, 1, 5, 10),
    (13, 28_623, 1, 3, 10), (14, 28_622, 1, 4, 5), (15, 28_623, 1, 2, 5),
];

const ACT_DAILY_POINT_ROWS: &[(u32, u64, u32)] = &[
    (1, 300, 21_079), (2, 3_500, 21_083), (3, 10_000, 21_080), (4, 20_000, 21_081), (5, 30_000, 21_082),
];

struct DailyRecharge2Row {
    id: u32,
    goldprice: u64,
    limit: u32,
    reward: &'static [Triplet],
}

const DAILY_RECHARGE2_ROWS: &[DailyRecharge2Row] = &[
    DailyRecharge2Row { id: 1, goldprice: 880, limit: 1, reward: &[(4, 19_135, 10_000), (4, 19_136, 5), (2, 0, 880)] },
    DailyRecharge2Row { id: 2, goldprice: 5_800, limit: 20, reward: &[(4, 19_136, 99), (4, 19_144, 20), (2, 0, 5_800)] },
    DailyRecharge2Row { id: 3, goldprice: 5_800, limit: 10, reward: &[(4, 19_144, 50), (4, 4_700_110, 300), (2, 0, 5_800)] },
    DailyRecharge2Row { id: 4, goldprice: 5_800, limit: 2, reward: &[(4, 19_135, 50_000), (2, 0, 5_800)] },
    DailyRecharge2Row { id: 5, goldprice: 880, limit: 5, reward: &[(4, 19_155, 30), (4, 19_136, 5), (2, 0, 880)] },
];

struct WeekGiftRow {
    id: u32,
    min_lv: u32,
    max_lv: u32,
    tabs: u8,
    kind: u8,
    gold_cost: u64,
    recharge_rmb: u64,
    buy_times: u32,
    reward: &'static [Triplet],
}

const ACT_WEEK_GIFT_ROWS: &[WeekGiftRow] = &[
    WeekGiftRow { id: 1, min_lv: 1, max_lv: 100, tabs: 1, kind: 1, gold_cost: 0, recharge_rmb: 0, buy_times: 1, reward: &[(4, 16_012, 2), (2, 0, 88), (4, 22_102, 4)] },
    WeekGiftRow { id: 2, min_lv: 1, max_lv: 100, tabs: 1, kind: 1, gold_cost: 128, recharge_rmb: 0, buy_times: 1, reward: &[(4, 28_002, 4), (4, 22_102, 3), (4, 22_202, 3), (4, 181_002, 15)] },
    WeekGiftRow { id: 3, min_lv: 1, max_lv: 100, tabs: 1, kind: 1, gold_cost: 358, recharge_rmb: 0, buy_times: 2, reward: &[(4, 16_012, 2), (4, 22_102, 4), (2, 0, 88)] },
    WeekGiftRow { id: 4, min_lv: 1, max_lv: 100, tabs: 1, kind: 2, gold_cost: 0, recharge_rmb: 6, buy_times: 4, reward: &[(4, 33_006, 1), (2, 0, 888), (4, 29_237, 1)] },
    WeekGiftRow { id: 5, min_lv: 1, max_lv: 100, tabs: 1, kind: 2, gold_cost: 0, recharge_rmb: 98, buy_times: 3, reward: &[(4, 28_002, 4), (4, 22_102, 3), (4, 22_202, 3), (4, 181_002, 15)] },
    WeekGiftRow { id: 6, min_lv: 1, max_lv: 100, tabs: 1, kind: 2, gold_cost: 0, recharge_rmb: 418, buy_times: 1, reward: &[(4, 114_003, 1), (4, 16_012, 8), (2, 0, 1_688)] },
    WeekGiftRow { id: 7, min_lv: 101, max_lv: 130, tabs: 1, kind: 1, gold_cost: 0, recharge_rmb: 0, buy_times: 1, reward: &[(4, 27_600, 40), (4, 10_010, 888), (2, 0, 288)] },
    WeekGiftRow { id: 8, min_lv: 101, max_lv: 130, tabs: 1, kind: 1, gold_cost: 128, recharge_rmb: 0, buy_times: 1, reward: &[(4, 28_002, 4), (4, 22_102, 3), (4, 22_202, 3), (4, 181_002, 15)] },
    WeekGiftRow { id: 9, min_lv: 101, max_lv: 130, tabs: 1, kind: 1, gold_cost: 358, recharge_rmb: 0, buy_times: 2, reward: &[(4, 27_403, 10), (4, 200_003, 10), (2, 0, 188)] },
    WeekGiftRow { id: 10, min_lv: 101, max_lv: 130, tabs: 1, kind: 2, gold_cost: 0, recharge_rmb: 6, buy_times: 4, reward: &[(4, 27_600, 60), (4, 10_010, 1_888), (2, 0, 588)] },
    WeekGiftRow { id: 11, min_lv: 101, max_lv: 130, tabs: 1, kind: 2, gold_cost: 0, recharge_rmb: 98, buy_times: 3, reward: &[(4, 28_006, 2), (4, 181_002, 10), (4, 10_012, 250)] },
    WeekGiftRow { id: 12, min_lv: 101, max_lv: 130, tabs: 1, kind: 2, gold_cost: 0, recharge_rmb: 418, buy_times: 1, reward: &[(4, 27_403, 60), (4, 32_002, 1), (4, 200_003, 50)] },
    WeekGiftRow { id: 13, min_lv: 131, max_lv: 999, tabs: 1, kind: 1, gold_cost: 0, recharge_rmb: 0, buy_times: 1, reward: &[(4, 28_002, 4), (4, 22_102, 3), (4, 22_202, 3), (4, 181_002, 15)] },
    WeekGiftRow { id: 14, min_lv: 131, max_lv: 999, tabs: 1, kind: 1, gold_cost: 128, recharge_rmb: 0, buy_times: 1, reward: &[(4, 200_003, 10), (4, 10_018, 10), (2, 0, 488)] },
    WeekGiftRow { id: 15, min_lv: 131, max_lv: 999, tabs: 1, kind: 1, gold_cost: 358, recharge_rmb: 0, buy_times: 2, reward: &[(4, 29_045, 4), (4, 22_102, 5), (2, 0, 288)] },
    WeekGiftRow { id: 16, min_lv: 131, max_lv: 999, tabs: 1, kind: 2, gold_cost: 0, recharge_rmb: 6, buy_times: 4, reward: &[(4, 27_507, 30), (4, 10_020, 150), (4, 10_018, 50)] },
    WeekGiftRow { id: 17, min_lv: 131, max_lv: 999, tabs: 1, kind: 2, gold_cost: 0, recharge_rmb: 98, buy_times: 3, reward: &[(4, 200_003, 50), (4, 10_018, 50), (2, 0, 1_288)] },
    WeekGiftRow { id: 18, min_lv: 131, max_lv: 999, tabs: 1, kind: 2, gold_cost: 0, recharge_rmb: 418, buy_times: 1, reward: &[(4, 29_040, 1), (4, 29_237, 1), (2, 0, 888)] },
    WeekGiftRow { id: 19, min_lv: 1, max_lv: 100, tabs: 2, kind: 1, gold_cost: 0, recharge_rmb: 0, buy_times: 1, reward: &[(4, 16_012, 2), (2, 0, 88), (4, 22_102, 4)] },
    WeekGiftRow { id: 20, min_lv: 1, max_lv: 100, tabs: 2, kind: 1, gold_cost: 1_288, recharge_rmb: 0, buy_times: 1, reward: &[(4, 28_002, 4), (4, 22_102, 3), (4, 22_202, 3), (4, 181_002, 15)] },
    WeekGiftRow { id: 21, min_lv: 1, max_lv: 100, tabs: 2, kind: 1, gold_cost: 3_588, recharge_rmb: 0, buy_times: 2, reward: &[(4, 16_012, 2), (4, 22_102, 4), (2, 0, 88)] },
    WeekGiftRow { id: 22, min_lv: 1, max_lv: 100, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 30, buy_times: 5, reward: &[(4, 33_006, 1), (2, 0, 888), (4, 29_237, 1)] },
    WeekGiftRow { id: 23, min_lv: 1, max_lv: 100, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 68, buy_times: 4, reward: &[(4, 28_002, 4), (4, 22_102, 3), (4, 22_202, 3), (4, 181_002, 15)] },
    WeekGiftRow { id: 24, min_lv: 1, max_lv: 100, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 168, buy_times: 3, reward: &[(4, 114_003, 1), (4, 16_012, 8), (2, 0, 1_688)] },
    WeekGiftRow { id: 25, min_lv: 1, max_lv: 100, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 268, buy_times: 2, reward: &[(4, 27_600, 40), (4, 10_010, 888), (2, 0, 288)] },
    WeekGiftRow { id: 26, min_lv: 1, max_lv: 100, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 648, buy_times: 1, reward: &[(4, 28_002, 4), (4, 22_102, 3), (4, 22_202, 3), (4, 181_002, 15)] },
    WeekGiftRow { id: 27, min_lv: 101, max_lv: 130, tabs: 2, kind: 1, gold_cost: 0, recharge_rmb: 0, buy_times: 1, reward: &[(4, 27_403, 10), (4, 200_003, 10), (2, 0, 188)] },
    WeekGiftRow { id: 28, min_lv: 101, max_lv: 130, tabs: 2, kind: 1, gold_cost: 1_288, recharge_rmb: 0, buy_times: 1, reward: &[(4, 27_600, 60), (4, 10_010, 1_888), (2, 0, 588)] },
    WeekGiftRow { id: 29, min_lv: 101, max_lv: 130, tabs: 2, kind: 1, gold_cost: 3_588, recharge_rmb: 0, buy_times: 2, reward: &[(4, 28_006, 2), (4, 181_002, 10), (4, 10_012, 250)] },
    WeekGiftRow { id: 30, min_lv: 101, max_lv: 130, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 30, buy_times: 5, reward: &[(4, 27_403, 60), (4, 32_002, 1), (4, 200_003, 50)] },
    WeekGiftRow { id: 31, min_lv: 101, max_lv: 130, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 68, buy_times: 4, reward: &[(4, 28_002, 4), (4, 22_102, 3), (4, 22_202, 3), (4, 181_002, 15)] },
    WeekGiftRow { id: 32, min_lv: 101, max_lv: 130, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 168, buy_times: 3, reward: &[(4, 200_003, 10), (4, 10_018, 10), (2, 0, 488)] },
    WeekGiftRow { id: 33, min_lv: 101, max_lv: 130, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 268, buy_times: 2, reward: &[(4, 29_045, 4), (4, 22_102, 5), (2, 0, 288)] },
    WeekGiftRow { id: 34, min_lv: 101, max_lv: 130, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 648, buy_times: 1, reward: &[(4, 27_507, 30), (4, 10_020, 150), (4, 10_018, 50)] },
    WeekGiftRow { id: 35, min_lv: 131, max_lv: 999, tabs: 2, kind: 1, gold_cost: 0, recharge_rmb: 0, buy_times: 1, reward: &[(4, 200_003, 50), (4, 10_018, 50), (2, 0, 1_288)] },
    WeekGiftRow { id: 36, min_lv: 131, max_lv: 999, tabs: 2, kind: 1, gold_cost: 1_288, recharge_rmb: 0, buy_times: 1, reward: &[(4, 29_040, 1), (4, 29_237, 1), (2, 0, 888)] },
    WeekGiftRow { id: 37, min_lv: 131, max_lv: 999, tabs: 2, kind: 1, gold_cost: 3_588, recharge_rmb: 0, buy_times: 2, reward: &[(4, 28_002, 4), (4, 22_102, 3), (4, 22_202, 3), (4, 181_002, 15)] },
    WeekGiftRow { id: 38, min_lv: 131, max_lv: 999, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 30, buy_times: 5, reward: &[(4, 29_045, 4), (4, 22_102, 5), (2, 0, 288)] },
    WeekGiftRow { id: 39, min_lv: 131, max_lv: 999, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 68, buy_times: 4, reward: &[(4, 28_002, 4), (4, 22_102, 3), (4, 22_202, 3), (4, 181_002, 15)] },
    WeekGiftRow { id: 40, min_lv: 131, max_lv: 999, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 168, buy_times: 3, reward: &[(4, 200_003, 50), (4, 10_018, 50), (2, 0, 1_288)] },
    WeekGiftRow { id: 41, min_lv: 131, max_lv: 999, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 268, buy_times: 2, reward: &[(4, 29_040, 1), (4, 29_237, 1), (2, 0, 888)] },
    WeekGiftRow { id: 42, min_lv: 131, max_lv: 999, tabs: 2, kind: 2, gold_cost: 0, recharge_rmb: 648, buy_times: 1, reward: &[(4, 29_035, 80), (4, 19_007, 200), (4, 19_008, 400)] },
];

const QUARTER_REWARDS: [&[Triplet]; 4] = [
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

const DIANQUAN_ROWS: &[(u32, u64, u32, u32)] = &[
    (1, 60, 2701, 2601), (2, 300, 2702, 2602), (3, 680, 2703, 2603), (4, 980, 2704, 2604),
    (5, 1_680, 2705, 2605), (6, 2_680, 2706, 2606), (7, 4_180, 2707, 2607), (8, 6_480, 2708, 2608),
    (9, 20_000, 2709, 2609), (10, 200_000, 2710, 2610),
];

const RECHARGE_CURRENT_ROWS: &[(u32, u64, &[Triplet])] = &[
    (1, 240, &[(4, 19_133, 1), (4, 19_135, 3_000), (2, 0, 240)]),
    (2, 1_500, &[(4, 19_133, 3), (4, 19_135, 15_000), (2, 0, 1_500)]),
    (3, 5_800, &[(4, 19_133, 3), (4, 19_136, 50), (2, 0, 5_800)]),
    (4, 58_000, &[(4, 19_133, 30), (4, 19_136, 500), (2, 0, 58_000)]),
];

const TM_RECHARGE_CURRENT_ROWS: &[(u32, u64, &[Triplet])] = &[
    (1, 240, &[(4, 19_133, 1), (4, 5_209_005, 2)]),
    (2, 600, &[(4, 19_133, 3), (4, 5_209_005, 3)]),
    (3, 2_500, &[(4, 19_133, 3), (4, 5_209_005, 10)]),
    (4, 25_000, &[(4, 19_133, 30), (4, 5_209_005, 100)]),
];

const ACTIVE_TASK_SHOP_WARES: &[(u32, u32, u32, u32, u32)] = &[
    (1, 19_903, 20, 10, 1), (2, 39_238, 10, 50, 1), (3, 19_144, 2, 10, 1),
    (4, 19_903, 30, 15, 1), (5, 39_238, 20, 100, 1), (6, 19_144, 4, 10, 1),
    (7, 4_700_110, 20, 80, 5), (8, 39_238, 40, 150, 1), (9, 19_144, 6, 10, 1),
    (10, 19_136, 5, 40, 2), (11, 39_238, 80, 200, 1), (12, 19_144, 8, 10, 1),
    (13, 19_136, 15, 120, 6), (14, 20_080, 80, 250, 1), (15, 19_144, 10, 10, 1),
];

type ActiveTaskShopGiftRow = (u32, Option<u64>, u64, u32, &'static [Triplet]);
const ACTIVE_TASK_SHOP_GIFTS: &[ActiveTaskShopGiftRow] = &[
    (1, Some(1_888), 0, 1, &[(4, 19_903, 30)]),
    (2, None, 240, 1, &[(4, 19_903, 45), (2, 0, 240)]),
    (3, None, 880, 2, &[(4, 19_903, 90), (2, 0, 880)]),
    (4, None, 1_500, 3, &[(4, 19_903, 120), (2, 0, 1_500)]),
    (5, None, 2_500, 5, &[(4, 19_903, 170), (2, 0, 2_500)]),
];

const EIGHT_YEARS_CHARGES: &[(u32, u64, &[Triplet])] = &[
    (1, 880, &[]),
    (2, 240, &[]),
    (3, 1_500, &[]),
    (4, 0, &[(95, 0, 1), (2, 0, 188)]),
    (5, 240, &[(2, 0, 240), (95, 0, 6), (4, 20_911, 1)]),
    (6, 880, &[(2, 0, 880), (95, 0, 19), (4, 20_344, 1), (4, 19_129, 2), (4, 20_911, 3)]),
    (7, 1_500, &[(2, 0, 1_500), (95, 0, 33), (4, 20_344, 2), (4, 19_129, 4), (4, 20_911, 5)]),
    (8, 5_800, &[(2, 0, 5_800), (95, 0, 130), (4, 20_344, 6), (4, 19_129, 12), (4, 20_911, 20)]),
    (9, 240, &[(2, 0, 240), (97, 0, 1), (4, 20_911, 1)]),
    (10, 880, &[(2, 0, 880), (97, 0, 3), (4, 20_344, 1), (4, 19_129, 2), (4, 20_911, 3)]),
    (11, 1_500, &[(2, 0, 1_500), (97, 0, 5), (4, 20_344, 2), (4, 19_129, 4), (4, 20_911, 5)]),
    (12, 5_800, &[(2, 0, 5_800), (97, 0, 21), (4, 20_344, 6), (4, 19_129, 12), (4, 20_911, 20)]),
];

// ============================================================================
// Common State & Mutation Helpers
// ============================================================================

#[inline]
fn get_sub_obj(profile: &PlayerProfile, key: &str) -> BTreeMap<String, PlayerJson> {
    profile.event_state.get(key).and_then(PlayerJson::as_object).cloned().unwrap_or_default()
}

#[inline]
fn set_sub_obj(profile: &mut PlayerProfile, key: &str, obj: BTreeMap<String, PlayerJson>) {
    profile.event_state.insert(key.to_owned(), PlayerJson::Object(obj));
}

#[inline]
fn obj_u64(map: &BTreeMap<String, PlayerJson>, key: &str, default: u64) -> u64 {
    map.get(key).and_then(PlayerJson::as_u64).unwrap_or(default)
}

#[inline]
fn obj_bool(map: &BTreeMap<String, PlayerJson>, key: &str, default: bool) -> bool {
    map.get(key).and_then(PlayerJson::as_bool).unwrap_or(default)
}

#[inline]
fn obj_nested(map: &BTreeMap<String, PlayerJson>, key: &str) -> BTreeMap<String, PlayerJson> {
    map.get(key).and_then(PlayerJson::as_object).cloned().unwrap_or_default()
}

#[inline]
fn nested_amf(map: &BTreeMap<String, PlayerJson>, key: &str) -> Value {
    player_json_to_amf3(&PlayerJson::Object(obj_nested(map, key)))
}

#[inline]
fn json_u32_array_to_amf(v: Option<&PlayerJson>) -> Value {
    v.and_then(PlayerJson::as_array)
        .map(|arr| Value::dense_array(arr.iter().filter_map(|x| x.as_u64().map(|n| Value::Int(n as i32))).collect()))
        .unwrap_or_else(Value::empty_array)
}

fn triplets_to_amf3(triplets: &[Triplet]) -> Value {
    Value::dense_array(
        triplets
            .iter()
            .map(|&(pt, tid, qty)| Value::dense_array(vec![Value::Int(pt as i32), Value::Int(tid as i32), u64_to_amf3(qty)]))
            .collect(),
    )
}

fn add_pass_score(profile: &mut PlayerProfile, state_key: &str, add_score: u64) {
    let mut m = get_sub_obj(profile, state_key);
    m.insert("score".into(), PlayerJson::from(obj_u64(&m, "score", 0).saturating_add(add_score)));
    set_sub_obj(profile, state_key, m);
}

fn add_sub_currency(profile: &mut PlayerProfile, state_key: &str, field: &str, add_val: u64) {
    let mut m = get_sub_obj(profile, state_key);
    m.insert(field.into(), PlayerJson::from(obj_u64(&m, field, 0).saturating_add(add_val)));
    set_sub_obj(profile, state_key, m);
}

fn add_eight_years_currency(profile: &mut PlayerProfile, field: &str, add_val: u64) {
    add_sub_currency(profile, "eight_years", field, add_val);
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
                    let cur_max = profile.inventory.grid_max_num.get(&bt).copied().unwrap_or_else(|| bt.default_max_grids());
                    if cur_len + 2 >= cur_max {
                        profile.inventory.grid_max_num.insert(bt, cur_max + 20);
                    }
                }
                delta.merge(profile.add_item_with_delta(tid, qty.min(u64::from(u32::MAX)) as u32, now_ts)?.1);
            }
            4 if (101..=999).contains(&tid) => {
                for _ in 0..qty.min(10) {
                    if !gserver_data::is_protagonist_htid(tid) {
                        if (profile.heroes.len() as u32) >= profile.max_hero_capacity() {
                            profile.hero_bag_buy_times = profile.hero_bag_buy_times.saturating_add(2);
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
                            profile.hero_bag_buy_times = profile.hero_bag_buy_times.saturating_add(2);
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

fn mutate_grant<R>(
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

fn mutate_voucher(
    ctx: &mut RpcCtx<'_>,
    tickets: &[u32],
    vip_exp: u64,
    f: impl FnOnce(&mut PlayerProfile) -> Result<(BagDelta, Vec<u64>, S2cEnvelope), PlayerError>,
) -> RpcResult {
    let now_ts = ctx.now_ts;
    let (delta, hids, mod_push) = match ctx.store.mutate_player(ctx.uid, now_ts, |p| {
        let mut d = try_consume_any_voucher_ticket(p, tickets, now_ts);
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

fn try_consume_any_voucher_ticket(profile: &mut PlayerProfile, ticket_tids: &[u32], _now_ts: u64) -> BagDelta {
    let mut delta = BagDelta::new();
    for &tid in ticket_tids {
        if tid >= 10_000 && profile.inventory.count_by_template(tid) > 0 {
            if let Ok((_, d)) = profile.remove_item_by_template_with_delta(tid, 1) {
                delta.merge(d);
                break;
            }
        }
    }
    delta
}

fn record_full_recharge_with_festivals(profile: &mut PlayerProfile, gold_equiv: u64, now_ts: u64) {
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
    sign.insert("today_recharge_nb".into(), PlayerJson::from(prev_today.saturating_add(gold_equiv)));
    set_sub_obj(profile, "sign", sign);

    let rmb_tier = gold_equiv / 10;
    if [6u64, 8, 20, 30, 40, 80, 98, 198, 200, 328, 400, 600, 648, 2000].contains(&rmb_tier) {
        let mut single = get_sub_obj(profile, "act_single_recharge");
        let tk = rmb_tier.to_string();
        let mut sub = obj_nested(&single, &tk);
        sub.insert("max_num".into(), PlayerJson::from(obj_u64(&sub, "max_num", 0).saturating_add(1)));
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
    for (idx_k, req_nb) in [("1", 300u64), ("2", 680), ("3", 1_280), ("4", 3_280), ("5", 6_480)] {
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

struct NormalizedDailyState {
    day_bucket: u64,
    week_bucket: u64,
    month_bucket: u64,
    daily_bought: BTreeMap<String, PlayerJson>,
    weekly_bought: BTreeMap<String, PlayerJson>,
    monthly_bought: BTreeMap<String, PlayerJson>,
    prebuy_until_day: u64,
    day_rec_num: u64,
    day_counted_bucket: u64,
    redeem: BTreeMap<String, PlayerJson>,
    recharge_sum: u64,
    point_claimed: BTreeMap<String, PlayerJson>,
}

impl NormalizedDailyState {
    fn load(profile: &PlayerProfile, now_ts: u64) -> Self {
        let (day_bucket, week_bucket, month_bucket) = (now_ts / 86_400, now_ts / (7 * 86_400), now_ts / (30 * 86_400));
        let raw = get_sub_obj(profile, "daily_discount");
        let same_day = obj_u64(&raw, "day_bucket", u64::MAX) == day_bucket;
        let same_week = obj_u64(&raw, "week_bucket", u64::MAX) == week_bucket;
        let same_month = obj_u64(&raw, "month_bucket", u64::MAX) == month_bucket;
        Self {
            day_bucket,
            week_bucket,
            month_bucket,
            daily_bought: if same_day { obj_nested(&raw, "daily_bought") } else { BTreeMap::new() },
            weekly_bought: if same_week { obj_nested(&raw, "weekly_bought") } else { BTreeMap::new() },
            monthly_bought: if same_month { obj_nested(&raw, "monthly_bought") } else { BTreeMap::new() },
            prebuy_until_day: obj_u64(&raw, "prebuy_until_day", 0),
            day_rec_num: obj_u64(&raw, "day_rec_num", 0),
            day_counted_bucket: obj_u64(&raw, "day_counted_bucket", 0),
            redeem: if same_month { obj_nested(&raw, "redeem") } else { BTreeMap::new() },
            recharge_sum: if same_month { obj_u64(&raw, "recharge_sum", 0) } else { 0 },
            point_claimed: if same_month { obj_nested(&raw, "point_claimed") } else { BTreeMap::new() },
        }
    }

    fn is_prebuy_active(&self) -> bool {
        self.prebuy_until_day > 0 && self.day_bucket <= self.prebuy_until_day
    }

    fn is_bought(&self, id: u32) -> bool {
        let k = id.to_string();
        match id {
            1..=4 => obj_u64(&self.daily_bought, &k, 0) > 0,
            5 => self.is_prebuy_active(),
            6..=8 => obj_u64(&self.weekly_bought, &k, 0) > 0,
            9..=12 => obj_u64(&self.monthly_bought, &k, 0) > 0,
            _ => false,
        }
    }

    fn mark_bought(&mut self, id: u32) {
        let k = id.to_string();
        match id {
            1..=4 => { self.daily_bought.insert(k, PlayerJson::from(1u32)); }
            5 => self.prebuy_until_day = self.day_bucket + 7,
            6..=8 => { self.weekly_bought.insert(k, PlayerJson::from(1u32)); }
            9..=12 => { self.monthly_bought.insert(k, PlayerJson::from(1u32)); }
            _ => {}
        }
    }

    fn maybe_bump_day_rec_num(&mut self, force_on_onekey: bool) {
        if ((1..=4).all(|id| self.is_bought(id)) || force_on_onekey) && self.day_counted_bucket != self.day_bucket {
            self.day_rec_num = self.day_rec_num.saturating_add(1);
            self.day_counted_bucket = self.day_bucket;
        }
    }

    fn can_rec_map(&self) -> Vec<(String, Value)> {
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

    fn save(&self, profile: &mut PlayerProfile) {
        set_sub_obj(
            profile,
            "daily_discount",
            BTreeMap::from([
                ("day_bucket".into(), PlayerJson::from(self.day_bucket)),
                ("week_bucket".into(), PlayerJson::from(self.week_bucket)),
                ("month_bucket".into(), PlayerJson::from(self.month_bucket)),
                ("daily_bought".into(), PlayerJson::Object(self.daily_bought.clone())),
                ("weekly_bought".into(), PlayerJson::Object(self.weekly_bought.clone())),
                ("monthly_bought".into(), PlayerJson::Object(self.monthly_bought.clone())),
                ("prebuy_until_day".into(), PlayerJson::from(self.prebuy_until_day)),
                ("day_rec_num".into(), PlayerJson::from(self.day_rec_num)),
                ("day_counted_bucket".into(), PlayerJson::from(self.day_counted_bucket)),
                ("redeem".into(), PlayerJson::Object(self.redeem.clone())),
                ("recharge_sum".into(), PlayerJson::from(self.recharge_sum)),
                ("point_claimed".into(), PlayerJson::Object(self.point_claimed.clone())),
            ]),
        );
    }

    fn to_get_info_value(&self) -> Value {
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
        let map_or_empty = |v: Vec<(String, Value)>| if v.is_empty() { Value::empty_array() } else { Value::map(v) };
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

fn fulfill_act_daily_purchase(
    profile: &mut PlayerProfile,
    id: u32,
    vip_exp: u64,
    is_tm: bool,
    now_ts: u64,
) -> Result<(BagDelta, Vec<u64>, S2cEnvelope, Vec<Triplet>), PlayerError> {
    let Some(row) = ACT_DAILY_ROWS.iter().find(|r| r.id == id) else {
        return Err(PlayerError::InvalidParameter("invalid_daily_discount_id".into()));
    };
    let mut st = NormalizedDailyState::load(profile, now_ts);
    let currency_num = row.goldprice.max(vip_exp);
    st.recharge_sum = st.recharge_sum.saturating_add(currency_num);
    let now_i64 = now_ts as i64;
    if id == 5 {
        st.mark_bought(5);
        let can_rec = st.can_rec_map();
        st.save(profile);
        let cb = if is_tm { "tmDailyDiscount.preBuyUpdate" } else { "dailyDiscount.preBuyUpdate" };
        let can_rec_val = if can_rec.is_empty() { Value::empty_array() } else { Value::map(can_rec) };
        let push = S2cEnvelope::push(
            cb,
            vmap!("vipExp" => vip_exp, "currencyNum" => currency_num, "canRec" => can_rec_val, "dayPreBuyTomorrow" => false, "voucher" => false),
        )
        .with_time(now_i64);
        Ok((BagDelta::new(), Vec::new(), push, Vec::new()))
    } else {
        let combined: Vec<Triplet> = row.reward1.iter().chain(row.reward2).copied().collect();
        let (delta, hids) = grant_triplets(profile, &combined, now_ts)?;
        st.mark_bought(id);
        st.maybe_bump_day_rec_num(false);
        st.save(profile);
        let cb = if is_tm { "tmDailyDiscount.normalUpdate" } else { "dailyDiscount.normalUpdate" };
        let push = S2cEnvelope::push(
            cb,
            vmap!("id" => id as i32, "vipExp" => vip_exp, "currencyNum" => currency_num, "reward" => triplets_to_amf3(&combined), "voucher" => false),
        )
        .with_time(now_i64);
        Ok((delta, hids, push, combined))
    }
}

fn is_card_pass_recharged(profile: &PlayerProfile, state_key: &str) -> bool {
    obj_u64(&get_sub_obj(profile, state_key), "recharge", 0) == 1
}

fn build_quarter_info_value(profile: &PlayerProfile, now_ts: u64) -> Value {
    let day_bucket = now_ts / 86_400;
    let q = get_sub_obj(profile, "act_quarter");
    let (buy_time, end_time) = (obj_u64(&q, "buy_time", 0), obj_u64(&q, "end_time", 0));
    let is_active = end_time > now_ts;
    let (weekly_active, monthly_active) = (is_card_pass_recharged(profile, "act_weekly"), is_card_pass_recharged(profile, "act_monthly"));
    let rec_map = if obj_u64(&q, "rec_day_bucket", u64::MAX) == day_bucket { obj_nested(&q, "reward_rec") } else { BTreeMap::new() };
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
        let claimed = obj_bool(&rec_map, &k, false);
        if claimed {
            rec_entries.push((k.clone(), Value::Int(1)));
        }
        status_entries.push((k, Value::Int(if !unlocked { 2 } else if claimed { 1 } else { 3 })));
    }
    let rec_val = if rec_entries.is_empty() { Value::empty_array() } else { Value::map(rec_entries) };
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

fn activate_quarter_pass(profile: &mut PlayerProfile, now_ts: u64) {
    let mut q = get_sub_obj(profile, "act_quarter");
    let base = obj_u64(&q, "end_time", 0).max(now_ts);
    q.insert("buy_time".into(), PlayerJson::from(now_ts));
    q.insert("end_time".into(), PlayerJson::from(base + 30 * 86_400));
    set_sub_obj(profile, "act_quarter", q);
}

fn ensure_week_gift_state(profile: &mut PlayerProfile, now_ts: u64) -> BTreeMap<String, PlayerJson> {
    let mut wg = get_sub_obj(profile, "act_week_gift");
    let lv = profile.level.max(1);
    for (tab, bkey, lkey, gkey, bucket) in [
        (1u8, "day_bucket", "day_level", "day_gift", now_ts / 86_400),
        (2u8, "week_bucket", "week_level", "week_gift", now_ts / (7 * 86_400)),
    ] {
        if obj_u64(&wg, bkey, u64::MAX) != bucket {
            wg.insert(bkey.into(), PlayerJson::from(bucket));
            wg.insert(lkey.into(), PlayerJson::from(lv));
            let mut gm = BTreeMap::new();
            for r in ACT_WEEK_GIFT_ROWS.iter().filter(|r| r.tabs == tab && r.kind == 1 && r.gold_cost == 0 && (r.min_lv..=r.max_lv).contains(&lv)) {
                gm.insert(
                    r.id.to_string(),
                    PlayerJson::Object(BTreeMap::from([("received_num".into(), PlayerJson::from(0u32)), ("total".into(), PlayerJson::from(1u32))])),
                );
            }
            wg.insert(gkey.into(), PlayerJson::Object(gm));
        }
    }
    set_sub_obj(profile, "act_week_gift", wg.clone());
    wg
}

fn unlock_week_gift_by_rmb(profile: &mut PlayerProfile, rmb: u64, now_ts: u64) {
    let mut wg = ensure_week_gift_state(profile, now_ts);
    let def_lv = u64::from(profile.level.max(1));
    for (tab, lkey, gkey) in [(1u8, "day_level", "day_gift"), (2u8, "week_level", "week_gift")] {
        let lv = obj_u64(&wg, lkey, def_lv) as u32;
        let mut gm = obj_nested(&wg, gkey);
        for r in ACT_WEEK_GIFT_ROWS.iter().filter(|r| r.tabs == tab && r.kind == 2 && (r.min_lv..=r.max_lv).contains(&lv) && rmb >= r.recharge_rmb) {
            let k = r.id.to_string();
            let mut cell = obj_nested(&gm, &k);
            let (rec, tot) = (obj_u64(&cell, "received_num", 0), obj_u64(&cell, "total", 0));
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

fn build_week_gift_info_value(wg: &BTreeMap<String, PlayerJson>, fallback_lv: u32) -> Value {
    let day_lv = obj_u64(wg, "day_level", u64::from(fallback_lv)) as i32;
    let week_lv = obj_u64(wg, "week_level", u64::from(fallback_lv)) as i32;
    let dg = nested_amf(wg, "day_gift");
    let wgm = nested_amf(wg, "week_gift");
    vmap!("day_level" => day_lv, "week_level" => week_lv, "day_gift" => dg.clone(), "week_gift" => wgm.clone(), "1" => dg, "2" => wgm)
}

fn has_active_month_card_slot(profile: &PlayerProfile, slot: u32, now_ts: u64) -> bool {
    get_sub_obj(profile, "month_cards")
        .get(&slot.to_string())
        .and_then(PlayerJson::as_object)
        .is_some_and(|card| obj_u64(card, "end_time", 0) > now_ts)
}

fn refresh_month_fund_recharge_state(profile: &mut PlayerProfile, gold_equiv: u64, now_ts: u64) {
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

fn activate_month_card(
    profile: &mut PlayerProfile,
    slot: u32,
    actual_card_id: u32,
    days: u64,
    daily_reward: u64,
    is_tm: bool,
    now_ts: u64,
) -> S2cEnvelope {
    let mut mc = get_sub_obj(profile, "month_cards");
    let slot_k = slot.to_string();
    let prev = obj_nested(&mc, &slot_k);
    let receive_time = obj_u64(&prev, "receive_time", 0);
    let end_time = obj_u64(&prev, "end_time", 0).max(now_ts).saturating_add(days.max(1).saturating_mul(86_400));
    mc.insert(
        slot_k,
        PlayerJson::Object(BTreeMap::from([
            ("slot".into(), PlayerJson::from(slot)),
            ("card_id".into(), PlayerJson::from(actual_card_id)),
            ("end_time".into(), PlayerJson::from(end_time)),
            ("receive_time".into(), PlayerJson::from(receive_time)),
            ("daily_reward".into(), PlayerJson::from(daily_reward)),
        ])),
    );
    set_sub_obj(profile, "month_cards", mc);
    refresh_month_fund_recharge_state(profile, 0, now_ts);
    let cb = if is_tm { "tmRe.monthCard.updateCardInfo" } else { "re.monthCard.updateCardInfo" };
    S2cEnvelope::push(cb, vmap!("card_id" => actual_card_id as i32, "end_time" => end_time, "receive_time" => receive_time))
        .with_time(now_ts as i64)
}

fn activate_card_pass(
    profile: &mut PlayerProfile,
    state_key: &str,
    push_cb: &str,
    vip_exp: u64,
    buy_reward: &[Triplet],
    now_ts: u64,
) -> Result<(BagDelta, Vec<u64>, S2cEnvelope), PlayerError> {
    let (delta, hids) = grant_triplets(profile, buy_reward, now_ts)?;
    let mut m = get_sub_obj(profile, state_key);
    m.insert("recharge".into(), PlayerJson::from(1u32));
    set_sub_obj(profile, state_key, m);
    let quarter_info = build_quarter_info_value(profile, now_ts);
    let push = S2cEnvelope::push(
        push_cb,
        vmap!("vipExp" => vip_exp, "reward" => triplets_to_amf3(buy_reward), "voucher" => false, "quarterInfo" => quarter_info),
    )
    .with_time(now_ts as i64);
    Ok((delta, hids, push))
}

fn build_month_card_info_value(profile: &PlayerProfile, now_ts: u64) -> Value {
    let mc = get_sub_obj(profile, "month_cards");
    let entries: Vec<(String, Value)> = [1u32, 2u32]
        .into_iter()
        .filter_map(|slot| {
            let card = mc.get(&slot.to_string()).and_then(PlayerJson::as_object)?;
            let end_time = obj_u64(card, "end_time", 0);
            (end_time > now_ts).then(|| {
                let card_id = obj_u64(card, "card_id", u64::from(slot)) as i32;
                let receive_time = obj_u64(card, "receive_time", 0);
                (card_id.to_string(), vmap!("card_id" => card_id, "end_time" => end_time, "receive_time" => receive_time))
            })
        })
        .collect();
    if entries.is_empty() { Value::empty_array() } else { Value::map(entries) }
}

fn build_single_recharge_value(profile: &PlayerProfile) -> Value {
    let single = get_sub_obj(profile, "act_single_recharge");
    let mut entries = vec![("level".to_string(), Value::Int(profile.level.max(1) as i32))];
    for &req_rmb in &[6u64, 8, 20, 30, 40, 80, 98, 198, 200, 328, 400, 600, 648, 2000] {
        let k = req_rmb.to_string();
        let sub = obj_nested(&single, &k);
        entries.push((
            k,
            vmap!(
                "max_num" => obj_u64(&sub, "max_num", 0) as i32,
                "now_num" => obj_u64(&sub, "now_num", 0) as i32,
            ),
        ));
    }
    Value::map(entries)
}

fn build_open_carnival_achieve_value(
    profile: &PlayerProfile,
    state_key: &str,
    max_days: u32,
) -> Value {
    // CRITICAL (`mod_activitySevenDay.lua:131,159`, `mod_activitySevenDayTwo`, `mod_actThirtyDay`):
    // Top-level payload MUST be a map of day strings `"1"`..`"max_days"` where EVERY value is a Table!
    // Never insert flat scalar fields (`"day": 7`, `"active_point": 100`, `"ret": "ok"`) at top level!
    let st = get_sub_obj(profile, state_key);
    let daily_claimed = obj_nested(&st, "daily_claimed");
    let discount_claimed = obj_nested(&st, "discount_claimed");
    let recharge_claimed = obj_nested(&st, "recharge_claimed");
    let rmb = (profile.gold_recharge_accum_all / 10) as i32;

    Value::map((1..=max_days).map(|day| {
        let dk = day.to_string();
        let is_daily = if obj_u64(&daily_claimed, &dk, 0) > 0 { 1 } else { 0 };
        let is_disc = if obj_u64(&discount_claimed, &dk, 0) > 0 { 1 } else { 0 };
        let day_rech = json_u32_array_to_amf(recharge_claimed.get(&dk));
        (
            dk,
            vmap!(
                "daily_reward" => is_daily,
                "discount" => is_disc,
                "recharge" => vmap!(
                    "reward" => day_rech,
                    "recharge_num" => rmb,
                ),
                "active_one" => Value::empty_array(),
                "active_two" => Value::empty_array(),
                "active_three" => Value::empty_array(),
            ),
        )
    }))
}

fn build_double_gift_info_value(profile: &PlayerProfile) -> Value {
    let st = get_sub_obj(profile, "act_double_gift");
    let vouchers = obj_nested(&st, "vouchers");
    let exchanged = obj_nested(&st, "exchanged");
    let score = obj_u64(&st, "integral_num", obj_u64(&st, "total_score", 0)) as i32;
    let gold_num = obj_u64(&st, "gold_num", profile.gold_recharge_accum_all);
    let gift_items: Vec<Value> = (1..=32u32)
        .map(|idx| {
            let k = idx.to_string();
            let is_buy = if obj_u64(&vouchers, &k, 0) > 0 { 1 } else { 0 };
            let is_ex = if obj_u64(&exchanged, &k, 0) > 0 { 1 } else { 0 };
            vmap!("is_buy" => is_buy, "is_exchange" => is_ex)
        })
        .collect();
    vmap!(
        "total_score" => score,
        "integral_num" => score,
        "total_pay" => u64_to_amf3(gold_num),
        "gold_num" => u64_to_amf3(gold_num),
        "gift_data" => Value::dense_array(gift_items),
        "score_data" => Value::empty_array(),
        "reward_list" => Value::empty_array(),
    )
}

fn build_festival_activity_info_value(profile: &PlayerProfile) -> Value {
    let st = get_sub_obj(profile, "act_festival_activity");
    let rmb_num = (profile.gold_recharge_accum_all / 100) as i32;
    Value::map((1..=10u32).map(|grp| {
        let gk = grp.to_string();
        let g_st = obj_nested(&st, &gk);
        let login_map = obj_nested(&g_st, "va_login");
        let task_claimed = obj_nested(&g_st, "va_task");
        let disc_map = obj_nested(&g_st, "va_discount");
        let exch_map = obj_nested(&g_st, "va_exchange");
        let rech_saved = obj_nested(&g_st, "va_recharge");

        let va_recharge = Value::map((1..=64u32).map(|id| {
            let ik = id.to_string();
            let r_sub = obj_nested(&rech_saved, &ik);
            let recv_n = obj_u64(&r_sub, "received_num", 0) as i32;
            let rech_n = obj_u64(&r_sub, "recharged_num", 0) as i32;
            (
                ik,
                vmap!(
                    "received_num" => recv_n,
                    "recharged_num" => rech_n.max(if rmb_num > 0 { 1 } else { 0 }),
                ),
            )
        }));

        let mut task_entries: Vec<(String, Value)> = vec![("num".into(), Value::empty_array())];
        for (tk, tv) in &task_claimed {
            if tk != "num" {
                task_entries.push((tk.clone(), player_json_to_amf3(tv)));
            }
        }

        (
            gk,
            vmap!(
                "va_login" => player_json_to_amf3(&PlayerJson::Object(login_map)),
                "va_recharge" => va_recharge,
                "va_task" => Value::map(task_entries),
                "va_discount" => player_json_to_amf3(&PlayerJson::Object(disc_map)),
                "va_exchange" => player_json_to_amf3(&PlayerJson::Object(exch_map)),
            ),
        )
    }))
}

fn build_xilian_act_info_value(profile: &PlayerProfile, state_key: &str) -> Value {
    let st = get_sub_obj(profile, state_key);
    let saved_tasks = obj_nested(&st, "task_list");
    let saved_ach = obj_nested(&st, "achievement_list");
    let saved_gifts = obj_nested(&st, "gift_list");
    let saved_tot = obj_nested(&st, "total_recharge_list");
    let saved_boxes = obj_nested(&st, "score_box_list");

    let task_list = Value::map((1..=60u32).map(|id| {
        let k = id.to_string();
        let sub = obj_nested(&saved_tasks, &k);
        (
            k,
            vmap!(
                "rate" => obj_u64(&sub, "rate", 0) as i32,
                "status" => obj_u64(&sub, "status", 1).max(1) as i32,
            ),
        )
    }));
    let achievement_list = Value::map((1..=60u32).map(|id| {
        let k = id.to_string();
        (k.clone(), Value::Int(obj_u64(&saved_ach, &k, 1).max(1) as i32))
    }));
    let gift_list = Value::map((1..=40u32).map(|id| {
        let k = id.to_string();
        (k.clone(), Value::Int(obj_u64(&saved_gifts, &k, 0) as i32))
    }));
    let total_recharge_list = Value::map((1..=30u32).map(|id| {
        let k = id.to_string();
        (k.clone(), Value::Int(obj_u64(&saved_tot, &k, 1).max(1) as i32))
    }));

    let total_score = obj_u64(&st, "total_score", 0) as i32;
    let use_score = obj_u64(&st, "use_score", 0) as i32;
    vmap!(
        "use_score" => use_score,
        "total_score" => total_score,
        "score" => (total_score - use_score).max(0),
        "next_box_id" => obj_u64(&st, "next_box_id", 1).max(1) as i32,
        "score_box_round" => obj_u64(&st, "score_box_round", 1).max(1) as i32,
        "score_box_list" => player_json_to_amf3(&PlayerJson::Object(saved_boxes)),
        "task_list" => task_list,
        "achievement_list" => achievement_list,
        "gift_list" => gift_list,
        "fund_high" => obj_bool(&st, "fund_high", false),
        "activity_day" => obj_u64(&st, "activity_day", 1).max(1) as i32,
        "fund_info" => Value::dense_array(vec![Value::empty_array(), Value::empty_array()]),
        "charge_num" => if state_key == "act_counsellor_xilian" {
            u64_to_amf3(obj_u64(&st, "charge_num", profile.gold_recharge_accum_all.saturating_mul(400)))
        } else {
            Value::Int((profile.gold_recharge_accum_all / 10) as i32)
        },
        "total_recharge_list" => total_recharge_list,
    )
}

fn build_sign_info_value(profile: &PlayerProfile, now_ts: u64) -> Value {
    let day_bucket = now_ts / 86_400;
    let sign = get_sub_obj(profile, "sign");
    let sign_num = obj_u64(&sign, "sign_num", 0) as i32;
    let last_sign_time = obj_u64(&sign, "last_sign_time", 0);
    let last_vip_multi = obj_u64(&sign, "last_sign_vip_multi", 0) as i32;
    let rech_sign_num = obj_u64(&sign, "recharge_sign_num", 0) as i32;
    let last_rech_sign_time = obj_u64(&sign, "last_recharge_sign_time", 0);
    let same_rech_day = obj_u64(&sign, "recharge_day_bucket", u64::MAX) == day_bucket;
    let today_nb = if same_rech_day { obj_u64(&sign, "today_recharge_nb", 0) } else { 0 };
    let effective_nb = today_nb.max(profile.gold_recharge_accum_all);
    let prev_va_rs = if same_rech_day { obj_nested(&sign, "va_recharge_sign") } else { BTreeMap::new() };
    let va_rs_entries: Vec<(String, Value)> = [8u64, 40, 100]
        .into_iter()
        .filter_map(|tier| {
            let k = tier.to_string();
            prev_va_rs
                .get(&k)
                .and_then(PlayerJson::as_bool)
                .map(|c| (k.clone(), Value::Bool(c)))
                .or_else(|| (effective_nb >= tier).then_some((k, Value::Bool(false))))
        })
        .collect();
    let va_rs_val = if va_rs_entries.is_empty() { Value::empty_array() } else { Value::map(va_rs_entries) };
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
        "vip_sign_time" => 0u64,
        "rechargeRmb" => today_nb,
        "today_gold_all" => effective_nb,
        "acc_got" => json_u32_array_to_amf(sign.get("acc_got")),
        "va_sign" => Value::empty_array(),
        "va_recharge_sign" => va_rs_val,
    )
}

fn build_active_task_shop_shop_info(profile: &PlayerProfile) -> Value {
    let m = get_sub_obj(profile, "active_task_shop");
    let ex_rounds = obj_nested(&m, "exchange_shop");
    let round_entries: Vec<(String, Value)> = (1..=2u32)
        .map(|r| {
            let rk = r.to_string();
            let r_obj = obj_nested(&ex_rounds, &rk);
            (rk, vmap!("use_coin" => obj_u64(&r_obj, "use_coin", 0) as i32, "goods_list" => nested_amf(&r_obj, "goods_list")))
        })
        .collect();
    vmap!(
        "cur_round" => obj_u64(&m, "cur_round", 1).max(1) as i32,
        "exchange_shop" => Value::map(round_entries),
        "active_shop" => nested_amf(&m, "active_shop"),
    )
}

fn build_eight_years_info(profile: &PlayerProfile, now_ts: u64) -> Value {
    let m = get_sub_obj(profile, "eight_years");
    let mut sign_info_map = obj_nested(&m, "sign_info");
    for day in 1..=7u32 {
        sign_info_map.entry(day.to_string()).or_insert_with(|| {
            PlayerJson::Object(BTreeMap::from([("sign".into(), PlayerJson::from(false)), ("rare".into(), PlayerJson::from(false))]))
        });
    }
    let mut edict_info_map = obj_nested(&m, "edict_info");
    for pid in 1..=15u32 {
        edict_info_map.entry(pid.to_string()).or_insert_with(|| {
            PlayerJson::Object(BTreeMap::from([
                ("normal".into(), PlayerJson::from(false)),
                ("rare".into(), PlayerJson::from(false)),
                ("super".into(), PlayerJson::from(false)),
            ]))
        });
    }
    let mut gift_map = obj_nested(&m, "gift_info");
    if obj_u64(&m, "free_gift_day", u64::MAX) != now_ts / 86_400 {
        gift_map.insert("4".into(), PlayerJson::from(0u32));
    }
    for gid in 1..=12u32 {
        gift_map.entry(gid.to_string()).or_insert_with(|| PlayerJson::from(0u32));
    }
    let task_claimed = obj_nested(&m, "task_claimed");
    let task_entries: Vec<(String, Value)> = (1..=15u32)
        .map(|tid| {
            let tk = tid.to_string();
            let st = if obj_bool(&task_claimed, &tk, false) { 3 } else { 2 };
            (tk, vmap!("rate" => 10, "status" => st))
        })
        .collect();
    let dinner_score = obj_u64(&m, "dinner_score", 50) as i32;
    vmap!(
        "act_day" => 1,
        "sign" => vmap!("act_day" => 1, "sign_info" => player_json_to_amf3(&PlayerJson::Object(sign_info_map))),
        "edict" => vmap!("edict_score" => obj_u64(&m, "edict_score", 200) as i32, "edict_info" => player_json_to_amf3(&PlayerJson::Object(edict_info_map))),
        "lucky" => vmap!(
            "lucky_draw_times" => 1,
            "lucky_ticket" => obj_u64(&m, "lucky_ticket", 5) as i32,
            "lucky_ticket_buy" => obj_u64(&m, "lucky_ticket_buy", 0) as i32,
            "lucky_num" => obj_u64(&m, "lucky_num", 3) as i32,
            "lucky_daily_reward" => obj_bool(&m, "lucky_daily_reward", false),
        ),
        "lucky_reward" => vmap!("lucky_ticket_total" => obj_u64(&m, "lucky_ticket_total", 5) as i32, "lucky_reward" => nested_amf(&m, "lucky_reward")),
        "year" => vmap!("year_score" => obj_u64(&m, "year_score", 100) as i32, "year_exchange_info" => nested_amf(&m, "year_exchange_info")),
        "dinner" => vmap!("dinner_score" => dinner_score, "world_score" => 10_000 + dinner_score, "dinner_info" => nested_amf(&m, "dinner_info")),
        "wheel" => vmap!("wheel_ticket" => obj_u64(&m, "wheel_ticket", 2) as i32, "wheel_num" => obj_u64(&m, "wheel_num", 0) as i32, "wheel_reward" => nested_amf(&m, "wheel_reward")),
        "gift_info" => player_json_to_amf3(&PlayerJson::Object(gift_map)),
        "task_info" => Value::map(task_entries),
    )
}

// ============================================================================
// Declarative `*.getInfo` Descriptor Table + `FieldSpec` Evaluator (Task 1c)
// ============================================================================

enum FieldSpec {
    ConstInt(i32),
    ConstStr(&'static str),
    EmptyArr,
    DenseInts(&'static [i32]),
    Int(&'static str, u64, u64),
    U64(&'static str, u64),
    NonZeroBool(&'static str),
    Nested(&'static str),
    NestedEmptyObjs(&'static str, &'static [&'static str]),
    NestedDefaults(&'static str, &'static [(&'static str, u32)]),
    U32Arr(&'static str),
    NestedLen(&'static str),
    TopEventU64(&'static str, u64),
    TopEventRmbOrAccum(&'static str),
    RechargeAll,
    RechargeDiv10,
    CurMonthDay,
    NowOffset(i64),
    SubMap(&'static [(&'static str, FieldSpec)]),
}

impl FieldSpec {
    fn eval(&self, profile: &PlayerProfile, st: &BTreeMap<String, PlayerJson>, now_ts: u64) -> Value {
        match *self {
            Self::ConstInt(n) => Value::Int(n),
            Self::ConstStr(s) => Value::String(s.into()),
            Self::EmptyArr => Value::empty_array(),
            Self::DenseInts(xs) => Value::dense_array(xs.iter().map(|&n| Value::Int(n)).collect()),
            Self::Int(k, def, min_v) => Value::Int(obj_u64(st, k, def).max(min_v) as i32),
            Self::U64(k, def) => u64_to_amf3(obj_u64(st, k, def)),
            Self::NonZeroBool(k) => Value::Bool(obj_u64(st, k, 0) > 0),
            Self::Nested(k) => nested_amf(st, k),
            Self::NestedEmptyObjs(k, keys) => {
                let mut m = obj_nested(st, k);
                for &ek in keys {
                    m.entry(ek.into()).or_insert_with(PlayerJson::empty_object);
                }
                player_json_to_amf3(&PlayerJson::Object(m))
            }
            Self::NestedDefaults(k, defs) => {
                let mut m = obj_nested(st, k);
                for &(dk, dv) in defs {
                    m.entry(dk.into()).or_insert_with(|| PlayerJson::from(dv));
                }
                player_json_to_amf3(&PlayerJson::Object(m))
            }
            Self::U32Arr(k) => json_u32_array_to_amf(st.get(k)),
            Self::NestedLen(k) => Value::Int(obj_nested(st, k).len() as i32),
            Self::TopEventU64(k, def) => u64_to_amf3(profile.event_state.get(k).and_then(PlayerJson::as_u64).unwrap_or(def)),
            Self::TopEventRmbOrAccum(k) => u64_to_amf3(
                profile.event_state.get(k).and_then(PlayerJson::as_u64).unwrap_or(profile.gold_recharge_accum_all / 10),
            ),
            Self::RechargeAll => u64_to_amf3(profile.gold_recharge_accum_all),
            Self::RechargeDiv10 => u64_to_amf3(profile.gold_recharge_accum_all / 10),
            Self::CurMonthDay => Value::Int((((now_ts / 86_400) % 30) + 1) as i32),
            Self::NowOffset(off) => u64_to_amf3((now_ts as i64 + off).max(0) as u64),
            Self::SubMap(fields) => eval_field_map(profile, st, now_ts, fields),
        }
    }
}

fn eval_field_map(
    profile: &PlayerProfile,
    st: &BTreeMap<String, PlayerJson>,
    now_ts: u64,
    fields: &[(&'static str, FieldSpec)],
) -> Value {
    Value::map(fields.iter().map(|(k, spec)| (*k, spec.eval(profile, st, now_ts))))
}

struct EventInfoSpec {
    methods: &'static [&'static str],
    state_key: &'static str,
    fields: &'static [(&'static str, FieldSpec)],
}

const LOGIN_REWARD_FIELDS: &[(&str, FieldSpec)] = &[
    ("login_num", FieldSpec::Int("login_num", 7, 1)),
    ("maked", FieldSpec::U32Arr("maked")),
];
const CONSUME_INFO_FIELDS: &[(&str, FieldSpec)] = &[
    ("consume_gold", FieldSpec::TopEventU64("consume_gold_total", 0)),
    ("got_rewards", FieldSpec::EmptyArr), // overridden via state_key = "consume_got" whole-obj below
];
const MONTH_FUND_FIELDS: &[(&str, FieldSpec)] = &[
    ("va_recharge_time", FieldSpec::Nested("va_recharge_time")),
    ("va_rec_info", FieldSpec::Nested("va_rec_info")),
    ("box_reward", FieldSpec::U64("box_reward", 0)),
    ("all_rechage_reward", FieldSpec::U64("box_reward", 0)),
];
const WEEK_FUND_FIELDS: &[(&str, FieldSpec)] = &[
    ("va_open_time", FieldSpec::Nested("va_open_time")),
    ("va_reward", FieldSpec::NestedEmptyObjs("va_reward", &["1", "2", "3"])),
    ("all_reward", FieldSpec::Int("all_reward", 0, 0)),
];
const WEEKLY_PASS_FIELDS: &[(&str, FieldSpec)] = &[
    ("score", FieldSpec::U64("score", 0)),
    ("daily_task_finish", FieldSpec::ConstInt(5)),
    ("recharge", FieldSpec::Int("recharge", 0, 0)),
    ("vaScore", FieldSpec::Nested("vaScore")),
    ("vaTask", FieldSpec::Nested("vaTask")),
];
const MONTHLY_PASS_FIELDS: &[(&str, FieldSpec)] = &[
    ("score", FieldSpec::U64("score", 0)),
    ("va_activity_num", FieldSpec::DenseInts(&[100, 100, 100])),
    ("recharge", FieldSpec::Int("recharge", 0, 0)),
    ("vaScore", FieldSpec::Nested("vaScore")),
    ("vaTask", FieldSpec::Nested("vaTask")),
];

const RECHARGE_DOUBLE_GIFT_FIELDS: &[(&str, FieldSpec)] = &[
    ("ret", FieldSpec::ConstStr("ok")),
    ("recharge_num", FieldSpec::RechargeDiv10),
    ("received", FieldSpec::Nested("received")),
];

const EVENT_INFO_SPECS: &[EventInfoSpec] = &[
    EventInfoSpec {
        methods: &["loginReward.getInfo", "loginReward_1.getInfo", "mergeLoginReward.getInfo"],
        state_key: "login_reward",
        fields: LOGIN_REWARD_FIELDS,
    },
    EventInfoSpec { methods: &["activityMonthFund.getInfo"], state_key: "month_fund", fields: MONTH_FUND_FIELDS },
    EventInfoSpec { methods: &["activityWeekFund.getInfo"], state_key: "week_fund", fields: WEEK_FUND_FIELDS },
    EventInfoSpec { methods: &["activityWeekly.getInfo"], state_key: "act_weekly", fields: WEEKLY_PASS_FIELDS },
    EventInfoSpec { methods: &["activityMonthly.getInfo"], state_key: "act_monthly", fields: MONTHLY_PASS_FIELDS },
    EventInfoSpec { methods: &["activityBeauty.getInfo"], state_key: "act_beauty", fields: MONTHLY_PASS_FIELDS },
    EventInfoSpec {
        methods: &["superSign.getInfo", "superCheckin.getInfo"],
        state_key: "super_sign",
        fields: &[
            ("cur_day", FieldSpec::CurMonthDay),
            ("acc_num", FieldSpec::NestedLen("acc_claimed")),
            ("sign_num", FieldSpec::Int("sign_count", 0, 0)),
            ("signed_days", FieldSpec::Nested("signed")),
            ("va_sign", FieldSpec::Nested("signed")),
            ("va_acc", FieldSpec::Nested("acc_claimed")),
        ],
    },
    EventInfoSpec {
        methods: &["activityRechargeFund.getInfo"],
        state_key: "recharge_fund",
        fields: &[("va_buy", FieldSpec::Nested("va_buy")), ("va_receive", FieldSpec::Nested("va_receive"))],
    },
    EventInfoSpec {
        methods: &["activityActiveTaskShop.getTaskInfo"],
        state_key: "active_task_shop",
        fields: &[
            ("daily_execution", FieldSpec::ConstInt(500)),
            ("active_point", FieldSpec::ConstInt(1_000)),
            ("daily_task_list", FieldSpec::Nested("daily_task_list")),
            ("active_task_list", FieldSpec::Nested("active_task_list")),
        ],
    },
    EventInfoSpec {
        methods: &["activityBattlePass.getInfo"],
        state_key: "battle_pass",
        fields: &[
            ("pass_id", FieldSpec::Int("pass_id", 0, 0)),
            ("pass_score", FieldSpec::Int("pass_score", 500, 0)),
            ("pass_info", FieldSpec::Nested("pass_info")),
        ],
    },
    EventInfoSpec {
        methods: &["activityLimit.getInfo"],
        state_key: "act_limit",
        fields: &[
            ("ret", FieldSpec::ConstStr("ok")),
            ("received", FieldSpec::Nested("received")),
            ("progress", FieldSpec::Nested("progress")),
        ],
    },
    EventInfoSpec { methods: &["activityRechargeDouble.getInfo"], state_key: "act_recharge_double", fields: RECHARGE_DOUBLE_GIFT_FIELDS },
    EventInfoSpec { methods: &["activityRechargeGift.getInfo"], state_key: "act_recharge_gift", fields: RECHARGE_DOUBLE_GIFT_FIELDS },
    EventInfoSpec {
        methods: &["activityDailyFundDraw.getInfo"],
        state_key: "act_daily_fund_draw",
        fields: &[
            ("lottery_ticket_num", FieldSpec::Int("lottery_ticket_num", 0, 0)),
            ("cur_round", FieldSpec::Int("cur_round", 1, 1)),
            ("cur_floor", FieldSpec::Int("cur_floor", 1, 1)),
            ("lottery_total_num", FieldSpec::Int("lottery_total_num", 0, 0)),
            ("reward_list", FieldSpec::Nested("reward_list")),
            ("selected_items", FieldSpec::Nested("selected_items")),
        ],
    },
    EventInfoSpec {
        methods: &["activityDailyFundDraw.getSignInfo"],
        state_key: "act_daily_fund_draw",
        fields: &[
            ("day", FieldSpec::Int("day", 1, 1)),
            ("sign_list", FieldSpec::Nested("sign_list")),
            ("fund_sum", FieldSpec::Int("fund_sum", 1000, 0)),
            ("principal_rebate", FieldSpec::Int("principal_rebate", 0, 0)),
            ("fund_received", FieldSpec::Int("fund_received", 0, 0)),
        ],
    },
    EventInfoSpec {
        methods: &["activityDailyFundDraw.getPoolInfo"],
        state_key: "act_daily_fund_draw",
        fields: &[("fund_sum", FieldSpec::Int("fund_sum", 1000, 0)), ("fund_own", FieldSpec::Int("principal_rebate", 0, 0))],
    },
    EventInfoSpec {
        methods: &["activity9Years.getInfo"],
        state_key: "act_nine_years",
        fields: &[
            (
                "login",
                FieldSpec::SubMap(&[
                    ("act_day", FieldSpec::Int("act_day", 1, 1)),
                    ("high_status", FieldSpec::Int("login_high", 0, 0)),
                    ("rare_status", FieldSpec::Int("login_rare", 0, 0)),
                    ("login_info", FieldSpec::Nested("login_info")),
                    ("all_status", FieldSpec::Int("login_all", 0, 0)),
                ]),
            ),
            ("memory", FieldSpec::Nested("memory")),
            (
                "edict",
                FieldSpec::SubMap(&[
                    ("edict_score", FieldSpec::Int("edict_score", 0, 0)),
                    ("edict_info", FieldSpec::Nested("edict_info")),
                    ("box_open_num", FieldSpec::Int("box_open_num", 0, 0)),
                    ("high_status", FieldSpec::Int("edict_high", 0, 0)),
                    ("rare_status", FieldSpec::Int("edict_rare", 0, 0)),
                    ("all_status", FieldSpec::Int("edict_all", 0, 0)),
                ]),
            ),
            ("task", FieldSpec::Nested("task")),
            (
                "total_recharge",
                FieldSpec::SubMap(&[
                    ("total_recharge_num", FieldSpec::RechargeDiv10),
                    ("recharge_reward", FieldSpec::Nested("recharge_reward")),
                ]),
            ),
            (
                "lucky",
                FieldSpec::SubMap(&[
                    ("lucky_ticket", FieldSpec::Int("lucky_ticket", 0, 0)),
                    ("lucky_item", FieldSpec::Int("lucky_item", 0, 0)),
                    ("lucky_score", FieldSpec::Int("lucky_score", 0, 0)),
                    ("lucky_score_reward", FieldSpec::Nested("lucky_score_reward")),
                ]),
            ),
            (
                "cake",
                FieldSpec::SubMap(&[
                    ("personal_score", FieldSpec::Int("personal_score", 0, 0)),
                    ("cross_guild_score", FieldSpec::Int("cross_guild_score", 0, 0)),
                    ("target_reward", FieldSpec::Nested("target_reward")),
                    ("cake_exchange_info", FieldSpec::Nested("cake_exchange_info")),
                ]),
            ),
            ("exchange", FieldSpec::Nested("exchange")),
            ("gift_info", FieldSpec::Nested("gift_info")),
        ],
    },
    EventInfoSpec {
        methods: &["activity9Years.getCakeBagStatus"],
        state_key: "act_nine_years",
        fields: &[("get_num", FieldSpec::Int("cake_bag_get_num", 0, 0)), ("day_num", FieldSpec::Int("cake_bag_day_num", 0, 0))],
    },
    EventInfoSpec {
        methods: &["activity9Years.getCakeScoreInfo"],
        state_key: "act_nine_years",
        fields: &[("personal_score", FieldSpec::Int("personal_score", 0, 0)), ("guild_score", FieldSpec::Int("cross_guild_score", 0, 0))],
    },
    EventInfoSpec {
        methods: &["activity9Years.getRankList"],
        state_key: "act_nine_years",
        fields: &[("my_rank", FieldSpec::ConstInt(1)), ("my_score", FieldSpec::Int("personal_score", 0, 0)), ("rank_list", FieldSpec::EmptyArr)],
    },
    EventInfoSpec {
        methods: &["activityHeroesTreasure.getInfo"],
        state_key: "act_heroes_treasure",
        fields: &[
            ("buy_num", FieldSpec::Int("buy_num", 0, 0)),
            ("layer_id", FieldSpec::Int("layer_id", 1, 1)),
            ("ultimate_prize_idx", FieldSpec::Int("ultimate_prize_idx", 0, 0)),
            ("prize_info", FieldSpec::Nested("prize_info")),
            ("golds_num", FieldSpec::RechargeAll),
            ("recharge", FieldSpec::Nested("recharge")),
            ("task", FieldSpec::Nested("task")),
        ],
    },
    EventInfoSpec {
        methods: &["activityPowerWheel.getInfo"],
        state_key: "act_power_wheel",
        fields: &[
            ("integral_total", FieldSpec::Int("integral_total", 0, 0)),
            ("integral_today", FieldSpec::Int("integral_today", 0, 0)),
            ("va_box", FieldSpec::Nested("va_box")),
            ("va_free_num", FieldSpec::NestedDefaults("va_free_num", &[("1", 1), ("2", 1)])),
            ("va_num", FieldSpec::NestedDefaults("va_num", &[("1", 0), ("2", 0)])),
        ],
    },
    EventInfoSpec {
        methods: &["activitySecretEdict.getInfo"],
        state_key: "act_secret_edict",
        fields: &[
            ("score", FieldSpec::Int("score", 0, 0)),
            ("act_day", FieldSpec::Int("act_day", 1, 1)),
            ("edict_info", FieldSpec::Nested("edict_info")),
            ("sign_info", FieldSpec::Nested("sign_info")),
            ("task_info", FieldSpec::Nested("task_info")),
            ("gift_info", FieldSpec::Nested("gift_info")),
            ("gift_recv_reward", FieldSpec::Nested("gift_recv_reward")),
            ("gift_buy_count", FieldSpec::Int("gift_buy_count", 0, 0)),
        ],
    },
    EventInfoSpec {
        methods: &["activityFestivalFireworks.getInfo"],
        state_key: "act_festival_fireworks",
        fields: &[
            ("va_firework_exchange", FieldSpec::Nested("exchange")),
            ("va_unrecv", FieldSpec::Nested("unrecv")),
            ("va_firework_set", FieldSpec::Nested("set_log")),
            ("recv_times", FieldSpec::Int("recv_times", 0, 0)),
            ("start_time", FieldSpec::NowOffset(-86_400)),
            ("end_time", FieldSpec::NowOffset(7 * 86_400)),
        ],
    },
    EventInfoSpec {
        methods: &["newYearGift.getInfo"],
        state_key: "act_new_year_gift",
        fields: &[("box_info", FieldSpec::Nested("box_info")), ("recive_info", FieldSpec::Nested("recive_info"))],
    },
    EventInfoSpec {
        methods: &["activityFestivalValentine.getInfo"],
        state_key: "act_festival_valentine",
        fields: &[
            ("point", FieldSpec::Int("point", 0, 0)),
            ("unlock", FieldSpec::Int("unlock", 1, 0)),
            ("va_box", FieldSpec::Nested("va_box")),
            ("total_reward", FieldSpec::Nested("va_box")),
        ],
    },
    EventInfoSpec {
        methods: &["festivalYuanXiao.getInfo"],
        state_key: "act_festival_yuanxiao",
        fields: &[
            ("point", FieldSpec::Int("point", 0, 0)),
            ("va_box", FieldSpec::Nested("va_box")),
            ("va_buy", FieldSpec::Nested("va_buy")),
            ("va_recharge", FieldSpec::Nested("va_recharge")),
        ],
    },
    EventInfoSpec {
        methods: &["activityHeroGift.getInfo"],
        state_key: "act_hero_gift",
        fields: &[("gottenReward", FieldSpec::Nested("gottenReward"))],
    },
    EventInfoSpec {
        methods: &["activityJigsaw.getInfo"],
        state_key: "act_jigsaw",
        fields: &[
            ("love", FieldSpec::Int("love", 0, 0)),
            ("lettreId", FieldSpec::Int("lettreId", 0, 0)),
            ("received", FieldSpec::Nested("received")),
        ],
    },
    EventInfoSpec {
        methods: &["activityRareTreasure.getInfo"],
        state_key: "act_rare_treasure",
        fields: &[
            ("pool_generate", FieldSpec::NonZeroBool("pool_generate")),
            ("received", FieldSpec::Nested("received")),
            ("exchange_recharge", FieldSpec::Nested("exchange_recharge")),
            ("reset_count", FieldSpec::Int("reset_count", 0, 0)),
        ],
    },
    // `opencarnival*.getOpenAchieve` handled in `try_handle_declarative_info` with pure day-table maps!
];

fn build_consume_info_value(p: &PlayerProfile) -> Value {
    let _ = CONSUME_INFO_FIELDS;
    vmap!(
        "consume_gold" => FieldSpec::TopEventU64("consume_gold_total", 0).eval(p, &BTreeMap::new(), 0),
        "got_rewards" => player_json_to_amf3(&PlayerJson::Object(get_sub_obj(p, "consume_got"))),
    )
}

fn build_accum_recharge_value(p: &PlayerProfile) -> Value {
    vmap!(
        "recharge_gold" => FieldSpec::TopEventRmbOrAccum("act_recharge_rmb").eval(p, &BTreeMap::new(), 0),
        "got_rewards" => player_json_to_amf3(&PlayerJson::Object(get_sub_obj(p, "recharge_got"))),
    )
}

fn try_handle_declarative_info(ctx: &mut RpcCtx<'_>, m: &str) -> RpcResult {
    // 1. Pure static replies (no player lookup required)
    let static_ret = match m {
        "activityWeekly.getTodayTaskFinishNum" => Some(Value::Int(5)),
        "activityMonthly.getActivePoint" | "activityBeauty.getActivePoint" => {
            Some(Value::dense_array(vec![Value::Int(100), Value::Int(100), Value::Int(100)]))
        }
        "multipleFunds.getRedDoc" => Some(vmap!("1" => 0, "2" => 0, "3" => 0, "4" => 0)),
        "activity8Years.getDinnerTotalScore" => Some(vmap!("total_score" => 10_050)),
        "activityPowerWheel.getRankInfo" => Some(vmap!(
            "myRank_normal" => 1, "myRank_rich" => 1,
            "rank_normal" => Value::empty_array(), "rank_rich" => Value::empty_array(),
        )),
        "newYearGift.enter" | "newYearGift.leave" => Some(Value::Bool(true)),
        "festivalYuanXiao.getMsg" | "activityRareTreasure.getRecord" => Some(Value::empty_array()),
        "crossGuildWar.tryBuyGuildGift"
        | "activityPowerWheel.enterRoom"
        | "activityPowerWheel.leaveRoom"
        | "activityHeroGift.enter"
        | "activityHeroGift.leave"
        | "task.accept"
        | "task.npcVisit" => Some(Value::String("ok".into())),
        _ => None,
    };
    if let Some(ret) = static_ret {
        return rpc_ok(ret);
    }

    // 2. Descriptor-table `EVENT_INFO_SPECS`
    if let Some(spec) = EVENT_INFO_SPECS.iter().find(|s| s.methods.contains(&m)) {
        let now_ts = ctx.now_ts;
        return ctx.read_profile(|p| eval_field_map(p, &get_sub_obj(p, spec.state_key), now_ts, spec.fields));
    }

    // 3. Whole-object, single-field & computed `*.getInfo` descriptor table
    let now_ts = ctx.now_ts;
    match m {
        "discount.getInfo" | "mergeDiscount.getInfo" => {
            ctx.read_profile(|p| player_json_to_amf3(&PlayerJson::Object(get_sub_obj(p, "festival_discount"))))
        }
        "activityDoubleGift.getInfo" => ctx.read_profile(build_double_gift_info_value),
        "opencarnival.getOpenAchieve" => {
            ctx.read_profile(|p| build_open_carnival_achieve_value(p, "open_carnival_1", 7))
        }
        "opencarnivaltwo.getOpenAchieve" => {
            ctx.read_profile(|p| build_open_carnival_achieve_value(p, "open_carnival_2", 14))
        }
        "opencarnivalthree.getOpenAchieve" => {
            ctx.read_profile(|p| build_open_carnival_achieve_value(p, "open_carnival_3", 30))
        }
        "festivalActivity.getInfo" => ctx.read_profile(build_festival_activity_info_value),
        "activityAnniversary6Boss.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "act_anniv6_boss");
            vmap!(
                "defeat_num" => obj_u64(&st, "defeat_num", 0) as i32,
                "buy_num" => obj_u64(&st, "buy_num", 0) as i32,
                "va_copy" => vmap!(
                    "va_cur_hp" => vmap!("1" => 1_000_000),
                    "va_max_hp" => vmap!("1" => 1_000_000),
                    "va_player_extra" => Value::empty_array(),
                ),
            )
        }),
        "activityDream.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "act_dream");
            vmap!(
                "curReward" => obj_u64(&st, "curReward", 1).max(1) as i32,
                "curStatus" => obj_u64(&st, "curStatus", 0) as i32,
            )
        }),
        "activityHunShiXiLianAct.getInfo" => {
            ctx.read_profile(|p| build_xilian_act_info_value(p, "act_hunshi_xilian"))
        }
        "activityCounsellorXiLian.getInfo" | "activityCounsellorXiLian.getTaskAndAchList" => {
            ctx.read_profile(|p| build_xilian_act_info_value(p, "act_counsellor_xilian"))
        }
        "activityHunShiXiLianAct.getRankList" | "activityCounsellorXiLian.getRankList" => {
            ctx.read_profile(|_p| {
                vmap!(
                    "my_rank" => 1,
                    "my_score" => 0,
                    "rank_list" => Value::empty_array(),
                    "soul_power_list" => Value::empty_array(),
                    "strategy_rank_list" => Value::empty_array(),
                )
            })
        }
        "activityRechargeGiftDraw.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "act_recharge_gift_draw");
            let saved_gifts = obj_nested(&st, "gift_list");
            let saved_status = obj_nested(&st, "reward_status");
            let gift_list = Value::map((1..=30u32).map(|i| {
                let k = i.to_string();
                (k.clone(), Value::Int(obj_u64(&saved_gifts, &k, 1).max(1) as i32))
            }));
            let reward_status = Value::map((1..=30u32).map(|i| {
                let k = i.to_string();
                (k.clone(), Value::Int(obj_u64(&saved_status, &k, 1).max(1) as i32))
            }));
            let saved_digits = obj_nested(&st, "digit");
            let digit_map = Value::map((1..=30u32).map(|i| {
                let k = i.to_string();
                let d_str = saved_digits
                    .get(&k)
                    .and_then(PlayerJson::as_str)
                    .map(ToOwned::to_owned)
                    .unwrap_or_else(|| format!("{:04}", 1000 + i));
                (k, Value::String(d_str))
            }));
            let reward_list = Value::map((1..=30u32).map(|i| (i.to_string(), Value::empty_array())));
            vmap!(
                "daily_box" => obj_u64(&st, "daily_box", 1).max(1) as i32,
                "server_list" => vmap!(p.server_id.to_string() => format!("S161.Võ Xương ({})", p.group_id)),
                "gift_list" => gift_list,
                "digit" => digit_map,
                "reward_status" => reward_status,
                "reward_list" => reward_list,
            )
        }),
        "activityActiveCelebration.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "act_active_celebration");
            let free_saved = obj_nested(&st, "freeReward");
            let rech_saved = obj_nested(&st, "rechargeReward");
            let free_rw = Value::map((1..=35u32).map(|i| {
                let k = i.to_string();
                (k.clone(), Value::Int(obj_u64(&free_saved, &k, 0) as i32))
            }));
            let rech_rw = Value::map((1..=35u32).map(|i| {
                let k = i.to_string();
                (k.clone(), Value::Int(obj_u64(&rech_saved, &k, 0) as i32))
            }));
            vmap!(
                "recharge" => obj_u64(&st, "recharge", 0) as i32,
                "activePoint" => obj_u64(&st, "activePoint", 0) as i32,
                "freeReward" => free_rw,
                "rechargeReward" => rech_rw,
            )
        }),
        "activityTopAnimalRecharge.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "act_top_animal_recharge");
            let saved = obj_nested(&st, "recharge");
            let rech_map = Value::map((1..=30u32).map(|i| {
                let k = i.to_string();
                (k.clone(), Value::Int(obj_u64(&saved, &k, 0) as i32))
            }));
            vmap!("ret" => "ok", "recharge" => rech_map)
        }),
        "levelRecharge.getInfo" => {
            ctx.read_profile(|p| player_json_to_amf3(&PlayerJson::Object(get_sub_obj(p, "level_recharge"))))
        }
        "activityDailyFundDraw.getChargeInfo" => {
            ctx.read_profile(|p| nested_amf(&get_sub_obj(p, "act_daily_fund_draw"), "charge_buy_list"))
        }
        "growUp.getInfo" => ctx.read_profile(|p| json_u32_array_to_amf(get_sub_obj(p, "grow_up").get("claimed"))),
        "firstGift.getRechargeGold" => ctx.read_profile(|p| u64_to_amf3(p.gold_recharge_accum_all)),
        "growth.getInfo" => ctx.read_profile(|p| {
            let gr = get_sub_obj(p, "growth_fund");
            let is_buy = obj_u64(&gr, "is_buy", 0) as i32;
            vmap!("userNum" => 500 + is_buy, "is_buy" => is_buy, "va_gold" => nested_amf(&gr, "va_gold"), "va_benefit" => nested_amf(&gr, "va_benefit"))
        }),
        "growth.getNum" => ctx.read_profile(|p| Value::Int(500 + obj_u64(&get_sub_obj(p, "growth_fund"), "is_buy", 0) as i32)),
        "firstWeek.getInfo" => ctx.read_profile(|p| {
            let fw = get_sub_obj(p, "first_week");
            let def_open = if p.gold_recharge_accum_all >= 2_000 { p.create_time.max(1) } else { 0 };
            vmap!("open_time" => obj_u64(&fw, "open_time", def_open), "va_reward" => nested_amf(&fw, "va_reward"))
        }),
        "crossGuildWar.getBaseInfo" => {
            let prev = ctx.store.is_tm_scope();
            let has_tm = ctx.store.get_main_player(ctx.uid).is_some_and(|mp| mp.tm_profile.is_some());
            if ctx.is_tm && has_tm {
                ctx.store.set_tm_scope(true);
            } else if !ctx.is_tm {
                ctx.store.set_tm_scope(false);
            }
            let out = ctx.read_profile(|p| {
                let buy_info = player_json_to_amf3(&PlayerJson::Object(get_sub_obj(p, "super_map_direct")));
                vmap!(
                    "status" => 1,
                    "stage" => 1,
                    "buy_item_num" => buy_info.clone(),
                    "itemBuyNum" => buy_info.clone(),
                    "buy_info" => buy_info,
                    "guild_gift" => Value::empty_array(),
                )
            });
            ctx.store.set_tm_scope(prev);
            out
        }
        "crossServerRobGrain.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "cross_rob_grain");
            let r1 = obj_u64(&st, "recharge_1", 0) as i32;
            vmap!(
                "cross_guild_uid" => 0,
                "cross_guild_position" => 0,
                "new_cart_quality" => 1,
                "self_cart" => Value::empty_array(),
                "group_cart" => Value::empty_array(),
                "fast_cart" => Value::empty_array(),
                "last_refresh_time" => 0,
                "last_rob_time" => 0,
                "recharge_info" => vmap!("1" => r1),
                "self_refresh_num" => 0,
                "multiple_refresh_num" => 0,
                "refresh" => 0,
                "self_trans_num" => 0,
                "group_trans_num" => 0,
                "fast_self_trans_num" => obj_u64(&st, "fast_self_trans_num", 0) as i32,
                "fast_group_trans_num" => 0,
                "goon_num" => 0,
                "passenger_num" => 0,
                "loot_num" => 0,
                "help_loot_num" => 0,
                "treasure_group_trans_num" => 0,
                "treasure_passenger_num" => 0,
                "treasure_cart" => Value::empty_array(),
                "passenger_treasure_cart" => Value::empty_array(),
                "card_end_time" => u64_to_amf3(obj_u64(&st, "card_end_time", 0)),
                "card_daily_reward" => obj_bool(&st, "card_daily_reward", false),
            )
        }),
        "activityForwardPurchase.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "act_forward_purchase");
            let start_ts = obj_u64(&st, "system_start_time", now_ts.saturating_sub(3_600));
            vmap!(
                "ret" => "ok",
                "system_start_time" => u64_to_amf3(start_ts),
                "va_buy" => nested_amf(&st, "va_buy"),
                "voucher" => nested_amf(&st, "voucher"),
            )
        }),
        "activityTimeLimitGift.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "act_time_limit_gift");
            let slots_saved = obj_nested(&st, "slots");
            let open_ts = now_ts.saturating_sub(3_600);
            let over_ts = now_ts.saturating_add(7 * 86_400);
            let mut items = Vec::with_capacity(6);
            for cfg_idx in 1..=2u32 {
                for rech_idx in 1..=3u32 {
                    let sk = format!("{cfg_idx}_{rech_idx}");
                    let slot = obj_nested(&slots_saved, &sk);
                    items.push(vmap!(
                        "cfg_index" => cfg_idx as i32,
                        "recharge_index" => rech_idx as i32,
                        "open_time" => u64_to_amf3(obj_u64(&slot, "open_time", open_ts)),
                        "over_time" => u64_to_amf3(obj_u64(&slot, "over_time", over_ts)),
                        "recharge_time" => u64_to_amf3(obj_u64(&slot, "recharge_time", 0)),
                        "recv_time" => u64_to_amf3(obj_u64(&slot, "recv_time", 0)),
                        "recv_over_time" => u64_to_amf3(obj_u64(&slot, "recv_over_time", 0)),
                    ));
                }
            }
            Value::dense_array(items)
        }),
        "activityAllServerGift.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "act_all_server_gift");
            let saved_buy = obj_nested(&st, "buy");
            let saved_all = obj_nested(&st, "all_buy_num");
            let buy_map = Value::map((1..=7u32).map(|d| {
                let k = d.to_string();
                (k.clone(), Value::Int(obj_u64(&saved_buy, &k, 0) as i32))
            }));
            let all_map = Value::map((1..=7u32).map(|d| {
                let k = d.to_string();
                (k.clone(), Value::Int(obj_u64(&saved_all, &k, 10) as i32))
            }));
            vmap!(
                "free" => nested_amf(&st, "free"),
                "all_buy_reward" => nested_amf(&st, "all_buy_reward"),
                "all_buy_limit_reward" => nested_amf(&st, "all_buy_limit_reward"),
                "buy" => buy_map,
                "task" => nested_amf(&st, "task"),
                "all_buy_num" => all_map,
            )
        }),
        "halidomCollection.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "halidom_idle");
            vmap!(
                "halidom_list" => nested_amf(&st, "halidom_list"),
                "fast_recv" => obj_u64(&st, "fast_recv", 1) as i32,
                "card_end_time" => u64_to_amf3(obj_u64(&st, "card_end_time", 0)),
                "card_daily_reward" => obj_bool(&st, "card_daily_reward", false),
                "last_recv_time" => u64_to_amf3(obj_u64(&st, "last_recv_time", now_ts.saturating_sub(3_600))),
                "cur_reward" => Value::empty_array(),
                "last_calcu_time" => u64_to_amf3(obj_u64(&st, "last_calcu_time", now_ts)),
            )
        }),
        "CGClanBattle.getBaseInfo" | "CGClanBattle.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "cg_clan_battle");
            let eff_gid = if p.guild_id > 0 { p.guild_id } else { 10_001 };
            vmap!(
                "crossGuildId" => eff_gid as i32,
                "guildServerId" => p.server_id as i32,
                "guildName" => format!("Kestrel_{eff_gid}"),
                "guildIcon" => 1,
                "matchServerId" => p.server_id as i32,
                "matchName" => "RivalClan",
                "matchGuildId" => (eff_gid + 1) as i32,
                "matchIcon" => 2,
                "selfScoreTheme" => obj_u64(&st, "self_score", 100) as i32,
                "allThemeScore" => nested_amf(&st, "allThemeScore"),
                "scoreReward" => nested_amf(&st, "scoreReward"),
                "rechargeInfo" => nested_amf(&st, "rechargeInfo"),
                "mvpInfo" => Value::empty_array(),
                "achiInfo" => nested_amf(&st, "achiInfo"),
            )
        }),
        "onlineFestival.getInfo" | "onlineFestivalReset.getInfo" => {
            let key = if m.starts_with("onlineFestivalReset") { "online_festival_reset" } else { "online_festival" };
            ctx.read_profile(|p| {
                let recv_arr: Vec<Value> = obj_nested(&get_sub_obj(p, key), "received")
                    .iter()
                    .filter_map(|(k, v)| (v.as_bool() == Some(true)).then(|| k.parse::<i32>().ok().map(Value::Int)).flatten())
                    .collect();
                vmap!("online_time" => p.online_accum_time, "received" => Value::dense_array(recv_arr))
            })
        }
        "activityDailyRecharge2.getInfo" => ctx.read_profile(|p| {
            let m2 = get_sub_obj(p, "daily_recharge2");
            let buy_info = if obj_u64(&m2, "day_bucket", u64::MAX) == now_ts / 86_400 {
                nested_amf(&m2, "buy_info")
            } else {
                Value::empty_array()
            };
            vmap!("buyInfo" => buy_info)
        }),
        "vipBenefit.getBenefitInfo" => ctx.read_profile(|p| {
            let vb = get_sub_obj(p, "vip_benefit");
            let daily = if obj_u64(&vb, "day_bucket", u64::MAX) == now_ts / 86_400 {
                json_u32_array_to_amf(vb.get("daily"))
            } else {
                Value::empty_array()
            };
            vmap!(
                "daily" => daily,
                "weekly" => json_u32_array_to_amf(vb.get("weekly")),
                "weekGift" => vmap!("time" => now_ts, "buyInfo" => nested_amf(&vb, "week_gift_buy")),
            )
        }),
        "dailyDiscount.getInfo" => ctx.read_profile(|p| NormalizedDailyState::load(p, now_ts).to_get_info_value()),
        "activityQuarter.getInfo" => ctx.read_profile(|p| build_quarter_info_value(p, now_ts)),
        "sign.getInfo" | "sign.getSignInfo" | "sign.getNormalInfo" => ctx.read_profile(|p| build_sign_info_value(p, now_ts)),
        "monthCard.getInfo" => ctx.read_profile(|p| build_month_card_info_value(p, now_ts)),
        "consume.getInfo" => ctx.read_profile(build_consume_info_value),
        "recharge.getInfo" | "activityRecharge2.getInfo" => ctx.read_profile(build_accum_recharge_value),
        "activityRechargeReward.getInfo" | "activityRechargeReward2.getInfo" | "activityRechargeRewardNew.getInfo" | "activitySingleRecharge.getInfo" => {
            ctx.read_profile(build_single_recharge_value)
        }
        "activityActiveTaskShop.getShopInfo" | "activityActiveTaskShop.getInfo" => ctx.read_profile(build_active_task_shop_shop_info),
        "activity8Years.getInfo" => ctx.read_profile(|p| build_eight_years_info(p, now_ts)),
        "allActivity.getActivityInfo" => ctx.read_profile(|p| {
            vmap!(
                "activity_groupon" => Value::empty_array(),
                "activity_login_reward" => eval_field_map(p, &get_sub_obj(p, "login_reward"), now_ts, LOGIN_REWARD_FIELDS),
                "activity_recharge" => build_accum_recharge_value(p),
                "activity_recharge_reward" => build_single_recharge_value(p),
                "activity_consume" => build_consume_info_value(p),
                "activity_month_fund" => eval_field_map(p, &get_sub_obj(p, "month_fund"), now_ts, MONTH_FUND_FIELDS),
                "activity_week_fund" => eval_field_map(p, &get_sub_obj(p, "week_fund"), now_ts, WEEK_FUND_FIELDS),
            )
        }),
        "timeLimitRecharge.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "time_limit_recharge");
            let get_info = obj_nested(&st, "get_info");
            let recv_info = obj_nested(&st, "recieve_info");
            Value::map((1..=20u32).map(|id| {
                let k = id.to_string();
                let def_rech = u64::from(id == 1);
                (
                    k.clone(),
                    vmap!(
                        "recharge_num" => obj_u64(&get_info, &k, def_rech) as i32,
                        "recieve_num" => obj_u64(&recv_info, &k, 0) as i32,
                    ),
                )
            }))
        }),
        "juBaoPen.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "ju_bao_pen");
            let gold_num = obj_u64(&st, "gold_num", p.gold_recharge_accum_all / 10);
            vmap!(
                "gold_num" => u64_to_amf3(gold_num),
                "va_time" => nested_amf(&st, "va_time"),
                "va_reward" => nested_amf(&st, "va_reward"),
            )
        }),
        "activityRechargeCustomize.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "act_recharge_customize");
            vmap!(
                "get_info" => nested_amf(&st, "get_info"),
                "num_info" => nested_amf(&st, "num_info"),
                "reward_info" => nested_amf(&st, "reward_info"),
            )
        }),
        "activitySixYearFund.getInfo" => ctx.read_profile(|p| {
            let st = get_sub_obj(p, "six_year_fund");
            vmap!(
                "recharge" => nested_amf(&st, "recharge"),
                "rewardRecInfo" => nested_amf(&st, "rewardRecInfo"),
                "recAllBuyReward" => obj_bool(&st, "recAllBuyReward", false),
            )
        }),
        "activitytask.getInfo"
        | "activitySignInJoy.getInfo"
        | "activityFestivalReturn.getInfo"
        | "activitySevenStar.getInfo"
        | "activityAnniversary6SignIn.getInfo" => {
            let prefix = m.split('.').next().unwrap_or(m);
            ctx.read_profile(|p| {
                vmap!("ret" => "ok", "claimed" => nested_amf(&get_sub_obj(p, "rotating_event_state"), prefix))
            })
        }
        _ => None,
    }
}

// ============================================================================
// Declarative Duplicate-Guarded Bucket Claim Table
// ============================================================================

struct BucketClaimSpec {
    methods: &'static [&'static str],
    state_key: &'static str,
    bucket: &'static str, // "" means top-level keys inside `state_key`
    store_bool: bool,
    ret_map: bool,
    id_offset: u32,
    allow_str_key: bool,
    reward: &'static [Triplet],
}

const BUCKET_CLAIM_SPECS: &[BucketClaimSpec] = &[
    BucketClaimSpec {
        methods: &["superSign.receiveAccReward", "superCheckin.fetchReward"],
        state_key: "super_sign", bucket: "acc_claimed", store_bool: true, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 2)],
    },
    BucketClaimSpec {
        methods: &["activityLimit.getReward"],
        state_key: "act_limit", bucket: "received", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 150), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityRechargeDouble.receiveReward"],
        state_key: "act_recharge_double", bucket: "received", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 200), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityRechargeGift.receiveRechargeGift"],
        state_key: "act_recharge_gift", bucket: "received", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["activityDoubleGift.useVoucher"],
        state_key: "act_double_gift", bucket: "vouchers", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 150), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityHeroesTreasure.receiveRechargeRewards"],
        state_key: "act_heroes_treasure", bucket: "recharge", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 150), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityHeroesTreasure.receiveTaskRewards"],
        state_key: "act_heroes_treasure", bucket: "task", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 150), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityPowerWheel.exchangeBox"],
        state_key: "act_power_wheel", bucket: "va_box", store_bool: false, ret_map: false, id_offset: 1, allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["newYearGift.getBoxReward"],
        state_key: "act_new_year_gift", bucket: "box_info", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: true,
        reward: &[(2, 0, 200), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["newYearGift.newYearGiftCode"],
        state_key: "act_new_year_gift", bucket: "recive_info", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: true,
        reward: &[(2, 0, 200), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityFestivalValentine.receiveBoxReward"],
        state_key: "act_festival_valentine", bucket: "va_box", store_bool: false, ret_map: true, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["activityHeroGift.receiveGift"],
        state_key: "act_hero_gift", bucket: "gottenReward", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 200), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityRareTreasure.receiveReward"],
        state_key: "act_rare_treasure", bucket: "received", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["activityRareTreasure.exchangeByRecharge"],
        state_key: "act_rare_treasure", bucket: "exchange_recharge", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["levelRecharge.getReward"],
        state_key: "level_recharge", bucket: "", store_bool: false, ret_map: false, id_offset: 0, allow_str_key: false,
        reward: &[(2, 0, 300), (4, 22_102, 5)],
    },
];

fn try_handle_bucket_claim(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let spec = BUCKET_CLAIM_SPECS.iter().find(|s| s.methods.contains(&m))?;
    let k = if spec.allow_str_key {
        req.args
            .first()
            .and_then(|v| v.as_str().map(ToOwned::to_owned).or_else(|| v.as_i64().map(|n| n.to_string())))
            .unwrap_or_else(|| "1".to_string())
    } else if spec.store_bool {
        match parse_optional_positive_u32(arg_val(req, 0), "invalid_acc_id") {
            Ok(opt) => opt.unwrap_or(1).to_string(),
            Err(code) => return rpc_err(code),
        }
    } else if spec.id_offset > 0 {
        let base = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as u32;
        (base + spec.id_offset).to_string()
    } else {
        let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
        rid.to_string()
    };
    let now_ts = ctx.now_ts;
    ctx.mutate_sync(
        |p| {
            let mut st = get_sub_obj(p, spec.state_key);
            if spec.bucket.is_empty() {
                if st.contains_key(&k) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                st.insert(k, PlayerJson::from(1u32));
            } else {
                let mut sub = obj_nested(&st, spec.bucket);
                let dup = if spec.store_bool {
                    sub.get(&k).and_then(PlayerJson::as_bool) == Some(true)
                } else {
                    sub.contains_key(&k)
                };
                if dup {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                sub.insert(k, if spec.store_bool { PlayerJson::Bool(true) } else { PlayerJson::from(1u32) });
                st.insert(spec.bucket.into(), PlayerJson::Object(sub));
            }
            set_sub_obj(p, spec.state_key, st);
            Ok((grant_triplets(p, spec.reward, now_ts)?.0, ()))
        },
        |_, ()| if spec.ret_map { vmap!("ret" => "ok") } else { Value::String("ok".into()) },
    )
}

// ============================================================================
// Universal 1-Click `pay.instantBuy` (`tmPay.instantBuy`) Parser & Executor
// ============================================================================

struct InstantBuyParams {
    pay_id: u32,
    pay_price: u64,
    pay_type: String,
    buy_type: u32,
    item_id: u32,
    row_vip_exp: Option<u64>,
    row_base_reward: Option<u64>,
    row_extra_reward: Option<u64>,
    row_first_reward: Option<u64>,
    row_days: Option<u64>,
    row_daily_reward: Option<u64>,
    row_triplets: Vec<Triplet>,
}

fn parse_u64_field(v: Option<&Value>) -> Option<u64> {
    v.and_then(val_as_i64_loose).filter(|&n| n >= 0).map(|n| n as u64)
}

fn parse_u32_field(v: Option<&Value>) -> Option<u32> {
    v.and_then(val_as_i64_loose).and_then(|n| u32::try_from(n).ok())
}

fn parse_triplets_from_value(v: Option<&Value>) -> Vec<Triplet> {
    let Some(Value::Array { dense, .. }) = v else { return Vec::new() };
    dense
        .iter()
        .filter_map(|entry| {
            let Value::Array { dense: tr, .. } = entry else { return None };
            if tr.len() < 3 {
                return None;
            }
            let (pt, tid, qty) = (
                val_as_i64_loose(&tr[0]).unwrap_or(0),
                val_as_i64_loose(&tr[1]).unwrap_or(0),
                val_as_i64_loose(&tr[2]).unwrap_or(0),
            );
            (pt > 0 && qty > 0 && tid >= 0)
                .then(|| Some((u32::try_from(pt).ok()?, u32::try_from(tid).ok()?, qty as u64)))
                .flatten()
        })
        .collect()
}

fn parse_instant_buy_params(req: &RpcRequest) -> InstantBuyParams {
    let map_opt = req.args.first().or_else(|| req.arg_zero()).or(req.raw_args.as_ref());
    let get_f = |k: &str| map_opt.and_then(|m| m.get_field(k));

    let mut pay_id = parse_u32_field(get_f("pay_id")).unwrap_or(0);
    let pay_price = parse_u64_field(get_f("pay_price")).or_else(|| parse_u64_field(get_f("consume_money"))).unwrap_or(0);
    let pay_type = get_f("pay_type")
        .or_else(|| get_f("price_type"))
        .and_then(|v| v.as_str().map(ToOwned::to_owned).or_else(|| v.as_i64().map(|n| format!("{n:02}"))))
        .unwrap_or_else(|| "00".to_string());
    let mut buy_type = parse_u32_field(get_f("buy_type")).unwrap_or(0);
    let mut item_id = parse_u32_field(get_f("item_id")).unwrap_or(0);

    if let Some(extra) = get_f("extra_data") {
        match extra {
            Value::Array { dense, .. } if pay_type == "05" => {
                if item_id == 0 { item_id = parse_u32_field(dense.first()).unwrap_or(0); }
                if pay_id == 0 { pay_id = parse_u32_field(dense.get(1)).unwrap_or(0); }
            }
            Value::Array { dense, .. } => {
                if buy_type == 0 { buy_type = parse_u32_field(dense.first()).unwrap_or(0); }
                if item_id == 0 { item_id = parse_u32_field(dense.get(1)).unwrap_or(0); }
                if pay_id == 0 { pay_id = parse_u32_field(dense.get(2)).unwrap_or(0); }
            }
            _ => {
                if item_id == 0 { item_id = parse_u32_field(Some(extra)).unwrap_or(0); }
            }
        }
    }

    let pay_row = get_f("pay_row");
    let row_f = |k: &str| pay_row.and_then(|r| r.get_field(k));
    if pay_id == 0 {
        pay_id = parse_u32_field(row_f("id")).unwrap_or(0);
    }
    let row_vip_exp = parse_u64_field(row_f("vip_exp"))
        .or_else(|| parse_u64_field(row_f("goldprice")))
        .or_else(|| parse_u64_field(row_f("charge_num")));
    let row_base_reward = parse_u64_field(row_f("base_reward")).or_else(|| parse_u64_field(row_f("gold")));
    let row_triplets = ["reward", "rewards", "buy_reward", "charge_reward_content", "item_id_num"]
        .into_iter()
        .map(|k| parse_triplets_from_value(row_f(k).or_else(|| get_f(k))))
        .find(|v| !v.is_empty())
        .unwrap_or_default();

    InstantBuyParams {
        pay_id,
        pay_price,
        pay_type,
        buy_type,
        item_id,
        row_vip_exp,
        row_base_reward,
        row_extra_reward: parse_u64_field(row_f("extra_reward")),
        row_first_reward: parse_u64_field(row_f("first_reward")),
        row_days: parse_u64_field(row_f("days")),
        row_daily_reward: parse_u64_field(row_f("daily_reward")),
        row_triplets,
    }
}

fn vnd_or_rmb_to_nb(price: u64) -> u64 {
    match price {
        0 => 60,
        5_000 => 10,
        9_000 => 20,
        19_000..=29_000 => 60,
        45_000..=55_000 => 120,
        90_000..=110_000 => 240,
        190_000..=210_000 => 480,
        240_000..=260_000 => 600,
        340_000..=360_000 => 880,
        490_000..=520_000 => 1_280,
        590_000..=620_000 => 1_500,
        790_000..=820_000 => 2_000,
        990_000..=1_050_000 => 2_500,
        1_490_000..=1_550_000 => 3_880,
        1_990_000..=2_400_000 => 5_800,
        p if p >= 1_000 => (p.saturating_mul(25) / 10_000).max(10),
        rmb => rmb.saturating_mul(10).max(10),
    }
}

fn resolve_instant_buy_nb(params: &InstantBuyParams, is_tm: bool) -> u64 {
    if params.pay_type == "05" {
        if let Some(&(_, coins, _, _)) = DIANQUAN_ROWS.iter().find(|&&(id, _, and_id, ios_id)| {
            id == params.item_id || and_id == params.pay_id || ios_id == params.pay_id
        }) {
            return coins.max(10);
        }
    }
    if params.pay_type == "04" {
        match params.buy_type {
            4 => {
                if let Some(gp) = ACT_DAILY_ROWS.iter().find(|r| r.id == params.item_id).map(|r| r.goldprice).filter(|&g| g > 0) {
                    return gp;
                }
            }
            8 => return 5_800,
            10 if !is_tm => {
                if let Some(&(_, gp, _)) = RECHARGE_CURRENT_ROWS.iter().find(|&&(id, _, _)| id == params.item_id) {
                    return gp;
                }
            }
            10 | 27 => {
                if let Some(&(_, gp, _)) = TM_RECHARGE_CURRENT_ROWS.iter().find(|&&(id, _, _)| id == params.item_id) {
                    return gp;
                }
            }
            12 => {
                if let Some(r) = DAILY_RECHARGE2_ROWS.iter().find(|r| r.id == params.item_id) {
                    return r.goldprice;
                }
            }
            14 => {
                if let Some(&(_, _, nb, _, _)) = ACTIVE_TASK_SHOP_GIFTS.iter().find(|&&(id, _, _, _, _)| id == params.item_id).filter(|&&(_, _, nb, _, _)| nb > 0) {
                    return nb;
                }
            }
            21 => {
                if let Some(&(_, nb, _)) = EIGHT_YEARS_CHARGES.iter().find(|&&(id, _, _)| id == params.item_id).filter(|&&(_, nb, _)| nb > 0) {
                    return nb;
                }
            }
            32 => return 880,
            35..=42 => return params.pay_price.max(10),
            _ => {}
        }
    }
    params
        .row_vip_exp
        .filter(|&v| v > 0)
        .or_else(|| params.row_base_reward.filter(|&v| v > 0))
        .unwrap_or_else(|| vnd_or_rmb_to_nb(params.pay_price).max(10))
}

#[allow(clippy::too_many_arguments)]
pub fn try_handle_event_or_pay_rpc(
    store: &mut PlayerStore,
    gameplay: &mut GameplayEngine,
    data_store: &GameDataStore,
    uid: u64,
    req: &RpcRequest,
    m: &str,
    is_tm: bool,
    now_ts: u64,
) -> Option<Result<PlayerRpcSuccess, String>> {
    let now_i64 = now_ts as i64;
    let prev_tm_scope = store.is_tm_scope();
    let is_tm = is_tm || prev_tm_scope;
    let mut ctx = RpcCtx {
        store,
        gameplay,
        data_store,
        uid,
        is_tm,
        now_ts,
        now_i64,
    };

    if let Some(res) = try_handle_declarative_info(&mut ctx, m) {
        return Some(res);
    }
    if let Some(res) = try_handle_bucket_claim(&mut ctx, req, m) {
        return Some(res);
    }

    match m {
        "activity.getActivityConf" => rpc_ok(dto_to_amf3(&ctx.gameplay.events_db.build_activity_conf_dto(now_ts), false)),

        "ployGift.getInfo" | "tmPloyGift.getInfo" => {
            let has_tm = ctx
                .store
                .get_main_player(uid)
                .is_some_and(|mp| mp.tm_profile.is_some());
            if prev_tm_scope && !has_tm {
                return rpc_err("tm_user_not_created");
            }
            if has_tm {
                ctx.store.set_tm_scope(true);
                let out = ctx.read_profile(|p| {
                    let saved = p.va_config.get("tm_ploy_gift_buy_info").and_then(PlayerJson::as_object);
                    let buy_info: Vec<(String, Value)> = (1u32..=31)
                        .map(|id| {
                            let k = id.to_string();
                            let cnt = saved.and_then(|m| m.get(&k)).and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
                            (k, Value::Int(cnt))
                        })
                        .collect();
                    vmap!("buy_info" => Value::map(buy_info))
                });
                ctx.store.set_tm_scope(prev_tm_scope);
                out
            } else {
                let buy_info: Vec<(String, Value)> = (1u32..=31)
                    .map(|id| (id.to_string(), Value::Int(0)))
                    .collect();
                rpc_ok(vmap!("buy_info" => Value::map(buy_info)))
            }
        }

        "activityWeekGift.getInfo" => ctx.mutate_quiet(|p| {
            let lv = p.level.max(1);
            let wg = ensure_week_gift_state(p, now_ts);
            Ok(build_week_gift_info_value(&wg, lv))
        }),

        "multipleFunds.getInfo" => {
            let fund_type = match parse_optional_positive_u32(arg_val(req, 0), "invalid_fund_type") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=4).contains(&fund_type) {
                return rpc_err("invalid_fund_type");
            }
            ctx.read_profile(|p| {
                let mf = get_sub_obj(p, "multiple_funds");
                Value::map((1..=6u32).map(|stage| {
                    (
                        stage.to_string(),
                        vmap!(
                            "is_recharge" => obj_u64(&mf, &format!("{fund_type}_{stage}_recharged"), 0) as i32,
                            "va_free_info" => nested_amf(&mf, &format!("{fund_type}_{stage}_free")),
                            "va_recharge_info" => nested_amf(&mf, &format!("{fund_type}_{stage}_rech")),
                        ),
                    )
                }))
            })
        }

        // ====================================================================
        // Universal 1-Click `[tm]pay.instantBuy`
        // ====================================================================
        "pay.instantBuy" => {
            let params = parse_instant_buy_params(req);
            let has_tm = ctx
                .store
                .get_main_player(uid)
                .is_some_and(|mp| mp.tm_profile.is_some());
            let req_is_tm_pay = req.method.starts_with("tm");
            let effective_is_tm = req_is_tm_pay || matches!(params.buy_type, 23 | 26 | 27 | 31);
            let target_tm_scope = effective_is_tm && has_tm;
            ctx.store.set_tm_scope(target_tm_scope);
            let gold_equiv = resolve_instant_buy_nb(&params, effective_is_tm).max(1);
            let mut delta = BagDelta::new();
            let mut summoned_hids = Vec::new();
            let mut module_pushes = Vec::new();
            let mut show_gain_popup = false;
            let mut granted_triplets: Vec<Triplet> = Vec::new();
            let mut unlocked_tm_high_fund = false;
            let mut paid_tm_trader_gift: Option<u32> = None;
            let mut soul_stone_pay: Option<(u32, u64)> = None;
            let mut top_animal_pay: Option<(u32, u64)> = None;

            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                record_full_recharge_with_festivals(p, gold_equiv, now_ts);
                let mut apply_rw = |p: &mut PlayerProfile, rw: &[Triplet]| -> Result<(), PlayerError> {
                    let (d, hids) = grant_triplets(p, rw, now_ts)?;
                    delta.merge(d);
                    summoned_hids.extend(hids);
                    granted_triplets.extend_from_slice(rw);
                    Ok(())
                };

                match params.pay_type.as_str() {
                    "01" | "02" => {
                        let slot = if params.pay_type == "02" { 2u32 } else { 1u32 };
                        let actual_card_id = if params.pay_id >= 1_000 {
                            params.pay_id
                        } else if slot == 2 {
                            1_213
                        } else {
                            1_210
                        };
                        let days = params.row_days.unwrap_or(if slot == 2 { 3_650 } else { 30 });
                        let daily_rw = params.row_daily_reward.unwrap_or(if slot == 2 { 200 } else { 150 });
                        let base_nb = params.row_base_reward.unwrap_or(gold_equiv);
                        if base_nb > 0 {
                            p.grant_currency(CurrencyType::Gold, base_nb, now_ts);
                            granted_triplets.push((2, 0, base_nb));
                        }
                        module_pushes.push(activate_month_card(p, slot, actual_card_id, days, daily_rw, effective_is_tm, now_ts));
                    }
                    "05" => {
                        let (dq_id, coins) = DIANQUAN_ROWS
                            .iter()
                            .find(|&&(id, _, and_id, ios_id)| id == params.item_id || and_id == params.pay_id || ios_id == params.pay_id)
                            .map_or((params.item_id.max(1), gold_equiv), |&(id, c, _, _)| (id, c));
                        p.grant_currency(
                            if effective_is_tm { CurrencyType::TimeMachineVoucherCoin } else { CurrencyType::VoucherCoin },
                            coins,
                            now_ts,
                        );
                        granted_triplets.push((if effective_is_tm { 99 } else { 87 }, 0, coins));
                        module_pushes.push(S2cEnvelope::push("voucher.recharge", vmap!("id" => dq_id as i32)).with_time(now_i64));
                    }
                    "04" => {
                        let target_id = params.item_id.max(1);
                        let push_normal = |cb: &str, id: u32| {
                            S2cEnvelope::push(cb, vmap!("id" => id as i32, "vipExp" => gold_equiv, "voucherNum" => 0)).with_time(now_i64)
                        };
                        match params.buy_type {
                            0 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv), (4, 16_012, 3)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_forward_purchase");
                                if obj_u64(&st, "system_start_time", 0) == 0 {
                                    st.insert("system_start_time".into(), PlayerJson::from(now_ts.saturating_sub(3_600)));
                                }
                                let mut va_buy = obj_nested(&st, "va_buy");
                                let tk = target_id.to_string();
                                let pk = params.pay_id.max(1).to_string();
                                let mut sub_map = obj_nested(&va_buy, &tk);
                                sub_map.insert(pk.clone(), PlayerJson::from(obj_u64(&sub_map, &pk, 0) + 1));
                                va_buy.insert(tk, PlayerJson::Object(sub_map));
                                st.insert("va_buy".into(), PlayerJson::Object(va_buy.clone()));
                                set_sub_obj(p, "act_forward_purchase", st);
                                module_pushes.push(
                                    S2cEnvelope::push(
                                        "activityForwardPurchase.updateForwardPurchase",
                                        vmap!(
                                            "vipExp" => gold_equiv,
                                            "reward" => triplets_to_amf3(&rw),
                                            "va_buy" => player_json_to_amf3(&PlayerJson::Object(va_buy)),
                                            "voucher" => false,
                                        ),
                                    )
                                    .with_time(now_i64),
                                );
                            }
                            4 => {
                                let (d, hids, push, trs) = fulfill_act_daily_purchase(p, target_id, gold_equiv, effective_is_tm, now_ts)?;
                                delta.merge(d);
                                summoned_hids.extend(hids);
                                module_pushes.push(push);
                                granted_triplets.extend(trs);
                            }
                            5 => {
                                let single_tr: Triplet = params
                                    .row_triplets
                                    .first()
                                    .copied()
                                    .unwrap_or((2, 0, gold_equiv));
                                apply_rw(p, &[single_tr])?;
                                let mut st = get_sub_obj(p, "act_double_gift");
                                let mut vouchers = obj_nested(&st, "vouchers");
                                vouchers.insert(target_id.to_string(), PlayerJson::from(1u32));
                                let integral_num = obj_u64(&st, "integral_num", 0).saturating_add(gold_equiv / 10).max(1);
                                let gold_num = obj_u64(&st, "gold_num", 0).saturating_add(gold_equiv);
                                st.insert("vouchers".into(), PlayerJson::Object(vouchers));
                                st.insert("integral_num".into(), PlayerJson::from(integral_num));
                                st.insert("gold_num".into(), PlayerJson::from(gold_num));
                                set_sub_obj(p, "act_double_gift", st);
                                let single_rw_amf = Value::dense_array(vec![
                                    Value::Int(single_tr.0 as i32),
                                    Value::Int(single_tr.1 as i32),
                                    u64_to_amf3(single_tr.2),
                                ]);
                                module_pushes.push(
                                    S2cEnvelope::push(
                                        "activityDoubleGift.pushNormalPay",
                                        vmap!(
                                            "exp" => gold_equiv,
                                            "index" => (target_id.saturating_sub(1)) as i32,
                                            "integral_num" => integral_num as i32,
                                            "gold_num" => u64_to_amf3(gold_num),
                                            "reward" => single_rw_amf,
                                            "voucher" => false,
                                        ),
                                    )
                                    .with_time(now_i64),
                                );
                            }
                            7 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv), (4, 16_012, 3)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_active_celebration");
                                st.insert("recharge".into(), PlayerJson::from(1u32));
                                st.insert("activePoint".into(), PlayerJson::from(obj_u64(&st, "activePoint", 100).max(100)));
                                set_sub_obj(p, "act_active_celebration", st);
                                module_pushes.push(
                                    S2cEnvelope::push(
                                        "activityActiveCelebration.update",
                                        vmap!("vipExp" => gold_equiv, "voucher" => false),
                                    )
                                    .with_time(now_i64),
                                );
                            }
                            11 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(4, 19_144, 5), (2, 0, gold_equiv)]
                                };
                                apply_rw(p, &rw)?;
                                soul_stone_pay = Some((target_id, gold_equiv));
                                module_pushes.push(
                                    S2cEnvelope::push(
                                        "activitySoulStoneRecruit.pushNormalPay",
                                        vmap!(
                                            "exp" => gold_equiv,
                                            "index" => target_id as i32,
                                            "rechargeNum" => p.gold_recharge_accum_all,
                                            "reward" => triplets_to_amf3(&rw),
                                            "voucherNum" => 0,
                                        ),
                                    )
                                    .with_time(now_i64),
                                );
                            }
                            12 => {
                                let row = DAILY_RECHARGE2_ROWS.iter().find(|r| r.id == target_id).unwrap_or(&DAILY_RECHARGE2_ROWS[0]);
                                apply_rw(p, row.reward)?;
                                let day_bucket = now_ts / 86_400;
                                let mut m2 = get_sub_obj(p, "daily_recharge2");
                                if obj_u64(&m2, "day_bucket", u64::MAX) != day_bucket {
                                    m2.clear();
                                    m2.insert("day_bucket".into(), PlayerJson::from(day_bucket));
                                }
                                let mut bi = obj_nested(&m2, "buy_info");
                                let k = row.id.to_string();
                                bi.insert(k.clone(), PlayerJson::from(obj_u64(&bi, &k, 0) + 1));
                                m2.insert("buy_info".into(), PlayerJson::Object(bi));
                                set_sub_obj(p, "daily_recharge2", m2);
                                let cb = if effective_is_tm { "tmActivityDailyRecharge2.update" } else { "activityDailyRecharge2.update" };
                                module_pushes.push(
                                    S2cEnvelope::push(cb, vmap!("id" => row.id as i32, "reward" => triplets_to_amf3(row.reward), "vipExp" => gold_equiv, "voucher" => false, "voucherNum" => 0))
                                        .with_time(now_i64),
                                );
                            }
                            13 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv), (4, 16_012, 3)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_daily_fund_draw");
                                let mut buys = obj_nested(&st, "charge_buy_list");
                                let k = target_id.to_string();
                                buys.insert(k.clone(), PlayerJson::from(obj_u64(&buys, &k, 0) + 1));
                                st.insert("charge_buy_list".into(), PlayerJson::Object(buys));
                                set_sub_obj(p, "act_daily_fund_draw", st);
                                module_pushes.push(push_normal("activityDailyFundDraw.pushNormalPay", target_id));
                            }
                            8 => {
                                activate_quarter_pass(p, now_ts);
                                let info = build_quarter_info_value(p, now_ts);
                                let cb = if effective_is_tm { "tmActivityQuarter.update" } else { "activityQuarter.update" };
                                module_pushes.push(S2cEnvelope::push(cb, vmap!("vipExp" => gold_equiv, "voucher" => false, "info" => info)).with_time(now_i64));
                            }
                            1 | 2 | 15 => {
                                let (state_k, cb, rw): (&str, &str, &[Triplet]) = match params.buy_type {
                                    1 => ("act_weekly", if effective_is_tm { "tmActivityWeekly.update" } else { "activityWeekly.update" }, &[(2, 0, 300), (4, 22_102, 5)]),
                                    2 => ("act_monthly", if effective_is_tm { "tmActivityMonthly.update" } else { "activityMonthly.update" }, &[(2, 0, 600), (4, 16_012, 5)]),
                                    _ => ("act_beauty", if effective_is_tm { "tmActivityBeauty.update" } else { "activityBeauty.update" }, &[(2, 0, 600), (4, 22_102, 5)]),
                                };
                                let (d, hids, push) = activate_card_pass(p, state_k, cb, gold_equiv, rw, now_ts)?;
                                delta.merge(d);
                                summoned_hids.extend(hids);
                                module_pushes.push(push);
                                granted_triplets.extend_from_slice(rw);
                            }
                            10 | 27 => {
                                let rows = if effective_is_tm { TM_RECHARGE_CURRENT_ROWS } else { RECHARGE_CURRENT_ROWS };
                                let &(prod_id, _, rw) = rows.iter().find(|&&(id, _, _)| id == target_id).unwrap_or(&rows[0]);
                                apply_rw(p, rw)?;
                                let mut sm = get_sub_obj(p, "super_map_direct");
                                let k = prod_id.to_string();
                                sm.insert(k.clone(), PlayerJson::from(obj_u64(&sm, &k, 0) + 1));
                                set_sub_obj(p, "super_map_direct", sm);
                                let cb = if effective_is_tm { "re.tmCrossGuildWar.buyUpdate" } else { "re.crossGuildWar.buyUpdate" };
                                module_pushes.push(
                                    S2cEnvelope::push(cb, vmap!("product_id" => prod_id as i32, "buy_num" => 1, "vip_exp" => gold_equiv, "voucher_num" => 0))
                                        .with_time(now_i64),
                                );
                                if prod_id == 3 {
                                    let gcb = if effective_is_tm { "re.tmCrossGuildWar.buyGuildGift" } else { "re.crossGuildWar.buyGuildGift" };
                                    module_pushes.push(
                                        S2cEnvelope::push(
                                            gcb,
                                            vmap!(
                                                "product_id" => 3,
                                                "gift_index" => 1,
                                                "server_id" => p.server_id as i32,
                                                "pid" => p.pid.clone(),
                                                "uname" => p.uname.clone(),
                                            ),
                                        )
                                        .with_time(now_i64),
                                    );
                                }
                            }
                            14 => {
                                let &(gid, _, _, _, rw) = ACTIVE_TASK_SHOP_GIFTS.iter().find(|&&(id, _, _, _, _)| id == target_id).unwrap_or(&ACTIVE_TASK_SHOP_GIFTS[1]);
                                apply_rw(p, rw)?;
                                let mut ats = get_sub_obj(p, "active_task_shop");
                                let mut act_shop = obj_nested(&ats, "active_shop");
                                let k = gid.to_string();
                                act_shop.insert(k.clone(), PlayerJson::from(obj_u64(&act_shop, &k, 0) + 1));
                                ats.insert("active_shop".into(), PlayerJson::Object(act_shop));
                                set_sub_obj(p, "active_task_shop", ats);
                                let cb = if effective_is_tm { "tmActivityActiveTaskShop.pushNormalPay" } else { "activityActiveTaskShop.pushNormalPay" };
                                module_pushes.push(S2cEnvelope::push(cb, vmap!("id" => gid as i32, "vipExp" => gold_equiv, "voucher" => 0)).with_time(now_i64));
                            }
                            16 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(89, 0, 50), (2, 0, gold_equiv)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_hunshi_xilian");
                                let mut gl = obj_nested(&st, "gift_list");
                                let k = target_id.to_string();
                                gl.insert(k.clone(), PlayerJson::from(obj_u64(&gl, &k, 0) + 1));
                                st.insert("gift_list".into(), PlayerJson::Object(gl));
                                set_sub_obj(p, "act_hunshi_xilian", st);
                                module_pushes.push(
                                    S2cEnvelope::push(
                                        "activityHunShiXiLianAct.pushNormalPay",
                                        vmap!("id" => target_id as i32, "vipExp" => gold_equiv, "voucher" => 0),
                                    )
                                    .with_time(now_i64),
                                );
                            }
                            17 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv), (4, 16_012, 3)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "cg_clan_battle");
                                let mut ri = obj_nested(&st, "rechargeInfo");
                                let k = target_id.to_string();
                                ri.insert(k.clone(), PlayerJson::from(obj_u64(&ri, &k, 0) + 1));
                                st.insert("rechargeInfo".into(), PlayerJson::Object(ri));
                                set_sub_obj(p, "cg_clan_battle", st);
                                module_pushes.push(
                                    S2cEnvelope::push(
                                        "activityClanBattle.buy",
                                        vmap!("id" => target_id as i32, "buy_num" => 1, "exp" => gold_equiv, "voucher_num" => 0),
                                    )
                                    .with_time(now_i64),
                                );
                            }
                            18 | 31 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "cross_rob_grain");
                                if target_id == 30 {
                                    st.insert("card_end_time".into(), PlayerJson::from(now_ts.saturating_add(7 * 86_400)));
                                    st.insert("card_daily_reward".into(), PlayerJson::Bool(false));
                                } else {
                                    st.insert("recharge_1".into(), PlayerJson::from(obj_u64(&st, "recharge_1", 0) + 1));
                                    st.insert("fast_self_trans_num".into(), PlayerJson::from(obj_u64(&st, "fast_self_trans_num", 0) + 1));
                                }
                                set_sub_obj(p, "cross_rob_grain", st);
                                let cb = if effective_is_tm {
                                    "tmCrossServerRobGrain.pushNormalPay"
                                } else {
                                    "crossServerRobGrain.pushNormalPay"
                                };
                                module_pushes.push(
                                    S2cEnvelope::push(cb, vmap!("id" => target_id as i32, "vipExp" => gold_equiv, "voucher" => 0))
                                        .with_time(now_i64),
                                );
                            }
                            19 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv), (4, 16_012, 3)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "clean_battle_boss");
                                let k = target_id.to_string();
                                let mut bn = obj_nested(&st, "buy_num");
                                bn.insert(k.clone(), PlayerJson::from(obj_u64(&bn, &k, 0) + 1));
                                let mut bg = obj_nested(&st, "buy_gift_info");
                                bg.insert(k.clone(), PlayerJson::from(obj_u64(&bg, &k, 0) + 1));
                                st.insert("buy_num".into(), PlayerJson::Object(bn));
                                st.insert("buy_gift_info".into(), PlayerJson::Object(bg));
                                set_sub_obj(p, "clean_battle_boss", st);
                                let cb = if effective_is_tm {
                                    "tmCrossGuildClanBattleBoss.buy"
                                } else {
                                    "CrossGuildClanBattleBoss.buy"
                                };
                                module_pushes.push(
                                    S2cEnvelope::push(cb, vmap!("id" => target_id as i32, "exp" => gold_equiv, "voucher_num" => 0))
                                        .with_time(now_i64),
                                );
                            }
                            20 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(91, 0, 50), (2, 0, gold_equiv)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_secret_edict");
                                let mut gi = obj_nested(&st, "gift_info");
                                let k = target_id.to_string();
                                gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
                                st.insert("gift_info".into(), PlayerJson::Object(gi));
                                st.insert("gift_buy_count".into(), PlayerJson::from(obj_u64(&st, "gift_buy_count", 0) + 1));
                                set_sub_obj(p, "act_secret_edict", st);
                                module_pushes.push(push_normal("activitySecretEdict.pushNormalPay", target_id));
                            }
                            21 => {
                                let &(cid, _, rw) = EIGHT_YEARS_CHARGES.iter().find(|&&(id, _, _)| id == target_id).unwrap_or(&EIGHT_YEARS_CHARGES[4]);
                                apply_rw(p, rw)?;
                                let mut ey = get_sub_obj(p, "eight_years");
                                let mut gi = obj_nested(&ey, "gift_info");
                                let k = cid.to_string();
                                gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
                                ey.insert("gift_info".into(), PlayerJson::Object(gi));
                                match cid {
                                    1 => { ey.insert("high_sign_unlocked".into(), PlayerJson::Bool(true)); }
                                    2 => { ey.insert("high_edict_unlocked".into(), PlayerJson::Bool(true)); }
                                    3 => { ey.insert("super_edict_unlocked".into(), PlayerJson::Bool(true)); }
                                    _ => {}
                                }
                                set_sub_obj(p, "eight_years", ey);
                                module_pushes.push(push_normal(if effective_is_tm { "tmActivity8Years.pushNormalPay" } else { "activity8Years.pushNormalPay" }, cid));
                            }
                            22 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv), (4, 16_012, 3)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_dream");
                                let cur = obj_u64(&st, "curReward", 1).max(1);
                                st.insert("curReward".into(), PlayerJson::from(cur + 1));
                                set_sub_obj(p, "act_dream", st);
                                module_pushes.push(push_normal("activityDream.update", target_id));
                            }
                            23 => {
                                if target_id == 30 {
                                    unlocked_tm_high_fund = true;
                                    p.grant_currency(CurrencyType::Gold, gold_equiv, now_ts);
                                    granted_triplets.push((2, 0, gold_equiv));
                                } else {
                                    paid_tm_trader_gift = Some(target_id);
                                    let rw = if !params.row_triplets.is_empty() { params.row_triplets.clone() } else { vec![(2, 0, gold_equiv)] };
                                    apply_rw(p, &rw)?;
                                }
                                module_pushes.push(push_normal("timeMachine.pushNormalPay", target_id));
                            }
                            24 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(101, 0, 50), (2, 0, gold_equiv)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_counsellor_xilian");
                                let charge_vnd = p.gold_recharge_accum_all.saturating_mul(400);
                                st.insert("charge_num".into(), PlayerJson::from(charge_vnd));
                                let cb = if target_id == 50 {
                                    st.insert("fund_high".into(), PlayerJson::Bool(true));
                                    "activityCounsellorXiLian.activityFundPay"
                                } else {
                                    let mut gl = obj_nested(&st, "gift_list");
                                    let k = target_id.to_string();
                                    gl.insert(k.clone(), PlayerJson::from(obj_u64(&gl, &k, 0) + 1));
                                    st.insert("gift_list".into(), PlayerJson::Object(gl));
                                    "activityCounsellorXiLian.pushNormalPay"
                                };
                                set_sub_obj(p, "act_counsellor_xilian", st);
                                module_pushes.push(
                                    S2cEnvelope::push(
                                        cb,
                                        vmap!(
                                            "id" => target_id as i32,
                                            "vipExp" => gold_equiv,
                                            "charge_num" => u64_to_amf3(charge_vnd),
                                            "voucherNum" => 0,
                                        ),
                                    )
                                    .with_time(now_i64),
                                );
                            }
                            26 => {
                                let db_rw = tm_ploy_gift_rewards(target_id);
                                let rw = if !db_rw.is_empty() {
                                    db_rw.to_vec()
                                } else if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv)]
                                };
                                apply_rw(p, &rw)?;
                                let mut buy_info = p.va_config.get("tm_ploy_gift_buy_info").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                                let k = target_id.to_string();
                                let prev = buy_info.get(&k).and_then(PlayerJson::as_i64).unwrap_or(0);
                                buy_info.insert(k, PlayerJson::from((prev + 1) as u64));
                                p.va_config.insert("tm_ploy_gift_buy_info".into(), PlayerJson::Object(buy_info));
                                module_pushes.push(push_normal("re.TMPloyGift.pushNormalPay", target_id));
                            }
                            28 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(102, 0, 50), (2, 0, gold_equiv)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_nine_years");
                                let mut gi = obj_nested(&st, "gift_info");
                                let k = target_id.to_string();
                                gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
                                st.insert("gift_info".into(), PlayerJson::Object(gi));
                                match target_id {
                                    1 => { st.insert("login_high".into(), PlayerJson::from(1u32)); }
                                    2 => { st.insert("login_rare".into(), PlayerJson::from(1u32)); }
                                    3 => {
                                        st.insert("login_high".into(), PlayerJson::from(1u32));
                                        st.insert("login_rare".into(), PlayerJson::from(1u32));
                                        st.insert("login_all".into(), PlayerJson::from(1u32));
                                    }
                                    4 => { st.insert("edict_high".into(), PlayerJson::from(1u32)); }
                                    5 => { st.insert("edict_rare".into(), PlayerJson::from(1u32)); }
                                    6 => {
                                        st.insert("edict_high".into(), PlayerJson::from(1u32));
                                        st.insert("edict_rare".into(), PlayerJson::from(1u32));
                                        st.insert("edict_all".into(), PlayerJson::from(1u32));
                                    }
                                    _ => {}
                                }
                                set_sub_obj(p, "act_nine_years", st);
                                module_pushes.push(push_normal("activity9Years.pushNormalPay", target_id));
                            }
                            29 => {
                                let pass_id = target_id.max(1);
                                let rw = if !params.row_triplets.is_empty() { params.row_triplets.clone() } else { vec![(2, 0, gold_equiv), (4, 16_012, 5)] };
                                apply_rw(p, &rw)?;
                                let mut bp = get_sub_obj(p, "battle_pass");
                                bp.insert("pass_id".into(), PlayerJson::from(pass_id));
                                bp.insert("pass_score".into(), PlayerJson::from(obj_u64(&bp, "pass_score", 500).max(500)));
                                set_sub_obj(p, "battle_pass", bp);
                                module_pushes.push(push_normal("activityBattlePass.pushNormalPay", pass_id));
                            }
                            30 => {
                                let day = target_id.clamp(1, 7);
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv), (4, 16_012, 3)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_all_server_gift");
                                let mut buy = obj_nested(&st, "buy");
                                let mut all_num = obj_nested(&st, "all_buy_num");
                                let dk = day.to_string();
                                buy.insert(dk.clone(), PlayerJson::from(obj_u64(&buy, &dk, 0) + 1));
                                all_num.insert(dk.clone(), PlayerJson::from(obj_u64(&all_num, &dk, 10) + 1));
                                st.insert("buy".into(), PlayerJson::Object(buy));
                                st.insert("all_buy_num".into(), PlayerJson::Object(all_num.clone()));
                                set_sub_obj(p, "act_all_server_gift", st);
                                let all_amf = Value::map((1..=7u32).map(|d| {
                                    let k = d.to_string();
                                    (k.clone(), Value::Int(obj_u64(&all_num, &k, 10) as i32))
                                }));
                                module_pushes.push(
                                    S2cEnvelope::push(
                                        "re.activityAllServerGift.buyGift",
                                        vmap!(
                                            "day" => day as i32,
                                            "vip_exp" => gold_equiv,
                                            "all_buy_num" => all_amf,
                                            "voucher" => 0,
                                        ),
                                    )
                                    .with_time(now_i64),
                                );
                            }
                            32 => {
                                let rw: &[Triplet] = &[(4, 19_238, 2_000), (4, 21_045, 2), (4, 28_066, 2), (2, 0, 880)];
                                apply_rw(p, rw)?;
                                let mut st = get_sub_obj(p, "halidom_idle");
                                st.insert("card_end_time".into(), PlayerJson::from(now_ts.saturating_add(7 * 86_400)));
                                st.insert("fast_recv".into(), PlayerJson::from(obj_u64(&st, "fast_recv", 1) + 3));
                                st.insert("card_daily_reward".into(), PlayerJson::Bool(false));
                                set_sub_obj(p, "halidom_idle", st);
                                module_pushes.push(
                                    S2cEnvelope::push(
                                        "halidomCollection.pushNormalPay",
                                        vmap!("id" => 1, "vipExp" => gold_equiv, "voucher" => 0),
                                    )
                                    .with_time(now_i64),
                                );
                            }
                            33 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(4, 19_207, 5), (2, 0, gold_equiv)]
                                };
                                apply_rw(p, &rw)?;
                                top_animal_pay = Some((target_id, gold_equiv));
                                module_pushes.push(
                                    S2cEnvelope::push(
                                        "activityTopAnimalRecruit.pushNormalPay",
                                        vmap!(
                                            "exp" => gold_equiv,
                                            "index" => target_id as i32,
                                            "rechargeNum" => p.gold_recharge_accum_all,
                                            "reward" => triplets_to_amf3(&rw),
                                            "voucherNum" => 0,
                                        ),
                                    )
                                    .with_time(now_i64),
                                );
                            }
                            34 => {
                                let rw = if !params.row_triplets.is_empty() {
                                    params.row_triplets.clone()
                                } else {
                                    vec![(2, 0, gold_equiv), (4, 19_207, 3)]
                                };
                                apply_rw(p, &rw)?;
                                let mut st = get_sub_obj(p, "act_top_animal_recharge");
                                let mut rech = obj_nested(&st, "recharge");
                                let k = target_id.to_string();
                                rech.insert(k.clone(), PlayerJson::from(obj_u64(&rech, &k, 0) + 1));
                                st.insert("recharge".into(), PlayerJson::Object(rech));
                                set_sub_obj(p, "act_top_animal_recharge", st);
                                module_pushes.push(push_normal("activityTopAnimalRecharge.update", target_id));
                            }
                            6 => {
                                let fund_type = target_id.clamp(1, 4);
                                let mut mf = get_sub_obj(p, "multiple_funds");
                                mf.insert(format!("{fund_type}_1_recharged"), PlayerJson::from(1u32));
                                set_sub_obj(p, "multiple_funds", mf);
                                p.grant_currency(CurrencyType::Gold, gold_equiv, now_ts);
                                granted_triplets.push((2, 0, gold_equiv));
                                let cb = if effective_is_tm { "tmMultipleFunds.buy" } else { "multipleFunds.buy" };
                                module_pushes.push(S2cEnvelope::push(cb, vmap!("vipExp" => gold_equiv, "voucher" => false, "type" => fund_type as i32, "stage" => 1)).with_time(now_i64));
                            }
                            35..=42 => {
                                match params.buy_type {
                                    36 => {
                                        let (cfg_idx, rech_idx) = if target_id >= 10 {
                                            ((target_id / 10).max(1), (target_id % 10).max(1))
                                        } else {
                                            (1, target_id.max(1))
                                        };
                                        let mut st = get_sub_obj(p, "act_time_limit_gift");
                                        let mut slots = obj_nested(&st, "slots");
                                        let sk = format!("{cfg_idx}_{rech_idx}");
                                        let mut slot = obj_nested(&slots, &sk);
                                        slot.insert("recharge_time".into(), PlayerJson::from(now_ts));
                                        slot.insert("recv_over_time".into(), PlayerJson::from(now_ts.saturating_add(7 * 86_400)));
                                        slots.insert(sk, PlayerJson::Object(slot));
                                        st.insert("slots".into(), PlayerJson::Object(slots));
                                        set_sub_obj(p, "act_time_limit_gift", st);
                                    }
                                    37 => {
                                        let mut rf = get_sub_obj(p, "recharge_fund");
                                        let mut vb = obj_nested(&rf, "va_buy");
                                        let k = target_id.to_string();
                                        vb.insert(k.clone(), PlayerJson::from(obj_u64(&vb, &k, 0) + 1));
                                        rf.insert("va_buy".into(), PlayerJson::Object(vb));
                                        set_sub_obj(p, "recharge_fund", rf);
                                    }
                                    38 => {
                                        let mut st = get_sub_obj(p, "act_recharge_customize");
                                        let mut gi = obj_nested(&st, "get_info");
                                        let k = target_id.to_string();
                                        gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
                                        st.insert("get_info".into(), PlayerJson::Object(gi));
                                        set_sub_obj(p, "act_recharge_customize", st);
                                    }
                                    39 => {
                                        let mut st = get_sub_obj(p, "time_limit_recharge");
                                        let mut gi = obj_nested(&st, "get_info");
                                        let k = target_id.to_string();
                                        gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
                                        st.insert("get_info".into(), PlayerJson::Object(gi));
                                        set_sub_obj(p, "time_limit_recharge", st);
                                    }
                                    40 => {
                                        let mut st = get_sub_obj(p, "act_recharge_gift_draw");
                                        let mut gl = obj_nested(&st, "gift_list");
                                        let mut dg = obj_nested(&st, "digit");
                                        let k = target_id.to_string();
                                        gl.insert(k.clone(), PlayerJson::from(2u32));
                                        dg.entry(k).or_insert_with(|| PlayerJson::from(format!("{:04}", 1000 + target_id)));
                                        st.insert("gift_list".into(), PlayerJson::Object(gl));
                                        st.insert("digit".into(), PlayerJson::Object(dg));
                                        set_sub_obj(p, "act_recharge_gift_draw", st);
                                    }
                                    _ => {}
                                }
                                let rw = if !params.row_triplets.is_empty() { params.row_triplets.clone() } else { vec![(2, 0, gold_equiv)] };
                                apply_rw(p, &rw)?;
                                show_gain_popup = true;
                            }
                            _ => {
                                let rw = if !params.row_triplets.is_empty() { params.row_triplets.clone() } else { vec![(2, 0, gold_equiv)] };
                                apply_rw(p, &rw)?;
                                show_gain_popup = true;
                            }
                        }
                    }
                    _ => {
                        let base_nb = params.row_base_reward.unwrap_or(gold_equiv);
                        let pay_key = params.pay_id.max(1).to_string();
                        let mut bought_ids = p.va_recharge.get("bought_pay_ids").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        let bonus_nb = if !bought_ids.contains_key(&pay_key) {
                            params.row_first_reward.unwrap_or(base_nb)
                        } else {
                            params.row_extra_reward.unwrap_or(0)
                        };
                        bought_ids.insert(pay_key, PlayerJson::from(1u32));
                        p.va_recharge.insert("bought_pay_ids".into(), PlayerJson::Object(bought_ids));
                        let total_gold = base_nb.saturating_add(bonus_nb);
                        p.grant_currency(CurrencyType::Gold, total_gold, now_ts);
                        granted_triplets.push((2, 0, total_gold));
                        show_gain_popup = true;
                    }
                }
                Ok(())
            }) {
                ctx.store.set_tm_scope(prev_tm_scope);
                let code = e
                    .wire_error_code()
                    .map(ToOwned::to_owned)
                    .unwrap_or_else(|| map_player_err(e));
                return rpc_err(code);
            }

            if let Some((idx, add_nb)) = soul_stone_pay {
                ctx.gameplay.secondary_raffle.festival.record_soul_stone_pay(uid, idx, add_nb);
            }
            if let Some((idx, add_nb)) = top_animal_pay {
                ctx.gameplay.secondary_raffle.festival.record_top_animal_pay(uid, idx, add_nb);
            }
            if unlocked_tm_high_fund || paid_tm_trader_gift.is_some() {
                if unlocked_tm_high_fund {
                    ctx.gameplay.trader_shop.unlock_high_fund(uid, now_ts);
                }
                if let Some(gid) = paid_tm_trader_gift {
                    ctx.gameplay.trader_shop.record_paid_gift(uid, gid, now_ts);
                }
                if let Some(ts_dto) = ctx.gameplay.trader_shop.export_player_state(uid) {
                    let ts_json = crate::bridge::dto_to_player_json(&ts_dto);
                    let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                        p.raffle_state.insert("gp_trader_shop".into(), ts_json);
                        Ok(())
                    });
                }
            }

            resync_gameplay_with_store(ctx.store, ctx.gameplay, ctx.data_store, uid);
            let Some(updated) = ctx.store.get_player(uid).cloned() else {
                ctx.store.set_tm_scope(prev_tm_scope);
                return rpc_err("tm_user_not_created");
            };
            let updated = &updated;
            ctx.store.set_tm_scope(prev_tm_scope);
            let pid = updated.pid.clone();
            let mut pushes = Vec::new();
            if let Some(hp) = build_new_heroes_env(updated, &summoned_hids, effective_is_tm, now_i64) {
                pushes.push(hp);
            }
            if let Some(bp) = build_bag_delta_env(&delta, effective_is_tm, now_i64) {
                pushes.push(bp);
            }
            pushes.push(build_user_update_env(updated, effective_is_tm, now_i64));
            pushes.extend(module_pushes);

            let ret = vmap!(
                "ret" => "ok",
                "pay_type" => params.pay_type,
                "pay_id" => params.pay_id as i32,
                "buy_type" => params.buy_type as i32,
                "item_id" => params.item_id as i32,
                "vip_exp_added" => gold_equiv,
                "vip" => updated.vip as i32,
                "vip_exp" => updated.vip_exp,
                "gold_recharge_accum_all" => updated.gold_recharge_accum_all,
                "show_gain_popup" => show_gain_popup,
                "reward" => triplets_to_amf3(&granted_triplets),
            );
            Some(Ok(PlayerRpcSuccess {
                ret,
                caller_pushes: pushes,
                peer_pushes: Vec::new(),
                refresh_roles_pid: Some(pid),
            }))
        }

        // ====================================================================
        // `dailyDiscount.*`, `activityDailyRecharge2.*`, `activityWeekGift.*`, `activityQuarter.*`
        // ====================================================================
        "dailyDiscount.receive" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_daily_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let Some(row) = ACT_DAILY_ROWS.iter().find(|r| r.id == id && (1..=4).contains(&r.id)) else {
                return rpc_err("invalid_daily_id");
            };
            mutate_grant(
                &mut ctx,
                |p| {
                    let mut st = NormalizedDailyState::load(p, now_ts);
                    if st.is_bought(id) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    if id != 1 && !st.is_prebuy_active() {
                        return Err(PlayerError::InvalidParameter("prebuy_not_active".into()));
                    }
                    let combined: Vec<Triplet> = row.reward1.iter().chain(row.reward2).copied().collect();
                    let (d, hs) = grant_triplets(p, &combined, now_ts)?;
                    st.mark_bought(id);
                    st.maybe_bump_day_rec_num(false);
                    st.save(p);
                    Ok((d, hs, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "dailyDiscount.receiveAllReward" => mutate_grant(
            &mut ctx,
            |p| {
                let mut st = NormalizedDailyState::load(p, now_ts);
                let max_id = if st.is_prebuy_active() { 4u32 } else { 1u32 };
                let mut combined = Vec::new();
                for id in 1..=max_id {
                    if !st.is_bought(id) {
                        if let Some(row) = ACT_DAILY_ROWS.iter().find(|r| r.id == id) {
                            combined.extend_from_slice(row.reward1);
                            combined.extend_from_slice(row.reward2);
                            st.mark_bought(id);
                        }
                    }
                }
                if combined.is_empty() {
                    return Err(PlayerError::InvalidParameter("nothing_to_claim".into()));
                }
                let (d, hs) = grant_triplets(p, &combined, now_ts)?;
                st.maybe_bump_day_rec_num(true);
                st.save(p);
                Ok((d, hs, ()))
            },
            |_, ()| Value::String("ok".into()),
        ),

        "dailyDiscount.redeem" => {
            let Ok(Some(shop_id)) = parse_optional_positive_u32(arg_val(req, 0), "invalid_shop_id") else {
                return rpc_err("invalid_shop_id");
            };
            let num = match parse_optional_positive_u32(arg_val(req, 1), "invalid_buy_num") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if num > 99 {
                return rpc_err("invalid_buy_num");
            }
            let Some(&(_, out_tid, out_unit_qty, ticket_cost, degree_limit)) =
                ACT_DAILY_SHOP_ROWS.iter().find(|&&(id, _, _, _, _)| id == shop_id)
            else {
                return rpc_err("invalid_shop_id");
            };
            ctx.mutate_sync_ok(|p| {
                let mut st = NormalizedDailyState::load(p, now_ts);
                let k = shop_id.to_string();
                let used = st.redeem.get(&k).and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                let next_used = used.checked_add(num).filter(|&n| n <= degree_limit).ok_or_else(|| {
                    PlayerError::InvalidParameter("redeem_limit_exceeded".into())
                })?;
                let total_tickets = ticket_cost.checked_mul(num).ok_or_else(|| PlayerError::InvalidParameter("invalid_buy_num".into()))?;
                let (_, mut delta) = p.remove_item_by_template_with_delta(14_374, total_tickets)?;
                delta.merge(grant_triplets(p, &[(4, out_tid, u64::from(out_unit_qty) * u64::from(num))], now_ts)?.0);
                st.redeem.insert(k, PlayerJson::from(next_used));
                st.save(p);
                Ok(delta)
            })
        }

        "dailyDiscount.recRechargeReward" => {
            let mid = match parse_optional_nonneg_u32(arg_val(req, 0), "invalid_point_id") {
                Ok(opt) => opt.unwrap_or(0),
                Err(code) => return rpc_err(code),
            };
            let Some(&(_, req_pt, reward_tid)) = ACT_DAILY_POINT_ROWS.iter().find(|&&(id, _, _)| id == mid) else {
                return rpc_err("invalid_point_id");
            };
            ctx.mutate_sync_ok(|p| {
                let mut st = NormalizedDailyState::load(p, now_ts);
                let k = mid.to_string();
                if obj_u64(&st.point_claimed, &k, 0) == 3 {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                if st.recharge_sum < req_pt {
                    return Err(PlayerError::InvalidParameter("recharge_points_not_enough".into()));
                }
                let (delta, _) = grant_triplets(p, &[(4, reward_tid, 1)], now_ts)?;
                st.point_claimed.insert(k, PlayerJson::from(3u32));
                st.save(p);
                Ok(delta)
            })
        }

        "dailyDiscount.useVoucher" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_daily_id") {
                Ok(opt) => opt.unwrap_or(2),
                Err(code) => return rpc_err(code),
            };
            if !(2..=12).contains(&id) {
                return rpc_err("invalid_daily_id");
            }
            let vip_exp = ACT_DAILY_ROWS.iter().find(|r| r.id == id).map_or(60, |r| r.goldprice.max(10));
            mutate_voucher(&mut ctx, &[19_901, 19_902, 14_375], vip_exp, |p| {
                let (d, hs, push, _) = fulfill_act_daily_purchase(p, id, vip_exp, is_tm, now_ts)?;
                Ok((d, hs, push))
            })
        }

        "activityDailyRecharge2.useVoucher" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_daily_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=5).contains(&id) {
                return rpc_err("invalid_daily_id");
            }
            let row = DAILY_RECHARGE2_ROWS.iter().find(|r| r.id == id).unwrap_or(&DAILY_RECHARGE2_ROWS[0]);
            let day_bucket = now_ts / 86_400;
            if let Some(p) = ctx.store.get_player(uid) {
                let m2 = get_sub_obj(p, "daily_recharge2");
                if obj_u64(&m2, "day_bucket", u64::MAX) == day_bucket
                    && (obj_u64(&obj_nested(&m2, "buy_info"), &row.id.to_string(), 0) as u32) >= row.limit
                {
                    return rpc_err("invalid_parameter:daily_limit_reached");
                }
            }
            let cb = if is_tm { "tmActivityDailyRecharge2.update" } else { "activityDailyRecharge2.update" };
            mutate_voucher(&mut ctx, &[19_901, 19_902], row.goldprice, |p| {
                let mut m2 = get_sub_obj(p, "daily_recharge2");
                if obj_u64(&m2, "day_bucket", u64::MAX) != day_bucket {
                    m2.clear();
                    m2.insert("day_bucket".into(), PlayerJson::from(day_bucket));
                }
                let mut bi = obj_nested(&m2, "buy_info");
                let k = row.id.to_string();
                let cur_n = obj_u64(&bi, &k, 0) as u32;
                if cur_n >= row.limit {
                    return Err(PlayerError::InvalidParameter("daily_limit_reached".into()));
                }
                let (d, _) = grant_triplets(p, row.reward, now_ts)?;
                bi.insert(k, PlayerJson::from(cur_n + 1));
                m2.insert("buy_info".into(), PlayerJson::Object(bi));
                set_sub_obj(p, "daily_recharge2", m2);
                let push = S2cEnvelope::push(
                    cb,
                    vmap!("id" => row.id as i32, "reward" => triplets_to_amf3(row.reward), "vipExp" => row.goldprice, "voucher" => false, "voucherNum" => 0),
                )
                .with_time(now_i64);
                Ok((d, Vec::new(), push))
            })
        }

        "activityWeekGift.buyGift" | "activityWeekGift.receiveReward" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_week_gift_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let Some(row) = ACT_WEEK_GIFT_ROWS.iter().find(|r| r.id == id) else {
                return rpc_err("invalid_week_gift_id");
            };
            let is_buy_call = m == "activityWeekGift.buyGift";
            ctx.mutate_sync_ok(|p| {
                let mut wg = ensure_week_gift_state(p, now_ts);
                let tab_key = if row.tabs == 1 { "day_gift" } else { "week_gift" };
                let mut tab_map = obj_nested(&wg, tab_key);
                let k = row.id.to_string();
                let mut cell = obj_nested(&tab_map, &k);
                let rec = obj_u64(&cell, "received_num", 0) as u32;
                let mut tot = obj_u64(&cell, "total", 0) as u32;
                let delta = if row.kind == 1 {
                    if rec >= row.buy_times {
                        return Err(PlayerError::InvalidParameter("already_bought".into()));
                    }
                    if row.gold_cost > 0 {
                        p.consume_currency(CurrencyType::Gold, row.gold_cost, now_ts)?;
                    }
                    let (d, _) = grant_triplets(p, row.reward, now_ts)?;
                    cell.insert("received_num".into(), PlayerJson::from(rec + 1));
                    cell.insert("total".into(), PlayerJson::from((tot + 1).max(rec + 1)));
                    d
                } else {
                    if is_buy_call {
                        return Err(PlayerError::InvalidParameter("recharge_required".into()));
                    }
                    if tot == 0 && (p.gold_recharge_accum_all / 10) >= row.recharge_rmb {
                        tot = 1;
                    }
                    if rec >= tot || rec >= row.buy_times {
                        return Err(PlayerError::InvalidParameter("not_unlocked_or_claimed".into()));
                    }
                    let (d, _) = grant_triplets(p, row.reward, now_ts)?;
                    cell.insert("received_num".into(), PlayerJson::from(rec + 1));
                    cell.insert("total".into(), PlayerJson::from(tot));
                    d
                };
                tab_map.insert(k, PlayerJson::Object(cell));
                wg.insert(tab_key.into(), PlayerJson::Object(tab_map));
                set_sub_obj(p, "act_week_gift", wg);
                Ok(delta)
            })
        }

        "activityQuarter.recReward" => {
            let idx_u32 = match parse_optional_positive_u32(arg_val(req, 0), "invalid_quarter_index") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=4).contains(&idx_u32) {
                return rpc_err("invalid_quarter_index");
            }
            ctx.mutate_sync(
                |p| {
                    let day_bucket = now_ts / 86_400;
                    let mut q = get_sub_obj(p, "act_quarter");
                    let is_active = obj_u64(&q, "end_time", 0) > now_ts;
                    let (weekly_active, monthly_active) = (is_card_pass_recharged(p, "act_weekly"), is_card_pass_recharged(p, "act_monthly"));
                    let unlocked = match idx_u32 {
                        1 => is_active,
                        2 => is_active && weekly_active && monthly_active,
                        3 => is_active && monthly_active,
                        _ => is_active && weekly_active,
                    };
                    if !unlocked {
                        return Err(PlayerError::InvalidParameter("quarter_slot_locked".into()));
                    }
                    let mut rec_map = if obj_u64(&q, "rec_day_bucket", u64::MAX) == day_bucket { obj_nested(&q, "reward_rec") } else { BTreeMap::new() };
                    let k = idx_u32.to_string();
                    if obj_bool(&rec_map, &k, false) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let (delta, _) = grant_triplets(p, QUARTER_REWARDS[(idx_u32 - 1) as usize], now_ts)?;
                    rec_map.insert(k, PlayerJson::Bool(true));
                    q.insert("rec_day_bucket".into(), PlayerJson::from(day_bucket));
                    q.insert("reward_rec".into(), PlayerJson::Object(rec_map));
                    set_sub_obj(p, "act_quarter", q);
                    Ok((delta, build_quarter_info_value(p, now_ts)))
                },
                |_, info| info,
            )
        }

        "activityQuarter.useVoucher" => {
            let cb = if is_tm { "tmActivityQuarter.update" } else { "activityQuarter.update" };
            mutate_voucher(&mut ctx, &[19_901, 19_902], 5_800, |p| {
                activate_quarter_pass(p, now_ts);
                let info = build_quarter_info_value(p, now_ts);
                let push = S2cEnvelope::push(cb, vmap!("vipExp" => 5_800, "voucher" => false, "info" => info)).with_time(now_i64);
                Ok((BagDelta::new(), Vec::new(), push))
            })
        }

        // ====================================================================
        // `firstGift.*`, `sign.*`, `superSign.*`, `monthCard.*`
        // ====================================================================
        "firstGift.receiveReward" => {
            let tier = match parse_optional_positive_u32(arg_val(req, 0), "invalid_first_gift_tier") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let Some(&(_, req_nb, rw)) = FIRST_GIFT_TIERS.iter().find(|&&(t, _, _)| t == tier) else {
                return rpc_err("invalid_first_gift_tier");
            };
            mutate_grant(
                &mut ctx,
                |p| {
                    if p.gold_recharge_accum_all < req_nb {
                        return Err(PlayerError::InvalidParameter("recharge_not_enough".into()));
                    }
                    let mut fr = p.va_recharge.get("first_recharge").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let k = tier.to_string();
                    if obj_u64(&fr, &k, 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let (d, hs) = grant_triplets(p, rw, now_ts)?;
                    fr.insert(k, PlayerJson::from(1u32));
                    p.va_recharge.insert("first_recharge".into(), PlayerJson::Object(fr));
                    Ok((d, hs, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "sign.signToday" | "sign.gainNormalSignReward" => ctx.mutate_sync(
            |p| {
                let day_bucket = now_ts / 86_400;
                let mut sign = get_sub_obj(p, "sign");
                let last_ts = obj_u64(&sign, "last_sign_time", 0);
                if last_ts > 0 && (last_ts / 86_400) == day_bucket {
                    return Err(PlayerError::InvalidParameter("already_signed_today".into()));
                }
                let day_num = obj_u64(&sign, "sign_num", 0) + 1;
                sign.insert("sign_num".into(), PlayerJson::from(day_num));
                sign.insert("last_sign_time".into(), PlayerJson::from(now_ts));
                sign.insert("last_sign_vip_multi".into(), PlayerJson::from(0u32));
                set_sub_obj(p, "sign", sign);
                let (d, _) = grant_triplets(p, &[(2, 0, 100), (4, 22_102, 1)], now_ts)?;
                Ok((d, day_num))
            },
            |_, day_num| vmap!("ret" => "ok", "sign_num" => day_num),
        ),

        "sign.gainVipSignReward" => {
            let req_vip = match parse_optional_nonneg_u32(arg_val(req, 0), "invalid_vip_level") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| {
                    if p.vip < req_vip {
                        return Err(PlayerError::InvalidParameter("vip_too_low".into()));
                    }
                    let mut sign = get_sub_obj(p, "sign");
                    if obj_u64(&sign, "last_sign_vip_multi", 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    sign.insert("last_sign_vip_multi".into(), PlayerJson::from(1u32));
                    set_sub_obj(p, "sign", sign);
                    p.grant_currency(CurrencyType::Gold, 100, now_ts);
                    Ok(())
                },
                |_, ()| vmap!("ret" => "ok"),
            )
        }

        "sign.gainAccSignReward" => {
            let req_days = match parse_optional_positive_u32(arg_val(req, 0), "invalid_sign_days") {
                Ok(opt) => u64::from(opt.unwrap_or(1)),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    let mut sign = get_sub_obj(p, "sign");
                    if obj_u64(&sign, "sign_num", 1) < req_days {
                        return Err(PlayerError::InvalidParameter("sign_days_not_enough".into()));
                    }
                    let mut acc = sign.get("acc_got").and_then(PlayerJson::as_array).map(<[PlayerJson]>::to_vec).unwrap_or_default();
                    if acc.iter().any(|v| v.as_u64() == Some(req_days)) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    acc.push(PlayerJson::from(req_days));
                    sign.insert("acc_got".into(), PlayerJson::Array(acc));
                    set_sub_obj(p, "sign", sign);
                    Ok((grant_triplets(p, &[(2, 0, 150), (4, 16_012, 1)], now_ts)?.0, ()))
                },
                |_, ()| vmap!("ret" => "ok"),
            )
        }

        "sign.gainRechargeSignReward" => {
            let raw_tier = match parse_optional_positive_u64(arg_val(req, 0), "invalid_recharge_sign_tier") {
                Ok(opt) => opt.unwrap_or(8),
                Err(code) => return rpc_err(code),
            };
            let req_nb = match raw_tier {
                1 | 8 => 8,
                2 | 40 => 40,
                3 | 100 => 100,
                other => other,
            };
            ctx.mutate_sync(
                |p| {
                    let day_bucket = now_ts / 86_400;
                    let mut sign = get_sub_obj(p, "sign");
                    let same_day = obj_u64(&sign, "recharge_day_bucket", u64::MAX) == day_bucket;
                    let today_nb = if same_day { obj_u64(&sign, "today_recharge_nb", 0) } else { 0 };
                    let effective_nb = today_nb.max(p.gold_recharge_accum_all);
                    if effective_nb < req_nb {
                        return Err(PlayerError::InvalidParameter("recharge_not_enough".into()));
                    }
                    let mut va_rs = if same_day { obj_nested(&sign, "va_recharge_sign") } else { BTreeMap::new() };
                    let k = req_nb.to_string();
                    if obj_bool(&va_rs, &k, false) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    va_rs.insert(k, PlayerJson::Bool(true));
                    for t in [8u64, 40, 100] {
                        if effective_nb >= t {
                            va_rs.entry(t.to_string()).or_insert(PlayerJson::Bool(false));
                        }
                    }
                    sign.insert("recharge_day_bucket".into(), PlayerJson::from(day_bucket));
                    sign.insert("today_recharge_nb".into(), PlayerJson::from(today_nb));
                    sign.insert("va_recharge_sign".into(), PlayerJson::Object(va_rs));
                    sign.insert("recharge_sign_num".into(), PlayerJson::from(obj_u64(&sign, "recharge_sign_num", 0) + 1));
                    sign.insert("last_recharge_sign_time".into(), PlayerJson::from(now_ts));
                    set_sub_obj(p, "sign", sign);
                    let rw: &[Triplet] = match req_nb {
                        8 => &[(2, 0, 100), (4, 22_102, 2)],
                        40 => &[(2, 0, 200), (4, 16_012, 2)],
                        _ => &[(2, 0, 500), (4, 28_002, 1)],
                    };
                    Ok((grant_triplets(p, rw, now_ts)?.0, ()))
                },
                |_, ()| vmap!("ret" => "ok", "tier" => req_nb),
            )
        }

        "superSign.sign" | "superCheckin.sign" => {
            let default_day = (((now_ts / 86_400) % 30) + 1) as u32;
            let day = match parse_optional_positive_u32(arg_val(req, 0), "invalid_day") {
                Ok(opt) => opt.unwrap_or(default_day),
                Err(code) => return rpc_err(code),
            };
            if !(1..=31).contains(&day) {
                return rpc_err("invalid_day");
            }
            ctx.mutate_sync_ok(|p| {
                let mut ss = get_sub_obj(p, "super_sign");
                let mut signed = obj_nested(&ss, "signed");
                let k = day.to_string();
                if obj_bool(&signed, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_signed".into()));
                }
                signed.insert(k, PlayerJson::Bool(true));
                let cnt = signed.len() as u64;
                ss.insert("signed".into(), PlayerJson::Object(signed));
                ss.insert("sign_count".into(), PlayerJson::from(cnt));
                set_sub_obj(p, "super_sign", ss);
                Ok(grant_triplets(p, &[(2, 0, 100), (4, 22_102, 1)], now_ts)?.0)
            })
        }

        "monthCard.receiveReward" => {
            let req_card_id = match parse_optional_positive_u64(arg_val(req, 0), "invalid_card_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| {
                    let day_bucket = now_ts / 86_400;
                    let mut mc = get_sub_obj(p, "month_cards");
                    let slot_k = ["1", "2"]
                        .into_iter()
                        .find(|&slot| {
                            mc.get(slot).and_then(PlayerJson::as_object).is_some_and(|card| {
                                obj_u64(card, "card_id", 0) == req_card_id || obj_u64(card, "slot", 0) == req_card_id
                            })
                        })
                        .ok_or_else(|| PlayerError::InvalidParameter("month_card_not_bought".into()))?
                        .to_string();
                    let mut card = obj_nested(&mc, &slot_k);
                    if obj_u64(&card, "end_time", 0) <= now_ts {
                        return Err(PlayerError::InvalidParameter("month_card_expired".into()));
                    }
                    let prev_rec = obj_u64(&card, "receive_time", 0);
                    if prev_rec > 0 && (prev_rec / 86_400) == day_bucket {
                        return Err(PlayerError::InvalidParameter("already_claimed_today".into()));
                    }
                    let daily_rw = obj_u64(&card, "daily_reward", if slot_k == "2" { 200 } else { 150 });
                    p.grant_currency(CurrencyType::Gold, daily_rw, now_ts);
                    card.insert("receive_time".into(), PlayerJson::from(now_ts));
                    mc.insert(slot_k, PlayerJson::Object(card));
                    set_sub_obj(p, "month_cards", mc);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        // ====================================================================
        // Card Passes (`[tm]activityWeekly.*`, `[tm]activityMonthly.*`, `[tm]activityBeauty.*`)
        // ====================================================================
        "activityWeekly.recTaskReward" | "activityMonthly.recTaskReward" | "activityBeauty.recTaskReward" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_task_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=3).contains(&id) {
                return rpc_err("invalid_task_id");
            }
            let (sk, coin_pt, pill_tid) = match m {
                "activityWeekly.recTaskReward" => ("act_weekly", 73u32, 22_102u32),
                "activityMonthly.recTaskReward" => ("act_monthly", 74u32, 22_202u32),
                _ => ("act_beauty", 90u32, 16_012u32),
            };
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, sk);
                let mut vt = obj_nested(&st, "vaTask");
                let k = id.to_string();
                if obj_bool(&vt, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                vt.insert(k, PlayerJson::Bool(true));
                st.insert("vaTask".into(), PlayerJson::Object(vt));
                set_sub_obj(p, sk, st);
                Ok(grant_triplets(p, &[(coin_pt, 0, 10), (4, pill_tid, 1)], now_ts)?.0)
            })
        }

        "activityWeekly.recScoreReward" | "activityMonthly.recScoreReward" | "activityBeauty.recScoreReward" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_score_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=3).contains(&id) {
                return rpc_err("invalid_score_id");
            }
            let sk = match m {
                "activityWeekly.recScoreReward" => "act_weekly",
                "activityMonthly.recScoreReward" => "act_monthly",
                _ => "act_beauty",
            };
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, sk);
                if obj_u64(&st, "recharge", 0) == 0 {
                    return Err(PlayerError::InvalidParameter("pass_not_recharged".into()));
                }
                if obj_u64(&st, "score", 0) < u64::from(id) * 10 {
                    return Err(PlayerError::InvalidParameter("score_not_enough".into()));
                }
                let mut vs = obj_nested(&st, "vaScore");
                let k = id.to_string();
                if obj_bool(&vs, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                vs.insert(k, PlayerJson::Bool(true));
                st.insert("vaScore".into(), PlayerJson::Object(vs));
                set_sub_obj(p, sk, st);
                let rw: &[Triplet] = match id {
                    1 => &[(2, 0, 150)],
                    2 => &[(4, 16_012, 2)],
                    _ => &[(4, 28_002, 2)],
                };
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        "activityWeekly.oneKeyRec" | "activityMonthly.oneKeyRec" | "activityBeauty.oneKeyRec" => {
            let (sk, coin_pt) = match m {
                "activityWeekly.oneKeyRec" => ("act_weekly", 73u32),
                "activityMonthly.oneKeyRec" => ("act_monthly", 74u32),
                _ => ("act_beauty", 90u32),
            };
            ctx.mutate_sync_ok(|p| {
                let mut delta = BagDelta::new();
                let mut st = get_sub_obj(p, sk);
                let mut vt = obj_nested(&st, "vaTask");
                let mut rw = Vec::new();
                for id in 1..=3u32 {
                    let k = id.to_string();
                    if !obj_bool(&vt, &k, false) {
                        vt.insert(k, PlayerJson::Bool(true));
                        rw.push((coin_pt, 0, 10));
                        rw.push((4, 22_102, 1));
                    }
                }
                st.insert("vaTask".into(), PlayerJson::Object(vt));
                set_sub_obj(p, sk, st);
                if !rw.is_empty() {
                    delta.merge(grant_triplets(p, &rw, now_ts)?.0);
                }
                let mut st2 = get_sub_obj(p, sk);
                if obj_u64(&st2, "recharge", 0) == 1 {
                    let sc = obj_u64(&st2, "score", 0);
                    let mut vs = obj_nested(&st2, "vaScore");
                    let mut srw = Vec::new();
                    for id in 1..=3u32 {
                        let k = id.to_string();
                        if sc >= u64::from(id) * 10 && !obj_bool(&vs, &k, false) {
                            vs.insert(k, PlayerJson::Bool(true));
                            srw.push((2, 0, 100));
                        }
                    }
                    st2.insert("vaScore".into(), PlayerJson::Object(vs));
                    set_sub_obj(p, sk, st2);
                    if !srw.is_empty() {
                        delta.merge(grant_triplets(p, &srw, now_ts)?.0);
                    }
                }
                Ok(delta)
            })
        }

        "activityWeekly.useVoucher" | "activityMonthly.useVoucher" | "activityBeauty.useVoucher" => {
            let (sk, cb, vip_exp, rw): (&str, &str, u64, &[Triplet]) = match m {
                "activityWeekly.useVoucher" => ("act_weekly", if is_tm { "tmActivityWeekly.update" } else { "activityWeekly.update" }, 240, &[(2, 0, 300), (4, 22_102, 5)]),
                "activityMonthly.useVoucher" => ("act_monthly", if is_tm { "tmActivityMonthly.update" } else { "activityMonthly.update" }, 600, &[(2, 0, 600), (4, 16_012, 5)]),
                _ => ("act_beauty", if is_tm { "tmActivityBeauty.update" } else { "activityBeauty.update" }, 600, &[(2, 0, 600), (4, 22_102, 5)]),
            };
            mutate_voucher(&mut ctx, &[19_901, 19_902], vip_exp, |p| {
                let (d, _, push) = activate_card_pass(p, sk, cb, vip_exp, rw, now_ts)?;
                Ok((d, Vec::new(), push))
            })
        }

        // ====================================================================
        // VIP Benefits, Growth & Funds
        // ====================================================================
        "vipBenefit.makeDailyBenefit" | "vipBenefit.makeWeeklyBenefit" => {
            let vip_req = match parse_optional_nonneg_u32(arg_val(req, 0), "invalid_vip_level") {
                Ok(opt) => opt.unwrap_or(0),
                Err(code) => return rpc_err(code),
            };
            if vip_req > 16 {
                return rpc_err("invalid_vip_level");
            }
            let is_daily = m == "vipBenefit.makeDailyBenefit";
            ctx.mutate_sync_ok(|p| {
                if p.vip < vip_req {
                    return Err(PlayerError::InvalidParameter("vip_too_low".into()));
                }
                let day_bucket = now_ts / 86_400;
                let mut vb = get_sub_obj(p, "vip_benefit");
                let arr_key = if is_daily { "daily" } else { "weekly" };
                let mut arr = if !is_daily || obj_u64(&vb, "day_bucket", u64::MAX) == day_bucket {
                    vb.get(arr_key).and_then(PlayerJson::as_array).map(<[PlayerJson]>::to_vec).unwrap_or_default()
                } else {
                    Vec::new()
                };
                if arr.iter().any(|v| v.as_u64() == Some(u64::from(vip_req))) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                arr.push(PlayerJson::from(vip_req));
                if is_daily {
                    vb.insert("day_bucket".into(), PlayerJson::from(day_bucket));
                }
                vb.insert(arr_key.into(), PlayerJson::Array(arr));
                set_sub_obj(p, "vip_benefit", vb);
                let mut rw = vec![(1u32, 0u32, u64::from(vip_req + 1) * 10_000)];
                if vip_req >= 1 {
                    rw.push((4, 16_001, u64::from(vip_req.min(10))));
                }
                Ok(grant_triplets(p, &rw, now_ts)?.0)
            })
        }

        "weekGift.buy" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_gift_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=13).contains(&id) {
                return rpc_err("invalid_gift_id");
            }
            let (cost_gold, rw): (u64, &[Triplet]) = match id {
                1 => (100, &[(1, 0, 200_000)]),
                2 => (125, &[(4, 22_202, 5)]),
                3 => (125, &[(4, 22_102, 5)]),
                4 => (240, &[(4, 17_004, 5)]),
                _ => (320, &[(4, 10_204, 20)]),
            };
            ctx.mutate_sync_ok(|p| {
                p.consume_currency(CurrencyType::Gold, cost_gold, now_ts)?;
                let (d, _) = grant_triplets(p, rw, now_ts)?;
                let mut vb = get_sub_obj(p, "vip_benefit");
                let mut bi = obj_nested(&vb, "week_gift_buy");
                let k = id.to_string();
                bi.insert(k.clone(), PlayerJson::from(obj_u64(&bi, &k, 0) + 1));
                vb.insert("week_gift_buy".into(), PlayerJson::Object(bi));
                set_sub_obj(p, "vip_benefit", vb);
                Ok(d)
            })
        }

        "growUp.make" => {
            let req_lv = match parse_optional_positive_u32(arg_val(req, 0), "invalid_level") {
                Ok(opt) => opt.unwrap_or(7),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                if p.level < req_lv {
                    return Err(PlayerError::InvalidParameter("level_not_enough".into()));
                }
                let mut gu = get_sub_obj(p, "grow_up");
                let mut arr = gu.get("claimed").and_then(PlayerJson::as_array).map(<[PlayerJson]>::to_vec).unwrap_or_default();
                if arr.iter().any(|v| v.as_u64() == Some(u64::from(req_lv))) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                arr.push(PlayerJson::from(req_lv));
                gu.insert("claimed".into(), PlayerJson::Array(arr));
                set_sub_obj(p, "grow_up", gu);
                Ok(grant_triplets(p, &[(2, 0, 150), (1, 0, 50_000), (4, 22_102, 2)], now_ts)?.0)
            })
        }

        "growth.buy" => ctx.mutate_sync_user(
            |p| {
                if p.vip < 3 {
                    return Err(PlayerError::InvalidParameter("vip_too_low".into()));
                }
                let mut gr = get_sub_obj(p, "growth_fund");
                if obj_u64(&gr, "is_buy", 0) == 1 {
                    return Err(PlayerError::InvalidParameter("already_bought".into()));
                }
                p.consume_currency(CurrencyType::Gold, 500, now_ts)?;
                gr.insert("is_buy".into(), PlayerJson::from(1u32));
                set_sub_obj(p, "growth_fund", gr);
                Ok(())
            },
            |_, ()| Value::Int(501),
        ),

        "growth.receiveReward" => {
            let rtype = match parse_optional_nonneg_u32(arg_val(req, 0), "invalid_reward_type") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if rtype > 2 {
                return rpc_err("invalid_reward_type");
            }
            let id = match parse_optional_positive_u32(arg_val(req, 1), "invalid_reward_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                let mut gr = get_sub_obj(p, "growth_fund");
                let k = id.to_string();
                let delta = if rtype == 1 {
                    if obj_u64(&gr, "is_buy", 0) == 0 {
                        return Err(PlayerError::InvalidParameter("growth_not_bought".into()));
                    }
                    let mut vg = obj_nested(&gr, "va_gold");
                    if obj_u64(&vg, &k, 0) == 1 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let gold_rw = match id {
                        1 => 500,
                        2 | 3 => 1_000,
                        4 | 5 => 1_500,
                        _ => 2_000,
                    };
                    p.grant_currency(CurrencyType::Gold, gold_rw, now_ts);
                    vg.insert(k, PlayerJson::from(1u32));
                    gr.insert("va_gold".into(), PlayerJson::Object(vg));
                    BagDelta::new()
                } else {
                    let mut vb = obj_nested(&gr, "va_benefit");
                    if obj_u64(&vb, &k, 0) == 1 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let (d, _) = grant_triplets(p, &[(2, 0, 200), (4, 22_102, 5)], now_ts)?;
                    vb.insert(k, PlayerJson::from(1u32));
                    gr.insert("va_benefit".into(), PlayerJson::Object(vb));
                    d
                };
                set_sub_obj(p, "growth_fund", gr);
                Ok(delta)
            })
        }

        "firstWeek.recReward" => {
            let day = match parse_optional_positive_u32(arg_val(req, 0), "invalid_day") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=7).contains(&day) {
                return rpc_err("invalid_day");
            }
            ctx.mutate_sync_ok(|p| {
                let mut fw = get_sub_obj(p, "first_week");
                let mut vr = obj_nested(&fw, "va_reward");
                let k = day.to_string();
                if obj_u64(&vr, &k, 0) > 0 {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                vr.insert(k, PlayerJson::from(1u32));
                fw.insert("va_reward".into(), PlayerJson::Object(vr));
                set_sub_obj(p, "first_week", fw);
                Ok(grant_triplets(p, &[(4, 28_002, 2), (4, 16_001, 10)], now_ts)?.0)
            })
        }

        "activityMonthFund.recReward" => {
            let day = match parse_optional_positive_u32(arg_val(req, 0), "invalid_day") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let reward_id = match parse_optional_positive_u32(arg_val(req, 1), "invalid_reward_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=2).contains(&reward_id) {
                return rpc_err("invalid_reward_id");
            }
            ctx.mutate_sync_ok(|p| {
                let mut mf = get_sub_obj(p, "month_fund");
                let mut va_rec = obj_nested(&mf, "va_rec_info");
                let rk = reward_id.to_string();
                let mut sub = obj_nested(&va_rec, &rk);
                let dk = day.to_string();
                if sub.contains_key(&dk) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                sub.insert(dk, PlayerJson::from(day));
                va_rec.insert(rk, PlayerJson::Object(sub));
                mf.insert("va_rec_info".into(), PlayerJson::Object(va_rec));
                set_sub_obj(p, "month_fund", mf);
                let rw: &[Triplet] = if reward_id == 1 { &[(2, 0, 100), (4, 22_102, 2)] } else { &[(2, 0, 300), (4, 16_012, 2)] };
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        "activityMonthFund.recAllReward" => ctx.mutate_sync_ok(|p| {
            let mut mf = get_sub_obj(p, "month_fund");
            if obj_u64(&mf, "box_reward", 0) > 0 {
                return Err(PlayerError::InvalidParameter("already_claimed".into()));
            }
            mf.insert("box_reward".into(), PlayerJson::from(now_ts));
            set_sub_obj(p, "month_fund", mf);
            Ok(grant_triplets(p, &[(2, 0, 500), (4, 28_002, 2)], now_ts)?.0)
        }),

        "activityWeekFund.fetchReward" | "activityWeekFund.fetchAllReward" => {
            let ftype = match parse_optional_positive_u32(arg_val(req, 0), "invalid_fund_type") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=3).contains(&ftype) {
                return rpc_err("invalid_fund_type");
            }
            let day = match parse_optional_positive_u32(arg_val(req, 1), "invalid_day") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=7).contains(&day) {
                return rpc_err("invalid_day");
            }
            let is_box = m == "activityWeekFund.fetchAllReward";
            ctx.mutate_sync_ok(|p| {
                let mut wf = get_sub_obj(p, "week_fund");
                if is_box {
                    if obj_u64(&wf, "all_reward", 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    wf.insert("all_reward".into(), PlayerJson::from(1u32));
                } else {
                    let mut vr = obj_nested(&wf, "va_reward");
                    let tk = ftype.to_string();
                    let mut sub = obj_nested(&vr, &tk);
                    let dk = day.to_string();
                    if sub.contains_key(&dk) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    sub.insert(dk, PlayerJson::from(1u32));
                    vr.insert(tk, PlayerJson::Object(sub));
                    wf.insert("va_reward".into(), PlayerJson::Object(vr));
                }
                set_sub_obj(p, "week_fund", wf);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "activityRechargeFund.recieveReward" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_reward_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=3).contains(&id) {
                return rpc_err("invalid_reward_id");
            }
            ctx.mutate_sync_user(
                |p| {
                    let mut rf = get_sub_obj(p, "recharge_fund");
                    let mut vr = obj_nested(&rf, "va_receive");
                    let k = id.to_string();
                    let cur = obj_u64(&vr, &k, 0);
                    if cur >= 10 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    vr.insert(k, PlayerJson::from(cur + 1));
                    rf.insert("va_receive".into(), PlayerJson::Object(vr));
                    set_sub_obj(p, "recharge_fund", rf);
                    let gold_rw = match id {
                        1 => 100,
                        2 => 300,
                        _ => 800,
                    };
                    p.grant_currency(CurrencyType::Gold, gold_rw, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "multipleFunds.receiveReward" | "multipleFunds.receiveAllReward" => {
            let fund_type = match parse_optional_positive_u32(arg_val(req, 0), "invalid_fund_type") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=4).contains(&fund_type) {
                return rpc_err("invalid_fund_type");
            }
            let id = match parse_optional_positive_u32(arg_val(req, 1), "invalid_reward_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut mf = get_sub_obj(p, "multiple_funds");
                    let fk = format!("{fund_type}_1_free");
                    let mut fi = obj_nested(&mf, &fk);
                    fi.insert(id.to_string(), PlayerJson::from(3u32));
                    mf.insert(fk, PlayerJson::Object(fi));
                    set_sub_obj(p, "multiple_funds", mf);
                    p.grant_currency(CurrencyType::Gold, 200, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "multipleFunds.useVoucher" => {
            let fund_type = match parse_optional_positive_u32(arg_val(req, 0), "invalid_fund_type") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=4).contains(&fund_type) {
                return rpc_err("invalid_fund_type");
            }
            let stage = match parse_optional_positive_u32(arg_val(req, 1), "invalid_stage") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=6).contains(&stage) {
                return rpc_err("invalid_stage");
            }
            let cb = if is_tm { "tmMultipleFunds.buy" } else { "multipleFunds.buy" };
            mutate_voucher(&mut ctx, &[19_901, 19_902], 600, |p| {
                let mut mf = get_sub_obj(p, "multiple_funds");
                mf.insert(format!("{fund_type}_{stage}_recharged"), PlayerJson::from(1u32));
                set_sub_obj(p, "multiple_funds", mf);
                p.grant_currency(CurrencyType::Gold, 600, now_ts);
                let push = S2cEnvelope::push(cb, vmap!("vipExp" => 600, "voucher" => false, "type" => fund_type as i32, "stage" => stage as i32)).with_time(now_i64);
                Ok((BagDelta::new(), Vec::new(), push))
            })
        }

        // ====================================================================
        // Festival `Hoạt động` RPCs
        // ====================================================================
        "discount.buy" | "mergeDiscount.buy" => {
            let id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_discount_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let raw_num = arg_val(req, 2).filter(|v| !matches!(v, Value::Null | Value::Undefined)).or_else(|| arg_val(req, 1));
            let num = match parse_optional_positive_u32(raw_num, "invalid_buy_num") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let Some(offer) = gserver_gameplay::festival_conf::lookup_discount_offer(id) else {
                return rpc_err("invalid_discount_id");
            };
            mutate_grant(
                &mut ctx,
                |p| {
                    let mut dc = get_sub_obj(p, "festival_discount");
                    let k = id.to_string();
                    let bought = obj_u64(&dc, &k, 0) as u32;
                    if bought.saturating_add(num) > offer.buy_limit {
                        return Err(PlayerError::InvalidParameter("discount_limit_reached".into()));
                    }
                    let total_gold = offer.unit_gold.checked_mul(u64::from(num)).ok_or_else(|| PlayerError::InvalidParameter("invalid_buy_num".into()))?;
                    let total_qty = offer.reward_qty.checked_mul(u64::from(num)).ok_or_else(|| PlayerError::InvalidParameter("invalid_buy_num".into()))?;
                    p.consume_currency(CurrencyType::Gold, total_gold, now_ts)?;
                    let (d, hids) = grant_triplets(p, &[(offer.reward_type, offer.reward_tid, total_qty)], now_ts)?;
                    dc.insert(k, PlayerJson::from(bought + num));
                    set_sub_obj(p, "festival_discount", dc);
                    Ok((d, hids, ()))
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "loginReward.make" | "loginReward_1.make" | "mergeLoginReward.make" => {
            let day = match parse_optional_positive_u32(arg_val(req, 0), "invalid_day") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=7).contains(&day) {
                return rpc_err("invalid_day");
            }
            ctx.mutate_sync_ok(|p| {
                let mut lr = get_sub_obj(p, "login_reward");
                let mut maked = lr.get("maked").and_then(PlayerJson::as_array).map(<[PlayerJson]>::to_vec).unwrap_or_default();
                if maked.iter().any(|v| v.as_u64() == Some(u64::from(day))) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                maked.push(PlayerJson::from(day));
                lr.insert("login_num".into(), PlayerJson::from(7u32));
                lr.insert("maked".into(), PlayerJson::Array(maked));
                set_sub_obj(p, "login_reward", lr);
                let rw: &[Triplet] = match day {
                    1 => &[(2, 0, 100), (4, 22_102, 2)],
                    2 => &[(2, 0, 150), (4, 22_202, 2)],
                    3 => &[(2, 0, 200), (4, 16_012, 2)],
                    4 => &[(2, 0, 250), (4, 17_004, 5)],
                    5 => &[(2, 0, 300), (4, 10_204, 20)],
                    6 => &[(2, 0, 400), (4, 15_005, 200)],
                    _ => &[(2, 0, 500), (4, 28_002, 2)],
                };
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        "consume.recieveReward" => {
            let req_consume = match parse_optional_positive_u64(arg_val(req, 0), "invalid_consume_tier") {
                Ok(opt) => opt.unwrap_or(200),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                let spent = p.event_state.get("consume_gold_total").and_then(PlayerJson::as_u64).unwrap_or(0);
                if spent < req_consume {
                    return Err(PlayerError::InvalidParameter("consume_not_enough".into()));
                }
                let mut got = get_sub_obj(p, "consume_got");
                let k = req_consume.to_string();
                if obj_bool(&got, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                got.insert(k, PlayerJson::Bool(true));
                set_sub_obj(p, "consume_got", got);
                let rw: &[Triplet] = match req_consume {
                    0..=200 => &[(4, 22_102, 2), (1, 0, 100_000)],
                    201..=500 => &[(4, 16_012, 2), (1, 0, 200_000)],
                    501..=1_000 => &[(4, 17_004, 5), (4, 22_202, 3)],
                    1_001..=3_000 => &[(4, 28_002, 2), (4, 10_204, 30)],
                    _ => &[(4, 27_501, 1), (4, 15_005, 500)],
                };
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        "recharge.recieveReward" | "activityRecharge2.recieveReward" => {
            let req_rmb = match parse_optional_positive_u64(arg_val(req, 0), "invalid_recharge_tier") {
                Ok(opt) => opt.unwrap_or(6),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                let rmb = p.event_state.get("act_recharge_rmb").and_then(PlayerJson::as_u64).unwrap_or(p.gold_recharge_accum_all / 10);
                if rmb < req_rmb {
                    return Err(PlayerError::InvalidParameter("recharge_not_enough".into()));
                }
                let mut got = get_sub_obj(p, "recharge_got");
                let k = req_rmb.to_string();
                if obj_bool(&got, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                got.insert(k, PlayerJson::Bool(true));
                set_sub_obj(p, "recharge_got", got);
                let rw: &[Triplet] = match req_rmb {
                    0..=6 => &[(2, 0, 100), (4, 22_102, 2)],
                    7..=30 => &[(2, 0, 300), (4, 16_012, 3)],
                    31..=98 => &[(2, 0, 888), (4, 28_002, 2)],
                    99..=328 => &[(2, 0, 1_888), (4, 27_501, 1)],
                    _ => &[(2, 0, 3_888), (4, 28_006, 1)],
                };
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        "activityRechargeReward.recieveReward"
        | "activityRechargeReward2.recieveReward"
        | "activityRechargeRewardNew.recieveReward" => {
            let raw_arg = match parse_optional_positive_u64(arg_val(req, 0), "invalid_recharge_tier") {
                Ok(opt) => opt.unwrap_or(6),
                Err(code) => return rpc_err(code),
            };
            let req_rmb = match raw_arg {
                1 => 6,
                2 => 30,
                3 => 98,
                4 => 198,
                5 => 328,
                other => other,
            };
            ctx.mutate_sync_ok(|p| {
                let mut single = get_sub_obj(p, "act_single_recharge");
                let k = req_rmb.to_string();
                let mut sub = obj_nested(&single, &k);
                let (max_num, now_num) = (obj_u64(&sub, "max_num", 0), obj_u64(&sub, "now_num", 0));
                if now_num >= max_num {
                    return Err(PlayerError::InvalidParameter("single_recharge_not_available".into()));
                }
                sub.insert("now_num".into(), PlayerJson::from(now_num + 1));
                single.insert(k, PlayerJson::Object(sub));
                set_sub_obj(p, "act_single_recharge", single);
                let rw: &[Triplet] = match req_rmb {
                    0..=6 => &[(2, 0, 100), (4, 16_012, 2)],
                    7..=30 => &[(2, 0, 300), (4, 22_102, 5)],
                    _ => &[(2, 0, 888), (4, 28_002, 2)],
                };
                Ok(grant_triplets(p, rw, now_ts)?.0)
            })
        }

        // ====================================================================
        // `activityActiveTaskShop.*`, `activity8Years.*`, `activityBattlePass.*`, `crossGuildWar.*`
        // ====================================================================
        "activityActiveTaskShop.receiveTaskReward" => {
            let p_type = match parse_optional_positive_u32(arg_val(req, 0), "invalid_task_type") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=2).contains(&p_type) {
                return rpc_err("invalid_task_type");
            }
            let p_id = match parse_optional_positive_u32(arg_val(req, 1), "invalid_task_id") {
                Ok(opt) => opt.unwrap_or(101),
                Err(code) => return rpc_err(code),
            };
            let ticket_qty: u64 = match p_id {
                101 | 102 => 1,
                105 | 203 | 204 => 3,
                201 | 202 => 2,
                205 => 5,
                206 => 8,
                _ => 12,
            };
            ctx.mutate_sync_ok(|p| {
                let mut ats = get_sub_obj(p, "active_task_shop");
                let list_key = if p_type == 1 { "daily_task_list" } else { "active_task_list" };
                let mut tl = obj_nested(&ats, list_key);
                let k = p_id.to_string();
                if obj_bool(&tl, &k, false) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                tl.insert(k, PlayerJson::Bool(true));
                ats.insert(list_key.into(), PlayerJson::Object(tl));
                set_sub_obj(p, "active_task_shop", ats);
                Ok(grant_triplets(p, &[(4, 19_903, ticket_qty)], now_ts)?.0)
            })
        }

        "activityActiveTaskShop.exchange" => {
            let ware_id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_ware_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let num = match parse_optional_positive_u32(arg_val(req, 1), "invalid_buy_num") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if num > 50 {
                return rpc_err("ware_limit_exceeded");
            }
            let Some(&(_, out_tid, out_qty, ticket_cost, limit)) =
                ACTIVE_TASK_SHOP_WARES.iter().find(|&&(id, _, _, _, _)| id == ware_id)
            else {
                return rpc_err("invalid_ware_id");
            };
            ctx.mutate_sync_ok(|p| {
                let mut ats = get_sub_obj(p, "active_task_shop");
                let rk = obj_u64(&ats, "cur_round", 1).max(1).to_string();
                let mut ex = obj_nested(&ats, "exchange_shop");
                let mut r_obj = obj_nested(&ex, &rk);
                let mut goods = obj_nested(&r_obj, "goods_list");
                let wk = ware_id.to_string();
                let used = obj_u64(&goods, &wk, 0) as u32;
                if used + num > limit {
                    return Err(PlayerError::InvalidParameter("ware_limit_exceeded".into()));
                }
                let total_cost = ticket_cost * num;
                let (_, mut delta) = p.remove_item_by_template_with_delta(19_903, total_cost)?;
                delta.merge(grant_triplets(p, &[(4, out_tid, u64::from(out_qty) * u64::from(num))], now_ts)?.0);
                goods.insert(wk, PlayerJson::from(used + num));
                r_obj.insert("use_coin".into(), PlayerJson::from(obj_u64(&r_obj, "use_coin", 0) + u64::from(total_cost)));
                r_obj.insert("goods_list".into(), PlayerJson::Object(goods));
                ex.insert(rk, PlayerJson::Object(r_obj));
                ats.insert("exchange_shop".into(), PlayerJson::Object(ex));
                set_sub_obj(p, "active_task_shop", ats);
                Ok(delta)
            })
        }

        "activityActiveTaskShop.buy" => {
            let gift_id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_gift_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let Some(&(_, gold_opt, _, limit, rw)) =
                ACTIVE_TASK_SHOP_GIFTS.iter().find(|&&(id, _, _, _, _)| id == gift_id)
            else {
                return rpc_err("invalid_gift_id");
            };
            ctx.mutate_sync_ok(|p| {
                let mut ats = get_sub_obj(p, "active_task_shop");
                let mut act_shop = obj_nested(&ats, "active_shop");
                let k = gift_id.to_string();
                let bought = obj_u64(&act_shop, &k, 0) as u32;
                if bought >= limit {
                    return Err(PlayerError::InvalidParameter("gift_limit_exceeded".into()));
                }
                p.consume_currency(CurrencyType::Gold, gold_opt.unwrap_or(1_888), now_ts)?;
                let (d, _) = grant_triplets(p, rw, now_ts)?;
                act_shop.insert(k, PlayerJson::from(bought + 1));
                ats.insert("active_shop".into(), PlayerJson::Object(act_shop));
                set_sub_obj(p, "active_task_shop", ats);
                Ok(d)
            })
        }

        "activityActiveTaskShop.nextRound" => ctx.mutate_quiet(|p| {
            let mut ats = get_sub_obj(p, "active_task_shop");
            ats.insert("cur_round".into(), PlayerJson::from((obj_u64(&ats, "cur_round", 1) + 1).min(2)));
            set_sub_obj(p, "active_task_shop", ats);
            Ok(Value::String("ok".into()))
        }),

        "activityActiveTaskShop.useVoucher" => {
            let gid = match parse_optional_positive_u32(arg_val(req, 0), "invalid_gift_id") {
                Ok(opt) => opt.unwrap_or(2),
                Err(code) => return rpc_err(code),
            };
            if !(2..=5).contains(&gid) {
                return rpc_err("invalid_gift_id");
            }
            let &(_, _, vip_exp, _, rw) = ACTIVE_TASK_SHOP_GIFTS.iter().find(|&&(id, _, _, _, _)| id == gid).unwrap_or(&ACTIVE_TASK_SHOP_GIFTS[1]);
            let cb = if is_tm { "tmActivityActiveTaskShop.pushNormalPay" } else { "activityActiveTaskShop.pushNormalPay" };
            mutate_voucher(&mut ctx, &[19_901, 19_902], vip_exp, |p| {
                let (d, _) = grant_triplets(p, rw, now_ts)?;
                let mut ats = get_sub_obj(p, "active_task_shop");
                let mut act_shop = obj_nested(&ats, "active_shop");
                let k = gid.to_string();
                act_shop.insert(k.clone(), PlayerJson::from(obj_u64(&act_shop, &k, 0) + 1));
                ats.insert("active_shop".into(), PlayerJson::Object(act_shop));
                set_sub_obj(p, "active_task_shop", ats);
                let push = S2cEnvelope::push(cb, vmap!("id" => gid as i32, "vipExp" => vip_exp, "voucher" => 0)).with_time(now_i64);
                Ok((d, Vec::new(), push))
            })
        }

        "activity8Years.buyFreeGift" => ctx.mutate_sync_ok(|p| {
            let day_bucket = now_ts / 86_400;
            let ey = get_sub_obj(p, "eight_years");
            let mut gi = obj_nested(&ey, "gift_info");
            if obj_u64(&ey, "free_gift_day", u64::MAX) == day_bucket && obj_u64(&gi, "4", 0) > 0 {
                return Err(PlayerError::InvalidParameter("already_claimed_today".into()));
            }
            let (d, _) = grant_triplets(p, &[(95, 0, 1), (2, 0, 188)], now_ts)?;
            let mut ey2 = get_sub_obj(p, "eight_years");
            gi.insert("4".into(), PlayerJson::from(1u32));
            ey2.insert("free_gift_day".into(), PlayerJson::from(day_bucket));
            ey2.insert("gift_info".into(), PlayerJson::Object(gi));
            set_sub_obj(p, "eight_years", ey2);
            Ok(d)
        }),

        "activity8Years.useVoucher" => {
            let cid = match parse_optional_positive_u32(arg_val(req, 0), "invalid_charge_id") {
                Ok(opt) => opt.unwrap_or(5),
                Err(code) => return rpc_err(code),
            };
            if !(1..=12).contains(&cid) {
                return rpc_err("invalid_charge_id");
            }
            let &(_, vip_exp, rw) = EIGHT_YEARS_CHARGES.iter().find(|&&(id, _, _)| id == cid).unwrap_or(&EIGHT_YEARS_CHARGES[4]);
            let eff_vip = vip_exp.max(240);
            let cb = if is_tm { "tmActivity8Years.pushNormalPay" } else { "activity8Years.pushNormalPay" };
            mutate_voucher(&mut ctx, &[19_901, 19_902], eff_vip, |p| {
                let (d, _) = grant_triplets(p, rw, now_ts)?;
                let mut ey = get_sub_obj(p, "eight_years");
                let mut gi = obj_nested(&ey, "gift_info");
                let k = cid.to_string();
                gi.insert(k.clone(), PlayerJson::from(obj_u64(&gi, &k, 0) + 1));
                ey.insert("gift_info".into(), PlayerJson::Object(gi));
                set_sub_obj(p, "eight_years", ey);
                let push = S2cEnvelope::push(cb, vmap!("id" => cid as i32, "vipExp" => eff_vip, "voucherNum" => 0)).with_time(now_i64);
                Ok((d, Vec::new(), push))
            })
        }

        "activity8Years.sign"
        | "activity8Years.supSign"
        | "activity8Years.continueRecvSignReawrd"
        | "activity8Years.recvEdictReward"
        | "activity8Years.oneKeyRecvEdictReward"
        | "activity8Years.recvLuckyDailyReward"
        | "activity8Years.exchangeYearShop"
        | "activity8Years.commitDinnerScore"
        | "activity8Years.recvDinnerReward"
        | "activity8Years.recvLuckyReward"
        | "activity8Years.recvWheelReward"
        | "activity8Years.recvTaskReward" => {
            let arg_id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_arg_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                let mut ey = get_sub_obj(p, "eight_years");
                let k = arg_id.to_string();
                match m {
                    "activity8Years.sign" | "activity8Years.supSign" => {
                        let mut si = obj_nested(&ey, "sign_info");
                        let mut cell = obj_nested(&si, &k);
                        cell.insert("sign".into(), PlayerJson::Bool(true));
                        si.insert(k, PlayerJson::Object(cell));
                        ey.insert("sign_info".into(), PlayerJson::Object(si));
                    }
                    "activity8Years.recvWheelReward" => {
                        let mut wr = obj_nested(&ey, "wheel_reward");
                        wr.insert(k, PlayerJson::Bool(true));
                        ey.insert("wheel_reward".into(), PlayerJson::Object(wr));
                    }
                    "activity8Years.recvTaskReward" => {
                        let mut tc = obj_nested(&ey, "task_claimed");
                        tc.insert(k, PlayerJson::Bool(true));
                        ey.insert("task_claimed".into(), PlayerJson::Object(tc));
                    }
                    _ => {}
                }
                set_sub_obj(p, "eight_years", ey);
                Ok(grant_triplets(p, &[(2, 0, 100), (4, 22_102, 2)], now_ts)?.0)
            })
        }

        "activity8Years.luckyBuyTicket" => {
            let num = match parse_optional_positive_u32(arg_val(req, 0), "invalid_buy_num") {
                Ok(opt) => u64::from(opt.unwrap_or(1)),
                Err(code) => return rpc_err(code),
            };
            if num > 10 {
                return rpc_err("invalid_buy_num");
            }
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, 100 * num, now_ts)?;
                    add_eight_years_currency(p, "lucky_ticket", num);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "activity8Years.luckyLottery" | "activity8Years.wheelLottery" => {
            let count = match parse_optional_positive_u32(arg_val(req, 0), "invalid_lottery_num") {
                Ok(opt) => opt.unwrap_or(1).clamp(1, 10),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    let mut ey = get_sub_obj(p, "eight_years");
                    let mut wheel_positions = Vec::with_capacity(count as usize);
                    let need = u64::from(count);
                    if m == "activity8Years.wheelLottery" {
                        let cur_ticket = obj_u64(&ey, "wheel_ticket", 2);
                        if cur_ticket < need {
                            return Err(PlayerError::InvalidParameter("insufficient_ticket".into()));
                        }
                        let cur_num = obj_u64(&ey, "wheel_num", 0);
                        ey.insert("wheel_ticket".into(), PlayerJson::from(cur_ticket - need));
                        ey.insert("wheel_num".into(), PlayerJson::from(cur_num + need));
                        for i in 0..need {
                            let mix = now_ts
                                .wrapping_mul(6_364_136_223_846_793_005)
                                .wrapping_add(uid.wrapping_mul(1_442_695_040_888_963_407))
                                .wrapping_add((cur_num + i + 1).wrapping_mul(2_654_435_761));
                            wheel_positions.push(Value::Int(((mix >> 16) % 8) as i32 + 1));
                        }
                    } else {
                        let cur_ticket = obj_u64(&ey, "lucky_ticket", 2);
                        if cur_ticket >= need {
                            ey.insert("lucky_ticket".into(), PlayerJson::from(cur_ticket - need));
                        }
                    }
                    set_sub_obj(p, "eight_years", ey);
                    let (d, _) = grant_triplets(p, &[(4, 16_012, need), (4, 22_102, need * 2)], now_ts)?;
                    Ok((d, wheel_positions))
                },
                |_, wheel_positions| {
                    if m == "activity8Years.luckyLottery" {
                        Value::dense_array((0..count).map(|_| Value::dense_array(vec![Value::Int(1), Value::Int(2), Value::Int(3)])).collect())
                    } else {
                        vmap!(
                            "ret" => "ok",
                            "pos_id" => Value::dense_array(wheel_positions),
                            "reward" => triplets_to_amf3(&[(4, 16_012, u64::from(count)), (4, 22_102, u64::from(count) * 2)]),
                        )
                    }
                },
            )
        }

        "activityBattlePass.recvReward" => {
            let id = match parse_optional_positive_u32(req.args.first(), "invalid_reward_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=5).contains(&id) {
                return rpc_err("invalid_reward_id");
            }
            ctx.mutate_sync_ok(|p| {
                let mut bp = get_sub_obj(p, "battle_pass");
                let (pass_id, pass_score) = (obj_u64(&bp, "pass_id", 0), obj_u64(&bp, "pass_score", 500));
                if pass_score < u64::from(id) * 100 {
                    return Err(PlayerError::InvalidParameter("not enough".into()));
                }
                let mut pi = obj_nested(&bp, "pass_info");
                let k = id.to_string();
                let mut cell = obj_nested(&pi, &k);
                let (normal_done, high_done) = (obj_bool(&cell, "normal", false), obj_bool(&cell, "high", false));
                if normal_done && (pass_id == 0 || high_done) {
                    return Err(PlayerError::InvalidParameter("have received".into()));
                }
                let mut rw = Vec::new();
                if !normal_done {
                    cell.insert("normal".into(), PlayerJson::Bool(true));
                    rw.push(match id {
                        1 => (2, 0, 100),
                        2 => (4, 22_102, 2),
                        3 => (4, 16_012, 2),
                        4 => (2, 0, 200),
                        _ => (4, 28_002, 2),
                    });
                }
                if pass_id > 0 && !high_done {
                    cell.insert("high".into(), PlayerJson::Bool(true));
                    rw.push((2, 0, 300));
                }
                pi.insert(k, PlayerJson::Object(cell));
                bp.insert("pass_info".into(), PlayerJson::Object(pi));
                set_sub_obj(p, "battle_pass", bp);
                Ok(grant_triplets(p, &rw, now_ts)?.0)
            })
        }

        "activityBattlePass.useVoucher" => {
            let prod_id = match parse_optional_positive_u32(req.args.first(), "invalid_product_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            mutate_voucher(&mut ctx, &[19_901, 19_902], 600, |p| {
                let (d, _) = grant_triplets(p, &[(2, 0, 600), (4, 16_012, 5)], now_ts)?;
                let mut bp = get_sub_obj(p, "battle_pass");
                bp.insert("pass_id".into(), PlayerJson::from(prod_id));
                bp.insert("pass_score".into(), PlayerJson::from(500u32));
                set_sub_obj(p, "battle_pass", bp);
                let push = S2cEnvelope::push("activityBattlePass.pushNormalPay", vmap!("id" => prod_id as i32, "vipExp" => 600, "voucherNum" => 0)).with_time(now_i64);
                Ok((d, Vec::new(), push))
            })
        }

        "crossGuildWar.useVoucher" => {
            let buy_id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_buy_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            if !(1..=3).contains(&buy_id) {
                return rpc_err("invalid_buy_id");
            }
            let rows = if is_tm { TM_RECHARGE_CURRENT_ROWS } else { RECHARGE_CURRENT_ROWS };
            let &(prod_id, vip_exp, rw) = rows.iter().find(|&&(id, _, _)| id == buy_id).unwrap_or(&rows[0]);
            let cb = if is_tm { "re.tmCrossGuildWar.buyUpdate" } else { "re.crossGuildWar.buyUpdate" };
            mutate_voucher(&mut ctx, &[19_901, 19_902], vip_exp, |p| {
                let (d, _) = grant_triplets(p, rw, now_ts)?;
                let mut sm = get_sub_obj(p, "super_map_direct");
                let k = prod_id.to_string();
                sm.insert(k.clone(), PlayerJson::from(obj_u64(&sm, &k, 0) + 1));
                set_sub_obj(p, "super_map_direct", sm);
                let push = S2cEnvelope::push(cb, vmap!("product_id" => prod_id as i32, "buy_num" => 1, "vip_exp" => vip_exp, "voucher_num" => 0)).with_time(now_i64);
                Ok((d, Vec::new(), push))
            })
        }

        "onlineFestival.receive" | "onlineFestivalReset.receive" => {
            let tier_id = match parse_optional_positive_u32(arg_val(req, 0), "invalid_tier_id") {
                Ok(opt) => opt.unwrap_or(1),
                Err(code) => return rpc_err(code),
            };
            let key = if m.starts_with("onlineFestivalReset") { "online_festival_reset" } else { "online_festival" };
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, key);
                    let mut recv = obj_nested(&st, "received");
                    let k = tier_id.to_string();
                    if obj_bool(&recv, &k, false) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    recv.insert(k, PlayerJson::Bool(true));
                    st.insert("received".into(), PlayerJson::Object(recv));
                    set_sub_obj(p, key, st);
                    Ok((grant_triplets(p, &[(1, 0, 50_000), (2, 0, 50), (4, 17_002, 2)], now_ts)?.0, ()))
                },
                |_, ()| vmap!("ret" => "ok", "id" => tier_id as i32),
            )
        }

        // ====================================================================
        // Wave B & Wave 3: Stateful Rotating Events, Carnival, Friends & Tasks
        // ====================================================================
        "activityLimit.addNum" => {
            let tid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let add = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u64;
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_limit");
                let mut prog = obj_nested(&st, "progress");
                let k = tid.to_string();
                prog.insert(k.clone(), PlayerJson::from(obj_u64(&prog, &k, 0).saturating_add(add)));
                st.insert("progress".into(), PlayerJson::Object(prog));
                set_sub_obj(p, "act_limit", st);
                Ok(Value::String("ok".into()))
            })
        }

        "activityDailyFundDraw.sign" => {
            let day_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_daily_fund_draw");
                    let mut signs = obj_nested(&st, "sign_list");
                    let k = day_id.to_string();
                    if signs.contains_key(&k) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    signs.insert(k, PlayerJson::from(1u32));
                    st.insert("sign_list".into(), PlayerJson::Object(signs));
                    let new_rebate = obj_u64(&st, "principal_rebate", 0).saturating_add(100);
                    st.insert("principal_rebate".into(), PlayerJson::from(new_rebate));
                    st.insert("fund_sum".into(), PlayerJson::from(obj_u64(&st, "fund_sum", 1000).saturating_add(100)));
                    set_sub_obj(p, "act_daily_fund_draw", st);
                    Ok((grant_triplets(p, &[(2, 0, 100), (1, 0, 50_000)], now_ts)?.0, new_rebate))
                },
                |_, rebate| vmap!("fund_rebate" => rebate as i32),
            )
        }

        "activityDailyFundDraw.receiveFund" => ctx.mutate_sync(
            |p| {
                let mut st = get_sub_obj(p, "act_daily_fund_draw");
                if obj_u64(&st, "fund_received", 0) > 0 {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                st.insert("fund_received".into(), PlayerJson::from(1u32));
                set_sub_obj(p, "act_daily_fund_draw", st);
                Ok((grant_triplets(p, &[(2, 0, 300), (1, 0, 100_000)], now_ts)?.0, ()))
            },
            |_, ()| {
                vmap!(
                    "fund_prin" => triplets_to_amf3(&[(2, 0, 300)]),
                    "fund_own" => triplets_to_amf3(&[(1, 0, 100_000)]),
                )
            },
        ),

        "activityDailyFundDraw.buyLotteryTicket" => {
            let count = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u64;
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_daily_fund_draw");
                st.insert("lottery_ticket_num".into(), PlayerJson::from(obj_u64(&st, "lottery_ticket_num", 0).saturating_add(count)));
                set_sub_obj(p, "act_daily_fund_draw", st);
                Ok(Value::String("ok".into()))
            })
        }

        "activityDailyFundDraw.chooseGridItem" => {
            let item_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let select_id = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_daily_fund_draw");
                let mut sel = obj_nested(&st, "selected_items");
                sel.insert(item_id.to_string(), PlayerJson::from(select_id));
                st.insert("selected_items".into(), PlayerJson::Object(sel));
                set_sub_obj(p, "act_daily_fund_draw", st);
                Ok(Value::String("ok".into()))
            })
        }

        "activityDailyFundDraw.lottery" => ctx.mutate_sync(
            |p| {
                let mut st = get_sub_obj(p, "act_daily_fund_draw");
                let new_tickets = obj_u64(&st, "lottery_ticket_num", 0).saturating_sub(1);
                let total = obj_u64(&st, "lottery_total_num", 0).saturating_add(1);
                let (cur_floor, cur_round) = (obj_u64(&st, "cur_floor", 1).max(1), obj_u64(&st, "cur_round", 1).max(1));
                let pos_out = ((total - 1) % 6 + 1) as i32;
                let (next_floor, next_round) = if cur_floor >= 6 { (1, cur_round.saturating_add(1)) } else { (cur_floor.saturating_add(1), cur_round) };
                st.insert("lottery_ticket_num".into(), PlayerJson::from(new_tickets));
                st.insert("lottery_total_num".into(), PlayerJson::from(total));
                st.insert("cur_floor".into(), PlayerJson::from(next_floor));
                st.insert("cur_round".into(), PlayerJson::from(next_round));
                let mut rlist = obj_nested(&st, "reward_list");
                let rk = pos_out.to_string();
                rlist.insert(rk.clone(), PlayerJson::from(obj_u64(&rlist, &rk, 0).saturating_add(1)));
                st.insert("reward_list".into(), PlayerJson::Object(rlist));
                set_sub_obj(p, "act_daily_fund_draw", st);
                let (d, _) = grant_triplets(p, &[(2, 0, 150), (4, 16_012, 1)], now_ts)?;
                Ok((d, (pos_out, next_floor as i32, next_round as i32, new_tickets as i32)))
            },
            |_, (pos, fl, rd, tk)| vmap!("pos" => pos, "cur_floor" => fl, "cur_round" => rd, "lottery_ticket_num" => tk),
        ),

        "activityDailyFundDraw.useVoucher" => {
            let vid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_daily_fund_draw");
                let mut buys = obj_nested(&st, "charge_buy_list");
                let k = vid.to_string();
                buys.insert(k.clone(), PlayerJson::from(obj_u64(&buys, &k, 0).saturating_add(1)));
                st.insert("charge_buy_list".into(), PlayerJson::Object(buys));
                set_sub_obj(p, "act_daily_fund_draw", st);
                Ok(grant_triplets(p, &[(2, 0, 150)], now_ts)?.0)
            })
        }

        "activity9Years.luckyLottery" => {
            let times = req.args.first().and_then(Value::as_i64).unwrap_or(1).clamp(1, 10) as u64;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_nine_years");
                    let new_item = obj_u64(&st, "lucky_item", 0).saturating_add(times);
                    st.insert("lucky_score".into(), PlayerJson::from(obj_u64(&st, "lucky_score", 0).saturating_add(10 * times)));
                    st.insert("lucky_item".into(), PlayerJson::from(new_item));
                    set_sub_obj(p, "act_nine_years", st);
                    Ok((grant_triplets(p, &[(2, 0, 100 * times)], now_ts)?.0, new_item))
                },
                |_, new_item| {
                    Value::dense_array(vec![vmap!(
                        "lucky_item" => new_item as i32,
                        "cur_lucky_item" => 1,
                        "list" => Value::dense_array(vec![Value::Int(1), Value::Int(1), Value::Int(1)]),
                        "lucky_reawrd" => triplets_to_amf3(&[(2, 0, 100 * times)]),
                        "lucky_num" => 1,
                    )])
                },
            )
        }

        "activity9Years.makeCake" | "activity9Years.openCakeBag" => {
            let count = req.args.first().and_then(Value::as_i64).unwrap_or(1).clamp(1, 50) as u64;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_nine_years");
                if m == "activity9Years.makeCake" {
                    for k in ["personal_score", "cross_guild_score"] {
                        st.insert(k.into(), PlayerJson::from(obj_u64(&st, k, 0).saturating_add(10 * count)));
                    }
                } else {
                    for k in ["cake_bag_get_num", "cake_bag_day_num"] {
                        st.insert(k.into(), PlayerJson::from(obj_u64(&st, k, 0).saturating_add(count)));
                    }
                }
                set_sub_obj(p, "act_nine_years", st);
                Ok(grant_triplets(p, &[(2, 0, 100), (1, 0, 50_000)], now_ts)?.0)
            })
        }

        "activity9Years.recvLoginReward"
        | "activity9Years.recvEdictReward"
        | "activity9Years.recvTaskReward"
        | "activity9Years.recvTotalRechargeReward"
        | "activity9Years.recvTargetReward"
        | "activity9Years.recvBook"
        | "activity9Years.recvCardBoxReward"
        | "activity9Years.recvLuckyScoreReward"
        | "activity9Years.recvUnLimitBoxReward"
        | "activity9Years.buyFreeGift"
        | "activity9Years.useVoucher" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let bucket = match m {
                "activity9Years.recvLoginReward" => "login_info",
                "activity9Years.recvEdictReward" => "edict_info",
                "activity9Years.recvTaskReward" => "task",
                "activity9Years.recvTotalRechargeReward" => "recharge_reward",
                "activity9Years.recvTargetReward" => "target_reward",
                "activity9Years.recvBook" => "memory",
                "activity9Years.recvLuckyScoreReward" => "lucky_score_reward",
                "activity9Years.buyFreeGift" | "activity9Years.useVoucher" => "gift_info",
                _ => "exchange",
            };
            let is_rep = matches!(m, "activity9Years.recvUnLimitBoxReward" | "activity9Years.recvCardBoxReward");
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_nine_years");
                let mut sub = obj_nested(&st, bucket);
                let k = rid.to_string();
                if !is_rep && sub.contains_key(&k) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                sub.insert(k.clone(), PlayerJson::from(obj_u64(&sub, &k, 0).saturating_add(1)));
                st.insert(bucket.into(), PlayerJson::Object(sub));
                if m == "activity9Years.recvEdictReward" {
                    st.insert("edict_score".into(), PlayerJson::from(obj_u64(&st, "edict_score", 0).saturating_add(20)));
                } else if m == "activity9Years.recvUnLimitBoxReward" {
                    st.insert("box_open_num".into(), PlayerJson::from(obj_u64(&st, "box_open_num", 0).saturating_add(1)));
                }
                set_sub_obj(p, "act_nine_years", st);
                Ok(grant_triplets(p, &[(2, 0, 150), (1, 0, 100_000)], now_ts)?.0)
            })
        }

        "activityHeroesTreasure.setUltimatePrize" => {
            let idx = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(0) as u64;
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_heroes_treasure");
                st.insert("ultimate_prize_idx".into(), PlayerJson::from(idx));
                set_sub_obj(p, "act_heroes_treasure", st);
                Ok(Value::String("ok".into()))
            })
        }

        "activityHeroesTreasure.nextLayer" | "activityHeroesTreasure.resetLayer" => ctx.mutate_quiet(|p| {
            let mut st = get_sub_obj(p, "act_heroes_treasure");
            if m == "activityHeroesTreasure.nextLayer" {
                st.insert("layer_id".into(), PlayerJson::from(obj_u64(&st, "layer_id", 1).max(1).saturating_add(1)));
            }
            st.insert("prize_info".into(), PlayerJson::empty_object());
            set_sub_obj(p, "act_heroes_treasure", st);
            Ok(Value::String("ok".into()))
        }),

        "activityHeroesTreasure.openTreasureChestByGold" | "activityHeroesTreasure.openTreasureChestByKey" => {
            let loc = req.args.get(1).or_else(|| req.args.first()).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_heroes_treasure");
                    let mut prizes = obj_nested(&st, "prize_info");
                    let k = loc.to_string();
                    if prizes.contains_key(&k) {
                        return Err(PlayerError::InvalidParameter("already_opened".into()));
                    }
                    let is_ult = prizes.len() >= 8;
                    prizes.insert(k, PlayerJson::from(1u32));
                    st.insert("prize_info".into(), PlayerJson::Object(prizes));
                    if m == "activityHeroesTreasure.openTreasureChestByGold" {
                        st.insert("buy_num".into(), PlayerJson::from(obj_u64(&st, "buy_num", 0).saturating_add(1)));
                    }
                    set_sub_obj(p, "act_heroes_treasure", st);
                    Ok((grant_triplets(p, &[(2, 0, 150), (4, 16_012, 1)], now_ts)?.0, is_ult))
                },
                |_, is_ult| {
                    vmap!(
                        "location" => loc as i32,
                        "info" => Value::dense_array(vec![Value::Int(2), Value::Int(0), Value::Int(150)]),
                        "is_ultimate" => is_ult,
                    )
                },
            )
        }

        "activityHeroesTreasure.quickOpenTreasureChest" => ctx.mutate_sync(
            |p| {
                let mut st = get_sub_obj(p, "act_heroes_treasure");
                let mut prizes = obj_nested(&st, "prize_info");
                let mut opened = Vec::new();
                for loc in 1..=16u32 {
                    if opened.len() >= 3 {
                        break;
                    }
                    if let std::collections::btree_map::Entry::Vacant(e) = prizes.entry(loc.to_string()) {
                        e.insert(PlayerJson::from(1u32));
                        opened.push(loc);
                    }
                }
                if opened.is_empty() {
                    return Err(PlayerError::InvalidParameter("layer_already_cleared".into()));
                }
                st.insert("prize_info".into(), PlayerJson::Object(prizes));
                st.insert("buy_num".into(), PlayerJson::from(obj_u64(&st, "buy_num", 0).saturating_add(opened.len() as u64)));
                set_sub_obj(p, "act_heroes_treasure", st);
                let (d, _) = grant_triplets(p, &[(2, 0, (150 * opened.len()) as u64)], now_ts)?;
                Ok((d, opened))
            },
            |_, opened| {
                Value::dense_array(
                    opened
                        .into_iter()
                        .map(|loc| {
                            vmap!(
                                "location" => loc as i32,
                                "info" => Value::dense_array(vec![Value::Int(2), Value::Int(0), Value::Int(150)]),
                                "is_ultimate" => false,
                            )
                        })
                        .collect(),
                )
            },
        ),

        "activityPowerWheel.buyToken" => {
            let count = req.args.first().and_then(Value::as_i64).unwrap_or(1).clamp(1, 100) as u64;
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_power_wheel");
                st.insert("tokens_bought".into(), PlayerJson::from(obj_u64(&st, "tokens_bought", 0).saturating_add(count)));
                set_sub_obj(p, "act_power_wheel", st);
                Ok(Value::String("ok".into()))
            })
        }

        "activityPowerWheel.singleWheel" | "activityPowerWheel.multiWheel" => {
            let wheel_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).clamp(1, 2) as u32;
            let spins: u64 = if m == "activityPowerWheel.multiWheel" { 10 } else { 1 };
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_power_wheel");
                    for k in ["integral_total", "integral_today"] {
                        st.insert(k.into(), PlayerJson::from(obj_u64(&st, k, 0).saturating_add(10 * spins)));
                    }
                    let mut va_num = obj_nested(&st, "va_num");
                    let wk = wheel_id.to_string();
                    va_num.insert(wk.clone(), PlayerJson::from(obj_u64(&va_num, &wk, 0).saturating_add(spins)));
                    st.insert("va_num".into(), PlayerJson::Object(va_num));
                    if spins == 1 {
                        let mut va_free = obj_nested(&st, "va_free_num");
                        let fn_cur = obj_u64(&va_free, &wk, 1);
                        if fn_cur > 0 {
                            va_free.insert(wk, PlayerJson::from(fn_cur - 1));
                            st.insert("va_free_num".into(), PlayerJson::Object(va_free));
                        }
                    }
                    set_sub_obj(p, "act_power_wheel", st);
                    Ok((grant_triplets(p, &[(2, 0, 100 * spins)], now_ts)?.0, ()))
                },
                |_, ()| vmap!("id" => 0, "gold" => 0, "reward" => triplets_to_amf3(&[(2, 0, 100 * spins)])),
            )
        }

        "activitySecretEdict.sign"
        | "activitySecretEdict.supSign"
        | "activitySecretEdict.continueRecvSignReawrd"
        | "activitySecretEdict.recvEdictReward"
        | "activitySecretEdict.oneKeyRecvEdictReward"
        | "activitySecretEdict.recvGiftReward"
        | "activitySecretEdict.oneKeyRecvGiftReawrd"
        | "activitySecretEdict.recvTaskReward"
        | "activitySecretEdict.useVoucher" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let bucket = match m {
                "activitySecretEdict.sign" | "activitySecretEdict.supSign" | "activitySecretEdict.continueRecvSignReawrd" => "sign_info",
                "activitySecretEdict.recvEdictReward" | "activitySecretEdict.oneKeyRecvEdictReward" => "edict_info",
                "activitySecretEdict.recvTaskReward" => "task_info",
                "activitySecretEdict.useVoucher" => "gift_info",
                _ => "gift_recv_reward",
            };
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_secret_edict");
                let mut sub = obj_nested(&st, bucket);
                let k = format!("{m}_{rid}");
                if sub.contains_key(&k) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                sub.insert(k, PlayerJson::from(1u32));
                st.insert(bucket.into(), PlayerJson::Object(sub));
                st.insert("score".into(), PlayerJson::from(obj_u64(&st, "score", 0).saturating_add(20)));
                if m == "activitySecretEdict.useVoucher" {
                    let mut gi = obj_nested(&st, "gift_info");
                    let rk = rid.to_string();
                    gi.insert(rk.clone(), PlayerJson::from(obj_u64(&gi, &rk, 0).saturating_add(1)));
                    st.insert("gift_info".into(), PlayerJson::Object(gi));
                    st.insert("gift_buy_count".into(), PlayerJson::from(obj_u64(&st, "gift_buy_count", 0).saturating_add(1)));
                }
                set_sub_obj(p, "act_secret_edict", st);
                Ok(grant_triplets(p, &[(2, 0, 150), (1, 0, 100_000)], now_ts)?.0)
            })
        }

        "activityFestivalFireworks.exchangeFireworks"
        | "activityFestivalFireworks.setFireworks"
        | "activityFestivalFireworks.receiveFireworksReward"
        | "activityFestivalFireworks.seekFireworks" => {
            let id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let count = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).clamp(1, 50) as u64;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_festival_fireworks");
                    let k = id.to_string();
                    match m {
                        "activityFestivalFireworks.exchangeFireworks" => {
                            let mut ex = obj_nested(&st, "exchange");
                            ex.insert(k.clone(), PlayerJson::from(obj_u64(&ex, &k, 0).saturating_add(count)));
                            st.insert("exchange".into(), PlayerJson::Object(ex));
                        }
                        "activityFestivalFireworks.setFireworks" => {
                            let mut sl = obj_nested(&st, "set_log");
                            sl.insert(k.clone(), PlayerJson::from(obj_u64(&sl, &k, 0).saturating_add(count)));
                            st.insert("set_log".into(), PlayerJson::Object(sl));
                        }
                        "activityFestivalFireworks.receiveFireworksReward" => {
                            st.insert("recv_times".into(), PlayerJson::from(obj_u64(&st, "recv_times", 0).saturating_add(1)));
                            st.insert("unrecv".into(), PlayerJson::empty_object());
                        }
                        _ => {}
                    }
                    set_sub_obj(p, "act_festival_fireworks", st);
                    Ok((grant_triplets(p, &[(2, 0, 100), (1, 0, 50_000)], now_ts)?.0, ()))
                },
                |_, ()| {
                    if m == "activityFestivalFireworks.setFireworks" {
                        vmap!("reward" => triplets_to_amf3(&[(2, 0, 100)]))
                    } else {
                        Value::String("ok".into())
                    }
                },
            )
        }

        "activityFestivalValentine.singleBuy" | "activityFestivalValentine.multiBuy" => {
            let draws: u64 = if m == "activityFestivalValentine.multiBuy" { 10 } else { 1 };
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_festival_valentine");
                    let new_pt = obj_u64(&st, "point", 0).saturating_add(10 * draws);
                    st.insert("point".into(), PlayerJson::from(new_pt));
                    set_sub_obj(p, "act_festival_valentine", st);
                    Ok((grant_triplets(p, &[(2, 0, 100 * draws)], now_ts)?.0, new_pt))
                },
                |_, pt| vmap!("reward_id" => 1, "point" => pt as i32, "reward" => triplets_to_amf3(&[(2, 0, 100 * draws)])),
            )
        }

        "festivalYuanXiao.make" | "festivalYuanXiao.buy" | "festivalYuanXiao.receiveBox" | "festivalYuanXiao.receiveRecharge" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(0) as u32;
            let count = req.args.get(2).or_else(|| req.args.get(1)).and_then(Value::as_i64).unwrap_or(1).clamp(1, 50) as u64;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_festival_yuanxiao");
                let k = rid.to_string();
                match m {
                    "festivalYuanXiao.make" => {
                        st.insert("point".into(), PlayerJson::from(obj_u64(&st, "point", 0).saturating_add(10 * count)));
                    }
                    "festivalYuanXiao.buy" => {
                        let mut vb = obj_nested(&st, "va_buy");
                        vb.insert(k.clone(), PlayerJson::from(obj_u64(&vb, &k, 0).saturating_add(count)));
                        st.insert("va_buy".into(), PlayerJson::Object(vb));
                    }
                    "festivalYuanXiao.receiveBox" => {
                        let mut vx = obj_nested(&st, "va_box");
                        if vx.contains_key(&k) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        vx.insert(k, PlayerJson::from(rid));
                        st.insert("va_box".into(), PlayerJson::Object(vx));
                    }
                    _ => {
                        let mut vr = obj_nested(&st, "va_recharge");
                        if vr.contains_key(&k) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        vr.insert(k, PlayerJson::from(1u32));
                        st.insert("va_recharge".into(), PlayerJson::Object(vr));
                    }
                }
                set_sub_obj(p, "act_festival_yuanxiao", st);
                Ok(grant_triplets(p, &[(2, 0, 150), (1, 0, 50_000)], now_ts)?.0)
            })
        }

        "activityJigsaw.giveLove" | "activityJigsaw.openLetter" | "activityJigsaw.recieveReward" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_jigsaw");
                match m {
                    "activityJigsaw.giveLove" => {
                        st.insert("love".into(), PlayerJson::from(obj_u64(&st, "love", 0).saturating_add(1)));
                    }
                    "activityJigsaw.openLetter" => {
                        if obj_u64(&st, "lettreId", 0) > 0 {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        st.insert("lettreId".into(), PlayerJson::from(rid));
                    }
                    _ => {
                        let mut recv = obj_nested(&st, "received");
                        let k = rid.to_string();
                        if recv.contains_key(&k) {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        recv.insert(k, PlayerJson::from(1u32));
                        st.insert("received".into(), PlayerJson::Object(recv));
                    }
                }
                set_sub_obj(p, "act_jigsaw", st);
                Ok(grant_triplets(p, &[(2, 0, 150), (1, 0, 50_000)], now_ts)?.0)
            })
        }

        "activityRareTreasure.generatePool" | "activityRareTreasure.reset" => ctx.mutate_quiet(|p| {
            let mut st = get_sub_obj(p, "act_rare_treasure");
            if m == "activityRareTreasure.generatePool" {
                st.insert("pool_generate".into(), PlayerJson::from(1u32));
            } else {
                st.insert("reset_count".into(), PlayerJson::from(obj_u64(&st, "reset_count", 0).saturating_add(1)));
                st.insert("pool_generate".into(), PlayerJson::from(0u32));
                st.insert("received".into(), PlayerJson::empty_object());
            }
            set_sub_obj(p, "act_rare_treasure", st);
            Ok(Value::String("ok".into()))
        }),

        "opencarnival.receiveDailyReward"
        | "opencarnival.receiveActiveReward"
        | "opencarnival.receiveRechargeReward"
        | "opencarnival.receiveDiscountReward"
        | "opencarnivaltwo.buyDiscount"
        | "opencarnivaltwo.receiveDailyReward"
        | "opencarnivaltwo.receiveActiveReward"
        | "opencarnivaltwo.receiveRechargeReward"
        | "opencarnivaltwo.receiveDiscountReward"
        | "opencarnivalthree.buyDiscount"
        | "opencarnivalthree.receiveDailyReward"
        | "opencarnivalthree.receiveActiveReward"
        | "opencarnivalthree.receiveRechargeReward"
        | "opencarnivalthree.receiveDiscountReward" => {
            let key = if m.starts_with("opencarnivaltwo.") {
                "open_carnival_2"
            } else if m.starts_with("opencarnivalthree.") {
                "open_carnival_3"
            } else {
                "open_carnival_1"
            };
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let arg1 = req.args.get(1).and_then(Value::as_i64).unwrap_or(0).max(0) as u32;
            let claim_key = if arg1 > 0 { format!("{m}_{rid}_{arg1}") } else { format!("{m}_{rid}") };
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, key);
                let mut claimed = obj_nested(&st, "claimed");
                if claimed.contains_key(&claim_key) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                claimed.insert(claim_key, PlayerJson::from(1u32));
                st.insert("claimed".into(), PlayerJson::Object(claimed));
                if m.ends_with(".receiveDailyReward") {
                    let mut dc = obj_nested(&st, "daily_claimed");
                    dc.insert(rid.to_string(), PlayerJson::from(1u32));
                    st.insert("daily_claimed".into(), PlayerJson::Object(dc));
                } else if m.ends_with(".receiveDiscountReward") || m.ends_with(".buyDiscount") {
                    let mut dsc = obj_nested(&st, "discount_claimed");
                    dsc.insert(rid.to_string(), PlayerJson::from(1u32));
                    st.insert("discount_claimed".into(), PlayerJson::Object(dsc));
                } else if m.ends_with(".receiveRechargeReward") {
                    let mut rc = obj_nested(&st, "recharge_claimed");
                    let dk = rid.to_string();
                    let mut arr = rc
                        .get(&dk)
                        .and_then(PlayerJson::as_array)
                        .map(<[PlayerJson]>::to_vec)
                        .unwrap_or_default();
                    arr.push(PlayerJson::from(arg1.max(1)));
                    rc.insert(dk, PlayerJson::Array(arr));
                    st.insert("recharge_claimed".into(), PlayerJson::Object(rc));
                }
                set_sub_obj(p, key, st);
                Ok(grant_triplets(p, &[(2, 0, 200), (1, 0, 100_000), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "friend.requestFriend"
        | "friend.requestFriendByName"
        | "friend.addFriend"
        | "friend.delFriend"
        | "friend.refuseFriend"
        | "friend.addBlack"
        | "friend.delBlack"
        | "friend.sendMsg" => {
            let target_uid = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as u64;
            let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                let mut fobj = get_sub_obj(p, "friends_state");
                let mut list = obj_nested(&fobj, "friends");
                if target_uid > 0 {
                    match m {
                        "friend.addFriend" | "friend.requestFriend" => {
                            list.insert(target_uid.to_string(), PlayerJson::from(1u32));
                        }
                        "friend.delFriend" | "friend.addBlack" => {
                            list.remove(&target_uid.to_string());
                        }
                        _ => {}
                    }
                }
                fobj.insert("friends".into(), PlayerJson::Object(list));
                set_sub_obj(p, "friends_state", fobj);
                Ok(())
            });
            rpc_ok_str()
        }

        "friendEnergy.presentEnergy"
        | "friendEnergy.presentEnergyForList"
        | "friendEnergy.receiveEnergy"
        | "friendEnergy.oneKeyReceiveAndPresent" => {
            if matches!(m, "friendEnergy.receiveEnergy" | "friendEnergy.oneKeyReceiveAndPresent") {
                let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                    p.grant_currency(CurrencyType::Energy, 10, now_ts);
                    Ok(())
                });
            }
            ctx.finish_sync(None, &[], true, Vec::new(), Vec::new(), false, |_| Value::String("ok".into()))
        }

        "juBaoPen.recieveReward" => {
            let rtype = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let day = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "ju_bao_pen");
                let mut vr = obj_nested(&st, "va_reward");
                let tk = rtype.to_string();
                let mut arr = vr.get(&tk).and_then(PlayerJson::as_array).map(<[PlayerJson]>::to_vec).unwrap_or_default();
                if arr.iter().any(|x| x.as_u64() == Some(u64::from(day))) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                arr.push(PlayerJson::from(day));
                vr.insert(tk, PlayerJson::Array(arr));
                st.insert("va_reward".into(), PlayerJson::Object(vr));
                set_sub_obj(p, "ju_bao_pen", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "timeLimitRecharge.recieveReward" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "time_limit_recharge");
                let mut ri = obj_nested(&st, "recieve_info");
                let k = rid.to_string();
                ri.insert(k.clone(), PlayerJson::from(obj_u64(&ri, &k, 0) + 1));
                st.insert("recieve_info".into(), PlayerJson::Object(ri));
                set_sub_obj(p, "time_limit_recharge", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "activityRechargeCustomize.chooseRewardGift" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let sel_val = req.args.get(1).cloned().unwrap_or_else(Value::empty_array);
            ctx.mutate_quiet(|p| {
                let mut st = get_sub_obj(p, "act_recharge_customize");
                let mut rw_info = obj_nested(&st, "reward_info");
                let mut sub = BTreeMap::new();
                for idx in 1..=16u32 {
                    let sk = idx.to_string();
                    let opt_v = sel_val.get_field(&sk).or_else(|| {
                        if let Value::Array { dense, .. } = &sel_val {
                            dense.get((idx - 1) as usize)
                        } else {
                            None
                        }
                    });
                    if let Some(n) = opt_v.and_then(val_as_i64_loose) {
                        sub.insert(sk, PlayerJson::from(n.max(0) as u64));
                    }
                }
                rw_info.insert(rid.to_string(), PlayerJson::Object(sub));
                st.insert("reward_info".into(), PlayerJson::Object(rw_info));
                set_sub_obj(p, "act_recharge_customize", st);
                Ok(Value::String("ok".into()))
            })
        }

        "activityRechargeCustomize.receiveReward" => {
            let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_recharge_customize");
                let mut gi = obj_nested(&st, "get_info");
                let mut ni = obj_nested(&st, "num_info");
                let k = rid.to_string();
                let avail = obj_u64(&gi, &k, 0);
                if avail > 0 {
                    gi.insert(k.clone(), PlayerJson::from(avail - 1));
                }
                ni.insert(k.clone(), PlayerJson::from(obj_u64(&ni, &k, 0) + 1));
                st.insert("get_info".into(), PlayerJson::Object(gi));
                st.insert("num_info".into(), PlayerJson::Object(ni));
                set_sub_obj(p, "act_recharge_customize", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "activityTimeLimitGift.receiveReward" => {
            let cfg_idx = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let rech_idx = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "act_time_limit_gift");
                    let mut slots = obj_nested(&st, "slots");
                    let sk = format!("{cfg_idx}_{rech_idx}");
                    let mut slot = obj_nested(&slots, &sk);
                    if obj_u64(&slot, "recv_time", 0) > 0 {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    slot.insert("recv_time".into(), PlayerJson::from(now_ts));
                    slots.insert(sk, PlayerJson::Object(slot));
                    st.insert("slots".into(), PlayerJson::Object(slots));
                    set_sub_obj(p, "act_time_limit_gift", st);
                    Ok((grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0, ()))
                },
                |_, ()| vmap!("ret" => "ok"),
            )
        }

        "activityForwardPurchase.useVoucher" => {
            let item_id = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let pay_id = req.args.get(2).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_forward_purchase");
                let mut va_buy = obj_nested(&st, "va_buy");
                let tk = item_id.to_string();
                let pk = pay_id.to_string();
                let mut sub = obj_nested(&va_buy, &tk);
                sub.insert(pk.clone(), PlayerJson::from(obj_u64(&sub, &pk, 0) + 1));
                va_buy.insert(tk, PlayerJson::Object(sub));
                st.insert("va_buy".into(), PlayerJson::Object(va_buy));
                set_sub_obj(p, "act_forward_purchase", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "activityAllServerGift.recvFreeReward"
        | "activityAllServerGift.recvAllBuyReward"
        | "activityAllServerGift.recvAllBuyLimitReward"
        | "activityAllServerGift.recvTaskReward"
        | "activityAllServerGift.oneKeyRecvTaskReward"
        | "activityAllServerGift.userVoucher" => {
            let a0 = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let a1 = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "act_all_server_gift");
                match m {
                    "activityAllServerGift.recvFreeReward" => {
                        let mut f = obj_nested(&st, "free");
                        f.insert(a0.to_string(), PlayerJson::from(1u32));
                        st.insert("free".into(), PlayerJson::Object(f));
                    }
                    "activityAllServerGift.recvAllBuyReward" => {
                        let mut r = obj_nested(&st, "all_buy_reward");
                        r.insert(a0.to_string(), PlayerJson::from(1u32));
                        st.insert("all_buy_reward".into(), PlayerJson::Object(r));
                    }
                    "activityAllServerGift.recvAllBuyLimitReward" => {
                        let mut r = obj_nested(&st, "all_buy_limit_reward");
                        r.insert(a0.to_string(), PlayerJson::from(1u32));
                        st.insert("all_buy_limit_reward".into(), PlayerJson::Object(r));
                    }
                    "activityAllServerGift.userVoucher" => {
                        let mut b = obj_nested(&st, "buy");
                        let dk = a0.to_string();
                        b.insert(dk.clone(), PlayerJson::from(obj_u64(&b, &dk, 0) + 1));
                        st.insert("buy".into(), PlayerJson::Object(b));
                    }
                    _ => {
                        let mut t = obj_nested(&st, "task");
                        let mut sub = obj_nested(&t, &a0.to_string());
                        sub.insert(a1.to_string(), PlayerJson::from(1u32));
                        t.insert(a0.to_string(), PlayerJson::Object(sub));
                        st.insert("task".into(), PlayerJson::Object(t));
                    }
                }
                set_sub_obj(p, "act_all_server_gift", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "halidomCollection.equipHalidom"
        | "halidomCollection.unloadHalidom"
        | "halidomCollection.recvReward"
        | "halidomCollection.recvCardDailyReward"
        | "halidomCollection.quickRecvReward"
        | "halidomCollection.useVoucher" => {
            if m == "halidomCollection.useVoucher" {
                return mutate_voucher(&mut ctx, &[19_901, 19_902], 880, |p| {
                    let (d, _) = grant_triplets(p, &[(4, 19_238, 2_000), (4, 21_045, 2), (4, 28_066, 2), (2, 0, 880)], now_ts)?;
                    let mut st = get_sub_obj(p, "halidom_idle");
                    st.insert("card_end_time".into(), PlayerJson::from(now_ts.saturating_add(7 * 86_400)));
                    st.insert("fast_recv".into(), PlayerJson::from(obj_u64(&st, "fast_recv", 1) + 3));
                    set_sub_obj(p, "halidom_idle", st);
                    let push = S2cEnvelope::push("halidomCollection.pushNormalPay", vmap!("id" => 1, "vipExp" => 880, "voucher" => 0)).with_time(now_i64);
                    Ok((d, Vec::new(), push))
                });
            }
            ctx.mutate_sync(
                |p| {
                    let mut st = get_sub_obj(p, "halidom_idle");
                    if m == "halidomCollection.recvCardDailyReward" {
                        st.insert("card_daily_reward".into(), PlayerJson::Bool(true));
                    } else if m == "halidomCollection.quickRecvReward" {
                        let fr = obj_u64(&st, "fast_recv", 1);
                        st.insert("fast_recv".into(), PlayerJson::from(fr.saturating_sub(1)));
                    }
                    st.insert("last_recv_time".into(), PlayerJson::from(now_ts));
                    set_sub_obj(p, "halidom_idle", st);
                    Ok((grant_triplets(p, &[(4, 19_238, 200), (2, 0, 100)], now_ts)?.0, ()))
                },
                |_, ()| {
                    if matches!(m, "halidomCollection.recvReward" | "halidomCollection.quickRecvReward") {
                        vmap!("ret" => "ok", "last_recv_time" => u64_to_amf3(now_ts), "reward" => triplets_to_amf3(&[(4, 19_238, 200), (2, 0, 100)]))
                    } else {
                        Value::String("ok".into())
                    }
                },
            )
        }

        "crossServerRobGrain.recvWeeklyCardDailyReward"
        | "crossServerRobGrain.useVoucher"
        | "crossServerRobGrain.useVoucherByWeeklyCard" => {
            if matches!(m, "crossServerRobGrain.useVoucher" | "crossServerRobGrain.useVoucherByWeeklyCard") {
                let item_id = if m == "crossServerRobGrain.useVoucherByWeeklyCard" {
                    30
                } else {
                    req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32
                };
                let cb = if is_tm { "tmCrossServerRobGrain.pushNormalPay" } else { "crossServerRobGrain.pushNormalPay" };
                return mutate_voucher(&mut ctx, &[19_901, 19_902], 300, |p| {
                    let (d, _) = grant_triplets(p, &[(2, 0, 300)], now_ts)?;
                    let mut st = get_sub_obj(p, "cross_rob_grain");
                    if item_id == 30 {
                        st.insert("card_end_time".into(), PlayerJson::from(now_ts.saturating_add(7 * 86_400)));
                        st.insert("card_daily_reward".into(), PlayerJson::Bool(false));
                    } else {
                        st.insert("recharge_1".into(), PlayerJson::from(obj_u64(&st, "recharge_1", 0) + 1));
                        st.insert("fast_self_trans_num".into(), PlayerJson::from(obj_u64(&st, "fast_self_trans_num", 0) + 1));
                    }
                    set_sub_obj(p, "cross_rob_grain", st);
                    let push = S2cEnvelope::push(cb, vmap!("id" => item_id as i32, "vipExp" => 300, "voucher" => 0)).with_time(now_i64);
                    Ok((d, Vec::new(), push))
                });
            }
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "cross_rob_grain");
                st.insert("card_daily_reward".into(), PlayerJson::Bool(true));
                set_sub_obj(p, "cross_rob_grain", st);
                Ok(grant_triplets(p, &[(2, 0, 150)], now_ts)?.0)
            })
        }

        "CGClanBattle.receiveScoreReward"
        | "CGClanBattle.useVoucher"
        | "CGClanBattle.getRank"
        | "CGClanBattle.getScoreRankAll"
        | "CGClanBattle.getOpponentMemberInfo"
        | "CGClanBattle.getTopMvp"
        | "CGClanBattle.getGuildInfo" => match m {
            "CGClanBattle.receiveScoreReward" => {
                let box_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
                ctx.mutate_sync_ok(|p| {
                    let mut st = get_sub_obj(p, "cg_clan_battle");
                    let mut sr = obj_nested(&st, "scoreReward");
                    sr.insert(box_id.to_string(), PlayerJson::from(1u32));
                    st.insert("scoreReward".into(), PlayerJson::Object(sr));
                    set_sub_obj(p, "cg_clan_battle", st);
                    Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
                })
            }
            "CGClanBattle.useVoucher" => {
                let gid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
                mutate_voucher(&mut ctx, &[19_901, 19_902], 300, |p| {
                    let (d, _) = grant_triplets(p, &[(2, 0, 300), (4, 16_012, 3)], now_ts)?;
                    let mut st = get_sub_obj(p, "cg_clan_battle");
                    let mut ri = obj_nested(&st, "rechargeInfo");
                    let k = gid.to_string();
                    ri.insert(k.clone(), PlayerJson::from(obj_u64(&ri, &k, 0) + 1));
                    st.insert("rechargeInfo".into(), PlayerJson::Object(ri));
                    set_sub_obj(p, "cg_clan_battle", st);
                    let push = S2cEnvelope::push("activityClanBattle.buy", vmap!("id" => gid as i32, "buy_num" => 1, "exp" => 300, "voucher_num" => 0)).with_time(now_i64);
                    Ok((d, Vec::new(), push))
                })
            }
            _ => rpc_ok(Value::empty_array()),
        },

        "activitySixYearFund.recReward" | "activitySixYearFund.recAllBuyReward" => {
            let ftype = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let day = req.args.get(1).and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_ok(|p| {
                let mut st = get_sub_obj(p, "six_year_fund");
                if m == "activitySixYearFund.recAllBuyReward" {
                    st.insert("recAllBuyReward".into(), PlayerJson::Bool(true));
                } else {
                    let mut rec = obj_nested(&st, "rewardRecInfo");
                    let tk = ftype.to_string();
                    let mut arr = rec.get(&tk).and_then(PlayerJson::as_array).map(<[PlayerJson]>::to_vec).unwrap_or_default();
                    if !arr.iter().any(|x| x.as_u64() == Some(u64::from(day))) {
                        arr.push(PlayerJson::from(day));
                    }
                    rec.insert(tk, PlayerJson::Array(arr));
                    st.insert("rewardRecInfo".into(), PlayerJson::Object(rec));
                }
                set_sub_obj(p, "six_year_fund", st);
                Ok(grant_triplets(p, &[(2, 0, 200), (4, 16_012, 2)], now_ts)?.0)
            })
        }

        "activitytask.recieveReward"
        | "activitySignInJoy.sign"
        | "activitySignInJoy.addUpSign"
        | "activityAnniversary6SignIn.receiveSignRewards"
        | "activityFestivalReturn.receiveReward"
        | "activitySaveGoldExchange.getReward"
        | "activitySaveGoldExchange.getTaskReward"
        | "activitySevenStar.recReward"
        | "activityBusinessman.buyDiscount"
        | "activityBusinessman.receiveAllBenefit"
        | "activityBusinessman.receiveRechargeGold"
        | "activity4YearBonFire.random"
        | "activity4YearBonFire.receiveServerReward"
        | "activityFestivalCeremony.fetchRechargeReward"
        | "activityFestivalCeremony.fetchScoreReward"
        | "activityFestivalCeremony.oneKeyFetchReward"
        | "festivalActivity.receiveReward"
        | "activityDream.receiveReward"
        | "activityDream.useVoucher"
        | "activityHunShiXiLianAct.recvScoreBox"
        | "activityHunShiXiLianAct.recvTaskReward"
        | "activityHunShiXiLianAct.useVoucher"
        | "activityCounsellorXiLian.recvScoreBox"
        | "activityCounsellorXiLian.recvTaskReward"
        | "activityCounsellorXiLian.buyFreeGift"
        | "activityCounsellorXiLian.useVoucher"
        | "activityCounsellorXiLian.recvFundReward"
        | "activityCounsellorXiLian.recvChargeReward"
        | "activityRechargeGiftDraw.receiveDailyBox"
        | "activityRechargeGiftDraw.receiveGiftReward"
        | "activityRechargeGiftDraw.receiveFinalReward"
        | "activityActiveCelebration.recReward"
        | "activityActiveCelebration.recAllReward"
        | "activityActiveCelebration.useVoucher"
        | "activityTopAnimalRecharge.useVoucher" => {
            let arg_id = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
            let prefix = m.split('.').next().unwrap_or(m);
            let is_rep = matches!(
                m,
                "activity4YearBonFire.random" | "activityRechargeCustomize.chooseRewardGift" | "activityBusinessman.buyDiscount"
            );
            ctx.mutate_sync_ok(|p| {
                let mut all_rot = get_sub_obj(p, "rotating_event_state");
                let mut ev = obj_nested(&all_rot, prefix);
                let ckey = format!("{m}_{arg_id}");
                if !is_rep && ev.contains_key(&ckey) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                let next = obj_u64(&ev, &ckey, 0).saturating_add(1);
                ev.insert(ckey.clone(), PlayerJson::from(next));
                all_rot.insert(prefix.into(), PlayerJson::Object(ev));
                set_sub_obj(p, "rotating_event_state", all_rot);
                if matches!(m, "activityDream.receiveReward" | "activityDream.useVoucher") {
                    let mut dr = get_sub_obj(p, "act_dream");
                    dr.insert("curReward".into(), PlayerJson::from(obj_u64(&dr, "curReward", 1).max(1) + 1));
                    set_sub_obj(p, "act_dream", dr);
                }
                let mut claims = get_sub_obj(p, "rotating_event_claims");
                claims.insert(ckey, PlayerJson::from(next));
                set_sub_obj(p, "rotating_event_claims", claims);
                Ok(grant_triplets(p, &[(2, 0, 150), (1, 0, 100_000), (4, 16_012, 1)], now_ts)?.0)
            })
        }

        _ => None,
    }
}
