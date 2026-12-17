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
        Ok((DtoValue::map([("ret", DtoValue::from("ok"))]), pushes))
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

pub(super) fn grant_dota_elite_first_reward(
    player: &mut PlayerState,
    layer_id: u32,
    now_ts: u64,
    pushes: &mut Vec<PushPacket>,
) -> Result<(), &'static str> {
    let Some(row) = gserver_data::authentic_dota_elite_row(layer_id, player.is_tm) else {
        return Ok(());
    };
    let first_rws = authentic_triples_to_rewards(&row.first_reward);
    if !first_rws.is_empty() {
        pushes.extend(grant_rewards_to_player(player, &first_rws, now_ts)?);
    }
    Ok(())
}

pub(super) fn grant_awake_copy_rewards(
    was_passed: bool,
    copy_id: u32,
    awake_row: Option<&gserver_data::AuthenticModeRow>,
    player: &mut PlayerState,
    now_ts: u64,
) -> Result<(DtoValue, Vec<DtoValue>, Vec<PushPacket>), &'static str> {
    let mut rewards = awake_row
        .map(|r| authentic_triples_to_rewards(&r.rewards))
        .unwrap_or_default();
    if rewards.is_empty() {
        rewards = vec![
            RewardEntry::Copper(25_000),
            RewardEntry::Item { tid: 17002, qty: 2 },
        ];
    } else {
        rewards.push(RewardEntry::Copper(25_000));
    }
    let mut all_to_grant = rewards.clone();
    let mut first_reward_dto = Vec::new();
    if !was_passed {
        let triples = gserver_data::authentic_awake_first_reward(copy_id);
        for t in triples {
            first_reward_dto.push(DtoValue::array([
                DtoValue::from(t.rtype),
                DtoValue::from(t.id),
                DtoValue::from(t.qty),
            ]));
        }
        all_to_grant.extend(authentic_triples_to_rewards(triples));
    }
    let pushes = grant_rewards_to_player(player, &all_to_grant, now_ts)?;
    Ok((build_copy_drop_dto(&rewards), first_reward_dto, pushes))
}

fn scale_i64_bps(v: i64, bps: i64, min_val: i64) -> i64 {
    if v <= 0 {
        return v;
    }
    ((i128::from(v) * i128::from(bps)) / 10_000)
        .max(i128::from(min_val))
        .min(i128::from(i64::MAX)) as i64
}

pub(super) fn scale_enemy_team_bps(units: &mut [super::CombatUnit], bps: u32) {
    let bps = i64::from(bps.clamp(100, 10_000));
    if bps >= 10_000 {
        return;
    }
    for u in units {
        u.max_hp = scale_i64_bps(u.max_hp, bps, 100);
        u.cur_hp = u.max_hp;
        u.atk = scale_i64_bps(u.atk, bps, 10);
        u.melee_atk = scale_i64_bps(u.melee_atk, bps, 0);
        u.magic_atk = scale_i64_bps(u.magic_atk, bps, 0);
        u.gen_atk = scale_i64_bps(u.gen_atk, bps, 0);
        u.pdef = scale_i64_bps(u.pdef, bps, 0);
        u.mdef = scale_i64_bps(u.mdef, bps, 0);
        u.final_dmg = scale_i64_bps(u.final_dmg, bps, 0);
        u.final_avoid = scale_i64_bps(u.final_avoid, bps, 0);
        u.crit = scale_i64_bps(u.crit, bps, 0);
        u.dodge = scale_i64_bps(u.dodge, bps, 0);
        u.parry = scale_i64_bps(u.parry, bps, 0);
        u.final_damage_add = scale_i64_bps(u.final_damage_add, bps, 0);
        u.final_undamage_add = scale_i64_bps(u.final_undamage_add, bps, 0);
    }
}

/// Scales Babel Tower enemy squad smoothly by `floor` (Floor 1 = 5% of raw endgame template,
/// scaling +2%/floor up to 100% at Floor 49+) so Floor 1 matches early/mid-game `fight_force`.
pub(super) fn scale_babel_floor_team(units: &mut [super::CombatUnit], floor: u32) {
    let bps = 500u32
        .saturating_add(floor.saturating_sub(1).saturating_mul(200))
        .min(10_000);
    scale_enemy_team_bps(units, bps);
}

/// Scales 3-player co-op Awakened Copy bosses for solo `quick_battle` (Stage 1 = 5% of raw
/// 3-player raid template, rising +1.5%/stage up to 33.3% solo cap).
pub(super) fn scale_solo_awake_team(units: &mut [super::CombatUnit], copy_id: u32) {
    let stage_idx = copy_id.saturating_sub(500_001);
    let bps = 500u32
        .saturating_add(stage_idx.saturating_mul(150))
        .min(3_333);
    scale_enemy_team_bps(units, bps);
}

#[cfg(test)]
mod tests {
    use super::*;

    fn strong_player(uid: u64, is_tm: bool) -> PlayerState {
        let mut p = PlayerState::new(uid, "TowerHero", 1);
        p.is_tm = is_tm;
        p.level = 1;
        for (slot, htid) in [(1usize, 401u32), (2, 101), (3, 201), (4, 301), (5, 204)] {
            let hid = 100 + slot as u64;
            let mut h = crate::player::HeroInstance::from_template(hid, htid, 200);
            h.evolve_level = 15;
            h.awake_level = 5;
            p.roster.heroes.insert(hid, h);
            p.roster.formation[slot] = hid;
        }
        for h in p.roster.heroes.values_mut() {
            h.level = 200;
            h.evolve_level = 15;
            h.upgrade_level = 10;
            h.hero_star_level = 5;
            h.awake_rank = 5;
            h.awake_level = 5;
        }
        p
    }

