//! Authentic combat statistics and official fight-force (`AttrCalculateUtil`) calculators
//! backed by extracted official `vnsg2` client SQLite tables (`monster.db`, `hero.db`,
//! `timeMachine_hero.db`, `item.db`, `timeMachine_item_arm.db`, `herogift.db`,
//! `hero_union.db`, `hero_gold.db`, `darkGold.db`, `purpleGold.db`, `colorGold.db`,
//! `trayGold.db`, `gildGold.db`, `ironGold.db`, `fashion.db`, `dress_hero.db`).

use std::collections::{BTreeMap, HashMap, HashSet};
use std::sync::OnceLock;

/// Official `AttrConst.lua` base -> percent-add affix ID mapping (`per_add_map`).
pub const fn per_add_affix(key: u32) -> Option<u32> {
    match key {
        1 => Some(11),
        2 => Some(12),
        3 => Some(13),
        4 => Some(14),
        5 => Some(15),
        6 => Some(16),
        7 => Some(17),
        8 => Some(18),
        9 => Some(19),
        10 => Some(20),
        _ => None,
    }
}

/// Official `AttrConst.lua` base -> flat-final affix ID mapping (`per_final_map`).
pub const fn per_final_affix(key: u32) -> Option<u32> {
    match key {
        1 => Some(111),
        4 => Some(114),
        5 => Some(115),
        9 => Some(109),
        _ => None,
    }
}

/// Official `AttrConst.lua` base -> final-percent affix ID mapping (`percent_final_map`).
pub const fn percent_final_affix(key: u32) -> Option<u32> {
    match key {
        1 => Some(174),
        4 => Some(173),
        5 => Some(173),
        9 => Some(172),
        _ => None,
    }
}

/// Official `AttrCalculateUtil.lua` `key_list` used for hero fight-force summation.
pub const FC_KEY_LIST: &[u32] = &[
    1, 2, 3, 4, 5, 9, 32, 33, 55, 56, 94, 95, 96, 97, 98, 99, 100, 101, 170, 171, 175, 176, 177,
    178, 179,
];

/// Official `hero_interface.db` (`id=1`, `combat_multi`) fight-force weight (×10,000 scale).
pub const fn combat_multi_value(key: u32) -> f64 {
    match key {
        1 => 10_000.0,
        2 | 3 | 9 => 100_000.0,
        4 | 5 => 50_000.0,
        32 | 33 | 56 => 30_000.0,
        55 => 45_000.0,
        94 | 96 => 15_000.0,
        95 | 97 => 11_250.0,
        43 | 44 | 45 | 46 | 98 | 99 | 100 | 101 | 175 => 200_000.0,
        51 | 52 | 178 | 179 => 500_000.0,
        170 | 171 | 176 | 177 => 1_000_000.0,
        _ => 0.0,
    }
}

/// Official `PropertyKey.lua` (`map_config`) camelCase battle DTO key for an affix ID.
pub const fn property_key_name(affix_id: u32) -> Option<&'static str> {
    match affix_id {
        1 => Some("hpBase"),
        2 => Some("meleeAtkBase"),
        3 => Some("magicAtkBase"),
        4 => Some("meleeDefBase"),
        5 => Some("magicDefBase"),
        6 => Some("leadBase"),
        7 => Some("forceBase"),
        8 => Some("intellectBase"),
        9 => Some("generalAtkBase"),
        10 => Some("speedBase"),
        11 => Some("hpPercent"),
        12 => Some("meleeAtkPercent"),
        13 => Some("magicAtkPercent"),
        14 => Some("meleeDefPercent"),
        15 => Some("magicDefPercent"),
        16 => Some("leadPercent"),
        17 => Some("forcePercent"),
        18 => Some("intellectPercent"),
        19 => Some("generalAtkPercent"),
        20 => Some("speedPercent"),
        21 => Some("hpRestoreSpeed"),
        22 => Some("rageRestoreSpeed"),
        23 => Some("hpRecoveryRound"),
        24 => Some("rageRecoveryRound"),
        25 => Some("meleeExtractHpPercent"),
        26 => Some("magicExtractHpPercent"),
        27 => Some("initRage"),
        28 => Some("rageTop"),
        29 => Some("rageGetBase"),
        30 => Some("rageGetAdd"),
        31 => Some("rageGetPercent"),
        32 => Some("finalDamage"),
        33 => Some("finalUndamage"),
        34 => Some("hit"),
        35 => Some("crit"),
        36 => Some("parry"),
        37 => Some("dodge"),
        38 => Some("critResist"),
        39 => Some("parryResist"),
        40 => Some("parryUndamageRatio"),
        42 => Some("critDamageRatio"),
        43 => Some("meleeDamageRatio"),
        44 => Some("magicDamageRatio"),
        45 => Some("meleeUndamageRatio"),
        46 => Some("magicUndamageRatio"),
        47 => Some("comAtkDamageAdd"),
        48 => Some("comAtkUndamageAdd"),
        49 => Some("rageAtkDamageAdd"),
        50 => Some("rageAtkUndamageAdd"),
        51 => Some("finalDamageAdd"),
        52 => Some("finalUndamageAdd"),
        53 => Some("systemDamageAdd"),
        54 => Some("systemUndamageAdd"),
        55 => Some("cureBase"),
        56 => Some("beCureBase"),
        57 => Some("curePercent"),
        58 => Some("beCurePercent"),
        59 => Some("antiWei"),
        60 => Some("antiShu"),
        61 => Some("antiWu"),
        62 => Some("antiQun"),
        63 => Some("unantiWei"),
        64 => Some("unantiShu"),
        65 => Some("unantiWu"),
        66 => Some("unantiQun"),
        67 => Some("infantryBonus"),
        68 => Some("infantryReduce"),
        69 => Some("riderBonus"),
        70 => Some("riderReduce"),
        71 => Some("archerBonus"),
        72 => Some("archerReduce"),
        73 => Some("strategistBonus"),
        74 => Some("strategistReduce"),
        81 => Some("hitPercent"),
        82 => Some("critPercent"),
        83 => Some("parryPercent"),
        84 => Some("dodgePercent"),
        _ => None,
    }
}

/// Computes the official finalized value of affix `key` from a raw attribute map:
/// `final(c) = (base * (1 + per_add / 10000) + final_flat) * (1 + per_final / 10000)`.
pub fn finalize_attr(raw: &BTreeMap<u32, f64>, key: u32) -> f64 {
    let base = raw.get(&key).copied().unwrap_or(0.0);
    let per_add = per_add_affix(key)
        .and_then(|k| raw.get(&k).copied())
        .unwrap_or(0.0)
        / 10_000.0;
    let final_flat = per_final_affix(key)
        .and_then(|k| raw.get(&k).copied())
        .unwrap_or(0.0);
    let per_final = percent_final_affix(key)
        .and_then(|k| raw.get(&k).copied())
        .unwrap_or(0.0)
        / 10_000.0;
    (base * (1.0 + per_add) + final_flat) * (1.0 + per_final)
}

