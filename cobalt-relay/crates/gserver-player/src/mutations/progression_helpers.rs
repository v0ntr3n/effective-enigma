#![forbid(unsafe_code)]
//! Shared DB-driven progression cost validation & consumption helpers for
//! `gserver-player` mutations and `gserver-events` RPC handlers.

use gserver_data::progression_costs::{progression_costs_db, ProgressionStep};

use crate::bag::{classify_template_id, BagDelta, ItemClass};
use crate::error::{PlayerError, Result};
use crate::models::{CurrencyType, PlayerProfile};

/// Universal Awake Stone template ID (`305001`) usable as substitute for duplicate awake jewels.
pub const UNIVERSAL_AWAKE_TID: u32 = 305_001;

/// Returns `true` when `tid` is an equippable / non-consumable item class whose duplicate
/// copies must be matched as virgin unequipped items (never consuming `exclude_item_id`).
#[must_use]
pub fn is_equipment_dup_tid(tid: u32) -> bool {
    matches!(
        classify_template_id(tid).ok().map(|(c, _)| c),
        Some(
            ItemClass::Arm
                | ItemClass::Treasure
                | ItemClass::Awake
                | ItemClass::Pet
                | ItemClass::GodArm
                | ItemClass::GodAnimal
                | ItemClass::TopAnimal
                | ItemClass::Spirit
                | ItemClass::Brochure
                | ItemClass::YanWu
                | ItemClass::SoulStone
                | ItemClass::SoulJade
                | ItemClass::SoulSkill
        )
    )
}

impl PlayerProfile {
    /// Resolve how many copies of `tid` are available for a progression step.
    #[must_use]
    pub fn available_progression_material(&self, tid: u32, exclude_item_id: Option<u64>) -> u64 {
        if let Some(skip_id) = exclude_item_id {
            if is_equipment_dup_tid(tid) {
                return u64::from(self.count_unequipped_dups(skip_id, tid));
            }
        }
        self.inventory.count_by_template(tid)
    }

    /// Pre-validate all currencies & items in `step` without mutating state.
    pub fn can_afford_progression_step(
        &self,
        step: &ProgressionStep,
        exclude_item_id: Option<u64>,
        univ_awake_ratio: u32,
    ) -> Result<()> {
        if step.copper > 0 {
            let avail = self.currency(CurrencyType::Copper);
            if avail < step.copper {
                return Err(PlayerError::InsufficientCurrency {
                    currency: CurrencyType::Copper.vnsg2_key(),
                    available: avail,
                    required: step.copper,
                });
            }
        }
        if step.gold > 0 {
            let avail = self.currency(CurrencyType::Gold);
            if avail < step.gold {
                return Err(PlayerError::InsufficientCurrency {
                    currency: CurrencyType::Gold.vnsg2_key(),
                    available: avail,
                    required: step.gold,
                });
            }
        }
        let mut univ_reserved = 0u32;
        for &(tid, qty) in &step.items {
            if tid == 0 || qty == 0 {
                continue;
            }
            let avail = self.available_progression_material(tid, exclude_item_id);
            if avail >= u64::from(qty) {
                continue;
            }
            // Universal Awake Stone (`305001`) fallback for Awake/Jewel duplicates
            if univ_awake_ratio > 0
                && tid != UNIVERSAL_AWAKE_TID
                && matches!(
                    classify_template_id(tid).ok().map(|(c, _)| c),
                    Some(ItemClass::Awake)
                )
            {
                let missing = qty.saturating_sub(avail as u32);
                let need_univ = missing.saturating_mul(univ_awake_ratio);
                let total_univ = self
                    .available_progression_material(UNIVERSAL_AWAKE_TID, exclude_item_id)
                    as u32;
                if total_univ.saturating_sub(univ_reserved) >= need_univ {
                    univ_reserved = univ_reserved.saturating_add(need_univ);
                    continue;
                }
            }
            return Err(PlayerError::InsufficientItemCount {
                template_id: tid,
                available: avail,
                required: u64::from(qty),
            });
        }
        Ok(())
    }

