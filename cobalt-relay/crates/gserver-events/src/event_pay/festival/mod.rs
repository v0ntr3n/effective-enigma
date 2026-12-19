//! Festival, 8/9-Year Anniversary, week gifts, daily discount, sign-in, month card claim,
//! lottery wheels, treasure chests, secret edict, fireworks, Valentine, YuanXiao, jigsaw,
//! and server-opening carnival RPC handlers.

use std::collections::BTreeMap;

use gserver_player::{BagDelta, CurrencyType, JsonValue as PlayerJson, PlayerError};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use crate::rpc_ctx::{
    arg_val, parse_optional_nonneg_u32, parse_optional_positive_u32, parse_optional_positive_u64,
    rpc_err, rpc_ok, vmap, RpcCtx, RpcResult,
};
use gserver_gameplay::state_sync::{dto_to_amf3, u64_to_amf3};

use crate::event_pay::helpers::{
    add_eight_years_currency, build_quarter_info_value, build_week_gift_info_value,
    ensure_week_gift_state, get_sub_obj, grant_triplets, is_card_pass_recharged,
    is_week_gift_state_ready, lookup_act_daily_point_row, lookup_act_daily_row,
    lookup_act_daily_shop_row, lookup_daily_recharge2_row, lookup_first_gift_tier,
    lookup_week_gift_row, mutate_grant, mutate_voucher, nested_ref, obj_bool, obj_nested, obj_u64,
    set_sub_obj, sub_obj_ref, triplets_to_amf3, try_consume_any_voucher_ticket,
    NormalizedDailyState, Triplet, QUARTER_REWARDS,
};
use crate::event_pay::instant_buy::{
    activate_quarter_pass, apply_nine_years_unlock, fulfill_act_daily_purchase,
    fulfill_daily_recharge2_charge,
};

pub(super) const EIGHT_YEARS_LUCKDRAW_POOL: [Triplet; 16] = [
    (4, 20_344, 1),
    (4, 19_127, 1),
    (4, 19_129, 1),
    (96, 0, 5),
    (96, 0, 10),
    (96, 0, 20),
    (4, 21_265, 1),
    (4, 21_264, 1),
    (4, 20_705, 1),
    (4, 24_992, 1),
    (96, 0, 1),
    (96, 0, 2),
    (96, 0, 3),
    (4, 20_911, 1),
    (4, 20_418, 1),
    (97, 0, 1),
];

pub(super) const EIGHT_YEARS_LUCKDRAW_WEIGHTS: [u64; 16] = [
    200, 400, 400, 1500, 1200, 600, 500, 400, 400, 300, 800, 1000, 1500, 200, 400, 200,
];

pub(super) const EIGHT_YEARS_TURNTABLE_JACKPOT: [Triplet; 8] = [
    (4, 20_344, 1),
    (95, 0, 10),
    (4, 20_911, 1),
    (4, 20_280, 1),
    (4, 28_634, 2),
    (4, 20_156, 1),
    (4, 28_070, 1),
    (4, 28_672, 1),
];

pub(super) const EIGHT_YEARS_TURNTABLE_WEIGHTS: [u64; 8] = [15, 20, 20, 5, 10, 10, 10, 10];

pub(super) const EIGHT_YEARS_TURNTABLE_MILESTONES: [Triplet; 10] = [
    (4, 20_344, 2),
    (4, 20_344, 3),
    (4, 20_344, 4),
    (4, 20_344, 6),
    (4, 20_344, 8),
    (4, 20_344, 10),
    (4, 20_344, 12),
    (4, 20_344, 15),
    (4, 20_344, 20),
    (4, 20_344, 30),
];

pub(super) fn pick_weighted_1based(weights: &[u64], seed: u64) -> usize {
    let total: u64 = weights.iter().copied().sum();
    if total == 0 {
        return 1;
    }
    let mut roll = (seed >> 16) % total;
    for (idx, &w) in weights.iter().enumerate() {
        if roll < w {
            return idx + 1;
        }
        roll -= w;
    }
    weights.len()
}

pub(super) fn eight_years_sign_reward(day: u32, advanced: bool) -> &'static [Triplet] {
    if advanced {
        match day {
            1 | 4 => &[(95, 0, 8), (4, 24_992, 8)],
            2 | 5 => &[(95, 0, 8), (4, 20_418, 8)],
            3 => &[(95, 0, 8), (4, 20_280, 15)],
            6 => &[(97, 0, 8), (4, 20_911, 30)],
            _ => &[(95, 0, 8), (4, 24_992, 8)],
        }
    } else {
        match day {
            1 | 3 => &[(95, 0, 3)],
            2 | 5 => &[(97, 0, 1)],
            4 => &[(95, 0, 4)],
            6 => &[(4, 20_100, 1)],
            _ => &[(95, 0, 3)],
        }
    }
}

