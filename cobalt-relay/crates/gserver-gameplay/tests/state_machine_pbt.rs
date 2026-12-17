//! Phase 4: Sans-I/O Stateful Property-Based Testing (`proptest-state-machine`).
//!
//! Models a lightweight accounting reference (`AccountingModel`) against the real
//! Sans-I/O `PlayerProfile` + `GameplayEngine` + `state_sync` + `ShadowClientProfile`
//! stack entirely in RAM (zero sockets, zero disk, zero `SystemTime::now()`).
//!
//! Covers all 10 `gserver-player/src/mutations/*.rs` modules (`bag_expand`, `inventory_use`,
//! `forge_furnace`, `forge_companions`, `forge_godarm`, `hero_roster`, `hero_pill`,
//! `refinery`, `tm_treasure_box`, `mod`), `gserver-gameplay/src/state_sync/wire_codec.rs`,
//! and all daily rollover / reset subsystems (`gserver-player`, `battle_copy`, `shop_pub`,
//! `engine/daily_rollover`).
//!
//! After EVERY single transition, `check_invariants` verifies:
//! 1. Currency conservation & `MAX_LUA_SAFE_INT` / `COPPER_CAP` clamping across all currencies.
//! 2. Bag capacity limits, open-times bounds, and UTC+7 daily-rollover idempotency.
//! 3. `squad_calc` Fight Force (`fc`) parity (`recalculate_fight_force()` matches live `fc`).
//! 4. Incremental delta (`BagDelta` + `to_vnsg2_user_update()`) vs full `wire_vnsg2`
//!    snapshot parity (`inventory.to_vnsg2_bag_info()` & `to_vnsg2_get_user()`).
//! 5. `wire_codec` (`player_json_to_amf3` <-> `amf3_to_player_json`, `player_json_to_dto` <->
//!    `dto_to_amf3` <-> `amf3_to_dto` <-> `dto_to_player_json`) roundtrip integrity.
//! 6. Bidirectional `state_sync` (`profile_to_gameplay_state` <-> `sync_gameplay_back_to_profile`)
//!    parity with zero currency/hero/bag drift.
//! 7. `storage_serde` (`to_storage_json_string()` -> `JsonValue::parse` -> `from_storage_json`)
//!    lossless roundtrip parity.

use std::collections::BTreeMap;

use gserver_gameplay::engine::GameplayEngine;
use gserver_gameplay::player::PlayerState as GameplayPlayer;
use gserver_gameplay::protocol::{DtoValue, RpcRequest};
use gserver_gameplay::state_sync::{
    amf3_to_dto, amf3_to_player_json, dto_to_amf3, dto_to_player_json,
    export_gameplay_engines_to_profile, import_gameplay_engines_from_profile, player_json_to_amf3,
    player_json_to_dto, profile_to_gameplay_state, profile_to_gameplay_state_with_realm,
    sync_gameplay_back_to_profile,
};
use gserver_player::bag::{BagDelta, BagItem, BagType};
use gserver_player::json::JsonValue;
use gserver_player::{
    utc7_day_index, Clock, CurrencyType, LogicalClock, PlayerProfile, RefineryDecomposeKind,
    StarterPackConfig, UseItemEffect, MAX_LUA_SAFE_INT,
};
use proptest::prelude::*;
use proptest_state_machine::{prop_state_machine, ReferenceStateMachine, StateMachineTest};

const BASE_START_TS: u64 = 1_795_500_000;
const TEST_UID: u64 = 77_001;
const TEST_LEVEL: u32 = 50;
const CONSUMABLE_TID: u32 = 10_012;
const CONSUMABLE_COPPER_PER_ITEM: u64 = 250;
const WASH_STONE_TID: u32 = 15_103;
const PET_SOUL_TID: u32 = 10_020;
const TM_BOX_1_TID: u32 = 19_178;
const GODARM_TID: u32 = 500_001;
const PET_TID: u32 = 400_001;
const SUMMON_HERO_HTID: u32 = 201;
const ARM_WASH_GOLD_COST: u64 = 50;
const ARM_WASH_TOWER_COST: u64 = 500;
const EXPLORE_SOUL_GOLD_COST: u64 = 20;
const EXPLORE_SOUL_COPPER_COST: u64 = 8_000;
const PET_UPGRADE_STAGE1_COPPER: u64 = 200_000;
const MAX_ARM_ITEMS: usize = 6;
const MAX_SUMMONED_HEROES: usize = 6;

const EXPANDABLE_BAGS: [BagType; 3] = [BagType::Arm, BagType::Treasure, BagType::Spirit];
const TRACKED_CURRENCIES: [CurrencyType; 6] = [
    CurrencyType::Gold,
    CurrencyType::Copper,
    CurrencyType::TowerCoin,
    CurrencyType::Prestige,
    CurrencyType::ArenaCoin,
    CurrencyType::HeroSoul,
];

fn authentic_arm_template_id() -> u32 {
    gserver_data::AuthenticGameDb::global()
        .equips
        .keys()
        .copied()
        .find(|&tid| (100_001..=180_000).contains(&tid))
        .unwrap_or(101_001)
}

fn arm_reinforce_cap() -> u32 {
    (TEST_LEVEL.saturating_mul(2)).max(20)
}

fn arm_reinforce_cost(cur_lv: u32, is_once: bool) -> (u32, u64) {
    let cap = arm_reinforce_cap();
    let up_level = (if is_once { 1 } else { 5 }).min(cap.saturating_sub(cur_lv));
    let cost_copper: u64 = (0..up_level).map(|s| u64::from(cur_lv + s) * 500).sum();
    (up_level, cost_copper)
}

fn bag_expand_gold_cost(cur_times: u32, steps: u32) -> u64 {
    (1..=steps)
        .map(|i| BagType::buy_storage_gold_cost(cur_times + i))
        .sum()
}

fn make_initial_profile(
    initial_gold: u64,
    initial_copper: u64,
    initial_tower_coin: u64,
) -> PlayerProfile {
    let mut profile = PlayerProfile::new_character(
        TEST_UID,
        "pbt_pid",
        "2900161",
        1,
        "StatePbtHero",
        BASE_START_TS,
        &StarterPackConfig::default(),
    )
    .expect("new_character");
    profile.level = TEST_LEVEL;
    profile.currencies.insert(CurrencyType::Gold, initial_gold);
    profile
        .currencies
        .insert(CurrencyType::Copper, initial_copper);
    profile
        .currencies
        .insert(CurrencyType::TowerCoin, initial_tower_coin);
    profile.recalculate_fight_force();
    profile.rollover_daily_if_needed(BASE_START_TS);
    profile
}

