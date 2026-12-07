#[allow(unused_imports)]
use std::collections::{BTreeMap, BTreeSet};

#[allow(unused_imports)]
use crate::mail::{grant_rewards_to_player, RewardEntry};
#[allow(unused_imports)]
use crate::player::{BagCategory, BagDelta, BagState, HeroInstance, PlayerState};
#[allow(unused_imports)]
use crate::protocol::{decode_amf3, encode_amf3, push, DtoValue, PushPacket};
#[allow(unused_imports)]
use super::*;

// ============================================================================
// Pure-Rust Safe RFC 1950 Zlib + AMF3 Binary Helpers (Zero External Crates)
// ============================================================================

pub(super) const MOD_ADLER: u32 = 65_521;
pub(super) const ADLER_NMAX: usize = 5_552;

/// Computes the RFC 1950 Adler-32 checksum of `data`.
pub fn adler32_checksum(data: &[u8]) -> u32 {
    let mut s1: u32 = 1;
    let mut s2: u32 = 0;
    for chunk in data.chunks(ADLER_NMAX) {
        for &b in chunk {
            s1 += u32::from(b);
            s2 += s1;
        }
        s1 %= MOD_ADLER;
        s2 %= MOD_ADLER;
    }
    (s2 << 16) | s1
}

/// Wraps `data` in a valid RFC 1950 Zlib stream (`0x78 0x01` + RFC 1951 Stored blocks + Adler-32)
/// so `GameUtil:unzipData(blob)` in Cocos2d-Lua and `gserver_protocol::zlib_decompress` decode it cleanly.
pub fn zlib_compress_rfc1950(data: &[u8]) -> Vec<u8> {
    let mut out = Vec::with_capacity(data.len() + (data.len() / 65_535 + 1) * 5 + 6);
    // CMF = 0x78 (deflate, 32K window), FLG = 0x01 ((0x78 * 256 + 0x01) % 31 == 0)
    out.push(0x78);
    out.push(0x01);

    if data.is_empty() {
        // Single final empty stored block: BFINAL=1, BTYPE=00 -> 0x01
        out.push(0x01);
        out.extend_from_slice(&0u16.to_le_bytes());
        out.extend_from_slice(&(!0u16).to_le_bytes());
    } else {
        let chunks: Vec<&[u8]> = data.chunks(65_535).collect();
        for (i, chunk) in chunks.iter().enumerate() {
            let is_final = i + 1 == chunks.len();
            out.push(if is_final { 0x01 } else { 0x00 });
            let len = chunk.len() as u16;
            let nlen = !len;
            out.extend_from_slice(&len.to_le_bytes());
            out.extend_from_slice(&nlen.to_le_bytes());
            out.extend_from_slice(chunk);
        }
    }

    out.extend_from_slice(&adler32_checksum(data).to_be_bytes());
    out
}

/// Decompresses an RFC 1950 Zlib Stored-block stream produced by [`zlib_compress_rfc1950`],
/// verifying the RFC 1950 header and Adler-32 integrity trailer.
pub fn zlib_decompress_rfc1950(input: &[u8]) -> Result<Vec<u8>, &'static str> {
    if input.len() < 6 {
        return Err("zlib_eof");
    }
    let cmf = input[0];
    let flg = input[1];
    if (cmf & 0x0F) != 8 || ((u16::from(cmf) << 8 | u16::from(flg)) % 31) != 0 || (flg & 0x20) != 0 {
        return Err("zlib_bad_header");
    }
    let payload_end = input.len() - 4;
    let mut pos = 2usize;
    let mut out = Vec::new();
    loop {
        if pos >= payload_end {
            return Err("zlib_truncated_block");
        }
        let hdr = input[pos];
        pos += 1;
        let bfinal = (hdr & 0x01) != 0;
        let btype = (hdr >> 1) & 0x03;
        if btype != 0 {
            return Err("zlib_unsupported_block_type");
        }
        if pos + 4 > payload_end {
            return Err("zlib_truncated_stored_len");
        }
        let len = u16::from_le_bytes([input[pos], input[pos + 1]]);
        let nlen = u16::from_le_bytes([input[pos + 2], input[pos + 3]]);
        pos += 4;
        if len != !nlen {
            return Err("zlib_stored_len_mismatch");
        }
        let chunk_len = usize::from(len);
        if pos + chunk_len > payload_end {
            return Err("zlib_truncated_stored_data");
        }
        out.extend_from_slice(&input[pos..pos + chunk_len]);
        pos += chunk_len;
        if bfinal {
            break;
        }
    }
    let expected = u32::from_be_bytes([
        input[payload_end],
        input[payload_end + 1],
        input[payload_end + 2],
        input[payload_end + 3],
    ]);
    if adler32_checksum(&out) != expected {
        return Err("zlib_adler32_mismatch");
    }
    Ok(out)
}

/// Encodes `val` into AMF3 and compresses it into an RFC 1950 Zlib binary blob (`0x78...`)
/// matching `FightProxy:decodeFightReport(blob)` (`amf3.decode(GameUtil:unzipData(blob))`).
pub fn encode_zlib_amf3(val: &DtoValue) -> Vec<u8> {
    zlib_compress_rfc1950(&encode_amf3(val))
}

/// Decompresses an RFC 1950 Zlib binary blob and decodes the inner AMF3 value.
pub fn decode_zlib_amf3(blob: &[u8]) -> Result<DtoValue, &'static str> {
    let raw = zlib_decompress_rfc1950(blob)?;
    decode_amf3(&raw).map_err(|_| "amf3_decode_failed")
}

// ============================================================================
// Section 1: Battle Engine (`serverData` & `fightReport`)
// ============================================================================

