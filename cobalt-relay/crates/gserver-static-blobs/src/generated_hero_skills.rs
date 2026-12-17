//! Compact runtime loader for authentic `hero.db` + `timeMachine_hero.db` skill entries
//! and `skill.db` validated skill IDs unpacked from `gserver_tables.bin.z`.

use std::sync::OnceLock;

/// Authentic hero skill configuration row extracted from `timeMachine_hero.db` (`HeroReader.lua`).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct HeroSkillEntry {
    pub htid: u32,
    pub name_vi: &'static str,
    pub prototype_htid: u32,
    pub country: u8,
    pub init_quality: u8,
    pub is_protagonist: bool,
    pub is_show: bool,
    pub com_atk: Option<u32>,
    pub angry_atk: Option<u32>,
    pub awake_com_atk: Option<u32>,
    pub awake_angry_atk: Option<u32>,
    pub tray_gold_htid: u32,
    pub gild_gold_htid: u32,
}

static HERO_SKILL_VEC: OnceLock<Vec<HeroSkillEntry>> = OnceLock::new();
static VALIDATED_SKILL_VEC: OnceLock<Vec<u32>> = OnceLock::new();

pub fn parse_hero_skills(raw: &'static str) -> Vec<HeroSkillEntry> {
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

pub fn parse_validated_skill_ids(raw: &str) -> Vec<u32> {
    raw.lines()
        .filter_map(|s| s.trim().parse::<u32>().ok())
        .collect()
}

pub fn hydrate_from_sections(hero_skills_raw: &'static str, validated_skills_raw: &str) {
    let _ = HERO_SKILL_VEC.get_or_init(|| parse_hero_skills(hero_skills_raw));
    let _ = VALIDATED_SKILL_VEC.get_or_init(|| parse_validated_skill_ids(validated_skills_raw));
}

pub fn hero_skill_entries_slice_with(ensure_hydrated: fn()) -> &'static [HeroSkillEntry] {
    if let Some(v) = HERO_SKILL_VEC.get() {
        return v.as_slice();
    }
    ensure_hydrated();
    HERO_SKILL_VEC
        .get()
        .expect("HERO_SKILL_VEC hydrated")
        .as_slice()
}

pub fn validated_skill_ids_slice_with(ensure_hydrated: fn()) -> &'static [u32] {
    if let Some(v) = VALIDATED_SKILL_VEC.get() {
        return v.as_slice();
    }
    ensure_hydrated();
    VALIDATED_SKILL_VEC
        .get()
        .expect("VALIDATED_SKILL_VEC hydrated")
        .as_slice()
}
