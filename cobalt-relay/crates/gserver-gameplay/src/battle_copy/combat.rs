use std::collections::{BTreeMap, HashMap};
use std::io::{Read, Write};
use std::sync::OnceLock;

use flate2::read::ZlibDecoder;
use flate2::write::ZlibEncoder;
use flate2::Compression;

use crate::mail::RewardEntry;
use crate::player::{HeroInstance, PlayerState};
use crate::protocol::{decode_amf3, encode_amf3, DtoValue};

pub const DUMMY_MONSTER_ID: u64 = 20_000_000;

pub const fn is_dummy_monster_id(id: u64) -> bool {
    id == 0 || id == DUMMY_MONSTER_ID
}

pub trait IntoMonsterHtid {
    fn into_monster_htid(self) -> u64;
}

impl IntoMonsterHtid for u64 {
    fn into_monster_htid(self) -> u64 { self }
}
impl IntoMonsterHtid for u32 {
    fn into_monster_htid(self) -> u64 { u64::from(self) }
}
impl IntoMonsterHtid for u16 {
    fn into_monster_htid(self) -> u64 { u64::from(self) }
}
impl IntoMonsterHtid for u8 {
    fn into_monster_htid(self) -> u64 { u64::from(self) }
}
impl IntoMonsterHtid for usize {
    fn into_monster_htid(self) -> u64 { self as u64 }
}
impl IntoMonsterHtid for i32 {
    fn into_monster_htid(self) -> u64 { self.max(0) as u64 }
}
impl IntoMonsterHtid for i64 {
    fn into_monster_htid(self) -> u64 { self.max(0) as u64 }
}

fn compress_zlib_bytes(raw: &[u8]) -> Vec<u8> {
    let mut enc = ZlibEncoder::new(Vec::with_capacity(raw.len() + 32), Compression::default());
    enc.write_all(raw).expect("zlib compress");
    enc.finish().expect("zlib finish")
}

pub fn encode_zlib_amf3(val: &DtoValue) -> Vec<u8> {
    let raw = encode_amf3(val);
    compress_zlib_bytes(&raw)
}

pub fn decode_zlib_amf3(blob: &[u8]) -> Result<DtoValue, &'static str> {
    let mut raw = Vec::with_capacity(blob.len().saturating_mul(2));
    ZlibDecoder::new(blob).read_to_end(&mut raw).map_err(|_| "zlib_decompress_failed")?;
    decode_amf3(&raw).map_err(|_| "amf3_decode_failed")
}

pub const VALID_MONSTER_HTIDS: &[u32] = &[
    1_010_111, 1_010_113, 1_010_115, 1_010_117, 1_010_119,
    1_020_111, 1_020_113, 1_020_115, 1_030_111, 1_030_113,
    1_040_111, 1_040_113, 1_050_111, 1_050_113,
    100_001, 100_002, 100_003, 100_004, 500_101, 600_101,
];

pub(super) fn is_valid_hero_template_id(htid: u32) -> bool {
    htid > 0
        && htid <= 20_000
        && (gserver_data::hero_skill_entry_by_htid(htid).is_some()
            || gserver_data::find_inherited_tier_skill_entry(htid).is_some())
}

pub(super) static STAGE_MONSTERS_TABLE: OnceLock<HashMap<u32, Vec<(u64, u32)>>> = OnceLock::new();

pub(super) fn stage_monsters_table() -> &'static HashMap<u32, Vec<(u64, u32)>> {
    STAGE_MONSTERS_TABLE.get_or_init(|| {
        let mut map = HashMap::with_capacity(4800);
        for line in crate::decode_zlib_str(include_bytes!("../data/stage_monsters.tsv.zlib")).lines() {
            let Some((sid_str, units_str)) = line.split_once('\t') else { continue; };
            let Ok(sid) = sid_str.trim().parse::<u32>() else { continue; };
            let mut units = Vec::with_capacity(6);
            for p in units_str.split(',') {
                let Some((h, pos_s)) = p.split_once(':') else { continue; };
                let (Ok(mid), Ok(pos)) = (h.parse::<u64>(), pos_s.parse::<u32>()) else { continue; };
                if !is_dummy_monster_id(mid) {
                    units.push((mid, pos));
                }
            }
            if !units.is_empty() {
                map.insert(sid, units);
            }
        }
        map
    })
}

pub fn stage_monster_htids(copy_id: u32) -> (u32, u32) {
    if let Some(entries) = stage_monsters_table().get(&copy_id) {
        let mut valid_iter = entries
            .iter()
            .filter_map(|&(m, _)| u32::try_from(m).ok())
            .filter(|&m| !is_dummy_monster_id(u64::from(m)));
        if let Some(first) = valid_iter.next() {
            return (first, valid_iter.next().unwrap_or(first));
        }
    }
    match copy_id {
        100_001 => (100_001, 100_002),
        100_101 => (10_010_112, 10_010_115),
        100_102 => (10_010_212, 10_010_215),
        100_103 => (1_030_111, 1_030_113),
        100_105 => (1_050_111, 1_050_113),
        100_106 => (1_040_111, 1_040_113),
        _ => {
            let i1 = (copy_id as usize) % VALID_MONSTER_HTIDS.len();
            (VALID_MONSTER_HTIDS[i1], VALID_MONSTER_HTIDS[(i1 + 1) % VALID_MONSTER_HTIDS.len()])
        }
    }
}

pub fn build_stage_team2(copy_id: u32, hid_base: u64, monster_lv: u32) -> Vec<CombatUnit> {
    build_stage_team2_ext(copy_id, false, hid_base, monster_lv)
}

pub fn build_stage_team2_ext(copy_id: u32, is_tm: bool, hid_base: u64, monster_lv: u32) -> Vec<CombatUnit> {
    let raw_db_monsters = gserver_data::AuthenticGameDb::global().resolve_stage_monsters(copy_id, is_tm);
    if !raw_db_monsters.is_empty() {
        let mut units = Vec::with_capacity(raw_db_monsters.len());
        for (mid, pos) in raw_db_monsters {
            if !is_dummy_monster_id(mid) {
                let idx = units.len() as u64;
                units.push(CombatUnit::monster(hid_base + idx, mid, u32::from(pos), monster_lv));
            }
        }
        if !units.is_empty() {
            return units;
        }
    }
    if let Some(entries) = stage_monsters_table().get(&copy_id) {
        let mut units = Vec::with_capacity(entries.len());
        for &(htid, pos) in entries {
            if !is_dummy_monster_id(htid) {
                let idx = units.len() as u64;
                units.push(CombatUnit::monster(hid_base + idx, htid, pos, monster_lv));
            }
        }
        if !units.is_empty() {
            return units;
        }
    }
    let (m1, m2) = stage_monster_htids(copy_id);
    vec![
        CombatUnit::monster(hid_base, m1, 0, monster_lv),
        CombatUnit::monster(hid_base + 1, m2, 1, monster_lv),
    ]
}

pub fn authentic_triples_to_rewards(triples: &[gserver_data::AuthenticRewardTriple]) -> Vec<RewardEntry> {
    let mut out = Vec::with_capacity(triples.len());
    for t in triples {
        if t.qty == 0 {
            continue;
        }
        let q32 = t.qty.min(u32::MAX as u64) as u32;
        let qi64 = t.qty.min(i64::MAX as u64) as i64;
        match t.rtype {
            1 => out.push(RewardEntry::Copper(qi64)),
            2 => out.push(RewardEntry::Gold(qi64)),
            4 if t.id > 0 => out.push(RewardEntry::Item { tid: t.id, qty: q32 }),
            5 if t.id > 0 => out.push(RewardEntry::Hero { htid: t.id, count: q32 }),
            6 | 8 | 9 => out.push(RewardEntry::ArenaCoin(t.qty)),
            7 | 15 => out.push(RewardEntry::HeroSoul(t.qty)),
            10 if t.id == 0 => out.push(RewardEntry::TowerCoin(t.qty)),
            10 => out.push(RewardEntry::Hero { htid: t.id, count: q32 }),
            201 => out.push(RewardEntry::TmTreasureCoin(t.qty)),
            _ => {}
        }
    }
    out
}

pub fn build_authentic_mode_team2(
    monsters: &[(u32, u8)],
    hid_base: u64,
    monster_lv: u32,
    fallback_htid: u32,
) -> Vec<CombatUnit> {
    let eff_lv = monster_lv.max(1);
    let mut units = Vec::with_capacity(monsters.len().max(1));
    for &(mid, pos) in monsters {
        let mid64 = u64::from(mid);
        if !is_dummy_monster_id(mid64) {
            let idx = units.len() as u64;
            units.push(CombatUnit::monster(hid_base + idx, mid64, u32::from(pos), eff_lv));
        }
    }
    if !units.is_empty() {
        return units;
    }
    let fb = if is_dummy_monster_id(u64::from(fallback_htid)) { 1_010_111 } else { fallback_htid };
    units.push(CombatUnit::monster(hid_base, fb, 0, eff_lv));
    units
}

fn default_devil_soaring_scale(copy_id: u32) -> (Vec<(u16, i64)>, u32) {
    match copy_id {
        1 => (vec![(1, 1_500), (9, 300), (4, 300), (5, 300)], 0),
        2 => (vec![(1, 2_000), (9, 400), (4, 400), (5, 400)], 0),
        3 => (Vec::new(), 6_500),
        4 => (vec![(1, 2_500), (9, 500), (4, 500), (5, 500)], 0),
        5 => (vec![(1, 3_000), (9, 600), (4, 600), (5, 600)], 0),
        6 => (Vec::new(), 7_500),
        7 => (vec![(1, 4_000), (9, 700), (4, 700), (5, 700)], 0),
        8 => (vec![(1, 5_000), (9, 800), (4, 800), (5, 800)], 0),
        9 => (Vec::new(), 9_000),
        _ => (vec![(1, 6_000), (9, 600), (4, 1_000), (5, 1_000)], 0),
    }
}

