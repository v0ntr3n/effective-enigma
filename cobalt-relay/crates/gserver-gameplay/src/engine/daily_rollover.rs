//! Unified UTC+7 daily rollover coordinator across all [`GameplayEngine`] subsystems.

use super::GameplayEngine;

impl GameplayEngine {
    /// Executes an atomic, idempotent UTC+7 daily rollover across EVERY gameplay subsystem
    /// owned by `(uid, is_tm)` while preserving all permanent/lifetime/weekly progress.
    pub fn rollover_player_daily(&mut self, uid: u64, is_tm: bool, now_ts: u64) {
        let player_level = self
            .players_map(is_tm)
            .get(&uid)
            .map_or(1, |p| p.level.max(1));

        self.shop.rollover_daily(uid, is_tm, now_ts);
        self.copy.rollover_daily(uid, is_tm);

        if is_tm {
            self.tm_raffle.rollover_daily(uid, now_ts);
            self.tm_secondary_raffle.rollover_daily(uid, now_ts);
            self.trader_shop.rollover_daily(uid, now_ts);
            self.tm_daily_copy.rollover_daily(uid);
            self.tm_dota_tower.rollover_daily(uid, now_ts);
            self.tm_arena.rollover_daily(uid, true, now_ts);
            self.tm_sign_online.rollover_daily(uid, now_ts);
            self.tm_daily_task.rollover_daily(uid, now_ts);
        } else {
            self.raffle.rollover_daily(uid, now_ts);
            self.secondary_raffle.rollover_daily(uid, now_ts);
            self.babel_shop.rollover_daily(uid);
            self.activity_shop.rollover_daily(uid);
            self.daily_copy.rollover_daily(uid);
            self.babel_tower.rollover_daily(uid);
            self.dota_tower.rollover_daily(uid, now_ts);
            self.awake_copy.rollover_daily(uid);
            self.arena.rollover_daily(uid, false, now_ts);
            self.world_boss_rebel
                .rollover_daily(uid, player_level, now_ts);
            self.discover.rollover_daily(uid);
            self.devil_copy.rollover_daily(uid);
            self.soaring_copy.rollover_daily(uid);
            self.sign_online.rollover_daily(uid, now_ts);
            self.daily_task.rollover_daily(uid, now_ts);
        }
    }
}
