//! Unified `BaseShopData` Shop Subsystem (`shop.*` & `tmShop.*`, `shop_type` 1..=35)
//! and Companion Non-`BaseShopData` Shops (`timeMachineTrader.*`, `babeltowerShop.*`, Activity Shops).

use std::collections::{BTreeMap, BTreeSet};
use std::sync::OnceLock;

use rustc_hash::{FxHashMap, FxHashSet};

use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::{BagDelta, BagState, PlayerState};
use crate::protocol::{DtoValue, PushPacket};

use super::{
    config_for_shop_type, dto_u32_set, encode_refresh_cost_type_map, offer_from_static_row,
    parse_u32_set, shop_refresh_type_wire_key, PlayerShopSheet, Rng64, ShopCurrency, ShopNeedItem,
    ShopOffer, ShopTypeConfig, StaticWareRow, INC_COMPASS, INC_EXP_BOOK, INC_PET_BOX,
    INC_REBEL_TOKEN, INC_REVIVE, INC_STAMINA_PILL, SHOP_REFRESH_TOKEN_TID,
    SHOP_REFRESH_TYPE_ADD_FREE, SHOP_REFRESH_TYPE_ITEM, SHOP_REFRESH_TYPE_MONEY,
    VIP_BUY_BLUE_TREAS, VIP_BUY_EXP_BOOK, VIP_BUY_GOLD_BOX, VIP_BUY_PILL, VIP_BUY_REBEL,
};

struct ShopStaticData {
    wares: FxHashMap<(u32, bool, u32), StaticWareRow>,
    lifetime_wares: FxHashSet<(u32, bool, u32)>,
    catalogs: FxHashMap<u32, Vec<StaticWareRow>>,
}

pub(super) fn is_static_lifetime_ware(shop_type: u32, is_time_machine: bool, ware_id: u32) -> bool {
    shop_static_data()
        .lifetime_wares
        .contains(&(shop_type, is_time_machine, ware_id))
}

fn shop_static_data() -> &'static ShopStaticData {
    static DATA: OnceLock<ShopStaticData> = OnceLock::new();
    DATA.get_or_init(|| {
        let raw = crate::decode_zlib_str(include_bytes!("../data/shop_wares.tsv.zlib"));
        let (wares_part, cat_part) = raw
            .split_once("\n---CATALOG---\n")
            .expect("catalog section in shop_wares.tsv.zlib");
        let mut wares = FxHashMap::with_capacity_and_hasher(4096, Default::default());
        let mut lifetime_wares = FxHashSet::with_capacity_and_hasher(128, Default::default());
        for line in wares_part.lines() {
            let mut it = line.split('\t');
            let (
                Some(st),
                Some(tm),
                Some(id),
                Some(rt),
                Some(tid),
                Some(qty),
                Some(pt),
                Some(pr),
                Some(lim),
            ) = (
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse::<u8>().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
            )
            else {
                continue;
            };
            let is_lifetime = it.next().and_then(|s| s.parse::<u8>().ok()).unwrap_or(0) != 0;
            let key = (st, tm != 0, id);
            wares.insert(key, (id, rt, tid, qty, pt, pr, lim, 0, 0, 0));
            if is_lifetime {
                lifetime_wares.insert(key);
            }
        }
        let mut catalogs: FxHashMap<u32, Vec<StaticWareRow>> =
            FxHashMap::with_capacity_and_hasher(32, Default::default());
        for line in cat_part.lines() {
            let mut it = line.split('\t');
            let (
                Some(ck),
                Some(id),
                Some(rt),
                Some(tid),
                Some(qty),
                Some(pt),
                Some(pr),
                Some(lim),
                Some(nk),
                Some(ntid),
                Some(nqty),
            ) = (
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
            )
            else {
                continue;
            };
            catalogs
                .entry(ck)
                .or_default()
                .push((id, rt, tid, qty, pt, pr, lim, nk, ntid, nqty));
        }
        ShopStaticData {
            wares,
            lifetime_wares,
            catalogs,
        }
    })
}

fn catalog_rows_for_shop(shop_type: u32, is_time_machine: bool) -> &'static [StaticWareRow] {
    let key = match (shop_type, is_time_machine) {
        (7, true) => 107,
        (11, _) | (18, _) => 18,
        (st @ (2 | 3 | 5 | 7 | 9 | 10 | 12..=17 | 19..=32 | 34 | 35), _) => st,
        _ => 2,
    };
    shop_static_data()
        .catalogs
        .get(&key)
        .map_or(&[], Vec::as_slice)
}

fn build_gold_shop_offers() -> Vec<ShopOffer> {
    shop_static_data()
        .catalogs
        .get(&8)
        .map_or(&[][..], Vec::as_slice)
        .iter()
        .enumerate()
        .map(|(i, &row)| {
            let mut o = offer_from_static_row((i as u32) + 1, row);
            o.increase_steps = match o.id {
                1 | 2 => INC_STAMINA_PILL,
                9 => INC_EXP_BOOK,
                18 => INC_REVIVE,
                19 => INC_COMPASS,
                20 => INC_REBEL_TOKEN,
                23 => INC_PET_BOX,
                _ => &[],
            };
            o.vip_buy_table = match o.id {
                1 | 2 => VIP_BUY_PILL,
                3 => VIP_BUY_GOLD_BOX,
                9 => VIP_BUY_EXP_BOOK,
                11 => VIP_BUY_BLUE_TREAS,
                20 => VIP_BUY_REBEL,
                _ => &[],
            };
            o.vip_lv_inc = match o.id {
                4 => 5,
                19 => 3,
                _ => 0,
            };
            o
        })
        .collect()
}

#[derive(Debug, Clone)]
pub struct ShopEngine {
    pub(super) sheets: BTreeMap<(u64, u32), PlayerShopSheet>,
    rng: Rng64,
    seq: u64,
}

impl Default for ShopEngine {
    fn default() -> Self {
        Self::new()
    }
}

impl ShopEngine {
    pub fn new() -> Self {
        Self {
            sheets: BTreeMap::new(),
            rng: Rng64::new(0x5A09_CA7A_1065_BEEF),
            seq: 0,
        }
    }

    fn generate_offers(rng: &mut Rng64, shop_type: u32, is_time_machine: bool) -> Vec<ShopOffer> {
        if shop_type == 1 {
            return vec![
                offer_from_static_row(1, (101, 4, 16011, 1, 1, 10_000, 5, 0, 0, 0)),
                offer_from_static_row(2, (102, 4, 16012, 1, 2, 250, 3, 0, 0, 0)),
                offer_from_static_row(3, (103, 4, 17002, 5, 2, 100, 10, 0, 0, 0)),
                offer_from_static_row(4, (1, 1, 0, 10_000, 2, 10, 1, 0, 0, 0)),
                offer_from_static_row(5, (2, 1, 0, 30_000, 2, 30, 1, 0, 0, 0)),
                offer_from_static_row(6, (3, 1, 0, 50_000, 2, 50, 1, 0, 0, 0)),
            ];
        }
        if shop_type == 8 {
            return build_gold_shop_offers();
        }
        let cfg = config_for_shop_type(shop_type);
        let pool = catalog_rows_for_shop(shop_type, is_time_machine);
        if cfg.is_random_refresh && pool.len() > cfg.slot_count && cfg.slot_count > 0 {
            let start = rng.gen_below(pool.len() as u32) as usize;
            return (0..cfg.slot_count)
                .map(|i| offer_from_static_row((i as u32) + 1, pool[(start + i) % pool.len()]))
                .collect();
        }
        pool.iter()
            .enumerate()
            .map(|(i, &row)| offer_from_static_row((i as u32) + 1, row))
            .collect()
    }