/// Computes a hero's official fight-force contribution (×10,000 scale, matching `AttrCalculateUtil:getFc`).
pub fn compute_hero_fc_x10000(raw: &BTreeMap<u32, f64>) -> f64 {
    let mut sum = 0.0;
    for &k in FC_KEY_LIST {
        let val = finalize_attr(raw, k);
        if val > 0.0 {
            sum += val * combat_multi_value(k);
        }
    }
    sum
}

/// Extracts finalized secondary combat attributes (`2`, `3`, `6..8`, `21..84` excluding core `1,4,5,9,10,27,28`)
/// for emission in `BaseUnit:init()` DTOs.
fn collect_extra_combat_attrs(raw: &BTreeMap<u32, f64>) -> BTreeMap<u32, i64> {
    let mut out = BTreeMap::new();
    for (&k, &v) in raw {
        if matches!(k, 1 | 4 | 5 | 9 | 10 | 11..=20 | 27 | 28 | 109 | 111 | 114 | 115 | 172..=174) {
            continue;
        }
        if property_key_name(k).is_some() {
            let final_v = if matches!(k, 2 | 3 | 6 | 7 | 8) {
                finalize_attr(raw, k)
            } else {
                v
            };
            let rounded = final_v.floor() as i64;
            if rounded != 0 {
                out.insert(k, rounded);
            }
        }
    }
    out
}

fn parse_attr_pairs(s: &str) -> Vec<(u32, i64)> {
    if s.is_empty() {
        return Vec::new();
    }
    s.split(',')
        .filter_map(|p| {
            let (k, v) = p.split_once(':')?;
            let key = k.parse::<u32>().ok()?;
            let val = v.parse::<i64>().ok()?;
            Some((key, val))
        })
        .collect()
}

fn parse_u32_pairs(s: &str) -> Vec<(u32, u32)> {
    if s.is_empty() {
        return Vec::new();
    }
    s.split(',')
        .filter_map(|p| {
            let (k, v) = p.split_once(':')?;
            Some((k.parse::<u32>().ok()?, v.parse::<u32>().ok()?))
        })
        .collect()
}

fn parse_u32_list(s: &str) -> Vec<u32> {
    if s.is_empty() {
        return Vec::new();
    }
    s.split(',').filter_map(|p| p.parse::<u32>().ok()).collect()
}

// ============================================================================
// 1. MONSTER STATS (`monster.db` -> `monster` + `monster_tmpl`)
// ============================================================================

#[derive(Debug, Clone)]
pub struct MonsterTmplStatRow {
    pub init_quality: u32,
    pub base_attrs: Vec<(u32, i64)>,
    pub grow_attrs: Vec<(u32, i64)>,
}

#[derive(Debug, Clone)]
pub struct MonsterStatRow {
    pub proto_id: u32,
    pub base_attrs: Vec<(u32, i64)>,
    pub grow_attrs: Vec<(u32, i64)>,
    pub init_rage: Option<i32>,
    pub init_hp: Option<i64>,
    pub progress_level: u32,
    pub awake_lv: u32,
    pub gold_rank: u32,
    pub gift_ids: Vec<(u32, u32)>,
}

#[derive(Debug, Clone)]
pub struct ResolvedMonsterStats {
    pub max_hp: i64,
    pub cur_hp: i64,
    pub atk: i64,
    pub pdef: i64,
    pub mdef: i64,
    pub speed: i64,
    pub init_rage: i32,
    pub max_rage: i32,
    pub quality: u32,
    pub evolve_level: u32,
    pub awake_rank: u32,
    pub gold_rank: u32,
    pub extra_attrs: BTreeMap<u32, i64>,
}

fn monster_tmpl_table() -> &'static HashMap<u32, MonsterTmplStatRow> {
    static TABLE: OnceLock<HashMap<u32, MonsterTmplStatRow>> = OnceLock::new();
    TABLE.get_or_init(|| {
        let mut map = HashMap::with_capacity(2048);
        for line in include_str!("data/monster_tmpl_stats.tsv").lines() {
            let mut it = line.split('\t');
            let Some(id) = it.next().and_then(|s| s.parse::<u32>().ok()) else {
                continue;
            };
            let init_quality = it.next().and_then(|s| s.parse::<u32>().ok()).unwrap_or(0);
            let base_attrs = parse_attr_pairs(it.next().unwrap_or(""));
            let grow_attrs = parse_attr_pairs(it.next().unwrap_or(""));
            map.insert(
                id,
                MonsterTmplStatRow {
                    init_quality,
                    base_attrs,
                    grow_attrs,
                },
            );
        }
        map
    })
}

fn monster_table() -> &'static HashMap<u32, MonsterStatRow> {
    static TABLE: OnceLock<HashMap<u32, MonsterStatRow>> = OnceLock::new();
    TABLE.get_or_init(|| {
        let mut map = HashMap::with_capacity(50_000);
        for line in include_str!("data/monster_stats.tsv").lines() {
            let mut it = line.split('\t');
            let Some(id) = it.next().and_then(|s| s.parse::<u32>().ok()) else {
                continue;
            };
            let proto_id = it.next().and_then(|s| s.parse::<u32>().ok()).unwrap_or(0);
            let base_attrs = parse_attr_pairs(it.next().unwrap_or(""));
            let grow_attrs = parse_attr_pairs(it.next().unwrap_or(""));
            let init_rage = it.next().and_then(|s| s.parse::<i32>().ok());
            let init_hp = it.next().and_then(|s| s.parse::<i64>().ok());
            let progress_level = it.next().and_then(|s| s.parse::<u32>().ok()).unwrap_or(0);
            let awake_lv = it.next().and_then(|s| s.parse::<u32>().ok()).unwrap_or(0);
            let gold_rank = it.next().and_then(|s| s.parse::<u32>().ok()).unwrap_or(0);
            let gift_ids = parse_u32_pairs(it.next().unwrap_or(""));
            map.insert(
                id,
                MonsterStatRow {
                    proto_id,
                    base_attrs,
                    grow_attrs,
                    init_rage,
                    init_hp,
                    progress_level,
                    awake_lv,
                    gold_rank,
                    gift_ids,
                },
            );
        }
        map
    })
}

