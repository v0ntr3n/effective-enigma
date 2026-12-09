use std::collections::{BTreeMap, BTreeSet};

use crate::bag::{classify_template_id, default_va_item_text, BagDelta, BagItem, BagType, ItemClass};
use crate::error::{PlayerError, Result};
use crate::formation::{is_valid_battle_grid_cell, EquipSlotType, DEFAULT_SQUAD_TO_GRID};
use crate::json::{jobj, JsonValue};
use crate::models::{
    is_authentic_item_pill_tid, normalize_pill_rank_and_level, pill_config_cost_items,
    pill_config_id_for_rank_level, pill_config_level_stone_cost, CurrencyType, HeroInstance,
    PlayerProfile, StarterItemSeed, MAX_LUA_SAFE_INT,
};
use crate::treasure_exp::{
    treasure_level_for_total_exp, treasure_provide_exp_and_copper, treasure_total_exp_for_level,
};

#[derive(Clone, Debug, PartialEq)]
pub enum UseItemEffect {
    NoOp,
    GrantCurrency { currency: CurrencyType, amount_per_item: u64 },
    AddPlayerExp { exp_per_item: u64 },
    SummonHero { htid: u32 },
    GrantItems { items_per_use: Vec<StarterItemSeed> },
}

#[derive(Clone, Debug, PartialEq)]
pub struct UseItemOutcome {
    pub consumed_template_id: u32,
    pub consumed_count: u32,
    pub remaining_in_grid: u32,
    pub daily_used_total: u32,
    pub summoned_hids: Vec<u64>,
    pub granted_items: Vec<BagItem>,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct HeroLevelUpOutcome {
    pub hid: u64,
    pub old_level: u32,
    pub new_level: u32,
    pub exp: u64,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct SellBagEntry {
    pub gid: u32,
    pub item_id: Option<u64>,
    pub num: Option<u32>,
}

fn json_u64_flexible(v: &JsonValue) -> Option<u64> {
    v.as_u64().or_else(|| v.as_str().and_then(|s| s.parse::<u64>().ok()))
}

impl SellBagEntry {
    pub const fn gid_only(gid: u32) -> Self { Self { gid, item_id: None, num: None } }
    pub const fn full(gid: u32, item_id: u64, num: u32) -> Self { Self { gid, item_id: Some(item_id), num: Some(num) } }

    pub fn from_json(val: &JsonValue) -> Result<Self> {
        if let Some(gid_u64) = val.as_u64() {
            let gid = u32::try_from(gid_u64).map_err(|_| PlayerError::InvalidParameter("sell gid overflow".into()))?;
            return Ok(Self::gid_only(gid));
        }
        if let Some(arr) = val.as_array() {
            if arr.is_empty() {
                return Err(PlayerError::InvalidParameter("empty sell entry array".into()));
            }
            let gid_u64 = json_u64_flexible(&arr[0]).ok_or_else(|| PlayerError::InvalidParameter("invalid sell gid".into()))?;
            let gid = u32::try_from(gid_u64).map_err(|_| PlayerError::InvalidParameter("sell gid overflow".into()))?;
            let item_id = arr.get(1).and_then(json_u64_flexible).filter(|&id| id > 0);
            let num = match arr.get(2) {
                None | Some(JsonValue::Null) => None,
                Some(v) => Some(
                    json_u64_flexible(v)
                        .and_then(|n| u32::try_from(n).ok())
                        .filter(|&n| n > 0)
                        .ok_or_else(|| PlayerError::InvalidParameter("invalid sell quantity".into()))?,
                ),
            };
            return Ok(Self { gid, item_id, num });
        }
        Err(PlayerError::InvalidParameter("sell entry must be [gid, item_id, num], [gid], or gid".into()))
    }
}

#[derive(Clone, Debug, PartialEq)]
pub struct SellBagOutcome {
    pub copper_added: u64,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum RefinerySellKind {
    Fragment,
    Soul,
    HeroLegend,
}

#[derive(Clone, Debug, PartialEq)]
pub struct RefinerySellOutcome {
    pub ret: &'static str,
    pub rewards: BTreeMap<CurrencyType, u64>,
    pub reward_json: JsonValue,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct UseBagItemOutcome {
    pub consumed_template_id: u32,
    pub consumed_count: u32,
    pub drop: JsonValue,
    pub granted_items: Vec<BagItem>,
    pub summoned_hids: Vec<u64>,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct OpenBoxOutcome {
    pub chest_tid: u32,
    pub open_count: u32,
    pub drops: Vec<JsonValue>,
    pub gold_spent: u64,
    pub bag_deltas: BagDelta,
    pub open_box_info: JsonValue,
}

#[derive(Clone, Debug, PartialEq)]
pub struct BagExpandOutcome {
    pub bag_type: BagType,
    pub added_grids: u32,
    pub new_max_grids: u32,
    pub new_open_times: u32,
    pub gold_spent: u64,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum RefineryDecomposeKind {
    Heroes, Arm, Treasure, Awake, Pet, Spirit, GodArm, GodAnimal, Brochures, YanWu, ResolveSpirit, SoulSkill,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum RefineryRebornKind {
    Hero, OrangeHero, Arm, Treasure, Awake, Spirit, Pet, GodArm, GodAnimal, TopAnimal,
    Brochure, CounsellorEquip, SoulStone, SoulJade, Rune, HeroPill, Dress, SoulSkill,
}

#[derive(Clone, Debug, PartialEq)]
pub struct RefineryOutcome {
    pub gold_spent: u64,
    pub reward_currencies: BTreeMap<CurrencyType, u64>,
    pub reward_items: BTreeMap<u32, u32>,
    pub reward_dict: JsonValue,
    pub reward_triplets: JsonValue,
    pub removed_hids: Vec<u64>,
    pub reset_hid: Option<u64>,
    pub reset_item_id: Option<u64>,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct ComposeHeroOutcome {
    pub frag_tid: u32,
    pub consumed_frags: u32,
    pub heroes: Vec<HeroInstance>,
    pub summoned_hids: Vec<u64>,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct ComposeItemOutcome {
    pub created_items: Vec<BagItem>,
    pub consumed_fragments: BTreeMap<u32, u32>,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct HeroLevelUpVnsg2Outcome {
    pub hid: u64,
    pub old_lv: u32,
    pub newlv: u32,
    pub exp: u64,
    pub exp_delta: u64,
    pub copper_spent: u64,
    pub item_cost: BTreeMap<u32, u32>,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct HeroEvolveVnsg2Outcome {
    pub hid: u64,
    pub old_evolve_lv: u32,
    pub new_evolve_lv: u32,
    pub del_hero_hids: Vec<u64>,
    pub pills_used: u32,
    pub copper_spent: u64,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ArmReinforceStep {
    pub level: u32,
    pub up_level: u32,
    pub cost_copper: u64,
}

impl ArmReinforceStep {
    pub fn to_wire_json(&self) -> JsonValue {
        jobj! { "level" => self.level, "up_level" => self.up_level, "upLevel" => self.up_level, "cost_num" => self.cost_copper }
    }
}

#[derive(Clone, Debug, PartialEq)]
pub struct ArmReinforceOutcome {
    pub item_id: u64,
    pub level: u32,
    pub up_level: u32,
    pub cost_copper: u64,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct ArmUpgradeOutcome {
    pub item_id: u64,
    pub level: u32,
    pub exp: u32,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct TreasureReinforceOutcome {
    pub item_id: u64,
    pub level: u32,
    pub up_level: u32,
    pub exp: u32,
    pub copper_spent: u64,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct TreasureUpgradeOutcome {
    pub item_id: u64,
    pub progress_level: u32,
    pub copper_spent: u64,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct SpiritReinforceOutcome {
    pub item_id: u64,
    pub level: u32,
    pub exp: u32,
    pub total_exp: u32,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct AwakeUpgradeOutcome {
    pub item_id: u64,
    pub reinforce_level: u32,
    pub progress_level: u32,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum GodArmAction {
    Upgrade,
    Evolve,
    Wash,
    ReplaceWash,
}

#[derive(Clone, Debug, PartialEq)]
pub struct ExploreSoulOutcome {
    pub created_spirits: Vec<BagItem>,
    pub spirit_coin_gained: u64,
    pub copper_spent: u64,
    pub gold_spent: u64,
    pub npc_stage: u32,
    pub bag_deltas: BagDelta,
}

#[inline]
fn va_u64(it: &BagItem, key: &str, def: u64) -> u64 {
    it.va_item_text.get(key).and_then(JsonValue::as_u64).unwrap_or(def)
}

#[inline]
fn va_u32(it: &BagItem, key: &str, def: u32) -> u32 {
    va_u64(it, key, u64::from(def)) as u32
}

fn lookup_item_db_row(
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
    order.iter().find_map(|&(db, tbl)| dir.get_row_by_id(db, tbl, id64))
}

fn parse_db_u64(val: Option<&gserver_data::JsonValue>) -> Option<u64> {
    match val? {
        gserver_data::JsonValue::Int(n) if *n >= 0 => Some(*n as u64),
        gserver_data::JsonValue::Str(s) => s.trim().parse::<u64>().ok(),
        _ => None,
    }
}

fn parse_db_reward_triplets(val: Option<&gserver_data::JsonValue>) -> Vec<(u32, u32, u64)> {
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
                        if pt > 0 && amt > 0 { out.push((pt, tpl, amt)); }
                    }
                }
            }
        }
        Some(gserver_data::JsonValue::Str(s)) => {
            for part in s.split("\\~").flat_map(|chunk| chunk.split(',')) {
                let segs: Vec<&str> = part.trim().split('|').collect();
                if segs.len() >= 3 {
                    if let (Ok(pt), Ok(id), Ok(am)) = (segs[0].trim().parse::<u32>(), segs[1].trim().parse::<u32>(), segs[2].trim().parse::<u64>()) {
                        if pt > 0 && am > 0 { out.push((pt, id, am)); }
                    }
                }
            }
        }
        _ => {}
    }
    out
}

fn default_sell_copper_per_unit(tid: u32, class: ItemClass) -> u64 {
    match class {
        ItemClass::Arm if tid >= 150_000 => 20_000,
        ItemClass::Arm if tid >= 130_000 => 10_000,
        ItemClass::Arm => 5_000,
        ItemClass::Treasure | ItemClass::Awake | ItemClass::Pet | ItemClass::GodArm => 10_000,
        ItemClass::GodAnimal | ItemClass::TopAnimal | ItemClass::SoulStone | ItemClass::SoulJade => 15_000,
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

fn build_refinery_reward_views(
    currencies: &BTreeMap<CurrencyType, u64>,
    items: &BTreeMap<u32, u32>,
) -> (JsonValue, JsonValue) {
    let (mut dict, mut triplets) = (BTreeMap::new(), Vec::new());
    for (&c, &amt) in currencies {
        if amt == 0 { continue; }
        triplets.push(JsonValue::Array(vec![JsonValue::from(currency_to_price_type(c)), JsonValue::from(0u32), JsonValue::from(amt)]));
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
                let prev = dict.get("jewel").and_then(JsonValue::as_u64).unwrap_or(0).max(amt);
                dict.insert("jewel".into(), JsonValue::from(prev));
                dict.insert("awakeArm_coin".into(), JsonValue::from(prev));
            }
            other => { dict.insert(other.vnsg2_key().into(), JsonValue::from(amt)); }
        }
    }
    let mut item_obj = BTreeMap::new();
    for (&tid, &cnt) in items {
        if cnt > 0 {
            item_obj.insert(tid.to_string(), JsonValue::from(cnt));
            triplets.push(JsonValue::Array(vec![JsonValue::from(4u32), JsonValue::from(tid), JsonValue::from(cnt)]));
        }
    }
    dict.insert("item".into(), JsonValue::Object(item_obj));
    (JsonValue::Object(dict), JsonValue::Array(triplets))
}

const EXP_PILLS: [(u32, u64); 4] = [(17_004, 10_000), (17_003, 5_000), (17_002, 1_500), (17_001, 300)];

fn split_exp_into_pills(mut exp: u64) -> BTreeMap<u32, u32> {
    let mut pills = BTreeMap::new();
    for (pill_tid, val) in EXP_PILLS {
        if exp >= val {
            pills.insert(pill_tid, (exp / val) as u32);
            exp %= val;
        }
    }
    if exp > 0 { *pills.entry(17_001).or_insert(0) += 1; }
    pills
}

impl PlayerProfile {
    #[inline]
    pub(crate) fn bump_revision(&mut self) {
        self.revision = self.revision.saturating_add(1);
    }

    fn sync_coupled_currency(&mut self, currency: CurrencyType, val: u64, now_ts: u64, is_consume: bool) {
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
        } else if currency == CurrencyType::Execution && (if is_consume { now_ts > 0 } else { self.execution_time == 0 }) {
            self.execution_time = now_ts;
        } else if currency == CurrencyType::Energy && (if is_consume { now_ts > 0 } else { self.energy_time == 0 }) {
            self.energy_time = now_ts;
        }
    }

    pub fn grant_currency(&mut self, currency: CurrencyType, amount: u64, now_ts: u64) -> u64 {
        let entry = self.currencies.entry(currency).or_insert(0);
        *entry = entry.saturating_add(amount).min(MAX_LUA_SAFE_INT);
        let updated = *entry;
        self.sync_coupled_currency(currency, updated, now_ts, false);
        self.bump_revision();
        updated
    }

    pub fn consume_currency(&mut self, currency: CurrencyType, amount: u64, now_ts: u64) -> Result<u64> {
        let available = self.currency(currency);
        if available < amount {
            return Err(PlayerError::InsufficientCurrency { currency: currency.vnsg2_key(), available, required: amount });
        }
        let next = available - amount;
        self.currencies.insert(currency, next);
        if currency == CurrencyType::Gold && amount > 0 {
            let prev = self.event_state.get("consume_gold_total").and_then(JsonValue::as_u64).unwrap_or(0);
            self.event_state.insert("consume_gold_total".into(), JsonValue::from(prev.saturating_add(amount)));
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
            let ts = if is_exec { &mut self.execution_time } else { &mut self.energy_time };
            if now_ts > *ts && *ts > 0 {
                if cur_val < cap {
                    let ticks = (now_ts - *ts) / interval;
                    if ticks > 0 {
                        let next_val = cur_val.saturating_add(ticks).min(cap);
                        self.currencies.insert(ct, next_val);
                        *ts = if next_val >= cap { now_ts } else { *ts + ticks * interval };
                        changed = true;
                    }
                } else {
                    *ts = now_ts;
                }
            }
        }
        if changed { self.bump_revision(); }
    }

    pub fn add_player_exp(&mut self, exp_gain: u64) -> (u32, u32) {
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
        self.recalculate_fight_force();
        self.bump_revision();
        (old_lv, self.level)
    }

    fn bag_grid_usage(&self, bag_type: BagType) -> (u32, u32) {
        let max_grids = self.inventory.grid_max_num.get(&bag_type).copied().unwrap_or_else(|| bag_type.default_max_grids());
        let used = self.inventory.bags.get(&bag_type).map_or(0, |m| m.len() as u32);
        (used, max_grids)
    }

    fn ensure_bag_grid_capacity(&self, bag_type: BagType, add_count: u32) -> Result<()> {
        let (used, max_grids) = self.bag_grid_usage(bag_type);
        if used.saturating_add(add_count) > max_grids {
            return Err(PlayerError::BagFull { bag_type: bag_type.vnsg2_key(), max_grids });
        }
        Ok(())
    }

    pub fn add_item(&mut self, template_id: u32, count: u32, now_ts: u64) -> Result<Vec<BagItem>> {
        Ok(self.add_item_with_delta(template_id, count, now_ts)?.0)
    }

    pub fn add_item_with_delta(&mut self, template_id: u32, count: u32, now_ts: u64) -> Result<(Vec<BagItem>, BagDelta)> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter("item count to add must be > 0".into()));
        }
        let (_, bag_type) = classify_template_id(template_id)?;
        let mut delta = BagDelta::new();

        if bag_type.is_template_stackable(template_id) {
            if let Some(existing) = self.inventory.bags.get_mut(&bag_type).and_then(|sub| sub.values_mut().find(|it| it.item_template_id == template_id)) {
                existing.item_num = existing.item_num.saturating_add(count);
                if now_ts > 0 { existing.item_time = now_ts; }
                let updated = existing.clone();
                delta.record_item(updated.clone());
                self.bump_revision();
                return Ok((vec![updated], delta));
            }
            let gid = self.inventory.next_free_gid(bag_type)?;
            let item = BagItem::new(gid, self.next_item_id, template_id, count, now_ts)?;
            self.next_item_id += 1;
            self.inventory.bags.entry(bag_type).or_default().insert(gid, item.clone());
            delta.record_item(item.clone());
            self.bump_revision();
            Ok((vec![item], delta))
        } else {
            self.ensure_bag_grid_capacity(bag_type, count)?;
            let mut created = Vec::with_capacity(count as usize);
            for _ in 0..count {
                let gid = self.inventory.next_free_gid(bag_type)?;
                let item = BagItem::new(gid, self.next_item_id, template_id, 1, now_ts)?;
                self.next_item_id += 1;
                self.inventory.bags.entry(bag_type).or_default().insert(gid, item.clone());
                delta.record_item(item.clone());
                created.push(item);
            }
            self.bump_revision();
            Ok((created, delta))
        }
    }

    pub fn remove_item_by_gid(&mut self, gid: u32, count: u32) -> Result<BagItem> {
        Ok(self.remove_item_by_gid_with_delta(gid, count)?.0)
    }

    pub fn remove_item_by_gid_with_delta(&mut self, gid: u32, count: u32) -> Result<(BagItem, BagDelta)> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter("item count to remove must be > 0".into()));
        }
        let bag_type = BagType::from_gid(gid).ok_or_else(|| PlayerError::ItemNotFound(format!("gid={gid} outside all bag ranges")))?;
        let sub = self.inventory.bags.get_mut(&bag_type).ok_or_else(|| PlayerError::ItemNotFound(format!("missing sub-bag for gid={gid}")))?;
        let item = sub.get_mut(&gid).ok_or_else(|| PlayerError::ItemNotFound(format!("no item at gid={gid}")))?;
        if item.item_num < count {
            return Err(PlayerError::InsufficientItemCount { template_id: item.item_template_id, available: u64::from(item.item_num), required: u64::from(count) });
        }
        item.item_num -= count;
        let snapshot = item.clone();
        let mut delta = BagDelta::new();
        if snapshot.item_num == 0 {
            sub.remove(&gid);
            delta.record_remove(gid);
        } else {
            delta.record_item(snapshot.clone());
        }
        self.bump_revision();
        Ok((snapshot, delta))
    }

    pub fn remove_item_by_template(&mut self, template_id: u32, count: u32) -> Result<Vec<(u32, u32)>> {
        Ok(self.remove_item_by_template_with_delta(template_id, count)?.0)
    }

    pub fn remove_item_by_template_with_delta(&mut self, template_id: u32, count: u32) -> Result<(Vec<(u32, u32)>, BagDelta)> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter("item count to remove must be > 0".into()));
        }
        let available = self.inventory.count_by_template(template_id);
        if available < u64::from(count) {
            return Err(PlayerError::InsufficientItemCount { template_id, available, required: u64::from(count) });
        }
        let (_, bag_type) = classify_template_id(template_id)?;
        let sub = self.inventory.bags.entry(bag_type).or_default();
        let matching_gids: Vec<u32> = sub.iter().filter(|(_, it)| it.item_template_id == template_id).map(|(&gid, _)| gid).collect();

        let (mut rem, mut affected, mut delta) = (count, Vec::new(), BagDelta::new());
        for gid in matching_gids {
            if rem == 0 { break; }
            if let Some(it) = sub.get_mut(&gid) {
                let take = it.item_num.min(rem);
                it.item_num -= take;
                rem -= take;
                let snapshot = it.clone();
                let left = snapshot.item_num;
                if left == 0 {
                    sub.remove(&gid);
                    delta.record_remove(gid);
                } else {
                    delta.record_item(snapshot);
                }
                affected.push((gid, left));
            }
        }
        self.bump_revision();
        Ok((affected, delta))
    }

    fn resolve_bag_gid_by_id_or_gid(&self, item_id_or_gid: u64) -> Result<u32> {
        if let Some((_, item)) = self.inventory.get_by_item_id(item_id_or_gid) {
            return Ok(item.gid);
        }
        if let Ok(gid) = u32::try_from(item_id_or_gid) {
            if self.inventory.get_by_gid(gid).is_some() { return Ok(gid); }
        }
        Err(PlayerError::ItemNotFound(format!("no bag item matching item_id_or_gid={item_id_or_gid}")))
    }

    pub fn sell_bag_items(
        &mut self,
        entries: &[SellBagEntry],
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<SellBagOutcome> {
        if entries.is_empty() {
            return Err(PlayerError::InvalidParameter("sell_bag_items requires at least one entry".into()));
        }
        let mut requested_by_gid: BTreeMap<u32, (Option<u64>, u32)> = BTreeMap::new();
        for entry in entries {
            let item = self.inventory.get_by_gid(entry.gid).ok_or_else(|| PlayerError::ItemNotFound(format!("no item at gid={}", entry.gid)))?;
            if item.is_locked() {
                return Err(PlayerError::ResourceLockedOrDeployed(format!("item gid={} (item_id={}) is locked", entry.gid, item.item_id)));
            }
            if let Some(exp_id) = entry.item_id.filter(|&id| id != 0 && id != item.item_id) {
                return Err(PlayerError::InvalidParameter(format!("sell item_id mismatch at gid={}: expected {}, got {exp_id}", entry.gid, item.item_id)));
            }
            if entry.num == Some(0) {
                return Err(PlayerError::InvalidParameter("sell quantity must be positive".into()));
            }
            let slot = requested_by_gid.entry(entry.gid).or_insert((entry.item_id, 0));
            slot.1 = slot.1.saturating_add(entry.num.unwrap_or(item.item_num).max(1));
            if slot.1 > item.item_num {
                return Err(PlayerError::InsufficientItemCount { template_id: item.item_template_id, available: u64::from(item.item_num), required: u64::from(slot.1) });
            }
        }

        let (mut total_copper, mut bag_deltas) = (0u64, BagDelta::new());
        for (gid, (_, sell_num)) in requested_by_gid {
            let item = self.inventory.get_by_gid(gid).cloned().expect("pre-validated");
            let (class, _) = classify_template_id(item.item_template_id)?;
            let unit_price = data_store
                .and_then(|ds| lookup_item_db_row(ds, item.item_template_id, self.is_tm_profile()))
                .and_then(|row| parse_db_u64(row.get("sell_num")).or_else(|| parse_db_u64(row.get("sell_price"))).or_else(|| parse_db_u64(row.get("count"))).filter(|&v| v > 0))
                .or_else(|| gserver_data::authentic_item(item.item_template_id).map(|r| u64::from(r.sell_price)).filter(|&v| v > 0))
                .unwrap_or_else(|| default_sell_copper_per_unit(item.item_template_id, class));
            let invested = va_u64(&item, "reinforce_cost", 0);
            let (_, delta) = self.remove_item_by_gid_with_delta(gid, sell_num)?;
            bag_deltas.merge(delta);
            total_copper = total_copper.saturating_add(unit_price.saturating_mul(u64::from(sell_num))).saturating_add(invested);
        }
        if total_copper > 0 { self.grant_currency(CurrencyType::Copper, total_copper, now_ts); }
        Ok(SellBagOutcome { copper_added: total_copper, bag_deltas })
    }

    pub fn sell_bag_items_json(
        &mut self,
        raw_entries: &JsonValue,
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<SellBagOutcome> {
        let arr = raw_entries.as_array().ok_or_else(|| PlayerError::InvalidParameter("sellItems arg must be an array".into()))?;
        let parsed: Vec<SellBagEntry> = arr.iter().map(SellBagEntry::from_json).collect::<Result<_>>()?;
        self.sell_bag_items(&parsed, data_store, now_ts)
    }

    pub fn refinery_sell_fragments_or_props(
        &mut self,
        kind: RefinerySellKind,
        item_ids_or_gids: &[u64],
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<RefinerySellOutcome> {
        if item_ids_or_gids.is_empty() {
            return Err(PlayerError::InvalidParameter("refinery_sell requires at least one item".into()));
        }
        let (mut gids, mut seen) = (Vec::with_capacity(item_ids_or_gids.len()), BTreeSet::new());
        for &raw_id in item_ids_or_gids {
            let gid = self.resolve_bag_gid_by_id_or_gid(raw_id)?;
            if !seen.insert(gid) {
                return Err(PlayerError::InvalidParameter(format!("duplicate item gid={gid} in refinery sell")));
            }
            let item = self.inventory.get_by_gid(gid).expect("resolved");
            if item.is_locked() {
                return Err(PlayerError::ResourceLockedOrDeployed(format!("item gid={gid} is locked")));
            }
            let (class, _) = classify_template_id(item.item_template_id)?;
            if (kind == RefinerySellKind::Soul && class != ItemClass::HeroFragment)
                || (kind == RefinerySellKind::HeroLegend && !matches!(class, ItemClass::HeroLegend | ItemClass::HeroLegendFragment))
            {
                return Err(PlayerError::InvalidParameter(format!("refinery sell {kind:?} incompatible with {class:?}")));
            }
            gids.push(gid);
        }

        let (mut rewards, mut bag_deltas) = (BTreeMap::new(), BagDelta::new());
        for gid in gids {
            let item = self.inventory.get_by_gid(gid).cloned().expect("verified");
            let count = u64::from(item.item_num);
            let (class, _) = classify_template_id(item.item_template_id)?;
            let db_triplets = data_store
                .and_then(|ds| lookup_item_db_row(ds, item.item_template_id, self.is_tm_profile()))
                .map(|row| parse_db_reward_triplets(row.get("refinery_reward").or_else(|| row.get("hero_refinery_reward"))))
                .unwrap_or_default();

            if !db_triplets.is_empty() {
                for (ptype, _, amt) in db_triplets {
                    if let Some(ct) = CurrencyType::from_price_type(ptype) {
                        *rewards.entry(ct).or_insert(0) += amt.saturating_mul(count);
                    }
                }
            } else {
                match class {
                    ItemClass::HeroFragment => {
                        let per = match gserver_data::hero_by_htid(item.item_template_id.saturating_sub(50_000)).map_or(3, |h| h.init_quality) {
                            6..=u8::MAX => 50, 5 => 25, 4 => 20, _ => 5,
                        };
                        *rewards.entry(CurrencyType::HeroSoul).or_insert(0) += per * count;
                    }
                    ItemClass::AwakeFragment => *rewards.entry(CurrencyType::AwakeArmCoin).or_insert(0) += 25 * count,
                    ItemClass::GodArmFragment => *rewards.entry(CurrencyType::GodarmCoin).or_insert(0) += 25 * count,
                    ItemClass::PetFragment => *rewards.entry(CurrencyType::PetCoin).or_insert(0) += 25 * count,
                    ItemClass::GodAnimalFragment | ItemClass::TopAnimalFragment => *rewards.entry(CurrencyType::GodanimalCoin).or_insert(0) += 25 * count,
                    ItemClass::BrochureFragment => *rewards.entry(CurrencyType::BrochureCoin).or_insert(0) += 20 * count,
                    ItemClass::HeroLegend | ItemClass::HeroLegendFragment => {
                        *rewards.entry(CurrencyType::HeroLegendCoin).or_insert(0) += 50 * count;
                        *rewards.entry(CurrencyType::Copper).or_insert(0) += 2_000 * count;
                    }
                    ItemClass::ArmFragment | ItemClass::TreasureFragment => *rewards.entry(CurrencyType::Copper).or_insert(0) += 2_000 * count,
                    _ => *rewards.entry(CurrencyType::Copper).or_insert(0) += default_sell_copper_per_unit(item.item_template_id, class) * count,
                }
            }
            let (_, delta) = self.remove_item_by_gid_with_delta(gid, item.item_num)?;
            bag_deltas.merge(delta);
        }

        for (&ct, &amt) in &rewards {
            if amt > 0 { self.grant_currency(ct, amt, now_ts); }
        }
        let (mut reward_json, _) = build_refinery_reward_views(&rewards, &BTreeMap::new());
        if let JsonValue::Object(ref mut m) = reward_json {
            m.insert("ret".into(), JsonValue::from("ok"));
        }
        Ok(RefinerySellOutcome { ret: "ok", rewards, reward_json, bag_deltas })
    }

    pub fn use_item(&mut self, gid: u32, count: u32, effect: UseItemEffect, now_ts: u64) -> Result<UseItemOutcome> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter("use_item count must be > 0".into()));
        }
        let existing = self.inventory.get_by_gid(gid).cloned().ok_or_else(|| PlayerError::ItemNotFound(format!("no item at gid={gid}")))?;
        if existing.item_num < count {
            return Err(PlayerError::InsufficientItemCount { template_id: existing.item_template_id, available: u64::from(existing.item_num), required: u64::from(count) });
        }
        if let UseItemEffect::SummonHero { htid } = &effect {
            if gserver_data::is_protagonist_htid(*htid) {
                return Err(PlayerError::InvalidParameter("cannot summon additional protagonist template via item".into()));
            }
            if (self.heroes.len() as u32).saturating_add(count) > self.max_hero_capacity() {
                return Err(PlayerError::HeroBagFull { max_heroes: self.max_hero_capacity() });
            }
        }
        let after_remove = self.remove_item_by_gid(gid, count)?;
        let daily_entry = self.inventory.daily_use.entry(existing.item_template_id).or_insert(0);
        *daily_entry = daily_entry.saturating_add(count);
        let daily_used_total = *daily_entry;

        let (mut summoned_hids, mut granted_items) = (Vec::new(), Vec::new());
        match effect {
            UseItemEffect::NoOp => {}
            UseItemEffect::GrantCurrency { currency, amount_per_item } => {
                self.grant_currency(currency, amount_per_item.saturating_mul(u64::from(count)), now_ts);
            }
            UseItemEffect::AddPlayerExp { exp_per_item } => {
                self.add_player_exp(exp_per_item.saturating_mul(u64::from(count)));
            }
            UseItemEffect::SummonHero { htid } => {
                for _ in 0..count { summoned_hids.push(self.summon_hero(htid, 1)?); }
            }
            UseItemEffect::GrantItems { items_per_use } => {
                for seed in items_per_use {
                    let total_cnt = seed.count.saturating_mul(count);
                    if total_cnt > 0 { granted_items.extend(self.add_item(seed.item_template_id, total_cnt, now_ts)?); }
                }
            }
        }
        Ok(UseItemOutcome { consumed_template_id: existing.item_template_id, consumed_count: count, remaining_in_grid: after_remove.item_num, daily_used_total, summoned_hids, granted_items })
    }

    pub fn use_item_in_bag(
        &mut self,
        item_id_or_gid: u64,
        count: u32,
        option_idx: Option<usize>,
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<UseBagItemOutcome> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter("use_item_in_bag count must be > 0".into()));
        }
        let gid = self.resolve_bag_gid_by_id_or_gid(item_id_or_gid)?;
        let item = self.inventory.get_by_gid(gid).cloned().expect("resolved");
        if item.item_num < count {
            return Err(PlayerError::InsufficientItemCount { template_id: item.item_template_id, available: u64::from(item.item_num), required: u64::from(count) });
        }
        let plan = self.plan_bag_item_use(item.item_template_id, count, option_idx, data_store)?;
        let (_, mut bag_deltas) = self.remove_item_by_gid_with_delta(gid, count)?;
        self.apply_bag_item_use_plan(item.item_template_id, count, plan, &mut bag_deltas, now_ts)
    }

    pub fn use_item_by_tpl(
        &mut self,
        template_id: u32,
        count: u32,
        option_idx: Option<usize>,
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<UseBagItemOutcome> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter("use_item_by_tpl count must be > 0".into()));
        }
        let avail = self.inventory.count_by_template(template_id);
        if avail < u64::from(count) {
            return Err(PlayerError::InsufficientItemCount { template_id, available: avail, required: u64::from(count) });
        }
        let plan = self.plan_bag_item_use(template_id, count, option_idx, data_store)?;
        let (_, mut bag_deltas) = self.remove_item_by_template_with_delta(template_id, count)?;
        self.apply_bag_item_use_plan(template_id, count, plan, &mut bag_deltas, now_ts)
    }

    #[allow(clippy::type_complexity)]
    fn plan_bag_item_use(
        &self,
        tid: u32,
        count: u32,
        option_idx: Option<usize>,
        data_store: Option<&gserver_data::GameDataStore>,
    ) -> Result<(Vec<(u32, u32, u64)>, Vec<(u32, u32)>)> {
        let (class, _) = classify_template_id(tid)?;
        let mut required_extra_items = Vec::new();
        let count64 = u64::from(count);
        let pick_choice = |list: &[(u32, u32, u64)]| -> Result<Vec<(u32, u32, u64)>> {
            let idx = option_idx.ok_or_else(|| PlayerError::InvalidParameter(format!("choose-box item {tid} requires option_idx")))?;
            let &(pt, tpl, amt) = list.get(idx).ok_or_else(|| PlayerError::InvalidParameter(format!("option_idx {idx} out of range (len={}) for item {tid}", list.len())))?;
            Ok(vec![(pt, tpl, amt.saturating_mul(count64))])
        };

        let is_tm = self.is_tm_profile();
        if let Some(ds) = data_store {
            if let Some(row) = lookup_item_db_row(ds, tid, is_tm) {
                let min_lv = parse_db_u64(row.get("use_level_min").or_else(|| row.get("level"))).unwrap_or(1) as u32;
                if self.level < min_lv {
                    return Err(PlayerError::InvalidParameter(format!("player level {} < required level {min_lv} for item {tid}", self.level)));
                }
                if let Some(gserver_data::JsonValue::Array(req_arr)) = row.get("require_ids") {
                    for pair in req_arr {
                        if let gserver_data::JsonValue::Array(p) = pair {
                            let (req_tid, req_cnt) = (parse_db_u64(p.first()).unwrap_or(0) as u32, parse_db_u64(p.get(1)).unwrap_or(0) as u32);
                            if req_tid > 0 && req_cnt > 0 {
                                let (need, have) = (req_cnt.saturating_mul(count), self.inventory.count_by_template(req_tid));
                                if have < u64::from(need) {
                                    return Err(PlayerError::InsufficientItemCount { template_id: req_tid, available: have, required: u64::from(need) });
                                }
                                required_extra_items.push((req_tid, need));
                            }
                        }
                    }
                }
                let choose_list = parse_db_reward_triplets(row.get("choose"));
                if !choose_list.is_empty() {
                    return Ok((pick_choice(&choose_list)?, required_extra_items));
                }
                let reward_list = parse_db_reward_triplets(row.get("reward"));
                if !reward_list.is_empty() {
                    return Ok((reward_list.into_iter().map(|(pt, tpl, amt)| (pt, tpl, amt.saturating_mul(count64))).collect(), required_extra_items));
                }
            }
            if class == ItemClass::Direct {
                if let Some(entry) = ds.lookup_direct_item_reward_for_realm(tid, is_tm) {
                    let trips = if entry.is_choose {
                        pick_choice(&entry.triplets)?
                    } else {
                        entry.triplets.iter().map(|&(pt, tpl, amt)| (pt, tpl, amt.saturating_mul(count64))).collect()
                    };
                    return Ok((trips, required_extra_items));
                }
            }
        }

        let built_in = match tid {
            22_101 => Some((14, 10)), 22_102 => Some((14, 25)), 22_103 => Some((14, 50)),
            22_201 => Some((18, 5)),  22_202 => Some((18, 10)), 22_203 => Some((18, 20)),
            22_301 => Some((1, 100_000)), 22_401 => Some((2, 100)), 22_501 => Some((15, 200)),
            _ => None,
        };
        if let Some((pt, amt)) = built_in {
            return Ok((vec![(pt, 0, amt * count64)], required_extra_items));
        }

        if option_idx.is_some() {
            return Ok((pick_choice(&[(4, 50_101, 10), (4, 50_204, 10), (4, 50_301, 10), (4, 50_401, 10)])?, required_extra_items));
        }

        let triplets = match class {
            ItemClass::Direct => match tid {
                20_001 => vec![(1, 0, 10_000 * count64)],
                20_002 | 20_101 => vec![(2, 0, 100 * count64)],
                20_003 => vec![(15, 0, 200 * count64)],
                _ => vec![(1, 0, 25_000 * count64)],
            },
            ItemClass::RandGift => {
                let pool: &[(u32, u32, u64)] = match tid {
                    30_001 | 30_004 => &[(1, 0, 20_000), (4, 10_010, 5), (4, 10_012, 3)],
                    30_002 | 30_005 => &[(1, 0, 50_000), (4, 10_010, 10), (4, 10_012, 6)],
                    30_003 | 30_006 => &[(2, 0, 100), (4, 10_010, 20), (4, 28_002, 1)],
                    31_001..=31_004 => &[(4, 28_100, 1), (4, 10_012, 8), (1, 0, 50_000)],
                    32_001 => &[(2, 0, 188), (2, 0, 288), (2, 0, 588)],
                    32_002 => &[(4, 200_001, 1), (4, 200_002, 1), (4, 200_003, 1)],
                    33_005 | 33_201 => &[(4, 185_001, 1), (4, 185_002, 1), (4, 195_001, 1), (4, 195_002, 1)],
                    33_006 => &[(4, 50_101, 20), (4, 50_204, 20), (4, 50_301, 20), (4, 50_401, 20)],
                    33_014 => &[(5, 107, 1), (5, 206, 1), (5, 306, 1), (5, 406, 1), (5, 109, 1), (5, 207, 1), (5, 307, 1), (5, 407, 1)],
                    33_301 => &[(1, 0, 38_888)],
                    33_302 => &[(2, 0, 88)],
                    33_303 => &[(1, 0, 88_888)],
                    33_304 => &[(1, 0, 20_000)],
                    33_305 => &[(2, 0, 288)],
                    34_001..=34_008 => &[(2, 0, 50), (1, 0, 50_000), (7, 0, 500), (15, 0, 200)],
                    34_009 => &[(4, 50_101, 15), (4, 50_106, 15), (4, 50_116, 15)],
                    34_010 => &[(4, 50_301, 15), (4, 50_303, 15), (4, 50_304, 15)],
                    34_011 => &[(4, 50_204, 15), (4, 50_203, 15), (4, 50_206, 15)],
                    34_012 => &[(4, 50_401, 15), (4, 50_403, 15), (4, 50_404, 15)],
                    36_001..=36_002 => &[(4, 3_450_001, 5), (4, 3_450_002, 5), (4, 3_450_005, 3)],
                    _ => &[(4, 10_010, 5), (4, 10_012, 3), (4, 50_101, 5), (1, 0, 50_000)],
                };
                let mut acc: BTreeMap<(u32, u32), u64> = BTreeMap::new();
                let rolls = count64.min(100);
                for r in 0..rolls {
                    let seed = (self.uid ^ self.revision ^ u64::from(tid) ^ r.wrapping_mul(2_654_435_761)) as usize;
                    let (pt, tpl, amt) = pool[seed % pool.len()];
                    *acc.entry((pt, tpl)).or_insert(0) += amt;
                }
                if count64 > rolls {
                    let (pt, tpl, amt) = pool[(self.uid ^ self.revision ^ u64::from(tid)) as usize % pool.len()];
                    *acc.entry((pt, tpl)).or_insert(0) += amt.saturating_mul(count64 - rolls);
                }
                acc.into_iter().map(|((pt, tpl), amt)| (pt, tpl, amt)).collect()
            }
            ItemClass::Dress => vec![(1, 0, 0)],
            _ => return Err(PlayerError::InvalidParameter(format!("item tid={tid} ({class:?}) cannot be directly used via useItemInBag"))),
        };
        Ok((triplets, required_extra_items))
    }

    #[allow(clippy::type_complexity)]
    fn apply_bag_item_use_plan(
        &mut self,
        tid: u32,
        count: u32,
        plan: (Vec<(u32, u32, u64)>, Vec<(u32, u32)>),
        bag_deltas: &mut BagDelta,
        now_ts: u64,
    ) -> Result<UseBagItemOutcome> {
        let (triplets, extra_reqs) = plan;
        for (req_tid, req_cnt) in extra_reqs {
            let (_, d) = self.remove_item_by_template_with_delta(req_tid, req_cnt)?;
            bag_deltas.merge(d);
        }
        let daily = self.inventory.daily_use.entry(tid).or_insert(0);
        *daily = daily.saturating_add(count);
        let mut drop_map: BTreeMap<String, JsonValue> = BTreeMap::new();
        let mut sub_drops: BTreeMap<&'static str, BTreeMap<String, u64>> = BTreeMap::new();
        if matches!(classify_template_id(tid), Ok((ItemClass::Dress, _))) {
            self.dress_info.entry(tid).or_insert(1);
            self.recalculate_fight_force();
            *sub_drops.entry("dress").or_default().entry(tid.to_string()).or_insert(0) += u64::from(count);
        }
        let (mut granted_items, mut summoned_hids) = (Vec::new(), Vec::new());
        let add_scalar = |m: &mut BTreeMap<String, JsonValue>, key: &str, amt: u64| -> u64 {
            let next = m.get(key).and_then(JsonValue::as_u64).unwrap_or(0) + amt;
            m.insert(key.into(), JsonValue::from(next));
            next
        };

        for (ptype, tpl_id, amount) in triplets {
            if amount == 0 { continue; }
            match ptype {
                4 if tpl_id > 0 => {
                    let (added, d) = self.add_item_with_delta(tpl_id, u32::try_from(amount).unwrap_or(u32::MAX), now_ts)?;
                    bag_deltas.merge(d);
                    if matches!(classify_template_id(tpl_id), Ok((ItemClass::TreasureFragment, _))) {
                        *sub_drops.entry("treasure_fragment").or_default().entry(tpl_id.to_string()).or_insert(0) += amount;
                    }
                    *sub_drops.entry("item").or_default().entry(tpl_id.to_string()).or_insert(0) += amount;
                    granted_items.extend(added);
                }
                5 | 6 if tpl_id > 0 => {
                    for _ in 0..amount { summoned_hids.push(self.summon_hero(tpl_id, 1)?); }
                    *sub_drops.entry("hero").or_default().entry(tpl_id.to_string()).or_insert(0) += amount;
                }
                11 | 999 => {
                    self.add_player_exp(amount);
                    add_scalar(&mut drop_map, "master_exp", amount);
                }
                12 => {
                    self.destiny_star = self.destiny_star.saturating_add(u32::try_from(amount).unwrap_or(u32::MAX));
                    add_scalar(&mut drop_map, "destiny_star", amount);
                }
                22 => {
                    self.vip_exp = self.vip_exp.saturating_add(amount);
                    add_scalar(&mut drop_map, "recharge_count", amount);
                }
                26 if tpl_id > 0 => {
                    self.dress_info.entry(tpl_id).or_insert(1); self.recalculate_fight_force();
                    *sub_drops.entry("dress").or_default().entry(tpl_id.to_string()).or_insert(0) += amount;
                }
                35 if tpl_id > 0 => {
                    if !self.va_avatar.contains(&tpl_id) { self.va_avatar.push(tpl_id); }
                    *sub_drops.entry("avatar").or_default().entry(tpl_id.to_string()).or_insert(0) += amount;
                }
                36 if tpl_id > 0 => {
                    if !self.dress_hero_info.contains(&tpl_id) { self.dress_hero_info.push(tpl_id); }
                    *sub_drops.entry("dress_hero").or_default().entry(tpl_id.to_string()).or_insert(0) += amount;
                }
                37 => { add_scalar(&mut drop_map, "star_soul", amount); }
                52 if tpl_id > 0 => {
                    let mut titles = self
                        .va_config
                        .get("hero_titles")
                        .and_then(JsonValue::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let key = tpl_id.to_string();
                    let prev = titles.get(&key).and_then(JsonValue::as_object);
                    let already_had = prev.and_then(|o| o.get("data")).and_then(JsonValue::as_u64).unwrap_or(0) >= 1;
                    let dup_add = if already_had { amount } else { amount.saturating_sub(1) };
                    let prev_time = prev.and_then(|o| o.get("time")).and_then(JsonValue::as_i64).unwrap_or(0);
                    let prev_dup = prev.and_then(|o| o.get("num")).and_then(JsonValue::as_u64).unwrap_or(0);
                    let prev_last = prev.and_then(|o| o.get("last_dup")).and_then(JsonValue::as_u64).unwrap_or(0);
                    let accum_last = if sub_drops.get("hero_title").and_then(|m| m.get(&key)).is_some() {
                        prev_last.saturating_add(dup_add)
                    } else {
                        dup_add
                    };
                    titles.insert(
                        key.clone(),
                        jobj! {
                            "data" => 1u32,
                            "time" => prev_time,
                            "num" => prev_dup.saturating_add(dup_add),
                            "last_dup" => accum_last,
                        },
                    );
                    self.va_config.insert("hero_titles".into(), JsonValue::Object(titles));
                    *sub_drops.entry("hero_title").or_default().entry(key).or_insert(0) += amount;
                }
                98 if tpl_id > 0 => {
                    let mut skins = self
                        .va_config
                        .get("hero_skins")
                        .and_then(JsonValue::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let key = tpl_id.to_string();
                    let prev = skins.get(&key).and_then(JsonValue::as_object);
                    let already_had = prev.is_some();
                    let prev_lv = prev.and_then(|o| o.get("lv")).and_then(JsonValue::as_u64).unwrap_or(0);
                    let prev_exp = prev.and_then(|o| o.get("cur_exp")).and_then(JsonValue::as_u64).unwrap_or(0);
                    let prev_star = prev.and_then(|o| o.get("start_lv")).and_then(JsonValue::as_u64).unwrap_or(0);
                    let prev_num = prev.and_then(|o| o.get("num")).and_then(JsonValue::as_u64).unwrap_or(0);
                    let prev_pos = prev.and_then(|o| o.get("pos")).and_then(JsonValue::as_u64).unwrap_or(0);
                    let next_num = if already_had {
                        prev_num.saturating_add(amount)
                    } else {
                        amount.saturating_sub(1)
                    };
                    skins.insert(
                        key.clone(),
                        jobj! {
                            "skin_id" => tpl_id,
                            "lv" => prev_lv,
                            "cur_exp" => prev_exp,
                            "start_lv" => prev_star,
                            "star_lv" => prev_star,
                            "num" => next_num,
                            "pos" => prev_pos,
                        },
                    );
                    self.va_config.insert("hero_skins".into(), JsonValue::Object(skins));
                    self.recalculate_fight_force();
                    *sub_drops.entry("hero_skin").or_default().entry(key).or_insert(0) += amount;
                }
                99 => { drop_map.insert("time_machine_voucher_coin".into(), jobj! { "0" => amount }); }
                _ => {
                    if let Some(ct) = CurrencyType::from_price_type(ptype) {
                        self.grant_currency(ct, amount, now_ts);
                        let next = add_scalar(&mut drop_map, ct.vnsg2_key(), amount);
                        if ct == CurrencyType::Copper {
                            drop_map.insert("silver".into(), JsonValue::from(next));
                        }
                    }
                }
            }
        }

        for (key, map_vals) in sub_drops {
            if !map_vals.is_empty() {
                drop_map.insert(key.into(), JsonValue::Object(map_vals.into_iter().map(|(k, v)| (k, JsonValue::from(v))).collect()));
            }
        }
        self.bump_revision();
        Ok(UseBagItemOutcome { consumed_template_id: tid, consumed_count: count, drop: JsonValue::Object(drop_map), granted_items, summoned_hids, bag_deltas: bag_deltas.clone() })
    }

    pub fn get_open_box_info(&self) -> JsonValue {
        let mut out: BTreeMap<String, JsonValue> = [33_001u32, 33_002, 33_003]
            .into_iter()
            .map(|tid| (tid.to_string(), jobj! { "open_times" => 0u32, "gold_open_times" => 0u32, "last_gold_open_time" => 0u64 }))
            .collect();
        if let Some(JsonValue::Object(saved)) = self.raffle_state.get("open_box") {
            for (k, v) in saved { out.insert(k.clone(), v.clone()); }
        }
        JsonValue::Object(out)
    }

    pub fn open_randgift_box_by_key(&mut self, chest_tid: u32, num: u32, now_ts: u64) -> Result<OpenBoxOutcome> {
        self.open_randgift_box(chest_tid, num, false, now_ts)
    }

    pub fn open_randgift_box_by_gold(&mut self, chest_tid: u32, num: u32, now_ts: u64) -> Result<OpenBoxOutcome> {
        self.open_randgift_box(chest_tid, num, true, now_ts)
    }

    pub fn open_randgift_box(&mut self, chest_tid: u32, num: u32, by_gold: bool, now_ts: u64) -> Result<OpenBoxOutcome> {
        if num == 0 || num > 50 {
            return Err(PlayerError::InvalidParameter("open_randgift_box num must be in 1..=50".into()));
        }
        let cur_info = self.get_open_box_info();
        let chest_key = chest_tid.to_string();
        let (mut open_times, mut gold_open_times) = cur_info.get(&chest_key).and_then(JsonValue::as_object).map_or((0, 0), |m| {
            (
                m.get("open_times").and_then(JsonValue::as_u64).unwrap_or(0) as u32,
                m.get("gold_open_times").and_then(JsonValue::as_u64).unwrap_or(0) as u32,
            )
        });

        let (mut bag_deltas, mut gold_spent) = (BagDelta::new(), 0u64);
        if by_gold {
            let (base, step, cap) = if chest_tid >= 33_003 { (40u64, 20u64, 200u64) } else { (20, 10, 100) };
            gold_spent = (0..num).map(|i| (base + u64::from(gold_open_times + i) * step).min(cap)).sum();
            self.consume_currency(CurrencyType::Gold, gold_spent, now_ts)?;
            gold_open_times = gold_open_times.saturating_add(num);
        } else {
            let paired_key = match chest_tid {
                33_001..=33_003 => chest_tid - 2_990,
                30_001..=30_003 => chest_tid + 3,
                _ => chest_tid,
            };
            let (have_chest, have_key) = (
                self.inventory.count_by_template(chest_tid) >= u64::from(num),
                self.inventory.count_by_template(paired_key) >= u64::from(num),
            );
            if have_chest && have_key && paired_key != chest_tid {
                bag_deltas.merge(self.remove_item_by_template_with_delta(chest_tid, num)?.1);
                bag_deltas.merge(self.remove_item_by_template_with_delta(paired_key, num)?.1);
            } else if have_key {
                bag_deltas.merge(self.remove_item_by_template_with_delta(paired_key, num)?.1);
            } else {
                bag_deltas.merge(self.remove_item_by_template_with_delta(chest_tid, num)?.1);
            }
        }

        let pool = [(10_010u32, 5u32), (10_012, 3), (3_113_001, 5), (50_101, 2)];
        let mut drops = Vec::with_capacity(num as usize);
        for i in 0..num {
            let (reward_tid, reward_cnt) = pool[((self.uid as usize) + (open_times as usize) + (i as usize)) % pool.len()];
            bag_deltas.merge(self.add_item_with_delta(reward_tid, reward_cnt, now_ts)?.1);
            drops.push(jobj! { "item" => jobj! { reward_tid.to_string() => reward_cnt } });
        }

        open_times = open_times.saturating_add(num);
        let mut ob_root = match self.raffle_state.remove("open_box") {
            Some(JsonValue::Object(m)) => m,
            _ => BTreeMap::new(),
        };
        ob_root.insert(chest_key, jobj! {
            "open_times" => open_times,
            "gold_open_times" => gold_open_times,
            "last_gold_open_time" => if by_gold { now_ts } else { 0 },
        });
        self.raffle_state.insert("open_box".into(), JsonValue::Object(ob_root));
        let open_box_info = self.get_open_box_info();
        self.bump_revision();
        Ok(OpenBoxOutcome { chest_tid, open_count: num, drops, gold_spent, bag_deltas, open_box_info })
    }

    fn validate_bag_expand(&self, bag_type: BagType, steps: u32, fn_name: &str) -> Result<(u32, u32)> {
        if steps == 0 {
            return Err(PlayerError::InvalidParameter(format!("{fn_name} steps must be > 0")));
        }
        let step_size = bag_type.buy_storage_step().ok_or_else(|| {
            PlayerError::InvalidParameter(format!("sub-bag '{}' is an uncapped stack bag and cannot be expanded", bag_type.vnsg2_key()))
        })?;
        let limit = bag_type.buy_storage_limit().unwrap_or(40);
        let cur_times = self.inventory.grid_open_times.get(&bag_type).copied().unwrap_or(0);
        if cur_times.saturating_add(steps) > limit {
            return Err(PlayerError::BagExpandLimitReached { bag_type: bag_type.vnsg2_key(), max_open_times: limit });
        }
        Ok((step_size, cur_times))
    }

    fn finish_bag_expand(&mut self, bag_type: BagType, step_size: u32, steps: u32, gold_spent: u64, bag_deltas: BagDelta) -> BagExpandOutcome {
        let added_grids = step_size.saturating_mul(steps);
        self.inventory.expand_bag_grids(bag_type, added_grids, steps);
        self.bump_revision();
        BagExpandOutcome {
            bag_type,
            added_grids,
            new_max_grids: self.inventory.grid_max_num[&bag_type],
            new_open_times: self.inventory.grid_open_times[&bag_type],
            gold_spent,
            bag_deltas,
        }
    }

    pub fn open_bag_grid_by_gold(&mut self, bag_type: BagType, steps: u32, now_ts: u64) -> Result<BagExpandOutcome> {
        let (step_size, cur_times) = self.validate_bag_expand(bag_type, steps, "open_bag_grid_by_gold")?;
        let gold_cost: u64 = (1..=steps).map(|i| BagType::buy_storage_gold_cost(cur_times + i)).sum();
        self.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
        Ok(self.finish_bag_expand(bag_type, step_size, steps, gold_cost, BagDelta::new()))
    }

    pub fn open_bag_grid_by_item(&mut self, bag_type: BagType, expand_item_tid: Option<u32>, steps: u32, _now_ts: u64) -> Result<BagExpandOutcome> {
        let (step_size, _) = self.validate_bag_expand(bag_type, steps, "open_bag_grid_by_item")?;
        let token_tid = expand_item_tid.unwrap_or_else(|| {
            if self.inventory.count_by_template(10_028) < u64::from(steps) && self.inventory.count_by_template(10_029) >= u64::from(steps) {
                10_029
            } else {
                10_028
            }
        });
        let (_, bag_deltas) = self.remove_item_by_template_with_delta(token_tid, steps)?;
        Ok(self.finish_bag_expand(bag_type, step_size, steps, 0, bag_deltas))
    }

    pub fn open_hero_bag_by_gold(&mut self, steps: u32, now_ts: u64) -> Result<(u32, u64)> {
        if steps == 0 {
            return Err(PlayerError::InvalidParameter("open_hero_bag_by_gold steps must be > 0".into()));
        }
        if self.hero_bag_buy_times.saturating_add(steps) > 40 {
            return Err(PlayerError::BagExpandLimitReached { bag_type: "hero", max_open_times: 40 });
        }
        let gold_cost: u64 = (1..=steps).map(|i| BagType::buy_storage_gold_cost(self.hero_bag_buy_times + i)).sum();
        self.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
        self.hero_bag_buy_times += steps;
        self.bump_revision();
        Ok((self.max_hero_capacity(), gold_cost))
    }

    fn validate_hero_removable(&self, hid: u64) -> Result<&HeroInstance> {
        let hero = self.heroes.get(&hid).ok_or(PlayerError::HeroNotFound(hid))?;
        if hero.is_protagonist() {
            return Err(PlayerError::ProtagonistCannotBeRemoved { hid });
        }
        if hero.is_lock != 0 {
            return Err(PlayerError::ResourceLockedOrDeployed(format!("hero hid={hid} is locked")));
        }
        if self.formation.is_hero_deployed(hid) {
            return Err(PlayerError::ResourceLockedOrDeployed(format!("hero hid={hid} is currently deployed in formation")));
        }
        Ok(hero)
    }

    fn apply_refinery_grants(
        &mut self,
        reward_currencies: &BTreeMap<CurrencyType, u64>,
        reward_items: &BTreeMap<u32, u32>,
        bag_deltas: &mut BagDelta,
        now_ts: u64,
    ) -> Result<()> {
        for (&ct, &amt) in reward_currencies {
            if amt > 0 { self.grant_currency(ct, amt, now_ts); }
        }
        for (&tid, &cnt) in reward_items {
            if cnt > 0 { bag_deltas.merge(self.add_item_with_delta(tid, cnt, now_ts)?.1); }
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(())
    }

    pub fn refinery_decompose(
        &mut self,
        kind: RefineryDecomposeKind,
        target_ids: &[u64],
        preview_only: bool,
        now_ts: u64,
    ) -> Result<RefineryOutcome> {
        if target_ids.is_empty() {
            return Err(PlayerError::InvalidParameter("refinery_decompose requires at least one target".into()));
        }
        let mut seen = BTreeSet::new();
        for &id in target_ids {
            if !seen.insert(id) {
                return Err(PlayerError::InvalidParameter(format!("duplicate target id={id} in refinery_decompose")));
            }
        }

        let (mut reward_currencies, mut reward_items) = (BTreeMap::new(), BTreeMap::new());
        let (mut removed_hids, mut bag_deltas) = (Vec::new(), BagDelta::new());

        if kind == RefineryDecomposeKind::Heroes {
            for &hid in target_ids {
                let hero = self.validate_hero_removable(hid)?;
                let base_soul = match gserver_data::hero_by_htid(hero.htid).map_or(4, |h| h.init_quality) {
                    6..=u8::MAX => 5_000u64, 5 => 2_500, 4 => 1_000, _ => 250,
                };
                *reward_currencies.entry(CurrencyType::HeroSoul).or_insert(0) += base_soul + u64::from(hero.evolve_level) * (base_soul / 2);
                if hero.level > 1 || hero.exp > 0 {
                    let invested_exp = u64::from(hero.level - 1) * 1_000 + hero.exp;
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(hero.level - 1) * 1_000;
                    for (pill_tid, cnt) in split_exp_into_pills(invested_exp) {
                        *reward_items.entry(pill_tid).or_insert(0) += cnt;
                    }
                }
                if hero.evolve_level > 0 {
                    *reward_items.entry(10_010).or_insert(0) += hero.evolve_level * 50;
                }
                if hero.awake_rank > 0 || hero.awake_level > 0 {
                    *reward_currencies.entry(CurrencyType::AwakeArmCoin).or_insert(0) += u64::from(hero.awake_rank * 500 + hero.awake_level * 100);
                }
                removed_hids.push(hid);
            }
            if !preview_only {
                for &hid in &removed_hids { self.heroes.remove(&hid); }
            }
        } else {
            let mut gids = Vec::with_capacity(target_ids.len());
            for &raw_id in target_ids {
                let gid = self.resolve_bag_gid_by_id_or_gid(raw_id)?;
                if gids.contains(&gid) { continue; }
                let item = self.inventory.get_by_gid(gid).expect("resolved");
                if item.is_locked() || self.formation.is_item_equipped(item.item_id) {
                    return Err(PlayerError::ResourceLockedOrDeployed(format!("item item_id={} is locked or equipped", item.item_id)));
                }
                let (class, _) = classify_template_id(item.item_template_id)?;
                let ok = match kind {
                    RefineryDecomposeKind::Arm => class == ItemClass::Arm,
                    RefineryDecomposeKind::Treasure => class == ItemClass::Treasure,
                    RefineryDecomposeKind::Awake => class == ItemClass::Awake,
                    RefineryDecomposeKind::Pet => class == ItemClass::Pet,
                    RefineryDecomposeKind::Spirit | RefineryDecomposeKind::ResolveSpirit => class == ItemClass::Spirit,
                    RefineryDecomposeKind::GodArm => class == ItemClass::GodArm,
                    RefineryDecomposeKind::GodAnimal => matches!(class, ItemClass::GodAnimal | ItemClass::TopAnimal),
                    RefineryDecomposeKind::Brochures => class == ItemClass::Brochure,
                    RefineryDecomposeKind::YanWu => class == ItemClass::YanWu,
                    RefineryDecomposeKind::SoulSkill => class == ItemClass::SoulSkill,
                    RefineryDecomposeKind::Heroes => false,
                };
                if !ok {
                    return Err(PlayerError::InvalidParameter(format!("item tid={} ({class:?}) does not match decompose kind {kind:?}", item.item_template_id)));
                }
                gids.push(gid);
            }
            for gid in gids {
                let item = self.inventory.get_by_gid(gid).cloned().expect("verified");
                self.accumulate_item_refund(&item, true, &mut reward_currencies, &mut reward_items);
                if !preview_only {
                    bag_deltas.merge(self.remove_item_by_gid_with_delta(gid, item.item_num)?.1);
                }
            }
        }

        if !preview_only {
            self.apply_refinery_grants(&reward_currencies, &reward_items, &mut bag_deltas, now_ts)?;
        }
        let (reward_dict, reward_triplets) = build_refinery_reward_views(&reward_currencies, &reward_items);
        Ok(RefineryOutcome { gold_spent: 0, reward_currencies, reward_items, reward_dict, reward_triplets, removed_hids, reset_hid: None, reset_item_id: None, bag_deltas })
    }

    pub fn refinery_reborn(
        &mut self,
        kind: RefineryRebornKind,
        target_id: u64,
        keep_destiny: Option<bool>,
        preview_only: bool,
        now_ts: u64,
    ) -> Result<RefineryOutcome> {
        const REBORN_GOLD_COST: u64 = 50;
        if !preview_only && self.currency(CurrencyType::Gold) < REBORN_GOLD_COST {
            return Err(PlayerError::InsufficientCurrency { currency: CurrencyType::Gold.vnsg2_key(), available: self.currency(CurrencyType::Gold), required: REBORN_GOLD_COST });
        }

        let (mut reward_currencies, mut reward_items) = (BTreeMap::new(), BTreeMap::new());
        let (mut reset_hid, mut reset_item_id, mut bag_deltas) = (None, None, BagDelta::new());

        match kind {
            RefineryRebornKind::Hero | RefineryRebornKind::OrangeHero => {
                let hero = self.validate_hero_removable(target_id)?;
                let preserve_dest = keep_destiny.unwrap_or(false);
                if !(hero.level > 1 || hero.exp > 0 || hero.evolve_level > 0 || hero.upgrade_level > 0
                    || hero.awake_rank > 0 || hero.awake_level > 0 || hero.hero_star_level > 1 || (!preserve_dest && hero.destiny > 0))
                {
                    return Err(PlayerError::InvalidParameter(format!("hero hid={target_id} is already Lv.1 with zero invested resources")));
                }
                if hero.level > 1 || hero.exp > 0 {
                    let invested_exp = u64::from(hero.level - 1) * 1_000 + hero.exp;
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(hero.level - 1) * 1_000;
                    for (pill_tid, cnt) in split_exp_into_pills(invested_exp) {
                        *reward_items.entry(pill_tid).or_insert(0) += cnt;
                    }
                }
                if hero.evolve_level > 0 {
                    *reward_items.entry(10_010).or_insert(0) += hero.evolve_level * 50;
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(hero.evolve_level) * 10_000;
                    if hero.evolve_level >= 4 && (100..10_000).contains(&hero.htid) {
                        let frag_tid = 50_000 + (hero.htid % 10_000);
                        if classify_template_id(frag_tid).is_ok() {
                            let per_copy = gserver_data::hero_by_htid(hero.htid).map_or(80, |h| u32::from(h.fragment_count));
                            *reward_items.entry(frag_tid).or_insert(0) += (hero.evolve_level - 3) * per_copy;
                        }
                    }
                }
                if hero.upgrade_level > 0 {
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(hero.upgrade_level) * 20_000;
                }
                if hero.awake_rank > 0 || hero.awake_level > 0 {
                    *reward_currencies.entry(CurrencyType::AwakeArmCoin).or_insert(0) += u64::from(hero.awake_rank * 500 + hero.awake_level * 100);
                }
                if !preserve_dest && hero.destiny > 0 {
                    *reward_items.entry(10_015).or_insert(0) += hero.destiny * 10;
                }
                if !preview_only {
                    self.consume_currency(CurrencyType::Gold, REBORN_GOLD_COST, now_ts)?;
                    let h = self.heroes.get_mut(&target_id).expect("verified");
                    (h.level, h.exp, h.evolve_level, h.upgrade_level, h.awake_rank, h.awake_level, h.hero_star_level, h.hero_star_pos) = (1, 0, 0, 0, 0, 0, 1, 0);
                    if !preserve_dest { h.destiny = 0; }
                }
                reset_hid = Some(target_id);
            }
            RefineryRebornKind::HeroPill => {
                let hero = self.heroes.get(&target_id).ok_or(PlayerError::HeroNotFound(target_id))?;
                let (norm_rank, norm_level, cur_cfg_id, _, cur_pill_map) = hero.normalized_pill_view();
                let level_steps = if norm_rank >= 7 { 35 } else { norm_rank * 5 + norm_level };
                let pill_cnt = level_steps + (cur_pill_map.len() as u32);
                if pill_cnt == 0 {
                    return Err(PlayerError::InvalidParameter("hero has no inlaid pills to reborn".into()));
                }
                if level_steps > 0 {
                    *reward_items.entry(1_200_101).or_insert(0) += level_steps;
                }
                let cur_costs = pill_config_cost_items(cur_cfg_id);
                for (pos_str, val) in &cur_pill_map {
                    let pos = pos_str.parse::<usize>().unwrap_or(1).clamp(1, cur_costs.len());
                    let fallback_tid = cur_costs[pos - 1].0;
                    let pill_tid = val
                        .as_u64()
                        .and_then(|v| u32::try_from(v).ok())
                        .filter(|&t| is_authentic_item_pill_tid(t))
                        .unwrap_or(fallback_tid);
                    *reward_items.entry(pill_tid).or_insert(0) += 1;
                }
                *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(pill_cnt) * 5_000;
                if !preview_only {
                    self.consume_currency(CurrencyType::Gold, REBORN_GOLD_COST, now_ts)?;
                    let h = self.heroes.get_mut(&target_id).expect("verified");
                    (h.hero_pill_rank, h.hero_pill_level) = (0, 0);
                    h.va_inlay.clear();
                }
                reset_hid = Some(target_id);
            }
            RefineryRebornKind::Dress => {
                if let Ok(gid) = self.resolve_bag_gid_by_id_or_gid(target_id) {
                    let item = self.inventory.get_by_gid(gid).cloned().expect("resolved");
                    let lv = item.va_item_text.get("dress_level").or_else(|| item.va_item_text.get("reinforce_level")).and_then(JsonValue::as_u64).unwrap_or(1) as u32;
                    if lv <= 1 { return Err(PlayerError::InvalidParameter("dress item is already Lv.1".into())); }
                    *reward_items.entry(10_015).or_insert(0) += (lv - 1) * 5;
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(lv - 1) * 10_000;
                    if !preview_only {
                        self.consume_currency(CurrencyType::Gold, REBORN_GOLD_COST, now_ts)?;
                        if let Some(it) = self.inventory.get_mut_by_gid(gid) {
                            it.va_item_text = default_va_item_text(ItemClass::Dress);
                            bag_deltas.record_item(it.clone());
                            reset_item_id = Some(it.item_id);
                        }
                    }
                } else {
                    let fid = u32::try_from(target_id).map_err(|_| PlayerError::ItemNotFound(format!("dress id={target_id} not found")))?;
                    let lv = self.dress_info.get(&fid).copied().ok_or_else(|| PlayerError::ItemNotFound(format!("dress {fid} not in dress_info")))?;
                    if lv <= 1 { return Err(PlayerError::InvalidParameter("dress is already Lv.1".into())); }
                    *reward_items.entry(10_015).or_insert(0) += (lv - 1) * 5;
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(lv - 1) * 10_000;
                    if !preview_only {
                        self.consume_currency(CurrencyType::Gold, REBORN_GOLD_COST, now_ts)?;
                        self.dress_info.insert(fid, 1); self.recalculate_fight_force();
                    }
                }
            }
            _ => {
                let gid = self.resolve_bag_gid_by_id_or_gid(target_id)?;
                let item = self.inventory.get_by_gid(gid).cloned().expect("resolved");
                if item.is_locked() || self.formation.is_item_equipped(item.item_id) {
                    return Err(PlayerError::ResourceLockedOrDeployed(format!("item item_id={} is locked or equipped", item.item_id)));
                }
                let (class, _) = classify_template_id(item.item_template_id)?;
                self.accumulate_item_refund(&item, false, &mut reward_currencies, &mut reward_items);
                if reward_currencies.is_empty() && reward_items.is_empty() {
                    return Err(PlayerError::InvalidParameter(format!("item item_id={} is already at base level with zero invested resources", item.item_id)));
                }
                reset_item_id = Some(item.item_id);
                if !preview_only {
                    self.consume_currency(CurrencyType::Gold, REBORN_GOLD_COST, now_ts)?;
                    if let Some(it) = self.inventory.get_mut_by_gid(gid) {
                        it.va_item_text = default_va_item_text(class);
                        bag_deltas.record_item(it.clone());
                    }
                }
            }
        }

        let gold_spent = if preview_only { 0 } else { REBORN_GOLD_COST };
        if !preview_only {
            self.apply_refinery_grants(&reward_currencies, &reward_items, &mut bag_deltas, now_ts)?;
        }
        let (reward_dict, reward_triplets) = build_refinery_reward_views(&reward_currencies, &reward_items);
        Ok(RefineryOutcome { gold_spent, reward_currencies, reward_items, reward_dict, reward_triplets, removed_hids: Vec::new(), reset_hid, reset_item_id, bag_deltas })
    }

    fn accumulate_item_refund(
        &self,
        item: &BagItem,
        include_base_melt_value: bool,
        currencies: &mut BTreeMap<CurrencyType, u64>,
        items: &mut BTreeMap<u32, u32>,
    ) {
        let Ok((class, _)) = classify_template_id(item.item_template_id) else { return; };
        let reinf_lv = va_u32(item, "reinforce_level", 1);
        let reinf_cost = item.va_item_text.get("reinforce_cost").and_then(JsonValue::as_u64)
            .unwrap_or_else(|| u64::from(reinf_lv.saturating_sub(1)) * 2_000);
        let prog_lv = va_u32(item, "progress_level", 0);
        let prog_exp = va_u32(item, "progress_exp", 0);
        let up_lv = va_u32(item, "upgrade_level", 0);
        let star_lv = va_u32(item, "star_level", 0);
        let total_exp = va_u64(item, "total_exp", 0);

        if reinf_cost > 0 { *currencies.entry(CurrencyType::Copper).or_insert(0) += reinf_cost; }
        let mut add_cur = |ct: CurrencyType, amt: u64| {
            if amt > 0 { *currencies.entry(ct).or_insert(0) += amt; }
        };

        match class {
            ItemClass::Arm => {
                if include_base_melt_value {
                    add_cur(CurrencyType::Copper, default_sell_copper_per_unit(item.item_template_id, class));
                    *items.entry(10_012).or_insert(0) += 2;
                }
                if prog_lv > 0 || prog_exp > 0 {
                    *items.entry(10_012).or_insert(0) += prog_lv * 5 + (prog_exp / 100).max(1);
                }
                add_cur(CurrencyType::Copper, u64::from(star_lv) * 10_000);
            }
            ItemClass::Treasure => {
                if include_base_melt_value { add_cur(CurrencyType::Copper, 15_000); }
                let reinf_exp = va_u64(item, "reinforce_exp", 0);
                if reinf_lv > 1 || reinf_exp > 0 {
                    add_cur(CurrencyType::Copper, u64::from(reinf_lv.saturating_sub(1)) * 5_000 + reinf_exp * 10);
                }
                if prog_lv > 0 { *items.entry(10_014).or_insert(0) += prog_lv * 10; }
            }
            ItemClass::Awake => {
                if include_base_melt_value { add_cur(CurrencyType::AwakeArmCoin, 500); }
                if reinf_lv > 1 || prog_lv > 0 {
                    add_cur(CurrencyType::AwakeArmCoin, u64::from(reinf_lv.saturating_sub(1)) * 100 + u64::from(prog_lv) * 300);
                    if prog_lv > 0 { *items.entry(10_015).or_insert(0) += prog_lv * 5; }
                }
            }
            ItemClass::Pet => {
                if include_base_melt_value { add_cur(CurrencyType::PetCoin, 500); }
                add_cur(CurrencyType::PetCoin, u64::from(reinf_lv.saturating_sub(1)) * 100 + u64::from(prog_lv.saturating_sub(1)) * 300);
            }
            ItemClass::Spirit => {
                if include_base_melt_value { add_cur(CurrencyType::SpiritCoin, 200); }
                add_cur(CurrencyType::SpiritCoin, total_exp.max(u64::from(reinf_lv.saturating_sub(1)) * 250) + u64::from(prog_lv) * 500);
            }
            ItemClass::GodArm => {
                if include_base_melt_value { add_cur(CurrencyType::GodarmCoin, 500); }
                add_cur(CurrencyType::GodarmCoin, u64::from(up_lv) * 150 + u64::from(prog_lv) * 400);
            }
            ItemClass::GodAnimal | ItemClass::TopAnimal => {
                if include_base_melt_value { add_cur(CurrencyType::GodanimalCoin, 500); }
                add_cur(CurrencyType::GodanimalCoin, u64::from(reinf_lv.saturating_sub(1)) * 150 + u64::from(prog_lv + star_lv) * 400);
            }
            ItemClass::Brochure => {
                if include_base_melt_value { add_cur(CurrencyType::BrochureCoin, 300); }
                add_cur(CurrencyType::BrochureCoin, u64::from(reinf_lv + prog_lv) * 200);
            }
            ItemClass::SoulStone | ItemClass::SoulJade => {
                let wash_num = va_u64(item, "wash_num", 0);
                if up_lv > 0 || star_lv > 0 || wash_num > 0 {
                    add_cur(CurrencyType::Copper, u64::from(up_lv + star_lv) * 20_000);
                    add_cur(CurrencyType::HunshixilianCoin, wash_num * 30 + u64::from(up_lv) * 20);
                }
            }
            _ => {
                if include_base_melt_value { add_cur(CurrencyType::Copper, 5_000); }
                add_cur(CurrencyType::Copper, u64::from(reinf_lv.saturating_sub(1) + prog_lv + up_lv + star_lv) * 5_000);
            }
        }
    }

    pub fn compose_hero_from_frag(
        &mut self,
        frag_tid: u32,
        count: u32,
        data_store: Option<&gserver_data::GameDataStore>,
        _now_ts: u64,
    ) -> Result<ComposeHeroOutcome> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter("compose_hero_from_frag count must be > 0".into()));
        }
        let (class, _) = classify_template_id(frag_tid)?;
        if class != ItemClass::HeroFragment {
            return Err(PlayerError::InvalidParameter(format!("tid={frag_tid} is {class:?}, expected HeroFragment (50001..=60000)")));
        }

        let resolved = data_store
            .and_then(|ds| lookup_item_db_row(ds, frag_tid, self.is_tm_profile()))
            .and_then(|row| {
                let htid = parse_db_u64(row.get("composit_hero_id").or_else(|| row.get("aimItem")).or_else(|| row.get("composit_id"))).unwrap_or(0) as u32;
                let need = parse_db_u64(row.get("need_part_num").or_else(|| row.get("frag_count")).or_else(|| row.get("maxStack")).or_else(|| row.get("top_limit"))).unwrap_or(0) as u32;
                (htid > 0 && (1..=500).contains(&need)).then_some((htid, need))
            })
            .or_else(|| gserver_data::HEROES.iter().find(|h| h.fragment_tid == frag_tid).map(|h| (h.htid, u32::from(h.fragment_count.max(1)))))
            .unwrap_or_else(|| {
                let htid = frag_tid - 50_000;
                let need = match gserver_data::hero_by_htid(htid).map(|h| h.init_quality) {
                    Some(6..=u8::MAX) => 120,
                    Some(5) => 80,
                    Some(4) => 40,
                    _ if htid < 400 => 80,
                    _ => 40,
                };
                (htid, need)
            });
        let (htid, frag_need) = resolved;

        if gserver_data::is_protagonist_htid(htid) || htid == 0 {
            return Err(PlayerError::InvalidParameter(format!("invalid synthesized hero htid={htid} for fragment {frag_tid}")));
        }
        if (self.heroes.len() as u32).saturating_add(count) > self.max_hero_capacity() {
            return Err(PlayerError::HeroBagFull { max_heroes: self.max_hero_capacity() });
        }

        let total_frags = frag_need.saturating_mul(count);
        let (_, bag_deltas) = self.remove_item_by_template_with_delta(frag_tid, total_frags)?;
        let (mut summoned_hids, mut heroes) = (Vec::with_capacity(count as usize), Vec::with_capacity(count as usize));
        for _ in 0..count {
            let hid = self.summon_hero(htid, 1)?;
            summoned_hids.push(hid);
            heroes.push(self.heroes[&hid].clone());
        }
        Ok(ComposeHeroOutcome { frag_tid, consumed_frags: total_frags, heroes, summoned_hids, bag_deltas })
    }

    pub fn resolve_item_frag_recipe(
        frag_tid: u32,
        data_store: Option<&gserver_data::GameDataStore>,
    ) -> Result<(u32, u32)> {
        if let Some(row) = data_store.and_then(|ds| lookup_item_db_row(ds, frag_tid, false)) {
            let aim = parse_db_u64(row.get("aimItem").or_else(|| row.get("composit_id")).or_else(|| row.get("composit_item_id")).or_else(|| row.get("composite_after")).or_else(|| row.get("after"))).unwrap_or(0) as u32;
            let need = parse_db_u64(row.get("need_part_num").or_else(|| row.get("frag_count")).or_else(|| row.get("composite_number")).or_else(|| row.get("maxStack")))
                .unwrap_or_else(|| if row.get("after").is_some() { 3 } else { 0 }) as u32;
            if aim > 0 && need > 0 && classify_template_id(aim).is_ok() {
                return Ok((aim, need));
            }
        }
        let (class, _) = classify_template_id(frag_tid)?;
        let (aim, need) = match class {
            ItemClass::ArmFragment => (100_000 + (frag_tid - 3_100_000).clamp(1, 79_999), 20),
            ItemClass::TreasureFragment => {
                let off = if frag_tid >= 400_000_001 { ((frag_tid - 400_000_000) % 19_999).max(1) } else { (frag_tid - 3_200_000).clamp(1, 19_999) };
                (180_000 + off, 20)
            }
            ItemClass::AwakeFragment => (300_000 + (frag_tid - 3_300_000), 20),
            ItemClass::PetFragment => (400_000 + (frag_tid - 3_400_000), 40),
            ItemClass::GodArmFragment => (500_000 + (frag_tid - 3_500_000), 40),
            ItemClass::GodAnimalFragment => (600_000 + (frag_tid - 3_600_000), 50),
            ItemClass::TopAnimalFragment => (5_400_000 + (frag_tid - 5_500_000), 50),
            ItemClass::HeroLegendFragment => (700_000 + (frag_tid - 3_700_000), 30),
            ItemClass::BrochureFragment => (800_000 + (frag_tid - 3_800_000), 30),
            ItemClass::YanWuFragment => (3_900_000 + (frag_tid - 4_000_000), 20),
            ItemClass::YanWuSoul if frag_tid < 4_200_000 => (frag_tid + 1, 3),
            ItemClass::CounsellorFragment => (4_300_000 + (frag_tid - 4_200_000), 50),
            ItemClass::CounsellorEquipFragment => (4_400_000 + (frag_tid - 4_500_000), 30),
            ItemClass::SoulStoneFragment => (4_600_000 + (frag_tid - 4_700_000), 40),
            ItemClass::SoulJadeFragment => (4_800_000 + (frag_tid - 4_900_000), 40),
            ItemClass::SoulSkillFragment => (1_400_000 + (frag_tid - 1_900_000), 40),
            ItemClass::Gem if frag_tid < 1_100_000 => (frag_tid + 1, 3),
            ItemClass::GodArmGem if frag_tid < 1_200_000 => (frag_tid + 1, 2),
            ItemClass::Normal if frag_tid < 20_000 => (frag_tid + 1, 5),
            _ => return Err(PlayerError::InvalidParameter(format!("tid={frag_tid} ({class:?}) is not a synthesizable item fragment"))),
        };
        classify_template_id(aim)?;
        Ok((aim, need))
    }

    pub fn compose_item_from_frag(
        &mut self,
        frag_tid: u32,
        count: u32,
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<ComposeItemOutcome> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter("compose_item_from_frag count must be > 0".into()));
        }
        let (aim_tid, need_num) = Self::resolve_item_frag_recipe(frag_tid, data_store)?;
        let (_, aim_bag) = classify_template_id(aim_tid)?;
        if !aim_bag.is_template_stackable(aim_tid) {
            self.ensure_bag_grid_capacity(aim_bag, count)?;
        }
        let total_frags = need_num.saturating_mul(count);
        let (_, mut bag_deltas) = self.remove_item_by_template_with_delta(frag_tid, total_frags)?;
        let (created_items, add_delta) = self.add_item_with_delta(aim_tid, count, now_ts)?;
        bag_deltas.merge(add_delta);
        Ok(ComposeItemOutcome { created_items, consumed_fragments: BTreeMap::from([(frag_tid, total_frags)]), bag_deltas })
    }

    pub fn quick_compose_from_frag(
        &mut self,
        bag_filter: Option<BagType>,
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<ComposeItemOutcome> {
        let candidate_bags: &[BagType] = match bag_filter.as_ref() {
            Some(bt) => std::slice::from_ref(bt),
            None => &[
                BagType::Fragment, BagType::TreasureFragment, BagType::AwakeFragment, BagType::PetFragment,
                BagType::GodArmFragment, BagType::GodAnimalFragment, BagType::TopAnimalFragment, BagType::HeroLegendFragment,
                BagType::BrochureFragment, BagType::YanWuFragment, BagType::CounsellorFragment,
                BagType::CounsellorEquipFragment, BagType::SoulStoneFragment, BagType::SoulJadeFragment,
            ],
        };
        let frag_tids: BTreeSet<u32> = candidate_bags.iter()
            .filter_map(|bt| self.inventory.bags.get(bt))
            .flat_map(|sub| sub.values().map(|it| it.item_template_id))
            .collect();

        let (mut created_items, mut consumed_fragments, mut bag_deltas) = (Vec::new(), BTreeMap::new(), BagDelta::new());
        for frag_tid in frag_tids {
            let Ok((aim_tid, need_num)) = Self::resolve_item_frag_recipe(frag_tid, data_store) else { continue; };
            let mut max_make = (self.inventory.count_by_template(frag_tid) as u32) / need_num;
            if max_make == 0 { continue; }
            let (_, aim_bag) = classify_template_id(aim_tid)?;
            if !aim_bag.is_template_stackable(aim_tid) {
                let (used, max_grids) = self.bag_grid_usage(aim_bag);
                max_make = max_make.min(max_grids.saturating_sub(used));
            }
            if max_make > 0 {
                let out = self.compose_item_from_frag(frag_tid, max_make, data_store, now_ts)?;
                created_items.extend(out.created_items);
                for (k, v) in out.consumed_fragments { *consumed_fragments.entry(k).or_insert(0) += v; }
                bag_deltas.merge(out.bag_deltas);
            }
        }
        Ok(ComposeItemOutcome { created_items, consumed_fragments, bag_deltas })
    }

    fn resolve_treasure_compose_parts(&self, treasure_tid: u32) -> Result<Vec<(u32, u32)>> {
        let (class, _) = classify_template_id(treasure_tid)?;
        if class != ItemClass::Treasure {
            return Err(PlayerError::InvalidParameter(format!("tid={treasure_tid} is {class:?}, expected Treasure (180001..=200000)")));
        }
        let offset = treasure_tid - 180_000;
        for base in [400_000_000u32.saturating_add(offset.saturating_mul(10)), 3_200_000u32.saturating_add(offset.saturating_mul(10))] {
            let parts: Vec<(u32, u32)> = (1..=6u32)
                .map(|p| base.saturating_add(p))
                .filter(|&cand| classify_template_id(cand).is_ok() && self.inventory.count_by_template(cand) > 0)
                .map(|cand| (cand, 1))
                .collect();
            if parts.len() >= 3 { return Ok(parts); }
        }
        let direct_frag = 3_200_000 + offset;
        if self.inventory.count_by_template(direct_frag) > 0 {
            return Ok(vec![(direct_frag, 20)]);
        }
        let b = 3_200_000 + offset * 10;
        Ok(vec![(b + 1, 1), (b + 2, 1), (b + 3, 1)])
    }

    pub fn compose_treasure(
        &mut self,
        treasure_tid: u32,
        count: u32,
        _data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<ComposeItemOutcome> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter("compose_treasure count must be > 0".into()));
        }
        let parts = self.resolve_treasure_compose_parts(treasure_tid)?;
        for &(frag_tid, per_unit) in &parts {
            let (req, avail) = (u64::from(per_unit.saturating_mul(count)), self.inventory.count_by_template(frag_tid));
            if avail < req {
                return Err(PlayerError::InsufficientItemCount { template_id: frag_tid, available: avail, required: req });
            }
        }
        self.ensure_bag_grid_capacity(BagType::Treasure, count)?;

        let (mut bag_deltas, mut consumed_fragments) = (BagDelta::new(), BTreeMap::new());
        for (frag_tid, per_unit) in parts {
            let take = per_unit * count;
            bag_deltas.merge(self.remove_item_by_template_with_delta(frag_tid, take)?.1);
            *consumed_fragments.entry(frag_tid).or_insert(0) += take;
        }
        let (created_items, add_d) = self.add_item_with_delta(treasure_tid, count, now_ts)?;
        bag_deltas.merge(add_d);
        Ok(ComposeItemOutcome { created_items, consumed_fragments, bag_deltas })
    }

    pub fn one_key_compose_treasure(
        &mut self,
        treasure_tid: u32,
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<ComposeItemOutcome> {
        let parts = self.resolve_treasure_compose_parts(treasure_tid)?;
        let (used, max_grids) = self.bag_grid_usage(BagType::Treasure);
        let max_count = parts.iter()
            .fold(max_grids.saturating_sub(used), |acc, &(frag_tid, per_unit)| acc.min((self.inventory.count_by_template(frag_tid) as u32) / per_unit.max(1)));
        if max_count == 0 {
            let (first_frag, per_unit) = parts[0];
            return Err(PlayerError::InsufficientItemCount { template_id: first_frag, available: self.inventory.count_by_template(first_frag), required: u64::from(per_unit) });
        }
        self.compose_treasure(treasure_tid, max_count, data_store, now_ts)
    }

    fn ensure_unique_htid_for_deployment(&self, hid: u64, ig_sq: Option<u8>, ig_pt: Option<u8>, ig_bd: Option<u8>) -> Result<()> {
        let target_htid = self.heroes.get(&hid).ok_or(PlayerError::HeroNotFound(hid))?.htid;
        for (map, ig) in [(&self.formation.position, ig_sq), (&self.formation.partner, ig_pt), (&self.formation.buddy, ig_bd)] {
            for (&s, &other_hid) in map {
                if Some(s) != ig && other_hid != 0 && other_hid != hid && self.heroes.get(&other_hid).is_some_and(|o| o.htid == target_htid) {
                    return Err(PlayerError::DuplicateHeroTemplateInSquad { htid: target_htid });
                }
            }
        }
        Ok(())
    }

    pub fn set_hero_to_position(&mut self, slot: u8, hid: u64) -> Result<Option<u64>> { self.set_squad_slot(slot, hid) }

    pub fn set_squad_slot(&mut self, slot: u8, hid: u64) -> Result<Option<u64>> {
        if !(1..=6).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("squad slot must be in 1..=6, got {slot}")));
        }
        if !self.heroes.contains_key(&hid) {
            return Err(PlayerError::HeroNotFound(hid));
        }
        if self.formation.partner.values().chain(self.formation.buddy.values()).any(|&h| h == hid) {
            return Err(PlayerError::InvalidFormationSlot(format!("hero hid={hid} is currently in partner/buddy and must be removed first")));
        }
        if let Some(&old_hid) = self.formation.position.get(&slot) {
            if old_hid == hid { return Ok(Some(old_hid)); }
            if old_hid == self.protagonist_hid && !self.formation.position.values().any(|&h| h == hid) {
                return Err(PlayerError::ProtagonistCannotBeRemoved { hid: old_hid });
            }
        }
        self.ensure_unique_htid_for_deployment(hid, Some(slot), None, None)?;
        if let Some(prev_slot) = self.formation.squad_slot_of(hid) {
            self.trans_hero(prev_slot, slot)?;
            return Ok(self.formation.position.get(&prev_slot).copied());
        }
        let prev_hid = self.formation.position.insert(slot, hid);
        if let Some(old_h) = prev_hid {
            for cell_hid in self.formation.grid_formation.values_mut() {
                if *cell_hid == old_h { *cell_hid = hid; }
            }
        }
        self.formation.sync_grid_with_squad();
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(prev_hid)
    }

    pub fn unset_hero_from_position(&mut self, slot: u8) -> Result<(u64, BagDelta)> {
        if !(1..=6).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("squad slot must be in 1..=6, got {slot}")));
        }
        let hid = self.formation.position.get(&slot).copied().ok_or_else(|| PlayerError::InvalidFormationSlot(format!("squad slot {slot} is already empty")))?;
        if hid == self.protagonist_hid {
            return Err(PlayerError::ProtagonistCannotBeRemoved { hid });
        }

        let mut to_return: Vec<BagItem> = [&self.formation.arming, &self.formation.spirit, &self.formation.yan_wu, &self.formation.brochure, &self.formation.soul_skill]
            .into_iter()
            .filter_map(|outer| outer.get(&slot))
            .flat_map(|m| m.values().cloned())
            .collect();
        for single in [&self.formation.soul_stone, &self.formation.soul_jade] {
            if let Some(it) = single.get(&slot) { to_return.push(it.clone()); }
        }

        let mut needed_per_bag: BTreeMap<BagType, u32> = BTreeMap::new();
        for item in &to_return {
            let (_, bt) = classify_template_id(item.item_template_id)?;
            if !bt.is_template_stackable(item.item_template_id) {
                *needed_per_bag.entry(bt).or_insert(0) += 1;
            }
        }
        for (bt, need) in needed_per_bag {
            self.ensure_bag_grid_capacity(bt, need)?;
        }

        let mut delta = BagDelta::new();
        for item in to_return {
            delta.record_item(self.inventory.insert_instance(item)?);
        }
        for outer in [&mut self.formation.arming, &mut self.formation.spirit, &mut self.formation.yan_wu, &mut self.formation.brochure, &mut self.formation.soul_skill] {
            if let Some(m) = outer.get_mut(&slot) { m.clear(); }
        }
        self.formation.soul_stone.remove(&slot);
        self.formation.soul_jade.remove(&slot);
        self.formation.attr_skins.remove(&slot);
        self.formation.position.remove(&slot);
        self.formation.sync_grid_with_squad();
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((hid, delta))
    }

    pub fn unset_squad_slot(&mut self, slot: u8) -> Result<u64> { Ok(self.unset_hero_from_position(slot)?.0) }
    pub fn swap_squad_slots(&mut self, slot_a: u8, slot_b: u8) -> Result<()> { self.trans_hero(slot_a, slot_b) }

    pub fn trans_hero(&mut self, slot_a: u8, slot_b: u8) -> Result<()> {
        if !(1..=6).contains(&slot_a) || !(1..=6).contains(&slot_b) {
            return Err(PlayerError::InvalidFormationSlot("squad slots must be in 1..=6".into()));
        }
        if slot_a == slot_b { return Ok(()); }
        let (a, b) = (self.formation.position.remove(&slot_a), self.formation.position.remove(&slot_b));
        if let Some(hid_a) = a { self.formation.position.insert(slot_b, hid_a); }
        if let Some(hid_b) = b { self.formation.position.insert(slot_a, hid_b); }
        if let (Some(hid_a), Some(hid_b)) = (a, b) {
            for val in self.formation.grid_formation.values_mut() {
                if *val == hid_a { *val = hid_b; } else if *val == hid_b { *val = hid_a; }
            }
        }
        self.formation.sync_grid_with_squad();
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(())
    }

    fn validate_battle_grid_map(&self, grid_map: &BTreeMap<u8, u64>, strict_visible: bool) -> Result<()> {
        let mut placed_hids = BTreeSet::new();
        for (&grid_pos, &hid) in grid_map {
            if strict_visible && !is_valid_battle_grid_cell(grid_pos) {
                return Err(PlayerError::InvalidFormationSlot(format!("battle grid cell must be in {{2, 3, 5, 6, 8, 9}}, got {grid_pos}")));
            } else if !strict_visible && !(1..=9).contains(&grid_pos) {
                return Err(PlayerError::InvalidFormationSlot(format!("battle grid cell must be in 1..=9, got {grid_pos}")));
            }
            if hid == 0 {
                return Err(PlayerError::InvalidFormationSlot("battle grid map must omit empty cells instead of storing hid=0".into()));
            }
            if !placed_hids.insert(hid) {
                return Err(PlayerError::InvalidFormationSlot(format!("duplicate hid={hid} in battle grid")));
            }
        }
        let active_hids: BTreeSet<u64> = self.formation.position.values().copied().collect();
        if placed_hids != active_hids {
            return Err(PlayerError::InvalidFormationSlot("grid_formation must contain the exact set of active squad hids".into()));
        }
        Ok(())
    }

    pub fn set_battle_grid(&mut self, grid_map: BTreeMap<u8, u64>) -> Result<()> {
        self.validate_battle_grid_map(&grid_map, true)?;
        self.formation.grid_formation = grid_map;
        self.bump_revision();
        Ok(())
    }

    pub fn set_grid_formation(&mut self, grid_map: BTreeMap<u8, u64>) -> Result<()> {
        self.validate_battle_grid_map(&grid_map, false)?;
        let (mut sanitized, mut needs_remap) = (BTreeMap::new(), Vec::new());
        for (cell, hid) in grid_map {
            if is_valid_battle_grid_cell(cell) { sanitized.insert(cell, hid); } else { needs_remap.push((cell, hid)); }
        }
        for (old_cell, hid) in needs_remap {
            let preferred = match old_cell { 1 => 2, 4 => 5, 7 => 8, _ => 3 };
            if !sanitized.contains_key(&preferred) {
                sanitized.insert(preferred, hid);
            } else if let Some(g) = DEFAULT_SQUAD_TO_GRID.into_iter().find(|g| !sanitized.contains_key(g)) {
                sanitized.insert(g, hid);
            }
        }
        self.formation.grid_formation = sanitized;
        self.bump_revision();
        Ok(())
    }

    fn deploy_support_slot(&mut self, slot: u8, max_slot: u8, label: &str, is_buddy: bool, hid: u64) -> Result<Option<u64>> {
        if !(1..=max_slot).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("{label} slot must be in 1..={max_slot}, got {slot}")));
        }
        if hid == 0 {
            let prev = if is_buddy {
                crate::formation::FormationState::update_buddy_slot_and_recalc(self, slot, 0)
            } else {
                crate::formation::FormationState::update_partner_slot_and_recalc(self, slot, 0)
            };
            self.bump_revision();
            return Ok(prev);
        }
        let hero = self.heroes.get(&hid).ok_or(PlayerError::HeroNotFound(hid))?;
        if hero.is_protagonist() {
            return Err(PlayerError::ProtagonistCannotBeRemoved { hid });
        }
        let other_map = if is_buddy { &self.formation.partner } else { &self.formation.buddy };
        if self.formation.position.values().chain(other_map.values()).any(|&h| h == hid) {
            return Err(PlayerError::InvalidFormationSlot(format!("hero hid={hid} is already deployed in another formation table")));
        }
        self.ensure_unique_htid_for_deployment(hid, None, (!is_buddy).then_some(slot), is_buddy.then_some(slot))?;
        let prev = if is_buddy {
            crate::formation::FormationState::update_buddy_slot_and_recalc(self, slot, hid)
        } else {
            crate::formation::FormationState::update_partner_slot_and_recalc(self, slot, hid)
        };
        self.bump_revision();
        Ok(prev)
    }

    pub fn open_partner(&mut self, slot: u8, gold_cost: u64, now_ts: u64) -> Result<()> {
        if !(1..=12).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("partner slot must be in 1..=12, got {slot}")));
        }
        if gold_cost > 0 { self.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?; }
        self.formation.partner.entry(slot).or_insert(0);
        self.bump_revision();
        Ok(())
    }

    pub fn open_partner_slot(&mut self, slot: u8) -> Result<()> { self.open_partner(slot, 0, 0) }
    pub fn set_partner(&mut self, slot: u8, hid: u64) -> Result<Option<u64>> { self.set_partner_slot(slot, hid) }
    pub fn set_partner_slot(&mut self, slot: u8, hid: u64) -> Result<Option<u64>> { self.deploy_support_slot(slot, 12, "partner", false, hid) }

    pub fn unset_multi_partner(&mut self, slots: Option<&[u8]>) -> Result<Vec<u64>> {
        let targets: Vec<u8> = slots.map_or_else(|| self.formation.partner.keys().copied().collect(), <[u8]>::to_vec);
        for &s in &targets {
            if !(1..=12).contains(&s) {
                return Err(PlayerError::InvalidFormationSlot(format!("partner slot must be in 1..=12, got {s}")));
            }
        }
        let removed = crate::formation::FormationState::clear_partner_slots_and_recalc(self, &targets);
        self.bump_revision();
        Ok(removed)
    }

    pub fn open_buddy(&mut self, slot: u8, gold_cost: u64, now_ts: u64) -> Result<()> {
        if !(1..=8).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("buddy slot must be in 1..=8, got {slot}")));
        }
        if gold_cost > 0 { self.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?; }
        self.formation.buddy.entry(slot).or_insert(0);
        self.formation.buddy_level_info.entry(slot).or_insert(1);
        self.bump_revision();
        Ok(())
    }

    pub fn set_buddy(&mut self, slot: u8, hid: u64) -> Result<Option<u64>> { self.deploy_support_slot(slot, 8, "buddy", true, hid) }

    pub fn buddy_lv_up(&mut self, slot: u8, copper_cost: u64, now_ts: u64) -> Result<u32> {
        if !(1..=8).contains(&slot) || !self.formation.buddy.contains_key(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("buddy slot {slot} is locked or invalid")));
        }
        if copper_cost > 0 { self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?; }
        let entry = self.formation.buddy_level_info.entry(slot).or_insert(1);
        *entry = entry.saturating_add(1);
        let new_lv = *entry;
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(new_lv)
    }

    pub fn reborn_buddy(&mut self, slot: u8, gold_cost: u64, now_ts: u64) -> Result<(u32, u64)> {
        if !(1..=8).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("buddy slot must be in 1..=8, got {slot}")));
        }
        let cur_lv = self.formation.buddy_level_info.get(&slot).copied().unwrap_or(1);
        if cur_lv <= 1 {
            return Err(PlayerError::InvalidParameter(format!("buddy slot {slot} is already Lv.1")));
        }
        if gold_cost > 0 { self.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?; }
        let copper_refund = u64::from(cur_lv - 1) * 10_000;
        self.formation.buddy_level_info.insert(slot, 1);
        self.grant_currency(CurrencyType::Copper, copper_refund, now_ts);
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((1, copper_refund))
    }

    fn equip_subslot_by_gid(
        &mut self,
        is_spirit: bool,
        squad_slot: u8,
        sub_slot: u8,
        gid: u32,
    ) -> Result<(Option<BagItem>, BagDelta)> {
        let item = self.inventory.get_by_gid(gid).cloned().ok_or_else(|| PlayerError::ItemNotFound(format!("no item at gid={gid}")))?;
        if is_spirit {
            if classify_template_id(item.item_template_id)?.0 != ItemClass::Spirit {
                return Err(PlayerError::EquipTypeMismatch { slot_type: sub_slot, item_template_id: item.item_template_id });
            }
        } else {
            EquipSlotType::from_u8(sub_slot)?.validate_item(item.item_template_id)?;
        }
        let (_, mut delta) = self.remove_item_by_gid_with_delta(gid, 1)?;
        let mut eq = item;
        (eq.item_num, eq.gid) = (1, 0);
        let prev = if is_spirit {
            self.formation.spirit.entry(squad_slot).or_default().insert(sub_slot, eq)
        } else {
            self.formation.arming.entry(squad_slot).or_default().insert(sub_slot, eq)
        };
        let returned = if let Some(old_item) = prev {
            let ret = self.inventory.insert_instance(old_item)?;
            delta.record_item(ret.clone());
            Some(ret)
        } else {
            None
        };
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((returned, delta))
    }

    fn unequip_subslot(&mut self, is_spirit: bool, squad_slot: u8, sub_slot: u8) -> Result<(BagItem, BagDelta)> {
        let map = if is_spirit { &self.formation.spirit } else { &self.formation.arming };
        let item = map.get(&squad_slot).and_then(|m| m.get(&sub_slot)).cloned().ok_or_else(|| {
            PlayerError::ItemNotFound(format!("no item equipped at ({squad_slot}, {sub_slot})"))
        })?;
        let bag_item = self.inventory.insert_instance(item)?;
        let map_mut = if is_spirit { &mut self.formation.spirit } else { &mut self.formation.arming };
        if let Some(m) = map_mut.get_mut(&squad_slot) { m.remove(&sub_slot); }
        let mut delta = BagDelta::new();
        delta.record_item(bag_item.clone());
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((bag_item, delta))
    }

    fn transfer_subslot(&mut self, is_spirit: bool, from_slot: u8, to_slot: u8, from_pos: u8, to_pos: u8) -> Result<()> {
        if from_slot == to_slot && from_pos == to_pos { return Ok(()); }
        let map = if is_spirit { &mut self.formation.spirit } else { &mut self.formation.arming };
        let a = map.get_mut(&from_slot).and_then(|m| m.remove(&from_pos))
            .ok_or_else(|| PlayerError::ItemNotFound(format!("no item at ({from_slot}, {from_pos})")))?;
        let b = map.get_mut(&to_slot).and_then(|m| m.remove(&to_pos));
        map.entry(to_slot).or_default().insert(to_pos, a);
        if let Some(swapped) = b { map.entry(from_slot).or_default().insert(from_pos, swapped); }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(())
    }

    pub fn add_arming(&mut self, squad_slot: u8, equip_slot: EquipSlotType, item_id_or_gid: u64) -> Result<(Option<u64>, BagDelta)> {
        if !(1..=6).contains(&squad_slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("squad slot must be in 1..=6, got {squad_slot}")));
        }
        let gid = self.resolve_bag_gid_by_id_or_gid(item_id_or_gid)?;
        let (ret, delta) = self.equip_subslot_by_gid(false, squad_slot, equip_slot as u8, gid)?;
        Ok((ret.map(|it| it.item_id), delta))
    }

    pub fn add_multi_arming(&mut self, squad_slot: u8, equips: &[(EquipSlotType, u64)]) -> Result<(Vec<Option<u64>>, BagDelta)> {
        let (mut prev_ids, mut total_delta) = (Vec::with_capacity(equips.len()), BagDelta::new());
        for &(slot_type, item_id_or_gid) in equips {
            let (prev_id, d) = self.add_arming(squad_slot, slot_type, item_id_or_gid)?;
            prev_ids.push(prev_id);
            total_delta.merge(d);
        }
        Ok((prev_ids, total_delta))
    }

    pub fn remove_arming(&mut self, squad_slot: u8, equip_slot: EquipSlotType) -> Result<(BagItem, BagDelta)> {
        if !(1..=6).contains(&squad_slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("squad slot must be in 1..=6, got {squad_slot}")));
        }
        self.unequip_subslot(false, squad_slot, equip_slot as u8)
    }

    pub fn transfer_arming(&mut self, from_slot: u8, to_slot: u8, equip_slot: EquipSlotType) -> Result<()> {
        if !(1..=6).contains(&from_slot) || !(1..=6).contains(&to_slot) {
            return Err(PlayerError::InvalidFormationSlot("squad slots must be in 1..=6".into()));
        }
        self.transfer_subslot(false, from_slot, to_slot, equip_slot as u8, equip_slot as u8)
    }

    pub fn equip_item(&mut self, squad_slot: u8, equip_slot: EquipSlotType, bag_gid: u32) -> Result<Option<BagItem>> {
        if !(1..=6).contains(&squad_slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("squad slot must be in 1..=6, got {squad_slot}")));
        }
        Ok(self.equip_subslot_by_gid(false, squad_slot, equip_slot as u8, bag_gid)?.0)
    }

    pub fn unequip_item(&mut self, squad_slot: u8, equip_slot: EquipSlotType) -> Result<BagItem> {
        Ok(self.remove_arming(squad_slot, equip_slot)?.0)
    }

    pub fn add_spirit(&mut self, squad_slot: u8, spirit_pos: u8, item_id_or_gid: u64) -> Result<(Option<u64>, BagDelta)> {
        if !(1..=6).contains(&squad_slot) || !(1..=8).contains(&spirit_pos) {
            return Err(PlayerError::InvalidFormationSlot(format!("invalid spirit slot ({squad_slot}, {spirit_pos})")));
        }
        let gid = self.resolve_bag_gid_by_id_or_gid(item_id_or_gid)?;
        let (ret, delta) = self.equip_subslot_by_gid(true, squad_slot, spirit_pos, gid)?;
        Ok((ret.map(|it| it.item_id), delta))
    }

    pub fn add_multi_spirit(&mut self, squad_slot: u8, spirits: &[(u8, u64)]) -> Result<(Vec<Option<u64>>, BagDelta)> {
        let (mut prev_ids, mut total_delta) = (Vec::with_capacity(spirits.len()), BagDelta::new());
        for &(pos, id_or_gid) in spirits {
            let (prev, d) = self.add_spirit(squad_slot, pos, id_or_gid)?;
            prev_ids.push(prev);
            total_delta.merge(d);
        }
        Ok((prev_ids, total_delta))
    }

    pub fn remove_spirit(&mut self, squad_slot: u8, spirit_pos: u8) -> Result<(BagItem, BagDelta)> {
        if !(1..=6).contains(&squad_slot) || !(1..=8).contains(&spirit_pos) {
            return Err(PlayerError::InvalidFormationSlot(format!("invalid spirit slot ({squad_slot}, {spirit_pos})")));
        }
        self.unequip_subslot(true, squad_slot, spirit_pos)
    }

    pub fn transfer_spirit(&mut self, from_slot: u8, to_slot: u8, from_pos: u8, to_pos: u8) -> Result<()> {
        if !(1..=6).contains(&from_slot) || !(1..=6).contains(&to_slot) || !(1..=8).contains(&from_pos) || !(1..=8).contains(&to_pos) {
            return Err(PlayerError::InvalidFormationSlot("invalid spirit transfer coordinates".into()));
        }
        self.transfer_subslot(true, from_slot, to_slot, from_pos, to_pos)
    }

    fn equip_animal_slot(&mut self, is_top: bool, label: &str, expected: ItemClass, slot: u8, item_id_or_gid: u64) -> Result<(Option<u64>, BagDelta)> {
        if !(1..=6).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("{label} slot must be in 1..=6, got {slot}")));
        }
        let gid = self.resolve_bag_gid_by_id_or_gid(item_id_or_gid)?;
        let item = self.inventory.get_by_gid(gid).cloned().expect("resolved");
        if classify_template_id(item.item_template_id)?.0 != expected {
            return Err(PlayerError::EquipTypeMismatch { slot_type: slot, item_template_id: item.item_template_id });
        }
        let (_, mut delta) = self.remove_item_by_gid_with_delta(gid, 1)?;
        let mut eq = item;
        (eq.item_num, eq.gid) = (1, 0);
        let prev = if is_top {
            self.formation.topanimal.insert(slot, Some(eq)).flatten()
        } else {
            self.formation.godanimal.insert(slot, Some(eq)).flatten()
        };
        let prev_id = if let Some(old_an) = prev {
            let oid = old_an.item_id;
            delta.record_item(self.inventory.insert_instance(old_an)?);
            Some(oid)
        } else {
            None
        };
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((prev_id, delta))
    }

    fn unequip_animal_slot(&mut self, is_top: bool, label: &str, slot: u8) -> Result<(BagItem, BagDelta)> {
        if !(1..=6).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("{label} slot must be in 1..=6, got {slot}")));
        }
        let map = if is_top { &self.formation.topanimal } else { &self.formation.godanimal };
        let item = map.get(&slot).and_then(Clone::clone).ok_or_else(|| PlayerError::ItemNotFound(format!("no {label} equipped in slot {slot}")))?;
        let returned = self.inventory.insert_instance(item)?;
        if is_top { self.formation.topanimal.insert(slot, None); } else { self.formation.godanimal.insert(slot, None); }
        let mut delta = BagDelta::new();
        delta.record_item(returned.clone());
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((returned, delta))
    }

    pub fn add_god_animal(&mut self, slot: u8, item_id_or_gid: u64) -> Result<(Option<u64>, BagDelta)> {
        self.equip_animal_slot(false, "god_animal", ItemClass::GodAnimal, slot, item_id_or_gid)
    }
    pub fn remove_god_animal(&mut self, slot: u8) -> Result<(BagItem, BagDelta)> {
        self.unequip_animal_slot(false, "god_animal", slot)
    }
    pub fn add_top_animal(&mut self, slot: u8, item_id_or_gid: u64) -> Result<(Option<u64>, BagDelta)> {
        self.equip_animal_slot(true, "top_animal", ItemClass::TopAnimal, slot, item_id_or_gid)
    }
    pub fn remove_top_animal(&mut self, slot: u8) -> Result<(BagItem, BagDelta)> {
        self.unequip_animal_slot(true, "top_animal", slot)
    }

    pub fn summon_hero(&mut self, htid: u32, initial_level: u32) -> Result<u64> {
        if htid == 0 {
            return Err(PlayerError::InvalidParameter("htid must be > 0".into()));
        }
        if gserver_data::is_protagonist_htid(htid) {
            return Err(PlayerError::InvalidParameter(format!("protagonist htid={htid} cannot be summoned via summon_hero")));
        }
        if (self.heroes.len() as u32) >= self.max_hero_capacity() {
            return Err(PlayerError::HeroBagFull { max_heroes: self.max_hero_capacity() });
        }
        let hid = self.next_hid;
        self.next_hid += 1;
        self.heroes.insert(hid, HeroInstance::new(hid, htid, initial_level.max(1)));
        self.bump_revision();
        Ok(hid)
    }

    pub fn level_up_hero(&mut self, hid: u64, levels: u32, copper_cost: u64, soul_cost: u64, now_ts: u64) -> Result<HeroLevelUpOutcome> {
        if levels == 0 { return Err(PlayerError::InvalidParameter("levels must be > 0".into())); }
        let hero = self.heroes.get(&hid).ok_or(PlayerError::HeroNotFound(hid))?;
        if hero.is_protagonist() {
            return Err(PlayerError::InvalidParameter("protagonist level tracks PlayerProfile.level via add_player_exp".into()));
        }
        for (ct, cost) in [(CurrencyType::Copper, copper_cost), (CurrencyType::HeroSoul, soul_cost)] {
            if self.currency(ct) < cost {
                return Err(PlayerError::InsufficientCurrency { currency: ct.vnsg2_key(), available: self.currency(ct), required: cost });
            }
        }
        if copper_cost > 0 { self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?; }
        if soul_cost > 0 { self.consume_currency(CurrencyType::HeroSoul, soul_cost, now_ts)?; }

        let hero_mut = self.heroes.get_mut(&hid).expect("verified");
        let old_level = hero_mut.level;
        hero_mut.level = hero_mut.level.saturating_add(levels);
        let (new_level, exp) = (hero_mut.level, hero_mut.exp);
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(HeroLevelUpOutcome { hid, old_level, new_level, exp })
    }

    pub fn hero_level_up_vnsg2(&mut self, hid: u64, add_lv_count: u32, now_ts: u64) -> Result<HeroLevelUpVnsg2Outcome> {
        if add_lv_count == 0 { return Err(PlayerError::InvalidParameter("add_lv_count must be > 0".into())); }
        let hero = self.heroes.get(&hid).ok_or(PlayerError::HeroNotFound(hid))?;
        if hero.is_protagonist() {
            return Err(PlayerError::InvalidParameter("protagonist level tracks PlayerProfile.level via add_player_exp".into()));
        }
        let (old_lv, old_exp) = (hero.level, hero.exp);
        let target_lv = old_lv.saturating_add(add_lv_count).min(self.level.max(old_lv).min(210));
        if target_lv <= old_lv {
            return Err(PlayerError::InvalidParameter("hero has already reached the level cap".into()));
        }

        let curve_id = gserver_data::authentic_hero(hero.htid).map(|h| h.exp_id)
            .or_else(|| gserver_data::hero_by_htid(hero.htid).map(|h| h.exp_curve_id))
            .unwrap_or(4);
        let (needed_exp, dst_base_exp) = if let Some(curve) = gserver_data::authentic_exp_curve(curve_id) {
            let (cur_tot, dst_tot) = (old_exp.max(curve.total_exp_for_level(old_lv)), curve.total_exp_for_level(target_lv));
            (dst_tot.saturating_sub(cur_tot).max(u64::from(target_lv - old_lv) * 300), dst_tot)
        } else if let Some(curve) = gserver_data::exp_curve_by_id(curve_id) {
            let (cur_tot, dst_tot) = (old_exp.max(curve.total_exp_for_level(old_lv)), curve.total_exp_for_level(target_lv));
            (dst_tot.saturating_sub(cur_tot).max(u64::from(target_lv - old_lv) * 300), dst_tot)
        } else {
            (u64::from(target_lv - old_lv) * 600, old_exp)
        };

        let total_avail_exp: u64 = EXP_PILLS.iter()
            .fold(0u64, |acc, &(ptid, pval)| acc.saturating_add(self.inventory.count_by_template(ptid).saturating_mul(pval)));
        if total_avail_exp < needed_exp {
            return Err(PlayerError::InsufficientItemCount { template_id: 17_001, available: total_avail_exp, required: needed_exp });
        }

        let (mut rem_exp, mut to_consume) = (needed_exp, Vec::<(u32, u32, u64)>::new());
        for &(ptid, pval) in &EXP_PILLS {
            if rem_exp == 0 { break; }
            let take = (rem_exp / pval).min(self.inventory.count_by_template(ptid));
            if take > 0 {
                to_consume.push((ptid, take as u32, pval));
                rem_exp -= take * pval;
            }
        }
        if rem_exp > 0 {
            for &(ptid, pval) in EXP_PILLS.iter().rev() {
                let already = to_consume.iter().find(|&&(t, _, _)| t == ptid).map_or(0, |&(_, c, _)| u64::from(c));
                let avail = self.inventory.count_by_template(ptid).saturating_sub(already);
                if avail > 0 {
                    let take = rem_exp.div_ceil(pval).min(avail);
                    if let Some(entry) = to_consume.iter_mut().find(|e| e.0 == ptid) {
                        entry.1 += take as u32;
                    } else {
                        to_consume.push((ptid, take as u32, pval));
                    }
                    rem_exp = rem_exp.saturating_sub(take * pval);
                    if rem_exp == 0 { break; }
                }
            }
        }

        let total_exp_fed: u64 = to_consume.iter().map(|&(_, c, pval)| u64::from(c) * pval).sum();
        self.consume_currency(CurrencyType::Copper, total_exp_fed, now_ts)?;
        let (mut bag_deltas, mut item_cost) = (BagDelta::new(), BTreeMap::new());
        for (ptid, cnt, _) in to_consume {
            bag_deltas.merge(self.remove_item_by_template_with_delta(ptid, cnt)?.1);
            *item_cost.entry(ptid).or_insert(0) += cnt;
        }

        let leftover_exp = total_exp_fed.saturating_sub(needed_exp);
        let hero_mut = self.heroes.get_mut(&hid).expect("verified");
        hero_mut.level = target_lv;
        hero_mut.exp = dst_base_exp.saturating_add(leftover_exp);
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(HeroLevelUpVnsg2Outcome { hid, old_lv, newlv: target_lv, exp: leftover_exp, exp_delta: total_exp_fed, copper_spent: total_exp_fed, item_cost, bag_deltas })
    }

    pub fn evolve_hero(&mut self, hid: u64, sacrifice_hids: &[u64], copper_cost: u64, now_ts: u64) -> Result<u32> {
        if !self.heroes.contains_key(&hid) { return Err(PlayerError::HeroNotFound(hid)); }
        let mut seen = BTreeSet::new();
        for &sac_hid in sacrifice_hids {
            if sac_hid == hid { return Err(PlayerError::InvalidParameter("cannot sacrifice target hero into itself".into())); }
            if !seen.insert(sac_hid) { return Err(PlayerError::InvalidParameter(format!("duplicate sacrifice hid={sac_hid}"))); }
            let sac = self.heroes.get(&sac_hid).ok_or(PlayerError::HeroNotFound(sac_hid))?;
            if sac.is_protagonist() { return Err(PlayerError::ProtagonistCannotBeRemoved { hid: sac_hid }); }
            if sac.is_lock != 0 { return Err(PlayerError::InvalidParameter(format!("locked hero hid={sac_hid} cannot be sacrificed"))); }
            if self.formation.is_hero_deployed(sac_hid) { return Err(PlayerError::InvalidParameter(format!("deployed hero hid={sac_hid} cannot be sacrificed"))); }
        }
        if copper_cost > 0 { self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?; }
        for &sac_hid in sacrifice_hids { self.heroes.remove(&sac_hid); }
        let target = self.heroes.get_mut(&hid).expect("verified");
        target.evolve_level = target.evolve_level.saturating_add(1);
        let new_evolve = target.evolve_level;
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(new_evolve)
    }

    pub fn evolve_hero_vnsg2(&mut self, hid: u64, one_key: bool, now_ts: u64) -> Result<HeroEvolveVnsg2Outcome> {
        let hero = self.heroes.get(&hid).ok_or(PlayerError::HeroNotFound(hid))?;
        let (old_ev, target_htid, is_protag) = (hero.evolve_level, hero.htid, hero.is_protagonist());
        let (mut cur_ev, mut pills_used, mut del_hero_hids, mut bag_deltas) = (old_ev, 0u32, Vec::new(), BagDelta::new());

        while cur_ev < 25 {
            let step_pills = (cur_ev + 1) * 5;
            let need_dup = usize::from(!is_protag && cur_ev >= 3);
            let mut step_dups = Vec::new();
            if need_dup > 0 {
                step_dups.extend(
                    self.heroes.iter()
                        .filter(|(&cid, c)| cid != hid && !del_hero_hids.contains(&cid) && c.htid == target_htid && !c.is_protagonist() && c.is_lock == 0 && !self.formation.is_hero_deployed(cid))
                        .map(|(&cid, _)| cid)
                        .take(need_dup),
                );
                if step_dups.len() < need_dup {
                    if cur_ev == old_ev {
                        return Err(PlayerError::InvalidParameter(format!("evolve_level {} -> {} requires {need_dup} unlocked undeployed duplicate hero(es) of htid={target_htid}", cur_ev, cur_ev + 1)));
                    }
                    break;
                }
            }
            let avail_pills = self.inventory.count_by_template(10_010);
            if avail_pills < u64::from(step_pills) {
                if cur_ev == old_ev {
                    return Err(PlayerError::InsufficientItemCount { template_id: 10_010, available: avail_pills, required: u64::from(step_pills) });
                }
                break;
            }
            self.consume_currency(CurrencyType::Copper, 0, now_ts)?;
            bag_deltas.merge(self.remove_item_by_template_with_delta(10_010, step_pills)?.1);
            for dup_hid in step_dups {
                self.heroes.remove(&dup_hid);
                del_hero_hids.push(dup_hid);
            }
            cur_ev += 1;
            pills_used += step_pills;
            if !one_key { break; }
        }

        if cur_ev == old_ev {
            return Err(PlayerError::InvalidParameter("hero has reached maximum evolve_level".into()));
        }
        self.heroes.get_mut(&hid).expect("verified").evolve_level = cur_ev;
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(HeroEvolveVnsg2Outcome { hid, old_evolve_lv: old_ev, new_evolve_lv: cur_ev, del_hero_hids, pills_used, copper_spent: 0, bag_deltas })
    }

    pub fn upgrade_hero(&mut self, hid: u64, copper_cost: u64, now_ts: u64) -> Result<u32> {
        if !self.heroes.contains_key(&hid) { return Err(PlayerError::HeroNotFound(hid)); }
        if copper_cost > 0 { self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?; }
        let h = self.heroes.get_mut(&hid).expect("verified");
        h.upgrade_level = h.upgrade_level.saturating_add(1);
        let next = h.upgrade_level;
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(next)
    }

    pub fn upgrade_hero_quality(&mut self, hid: u64, now_ts: u64) -> Result<u32> {
        let cur_htid = self.heroes.get(&hid).ok_or(PlayerError::HeroNotFound(hid))?.htid;
        self.consume_currency(CurrencyType::Copper, 50_000, now_ts)?;

        let h = self.heroes.get_mut(&hid).expect("verified");
        if h.is_protagonist() {
            if let Some(&next_htid) = gserver_data::PROTAGONISTS.iter()
                .find(|p| p.quality_htids.contains(&cur_htid))
                .and_then(|p| p.quality_htids.iter().position(|&id| id == cur_htid).and_then(|pos| p.quality_htids.get(pos + 1)))
            {
                h.htid = next_htid;
                self.utid = next_htid;
            }
        } else if let Some(tpl) = gserver_data::hero_by_htid(cur_htid) {
            if cur_htid == tpl.htid && tpl.red_evolved_htid > 0 {
                h.htid = tpl.red_evolved_htid;
            } else if cur_htid == tpl.red_evolved_htid && tpl.gold_htid > 0 {
                h.gold_rank = h.gold_rank.max(1);
                h.htid = tpl.gold_htid;
            } else if cur_htid == tpl.gold_htid && tpl.dark_gold_htid > 0 {
                h.dark_gold_rank = h.dark_gold_rank.max(1);
                h.htid = tpl.dark_gold_htid;
            } else if cur_htid == tpl.dark_gold_htid && tpl.purple_gold_htid > 0 {
                h.purple_gold_rank = h.purple_gold_rank.max(1);
                h.htid = tpl.purple_gold_htid;
            } else if cur_htid == tpl.purple_gold_htid && tpl.color_gold_htid > 0 {
                h.color_gold_rank = h.color_gold_rank.max(1);
                h.htid = tpl.color_gold_htid;
            }
        }
        h.upgrade_level = h.upgrade_level.saturating_add(1);
        let new_htid = h.htid;
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(new_htid)
    }

    pub fn awake_hero(&mut self, hid: u64, now_ts: u64) -> Result<(u32, u32, BagDelta)> {
        if !self.heroes.contains_key(&hid) { return Err(PlayerError::HeroNotFound(hid)); }
        let mut delta = BagDelta::new();
        if self.inventory.count_by_template(10_015) >= 5 {
            delta.merge(self.remove_item_by_template_with_delta(10_015, 5)?.1);
        } else {
            self.consume_currency(CurrencyType::AwakeArmCoin, 100, now_ts)?;
        }
        self.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;

        let h = self.heroes.get_mut(&hid).expect("verified");
        h.awake_level += 1;
        if h.awake_level >= 10 {
            h.awake_level = 0;
            h.awake_rank = h.awake_rank.saturating_add(1);
        } else if h.awake_rank == 0 {
            h.awake_rank = 1;
        }
        let res = (h.awake_rank, h.awake_level, delta);
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(res)
    }

    pub fn set_hero_lock(&mut self, hid: u64, locked: bool) -> Result<()> {
        self.heroes.get_mut(&hid).ok_or(PlayerError::HeroNotFound(hid))?.is_lock = u8::from(locked);
        self.bump_revision();
        Ok(())
    }

    fn hero_star_stone_cost(pos: u32, star_level_idx: u32) -> u32 {
        let t = star_level_idx / 5;
        match pos { 1 => 1 + t, 2 => 2 + 2 * t, 3 => 2 + 3 * t, 4 => 3 + 3 * t, 5 | 6 => 4 + 4 * t, 7 => 5 + 5 * t, _ => 6 + 6 * t }
    }

    pub fn upgrade_hero_star(&mut self, hid: u64, auto_steps: bool, _now_ts: u64) -> Result<(u32, u32, BagDelta)> {
        let h_ref = self.heroes.get(&hid).ok_or(PlayerError::HeroNotFound(hid))?;
        let (mut cur_lv, mut cur_pos) = (h_ref.hero_star_level, h_ref.hero_star_pos);
        let mut remaining = self.inventory.count_by_template(15_005);
        let (mut total_needed, mut steps_done, mut first_need) = (0u32, 0u32, 0u32);

        for _ in 0..(if auto_steps { 10 } else { 1 }) {
            let (next_pos, cost_lv_idx, next_lv) = if cur_pos >= 8 {
                (1, cur_lv, cur_lv.saturating_add(1))
            } else if cur_pos == 0 && cur_lv == 0 {
                (1, 0, 1)
            } else {
                (cur_pos.saturating_add(1), cur_lv.saturating_sub(1), cur_lv.max(1))
            };
            let need = Self::hero_star_stone_cost(next_pos, cost_lv_idx);
            if steps_done == 0 { first_need = need; }
            if remaining < u64::from(need) { break; }
            remaining -= u64::from(need);
            total_needed = total_needed.saturating_add(need);
            (cur_pos, cur_lv, steps_done) = (next_pos, next_lv, steps_done + 1);
        }
        if steps_done == 0 {
            self.remove_item_by_template_with_delta(15_005, first_need.max(1))?;
        }
        let (_, delta) = self.remove_item_by_template_with_delta(15_005, total_needed)?;
        let h = self.heroes.get_mut(&hid).expect("verified");
        (h.hero_star_pos, h.hero_star_level) = (cur_pos, cur_lv.max(1));
        let out = (h.hero_star_level, h.hero_star_pos, delta);
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(out)
    }

    pub fn wash_hero(&mut self, hid: u64, times: u32, apply_replace: bool, use_gold: bool, now_ts: u64) -> Result<(JsonValue, BagDelta)> {
        if !self.heroes.contains_key(&hid) { return Err(PlayerError::HeroNotFound(hid)); }
        let mut delta = BagDelta::new();
        if apply_replace {
            let h = self.heroes.get_mut(&hid).expect("verified");
            for (k, v) in std::mem::take(&mut h.va_last_wash) { h.va_use_wash.insert(k, v); }
            let wash = h.to_vnsg2_hero_info().get("va_hero").and_then(|v| v.get("wash")).cloned().unwrap_or_else(JsonValue::empty_object);
            self.recalculate_fight_force();
            self.bump_revision();
            return Ok((wash, delta));
        }

        let steps = times.clamp(1, 10);
        if use_gold {
            self.consume_currency(CurrencyType::Gold, u64::from(steps) * 10, now_ts)?;
        } else if self.inventory.count_by_template(10_017) >= u64::from(steps) {
            delta.merge(self.remove_item_by_template_with_delta(10_017, steps)?.1);
        } else {
            self.consume_currency(CurrencyType::Copper, u64::from(steps) * 5_000, now_ts)?;
        }

        let h = self.heroes.get_mut(&hid).expect("verified");
        h.wash_times = h.wash_times.saturating_add(steps);
        let b = i64::from(steps) * 15;
        h.va_last_wash = BTreeMap::from([
            ("1".into(), JsonValue::from(b * 5)),
            ("9".into(), JsonValue::from(b)),
            ("4".into(), JsonValue::from(b / 2 + 1)),
            ("5".into(), JsonValue::from(b / 2 + 1)),
        ]);
        let wash = h.to_vnsg2_hero_info().get("va_hero").and_then(|v| v.get("wash")).cloned().unwrap_or_else(JsonValue::empty_object);
        self.bump_revision();
        Ok((wash, delta))
    }

    // ========================================================================
    // Shared Generic Item Progression Helpers (28 Upgrade Functions Consolidated)
    // ========================================================================

    fn find_item_mut_anywhere(&mut self, item_id: u64) -> Result<(&mut BagItem, bool)> {
        for it in self.formation.arming.values_mut().flat_map(|m| m.values_mut())
            .chain(self.formation.spirit.values_mut().flat_map(|m| m.values_mut()))
            .chain(self.formation.godanimal.values_mut().chain(self.formation.topanimal.values_mut()).flatten())
        {
            if it.item_id == item_id { return Ok((it, false)); }
        }
        if let Some((_, it)) = self.inventory.get_mut_by_item_id(item_id) {
            return Ok((it, true));
        }
        Err(PlayerError::ItemNotFound(format!("no equipped or bag item with item_id={item_id}")))
    }

    pub fn peek_item_anywhere(&self, item_id: u64) -> Result<(BagItem, bool)> {
        for it in self.formation.arming.values().flat_map(|m| m.values())
            .chain(self.formation.spirit.values().flat_map(|m| m.values()))
            .chain(self.formation.godanimal.values().chain(self.formation.topanimal.values()).flatten())
        {
            if it.item_id == item_id { return Ok((it.clone(), false)); }
        }
        if let Some((_, it)) = self.inventory.get_by_item_id(item_id) {
            return Ok((it.clone(), true));
        }
        Err(PlayerError::ItemNotFound(format!("no equipped or bag item with item_id={item_id}")))
    }

    fn require_item_class(&self, item_id: u64, expected: ItemClass, fn_name: &str) -> Result<BagItem> {
        let (snap, _) = self.peek_item_anywhere(item_id)?;
        let (class, _) = classify_template_id(snap.item_template_id)?;
        if class != expected {
            return Err(PlayerError::InvalidParameter(format!("{fn_name} requires {expected:?} item, got {class:?}")));
        }
        Ok(snap)
    }

    fn mutate_item_and_finish<T>(
        &mut self,
        item_id: u64,
        bag_deltas: &mut BagDelta,
        f: impl FnOnce(&mut BagItem) -> T,
    ) -> Result<T> {
        let out = {
            let (it_mut, in_bag) = self.find_item_mut_anywhere(item_id)?;
            let res = f(it_mut);
            if in_bag { bag_deltas.record_item(it_mut.clone()); }
            res
        };
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(out)
    }

    fn step_item_field_with_copper(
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
    fn step_item_exp_with_copper(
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
        self.consume_currency(CurrencyType::Copper, u64::from(steps) * copper_per_step, now_ts)?;
        let mut bag_deltas = BagDelta::new();
        let (new_lv, new_exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let next_exp = va_u64(it, exp_key, 0).saturating_add(u64::from(steps) * 100);
            let next_lv = va_u32(it, lv_key, base_lv).max(base_lv + (next_exp / 100) as u32);
            it.va_item_text.insert(exp_key.into(), JsonValue::from(next_exp));
            it.va_item_text.insert(lv_key.into(), JsonValue::from(next_lv));
            (next_lv, next_exp)
        })?;
        Ok((new_lv, new_exp, bag_deltas))
    }

    pub fn reinforce_arm_vnsg2(&mut self, item_id: u64, is_once: bool, now_ts: u64) -> Result<ArmReinforceOutcome> {
        let snap = self.require_item_class(item_id, ItemClass::Arm, "reinforce_arm_vnsg2")?;
        let cur_lv = va_u32(&snap, "reinforce_level", 1);
        let cap = (self.level.saturating_mul(2)).max(20);
        if cur_lv >= cap {
            return Err(PlayerError::InvalidParameter(format!("arm item_id={item_id} already at reinforce cap {cap}")));
        }
        let up_level = (if is_once { 1 } else { 5 }).min(cap - cur_lv);
        let cost_copper: u64 = (0..up_level).map(|s| u64::from(cur_lv + s) * 500).sum();
        self.consume_currency(CurrencyType::Copper, cost_copper, now_ts)?;

        let new_lv = cur_lv + up_level;
        let mut bag_deltas = BagDelta::new();
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let prev_cost = va_u64(it, "reinforce_cost", 0);
            it.va_item_text.insert("reinforce_level".into(), JsonValue::from(new_lv));
            it.va_item_text.insert("reinforce_cost".into(), JsonValue::from(prev_cost + cost_copper));
        })?;
        Ok(ArmReinforceOutcome { item_id, level: new_lv, up_level, cost_copper, bag_deltas })
    }

    pub fn auto_reinforce_arm_vnsg2(&mut self, squad_pos: u8, now_ts: u64) -> Result<BTreeMap<String, ArmReinforceStep>> {
        if !(1..=6).contains(&squad_pos) {
            return Err(PlayerError::InvalidFormationSlot(format!("squad_pos must be in 1..=6, got {squad_pos}")));
        }
        let cap = (self.level.saturating_mul(2)).max(20);
        let mut slot_items: Vec<(u8, u64, u32)> = Vec::new();
        if let Some(eq_map) = self.formation.arming.get(&squad_pos) {
            for sub_slot in 1..=4u8 {
                if let Some(it) = eq_map.get(&sub_slot).filter(|it| matches!(classify_template_id(it.item_template_id), Ok((ItemClass::Arm, _)))) {
                    slot_items.push((sub_slot, it.item_id, va_u32(it, "reinforce_level", 1)));
                }
            }
        }
        if slot_items.is_empty() { return Ok(BTreeMap::new()); }

        let mut levels: Vec<u32> = slot_items.iter().map(|x| x.2).collect();
        let mut costs: Vec<u64> = vec![0; slot_items.len()];
        let mut avail_copper = self.currency(CurrencyType::Copper);

        while let Some((idx, _)) = levels.iter().enumerate().filter(|(_, &lv)| lv < cap).min_by_key(|&(_, &lv)| lv) {
            let step_cost = u64::from(levels[idx]) * 500;
            if avail_copper < step_cost { break; }
            avail_copper -= step_cost;
            levels[idx] += 1;
            costs[idx] += step_cost;
        }

        let total_spent: u64 = costs.iter().sum();
        if total_spent > 0 { self.consume_currency(CurrencyType::Copper, total_spent, now_ts)?; }

        let mut result = BTreeMap::new();
        if let Some(eq_map) = self.formation.arming.get_mut(&squad_pos) {
            for (idx, &(sub_slot, item_id, old_lv)) in slot_items.iter().enumerate() {
                let (new_lv, up_level) = (levels[idx], levels[idx].saturating_sub(old_lv));
                if up_level > 0 {
                    if let Some(it) = eq_map.get_mut(&sub_slot) {
                        let prev_cost = va_u64(it, "reinforce_cost", 0);
                        it.va_item_text.insert("reinforce_level".into(), JsonValue::from(new_lv));
                        it.va_item_text.insert("reinforce_cost".into(), JsonValue::from(prev_cost + costs[idx]));
                    }
                    result.insert(item_id.to_string(), ArmReinforceStep { level: new_lv, up_level, cost_copper: costs[idx] });
                }
            }
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(result)
    }

    pub fn upgrade_arm_vnsg2(&mut self, item_id: u64, mat_map: &BTreeMap<u32, u32>, _now_ts: u64) -> Result<ArmUpgradeOutcome> {
        if mat_map.is_empty() {
            return Err(PlayerError::InvalidParameter("upgrade_arm_vnsg2 mat_map cannot be empty".into()));
        }
        self.require_item_class(item_id, ItemClass::Arm, "upgrade_arm_vnsg2")?;
        for (&tid, &cnt) in mat_map {
            if cnt == 0 { return Err(PlayerError::InvalidParameter("material count must be > 0".into())); }
            let avail = self.inventory.count_by_template(tid);
            if avail < u64::from(cnt) {
                return Err(PlayerError::InsufficientItemCount { template_id: tid, available: avail, required: u64::from(cnt) });
            }
        }
        let (mut bag_deltas, mut added_exp) = (BagDelta::new(), 0u32);
        for (&tid, &cnt) in mat_map {
            bag_deltas.merge(self.remove_item_by_template_with_delta(tid, cnt)?.1);
            let stone_exp = match tid { 10_014 => 500, 10_013 => 250, _ => 100 };
            added_exp = added_exp.saturating_add(cnt.saturating_mul(stone_exp));
        }
        let (level, exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let mut lv = va_u32(it, "progress_level", 0);
            let mut exp = va_u32(it, "progress_exp", 0).saturating_add(added_exp);
            while exp >= 500 && lv < 100 { exp -= 500; lv += 1; }
            it.va_item_text.insert("progress_level".into(), JsonValue::from(lv));
            it.va_item_text.insert("progress_exp".into(), JsonValue::from(exp));
            (lv, exp)
        })?;
        Ok(ArmUpgradeOutcome { item_id, level, exp, bag_deltas })
    }

    pub fn arm_wash(&mut self, item_id: u64, apply_replace: bool, lock_mask: u32, use_gold: bool, now_ts: u64) -> Result<(JsonValue, BagDelta)> {
        self.require_item_class(item_id, ItemClass::Arm, "arm_wash")?;
        let mut bag_deltas = BagDelta::new();
        if !apply_replace {
            let locked = lock_mask.count_ones();
            if use_gold || locked > 0 {
                self.consume_currency(CurrencyType::Gold, 10 + u64::from(locked) * 5, now_ts)?;
            } else if self.inventory.count_by_template(10_018) >= 2 {
                bag_deltas.merge(self.remove_item_by_template_with_delta(10_018, 2)?.1);
            } else {
                self.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;
            }
        }
        let wash_val = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let mut wash_obj = it.va_item_text.get("wash").and_then(JsonValue::as_object).cloned().unwrap_or_default();
            if apply_replace {
                if let Some(rep) = wash_obj.remove("replace") { wash_obj.insert("attr".into(), rep); }
            } else {
                wash_obj.insert("replace".into(), jobj! { "1" => 250u32, "9" => 60u32 });
            }
            let val = JsonValue::Object(wash_obj);
            it.va_item_text.insert("wash".into(), val.clone());
            val
        })?;
        Ok((wash_val, bag_deltas))
    }

    pub fn arm_wash_cancel(&mut self, item_id: u64) -> Result<BagDelta> {
        self.require_item_class(item_id, ItemClass::Arm, "arm_wash_cancel")?;
        let mut bag_deltas = BagDelta::new();
        let (it_mut, in_bag) = self.find_item_mut_anywhere(item_id)?;
        if let Some(JsonValue::Object(mut wash_obj)) = it_mut.va_item_text.get("wash").cloned() {
            wash_obj.remove("replace");
            it_mut.va_item_text.insert("wash".into(), JsonValue::Object(wash_obj));
            if in_bag { bag_deltas.record_item(it_mut.clone()); }
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(bag_deltas)
    }

    pub fn arm_wash_transfer(&mut self, src_id: u64, dst_id: u64) -> Result<BagDelta> {
        if src_id == dst_id {
            return Err(PlayerError::InvalidParameter("arm_wash_transfer requires two distinct Arm items".into()));
        }
        let src_snap = self.require_item_class(src_id, ItemClass::Arm, "arm_wash_transfer")?;
        let dst_snap = self.require_item_class(dst_id, ItemClass::Arm, "arm_wash_transfer")?;
        const WASH_KEYS: [&str; 3] = ["wash", "currentWashId", "washNum"];
        let extract = |it: &BagItem| WASH_KEYS.map(|k| (k, it.va_item_text.get(k).cloned()));
        let (src_fields, dst_fields) = (extract(&src_snap), extract(&dst_snap));

        let mut bag_deltas = BagDelta::new();
        for (id, fields) in [(src_id, dst_fields), (dst_id, src_fields)] {
            let (it_mut, in_bag) = self.find_item_mut_anywhere(id)?;
            for (k, val_opt) in fields {
                if let Some(v) = val_opt { it_mut.va_item_text.insert(k.into(), v); } else { it_mut.va_item_text.remove(k); }
            }
            if in_bag { bag_deltas.record_item(it_mut.clone()); }
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(bag_deltas)
    }

    pub fn upgrade_rune_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        self.step_item_field_with_copper(item_id, ItemClass::Arm, "upgrade_rune_vnsg2", "runeId", 0, 5_000, now_ts)
    }
    pub fn reinforce_pet_vnsg2(&mut self, item_id: u64, num: u32, now_ts: u64) -> Result<(u32, u64, BagDelta)> {
        self.step_item_exp_with_copper(item_id, ItemClass::Pet, "reinforce_pet_vnsg2", num, 1_000, "exp", "reinforce_level", 1, now_ts)
    }
    pub fn upgrade_pet_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        self.step_item_field_with_copper(item_id, ItemClass::Pet, "upgrade_pet_vnsg2", "progress_level", 0, 5_000, now_ts)
    }
    pub fn break_pet_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        self.step_item_field_with_copper(item_id, ItemClass::Pet, "break_pet_vnsg2", "break_level", 0, 10_000, now_ts)
    }
    pub fn reinforce_god_animal_vnsg2(&mut self, item_id: u64, num: u32, now_ts: u64) -> Result<(u32, u64, BagDelta)> {
        self.step_item_exp_with_copper(item_id, ItemClass::GodAnimal, "reinforce_god_animal_vnsg2", num, 1_000, "exp", "reinforce_level", 1, now_ts)
    }
    pub fn upgrade_god_animal_vnsg2(&mut self, item_id: u64, num: u32, now_ts: u64) -> Result<(u32, u64, BagDelta)> {
        self.step_item_exp_with_copper(item_id, ItemClass::GodAnimal, "upgrade_god_animal_vnsg2", num, 2_000, "progress_exp", "progress_level", 0, now_ts)
    }
    pub fn upgrade_star_god_animal_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        self.step_item_field_with_copper(item_id, ItemClass::GodAnimal, "upgrade_star_god_animal_vnsg2", "star_level", 0, 5_000, now_ts)
    }

    pub fn exchange_awake_vnsg2(&mut self, target_tid: u32, universal_tid: u32, now_ts: u64) -> Result<BagDelta> {
        let (class, _) = classify_template_id(target_tid)?;
        if !matches!(class, ItemClass::Awake | ItemClass::AwakeFragment) {
            return Err(PlayerError::InvalidParameter(format!("exchange_awake_vnsg2 target {target_tid} is {class:?}, expected Awake/AwakeFragment")));
        }
        let mut bag_deltas = BagDelta::new();
        if universal_tid > 0 {
            bag_deltas.merge(self.remove_item_by_template_with_delta(universal_tid, 1)?.1);
        } else {
            self.consume_currency(CurrencyType::AwakeArmCoin, 100, now_ts)?;
        }
        bag_deltas.merge(self.add_item_with_delta(target_tid, 1, now_ts)?.1);
        self.bump_revision();
        Ok(bag_deltas)
    }

    pub fn normalize_treasure_reinforce_exp(&mut self) -> bool {
        let mut changed = false;
        let fix_item = |it: &mut BagItem| -> bool {
            if !matches!(classify_template_id(it.item_template_id), Ok((ItemClass::Treasure, _))) { return false; }
            let lv = va_u32(it, "reinforce_level", 1);
            if lv <= 1 { return false; }
            let min_exp = treasure_total_exp_for_level(it.item_template_id, lv);
            if va_u32(it, "reinforce_exp", 0) < min_exp {
                it.va_item_text.insert("reinforce_exp".into(), JsonValue::from(min_exp));
                return true;
            }
            false
        };

        if let Some(tb) = self.inventory.bags.get_mut(&BagType::Treasure) {
            for it in tb.values_mut() { changed |= fix_item(it); }
            for exp_tid in [181_001u32, 181_002] {
                let gids: Vec<u32> = tb.iter().filter(|(_, it)| it.item_template_id == exp_tid).map(|(&g, _)| g).collect();
                if gids.len() > 1 {
                    let extra_num: u32 = gids[1..].iter().filter_map(|g| tb.remove(g).map(|rm| rm.item_num)).sum();
                    if let Some(keep) = tb.get_mut(&gids[0]) { keep.item_num = keep.item_num.saturating_add(extra_num); }
                    changed = true;
                }
            }
        }
        for it in self.formation.arming.values_mut().flat_map(|m| m.values_mut()) {
            changed |= fix_item(it);
        }
        changed
    }

    pub fn reinforce_treasure_vnsg2(&mut self, item_id: u64, material_item_ids: &[u64], now_ts: u64) -> Result<TreasureReinforceOutcome> {
        if material_item_ids.is_empty() {
            return Err(PlayerError::InvalidParameter("reinforce_treasure_vnsg2 requires at least one material item".into()));
        }
        let target_tid = self.require_item_class(item_id, ItemClass::Treasure, "reinforce_treasure_vnsg2")?.item_template_id;
        let mut gid_counts: BTreeMap<u32, u32> = BTreeMap::new();
        for &mid in material_item_ids {
            if mid == item_id { return Err(PlayerError::InvalidParameter("cannot consume target treasure into itself".into())); }
            *gid_counts.entry(self.resolve_bag_gid_by_id_or_gid(mid)?).or_insert(0) += 1;
        }

        let (mut copper_cost, mut exp_gain) = (0u64, 0u32);
        for (&gid, &req_qty) in &gid_counts {
            let mat = self.inventory.get_by_gid(gid).expect("resolved");
            if mat.is_locked() || self.formation.is_item_equipped(mat.item_id) {
                return Err(PlayerError::ResourceLockedOrDeployed(format!("material item_id={} is locked or equipped", mat.item_id)));
            }
            if mat.item_num < req_qty {
                return Err(PlayerError::InsufficientItemCount { template_id: mat.item_template_id, available: u64::from(mat.item_num), required: u64::from(req_qty) });
            }
            let (unit_exp, unit_copper) = treasure_provide_exp_and_copper(mat.item_template_id);
            copper_cost = copper_cost.saturating_add(unit_copper.saturating_mul(u64::from(req_qty)));
            let (mat_lv, mat_raw_exp) = (va_u32(mat, "reinforce_level", 1), va_u32(mat, "reinforce_exp", 0));
            let carried = if mat_lv > 1 || mat_raw_exp > 0 { mat_raw_exp.max(treasure_total_exp_for_level(mat.item_template_id, mat_lv)) } else { 0 };
            exp_gain = exp_gain.saturating_add(unit_exp.saturating_mul(req_qty).saturating_add(carried));
        }

        self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
        let mut bag_deltas = BagDelta::new();
        for (gid, req_qty) in gid_counts {
            bag_deltas.merge(self.remove_item_by_gid_with_delta(gid, req_qty)?.1);
        }

        let (level, up_level, exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let old_lv = va_u32(it, "reinforce_level", 1).max(1);
            let base_exp = va_u32(it, "reinforce_exp", 0).max(treasure_total_exp_for_level(target_tid, old_lv));
            let new_exp = base_exp.saturating_add(exp_gain);
            let new_lv = treasure_level_for_total_exp(target_tid, new_exp).max(old_lv);
            let prev_cost = va_u64(it, "reinforce_cost", 0);
            it.va_item_text.insert("reinforce_level".into(), JsonValue::from(new_lv));
            it.va_item_text.insert("reinforce_exp".into(), JsonValue::from(new_exp));
            it.va_item_text.insert("reinforce_cost".into(), JsonValue::from(prev_cost.saturating_add(copper_cost)));
            (new_lv, new_lv.saturating_sub(old_lv), new_exp)
        })?;
        Ok(TreasureReinforceOutcome { item_id, level, up_level, exp, copper_spent: copper_cost, bag_deltas })
    }

    pub fn upgrade_treasure_vnsg2(&mut self, item_id: u64, one_key: bool, now_ts: u64) -> Result<TreasureUpgradeOutcome> {
        let snap = self.require_item_class(item_id, ItemClass::Treasure, "upgrade_treasure_vnsg2")?;
        let cur_lv = va_u32(&snap, "progress_level", 0);
        if cur_lv >= 40 { return Err(PlayerError::InvalidParameter("treasure_progress_level_max".into())); }

        let (h12, h14) = (self.inventory.count_by_template(10_012), self.inventory.count_by_template(10_014));
        let (stone_tid, step_cost): (u32, u64) = if h12 >= 30 { (10_012, 30) } else if h12 >= 5 && h14 < 5 { (10_012, 5) } else if h14 >= 5 { (10_014, 5) } else { (10_012, 30) };
        let avail_stone = self.inventory.count_by_template(stone_tid);
        let max_steps = if one_key {
            ((avail_stone / step_cost) as u32).min((self.currency(CurrencyType::Copper) / 10_000) as u32).min(40 - cur_lv).min(20)
        } else {
            1
        };
        if max_steps == 0 || avail_stone < step_cost {
            return Err(PlayerError::InsufficientItemCount { template_id: stone_tid, available: avail_stone, required: step_cost });
        }
        let copper_cost = u64::from(max_steps) * 10_000;
        self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
        let (_, mut bag_deltas) = self.remove_item_by_template_with_delta(stone_tid, max_steps * (step_cost as u32))?;
        let progress_level = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let next = (cur_lv + max_steps).min(40);
            it.va_item_text.insert("progress_level".into(), JsonValue::from(next));
            next
        })?;
        Ok(TreasureUpgradeOutcome { item_id, progress_level, copper_spent: copper_cost, bag_deltas })
    }

    pub fn reinforce_spirit_vnsg2(&mut self, item_id: u64, material_item_ids: &[u64], spirit_coin_exp: u64, now_ts: u64) -> Result<SpiritReinforceOutcome> {
        if material_item_ids.is_empty() && spirit_coin_exp == 0 {
            return Err(PlayerError::InvalidParameter("reinforce_spirit_vnsg2 requires material spirits or spirit_coin_exp > 0".into()));
        }
        self.require_item_class(item_id, ItemClass::Spirit, "reinforce_spirit_vnsg2")?;

        let (mut mat_gids, mut seen) = (Vec::with_capacity(material_item_ids.len()), BTreeSet::new());
        for &mid in material_item_ids {
            if mid == item_id { return Err(PlayerError::InvalidParameter("cannot consume target spirit into itself".into())); }
            let gid = self.resolve_bag_gid_by_id_or_gid(mid)?;
            if !seen.insert(gid) { return Err(PlayerError::InvalidParameter(format!("duplicate spirit material gid={gid}"))); }
            let mat = self.inventory.get_by_gid(gid).expect("resolved");
            if mat.is_locked() || self.formation.is_item_equipped(mat.item_id) {
                return Err(PlayerError::ResourceLockedOrDeployed(format!("spirit material item_id={} is locked or equipped", mat.item_id)));
            }
            mat_gids.push(gid);
        }

        if spirit_coin_exp > 0 { self.consume_currency(CurrencyType::SpiritCoin, spirit_coin_exp, now_ts)?; }
        let (mut bag_deltas, mut exp_gain) = (BagDelta::new(), u32::try_from(spirit_coin_exp).unwrap_or(u32::MAX));
        for gid in mat_gids {
            let mat = self.inventory.get_by_gid(gid).cloned().expect("verified");
            exp_gain = exp_gain.saturating_add(va_u32(&mat, "total_exp", 0) + 300);
            bag_deltas.merge(self.remove_item_by_gid_with_delta(gid, 1)?.1);
        }

        let (level, exp, total_exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let mut lv = va_u32(it, "reinforce_level", 1);
            let mut exp = va_u32(it, "reinforce_exp", 0).saturating_add(exp_gain);
            let total = va_u32(it, "total_exp", 0).saturating_add(exp_gain);
            while exp >= 300 && lv < 60 { exp -= 300; lv += 1; }
            it.va_item_text.insert("reinforce_level".into(), JsonValue::from(lv));
            it.va_item_text.insert("reinforce_exp".into(), JsonValue::from(exp));
            it.va_item_text.insert("total_exp".into(), JsonValue::from(total));
            (lv, exp, total)
        })?;
        Ok(SpiritReinforceOutcome { item_id, level, exp, total_exp, bag_deltas })
    }

    pub fn upgrade_awake_vnsg2(&mut self, item_id: u64, one_key: bool, now_ts: u64) -> Result<AwakeUpgradeOutcome> {
        self.require_item_class(item_id, ItemClass::Awake, "upgrade_awake_vnsg2")?;
        let steps = if one_key {
            ((self.currency(CurrencyType::AwakeArmCoin) / 100) as u32).min((self.currency(CurrencyType::Copper) / 5_000) as u32).clamp(1, 5)
        } else {
            1
        };
        self.consume_currency(CurrencyType::AwakeArmCoin, u64::from(steps) * 100, now_ts)?;
        self.consume_currency(CurrencyType::Copper, u64::from(steps) * 5_000, now_ts)?;

        let mut bag_deltas = BagDelta::new();
        let (reinforce_level, progress_level) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let r_lv = va_u32(it, "reinforce_level", 1) + steps;
            let mut p_lv = va_u32(it, "progress_level", 0);
            if r_lv >= (p_lv + 1) * 5 { p_lv += 1; }
            it.va_item_text.insert("reinforce_level".into(), JsonValue::from(r_lv));
            it.va_item_text.insert("progress_level".into(), JsonValue::from(p_lv));
            (r_lv, p_lv)
        })?;
        Ok(AwakeUpgradeOutcome { item_id, reinforce_level, progress_level, bag_deltas })
    }

    pub fn godarm_wash_upgrade(&mut self, item_id: u64, action: GodArmAction, is_ten: bool, now_ts: u64) -> Result<(JsonValue, BagDelta)> {
        self.require_item_class(item_id, ItemClass::GodArm, "godarm_wash_upgrade")?;
        let steps = if is_ten { 10u32 } else { 1 };
        match action {
            GodArmAction::Upgrade => {
                self.consume_currency(CurrencyType::GodarmCoin, u64::from(steps) * 50, now_ts)?;
                self.consume_currency(CurrencyType::Copper, u64::from(steps) * 5_000, now_ts)?;
            }
            GodArmAction::Evolve => {
                self.consume_currency(CurrencyType::GodarmCoin, 200, now_ts)?;
                self.consume_currency(CurrencyType::Copper, 25_000, now_ts)?;
            }
            GodArmAction::Wash => { self.consume_currency(CurrencyType::GodarmCoin, u64::from(steps) * 20, now_ts)?; }
            GodArmAction::ReplaceWash => {}
        }

        let mut bag_deltas = BagDelta::new();
        let va_json = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            match action {
                GodArmAction::Upgrade => {
                    let next = va_u32(it, "upgrade_level", 0).saturating_add(steps).min(10);
                    it.va_item_text.insert("upgrade_level".into(), JsonValue::from(next));
                }
                GodArmAction::Evolve => {
                    let next = va_u32(it, "progress_level", 0) + 1;
                    it.va_item_text.insert("progress_level".into(), JsonValue::from(next));
                }
                GodArmAction::Wash => {
                    it.va_item_text.insert("godArm_last_wash".into(), jobj! { "1" => u64::from(steps) * 120, "9" => u64::from(steps) * 30 });
                }
                GodArmAction::ReplaceWash => {
                    if let Some(last) = it.va_item_text.get("godArm_last_wash").cloned() {
                        it.va_item_text.insert("godArm_wash".into(), last);
                        it.va_item_text.insert("godArm_last_wash".into(), JsonValue::empty_object());
                    }
                }
            }
            JsonValue::Object(it.va_item_text.clone())
        })?;
        Ok((va_json, bag_deltas))
    }

    pub fn explore_soul(&mut self, times: u32, quick: bool, use_gold: bool, now_ts: u64) -> Result<ExploreSoulOutcome> {
        const STAGE_SPIRIT_POOLS: [[u32; 6]; 5] = [
            [200_002, 201_001, 201_002, 201_003, 201_004, 201_006],
            [200_003, 202_001, 202_002, 202_003, 202_004, 202_006],
            [200_004, 203_001, 203_002, 203_003, 203_004, 203_006],
            [204_001, 204_002, 204_003, 204_004, 204_005, 204_006],
            [204_001, 204_006, 205_001, 205_002, 205_003, 205_006],
        ];
        let count = (if quick { times.max(10) } else { times.max(1) }).min(50);
        self.ensure_bag_grid_capacity(BagType::Spirit, count)?;

        let (copper_spent, gold_spent) = if use_gold {
            let gc = u64::from(count) * 20;
            self.consume_currency(CurrencyType::Gold, gc, now_ts)?;
            (0, gc)
        } else {
            let cc = u64::from(count) * 8_000;
            self.consume_currency(CurrencyType::Copper, cc, now_ts)?;
            (cc, 0)
        };

        let mut npc_stage = self.raffle_state.get("spirit_npc").and_then(JsonValue::as_u64).unwrap_or(1) as u32;
        let (mut created_spirits, mut bag_deltas) = (Vec::with_capacity(count as usize), BagDelta::new());

        for i in 0..count {
            let pool = &STAGE_SPIRIT_POOLS[if use_gold { 3 } else { (npc_stage.clamp(1, 5) - 1) as usize }];
            let pick = (now_ts as usize).wrapping_add(i as usize * 7).wrapping_add(self.revision as usize) % pool.len();
            let (added, d) = self.add_item_with_delta(pool[pick], 1, now_ts)?;
            bag_deltas.merge(d);
            created_spirits.extend(added);
            npc_stage = if npc_stage >= 5 { 1 } else { npc_stage + 1 };
        }

        let spirit_coin_gained = u64::from(count) * 50;
        self.grant_currency(CurrencyType::SpiritCoin, spirit_coin_gained, now_ts);
        self.raffle_state.insert("spirit_npc".into(), JsonValue::from(npc_stage));
        self.bump_revision();
        Ok(ExploreSoulOutcome { created_spirits, spirit_coin_gained, copper_spent, gold_spent, npc_stage, bag_deltas })
    }

    pub fn set_user_config(&mut self, key: impl Into<String>, value: JsonValue) -> Result<()> {
        let k = key.into();
        if k.is_empty() || k.len() > 128 {
            return Err(PlayerError::InvalidParameter("vaConfig key must be 1..=128 bytes".into()));
        }
        self.va_config.insert(k, value);
        self.bump_revision();
        Ok(())
    }

    pub fn remove_user_config(&mut self, key: &str) -> Option<JsonValue> {
        let removed = self.va_config.remove(key);
        if removed.is_some() { self.bump_revision(); }
        removed
    }
}

