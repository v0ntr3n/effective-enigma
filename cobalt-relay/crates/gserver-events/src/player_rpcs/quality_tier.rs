use crate::rpc_ctx::*;
use gserver_player::{
    BagDelta, BagItem, BagType, CurrencyType, HeroInstance, JsonValue as PlayerJson, PlayerError,
    PlayerProfile, RefineryDecomposeKind, RefineryRebornKind,
};
use gserver_protocol::{RpcRequest, Value};

pub(super) fn decompose_kind_for_method(m: &str) -> Option<(RefineryDecomposeKind, bool, bool)> {
    let (base, preview) = m.strip_suffix("Preview").map_or((m, false), |s| (s, true));
    let (kind, ret_triplets) = match base {
        "refinery.refineryHeroes" | "refinery.refineryHeros" | "refinery.refineryHero" => {
            (RefineryDecomposeKind::Heroes, false)
        }
        "refinery.refineryArm" => (RefineryDecomposeKind::Arm, false),
        "refinery.refineryTreasure" => (RefineryDecomposeKind::Treasure, false),
        "refinery.refineryAwake" | "refinery.refineryAwakeItem" => {
            (RefineryDecomposeKind::Awake, false)
        }
        "refinery.refineryPet" => (RefineryDecomposeKind::Pet, false),
        "refinery.refinerySpirit" => (RefineryDecomposeKind::Spirit, false),
        "refinery.resolveSpirit" | "spirit.resolveSpirit" => {
            (RefineryDecomposeKind::ResolveSpirit, false)
        }
        "refinery.refineryGodArm" => (RefineryDecomposeKind::GodArm, false),
        "refinery.refineryGodAnimal" | "refinery.refineryTopAnimal" => {
            (RefineryDecomposeKind::GodAnimal, false)
        }
        "refinery.refineryBrochures" | "refinery.refineryBrochure" => {
            (RefineryDecomposeKind::Brochures, false)
        }
        "refinery.refineryYanWu" => (RefineryDecomposeKind::YanWu, false),
        "soulSkill.refinery" | "refinery.refinerySoulSkill" => {
            (RefineryDecomposeKind::SoulSkill, true)
        }
        _ => return None,
    };
    Some((kind, preview, ret_triplets))
}

pub(super) fn reborn_kind_for_method(m: &str) -> Option<(RefineryRebornKind, bool, bool)> {
    let (base, preview) = m
        .strip_suffix("Preview")
        .or_else(|| m.strip_suffix("CostShow"))
        .map_or((m, false), |s| (s, true));
    let (kind, ret_triplets) = match base {
        "refinery.rebornHero" => (RefineryRebornKind::Hero, false),
        "refinery.rebornOrangeHero" => (RefineryRebornKind::OrangeHero, false),
        "refinery.rebornArm" => (RefineryRebornKind::Arm, false),
        "refinery.rebornTreasure" => (RefineryRebornKind::Treasure, false),
        "refinery.rebornAwake" | "refinery.rebornAwakeItem" => (RefineryRebornKind::Awake, false),
        "refinery.rebornSpirit" => (RefineryRebornKind::Spirit, false),
        "refinery.rebornPet" => (RefineryRebornKind::Pet, false),
        "refinery.rebornGodArm" => (RefineryRebornKind::GodArm, false),
        "refinery.rebornGodAnimal" => (RefineryRebornKind::GodAnimal, false),
        "refinery.rebornTopAnimal" => (RefineryRebornKind::TopAnimal, false),
        "refinery.rebornBrochure" => (RefineryRebornKind::Brochure, false),
        "refinery.rebornCounsellorEquip" => (RefineryRebornKind::CounsellorEquip, false),
        "refinery.rebornSoulStone" => (RefineryRebornKind::SoulStone, false),
        "refinery.rebornSoulJade" => (RefineryRebornKind::SoulJade, false),
        "refinery.rebornRune" | "refinery.rebornGem" => (RefineryRebornKind::Rune, false),
        "heroPill.reborn" | "refinery.rebornHeroPill" => (RefineryRebornKind::HeroPill, true),
        "dress.rebornDress" | "refinery.rebornDress" => (RefineryRebornKind::Dress, false),
        "soulSkill.reborn" | "refinery.rebornSoulSkill" => (RefineryRebornKind::SoulSkill, true),
        _ => return None,
    };
    Some((kind, preview, ret_triplets))
}

