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

struct DirectRewardMaps {
    main: HashMap<u32, DirectItemRewardEntry>,
    tm: HashMap<u32, DirectItemRewardEntry>,
}

static DIRECT_REWARD_CACHE: OnceLock<DirectRewardMaps> = OnceLock::new();

fn parse_direct_reward_maps(raw_tsv: &str) -> DirectRewardMaps {
    let mut main = HashMap::with_capacity(7_000);
    let mut tm = HashMap::with_capacity(512);
    for line in raw_tsv.lines() {
        let mut cols = line.trim().splitn(3, '\t');
        let (Some(tid_raw), Some(kind_s), Some(trips_s)) = (cols.next(), cols.next(), cols.next())
        else {
            continue;
        };
        let (is_tm_row, tid_s) = match tid_raw.strip_prefix("TM:") {
            Some(rest) => (true, rest),
            None => (false, tid_raw),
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
            let entry = DirectItemRewardEntry {
                is_choose: kind_s == "C",
                triplets,
            };
            if is_tm_row {
                tm.insert(tid, entry);
            } else {
                main.insert(tid, entry);
            }
        }
    }
    DirectRewardMaps { main, tm }
}

pub(crate) fn hydrate_from_section(raw_tsv: &str) {
    let _ = DIRECT_REWARD_CACHE.get_or_init(|| parse_direct_reward_maps(raw_tsv));
}

fn direct_reward_maps() -> &'static DirectRewardMaps {
    if let Some(m) = DIRECT_REWARD_CACHE.get() {
        return m;
    }
    crate::ensure_core_tables_hydrated();
    DIRECT_REWARD_CACHE
        .get()
        .expect("DIRECT_REWARD_CACHE hydrated")
}

/// Look up an authentic Mainline `item_direct` (with fallback to `timeMachine_item_direct`) reward or choose-box entry.
pub fn lookup_direct_item_reward(tid: u32) -> Option<&'static DirectItemRewardEntry> {
    lookup_direct_item_reward_for_realm(tid, false)
}

/// Look up an authentic realm-specific (`item_direct` when `!is_tm`, `timeMachine_item_direct` first when `is_tm`) entry.
pub fn lookup_direct_item_reward_for_realm(
    tid: u32,
    is_tm: bool,
) -> Option<&'static DirectItemRewardEntry> {
    let maps = direct_reward_maps();
    if is_tm {
        maps.tm.get(&tid).or_else(|| maps.main.get(&tid))
    } else {
        maps.main.get(&tid).or_else(|| maps.tm.get(&tid))
    }
}

/// Total number of embedded Mainline `item_direct` chest/box definitions.
pub fn direct_item_reward_count() -> usize {
    direct_reward_maps().main.len()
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
            vec![
                (4, 18_201, 10),
                (4, 18_211, 10),
                (4, 28_403, 10),
                (4, 28_405, 10)
            ]
        );

        let stam = lookup_direct_item_reward(22_102).expect("22102");
        assert!(!stam.is_choose);
        assert_eq!(stam.triplets, vec![(14, 0, 25)]);

        let tm_28722 = lookup_direct_item_reward_for_realm(28_722, true).expect("TM 28722");
        assert!(tm_28722.is_choose);
        assert_eq!(tm_28722.triplets[0], (26, 50, 1));

        let tm_28929 = lookup_direct_item_reward_for_realm(28_929, true).expect("TM 28929");
        assert!(tm_28929.is_choose);
        assert_eq!(tm_28929.triplets[0], (26, 79, 1));

        let main_28937 = lookup_direct_item_reward_for_realm(28_937, false).expect("Main 28937");
        assert!(main_28937.is_choose);
        assert_eq!(main_28937.triplets, vec![(26, 4, 1), (26, 7, 1)]);
    }
}
