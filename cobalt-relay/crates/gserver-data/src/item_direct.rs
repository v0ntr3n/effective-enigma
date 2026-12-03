//! Embedded authentic `item_direct` + `timeMachine_item_direct` chest/bag reward definitions
//! extracted directly from the real `vnsg2` client SQLite databases (`item.db`, `timeMachine_item.db`).
//!
//! Covers all 6,880 real direct reward chests (`reward`) and choose-boxes (`choose`), so
//! `[tm]Exchange.useItemInBag` / `useItemInBagByTpl` always grants the exact item/currency/hero
//! shown in the client UI even without an external `db_export_dir`.

use std::collections::HashMap;
use std::sync::OnceLock;

const ITEM_DIRECT_REWARDS_TSV: &str = include_str!("data/item_direct_rewards.tsv");

/// Authentic reward/choose specification for an `item_direct` template ID (`20001..=30000`).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct DirectItemRewardEntry {
    /// `true` when the item is a choose-box (`choose` column; player picks 0-based `option_idx`),
    /// `false` when it grants all `triplets` directly (`reward` column).
    pub is_choose: bool,
    /// `(price_type, template_id, amount)` triplets parsed from the DB row.
    pub triplets: Vec<(u32, u32, u64)>,
}

fn direct_reward_map() -> &'static HashMap<u32, DirectItemRewardEntry> {
    static CACHE: OnceLock<HashMap<u32, DirectItemRewardEntry>> = OnceLock::new();
    CACHE.get_or_init(|| {
        let mut map = HashMap::with_capacity(7_000);
        for line in ITEM_DIRECT_REWARDS_TSV.lines() {
            let line = line.trim();
            if line.is_empty() {
                continue;
            }
            let mut cols = line.splitn(3, '\t');
            let Some(tid_s) = cols.next() else {
                continue;
            };
            let Some(kind_s) = cols.next() else {
                continue;
            };
            let Some(trips_s) = cols.next() else {
                continue;
            };
            let Ok(tid) = tid_s.parse::<u32>() else {
                continue;
            };
            let is_choose = kind_s == "C";
            let mut triplets = Vec::new();
            for part in trips_s.split(',') {
                let mut segs = part.split('|');
                let (Some(a), Some(b), Some(c)) = (segs.next(), segs.next(), segs.next()) else {
                    continue;
                };
                if let (Ok(pt), Ok(tpl), Ok(amt)) =
                    (a.parse::<u32>(), b.parse::<u32>(), c.parse::<u64>())
                {
                    if pt > 0 && amt > 0 {
                        triplets.push((pt, tpl, amt));
                    }
                }
            }
            if !triplets.is_empty() {
                map.insert(tid, DirectItemRewardEntry { is_choose, triplets });
            }
        }
        map
    })
}

/// Look up an authentic `item_direct` / `timeMachine_item_direct` reward or choose-box entry.
pub fn lookup_direct_item_reward(tid: u32) -> Option<&'static DirectItemRewardEntry> {
    direct_reward_map().get(&tid)
}

/// Total number of embedded `item_direct` chest/box definitions.
pub fn direct_item_reward_count() -> usize {
    direct_reward_map().len()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn embedded_direct_item_rewards_cover_real_chests_and_choose_boxes() {
        assert!(direct_item_reward_count() >= 6_800);

        // Choose-box: Gói Trang Sức Cam (28002 -> 4|28004|1, 4|28005|1)
        let acc = lookup_direct_item_reward(28_002).expect("28002");
        assert!(acc.is_choose);
        assert_eq!(acc.triplets, vec![(4, 28_004, 1), (4, 28_005, 1)]);

        // Choose-box: Túi Chọn Mảnh Pet Phẩm 15 (27503 -> 3450001..3450004)
        let pet = lookup_direct_item_reward(27_503).expect("27503");
        assert!(pet.is_choose);
        assert_eq!(pet.triplets[0], (4, 3_450_001, 1));
        assert_eq!(pet.triplets.len(), 4);

        // Direct reward chest: Quà Lao Động Vinh Quang 2 (28575)
        let gift = lookup_direct_item_reward(28_575).expect("28575");
        assert!(!gift.is_choose);
        assert_eq!(
            gift.triplets,
            vec![
                (4, 18_201, 10),
                (4, 18_211, 10),
                (4, 28_403, 10),
                (4, 28_405, 10)
            ]
        );

        // Stamina pill 22102 -> 14|0|25
        let stam = lookup_direct_item_reward(22_102).expect("22102");
        assert!(!stam.is_choose);
        assert_eq!(stam.triplets, vec![(14, 0, 25)]);
    }
}