#[derive(Clone, Copy)]
enum HeroTierField {
    Red,
    Gold,
    DarkGold,
    PurpleGold,
    ColorGold,
    NirvanaGold,
    GildGold,
    IronGold,
}

impl HeroTierField {
    fn rank_of(self, h: &HeroInstance) -> u32 {
        match self {
            Self::Red => h.upgrade_level,
            Self::Gold => h.gold_rank,
            Self::DarkGold => h.dark_gold_rank,
            Self::PurpleGold => h.purple_gold_rank,
            Self::ColorGold => h.color_gold_rank,
            Self::NirvanaGold => h.nirvana_gold_rank,
            Self::GildGold => h.gild_gold_rank,
            Self::IronGold => h.iron_gold_rank,
        }
    }

    fn steps_per_rank(self) -> u32 {
        match self {
            Self::Red => 5,
            Self::Gold | Self::DarkGold | Self::PurpleGold => 8,
            Self::ColorGold | Self::NirvanaGold | Self::GildGold | Self::IronGold => 12,
        }
    }

    fn roll(self, h: &mut HeroInstance) {
        if matches!(self, Self::Red) {
            h.upgrade_level = h.upgrade_level.saturating_add(1).min(5);
            return;
        }
        let (max_rank, levels_per_rank) = match self {
            Self::Red => unreachable!(),
            Self::Gold | Self::DarkGold | Self::PurpleGold => (3u32, 8u32),
            Self::ColorGold | Self::NirvanaGold | Self::GildGold | Self::IronGold => (6u32, 12u32),
        };
        let (rank, level) = match self {
            Self::Red => unreachable!(),
            Self::Gold => (&mut h.gold_rank, &mut h.gold_level),
            Self::DarkGold => (&mut h.dark_gold_rank, &mut h.dark_gold_level),
            Self::PurpleGold => (&mut h.purple_gold_rank, &mut h.purple_gold_level),
            Self::ColorGold => (&mut h.color_gold_rank, &mut h.color_gold_level),
            Self::NirvanaGold => (&mut h.nirvana_gold_rank, &mut h.nirvana_gold_level),
            Self::GildGold => (&mut h.gild_gold_rank, &mut h.gild_gold_level),
            Self::IronGold => (&mut h.iron_gold_rank, &mut h.iron_gold_level),
        };
        if *rank >= max_rank {
            *rank = max_rank;
            *level = 0;
            return;
        }
        *level = level.saturating_add(1);
        if *level >= levels_per_rank {
            *rank = rank.saturating_add(1).min(max_rank);
            *level = 0;
        }
    }
}

struct QualityTierSpec {
    prefix: &'static str,
    forge_tag: &'static str,
    hero_field: HeroTierField,
    equip_rank_key: &'static str,
    equip_level_key: &'static str,
    route_key: Option<&'static str>,
    gift_key: Option<&'static str>,
}

const fn spec(
    prefix: &'static str,
    forge_tag: &'static str,
    hero_field: HeroTierField,
    equip_rank_key: &'static str,
    equip_level_key: &'static str,
    route_key: Option<&'static str>,
    gift_key: Option<&'static str>,
) -> QualityTierSpec {
    QualityTierSpec {
        prefix,
        forge_tag,
        hero_field,
        equip_rank_key,
        equip_level_key,
        route_key,
        gift_key,
    }
}

