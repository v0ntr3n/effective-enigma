//! Authentic 6-hero PvP opponent team builder backed by embedded official VNG formations
//! (`official_tivo_world.json.zlib` + `official_bxh.json.zlib`).
//!
//! Used by [`super::build_pvp_combat_opponent`] whenever a cross-server / NPC PvP opponent
//! is not a local registered player in `PlayerStore`, preventing 2-unit PvE catapult fallback
//! placeholders in Đỉnh Phong PK (`worldarena.attack`) and other cross-server PvP modes.

use std::sync::OnceLock;

use gserver_gameplay::battle_copy::CombatUnit;
use gserver_gameplay::player::HeroInstance;
use gserver_player::json::JsonValue as PlayerJson;
use rustc_hash::FxHashMap;

use crate::tivo_world_snapshot::{
    json_u64, parse_formation_roster, OfficialFormationRoster, TivoWorldSnapshot,
};

use super::PvpGuardFallback;

struct OfficialOpponentPool {
    rosters: Vec<OfficialFormationRoster>,
    by_uid: FxHashMap<u64, usize>,
    by_pid: FxHashMap<u64, usize>,
}

static OPPONENT_POOL: OnceLock<OfficialOpponentPool> = OnceLock::new();

impl OfficialOpponentPool {
    fn global() -> &'static Self {
        OPPONENT_POOL.get_or_init(Self::load)
    }

    fn load() -> Self {
        let mut rosters: Vec<OfficialFormationRoster> = Vec::new();
        let mut by_uid: FxHashMap<u64, usize> = FxHashMap::default();
        let mut by_pid: FxHashMap<u64, usize> = FxHashMap::default();

        let mut push_roster = |roster: OfficialFormationRoster| {
            let idx = rosters.len();
            if roster.uid > 0 {
                by_uid.entry(roster.uid).or_insert(idx);
            }
            if roster.pid > 0 {
                by_pid.entry(roster.pid).or_insert(idx);
            }
            rosters.push(roster);
        };

        // 1. Official Tỉ Võ cross-server world formations (15 full 6-hero squads).
        for roster in TivoWorldSnapshot::global().formation_rosters() {
            push_roster(roster.clone());
        }

        // 2. Official BXH formations (30 local + 25 world formations).
        let raw_bxh = gserver_data::decode_official_bxh_json();
        if let Ok(root) = PlayerJson::parse(&raw_bxh) {
            if let Some(fmap) = root.get("formations").and_then(PlayerJson::as_object) {
                let mut keyed: Vec<(u64, &PlayerJson)> = fmap
                    .iter()
                    .filter_map(|(k, v)| Some((k.parse::<u64>().ok()?, v)))
                    .collect();
                keyed.sort_by_key(|&(uid, _)| uid);
                for (uid, form_json) in keyed {
                    if let Some(roster) = parse_formation_roster(form_json, uid, 0, 0) {
                        push_roster(roster);
                    }
                }
            }
            if let Some(warr) = root.get("world_formations").and_then(PlayerJson::as_array) {
                for entry in warr {
                    let Some(form_json) = entry.get("formation") else {
                        continue;
                    };
                    let meta = entry.get("meta");
                    let uid = meta.and_then(|m| json_u64(m.get("uid"))).unwrap_or(0);
                    let pid = meta.and_then(|m| json_u64(m.get("pid"))).unwrap_or(0);
                    let sid = meta.and_then(|m| json_u64(m.get("server_id"))).unwrap_or(0) as u32;
                    if let Some(roster) = parse_formation_roster(form_json, uid, pid, sid) {
                        push_roster(roster);
                    }
                }
            }
        }

        Self {
            rosters,
            by_uid,
            by_pid,
        }
    }

    fn find_for(&self, pid_or_uid: u64, dto_uid: u64) -> Option<&OfficialFormationRoster> {
        if self.rosters.is_empty() {
            return None;
        }
        for key in [pid_or_uid, dto_uid] {
            if key == 0 {
                continue;
            }
            if let Some(&idx) = self.by_pid.get(&key).or_else(|| self.by_uid.get(&key)) {
                return self.rosters.get(idx);
            }
        }
        let seed = if pid_or_uid > 0 { pid_or_uid } else { dto_uid } as usize;
        self.rosters.get(seed % self.rosters.len())
    }
}

fn is_valid_pvp_htid(htid: u32) -> bool {
    htid > 0
        && htid <= 20_000
        && (gserver_data::is_protagonist_htid(htid)
            || gserver_data::hero_skill_entry_by_htid(htid).is_some()
            || gserver_data::find_inherited_tier_skill_entry(htid).is_some())
}