    fn sheet_map_key(shop_type: u32, is_tm: bool) -> u32 {
        if is_tm {
            shop_type | 0x8000_0000
        } else {
            shop_type
        }
    }

    fn normalize_free_timer(sheet: &mut PlayerShopSheet, cfg: ShopTypeConfig, now_ts: u64) {
        if sheet.last_free_num_time == 0 || sheet.last_free_num_time > now_ts {
            sheet.last_free_num_time = now_ts;
        }
        if cfg.free_upper_limit == 0 || cfg.free_cd_secs == 0 {
            sheet.free_num = 0;
            return;
        }
        if sheet.free_num >= cfg.free_upper_limit {
            (sheet.free_num, sheet.last_free_num_time) = (cfg.free_upper_limit, now_ts);
            return;
        }
        let ticks = (now_ts.saturating_sub(sheet.last_free_num_time) / cfg.free_cd_secs) as u32;
        if ticks > 0 {
            sheet.free_num = sheet
                .free_num
                .saturating_add(ticks)
                .min(cfg.free_upper_limit);
            sheet.last_free_num_time = if sheet.free_num >= cfg.free_upper_limit {
                now_ts
            } else {
                sheet
                    .last_free_num_time
                    .saturating_add(u64::from(ticks) * cfg.free_cd_secs)
            };
        }
    }

    pub(super) fn ensure_sheet_ext(
        &mut self,
        uid: u64,
        shop_type: u32,
        is_time_machine: bool,
        now_ts: u64,
    ) -> &mut PlayerShopSheet {
        let key = Self::sheet_map_key(shop_type, is_time_machine);
        let cfg = config_for_shop_type(shop_type);
        let (rng, seq) = (&mut self.rng, &mut self.seq);
        let sheet = self.sheets.entry((uid, key)).or_insert_with(|| {
            *seq += 1;
            PlayerShopSheet {
                shop_type,
                is_time_machine,
                day_bucket: gserver_player::utc7_day_index(now_ts),
                goods_key_int: 0,
                goods_key: "0".into(),
                refresh_epoch: 0,
                free_num: cfg.free_upper_limit,
                refresh_free_num: 0,
                refresh_num: 0,
                refresh_item_num: 0,
                last_free_num_time: now_ts,
                is_multi: false,
                normal_auto_buy_gold_limit: 0,
                normal_auto_buy_items: Vec::new(),
                quick_buy_items: Vec::new(),
                quick_buy_heroes: Vec::new(),
                quick_buy_coin_type: 0,
                quick_buy_gold_limit: 0,
                quick_buy_consume: Vec::new(),
                offers: Self::generate_offers(rng, shop_type, is_time_machine),
            }
        });
        Self::rollover_sheet_if_new_day(sheet, cfg, now_ts);
        Self::normalize_free_timer(sheet, cfg, now_ts);
        sheet
    }

    pub(super) fn encode_va_shop(offers: &[ShopOffer], goods_key_int: u32) -> DtoValue {
        let mut groups = vec![DtoValue::Array(Vec::new()); goods_key_int as usize];
        groups.push(DtoValue::Array(
            offers.iter().map(ShopOffer::to_dto).collect(),
        ));
        DtoValue::Array(groups)
    }

    /// Serializes each `ShopOffer` once and builds both `va_shop` and `goods_list` wire structures.
    fn encode_va_shop_and_goods_list(
        offers: &[ShopOffer],
        goods_key_int: u32,
    ) -> (DtoValue, DtoValue) {
        Self::encode_va_shop_and_goods_list_for_vip(offers, goods_key_int, 0, false)
    }

    fn encode_va_shop_and_goods_list_for_vip(
        offers: &[ShopOffer],
        goods_key_int: u32,
        vip: u32,
        is_multi: bool,
    ) -> (DtoValue, DtoValue) {
        let mut group_offers = Vec::with_capacity(offers.len());
        let mut goods_map = BTreeMap::new();
        for offer in offers {
            let dto = offer.to_dto_for_vip(vip, is_multi);
            goods_map.insert(offer.idx.to_string(), dto.clone());
            group_offers.push(dto);
        }
        let mut groups = vec![DtoValue::Array(Vec::new()); goods_key_int as usize];
        groups.push(DtoValue::Array(group_offers));
        (DtoValue::Array(groups), DtoValue::Map(goods_map))
    }

    pub fn get_info(&mut self, uid: u64, shop_type: u32, now_ts: u64) -> DtoValue {
        self.get_info_ext(uid, shop_type, false, now_ts)
    }

    pub fn get_info_ext(
        &mut self,
        uid: u64,
        shop_type: u32,
        is_time_machine: bool,
        now_ts: u64,
    ) -> DtoValue {
        self.get_info_for_vip(uid, shop_type, is_time_machine, 0, now_ts)
    }

    pub fn get_info_for_vip(
        &mut self,
        uid: u64,
        shop_type: u32,
        is_time_machine: bool,
        vip: u32,
        now_ts: u64,
    ) -> DtoValue {
        let cfg = config_for_shop_type(shop_type);
        let sheet = self.ensure_sheet_ext(uid, shop_type, is_time_machine, now_ts);
        let wire_goods_key = if shop_type == 1 && sheet.refresh_epoch == 0 {
            DtoValue::from(sheet.goods_key.as_str())
        } else {
            DtoValue::from(sheet.goods_key_int)
        };
        let refresh_cd = now_ts + cfg.free_cd_secs;
        let (va_shop, goods_list) = Self::encode_va_shop_and_goods_list_for_vip(
            &sheet.offers,
            sheet.goods_key_int,
            vip,
            sheet.is_multi,
        );
        DtoValue::map([
            ("open", DtoValue::from(true)),
            ("open_time", DtoValue::from(now_ts)),
            ("refresh_time", DtoValue::from(refresh_cd)),
            ("refresh_cd", DtoValue::from(refresh_cd)),
            ("refresh_free_num", DtoValue::from(sheet.refresh_free_num)),
            ("free_refresh_num", DtoValue::from(sheet.free_num)),
            ("refresh_num", DtoValue::from(sheet.refresh_num)),
            ("gold_refresh_num", DtoValue::from(sheet.refresh_num)),
            ("refresh_item_num", DtoValue::from(sheet.refresh_item_num)),
            ("goods_key", wire_goods_key),
            ("free_num", DtoValue::from(sheet.free_num)),
            (
                "last_free_num_time",
                DtoValue::from(sheet.last_free_num_time),
            ),
            ("multi_tag", DtoValue::from(u32::from(sheet.is_multi))),
            ("point", DtoValue::from(0u32)),
            ("va_shop", va_shop),
            ("goods_list", goods_list),
            (
                "va_quick_buy",
                DtoValue::map([
                    (
                        "item",
                        DtoValue::array(sheet.quick_buy_items.iter().copied().map(DtoValue::from)),
                    ),
                    (
                        "hero",
                        DtoValue::array(sheet.quick_buy_heroes.iter().copied().map(DtoValue::from)),
                    ),
                    ("coin_type", DtoValue::from(sheet.quick_buy_coin_type)),
                    ("cost", DtoValue::from(sheet.quick_buy_gold_limit)),
                    (
                        "consume",
                        DtoValue::array(
                            sheet.quick_buy_consume.iter().copied().map(DtoValue::from),
                        ),
                    ),
                ]),
            ),
            (
                "va_normal_auto_buy",
                DtoValue::Array(
                    sheet
                        .normal_auto_buy_items
                        .iter()
                        .map(|&(gid, db_id, num)| {
                            DtoValue::array([
                                DtoValue::from(gid),
                                DtoValue::from(db_id),
                                DtoValue::from(num),
                            ])
                        })
                        .collect(),
                ),
            ),
            (
                "normal_auto_buy_gold_limit",
                DtoValue::from(sheet.normal_auto_buy_gold_limit),
            ),
        ])
    }

