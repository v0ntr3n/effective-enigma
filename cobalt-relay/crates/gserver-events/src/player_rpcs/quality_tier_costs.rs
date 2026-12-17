//! Authentic per-tier material & currency cost tables and atomic deduction helpers for
//! hero & equipment quality-tier promotions (`heroGold.*`, `heroRed.*`, `darkGold.*`,
//! `purpleGold.*`, `colorGold.*`, `trayGold.*`, `nirvanaGold.*`, `gildGold.*`, `ironGold.*`,
//! and `forge.to*` / `forge.oneKeyTo*` / `forge.add*Gift` / `forge.reset*Gift` / `forge.change*Route`).
//!
//! Item TIDs and quantities come from the official VNG SQLite tables:
//! `hero_gold.db`, `darkGold.db`, `purpleGold.db`, `colorGold.db`, `trayGold.db`,
//! `gildGold.db`, `ironGold.db`, and `item.db`.

use crate::rpc_ctx::{bag_delta_from_upserted, resolve_bag_gid};
use gserver_player::{
    BagDelta, BagItem, BagType, CurrencyType, HeroInstance, JsonValue as PlayerJson, PlayerError,
    PlayerProfile,
};

use super::quality_tier::{item_category_for_tid, QualityTierSpec};

pub(super) struct TierStepCost {
    pub(super) item_tid: u32,
    pub(super) item_qty: u32,
    pub(super) copper: u64,
}

/// Authentic per-step hero quality-tier promotion cost (`item_tid`, `qty`, `copper`).
pub(super) fn hero_tier_step_cost(forge_tag: &str, cur_rank: u32) -> TierStepCost {
    let scale = cur_rank.saturating_add(1).min(6);
    match forge_tag {
        "Red" => TierStepCost {
            item_tid: 10_010,
            item_qty: 20 * scale,
            copper: 50_000 * u64::from(scale),
        },
        "Gold" => TierStepCost {
            item_tid: 18_201,
            item_qty: 40 * scale,
            copper: 100_000 * u64::from(scale),
        },
        "DarkGold" => TierStepCost {
            item_tid: 18_234,
            item_qty: 40 * scale,
            copper: 200_000 * u64::from(scale),
        },
        "PurpleGold" => TierStepCost {
            item_tid: 19_062,
            item_qty: 50 * scale,
            copper: 200_000 * u64::from(scale),
        },
        "ColorGold" => TierStepCost {
            item_tid: 19_108,
            item_qty: 50 * scale,
            copper: 200_000 * u64::from(scale),
        },
        "NirvanaGold" | "TrayGold" => TierStepCost {
            item_tid: 19_141,
            item_qty: 25 * scale,
            copper: 500_000 * u64::from(scale),
        },
        "GildGold" => TierStepCost {
            item_tid: 19_175,
            item_qty: 25 * scale,
            copper: 500_000 * u64::from(scale),
        },
        "IronGold" => TierStepCost {
            item_tid: 19_248,
            item_qty: 40 * scale,
            copper: 500_000 * u64::from(scale),
        },
        _ => TierStepCost {
            item_tid: 18_201,
            item_qty: 20,
            copper: 50_000,
        },
    }
}

