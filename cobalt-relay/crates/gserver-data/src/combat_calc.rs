//! Authentic DB-backed 4-layer hero attribute, fight force (`fc`), and monster/stage combat database (`AttrCalculateUtil.lua` / `MonsterReader.lua`).

use std::collections::{BTreeMap, BTreeSet};
use std::sync::{OnceLock, RwLock};

/// Canonical 25 attribute affix IDs summed by `AttrCalculateUtil.key_list` when computing `fc`.
pub const COMBAT_KEY_LIST: [u16; 25] = [
    1, 2, 3, 4, 5, 9, 32, 33, 55, 56, 94, 95, 96, 97, 98, 99, 100, 101, 170, 171, 175, 176, 177,
    178, 179,
];

/// Internal QA test hero template IDs (`"Tướng Test"` `518` and `"Test Quân Sư..."` `905..=909`)
/// that must never appear in tavern/raffle recruitment pools.
#[inline]
pub const fn is_qa_test_hero_htid(htid: u32) -> bool {
    htid == 518 || (htid >= 905 && htid <= 909)
}

#[inline]
pub const fn per_add_affix(base_affix: u16) -> Option<u16> {
    match base_affix {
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

#[inline]
pub const fn per_final_affix(base_affix: u16) -> Option<u16> {
    match base_affix {
        1 => Some(111),
        4 => Some(114),
        5 => Some(115),
        9 => Some(109),
        _ => None,
    }
}

#[inline]
pub const fn percent_final_affix(base_affix: u16) -> Option<u16> {
    match base_affix {
        1 => Some(174),
        4 | 5 => Some(173),
        9 => Some(172),
        _ => None,
    }
}

#[derive(Debug, Clone)]
pub struct HeroStatRow {
    pub htid: u32,
    /// `1` = Physical (`phy`), `2` = Magical (`mag`).
    pub atk_type: u8,
    pub quality: u8,
    pub star_lv: u8,
    pub destiny_group: u32,
    pub base_attrs: Vec<(u16, i64)>,
    pub grow_attrs: Vec<(u16, i64)>,
    pub progress_attrs: Vec<(u16, i64)>,
    pub upgrade_base: Vec<(u16, i64)>,
    pub upgrade_grow: Vec<(u16, i64)>,
    pub evolve_gifts: Vec<(u32, u32)>,
    pub destiny_gifts: Vec<(u32, u32)>,
    pub awake_gifts: Vec<(u32, u32)>,
    pub gold_gifts: Vec<(u32, u32)>,
    pub union_ids: Vec<u32>,
}

#[derive(Debug, Clone)]
pub struct HeroDestinyNodeRow {
    pub id: u32,
    pub group_id: u32,
    pub position: u32,
    pub grow_attrs: Vec<(u16, i64)>,
    pub grow_attrs2: Vec<(u16, i64)>,
    pub grow_basis_attrs: Vec<(u16, i64)>,
}

#[derive(Debug, Clone)]
pub struct EquipStatRow {
    pub tid: u32,
    /// `1`=arm, `2`=treasure, `3`=jewel, `4`=pet, `5`=godarm, `6`=spirit,
    /// `7`=godAnimal, `8`=topAnimal, `9`=hunshi, `10`=gem.
    pub kind: u8,
    pub sub_type: u8,
    pub quality: u8,
    pub base_attrs: Vec<(u16, i64)>,
    pub grow_attrs: Vec<(u16, i64)>,
    pub progress_attrs: Vec<(u16, i64)>,
    pub star_attrs: Vec<(u16, i64)>,
    pub suit_id: u32,
    pub pg_suit: u32,
    pub cg_suit: u32,
    pub tg_suit: u32,
    pub gg_suit: u32,
    pub suit_confort_grp: u8,
    pub suit_confort_lv: u8,
    pub strength_gifts: Vec<(u32, u32)>,
    pub advanced_gifts: Vec<(u32, u32)>,
    pub attr_rates: Vec<(u32, i64)>,
}

#[derive(Debug, Clone)]
pub struct SuitStatRow {
    pub suit_id: u32,
    pub quality: u8,
    pub lock_nums: Vec<u8>,
    pub ast_attrs: [Vec<(u16, i64)>; 4],
}

#[derive(Debug, Clone)]
pub struct UnionStatRow {
    pub union_id: u32,
    pub union_type: u8,
    pub use_ids: Vec<u32>,
    pub attributes: Vec<(u16, i64)>,
}

#[derive(Debug, Clone)]
pub struct FashionStatRow {
    pub fashion_id: u32,
    pub quality: u8,
    pub base_attr: Vec<(u16, i64)>,
    pub grow_attr: Vec<(u16, i64)>,
    pub strength_gifts: Vec<(u32, u32)>,
}

#[derive(Debug, Clone)]
pub struct DressHeroStatRow {
    pub dress_id: u32,
    pub base_attr: Vec<(u16, i64)>,
    pub per_attr: Vec<(u16, i64)>,
}

#[derive(Debug, Clone)]
pub struct BuddyStatRow {
    pub buddy_id: u32,
    pub base_pct: Vec<(u16, i64)>,
    pub upgrade_ids: Vec<u32>,
}

#[derive(Debug, Clone)]
pub struct BuddyUpgradeRow {
    pub id: u32,
    pub lv: u32,
    pub plus_pct: Vec<(u16, i64)>,
}

#[derive(Debug, Clone)]
pub struct HeroGiftRow {
    pub gift_id: u32,
    pub attri_ids: Vec<(u16, i64)>,
    pub add_all_type: u8,
    pub add_all_attri: Vec<(u16, i64)>,
}

#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct EquippedItemInput {
    pub item_template_id: u32,
    pub subslot: u8,
    pub reinforce_level: u32,
    pub progress_level: u32,
    pub upgrade_level: u32,
    pub star_level: u32,
    pub break_level: u32,
    pub gem_tids: Vec<u32>,
    pub wash_attrs: Vec<(u16, i64)>,
}

impl EquippedItemInput {
    pub fn new(item_template_id: u32, reinforce_level: u32, progress_level: u32) -> Self {
        Self {
            item_template_id,
            subslot: 0,
            reinforce_level: reinforce_level.max(1),
            progress_level,
            upgrade_level: progress_level,
            star_level: 0,
            break_level: 0,
            gem_tids: Vec::new(),
            wash_attrs: Vec::new(),
        }
    }
}

#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct HeroCalcInput {
    pub hid: u64,
    pub htid: u32,
    pub is_protagonist: bool,
    pub country: u8,
    pub sex: u8,
    pub level: u32,
    pub evolve_level: u32,
    pub upgrade_level: u32,
    pub hero_star_level: u32,
    pub hero_star_pos: u32,
    pub awake_rank: u32,
    pub awake_level: u32,
    pub gold_rank: u32,
    pub gold_level: u32,
    pub dark_gold_rank: u32,
    pub purple_gold_rank: u32,
    pub color_gold_rank: u32,
    pub nirvana_gold_rank: u32,
    pub gild_gold_rank: u32,
    pub iron_gold_rank: u32,
    pub dress_id: u32,
    pub wash_attrs: Vec<(u16, i64)>,
    pub arms: Vec<EquippedItemInput>,
    pub spirits: Vec<EquippedItemInput>,
    pub extra_equips: Vec<EquippedItemInput>,
}

impl HeroCalcInput {
    pub fn basic(hid: u64, htid: u32, level: u32) -> Self {
        let is_protagonist = crate::templates::is_protagonist_htid(htid) || htid <= 36;
        let (country, sex) = crate::templates::hero_by_htid(htid)
            .map(|h| (h.kingdom as u8, h.sex))
            .or_else(|| crate::authentic_db::authentic_hero(htid).map(|h| (h.country, 1)))
            .unwrap_or((1, 1));
        Self {
            hid,
            htid,
            is_protagonist,
            country,
            sex,
            level: level.max(1),
            hero_star_level: 1,
            hero_star_pos: 0,
            ..Self::default()
        }
    }
}

#[derive(Debug, Clone, Default)]
pub struct SquadCalcInput {
    pub is_tm: bool,
    pub slots: [Option<HeroCalcInput>; 6],
    pub partner_htids: Vec<u32>,
    pub buddies: Vec<(u8, HeroCalcInput, u32)>,
    pub god_animals: Vec<EquippedItemInput>,
    pub top_animals: Vec<EquippedItemInput>,
    pub fashions: Vec<(u32, u32)>,
    pub astrolabe_max_node: u32,
}

#[derive(Debug, Clone, Default, PartialEq)]
pub struct HeroCombatStats {
    pub hid: u64,
    pub htid: u32,
    pub slot: u8,
    /// `1` = Physical, `2` = Magical.
    pub atk_type: u8,
    pub quality: u8,
    pub star_lv: u8,
    pub max_hp: i64,
    pub phy_atk: i64,
    pub mag_atk: i64,
    pub gen_atk: i64,
    pub effective_atk: i64,
    pub pdef: i64,
    pub mdef: i64,
    pub speed: i64,
    pub lead: i64,
    pub force: i64,
    pub intellect: i64,
    pub final_dmg: i64,
    pub final_avoid: i64,
    pub pvp_dmg_bp: i64,
    pub pvp_avoid_bp: i64,
    pub pve_dmg_bp: i64,
    pub pve_avoid_bp: i64,
    pub hit: i64,
    pub hit_bonus: i64,
    pub crit: i64,
    pub parry: i64,
    pub dodge: i64,
    pub crit_resist: i64,
    pub parry_resist: i64,
    pub crit_damage_ratio: i64,
    pub parry_undamage_ratio: i64,
    pub final_damage_add: i64,
    pub final_undamage_add: i64,
    pub new_rage_atk_dmg_add: i64,
    pub new_rage_atk_undmg_add: i64,
    pub new_com_atk_dmg_add: i64,
    pub new_com_atk_undmg_add: i64,
    pub angryness_resis: i64,
    pub ignore_deduction_blood: i64,
    pub immune_ids: Vec<u32>,
    pub raw_fc: f64,
    pub fight_force: u64,
}

