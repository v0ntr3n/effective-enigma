use std::collections::BTreeMap;

use crate::bag::InventoryState;
use crate::error::{PlayerError, Result};
use crate::formation::FormationState;
use crate::json::{jobj, JsonObjReader, JsonValue};

use super::{
    is_authentic_item_pill_tid, normalize_pill_rank_and_level, parse_server_id_from_group,
    pill_config_cost_items, pill_config_id_for_rank_level, vip_exp_for_level, Account,
    CurrencyType, CurrencyWallet, HeroInstance, PlayerProfile, MAX_LUA_SAFE_INT,
};

const CLOSE_SWITCHES: [&str; 26] = [
    "boss_close",
    "fiend_close",
    "spirit_close",
    "yanwu_close",
    "swap_close",
    "guildwar_close",
    "guildmanwar_close",
    "pet_close",
    "passcity_close",
    "swap_country_close",
    "world_team_close",
    "world_mine_close",
    "godArm_close",
    "awake_close",
    "awake_copy_close",
    "halidom_close",
    "huntdeer_close",
    "classic_war_close",
    "country_war_close",
    "unify_close",
    "first_ride_close",
    "soaring_copy_close",
    "activity_weekly_close",
    "activity_monthly_close",
    "activity_beauty_close",
    "active_task_shop_close",
];

impl Account {
    pub fn to_json(&self) -> JsonValue {
        let chars = self
            .characters
            .iter()
            .map(|(gid, &uid)| (gid.clone(), JsonValue::from(uid)))
            .collect();
        let mut val = jobj! {
            "pid" => self.pid.clone(),
            "qid" => self.qid.clone(),
            "username" => self.username.clone(),
            "auth_token" => self.auth_token.clone(),
            "characters" => JsonValue::Object(chars),
            "created_at" => self.created_at,
            "last_login_at" => self.last_login_at,
            "banned_until" => self.banned_until,
            "ban_reason" => self.ban_reason.as_ref().map_or(JsonValue::Null, |r| JsonValue::from(r.clone())),
        };
        if let JsonValue::Object(ref mut m) = val {
            for (k, opt) in [
                ("password_salt", &self.password_salt),
                ("password_hash", &self.password_hash),
                ("device_id", &self.device_id),
            ] {
                if let Some(s) = opt {
                    m.insert(k.into(), JsonValue::from(s.clone()));
                }
            }
            if let Some(b) = self.is_guest {
                m.insert("is_guest".into(), JsonValue::from(b));
            }
            if let Some(p) = self.reg_plosgn {
                m.insert("reg_plosgn".into(), JsonValue::from(p));
            }
            if let Some(c) = self.login_count {
                m.insert("login_count".into(), JsonValue::from(c));
            }
        }
        val
    }

    pub fn from_json(val: &JsonValue) -> Result<Self> {
        let r = JsonObjReader::new(val, "Account")?;
        let mut characters = BTreeMap::new();
        for (k, v) in r.opt_obj("characters")?.into_iter().flatten() {
            characters.insert(
                k.clone(),
                v.as_u64()
                    .ok_or_else(|| PlayerError::Json("invalid uid in Account.characters".into()))?,
            );
        }
        let is_guest = match r.raw().get("is_guest") {
            None | Some(JsonValue::Null) => None,
            Some(_) => Some(r.opt_bool("is_guest", false)?),
        };
        Ok(Self {
            pid: r.req_str("pid")?,
            qid: r.opt_str("qid")?.unwrap_or_default(),
            username: r.req_str("username")?,
            auth_token: r.opt_str("auth_token")?.unwrap_or_default(),
            characters,
            created_at: r.opt_u64("created_at", 0)?,
            last_login_at: r.opt_u64("last_login_at", 0)?,
            banned_until: r.opt_u64("banned_until", 0)?,
            ban_reason: r.opt_str("ban_reason")?,
            password_salt: r.opt_str("password_salt")?,
            password_hash: r.opt_str("password_hash")?,
            is_guest,
            device_id: r.opt_str("device_id")?,
            reg_plosgn: r.opt_u64_nullable("reg_plosgn")?.map(|v| v as u32),
            login_count: r.opt_u64_nullable("login_count")?,
        })
    }
}

