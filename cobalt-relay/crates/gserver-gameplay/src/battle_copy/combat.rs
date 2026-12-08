use std::collections::{BTreeMap, BTreeSet, HashMap};
use std::io::{Read, Write};
use std::sync::OnceLock;

use flate2::read::ZlibDecoder;
use flate2::write::ZlibEncoder;
use flate2::Compression;

use crate::mail::RewardEntry;
use crate::player::{HeroInstance, PlayerState};
use crate::protocol::{decode_amf3, encode_amf3, DtoValue};

pub fn encode_zlib_amf3(val: &DtoValue) -> Vec<u8> {
    let raw = encode_amf3(val);
    let mut enc = ZlibEncoder::new(Vec::with_capacity(raw.len() + 32), Compression::default());
    enc.write_all(&raw).expect("zlib compress");
    enc.finish().expect("zlib finish")
}

pub fn decode_zlib_amf3(blob: &[u8]) -> Result<DtoValue, &'static str> {
    let mut raw = Vec::new();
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

pub(super) static STAGE_MONSTERS_TABLE: OnceLock<HashMap<u32, Vec<(u32, u32)>>> = OnceLock::new();

pub(super) fn stage_monsters_table() -> &'static HashMap<u32, Vec<(u32, u32)>> {
    STAGE_MONSTERS_TABLE.get_or_init(|| {
        let mut map = HashMap::with_capacity(4800);
        for line in crate::decode_zlib_str(include_bytes!("../data/stage_monsters.tsv.zlib")).lines() {
            let Some((sid_str, units_str)) = line.split_once('\t') else { continue; };
            let Ok(sid) = sid_str.trim().parse::<u32>() else { continue; };
            let units: Vec<(u32, u32)> = units_str
                .split(',')
                .filter_map(|p| p.split_once(':'))
                .filter_map(|(h, p)| Some((h.parse().ok()?, p.parse().ok()?)))
                .collect();
            if !units.is_empty() {
                map.insert(sid, units);
            }
        }
        map
    })
}