#[derive(Clone, Debug)]
pub struct AccountingModel {
    pub initial_gold: u64,
    pub initial_copper: u64,
    pub initial_tower_coin: u64,
    pub now_ts: u64,
    pub logical_day: u64,
    pub gold: u64,
    pub copper: u64,
    pub tower_coin: u64,
    pub bag_open_times: BTreeMap<BagType, u32>,
    pub bag_max_grids: BTreeMap<BagType, u32>,
    pub consumable_count: u32,
    pub wash_stone_count: u32,
    pub arm_reinforce_levels: Vec<u32>,
    pub arm_has_pending_wash: Vec<bool>,
    pub has_godarm: bool,
    pub has_pet_stage1: bool,
    pub summoned_heroes: usize,
    pub pill_inlays_done: u32,
    pub daily_used_consumables: u32,
}

impl AccountingModel {
    fn balance_of(&self, cty: CurrencyType) -> Option<u64> {
        match cty {
            CurrencyType::Gold => Some(self.gold),
            CurrencyType::Copper => Some(self.copper),
            CurrencyType::TowerCoin => Some(self.tower_coin),
            _ => None,
        }
    }

    fn set_balance(&mut self, cty: CurrencyType, val: u64) {
        let clamped = val.min(MAX_LUA_SAFE_INT);
        match cty {
            CurrencyType::Gold => self.gold = clamped,
            CurrencyType::Copper => self.copper = clamped,
            CurrencyType::TowerCoin => self.tower_coin = clamped,
            _ => {}
        }
    }
}

#[derive(Clone, Debug)]
pub enum GameTransition {
    // Currency & Bag (`bag_expand.rs`, `inventory_use.rs`)
    GrantCurrency { currency_idx: u8, amount: u64 },
    SpendCurrency { currency_idx: u8, amount: u64 },
    ExpandBagByGold { bag_idx: u8, steps: u32 },
    GrantConsumable { count: u32 },
    UseConsumableItem { count: u32 },
    GrantWashStones { count: u32 },
    // Furnace (`forge_furnace.rs`)
    GrantArmItem,
    ReinforceArm { arm_idx: usize, is_once: bool },
    WashArm { arm_idx: usize, use_gold: bool },
    ReplaceArmWash { arm_idx: usize },
    // GodArm & Soul Explore (`forge_godarm.rs`)
    ToggleGodArmLock { locked: bool },
    ExploreSoul { use_gold: bool },
    // Companions (`forge_companions.rs`)
    UpgradePetStage1,
    // Hero Roster & Refinery (`hero_roster.rs`, `refinery.rs`)
    SummonAndLockHero { locked: bool },
    DecomposeSummonedHero,
    // Hero Pill (`hero_pill.rs`)
    InlayProtagonistPill,
    // Time Machine Treasure Box (`tm_treasure_box.rs`)
    OpenTmTreasureBox,
    // Daily Rollover (`daily_rollover.rs`, `battle_copy/daily_reset.rs`, `shop_pub/daily_reset.rs`)
    AdvanceLogicalDay { days: u8 },
    // State Sync & Storage (`state_sync/*`, `wire_codec.rs`, `storage_serde.rs`)
    GameplayEngineRoundtripSync,
    VerifyStorageRoundtrip,
}

pub struct GameplayRefMachine;

impl ReferenceStateMachine for GameplayRefMachine {
    type State = AccountingModel;
    type Transition = GameTransition;

    fn init_state() -> BoxedStrategy<Self::State> {
        (10_000u64..100_000, 300_000u64..2_000_000, 1_000u64..10_000)
            .prop_map(|(initial_gold, initial_copper, initial_tower_coin)| {
                let baseline =
                    make_initial_profile(initial_gold, initial_copper, initial_tower_coin);
                let mut bag_open_times = BTreeMap::new();
                let mut bag_max_grids = BTreeMap::new();
                for bt in EXPANDABLE_BAGS {
                    bag_open_times.insert(
                        bt,
                        baseline
                            .inventory
                            .grid_open_times
                            .get(&bt)
                            .copied()
                            .unwrap_or(0),
                    );
                    bag_max_grids.insert(
                        bt,
                        baseline
                            .inventory
                            .grid_max_num
                            .get(&bt)
                            .copied()
                            .unwrap_or_else(|| bt.default_max_grids()),
                    );
                }
                AccountingModel {
                    initial_gold,
                    initial_copper,
                    initial_tower_coin,
                    now_ts: BASE_START_TS,
                    logical_day: utc7_day_index(BASE_START_TS),
                    gold: initial_gold,
                    copper: initial_copper,
                    tower_coin: initial_tower_coin,
                    bag_open_times,
                    bag_max_grids,
                    consumable_count: baseline.inventory.count_by_template(CONSUMABLE_TID) as u32,
                    wash_stone_count: baseline.inventory.count_by_template(WASH_STONE_TID) as u32,
                    arm_reinforce_levels: Vec::new(),
                    arm_has_pending_wash: Vec::new(),
                    has_godarm: false,
                    has_pet_stage1: false,
                    summoned_heroes: 0,
                    pill_inlays_done: 0,
                    daily_used_consumables: 0,
                }
            })
            .boxed()
    }

