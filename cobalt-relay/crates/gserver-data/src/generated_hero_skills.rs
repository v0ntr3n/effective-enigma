//! Compact runtime loader for authentic `hero.db` + `timeMachine_hero.db` skill entries
//! (`src/data/hero_skills.tsv` & `src/data/validated_skill_ids.txt`), replacing 1,803 lines
//! of generated Rust static arrays.

use std::sync::LazyLock;

use crate::hero_skills::HeroSkillEntry;

const HERO_SKILLS_TSV: &str = include_str!("data/hero_skills.tsv");
const VALIDATED_SKILL_IDS_TXT: &str = include_str!("data/validated_skill_ids.txt");

static HERO_SKILL_VEC: LazyLock<Vec<HeroSkillEntry>> = LazyLock::new(|| {
    let mut out = Vec::with_capacity(960);
    for line in HERO_SKILLS_TSV.lines() {
        if line.is_empty() {
            continue;
        }
        let p: Vec<&'static str> = line.split('\t').collect();
        if p.len() < 13 {
            continue;
        }
        let u = |i: usize| -> u32 { p[i].parse().unwrap_or(0) };
        let com = u(7);
        let angry = u(8);
        let aw_com = u(9);
        let aw_angry = u(10);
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
});

static VALIDATED_SKILL_VEC: LazyLock<Vec<u32>> = LazyLock::new(|| {
    VALIDATED_SKILL_IDS_TXT
        .lines()
        .filter_map(|s| s.trim().parse::<u32>().ok())
        .collect()
});

pub static HERO_SKILL_ENTRIES: LazyLock<&'static [HeroSkillEntry]> =
    LazyLock::new(|| HERO_SKILL_VEC.as_slice());

pub static VALIDATED_SKILL_IDS: LazyLock<&'static [u32]> =
    LazyLock::new(|| VALIDATED_SKILL_VEC.as_slice());