    pub fn buy(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        goods_key: &str,
        idx: u32,
        offer_id: u32,
        buy_num: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let is_tm = player.is_tm;
        self.buy_ext(
            player, shop_type, is_tm, goods_key, idx, offer_id, buy_num, now_ts,
        )
    }

    pub fn offer_item_tid(
        &self,
        uid: u64,
        shop_type: u32,
        is_time_machine: bool,
        idx: u32,
        offer_id: u32,
    ) -> Option<u32> {
        let sheet_key = Self::sheet_map_key(shop_type, is_time_machine);
        if let Some(sheet) = self.sheets.get(&(uid, sheet_key)) {
            if let Some(o) = sheet.offers.iter().find(|o| {
                if offer_id == 0 {
                    o.idx == idx
                } else {
                    o.id == offer_id
                }
            }) {
                return Some(o.item_tid);
            }
        }
        let lookup_id = if offer_id != 0 { offer_id } else { idx };
        let table = &shop_static_data().wares;
        table
            .get(&(shop_type, is_time_machine, lookup_id))
            .or_else(|| {
                is_time_machine
                    .then(|| table.get(&(shop_type, false, lookup_id)))
                    .flatten()
            })
            .map(|row| row.2)
    }

    pub fn buy_ext(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        is_time_machine: bool,
        goods_key: &str,
        idx: u32,
        offer_id: u32,
        buy_num: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if buy_num == 0 {
            return Err("invalid_buy_num");
        }
        let vip = player.vip;
        let (matched_idx, offer) = {
            let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
            if !goods_key.is_empty()
                && goods_key != sheet.goods_key
                && goods_key != sheet.goods_key_int.to_string()
            {
                return Err("stale_goods_key");
            }
            let pos = sheet.offers.iter().position(|o| {
                if offer_id == 0 {
                    o.idx == idx
                } else {
                    o.id == offer_id
                }
            });
            let found = if let Some(p) = pos {
                &sheet.offers[p]
            } else {
                let lookup_id = if offer_id != 0 { offer_id } else { idx };
                let table = &shop_static_data().wares;
                let static_row = table
                    .get(&(shop_type, is_time_machine, lookup_id))
                    .or_else(|| {
                        is_time_machine
                            .then(|| table.get(&(shop_type, false, lookup_id)))
                            .flatten()
                    })
                    .copied()
                    .ok_or("offer_not_found")?;
                let next_idx = if idx != 0 && !sheet.offers.iter().any(|o| o.idx == idx) {
                    idx
                } else {
                    sheet
                        .offers
                        .iter()
                        .map(|o| o.idx)
                        .max()
                        .unwrap_or(0)
                        .saturating_add(1)
                };
                sheet
                    .offers
                    .push(offer_from_static_row(next_idx, static_row));
                sheet.offers.last().unwrap()
            };
            let max_buy = found.effective_max_buy(vip, sheet.is_multi);
            if max_buy != u32::MAX && found.bought.saturating_add(buy_num) > max_buy {
                return Err("exceed_buy_limit");
            }
            (found.idx, found.clone())
        };

        let total_qty = offer
            .item_qty
            .checked_mul(buy_num)
            .ok_or("exceed_buy_limit")?;
        if offer.reward_type == 5 && total_qty > 1_000 {
            return Err("exceed_buy_limit");
        }
        let total_cost = offer.total_cost_for(buy_num).ok_or("price_overflow")?;
        if offer.need_item.is_some() && buy_num > 100_000 {
            return Err("exceed_buy_limit");
        }
        let price_type = offer.currency.price_type_id();

        if total_cost > 0 && player.currency_by_price_type(price_type) < total_cost {
            return Err(match price_type {
                1 => "not_enough_copper",
                2 => "not_enough_gold",
                9 => "not_enough_arena_coin",
                15 => "not_enough_hero_soul",
                _ => "not_enough_currency",
            });
        }
        let need_req_qty = if let Some(need) = offer.need_item {
            let err = if need.kind == 4 {
                "not_enough_need_items"
            } else {
                "not_enough_sacrifice_heroes"
            };
            let req_qty = need.qty.checked_mul(buy_num).ok_or(err)?;
            if need.kind == 4 && player.bag.count_by_tid(need.tid) < req_qty {
                return Err(err);
            }
            if need.kind == 5 {
                let bench = player
                    .roster
                    .heroes
                    .iter()
                    .filter(|(&hid, h)| {
                        h.htid == need.tid && !player.roster.formation.contains(&hid)
                    })
                    .count() as u32;
                if bench < req_qty {
                    return Err(err);
                }
            }
            Some((need, req_qty))
        } else {
            None
        };

        if offer.reward_type == 4 && total_qty > 0 {
            let consume_opt =
                need_req_qty.and_then(|(need, rq)| (need.kind == 4).then_some((need.tid, rq)));
            if !player
                .bag
                .can_fit_items_after_consuming(consume_opt, [(offer.item_tid, total_qty)])
            {
                return Err("bag_full");
            }
        }

        let (mut user_delta, mut bag_deltas, mut pre_pushes, mut deleted_hids) =
            (Vec::new(), Vec::new(), Vec::new(), Vec::new());

        if let Some(field) = player.spend_currency_by_price_type(price_type, total_cost)? {
            user_delta.push(field);
        }
        if let Some((need, req_qty)) = need_req_qty {
            if need.kind == 4 {
                bag_deltas.extend(player.bag.consume_item(need.tid, req_qty)?);
            } else if need.kind == 5 {
                deleted_hids = player
                    .roster
                    .remove_bench_heroes_by_htid(need.tid, req_qty)?;
            }
        }
        match offer.reward_type {
            4 => bag_deltas.extend(player.bag.add_item(offer.item_tid, total_qty, now_ts)?),
            5 => {
                for _ in 0..total_qty {
                    pre_pushes.push(
                        player
                            .roster
                            .recruit_hero_to_bench(offer.item_tid, 1, now_ts)
                            .1,
                    );
                }
            }
            other_pt => {
                if let Some(f) = player.add_currency_by_price_type(other_pt, u64::from(total_qty)) {
                    user_delta.push(f);
                }
            }
        }

        if let Some(o) = self
            .ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts)
            .offers
            .iter_mut()
            .find(|o| o.idx == matched_idx)
        {
            o.bought = o.bought.saturating_add(buy_num);
        }

        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) {
            pre_pushes.insert(0, bp);
        }
        if !user_delta.is_empty() {
            pre_pushes.push(PlayerState::build_user_update_push(user_delta, now_ts));
        }

        let ret = if deleted_hids.is_empty() {
            DtoValue::map([("ret", DtoValue::from("ok"))])
        } else {
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                (
                    "arr_del_hid",
                    DtoValue::array(deleted_hids.into_iter().map(DtoValue::from)),
                ),
            ])
        };
        Ok((ret, pre_pushes))
    }

    pub(super) fn step_one_refresh(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        is_time_machine: bool,
        now_ts: u64,
    ) -> Result<(u32, Vec<BagDelta>, Option<(&'static str, DtoValue)>), &'static str> {
        let cfg = config_for_shop_type(shop_type);
        let max_paid = cfg.daily_refresh_limit + player.vip * 10;
        let (has_add_free, used_paid) = {
            let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
            (
                sheet.free_num > 0,
                sheet.refresh_num + sheet.refresh_item_num,
            )
        };
        let (mut bag_deltas, mut user_field) = (Vec::new(), None);

        let cos_type = if has_add_free {
            let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
            sheet.free_num -= 1;
            sheet.last_free_num_time = now_ts;
            SHOP_REFRESH_TYPE_ADD_FREE
        } else {
            if used_paid >= max_paid {
                return Err("exceed_refresh_limit");
            }
            if cfg.refresh_token_qty > 0
                && player.bag.count_by_tid(SHOP_REFRESH_TOKEN_TID) >= cfg.refresh_token_qty
            {
                bag_deltas.extend(
                    player
                        .bag
                        .consume_item(SHOP_REFRESH_TOKEN_TID, cfg.refresh_token_qty)?,
                );
                self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts)
                    .refresh_item_num += 1;
                SHOP_REFRESH_TYPE_ITEM
            } else {
                let (pt, price) = if let Some(res_pt) = cfg
                    .refresh_res_type
                    .filter(|&pt| player.currency_by_price_type(pt) >= cfg.refresh_price)
                {
                    (res_pt, cfg.refresh_price)
                } else {
                    (
                        2,
                        if shop_type == 10 {
                            20
                        } else {
                            cfg.refresh_price
                        },
                    )
                };
                user_field = player.spend_currency_by_price_type(pt, price)?;
                self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts)
                    .refresh_num += 1;
                SHOP_REFRESH_TYPE_MONEY
            }
        };

        self.seq += 1;
        let next_seq = self.seq;
        let new_offers = Self::generate_offers(&mut self.rng, shop_type, is_time_machine);
        let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
        sheet.refresh_epoch = next_seq;
        sheet.goods_key_int = 1;
        sheet.goods_key = if shop_type == 1 {
            next_seq.to_string()
        } else {
            "1".into()
        };
        sheet.offers = new_offers;
        Ok((cos_type, bag_deltas, user_field))
    }

    pub fn refresh(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let is_tm = player.is_tm;
        self.refresh_ext(player, shop_type, is_tm, now_ts)
    }

    pub fn refresh_ext(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        is_time_machine: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let (cos_type, bag_deltas, user_field) =
            self.step_one_refresh(player, shop_type, is_time_machine, now_ts)?;
        let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
        sheet.is_multi = false;
        let (va_shop, goods_list) = Self::encode_va_shop_and_goods_list(&sheet.offers, 1);
        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) {
            pushes.push(bp);
        }
        if let Some(uf) = user_field {
            pushes.push(PlayerState::build_user_update_push([uf], now_ts));
        }
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                (
                    "cos_type",
                    DtoValue::from(shop_refresh_type_wire_key(cos_type)),
                ),
                ("goods_key", DtoValue::from(1u32)),
                ("va_shop", va_shop),
                ("goods_list", goods_list),
            ]),
            pushes,
        ))
    }

    pub fn multi_refresh(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let is_tm = player.is_tm;
        self.multi_refresh_ext(player, shop_type, is_tm, now_ts)
    }

    pub fn multi_refresh_ext(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        is_time_machine: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let cfg = config_for_shop_type(shop_type);
        let max_paid = cfg.daily_refresh_limit + player.vip * 10;
        let sheet_key = (player.uid, Self::sheet_map_key(shop_type, is_time_machine));
        let prev_sheet = self.sheets.get(&sheet_key).cloned();
        let (mut sim_free, mut sim_used_paid) = {
            let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
            (sheet.free_num, sheet.refresh_num + sheet.refresh_item_num)
        };
        let mut sim_tokens = if cfg.refresh_token_qty > 0 {
            player.bag.count_by_tid(SHOP_REFRESH_TOKEN_TID)
        } else {
            0
        };
        let res_pt_opt = cfg.refresh_res_type.filter(|&pt| pt != 2);
        let mut sim_res_curr = res_pt_opt.map_or(0, |pt| player.currency_by_price_type(pt));
        let mut sim_gold = player.currency_by_price_type(2);
        let gold_fallback_price = if shop_type == 10 {
            20
        } else {
            cfg.refresh_price
        };

        for _ in 0..5 {
            if sim_free > 0 {
                sim_free -= 1;
            } else {
                if sim_used_paid >= max_paid {
                    if let Some(sh) = prev_sheet {
                        self.sheets.insert(sheet_key, sh);
                    } else {
                        self.sheets.remove(&sheet_key);
                    }
                    return Err("exceed_refresh_limit");
                }
                if cfg.refresh_token_qty > 0 && sim_tokens >= cfg.refresh_token_qty {
                    sim_tokens -= cfg.refresh_token_qty;
                    sim_used_paid += 1;
                } else if cfg.refresh_res_type.is_some_and(|pt| {
                    (if pt == 2 { sim_gold } else { sim_res_curr }) >= cfg.refresh_price
                }) {
                    if cfg.refresh_res_type == Some(2) {
                        sim_gold -= cfg.refresh_price;
                    } else {
                        sim_res_curr -= cfg.refresh_price;
                    }
                    sim_used_paid += 1;
                } else if sim_gold >= gold_fallback_price {
                    sim_gold -= gold_fallback_price;
                    sim_used_paid += 1;
                } else {
                    if let Some(sh) = prev_sheet {
                        self.sheets.insert(sheet_key, sh);
                    } else {
                        self.sheets.remove(&sheet_key);
                    }
                    return Err("not_enough_gold");
                }
            }
        }

        let (mut counts, mut all_bag_deltas, mut user_fields) =
            ([0u32; 4], Vec::new(), BTreeMap::new());
        for _ in 0..5 {
            let (ct, bdeltas, ufield) =
                self.step_one_refresh(player, shop_type, is_time_machine, now_ts)?;
            if (1..=4).contains(&ct) {
                counts[(ct - 1) as usize] += 1;
            }
            all_bag_deltas.extend(bdeltas);
            if let Some((k, v)) = ufield {
                user_fields.insert(k, v);
            }
        }
        let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
        sheet.is_multi = true;
        let (va_shop, goods_list) = Self::encode_va_shop_and_goods_list(&sheet.offers, 1);
        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&all_bag_deltas, now_ts) {
            pushes.push(bp);
        }
        if !user_fields.is_empty() {
            pushes.push(PlayerState::build_user_update_push(user_fields, now_ts));
        }
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("cos_type", encode_refresh_cost_type_map(counts)),
                ("goods_key", DtoValue::from(1u32)),
                ("va_shop", va_shop),
                ("goods_list", goods_list),
            ]),
            pushes,
        ))
    }

    pub fn normal_shop_auto_buy(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        quick_tb: &[(u32, u32, u32)],
        gold_limit: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let is_tm = player.is_tm;
        self.normal_shop_auto_buy_ext(player, shop_type, is_tm, quick_tb, gold_limit, now_ts)
    }

    pub fn normal_shop_auto_buy_ext(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        is_time_machine: bool,
        quick_tb: &[(u32, u32, u32)],
        gold_limit: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        {
            let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
            sheet.normal_auto_buy_gold_limit = gold_limit;
            sheet.normal_auto_buy_items = quick_tb.to_vec();
        }
        let (mut gold_spent, mut results, mut all_pushes) = (0u64, Vec::new(), Vec::new());

        for &(gid, db_id, want_num) in quick_tb {
            if want_num == 0 {
                continue;
            }
            let (idx, id, is_gold, buy_cnt) = {
                let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
                let Some(offer) = sheet
                    .offers
                    .iter()
                    .find(|o| db_id != 0 && o.id == db_id)
                    .or_else(|| sheet.offers.iter().find(|o| o.idx == gid))
                else {
                    continue;
                };
                let (mut allowed, mut lo, mut hi) = (
                    0u32,
                    1u32,
                    want_num.min(
                        offer
                            .effective_max_buy(player.vip, sheet.is_multi)
                            .saturating_sub(offer.bought),
                    ),
                );
                while lo <= hi {
                    let mid = lo + (hi - lo) / 2;
                    let fits = offer.total_cost_for(mid).is_some_and(|c| {
                        !(offer.currency == ShopCurrency::Gold
                            && gold_limit > 0
                            && gold_spent.saturating_add(c) > u64::from(gold_limit))
                            && player.currency_by_price_type(offer.currency.price_type_id()) >= c
                            && offer
                                .item_qty
                                .checked_mul(mid)
                                .is_some_and(|tq| offer.reward_type != 5 || tq <= 1_000)
                            && offer.need_item.is_none_or(|n| {
                                n.qty.checked_mul(mid).is_some_and(|need_tot| {
                                    if n.kind == 5 {
                                        player
                                            .roster
                                            .heroes
                                            .values()
                                            .filter(|h| h.htid == n.tid)
                                            .count()
                                            >= need_tot as usize
                                    } else {
                                        player.bag.count_by_tid(n.tid) >= need_tot
                                    }
                                })
                            })
                    });
                    if fits {
                        allowed = mid;
                        if mid == u32::MAX {
                            break;
                        }
                        lo = mid + 1;
                    } else {
                        hi = mid - 1;
                    }
                }
                (
                    offer.idx,
                    offer.id,
                    offer.currency == ShopCurrency::Gold,
                    allowed,
                )
            };
            if buy_cnt == 0 {
                continue;
            }
            let before_gold = player.gold;
            if let Ok((_, bp)) = self.buy_ext(
                player,
                shop_type,
                is_time_machine,
                "",
                idx,
                id,
                buy_cnt,
                now_ts,
            ) {
                if is_gold {
                    gold_spent += (before_gold - player.gold).max(0) as u64;
                }
                results.push(DtoValue::array([
                    DtoValue::from(gid),
                    DtoValue::from(buy_cnt),
                ]));
                all_pushes.extend(bp);
            }
        }
        Ok((DtoValue::Array(results), all_pushes))
    }

    pub fn clear_player_realm_state(&mut self, uid: u64, is_tm: bool) {
        let keys: Vec<(u64, u32)> = self
            .sheets
            .range((uid, 0)..=(uid, u32::MAX))
            .filter_map(|(&k, s)| (s.is_time_machine == is_tm).then_some(k))
            .collect();
        for k in keys {
            self.sheets.remove(&k);
        }
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        self.export_player_state_filtered(uid, None)
    }

    pub fn export_player_state_for_realm(&self, uid: u64, is_tm: bool) -> Option<DtoValue> {
        self.export_player_state_filtered(uid, Some(is_tm))
    }

    fn export_player_state_filtered(
        &self,
        uid: u64,
        realm_filter: Option<bool>,
    ) -> Option<DtoValue> {
        let sheet_arr: Vec<DtoValue> = self
            .sheets
            .range((uid, 0)..=(uid, u32::MAX))
            .filter(|&(_, s)| realm_filter.is_none_or(|tm| s.is_time_machine == tm))
            .map(|(_, s)| {
                let offers = s
                    .offers
                    .iter()
                    .map(|o| {
                        DtoValue::map([
                            ("idx", DtoValue::from(o.idx)),
                            ("id", DtoValue::from(o.id)),
                            ("reward_type", DtoValue::from(o.reward_type)),
                            ("item_tid", DtoValue::from(o.item_tid)),
                            ("item_qty", DtoValue::from(o.item_qty)),
                            ("price_type", DtoValue::from(o.currency.price_type_id())),
                            ("unit_price", DtoValue::from(o.unit_price)),
                            ("max_buy", DtoValue::from(o.max_buy)),
                            ("bought", DtoValue::from(o.bought)),
                            (
                                "need_item",
                                o.need_item.map_or(DtoValue::Null, |n| {
                                    DtoValue::array([
                                        DtoValue::from(n.kind),
                                        DtoValue::from(n.tid),
                                        DtoValue::from(n.qty),
                                    ])
                                }),
                            ),
                        ])
                    })
                    .collect();
                DtoValue::map([
                    ("shop_type", DtoValue::from(s.shop_type)),
                    ("is_tm", DtoValue::Bool(s.is_time_machine)),
                    ("day_bucket", DtoValue::from(s.day_bucket)),
                    ("goods_key_int", DtoValue::from(s.goods_key_int)),
                    ("goods_key", DtoValue::from(s.goods_key.as_str())),
                    ("refresh_epoch", DtoValue::from(s.refresh_epoch)),
                    ("free_num", DtoValue::from(s.free_num)),
                    ("refresh_free_num", DtoValue::from(s.refresh_free_num)),
                    ("refresh_num", DtoValue::from(s.refresh_num)),
                    ("refresh_item_num", DtoValue::from(s.refresh_item_num)),
                    ("last_free_num_time", DtoValue::from(s.last_free_num_time)),
                    ("is_multi", DtoValue::Bool(s.is_multi)),
                    (
                        "normal_auto_buy_gold_limit",
                        DtoValue::from(s.normal_auto_buy_gold_limit),
                    ),
                    (
                        "normal_auto_buy_items",
                        DtoValue::Array(
                            s.normal_auto_buy_items
                                .iter()
                                .map(|&(gid, db_id, num)| {
                                    DtoValue::array([
                                        DtoValue::from(gid),
                                        DtoValue::from(db_id),
                                        DtoValue::from(num),
                                    ])
                                })
                                .collect(),
                        ),
                    ),
                    (
                        "quick_buy_items",
                        DtoValue::Array(
                            s.quick_buy_items
                                .iter()
                                .copied()
                                .map(DtoValue::from)
                                .collect(),
                        ),
                    ),
                    (
                        "quick_buy_heroes",
                        DtoValue::Array(
                            s.quick_buy_heroes
                                .iter()
                                .copied()
                                .map(DtoValue::from)
                                .collect(),
                        ),
                    ),
                    ("quick_buy_coin_type", DtoValue::from(s.quick_buy_coin_type)),
                    (
                        "quick_buy_gold_limit",
                        DtoValue::from(s.quick_buy_gold_limit),
                    ),
                    (
                        "quick_buy_consume",
                        DtoValue::Array(
                            s.quick_buy_consume
                                .iter()
                                .copied()
                                .map(DtoValue::from)
                                .collect(),
                        ),
                    ),
                    ("offers", DtoValue::Array(offers)),
                ])
            })
            .collect();
        (!sheet_arr.is_empty()).then_some(DtoValue::Array(sheet_arr))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(arr) = data.as_array() else { return };
        for m in arr.iter().filter_map(DtoValue::as_map) {
            let shop_type = m.get("shop_type").and_then(DtoValue::as_u32).unwrap_or(0);
            if shop_type == 0 {
                continue;
            }
            let is_tm = m.get("is_tm").and_then(DtoValue::as_bool).unwrap_or(false);
            let gold_defaults = if shop_type == 8 {
                build_gold_shop_offers()
            } else {
                Vec::new()
            };
            let static_pool = catalog_rows_for_shop(shop_type, is_tm);
            let mut offers = Vec::new();
            for om in m
                .get("offers")
                .and_then(DtoValue::as_array)
                .into_iter()
                .flatten()
                .filter_map(DtoValue::as_map)
            {
                let idx = om.get("idx").and_then(DtoValue::as_u32).unwrap_or(1);
                let id = om.get("id").and_then(DtoValue::as_u32).unwrap_or(0);
                let bought = om.get("bought").and_then(DtoValue::as_u32).unwrap_or(0);
                if let Some(mut base) = gold_defaults.iter().find(|o| o.id == id).cloned() {
                    (base.idx, base.bought) = (idx, bought);
                    offers.push(base);
                } else if let Some(&row) = static_pool.iter().find(|r| r.0 == id) {
                    let mut base = offer_from_static_row(idx, row);
                    base.bought = bought;
                    offers.push(base);
                } else {
                    let need_item = om
                        .get("need_item")
                        .and_then(DtoValue::as_array)
                        .filter(|a| a.len() >= 3)
                        .map(|a| ShopNeedItem {
                            kind: a[0].as_u32().unwrap_or(4),
                            tid: a[1].as_u32().unwrap_or(0),
                            qty: a[2].as_u32().unwrap_or(0),
                        });
                    offers.push(ShopOffer {
                        idx,
                        id,
                        reward_type: om
                            .get("reward_type")
                            .and_then(DtoValue::as_u32)
                            .unwrap_or(4),
                        item_tid: om.get("item_tid").and_then(DtoValue::as_u32).unwrap_or(0),
                        item_qty: om.get("item_qty").and_then(DtoValue::as_u32).unwrap_or(1),
                        currency: ShopCurrency::from_price_type(
                            om.get("price_type").and_then(DtoValue::as_u32).unwrap_or(2),
                        ),
                        unit_price: om.get("unit_price").and_then(DtoValue::as_u64).unwrap_or(0),
                        max_buy: om.get("max_buy").and_then(DtoValue::as_u32).unwrap_or(1),
                        bought,
                        need_item,
                        increase_steps: &[],
                        vip_lv_inc: 0,
                        vip_buy_table: &[],
                    });
                }
            }
            let cfg = config_for_shop_type(shop_type);
            if !cfg.is_random_refresh && shop_type != 1 {
                let mut seen_ids: BTreeSet<u32> = offers.iter().map(|o| o.id).collect();
                let mut next_idx = offers.iter().map(|o| o.idx).max().unwrap_or(0);
                if shop_type == 8 {
                    for mut base in gold_defaults {
                        if seen_ids.insert(base.id) {
                            next_idx = next_idx.saturating_add(1);
                            base.idx = next_idx;
                            offers.push(base);
                        }
                    }
                } else {
                    for &row in static_pool {
                        if seen_ids.insert(row.0) {
                            next_idx = next_idx.saturating_add(1);
                            offers.push(offer_from_static_row(next_idx, row));
                        }
                    }
                }
            }
            let u32_f = |k: &str, d: u32| m.get(k).and_then(DtoValue::as_u32).unwrap_or(d);
            let vec_f = |k: &str| {
                m.get(k)
                    .and_then(DtoValue::as_array)
                    .map(|a| a.iter().filter_map(DtoValue::as_u32).collect())
                    .unwrap_or_default()
            };
            let normal_auto_buy_items: Vec<(u32, u32, u32)> = m
                .get("normal_auto_buy_items")
                .and_then(DtoValue::as_array)
                .map(|a| {
                    a.iter()
                        .filter_map(|e| {
                            let sub = e.as_array()?;
                            Some((
                                sub.first()?.as_u32()?,
                                sub.get(1)?.as_u32()?,
                                sub.get(2)?.as_u32()?,
                            ))
                        })
                        .collect()
                })
                .unwrap_or_default();
            self.sheets.insert(
                (uid, Self::sheet_map_key(shop_type, is_tm)),
                PlayerShopSheet {
                    shop_type,
                    is_time_machine: is_tm,
                    day_bucket: m.get("day_bucket").and_then(DtoValue::as_u64).unwrap_or(0),
                    goods_key_int: u32_f("goods_key_int", 0),
                    goods_key: m
                        .get("goods_key")
                        .and_then(DtoValue::as_str)
                        .unwrap_or("0")
                        .to_owned(),
                    refresh_epoch: m
                        .get("refresh_epoch")
                        .and_then(DtoValue::as_u64)
                        .unwrap_or(0),
                    free_num: u32_f("free_num", cfg.free_upper_limit),
                    refresh_free_num: u32_f("refresh_free_num", 0),
                    refresh_num: u32_f("refresh_num", 0),
                    refresh_item_num: u32_f("refresh_item_num", 0),
                    last_free_num_time: m
                        .get("last_free_num_time")
                        .and_then(DtoValue::as_u64)
                        .unwrap_or(0),
                    is_multi: m
                        .get("is_multi")
                        .and_then(DtoValue::as_bool)
                        .unwrap_or(false),
                    normal_auto_buy_gold_limit: u32_f("normal_auto_buy_gold_limit", 0),
                    normal_auto_buy_items,
                    quick_buy_items: vec_f("quick_buy_items"),
                    quick_buy_heroes: vec_f("quick_buy_heroes"),
                    quick_buy_coin_type: u32_f("quick_buy_coin_type", 0),
                    quick_buy_gold_limit: m
                        .get("quick_buy_gold_limit")
                        .and_then(DtoValue::as_u64)
                        .unwrap_or(0),
                    quick_buy_consume: vec_f("quick_buy_consume"),
                    offers,
                },
            );
        }
    }
}

