pub(super) struct InstantBuyOutcome {
    pub delta: BagDelta,
    pub summoned_hids: Vec<u64>,
    pub module_pushes: Vec<S2cEnvelope>,
    pub show_gain_popup: bool,
    pub granted_triplets: Vec<Triplet>,
    pub unlocked_tm_high_fund: bool,
    pub paid_tm_trader_gift: Option<u32>,
    pub soul_stone_pay: Option<(u32, u64)>,
    pub top_animal_pay: Option<(u32, u64)>,
}

impl InstantBuyOutcome {
    pub fn new() -> Self {
        Self {
            delta: BagDelta::new(),
            summoned_hids: Vec::new(),
            module_pushes: Vec::new(),
            show_gain_popup: false,
            granted_triplets: Vec::new(),
            unlocked_tm_high_fund: false,
            paid_tm_trader_gift: None,
            soul_stone_pay: None,
            top_animal_pay: None,
        }
    }

    pub fn apply_rw(
        &mut self,
        p: &mut PlayerProfile,
        rw: &[Triplet],
        now_ts: u64,
    ) -> Result<(), PlayerError> {
        let (d, hids) = grant_triplets(p, rw, now_ts)?;
        self.delta.merge(d);
        self.summoned_hids.extend(hids);
        self.granted_triplets.extend_from_slice(rw);
        Ok(())
    }
}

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
            const RECHARGE_MULT: u64 = 100;
            let gold_equiv = resolve_instant_buy_nb(&params, effective_is_tm)
                .max(1)
                .saturating_mul(RECHARGE_MULT);
            let mut out = InstantBuyOutcome::new();

            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                record_full_recharge_with_festivals(p, gold_equiv, now_ts);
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
                        let days = params
                            .row_days
                            .unwrap_or(if slot == 2 { 3_650 } else { 30 });
                        let daily_rw =
                            params
                                .row_daily_reward
                                .unwrap_or(if slot == 2 { 200 } else { 150 });
                        let base_nb = params
                            .row_base_reward
                            .map(|v| v.saturating_mul(RECHARGE_MULT))
                            .unwrap_or(gold_equiv);
                        if base_nb > 0 {
                            p.grant_currency(CurrencyType::Gold, base_nb, now_ts);
                            out.granted_triplets.push((2, 0, base_nb));
                        }
                        out.module_pushes.push(activate_month_card(
                            p,
                            slot,
                            actual_card_id,
                            days,
                            daily_rw,
                            effective_is_tm,
                            now_ts,
                        ));
                    }
                    "05" => {
                        let (dq_id, coins) = lookup_dianquan_row(params.item_id, params.pay_id)
                            .map_or((params.item_id.max(1), gold_equiv), |&(id, c, _, _)| {
                                (id, c.saturating_mul(RECHARGE_MULT))
                            });
                        p.grant_currency(
                            if effective_is_tm {
                                CurrencyType::TimeMachineVoucherCoin
                            } else {
                                CurrencyType::VoucherCoin
                            },
                            coins,
                            now_ts,
                        );
                        out.granted_triplets.push((
                            if effective_is_tm { 99 } else { 87 },
                            0,
                            coins,
                        ));
                        out.module_pushes.push(
                            S2cEnvelope::push("voucher.recharge", vmap!("id" => dq_id as i32))
                                .with_time(now_i64),
                        );
                    }
                    "04" => {
                        let target_id = params.item_id.max(1);
                        if !buy_type_low::apply_buy_type_low(
                            p,
                            &params,
                            target_id,
                            gold_equiv,
                            effective_is_tm,
                            now_ts,
                            now_i64,
                            &mut out,
                        )? {
                            buy_type_high::apply_buy_type_high(
                                p,
                                &params,
                                target_id,
                                gold_equiv,
                                effective_is_tm,
                                now_ts,
                                now_i64,
                                &mut out,
                            )?;
                        }
                    }
                    _ => {
                        let base_nb = params
                            .row_base_reward
                            .map(|v| v.saturating_mul(RECHARGE_MULT))
                            .unwrap_or(gold_equiv);
                        let pay_key = params.pay_id.max(1).to_string();
                        let mut bought_ids = p
                            .va_recharge
                            .get("bought_pay_ids")
                            .and_then(PlayerJson::as_object)
                            .cloned()
                            .unwrap_or_default();
                        let bonus_nb = if !bought_ids.contains_key(&pay_key) {
                            params
                                .row_first_reward
                                .map(|v| v.saturating_mul(RECHARGE_MULT))
                                .unwrap_or(base_nb)
                        } else {
                            params
                                .row_extra_reward
                                .map(|v| v.saturating_mul(RECHARGE_MULT))
                                .unwrap_or(0)
                        };
                        bought_ids.insert(pay_key, PlayerJson::from(1u32));
                        p.va_recharge
                            .insert("bought_pay_ids".into(), PlayerJson::Object(bought_ids));
                        let total_gold = base_nb.saturating_add(bonus_nb);
                        p.grant_currency(CurrencyType::Gold, total_gold, now_ts);
                        out.granted_triplets.push((2, 0, total_gold));
                        out.show_gain_popup = true;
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

            if let Some((idx, add_nb)) = out.soul_stone_pay {
                ctx.gameplay
                    .secondary_raffle
                    .festival
                    .record_soul_stone_pay(uid, idx, add_nb);
            }
            if let Some((idx, add_nb)) = out.top_animal_pay {
                ctx.gameplay
                    .secondary_raffle
                    .festival
                    .record_top_animal_pay(uid, idx, add_nb);
            }
            if out.unlocked_tm_high_fund || out.paid_tm_trader_gift.is_some() {
                if out.unlocked_tm_high_fund {
                    ctx.gameplay.trader_shop.unlock_high_fund(uid, now_ts);
                }
                if let Some(gid) = out.paid_tm_trader_gift {
                    ctx.gameplay.trader_shop.record_paid_gift(uid, gid, now_ts);
                }
                if let Some(ts_dto) = ctx.gameplay.trader_shop.export_player_state(uid) {
                    let ts_json = gserver_gameplay::state_sync::dto_to_player_json(&ts_dto);
                    let _ = ctx.store.mutate_player_in_place(uid, now_ts, |p| {
                        p.raffle_state.insert("gp_trader_shop".into(), ts_json);
                    });
                }
            }

            // Payment RPCs must be immediately durable on disk before returning `ok`.
            if let Err(err) = ctx.store.flush_sync() {
                tracing::warn!(uid, error = %err, "payment flush_sync failed");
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
            if let Some(hp) =
                build_new_heroes_env(updated, &out.summoned_hids, effective_is_tm, now_i64)
            {
                pushes.push(hp);
            }
            if let Some(bp) = build_bag_delta_env(&out.delta, effective_is_tm, now_i64) {
                pushes.push(bp);
            }
            pushes.push(build_user_update_env(updated, effective_is_tm, now_i64));
            pushes.extend(out.module_pushes);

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
                "show_gain_popup" => out.show_gain_popup,
                "reward" => triplets_to_amf3(&out.granted_triplets),
            );
            Some(Ok(PlayerRpcSuccess {
                ret,
                caller_pushes: pushes,
                peer_pushes: Vec::new(),
                refresh_roles_pid: Some(pid),
            }))
        }
        _ => None,
    }
}
