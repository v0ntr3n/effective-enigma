mod bag_expand;
mod forge_furnace;
mod forge_godarm;
mod hero_pill;
mod hero_roster;
mod inventory_use;
mod refinery;
pub(crate) mod tm_treasure_box;

use std::collections::BTreeMap;

use crate::bag::{classify_template_id, BagDelta, BagItem, BagType, ItemClass};
use crate::error::{PlayerError, Result};
use crate::json::JsonValue;
use crate::models::{CurrencyType, HeroInstance, PlayerProfile, MAX_LUA_SAFE_INT};

pub use forge_furnace::{
    ArmReinforceOutcome, ArmReinforceStep, ArmUpgradeOutcome, AwakeUpgradeOutcome,
    ExploreSoulOutcome, GodArmAction, SpiritReinforceOutcome, TreasureReinforceOutcome,
    TreasureUpgradeOutcome,
};
pub use hero_roster::{HeroEvolveVnsg2Outcome, HeroLevelUpOutcome, HeroLevelUpVnsg2Outcome};
pub use inventory_use::{
    BagExpandOutcome, ComposeHeroOutcome, ComposeItemOutcome, OpenBoxOutcome, RefinerySellKind,
    RefinerySellOutcome, SellBagEntry, SellBagOutcome, UseBagItemOutcome, UseItemEffect,
    UseItemOutcome,
};
pub use refinery::{RefineryDecomposeKind, RefineryOutcome, RefineryRebornKind};

/// Authentic `fashion.db::fashion` single-level strengthen cost (`cur_lv -> cur_lv + 1`):
/// returns `(fashion_essence_10015_qty, copper_cost)` matching all 116 costumes (`Lv 1..=420`).
pub fn dress_level_cost(cur_lv: u32) -> (u32, u64) {
    let lv = cur_lv.max(1);
    let essence = match lv {
        1..=5 => 10,
        6..=10 => 20,
        11..=100 => ((lv - 1) / 10 + 1) * 20,
        _ => 220 + ((lv - 101) / 5) * 20,
    };
    (essence, u64::from(lv) * 5_000)
}

/// Exact cumulative `(fashion_essence_10015_qty, copper_cost)` refunded when reborning a dress
/// from `lv` back to Lv.1 — matches `dress_level_cost` 1:1 (zero minting invariant).
pub fn dress_reborn_refund(lv: u32) -> (u32, u64) {
    let mut essence = 0u32;
    let mut copper = 0u64;
    for l in 1..lv {
        let (e, c) = dress_level_cost(l);
        essence = essence.saturating_add(e);
        copper = copper.saturating_add(c);
    }
    (essence, copper)
}

pub(super) fn json_u64_flexible(v: &JsonValue) -> Option<u64> {
    v.as_u64()
        .or_else(|| v.as_str().and_then(|s| s.parse::<u64>().ok()))
}
#[inline]
pub(super) fn va_u64(it: &BagItem, key: &str, def: u64) -> u64 {
    it.va_item_text
        .get(key)
        .and_then(JsonValue::as_u64)
        .unwrap_or(def)
}

#[inline]
pub(super) fn va_u32(it: &BagItem, key: &str, def: u32) -> u32 {
    va_u64(it, key, u64::from(def)) as u32
}

pub(super) fn lookup_item_db_row(
    store: &gserver_data::GameDataStore,
    tid: u32,
    is_tm: bool,
) -> Option<&gserver_data::JsonValue> {
    let dir = store.export_dir()?;
    let id64 = u64::from(tid);
    const TM_FIRST: [(&str, &str); 12] = [
        ("timeMachine_item", "timeMachine_item_direct"),
        ("timeMachine_item", "timeMachine_item_normal"),
        ("timeMachine_item", "timeMachine_item_randgift"),
        ("timeMachine_hero", "timeMachine_item_soul"),
        ("item_normal", "item_normal"),
        ("item", "item_direct"),
        ("item", "item_normal"),
        ("item", "item_randgift"),
        ("item", "item_arm"),
        ("item", "item_treasure"),
        ("hunshi", "item_hunshi_fragment"),
        ("hunshi", "item_hunshi"),
    ];
    const MAIN_FIRST: [(&str, &str); 12] = [
        ("item_normal", "item_normal"),
        ("item", "item_direct"),
        ("item", "item_normal"),
        ("item", "item_randgift"),
        ("item", "item_arm"),
        ("item", "item_treasure"),
        ("hunshi", "item_hunshi_fragment"),
        ("hunshi", "item_hunshi"),
        ("timeMachine_item", "timeMachine_item_direct"),
        ("timeMachine_item", "timeMachine_item_normal"),
        ("timeMachine_item", "timeMachine_item_randgift"),
        ("timeMachine_hero", "timeMachine_item_soul"),
    ];
    let order = if is_tm { &TM_FIRST } else { &MAIN_FIRST };
    order
        .iter()
        .find_map(|&(db, tbl)| dir.get_row_by_id(db, tbl, id64))
}