impl HeroInstance {
    /// Returns `(norm_rank, norm_level, pill_config_id_1_to_35, inlaid_slot_positions, slot_to_pill_tid_map)`
    /// guaranteed to contain only valid `pill.db` (`pill_config` 1..=35) and `item_pill` (`1200101..=1200405`) IDs.
    pub fn normalized_pill_view(
        &self,
    ) -> (u32, u32, u32, Vec<JsonValue>, BTreeMap<String, JsonValue>) {
        let (rank, level) =
            normalize_pill_rank_and_level(self.hero_pill_rank, self.hero_pill_level);
        let cfg_id = pill_config_id_for_rank_level(rank, level);
        let cost_items = pill_config_cost_items(cfg_id);
        let max_slots = cost_items.len() as u32;
        let mut slot_positions = Vec::new();
        let mut pill_map = BTreeMap::new();
        if rank < 7 {
            for pos in 1..=max_slots {
                let k = pos.to_string();
                if let Some(existing) = self.va_inlay.get(&k) {
                    let default_tid = cost_items[(pos - 1) as usize].0;
                    let valid_tid = existing
                        .as_u64()
                        .and_then(|v| u32::try_from(v).ok())
                        .filter(|&tid| is_authentic_item_pill_tid(tid))
                        .unwrap_or(default_tid);
                    slot_positions.push(JsonValue::from(pos));
                    pill_map.insert(k, JsonValue::from(valid_tid));
                }
            }
        }
        (rank, level, cfg_id, slot_positions, pill_map)
    }

    pub fn to_vnsg2_pill_summary(&self) -> JsonValue {
        let (rank, level, cfg_id, slots, pill_map) = self.normalized_pill_view();
        jobj! {
            "config_id" => cfg_id,
            "pill_id" => cfg_id,
            "rank" => rank,
            "level" => level,
            "va_inlay" => JsonValue::Array(slots),
            "items" => JsonValue::Object(pill_map),
        }
    }

    pub fn to_vnsg2_wash_info(&self) -> JsonValue {
        jobj! {
            "attr" => JsonValue::Object(self.va_use_wash.clone()),
            "replace" => JsonValue::Object(self.va_last_wash.clone()),
            "times" => self.wash_times,
        }
    }

    pub fn to_vnsg2_hero_info(&self) -> JsonValue {
        let min_exp = Self::min_total_exp_for_level(self.htid, self.level);
        let exp = if self.level >= 200 {
            min_exp
        } else {
            self.exp.max(min_exp)
        };
        let (norm_pill_rank, norm_pill_level, pill_cfg_id, norm_inlay_slots, norm_pill_map) =
            self.normalized_pill_view();
        let mut dress_obj = BTreeMap::new();
        if self.dress_id > 0 {
            dress_obj.insert("1".into(), JsonValue::from(self.dress_id));
        }
        jobj! {
            "hid" => self.hid,
            "htid" => self.htid,
            "dress_id" => self.dress_id,
            "skin_id" => self.skin_id,
            "level" => self.level,
            "exp" => exp,
            "soul" => exp,
            "evolve_level" => self.evolve_level,
            "upgrade_level" => self.upgrade_level,
            "destiny" => self.destiny,
            "is_lock" => self.is_lock,
            "lock" => self.is_lock,
            "hero_star_pos" => self.hero_star_pos,
            "hero_star_level" => self.hero_star_level.max(1),
            "awake_rank" => self.awake_rank,
            "awake_level" => self.awake_level,
            "gold_rank" => self.gold_rank,
            "gold_level" => self.gold_level,
            "gold_status" => self.gold_status,
            "dark_gold_rank" => self.dark_gold_rank,
            "dark_gold_level" => self.dark_gold_level,
            "purple_gold_rank" => self.purple_gold_rank,
            "purple_gold_level" => self.purple_gold_level,
            "color_gold_rank" => self.color_gold_rank,
            "color_gold_level" => self.color_gold_level,
            "va_color_gold_gift" => JsonValue::Object(self.va_color_gold_gift.clone()),
            "nirvana_gold_rank" => self.nirvana_gold_rank,
            "nirvana_gold_level" => self.nirvana_gold_level,
            "va_nirvana_gold_gift" => JsonValue::Object(self.va_nirvana_gold_gift.clone()),
            "gild_gold_rank" => self.gild_gold_rank,
            "gild_gold_level" => self.gild_gold_level,
            "va_gild_gold_gift" => JsonValue::Object(self.va_gild_gold_gift.clone()),
            "iron_gold_rank" => self.iron_gold_rank,
            "iron_gold_level" => self.iron_gold_level,
            "va_iron_gold_gift" => JsonValue::Object(self.va_iron_gold_gift.clone()),
            "hero_pill_rank" => norm_pill_rank,
            "hero_pill_level" => norm_pill_level,
            "pill_config_id" => pill_cfg_id,
            "pill" => JsonValue::Object(norm_pill_map.clone()),
            "va_fail_reward" => JsonValue::Object(self.va_fail_reward.clone()),
            "va_use_wash" => JsonValue::Object(self.va_use_wash.clone()),
            "va_last_wash" => JsonValue::Object(self.va_last_wash.clone()),
            "va_wash_count" => JsonValue::Object(self.va_wash_count.clone()),
            "va_inlay" => JsonValue::Object(norm_pill_map),
            "va_inlay_slots" => JsonValue::Array(norm_inlay_slots),
            "va_hero" => jobj! {
                "star" => jobj! { "level" => self.hero_star_level.max(1), "progress" => self.hero_star_pos },
                "wash" => self.to_vnsg2_wash_info(),
                "dress" => JsonValue::Object(dress_obj),
            },
            "talent" => JsonValue::Array(self.talent.iter().map(|&t| JsonValue::from(t)).collect()),
            "equip" => JsonValue::empty_object(),
        }
    }

