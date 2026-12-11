//! Quick-buy loop for `shop.quickBuy` and `tmShop.quickBuy`.
//!
//! Honors the real Lua wire contract `(shop_type, item_arr, hero_arr, coin_type, gold_limit, consume)`
//! where `consume` is an array of allowed non-gold resource `price_type` IDs.

use std::collections::BTreeMap;

use crate::player::{BagState, PlayerState};
use crate::protocol::{push, DtoValue, PushPacket};

use super::shops::ShopEngine;
use super::{encode_refresh_cost_type_map, SHOP_REFRESH_TOKEN_TID};

/// Coalesces repeated `bag.update`, `re.hero.new`, and `user.updateUser` pushes across a
/// high-count quick-buy refresh loop into compact authoritative snapshots so 500 refreshes
/// emit at most 3 push packets instead of flooding `PeerTx`.
fn coalesce_quick_buy_pushes(pushes: Vec<PushPacket>) -> Vec<PushPacket> {
    let mut bag_merged: BTreeMap<String, DtoValue> = BTreeMap::new();
    let mut bag_cb: Option<(String, u64)> = None;
    let mut hero_merged: BTreeMap<String, DtoValue> = BTreeMap::new();
    let mut hero_cb: Option<(String, u64)> = None;
    let mut user_merged: BTreeMap<String, DtoValue> = BTreeMap::new();
    let mut user_cb: Option<(String, u64)> = None;
    let mut others = Vec::new();

    for pkt in pushes {
        let cb = pkt.callback_name.as_str();
        if cb == push::BAG_UPDATE || cb == push::TM_BAG_UPDATE {
            if let Some(arr) = pkt.ret.as_array() {
                if let Some(grid_map) = arr.first().and_then(DtoValue::as_map) {
                    bag_cb = Some((pkt.callback_name.clone(), pkt.time));
                    for (gid, item_val) in grid_map {
                        bag_merged.insert(gid.clone(), item_val.clone());
                    }
                    continue;
                }
            }
        } else if cb == push::HERO_NEW || cb == push::TM_HERO_NEW {
            if let Some(m) = pkt.ret.as_map() {
                hero_cb = Some((pkt.callback_name.clone(), pkt.time));
                for (hid, hero_val) in m {
                    hero_merged.insert(hid.clone(), hero_val.clone());
                }
                continue;
            }
        } else if cb == push::USER_UPDATE || cb == push::TM_USER_UPDATE {
            if let Some(m) = pkt.ret.as_map() {
                user_cb = Some((pkt.callback_name.clone(), pkt.time));
                for (k, v) in m {
                    user_merged.insert(k.clone(), v.clone());
                }
                continue;
            }
        }
        others.push(pkt);
    }

    let mut out = Vec::with_capacity(others.len() + 3);
    if let Some((cb, ts)) = bag_cb {
        if !bag_merged.is_empty() {
            out.push(PushPacket::new(
                cb,
                DtoValue::array([DtoValue::Map(bag_merged)]),
                ts,
            ));
        }
    }
    if let Some((cb, ts)) = hero_cb {
        if !hero_merged.is_empty() {
            out.push(PushPacket::new(cb, DtoValue::Map(hero_merged), ts));
        }
    }
    out.extend(others);
    if let Some((cb, ts)) = user_cb {
        if !user_merged.is_empty() {
            out.push(PushPacket::new(cb, DtoValue::Map(user_merged), ts));
        }
    }
    out
}

impl ShopEngine {
    pub fn quick_buy(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        target_items: &[u32],
        target_heroes: &[u32],
        refresh_mode: u32,
        gold_limit: u64,
        max_refresh: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let is_tm = player.is_tm;
        self.quick_buy_with_consume(
            player,
            shop_type,
            is_tm,
            target_items,
            target_heroes,
            refresh_mode,
            gold_limit,
            max_refresh,
            &[],
            now_ts,
        )
    }

    pub fn quick_buy_ext(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        is_time_machine: bool,
        target_items: &[u32],
        target_heroes: &[u32],
        refresh_mode: u32,
        gold_limit: u64,
        max_refresh: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.quick_buy_with_consume(
            player,
            shop_type,
            is_time_machine,
            target_items,
            target_heroes,
            refresh_mode,
            gold_limit,
            max_refresh,
            &[],
            now_ts,
        )
    }