    fn transitions(state: &Self::State) -> BoxedStrategy<Self::Transition> {
        let mut choices: Vec<BoxedStrategy<Self::Transition>> = vec![
            (
                0u8..(TRACKED_CURRENCIES.len() as u8),
                prop_oneof![
                    1u64..50_000,
                    Just(MAX_LUA_SAFE_INT - 10),
                    Just(MAX_LUA_SAFE_INT + 500),
                ],
            )
                .prop_map(|(currency_idx, amount)| GameTransition::GrantCurrency {
                    currency_idx,
                    amount,
                })
                .boxed(),
            (1u32..8)
                .prop_map(|count| GameTransition::GrantConsumable { count })
                .boxed(),
            (1u32..4)
                .prop_map(|count| GameTransition::GrantWashStones { count })
                .boxed(),
            any::<bool>()
                .prop_map(|locked| GameTransition::ToggleGodArmLock { locked })
                .boxed(),
            Just(GameTransition::OpenTmTreasureBox).boxed(),
            (1u8..4)
                .prop_map(|days| GameTransition::AdvanceLogicalDay { days })
                .boxed(),
            Just(GameTransition::GameplayEngineRoundtripSync).boxed(),
            Just(GameTransition::VerifyStorageRoundtrip).boxed(),
        ];

        // SpendCurrency on tracked currencies with positive balance
        for (idx, cty) in [
            (0u8, CurrencyType::Gold),
            (1u8, CurrencyType::Copper),
            (2u8, CurrencyType::TowerCoin),
        ] {
            if let Some(bal) = state.balance_of(cty) {
                if bal > 0 {
                    let cap = bal.min(50_000);
                    choices.push(
                        (1u64..=cap)
                            .prop_map(move |amount| GameTransition::SpendCurrency {
                                currency_idx: idx,
                                amount,
                            })
                            .boxed(),
                    );
                }
            }
        }

        // ExpandBagByGold when within limit and affordable
        for (bag_idx, &bt) in EXPANDABLE_BAGS.iter().enumerate() {
            let cur_times = state.bag_open_times[&bt];
            let limit = bt.buy_storage_limit().unwrap_or(40);
            if cur_times < limit {
                let max_steps = (limit - cur_times).min(3);
                for steps in 1..=max_steps {
                    if state.gold >= bag_expand_gold_cost(cur_times, steps) {
                        choices.push(
                            Just(GameTransition::ExpandBagByGold {
                                bag_idx: bag_idx as u8,
                                steps,
                            })
                            .boxed(),
                        );
                        break;
                    }
                }
            }
        }

        // UseConsumableItem when consumable stock > 0
        if state.consumable_count > 0 {
            let max_use = state.consumable_count.min(5);
            choices.push(
                (1u32..=max_use)
                    .prop_map(|count| GameTransition::UseConsumableItem { count })
                    .boxed(),
            );
        }

        // GrantArmItem up to MAX_ARM_ITEMS
        if state.arm_reinforce_levels.len() < MAX_ARM_ITEMS {
            choices.push(Just(GameTransition::GrantArmItem).boxed());
        }

        // ExploreSoul (`forge_godarm.rs`)
        if state.gold >= EXPLORE_SOUL_GOLD_COST {
            choices.push(Just(GameTransition::ExploreSoul { use_gold: true }).boxed());
        }
        if state.copper >= EXPLORE_SOUL_COPPER_COST {
            choices.push(Just(GameTransition::ExploreSoul { use_gold: false }).boxed());
        }

        // UpgradePetStage1 (`forge_companions.rs`)
        if !state.has_pet_stage1 && state.copper >= PET_UPGRADE_STAGE1_COPPER {
            choices.push(Just(GameTransition::UpgradePetStage1).boxed());
        }

        // SummonAndLockHero (`hero_roster.rs`)
        if state.summoned_heroes < MAX_SUMMONED_HEROES {
            choices.push(
                any::<bool>()
                    .prop_map(|locked| GameTransition::SummonAndLockHero { locked })
                    .boxed(),
            );
        }

        // DecomposeSummonedHero (`refinery.rs`)
        if state.summoned_heroes > 0 {
            choices.push(Just(GameTransition::DecomposeSummonedHero).boxed());
        }

        // InlayProtagonistPill (`hero_pill.rs`)
        if state.pill_inlays_done < 8 {
            choices.push(Just(GameTransition::InlayProtagonistPill).boxed());
        }

        // Forge operations (ReinforceArm, WashArm, ReplaceArmWash) on owned arms
        if !state.arm_reinforce_levels.is_empty() {
            let arm_count = state.arm_reinforce_levels.len();
            let cap = arm_reinforce_cap();
            let reinforceable: Vec<(usize, bool)> = (0..arm_count)
                .flat_map(|arm_idx| {
                    let cur_lv = state.arm_reinforce_levels[arm_idx];
                    [true, false].into_iter().filter_map(move |is_once| {
                        let (_, cost) = arm_reinforce_cost(cur_lv, is_once);
                        (cur_lv < cap && state.copper >= cost).then_some((arm_idx, is_once))
                    })
                })
                .collect();
            if !reinforceable.is_empty() {
                choices.push(
                    proptest::sample::select(reinforceable)
                        .prop_map(|(arm_idx, is_once)| GameTransition::ReinforceArm {
                            arm_idx,
                            is_once,
                        })
                        .boxed(),
                );
            }

            let washable: Vec<(usize, bool)> = (0..arm_count)
                .flat_map(|arm_idx| {
                    let mut opts = Vec::new();
                    if state.gold >= ARM_WASH_GOLD_COST {
                        opts.push((arm_idx, true));
                    }
                    if state.wash_stone_count >= 1 || state.tower_coin >= ARM_WASH_TOWER_COST {
                        opts.push((arm_idx, false));
                    }
                    opts
                })
                .collect();
            if !washable.is_empty() {
                choices.push(
                    proptest::sample::select(washable)
                        .prop_map(|(arm_idx, use_gold)| GameTransition::WashArm {
                            arm_idx,
                            use_gold,
                        })
                        .boxed(),
                );
            }

            let replaceable: Vec<usize> = state
                .arm_has_pending_wash
                .iter()
                .enumerate()
                .filter_map(|(idx, &pending)| pending.then_some(idx))
                .collect();
            if !replaceable.is_empty() {
                choices.push(
                    proptest::sample::select(replaceable)
                        .prop_map(|arm_idx| GameTransition::ReplaceArmWash { arm_idx })
                        .boxed(),
                );
            }
        }

        proptest::strategy::Union::new(choices).boxed()
    }

