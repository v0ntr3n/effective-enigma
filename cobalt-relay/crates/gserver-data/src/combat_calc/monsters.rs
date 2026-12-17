use super::loader::{count_delim, fast_u64, fast_u8, parse_i64_pairs, split_tabs};
use super::{AuthenticGameDb, MonsterCombatRecord};

fn parse_stage_monster_pairs(s: &str) -> Vec<(u64, u8)> {
    if s.is_empty() {
        return Vec::new();
    }
    let mut out = Vec::with_capacity(count_delim(s, b','));
    for tok in s.split(',') {
        if let Some((m_s, p_s)) = tok.split_once(':') {
            if let (Some(mid), Some(pos)) = (fast_u64(m_s), fast_u8(p_s)) {
                if mid > 0 {
                    out.push((mid, pos.min(5)));
                }
            }
        }
    }
    out
}

impl MonsterCombatRecord {
    #[inline]
    pub(super) fn apply_extra_affix(&mut self, k: u16, v: i64) {
        match k {
            2 => self.melee_atk = v,
            3 => self.magic_atk = v,
            6 => self.lead = v,
            7 => self.force = v,
            8 => self.intellect = v,
            10 => self.speed = v,
            27 => self.init_rage = v as i32,
            28 => self.max_rage = v as i32,
            32 => self.final_dmg = v,
            33 => self.final_undamage = v,
            34 => self.hit_bonus = v,
            35 => self.crit = v,
            36 => self.parry = v,
            37 => self.dodge = v,
            38 => self.crit_resist = v,
            39 => self.parry_resist = v,
            40 => self.parry_undamage_ratio = v,
            42 => self.crit_damage_ratio = v,
            51 => self.final_damage_add = v,
            52 => self.final_undamage_add = v,
            98 => self.pvp_dmg_bp = v,
            99 => self.pvp_avoid_bp = v,
            100 => self.pve_dmg_bp = v,
            101 => self.pve_avoid_bp = v,
            126 => self.angryness_resis = v,
            138 => self.new_rage_atk_dmg_add = v,
            139 => self.new_rage_atk_undmg_add = v,
            140 => self.new_com_atk_dmg_add = v,
            141 => self.new_com_atk_undmg_add = v,
            183 => self.ignore_deduction_blood = v,
            _ => {}
        }
    }
}

impl AuthenticGameDb {
    pub(super) fn load_monster_stage_section(&mut self, sec: &str, line: &str) {
        match sec {
            "SKILL_CHANNEL" => {
                if let Some(p) = split_tabs::<2>(line) {
                    if let (Ok(skid), Ok(ch)) = (p[0].parse::<u32>(), p[1].parse::<u8>()) {
                        self.skill_channels.push((skid, ch));
                    }
                }
            }
            "DOTA_ONE_KEY_PASS" => {
                if let Some(p) = split_tabs::<2>(line) {
                    let is_tm = p[0] == "1";
                    if let Ok(dota_bp) = p[1].parse::<u32>() {
                        self.dota_one_key_pass_bp[usize::from(is_tm)] = dota_bp;
                    }
                }
            }
            "DEVIL_SOARING_SCALE" => {
                if let Some(p) = split_tabs::<4>(line) {
                    let is_soaring = p[0] == "1";
                    if let (Ok(copy_id), Ok(fr_pct)) = (p[1].parse::<u32>(), p[2].parse::<u32>()) {
                        self.devil_soaring_scales
                            .insert((is_soaring, copy_id), (parse_i64_pairs(p[3]), fr_pct));
                    }
                }
            }
            "STAGE_MONSTERS" => {
                if let Some(p) = split_tabs::<4>(line) {
                    let is_tm = p[0] == "1";
                    if let Ok(stage_id) = p[1].parse::<u32>() {
                        let cp = p[2].parse::<u64>().unwrap_or(0);
                        let mons = parse_stage_monster_pairs(p[3]);
                        if cp > 0 {
                            self.stage_combat.insert((is_tm, stage_id), cp);
                        }
                        if !mons.is_empty() {
                            self.stage_monsters.insert((is_tm, stage_id), mons);
                        }
                    }
                }
            }
            _ => {}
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
        let mut mons = self
            .stage_monsters
            .get(&(is_tm, stage_id))
            .cloned()
            .unwrap_or_default();
        // Exclude scripted cutscene NPC `10020695` (250k HP / 10k ATK plot actor) that leaked
        // from `team.db::other_monsters` into `stage_monsters` for Chapter 2 boss `100206`
        // (`recommend_fc=2200`); `stage_extra_monsters(100206)` keeps both actors for dialog `20602`.
        if !is_tm && stage_id == 100_206 && mons.len() > 1 {
            mons.retain(|&(mid, _)| mid != 10_020_695);
        }
        mons
    }

    /// Returns recommended/gate combat power (`combat` / `recommend_fc` / `pve_fight`) for a stage or tower floor,
    /// falling back to the DB-weighted combat power of the stage's monster squad when DB `recommend_fc` is unset.
    pub fn stage_combat_power(&self, stage_id: u32, is_tm: bool) -> Option<u64> {
        if let Some(&cp) = self
            .stage_combat
            .get(&(is_tm, stage_id))
            .filter(|&&v| v > 0)
        {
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
    pub fn devil_soaring_scale(
        &self,
        copy_id: u32,
        is_soaring: bool,
    ) -> Option<(Vec<(u16, i64)>, u32)> {
        self.devil_soaring_scales
            .get(&(is_soaring, copy_id))
            .cloned()
    }
}
