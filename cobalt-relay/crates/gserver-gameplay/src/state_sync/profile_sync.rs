//! Realm-scoped (`PlayerRealmKey`) bidirectional synchronization between
//! persistent `gserver_player::PlayerProfile` and `GameplayEngine` `PlayerState`.

use std::collections::BTreeMap;

use gserver_player::{
    classify_template_id, BagItem as ProfileBagItem, BagType, CurrencyType, HeroInstance,
    JsonValue as PlayerJson, PlayerProfile,
};

use crate::player::{
    BagCategory, BagItem as GameplayBagItem, HeroInstance as GameplayHero,
    PlayerState as GameplayPlayer,
};

/// Composite realm-scoped player identity preventing Mainline <-> Time Machine state leakage (#12 / REALM-01).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct PlayerRealmKey {
    pub uid: u64,
    pub is_tm: bool,
}

impl PlayerRealmKey {
    #[inline]
    pub const fn new(uid: u64, is_tm: bool) -> Self {
        Self { uid, is_tm }
    }
}

fn read_va_u64(profile: &PlayerProfile, key: &str) -> u64 {
    profile
        .va_config
        .get(key)
        .and_then(|v| v.as_u64())
        .unwrap_or(0)
}

fn write_va_u64(profile: &mut PlayerProfile, key: &str, val: u64) {
    if val > 0 {
        profile
            .va_config
            .insert(key.to_owned(), PlayerJson::from(val));
    } else {
        profile.va_config.remove(key);
    }
}

/// Hydrates a `GameplayEngine` `PlayerState` from a persistent `PlayerProfile`.
pub fn profile_to_gameplay_state(profile: &PlayerProfile) -> GameplayPlayer {
    profile_to_gameplay_state_with_store(profile, None)
}

/// Hydrates a `GameplayEngine` `PlayerState` from a persistent `PlayerProfile`,
/// preserving authentic `10_001..=740_000` GIDs (`B-08`), all `PriceTypeConst` currencies,
/// expanded sub-bag capacities, and hero battle skills.
pub fn profile_to_gameplay_state_with_realm(
    profile: &PlayerProfile,
    data_store: Option<&gserver_data::GameDataStore>,
    force_tm_scope: bool,
) -> GameplayPlayer {
    let mut gp = profile_to_gameplay_state_with_store(profile, data_store);
    if force_tm_scope && !gp.is_tm {
        gp.is_tm = true;
        let mut squad_in = profile.build_squad_calc_input();
        squad_in.is_tm = true;
        gp.roster.set_squad_base(squad_in.clone());
        gserver_data::AuthenticGameDb::global().cache_player_squad_input(
            profile.uid,
            true,
            squad_in,
        );
    }
    gp
}

