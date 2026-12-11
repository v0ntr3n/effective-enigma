//! Extracted Babel Tower & TM Dota Top guard operations (`reset_with_cost`, `use_item_in_bag`,
//! `top_rec_rank_reward`) keeping `towers.rs` comfortably under the Gate 1 ratchet.

use super::*;
use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::PlayerState;
use crate::protocol::{DtoValue, PushPacket};

pub(super) fn is_valid_recent_rank_day(day: u64, now_ts: u64) -> bool {
    if now_ts == 0 {
        return day > 0;
    }
    let today_mid = prev_utc7_midnight_ts(now_ts).saturating_add(86_400);
    let min_day = today_mid.saturating_sub(8 * 86_400);
    day >= min_day
        && day <= today_mid
        && day.saturating_add(UTC7_OFFSET_SECS).is_multiple_of(86_400)
}

impl BabelTowerEngine {
    pub const DAILY_RESET_LIMIT: u32 = 2;

    pub fn reset_with_cost(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let cur_resets = self.players.get(&player.uid).map_or(0, |s| s.reset_num);
        if cur_resets >= Self::DAILY_RESET_LIMIT {
            return Err("reset_limit_reached");
        }
        let cost = if cur_resets == 0 { 0i64 } else { 50 };
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        player.gold -= cost;
        let st = self.players.entry(player.uid).or_default();
        st.reset_num = cur_resets + 1;
        st.floor = 1;
        st.pass_tag = 0;
        st.idx = 0;
        st.is_sweep = 0;
        st.is_over = 0;
        st.passed_idx.clear();
        st.attr_buffs.clear();
        let pushes = if cost > 0 {
            vec![PlayerState::build_user_update_push(
                [("gold", DtoValue::from(player.gold))],
                now_ts,
            )]
        } else {
            Vec::new()
        };
        Ok((self.get_babeltower_info(player.uid, now_ts), pushes))
    }

    pub fn use_item_in_bag(
        &mut self,
        player: &mut PlayerState,
        item_id: u32,
        count: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if item_id == 0 || count == 0 {
            return Err("invalid_babel_item");
        }
        let have = self
            .players
            .get(&player.uid)
            .and_then(|s| s.bag_items.get(&item_id))
            .copied()
            .unwrap_or(0);
        if have < count {
            return Err("not_enough_babel_item");
        }
        let copper_gain = i64::from(count).saturating_mul(5_000);
        let pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(copper_gain)], now_ts)?;
        let st = self.players.entry(player.uid).or_default();
        let rem = have - count;
        if rem == 0 {
            st.bag_items.remove(&item_id);
        } else {
            st.bag_items.insert(item_id, rem);
        }
        Ok((DtoValue::from("ok"), pushes))
    }
}

impl DotaTowerEngine {
    pub fn top_rec_rank_reward(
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
        let st_opt = self.players.get(&player.uid);
        if st_opt.is_none_or(|st| st.normal_max_layer == 0) {
            return Err("not_ranked");
        }
        if st_opt.is_some_and(|st| st.top_claimed_rank_days.contains(&day)) {
            return Ok((DtoValue::from("received"), Vec::new()));
        }
        let pushes = grant_rewards_to_player(player, &dota_rank_rewards_for(1, 1), now_ts)?;
        self.players
            .entry(player.uid)
            .or_default()
            .top_claimed_rank_days
            .insert(day);
        Ok((DtoValue::from("ok"), pushes))
    }
}
