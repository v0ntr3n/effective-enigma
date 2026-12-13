//! Extracted Arena & TM Arena reward guards, ladder rank swap + breakthrough Gold,
//! keeping `arena.rs` well under the Gate 1 size ratchet.

use std::collections::BTreeMap;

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

/// Authentic `timeMachine_arena.db:timeMachine_challenge_config` (`level = 5000000~50~10`)
/// + `common.db:introduction:137` division tiers:
/// - `1`: Hạng Lông (`peak_fc < 2_000_000`)
/// - `2`: Hạng Nhẹ (`2_000_000 <= peak_fc < 5_000_000`)
/// - `3`: Hạng Nặng (`peak_fc >= 5_000_000`)
pub fn tm_stage_for_fc(peak_fc: u64) -> u32 {
    if peak_fc >= 5_000_000 {
        3
    } else if peak_fc >= 2_000_000 {
        2
    } else {
        1
    }
}

/// Exact 18-row `timeMachine_arena.db:timeMachine_challenge_reward` lookup for
/// `(team_type: 1..=3, rank: 1..=u32::MAX)`.
pub fn tm_rank_rewards_for(team_type: u32, rank: u32) -> Vec<RewardEntry> {
    let tier = team_type.clamp(1, 3);
    let r = rank.max(1);
    let (stone_qty, box_tid, scroll_qty, coin_qty): (u32, u32, u32, u64) = match (tier, r) {
        // Tier 1: Hạng Lông (`rank_type = 1`, rows 1..=6)
        (1, 1) => (10_000, 28_929, 2, 800),
        (1, 2) => (5_000, 28_722, 2, 500),
        (1, 3) => (3_000, 28_722, 1, 300),
        (1, 4..=10) => (2_000, 28_604, 1, 200),
        (1, 11..=20) => (1_000, 28_604, 1, 100),
        (1, _) => (200, 28_604, 1, 0),
        // Tier 2: Hạng Nhẹ (`rank_type = 2`, rows 501..=506)
        (2, 1) => (15_000, 28_929, 3, 1_500),
        (2, 2) => (8_000, 28_929, 2, 800),
        (2, 3) => (5_000, 28_722, 2, 500),
        (2, 4..=10) => (3_000, 28_722, 1, 300),
        (2, 11..=20) => (2_000, 28_604, 1, 200),
        (2, _) => (500, 28_604, 1, 0),
        // Tier 3: Hạng Nặng (`rank_type = 3`, rows 1001..=1006)
        (_, 1) => (20_000, 20_137, 3, 2_000),
        (_, 2) => (10_000, 28_929, 3, 1_500),
        (_, 3) => (8_000, 28_929, 2, 800),
        (_, 4..=10) => (5_000, 28_722, 2, 500),
        (_, 11..=20) => (3_000, 28_722, 1, 300),
        (_, _) => (1_000, 28_604, 1, 0),
    };
    let mut out = Vec::with_capacity(4);
    out.push(RewardEntry::Item {
        tid: 10_015,
        qty: stone_qty,
    });
    out.push(RewardEntry::Item {
        tid: box_tid,
        qty: 1,
    });
    out.push(RewardEntry::Item {
        tid: 20_413,
        qty: scroll_qty,
    });
    if coin_qty > 0 {
        out.push(RewardEntry::TmTreasureCoin(coin_qty));
    }
    out
}

impl ArenaEngine {
    /// Updates and returns the player's monotonic historical peak TM fight force.
    pub(super) fn record_tm_peak_fc(&mut self, uid: u64, fc: u64) -> u64 {
        let entry = self.tm_peak_fc.entry(uid).or_insert(0);
        if fc > *entry {
            *entry = fc;
        }
        *entry
    }

    /// Returns the player's TM division tier (`1` Hạng Lông, `2` Hạng Nhẹ, `3` Hạng Nặng)
    /// from their monotonic historical peak fight force.
    pub fn tm_stage_of(&self, uid: u64) -> u32 {
        let recorded = self.tm_peak_fc.get(&uid).copied().unwrap_or(0);
        let ladder_fc = self
            .uid_to_pos
            .get(&uid)
            .and_then(|pos| self.ladder.get(pos))
            .map_or(0, |c| c.fight_force);
        tm_stage_for_fc(recorded.max(ladder_fc))
    }