pub fn profile_to_gameplay_state_with_store(
    profile: &PlayerProfile,
    data_store: Option<&gserver_data::GameDataStore>,
) -> GameplayPlayer {
    let mut gp = GameplayPlayer::new(profile.uid, profile.uname.clone(), profile.utid);
    gp.is_tm = profile.is_tm_profile();
    gp.pid = profile.pid.clone();
    gp.level = profile.level.max(1);
    let min_player_exp = gserver_data::exp_curve_by_id(1)
        .map(|c| c.total_exp_for_level(gp.level))
        .unwrap_or(0);
    gp.exp = if gp.level >= 200 {
        min_player_exp
    } else {
        profile.exp.max(min_player_exp)
    };
    gp.vip = profile.vip;
    gp.vip_exp = profile.vip_exp;
    gp.destiny = profile.destiny;
    gp.is_recharge = profile.is_recharge;
    gp.gold_recharge_accum_all = profile.gold_recharge_accum_all;

    // Core & Extended `PriceTypeConst` Currencies
    gp.gold = profile.currency(CurrencyType::Gold).min(i64::MAX as u64) as i64;
    gp.gold_bind = profile
        .currency(CurrencyType::GoldBind)
        .min(i64::MAX as u64) as i64;
    gp.copper = profile
        .currency(CurrencyType::Copper)
        .min(GameplayPlayer::COPPER_CAP as u64) as i64;
    gp.hero_soul = profile.currency(CurrencyType::HeroSoul);
    gp.prestige = profile.currency(CurrencyType::Prestige);
    gp.arena_coin = profile.currency(CurrencyType::ArenaCoin);
    gp.fame = profile.currency(CurrencyType::Fame);
    gp.execution = profile.currency(CurrencyType::Execution) as u32;
    gp.execution_time = profile.execution_time;
    gp.energy = profile.currency(CurrencyType::Energy) as u32;
    gp.energy_time = profile.energy_time;
    gp.tower_num = profile.currency(CurrencyType::TowerCoin);
    gp.business_coin = profile.currency(CurrencyType::BusinessCoin);
    gp.clan_contri = profile.effective_guild_point();
    gp.grain = profile.currency(CurrencyType::Grain);
    gp.boss_coin = profile.currency(CurrencyType::BossCoin);
    gp.awake_coin = profile
        .currency(CurrencyType::AwakeArmCoin)
        .max(profile.currency(CurrencyType::JewelNum));
    gp.rebel_coin = profile.currency(CurrencyType::RebelCoin);
    gp.pet_coin = profile.currency(CurrencyType::PetCoin);
    gp.world_coin = profile
        .currency(CurrencyType::WorldCoin)
        .max(profile.currency(CurrencyType::WorldTeamCoin));
    gp.world_person_score = profile.currency(CurrencyType::WorldPersonScore);
    gp.lordwar_coin = profile.currency(CurrencyType::LordwarCoin);
    gp.godarm_coin = profile.currency(CurrencyType::GodarmCoin);
    gp.god_animal_coin = profile.currency(CurrencyType::GodanimalCoin);
    gp.god_animal_explore_coin = profile.currency(CurrencyType::GodAnimalExploreCoin);
    gp.hero_legend_coin = profile.currency(CurrencyType::HeroLegendCoin);
    gp.legend_book_coin = profile.currency(CurrencyType::LegendBookCoin);
    gp.brochure_coin = profile.currency(CurrencyType::BrochureCoin);
    gp.classic_war_coin = profile.currency(CurrencyType::ClassicWarCoin);
    gp.bingshu_coin = profile.currency(CurrencyType::BingshuCoin);
    gp.devil_coin = profile.currency(CurrencyType::DevilCoin);
    gp.country_war_coin = profile.currency(CurrencyType::CountryWarCoin);
    gp.skincoin_purple = profile.currency(CurrencyType::SkincoinPurple);
    gp.skincoin_orange = profile.currency(CurrencyType::SkincoinOrange);
    gp.skincoin_red = profile.currency(CurrencyType::SkincoinRed);
    gp.skincoin_gold = profile.currency(CurrencyType::SkincoinGold);
    gp.skincoin_darkgold = profile.currency(CurrencyType::SkincoinDarkgold);
    gp.unify_coin = profile.currency(CurrencyType::UnifyCoin);
    gp.first_ride_coin = profile.currency(CurrencyType::FirstRideCoin);
    gp.soaring_coin = profile.currency(CurrencyType::SoaringCoin);
    gp.cross_guild_coin = profile.currency(CurrencyType::CrossGuildCoin);
    gp.qushuiyan_coin = profile.currency(CurrencyType::QushuiyanCoin);
    gp.voucher_coin = profile.currency(CurrencyType::VoucherCoin);
    gp.time_machine_voucher_coin = profile.currency(CurrencyType::TimeMachineVoucherCoin);
    gp.iron_gold_coin = profile.currency(CurrencyType::IronGoldCoin);

    // Extra activity coins persisted in `va_config`
    gp.star_soul = read_va_u64(profile, "_ext_star_soul");
    gp.huntdeer_coin = read_va_u64(profile, "_ext_huntdeer_coin");
    gp.bingfu_coin = read_va_u64(profile, "_ext_bingfu_coin");
    gp.darkgold_coin = read_va_u64(profile, "_ext_darkgold_coin");
    gp.babel_tower_coin = read_va_u64(profile, "_ext_babel_tower_coin");
    gp.tm_treasure_shop_coin = read_va_u64(profile, "_ext_tm_treasure_shop_coin");

    gp.dress_id = profile.dress_id;
    gp.avatar_id = profile.avatar_id;
    gp.guild_id = profile.guild_id;
    gp.cross_guild_id = profile.cross_guild_id;
    gp.online_accum_secs = profile.online_accum_time.max(gp.online_accum_secs);
    gp.chat_ban_until = profile.ban_chat_time;
    let clean_gid = profile
        .group_id
        .strip_prefix("game")
        .unwrap_or(&profile.group_id);
    gp.server_id = format!("game{clean_gid}");
    gp.server_open_time = profile.server_open_time.clone();
    gp.gm_enabled = true;

    // Sync hero roster & 6-slot formation
    gp.roster.heroes.clear();
    gp.roster.formation = [0; 6];
    let mut max_hid = profile.protagonist_hid;
    for (&hid, hero) in &profile.heroes {
        if hid > max_hid {
            max_hid = hid;
        }
        let mut gh = GameplayHero::from_template(hid, hero.htid, hero.level.max(1));
        if let Some(tpl) = gserver_data::hero_by_htid(hero.htid) {
            gh.quality = u32::from(tpl.init_quality);
        }
        let hero_curve_id = if hero.htid <= 36 {
            1
        } else {
            gserver_data::hero_by_htid(hero.htid)
                .map(|h| h.exp_curve_id)
                .unwrap_or(2)
        };
        let min_hero_exp = gserver_data::exp_curve_by_id(hero_curve_id)
            .map(|c| c.total_exp_for_level(gh.level))
            .unwrap_or(0);
        gh.exp = hero.exp.max(min_hero_exp);
        gh.evolve_level = hero.evolve_level;
        gh.upgrade_level = hero.upgrade_level;
        gh.hero_star_level = hero.hero_star_level.max(1);
        gh.hero_star_pos = hero.hero_star_pos;
        gh.awake_rank = hero.awake_rank;
        gh.awake_level = hero.awake_level;
        gh.dress_id = hero.dress_id;
        gh.recalculate_stats();
        if let Some(ds) = data_store {
            let resolved = ds.resolve_hero_battle_skills(hero.htid, hero.awake_rank);
            gh.normal_skill_id = resolved.normal_skill_id;
            gh.rage_skill_id = resolved.rage_skill_id;
        }
        gp.roster.heroes.insert(hid, gh);
    }
    gp.roster.set_next_hid(max_hid.max(profile.next_hid) + 1);

    for slot in 1..=6u8 {
        if let Some(&hid) = profile.formation.position.get(&slot) {
            if hid > 0 && gp.roster.heroes.contains_key(&hid) {
                gp.roster.formation[(slot - 1) as usize] = hid;
            }
        }
    }
    if !gp.roster.formation.contains(&profile.protagonist_hid) && gp.roster.formation[0] == 0 {
        gp.roster.formation[0] = profile.protagonist_hid;
    }
    gp.roster.battle_positions = [0, 1, 2, 3, 4, 5];
    for (slot, &hid) in gp.roster.formation.iter().enumerate() {
        if hid == 0 {
            continue;
        }
        if let Some((&cell, _)) = profile
            .formation
            .grid_formation
            .iter()
            .find(|(_, &h)| h == hid)
        {
            if let Some(pos) = match cell {
                3 => Some(0u32),
                6 => Some(1u32),
                9 => Some(2u32),
                2 => Some(3u32),
                5 => Some(4u32),
                8 => Some(5u32),
                _ => None,
            } {
                gp.roster.battle_positions[slot] = pos;
            }
        }
    }

    // Sync sub-bag capacities & preserve authentic `item.gid` + `item.item_id` (`B-08`!)
    for (&bag_type, &max_grids) in &profile.inventory.grid_max_num {
        if let Some(cat) = BagCategory::from_gid(bag_type.grid_start()) {
            gp.bag.grid_max.insert(cat, max_grids);
        }
    }

    gp.bag.slots.clear();
    let mut max_item_id = profile.next_item_id;
    for (&bag_type, sub) in &profile.inventory.bags {
        let (range_start, range_end) = bag_type.gid_range();
        for (&gid, item) in sub {
            if item.item_id >= max_item_id {
                max_item_id = item.item_id + 1;
            }
            let effective_gid =
                if (range_start..=range_end).contains(&gid) && !gp.bag.slots.contains_key(&gid) {
                    gid
                } else {
                    // Fallback only if legacy test data had an out-of-range GID
                    let mut alloc = range_start;
                    while gp.bag.slots.contains_key(&alloc) && alloc < range_end {
                        alloc += 1;
                    }
                    alloc
                };
            gp.bag.slots.insert(
                effective_gid,
                GameplayBagItem {
                    gid: effective_gid,
                    item_id: item.item_id,
                    item_template_id: item.item_template_id,
                    item_num: item.item_num,
                    item_time: item.item_time,
                },
            );
        }
    }
    gp.bag.set_next_item_id(max_item_id.max(1_000_001));

    let mut squad_in = profile.build_squad_calc_input();
    squad_in.is_tm = gp.is_tm;
    gp.roster.set_squad_base(squad_in.clone());
    gserver_data::AuthenticGameDb::global().cache_player_squad_input(
        profile.uid,
        gp.is_tm,
        squad_in,
    );
    crate::battle_copy::cache_player_battle_companions_from_profile(profile);

    gp
}

