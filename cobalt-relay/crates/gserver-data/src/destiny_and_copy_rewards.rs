//! Authentic Thiên Mệnh (`destiny.db` / `timeMachine_destiny.db`) and Copy First-Clear
//! reward tables (`awakeCopy.db`, `dota.db:dota_elite`, `timeMachine_dota.db:timeMachine_dota_elite`,
//! `pillCopy.db`, `statueCopy.db`, `darkGold.db:copy_darkGold`, `heroLegend.db:copy_heroLegend`).

use std::collections::BTreeMap;
use std::io::Read;
use std::sync::OnceLock;

use crate::authentic_db::{parse_reward_triples, AuthenticRewardTriple};

const DESTINY_COPY_REWARDS_ZLIB: &[u8] = include_bytes!("data/destiny_and_copy_rewards.tsv.zlib");

#[derive(Debug, Clone)]
pub struct AuthenticDestinyNode {
    pub id: i32,
    pub fore_id: i32,
    pub back_id_main: i32,
    pub back_id_tm: i32,
    pub cost_item_tid: u32,
    pub cost_item_qty: u32,
    pub cost_destiny_star: u32,
    pub rewards: Vec<AuthenticRewardTriple>,
    pub change_hero_main_male: u32,
    pub change_hero_main_female: u32,
    pub change_hero_tm_male: u32,
    pub change_hero_tm_female: u32,
}

impl AuthenticDestinyNode {
    #[inline]
    pub const fn back_id(&self, is_tm: bool) -> i32 {
        if is_tm {
            self.back_id_tm
        } else {
            self.back_id_main
        }
    }

    #[inline]
    pub const fn change_hero_for(&self, is_tm: bool, is_female: bool) -> u32 {
        match (is_tm, is_female) {
            (false, false) => self.change_hero_main_male,
            (false, true) => self.change_hero_main_female,
            (true, false) => self.change_hero_tm_male,
            (true, true) => self.change_hero_tm_female,
        }
    }
}

#[derive(Debug, Clone)]
pub struct AuthenticDotaEliteRow {
    pub layer_id: u32,
    pub first_reward: Vec<AuthenticRewardTriple>,
    pub reward: Vec<AuthenticRewardTriple>,
}

struct DestinyAndCopyRewardsDb {
    destiny_by_id: BTreeMap<i32, AuthenticDestinyNode>,
    destiny_first_id: i32,
    destiny_node_by_cost_item: BTreeMap<u32, i32>,
    awake_first: BTreeMap<u32, Vec<AuthenticRewardTriple>>,
    dota_elite_main: BTreeMap<u32, AuthenticDotaEliteRow>,
    dota_elite_tm: BTreeMap<u32, AuthenticDotaEliteRow>,
    copy_first_pass: BTreeMap<u32, Vec<AuthenticRewardTriple>>,
}