    /// Atomically validate and consume all currencies & items in `step`, returning merged `BagDelta`.
    pub fn consume_progression_step(
        &mut self,
        step: &ProgressionStep,
        exclude_item_id: Option<u64>,
        univ_awake_ratio: u32,
        now_ts: u64,
    ) -> Result<BagDelta> {
        self.can_afford_progression_step(step, exclude_item_id, univ_awake_ratio)?;
        if step.copper > 0 {
            self.consume_currency(CurrencyType::Copper, step.copper, now_ts)?;
        }
        if step.gold > 0 {
            self.consume_currency(CurrencyType::Gold, step.gold, now_ts)?;
        }
        let mut delta = BagDelta::new();
        for &(tid, qty) in &step.items {
            if tid == 0 || qty == 0 {
                continue;
            }
            if let Some(skip_id) = exclude_item_id {
                if is_equipment_dup_tid(tid) {
                    let avail = self.count_unequipped_dups(skip_id, tid);
                    let use_direct = qty.min(avail);
                    if use_direct > 0 {
                        delta.merge(self.consume_unequipped_dups(skip_id, tid, use_direct)?);
                    }
                    let missing = qty.saturating_sub(use_direct);
                    if missing > 0 && univ_awake_ratio > 0 && tid != UNIVERSAL_AWAKE_TID {
                        let need_univ = missing.saturating_mul(univ_awake_ratio);
                        delta.merge(self.consume_unequipped_dups(
                            skip_id,
                            UNIVERSAL_AWAKE_TID,
                            need_univ,
                        )?);
                    }
                    continue;
                }
            }
            delta.merge(self.remove_item_by_template_with_delta(tid, qty)?.1);
        }
        Ok(delta)
    }

    /// Find candidate unlocked, undeployed duplicate hero IDs matching `dups: [(htid, qty)]`.
    pub fn find_dup_heroes_for_step(
        &self,
        exclude_hid: u64,
        dups: &[(u32, u32)],
    ) -> Result<Vec<u64>> {
        let is_tm = self.is_tm_profile();
        let db = progression_costs_db();
        let mut chosen = Vec::new();
        for &(need_htid, qty) in dups {
            if need_htid == 0 || qty == 0 {
                continue;
            }
            let base_need = db.hero_base_htid(is_tm, need_htid);
            let mut cands: Vec<(u32, u32, u32, u32, u64)> = self
                .heroes
                .iter()
                .filter(|(&cid, c)| {
                    cid != exclude_hid
                        && !chosen.contains(&cid)
                        && !c.is_protagonist()
                        && c.is_lock == 0
                        && !self.formation.is_hero_deployed(cid)
                        && (c.htid == need_htid
                            || c.htid == base_need
                            || db.hero_base_htid(is_tm, c.htid) == base_need)
                })
                .map(|(&cid, c)| (c.level, c.evolve_level, c.upgrade_level, c.awake_rank, cid))
                .collect();
            cands.sort_unstable();
            if cands.len() < qty as usize {
                return Err(PlayerError::InvalidParameter(format!(
                    "insufficient_duplicate_hero: need {qty} of htid={need_htid}, have {}",
                    cands.len()
                )));
            }
            chosen.extend(
                cands
                    .into_iter()
                    .take(qty as usize)
                    .map(|(_, _, _, _, cid)| cid),
            );
        }
        Ok(chosen)
    }

