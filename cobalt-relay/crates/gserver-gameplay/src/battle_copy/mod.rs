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

pub use gserver_player::{
    logical_day_index, next_utc7_midnight_ts, prev_utc7_midnight_ts, utc7_day_index, LogicalClock,
    SECS_PER_DAY, UTC7_OFFSET_SECS,
};

mod arena;
mod arena_ops;
mod boss_rank;
mod campaign;
mod combat;
mod combat_snapshot;
mod companions;
mod copy_first_pass;
mod daily_reset;
mod star_eval;
mod tm_systems;
mod tower_ops;
mod towers;
mod welfare;
mod welfare_ops;
mod world_mode_ops;
mod world_modes;

pub use arena::*;
pub use campaign::*;
pub use combat::*;
pub use combat_snapshot::*;
pub use companions::*;
pub use star_eval::*;
pub use tm_systems::*;
pub use towers::*;
pub use welfare::*;
pub use world_modes::*;

#[cfg(test)]
mod tests;
#[cfg(test)]
mod tests_combat;
