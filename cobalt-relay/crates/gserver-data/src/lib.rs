#![forbid(unsafe_code)]
//! Pure-Rust asset decryptor (`bt_decrypt`) and authentic game configuration template
//! loader for **GServer (`vnsg2` / Babeltime Sanguo 2)**.

use std::collections::HashMap;
use std::io::{BufRead, BufReader, Read};
use std::sync::{LazyLock, Mutex, Once};

pub mod asset_decrypt;
pub mod asset_paths;
pub mod authentic_db;
pub use asset_decrypt as bt_decrypt;
pub mod baked_tables;
pub mod bt_row;
pub mod combat_calc;
pub mod destiny_and_copy_rewards;
pub mod drop_tables;
pub mod equip_progression;
pub use gserver_static_blobs::generated_consts;
pub use gserver_static_blobs::generated_equip_progression;

pub mod generated_hero_skills {
    //! Transparent facade over `gserver_static_blobs::generated_hero_skills`.
    use std::sync::LazyLock;

    use crate::hero_skills::HeroSkillEntry;

    pub(crate) fn hydrate_from_sections(hero_skills_raw: &'static str, validated_skills_raw: &str) {
        gserver_static_blobs::generated_hero_skills::hydrate_from_sections(
            hero_skills_raw,
            validated_skills_raw,
        );
    }

    pub(crate) fn hero_skill_entries_slice() -> &'static [HeroSkillEntry] {
        gserver_static_blobs::generated_hero_skills::hero_skill_entries_slice_with(
            crate::ensure_core_tables_hydrated,
        )
    }

    pub(crate) fn validated_skill_ids_slice() -> &'static [u32] {
        gserver_static_blobs::generated_hero_skills::validated_skill_ids_slice_with(
            crate::ensure_core_tables_hydrated,
        )
    }

    pub static HERO_SKILL_ENTRIES: LazyLock<&'static [HeroSkillEntry]> =
        LazyLock::new(hero_skill_entries_slice);

    pub static VALIDATED_SKILL_IDS: LazyLock<&'static [u32]> =
        LazyLock::new(validated_skill_ids_slice);
}

pub mod generated_m3_tables {
    //! Transparent facade over `gserver_static_blobs::generated_m3_tables`.
    use std::sync::LazyLock;

    pub(crate) fn hydrate_from_section(raw_tsv: &str) {
        gserver_static_blobs::generated_m3_tables::hydrate_from_section(raw_tsv);
    }

    fn tables() -> &'static gserver_static_blobs::generated_m3_tables::M3Tables {
        gserver_static_blobs::generated_m3_tables::tables_with(crate::ensure_core_tables_hydrated)
    }

    pub static MONSTER_SKILL_PAIRS: LazyLock<&'static [(u32, u32)]> =
        LazyLock::new(|| tables().monster_skill_pairs.as_slice());
    pub static MONSTER_SKILL_INDEX: LazyLock<&'static [(u64, u16)]> =
        LazyLock::new(|| tables().monster_skill_index.as_slice());
    pub static STAGE_EXTRA_MONSTERS: LazyLock<&'static [(u32, Vec<u32>)]> =
        LazyLock::new(|| tables().stage_extra_monsters.as_slice());
    pub static FUNCTION_NODE_RULES: LazyLock<&'static [(u32, u32, u32)]> =
        LazyLock::new(|| tables().function_node_rules.as_slice());
    pub static TM_FUNCTION_NODE_RULES: LazyLock<&'static [(u32, u32, u32)]> =
        LazyLock::new(|| tables().tm_function_node_rules.as_slice());
    pub static STRONGH_DAILY_LIMITS: LazyLock<&'static [(u32, u32)]> =
        LazyLock::new(|| tables().strongh_daily_limits.as_slice());
    pub static TM_STRONGH_DAILY_LIMITS: LazyLock<&'static [(u32, u32)]> =
        LazyLock::new(|| tables().tm_strongh_daily_limits.as_slice());
}

pub mod hero_skills;
pub mod item_direct;
pub mod json;
pub mod loader;
pub mod open_carnival;
pub mod progression_costs;
pub mod templates;
pub mod tm_box_drops;
pub mod tm_hero_progress;

pub(crate) const SNAPSHOT_ZLIB: &[u8] = include_bytes!("data/gserver_tables.bin.z");
pub(crate) const OFFICIAL_TIVO_WORLD_ZLIB: &[u8] =
    include_bytes!("data/official_tivo_world.json.zlib");
