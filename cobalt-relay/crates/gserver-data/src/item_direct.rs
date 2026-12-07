//! Embedded authentic `item_direct` + `timeMachine_item_direct` chest/bag reward definitions
//! unpacked from `gserver_tables.bin.z`.

use std::collections::HashMap;
use std::sync::OnceLock;

/// Authentic reward/choose specification for an `item_direct` template ID (`20001..=30000`).
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct DirectItemRewardEntry {
    pub is_choose: bool,
    pub triplets: Vec<(u32, u32, u64)>,
}

fn direct_reward_map() -> &'static HashMap<u32, DirectItemRewardEntry> {
    static CACHE: OnceLock<HashMap<u32, DirectItemRewardEntry>> = OnceLock::new();
    CACHE.get_or_init(|| {
        let mut map = HashMap::with_capacity(7_000);
        for line in crate::data_section("item_direct_rewards.tsv").lines() {
            let mut cols = line.trim().splitn(3, '\t');
            let (Some(tid_s), Some(kind_s), Some(trips_s)) = (cols.next(), cols.next(), cols.next()) else {
                continue;
            };
            let Ok(tid) = tid_s.parse::<u32>() else {
                continue;
            };
            let triplets: Vec<(u32, u32, u64)> = trips_s
                .split(',')
                .filter_map(|part| {
                    let mut s = part.split('|');
                    let (pt, tpl, amt) = (
                        s.next()?.parse::<u32>().ok()?,
                        s.next()?.parse::<u32>().ok()?,
                        s.next()?.parse::<u64>().ok()?,
                    );
                    (pt > 0 && amt > 0).then_some((pt, tpl, amt))
                })
                .collect();
            if !triplets.is_empty() {
                map.insert(
                    tid,
                    DirectItemRewardEntry {
                        is_choose: kind_s == "C",
                        triplets,
                    },
                );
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
        let acc = lookup_direct_item_reward(28_002).expect("28002");
        assert!(acc.is_choose);
        assert_eq!(acc.triplets, vec![(4, 28_004, 1), (4, 28_005, 1)]);

        let pet = lookup_direct_item_reward(27_503).expect("27503");
        assert!(pet.is_choose);
        assert_eq!(pet.triplets[0], (4, 3_450_001, 1));
        assert_eq!(pet.triplets.len(), 4);

        let gift = lookup_direct_item_reward(28_575).expect("28575");
        assert!(!gift.is_choose);
        assert_eq!(
            gift.triplets,
            vec![(4, 18_201, 10), (4, 18_211, 10), (4, 28_403, 10), (4, 28_405, 10)]
        );

        let stam = lookup_direct_item_reward(22_102).expect("22102");
        assert!(!stam.is_choose);
        assert_eq!(stam.triplets, vec![(14, 0, 25)]);
    }
}