fn db() -> &'static DestinyAndCopyRewardsDb {
    static DB: OnceLock<DestinyAndCopyRewardsDb> = OnceLock::new();
    DB.get_or_init(|| {
        let owned_fallback;
        let raw: &str =
            if let Some(baked) = crate::baked_tables::baked_destiny_and_copy_rewards_tsv() {
                baked
            } else {
                let mut dec = flate2::read::ZlibDecoder::new(DESTINY_COPY_REWARDS_ZLIB);
                let mut buf = String::new();
                dec.read_to_string(&mut buf)
                    .expect("valid destiny_and_copy_rewards.tsv.zlib");
                owned_fallback = buf;
                &owned_fallback
            };

        let mut destiny_by_id = BTreeMap::new();
        let mut destiny_first_id = 1002i32;
        let mut destiny_node_by_cost_item = BTreeMap::new();
        let mut awake_first = BTreeMap::new();
        let mut dota_elite_main = BTreeMap::new();
        let mut dota_elite_tm = BTreeMap::new();
        let mut copy_first_pass = BTreeMap::new();

        let mut section = "";
        for line in raw.lines() {
            let trimmed = line.trim();
            if trimmed.is_empty() {
                continue;
            }
            if trimmed.starts_with('[') && trimmed.ends_with(']') {
                section = trimmed;
                continue;
            }
            match section {
                "[DESTINY]" => {
                    let cols: Vec<&str> = line.split('\t').collect();
                    if cols.len() < 12 {
                        continue;
                    }
                    let Ok(id) = cols[0].parse::<i32>() else {
                        continue;
                    };
                    let fore_id = cols[1].parse::<i32>().unwrap_or(0);
                    let back_id_main = cols[2].parse::<i32>().unwrap_or(0);
                    let back_id_tm = cols[3].parse::<i32>().unwrap_or(0);
                    let cost_item_tid = cols[4].parse::<u32>().unwrap_or(0);
                    let cost_item_qty = cols[5].parse::<u32>().unwrap_or(0);
                    let cost_destiny_star = cols[6].parse::<u32>().unwrap_or(0);
                    let rewards = parse_reward_triples(cols[7]);
                    let change_hero_main_male = cols[8].parse::<u32>().unwrap_or(0);
                    let change_hero_main_female = cols[9].parse::<u32>().unwrap_or(0);
                    let change_hero_tm_male = cols[10].parse::<u32>().unwrap_or(0);
                    let change_hero_tm_female = cols[11].parse::<u32>().unwrap_or(0);
                    if fore_id == 0 {
                        destiny_first_id = id;
                    }
                    if cost_item_tid > 0 {
                        destiny_node_by_cost_item.entry(cost_item_tid).or_insert(id);
                    }
                    destiny_by_id.insert(
                        id,
                        AuthenticDestinyNode {
                            id,
                            fore_id,
                            back_id_main,
                            back_id_tm,
                            cost_item_tid,
                            cost_item_qty,
                            cost_destiny_star,
                            rewards,
                            change_hero_main_male,
                            change_hero_main_female,
                            change_hero_tm_male,
                            change_hero_tm_female,
                        },
                    );
                }
                "[AWAKE_FIRST]" => {
                    if let Some((id_s, rw_s)) = line.split_once('\t') {
                        if let Ok(id) = id_s.parse::<u32>() {
                            let parsed = parse_reward_triples(rw_s);
                            if !parsed.is_empty() {
                                awake_first.insert(id, parsed);
                            }
                        }
                    }
                }
                "[DOTA_ELITE]" => {
                    let cols: Vec<&str> = line.split('\t').collect();
                    if cols.len() < 4 {
                        continue;
                    }
                    let is_tm = cols[0] == "1";
                    let Ok(layer_id) = cols[1].parse::<u32>() else {
                        continue;
                    };
                    let row = AuthenticDotaEliteRow {
                        layer_id,
                        first_reward: parse_reward_triples(cols[2]),
                        reward: parse_reward_triples(cols[3]),
                    };
                    if is_tm {
                        dota_elite_tm.insert(layer_id, row);
                    } else {
                        dota_elite_main.insert(layer_id, row);
                    }
                }
                "[COPY_FIRST_PASS]" => {
                    if let Some((id_s, rw_s)) = line.split_once('\t') {
                        if let Ok(ch_id) = id_s.parse::<u32>() {
                            let parsed = parse_reward_triples(rw_s);
                            if !parsed.is_empty() {
                                copy_first_pass.insert(ch_id, parsed);
                            }
                        }
                    }
                }
                _ => {}
            }
        }

        DestinyAndCopyRewardsDb {
            destiny_by_id,
            destiny_first_id,
            destiny_node_by_cost_item,
            awake_first,
            dota_elite_main,
            dota_elite_tm,
            copy_first_pass,
        }
    })
}

#[must_use]
pub fn authentic_destiny_node(id: i32) -> Option<&'static AuthenticDestinyNode> {
    db().destiny_by_id.get(&id)
}

#[must_use]
pub fn authentic_destiny_first_id() -> i32 {
    db().destiny_first_id
}

