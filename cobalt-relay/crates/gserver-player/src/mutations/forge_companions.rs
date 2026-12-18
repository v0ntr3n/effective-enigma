//! Companion & awake equipment upgrade mutations (`Pet`, `GodAnimal`, `Spirit`, `Awake`)
//! enforcing strict authentic DB material & Copper validation before mutating item state.

use crate::bag::{BagDelta, ItemClass};
use crate::error::{PlayerError, Result};
use crate::json::JsonValue;
use crate::models::{CurrencyType, PlayerProfile};

use super::forge_furnace::AwakeUpgradeOutcome;
use super::{va_u32, va_u64};

impl PlayerProfile {
    pub fn reinforce_pet_vnsg2(
        &mut self,
        item_id: u64,
        mat_pairs: &[(u64, u32)],
        num: u32,
        now_ts: u64,
    ) -> Result<(u32, u64, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::Pet, "reinforce_pet_vnsg2")?;
        let cur_lv = va_u32(&snap, "reinforce_level", 1);
        if cur_lv >= 200 {
            return Err(PlayerError::InvalidParameter("pet_max_level".into()));
        }
        let mut bag_deltas = BagDelta::new();
        let mut added_exp = 0u64;
        if !mat_pairs.is_empty() {
            let mut gids = Vec::new();
            for &(mid, cnt) in mat_pairs {
                if cnt == 0 {
                    continue;
                }
                let gid = self.resolve_bag_gid_by_id_or_gid(mid)?;
                let mat = self
                    .inventory
                    .get_by_gid(gid)
                    .ok_or_else(|| PlayerError::ItemNotFound(mid.to_string()))?;
                if mat.item_num < cnt {
                    return Err(PlayerError::InsufficientItemCount {
                        template_id: mat.item_template_id,
                        available: u64::from(mat.item_num),
                        required: u64::from(cnt),
                    });
                }
                let unit_exp: u64 = match mat.item_template_id {
                    10_019 => 50,
                    10_020 => 100,
                    _ => 50,
                };
                gids.push((gid, cnt, unit_exp));
            }
            if gids.is_empty() {
                return Err(PlayerError::InvalidParameter("no_feed_materials".into()));
            }
            let total_cnt: u64 = gids.iter().map(|&(_, c, _)| u64::from(c)).sum();
            self.consume_currency(
                CurrencyType::Copper,
                1_000u64
                    .saturating_mul(u64::from(cur_lv))
                    .saturating_mul(total_cnt),
                now_ts,
            )?;
            let mut exp_sum = 0u64;
            for (gid, cnt, unit_exp) in gids {
                bag_deltas.merge(self.remove_item_by_gid_with_delta(gid, cnt)?.1);
                exp_sum = exp_sum.saturating_add(unit_exp.saturating_mul(u64::from(cnt)));
            }
            added_exp = exp_sum;
        }
        let pet_curve_id: u32 = match gserver_data::AuthenticGameDb::global()
            .equips
            .get(&snap.item_template_id)
            .map_or(5, |r| r.quality)
        {
            0..=2 => 502,
            3 => 503,
            4 => 504,
            5 => 505,
            6 => 506,
            _ => 507,
        };
        let pet_curve = gserver_data::authentic_exp_curve(pet_curve_id);
        let max_lv = pet_curve.map_or(200u32, |c| c.max_level());
        let target_lv_opt = if mat_pairs.is_empty() {
            let steps = num.clamp(1, 50);
            let feed_tid = [10_019u32, 10_023, 10_024, 10_025]
                .into_iter()
                .find(|&t| self.inventory.count_by_template(t) > 0);
            self.consume_currency(
                CurrencyType::Copper,
                1_000u64
                    .saturating_mul(u64::from(cur_lv))
                    .saturating_mul(u64::from(steps)),
                now_ts,
            )?;
            if let Some(ft) = feed_tid {
                let take = (self.inventory.count_by_template(ft) as u32).min(steps);
                if take > 0 {
                    bag_deltas.merge(self.remove_item_by_template_with_delta(ft, take)?.1);
                }
            }
            let next_lv = cur_lv.saturating_add(steps).min(max_lv);
            added_exp = 0;
            Some(next_lv)
        } else {
            None
        };
        let (lv, exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let cur_l = va_u32(it, "reinforce_level", 1).max(1);
            let floor_exp = pet_curve.map_or(0u64, |c| c.total_exp_for_level(cur_l));
            let cur_e = va_u64(it, "reinforce_exp", 0)
                .max(va_u64(it, "exp", 0))
                .max(floor_exp);
            let (next_lv, next_exp) = if let Some(tl) = target_lv_opt {
                let target_e = pet_curve
                    .map_or(cur_e.saturating_add(100), |c| c.total_exp_for_level(tl))
                    .max(cur_e);
                (tl, target_e)
            } else {
                let ne = cur_e.saturating_add(added_exp);
                let nl = pet_curve
                    .map_or(cur_l, |c| c.level_from_total_exp(ne, cur_l))
                    .min(max_lv);
                (nl, ne)
            };
            it.va_item_text
                .insert("exp".into(), JsonValue::from(next_exp));
            it.va_item_text
                .insert("reinforce_exp".into(), JsonValue::from(next_exp));
            it.va_item_text
                .insert("reinforce_level".into(), JsonValue::from(next_lv));
            (next_lv, next_exp)
        })?;
        Ok((lv, exp, bag_deltas))
    }

    pub fn upgrade_pet_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::Pet, "upgrade_pet_vnsg2")?;
        let cur_prog = va_u32(&snap, "progress_level", 1).max(1);
        let db = gserver_data::progression_costs::progression_costs_db();
        let (max_prog, step_cost) = if let Some((meta, step)) = db.step(
            false,
            "pet_upgrade",
            snap.item_template_id,
            cur_prog.saturating_sub(1),
        ) {
            (meta.max_step.saturating_add(1), step.clone())
        } else if cur_prog >= 7 {
            return Err(PlayerError::InvalidParameter("pet_progress_max".into()));
        } else {
            let mut items = vec![(10_020, cur_prog.min(8).saturating_mul(400))];
            if cur_prog >= 2 {
                let base_tid = gserver_data::equip_progression::base_progress_material_tid(
                    snap.item_template_id,
                );
                items.push((base_tid, cur_prog.saturating_sub(1)));
            }
            (
                7,
                gserver_data::progression_costs::ProgressionStep {
                    items,
                    copper: 200_000u64.saturating_mul(u64::from(cur_prog)),
                    gold: 0,
                    extra: Vec::new(),
                },
            )
        };
        if cur_prog >= max_prog {
            return Err(PlayerError::InvalidParameter("pet_progress_max".into()));
        }
        let mut bag_deltas = self.consume_progression_step(&step_cost, Some(item_id), 0, now_ts)?;
        let next_prog = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let next = cur_prog.saturating_add(1).min(max_prog);
            it.va_item_text
                .insert("progress_level".into(), JsonValue::from(next));
            next
        })?;
        Ok((next_prog, bag_deltas))
    }

    pub fn break_pet_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::Pet, "break_pet_vnsg2")?;
        let cur_break = va_u32(&snap, "break_level", 0);
        let db = gserver_data::progression_costs::progression_costs_db();
        let after_id = gserver_data::equip_progression::next_evolution_tid(
            snap.item_template_id,
            gserver_data::equip_progression::EquipTransition::PetBreak,
        );
        let (max_break, step_cost) = if let Some((meta, step)) =
            db.step(false, "pet_break", snap.item_template_id, cur_break)
        {
            (meta.max_step, step.clone())
        } else {
            let fallback_max =
                gserver_data::equip_progression::pet_break_cap(snap.item_template_id).unwrap_or(5);
            if cur_break >= fallback_max && after_id.is_none() {
                return Err(PlayerError::InvalidParameter("pet_break_max".into()));
            }
            (
                fallback_max,
                gserver_data::progression_costs::ProgressionStep {
                    items: vec![(10_037, cur_break.saturating_add(1).saturating_mul(400))],
                    copper: 0,
                    gold: 0,
                    extra: Vec::new(),
                },
            )
        };
        if cur_break >= max_break && after_id.is_none() {
            return Err(PlayerError::InvalidParameter("pet_break_max".into()));
        }
        let mut bag_deltas = self.consume_progression_step(&step_cost, Some(item_id), 0, now_ts)?;
        let next = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let next_break = cur_break.saturating_add(1);
            if next_break >= max_break {
                if let Some(new_tid) = after_id {
                    it.item_template_id = new_tid;
                    it.va_item_text
                        .insert("break_level".into(), JsonValue::from(0u32));
                    return 0;
                }
            }
            it.va_item_text
                .insert("break_level".into(), JsonValue::from(next_break));
            next_break
        })?;
        Ok((next, bag_deltas))
    }

    pub fn reinforce_god_animal_vnsg2(
        &mut self,
        item_id: u64,
        mat_pairs: &[(u64, u32)],
        num: u32,
        now_ts: u64,
    ) -> Result<(u32, u64, BagDelta)> {
        let snap =
            self.require_item_class(item_id, ItemClass::GodAnimal, "reinforce_god_animal_vnsg2")?;
        if va_u32(&snap, "reinforce_level", 1) >= 200 {
            return Err(PlayerError::InvalidParameter("god_animal_max_level".into()));
        }
        let mut bag_deltas = BagDelta::new();
        let added_exp: u64;
        if !mat_pairs.is_empty() {
            let mut gids = Vec::new();
            for &(mid, cnt) in mat_pairs {
                if cnt == 0 {
                    continue;
                }
                let gid = self.resolve_bag_gid_by_id_or_gid(mid)?;
                let mat = self
                    .inventory
                    .get_by_gid(gid)
                    .ok_or_else(|| PlayerError::ItemNotFound(mid.to_string()))?;
                if mat.item_num < cnt {
                    return Err(PlayerError::InsufficientItemCount {
                        template_id: mat.item_template_id,
                        available: u64::from(mat.item_num),
                        required: u64::from(cnt),
                    });
                }
                let unit_exp: u64 = match mat.item_template_id {
                    18_006 => 10,
                    18_007 => 50,
                    18_008 => 200,
                    _ => 50,
                };
                gids.push((gid, cnt, unit_exp));
            }
            if gids.is_empty() {
                return Err(PlayerError::InvalidParameter("no_feed_materials".into()));
            }
            let total_cnt: u64 = gids.iter().map(|&(_, c, _)| u64::from(c)).sum();
            self.consume_currency(
                CurrencyType::Copper,
                1_000u64.saturating_mul(total_cnt),
                now_ts,
            )?;
            let mut exp_sum = 0u64;
            for (gid, cnt, unit_exp) in gids {
                bag_deltas.merge(self.remove_item_by_gid_with_delta(gid, cnt)?.1);
                exp_sum = exp_sum.saturating_add(unit_exp.saturating_mul(u64::from(cnt)));
            }
            added_exp = exp_sum;
        } else {
            let steps = num.clamp(1, 50);
            let feed_tid = [18_006u32, 18_007, 18_008]
                .into_iter()
                .find(|&t| self.inventory.count_by_template(t) > 0);
            self.consume_currency(
                CurrencyType::Copper,
                1_000u64.saturating_mul(u64::from(steps)),
                now_ts,
            )?;
            if let Some(ft) = feed_tid {
                let take = (self.inventory.count_by_template(ft) as u32).min(steps);
                if take > 0 {
                    bag_deltas.merge(self.remove_item_by_template_with_delta(ft, take)?.1);
                }
            }
            added_exp = 0;
        }
        let ga_curve_id: u32 = match gserver_data::AuthenticGameDb::global()
            .equips
            .get(&snap.item_template_id)
            .map_or(6, |r| r.quality)
        {
            0..=3 => 701,
            4 => 702,
            5 => 703,
            _ => 704,
        };
        let ga_curve = gserver_data::authentic_exp_curve(ga_curve_id);
        let max_lv = ga_curve.map_or(120u32, |c| c.max_level());
        let (lv, exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let cur_l = va_u32(it, "reinforce_level", 1).max(1);
            let floor_e = ga_curve.map_or(0u64, |c| c.total_exp_for_level(cur_l));
            let cur_e = va_u64(it, "reinforce_exp", 0)
                .max(va_u64(it, "exp", 0))
                .max(floor_e);
            let (next_lv, next_exp) = if mat_pairs.is_empty() {
                let nl = cur_l.saturating_add(num.clamp(1, 50)).min(max_lv);
                let ne = ga_curve
                    .map_or(cur_e.saturating_add(100), |c| c.total_exp_for_level(nl))
                    .max(cur_e);
                (nl, ne)
            } else {
                let ne = cur_e.saturating_add(added_exp);
                let nl = ga_curve
                    .map_or(cur_l, |c| c.level_from_total_exp(ne, cur_l))
                    .min(max_lv);
                (nl, ne)
            };
            it.va_item_text
                .insert("exp".into(), JsonValue::from(next_exp));
            it.va_item_text
                .insert("reinforce_exp".into(), JsonValue::from(next_exp));
            it.va_item_text
                .insert("reinforce_level".into(), JsonValue::from(next_lv));
            (next_lv, next_exp)
        })?;
        Ok((lv, exp, bag_deltas))
    }

    pub fn upgrade_god_animal_vnsg2(
        &mut self,
        item_id: u64,
        mat_pairs: &[(u64, u32)],
        num: u32,
        now_ts: u64,
    ) -> Result<(u32, u64, BagDelta)> {
        let snap =
            self.require_item_class(item_id, ItemClass::GodAnimal, "upgrade_god_animal_vnsg2")?;
        if va_u32(&snap, "progress_level", 0) >= 25 {
            return Err(PlayerError::InvalidParameter(
                "god_animal_progress_max".into(),
            ));
        }
        let mut bag_deltas = BagDelta::new();
        let added_exp: u64;
        if !mat_pairs.is_empty() {
            let mut gids_to_consume: Vec<(u32, u32, u64)> = Vec::new();
            for &(mid, cnt) in mat_pairs {
                if cnt == 0 {
                    continue;
                }
                let gid = self.resolve_bag_gid_by_id_or_gid(mid)?;
                let mat = self
                    .inventory
                    .get_by_gid(gid)
                    .ok_or_else(|| PlayerError::ItemNotFound(mid.to_string()))?;
                if mat.item_num < cnt {
                    return Err(PlayerError::InsufficientItemCount {
                        template_id: mat.item_template_id,
                        available: u64::from(mat.item_num),
                        required: u64::from(cnt),
                    });
                }
                let unit_exp: u64 = match mat.item_template_id {
                    18_006 => 100,
                    18_007 => 500,
                    18_008 => 2_000,
                    _ => 500,
                };
                gids_to_consume.push((gid, cnt, unit_exp));
            }
            if gids_to_consume.is_empty() {
                return Err(PlayerError::InvalidParameter("no_upgrade_materials".into()));
            }
            let mut sum = 0u64;
            for (gid, cnt, unit_exp) in gids_to_consume {
                bag_deltas.merge(self.remove_item_by_gid_with_delta(gid, cnt)?.1);
                sum = sum.saturating_add(unit_exp.saturating_mul(u64::from(cnt)));
            }
            added_exp = sum;
        } else {
            let steps = num.clamp(1, 25);
            let feed_tid = [18_006u32, 18_007, 18_008]
                .into_iter()
                .find(|&t| self.inventory.count_by_template(t) > 0);
            self.consume_currency(
                CurrencyType::Copper,
                2_000u64.saturating_mul(u64::from(steps)),
                now_ts,
            )?;
            if let Some(ft) = feed_tid {
                let take = (self.inventory.count_by_template(ft) as u32).min(steps);
                if take > 0 {
                    bag_deltas.merge(self.remove_item_by_template_with_delta(ft, take)?.1);
                }
            }
            added_exp = 0;
        }
        let prog_curve_id: u32 = match gserver_data::AuthenticGameDb::global()
            .equips
            .get(&snap.item_template_id)
            .map_or(6, |r| r.quality)
        {
            0..=3 => 705,
            4 => 706,
            5 => 707,
            _ => 708,
        };
        let prog_curve = gserver_data::authentic_exp_curve(prog_curve_id);
        let (new_lv, new_exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let cur_l = va_u32(it, "progress_level", 0);
            let floor_e = prog_curve.map_or(0u64, |c| c.total_exp_for_level(cur_l));
            let cur_e = va_u64(it, "progress_exp", 0).max(floor_e);
            let (next_lv, next_exp) = if mat_pairs.is_empty() {
                let nl = cur_l.saturating_add(1).min(25);
                let ne = prog_curve
                    .map_or(cur_e.saturating_add(100), |c| c.total_exp_for_level(nl))
                    .max(cur_e);
                (nl, ne)
            } else {
                let ne = cur_e.saturating_add(added_exp);
                let nl = prog_curve
                    .map_or(cur_l.saturating_add(1), |c| {
                        c.level_from_total_exp(ne, cur_l)
                    })
                    .min(25);
                (nl, ne)
            };
            it.va_item_text
                .insert("progress_exp".into(), JsonValue::from(next_exp));
            it.va_item_text
                .insert("progress_level".into(), JsonValue::from(next_lv));
            (next_lv, next_exp)
        })?;
        Ok((new_lv, new_exp, bag_deltas))
    }

    pub fn upgrade_star_god_animal_vnsg2(
        &mut self,
        item_id: u64,
        now_ts: u64,
    ) -> Result<(u32, BagDelta)> {
        let snap = self.require_item_class(
            item_id,
            ItemClass::GodAnimal,
            "upgrade_star_god_animal_vnsg2",
        )?;
        let cur_star = va_u32(&snap, "star_level", 0);
        let db = gserver_data::progression_costs::progression_costs_db();
        let (max_star, step_cost) = if let Some((meta, step)) =
            db.step(false, "godanimal_star", snap.item_template_id, cur_star)
        {
            (meta.max_step, step.clone())
        } else if cur_star >= 7 {
            return Err(PlayerError::InvalidParameter("god_animal_star_max".into()));
        } else {
            (
                7,
                gserver_data::progression_costs::ProgressionStep {
                    items: vec![(18_005, cur_star.saturating_add(1).saturating_mul(400))],
                    copper: 1_000_000u64.saturating_mul(u64::from(cur_star + 1)),
                    gold: 0,
                    extra: Vec::new(),
                },
            )
        };
        if cur_star >= max_star {
            return Err(PlayerError::InvalidParameter("god_animal_star_max".into()));
        }
        let mut bag_deltas = self.consume_progression_step(&step_cost, Some(item_id), 0, now_ts)?;
        let next = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let n = cur_star.saturating_add(1).min(max_star);
            it.va_item_text
                .insert("star_level".into(), JsonValue::from(n));
            n
        })?;
        Ok((next, bag_deltas))
    }

    pub fn upgrade_spirit_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::Spirit, "upgrade_spirit_vnsg2")?;
        let cur_p = va_u32(&snap, "progress_level", 0);
        if cur_p >= 10 {
            return Err(PlayerError::InvalidParameter("spirit_progress_max".into()));
        }
        // Authentic item.db::item_spirit tables (all 95 refinable spirits 204xxx..208xxx)
        const NEED_LV: [u32; 10] = [10, 10, 15, 20, 25, 30, 35, 40, 45, 50];
        const NEED_19005: [u32; 10] = [1, 2, 4, 6, 8, 10, 12, 15, 18, 20];
        const NEED_DUP: [u32; 10] = [0, 0, 1, 1, 2, 2, 3, 3, 4, 4];
        let idx = cur_p as usize;
        let cur_lv = va_u32(&snap, "reinforce_level", 1);
        if cur_lv < NEED_LV[idx] {
            return Err(PlayerError::InvalidParameter("spirit_level_too_low".into()));
        }
        let need_19005 = NEED_19005[idx];
        let avail_19005 = self.inventory.count_by_template(19_005);
        if avail_19005 < u64::from(need_19005) {
            return Err(PlayerError::InsufficientItemCount {
                template_id: 19_005,
                available: avail_19005,
                required: u64::from(need_19005),
            });
        }
        let need_dup = NEED_DUP[idx];
        let dup_tid = self.resolve_dup_tid(item_id, snap.item_template_id, need_dup);
        if need_dup > 0 && self.count_unequipped_dups(item_id, dup_tid) < need_dup {
            return Err(PlayerError::InsufficientItemCount {
                template_id: dup_tid,
                available: u64::from(self.count_unequipped_dups(item_id, dup_tid)),
                required: u64::from(need_dup),
            });
        }
        let copper_cost = u64::from(cur_p + 1) * 50_000;
        self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
        let mut bag_deltas = BagDelta::new();
        bag_deltas.merge(
            self.remove_item_by_template_with_delta(19_005, need_19005)?
                .1,
        );
        if need_dup > 0 {
            bag_deltas.merge(self.consume_unequipped_dups(item_id, dup_tid, need_dup)?);
        }
        let next_p = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let next = cur_p.saturating_add(1).min(10);
            it.va_item_text
                .insert("progress_level".into(), JsonValue::from(next));
            next
        })?;
        Ok((next_p, bag_deltas))
    }

    pub fn upgrade_awake_vnsg2(
        &mut self,
        item_id: u64,
        one_key: bool,
        now_ts: u64,
    ) -> Result<AwakeUpgradeOutcome> {
        let snap = self.require_item_class(item_id, ItemClass::Awake, "upgrade_awake_vnsg2")?;
        let cur_p = va_u32(&snap, "progress_level", 0);
        let is_tm = self.is_tm_profile();
        let db = gserver_data::progression_costs::progression_costs_db();
        let quality = gserver_data::AuthenticGameDb::global()
            .equips
            .get(&snap.item_template_id)
            .map_or(6, |r| r.quality);

        let db_sched = db.schedule(is_tm, "awake_progress", snap.item_template_id);
        let univ_ratio = db_sched.map_or(2, |(m, _)| m.univ_ratio.max(1));
        let max_lv = db_sched.map_or(60, |(m, _)| m.max_step);
        if cur_p >= max_lv {
            return Err(PlayerError::InvalidParameter("awake_progress_max".into()));
        }

        let step_limit = if one_key { 10u32 } else { 1u32 };
        let mut steps_done = 0u32;
        let mut bag_deltas = BagDelta::new();
        for offset in 0..step_limit {
            let lv = cur_p.saturating_add(offset);
            let step_cost = if let Some((_, steps)) = db_sched {
                let Some(s) = steps.get(lv as usize) else {
                    break;
                };
                s.clone()
            } else {
                let Some((need_dup, need_stone, need_copper)) =
                    gserver_data::equip_progression::awake_progress_cost(quality, lv)
                else {
                    break;
                };
                let mut items = Vec::new();
                if need_dup > 0 {
                    items.push((
                        self.resolve_dup_tid(item_id, snap.item_template_id, need_dup),
                        need_dup,
                    ));
                }
                if need_stone > 0 {
                    items.push((10_014, need_stone));
                }
                gserver_data::progression_costs::ProgressionStep {
                    items,
                    copper: need_copper,
                    gold: 0,
                    extra: Vec::new(),
                }
            };
            match self.consume_progression_step(&step_cost, Some(item_id), univ_ratio, now_ts) {
                Ok(d) => {
                    bag_deltas.merge(d);
                    steps_done += 1;
                }
                Err(e) if steps_done == 0 => return Err(e),
                Err(_) => break,
            }
        }
        if steps_done == 0 {
            return Err(PlayerError::InvalidParameter("awake_progress_max".into()));
        }
        let (reinforce_level, progress_level) =
            self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
                let p_lv = cur_p.saturating_add(steps_done);
                let r_lv = va_u32(it, "reinforce_level", 1).max(p_lv);
                it.va_item_text
                    .insert("reinforce_level".into(), JsonValue::from(r_lv));
                it.va_item_text
                    .insert("progress_level".into(), JsonValue::from(p_lv));
                (r_lv, p_lv)
            })?;
        Ok(AwakeUpgradeOutcome {
            item_id,
            reinforce_level,
            progress_level,
            bag_deltas,
        })
    }
}
