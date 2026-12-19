//! Battle companion serialization for Thần thú (`arrGodAnimalInfo` / `arrGodAnimalSkill`),
//! Thánh thú / Huyền thú (`arrTopAnimalInfo` / `arrTopAnimalSkill` / `arrGodAnimalAngerPer`),
//! and Quân sư (`arrCounsellor`).
//!
//! Wire format matches `FightProxy.lua:_creatTeamInfo`, `GodAnimalUnit.lua:init`,
//! `TopAnimalUnit.lua:init`, `GodAnimalSkillManager.lua`, `TopAnimalManager.lua`,
//! and `UnitFactory.lua:creatUnit`.

use std::collections::{BTreeMap, HashMap};
use std::sync::{OnceLock, RwLock};

use gserver_player::{BagItem, JsonValue as PlayerJson, PlayerProfile};

use crate::protocol::DtoValue;

/// Equipped Thần thú (`formation.godanimal`) entry serialized into battle team DTOs.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct GodAnimalCompanion {
    pub slot: u8,
    pub item_template_id: u32,
    pub reinforce_level: u32,
    pub star_level: u32,
}

/// Equipped Thánh thú / Huyền thú (`formation.topanimal`) entry serialized into battle team DTOs.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct TopAnimalCompanion {
    pub slot: u8,
    pub item_template_id: u32,
    pub reinforce_level: u32,
    pub star_level: u32,
}

/// Equipped Quân sư (`formation.counsellor`) entry serialized into `arrCounsellor`.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CounsellorCompanion {
    pub slot: u8,
    pub item_id: u64,
    pub item_template_id: u32,
    pub progress_level: u32,
    pub star_level: u32,
    pub awake_level: u32,
}

/// Complete set of battle companions for one side of a battle.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct BattleTeamCompanions {
    pub god_animals: Vec<GodAnimalCompanion>,
    pub top_animals: Vec<TopAnimalCompanion>,
    pub counsellors: Vec<CounsellorCompanion>,
}

impl BattleTeamCompanions {
    #[inline]
    pub fn is_empty(&self) -> bool {
        self.god_animals.is_empty() && self.top_animals.is_empty() && self.counsellors.is_empty()
    }