/// Authentic monster `htid`s (`>= 100_001` in `monster.db` table `monster`),
/// guaranteeing `UnitFactory:creatUnit` routes to `MonsterReader:getRowById` and resolves real rows!
pub const VALID_MONSTER_HTIDS: &[u32] = &[
    1_010_111, // Chapter 1 Stronghold 101
    1_010_113,
    1_010_115,
    1_010_117,
    1_010_119,
    1_020_111, // Chapter 1 Stronghold 102
    1_020_113,
    1_020_115,
    1_030_111, // Chapter 1 Stronghold 103
    1_030_113,
    1_040_111, // Chapter 1 Stronghold 104
    1_040_113,
    1_050_111, // Chapter 1 Stronghold 105
    1_050_113,
    100_001,   // Opening battle monsters
    100_002,
    100_003,
    100_004,
    500_101,   // Special / Boss monsters
    600_101,
];

pub(super) fn is_valid_hero_template_id(htid: u32) -> bool {
    htid > 0
        && htid <= 20_000
        && (gserver_data::hero_skill_entry_by_htid(htid).is_some()
            || gserver_data::find_inherited_tier_skill_entry(htid).is_some())
}

pub(super) static STAGE_MONSTERS_TABLE: std::sync::OnceLock<std::collections::HashMap<u32, Vec<(u32, u32)>>> =
    std::sync::OnceLock::new();

static TM_STAGE_MONSTERS_TABLE: std::sync::OnceLock<std::collections::HashMap<u32, Vec<(u32, u32)>>> =
    std::sync::OnceLock::new();

pub(super) fn parse_stage_monsters_tsv(tsv: &str) -> std::collections::HashMap<u32, Vec<(u32, u32)>> {
    let mut map = std::collections::HashMap::with_capacity(4800);
    for line in tsv.lines() {
        let Some((sid_str, units_str)) = line.split_once('\t') else {
            continue;
        };
        let Ok(sid) = sid_str.trim().parse::<u32>() else {
            continue;
        };
        let mut units = Vec::new();
        for pair in units_str.split(',') {
            if let Some((h_str, p_str)) = pair.split_once(':') {
                if let (Ok(h), Ok(p)) = (h_str.parse::<u32>(), p_str.parse::<u32>()) {
                    units.push((h, p));
                }
            }
        }
        if !units.is_empty() {
            map.insert(sid, units);
        }
    }
    map
}

pub(super) fn stage_monsters_table() -> &'static std::collections::HashMap<u32, Vec<(u32, u32)>> {
    STAGE_MONSTERS_TABLE.get_or_init(|| parse_stage_monsters_tsv(include_str!("../data/stage_monsters.tsv")))
}

pub(super) fn tm_stage_monsters_table() -> &'static std::collections::HashMap<u32, Vec<(u32, u32)>> {
    TM_STAGE_MONSTERS_TABLE.get_or_init(|| parse_stage_monsters_tsv(include_str!("../data/tm_stage_monsters.tsv")))
}

/// Resolves authentic monster `htid` pairs (`>= 100_001` in `monster.db` table `monster`) for a campaign stronghold.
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
            let idx1 = (copy_id as usize) % VALID_MONSTER_HTIDS.len();
            let idx2 = (idx1 + 1) % VALID_MONSTER_HTIDS.len();
            (VALID_MONSTER_HTIDS[idx1], VALID_MONSTER_HTIDS[idx2])
        }
    }
}

/// Builds the authentic enemy squad (`team2`) for any campaign / elite / daily / tower stage
/// from the official `copy.db` + `copy_small.db` + `timeMachine_copy.db` + `team.db` tables.
pub fn build_stage_team2(copy_id: u32, hid_base: u64, monster_lv: u32) -> Vec<CombatUnit> {
    build_stage_team2_for_realm(copy_id, hid_base, monster_lv, false)
}

/// Realm-aware variant of [`build_stage_team2`] selecting `tm_stage_monsters.tsv` for Time Machine
/// (`is_tm == true`) and `stage_monsters.tsv` for Main (`is_tm == false`).
pub fn build_stage_team2_for_realm(
    copy_id: u32,
    hid_base: u64,
    monster_lv: u32,
    is_tm: bool,
) -> Vec<CombatUnit> {
    let entries = if is_tm {
        tm_stage_monsters_table()
            .get(&copy_id)
            .or_else(|| stage_monsters_table().get(&copy_id))
    } else {
        stage_monsters_table().get(&copy_id)
    };
    if let Some(entries) = entries {
        return entries
            .iter()
            .enumerate()
            .map(|(idx, &(htid, pos))| {
                CombatUnit::monster(hid_base + idx as u64, htid, pos, monster_lv)
            })
            .collect();
    }
    let (m1, m2) = stage_monster_htids(copy_id);
    vec![
        CombatUnit::monster(hid_base, m1, 0, monster_lv),
        CombatUnit::monster(hid_base + 1, m2, 1, monster_lv),
    ]
}

/// Computes the official fight-force estimate (`AttrCalculateUtil` weights) of a combat squad.
pub fn squad_fight_force(units: &[CombatUnit]) -> u64 {
    units.iter().fold(0u64, |acc, u| {
        let hp = u.max_hp.max(0) as u64;
        let atk = u.atk.max(0) as u64;
        let pdef = u.pdef.max(0) as u64;
        let mdef = u.mdef.max(0) as u64;
        acc.saturating_add(
            hp.saturating_add(atk.saturating_mul(10))
                .saturating_add(pdef.saturating_mul(5))
                .saturating_add(mdef.saturating_mul(5)),
        )
    })
}