/// Authentic `monster.db` + `monster_tmpl` record with `u64` ID support (`241` rows > `u32::MAX`).
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct MonsterCombatRecord {
    pub id: u64,
    pub prototype_id: u32,
    pub level: u32,
    pub country: u8,
    pub career: u8,
    pub is_protagonist: bool,
    /// `1` = Physical, `2` = Magical, `3` = Heal, `4|5` = Buff.
    pub atk_type: u8,
    pub com_atk: u32,
    pub angry_atk: u32,
    pub max_hp: i64,
    pub melee_atk: i64,
    pub magic_atk: i64,
    pub gen_atk: i64,
    pub pdef: i64,
    pub mdef: i64,
    pub speed: i64,
    pub lead: i64,
    pub force: i64,
    pub intellect: i64,
    pub init_rage: i32,
    pub max_rage: i32,
    pub final_dmg: i64,
    pub final_undamage: i64,
    pub hit_bonus: i64,
    pub crit: i64,
    pub parry: i64,
    pub dodge: i64,
    pub crit_resist: i64,
    pub parry_resist: i64,
    pub crit_damage_ratio: i64,
    pub parry_undamage_ratio: i64,
    pub final_damage_add: i64,
    pub final_undamage_add: i64,
    pub new_rage_atk_dmg_add: i64,
    pub new_rage_atk_undmg_add: i64,
    pub new_com_atk_dmg_add: i64,
    pub new_com_atk_undmg_add: i64,
    pub pvp_dmg_bp: i64,
    pub pvp_avoid_bp: i64,
    pub pve_dmg_bp: i64,
    pub pve_avoid_bp: i64,
    pub angryness_resis: i64,
    pub ignore_deduction_blood: i64,
    pub immune_ids: Vec<u32>,
    pub passive_ids: Vec<u32>,
    /// `0` = fixed DB stats, `1` = Rebel (`16010111..16480115`), `2` = Devil (`180000101..180000606`), `3` = Soaring (`190000101..190000606`).
    pub dynamic_kind: u8,
}

#[derive(Debug, Clone, Default)]
pub struct SquadCalcOutput {
    pub slot_stats: [Option<HeroCombatStats>; 6],
    pub god_animal_raw_fc: f64,
    pub top_animal_raw_fc: f64,
    pub total_fight_force: u64,
}

type AttrMap = BTreeMap<u16, f64>;
pub type LvUpMasterTierList = Vec<(u32, Vec<(u16, i64)>)>;
pub type DevilSoaringScaleEntry = (Vec<(u16, i64)>, u32);

#[inline]
fn add_attr(map: &mut AttrMap, affix: u16, val: f64) {
    if affix > 0 && val != 0.0 {
        *map.entry(affix).or_insert(0.0) += val;
    }
}

#[inline]
fn add_pairs_scaled(map: &mut AttrMap, pairs: &[(u16, i64)], scale: f64) {
    if scale == 0.0 {
        return;
    }
    for &(k, v) in pairs {
        add_attr(map, k, (v as f64) * scale);
    }
}

#[inline]
fn get_attr(map: &AttrMap, affix: u16) -> f64 {
    map.get(&affix).copied().unwrap_or(0.0)
}

fn parse_i64_pairs(s: &str) -> Vec<(u16, i64)> {
    if s.is_empty() {
        return Vec::new();
    }
    s.split(',')
        .filter_map(|tok| {
            let (a, b) = tok.split_once(':')?;
            Some((a.parse().ok()?, b.parse().ok()?))
        })
        .collect()
}

fn parse_u32_pairs(s: &str) -> Vec<(u32, u32)> {
    if s.is_empty() {
        return Vec::new();
    }
    s.split(',')
        .filter_map(|tok| {
            let (a, b) = tok.split_once(':')?;
            Some((a.parse().ok()?, b.parse().ok()?))
        })
        .collect()
}

fn parse_u32_i64_pairs(s: &str) -> Vec<(u32, i64)> {
    if s.is_empty() {
        return Vec::new();
    }
    s.split(',')
        .filter_map(|tok| {
            let (a, b) = tok.split_once(':')?;
            Some((a.parse().ok()?, b.parse().ok()?))
        })
        .collect()
}

fn parse_u32_list(s: &str) -> Vec<u32> {
    if s.is_empty() {
        return Vec::new();
    }
    s.split(',').filter_map(|x| x.parse().ok()).collect()
}

fn parse_stage_monster_pairs(s: &str) -> Vec<(u64, u8)> {
    if s.is_empty() {
        return Vec::new();
    }
    s.split(',')
        .filter_map(|tok| {
            let (m_s, p_s) = tok.split_once(':')?;
            let mid = m_s.parse::<u64>().ok()?;
            let pos = p_s.parse::<u8>().ok()?;
            (mid > 0).then_some((mid, pos.min(5)))
        })
        .collect()
}

fn parse_monster_row(line: &str) -> Option<MonsterCombatRecord> {
    let mut it = line.split('\t');
    let id = it.next()?.parse::<u64>().ok()?;
    let prototype_id = it.next()?.parse::<u32>().unwrap_or(0);
    let level = it.next()?.parse::<u32>().unwrap_or(1);

    let mut flags_it = it.next()?.split(',');
    let country = flags_it.next().and_then(|s| s.parse().ok()).unwrap_or(4);
    let career = flags_it.next().and_then(|s| s.parse().ok()).unwrap_or(1);
    let is_protagonist = flags_it.next().is_some_and(|s| s == "1");
    let atk_type = flags_it.next().and_then(|s| s.parse().ok()).unwrap_or(1);
    let dynamic_kind = flags_it.next().and_then(|s| s.parse().ok()).unwrap_or(0);

    let mut skills_it = it.next()?.split(',');
    let com_atk = skills_it.next().and_then(|s| s.parse().ok()).unwrap_or(0);
    let angry_atk = skills_it.next().and_then(|s| s.parse().ok()).unwrap_or(0);

    let mut core_it = it.next()?.split(',');
    let max_hp = core_it.next().and_then(|s| s.parse().ok()).unwrap_or(0);
    let gen_atk = core_it.next().and_then(|s| s.parse().ok()).unwrap_or(0);
    let pdef = core_it.next().and_then(|s| s.parse().ok()).unwrap_or(0);
    let mdef = core_it.next().and_then(|s| s.parse().ok()).unwrap_or(0);

    let extra_s = it.next().unwrap_or("");
    let immune_s = it.next().unwrap_or("");
    let passive_s = it.next().unwrap_or("");

    let mut rec = MonsterCombatRecord {
        id,
        prototype_id,
        level,
        country,
        career,
        is_protagonist,
        atk_type,
        com_atk,
        angry_atk,
        max_hp,
        melee_atk: 0,
        magic_atk: 0,
        gen_atk,
        pdef,
        mdef,
        speed: 0,
        lead: 70,
        force: 70,
        intellect: 70,
        init_rage: 0,
        max_rage: 100,
        final_dmg: 0,
        final_undamage: 0,
        hit_bonus: 0,
        crit: 0,
        parry: 0,
        dodge: 0,
        crit_resist: 0,
        parry_resist: 0,
        crit_damage_ratio: 5_000,
        parry_undamage_ratio: 5_000,
        final_damage_add: 0,
        final_undamage_add: 0,
        new_rage_atk_dmg_add: 0,
        new_rage_atk_undmg_add: 0,
        new_com_atk_dmg_add: 0,
        new_com_atk_undmg_add: 0,
        pvp_dmg_bp: 0,
        pvp_avoid_bp: 0,
        pve_dmg_bp: 0,
        pve_avoid_bp: 0,
        angryness_resis: 0,
        ignore_deduction_blood: 0,
        immune_ids: parse_u32_list(immune_s),
        passive_ids: parse_u32_list(passive_s),
        dynamic_kind,
    };

    if !extra_s.is_empty() {
        for tok in extra_s.split(',') {
            let Some((k_s, v_s)) = tok.split_once(':') else {
                continue;
            };
            let (Ok(k), Ok(v)) = (k_s.parse::<u16>(), v_s.parse::<i64>()) else {
                continue;
            };
            match k {
                2 => rec.melee_atk = v,
                3 => rec.magic_atk = v,
                6 => rec.lead = v,
                7 => rec.force = v,
                8 => rec.intellect = v,
                10 => rec.speed = v,
                27 => rec.init_rage = v as i32,
                28 => rec.max_rage = v as i32,
                32 => rec.final_dmg = v,
                33 => rec.final_undamage = v,
                34 => rec.hit_bonus = v,
                35 => rec.crit = v,
                36 => rec.parry = v,
                37 => rec.dodge = v,
                38 => rec.crit_resist = v,
                39 => rec.parry_resist = v,
                40 => rec.parry_undamage_ratio = v,
                42 => rec.crit_damage_ratio = v,
                51 => rec.final_damage_add = v,
                52 => rec.final_undamage_add = v,
                98 => rec.pvp_dmg_bp = v,
                99 => rec.pvp_avoid_bp = v,
                100 => rec.pve_dmg_bp = v,
                101 => rec.pve_avoid_bp = v,
                126 => rec.angryness_resis = v,
                138 => rec.new_rage_atk_dmg_add = v,
                139 => rec.new_rage_atk_undmg_add = v,
                140 => rec.new_com_atk_dmg_add = v,
                141 => rec.new_com_atk_undmg_add = v,
                183 => rec.ignore_deduction_blood = v,
                _ => {}
            }
        }
    }
    Some(rec)
}

