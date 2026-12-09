use std::collections::BTreeMap;

use crate::bag::InventoryState;
use crate::error::{PlayerError, Result};
use crate::formation::FormationState;
use crate::json::{jobj, JsonObjReader, JsonValue};

pub use crate::bag::BagItem as EquippedItem;

pub const MAX_LUA_SAFE_INT: u64 = (1u64 << 53) - 1;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Gender {
    Male = 1,
    Female = 2,
}

impl Gender {
    pub fn from_utid(utid: u32) -> Result<Self> {
        match utid {
            1 => Ok(Self::Male),
            2 => Ok(Self::Female),
            _ if gserver_data::is_protagonist_htid(utid) => Ok(if utid % 2 == 1 { Self::Male } else { Self::Female }),
            _ => Err(PlayerError::InvalidParameter(format!("invalid protagonist utid={utid} (expected 1=Male or 2=Female)"))),
        }
    }
}

macro_rules! define_currencies {
    ($(($var:ident, $key:literal)),+ $(,)?) => {
        #[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Hash)]
        pub enum CurrencyType { $($var),+ }

        impl CurrencyType {
            pub const ALL: [CurrencyType; 52] = [$(Self::$var),+];

            pub const fn vnsg2_key(self) -> &'static str {
                match self { $(Self::$var => $key),+ }
            }
        }
    };
}

define_currencies! {
    (Gold, "gold"),
    (GoldBind, "gold_bind"),
    (Copper, "copper"),
    (HeroSoul, "hero_soul"),
    (Prestige, "prestige"),
    (Fame, "fame"),
    (Execution, "execution"),
    (Energy, "energy"),
    (JewelNum, "jewel_num"),
    (ArenaCoin, "arena_coin"),
    (TowerCoin, "tower_coin"),
    (BusinessCoin, "business_coin"),
    (RebelCoin, "rebel_coin"),
    (Stone, "stone"),
    (BossCoin, "boss_coin"),
    (AwakeArmCoin, "awakeArm_coin"),
    (LordwarCoin, "lordwar_coin"),
    (GodarmCoin, "godarm_coin"),
    (PetCoin, "pet_coin"),
    (GodanimalCoin, "godanimal_coin"),
    (GodAnimalExploreCoin, "god_animal_explore_coin"),
    (WorldTeamCoin, "world_team_coin"),
    (WorldPersonScore, "world_person_score"),
    (Grain, "grain"),
    (HeroLegendCoin, "hero_legend_coin"),
    (LegendBookCoin, "legend_book_coin"),
    (BrochureCoin, "brochure_coin"),
    (Strategy, "strategy"),
    (GuildPoint, "guild_point"),
    (SpiritCoin, "spirit_coin"),
    (ClassicWarCoin, "classic_war_coin"),
    (BingshuCoin, "bingshu_coin"),
    (DevilCoin, "devil_coin"),
    (CountryWarCoin, "country_war_coin"),
    (UnifyCoin, "unify_coin"),
    (FirstRideCoin, "first_ride_coin"),
    (SoaringCoin, "soaring_coin"),
    (QushuiyanCoin, "qushuiyan_coin"),
    (CrossGuildCoin, "cross_guild_coin"),
    (CrossGuildTechCoin, "cross_guild_tech_coin"),
    (VoucherCoin, "voucher_coin"),
    (TimeMachineVoucherCoin, "time_machine_voucher_coin"),
    (IronGoldCoin, "iron_gold_coin"),
    (HunshixilianCoin, "hunshixilian_coin"),
    (SecretPassScore, "secret_pass_score"),
    (SkincoinPurple, "skincoin_purple"),
    (SkincoinOrange, "skincoin_orange"),
    (SkincoinRed, "skincoin_red"),
    (SkincoinGold, "skincoin_gold"),
    (SkincoinDarkgold, "skincoin_darkgold"),
    (ClanContri, "clan_contri"),
    (WorldCoin, "world_coin"),
}

impl CurrencyType {
    pub fn from_key(key: &str) -> Option<Self> {
        match key {
            "gold_num" => Some(Self::Gold),
            "silver_num" | "silver" => Some(Self::Copper),
            "soul_num" | "soul" => Some(Self::HeroSoul),
            "prestige_num" => Some(Self::Prestige),
            "stamina" => Some(Self::Energy),
            "tower_num" => Some(Self::TowerCoin),
            "jewel" => Some(Self::JewelNum),
            "awake_coin" => Some(Self::AwakeArmCoin),
            "god_animal_coin" => Some(Self::GodanimalCoin),
            _ => Self::ALL.into_iter().find(|c| c.vnsg2_key() == key),
        }
    }

