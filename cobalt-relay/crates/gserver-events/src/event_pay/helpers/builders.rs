use std::collections::BTreeMap;

use gserver_gameplay::state_sync::player_json_to_amf3;
use gserver_player::{JsonValue as PlayerJson, PlayerProfile};
use gserver_protocol::Value;

use super::state_ops::{
    empty_json_map, get_sub_obj, json_u32_array_to_amf, nested_amf_ref, nested_ref, obj_bool,
    obj_nested, obj_u64, set_sub_obj, sub_obj_ref, with_sub_obj_mut,
};
use super::tables_daily::ACT_DAILY_POINT_ROWS;
use super::tables_week_gift::ACT_WEEK_GIFT_ROWS;
use crate::rpc_ctx::vmap;

pub(crate) struct NormalizedDailyState {
    pub(crate) day_bucket: u64,
    pub(crate) week_bucket: u64,
    pub(crate) month_bucket: u64,
    pub(crate) daily_bought: BTreeMap<String, PlayerJson>,
    pub(crate) weekly_bought: BTreeMap<String, PlayerJson>,
    pub(crate) monthly_bought: BTreeMap<String, PlayerJson>,
    pub(crate) prebuy_until_day: u64,
    pub(crate) day_rec_num: u64,
    pub(crate) day_counted_bucket: u64,
    pub(crate) redeem: BTreeMap<String, PlayerJson>,
    pub(crate) recharge_sum: u64,
    pub(crate) point_claimed: BTreeMap<String, PlayerJson>,
}

impl NormalizedDailyState {
    pub(crate) fn load(profile: &PlayerProfile, now_ts: u64) -> Self {
        let (day_bucket, week_bucket, month_bucket) = (
            gserver_player::utc7_day_index(now_ts),
            gserver_player::utc7_week_index(now_ts),
            gserver_player::utc7_month_index(now_ts),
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

    pub(crate) fn is_prebuy_active(&self) -> bool {
        self.prebuy_until_day > 0 && self.day_bucket <= self.prebuy_until_day
    }

    pub(crate) fn is_bought(&self, id: u32) -> bool {
        let k = id.to_string();
        match id {
            1..=4 => obj_u64(&self.daily_bought, &k, 0) > 0,
            5 => self.is_prebuy_active(),
            6..=8 => obj_u64(&self.weekly_bought, &k, 0) > 0,
            9..=12 => obj_u64(&self.monthly_bought, &k, 0) > 0,
            _ => false,
        }
    }

    pub(crate) fn mark_bought(&mut self, id: u32) {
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

    pub(crate) fn maybe_bump_day_rec_num(&mut self, force_on_onekey: bool) {
        if ((1..=4).all(|id| self.is_bought(id)) || force_on_onekey)
            && self.day_counted_bucket != self.day_bucket
        {
            self.day_rec_num = self.day_rec_num.saturating_add(1);
            self.day_counted_bucket = self.day_bucket;
        }
    }

    pub(crate) fn can_rec_map(&self) -> Vec<(String, Value)> {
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

    pub(crate) fn save(self, profile: &mut PlayerProfile) {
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

    pub(crate) fn to_get_info_value(&self) -> Value {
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

pub(crate) fn is_card_pass_recharged(profile: &PlayerProfile, state_key: &str) -> bool {
    obj_u64(sub_obj_ref(profile, state_key), "recharge", 0) == 1
}

pub(crate) fn build_quarter_info_value(profile: &PlayerProfile, now_ts: u64) -> Value {
    let day_bucket = gserver_player::utc7_day_index(now_ts);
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

pub(crate) fn is_week_gift_state_ready(profile: &PlayerProfile, now_ts: u64) -> bool {
    let Some(wg) = profile
        .event_state
        .get("act_week_gift")
        .and_then(PlayerJson::as_object)
    else {
        return false;
    };
    let fallback_lv = u64::from(profile.level.max(1));
    for (tab, bkey, lkey, gkey, bucket) in [
        (
            1u8,
            "day_bucket",
            "day_level",
            "day_gift",
            gserver_player::utc7_day_index(now_ts),
        ),
        (
            2u8,
            "week_bucket",
            "week_level",
            "week_gift",
            gserver_player::utc7_week_index(now_ts),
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

pub(crate) fn ensure_week_gift_state(
    profile: &mut PlayerProfile,
    now_ts: u64,
) -> BTreeMap<String, PlayerJson> {
    let lv = profile.level.max(1);
    with_sub_obj_mut(profile, "act_week_gift", |wg| {
        for (tab, bkey, lkey, gkey, bucket) in [
            (
                1u8,
                "day_bucket",
                "day_level",
                "day_gift",
                gserver_player::utc7_day_index(now_ts),
            ),
            (
                2u8,
                "week_bucket",
                "week_level",
                "week_gift",
                gserver_player::utc7_week_index(now_ts),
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

pub(super) fn unlock_week_gift_by_rmb(profile: &mut PlayerProfile, rmb: u64, now_ts: u64) {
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

pub(crate) fn build_week_gift_info_value(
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

pub(crate) fn refresh_month_fund_recharge_state(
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

pub(crate) fn build_month_card_info_value(profile: &PlayerProfile, now_ts: u64) -> Value {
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

pub(super) const SINGLE_RECHARGE_TIERS: &[u64] = &[
    6, 8, 20, 30, 40, 68, 80, 98, 128, 168, 198, 200, 328, 400, 600, 648, 998, 1998, 2000,
];

pub(crate) fn build_single_recharge_value(profile: &PlayerProfile) -> Value {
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

pub(crate) fn build_sign_info_value(profile: &PlayerProfile, now_ts: u64) -> Value {
    let day_bucket = gserver_player::utc7_day_index(now_ts);
    let sign = sub_obj_ref(profile, "sign");
    let sign_num = obj_u64(sign, "sign_num", 0) as i32;
    let last_sign_time = obj_u64(sign, "last_sign_time", 0);
    let vip_sign_time = obj_u64(sign, "vip_sign_time", 0);
    let same_vip_day =
        vip_sign_time > 0 && gserver_player::utc7_day_index(vip_sign_time) == day_bucket;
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

pub(crate) fn build_active_task_shop_shop_info(profile: &PlayerProfile) -> Value {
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

pub(crate) fn build_eight_years_info(profile: &PlayerProfile, now_ts: u64) -> Value {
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
    if obj_u64(m, "free_gift_day", u64::MAX) != gserver_player::utc7_day_index(now_ts) {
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