/// Global singleton DB-authentic combat & fight-force calculator (`OnceLock`).
pub struct AuthenticGameDb {
    pub combat_multi: BTreeMap<u16, i64>,
    pub heroes: BTreeMap<u32, HeroStatRow>,
    pub tm_heroes: BTreeMap<u32, HeroStatRow>,
    pub destiny_by_group: BTreeMap<u32, Vec<HeroDestinyNodeRow>>,
    pub equips: BTreeMap<u32, EquipStatRow>,
    pub suits: BTreeMap<u32, SuitStatRow>,
    pub unions: BTreeMap<u32, UnionStatRow>,
    pub fashions: BTreeMap<u32, FashionStatRow>,
    pub dress_heroes: BTreeMap<u32, DressHeroStatRow>,
    pub destiny_nodes: BTreeMap<u32, Vec<(u16, i64)>>,
    pub buddies: BTreeMap<u32, BuddyStatRow>,
    pub buddy_upgrades: BTreeMap<u32, BuddyUpgradeRow>,
    pub lv_up_masters: BTreeMap<u32, LvUpMasterTierList>,
    pub gifts: BTreeMap<u32, HeroGiftRow>,
    monsters: Vec<MonsterCombatRecord>,
    stage_monsters: BTreeMap<(bool, u32), Vec<(u64, u8)>>,
    stage_combat: BTreeMap<(bool, u32), u64>,
    dota_one_key_pass_bp: [u32; 2],
    skill_channels: Vec<(u32, u8)>,
    devil_soaring_scales: BTreeMap<(bool, u32), DevilSoaringScaleEntry>,
    squad_cache: RwLock<BTreeMap<(u64, bool), SquadCalcInput>>,
}

static GLOBAL_GAME_DB: OnceLock<AuthenticGameDb> = OnceLock::new();

