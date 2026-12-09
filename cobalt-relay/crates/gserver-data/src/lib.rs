#![forbid(unsafe_code)]
//! Pure-Rust asset decryptor (`bt_decrypt`) and authentic game configuration template
//! loader for **GServer (`vnsg2` / Babeltime Sanguo 2)**.

use std::io::Read;
use std::sync::LazyLock;

pub mod authentic_db;
pub mod bt_decrypt;
pub mod bt_row;
pub mod combat_calc;
pub mod generated_consts;
pub mod generated_hero_skills;
pub mod generated_m3_tables;
pub mod hero_skills;
pub mod item_direct;
pub mod json;
pub mod loader;
pub mod templates;

static SNAPSHOT: LazyLock<String> = LazyLock::new(|| {
    let mut out = String::new();
    flate2::read::ZlibDecoder::new(&include_bytes!("data/gserver_tables.bin.z")[..])
        .read_to_string(&mut out)
        .expect("valid zlib snapshot gserver_tables.bin.z");
    out
});

pub(crate) fn data_section(name: &str) -> &'static str {
    let (toc, body) = SNAPSHOT
        .as_str()
        .split_once('\0')
        .expect("valid snapshot TOC");
    for line in toc.lines() {
        let mut it = line.split(' ');
        if let (Some(k), Some(off), Some(len)) = (
            it.next(),
            it.next().and_then(|s| s.parse::<usize>().ok()),
            it.next().and_then(|s| s.parse::<usize>().ok()),
        ) {
            if k == name {
                return &body[off..off + len];
            }
        }
    }
    panic!("missing snapshot section: {name}");
}

pub use authentic_db::{
    authentic_arena_rank_reward, authentic_chapter, authentic_chapters, authentic_discover_cities,
    authentic_discover_city, authentic_exp_curve, authentic_exp_curves, authentic_hero,
    authentic_heroes, authentic_item, authentic_items, authentic_mode, authentic_modes,
    authentic_raffle_pools, authentic_stage, authentic_stages, authentic_vip, authentic_vips,
    parse_reward_triples, pick_authentic_raffle_hero, AuthenticChapterRow, AuthenticDiscoverCityRow,
    AuthenticExpCurve, AuthenticHeroRow, AuthenticItemRow, AuthenticModeRow, AuthenticRaffleEntry,
    AuthenticRewardTriple, AuthenticStageRow, AuthenticVipRow,
};
pub use bt_decrypt::{
    bt_decrypt, bt_decrypt_strict, bt_decrypt_vec, bt_encrypt_vec, clear_runtime_key_tables,
    decrypt_babeltime_cell, decrypt_basic_in_place, decrypt_buffer_in_place, has_decrypt_keys,
    is_bt_encrypted_buffer, normalize_asset_path, register_key_table, replace_file_extension,
    resolve_relative_asset_path, DecryptResult, DecryptStatus, BT_DECRYPT_HEADER_SIZE,
    BT_DECRYPT_MAGIC, BT_DEFAULT_KEY_TABLES, BT_KEY_TABLE_COUNT, BT_MAX_KEY_INDEX,
    BT_MAX_KEY_LENGTH,
};
pub use combat_calc::{
    is_qa_test_hero_htid, per_add_affix, per_final_affix, percent_final_affix, AuthenticGameDb,
    BuddyStatRow, BuddyUpgradeRow, DressHeroStatRow, EquipStatRow, EquippedItemInput,
    FashionStatRow, HeroCalcInput, HeroCombatStats, HeroDestinyNodeRow, MonsterCombatRecord, HeroGiftRow, HeroStatRow,
    SquadCalcInput, SquadCalcOutput, SuitStatRow, UnionStatRow, COMBAT_KEY_LIST,
};
pub use generated_consts::{
    BAG_LIMITS, CURRENT_VERSION_LEVEL_LIMIT, DEFAULT_STARTER_TOWN_ID, GEAR_SUITS,
    GLOBAL_ENERGY_LIMIT, GLOBAL_STAMINA_LIMIT, HEROES, ITEMS, LEVEL_EXP_CURVES, LUOYANG_TOWN_ID,
    PROTAGONISTS, TOWNS,
};
pub use generated_hero_skills::{HERO_SKILL_ENTRIES, VALIDATED_SKILL_IDS};
pub use generated_m3_tables::{
    FUNCTION_NODE_RULES, MONSTER_SKILL_INDEX, MONSTER_SKILL_PAIRS, STAGE_EXTRA_MONSTERS,
    STRONGH_DAILY_LIMITS, TM_FUNCTION_NODE_RULES, TM_STRONGH_DAILY_LIMITS,
};
pub use hero_skills::{
    all_hero_skill_entries, all_validated_skill_ids, find_inherited_tier_skill_entry,
    hero_skill_entry_by_htid, hero_skill_fallback_slot_count, hero_skill_fallback_template_count,
    is_validated_skill_id, monster_default_skill_unit_count, monster_skills_by_id,
    resolve_hero_battle_skills, resolve_hero_battle_skills_with_awake,
    resolve_unit_or_monster_battle_skills, resolve_unit_or_monster_battle_skills_u64,
    stage_extra_monsters, strongh_daily_limit,
    validate_embedded_hero_skill_mappings, validate_raw_skill_id, validate_raw_skill_id_with_extra,
    HeroSkillEntry, HeroSkillFallbackReason, HeroSkillResolutionSource, HeroSkillValidationReport,
    InvalidHeroSkillDetail, ResolvedHeroBattleSkills, SkillIdValidationError,
    AWAKE_SKILL_CHANGE_RANK, FALLBACK_NORMAL_SKILL_ID, FALLBACK_RAGE_SKILL_ID,
};
pub use item_direct::{
    direct_item_reward_count, lookup_direct_item_reward, lookup_direct_item_reward_for_realm,
    DirectItemRewardEntry,
};
pub use json::{parse_json, JsonError, JsonValue};
pub use loader::{ExportedDatabaseDir, ExportedTable, GameDataStore, LoaderError, TableManifestEntry};
pub use templates::{
    bag_by_id, embedded_curated_json, exp_curve_by_id, gear_suit_by_id, hero_by_htid,
    hero_by_name, is_protagonist_htid, is_valid_hero_htid, is_valid_item_tid, is_valid_town_id,
    item_by_tid, items_by_category, protagonist_by_utid, town_by_id, BagLimitTemplate,
    GearSuitTemplate, HeroTemplate, ItemCategory, ItemTemplate, Kingdom, LevelExpCurveTemplate,
    ProtagonistTemplate, RewardCurrencyType, TownTemplate,
};