pub fn build_devil_soaring_team2(
    copy_id: u32,
    is_soaring: bool,
    team1: &[CombatUnit],
    hid_base: u64,
    fallback_htid: u64,
) -> Vec<CombatUnit> {
    let db = gserver_data::AuthenticGameDb::global();
    let (base_attrs, fighting_range) = db
        .devil_soaring_scale(copy_id, is_soaring)
        .unwrap_or_else(|| default_devil_soaring_scale(copy_id));

    let mode_key = if is_soaring { "soaring" } else { "devil" };
    let mode_monsters: Vec<(u64, u8)> = gserver_data::authentic_mode(mode_key, copy_id)
        .map(|r| {
            let mut m_out = Vec::with_capacity(r.monsters.len());
            for &(m, p) in &r.monsters {
                let m64 = u64::from(m);
                if !is_dummy_monster_id(m64) {
                    m_out.push((m64, p));
                }
            }
            m_out
        })
        .unwrap_or_default();

    if fighting_range > 0 && !team1.is_empty() {
        let ratio_bp: i128 = if fighting_range <= 300 {
            i128::from(fighting_range) * 100
        } else {
            i128::from(fighting_range)
        };
        let scale_stat = |v: i64, floor: i64| -> i64 {
            (((i128::from(v) * ratio_bp) / 10_000) as i64).max(floor)
        };
        let mut mirrored_team = Vec::with_capacity(team1.len());
        for (idx, src) in team1.iter().enumerate() {
            let mut mirrored = src.clone();
            mirrored.hid = hid_base + idx as u64;
            if let Some(&(m_htid, m_pos)) = mode_monsters.get(idx) {
                mirrored.htid = m_htid;
                mirrored.position = u32::from(m_pos).min(5);
            }
            mirrored.max_hp = scale_stat(src.max_hp, 100);
            mirrored.cur_hp = mirrored.max_hp;
            mirrored.melee_atk = scale_stat(src.melee_atk, 0);
            mirrored.magic_atk = scale_stat(src.magic_atk, 0);
            mirrored.gen_atk = scale_stat(src.gen_atk, 0);
            mirrored.atk = scale_stat(src.atk, 10);
            mirrored.pdef = scale_stat(src.pdef, 0);
            mirrored.mdef = scale_stat(src.mdef, 0);
            mirrored.lead = scale_stat(src.lead, 1);
            mirrored.force = scale_stat(src.force, 1);
            mirrored.intellect = scale_stat(src.intellect, 1);
            mirrored.damage_dealt = 0;
            mirrored.damage_taken = 0;
            mirrored.cure_done = 0;
            mirrored.kills = 0;
            mirrored_team.push(mirrored);
        }
        return mirrored_team;
    }

    let mut units: Vec<CombatUnit> = if !mode_monsters.is_empty() {
        let mut out = Vec::with_capacity(mode_monsters.len());
        for (idx, &(mid, pos)) in mode_monsters.iter().enumerate() {
            out.push(CombatUnit::monster(hid_base + idx as u64, mid, u32::from(pos), copy_id * 10));
        }
        out
    } else {
        let default_dyn_id = if is_soaring {
            190_000_000 + u64::from(copy_id.min(7)) * 100 + 5
        } else {
            180_000_000 + u64::from(copy_id.min(7)) * 100 + 5
        };
        let fb = if is_dummy_monster_id(fallback_htid) { default_dyn_id } else { fallback_htid };
        vec![CombatUnit::monster(hid_base, fb, 0, copy_id * 10)]
    };

    if !base_attrs.is_empty() {
        for u in &mut units {
            let is_dyn = is_devil_or_soaring_dynamic_id(u.htid) || u.max_hp <= 10;
            if is_dyn {
                u.apply_base_attr_overrides(&base_attrs);
            }
        }
    }
    units
}

pub const fn is_rebel_dynamic_id(htid: u64) -> bool {
    htid >= 16_010_111 && htid <= 16_480_115
}

pub const fn is_devil_or_soaring_dynamic_id(htid: u64) -> bool {
    (htid >= 180_000_101 && htid <= 180_000_706) || (htid >= 190_000_101 && htid <= 190_000_706)
}

pub fn build_scaled_guard_team(
    base_hid: u64,
    lead_htid: u32,
    level: u32,
    target_fight_force: u64,
) -> Vec<CombatUnit> {
    let safe_htid = if is_valid_hero_template_id(lead_htid) { lead_htid } else { 310 };
    let mut unit = CombatUnit::monster(base_hid, safe_htid, 0, level.max(1));
    let db = gserver_data::AuthenticGameDb::global();
    let intrinsic_fc = db
        .hero_row(safe_htid, false)
        .map(|_| {
            db.compute_single_hero(&gserver_data::HeroCalcInput::basic(base_hid, safe_htid, level.max(1)), false)
                .fight_force
        })
        .unwrap_or_else(|| {
            (unit.max_hp.max(1) + unit.atk.max(1) * 10 + (unit.pdef.max(0) + unit.mdef.max(0)) * 5) as u64
        })
        .max(100);
    let target_fc = target_fight_force.max(100);
    let scale = |v: i64, min_v: i64| -> i64 {
        (((i128::from(v) * i128::from(target_fc)) / i128::from(intrinsic_fc)) as i64).max(min_v)
    };
    unit.max_hp = scale(unit.max_hp, 50);
    unit.cur_hp = unit.max_hp;
    unit.melee_atk = scale(unit.melee_atk, 0);
    unit.magic_atk = scale(unit.magic_atk, 0);
    unit.gen_atk = scale(unit.gen_atk, 0);
    unit.atk = scale(unit.atk, 10);
    if unit.melee_atk == 0 && unit.magic_atk == 0 && unit.gen_atk == 0 {
        unit.gen_atk = unit.atk;
    }
    unit.pdef = scale(unit.pdef, 0);
    unit.mdef = scale(unit.mdef, 0);
    vec![unit]
}

