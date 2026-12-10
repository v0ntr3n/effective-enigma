//! Compact runtime loader for authentic `hero.db` + `timeMachine_hero.db` skill entries
//! and `skill.db` validated skill IDs unpacked from `gserver_tables.bin.z`.

use std::sync::{LazyLock, OnceLock};

use crate::hero_skills::HeroSkillEntry;

static HERO_SKILL_VEC: OnceLock<Vec<HeroSkillEntry>> = OnceLock::new();
static VALIDATED_SKILL_VEC: OnceLock<Vec<u32>> = OnceLock::new();

fn parse_hero_skills(raw: &'static str) -> Vec<HeroSkillEntry> {
    let mut out = Vec::with_capacity(960);
    for line in raw.lines() {
        if line.is_empty() {
            continue;
        }
        let p: Vec<&'static str> = line.split('\t').collect();
        if p.len() < 13 {
            continue;
        }
        let u = |i: usize| -> u32 { p[i].parse().unwrap_or(0) };
        let (com, angry, aw_com, aw_angry) = (u(7), u(8), u(9), u(10));
        out.push(HeroSkillEntry {
            htid: u(0),
            name_vi: p[1],
            prototype_htid: u(2),
            country: u(3) as u8,
            init_quality: u(4) as u8,
            is_protagonist: u(5) != 0,
            is_show: u(6) != 0,
            com_atk: (com > 0).then_some(com),
            angry_atk: (angry > 0).then_some(angry),
            awake_com_atk: (aw_com > 0).then_some(aw_com),
            awake_angry_atk: (aw_angry > 0).then_some(aw_angry),
            tray_gold_htid: u(11),
            gild_gold_htid: u(12),
        });
    }
    out
}

fn parse_validated_skill_ids(raw: &str) -> Vec<u32> {
    raw.lines()
        .filter_map(|s| s.trim().parse::<u32>().ok())
        .collect()
}

pub(crate) fn hydrate_from_sections(hero_skills_raw: &'static str, validated_skills_raw: &str) {
    let _ = HERO_SKILL_VEC.get_or_init(|| parse_hero_skills(hero_skills_raw));
    let _ = VALIDATED_SKILL_VEC.get_or_init(|| parse_validated_skill_ids(validated_skills_raw));
}

fn hero_skill_vec() -> &'static Vec<HeroSkillEntry> {
    if let Some(v) = HERO_SKILL_VEC.get() {
        return v;
    }
    crate::ensure_core_tables_hydrated();
    HERO_SKILL_VEC.get().expect("HERO_SKILL_VEC hydrated")
}

fn validated_skill_vec() -> &'static Vec<u32> {
    if let Some(v) = VALIDATED_SKILL_VEC.get() {
        return v;
    }
    crate::ensure_core_tables_hydrated();
    VALIDATED_SKILL_VEC
        .get()
        .expect("VALIDATED_SKILL_VEC hydrated")
}

pub(crate) fn hero_skill_entries_slice() -> &'static [HeroSkillEntry] {
    hero_skill_vec().as_slice()
}

pub(crate) fn validated_skill_ids_slice() -> &'static [u32] {
    validated_skill_vec().as_slice()
}

pub static HERO_SKILL_ENTRIES: LazyLock<&'static [HeroSkillEntry]> =
    LazyLock::new(hero_skill_entries_slice);

pub static VALIDATED_SKILL_IDS: LazyLock<&'static [u32]> =
    LazyLock::new(validated_skill_ids_slice);
