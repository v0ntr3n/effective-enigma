//! Per-player `GameplayEngine` subsystem snapshot export/import to durable `PlayerProfile`.

use gserver_player::{JsonValue as PlayerJson, PlayerProfile};

use super::wire_codec::{dto_to_player_json, player_json_to_dto};
use crate::engine::GameplayEngine;
use crate::protocol::DtoValue;

/// Persists all non-empty per-player `GameplayEngine` subsystem snapshots (`Arena`, `Mail/Reward`,
/// `Shop` + `trader_shop`/`babel_shop`/`activity_shop`, `Sign/Online`, `DailyTask`, `Achievements`,
/// `EatChicken`) into `profile.raffle_state` for CRC32 WAL + JSON cold-restart durability.
pub fn export_gameplay_engines_to_profile(
    gameplay: &GameplayEngine,
    uid: u64,
    profile: &mut PlayerProfile,
) {
    if profile.is_tm_profile() {
        let tm_entries: [(&str, Option<DtoValue>); 15] = [
            (
                "gp_shop",
                gameplay.shop.export_player_state_for_realm(uid, true),
            ),
            (
                "gp_trader_shop",
                gameplay.trader_shop.export_player_state(uid),
            ),
            (
                "gp_secondary_raffle",
                gameplay.tm_secondary_raffle.export_player_state(uid),
            ),
            (
                "gp_sign_online",
                gameplay.tm_sign_online.export_player_state(uid),
            ),
            (
                "gp_daily_task",
                gameplay.tm_daily_task.export_player_state(uid),
            ),
            (
                "gp_achievements",
                gameplay.tm_achievements.export_player_state(uid),
            ),
            (
                "gp_eat_chicken",
                gameplay.tm_eat_chicken.export_player_state(uid),
            ),
            (
                "gp_find_back",
                gameplay.tm_find_back.export_player_state(uid),
            ),
            (
                "gp_tm_daily_copy",
                gameplay.tm_daily_copy.export_player_state(uid),
            ),
            (
                "gp_tm_dota",
                gameplay.tm_dota_tower.export_player_state(uid),
            ),
            (
                "gp_tm_progress",
                gameplay.tm_progress.export_player_state(uid),
            ),
            (
                "gp_tm_treasure_box",
                gameplay.tm_treasure_box.export_player_state(uid),
            ),
            (
                "gp_hero_book",
                gameplay.tm_hero_book.export_player_state(uid),
            ),
            ("gp_tm_arena", gameplay.tm_arena.export_player_state(uid)),
            ("gp_super_map", gameplay.super_map.export_player_state(uid)),
        ];
        for (key, val_opt) in tm_entries {
            if let Some(val) = val_opt {
                profile
                    .raffle_state
                    .insert(key.to_owned(), dto_to_player_json(&val));
            } else {
                profile.raffle_state.remove(key);
            }
        }
        return;
    }

    let has_dedicated_tm = profile.tm_profile.is_some();
    let shop_dto = if has_dedicated_tm {
        gameplay.shop.export_player_state_for_realm(uid, false)
    } else {
        gameplay.shop.export_player_state(uid)
    };
    let main_entries: [(&str, Option<DtoValue>); 23] = [
        ("gp_arena", gameplay.arena.export_player_state(uid)),
        ("gp_mail", gameplay.mail_center.export_player_state(uid)),
        ("gp_shop", shop_dto),
        (
            "gp_babel_shop",
            gameplay.babel_shop.export_player_state(uid),
        ),
        (
            "gp_activity_shop",
            gameplay.activity_shop.export_player_state(uid),
        ),
        (
            "gp_secondary_raffle",
            gameplay.secondary_raffle.export_player_state(uid),
        ),
        (
            "gp_sign_online",
            gameplay.sign_online.export_player_state(uid),
        ),
        (
            "gp_daily_task",
            gameplay.daily_task.export_player_state(uid),
        ),
        (
            "gp_achievements",
            gameplay.achievements.export_player_state(uid),
        ),
        (
            "gp_eat_chicken",
            gameplay.eat_chicken.export_player_state(uid),
        ),
        ("gp_find_back", gameplay.find_back.export_player_state(uid)),
        (
            "gp_daily_copy",
            gameplay.daily_copy.export_player_state(uid),
        ),
        (
            "gp_babel_tower",
            gameplay.babel_tower.export_player_state(uid),
        ),
        ("gp_dota", gameplay.dota_tower.export_player_state(uid)),
        (
            "gp_awake_copy",
            gameplay.awake_copy.export_player_state(uid),
        ),
        (
            "gp_world_boss_rebel",
            gameplay.world_boss_rebel.export_player_state(uid),
        ),
        ("gp_discover", gameplay.discover.export_player_state(uid)),
        (
            "gp_devil_copy",
            gameplay.devil_copy.export_player_state(uid),
        ),
        (
            "gp_soaring_copy",
            gameplay.soaring_copy.export_player_state(uid),
        ),
        ("gp_hero_book", gameplay.hero_book.export_player_state(uid)),
        (
            "gp_super_map_tasks",
            gameplay.super_map_tasks.export_player_state(uid),
        ),
        ("gp_super_map", gameplay.super_map.export_player_state(uid)),
        (
            "gp_cross_guild",
            gameplay.cross_guild.export_player_state(uid),
        ),
    ];
    for (key, val_opt) in main_entries {
        if let Some(val) = val_opt {
            profile
                .raffle_state
                .insert(key.to_owned(), dto_to_player_json(&val));
        } else {
            profile.raffle_state.remove(key);
        }
    }
    if !has_dedicated_tm {
        let legacy_tm_entries: [(&str, Option<DtoValue>); 6] = [
            (
                "gp_trader_shop",
                gameplay.trader_shop.export_player_state(uid),
            ),
            (
                "gp_tm_daily_copy",
                gameplay.tm_daily_copy.export_player_state(uid),
            ),
            (
                "gp_tm_dota",
                gameplay.tm_dota_tower.export_player_state(uid),
            ),
            (
                "gp_tm_progress",
                gameplay.tm_progress.export_player_state(uid),
            ),
            (
                "gp_tm_treasure_box",
                gameplay.tm_treasure_box.export_player_state(uid),
            ),
            ("gp_tm_arena", gameplay.tm_arena.export_player_state(uid)),
        ];
        for (key, val_opt) in legacy_tm_entries {
            if let Some(val) = val_opt {
                profile
                    .raffle_state
                    .insert(key.to_owned(), dto_to_player_json(&val));
            } else {
                profile.raffle_state.remove(key);
            }
        }
    }
}