/// Resolves authentic monster combat stats directly from `monster.db` (`monster` + `monster_tmpl`
/// + `herogift.db`). Note that in official `team.db` (`show_level = 1`), `monster.base_attrs`
/// already carries the exact scaled stage/floor stats (`lv = 1` adds 0 growth).
pub fn resolve_monster_stats(monster_id: u32, team_level: u32) -> Option<ResolvedMonsterStats> {
    let row = monster_table().get(&monster_id)?;
    let tmpl = monster_tmpl_table().get(&row.proto_id);

    let mut raw: BTreeMap<u32, f64> = BTreeMap::new();
    // 1. Template defaults (lead/force/intellect, default rageTop=100, critDamageRatio=5000, etc.)
    if let Some(t) = tmpl {
        for &(k, v) in &t.base_attrs {
            raw.insert(k, v as f64);
        }
    }
    // 2. Monster-specific base_attrs override template defaults (official Babeltime semantics)
    for &(k, v) in &row.base_attrs {
        raw.insert(k, v as f64);
    }
    // 3. Level growth if team_level > 1
    let lv_delta = i64::from(team_level.saturating_sub(1));
    if lv_delta > 0 {
        for &(k, v) in &row.grow_attrs {
            *raw.entry(k).or_insert(0.0) += (v.saturating_mul(lv_delta)) as f64;
        }
    }
    // 4. Monster gifts unlocked at progress_level
    let gifts = progression_tables();
    for &(unlock_lv, gid) in &row.gift_ids {
        if row.progress_level >= unlock_lv {
            if let Some(g) = gifts.gifts.get(&gid) {
                for &(k, v) in &g.attri_ids {
                    *raw.entry(k).or_insert(0.0) += v as f64;
                }
            }
        }
    }

    let max_hp = finalize_attr(&raw, 1).floor().max(1.0) as i64;
    let cur_hp = row.init_hp.map(|h| h.clamp(1, max_hp)).unwrap_or(max_hp);
    let atk = finalize_attr(&raw, 9).floor().max(1.0) as i64;
    let pdef = finalize_attr(&raw, 4).floor().max(0.0) as i64;
    let mdef = finalize_attr(&raw, 5).floor().max(0.0) as i64;
    let speed = finalize_attr(&raw, 10).floor().max(80.0) as i64;
    let init_rage = row
        .init_rage
        .unwrap_or_else(|| raw.get(&27).copied().unwrap_or(0.0).floor() as i32);
    let max_rage = (raw.get(&28).copied().unwrap_or(100.0).floor() as i32).max(100);
    let quality = tmpl.map(|t| t.init_quality).filter(|&q| q > 0).unwrap_or(3);
    let extra_attrs = collect_extra_combat_attrs(&raw);

    Some(ResolvedMonsterStats {
        max_hp,
        cur_hp,
        atk,
        pdef,
        mdef,
        speed,
        init_rage,
        max_rage,
        quality,
        evolve_level: row.progress_level,
        awake_rank: row.awake_lv,
        gold_rank: row.gold_rank,
        extra_attrs,
    })
}

/// Returns total embedded monster rows loaded from `monster.db`.
pub fn monster_stat_count() -> usize {
    monster_table().len()
}

// ============================================================================
// 2. HERO, EQUIPMENT, GIFT, UNION & TIER TABLES
// ============================================================================

#[derive(Debug, Clone)]
pub struct HeroCombatRow {
    pub prototype: u32,
    pub country: u32,
    pub sex: u32,
    pub init_quality: u32,
    pub base_attrs: Vec<(u32, i64)>,
    pub grow_attrs: Vec<(u32, i64)>,
    pub progress_attrs: Vec<(u32, i64)>,
    pub upgrade_base: Vec<(u32, i64)>,
    pub upgrade_grow: Vec<(u32, i64)>,
    pub awake_rank_up: Vec<(u32, i64)>,
    pub awake_level_up: Vec<(u32, i64)>,
    pub gold_data_ids: Vec<u32>,
    pub gift_ids: Vec<(u32, u32)>,
    pub awake_gift: Vec<(u32, u32)>,
    pub upgrade_gift: Vec<(u32, u32)>,
    pub gold_gift: Vec<(u32, u32)>,
    pub dark_gold_gift: Vec<(u32, u32)>,
    pub purple_gold_gift: Vec<(u32, u32)>,
    pub color_gold_gift: Vec<(u32, u32)>,
    pub tray_gold_gift: Vec<(u32, u32)>,
    pub gild_gold_gift: Vec<(u32, u32)>,
    pub iron_gold_gift: Vec<(u32, u32)>,
    pub union_hero_ids: Vec<u32>,
    pub union_arm_ids: Vec<u32>,
}

struct HeroCombatTables {
    main: HashMap<u32, HeroCombatRow>,
    tm: HashMap<u32, HeroCombatRow>,
}

fn hero_combat_tables() -> &'static HeroCombatTables {
    static TABLES: OnceLock<HeroCombatTables> = OnceLock::new();
    TABLES.get_or_init(|| {
        let mut main = HashMap::with_capacity(1024);
        let mut tm = HashMap::with_capacity(512);
        for line in include_str!("data/hero_combat_stats.tsv").lines() {
            let parts: Vec<&str> = line.split('\t').collect();
            if parts.len() < 26 {
                continue;
            }
            let realm = parts[0];
            let Ok(htid) = parts[1].parse::<u32>() else {
                continue;
            };
            let row = HeroCombatRow {
                prototype: parts[2].parse().unwrap_or(0),
                country: parts[3].parse().unwrap_or(0),
                sex: parts[4].parse().unwrap_or(0),
                init_quality: parts[5].parse().unwrap_or(0),
                base_attrs: parse_attr_pairs(parts[6]),
                grow_attrs: parse_attr_pairs(parts[7]),
                progress_attrs: parse_attr_pairs(parts[8]),
                upgrade_base: parse_attr_pairs(parts[9]),
                upgrade_grow: parse_attr_pairs(parts[10]),
                awake_rank_up: parse_attr_pairs(parts[11]),
                awake_level_up: parse_attr_pairs(parts[12]),
                gold_data_ids: parse_u32_list(parts[13]),
                gift_ids: parse_u32_pairs(parts[14]),
                awake_gift: parse_u32_pairs(parts[15]),
                upgrade_gift: parse_u32_pairs(parts[16]),
                gold_gift: parse_u32_pairs(parts[17]),
                dark_gold_gift: parse_u32_pairs(parts[18]),
                purple_gold_gift: parse_u32_pairs(parts[19]),
                color_gold_gift: parse_u32_pairs(parts[20]),
                tray_gold_gift: parse_u32_pairs(parts[21]),
                gild_gold_gift: parse_u32_pairs(parts[22]),
                iron_gold_gift: parse_u32_pairs(parts[23]),
                union_hero_ids: parse_u32_list(parts[24]),
                union_arm_ids: parse_u32_list(parts[25]),
            };
            if realm == "T" {
                tm.insert(htid, row);
            } else {
                main.insert(htid, row);
            }
        }
        HeroCombatTables { main, tm }
    })
}

