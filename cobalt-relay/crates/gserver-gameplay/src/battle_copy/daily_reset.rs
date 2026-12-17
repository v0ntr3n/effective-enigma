//! Centralized UTC+7 daily rollover implementations for all `battle_copy` engines.
//!
//! Each engine's `rollover_daily` resets strictly daily counters/attempts/freebies while
//! preserving all permanent progress (stars, cleared chapters, max floors, ladder rank,
//! unlocked tiers, achievements, and one-time boxes).

use super::{
    rebel_attack_limit_for_level, ArenaEngine, AwakeCopyEngine, BabelTowerEngine,
    CopyCampaignEngine, DailyCopyEngine, DailyTaskEngine, DevilCopyEngine, DiscoverEngine,
    SignAndOnlineService, SoaringCopyEngine, WorldBossAndRebelEngine,
};

impl CopyCampaignEngine {
    /// Resets per-stage `attacks_today` and `resets_today` plus `famous_pass_times` for `(uid, is_tm)`.
    /// Preserves all permanent `stars`, `star_mask`, `box_claimed`, `prize_mask`, and `fresher_reward_index`.
    pub fn rollover_daily(&mut self, uid: u64, is_tm: bool) {
        for ((p_uid, p_tm, _), chapters) in &mut self.progress {
            if *p_uid == uid && *p_tm == is_tm {
                for chapter in chapters.values_mut() {
                    for stage in chapter.stages.values_mut() {
                        stage.attacks_today = 0;
                        stage.resets_today = 0;
                    }
                }
            }
        }
        if !is_tm {
            self.famous_pass_times.remove(&uid);
        }
    }
}

impl DailyCopyEngine {
    /// Resets all daily copy slots for `uid` back to `DEFAULT_CHALLENGE_TIMES` (`last_num = 2`, `buy_num = 0`).
    /// Preserves all permanently unlocked `passed_points`.
    pub fn rollover_daily(&mut self, uid: u64) {
        for ((p_uid, _), slot) in &mut self.slots {
            if *p_uid == uid {
                slot.last_num = Self::DEFAULT_CHALLENGE_TIMES;
                slot.buy_num = 0;
            }
        }
    }
}

impl BabelTowerEngine {
    /// Resets daily defeat/buy/sweep counters for `uid` while preserving `floor`, `last_max_floor`,
    /// `score`, `claimed_floor_rewards`, and `claimed_score_rewards`.
    pub fn rollover_daily(&mut self, uid: u64) {
        if let Some(st) = self.players.get_mut(&uid) {
            st.attack_num = 0;
            st.buy_attack_num = 0;
            st.unused_buy_num = 0;
            st.is_over = 0;
            st.is_sweep = 0;
            st.reset_num = 0;
        }
    }
}

impl AwakeCopyEngine {
    /// Resets daily awake copy attack quota, buy counter, and help quota while preserving cleared progress.
    pub fn rollover_daily(&mut self, uid: u64) {
        if let Some(left) = self.left_attack_num.get_mut(&uid) {
            *left = 3;
        }
        self.buy_num.insert(uid, 0);
        self.left_help_num.insert(uid, 3);
    }
}

impl ArenaEngine {
    /// Resets Mainline & TimeMachine daily arena challenges, buys, wins, and daily challenge rewards
    /// while preserving ladder rank, `history_min_pos`, and claimed rank-reward day history.
    pub fn rollover_daily(&mut self, uid: u64, is_tm: bool, now_ts: u64) {
        let today = super::LogicalClock::from_unix_ts(now_ts).logical_day();
        if is_tm {
            self.tm_atk_num.insert(uid, 0);
            self.tm_rec_day.insert(uid, 0);
            self.tm_rec_challenge.insert(uid, 0);
            self.tm_defend_num.insert(uid, 0);
            self.tm_day_bucket.insert(uid, today);
        } else {
            self.attacks_used.insert(uid, 0);
            self.attacks_bought.insert(uid, 0);
            self.wins_today.insert(uid, 0);
            self.claimed_num_rewards.remove(&uid);
        }
    }

    /// Returns the player's current registered Arena rank (defaulting to `16` if not yet ranked).
    pub fn current_rank_for_rollover(&self, uid: u64) -> u32 {
        self.uid_to_pos.get(&uid).copied().unwrap_or(16).max(1)
    }
}

impl WorldBossAndRebelEngine {
    /// Resets daily World Boss attacks/damage/box count and daily Rebel counts/damage rewards
    /// while preserving lifetime `max_damage`.
    pub fn rollover_daily(&mut self, uid: u64, player_level: u32, now_ts: u64) {
        self.boss_attack_num.insert(uid, 0);
        self.boss_damage.insert(uid, 0);
        self.boss_open_box_num.insert(uid, 0);
        if let Some(st) = self.rebel_players.get_mut(&uid) {
            let cap = rebel_attack_limit_for_level(player_level);
            st.atk_count = st.atk_count.max(cap);
            st.use_count = 0;
            st.damage = 0;
            st.share_count = 0;
            st.attack_share_count = 0;
            st.damage_reward_claimed.clear();
            st.last_recovery_time = now_ts;
        }
    }
}

impl DiscoverEngine {
    /// Resets daily elite patrol challenge & buy counters while preserving passed cities and patrols.
    pub fn rollover_daily(&mut self, uid: u64) {
        self.elite_attack_num.insert(uid, 0);
        self.elite_buy_num.insert(uid, 0);
    }
}

impl DevilCopyEngine {
    /// Resets daily boss rush attempts & buys while preserving `win_chapter` and `cleared_ids`.
    pub fn rollover_daily(&mut self, uid: u64) {
        if let Some(st) = self.states.get_mut(&uid) {
            st.defeat_num = 0;
            st.buy_num = 0;
        }
    }
}

impl SoaringCopyEngine {
    /// Resets daily boss rush attempts & buys while preserving `win_chapter` and `cleared_ids`.
    pub fn rollover_daily(&mut self, uid: u64) {
        if let Some(st) = self.states.get_mut(&uid) {
            st.defeat_num = 0;
            st.buy_num = 0;
        }
    }
}

impl SignAndOnlineService {
    /// Resets daily VIP double-sign flag and daily online reward tiers on UTC+7 midnight rollover
    /// while preserving cumulative `sign_days`, `acc_sign_claimed`, `super_checkin_*`, and
    /// permanent `claimed_open_online_tiers`.
    pub fn rollover_daily(&mut self, uid: u64, now_ts: u64) {
        let today = super::LogicalClock::from_unix_ts(now_ts).logical_day();
        if self.last_sign_day_bucket.get(&uid).copied() != Some(today) {
            self.last_sign_vip_claimed.insert(uid, false);
        }
        if self.online_day_bucket.get(&uid).copied() != Some(today) {
            self.online_day_bucket.insert(uid, today);
            self.claimed_online_tiers.remove(&uid);
        }
    }
}

impl DailyTaskEngine {
    /// Triggers UTC+7 daily rollover of all daily quests, `active_points`, and daily score boxes
    /// while preserving permanent `completed_main_tasks`.
    pub fn rollover_daily(&mut self, uid: u64, now_ts: u64) {
        self.ensure_day(uid, now_ts);
    }
}