    pub fn from_json(val: &JsonValue) -> Result<Self> {
        let r = JsonObjReader::new(val, "HeroInstance")?;
        let talent = r
            .opt_arr("talent")?
            .into_iter()
            .flatten()
            .filter_map(|v| v.as_u64().and_then(|n| u32::try_from(n).ok()))
            .collect();
        let is_lock = match r.opt_u8("is_lock", 255)? {
            255 => r.opt_u8("lock", 0)?,
            v => v,
        };
        let raw_rank = r.opt_u32("hero_pill_rank", 0)?;
        let raw_level = r.opt_u32("hero_pill_level", 0)?;
        let (norm_pill_rank, norm_pill_level) = normalize_pill_rank_and_level(raw_rank, raw_level);
        let cfg_id = pill_config_id_for_rank_level(norm_pill_rank, norm_pill_level);
        let cost_items = pill_config_cost_items(cfg_id);
        let mut va_inlay = BTreeMap::new();
        if let Some(pill_obj) = r.raw().get("pill").and_then(JsonValue::as_object) {
            for (k, v) in pill_obj {
                if let Ok(pos) = k.parse::<u32>() {
                    if pos >= 1 && (pos as usize) <= cost_items.len() {
                        let default_tid = cost_items[(pos - 1) as usize].0;
                        let tid = v
                            .as_u64()
                            .and_then(|n| u32::try_from(n).ok())
                            .filter(|&t| is_authentic_item_pill_tid(t))
                            .unwrap_or(default_tid);
                        va_inlay.insert(pos.to_string(), JsonValue::from(tid));
                    }
                }
            }
        }
        if va_inlay.is_empty() {
            match r.raw().get("va_inlay") {
                Some(JsonValue::Object(m)) => {
                    for (k, v) in m {
                        if let Ok(pos) = k.parse::<u32>() {
                            if pos >= 1 && (pos as usize) <= cost_items.len() {
                                let default_tid = cost_items[(pos - 1) as usize].0;
                                let tid = v
                                    .as_u64()
                                    .and_then(|n| u32::try_from(n).ok())
                                    .filter(|&t| is_authentic_item_pill_tid(t))
                                    .unwrap_or(default_tid);
                                va_inlay.insert(pos.to_string(), JsonValue::from(tid));
                            }
                        }
                    }
                }
                Some(JsonValue::Array(arr)) => {
                    for v in arr {
                        if let Some(pos) = v.as_u64().and_then(|n| u32::try_from(n).ok()) {
                            if pos >= 1 && (pos as usize) <= cost_items.len() {
                                let default_tid = cost_items[(pos - 1) as usize].0;
                                va_inlay.insert(pos.to_string(), JsonValue::from(default_tid));
                            }
                        }
                    }
                }
                _ => {}
            }
        }
        let mut wash_times = r.opt_u32("wash_times", 0)?;
        if wash_times == 0 {
            if let Some(t) = r
                .opt_obj("va_hero")?
                .and_then(|vh| vh.get("wash"))
                .and_then(|w| w.get("times"))
                .and_then(JsonValue::as_u64)
            {
                wash_times = u32::try_from(t).unwrap_or(0);
            }
        }
        let opt_m = |k: &str| -> Result<_> { Ok(r.opt_obj(k)?.cloned().unwrap_or_default()) };
        Ok(Self {
            hid: r.req_u64("hid")?,
            htid: r.req_u32("htid")?,
            dress_id: r.opt_u32("dress_id", 0)?,
            skin_id: r.opt_u32("skin_id", 0)?,
            level: r.opt_u32("level", 1)?,
            exp: r.opt_u64("exp", 0)?,
            evolve_level: r.opt_u32("evolve_level", 0)?,
            upgrade_level: r.opt_u32("upgrade_level", 0)?,
            destiny: r.opt_u32("destiny", 0)?,
            is_lock,
            hero_star_pos: r.opt_u32("hero_star_pos", 0)?,
            hero_star_level: r.opt_u32("hero_star_level", 1)?,
            awake_rank: r.opt_u32("awake_rank", 0)?,
            awake_level: r.opt_u32("awake_level", 0)?,
            gold_rank: r.opt_u32("gold_rank", 0)?,
            gold_level: r.opt_u32("gold_level", 0)?,
            gold_status: r.opt_u32("gold_status", 0)?,
            dark_gold_rank: r.opt_u32("dark_gold_rank", 0)?,
            dark_gold_level: r.opt_u32("dark_gold_level", 0)?,
            purple_gold_rank: r.opt_u32("purple_gold_rank", 0)?,
            purple_gold_level: r.opt_u32("purple_gold_level", 0)?,
            color_gold_rank: r.opt_u32("color_gold_rank", 0)?,
            color_gold_level: r.opt_u32("color_gold_level", 0)?,
            nirvana_gold_rank: r.opt_u32("nirvana_gold_rank", 0)?,
            nirvana_gold_level: r.opt_u32("nirvana_gold_level", 0)?,
            gild_gold_rank: r.opt_u32("gild_gold_rank", 0)?,
            gild_gold_level: r.opt_u32("gild_gold_level", 0)?,
            iron_gold_rank: r.opt_u32("iron_gold_rank", 0)?,
            iron_gold_level: r.opt_u32("iron_gold_level", 0)?,
            hero_pill_rank: norm_pill_rank,
            hero_pill_level: norm_pill_level,
            wash_times,
            talent,
            va_fail_reward: opt_m("va_fail_reward")?,
            va_use_wash: opt_m("va_use_wash")?,
            va_last_wash: opt_m("va_last_wash")?,
            va_wash_count: opt_m("va_wash_count")?,
            va_inlay,
            va_color_gold_gift: opt_m("va_color_gold_gift")?,
            va_nirvana_gold_gift: opt_m("va_nirvana_gold_gift")?,
            va_gild_gold_gift: opt_m("va_gild_gold_gift")?,
            va_iron_gold_gift: opt_m("va_iron_gold_gift")?,
        })
    }
}