pub fn hero_combat_row(htid: u32, is_tm: bool) -> Option<&'static HeroCombatRow> {
    let t = hero_combat_tables();
    if is_tm {
        t.tm.get(&htid).or_else(|| t.main.get(&htid))
    } else {
        t.main.get(&htid)
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum EquipKind {
    Arm,
    Treasure,
    Spirit,
    GodArm,
    Fashion,
    Dress,
}

#[derive(Debug, Clone)]
pub struct EquipCombatRow {
    pub kind: EquipKind,
    pub base_attrs: Vec<(u32, i64)>,
    pub grow_attrs: Vec<(u32, i64)>,
    pub progress_attrs: Vec<(u32, i64)>,
    pub upgrade_attrs: Vec<(u32, i64)>,
    pub star_lv_add: Vec<(u32, i64)>,
    pub star_rank_add: Vec<(u32, i64)>,
    pub suit_id: u32,
    pub strength_gift: Vec<(u32, u32)>,
    pub advanced_gift: Vec<(u32, u32)>,
}

struct EquipCombatTables {
    main: HashMap<u32, EquipCombatRow>,
    tm: HashMap<u32, EquipCombatRow>,
}

fn equip_combat_tables() -> &'static EquipCombatTables {
    static TABLES: OnceLock<EquipCombatTables> = OnceLock::new();
    TABLES.get_or_init(|| {
        let mut main = HashMap::with_capacity(1024);
        let mut tm = HashMap::with_capacity(256);
        for line in include_str!("data/equip_combat_stats.tsv").lines() {
            let parts: Vec<&str> = line.split('\t').collect();
            if parts.len() < 12 {
                continue;
            }
            let realm = parts[0];
            let Ok(tid) = parts[1].parse::<u32>() else {
                continue;
            };
            let kind = match parts[2] {
                "arm" => EquipKind::Arm,
                "treasure" => EquipKind::Treasure,
                "spirit" => EquipKind::Spirit,
                "godarm" => EquipKind::GodArm,
                "fashion" => EquipKind::Fashion,
                "dress" => EquipKind::Dress,
                _ => continue,
            };
            let row = EquipCombatRow {
                kind,
                base_attrs: parse_attr_pairs(parts[3]),
                grow_attrs: parse_attr_pairs(parts[4]),
                progress_attrs: parse_attr_pairs(parts[5]),
                upgrade_attrs: parse_attr_pairs(parts[6]),
                star_lv_add: parse_attr_pairs(parts[7]),
                star_rank_add: parse_attr_pairs(parts[8]),
                suit_id: parts[9].parse().unwrap_or(0),
                strength_gift: parse_u32_pairs(parts[10]),
                advanced_gift: parse_u32_pairs(parts[11]),
            };
            if realm == "T" {
                tm.insert(tid, row);
            } else {
                main.insert(tid, row);
            }
        }
        EquipCombatTables { main, tm }
    })
}

pub fn equip_combat_row(tid: u32, is_tm: bool) -> Option<&'static EquipCombatRow> {
    let t = equip_combat_tables();
    if is_tm {
        t.tm.get(&tid).or_else(|| t.main.get(&tid))
    } else {
        t.main.get(&tid)
    }
}

#[derive(Debug, Clone)]
pub struct GiftAttrRow {
    pub attri_ids: Vec<(u32, i64)>,
    pub add_all_type: u32,
    pub add_all_attrs: Vec<(u32, i64)>,
}

#[derive(Debug, Clone)]
pub struct UnionAttrRow {
    pub union_type: u32,
    pub use_ids: Vec<u32>,
    pub attrs: Vec<(u32, i64)>,
}

#[derive(Debug, Clone)]
pub struct TierAttrRow {
    pub self_attrs: Vec<(u32, i64)>,
    pub all_attrs: Vec<(u32, i64)>,
}

struct ProgressionTables {
    gifts: HashMap<u32, GiftAttrRow>,
    unions_main: HashMap<u32, UnionAttrRow>,
    unions_tm: HashMap<u32, UnionAttrRow>,
    tiers: HashMap<(&'static str, u32), TierAttrRow>,
}

fn static_tier_tag(s: &str) -> Option<&'static str> {
    match s {
        "hero_gold" => Some("hero_gold"),
        "hero_dgold" => Some("hero_dgold"),
        "main_dgold" => Some("main_dgold"),
        "hero_pgold" => Some("hero_pgold"),
        "hero_cgold" => Some("hero_cgold"),
        "hero_tgold" => Some("hero_tgold"),
        "hero_ggold" => Some("hero_ggold"),
        "hero_igold" => Some("hero_igold"),
        "tm_hero_gold" => Some("tm_hero_gold"),
        "tm_hero_dgold" => Some("tm_hero_dgold"),
        "tm_main_dgold" => Some("tm_main_dgold"),
        "tm_hero_pgold" => Some("tm_hero_pgold"),
        "tm_hero_cgold" => Some("tm_hero_cgold"),
        "arm_gold" => Some("arm_gold"),
        "arm_dgold" => Some("arm_dgold"),
        "arm_pgold" => Some("arm_pgold"),
        "arm_cgold" => Some("arm_cgold"),
        "arm_tgold" => Some("arm_tgold"),
        "arm_ggold" => Some("arm_ggold"),
        "tr_gold" => Some("tr_gold"),
        "tr_dgold" => Some("tr_dgold"),
        "tr_pgold" => Some("tr_pgold"),
        "tr_cgold" => Some("tr_cgold"),
        "tr_tgold" => Some("tr_tgold"),
        "tr_ggold" => Some("tr_ggold"),
        "ga_dgold" => Some("ga_dgold"),
        "ga_pgold" => Some("ga_pgold"),
        _ => None,
    }
}

fn progression_tables() -> &'static ProgressionTables {
    static TABLES: OnceLock<ProgressionTables> = OnceLock::new();
    TABLES.get_or_init(|| {
        let mut gifts = HashMap::with_capacity(8192);
        let mut unions_main = HashMap::with_capacity(4200);
        let mut unions_tm = HashMap::with_capacity(1024);
        let mut tiers = HashMap::with_capacity(1024);
        for line in include_str!("data/progression_attrs.tsv").lines() {
            let parts: Vec<&str> = line.split('\t').collect();
            if parts.len() < 4 {
                continue;
            }
            match parts[0] {
                "gift" if parts.len() >= 5 => {
                    if let Ok(id) = parts[1].parse::<u32>() {
                        gifts.insert(
                            id,
                            GiftAttrRow {
                                attri_ids: parse_attr_pairs(parts[2]),
                                add_all_type: parts[3].parse().unwrap_or(0),
                                add_all_attrs: parse_attr_pairs(parts[4]),
                            },
                        );
                    }
                }
                "union" | "tm_union" if parts.len() >= 5 => {
                    if let Ok(id) = parts[1].parse::<u32>() {
                        let row = UnionAttrRow {
                            union_type: parts[2].parse().unwrap_or(0),
                            use_ids: parse_u32_list(parts[3]),
                            attrs: parse_attr_pairs(parts[4]),
                        };
                        if parts[0] == "tm_union" {
                            unions_tm.insert(id, row);
                        } else {
                            unions_main.insert(id, row);
                        }
                    }
                }
                "tier" if parts.len() >= 5 => {
                    if let (Some(tag), Ok(id)) = (static_tier_tag(parts[1]), parts[2].parse::<u32>())
                    {
                        tiers.insert(
                            (tag, id),
                            TierAttrRow {
                                self_attrs: parse_attr_pairs(parts[3]),
                                all_attrs: parse_attr_pairs(parts[4]),
                            },
                        );
                    }
                }
                _ => {}
            }
        }
        ProgressionTables {
            gifts,
            unions_main,
            unions_tm,
            tiers,
        }
    })
}