    #[test]
    fn awake_copy_quick_battle_awards_first_reward_once() {
        let ts = 1_797_600_000u64;
        let mut awake = AwakeCopyEngine::default();
        let mut copy = CopyCampaignEngine::new();
        let mut p = strong_player(71_001, false);

        // First clear of 500001 -> awards first_reward 4|10031|6 + regular reward
        let (r1, _) = awake
            .quick_battle(&mut p, 500_001, &mut copy, ts)
            .expect("first clear ok");
        assert_eq!(
            r1.get("is_first_pass").and_then(DtoValue::as_bool),
            Some(true)
        );
        let fr1 = r1
            .get("first_reward")
            .and_then(DtoValue::as_array)
            .expect("first_reward array");
        assert_eq!(fr1.len(), 1);
        let qty_after_first = p.bag.count_by_tid(10_031);
        assert!(qty_after_first >= 6, "must grant first_reward 10031 x 6");

        // Repeat clear -> is_first_pass = false, first_reward = [], delta < 6
        let (r2, _) = awake
            .quick_battle(&mut p, 500_001, &mut copy, ts + 10)
            .expect("repeat clear ok");
        assert_eq!(
            r2.get("is_first_pass").and_then(DtoValue::as_bool),
            Some(false)
        );
        assert!(r2
            .get("first_reward")
            .and_then(DtoValue::as_array)
            .is_some_and(<[DtoValue]>::is_empty));
        let delta2 = p.bag.count_by_tid(10_031) - qty_after_first;
        assert!(
            delta2 < 6,
            "repeat clear must not re-grant first_reward 10031 x 6, got +{delta2}"
        );
    }

    #[test]
    fn dota_elite_first_clear_grants_authentic_tower_coin_bonus_once() {
        let ts = 1_797_600_200u64;
        let mut copy = CopyCampaignEngine::new();

        // Mainline Dota Elite layer 1: first_reward = 10|0|2000 (+ baseline 550 = 2550)
        let mut dota_m = DotaTowerEngine::default();
        let mut p_m = strong_player(71_002, false);
        dota_m
            .attack_mode(&p_m, 1, 1, false, &mut copy)
            .expect("attack elite 1");
        dota_m.pass(&mut p_m, 1, 1, true, ts).expect("pass elite 1");
        assert_eq!(p_m.currency_by_price_type(10), 2_550);
        // Repeat clear layer 1: only baseline 550, no extra 2000
        dota_m
            .attack_mode(&p_m, 1, 1, false, &mut copy)
            .expect("repeat elite 1");
        dota_m
            .pass(&mut p_m, 1, 1, true, ts + 5)
            .expect("repeat pass");
        assert_eq!(p_m.currency_by_price_type(10), 3_100);

        // Time Machine Dota Elite layer 1: first_reward = 10|0|30000 (+ baseline 550 = 30550)
        let mut dota_tm = DotaTowerEngine::default();
        let mut p_tm = strong_player(71_003, true);
        dota_tm
            .attack_mode(&p_tm, 1, 1, true, &mut copy)
            .expect("tm attack elite 1");
        dota_tm
            .pass(&mut p_tm, 1, 1, true, ts)
            .expect("tm pass elite 1");
        assert_eq!(p_tm.currency_by_price_type(10), 30_550);
    }

    #[test]
    fn babel_floor1_and_solo_awake_stage1_are_beatable_by_lv120_squad() {
        let ts = 1_797_600_500u64;
        let mut copy = CopyCampaignEngine::new();
        let mut p = PlayerState::new(71_005, "MidSquadHero", 1);
        p.level = 120;
        for (slot, htid) in [(1usize, 401u32), (2, 101), (3, 201), (4, 301), (5, 204)] {
            let hid = 200 + slot as u64;
            let mut h = crate::player::HeroInstance::from_template(hid, htid, 120);
            h.evolve_level = 5;
            p.roster.heroes.insert(hid, h);
            p.roster.formation[slot] = hid;
        }
        for h in p.roster.heroes.values_mut() {
            h.level = 120;
            h.evolve_level = 5;
        }

        // Babel Tower Floor 1 -> success + drops bag item 1001
        let mut babel = BabelTowerEngine::default();
        let (b_ret, _) = babel
            .attack(&mut p, 1, 1, &mut copy, ts)
            .expect("babel floor 1 ok");
        assert_eq!(
            b_ret.get("result").and_then(DtoValue::as_str),
            Some("success")
        );
        let bag = babel.get_bag_info(p.uid);
        assert_eq!(bag.get("1001").and_then(DtoValue::as_u32), Some(1));

        // Solo Awakened Copy Stage 500001 -> win + first_reward
        let mut awake = AwakeCopyEngine::default();
        let (a_ret, _) = awake
            .quick_battle(&mut p, 500_001, &mut copy, ts + 5)
            .expect("awake stage 1 ok");
        assert_eq!(a_ret.get("ret").and_then(DtoValue::as_str), Some("ok"));
        assert_eq!(a_ret.get("isWin").and_then(DtoValue::as_bool), Some(true));
        assert_eq!(
            a_ret.get("is_first_pass").and_then(DtoValue::as_bool),
            Some(true)
        );
    }
}
