#[allow(unused_imports)]
use std::collections::{BTreeMap, BTreeSet};

#[allow(unused_imports)]
use crate::mail::{grant_rewards_to_player, RewardEntry};
#[allow(unused_imports)]
use crate::player::{BagCategory, BagDelta, BagState, HeroInstance, PlayerState};
#[allow(unused_imports)]
use crate::protocol::{decode_amf3, encode_amf3, push, DtoValue, PushPacket};
#[allow(unused_imports)]
use super::*;

// ============================================================================
// Section 4.4 & 4.5: Sign-In, Super Check-In, Online, Daily Quests, Achievements & EatChicken
// ============================================================================

/// Daily Sign-In (`sign.*`, `superCheckin.*`) and Online Timed Rewards (`online.*`, `openOnline.*`).
#[derive(Debug, Clone, Default)]
pub struct SignAndOnlineService {
    pub(super) sign_days: BTreeMap<u64, u32>,
    pub(super) last_sign_day_bucket: BTreeMap<u64, u64>,
    pub(super) last_sign_timestamps: BTreeMap<u64, u64>,
    pub(super) last_sign_vip_claimed: BTreeMap<u64, bool>,
    pub(super) acc_sign_claimed: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) recharge_sign_claimed: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) super_checkin_days: BTreeMap<u64, BTreeMap<u32, u32>>,
    pub(super) super_checkin_acc: BTreeMap<u64, u32>,
    pub(super) claimed_online_tiers: BTreeMap<u64, BTreeSet<u32>>,
}

impl SignAndOnlineService {
    /// Exact tiers from decrypted `online.db` (`activity_open_online` rows `1..=5`).
    pub fn online_tier_spec(tier_id: u32) -> Option<(u64, RewardEntry)> {
        match tier_id {
            1 => Some((300, RewardEntry::Item { tid: 17002, qty: 5 })),
            2 => Some((600, RewardEntry::Copper(150_000))),
            3 => Some((600, RewardEntry::Item { tid: 17002, qty: 5 })),
            4 => Some((900, RewardEntry::Item { tid: 22202, qty: 2 })),
            5 => Some((1200, RewardEntry::Item { tid: 22102, qty: 2 })),
            _ => None,
        }
    }

    /// Returns `sign.getInfo` / `tmSign.getInfo` fixing all 4 Sign-In bugs (`Section 4.4`):
    /// includes `level_sign = 0`, `last_sign_vip_multi`, `month_sign_num`, `va_sign`, and real `last_sign_time`!
    pub fn get_sign_info(&self, uid: u64, now_ts: u64) -> DtoValue {
        self.get_sign_info_with_recharge(uid, 0, now_ts)
    }

    pub fn get_sign_info_with_recharge(
        &self,
        uid: u64,
        recharge_nb: u64,
        now_ts: u64,
    ) -> DtoValue {
        let day_bucket = now_ts / 86_400;
        let signed_today = self.last_sign_day_bucket.get(&uid).copied() == Some(day_bucket);
        let sign_num = self.sign_days.get(&uid).copied().unwrap_or(0);
        let last_sign_ts = self.last_sign_timestamps.get(&uid).copied().unwrap_or(0);
        let vip_claimed = self.last_sign_vip_claimed.get(&uid).copied().unwrap_or(false);
        let vip_multi_int = if vip_claimed { 1u32 } else { 0u32 };

        let va_sign: Vec<DtoValue> = (1..=sign_num).map(DtoValue::from).collect();
        let mut va_recharge_sign = BTreeMap::new();
        for tier in [8u32, 40, 100] {
            if recharge_nb >= u64::from(tier) {
                va_recharge_sign.insert(tier.to_string(), DtoValue::from(false));
            }
        }
        if let Some(claimed) = self.recharge_sign_claimed.get(&uid) {
            for &tier in claimed {
                va_recharge_sign.insert(tier.to_string(), DtoValue::from(true));
            }
        }

        DtoValue::map([
            ("uid", DtoValue::from(uid)),
            ("sign_num", DtoValue::from(sign_num)),
            ("month_sign_num", DtoValue::from(sign_num)),
            ("signed_today", DtoValue::from(signed_today)),
            ("level_sign", DtoValue::from(0u32)),
            ("level_recharge", DtoValue::from(1u32)),
            ("last_sign_vip_multi", DtoValue::from(vip_multi_int)),
            ("vip_multi", DtoValue::from(vip_multi_int)),
            ("rechargeRmb", DtoValue::from(0u32)),
            ("today_gold_all", DtoValue::from(0u32)),
            ("va_sign", DtoValue::Array(va_sign)),
            ("va_recharge_sign", DtoValue::Map(va_recharge_sign)),
            ("recharge_sign_num", DtoValue::from(0u32)),
            ("sign_time", DtoValue::from(last_sign_ts)),
            ("last_sign_time", DtoValue::from(last_sign_ts)),
            ("last_recharge_sign_time", DtoValue::from(0u64)),
            ("vip_sign_time", DtoValue::from(0u64)),
        ])
    }

