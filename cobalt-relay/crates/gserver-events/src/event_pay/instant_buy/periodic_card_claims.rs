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
        "activityWeekly.useVoucher"
        | "activityMonthly.useVoucher"
        | "activityBeauty.useVoucher" => {
            let (sk, cb, vip_exp, rw): (&str, &str, u64, &[Triplet]) = match m {
                "activityWeekly.useVoucher" => (
                    "act_weekly",
                    if is_tm {
                        "tmActivityWeekly.update"
                    } else {
                        "activityWeekly.update"
                    },
                    240,
                    &[(2, 0, 300), (4, 22_102, 5)],
                ),
                "activityMonthly.useVoucher" => (
                    "act_monthly",
                    if is_tm {
                        "tmActivityMonthly.update"
                    } else {
                        "activityMonthly.update"
                    },
                    600,
                    &[(2, 0, 600), (4, 16_012, 5)],
                ),
                _ => (
                    "act_beauty",
                    if is_tm {
                        "tmActivityBeauty.update"
                    } else {
                        "activityBeauty.update"
                    },
                    600,
                    &[(2, 0, 600), (4, 22_102, 5)],
                ),
            };
            mutate_voucher(ctx, &[19_901, 19_902], vip_exp, |p| {
                let (d, _, push) = activate_card_pass(p, sk, cb, vip_exp, rw, now_ts)?;
                Ok((d, Vec::new(), push))
            })
        }

        "activity8Years.useVoucher" => {
            let cid = match parse_optional_positive_u32(arg_val(req, 0), "invalid_charge_id") {
                Ok(opt) => opt.unwrap_or(5),
                Err(code) => return rpc_err(code),
            };
            let Some(&(_, vip_exp, _)) = lookup_eight_years_charge(cid) else {
                return rpc_err("invalid_charge_id");
            };
            let eff_vip = vip_exp.max(240);
            mutate_voucher(ctx, &[19_901, 19_902], eff_vip, |p| {
                let (d, hids, push, _) =
                    fulfill_eight_years_charge(p, cid, eff_vip, is_tm, now_ts)?;
                Ok((d, hids, push))
            })
        }
        _ => None,
    }
}
