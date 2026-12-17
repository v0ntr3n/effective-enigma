//! Typed GServer (`vnsg2`) game configuration templates, lookup helpers, and
//! `LevelUpExpReader.lua`-compatible XP curve calculations.

use std::sync::LazyLock;

use crate::generated_consts::{
    BAG_LIMITS, GEAR_SUITS, HEROES, ITEMS, LEVEL_EXP_CURVES, PROTAGONISTS, TOWNS,
};
use crate::hero_skills::hero_skill_entry_by_htid;
use crate::json::{parse_json, JsonError, JsonValue};

pub use gserver_static_blobs::templates::{
    BagLimitTemplate, GearSuitTemplate, HeroTemplate, ItemCategory, ItemTemplate, Kingdom,
    LevelExpCurveTemplate, ProtagonistTemplate, RewardCurrencyType, TownTemplate,
};

/// Raw embedded `curated_templates.json` unpacked from `gserver_tables.bin.z`.
pub static EMBEDDED_CURATED_JSON: LazyLock<&'static str> =
    LazyLock::new(|| crate::data_section("curated_templates.json"));

static PARSED_EMBEDDED_CURATED_JSON: LazyLock<Result<JsonValue, JsonError>> =
    LazyLock::new(|| parse_json(*EMBEDDED_CURATED_JSON));

/// Returns the cached parsed [`JsonValue`] tree for embedded `curated_templates.json`.
pub fn embedded_curated_json() -> Result<JsonValue, JsonError> {
    PARSED_EMBEDDED_CURATED_JSON.clone()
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

#[inline]
fn eq_case_insensitive_no_alloc(candidate: &str, query: &str) -> bool {
    if query.is_ascii() {
        return candidate.is_ascii() && candidate.eq_ignore_ascii_case(query);
    }
    if candidate.is_ascii() {
        return false;
    }
    candidate == query
        || candidate
            .chars()
            .flat_map(char::to_lowercase)
            .eq(query.chars().flat_map(char::to_lowercase))
}

pub fn hero_by_name(query: &str) -> Option<&'static HeroTemplate> {
    let q = query.trim();
    if q.is_empty() {
        return None;
    }
    HEROES.iter().find(|h| {
        eq_case_insensitive_no_alloc(h.name_en, q) || eq_case_insensitive_no_alloc(h.name_vi, q)
    })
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