pub(crate) const OFFICIAL_BXH_ZLIB: &[u8] = include_bytes!("data/official_bxh.json.zlib");
const COMBAT_STATS_SECTION: &str = "authentic_combat_stats.tsv";
const HERO_SKILLS_SECTION: &str = "hero_skills.tsv";
const CURATED_TEMPLATES_SECTION: &str = "curated_templates.json";

/// Decompress the sanitized official VNG Tỉ Võ & Thế Giới snapshot JSON
/// (or serve zero-copy from `GSERVER_BAKED_TABLES` when pre-baked).
#[must_use]
pub fn decode_official_tivo_world_json() -> String {
    if let Some(baked) = baked_tables::baked_official_tivo_world_json() {
        return baked.to_owned();
    }
    let mut decoder = flate2::read::ZlibDecoder::new(OFFICIAL_TIVO_WORLD_ZLIB);
    let mut out = String::new();
    decoder
        .read_to_string(&mut out)
        .expect("valid official_tivo_world.json.zlib");
    out
}

/// Decompress the sanitized official VNG BXH & Formations snapshot JSON
/// (or serve zero-copy from `GSERVER_BAKED_TABLES` when pre-baked).
#[must_use]
pub fn decode_official_bxh_json() -> String {
    if let Some(baked) = baked_tables::baked_official_bxh_json() {
        return baked.to_owned();
    }
    let mut decoder = flate2::read::ZlibDecoder::new(OFFICIAL_BXH_ZLIB);
    let mut out = String::new();
    decoder
        .read_to_string(&mut out)
        .expect("valid official_bxh.json.zlib");
    out
}

#[derive(Clone, Debug)]
pub(crate) struct TocEntry {
    pub(crate) name: String,
    pub(crate) offset: usize,
    pub(crate) len: usize,
}

static INTERNED_SECTIONS: LazyLock<Mutex<HashMap<String, &'static str>>> =
    LazyLock::new(|| Mutex::new(HashMap::with_capacity(4)));

static CORE_TABLES_ONCE: Once = Once::new();

pub(crate) fn open_snapshot_body_reader() -> (
    Vec<TocEntry>,
    BufReader<flate2::read::ZlibDecoder<&'static [u8]>>,
) {
    let decoder = flate2::read::ZlibDecoder::new(SNAPSHOT_ZLIB);
    let mut reader = BufReader::with_capacity(256 * 1024, decoder);
    let mut toc_bytes = Vec::with_capacity(640);
    let n = reader
        .read_until(b'\0', &mut toc_bytes)
        .expect("valid zlib snapshot gserver_tables.bin.z");
    assert!(
        n > 0 && toc_bytes.last() == Some(&b'\0'),
        "valid snapshot TOC"
    );
    toc_bytes.pop();
    let toc_str = std::str::from_utf8(&toc_bytes).expect("UTF-8 snapshot TOC");
    let mut entries = Vec::with_capacity(16);
    for line in toc_str.lines() {
        let mut it = line.split(' ');
        if let (Some(k), Some(off), Some(len)) = (
            it.next(),
            it.next().and_then(|s| s.parse::<usize>().ok()),
            it.next().and_then(|s| s.parse::<usize>().ok()),
        ) {
            entries.push(TocEntry {
                name: k.to_owned(),
                offset: off,
                len,
            });
        }
    }
    (entries, reader)
}

fn core_prefix_end(toc: &[TocEntry]) -> usize {
    toc.iter()
        .filter(|e| e.name != COMBAT_STATS_SECTION)
        .map(|e| e.offset + e.len)
        .max()
        .unwrap_or(0)
}

pub(crate) fn skip_exact<R: Read>(reader: &mut R, mut remaining: usize) {
    let mut scratch = [0u8; 32 * 1024];
    while remaining > 0 {
        let want = remaining.min(scratch.len());
        let n = reader
            .read(&mut scratch[..want])
            .expect("valid zlib snapshot body skip");
        assert!(n > 0, "unexpected EOF while skipping snapshot body");
        remaining -= n;
    }
}