pub(super) fn parse_db_u64(val: Option<&gserver_data::JsonValue>) -> Option<u64> {
    match val? {
        gserver_data::JsonValue::Int(n) if *n >= 0 => Some(*n as u64),
        gserver_data::JsonValue::Str(s) => s.trim().parse::<u64>().ok(),
        _ => None,
    }
}

pub(super) fn parse_db_reward_triplets(
    val: Option<&gserver_data::JsonValue>,
) -> Vec<(u32, u32, u64)> {
    let mut out = Vec::new();
    match val {
        Some(gserver_data::JsonValue::Array(arr)) => {
            for elem in arr {
                if let gserver_data::JsonValue::Array(trip) = elem {
                    if trip.len() >= 3 {
                        let (pt, tpl, amt) = (
                            parse_db_u64(trip.first()).unwrap_or(0) as u32,
                            parse_db_u64(trip.get(1)).unwrap_or(0) as u32,
                            parse_db_u64(trip.get(2)).unwrap_or(0),
                        );
                        if pt > 0 && amt > 0 {
                            out.push((pt, tpl, amt));
                        }
                    }
                }
            }
        }
        Some(gserver_data::JsonValue::Str(s)) => {
            for part in s.split("\\~").flat_map(|chunk| chunk.split(',')) {
                let segs: Vec<&str> = part.trim().split('|').collect();
                if segs.len() >= 3 {
                    if let (Ok(pt), Ok(id), Ok(am)) = (
                        segs[0].trim().parse::<u32>(),
                        segs[1].trim().parse::<u32>(),
                        segs[2].trim().parse::<u64>(),
                    ) {
                        if pt > 0 && am > 0 {
                            out.push((pt, id, am));
                        }
                    }
                }
            }
        }
        _ => {}
    }
    out
}

pub(super) fn default_sell_copper_per_unit(tid: u32, class: ItemClass) -> u64 {
    match class {
        ItemClass::Arm if tid >= 150_000 => 20_000,
        ItemClass::Arm if tid >= 130_000 => 10_000,
        ItemClass::Arm => 5_000,
        ItemClass::Treasure | ItemClass::Awake | ItemClass::Pet | ItemClass::GodArm => 10_000,
        ItemClass::GodAnimal
        | ItemClass::TopAnimal
        | ItemClass::SoulStone
        | ItemClass::SoulJade => 15_000,
        ItemClass::Spirit => 3_000,
        ItemClass::HeroFragment => 2_000,
        _ => 1_000,
    }
}

fn currency_to_price_type(c: CurrencyType) -> u32 {
    match c {
        CurrencyType::Copper => 1,
        CurrencyType::Gold => 2,
        CurrencyType::GoldBind => 3,
        CurrencyType::Prestige | CurrencyType::ArenaCoin => 9,
        CurrencyType::TowerCoin => 10,
        CurrencyType::Stone => 13,
        CurrencyType::Execution => 14,
        CurrencyType::HeroSoul => 15,
        CurrencyType::GuildPoint | CurrencyType::ClanContri => 17,
        CurrencyType::Energy => 18,
        CurrencyType::AwakeArmCoin | CurrencyType::JewelNum => 20,
        CurrencyType::PetCoin => 28,
        CurrencyType::GodarmCoin => 33,
        CurrencyType::GodanimalCoin => 34,
        CurrencyType::HeroLegendCoin => 39,
        CurrencyType::BrochureCoin => 46,
        CurrencyType::SpiritCoin => 56,
        CurrencyType::HunshixilianCoin => 89,
        _ => 1,
    }
}