    pub const fn from_price_type(price_type: u32) -> Option<Self> {
        Some(match price_type {
            1 => Self::Copper,
            2 => Self::Gold,
            3 => Self::GoldBind,
            7 | 9 => Self::Prestige,
            10 => Self::TowerCoin,
            13 => Self::Stone,
            14 => Self::Execution,
            15 => Self::HeroSoul,
            16 => Self::BusinessCoin,
            17 => Self::GuildPoint,
            18 => Self::Energy,
            19 => Self::BossCoin,
            20 => Self::AwakeArmCoin,
            23 => Self::RebelCoin,
            27 => Self::Fame,
            28 => Self::PetCoin,
            29 => Self::WorldTeamCoin,
            31 => Self::WorldPersonScore,
            32 => Self::LordwarCoin,
            33 => Self::GodarmCoin,
            34 => Self::GodanimalCoin,
            38 => Self::Grain,
            39 => Self::HeroLegendCoin,
            40 => Self::LegendBookCoin,
            46 => Self::BrochureCoin,
            56 => Self::SpiritCoin,
            61 => Self::ClassicWarCoin,
            63 => Self::BingshuCoin,
            64 => Self::DevilCoin,
            65 => Self::GodAnimalExploreCoin,
            66 => Self::CountryWarCoin,
            67 => Self::SkincoinPurple,
            68 => Self::SkincoinOrange,
            69 => Self::SkincoinRed,
            70 => Self::SkincoinGold,
            71 => Self::SkincoinDarkgold,
            72 => Self::UnifyCoin,
            77 => Self::FirstRideCoin,
            78 => Self::SoaringCoin,
            81 => Self::CrossGuildCoin,
            82 => Self::QushuiyanCoin,
            87 => Self::VoucherCoin,
            89 => Self::HunshixilianCoin,
            92 => Self::CrossGuildTechCoin,
            93 => Self::SecretPassScore,
            99 => Self::TimeMachineVoucherCoin,
            106 => Self::IronGoldCoin,
            _ => return None,
        })
    }
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct StarterItemSeed {
    pub item_template_id: u32,
    pub count: u32,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct StarterHeroSeed {
    pub htid: u32,
    pub level: u32,
    pub evolve_level: u32,
    pub auto_deploy_slot: Option<u8>,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct StarterPackConfig {
    pub initial_level: u32,
    pub initial_vip: u32,
    pub initial_vip_exp: u64,
    pub gold: u64,
    pub gold_bind: u64,
    pub copper: u64,
    pub hero_soul: u64,
    pub prestige: u64,
    pub jewel_num: u64,
    pub execution: u64,
    pub energy: u64,
    pub default_fashion_id: u32,
    pub server_open_time: String,
    pub server_id: u32,
    pub default_group_id: String,
    pub companion_heroes: Vec<StarterHeroSeed>,
    pub starter_items: Vec<StarterItemSeed>,
}

impl Default for StarterPackConfig {
    fn default() -> Self {
        let items = [(10_010, 20), (22_102, 10), (112_001, 1), (122_001, 1), (132_001, 1), (142_001, 1), (182_001, 1), (192_001, 1), (50_101, 30)];
        Self {
            initial_level: 1,
            initial_vip: 6,
            initial_vip_exp: 10_000,
            gold: 58_888,
            gold_bind: 18_888,
            copper: 5_000_000,
            hero_soul: 20_000,
            prestige: 10_000,
            jewel_num: 5_000,
            execution: 120,
            energy: 50,
            default_fashion_id: 1,
            server_open_time: "20261124090000".into(),
            server_id: 2_900_161,
            default_group_id: "2900161".into(),
            companion_heroes: vec![StarterHeroSeed { htid: 426, level: 1, evolve_level: 0, auto_deploy_slot: Some(2) }],
            starter_items: items.into_iter().map(|(item_template_id, count)| StarterItemSeed { item_template_id, count }).collect(),
        }
    }
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Account {
    pub pid: String,
    pub qid: String,
    pub username: String,
    pub auth_token: String,
    pub characters: BTreeMap<String, u64>,
    pub created_at: u64,
    pub last_login_at: u64,
    pub banned_until: u64,
    pub ban_reason: Option<String>,
    pub password_salt: Option<String>,
    pub password_hash: Option<String>,
    pub is_guest: Option<bool>,
    pub device_id: Option<String>,
    pub reg_plosgn: Option<u32>,
    pub login_count: Option<u64>,
}

impl Account {
    pub fn is_banned(&self, now_ts: u64) -> bool { self.banned_until > now_ts }

    pub fn to_json(&self) -> JsonValue {
        let chars = self.characters.iter().map(|(gid, &uid)| (gid.clone(), JsonValue::from(uid))).collect();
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
            for (k, opt) in [("password_salt", &self.password_salt), ("password_hash", &self.password_hash), ("device_id", &self.device_id)] {
                if let Some(s) = opt { m.insert(k.into(), JsonValue::from(s.clone())); }
            }
            if let Some(b) = self.is_guest { m.insert("is_guest".into(), JsonValue::from(b)); }
            if let Some(p) = self.reg_plosgn { m.insert("reg_plosgn".into(), JsonValue::from(p)); }
            if let Some(c) = self.login_count { m.insert("login_count".into(), JsonValue::from(c)); }
        }
        val
    }

    pub fn from_json(val: &JsonValue) -> Result<Self> {
        let r = JsonObjReader::new(val, "Account")?;
        let mut characters = BTreeMap::new();
        for (k, v) in r.opt_obj("characters")?.into_iter().flatten() {
            characters.insert(k.clone(), v.as_u64().ok_or_else(|| PlayerError::Json("invalid uid in Account.characters".into()))?);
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

#[derive(Clone, Debug, PartialEq)]
pub struct HeroInstance {
    pub hid: u64,
    pub htid: u32,
    pub dress_id: u32,
    pub skin_id: u32,
    pub level: u32,
    pub exp: u64,
    pub evolve_level: u32,
    pub upgrade_level: u32,
    pub destiny: u32,
    pub is_lock: u8,
    pub hero_star_pos: u32,
    pub hero_star_level: u32,
    pub awake_rank: u32,
    pub awake_level: u32,
    pub gold_rank: u32,
    pub gold_level: u32,
    pub gold_status: u32,
    pub dark_gold_rank: u32,
    pub dark_gold_level: u32,
    pub purple_gold_rank: u32,
    pub purple_gold_level: u32,
    pub color_gold_rank: u32,
    pub color_gold_level: u32,
    pub nirvana_gold_rank: u32,
    pub nirvana_gold_level: u32,
    pub gild_gold_rank: u32,
    pub gild_gold_level: u32,
    pub iron_gold_rank: u32,
    pub iron_gold_level: u32,
    pub hero_pill_rank: u32,
    pub hero_pill_level: u32,
    pub wash_times: u32,
    pub talent: Vec<u32>,
    pub va_fail_reward: BTreeMap<String, JsonValue>,
    pub va_use_wash: BTreeMap<String, JsonValue>,
    pub va_last_wash: BTreeMap<String, JsonValue>,
    pub va_wash_count: BTreeMap<String, JsonValue>,
    pub va_inlay: BTreeMap<String, JsonValue>,
}

/// Authentic `pill.db` (`pill_config` IDs `1..=35`, `pill_number = [7, 5]` in `current_config.db`):
/// `(cost_items: &[(pill_item_tid, count)], level_stone_cost_10029)`.
pub const AUTHENTIC_PILL_CONFIGS: [(&[(u32, u32)], u32); 35] = [
    (&[(1_200_301, 1), (1_200_401, 1)], 100),                                                 // id=1  (rank 0, lv 0)
    (&[(1_200_201, 1), (1_200_201, 1)], 100),                                                 // id=2  (rank 0, lv 1)
    (&[(1_200_101, 1), (1_200_401, 1)], 200),                                                 // id=3  (rank 0, lv 2)
    (&[(1_200_201, 1), (1_200_201, 1)], 200),                                                 // id=4  (rank 0, lv 3)
    (&[(1_200_101, 1), (1_200_201, 1), (1_200_301, 1)], 0),                                   // id=5  (rank 0, lv 4)
    (&[(1_200_202, 1), (1_200_301, 1)], 100),                                                 // id=6  (rank 1, lv 0)
    (&[(1_200_202, 1), (1_200_401, 1)], 100),                                                 // id=7  (rank 1, lv 1)
    (&[(1_200_202, 1), (1_200_201, 1), (1_200_302, 1)], 200),                                 // id=8  (rank 1, lv 2)
    (&[(1_200_102, 1), (1_200_101, 1), (1_200_402, 1)], 200),                                 // id=9  (rank 1, lv 3)
    (&[(1_200_102, 1), (1_200_202, 1), (1_200_301, 1), (1_200_401, 1)], 0),                   // id=10 (rank 1, lv 4)
    (&[(1_200_203, 1), (1_200_302, 1)], 100),                                                 // id=11 (rank 2, lv 0)
    (&[(1_200_203, 1), (1_200_402, 1)], 100),                                                 // id=12 (rank 2, lv 1)
    (&[(1_200_203, 1), (1_200_202, 1), (1_200_303, 1)], 200),                                 // id=13 (rank 2, lv 2)
    (&[(1_200_103, 1), (1_200_102, 1), (1_200_403, 1)], 200),                                 // id=14 (rank 2, lv 3)
    (&[(1_200_103, 1), (1_200_203, 1), (1_200_302, 1), (1_200_402, 1)], 0),                   // id=15 (rank 2, lv 4)
    (&[(1_200_304, 1), (1_200_203, 1), (1_200_302, 1)], 100),                                 // id=16 (rank 3, lv 0)
    (&[(1_200_404, 1), (1_200_203, 1), (1_200_402, 1)], 100),                                 // id=17 (rank 3, lv 1)
    (&[(1_200_204, 1), (1_200_203, 1), (1_200_202, 1), (1_200_303, 1)], 200),                 // id=18 (rank 3, lv 2)
    (&[(1_200_104, 1), (1_200_103, 1), (1_200_102, 1), (1_200_403, 1)], 200),                 // id=19 (rank 3, lv 3)
    (&[(1_200_104, 1), (1_200_204, 1), (1_200_202, 1), (1_200_302, 1), (1_200_402, 1)], 0),   // id=20 (rank 3, lv 4)
    (&[(1_200_305, 1), (1_200_203, 1), (1_200_302, 1)], 100),                                 // id=21 (rank 4, lv 0)
    (&[(1_200_405, 1), (1_200_203, 1), (1_200_402, 1)], 100),                                 // id=22 (rank 4, lv 1)
    (&[(1_200_205, 1), (1_200_203, 1), (1_200_202, 1), (1_200_303, 1)], 200),                 // id=23 (rank 4, lv 2)
    (&[(1_200_105, 1), (1_200_103, 1), (1_200_102, 1), (1_200_403, 1)], 200),                 // id=24 (rank 4, lv 3)
    (&[(1_200_105, 1), (1_200_205, 1), (1_200_203, 1), (1_200_303, 1), (1_200_403, 1)], 0),   // id=25 (rank 4, lv 4)
    (&[(1_200_305, 1), (1_200_103, 1), (1_200_302, 1)], 100),                                 // id=26 (rank 5, lv 0)
    (&[(1_200_405, 1), (1_200_103, 1), (1_200_402, 1)], 100),                                 // id=27 (rank 5, lv 1)
    (&[(1_200_205, 1), (1_200_203, 1), (1_200_202, 1), (1_200_303, 1)], 200),                 // id=28 (rank 5, lv 2)
    (&[(1_200_105, 1), (1_200_103, 1), (1_200_102, 1), (1_200_403, 1)], 200),                 // id=29 (rank 5, lv 3)
    (&[(1_200_305, 1), (1_200_205, 1), (1_200_203, 1), (1_200_303, 1), (1_200_403, 1)], 0),   // id=30 (rank 5, lv 4)
    (&[(1_200_305, 1), (1_200_103, 1), (1_200_302, 1)], 100),                                 // id=31 (rank 6, lv 0)
    (&[(1_200_405, 1), (1_200_103, 1), (1_200_402, 1)], 100),                                 // id=32 (rank 6, lv 1)
    (&[(1_200_205, 1), (1_200_203, 1), (1_200_202, 1), (1_200_303, 1)], 200),                 // id=33 (rank 6, lv 2)
    (&[(1_200_105, 1), (1_200_103, 1), (1_200_102, 1), (1_200_403, 1)], 200),                 // id=34 (rank 6, lv 3)
    (&[(1_200_405, 1), (1_200_205, 1), (1_200_203, 1), (1_200_303, 1), (1_200_403, 1)], 0),   // id=35 (rank 6, lv 4 / max rank 7)
];

pub const fn normalize_pill_rank_and_level(rank: u32, level: u32) -> (u32, u32) {
    let total_steps = rank.saturating_mul(5).saturating_add(level);
    if total_steps >= 35 {
        (7, 0)
    } else {
        (total_steps / 5, total_steps % 5)
    }
}

pub const fn pill_config_id_for_rank_level(rank: u32, level: u32) -> u32 {
    let (r, l) = normalize_pill_rank_and_level(rank, level);
    if r >= 7 {
        35
    } else {
        r * 5 + l + 1
    }
}

pub fn pill_config_cost_items(config_id: u32) -> &'static [(u32, u32)] {
    let idx = config_id.clamp(1, 35) as usize - 1;
    AUTHENTIC_PILL_CONFIGS[idx].0
}

pub fn pill_config_level_stone_cost(config_id: u32) -> u32 {
    let idx = config_id.clamp(1, 35) as usize - 1;
    AUTHENTIC_PILL_CONFIGS[idx].1
}

pub const fn is_authentic_item_pill_tid(tid: u32) -> bool {
    if tid < 1_200_101 || tid > 1_200_405 {
        return false;
    }
    let pill_type = (tid - 1_200_000) / 100;
    let grade = tid % 100;
    pill_type >= 1 && pill_type <= 4 && grade >= 1 && grade <= 5
}

impl HeroInstance {
    pub fn min_total_exp_for_level(htid: u32, level: u32) -> u64 {
        let curve_id = if htid <= 36 {
            1
        } else {
            gserver_data::authentic_hero(htid)
                .map(|h| h.exp_id)
                .or_else(|| gserver_data::hero_by_htid(htid).map(|h| h.exp_curve_id))
                .unwrap_or(2)
        };
        gserver_data::authentic_exp_curve(curve_id)
            .map(|c| c.total_exp_for_level(level.max(1)))
            .or_else(|| gserver_data::exp_curve_by_id(curve_id).map(|c| c.total_exp_for_level(level.max(1))))
            .unwrap_or(0)
    }

    pub fn new(hid: u64, htid: u32, level: u32) -> Self {
        let level = level.max(1);
        Self {
            hid, htid, dress_id: 0, skin_id: 0, level, exp: Self::min_total_exp_for_level(htid, level),
            evolve_level: 0, upgrade_level: 0, destiny: 0, is_lock: 0, hero_star_pos: 0, hero_star_level: 1,
            awake_rank: 0, awake_level: 0, gold_rank: 0, gold_level: 0, gold_status: 0,
            dark_gold_rank: 0, dark_gold_level: 0, purple_gold_rank: 0, purple_gold_level: 0,
            color_gold_rank: 0, color_gold_level: 0, nirvana_gold_rank: 0, nirvana_gold_level: 0,
            gild_gold_rank: 0, gild_gold_level: 0, iron_gold_rank: 0, iron_gold_level: 0,
            hero_pill_rank: 0, hero_pill_level: 0, wash_times: 0, talent: Vec::new(),
            va_fail_reward: BTreeMap::new(), va_use_wash: BTreeMap::new(), va_last_wash: BTreeMap::new(),
            va_wash_count: BTreeMap::new(), va_inlay: BTreeMap::new(),
        }
    }

    pub const fn is_protagonist(&self) -> bool { self.htid >= 1 && self.htid <= 36 }

    pub fn resolved_battle_skills(&self) -> gserver_data::ResolvedHeroBattleSkills {
        gserver_data::resolve_hero_battle_skills_with_awake(self.htid, self.awake_rank)
    }

    pub fn battle_skill_ids(&self) -> (u32, u32) {
        let res = self.resolved_battle_skills();
        (res.normal_skill_id, res.rage_skill_id)
    }

    /// Returns `(norm_rank, norm_level, pill_config_id_1_to_35, inlaid_slot_positions, slot_to_pill_tid_map)`
    /// guaranteed to contain only valid `pill.db` (`pill_config` 1..=35) and `item_pill` (`1200101..=1200405`) IDs.
    pub fn normalized_pill_view(&self) -> (u32, u32, u32, Vec<JsonValue>, BTreeMap<String, JsonValue>) {
        let (rank, level) = normalize_pill_rank_and_level(self.hero_pill_rank, self.hero_pill_level);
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

    pub fn to_vnsg2_hero_info(&self) -> JsonValue {
        let exp = self.exp.max(Self::min_total_exp_for_level(self.htid, self.level));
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
            "va_color_gold_gift" => JsonValue::empty_object(),
            "nirvana_gold_rank" => self.nirvana_gold_rank,
            "nirvana_gold_level" => self.nirvana_gold_level,
            "va_nirvana_gold_gift" => JsonValue::empty_object(),
            "gild_gold_rank" => self.gild_gold_rank,
            "gild_gold_level" => self.gild_gold_level,
            "va_gild_gold_gift" => JsonValue::empty_object(),
            "iron_gold_rank" => self.iron_gold_rank,
            "iron_gold_level" => self.iron_gold_level,
            "va_iron_gold_gift" => JsonValue::empty_object(),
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
                "wash" => jobj! {
                    "attr" => JsonValue::Object(self.va_use_wash.clone()),
                    "replace" => JsonValue::Object(self.va_last_wash.clone()),
                    "times" => self.wash_times,
                },
                "dress" => JsonValue::Object(dress_obj),
            },
            "talent" => JsonValue::Array(self.talent.iter().map(|&t| JsonValue::from(t)).collect()),
            "equip" => JsonValue::empty_object(),
        }
    }

    pub fn from_json(val: &JsonValue) -> Result<Self> {
        let r = JsonObjReader::new(val, "HeroInstance")?;
        let talent = r.opt_arr("talent")?.into_iter().flatten()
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
            if let Some(t) = r.opt_obj("va_hero")?.and_then(|vh| vh.get("wash")).and_then(|w| w.get("times")).and_then(JsonValue::as_u64) {
                wash_times = u32::try_from(t).unwrap_or(0);
            }
        }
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
            va_fail_reward: r.opt_obj("va_fail_reward")?.cloned().unwrap_or_default(),
            va_use_wash: r.opt_obj("va_use_wash")?.cloned().unwrap_or_default(),
            va_last_wash: r.opt_obj("va_last_wash")?.cloned().unwrap_or_default(),
            va_wash_count: r.opt_obj("va_wash_count")?.cloned().unwrap_or_default(),
            va_inlay,
        })
    }
}

pub const VIP_RECHARGE_REQUIRE: [u64; 17] = [
    0, 60, 300, 1_000, 3_000, 5_000, 10_000, 20_000, 40_000, 60_000, 100_000, 150_000, 200_000,
    300_000, 500_000, 700_000, 1_000_000,
];

pub fn parse_server_id_from_group(group_id: &str, fallback: u32) -> u32 {
    group_id.strip_prefix("game").unwrap_or(group_id).trim().parse::<u32>().unwrap_or(fallback)
}

pub fn vip_level_from_exp(vip_exp: u64) -> u32 {
    VIP_RECHARGE_REQUIRE.iter().take_while(|&&req| vip_exp >= req).count().saturating_sub(1) as u32
}

#[derive(Clone, Debug, PartialEq)]
pub struct PlayerProfile {
    pub uid: u64,
    pub pid: String,
    pub server_id: u32,
    pub group_id: String,
    pub uname: String,
    pub utid: u32,
    pub protagonist_hid: u64,
    pub level: u32,
    pub exp: u64,
    pub vip: u32,
    pub vip_exp: u64,
    pub fc: u64,
    pub fight_force_max: u64,
    pub is_recharge: u8,
    pub gold_recharge_accum_all: u64,
    pub currencies: BTreeMap<CurrencyType, u64>,
    pub execution_time: u64,
    pub buy_execution_accum: u32,
    pub buy_execution_time: u64,
    pub energy_time: u64,
    pub buy_copper_accum: u32,
    pub buy_copper_time: u64,
    pub dress_id: u32,
    pub attr_dress_id: u32,
    pub dress_info: BTreeMap<u32, u32>,
    pub dress_expire: BTreeMap<u32, u64>,
    pub dress_hero_info: Vec<u32>,
    pub avatar_id: u32,
    pub va_avatar: Vec<u32>,
    pub destiny: i32,
    pub destiny_star: u32,
    pub camp: u8,
    pub country: u8,
    pub post: u32,
    pub guild_id: u64,
    pub cross_guild_id: u64,
    pub town_id: u32,
    pub hero_bag_buy_times: u32,
    pub uname_change_num: u32,
    pub transfer_sex_count: u32,
    pub transfer_sex_buy_time: u64,
    pub create_time: u64,
    pub login_time: u64,
    pub last_login_time: u64,
    pub online_accum_time: u64,
    pub ban_chat_time: u64,
    pub server_open_time: String,
    pub va_config: BTreeMap<String, JsonValue>,
    pub copy_progress: BTreeMap<String, JsonValue>,
    pub raffle_state: BTreeMap<String, JsonValue>,
    pub va_recharge: BTreeMap<String, JsonValue>,
    pub event_state: BTreeMap<String, JsonValue>,
    pub act_star_claimed: Vec<u32>,
    pub act_star_sign_claimed: Vec<u32>,
    pub heroes: BTreeMap<u64, HeroInstance>,
    pub formation: FormationState,
    pub inventory: InventoryState,
    pub next_hid: u64,
    pub next_item_id: u64,
    pub revision: u64,
    pub tm_profile: Option<Box<PlayerProfile>>,
}

const CLOSE_SWITCHES: [&str; 26] = [
    "boss_close", "fiend_close", "spirit_close", "yanwu_close", "swap_close", "guildwar_close",
    "guildmanwar_close", "pet_close", "passcity_close", "swap_country_close", "world_team_close",
    "world_mine_close", "godArm_close", "awake_close", "awake_copy_close", "halidom_close",
    "huntdeer_close", "classic_war_close", "country_war_close", "unify_close", "first_ride_close",
    "soaring_copy_close", "activity_weekly_close", "activity_monthly_close", "activity_beauty_close",
    "active_task_shop_close",
];

impl PlayerProfile {
    #[allow(clippy::too_many_arguments)]
    fn base_shell(
        uid: u64,
        pid: String,
        server_id: u32,
        group_id: String,
        uname: String,
        utid: u32,
        level: u32,
        exp: u64,
        vip: u32,
        vip_exp: u64,
        is_recharge: u8,
        gold_recharge_accum_all: u64,
        currencies: BTreeMap<CurrencyType, u64>,
        dress_id: u32,
        attr_dress_id: u32,
        server_open_time: String,
        now_ts: u64,
    ) -> Self {
        let protagonist_hid = 10_000_001u64;
        let heroes = BTreeMap::from([(protagonist_hid, HeroInstance::new(protagonist_hid, utid, level))]);
        Self {
            uid, pid, server_id, group_id, uname, utid, protagonist_hid, level, exp, vip, vip_exp,
            fc: 0, fight_force_max: 0, is_recharge, gold_recharge_accum_all, currencies,
            execution_time: now_ts, buy_execution_accum: 0, buy_execution_time: now_ts,
            energy_time: now_ts, buy_copper_accum: 0, buy_copper_time: now_ts,
            dress_id, attr_dress_id, dress_info: BTreeMap::from([(dress_id, 1)]),
            dress_expire: BTreeMap::new(), dress_hero_info: Vec::new(), avatar_id: 0, va_avatar: Vec::new(),
            destiny: -1, destiny_star: 0, camp: 0, country: 1, post: 0, guild_id: 0, cross_guild_id: 0,
            town_id: 1, hero_bag_buy_times: 0, uname_change_num: 0, transfer_sex_count: 0, transfer_sex_buy_time: 0,
            create_time: now_ts, login_time: now_ts, last_login_time: now_ts, online_accum_time: 0, ban_chat_time: 0,
            server_open_time, va_config: BTreeMap::new(), copy_progress: BTreeMap::new(),
            raffle_state: BTreeMap::new(), va_recharge: BTreeMap::new(), event_state: BTreeMap::new(),
            act_star_claimed: Vec::new(), act_star_sign_claimed: Vec::new(), heroes,
            formation: FormationState::with_protagonist(protagonist_hid), inventory: InventoryState::new(),
            next_hid: protagonist_hid + 1, next_item_id: 1_000_001, revision: 1, tm_profile: None,
        }
    }