    /// Populates `arrGodAnimalInfo`, `arrGodAnimalSkill`, `arrTopAnimalInfo`,
    /// `arrTopAnimalSkill`, and (when non-empty) `arrGodAnimalAngerPer` and `arrCounsellor`
    /// onto `team_map`.
    ///
    /// When `self.is_empty()`, leaves the empty defaults untouched so golden corpus
    /// battle payloads remain byte-for-byte identical.
    pub fn apply_to_team_dto(
        &self,
        team_map: &mut BTreeMap<String, DtoValue>,
        team_idx: u8,
        existing_hids: &[u64],
    ) {
        if self.is_empty() {
            return;
        }

        let mut arr_god_info = BTreeMap::new();
        let mut arr_god_skill = BTreeMap::new();
        let mut god_seq = 0u32;
        for ga in &self.god_animals {
            let Some(spec) = lookup_god_animal_spec(ga.item_template_id) else {
                continue;
            };
            god_seq += 1;
            let key = god_seq.to_string();
            let lv = i64::from(ga.reinforce_level);
            let star = i64::from(ga.star_level);
            let final_hp = spec.base[0] + spec.grow[0] * lv + spec.star[0] * star;
            let final_atk = spec.base[1] + spec.grow[1] * lv + spec.star[1] * star;
            let final_pdef = spec.base[2] + spec.grow[2] * lv + spec.star[2] * star;
            let final_mdef = spec.base[3] + spec.grow[3] * lv + spec.star[3] * star;

            arr_god_info.insert(
                key.clone(),
                DtoValue::map([
                    ("item_template_id", DtoValue::from(ga.item_template_id)),
                    ("finalHp", DtoValue::from(final_hp)),
                    ("finalAtk", DtoValue::from(final_atk)),
                    ("finalMeleeDef", DtoValue::from(final_pdef)),
                    ("finalMagicDef", DtoValue::from(final_mdef)),
                ]),
            );

            let angry_skill = spec.com_atk + 1 + ga.star_level.min(7);
            arr_god_skill.insert(
                key,
                DtoValue::array([
                    DtoValue::array([DtoValue::from(spec.com_atk), DtoValue::from(1u32)]),
                    DtoValue::array([DtoValue::from(angry_skill), DtoValue::from(1u32)]),
                ]),
            );
        }
        if !arr_god_info.is_empty() {
            team_map.insert("arrGodAnimalInfo".into(), DtoValue::Map(arr_god_info));
            team_map.insert("arrGodAnimalSkill".into(), DtoValue::Map(arr_god_skill));
        }

        let mut arr_top_info = BTreeMap::new();
        let mut arr_top_skill = BTreeMap::new();
        let mut arr_god_anger_per = BTreeMap::new();
        let mut top_seq = 0u32;
        for ta in &self.top_animals {
            let Some(spec) = lookup_top_animal_spec(ta.item_template_id) else {
                continue;
            };
            top_seq += 1;
            let key = top_seq.to_string();
            let lv = i64::from(ta.reinforce_level);
            let star = i64::from(ta.star_level);
            let final_hp = spec.base[0] + spec.grow[0] * lv + spec.star[0] * star;
            let final_atk = spec.base[1] + spec.grow[1] * lv + spec.star[1] * star;
            let final_pdef = spec.base[2] + spec.grow[2] * lv + spec.star[2] * star;
            let final_mdef = spec.base[3] + spec.grow[3] * lv + spec.star[3] * star;

            arr_top_info.insert(
                key.clone(),
                DtoValue::map([
                    ("item_template_id", DtoValue::from(ta.item_template_id)),
                    ("finalHp", DtoValue::from(final_hp)),
                    ("finalAtk", DtoValue::from(final_atk)),
                    ("finalMeleeDef", DtoValue::from(final_pdef)),
                    ("finalMagicDef", DtoValue::from(final_mdef)),
                ]),
            );

            let angry_skill = spec.com_atk + 1 + ta.star_level.min(8);
            arr_top_skill.insert(
                key.clone(),
                DtoValue::array([
                    DtoValue::array([DtoValue::from(spec.com_atk), DtoValue::from(1u32)]),
                    DtoValue::array([DtoValue::from(angry_skill), DtoValue::from(1u32)]),
                ]),
            );

            let anger_per = spec.decrease_godanimal_angry_atk[ta.star_level.min(8) as usize];
            if anger_per > 0 {
                arr_god_anger_per.insert(key, DtoValue::from(anger_per));
            }
        }
        if !arr_top_info.is_empty() {
            team_map.insert("arrTopAnimalInfo".into(), DtoValue::Map(arr_top_info));
            team_map.insert("arrTopAnimalSkill".into(), DtoValue::Map(arr_top_skill));
        }
        if !arr_god_anger_per.is_empty() {
            team_map.insert(
                "arrGodAnimalAngerPer".into(),
                DtoValue::Map(arr_god_anger_per),
            );
        }

        let mut arr_counsellor = BTreeMap::new();
        let mut couns_seq = 0u32;
        let counsellor_positions = [17u32, 16u32, 18u32];
        for c in &self.counsellors {
            let Some(spec) = lookup_counsellor_spec(c.item_template_id) else {
                continue;
            };
            couns_seq += 1;
            let mut hid = 700_000_000u64 + u64::from(team_idx) * 1_000 + u64::from(couns_seq);
            while existing_hids.contains(&hid) {
                hid += 100;
            }
            let pos = counsellor_positions[((couns_seq - 1) as usize) % counsellor_positions.len()];
            let lv = i64::from(c.progress_level.max(1));
            let star = i64::from(c.star_level);
            let scale_num = 100 + lv * 5 + star * 10;
            let max_hp = ((spec.base[0] * scale_num) / 100).max(10_000);
            let gen_atk = ((spec.base[1] * scale_num) / 100).max(1_000);
            let pdef = ((spec.base[2] * scale_num) / 100).max(500);
            let mdef = ((spec.base[3] * scale_num) / 100).max(500);

            arr_counsellor.insert(
                couns_seq.to_string(),
                DtoValue::map([
                    ("hid", DtoValue::from(hid)),
                    ("htid", DtoValue::from(i64::from(spec.hero_id))),
                    ("position", DtoValue::from(pos)),
                    ("level", DtoValue::from(c.progress_level.max(1))),
                    ("maxHp", DtoValue::from(max_hp)),
                    ("curHp", DtoValue::from(max_hp)),
                    ("currHp", DtoValue::from(max_hp)),
                    ("country", DtoValue::from(spec.country)),
                    ("maxRage", DtoValue::from(100u32)),
                    ("curRage", DtoValue::from(50u32)),
                    ("rage", DtoValue::from(50u32)),
                    ("rage_cost", DtoValue::from(100u32)),
                    ("dress_id", DtoValue::from(0u32)),
                    ("dress", DtoValue::from(0u32)),
                    ("star_lv", DtoValue::from(spec.quality)),
                    ("evolve_level", DtoValue::from(c.star_level)),
                    ("awake_rank", DtoValue::from(c.awake_level)),
                    ("awake_level", DtoValue::from(0u32)),
                    ("gold_rank", DtoValue::from(0u32)),
                    ("gold_level", DtoValue::from(0u32)),
                    ("normalSkill", DtoValue::from(spec.com_atk)),
                    ("rageSkill", DtoValue::from(spec.angry_atk)),
                    (
                        "arrSkill",
                        DtoValue::array([
                            DtoValue::array([DtoValue::from(spec.com_atk), DtoValue::from(1u32)]),
                            DtoValue::array([DtoValue::from(spec.angry_atk), DtoValue::from(1u32)]),
                        ]),
                    ),
                    ("ImmuneIds", DtoValue::Array(Vec::new())),
                    ("hpBase", DtoValue::from(max_hp)),
                    ("meleeAtkBase", DtoValue::from(0i64)),
                    ("magicAtkBase", DtoValue::from(0i64)),
                    ("meleeDefBase", DtoValue::from(pdef)),
                    ("magicDefBase", DtoValue::from(mdef)),
                    ("leadBase", DtoValue::from(100i64)),
                    ("forceBase", DtoValue::from(100i64)),
                    ("intellectBase", DtoValue::from(100i64)),
                    ("generalAtkBase", DtoValue::from(gen_atk)),
                    ("speedBase", DtoValue::from(100i64)),
                    ("initRage", DtoValue::from(50u32)),
                    ("rageTop", DtoValue::from(100u32)),
                    ("finalDamage", DtoValue::from(0i64)),
                    ("finalUndamage", DtoValue::from(0i64)),
                    ("hit", DtoValue::from(0i64)),
                    ("crit", DtoValue::from(0i64)),
                    ("parry", DtoValue::from(0i64)),
                    ("dodge", DtoValue::from(0i64)),
                    ("critResist", DtoValue::from(0i64)),
                    ("parryResist", DtoValue::from(0i64)),
                    ("parryUndamageRatio", DtoValue::from(5_000i64)),
                    ("critDamageRatio", DtoValue::from(5_000i64)),
                ]),
            );
        }
        if !arr_counsellor.is_empty() {
            team_map.insert("arrCounsellor".into(), DtoValue::Map(arr_counsellor));
        }
    }
}

