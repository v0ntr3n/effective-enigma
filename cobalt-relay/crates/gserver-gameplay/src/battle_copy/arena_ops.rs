//! Extracted Arena & TM Arena reward guards, ladder rank swap + breakthrough Gold,
//! keeping `arena.rs` well under the Gate 1 size ratchet.

use super::tower_ops::is_valid_recent_rank_day;
use super::*;
use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::PlayerState;
use crate::protocol::{push, DtoValue, PushPacket};

/// Authentic `arena.db:arena_config` (`challenge_reward_num` & `challenge_reward`) tiers:
/// `reward_id 1..=7` -> `(required_challenges, item_15005_qty)` (`Đá Tướng Tinh`).
fn challenge_num_tier(reward_id: u32) -> Option<(u32, u32)> {
    match reward_id {
        1 => Some((5, 5)),
        2 => Some((10, 10)),
        3 => Some((15, 10)),
        4 => Some((20, 15)),
        5 => Some((30, 15)),
        6 => Some((45, 20)),
        7 => Some((60, 20)),
        _ => None,
    }
}

impl ArenaEngine {
    pub(super) fn apply_win_rank_swap_and_breakthrough(
        &mut self,
        player: &mut PlayerState,
        my_pos: u32,
        target_pos: u32,
        now_ts: u64,
        self_pushes: &mut Vec<PushPacket>,
    ) -> (u32, Vec<(u64, PushPacket)>) {
        if target_pos >= my_pos {
            return (my_pos, Vec::new());
        }
        let Some(mut my_entry) = self.ladder.remove(&my_pos) else {
            return (my_pos, Vec::new());
        };
        let Some(mut def_entry) = self.ladder.remove(&target_pos) else {
            self.ladder.insert(my_pos, my_entry);
            return (my_pos, Vec::new());
        };
        my_entry.position = target_pos;
        def_entry.position = my_pos;
        self.uid_to_pos.insert(player.uid, target_pos);
        self.uid_to_pos.insert(def_entry.uid, my_pos);
        let prev_best = self
            .history_min_pos
            .get(&player.uid)
            .copied()
            .unwrap_or(my_pos);
        if target_pos < prev_best {
            self.history_min_pos.insert(player.uid, target_pos);
            let jump = prev_best.saturating_sub(target_pos);
            let bonus_gold = i64::from(jump.saturating_mul(2).min(500));
            if bonus_gold > 0 {
                player.gold = player.gold.saturating_add(bonus_gold);
                self_pushes.push(PlayerState::build_user_update_push(
                    [("gold", DtoValue::from(player.gold))],
                    now_ts,
                ));
            }
        }
        let (def_uid, def_is_npc) = (def_entry.uid, def_entry.is_npc);
        self.ladder.insert(target_pos, my_entry);
        self.ladder.insert(my_pos, def_entry);

        let mut peer_pushes = Vec::new();
        if !def_is_npc {
            let (def_top10, def_opps) = self.top10_and_opponents(my_pos);
            peer_pushes.push((
                def_uid,
                PushPacket::new(
                    push::ARENA_DATA_REFRESH,
                    DtoValue::map([
                        ("position", DtoValue::from(my_pos)),
                        ("top10", DtoValue::Array(def_top10)),
                        ("opponents", DtoValue::Array(def_opps)),
                    ]),
                    now_ts,
                ),
            ));
        }
        (target_pos, peer_pushes)
    }

    pub fn fetch_challenge_num_reward(
        &mut self,
        player: &mut PlayerState,
        reward_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let Some((req_cnt, item_qty)) = challenge_num_tier(reward_id) else {
            return Err("invalid_reward_id");
        };
        if self
            .claimed_num_rewards
            .get(&player.uid)
            .is_some_and(|s| s.contains(&reward_id))
        {
            return Err("already_claimed");
        }
        let done = self.attacks_used.get(&player.uid).copied().unwrap_or(0);
        if done < req_cnt {
            return Err("challenge_num_not_enough");
        }
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Item {
                tid: 15_005,
                qty: item_qty,
            }],
            now_ts,
        )?;
        self.claimed_num_rewards
            .entry(player.uid)
            .or_default()
            .insert(reward_id);
        Ok((DtoValue::map([("ret", DtoValue::from("ok"))]), pushes))
    }

    pub fn tm_rec_rank_reward(
        &mut self,
        player: &mut PlayerState,
        activity_day: u64,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let day = if activity_day == 0 {
            prev_utc7_midnight_ts(now_ts)
        } else {
            activity_day
        };
        if !is_valid_recent_rank_day(day, now_ts) {
            return Err("invalid_activity_day");
        }
        if self
            .tm_claimed_rank_days
            .get(&player.uid)
            .is_some_and(|s| s.contains(&day))
        {
            return Ok((DtoValue::from("received"), Vec::new()));
        }
        let rewards = [
            RewardEntry::Item {
                tid: 10_015,
                qty: 10_000,
            },
            RewardEntry::Item {
                tid: 28_929,
                qty: 1,
            },
            RewardEntry::Item {
                tid: 20_413,
                qty: 2,
            },
            RewardEntry::TmTreasureCoin(800),
        ];
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.tm_claimed_rank_days
            .entry(player.uid)
            .or_default()
            .insert(day);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn tm_rec_challenge_reward(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_tm_day(player.uid, now_ts);
        if self.tm_rec_challenge.get(&player.uid).copied() == Some(1) {
            return Ok((DtoValue::from("received"), Vec::new()));
        }
        let atk = self.tm_atk_num.get(&player.uid).copied().unwrap_or(0);
        if atk == 0 {
            return Err("challenge_num_not_enough");
        }
        let pushes = grant_rewards_to_player(
            player,
            &[
                RewardEntry::TmTreasureCoin(300),
                RewardEntry::ArenaCoin(100),
            ],
            now_ts,
        )?;
        self.tm_rec_challenge.insert(player.uid, 1);
        Ok((DtoValue::from("ok"), pushes))
    }
}