pub(super) fn eight_years_exchange_row(id: u32) -> (u64, Triplet) {
    match id {
        1 => (30, (4, 20_344, 1)),
        2 => (8, (4, 19_129, 1)),
        3 => (10, (4, 19_127, 1)),
        4 => (80, (97, 0, 1)),
        5 => (60, (4, 20_911, 1)),
        6 => (100, (4, 20_280, 1)),
        7 => (30, (4, 28_634, 1)),
        8 => (60, (4, 28_070, 1)),
        9 => (80, (4, 28_672, 1)),
        10 => (80, (4, 28_066, 1)),
        11 => (60, (4, 20_358, 1)),
        12 => (1000, (4, 19_196, 1)),
        13 => (2000, (4, 19_197, 1)),
        _ => (30, (4, 20_344, 1)),
    }
}

pub(super) fn eight_years_lucky_gift_reward(id: u32) -> &'static [Triplet] {
    match id {
        1..=5 => &[(4, 19_129, 2), (4, 20_344, 1)],
        6..=9 => &[(4, 19_129, 4), (4, 20_344, 2)],
        10..=14 => &[(4, 19_129, 8), (4, 20_344, 4)],
        15 => &[(4, 19_129, 12), (4, 20_344, 6)],
        16 => &[(4, 19_129, 16), (4, 20_344, 8)],
        17 => &[(4, 19_129, 20), (4, 20_344, 10)],
        18 => &[(4, 19_129, 24), (4, 20_344, 12)],
        19 => &[(4, 19_129, 30), (4, 20_344, 15)],
        20 => &[(4, 19_196, 1), (4, 19_197, 1)],
        21 => &[(4, 19_194, 1), (4, 19_195, 1)],
        _ => &[(4, 19_129, 2), (4, 20_344, 1)],
    }
}

pub(super) fn eight_years_banquet_reward(id: u32) -> &'static [Triplet] {
    match id {
        1 => &[
            (4, 22_102, 10),
            (4, 22_202, 10),
            (4, 10_010, 666),
            (1, 0, 500_000),
        ],
        2 => &[(2, 0, 588), (4, 20_344, 1), (4, 19_129, 2)],
        3 => &[(2, 0, 688), (4, 20_344, 2), (4, 19_129, 4)],
        4 => &[(2, 0, 888), (4, 20_344, 3), (4, 19_129, 6)],
        5 => &[(2, 0, 3_888), (4, 20_344, 5), (4, 19_129, 10)],
        _ => &[(2, 0, 588), (4, 20_344, 1), (4, 19_129, 2)],
    }
}

pub(super) fn eight_years_task_reward(id: u32) -> &'static [Triplet] {
    match id {
        8 => &[(94, 0, 50), (95, 0, 2), (2, 0, 188)],
        15 => &[(94, 0, 100), (97, 0, 1), (2, 0, 368)],
        _ => &[(94, 0, 30), (95, 0, 1), (2, 0, 88)],
    }
}

pub(super) fn eight_years_war_reward(pid: u32, tier: u32) -> &'static [Triplet] {
    match (pid, tier) {
        (5 | 10 | 15, 1) => &[(97, 0, 1)],
        (_, 1) => &[(95, 0, 1)],
        (1 | 6 | 11, 2) => &[(95, 0, 2), (4, 21_143, 10)],
        (2 | 7 | 12, 2) => &[(95, 0, 2), (4, 15_304, 5)],
        (3 | 8 | 13, 2) => &[(95, 0, 2), (4, 24_992, 2)],
        (4 | 9 | 14, 2) => &[(95, 0, 2), (4, 20_418, 2)],
        (5, 2) => &[(97, 0, 2), (4, 20_280, 5)],
        (10, 2) => &[(97, 0, 2), (4, 20_911, 4)],
        (15, 2) => &[(97, 0, 2), (4, 21_243, 30)],
        (4 | 9 | 14, 3) => &[(95, 0, 6), (4, 20_280, 10)],
        (5 | 10, 3) => &[(97, 0, 6), (4, 20_911, 6)],
        (15, 3) => &[(97, 0, 6), (4, 20_279, 30)],
        (_, 3) => &[(95, 0, 6), (4, 20_911, 2)],
        _ => &[(95, 0, 1)],
    }
}

mod anniversary_and_online;
mod open_carnival;
mod ploy_and_daily_gifts;
mod power_wheel;
mod signin_and_month_card;
mod treasure_and_seasonal;

pub(crate) fn try_handle_festival_activities_rpc(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
    prev_tm_scope: bool,
) -> RpcResult {
    ploy_and_daily_gifts::try_handle(ctx, req, m, prev_tm_scope)
        .or_else(|| signin_and_month_card::try_handle(ctx, req, m, prev_tm_scope))
        .or_else(|| anniversary_and_online::try_handle(ctx, req, m, prev_tm_scope))
        .or_else(|| power_wheel::try_handle(ctx, req, m))
        .or_else(|| treasure_and_seasonal::try_handle(ctx, req, m, prev_tm_scope))
        .or_else(|| open_carnival::try_handle(ctx, req, m, prev_tm_scope))
}