/// Converts official Babeltime `type|id|qty` triples from `gserver-data::authentic_db`
/// into gameplay [`RewardEntry`] items.
pub fn authentic_triples_to_rewards(triples: &[gserver_data::AuthenticRewardTriple]) -> Vec<RewardEntry> {
    let mut out = Vec::with_capacity(triples.len());
    for t in triples {
        if t.qty == 0 {
            continue;
        }
        match t.rtype {
            1 => out.push(RewardEntry::Copper(t.qty.min(i64::MAX as u64) as i64)),
            2 => out.push(RewardEntry::Gold(t.qty.min(i64::MAX as u64) as i64)),
            4 if t.id > 0 => out.push(RewardEntry::Item {
                tid: t.id,
                qty: t.qty.min(u32::MAX as u64) as u32,
            }),
            5 if t.id > 0 => out.push(RewardEntry::Hero {
                htid: t.id,
                count: t.qty.min(u32::MAX as u64) as u32,
            }),
            6 | 8 | 9 => out.push(RewardEntry::ArenaCoin(t.qty)),
            7 | 15 => out.push(RewardEntry::HeroSoul(t.qty)),
            10 if t.id == 0 => out.push(RewardEntry::TowerCoin(t.qty)),
            10 if t.id > 0 => out.push(RewardEntry::Hero {
                htid: t.id,
                count: t.qty.min(u32::MAX as u64) as u32,
            }),
            201 => out.push(RewardEntry::TmTreasureCoin(t.qty)),
            _ => {}
        }
    }
    out
}

/// Builds a multi-unit enemy squad from resolved `team.db` `(monster_id, pos)` pairs.
pub fn build_authentic_mode_team2(
    monsters: &[(u32, u8)],
    hid_base: u64,
    monster_lv: u32,
    fallback_htid: u32,
) -> Vec<CombatUnit> {
    if !monsters.is_empty() {
        return monsters
            .iter()
            .enumerate()
            .map(|(idx, &(htid, pos))| {
                CombatUnit::monster(hid_base + idx as u64, htid, u32::from(pos), monster_lv.max(1))
            })
            .collect();
    }
    vec![CombatUnit::monster(
        hid_base,
        fallback_htid,
        0,
        monster_lv.max(1),
    )]
}