    pub fn new_character(
        uid: u64,
        pid: impl Into<String>,
        group_id: impl Into<String>,
        utid: u32,
        uname: impl Into<String>,
        now_ts: u64,
        starter: &StarterPackConfig,
    ) -> Result<Self> {
        let _ = Gender::from_utid(utid)?;
        let uname_str = uname.into();
        let trimmed = uname_str.trim();
        if trimmed.is_empty() || trimmed.chars().count() > 15 {
            return Err(PlayerError::InvalidParameter("character uname must be 1..=15 Unicode characters".into()));
        }
        if starter.server_open_time.len() < 14 {
            return Err(PlayerError::InvalidParameter("server_open_time must be at least 14 chars (YYYYMMDDHHMMSS)".into()));
        }

        let mut currencies: BTreeMap<CurrencyType, u64> = CurrencyType::ALL.into_iter().map(|c| (c, 0)).collect();
        for (ct, val) in [
            (CurrencyType::Gold, starter.gold),
            (CurrencyType::GoldBind, starter.gold_bind),
            (CurrencyType::Copper, starter.copper.min(MAX_LUA_SAFE_INT)),
            (CurrencyType::HeroSoul, starter.hero_soul),
            (CurrencyType::Prestige, starter.prestige),
            (CurrencyType::ArenaCoin, starter.prestige),
            (CurrencyType::JewelNum, starter.jewel_num),
            (CurrencyType::AwakeArmCoin, starter.jewel_num),
            (CurrencyType::Execution, starter.execution),
            (CurrencyType::Energy, starter.energy),
        ] {
            currencies.insert(ct, val);
        }

        let fashion_id = starter.default_fashion_id.max(1);
        let group_str = group_id.into();
        let trimmed_group = group_str.strip_prefix("game").unwrap_or(&group_str).trim();
        let resolved_group = if trimmed_group.is_empty() { starter.default_group_id.clone() } else { trimmed_group.to_string() };
        let resolved_server_id = parse_server_id_from_group(&resolved_group, starter.server_id);
        let init_lv = starter.initial_level.max(1);
        let init_exp = gserver_data::exp_curve_by_id(1).map_or(0, |c| c.total_exp_for_level(init_lv));

        let mut profile = Self::base_shell(
            uid, pid.into(), resolved_server_id, resolved_group, trimmed.to_string(), utid,
            init_lv, init_exp, starter.initial_vip, starter.initial_vip_exp,
            u8::from(starter.initial_vip > 0), starter.initial_vip_exp, currencies,
            fashion_id, fashion_id, starter.server_open_time.clone(), now_ts,
        );

        for seed in &starter.companion_heroes {
            let hid = profile.summon_hero(seed.htid, seed.level)?;
            if seed.evolve_level > 0 {
                if let Some(h) = profile.heroes.get_mut(&hid) { h.evolve_level = seed.evolve_level; }
            }
            if let Some(slot) = seed.auto_deploy_slot {
                profile.set_squad_slot(slot, hid)?;
            }
        }
        for item_seed in &starter.starter_items {
            if item_seed.count > 0 {
                profile.add_item(item_seed.item_template_id, item_seed.count, now_ts)?;
            }
        }
        profile.recalculate_fight_force();
        profile.revision = 1;
        Ok(profile)
    }