    fn preconditions(state: &Self::State, transition: &Self::Transition) -> bool {
        match transition {
            GameTransition::GrantCurrency { currency_idx, .. } => {
                usize::from(*currency_idx) < TRACKED_CURRENCIES.len()
            }
            GameTransition::SpendCurrency {
                currency_idx,
                amount,
            } => {
                *amount > 0
                    && usize::from(*currency_idx) < 3
                    && state
                        .balance_of(TRACKED_CURRENCIES[usize::from(*currency_idx)])
                        .is_some_and(|bal| bal >= *amount)
            }
            GameTransition::ExpandBagByGold { bag_idx, steps } => {
                let Some(&bt) = EXPANDABLE_BAGS.get(usize::from(*bag_idx)) else {
                    return false;
                };
                if *steps == 0 || bt.buy_storage_step().is_none() {
                    return false;
                }
                let cur_times = state.bag_open_times[&bt];
                let limit = bt.buy_storage_limit().unwrap_or(40);
                cur_times.saturating_add(*steps) <= limit
                    && state.gold >= bag_expand_gold_cost(cur_times, *steps)
            }
            GameTransition::GrantConsumable { count }
            | GameTransition::GrantWashStones { count } => *count > 0,
            GameTransition::UseConsumableItem { count } => {
                *count > 0 && state.consumable_count >= *count
            }
            GameTransition::GrantArmItem => state.arm_reinforce_levels.len() < MAX_ARM_ITEMS,
            GameTransition::ReinforceArm { arm_idx, is_once } => {
                let Some(&cur_lv) = state.arm_reinforce_levels.get(*arm_idx) else {
                    return false;
                };
                let (up_lv, cost) = arm_reinforce_cost(cur_lv, *is_once);
                up_lv > 0 && state.copper >= cost
            }
            GameTransition::WashArm { arm_idx, use_gold } => {
                if *arm_idx >= state.arm_reinforce_levels.len() {
                    return false;
                }
                if *use_gold {
                    state.gold >= ARM_WASH_GOLD_COST
                } else {
                    state.wash_stone_count >= 1 || state.tower_coin >= ARM_WASH_TOWER_COST
                }
            }
            GameTransition::ReplaceArmWash { arm_idx } => state
                .arm_has_pending_wash
                .get(*arm_idx)
                .copied()
                .unwrap_or(false),
            GameTransition::ToggleGodArmLock { .. } | GameTransition::OpenTmTreasureBox => true,
            GameTransition::ExploreSoul { use_gold } => {
                if *use_gold {
                    state.gold >= EXPLORE_SOUL_GOLD_COST
                } else {
                    state.copper >= EXPLORE_SOUL_COPPER_COST
                }
            }
            GameTransition::UpgradePetStage1 => {
                !state.has_pet_stage1 && state.copper >= PET_UPGRADE_STAGE1_COPPER
            }
            GameTransition::SummonAndLockHero { .. } => state.summoned_heroes < MAX_SUMMONED_HEROES,
            GameTransition::DecomposeSummonedHero => state.summoned_heroes > 0,
            GameTransition::InlayProtagonistPill => state.pill_inlays_done < 8,
            GameTransition::AdvanceLogicalDay { days } => *days > 0,
            GameTransition::GameplayEngineRoundtripSync
            | GameTransition::VerifyStorageRoundtrip => true,
        }
    }

    fn apply(mut state: Self::State, transition: &Self::Transition) -> Self::State {
        state.now_ts = state.now_ts.saturating_add(1);
        match transition {
            GameTransition::GrantCurrency {
                currency_idx,
                amount,
            } => {
                let cty = TRACKED_CURRENCIES[usize::from(*currency_idx)];
                if let Some(bal) = state.balance_of(cty) {
                    state.set_balance(cty, bal.saturating_add(*amount));
                }
            }
            GameTransition::SpendCurrency {
                currency_idx,
                amount,
            } => {
                let cty = TRACKED_CURRENCIES[usize::from(*currency_idx)];
                if let Some(bal) = state.balance_of(cty) {
                    state.set_balance(cty, bal.saturating_sub(*amount));
                }
            }
            GameTransition::ExpandBagByGold { bag_idx, steps } => {
                let bt = EXPANDABLE_BAGS[usize::from(*bag_idx)];
                let cur_times = state.bag_open_times[&bt];
                let step_size = bt.buy_storage_step().expect("expandable bag step");
                let cost = bag_expand_gold_cost(cur_times, *steps);
                state.gold -= cost;
                *state.bag_open_times.get_mut(&bt).unwrap() += *steps;
                *state.bag_max_grids.get_mut(&bt).unwrap() += step_size.saturating_mul(*steps);
            }
            GameTransition::GrantConsumable { count } => {
                state.consumable_count = state.consumable_count.saturating_add(*count);
            }
            GameTransition::UseConsumableItem { count } => {
                state.consumable_count -= *count;
                state.daily_used_consumables = state.daily_used_consumables.saturating_add(*count);
                let gained = CONSUMABLE_COPPER_PER_ITEM.saturating_mul(u64::from(*count));
                state.set_balance(CurrencyType::Copper, state.copper.saturating_add(gained));
            }
            GameTransition::GrantWashStones { count } => {
                state.wash_stone_count = state.wash_stone_count.saturating_add(*count);
            }
            GameTransition::GrantArmItem => {
                state.arm_reinforce_levels.push(1);
                state.arm_has_pending_wash.push(false);
            }
            GameTransition::ReinforceArm { arm_idx, is_once } => {
                let cur_lv = state.arm_reinforce_levels[*arm_idx];
                let (up_lv, cost) = arm_reinforce_cost(cur_lv, *is_once);
                state.copper -= cost;
                state.arm_reinforce_levels[*arm_idx] = cur_lv + up_lv;
            }
            GameTransition::WashArm { arm_idx, use_gold } => {
                if *use_gold {
                    state.gold -= ARM_WASH_GOLD_COST;
                } else if state.wash_stone_count >= 1 {
                    state.wash_stone_count -= 1;
                } else {
                    state.tower_coin -= ARM_WASH_TOWER_COST;
                }
                state.arm_has_pending_wash[*arm_idx] = true;
            }
            GameTransition::ReplaceArmWash { arm_idx } => {
                state.arm_has_pending_wash[*arm_idx] = false;
            }
            GameTransition::ToggleGodArmLock { .. } => {
                state.has_godarm = true;
            }
            GameTransition::ExploreSoul { use_gold } => {
                if *use_gold {
                    state.gold -= EXPLORE_SOUL_GOLD_COST;
                } else {
                    state.copper -= EXPLORE_SOUL_COPPER_COST;
                }
            }
            GameTransition::UpgradePetStage1 => {
                state.copper -= PET_UPGRADE_STAGE1_COPPER;
                state.has_pet_stage1 = true;
            }
            GameTransition::SummonAndLockHero { .. } => {
                state.summoned_heroes += 1;
            }
            GameTransition::DecomposeSummonedHero => {
                state.summoned_heroes -= 1;
            }
            GameTransition::InlayProtagonistPill => {
                state.pill_inlays_done += 1;
            }
            GameTransition::OpenTmTreasureBox => {}
            GameTransition::AdvanceLogicalDay { days } => {
                state.now_ts = state.now_ts.saturating_add(u64::from(*days) * 86_400);
                let clock = LogicalClock::from_unix_ts(state.now_ts);
                let new_day = clock.logical_day();
                if new_day > state.logical_day {
                    state.logical_day = new_day;
                    state.daily_used_consumables = 0;
                }
            }
            GameTransition::GameplayEngineRoundtripSync => {
                // `profile_to_gameplay_state` clamps copper to `GameplayPlayer::COPPER_CAP` (2_000_000_000).
                state.copper = state.copper.min(GameplayPlayer::COPPER_CAP as u64);
            }
            GameTransition::VerifyStorageRoundtrip => {}
        }
        state
    }
}