    /// Canonical TM Lôi Đài Tranh Bá sort order: `(defend_num DESC, fight_force DESC, pos ASC)`.
    pub(super) fn tm_sorted_ladder_keys(&self) -> Vec<(u32, u64, u32)> {
        let mut keys: Vec<(u32, u64, u32)> = Vec::with_capacity(self.ladder.len());
        for (&pos, comp) in &self.ladder {
            let defend_num = if comp.is_npc {
                0
            } else {
                self.tm_defend_num.get(&comp.uid).copied().unwrap_or(0)
            };
            keys.push((defend_num, comp.fight_force, pos));
        }
        keys.sort_unstable_by(|a, b| {
            b.0.cmp(&a.0)
                .then_with(|| b.1.cmp(&a.1))
                .then_with(|| a.2.cmp(&b.2))
        });
        keys
    }

    /// Returns the player's 1-based rank under the canonical TM defend-rank sort order.
    pub fn tm_defend_rank_of(&self, uid: u64) -> u32 {
        for (idx, (_, _, pos)) in self.tm_sorted_ladder_keys().into_iter().enumerate() {
            if self.ladder.get(&pos).is_some_and(|c| c.uid == uid) {
                return (idx + 1) as u32;
            }
        }
        self.uid_to_pos.get(&uid).copied().unwrap_or(16).max(1)
    }

    /// Builds a `TmArenaUserDto` resolving real `pid`, `dress_id`, `avatar_id`, and `title_id`
    /// from `all_players` / `player_snapshots` so `TmArenaUserDto:isSelf()` matches the player.
    pub(super) fn build_tm_competitor_dto(
        &self,
        comp: &ArenaCompetitor,
        rank: u32,
        server_num: u32,
        all_players: Option<&BTreeMap<u64, PlayerState>>,
    ) -> DtoValue {
        let live_p = (!comp.is_npc)
            .then(|| all_players.and_then(|m| m.get(&comp.uid)))
            .flatten();
        let snap = (!comp.is_npc)
            .then(|| self.player_snapshots.get(&comp.uid))
            .flatten();
        let pid_str: String = live_p
            .map(|p| p.pid.as_str())
            .filter(|s| !s.is_empty())
            .or_else(|| snap.map(|s| s.pid.as_str()).filter(|s| !s.is_empty()))
            .map(str::to_owned)
            .unwrap_or_else(|| format!("pid_{}", comp.uid));
        let utid = live_p
            .map(|p| normalize_protagonist_utid(p.utid, p.uid))
            .or_else(|| snap.map(|s| normalize_protagonist_utid(s.utid, s.uid)))
            .unwrap_or_else(|| comp.protagonist_utid());
        let uname = live_p.map_or(comp.uname.as_str(), |p| p.uname.as_str());
        let level = live_p.map_or(comp.level, |p| p.level);
        let fight_force =
            live_p.map_or(comp.fight_force, |p| comp.fight_force.max(p.fight_force()));
        let dress_id = live_p
            .map(|p| p.dress_id)
            .or_else(|| snap.map(|s| s.dress_id))
            .unwrap_or(0);
        let avatar_id = live_p
            .map(|p| p.avatar_id)
            .or_else(|| snap.map(|s| s.avatar_id))
            .unwrap_or(0);
        let title_id = live_p
            .map(|p| p.title_id)
            .or_else(|| snap.map(|s| s.title_id))
            .unwrap_or(0);
        DtoValue::map([
            ("rank", DtoValue::from(rank)),
            ("server_id", DtoValue::from(server_num)),
            ("uid", DtoValue::from(comp.uid)),
            ("pid", DtoValue::from(pid_str)),
            ("utid", DtoValue::from(utid)),
            ("uname", DtoValue::from(uname)),
            ("level", DtoValue::from(level)),
            ("fight_force", DtoValue::from(fight_force)),
            ("dress_id", DtoValue::from(dress_id)),
            ("avatar_id", DtoValue::from(avatar_id)),
            ("quality", DtoValue::from(5u32)),
            ("title_id", DtoValue::from(title_id)),
            ("guild_name", DtoValue::from("")),
        ])
    }

