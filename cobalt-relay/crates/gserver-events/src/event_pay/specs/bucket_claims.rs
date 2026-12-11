use crate::event_pay::helpers::*;
use crate::rpc_ctx::*;
use std::collections::HashMap;
use std::sync::LazyLock;

use crate::event_pay::helpers::Triplet;
use gserver_player::{JsonValue as PlayerJson, PlayerError};
use gserver_protocol::{RpcRequest, Value};

use crate::event_pay::helpers::grant_triplets;
use crate::rpc_ctx::{arg_val, rpc_err, vmap, RpcCtx, RpcResult};

pub(crate) struct BucketClaimSpec {
    pub(crate) methods: &'static [&'static str],
    pub(crate) state_key: &'static str,
    pub(crate) bucket: &'static str, // "" means top-level keys inside `state_key`
    pub(crate) store_bool: bool,
    pub(crate) ret_map: bool,
    pub(crate) id_offset: u32,
    pub(crate) allow_str_key: bool,
    pub(crate) reward: &'static [Triplet],
}

pub(crate) static BUCKET_CLAIM_SPECS: &[BucketClaimSpec] = &[
    BucketClaimSpec {
        methods: &["activityLimit.getReward"],
        state_key: "act_limit",
        bucket: "received",
        store_bool: false,
        ret_map: false,
        id_offset: 0,
        allow_str_key: false,
        reward: &[(2, 0, 150), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityRechargeDouble.receiveReward"],
        state_key: "act_recharge_double",
        bucket: "received",
        store_bool: false,
        ret_map: false,
        id_offset: 0,
        allow_str_key: false,
        reward: &[(2, 0, 200), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityRechargeGift.receiveRechargeGift"],
        state_key: "act_recharge_gift",
        bucket: "received",
        store_bool: false,
        ret_map: false,
        id_offset: 0,
        allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["activityDoubleGift.useVoucher"],
        state_key: "act_double_gift",
        bucket: "vouchers",
        store_bool: false,
        ret_map: false,
        id_offset: 0,
        allow_str_key: false,
        reward: &[(2, 0, 150), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityHeroesTreasure.receiveRechargeRewards"],
        state_key: "act_heroes_treasure",
        bucket: "recharge",
        store_bool: false,
        ret_map: false,
        id_offset: 0,
        allow_str_key: false,
        reward: &[(2, 0, 150), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityHeroesTreasure.receiveTaskRewards"],
        state_key: "act_heroes_treasure",
        bucket: "task",
        store_bool: false,
        ret_map: false,
        id_offset: 0,
        allow_str_key: false,
        reward: &[(2, 0, 150), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityPowerWheel.exchangeBox"],
        state_key: "act_power_wheel",
        bucket: "va_box",
        store_bool: false,
        ret_map: false,
        id_offset: 0,
        allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["newYearGift.getBoxReward"],
        state_key: "act_new_year_gift",
        bucket: "box_info",
        store_bool: false,
        ret_map: false,
        id_offset: 0,
        allow_str_key: true,
        reward: &[(2, 0, 200), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["newYearGift.newYearGiftCode"],
        state_key: "act_new_year_gift",
        bucket: "recive_info",
        store_bool: false,
        ret_map: true,
        id_offset: 0,
        allow_str_key: true,
        reward: &[(2, 0, 200), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityFestivalValentine.receiveBoxReward"],
        state_key: "act_festival_valentine",
        bucket: "va_box",
        store_bool: false,
        ret_map: true,
        id_offset: 0,
        allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["activityHeroGift.receiveGift"],
        state_key: "act_hero_gift",
        bucket: "gottenReward",
        store_bool: false,
        ret_map: true,
        id_offset: 0,
        allow_str_key: false,
        reward: &[(2, 0, 200), (1, 0, 100_000)],
    },
    BucketClaimSpec {
        methods: &["activityRareTreasure.receiveReward"],
        state_key: "act_rare_treasure",
        bucket: "received",
        store_bool: false,
        ret_map: true,
        id_offset: 0,
        allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["activityRareTreasure.exchangeByRecharge"],
        state_key: "act_rare_treasure",
        bucket: "exchange_recharge",
        store_bool: false,
        ret_map: false,
        id_offset: 0,
        allow_str_key: false,
        reward: &[(2, 0, 200), (4, 16_012, 1)],
    },
    BucketClaimSpec {
        methods: &["levelRecharge.getReward"],
        state_key: "level_recharge",
        bucket: "",
        store_bool: false,
        ret_map: false,
        id_offset: 0,
        allow_str_key: false,
        reward: &[(2, 0, 300), (4, 22_102, 5)],
    },
];

pub(crate) static BUCKET_CLAIM_INDEX: LazyLock<HashMap<&'static str, usize>> =
    LazyLock::new(|| {
        let mut map = HashMap::with_capacity(BUCKET_CLAIM_SPECS.len() + 4);
        for (idx, spec) in BUCKET_CLAIM_SPECS.iter().enumerate() {
            for &method in spec.methods {
                map.entry(method).or_insert(idx);
            }
        }
        map
    });

#[inline]
pub(crate) fn lookup_bucket_claim_spec(method: &str) -> Option<&'static BucketClaimSpec> {
    BUCKET_CLAIM_INDEX
        .get(method)
        .map(|&idx| &BUCKET_CLAIM_SPECS[idx])
}

pub(crate) fn try_handle_bucket_claim(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    let spec = lookup_bucket_claim_spec(m)?;
    let k = if spec.allow_str_key {
        req.args
            .first()
            .and_then(|v| {
                v.as_str()
                    .map(ToOwned::to_owned)
                    .or_else(|| v.as_i64().map(|n| n.to_string()))
            })
            .unwrap_or_else(|| "1".to_string())
    } else if spec.store_bool {
        match parse_optional_positive_u32(arg_val(req, 0), "invalid_acc_id") {
            Ok(opt) => opt.unwrap_or(1).to_string(),
            Err(code) => return rpc_err(code),
        }
    } else if m == "activityPowerWheel.exchangeBox" {
        let base = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as u32;
        base.to_string()
    } else if spec.id_offset > 0 {
        let base = req.args.first().and_then(Value::as_i64).unwrap_or(0).max(0) as u32;
        (base + spec.id_offset).to_string()
    } else {
        let rid = req.args.first().and_then(Value::as_i64).unwrap_or(1).max(1) as u32;
        rid.to_string()
    };
    let is_voucher = m.ends_with(".useVoucher");
    let now_ts = ctx.now_ts;
    ctx.mutate_sync(
        |p| {
            let mut delta = gserver_player::BagDelta::new();
            if is_voucher {
                delta.merge(try_consume_any_voucher_ticket(
                    p,
                    &[19_901, 19_902],
                    now_ts,
                )?);
            }
            let mut st = get_sub_obj(p, spec.state_key);
            let today = gserver_player::utc7_day_index(now_ts);
            if matches!(
                m,
                "activityHeroGift.receiveGift" | "activityPowerWheel.exchangeBox"
            ) && obj_u64(&st, "day_bucket", u64::MAX) != today
            {
                st.insert("day_bucket".into(), PlayerJson::from(today));
                st.insert(spec.bucket.into(), PlayerJson::empty_object());
                if m == "activityPowerWheel.exchangeBox" {
                    st.insert("integral_today".into(), PlayerJson::from(0u32));
                }
            }
            if m == "activityRareTreasure.exchangeByRecharge" {
                let total_rmb = p.gold_recharge_accum_all / 10;
                let cur_use = obj_u64(&st, "recharge_use", 0);
                let mut sub = obj_nested(&st, spec.bucket);
                let coins_add = if total_rmb == 0 {
                    if sub.contains_key(&k) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    sub.insert(k, PlayerJson::from(1u32));
                    1u64
                } else {
                    if cur_use >= total_rmb {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    let delta_rmb = total_rmb - cur_use;
                    st.insert("recharge_use".into(), PlayerJson::from(total_rmb));
                    sub.insert(
                        k.clone(),
                        PlayerJson::from(obj_u64(&sub, &k, 0).saturating_add(1)),
                    );
                    (delta_rmb / 100).max(1)
                };
                st.insert(
                    "coin".into(),
                    PlayerJson::from(obj_u64(&st, "coin", 0).saturating_add(coins_add)),
                );
                st.insert(spec.bucket.into(), PlayerJson::Object(sub));
            } else if m == "activityRareTreasure.receiveReward" {
                let mut pool = obj_nested(&st, "pool");
                let mut rec = obj_nested(&st, "received");
                if pool.contains_key(&k) || rec.contains_key(&k) {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                pool.insert(k.clone(), PlayerJson::from(1u32));
                rec.insert(k, PlayerJson::from(1u32));
                st.insert("pool".into(), PlayerJson::Object(pool));
                st.insert("received".into(), PlayerJson::Object(rec));
            } else if matches!(
                m,
                "activityHeroesTreasure.receiveRechargeRewards"
                    | "activityHeroesTreasure.receiveTaskRewards"
            ) {
                let mut sub = obj_nested(&st, spec.bucket);
                let existing = sub.get(&k);
                let already = existing.is_some_and(|v| {
                    v.as_object().map_or(v.as_u64().unwrap_or(0) > 0, |o| {
                        obj_u64(o, "progress", 0) >= 3
                    })
                });
                if already {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                let rid_u32 = k.parse::<u32>().unwrap_or(1);
                let mut cell = std::collections::BTreeMap::new();
                cell.insert("id".into(), PlayerJson::from(rid_u32));
                cell.insert("progress".into(), PlayerJson::from(3u32));
                cell.insert("num".into(), PlayerJson::from(1u32));
                cell.insert("require".into(), PlayerJson::from(1u32));
                sub.insert(k, PlayerJson::Object(cell));
                st.insert(spec.bucket.into(), PlayerJson::Object(sub));
            } else if spec.bucket.is_empty() {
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
                sub.insert(
                    k,
                    if spec.store_bool {
                        PlayerJson::Bool(true)
                    } else {
                        PlayerJson::from(1u32)
                    },
                );
                if m == "activityFestivalValentine.receiveBoxReward" && sub.len() >= 5 {
                    sub.clear();
                    st.insert(
                        "box_round".into(),
                        PlayerJson::from(obj_u64(&st, "box_round", 0).saturating_add(1)),
                    );
                }
                st.insert(spec.bucket.into(), PlayerJson::Object(sub));
            }
            set_sub_obj(p, spec.state_key, st);
            delta.merge(grant_triplets(p, spec.reward, now_ts)?.0);
            Ok((delta, ()))
        },
        |_, ()| {
            if spec.ret_map {
                vmap!(
                    "ret" => "ok",
                    "reward" => triplets_to_amf3(spec.reward),
                    "extra" => Value::empty_array(),
                )
            } else {
                Value::String("ok".into())
            }
        },
    )
}
