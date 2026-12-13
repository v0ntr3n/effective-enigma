//! Mainline & Time Machine Campaign Copy `first_pass_reward` (Thiên Mệnh `star_fragment`
//! items `12001..=12204`) + retroactive backfill for players who cleared chapters before
//! `first_pass_reward` granting was wired.

use std::collections::BTreeMap;

use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::PlayerState;
use crate::protocol::{DtoValue, PushPacket};

use super::campaign::{last_stage_for_chapter, CopyCampaignEngine};
use super::combat::authentic_triples_to_rewards;

/// Grants the authentic `first_pass_reward` for `chapter_id` (`copy.db:copy` or
/// `timeMachine_copy.db:timeMachine_copy`) and returns the `star_fragment` map
/// (`{ "<tid>": qty }`) expected by `mod_copy_01.lua` / `tm_copy.lua`.
pub(super) fn grant_chapter_first_pass_reward(
    chapter_id: u32,
    is_tm: bool,
    player: &mut PlayerState,
    now_ts: u64,
    pushes: &mut Vec<PushPacket>,
) -> Result<BTreeMap<String, DtoValue>, &'static str> {
    let Some(chap_row) = gserver_data::authentic_chapter(chapter_id, is_tm) else {
        return Ok(BTreeMap::new());
    };
    if chap_row.first_pass_reward.is_empty() {
        return Ok(BTreeMap::new());
    }
    let rewards = authentic_triples_to_rewards(&chap_row.first_pass_reward);
    if rewards.is_empty() {
        return Ok(BTreeMap::new());
    }
    let fp_pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
    pushes.extend(fp_pushes);

    let mut star_fragment: BTreeMap<String, u32> = BTreeMap::new();
    for rw in &rewards {
        if let RewardEntry::Item { tid, qty } = *rw {
            *star_fragment.entry(tid.to_string()).or_insert(0) += qty;
        }
    }
    Ok(star_fragment
        .into_iter()
        .map(|(k, v)| (k, DtoValue::from(v)))
        .collect())
}