    fn swap_ladder_slots(&mut self, pos_a: u32, pos_b: u32) -> bool {
        if pos_a == pos_b {
            return false;
        }
        let Some(mut entry_a) = self.ladder.remove(&pos_a) else {
            return false;
        };
        let Some(mut entry_b) = self.ladder.remove(&pos_b) else {
            self.ladder.insert(pos_a, entry_a);
            return false;
        };
        entry_a.position = pos_b;
        entry_b.position = pos_a;
        self.uid_to_pos.insert(entry_a.uid, pos_b);
        self.uid_to_pos.insert(entry_b.uid, pos_a);
        self.ladder.insert(pos_b, entry_a);
        self.ladder.insert(pos_a, entry_b);
        true
    }

    /// Re-orders existing `1..=3` Lôi Chủ podium holders by `(defend_num DESC, fight_force DESC,
    /// non-NPC first, uid ASC)` without changing who is on the podium.
    fn sort_tm_podium_slots(&mut self) {
        let mut podium: Vec<ArenaCompetitor> = (1..=3)
            .filter_map(|slot| self.ladder.remove(&slot))
            .collect();
        if podium.is_empty() {
            return;
        }
        podium.sort_by(|a, b| {
            let da = if a.is_npc {
                0
            } else {
                self.tm_defend_num.get(&a.uid).copied().unwrap_or(0)
            };
            let db = if b.is_npc {
                0
            } else {
                self.tm_defend_num.get(&b.uid).copied().unwrap_or(0)
            };
            db.cmp(&da)
                .then_with(|| b.fight_force.cmp(&a.fight_force))
                .then_with(|| a.is_npc.cmp(&b.is_npc))
                .then_with(|| a.uid.cmp(&b.uid))
        });
        for (idx, mut comp) in podium.into_iter().enumerate() {
            let slot = (idx + 1) as u32;
            comp.position = slot;
            self.uid_to_pos.insert(comp.uid, slot);
            self.ladder.insert(slot, comp);
        }
    }

    /// Auto-promotes a real player onto the Top-3 Lôi Chủ podium (`1..=3`) per official
    /// `common.db:introduction:137` rule #3 when they beat an NPC holding a podium slot
    /// (by `tm_defend_num > 0` or higher fight force), healing legacy `pos > 3` saves without
    /// evicting other real players.
    pub(super) fn ensure_tm_podium_for_player(&mut self, uid: u64) {
        let Some(&my_pos) = self.uid_to_pos.get(&uid) else {
            return;
        };
        let Some((my_fc, is_npc)) = self.ladder.get(&my_pos).map(|c| (c.fight_force, c.is_npc))
        else {
            return;
        };
        if is_npc {
            return;
        }
        let my_defend = self.tm_defend_num.get(&uid).copied().unwrap_or(0);
        if my_pos > 3 {
            let npc_slot = [3u32, 2, 1].into_iter().find(|&slot| {
                self.ladder
                    .get(&slot)
                    .is_some_and(|c| c.is_npc && (my_defend > 0 || my_fc > c.fight_force))
            });
            if let Some(slot) = npc_slot {
                self.swap_ladder_slots(my_pos, slot);
                self.sort_tm_podium_slots();
            }
        } else {
            self.sort_tm_podium_slots();
        }
    }

    /// Promotes the winner of `tm_challenge_winner` onto the defeated defender's `1..=3` Lôi Chủ
    /// throne (or the lowest NPC slot in `1..=3`) and emits `re.timeMachineArena.newWinner`.
    pub(super) fn promote_tm_winner_on_podium(
        &mut self,
        winner_uid: u64,
        defender_uid: u64,
        server_num: u32,
        now_ts: u64,
        all_players: &BTreeMap<u64, PlayerState>,
        pushes: &mut Vec<PushPacket>,
    ) {
        let Some(&my_pos) = self.uid_to_pos.get(&winner_uid) else {
            return;
        };
        let def_pos = self.uid_to_pos.get(&defender_uid).copied();
        let target_slot = if let Some(dp) = def_pos.filter(|&p| (1..=3).contains(&p)) {
            dp
        } else if my_pos > 3 {
            [3u32, 2, 1]
                .into_iter()
                .find(|&slot| self.ladder.get(&slot).is_some_and(|c| c.is_npc))
                .unwrap_or(3)
        } else {
            my_pos
        };
        let final_slot = if my_pos > target_slot {
            if self.swap_ladder_slots(my_pos, target_slot) {
                if my_pos <= 3 {
                    if let Some(displaced) = self.ladder.get(&my_pos) {
                        let dto = self.build_tm_competitor_dto(
                            displaced,
                            my_pos,
                            server_num,
                            Some(all_players),
                        );
                        pushes.push(PushPacket::new(push::TM_ARENA_NEW_WINNER, dto, now_ts));
                    }
                }
                target_slot
            } else {
                my_pos
            }
        } else {
            my_pos
        };
        if (1..=3).contains(&final_slot) {
            if let Some(winner) = self.ladder.get(&final_slot) {
                let dto =
                    self.build_tm_competitor_dto(winner, final_slot, server_num, Some(all_players));
                pushes.push(PushPacket::new(push::TM_ARENA_NEW_WINNER, dto, now_ts));
            }
        }
    }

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
        let fc = player.fight_force();
        let _ = self.ensure_registered_with_fc(player, fc);
        self.record_tm_peak_fc(player.uid, fc);
        let team_type = self.tm_stage_of(player.uid);
        let rank = self.tm_defend_rank_of(player.uid);
        let rewards = tm_rank_rewards_for(team_type, rank);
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

#[cfg(test)]
mod tests {
    use super::*;
    use crate::battle_copy::CopyCampaignEngine;

