use std::collections::{BTreeMap, BTreeSet};

use crate::bag::{classify_template_id, default_va_item_text, BagDelta, BagItem, ItemClass};
use crate::error::{PlayerError, Result};
use crate::json::JsonValue;
use crate::models::{
    is_authentic_item_pill_tid, pill_config_cost_items, CurrencyType, PlayerProfile,
};

use super::{
    build_refinery_reward_views, default_sell_copper_per_unit, split_exp_into_pills, va_u32, va_u64,
};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum RefineryDecomposeKind {
    Heroes,
    Arm,
    Treasure,
    Awake,
    Pet,
    Spirit,
    GodArm,
    GodAnimal,
    Brochures,
    YanWu,
    ResolveSpirit,
    SoulSkill,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum RefineryRebornKind {
    Hero,
    OrangeHero,
    Arm,
    Treasure,
    Awake,
    Spirit,
    Pet,
    GodArm,
    GodAnimal,
    TopAnimal,
    Brochure,
    CounsellorEquip,
    SoulStone,
    SoulJade,
    Rune,
    HeroPill,
    Dress,
    SoulSkill,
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

impl PlayerProfile {
    pub fn refinery_decompose(
        &mut self,
        kind: RefineryDecomposeKind,
        target_ids: &[u64],
        preview_only: bool,
        now_ts: u64,
    ) -> Result<RefineryOutcome> {
        if target_ids.is_empty() {
            return Err(PlayerError::InvalidParameter(
                "refinery_decompose requires at least one target".into(),
            ));
        }
        let mut seen = BTreeSet::new();
        for &id in target_ids {
            if !seen.insert(id) {
                return Err(PlayerError::InvalidParameter(format!(
                    "duplicate target id={id} in refinery_decompose"
                )));
            }
        }

        let (mut reward_currencies, mut reward_items) = (BTreeMap::new(), BTreeMap::new());
        let (mut removed_hids, mut bag_deltas) = (Vec::new(), BagDelta::new());

        if kind == RefineryDecomposeKind::Heroes {
            for &hid in target_ids {
                let hero = self.validate_hero_removable(hid)?;
                let base_soul =
                    match gserver_data::hero_by_htid(hero.htid).map_or(4, |h| h.init_quality) {
                        6..=u8::MAX => 5_000u64,
                        5 => 2_500,
                        4 => 1_000,
                        _ => 250,
                    };
                *reward_currencies.entry(CurrencyType::HeroSoul).or_insert(0) +=
                    base_soul + u64::from(hero.evolve_level) * (base_soul / 2);
                if hero.level > 1 || hero.exp > 0 {
                    let invested_exp = hero
                        .exp
                        .max(u64::from(hero.level.saturating_sub(1)) * 1_000);
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += invested_exp;
                    for (pill_tid, cnt) in split_exp_into_pills(invested_exp) {
                        *reward_items.entry(pill_tid).or_insert(0) += cnt;
                    }
                }
                if hero.evolve_level > 0 {
                    *reward_items.entry(10_010).or_insert(0) += hero.evolve_level * 50;
                }
                if hero.awake_rank > 0 || hero.awake_level > 0 {
                    *reward_currencies
                        .entry(CurrencyType::AwakeArmCoin)
                        .or_insert(0) += u64::from(hero.awake_rank * 500 + hero.awake_level * 100);
                }
                removed_hids.push(hid);
            }
            if !preview_only {
                for &hid in &removed_hids {
                    self.heroes.remove(&hid);
                }
            }
        } else {
            let mut gids = Vec::with_capacity(target_ids.len());
            for &raw_id in target_ids {
                let gid = self.resolve_bag_gid_by_id_or_gid(raw_id)?;
                if gids.contains(&gid) {
                    continue;
                }
                let item = self.inventory.get_by_gid(gid).expect("resolved");
                if item.is_locked() || self.formation.is_item_equipped(item.item_id) {
                    return Err(PlayerError::ResourceLockedOrDeployed(format!(
                        "item item_id={} is locked or equipped",
                        item.item_id
                    )));
                }
                let (class, _) = classify_template_id(item.item_template_id)?;
                let ok = match kind {
                    RefineryDecomposeKind::Arm => class == ItemClass::Arm,
                    RefineryDecomposeKind::Treasure => class == ItemClass::Treasure,
                    RefineryDecomposeKind::Awake => class == ItemClass::Awake,
                    RefineryDecomposeKind::Pet => class == ItemClass::Pet,
                    RefineryDecomposeKind::Spirit | RefineryDecomposeKind::ResolveSpirit => {
                        class == ItemClass::Spirit
                    }
                    RefineryDecomposeKind::GodArm => class == ItemClass::GodArm,
                    RefineryDecomposeKind::GodAnimal => {
                        matches!(class, ItemClass::GodAnimal | ItemClass::TopAnimal)
                    }
                    RefineryDecomposeKind::Brochures => class == ItemClass::Brochure,
                    RefineryDecomposeKind::YanWu => class == ItemClass::YanWu,
                    RefineryDecomposeKind::SoulSkill => class == ItemClass::SoulSkill,
                    RefineryDecomposeKind::Heroes => false,
                };
                if !ok {
                    return Err(PlayerError::InvalidParameter(format!(
                        "item tid={} ({class:?}) does not match decompose kind {kind:?}",
                        item.item_template_id
                    )));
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
        let (reward_dict, reward_triplets) =
            build_refinery_reward_views(&reward_currencies, &reward_items);
        Ok(RefineryOutcome {
            gold_spent: 0,
            reward_currencies,
            reward_items,
            reward_dict,
            reward_triplets,
            removed_hids,
            reset_hid: None,
            reset_item_id: None,
            bag_deltas,
        })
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
        let reborn_gold_cost = if self.is_tm_profile() || matches!(kind, RefineryRebornKind::Rune) {
            0
        } else {
            REBORN_GOLD_COST
        };
        if !preview_only
            && reborn_gold_cost > 0
            && self.currency(CurrencyType::Gold) < reborn_gold_cost
        {
            return Err(PlayerError::InsufficientCurrency {
                currency: CurrencyType::Gold.vnsg2_key(),
                available: self.currency(CurrencyType::Gold),
                required: reborn_gold_cost,
            });
        }

        let (mut reward_currencies, mut reward_items) = (BTreeMap::new(), BTreeMap::new());
        let (mut reset_hid, mut reset_item_id, mut bag_deltas) = (None, None, BagDelta::new());

        match kind {
            RefineryRebornKind::Hero | RefineryRebornKind::OrangeHero => {
                let hero = self.validate_hero_removable(target_id)?;
                let preserve_dest = keep_destiny.unwrap_or(false);
                let quality_tiers = hero.gold_rank
                    + hero.gold_level
                    + hero.dark_gold_rank
                    + hero.dark_gold_level
                    + hero.purple_gold_rank
                    + hero.purple_gold_level
                    + hero.color_gold_rank
                    + hero.color_gold_level
                    + hero.nirvana_gold_rank
                    + hero.nirvana_gold_level
                    + hero.gild_gold_rank
                    + hero.gild_gold_level
                    + hero.iron_gold_rank
                    + hero.iron_gold_level;
                if !(hero.level > 1
                    || hero.exp > 0
                    || hero.evolve_level > 0
                    || hero.upgrade_level > 0
                    || hero.awake_rank > 0
                    || hero.awake_level > 0
                    || hero.hero_star_level > 1
                    || quality_tiers > 0
                    || (!preserve_dest && hero.destiny > 0))
                {
                    return Err(PlayerError::InvalidParameter(format!(
                        "hero hid={target_id} is already Lv.1 with zero invested resources"
                    )));
                }
                if hero.level > 1 || hero.exp > 0 {
                    let invested_exp = hero
                        .exp
                        .max(u64::from(hero.level.saturating_sub(1)) * 1_000);
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += invested_exp;
                    for (pill_tid, cnt) in split_exp_into_pills(invested_exp) {
                        *reward_items.entry(pill_tid).or_insert(0) += cnt;
                    }
                }
                if hero.evolve_level > 0 {
                    *reward_items.entry(10_010).or_insert(0) += hero.evolve_level * 50;
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) +=
                        u64::from(hero.evolve_level) * 10_000;
                    if hero.evolve_level >= 4 && (100..10_000).contains(&hero.htid) {
                        let frag_tid = 50_000 + (hero.htid % 10_000);
                        if classify_template_id(frag_tid).is_ok() {
                            let per_copy = gserver_data::hero_by_htid(hero.htid)
                                .map_or(80, |h| u32::from(h.fragment_count));
                            *reward_items.entry(frag_tid).or_insert(0) +=
                                (hero.evolve_level - 3) * per_copy;
                        }
                    }
                }
                if hero.upgrade_level > 0 {
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) +=
                        u64::from(hero.upgrade_level) * 20_000;
                }
                if hero.awake_rank > 0 || hero.awake_level > 0 {
                    *reward_currencies
                        .entry(CurrencyType::AwakeArmCoin)
                        .or_insert(0) += u64::from(hero.awake_rank * 500 + hero.awake_level * 100);
                }
                if !preserve_dest && hero.destiny > 0 {
                    *reward_items.entry(10_015).or_insert(0) += hero.destiny * 10;
                }
                if quality_tiers > 0 {
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) +=
                        u64::from(quality_tiers) * 25_000;
                    *reward_items.entry(10_010).or_insert(0) += quality_tiers * 20;
                }
                if !preview_only {
                    if reborn_gold_cost > 0 {
                        self.consume_currency(CurrencyType::Gold, reborn_gold_cost, now_ts)?;
                    }
                    let h = self
                        .heroes
                        .get_mut(&target_id)
                        .ok_or(PlayerError::HeroNotFound(target_id))?;
                    (
                        h.level,
                        h.exp,
                        h.evolve_level,
                        h.upgrade_level,
                        h.awake_rank,
                        h.awake_level,
                        h.hero_star_level,
                        h.hero_star_pos,
                    ) = (1, 0, 0, 0, 0, 0, 1, 0);
                    (
                        h.gold_rank,
                        h.gold_level,
                        h.dark_gold_rank,
                        h.dark_gold_level,
                    ) = (0, 0, 0, 0);
                    (
                        h.purple_gold_rank,
                        h.purple_gold_level,
                        h.color_gold_rank,
                        h.color_gold_level,
                    ) = (0, 0, 0, 0);
                    (
                        h.nirvana_gold_rank,
                        h.nirvana_gold_level,
                        h.gild_gold_rank,
                        h.gild_gold_level,
                    ) = (0, 0, 0, 0);
                    (h.iron_gold_rank, h.iron_gold_level) = (0, 0);
                    if !preserve_dest {
                        h.destiny = 0;
                    }
                }
                reset_hid = Some(target_id);
            }
            RefineryRebornKind::HeroPill => {
                let hero = self
                    .heroes
                    .get(&target_id)
                    .ok_or(PlayerError::HeroNotFound(target_id))?;
                let (norm_rank, norm_level, cur_cfg_id, _, cur_pill_map) =
                    hero.normalized_pill_view();
                let level_steps = if norm_rank >= 7 {
                    35
                } else {
                    norm_rank * 5 + norm_level
                };
                let pill_cnt = level_steps + (cur_pill_map.len() as u32);
                if pill_cnt == 0 {
                    return Err(PlayerError::InvalidParameter(
                        "hero has no inlaid pills to reborn".into(),
                    ));
                }
                if level_steps > 0 {
                    for cfg_id in 1..=level_steps.min(35) {
                        for &(ptid, qty) in pill_config_cost_items(cfg_id) {
                            *reward_items.entry(ptid).or_insert(0) += qty;
                        }
                        let stones = crate::models::pill_config_level_stone_cost(cfg_id);
                        if stones > 0 {
                            *reward_items.entry(10_029).or_insert(0) += stones;
                        }
                    }
                }
                let cur_costs = pill_config_cost_items(cur_cfg_id);
                for (pos_str, val) in &cur_pill_map {
                    let pos = pos_str
                        .parse::<usize>()
                        .unwrap_or(1)
                        .clamp(1, cur_costs.len());
                    let fallback_tid = cur_costs[pos - 1].0;
                    let pill_tid = val
                        .as_u64()
                        .and_then(|v| u32::try_from(v).ok())
                        .filter(|&t| is_authentic_item_pill_tid(t))
                        .unwrap_or(fallback_tid);
                    *reward_items.entry(pill_tid).or_insert(0) += 1;
                }
                *reward_currencies.entry(CurrencyType::Copper).or_insert(0) +=
                    u64::from(pill_cnt) * 5_000;
                if !preview_only {
                    if reborn_gold_cost > 0 {
                        self.consume_currency(CurrencyType::Gold, reborn_gold_cost, now_ts)?;
                    }
                    let h = self
                        .heroes
                        .get_mut(&target_id)
                        .ok_or(PlayerError::HeroNotFound(target_id))?;
                    (h.hero_pill_rank, h.hero_pill_level) = (0, 0);
                    h.va_inlay.clear();
                }
                reset_hid = Some(target_id);
            }
            RefineryRebornKind::Dress => {
                if let Ok(gid) = self.resolve_bag_gid_by_id_or_gid(target_id) {
                    let item = self.inventory.get_by_gid(gid).cloned().expect("resolved");
                    let lv = item
                        .va_item_text
                        .get("dress_level")
                        .or_else(|| item.va_item_text.get("reinforce_level"))
                        .and_then(JsonValue::as_u64)
                        .unwrap_or(1) as u32;
                    if lv <= 1 {
                        return Err(PlayerError::InvalidParameter(
                            "dress item is already Lv.1".into(),
                        ));
                    }
                    let (ess, cop) = super::dress_reborn_refund(lv);
                    *reward_items.entry(10_015).or_insert(0) += ess;
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += cop;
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
                    let fid = u32::try_from(target_id).map_err(|_| {
                        PlayerError::ItemNotFound(format!("dress id={target_id} not found"))
                    })?;
                    let lv = self.dress_info.get(&fid).copied().ok_or_else(|| {
                        PlayerError::ItemNotFound(format!("dress {fid} not in dress_info"))
                    })?;
                    if lv <= 1 {
                        return Err(PlayerError::InvalidParameter(
                            "dress is already Lv.1".into(),
                        ));
                    }
                    let (ess, cop) = super::dress_reborn_refund(lv);
                    *reward_items.entry(10_015).or_insert(0) += ess;
                    *reward_currencies.entry(CurrencyType::Copper).or_insert(0) += cop;
                    if !preview_only {
                        if reborn_gold_cost > 0 {
                            self.consume_currency(CurrencyType::Gold, reborn_gold_cost, now_ts)?;
                        }
                        self.dress_info.insert(fid, 1);
                        self.recalculate_fight_force();
                    }
                }
            }
            RefineryRebornKind::Rune => {
                let item =
                    self.peek_item_anywhere(target_id)
                        .map(|(it, _)| it)
                        .or_else(|_| {
                            let gid = self.resolve_bag_gid_by_id_or_gid(target_id)?;
                            self.inventory.get_by_gid(gid).cloned().ok_or_else(|| {
                                PlayerError::ItemNotFound(format!("gid={gid} missing"))
                            })
                        })?;
                let rune_val = va_u32(&item, "rune_id", 0).max(va_u32(&item, "runeId", 0));
                if rune_val == 0 {
                    return Err(PlayerError::InvalidParameter(format!(
                        "item item_id={} has no rune to reborn",
                        item.item_id
                    )));
                }
                let rune_tier = if rune_val >= 1_000_000 {
                    (rune_val % 100).max(1)
                } else {
                    rune_val
                };
                for lv in 1..=rune_tier {
                    if let Some((cid, cnum)) = gserver_data::equip_progression::rune_arm_cost(lv) {
                        if cid > 0 && cnum > 0 {
                            *reward_items.entry(cid).or_insert(0) += cnum;
                        }
                    }
                }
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
                let item = self
                    .inventory
                    .get_by_gid(gid)
                    .cloned()
                    .ok_or_else(|| PlayerError::ItemNotFound(format!("gid={gid} missing")))?;
                if item.is_locked() || self.formation.is_item_equipped(item.item_id) {
                    return Err(PlayerError::ResourceLockedOrDeployed(format!(
                        "item item_id={} is locked or equipped",
                        item.item_id
                    )));
                }
                let (class, _) = classify_template_id(item.item_template_id)?;
                self.accumulate_item_refund(
                    &item,
                    false,
                    &mut reward_currencies,
                    &mut reward_items,
                );
                if reward_currencies.is_empty() && reward_items.is_empty() {
                    return Err(PlayerError::InvalidParameter(format!(
                        "item item_id={} is already at base level with zero invested resources",
                        item.item_id
                    )));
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
                                "quality_gold_rank",
                                "quality_gold_level",
                                "quality_red_rank",
                                "quality_red_level",
                                "break_level",
                                "godArm_lock",
                                "godArm_real_wash",
                                "godArm_real_wash_count",
                                "gold_rank",
                                "gold_level",
                                "dark_gold_rank",
                                "dark_gold_level",
                                "purple_gold_rank",
                                "purple_gold_level",
                                "color_gold_rank",
                                "color_gold_level",
                                "nirvana_gold_rank",
                                "nirvana_gold_level",
                                "gild_gold_rank",
                                "gild_gold_level",
                                "iron_gold_rank",
                                "iron_gold_level",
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
        let (reward_dict, reward_triplets) =
            build_refinery_reward_views(&reward_currencies, &reward_items);
        Ok(RefineryOutcome {
            gold_spent,
            reward_currencies,
            reward_items,
            reward_dict,
            reward_triplets,
            removed_hids: Vec::new(),
            reset_hid,
            reset_item_id,
            bag_deltas,
        })
    }

    fn accumulate_item_refund(
        &self,
        item: &BagItem,
        include_base_melt_value: bool,
        currencies: &mut BTreeMap<CurrencyType, u64>,
        items: &mut BTreeMap<u32, u32>,
    ) {
        let Ok((class, _)) = classify_template_id(item.item_template_id) else {
            return;
        };
        let reinf_lv = va_u32(item, "reinforce_level", 1);
        let reinf_cost = item
            .va_item_text
            .get("reinforce_cost")
            .and_then(JsonValue::as_u64)
            .unwrap_or_else(|| u64::from(reinf_lv.saturating_sub(1)) * 2_000);
        let prog_lv = va_u32(item, "progress_level", 0);
        let prog_exp = va_u32(item, "progress_exp", 0);
        let up_lv = va_u32(item, "upgrade_level", 0);
        let star_lv = va_u32(item, "star_level", 0);
        let total_exp = va_u64(item, "total_exp", 0);

        if reinf_cost > 0 {
            *currencies.entry(CurrencyType::Copper).or_insert(0) += reinf_cost;
        }
        let mut add_cur = |ct: CurrencyType, amt: u64| {
            if amt > 0 {
                *currencies.entry(ct).or_insert(0) += amt;
            }
        };

        match class {
            ItemClass::Arm => {
                if include_base_melt_value {
                    add_cur(
                        CurrencyType::Copper,
                        default_sell_copper_per_unit(item.item_template_id, class),
                    );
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
                    let rune_tier = if rune_val >= 1_000_000 {
                        (rune_val % 100).max(1)
                    } else {
                        rune_val
                    };
                    add_cur(CurrencyType::Copper, u64::from(rune_tier) * 5_000);
                }
            }
            ItemClass::Treasure => {
                if include_base_melt_value {
                    add_cur(CurrencyType::Copper, 15_000);
                }
                let reinf_exp = va_u64(item, "reinforce_exp", 0);
                if reinf_cost == 0 && (reinf_lv > 1 || reinf_exp > 0) {
                    add_cur(
                        CurrencyType::Copper,
                        u64::from(reinf_lv.saturating_sub(1)) * 5_000 + reinf_exp * 10,
                    );
                }
                if prog_lv > 0 {
                    *items.entry(10_014).or_insert(0) += prog_lv * 10;
                }
            }
            ItemClass::Awake => {
                if include_base_melt_value {
                    add_cur(CurrencyType::AwakeArmCoin, 500);
                }
                if reinf_lv > 1 || prog_lv > 0 {
                    add_cur(
                        CurrencyType::AwakeArmCoin,
                        u64::from(reinf_lv.saturating_sub(1)) * 100 + u64::from(prog_lv) * 300,
                    );
                    if prog_lv > 0 {
                        *items.entry(10_015).or_insert(0) += prog_lv * 5;
                    }
                }
            }
            ItemClass::Pet => {
                if include_base_melt_value {
                    add_cur(CurrencyType::PetCoin, 500);
                }
                let pet_exp = va_u64(item, "reinforce_exp", 0).max(va_u64(item, "exp", 0));
                let exp_steps = if reinf_lv <= 1 && pet_exp > 0 {
                    (pet_exp / 100).max(1)
                } else {
                    u64::from(reinf_lv.saturating_sub(1))
                };
                add_cur(
                    CurrencyType::PetCoin,
                    exp_steps * 100 + u64::from(prog_lv.saturating_sub(1)) * 300,
                );
            }
            ItemClass::Spirit => {
                let qty = u64::from(item.item_num.max(1));
                let base_unit = u64::from(Self::spirit_material_base_exp(item.item_template_id));
                let reinf_exp = item
                    .va_item_text
                    .get("reinforce_exp")
                    .and_then(JsonValue::as_u64)
                    .unwrap_or(0);
                if include_base_melt_value {
                    add_cur(CurrencyType::SpiritCoin, base_unit.saturating_mul(qty));
                }
                add_cur(
                    CurrencyType::SpiritCoin,
                    reinf_exp.max(total_exp).saturating_mul(qty) + u64::from(prog_lv) * 500,
                );
            }
            ItemClass::GodArm => {
                if include_base_melt_value {
                    add_cur(CurrencyType::GodarmCoin, 500);
                }
                add_cur(
                    CurrencyType::GodarmCoin,
                    u64::from(up_lv) * 150 + u64::from(prog_lv) * 400,
                );
                if let Some(cost_obj) = item
                    .va_item_text
                    .get("godArm_wash_cost")
                    .and_then(JsonValue::as_object)
                {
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
                if include_base_melt_value {
                    add_cur(CurrencyType::GodanimalCoin, 500);
                }
                let ga_exp = va_u64(item, "reinforce_exp", 0).max(va_u64(item, "exp", 0));
                let exp_steps = if reinf_lv <= 1 && ga_exp > 0 {
                    (ga_exp / 100).max(1)
                } else {
                    u64::from(reinf_lv.saturating_sub(1))
                };
                add_cur(
                    CurrencyType::GodanimalCoin,
                    exp_steps * 150 + u64::from(prog_lv + star_lv) * 400,
                );
            }
            ItemClass::Brochure => {
                if include_base_melt_value {
                    add_cur(CurrencyType::BrochureCoin, 300);
                }
                add_cur(
                    CurrencyType::BrochureCoin,
                    u64::from(reinf_lv + prog_lv) * 200,
                );
            }
            ItemClass::SoulStone | ItemClass::SoulJade => {
                let wash_num = va_u64(item, "wash_num", 0);
                if reinf_lv > 1 || prog_lv > 0 || up_lv > 0 || star_lv > 0 || wash_num > 0 {
                    add_cur(
                        CurrencyType::Copper,
                        u64::from(reinf_lv.saturating_sub(1) + prog_lv + up_lv + star_lv) * 20_000,
                    );
                    add_cur(
                        CurrencyType::HunshixilianCoin,
                        wash_num * 30 + u64::from(prog_lv + up_lv) * 20,
                    );
                }
            }
            _ => {
                if include_base_melt_value {
                    add_cur(CurrencyType::Copper, 5_000);
                }
                add_cur(
                    CurrencyType::Copper,
                    u64::from(reinf_lv.saturating_sub(1) + prog_lv + up_lv + star_lv) * 5_000,
                );
            }
        }
    }
}