    pub fn new_tm_character(main: &PlayerProfile, starter_htid: u32, now_ts: u64) -> Result<Self> {
        let mut currencies: BTreeMap<CurrencyType, u64> = CurrencyType::ALL.into_iter().map(|c| (c, 0)).collect();
        currencies.insert(CurrencyType::Gold, main.currency(CurrencyType::Gold));
        currencies.insert(CurrencyType::Copper, 50_000);
        currencies.insert(CurrencyType::Execution, 150);
        currencies.insert(CurrencyType::Energy, 30);

        let mut profile = Self::base_shell(
            main.uid, main.pid.clone(), main.server_id, main.group_id.clone(), main.uname.clone(), main.utid,
            1, 0, main.vip, main.vip_exp, main.is_recharge, main.gold_recharge_accum_all, currencies,
            main.dress_id.max(1), main.attr_dress_id.max(1), main.server_open_time.clone(), now_ts,
        );
        profile.avatar_id = main.avatar_id;
        profile.va_avatar = main.va_avatar.clone();
        profile.country = main.country;
        profile.va_config.insert("_is_tm_profile".into(), JsonValue::Bool(true));

        if starter_htid > 0 {
            let starter_hid = profile.summon_hero(starter_htid, 1)?;
            let _ = profile.set_squad_slot(2, starter_hid);
        }
        profile.recalculate_fight_force();
        profile.revision = 1;
        Ok(profile)
    }