/// Shadow client state maintained strictly via incremental delta updates
/// (`BagDelta` + `to_vnsg2_user_update()`), verified against full `wire_vnsg2`
/// snapshots (`to_vnsg2_bag_info()` + `to_vnsg2_get_user()`) after every step.
struct ShadowClientProfile {
    bag_items_by_gid: BTreeMap<u32, BagItem>,
    grid_max_num: BTreeMap<BagType, u32>,
    user_update_fields: BTreeMap<String, JsonValue>,
}

impl ShadowClientProfile {
    fn from_profile(profile: &PlayerProfile) -> Self {
        let mut bag_items_by_gid = BTreeMap::new();
        for sub in profile.inventory.bags.values() {
            for (&gid, item) in sub {
                bag_items_by_gid.insert(gid, item.clone());
            }
        }
        let mut grid_max_num = BTreeMap::new();
        for bt in BagType::ALL {
            grid_max_num.insert(
                bt,
                profile
                    .inventory
                    .grid_max_num
                    .get(&bt)
                    .copied()
                    .unwrap_or_else(|| bt.default_max_grids()),
            );
        }
        let user_update_fields = match profile.to_vnsg2_user_update() {
            JsonValue::Object(m) => m,
            _ => BTreeMap::new(),
        };
        Self {
            bag_items_by_gid,
            grid_max_num,
            user_update_fields,
        }
    }

    fn apply_bag_delta(&mut self, delta: &BagDelta) {
        for &gid in &delta.removed_gids {
            self.bag_items_by_gid.remove(&gid);
        }
        for (&gid, item) in &delta.upserted {
            if item.item_num == 0 {
                self.bag_items_by_gid.remove(&gid);
            } else {
                self.bag_items_by_gid.insert(gid, item.clone());
            }
        }
    }

    fn apply_grid_expand(&mut self, bt: BagType, new_max_grids: u32) {
        self.grid_max_num.insert(bt, new_max_grids);
    }

    fn apply_user_update_delta(&mut self, update: JsonValue) {
        if let JsonValue::Object(m) = update {
            for (k, v) in m {
                self.user_update_fields.insert(k, v);
            }
        }
    }

    fn assert_matches_full_wire_snapshot(&self, profile: &PlayerProfile) {
        // 1. Verify bag delta mirror matches full `inventory.to_vnsg2_bag_info()` snapshot
        let full_bag = profile.inventory.to_vnsg2_bag_info();
        let full_bag_obj = full_bag.as_object().expect("bagInfo must be object");

        let wire_grid_max = full_bag_obj
            .get("gridMaxNum")
            .and_then(JsonValue::as_object)
            .expect("bagInfo.gridMaxNum");
        for bt in EXPANDABLE_BAGS {
            let expected = self.grid_max_num[&bt];
            let actual = wire_grid_max
                .get(bt.vnsg2_key())
                .and_then(JsonValue::as_u64)
                .unwrap_or(0) as u32;
            assert_eq!(
                actual, expected,
                "ShadowClientProfile gridMaxNum drift on {:?}",
                bt
            );
        }

        let mut wire_item_count = 0usize;
        for bt in BagType::ALL {
            if bt == BagType::WareHouse {
                continue;
            }
            if let Some(sub_obj) = full_bag_obj
                .get(bt.vnsg2_key())
                .and_then(JsonValue::as_object)
            {
                for (gid_str, wire_item) in sub_obj {
                    let gid: u32 = gid_str.parse().expect("numeric gid key");
                    wire_item_count += 1;
                    let shadow_item = self.bag_items_by_gid.get(&gid).unwrap_or_else(|| {
                        panic!("wire snapshot has gid={gid} missing from ShadowClientProfile")
                    });
                    assert_eq!(
                        wire_item.to_json_string(),
                        shadow_item.to_wire_json().to_json_string(),
                        "ShadowClientProfile item wire mismatch at gid={gid}"
                    );
                }
            }
        }
        let shadow_non_wh_count = self
            .bag_items_by_gid
            .keys()
            .filter(|&&gid| BagType::from_gid(gid) != Some(BagType::WareHouse))
            .count();
        assert_eq!(
            wire_item_count, shadow_non_wh_count,
            "ShadowClientProfile item count drift vs full wire_vnsg2 bagInfo"
        );

        // 2. Verify user_update delta mirror matches full `to_vnsg2_get_user()` snapshot
        let full_user = profile.to_vnsg2_get_user();
        let full_user_obj = full_user.as_object().expect("getUser must be object");
        for key in [
            "gold_num",
            "silver_num",
            "tower_num",
            "prestige_num",
            "arena_coin",
            "soul_num",
            "level",
            "vip",
            "fight_force",
        ] {
            if let Some(full_val) = full_user_obj.get(key) {
                assert_eq!(
                    self.user_update_fields.get(key),
                    Some(full_val),
                    "ShadowClientProfile user delta drift vs full getUser on key '{key}'"
                );
            }
        }
    }
}

pub struct SansIoGameplaySut {
    profile: PlayerProfile,
    tm_profile: PlayerProfile,
    tm_shadow: ShadowClientProfile,
    engine: GameplayEngine,
    shadow: ShadowClientProfile,
    arm_item_ids: Vec<u64>,
    godarm_item_id: Option<u64>,
    summoned_hids: Vec<u64>,
    now_ts: u64,
}

impl StateMachineTest for SansIoGameplaySut {
    type SystemUnderTest = Self;
    type Reference = GameplayRefMachine;

    fn init_test(ref_state: &AccountingModel) -> Self::SystemUnderTest {
        let profile = make_initial_profile(
            ref_state.initial_gold,
            ref_state.initial_copper,
            ref_state.initial_tower_coin,
        );
        let mut tm_profile = make_initial_profile(
            ref_state.initial_gold,
            ref_state.initial_copper,
            ref_state.initial_tower_coin,
        );
        tm_profile
            .va_config
            .insert("is_tm_profile".into(), JsonValue::Bool(true));
        let mut engine = GameplayEngine::new(0x5042_545F_5355_5401);
        engine.register_player(profile_to_gameplay_state(&profile));
        engine.register_player(profile_to_gameplay_state_with_realm(
            &tm_profile,
            None,
            true,
        ));
        let shadow = ShadowClientProfile::from_profile(&profile);
        let tm_shadow = ShadowClientProfile::from_profile(&tm_profile);
        Self {
            profile,
            tm_profile,
            tm_shadow,
            engine,
            shadow,
            arm_item_ids: Vec::new(),
            godarm_item_id: None,
            summoned_hids: Vec::new(),
            now_ts: ref_state.now_ts,
        }
    }