impl PlayerProfile {
    /// Inlays a single `pill.db` (`pill_config` `1..=35`) slot `1..=#cost_item` on `hid`,
    /// deducting the authentic `item_pill` (`1200101..=1200405`) from bag when present.
    pub fn hero_pill_inlay(&mut self, hid: u64, req_pos: Option<u32>, _now_ts: u64) -> Result<(u32, u32, BagDelta)> {
        let (mut rank, mut level, mut cfg_id, _, mut cur_map) = {
            let h = self.heroes.get(&hid).ok_or(PlayerError::HeroNotFound(hid))?;
            h.normalized_pill_view()
        };
        if rank >= 7 {
            return Err(PlayerError::InvalidParameter("hero pill already at max rank 7".into()));
        }
        let mut costs = pill_config_cost_items(cfg_id);
        let pos = match req_pos {
            Some(p) => {
                if p == 0 || (p as usize) > costs.len() {
                    return Err(PlayerError::InvalidParameter(format!(
                        "invalid pill slot pos={p} for pill_config id={cfg_id} (slots=1..={})",
                        costs.len()
                    )));
                }
                p
            }
            None => {
                if let Some(free_pos) = (1..=costs.len() as u32).find(|p| !cur_map.contains_key(&p.to_string())) {
                    free_pos
                } else {
                    // Legacy 1-arg `heroPill.addPill(hid)`: if all slots in current level are inlaid,
                    // auto-advance one level (`pill_number = [7, 5]`) and inlay slot 1 of the next config!
                    let (nr, nl) = normalize_pill_rank_and_level(rank, level + 1);
                    if nr >= 7 {
                        let h = self.heroes.get_mut(&hid).expect("verified");
                        h.hero_pill_rank = 7;
                        h.hero_pill_level = 0;
                        h.va_inlay.clear();
                        self.recalculate_fight_force();
                        self.bump_revision();
                        return Ok((35, 1, BagDelta::new()));
                    }
                    rank = nr;
                    level = nl;
                    cfg_id = pill_config_id_for_rank_level(rank, level);
                    costs = pill_config_cost_items(cfg_id);
                    cur_map.clear();
                    1
                }
            }
        };

        let (pill_tid, req_cnt) = costs[(pos - 1) as usize];
        let mut delta = BagDelta::new();
        if !cur_map.contains_key(&pos.to_string()) && self.inventory.count_by_template(pill_tid) >= u64::from(req_cnt) {
            delta.merge(self.remove_item_by_template_with_delta(pill_tid, req_cnt)?.1);
        }
        cur_map.insert(pos.to_string(), JsonValue::from(pill_tid));
        if let Some(h) = self.heroes.get_mut(&hid) {
            h.hero_pill_rank = rank;
            h.hero_pill_level = level;
            h.va_inlay = cur_map;
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((cfg_id, pos, delta))
    }

    /// One-key inlays all remaining slots `1..=#cost_item` of the hero's current `pill_config` (`1..=35`).
    pub fn hero_pill_inlay_onekey(&mut self, hid: u64, _now_ts: u64) -> Result<(u32, Vec<u32>, BagDelta)> {
        let (rank, level, cfg_id, _, mut cur_map) = {
            let h = self.heroes.get(&hid).ok_or(PlayerError::HeroNotFound(hid))?;
            h.normalized_pill_view()
        };
        if rank >= 7 {
            return Ok((35, Vec::new(), BagDelta::new()));
        }
        let costs = pill_config_cost_items(cfg_id);
        let mut inlaid_now = Vec::new();
        let mut delta = BagDelta::new();
        for (idx, &(pill_tid, req_cnt)) in costs.iter().enumerate() {
            let pos = (idx + 1) as u32;
            let k = pos.to_string();
            if cur_map.contains_key(&k) {
                continue;
            }
            if self.inventory.count_by_template(pill_tid) >= u64::from(req_cnt) {
                delta.merge(self.remove_item_by_template_with_delta(pill_tid, req_cnt)?.1);
            }
            cur_map.insert(k, JsonValue::from(pill_tid));
            inlaid_now.push(pos);
        }
        if let Some(h) = self.heroes.get_mut(&hid) {
            h.hero_pill_rank = rank;
            h.hero_pill_level = level;
            h.va_inlay = cur_map;
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((cfg_id, inlaid_now, delta))
    }

    /// Promotes hero pill level (`pill_number = [7, 5]`: 5 levels `0..=4` per rank `0..=6`, max `(7, 0)` -> `pill_config` 35),
    /// clearing `va_inlay` and deducting `level_cost` (`10029`) when available.
    pub fn hero_pill_promote(&mut self, hid: u64, _now_ts: u64) -> Result<(u32, u32, u32, BagDelta)> {
        let (rank, level, cfg_id, _, _) = {
            let h = self.heroes.get(&hid).ok_or(PlayerError::HeroNotFound(hid))?;
            h.normalized_pill_view()
        };
        if rank >= 7 {
            return Ok((7, 0, 35, BagDelta::new()));
        }
        let mut delta = BagDelta::new();
        let stone_cost = pill_config_level_stone_cost(cfg_id);
        if stone_cost > 0 && self.inventory.count_by_template(10_029) >= u64::from(stone_cost) {
            delta.merge(self.remove_item_by_template_with_delta(10_029, stone_cost)?.1);
        }
        let (next_rank, next_level) = normalize_pill_rank_and_level(rank, level + 1);
        let next_cfg_id = pill_config_id_for_rank_level(next_rank, next_level);
        if let Some(h) = self.heroes.get_mut(&hid) {
            h.hero_pill_rank = next_rank;
            h.hero_pill_level = next_level;
            h.va_inlay.clear();
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((next_rank, next_level, next_cfg_id, delta))
    }

    /// Composes `item_pill` (`1200101..=1200405`) using `compose_count = 2` (`before_id -> target_id`).
    pub fn hero_pill_compose(&mut self, pill_tid: u32, one_key: bool, now_ts: u64) -> Result<BagDelta> {
        if !is_authentic_item_pill_tid(pill_tid) {
            return Ok(BagDelta::new());
        }
        let grade = pill_tid % 100;
        let (src_tid, dst_tid) = if grade >= 2 {
            (pill_tid - 1, pill_tid)
        } else {
            (pill_tid, pill_tid + 1)
        };
        let avail = self.inventory.count_by_template(src_tid);
        if avail < 2 {
            return Ok(BagDelta::new());
        }
        let crafts = if one_key {
            u32::try_from(avail / 2).unwrap_or(1).max(1)
        } else {
            1
        };
        let mut delta = self.remove_item_by_template_with_delta(src_tid, crafts * 2)?.1;
        delta.merge(self.add_item_with_delta(dst_tid, crafts, now_ts)?.1);
        self.bump_revision();
        Ok(delta)
    }
}