    fn make_tm_player(uid: u64, pid: &str, uname: &str, dress_id: u32) -> PlayerState {
        let mut p = PlayerState::new(uid, uname, 1);
        p.is_tm = true;
        p.pid = pid.to_string();
        p.server_id = "2900161".to_string();
        p.level = 200;
        p.dress_id = dress_id;
        p
    }

    #[test]
    fn tm_stage_for_fc_boundaries_and_monotonic_peak() {
        assert_eq!(tm_stage_for_fc(0), 1);
        assert_eq!(tm_stage_for_fc(1_999_999), 1);
        assert_eq!(tm_stage_for_fc(2_000_000), 2);
        assert_eq!(tm_stage_for_fc(3_739_049), 2);
        assert_eq!(tm_stage_for_fc(4_999_999), 2);
        assert_eq!(tm_stage_for_fc(5_000_000), 3);
        assert_eq!(tm_stage_for_fc(99_000_000), 3);

        let mut arena = ArenaEngine::new();
        arena.record_tm_peak_fc(50_001, 5_500_000);
        assert_eq!(arena.tm_stage_of(50_001), 3);
        // Dropping current FC never downgrades historical peak stage
        arena.record_tm_peak_fc(50_001, 1_000_000);
        assert_eq!(arena.tm_stage_of(50_001), 3);
    }

    #[test]
    fn legacy_save_pos16_defend2_heals_to_top1_podium_and_hang_nhe() {
        let mut arena = ArenaEngine::new();
        let legacy = DtoValue::map([
            ("pos", DtoValue::from(16u32)),
            ("tm_atk", DtoValue::from(2u32)),
            ("tm_defend", DtoValue::from(2u32)),
            (
                "comp",
                DtoValue::map([
                    ("uname", DtoValue::from("LữBốVN20")),
                    ("level", DtoValue::from(200u32)),
                    ("fight_force", DtoValue::from(3_739_049u64)),
                    ("utid", DtoValue::from(1u32)),
                    ("lead_htid", DtoValue::from(1u32)),
                ]),
            ),
        ]);
        arena.import_player_state(50_001, &legacy);

        let player = make_tm_player(50_001, "real_pid_50001", "LữBốVN20", 42);
        let now_ts = 1_797_500_000;
        let info = arena.tm_get_info_with_time(&player, now_ts);
        assert_eq!(info.get("curStage").and_then(DtoValue::as_u32), Some(2));

        let top_info = info
            .get("topInfo")
            .and_then(DtoValue::as_array)
            .expect("topInfo array");
        assert_eq!(top_info.len(), 3);
        assert_eq!(
            top_info[0].get("uid").and_then(DtoValue::as_u64),
            Some(50_001)
        );
        assert_eq!(
            top_info[0].get("pid").and_then(DtoValue::as_str),
            Some("real_pid_50001")
        );
        assert_eq!(
            top_info[0].get("dress_id").and_then(DtoValue::as_u32),
            Some(42)
        );
        assert_eq!(top_info[0].get("rank").and_then(DtoValue::as_u32), Some(1));

        let rank_hist = info
            .get("rankInfo")
            .and_then(DtoValue::as_array)
            .expect("rankInfo");
        assert_eq!(rank_hist.len(), 1);
        assert_eq!(
            rank_hist[0].get("rank").and_then(DtoValue::as_u32),
            Some(1),
            "rankInfo must report Top 1, not legacy pos 16"
        );
        assert_eq!(
            rank_hist[0].get("teamType").and_then(DtoValue::as_u32),
            Some(2)
        );

        let mut all_players = BTreeMap::new();
        all_players.insert(50_001, player.clone());
        let defend = arena.tm_get_defend_rank(&player, &all_players);
        let self_row = defend.get("self").expect("self row");
        assert_eq!(self_row.get("rank").and_then(DtoValue::as_u32), Some(1));
        assert_eq!(self_row.get("teamType").and_then(DtoValue::as_u32), Some(2));
    }

