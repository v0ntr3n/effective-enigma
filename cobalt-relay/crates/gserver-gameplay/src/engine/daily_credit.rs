//! Compact Daily Task credit helpers shared across `GameplayEngine` dispatchers.

use crate::battle_copy::DailyTaskEngine;
use crate::protocol::{DtoValue, PushPacket};
use crate::shop_pub::ShopEngine;

pub(super) fn credit_daily_tasks(
    dt: &mut DailyTaskEngine,
    uid: u64,
    task_ids: &[u32],
    add_num: u32,
    pushes: &mut Vec<PushPacket>,
) {
    for &tid in task_ids {
        if let Some(tp) = dt.record_progress_push(uid, tid, add_num) {
            pushes.push(tp);
        }
    }
}

pub(super) fn credit_shop_pill_task(
    shop: &ShopEngine,
    dt: &mut DailyTaskEngine,
    uid: u64,
    (shop_type, is_tm, idx, id, buy_num): (u32, bool, u32, u32, u32),
    pushes: &mut Vec<PushPacket>,
) {
    if buy_num == 0 {
        return;
    }
    let resolved_tid = shop
        .offer_item_tid(uid, shop_type, is_tm, idx, id)
        .unwrap_or(id);
    let task_id = match (shop_type, idx, id, resolved_tid) {
        (_, _, 101 | 22_102, _) | (_, _, _, 22_102) => Some(10u32),
        (8, 1, _, _) | (8, _, 1, _) => Some(10u32),
        (_, _, 102 | 22_202, _) | (_, _, _, 22_202) => Some(11u32),
        (8, 2, _, _) | (8, _, 2, _) => Some(11u32),
        _ => None,
    };
    if let Some(tid) = task_id {
        credit_daily_tasks(dt, uid, &[tid], buy_num, pushes);
    }
}

pub(super) fn credit_normal_shop_auto_buy_tasks(
    shop: &ShopEngine,
    dt: &mut DailyTaskEngine,
    uid: u64,
    (shop_type, is_tm): (u32, bool),
    quick_tb: &[(u32, u32, u32)],
    res_dto: &DtoValue,
    pushes: &mut Vec<PushPacket>,
) {
    let Some(arr) = res_dto.as_array() else {
        return;
    };
    for entry in arr {
        let Some(pair) = entry.as_array() else {
            continue;
        };
        let gid = pair.first().and_then(DtoValue::as_u32).unwrap_or(0);
        let bought = pair.get(1).and_then(DtoValue::as_u32).unwrap_or(0);
        let db_id = quick_tb
            .iter()
            .find(|&&(g, _, _)| g == gid)
            .map_or(gid, |&(_, d, _)| d);
        credit_shop_pill_task(
            shop,
            dt,
            uid,
            (shop_type, is_tm, gid, db_id, bought),
            pushes,
        );
    }
}