/// Authentic per-step equipment/companion quality-tier promotion cost (`item_tid`, `qty`, `copper`).
pub(super) fn item_tier_step_cost(category: &str, forge_tag: &str, cur_rank: u32) -> TierStepCost {
    let scale = cur_rank.saturating_add(1).min(6);
    match forge_tag {
        "Red" => TierStepCost {
            item_tid: 10_021,
            item_qty: if category == "GodArm" { 0 } else { 50 * scale },
            copper: 200_000 * u64::from(scale),
        },
        "Gold" => TierStepCost {
            item_tid: 18_219,
            item_qty: if category == "GodArm" { 0 } else { 50 * scale },
            copper: 50_000 * u64::from(scale),
        },
        "DarkGold" => {
            let (tid, qty) = match category {
                "Treasure" | "Awake" => (18_236, 30),
                "Brochure" => (19_046, 30),
                _ => (19_038, 10),
            };
            TierStepCost {
                item_tid: tid,
                item_qty: qty * scale,
                copper: 200_000,
            }
        }
        "PurpleGold" => {
            let (tid, qty, coin) = match category {
                "Treasure" => (19_083, 50, 400_000),
                "Brochure" => (19_046, 30, 200_000),
                _ => (19_038, 10, 200_000),
            };
            TierStepCost {
                item_tid: tid,
                item_qty: qty * scale,
                copper: coin,
            }
        }
        "ColorGold" => TierStepCost {
            item_tid: 19_105,
            item_qty: 10 * scale,
            copper: 200_000,
        },
        "NirvanaGold" | "TrayGold" => TierStepCost {
            item_tid: 19_166,
            item_qty: 10 * scale,
            copper: 500_000,
        },
        "GildGold" => TierStepCost {
            item_tid: 19_202,
            item_qty: 10 * scale,
            copper: 500_000,
        },
        "IronGold" => TierStepCost {
            item_tid: 19_248,
            item_qty: 20 * scale,
            copper: 500_000,
        },
        _ => TierStepCost {
            item_tid: 18_219,
            item_qty: 20,
            copper: 50_000,
        },
    }
}

/// Validates and atomically deducts a single quality-tier step's item + Copper cost,
/// merging the removed items into `delta`.
pub(super) fn deduct_tier_step(
    p: &mut PlayerProfile,
    cost: &TierStepCost,
    now_ts: u64,
    delta: &mut BagDelta,
) -> Result<(), PlayerError> {
    if cost.item_qty > 0 {
        let have = p.inventory.count_by_template(cost.item_tid);
        if have < u64::from(cost.item_qty) {
            return Err(PlayerError::InsufficientItemCount {
                template_id: cost.item_tid,
                required: u64::from(cost.item_qty),
                available: have,
            });
        }
    }
    if cost.copper > 0 {
        let copper = p.currency(CurrencyType::Copper);
        if copper < cost.copper {
            return Err(PlayerError::InsufficientCurrency {
                currency: CurrencyType::Copper.vnsg2_key(),
                required: cost.copper,
                available: copper,
            });
        }
    }
    if cost.item_qty > 0 {
        let (_, rm_delta) = p.remove_item_by_template_with_delta(cost.item_tid, cost.item_qty)?;
        delta.merge(rm_delta);
    }
    if cost.copper > 0 {
        p.consume_currency(CurrencyType::Copper, cost.copper, now_ts)?;
    }
    Ok(())
}

/// Checks whether a hero has unspent talent gift points for the given gift tier.
pub(super) fn validate_hero_gift_points(
    h: &HeroInstance,
    gift_key: &str,
) -> Result<(), PlayerError> {
    let (rank, level, gm) = match gift_key {
        "nirvana_gold_gift" | "tray_gold_gift" => (
            h.nirvana_gold_rank,
            h.nirvana_gold_level,
            &h.va_nirvana_gold_gift,
        ),
        "gild_gold_gift" => (h.gild_gold_rank, h.gild_gold_level, &h.va_gild_gold_gift),
        "iron_gold_gift" => (h.iron_gold_rank, h.iron_gold_level, &h.va_iron_gold_gift),
        _ => (h.color_gold_rank, h.color_gold_level, &h.va_color_gold_gift),
    };
    let earned = rank
        .saturating_mul(12)
        .saturating_add(level)
        .saturating_mul(2);
    let spent: u32 = gm
        .values()
        .map(|v| v.as_i64().unwrap_or(0).max(0) as u32)
        .sum();
    if spent >= earned {
        return Err(PlayerError::InvalidParameter(
            "insufficient_gift_points".into(),
        ));
    }
    Ok(())
}