const QUALITY_TIER_SPECS: &[QualityTierSpec] = &[
    spec(
        "ironGold.",
        "IronGold",
        HeroTierField::IronGold,
        "iron_gold_rank",
        "iron_gold_level",
        Some("iron_gold_route"),
        Some("iron_gold_gift"),
    ),
    spec(
        "gildGold.",
        "GildGold",
        HeroTierField::GildGold,
        "gild_gold_rank",
        "gild_gold_level",
        Some("gild_gold_route"),
        Some("gild_gold_gift"),
    ),
    spec(
        "nirvanaGold.",
        "NirvanaGold",
        HeroTierField::NirvanaGold,
        "nirvana_gold_rank",
        "nirvana_gold_level",
        Some("nirvana_gold_route"),
        Some("nirvana_gold_gift"),
    ),
    spec(
        "trayGold.",
        "TrayGold",
        HeroTierField::NirvanaGold,
        "nirvana_gold_rank",
        "nirvana_gold_level",
        Some("nirvana_gold_route"),
        Some("nirvana_gold_gift"),
    ),
    spec(
        "colorGold.",
        "ColorGold",
        HeroTierField::ColorGold,
        "color_gold_rank",
        "color_gold_level",
        Some("color_gold_route"),
        Some("color_gold_gift"),
    ),
    spec(
        "purpleGold.",
        "PurpleGold",
        HeroTierField::PurpleGold,
        "purple_gold_rank",
        "purple_gold_level",
        Some("purple_gold_route"),
        None,
    ),
    spec(
        "darkGold.",
        "DarkGold",
        HeroTierField::DarkGold,
        "dark_gold_rank",
        "dark_gold_level",
        None,
        None,
    ),
    spec(
        "heroRed.",
        "Red",
        HeroTierField::Red,
        "red_rank",
        "red_level",
        None,
        None,
    ),
    spec(
        "heroGold.",
        "Gold",
        HeroTierField::Gold,
        "gold_rank",
        "gold_level",
        None,
        None,
    ),
];

fn match_quality_tier(m: &str) -> Option<(&'static QualityTierSpec, bool)> {
    if let Some(rest) = m
        .strip_prefix("forge.to")
        .or_else(|| m.strip_prefix("forge.oneKeyTo"))
        .or_else(|| m.strip_prefix("forge.choose"))
        .or_else(|| m.strip_prefix("forge.change"))
        .or_else(|| m.strip_prefix("forge.add"))
        .or_else(|| m.strip_prefix("forge.reset"))
    {
        if let Some(spec) = QUALITY_TIER_SPECS
            .iter()
            .find(|s| rest.starts_with(s.forge_tag))
        {
            return Some((spec, true));
        }
        if m.starts_with("forge.to") || m.starts_with("forge.oneKeyTo") {
            return Some((&QUALITY_TIER_SPECS[QUALITY_TIER_SPECS.len() - 1], true));
        }
    }
    QUALITY_TIER_SPECS
        .iter()
        .find(|s| m.starts_with(s.prefix))
        .map(|s| (s, false))
}

fn item_category_for_tid(tid: u32) -> &'static str {
    match gserver_player::classify_template_id(tid).map(|(c, _)| c) {
        Ok(gserver_player::ItemClass::Arm) => "Arm",
        Ok(gserver_player::ItemClass::Treasure) => "Treasure",
        Ok(gserver_player::ItemClass::Awake) => "Awake",
        Ok(gserver_player::ItemClass::Pet) => "Pet",
        Ok(gserver_player::ItemClass::GodArm) => "GodArm",
        Ok(gserver_player::ItemClass::GodAnimal) => "GodAnimal",
        Ok(gserver_player::ItemClass::Spirit) => "Spirit",
        Ok(gserver_player::ItemClass::Brochure) => "Brochure",
        _ => "Arm",
    }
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

