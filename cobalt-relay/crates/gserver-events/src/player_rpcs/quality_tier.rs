use crate::rpc_ctx::*;
use gserver_player::{
    BagDelta, CurrencyType, HeroInstance, JsonValue as PlayerJson, PlayerError,
    RefineryDecomposeKind, RefineryRebornKind,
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
pub(super) enum HeroTierField {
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

    fn level_of(self, h: &HeroInstance) -> u32 {
        match self {
            Self::Red => 0,
            Self::Gold => h.gold_level,
            Self::DarkGold => h.dark_gold_level,
            Self::PurpleGold => h.purple_gold_level,
            Self::ColorGold => h.color_gold_level,
            Self::NirvanaGold => h.nirvana_gold_level,
            Self::GildGold => h.gild_gold_level,
            Self::IronGold => h.iron_gold_level,
        }
    }

    fn steps_per_rank(self) -> u32 {
        match self {
            Self::Red => 5,
            Self::Gold | Self::DarkGold | Self::PurpleGold => 8,
            Self::ColorGold | Self::NirvanaGold | Self::GildGold | Self::IronGold => 12,
        }
    }

    fn max_rank(self) -> u32 {
        match self {
            Self::Red => 5,
            Self::Gold | Self::DarkGold | Self::PurpleGold => 3,
            Self::ColorGold | Self::NirvanaGold | Self::GildGold | Self::IronGold => 6,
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

pub(super) struct QualityTierSpec {
    pub(super) prefix: &'static str,
    pub(super) forge_tag: &'static str,
    pub(super) hero_field: HeroTierField,
    pub(super) equip_rank_key: &'static str,
    pub(super) equip_level_key: &'static str,
    pub(super) route_key: Option<&'static str>,
    pub(super) gift_key: Option<&'static str>,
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

pub(super) fn item_category_for_tid(tid: u32) -> &'static str {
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

pub(super) fn handle_quality_promotion(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    use super::quality_tier_costs as qtc;

    let (spec, is_forge_to) = match_quality_tier(m)?;
    let target = arg_i64(req, 0).unwrap_or(0);
    if target <= 0 {
        return rpc_err("invalid_promotion_target");
    }
    let tid_u64 = target as u64;
    let is_gift_add = !is_forge_to && m.contains("add") && m.ends_with("Gift");
    let is_gift_reset = !is_forge_to && m.contains("reset") && m.ends_with("Gift");
    let is_hero_one_key = !is_forge_to && m.contains(".oneKey");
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
            if has_hero {
                let mut delta = BagDelta::new();
                if m == "heroGold.activateTask" {
                    p.heroes.get_mut(&tid_u64).unwrap().gold_status = 1;
                } else if is_gift_reset {
                    p.consume_currency(CurrencyType::Gold, 200, now_ts)?;
                    let tk = spec.gift_key.unwrap_or("color_gold_gift");
                    let ck = format!("hero_gift_{tid_u64}_{tk}");
                    let h = p.heroes.get_mut(&tid_u64).unwrap();
                    match tk {
                        "nirvana_gold_gift" | "tray_gold_gift" => h.va_nirvana_gold_gift.clear(),
                        "gild_gold_gift" => h.va_gild_gold_gift.clear(),
                        "iron_gold_gift" => h.va_iron_gold_gift.clear(),
                        _ => h.va_color_gold_gift.clear(),
                    }
                    p.va_config.insert(ck, PlayerJson::empty_object());
                } else if is_gift_add {
                    let tk = spec.gift_key.unwrap_or("color_gold_gift");
                    qtc::validate_hero_gift_points(&p.heroes[&tid_u64], tk)?;
                    let ck = format!("hero_gift_{tid_u64}_{tk}");
                    let h = p.heroes.get_mut(&tid_u64).unwrap();
                    let gm = match tk {
                        "nirvana_gold_gift" | "tray_gold_gift" => &mut h.va_nirvana_gold_gift,
                        "gild_gold_gift" => &mut h.va_gild_gold_gift,
                        "iron_gold_gift" => &mut h.va_iron_gold_gift,
                        _ => &mut h.va_color_gold_gift,
                    };
                    let c = gm
                        .get(&gift_id_arg)
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0) as u32;
                    gm.insert(gift_id_arg, PlayerJson::from(c + 1));
                    let m2 = gm.clone();
                    p.va_config.insert(ck, PlayerJson::Object(m2));
                } else {
                    let is_tm = p.is_tm_profile();
                    let (start_rank, start_lv, is_protag) = {
                        let h = &p.heroes[&tid_u64];
                        (
                            spec.hero_field.rank_of(h),
                            spec.hero_field.level_of(h),
                            h.is_protagonist(),
                        )
                    };
                    let max_r = spec.hero_field.max_rank();
                    if start_rank >= max_r {
                        return Err(PlayerError::InvalidParameter("max_rank_reached".into()));
                    }
                    let spr = spec.hero_field.steps_per_rank();
                    let base_step_idx = start_rank.saturating_mul(spr).saturating_add(start_lv);
                    let first_cost =
                        qtc::hero_tier_step_cost(is_tm, is_protag, spec.forge_tag, base_step_idx);
                    delta.merge(p.consume_progression_step(&first_cost, None, 0, now_ts)?);
                    {
                        let h = p.heroes.get_mut(&tid_u64).unwrap();
                        if m == "heroGold.receiveTask" {
                            h.gold_status = 0;
                        }
                        spec.hero_field.roll(h);
                    }
                    if is_hero_one_key {
                        for offset in 1..spr {
                            let h_now = &p.heroes[&tid_u64];
                            if spec.hero_field.rank_of(h_now) > start_rank {
                                break;
                            }
                            let next_cost = qtc::hero_tier_step_cost(
                                is_tm,
                                is_protag,
                                spec.forge_tag,
                                base_step_idx.saturating_add(offset),
                            );
                            match p.consume_progression_step(&next_cost, None, 0, now_ts) {
                                Ok(d) => {
                                    delta.merge(d);
                                    spec.hero_field.roll(p.heroes.get_mut(&tid_u64).unwrap());
                                }
                                Err(_) => break,
                            }
                        }
                    }
                    // Evolve hero `htid` when hitting max_rank for this quality tier!
                    let h = p.heroes.get_mut(&tid_u64).unwrap();
                    if spec.hero_field.rank_of(h) >= max_r {
                        let db = gserver_data::progression_costs::progression_costs_db();
                        let base_htid = db.hero_base_htid(is_tm, h.htid);
                        let target_htid = db
                            .hero_meta(is_tm, h.htid)
                            .and_then(|m| m.tier_target_htid(spec.forge_tag))
                            .or_else(|| {
                                db.hero_meta(is_tm, base_htid)
                                    .and_then(|m| m.tier_target_htid(spec.forge_tag))
                            });
                        if let Some(new_htid) = target_htid {
                            if new_htid != h.htid {
                                h.htid = new_htid;
                                if is_protag {
                                    p.utid = new_htid;
                                }
                            }
                        }
                    }
                }
                p.recalculate_fight_force();
                return Ok((delta, ()));
            }
            let delta =
                qtc::promote_item_quality_tier_anywhere(p, tid_u64, spec, m, arg1_u32, now_ts)?;
            Ok((delta, ()))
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
                    ("gold", &["arm", "treasure", "pet", "awake", "brochure"][..]),
                    (
                        "dark_gold",
                        &["arm", "treasure", "pet", "awake", "god_arm", "brochure"][..],
                    ),
                    (
                        "purple_gold",
                        &["arm", "treasure", "pet", "awake", "god_arm", "brochure"][..],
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