fn read_item_u32(item: &BagItem, key: &str, default: u32) -> u32 {
    item.va_item_text
        .get(key)
        .and_then(PlayerJson::as_u64)
        .map_or(default, |v| v.min(u64::from(u32::MAX)) as u32)
}

/// Extracts equipped battle companions (Thần thú, Thánh thú, Quân sư) from a `PlayerProfile`.
pub fn extract_battle_companions_from_profile(profile: &PlayerProfile) -> BattleTeamCompanions {
    let mut god_animals = Vec::new();
    for (&slot, opt) in &profile.formation.godanimal {
        if let Some(item) = opt.as_ref() {
            if item.item_template_id > 0 {
                god_animals.push(GodAnimalCompanion {
                    slot,
                    item_template_id: item.item_template_id,
                    reinforce_level: read_item_u32(item, "reinforce_level", 1),
                    star_level: read_item_u32(item, "star_level", 0),
                });
            }
        }
    }

    let mut top_animals = Vec::new();
    for (&slot, opt) in &profile.formation.topanimal {
        if let Some(item) = opt.as_ref() {
            if item.item_template_id > 0 {
                top_animals.push(TopAnimalCompanion {
                    slot,
                    item_template_id: item.item_template_id,
                    reinforce_level: read_item_u32(item, "reinforce_level", 1),
                    star_level: read_item_u32(item, "star_level", 0),
                });
            }
        }
    }

    let mut counsellors = Vec::new();
    for (&slot, item) in &profile.formation.counsellor {
        if item.item_template_id > 0 {
            counsellors.push(CounsellorCompanion {
                slot,
                item_id: item.item_id,
                item_template_id: item.item_template_id,
                progress_level: read_item_u32(item, "progress_level", 1),
                star_level: read_item_u32(item, "star_level", 0),
                awake_level: read_item_u32(item, "counsellor_awake", 0),
            });
        }
    }

    BattleTeamCompanions {
        god_animals,
        top_animals,
        counsellors,
    }
}