fn intern_static_section(name: &str, content: &str) -> &'static str {
    let mut guard = INTERNED_SECTIONS.lock().unwrap_or_else(|e| e.into_inner());
    if let Some(&existing) = guard.get(name) {
        return existing;
    }
    let leaked: &'static str = Box::leak(content.to_owned().into_boxed_str());
    guard.insert(name.to_owned(), leaked);
    leaked
}

fn section_from_buf<'a>(toc: &[TocEntry], buf: &'a str, name: &str) -> &'a str {
    let entry = toc
        .iter()
        .find(|e| e.name == name)
        .unwrap_or_else(|| panic!("missing snapshot section: {name}"));
    &buf[entry.offset..entry.offset + entry.len]
}

fn hydrate_core_from_reader<R: Read>(toc: &[TocEntry], reader: &mut R, prefix_end: usize) {
    let mut raw = vec![0u8; prefix_end];
    reader
        .read_exact(&mut raw)
        .expect("valid zlib snapshot core prefix");
    let prefix_body = String::from_utf8(raw).expect("UTF-8 snapshot core prefix");

    let hero_skills_static = intern_static_section(
        HERO_SKILLS_SECTION,
        section_from_buf(toc, &prefix_body, HERO_SKILLS_SECTION),
    );
    let _ = intern_static_section(
        CURATED_TEMPLATES_SECTION,
        section_from_buf(toc, &prefix_body, CURATED_TEMPLATES_SECTION),
    );

    generated_hero_skills::hydrate_from_sections(
        hero_skills_static,
        section_from_buf(toc, &prefix_body, "validated_skill_ids.txt"),
    );
    generated_m3_tables::hydrate_from_section(section_from_buf(toc, &prefix_body, "m3_tables.tsv"));
    item_direct::hydrate_from_section(section_from_buf(
        toc,
        &prefix_body,
        "item_direct_rewards.tsv",
    ));
    authentic_db::hydrate_from_sections(&authentic_db::AuthenticDbSections {
        heroes: section_from_buf(toc, &prefix_body, "authentic_heroes.tsv"),
        items: section_from_buf(toc, &prefix_body, "authentic_items.tsv"),
        exp_curves: section_from_buf(toc, &prefix_body, "authentic_exp_curves.tsv"),
        vip: section_from_buf(toc, &prefix_body, "authentic_vip.tsv"),
        stages: section_from_buf(toc, &prefix_body, "authentic_stages.tsv"),
        chapters: section_from_buf(toc, &prefix_body, "authentic_chapters.tsv"),
        discover: section_from_buf(toc, &prefix_body, "authentic_discover.tsv"),
        modes: section_from_buf(toc, &prefix_body, "authentic_modes.tsv"),
        raffle: section_from_buf(toc, &prefix_body, "authentic_raffle.tsv"),
    });
}