pub(super) fn build_refinery_reward_views(
    currencies: &BTreeMap<CurrencyType, u64>,
    items: &BTreeMap<u32, u32>,
) -> (JsonValue, JsonValue) {
    let (mut dict, mut triplets) = (BTreeMap::new(), Vec::new());
    for (&c, &amt) in currencies {
        if amt == 0 {
            continue;
        }
        triplets.push(JsonValue::Array(vec![
            JsonValue::from(currency_to_price_type(c)),
            JsonValue::from(0u32),
            JsonValue::from(amt),
        ]));
        match c {
            CurrencyType::Copper => {
                dict.insert("silver".into(), JsonValue::from(amt));
                dict.insert("copper".into(), JsonValue::from(amt));
            }
            CurrencyType::HeroSoul => {
                dict.insert("soul".into(), JsonValue::from(amt));
                dict.insert("hero_soul".into(), JsonValue::from(amt));
            }
            CurrencyType::JewelNum | CurrencyType::AwakeArmCoin => {
                let prev = dict
                    .get("jewel")
                    .and_then(JsonValue::as_u64)
                    .unwrap_or(0)
                    .max(amt);
                dict.insert("jewel".into(), JsonValue::from(prev));
                dict.insert("awakeArm_coin".into(), JsonValue::from(prev));
            }
            other => {
                dict.insert(other.vnsg2_key().into(), JsonValue::from(amt));
            }
        }
    }
    let mut item_obj = BTreeMap::new();
    for (&tid, &cnt) in items {
        if cnt > 0 {
            item_obj.insert(tid.to_string(), JsonValue::from(cnt));
            triplets.push(JsonValue::Array(vec![
                JsonValue::from(4u32),
                JsonValue::from(tid),
                JsonValue::from(cnt),
            ]));
        }
    }
    dict.insert("item".into(), JsonValue::Object(item_obj));
    (JsonValue::Object(dict), JsonValue::Array(triplets))
}

pub(super) const EXP_PILLS: [(u32, u64); 4] = [
    (17_004, 10_000),
    (17_003, 5_000),
    (17_002, 1_500),
    (17_001, 300),
];

pub(super) fn split_exp_into_pills(mut exp: u64) -> BTreeMap<u32, u32> {
    let mut pills = BTreeMap::new();
    for (pill_tid, val) in EXP_PILLS {
        if exp >= val {
            pills.insert(pill_tid, (exp / val) as u32);
            exp %= val;
        }
    }
    if exp > 0 {
        *pills.entry(17_001).or_insert(0) += 1;
    }
    pills
}

impl PlayerProfile {
    #[inline]
    pub(crate) fn bump_revision(&mut self) {
        self.revision = self.revision.saturating_add(1);
    }

    fn sync_coupled_currency(
        &mut self,
        currency: CurrencyType,
        val: u64,
        now_ts: u64,
        is_consume: bool,
    ) {
        let coupled = match currency {
            CurrencyType::Prestige => Some(CurrencyType::ArenaCoin),
            CurrencyType::ArenaCoin => Some(CurrencyType::Prestige),
            CurrencyType::JewelNum => Some(CurrencyType::AwakeArmCoin),
            CurrencyType::AwakeArmCoin => Some(CurrencyType::JewelNum),
            CurrencyType::ClanContri => Some(CurrencyType::GuildPoint),
            CurrencyType::GuildPoint => Some(CurrencyType::ClanContri),
            CurrencyType::WorldCoin => Some(CurrencyType::WorldTeamCoin),
            CurrencyType::WorldTeamCoin => Some(CurrencyType::WorldCoin),
            _ => None,
        };
        if let Some(other) = coupled {
            self.currencies.insert(other, val);
        } else if currency == CurrencyType::Execution
            && (if is_consume {
                now_ts > 0
            } else {
                self.execution_time == 0
            })
        {
            self.execution_time = now_ts;
        } else if currency == CurrencyType::Energy
            && (if is_consume {
                now_ts > 0
            } else {
                self.energy_time == 0
            })
        {
            self.energy_time = now_ts;
        }
    }