    fn apply(
        mut sut: Self::SystemUnderTest,
        _ref_state: &AccountingModel,
        transition: GameTransition,
    ) -> Self::SystemUnderTest {
        sut.now_ts = sut.now_ts.saturating_add(1);
        let now_ts = sut.now_ts;

        match transition {
            GameTransition::GrantCurrency {
                currency_idx,
                amount,
            } => {
                let cty = TRACKED_CURRENCIES[usize::from(currency_idx)];
                sut.profile.grant_currency(cty, amount, now_ts);
                sut.shadow
                    .apply_user_update_delta(sut.profile.to_vnsg2_user_update());
            }
            GameTransition::SpendCurrency {
                currency_idx,
                amount,
            } => {
                let cty = TRACKED_CURRENCIES[usize::from(currency_idx)];
                sut.profile
                    .consume_currency(cty, amount, now_ts)
                    .expect("precondition guarantees sufficient balance");
                sut.shadow
                    .apply_user_update_delta(sut.profile.to_vnsg2_user_update());
            }
            GameTransition::ExpandBagByGold { bag_idx, steps } => {
                let bt = EXPANDABLE_BAGS[usize::from(bag_idx)];
                let outcome = sut
                    .profile
                    .open_bag_grid_by_gold(bt, steps, now_ts)
                    .expect("precondition guarantees valid bag expand");
                sut.shadow.apply_bag_delta(&outcome.bag_deltas);
                sut.shadow.apply_grid_expand(bt, outcome.new_max_grids);
                sut.shadow
                    .apply_user_update_delta(sut.profile.to_vnsg2_user_update());
            }
            GameTransition::GrantConsumable { count } => {
                let (_, delta) = sut
                    .profile
                    .add_item_with_delta(CONSUMABLE_TID, count, now_ts)
                    .expect("add consumable");
                sut.shadow.apply_bag_delta(&delta);
            }
            GameTransition::UseConsumableItem { count } => {
                let gid = sut
                    .profile
                    .inventory
                    .bags
                    .get(&BagType::Item)
                    .and_then(|sub| {
                        sub.values()
                            .find(|it| {
                                it.item_template_id == CONSUMABLE_TID && it.item_num >= count
                            })
                            .map(|it| it.gid)
                    })
                    .expect("precondition guarantees consumable stack");
                let outcome = sut
                    .profile
                    .use_item(
                        gid,
                        count,
                        UseItemEffect::GrantCurrency {
                            currency: CurrencyType::Copper,
                            amount_per_item: CONSUMABLE_COPPER_PER_ITEM,
                        },
                        now_ts,
                    )
                    .expect("use_item must succeed");
                let mut delta = BagDelta::new();
                if outcome.remaining_in_grid == 0 {
                    delta.record_remove(gid);
                } else if let Some(updated) = sut.profile.inventory.get_by_gid(gid).cloned() {
                    delta.record_item(updated);
                }
                delta.record_items(outcome.granted_items);
                sut.shadow.apply_bag_delta(&delta);
                sut.shadow
                    .apply_user_update_delta(sut.profile.to_vnsg2_user_update());
            }
            GameTransition::GrantWashStones { count } => {
                let (_, delta) = sut
                    .profile
                    .add_item_with_delta(WASH_STONE_TID, count, now_ts)
                    .expect("add wash stones");
                sut.shadow.apply_bag_delta(&delta);
            }
            GameTransition::GrantArmItem => {
                let arm_tid = authentic_arm_template_id();
                let (items, delta) = sut
                    .profile
                    .add_item_with_delta(arm_tid, 1, now_ts)
                    .expect("add authentic arm");
                assert_eq!(items.len(), 1);
                sut.arm_item_ids.push(items[0].item_id);
                sut.shadow.apply_bag_delta(&delta);
            }
            GameTransition::ReinforceArm { arm_idx, is_once } => {
                let item_id = sut.arm_item_ids[arm_idx];
                let outcome = sut
                    .profile
                    .reinforce_arm_vnsg2(item_id, is_once, now_ts)
                    .expect("reinforce_arm_vnsg2 must succeed");
                sut.shadow.apply_bag_delta(&outcome.bag_deltas);
                sut.shadow
                    .apply_user_update_delta(sut.profile.to_vnsg2_user_update());
            }
            GameTransition::WashArm { arm_idx, use_gold } => {
                let item_id = sut.arm_item_ids[arm_idx];
                let (_, _, delta) = sut
                    .profile
                    .arm_wash(item_id, false, 0, use_gold, now_ts)
                    .expect("arm_wash roll must succeed");
                sut.shadow.apply_bag_delta(&delta);
                sut.shadow
                    .apply_user_update_delta(sut.profile.to_vnsg2_user_update());
            }
            GameTransition::ReplaceArmWash { arm_idx } => {
                let item_id = sut.arm_item_ids[arm_idx];
                let (_, _, delta) = sut
                    .profile
                    .arm_wash(item_id, true, 0, false, now_ts)
                    .expect("arm_wash replace must succeed");
                sut.shadow.apply_bag_delta(&delta);
                sut.shadow
                    .apply_user_update_delta(sut.profile.to_vnsg2_user_update());
            }
            GameTransition::ToggleGodArmLock { locked } => {
                let item_id = if let Some(id) = sut.godarm_item_id {
                    id
                } else {
                    let (items, add_delta) = sut
                        .profile
                        .add_item_with_delta(GODARM_TID, 1, now_ts)
                        .expect("add godarm");
                    sut.shadow.apply_bag_delta(&add_delta);
                    let id = items[0].item_id;
                    sut.godarm_item_id = Some(id);
                    id
                };
                let delta = sut
                    .profile
                    .godarm_set_lock(item_id, locked)
                    .expect("godarm_set_lock");
                sut.shadow.apply_bag_delta(&delta);
            }
            GameTransition::ExploreSoul { use_gold } => {
                let outcome = sut
                    .profile
                    .explore_soul(1, false, use_gold, now_ts)
                    .expect("explore_soul");
                sut.shadow.apply_bag_delta(&outcome.bag_deltas);
                sut.shadow
                    .apply_user_update_delta(sut.profile.to_vnsg2_user_update());
            }
            GameTransition::UpgradePetStage1 => {
                let (pet_items, pet_delta) = sut
                    .profile
                    .add_item_with_delta(PET_TID, 1, now_ts)
                    .expect("add pet");
                sut.shadow.apply_bag_delta(&pet_delta);
                let (_, soul_delta) = sut
                    .profile
                    .add_item_with_delta(PET_SOUL_TID, 100, now_ts)
                    .expect("add pet souls");
                sut.shadow.apply_bag_delta(&soul_delta);
                let (next_prog, up_delta) = sut
                    .profile
                    .upgrade_pet_vnsg2(pet_items[0].item_id, now_ts)
                    .expect("upgrade_pet_vnsg2");
                assert_eq!(next_prog, 2);
                sut.shadow.apply_bag_delta(&up_delta);
                sut.shadow
                    .apply_user_update_delta(sut.profile.to_vnsg2_user_update());
            }
            GameTransition::SummonAndLockHero { locked } => {
                let hid = sut
                    .profile
                    .summon_hero(SUMMON_HERO_HTID, 1)
                    .expect("summon_hero");
                sut.profile
                    .set_hero_lock(hid, locked)
                    .expect("set_hero_lock");
                sut.summoned_hids.push(hid);
                sut.shadow
                    .apply_user_update_delta(sut.profile.to_vnsg2_user_update());
            }
            GameTransition::DecomposeSummonedHero => {
                let hid = sut
                    .summoned_hids
                    .pop()
                    .expect("precondition guarantees hid");
                // Ensure unlocked before decomposing
                sut.profile.set_hero_lock(hid, false).expect("unlock hero");
                let _preview = sut
                    .profile
                    .refinery_decompose(RefineryDecomposeKind::Heroes, &[hid], true, now_ts)
                    .expect("refinery preview");
                assert!(
                    sut.profile.heroes.contains_key(&hid),
                    "refinery preview_only must not mutate hero roster"
                );
                let outcome = sut
                    .profile
                    .refinery_decompose(RefineryDecomposeKind::Heroes, &[hid], false, now_ts)
                    .expect("refinery decompose");
                assert_eq!(outcome.removed_hids, vec![hid]);
                assert!(!sut.profile.heroes.contains_key(&hid));
                sut.shadow.apply_bag_delta(&outcome.bag_deltas);
                sut.shadow
                    .apply_user_update_delta(sut.profile.to_vnsg2_user_update());
            }
            GameTransition::InlayProtagonistPill => {
                let protag_hid = sut.profile.protagonist_hid;
                let (_, _, cfg_id, _, cur_map) =
                    sut.profile.heroes[&protag_hid].normalized_pill_view();
                let costs = gserver_player::models::pill_config_cost_items(cfg_id);
                if let Some((idx, &(pill_tid, req_cnt))) = costs
                    .iter()
                    .enumerate()
                    .find(|(i, _)| !cur_map.contains_key(&(i + 1).to_string()))
                {
                    let (_, add_delta) = sut
                        .profile
                        .add_item_with_delta(pill_tid, req_cnt, now_ts)
                        .expect("grant pill item");
                    sut.shadow.apply_bag_delta(&add_delta);
                    let (_, _, inlay_delta) = sut
                        .profile
                        .hero_pill_inlay(protag_hid, Some((idx + 1) as u32), now_ts)
                        .expect("hero_pill_inlay");
                    sut.shadow.apply_bag_delta(&inlay_delta);
                } else {
                    // All slots filled -> promote to next level via `req_pos = None`
                    let next_cfg_id = (cfg_id + 1).min(35);
                    let next_costs = gserver_player::models::pill_config_cost_items(next_cfg_id);
                    if let Some(&(pill_tid, req_cnt)) = next_costs.first() {
                        let (_, add_delta) = sut
                            .profile
                            .add_item_with_delta(pill_tid, req_cnt, now_ts)
                            .expect("grant next-level pill item");
                        sut.shadow.apply_bag_delta(&add_delta);
                    }
                    let (_, _, inlay_delta) = sut
                        .profile
                        .hero_pill_inlay(protag_hid, None, now_ts)
                        .expect("hero_pill_inlay advance");
                    sut.shadow.apply_bag_delta(&inlay_delta);
                }
                sut.shadow
                    .apply_user_update_delta(sut.profile.to_vnsg2_user_update());
            }
            GameTransition::OpenTmTreasureBox => {
                let (_, add_delta) = sut
                    .tm_profile
                    .add_item_with_delta(TM_BOX_1_TID, 1, now_ts)
                    .expect("grant tm box");
                sut.tm_shadow.apply_bag_delta(&add_delta);
                let out = sut
                    .tm_profile
                    .open_tm_treasure_box(1, Some(1), now_ts)
                    .expect("open_tm_treasure_box");
                sut.tm_shadow.apply_bag_delta(&out.bag_deltas);
                sut.tm_shadow
                    .apply_user_update_delta(sut.tm_profile.to_vnsg2_user_update());
                let info = sut.tm_profile.get_tm_treasure_box_info();
                assert!(info.as_array().is_some_and(|a| a.len() == 4));
                sut.tm_shadow
                    .assert_matches_full_wire_snapshot(&sut.tm_profile);
            }
            GameTransition::AdvanceLogicalDay { days } => {
                sut.now_ts = sut.now_ts.saturating_add(u64::from(days) * 86_400);
                let clock = LogicalClock::from_unix_ts(sut.now_ts);
                let ts = clock.now_unix_ts();
                let rolled = sut.profile.rollover_daily_at(clock);
                assert!(
                    rolled,
                    "advancing by {days} days must trigger UTC+7 rollover"
                );
                // Daily-rollover idempotency invariant: second rollover on same logical day MUST be a no-op
                let rolled_again = sut.profile.rollover_daily_at(clock);
                assert!(
                    !rolled_again,
                    "daily rollover must be strictly idempotent within the same UTC+7 logical day"
                );
                // Roll over BOTH Mainline and Time Machine GameplayEngine subsystems
                let _main_pushes = sut.engine.rollover_player_daily(TEST_UID, false, ts);
                let _tm_pushes = sut.engine.rollover_player_daily(TEST_UID, true, ts);
                sut.shadow
                    .apply_user_update_delta(sut.profile.to_vnsg2_user_update());
            }
            GameTransition::GameplayEngineRoundtripSync => {
                let gp = profile_to_gameplay_state(&sut.profile);
                sut.engine.register_player(gp);
                import_gameplay_engines_from_profile(&mut sut.engine, &sut.profile);

                let req = RpcRequest::new("dailytask.getInfo", Vec::<DtoValue>::new(), 1);
                let out = sut.engine.dispatch(TEST_UID, &req, now_ts);
                assert_eq!(out.response.err, "ok");

                let updated_gp = sut.engine.players[&TEST_UID].clone();
                sync_gameplay_back_to_profile(&updated_gp, &mut sut.profile, now_ts);
                export_gameplay_engines_to_profile(&sut.engine, TEST_UID, &mut sut.profile);
                sut.shadow
                    .apply_user_update_delta(sut.profile.to_vnsg2_user_update());
            }
            GameTransition::VerifyStorageRoundtrip => {
                let raw = sut.profile.to_storage_json_string();
                let parsed = JsonValue::parse(&raw).expect("valid storage JSON");
                let decoded = PlayerProfile::from_storage_json(&parsed).expect("from_storage_json");
                assert_eq!(
                    decoded.to_storage_json_string(),
                    raw,
                    "storage_serde roundtrip produced non-identical JSON"
                );
                assert_eq!(
                    decoded.to_vnsg2_get_user().to_json_string(),
                    sut.profile.to_vnsg2_get_user().to_json_string(),
                    "storage_serde roundtrip changed wire getUser view"
                );
            }
        }

        sut
    }