/// Builds an authentic 6-hero `Vec<CombatUnit>` from embedded official VNG formations,
/// matching `pid_or_uid` when present or deterministically selecting an official squad,
/// overriding the protagonist slot with `guard.utid`/`guard.dress_id` and scaling combat
/// stats realistically from `guard.level` and `guard.fight_force`.
pub(super) fn build_official_pvp_team(
    pid_or_uid: u64,
    guard: &PvpGuardFallback<'_>,
) -> Option<Vec<CombatUnit>> {
    // Unoccupied PvE NPC guards (e.g. mine pit "Thủ Vệ Mỏ" with dto_uid=0 & pid_or_uid=0)
    // keep their stronghold's PvE monster formation rather than a 6-hero PvP squad.
    if pid_or_uid == 0 && guard.dto_uid == 0 {
        return None;
    }
    let pool = OfficialOpponentPool::global();
    let roster = pool.find_for(pid_or_uid, guard.dto_uid)?;
    if roster.slots.is_empty() {
        return None;
    }

    let eff_lv = guard.level.clamp(1, 250);
    let override_utid = guard.utid.filter(|&u| is_valid_pvp_htid(u));
    let protag_idx = roster
        .slots
        .iter()
        .position(|s| gserver_data::is_protagonist_htid(s.htid))
        .unwrap_or(0);

    let unit_count = roster.slots.len().min(6) as u64;
    let per_hero_fc = (guard.fight_force / unit_count.max(1)).clamp(50, 10_000_000_000);
    // Authentic VNG production ratio (from official formation snapshots):
    // hp ~ 0.30 * per_hero_fc, atk ~ 0.032 * per_hero_fc, pdef/mdef ~ 0.024 * per_hero_fc.
    let target_power = (u128::from(per_hero_fc) * 86 / 1_000).max(10);

    let mut units = Vec::with_capacity(roster.slots.len().min(6));
    let mut used_htids: Vec<u32> = Vec::with_capacity(6);
    for (idx, slot) in roster.slots.iter().take(6).enumerate() {
        let mut htid = slot.htid;
        let mut dress_id = slot.dress_id;
        if idx == protag_idx {
            if let Some(u) = override_utid {
                htid = u;
            }
            if guard.dress_id > 0 {
                dress_id = guard.dress_id;
            }
        }
        if used_htids.contains(&htid) {
            continue;
        }
        used_htids.push(htid);

        let evolve_cap = (eff_lv / 10).clamp(1, 25);
        let evolve_lv = slot.evolve_level.min(evolve_cap);
        let awake_cap = (eff_lv / 35).min(6);
        let awake_rk = slot.awake_rank.min(awake_cap);

        let mut hero = HeroInstance::from_template_with_awake(
            guard.hid_base.saturating_add(idx as u64),
            htid,
            eff_lv,
            awake_rk,
        );
        hero.evolve_level = evolve_lv;
        hero.dress_id = dress_id;

        let mut unit = CombatUnit::from_hero(&hero, slot.pos);
        let base_power = ((unit.max_hp.max(1) / 10)
            + unit.atk.max(1)
            + (unit.pdef.max(0) + unit.mdef.max(0)) / 2)
            .max(100) as u128;
        let ratio_bp = ((target_power * 10_000) / base_power).clamp(10, 50_000_000);
        let scale = |v: i64, floor: i64, ceil: i64| -> i64 {
            let scaled = (i128::from(v.max(1)) * ratio_bp as i128) / 10_000;
            (scaled as i64).clamp(floor, ceil)
        };
        unit.max_hp = scale(unit.max_hp, 25, 3_000_000_000);
        unit.cur_hp = unit.max_hp;
        unit.atk = scale(unit.atk, 5, 500_000_000);
        unit.melee_atk = scale(unit.melee_atk.max(unit.atk), 5, 500_000_000);
        unit.magic_atk = scale(unit.magic_atk.max(unit.atk), 5, 500_000_000);
        unit.gen_atk = scale(unit.gen_atk.max(unit.atk), 5, 500_000_000);
        unit.pdef = scale(unit.pdef.max(10), 2, 300_000_000);
        unit.mdef = scale(unit.mdef.max(10), 2, 300_000_000);
        units.push(unit);
    }

    if units.is_empty() {
        None
    } else {
        Some(units)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn official_pvp_team_builds_six_real_heroes_with_safe_stats() {
        let guard = PvpGuardFallback {
            dto_uid: 2_612_211,
            stronghold_id: 710_001,
            hid_base: 96_000_000,
            uname: "Tiên-ThanhY",
            utid: Some(30),
            level: 230,
            fight_force: 15_603_653_456,
            dress_id: 59,
        };
        let team = build_official_pvp_team(2_612_211, &guard).expect("official 6-hero team");
        assert_eq!(team.len(), 6, "opponent must have 6 real heroes");
        assert!(team.iter().all(|u| u.htid > 0 && u.htid <= 20_000));
        assert!(team.iter().any(|u| u.htid == 30 && u.dress_id == 59));
        assert!(team
            .iter()
            .all(|u| u.max_hp >= 500 && u.max_hp <= 3_000_000_000));
        assert!(team.iter().all(|u| u.atk >= 50 && u.atk <= 500_000_000));
    }

    #[test]
    fn official_pvp_team_exact_match_and_low_fc_scaling() {
        let pool = OfficialOpponentPool::global();
        assert!(pool.rosters.len() >= 15, "loaded official rosters");
        let first = &pool.rosters[0];
        let guard = PvpGuardFallback {
            dto_uid: first.uid,
            stronghold_id: 710_001,
            hid_base: 97_000_000,
            uname: "Alley",
            utid: None,
            level: 80,
            fight_force: 120_000,
            dress_id: 1,
        };
        let team = build_official_pvp_team(first.pid, &guard).expect("exact pid match");
        assert_eq!(team.len(), first.slots.len());
        assert_eq!(team[0].htid, u64::from(first.slots[0].htid));
    }
}