    pub fn grant_currency(&mut self, currency: CurrencyType, amount: u64, now_ts: u64) -> u64 {
        let entry = self.currencies.entry(currency);
        *entry = entry.saturating_add(amount).min(MAX_LUA_SAFE_INT);
        let updated = *entry;
        self.sync_coupled_currency(currency, updated, now_ts, false);
        self.bump_revision();
        updated
    }

    pub fn consume_currency(
        &mut self,
        currency: CurrencyType,
        amount: u64,
        now_ts: u64,
    ) -> Result<u64> {
        let available = self.currency(currency);
        if available < amount {
            return Err(PlayerError::InsufficientCurrency {
                currency: currency.vnsg2_key(),
                available,
                required: amount,
            });
        }
        let next = available - amount;
        self.currencies.insert(currency, next);
        if currency == CurrencyType::Gold && amount > 0 {
            let prev = self
                .event_state
                .get("consume_gold_total")
                .and_then(JsonValue::as_u64)
                .unwrap_or(0);
            self.event_state.insert(
                "consume_gold_total".into(),
                JsonValue::from(prev.saturating_add(amount)),
            );
        }
        self.sync_coupled_currency(currency, next, now_ts, true);
        self.bump_revision();
        Ok(next)
    }

    pub fn tick_stamina_recovery(&mut self, now_ts: u64) {
        let mut changed = false;
        for (ct, interval, cap, is_exec) in [
            (CurrencyType::Execution, 360u64, 120u64, true),
            (CurrencyType::Energy, 900u64, 50u64, false),
        ] {
            let cur_val = self.currency(ct);
            let ts = if is_exec {
                &mut self.execution_time
            } else {
                &mut self.energy_time
            };
            if now_ts > *ts && *ts > 0 {
                if cur_val < cap {
                    let ticks = (now_ts - *ts) / interval;
                    if ticks > 0 {
                        let next_val = cur_val.saturating_add(ticks).min(cap);
                        self.currencies.insert(ct, next_val);
                        *ts = if next_val >= cap {
                            now_ts
                        } else {
                            *ts + ticks * interval
                        };
                        changed = true;
                    }
                } else {
                    *ts = now_ts;
                }
            }
        }
        if changed {
            self.bump_revision();
        }
    }

    pub(super) fn apply_player_exp_no_recalc(&mut self, exp_gain: u64) -> (u32, u32) {
        let old_lv = self.level;
        self.exp = self.exp.saturating_add(exp_gain);
        while self.level < 230 && self.exp >= u64::from(self.level) * 100 {
            self.exp -= u64::from(self.level) * 100;
            self.level += 1;
        }
        if let Some(protag) = self.heroes.get_mut(&self.protagonist_hid) {
            protag.level = self.level;
            protag.exp = self.exp;
        }
        (old_lv, self.level)
    }

    pub fn add_player_exp(&mut self, exp_gain: u64) -> (u32, u32) {
        let res = self.apply_player_exp_no_recalc(exp_gain);
        self.recalculate_fight_force();
        self.bump_revision();
        res
    }

    /// Adds cumulative protagonist EXP using authentic `level_up_exp.db` curve `id = 1`
    /// (`exp_curve_by_id(1)`), matching `PlayerState::add_exp_with_level_up` and Lua
    /// `HeroInfo:getExpInfo()` (`packs/pack_struct_02.lua`), without recalculating fight force.
    pub fn grant_authentic_exp_no_recalc(&mut self, exp_gain: u64) -> (u32, u32) {
        let old_lv = self.level.clamp(1, 200);
        self.level = old_lv;
        if let Some(curve) = gserver_data::exp_curve_by_id(1) {
            let max_exp = curve.total_exp_for_level(200);
            self.exp = self
                .exp
                .max(curve.total_exp_for_level(self.level))
                .saturating_add(exp_gain)
                .min(max_exp);
            self.level = curve.level_from_total_exp(self.exp, self.level).min(200);
            if self.level >= 200 {
                self.exp = max_exp;
            }
        } else {
            self.exp = self.exp.saturating_add(exp_gain);
        }
        if let Some(protag) = self.heroes.get_mut(&self.protagonist_hid) {
            protag.level = self.level;
            protag.exp = self.exp;
        }
        (old_lv, self.level)
    }