// ============================================================================
// Companion Non-`BaseShopData` Shops (`timeMachineTrader.*`, `babeltowerShop.*`, Activity Shops)
// ============================================================================

#[derive(Debug, Clone, Default)]
pub struct PlayerTraderShopState {
    pub day_bucket: u64,
    pub fund_exp: u32,
    pub fund_high: bool,
    pub claimed_normal: BTreeSet<u32>,
    pub claimed_high: BTreeSet<u32>,
    pub daily_free_bought: u32,
    pub paid_gifts: BTreeMap<u32, u32>,
}

#[derive(Debug, Clone, Default)]
pub struct TimeMachineTraderEngine {
    states: BTreeMap<u64, PlayerTraderShopState>,
}

pub type TraderShopEngine = TimeMachineTraderEngine;

const TRADER_NORMAL: [&[(u32, u32)]; 30] = [
    &[(0, 50_000_000)],
    &[(17004, 500)],
    &[(10010, 100_000)],
    &[(10029, 2000)],
    &[(0, 50_000_000)],
    &[(10204, 3000)],
    &[(10021, 3500)],
    &[(10022, 200), (10023, 200), (10024, 200), (10025, 200)],
    &[(10033, 2), (10034, 2), (10035, 2), (10036, 2)],
    &[(181002, 4000)],
    &[(10012, 50_000)],
    &[(19007, 5000)],
    &[(19008, 5000)],
    &[(10014, 20_000)],
    &[(10028, 1000)],
    &[(18201, 2000)],
    &[(18234, 2000)],
    &[(19062, 2000)],
    &[(18219, 500), (18220, 500), (18221, 500), (18222, 500)],
    &[(19038, 200), (19039, 200), (19040, 200), (19041, 200)],
    &[(19075, 400), (19076, 400), (19077, 400), (19078, 400)],
    &[(18215, 2500), (18216, 2500)],
    &[(18239, 1500), (18240, 1500)],
    &[(19083, 3000), (19084, 3000)],
    &[(19032, 2500)],
    &[(19087, 3000)],
    &[(18211, 3500)],
    &[(18236, 2000)],
    &[(19071, 4000)],
    &[(10015, 10_000)],
];