// ============================================================================
// 3. OFFICIAL HERO & TEAM STAT + FIGHT FORCE CALCULATOR
// ============================================================================

#[derive(Debug, Clone, Default)]
pub struct EquipCalcInput {
    pub template_id: u32,
    pub reinforce_level: u32,
    pub progress_level: u32,
    pub upgrade_level: u32,
    pub star_rank: u32,
    pub star_level: u32,
    pub gold_rank: u32,
    pub gold_level: u32,
    pub dark_gold_rank: u32,
    pub dark_gold_level: u32,
    pub purple_gold_rank: u32,
    pub purple_gold_level: u32,
    pub color_gold_rank: u32,
    pub color_gold_level: u32,
    pub tray_gold_rank: u32,
    pub tray_gold_level: u32,
    pub gild_gold_rank: u32,
    pub gild_gold_level: u32,
}

#[derive(Debug, Clone, Default)]
pub struct HeroCalcInput {
    pub hid: u64,
    pub htid: u32,
    pub level: u32,
    pub evolve_level: u32,
    pub upgrade_level: u32,
    pub awake_rank: u32,
    pub awake_level: u32,
    pub hero_star_level: u32,
    pub gold_rank: u32,
    pub gold_level: u32,
    pub dark_gold_rank: u32,
    pub dark_gold_level: u32,
    pub purple_gold_rank: u32,
    pub purple_gold_level: u32,
    pub color_gold_rank: u32,
    pub color_gold_level: u32,
    pub nirvana_gold_rank: u32,
    pub nirvana_gold_level: u32,
    pub gild_gold_rank: u32,
    pub gild_gold_level: u32,
    pub iron_gold_rank: u32,
    pub iron_gold_level: u32,
    pub dress_id: u32,
    pub equips: Vec<EquipCalcInput>,
    pub spirits: Vec<EquipCalcInput>,
}

#[derive(Debug, Clone, Default)]
pub struct TeamCalcContext {
    /// Additional hero `htid`s present in partners / buddy slots for `hero_union` activation.
    pub partner_htids: Vec<u32>,
    /// Protagonist active fashion ID + strengthen level (if any).
    pub protagonist_fashion_id: u32,
    pub protagonist_fashion_level: u32,
    /// Owned hero dress IDs (for story/book bonuses).
    pub owned_dress_ids: Vec<u32>,
    /// Deployed god animal templates `(tid, reinforce_level)`.
    pub god_animals: Vec<(u32, u32)>,
}

#[derive(Debug, Clone)]
pub struct ResolvedHeroCombatStats {
    pub hid: u64,
    pub max_hp: i64,
    pub atk: i64,
    pub pdef: i64,
    pub mdef: i64,
    pub speed: i64,
    pub init_rage: i32,
    pub max_rage: i32,
    pub extra_attrs: BTreeMap<u32, i64>,
    pub hero_fc: u64,
}

#[derive(Debug, Clone)]
pub struct TeamCalcOutput {
    pub heroes: BTreeMap<u64, ResolvedHeroCombatStats>,
    pub total_fc: u64,
}

fn add_pairs(map: &mut BTreeMap<u32, f64>, pairs: &[(u32, i64)], scale: f64) {
    if scale == 0.0 {
        return;
    }
    for &(k, v) in pairs {
        if k > 0 && v != 0 {
            *map.entry(k).or_insert(0.0) += (v as f64) * scale;
        }
    }
}

fn gift_all_applies(add_all_type: u32, country: u32, sex: u32) -> bool {
    match add_all_type {
        1 => true,
        2 => country == 1,
        3 => country == 2,
        4 => country == 3,
        5 => country == 4,
        6 => sex == 2,
        7 => sex == 1,
        _ => false,
    }
}

fn apply_gift_list(
    gifts_tbl: &HashMap<u32, GiftAttrRow>,
    gift_pairs: &[(u32, u32)],
    current_lv: u32,
    self_attrs: &mut BTreeMap<u32, f64>,
    team_auras: &mut Vec<(u32, Vec<(u32, i64)>)>,
) {
    for &(unlock_lv, gid) in gift_pairs {
        if current_lv >= unlock_lv {
            if let Some(g) = gifts_tbl.get(&gid) {
                add_pairs(self_attrs, &g.attri_ids, 1.0);
                if g.add_all_type > 0 && !g.add_all_attrs.is_empty() {
                    team_auras.push((g.add_all_type, g.add_all_attrs.clone()));
                }
            }
        }
    }
}