impl CopyCampaignEngine {
    pub(super) fn claim_chapter_first_pass(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_type: u32,
        is_tm: bool,
        now_ts: u64,
        pushes: &mut Vec<PushPacket>,
    ) -> Result<BTreeMap<String, DtoValue>, &'static str> {
        let sf = grant_chapter_first_pass_reward(chapter_id, is_tm, player, now_ts, pushes)?;
        if let Some(chap) = self
            .progress
            .get_mut(&(player.uid, is_tm, copy_type))
            .and_then(|chaps| chaps.get_mut(&chapter_id))
        {
            chap.first_pass_claimed = true;
        }
        Ok(sf)
    }

    /// Retroactively grants missed `first_pass_reward` items for every cleared normal/TM
    /// campaign chapter whose `first_pass_claimed` flag is still `false`, skipping any
    /// Thiên Mệnh item whose corresponding destiny node is already lit (`player.destiny >= node`)
    /// or already owned in the player's bag.
    pub fn backfill_first_pass_rewards(
        &mut self,
        player: &mut PlayerState,
        is_tm: bool,
        now_ts: u64,
    ) -> Vec<PushPacket> {
        let Some(chapters) = self.progress.get_mut(&(player.uid, is_tm, 1)) else {
            return Vec::new();
        };
        let mut to_grant: Vec<RewardEntry> = Vec::new();
        let mut claimed_chaps: Vec<u32> = Vec::new();
        for (&chap_id, chap) in chapters.iter() {
            if chap.first_pass_claimed {
                continue;
            }
            let cleared = last_stage_for_chapter(chap_id, is_tm)
                .and_then(|sid| chap.stages.get(&sid))
                .is_some_and(|r| r.stars > 0);
            if !cleared {
                continue;
            }
            claimed_chaps.push(chap_id);
            let Some(chap_row) = gserver_data::authentic_chapter(chap_id, is_tm) else {
                continue;
            };
            for rw in authentic_triples_to_rewards(&chap_row.first_pass_reward) {
                if let RewardEntry::Item { tid, qty } = rw {
                    let already_lit = player.destiny > 0
                        && gserver_data::authentic_destiny_node_for_item(tid)
                            .is_some_and(|node_id| player.destiny >= node_id);
                    if already_lit || player.bag.count_by_tid(tid) >= qty {
                        continue;
                    }
                }
                to_grant.push(rw);
            }
        }
        if claimed_chaps.is_empty() {
            return Vec::new();
        }
        for chap_id in claimed_chaps {
            if let Some(chap) = chapters.get_mut(&chap_id) {
                chap.first_pass_claimed = true;
            }
        }
        if to_grant.is_empty() {
            return Vec::new();
        }
        grant_rewards_to_player(player, &to_grant, now_ts).unwrap_or_default()
    }

    /// Returns `(rewards, any_marked)` for chapters cleared on `(uid, is_tm)` whose
    /// `first_pass_claimed` is still `false`, marking them claimed. Used by `destiny.getDestinyInfo`
    /// / `newDestiny.getDestinyInfo` in `gserver-events` to backfill directly onto `PlayerProfile`.
    pub fn drain_unclaimed_first_pass_rewards(
        &mut self,
        uid: u64,
        is_tm: bool,
        player_destiny: i32,
    ) -> (Vec<gserver_data::AuthenticRewardTriple>, bool) {
        let Some(chapters) = self.progress.get_mut(&(uid, is_tm, 1)) else {
            return (Vec::new(), false);
        };
        let mut out = Vec::new();
        let mut any_marked = false;
        for (&chap_id, chap) in chapters.iter_mut() {
            if chap.first_pass_claimed {
                continue;
            }
            let cleared = last_stage_for_chapter(chap_id, is_tm)
                .and_then(|sid| chap.stages.get(&sid))
                .is_some_and(|r| r.stars > 0);
            if !cleared {
                continue;
            }
            chap.first_pass_claimed = true;
            any_marked = true;
            let Some(chap_row) = gserver_data::authentic_chapter(chap_id, is_tm) else {
                continue;
            };
            for &triple in &chap_row.first_pass_reward {
                if triple.rtype == 4 {
                    let already_lit = player_destiny > 0
                        && gserver_data::authentic_destiny_node_for_item(triple.id)
                            .is_some_and(|node_id| player_destiny >= node_id);
                    if already_lit {
                        continue;
                    }
                }
                out.push(triple);
            }
        }
        (out, any_marked)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn strong_player(uid: u64, is_tm: bool) -> PlayerState {
        let mut p = PlayerState::new(uid, "CopyHero", 1);
        p.is_tm = is_tm;
        p.level = 120;
        p.execution = 200;
        for h in p.roster.heroes.values_mut() {
            h.level = 120;
            h.atk = 500_000;
            h.max_hp = 5_000_000;
            h.cur_hp = 5_000_000;
            h.pdef = 100_000;
            h.mdef = 100_000;
        }
        p
    }

    #[test]
    fn mainline_and_tm_copy_pass_grant_first_pass_reward_and_star_fragment_once() {
        let ts = 1_797_600_000u64;
        let mut copy = CopyCampaignEngine::new();

        // Mainline chapter 1001: clear all stages -> final stage 100106 grants 4|12001|1
        let mut p_main = strong_player(70_001, false);
        let mut pass1 = DtoValue::Null;
        for sid in [100_101u32, 100_102, 100_103, 100_105, 100_106] {
            copy.attack_stage(&p_main, 1001, sid, false)
                .unwrap_or_else(|e| panic!("attack {sid}: {e}"));
            pass1 = copy
                .pass_stage(&mut p_main, 1001, sid, ts + u64::from(sid - 100_100))
                .unwrap_or_else(|e| panic!("pass {sid}: {e}"))
                .0;
        }
        assert_eq!(p_main.bag.count_by_tid(12_001), 1);
        assert_eq!(
            pass1
                .get("star_fragment")
                .and_then(|m| m.get("12001"))
                .and_then(DtoValue::as_u32),
            Some(1)
        );
        // Repeat clear must NOT double-grant 12001
        copy.attack_stage(&p_main, 1001, 100_106, false)
            .expect("repeat attack");
        let (pass2, _) = copy
            .pass_stage(&mut p_main, 1001, 100_106, ts + 20)
            .expect("repeat pass");
        assert_eq!(p_main.bag.count_by_tid(12_001), 1);
        assert!(pass2
            .get("star_fragment")
            .and_then(DtoValue::as_map)
            .is_some_and(BTreeMap::is_empty));

        // Time Machine chapter 1001 -> 1002 final stage 100210 -> multi-item 12002x1 + 12003x1
        let mut p_tm = strong_player(70_002, true);
        p_tm.execution = 500;
        for sid in (100_101..=100_110u32).chain(100_201..=100_209u32) {
            let ch = sid / 100;
            copy.attack_tm_stage(&p_tm, ch, sid)
                .unwrap_or_else(|e| panic!("tm attack {sid}: {e}"));
            copy.pass_tm_stage(&mut p_tm, ch, sid, ts + 30)
                .unwrap_or_else(|e| panic!("tm pass {sid}: {e}"));
        }
        assert_eq!(p_tm.bag.count_by_tid(12_001), 1);
        copy.attack_tm_stage(&p_tm, 1002, 100_210)
            .expect("tm attack 100210");
        let (tm_pass, _) = copy
            .pass_tm_stage(&mut p_tm, 1002, 100_210, ts + 40)
            .expect("tm pass 100210");
        assert_eq!(p_tm.bag.count_by_tid(12_002), 1);
        assert_eq!(p_tm.bag.count_by_tid(12_003), 1);
        let sf = tm_pass.get("star_fragment").expect("tm star_fragment");
        assert_eq!(sf.get("12002").and_then(DtoValue::as_u32), Some(1));
        assert_eq!(sf.get("12003").and_then(DtoValue::as_u32), Some(1));
    }

    #[test]
    fn retroactive_backfill_grants_unclaimed_and_skips_already_lit_destiny_nodes() {
        let ts = 1_797_600_100u64;
        let mut copy = CopyCampaignEngine::new();
        let legacy = DtoValue::map([(
            "1",
            DtoValue::map([
                (
                    "1001",
                    DtoValue::map([(
                        "stages",
                        DtoValue::map([(
                            "100106",
                            DtoValue::map([("stars", DtoValue::from(3u32))]),
                        )]),
                    )]),
                ),
                (
                    "1002",
                    DtoValue::map([(
                        "stages",
                        DtoValue::map([(
                            "100206",
                            DtoValue::map([("stars", DtoValue::from(3u32))]),
                        )]),
                    )]),
                ),
            ]),
        )]);
        copy.import_player_progress(70_003, &legacy);

        let mut p = strong_player(70_003, false);
        // Node 1002 (uses 12001) already lit -> must skip 12001, backfill 12002 only!
        p.destiny = 1002;
        let pushes = copy.backfill_first_pass_rewards(&mut p, false, ts);
        assert!(!pushes.is_empty());
        assert_eq!(p.bag.count_by_tid(12_001), 0);
        assert_eq!(p.bag.count_by_tid(12_002), 1);
        // Second call is idempotent
        assert!(copy
            .backfill_first_pass_rewards(&mut p, false, ts + 5)
            .is_empty());
        assert_eq!(p.bag.count_by_tid(12_002), 1);
    }
}
