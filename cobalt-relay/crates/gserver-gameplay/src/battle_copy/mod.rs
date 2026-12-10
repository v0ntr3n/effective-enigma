//! Crash-proof Turn-Based Battle Simulator (`FightProxy.lua`, `FightOperateLogic.lua`, `BaseUnit.lua`, `PropertyKey.lua`),
//! PvE Campaign Copy (`CopyData.lua`, `CopyProxy.lua`, `CopyInfoDataController.lua`, `EliteCopyData.lua`),
//! Daily Copy (`DailyCopyData.lua`, `DailyCopyProxy.lua`), Babel Tower (`BabelTowerData.lua`, `BabelTowerProxy.lua`),
//! Trial Tower & Purgatory (`DotaData.lua`, `DotaProxy.lua`), Awake Copy (`AwakeCopyData.lua`),
//! World Boss / Fiend / Rebel (`WorldBossData.lua`, `FiendData.lua`, `RebelData.lua`, `RebelProxy.lua`),
//! Territory Patrol (`DiscoverData.lua`), Devil Copy (`DevilCopyProxy.lua`), Soaring Copy (`SoaringCopyProxy.lua`),
//! PvP Arena & TimeMachine Arena (`ArenaData.lua`, `ArenaProxy.lua`, `TmArenaData.lua`, `TmArenaProxy.lua`),
//! Sign-In & Super Check-In (`SignInData.lua`, `ActivitySignInProxy.lua`, `SuperCheckInData.lua`),
//! Online Rewards (`ActOnlineData.lua`, `OnlineOpenProxy.lua`), Daily Quests & Tasks (`DayTaskData.lua`, `TaskData.lua`),
//! Achievements (`AchievementData.lua`), and Stamina Supply Banquet (`ActChickenData.lua`, `ActivityChickenProxy.lua`).

pub const UTC7_OFFSET_SECS: u64 = 7 * 3_600;

/// Unified UTC+7 (`Asia/Ho_Chi_Minh`) calendar day index used across all daily gameplay rollovers.
#[inline]
pub const fn utc7_day_index(now_ts: u64) -> u64 {
    now_ts.saturating_add(UTC7_OFFSET_SECS) / 86_400
}

mod arena;
mod boss_rank;
mod campaign;
mod combat;
mod combat_snapshot;
mod star_eval;
mod tm_systems;
mod towers;
mod welfare;
mod world_modes;

pub use arena::*;
pub use campaign::*;
pub use combat::*;
pub use combat_snapshot::*;
pub use star_eval::*;
pub use tm_systems::*;
pub use towers::*;
pub use welfare::*;
pub use world_modes::*;

#[cfg(test)]
mod tests;
#[cfg(test)]
mod tests_combat;