static BATTLE_COMPANION_CACHE: OnceLock<RwLock<HashMap<u64, BattleTeamCompanions>>> =
    OnceLock::new();

fn companion_cache() -> &'static RwLock<HashMap<u64, BattleTeamCompanions>> {
    BATTLE_COMPANION_CACHE.get_or_init(|| RwLock::new(HashMap::new()))
}

/// Stores (or clears when empty) a player's equipped battle companions in the process cache.
pub fn cache_player_battle_companions(uid: u64, companions: BattleTeamCompanions) {
    if uid == 0 {
        return;
    }
    if let Ok(mut guard) = companion_cache().write() {
        if companions.is_empty() {
            guard.remove(&uid);
        } else {
            guard.insert(uid, companions);
        }
    }
}

/// Extracts and caches equipped battle companions from `profile` under `profile.uid`.
pub fn cache_player_battle_companions_from_profile(profile: &PlayerProfile) {
    cache_player_battle_companions_from_profile_for_uid(profile.uid, profile);
}

/// Extracts and caches equipped battle companions from `profile` under `uid`.
pub fn cache_player_battle_companions_from_profile_for_uid(uid: u64, profile: &PlayerProfile) {
    let companions = extract_battle_companions_from_profile(profile);
    cache_player_battle_companions(uid, companions);
}

/// Looks up cached battle companions for `uid`.
pub fn cached_player_battle_companions(uid: u64) -> Option<BattleTeamCompanions> {
    if uid == 0 {
        return None;
    }
    companion_cache()
        .read()
        .ok()
        .and_then(|guard| guard.get(&uid).cloned())
}

#[derive(Clone, Copy)]
struct GodAnimalSpec {
    tid: u32,
    com_atk: u32,
    /// `[finalHp, finalAtk, finalMeleeDef, finalMagicDef]`
    base: [i64; 4],
    grow: [i64; 4],
    star: [i64; 4],
}

fn lookup_god_animal_spec(tid: u32) -> Option<&'static GodAnimalSpec> {
    GOD_ANIMAL_SPECS
        .binary_search_by_key(&tid, |s| s.tid)
        .ok()
        .map(|idx| &GOD_ANIMAL_SPECS[idx])
}

#[derive(Clone, Copy)]
struct TopAnimalSpec {
    tid: u32,
    com_atk: u32,
    /// `[finalHp, finalAtk, finalMeleeDef, finalMagicDef]`
    base: [i64; 4],
    grow: [i64; 4],
    star: [i64; 4],
    decrease_godanimal_angry_atk: [u32; 9],
}

const TOP_ANIMAL_SPECS: &[TopAnimalSpec] = &[
    TopAnimalSpec {
        tid: 5_400_001,
        com_atk: 23_003_001,
        base: [100_000, 10_000, 10_000, 10_000],
        grow: [10_000, 1_000, 1_000, 1_000],
        star: [250_000, 25_000, 25_000, 25_000],
        decrease_godanimal_angry_atk: [3000, 3000, 5000, 5000, 7000, 7000, 9000, 9000, 10000],
    },
    TopAnimalSpec {
        tid: 5_400_002,
        com_atk: 23_004_001,
        base: [100_000, 10_000, 10_000, 10_000],
        grow: [10_000, 1_000, 1_000, 1_000],
        star: [250_000, 25_000, 25_000, 25_000],
        decrease_godanimal_angry_atk: [3000, 3000, 5000, 5000, 7000, 7000, 9000, 9000, 10000],
    },
];

fn lookup_top_animal_spec(tid: u32) -> Option<&'static TopAnimalSpec> {
    TOP_ANIMAL_SPECS.iter().find(|s| s.tid == tid)
}

#[derive(Clone, Copy)]
struct CounsellorSpec {
    tid: u32,
    hero_id: u32,
    country: u32,
    quality: u32,
    com_atk: u32,
    angry_atk: u32,
    /// `[finalHp, finalAtk, finalMeleeDef, finalMagicDef]`
    base: [i64; 4],
}