impl PlayerProfile {
    pub fn to_vnsg2_user_before_login(&self) -> JsonValue {
        jobj! { "uid" => self.uid, "uname" => self.uname.clone(), "utid" => self.utid, "level" => self.level, "vip" => self.vip }
    }

    pub fn to_character_summary(&self) -> JsonValue {
        jobj! {
            "uid" => self.uid, "uname" => self.uname.clone(), "utid" => self.utid, "htid" => self.utid,
            "level" => self.level, "vip" => self.vip, "quality" => 5u32, "groupid" => self.group_id.clone(),
            "dress_id" => self.dress_id, "last_login_time" => self.last_login_time,
        }
    }

    fn insert_currency_wire_fields(&self, m: &mut BTreeMap<String, JsonValue>) {
        let copper = self.currency(CurrencyType::Copper);
        m.insert("copper".into(), JsonValue::from(copper));
        m.insert("silver_num".into(), JsonValue::from(copper));
        for c in CurrencyType::ALL {
            if c != CurrencyType::Copper {
                m.insert(c.vnsg2_key().into(), JsonValue::from(self.currency(c)));
            }
        }
        let prestige = self
            .currency(CurrencyType::Prestige)
            .max(self.currency(CurrencyType::ArenaCoin));
        let jewel = self
            .currency(CurrencyType::JewelNum)
            .max(self.currency(CurrencyType::AwakeArmCoin));
        let clan = self
            .currency(CurrencyType::ClanContri)
            .max(self.currency(CurrencyType::GuildPoint));
        let world_coin = self
            .currency(CurrencyType::WorldCoin)
            .max(self.currency(CurrencyType::WorldTeamCoin));
        for (k, v) in [
            ("prestige", prestige),
            ("prestige_num", prestige),
            ("arena_coin", prestige),
            ("tower_num", self.currency(CurrencyType::TowerCoin)),
            ("jewel_num", jewel),
            ("jewel", jewel),
            ("awakeArm_coin", jewel),
            ("awake_coin", jewel),
            ("guild_point", clan),
            ("clan_contri", clan),
            (
                "god_animal_coin",
                self.currency(CurrencyType::GodanimalCoin),
            ),
            ("world_team_coin", world_coin),
            ("world_coin", world_coin),
            ("gold_num", self.currency(CurrencyType::Gold)),
            ("soul_num", self.currency(CurrencyType::HeroSoul)),
            ("stamina", self.currency(CurrencyType::Energy)),
            ("stamina_time", self.energy_time),
            (
                "huntdeer_coin",
                self.va_config
                    .get("_ext_huntdeer_coin")
                    .and_then(JsonValue::as_u64)
                    .unwrap_or(0),
            ),
            (
                "bingfu_coin",
                self.va_config
                    .get("_ext_bingfu_coin")
                    .and_then(JsonValue::as_u64)
                    .unwrap_or(0),
            ),
            (
                "star_soul",
                self.va_config
                    .get("_ext_star_soul")
                    .and_then(JsonValue::as_u64)
                    .unwrap_or(0),
            ),
            (
                "darkgold_coin",
                self.va_config
                    .get("_ext_darkgold_coin")
                    .and_then(JsonValue::as_u64)
                    .unwrap_or(0),
            ),
            (
                "babel_tower_coin",
                self.va_config
                    .get("_ext_babel_tower_coin")
                    .and_then(JsonValue::as_u64)
                    .unwrap_or(0),
            ),
        ] {
            m.insert(k.into(), JsonValue::from(v));
        }
    }

