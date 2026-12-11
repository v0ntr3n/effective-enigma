use std::collections::{BTreeMap, BTreeSet};

use crate::bag::{classify_template_id, BagDelta, BagItem, BagType};
use crate::error::{PlayerError, Result};
use crate::formation::{is_valid_battle_grid_cell, DEFAULT_SQUAD_TO_GRID};
use crate::json::JsonValue;
use crate::models::{
    is_authentic_item_pill_tid, normalize_pill_rank_and_level, pill_config_cost_items,
    pill_config_id_for_rank_level, pill_config_level_stone_cost, CurrencyType, HeroInstance,
    PlayerProfile,
};

use super::EXP_PILLS;

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct HeroLevelUpOutcome {
    pub hid: u64,
    pub old_level: u32,
    pub new_level: u32,
    pub exp: u64,
}

#[derive(Clone, Debug, PartialEq)]
pub struct HeroLevelUpVnsg2Outcome {
    pub hid: u64,
    pub old_lv: u32,
    pub newlv: u32,
    pub exp: u64,
    pub exp_delta: u64,
    pub copper_spent: u64,
    pub item_cost: BTreeMap<u32, u32>,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct HeroEvolveVnsg2Outcome {
    pub hid: u64,
    pub old_evolve_lv: u32,
    pub new_evolve_lv: u32,
    pub del_hero_hids: Vec<u64>,
    pub pills_used: u32,
    pub copper_spent: u64,
    pub bag_deltas: BagDelta,
}

impl PlayerProfile {
    fn ensure_unique_htid_for_deployment(
        &self,
        hid: u64,
        ig_sq: Option<u8>,
        ig_pt: Option<u8>,
        ig_bd: Option<u8>,
    ) -> Result<()> {
        let target_htid = self
            .heroes
            .get(&hid)
            .ok_or(PlayerError::HeroNotFound(hid))?
            .htid;
        for (map, ig) in [
            (&self.formation.position, ig_sq),
            (&self.formation.partner, ig_pt),
            (&self.formation.buddy, ig_bd),
        ] {
            for (&s, &other_hid) in map {
                if Some(s) != ig
                    && other_hid != 0
                    && other_hid != hid
                    && self
                        .heroes
                        .get(&other_hid)
                        .is_some_and(|o| o.htid == target_htid)
                {
                    return Err(PlayerError::DuplicateHeroTemplateInSquad { htid: target_htid });
                }
            }
        }
        Ok(())
    }

    pub fn set_hero_to_position(&mut self, slot: u8, hid: u64) -> Result<Option<u64>> {
        self.set_squad_slot(slot, hid)
    }