const TRADER_HIGH: [(u32, u32); 30] = [
    (19181, 50),
    (19180, 50),
    (19180, 50),
    (19180, 50),
    (19178, 100),
    (19178, 100),
    (19178, 100),
    (19178, 100),
    (19178, 100),
    (19179, 100),
    (19179, 100),
    (19179, 100),
    (19179, 100),
    (19179, 100),
    (19179, 100),
    (18210, 2),
    (18235, 2),
    (19063, 2),
    (18224, 2),
    (19042, 2),
    (19079, 2),
    (18218, 2),
    (18241, 2),
    (19085, 2),
    (19181, 50),
    (19181, 50),
    (18214, 2),
    (18237, 2),
    (19072, 2),
    (19181, 50),
];

impl TimeMachineTraderEngine {
    pub fn new() -> Self {
        Self::default()
    }

    fn sync_day(&mut self, uid: u64, now_ts: u64) -> &mut PlayerTraderShopState {
        let st = self.states.entry(uid).or_default();
        let day = gserver_player::utc7_day_index(now_ts);
        if st.day_bucket == 0 {
            (st.day_bucket, st.fund_exp) = (day, 100);
        } else if day > st.day_bucket {
            (st.day_bucket, st.daily_free_bought) = (day, 0);
        }
        st
    }