    pub fn currency(&self, currency: CurrencyType) -> u64 {
        self.currencies.get(&currency).copied().unwrap_or(0).min(MAX_LUA_SAFE_INT)
    }

    pub const fn max_hero_capacity(&self) -> u32 { 200 + 10 * self.hero_bag_buy_times }

    pub fn is_tm_profile(&self) -> bool {
        self.uid >= 1_000_000_000
            || self.va_config.get("_is_tm_profile").and_then(JsonValue::as_bool) == Some(true)
    }

    fn bag_item_to_calc_input(item: &EquippedItem, subslot: u8) -> gserver_data::EquippedItemInput {
        let u32_of = |key: &str, def: u32| -> u32 {
            item.va_item_text
                .get(key)
                .and_then(JsonValue::as_u64)
                .and_then(|v| u32::try_from(v).ok())
                .unwrap_or(def)
        };
        let mut gem_tids = Vec::new();
        let rune_id = u32_of("rune_id", 0);
        if rune_id > 0 {
            gem_tids.push(rune_id);
        }
        if let Some(gem_map) = item.va_item_text.get("godArm_va_gem").and_then(JsonValue::as_object) {
            for v in gem_map.values() {
                if let Some(gtid) = v.as_u64().and_then(|n| u32::try_from(n).ok()).filter(|&n| n > 0) {
                    gem_tids.push(gtid);
                }
            }
        }
        let mut wash_attrs = Vec::new();
        for wkey in ["wash", "godArm_wash", "wash_attr"] {
            if let Some(wmap) = item.va_item_text.get(wkey).and_then(JsonValue::as_object) {
                for (ak, av) in wmap {
                    if let (Ok(affix), Some(val)) = (ak.parse::<u16>(), av.as_i64()) {
                        wash_attrs.push((affix, val));
                    }
                }
            }
        }
        gserver_data::EquippedItemInput {
            item_template_id: item.item_template_id,
            subslot,
            reinforce_level: u32_of("reinforce_level", 1).max(1),
            progress_level: u32_of("progress_level", 0),
            upgrade_level: u32_of("upgrade_level", 0),
            star_level: u32_of("star_level", 0),
            break_level: u32_of("break_level", 0),
            gem_tids,
            wash_attrs,
        }
    }