    pub fn set_squad_slot(&mut self, slot: u8, hid: u64) -> Result<Option<u64>> {
        if !(1..=6).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "squad slot must be in 1..=6, got {slot}"
            )));
        }
        if !self.heroes.contains_key(&hid) {
            return Err(PlayerError::HeroNotFound(hid));
        }
        if self
            .formation
            .partner
            .values()
            .chain(self.formation.buddy.values())
            .any(|&h| h == hid)
        {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "hero hid={hid} is currently in partner/buddy and must be removed first"
            )));
        }
        if let Some(&old_hid) = self.formation.position.get(&slot) {
            if old_hid == hid {
                return Ok(Some(old_hid));
            }
            if old_hid == self.protagonist_hid
                && !self.formation.position.values().any(|&h| h == hid)
            {
                return Err(PlayerError::ProtagonistCannotBeRemoved { hid: old_hid });
            }
        }
        self.ensure_unique_htid_for_deployment(hid, Some(slot), None, None)?;
        if let Some(prev_slot) = self.formation.squad_slot_of(hid) {
            self.trans_hero(prev_slot, slot)?;
            return Ok(self.formation.position.get(&prev_slot).copied());
        }
        let prev_hid = self.formation.position.insert(slot, hid);
        if let Some(old_h) = prev_hid {
            for cell_hid in self.formation.grid_formation.values_mut() {
                if *cell_hid == old_h {
                    *cell_hid = hid;
                }
            }
        }
        self.formation.sync_grid_with_squad();
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(prev_hid)
    }

    pub fn unset_hero_from_position(&mut self, slot: u8) -> Result<(u64, BagDelta)> {
        if !(1..=6).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "squad slot must be in 1..=6, got {slot}"
            )));
        }
        let hid = self.formation.position.get(&slot).copied().ok_or_else(|| {
            PlayerError::InvalidFormationSlot(format!("squad slot {slot} is already empty"))
        })?;
        if hid == self.protagonist_hid {
            return Err(PlayerError::ProtagonistCannotBeRemoved { hid });
        }

        let mut to_return: Vec<BagItem> = [
            &self.formation.arming,
            &self.formation.spirit,
            &self.formation.yan_wu,
            &self.formation.brochure,
            &self.formation.soul_skill,
        ]
        .into_iter()
        .filter_map(|outer| outer.get(&slot))
        .flat_map(|m| m.values().cloned())
        .collect();
        for single in [&self.formation.soul_stone, &self.formation.soul_jade] {
            if let Some(it) = single.get(&slot) {
                to_return.push(it.clone());
            }
        }

        let mut needed_per_bag: BTreeMap<BagType, u32> = BTreeMap::new();
        for item in &to_return {
            let (_, bt) = classify_template_id(item.item_template_id)?;
            if !bt.is_template_stackable(item.item_template_id) {
                *needed_per_bag.entry(bt).or_insert(0) += 1;
            }
        }
        for (bt, need) in needed_per_bag {
            self.ensure_bag_grid_capacity(bt, need)?;
        }

        let mut delta = BagDelta::new();
        for item in to_return {
            delta.record_item(self.inventory.insert_instance(item)?);
        }
        for outer in [
            &mut self.formation.arming,
            &mut self.formation.spirit,
            &mut self.formation.yan_wu,
            &mut self.formation.brochure,
            &mut self.formation.soul_skill,
        ] {
            if let Some(m) = outer.get_mut(&slot) {
                m.clear();
            }
        }
        self.formation.soul_stone.remove(&slot);
        self.formation.soul_jade.remove(&slot);
        self.formation.attr_skins.remove(&slot);
        self.formation.position.remove(&slot);
        self.formation.sync_grid_with_squad();
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((hid, delta))
    }

    pub fn unset_squad_slot(&mut self, slot: u8) -> Result<u64> {
        Ok(self.unset_hero_from_position(slot)?.0)
    }
    pub fn swap_squad_slots(&mut self, slot_a: u8, slot_b: u8) -> Result<()> {
        self.trans_hero(slot_a, slot_b)
    }

    pub fn trans_hero(&mut self, slot_a: u8, slot_b: u8) -> Result<()> {
        if !(1..=6).contains(&slot_a) || !(1..=6).contains(&slot_b) {
            return Err(PlayerError::InvalidFormationSlot(
                "squad slots must be in 1..=6".into(),
            ));
        }
        if slot_a == slot_b {
            return Ok(());
        }
        let (a, b) = (
            self.formation.position.remove(&slot_a),
            self.formation.position.remove(&slot_b),
        );
        if let Some(hid_a) = a {
            self.formation.position.insert(slot_b, hid_a);
        }
        if let Some(hid_b) = b {
            self.formation.position.insert(slot_a, hid_b);
        }
        if let (Some(hid_a), Some(hid_b)) = (a, b) {
            for val in self.formation.grid_formation.values_mut() {
                if *val == hid_a {
                    *val = hid_b;
                } else if *val == hid_b {
                    *val = hid_a;
                }
            }
        }
        self.formation.sync_grid_with_squad();
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(())
    }

    fn validate_battle_grid_map(
        &self,
        grid_map: &BTreeMap<u8, u64>,
        strict_visible: bool,
    ) -> Result<()> {
        let mut placed_hids = BTreeSet::new();
        for (&grid_pos, &hid) in grid_map {
            if strict_visible && !is_valid_battle_grid_cell(grid_pos) {
                return Err(PlayerError::InvalidFormationSlot(format!(
                    "battle grid cell must be in {{2, 3, 5, 6, 8, 9}}, got {grid_pos}"
                )));
            } else if !strict_visible && !(1..=9).contains(&grid_pos) {
                return Err(PlayerError::InvalidFormationSlot(format!(
                    "battle grid cell must be in 1..=9, got {grid_pos}"
                )));
            }
            if hid == 0 {
                return Err(PlayerError::InvalidFormationSlot(
                    "battle grid map must omit empty cells instead of storing hid=0".into(),
                ));
            }
            if !placed_hids.insert(hid) {
                return Err(PlayerError::InvalidFormationSlot(format!(
                    "duplicate hid={hid} in battle grid"
                )));
            }
        }
        let active_hids: BTreeSet<u64> = self.formation.position.values().copied().collect();
        if placed_hids != active_hids {
            return Err(PlayerError::InvalidFormationSlot(
                "grid_formation must contain the exact set of active squad hids".into(),
            ));
        }
        Ok(())
    }

    pub fn set_battle_grid(&mut self, grid_map: BTreeMap<u8, u64>) -> Result<()> {
        self.validate_battle_grid_map(&grid_map, true)?;
        self.formation.grid_formation = grid_map;
        self.bump_revision();
        Ok(())
    }

    pub fn set_grid_formation(&mut self, grid_map: BTreeMap<u8, u64>) -> Result<()> {
        self.validate_battle_grid_map(&grid_map, false)?;
        let (mut sanitized, mut needs_remap) = (BTreeMap::new(), Vec::new());
        for (cell, hid) in grid_map {
            if is_valid_battle_grid_cell(cell) {
                sanitized.insert(cell, hid);
            } else {
                needs_remap.push((cell, hid));
            }
        }
        for (old_cell, hid) in needs_remap {
            let preferred = match old_cell {
                1 => 2,
                4 => 5,
                7 => 8,
                _ => 3,
            };
            if !sanitized.contains_key(&preferred) {
                sanitized.insert(preferred, hid);
            } else if let Some(g) = DEFAULT_SQUAD_TO_GRID
                .into_iter()
                .find(|g| !sanitized.contains_key(g))
            {
                sanitized.insert(g, hid);
            }
        }
        self.formation.grid_formation = sanitized;
        self.bump_revision();
        Ok(())
    }

    fn deploy_support_slot(
        &mut self,
        slot: u8,
        max_slot: u8,
        label: &str,
        is_buddy: bool,
        hid: u64,
    ) -> Result<Option<u64>> {
        if !(1..=max_slot).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "{label} slot must be in 1..={max_slot}, got {slot}"
            )));
        }
        if hid == 0 {
            let prev = if is_buddy {
                crate::formation::FormationState::update_buddy_slot_and_recalc(self, slot, 0)
            } else {
                crate::formation::FormationState::update_partner_slot_and_recalc(self, slot, 0)
            };
            self.bump_revision();
            return Ok(prev);
        }
        let hero = self
            .heroes
            .get(&hid)
            .ok_or(PlayerError::HeroNotFound(hid))?;
        if hero.is_protagonist() {
            return Err(PlayerError::ProtagonistCannotBeRemoved { hid });
        }
        let other_map = if is_buddy {
            &self.formation.partner
        } else {
            &self.formation.buddy
        };
        if self
            .formation
            .position
            .values()
            .chain(other_map.values())
            .any(|&h| h == hid)
        {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "hero hid={hid} is already deployed in another formation table"
            )));
        }
        self.ensure_unique_htid_for_deployment(
            hid,
            None,
            (!is_buddy).then_some(slot),
            is_buddy.then_some(slot),
        )?;
        let prev = if is_buddy {
            crate::formation::FormationState::update_buddy_slot_and_recalc(self, slot, hid)
        } else {
            crate::formation::FormationState::update_partner_slot_and_recalc(self, slot, hid)
        };
        self.bump_revision();
        Ok(prev)
    }

    pub fn open_partner(&mut self, slot: u8, gold_cost: u64, now_ts: u64) -> Result<()> {
        if !(1..=12).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "partner slot must be in 1..=12, got {slot}"
            )));
        }
        if self.formation.partner.contains_key(&slot) {
            return Ok(());
        }
        if gold_cost > 0 {
            self.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
        }
        self.formation.partner.insert(slot, 0);
        self.bump_revision();
        Ok(())
    }

    pub fn open_partner_slot(&mut self, slot: u8) -> Result<()> {
        self.open_partner(slot, 0, 0)
    }
    pub fn set_partner(&mut self, slot: u8, hid: u64) -> Result<Option<u64>> {
        self.set_partner_slot(slot, hid)
    }
    pub fn set_partner_slot(&mut self, slot: u8, hid: u64) -> Result<Option<u64>> {
        self.deploy_support_slot(slot, 12, "partner", false, hid)
    }

    pub fn unset_multi_partner(&mut self, slots: Option<&[u8]>) -> Result<Vec<u64>> {
        let targets: Vec<u8> = slots.map_or_else(
            || self.formation.partner.keys().copied().collect(),
            <[u8]>::to_vec,
        );
        for &s in &targets {
            if !(1..=12).contains(&s) {
                return Err(PlayerError::InvalidFormationSlot(format!(
                    "partner slot must be in 1..=12, got {s}"
                )));
            }
        }
        let removed =
            crate::formation::FormationState::clear_partner_slots_and_recalc(self, &targets);
        self.bump_revision();
        Ok(removed)
    }

    pub fn open_buddy(&mut self, slot: u8, gold_cost: u64, now_ts: u64) -> Result<()> {
        if !(1..=8).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "buddy slot must be in 1..=8, got {slot}"
            )));
        }
        if self.formation.buddy.contains_key(&slot) {
            return Ok(());
        }
        if gold_cost > 0 {
            self.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
        }
        self.formation.buddy.insert(slot, 0);
        self.formation.buddy_level_info.entry(slot).or_insert(1);
        self.bump_revision();
        Ok(())
    }

    pub fn set_buddy(&mut self, slot: u8, hid: u64) -> Result<Option<u64>> {
        self.deploy_support_slot(slot, 8, "buddy", true, hid)
    }

    pub fn buddy_lv_up(&mut self, slot: u8, copper_cost: u64, now_ts: u64) -> Result<u32> {
        if !(1..=8).contains(&slot) || !self.formation.buddy.contains_key(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "buddy slot {slot} is locked or invalid"
            )));
        }
        if copper_cost > 0 {
            self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
        }
        let entry = self.formation.buddy_level_info.entry(slot).or_insert(1);
        *entry = entry.saturating_add(1);
        let new_lv = *entry;
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(new_lv)
    }

    pub fn reborn_buddy(&mut self, slot: u8, gold_cost: u64, now_ts: u64) -> Result<(u32, u64)> {
        if !(1..=8).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "buddy slot must be in 1..=8, got {slot}"
            )));
        }
        let cur_lv = self
            .formation
            .buddy_level_info
            .get(&slot)
            .copied()
            .unwrap_or(1);
        if cur_lv <= 1 {
            return Err(PlayerError::InvalidParameter(format!(
                "buddy slot {slot} is already Lv.1"
            )));
        }
        if gold_cost > 0 {
            self.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
        }
        let copper_refund = u64::from(cur_lv - 1) * 10_000;
        self.formation.buddy_level_info.insert(slot, 1);
        self.grant_currency(CurrencyType::Copper, copper_refund, now_ts);
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((1, copper_refund))
    }

    pub fn summon_hero(&mut self, htid: u32, initial_level: u32) -> Result<u64> {
        if htid == 0 {
            return Err(PlayerError::InvalidParameter("htid must be > 0".into()));
        }
        if gserver_data::is_protagonist_htid(htid) {
            return Err(PlayerError::InvalidParameter(format!(
                "protagonist htid={htid} cannot be summoned via summon_hero"
            )));
        }
        if (self.heroes.len() as u32) >= self.max_hero_capacity() {
            return Err(PlayerError::HeroBagFull {
                max_heroes: self.max_hero_capacity(),
            });
        }
        let hid = self.next_hid;
        self.next_hid += 1;
        self.heroes
            .insert(hid, HeroInstance::new(hid, htid, initial_level.max(1)));
        self.bump_revision();
        Ok(hid)
    }

    pub fn level_up_hero(
        &mut self,
        hid: u64,
        levels: u32,
        copper_cost: u64,
        soul_cost: u64,
        now_ts: u64,
    ) -> Result<HeroLevelUpOutcome> {
        if levels == 0 {
            return Err(PlayerError::InvalidParameter("levels must be > 0".into()));
        }
        let hero = self
            .heroes
            .get(&hid)
            .ok_or(PlayerError::HeroNotFound(hid))?;
        if hero.is_protagonist() {
            return Err(PlayerError::InvalidParameter(
                "protagonist level tracks PlayerProfile.level via add_player_exp".into(),
            ));
        }
        for (ct, cost) in [
            (CurrencyType::Copper, copper_cost),
            (CurrencyType::HeroSoul, soul_cost),
        ] {
            if self.currency(ct) < cost {
                return Err(PlayerError::InsufficientCurrency {
                    currency: ct.vnsg2_key(),
                    available: self.currency(ct),
                    required: cost,
                });
            }
        }
        if copper_cost > 0 {
            self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
        }
        if soul_cost > 0 {
            self.consume_currency(CurrencyType::HeroSoul, soul_cost, now_ts)?;
        }

        let hero_mut = self.heroes.get_mut(&hid).expect("verified");
        let old_level = hero_mut.level;
        hero_mut.level = hero_mut.level.saturating_add(levels);
        let (new_level, exp) = (hero_mut.level, hero_mut.exp);
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(HeroLevelUpOutcome {
            hid,
            old_level,
            new_level,
            exp,
        })
    }

    pub fn hero_level_up_vnsg2(
        &mut self,
        hid: u64,
        add_lv_count: u32,
        now_ts: u64,
    ) -> Result<HeroLevelUpVnsg2Outcome> {
        if add_lv_count == 0 {
            return Err(PlayerError::InvalidParameter(
                "add_lv_count must be > 0".into(),
            ));
        }
        let hero = self
            .heroes
            .get(&hid)
            .ok_or(PlayerError::HeroNotFound(hid))?;
        if hero.is_protagonist() {
            return Err(PlayerError::InvalidParameter(
                "protagonist level tracks PlayerProfile.level via add_player_exp".into(),
            ));
        }
        let (old_lv, old_exp) = (hero.level, hero.exp);
        let level_cap = self.level.max(old_lv).min(210);
        let target_lv = old_lv.saturating_add(add_lv_count).min(level_cap);
        if target_lv <= old_lv {
            return Err(PlayerError::InvalidParameter(
                "hero has already reached the level cap".into(),
            ));
        }

        let curve_id = gserver_data::authentic_hero(hero.htid)
            .map(|h| h.exp_id)
            .or_else(|| gserver_data::hero_by_htid(hero.htid).map(|h| h.exp_curve_id))
            .unwrap_or(4);
        let auth_curve = gserver_data::authentic_exp_curve(curve_id);
        let fallback_curve = if auth_curve.is_none() {
            gserver_data::exp_curve_by_id(curve_id)
        } else {
            None
        };

        let cur_tot = if let Some(curve) = auth_curve {
            old_exp.max(curve.total_exp_for_level(old_lv))
        } else if let Some(curve) = fallback_curve {
            old_exp.max(curve.total_exp_for_level(old_lv))
        } else {
            old_exp
        };
        let dst_tot = if let Some(curve) = auth_curve {
            curve.total_exp_for_level(target_lv)
        } else if let Some(curve) = fallback_curve {
            curve.total_exp_for_level(target_lv)
        } else {
            cur_tot.saturating_add(u64::from(target_lv - old_lv) * 600)
        };
        let cap_tot = if let Some(curve) = auth_curve {
            curve.total_exp_for_level(level_cap)
        } else if let Some(curve) = fallback_curve {
            curve.total_exp_for_level(level_cap)
        } else {
            cur_tot.saturating_add(u64::from(level_cap - old_lv) * 600)
        };
        let needed_exp = dst_tot
            .saturating_sub(cur_tot)
            .max(u64::from(target_lv - old_lv) * 300);

        let total_avail_exp: u64 = EXP_PILLS.iter().fold(0u64, |acc, &(ptid, pval)| {
            acc.saturating_add(self.inventory.count_by_template(ptid).saturating_mul(pval))
        });
        if total_avail_exp == 0 {
            return Err(PlayerError::InsufficientItemCount {
                template_id: 17_001,
                available: 0,
                required: needed_exp,
            });
        }

        let mut to_consume = Vec::<(u32, u32, u64)>::new();
        if total_avail_exp <= needed_exp {
            // Partial EXP feeding: consume all available EXP books so remaining books advance
            // hero EXP progress (and any intermediate levels) instead of rejecting.
            for &(ptid, pval) in &EXP_PILLS {
                let avail = self.inventory.count_by_template(ptid);
                if avail > 0 {
                    to_consume.push((ptid, avail as u32, pval));
                }
            }
        } else {
            let mut rem_exp = needed_exp;
            for &(ptid, pval) in &EXP_PILLS {
                if rem_exp == 0 {
                    break;
                }
                let take = (rem_exp / pval).min(self.inventory.count_by_template(ptid));
                if take > 0 {
                    to_consume.push((ptid, take as u32, pval));
                    rem_exp -= take * pval;
                }
            }
            if rem_exp > 0 {
                for &(ptid, pval) in EXP_PILLS.iter().rev() {
                    let already = to_consume
                        .iter()
                        .find(|&&(t, _, _)| t == ptid)
                        .map_or(0, |&(_, c, _)| u64::from(c));
                    let avail = self
                        .inventory
                        .count_by_template(ptid)
                        .saturating_sub(already);
                    if avail > 0 {
                        let take = rem_exp.div_ceil(pval).min(avail);
                        if let Some(entry) = to_consume.iter_mut().find(|e| e.0 == ptid) {
                            entry.1 += take as u32;
                        } else {
                            to_consume.push((ptid, take as u32, pval));
                        }
                        rem_exp = rem_exp.saturating_sub(take * pval);
                        if rem_exp == 0 {
                            break;
                        }
                    }
                }
            }
        }

        let total_exp_fed: u64 = to_consume
            .iter()
            .map(|&(_, c, pval)| u64::from(c) * pval)
            .sum();
        self.consume_currency(CurrencyType::Copper, total_exp_fed, now_ts)?;
        let (mut bag_deltas, mut item_cost) = (BagDelta::new(), BTreeMap::new());
        for (ptid, cnt, _) in to_consume {
            bag_deltas.merge(self.remove_item_by_template_with_delta(ptid, cnt)?.1);
            *item_cost.entry(ptid).or_insert(0) += cnt;
        }

        let raw_new_tot = cur_tot.saturating_add(total_exp_fed);
        let new_lv = if total_avail_exp >= needed_exp {
            target_lv
        } else if let Some(curve) = auth_curve {
            curve
                .level_from_total_exp(raw_new_tot, old_lv)
                .clamp(old_lv, target_lv)
        } else if let Some(curve) = fallback_curve {
            curve
                .level_from_total_exp(raw_new_tot, old_lv)
                .clamp(old_lv, target_lv)
        } else {
            old_lv
                .saturating_add((total_exp_fed / 600) as u32)
                .min(target_lv)
        };
        let final_tot = if new_lv >= level_cap {
            raw_new_tot.min(cap_tot)
        } else {
            raw_new_tot
        };
        let cur_lv_base = if let Some(curve) = auth_curve {
            curve.total_exp_for_level(new_lv)
        } else if let Some(curve) = fallback_curve {
            curve.total_exp_for_level(new_lv)
        } else {
            final_tot
        };
        let leftover_exp = final_tot.saturating_sub(cur_lv_base);
        let exp_delta = final_tot.saturating_sub(old_exp);

        let hero_mut = self.heroes.get_mut(&hid).expect("verified");
        hero_mut.level = new_lv;
        hero_mut.exp = final_tot;
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(HeroLevelUpVnsg2Outcome {
            hid,
            old_lv,
            newlv: new_lv,
            exp: leftover_exp,
            exp_delta,
            copper_spent: total_exp_fed,
            item_cost,
            bag_deltas,
        })
    }

    pub fn evolve_hero(
        &mut self,
        hid: u64,
        sacrifice_hids: &[u64],
        copper_cost: u64,
        now_ts: u64,
    ) -> Result<u32> {
        if !self.heroes.contains_key(&hid) {
            return Err(PlayerError::HeroNotFound(hid));
        }
        let mut seen = BTreeSet::new();
        for &sac_hid in sacrifice_hids {
            if sac_hid == hid {
                return Err(PlayerError::InvalidParameter(
                    "cannot sacrifice target hero into itself".into(),
                ));
            }
            if !seen.insert(sac_hid) {
                return Err(PlayerError::InvalidParameter(format!(
                    "duplicate sacrifice hid={sac_hid}"
                )));
            }
            let sac = self
                .heroes
                .get(&sac_hid)
                .ok_or(PlayerError::HeroNotFound(sac_hid))?;
            if sac.is_protagonist() {
                return Err(PlayerError::ProtagonistCannotBeRemoved { hid: sac_hid });
            }
            if sac.is_lock != 0 {
                return Err(PlayerError::InvalidParameter(format!(
                    "locked hero hid={sac_hid} cannot be sacrificed"
                )));
            }
            if self.formation.is_hero_deployed(sac_hid) {
                return Err(PlayerError::InvalidParameter(format!(
                    "deployed hero hid={sac_hid} cannot be sacrificed"
                )));
            }
        }
        if copper_cost > 0 {
            self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
        }
        for &sac_hid in sacrifice_hids {
            self.heroes.remove(&sac_hid);
        }
        let target = self.heroes.get_mut(&hid).expect("verified");
        target.evolve_level = target.evolve_level.saturating_add(1);
        let new_evolve = target.evolve_level;
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(new_evolve)
    }

    pub fn evolve_hero_vnsg2(
        &mut self,
        hid: u64,
        one_key: bool,
        now_ts: u64,
    ) -> Result<HeroEvolveVnsg2Outcome> {
        let hero = self
            .heroes
            .get(&hid)
            .ok_or(PlayerError::HeroNotFound(hid))?;
        let (old_ev, target_htid, is_protag) =
            (hero.evolve_level, hero.htid, hero.is_protagonist());
        let (mut cur_ev, mut pills_used, mut del_hero_hids, mut bag_deltas) =
            (old_ev, 0u32, Vec::new(), BagDelta::new());

        while cur_ev < 25 {
            let step_pills = (cur_ev + 1) * 5;
            let need_dup = usize::from(!is_protag && cur_ev >= 3);
            let mut step_dups = Vec::new();
            if need_dup > 0 {
                step_dups.extend(
                    self.heroes
                        .iter()
                        .filter(|(&cid, c)| {
                            cid != hid
                                && !del_hero_hids.contains(&cid)
                                && c.htid == target_htid
                                && !c.is_protagonist()
                                && c.is_lock == 0
                                && !self.formation.is_hero_deployed(cid)
                        })
                        .map(|(&cid, _)| cid)
                        .take(need_dup),
                );
                if step_dups.len() < need_dup {
                    if cur_ev == old_ev {
                        return Err(PlayerError::InvalidParameter(format!("evolve_level {} -> {} requires {need_dup} unlocked undeployed duplicate hero(es) of htid={target_htid}", cur_ev, cur_ev + 1)));
                    }
                    break;
                }
            }
            let avail_pills = self.inventory.count_by_template(10_010);
            if avail_pills < u64::from(step_pills) {
                if cur_ev == old_ev {
                    return Err(PlayerError::InsufficientItemCount {
                        template_id: 10_010,
                        available: avail_pills,
                        required: u64::from(step_pills),
                    });
                }
                break;
            }
            self.consume_currency(CurrencyType::Copper, 0, now_ts)?;
            bag_deltas.merge(
                self.remove_item_by_template_with_delta(10_010, step_pills)?
                    .1,
            );
            for dup_hid in step_dups {
                self.heroes.remove(&dup_hid);
                del_hero_hids.push(dup_hid);
            }
            cur_ev += 1;
            pills_used += step_pills;
            if !one_key {
                break;
            }
        }

        if cur_ev == old_ev {
            return Err(PlayerError::InvalidParameter(
                "hero has reached maximum evolve_level".into(),
            ));
        }
        self.heroes.get_mut(&hid).expect("verified").evolve_level = cur_ev;
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(HeroEvolveVnsg2Outcome {
            hid,
            old_evolve_lv: old_ev,
            new_evolve_lv: cur_ev,
            del_hero_hids,
            pills_used,
            copper_spent: 0,
            bag_deltas,
        })
    }

    /// Time Machine hero evolve (`tmEvolve.doEvolve` / `tmEvolve.oneKeyEvolve`).
    ///
    /// Unlike Mainline (`hero_progress.db`, which consumes duplicate whole heroes at `+4` and up),
    /// Time Machine (`timeMachine_hero_up.db` / `timeMachine_hero_progress`) consumes hero soul
    /// fragments (`progress_new_item_id`, e.g. `50302|160` in `bag[soul]`) alongside `10010`
    /// advance pills (and `10031` for protagonist `+16..+25`), with duplicate heroes only for
    /// the handful of special rows where `progress_hero_cost` is non-empty.
    pub fn evolve_hero_tm_vnsg2(
        &mut self,
        hid: u64,
        one_key: bool,
        now_ts: u64,
    ) -> Result<HeroEvolveVnsg2Outcome> {
        let hero = self
            .heroes
            .get(&hid)
            .ok_or(PlayerError::HeroNotFound(hid))?;
        let (old_ev, target_htid, is_protag, hero_lv, hero_up, hero_awake, hero_gold) = (
            hero.evolve_level,
            hero.htid,
            hero.is_protagonist(),
            hero.level,
            hero.upgrade_level,
            hero.awake_rank,
            hero.gold_rank,
        );
        let lookup_htid = if is_protag {
            if target_htid % 2 == 1 {
                1
            } else {
                2
            }
        } else if gserver_data::tm_hero_max_evolve_level(target_htid).is_some() {
            target_htid
        } else if let Some(tpl) = gserver_data::hero_by_htid(target_htid) {
            tpl.htid
        } else {
            target_htid
        };
        let has_tm_curve = gserver_data::tm_hero_max_evolve_level(lookup_htid).is_some();

        let (mut cur_ev, mut pills_used, mut del_hero_hids, mut bag_deltas) =
            (old_ev, 0u32, Vec::new(), BagDelta::new());

        loop {
            let next_ev = cur_ev + 1;
            let step = if has_tm_curve {
                let Some(s) = gserver_data::tm_hero_progress_step(lookup_htid, next_ev) else {
                    break;
                };
                s
            } else {
                if cur_ev >= 25 {
                    break;
                }
                gserver_data::TmHeroProgressStep {
                    req_lv: 0,
                    req_red: 0,
                    req_awake: 0,
                    req_gold: 0,
                    pills_10010: next_ev * 5,
                    extra_10031: 0,
                    dup_hero_cnt: 0,
                    frag_tid: 0,
                    frag_cnt: 0,
                }
            };

            if hero_lv < u32::from(step.req_lv) {
                if cur_ev == old_ev {
                    return Err(PlayerError::InvalidParameter(format!(
                        "hero level {hero_lv} below required level {} for evolve +{next_ev}",
                        step.req_lv
                    )));
                }
                break;
            }
            if step.req_red > 0 && hero_up < u32::from(step.req_red) {
                if cur_ev == old_ev {
                    return Err(PlayerError::InvalidParameter(format!(
                        "hero upgrade_level {hero_up} below required {} for evolve +{next_ev}",
                        step.req_red
                    )));
                }
                break;
            }
            if step.req_awake > 0 && hero_awake < u32::from(step.req_awake) {
                if cur_ev == old_ev {
                    return Err(PlayerError::InvalidParameter(format!(
                        "hero awake_rank {hero_awake} below required {} for evolve +{next_ev}",
                        step.req_awake
                    )));
                }
                break;
            }
            if step.req_gold > 0 && hero_gold < u32::from(step.req_gold) {
                if cur_ev == old_ev {
                    return Err(PlayerError::InvalidParameter(format!(
                        "hero gold_rank {hero_gold} below required {} for evolve +{next_ev}",
                        step.req_gold
                    )));
                }
                break;
            }

            let need_dup = usize::from(step.dup_hero_cnt);
            let mut step_dups = Vec::new();
            if need_dup > 0 {
                step_dups.extend(
                    self.heroes
                        .iter()
                        .filter(|(&cid, c)| {
                            cid != hid
                                && !del_hero_hids.contains(&cid)
                                && c.htid == target_htid
                                && !c.is_protagonist()
                                && c.is_lock == 0
                                && !self.formation.is_hero_deployed(cid)
                        })
                        .map(|(&cid, _)| cid)
                        .take(need_dup),
                );
                if step_dups.len() < need_dup {
                    if cur_ev == old_ev {
                        return Err(PlayerError::InvalidParameter(format!(
                            "evolve_level {cur_ev} -> {next_ev} requires {need_dup} unlocked undeployed duplicate hero(es) of htid={target_htid}"
                        )));
                    }
                    break;
                }
            }

            if step.pills_10010 > 0 {
                let avail_pills = self.inventory.count_by_template(10_010);
                if avail_pills < u64::from(step.pills_10010) {
                    if cur_ev == old_ev {
                        return Err(PlayerError::InsufficientItemCount {
                            template_id: 10_010,
                            available: avail_pills,
                            required: u64::from(step.pills_10010),
                        });
                    }
                    break;
                }
            }
            if step.extra_10031 > 0 {
                let avail_extra = self.inventory.count_by_template(10_031);
                if avail_extra < u64::from(step.extra_10031) {
                    if cur_ev == old_ev {
                        return Err(PlayerError::InsufficientItemCount {
                            template_id: 10_031,
                            available: avail_extra,
                            required: u64::from(step.extra_10031),
                        });
                    }
                    break;
                }
            }
            if step.frag_cnt > 0 && step.frag_tid > 0 {
                let avail_frags = self.inventory.count_by_template(step.frag_tid);
                if avail_frags < u64::from(step.frag_cnt) {
                    if cur_ev == old_ev {
                        return Err(PlayerError::InsufficientItemCount {
                            template_id: step.frag_tid,
                            available: avail_frags,
                            required: u64::from(step.frag_cnt),
                        });
                    }
                    break;
                }
            }

            self.consume_currency(CurrencyType::Copper, 0, now_ts)?;
            if step.pills_10010 > 0 {
                bag_deltas.merge(
                    self.remove_item_by_template_with_delta(10_010, step.pills_10010)?
                        .1,
                );
            }
            if step.extra_10031 > 0 {
                bag_deltas.merge(
                    self.remove_item_by_template_with_delta(10_031, step.extra_10031)?
                        .1,
                );
            }
            if step.frag_cnt > 0 && step.frag_tid > 0 {
                bag_deltas.merge(
                    self.remove_item_by_template_with_delta(step.frag_tid, step.frag_cnt)?
                        .1,
                );
            }
            for dup_hid in step_dups {
                self.heroes.remove(&dup_hid);
                del_hero_hids.push(dup_hid);
            }
            cur_ev = next_ev;
            pills_used = pills_used.saturating_add(step.pills_10010);
            if !one_key {
                break;
            }
        }

        if cur_ev == old_ev {
            return Err(PlayerError::InvalidParameter(
                "hero has reached maximum evolve_level".into(),
            ));
        }
        self.heroes.get_mut(&hid).expect("verified").evolve_level = cur_ev;
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(HeroEvolveVnsg2Outcome {
            hid,
            old_evolve_lv: old_ev,
            new_evolve_lv: cur_ev,
            del_hero_hids,
            pills_used,
            copper_spent: 0,
            bag_deltas,
        })
    }

    pub fn upgrade_hero(&mut self, hid: u64, copper_cost: u64, now_ts: u64) -> Result<u32> {
        if !self.heroes.contains_key(&hid) {
            return Err(PlayerError::HeroNotFound(hid));
        }
        if copper_cost > 0 {
            self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
        }
        let h = self.heroes.get_mut(&hid).expect("verified");
        h.upgrade_level = h.upgrade_level.saturating_add(1);
        let next = h.upgrade_level;
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(next)
    }

    pub fn upgrade_hero_quality(&mut self, hid: u64, now_ts: u64) -> Result<u32> {
        let cur_htid = self
            .heroes
            .get(&hid)
            .ok_or(PlayerError::HeroNotFound(hid))?
            .htid;
        self.consume_currency(CurrencyType::Copper, 50_000, now_ts)?;

        let h = self.heroes.get_mut(&hid).expect("verified");
        if h.is_protagonist() {
            if let Some(&next_htid) = gserver_data::PROTAGONISTS
                .iter()
                .find(|p| p.quality_htids.contains(&cur_htid))
                .and_then(|p| {
                    p.quality_htids
                        .iter()
                        .position(|&id| id == cur_htid)
                        .and_then(|pos| p.quality_htids.get(pos + 1))
                })
            {
                h.htid = next_htid;
                self.utid = next_htid;
            }
        } else if let Some(tpl) = gserver_data::hero_by_htid(cur_htid) {
            if cur_htid == tpl.htid && tpl.red_evolved_htid > 0 {
                h.htid = tpl.red_evolved_htid;
            } else if cur_htid == tpl.red_evolved_htid && tpl.gold_htid > 0 {
                h.gold_rank = h.gold_rank.max(1);
                h.htid = tpl.gold_htid;
            } else if cur_htid == tpl.gold_htid && tpl.dark_gold_htid > 0 {
                h.dark_gold_rank = h.dark_gold_rank.max(1);
                h.htid = tpl.dark_gold_htid;
            } else if cur_htid == tpl.dark_gold_htid && tpl.purple_gold_htid > 0 {
                h.purple_gold_rank = h.purple_gold_rank.max(1);
                h.htid = tpl.purple_gold_htid;
            } else if cur_htid == tpl.purple_gold_htid && tpl.color_gold_htid > 0 {
                h.color_gold_rank = h.color_gold_rank.max(1);
                h.htid = tpl.color_gold_htid;
            }
        }
        h.upgrade_level = h.upgrade_level.saturating_add(1);
        let new_htid = h.htid;
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(new_htid)
    }

    pub fn awake_hero(&mut self, hid: u64, now_ts: u64) -> Result<(u32, u32, BagDelta)> {
        if !self.heroes.contains_key(&hid) {
            return Err(PlayerError::HeroNotFound(hid));
        }
        let mut delta = BagDelta::new();
        if self.inventory.count_by_template(10_031) >= 5 {
            delta.merge(self.remove_item_by_template_with_delta(10_031, 5)?.1);
        } else if self.inventory.count_by_template(10_015) >= 5 {
            delta.merge(self.remove_item_by_template_with_delta(10_015, 5)?.1);
        } else {
            self.consume_currency(CurrencyType::AwakeArmCoin, 100, now_ts)?;
        }
        self.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;

        let h = self.heroes.get_mut(&hid).expect("verified");
        h.awake_level += 1;
        if h.awake_level >= 10 {
            h.awake_level = 0;
            h.awake_rank = h.awake_rank.saturating_add(1);
        } else if h.awake_rank == 0 {
            h.awake_rank = 1;
        }
        let res = (h.awake_rank, h.awake_level, delta);
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(res)
    }

    pub fn set_hero_lock(&mut self, hid: u64, locked: bool) -> Result<()> {
        self.heroes
            .get_mut(&hid)
            .ok_or(PlayerError::HeroNotFound(hid))?
            .is_lock = u8::from(locked);
        self.bump_revision();
        Ok(())
    }

    fn hero_star_stone_cost(pos: u32, star_level_idx: u32) -> u32 {
        let t = star_level_idx / 5;
        match pos {
            1 => 1 + t,
            2 => 2 + 2 * t,
            3 => 2 + 3 * t,
            4 => 3 + 3 * t,
            5 | 6 => 4 + 4 * t,
            7 => 5 + 5 * t,
            _ => 6 + 6 * t,
        }
    }

    pub fn upgrade_hero_star(
        &mut self,
        hid: u64,
        auto_steps: bool,
        _now_ts: u64,
    ) -> Result<(u32, u32, BagDelta)> {
        let h_ref = self
            .heroes
            .get(&hid)
            .ok_or(PlayerError::HeroNotFound(hid))?;
        let (mut cur_lv, mut cur_pos) = (h_ref.hero_star_level, h_ref.hero_star_pos);
        let mut remaining = self.inventory.count_by_template(15_005);
        let (mut total_needed, mut steps_done, mut first_need) = (0u32, 0u32, 0u32);

        for _ in 0..(if auto_steps { 10 } else { 1 }) {
            let (next_pos, cost_lv_idx, next_lv) = if cur_pos >= 8 {
                (1, cur_lv, cur_lv.saturating_add(1))
            } else if cur_pos == 0 && cur_lv == 0 {
                (1, 0, 1)
            } else {
                (
                    cur_pos.saturating_add(1),
                    cur_lv.saturating_sub(1),
                    cur_lv.max(1),
                )
            };
            let need = Self::hero_star_stone_cost(next_pos, cost_lv_idx);
            if steps_done == 0 {
                first_need = need;
            }
            if remaining < u64::from(need) {
                break;
            }
            remaining -= u64::from(need);
            total_needed = total_needed.saturating_add(need);
            (cur_pos, cur_lv, steps_done) = (next_pos, next_lv, steps_done + 1);
        }
        if steps_done == 0 {
            self.remove_item_by_template_with_delta(15_005, first_need.max(1))?;
        }
        let (_, delta) = self.remove_item_by_template_with_delta(15_005, total_needed)?;
        let h = self.heroes.get_mut(&hid).expect("verified");
        (h.hero_star_pos, h.hero_star_level) = (cur_pos, cur_lv.max(1));
        let out = (h.hero_star_level, h.hero_star_pos, delta);
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(out)
    }

    pub fn wash_hero(
        &mut self,
        hid: u64,
        times: u32,
        apply_replace: bool,
        use_gold: bool,
        now_ts: u64,
    ) -> Result<(JsonValue, BagDelta)> {
        if !self.heroes.contains_key(&hid) {
            return Err(PlayerError::HeroNotFound(hid));
        }
        let mut delta = BagDelta::new();
        if apply_replace {
            let h = self.heroes.get_mut(&hid).expect("verified");
            for (k, v) in std::mem::take(&mut h.va_last_wash) {
                h.va_use_wash.insert(k, v);
            }
            let wash = h.to_vnsg2_wash_info();
            self.recalculate_fight_force();
            self.bump_revision();
            return Ok((wash, delta));
        }

        let steps = times.clamp(1, 10);
        if use_gold {
            self.consume_currency(CurrencyType::Gold, u64::from(steps) * 10, now_ts)?;
        } else if self.inventory.count_by_template(10_017) >= u64::from(steps) {
            delta.merge(self.remove_item_by_template_with_delta(10_017, steps)?.1);
        } else {
            self.consume_currency(CurrencyType::Copper, u64::from(steps) * 5_000, now_ts)?;
        }

        let h = self.heroes.get_mut(&hid).expect("verified");
        h.wash_times = h.wash_times.saturating_add(steps);
        let b = i64::from(steps) * 15;
        h.va_last_wash = BTreeMap::from([
            ("1".into(), JsonValue::from(b * 5)),
            ("9".into(), JsonValue::from(b)),
            ("4".into(), JsonValue::from(b / 2 + 1)),
            ("5".into(), JsonValue::from(b / 2 + 1)),
        ]);
        let wash = h.to_vnsg2_wash_info();
        self.bump_revision();
        Ok((wash, delta))
    }

    /// Inlays a single `pill.db` (`pill_config` `1..=35`) slot `1..=#cost_item` on `hid`,
    /// deducting the authentic `item_pill` (`1200101..=1200405`) from bag when present.
    pub fn hero_pill_inlay(
        &mut self,
        hid: u64,
        req_pos: Option<u32>,
        _now_ts: u64,
    ) -> Result<(u32, u32, BagDelta)> {
        let (mut rank, mut level, mut cfg_id, _, mut cur_map) = {
            let h = self
                .heroes
                .get(&hid)
                .ok_or(PlayerError::HeroNotFound(hid))?;
            h.normalized_pill_view()
        };
        if rank >= 7 {
            return Err(PlayerError::InvalidParameter(
                "hero pill already at max rank 7".into(),
            ));
        }
        let mut costs = pill_config_cost_items(cfg_id);
        let pos = match req_pos {
            Some(p) => {
                if p == 0 || (p as usize) > costs.len() {
                    return Err(PlayerError::InvalidParameter(format!(
                        "invalid pill slot pos={p} for pill_config id={cfg_id} (slots=1..={})",
                        costs.len()
                    )));
                }
                p
            }
            None => {
                if let Some(free_pos) =
                    (1..=costs.len() as u32).find(|p| !cur_map.contains_key(&p.to_string()))
                {
                    free_pos
                } else {
                    // Legacy 1-arg `heroPill.addPill(hid)`: if all slots in current level are inlaid,
                    // auto-advance one level (`pill_number = [7, 5]`) and inlay slot 1 of the next config!
                    let (nr, nl) = normalize_pill_rank_and_level(rank, level + 1);
                    if nr >= 7 {
                        let h = self.heroes.get_mut(&hid).expect("verified");
                        h.hero_pill_rank = 7;
                        h.hero_pill_level = 0;
                        h.va_inlay.clear();
                        self.recalculate_fight_force();
                        self.bump_revision();
                        return Ok((35, 1, BagDelta::new()));
                    }
                    rank = nr;
                    level = nl;
                    cfg_id = pill_config_id_for_rank_level(rank, level);
                    costs = pill_config_cost_items(cfg_id);
                    cur_map.clear();
                    1
                }
            }
        };

        let (pill_tid, req_cnt) = costs[(pos - 1) as usize];
        let mut delta = BagDelta::new();
        if !cur_map.contains_key(&pos.to_string()) {
            let avail = self.inventory.count_by_template(pill_tid);
            if avail < u64::from(req_cnt) {
                return Err(PlayerError::InsufficientItemCount {
                    template_id: pill_tid,
                    available: avail,
                    required: u64::from(req_cnt),
                });
            }
            delta.merge(
                self.remove_item_by_template_with_delta(pill_tid, req_cnt)?
                    .1,
            );
        }
        cur_map.insert(pos.to_string(), JsonValue::from(pill_tid));
        if let Some(h) = self.heroes.get_mut(&hid) {
            h.hero_pill_rank = rank;
            h.hero_pill_level = level;
            h.va_inlay = cur_map;
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((cfg_id, pos, delta))
    }

    /// One-key inlays all remaining slots `1..=#cost_item` of the hero's current `pill_config` (`1..=35`).
    pub fn hero_pill_inlay_onekey(
        &mut self,
        hid: u64,
        _now_ts: u64,
    ) -> Result<(u32, Vec<u32>, BagDelta)> {
        let (rank, level, cfg_id, _, mut cur_map) = {
            let h = self
                .heroes
                .get(&hid)
                .ok_or(PlayerError::HeroNotFound(hid))?;
            h.normalized_pill_view()
        };
        if rank >= 7 {
            return Ok((35, Vec::new(), BagDelta::new()));
        }
        let costs = pill_config_cost_items(cfg_id);
        let mut inlaid_now = Vec::new();
        let mut delta = BagDelta::new();
        for (idx, &(pill_tid, req_cnt)) in costs.iter().enumerate() {
            let pos = (idx + 1) as u32;
            let k = pos.to_string();
            if cur_map.contains_key(&k) {
                continue;
            }
            if self.inventory.count_by_template(pill_tid) < u64::from(req_cnt) {
                continue;
            }
            delta.merge(
                self.remove_item_by_template_with_delta(pill_tid, req_cnt)?
                    .1,
            );
            cur_map.insert(k, JsonValue::from(pill_tid));
            inlaid_now.push(pos);
        }
        if inlaid_now.is_empty() {
            let (first_tid, first_req) = costs.first().copied().unwrap_or((1_200_101, 1));
            return Err(PlayerError::InsufficientItemCount {
                template_id: first_tid,
                available: self.inventory.count_by_template(first_tid),
                required: u64::from(first_req),
            });
        }
        if let Some(h) = self.heroes.get_mut(&hid) {
            h.hero_pill_rank = rank;
            h.hero_pill_level = level;
            h.va_inlay = cur_map;
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((cfg_id, inlaid_now, delta))
    }

    /// Promotes hero pill level (`pill_number = [7, 5]`: 5 levels `0..=4` per rank `0..=6`, max `(7, 0)` -> `pill_config` 35),
    /// clearing `va_inlay` and deducting `level_cost` (`10029`) when available.
    pub fn hero_pill_promote(
        &mut self,
        hid: u64,
        _now_ts: u64,
    ) -> Result<(u32, u32, u32, BagDelta)> {
        let (rank, level, cfg_id, _, _) = {
            let h = self
                .heroes
                .get(&hid)
                .ok_or(PlayerError::HeroNotFound(hid))?;
            h.normalized_pill_view()
        };
        if rank >= 7 {
            return Ok((7, 0, 35, BagDelta::new()));
        }
        let mut delta = BagDelta::new();
        let stone_cost = pill_config_level_stone_cost(cfg_id);
        if stone_cost > 0 && self.inventory.count_by_template(10_029) >= u64::from(stone_cost) {
            delta.merge(
                self.remove_item_by_template_with_delta(10_029, stone_cost)?
                    .1,
            );
        }
        let (next_rank, next_level) = normalize_pill_rank_and_level(rank, level + 1);
        let next_cfg_id = pill_config_id_for_rank_level(next_rank, next_level);
        if let Some(h) = self.heroes.get_mut(&hid) {
            h.hero_pill_rank = next_rank;
            h.hero_pill_level = next_level;
            h.va_inlay.clear();
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((next_rank, next_level, next_cfg_id, delta))
    }

    /// Composes `item_pill` (`1200101..=1200405`) using `compose_count = 2` (`before_id -> target_id`).
    pub fn hero_pill_compose(
        &mut self,
        pill_tid: u32,
        one_key: bool,
        now_ts: u64,
    ) -> Result<BagDelta> {
        if !is_authentic_item_pill_tid(pill_tid) {
            return Ok(BagDelta::new());
        }
        let grade = pill_tid % 100;
        let (src_tid, dst_tid) = if grade >= 2 {
            (pill_tid - 1, pill_tid)
        } else {
            (pill_tid, pill_tid + 1)
        };
        let avail = self.inventory.count_by_template(src_tid);
        if avail < 2 {
            return Ok(BagDelta::new());
        }
        let crafts = if one_key {
            u32::try_from(avail / 2).unwrap_or(1).max(1)
        } else {
            1
        };
        let mut delta = self
            .remove_item_by_template_with_delta(src_tid, crafts * 2)?
            .1;
        delta.merge(self.add_item_with_delta(dst_tid, crafts, now_ts)?.1);
        self.bump_revision();
        Ok(delta)
    }
}