/// Builds authentic stage clear/sweep drops from `copy.db:strongh` / `timeMachine_copy.db`:
/// copper (`normal_copper_base + normal_copper_reward * level`), hero soul, and authentic
/// hero/equip fragment + loop item drops (`drop_hero_equip` & `show_loops`).
pub fn build_authentic_stage_drops(
    copy_id: u32,
    is_tm: bool,
    player_level: u32,
    seed: u64,
) -> Vec<RewardEntry> {
    let stage_idx = (copy_id % 100).max(1);
    let lv = player_level.max(1);
    if let Some(st) = gserver_data::authentic_stage(copy_id, is_tm) {
        let copper = i64::from(st.copper_base)
            .saturating_add(i64::from(st.copper_lv).saturating_mul(i64::from(lv)))
            .max(1_500);
        let mut drops = vec![
            RewardEntry::Copper(copper),
            RewardEntry::HeroSoul(50 + u64::from(stage_idx) * 10),
        ];
        let mut added_tid: Option<u32> = None;
        if !st.drop_hero_equip.is_empty() {
            let tid = st.drop_hero_equip[(seed as usize) % st.drop_hero_equip.len()];
            drops.push(RewardEntry::Item { tid, qty: 1 });
            added_tid = Some(tid);
        }
        if !st.show_loops.is_empty() {
            if is_tm {
                // Time Machine stages always drop their authentic chest reward(s) (`19178..=19181`)
                // listed in `show_loops` alongside one non-chest progression material.
                let mut granted_chest = false;
                for &tid in &st.show_loops {
                    if matches!(tid, 19_178..=19_181) {
                        drops.push(RewardEntry::Item { tid, qty: 1 });
                        granted_chest = true;
                    }
                }
                let mat_pool: Vec<u32> = st
                    .show_loops
                    .iter()
                    .copied()
                    .filter(|&tid| !matches!(tid, 19_178..=19_181) && Some(tid) != added_tid)
                    .collect();
                if !mat_pool.is_empty() {
                    let tid = mat_pool[((seed.wrapping_mul(7).wrapping_add(1)) as usize) % mat_pool.len()];
                    drops.push(RewardEntry::Item { tid, qty: 1 });
                } else if !granted_chest {
                    let tid = st.show_loops[((seed.wrapping_mul(7).wrapping_add(1)) as usize) % st.show_loops.len()];
                    drops.push(RewardEntry::Item { tid, qty: 1 });
                }
            } else {
                let candidates: Vec<u32> = st
                    .show_loops
                    .iter()
                    .copied()
                    .filter(|&tid| Some(tid) != added_tid)
                    .collect();
                let pool = if candidates.is_empty() {
                    &st.show_loops[..]
                } else {
                    &candidates[..]
                };
                let tid = pool[((seed.wrapping_mul(7).wrapping_add(1)) as usize) % pool.len()];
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

/// Combat unit snapshot used by the deterministic simulator and `battleInfo.arrTeam*` DTO builder.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CombatUnit {
    pub hid: u64,
    pub htid: u32,
    /// Zero-based formation slot `0..=5` (`FightOperateLogic.lua`: `postionIndex = position + 1`).
    pub position: u32,
    pub level: u32,
    pub country: u32,
    pub dress_id: u32,
    pub star_lv: u32,
    pub evolve_level: u32,
    pub awake_rank: u32,
    pub awake_level: u32,
    pub gold_rank: u32,
    pub max_hp: i64,
    pub cur_hp: i64,
    pub atk: i64,
    pub pdef: i64,
    pub mdef: i64,
    pub speed: i64,
    /// Standard `vnsg2` `BaseUnit` / `PropertyKey["27".."28"]` rage scale (`50` init, `100` max/cost).
    pub cur_rage: i32,
    pub max_rage: i32,
    pub rage_cost: i32,
    pub extra_attrs: BTreeMap<u32, i64>,
    pub normal_skill_id: u32,
    pub rage_skill_id: u32,
    pub damage_dealt: i64,
    pub damage_taken: i64,
    pub kills: u32,
}

impl CombatUnit {
    pub fn from_hero(hero: &HeroInstance, position: u32) -> Self {
        let safe_htid = if is_valid_hero_template_id(hero.htid) || hero.htid > 20_000 {
            hero.htid
        } else {
            1 // Nam Chủ Tướng fallback if caller constructed an unmapped <=20000 htid
        };
        let canonical =
            gserver_data::resolve_hero_battle_skills_with_awake(safe_htid, hero.awake_rank);
        let has_stale_fallback = hero.normal_skill_id == gserver_data::FALLBACK_NORMAL_SKILL_ID
            && hero.rage_skill_id == gserver_data::FALLBACK_RAGE_SKILL_ID
            && !canonical.used_any_fallback();
        let normal_skill_id = if !has_stale_fallback
            && hero.normal_skill_id > 0
            && gserver_data::is_validated_skill_id(hero.normal_skill_id)
        {
            hero.normal_skill_id
        } else {
            canonical.normal_skill_id
        };
        let rage_skill_id = if !has_stale_fallback
            && hero.rage_skill_id > 0
            && gserver_data::is_validated_skill_id(hero.rage_skill_id)
        {
            hero.rage_skill_id
        } else {
            canonical.rage_skill_id
        };
        Self {
            hid: hero.hid,
            htid: safe_htid,
            position: position.min(5),
            level: hero.level.max(1),
            country: hero.country.clamp(1, 4),
            dress_id: 0, // Must be 0 unless validated against fashion.db
            star_lv: hero.quality.max(1),
            evolve_level: hero.evolve_level,
            awake_rank: hero.awake_rank,
            awake_level: hero.awake_level,
            gold_rank: hero.gold_rank,
            max_hp: hero.max_hp.max(1),
            cur_hp: hero.cur_hp.clamp(1, hero.max_hp.max(1)),
            atk: hero.atk.max(1),
            pdef: hero.pdef.max(0),
            mdef: hero.mdef.max(0),
            speed: hero.speed.max(1),
            cur_rage: hero.init_rage,
            max_rage: hero.max_rage.max(100),
            rage_cost: 100,
            extra_attrs: hero.extra_attrs.clone(),
            normal_skill_id,
            rage_skill_id,
            damage_dealt: 0,
            damage_taken: 0,
            kills: 0,
        }
    }

    pub fn monster(hid: u64, htid: u32, position: u32, level: u32) -> Self {
        // Preserve valid hero templates (e.g. Arena NPC guards 310 / PvP protagonist 2),
        // preserve valid monster.db IDs (>= 100_001), and remap any invalid < 100_001 non-hero ID
        // (such as legacy 5001..5010 or strongh icon_ids 20_001..20_024) to a verified monster.db ID!
        let safe_htid = if is_valid_hero_template_id(htid) || htid >= 100_001 {
            htid
        } else {
            VALID_MONSTER_HTIDS[(htid as usize) % VALID_MONSTER_HTIDS.len()]
        };
        let (normal_skill_id, rage_skill_id) =
            gserver_data::resolve_unit_or_monster_battle_skills(safe_htid);
        let country = gserver_data::hero_skill_entry_by_htid(safe_htid)
            .filter(|e| e.country > 0)
            .map(|e| u32::from(e.country))
            .unwrap_or(4);

        // 1. Official monster.db stats (`monster` + `monster_tmpl` + `herogift`) — exact official HP/ATK/DEF/Rage/Crit/Hit/DmgAdd!
        //    In official `team.db`, `show_level` is 1 because `monster.base_attrs` already stores the exact stage/floor stats.
        if let Some(ms) = gserver_data::combat_stats::resolve_monster_stats(safe_htid, 1) {
            return Self {
                hid,
                htid: safe_htid,
                position: position.min(5),
                level: level.max(1),
                country,
                dress_id: 0,
                star_lv: ms.quality.max(1),
                evolve_level: ms.evolve_level,
                awake_rank: ms.awake_rank,
                awake_level: 0,
                gold_rank: ms.gold_rank,
                max_hp: ms.max_hp.max(1),
                cur_hp: ms.cur_hp.clamp(1, ms.max_hp.max(1)),
                atk: ms.atk.max(1),
                pdef: ms.pdef.max(0),
                mdef: ms.mdef.max(0),
                speed: ms.speed.max(1),
                cur_rage: ms.init_rage,
                max_rage: ms.max_rage.max(100),
                rage_cost: 100,
                extra_attrs: ms.extra_attrs,
                normal_skill_id,
                rage_skill_id,
                damage_dealt: 0,
                damage_taken: 0,
                kills: 0,
            };
        }

        // 2. Hero-template NPCs (e.g. Arena NPCs using hero htids like 310, 401): compute from official `hero.db` at `level`!
        if gserver_data::combat_stats::hero_combat_row(safe_htid, false).is_some() {
            let hs = gserver_data::combat_stats::compute_single_hero_stats(
                &gserver_data::combat_stats::HeroCalcInput {
                    hid,
                    htid: safe_htid,
                    level: level.max(1),
                    evolve_level: level / 10,
                    ..Default::default()
                },
                false,
            );
            return Self {
                hid,
                htid: safe_htid,
                position: position.min(5),
                level: level.max(1),
                country,
                dress_id: 0,
                star_lv: 5,
                evolve_level: level / 10,
                awake_rank: 0,
                awake_level: 0,
                gold_rank: 0,
                max_hp: hs.max_hp.max(1),
                cur_hp: hs.max_hp.max(1),
                atk: hs.atk.max(1),
                pdef: hs.pdef.max(0),
                mdef: hs.mdef.max(0),
                speed: hs.speed.max(1),
                cur_rage: hs.init_rage,
                max_rage: hs.max_rage.max(100),
                rage_cost: 100,
                extra_attrs: hs.extra_attrs,
                normal_skill_id,
                rage_skill_id,
                damage_dealt: 0,
                damage_taken: 0,
                kills: 0,
            };
        }

        // 3. Synthetic fallback only for unmapped IDs not in monster.db or hero.db
        let lv = i64::from(level.max(1));
        let max_hp = 800 + lv * 260;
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
            gold_rank: 0,
            max_hp,
            cur_hp: max_hp,
            atk: 140 + lv * 40,
            pdef: 60 + lv * 18,
            mdef: 60 + lv * 18,
            speed: 85 + lv,
            cur_rage: 50,
            max_rage: 100,
            rage_cost: 100,
            extra_attrs: BTreeMap::new(),
            normal_skill_id,
            rage_skill_id,
            damage_dealt: 0,
            damage_taken: 0,
            kills: 0,
        }
    }

    pub fn is_alive(&self) -> bool {
        self.cur_hp > 0
    }

    /// Serializes a unit into the exact `BaseUnit:init(data)` + `PropertyKey.lua` schema
    /// (`vnsg2_playable_modes_audit.md` Section 1.3) so `UnitFactory:createUnit` never hits nil fields.
    pub fn to_unit_dto(&self) -> DtoValue {
        let mut m = BTreeMap::new();
        m.insert("hid".to_owned(), DtoValue::from(self.hid));
        m.insert("htid".to_owned(), DtoValue::from(self.htid));
        m.insert("position".to_owned(), DtoValue::from(self.position.min(5)));
        m.insert("level".to_owned(), DtoValue::from(self.level.max(1)));
        m.insert("maxHp".to_owned(), DtoValue::from(self.max_hp.max(1)));
        m.insert("curHp".to_owned(), DtoValue::from(self.cur_hp.max(0)));
        m.insert("currHp".to_owned(), DtoValue::from(self.cur_hp.max(0)));
        m.insert("country".to_owned(), DtoValue::from(self.country.clamp(1, 4)));
        m.insert("maxRage".to_owned(), DtoValue::from(self.max_rage));
        m.insert("curRage".to_owned(), DtoValue::from(self.cur_rage));
        m.insert("rage".to_owned(), DtoValue::from(self.cur_rage));
        m.insert("rage_cost".to_owned(), DtoValue::from(self.rage_cost));
        m.insert("dress_id".to_owned(), DtoValue::from(self.dress_id));
        m.insert("dress".to_owned(), DtoValue::from(self.dress_id));
        m.insert("star_lv".to_owned(), DtoValue::from(self.star_lv));
        m.insert("evolve_level".to_owned(), DtoValue::from(self.evolve_level));
        m.insert("awake_rank".to_owned(), DtoValue::from(self.awake_rank));
        m.insert("awake_level".to_owned(), DtoValue::from(self.awake_level));
        m.insert("gold_rank".to_owned(), DtoValue::from(self.gold_rank));
        m.insert("gold_level".to_owned(), DtoValue::from(0u32));
        m.insert("normalSkill".to_owned(), DtoValue::from(self.normal_skill_id));
        m.insert("rageSkill".to_owned(), DtoValue::from(self.rage_skill_id));
        m.insert(
            "arrSkill".to_owned(),
            DtoValue::array([
                DtoValue::array([DtoValue::from(self.normal_skill_id), DtoValue::from(1u32)]),
                DtoValue::array([DtoValue::from(self.rage_skill_id), DtoValue::from(1u32)]),
            ]),
        );
        m.insert("ImmuneIds".to_owned(), DtoValue::array(Vec::<DtoValue>::new()));
        // PropertyKey.map_config camelCase stat keys (`PropertyKey.lua` / `BaseUnit:init`).
        // IMPORTANT: In `pack_battle.lua`, damage uses `(meleeAtkBase + generalAtkBase)` / `(magicAtkBase + generalAtkBase)`,
        // so `generalAtkBase` carries the unit's attack (`affix 9`) while `meleeAtkBase`/`magicAtkBase` default to 0
        // unless explicitly present in `extra_attrs`!
        m.insert("hpBase".to_owned(), DtoValue::from(self.max_hp.max(1)));
        m.insert("meleeAtkBase".to_owned(), DtoValue::from(0i64));
        m.insert("magicAtkBase".to_owned(), DtoValue::from(0i64));
        m.insert("meleeDefBase".to_owned(), DtoValue::from(self.pdef));
        m.insert("magicDefBase".to_owned(), DtoValue::from(self.mdef));
        m.insert("generalAtkBase".to_owned(), DtoValue::from(self.atk));
        m.insert("speedBase".to_owned(), DtoValue::from(self.speed));
        m.insert("initRage".to_owned(), DtoValue::from(self.cur_rage));
        m.insert("rageTop".to_owned(), DtoValue::from(self.max_rage));
        for (&affix_id, &val) in &self.extra_attrs {
            if let Some(key) = gserver_data::combat_stats::property_key_name(affix_id) {
                m.insert(key.to_owned(), DtoValue::from(val));
            }
        }
        DtoValue::Map(m)
    }
}

/// Action log step recorded in `arrReaction` & `rageQueue` battle replay.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct BattleStep {
    pub round: u32,
    pub attack_round: u32,
    pub attacker_hid: u64,
    pub defender_hid: u64,
    pub skill_id: u32,
    /// `1` = normal attack (`com_atk`), `2` = rage attack (`angry_atk`).
    pub skill_index: u32,
    pub is_rage_skill: bool,
    pub damage: i64,
    pub defender_hp_after: i64,
}

/// Complete battle simulation result and `FightProxy` report structure (`BattleRecord`).
#[derive(Debug, Clone)]
pub struct SimulatedBattle {
    pub brid: u64,
    pub is_win: bool,
    /// `FightProxy:isSuccessFight()` checks `appraisal == 50`! (`50` = Win, `10` = Defeat)
    pub appraisal: u32,
    pub stars: u32,
    pub rounds: u32,
    pub steps: Vec<BattleStep>,
    pub server_attack_dto: DtoValue,
    pub fight_report_dto: DtoValue,
}

/// Alias matching `BattleRecord::to_report_dto` in audit documentation.
pub type BattleRecord = SimulatedBattle;

impl SimulatedBattle {
    /// Returns the decoded `fightReport` DTO table (`Section 1.4`).
    pub fn to_report_dto(&self) -> DtoValue {
        self.fight_report_dto.clone()
    }

    /// Encodes `fightReport` as raw AMF3 bytes (used inside `DtoValue::Bytes` when `gserver`
    /// `bridge::dto_to_amf3(..., true)` applies RFC 1950 Zlib compression at the wire boundary).
    pub fn to_amf3_report_bytes(&self) -> Vec<u8> {
        encode_amf3(&self.fight_report_dto)
    }

    /// Encodes `fightReport` directly into an RFC 1950 Zlib-compressed AMF3 binary blob (`0x78...`)
    /// for standalone Type B consumers (`FightProxy:decodeFightReport(blob)`).
    pub fn to_zlib_amf3_report_bytes(&self) -> Vec<u8> {
        encode_zlib_amf3(&self.fight_report_dto)
    }
}

/// Builds the `CopyProxy:groupDrops(data)` drop dictionary (`CopyProxy.lua:995-1008`):
/// `{ copper = <int>, soul = <int>, item = { ["<item_tid>"] = <num>, ... } }`.
pub fn build_copy_drop_dto(drops: &[RewardEntry]) -> DtoValue {
    let mut copper: i64 = 0;
    let mut soul: u64 = 0;
    let mut item_map: BTreeMap<String, DtoValue> = BTreeMap::new();
    for entry in drops {
        match *entry {
            RewardEntry::Copper(c) => copper = copper.saturating_add(c),
            RewardEntry::HeroSoul(s) => soul = soul.saturating_add(s),
            RewardEntry::Item { tid, qty } => {
                let prev = item_map
                    .get(&tid.to_string())
                    .and_then(DtoValue::as_u64)
                    .unwrap_or(0);
                item_map.insert(tid.to_string(), DtoValue::from(prev + u64::from(qty)));
            }
            _ => {}
        }
    }
    DtoValue::map([
        ("copper", DtoValue::from(copper)),
        ("soul", DtoValue::from(soul)),
        ("item", DtoValue::Map(item_map)),
    ])
}

pub(super) fn ensure_disjoint_team_hids(team1: &[CombatUnit], team2: &[CombatUnit]) -> Vec<CombatUnit> {
    let used: BTreeSet<u64> = team1.iter().map(|u| u.hid).collect();
    let mut fixed = team2.to_vec();
    let mut seen = used;
    for (idx, u) in fixed.iter_mut().enumerate() {
        if u.hid == 0 || seen.contains(&u.hid) {
            let mut candidate = 90_000_001u64 + idx as u64;
            while seen.contains(&candidate) {
                candidate += 1;
            }
            u.hid = candidate;
        }
        seen.insert(u.hid);
    }
    fixed
}

/// Builds stage-specific `battleInfo.extraMonster` entries from `battle_event.monster_change`.
pub fn build_stage_extra_monsters(
    stage_id: u32,
    team1_units: &[CombatUnit],
    monster_lv: u32,
) -> BTreeMap<String, DtoValue> {
    let mut extra = BTreeMap::new();
    for &mid in gserver_data::stage_extra_monsters(stage_id) {
        if mid == 1 {
            if let Some(hero) = team1_units
                .iter()
                .find(|u| gserver_data::is_protagonist_htid(u.htid))
                .or_else(|| team1_units.first())
            {
                extra.insert(hero.hid.to_string(), hero.to_unit_dto());
            }
        } else {
            let unit = CombatUnit::monster(u64::from(mid), mid, 1, monster_lv.max(1));
            extra.insert(mid.to_string(), unit.to_unit_dto());
        }
    }
    extra
}

/// Builds the crash-proof `*.attack` / `serverData` DTO verified from `FightProxy:parseBattleInfo`
/// and `FightOperateLogic:startFight` (`brid`, `arrSeed`, `atkTurn`, `drop`, `battleInfo`,
/// and string-keyed `userInfo = {"1": u1, "2": u2}`).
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
    build_attack_server_dto_with_extra(
        brid,
        is_pvp,
        team1_units,
        team2_units,
        user1_dto,
        user2_dto,
        drops,
        BTreeMap::new(),
    )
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
    let build_team_dto = |units: &[CombatUnit]| -> DtoValue {
        let mut arr_hero = BTreeMap::new();
        for (idx, u) in units.iter().enumerate() {
            arr_hero.insert((idx + 1).to_string(), u.to_unit_dto());
        }
        DtoValue::map([
            ("curRage", DtoValue::from(0u32)),
            ("rageMax", DtoValue::from(100u32)),
            ("morale", DtoValue::from(0u32)),
            ("purpleGold_morale", DtoValue::from(0u32)),
            ("jobLv", DtoValue::from(0u32)),
            ("jobAttrs", DtoValue::Map(BTreeMap::new())),
            ("arrHero", DtoValue::Map(arr_hero)),
            ("arrGodAnimalInfo", DtoValue::Map(BTreeMap::new())),
            ("arrGodAnimalSkill", DtoValue::Map(BTreeMap::new())),
            ("arrTopAnimalInfo", DtoValue::Map(BTreeMap::new())),
            ("arrTopAnimalSkill", DtoValue::Map(BTreeMap::new())),
            ("beautySkill", DtoValue::Array(Vec::new())),
            ("schemeSkill", DtoValue::Map(BTreeMap::new())),
            ("militarySkill", DtoValue::Map(BTreeMap::new())),
        ])
    };

    // `FightProxy.lua:168-174` converts `index_team = tonumber(index_team)` and indexes
    // `battleInfo["arrTeam2"][index_team]` with an INTEGER key (1), so `arrTeam1`/`arrTeam2`
    // MUST be AMF3 dense arrays (Lua 1-based integer-indexed tables), NOT string-keyed maps!
    let battle_info = DtoValue::map([
        ("isPVP", DtoValue::from(if is_pvp { 1u32 } else { 0u32 })),
        ("replaceInfo", DtoValue::array([DtoValue::from(0u32)])),
        ("arrTeam1", DtoValue::array([build_team_dto(team1_units)])),
        ("arrTeam2", DtoValue::array([build_team_dto(&safe_team2)])),
        ("extraMonster", DtoValue::Map(extra_monsters)),
        ("skillRate", DtoValue::Map(BTreeMap::new())),
    ]);

    let seed1 = ((brid.wrapping_mul(1_103_515_245).wrapping_add(12_345)) & 0x7FFF_FFFF).max(1);
    let seed2 = ((seed1.wrapping_mul(1_103_515_245).wrapping_add(54_321)) & 0x7FFF_FFFF).max(1);

    let mut user_info_map = BTreeMap::new();
    user_info_map.insert("1".to_owned(), user1_dto);
    user_info_map.insert("2".to_owned(), user2_dto);

    DtoValue::map([
        ("brid", DtoValue::from(brid)),
        ("atkTurn", DtoValue::from(1u32)),
        (
            "arrSeed",
            DtoValue::array([DtoValue::from(seed1), DtoValue::from(seed2)]),
        ),
        ("drop", build_copy_drop_dto(drops)),
        ("battleInfo", battle_info),
        ("userInfo", DtoValue::Map(user_info_map)),
    ])
}

