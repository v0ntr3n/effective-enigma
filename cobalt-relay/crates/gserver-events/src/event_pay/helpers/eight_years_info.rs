use std::collections::BTreeMap;

use gserver_gameplay::state_sync::player_json_to_amf3;
use gserver_player::{JsonValue as PlayerJson, PlayerError, PlayerProfile};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use super::state_ops::{
    empty_json_map, get_sub_obj, grant_triplets, nested_amf_ref, nested_ref, obj_bool, obj_nested,
    obj_u64, set_sub_obj, sub_obj_ref,
};
use crate::rpc_ctx::{map_player_err, rpc_err, vmap, RpcCtx, RpcResult};

fn reset_eight_years_free_gifts(
    ey: &BTreeMap<String, PlayerJson>,
    gift_map: &mut BTreeMap<String, PlayerJson>,
) {
    for k in obj_nested(ey, "free_gift_keys").keys() {
        gift_map.insert(k.clone(), PlayerJson::from(0u32));
    }
    gift_map.insert("4".into(), PlayerJson::from(0u32));
}

pub(crate) fn handle_eight_years_buy_free_gift(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
) -> RpcResult {
    let gift_id = req
        .args
        .first()
        .and_then(Value::as_i64)
        .filter(|&v| v > 0)
        .map(|v| v as u32)
        .unwrap_or(4);
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    let cb = if ctx.is_tm {
        "tmActivity8Years.pushNormalPay"
    } else {
        "activity8Years.pushNormalPay"
    };
    let delta = match ctx.store.mutate_player(ctx.uid, now_ts, |p| {
        let day_bucket = gserver_player::utc7_day_index(now_ts);
        let ey = get_sub_obj(p, "eight_years");
        let mut gi = obj_nested(&ey, "gift_info");
        let same_day = obj_u64(&ey, "free_gift_day", u64::MAX) == day_bucket;
        if !same_day {
            reset_eight_years_free_gifts(&ey, &mut gi);
        }
        let gk = gift_id.to_string();
        if obj_u64(&gi, &gk, 0) > 0 {
            return Err(PlayerError::InvalidParameter("over limit".into()));
        }
        let (d, _) = grant_triplets(p, &[(95, 0, 1), (2, 0, 188)], now_ts)?;
        let mut ey2 = get_sub_obj(p, "eight_years");
        let mut fgk = if same_day {
            obj_nested(&ey2, "free_gift_keys")
        } else {
            BTreeMap::new()
        };
        fgk.insert(gk.clone(), PlayerJson::from(1u32));
        gi.insert(gk, PlayerJson::from(1u32));
        ey2.insert("free_gift_day".into(), PlayerJson::from(day_bucket));
        ey2.insert("free_gift_keys".into(), PlayerJson::Object(fgk));
        ey2.insert("gift_info".into(), PlayerJson::Object(gi));
        set_sub_obj(p, "eight_years", ey2);
        Ok(d)
    }) {
        Ok(d) => d,
        Err(e) => return rpc_err(map_player_err(e)),
    };
    let push = S2cEnvelope::push(
        cb,
        vmap!("id" => gift_id as i32, "vipExp" => 0, "voucherNum" => 0),
    )
    .with_time(now_i64);
    ctx.finish_sync(
        Some(&delta),
        &[],
        true,
        vec![push],
        Vec::new(),
        false,
        |_| Value::String("ok".into()),
    )
}

pub(crate) fn build_eight_years_info(profile: &PlayerProfile, now_ts: u64) -> Value {
    let today = gserver_player::utc7_day_index(now_ts);
    let m = sub_obj_ref(profile, "eight_years");
    let act_day = if let Some(start_day) = m.get("cycle_start_day").and_then(PlayerJson::as_u64) {
        (today.saturating_sub(start_day) % 7 + 1) as i32
    } else {
        ((today % 7) + 1) as i32
    };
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
    if obj_u64(m, "free_gift_day", u64::MAX) != today {
        reset_eight_years_free_gifts(m, &mut gift_map);
    }
    for gid in 1..=12u32 {
        gift_map
            .entry(gid.to_string())
            .or_insert_with(|| PlayerJson::from(0u32));
    }
    let same_day = obj_u64(m, "task_day_bucket", u64::MAX) == today;
    let task_claimed = if same_day {
        nested_ref(m, "task_claimed")
    } else {
        empty_json_map()
    };
    let task_progress = if same_day {
        nested_ref(m, "task_progress")
    } else {
        empty_json_map()
    };
    let task_entries: Vec<(String, Value)> = crate::gameplay_dispatch::EIGHT_YEARS_TASKS
        .iter()
        .map(|&(tid, goal)| {
            let tk = tid.to_string();
            let rate = obj_u64(task_progress, &tk, 0) as u32;
            let st = if obj_bool(task_claimed, &tk, false) {
                3
            } else if rate >= goal {
                2
            } else {
                1
            };
            (tk, vmap!("rate" => rate as i32, "status" => st))
        })
        .collect();
    let lucky_daily_claimed = obj_u64(m, "lucky_daily_day", u64::MAX) == today
        && obj_bool(m, "lucky_daily_reward", false);
    let dinner_score = obj_u64(m, "dinner_score", 50) as i32;
    vmap!(
        "act_day" => act_day,
        "sign" => vmap!("act_day" => act_day, "sign_info" => player_json_to_amf3(&PlayerJson::Object(sign_info_map))),
        "edict" => vmap!("edict_score" => obj_u64(m, "edict_score", 200) as i32, "edict_info" => player_json_to_amf3(&PlayerJson::Object(edict_info_map))),
        "lucky" => vmap!(
            "lucky_draw_times" => 1,
            "lucky_ticket" => obj_u64(m, "lucky_ticket", 5) as i32,
            "lucky_ticket_buy" => obj_u64(m, "lucky_ticket_buy", 0) as i32,
            "lucky_num" => obj_u64(m, "lucky_num", 3) as i32,
            "lucky_daily_reward" => lucky_daily_claimed,
        ),
        "lucky_reward" => vmap!("lucky_ticket_total" => obj_u64(m, "lucky_ticket_total", 5) as i32, "lucky_reward" => nested_amf_ref(m, "lucky_reward")),
        "year" => vmap!("year_score" => obj_u64(m, "year_score", 100) as i32, "year_exchange_info" => nested_amf_ref(m, "year_exchange_info")),
        "dinner" => vmap!("dinner_score" => dinner_score, "world_score" => 10_000 + dinner_score, "dinner_info" => nested_amf_ref(m, "dinner_info")),
        "wheel" => vmap!("wheel_ticket" => obj_u64(m, "wheel_ticket", 2) as i32, "wheel_num" => obj_u64(m, "wheel_num", 0) as i32, "wheel_reward" => nested_amf_ref(m, "wheel_reward")),
        "gift_info" => player_json_to_amf3(&PlayerJson::Object(gift_map)),
        "task_info" => Value::map(task_entries),
    )
}