/// Checks whether an item has unspent talent gift points for the given gift tier.
fn validate_item_gift_points(
    it: &BagItem,
    equip_rank_key: &str,
    equip_level_key: &str,
    gift_key: &str,
    levels_per_rank: u32,
) -> Result<(), PlayerError> {
    let rank = it
        .va_item_text
        .get(equip_rank_key)
        .and_then(PlayerJson::as_i64)
        .unwrap_or(0)
        .max(0) as u32;
    let level = it
        .va_item_text
        .get(equip_level_key)
        .and_then(PlayerJson::as_i64)
        .unwrap_or(0)
        .max(0) as u32;
    let earned = rank
        .saturating_mul(levels_per_rank.max(1))
        .saturating_add(level)
        .saturating_mul(2);
    let arr_key = format!("{gift_key}_arr");
    let va_key = format!("va_{gift_key}");
    let spent: u32 = it
        .va_item_text
        .get(&arr_key)
        .or_else(|| it.va_item_text.get(&va_key))
        .and_then(PlayerJson::as_object)
        .map(|m| {
            m.values()
                .map(|v| v.as_i64().unwrap_or(0).max(0) as u32)
                .sum()
        })
        .unwrap_or(0);
    if spent >= earned {
        return Err(PlayerError::InvalidParameter(
            "insufficient_gift_points".into(),
        ));
    }
    Ok(())
}

fn transition_for_forge_tag(tag: &str) -> Option<gserver_data::equip_progression::EquipTransition> {
    use gserver_data::equip_progression::EquipTransition as T;
    match tag {
        "Red" => Some(T::Red),
        "Gold" => Some(T::Gold),
        "DarkGold" => Some(T::DarkGold),
        "PurpleGold" => Some(T::PurpleGold),
        "ColorGold" => Some(T::ColorGold),
        "NirvanaGold" | "TrayGold" => Some(T::TrayGold),
        "GildGold" => Some(T::GildGold),
        "IronGold" => Some(T::IronGold),
        _ => None,
    }
}

fn gift_arr_key(gk: &str) -> String {
    format!("{gk}_arr")
}