const COUNSELLOR_SPECS: &[CounsellorSpec] = &[
    CounsellorSpec {
        tid: 4_300_001,
        hero_id: 10_103,
        country: 1,
        quality: 7,
        com_atk: 5_910_102,
        angry_atk: 5_910_101,
        base: [36_300, 9_060, 1_810, 1_810],
    },
    CounsellorSpec {
        tid: 4_300_002,
        hero_id: 10_104,
        country: 3,
        quality: 8,
        com_atk: 5_910_202,
        angry_atk: 5_910_201,
        base: [60_000, 6_000, 4_000, 4_000],
    },
    CounsellorSpec {
        tid: 4_300_003,
        hero_id: 10_105,
        country: 3,
        quality: 9,
        com_atk: 5_910_302,
        angry_atk: 5_910_301,
        base: [58_000, 7_250, 3_630, 3_630],
    },
    CounsellorSpec {
        tid: 4_300_004,
        hero_id: 10_106,
        country: 2,
        quality: 9,
        com_atk: 5_910_402,
        angry_atk: 5_910_401,
        base: [60_000, 4_000, 6_000, 6_000],
    },
];

fn lookup_counsellor_spec(tid: u32) -> Option<&'static CounsellorSpec> {
    COUNSELLOR_SPECS.iter().find(|s| s.tid == tid)
}