    fn hero_to_calc_input(&self, hero: &HeroInstance, slot_opt: Option<u8>) -> gserver_data::HeroCalcInput {
        let is_protag = hero.is_protagonist() || hero.hid == self.protagonist_hid;
        let (country, sex) = gserver_data::hero_by_htid(hero.htid)
            .map(|h| (h.kingdom as u8, h.sex))
            .or_else(|| gserver_data::authentic_hero(hero.htid).map(|h| (h.country, 1)))
            .unwrap_or((self.country.max(1), if self.utid.is_multiple_of(2) { 2 } else { 1 }));
        let mut wash_attrs = Vec::new();
        for (ak, av) in &hero.va_use_wash {
            if let (Ok(affix), Some(val)) = (ak.parse::<u16>(), av.as_i64()) {
                wash_attrs.push((affix, val));
            }
        }
        let mut arms = Vec::new();
        let mut spirits = Vec::new();
        let mut extra_equips = Vec::new();
        if let Some(slot) = slot_opt {
            if let Some(eq_map) = self.formation.arming.get(&slot) {
                for (&sub, it) in eq_map {
                    arms.push(Self::bag_item_to_calc_input(it, sub));
                }
            }
            if let Some(sp_map) = self.formation.spirit.get(&slot) {
                for (&sub, it) in sp_map {
                    spirits.push(Self::bag_item_to_calc_input(it, sub));
                }
            }
            for sub_outer in [&self.formation.yan_wu, &self.formation.brochure, &self.formation.soul_skill] {
                if let Some(m) = sub_outer.get(&slot) {
                    for (&sub, it) in m {
                        extra_equips.push(Self::bag_item_to_calc_input(it, sub));
                    }
                }
            }
            if let Some(ss) = self.formation.soul_stone.get(&slot) {
                extra_equips.push(Self::bag_item_to_calc_input(ss, 1));
            }
            if let Some(sj) = self.formation.soul_jade.get(&slot) {
                extra_equips.push(Self::bag_item_to_calc_input(sj, 2));
            }
        }
        gserver_data::HeroCalcInput {
            hid: hero.hid,
            htid: hero.htid,
            is_protagonist: is_protag,
            country,
            sex,
            level: hero.level.max(1),
            evolve_level: hero.evolve_level,
            upgrade_level: hero.upgrade_level,
            hero_star_level: hero.hero_star_level.max(1),
            hero_star_pos: hero.hero_star_pos,
            awake_rank: hero.awake_rank,
            awake_level: hero.awake_level,
            gold_rank: hero.gold_rank,
            gold_level: hero.gold_level,
            dark_gold_rank: hero.dark_gold_rank,
            purple_gold_rank: hero.purple_gold_rank,
            color_gold_rank: hero.color_gold_rank,
            nirvana_gold_rank: hero.nirvana_gold_rank,
            gild_gold_rank: hero.gild_gold_rank,
            iron_gold_rank: hero.iron_gold_rank,
            dress_id: hero.dress_id,
            wash_attrs,
            arms,
            spirits,
            extra_equips,
        }
    }

    pub fn build_squad_calc_input(&self) -> gserver_data::SquadCalcInput {
        let is_tm = self.is_tm_profile();
        let mut slots: [Option<gserver_data::HeroCalcInput>; 6] = [None, None, None, None, None, None];
        for slot in 1..=6u8 {
            if let Some(&hid) = self.formation.position.get(&slot).filter(|&&h| h > 0) {
                if let Some(hero) = self.heroes.get(&hid) {
                    slots[(slot - 1) as usize] = Some(self.hero_to_calc_input(hero, Some(slot)));
                }
            }
        }
        let partner_htids: Vec<u32> = self
            .formation
            .partner
            .values()
            .filter(|&&hid| hid > 0)
            .filter_map(|hid| self.heroes.get(hid).map(|h| h.htid))
            .collect();
        let mut buddies = Vec::new();
        for (&bslot, &bhid) in &self.formation.buddy {
            if bhid > 0 {
                if let Some(bhero) = self.heroes.get(&bhid) {
                    let blv = self.formation.buddy_level_info.get(&bslot).copied().unwrap_or(1);
                    buddies.push((bslot, self.hero_to_calc_input(bhero, None), blv));
                }
            }
        }
        let god_animals: Vec<gserver_data::EquippedItemInput> = self
            .formation
            .godanimal
            .iter()
            .filter_map(|(&s, opt)| opt.as_ref().map(|it| Self::bag_item_to_calc_input(it, s)))
            .collect();
        let top_animals: Vec<gserver_data::EquippedItemInput> = self
            .formation
            .topanimal
            .iter()
            .filter_map(|(&s, opt)| opt.as_ref().map(|it| Self::bag_item_to_calc_input(it, s)))
            .collect();
        let fashions: Vec<(u32, u32)> = self.dress_info.iter().map(|(&fid, &lv)| (fid, lv)).collect();
        let astrolabe_max_node = u32::try_from(self.destiny).unwrap_or(0);

        gserver_data::SquadCalcInput {
            is_tm,
            slots,
            partner_htids,
            buddies,
            god_animals,
            top_animals,
            fashions,
            astrolabe_max_node,
        }
    }

    pub fn compute_squad_combat_stats(&self) -> gserver_data::SquadCalcOutput {
        let input = self.build_squad_calc_input();
        gserver_data::AuthenticGameDb::global().compute_squad(&input)
    }

    pub fn compute_single_hero_combat_stats(&self, hero: &HeroInstance) -> gserver_data::HeroCombatStats {
        let slot_opt = self.formation.squad_slot_of(hero.hid);
        if let Some(slot) = slot_opt {
            let squad_out = self.compute_squad_combat_stats();
            if let Some(st) = &squad_out.slot_stats[(slot - 1) as usize] {
                return st.clone();
            }
        }
        let h_in = self.hero_to_calc_input(hero, None);
        gserver_data::AuthenticGameDb::global().compute_single_hero(&h_in, self.is_tm_profile())
    }

