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
        } else {
            let steps = num.clamp(1, 50);
            let feed_tid = if self.inventory.count_by_template(10_019) >= u64::from(steps) {
                10_019u32
            } else {
                10_020u32
            };
            let avail = self.inventory.count_by_template(feed_tid);
            if avail < u64::from(steps) {
                return Err(PlayerError::InsufficientItemCount {
                    template_id: 10_019,
                    available: self.inventory.count_by_template(10_019),
                    required: u64::from(steps),
                });
            }
            self.consume_currency(
                CurrencyType::Copper,
                1_000u64
                    .saturating_mul(u64::from(cur_lv))
                    .saturating_mul(u64::from(steps)),
                now_ts,
            )?;
            bag_deltas.merge(self.remove_item_by_template_with_delta(feed_tid, steps)?.1);
            added_exp = u64::from(steps).saturating_mul(100);
        }
        let (lv, exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let next_exp = va_u64(it, "exp", 0).saturating_add(added_exp);
            let next_lv = va_u32(it, "reinforce_level", 1)
                .saturating_add((added_exp / 100).max(1) as u32)
                .min(200);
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
        let cur_prog = va_u32(&snap, "progress_level", 0);
        if cur_prog >= 50 {
            return Err(PlayerError::InvalidParameter("pet_progress_max".into()));
        }
        // Authentic item.db::item_pet: 10020 (Thú Hồn) + optional duplicate pet + Copper
        let need_10020 = cur_prog.saturating_add(1).min(8).saturating_mul(100);
        let avail_10020 = self.inventory.count_by_template(10_020);
        if avail_10020 < u64::from(need_10020) {
            return Err(PlayerError::InsufficientItemCount {
                template_id: 10_020,
                available: avail_10020,
                required: u64::from(need_10020),
            });
        }
        let need_dup: u32 = u32::from(cur_prog >= 1);
        if need_dup > 0 && self.count_unequipped_dups(item_id, snap.item_template_id) < need_dup {
            return Err(PlayerError::InsufficientItemCount {
                template_id: snap.item_template_id,
                available: u64::from(self.count_unequipped_dups(item_id, snap.item_template_id)),
                required: u64::from(need_dup),
            });
        }
        let copper_cost = 200_000u64.saturating_mul(u64::from(cur_prog + 1));
        self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
        let mut bag_deltas = BagDelta::new();
        bag_deltas.merge(
            self.remove_item_by_template_with_delta(10_020, need_10020)?
                .1,
        );
        if need_dup > 0 {
            bag_deltas.merge(self.consume_unequipped_dups(
                item_id,
                snap.item_template_id,
                need_dup,
            )?);
        }
        let next_prog = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let next = cur_prog.saturating_add(1).min(50);
            it.va_item_text
                .insert("progress_level".into(), JsonValue::from(next));
            next
        })?;
        Ok((next_prog, bag_deltas))
    }

    pub fn break_pet_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::Pet, "break_pet_vnsg2")?;
        let cur_break = va_u32(&snap, "break_level", 0);
        let max_break =
            gserver_data::equip_progression::pet_break_cap(snap.item_template_id).unwrap_or(10);
        let after_id = gserver_data::equip_progression::next_evolution_tid(
            snap.item_template_id,
            gserver_data::equip_progression::EquipTransition::PetBreak,
        );
        if cur_break >= max_break && after_id.is_none() {
            return Err(PlayerError::InvalidParameter("pet_break_max".into()));
        }
        let need_10020 = cur_break.saturating_add(1).saturating_mul(50);
        let avail_10020 = self.inventory.count_by_template(10_020);
        if avail_10020 < u64::from(need_10020) {
            return Err(PlayerError::InsufficientItemCount {
                template_id: 10_020,
                available: avail_10020,
                required: u64::from(need_10020),
            });
        }
        self.consume_currency(
            CurrencyType::Copper,
            10_000u64.saturating_mul(u64::from(cur_break + 1)),
            now_ts,
        )?;
        let mut bag_deltas = BagDelta::new();
        bag_deltas.merge(
            self.remove_item_by_template_with_delta(10_020, need_10020)?
                .1,
        );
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
            let avail = self.inventory.count_by_template(18_006);
            if avail < u64::from(steps) {
                return Err(PlayerError::InsufficientItemCount {
                    template_id: 18_006,
                    available: avail,
                    required: u64::from(steps),
                });
            }
            self.consume_currency(
                CurrencyType::Copper,
                1_000u64.saturating_mul(u64::from(steps)),
                now_ts,
            )?;
            bag_deltas.merge(self.remove_item_by_template_with_delta(18_006, steps)?.1);
            added_exp = u64::from(steps).saturating_mul(100);
        }
        let (lv, exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let next_exp = va_u64(it, "exp", 0).saturating_add(added_exp);
            let next_lv = va_u32(it, "reinforce_level", 1)
                .saturating_add((added_exp / 100).max(1) as u32)
                .min(200);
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
        if va_u32(&snap, "progress_level", 0) >= 50 {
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
                    18_006 => 10,
                    18_007 => 50,
                    18_008 => 200,
                    _ => 50,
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
            let steps = num.clamp(1, 50);
            let avail = self.inventory.count_by_template(18_006);
            if avail < u64::from(steps) {
                return Err(PlayerError::InsufficientItemCount {
                    template_id: 18_006,
                    available: avail,
                    required: u64::from(steps),
                });
            }
            self.consume_currency(
                CurrencyType::Copper,
                2_000u64.saturating_mul(u64::from(steps)),
                now_ts,
            )?;
            bag_deltas.merge(self.remove_item_by_template_with_delta(18_006, steps)?.1);
            added_exp = u64::from(steps).saturating_mul(100);
        }
        let (new_lv, new_exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let cur_exp = va_u64(it, "progress_exp", 0);
            let next_exp = cur_exp.saturating_add(added_exp);
            let next_lv = va_u32(it, "progress_level", 0)
                .max(((next_exp / 100) as u32).min(50))
                .min(50);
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
        if cur_star >= 15 {
            return Err(PlayerError::InvalidParameter("god_animal_star_max".into()));
        }
        // Authentic item.db::item_godAnimal.star_cost (18005 + Copper)
        let need_18005 = cur_star.saturating_add(1).saturating_mul(400);
        let avail_18005 = self.inventory.count_by_template(18_005);
        if avail_18005 < u64::from(need_18005) {
            return Err(PlayerError::InsufficientItemCount {
                template_id: 18_005,
                available: avail_18005,
                required: u64::from(need_18005),
            });
        }
        self.consume_currency(
            CurrencyType::Copper,
            1_000_000u64.saturating_mul(u64::from(cur_star + 1)),
            now_ts,
        )?;
        let mut bag_deltas = BagDelta::new();
        bag_deltas.merge(
            self.remove_item_by_template_with_delta(18_005, need_18005)?
                .1,
        );
        let next = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let n = cur_star.saturating_add(1).min(15);
            it.va_item_text
                .insert("star_level".into(), JsonValue::from(n));
            n
        })?;
        Ok((next, bag_deltas))
    }

    pub fn upgrade_spirit_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::Spirit, "upgrade_spirit_vnsg2")?;
        let cur_p = va_u32(&snap, "progress_level", 0);
        if cur_p >= 50 {
            return Err(PlayerError::InvalidParameter("spirit_progress_max".into()));
        }
        // Authentic item.db::item_spirit.progress_item_cost (19005 + Copper)
        let need_19005 = cur_p.saturating_add(1).saturating_mul(2);
        let avail_19005 = self.inventory.count_by_template(19_005);
        if avail_19005 < u64::from(need_19005) {
            return Err(PlayerError::InsufficientItemCount {
                template_id: 19_005,
                available: avail_19005,
                required: u64::from(need_19005),
            });
        }
        let copper_cost = u64::from(cur_p + 1) * 50_000;
        self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
        let mut bag_deltas = BagDelta::new();
        bag_deltas.merge(
            self.remove_item_by_template_with_delta(19_005, need_19005)?
                .1,
        );
        let next_p = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let next = cur_p.saturating_add(1).min(50);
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
        let quality = gserver_data::AuthenticGameDb::global()
            .equips
            .get(&snap.item_template_id)
            .map_or(6, |r| r.quality);
        let cur_p = va_u32(&snap, "progress_level", 0);
        let Some((first_dup, first_stone, first_copper)) =
            gserver_data::equip_progression::awake_progress_cost(quality, cur_p)
        else {
            return Err(PlayerError::InvalidParameter("awake_progress_max".into()));
        };

        let stone_tid = 10_014u32;
        let univ_awake_tid = 305_001u32;
        let univ_ratio = 2u32;
        let dup_tid = self.resolve_dup_tid(item_id, snap.item_template_id, first_dup);
        let mut avail_stone = self.inventory.count_by_template(stone_tid);
        let mut avail_copper = self.currency(CurrencyType::Copper);
        let mut avail_dups = self.count_unequipped_dups(item_id, dup_tid);
        let mut avail_univ = if dup_tid == univ_awake_tid {
            0
        } else {
            self.count_unequipped_dups(item_id, univ_awake_tid)
        };
        let step_limit = if one_key { 10u32 } else { 1u32 };

        let (mut steps, mut total_stones, mut total_dups, mut total_univ, mut total_copper) =
            (0u32, 0u32, 0u32, 0u32, 0u64);
        for offset in 0..step_limit {
            let Some((need_dup, need_stone, need_copper)) =
                gserver_data::equip_progression::awake_progress_cost(quality, cur_p + offset)
            else {
                break;
            };
            if avail_copper < need_copper {
                if steps == 0 {
                    return Err(PlayerError::InsufficientCurrency {
                        currency: CurrencyType::Copper.vnsg2_key(),
                        available: avail_copper,
                        required: first_copper,
                    });
                }
                break;
            }
            let use_dup = need_dup.min(avail_dups);
            let missing_dup = need_dup - use_dup;
            let need_univ = missing_dup.saturating_mul(univ_ratio);
            if avail_stone >= u64::from(need_stone) && avail_univ >= need_univ {
                avail_copper -= need_copper;
                avail_stone -= u64::from(need_stone);
                avail_dups -= use_dup;
                avail_univ -= need_univ;
                total_copper = total_copper.saturating_add(need_copper);
                total_stones = total_stones.saturating_add(need_stone);
                total_dups = total_dups.saturating_add(use_dup);
                total_univ = total_univ.saturating_add(need_univ);
                steps += 1;
            } else {
                if steps == 0 {
                    if avail_stone < u64::from(need_stone) {
                        return Err(PlayerError::InsufficientItemCount {
                            template_id: stone_tid,
                            available: avail_stone,
                            required: u64::from(first_stone),
                        });
                    }
                    return Err(PlayerError::InsufficientItemCount {
                        template_id: dup_tid,
                        available: u64::from(avail_dups + avail_univ / univ_ratio),
                        required: u64::from(first_dup),
                    });
                }
                break;
            }
        }

        if total_copper > 0 {
            self.consume_currency(CurrencyType::Copper, total_copper, now_ts)?;
        }
        let mut bag_deltas = BagDelta::new();
        if total_stones > 0 {
            bag_deltas.merge(
                self.remove_item_by_template_with_delta(stone_tid, total_stones)?
                    .1,
            );
        }
        if total_dups > 0 {
            bag_deltas.merge(self.consume_unequipped_dups(item_id, dup_tid, total_dups)?);
        }
        if total_univ > 0 {
            bag_deltas.merge(self.consume_unequipped_dups(item_id, univ_awake_tid, total_univ)?);
        }
        let (reinforce_level, progress_level) =
            self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
                let p_lv = cur_p.saturating_add(steps);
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