fn apply_item_tier_promotion(
    it: &mut BagItem,
    spec: &QualityTierSpec,
    m: &str,
    arg1_u32: u32,
    steps_to_apply: u32,
) {
    if (m.starts_with("forge.choose") || m.starts_with("forge.change")) && m.contains("Route") {
        let rk = spec.route_key.unwrap_or("color_gold_route");
        it.va_item_text
            .insert(rk.into(), PlayerJson::from(arg1_u32.max(1)));
        return;
    }
    if m.starts_with("forge.reset") && m.contains("Gift") {
        if let Some(gk) = spec.gift_key {
            it.va_item_text
                .insert(format!("va_{gk}"), PlayerJson::empty_object());
            it.va_item_text
                .insert(gift_arr_key(gk), PlayerJson::empty_object());
        }
        if let Some(rk) = spec.route_key {
            it.va_item_text.insert(rk.into(), PlayerJson::from(0u32));
        }
        return;
    }
    if m.starts_with("forge.add") && m.contains("Gift") {
        let gk = spec.gift_key.unwrap_or("color_gold_gift");
        let arr_key = gift_arr_key(gk);
        let va_key = format!("va_{gk}");
        let mut gmap = it
            .va_item_text
            .get(&arr_key)
            .or_else(|| it.va_item_text.get(&va_key))
            .and_then(PlayerJson::as_object)
            .cloned()
            .unwrap_or_default();
        let k = arg1_u32.max(1).to_string();
        let cur = gmap.get(&k).and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
        gmap.insert(k, PlayerJson::from(cur.saturating_add(1)));
        let obj = PlayerJson::Object(gmap);
        it.va_item_text.insert(va_key, obj.clone());
        it.va_item_text.insert(arr_key, obj);
        return;
    }

    let category = item_category_for_tid(it.item_template_id);
    let (max_rank, levels_per_rank) =
        gserver_data::equip_progression::item_tier_rank_levels(category, spec.forge_tag);

    let cur_rank = it
        .va_item_text
        .get(spec.equip_rank_key)
        .and_then(PlayerJson::as_i64)
        .unwrap_or(0)
        .max(0) as u32;
    let cur_level = it
        .va_item_text
        .get(spec.equip_level_key)
        .and_then(PlayerJson::as_i64)
        .unwrap_or(0)
        .max(0) as u32;

    let mut next_rank = cur_rank;
    let mut next_level = cur_level;
    for _ in 0..steps_to_apply.max(1) {
        if next_rank >= max_rank {
            next_rank = max_rank;
            next_level = 0;
            break;
        }
        next_level = next_level.saturating_add(1);
        if next_level >= levels_per_rank {
            next_rank = next_rank.saturating_add(1).min(max_rank);
            next_level = 0;
        }
    }

    let stored_level = if spec.forge_tag == "Red" && levels_per_rank == 1 {
        next_rank
    } else {
        next_level
    };
    it.va_item_text
        .insert(spec.equip_rank_key.into(), PlayerJson::from(next_rank));
    it.va_item_text
        .insert(spec.equip_level_key.into(), PlayerJson::from(stored_level));
    if let Some(rk) = spec.route_key {
        it.va_item_text
            .entry(rk.into())
            .or_insert_with(|| PlayerJson::from(1u32));
    }

    if category == "GodArm" && matches!(spec.forge_tag, "Red" | "Gold") {
        it.va_item_text
            .insert("godArm_va_gem".into(), PlayerJson::empty_object());
    }

    match spec.forge_tag {
        "Red" => {
            if category == "GodArm" {
                it.va_item_text
                    .insert("godArm_red_rank".into(), PlayerJson::from(next_rank));
            } else if category == "GodAnimal" {
                it.va_item_text
                    .insert("godAnimal_red_rank".into(), PlayerJson::from(next_rank));
                it.va_item_text
                    .insert("godAnimal_red_level".into(), PlayerJson::from(next_level));
            }
            if matches!(category, "Arm" | "Treasure" | "Awake") {
                it.va_item_text
                    .entry("star_level".into())
                    .or_insert_with(|| PlayerJson::from(0u32));
            }
        }
        "Gold" => {
            if category == "GodArm" {
                it.va_item_text
                    .insert("godArm_gold_rank".into(), PlayerJson::from(next_rank));
            } else if category == "GodAnimal" {
                it.va_item_text
                    .insert("godAnimal_gold_rank".into(), PlayerJson::from(next_rank));
                it.va_item_text
                    .insert("godAnimal_gold_level".into(), PlayerJson::from(next_level));
            }
        }
        _ => {}
    }

    if next_rank >= max_rank {
        if let Some(tr) = transition_for_forge_tag(spec.forge_tag) {
            let old_tid = it.item_template_id;
            if let Some(new_tid) = gserver_data::equip_progression::next_evolution_tid(old_tid, tr)
            {
                if spec.forge_tag == "Red" {
                    it.va_item_text
                        .insert("to_red_tid".into(), PlayerJson::from(old_tid));
                }
                it.item_template_id = new_tid;
            }
        }
    }
}

fn snapshot_item_anywhere(p: &PlayerProfile, tid_u64: u64) -> Option<BagItem> {
    if let Some(gid) = resolve_bag_gid(p, tid_u64) {
        if let Some(it) = BagType::from_gid(gid)
            .and_then(|bt| p.inventory.bags.get(&bt))
            .and_then(|s| s.get(&gid))
        {
            return Some(it.clone());
        }
    }
    p.formation
        .iter_equipped_items()
        .find(|it| it.item_id == tid_u64 || (it.gid > 0 && u64::from(it.gid) == tid_u64))
        .cloned()
}