pub fn stage_monster_htids(copy_id: u32) -> (u32, u32) {
    if let Some(entries) = stage_monsters_table().get(&copy_id) {
        if entries.len() >= 2 {
            return (entries[0].0, entries[1].0);
        } else if let Some(&(first, _)) = entries.first() {
            return (first, first);
        }
    }
    match copy_id {
        100_001 => (100_001, 100_002),
        100_101 => (1_010_111, 1_010_113),
        100_102 => (1_020_111, 1_020_113),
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
    if let Some(entries) = stage_monsters_table().get(&copy_id) {
        return entries
            .iter()
            .enumerate()
            .map(|(idx, &(htid, pos))| CombatUnit::monster(hid_base + idx as u64, htid, pos, monster_lv))
            .collect();
    }
    let (m1, m2) = stage_monster_htids(copy_id);
    vec![CombatUnit::monster(hid_base, m1, 0, monster_lv), CombatUnit::monster(hid_base + 1, m2, 1, monster_lv)]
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

pub fn build_authentic_mode_team2(monsters: &[(u32, u8)], hid_base: u64, monster_lv: u32, fallback_htid: u32) -> Vec<CombatUnit> {
    if !monsters.is_empty() {
        return monsters
            .iter()
            .enumerate()
            .map(|(idx, &(htid, pos))| CombatUnit::monster(hid_base + idx as u64, htid, u32::from(pos), monster_lv.max(1)))
            .collect();
    }
    vec![CombatUnit::monster(hid_base, fallback_htid, 0, monster_lv.max(1))]
}

pub fn build_authentic_stage_drops(copy_id: u32, is_tm: bool, player_level: u32, seed: u64) -> Vec<RewardEntry> {
    let stage_idx = (copy_id % 100).max(1);
    let lv = player_level.max(1);
    if let Some(st) = gserver_data::authentic_stage(copy_id, is_tm) {
        let copper = i64::from(st.copper_base).saturating_add(i64::from(st.copper_lv).saturating_mul(i64::from(lv))).max(1_500);
        let mut drops = vec![RewardEntry::Copper(copper), RewardEntry::HeroSoul(50 + u64::from(stage_idx) * 10)];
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
                for &tid in &st.show_loops {
                    if matches!(tid, 19_178..=19_181) {
                        drops.push(RewardEntry::Item { tid, qty: 1 });
                        granted_chest = true;
                    }
                }
                let mat_pool: Vec<u32> = st.show_loops.iter().copied().filter(|&tid| !matches!(tid, 19_178..=19_181) && Some(tid) != added_tid).collect();
                if !mat_pool.is_empty() {
                    drops.push(RewardEntry::Item { tid: mat_pool[pick_idx % mat_pool.len()], qty: 1 });
                } else if !granted_chest {
                    drops.push(RewardEntry::Item { tid: st.show_loops[pick_idx % st.show_loops.len()], qty: 1 });
                }
            } else {
                let candidates: Vec<u32> = st.show_loops.iter().copied().filter(|&tid| Some(tid) != added_tid).collect();
                let pool = if candidates.is_empty() { &st.show_loops[..] } else { &candidates[..] };
                drops.push(RewardEntry::Item { tid: pool[pick_idx % pool.len()], qty: 1 });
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
    pub htid: u32,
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
    pub pdef: i64,
    pub mdef: i64,
    pub speed: i64,
    pub final_dmg: i64,
    pub final_avoid: i64,
    pub hit: i64,
    pub crit: i64,
    pub dodge: i64,
    pub cur_rage: i32,
    pub max_rage: i32,
    pub rage_cost: i32,
    pub normal_skill_id: u32,
    pub rage_skill_id: u32,
    pub damage_dealt: i64,
    pub damage_taken: i64,
    pub kills: u32,
}

impl CombatUnit {
    pub fn from_hero(hero: &HeroInstance, position: u32) -> Self {
        let st = gserver_data::AuthenticGameDb::global()
            .compute_single_hero(&hero.to_calc_input(), false);
        Self::from_hero_with_stats(hero, &st, position)
    }

    pub fn from_hero_with_stats(
        hero: &HeroInstance,
        st: &gserver_data::HeroCombatStats,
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
        Self {
            hid: hero.hid,
            htid: safe_htid,
            position: position.min(5),
            level: hero.level.max(1),
            country: hero.country.clamp(1, 4),
            dress_id: hero.dress_id,
            star_lv: u32::from(st.star_lv).max(hero.quality.max(1)),
            evolve_level: hero.evolve_level,
            awake_rank: hero.awake_rank,
            awake_level: hero.awake_level,
            atk_type: st.atk_type,
            max_hp,
            cur_hp,
            atk: st.effective_atk.max(10),
            pdef: st.pdef.max(0),
            mdef: st.mdef.max(0),
            speed: st.speed.max(1),
            final_dmg: st.final_dmg,
            final_avoid: st.final_avoid,
            hit: st.hit.max(1_000),
            crit: st.crit.max(0),
            dodge: st.dodge.max(0),
            cur_rage: 50,
            max_rage: 100,
            rage_cost: 100,
            normal_skill_id: pick(hero.normal_skill_id, canonical.normal_skill_id),
            rage_skill_id: pick(hero.rage_skill_id, canonical.rage_skill_id),
            damage_dealt: 0,
            damage_taken: 0,
            kills: 0,
        }
    }

    pub fn monster(hid: u64, htid: u32, position: u32, level: u32) -> Self {
        let safe_htid = if is_valid_hero_template_id(htid) || htid >= 100_001 {
            htid
        } else {
            VALID_MONSTER_HTIDS[(htid as usize) % VALID_MONSTER_HTIDS.len()]
        };
        let lv = i64::from(level.max(1));
        let max_hp = 80 + lv * 22;
        let (normal_skill_id, rage_skill_id) = gserver_data::resolve_unit_or_monster_battle_skills(safe_htid);
        let country = gserver_data::hero_skill_entry_by_htid(safe_htid).filter(|e| e.country > 0).map_or(4, |e| u32::from(e.country));
        let atk_type = gserver_data::AuthenticGameDb::global()
            .hero_row(safe_htid, false)
            .map_or(1, |r| r.atk_type);
        Self {
            hid,
            htid: safe_htid,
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
            atk: 10 + lv * 2,
            pdef: 3 + lv / 2,
            mdef: 3 + lv / 2,
            speed: 85 + lv,
            final_dmg: 0,
            final_avoid: 0,
            hit: 10_000,
            crit: 0,
            dodge: 0,
            cur_rage: 50,
            max_rage: 100,
            rage_cost: 100,
            normal_skill_id,
            rage_skill_id,
            damage_dealt: 0,
            damage_taken: 0,
            kills: 0,
        }
    }

    pub fn is_alive(&self) -> bool { self.cur_hp > 0 }

    pub fn to_unit_dto(&self) -> DtoValue {
        DtoValue::map([
            ("hid", DtoValue::from(self.hid)),
            ("htid", DtoValue::from(self.htid)),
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
            ("dress_id", DtoValue::from(self.dress_id)),
            ("dress", DtoValue::from(self.dress_id)),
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
            ("ImmuneIds", DtoValue::array(Vec::<DtoValue>::new())),
            ("hpBase", DtoValue::from(self.max_hp.max(1))),
            ("meleeAtkBase", DtoValue::from(self.atk)),
            ("magicAtkBase", DtoValue::from(self.atk)),
            ("meleeDefBase", DtoValue::from(self.pdef)),
            ("magicDefBase", DtoValue::from(self.mdef)),
            ("generalAtkBase", DtoValue::from(self.atk)),
            ("speedBase", DtoValue::from(self.speed)),
            ("initRage", DtoValue::from(self.cur_rage)),
            ("rageTop", DtoValue::from(self.max_rage)),
            ("finalDamage", DtoValue::from(self.final_dmg.max(0))),
            ("finalAvoid", DtoValue::from(self.final_avoid.max(0))),
            ("hit", DtoValue::from(self.hit)),
            ("crit", DtoValue::from(self.crit)),
            ("dodge", DtoValue::from(self.dodge)),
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
    pub fn to_amf3_report_bytes(&self) -> Vec<u8> { encode_amf3(&self.fight_report_dto) }
    pub fn to_zlib_amf3_report_bytes(&self) -> Vec<u8> { encode_zlib_amf3(&self.fight_report_dto) }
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

pub(super) fn ensure_disjoint_team_hids(team1: &[CombatUnit], team2: &[CombatUnit]) -> Vec<CombatUnit> {
    let mut seen: BTreeSet<u64> = team1.iter().map(|u| u.hid).collect();
    let mut fixed = team2.to_vec();
    for (idx, u) in fixed.iter_mut().enumerate() {
        if u.hid == 0 || seen.contains(&u.hid) {
            let mut cand = 90_000_001u64 + idx as u64;
            while seen.contains(&cand) {
                cand += 1;
            }
            u.hid = cand;
        }
        seen.insert(u.hid);
    }
    fixed
}

pub fn build_stage_extra_monsters(stage_id: u32, team1_units: &[CombatUnit], monster_lv: u32) -> BTreeMap<String, DtoValue> {
    let mut extra = BTreeMap::new();
    for &mid in gserver_data::stage_extra_monsters(stage_id) {
        if mid == 1 {
            if let Some(hero) = team1_units.iter().find(|u| gserver_data::is_protagonist_htid(u.htid)).or_else(|| team1_units.first()) {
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
    let safe_team2 = ensure_disjoint_team_hids(team1_units, team2_units);
    let build_team_dto = |units: &[CombatUnit]| {
        let arr_hero: BTreeMap<String, DtoValue> = units.iter().enumerate().map(|(i, u)| ((i + 1).to_string(), u.to_unit_dto())).collect();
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
        ("arrTeam2", DtoValue::array([build_team_dto(&safe_team2)])),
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

fn execute_slot_strike(
    attackers: &mut [CombatUnit],
    defenders: &mut [CombatUnit],
    slot: usize,
    rage_mult_tenths: i64,
    round: u32,
    attack_round_counter: &mut u32,
    steps: &mut Vec<BattleStep>,
) {
    let Some(a_idx) = attackers.iter().position(|u| u.is_alive() && u.position as usize == slot) else { return; };
    let Some(d_idx) = defenders.iter().position(CombatUnit::is_alive) else { return; };
    *attack_round_counter += 1;
    let a = &mut attackers[a_idx];
    let d = &mut defenders[d_idx];
    let use_rage = a.cur_rage >= a.rage_cost;
    let (skill_id, skill_index) = if use_rage {
        a.cur_rage -= a.rage_cost;
        (a.rage_skill_id, 2u32)
    } else {
        a.cur_rage = (a.cur_rage + 50).min(a.max_rage);
        (a.normal_skill_id, 1u32)
    };
    let def_stat = if a.atk_type == 2 { d.mdef } else { d.pdef };
    let base_dmg = (a.atk - def_stat / 2).max(a.atk / 5).max(1);
    let scaled_dmg = if use_rage { base_dmg * rage_mult_tenths / 10 } else { base_dmg };
    let dmg = (scaled_dmg + a.final_dmg - d.final_avoid).max(1);
    d.cur_hp = (d.cur_hp - dmg).max(0);
    a.damage_dealt += dmg;
    d.damage_taken += dmg;
    if d.cur_hp == 0 {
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
    let safe_initial_t2 = ensure_disjoint_team_hids(initial_team1, initial_team2);
    let server_attack_dto = build_attack_server_dto_with_extra(brid, is_pvp, initial_team1, &safe_initial_t2, user1_dto, user2_dto, drops, extra_monsters);

    let (mut t1, mut t2, mut steps) = (initial_team1.to_vec(), safe_initial_t2, Vec::new());
    let (mut round, mut attack_round_counter) = (0u32, 0u32);

    while round < 20 && t1.iter().any(CombatUnit::is_alive) && t2.iter().any(CombatUnit::is_alive) {
        round += 1;
        for slot in 0..6usize {
            execute_slot_strike(&mut t1, &mut t2, slot, 22, round, &mut attack_round_counter, &mut steps);
            if !t2.iter().any(CombatUnit::is_alive) {
                break;
            }
            execute_slot_strike(&mut t2, &mut t1, slot, 20, round, &mut attack_round_counter, &mut steps);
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

    let arr_reaction_log = DtoValue::Array(
        steps
            .iter()
            .map(|s| {
                DtoValue::map([
                    ("round", DtoValue::from(s.round)),
                    ("attackRound", DtoValue::from(s.attack_round)),
                    ("atk", DtoValue::from(s.attacker_hid)),
                    ("skillIndex", DtoValue::from(s.skill_index)),
                    ("skillId", DtoValue::from(s.skill_id)),
                    ("arrReaction", reaction_arr(s)),
                ])
            })
            .collect(),
    );

    let rage_queue = DtoValue::Array(
        steps
            .iter()
            .filter(|s| s.is_rage_skill)
            .map(|s| {
                DtoValue::map([
                    ("round", DtoValue::from(s.round)),
                    ("attackRound", DtoValue::from(s.attack_round)),
                    ("attackRoundNum", DtoValue::from(s.attack_round)),
                    ("atk", DtoValue::from(s.attacker_hid)),
                    ("hid", DtoValue::from(s.attacker_hid)),
                    ("skillIndex", DtoValue::from(s.skill_index)),
                    ("skillId", DtoValue::from(s.skill_id)),
                    ("fireRageType", DtoValue::from(1u32)),
                    ("isUserJump", DtoValue::from(false)),
                    ("arrReaction", reaction_arr(s)),
                ])
            })
            .collect(),
    );

    let team_res_dto = |units: &[CombatUnit]| {
        DtoValue::Array(
            units
                .iter()
                .map(|u| {
                    DtoValue::map([
                        ("hid", DtoValue::from(u.hid)),
                        ("curHp", DtoValue::from(u.cur_hp)),
                        ("maxHp", DtoValue::from(u.max_hp)),
                        ("costHp", DtoValue::from((u.max_hp - u.cur_hp).max(0))),
                        ("curRage", DtoValue::from(u.cur_rage)),
                        ("curGildedEnergy", DtoValue::from(0u32)),
                    ])
                })
                .collect(),
        )
    };

    let hero_percent_info = DtoValue::Array(
        t1.iter()
            .chain(t2.iter())
            .map(|u| {
                DtoValue::map([
                    ("hid", DtoValue::from(u.hid)),
                    ("hp_percent", DtoValue::from(((u.cur_hp.max(0) * 100) / u.max_hp.max(1)).clamp(0, 100))),
                    ("rage_percent", DtoValue::from(((i64::from(u.cur_rage.max(0)) * 100) / i64::from(u.max_rage.max(1))).clamp(0, 100))),
                ])
            })
            .collect(),
    );

    let build_stat_team = |units: &[CombatUnit], is_enemy: bool| {
        let all_damage: i64 = units.iter().map(|u| u.damage_dealt).sum();
        let info = units
            .iter()
            .map(|u| {
                DtoValue::map([
                    ("isEnemy", DtoValue::from(is_enemy)),
                    ("hid", DtoValue::from(u.hid)),
                    ("htid", DtoValue::from(u.htid)),
                    ("dress_id", DtoValue::from(u.dress_id)),
                    ("awake_rank", DtoValue::from(u.awake_rank)),
                    ("awake_level", DtoValue::from(u.awake_level)),
                    ("numOfCure", DtoValue::from(0i64)),
                    ("numOfDamage", DtoValue::from(u.damage_dealt)),
                    ("numOfBeDamage", DtoValue::from(u.damage_taken)),
                    ("numOfKill", DtoValue::from(u.kills)),
                ])
            })
            .collect();
        DtoValue::map([("allCure", DtoValue::from(0i64)), ("allDamage", DtoValue::from(all_damage)), ("info", DtoValue::Array(info))])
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

pub fn extract_player_combat_units(player: &PlayerState) -> Vec<CombatUnit> {
    let squad_out = player.compute_squad_combat_output();
    let mut units: Vec<CombatUnit> = player
        .roster
        .formation
        .iter()
        .enumerate()
        .filter(|&(_, &hid)| hid != 0)
        .filter_map(|(slot, hid)| {
            let hero = player.roster.heroes.get(hid)?;
            if let Some(ref st) = squad_out.slot_stats[slot] {
                Some(CombatUnit::from_hero_with_stats(hero, st, slot as u32))
            } else {
                Some(CombatUnit::from_hero(hero, slot as u32))
            }
        })
        .collect();
    if units.is_empty() {
        units.push(CombatUnit::from_hero(&HeroInstance::from_template(10_000_001, player.utid.max(1), player.level.max(1)), 0));
    }
    units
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
