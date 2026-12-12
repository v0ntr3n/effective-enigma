use std::collections::{BTreeMap, BTreeSet};

use crate::bag::{classify_template_id, BagDelta, BagItem, BagType, ItemClass};
use crate::error::{PlayerError, Result};
use crate::formation::EquipSlotType;
use crate::json::{jobj, JsonValue};
use crate::models::{CurrencyType, PlayerProfile};
use crate::treasure_exp::{
    treasure_level_for_total_exp, treasure_provide_exp_and_copper, treasure_total_exp_for_level,
};

use super::{va_u32, va_u64};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ArmReinforceStep {
    pub level: u32,
    pub up_level: u32,
    pub cost_copper: u64,
}

impl ArmReinforceStep {
    pub fn to_wire_json(&self) -> JsonValue {
        jobj! { "level" => self.level, "up_level" => self.up_level, "upLevel" => self.up_level, "cost_num" => self.cost_copper }
    }
}

#[derive(Clone, Debug, PartialEq)]
pub struct ArmReinforceOutcome {
    pub item_id: u64,
    pub level: u32,
    pub up_level: u32,
    pub cost_copper: u64,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct ArmUpgradeOutcome {
    pub item_id: u64,
    pub level: u32,
    pub exp: u32,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct TreasureReinforceOutcome {
    pub item_id: u64,
    pub level: u32,
    pub up_level: u32,
    pub exp: u32,
    pub copper_spent: u64,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct TreasureUpgradeOutcome {
    pub item_id: u64,
    pub progress_level: u32,
    pub copper_spent: u64,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct SpiritReinforceOutcome {
    pub item_id: u64,
    pub level: u32,
    pub exp: u32,
    pub total_exp: u32,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct AwakeUpgradeOutcome {
    pub item_id: u64,
    pub reinforce_level: u32,
    pub progress_level: u32,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum GodArmAction {
    Upgrade,
    Evolve,
    Wash,
    ReplaceWash,
}

#[derive(Clone, Debug, PartialEq)]
pub struct ExploreSoulOutcome {
    pub created_spirits: Vec<BagItem>,
    pub spirit_coin_gained: u64,
    pub copper_spent: u64,
    pub gold_spent: u64,
    pub npc_stage: u32,
    pub bag_deltas: BagDelta,
}

impl PlayerProfile {
    fn equip_subslot_by_gid_no_recalc(
        &mut self,
        is_spirit: bool,
        squad_slot: u8,
        sub_slot: u8,
        gid: u32,
    ) -> Result<(Option<BagItem>, BagDelta)> {
        let item = self
            .inventory
            .get_by_gid(gid)
            .cloned()
            .ok_or_else(|| PlayerError::ItemNotFound(format!("no item at gid={gid}")))?;
        if is_spirit {
            if classify_template_id(item.item_template_id)?.0 != ItemClass::Spirit {
                return Err(PlayerError::EquipTypeMismatch {
                    slot_type: sub_slot,
                    item_template_id: item.item_template_id,
                });
            }
        } else {
            EquipSlotType::from_u8(sub_slot)?.validate_item(item.item_template_id)?;
        }
        let (_, mut delta) = self.remove_item_by_gid_with_delta(gid, 1)?;
        let mut eq = item;
        (eq.item_num, eq.gid) = (1, 0);
        let prev = if is_spirit {
            self.formation
                .spirit
                .entry(squad_slot)
                .or_default()
                .insert(sub_slot, eq)
        } else {
            self.formation
                .arming
                .entry(squad_slot)
                .or_default()
                .insert(sub_slot, eq)
        };
        let returned = if let Some(old_item) = prev {
            let ret = self.inventory.insert_instance(old_item)?;
            delta.record_item(ret.clone());
            Some(ret)
        } else {
            None
        };
        Ok((returned, delta))
    }

    fn equip_subslot_by_gid(
        &mut self,
        is_spirit: bool,
        squad_slot: u8,
        sub_slot: u8,
        gid: u32,
    ) -> Result<(Option<BagItem>, BagDelta)> {
        let out = self.equip_subslot_by_gid_no_recalc(is_spirit, squad_slot, sub_slot, gid)?;
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(out)
    }

    fn unequip_subslot(
        &mut self,
        is_spirit: bool,
        squad_slot: u8,
        sub_slot: u8,
    ) -> Result<(BagItem, BagDelta)> {
        let map = if is_spirit {
            &self.formation.spirit
        } else {
            &self.formation.arming
        };
        let item = map
            .get(&squad_slot)
            .and_then(|m| m.get(&sub_slot))
            .cloned()
            .ok_or_else(|| {
                PlayerError::ItemNotFound(format!("no item equipped at ({squad_slot}, {sub_slot})"))
            })?;
        let bag_item = self.inventory.insert_instance(item)?;
        let map_mut = if is_spirit {
            &mut self.formation.spirit
        } else {
            &mut self.formation.arming
        };
        if let Some(m) = map_mut.get_mut(&squad_slot) {
            m.remove(&sub_slot);
        }
        let mut delta = BagDelta::new();
        delta.record_item(bag_item.clone());
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((bag_item, delta))
    }

    fn transfer_subslot(
        &mut self,
        is_spirit: bool,
        from_slot: u8,
        to_slot: u8,
        from_pos: u8,
        to_pos: u8,
    ) -> Result<()> {
        if from_slot == to_slot && from_pos == to_pos {
            return Ok(());
        }
        let map = if is_spirit {
            &mut self.formation.spirit
        } else {
            &mut self.formation.arming
        };
        let a = map
            .get_mut(&from_slot)
            .and_then(|m| m.remove(&from_pos))
            .ok_or_else(|| {
                PlayerError::ItemNotFound(format!("no item at ({from_slot}, {from_pos})"))
            })?;
        let b = map.get_mut(&to_slot).and_then(|m| m.remove(&to_pos));
        map.entry(to_slot).or_default().insert(to_pos, a);
        if let Some(swapped) = b {
            map.entry(from_slot).or_default().insert(from_pos, swapped);
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(())
    }

    pub fn add_arming(
        &mut self,
        squad_slot: u8,
        equip_slot: EquipSlotType,
        item_id_or_gid: u64,
    ) -> Result<(Option<u64>, BagDelta)> {
        if !(1..=6).contains(&squad_slot) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "squad slot must be in 1..=6, got {squad_slot}"
            )));
        }
        let gid = self.resolve_bag_gid_by_id_or_gid(item_id_or_gid)?;
        let (ret, delta) = self.equip_subslot_by_gid(false, squad_slot, equip_slot as u8, gid)?;
        Ok((ret.map(|it| it.item_id), delta))
    }

    pub fn add_multi_arming(
        &mut self,
        squad_slot: u8,
        equips: &[(EquipSlotType, u64)],
    ) -> Result<(Vec<Option<u64>>, BagDelta)> {
        if !(1..=6).contains(&squad_slot) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "squad slot must be in 1..=6, got {squad_slot}"
            )));
        }
        let (mut prev_ids, mut total_delta) = (Vec::with_capacity(equips.len()), BagDelta::new());
        for &(slot_type, item_id_or_gid) in equips {
            let gid = self.resolve_bag_gid_by_id_or_gid(item_id_or_gid)?;
            let (ret, d) =
                self.equip_subslot_by_gid_no_recalc(false, squad_slot, slot_type as u8, gid)?;
            prev_ids.push(ret.map(|it| it.item_id));
            total_delta.merge(d);
        }
        if !equips.is_empty() {
            self.recalculate_fight_force();
            self.bump_revision();
        }
        Ok((prev_ids, total_delta))
    }

    pub fn remove_arming(
        &mut self,
        squad_slot: u8,
        equip_slot: EquipSlotType,
    ) -> Result<(BagItem, BagDelta)> {
        if !(1..=6).contains(&squad_slot) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "squad slot must be in 1..=6, got {squad_slot}"
            )));
        }
        self.unequip_subslot(false, squad_slot, equip_slot as u8)
    }

    pub fn transfer_arming(
        &mut self,
        from_slot: u8,
        to_slot: u8,
        equip_slot: EquipSlotType,
    ) -> Result<()> {
        if !(1..=6).contains(&from_slot) || !(1..=6).contains(&to_slot) {
            return Err(PlayerError::InvalidFormationSlot(
                "squad slots must be in 1..=6".into(),
            ));
        }
        self.transfer_subslot(
            false,
            from_slot,
            to_slot,
            equip_slot as u8,
            equip_slot as u8,
        )
    }

    pub fn equip_item(
        &mut self,
        squad_slot: u8,
        equip_slot: EquipSlotType,
        bag_gid: u32,
    ) -> Result<Option<BagItem>> {
        if !(1..=6).contains(&squad_slot) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "squad slot must be in 1..=6, got {squad_slot}"
            )));
        }
        Ok(self
            .equip_subslot_by_gid(false, squad_slot, equip_slot as u8, bag_gid)?
            .0)
    }

    pub fn unequip_item(&mut self, squad_slot: u8, equip_slot: EquipSlotType) -> Result<BagItem> {
        Ok(self.remove_arming(squad_slot, equip_slot)?.0)
    }

    pub fn add_spirit(
        &mut self,
        squad_slot: u8,
        spirit_pos: u8,
        item_id_or_gid: u64,
    ) -> Result<(Option<u64>, BagDelta)> {
        if !(1..=6).contains(&squad_slot) || !(1..=8).contains(&spirit_pos) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "invalid spirit slot ({squad_slot}, {spirit_pos})"
            )));
        }
        let gid = self.resolve_bag_gid_by_id_or_gid(item_id_or_gid)?;
        let (ret, delta) = self.equip_subslot_by_gid(true, squad_slot, spirit_pos, gid)?;
        Ok((ret.map(|it| it.item_id), delta))
    }

    pub fn add_multi_spirit(
        &mut self,
        squad_slot: u8,
        spirits: &[(u8, u64)],
    ) -> Result<(Vec<Option<u64>>, BagDelta)> {
        if !(1..=6).contains(&squad_slot) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "squad slot must be in 1..=6, got {squad_slot}"
            )));
        }
        let (mut prev_ids, mut total_delta) = (Vec::with_capacity(spirits.len()), BagDelta::new());
        for &(pos, id_or_gid) in spirits {
            if !(1..=8).contains(&pos) {
                return Err(PlayerError::InvalidFormationSlot(format!(
                    "invalid spirit slot ({squad_slot}, {pos})"
                )));
            }
            let gid = self.resolve_bag_gid_by_id_or_gid(id_or_gid)?;
            let (ret, d) = self.equip_subslot_by_gid_no_recalc(true, squad_slot, pos, gid)?;
            prev_ids.push(ret.map(|it| it.item_id));
            total_delta.merge(d);
        }
        if !spirits.is_empty() {
            self.recalculate_fight_force();
            self.bump_revision();
        }
        Ok((prev_ids, total_delta))
    }

    pub fn remove_spirit(&mut self, squad_slot: u8, spirit_pos: u8) -> Result<(BagItem, BagDelta)> {
        if !(1..=6).contains(&squad_slot) || !(1..=8).contains(&spirit_pos) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "invalid spirit slot ({squad_slot}, {spirit_pos})"
            )));
        }
        self.unequip_subslot(true, squad_slot, spirit_pos)
    }

    pub fn transfer_spirit(
        &mut self,
        from_slot: u8,
        to_slot: u8,
        from_pos: u8,
        to_pos: u8,
    ) -> Result<()> {
        if !(1..=6).contains(&from_slot)
            || !(1..=6).contains(&to_slot)
            || !(1..=8).contains(&from_pos)
            || !(1..=8).contains(&to_pos)
        {
            return Err(PlayerError::InvalidFormationSlot(
                "invalid spirit transfer coordinates".into(),
            ));
        }
        self.transfer_subslot(true, from_slot, to_slot, from_pos, to_pos)
    }

    fn equip_animal_slot(
        &mut self,
        is_top: bool,
        label: &str,
        expected: ItemClass,
        slot: u8,
        item_id_or_gid: u64,
    ) -> Result<(Option<u64>, BagDelta)> {
        if !(1..=6).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "{label} slot must be in 1..=6, got {slot}"
            )));
        }
        let gid = self.resolve_bag_gid_by_id_or_gid(item_id_or_gid)?;
        let item = self.inventory.get_by_gid(gid).cloned().expect("resolved");
        if classify_template_id(item.item_template_id)?.0 != expected {
            return Err(PlayerError::EquipTypeMismatch {
                slot_type: slot,
                item_template_id: item.item_template_id,
            });
        }
        let (_, mut delta) = self.remove_item_by_gid_with_delta(gid, 1)?;
        let mut eq = item;
        (eq.item_num, eq.gid) = (1, 0);
        let prev = if is_top {
            self.formation.topanimal.insert(slot, Some(eq)).flatten()
        } else {
            self.formation.godanimal.insert(slot, Some(eq)).flatten()
        };
        let prev_id = if let Some(old_an) = prev {
            let oid = old_an.item_id;
            delta.record_item(self.inventory.insert_instance(old_an)?);
            Some(oid)
        } else {
            None
        };
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((prev_id, delta))
    }

    fn unequip_animal_slot(
        &mut self,
        is_top: bool,
        label: &str,
        slot: u8,
    ) -> Result<(BagItem, BagDelta)> {
        if !(1..=6).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "{label} slot must be in 1..=6, got {slot}"
            )));
        }
        let map = if is_top {
            &self.formation.topanimal
        } else {
            &self.formation.godanimal
        };
        let item = map.get(&slot).and_then(Clone::clone).ok_or_else(|| {
            PlayerError::ItemNotFound(format!("no {label} equipped in slot {slot}"))
        })?;
        let returned = self.inventory.insert_instance(item)?;
        if is_top {
            self.formation.topanimal.insert(slot, None);
        } else {
            self.formation.godanimal.insert(slot, None);
        }
        let mut delta = BagDelta::new();
        delta.record_item(returned.clone());
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((returned, delta))
    }

    pub fn add_god_animal(
        &mut self,
        slot: u8,
        item_id_or_gid: u64,
    ) -> Result<(Option<u64>, BagDelta)> {
        self.equip_animal_slot(
            false,
            "god_animal",
            ItemClass::GodAnimal,
            slot,
            item_id_or_gid,
        )
    }
    pub fn remove_god_animal(&mut self, slot: u8) -> Result<(BagItem, BagDelta)> {
        self.unequip_animal_slot(false, "god_animal", slot)
    }
    pub fn add_top_animal(
        &mut self,
        slot: u8,
        item_id_or_gid: u64,
    ) -> Result<(Option<u64>, BagDelta)> {
        self.equip_animal_slot(
            true,
            "top_animal",
            ItemClass::TopAnimal,
            slot,
            item_id_or_gid,
        )
    }
    pub fn remove_top_animal(&mut self, slot: u8) -> Result<(BagItem, BagDelta)> {
        self.unequip_animal_slot(true, "top_animal", slot)
    }

    pub fn reinforce_arm_vnsg2(
        &mut self,
        item_id: u64,
        is_once: bool,
        now_ts: u64,
    ) -> Result<ArmReinforceOutcome> {
        let snap = self.require_item_class(item_id, ItemClass::Arm, "reinforce_arm_vnsg2")?;
        let cur_lv = va_u32(&snap, "reinforce_level", 1);
        let cap = (self.level.saturating_mul(2)).max(20);
        if cur_lv >= cap {
            return Err(PlayerError::InvalidParameter(format!(
                "arm item_id={item_id} already at reinforce cap {cap}"
            )));
        }
        let up_level = (if is_once { 1 } else { 5 }).min(cap - cur_lv);
        let cost_copper: u64 = (0..up_level).map(|s| u64::from(cur_lv + s) * 500).sum();
        self.consume_currency(CurrencyType::Copper, cost_copper, now_ts)?;

        let new_lv = cur_lv + up_level;
        let mut bag_deltas = BagDelta::new();
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let prev_cost = va_u64(it, "reinforce_cost", 0);
            it.va_item_text
                .insert("reinforce_level".into(), JsonValue::from(new_lv));
            it.va_item_text.insert(
                "reinforce_cost".into(),
                JsonValue::from(prev_cost + cost_copper),
            );
        })?;
        Ok(ArmReinforceOutcome {
            item_id,
            level: new_lv,
            up_level,
            cost_copper,
            bag_deltas,
        })
    }

    pub fn auto_reinforce_arm_vnsg2(
        &mut self,
        squad_pos: u8,
        now_ts: u64,
    ) -> Result<BTreeMap<String, ArmReinforceStep>> {
        if !(1..=6).contains(&squad_pos) {
            return Err(PlayerError::InvalidFormationSlot(format!(
                "squad_pos must be in 1..=6, got {squad_pos}"
            )));
        }
        let cap = (self.level.saturating_mul(2)).max(20);
        let mut slot_items: Vec<(u8, u64, u32)> = Vec::new();
        if let Some(eq_map) = self.formation.arming.get(&squad_pos) {
            for sub_slot in 1..=4u8 {
                if let Some(it) = eq_map.get(&sub_slot).filter(|it| {
                    matches!(
                        classify_template_id(it.item_template_id),
                        Ok((ItemClass::Arm, _))
                    )
                }) {
                    slot_items.push((sub_slot, it.item_id, va_u32(it, "reinforce_level", 1)));
                }
            }
        }
        if slot_items.is_empty() {
            return Ok(BTreeMap::new());
        }

        let mut levels: Vec<u32> = slot_items.iter().map(|x| x.2).collect();
        let mut costs: Vec<u64> = vec![0; slot_items.len()];
        let mut avail_copper = self.currency(CurrencyType::Copper);

        while let Some((idx, _)) = levels
            .iter()
            .enumerate()
            .filter(|(_, &lv)| lv < cap)
            .min_by_key(|&(_, &lv)| lv)
        {
            let step_cost = u64::from(levels[idx]) * 500;
            if avail_copper < step_cost {
                break;
            }
            avail_copper -= step_cost;
            levels[idx] += 1;
            costs[idx] += step_cost;
        }

        let total_spent: u64 = costs.iter().sum();
        if total_spent > 0 {
            self.consume_currency(CurrencyType::Copper, total_spent, now_ts)?;
        }

        let mut result = BTreeMap::new();
        if let Some(eq_map) = self.formation.arming.get_mut(&squad_pos) {
            for (idx, &(sub_slot, item_id, old_lv)) in slot_items.iter().enumerate() {
                let (new_lv, up_level) = (levels[idx], levels[idx].saturating_sub(old_lv));
                if up_level > 0 {
                    if let Some(it) = eq_map.get_mut(&sub_slot) {
                        let prev_cost = va_u64(it, "reinforce_cost", 0);
                        it.va_item_text
                            .insert("reinforce_level".into(), JsonValue::from(new_lv));
                        it.va_item_text.insert(
                            "reinforce_cost".into(),
                            JsonValue::from(prev_cost + costs[idx]),
                        );
                    }
                    result.insert(
                        item_id.to_string(),
                        ArmReinforceStep {
                            level: new_lv,
                            up_level,
                            cost_copper: costs[idx],
                        },
                    );
                }
            }
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(result)
    }

    pub fn upgrade_arm_vnsg2(
        &mut self,
        item_id: u64,
        mat_map: &BTreeMap<u32, u32>,
        _now_ts: u64,
    ) -> Result<ArmUpgradeOutcome> {
        if mat_map.is_empty() {
            return Err(PlayerError::InvalidParameter(
                "upgrade_arm_vnsg2 mat_map cannot be empty".into(),
            ));
        }
        let snap = self.require_item_class(item_id, ItemClass::Arm, "upgrade_arm_vnsg2")?;
        if va_u32(&snap, "progress_level", 0) >= 100 {
            return Err(PlayerError::InvalidParameter(
                "arm_progress_level_max".into(),
            ));
        }
        for (&tid, &cnt) in mat_map {
            if cnt == 0 {
                return Err(PlayerError::InvalidParameter(
                    "material count must be > 0".into(),
                ));
            }
            let avail = self.inventory.count_by_template(tid);
            if avail < u64::from(cnt) {
                return Err(PlayerError::InsufficientItemCount {
                    template_id: tid,
                    available: avail,
                    required: u64::from(cnt),
                });
            }
        }
        let authentic_stones = mat_map.keys().all(|tid| (10_201..=10_204).contains(tid));
        let quality = gserver_data::AuthenticGameDb::global()
            .equips
            .get(&snap.item_template_id)
            .map_or(5, |e| e.quality);
        let (mut bag_deltas, mut added_exp) = (BagDelta::new(), 0u32);
        for (&tid, &cnt) in mat_map {
            bag_deltas.merge(self.remove_item_by_template_with_delta(tid, cnt)?.1);
            let stone_exp = match tid {
                10_201 => 5,
                10_202 => 10,
                10_203 => 25,
                10_204 => 50,
                10_014 => 500,
                10_013 => 250,
                _ => 100,
            };
            added_exp = added_exp.saturating_add(cnt.saturating_mul(stone_exp));
        }
        let (level, exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let mut lv = va_u32(it, "progress_level", 0);
            let raw_exp = va_u32(it, "progress_exp", 0);
            let base_total = if authentic_stones {
                arm_refine_total_exp(quality, lv)
            } else {
                lv.saturating_mul(500)
            };
            let cur_rem = if raw_exp >= base_total {
                raw_exp - base_total
            } else {
                raw_exp
            };
            let mut rem = cur_rem.saturating_add(added_exp);
            while lv < 100 {
                let need = if authentic_stones {
                    arm_refine_need_exp(quality, lv)
                } else {
                    500
                };
                if rem < need {
                    break;
                }
                rem -= need;
                lv += 1;
            }
            let cumulative = if authentic_stones {
                arm_refine_total_exp(quality, lv).saturating_add(rem)
            } else {
                lv.saturating_mul(500).saturating_add(rem)
            };
            it.va_item_text
                .insert("progress_level".into(), JsonValue::from(lv));
            it.va_item_text
                .insert("progress_exp".into(), JsonValue::from(cumulative));
            (lv, cumulative)
        })?;
        Ok(ArmUpgradeOutcome {
            item_id,
            level,
            exp,
            bag_deltas,
        })
    }

    pub fn upgrade_arm_levels_vnsg2(
        &mut self,
        item_id: u64,
        levels: u32,
        _now_ts: u64,
    ) -> Result<(ArmUpgradeOutcome, BTreeMap<u32, u32>)> {
        const ARM_STONES_DESC: [(u32, u32); 4] =
            [(10_204, 50), (10_203, 25), (10_202, 10), (10_201, 5)];
        let snap = self.require_item_class(item_id, ItemClass::Arm, "upgrade_arm_levels_vnsg2")?;
        let quality = gserver_data::AuthenticGameDb::global()
            .equips
            .get(&snap.item_template_id)
            .map_or(5, |e| e.quality);
        let cur_lv = va_u32(&snap, "progress_level", 0);
        let raw_exp = va_u32(&snap, "progress_exp", 0);
        let cur_base = arm_refine_total_exp(quality, cur_lv);
        let cur_rem = if raw_exp >= cur_base {
            raw_exp - cur_base
        } else {
            raw_exp
        };
        let target_lv = cur_lv.saturating_add(levels.max(1)).min(100);
        if cur_lv >= target_lv {
            return Ok((
                ArmUpgradeOutcome {
                    item_id,
                    level: cur_lv,
                    exp: cur_base.saturating_add(cur_rem),
                    bag_deltas: BagDelta::new(),
                },
                BTreeMap::new(),
            ));
        }
        let mut need_exp = 0u32;
        for lv in cur_lv..target_lv {
            need_exp = need_exp.saturating_add(arm_refine_need_exp(quality, lv));
        }
        need_exp = need_exp.saturating_sub(cur_rem);

        let mut avail = [(0u32, 0u32, 0u32); 4];
        let mut total_avail_exp = 0u32;
        for (i, &(tid, exp_each)) in ARM_STONES_DESC.iter().enumerate() {
            let cnt = self
                .inventory
                .count_by_template(tid)
                .min(u64::from(u32::MAX)) as u32;
            avail[i] = (tid, exp_each, cnt);
            total_avail_exp = total_avail_exp.saturating_add(cnt.saturating_mul(exp_each));
        }
        if total_avail_exp == 0 {
            return Err(PlayerError::InsufficientItemCount {
                template_id: 10_201,
                available: 0,
                required: 1,
            });
        }

        let mut consume = BTreeMap::new();
        let mut added_exp = 0u32;
        if total_avail_exp <= need_exp {
            for (tid, exp_each, cnt) in avail {
                if cnt > 0 {
                    consume.insert(tid, cnt);
                    added_exp = added_exp.saturating_add(cnt.saturating_mul(exp_each));
                }
            }
        } else {
            let mut rem = need_exp;
            for (tid, exp_each, cnt) in &mut avail {
                if *cnt == 0 || rem == 0 {
                    continue;
                }
                let take = (rem / *exp_each).min(*cnt);
                if take > 0 {
                    *consume.entry(*tid).or_insert(0) += take;
                    *cnt -= take;
                    let gain = take.saturating_mul(*exp_each);
                    added_exp = added_exp.saturating_add(gain);
                    rem = rem.saturating_sub(gain);
                }
            }
            if rem > 0 {
                for (tid, exp_each, cnt) in avail.iter_mut().rev() {
                    if *cnt > 0 {
                        *consume.entry(*tid).or_insert(0) += 1;
                        *cnt -= 1;
                        added_exp = added_exp.saturating_add(*exp_each);
                        break;
                    }
                }
            }
        }

        let mut bag_deltas = BagDelta::new();
        for (&tid, &cnt) in &consume {
            bag_deltas.merge(self.remove_item_by_template_with_delta(tid, cnt)?.1);
        }
        let (level, exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let mut lv = va_u32(it, "progress_level", 0);
            let raw = va_u32(it, "progress_exp", 0);
            let base = arm_refine_total_exp(quality, lv);
            let mut rem = if raw >= base { raw - base } else { raw }.saturating_add(added_exp);
            while lv < 100 {
                let need = arm_refine_need_exp(quality, lv);
                if rem < need {
                    break;
                }
                rem -= need;
                lv += 1;
            }
            let cumulative = arm_refine_total_exp(quality, lv).saturating_add(rem);
            it.va_item_text
                .insert("progress_level".into(), JsonValue::from(lv));
            it.va_item_text
                .insert("progress_exp".into(), JsonValue::from(cumulative));
            (lv, cumulative)
        })?;
        Ok((
            ArmUpgradeOutcome {
                item_id,
                level,
                exp,
                bag_deltas,
            },
            consume,
        ))
    }

    pub fn arm_wash(
        &mut self,
        item_id: u64,
        apply_replace: bool,
        lock_mask: u32,
        use_gold: bool,
        now_ts: u64,
    ) -> Result<(u32, JsonValue, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::Arm, "arm_wash")?;
        let sub_type = gserver_data::AuthenticGameDb::global()
            .equips
            .get(&snap.item_template_id)
            .map_or(1, |e| e.sub_type);
        let mut bag_deltas = BagDelta::new();
        if !apply_replace {
            let locked = lock_mask.count_ones();
            if use_gold || locked > 0 {
                self.consume_currency(CurrencyType::Gold, 10 + u64::from(locked) * 5, now_ts)?;
            } else if self.inventory.count_by_template(15_103) >= 1 {
                bag_deltas.merge(self.remove_item_by_template_with_delta(15_103, 1)?.1);
            } else if self.inventory.count_by_template(10_018) >= 2 {
                bag_deltas.merge(self.remove_item_by_template_with_delta(10_018, 2)?.1);
            } else {
                self.consume_currency(CurrencyType::Copper, 500, now_ts)?;
            }
        }
        let rev = self.revision;
        let (rolled_id, wash_val) =
            self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
                let mut wash_obj = it
                    .va_item_text
                    .get("wash")
                    .and_then(JsonValue::as_object)
                    .cloned()
                    .unwrap_or_default();
                let wash_id = if apply_replace {
                    let next_id = wash_obj
                        .remove("refreshWashId")
                        .and_then(|v| v.as_u64())
                        .unwrap_or(0) as u32;
                    wash_obj.remove("replace");
                    if next_id > 0 {
                        wash_obj.insert("currWashId".into(), JsonValue::from(next_id));
                        it.va_item_text
                            .insert("currentWashId".into(), JsonValue::from(next_id));
                    }
                    next_id
                } else {
                    let pool =
                        gserver_data::equip_progression::arm_wash_pool_for_sub_type(sub_type);
                    let prev_num = wash_obj
                        .get("washNum")
                        .and_then(JsonValue::as_u64)
                        .unwrap_or(0);
                    let next_num = prev_num.saturating_add(1);
                    let pick_idx = (now_ts
                        .wrapping_add(rev)
                        .wrapping_add(next_num.wrapping_mul(13))
                        .wrapping_add(item_id)) as usize
                        % pool.len().max(1);
                    let wid = pool.get(pick_idx).copied().unwrap_or(101);
                    wash_obj.insert("refreshWashId".into(), JsonValue::from(wid));
                    wash_obj.insert("washNum".into(), JsonValue::from(next_num));
                    it.va_item_text
                        .insert("washNum".into(), JsonValue::from(next_num));
                    wid
                };
                let val = JsonValue::Object(wash_obj);
                it.va_item_text.insert("wash".into(), val.clone());
                (wash_id, val)
            })?;
        Ok((rolled_id, wash_val, bag_deltas))
    }

    pub fn arm_one_key_wash(
        &mut self,
        item_id: u64,
        target_star: u32,
        use_gold: bool,
        now_ts: u64,
    ) -> Result<(u32, u32, u32, u64, u64, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::Arm, "arm_one_key_wash")?;
        let sub_type = gserver_data::AuthenticGameDb::global()
            .equips
            .get(&snap.item_template_id)
            .map_or(1, |e| e.sub_type);
        let pool = gserver_data::equip_progression::arm_wash_pool_for_sub_type(sub_type);
        let want_star = target_star.clamp(1, 10) as u8;
        let mut bag_deltas = BagDelta::new();
        let (mut rolls, mut spent_15103, mut spent_copper, mut spent_gold) =
            (0u32, 0u32, 0u64, 0u64);
        let mut last_wash_id = pool.first().copied().unwrap_or(101);
        let prev_num = snap
            .va_item_text
            .get("wash")
            .and_then(|v| v.get("washNum"))
            .and_then(JsonValue::as_u64)
            .unwrap_or(0);
        for step in 0..20u32 {
            if use_gold {
                if self.currency(CurrencyType::Gold) < 10 {
                    if rolls == 0 {
                        self.consume_currency(CurrencyType::Gold, 10, now_ts)?;
                    }
                    break;
                }
                self.consume_currency(CurrencyType::Gold, 10, now_ts)?;
                spent_gold = spent_gold.saturating_add(10);
            } else if self.inventory.count_by_template(15_103) >= 1 {
                bag_deltas.merge(self.remove_item_by_template_with_delta(15_103, 1)?.1);
                spent_15103 = spent_15103.saturating_add(1);
            } else if self.currency(CurrencyType::Copper) >= 500 {
                self.consume_currency(CurrencyType::Copper, 500, now_ts)?;
                spent_copper = spent_copper.saturating_add(500);
            } else {
                if rolls == 0 {
                    self.consume_currency(CurrencyType::Copper, 500, now_ts)?;
                }
                break;
            }
            rolls += 1;
            let idx = (now_ts
                .wrapping_add(self.revision)
                .wrapping_add((prev_num + u64::from(step) + 1).wrapping_mul(17))
                .wrapping_add(item_id)) as usize
                % pool.len().max(1);
            last_wash_id = pool.get(idx).copied().unwrap_or(101);
            let star =
                gserver_data::equip_progression::arm_wash_entry(last_wash_id).map_or(1, |e| e.0);
            if star >= want_star {
                break;
            }
        }
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let mut wash_obj = it
                .va_item_text
                .get("wash")
                .and_then(JsonValue::as_object)
                .cloned()
                .unwrap_or_default();
            let next_num = wash_obj
                .get("washNum")
                .and_then(JsonValue::as_u64)
                .unwrap_or(0)
                .saturating_add(u64::from(rolls));
            wash_obj.insert("refreshWashId".into(), JsonValue::from(last_wash_id));
            wash_obj.insert("washNum".into(), JsonValue::from(next_num));
            it.va_item_text
                .insert("wash".into(), JsonValue::Object(wash_obj));
            it.va_item_text
                .insert("washNum".into(), JsonValue::from(next_num));
        })?;
        Ok((
            last_wash_id,
            rolls,
            spent_15103,
            spent_copper,
            spent_gold,
            bag_deltas,
        ))
    }

    pub fn arm_wash_cancel(&mut self, item_id: u64) -> Result<BagDelta> {
        self.require_item_class(item_id, ItemClass::Arm, "arm_wash_cancel")?;
        let mut bag_deltas = BagDelta::new();
        let (it_mut, in_bag) = self.find_item_mut_anywhere(item_id)?;
        if let Some(JsonValue::Object(mut wash_obj)) = it_mut.va_item_text.get("wash").cloned() {
            wash_obj.remove("replace");
            wash_obj.remove("refreshWashId");
            it_mut
                .va_item_text
                .insert("wash".into(), JsonValue::Object(wash_obj));
            if in_bag {
                bag_deltas.record_item(it_mut.clone());
            }
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(bag_deltas)
    }

    pub fn arm_wash_transfer(&mut self, src_id: u64, dst_id: u64) -> Result<BagDelta> {
        if src_id == dst_id {
            return Err(PlayerError::InvalidParameter(
                "arm_wash_transfer requires two distinct Arm items".into(),
            ));
        }
        let src_snap = self.require_item_class(src_id, ItemClass::Arm, "arm_wash_transfer")?;
        let dst_snap = self.require_item_class(dst_id, ItemClass::Arm, "arm_wash_transfer")?;
        const WASH_KEYS: [&str; 3] = ["wash", "currentWashId", "washNum"];
        let extract = |it: &BagItem| WASH_KEYS.map(|k| (k, it.va_item_text.get(k).cloned()));
        let (src_fields, dst_fields) = (extract(&src_snap), extract(&dst_snap));

        let mut bag_deltas = BagDelta::new();
        for (id, fields) in [(src_id, dst_fields), (dst_id, src_fields)] {
            let (it_mut, in_bag) = self.find_item_mut_anywhere(id)?;
            for (k, val_opt) in fields {
                if let Some(v) = val_opt {
                    it_mut.va_item_text.insert(k.into(), v);
                } else {
                    it_mut.va_item_text.remove(k);
                }
            }
            if in_bag {
                bag_deltas.record_item(it_mut.clone());
            }
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(bag_deltas)
    }

    pub fn upgrade_rune_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::Arm, "upgrade_rune_vnsg2")?;
        let db = gserver_data::AuthenticGameDb::global();
        let quality = db
            .equips
            .get(&snap.item_template_id)
            .map_or(7, |e| e.quality);
        let max_rune = gserver_data::equip_progression::rune_arm_max_for_quality(quality).max(2);
        let raw_cur = va_u32(&snap, "rune_id", 0).max(va_u32(&snap, "runeId", 0));
        let cur = if raw_cur >= 1_000_000 {
            (raw_cur % 100).min(max_rune.saturating_sub(1))
        } else {
            raw_cur
        };
        if cur >= max_rune {
            return Err(PlayerError::InvalidParameter("already_max_rune".into()));
        }
        let next = cur.saturating_add(1);
        let mut bag_deltas = BagDelta::new();
        if let Some((cost_tid, cost_num)) = gserver_data::equip_progression::rune_arm_cost(next) {
            if cost_tid > 0 && cost_num > 0 {
                let avail = self.inventory.count_by_template(cost_tid);
                if avail < u64::from(cost_num) {
                    return Err(PlayerError::InsufficientItemCount {
                        template_id: cost_tid,
                        available: avail,
                        required: u64::from(cost_num),
                    });
                }
                bag_deltas.merge(
                    self.remove_item_by_template_with_delta(cost_tid, cost_num)?
                        .1,
                );
            }
        } else {
            self.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
        }
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            it.va_item_text
                .insert("rune_id".into(), JsonValue::from(next));
            it.va_item_text
                .insert("runeId".into(), JsonValue::from(next));
        })?;
        Ok((next, bag_deltas))
    }
    pub fn reinforce_pet_vnsg2(
        &mut self,
        item_id: u64,
        num: u32,
        now_ts: u64,
    ) -> Result<(u32, u64, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::Pet, "reinforce_pet_vnsg2")?;
        let cur_lv = va_u32(&snap, "reinforce_level", 1);
        if cur_lv >= 200 {
            return Err(PlayerError::InvalidParameter("pet_max_level".into()));
        }
        let cost = 1_000u64.saturating_mul(u64::from(cur_lv));
        self.step_item_exp_with_copper(
            item_id,
            ItemClass::Pet,
            "reinforce_pet_vnsg2",
            num,
            cost,
            "exp",
            "reinforce_level",
            1,
            now_ts,
        )
    }
    pub fn upgrade_pet_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::Pet, "upgrade_pet_vnsg2")?;
        let cur_prog = va_u32(&snap, "progress_level", 0);
        if cur_prog >= 50 {
            return Err(PlayerError::InvalidParameter("pet_progress_max".into()));
        }
        let cost = 5_000u64.saturating_mul(u64::from(cur_prog + 1));
        self.step_item_field_with_copper(
            item_id,
            ItemClass::Pet,
            "upgrade_pet_vnsg2",
            "progress_level",
            0,
            cost,
            now_ts,
        )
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
        self.consume_currency(
            CurrencyType::Copper,
            10_000u64.saturating_mul(u64::from(cur_break + 1)),
            now_ts,
        )?;
        let mut bag_deltas = BagDelta::new();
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
        num: u32,
        now_ts: u64,
    ) -> Result<(u32, u64, BagDelta)> {
        let snap =
            self.require_item_class(item_id, ItemClass::GodAnimal, "reinforce_god_animal_vnsg2")?;
        if va_u32(&snap, "reinforce_level", 1) >= 200 {
            return Err(PlayerError::InvalidParameter("god_animal_max_level".into()));
        }
        self.step_item_exp_with_copper(
            item_id,
            ItemClass::GodAnimal,
            "reinforce_god_animal_vnsg2",
            num,
            1_000,
            "exp",
            "reinforce_level",
            1,
            now_ts,
        )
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
        if !mat_pairs.is_empty() {
            let mut gids_to_consume: Vec<(u32, u32, u64)> = Vec::new();
            for &(mid, cnt) in mat_pairs {
                if cnt == 0 {
                    continue;
                }
                if let Ok(gid) = self.resolve_bag_gid_by_id_or_gid(mid) {
                    if let Some(mat) = self.inventory.get_by_gid(gid) {
                        if mat.item_num < cnt {
                            return Err(PlayerError::InsufficientItemCount {
                                template_id: mat.item_template_id,
                                available: u64::from(mat.item_num),
                                required: u64::from(cnt),
                            });
                        }
                        let unit_exp = match mat.item_template_id {
                            18_006 => 10,
                            18_007 => 50,
                            18_008 => 200,
                            _ => 50,
                        };
                        gids_to_consume.push((gid, cnt, unit_exp));
                    }
                }
            }
            if !gids_to_consume.is_empty() {
                let mut bag_deltas = BagDelta::new();
                let mut added_exp = 0u64;
                for (gid, cnt, unit_exp) in gids_to_consume {
                    bag_deltas.merge(self.remove_item_by_gid_with_delta(gid, cnt)?.1);
                    added_exp = added_exp.saturating_add(unit_exp.saturating_mul(u64::from(cnt)));
                }
                let (new_lv, new_exp) =
                    self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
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
                return Ok((new_lv, new_exp, bag_deltas));
            }
        }
        self.step_item_exp_with_copper(
            item_id,
            ItemClass::GodAnimal,
            "upgrade_god_animal_vnsg2",
            num,
            2_000,
            "progress_exp",
            "progress_level",
            0,
            now_ts,
        )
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
        if cur_star >= 10 {
            return Err(PlayerError::InvalidParameter("god_animal_star_max".into()));
        }
        self.step_item_field_with_copper(
            item_id,
            ItemClass::GodAnimal,
            "upgrade_star_god_animal_vnsg2",
            "star_level",
            0,
            5_000u64.saturating_mul(u64::from(cur_star + 1)),
            now_ts,
        )
    }

    pub fn exchange_awake_vnsg2(
        &mut self,
        target_tid: u32,
        universal_tid: u32,
        now_ts: u64,
    ) -> Result<BagDelta> {
        let (class, _) = classify_template_id(target_tid)?;
        if !matches!(class, ItemClass::Awake | ItemClass::AwakeFragment) {
            return Err(PlayerError::InvalidParameter(format!("exchange_awake_vnsg2 target {target_tid} is {class:?}, expected Awake/AwakeFragment")));
        }
        let mut bag_deltas = BagDelta::new();
        if universal_tid > 0 {
            bag_deltas.merge(self.remove_item_by_template_with_delta(universal_tid, 1)?.1);
        } else {
            self.consume_currency(CurrencyType::AwakeArmCoin, 100, now_ts)?;
        }
        bag_deltas.merge(self.add_item_with_delta(target_tid, 1, now_ts)?.1);
        self.bump_revision();
        Ok(bag_deltas)
    }

    pub fn normalize_treasure_reinforce_exp(&mut self) -> bool {
        let mut changed = false;
        let fix_item = |it: &mut BagItem| -> bool {
            if !matches!(
                classify_template_id(it.item_template_id),
                Ok((ItemClass::Treasure, _))
            ) {
                return false;
            }
            let lv = va_u32(it, "reinforce_level", 1);
            if lv <= 1 {
                return false;
            }
            let min_exp = treasure_total_exp_for_level(it.item_template_id, lv);
            if va_u32(it, "reinforce_exp", 0) < min_exp {
                it.va_item_text
                    .insert("reinforce_exp".into(), JsonValue::from(min_exp));
                return true;
            }
            false
        };

        if let Some(tb) = self.inventory.bags.get_mut(&BagType::Treasure) {
            for it in tb.values_mut() {
                changed |= fix_item(it);
            }
        }
        for exp_tid in [181_001u32, 181_002] {
            let gids: Vec<u32> = self
                .inventory
                .bags
                .get(&BagType::Treasure)
                .map(|tb| {
                    tb.iter()
                        .filter(|(_, it)| it.item_template_id == exp_tid)
                        .map(|(&g, _)| g)
                        .collect()
                })
                .unwrap_or_default();
            if gids.len() > 1 {
                let extra_num: u32 = gids[1..]
                    .iter()
                    .filter_map(|g| {
                        self.inventory
                            .remove_at_gid(BagType::Treasure, *g)
                            .map(|rm| rm.item_num)
                    })
                    .sum();
                if let Some(keep) = self
                    .inventory
                    .bags
                    .get_mut(&BagType::Treasure)
                    .and_then(|tb| tb.get_mut(&gids[0]))
                {
                    keep.item_num = keep.item_num.saturating_add(extra_num);
                }
                changed = true;
            }
        }
        for it in self
            .formation
            .arming
            .values_mut()
            .flat_map(|m| m.values_mut())
        {
            changed |= fix_item(it);
        }
        changed
    }

    pub fn reinforce_treasure_vnsg2(
        &mut self,
        item_id: u64,
        material_item_ids: &[u64],
        now_ts: u64,
    ) -> Result<TreasureReinforceOutcome> {
        if material_item_ids.is_empty() {
            return Err(PlayerError::InvalidParameter(
                "reinforce_treasure_vnsg2 requires at least one material item".into(),
            ));
        }
        let target_tid = self
            .require_item_class(item_id, ItemClass::Treasure, "reinforce_treasure_vnsg2")?
            .item_template_id;
        let mut gid_counts: BTreeMap<u32, u32> = BTreeMap::new();
        for &mid in material_item_ids {
            if mid == item_id {
                return Err(PlayerError::InvalidParameter(
                    "cannot consume target treasure into itself".into(),
                ));
            }
            *gid_counts
                .entry(self.resolve_bag_gid_by_id_or_gid(mid)?)
                .or_insert(0) += 1;
        }

        let (mut copper_cost, mut exp_gain) = (0u64, 0u32);
        for (&gid, &req_qty) in &gid_counts {
            let mat = self.inventory.get_by_gid(gid).expect("resolved");
            if mat.is_locked() || self.formation.is_item_equipped(mat.item_id) {
                return Err(PlayerError::ResourceLockedOrDeployed(format!(
                    "material item_id={} is locked or equipped",
                    mat.item_id
                )));
            }
            if mat.item_num < req_qty {
                return Err(PlayerError::InsufficientItemCount {
                    template_id: mat.item_template_id,
                    available: u64::from(mat.item_num),
                    required: u64::from(req_qty),
                });
            }
            let (unit_exp, unit_copper) = treasure_provide_exp_and_copper(mat.item_template_id);
            copper_cost =
                copper_cost.saturating_add(unit_copper.saturating_mul(u64::from(req_qty)));
            let (mat_lv, mat_raw_exp) = (
                va_u32(mat, "reinforce_level", 1),
                va_u32(mat, "reinforce_exp", 0),
            );
            let carried = if mat_lv > 1 || mat_raw_exp > 0 {
                mat_raw_exp.max(treasure_total_exp_for_level(mat.item_template_id, mat_lv))
            } else {
                0
            };
            exp_gain =
                exp_gain.saturating_add(unit_exp.saturating_mul(req_qty).saturating_add(carried));
        }

        self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
        let mut bag_deltas = BagDelta::new();
        for (gid, req_qty) in gid_counts {
            bag_deltas.merge(self.remove_item_by_gid_with_delta(gid, req_qty)?.1);
        }

        let (level, up_level, exp) =
            self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
                let old_lv = va_u32(it, "reinforce_level", 1).max(1);
                let base_exp = va_u32(it, "reinforce_exp", 0)
                    .max(treasure_total_exp_for_level(target_tid, old_lv));
                let new_exp = base_exp.saturating_add(exp_gain);
                let new_lv = treasure_level_for_total_exp(target_tid, new_exp).max(old_lv);
                let prev_cost = va_u64(it, "reinforce_cost", 0);
                it.va_item_text
                    .insert("reinforce_level".into(), JsonValue::from(new_lv));
                it.va_item_text
                    .insert("reinforce_exp".into(), JsonValue::from(new_exp));
                it.va_item_text.insert(
                    "reinforce_cost".into(),
                    JsonValue::from(prev_cost.saturating_add(copper_cost)),
                );
                (new_lv, new_lv.saturating_sub(old_lv), new_exp)
            })?;
        Ok(TreasureReinforceOutcome {
            item_id,
            level,
            up_level,
            exp,
            copper_spent: copper_cost,
            bag_deltas,
        })
    }

    fn is_virgin_dup(&self, it: &crate::bag::BagItem, skip_id: u64, tid: u32) -> bool {
        it.item_template_id == tid
            && it.item_id != skip_id
            && !it.is_locked()
            && !self.formation.is_item_equipped(it.item_id)
            && va_u32(it, "reinforce_level", 1) <= 1
            && va_u32(it, "progress_level", 0) == 0
    }

    fn resolve_dup_tid(&self, skip_id: u64, tid: u32, need: u32) -> u32 {
        let base = gserver_data::equip_progression::base_progress_material_tid(tid);
        if base != tid
            && self.count_unequipped_dups(skip_id, base) < need
            && self.count_unequipped_dups(skip_id, tid) >= need
        {
            tid
        } else {
            base
        }
    }

    fn count_unequipped_dups(&self, skip_id: u64, tid: u32) -> u32 {
        classify_template_id(tid)
            .ok()
            .and_then(|(_, bt)| self.inventory.bags.get(&bt))
            .map_or(0, |m| {
                m.values()
                    .filter(|it| self.is_virgin_dup(it, skip_id, tid))
                    .fold(0u32, |a, it| a.saturating_add(it.item_num))
            })
    }

    fn consume_unequipped_dups(&mut self, skip_id: u64, tid: u32, need: u32) -> Result<BagDelta> {
        if need == 0 {
            return Ok(BagDelta::new());
        }
        let (_, bt) = classify_template_id(tid)?;
        let cands: Vec<(u32, u32)> = self
            .inventory
            .bags
            .get(&bt)
            .map(|m| {
                m.iter()
                    .filter(|(_, it)| self.is_virgin_dup(it, skip_id, tid))
                    .map(|(&gid, it)| (gid, it.item_num))
                    .collect()
            })
            .unwrap_or_default();
        let avail = cands.iter().fold(0u32, |a, &(_, n)| a.saturating_add(n));
        if avail < need {
            return Err(PlayerError::InsufficientItemCount {
                template_id: tid,
                available: u64::from(avail),
                required: u64::from(need),
            });
        }
        let (mut rem, mut delta) = (need, BagDelta::new());
        for (gid, qty) in cands {
            if rem == 0 {
                break;
            }
            let take = rem.min(qty);
            delta.merge(self.remove_item_by_gid_with_delta(gid, take)?.1);
            rem -= take;
        }
        Ok(delta)
    }

    pub fn upgrade_treasure_vnsg2(
        &mut self,
        item_id: u64,
        one_key: bool,
        now_ts: u64,
    ) -> Result<TreasureUpgradeOutcome> {
        let snap =
            self.require_item_class(item_id, ItemClass::Treasure, "upgrade_treasure_vnsg2")?;
        let max_lv = gserver_data::equip_progression::TREASURE_ADVANCE_TABLE.len() as u32;
        let cur_lv = va_u32(&snap, "progress_level", 0);
        if cur_lv >= max_lv {
            return Err(PlayerError::InvalidParameter(
                "treasure_progress_level_max".into(),
            ));
        }

        let first_need_stone = gserver_data::equip_progression::TREASURE_ADVANCE_TABLE
            .get(cur_lv as usize)
            .map_or(10u64, |row| u64::from(row.1));
        let avail_12 = self.inventory.count_by_template(10_012);
        let stone_tid = if avail_12 < first_need_stone
            && self.inventory.count_by_template(10_014) >= first_need_stone
        {
            10_014u32
        } else {
            10_012u32
        };
        let first_dup =
            gserver_data::equip_progression::treasure_advance_cost(cur_lv).map_or(0, |r| r.0);
        let dup_tid = self.resolve_dup_tid(item_id, snap.item_template_id, first_dup);
        let mut avail_stone = self.inventory.count_by_template(stone_tid);
        let mut avail_copper = self.currency(CurrencyType::Copper);
        let mut avail_dups = self.count_unequipped_dups(item_id, dup_tid);
        let step_limit = if one_key { 5u32 } else { 1u32 };

        let (mut steps, mut total_stones, mut total_dups, mut total_copper) =
            (0u32, 0u32, 0u32, 0u64);
        for offset in 0..step_limit {
            let Some((need_dup, need_stone, need_copper)) =
                gserver_data::equip_progression::treasure_advance_cost(cur_lv + offset)
            else {
                break;
            };
            if avail_copper < need_copper {
                if steps == 0 {
                    return Err(PlayerError::InsufficientCurrency {
                        currency: CurrencyType::Copper.vnsg2_key(),
                        available: avail_copper,
                        required: need_copper,
                    });
                }
                break;
            }
            if avail_stone < u64::from(need_stone) {
                if steps == 0 {
                    return Err(PlayerError::InsufficientItemCount {
                        template_id: stone_tid,
                        available: avail_stone,
                        required: u64::from(need_stone),
                    });
                }
                break;
            }
            if avail_dups < need_dup {
                if steps == 0 {
                    return Err(PlayerError::InsufficientItemCount {
                        template_id: dup_tid,
                        available: u64::from(avail_dups),
                        required: u64::from(need_dup),
                    });
                }
                break;
            }
            avail_copper -= need_copper;
            avail_stone -= u64::from(need_stone);
            avail_dups -= need_dup;
            total_copper = total_copper.saturating_add(need_copper);
            total_stones = total_stones.saturating_add(need_stone);
            total_dups = total_dups.saturating_add(need_dup);
            steps += 1;
        }
        if steps == 0 {
            return Err(PlayerError::InvalidParameter(
                "treasure_progress_level_max".into(),
            ));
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
        let progress_level = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let next = (cur_lv + steps).min(max_lv);
            it.va_item_text
                .insert("progress_level".into(), JsonValue::from(next));
            next
        })?;
        Ok(TreasureUpgradeOutcome {
            item_id,
            progress_level,
            copper_spent: total_copper,
            bag_deltas,
        })
    }

    pub fn reinforce_spirit_vnsg2(
        &mut self,
        item_id: u64,
        material_item_ids: &[u64],
        spirit_coin_exp: u64,
        now_ts: u64,
    ) -> Result<SpiritReinforceOutcome> {
        if material_item_ids.is_empty() && spirit_coin_exp == 0 {
            return Err(PlayerError::InvalidParameter(
                "reinforce_spirit_vnsg2 requires material spirits or spirit_coin_exp > 0".into(),
            ));
        }
        let snap = self.require_item_class(item_id, ItemClass::Spirit, "reinforce_spirit_vnsg2")?;
        if va_u32(&snap, "reinforce_level", 1) >= 60 {
            return Err(PlayerError::InvalidParameter("spirit_max_level".into()));
        }

        let (mut mat_gids, mut seen) =
            (Vec::with_capacity(material_item_ids.len()), BTreeSet::new());
        for &mid in material_item_ids {
            if mid == item_id {
                return Err(PlayerError::InvalidParameter(
                    "cannot consume target spirit into itself".into(),
                ));
            }
            let gid = self.resolve_bag_gid_by_id_or_gid(mid)?;
            if !seen.insert(gid) {
                return Err(PlayerError::InvalidParameter(format!(
                    "duplicate spirit material gid={gid}"
                )));
            }
            let mat = self.inventory.get_by_gid(gid).expect("resolved");
            if mat.is_locked() || self.formation.is_item_equipped(mat.item_id) {
                return Err(PlayerError::ResourceLockedOrDeployed(format!(
                    "spirit material item_id={} is locked or equipped",
                    mat.item_id
                )));
            }
            mat_gids.push(gid);
        }

        if spirit_coin_exp > 0 {
            self.consume_currency(CurrencyType::SpiritCoin, spirit_coin_exp, now_ts)?;
        }
        let (mut bag_deltas, mut exp_gain) = (
            BagDelta::new(),
            u32::try_from(spirit_coin_exp).unwrap_or(u32::MAX),
        );
        for gid in mat_gids {
            let mat = self.inventory.get_by_gid(gid).cloned().expect("verified");
            exp_gain = exp_gain.saturating_add(va_u32(&mat, "total_exp", 0) + 300);
            bag_deltas.merge(self.remove_item_by_gid_with_delta(gid, 1)?.1);
        }

        let (level, exp, total_exp) =
            self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
                let mut lv = va_u32(it, "reinforce_level", 1);
                let prev_total = va_u32(it, "total_exp", 0)
                    .max(va_u32(it, "reinforce_exp", 0))
                    .max(lv.saturating_sub(1).saturating_mul(300));
                let total = prev_total.saturating_add(exp_gain);
                while lv < 60 && total >= lv.saturating_mul(300) {
                    lv += 1;
                }
                it.va_item_text
                    .insert("reinforce_level".into(), JsonValue::from(lv));
                it.va_item_text
                    .insert("reinforce_exp".into(), JsonValue::from(total));
                it.va_item_text
                    .insert("total_exp".into(), JsonValue::from(total));
                (lv, total, total)
            })?;
        Ok(SpiritReinforceOutcome {
            item_id,
            level,
            exp,
            total_exp,
            bag_deltas,
        })
    }

    pub fn upgrade_spirit_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::Spirit, "upgrade_spirit_vnsg2")?;
        let cur_p = va_u32(&snap, "progress_level", 0);
        if cur_p >= 50 {
            return Err(PlayerError::InvalidParameter("spirit_progress_max".into()));
        }
        let copper_cost = u64::from(cur_p + 1) * 5_000;
        self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
        let mut bag_deltas = BagDelta::new();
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
            .map_or(5, |r| r.quality);
        let cur_p = va_u32(&snap, "progress_level", 0);
        let Some((first_dup, first_stone, first_copper)) =
            gserver_data::equip_progression::awake_progress_cost(quality, cur_p)
        else {
            return Err(PlayerError::InvalidParameter("awake_progress_max".into()));
        };

        let stone_tid = 10_014u32;
        let dup_tid = self.resolve_dup_tid(item_id, snap.item_template_id, first_dup);
        let mut avail_stone = self.inventory.count_by_template(stone_tid);
        let mut avail_copper = self.currency(CurrencyType::Copper);
        let mut avail_dups = self.count_unequipped_dups(item_id, dup_tid);
        let mut avail_awake_coin = self.currency(CurrencyType::AwakeArmCoin);
        let step_limit = if one_key { 10u32 } else { 1u32 };

        let (mut steps, mut total_stones, mut total_dups, mut total_copper, mut total_awake_coin) =
            (0u32, 0u32, 0u32, 0u64, 0u64);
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
            if avail_stone >= u64::from(need_stone) && avail_dups >= need_dup {
                avail_copper -= need_copper;
                avail_stone -= u64::from(need_stone);
                avail_dups -= need_dup;
                total_copper = total_copper.saturating_add(need_copper);
                total_stones = total_stones.saturating_add(need_stone);
                total_dups = total_dups.saturating_add(need_dup);
                steps += 1;
            } else if avail_awake_coin >= 100 {
                avail_copper -= need_copper;
                avail_awake_coin -= 100;
                total_copper = total_copper.saturating_add(need_copper);
                total_awake_coin = total_awake_coin.saturating_add(100);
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
                        available: u64::from(avail_dups),
                        required: u64::from(first_dup),
                    });
                }
                break;
            }
        }

        if total_copper > 0 {
            self.consume_currency(CurrencyType::Copper, total_copper, now_ts)?;
        }
        if total_awake_coin > 0 {
            self.consume_currency(CurrencyType::AwakeArmCoin, total_awake_coin, now_ts)?;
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

fn arm_refine_total_exp(quality: u8, lv: u32) -> u32 {
    let mut sum = 0u32;
    for step in 0..lv.min(100) {
        sum = sum.saturating_add(arm_refine_need_exp(quality, step));
    }
    sum
}

fn arm_refine_need_exp(quality: u8, lv: u32) -> u32 {
    const TABLE_ORANGE: [u32; 10] = [70, 110, 180, 220, 280, 340, 380, 450, 480, 530];
    const TABLE_PURPLE: [u32; 10] = [40, 80, 120, 180, 240, 300, 340, 380, 400, 440];
    const TABLE_BLUE: [u32; 10] = [30, 60, 90, 150, 180, 220, 240, 270, 300, 330];
    let (table, step) = if quality >= 5 {
        (&TABLE_ORANGE, 50u32)
    } else if quality == 4 {
        (&TABLE_PURPLE, 40u32)
    } else {
        (&TABLE_BLUE, 30u32)
    };
    table
        .get(lv as usize)
        .copied()
        .unwrap_or_else(|| table[9].saturating_add(lv.saturating_sub(9).saturating_mul(step)))
}
