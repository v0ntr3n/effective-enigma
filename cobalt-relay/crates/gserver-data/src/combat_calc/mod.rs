//! Authentic DB-backed 4-layer hero attribute, fight force (`fc`), and monster/stage combat database (`AttrCalculateUtil.lua` / `MonsterReader.lua`).

mod calculator;
mod loader;
mod monsters;
#[cfg(test)]
mod tests;

use std::collections::BTreeMap;
use std::sync::{OnceLock, RwLock};

/// Canonical 25 attribute affix IDs summed by `AttrCalculateUtil.key_list` when computing `fc`.
pub const COMBAT_KEY_LIST: [u16; 25] = [
    1, 2, 3, 4, 5, 9, 32, 33, 55, 56, 94, 95, 96, 97, 98, 99, 100, 101, 170, 171, 175, 176, 177,
    178, 179,
];

const ATTR_INLINE_CAP: usize = 320;
const MAX_SQUAD_CACHE_ENTRIES: usize = 8_192;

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

#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct SquadCalcInput {
    pub is_tm: bool,
    pub slots: [Option<HeroCalcInput>; 6],
    pub partner_htids: Vec<u32>,
    pub buddies: Vec<(u8, HeroCalcInput, u32)>,
    pub god_animals: Vec<EquippedItemInput>,
    pub top_animals: Vec<EquippedItemInput>,
    pub fashions: Vec<(u32, u32)>,
    pub astrolabe_max_node: u32,
    pub extra_team_attrs: Vec<(u16, i64)>,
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

/// Zero-heap-allocation stack attribute accumulator for affix IDs `1..320`,
/// with automatic `BTreeMap` fallback if an affix ID `>= 320` ever appears.
#[derive(Clone)]
struct AttrMap {
    inline: [f64; ATTR_INLINE_CAP],
    max_inline: u16,
    overflow: Option<BTreeMap<u16, f64>>,
}

pub type LvUpMasterTierList = Vec<(u32, Vec<(u16, i64)>)>;
pub type DevilSoaringScaleEntry = (Vec<(u16, i64)>, u32);

/// Global singleton DB-authentic combat & fight-force calculator (`OnceLock`).
pub struct AuthenticGameDb {
    pub combat_multi: BTreeMap<u16, i64>,
    combat_weights: [i64; ATTR_INLINE_CAP],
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

    #[inline]
    pub fn combat_weight(&self, affix_id: u16) -> i64 {
        let idx = usize::from(affix_id);
        if idx < ATTR_INLINE_CAP {
            self.combat_weights[idx]
        } else {
            self.combat_multi.get(&affix_id).copied().unwrap_or(0)
        }
    }
}