    /// Adds cumulative protagonist EXP using authentic `level_up_exp.db` curve `id = 1`,
    /// recalculates fight force on level-up, and bumps profile revision for SQLite persistence.
    pub fn grant_authentic_exp(&mut self, exp_gain: u64) -> (u32, u32) {
        let (old_lv, new_lv) = self.grant_authentic_exp_no_recalc(exp_gain);
        if new_lv != old_lv {
            self.recalculate_fight_force();
        }
        if exp_gain > 0 || new_lv != old_lv {
            self.bump_revision();
        }
        (old_lv, new_lv)
    }

    pub(super) fn bag_grid_usage(&self, bag_type: BagType) -> (u32, u32) {
        let max_grids = self
            .inventory
            .grid_max_num
            .get(&bag_type)
            .copied()
            .unwrap_or_else(|| bag_type.default_max_grids());
        let used = self
            .inventory
            .bags
            .get(&bag_type)
            .map_or(0, |m| m.len() as u32);
        (used, max_grids)
    }

    pub(super) fn ensure_bag_grid_capacity(&self, bag_type: BagType, add_count: u32) -> Result<()> {
        let (used, max_grids) = self.bag_grid_usage(bag_type);
        if used.saturating_add(add_count) > max_grids {
            return Err(PlayerError::BagFull {
                bag_type: bag_type.vnsg2_key(),
                max_grids,
            });
        }
        Ok(())
    }

    pub(super) fn resolve_bag_gid_by_id_or_gid(&self, item_id_or_gid: u64) -> Result<u32> {
        if let Some((_, item)) = self.inventory.get_by_item_id(item_id_or_gid) {
            return Ok(item.gid);
        }
        if let Ok(gid) = u32::try_from(item_id_or_gid) {
            if self.inventory.get_by_gid(gid).is_some() {
                return Ok(gid);
            }
        }
        Err(PlayerError::ItemNotFound(format!(
            "no bag item matching item_id_or_gid={item_id_or_gid}"
        )))
    }

    pub(super) fn validate_hero_removable(&self, hid: u64) -> Result<&HeroInstance> {
        let hero = self
            .heroes
            .get(&hid)
            .ok_or(PlayerError::HeroNotFound(hid))?;
        if hero.is_protagonist() {
            return Err(PlayerError::ProtagonistCannotBeRemoved { hid });
        }
        if hero.is_lock != 0 {
            return Err(PlayerError::ResourceLockedOrDeployed(format!(
                "hero hid={hid} is locked"
            )));
        }
        if self.formation.is_hero_deployed(hid) {
            return Err(PlayerError::ResourceLockedOrDeployed(format!(
                "hero hid={hid} is currently deployed in formation"
            )));
        }
        Ok(hero)
    }