    /// Authentic DB-driven `hero.upgrade` / `evolve.surmount` (`hero_upgrade.db` + `hero.db`).
    /// Deducts real `upgrade_item_cost`, `upgrade_new_item_id`, and `upgrade_hero_cost` duplicates,
    /// returns `(new_upgrade_level, new_htid, del_hero_hids, bag_deltas)`.
    pub fn upgrade_hero_db(
        &mut self,
        hid: u64,
        now_ts: u64,
    ) -> Result<(u32, u32, Vec<u64>, BagDelta)> {
        let (cur_lv, cur_htid, is_protag) = {
            let h = self
                .heroes
                .get(&hid)
                .ok_or(PlayerError::HeroNotFound(hid))?;
            (h.upgrade_level, h.htid, h.is_protagonist())
        };
        let is_tm = self.is_tm_profile();
        let db = progression_costs_db();
        let base_htid = db.hero_base_htid(is_tm, cur_htid);
        let sched = db
            .schedule(is_tm, "hero_upgrade", cur_htid)
            .or_else(|| db.schedule(is_tm, "hero_upgrade", base_htid));

        let (max_lv, next_red_htid, step_cost) = if let Some((meta, steps)) = sched {
            if cur_lv >= meta.max_step {
                return Err(PlayerError::InvalidParameter(
                    "hero_max_upgrade_level".into(),
                ));
            }
            let step = steps.get(cur_lv as usize).cloned().unwrap_or_default();
            let red_target =
                (meta.next_tid > 0 && meta.next_tid != cur_htid).then_some(meta.next_tid);
            (meta.max_step, red_target, step)
        } else {
            let red_target = if !is_protag {
                gserver_data::hero_by_htid(cur_htid)
                    .filter(|tpl| {
                        cur_htid == tpl.htid && tpl.init_quality < 6 && tpl.red_evolved_htid > 0
                    })
                    .map(|tpl| tpl.red_evolved_htid)
            } else {
                None
            };
            let max_lv = if red_target.is_some() { 5u32 } else { 10u32 };
            if cur_lv >= max_lv {
                return Err(PlayerError::InvalidParameter(
                    "hero_max_upgrade_level".into(),
                ));
            }
            (max_lv, red_target, ProgressionStep::default())
        };

        let del_hids = self.find_dup_heroes_for_step(hid, &step_cost.extra)?;
        let bag_deltas = self.consume_progression_step(&step_cost, None, 0, now_ts)?;
        for &dhid in &del_hids {
            self.heroes.remove(&dhid);
        }

        let h = self.heroes.get_mut(&hid).expect("verified");
        let next = cur_lv.saturating_add(1);
        if let Some(new_htid) = next_red_htid.filter(|_| next >= max_lv) {
            h.htid = new_htid;
            h.upgrade_level = 0;
        } else {
            h.upgrade_level = next;
        }
        let (out_lv, out_htid) = (h.upgrade_level, h.htid);
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((out_lv, out_htid, del_hids, bag_deltas))
    }

    /// Authentic DB-driven `hero.awake` (`hero.db::awake_item_cost` + `awake_new_item_id` +
    /// `awake_hero_cost`, rollover at 5 levels per rank, max rank 6 per `current_config.db`).
    pub fn awake_hero_db(
        &mut self,
        hid: u64,
        now_ts: u64,
    ) -> Result<(u32, u32, Vec<u64>, BagDelta)> {
        const MAX_AWAKE_RANK: u32 = 6;
        const LEVELS_PER_RANK: u32 = 5;

        let (cur_rank, cur_lv, cur_htid) = {
            let h = self
                .heroes
                .get(&hid)
                .ok_or(PlayerError::HeroNotFound(hid))?;
            (h.awake_rank, h.awake_level, h.htid)
        };
        if cur_rank >= MAX_AWAKE_RANK {
            return Err(PlayerError::InvalidParameter("hero_awake_max".into()));
        }
        let step_idx = cur_rank
            .saturating_mul(LEVELS_PER_RANK)
            .saturating_add(cur_lv);
        let is_tm = self.is_tm_profile();
        let db = progression_costs_db();
        let base_htid = db.hero_base_htid(is_tm, cur_htid);
        let step_cost = db
            .step(is_tm, "hero_awake", cur_htid, step_idx)
            .or_else(|| db.step(is_tm, "hero_awake", base_htid, step_idx))
            .map(|(_, s)| s.clone())
            .unwrap_or_else(|| ProgressionStep {
                items: vec![(10_031, 60u32.saturating_add(cur_lv.saturating_mul(30)))],
                copper: 0,
                gold: 0,
                extra: Vec::new(),
            });

        let del_hids = self.find_dup_heroes_for_step(hid, &step_cost.extra)?;
        let bag_deltas = self.consume_progression_step(&step_cost, None, 0, now_ts)?;
        for &dhid in &del_hids {
            self.heroes.remove(&dhid);
        }

        let h = self.heroes.get_mut(&hid).expect("verified");
        h.awake_level = h.awake_level.saturating_add(1);
        if h.awake_level >= LEVELS_PER_RANK {
            h.awake_level = 0;
            h.awake_rank = h.awake_rank.saturating_add(1).min(MAX_AWAKE_RANK);
        }
        let res = (h.awake_rank, h.awake_level, del_hids, bag_deltas);
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(res)
    }
}
