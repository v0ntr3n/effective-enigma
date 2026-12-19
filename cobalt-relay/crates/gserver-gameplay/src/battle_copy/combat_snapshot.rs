use crate::player::{HeroInstance, PlayerState};
use crate::protocol::DtoValue;

use super::combat::CombatUnit;

fn extract_units_from_squad_and_lookup<'a, F>(
    utid: u32,
    player_level: u32,
    formation: &[u64; 6],
    battle_positions: &[u32; 6],
    mut squad_in: gserver_data::SquadCalcInput,
    get_hero: F,
) -> (Vec<CombatUnit>, u64)
where
    F: Fn(u64) -> Option<&'a HeroInstance>,
{
    let db = gserver_data::AuthenticGameDb::global();
    let unbumped_fc = if squad_in.slots[0]
        .as_ref()
        .is_some_and(|s| s.level < player_level)
    {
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
        let eff_level = if slot == 0 && hero.level < player_level {
            player_level
        } else {
            hero.level
        };
        let bpos = battle_positions[slot].min(5);
        let unit = if let Some(mut st) = squad_out.slot_stats[slot].take() {
            let immune_ids = std::mem::take(&mut st.immune_ids);
            CombatUnit::from_hero_parts(hero, eff_level, &st, immune_ids, bpos)
        } else {
            CombatUnit::from_hero_with_level_override(hero, eff_level, bpos)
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
    let squad_in = player
        .roster
        .build_squad_calc_input(player.uid, player.is_tm);
    extract_units_from_squad_and_lookup(
        player.utid,
        player.level,
        &player.roster.formation,
        &player.roster.battle_positions,
        squad_in,
        |hid| player.roster.heroes.get(&hid),
    )
}

pub fn extract_player_combat_units(player: &PlayerState) -> Vec<CombatUnit> {
    let mut squad_in = player
        .roster
        .build_squad_calc_input(player.uid, player.is_tm);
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
        let eff_level = if slot == 0 && hero.level < player.level {
            player.level
        } else {
            hero.level
        };
        let bpos = player.roster.battle_positions[slot].min(5);
        let unit = if let Some(mut st) = squad_out.slot_stats[slot].take() {
            let immune_ids = std::mem::take(&mut st.immune_ids);
            CombatUnit::from_hero_parts(hero, eff_level, &st, immune_ids, bpos)
        } else {
            CombatUnit::from_hero_with_level_override(hero, eff_level, bpos)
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
    pub(super) avatar_id: u32,
    pub(super) title_id: u32,
    pub(super) formation: [u64; 6],
    pub(super) battle_positions: [u32; 6],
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
            avatar_id: p.avatar_id,
            title_id: p.title_id,
            formation: p.roster.formation,
            battle_positions: p.roster.battle_positions,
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
        self.avatar_id = p.avatar_id;
        self.title_id = p.title_id;
        self.squad_base = p.roster.squad_base_arc();
        self.formation = p.roster.formation;
        self.battle_positions = p.roster.battle_positions;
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
            .or_else(|| {
                gserver_data::AuthenticGameDb::global()
                    .cached_player_squad_input(self.uid, self.is_tm)
            })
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
            &self.battle_positions,
            self.build_squad_calc_input(),
            |hid| self.hero_by_hid(hid),
        )
    }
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
        (
            "utid",
            DtoValue::from(normalize_protagonist_utid(utid, uid)),
        ),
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
