//! Shop Thần Bí (`shop_type = 12`, `shop.db:mystery_ware`) 4-faction-tab offer selection
//! (6 offers per tab `1=Ngụy, 2=Thục, 3=Ngô, 4=Quần` = 24 offers total) and legacy 6-item
//! sheet auto-heal.

use std::sync::OnceLock;

use rustc_hash::{FxHashMap, FxHashSet};

use super::{offer_from_static_row, PlayerShopSheet, Rng64, ShopOffer, StaticWareRow};

pub(super) const MYSTERY_OFFERS_PER_TAB: usize = 6;
pub(super) const MYSTERY_TOTAL_OFFERS: usize = MYSTERY_OFFERS_PER_TAB * 4;

/// Metadata for a `shop_type = 12` (`mystery_ware`) row: `(ware_tab 1..=4, min_lv, max_lv)`.
pub(super) type MysteryWareMeta = (u8, u32, u32);

pub(super) struct ShopStaticData {
    pub(super) wares: FxHashMap<(u32, bool, u32), StaticWareRow>,
    pub(super) lifetime_wares: FxHashSet<(u32, bool, u32)>,
    pub(super) catalogs: FxHashMap<u32, Vec<StaticWareRow>>,
    pub(super) mystery_meta: FxHashMap<u32, MysteryWareMeta>,
}

pub(super) fn is_static_lifetime_ware(shop_type: u32, is_time_machine: bool, ware_id: u32) -> bool {
    shop_static_data()
        .lifetime_wares
        .contains(&(shop_type, is_time_machine, ware_id))
}

pub(super) fn shop_static_data() -> &'static ShopStaticData {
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
        let mut mystery_meta: FxHashMap<u32, MysteryWareMeta> =
            FxHashMap::with_capacity_and_hasher(512, Default::default());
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
            if ck == 12 {
                let tab = it.next().and_then(|s| s.parse::<u8>().ok()).unwrap_or(1);
                let min_lv = it.next().and_then(|s| s.parse::<u32>().ok()).unwrap_or(0);
                let max_lv = it.next().and_then(|s| s.parse::<u32>().ok()).unwrap_or(999);
                mystery_meta.insert(id, (tab, min_lv, max_lv));
            }
            catalogs
                .entry(ck)
                .or_default()
                .push((id, rt, tid, qty, pt, pr, lim, nk, ntid, nqty));
        }
        ShopStaticData {
            wares,
            lifetime_wares,
            catalogs,
            mystery_meta,
        }
    })
}

pub(super) fn catalog_rows_for_shop(
    shop_type: u32,
    is_time_machine: bool,
) -> &'static [StaticWareRow] {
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

#[cfg(test)]
pub(super) fn mystery_ware_tab(ware_id: u32) -> Option<u8> {
    shop_static_data().mystery_meta.get(&ware_id).map(|m| m.0)
}

/// Returns `true` when a persisted `shop_type = 12` sheet has fewer than 24 offers or fewer
/// than all 4 faction tabs (`1..=4`), requiring regeneration.
pub(super) fn needs_mystery_auto_heal(
    offers: &[ShopOffer],
    meta: &FxHashMap<u32, MysteryWareMeta>,
) -> bool {
    if offers.len() < MYSTERY_TOTAL_OFFERS {
        return true;
    }
    let mut tab_mask = 0u8;
    for offer in offers {
        if let Some(&(tab, _, _)) = meta.get(&offer.id) {
            if (1..=4).contains(&tab) {
                tab_mask |= 1u8 << (tab - 1);
            }
        }
    }
    tab_mask != 0b1111
}

/// Picks 6 distinct offers for each faction tab (`1..=4`) = 24 offers total, preferring rows
/// whose `min_lv..=max_lv` matches `player_level` (falling back to other rows in the same
/// tab if fewer than 6 match).
pub(super) fn generate_mystery_offers(
    rng: &mut Rng64,
    pool: &[StaticWareRow],
    meta: &FxHashMap<u32, MysteryWareMeta>,
    player_level: u32,
) -> Vec<ShopOffer> {
    let mut out = Vec::with_capacity(MYSTERY_TOTAL_OFFERS);
    let mut next_idx = 1u32;

    for tab in 1..=4u8 {
        let mut preferred: Vec<StaticWareRow> = Vec::with_capacity(48);
        let mut fallback: Vec<StaticWareRow> = Vec::with_capacity(48);
        for &row in pool {
            let (rtab, min_lv, max_lv) = meta.get(&row.0).copied().unwrap_or((1, 0, 999));
            if rtab != tab {
                continue;
            }
            if player_level >= min_lv && player_level <= max_lv {
                preferred.push(row);
            } else {
                fallback.push(row);
            }
        }
        let mut picked = pick_distinct(rng, &mut preferred, MYSTERY_OFFERS_PER_TAB);
        if picked.len() < MYSTERY_OFFERS_PER_TAB {
            let rem = MYSTERY_OFFERS_PER_TAB - picked.len();
            picked.extend(pick_distinct(rng, &mut fallback, rem));
        }
        for row in picked {
            out.push(offer_from_static_row(next_idx, row));
            next_idx += 1;
        }
    }
    out
}

fn pick_distinct(
    rng: &mut Rng64,
    candidates: &mut [StaticWareRow],
    count: usize,
) -> Vec<StaticWareRow> {
    let take = count.min(candidates.len());
    let mut picked = Vec::with_capacity(take);
    for i in 0..take {
        let rem = (candidates.len() - i) as u32;
        let pick = i + (rng.gen_below(rem) as usize);
        candidates.swap(i, pick);
        picked.push(candidates[i]);
    }
    picked
}

/// Auto-heals an existing `shop_type = 12` sheet in place if it has legacy `< 24` offers or
/// missing faction tabs.
pub(super) fn auto_heal_mystery_sheet(
    sheet: &mut PlayerShopSheet,
    rng: &mut Rng64,
    pool: &[StaticWareRow],
    meta: &FxHashMap<u32, MysteryWareMeta>,
    player_level: u32,
) {
    if sheet.shop_type == 12 && needs_mystery_auto_heal(&sheet.offers, meta) {
        sheet.offers = generate_mystery_offers(rng, pool, meta, player_level);
    }
}