    pub fn quick_buy_with_consume(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        is_time_machine: bool,
        target_items: &[u32],
        target_heroes: &[u32],
        refresh_mode: u32,
        gold_limit: u64,
        max_refresh: u32,
        allowed_consume: &[u32],
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        {
            let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
            sheet.quick_buy_items = target_items.to_vec();
            sheet.quick_buy_heroes = target_heroes.to_vec();
            sheet.quick_buy_coin_type = refresh_mode;
            sheet.quick_buy_gold_limit = gold_limit;
            sheet.quick_buy_consume = allowed_consume.to_vec();
        }
        let (mut cost_type_counts, mut refresh_done, mut gold_spent_refresh) =
            ([0u32; 4], 0u32, 0u64);
        let (mut resource_spent, mut reward_items, mut reward_heroes, mut all_pushes) = (
            BTreeMap::<u32, u64>::new(),
            BTreeMap::<u32, u32>::new(),
            BTreeMap::<u32, u32>::new(),
            Vec::new(),
        );
        let cap = max_refresh.min(500);

        loop {
            let candidates: Vec<_> = {
                let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
                sheet
                    .offers
                    .iter()
                    .filter(|o| {
                        let pt = o.currency.price_type_id();
                        let currency_ok = if pt == 2 {
                            refresh_mode != 2
                        } else {
                            refresh_mode != 1
                                && (allowed_consume.is_empty() || allowed_consume.contains(&pt))
                        };
                        currency_ok
                            && o.bought < o.effective_max_buy(player.vip, sheet.is_multi)
                            && ((o.reward_type == 4 && target_items.contains(&o.item_tid))
                                || (o.reward_type == 5 && target_heroes.contains(&o.item_tid)))
                    })
                    .map(|o| {
                        (
                            o.idx,
                            o.id,
                            o.reward_type,
                            o.item_tid,
                            o.item_qty,
                            o.currency.price_type_id(),
                            o.total_cost_for(1).unwrap_or(o.unit_price),
                        )
                    })
                    .collect()
            };
            for (idx, id, rtype, tid, qty, pt, price) in candidates {
                if pt == 2 && gold_spent_refresh.saturating_add(price) > gold_limit {
                    continue;
                }
                let before = player.currency_by_price_type(pt);
                if let Ok((_, bp)) =
                    self.buy_ext(player, shop_type, is_time_machine, "", idx, id, 1, now_ts)
                {
                    let diff = before.saturating_sub(player.currency_by_price_type(pt));
                    if pt == 2 {
                        gold_spent_refresh += diff;
                    } else if diff > 0 {
                        *resource_spent.entry(pt).or_insert(0) += diff;
                    }
                    *if rtype == 5 {
                        &mut reward_heroes
                    } else {
                        &mut reward_items
                    }
                    .entry(tid)
                    .or_insert(0) += qty;
                    all_pushes.extend(bp);
                }
            }
            if refresh_done >= cap {
                break;
            }
            let cfg = super::config_for_shop_type(shop_type);
            let has_free = self
                .ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts)
                .free_num
                > 0;
            let has_token = cfg.refresh_token_qty > 0
                && player.bag.count_by_tid(SHOP_REFRESH_TOKEN_TID) >= cfg.refresh_token_qty;
            let ref_gold = cfg.refresh_price.max(1);
            if !has_free
                && !has_token
                && (refresh_mode == 2
                    || gold_spent_refresh + ref_gold > gold_limit
                    || player.gold < ref_gold as i64)
            {
                break;
            }
            let before_gold = player.gold;
            let Ok((ct, bdeltas, ufield)) =
                self.step_one_refresh(player, shop_type, is_time_machine, now_ts)
            else {
                break;
            };
            refresh_done += 1;
            if (1..=4).contains(&ct) {
                cost_type_counts[(ct - 1) as usize] += 1;
            }
            gold_spent_refresh += (before_gold - player.gold).max(0) as u64;
            if let Some(bp) = BagState::build_update_push(&bdeltas, now_ts) {
                all_pushes.push(bp);
            }
            if let Some(uf) = ufield {
                all_pushes.push(PlayerState::build_user_update_push([uf], now_ts));
            }
        }

        let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
        (sheet.is_multi, sheet.goods_key_int) = (false, 1);
        let va_shop = Self::encode_va_shop(&sheet.offers, 1);
        let mut reward_map = BTreeMap::new();
        if !reward_items.is_empty() {
            reward_map.insert(
                "4".into(),
                DtoValue::Map(
                    reward_items
                        .into_iter()
                        .map(|(k, v)| (k.to_string(), DtoValue::from(v)))
                        .collect(),
                ),
            );
        }
        if !reward_heroes.is_empty() {
            reward_map.insert(
                "5".into(),
                DtoValue::Map(
                    reward_heroes
                        .into_iter()
                        .map(|(k, v)| (k.to_string(), DtoValue::from(v)))
                        .collect(),
                ),
            );
        }
        Ok((
            DtoValue::map([
                ("costType", encode_refresh_cost_type_map(cost_type_counts)),
                ("refreshNum", DtoValue::from(refresh_done)),
                ("goods_key", DtoValue::from(1u32)),
                ("va_shop", va_shop),
                (
                    "cost",
                    DtoValue::map([
                        (
                            "resource",
                            DtoValue::Map(
                                resource_spent
                                    .into_iter()
                                    .map(|(k, v)| (k.to_string(), DtoValue::from(v)))
                                    .collect(),
                            ),
                        ),
                        ("gold", DtoValue::from(gold_spent_refresh)),
                    ]),
                ),
                ("reward", DtoValue::Map(reward_map)),
            ]),
            coalesce_quick_buy_pushes(all_pushes),
        ))
    }
}