    fn resolve_open_carnival3_info(&self) -> JsonValue {
        let default_time = self.create_time.max(1_700_000_000);
        if let Some(JsonValue::Object(mut obj)) = self
            .event_state
            .get("open_carnival3_info")
            .or_else(|| self.va_config.get("open_carnival3_info"))
            .cloned()
        {
            if obj.get("time").and_then(JsonValue::as_u64).unwrap_or(0) == 0 {
                obj.insert("time".into(), JsonValue::from(default_time));
            }
            if !obj.contains_key("close") {
                obj.insert("close".into(), JsonValue::Bool(false));
            }
            return JsonValue::Object(obj);
        }
        jobj! { "time" => default_time, "close" => false }
    }

    pub fn build_va_recharge_json(&self) -> JsonValue {
        let mut out = self.va_recharge.clone();
        for k in ["first_recharge", "recommend_recharge"] {
            if !matches!(out.get(k), Some(JsonValue::Object(_))) {
                out.insert(k.into(), JsonValue::empty_object());
            }
        }
        JsonValue::Object(out)
    }

    pub fn to_vnsg2_user_update(&self) -> JsonValue {
        let tm_coin = self
            .va_config
            .get("_ext_tm_treasure_shop_coin")
            .and_then(JsonValue::as_u64)
            .unwrap_or(0);
        let min_exp = gserver_data::exp_curve_by_id(1)
            .map_or(0, |c| c.total_exp_for_level(self.level.max(1)));
        let exp = if self.level >= 200 {
            min_exp
        } else {
            self.exp.max(min_exp)
        };
        let mut val = jobj! {
            "uname" => self.uname.clone(),
            "utid" => self.utid,
            "htid" => self.utid,
            "level" => self.level,
            "exp" => exp,
            "exp_num" => exp,
            "vip" => self.vip,
            "vip_exp" => self.vip_exp.max(vip_exp_for_level(self.vip)),
            "is_recharge" => self.is_recharge,
            "gold_recharge_accum_all" => self.gold_recharge_accum_all,
            "va_recharge" => self.build_va_recharge_json(),
            "execution_time" => self.execution_time,
            "energy_time" => self.energy_time,
            "fight_force" => self.fc,
            "hero_bag_buy_times" => self.hero_bag_buy_times,
            "cross_guild_id" => self.cross_guild_id,
            "tm_cross_guild_id" => self.cross_guild_id,
            "tm_treasure_shop_coin" => tm_coin,
        };
        if let JsonValue::Object(ref mut m) = val {
            self.insert_currency_wire_fields(m);
            m.insert("avatar_id".into(), JsonValue::from(self.avatar_id));
            m.insert(
                "va_avatar".into(),
                JsonValue::Array(self.va_avatar.iter().map(|&x| JsonValue::from(x)).collect()),
            );
            m.insert(
                "open_carnival3_info".into(),
                self.resolve_open_carnival3_info(),
            );
        }
        val
    }

    fn insert_common_profile_fields(&self, m: &mut BTreeMap<String, JsonValue>) {
        let d_info: BTreeMap<String, JsonValue> = self
            .dress_info
            .iter()
            .map(|(k, &v)| (k.to_string(), JsonValue::from(v)))
            .collect();
        let d_exp: BTreeMap<String, JsonValue> = self
            .dress_expire
            .iter()
            .map(|(k, &v)| (k.to_string(), JsonValue::from(v)))
            .collect();
        let tm_coin = self
            .va_config
            .get("_ext_tm_treasure_shop_coin")
            .and_then(JsonValue::as_u64)
            .unwrap_or(0);
        for (k, v) in [
            ("uid", JsonValue::from(self.uid)),
            ("pid", JsonValue::from(self.pid.clone())),
            ("server_id", JsonValue::from(self.server_id)),
            ("group_id", JsonValue::from(self.group_id.clone())),
            ("uname", JsonValue::from(self.uname.clone())),
            ("utid", JsonValue::from(self.utid)),
            ("level", JsonValue::from(self.level)),
            ("vip", JsonValue::from(self.vip)),
            ("vip_exp", JsonValue::from(self.vip_exp)),
            ("fc", JsonValue::from(self.fc)),
            (
                "fight_force_max",
                JsonValue::from(self.fight_force_max.min(MAX_LUA_SAFE_INT)),
            ),
            ("is_recharge", JsonValue::from(self.is_recharge)),
            (
                "gold_recharge_accum_all",
                JsonValue::from(self.gold_recharge_accum_all),
            ),
            ("execution_time", JsonValue::from(self.execution_time)),
            (
                "buy_execution_accum",
                JsonValue::from(self.buy_execution_accum),
            ),
            (
                "buy_execution_time",
                JsonValue::from(self.buy_execution_time),
            ),
            ("energy_time", JsonValue::from(self.energy_time)),
            ("buy_copper_accum", JsonValue::from(self.buy_copper_accum)),
            ("buy_copper_time", JsonValue::from(self.buy_copper_time)),
            ("dress_id", JsonValue::from(self.dress_id)),
            ("attr_dress_id", JsonValue::from(self.attr_dress_id)),
            ("dress_info", JsonValue::Object(d_info)),
            ("dress_expire", JsonValue::Object(d_exp)),
            (
                "dress_hero_info",
                JsonValue::Array(
                    self.dress_hero_info
                        .iter()
                        .map(|&x| JsonValue::from(x))
                        .collect(),
                ),
            ),
            ("avatar_id", JsonValue::from(self.avatar_id)),
            (
                "va_avatar",
                JsonValue::Array(self.va_avatar.iter().map(|&x| JsonValue::from(x)).collect()),
            ),
            ("destiny", JsonValue::from(self.destiny)),
            ("destiny_star", JsonValue::from(self.destiny_star)),
            ("camp", JsonValue::from(self.camp)),
            ("country", JsonValue::from(self.country)),
            ("post", JsonValue::from(self.post)),
            ("guild_id", JsonValue::from(self.guild_id)),
            ("cross_guild_id", JsonValue::from(self.cross_guild_id)),
            ("tm_cross_guild_id", JsonValue::from(self.cross_guild_id)),
            ("tm_treasure_shop_coin", JsonValue::from(tm_coin)),
            ("town_id", JsonValue::from(self.town_id)),
            (
                "hero_bag_buy_times",
                JsonValue::from(self.hero_bag_buy_times),
            ),
            ("uname_change_num", JsonValue::from(self.uname_change_num)),
            ("create_time", JsonValue::from(self.create_time)),
            ("login_time", JsonValue::from(self.login_time)),
            ("last_login_time", JsonValue::from(self.last_login_time)),
            ("online_accum_time", JsonValue::from(self.online_accum_time)),
            ("ban_chat_time", JsonValue::from(self.ban_chat_time)),
            ("activity_login_give_gold_open_time", JsonValue::from(0u64)),
            (
                "server_open_time",
                JsonValue::from(self.server_open_time.clone()),
            ),
        ] {
            m.insert(k.into(), v);
        }
    }