fn record_static_section(name: &str, content: &'static str) -> &'static str {
    let mut guard = INTERNED_SECTIONS.lock().unwrap_or_else(|e| e.into_inner());
    if let Some(&existing) = guard.get(name) {
        return existing;
    }
    guard.insert(name.to_owned(), content);
    content
}

fn hydrate_core_from_baked() -> bool {
    let Some(hero_skills_static) = baked_tables::baked_section(HERO_SKILLS_SECTION) else {
        return false;
    };
    let Some(curated_static) = baked_tables::baked_section(CURATED_TEMPLATES_SECTION) else {
        return false;
    };
    let sec = |name: &str| {
        baked_tables::baked_section(name)
            .unwrap_or_else(|| panic!("missing baked snapshot section: {name}"))
    };

    let _ = record_static_section(HERO_SKILLS_SECTION, hero_skills_static);
    let _ = record_static_section(CURATED_TEMPLATES_SECTION, curated_static);

    generated_hero_skills::hydrate_from_sections(
        hero_skills_static,
        sec("validated_skill_ids.txt"),
    );
    generated_m3_tables::hydrate_from_section(sec("m3_tables.tsv"));
    item_direct::hydrate_from_section(sec("item_direct_rewards.tsv"));
    authentic_db::hydrate_from_sections(&authentic_db::AuthenticDbSections {
        heroes: sec("authentic_heroes.tsv"),
        items: sec("authentic_items.tsv"),
        exp_curves: sec("authentic_exp_curves.tsv"),
        vip: sec("authentic_vip.tsv"),
        stages: sec("authentic_stages.tsv"),
        chapters: sec("authentic_chapters.tsv"),
        discover: sec("authentic_discover.tsv"),
        modes: sec("authentic_modes.tsv"),
        raffle: sec("authentic_raffle.tsv"),
    });
    true
}

pub(crate) fn ensure_core_tables_hydrated() {
    CORE_TABLES_ONCE.call_once(|| {
        if hydrate_core_from_baked() {
            return;
        }
        let (toc, mut reader) = open_snapshot_body_reader();
        let prefix_end = core_prefix_end(&toc);
        hydrate_core_from_reader(&toc, &mut reader, prefix_end);
    });
}

pub(crate) fn stream_combat_stats_lines<F: FnMut(&str)>(mut on_line: F) {
    if let Some(baked) = baked_tables::baked_section(COMBAT_STATS_SECTION) {
        for raw in baked.split('\n') {
            on_line(raw.trim_end_matches('\r'));
        }
        return;
    }
    let (toc, mut reader) = open_snapshot_body_reader();
    let combat_entry = toc
        .iter()
        .find(|e| e.name == COMBAT_STATS_SECTION)
        .unwrap_or_else(|| panic!("missing snapshot section: {COMBAT_STATS_SECTION}"))
        .clone();
    if combat_entry.offset > 0 {
        skip_exact(&mut reader, combat_entry.offset);
    }
    let mut section_reader = reader.take(combat_entry.len as u64);
    let mut carry: Vec<u8> = Vec::with_capacity(512);
    loop {
        let buf = section_reader
            .fill_buf()
            .expect("valid zlib authentic_combat_stats.tsv chunk");
        if buf.is_empty() {
            if !carry.is_empty() {
                let line = std::str::from_utf8(&carry).expect("UTF-8 combat_stats tail");
                on_line(line.trim_end_matches('\r'));
            }
            break;
        }
        let buf_len = buf.len();
        let mut start = 0usize;
        if !carry.is_empty() {
            if let Some(nl_rel) = buf.iter().position(|&b| b == b'\n') {
                carry.extend_from_slice(&buf[..nl_rel]);
                let line = std::str::from_utf8(&carry).expect("UTF-8 combat_stats boundary line");
                on_line(line.trim_end_matches('\r'));
                carry.clear();
                start = nl_rel + 1;
            } else {
                carry.extend_from_slice(buf);
                section_reader.consume(buf_len);
                continue;
            }
        }
        let rem = &buf[start..];
        if let Some(last_nl_rel) = rem.iter().rposition(|&b| b == b'\n') {
            let complete =
                std::str::from_utf8(&rem[..last_nl_rel]).expect("UTF-8 combat_stats block");
            for raw in complete.split('\n') {
                on_line(raw.trim_end_matches('\r'));
            }
            let tail = &rem[last_nl_rel + 1..];
            if !tail.is_empty() {
                carry.extend_from_slice(tail);
            }
        } else if !rem.is_empty() {
            carry.extend_from_slice(rem);
        }
        section_reader.consume(buf_len);
    }
}

/// Returns an embedded section from `gserver_tables.bin.z` as `&'static str`, interning only
/// sections explicitly requested rather than holding the full 10.41 MiB snapshot permanently.
pub fn data_section(name: &str) -> &'static str {
    if let Some(baked) = baked_tables::baked_section(name) {
        if name == HERO_SKILLS_SECTION || name == CURATED_TEMPLATES_SECTION {
            return record_static_section(name, baked);
        }
        return baked;
    }
    if let Some(&cached) = INTERNED_SECTIONS
        .lock()
        .unwrap_or_else(|e| e.into_inner())
        .get(name)
    {
        return cached;
    }

    if name == HERO_SKILLS_SECTION || name == CURATED_TEMPLATES_SECTION {
        ensure_core_tables_hydrated();
        if let Some(&cached) = INTERNED_SECTIONS
            .lock()
            .unwrap_or_else(|e| e.into_inner())
            .get(name)
        {
            return cached;
        }
    }

    let (toc, mut reader) = open_snapshot_body_reader();
    let entry = toc
        .iter()
        .find(|e| e.name == name)
        .unwrap_or_else(|| panic!("missing snapshot section: {name}"));
    skip_exact(&mut reader, entry.offset);
    let mut raw = vec![0u8; entry.len];
    reader
        .read_exact(&mut raw)
        .expect("valid zlib snapshot section payload");
    let text = String::from_utf8(raw).expect("UTF-8 snapshot section payload");
    intern_static_section(name, &text)
}