    pub fn recalculate_fight_force(&mut self) {
        let input = self.build_squad_calc_input();
        let db = gserver_data::AuthenticGameDb::global();
        let out = db.compute_squad(&input);
        db.cache_player_squad_input(self.uid, input.is_tm, input);
        self.fc = out.total_fight_force;
        self.fight_force_max = self.fight_force_max.max(self.fc);
    }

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
        let prestige = self.currency(CurrencyType::Prestige).max(self.currency(CurrencyType::ArenaCoin));
        let jewel = self.currency(CurrencyType::JewelNum).max(self.currency(CurrencyType::AwakeArmCoin));
        let clan = self.currency(CurrencyType::ClanContri).max(self.currency(CurrencyType::GuildPoint));
        let world_coin = self.currency(CurrencyType::WorldCoin).max(self.currency(CurrencyType::WorldTeamCoin));
        for (k, v) in [
            ("prestige", prestige), ("prestige_num", prestige), ("arena_coin", prestige),
            ("tower_num", self.currency(CurrencyType::TowerCoin)),
            ("jewel_num", jewel), ("jewel", jewel), ("awakeArm_coin", jewel), ("awake_coin", jewel),
            ("guild_point", clan), ("clan_contri", clan),
            ("god_animal_coin", self.currency(CurrencyType::GodanimalCoin)),
            ("world_team_coin", world_coin), ("world_coin", world_coin),
            ("gold_num", self.currency(CurrencyType::Gold)),
            ("soul_num", self.currency(CurrencyType::HeroSoul)),
            ("stamina", self.currency(CurrencyType::Energy)),
            ("stamina_time", self.energy_time),
            ("huntdeer_coin", self.va_config.get("_ext_huntdeer_coin").and_then(JsonValue::as_u64).unwrap_or(0)),
            ("bingfu_coin", self.va_config.get("_ext_bingfu_coin").and_then(JsonValue::as_u64).unwrap_or(0)),
            ("star_soul", self.va_config.get("_ext_star_soul").and_then(JsonValue::as_u64).unwrap_or(0)),
            ("darkgold_coin", self.va_config.get("_ext_darkgold_coin").and_then(JsonValue::as_u64).unwrap_or(0)),
            ("babel_tower_coin", self.va_config.get("_ext_babel_tower_coin").and_then(JsonValue::as_u64).unwrap_or(0)),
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

    pub fn record_recharge_nb(&mut self, nb_equiv: u64, now_ts: u64) {
        if nb_equiv == 0 { return; }
        self.gold_recharge_accum_all = self.gold_recharge_accum_all.saturating_add(nb_equiv);
        self.vip_exp = self.vip_exp.saturating_add(nb_equiv);
        self.vip = self.vip.max(vip_level_from_exp(self.vip_exp));
        self.is_recharge = 1;

        let day_bucket = now_ts / 86_400;
        let mut sign_map = self.event_state.get("sign").and_then(JsonValue::as_object).cloned().unwrap_or_default();
        let same_day = sign_map.get("recharge_day_bucket").and_then(JsonValue::as_u64) == Some(day_bucket);
        let today_nb = (if same_day { sign_map.get("today_recharge_nb").and_then(JsonValue::as_u64).unwrap_or(0) } else { 0 }).saturating_add(nb_equiv);
        let mut va_rs = if same_day { sign_map.get("va_recharge_sign").and_then(JsonValue::as_object).cloned().unwrap_or_default() } else { BTreeMap::new() };
        for tier in [8u64, 40, 100] {
            if today_nb >= tier {
                let k = tier.to_string();
                if va_rs.get(&k).and_then(JsonValue::as_bool) != Some(true) {
                    va_rs.insert(k, JsonValue::Bool(false));
                }
            }
        }
        sign_map.insert("recharge_day_bucket".into(), JsonValue::from(day_bucket));
        sign_map.insert("today_recharge_nb".into(), JsonValue::from(today_nb));
        sign_map.insert("va_recharge_sign".into(), JsonValue::Object(va_rs));
        self.event_state.insert("sign".into(), JsonValue::Object(sign_map));

        let rmb_equiv = (nb_equiv / 10).max(1);
        let prev_act_rech = self.event_state.get("act_recharge_rmb").and_then(JsonValue::as_u64).unwrap_or(0);
        self.event_state.insert("act_recharge_rmb".into(), JsonValue::from(prev_act_rech.saturating_add(rmb_equiv)));

        let mut single_map = self.event_state.get("act_single_recharge").and_then(JsonValue::as_object).cloned().unwrap_or_default();
        for req_rmb in [6u64, 30, 98, 198, 328, 648] {
            if rmb_equiv >= req_rmb {
                let k = req_rmb.to_string();
                let mut entry = single_map.get(&k).and_then(JsonValue::as_object).cloned().unwrap_or_default();
                let cur_max = entry.get("max_num").and_then(JsonValue::as_u64).unwrap_or(0);
                let cur_now = entry.get("now_num").and_then(JsonValue::as_u64).unwrap_or(0);
                entry.insert("max_num".into(), JsonValue::from((cur_max + 1).min(5)));
                entry.insert("now_num".into(), JsonValue::from(cur_now));
                single_map.insert(k, JsonValue::Object(entry));
            }
        }
        self.event_state.insert("act_single_recharge".into(), JsonValue::Object(single_map));
        self.bump_revision();
    }

    pub fn to_vnsg2_user_update(&self) -> JsonValue {
        let tm_coin = self.va_config.get("_ext_tm_treasure_shop_coin").and_then(JsonValue::as_u64).unwrap_or(0);
        let mut val = jobj! {
            "uname" => self.uname.clone(),
            "utid" => self.utid,
            "htid" => self.utid,
            "level" => self.level,
            "exp" => self.exp,
            "vip" => self.vip,
            "vip_exp" => self.vip_exp,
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
            m.insert("open_carnival3_info".into(), self.resolve_open_carnival3_info());
        }
        val
    }

    fn insert_common_profile_fields(&self, m: &mut BTreeMap<String, JsonValue>) {
        let d_info: BTreeMap<String, JsonValue> = self.dress_info.iter().map(|(k, &v)| (k.to_string(), JsonValue::from(v))).collect();
        let d_exp: BTreeMap<String, JsonValue> = self.dress_expire.iter().map(|(k, &v)| (k.to_string(), JsonValue::from(v))).collect();
        let tm_coin = self.va_config.get("_ext_tm_treasure_shop_coin").and_then(JsonValue::as_u64).unwrap_or(0);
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
            ("fight_force_max", JsonValue::from(self.fight_force_max.min(MAX_LUA_SAFE_INT))),
            ("is_recharge", JsonValue::from(self.is_recharge)),
            ("gold_recharge_accum_all", JsonValue::from(self.gold_recharge_accum_all)),
            ("execution_time", JsonValue::from(self.execution_time)),
            ("buy_execution_accum", JsonValue::from(self.buy_execution_accum)),
            ("buy_execution_time", JsonValue::from(self.buy_execution_time)),
            ("energy_time", JsonValue::from(self.energy_time)),
            ("buy_copper_accum", JsonValue::from(self.buy_copper_accum)),
            ("buy_copper_time", JsonValue::from(self.buy_copper_time)),
            ("dress_id", JsonValue::from(self.dress_id)),
            ("attr_dress_id", JsonValue::from(self.attr_dress_id)),
            ("dress_info", JsonValue::Object(d_info)),
            ("dress_expire", JsonValue::Object(d_exp)),
            ("dress_hero_info", JsonValue::Array(self.dress_hero_info.iter().map(|&x| JsonValue::from(x)).collect())),
            ("avatar_id", JsonValue::from(self.avatar_id)),
            ("va_avatar", JsonValue::Array(self.va_avatar.iter().map(|&x| JsonValue::from(x)).collect())),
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
            ("hero_bag_buy_times", JsonValue::from(self.hero_bag_buy_times)),
            ("uname_change_num", JsonValue::from(self.uname_change_num)),
            ("create_time", JsonValue::from(self.create_time)),
            ("login_time", JsonValue::from(self.login_time)),
            ("last_login_time", JsonValue::from(self.last_login_time)),
            ("online_accum_time", JsonValue::from(self.online_accum_time)),
            ("ban_chat_time", JsonValue::from(self.ban_chat_time)),
            ("activity_login_give_gold_open_time", JsonValue::from(0u64)),
            ("server_open_time", JsonValue::from(self.server_open_time.clone())),
        ] {
            m.insert(k.into(), v);
        }
    }