    pub fn to_vnsg2_get_user(&self) -> JsonValue {
        let mut m = BTreeMap::new();
        self.insert_common_profile_fields(&mut m);
        self.insert_currency_wire_fields(&mut m);
        let min_exp = gserver_data::exp_curve_by_id(1)
            .map_or(0, |c| c.total_exp_for_level(self.level.max(1)));
        let exp = if self.level >= 200 {
            min_exp
        } else {
            self.exp.max(min_exp)
        };
        m.insert("htid".into(), JsonValue::from(self.utid));
        m.insert("exp".into(), JsonValue::from(exp));
        m.insert("exp_num".into(), JsonValue::from(exp));
        m.insert("fight_force".into(), JsonValue::from(self.fc));
        if let Some(di) = m.get("dress_info").cloned() {
            m.insert("dress".into(), di);
        }
        m.insert("va_recharge".into(), self.build_va_recharge_json());
        m.insert("va_user".into(), jobj! { "dress" => self.dress_id, "va_config" => JsonValue::Object(self.va_config.clone()) });
        m.insert(
            "hero_bag_used".into(),
            JsonValue::from(self.heroes.len() as u32),
        );
        m.insert(
            "open_carnival3_info".into(),
            self.resolve_open_carnival3_info(),
        );
        for flag in CLOSE_SWITCHES {
            m.insert(flag.into(), JsonValue::from(false));
        }
        JsonValue::Object(m)
    }

    pub fn to_vnsg2_other_position_info(&self) -> JsonValue {
        self.formation.to_vnsg2_other_position_info(self)
    }

    pub fn to_vnsg2_va_config(&self) -> JsonValue {
        JsonValue::Object(self.va_config.clone())
    }

