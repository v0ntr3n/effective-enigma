//! Direct `serde::Serialize` storage encoder for [`PlayerProfile`] (OPT-05 / OPT-07).
//!
//! Streams the exact persisted SQLite JSON schema directly into `serde_json::Serializer`
//! without constructing intermediate `BTreeMap<String, JsonValue>` AST trees or cloning
//! `va_config`, `raffle_state`, `copy_progress`, `va_recharge`, `event_state`, `heroes`,
//! `inventory`, or `tm_profile`.

use std::collections::BTreeMap;

use serde::ser::{SerializeMap, Serializer};
use serde::Serialize;

use crate::bag::{BagItem, BagType, InventoryState};
use crate::json::JsonValue;

use super::{CurrencyType, HeroInstance, PlayerProfile, MAX_LUA_SAFE_INT};

struct DirectBagItemRef<'a>(&'a BagItem);

impl Serialize for DirectBagItemRef<'_> {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        let it = self.0;
        if it.va_item_text.is_empty() && !(310_000..=399_999).contains(&it.item_template_id) {
            let mut map = serializer.serialize_map(Some(7))?;
            map.serialize_entry("gid", &it.gid)?;
            map.serialize_entry("item_bind", &it.item_bind)?;
            map.serialize_entry("item_id", &it.item_id)?;
            map.serialize_entry("item_num", &it.item_num)?;
            map.serialize_entry("item_template_id", &it.item_template_id)?;
            map.serialize_entry("item_time", &it.item_time)?;
            map.serialize_entry("va_item_text", &it.va_item_text)?;
            map.end()
        } else {
            it.to_wire_json().serialize(serializer)
        }
    }
}

struct SubBagMapRef<'a>(&'a BTreeMap<u32, BagItem>);

impl Serialize for SubBagMapRef<'_> {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        let mut map = serializer.serialize_map(Some(self.0.len()))?;
        for (gid, it) in self.0 {
            map.serialize_entry(&gid.to_string(), &DirectBagItemRef(it))?;
        }
        map.end()
    }
}

struct BagGridMapRef<'a, F>(&'a InventoryState, F);

impl<F: Fn(&InventoryState, BagType) -> u32> Serialize for BagGridMapRef<'_, F> {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        let mut map = serializer.serialize_map(Some(BagType::ALL.len()))?;
        for bag in BagType::ALL {
            map.serialize_entry(bag.vnsg2_key(), &(self.1)(self.0, bag))?;
        }
        map.end()
    }
}

struct NonEmptyBagsRef<'a>(&'a InventoryState);

impl Serialize for NonEmptyBagsRef<'_> {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        let mut map = serializer.serialize_map(None)?;
        for bag in BagType::ALL {
            if let Some(sub) = self.0.bags.get(&bag).filter(|s| !s.is_empty()) {
                map.serialize_entry(bag.vnsg2_key(), &SubBagMapRef(sub))?;
            }
        }
        map.end()
    }
}

struct U32U32MapRef<'a>(&'a BTreeMap<u32, u32>);

impl Serialize for U32U32MapRef<'_> {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        let mut map = serializer.serialize_map(Some(self.0.len()))?;
        for (k, v) in self.0 {
            map.serialize_entry(&k.to_string(), v)?;
        }
        map.end()
    }
}

struct U32U64MapRef<'a>(&'a BTreeMap<u32, u64>);

impl Serialize for U32U64MapRef<'_> {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        let mut map = serializer.serialize_map(Some(self.0.len()))?;
        for (k, v) in self.0 {
            map.serialize_entry(&k.to_string(), v)?;
        }
        map.end()
    }
}

struct DirectInventoryRef<'a>(&'a InventoryState);

impl Serialize for DirectInventoryRef<'_> {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        let mut map = serializer.serialize_map(Some(4))?;
        map.serialize_entry("bags", &NonEmptyBagsRef(self.0))?;
        map.serialize_entry("daily_use", &U32U32MapRef(&self.0.daily_use))?;
        map.serialize_entry(
            "grid_max_num",
            &BagGridMapRef(self.0, |inv: &InventoryState, b: BagType| {
                inv.grid_max_num
                    .get(&b)
                    .copied()
                    .unwrap_or_else(|| b.default_max_grids())
            }),
        )?;
        map.serialize_entry(
            "grid_open_times",
            &BagGridMapRef(self.0, |inv: &InventoryState, b: BagType| {
                inv.grid_open_times.get(&b).copied().unwrap_or(0)
            }),
        )?;
        map.end()
    }
}

