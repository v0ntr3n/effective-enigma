#![allow(clippy::too_many_arguments)]
#![forbid(unsafe_code)]
//! Player state, Lua wire-schema projection, progression mutations, and Turso/WAL persistence.

pub mod bag;
pub mod error;
pub mod formation;
pub mod json;
pub mod models;
pub mod mutations;
pub mod sqlite_db;
pub use sqlite_db as turso_db;
pub mod store;
mod store_mutations;
pub mod treasure_exp;
pub mod wal;

pub use bag::{
    classify_template_id, default_va_item_text, BagDelta, BagItem, BagType, InventoryState,
    ItemClass,
};
pub use error::{PlayerError, Result};
pub use formation::{
    is_valid_battle_grid_cell, EquipSlotType, FormationBookState, FormationState,
    DEFAULT_SQUAD_TO_GRID, VALID_BATTLE_GRID_CELLS,
};
pub use json::{JsonObjReader, JsonValue};
pub use models::{
    logical_day_index, next_utc7_midnight_ts, parse_server_id_from_group, prev_utc7_midnight_ts,
    to_vnsg2_other_position_info, utc7_day_index, utc7_month_index, utc7_week_index,
    vip_exp_for_level, vip_level_from_exp, Account, Clock, CurrencyType, CurrencyWallet,
    EquippedItem, Gender, HeroInstance, LogicalClock, PlayerProfile, StarterHeroSeed,
    StarterItemSeed, StarterPackConfig, LAST_DAILY_RESET_DAY_KEY, MAX_LUA_SAFE_INT, SECS_PER_DAY,
    UTC7_OFFSET_SECS, VIP_RECHARGE_REQUIRE,
};
pub use mutations::{
    dress_level_cost, dress_reborn_refund, ArmReinforceOutcome, ArmReinforceStep,
    ArmUpgradeOutcome, AwakeUpgradeOutcome, BagExpandOutcome, ComposeHeroOutcome,
    ComposeItemOutcome, ExploreSoulOutcome, GodArmAction, HeroEvolveVnsg2Outcome,
    HeroLevelUpOutcome, HeroLevelUpVnsg2Outcome, OpenBoxOutcome, RefineryDecomposeKind,
    RefineryOutcome, RefineryRebornKind, RefinerySellKind, RefinerySellOutcome, SellBagEntry,
    SellBagOutcome, SpiritReinforceOutcome, TreasureReinforceOutcome, TreasureUpgradeOutcome,
    UseBagItemOutcome, UseItemEffect, UseItemOutcome,
};
pub use sqlite_db::{
    EventCatalogRow, FlushBarrierReceiver, FlushBarrierSender, GroupCommitStats, PlayerRankRow,
    SqliteDb, SqliteFlushHandle, TursoDb,
};
pub use store::{atomic_write_bytes, PlayerStore, Realm, RecoveryReport};
pub use treasure_exp::{
    treasure_exp_curve, treasure_level_for_total_exp, treasure_provide_exp_and_copper,
    treasure_total_exp_for_level,
};
pub use wal::{crc32_ieee, WalOp, WalRecord, WalScanOutcome, WriteAheadLog};