pub(super) fn promote_item_quality_tier_anywhere(
    p: &mut PlayerProfile,
    tid_u64: u64,
    spec: &QualityTierSpec,
    m: &str,
    arg1_u32: u32,
    now_ts: u64,
) -> Result<BagDelta, PlayerError> {
    let snap = snapshot_item_anywhere(p, tid_u64)
        .ok_or_else(|| PlayerError::ItemNotFound(tid_u64.to_string()))?;
    let category = item_category_for_tid(snap.item_template_id);
    let (max_rank, levels_per_rank) =
        gserver_data::equip_progression::item_tier_rank_levels(category, spec.forge_tag);
    let mut delta = BagDelta::new();
    let mut steps_done = 1u32;

    if m.starts_with("forge.reset") && m.contains("Gift") {
        p.consume_currency(CurrencyType::Gold, 200, now_ts)?;
    } else if m.starts_with("forge.change") && m.contains("Route") {
        p.consume_currency(CurrencyType::Gold, 100, now_ts)?;
    } else if m.starts_with("forge.choose") && m.contains("Route") {
        let cur_r = spec
            .route_key
            .and_then(|rk| snap.va_item_text.get(rk))
            .and_then(PlayerJson::as_i64)
            .unwrap_or(0);
        if cur_r > 0 {
            p.consume_currency(CurrencyType::Gold, 100, now_ts)?;
        }
    } else if m.starts_with("forge.add") && m.contains("Gift") {
        let gk = spec.gift_key.unwrap_or("color_gold_gift");
        validate_item_gift_points(
            &snap,
            spec.equip_rank_key,
            spec.equip_level_key,
            gk,
            levels_per_rank,
        )?;
    } else {
        let cur_rank = snap
            .va_item_text
            .get(spec.equip_rank_key)
            .and_then(PlayerJson::as_i64)
            .unwrap_or(0)
            .max(0) as u32;
        let has_pending_tid_evolution =
            transition_for_forge_tag(spec.forge_tag).is_some_and(|tr| {
                gserver_data::equip_progression::next_evolution_tid(snap.item_template_id, tr)
                    .is_some()
            });
        if cur_rank >= max_rank && !has_pending_tid_evolution {
            return Err(PlayerError::InvalidParameter("max_rank_reached".into()));
        }
        let cur_level = snap
            .va_item_text
            .get(spec.equip_level_key)
            .and_then(PlayerJson::as_i64)
            .unwrap_or(0)
            .max(0) as u32;
        let max_steps = if m.starts_with("forge.oneKeyTo") && levels_per_rank > 1 {
            levels_per_rank.saturating_sub(cur_level).max(1)
        } else {
            1
        };
        let step_cost = item_tier_step_cost(category, spec.forge_tag, cur_rank);
        deduct_tier_step(p, &step_cost, now_ts, &mut delta)?;
        steps_done = 1;
        for _ in 1..max_steps {
            if deduct_tier_step(p, &step_cost, now_ts, &mut delta).is_err() {
                break;
            }
            steps_done += 1;
        }
    }

    let mut bag_upserted = Vec::new();
    let mut found = false;
    if let Some(gid) = resolve_bag_gid(p, tid_u64) {
        if let Some(bt) = BagType::from_gid(gid) {
            if let Some(it) = p.inventory.bags.get_mut(&bt).and_then(|s| s.get_mut(&gid)) {
                apply_item_tier_promotion(it, spec, m, arg1_u32, steps_done);
                bag_upserted.push(it.clone());
                found = true;
            }
        }
    }
    if !found {
        for it in p.formation.iter_equipped_items_mut() {
            if it.item_id == tid_u64 || (it.gid > 0 && u64::from(it.gid) == tid_u64) {
                apply_item_tier_promotion(it, spec, m, arg1_u32, steps_done);
                found = true;
            }
        }
    }
    if !found {
        return Err(PlayerError::ItemNotFound(tid_u64.to_string()));
    }
    p.recalculate_fight_force();
    delta.merge(bag_delta_from_upserted(bag_upserted));
    Ok(delta)
}