    pub fn get_info(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.sync_day(uid, now_ts);
        let fund_info: BTreeMap<String, DtoValue> = (1..=30u32)
            .map(|id| {
                (
                    id.to_string(),
                    DtoValue::map([
                        ("normal", DtoValue::from(st.claimed_normal.contains(&id))),
                        ("high", DtoValue::from(st.claimed_high.contains(&id))),
                    ]),
                )
            })
            .collect();
        let mut gift_info =
            BTreeMap::from([("1".to_string(), DtoValue::from(st.daily_free_bought))]);
        for (gid, cnt) in &st.paid_gifts {
            if *gid != 1 {
                gift_info.insert(gid.to_string(), DtoValue::from(*cnt));
            }
        }
        DtoValue::map([
            ("fund_exp", DtoValue::from(st.fund_exp)),
            ("fund_high", DtoValue::from(st.fund_high)),
            ("fund_info", DtoValue::Map(fund_info)),
            ("gift_info", DtoValue::Map(gift_info)),
        ])
    }

    pub fn unlock_high_fund(&mut self, uid: u64, now_ts: u64) {
        self.sync_day(uid, now_ts).fund_high = true;
    }
    pub fn record_paid_gift(&mut self, uid: u64, gift_id: u32, now_ts: u64) {
        let st = self.sync_day(uid, now_ts);
        *st.paid_gifts.entry(gift_id.max(1)).or_insert(0) += 1;
    }
    pub fn add_fund_exp(&mut self, uid: u64, delta: u32, now_ts: u64) {
        if delta > 0 {
            let st = self.sync_day(uid, now_ts);
            st.fund_exp = st.fund_exp.saturating_add(delta).min(3_000);
        }
    }