    pub fn to_storage_json(&self) -> JsonValue {
        let mut m = BTreeMap::new();
        m.insert("schema_version".into(), JsonValue::from(1u32));
        m.insert("revision".into(), JsonValue::from(self.revision));
        self.insert_common_profile_fields(&mut m);
        m.insert(
            "protagonist_hid".into(),
            JsonValue::from(self.protagonist_hid),
        );
        m.insert("exp".into(), JsonValue::from(self.exp));
        m.insert(
            "transfer_sex_count".into(),
            JsonValue::from(self.transfer_sex_count),
        );
        m.insert(
            "transfer_sex_buy_time".into(),
            JsonValue::from(self.transfer_sex_buy_time),
        );

        let mut curr_obj = BTreeMap::new();
        for c in CurrencyType::ALL {
            let v = self.currency(c);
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
                curr_obj.insert(c.vnsg2_key().into(), JsonValue::from(v));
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
            curr_obj.insert(alias.into(), JsonValue::from(self.currency(ct)));
        }
        m.insert("currencies".into(), JsonValue::Object(curr_obj));
        m.insert(
            "va_config".into(),
            JsonValue::Object(self.va_config.clone()),
        );
        m.insert(
            "raffle_state".into(),
            JsonValue::Object(self.raffle_state.clone()),
        );
        for (k, map) in [
            ("copy_progress", &self.copy_progress),
            ("va_recharge", &self.va_recharge),
            ("event_state", &self.event_state),
        ] {
            if !map.is_empty() {
                m.insert(k.into(), JsonValue::Object(map.clone()));
            }
        }
        for (k, vec) in [
            ("act_star_claimed", &self.act_star_claimed),
            ("act_star_sign_claimed", &self.act_star_sign_claimed),
        ] {
            if !vec.is_empty() {
                m.insert(
                    k.into(),
                    JsonValue::Array(vec.iter().map(|&x| JsonValue::from(x)).collect()),
                );
            }
        }
        m.insert(
            "heroes".into(),
            JsonValue::Object(
                self.heroes
                    .iter()
                    .map(|(hid, h)| (hid.to_string(), h.to_vnsg2_hero_info()))
                    .collect(),
            ),
        );
        m.insert("formation".into(), self.formation.to_storage_json());
        m.insert("inventory".into(), self.inventory.to_storage_json());
        m.insert("next_hid".into(), JsonValue::from(self.next_hid));
        m.insert("next_item_id".into(), JsonValue::from(self.next_item_id));
        if let Some(ref tm) = self.tm_profile {
            m.insert("tm_profile".into(), tm.to_storage_json());
        }
        JsonValue::Object(m)
    }