pub fn build_authentic_stage_drops(copy_id: u32, is_tm: bool, player_level: u32, seed: u64) -> Vec<RewardEntry> {
    let stage_idx = (copy_id % 100).max(1);
    let lv = player_level.max(1);
    if let Some(st) = gserver_data::authentic_stage(copy_id, is_tm) {
        let copper = i64::from(st.copper_base).saturating_add(i64::from(st.copper_lv).saturating_mul(i64::from(lv))).max(1_500);
        let mut drops = Vec::with_capacity(6);
        drops.push(RewardEntry::Copper(copper));
        drops.push(RewardEntry::HeroSoul(50 + u64::from(stage_idx) * 10));
        let mut added_tid = None;
        if !st.drop_hero_equip.is_empty() {
            let tid = st.drop_hero_equip[(seed as usize) % st.drop_hero_equip.len()];
            drops.push(RewardEntry::Item { tid, qty: 1 });
            added_tid = Some(tid);
        }
        let pick_idx = (seed.wrapping_mul(7).wrapping_add(1)) as usize;
        if !st.show_loops.is_empty() {
            if is_tm {
                let mut granted_chest = false;
                let mut mat_count = 0usize;
                for &tid in &st.show_loops {
                    if matches!(tid, 19_178..=19_181) {
                        drops.push(RewardEntry::Item { tid, qty: 1 });
                        granted_chest = true;
                    } else if Some(tid) != added_tid {
                        mat_count += 1;
                    }
                }
                if mat_count > 0 {
                    let chosen = st
                        .show_loops
                        .iter()
                        .copied()
                        .filter(|&tid| !matches!(tid, 19_178..=19_181) && Some(tid) != added_tid)
                        .nth(pick_idx % mat_count)
                        .unwrap_or(st.show_loops[0]);
                    drops.push(RewardEntry::Item { tid: chosen, qty: 1 });
                } else if !granted_chest {
                    drops.push(RewardEntry::Item { tid: st.show_loops[pick_idx % st.show_loops.len()], qty: 1 });
                }
            } else {
                let cand_count = st.show_loops.iter().filter(|&&tid| Some(tid) != added_tid).count();
                let tid = if cand_count == 0 {
                    st.show_loops[pick_idx % st.show_loops.len()]
                } else {
                    st.show_loops
                        .iter()
                        .copied()
                        .filter(|&t| Some(t) != added_tid)
                        .nth(pick_idx % cand_count)
                        .unwrap_or(st.show_loops[0])
                };
                drops.push(RewardEntry::Item { tid, qty: 1 });
            }
        } else if added_tid.is_none() {
            drops.push(RewardEntry::Item { tid: 17002, qty: 1 });
        }
        return drops;
    }
    vec![
        RewardEntry::Copper(1_500 + i64::from(stage_idx) * 250),
        RewardEntry::HeroSoul(50 + u64::from(stage_idx) * 10),
        RewardEntry::Item { tid: 17002, qty: 1 },
    ]
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CombatUnit {
    pub hid: u64,
    pub htid: u64,
    pub prototype_id: u32,
    pub is_protagonist: bool,
    pub position: u32,
    pub level: u32,
    pub country: u32,
    pub dress_id: u32,
    pub star_lv: u32,
    pub evolve_level: u32,
    pub awake_rank: u32,
    pub awake_level: u32,
    pub atk_type: u8,
    pub max_hp: i64,
    pub cur_hp: i64,
    pub atk: i64,
    pub melee_atk: i64,
    pub magic_atk: i64,
    pub gen_atk: i64,
    pub pdef: i64,
    pub mdef: i64,
    pub lead: i64,
    pub force: i64,
    pub intellect: i64,
    pub speed: i64,
    pub final_dmg: i64,
    pub final_avoid: i64,
    pub hit: i64,
    pub hit_bonus: i64,
    pub crit: i64,
    pub parry: i64,
    pub dodge: i64,
    pub crit_resist: i64,
    pub parry_resist: i64,
    pub parry_undamage_ratio: i64,
    pub crit_damage_ratio: i64,
    pub final_damage_add: i64,
    pub final_undamage_add: i64,
    pub pvp_dmg_bp: i64,
    pub pvp_avoid_bp: i64,
    pub pve_dmg_bp: i64,
    pub pve_avoid_bp: i64,
    pub angryness_resis: i64,
    pub new_rage_atk_dmg_add: i64,
    pub new_rage_atk_undmg_add: i64,
    pub new_com_atk_dmg_add: i64,
    pub new_com_atk_undmg_add: i64,
    pub ignore_deduction_blood: i64,
    pub immune_ids: Vec<u32>,
    pub cur_rage: i32,
    pub max_rage: i32,
    pub rage_cost: i32,
    pub normal_skill_id: u32,
    pub rage_skill_id: u32,
    pub damage_dealt: i64,
    pub damage_taken: i64,
    pub cure_done: i64,
    pub kills: u32,
}

impl CombatUnit {
    pub fn from_hero(hero: &HeroInstance, position: u32) -> Self {
        Self::from_hero_with_level_override(hero, hero.level, position)
    }

    fn from_hero_with_level_override(hero: &HeroInstance, effective_level: u32, position: u32) -> Self {
        let mut calc_in = hero.to_calc_input();
        calc_in.level = effective_level.max(1);
        let mut st = gserver_data::AuthenticGameDb::global().compute_single_hero(&calc_in, false);
        let immune_ids = std::mem::take(&mut st.immune_ids);
        Self::from_hero_parts(hero, effective_level, &st, immune_ids, position)
    }

    pub fn from_hero_with_stats(
        hero: &HeroInstance,
        st: &gserver_data::HeroCombatStats,
        position: u32,
    ) -> Self {
        Self::from_hero_parts(hero, hero.level, st, st.immune_ids.clone(), position)
    }

    fn from_hero_parts(
        hero: &HeroInstance,
        effective_level: u32,
        st: &gserver_data::HeroCombatStats,
        immune_ids: Vec<u32>,
        position: u32,
    ) -> Self {
        let safe_htid = if is_valid_hero_template_id(hero.htid) || hero.htid > 20_000 { hero.htid } else { 1 };
        let canonical = gserver_data::resolve_hero_battle_skills_with_awake(safe_htid, hero.awake_rank);
        let stale = hero.normal_skill_id == gserver_data::FALLBACK_NORMAL_SKILL_ID
            && hero.rage_skill_id == gserver_data::FALLBACK_RAGE_SKILL_ID
            && !canonical.used_any_fallback();
        let pick = |sid, def| if !stale && sid > 0 && gserver_data::is_validated_skill_id(sid) { sid } else { def };
        let max_hp = st.max_hp.max(1);
        let cur_hp = if hero.cur_hp <= 0 {
            0
        } else if hero.cur_hp < hero.max_hp {
            ((i128::from(hero.cur_hp) * i128::from(max_hp)) / i128::from(hero.max_hp.max(1))) as i64
        } else {
            max_hp
        }
        .clamp(1, max_hp);
        let manual_atk_bonus = (hero.atk - st.effective_atk).max(0);
        let gen_atk = st.gen_atk + manual_atk_bonus;
        let effective_atk = st.effective_atk.max(10) + manual_atk_bonus;
        Self {
            hid: hero.hid,
            htid: u64::from(safe_htid),
            prototype_id: safe_htid,
            is_protagonist: gserver_data::is_protagonist_htid(safe_htid),
            position: position.min(5),
            level: effective_level.max(1),
            country: hero.country.clamp(1, 4),
            dress_id: hero.dress_id,
            star_lv: u32::from(st.star_lv).max(hero.quality.max(1)),
            evolve_level: hero.evolve_level,
            awake_rank: hero.awake_rank,
            awake_level: hero.awake_level,
            atk_type: st.atk_type,
            max_hp,
            cur_hp,
            atk: effective_atk,
            melee_atk: st.phy_atk,
            magic_atk: st.mag_atk,
            gen_atk,
            pdef: st.pdef.max(0),
            mdef: st.mdef.max(0),
            lead: st.lead.max(1),
            force: st.force.max(1),
            intellect: st.intellect.max(1),
            speed: st.speed.max(1),
            final_dmg: st.final_dmg,
            final_avoid: st.final_avoid,
            hit: st.hit.max(1_000),
            hit_bonus: st.hit_bonus,
            crit: st.crit.max(0),
            parry: st.parry.max(0),
            dodge: st.dodge.max(0),
            crit_resist: st.crit_resist.max(0),
            parry_resist: st.parry_resist.max(0),
            parry_undamage_ratio: if st.parry_undamage_ratio > 0 { st.parry_undamage_ratio } else { 5_000 },
            crit_damage_ratio: if st.crit_damage_ratio > 0 { st.crit_damage_ratio } else { 5_000 },
            final_damage_add: st.final_damage_add,
            final_undamage_add: st.final_undamage_add,
            pvp_dmg_bp: st.pvp_dmg_bp,
            pvp_avoid_bp: st.pvp_avoid_bp,
            pve_dmg_bp: st.pve_dmg_bp,
            pve_avoid_bp: st.pve_avoid_bp,
            angryness_resis: st.angryness_resis,
            new_rage_atk_dmg_add: st.new_rage_atk_dmg_add,
            new_rage_atk_undmg_add: st.new_rage_atk_undmg_add,
            new_com_atk_dmg_add: st.new_com_atk_dmg_add,
            new_com_atk_undmg_add: st.new_com_atk_undmg_add,
            ignore_deduction_blood: st.ignore_deduction_blood,
            immune_ids,
            cur_rage: 50,
            max_rage: 100,
            rage_cost: 100,
            normal_skill_id: pick(hero.normal_skill_id, canonical.normal_skill_id),
            rage_skill_id: pick(hero.rage_skill_id, canonical.rage_skill_id),
            damage_dealt: 0,
            damage_taken: 0,
            cure_done: 0,
            kills: 0,
        }
    }

    pub fn apply_base_attr_overrides(&mut self, base_attrs: &[(u16, i64)]) {
        for &(affix, val) in base_attrs {
            match affix {
                1 => {
                    self.max_hp = val.max(1);
                    self.cur_hp = self.max_hp;
                }
                2 => self.melee_atk = val.max(0),
                3 => self.magic_atk = val.max(0),
                4 => self.pdef = val.max(0),
                5 => self.mdef = val.max(0),
                6 => self.lead = val.max(0),
                7 => self.force = val.max(0),
                8 => self.intellect = val.max(0),
                9 => self.gen_atk = val.max(0),
                10 => self.speed = val.max(1),
                27 => self.cur_rage = val.clamp(0, 1_000) as i32,
                28 => self.max_rage = val.clamp(100, 1_000) as i32,
                32 => self.final_dmg = val,
                33 => self.final_avoid = val,
                34 => {
                    self.hit_bonus = val;
                    self.hit = (10_000 + val).max(1_000);
                }
                35 => self.crit = val.max(0),
                36 => self.parry = val.max(0),
                37 => self.dodge = val.max(0),
                38 => self.crit_resist = val.max(0),
                39 => self.parry_resist = val.max(0),
                40 => self.parry_undamage_ratio = val.max(0),
                42 => self.crit_damage_ratio = val.max(0),
                47 | 140 => self.new_com_atk_dmg_add += val,
                48 | 141 => self.new_com_atk_undmg_add += val,
                49 | 138 => self.new_rage_atk_dmg_add += val,
                50 | 139 => self.new_rage_atk_undmg_add += val,
                51 => self.final_damage_add = val,
                52 => self.final_undamage_add = val,
                _ => {}
            }
        }
        let spec = if self.atk_type == 2 { self.magic_atk } else { self.melee_atk };
        self.atk = (self.gen_atk + spec).max(1);
    }

    fn apply_rebel_level_scaling(&mut self, player_level: u32, rec_level: u32) {
        let eff_lv = player_level.max(30);
        self.level = eff_lv;
        if self.max_hp > 100 && rec_level > 0 {
            let num = i128::from(eff_lv);
            let den = i128::from(rec_level.max(1));
            let sc = |v: i64, floor: i64| (((i128::from(v) * num) / den) as i64).max(floor);
            self.max_hp = sc(self.max_hp, 500);
            self.cur_hp = self.max_hp;
            self.melee_atk = sc(self.melee_atk, 0);
            self.magic_atk = sc(self.magic_atk, 0);
            self.gen_atk = sc(self.gen_atk, 0);
            self.atk = sc(self.atk, 30);
            self.pdef = sc(self.pdef, 10);
            self.mdef = sc(self.mdef, 10);
        } else {
            let tier = (((self.htid / 10_000) % 100) as i64).clamp(1, 48);
            let qual = ((tier - 1) % 4) + 2;
            let lv = i64::from(eff_lv);
            self.max_hp = lv * 360 * qual;
            self.cur_hp = self.max_hp;
            self.melee_atk = 0;
            self.magic_atk = 0;
            self.gen_atk = lv * 28 * qual;
            self.atk = self.gen_atk;
            self.pdef = lv * 10 * qual;
            self.mdef = lv * 10 * qual;
        }
    }

    pub fn monster<H: IntoMonsterHtid>(hid: u64, htid: H, position: u32, level: u32) -> Self {
        let raw_htid = htid.into_monster_htid();
        let db = gserver_data::AuthenticGameDb::global();

        let direct_rec = db.monster_record(raw_htid);
        let safe_htid = if direct_rec.is_some()
            || u32::try_from(raw_htid).ok().is_some_and(is_valid_hero_template_id)
            || raw_htid >= 100_001
        {
            raw_htid
        } else {
            u64::from(VALID_MONSTER_HTIDS[(raw_htid as usize) % VALID_MONSTER_HTIDS.len()])
        };

        if let Some(rec) = direct_rec {
            let (fb_norm, fb_rage) = gserver_data::resolve_unit_or_monster_battle_skills_u64(safe_htid);
            let normal_skill_id = if rec.com_atk > 0 { rec.com_atk } else { fb_norm };
            let rage_skill_id = if rec.angry_atk > 0 { rec.angry_atk } else { fb_rage };
            let spec_atk = if rec.atk_type == 2 { rec.magic_atk } else { rec.melee_atk };
            let eff_atk = (rec.gen_atk + spec_atk).max(1);
            let max_rage = rec.max_rage.max(100);
            let init_rage = rec.init_rage.clamp(0, max_rage);
            let max_hp = rec.max_hp.max(1);
            let mut unit = Self {
                hid,
                htid: rec.id,
                prototype_id: rec.prototype_id,
                is_protagonist: rec.is_protagonist,
                position: position.min(5),
                level: if rec.level > 0 { rec.level } else { level.max(1) },
                country: u32::from(rec.country).clamp(1, 4),
                dress_id: 0,
                star_lv: 3,
                evolve_level: 0,
                awake_rank: 0,
                awake_level: 0,
                atk_type: rec.atk_type.max(1),
                max_hp,
                cur_hp: max_hp,
                atk: eff_atk,
                melee_atk: rec.melee_atk,
                magic_atk: rec.magic_atk,
                gen_atk: rec.gen_atk,
                pdef: rec.pdef.max(0),
                mdef: rec.mdef.max(0),
                lead: rec.lead.max(1),
                force: rec.force.max(1),
                intellect: rec.intellect.max(1),
                speed: rec.speed.max(1),
                final_dmg: rec.final_dmg,
                final_avoid: rec.final_undamage,
                hit: (10_000 + rec.hit_bonus).max(1_000),
                hit_bonus: rec.hit_bonus,
                crit: rec.crit.max(0),
                parry: rec.parry.max(0),
                dodge: rec.dodge.max(0),
                crit_resist: rec.crit_resist.max(0),
                parry_resist: rec.parry_resist.max(0),
                parry_undamage_ratio: if rec.parry_undamage_ratio > 0 { rec.parry_undamage_ratio } else { 5_000 },
                crit_damage_ratio: if rec.crit_damage_ratio > 0 { rec.crit_damage_ratio } else { 5_000 },
                final_damage_add: rec.final_damage_add,
                final_undamage_add: rec.final_undamage_add,
                pvp_dmg_bp: rec.pvp_dmg_bp,
                pvp_avoid_bp: rec.pvp_avoid_bp,
                pve_dmg_bp: rec.pve_dmg_bp,
                pve_avoid_bp: rec.pve_avoid_bp,
                angryness_resis: rec.angryness_resis,
                new_rage_atk_dmg_add: rec.new_rage_atk_dmg_add,
                new_rage_atk_undmg_add: rec.new_rage_atk_undmg_add,
                new_com_atk_dmg_add: rec.new_com_atk_dmg_add,
                new_com_atk_undmg_add: rec.new_com_atk_undmg_add,
                ignore_deduction_blood: rec.ignore_deduction_blood,
                immune_ids: rec.immune_ids.clone(),
                cur_rage: init_rage,
                max_rage,
                rage_cost: 100,
                normal_skill_id,
                rage_skill_id,
                damage_dealt: 0,
                damage_taken: 0,
                cure_done: 0,
                kills: 0,
            };
            if rec.dynamic_kind == 1 || is_rebel_dynamic_id(rec.id) {
                unit.apply_rebel_level_scaling(level, rec.level);
            } else if rec.dynamic_kind == 2 || rec.dynamic_kind == 3 || is_devil_or_soaring_dynamic_id(rec.id) {
                let stage_hint = (((rec.id / 100) % 100) as u32).clamp(1, 10);
                let is_soar = rec.dynamic_kind == 3 || rec.id >= 190_000_000;
                let (ov_attrs, _) = db
                    .devil_soaring_scale(stage_hint, is_soar)
                    .unwrap_or_else(|| default_devil_soaring_scale(stage_hint));
                if !ov_attrs.is_empty() && unit.max_hp <= 10 {
                    unit.apply_base_attr_overrides(&ov_attrs);
                }
            }
            return unit;
        }

        if let Ok(hero_htid) = u32::try_from(safe_htid) {
            if hero_htid <= 20_000 && db.hero_row(hero_htid, false).is_some() {
                let tmpl = HeroInstance::from_template(hid, hero_htid, level.max(1));
                return Self::from_hero(&tmpl, position);
            }
        }

        let lv = i64::from(level.max(1));
        let skill_lookup_id = u32::try_from(safe_htid).unwrap_or_else(|_| {
            VALID_MONSTER_HTIDS[(safe_htid as usize) % VALID_MONSTER_HTIDS.len()]
        });
        let (normal_skill_id, rage_skill_id) = gserver_data::resolve_unit_or_monster_battle_skills_u64(safe_htid);
        let country = gserver_data::hero_skill_entry_by_htid(skill_lookup_id)
            .filter(|e| e.country > 0)
            .map_or(4, |e| u32::from(e.country));
        let atk_type = db.hero_row(skill_lookup_id, false).map_or(1, |r| r.atk_type);

        let (max_hp, gen_atk, pdef, mdef) = if safe_htid == 500_101 {
            (500_000, 999_999, 1_200, 1_200)
        } else if (10_010_100..=10_010_199).contains(&safe_htid) {
            (100, 30, 5, 5)
        } else if (10_010_200..=10_010_299).contains(&safe_htid) {
            (250, 45, 8, 8)
        } else if (50_000_000..=59_999_999).contains(&safe_htid) {
            (150_000 + lv * 12_000, 15_000 + lv * 1_000, 3_500 + lv * 200, 3_500 + lv * 200)
        } else {
            (90 + lv * 32, 14 + lv * 4, 4 + lv * 2, 4 + lv * 2)
        };

        let mut unit = Self {
            hid,
            htid: safe_htid,
            prototype_id: skill_lookup_id,
            is_protagonist: false,
            position: position.min(5),
            level: level.max(1),
            country,
            dress_id: 0,
            star_lv: 3,
            evolve_level: 0,
            awake_rank: 0,
            awake_level: 0,
            atk_type,
            max_hp,
            cur_hp: max_hp,
            atk: gen_atk,
            melee_atk: 0,
            magic_atk: 0,
            gen_atk,
            pdef,
            mdef,
            lead: 70,
            force: 70,
            intellect: 70,
            speed: 85 + lv,
            final_dmg: 0,
            final_avoid: 0,
            hit: 10_000,
            hit_bonus: 0,
            crit: 0,
            parry: 0,
            dodge: 0,
            crit_resist: 0,
            parry_resist: 0,
            parry_undamage_ratio: 5_000,
            crit_damage_ratio: 5_000,
            final_damage_add: 0,
            final_undamage_add: 0,
            pvp_dmg_bp: 0,
            pvp_avoid_bp: 0,
            pve_dmg_bp: 0,
            pve_avoid_bp: 0,
            angryness_resis: 0,
            new_rage_atk_dmg_add: 0,
            new_rage_atk_undmg_add: 0,
            new_com_atk_dmg_add: 0,
            new_com_atk_undmg_add: 0,
            ignore_deduction_blood: 0,
            immune_ids: Vec::new(),
            cur_rage: 50,
            max_rage: 100,
            rage_cost: 100,
            normal_skill_id,
            rage_skill_id,
            damage_dealt: 0,
            damage_taken: 0,
            cure_done: 0,
            kills: 0,
        };
        if is_rebel_dynamic_id(safe_htid) {
            unit.apply_rebel_level_scaling(level, 0);
        } else if is_devil_or_soaring_dynamic_id(safe_htid) {
            let stage_hint = (((safe_htid / 100) % 100) as u32).clamp(1, 10);
            let is_soar = safe_htid >= 190_000_000;
            let (ov_attrs, _) = db
                .devil_soaring_scale(stage_hint, is_soar)
                .unwrap_or_else(|| default_devil_soaring_scale(stage_hint));
            if !ov_attrs.is_empty() {
                unit.apply_base_attr_overrides(&ov_attrs);
            }
        }
        unit
    }

    pub fn is_alive(&self) -> bool { self.cur_hp > 0 }

    pub fn to_unit_dto(&self) -> DtoValue {
        let immune_dto = if self.immune_ids.is_empty() {
            Vec::new()
        } else {
            let mut out = Vec::with_capacity(self.immune_ids.len());
            for &id in &self.immune_ids {
                out.push(DtoValue::from(id));
            }
            out
        };
        let safe_dress_id = if self.dress_id > 0
            && (self.dress_id <= 1_000
                || gserver_data::AuthenticGameDb::global()
                    .dress_heroes
                    .contains_key(&self.dress_id))
        {
            self.dress_id
        } else {
            0
        };
        DtoValue::map([
            ("hid", DtoValue::from(self.hid)),
            ("htid", DtoValue::from(self.htid as i64)),
            ("position", DtoValue::from(self.position.min(5))),
            ("level", DtoValue::from(self.level.max(1))),
            ("maxHp", DtoValue::from(self.max_hp.max(1))),
            ("curHp", DtoValue::from(self.cur_hp.max(0))),
            ("currHp", DtoValue::from(self.cur_hp.max(0))),
            ("country", DtoValue::from(self.country.clamp(1, 4))),
            ("maxRage", DtoValue::from(self.max_rage)),
            ("curRage", DtoValue::from(self.cur_rage)),
            ("rage", DtoValue::from(self.cur_rage)),
            ("rage_cost", DtoValue::from(self.rage_cost)),
            ("dress_id", DtoValue::from(safe_dress_id)),
            ("dress", DtoValue::from(safe_dress_id)),
            ("star_lv", DtoValue::from(self.star_lv)),
            ("evolve_level", DtoValue::from(self.evolve_level)),
            ("awake_rank", DtoValue::from(self.awake_rank)),
            ("awake_level", DtoValue::from(self.awake_level)),
            ("gold_rank", DtoValue::from(0u32)),
            ("gold_level", DtoValue::from(0u32)),
            ("normalSkill", DtoValue::from(self.normal_skill_id)),
            ("rageSkill", DtoValue::from(self.rage_skill_id)),
            (
                "arrSkill",
                DtoValue::array([
                    DtoValue::array([DtoValue::from(self.normal_skill_id), DtoValue::from(1u32)]),
                    DtoValue::array([DtoValue::from(self.rage_skill_id), DtoValue::from(1u32)]),
                ]),
            ),
            ("ImmuneIds", DtoValue::Array(immune_dto)),
            ("hpBase", DtoValue::from(self.max_hp.max(1))),
            ("meleeAtkBase", DtoValue::from(self.melee_atk)),
            ("magicAtkBase", DtoValue::from(self.magic_atk)),
            ("meleeDefBase", DtoValue::from(self.pdef)),
            ("magicDefBase", DtoValue::from(self.mdef)),
            ("leadBase", DtoValue::from(self.lead)),
            ("forceBase", DtoValue::from(self.force)),
            ("intellectBase", DtoValue::from(self.intellect)),
            ("generalAtkBase", DtoValue::from(self.gen_atk)),
            ("speedBase", DtoValue::from(self.speed)),
            ("initRage", DtoValue::from(self.cur_rage)),
            ("rageTop", DtoValue::from(self.max_rage)),
            ("finalDamage", DtoValue::from(self.final_dmg.max(0))),
            ("finalUndamage", DtoValue::from(self.final_avoid.max(0))),
            ("hit", DtoValue::from(self.hit_bonus)),
            ("crit", DtoValue::from(self.crit)),
            ("parry", DtoValue::from(self.parry)),
            ("dodge", DtoValue::from(self.dodge)),
            ("critResist", DtoValue::from(self.crit_resist)),
            ("parryResist", DtoValue::from(self.parry_resist)),
            ("parryUndamageRatio", DtoValue::from(self.parry_undamage_ratio)),
            ("critDamageRatio", DtoValue::from(self.crit_damage_ratio)),
            ("comAtkDamageAdd", DtoValue::from(0i64)),
            ("comAtkUndamageAdd", DtoValue::from(0i64)),
            ("rageAtkDamageAdd", DtoValue::from(0i64)),
            ("rageAtkUndamageAdd", DtoValue::from(0i64)),
            ("newrageAtkDamageAdd", DtoValue::from(self.new_rage_atk_dmg_add)),
            ("newrageAtkUndamageAdd", DtoValue::from(self.new_rage_atk_undmg_add)),
            ("newcomAtkDamageAdd", DtoValue::from(self.new_com_atk_dmg_add)),
            ("newcomAtkUndamageAdd", DtoValue::from(self.new_com_atk_undmg_add)),
            ("finalDamageAdd", DtoValue::from(self.final_damage_add)),
            ("finalUndamageAdd", DtoValue::from(self.final_undamage_add)),
            ("pvpDamageAdd", DtoValue::from(self.pvp_dmg_bp)),
            ("pvpUndamageAdd", DtoValue::from(self.pvp_avoid_bp)),
            ("pveDamageAdd", DtoValue::from(self.pve_dmg_bp)),
            ("pveUndamageAdd", DtoValue::from(self.pve_avoid_bp)),
            ("angryness_resis", DtoValue::from(self.angryness_resis)),
            ("ignore_deduction_blood", DtoValue::from(self.ignore_deduction_blood)),
        ])
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct BattleStep {
    pub round: u32,
    pub attack_round: u32,
    pub attacker_hid: u64,
    pub defender_hid: u64,
    pub skill_id: u32,
    pub skill_index: u32,
    pub is_rage_skill: bool,
    pub damage: i64,
    pub defender_hp_after: i64,
}

#[derive(Debug, Clone)]
pub struct SimulatedBattle {
    pub brid: u64,
    pub is_win: bool,
    pub appraisal: u32,
    pub stars: u32,
    pub rounds: u32,
    pub steps: Vec<BattleStep>,
    pub server_attack_dto: DtoValue,
    pub fight_report_dto: DtoValue,
}

pub type BattleRecord = SimulatedBattle;

impl SimulatedBattle {
    pub fn to_amf3_report_bytes(&self) -> Vec<u8> {
        encode_amf3(&self.fight_report_dto)
    }

    pub fn to_zlib_amf3_report_bytes(&self) -> Vec<u8> {
        encode_zlib_amf3(&self.fight_report_dto)
    }

    pub fn to_both_report_bytes(&self) -> (Vec<u8>, Vec<u8>) {
        let raw = encode_amf3(&self.fight_report_dto);
        let zlib = compress_zlib_bytes(&raw);
        (raw, zlib)
    }
}

pub fn build_copy_drop_dto(drops: &[RewardEntry]) -> DtoValue {
    let (mut copper, mut soul, mut item_map) = (0i64, 0u64, BTreeMap::new());
    for &entry in drops {
        match entry {
            RewardEntry::Copper(c) => copper = copper.saturating_add(c),
            RewardEntry::HeroSoul(s) => soul = soul.saturating_add(s),
            RewardEntry::Item { tid, qty } => {
                let k = tid.to_string();
                let prev = item_map.get(&k).and_then(DtoValue::as_u64).unwrap_or(0);
                item_map.insert(k, DtoValue::from(prev + u64::from(qty)));
            }
            _ => {}
        }
    }
    DtoValue::map([("copper", DtoValue::from(copper)), ("soul", DtoValue::from(soul)), ("item", DtoValue::Map(item_map))])
}

fn teams_have_disjoint_nonzero_hids(team1: &[CombatUnit], team2: &[CombatUnit]) -> bool {
    for (idx, u2) in team2.iter().enumerate() {
        if u2.hid == 0 {
            return false;
        }
        if team1.iter().any(|u1| u1.hid == u2.hid) {
            return false;
        }
        if team2[..idx].iter().any(|prev| prev.hid == u2.hid) {
            return false;
        }
    }
    true
}

pub(super) fn ensure_disjoint_team_hids(team1: &[CombatUnit], team2: &[CombatUnit]) -> Vec<CombatUnit> {
    let mut fixed = Vec::with_capacity(team2.len());
    fixed.extend_from_slice(team2);
    if teams_have_disjoint_nonzero_hids(team1, &fixed) {
        return fixed;
    }
    let mut seen = Vec::with_capacity(team1.len() + fixed.len());
    for u in team1 {
        if !seen.contains(&u.hid) {
            seen.push(u.hid);
        }
    }
    for (idx, u) in fixed.iter_mut().enumerate() {
        if u.hid == 0 || seen.contains(&u.hid) {
            let mut cand = 90_000_001u64 + idx as u64;
            while seen.contains(&cand) {
                cand += 1;
            }
            u.hid = cand;
        }
        seen.push(u.hid);
    }
    fixed
}

pub fn build_stage_extra_monsters(stage_id: u32, team1_units: &[CombatUnit], monster_lv: u32) -> BTreeMap<String, DtoValue> {
    let mut extra = BTreeMap::new();
    for &mid in gserver_data::stage_extra_monsters(stage_id) {
        if is_dummy_monster_id(u64::from(mid)) {
            continue;
        }
        if mid == 1 {
            if let Some(hero) = team1_units
                .iter()
                .find(|u| u.is_protagonist || u32::try_from(u.htid).ok().is_some_and(gserver_data::is_protagonist_htid))
                .or_else(|| team1_units.first())
            {
                extra.insert(hero.hid.to_string(), hero.to_unit_dto());
            }
        } else {
            extra.insert(mid.to_string(), CombatUnit::monster(u64::from(mid), mid, 1, monster_lv.max(1)).to_unit_dto());
        }
    }
    extra
}

#[allow(clippy::too_many_arguments)]
pub fn build_attack_server_dto(
    brid: u64,
    is_pvp: bool,
    team1_units: &[CombatUnit],
    team2_units: &[CombatUnit],
    user1_dto: DtoValue,
    user2_dto: DtoValue,
    drops: &[RewardEntry],
) -> DtoValue {
    build_attack_server_dto_with_extra(brid, is_pvp, team1_units, team2_units, user1_dto, user2_dto, drops, BTreeMap::new())
}

#[allow(clippy::too_many_arguments)]
pub fn build_attack_server_dto_with_extra(
    brid: u64,
    is_pvp: bool,
    team1_units: &[CombatUnit],
    team2_units: &[CombatUnit],
    user1_dto: DtoValue,
    user2_dto: DtoValue,
    drops: &[RewardEntry],
    extra_monsters: BTreeMap<String, DtoValue>,
) -> DtoValue {
    if teams_have_disjoint_nonzero_hids(team1_units, team2_units) {
        build_attack_server_dto_sanitized(brid, is_pvp, team1_units, team2_units, user1_dto, user2_dto, drops, extra_monsters)
    } else {
        let safe_team2 = ensure_disjoint_team_hids(team1_units, team2_units);
        build_attack_server_dto_sanitized(brid, is_pvp, team1_units, &safe_team2, user1_dto, user2_dto, drops, extra_monsters)
    }
}

#[allow(clippy::too_many_arguments)]
fn build_attack_server_dto_sanitized(
    brid: u64,
    is_pvp: bool,
    team1_units: &[CombatUnit],
    safe_team2: &[CombatUnit],
    user1_dto: DtoValue,
    user2_dto: DtoValue,
    drops: &[RewardEntry],
    extra_monsters: BTreeMap<String, DtoValue>,
) -> DtoValue {
    let build_team_dto = |units: &[CombatUnit]| {
        let mut arr_hero = BTreeMap::new();
        for (i, u) in units.iter().enumerate() {
            arr_hero.insert((i + 1).to_string(), u.to_unit_dto());
        }
        let mut m = BTreeMap::new();
        for (k, v) in [("curRage", 0u32), ("rageMax", 100u32), ("morale", 0u32), ("purpleGold_morale", 0u32), ("jobLv", 0u32)] {
            m.insert(k.to_owned(), DtoValue::from(v));
        }
        for k in ["jobAttrs", "arrGodAnimalInfo", "arrGodAnimalSkill", "arrTopAnimalInfo", "arrTopAnimalSkill", "schemeSkill", "militarySkill"] {
            m.insert(k.to_owned(), DtoValue::Map(BTreeMap::new()));
        }
        m.insert("arrHero".into(), DtoValue::Map(arr_hero));
        m.insert("beautySkill".into(), DtoValue::Array(Vec::new()));
        DtoValue::Map(m)
    };

    let battle_info = DtoValue::map([
        ("isPVP", DtoValue::from(u32::from(is_pvp))),
        ("replaceInfo", DtoValue::array([DtoValue::from(0u32)])),
        ("arrTeam1", DtoValue::array([build_team_dto(team1_units)])),
        ("arrTeam2", DtoValue::array([build_team_dto(safe_team2)])),
        ("extraMonster", DtoValue::Map(extra_monsters)),
        ("skillRate", DtoValue::Map(BTreeMap::new())),
    ]);
    let seed1 = ((brid.wrapping_mul(1_103_515_245).wrapping_add(12_345)) & 0x7FFF_FFFF).max(1);
    let seed2 = ((seed1.wrapping_mul(1_103_515_245).wrapping_add(54_321)) & 0x7FFF_FFFF).max(1);

    DtoValue::map([
        ("brid", DtoValue::from(brid)),
        ("atkTurn", DtoValue::from(1u32)),
        ("arrSeed", DtoValue::array([DtoValue::from(seed1), DtoValue::from(seed2)])),
        ("drop", build_copy_drop_dto(drops)),
        ("battleInfo", battle_info),
        ("userInfo", DtoValue::map([("1", user1_dto), ("2", user2_dto)])),
    ])
}

struct BattleRng {
    state: u64,
}

impl BattleRng {
    fn new(brid: u64) -> Self {
        let s = ((brid.wrapping_mul(1_103_515_245).wrapping_add(12_345)) & 0x7FFF_FFFF).max(1);
        Self { state: s }
    }

    fn next_bp(&mut self) -> i64 {
        self.state = (self.state.wrapping_mul(1_103_515_245).wrapping_add(12_345)) & 0x7FFF_FFFF;
        (self.state % 10_000) as i64
    }
}

fn resolve_effective_skill_channel(skill_id: u32, unit_atk_type: u8) -> u8 {
    let db = gserver_data::AuthenticGameDb::global();
    let ch = db.skill_channel(skill_id);
    if ch != 1 {
        return ch;
    }
    if db.skill_channel(10_201) == 1 && unit_atk_type >= 2 {
        return unit_atk_type.clamp(1, 5);
    }
    1
}

#[allow(clippy::too_many_arguments)]
pub fn simulate_battle(
    brid: u64,
    is_pvp: bool,
    initial_team1: &[CombatUnit],
    initial_team2: &[CombatUnit],
    user1_dto: DtoValue,
    user2_dto: DtoValue,
    drops: &[RewardEntry],
) -> SimulatedBattle {
    simulate_battle_with_extra(brid, is_pvp, initial_team1, initial_team2, user1_dto, user2_dto, drops, BTreeMap::new())
}

#[allow(clippy::too_many_arguments)]
fn execute_slot_strike(
    attackers: &mut [CombatUnit],
    defenders: &mut [CombatUnit],
    slot: usize,
    rage_mult_bp: i64,
    is_pvp: bool,
    round: u32,
    attack_round_counter: &mut u32,
    rng: &mut BattleRng,
    steps: &mut Vec<BattleStep>,
) {
    let Some(a_idx) = attackers.iter().position(|u| u.is_alive() && u.position as usize == slot) else { return; };
    if !defenders.iter().any(CombatUnit::is_alive) {
        return;
    }

    let (use_rage, skill_id, skill_index, channel) = {
        let a = &mut attackers[a_idx];
        let rage_ready = a.cur_rage >= a.rage_cost && a.rage_skill_id > 0;
        let (sid, sidx) = if rage_ready {
            a.cur_rage -= a.rage_cost;
            (a.rage_skill_id, 2u32)
        } else {
            a.cur_rage = (a.cur_rage + 50).min(a.max_rage);
            (a.normal_skill_id, 1u32)
        };
        let ch = resolve_effective_skill_channel(sid, a.atk_type);
        (rage_ready, sid, sidx, ch)
    };

    *attack_round_counter += 1;

    if channel == 3 {
        let target_idx = attackers
            .iter()
            .enumerate()
            .filter(|(_, u)| u.is_alive())
            .min_by_key(|(_, u)| (i128::from(u.cur_hp) * 10_000) / i128::from(u.max_hp.max(1)))
            .map(|(i, _)| i)
            .unwrap_or(a_idx);
        let caster = &attackers[a_idx];
        let raw_atk = (caster.magic_atk.max(caster.melee_atk) + caster.gen_atk).max(caster.atk).max(1);
        let mult_bp = if use_rage { 14_000i128 } else { 9_000i128 };
        let cure = (((i128::from(raw_atk) * mult_bp) / 10_000) as i64).max(1);
        let attacker_hid = caster.hid;
        attackers[a_idx].cure_done += cure;
        let ally = &mut attackers[target_idx];
        ally.cur_hp = (ally.cur_hp + cure).min(ally.max_hp);
        let defender_hid = ally.hid;
        let hp_after = ally.cur_hp;
        steps.push(BattleStep {
            round,
            attack_round: *attack_round_counter,
            attacker_hid,
            defender_hid,
            skill_id,
            skill_index,
            is_rage_skill: use_rage,
            damage: 0,
            defender_hp_after: hp_after,
        });
        return;
    }

    if channel == 4 || channel == 5 {
        let target_idx = attackers
            .iter()
            .enumerate()
            .filter(|(_, u)| u.is_alive())
            .min_by_key(|(_, u)| u.cur_rage)
            .map(|(i, _)| i)
            .unwrap_or(a_idx);
        let attacker_hid = attackers[a_idx].hid;
        let ally = &mut attackers[target_idx];
        ally.cur_rage = (ally.cur_rage + if use_rage { 50 } else { 25 }).min(ally.max_rage);
        let boost = (ally.atk / 20).max(1);
        ally.gen_atk += boost;
        ally.atk += boost;
        let defender_hid = ally.hid;
        let hp_after = ally.cur_hp;
        steps.push(BattleStep {
            round,
            attack_round: *attack_round_counter,
            attacker_hid,
            defender_hid,
            skill_id,
            skill_index,
            is_rage_skill: use_rage,
            damage: 0,
            defender_hp_after: hp_after,
        });
        return;
    }

    let Some(d_idx) = defenders.iter().position(CombatUnit::is_alive) else { return; };
    let a = &mut attackers[a_idx];
    let d = &mut defenders[d_idx];

    let hit_rate_bp = (10_000 + a.hit_bonus - d.dodge).clamp(2_000, 10_000);
    let is_hit = hit_rate_bp >= 10_000 || rng.next_bp() < hit_rate_bp;

    let dmg = if !is_hit {
        0
    } else {
        let crit_rate_bp = (a.crit - d.crit_resist).clamp(0, 8_000);
        let is_crit = crit_rate_bp > 0 && rng.next_bp() < crit_rate_bp;

        let parry_rate_bp = (d.parry - a.parry_resist).clamp(0, 8_000);
        let is_parry = parry_rate_bp > 0 && rng.next_bp() < parry_rate_bp;

        let skill_pct_bp: i128 = if use_rage { i128::from(rage_mult_bp) } else { 10_000 };
        let (chan_atk, chan_def, stat_diff_bp) = if channel == 2 {
            let catk = (a.magic_atk + a.gen_atk).max(if a.magic_atk == 0 && a.gen_atk == 0 { a.atk } else { 1 });
            let sdiff = ((a.intellect - d.intellect) * 5 + (a.lead - d.lead) * 5).clamp(-5_000, 5_000);
            (catk, d.mdef, sdiff)
        } else {
            let catk = (a.melee_atk + a.gen_atk).max(if a.melee_atk == 0 && a.gen_atk == 0 { a.atk } else { 1 });
            let sdiff = ((a.force - d.force) * 5 + (a.lead - d.lead) * 5).clamp(-5_000, 5_000);
            (catk, d.pdef, sdiff)
        };

        let q: i128 = (i128::from(chan_atk - chan_def) * skill_pct_bp) / 10_000;
        let r: i128 = (i128::from(chan_atk.max(1)) * skill_pct_bp) / 10_000;
        let mut u_floor: i128 = (r * 500) / 10_000;
        if is_crit {
            u_floor = (u_floor * 15_000) / 10_000;
        }
        if is_parry {
            u_floor = (u_floor * 5_000) / 10_000;
        }
        let shatter_floor = (u_floor as i64).max(1);

        let l: i128 = (q * i128::from(10_000 + stat_diff_bp)) / 10_000;

        let mode_bp = if is_pvp {
            (a.pvp_dmg_bp - d.pvp_avoid_bp).clamp(-8_000, 8_000)
        } else {
            (a.pve_dmg_bp - d.pve_avoid_bp).clamp(-8_000, 8_000)
        };
        let base_factor_bp = (10_000 + mode_bp + (a.final_damage_add - d.final_undamage_add)).max(0);
        let skill_factor_bp = (10_000
            + if use_rage {
                a.new_rage_atk_dmg_add - d.new_rage_atk_undmg_add
            } else {
                a.new_com_atk_dmg_add - d.new_com_atk_undmg_add
            })
        .max(0);

        let mut g_bp: i128 = (i128::from(base_factor_bp) * i128::from(skill_factor_bp)) / 10_000;
        if is_pvp {
            g_bp = g_bp.clamp(5_000, 20_000);
        }
        if is_crit {
            let crit_add = if a.crit_damage_ratio > 0 { a.crit_damage_ratio } else { 5_000 };
            g_bp = (g_bp * i128::from((10_000 + crit_add).max(10_000))) / 10_000;
        }
        if is_parry {
            let parry_red = if d.parry_undamage_ratio > 0 { d.parry_undamage_ratio } else { 5_000 };
            g_bp = (g_bp * i128::from((10_000 - parry_red).max(2_500))) / 10_000;
        }

        let n = ((l * g_bp) / 10_000) as i64 + a.final_dmg - d.final_avoid;
        if q <= 0 {
            shatter_floor
        } else {
            n.max(shatter_floor).max(1)
        }
    };

    d.cur_hp = (d.cur_hp - dmg).max(0);
    a.damage_dealt += dmg;
    d.damage_taken += dmg;
    if d.cur_hp == 0 && dmg > 0 {
        a.kills += 1;
    }
    steps.push(BattleStep {
        round,
        attack_round: *attack_round_counter,
        attacker_hid: a.hid,
        defender_hid: d.hid,
        skill_id,
        skill_index,
        is_rage_skill: use_rage,
        damage: dmg,
        defender_hp_after: d.cur_hp,
    });
}

#[allow(clippy::too_many_arguments)]
pub fn simulate_battle_with_extra(
    brid: u64,
    is_pvp: bool,
    initial_team1: &[CombatUnit],
    initial_team2: &[CombatUnit],
    user1_dto: DtoValue,
    user2_dto: DtoValue,
    drops: &[RewardEntry],
    extra_monsters: BTreeMap<String, DtoValue>,
) -> SimulatedBattle {
    let mut t2 = ensure_disjoint_team_hids(initial_team1, initial_team2);
    let server_attack_dto = build_attack_server_dto_sanitized(brid, is_pvp, initial_team1, &t2, user1_dto, user2_dto, drops, extra_monsters);

    let mut t1 = Vec::with_capacity(initial_team1.len());
    t1.extend_from_slice(initial_team1);
    let mut steps = Vec::with_capacity(((t1.len() + t2.len()) * 4).max(16));
    let (mut round, mut attack_round_counter) = (0u32, 0u32);
    let mut rng = BattleRng::new(brid);

    while round < 20 && t1.iter().any(CombatUnit::is_alive) && t2.iter().any(CombatUnit::is_alive) {
        round += 1;
        for slot in 0..6usize {
            execute_slot_strike(&mut t1, &mut t2, slot, 22_000, is_pvp, round, &mut attack_round_counter, &mut rng, &mut steps);
            if !t2.iter().any(CombatUnit::is_alive) {
                break;
            }
            execute_slot_strike(&mut t2, &mut t1, slot, 20_000, is_pvp, round, &mut attack_round_counter, &mut rng, &mut steps);
            if !t1.iter().any(CombatUnit::is_alive) {
                break;
            }
        }
    }

    let is_win = !t2.iter().any(CombatUnit::is_alive) && t1.iter().any(CombatUnit::is_alive);
    let appraisal = if is_win { 50 } else { 10 };
    let dead_allies = t1.iter().filter(|u| !u.is_alive()).count();
    let stars = if !is_win { 0 } else { (3usize.saturating_sub(dead_allies)).max(1) as u32 };

    let reaction_arr = |s: &BattleStep| {
        DtoValue::array([DtoValue::map([
            ("defender", DtoValue::from(s.defender_hid)),
            ("damage", DtoValue::from(s.damage)),
            ("curHp", DtoValue::from(s.defender_hp_after)),
        ])])
    };

    let rage_count = steps.iter().filter(|s| s.is_rage_skill).count();
    let mut reaction_log_vec = Vec::with_capacity(steps.len());
    let mut rage_queue_vec = Vec::with_capacity(rage_count);
    for (step_idx, s) in steps.iter().enumerate() {
        let replay_skill_idx = step_idx as u32;
        if s.is_rage_skill {
            rage_queue_vec.push(DtoValue::map([
                ("round", DtoValue::from(s.round)),
                ("attackRound", DtoValue::from(s.attack_round)),
                ("attackRoundNum", DtoValue::from(s.attack_round)),
                ("atk", DtoValue::from(s.attacker_hid)),
                ("hid", DtoValue::from(s.attacker_hid)),
                ("skillIndex", DtoValue::from(replay_skill_idx)),
                ("skillId", DtoValue::from(s.skill_id)),
                ("fireRageType", DtoValue::from(1u32)),
                ("isUserJump", DtoValue::from(false)),
                ("arrReaction", reaction_arr(s)),
            ]));
        }
        reaction_log_vec.push(DtoValue::map([
            ("round", DtoValue::from(s.round)),
            ("attackRound", DtoValue::from(s.attack_round)),
            ("atk", DtoValue::from(s.attacker_hid)),
            ("skillIndex", DtoValue::from(replay_skill_idx)),
            ("skillId", DtoValue::from(s.skill_id)),
            ("arrReaction", reaction_arr(s)),
        ]));
    }
    let arr_reaction_log = DtoValue::Array(reaction_log_vec);
    let rage_queue = DtoValue::Array(rage_queue_vec);

    let team_res_dto = |units: &[CombatUnit]| {
        let mut out = Vec::with_capacity(units.len());
        for u in units {
            out.push(DtoValue::map([
                ("hid", DtoValue::from(u.hid)),
                ("htid", DtoValue::from(u.htid as i64)),
                ("curHp", DtoValue::from(u.cur_hp)),
                ("maxHp", DtoValue::from(u.max_hp)),
                ("costHp", DtoValue::from((u.max_hp - u.cur_hp).max(0))),
                ("curRage", DtoValue::from(u.cur_rage)),
                ("curGildedEnergy", DtoValue::from(0u32)),
            ]));
        }
        DtoValue::Array(out)
    };

    let mut hero_pct_vec = Vec::with_capacity(t1.len() + t2.len());
    for u in t1.iter().chain(t2.iter()) {
        hero_pct_vec.push(DtoValue::map([
            ("hid", DtoValue::from(u.hid)),
            ("hp_percent", DtoValue::from(((u.cur_hp.max(0) * 100) / u.max_hp.max(1)).clamp(0, 100))),
            ("rage_percent", DtoValue::from(((i64::from(u.cur_rage.max(0)) * 100) / i64::from(u.max_rage.max(1))).clamp(0, 100))),
        ]));
    }
    let hero_percent_info = DtoValue::Array(hero_pct_vec);

    let build_stat_team = |units: &[CombatUnit], is_enemy: bool| {
        let mut all_damage = 0i64;
        let mut all_cure = 0i64;
        let mut info = Vec::with_capacity(units.len());
        for u in units {
            all_damage += u.damage_dealt;
            all_cure += u.cure_done;
            info.push(DtoValue::map([
                ("isEnemy", DtoValue::from(is_enemy)),
                ("hid", DtoValue::from(u.hid)),
                ("htid", DtoValue::from(u.htid as i64)),
                ("dress_id", DtoValue::from(u.dress_id)),
                ("awake_rank", DtoValue::from(u.awake_rank)),
                ("awake_level", DtoValue::from(u.awake_level)),
                ("numOfCure", DtoValue::from(u.cure_done)),
                ("numOfDamage", DtoValue::from(u.damage_dealt)),
                ("numOfBeDamage", DtoValue::from(u.damage_taken)),
                ("numOfKill", DtoValue::from(u.kills)),
            ]));
        }
        DtoValue::map([
            ("allCure", DtoValue::from(all_cure)),
            ("allDamage", DtoValue::from(all_damage)),
            ("info", DtoValue::Array(info)),
        ])
    };

    let fight_report_dto = DtoValue::map([
        ("brid", DtoValue::from(brid)),
        ("appraisal", DtoValue::from(appraisal)),
        ("result", DtoValue::from(u32::from(is_win))),
        ("isWin", DtoValue::from(is_win)),
        ("round", DtoValue::from(round.max(1))),
        ("attackRound", DtoValue::from(attack_round_counter.max(1))),
        ("runTime", DtoValue::from(0.01f64)),
        ("svnVersion", DtoValue::from(0u32)),
        ("csvSvnVersion", DtoValue::from(0u32)),
        (
            "fightBaseData",
            DtoValue::map([
                ("bgPic", DtoValue::array([DtoValue::from(1u32)])),
                ("appearance_type", DtoValue::Array(Vec::new())),
                ("fightCondition", DtoValue::Array(Vec::new())),
                ("showHero", DtoValue::Array(Vec::new())),
                ("isJump", DtoValue::from(true)),
            ]),
        ),
        ("serverData", server_attack_dto.clone()),
        ("arrReaction", arr_reaction_log),
        ("rageQueue", rage_queue),
        ("heroResoultInfo", DtoValue::array([DtoValue::map([("team1", team_res_dto(&t1)), ("team2", team_res_dto(&t2))])])),
        ("heroPercentInfo", hero_percent_info),
        ("statisticalDataInfo", DtoValue::map([("team1", build_stat_team(&t1, false)), ("team2", build_stat_team(&t2, true))])),
    ]);

    SimulatedBattle {
        brid,
        is_win,
        appraisal,
        stars,
        rounds: round.max(1),
        steps,
        server_attack_dto,
        fight_report_dto,
    }
}

fn extract_units_from_squad_and_lookup<'a, F>(
    utid: u32,
    player_level: u32,
    formation: &[u64; 6],
    mut squad_in: gserver_data::SquadCalcInput,
    get_hero: F,
) -> (Vec<CombatUnit>, u64)
where
    F: Fn(u64) -> Option<&'a HeroInstance>,
{
    let db = gserver_data::AuthenticGameDb::global();
    let unbumped_fc = if squad_in.slots[0].as_ref().is_some_and(|s| s.level < player_level) {
        let fc = db.compute_squad(&squad_in).total_fight_force;
        if let Some(ref mut lead_slot) = squad_in.slots[0] {
            lead_slot.level = player_level;
        }
        Some(fc)
    } else {
        None
    };
    let mut squad_out = db.compute_squad(&squad_in);
    let total_fc = unbumped_fc.unwrap_or(squad_out.total_fight_force);

    let mut units = Vec::with_capacity(6);
    for (slot, &hid) in formation.iter().enumerate() {
        if hid == 0 {
            continue;
        }
        let Some(hero) = get_hero(hid) else {
            continue;
        };
        let eff_level = if slot == 0 && hero.level < player_level { player_level } else { hero.level };
        let unit = if let Some(mut st) = squad_out.slot_stats[slot].take() {
            let immune_ids = std::mem::take(&mut st.immune_ids);
            CombatUnit::from_hero_parts(hero, eff_level, &st, immune_ids, slot as u32)
        } else {
            CombatUnit::from_hero_with_level_override(hero, eff_level, slot as u32)
        };
        units.push(unit);
    }
    if units.is_empty() {
        units.push(CombatUnit::from_hero(
            &HeroInstance::from_template(10_000_001, utid.max(1), player_level.max(1)),
            0,
        ));
    }
    (units, total_fc)
}

pub(super) fn extract_player_combat_units_with_fc(player: &PlayerState) -> (Vec<CombatUnit>, u64) {
    let squad_in = player.roster.build_squad_calc_input(player.uid, player.is_tm);
    extract_units_from_squad_and_lookup(
        player.utid,
        player.level,
        &player.roster.formation,
        squad_in,
        |hid| player.roster.heroes.get(&hid),
    )
}

pub fn extract_player_combat_units(player: &PlayerState) -> Vec<CombatUnit> {
    let mut squad_in = player.roster.build_squad_calc_input(player.uid, player.is_tm);
    if let Some(ref mut lead_slot) = squad_in.slots[0] {
        if lead_slot.level < player.level {
            lead_slot.level = player.level;
        }
    }
    let mut squad_out = gserver_data::AuthenticGameDb::global().compute_squad(&squad_in);
    let mut units = Vec::with_capacity(6);
    for (slot, &hid) in player.roster.formation.iter().enumerate() {
        if hid == 0 {
            continue;
        }
        let Some(hero) = player.roster.heroes.get(&hid) else {
            continue;
        };
        let eff_level = if slot == 0 && hero.level < player.level { player.level } else { hero.level };
        let unit = if let Some(mut st) = squad_out.slot_stats[slot].take() {
            let immune_ids = std::mem::take(&mut st.immune_ids);
            CombatUnit::from_hero_parts(hero, eff_level, &st, immune_ids, slot as u32)
        } else {
            CombatUnit::from_hero_with_level_override(hero, eff_level, slot as u32)
        };
        units.push(unit);
    }
    if units.is_empty() {
        units.push(CombatUnit::from_hero(
            &HeroInstance::from_template(10_000_001, player.utid.max(1), player.level.max(1)),
            0,
        ));
    }
    units
}

#[derive(Debug, Clone)]
pub(super) struct CombatPlayerSnapshot {
    pub(super) uid: u64,
    pub(super) is_tm: bool,
    pub(super) pid: String,
    pub(super) uname: String,
    pub(super) utid: u32,
    pub(super) level: u32,
    pub(super) vip: u32,
    pub(super) dress_id: u32,
    pub(super) formation: [u64; 6],
    pub(super) formation_heroes: Vec<HeroInstance>,
    pub(super) squad_base: Option<std::sync::Arc<gserver_data::SquadCalcInput>>,
}

impl CombatPlayerSnapshot {
    pub(super) fn from_player(p: &PlayerState) -> Self {
        let active_count = p.roster.formation.iter().filter(|&&hid| hid != 0).count();
        let mut formation_heroes = Vec::with_capacity(active_count);
        for &hid in &p.roster.formation {
            if hid != 0 && !formation_heroes.iter().any(|h: &HeroInstance| h.hid == hid) {
                if let Some(hero) = p.roster.heroes.get(&hid) {
                    formation_heroes.push(hero.clone());
                }
            }
        }
        Self {
            uid: p.uid,
            is_tm: p.is_tm,
            pid: p.pid.clone(),
            uname: p.uname.clone(),
            utid: p.utid,
            level: p.level,
            vip: p.vip,
            dress_id: p.dress_id,
            formation: p.roster.formation,
            formation_heroes,
            squad_base: p.roster.squad_base_arc(),
        }
    }

    pub(super) fn update_from_player(&mut self, p: &PlayerState) {
        self.uid = p.uid;
        self.is_tm = p.is_tm;
        if self.pid != p.pid {
            self.pid.clone_from(&p.pid);
        }
        if self.uname != p.uname {
            self.uname.clone_from(&p.uname);
        }
        self.utid = p.utid;
        self.level = p.level;
        self.vip = p.vip;
        self.dress_id = p.dress_id;
        self.squad_base = p.roster.squad_base_arc();
        self.formation = p.roster.formation;
        self.formation_heroes.clear();
        for &hid in &p.roster.formation {
            if hid != 0 && !self.formation_heroes.iter().any(|h| h.hid == hid) {
                if let Some(hero) = p.roster.heroes.get(&hid) {
                    self.formation_heroes.push(hero.clone());
                }
            }
        }
    }

    pub(super) fn hero_by_hid(&self, hid: u64) -> Option<&HeroInstance> {
        self.formation_heroes.iter().find(|h| h.hid == hid)
    }

    pub(super) fn lead_htid(&self) -> u32 {
        self.formation
            .iter()
            .copied()
            .find(|&hid| hid != 0)
            .and_then(|hid| self.hero_by_hid(hid))
            .map(|h| h.htid)
            .filter(|&htid| htid > 0)
            .unwrap_or_else(|| self.utid.max(1))
    }

    fn build_squad_calc_input(&self) -> gserver_data::SquadCalcInput {
        let mut squad = self
            .squad_base
            .as_deref()
            .cloned()
            .or_else(|| gserver_data::AuthenticGameDb::global().cached_player_squad_input(self.uid, self.is_tm))
            .unwrap_or_else(|| gserver_data::SquadCalcInput {
                is_tm: self.is_tm,
                ..gserver_data::SquadCalcInput::default()
            });
        squad.is_tm = self.is_tm;
        for (idx, &hid) in self.formation.iter().enumerate() {
            if hid == 0 {
                squad.slots[idx] = None;
                continue;
            }
            let Some(live_hero) = self.hero_by_hid(hid) else {
                squad.slots[idx] = None;
                continue;
            };
            let mut h_in = live_hero.to_calc_input();
            if let Some(prev_slot) = squad.slots[idx].take() {
                if h_in.arms.is_empty() {
                    h_in.arms = prev_slot.arms;
                }
                if h_in.spirits.is_empty() {
                    h_in.spirits = prev_slot.spirits;
                }
                if h_in.extra_equips.is_empty() {
                    h_in.extra_equips = prev_slot.extra_equips;
                }
                if prev_slot.hid == hid {
                    h_in.hero_star_level = h_in.hero_star_level.max(prev_slot.hero_star_level);
                    h_in.hero_star_pos = h_in.hero_star_pos.max(prev_slot.hero_star_pos);
                    h_in.gold_rank = prev_slot.gold_rank;
                    h_in.gold_level = prev_slot.gold_level;
                    h_in.dark_gold_rank = prev_slot.dark_gold_rank;
                    h_in.purple_gold_rank = prev_slot.purple_gold_rank;
                    h_in.color_gold_rank = prev_slot.color_gold_rank;
                    h_in.nirvana_gold_rank = prev_slot.nirvana_gold_rank;
                    h_in.gild_gold_rank = prev_slot.gild_gold_rank;
                    h_in.iron_gold_rank = prev_slot.iron_gold_rank;
                    if h_in.wash_attrs.is_empty() {
                        h_in.wash_attrs = prev_slot.wash_attrs;
                    }
                }
            }
            squad.slots[idx] = Some(h_in);
        }
        squad
    }

    pub(super) fn fight_force(&self) -> u64 {
        gserver_data::AuthenticGameDb::global()
            .compute_squad(&self.build_squad_calc_input())
            .total_fight_force
    }

    pub(super) fn extract_combat_units_with_fc(&self) -> (Vec<CombatUnit>, u64) {
        extract_units_from_squad_and_lookup(
            self.utid,
            self.level,
            &self.formation,
            self.build_squad_calc_input(),
            |hid| self.hero_by_hid(hid),
        )
    }
}

pub(super) fn normalize_protagonist_utid(utid: u32, uid: u64) -> u32 {
    if (1..=40).contains(&utid) { utid } else { 1 + (uid % 2) as u32 }
}

pub fn build_user_battle_dto(uid: u64, uname: &str, level: u32, vip: u32, fight_force: u64, dress_id: u32) -> DtoValue {
    build_user_battle_dto_with_utid(uid, uname, 1, level, vip, fight_force, dress_id)
}

pub fn build_user_battle_dto_with_utid(uid: u64, uname: &str, utid: u32, level: u32, vip: u32, fight_force: u64, dress_id: u32) -> DtoValue {
    DtoValue::map([
        ("uid", DtoValue::from(uid)),
        ("uname", DtoValue::from(uname)),
        ("utid", DtoValue::from(normalize_protagonist_utid(utid, uid))),
        ("level", DtoValue::from(level.max(1))),
        ("vip", DtoValue::from(vip)),
        ("fight_force", DtoValue::from(fight_force)),
        ("dress_id", DtoValue::from(dress_id)),
        ("quality", DtoValue::from(4u32)),
        ("soul_stone_power", DtoValue::from(0u32)),
        ("soulJadeQi", DtoValue::from(0u32)),
        ("generalBookAttrFightForce", DtoValue::from(0u32)),
    ])
}
