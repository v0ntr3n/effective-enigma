use std::collections::{BTreeMap, BTreeSet};

use crate::bag::{classify_template_id, default_va_item_text, BagDelta, BagItem, BagType, ItemClass};
use crate::error::{PlayerError, Result};
use crate::formation::EquipSlotType;
use crate::json::{jobj, JsonValue};
use crate::models::{is_authentic_item_pill_tid, pill_config_cost_items, CurrencyType, PlayerProfile};
use crate::treasure_exp::{
    treasure_level_for_total_exp, treasure_provide_exp_and_copper, treasure_total_exp_for_level,
};

use super::{
    build_refinery_reward_views, default_sell_copper_per_unit, split_exp_into_pills, va_u32, va_u64,
};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum RefineryDecomposeKind {
    Heroes, Arm, Treasure, Awake, Pet, Spirit, GodArm, GodAnimal, Brochures, YanWu, ResolveSpirit, SoulSkill,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum RefineryRebornKind {
    Hero, OrangeHero, Arm, Treasure, Awake, Spirit, Pet, GodArm, GodAnimal, TopAnimal,
    Brochure, CounsellorEquip, SoulStone, SoulJade, Rune, HeroPill, Dress, SoulSkill,
}

#[derive(Clone, Debug, PartialEq)]
pub struct RefineryOutcome {
    pub gold_spent: u64,
    pub reward_currencies: BTreeMap<CurrencyType, u64>,
    pub reward_items: BTreeMap<u32, u32>,
    pub reward_dict: JsonValue,
    pub reward_triplets: JsonValue,
    pub removed_hids: Vec<u64>,
    pub reset_hid: Option<u64>,
    pub reset_item_id: Option<u64>,
    pub bag_deltas: BagDelta,
}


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
    pub fn refinery_decompose(
        &mut self,
        kind: RefineryDecomposeKind,
        target_ids: &[u64],
        preview_only: bool,
        now_ts: u64,
    ) -> Result<RefineryOutcome> {
        if target_ids.is_empty() {
            return Err(PlayerError::InvalidParameter("refinery_decompose requires at least one target".into()));
        }
        let mut seen = BTreeSet::new();
        for &id in target_ids {
            if !seen.insert(id) {
                return Err(PlayerError::InvalidParameter(format!("duplicate target id={id} in refinery_decompose")));
            }
        }

        let (mut reward_currencies, mut reward_items) = (BTreeMap::new(), BTreeMap::new());
        let (mut removed_hids, mut bag_deltas) = (Vec::new(), BagDelta::new());

        if kind == RefineryDecomposeKind::Heroes {
            for &hid in target_ids {
                let hero = self.validate_hero_removable(hid)?;
                let base_soul = match gserver_data::hero_by_htid(hero.htid).map_or(4, |h| h.init_quality) {
                    6..=u8::MAX => 5_000u64, 5 => 2_500, 4 => 1_000, _ => 250,
                };
                *reward_currencies.entry(CurrencyType::HeroSoul).or_insert(0) += base_soul + u64::from(hero.evolve_level) * (base_soul / 2);
                if hero.level > 1 || hero.exp > 0 {
                    let invested_exp = u64::from(hero.level - 1) * 1_000 + hero.exp;
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(hero.level - 1) * 1_000;
                    for (pill_tid, cnt) in split_exp_into_pills(invested_exp) {
                        *reward_items.entry(pill_tid).or_insert(0) += cnt;
                    }
                }
                if hero.evolve_level > 0 {
                    *reward_items.entry(10_010).or_insert(0) += hero.evolve_level * 50;
                }
                if hero.awake_rank > 0 || hero.awake_level > 0 {
                    *reward_currencies.entry(CurrencyType::AwakeArmCoin).or_insert(0) += u64::from(hero.awake_rank * 500 + hero.awake_level * 100);
                }
                removed_hids.push(hid);
            }
            if !preview_only {
                for &hid in &removed_hids { self.heroes.remove(&hid); }
            }
        } else {
            let mut gids = Vec::with_capacity(target_ids.len());
            for &raw_id in target_ids {
                let gid = self.resolve_bag_gid_by_id_or_gid(raw_id)?;
                if gids.contains(&gid) { continue; }
                let item = self.inventory.get_by_gid(gid).expect("resolved");
                if item.is_locked() || self.formation.is_item_equipped(item.item_id) {
                    return Err(PlayerError::ResourceLockedOrDeployed(format!("item item_id={} is locked or equipped", item.item_id)));
                }
                let (class, _) = classify_template_id(item.item_template_id)?;
                let ok = match kind {
                    RefineryDecomposeKind::Arm => class == ItemClass::Arm,
                    RefineryDecomposeKind::Treasure => class == ItemClass::Treasure,
                    RefineryDecomposeKind::Awake => class == ItemClass::Awake,
                    RefineryDecomposeKind::Pet => class == ItemClass::Pet,
                    RefineryDecomposeKind::Spirit | RefineryDecomposeKind::ResolveSpirit => class == ItemClass::Spirit,
                    RefineryDecomposeKind::GodArm => class == ItemClass::GodArm,
                    RefineryDecomposeKind::GodAnimal => matches!(class, ItemClass::GodAnimal | ItemClass::TopAnimal),
                    RefineryDecomposeKind::Brochures => class == ItemClass::Brochure,
                    RefineryDecomposeKind::YanWu => class == ItemClass::YanWu,
                    RefineryDecomposeKind::SoulSkill => class == ItemClass::SoulSkill,
                    RefineryDecomposeKind::Heroes => false,
                };
                if !ok {
                    return Err(PlayerError::InvalidParameter(format!("item tid={} ({class:?}) does not match decompose kind {kind:?}", item.item_template_id)));
                }
                gids.push(gid);
            }
            for gid in gids {
                let item = self.inventory.get_by_gid(gid).cloned().expect("verified");
                self.accumulate_item_refund(&item, true, &mut reward_currencies, &mut reward_items);
                if !preview_only {
                    bag_deltas.merge(self.remove_item_by_gid_with_delta(gid, item.item_num)?.1);
                }
            }
        }

        if !preview_only {
            self.apply_refinery_grants(&reward_currencies, &reward_items, &mut bag_deltas, now_ts)?;
        }
        let (reward_dict, reward_triplets) = build_refinery_reward_views(&reward_currencies, &reward_items);
        Ok(RefineryOutcome { gold_spent: 0, reward_currencies, reward_items, reward_dict, reward_triplets, removed_hids, reset_hid: None, reset_item_id: None, bag_deltas })
    }

    pub fn refinery_reborn(
        &mut self,
        kind: RefineryRebornKind,
        target_id: u64,
        keep_destiny: Option<bool>,
        preview_only: bool,
        now_ts: u64,
    ) -> Result<RefineryOutcome> {
        const REBORN_GOLD_COST: u64 = 50;
        let reborn_gold_cost = if self.is_tm_profile() { 0 } else { REBORN_GOLD_COST };
        if !preview_only && reborn_gold_cost > 0 && self.currency(CurrencyType::Gold) < reborn_gold_cost {
            return Err(PlayerError::InsufficientCurrency { currency: CurrencyType::Gold.vnsg2_key(), available: self.currency(CurrencyType::Gold), required: reborn_gold_cost });
        }

        let (mut reward_currencies, mut reward_items) = (BTreeMap::new(), BTreeMap::new());
        let (mut reset_hid, mut reset_item_id, mut bag_deltas) = (None, None, BagDelta::new());

        match kind {
            RefineryRebornKind::Hero | RefineryRebornKind::OrangeHero => {
                let hero = self.validate_hero_removable(target_id)?;
                let preserve_dest = keep_destiny.unwrap_or(false);
                let quality_tiers = hero.gold_rank + hero.gold_level
                    + hero.dark_gold_rank + hero.dark_gold_level
                    + hero.purple_gold_rank + hero.purple_gold_level
                    + hero.color_gold_rank + hero.color_gold_level
                    + hero.nirvana_gold_rank + hero.nirvana_gold_level
                    + hero.gild_gold_rank + hero.gild_gold_level
                    + hero.iron_gold_rank + hero.iron_gold_level;
                if !(hero.level > 1 || hero.exp > 0 || hero.evolve_level > 0 || hero.upgrade_level > 0
                    || hero.awake_rank > 0 || hero.awake_level > 0 || hero.hero_star_level > 1
                    || quality_tiers > 0 || (!preserve_dest && hero.destiny > 0))
                {
                    return Err(PlayerError::InvalidParameter(format!("hero hid={target_id} is already Lv.1 with zero invested resources")));
                }
                if hero.level > 1 || hero.exp > 0 {
                    let invested_exp = u64::from(hero.level - 1) * 1_000 + hero.exp;
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(hero.level - 1) * 1_000;
                    for (pill_tid, cnt) in split_exp_into_pills(invested_exp) {
                        *reward_items.entry(pill_tid).or_insert(0) += cnt;
                    }
                }
                if hero.evolve_level > 0 {
                    *reward_items.entry(10_010).or_insert(0) += hero.evolve_level * 50;
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(hero.evolve_level) * 10_000;
                    if hero.evolve_level >= 4 && (100..10_000).contains(&hero.htid) {
                        let frag_tid = 50_000 + (hero.htid % 10_000);
                        if classify_template_id(frag_tid).is_ok() {
                            let per_copy = gserver_data::hero_by_htid(hero.htid).map_or(80, |h| u32::from(h.fragment_count));
                            *reward_items.entry(frag_tid).or_insert(0) += (hero.evolve_level - 3) * per_copy;
                        }
                    }
                }
                if hero.upgrade_level > 0 {
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(hero.upgrade_level) * 20_000;
                }
                if hero.awake_rank > 0 || hero.awake_level > 0 {
                    *reward_currencies.entry(CurrencyType::AwakeArmCoin).or_insert(0) += u64::from(hero.awake_rank * 500 + hero.awake_level * 100);
                }
                if !preserve_dest && hero.destiny > 0 {
                    *reward_items.entry(10_015).or_insert(0) += hero.destiny * 10;
                }
                if quality_tiers > 0 {
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(quality_tiers) * 25_000;
                    *reward_items.entry(10_010).or_insert(0) += quality_tiers * 20;
                }
                if !preview_only {
                    if reborn_gold_cost > 0 {
                        self.consume_currency(CurrencyType::Gold, reborn_gold_cost, now_ts)?;
                    }
                    let h = self.heroes.get_mut(&target_id).ok_or(PlayerError::HeroNotFound(target_id))?;
                    (h.level, h.exp, h.evolve_level, h.upgrade_level, h.awake_rank, h.awake_level, h.hero_star_level, h.hero_star_pos) = (1, 0, 0, 0, 0, 0, 1, 0);
                    (h.gold_rank, h.gold_level, h.dark_gold_rank, h.dark_gold_level) = (0, 0, 0, 0);
                    (h.purple_gold_rank, h.purple_gold_level, h.color_gold_rank, h.color_gold_level) = (0, 0, 0, 0);
                    (h.nirvana_gold_rank, h.nirvana_gold_level, h.gild_gold_rank, h.gild_gold_level) = (0, 0, 0, 0);
                    (h.iron_gold_rank, h.iron_gold_level) = (0, 0);
                    if !preserve_dest { h.destiny = 0; }
                }
                reset_hid = Some(target_id);
            }
            RefineryRebornKind::HeroPill => {
                let hero = self.heroes.get(&target_id).ok_or(PlayerError::HeroNotFound(target_id))?;
                let (norm_rank, norm_level, cur_cfg_id, _, cur_pill_map) = hero.normalized_pill_view();
                let level_steps = if norm_rank >= 7 { 35 } else { norm_rank * 5 + norm_level };
                let pill_cnt = level_steps + (cur_pill_map.len() as u32);
                if pill_cnt == 0 {
                    return Err(PlayerError::InvalidParameter("hero has no inlaid pills to reborn".into()));
                }
                if level_steps > 0 {
                    *reward_items.entry(1_200_101).or_insert(0) += level_steps;
                }
                let cur_costs = pill_config_cost_items(cur_cfg_id);
                for (pos_str, val) in &cur_pill_map {
                    let pos = pos_str.parse::<usize>().unwrap_or(1).clamp(1, cur_costs.len());
                    let fallback_tid = cur_costs[pos - 1].0;
                    let pill_tid = val
                        .as_u64()
                        .and_then(|v| u32::try_from(v).ok())
                        .filter(|&t| is_authentic_item_pill_tid(t))
                        .unwrap_or(fallback_tid);
                    *reward_items.entry(pill_tid).or_insert(0) += 1;
                }
                *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(pill_cnt) * 5_000;
                if !preview_only {
                    if reborn_gold_cost > 0 {
                        self.consume_currency(CurrencyType::Gold, reborn_gold_cost, now_ts)?;
                    }
                    let h = self.heroes.get_mut(&target_id).ok_or(PlayerError::HeroNotFound(target_id))?;
                    (h.hero_pill_rank, h.hero_pill_level) = (0, 0);
                    h.va_inlay.clear();
                }
                reset_hid = Some(target_id);
            }
            RefineryRebornKind::Dress => {
                if let Ok(gid) = self.resolve_bag_gid_by_id_or_gid(target_id) {
                    let item = self.inventory.get_by_gid(gid).cloned().expect("resolved");
                    let lv = item.va_item_text.get("dress_level").or_else(|| item.va_item_text.get("reinforce_level")).and_then(JsonValue::as_u64).unwrap_or(1) as u32;
                    if lv <= 1 { return Err(PlayerError::InvalidParameter("dress item is already Lv.1".into())); }
                    *reward_items.entry(10_015).or_insert(0) += (lv - 1) * 5;
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(lv - 1) * 10_000;
                    if !preview_only {
                        if reborn_gold_cost > 0 {
                            self.consume_currency(CurrencyType::Gold, reborn_gold_cost, now_ts)?;
                        }
                        if let Some(it) = self.inventory.get_mut_by_gid(gid) {
                            it.va_item_text = default_va_item_text(ItemClass::Dress);
                            bag_deltas.record_item(it.clone());
                            reset_item_id = Some(it.item_id);
                        }
                    }
                } else {
                    let fid = u32::try_from(target_id).map_err(|_| PlayerError::ItemNotFound(format!("dress id={target_id} not found")))?;
                    let lv = self.dress_info.get(&fid).copied().ok_or_else(|| PlayerError::ItemNotFound(format!("dress {fid} not in dress_info")))?;
                    if lv <= 1 { return Err(PlayerError::InvalidParameter("dress is already Lv.1".into())); }
                    *reward_items.entry(10_015).or_insert(0) += (lv - 1) * 5;
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(lv - 1) * 10_000;
                    if !preview_only {
                        if reborn_gold_cost > 0 {
                            self.consume_currency(CurrencyType::Gold, reborn_gold_cost, now_ts)?;
                        }
                        self.dress_info.insert(fid, 1); self.recalculate_fight_force();
                    }
                }
            }
            RefineryRebornKind::Rune => {
                let item = self.peek_item_anywhere(target_id).map(|(it, _)| it).or_else(|_| {
                    let gid = self.resolve_bag_gid_by_id_or_gid(target_id)?;
                    self.inventory.get_by_gid(gid).cloned().ok_or_else(|| PlayerError::ItemNotFound(format!("gid={gid} missing")))
                })?;
                let rune_val = va_u32(&item, "rune_id", 0).max(va_u32(&item, "runeId", 0));
                if rune_val == 0 {
                    return Err(PlayerError::InvalidParameter(format!("item item_id={} has no rune to reborn", item.item_id)));
                }
                let rune_tier = if rune_val >= 1_000_000 { (rune_val % 100).max(1) } else { rune_val };
                *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += u64::from(rune_tier) * 5_000;
                reset_item_id = Some(item.item_id);
                if !preview_only {
                    if reborn_gold_cost > 0 {
                        self.consume_currency(CurrencyType::Gold, reborn_gold_cost, now_ts)?;
                    }
                    self.mutate_item_and_finish(item.item_id, &mut bag_deltas, |it| {
                        it.va_item_text.insert("rune_id".into(), JsonValue::from(0));
                        it.va_item_text.insert("runeId".into(), JsonValue::from(0));
                    })?;
                }
            }
            _ => {
                let gid = self.resolve_bag_gid_by_id_or_gid(target_id)?;
                let item = self.inventory.get_by_gid(gid).cloned().ok_or_else(|| PlayerError::ItemNotFound(format!("gid={gid} missing")))?;
                if item.is_locked() || self.formation.is_item_equipped(item.item_id) {
                    return Err(PlayerError::ResourceLockedOrDeployed(format!("item item_id={} is locked or equipped", item.item_id)));
                }
                let (class, _) = classify_template_id(item.item_template_id)?;
                self.accumulate_item_refund(&item, false, &mut reward_currencies, &mut reward_items);
                if reward_currencies.is_empty() && reward_items.is_empty() {
                    return Err(PlayerError::InvalidParameter(format!("item item_id={} is already at base level with zero invested resources", item.item_id)));
                }
                reset_item_id = Some(item.item_id);
                if !preview_only {
                    if reborn_gold_cost > 0 {
                        self.consume_currency(CurrencyType::Gold, reborn_gold_cost, now_ts)?;
                    }
                    if let Some(it) = self.inventory.get_mut_by_gid(gid) {
                        let mut fresh_va = default_va_item_text(class);
                        if class == ItemClass::GodArm {
                            for keep_key in [
                                "quality_gold_rank", "quality_gold_level",
                                "quality_red_rank", "quality_red_level",
                                "break_level", "godArm_lock",
                                "godArm_real_wash", "godArm_real_wash_count",
                                "gold_rank", "gold_level", "dark_gold_rank", "dark_gold_level",
                                "purple_gold_rank", "purple_gold_level", "color_gold_rank", "color_gold_level",
                                "nirvana_gold_rank", "nirvana_gold_level", "gild_gold_rank", "gild_gold_level",
                                "iron_gold_rank", "iron_gold_level",
                            ] {
                                if let Some(val) = it.va_item_text.get(keep_key).cloned() {
                                    fresh_va.insert(keep_key.into(), val);
                                }
                            }
                        }
                        it.va_item_text = fresh_va;
                        bag_deltas.record_item(it.clone());
                    }
                }
            }
        }

        let gold_spent = if preview_only { 0 } else { reborn_gold_cost };
        if !preview_only {
            self.apply_refinery_grants(&reward_currencies, &reward_items, &mut bag_deltas, now_ts)?;
        }
        let (reward_dict, reward_triplets) = build_refinery_reward_views(&reward_currencies, &reward_items);
        Ok(RefineryOutcome { gold_spent, reward_currencies, reward_items, reward_dict, reward_triplets, removed_hids: Vec::new(), reset_hid, reset_item_id, bag_deltas })
    }

    fn accumulate_item_refund(
        &self,
        item: &BagItem,
        include_base_melt_value: bool,
        currencies: &mut BTreeMap<CurrencyType, u64>,
        items: &mut BTreeMap<u32, u32>,
    ) {
        let Ok((class, _)) = classify_template_id(item.item_template_id) else { return; };
        let reinf_lv = va_u32(item, "reinforce_level", 1);
        let reinf_cost = item.va_item_text.get("reinforce_cost").and_then(JsonValue::as_u64)
            .unwrap_or_else(|| u64::from(reinf_lv.saturating_sub(1)) * 2_000);
        let prog_lv = va_u32(item, "progress_level", 0);
        let prog_exp = va_u32(item, "progress_exp", 0);
        let up_lv = va_u32(item, "upgrade_level", 0);
        let star_lv = va_u32(item, "star_level", 0);
        let total_exp = va_u64(item, "total_exp", 0);

        if reinf_cost > 0 { *currencies.entry(CurrencyType::Copper).or_insert(0) += reinf_cost; }
        let mut add_cur = |ct: CurrencyType, amt: u64| {
            if amt > 0 { *currencies.entry(ct).or_insert(0) += amt; }
        };

        match class {
            ItemClass::Arm => {
                if include_base_melt_value {
                    add_cur(CurrencyType::Copper, default_sell_copper_per_unit(item.item_template_id, class));
                    *items.entry(10_012).or_insert(0) += 2;
                }
                if prog_lv > 0 || prog_exp > 0 {
                    let refund_stones = if prog_exp > 0 {
                        (prog_exp / 25).max(1)
                    } else {
                        prog_lv * 5
                    };
                    *items.entry(10_012).or_insert(0) += refund_stones;
                }
                add_cur(CurrencyType::Copper, u64::from(star_lv) * 10_000);
                let rune_val = va_u32(item, "rune_id", 0).max(va_u32(item, "runeId", 0));
                if rune_val > 0 {
                    let rune_tier = if rune_val >= 1_000_000 { (rune_val % 100).max(1) } else { rune_val };
                    add_cur(CurrencyType::Copper, u64::from(rune_tier) * 5_000);
                }
            }
            ItemClass::Treasure => {
                if include_base_melt_value { add_cur(CurrencyType::Copper, 15_000); }
                let reinf_exp = va_u64(item, "reinforce_exp", 0);
                if reinf_lv > 1 || reinf_exp > 0 {
                    add_cur(CurrencyType::Copper, u64::from(reinf_lv.saturating_sub(1)) * 5_000 + reinf_exp * 10);
                }
                if prog_lv > 0 { *items.entry(10_014).or_insert(0) += prog_lv * 10; }
            }
            ItemClass::Awake => {
                if include_base_melt_value { add_cur(CurrencyType::AwakeArmCoin, 500); }
                if reinf_lv > 1 || prog_lv > 0 {
                    add_cur(CurrencyType::AwakeArmCoin, u64::from(reinf_lv.saturating_sub(1)) * 100 + u64::from(prog_lv) * 300);
                    if prog_lv > 0 { *items.entry(10_015).or_insert(0) += prog_lv * 5; }
                }
            }
            ItemClass::Pet => {
                if include_base_melt_value { add_cur(CurrencyType::PetCoin, 500); }
                let pet_exp = va_u64(item, "reinforce_exp", 0).max(va_u64(item, "exp", 0));
                let exp_steps = if reinf_lv <= 1 && pet_exp > 0 { (pet_exp / 100).max(1) } else { u64::from(reinf_lv.saturating_sub(1)) };
                add_cur(CurrencyType::PetCoin, exp_steps * 100 + u64::from(prog_lv.saturating_sub(1)) * 300);
            }
            ItemClass::Spirit => {
                if include_base_melt_value { add_cur(CurrencyType::SpiritCoin, 200); }
                add_cur(CurrencyType::SpiritCoin, total_exp.max(u64::from(reinf_lv.saturating_sub(1)) * 250) + u64::from(prog_lv) * 500);
            }
            ItemClass::GodArm => {
                if include_base_melt_value { add_cur(CurrencyType::GodarmCoin, 500); }
                add_cur(CurrencyType::GodarmCoin, u64::from(up_lv) * 150 + u64::from(prog_lv) * 400);
                if let Some(cost_obj) = item.va_item_text.get("godArm_wash_cost").and_then(JsonValue::as_object) {
                    for (k, v) in cost_obj {
                        if let (Ok(tid), Some(cnt)) = (k.parse::<u32>(), v.as_u64()) {
                            let c = cnt.min(u64::from(u32::MAX)) as u32;
                            if c > 0 {
                                *items.entry(tid).or_insert(0) += c;
                            }
                        }
                    }
                }
            }
            ItemClass::GodAnimal | ItemClass::TopAnimal => {
                if include_base_melt_value { add_cur(CurrencyType::GodanimalCoin, 500); }
                let ga_exp = va_u64(item, "reinforce_exp", 0).max(va_u64(item, "exp", 0));
                let exp_steps = if reinf_lv <= 1 && ga_exp > 0 { (ga_exp / 100).max(1) } else { u64::from(reinf_lv.saturating_sub(1)) };
                add_cur(CurrencyType::GodanimalCoin, exp_steps * 150 + u64::from(prog_lv + star_lv) * 400);
            }
            ItemClass::Brochure => {
                if include_base_melt_value { add_cur(CurrencyType::BrochureCoin, 300); }
                add_cur(CurrencyType::BrochureCoin, u64::from(reinf_lv + prog_lv) * 200);
            }
            ItemClass::SoulStone | ItemClass::SoulJade => {
                let wash_num = va_u64(item, "wash_num", 0);
                if reinf_lv > 1 || prog_lv > 0 || up_lv > 0 || star_lv > 0 || wash_num > 0 {
                    add_cur(CurrencyType::Copper, u64::from(reinf_lv.saturating_sub(1) + prog_lv + up_lv + star_lv) * 20_000);
                    add_cur(CurrencyType::HunshixilianCoin, wash_num * 30 + u64::from(prog_lv + up_lv) * 20);
                }
            }
            _ => {
                if include_base_melt_value { add_cur(CurrencyType::Copper, 5_000); }
                add_cur(CurrencyType::Copper, u64::from(reinf_lv.saturating_sub(1) + prog_lv + up_lv + star_lv) * 5_000);
            }
        }
    }

    fn equip_subslot_by_gid_no_recalc(
        &mut self,
        is_spirit: bool,
        squad_slot: u8,
        sub_slot: u8,
        gid: u32,
    ) -> Result<(Option<BagItem>, BagDelta)> {
        let item = self.inventory.get_by_gid(gid).cloned().ok_or_else(|| PlayerError::ItemNotFound(format!("no item at gid={gid}")))?;
        if is_spirit {
            if classify_template_id(item.item_template_id)?.0 != ItemClass::Spirit {
                return Err(PlayerError::EquipTypeMismatch { slot_type: sub_slot, item_template_id: item.item_template_id });
            }
        } else {
            EquipSlotType::from_u8(sub_slot)?.validate_item(item.item_template_id)?;
        }
        let (_, mut delta) = self.remove_item_by_gid_with_delta(gid, 1)?;
        let mut eq = item;
        (eq.item_num, eq.gid) = (1, 0);
        let prev = if is_spirit {
            self.formation.spirit.entry(squad_slot).or_default().insert(sub_slot, eq)
        } else {
            self.formation.arming.entry(squad_slot).or_default().insert(sub_slot, eq)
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

    fn unequip_subslot(&mut self, is_spirit: bool, squad_slot: u8, sub_slot: u8) -> Result<(BagItem, BagDelta)> {
        let map = if is_spirit { &self.formation.spirit } else { &self.formation.arming };
        let item = map.get(&squad_slot).and_then(|m| m.get(&sub_slot)).cloned().ok_or_else(|| {
            PlayerError::ItemNotFound(format!("no item equipped at ({squad_slot}, {sub_slot})"))
        })?;
        let bag_item = self.inventory.insert_instance(item)?;
        let map_mut = if is_spirit { &mut self.formation.spirit } else { &mut self.formation.arming };
        if let Some(m) = map_mut.get_mut(&squad_slot) { m.remove(&sub_slot); }
        let mut delta = BagDelta::new();
        delta.record_item(bag_item.clone());
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((bag_item, delta))
    }

    fn transfer_subslot(&mut self, is_spirit: bool, from_slot: u8, to_slot: u8, from_pos: u8, to_pos: u8) -> Result<()> {
        if from_slot == to_slot && from_pos == to_pos { return Ok(()); }
        let map = if is_spirit { &mut self.formation.spirit } else { &mut self.formation.arming };
        let a = map.get_mut(&from_slot).and_then(|m| m.remove(&from_pos))
            .ok_or_else(|| PlayerError::ItemNotFound(format!("no item at ({from_slot}, {from_pos})")))?;
        let b = map.get_mut(&to_slot).and_then(|m| m.remove(&to_pos));
        map.entry(to_slot).or_default().insert(to_pos, a);
        if let Some(swapped) = b { map.entry(from_slot).or_default().insert(from_pos, swapped); }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(())
    }

    pub fn add_arming(&mut self, squad_slot: u8, equip_slot: EquipSlotType, item_id_or_gid: u64) -> Result<(Option<u64>, BagDelta)> {
        if !(1..=6).contains(&squad_slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("squad slot must be in 1..=6, got {squad_slot}")));
        }
        let gid = self.resolve_bag_gid_by_id_or_gid(item_id_or_gid)?;
        let (ret, delta) = self.equip_subslot_by_gid(false, squad_slot, equip_slot as u8, gid)?;
        Ok((ret.map(|it| it.item_id), delta))
    }

    pub fn add_multi_arming(&mut self, squad_slot: u8, equips: &[(EquipSlotType, u64)]) -> Result<(Vec<Option<u64>>, BagDelta)> {
        if !(1..=6).contains(&squad_slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("squad slot must be in 1..=6, got {squad_slot}")));
        }
        let (mut prev_ids, mut total_delta) = (Vec::with_capacity(equips.len()), BagDelta::new());
        for &(slot_type, item_id_or_gid) in equips {
            let gid = self.resolve_bag_gid_by_id_or_gid(item_id_or_gid)?;
            let (ret, d) = self.equip_subslot_by_gid_no_recalc(false, squad_slot, slot_type as u8, gid)?;
            prev_ids.push(ret.map(|it| it.item_id));
            total_delta.merge(d);
        }
        if !equips.is_empty() {
            self.recalculate_fight_force();
            self.bump_revision();
        }
        Ok((prev_ids, total_delta))
    }

    pub fn remove_arming(&mut self, squad_slot: u8, equip_slot: EquipSlotType) -> Result<(BagItem, BagDelta)> {
        if !(1..=6).contains(&squad_slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("squad slot must be in 1..=6, got {squad_slot}")));
        }
        self.unequip_subslot(false, squad_slot, equip_slot as u8)
    }

    pub fn transfer_arming(&mut self, from_slot: u8, to_slot: u8, equip_slot: EquipSlotType) -> Result<()> {
        if !(1..=6).contains(&from_slot) || !(1..=6).contains(&to_slot) {
            return Err(PlayerError::InvalidFormationSlot("squad slots must be in 1..=6".into()));
        }
        self.transfer_subslot(false, from_slot, to_slot, equip_slot as u8, equip_slot as u8)
    }

    pub fn equip_item(&mut self, squad_slot: u8, equip_slot: EquipSlotType, bag_gid: u32) -> Result<Option<BagItem>> {
        if !(1..=6).contains(&squad_slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("squad slot must be in 1..=6, got {squad_slot}")));
        }
        Ok(self.equip_subslot_by_gid(false, squad_slot, equip_slot as u8, bag_gid)?.0)
    }

    pub fn unequip_item(&mut self, squad_slot: u8, equip_slot: EquipSlotType) -> Result<BagItem> {
        Ok(self.remove_arming(squad_slot, equip_slot)?.0)
    }

    pub fn add_spirit(&mut self, squad_slot: u8, spirit_pos: u8, item_id_or_gid: u64) -> Result<(Option<u64>, BagDelta)> {
        if !(1..=6).contains(&squad_slot) || !(1..=8).contains(&spirit_pos) {
            return Err(PlayerError::InvalidFormationSlot(format!("invalid spirit slot ({squad_slot}, {spirit_pos})")));
        }
        let gid = self.resolve_bag_gid_by_id_or_gid(item_id_or_gid)?;
        let (ret, delta) = self.equip_subslot_by_gid(true, squad_slot, spirit_pos, gid)?;
        Ok((ret.map(|it| it.item_id), delta))
    }

    pub fn add_multi_spirit(&mut self, squad_slot: u8, spirits: &[(u8, u64)]) -> Result<(Vec<Option<u64>>, BagDelta)> {
        if !(1..=6).contains(&squad_slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("squad slot must be in 1..=6, got {squad_slot}")));
        }
        let (mut prev_ids, mut total_delta) = (Vec::with_capacity(spirits.len()), BagDelta::new());
        for &(pos, id_or_gid) in spirits {
            if !(1..=8).contains(&pos) {
                return Err(PlayerError::InvalidFormationSlot(format!("invalid spirit slot ({squad_slot}, {pos})")));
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
            return Err(PlayerError::InvalidFormationSlot(format!("invalid spirit slot ({squad_slot}, {spirit_pos})")));
        }
        self.unequip_subslot(true, squad_slot, spirit_pos)
    }

    pub fn transfer_spirit(&mut self, from_slot: u8, to_slot: u8, from_pos: u8, to_pos: u8) -> Result<()> {
        if !(1..=6).contains(&from_slot) || !(1..=6).contains(&to_slot) || !(1..=8).contains(&from_pos) || !(1..=8).contains(&to_pos) {
            return Err(PlayerError::InvalidFormationSlot("invalid spirit transfer coordinates".into()));
        }
        self.transfer_subslot(true, from_slot, to_slot, from_pos, to_pos)
    }

    fn equip_animal_slot(&mut self, is_top: bool, label: &str, expected: ItemClass, slot: u8, item_id_or_gid: u64) -> Result<(Option<u64>, BagDelta)> {
        if !(1..=6).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("{label} slot must be in 1..=6, got {slot}")));
        }
        let gid = self.resolve_bag_gid_by_id_or_gid(item_id_or_gid)?;
        let item = self.inventory.get_by_gid(gid).cloned().expect("resolved");
        if classify_template_id(item.item_template_id)?.0 != expected {
            return Err(PlayerError::EquipTypeMismatch { slot_type: slot, item_template_id: item.item_template_id });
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

    fn unequip_animal_slot(&mut self, is_top: bool, label: &str, slot: u8) -> Result<(BagItem, BagDelta)> {
        if !(1..=6).contains(&slot) {
            return Err(PlayerError::InvalidFormationSlot(format!("{label} slot must be in 1..=6, got {slot}")));
        }
        let map = if is_top { &self.formation.topanimal } else { &self.formation.godanimal };
        let item = map.get(&slot).and_then(Clone::clone).ok_or_else(|| PlayerError::ItemNotFound(format!("no {label} equipped in slot {slot}")))?;
        let returned = self.inventory.insert_instance(item)?;
        if is_top { self.formation.topanimal.insert(slot, None); } else { self.formation.godanimal.insert(slot, None); }
        let mut delta = BagDelta::new();
        delta.record_item(returned.clone());
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((returned, delta))
    }

    pub fn add_god_animal(&mut self, slot: u8, item_id_or_gid: u64) -> Result<(Option<u64>, BagDelta)> {
        self.equip_animal_slot(false, "god_animal", ItemClass::GodAnimal, slot, item_id_or_gid)
    }
    pub fn remove_god_animal(&mut self, slot: u8) -> Result<(BagItem, BagDelta)> {
        self.unequip_animal_slot(false, "god_animal", slot)
    }
    pub fn add_top_animal(&mut self, slot: u8, item_id_or_gid: u64) -> Result<(Option<u64>, BagDelta)> {
        self.equip_animal_slot(true, "top_animal", ItemClass::TopAnimal, slot, item_id_or_gid)
    }
    pub fn remove_top_animal(&mut self, slot: u8) -> Result<(BagItem, BagDelta)> {
        self.unequip_animal_slot(true, "top_animal", slot)
    }

    pub fn reinforce_arm_vnsg2(&mut self, item_id: u64, is_once: bool, now_ts: u64) -> Result<ArmReinforceOutcome> {
        let snap = self.require_item_class(item_id, ItemClass::Arm, "reinforce_arm_vnsg2")?;
        let cur_lv = va_u32(&snap, "reinforce_level", 1);
        let cap = (self.level.saturating_mul(2)).max(20);
        if cur_lv >= cap {
            return Err(PlayerError::InvalidParameter(format!("arm item_id={item_id} already at reinforce cap {cap}")));
        }
        let up_level = (if is_once { 1 } else { 5 }).min(cap - cur_lv);
        let cost_copper: u64 = (0..up_level).map(|s| u64::from(cur_lv + s) * 500).sum();
        self.consume_currency(CurrencyType::Copper, cost_copper, now_ts)?;

        let new_lv = cur_lv + up_level;
        let mut bag_deltas = BagDelta::new();
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let prev_cost = va_u64(it, "reinforce_cost", 0);
            it.va_item_text.insert("reinforce_level".into(), JsonValue::from(new_lv));
            it.va_item_text.insert("reinforce_cost".into(), JsonValue::from(prev_cost + cost_copper));
        })?;
        Ok(ArmReinforceOutcome { item_id, level: new_lv, up_level, cost_copper, bag_deltas })
    }

    pub fn auto_reinforce_arm_vnsg2(&mut self, squad_pos: u8, now_ts: u64) -> Result<BTreeMap<String, ArmReinforceStep>> {
        if !(1..=6).contains(&squad_pos) {
            return Err(PlayerError::InvalidFormationSlot(format!("squad_pos must be in 1..=6, got {squad_pos}")));
        }
        let cap = (self.level.saturating_mul(2)).max(20);
        let mut slot_items: Vec<(u8, u64, u32)> = Vec::new();
        if let Some(eq_map) = self.formation.arming.get(&squad_pos) {
            for sub_slot in 1..=4u8 {
                if let Some(it) = eq_map.get(&sub_slot).filter(|it| matches!(classify_template_id(it.item_template_id), Ok((ItemClass::Arm, _)))) {
                    slot_items.push((sub_slot, it.item_id, va_u32(it, "reinforce_level", 1)));
                }
            }
        }
        if slot_items.is_empty() { return Ok(BTreeMap::new()); }

        let mut levels: Vec<u32> = slot_items.iter().map(|x| x.2).collect();
        let mut costs: Vec<u64> = vec![0; slot_items.len()];
        let mut avail_copper = self.currency(CurrencyType::Copper);

        while let Some((idx, _)) = levels.iter().enumerate().filter(|(_, &lv)| lv < cap).min_by_key(|&(_, &lv)| lv) {
            let step_cost = u64::from(levels[idx]) * 500;
            if avail_copper < step_cost { break; }
            avail_copper -= step_cost;
            levels[idx] += 1;
            costs[idx] += step_cost;
        }

        let total_spent: u64 = costs.iter().sum();
        if total_spent > 0 { self.consume_currency(CurrencyType::Copper, total_spent, now_ts)?; }

        let mut result = BTreeMap::new();
        if let Some(eq_map) = self.formation.arming.get_mut(&squad_pos) {
            for (idx, &(sub_slot, item_id, old_lv)) in slot_items.iter().enumerate() {
                let (new_lv, up_level) = (levels[idx], levels[idx].saturating_sub(old_lv));
                if up_level > 0 {
                    if let Some(it) = eq_map.get_mut(&sub_slot) {
                        let prev_cost = va_u64(it, "reinforce_cost", 0);
                        it.va_item_text.insert("reinforce_level".into(), JsonValue::from(new_lv));
                        it.va_item_text.insert("reinforce_cost".into(), JsonValue::from(prev_cost + costs[idx]));
                    }
                    result.insert(item_id.to_string(), ArmReinforceStep { level: new_lv, up_level, cost_copper: costs[idx] });
                }
            }
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(result)
    }

    pub fn upgrade_arm_vnsg2(&mut self, item_id: u64, mat_map: &BTreeMap<u32, u32>, _now_ts: u64) -> Result<ArmUpgradeOutcome> {
        if mat_map.is_empty() {
            return Err(PlayerError::InvalidParameter("upgrade_arm_vnsg2 mat_map cannot be empty".into()));
        }
        let snap = self.require_item_class(item_id, ItemClass::Arm, "upgrade_arm_vnsg2")?;
        for (&tid, &cnt) in mat_map {
            if cnt == 0 { return Err(PlayerError::InvalidParameter("material count must be > 0".into())); }
            let avail = self.inventory.count_by_template(tid);
            if avail < u64::from(cnt) {
                return Err(PlayerError::InsufficientItemCount { template_id: tid, available: avail, required: u64::from(cnt) });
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
            let base_total = if authentic_stones { arm_refine_total_exp(quality, lv) } else { lv.saturating_mul(500) };
            let cur_rem = if raw_exp >= base_total { raw_exp - base_total } else { raw_exp };
            let mut rem = cur_rem.saturating_add(added_exp);
            while lv < 100 {
                let need = if authentic_stones { arm_refine_need_exp(quality, lv) } else { 500 };
                if rem < need { break; }
                rem -= need;
                lv += 1;
            }
            let cumulative = if authentic_stones {
                arm_refine_total_exp(quality, lv).saturating_add(rem)
            } else {
                lv.saturating_mul(500).saturating_add(rem)
            };
            it.va_item_text.insert("progress_level".into(), JsonValue::from(lv));
            it.va_item_text.insert("progress_exp".into(), JsonValue::from(cumulative));
            (lv, cumulative)
        })?;
        Ok(ArmUpgradeOutcome { item_id, level, exp, bag_deltas })
    }

    pub fn upgrade_arm_levels_vnsg2(
        &mut self,
        item_id: u64,
        levels: u32,
        _now_ts: u64,
    ) -> Result<(ArmUpgradeOutcome, BTreeMap<u32, u32>)> {
        const ARM_STONES_DESC: [(u32, u32); 4] = [(10_204, 50), (10_203, 25), (10_202, 10), (10_201, 5)];
        let snap = self.require_item_class(item_id, ItemClass::Arm, "upgrade_arm_levels_vnsg2")?;
        let quality = gserver_data::AuthenticGameDb::global()
            .equips
            .get(&snap.item_template_id)
            .map_or(5, |e| e.quality);
        let cur_lv = va_u32(&snap, "progress_level", 0);
        let raw_exp = va_u32(&snap, "progress_exp", 0);
        let cur_base = arm_refine_total_exp(quality, cur_lv);
        let cur_rem = if raw_exp >= cur_base { raw_exp - cur_base } else { raw_exp };
        let target_lv = cur_lv.saturating_add(levels.max(1)).min(100);
        if cur_lv >= target_lv {
            return Ok((ArmUpgradeOutcome { item_id, level: cur_lv, exp: cur_base.saturating_add(cur_rem), bag_deltas: BagDelta::new() }, BTreeMap::new()));
        }
        let mut need_exp = 0u32;
        for lv in cur_lv..target_lv {
            need_exp = need_exp.saturating_add(arm_refine_need_exp(quality, lv));
        }
        need_exp = need_exp.saturating_sub(cur_rem);

        let mut avail = [(0u32, 0u32, 0u32); 4];
        let mut total_avail_exp = 0u32;
        for (i, &(tid, exp_each)) in ARM_STONES_DESC.iter().enumerate() {
            let cnt = self.inventory.count_by_template(tid).min(u64::from(u32::MAX)) as u32;
            avail[i] = (tid, exp_each, cnt);
            total_avail_exp = total_avail_exp.saturating_add(cnt.saturating_mul(exp_each));
        }
        if total_avail_exp == 0 {
            return Err(PlayerError::InsufficientItemCount { template_id: 10_201, available: 0, required: 1 });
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
                if *cnt == 0 || rem == 0 { continue; }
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
                if rem < need { break; }
                rem -= need;
                lv += 1;
            }
            let cumulative = arm_refine_total_exp(quality, lv).saturating_add(rem);
            it.va_item_text.insert("progress_level".into(), JsonValue::from(lv));
            it.va_item_text.insert("progress_exp".into(), JsonValue::from(cumulative));
            (lv, cumulative)
        })?;
        Ok((ArmUpgradeOutcome { item_id, level, exp, bag_deltas }, consume))
    }

    pub fn arm_wash(&mut self, item_id: u64, apply_replace: bool, lock_mask: u32, use_gold: bool, now_ts: u64) -> Result<(JsonValue, BagDelta)> {
        self.require_item_class(item_id, ItemClass::Arm, "arm_wash")?;
        let mut bag_deltas = BagDelta::new();
        if !apply_replace {
            let locked = lock_mask.count_ones();
            if use_gold || locked > 0 {
                self.consume_currency(CurrencyType::Gold, 10 + u64::from(locked) * 5, now_ts)?;
            } else if self.inventory.count_by_template(10_018) >= 2 {
                bag_deltas.merge(self.remove_item_by_template_with_delta(10_018, 2)?.1);
            } else {
                self.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;
            }
        }
        let wash_val = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let mut wash_obj = it.va_item_text.get("wash").and_then(JsonValue::as_object).cloned().unwrap_or_default();
            if apply_replace {
                if let Some(rep) = wash_obj.remove("replace") { wash_obj.insert("attr".into(), rep); }
            } else {
                wash_obj.insert("replace".into(), jobj! { "1" => 250u32, "9" => 60u32 });
            }
            let val = JsonValue::Object(wash_obj);
            it.va_item_text.insert("wash".into(), val.clone());
            val
        })?;
        Ok((wash_val, bag_deltas))
    }

    pub fn arm_wash_cancel(&mut self, item_id: u64) -> Result<BagDelta> {
        self.require_item_class(item_id, ItemClass::Arm, "arm_wash_cancel")?;
        let mut bag_deltas = BagDelta::new();
        let (it_mut, in_bag) = self.find_item_mut_anywhere(item_id)?;
        if let Some(JsonValue::Object(mut wash_obj)) = it_mut.va_item_text.get("wash").cloned() {
            wash_obj.remove("replace");
            it_mut.va_item_text.insert("wash".into(), JsonValue::Object(wash_obj));
            if in_bag { bag_deltas.record_item(it_mut.clone()); }
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(bag_deltas)
    }

    pub fn arm_wash_transfer(&mut self, src_id: u64, dst_id: u64) -> Result<BagDelta> {
        if src_id == dst_id {
            return Err(PlayerError::InvalidParameter("arm_wash_transfer requires two distinct Arm items".into()));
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
                if let Some(v) = val_opt { it_mut.va_item_text.insert(k.into(), v); } else { it_mut.va_item_text.remove(k); }
            }
            if in_bag { bag_deltas.record_item(it_mut.clone()); }
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok(bag_deltas)
    }

    pub fn upgrade_rune_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::Arm, "upgrade_rune_vnsg2")?;
        let db = gserver_data::AuthenticGameDb::global();
        let base_tid = match db.equips.get(&snap.item_template_id).map(|e| e.sub_type) {
            Some(2) => 1_000_301,
            Some(3) => 1_000_201,
            Some(4) => 1_000_501,
            _ => 1_000_101,
        };
        let cur = va_u32(&snap, "rune_id", 0).max(va_u32(&snap, "runeId", 0));
        let next = if cur == 0 {
            base_tid
        } else if cur < 1_000_000 {
            (base_tid / 100) * 100 + cur.saturating_add(1).min(8)
        } else if db.equips.contains_key(&(cur + 1)) {
            cur + 1
        } else if !db.equips.contains_key(&cur) {
            cur.saturating_add(1)
        } else {
            cur
        };
        self.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
        let mut bag_deltas = BagDelta::new();
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            it.va_item_text.insert("rune_id".into(), JsonValue::from(next));
            it.va_item_text.insert("runeId".into(), JsonValue::from(next));
        })?;
        Ok((next, bag_deltas))
    }
    pub fn reinforce_pet_vnsg2(&mut self, item_id: u64, num: u32, now_ts: u64) -> Result<(u32, u64, BagDelta)> {
        self.step_item_exp_with_copper(item_id, ItemClass::Pet, "reinforce_pet_vnsg2", num, 1_000, "exp", "reinforce_level", 1, now_ts)
    }
    pub fn upgrade_pet_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        self.step_item_field_with_copper(item_id, ItemClass::Pet, "upgrade_pet_vnsg2", "progress_level", 0, 5_000, now_ts)
    }
    pub fn break_pet_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        self.step_item_field_with_copper(item_id, ItemClass::Pet, "break_pet_vnsg2", "break_level", 0, 10_000, now_ts)
    }
    pub fn reinforce_god_animal_vnsg2(&mut self, item_id: u64, num: u32, now_ts: u64) -> Result<(u32, u64, BagDelta)> {
        self.step_item_exp_with_copper(item_id, ItemClass::GodAnimal, "reinforce_god_animal_vnsg2", num, 1_000, "exp", "reinforce_level", 1, now_ts)
    }
    pub fn upgrade_god_animal_vnsg2(&mut self, item_id: u64, num: u32, now_ts: u64) -> Result<(u32, u64, BagDelta)> {
        self.step_item_exp_with_copper(item_id, ItemClass::GodAnimal, "upgrade_god_animal_vnsg2", num, 2_000, "progress_exp", "progress_level", 0, now_ts)
    }
    pub fn upgrade_star_god_animal_vnsg2(&mut self, item_id: u64, now_ts: u64) -> Result<(u32, BagDelta)> {
        self.step_item_field_with_copper(item_id, ItemClass::GodAnimal, "upgrade_star_god_animal_vnsg2", "star_level", 0, 5_000, now_ts)
    }

    pub fn exchange_awake_vnsg2(&mut self, target_tid: u32, universal_tid: u32, now_ts: u64) -> Result<BagDelta> {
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
            if !matches!(classify_template_id(it.item_template_id), Ok((ItemClass::Treasure, _))) { return false; }
            let lv = va_u32(it, "reinforce_level", 1);
            if lv <= 1 { return false; }
            let min_exp = treasure_total_exp_for_level(it.item_template_id, lv);
            if va_u32(it, "reinforce_exp", 0) < min_exp {
                it.va_item_text.insert("reinforce_exp".into(), JsonValue::from(min_exp));
                return true;
            }
            false
        };

        if let Some(tb) = self.inventory.bags.get_mut(&BagType::Treasure) {
            for it in tb.values_mut() { changed |= fix_item(it); }
        }
        for exp_tid in [181_001u32, 181_002] {
            let gids: Vec<u32> = self
                .inventory
                .bags
                .get(&BagType::Treasure)
                .map(|tb| tb.iter().filter(|(_, it)| it.item_template_id == exp_tid).map(|(&g, _)| g).collect())
                .unwrap_or_default();
            if gids.len() > 1 {
                let extra_num: u32 = gids[1..]
                    .iter()
                    .filter_map(|g| self.inventory.remove_at_gid(BagType::Treasure, *g).map(|rm| rm.item_num))
                    .sum();
                if let Some(keep) = self.inventory.bags.get_mut(&BagType::Treasure).and_then(|tb| tb.get_mut(&gids[0])) {
                    keep.item_num = keep.item_num.saturating_add(extra_num);
                }
                changed = true;
            }
        }
        for it in self.formation.arming.values_mut().flat_map(|m| m.values_mut()) {
            changed |= fix_item(it);
        }
        changed
    }

    pub fn reinforce_treasure_vnsg2(&mut self, item_id: u64, material_item_ids: &[u64], now_ts: u64) -> Result<TreasureReinforceOutcome> {
        if material_item_ids.is_empty() {
            return Err(PlayerError::InvalidParameter("reinforce_treasure_vnsg2 requires at least one material item".into()));
        }
        let target_tid = self.require_item_class(item_id, ItemClass::Treasure, "reinforce_treasure_vnsg2")?.item_template_id;
        let mut gid_counts: BTreeMap<u32, u32> = BTreeMap::new();
        for &mid in material_item_ids {
            if mid == item_id { return Err(PlayerError::InvalidParameter("cannot consume target treasure into itself".into())); }
            *gid_counts.entry(self.resolve_bag_gid_by_id_or_gid(mid)?).or_insert(0) += 1;
        }

        let (mut copper_cost, mut exp_gain) = (0u64, 0u32);
        for (&gid, &req_qty) in &gid_counts {
            let mat = self.inventory.get_by_gid(gid).expect("resolved");
            if mat.is_locked() || self.formation.is_item_equipped(mat.item_id) {
                return Err(PlayerError::ResourceLockedOrDeployed(format!("material item_id={} is locked or equipped", mat.item_id)));
            }
            if mat.item_num < req_qty {
                return Err(PlayerError::InsufficientItemCount { template_id: mat.item_template_id, available: u64::from(mat.item_num), required: u64::from(req_qty) });
            }
            let (unit_exp, unit_copper) = treasure_provide_exp_and_copper(mat.item_template_id);
            copper_cost = copper_cost.saturating_add(unit_copper.saturating_mul(u64::from(req_qty)));
            let (mat_lv, mat_raw_exp) = (va_u32(mat, "reinforce_level", 1), va_u32(mat, "reinforce_exp", 0));
            let carried = if mat_lv > 1 || mat_raw_exp > 0 { mat_raw_exp.max(treasure_total_exp_for_level(mat.item_template_id, mat_lv)) } else { 0 };
            exp_gain = exp_gain.saturating_add(unit_exp.saturating_mul(req_qty).saturating_add(carried));
        }

        self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
        let mut bag_deltas = BagDelta::new();
        for (gid, req_qty) in gid_counts {
            bag_deltas.merge(self.remove_item_by_gid_with_delta(gid, req_qty)?.1);
        }

        let (level, up_level, exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let old_lv = va_u32(it, "reinforce_level", 1).max(1);
            let base_exp = va_u32(it, "reinforce_exp", 0).max(treasure_total_exp_for_level(target_tid, old_lv));
            let new_exp = base_exp.saturating_add(exp_gain);
            let new_lv = treasure_level_for_total_exp(target_tid, new_exp).max(old_lv);
            let prev_cost = va_u64(it, "reinforce_cost", 0);
            it.va_item_text.insert("reinforce_level".into(), JsonValue::from(new_lv));
            it.va_item_text.insert("reinforce_exp".into(), JsonValue::from(new_exp));
            it.va_item_text.insert("reinforce_cost".into(), JsonValue::from(prev_cost.saturating_add(copper_cost)));
            (new_lv, new_lv.saturating_sub(old_lv), new_exp)
        })?;
        Ok(TreasureReinforceOutcome { item_id, level, up_level, exp, copper_spent: copper_cost, bag_deltas })
    }

    pub fn upgrade_treasure_vnsg2(&mut self, item_id: u64, one_key: bool, now_ts: u64) -> Result<TreasureUpgradeOutcome> {
        let snap = self.require_item_class(item_id, ItemClass::Treasure, "upgrade_treasure_vnsg2")?;
        let cur_lv = va_u32(&snap, "progress_level", 0);
        if cur_lv >= 40 { return Err(PlayerError::InvalidParameter("treasure_progress_level_max".into())); }

        let (h12, h14) = (self.inventory.count_by_template(10_012), self.inventory.count_by_template(10_014));
        let (stone_tid, step_cost): (u32, u64) = if h12 >= 30 { (10_012, 30) } else if h12 >= 5 && h14 < 5 { (10_012, 5) } else if h14 >= 5 { (10_014, 5) } else { (10_012, 30) };
        let avail_stone = self.inventory.count_by_template(stone_tid);
        let max_steps = if one_key {
            ((avail_stone / step_cost) as u32).min((self.currency(CurrencyType::Copper) / 10_000) as u32).min(40 - cur_lv).min(20)
        } else {
            1
        };
        if max_steps == 0 || avail_stone < step_cost {
            return Err(PlayerError::InsufficientItemCount { template_id: stone_tid, available: avail_stone, required: step_cost });
        }
        let copper_cost = u64::from(max_steps) * 10_000;
        self.consume_currency(CurrencyType::Copper, copper_cost, now_ts)?;
        let (_, mut bag_deltas) = self.remove_item_by_template_with_delta(stone_tid, max_steps * (step_cost as u32))?;
        let progress_level = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let next = (cur_lv + max_steps).min(40);
            it.va_item_text.insert("progress_level".into(), JsonValue::from(next));
            next
        })?;
        Ok(TreasureUpgradeOutcome { item_id, progress_level, copper_spent: copper_cost, bag_deltas })
    }

    pub fn reinforce_spirit_vnsg2(&mut self, item_id: u64, material_item_ids: &[u64], spirit_coin_exp: u64, now_ts: u64) -> Result<SpiritReinforceOutcome> {
        if material_item_ids.is_empty() && spirit_coin_exp == 0 {
            return Err(PlayerError::InvalidParameter("reinforce_spirit_vnsg2 requires material spirits or spirit_coin_exp > 0".into()));
        }
        self.require_item_class(item_id, ItemClass::Spirit, "reinforce_spirit_vnsg2")?;

        let (mut mat_gids, mut seen) = (Vec::with_capacity(material_item_ids.len()), BTreeSet::new());
        for &mid in material_item_ids {
            if mid == item_id { return Err(PlayerError::InvalidParameter("cannot consume target spirit into itself".into())); }
            let gid = self.resolve_bag_gid_by_id_or_gid(mid)?;
            if !seen.insert(gid) { return Err(PlayerError::InvalidParameter(format!("duplicate spirit material gid={gid}"))); }
            let mat = self.inventory.get_by_gid(gid).expect("resolved");
            if mat.is_locked() || self.formation.is_item_equipped(mat.item_id) {
                return Err(PlayerError::ResourceLockedOrDeployed(format!("spirit material item_id={} is locked or equipped", mat.item_id)));
            }
            mat_gids.push(gid);
        }

        if spirit_coin_exp > 0 { self.consume_currency(CurrencyType::SpiritCoin, spirit_coin_exp, now_ts)?; }
        let (mut bag_deltas, mut exp_gain) = (BagDelta::new(), u32::try_from(spirit_coin_exp).unwrap_or(u32::MAX));
        for gid in mat_gids {
            let mat = self.inventory.get_by_gid(gid).cloned().expect("verified");
            exp_gain = exp_gain.saturating_add(va_u32(&mat, "total_exp", 0) + 300);
            bag_deltas.merge(self.remove_item_by_gid_with_delta(gid, 1)?.1);
        }

        let (level, exp, total_exp) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let mut lv = va_u32(it, "reinforce_level", 1);
            let mut exp = va_u32(it, "reinforce_exp", 0).saturating_add(exp_gain);
            let total = va_u32(it, "total_exp", 0).saturating_add(exp_gain);
            while exp >= 300 && lv < 60 { exp -= 300; lv += 1; }
            it.va_item_text.insert("reinforce_level".into(), JsonValue::from(lv));
            it.va_item_text.insert("reinforce_exp".into(), JsonValue::from(exp));
            it.va_item_text.insert("total_exp".into(), JsonValue::from(total));
            (lv, exp, total)
        })?;
        Ok(SpiritReinforceOutcome { item_id, level, exp, total_exp, bag_deltas })
    }

    pub fn upgrade_awake_vnsg2(&mut self, item_id: u64, one_key: bool, now_ts: u64) -> Result<AwakeUpgradeOutcome> {
        self.require_item_class(item_id, ItemClass::Awake, "upgrade_awake_vnsg2")?;
        let steps = if one_key {
            ((self.currency(CurrencyType::AwakeArmCoin) / 100) as u32).min((self.currency(CurrencyType::Copper) / 5_000) as u32).clamp(1, 5)
        } else {
            1
        };
        self.consume_currency(CurrencyType::AwakeArmCoin, u64::from(steps) * 100, now_ts)?;
        self.consume_currency(CurrencyType::Copper, u64::from(steps) * 5_000, now_ts)?;

        let mut bag_deltas = BagDelta::new();
        let (reinforce_level, progress_level) = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let r_lv = va_u32(it, "reinforce_level", 1) + steps;
            let mut p_lv = va_u32(it, "progress_level", 0);
            if r_lv >= (p_lv + 1) * 5 { p_lv += 1; }
            it.va_item_text.insert("reinforce_level".into(), JsonValue::from(r_lv));
            it.va_item_text.insert("progress_level".into(), JsonValue::from(p_lv));
            (r_lv, p_lv)
        })?;
        Ok(AwakeUpgradeOutcome { item_id, reinforce_level, progress_level, bag_deltas })
    }

    pub fn godarm_wash_upgrade(&mut self, item_id: u64, action: GodArmAction, is_ten: bool, now_ts: u64) -> Result<(JsonValue, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::GodArm, "godarm_wash_upgrade")?;
        let cur_up = va_u32(&snap, "upgrade_level", 0);
        let steps = if is_ten { 10u32 } else { 1 };
        let mut bag_deltas = BagDelta::new();
        let mut spent_19007 = 0u32;
        match action {
            GodArmAction::Upgrade => {
                if cur_up >= 10 {
                    return Err(PlayerError::InvalidParameter("already_max_level".into()));
                }
                let need_19008 = (cur_up + 1).saturating_mul(360);
                if !is_ten && self.inventory.count_by_template(19_008) >= u64::from(need_19008) {
                    bag_deltas.merge(self.remove_item_by_template_with_delta(19_008, need_19008)?.1);
                } else {
                    self.consume_currency(CurrencyType::GodarmCoin, u64::from(steps) * 50, now_ts)?;
                }
                self.consume_currency(CurrencyType::Copper, u64::from(steps) * 5_000, now_ts)?;
            }
            GodArmAction::Evolve => {
                self.consume_currency(CurrencyType::GodarmCoin, 200, now_ts)?;
                self.consume_currency(CurrencyType::Copper, 25_000, now_ts)?;
            }
            GodArmAction::Wash => {
                let need_19007 = godarm_wash_stone_cost(cur_up).saturating_mul(steps);
                if self.inventory.count_by_template(19_007) >= u64::from(need_19007) {
                    bag_deltas.merge(self.remove_item_by_template_with_delta(19_007, need_19007)?.1);
                    spent_19007 = need_19007;
                } else {
                    self.consume_currency(CurrencyType::GodarmCoin, u64::from(steps) * 20, now_ts)?;
                }
            }
            GodArmAction::ReplaceWash => {}
        }

        let va_json = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let up = va_u32(it, "upgrade_level", 0);
            let max_v = godarm_wash_max(up);
            match action {
                GodArmAction::Upgrade => {
                    let next = up.saturating_add(steps).min(10);
                    it.va_item_text.insert("upgrade_level".into(), JsonValue::from(next));
                    it.va_item_text.insert("godArm_wash".into(), godarm_triple_json([0, 0, 0]));
                    it.va_item_text.insert("godArm_last_wash".into(), godarm_triple_json([0, 0, 0]));
                }
                GodArmAction::Evolve => {
                    let next = va_u32(it, "progress_level", 0) + 1;
                    it.va_item_text.insert("progress_level".into(), JsonValue::from(next));
                }
                GodArmAction::Wash => {
                    let cur_v = read_godarm_triple(&it.va_item_text, "godArm_wash");
                    let step_v = [(max_v[0] / 10).max(120), (max_v[1] / 10).max(12), (max_v[2] / 10).max(12)];
                    let delta = [
                        step_v[0].saturating_mul(steps).min(max_v[0].saturating_sub(cur_v[0])),
                        step_v[1].saturating_mul(steps).min(max_v[1].saturating_sub(cur_v[1])),
                        step_v[2].saturating_mul(steps).min(max_v[2].saturating_sub(cur_v[2])),
                    ];
                    it.va_item_text.insert("godArm_last_wash".into(), godarm_triple_json(delta));
                    if spent_19007 > 0 {
                        record_godarm_wash_cost(&mut it.va_item_text, spent_19007);
                    }
                }
                GodArmAction::ReplaceWash => {
                    let cur_v = read_godarm_triple(&it.va_item_text, "godArm_wash");
                    let last_v = read_godarm_triple(&it.va_item_text, "godArm_last_wash");
                    let merged = [
                        cur_v[0].saturating_add(last_v[0]).min(max_v[0]),
                        cur_v[1].saturating_add(last_v[1]).min(max_v[1]),
                        cur_v[2].saturating_add(last_v[2]).min(max_v[2]),
                    ];
                    it.va_item_text.insert("godArm_wash".into(), godarm_triple_json(merged));
                    it.va_item_text.insert("godArm_last_wash".into(), godarm_triple_json([0, 0, 0]));
                }
            }
            JsonValue::Object(it.va_item_text.clone())
        })?;
        Ok((va_json, bag_deltas))
    }

    pub fn godarm_one_key_wash(&mut self, item_id: u64, now_ts: u64) -> Result<([u32; 3], u32, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::GodArm, "godarm_one_key_wash")?;
        let cur_up = va_u32(&snap, "upgrade_level", 0);
        let max_v = godarm_wash_max(cur_up);
        let cur_v = read_godarm_triple(&snap.va_item_text, "godArm_wash");
        let step_v = [(max_v[0] / 10).max(120), (max_v[1] / 10).max(12), (max_v[2] / 10).max(12)];
        let need_steps = (0..3)
            .map(|i| max_v[i].saturating_sub(cur_v[i]).div_ceil(step_v[i]))
            .max()
            .unwrap_or(0);
        if need_steps == 0 {
            return Ok((cur_v, 0, BagDelta::new()));
        }

        let per_step = godarm_wash_stone_cost(cur_up);
        let avail_19007 = self.inventory.count_by_template(19_007).min(u64::from(u32::MAX)) as u32;
        let mut bag_deltas = BagDelta::new();
        let (do_steps, spent_19007) = if avail_19007 >= per_step {
            let ds = need_steps.min(avail_19007 / per_step).max(1);
            let spent = ds.saturating_mul(per_step);
            bag_deltas.merge(self.remove_item_by_template_with_delta(19_007, spent)?.1);
            (ds, spent)
        } else {
            let avail_coin_steps = (self.currency(CurrencyType::GodarmCoin) / 20).min(u64::from(u32::MAX)) as u32;
            if avail_coin_steps == 0 {
                return Err(PlayerError::InsufficientItemCount {
                    template_id: 19_007,
                    available: u64::from(avail_19007),
                    required: u64::from(per_step),
                });
            }
            let ds = need_steps.min(avail_coin_steps).max(1);
            self.consume_currency(CurrencyType::GodarmCoin, u64::from(ds) * 20, now_ts)?;
            (ds, 0)
        };

        let next_v = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let merged = [
                cur_v[0].saturating_add(step_v[0].saturating_mul(do_steps)).min(max_v[0]),
                cur_v[1].saturating_add(step_v[1].saturating_mul(do_steps)).min(max_v[1]),
                cur_v[2].saturating_add(step_v[2].saturating_mul(do_steps)).min(max_v[2]),
            ];
            it.va_item_text.insert("godArm_wash".into(), godarm_triple_json(merged));
            it.va_item_text.insert("godArm_last_wash".into(), godarm_triple_json([0, 0, 0]));
            if spent_19007 > 0 {
                record_godarm_wash_cost(&mut it.va_item_text, spent_19007);
            }
            merged
        })?;
        Ok((next_v, spent_19007, bag_deltas))
    }

    pub fn godarm_cancel_wash(&mut self, item_id: u64) -> Result<BagDelta> {
        self.require_item_class(item_id, ItemClass::GodArm, "godarm_cancel_wash")?;
        let mut bag_deltas = BagDelta::new();
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            it.va_item_text.insert("godArm_last_wash".into(), godarm_triple_json([0, 0, 0]));
        })?;
        Ok(bag_deltas)
    }

    pub fn godarm_set_lock(&mut self, item_id: u64, locked: bool) -> Result<BagDelta> {
        self.require_item_class(item_id, ItemClass::GodArm, "godarm_set_lock")?;
        let mut bag_deltas = BagDelta::new();
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            it.va_item_text.insert("godArm_lock".into(), JsonValue::from(u32::from(locked)));
        })?;
        Ok(bag_deltas)
    }

    pub fn godarm_real_wash(&mut self, item_id: u64, slot_idx: usize, now_ts: u64) -> Result<(u32, bool, BagDelta)> {
        self.require_item_class(item_id, ItemClass::GodArm, "godarm_real_wash")?;
        let idx = slot_idx.min(3);
        let mut bag_deltas = BagDelta::new();
        let used_gold = if self.inventory.count_by_template(19_011) >= 1 {
            bag_deltas.merge(self.remove_item_by_template_with_delta(19_011, 1)?.1);
            false
        } else {
            self.consume_currency(CurrencyType::Gold, 20, now_ts)?;
            true
        };
        let wash_id = 101 + ((now_ts.wrapping_add(self.revision).wrapping_add(idx as u64 * 7)) % 19) as u32;
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let mut last = read_godarm_quad(&it.va_item_text, "godArm_real_wash_last_info");
            last[idx] = wash_id;
            it.va_item_text.insert("godArm_real_wash_last_info".into(), godarm_quad_json(last));
            let mut cnt = read_godarm_quad(&it.va_item_text, "godArm_real_wash_count");
            cnt[idx] = cnt[idx].saturating_add(1);
            it.va_item_text.insert("godArm_real_wash_count".into(), godarm_quad_json(cnt));
        })?;
        Ok((wash_id, used_gold, bag_deltas))
    }

    pub fn godarm_real_wash_commit(&mut self, item_id: u64, slot_idx: usize, save: bool) -> Result<BagDelta> {
        self.require_item_class(item_id, ItemClass::GodArm, "godarm_real_wash_commit")?;
        let idx = slot_idx.min(3);
        let mut bag_deltas = BagDelta::new();
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let mut last = read_godarm_quad(&it.va_item_text, "godArm_real_wash_last_info");
            if save && last[idx] > 0 {
                let mut cur = read_godarm_quad(&it.va_item_text, "godArm_real_wash");
                cur[idx] = last[idx];
                it.va_item_text.insert("godArm_real_wash".into(), godarm_quad_json(cur));
            }
            last[idx] = 0;
            it.va_item_text.insert("godArm_real_wash_last_info".into(), godarm_quad_json(last));
        })?;
        Ok(bag_deltas)
    }

    pub fn godarm_real_wash_swap(&mut self, src_id: u64, dst_id: u64) -> Result<BagDelta> {
        if src_id == dst_id {
            return Err(PlayerError::InvalidParameter("godarm_real_wash_swap requires two distinct GodArm items".into()));
        }
        let src_snap = self.require_item_class(src_id, ItemClass::GodArm, "godarm_real_wash_swap")?;
        let dst_snap = self.require_item_class(dst_id, ItemClass::GodArm, "godarm_real_wash_swap")?;
        let src_rw = read_godarm_quad(&src_snap.va_item_text, "godArm_real_wash");
        let dst_rw = read_godarm_quad(&dst_snap.va_item_text, "godArm_real_wash");
        let mut bag_deltas = BagDelta::new();
        self.mutate_item_and_finish(src_id, &mut bag_deltas, |it| {
            it.va_item_text.insert("godArm_real_wash".into(), godarm_quad_json(dst_rw));
        })?;
        self.mutate_item_and_finish(dst_id, &mut bag_deltas, |it| {
            it.va_item_text.insert("godArm_real_wash".into(), godarm_quad_json(src_rw));
        })?;
        Ok(bag_deltas)
    }

    pub fn explore_soul(&mut self, times: u32, quick: bool, use_gold: bool, now_ts: u64) -> Result<ExploreSoulOutcome> {
        const STAGE_SPIRIT_POOLS: [[u32; 6]; 5] = [
            [200_002, 201_001, 201_002, 201_003, 201_004, 201_006],
            [200_003, 202_001, 202_002, 202_003, 202_004, 202_006],
            [200_004, 203_001, 203_002, 203_003, 203_004, 203_006],
            [204_001, 204_002, 204_003, 204_004, 204_005, 204_006],
            [204_001, 204_006, 205_001, 205_002, 205_003, 205_006],
        ];
        let count = (if quick { times.max(10) } else { times.max(1) }).min(50);
        self.ensure_bag_grid_capacity(BagType::Spirit, count)?;

        let (copper_spent, gold_spent) = if use_gold {
            let gc = u64::from(count) * 20;
            self.consume_currency(CurrencyType::Gold, gc, now_ts)?;
            (0, gc)
        } else {
            let cc = u64::from(count) * 8_000;
            self.consume_currency(CurrencyType::Copper, cc, now_ts)?;
            (cc, 0)
        };

        let mut npc_stage = self.raffle_state.get("spirit_npc").and_then(JsonValue::as_u64).unwrap_or(1) as u32;
        let (mut created_spirits, mut bag_deltas) = (Vec::with_capacity(count as usize), BagDelta::new());

        for i in 0..count {
            let pool = &STAGE_SPIRIT_POOLS[if use_gold { 3 } else { (npc_stage.clamp(1, 5) - 1) as usize }];
            let pick = (now_ts as usize).wrapping_add(i as usize * 7).wrapping_add(self.revision as usize) % pool.len();
            let (added, d) = self.add_item_with_delta(pool[pick], 1, now_ts)?;
            bag_deltas.merge(d);
            created_spirits.extend(added);
            npc_stage = if npc_stage >= 5 { 1 } else { npc_stage + 1 };
        }

        let spirit_coin_gained = u64::from(count) * 50;
        self.grant_currency(CurrencyType::SpiritCoin, spirit_coin_gained, now_ts);
        self.raffle_state.insert("spirit_npc".into(), JsonValue::from(npc_stage));
        self.bump_revision();
        Ok(ExploreSoulOutcome { created_spirits, spirit_coin_gained, copper_spent, gold_spent, npc_stage, bag_deltas })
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
    table.get(lv as usize).copied().unwrap_or_else(|| table[9].saturating_add(lv.saturating_sub(9).saturating_mul(step)))
}

