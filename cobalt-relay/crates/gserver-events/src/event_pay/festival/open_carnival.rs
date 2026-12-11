use super::*;

pub(super) fn try_handle(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
    prev_tm_scope: bool,
) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    let _ = (uid, is_tm, now_ts, now_i64, prev_tm_scope);
    match m {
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
            let claim_key = if arg1 > 0 {
                format!("{m}_{rid}_{arg1}")
            } else {
                format!("{m}_{rid}")
            };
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
                } else if m.ends_with(".receiveActiveReward") {
                    let mut ac = obj_nested(&st, "active_one");
                    let dk = rid.to_string();
                    let mut arr = ac
                        .get(&dk)
                        .and_then(PlayerJson::as_array)
                        .map(<[PlayerJson]>::to_vec)
                        .unwrap_or_default();
                    arr.push(PlayerJson::from(arg1.max(1)));
                    ac.insert(dk, PlayerJson::Array(arr));
                    st.insert("active_one".into(), PlayerJson::Object(ac));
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
        _ => None,
    }
}