struct DirectHeroRef<'a>(&'a HeroInstance);

impl Serialize for DirectHeroRef<'_> {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        self.0.to_vnsg2_hero_info().serialize(serializer)
    }
}

struct HeroesMapRef<'a>(&'a BTreeMap<u64, HeroInstance>);

impl Serialize for HeroesMapRef<'_> {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        let mut map = serializer.serialize_map(Some(self.0.len()))?;
        for (hid, h) in self.0 {
            map.serialize_entry(&hid.to_string(), &DirectHeroRef(h))?;
        }
        map.end()
    }
}

struct CurrenciesRef<'a>(&'a PlayerProfile);

impl Serialize for CurrenciesRef<'_> {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        let p = self.0;
        let mut map = serializer.serialize_map(None)?;
        for c in CurrencyType::ALL {
            let v = p.currency(c);
            if v > 0
                || matches!(
                    c,
                    CurrencyType::Gold
                        | CurrencyType::GoldBind
                        | CurrencyType::Copper
                        | CurrencyType::HeroSoul
                        | CurrencyType::Prestige
                        | CurrencyType::ArenaCoin
                        | CurrencyType::TowerCoin
                        | CurrencyType::JewelNum
                        | CurrencyType::AwakeArmCoin
                        | CurrencyType::GuildPoint
                        | CurrencyType::ClanContri
                        | CurrencyType::GodarmCoin
                        | CurrencyType::PetCoin
                        | CurrencyType::GodanimalCoin
                        | CurrencyType::WorldTeamCoin
                        | CurrencyType::WorldCoin
                        | CurrencyType::Execution
                        | CurrencyType::Energy
                )
            {
                map.serialize_entry(c.vnsg2_key(), &v)?;
            }
        }
        for (alias, ct) in [
            ("soul_num", CurrencyType::HeroSoul),
            ("tower_num", CurrencyType::TowerCoin),
            ("jewel", CurrencyType::JewelNum),
            ("awake_coin", CurrencyType::AwakeArmCoin),
            ("god_animal_coin", CurrencyType::GodanimalCoin),
            ("stamina", CurrencyType::Energy),
        ] {
            map.serialize_entry(alias, &p.currency(ct))?;
        }
        map.end()
    }
}

/// Zero-AST streaming `serde::Serialize` adapter for [`PlayerProfile`] SQLite persistence.
pub struct StorageProfileRef<'a>(pub &'a PlayerProfile);