/// Runs a deterministic turn-based battle (`round_limit = 20`) and constructs both the
/// Phase 1 `serverData` DTO and the Phase 2 / Type B `fightReport` DTO (`Section 1.3` & `1.4`).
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
    simulate_battle_with_extra(
        brid,
        is_pvp,
        initial_team1,
        initial_team2,
        user1_dto,
        user2_dto,
        drops,
        BTreeMap::new(),
    )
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
    let server_attack_dto = build_attack_server_dto_with_extra(
        brid,
        is_pvp,
        initial_team1,
        &safe_initial_t2,
        user1_dto,
        user2_dto,
        drops,
        extra_monsters,
    );

    let mut t1 = initial_team1.to_vec();
    let mut t2 = safe_initial_t2;
    let mut steps = Vec::new();
    let round_limit = 20u32;
    let mut round = 0u32;
    let mut attack_round_counter = 0u32;

    while round < round_limit
        && t1.iter().any(CombatUnit::is_alive)
        && t2.iter().any(CombatUnit::is_alive)
    {
        round += 1;
        for slot in 0..6usize {
            // Team 1 unit at `slot` attacks first alive Team 2 unit
            if let Some(a_idx) = t1
                .iter()
                .position(|u| u.is_alive() && u.position as usize == slot)
            {
                if let Some(d_idx) = t2.iter().position(CombatUnit::is_alive) {
                    attack_round_counter += 1;
                    let use_rage = t1[a_idx].cur_rage >= t1[a_idx].rage_cost;
                    let (skill_id, skill_index) = if use_rage {
                        t1[a_idx].cur_rage -= t1[a_idx].rage_cost;
                        (t1[a_idx].rage_skill_id, 2u32)
                    } else {
                        t1[a_idx].cur_rage = (t1[a_idx].cur_rage + 50).min(t1[a_idx].max_rage);
                        (t1[a_idx].normal_skill_id, 1u32)
                    };
                    let base_dmg = (t1[a_idx].atk - t2[d_idx].pdef / 2)
                        .max(t1[a_idx].atk / 5)
                        .max(1);
                    let dmg = if use_rage {
                        base_dmg * 22 / 10
                    } else {
                        base_dmg
                    };
                    t2[d_idx].cur_hp = (t2[d_idx].cur_hp - dmg).max(0);
                    t1[a_idx].damage_dealt += dmg;
                    t2[d_idx].damage_taken += dmg;
                    if t2[d_idx].cur_hp == 0 {
                        t1[a_idx].kills += 1;
                    }
                    steps.push(BattleStep {
                        round,
                        attack_round: attack_round_counter,
                        attacker_hid: t1[a_idx].hid,
                        defender_hid: t2[d_idx].hid,
                        skill_id,
                        skill_index,
                        is_rage_skill: use_rage,
                        damage: dmg,
                        defender_hp_after: t2[d_idx].cur_hp,
                    });
                    if !t2.iter().any(CombatUnit::is_alive) {
                        break;
                    }
                }
            }

            // Team 2 unit at `slot` attacks first alive Team 1 unit
            if let Some(a_idx) = t2
                .iter()
                .position(|u| u.is_alive() && u.position as usize == slot)
            {
                if let Some(d_idx) = t1.iter().position(CombatUnit::is_alive) {
                    attack_round_counter += 1;
                    let use_rage = t2[a_idx].cur_rage >= t2[a_idx].rage_cost;
                    let (skill_id, skill_index) = if use_rage {
                        t2[a_idx].cur_rage -= t2[a_idx].rage_cost;
                        (t2[a_idx].rage_skill_id, 2u32)
                    } else {
                        t2[a_idx].cur_rage = (t2[a_idx].cur_rage + 50).min(t2[a_idx].max_rage);
                        (t2[a_idx].normal_skill_id, 1u32)
                    };
                    let base_dmg = (t2[a_idx].atk - t1[d_idx].pdef / 2)
                        .max(t2[a_idx].atk / 5)
                        .max(1);
                    let dmg = if use_rage {
                        base_dmg * 20 / 10
                    } else {
                        base_dmg
                    };
                    t1[d_idx].cur_hp = (t1[d_idx].cur_hp - dmg).max(0);
                    t2[a_idx].damage_dealt += dmg;
                    t1[d_idx].damage_taken += dmg;
                    if t1[d_idx].cur_hp == 0 {
                        t2[a_idx].kills += 1;
                    }
                    steps.push(BattleStep {
                        round,
                        attack_round: attack_round_counter,
                        attacker_hid: t2[a_idx].hid,
                        defender_hid: t1[d_idx].hid,
                        skill_id,
                        skill_index,
                        is_rage_skill: use_rage,
                        damage: dmg,
                        defender_hp_after: t1[d_idx].cur_hp,
                    });
                    if !t1.iter().any(CombatUnit::is_alive) {
                        break;
                    }
                }
            }
        }
    }

    let is_win = !t2.iter().any(CombatUnit::is_alive) && t1.iter().any(CombatUnit::is_alive);
    let appraisal = if is_win { 50 } else { 10 };
    let dead_allies = t1.iter().filter(|u| !u.is_alive()).count();
    let stars = if !is_win {
        0
    } else if dead_allies == 0 {
        3
    } else if dead_allies == 1 {
        2
    } else {
        1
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
                    (
                        "arrReaction",
                        DtoValue::array([DtoValue::map([
                            ("defender", DtoValue::from(s.defender_hid)),
                            ("damage", DtoValue::from(s.damage)),
                            ("curHp", DtoValue::from(s.defender_hp_after)),
                        ])]),
                    ),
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
                    (
                        "arrReaction",
                        DtoValue::array([DtoValue::map([
                            ("defender", DtoValue::from(s.defender_hid)),
                            ("damage", DtoValue::from(s.damage)),
                            ("curHp", DtoValue::from(s.defender_hp_after)),
                        ])]),
                    ),
                ])
            })
            .collect(),
    );

    let team_res_dto = |units: &[CombatUnit]| -> DtoValue {
        DtoValue::Array(
            units
                .iter()
                .map(|u| {
                    let cost_hp = (u.max_hp - u.cur_hp).max(0);
                    DtoValue::map([
                        ("hid", DtoValue::from(u.hid)),
                        ("curHp", DtoValue::from(u.cur_hp)),
                        ("maxHp", DtoValue::from(u.max_hp)),
                        ("costHp", DtoValue::from(cost_hp)),
                        ("curRage", DtoValue::from(u.cur_rage)),
                        ("curGildedEnergy", DtoValue::from(0u32)),
                    ])
                })
                .collect(),
        )
    };

    // Section 1.4: `heroPercentInfo` MUST be a flat 1-indexed Array across all units!
    let hero_percent_info = DtoValue::Array(
        t1.iter()
            .chain(t2.iter())
            .map(|u| {
                let hp_pct = ((u.cur_hp.max(0) * 100) / u.max_hp.max(1)).clamp(0, 100);
                let rage_pct =
                    ((i64::from(u.cur_rage.max(0)) * 100) / i64::from(u.max_rage.max(1))).clamp(0, 100);
                DtoValue::map([
                    ("hid", DtoValue::from(u.hid)),
                    ("hp_percent", DtoValue::from(hp_pct)),
                    ("rage_percent", DtoValue::from(rage_pct)),
                ])
            })
            .collect(),
    );

    // Section 1.4: `statisticalDataInfo` MUST match `StatisticsPanel.lua:45-53`!
    let build_stat_team = |units: &[CombatUnit], is_enemy: bool| -> DtoValue {
        let all_damage: i64 = units.iter().map(|u| u.damage_dealt).sum();
        let info: Vec<DtoValue> = units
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
        DtoValue::map([
            ("allCure", DtoValue::from(0i64)),
            ("allDamage", DtoValue::from(all_damage)),
            ("info", DtoValue::Array(info)),
        ])
    };

    let statistical_data_info = DtoValue::map([
        ("team1", build_stat_team(&t1, false)),
        ("team2", build_stat_team(&t2, true)),
    ]);

    let fight_base_data = DtoValue::map([
        ("bgPic", DtoValue::array([DtoValue::from(1u32)])),
        ("appearance_type", DtoValue::Array(Vec::new())),
        ("fightCondition", DtoValue::Array(Vec::new())),
        ("showHero", DtoValue::Array(Vec::new())),
        ("isJump", DtoValue::from(true)),
    ]);

    let fight_report_dto = DtoValue::map([
        ("brid", DtoValue::from(brid)),
        ("appraisal", DtoValue::from(appraisal)),
        ("result", DtoValue::from(if is_win { 1u32 } else { 0u32 })),
        ("isWin", DtoValue::from(is_win)),
        ("round", DtoValue::from(round.max(1))),
        ("attackRound", DtoValue::from(attack_round_counter.max(1))),
        ("runTime", DtoValue::from(0.01f64)),
        ("svnVersion", DtoValue::from(0u32)),
        ("csvSvnVersion", DtoValue::from(0u32)),
        ("fightBaseData", fight_base_data),
        ("serverData", server_attack_dto.clone()),
        ("arrReaction", arr_reaction_log),
        ("rageQueue", rage_queue),
        (
            "heroResoultInfo",
            DtoValue::array([DtoValue::map([
                ("team1", team_res_dto(&t1)),
                ("team2", team_res_dto(&t2)),
            ])]),
        ),
        ("heroPercentInfo", hero_percent_info),
        ("statisticalDataInfo", statistical_data_info),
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
    let mut units = Vec::new();
    for (slot, &hid) in player.roster.formation.iter().enumerate() {
        if hid != 0 {
            if let Some(hero) = player.roster.heroes.get(&hid) {
                units.push(CombatUnit::from_hero(hero, slot as u32));
            }
        }
    }
    if units.is_empty() {
        let fallback_protagonist =
            HeroInstance::from_template(10_000_001, player.utid.max(1), player.level.max(1));
        units.push(CombatUnit::from_hero(&fallback_protagonist, 0));
    }
    units
}

pub(super) fn normalize_protagonist_utid(utid: u32, uid: u64) -> u32 {
    if (1..=40).contains(&utid) {
        utid
    } else {
        1 + (uid % 2) as u32
    }
}

pub fn build_user_battle_dto(
    uid: u64,
    uname: &str,
    level: u32,
    vip: u32,
    fight_force: u64,
    dress_id: u32,
) -> DtoValue {
    build_user_battle_dto_with_utid(uid, uname, 1, level, vip, fight_force, dress_id)
}

pub fn build_user_battle_dto_with_utid(
    uid: u64,
    uname: &str,
    utid: u32,
    level: u32,
    vip: u32,
    fight_force: u64,
    dress_id: u32,
) -> DtoValue {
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

