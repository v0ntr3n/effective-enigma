//! Wave 2 extracted welfare/achievement validation & authentic reward helpers
//! (keeps `battle_copy/welfare.rs` strictly under its Gate 1 byte ceiling).

use std::collections::BTreeMap;

use crate::festival_rewards::lookup_daily_task_exp_per_level as task_exp_lv;
use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::PlayerState;
use crate::protocol::{DtoValue, PushPacket};

use super::authentic_triples_to_rewards;
use super::welfare::{daily_task_entry_dto, AchievementEngine, DailyTaskEngine};

const ALLOWED_ACTIVE_BOX_SCORES: &[u32] = &[20, 30, 40, 60, 80, 90, 100, 120, 150, 185];
const RECEIVE_ALL_BOX_SCORES: [u32; 5] = [30, 60, 90, 120, 185];

impl DailyTaskEngine {
    pub(super) fn receive_active_point_checked(
        &mut self,
        player: &mut PlayerState,
        score_threshold: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_day(player.uid, now_ts);
        if !ALLOWED_ACTIVE_BOX_SCORES.contains(&score_threshold) {
            return Err("invalid_active_box");
        }
        if self.active_points.get(&player.uid).copied().unwrap_or(0) < score_threshold {
            return Err("active_point_not_enough");
        }
        if self
            .claimed_score_boxes
            .get(&player.uid)
            .is_some_and(|s| s.contains(&score_threshold))
        {
            return Err("box_already_claimed");
        }
        let pushes = grant_rewards_to_player(
            player,
            &[
                RewardEntry::Gold(50),
                RewardEntry::Item { tid: 22102, qty: 1 },
            ],
            now_ts,
        )?;
        self.claimed_score_boxes
            .entry(player.uid)
            .or_default()
            .insert(score_threshold);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub(super) fn receive_all_task_authentic(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_day(player.uid, now_ts);
        self.ensure_seeded(player.uid);
        let (mut added_score, mut total_exp) = (0u32, 0u64);
        let mut rewards = Vec::new();
        let lv = u64::from(player.level.max(1));
        if let Some(task_map) = self.tasks.get(&player.uid) {
            for (&tid, prog) in task_map {
                if prog.status < 2 && prog.num >= prog.target {
                    added_score += prog.score.max(5);
                    total_exp += task_exp_lv(tid) * lv;
                    let db_rw = gserver_data::authentic_mode("daily_task", tid)
                        .map(|r| authentic_triples_to_rewards(&r.rewards))
                        .unwrap_or_default();
                    if db_rw.is_empty() {
                        rewards.push(RewardEntry::Gold(20));
                        rewards.push(RewardEntry::Copper(20_000));
                    } else {
                        rewards.extend(db_rw);
                    }
                }
            }
        }
        let total_pts = self.active_points.get(&player.uid).copied().unwrap_or(0) + added_score;
        let existing_boxes = self.claimed_score_boxes.get(&player.uid);
        let claimed_boxes = RECEIVE_ALL_BOX_SCORES
            .into_iter()
            .filter(|&s| total_pts >= s && !existing_boxes.is_some_and(|b| b.contains(&s)))
            .count() as u32;
        if claimed_boxes > 0 {
            rewards.push(RewardEntry::Gold(i64::from(claimed_boxes) * 50));
            rewards.push(RewardEntry::Item {
                tid: 22102,
                qty: claimed_boxes,
            });
        }
        if total_exp > 0 {
            rewards.push(RewardEntry::Exp(total_exp));
        }
        let mut pushes = if !rewards.is_empty() {
            grant_rewards_to_player(player, &rewards, now_ts)?
        } else {
            Vec::new()
        };
        let mut updated_map = BTreeMap::new();
        if let Some(task_map) = self.tasks.get_mut(&player.uid) {
            for (&tid, prog) in task_map.iter_mut() {
                if prog.status < 2 && prog.num >= prog.target {
                    prog.status = 2;
                    updated_map.insert(tid.to_string(), daily_task_entry_dto(prog));
                }
            }
        }
        if !updated_map.is_empty() {
            pushes.push(PushPacket {
                callback_name: "dailytask.updateTask".to_owned(),
                ret: DtoValue::Map(updated_map),
                time: now_ts,
            });
        }
        self.active_points.insert(player.uid, total_pts);
        let boxes_mut = self.claimed_score_boxes.entry(player.uid).or_default();
        for s in RECEIVE_ALL_BOX_SCORES {
            if total_pts >= s {
                boxes_mut.insert(s);
            }
        }
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("point", DtoValue::from(total_pts)),
                ("active_point", DtoValue::from(total_pts)),
                ("super_checkin_score", DtoValue::from(total_pts)),
            ]),
            pushes,
        ))
    }
}

impl AchievementEngine {
    pub(super) fn receive_achievement_point_prize_checked(
        &mut self,
        player: &mut PlayerState,
        box_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if box_id == 0 {
            return Err("invalid_box_id");
        }
        if self
            .claimed_boxes
            .get(&player.uid)
            .is_some_and(|s| s.contains(&box_id))
        {
            return Err("box_already_claimed");
        }
        let mode = gserver_data::authentic_mode("achievement_point", box_id);
        let req_points = mode
            .and_then(|r| r.extra.parse::<u32>().ok())
            .filter(|&v| v > 0)
            .unwrap_or_else(|| box_id.saturating_mul(10).min(1000));
        let cur_points = self.points.get(&player.uid).copied().unwrap_or(0);
        if cur_points < req_points {
            return Err("achievement_points_not_enough");
        }
        let mut box_rewards = mode
            .map(|r| authentic_triples_to_rewards(&r.rewards))
            .unwrap_or_default();
        if box_rewards.is_empty() {
            box_rewards = vec![
                RewardEntry::Gold(150),
                RewardEntry::Item { tid: 16012, qty: 2 },
            ];
        }
        let pushes = grant_rewards_to_player(player, &box_rewards, now_ts)?;
        self.claimed_boxes
            .entry(player.uid)
            .or_default()
            .insert(box_id);
        Ok((DtoValue::from("ok"), pushes))
    }
}