fn godarm_wash_max(cur_up: u32) -> [u32; 3] {
    [
        2400u32.saturating_add(cur_up.saturating_mul(800)),
        240u32.saturating_add(cur_up.saturating_mul(80)),
        240u32.saturating_add(cur_up.saturating_mul(80)),
    ]
}

fn godarm_wash_stone_cost(cur_up: u32) -> u32 {
    match cur_up { 0..=1 => 1, 2..=4 => 2, 5..=7 => 3, _ => 4 }
}

fn read_godarm_triple(va: &BTreeMap<String, JsonValue>, key: &str) -> [u32; 3] {
    let mut out = [0u32; 3];
    if let Some(arr) = va.get(key).and_then(JsonValue::as_array) {
        for (i, slot) in out.iter_mut().enumerate() {
            *slot = arr.get(i).and_then(JsonValue::as_u64).unwrap_or(0) as u32;
        }
    }
    out
}

fn godarm_triple_json(v: [u32; 3]) -> JsonValue {
    JsonValue::Array(vec![JsonValue::from(v[0]), JsonValue::from(v[1]), JsonValue::from(v[2])])
}

fn read_godarm_quad(va: &BTreeMap<String, JsonValue>, key: &str) -> [u32; 4] {
    let mut out = [0u32; 4];
    if let Some(arr) = va.get(key).and_then(JsonValue::as_array) {
        for (i, slot) in out.iter_mut().enumerate() {
            *slot = arr.get(i).and_then(JsonValue::as_u64).unwrap_or(0) as u32;
        }
    }
    out
}

fn godarm_quad_json(v: [u32; 4]) -> JsonValue {
    JsonValue::Array(vec![JsonValue::from(v[0]), JsonValue::from(v[1]), JsonValue::from(v[2]), JsonValue::from(v[3])])
}

fn record_godarm_wash_cost(va: &mut BTreeMap<String, JsonValue>, spent_19007: u32) {
    let mut cost_obj = va.get("godArm_wash_cost").and_then(JsonValue::as_object).cloned().unwrap_or_default();
    let prev = cost_obj.get("19007").and_then(JsonValue::as_u64).unwrap_or(0);
    cost_obj.insert("19007".into(), JsonValue::from(prev.saturating_add(u64::from(spent_19007))));
    va.insert("godArm_wash_cost".into(), JsonValue::Object(cost_obj));
}