pub use authentic_db::{
    authentic_arena_rank_reward, authentic_chapter, authentic_chapters, authentic_discover_cities,
    authentic_discover_city, authentic_exp_curve, authentic_exp_curves, authentic_hero,
    authentic_heroes, authentic_item, authentic_items, authentic_mode, authentic_modes,
    authentic_raffle_pools, authentic_stage, authentic_stages, authentic_vip, authentic_vips,
    parse_reward_triples, pick_authentic_raffle_hero, pick_authentic_raffle_hero_quality,
    AuthenticChapterRow, AuthenticDiscoverCityRow, AuthenticExpCurve, AuthenticHeroRow,
    AuthenticItemRow, AuthenticModeRow, AuthenticRaffleEntry, AuthenticRewardTriple,
    AuthenticStageRow, AuthenticVipRow,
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
    FashionStatRow, HeroCalcInput, HeroCombatStats, HeroDestinyNodeRow, HeroGiftRow, HeroStatRow,
    MonsterCombatRecord, SquadCalcInput, SquadCalcOutput, SuitStatRow, UnionStatRow,
    COMBAT_KEY_LIST,
};
pub use destiny_and_copy_rewards::{
    authentic_awake_first_reward, authentic_destiny_first_id, authentic_destiny_next_node,
    authentic_destiny_node, authentic_destiny_node_for_item, authentic_dota_elite_row,
    authentic_themed_copy_first_pass_reward, AuthenticDestinyNode, AuthenticDotaEliteRow,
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
    stage_extra_monsters, strongh_daily_limit, validate_embedded_hero_skill_mappings,
    validate_raw_skill_id, validate_raw_skill_id_with_extra, HeroSkillEntry,
    HeroSkillFallbackReason, HeroSkillResolutionSource, HeroSkillValidationReport,
    InvalidHeroSkillDetail, ResolvedHeroBattleSkills, SkillIdValidationError,
    AWAKE_SKILL_CHANGE_RANK, FALLBACK_NORMAL_SKILL_ID, FALLBACK_RAGE_SKILL_ID,
};
pub use item_direct::{
    direct_item_reward_count, lookup_direct_item_reward, lookup_direct_item_reward_for_realm,
    DirectItemRewardEntry,
};
pub use json::{parse_json, JsonError, JsonValue};
pub use loader::{
    ExportedDatabaseDir, ExportedTable, GameDataStore, LoaderError, TableManifestEntry,
};
pub use templates::{
    bag_by_id, embedded_curated_json, exp_curve_by_id, gear_suit_by_id, hero_by_htid, hero_by_name,
    is_protagonist_htid, is_valid_hero_htid, is_valid_item_tid, is_valid_town_id, item_by_tid,
    items_by_category, protagonist_by_utid, town_by_id, BagLimitTemplate, GearSuitTemplate,
    HeroTemplate, ItemCategory, ItemTemplate, Kingdom, LevelExpCurveTemplate, ProtagonistTemplate,
    RewardCurrencyType, TownTemplate,
};
pub use tm_hero_progress::{
    mainline_hero_max_evolve_level, mainline_hero_progress_step, tm_hero_max_evolve_level,
    tm_hero_progress_step, TmHeroProgressStep,
};

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn permanent_interned_snapshot_stays_under_200kb_after_full_hydration() {
        let _ = AuthenticGameDb::global();
        let _ = authentic_heroes();
        let _ = authentic_items();
        let _ = authentic_stages();
        let _ = authentic_modes();
        let _ = authentic_raffle_pools();
        let _ = direct_item_reward_count();
        let _ = all_hero_skill_entries();
        let _ = all_validated_skill_ids();
        let _ = *MONSTER_SKILL_INDEX;
        let _ = embedded_curated_json().expect("curated_templates.json");

        let guard = INTERNED_SECTIONS.lock().unwrap_or_else(|e| e.into_inner());
        let interned_bytes: usize = guard.values().map(|s| s.len()).sum();
        assert_eq!(
            guard.len(),
            2,
            "only hero_skills.tsv and curated_templates.json should stay interned"
        );
        assert!(
            interned_bytes < 200 * 1024,
            "permanent interned snapshot text must stay < 200 KiB, got {interned_bytes} B"
        );
    }
}
