//! Typed GServer (`vnsg2`) game configuration templates, lookup helpers, and
//! `LevelUpExpReader.lua`-compatible XP curve calculations.

use std::sync::LazyLock;

use crate::generated_consts::{
    BAG_LIMITS, GEAR_SUITS, HEROES, ITEMS, LEVEL_EXP_CURVES, PROTAGONISTS, TOWNS,
};
use crate::hero_skills::{
    hero_skill_entry_by_htid, resolve_hero_battle_skills, ResolvedHeroBattleSkills,
};
use crate::json::{parse_json, JsonError, JsonValue};

/// Raw embedded `curated_templates.json` unpacked from `gserver_tables.bin.z`.
pub static EMBEDDED_CURATED_JSON: LazyLock<&'static str> =
    LazyLock::new(|| crate::data_section("curated_templates.json"));

/// Parses the embedded `curated_templates.json` document into a [`JsonValue`] tree.
pub fn embedded_curated_json() -> Result<JsonValue, JsonError> {
    parse_json(*EMBEDDED_CURATED_JSON)
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[repr(u32)]
pub enum RewardCurrencyType {
    Silver = 1,
    Gold = 2,
    Item = 4,
    Hero = 5,
    Prestige = 9,
    TowerCoin = 10,
    Stamina = 14,
    SoulJewel = 15,
    ClanContribution = 17,
    Energy = 18,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[repr(u8)]
pub enum Kingdom {
    Protagonist = 0,
    Wei = 1,
    Shu = 2,
    Wu = 3,
    Qun = 4,
    Famous = 5,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ItemCategory {
    StaminaPill,
    EnergyPill,
    GoldVoucher,
    RecruitToken,
    ExpItem,
    UpgradeMaterial,
    RedMaterial,
    GoldMaterial,
    EquipmentChest,
    HeroChest,
    FragmentChest,
    ChestKey,
    HeroFragment,
    StarterGear,
    PurpleGear,
    OrangeGear,
    RedGear,
    GoldGear,
    DarkGoldGear,
    PurpleGoldGear,
    ColorGoldGear,
    GildGoldGear,
    RedTreasure,
    GoldTreasure,
    ProtagonistJewel,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ProtagonistTemplate {
    pub utid: u32,
    pub starter_htid: u32,
    pub name_vi: &'static str,
    pub name_en: &'static str,
    pub sex: u8,
    pub career: u8,
    pub hero_index_create_ui: u8,
    pub spine_res_id: u32,
    pub motion_id: &'static str,
    pub head_icon: &'static str,
    pub body_image: &'static str,
    pub init_quality: u8,
    pub qualification: u16,
    pub exp_curve_id: u32,
    pub destiny_treasure_id: u32,
    pub quality_htids: &'static [u32],
    pub com_atk: u32,
    pub angry_atk: u32,
}

impl ProtagonistTemplate {
    pub fn battle_skills_for_htid(&self, htid: u32) -> ResolvedHeroBattleSkills {
        let target = if self.quality_htids.contains(&htid) {
            htid
        } else {
            self.starter_htid
        };
        resolve_hero_battle_skills(target)
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct HeroTemplate {
    pub htid: u32,
    pub name_vi: &'static str,
    pub name_en: &'static str,
    pub kingdom: Kingdom,
    pub sex: u8,
    pub career: u8,
    pub init_quality: u8,
    pub qualification: u16,
    pub exp_curve_id: u32,
    pub fragment_tid: u32,
    pub fragment_count: u16,
    pub motion_id: &'static str,
    pub awakened_htid: u32,
    pub red_evolved_htid: u32,
    pub gold_htid: u32,
    pub dark_gold_htid: u32,
    pub purple_gold_htid: u32,
    pub color_gold_htid: u32,
    pub com_atk: u32,
    pub angry_atk: u32,
}

impl HeroTemplate {
    pub fn matches_any_tier(&self, candidate_htid: u32) -> bool {
        candidate_htid != 0
            && [
                self.htid,
                self.awakened_htid,
                self.red_evolved_htid,
                self.gold_htid,
                self.dark_gold_htid,
                self.purple_gold_htid,
                self.color_gold_htid,
            ]
            .contains(&candidate_htid)
    }

    pub fn battle_skills_for_tier(&self, tier_htid: u32) -> ResolvedHeroBattleSkills {
        let target = if self.matches_any_tier(tier_htid) {
            tier_htid
        } else {
            self.htid
        };
        resolve_hero_battle_skills(target)
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ItemTemplate {
    pub item_tid: u32,
    pub category: ItemCategory,
    pub db_table: &'static str,
    pub name_vi: &'static str,
    pub name_en: &'static str,
    pub quality: u8,
    pub stack_limit: u32,
    pub desc_vi: &'static str,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct GearSuitTemplate {
    pub suit_id: u32,
    pub name_vi: &'static str,
    pub quality: u8,
    pub max_lock: u8,
    pub suit_items: &'static [u32],
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct TownTemplate {
    pub town_id: u32,
    pub name_vi: &'static str,
    pub town_type: u8,
    pub born_x: i32,
    pub born_y: i32,
    pub in_level: u32,
    pub see_number: u32,
    pub call_number: u32,
    pub min_x: i32,
    pub max_x: i32,
    pub min_y: i32,
    pub max_y: i32,
    pub npc_ids: &'static [u32],
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct BagLimitTemplate {
    pub bag_id: u32,
    pub name_vi: &'static str,
    pub db_names: &'static [&'static str],
    pub bag_type: u8,
    pub base_capacity: u32,
    pub buy_storage_limit: u32,
    pub buy_storage_step: u32,
}

impl BagLimitTemplate {
    pub const fn max_expandable_capacity(&self) -> u32 {
        if self.base_capacity == 0 {
            0
        } else {
            self.base_capacity + self.buy_storage_limit * self.buy_storage_step
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct LevelExpCurveTemplate {
    pub curve_id: u32,
    pub name_vi: &'static str,
    pub max_level: u32,
    pub exp_by_index: [u64; 231],
}

impl LevelExpCurveTemplate {
    pub fn next_level_need_exp(&self, current_level: u32) -> u64 {
        let idx = usize::try_from(current_level).unwrap_or(usize::MAX);
        self.exp_by_index.get(idx).copied().unwrap_or(0)
    }

    pub fn can_level_up(&self, current_level: u32) -> bool {
        current_level >= 1 && current_level < self.max_level && self.next_level_need_exp(current_level) > 0
    }

    pub fn total_exp_for_level(&self, target_level: u32) -> u64 {
        if target_level <= 1 {
            return 0;
        }
        let end_idx = usize::try_from(target_level - 1)
            .unwrap_or(self.exp_by_index.len() - 1)
            .min(self.exp_by_index.len() - 1);
        self.exp_by_index[..=end_idx]
            .iter()
            .fold(0u64, |acc, &v| acc.saturating_add(v))
    }

    pub fn level_from_total_exp(&self, total_exp: u64, old_level: u32) -> u32 {
        let mut new_level = old_level.max(1);
        while total_exp >= self.total_exp_for_level(new_level + 1) && self.can_level_up(new_level) {
            new_level += 1;
        }
        new_level
    }
}

pub fn protagonist_by_utid(utid: u32) -> Option<&'static ProtagonistTemplate> {
    PROTAGONISTS.iter().find(|p| p.utid == utid)
}

pub fn is_protagonist_htid(htid: u32) -> bool {
    PROTAGONISTS.iter().any(|p| p.quality_htids.contains(&htid))
}

pub fn hero_by_htid(htid: u32) -> Option<&'static HeroTemplate> {
    HEROES.iter().find(|h| h.matches_any_tier(htid))
}

pub fn hero_by_name(query: &str) -> Option<&'static HeroTemplate> {
    let q = query.trim().to_lowercase();
    HEROES
        .iter()
        .find(|h| h.name_en.to_lowercase() == q || h.name_vi.to_lowercase() == q)
}

pub fn is_valid_hero_htid(htid: u32) -> bool {
    is_protagonist_htid(htid)
        || hero_by_htid(htid).is_some()
        || crate::authentic_db::authentic_hero(htid).is_some_and(|h| {
            crate::is_validated_skill_id(h.com_atk) && crate::is_validated_skill_id(h.angry_atk)
        })
        || hero_skill_entry_by_htid(htid).is_some_and(|e| {
            e.com_atk.is_some_and(crate::is_validated_skill_id)
                && e.angry_atk.is_some_and(crate::is_validated_skill_id)
        })
}

pub fn item_by_tid(item_tid: u32) -> Option<&'static ItemTemplate> {
    ITEMS.iter().find(|i| i.item_tid == item_tid)
}

pub fn items_by_category(category: ItemCategory) -> Vec<&'static ItemTemplate> {
    ITEMS.iter().filter(|i| i.category == category).collect()
}

pub fn is_valid_item_tid(item_tid: u32) -> bool {
    item_by_tid(item_tid).is_some()
        || GEAR_SUITS.iter().any(|s| s.suit_items.contains(&item_tid))
        || crate::authentic_db::authentic_item(item_tid).is_some()
}

pub fn gear_suit_by_id(suit_id: u32) -> Option<&'static GearSuitTemplate> {
    GEAR_SUITS.iter().find(|s| s.suit_id == suit_id)
}

pub fn town_by_id(town_id: u32) -> Option<&'static TownTemplate> {
    TOWNS.iter().find(|t| t.town_id == town_id)
}

pub fn is_valid_town_id(town_id: u32) -> bool {
    town_by_id(town_id).is_some()
}

pub fn bag_by_id(bag_id: u32) -> Option<&'static BagLimitTemplate> {
    BAG_LIMITS.iter().find(|b| b.bag_id == bag_id)
}

pub fn exp_curve_by_id(curve_id: u32) -> Option<&'static LevelExpCurveTemplate> {
    LEVEL_EXP_CURVES.iter().find(|c| c.curve_id == curve_id)
}