    pub(super) fn apply_refinery_grants(
        &mut self,
        reward_currencies: &BTreeMap<CurrencyType, u64>,
        reward_items: &BTreeMap<u32, u32>,
        bag_deltas: &mut BagDelta,
        now_ts: u64,
    ) -> Result<()> {
        for (&ct, &amt) in reward_currencies {
            if amt > 0 {
                self.grant_currency(ct, amt, now_ts);
            }
        }
        for (&tid, &cnt) in reward_items {
            if cnt > 0 {
                bag_deltas.merge(self.add_item_with_delta(tid, cnt, now_ts)?.1);
            }
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(())
    }

    pub(super) fn find_item_mut_anywhere(&mut self, item_id: u64) -> Result<(&mut BagItem, bool)> {
        if let Some(it) = self
            .formation
            .iter_equipped_items_mut()
            .find(|it| it.item_id == item_id)
        {
            return Ok((it, false));
        }
        if let Some((_, it)) = self.inventory.get_mut_by_item_id(item_id) {
            return Ok((it, true));
        }
        Err(PlayerError::ItemNotFound(format!(
            "no equipped or bag item with item_id={item_id}"
        )))
    }

    pub fn peek_item_anywhere(&self, item_id: u64) -> Result<(BagItem, bool)> {
        if let Some(it) = self
            .formation
            .iter_equipped_items()
            .find(|it| it.item_id == item_id)
        {
            return Ok((it.clone(), false));
        }
        if let Some((_, it)) = self.inventory.get_by_item_id(item_id) {
            return Ok((it.clone(), true));
        }
        Err(PlayerError::ItemNotFound(format!(
            "no equipped or bag item with item_id={item_id}"
        )))
    }

    pub(super) fn require_item_class(
        &self,
        item_id: u64,
        expected: ItemClass,
        fn_name: &str,
    ) -> Result<BagItem> {
        let (snap, _) = self.peek_item_anywhere(item_id)?;
        let (class, _) = classify_template_id(snap.item_template_id)?;
        if class != expected {
            return Err(PlayerError::InvalidParameter(format!(
                "{fn_name} requires {expected:?} item, got {class:?}"
            )));
        }
        Ok(snap)
    }

    pub(super) fn mutate_item_and_finish<T>(
        &mut self,
        item_id: u64,
        bag_deltas: &mut BagDelta,
        f: impl FnOnce(&mut BagItem) -> T,
    ) -> Result<T> {
        let out = {
            let (it_mut, in_bag) = self.find_item_mut_anywhere(item_id)?;
            let res = f(it_mut);
            if in_bag {
                bag_deltas.record_item(it_mut.clone());
            }
            res
        };
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(out)
    }

    pub(super) fn step_item_field_with_copper(
        &mut self,
        item_id: u64,
        expected: ItemClass,
        fn_name: &str,
        key: &str,
        def_val: u32,
        copper_cost: u64,
        now_ts: u64,
    ) -> Result<(u32, BagDelta)> {
        self.require_item_class(item_id, expected, fn_name)?;
        self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
        let mut bag_deltas = BagDelta::new();
        let next = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let next = va_u32(it, key, def_val) + 1;
            it.va_item_text.insert(key.into(), JsonValue::from(next));
            next
        })?;
        Ok((next, bag_deltas))
    }

    #[allow(clippy::too_many_arguments)]
    pub(super) fn step_item_exp_with_copper(
        &mut self,
        item_id: u64,
        expected: ItemClass,
        fn_name: &str,
        num: u32,
        copper_per_step: u64,
        exp_key: &str,
        lv_key: &str,
        base_lv: u32,
        now_ts: u64,
    ) -> Result<(u32, u64, BagDelta)> {
        self.require_item_class(item_id, expected, fn_name)?;
        let steps = num.max(1);
        self.consume_currency(
            CurrencyType::Copper,
            u64::from(steps) * copper_per_step,
            now_ts,
        )?;
        let mut bag_deltas = BagDelta::new();
        let (new_lv, new_exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let cur_exp = if matches!(exp_key, "exp" | "reinforce_exp") {
                va_u64(it, "reinforce_exp", 0).max(va_u64(it, "exp", 0))
            } else {
                va_u64(it, exp_key, 0)
            };
            let next_exp = cur_exp.saturating_add(u64::from(steps) * 100);
            let next_lv = va_u32(it, lv_key, base_lv).max(base_lv + (next_exp / 100) as u32);
            if matches!(exp_key, "exp" | "reinforce_exp") {
                it.va_item_text
                    .insert("reinforce_exp".into(), JsonValue::from(next_exp));
                it.va_item_text
                    .insert("exp".into(), JsonValue::from(next_exp));
            } else {
                it.va_item_text
                    .insert(exp_key.into(), JsonValue::from(next_exp));
            }
            it.va_item_text
                .insert(lv_key.into(), JsonValue::from(next_lv));
            (next_lv, next_exp)
        })?;
        Ok((new_lv, new_exp, bag_deltas))
    }

    pub fn set_user_config(&mut self, key: impl Into<String>, value: JsonValue) -> Result<()> {
        let k = key.into();
        if k.is_empty() || k.len() > 128 {
            return Err(PlayerError::InvalidParameter(
                "vaConfig key must be 1..=128 bytes".into(),
            ));
        }
        if self.va_config.get(&k) == Some(&value) {
            return Ok(());
        }
        self.va_config.insert(k, value);
        self.bump_revision();
        Ok(())
    }

    pub fn remove_user_config(&mut self, key: &str) -> Option<JsonValue> {
        let removed = self.va_config.remove(key);
        if removed.is_some() {
            self.bump_revision();
        }
        removed
    }
}