/// Synchronizes mutations made inside `GameplayEngine` (GM commands, gacha, shop, battle drops)
/// back into the persistent `PlayerProfile` while preserving exact `gid`s, `item_id`s, `va_item_text`
/// progression, removed/recruited heroes, and all `PriceTypeConst` currencies.
pub fn sync_gameplay_back_to_profile(
    gp: &GameplayPlayer,
    profile: &mut PlayerProfile,
    now_ts: u64,
) {
    if !gp.uname.is_empty() {
        profile.uname = gp.uname.clone();
    }
    profile.level = gp.level.max(1);
    profile.exp = gp.exp;
    if gp.gold_recharge_accum_all > profile.gold_recharge_accum_all {
        let delta_nb = gp.gold_recharge_accum_all - profile.gold_recharge_accum_all;
        profile.record_recharge_nb(delta_nb, now_ts);
    }
    if gp.is_recharge > 0 {
        profile.is_recharge = 1;
    }
    profile.vip = gp.vip;
    profile.vip_exp = gp.vip_exp;
    profile.online_accum_time = profile.online_accum_time.max(gp.online_accum_secs);

    // Sync coupled Prestige <-> ArenaCoin without `.max()` resurrecting spent ArenaCoin!
    let prev_arena = profile.currency(CurrencyType::ArenaCoin);
    let prev_prestige = profile.currency(CurrencyType::Prestige);
    let resolved_arena_prestige = if gp.arena_coin != prev_arena {
        gp.arena_coin
    } else if gp.prestige != prev_prestige {
        gp.prestige
    } else {
        gp.arena_coin.max(gp.prestige)
    };

    let prev_gold = profile.currency(CurrencyType::Gold);
    let new_gold = gp.gold.max(0) as u64;
    if prev_gold > new_gold {
        let spent = prev_gold - new_gold;
        let cur_consume = profile
            .event_state
            .get("consume_gold_total")
            .and_then(PlayerJson::as_u64)
            .unwrap_or(0);
        profile.event_state.insert(
            "consume_gold_total".to_owned(),
            PlayerJson::from(cur_consume.saturating_add(spent)),
        );
    }
    profile.currencies.insert(CurrencyType::Gold, new_gold);
    profile
        .currencies
        .insert(CurrencyType::GoldBind, gp.gold_bind.max(0) as u64);
    profile
        .currencies
        .insert(CurrencyType::Copper, gp.copper.max(0) as u64);
    profile
        .currencies
        .insert(CurrencyType::HeroSoul, gp.hero_soul);
    profile
        .currencies
        .insert(CurrencyType::Prestige, resolved_arena_prestige);
    profile
        .currencies
        .insert(CurrencyType::ArenaCoin, resolved_arena_prestige);
    profile.currencies.insert(CurrencyType::Fame, gp.fame);
    profile
        .currencies
        .insert(CurrencyType::Execution, u64::from(gp.execution));
    profile
        .currencies
        .insert(CurrencyType::Energy, u64::from(gp.energy));
    profile
        .currencies
        .insert(CurrencyType::TowerCoin, gp.tower_num);
    profile
        .currencies
        .insert(CurrencyType::BusinessCoin, gp.business_coin);
    profile
        .currencies
        .insert(CurrencyType::ClanContri, gp.clan_contri);
    profile
        .currencies
        .insert(CurrencyType::GuildPoint, gp.clan_contri);
    profile.currencies.insert(CurrencyType::Grain, gp.grain);
    if !profile.va_config.contains_key("_migrated_guild_point_v1") {
        profile.va_config.insert(
            "_migrated_guild_point_v1".into(),
            gserver_player::JsonValue::from(true),
        );
    }
    profile
        .currencies
        .insert(CurrencyType::BossCoin, gp.boss_coin);
    profile
        .currencies
        .insert(CurrencyType::AwakeArmCoin, gp.awake_coin);
    profile
        .currencies
        .insert(CurrencyType::JewelNum, gp.awake_coin);
    profile
        .currencies
        .insert(CurrencyType::RebelCoin, gp.rebel_coin);
    profile
        .currencies
        .insert(CurrencyType::PetCoin, gp.pet_coin);
    profile
        .currencies
        .insert(CurrencyType::WorldCoin, gp.world_coin);
    profile
        .currencies
        .insert(CurrencyType::WorldTeamCoin, gp.world_coin);
    profile
        .currencies
        .insert(CurrencyType::WorldPersonScore, gp.world_person_score);
    profile
        .currencies
        .insert(CurrencyType::LordwarCoin, gp.lordwar_coin);
    profile
        .currencies
        .insert(CurrencyType::GodarmCoin, gp.godarm_coin);
    profile
        .currencies
        .insert(CurrencyType::GodanimalCoin, gp.god_animal_coin);
    profile.currencies.insert(
        CurrencyType::GodAnimalExploreCoin,
        gp.god_animal_explore_coin,
    );
    profile
        .currencies
        .insert(CurrencyType::HeroLegendCoin, gp.hero_legend_coin);
    profile
        .currencies
        .insert(CurrencyType::LegendBookCoin, gp.legend_book_coin);
    profile
        .currencies
        .insert(CurrencyType::BrochureCoin, gp.brochure_coin);
    profile
        .currencies
        .insert(CurrencyType::ClassicWarCoin, gp.classic_war_coin);
    profile
        .currencies
        .insert(CurrencyType::BingshuCoin, gp.bingshu_coin);
    profile
        .currencies
        .insert(CurrencyType::DevilCoin, gp.devil_coin);
    profile
        .currencies
        .insert(CurrencyType::CountryWarCoin, gp.country_war_coin);
    profile
        .currencies
        .insert(CurrencyType::SkincoinPurple, gp.skincoin_purple);
    profile
        .currencies
        .insert(CurrencyType::SkincoinOrange, gp.skincoin_orange);
    profile
        .currencies
        .insert(CurrencyType::SkincoinRed, gp.skincoin_red);
    profile
        .currencies
        .insert(CurrencyType::SkincoinGold, gp.skincoin_gold);
    profile
        .currencies
        .insert(CurrencyType::SkincoinDarkgold, gp.skincoin_darkgold);
    profile
        .currencies
        .insert(CurrencyType::UnifyCoin, gp.unify_coin);
    profile
        .currencies
        .insert(CurrencyType::FirstRideCoin, gp.first_ride_coin);
    profile
        .currencies
        .insert(CurrencyType::SoaringCoin, gp.soaring_coin);
    profile
        .currencies
        .insert(CurrencyType::CrossGuildCoin, gp.cross_guild_coin);
    profile
        .currencies
        .insert(CurrencyType::QushuiyanCoin, gp.qushuiyan_coin);
    profile
        .currencies
        .insert(CurrencyType::VoucherCoin, gp.voucher_coin);
    profile.currencies.insert(
        CurrencyType::TimeMachineVoucherCoin,
        gp.time_machine_voucher_coin,
    );
    profile
        .currencies
        .insert(CurrencyType::IronGoldCoin, gp.iron_gold_coin);

    write_va_u64(profile, "_ext_star_soul", gp.star_soul);
    write_va_u64(profile, "_ext_huntdeer_coin", gp.huntdeer_coin);
    write_va_u64(profile, "_ext_bingfu_coin", gp.bingfu_coin);
    write_va_u64(profile, "_ext_darkgold_coin", gp.darkgold_coin);
    write_va_u64(profile, "_ext_babel_tower_coin", gp.babel_tower_coin);
    write_va_u64(
        profile,
        "_ext_tm_treasure_shop_coin",
        gp.tm_treasure_shop_coin,
    );

    profile.execution_time = if gp.execution_time > 0 {
        gp.execution_time
    } else {
        now_ts
    };
    profile.energy_time = if gp.energy_time > 0 {
        gp.energy_time
    } else {
        now_ts
    };
    profile.ban_chat_time = gp.chat_ban_until;
    profile.cross_guild_id = gp.cross_guild_id;
    profile.guild_id = if gp.cross_guild_id > 0 {
        gp.cross_guild_id
    } else {
        gp.guild_id
    };

    // Sync removed/sacrificed heroes as well as newly summoned or leveled heroes
    profile
        .heroes
        .retain(|hid, _| *hid == profile.protagonist_hid || gp.roster.heroes.contains_key(hid));
    for (&hid, gh) in &gp.roster.heroes {
        let entry = profile
            .heroes
            .entry(hid)
            .or_insert_with(|| HeroInstance::new(hid, gh.htid, gh.level.max(1)));
        entry.htid = gh.htid;
        entry.level = gh.level.max(1);
        entry.exp = gh.exp;
        entry.evolve_level = gh.evolve_level;
        entry.upgrade_level = gh.upgrade_level;
        entry.awake_rank = gh.awake_rank;
        entry.awake_level = gh.awake_level;
        if hid >= profile.next_hid {
            profile.next_hid = hid + 1;
        }
    }
    // Always keep the Protagonist hero's level/exp synchronized with `profile.level`
    // (critical when GM `/level` updates `gp.level` in Main World or Time Machine!).
    let protag_hid = profile.protagonist_hid;
    if let Some(protag) = profile.heroes.get_mut(&protag_hid) {
        protag.level = profile.level;
        protag.exp = profile.exp;
    }

    // Sync 6-slot squad lineup without resurrecting unset companion slots
    for (idx, &hid) in gp.roster.formation.iter().enumerate() {
        let slot = (idx + 1) as u8;
        if hid > 0 && profile.heroes.contains_key(&hid) {
            profile.formation.position.insert(slot, hid);
        } else if profile.formation.position.get(&slot).copied() != Some(profile.protagonist_hid) {
            profile.formation.position.remove(&slot);
        }
    }
    profile.formation.sync_grid_with_squad();

    // Sync bag slots by exact `(BagType, gid)` so authentic GIDs (`10_001..=740_000`), `item_id`s,
    // and existing equipment `va_item_text` levels/locks are 100% preserved (`B-08`)!
    let mut target_by_bag: BTreeMap<BagType, BTreeMap<u32, &GameplayBagItem>> = BTreeMap::new();
    let mut max_seen_item_id = gp.bag.next_item_id();
    for (&gid, gp_item) in &gp.bag.slots {
        if gp_item.item_num == 0 {
            continue;
        }
        if gp_item.item_id >= max_seen_item_id {
            max_seen_item_id = gp_item.item_id + 1;
        }
        let bag_type = BagType::from_gid(gid).or_else(|| {
            classify_template_id(gp_item.item_template_id)
                .ok()
                .map(|(_, bt)| bt)
        });
        if let Some(bt) = bag_type {
            target_by_bag.entry(bt).or_default().insert(gid, gp_item);
        }
    }

    for bt in BagType::ALL {
        let cur_sub = profile.inventory.bags.entry(bt).or_default();
        if let Some(target_sub) = target_by_bag.get(&bt) {
            cur_sub.retain(|gid, _| target_sub.contains_key(gid));
            for (&gid, gp_item) in target_sub {
                let keep_existing = cur_sub.get(&gid).is_some_and(|ex| {
                    ex.item_id == gp_item.item_id && ex.item_template_id == gp_item.item_template_id
                });
                if keep_existing {
                    if let Some(ex) = cur_sub.get_mut(&gid) {
                        ex.item_num = gp_item.item_num;
                        ex.item_time = gp_item.item_time;
                    }
                } else if let Ok(new_item) = ProfileBagItem::new(
                    gid,
                    gp_item.item_id,
                    gp_item.item_template_id,
                    gp_item.item_num,
                    gp_item.item_time,
                ) {
                    cur_sub.insert(gid, new_item);
                }
            }
        } else {
            cur_sub.clear();
        }
    }
    if max_seen_item_id > profile.next_item_id {
        profile.next_item_id = max_seen_item_id;
    }

    profile.recalculate_fight_force();
    let mut squad_in = profile.build_squad_calc_input();
    squad_in.is_tm = profile.is_tm_profile() || gp.is_tm;
    gserver_data::AuthenticGameDb::global().cache_player_squad_input(
        profile.uid,
        squad_in.is_tm,
        squad_in,
    );
}