    #[test]
    fn tm_challenge_winner_promotes_winner_to_podium_and_pushes_new_winner() {
        let mut arena = ArenaEngine::new();
        let mut copy = CopyCampaignEngine::new();
        let mut winner = make_tm_player(50_002, "pid_winner_50002", "ChienThan", 50);
        // Strong enough hero to guarantee a win over ArenaGuard_1
        for hero in winner.roster.heroes.values_mut() {
            hero.level = 200;
            hero.atk = 500_000;
            hero.max_hp = 5_000_000;
            hero.cur_hp = 5_000_000;
            hero.pdef = 100_000;
            hero.mdef = 100_000;
        }
        let all_players = BTreeMap::new();
        let now_ts = 1_797_500_100;
        let (res, pushes) = arena
            .tm_challenge_winner(&mut winner, "pid_1", &all_players, &mut copy, now_ts)
            .expect("challenge winner ok");
        assert_eq!(res.get("isWin").and_then(DtoValue::as_bool), Some(true));
        assert_eq!(arena.uid_to_pos.get(&50_002).copied(), Some(1));
        let new_winner_push = pushes
            .iter()
            .find(|p| p.callback_name == push::TM_ARENA_NEW_WINNER)
            .expect("must emit re.timeMachineArena.newWinner push");
        assert_eq!(
            new_winner_push.ret.get("uid").and_then(DtoValue::as_u64),
            Some(50_002)
        );
        assert_eq!(
            new_winner_push.ret.get("pid").and_then(DtoValue::as_str),
            Some("pid_winner_50002")
        );
        assert_eq!(
            new_winner_push.ret.get("rank").and_then(DtoValue::as_u32),
            Some(1)
        );
    }

    #[test]
    fn tm_rec_rank_reward_pays_exact_tier2_and_tier3_top1_bundles() {
        let now_ts = 1_797_500_000;
        let day = prev_utc7_midnight_ts(now_ts);

        // Tier 2 (Hạng Nhẹ) Top 1: 10015x15000, 28929x1, 20413x3, TmTreasureCoin 1500
        let mut arena2 = ArenaEngine::new();
        let mut p2 = make_tm_player(60_001, "pid_t2", "HangNheTop1", 10);
        arena2.record_tm_peak_fc(60_001, 3_739_049);
        arena2.tm_defend_num.insert(60_001, 3);
        let (ret2, _) = arena2
            .tm_rec_rank_reward(&mut p2, day, now_ts)
            .expect("tier 2 reward ok");
        assert_eq!(ret2.as_str(), Some("ok"));
        assert_eq!(p2.bag.count_by_tid(10_015), 15_000);
        assert_eq!(p2.bag.count_by_tid(28_929), 1);
        assert_eq!(p2.bag.count_by_tid(20_413), 3);
        assert_eq!(p2.tm_treasure_shop_coin, 1_500);

        // Tier 3 (Hạng Nặng) Top 1: 10015x20000, 20137x1, 20413x3, TmTreasureCoin 2000
        let mut arena3 = ArenaEngine::new();
        let mut p3 = make_tm_player(60_002, "pid_t3", "HangNangTop1", 10);
        arena3.record_tm_peak_fc(60_002, 6_000_000);
        arena3.tm_defend_num.insert(60_002, 5);
        let (ret3, _) = arena3
            .tm_rec_rank_reward(&mut p3, day, now_ts)
            .expect("tier 3 reward ok");
        assert_eq!(ret3.as_str(), Some("ok"));
        assert_eq!(p3.bag.count_by_tid(10_015), 20_000);
        assert_eq!(p3.bag.count_by_tid(20_137), 1);
        assert_eq!(p3.bag.count_by_tid(20_413), 3);
        assert_eq!(p3.tm_treasure_shop_coin, 2_000);
    }
}