    pub fn buy_free_gift(
        &mut self,
        player: &mut PlayerState,
        gift_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if gift_id != 1 {
            return Err("invalid_trader_gift");
        }
        let mut st = self.sync_day(player.uid, now_ts).clone();
        if st.daily_free_bought >= 1 {
            return Err("free_gift_already_claimed");
        }
        st.daily_free_bought = 1;
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Item {
                tid: 22102,
                qty: 25,
            }],
            now_ts,
        )?;
        self.states.insert(player.uid, st);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn recv_fund_reward(
        &mut self,
        player: &mut PlayerState,
        fund_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(1..=30).contains(&fund_id) {
            return Err("invalid_fund_id");
        }
        let mut st = self.sync_day(player.uid, now_ts).clone();
        if st.fund_exp < fund_id * 100 {
            return Err("fund_exp_not_enough");
        }
        let (grant_normal, grant_high) = (
            !st.claimed_normal.contains(&fund_id),
            st.fund_high && !st.claimed_high.contains(&fund_id),
        );
        if !grant_normal && !grant_high {
            return Err("fund_reward_already_claimed");
        }
        st.claimed_normal.insert(fund_id);
        if st.fund_high {
            st.claimed_high.insert(fund_id);
        }

        let mut entries = Vec::new();
        let idx = (fund_id - 1) as usize;
        if grant_normal {
            for &(tid, qty) in TRADER_NORMAL[idx] {
                entries.push(if tid == 0 {
                    RewardEntry::Copper(i64::from(qty))
                } else {
                    RewardEntry::Item { tid, qty }
                });
            }
        }
        if grant_high {
            let (tid, qty) = TRADER_HIGH[idx];
            entries.push(RewardEntry::Item { tid, qty });
        }
        let pushes = grant_rewards_to_player(player, &entries, now_ts)?;
        self.states.insert(player.uid, st);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let st = self.states.get(&uid)?;
        let paid_map: BTreeMap<String, DtoValue> = st
            .paid_gifts
            .iter()
            .map(|(k, v)| (k.to_string(), DtoValue::from(*v)))
            .collect();
        Some(DtoValue::map([
            ("day_bucket", DtoValue::from(st.day_bucket)),
            ("fund_exp", DtoValue::from(st.fund_exp)),
            ("fund_high", DtoValue::Bool(st.fund_high)),
            ("claimed_normal", dto_u32_set(&st.claimed_normal)),
            ("claimed_high", dto_u32_set(&st.claimed_high)),
            ("daily_free_bought", DtoValue::from(st.daily_free_bought)),
            ("paid_gifts", DtoValue::Map(paid_map)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else { return };
        let paid_gifts = m
            .get("paid_gifts")
            .and_then(DtoValue::as_map)
            .map(|pm| {
                pm.iter()
                    .filter_map(|(k, v)| Some((k.parse::<u32>().ok()?, v.as_u32()?)))
                    .collect()
            })
            .unwrap_or_default();
        self.states.insert(
            uid,
            PlayerTraderShopState {
                day_bucket: m.get("day_bucket").and_then(DtoValue::as_u64).unwrap_or(0),
                fund_exp: m.get("fund_exp").and_then(DtoValue::as_u32).unwrap_or(100),
                fund_high: m
                    .get("fund_high")
                    .and_then(DtoValue::as_bool)
                    .unwrap_or(false),
                claimed_normal: parse_u32_set(m, "claimed_normal"),
                claimed_high: parse_u32_set(m, "claimed_high"),
                daily_free_bought: m
                    .get("daily_free_bought")
                    .and_then(DtoValue::as_u32)
                    .unwrap_or(0),
                paid_gifts,
            },
        );
    }
}

#[derive(Debug, Clone, Default)]
pub struct BabelTowerShopEngine {
    pub(super) bought: BTreeMap<u64, BTreeMap<u32, u32>>,
    scores: BTreeMap<u64, u64>,
}

pub type BabelShopEngine = BabelTowerShopEngine;

impl BabelTowerShopEngine {
    pub fn new() -> Self {
        Self::default()
    }

    fn item_price_and_score(goods_id: u32) -> (u64, u64) {
        match goods_id {
            2001..=2024 => (150, 150),
            3001..=3042 => (200, 200),
            _ => (100, 100),
        }
    }

    pub fn get_shop_info(&mut self, uid: u64) -> DtoValue {
        let ub = self.bought.entry(uid).or_default();
        let mut out: BTreeMap<String, DtoValue> = [1001u32, 1002, 2001, 2017, 3001, 3041, 3042]
            .into_iter()
            .map(|id| {
                (
                    id.to_string(),
                    DtoValue::from(ub.get(&id).copied().unwrap_or(0)),
                )
            })
            .collect();
        for (&id, &cnt) in ub.iter() {
            out.insert(id.to_string(), DtoValue::from(cnt));
        }
        DtoValue::Map(out)
    }

    pub fn buy_floor_item(
        &mut self,
        player: &mut PlayerState,
        goods_id: u32,
        num: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.buy_sweep_goods(player, &[(goods_id, num)], now_ts)
    }

    pub fn buy_sweep_goods(
        &mut self,
        player: &mut PlayerState,
        buy_tb: &[(u32, u32)],
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if buy_tb.is_empty() {
            return Err("empty_buy_table");
        }
        let (mut total_gold, mut total_score, mut staged_bought) = (0u64, 0u64, BTreeMap::new());
        let existing = self.bought.get(&player.uid);
        let mut grants: Vec<(u32, u32)> = Vec::with_capacity(buy_tb.len());
        for &(gid, qty) in buy_tb {
            if qty == 0 {
                return Err("invalid_buy_num");
            }
            let (ug, us) = Self::item_price_and_score(gid);
            total_gold = total_gold
                .checked_add(ug.checked_mul(u64::from(qty)).ok_or("price_overflow")?)
                .ok_or("price_overflow")?;
            total_score = total_score
                .checked_add(us.checked_mul(u64::from(qty)).ok_or("price_overflow")?)
                .ok_or("price_overflow")?;
            let cur = staged_bought
                .get(&gid)
                .copied()
                .unwrap_or_else(|| existing.and_then(|m| m.get(&gid)).copied().unwrap_or(0));
            staged_bought.insert(gid, cur.checked_add(qty).ok_or("buy_limit_reached")?);
            let grant_tid = match gid {
                2001..=2024 => 16_012,
                3001..=3042 => 10_014,
                _ => 17_002,
            };
            grants.push((grant_tid, qty));
        }
        let cost = i64::try_from(total_gold).map_err(|_| "price_overflow")?;
        let new_score = self
            .scores
            .get(&player.uid)
            .copied()
            .unwrap_or(0)
            .checked_add(total_score)
            .ok_or("price_overflow")?;
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        if !player
            .bag
            .can_fit_items_after_consuming(None, grants.iter().copied())
        {
            return Err("bag_full");
        }
        let mut bag_deltas = Vec::new();
        for (tid, qty) in grants {
            bag_deltas.extend(player.bag.add_item(tid, qty, now_ts)?);
        }
        player.gold -= cost;
        self.bought
            .entry(player.uid)
            .or_default()
            .extend(staged_bought);
        self.scores.insert(player.uid, new_score);
        let mut pushes = vec![PlayerState::build_user_update_push(
            [("gold", DtoValue::from(player.gold))],
            now_ts,
        )];
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) {
            pushes.push(bp);
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let bought_map: BTreeMap<String, DtoValue> = self
            .bought
            .get(&uid)
            .map(|m| {
                m.iter()
                    .map(|(&g, &c)| (g.to_string(), DtoValue::from(c)))
                    .collect()
            })
            .unwrap_or_default();
        let score = self.scores.get(&uid).copied().unwrap_or(0);
        (!bought_map.is_empty() || score != 0).then(|| {
            DtoValue::map([
                ("bought", DtoValue::Map(bought_map)),
                ("score", DtoValue::from(score)),
            ])
        })
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else { return };
        if let Some(bm) = m.get("bought").and_then(DtoValue::as_map) {
            let map: BTreeMap<u32, u32> = bm
                .iter()
                .filter_map(|(k, v)| Some((k.parse().ok()?, v.as_u32()?)))
                .collect();
            if !map.is_empty() {
                self.bought.insert(uid, map);
            }
        }
        if let Some(v) = m.get("score").and_then(DtoValue::as_u64).filter(|&v| v > 0) {
            self.scores.insert(uid, v);
        }
    }
}

#[derive(Debug, Clone, Default)]
pub struct ActivityDiscountShopEngine {
    pub(super) purchases: BTreeMap<(u64, &'static str, u32), u32>,
}

pub type ActivityShopEngine = ActivityDiscountShopEngine;

impl ActivityDiscountShopEngine {
    pub fn new() -> Self {
        Self::default()
    }

    pub fn get_info(&self, uid: u64, category: &'static str) -> DtoValue {
        let bought: BTreeMap<String, DtoValue> = self
            .purchases
            .range((uid, category, 0)..=(uid, category, u32::MAX))
            .map(|(&(_, _, pid), &cnt)| (pid.to_string(), DtoValue::from(cnt)))
            .collect();
        DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("buy_info", DtoValue::Map(bought)),
        ])
    }

    pub fn buy_pack(
        &mut self,
        player: &mut PlayerState,
        category: &'static str,
        pack_id: u32,
        qty: u32,
        unit_gold_cost: u64,
        max_limit: u32,
        reward_tid: u32,
        reward_qty: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if qty == 0 {
            return Err("invalid_qty");
        }
        let next_cur = self
            .purchases
            .get(&(player.uid, category, pack_id))
            .copied()
            .unwrap_or(0)
            .checked_add(qty)
            .ok_or("buy_limit_reached")?;
        if next_cur > max_limit {
            return Err("exceed_pack_limit");
        }
        let total_gold = i64::try_from(
            unit_gold_cost
                .checked_mul(u64::from(qty))
                .ok_or("price_overflow")?,
        )
        .map_err(|_| "price_overflow")?;
        if player.gold < total_gold {
            return Err("not_enough_gold");
        }
        let deltas = player.bag.add_item(
            reward_tid,
            reward_qty.checked_mul(qty).ok_or("buy_limit_reached")?,
            now_ts,
        )?;
        player.gold -= total_gold;
        self.purchases
            .insert((player.uid, category, pack_id), next_cur);
        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&deltas, now_ts) {
            pushes.push(bp);
        }
        pushes.push(PlayerState::build_user_update_push(
            [("gold", DtoValue::from(player.gold))],
            now_ts,
        ));
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        use std::ops::Bound;
        let mut by_cat: BTreeMap<String, BTreeMap<String, DtoValue>> = BTreeMap::new();
        let upper = match uid.checked_add(1) {
            Some(next_uid) => Bound::Excluded((next_uid, "", 0)),
            None => Bound::Unbounded,
        };
        for (&(_, cat, pid), &cnt) in self.purchases.range((Bound::Included((uid, "", 0)), upper)) {
            by_cat
                .entry(cat.to_owned())
                .or_default()
                .insert(pid.to_string(), DtoValue::from(cnt));
        }
        (!by_cat.is_empty()).then(|| {
            DtoValue::Map(
                by_cat
                    .into_iter()
                    .map(|(c, m)| (c, DtoValue::Map(m)))
                    .collect(),
            )
        })
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else { return };
        for (cat, v) in m {
            let cs = match cat.as_str() {
                "limit" => Some("limit"),
                "weekend" => Some("weekend"),
                "score" => Some("score"),
                _ => None,
            };
            if let (Some(c), Some(pm)) = (cs, v.as_map()) {
                for (pid_s, cnt_v) in pm {
                    if let (Ok(pid), Some(cnt)) = (pid_s.parse::<u32>(), cnt_v.as_u32()) {
                        self.purchases.insert((uid, c, pid), cnt);
                    }
                }
            }
        }
    }
}