    pub fn from_storage_json(val: &JsonValue) -> Result<Self> {
        let r = JsonObjReader::new(val, "PlayerProfile")?;
        let mut currencies = CurrencyWallet::new();
        let canonical = |k: &str| CurrencyType::ALL.into_iter().find(|c| c.vnsg2_key() == k);
        let cap_amt = |ct: CurrencyType, amt: u64| {
            if ct == CurrencyType::Copper {
                amt.min(MAX_LUA_SAFE_INT)
            } else {
                amt
            }
        };

        if let Some(curr_obj) = r.opt_obj("currencies")? {
            for (k, v) in curr_obj {
                let amount = v
                    .as_u64()
                    .or_else(|| v.as_str().and_then(|s| s.parse::<u64>().ok()))
                    .ok_or_else(|| PlayerError::Json(format!("invalid currency '{k}'")))?;
                if let Some(ct) = canonical(k) {
                    currencies.insert(ct, cap_amt(ct, amount));
                }
            }
            for (k, v) in curr_obj {
                if canonical(k).is_none() {
                    if let Some(ct) = CurrencyType::from_key(k) {
                        let amount = v
                            .as_u64()
                            .or_else(|| v.as_str().and_then(|s| s.parse::<u64>().ok()))
                            .unwrap_or(0);
                        let entry = currencies.entry(ct);
                        if *entry == 0 && amount > 0 {
                            *entry = cap_amt(ct, amount);
                        }
                    }
                }
            }
        }

        let mut dress_info = BTreeMap::new();
        for (k, v) in r.opt_obj("dress_info")?.into_iter().flatten() {
            let fid: u32 = k
                .parse()
                .map_err(|_| PlayerError::Json("invalid dress_info key".into()))?;
            dress_info.insert(
                fid,
                v.as_u64().and_then(|n| u32::try_from(n).ok()).unwrap_or(1),
            );
        }
        let attr_dress_id = r.opt_u32("attr_dress_id", 1)?;
        dress_info.entry(attr_dress_id).or_insert(1);

        let mut dress_expire = BTreeMap::new();
        for (k, v) in r.opt_obj("dress_expire")?.into_iter().flatten() {
            let fid: u32 = k
                .parse()
                .map_err(|_| PlayerError::Json("invalid dress_expire key".into()))?;
            dress_expire.insert(fid, v.as_u64().unwrap_or(0));
        }

        let read_u32_vec = |key: &str, dedup_sort: bool| -> Result<Vec<u32>> {
            let mut out = Vec::new();
            for v in r.opt_arr(key)?.into_iter().flatten() {
                if let Some(id) = v.as_u64().and_then(|n| u32::try_from(n).ok()) {
                    if !dedup_sort || !out.contains(&id) {
                        out.push(id);
                    }
                }
            }
            if dedup_sort {
                out.sort_unstable();
            }
            Ok(out)
        };

        let mut heroes = BTreeMap::new();
        for (k, h_val) in r
            .opt_obj("heroes")?
            .ok_or_else(|| PlayerError::Json("missing heroes object".into()))?
        {
            let hid: u64 = k
                .parse()
                .map_err(|_| PlayerError::Json("invalid hero key".into()))?;
            let mut h = HeroInstance::from_json(h_val)?;
            h.hid = hid;
            heroes.insert(hid, h);
        }

        let group_id = r.opt_str("group_id")?.unwrap_or_else(|| "2900161".into());
        let server_id = parse_server_id_from_group(&group_id, r.opt_u32("server_id", 2_900_161)?);

        let loaded: Result<Self> = Ok(Self {
            uid: r.req_u64("uid")?,
            pid: r.req_str("pid")?,
            server_id,
            group_id,
            uname: r.req_str("uname")?,
            utid: r.req_u32("utid")?,
            protagonist_hid: r.req_u64("protagonist_hid")?,
            level: r.opt_u32("level", 1)?,
            exp: r.opt_u64("exp", 0)?,
            vip: r.opt_u32("vip", 0)?,
            vip_exp: r.opt_u64("vip_exp", 0)?,
            fc: r.opt_u64("fc", 0)?,
            fight_force_max: r.opt_u64("fight_force_max", 0)?.min(MAX_LUA_SAFE_INT),
            is_recharge: r.opt_u8("is_recharge", 0)?,
            gold_recharge_accum_all: r.opt_u64("gold_recharge_accum_all", 0)?,
            currencies,
            execution_time: r.opt_u64("execution_time", 0)?,
            buy_execution_accum: r.opt_u32("buy_execution_accum", 0)?,
            buy_execution_time: r.opt_u64("buy_execution_time", 0)?,
            energy_time: r.opt_u64("energy_time", 0)?,
            buy_copper_accum: r.opt_u32("buy_copper_accum", 0)?,
            buy_copper_time: r.opt_u64("buy_copper_time", 0)?,
            dress_id: r.opt_u32("dress_id", attr_dress_id)?,
            attr_dress_id,
            dress_info,
            dress_expire,
            dress_hero_info: read_u32_vec("dress_hero_info", false)?,
            avatar_id: r.opt_u32("avatar_id", 0)?,
            va_avatar: read_u32_vec("va_avatar", false)?,
            destiny: r.opt_i32("destiny", -1)?,
            destiny_star: r.opt_u32("destiny_star", 0)?,
            camp: r.opt_u8("camp", 0)?,
            country: r.opt_u8("country", 1)?,
            post: r.opt_u32("post", 0)?,
            guild_id: r.opt_u64("guild_id", 0)?,
            cross_guild_id: r.opt_u64("cross_guild_id", 0)?,
            town_id: r.opt_u32("town_id", 1)?,
            hero_bag_buy_times: r.opt_u32("hero_bag_buy_times", 0)?,
            uname_change_num: r.opt_u32("uname_change_num", 0)?,
            transfer_sex_count: r.opt_u32("transfer_sex_count", 0)?,
            transfer_sex_buy_time: r.opt_u64("transfer_sex_buy_time", 0)?,
            create_time: r.opt_u64("create_time", 0)?,
            login_time: r.opt_u64("login_time", 0)?,
            last_login_time: r.opt_u64("last_login_time", 0)?,
            online_accum_time: r.opt_u64("online_accum_time", 0)?,
            ban_chat_time: r.opt_u64("ban_chat_time", 0)?,
            server_open_time: r
                .opt_str("server_open_time")?
                .unwrap_or_else(|| "20261124090000".into()),
            va_config: r.opt_obj("va_config")?.cloned().unwrap_or_default(),
            copy_progress: r.opt_obj("copy_progress")?.cloned().unwrap_or_default(),
            raffle_state: r.opt_obj("raffle_state")?.cloned().unwrap_or_default(),
            va_recharge: r.opt_obj("va_recharge")?.cloned().unwrap_or_default(),
            event_state: r.opt_obj("event_state")?.cloned().unwrap_or_default(),
            act_star_claimed: read_u32_vec("act_star_claimed", true)?,
            act_star_sign_claimed: read_u32_vec("act_star_sign_claimed", true)?,
            heroes,
            formation: FormationState::from_storage_json(r.req_val("formation")?)?,
            inventory: InventoryState::from_storage_json(r.req_val("inventory")?)?,
            next_hid: r.opt_u64("next_hid", 10_000_100)?,
            next_item_id: r.opt_u64("next_item_id", 1_000_100)?,
            revision: r.opt_u64("revision", 1)?,
            tm_profile: match val.get("tm_profile") {
                Some(tm_val) if tm_val.as_object().is_some() => {
                    let mut tm = Self::from_storage_json(tm_val)?;
                    tm.va_config
                        .insert("_is_tm_profile".into(), JsonValue::Bool(true));
                    let tm_in = tm.build_squad_calc_input();
                    gserver_data::AuthenticGameDb::global()
                        .cache_player_squad_input(tm.uid, true, tm_in);
                    Some(Box::new(tm))
                }
                _ => None,
            },
        });
        let loaded = loaded?;
        let sq_in = loaded.build_squad_calc_input();
        gserver_data::AuthenticGameDb::global().cache_player_squad_input(
            loaded.uid,
            sq_in.is_tm,
            sq_in,
        );
        Ok(loaded)
    }
}

pub fn to_vnsg2_other_position_info(profile: &PlayerProfile) -> JsonValue {
    profile.to_vnsg2_other_position_info()
}