    fn check_invariants(sut: &Self::SystemUnderTest, ref_state: &AccountingModel) {
        // 1. Currency safety & accounting parity
        for &cty in &TRACKED_CURRENCIES {
            let bal = sut.profile.currency(cty);
            assert!(
                bal <= MAX_LUA_SAFE_INT,
                "currency {cty:?} exceeded MAX_LUA_SAFE_INT: {bal}"
            );
            if let Some(expected) = ref_state.balance_of(cty) {
                assert_eq!(bal, expected, "currency {cty:?} accounting drift");
            }
        }

        // 2. Bag capacity & open_times invariants
        for bt in EXPANDABLE_BAGS {
            let actual_open = sut
                .profile
                .inventory
                .grid_open_times
                .get(&bt)
                .copied()
                .unwrap_or(0);
            let actual_max = sut
                .profile
                .inventory
                .grid_max_num
                .get(&bt)
                .copied()
                .unwrap_or_else(|| bt.default_max_grids());
            assert_eq!(actual_open, ref_state.bag_open_times[&bt]);
            assert_eq!(actual_max, ref_state.bag_max_grids[&bt]);
            let used = sut.profile.inventory.bags.get(&bt).map_or(0, BTreeMap::len) as u32;
            assert!(
                used <= actual_max,
                "bag {bt:?} used slots ({used}) exceeded grid_max_num ({actual_max})"
            );
        }

        // 3. Item count, hero roster, & daily rollover invariants
        assert_eq!(
            sut.profile.inventory.count_by_template(CONSUMABLE_TID) as u32,
            ref_state.consumable_count,
            "consumable stock drift"
        );
        assert_eq!(
            sut.profile.inventory.count_by_template(WASH_STONE_TID) as u32,
            ref_state.wash_stone_count,
            "wash stone stock drift"
        );
        assert_eq!(
            sut.profile.last_daily_reset_day(),
            ref_state.logical_day,
            "UTC+7 logical day mismatch"
        );
        assert_eq!(
            sut.profile
                .inventory
                .daily_use
                .get(&CONSUMABLE_TID)
                .copied()
                .unwrap_or(0),
            ref_state.daily_used_consumables,
            "daily_use counter mismatch"
        );

        // 4. `squad_calc` Fight Force parity
        let mut fc_check = sut.profile.clone();
        fc_check.recalculate_fight_force();
        assert_eq!(
            fc_check.fc, sut.profile.fc,
            "squad_calc fight_force drift: stored={} recalculated={}",
            sut.profile.fc, fc_check.fc
        );
        assert!(
            sut.profile.fc <= MAX_LUA_SAFE_INT,
            "fight_force exceeded MAX_LUA_SAFE_INT"
        );

        // 5. ShadowClientProfile delta vs wire_vnsg2 full snapshot parity
        sut.shadow.assert_matches_full_wire_snapshot(&sut.profile);

        // 6. `wire_codec` AMF3 <-> DtoValue <-> PlayerJson roundtrip & idempotency integrity
        let user_update = sut.profile.to_vnsg2_user_update();
        let amf_direct = player_json_to_amf3(&user_update);
        let roundtrip_direct = amf3_to_player_json(&amf_direct);
        let dto = player_json_to_dto(&user_update);
        let amf_via_dto = dto_to_amf3(&dto, false);
        let dto_back = amf3_to_dto(&amf_via_dto);
        let json_via_dto = dto_to_player_json(&dto_back);
        assert_eq!(
            amf_direct, amf_via_dto,
            "wire_codec direct vs dto->amf3 encoding mismatch"
        );
        assert_eq!(
            roundtrip_direct.to_json_string(),
            json_via_dto.to_json_string(),
            "wire_codec amf3->player_json vs amf3->dto->player_json mismatch"
        );
        assert_eq!(
            player_json_to_amf3(&roundtrip_direct),
            amf_direct,
            "wire_codec player_json <-> amf3 must be strictly idempotent"
        );
        for key in [
            "gold_num",
            "silver_num",
            "tower_num",
            "fight_force",
            "level",
            "vip",
        ] {
            assert_eq!(
                roundtrip_direct.get(key).and_then(JsonValue::as_u64),
                user_update.get(key).and_then(JsonValue::as_u64),
                "wire_codec scalar drift on key '{key}'"
            );
        }

        // 7. Bidirectional state_sync non-drift check (on a clone so we don't mutate SUT)
        let gp = profile_to_gameplay_state(&sut.profile);
        assert_eq!(gp.gold as u64, sut.profile.currency(CurrencyType::Gold));
        assert_eq!(gp.tower_num, sut.profile.currency(CurrencyType::TowerCoin));
        let mut synced_clone = sut.profile.clone();
        sync_gameplay_back_to_profile(&gp, &mut synced_clone, sut.now_ts);
        assert_eq!(
            synced_clone.currency(CurrencyType::Gold),
            sut.profile.currency(CurrencyType::Gold)
        );
        assert_eq!(
            synced_clone.currency(CurrencyType::TowerCoin),
            sut.profile.currency(CurrencyType::TowerCoin)
        );
        assert_eq!(synced_clone.heroes.len(), sut.profile.heroes.len());

        // 8. storage_serde lossless roundtrip parity on every step
        let raw_storage = sut.profile.to_storage_json_string();
        let parsed = JsonValue::parse(&raw_storage).expect("storage JSON must parse");
        let decoded =
            PlayerProfile::from_storage_json(&parsed).expect("from_storage_json must succeed");
        assert_eq!(
            decoded.to_storage_json_string(),
            raw_storage,
            "storage_serde roundtrip drift"
        );
    }
}

prop_state_machine! {
    #![proptest_config(ProptestConfig {
        cases: 40,
        max_shrink_iters: 256,
        failure_persistence: None,
        ..ProptestConfig::default()
    })]

    #[test]
    fn verify_mutations_and_state_sync_parity(sequential 1..35 => SansIoGameplaySut);
}