impl Serialize for StorageProfileRef<'_> {
    fn serialize<S: Serializer>(&self, serializer: S) -> Result<S::Ok, S::Error> {
        let p = self.0;
        let tm_coin = p
            .va_config
            .get("_ext_tm_treasure_shop_coin")
            .and_then(JsonValue::as_u64)
            .unwrap_or(0);
        let fc_max = p.fight_force_max.min(MAX_LUA_SAFE_INT);
        let mut map = serializer.serialize_map(None)?;
        map.serialize_entry("schema_version", &1u32)?;
        map.serialize_entry("revision", &p.revision)?;
        map.serialize_entry("uid", &p.uid)?;
        map.serialize_entry("pid", &p.pid)?;
        map.serialize_entry("server_id", &p.server_id)?;
        map.serialize_entry("group_id", &p.group_id)?;
        map.serialize_entry("uname", &p.uname)?;
        map.serialize_entry("utid", &p.utid)?;
        map.serialize_entry("level", &p.level)?;
        map.serialize_entry("vip", &p.vip)?;
        map.serialize_entry("vip_exp", &p.vip_exp)?;
        map.serialize_entry("fc", &p.fc)?;
        map.serialize_entry("fight_force_max", &fc_max)?;
        map.serialize_entry("is_recharge", &p.is_recharge)?;
        map.serialize_entry("gold_recharge_accum_all", &p.gold_recharge_accum_all)?;
        map.serialize_entry("execution_time", &p.execution_time)?;
        map.serialize_entry("buy_execution_accum", &p.buy_execution_accum)?;
        map.serialize_entry("buy_execution_time", &p.buy_execution_time)?;
        map.serialize_entry("energy_time", &p.energy_time)?;
        map.serialize_entry("buy_copper_accum", &p.buy_copper_accum)?;
        map.serialize_entry("buy_copper_time", &p.buy_copper_time)?;
        map.serialize_entry("dress_id", &p.dress_id)?;
        map.serialize_entry("attr_dress_id", &p.attr_dress_id)?;
        map.serialize_entry("dress_info", &U32U32MapRef(&p.dress_info))?;
        map.serialize_entry("dress_expire", &U32U64MapRef(&p.dress_expire))?;
        map.serialize_entry("dress_hero_info", &p.dress_hero_info)?;
        map.serialize_entry("avatar_id", &p.avatar_id)?;
        map.serialize_entry("va_avatar", &p.va_avatar)?;
        map.serialize_entry("destiny", &p.destiny)?;
        map.serialize_entry("destiny_star", &p.destiny_star)?;
        map.serialize_entry("camp", &p.camp)?;
        map.serialize_entry("country", &p.country)?;
        map.serialize_entry("post", &p.post)?;
        map.serialize_entry("guild_id", &p.guild_id)?;
        map.serialize_entry("cross_guild_id", &p.cross_guild_id)?;
        map.serialize_entry("tm_cross_guild_id", &p.cross_guild_id)?;
        map.serialize_entry("tm_treasure_shop_coin", &tm_coin)?;
        map.serialize_entry("town_id", &p.town_id)?;
        map.serialize_entry("hero_bag_buy_times", &p.hero_bag_buy_times)?;
        map.serialize_entry("uname_change_num", &p.uname_change_num)?;
        map.serialize_entry("create_time", &p.create_time)?;
        map.serialize_entry("login_time", &p.login_time)?;
        map.serialize_entry("last_login_time", &p.last_login_time)?;
        map.serialize_entry("online_accum_time", &p.online_accum_time)?;
        map.serialize_entry("ban_chat_time", &p.ban_chat_time)?;
        map.serialize_entry("activity_login_give_gold_open_time", &0u64)?;
        map.serialize_entry("server_open_time", &p.server_open_time)?;
        map.serialize_entry("protagonist_hid", &p.protagonist_hid)?;
        map.serialize_entry("exp", &p.exp)?;
        map.serialize_entry("transfer_sex_count", &p.transfer_sex_count)?;
        map.serialize_entry("transfer_sex_buy_time", &p.transfer_sex_buy_time)?;
        map.serialize_entry("currencies", &CurrenciesRef(p))?;
        map.serialize_entry("va_config", &p.va_config)?;
        map.serialize_entry("raffle_state", &p.raffle_state)?;
        if !p.copy_progress.is_empty() {
            map.serialize_entry("copy_progress", &p.copy_progress)?;
        }
        if !p.va_recharge.is_empty() {
            map.serialize_entry("va_recharge", &p.va_recharge)?;
        }
        if !p.event_state.is_empty() {
            map.serialize_entry("event_state", &p.event_state)?;
        }
        if !p.act_star_claimed.is_empty() {
            map.serialize_entry("act_star_claimed", &p.act_star_claimed)?;
        }
        if !p.act_star_sign_claimed.is_empty() {
            map.serialize_entry("act_star_sign_claimed", &p.act_star_sign_claimed)?;
        }
        map.serialize_entry("heroes", &HeroesMapRef(&p.heroes))?;
        map.serialize_entry("formation", &p.formation.to_storage_json())?;
        map.serialize_entry("inventory", &DirectInventoryRef(&p.inventory))?;
        map.serialize_entry("next_hid", &p.next_hid)?;
        map.serialize_entry("next_item_id", &p.next_item_id)?;
        if let Some(ref tm) = p.tm_profile {
            map.serialize_entry("tm_profile", &StorageProfileRef(tm))?;
        }
        map.end()
    }
}

impl PlayerProfile {
    /// Serializes this profile directly to a SQLite storage JSON string via `serde_json`
    /// without constructing an intermediate root `JsonValue` / `BTreeMap` AST.
    pub fn to_storage_json_string(&self) -> String {
        serde_json::to_string(&StorageProfileRef(self)).unwrap_or_else(|_| "null".into())
    }
}