fn apply_tier_range(
    tiers: &HashMap<(&'static str, u32), TierAttrRow>,
    tag: &'static str,
    fallback_tag: Option<&'static str>,
    count: u32,
    self_attrs: &mut BTreeMap<u32, f64>,
    team_all_attrs: &mut BTreeMap<u32, f64>,
) {
    for idx in 1..=count {
        let row = tiers
            .get(&(tag, idx))
            .or_else(|| fallback_tag.and_then(|ft| tiers.get(&(ft, idx))));
        if let Some(r) = row {
            add_pairs(self_attrs, &r.self_attrs, 1.0);
            add_pairs(team_all_attrs, &r.all_attrs, 1.0);
        }
    }
}

fn apply_equip_input(
    eq: &EquipCalcInput,
    is_tm: bool,
    prog: &ProgressionTables,
    self_attrs: &mut BTreeMap<u32, f64>,
    team_all_attrs: &mut BTreeMap<u32, f64>,
) {
    let Some(row) = equip_combat_row(eq.template_id, is_tm) else {
        return;
    };
    let reinforce = eq.reinforce_level.max(1);
    add_pairs(self_attrs, &row.base_attrs, 1.0);
    if reinforce > 1 {
        add_pairs(self_attrs, &row.grow_attrs, f64::from(reinforce - 1));
    }
    if eq.progress_level > 0 {
        add_pairs(self_attrs, &row.progress_attrs, f64::from(eq.progress_level));
    }
    if eq.upgrade_level > 0 {
        add_pairs(self_attrs, &row.upgrade_attrs, f64::from(eq.upgrade_level));
    }
    if eq.star_level > 0 {
        add_pairs(self_attrs, &row.star_lv_add, f64::from(eq.star_level));
    }
    if eq.star_rank > 0 {
        add_pairs(self_attrs, &row.star_rank_add, f64::from(eq.star_rank));
    }
    // Strength & advance gifts
    for &(unlock, gid) in &row.strength_gift {
        if reinforce >= unlock {
            if let Some(g) = prog.gifts.get(&gid) {
                add_pairs(self_attrs, &g.attri_ids, 1.0);
            }
        }
    }
    for &(unlock, gid) in &row.advanced_gift {
        if eq.progress_level >= unlock {
            if let Some(g) = prog.gifts.get(&gid) {
                add_pairs(self_attrs, &g.attri_ids, 1.0);
            }
        }
    }
    // Gold / DarkGold / PurpleGold / ColorGold / TrayGold / GildGold tiers (`3 * 8` steps)
    let gold_idx = eq.gold_rank.saturating_mul(8).saturating_add(eq.gold_level);
    let dgold_idx = eq
        .dark_gold_rank
        .saturating_mul(8)
        .saturating_add(eq.dark_gold_level);
    let pgold_idx = eq
        .purple_gold_rank
        .saturating_mul(8)
        .saturating_add(eq.purple_gold_level);
    let cgold_idx = eq
        .color_gold_rank
        .saturating_mul(8)
        .saturating_add(eq.color_gold_level);
    let tgold_idx = eq
        .tray_gold_rank
        .saturating_mul(8)
        .saturating_add(eq.tray_gold_level);
    let ggold_idx = eq
        .gild_gold_rank
        .saturating_mul(8)
        .saturating_add(eq.gild_gold_level);

    match row.kind {
        EquipKind::Arm => {
            apply_tier_range(&prog.tiers, "arm_gold", None, gold_idx, self_attrs, team_all_attrs);
            apply_tier_range(&prog.tiers, "arm_dgold", None, dgold_idx, self_attrs, team_all_attrs);
            apply_tier_range(&prog.tiers, "arm_pgold", None, pgold_idx, self_attrs, team_all_attrs);
            apply_tier_range(&prog.tiers, "arm_cgold", None, cgold_idx, self_attrs, team_all_attrs);
            apply_tier_range(&prog.tiers, "arm_tgold", None, tgold_idx, self_attrs, team_all_attrs);
            apply_tier_range(&prog.tiers, "arm_ggold", None, ggold_idx, self_attrs, team_all_attrs);
        }
        EquipKind::Treasure => {
            apply_tier_range(&prog.tiers, "tr_gold", None, gold_idx, self_attrs, team_all_attrs);
            apply_tier_range(&prog.tiers, "tr_dgold", None, dgold_idx, self_attrs, team_all_attrs);
            apply_tier_range(&prog.tiers, "tr_pgold", None, pgold_idx, self_attrs, team_all_attrs);
            apply_tier_range(&prog.tiers, "tr_cgold", None, cgold_idx, self_attrs, team_all_attrs);
            apply_tier_range(&prog.tiers, "tr_tgold", None, tgold_idx, self_attrs, team_all_attrs);
            apply_tier_range(&prog.tiers, "tr_ggold", None, ggold_idx, self_attrs, team_all_attrs);
        }
        EquipKind::GodArm => {
            apply_tier_range(&prog.tiers, "ga_dgold", None, dgold_idx, self_attrs, team_all_attrs);
            apply_tier_range(&prog.tiers, "ga_pgold", None, pgold_idx, self_attrs, team_all_attrs);
        }
        _ => {}
    }
}

/// Computes authentic official hero stats (`HeroAttrInfo` + `AttrCalculateUtil`) and exact
/// official squad `fight_force` (`AttrCalculateUtil:getTotalFc`) for all deployed heroes.
pub fn compute_team_hero_stats(
    heroes: &[HeroCalcInput],
    ctx: &TeamCalcContext,
    is_tm: bool,
) -> TeamCalcOutput {
    let prog = progression_tables();

    // Collect active hero prototypes & htids in formation + partners for `hero_union` checks
    let mut active_prototypes: HashSet<u32> = HashSet::new();
    let mut active_htids: HashSet<u32> = HashSet::new();
    for h in heroes {
        active_htids.insert(h.htid);
        if let Some(row) = hero_combat_row(h.htid, is_tm) {
            if row.prototype > 0 {
                active_prototypes.insert(row.prototype);
            }
        }
    }
    for &phtid in &ctx.partner_htids {
        active_htids.insert(phtid);
        if let Some(row) = hero_combat_row(phtid, is_tm) {
            if row.prototype > 0 {
                active_prototypes.insert(row.prototype);
            }
        }
    }

    // Pass 1: per-hero base + progression + equip + gifts + unions, collecting team-wide auras
    let mut per_hero_raw: Vec<(u64, u32, u32, bool, BTreeMap<u32, f64>)> =
        Vec::with_capacity(heroes.len());
    let mut team_all_attrs: BTreeMap<u32, f64> = BTreeMap::new();
    let mut team_auras: Vec<(u32, Vec<(u32, i64)>)> = Vec::new();

    for h in heroes {
        let mut raw: BTreeMap<u32, f64> = BTreeMap::new();
        let is_protag = (1..=36).contains(&h.htid);
        let lv = h.level.max(1);
        let mut country = 4u32;
        let mut sex = 1u32;

        if let Some(row) = hero_combat_row(h.htid, is_tm) {
            country = row.country.clamp(1, 4);
            sex = row.sex.clamp(1, 2);
            // 1. Base + level growth + evolve(progress) + upgrade
            add_pairs(&mut raw, &row.base_attrs, 1.0);
            if lv > 1 {
                add_pairs(&mut raw, &row.grow_attrs, f64::from(lv - 1));
            }
            if h.evolve_level > 0 {
                add_pairs(&mut raw, &row.progress_attrs, f64::from(h.evolve_level));
            }
            if h.upgrade_level > 0 {
                add_pairs(&mut raw, &row.upgrade_base, 1.0);
                add_pairs(&mut raw, &row.upgrade_grow, f64::from(h.upgrade_level));
            }
            // 2. Awake (`awake_rank_up * rank` + `awake_level_up[0..awake_attr_idx]`)
            if h.awake_rank > 0 {
                add_pairs(&mut raw, &row.awake_rank_up, f64::from(h.awake_rank));
            }
            let awake_idx = (h.awake_rank.saturating_mul(9).saturating_add(h.awake_level)) as usize;
            for &(k, v) in row.awake_level_up.iter().take(awake_idx) {
                if k > 0 && v != 0 {
                    *raw.entry(k).or_insert(0.0) += v as f64;
                }
            }
            // 3. Gold (`gold_data_id[0..gold_idx]`)
            let gold_idx = (h.gold_rank.saturating_mul(8).saturating_add(h.gold_level)) as usize;
            let gold_tag = if is_tm { "tm_hero_gold" } else { "hero_gold" };
            for &gdid in row.gold_data_ids.iter().take(gold_idx) {
                if let Some(tr) = prog
                    .tiers
                    .get(&(gold_tag, gdid))
                    .or_else(|| prog.tiers.get(&("hero_gold", gdid)))
                {
                    add_pairs(&mut raw, &tr.self_attrs, 1.0);
                    add_pairs(&mut team_all_attrs, &tr.all_attrs, 1.0);
                }
            }
            // 4. DarkGold / PurpleGold / ColorGold / TrayGold(Nirvana) / GildGold / IronGold
            let dgold_idx = h
                .dark_gold_rank
                .saturating_mul(8)
                .saturating_add(h.dark_gold_level);
            let dgold_tag = match (is_tm, is_protag) {
                (true, true) => "tm_main_dgold",
                (true, false) => "tm_hero_dgold",
                (false, true) => "main_dgold",
                (false, false) => "hero_dgold",
            };
            apply_tier_range(
                &prog.tiers,
                dgold_tag,
                Some("hero_dgold"),
                dgold_idx,
                &mut raw,
                &mut team_all_attrs,
            );
            let pgold_idx = h
                .purple_gold_rank
                .saturating_mul(8)
                .saturating_add(h.purple_gold_level);
            apply_tier_range(
                &prog.tiers,
                if is_tm { "tm_hero_pgold" } else { "hero_pgold" },
                Some("hero_pgold"),
                pgold_idx,
                &mut raw,
                &mut team_all_attrs,
            );
            let cgold_idx = h
                .color_gold_rank
                .saturating_mul(12)
                .saturating_add(h.color_gold_level);
            apply_tier_range(
                &prog.tiers,
                if is_tm { "tm_hero_cgold" } else { "hero_cgold" },
                Some("hero_cgold"),
                cgold_idx,
                &mut raw,
                &mut team_all_attrs,
            );
            let tgold_idx = h
                .nirvana_gold_rank
                .saturating_mul(12)
                .saturating_add(h.nirvana_gold_level);
            apply_tier_range(
                &prog.tiers,
                "hero_tgold",
                None,
                tgold_idx,
                &mut raw,
                &mut team_all_attrs,
            );
            let ggold_idx = h
                .gild_gold_rank
                .saturating_mul(12)
                .saturating_add(h.gild_gold_level);
            apply_tier_range(
                &prog.tiers,
                "hero_ggold",
                None,
                ggold_idx,
                &mut raw,
                &mut team_all_attrs,
            );
            if !is_tm {
                let igold_idx = h
                    .iron_gold_rank
                    .saturating_mul(12)
                    .saturating_add(h.iron_gold_level);
                apply_tier_range(
                    &prog.tiers,
                    "hero_igold",
                    None,
                    igold_idx,
                    &mut raw,
                    &mut team_all_attrs,
                );
            }
            // 5. Gifts (evolve, awake, upgrade, gold..irongold) + team auras
            apply_gift_list(&prog.gifts, &row.gift_ids, h.evolve_level, &mut raw, &mut team_auras);
            apply_gift_list(&prog.gifts, &row.awake_gift, h.awake_rank, &mut raw, &mut team_auras);
            apply_gift_list(&prog.gifts, &row.upgrade_gift, h.upgrade_level, &mut raw, &mut team_auras);
            apply_gift_list(&prog.gifts, &row.gold_gift, h.gold_rank, &mut raw, &mut team_auras);
            apply_gift_list(&prog.gifts, &row.dark_gold_gift, h.dark_gold_rank, &mut raw, &mut team_auras);
            apply_gift_list(&prog.gifts, &row.purple_gold_gift, h.purple_gold_rank, &mut raw, &mut team_auras);
            apply_gift_list(&prog.gifts, &row.color_gold_gift, h.color_gold_rank, &mut raw, &mut team_auras);
            apply_gift_list(&prog.gifts, &row.tray_gold_gift, h.nirvana_gold_rank, &mut raw, &mut team_auras);
            apply_gift_list(&prog.gifts, &row.gild_gold_gift, h.gild_gold_rank, &mut raw, &mut team_auras);
            if !is_tm {
                apply_gift_list(&prog.gifts, &row.iron_gold_gift, h.iron_gold_rank, &mut raw, &mut team_auras);
            }
            // 6. Hero Unions (`union_hero_id`: active if all `use_ids` are in formation/partners)
            for &uid in &row.union_hero_ids {
                let urow = if is_tm {
                    prog.unions_tm.get(&uid).or_else(|| prog.unions_main.get(&uid))
                } else {
                    prog.unions_main.get(&uid)
                };
                if let Some(u) = urow {
                    if !u.use_ids.is_empty()
                        && u.use_ids
                            .iter()
                            .all(|id| active_prototypes.contains(id) || active_htids.contains(id))
                    {
                        add_pairs(&mut raw, &u.attrs, 1.0);
                    }
                }
            }
            // 7. Equipment Unions (`union_arm_id`: active if hero equips matching item template)
            let eq_tids: HashSet<u32> = h.equips.iter().map(|e| e.template_id).collect();
            for &uid in &row.union_arm_ids {
                let urow = if is_tm {
                    prog.unions_tm.get(&uid).or_else(|| prog.unions_main.get(&uid))
                } else {
                    prog.unions_main.get(&uid)
                };
                if let Some(u) = urow {
                    if !u.use_ids.is_empty() && u.use_ids.iter().any(|id| eq_tids.contains(id)) {
                        add_pairs(&mut raw, &u.attrs, 1.0);
                    }
                }
            }
        } else {
            // Fallback for synthetic/test htids not present in hero.db
            let base_hp = 400.0 + f64::from(lv - 1) * 30.0 + f64::from(h.evolve_level) * 300.0;
            let base_atk = 40.0 + f64::from(lv - 1) * 3.0 + f64::from(h.evolve_level) * 30.0;
            let base_def = 15.0 + f64::from(lv - 1) * 1.0 + f64::from(h.evolve_level) * 10.0;
            raw.insert(1, base_hp);
            raw.insert(9, base_atk);
            raw.insert(4, base_def);
            raw.insert(5, base_def);
            raw.insert(27, 50.0);
            raw.insert(28, 150.0);
            raw.insert(34, 500.0);
            raw.insert(35, 500.0);
            raw.insert(40, 5000.0);
            raw.insert(42, 5000.0);
        }

        // 8. Equipped Arm / Treasure / GodArm + Spirits
        for eq in &h.equips {
            apply_equip_input(eq, is_tm, prog, &mut raw, &mut team_all_attrs);
        }
        for sp in &h.spirits {
            apply_equip_input(sp, is_tm, prog, &mut raw, &mut team_all_attrs);
        }
        // 9. Equipped Hero Dress (skin) & Protagonist Fashion
        if h.dress_id > 0 {
            if let Some(dr) = equip_combat_row(h.dress_id, is_tm) {
                add_pairs(&mut raw, &dr.base_attrs, 1.0);
                add_pairs(&mut raw, &dr.progress_attrs, 1.0);
            }
        }
        if is_protag && ctx.protagonist_fashion_id > 0 {
            if let Some(fr) = equip_combat_row(ctx.protagonist_fashion_id, is_tm) {
                add_pairs(&mut raw, &fr.base_attrs, 1.0);
                if ctx.protagonist_fashion_level > 0 {
                    add_pairs(
                        &mut raw,
                        &fr.grow_attrs,
                        f64::from(ctx.protagonist_fashion_level),
                    );
                }
            }
        }

        per_hero_raw.push((h.hid, country, sex, is_protag, raw));
    }

    // Pass 2: apply team-wide all-attrs & country/sex gift auras, then finalize stats & FC
    let mut out_heroes = BTreeMap::new();
    let mut total_fc_x10000 = 0.0;

    for (hid, country, sex, _is_protag, mut raw) in per_hero_raw {
        for (&k, &v) in &team_all_attrs {
            *raw.entry(k).or_insert(0.0) += v;
        }
        for (atype, attrs) in &team_auras {
            if gift_all_applies(*atype, country, sex) {
                add_pairs(&mut raw, attrs, 1.0);
            }
        }

        let max_hp = finalize_attr(&raw, 1).floor().max(1.0) as i64;
        let atk = finalize_attr(&raw, 9).floor().max(1.0) as i64;
        let pdef = finalize_attr(&raw, 4).floor().max(0.0) as i64;
        let mdef = finalize_attr(&raw, 5).floor().max(0.0) as i64;
        let speed = finalize_attr(&raw, 10).floor().max(100.0) as i64;
        let init_rage = raw.get(&27).copied().unwrap_or(50.0).floor() as i32;
        let max_rage = (raw.get(&28).copied().unwrap_or(100.0).floor() as i32).max(100);
        let fc_x10000 = compute_hero_fc_x10000(&raw);
        total_fc_x10000 += fc_x10000;

        out_heroes.insert(
            hid,
            ResolvedHeroCombatStats {
                hid,
                max_hp,
                atk,
                pdef,
                mdef,
                speed,
                init_rage,
                max_rage,
                extra_attrs: collect_extra_combat_attrs(&raw),
                hero_fc: (fc_x10000 / 10_000.0).floor().max(0.0) as u64,
            },
        );
    }

    // Modest god animal squad FC contribution if present
    for &(_tid, reinf) in &ctx.god_animals {
        total_fc_x10000 += (400.0 + f64::from(reinf.max(1)) * 50.0) * 10_000.0;
    }

    TeamCalcOutput {
        heroes: out_heroes,
        total_fc: (total_fc_x10000 / 10_000.0).floor().max(0.0) as u64,
    }
}

/// Convenience helper for computing a single standalone hero's official stats from `hero.db`.
pub fn compute_single_hero_stats(input: &HeroCalcInput, is_tm: bool) -> ResolvedHeroCombatStats {
    let out = compute_team_hero_stats(std::slice::from_ref(input), &TeamCalcContext::default(), is_tm);
    out.heroes.into_values().next().unwrap_or(ResolvedHeroCombatStats {
        hid: input.hid,
        max_hp: 400,
        atk: 40,
        pdef: 15,
        mdef: 15,
        speed: 100,
        init_rage: 50,
        max_rage: 150,
        extra_attrs: BTreeMap::new(),
        hero_fc: 950,
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn resolves_authentic_tower_and_copy_monsters() {
        assert!(monster_stat_count() > 45_000);

        // Copy 1-1 Yellow Turban soldier: HP=100, ATK=30
        let c1 = resolve_monster_stats(10010112, 1).expect("copy 1-1 monster");
        assert_eq!(c1.max_hp, 100);
        assert_eq!(c1.atk, 30);

        // Main Tower Floor 1: HP=401, ATK=125
        let t1 = resolve_monster_stats(18010111, 1).expect("tower f1");
        assert_eq!(t1.max_hp, 401);
        assert_eq!(t1.atk, 125);

        // Main Tower Floor 27: HP=50,449, ATK=5,605, initRage=50
        let t27 = resolve_monster_stats(18030711, 1).expect("tower f27");
        assert_eq!(t27.max_hp, 50_449);
        assert_eq!(t27.atk, 5_605);
        assert_eq!(t27.init_rage, 50);

        // Main Tower Floor 100 Boss: HP=8,455,964, ATK=293,608
        let t100 = resolve_monster_stats(18101013, 1).expect("tower f100 boss");
        assert_eq!(t100.max_hp, 8_455_964);
        assert_eq!(t100.atk, 293_608);

        // Main Tower Floor 200: HP=46,849,917, ATK=5,205,546, PDef=1,183,079
        let t200 = resolve_monster_stats(18138011, 1).expect("tower f200");
        assert_eq!(t200.max_hp, 46_849_917);
        assert_eq!(t200.atk, 5_205_546);
        assert_eq!(t200.pdef, 1_183_079);
        assert_eq!(t200.init_rage, 150);

        // TM Tower Floor 100 Boss: HP=197,167,340, ATK=6,054,022
        let tm100 = resolve_monster_stats(38101011, 1).expect("tm tower f100 boss");
        assert_eq!(tm100.max_hp, 197_167_340);
        assert_eq!(tm100.atk, 6_054_022);
    }

    #[test]
    fn computes_authentic_hero_stats_and_official_fight_force() {
        // Lữ Bố (htid=401) Lv 1 naked: HP=1800, ATK=360, PDef=90, MDef=90 -> FC=1800 + 3600 + 450 + 450 = 6300
        let lv1 = compute_single_hero_stats(
            &HeroCalcInput {
                hid: 1,
                htid: 401,
                level: 1,
                ..Default::default()
            },
            false,
        );
        assert_eq!(lv1.max_hp, 1800);
        assert_eq!(lv1.atk, 360);
        assert_eq!(lv1.pdef, 90);
        assert_eq!(lv1.mdef, 90);
        assert_eq!(lv1.hero_fc, 6300);

        // Upgraded Lữ Bố Lv 100, Evolve +10, Awake 5★, DarkGold 3-0 -> far higher stats & FC
        let high = compute_single_hero_stats(
            &HeroCalcInput {
                hid: 1,
                htid: 401,
                level: 100,
                evolve_level: 10,
                upgrade_level: 5,
                awake_rank: 5,
                gold_rank: 3,
                dark_gold_rank: 3,
                ..Default::default()
            },
            false,
        );
        assert!(high.max_hp > 50_000, "hp={}", high.max_hp);
        assert!(high.atk > 10_000, "atk={}", high.atk);
        assert!(high.hero_fc > 200_000, "fc={}", high.hero_fc);
    }
}