    /// Signs in today (`sign.signToday` / `sign.gainNormalSignReward`), emitting `vip_multi = false`
    /// so `SignInProxy.lua` & `ActivitySignInProxy.lua` (`if b.vip_multi == false`) never double-render normal rewards!
    pub fn sign_today(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let day_bucket = now_ts / 86_400;
        if self.last_sign_day_bucket.get(&player.uid).copied() == Some(day_bucket) {
            return Err("already_signed_today");
        }
        let cur_day = self.sign_days.get(&player.uid).copied().unwrap_or(0) + 1;
        let rewards = [
            RewardEntry::Gold(50 + i64::from(cur_day) * 10),
            RewardEntry::Copper(50_000),
        ];
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.sign_days.insert(player.uid, cur_day);
        self.last_sign_day_bucket.insert(player.uid, day_bucket);
        self.last_sign_timestamps.insert(player.uid, now_ts);
        self.last_sign_vip_claimed.insert(player.uid, false);
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("sign_num", DtoValue::from(cur_day)),
                ("month_sign_num", DtoValue::from(cur_day)),
                ("last_sign_time", DtoValue::from(now_ts)),
                ("vip_multi", DtoValue::from(false)),
            ]),
            pushes,
        ))
    }

    pub fn gain_normal_sign_reward(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.sign_today(player, now_ts)
    }

    /// Claims cumulative sign-in milestone reward (`sign.gainAccSignReward`).
    pub fn gain_acc_sign_reward(
        &mut self,
        player: &mut PlayerState,
        req_days: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let cur_days = self.sign_days.get(&player.uid).copied().unwrap_or(0);
        if req_days == 0 || cur_days < req_days {
            return Err("sign_days_not_enough");
        }
        if self
            .acc_sign_claimed
            .get(&player.uid)
            .is_some_and(|set| set.contains(&req_days))
        {
            return Err("acc_reward_already_claimed");
        }
        let pushes = grant_rewards_to_player(
            player,
            &[
                RewardEntry::Gold(100),
                RewardEntry::Item { tid: 16012, qty: 1 },
            ],
            now_ts,
        )?;
        self.acc_sign_claimed
            .entry(player.uid)
            .or_default()
            .insert(req_days);
        Ok((DtoValue::map([("ret", DtoValue::from("ok"))]), pushes))
    }

    /// Claims VIP double bonus after signing today (`sign.gainVipSignReward`).
    pub fn gain_vip_sign_reward(
        &mut self,
        player: &mut PlayerState,
        req_vip: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let day_bucket = now_ts / 86_400;
        if self.last_sign_day_bucket.get(&player.uid).copied() != Some(day_bucket) {
            return Err("not_signed_today");
        }
        if player.vip < req_vip.max(1) {
            return Err("vip_not_enough");
        }
        if self
            .last_sign_vip_claimed
            .get(&player.uid)
            .copied()
            .unwrap_or(false)
        {
            return Err("vip_bonus_already_claimed");
        }
        let cur_day = self.sign_days.get(&player.uid).copied().unwrap_or(1);
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Gold(50 + i64::from(cur_day) * 10)],
            now_ts,
        )?;
        self.last_sign_vip_claimed.insert(player.uid, true);
        Ok((DtoValue::map([("ret", DtoValue::from("ok"))]), pushes))
    }

    /// Claims luxury recharge sign-in reward (`sign.gainRechargeSignReward`).
    pub fn gain_recharge_sign_reward(
        &mut self,
        player: &mut PlayerState,
        charge_tier: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if charge_tier == 0 {
            return Err("invalid_charge_tier");
        }
        if self
            .recharge_sign_claimed
            .get(&player.uid)
            .is_some_and(|set| set.contains(&charge_tier))
        {
            return Err("already_claimed");
        }
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Gold(100), RewardEntry::Item { tid: 22102, qty: 2 }],
            now_ts,
        )?;
        self.recharge_sign_claimed
            .entry(player.uid)
            .or_default()
            .insert(charge_tier);
        Ok((DtoValue::map([("ret", DtoValue::from("ok"))]), pushes))
    }

    // --- Super Check-In (`superCheckin.*`, `SuperCheckInData.lua` & `SuperCheckInProxy.lua`) ---

    pub fn get_super_checkin_info(&self, uid: u64, now_ts: u64) -> DtoValue {
        let cur_day = (((now_ts / 86_400) % 30) + 1) as u32;
        let acc_num = self.super_checkin_acc.get(&uid).copied().unwrap_or(0);
        let mut va_sign = BTreeMap::new();
        if let Some(days) = self.super_checkin_days.get(&uid) {
            for (&d, &state) in days {
                va_sign.insert(d.to_string(), DtoValue::from(state));
            }
        }
        DtoValue::map([
            ("cur_day", DtoValue::from(cur_day)),
            ("acc_num", DtoValue::from(acc_num)),
            ("va_sign", DtoValue::Map(va_sign)),
            ("va_reward", DtoValue::Array(Vec::new())),
        ])
    }

    pub fn super_checkin_sign(
        &mut self,
        player: &mut PlayerState,
        day: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(1..=30).contains(&day) {
            return Err("invalid_day");
        }
        let cur_day = (((now_ts / 86_400) % 30) + 1) as u32;
        if self
            .super_checkin_days
            .get(&player.uid)
            .is_some_and(|days| days.contains_key(&day))
        {
            return Err("already_checked_in");
        }
        let mut staged_player = player.clone();
        let mut pushes = Vec::new();
        let state = if day < cur_day {
            if staged_player.gold < 20 {
                return Err("not_enough_gold");
            }
            staged_player.gold -= 20;
            pushes.push(PlayerState::build_user_update_push(
                [("gold", DtoValue::from(staged_player.gold))],
                now_ts,
            ));
            2u32 // complement sign
        } else {
            1u32 // normal sign
        };
        pushes.extend(grant_rewards_to_player(
            &mut staged_player,
            &[RewardEntry::Gold(50), RewardEntry::Copper(30_000)],
            now_ts,
        )?);
        *player = staged_player;
        self.super_checkin_days
            .entry(player.uid)
            .or_default()
            .insert(day, state);
        Ok((DtoValue::map([("ret", DtoValue::from("ok"))]), pushes))
    }

    pub fn super_checkin_fetch_reward(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Gold(150), RewardEntry::Item { tid: 16012, qty: 1 }],
            now_ts,
        )?;
        let acc = self.super_checkin_acc.entry(player.uid).or_insert(0);
        *acc += 1;
        Ok((DtoValue::map([("ret", DtoValue::from("ok"))]), pushes))
    }

    // --- Online Rewards (`online.*` & `openOnline.*`, `ActOnlineData.lua` & `OnlineOpenProxy.lua`) ---

    /// Returns `{ step, begin_time, va_fetched = [], online_time, received = [], count_down }`
    /// so `#self.va_fetched` in `ActOnlineData.lua:69` NEVER throws a nil-length crash!
    pub fn get_online_info(&self, player: &PlayerState) -> DtoValue {
        let claimed_set = self.claimed_online_tiers.get(&player.uid);
        let claimed: Vec<DtoValue> = claimed_set
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        let step = claimed.len() as u32;
        let next_tier_secs = Self::online_tier_spec(step + 1).map_or(0, |(secs, _)| secs);
        let count_down = next_tier_secs.saturating_sub(player.online_accum_secs);

        DtoValue::map([
            ("step", DtoValue::from(step)),
            ("begin_time", DtoValue::from(player.execution_time)),
            ("last_login_time", DtoValue::from(player.execution_time)),
            ("total_online_time", DtoValue::from(player.online_accum_secs)),
            ("accum_online_secs", DtoValue::from(player.online_accum_secs)),
            ("online_time", DtoValue::from(player.online_accum_secs)),
            ("count_down", DtoValue::from(count_down)),
            ("va_fetched", DtoValue::Array(claimed.clone())),
            ("claimed_ids", DtoValue::Array(claimed.clone())),
            ("received", DtoValue::Array(claimed)),
        ])
    }

    pub fn fetch_online_reward(
        &mut self,
        player: &mut PlayerState,
        tier_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let (req_secs, entry) = Self::online_tier_spec(tier_id).ok_or("invalid_online_tier")?;
        if player.online_accum_secs < req_secs {
            return Err("online_time_not_enough");
        }
        if self
            .claimed_online_tiers
            .get(&player.uid)
            .is_some_and(|claimed| claimed.contains(&tier_id))
        {
            return Err("online_tier_already_claimed");
        }
        let pushes = grant_rewards_to_player(player, &[entry], now_ts)?;
        self.claimed_online_tiers
            .entry(player.uid)
            .or_default()
            .insert(tier_id);
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("id", DtoValue::from(tier_id)),
            ]),
            pushes,
        ))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let sign_days = self.sign_days.get(&uid).copied().unwrap_or(0);
        let day_bucket = self.last_sign_day_bucket.get(&uid).copied().unwrap_or(0);
        let last_ts = self.last_sign_timestamps.get(&uid).copied().unwrap_or(0);
        let vip_claimed = self.last_sign_vip_claimed.get(&uid).copied().unwrap_or(false);
        let acc_sign: Vec<DtoValue> = self
            .acc_sign_claimed
            .get(&uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        let rec_sign: Vec<DtoValue> = self
            .recharge_sign_claimed
            .get(&uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        let super_days: BTreeMap<String, DtoValue> = self
            .super_checkin_days
            .get(&uid)
            .map(|m| {
                m.iter()
                    .map(|(&k, &v)| (k.to_string(), DtoValue::from(v)))
                    .collect()
            })
            .unwrap_or_default();
        let super_acc = self.super_checkin_acc.get(&uid).copied().unwrap_or(0);
        let online_tiers: Vec<DtoValue> = self
            .claimed_online_tiers
            .get(&uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();

        if sign_days == 0
            && day_bucket == 0
            && last_ts == 0
            && !vip_claimed
            && acc_sign.is_empty()
            && rec_sign.is_empty()
            && super_days.is_empty()
            && super_acc == 0
            && online_tiers.is_empty()
        {
            return None;
        }

        Some(DtoValue::map([
            ("sign_days", DtoValue::from(sign_days)),
            ("day_bucket", DtoValue::from(day_bucket)),
            ("last_ts", DtoValue::from(last_ts)),
            ("vip_claimed", DtoValue::Bool(vip_claimed)),
            ("acc_sign", DtoValue::Array(acc_sign)),
            ("rec_sign", DtoValue::Array(rec_sign)),
            ("super_days", DtoValue::Map(super_days)),
            ("super_acc", DtoValue::from(super_acc)),
            ("online_tiers", DtoValue::Array(online_tiers)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else {
            return;
        };
        if let Some(v) = m.get("sign_days").and_then(DtoValue::as_u32) {
            if v > 0 {
                self.sign_days.insert(uid, v);
            }
        }
        if let Some(v) = m.get("day_bucket").and_then(DtoValue::as_u64) {
            if v > 0 {
                self.last_sign_day_bucket.insert(uid, v);
            }
        }
        if let Some(v) = m.get("last_ts").and_then(DtoValue::as_u64) {
            if v > 0 {
                self.last_sign_timestamps.insert(uid, v);
            }
        }
        if let Some(v) = m.get("vip_claimed").and_then(DtoValue::as_bool) {
            self.last_sign_vip_claimed.insert(uid, v);
        }
        if let Some(arr) = m.get("acc_sign").and_then(DtoValue::as_array) {
            let set: BTreeSet<u32> = arr.iter().filter_map(DtoValue::as_u32).collect();
            if !set.is_empty() {
                self.acc_sign_claimed.insert(uid, set);
            }
        }
        if let Some(arr) = m.get("rec_sign").and_then(DtoValue::as_array) {
            let set: BTreeSet<u32> = arr.iter().filter_map(DtoValue::as_u32).collect();
            if !set.is_empty() {
                self.recharge_sign_claimed.insert(uid, set);
            }
        }
        if let Some(sm) = m.get("super_days").and_then(DtoValue::as_map) {
            let mut map = BTreeMap::new();
            for (k, v) in sm {
                if let (Ok(day), Some(st)) = (k.parse::<u32>(), v.as_u32()) {
                    map.insert(day, st);
                }
            }
            if !map.is_empty() {
                self.super_checkin_days.insert(uid, map);
            }
        }
        if let Some(v) = m.get("super_acc").and_then(DtoValue::as_u32) {
            if v > 0 {
                self.super_checkin_acc.insert(uid, v);
            }
        }
        if let Some(arr) = m.get("online_tiers").and_then(DtoValue::as_array) {
            let set: BTreeSet<u32> = arr.iter().filter_map(DtoValue::as_u32).collect();
            if !set.is_empty() {
                self.claimed_online_tiers.insert(uid, set);
            }
        }
    }
}

#[derive(Debug, Clone, Default)]
pub struct DailyTaskProgress {
    /// `0` = in progress, `1` = claimable, `2` = completed/claimed (`TaskConsts`).
    pub status: u32,
    pub num: u32,
    pub target: u32,
    pub score: u32,
}

/// Daily Quests & Main Tasks Engine (`DayTaskData.lua`, `TaskData.lua`, `TaskProxy.lua`, `dailytask.*`, `task.*`).
#[derive(Debug, Clone, Default)]
pub struct DailyTaskEngine {
    pub(super) tasks: BTreeMap<u64, BTreeMap<u32, DailyTaskProgress>>,
    pub(super) active_points: BTreeMap<u64, u32>,
    pub(super) claimed_score_boxes: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) completed_main_tasks: BTreeMap<u64, BTreeSet<u32>>,
}

impl DailyTaskEngine {
    fn ensure_seeded(&mut self, uid: u64) {
        let map = self.tasks.entry(uid).or_default();
        if map.is_empty() {
            // Seed starter daily quests (`1`: Clear 1 Copy, `2`: Tavern Recruit 1, `3`: Arena 1)
            map.insert(
                1,
                DailyTaskProgress {
                    status: 1,
                    num: 1,
                    target: 1,
                    score: 20,
                },
            );
            map.insert(
                2,
                DailyTaskProgress {
                    status: 1,
                    num: 1,
                    target: 1,
                    score: 20,
                },
            );
            map.insert(
                3,
                DailyTaskProgress {
                    status: 0,
                    num: 0,
                    target: 1,
                    score: 20,
                },
            );
        }
    }

    pub fn record_progress(&mut self, uid: u64, task_id: u32, add_num: u32, target: u32) {
        self.ensure_seeded(uid);
        let entry = self
            .tasks
            .entry(uid)
            .or_default()
            .entry(task_id)
            .or_insert(DailyTaskProgress {
                status: 0,
                num: 0,
                target: target.max(1),
                score: 20,
            });
        if entry.status < 2 {
            entry.num = entry.num.saturating_add(add_num);
            if entry.num >= entry.target.max(1) {
                entry.status = 1;
            }
        }
    }

    /// Returns `dailytask.getInfo` / `tmDailytask.getInfo` matching `DayTaskData:parseData` (`DayTaskData.lua:95-125`).
    pub fn get_info(&mut self, player: &PlayerState) -> DtoValue {
        self.ensure_seeded(player.uid);
        let point = self.active_points.get(&player.uid).copied().unwrap_or(0);
        let mut dailytask_map = BTreeMap::new();
        let mut va_active_task = BTreeMap::new();
        for (&tid, prog) in &self.tasks[&player.uid] {
            dailytask_map.insert(
                tid.to_string(),
                DtoValue::map([
                    ("status", DtoValue::from(prog.status)),
                    ("num", DtoValue::from(prog.num)),
                ]),
            );
            va_active_task.insert(tid.to_string(), DtoValue::from(prog.num));
        }
        let mut va_receive_point = BTreeMap::new();
        let mut va_active_reward = Vec::new();
        if let Some(boxes) = self.claimed_score_boxes.get(&player.uid) {
            for &sc in boxes {
                va_receive_point.insert(sc.to_string(), DtoValue::from(1u32));
                va_active_reward.push(DtoValue::from(sc));
            }
        }
        DtoValue::map([
            ("point", DtoValue::from(point)),
            ("active_point", DtoValue::from(point)),
            ("super_checkin_score", DtoValue::from(point)),
            ("level", DtoValue::from(player.level.max(1))),
            ("va_receive_point", DtoValue::Map(va_receive_point)),
            (
                "va_active",
                DtoValue::map([
                    ("task", DtoValue::Map(va_active_task)),
                    ("reward", DtoValue::Array(va_active_reward)),
                ]),
            ),
            ("dailytask", DtoValue::Map(dailytask_map)),
        ])
    }

    /// Claims a completed daily quest (`dailytask.receiveTask` / `CS_DAYTASK_COMPLETE`, `args = [taskId]`).
    pub fn receive_task(
        &mut self,
        player: &mut PlayerState,
        task_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_seeded(player.uid);
        let gained_score = {
            let prog = self
                .tasks
                .get(&player.uid)
                .and_then(|m| m.get(&task_id))
                .ok_or("task_not_found")?;
            if prog.status == 2 {
                return Err("task_already_claimed");
            }
            if prog.num < prog.target {
                return Err("task_not_finished");
            }
            prog.score.max(20)
        };
        let mut task_rewards = gserver_data::authentic_mode("daily_task", task_id)
            .map(|r| authentic_triples_to_rewards(&r.rewards))
            .unwrap_or_default();
        if task_rewards.is_empty() {
            task_rewards = vec![RewardEntry::Gold(20), RewardEntry::Copper(20_000)];
        }
        let pushes = grant_rewards_to_player(player, &task_rewards, now_ts)?;
        if let Some(prog) = self
            .tasks
            .get_mut(&player.uid)
            .and_then(|m| m.get_mut(&task_id))
        {
            prog.status = 2;
        }
        let new_pts = {
            let p = self.active_points.entry(player.uid).or_insert(0);
            *p += gained_score;
            *p
        };
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("active_point", DtoValue::from(new_pts)),
            ]),
            pushes,
        ))
    }

    /// Claims an active-point chest (`dailytask.receiveActivePoint`, `args = [scoreThreshold]`).
    pub fn receive_active_point(
        &mut self,
        player: &mut PlayerState,
        score_threshold: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let cur_pts = self.active_points.get(&player.uid).copied().unwrap_or(0);
        if score_threshold == 0 || cur_pts < score_threshold {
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
            &[RewardEntry::Gold(50), RewardEntry::Item { tid: 22102, qty: 1 }],
            now_ts,
        )?;
        self.claimed_score_boxes
            .entry(player.uid)
            .or_default()
            .insert(score_threshold);
        Ok((DtoValue::from("ok"), pushes))
    }

    /// One-key claims all finished daily quests and eligible score boxes (`dailytask.receiveAllTask`).
    pub fn receive_all_task(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_seeded(player.uid);
        let mut staged_tasks = self.tasks.get(&player.uid).cloned().unwrap_or_default();
        let mut claimed_tasks = 0u32;
        let mut added_score = 0u32;
        for prog in staged_tasks.values_mut() {
            if prog.status < 2 && prog.num >= prog.target {
                prog.status = 2;
                claimed_tasks += 1;
                added_score += prog.score.max(20);
            }
        }
        let total_pts = self
            .active_points
            .get(&player.uid)
            .copied()
            .unwrap_or(0)
            + added_score;
        let mut claimed_boxes = 0u32;
        let mut staged_boxes = self
            .claimed_score_boxes
            .get(&player.uid)
            .cloned()
            .unwrap_or_default();
        for step in [20u32, 40, 60, 80, 100, 120] {
            if total_pts >= step && staged_boxes.insert(step) {
                claimed_boxes += 1;
            }
        }
        let total_gold = i64::from(claimed_tasks * 20 + claimed_boxes * 50);
        let pushes = if total_gold > 0 {
            grant_rewards_to_player(
                player,
                &[
                    RewardEntry::Gold(total_gold),
                    RewardEntry::Copper(i64::from(claimed_tasks) * 20_000),
                ],
                now_ts,
            )?
        } else {
            Vec::new()
        };
        self.tasks.insert(player.uid, staged_tasks);
        self.active_points.insert(player.uid, total_pts);
        self.claimed_score_boxes.insert(player.uid, staged_boxes);
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("active_point", DtoValue::from(total_pts)),
            ]),
            pushes,
        ))
    }

    /// Returns `task.getAllTask` / `tmTask.getAllTask` (`TaskData:parseData`).
    pub fn get_all_main_tasks(&self, uid: u64) -> DtoValue {
        let completed: Vec<DtoValue> = self
            .completed_main_tasks
            .get(&uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        let _ = completed;
        DtoValue::Map(BTreeMap::new())
    }

    pub fn complete_main_task(
        &mut self,
        player: &mut PlayerState,
        task_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if task_id == 0 {
            return Err("invalid_task_id");
        }
        if self
            .completed_main_tasks
            .get(&player.uid)
            .is_some_and(|s| s.contains(&task_id))
        {
            return Err("task_already_completed");
        }
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Gold(50), RewardEntry::Copper(25_000)],
            now_ts,
        )?;
        self.completed_main_tasks
            .entry(player.uid)
            .or_default()
            .insert(task_id);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let tasks_map: BTreeMap<String, DtoValue> = self
            .tasks
            .get(&uid)
            .map(|m| {
                m.iter()
                    .map(|(&tid, p)| {
                        (
                            tid.to_string(),
                            DtoValue::array([
                                DtoValue::from(p.status),
                                DtoValue::from(p.num),
                                DtoValue::from(p.target),
                                DtoValue::from(p.score),
                            ]),
                        )
                    })
                    .collect()
            })
            .unwrap_or_default();
        let active_pt = self.active_points.get(&uid).copied().unwrap_or(0);
        let boxes: Vec<DtoValue> = self
            .claimed_score_boxes
            .get(&uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        let main_tasks: Vec<DtoValue> = self
            .completed_main_tasks
            .get(&uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        if tasks_map.is_empty() && active_pt == 0 && boxes.is_empty() && main_tasks.is_empty() {
            return None;
        }
        Some(DtoValue::map([
            ("tasks", DtoValue::Map(tasks_map)),
            ("active_points", DtoValue::from(active_pt)),
            ("claimed_boxes", DtoValue::Array(boxes)),
            ("completed_main", DtoValue::Array(main_tasks)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else {
            return;
        };
        if let Some(tm) = m.get("tasks").and_then(DtoValue::as_map) {
            let mut map = BTreeMap::new();
            for (k, v) in tm {
                if let (Ok(tid), Some(arr)) = (k.parse::<u32>(), v.as_array()) {
                    if arr.len() >= 4 {
                        map.insert(
                            tid,
                            DailyTaskProgress {
                                status: arr[0].as_u32().unwrap_or(0),
                                num: arr[1].as_u32().unwrap_or(0),
                                target: arr[2].as_u32().unwrap_or(1),
                                score: arr[3].as_u32().unwrap_or(0),
                            },
                        );
                    }
                }
            }
            if !map.is_empty() {
                self.tasks.insert(uid, map);
            }
        }
        if let Some(v) = m.get("active_points").and_then(DtoValue::as_u32) {
            if v > 0 {
                self.active_points.insert(uid, v);
            }
        }
        if let Some(arr) = m.get("claimed_boxes").and_then(DtoValue::as_array) {
            let set: BTreeSet<u32> = arr.iter().filter_map(DtoValue::as_u32).collect();
            if !set.is_empty() {
                self.claimed_score_boxes.insert(uid, set);
            }
        }
        if let Some(arr) = m.get("completed_main").and_then(DtoValue::as_array) {
            let set: BTreeSet<u32> = arr.iter().filter_map(DtoValue::as_u32).collect();
            if !set.is_empty() {
                self.completed_main_tasks.insert(uid, set);
            }
        }
    }
}

/// Achievements Engine (`AchievementData.lua`, `AchievementProxy.lua`, `achievements.*` / `tmAchievements.*`).
#[derive(Debug, Clone, Default)]
pub struct AchievementEngine {
    /// `uid -> (achieve_id -> (progress, reward_send))`
    pub(super) progress: BTreeMap<u64, BTreeMap<u32, (u32, u32)>>,
    pub(super) points: BTreeMap<u64, u32>,
    pub(super) claimed_boxes: BTreeMap<u64, BTreeSet<u32>>,
}

impl AchievementEngine {
    pub fn record_achievement(&mut self, uid: u64, achieve_id: u32, progress_val: u32) {
        let entry = self
            .progress
            .entry(uid)
            .or_default()
            .entry(achieve_id)
            .or_insert((0, 0));
        entry.0 = entry.0.max(progress_val);
    }

    /// Returns `achievements.getShowAchievements` (`AchievementData:parseData`).
    pub fn get_show_achievements(&mut self, uid: u64) -> DtoValue {
        let map = self.progress.entry(uid).or_default();
        if map.is_empty() {
            // Seed with a valid achievement.db ID (100001); ID 1 does not exist in achievement.db.
            map.insert(100_001, (1, 0));
        }
        let achievements_arr: Vec<DtoValue> = map
            .iter()
            .map(|(&aid, &(data, reward_send))| {
                DtoValue::map([
                    ("achieve_id", DtoValue::from(aid)),
                    ("data", DtoValue::from(data)),
                    ("reward_send", DtoValue::from(reward_send)),
                ])
            })
            .collect();
        let have_receive: Vec<DtoValue> = self
            .claimed_boxes
            .get(&uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        let point = self.points.get(&uid).copied().unwrap_or(0);

        DtoValue::map([
            ("point", DtoValue::from(point)),
            ("achievements", DtoValue::Array(achievements_arr)),
            ("have_receive", DtoValue::Array(have_receive)),
        ])
    }

    pub fn get_point_reward_info(&self, uid: u64) -> DtoValue {
        let have_receive: Vec<DtoValue> = self
            .claimed_boxes
            .get(&uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        DtoValue::Array(have_receive)
    }

    pub fn receive_achievement_prize(
        &mut self,
        player: &mut PlayerState,
        achieve_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if achieve_id == 0 {
            return Err("invalid_achieve_id");
        }
        if self
            .progress
            .get(&player.uid)
            .and_then(|m| m.get(&achieve_id))
            .is_some_and(|e| e.1 == 1)
        {
            return Err("achievement_already_claimed");
        }
        let mut ach_rewards = gserver_data::authentic_mode("achievement", achieve_id)
            .map(|r| authentic_triples_to_rewards(&r.rewards))
            .unwrap_or_default();
        if ach_rewards.is_empty() {
            ach_rewards = vec![RewardEntry::Gold(100), RewardEntry::Copper(50_000)];
        }
        let ach_score = gserver_data::authentic_mode("achievement", achieve_id)
            .and_then(|r| r.extra.parse::<u32>().ok())
            .filter(|&v| v > 0)
            .unwrap_or(10);
        let pushes = grant_rewards_to_player(player, &ach_rewards, now_ts)?;
        let entry = self
            .progress
            .entry(player.uid)
            .or_default()
            .entry(achieve_id)
            .or_insert((1, 0));
        entry.1 = 1;
        *self.points.entry(player.uid).or_insert(0) += ach_score;
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn receive_achievement_point_prize(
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
        let mut box_rewards = gserver_data::authentic_mode("achievement_point", box_id)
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

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let prog_map: BTreeMap<String, DtoValue> = self
            .progress
            .get(&uid)
            .map(|m| {
                m.iter()
                    .map(|(&aid, &(data, reward_send))| {
                        (
                            aid.to_string(),
                            DtoValue::array([DtoValue::from(data), DtoValue::from(reward_send)]),
                        )
                    })
                    .collect()
            })
            .unwrap_or_default();
        let pts = self.points.get(&uid).copied().unwrap_or(0);
        let boxes: Vec<DtoValue> = self
            .claimed_boxes
            .get(&uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        if prog_map.is_empty() && pts == 0 && boxes.is_empty() {
            return None;
        }
        Some(DtoValue::map([
            ("progress", DtoValue::Map(prog_map)),
            ("points", DtoValue::from(pts)),
            ("claimed_boxes", DtoValue::Array(boxes)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else {
            return;
        };
        if let Some(pm) = m.get("progress").and_then(DtoValue::as_map) {
            let mut map = BTreeMap::new();
            for (k, v) in pm {
                if let (Ok(aid), Some(arr)) = (k.parse::<u32>(), v.as_array()) {
                    if arr.len() >= 2 {
                        map.insert(
                            aid,
                            (arr[0].as_u32().unwrap_or(0), arr[1].as_u32().unwrap_or(0)),
                        );
                    }
                }
            }
            if !map.is_empty() {
                self.progress.insert(uid, map);
            }
        }
        if let Some(v) = m.get("points").and_then(DtoValue::as_u32) {
            if v > 0 {
                self.points.insert(uid, v);
            }
        }
        if let Some(arr) = m.get("claimed_boxes").and_then(DtoValue::as_array) {
            let set: BTreeSet<u32> = arr.iter().filter_map(DtoValue::as_u32).collect();
            if !set.is_empty() {
                self.claimed_boxes.insert(uid, set);
            }
        }
    }
}

/// Stamina Supply Banquet Service (`eatChicken.*` / `tmEatChicken.*` — `ActChickenData.lua`, `ActivityChickenProxy.lua`, `chicken.json`).
#[derive(Debug, Clone, Default)]
pub struct EatChickenService {
    /// Tracks `(uid, day_bucket, window_slot)` already claimed.
    pub(super) eaten_slots: BTreeSet<(u64, u64, u32)>,
}

impl EatChickenService {
    pub const EXEC_GAIN: u32 = 50;
    pub const ENERGY_GAIN: u32 = 10;
    pub const BONUS_GOLD: i64 = 50;

    /// Maps a Unix timestamp to banquet window `1` (`12..14h`), `2` (`18..20h`), `3` (`21..23h`), or `0` (fallback).
    pub fn window_for_timestamp(now_ts: u64) -> u32 {
        let sec_of_day = now_ts % 86_400;
        let hour = sec_of_day / 3_600;
        match hour {
            12..=13 => 1,
            18..=19 => 2,
            21..=22 => 3,
            _ => 0,
        }
    }

    /// Returns `eatChicken.getInfo` (`ActChickenData:parseData`: `self.isEat = data` boolean — NEVER `{}`!).
    pub fn get_info(&self, uid: u64, now_ts: u64) -> DtoValue {
        let day_bucket = now_ts / 86_400;
        let slot = Self::window_for_timestamp(now_ts).max(1);
        let can_eat = !self.eaten_slots.contains(&(uid, day_bucket, slot));
        DtoValue::Bool(can_eat)
    }

    /// Claims stamina supply (`eatChicken.eat`, `ActivityChickenProxy:onEat`), granting `+50` execution,
    /// `+10` vitality/energy, and `+50` gold drop per `chicken.json`!
    pub fn eat_chicken(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let day_bucket = now_ts / 86_400;
        let slot = Self::window_for_timestamp(now_ts).max(1);
        if !self.eaten_slots.insert((player.uid, day_bucket, slot)) {
            return Err("already_eaten");
        }

        player.execution = player.execution.saturating_add(Self::EXEC_GAIN);
        player.execution_time = now_ts;
        player.energy = player.energy.saturating_add(Self::ENERGY_GAIN);
        player.energy_time = now_ts;
        player.gold = player.gold.saturating_add(Self::BONUS_GOLD);

        let pushes = vec![PlayerState::build_user_update_push(
            [
                ("execution", DtoValue::from(player.execution)),
                ("execution_time", DtoValue::from(player.execution_time)),
                ("energy", DtoValue::from(player.energy)),
                ("energy_time", DtoValue::from(player.energy_time)),
                ("gold", DtoValue::from(player.gold)),
            ],
            now_ts,
        )];

        let drop = DtoValue::map([
            ("execution", DtoValue::from(Self::EXEC_GAIN)),
            ("energy", DtoValue::from(Self::ENERGY_GAIN)),
            ("gold", DtoValue::from(Self::BONUS_GOLD)),
        ]);
        let ret = DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("power", DtoValue::from(Self::EXEC_GAIN)),
            ("vit", DtoValue::from(Self::ENERGY_GAIN)),
            ("drop", drop),
        ]);
        Ok((ret, pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let slots: Vec<DtoValue> = self
            .eaten_slots
            .iter()
            .filter(|&&(u, _, _)| u == uid)
            .map(|&(_, day, slot)| DtoValue::array([DtoValue::from(day), DtoValue::from(slot)]))
            .collect();
        if slots.is_empty() {
            return None;
        }
        Some(DtoValue::Array(slots))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(arr) = data.as_array() else {
            return;
        };
        for item in arr {
            if let Some(pair) = item.as_array() {
                if pair.len() >= 2 {
                    if let (Some(day), Some(slot)) = (pair[0].as_u64(), pair[1].as_u32()) {
                        self.eaten_slots.insert((uid, day, slot));
                    }
                }
            }
        }
    }
}

// ============================================================================
// Section 4.6: FindBack / Recover Missed Daily Rewards (`recoverReward.*`)
// ============================================================================

#[derive(Debug, Clone, Copy)]
pub(super) struct RecoverRewardSpec {
    pub(super) id: u32,
    pub(super) gold_cost: u64,
    pub(super) copper_cost: u64,
    pub(super) percentage: u64,
    pub(super) rewards: &'static [(u32, u32, u64)],
}

pub(super) const RECOVER_REWARD_SPECS: &[RecoverRewardSpec] = &[
    RecoverRewardSpec {
        id: 1,
        gold_cost: 20,
        copper_cost: 100_000,
        percentage: 8_000,
        rewards: &[(9, 0, 700), (4, 15005, 70)],
    },
    RecoverRewardSpec {
        id: 2,
        gold_cost: 20,
        copper_cost: 100_000,
        percentage: 8_000,
        rewards: &[(1, 0, 50_000), (4, 17002, 2)],
    },
    RecoverRewardSpec {
        id: 3,
        gold_cost: 50,
        copper_cost: 200_000,
        percentage: 8_000,
        rewards: &[(10, 0, 1_000), (4, 19002, 2)],
    },
    RecoverRewardSpec {
        id: 4,
        gold_cost: 20,
        copper_cost: 100_000,
        percentage: 8_000,
        rewards: &[(14, 0, 60)],
    },
    RecoverRewardSpec {
        id: 5,
        gold_cost: 20,
        copper_cost: 100_000,
        percentage: 8_000,
        rewards: &[(9, 0, 1_000), (6, 0, 1_000), (4, 15005, 40)],
    },
    RecoverRewardSpec {
        id: 6,
        gold_cost: 50,
        copper_cost: 200_000,
        percentage: 8_000,
        rewards: &[(20, 0, 500), (1, 0, 100_000)],
    },
    RecoverRewardSpec {
        id: 7,
        gold_cost: 20,
        copper_cost: 100_000,
        percentage: 8_000,
        rewards: &[(19, 0, 500), (4, 16012, 1)],
    },
];

#[derive(Debug, Clone, Default)]
pub(super) struct FindBackPlayerState {
    pub(super) seeded: bool,
    pub(super) last_day: u64,
    pub(super) counts: BTreeMap<u32, u32>,
}

/// Resource Find-Back Engine (`FindBackData.lua`, `FindBackProxy.lua`, `recover_rewards.db`).
#[derive(Debug, Clone, Default)]
pub struct FindBackEngine {
    pub(super) players: BTreeMap<u64, FindBackPlayerState>,
}

impl FindBackEngine {
    fn spec_for_id(id: u32) -> Option<&'static RecoverRewardSpec> {
        RECOVER_REWARD_SPECS.iter().find(|s| s.id == id)
    }

    fn scale_qty(qty: u64, recover_type: u32, percentage: u64) -> u64 {
        if recover_type == 2 {
            (qty.saturating_mul(percentage).saturating_add(9_999)) / 10_000
        } else {
            qty
        }
    }

    fn ensure_player_state(&mut self, player: &PlayerState, now_ts: u64) -> &mut FindBackPlayerState {
        let now_day = now_ts / 86_400;
        let st = self.players.entry(player.uid).or_default();
        if !st.seeded {
            if player.level >= 30 {
                st.seeded = true;
                st.last_day = now_day;
                for &id in &[1u32, 4, 5] {
                    st.counts.entry(id).or_insert(1);
                }
            }
            return st;
        }
        if now_day > st.last_day {
            let missed = (now_day - st.last_day).min(3) as u32;
            st.last_day = now_day;
            for &id in &[1u32, 4, 5] {
                let entry = st.counts.entry(id).or_insert(0);
                *entry = (*entry).saturating_add(missed).min(3);
            }
        }
        st
    }

    /// Returns `recoverReward.getInfo` (`[{ id, num, reward: [[pt, tid, qty], ...] }, ...]`).
    pub fn get_info(&mut self, player: &PlayerState, now_ts: u64) -> DtoValue {
        let st = self.ensure_player_state(player, now_ts);
        let mut out = Vec::new();
        for (&id, &num) in &st.counts {
            if num == 0 {
                continue;
            }
            if let Some(spec) = Self::spec_for_id(id) {
                let reward_arr: Vec<DtoValue> = spec
                    .rewards
                    .iter()
                    .map(|&(pt, tid, qty)| {
                        DtoValue::array([
                            DtoValue::from(pt),
                            DtoValue::from(tid),
                            DtoValue::from(qty),
                        ])
                    })
                    .collect();
                out.push(DtoValue::map([
                    ("id", DtoValue::from(id)),
                    ("num", DtoValue::from(num)),
                    ("reward", DtoValue::Array(reward_arr)),
                ]));
            }
        }
        DtoValue::Array(out)
    }

    /// Seeds/sets recoverable count for a specific `recover_rewards.db` ID (`1..=7`).
    pub fn seed_entry(&mut self, uid: u64, id: u32, num: u32, now_ts: u64) {
        if Self::spec_for_id(id).is_none() || num == 0 {
            return;
        }
        let st = self.players.entry(uid).or_default();
        st.seeded = true;
        st.last_day = now_ts / 86_400;
        st.counts.insert(id, num.min(3));
    }

    fn apply_batch_recovery(
        player: &mut PlayerState,
        recover_type: u32,
        ids: &[u32],
        available_counts: &mut BTreeMap<u32, u32>,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if recover_type != 1 && recover_type != 2 {
            return Err("invalid_recover_type");
        }
        if ids.is_empty() {
            return Err("no_recover_reward");
        }

        let mut req_counts: BTreeMap<u32, u32> = BTreeMap::new();
        let mut total_cost: u64 = 0;
        let mut pending_rewards: Vec<(u32, u32, u64)> = Vec::new();

        for &id in ids {
            let Some(spec) = Self::spec_for_id(id) else {
                return Err("invalid_recover_id");
            };
            let req = req_counts.entry(id).or_insert(0);
            *req += 1;
            let avail = available_counts.get(&id).copied().unwrap_or(0);
            if *req > avail {
                return Err("no_recover_reward");
            }
            let unit_cost = if recover_type == 1 {
                spec.gold_cost
            } else {
                spec.copper_cost
            };
            total_cost = total_cost.saturating_add(unit_cost);
            for &(pt, tid, qty) in spec.rewards {
                let scaled = Self::scale_qty(qty, recover_type, spec.percentage);
                if scaled > 0 {
                    pending_rewards.push((pt, tid, scaled));
                }
            }
        }

        let cost_pt = if recover_type == 1 { 2 } else { 1 };
        if player.currency_by_price_type(cost_pt) < total_cost {
            return Err(if recover_type == 1 {
                "not_enough_gold"
            } else {
                "not_enough_copper"
            });
        }

        for &(pt, tid, qty) in &pending_rewards {
            if pt == 4 && qty > 0 && player.bag.count_by_tid(tid) == 0 {
                let cat = BagCategory::from_template_id(tid);
                if player.bag.is_category_full(cat) {
                    return Err("bag_full");
                }
            }
        }

        let mut staged_player = player.clone();
        let mut user_fields: BTreeMap<&'static str, DtoValue> = BTreeMap::new();
        if let Some((k, v)) = staged_player.spend_currency_by_price_type(cost_pt, total_cost)? {
            user_fields.insert(k, v);
        }

        let mut bag_deltas: Vec<BagDelta> = Vec::new();
        for (pt, tid, qty) in pending_rewards {
            match pt {
                4 => {
                    bag_deltas.extend(staged_player.bag.add_item(tid, qty as u32, now_ts)?);
                }
                6 => {
                    let copper_amt = qty.saturating_mul(u64::from(staged_player.level.max(1)));
                    if let Some((k, v)) = staged_player.add_currency_by_price_type(1, copper_amt) {
                        user_fields.insert(k, v);
                    }
                }
                other_pt => {
                    if let Some((k, v)) = staged_player.add_currency_by_price_type(other_pt, qty) {
                        user_fields.insert(k, v);
                    }
                }
            }
        }
        *player = staged_player;

        for (id, used) in req_counts {
            if let Some(cur) = available_counts.get_mut(&id) {
                *cur = cur.saturating_sub(used);
                if *cur == 0 {
                    available_counts.remove(&id);
                }
            }
        }

        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) {
            pushes.push(bp);
        }
        if !user_fields.is_empty() {
            pushes.push(PlayerState::build_user_update_push(user_fields, now_ts));
        }

        Ok((DtoValue::from("ok"), pushes))
    }

    /// Claims one missed reward (`recoverReward.recover`, `args = [recoverType, id]`).
    pub fn recover(
        &mut self,
        player: &mut PlayerState,
        recover_type: u32,
        id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_player_state(player, now_ts);
        let st = self.players.entry(player.uid).or_default();
        Self::apply_batch_recovery(player, recover_type, &[id], &mut st.counts, now_ts)
    }

    /// Claims multiple missed rewards (`recoverReward.recoverAll`, `args = [recoverType, idArray]`).
    pub fn recover_all(
        &mut self,
        player: &mut PlayerState,
        recover_type: u32,
        ids: &[u32],
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_player_state(player, now_ts);
        let st = self.players.entry(player.uid).or_default();
        Self::apply_batch_recovery(player, recover_type, ids, &mut st.counts, now_ts)
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let st = self.players.get(&uid)?;
        if !st.seeded && st.last_day == 0 && st.counts.is_empty() {
            return None;
        }
        let mut counts_map = BTreeMap::new();
        for (&id, &num) in &st.counts {
            if num > 0 {
                counts_map.insert(id.to_string(), DtoValue::from(num));
            }
        }
        Some(DtoValue::map([
            ("seeded", DtoValue::from(st.seeded)),
            ("last_day", DtoValue::from(st.last_day)),
            ("counts", DtoValue::Map(counts_map)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else {
            return;
        };
        let seeded = m.get("seeded").and_then(DtoValue::as_bool).unwrap_or(false);
        let last_day = m.get("last_day").and_then(DtoValue::as_u64).unwrap_or(0);
        let mut counts = BTreeMap::new();
        if let Some(cm) = m.get("counts").and_then(DtoValue::as_map) {
            for (k, v) in cm {
                if let (Ok(id), Some(num)) = (k.parse::<u32>(), v.as_u32()) {
                    if Self::spec_for_id(id).is_some() && num > 0 {
                        counts.insert(id, num);
                    }
                }
            }
        }
        self.players.insert(
            uid,
            FindBackPlayerState {
                seeded,
                last_day,
                counts,
            },
        );
    }
}

