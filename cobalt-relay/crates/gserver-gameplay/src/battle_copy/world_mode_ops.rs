//! Extracted Rebel damage reward guards, Discover patrol daily cap, and DevilCopy/SoaringCopy
//! currency + chapter-advance wire fixes, keeping `world_modes.rs` under the Gate 1 ratchet.

use std::collections::BTreeMap;

use super::*;
use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::PlayerState;
use crate::protocol::{DtoValue, PushPacket};

fn rebel_tier_damage_threshold(reward_id: u32) -> u64 {
    if reward_id <= 1 {
        1
    } else {
        u64::from(reward_id).saturating_mul(10_000)
    }
}

impl WorldBossAndRebelEngine {
    pub fn get_rebel_damage_reward(
        &mut self,
        player: &mut PlayerState,
        reward_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(1..=20).contains(&reward_id) {
            return Err("invalid_reward_id");
        }
        let (dmg, already) = self.rebel_players.get(&player.uid).map_or((0, false), |s| {
            (s.damage, s.damage_reward_claimed.contains(&reward_id))
        });
        if already {
            return Err("already_claimed");
        }
        if dmg < rebel_tier_damage_threshold(reward_id) {
            return Err("damage_not_enough");
        }
        let rewards = [
            RewardEntry::Copper(25_000),
            RewardEntry::Item {
                tid: 17_002,
                qty: 2,
            },
        ];
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.rebel_players
            .entry(player.uid)
            .or_default()
            .damage_reward_claimed
            .insert(reward_id);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn one_key_rebel_damage_reward(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let mut to_claim = Vec::new();
        {
            let st = self.rebel_players.entry(player.uid).or_default();
            for id in 1..=20u32 {
                if st.damage >= rebel_tier_damage_threshold(id)
                    && !st.damage_reward_claimed.contains(&id)
                {
                    to_claim.push(id);
                }
            }
        }
        if to_claim.is_empty() {
            return Err("already_claimed");
        }
        let n = to_claim.len() as i64;
        let rewards = [
            RewardEntry::Copper(25_000 * n),
            RewardEntry::Item {
                tid: 17_002,
                qty: (2 * to_claim.len()) as u32,
            },
        ];
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        let st = self.rebel_players.entry(player.uid).or_default();
        for id in to_claim {
            st.damage_reward_claimed.insert(id);
        }
        Ok((DtoValue::from("ok"), pushes))
    }
}

pub(super) fn grant_boss_rush_currencies(
    player: &mut PlayerState,
    is_soaring: bool,
    stage_id: u32,
    now_ts: u64,
    pushes: &mut Vec<PushPacket>,
) {
    let mut updated = Vec::new();
    if is_soaring {
        if let Some(f) = player.add_currency_by_price_type(78, 300 * u64::from(stage_id)) {
            updated.push(f);
        }
        if let Some(f) = player.add_currency_by_price_type(106, 100 * u64::from(stage_id)) {
            updated.push(f);
        }
    } else if let Some(f) = player.add_currency_by_price_type(64, 150 * u64::from(stage_id)) {
        updated.push(f);
    }
    if !updated.is_empty() {
        pushes.push(PlayerState::build_user_update_push(updated, now_ts));
    }
}

pub(super) fn build_boss_rush_va_copy(cleared: &std::collections::BTreeSet<u32>) -> DtoValue {
    let mut m = BTreeMap::new();
    for id in 1..=10u32 {
        m.insert(
            id.to_string(),
            DtoValue::map([("is_pass", DtoValue::from(u32::from(cleared.contains(&id))))]),
        );
    }
    DtoValue::Map(m)
}