/// Complete sorted table of all 188 `item_godAnimal` definitions from `item.db`.
const GOD_ANIMAL_SPECS: &[GodAnimalSpec] = &[
    GodAnimalSpec { tid: 601001, com_atk: 10010101, base: [3000, 600, 600, 600], grow: [300, 60, 60, 60], star: [40, 8, 8, 8] },
    GodAnimalSpec { tid: 602001, com_atk: 10020101, base: [4500, 900, 900, 900], grow: [450, 90, 90, 90], star: [60, 12, 12, 12] },
    GodAnimalSpec { tid: 602002, com_atk: 10020201, base: [4500, 900, 900, 900], grow: [450, 90, 90, 90], star: [60, 12, 12, 12] },
    GodAnimalSpec { tid: 603001, com_atk: 10030101, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 603002, com_atk: 10030201, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 603003, com_atk: 10030301, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 604001, com_atk: 10040101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 604002, com_atk: 10050101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 604003, com_atk: 10060101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 604004, com_atk: 10070101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 604005, com_atk: 10072101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 604006, com_atk: 10073101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 604007, com_atk: 10075101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 604008, com_atk: 10076101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 604009, com_atk: 10077101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 604010, com_atk: 10079101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 604011, com_atk: 10078101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 604012, com_atk: 10080101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 604013, com_atk: 10081101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 604014, com_atk: 10082101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 604015, com_atk: 10083101, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604016, com_atk: 10084101, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604017, com_atk: 7300, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604018, com_atk: 8103401, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604019, com_atk: 8105001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604020, com_atk: 8120001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604021, com_atk: 8180001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604022, com_atk: 8200001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604023, com_atk: 9100001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604024, com_atk: 9400001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604025, com_atk: 9800001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604026, com_atk: 15000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604027, com_atk: 20000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604028, com_atk: 23000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604029, com_atk: 23001001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 604030, com_atk: 23002001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 613001, com_atk: 10030101, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 613002, com_atk: 10030201, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 613003, com_atk: 10030301, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 623001, com_atk: 10030101, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 623002, com_atk: 10030201, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 623003, com_atk: 10030301, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 624001, com_atk: 10040101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 624002, com_atk: 10050101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 624003, com_atk: 10060101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 624004, com_atk: 10070101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 624005, com_atk: 10072101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 624006, com_atk: 10073101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 624007, com_atk: 10075101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 624008, com_atk: 10076101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 624009, com_atk: 10077101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 624010, com_atk: 10079101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 624011, com_atk: 10078101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 624012, com_atk: 10080101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 624013, com_atk: 10081101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 624014, com_atk: 10082101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 633001, com_atk: 10030101, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 633002, com_atk: 10030201, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 633003, com_atk: 10030301, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 634001, com_atk: 10040101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 634002, com_atk: 10050101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 634003, com_atk: 10060101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 634004, com_atk: 10070101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 634005, com_atk: 10072101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 634006, com_atk: 10073101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 634007, com_atk: 10075101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 634008, com_atk: 10076101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 634009, com_atk: 10077101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 634010, com_atk: 10079101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 634011, com_atk: 10078101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 634012, com_atk: 10080101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 634013, com_atk: 10081101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 634014, com_atk: 10082101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 634015, com_atk: 10083101, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634016, com_atk: 10084101, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634017, com_atk: 7300, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634018, com_atk: 8103401, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634019, com_atk: 8105001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634020, com_atk: 8120001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634021, com_atk: 8180001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634022, com_atk: 8200001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634023, com_atk: 9100001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634024, com_atk: 9400001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634025, com_atk: 9800001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634026, com_atk: 15000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634027, com_atk: 20000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634028, com_atk: 23000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634029, com_atk: 23001001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 634030, com_atk: 23002001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 643001, com_atk: 10030101, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 643002, com_atk: 10030201, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 643003, com_atk: 10030301, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 644001, com_atk: 10040101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 644002, com_atk: 10050101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 644003, com_atk: 10060101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 644004, com_atk: 10070101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 644005, com_atk: 10072101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 644006, com_atk: 10073101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 644007, com_atk: 10075101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 644008, com_atk: 10076101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 644009, com_atk: 10077101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 644010, com_atk: 10079101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 644011, com_atk: 10078101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 644012, com_atk: 10080101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 644013, com_atk: 10081101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 644014, com_atk: 10082101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 644015, com_atk: 10083101, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644016, com_atk: 10084101, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644017, com_atk: 7300, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644018, com_atk: 8103401, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644019, com_atk: 8105001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644020, com_atk: 8120001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644021, com_atk: 8180001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644022, com_atk: 8200001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644023, com_atk: 9100001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644024, com_atk: 9400001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644025, com_atk: 9800001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644026, com_atk: 15000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644027, com_atk: 20000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644028, com_atk: 23000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644029, com_atk: 23001001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 644030, com_atk: 23002001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 653001, com_atk: 10030101, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 653002, com_atk: 10030201, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 653003, com_atk: 10030301, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 654001, com_atk: 10040101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 654002, com_atk: 10050101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 654003, com_atk: 10060101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 654004, com_atk: 10070101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 654005, com_atk: 10072101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 654006, com_atk: 10073101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 654007, com_atk: 10075101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 654008, com_atk: 10076101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 654009, com_atk: 10077101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 654010, com_atk: 10079101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 654011, com_atk: 10078101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 654012, com_atk: 10080101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 654013, com_atk: 10081101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 654014, com_atk: 10082101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 654015, com_atk: 10083101, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654016, com_atk: 10084101, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654017, com_atk: 7300, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654018, com_atk: 8103401, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654019, com_atk: 8105001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654020, com_atk: 8120001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654021, com_atk: 8180001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654022, com_atk: 8200001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654023, com_atk: 9100001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654024, com_atk: 9400001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654025, com_atk: 9800001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654026, com_atk: 15000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654027, com_atk: 20000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654028, com_atk: 23000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654029, com_atk: 23001001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 654030, com_atk: 23002001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 663001, com_atk: 10030101, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 663002, com_atk: 10030201, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 663003, com_atk: 10030301, base: [6000, 1200, 1200, 1200], grow: [600, 120, 120, 120], star: [100, 20, 20, 20] },
    GodAnimalSpec { tid: 664001, com_atk: 10040101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 664002, com_atk: 10050101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 664003, com_atk: 10060101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 664004, com_atk: 10070101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 664005, com_atk: 10072101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 664006, com_atk: 10073101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 664007, com_atk: 10075101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 664008, com_atk: 10076101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 664009, com_atk: 10077101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 664010, com_atk: 10079101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 664011, com_atk: 10078101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 664012, com_atk: 10080101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 664013, com_atk: 10081101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 664014, com_atk: 10082101, base: [7500, 1500, 1500, 1500], grow: [750, 150, 150, 150], star: [150, 30, 30, 30] },
    GodAnimalSpec { tid: 664015, com_atk: 10083101, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664016, com_atk: 10084101, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664017, com_atk: 7300, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664018, com_atk: 8103401, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664019, com_atk: 8105001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664020, com_atk: 8120001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664021, com_atk: 8180001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664022, com_atk: 8200001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664023, com_atk: 9100001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664024, com_atk: 9400001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664025, com_atk: 9800001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664026, com_atk: 15000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664027, com_atk: 20000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664028, com_atk: 23000001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664029, com_atk: 23001001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
    GodAnimalSpec { tid: 664030, com_atk: 23002001, base: [10000, 2000, 2000, 2000], grow: [1000, 200, 200, 200], star: [200, 40, 40, 40] },
];
