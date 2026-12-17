//! Canonical UTC+7 (`Asia/Ho_Chi_Minh`) logical clock, calendar-day helpers,
//! and per-profile daily rollover.

use crate::json::JsonValue;

use super::PlayerProfile;

/// UTC+7 (`Asia/Ho_Chi_Minh`) offset in seconds (`7 * 3600 = 25_200`).
pub const UTC7_OFFSET_SECS: u64 = 7 * 3_600;

/// Seconds in one logical calendar day (`86_400`).
pub const SECS_PER_DAY: u64 = 86_400;

/// Key stored in `PlayerProfile::va_config` tracking the last UTC+7 calendar day rolled over.
pub const LAST_DAILY_RESET_DAY_KEY: &str = "last_daily_reset_day";

/// Deterministic logical clock snapshot rooted at a Unix timestamp (seconds).
///
/// All daily-rollover, weekly/monthly bucket, and UTC+7 midnight helpers across
/// `gserver-player`, `gserver-gameplay`, `gserver-events`, and `gserver` derive from
/// [`LogicalClock`] / [`logical_day_index`] so simulation and tests never drift against
/// `SystemTime::now()`.
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct LogicalClock {
    unix_ts: u64,
}

impl LogicalClock {
    /// Constructs a deterministic logical clock from a Unix timestamp in seconds.
    #[inline]
    pub const fn from_unix_ts(unix_ts: u64) -> Self {
        Self { unix_ts }
    }

    /// Reads the host wall clock once at the system boundary (for live server entrypoints).
    #[inline]
    pub fn from_system_time() -> Self {
        let unix_ts = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .map_or(1_795_500_500, |d| d.as_secs());
        Self { unix_ts }
    }

    #[inline]
    pub const fn unix_ts(self) -> u64 {
        self.unix_ts
    }

    #[inline]
    pub const fn logical_day(self) -> u64 {
        logical_day_index(self.unix_ts)
    }

    #[inline]
    pub const fn logical_week(self) -> u64 {
        utc7_week_index(self.unix_ts)
    }

    #[inline]
    pub const fn logical_month(self) -> u64 {
        utc7_month_index(self.unix_ts)
    }

    #[inline]
    pub const fn next_midnight_ts(self) -> u64 {
        next_utc7_midnight_ts(self.unix_ts)
    }

    #[inline]
    pub const fn prev_midnight_ts(self) -> u64 {
        prev_utc7_midnight_ts(self.unix_ts)
    }

    #[inline]
    pub const fn advance_secs(self, delta_secs: u64) -> Self {
        Self {
            unix_ts: self.unix_ts.saturating_add(delta_secs),
        }
    }

    #[inline]
    pub const fn advance_days(self, days: u64) -> Self {
        self.advance_secs(days.saturating_mul(SECS_PER_DAY))
    }
}

/// Deterministic time-source abstraction for Sans-IO gameplay logic and simulation.
pub trait Clock {
    fn now_unix_ts(&self) -> u64;

    #[inline]
    fn logical_day(&self) -> u64 {
        logical_day_index(self.now_unix_ts())
    }

    #[inline]
    fn logical_clock(&self) -> LogicalClock {
        LogicalClock::from_unix_ts(self.now_unix_ts())
    }
}

impl Clock for LogicalClock {
    #[inline]
    fn now_unix_ts(&self) -> u64 {
        self.unix_ts
    }
}

/// Single canonical UTC+7 (`Asia/Ho_Chi_Minh`) logical day index for a Unix timestamp.
#[inline]
pub const fn logical_day_index(unix_ts: u64) -> u64 {
    unix_ts.saturating_add(UTC7_OFFSET_SECS) / SECS_PER_DAY
}

/// Returns the UTC+7 (`Asia/Ho_Chi_Minh`) calendar day index for a Unix timestamp.
/// Delegates directly to [`logical_day_index`].
#[inline]
pub const fn utc7_day_index(now_ts: u64) -> u64 {
    logical_day_index(now_ts)
}

/// Returns the UTC+7 ISO-style week bucket index (Monday 00:00 UTC+7 aligned).
#[inline]
pub const fn utc7_week_index(now_ts: u64) -> u64 {
    (logical_day_index(now_ts) + 3) / 7
}

/// Returns a rolling 30-day UTC+7 month-cycle bucket index.
#[inline]
pub const fn utc7_month_index(now_ts: u64) -> u64 {
    logical_day_index(now_ts) / 30
}

/// Returns the Unix timestamp of the next `00:00:00` UTC+7 midnight strictly after `now_ts`.
#[inline]
pub const fn next_utc7_midnight_ts(now_ts: u64) -> u64 {
    (logical_day_index(now_ts) + 1)
        .saturating_mul(SECS_PER_DAY)
        .saturating_sub(UTC7_OFFSET_SECS)
}