fn apply_item_tier_promotion(it: &mut BagItem, spec: &QualityTierSpec, m: &str, arg1_u32: u32) {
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
    let is_one_key = m.starts_with("forge.oneKeyTo");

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

    let steps = if is_one_key && levels_per_rank > 1 {
        levels_per_rank.saturating_sub(cur_level).max(1)
    } else {
        1
    };
    let mut next_rank = cur_rank;
    let mut next_level = cur_level;
    for _ in 0..steps {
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

fn promote_item_quality_tier_anywhere(
    p: &mut PlayerProfile,
    tid_u64: u64,
    spec: &QualityTierSpec,
    m: &str,
    arg1_u32: u32,
) -> Result<Vec<BagItem>, PlayerError> {
    let mut bag_upserted = Vec::new();
    let mut found = false;
    if let Some(gid) = resolve_bag_gid(p, tid_u64) {
        if let Some(bt) = BagType::from_gid(gid) {
            if let Some(it) = p.inventory.bags.get_mut(&bt).and_then(|s| s.get_mut(&gid)) {
                apply_item_tier_promotion(it, spec, m, arg1_u32);
                bag_upserted.push(it.clone());
                found = true;
            }
        }
    }
    if !found {
        for it in p.formation.iter_equipped_items_mut() {
            if it.item_id == tid_u64 || (it.gid > 0 && u64::from(it.gid) == tid_u64) {
                apply_item_tier_promotion(it, spec, m, arg1_u32);
                found = true;
            }
        }
    }
    if !found {
        return Err(PlayerError::ItemNotFound(tid_u64.to_string()));
    }
    p.recalculate_fight_force();
    Ok(bag_upserted)
}

pub(super) fn handle_quality_promotion(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    let (spec, is_forge_to) = match_quality_tier(m)?;
    let target = arg_i64(req, 0).unwrap_or(0);
    if target <= 0 {
        return rpc_err("invalid_promotion_target");
    }
    let tid_u64 = target as u64;
    let is_gift_add = !is_forge_to && m.contains("add") && m.ends_with("Gift");
    let is_gift_reset = !is_forge_to && m.contains("reset") && m.ends_with("Gift");
    let is_hero_one_key = !is_forge_to && m.contains(".oneKey");
    let is_item_aux = is_forge_to
        && (m.starts_with("forge.choose")
            || m.starts_with("forge.change")
            || m.starts_with("forge.add")
            || m.starts_with("forge.reset"));
    let arg1_u32 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
    let gift_id_arg = arg1_u32.to_string();
    let now_ts = ctx.now_ts;

    ctx.mutate_sync(
        |p| {
            let has_hero = !is_forge_to && p.heroes.contains_key(&tid_u64);
            let has_item = resolve_any_item_id(p, tid_u64).is_some();
            if is_forge_to && !has_item {
                return Err(PlayerError::ItemNotFound(tid_u64.to_string()));
            }
            if !has_hero && !has_item {
                return Err(PlayerError::HeroNotFound(tid_u64));
            }
            if is_gift_reset {
                p.consume_currency(CurrencyType::Gold, 200, now_ts)?;
            } else if !is_gift_add && !is_item_aux && m != "heroGold.activateTask" {
                p.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;
            }
            if !is_forge_to && p.heroes.contains_key(&tid_u64) {
                let h = p.heroes.get_mut(&tid_u64).unwrap();
                if m == "heroGold.activateTask" {
                    h.gold_status = 1;
                } else if m == "heroGold.receiveTask" {
                    h.gold_status = 2;
                    spec.hero_field.roll(h);
                } else if is_gift_add || is_gift_reset {
                    let tk = spec.gift_key.unwrap_or("color_gold_gift");
                    let ck = format!("hero_gift_{tid_u64}_{tk}");
                    let gm = match tk {
                        "nirvana_gold_gift" | "tray_gold_gift" => &mut h.va_nirvana_gold_gift,
                        "gild_gold_gift" => &mut h.va_gild_gold_gift,
                        "iron_gold_gift" => &mut h.va_iron_gold_gift,
                        _ => &mut h.va_color_gold_gift,
                    };
                    if is_gift_reset {
                        gm.clear();
                        p.va_config.insert(ck, PlayerJson::empty_object());
                    } else {
                        let c = gm
                            .get(&gift_id_arg)
                            .and_then(PlayerJson::as_i64)
                            .unwrap_or(0) as u32;
                        gm.insert(gift_id_arg, PlayerJson::from(c + 1));
                        let m2 = gm.clone();
                        p.va_config.insert(ck, PlayerJson::Object(m2));
                    }
                } else {
                    let start_rank = spec.hero_field.rank_of(h);
                    spec.hero_field.roll(h);
                    if is_hero_one_key {
                        for _ in 1..spec.hero_field.steps_per_rank() {
                            if spec.hero_field.rank_of(&p.heroes[&tid_u64]) > start_rank {
                                break;
                            }
                            if p.consume_currency(CurrencyType::Copper, 10_000, now_ts)
                                .is_err()
                            {
                                break;
                            }
                            spec.hero_field.roll(p.heroes.get_mut(&tid_u64).unwrap());
                        }
                    }
                }
                p.recalculate_fight_force();
                return Ok((BagDelta::new(), ()));
            }
            let upserted = promote_item_quality_tier_anywhere(p, tid_u64, spec, m, arg1_u32)?;
            Ok((bag_delta_from_upserted(upserted), ()))
        },
        |updated, ()| {
            if is_hero_one_key {
                let h = updated.heroes.get(&tid_u64);
                let cgr = h.map_or(1, |x| x.color_gold_rank as i32);
                let cgl = h.map_or(0, |x| x.color_gold_level as i32);
                let ngr = h.map_or(1, |x| x.nirvana_gold_rank as i32);
                let ngl = h.map_or(0, |x| x.nirvana_gold_level as i32);
                vmap!(
                    "ret" => "ok",
                    "hero_gold_rank" => h.map_or(1, |x| x.gold_rank as i32),
                    "hero_gold_level" => h.map_or(0, |x| x.gold_level as i32),
                    "hero_dark_gold_rank" => h.map_or(1, |x| x.dark_gold_rank as i32),
                    "hero_dark_gold_level" => h.map_or(0, |x| x.dark_gold_level as i32),
                    "hero_purple_gold_rank" => h.map_or(1, |x| x.purple_gold_rank as i32),
                    "hero_purple_gold_level" => h.map_or(0, |x| x.purple_gold_level as i32),
                    "hero_color_gold_rank" => cgr,
                    "hero_color_gold_level" => cgl,
                    "color_gold_rank" => cgr,
                    "color_gold_level" => cgl,
                    "nirvana_gold_rank" => ngr,
                    "nirvana_gold_level" => ngl,
                    "tray_gold_rank" => ngr,
                    "tray_gold_level" => ngl,
                    "gild_gold_rank" => h.map_or(0, |x| x.gild_gold_rank as i32),
                    "gild_gold_level" => h.map_or(0, |x| x.gild_gold_level as i32),
                    "iron_gold_rank" => h.map_or(0, |x| x.iron_gold_rank as i32),
                    "iron_gold_level" => h.map_or(0, |x| x.iron_gold_level as i32),
                )
            } else if m.starts_with("forge.oneKeyTo") {
                let it = updated.peek_item_anywhere(tid_u64).ok();
                let va_i = |k: &str| {
                    it.as_ref()
                        .and_then(|x| x.0.va_item_text.get(k))
                        .and_then(PlayerJson::as_u64)
                        .map_or(0, |v| v as i32)
                };
                let mut out = vec![("ret".to_owned(), Value::String("ok".into()))];
                for k in [
                    "red",
                    "color_gold",
                    "nirvana_gold",
                    "gild_gold",
                    "iron_gold",
                ] {
                    let (rk, lk) = (format!("{k}_rank"), format!("{k}_level"));
                    out.push((rk.clone(), Value::Int(va_i(&rk))));
                    out.push((lk.clone(), Value::Int(va_i(&lk))));
                }
                out.push((
                    "tray_gold_rank".into(),
                    Value::Int(va_i("nirvana_gold_rank")),
                ));
                out.push((
                    "tray_gold_level".into(),
                    Value::Int(va_i("nirvana_gold_level")),
                ));
                for (tier, kinds) in [
                    ("gold", &["arm", "treasure", "pet", "awake"][..]),
                    (
                        "dark_gold",
                        &["arm", "treasure", "pet", "awake", "god_arm"][..],
                    ),
                    (
                        "purple_gold",
                        &["arm", "treasure", "pet", "awake", "god_arm"][..],
                    ),
                ] {
                    let (r, l) = (
                        va_i(&format!("{tier}_rank")),
                        va_i(&format!("{tier}_level")),
                    );
                    for kind in kinds {
                        out.push((format!("{kind}_{tier}_rank"), Value::Int(r)));
                        out.push((format!("{kind}_{tier}_level"), Value::Int(l)));
                    }
                }
                Value::map(out)
            } else {
                Value::String("ok".into())
            }
        },
    )
}