impl AuthenticGameDb {
    /// Returns the process-wide lazy-initialized `AuthenticGameDb` singleton.
    pub fn global() -> &'static Self {
        GLOBAL_GAME_DB.get_or_init(Self::load_from_embedded_snapshot)
    }

    fn load_from_embedded_snapshot() -> Self {
        let mut combat_multi = BTreeMap::new();
        let mut heroes = BTreeMap::new();
        let mut tm_heroes = BTreeMap::new();
        let mut destiny_by_group: BTreeMap<u32, Vec<HeroDestinyNodeRow>> = BTreeMap::new();
        let mut equips = BTreeMap::new();
        let mut suits = BTreeMap::new();
        let mut unions = BTreeMap::new();
        let mut fashions = BTreeMap::new();
        let mut dress_heroes = BTreeMap::new();
        let mut destiny_nodes = BTreeMap::new();
        let mut buddies = BTreeMap::new();
        let mut buddy_upgrades = BTreeMap::new();
        let mut lv_up_masters = BTreeMap::new();
        let mut gifts = BTreeMap::new();
        let mut monsters = Vec::with_capacity(48_000);
        let mut stage_monsters = BTreeMap::new();
        let mut stage_combat = BTreeMap::new();
        let mut dota_one_key_pass_bp = [3_000u32, 3_000u32];
        let mut skill_channels = Vec::with_capacity(8_400);
        let mut devil_soaring_scales = BTreeMap::new();

        let mut sec = "";
        for raw in crate::data_section("authentic_combat_stats.tsv").lines() {
            let line = raw.trim_end_matches('\r');
            if line.is_empty() {
                continue;
            }
            if line.starts_with('[') && line.ends_with(']') {
                sec = &line[1..line.len() - 1];
                continue;
            }
            if sec == "MONSTER" {
                if let Some(rec) = parse_monster_row(line) {
                    monsters.push(rec);
                }
                continue;
            }
            let p: Vec<&str> = line.split('\t').collect();
            match sec {
                "COMBAT_MULTI" if p.len() >= 2 => {
                    if let (Ok(k), Ok(w)) = (p[0].parse::<u16>(), p[1].parse::<i64>()) {
                        combat_multi.insert(k, w);
                    }
                }
                "HERO" | "TM_HERO" if p.len() >= 15 => {
                    if let Ok(htid) = p[0].parse::<u32>() {
                        let row = HeroStatRow {
                            htid,
                            atk_type: p[1].parse().unwrap_or(1),
                            quality: p[2].parse().unwrap_or(4),
                            star_lv: p[3].parse().unwrap_or(4),
                            destiny_group: p[4].parse().unwrap_or(1),
                            base_attrs: parse_i64_pairs(p[5]),
                            grow_attrs: parse_i64_pairs(p[6]),
                            progress_attrs: parse_i64_pairs(p[7]),
                            upgrade_base: parse_i64_pairs(p[8]),
                            upgrade_grow: parse_i64_pairs(p[9]),
                            evolve_gifts: parse_u32_pairs(p[10]),
                            destiny_gifts: parse_u32_pairs(p[11]),
                            awake_gifts: parse_u32_pairs(p[12]),
                            gold_gifts: parse_u32_pairs(p[13]),
                            union_ids: parse_u32_list(p[14]),
                        };
                        if sec == "TM_HERO" {
                            tm_heroes.insert(htid, row);
                        } else {
                            heroes.insert(htid, row);
                        }
                    }
                }
                "HERO_DESTINY" if p.len() >= 6 => {
                    if let (Ok(id), Ok(group_id), Ok(position)) =
                        (p[0].parse::<u32>(), p[1].parse::<u32>(), p[2].parse::<u32>())
                    {
                        destiny_by_group.entry(group_id).or_default().push(HeroDestinyNodeRow {
                            id,
                            group_id,
                            position,
                            grow_attrs: parse_i64_pairs(p[3]),
                            grow_attrs2: parse_i64_pairs(p[4]),
                            grow_basis_attrs: parse_i64_pairs(p[5]),
                        });
                    }
                }
                "EQUIP" if p.len() >= 12 => {
                    if let (Ok(tid), Ok(kind)) = (p[0].parse::<u32>(), p[1].parse::<u8>()) {
                        let s_nums = parse_u32_list(p[8]);
                        let g = |i: usize| s_nums.get(i).copied().unwrap_or(0);
                        equips.insert(
                            tid,
                            EquipStatRow {
                                tid,
                                kind,
                                sub_type: p[2].parse().unwrap_or(0),
                                quality: p[3].parse().unwrap_or(1),
                                base_attrs: parse_i64_pairs(p[4]),
                                grow_attrs: parse_i64_pairs(p[5]),
                                progress_attrs: parse_i64_pairs(p[6]),
                                star_attrs: parse_i64_pairs(p[7]),
                                suit_id: g(0),
                                pg_suit: g(1),
                                cg_suit: g(2),
                                tg_suit: g(3),
                                gg_suit: g(4),
                                suit_confort_grp: g(5) as u8,
                                suit_confort_lv: g(6) as u8,
                                strength_gifts: parse_u32_pairs(p[9]),
                                advanced_gifts: parse_u32_pairs(p[10]),
                                attr_rates: parse_u32_i64_pairs(p[11]),
                            },
                        );
                    }
                }
                "SUIT" if p.len() >= 7 => {
                    if let Ok(suit_id) = p[0].parse::<u32>() {
                        suits.insert(
                            suit_id,
                            SuitStatRow {
                                suit_id,
                                quality: p[1].parse().unwrap_or(0),
                                lock_nums: parse_u32_list(p[2]).into_iter().map(|x| x as u8).collect(),
                                ast_attrs: [
                                    parse_i64_pairs(p[3]),
                                    parse_i64_pairs(p[4]),
                                    parse_i64_pairs(p[5]),
                                    parse_i64_pairs(p[6]),
                                ],
                            },
                        );
                    }
                }
                "UNION" if p.len() >= 4 => {
                    if let Ok(union_id) = p[0].parse::<u32>() {
                        unions.insert(
                            union_id,
                            UnionStatRow {
                                union_id,
                                union_type: p[1].parse().unwrap_or(1),
                                use_ids: parse_u32_list(p[2]),
                                attributes: parse_i64_pairs(p[3]),
                            },
                        );
                    }
                }
                "FASHION" if p.len() >= 5 => {
                    if let Ok(fashion_id) = p[0].parse::<u32>() {
                        fashions.insert(
                            fashion_id,
                            FashionStatRow {
                                fashion_id,
                                quality: p[1].parse().unwrap_or(1),
                                base_attr: parse_i64_pairs(p[2]),
                                grow_attr: parse_i64_pairs(p[3]),
                                strength_gifts: parse_u32_pairs(p[4]),
                            },
                        );
                    }
                }
                "DRESS_HERO" if p.len() >= 3 => {
                    if let Ok(dress_id) = p[0].parse::<u32>() {
                        dress_heroes.insert(
                            dress_id,
                            DressHeroStatRow {
                                dress_id,
                                base_attr: parse_i64_pairs(p[1]),
                                per_attr: parse_i64_pairs(p[2]),
                            },
                        );
                    }
                }
                "DESTINY_NODE" if p.len() >= 2 => {
                    if let Ok(nid) = p[0].parse::<u32>() {
                        destiny_nodes.insert(nid, parse_i64_pairs(p[1]));
                    }
                }
                "BUDDY" if p.len() >= 3 => {
                    if let Ok(buddy_id) = p[0].parse::<u32>() {
                        buddies.insert(
                            buddy_id,
                            BuddyStatRow {
                                buddy_id,
                                base_pct: parse_i64_pairs(p[1]),
                                upgrade_ids: parse_u32_list(p[2]),
                            },
                        );
                    }
                }
                "BUDDY_UPGRADE" if p.len() >= 3 => {
                    if let Ok(id) = p[0].parse::<u32>() {
                        buddy_upgrades.insert(
                            id,
                            BuddyUpgradeRow {
                                id,
                                lv: p[1].parse().unwrap_or(1),
                                plus_pct: parse_i64_pairs(p[2]),
                            },
                        );
                    }
                }
                "LV_UP_MASTER" if p.len() >= 2 => {
                    if let Ok(mid) = p[0].parse::<u32>() {
                        let mut tiers = Vec::new();
                        for seg in p[1].split(';').filter(|s| !s.is_empty()) {
                            if let Some((lv_s, pairs_s)) = seg.split_once('@') {
                                if let Ok(req_lv) = lv_s.parse::<u32>() {
                                    let pairs = parse_i64_pairs(&pairs_s.replace('|', ","));
                                    tiers.push((req_lv, pairs));
                                }
                            }
                        }
                        lv_up_masters.insert(mid, tiers);
                    }
                }
                "HEROGIFT" if p.len() >= 4 => {
                    if let Ok(gift_id) = p[0].parse::<u32>() {
                        gifts.insert(
                            gift_id,
                            HeroGiftRow {
                                gift_id,
                                attri_ids: parse_i64_pairs(p[1]),
                                add_all_type: p[2].parse().unwrap_or(0),
                                add_all_attri: parse_i64_pairs(p[3]),
                            },
                        );
                    }
                }
                "SKILL_CHANNEL" if p.len() >= 2 => {
                    if let (Ok(skid), Ok(ch)) = (p[0].parse::<u32>(), p[1].parse::<u8>()) {
                        skill_channels.push((skid, ch));
                    }
                }
                "DOTA_ONE_KEY_PASS" if p.len() >= 2 => {
                    let is_tm = p[0] == "1";
                    if let Ok(dota_bp) = p[1].parse::<u32>() {
                        dota_one_key_pass_bp[usize::from(is_tm)] = dota_bp;
                    }
                }
                "DEVIL_SOARING_SCALE" if p.len() >= 4 => {
                    let is_soaring = p[0] == "1";
                    if let (Ok(copy_id), Ok(fr_pct)) = (p[1].parse::<u32>(), p[2].parse::<u32>()) {
                        devil_soaring_scales
                            .insert((is_soaring, copy_id), (parse_i64_pairs(p[3]), fr_pct));
                    }
                }
                "STAGE_MONSTERS" if p.len() >= 4 => {
                    let is_tm = p[0] == "1";
                    if let Ok(stage_id) = p[1].parse::<u32>() {
                        let cp = p[2].parse::<u64>().unwrap_or(0);
                        let mons = parse_stage_monster_pairs(p[3]);
                        if cp > 0 {
                            stage_combat.insert((is_tm, stage_id), cp);
                        }
                        if !mons.is_empty() {
                            stage_monsters.insert((is_tm, stage_id), mons);
                        }
                    }
                }
                _ => {}
            }
        }
        for nodes in destiny_by_group.values_mut() {
            nodes.sort_by_key(|n| n.position);
        }
        monsters.sort_by_key(|r| r.id);
        skill_channels.sort_by_key(|&(id, _)| id);

        Self {
            combat_multi,
            heroes,
            tm_heroes,
            destiny_by_group,
            equips,
            suits,
            unions,
            fashions,
            dress_heroes,
            destiny_nodes,
            buddies,
            buddy_upgrades,
            lv_up_masters,
            gifts,
            monsters,
            stage_monsters,
            stage_combat,
            dota_one_key_pass_bp,
            skill_channels,
            devil_soaring_scales,
            squad_cache: RwLock::new(BTreeMap::new()),
        }
    }

    pub fn hero_row(&self, htid: u32, is_tm: bool) -> Option<&HeroStatRow> {
        if is_tm {
            self.tm_heroes.get(&htid).or_else(|| self.heroes.get(&htid))
        } else {
            self.heroes.get(&htid)
        }
    }

    pub fn equip_row(&self, tid: u32) -> Option<&EquipStatRow> {
        self.equips.get(&tid)
    }

    pub fn item_origin_quality(&self, tid: u32) -> u8 {
        self.equips
            .get(&tid)
            .map(|e| e.quality)
            .or_else(|| crate::authentic_db::authentic_item(tid).map(|i| i.quality))
            .unwrap_or(5)
    }

    pub fn combat_weight(&self, affix_id: u16) -> i64 {
        self.combat_multi.get(&affix_id).copied().unwrap_or(0)
    }

    /// Stores the latest authoritative equipment/support snapshot computed by `PlayerProfile`
    /// so `GameplayEngine` and `CombatUnit` stay 100% synchronized across `bridge.rs`.
    pub fn cache_player_squad_input(&self, uid: u64, is_tm: bool, input: SquadCalcInput) {
        if uid == 0 {
            return;
        }
        if let Ok(mut guard) = self.squad_cache.write() {
            guard.insert((uid, is_tm), input);
        }
    }

    pub fn cached_player_squad_input(&self, uid: u64, is_tm: bool) -> Option<SquadCalcInput> {
        if uid == 0 {
            return None;
        }
        self.squad_cache.read().ok()?.get(&(uid, is_tm)).cloned()
    }

    /// Computes standalone 4-layer stats & fight force for a single hero (with any inline items).
    pub fn compute_single_hero(&self, hero: &HeroCalcInput, is_tm: bool) -> HeroCombatStats {
        let mut squad = SquadCalcInput {
            is_tm,
            ..SquadCalcInput::default()
        };
        squad.slots[0] = Some(hero.clone());
        self.compute_squad(&squad).slot_stats[0]
            .clone()
            .unwrap_or(HeroCombatStats {
                hid: hero.hid,
                htid: hero.htid,
                slot: 1,
                atk_type: 1,
                quality: 4,
                star_lv: 4,
                max_hp: 400,
                phy_atk: 0,
                mag_atk: 0,
                gen_atk: 40,
                effective_atk: 40,
                pdef: 15,
                mdef: 15,
                speed: 100,
                final_dmg: 0,
                final_avoid: 0,
                pvp_dmg_bp: 0,
                pvp_avoid_bp: 0,
                pve_dmg_bp: 0,
                pve_avoid_bp: 0,
                hit: 10_000,
                crit: 500,
                dodge: 0,
                raw_fc: 9_500_000.0,
                fight_force: 950,
                ..HeroCombatStats::default()
            })
    }

    fn apply_gift(&self, gift_id: u32, self_map: &mut AttrMap, team_auras: &mut Vec<(u8, Vec<(u16, i64)>)>) {
        if let Some(g) = self.gifts.get(&gift_id) {
            add_pairs_scaled(self_map, &g.attri_ids, 1.0);
            if g.add_all_type > 0 && !g.add_all_attri.is_empty() {
                team_auras.push((g.add_all_type, g.add_all_attri.clone()));
            }
        }
    }

    fn compute_hero_self_attrs(
        &self,
        hero: &HeroCalcInput,
        is_tm: bool,
        active_hero_htids: &BTreeSet<u32>,
        team_auras: &mut Vec<(u8, Vec<(u16, i64)>)>,
    ) -> (AttrMap, u8, u8, u8) {
        let mut out = AttrMap::new();
        let Some(row) = self.hero_row(hero.htid, is_tm) else {
            let lv = f64::from(hero.level.max(1) - 1);
            add_attr(&mut out, 1, 400.0 + 30.0 * lv);
            add_attr(&mut out, 9, 40.0 + 3.0 * lv);
            add_attr(&mut out, 4, 15.0 + lv);
            add_attr(&mut out, 5, 15.0 + lv);
            return (out, 1, 4, 4);
        };

        // 1. StarInfo (`hero_star_level` + each individual `hero_star_pos` node!)
        let mut star_grow = AttrMap::new();
        let mut star_basis_bp = AttrMap::new();
        let star_lv = hero.hero_star_level.max(1);
        let star_pos = hero.hero_star_pos;
        if let Some(nodes) = self.destiny_by_group.get(&row.destiny_group) {
            for node in nodes {
                let mut g = star_lv;
                if node.position > star_pos {
                    g = g.saturating_sub(1);
                }
                if g > 0 {
                    let (g1, g2) = if g > 100 { (100, g - 100) } else { (g, 0) };
                    add_pairs_scaled(&mut star_grow, &node.grow_attrs, f64::from(g1));
                    if g2 > 0 {
                        add_pairs_scaled(&mut star_grow, &node.grow_attrs2, f64::from(g2));
                    }
                    add_pairs_scaled(&mut star_basis_bp, &node.grow_basis_attrs, f64::from(g1 + g2));
                }
            }
        }
        let completed_star_cycles = if star_pos >= 8 { star_lv } else { star_lv.saturating_sub(1) };
        for &(req_lv, gid) in &row.destiny_gifts {
            if completed_star_cycles >= req_lv {
                self.apply_gift(gid, &mut star_grow, team_auras);
            }
        }

        // 2. Hero base + level grow + evolve progress + upgrade, scaled by StarInfo basis %
        let mut base_pool = AttrMap::new();
        let lv_m1 = f64::from(hero.level.max(1) - 1);
        let ev = f64::from(hero.evolve_level);
        let up = f64::from(hero.upgrade_level);
        add_pairs_scaled(&mut base_pool, &row.base_attrs, 1.0);
        add_pairs_scaled(&mut base_pool, &row.grow_attrs, lv_m1);
        add_pairs_scaled(&mut base_pool, &row.progress_attrs, ev);
        if up > 0.0 {
            add_pairs_scaled(&mut base_pool, &row.upgrade_base, 1.0);
            add_pairs_scaled(&mut base_pool, &row.upgrade_grow, up);
        }
        for (&k, &v) in &base_pool {
            let basis_mult = 1.0 + get_attr(&star_basis_bp, k) / 10_000.0;
            add_attr(&mut out, k, v * basis_mult);
        }
        for (&k, &v) in &star_grow {
            add_attr(&mut out, k, v);
        }

        // 3. Evolve / Awake / Gold herogifts
        for &(req_ev, gid) in &row.evolve_gifts {
            if hero.evolve_level >= req_ev {
                self.apply_gift(gid, &mut out, team_auras);
            }
        }
        for &(req_rk, gid) in &row.awake_gifts {
            if hero.awake_rank >= req_rk {
                self.apply_gift(gid, &mut out, team_auras);
            }
        }
        for &(req_rk, gid) in &row.gold_gifts {
            if hero.gold_rank >= req_rk {
                self.apply_gift(gid, &mut out, team_auras);
            }
        }

        // 4. Hero Wash & Hero Skin (`dress_hero.db`)
        add_pairs_scaled(&mut out, &hero.wash_attrs, 1.0);
        if hero.dress_id > 0 {
            if let Some(dh) = self.dress_heroes.get(&hero.dress_id) {
                add_pairs_scaled(&mut out, &dh.base_attr, 1.0);
                add_pairs_scaled(&mut out, &dh.per_attr, 1.0);
            }
        }

        // 5. Unions (`hero_union.db`: hero bonds + equipped arm/treasure/godarm bonds)
        let worn_tids: BTreeSet<u32> = hero
            .arms
            .iter()
            .map(|a| a.item_template_id)
            .filter(|&t| t > 0)
            .collect();
        for &uid in &row.union_ids {
            let Some(u) = self.unions.get(&uid) else {
                continue;
            };
            let active = match u.union_type {
                1 => {
                    !u.use_ids.is_empty()
                        && u.use_ids
                            .iter()
                            .all(|&req_h| req_h == hero.htid || active_hero_htids.contains(&req_h))
                }
                2 | 3 => u.use_ids.iter().any(|req_t| worn_tids.contains(req_t)),
                _ => false,
            };
            if active {
                add_pairs_scaled(&mut out, &u.attributes, 1.0);
            }
        }

        (out, row.atk_type, row.quality, row.star_lv)
    }

    fn compute_slot_equip_attrs(
        &self,
        hero: &HeroCalcInput,
        team_auras: &mut Vec<(u8, Vec<(u16, i64)>)>,
    ) -> AttrMap {
        let mut out = AttrMap::new();
        let mut arm_subslots: [Option<(&EquippedItemInput, &EquipStatRow)>; 4] = [None; 4];
        let mut treasure_subslots: [Option<(&EquippedItemInput, &EquipStatRow)>; 2] = [None; 2];

        for item in &hero.arms {
            add_pairs_scaled(&mut out, &item.wash_attrs, 1.0);
            for &gtid in &item.gem_tids {
                if let Some(gem) = self.equips.get(&gtid) {
                    add_pairs_scaled(&mut out, &gem.base_attrs, 1.0);
                }
            }
            let Some(erow) = self.equips.get(&item.item_template_id) else {
                continue;
            };
            match erow.kind {
                1 => {
                    let idx = if (1..=4).contains(&item.subslot) {
                        (item.subslot - 1) as usize
                    } else if (1..=4).contains(&erow.sub_type) {
                        (erow.sub_type - 1) as usize
                    } else {
                        0
                    };
                    arm_subslots[idx] = Some((item, erow));
                    let reinf = f64::from(item.reinforce_level.max(1) - 1);
                    let prog = f64::from(item.progress_level);
                    add_pairs_scaled(&mut out, &erow.base_attrs, 1.0);
                    add_pairs_scaled(&mut out, &erow.grow_attrs, reinf);
                    add_pairs_scaled(&mut out, &erow.progress_attrs, prog);
                    if item.star_level > 0 {
                        for &(k, v) in erow.star_attrs.iter().take(item.star_level as usize) {
                            add_attr(&mut out, k, v as f64);
                        }
                    }
                    for &(req_lv, gid) in &erow.strength_gifts {
                        if item.reinforce_level >= req_lv {
                            self.apply_gift(gid, &mut out, team_auras);
                        }
                    }
                    for &(req_lv, gid) in &erow.advanced_gifts {
                        if item.progress_level >= req_lv {
                            self.apply_gift(gid, &mut out, team_auras);
                        }
                    }
                }
                2 => {
                    let idx = if item.subslot == 6 || erow.sub_type == 6 { 1 } else { 0 };
                    treasure_subslots[idx] = Some((item, erow));
                    let reinf = f64::from(item.reinforce_level.max(1) - 1);
                    let prog = f64::from(item.progress_level);
                    add_pairs_scaled(&mut out, &erow.base_attrs, 1.0);
                    add_pairs_scaled(&mut out, &erow.grow_attrs, reinf);
                    add_pairs_scaled(&mut out, &erow.progress_attrs, prog);
                    if item.star_level > 0 {
                        add_pairs_scaled(&mut out, &erow.star_attrs, f64::from(item.star_level));
                    }
                    for &(req_lv, gid) in &erow.strength_gifts {
                        if item.reinforce_level >= req_lv {
                            self.apply_gift(gid, &mut out, team_auras);
                        }
                    }
                    for &(req_lv, gid) in &erow.advanced_gifts {
                        if item.progress_level >= req_lv {
                            self.apply_gift(gid, &mut out, team_auras);
                        }
                    }
                }
                3 => {
                    let reinf = f64::from(item.reinforce_level.max(1) - 1);
                    let prog = f64::from(item.progress_level);
                    add_pairs_scaled(&mut out, &erow.base_attrs, 1.0);
                    add_pairs_scaled(&mut out, &erow.grow_attrs, reinf);
                    add_pairs_scaled(&mut out, &erow.progress_attrs, prog);
                    if item.star_level > 0 {
                        add_pairs_scaled(&mut out, &erow.star_attrs, f64::from(item.star_level));
                    }
                    for &(req_lv, gid) in &erow.advanced_gifts {
                        if item.progress_level >= req_lv {
                            self.apply_gift(gid, &mut out, team_auras);
                        }
                    }
                }
                4 => {
                    let reinf = f64::from(item.reinforce_level.max(1) - 1);
                    let prog = f64::from(item.progress_level.saturating_sub(1));
                    let brk = f64::from(item.break_level);
                    add_pairs_scaled(&mut out, &erow.base_attrs, 1.0);
                    add_pairs_scaled(&mut out, &erow.grow_attrs, reinf);
                    add_pairs_scaled(&mut out, &erow.progress_attrs, prog);
                    add_pairs_scaled(&mut out, &erow.star_attrs, brk);
                }
                5 => {
                    let upg = item.upgrade_level.max(item.progress_level);
                    add_pairs_scaled(&mut out, &erow.base_attrs, 1.0);
                    add_pairs_scaled(&mut out, &erow.grow_attrs, f64::from(upg));
                    for &(req_lv, gid) in &erow.strength_gifts {
                        if upg >= req_lv {
                            self.apply_gift(gid, &mut out, team_auras);
                        }
                    }
                }
                _ => {
                    let reinf = f64::from(item.reinforce_level.max(1) - 1);
                    add_pairs_scaled(&mut out, &erow.base_attrs, 1.0);
                    add_pairs_scaled(&mut out, &erow.grow_attrs, reinf);
                }
            }
        }

        let mut suit_counts: BTreeMap<u32, u8> = BTreeMap::new();
        let mut high_suits: BTreeMap<u8, BTreeMap<u32, (u8, u8)>> = BTreeMap::new();
        for (_, erow) in arm_subslots.iter().flatten() {
            if erow.suit_id > 0 {
                *suit_counts.entry(erow.suit_id).or_insert(0) += 1;
            }
            let high_suit_id = match erow.quality {
                12.. => erow.gg_suit,
                11 => erow.tg_suit,
                10 => erow.cg_suit,
                9 => erow.pg_suit,
                _ => 0,
            };
            if high_suit_id > 0 {
                let grp = erow.suit_confort_grp.max(1);
                let lv = erow.suit_confort_lv.max(1);
                let entry = high_suits.entry(grp).or_default().entry(high_suit_id).or_insert((0, lv));
                entry.0 += 1;
            }
        }
        for (sid, cnt) in suit_counts {
            if let Some(srow) = self.suits.get(&sid) {
                for (idx, &req) in srow.lock_nums.iter().enumerate().take(4) {
                    if cnt >= req {
                        add_pairs_scaled(&mut out, &srow.ast_attrs[idx], 1.0);
                    }
                }
            }
        }
        for grp_map in high_suits.values() {
            let mut tier_best: [Option<(u32, u8)>; 5] = [None; 5];
            for (&sid, &(cnt, lv)) in grp_map {
                let mut compat_cnt = cnt;
                for &(other_cnt, other_lv) in grp_map.values() {
                    if other_lv > lv {
                        compat_cnt = compat_cnt.saturating_add(other_cnt);
                    }
                }
                let slot_k = usize::from(compat_cnt.min(4));
                if slot_k > 0 && tier_best[slot_k].is_none_or(|(_, prev_lv)| prev_lv < lv) {
                    tier_best[slot_k] = Some((sid, lv));
                }
            }
            for q in (1..=3).rev() {
                if tier_best[q].is_none() {
                    tier_best[q] = tier_best[q + 1];
                }
            }
            for (count_t, best_opt) in tier_best.iter().enumerate().take(5).skip(1) {
                if let Some((sid, _)) = *best_opt {
                    if let Some(srow) = self.suits.get(&sid) {
                        for (idx, &req) in srow.lock_nums.iter().enumerate().take(4) {
                            if usize::from(req) == count_t {
                                add_pairs_scaled(&mut out, &srow.ast_attrs[idx], 1.0);
                            }
                        }
                    }
                }
            }
        }

        if arm_subslots.iter().all(Option::is_some) {
            let min_reinf = arm_subslots
                .iter()
                .flatten()
                .map(|(it, _)| it.reinforce_level.max(1))
                .min()
                .unwrap_or(1);
            let min_prog = arm_subslots
                .iter()
                .flatten()
                .map(|(it, _)| it.progress_level)
                .min()
                .unwrap_or(0);
            self.apply_lv_up_master(1, min_reinf, &mut out);
            self.apply_lv_up_master(2, min_prog, &mut out);
        }
        if treasure_subslots.iter().all(Option::is_some) {
            let min_reinf = treasure_subslots
                .iter()
                .flatten()
                .map(|(it, _)| it.reinforce_level.max(1))
                .min()
                .unwrap_or(1);
            let min_prog = treasure_subslots
                .iter()
                .flatten()
                .map(|(it, _)| it.progress_level)
                .min()
                .unwrap_or(0);
            self.apply_lv_up_master(3, min_reinf, &mut out);
            self.apply_lv_up_master(4, min_prog, &mut out);
        }

        for sp in &hero.spirits {
            if let Some(erow) = self.equips.get(&sp.item_template_id) {
                let reinf = f64::from(sp.reinforce_level.max(1) - 1);
                let prog = sp.progress_level;
                let mut sp_map = AttrMap::new();
                add_pairs_scaled(&mut sp_map, &erow.base_attrs, 1.0);
                add_pairs_scaled(&mut sp_map, &erow.grow_attrs, reinf);
                add_pairs_scaled(&mut sp_map, &erow.progress_attrs, f64::from(prog));
                if prog > 0 && !erow.star_attrs.is_empty() {
                    let mut per_bp: BTreeMap<u16, i64> = BTreeMap::new();
                    for &(k, v) in erow.star_attrs.iter().take(prog as usize) {
                        *per_bp.entry(k).or_insert(0) += v;
                    }
                    for (&k, &v) in &sp_map {
                        let mult = 1.0 + (per_bp.get(&k).copied().unwrap_or(0) as f64) / 10_000.0;
                        add_attr(&mut out, k, v * mult);
                    }
                } else {
                    for (&k, &v) in &sp_map {
                        add_attr(&mut out, k, v);
                    }
                }
            }
        }

        for ex in &hero.extra_equips {
            add_pairs_scaled(&mut out, &ex.wash_attrs, 1.0);
            if let Some(erow) = self.equips.get(&ex.item_template_id) {
                let lv = ex.upgrade_level.max(ex.reinforce_level.saturating_sub(1));
                add_pairs_scaled(&mut out, &erow.base_attrs, 1.0);
                add_pairs_scaled(&mut out, &erow.grow_attrs, f64::from(lv));
                add_pairs_scaled(&mut out, &erow.progress_attrs, f64::from(ex.progress_level));
            }
        }

        out
    }

    fn apply_lv_up_master(&self, master_id: u32, achieved_lv: u32, out: &mut AttrMap) {
        if let Some(tiers) = self.lv_up_masters.get(&master_id) {
            let mut best: Option<&[(u16, i64)]> = None;
            for (req_lv, pairs) in tiers {
                if achieved_lv >= *req_lv {
                    best = Some(pairs.as_slice());
                } else {
                    break;
                }
            }
            if let Some(pairs) = best {
                add_pairs_scaled(out, pairs, 1.0);
            }
        }
    }

    fn compute_animal_attrs_and_fc(
        &self,
        animal: &EquippedItemInput,
        team_attrs: &mut AttrMap,
        team_auras: &mut Vec<(u8, Vec<(u16, i64)>)>,
    ) -> f64 {
        let Some(erow) = self.equips.get(&animal.item_template_id) else {
            return 0.0;
        };
        let reinf = f64::from(animal.reinforce_level.max(1) - 1);
        let star = f64::from(animal.star_level);
        let mut a_map = AttrMap::new();
        add_pairs_scaled(&mut a_map, &erow.base_attrs, 1.0);
        add_pairs_scaled(&mut a_map, &erow.grow_attrs, reinf);
        if star > 0.0 {
            let star_mult = if erow.kind == 8 { star } else { reinf * star };
            add_pairs_scaled(&mut a_map, &erow.star_attrs, star_mult);
        }

        let mut raw_fc = 0.0;
        for &k in &COMBAT_KEY_LIST {
            let i_val = get_attr(&a_map, k);
            let j_mult = 1.0 + per_add_affix(k).map_or(0.0, |pk| get_attr(&a_map, pk) / 10_000.0);
            let k_final = per_final_affix(k).map_or(0.0, |fk| get_attr(&a_map, fk));
            let n = i_val * j_mult + k_final;
            if n != 0.0 {
                raw_fc += n * (self.combat_weight(k) as f64);
            }
        }

        let prog = animal.progress_level;
        if erow.kind == 8 {
            for (&k, &v) in &a_map {
                add_attr(team_attrs, k, v);
            }
            for &(req_star, gid) in &erow.advanced_gifts {
                if animal.star_level == req_star {
                    self.apply_gift(gid, team_attrs, team_auras);
                }
            }
        } else {
            if prog > 0 {
                add_pairs_scaled(team_attrs, &erow.progress_attrs, f64::from(prog));
            }
            let rate_bp: i64 = erow
                .attr_rates
                .iter()
                .filter(|&&(req_lv, _)| prog >= req_lv)
                .map(|&(_, rt)| rt)
                .sum();
            if rate_bp > 0 {
                let rate = (rate_bp as f64) / 10_000.0;
                for (&k, &v) in &a_map {
                    add_attr(team_attrs, k, v * rate);
                }
            }
            for &(req_lv, gid) in &erow.strength_gifts {
                if prog >= req_lv {
                    self.apply_gift(gid, team_attrs, team_auras);
                }
            }
        }
        raw_fc
    }

    /// Computes complete 4-layer attributes and DB-authentic `fight_force` for a 6-slot squad.
    pub fn compute_squad(&self, squad: &SquadCalcInput) -> SquadCalcOutput {
        let mut active_htids: BTreeSet<u32> = squad
            .slots
            .iter()
            .flatten()
            .filter(|h| h.hid > 0)
            .map(|h| h.htid)
            .chain(squad.partner_htids.iter().copied())
            .filter(|&htid| htid > 0)
            .collect();
        for (_, bh, _) in &squad.buddies {
            if bh.hid > 0 && bh.htid > 0 {
                active_htids.insert(bh.htid);
            }
        }

        let mut team_attrs = AttrMap::new();
        let mut protag_only_attrs = AttrMap::new();
        let mut team_auras: Vec<(u8, Vec<(u16, i64)>)> = Vec::new();

        if squad.astrolabe_max_node > 0 {
            for (&nid, pairs) in &self.destiny_nodes {
                if nid <= squad.astrolabe_max_node {
                    add_pairs_scaled(&mut team_attrs, pairs, 1.0);
                }
            }
        }

        for &(fid, dress_lv) in &squad.fashions {
            if let Some(f) = self.fashions.get(&fid) {
                let lv_m1 = f64::from(dress_lv.max(1) - 1);
                add_pairs_scaled(&mut protag_only_attrs, &f.base_attr, 1.0);
                add_pairs_scaled(&mut protag_only_attrs, &f.grow_attr, lv_m1);
                for &(req_lv, gid) in &f.strength_gifts {
                    if dress_lv >= req_lv {
                        self.apply_gift(gid, &mut protag_only_attrs, &mut team_auras);
                    }
                }
            }
        }

        for &(buddy_slot, ref buddy_hero, buddy_lv) in &squad.buddies {
            if buddy_hero.hid == 0 || buddy_hero.htid == 0 {
                continue;
            }
            let Some(brow) = self.buddies.get(&u32::from(buddy_slot)) else {
                continue;
            };
            let mut pct_map: BTreeMap<u16, i64> = BTreeMap::new();
            for &(k, v) in &brow.base_pct {
                *pct_map.entry(k).or_insert(0) += v;
            }
            for &up_id in brow.upgrade_ids.iter().take(buddy_lv as usize) {
                if let Some(urow) = self.buddy_upgrades.get(&up_id) {
                    if buddy_lv >= urow.lv {
                        for &(k, v) in &urow.plus_pct {
                            *pct_map.entry(k).or_insert(0) += v;
                        }
                    }
                }
            }
            let mut dummy_auras = Vec::new();
            let (b_self, _, _, _) =
                self.compute_hero_self_attrs(buddy_hero, squad.is_tm, &active_htids, &mut dummy_auras);
            for (k, bp) in pct_map {
                let r = (bp as f64) / 10_000.0;
                let s = get_attr(&b_self, k);
                let u = 1.0 + per_add_affix(k).map_or(0.0, |pk| get_attr(&b_self, pk) / 10_000.0);
                add_attr(&mut team_attrs, k, (s * u) * r);
            }
        }

        let mut god_animal_raw_fc = 0.0;
        for ga in &squad.god_animals {
            god_animal_raw_fc +=
                self.compute_animal_attrs_and_fc(ga, &mut team_attrs, &mut team_auras);
        }
        let mut top_animal_raw_fc = 0.0;
        if !squad.is_tm {
            for ta in &squad.top_animals {
                top_animal_raw_fc +=
                    self.compute_animal_attrs_and_fc(ta, &mut team_attrs, &mut team_auras);
            }
        }

        let mut per_slot_pools: [Option<(AttrMap, u8, u8, u8)>; 6] =
            [None, None, None, None, None, None];
        for (idx, slot_opt) in squad.slots.iter().enumerate() {
            let Some(hero) = slot_opt.as_ref().filter(|h| h.hid > 0 && h.htid > 0) else {
                continue;
            };
            let (mut h_map, atk_type, quality, star_lv) =
                self.compute_hero_self_attrs(hero, squad.is_tm, &active_htids, &mut team_auras);
            let eq_map = self.compute_slot_equip_attrs(hero, &mut team_auras);
            for (&k, &v) in &eq_map {
                add_attr(&mut h_map, k, v);
            }
            per_slot_pools[idx] = Some((h_map, atk_type, quality, star_lv));
        }

        let mut slot_stats: [Option<HeroCombatStats>; 6] = [None, None, None, None, None, None];
        let mut sum_hero_raw_fc = 0.0;

        for (idx, (hero_opt, pool_slot)) in squad.slots.iter().zip(per_slot_pools.iter_mut()).enumerate() {
            let (Some(hero), Some((mut tot, atk_type, quality, star_lv))) =
                (hero_opt, pool_slot.take())
            else {
                continue;
            };
            for (&k, &v) in &team_attrs {
                add_attr(&mut tot, k, v);
            }
            if hero.is_protagonist {
                for (&k, &v) in &protag_only_attrs {
                    add_attr(&mut tot, k, v);
                }
            }
            for &(aura_type, ref pairs) in &team_auras {
                let matches_target = match aura_type {
                    1 => true,
                    2 => hero.country == 1,
                    3 => hero.country == 2,
                    4 => hero.country == 3,
                    5 => hero.country == 4,
                    6 => hero.sex == 2,
                    7 => hero.sex == 1,
                    _ => false,
                };
                if matches_target {
                    add_pairs_scaled(&mut tot, pairs, 1.0);
                }
            }

            let eval_4layer = |c: u16| -> f64 {
                let o = get_attr(&tot, c);
                let q = 1.0 + per_add_affix(c).map_or(0.0, |n| get_attr(&tot, n) / 10_000.0);
                let s = per_final_affix(c).map_or(0.0, |t| get_attr(&tot, t));
                let v = 1.0 + percent_final_affix(c).map_or(0.0, |w| get_attr(&tot, w) / 10_000.0);
                (o * q + s) * v
            };

            let mut raw_fc = 0.0;
            for &k in &COMBAT_KEY_LIST {
                let raw_val = eval_4layer(k);
                if raw_val != 0.0 {
                    raw_fc += raw_val * (self.combat_weight(k) as f64);
                }
            }
            sum_hero_raw_fc += raw_fc;

            let max_hp = (eval_4layer(1).floor() as i64).max(1);
            let phy_atk = eval_4layer(2).floor() as i64;
            let mag_atk = eval_4layer(3).floor() as i64;
            let gen_atk = eval_4layer(9).floor() as i64;
            let spec_atk = if atk_type == 2 { mag_atk } else { phy_atk };
            let effective_atk = (gen_atk + spec_atk).max(10);
            let pdef = (eval_4layer(4).floor() as i64).max(0);
            let mdef = (eval_4layer(5).floor() as i64).max(0);
            let raw_spd = eval_4layer(10).floor() as i64;
            let speed = if raw_spd > 0 {
                raw_spd
            } else {
                100 + i64::from(quality) * 15 + i64::from(hero.level.max(1)) * 2
            };
            let hit_bonus = (eval_4layer(34) + eval_4layer(81)).floor() as i64;

            *slot_stats.get_mut(idx).unwrap() = Some(HeroCombatStats {
                hid: hero.hid,
                htid: hero.htid,
                slot: (idx + 1) as u8,
                atk_type,
                quality,
                star_lv,
                max_hp,
                phy_atk,
                mag_atk,
                gen_atk,
                effective_atk,
                pdef,
                mdef,
                speed,
                final_dmg: eval_4layer(32).floor() as i64,
                final_avoid: eval_4layer(33).floor() as i64,
                pvp_dmg_bp: eval_4layer(98).floor() as i64,
                pvp_avoid_bp: eval_4layer(99).floor() as i64,
                pve_dmg_bp: eval_4layer(100).floor() as i64,
                pve_avoid_bp: eval_4layer(101).floor() as i64,
                lead: eval_4layer(6).floor() as i64,
                force: eval_4layer(7).floor() as i64,
                intellect: eval_4layer(8).floor() as i64,
                hit: (10_000 + hit_bonus).max(1_000),
                hit_bonus,
                crit: (eval_4layer(35).floor() as i64).max(0),
                parry: (eval_4layer(36).floor() as i64).max(0),
                dodge: (eval_4layer(37).floor() as i64).max(0),
                crit_resist: (eval_4layer(38).floor() as i64).max(0),
                parry_resist: (eval_4layer(39).floor() as i64).max(0),
                parry_undamage_ratio: eval_4layer(40).floor() as i64,
                crit_damage_ratio: eval_4layer(42).floor() as i64,
                final_damage_add: eval_4layer(51).floor() as i64,
                final_undamage_add: eval_4layer(52).floor() as i64,
                new_rage_atk_dmg_add: (eval_4layer(138) + eval_4layer(49)).floor() as i64,
                new_rage_atk_undmg_add: (eval_4layer(139) + eval_4layer(50)).floor() as i64,
                new_com_atk_dmg_add: (eval_4layer(140) + eval_4layer(47)).floor() as i64,
                new_com_atk_undmg_add: (eval_4layer(141) + eval_4layer(48)).floor() as i64,
                angryness_resis: eval_4layer(126).floor() as i64,
                ignore_deduction_blood: eval_4layer(183).floor() as i64,
                immune_ids: Vec::new(),
                raw_fc,
                fight_force: (raw_fc / 10_000.0).floor() as u64,
            });
        }

        let total_raw = sum_hero_raw_fc + god_animal_raw_fc + top_animal_raw_fc;
        SquadCalcOutput {
            slot_stats,
            god_animal_raw_fc,
            top_animal_raw_fc,
            total_fight_force: (total_raw / 10_000.0).floor() as u64,
        }
    }

    /// Looks up a packed `monster.db` + `monster_tmpl` record by 64-bit monster ID.
    pub fn monster_record(&self, monster_id: u64) -> Option<&MonsterCombatRecord> {
        self.monsters
            .binary_search_by_key(&monster_id, |r| r.id)
            .ok()
            .map(|idx| &self.monsters[idx])
    }

    /// Resolves `(monster_id_u64, pos_0_to_5)` for Mainline or Time Machine (`is_tm`) stage/stronghold/floor IDs.
    pub fn resolve_stage_monsters(&self, stage_id: u32, is_tm: bool) -> Vec<(u64, u8)> {
        self.stage_monsters
            .get(&(is_tm, stage_id))
            .cloned()
            .unwrap_or_default()
    }

    /// Returns recommended/gate combat power (`combat` / `recommend_fc` / `pve_fight`) for a stage or tower floor,
    /// falling back to the DB-weighted combat power of the stage's monster squad when DB `recommend_fc` is unset.
    pub fn stage_combat_power(&self, stage_id: u32, is_tm: bool) -> Option<u64> {
        if let Some(&cp) = self.stage_combat.get(&(is_tm, stage_id)).filter(|&&v| v > 0) {
            return Some(cp);
        }
        let mons = self.stage_monsters.get(&(is_tm, stage_id))?;
        let mut raw_fc: f64 = 0.0;
        for &(mid, _) in mons {
            let Some(m) = self.monster_record(mid) else {
                continue;
            };
            raw_fc += (m.max_hp as f64) * (self.combat_weight(1) as f64)
                + (m.melee_atk as f64) * (self.combat_weight(2) as f64)
                + (m.magic_atk as f64) * (self.combat_weight(3) as f64)
                + (m.pdef as f64) * (self.combat_weight(4) as f64)
                + (m.mdef as f64) * (self.combat_weight(5) as f64)
                + (m.gen_atk as f64) * (self.combat_weight(9) as f64)
                + (m.final_dmg as f64) * (self.combat_weight(32) as f64)
                + (m.final_undamage as f64) * (self.combat_weight(33) as f64);
        }
        let fc = (raw_fc / 10_000.0).floor() as u64;
        (fc > 0).then_some(fc)
    }

    /// Returns `oneKeyPassPer` basis-points (e.g. `3000` = +30%) for `timeMachine_dota.db` / `dota.db` floor.
    pub fn dota_one_key_pass_per(&self, _layer_id: u32, is_tm: bool) -> u32 {
        self.dota_one_key_pass_bp[usize::from(is_tm)]
    }

    /// Returns damage channel (`1`=phys, `2`=magic, `3`=heal, `4|5`=buff) for `skill_id` from `skill.db`.
    pub fn skill_channel(&self, skill_id: u32) -> u8 {
        self.skill_channels
            .binary_search_by_key(&skill_id, |&(id, _)| id)
            .ok()
            .map_or(1, |idx| self.skill_channels[idx].1)
    }

    /// Returns `(base_attrs_override, fighting_range_pct)` for `devil.db` / `soaring.db` dynamic monsters.
    pub fn devil_soaring_scale(&self, copy_id: u32, is_soaring: bool) -> Option<(Vec<(u16, i64)>, u32)> {
        self.devil_soaring_scales.get(&(is_soaring, copy_id)).cloned()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn authentic_game_db_matches_client_4layer_fight_force_matrix() {
        let db = AuthenticGameDb::global();
        // Verify 25 canonical combat_multi weights
        assert_eq!(db.combat_weight(1), 10_000);
        assert_eq!(db.combat_weight(9), 100_000);
        assert_eq!(db.combat_weight(4), 50_000);
        assert_eq!(db.combat_weight(5), 50_000);
        assert_eq!(db.combat_weight(170), 1_000_000);

        // TM01: Lv.1 Protagonist (950 LC) + Lv.1 Sima Yi 102 (6,300 LC) = 7,250 LC
        let mut tm_squad = SquadCalcInput { is_tm: true, ..SquadCalcInput::default() };
        tm_squad.slots[0] = Some(HeroCalcInput::basic(10_000_001, 1, 1));
        tm_squad.slots[1] = Some(HeroCalcInput::basic(10_000_002, 102, 1));
        let tm_out = db.compute_squad(&tm_squad);
        assert_eq!(tm_out.slot_stats[0].as_ref().unwrap().fight_force, 950);
        assert_eq!(tm_out.slot_stats[1].as_ref().unwrap().fight_force, 6_300);
        assert_eq!(tm_out.total_fight_force, 7_250);

        // Protagonist Lv.10 = 1,580 LC; Lv.200 = 14,880 LC (+13,300 LC)
        let mut p10 = HeroCalcInput::basic(10_000_001, 1, 10);
        assert_eq!(db.compute_single_hero(&p10, false).fight_force, 1_580);
        p10.level = 200;
        let base_lv200 = db.compute_single_hero(&p10, false);
        assert_eq!(base_lv200.fight_force, 14_880);

        // M05: Equip Blue Weapon 113001 (activates union 1021 +15% ATK -> +1,645 LC)
        p10.arms.push(EquippedItemInput { subslot: 1, ..EquippedItemInput::new(113_001, 1, 0) });
        let after_blue = db.compute_single_hero(&p10, false);
        assert_eq!(after_blue.fight_force - base_lv200.fight_force, 1_645);

        // M06: Swap to Iron-Gold/Gild-Gold Weapon 169101 -> delta = +4,017,955 LC (> 4,000,000 LC!)
        p10.arms[0] = EquippedItemInput { subslot: 1, ..EquippedItemInput::new(169_101, 1, 0) };
        let after_169101 = db.compute_single_hero(&p10, false);
        assert!(after_169101.fight_force - base_lv200.fight_force > 4_000_000);
        assert_eq!(after_169101.pdef - base_lv200.pdef, 800_000);

        // M07..M13: Reinforce weapon (+480 LC), equip/reinforce/refine treasure 185001,
        // evolve +1 (+1,726 LC), and upgrade hero_star_pos 0 -> 1 (+102 LC)!
        p10.arms[0].reinforce_level = 2;
        let after_reinf = db.compute_single_hero(&p10, false);
        assert_eq!(after_reinf.fight_force - after_169101.fight_force, 480);

        p10.arms.push(EquippedItemInput { subslot: 5, ..EquippedItemInput::new(185_001, 5, 1) });
        let before_evolve = db.compute_single_hero(&p10, false);
        p10.evolve_level = 1;
        let after_evolve = db.compute_single_hero(&p10, false);
        assert_eq!(after_evolve.fight_force - before_evolve.fight_force, 1_726);

        p10.hero_star_pos = 1;
        let after_star_pos = db.compute_single_hero(&p10, false);
        assert_eq!(after_star_pos.fight_force - after_evolve.fight_force, 102);
    }

    #[test]
    fn monster_db_sanitization_and_u64_inheritance_rules() {
        let db = AuthenticGameDb::global();
        // Dummy placeholder 20000000 is excluded -> 47,922 - 1 = 47,921 monsters
        assert_eq!(db.monsters.len(), 47_921);
        assert!(db.monster_record(20_000_000).is_none());

        // 1. Row > u32::MAX (`10001010101`, `actMonsterNian.db`) + 241 total u64 rows > u32::MAX
        let u64_count = db.monsters.iter().filter(|m| m.id > u64::from(u32::MAX)).count();
        assert_eq!(u64_count, 241);
        let nian = db.monster_record(10_001_010_101).expect("u64 monster 10001010101");
        assert_eq!(nian.prototype_id, 7003);
        assert_eq!((nian.com_atk, nian.angry_atk), (20_003_102, 20_003_101));
        assert_eq!(nian.max_hp, 3_802);
        assert_eq!(nian.gen_atk, 422);
        assert_eq!(
            crate::resolve_unit_or_monster_battle_skills_u64(10_001_010_101),
            (20_003_102, 20_003_101)
        );
        let nian_stage = db.resolve_stage_monsters(1_000_101, false);
        assert_eq!(nian_stage.len(), 6);
        assert_eq!(nian_stage[0], (10_001_010_101, 0));

        // 2. Rule (a): BabelTower `80000001` split 3-tuple `[27, 10034, 3911]` -> `27 -> 100`, `34 -> 3911` (+ herogifts)
        let babel1 = db.monster_record(80_000_001).expect("BabelTower 80000001");
        assert_eq!(babel1.init_rage, 100);
        assert_eq!(babel1.max_rage, 100);
        assert_eq!(babel1.max_hp, 484_446);
        assert_eq!(babel1.gen_atk, 36_456);
        // Base `3911` from split tuple + `4950` from `mt[1076]` `gift_type == 1` gifts (`101201`, `101204`, `101206`)
        assert_eq!(babel1.hit_bonus, 8_861);
        assert_eq!(babel1.new_com_atk_dmg_add, 1_480);
        assert_eq!(babel1.new_rage_atk_dmg_add, 300);

        // 3. Rule (b): PassCity `14010112` null `[27, None]` skip preserves template default `27 -> 0`
        let pass_city = db.monster_record(14_010_112).expect("PassCity 14010112");
        assert_eq!(pass_city.init_rage, 0);
        assert_eq!(pass_city.max_rage, 100);
        assert_eq!(pass_city.pdef, 3_584);
        assert_eq!(pass_city.mdef, 3_584);

        // 4. Rule (c): Ordered duplicate affix override (`600101` CleanBattleBoss: `[5, 999999999]` -> `[5, 666666]`)
        let clean_boss = db.monster_record(600_101).expect("CleanBattleBoss 600101");
        assert_eq!(clean_boss.max_hp, 900_000_000_000);
        assert_eq!(clean_boss.pdef, 999_999_999);
        assert_eq!(clean_boss.mdef, 666_666);
        assert_eq!(clean_boss.ignore_deduction_blood, 9_900);

        // 5. Rule (d): Dynamic placeholders (`Rebel`, `Devil`, `Soaring`) & `devil_soaring_scale`
        assert_eq!(db.monster_record(16_010_111).unwrap().dynamic_kind, 1);
        assert_eq!(db.monster_record(180_000_101).unwrap().dynamic_kind, 2);
        assert_eq!(db.monster_record(190_000_101).unwrap().dynamic_kind, 3);

        let (devil1_attrs, devil1_fr) = db.devil_soaring_scale(1, false).expect("devil copy 1");
        assert!(!devil1_attrs.is_empty());
        assert_eq!(devil1_fr, 0);
        let (devil3_attrs, devil3_fr) = db.devil_soaring_scale(3, false).expect("devil copy 3");
        assert!(devil3_attrs.is_empty());
        assert_eq!(devil3_fr, 6_500);
        let (_, soar9_fr) = db.devil_soaring_scale(9, true).expect("soaring copy 9");
        assert_eq!(soar9_fr, 9_000);

        // 6. Skill channels & Boss immunities
        assert_eq!(db.skill_channel(41), 1);
        assert_eq!(db.skill_channel(42), 2);
        assert_eq!(db.skill_channel(42_601), 3);
        assert_eq!(db.skill_channel(42_602), 5);
        let boss_imm = db.monster_record(10_981_015).expect("boss with immune gift 600001");
        assert!(!boss_imm.immune_ids.is_empty());
    }

    #[test]
    fn tm_4tier_and_mainline_stage_monster_resolution() {
        let db = AuthenticGameDb::global();

        // Tier (3): TM Dota Normal Floor 111 (`10111 -> 38120111..38120116`: 124,360,752 HP, 4,981,118 ATK, 642,473 DEF)
        let tm_10111 = db.resolve_stage_monsters(10_111, true);
        let expected_10111: Vec<(u64, u8)> = (1..=6).map(|s| (38_120_110 + u64::from(s), s - 1)).collect();
        assert_eq!(tm_10111, expected_10111);
        for &(mid, _) in &tm_10111 {
            let rec = db.monster_record(mid).expect("3812011x monster");
            assert_eq!(rec.max_hp, 124_360_752);
            assert_eq!(rec.gen_atk, 4_981_118);
            assert_eq!(rec.pdef, 642_473);
            assert_eq!(rec.mdef, 642_473);
        }
        assert_eq!(db.stage_combat_power(10_111, true), Some(290_108_052));

        // Mainline Dota `10111` resolves distinctly (`18120111..18120116`) without TM collision
        let main_10111 = db.resolve_stage_monsters(10_111, false);
        assert_eq!(main_10111[0].0, 18_120_111);

        // Tier (1): TM Dota Normal Floor 121 (`10121 -> 38130111..38130116`) & Floor 310 (`10310`)
        let tm_10121 = db.resolve_stage_monsters(10_121, true);
        let expected_10121: Vec<(u64, u8)> = (1..=6).map(|s| (38_130_110 + u64::from(s), s - 1)).collect();
        assert_eq!(tm_10121, expected_10121);
        assert_eq!(db.stage_combat_power(10_121, true), Some(668_632_014));
        let tm_10310 = db.resolve_stage_monsters(10_310, true);
        assert_eq!(tm_10310.len(), 6);
        assert_eq!(tm_10310[0], (38_149_011, 0));

        // Tier (2): TM Dota Purgatory Floor 1 (`30001 -> 30000001..30000006`)
        let tm_30001 = db.resolve_stage_monsters(30_001, true);
        let expected_30001: Vec<(u64, u8)> = (1..=6).map(|s| (30_000_000 + u64::from(s), s - 1)).collect();
        assert_eq!(tm_30001, expected_30001);
        assert!(db.stage_combat_power(30_001, true).is_some_and(|fc| fc > 0));

        // Tier (4): TM Elite Copy `200101` fallback to `team.db` (`3->0, 6->1, 9->2, 2->3, 5->4, 8->5`)
        let tm_200101 = db.resolve_stage_monsters(200_101, true);
        let expected_200101: Vec<(u64, u8)> = (1..=6).map(|s| (20_010_110 + u64::from(s), s - 1)).collect();
        assert_eq!(tm_200101, expected_200101);
        assert_eq!(db.stage_combat_power(200_101, true), Some(2_000));

        // Mainline Copy `100101`, BabelTower floor `1`, and `dota_one_key_pass_per`
        assert_eq!(db.resolve_stage_monsters(100_101, false), vec![(10_010_112, 1), (10_010_115, 4)]);
        assert_eq!(db.stage_combat_power(100_101, false), Some(1_000));
        assert_eq!(db.resolve_stage_monsters(1, false).len(), 6);
        assert_eq!(db.stage_combat_power(1, false), Some(3_780_000));
        assert_eq!(db.dota_one_key_pass_per(1, true), 3_000);
        assert_eq!(db.dota_one_key_pass_per(121, false), 3_000);
        assert_eq!(db.stage_combat_power(999_999_999, false), None);
    }
}