    pub fn to_vnsg2_get_user(&self) -> JsonValue {
        let mut m = BTreeMap::new();
        self.insert_common_profile_fields(&mut m);
        self.insert_currency_wire_fields(&mut m);
        let min_exp = gserver_data::exp_curve_by_id(1).map_or(0, |c| c.total_exp_for_level(self.level.max(1)));
        let exp = self.exp.max(min_exp);
        m.insert("htid".into(), JsonValue::from(self.utid));
        m.insert("exp".into(), JsonValue::from(exp));
        m.insert("exp_num".into(), JsonValue::from(exp));
        m.insert("fight_force".into(), JsonValue::from(self.fc));
        if let Some(di) = m.get("dress_info").cloned() {
            m.insert("dress".into(), di);
        }
        m.insert("va_recharge".into(), self.build_va_recharge_json());
        m.insert("va_user".into(), jobj! { "dress" => self.dress_id, "va_config" => JsonValue::Object(self.va_config.clone()) });
        m.insert("hero_bag_used".into(), JsonValue::from(self.heroes.len() as u32));
        m.insert("open_carnival3_info".into(), self.resolve_open_carnival3_info());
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
        m.insert("protagonist_hid".into(), JsonValue::from(self.protagonist_hid));
        m.insert("exp".into(), JsonValue::from(self.exp));
        m.insert("transfer_sex_count".into(), JsonValue::from(self.transfer_sex_count));
        m.insert("transfer_sex_buy_time".into(), JsonValue::from(self.transfer_sex_buy_time));

        let mut curr_obj = BTreeMap::new();
        for c in CurrencyType::ALL {
            let v = self.currency(c);
            if v > 0 || matches!(c,
                CurrencyType::Gold | CurrencyType::GoldBind | CurrencyType::Copper | CurrencyType::HeroSoul
                | CurrencyType::Prestige | CurrencyType::ArenaCoin | CurrencyType::TowerCoin | CurrencyType::JewelNum
                | CurrencyType::AwakeArmCoin | CurrencyType::GuildPoint | CurrencyType::ClanContri
                | CurrencyType::GodarmCoin | CurrencyType::PetCoin | CurrencyType::GodanimalCoin
                | CurrencyType::WorldTeamCoin | CurrencyType::WorldCoin | CurrencyType::Execution | CurrencyType::Energy
            ) {
                curr_obj.insert(c.vnsg2_key().into(), JsonValue::from(v));
            }
        }
        for (alias, ct) in [
            ("soul_num", CurrencyType::HeroSoul), ("tower_num", CurrencyType::TowerCoin),
            ("jewel", CurrencyType::JewelNum), ("awake_coin", CurrencyType::AwakeArmCoin),
            ("god_animal_coin", CurrencyType::GodanimalCoin), ("stamina", CurrencyType::Energy),
        ] {
            curr_obj.insert(alias.into(), JsonValue::from(self.currency(ct)));
        }
        m.insert("currencies".into(), JsonValue::Object(curr_obj));
        m.insert("va_config".into(), JsonValue::Object(self.va_config.clone()));
        m.insert("raffle_state".into(), JsonValue::Object(self.raffle_state.clone()));
        for (k, map) in [("copy_progress", &self.copy_progress), ("va_recharge", &self.va_recharge), ("event_state", &self.event_state)] {
            if !map.is_empty() { m.insert(k.into(), JsonValue::Object(map.clone())); }
        }
        for (k, vec) in [("act_star_claimed", &self.act_star_claimed), ("act_star_sign_claimed", &self.act_star_sign_claimed)] {
            if !vec.is_empty() { m.insert(k.into(), JsonValue::Array(vec.iter().map(|&x| JsonValue::from(x)).collect())); }
        }
        m.insert("heroes".into(), JsonValue::Object(self.heroes.iter().map(|(hid, h)| (hid.to_string(), h.to_vnsg2_hero_info())).collect()));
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
        let mut currencies: BTreeMap<CurrencyType, u64> = CurrencyType::ALL.into_iter().map(|c| (c, 0)).collect();
        let canonical = |k: &str| CurrencyType::ALL.into_iter().find(|c| c.vnsg2_key() == k);
        let cap_amt = |ct: CurrencyType, amt: u64| if ct == CurrencyType::Copper { amt.min(MAX_LUA_SAFE_INT) } else { amt };

        if let Some(curr_obj) = r.opt_obj("currencies")? {
            for (k, v) in curr_obj {
                let amount = v.as_u64().or_else(|| v.as_str().and_then(|s| s.parse::<u64>().ok()))
                    .ok_or_else(|| PlayerError::Json(format!("invalid currency '{k}'")))?;
                if let Some(ct) = canonical(k) {
                    currencies.insert(ct, cap_amt(ct, amount));
                }
            }
            for (k, v) in curr_obj {
                if canonical(k).is_none() {
                    if let Some(ct) = CurrencyType::from_key(k) {
                        let amount = v.as_u64().or_else(|| v.as_str().and_then(|s| s.parse::<u64>().ok())).unwrap_or(0);
                        let entry = currencies.entry(ct).or_insert(0);
                        if *entry == 0 && amount > 0 { *entry = cap_amt(ct, amount); }
                    }
                }
            }
        }

        let mut dress_info = BTreeMap::new();
        for (k, v) in r.opt_obj("dress_info")?.into_iter().flatten() {
            let fid: u32 = k.parse().map_err(|_| PlayerError::Json("invalid dress_info key".into()))?;
            dress_info.insert(fid, v.as_u64().and_then(|n| u32::try_from(n).ok()).unwrap_or(1));
        }
        let attr_dress_id = r.opt_u32("attr_dress_id", 1)?;
        dress_info.entry(attr_dress_id).or_insert(1);

        let mut dress_expire = BTreeMap::new();
        for (k, v) in r.opt_obj("dress_expire")?.into_iter().flatten() {
            let fid: u32 = k.parse().map_err(|_| PlayerError::Json("invalid dress_expire key".into()))?;
            dress_expire.insert(fid, v.as_u64().unwrap_or(0));
        }

        let read_u32_vec = |key: &str, dedup_sort: bool| -> Result<Vec<u32>> {
            let mut out = Vec::new();
            for v in r.opt_arr(key)?.into_iter().flatten() {
                if let Some(id) = v.as_u64().and_then(|n| u32::try_from(n).ok()) {
                    if !dedup_sort || !out.contains(&id) { out.push(id); }
                }
            }
            if dedup_sort { out.sort_unstable(); }
            Ok(out)
        };

        let mut heroes = BTreeMap::new();
        for (k, h_val) in r.opt_obj("heroes")?.ok_or_else(|| PlayerError::Json("missing heroes object".into()))? {
            let hid: u64 = k.parse().map_err(|_| PlayerError::Json("invalid hero key".into()))?;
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
            server_open_time: r.opt_str("server_open_time")?.unwrap_or_else(|| "20261124090000".into()),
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
                    tm.va_config.insert("_is_tm_profile".into(), JsonValue::Bool(true));
                    let tm_in = tm.build_squad_calc_input();
                    gserver_data::AuthenticGameDb::global().cache_player_squad_input(tm.uid, true, tm_in);
                    Some(Box::new(tm))
                }
                _ => None,
            },
        });
        let loaded = loaded?;
        let sq_in = loaded.build_squad_calc_input();
        gserver_data::AuthenticGameDb::global().cache_player_squad_input(loaded.uid, sq_in.is_tm, sq_in);
        Ok(loaded)
    }
}

pub fn to_vnsg2_other_position_info(profile: &PlayerProfile) -> JsonValue {
    profile.to_vnsg2_other_position_info()
}