/// Returns the Unix timestamp of yesterday's `00:00:00` UTC+7 midnight.
#[inline]
pub const fn prev_utc7_midnight_ts(now_ts: u64) -> u64 {
    logical_day_index(now_ts)
        .saturating_sub(1)
        .saturating_mul(SECS_PER_DAY)
        .saturating_sub(UTC7_OFFSET_SECS)
}

/// Daily `va_config` keys cleared wholesale on UTC+7 midnight rollover.
/// Permanent/lifetime keys (e.g. `mine_state`, `world_mine_state`, `vip_gift_bought`,
/// `guide_id`, `opened_copy_chapters`, `tm_created`, costume/formation state) are NEVER touched.
const DAILY_VA_CONFIG_RESET_KEYS: &[&str] = &["praise_state", "world_champion_praise"];

/// Resets strictly daily fields inside nested `va_config` / `raffle_state` player-RPC objects
/// while preserving all permanent progression (cleared layers, chapters, integrals, scores, ranks).
fn reset_daily_player_rpc_states(profile: &mut PlayerProfile) {
    for key in ["animal_copy_state_main", "animal_copy_state_tm"] {
        if let Some(JsonValue::Object(st)) = profile.va_config.get_mut(key) {
            st.insert("challenge_num".into(), JsonValue::from(5u32));
            st.insert("challenge_buy_num".into(), JsonValue::from(0u32));
            st.insert("reset_num".into(), JsonValue::from(0u32));
        }
    }
    for key in [
        "pill_copy_state_main",
        "pill_copy_state_tm",
        "statue_copy_state_main",
        "statue_copy_state_tm",
        "dark_gold_copy_state_main",
        "dark_gold_copy_state_tm",
    ] {
        if let Some(JsonValue::Object(st)) = profile.va_config.get_mut(key) {
            st.insert("left_num".into(), JsonValue::from(3u32));
            st.insert("buy_num".into(), JsonValue::from(0u32));
        }
    }
    for key in ["passcity_state_main", "passcity_state_tm"] {
        if let Some(JsonValue::Object(st)) = profile.va_config.get_mut(key) {
            for field in [
                "attack_num",
                "recover_num",
                "recover_num_free",
                "buy_attack_num",
                "elite_attack_num",
                "elite_buy_attack_num",
            ] {
                st.insert(field.into(), JsonValue::from(0u32));
            }
        }
    }
    for key in ["clan_battle_boss_pstate_main", "clan_battle_boss_pstate_tm"] {
        if let Some(JsonValue::Object(st)) = profile.va_config.get_mut(key) {
            st.insert("used".into(), JsonValue::from(0u32));
            st.insert("vip_buy".into(), JsonValue::from(0u32));
            st.insert("plunder_used".into(), JsonValue::from(0u32));
        }
    }
    for key in ["trial_road_state_main", "trial_road_state_tm"] {
        if let Some(JsonValue::Object(st)) = profile.va_config.get_mut(key) {
            st.insert("hp".into(), JsonValue::from(3u32));
            st.insert("refresh_free_num".into(), JsonValue::from(0u32));
            st.insert("repel_free_num".into(), JsonValue::from(0u32));
            st.insert("repel_pay_num".into(), JsonValue::from(0u32));
        }
    }
    for key in ["fragseize_state_main", "fragseize_state_tm"] {
        if let Some(JsonValue::Object(st)) = profile.va_config.get_mut(key) {
            st.insert("rob_used".into(), JsonValue::from(0u32));
            st.insert("buy_rob_times".into(), JsonValue::from(0u32));
        }
    }
    if let Some(JsonValue::Object(st)) = profile.va_config.get_mut("arm_house") {
        st.insert("todayExp".into(), JsonValue::from(0u32));
    }
    for field in ["spirit_call_count", "spirit_use_free"] {
        if profile.raffle_state.contains_key(field) {
            profile
                .raffle_state
                .insert(field.into(), JsonValue::from(0u32));
        }
    }
    // Reset strictly daily event-state counters while preserving all permanent cycle progression.
    profile.event_state.remove("festival_discount");
    profile.event_state.remove("festival_discount_day");
    if let Some(JsonValue::Object(st)) = profile.event_state.get_mut("act_rare_treasure") {
        st.insert("daily_score_pos".into(), JsonValue::from(0u32));
        st.remove("daily_score_day");
    }
    if let Some(JsonValue::Object(st)) = profile.event_state.get_mut("act_quarter") {
        st.remove("reward_rec");
        st.remove("rec_day_bucket");
    }
    if let Some(JsonValue::Object(ey)) = profile.event_state.get_mut("eight_years") {
        if let Some(JsonValue::Object(gi)) = ey.get_mut("gift_info") {
            gi.insert("4".into(), JsonValue::from(0u32));
        }
        ey.remove("free_gift_day");
        ey.insert("lucky_daily_reward".into(), JsonValue::Bool(false));
        ey.remove("lucky_daily_day");
        ey.remove("task_claimed");
        ey.remove("task_day_bucket");
    }
}