/// Restores all persisted per-player `GameplayEngine` subsystem snapshots from `profile.raffle_state`
/// during `ServerWorld::open`, `user.createUser`, or `user.userLogin`.
pub fn import_gameplay_engines_from_profile(
    gameplay: &mut GameplayEngine,
    profile: &PlayerProfile,
) {
    import_gameplay_engines_from_profile_with_options(gameplay, profile, true);
}

/// Restores persisted per-player `GameplayEngine` subsystem snapshots from `profile.raffle_state`,
/// optionally skipping `gp_cross_guild` when the authoritative world-level `cross_guilds.json` / WAL
/// snapshot is present.
pub fn import_gameplay_engines_from_profile_with_options(
    gameplay: &mut GameplayEngine,
    profile: &PlayerProfile,
    import_cross_guild: bool,
) {
    let uid = profile.uid;
    if profile.is_tm_profile() {
        if let Some(v) = profile.raffle_state.get("gp_shop") {
            gameplay
                .shop
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_trader_shop") {
            gameplay
                .trader_shop
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_secondary_raffle") {
            gameplay
                .tm_secondary_raffle
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_sign_online") {
            gameplay
                .tm_sign_online
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_daily_task") {
            gameplay
                .tm_daily_task
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_achievements") {
            gameplay
                .tm_achievements
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_eat_chicken") {
            gameplay
                .tm_eat_chicken
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_find_back") {
            gameplay
                .tm_find_back
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_tm_daily_copy") {
            gameplay
                .tm_daily_copy
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_tm_dota") {
            gameplay
                .tm_dota_tower
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_tm_arena") {
            gameplay
                .tm_arena
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_tm_progress") {
            gameplay
                .tm_progress
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_tm_treasure_box") {
            gameplay
                .tm_treasure_box
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_hero_book") {
            gameplay
                .tm_hero_book
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_tm_arena") {
            gameplay
                .tm_arena
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_super_map") {
            gameplay
                .super_map
                .import_player_state(uid, &player_json_to_dto(v));
        }
        return;
    }

    if let Some(idx) = profile
        .va_config
        .get("fresher_reward_index")
        .and_then(PlayerJson::as_u64)
    {
        gameplay.copy.set_fresher_reward_index(uid, idx as u32);
    } else if profile
        .va_config
        .get("fresher_reward_claimed")
        .and_then(PlayerJson::as_bool)
        == Some(true)
    {
        gameplay.copy.set_fresher_reward_index(uid, 2);
    }
    if let Some(v) = profile.raffle_state.get("gp_arena") {
        gameplay
            .arena
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_mail") {
        gameplay
            .mail_center
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_shop") {
        gameplay
            .shop
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_babel_shop") {
        gameplay
            .babel_shop
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_activity_shop") {
        gameplay
            .activity_shop
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_secondary_raffle") {
        gameplay
            .secondary_raffle
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_sign_online") {
        gameplay
            .sign_online
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_daily_task") {
        gameplay
            .daily_task
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_achievements") {
        gameplay
            .achievements
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_eat_chicken") {
        gameplay
            .eat_chicken
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_find_back") {
        gameplay
            .find_back
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_daily_copy") {
        gameplay
            .daily_copy
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_babel_tower") {
        gameplay
            .babel_tower
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_dota") {
        gameplay
            .dota_tower
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_awake_copy") {
        gameplay
            .awake_copy
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_world_boss_rebel") {
        gameplay
            .world_boss_rebel
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_discover") {
        gameplay
            .discover
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_devil_copy") {
        gameplay
            .devil_copy
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_soaring_copy") {
        gameplay
            .soaring_copy
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_hero_book") {
        gameplay
            .hero_book
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_super_map_tasks") {
        gameplay
            .super_map_tasks
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if let Some(v) = profile.raffle_state.get("gp_super_map") {
        gameplay
            .super_map
            .import_player_state(uid, &player_json_to_dto(v));
    }
    if profile.tm_profile.is_none() {
        if let Some(v) = profile.raffle_state.get("gp_trader_shop") {
            gameplay
                .trader_shop
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_tm_daily_copy") {
            gameplay
                .tm_daily_copy
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_tm_dota") {
            gameplay
                .tm_dota_tower
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_tm_arena") {
            gameplay
                .tm_arena
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_tm_progress") {
            gameplay
                .tm_progress
                .import_player_state(uid, &player_json_to_dto(v));
        }
        if let Some(v) = profile.raffle_state.get("gp_tm_treasure_box") {
            gameplay
                .tm_treasure_box
                .import_player_state(uid, &player_json_to_dto(v));
        }
    }
    if import_cross_guild {
        if let Some(v) = profile.raffle_state.get("gp_cross_guild") {
            gameplay
                .cross_guild
                .import_player_state(uid, &player_json_to_dto(v));
            gameplay.cross_guild.sync_players(&mut gameplay.players);
        }
    }
}
