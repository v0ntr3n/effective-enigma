//! Unified UTC+7 daily rollover coordinator across all [`GameplayEngine`] subsystems.

use gserver_player::LogicalClock;

use crate::mail::RewardEntry;
use crate::protocol::PushPacket;

use super::GameplayEngine;

/// Reward Center source ID for daily Đấu Trường (Arena) rank payout (`common.db::reward_center`).
pub const REWARD_SOURCE_ARENA_RANK: u32 = 3;

/// Computes authentic tiered daily Arena rank rewards (`NB`, `Bạc`, `Thanh Danh`).
fn arena_daily_rank_rewards(rank: u32) -> Vec<RewardEntry> {
    let (gold, copper, arena_coin) = match rank {
        1 => (500, 150_000, 2_500),
        2..=3 => (400, 120_000, 2_000),
        4..=10 => (300, 100_000, 1_500),
        11..=50 => (200, 80_000, 1_000),
        _ => (100, 50_000, 600),
    };
    vec![
        RewardEntry::Gold(gold),
        RewardEntry::Copper(copper),
        RewardEntry::ArenaCoin(arena_coin),
    ]
}

impl GameplayEngine {
    /// Executes an atomic, idempotent UTC+7 daily rollover across EVERY gameplay subsystem
    /// owned by `(uid, is_tm)` while preserving all permanent/lifetime/weekly progress.
    ///
    /// Also delivers visible new-day Arena daily rank rewards (`source = 3`) into the
    /// Reward Center (`reward.getRewardList`) and linked System Mail, returning push packets
    /// so an online client's `Lĩnh Thưởng` red dot lights up immediately.
    pub fn rollover_player_daily_at(
        &mut self,
        uid: u64,
        is_tm: bool,
        clock: LogicalClock,
    ) -> Vec<PushPacket> {
        let now_ts = clock.unix_ts();
        let player_level = self
            .players_map(is_tm)
            .get(&uid)
            .map_or(1, |p| p.level.max(1));

        self.shop.rollover_daily(uid, is_tm, now_ts);
        self.copy.rollover_daily(uid, is_tm);

        let arena_rank = if is_tm {
            let tm_rank = self.tm_arena.tm_defend_rank_of(uid);
            self.tm_raffle.rollover_daily(uid, now_ts);
            self.tm_secondary_raffle.rollover_daily(uid, now_ts);
            self.trader_shop.rollover_daily(uid, now_ts);
            self.tm_daily_copy.rollover_daily(uid);
            self.tm_dota_tower.rollover_daily(uid, now_ts);
            self.tm_arena.rollover_daily(uid, true, now_ts);
            self.tm_sign_online.rollover_daily(uid, now_ts);
            self.tm_daily_task.rollover_daily(uid, now_ts);
            tm_rank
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
            self.arena.current_rank_for_rollover(uid)
        };

        let rewards = arena_daily_rank_rewards(arena_rank);
        let title = format!("Quà Luận Võ Hạng {arena_rank}");
        let content = format!(
            "Chúc mừng Chúa Công đạt hạng {arena_rank} Đấu Trường ngày mới! Xin nhận phần thưởng tại Lĩnh Thưởng."
        );
        self.mail_center.send_reward_bundle(
            uid,
            is_tm,
            REWARD_SOURCE_ARENA_RANK,
            title,
            content,
            rewards,
            arena_rank,
            0,
            now_ts,
        )
    }

    /// Executes an atomic, idempotent UTC+7 daily rollover using a Unix timestamp.
    pub fn rollover_player_daily(&mut self, uid: u64, is_tm: bool, now_ts: u64) -> Vec<PushPacket> {
        self.rollover_player_daily_at(uid, is_tm, LogicalClock::from_unix_ts(now_ts))
    }
}