impl PlayerProfile {
    /// Returns the last UTC+7 calendar day index recorded on this profile (`0` if unset).
    #[inline]
    pub fn last_daily_reset_day(&self) -> u64 {
        self.va_config
            .get(LAST_DAILY_RESET_DAY_KEY)
            .and_then(JsonValue::as_u64)
            .unwrap_or(0)
    }

    /// O(1) fast-path predicate: returns `true` only when this profile needs daily rollover
    /// for the UTC+7 logical day of `clock`.
    #[inline]
    pub fn needs_daily_rollover_at(&self, clock: LogicalClock) -> bool {
        let cur_day = clock.logical_day();
        let prev_day = self.last_daily_reset_day();
        if prev_day == cur_day {
            return false;
        }
        if prev_day > 0 {
            return cur_day > prev_day;
        }
        // Legacy pre-patch profile created before `last_daily_reset_day` existed: trigger a
        // one-time migration rollover if any login/creation timestamp predates today (UTC+7).
        [self.last_login_time, self.login_time, self.create_time]
            .into_iter()
            .any(|ts| ts > 0 && logical_day_index(ts) < cur_day)
    }

    /// O(1) fast-path predicate: returns `true` only when this profile needs daily rollover
    /// for the UTC+7 calendar day of `now_ts`.
    #[inline]
    pub fn needs_daily_rollover(&self, now_ts: u64) -> bool {
        self.needs_daily_rollover_at(LogicalClock::from_unix_ts(now_ts))
    }

    /// Performs an idempotent UTC+7 daily reset of all profile-owned daily counters using
    /// the deterministic [`LogicalClock`].
    pub fn rollover_daily_at(&mut self, clock: LogicalClock) -> bool {
        let cur_day = clock.logical_day();
        let prev_day = self.last_daily_reset_day();
        if prev_day == cur_day {
            return false;
        }
        let should_reset = if prev_day > 0 {
            cur_day > prev_day
        } else {
            [self.last_login_time, self.login_time, self.create_time]
                .into_iter()
                .any(|ts| ts > 0 && logical_day_index(ts) < cur_day)
        };

        if prev_day == 0 && !should_reset {
            self.va_config.insert(
                LAST_DAILY_RESET_DAY_KEY.to_owned(),
                JsonValue::from(cur_day),
            );
            return false;
        }
        if !should_reset {
            return false;
        }

        // 1. Reset daily item usage caps (pills, boxes, stamina/energy consumables).
        self.inventory.daily_use.clear();
        // 2. Reset daily execution & Điểm Kim (buyCopper) accumulators.
        self.buy_execution_accum = 0;
        self.buy_copper_accum = 0;
        // 3. Clear strictly daily `va_config` entries & reset nested player-RPC daily counters.
        for &key in DAILY_VA_CONFIG_RESET_KEYS {
            self.va_config.remove(key);
        }
        reset_daily_player_rpc_states(self);
        self.va_config.insert(
            LAST_DAILY_RESET_DAY_KEY.to_owned(),
            JsonValue::from(cur_day),
        );
        true
    }

    /// Performs an idempotent UTC+7 daily reset of all profile-owned daily counters
    /// (`inventory.daily_use`, `buy_execution_accum`, `buy_copper_accum`, daily `va_config`,
    /// and player-RPC daily state counters).
    ///
    /// Returns `true` if a new UTC+7 day rollover occurred (caller should also roll over
    /// `GameplayEngine` subsystems for this player/realm).
    pub fn rollover_daily_if_needed(&mut self, now_ts: u64) -> bool {
        self.rollover_daily_at(LogicalClock::from_unix_ts(now_ts))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn logical_clock_utc7_midnight_boundaries_are_exact() {
        // 2026-01-01 00:00:00 UTC+7 == 2025-12-31 17:00:00 UTC
        let day_n_midnight = 1_767_200_400u64;
        assert_eq!((day_n_midnight + UTC7_OFFSET_SECS) % SECS_PER_DAY, 0);

        let before = LogicalClock::from_unix_ts(day_n_midnight - 1);
        let at = LogicalClock::from_unix_ts(day_n_midnight);
        let next = at.advance_days(1);

        assert_eq!(before.logical_day() + 1, at.logical_day());
        assert_eq!(at.logical_day() + 1, next.logical_day());
        assert_eq!(before.next_midnight_ts(), day_n_midnight);
        assert_eq!(at.next_midnight_ts(), day_n_midnight + SECS_PER_DAY);
        assert_eq!(next.prev_midnight_ts(), day_n_midnight);
        assert_eq!(
            utc7_day_index(day_n_midnight),
            logical_day_index(day_n_midnight)
        );
    }
}