/// Returns the next authentic Thiên Mệnh node after `cur_destiny` (`0` -> first node `1002`).
#[must_use]
pub fn authentic_destiny_next_node(
    cur_destiny: i32,
    is_tm: bool,
) -> Option<&'static AuthenticDestinyNode> {
    let d = db();
    if cur_destiny <= 0 {
        return d.destiny_by_id.get(&d.destiny_first_id);
    }
    let cur = d.destiny_by_id.get(&cur_destiny)?;
    let next_id = cur.back_id(is_tm);
    if next_id <= 0 {
        return None;
    }
    d.destiny_by_id.get(&next_id)
}

/// Maps a Thiên Mệnh star fragment item TID (`12001..=12204`) to the destiny node ID that consumes it.
#[must_use]
pub fn authentic_destiny_node_for_item(item_tid: u32) -> Option<i32> {
    db().destiny_node_by_cost_item.get(&item_tid).copied()
}

#[must_use]
pub fn authentic_awake_first_reward(copy_id: u32) -> &'static [AuthenticRewardTriple] {
    db().awake_first
        .get(&copy_id)
        .map(Vec::as_slice)
        .unwrap_or(&[])
}

#[must_use]
pub fn authentic_dota_elite_row(
    layer_id: u32,
    is_tm: bool,
) -> Option<&'static AuthenticDotaEliteRow> {
    if is_tm {
        db().dota_elite_tm.get(&layer_id)
    } else {
        db().dota_elite_main.get(&layer_id)
    }
}

/// Authentic `reward_1` chapter first-clear rewards for `pillCopy` (`9001..=9020`),
/// `statueCopy` (`13001..=13016`), `darkGoldCopy` (`12001..=12016`), and
/// `heroLegendCopy` (`7001..=7050`).
#[must_use]
pub fn authentic_themed_copy_first_pass_reward(
    chapter_id: u32,
) -> &'static [AuthenticRewardTriple] {
    db().copy_first_pass
        .get(&chapter_id)
        .map(Vec::as_slice)
        .unwrap_or(&[])
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn embedded_destiny_and_copy_reward_tables_load_completely() {
        assert_eq!(authentic_destiny_first_id(), 1002);
        let n1002 = authentic_destiny_node(1002).expect("node 1002");
        assert_eq!(n1002.fore_id, 0);
        assert_eq!(n1002.back_id(false), 1004);
        assert_eq!(n1002.cost_item_tid, 12_001);
        assert_eq!(n1002.cost_item_qty, 1);

        let n1004 = authentic_destiny_node(1004).expect("node 1004");
        assert_eq!(n1004.cost_item_tid, 0);
        assert_eq!(n1004.change_hero_for(false, false), 3);
        assert_eq!(n1004.change_hero_for(false, true), 4);
        assert_eq!(n1004.back_id(false), 2002);
        assert_eq!(authentic_destiny_node_for_item(12_001), Some(1002));

        let n4006 = authentic_destiny_node(4006).expect("node 4006");
        assert_eq!(n4006.change_hero_for(false, false), 5);
        assert_eq!(n4006.change_hero_for(true, false), 0);

        let awake1 = authentic_awake_first_reward(500_001);
        assert_eq!(awake1.len(), 1);
        assert_eq!(
            (awake1[0].rtype, awake1[0].id, awake1[0].qty),
            (4, 10031, 6)
        );

        let dota_m1 = authentic_dota_elite_row(1, false).expect("dota elite 1 main");
        assert_eq!(dota_m1.first_reward[0].rtype, 10);
        assert_eq!(dota_m1.first_reward[0].qty, 2_000);
        let dota_t1 = authentic_dota_elite_row(1, true).expect("dota elite 1 tm");
        assert_eq!(dota_t1.first_reward[0].qty, 30_000);

        assert!(!authentic_themed_copy_first_pass_reward(9_001).is_empty());
        assert!(!authentic_themed_copy_first_pass_reward(13_001).is_empty());
        assert!(!authentic_themed_copy_first_pass_reward(12_001).is_empty());
        assert!(!authentic_themed_copy_first_pass_reward(7_001).is_empty());
    }
}
