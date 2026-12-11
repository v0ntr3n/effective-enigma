mod daily_rollover;
mod storage_serde;
mod wire_vnsg2;

pub use daily_rollover::{
    next_utc7_midnight_ts, prev_utc7_midnight_ts, utc7_day_index, utc7_month_index,
    utc7_week_index, LAST_DAILY_RESET_DAY_KEY, UTC7_OFFSET_SECS,
};
pub use storage_serde::StorageProfileRef;

use std::collections::BTreeMap;

use crate::bag::InventoryState;
use crate::error::{PlayerError, Result};
use crate::formation::FormationState;
use crate::json::JsonValue;

pub use crate::bag::BagItem as EquippedItem;
pub use wire_vnsg2::to_vnsg2_other_position_info;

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
            _ if gserver_data::is_protagonist_htid(utid) => Ok(if utid % 2 == 1 {
                Self::Male
            } else {
                Self::Female
            }),
            _ => Err(PlayerError::InvalidParameter(format!(
                "invalid protagonist utid={utid} (expected 1=Male or 2=Female)"
            ))),
        }
    }
}

macro_rules! define_currencies {
    ($(($var:ident, $key:literal)),+ $(,)?) => {
        #[repr(u8)]
        #[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Hash)]
        pub enum CurrencyType { $($var),+ }

        impl CurrencyType {
            pub const COUNT: usize = 52;
            pub const ALL: [CurrencyType; Self::COUNT] = [$(Self::$var),+];

            #[inline]
            pub const fn index(self) -> usize {
                self as usize
            }

            pub const fn vnsg2_key(self) -> &'static str {
                match self { $(Self::$var => $key),+ }
            }
        }
    };
}

define_currencies! {
    (Gold, "gold"), (GoldBind, "gold_bind"), (Copper, "copper"),
    (HeroSoul, "hero_soul"), (Prestige, "prestige"), (Fame, "fame"),
    (Execution, "execution"), (Energy, "energy"), (JewelNum, "jewel_num"),
    (ArenaCoin, "arena_coin"), (TowerCoin, "tower_coin"), (BusinessCoin, "business_coin"),
    (RebelCoin, "rebel_coin"), (Stone, "stone"), (BossCoin, "boss_coin"),
    (AwakeArmCoin, "awakeArm_coin"), (LordwarCoin, "lordwar_coin"), (GodarmCoin, "godarm_coin"),
    (PetCoin, "pet_coin"), (GodanimalCoin, "godanimal_coin"), (GodAnimalExploreCoin, "god_animal_explore_coin"),
    (WorldTeamCoin, "world_team_coin"), (WorldPersonScore, "world_person_score"), (Grain, "grain"),
    (HeroLegendCoin, "hero_legend_coin"), (LegendBookCoin, "legend_book_coin"), (BrochureCoin, "brochure_coin"),
    (Strategy, "strategy"), (GuildPoint, "guild_point"), (SpiritCoin, "spirit_coin"),
    (ClassicWarCoin, "classic_war_coin"), (BingshuCoin, "bingshu_coin"), (DevilCoin, "devil_coin"),
    (CountryWarCoin, "country_war_coin"), (UnifyCoin, "unify_coin"), (FirstRideCoin, "first_ride_coin"),
    (SoaringCoin, "soaring_coin"), (QushuiyanCoin, "qushuiyan_coin"), (CrossGuildCoin, "cross_guild_coin"),
    (CrossGuildTechCoin, "cross_guild_tech_coin"), (VoucherCoin, "voucher_coin"), (TimeMachineVoucherCoin, "time_machine_voucher_coin"),
    (IronGoldCoin, "iron_gold_coin"), (HunshixilianCoin, "hunshixilian_coin"), (SecretPassScore, "secret_pass_score"),
    (SkincoinPurple, "skincoin_purple"), (SkincoinOrange, "skincoin_orange"), (SkincoinRed, "skincoin_red"),
    (SkincoinGold, "skincoin_gold"), (SkincoinDarkgold, "skincoin_darkgold"), (ClanContri, "clan_contri"),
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

const _: () = {
    let mut i = 0;
    while i < CurrencyType::COUNT {
        assert!(CurrencyType::ALL[i].index() == i);
        i += 1;
    }
};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct CurrencyWallet([u64; CurrencyType::COUNT]);

impl Default for CurrencyWallet {
    #[inline]
    fn default() -> Self {
        Self::new()
    }
}

impl CurrencyWallet {
    #[inline]
    pub const fn new() -> Self {
        Self([0; CurrencyType::COUNT])
    }

    #[inline]
    pub const fn get_val(&self, ct: CurrencyType) -> u64 {
        self.0[ct.index()]
    }

    #[inline]
    pub fn get(&self, ct: &CurrencyType) -> Option<&u64> {
        Some(&self.0[ct.index()])
    }

    #[inline]
    pub fn get_mut(&mut self, ct: &CurrencyType) -> Option<&mut u64> {
        Some(&mut self.0[ct.index()])
    }

    #[inline]
    pub fn insert(&mut self, ct: CurrencyType, val: u64) -> Option<u64> {
        let slot = &mut self.0[ct.index()];
        let prev = *slot;
        *slot = val;
        Some(prev)
    }

    #[inline]
    pub fn entry(&mut self, ct: CurrencyType) -> &mut u64 {
        &mut self.0[ct.index()]
    }

    #[inline]
    pub fn slot_mut(&mut self, ct: CurrencyType) -> &mut u64 {
        &mut self.0[ct.index()]
    }

    #[inline]
    pub const fn len(&self) -> usize {
        CurrencyType::COUNT
    }

    #[inline]
    pub const fn is_empty(&self) -> bool {
        false
    }

    pub fn iter(&self) -> impl Iterator<Item = (CurrencyType, &u64)> {
        CurrencyType::ALL.into_iter().zip(self.0.iter())
    }
}

impl std::ops::Index<&CurrencyType> for CurrencyWallet {
    type Output = u64;

    #[inline]
    fn index(&self, ct: &CurrencyType) -> &Self::Output {
        &self.0[ct.index()]
    }
}

impl<'a> IntoIterator for &'a CurrencyWallet {
    type Item = (CurrencyType, &'a u64);
    type IntoIter = std::iter::Zip<
        std::array::IntoIter<CurrencyType, { CurrencyType::COUNT }>,
        std::slice::Iter<'a, u64>,
    >;

    fn into_iter(self) -> Self::IntoIter {
        CurrencyType::ALL.into_iter().zip(self.0.iter())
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
        let items = [
            (10_010, 20),
            (22_102, 10),
            (112_001, 1),
            (122_001, 1),
            (132_001, 1),
            (142_001, 1),
            (182_001, 1),
            (192_001, 1),
            (50_101, 30),
        ];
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
            companion_heroes: vec![StarterHeroSeed {
                htid: 426,
                level: 1,
                evolve_level: 0,
                auto_deploy_slot: Some(2),
            }],
            starter_items: items
                .into_iter()
                .map(|(item_template_id, count)| StarterItemSeed {
                    item_template_id,
                    count,
                })
                .collect(),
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
    pub fn is_banned(&self, now_ts: u64) -> bool {
        self.banned_until > now_ts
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

pub type HeroModel = HeroInstance;

/// Authentic `pill.db` (`pill_config` IDs `1..=35`, `pill_number = [7, 5]` in `current_config.db`):
/// `(cost_items: &[(pill_item_tid, count)], level_stone_cost_10029)`.
pub const AUTHENTIC_PILL_CONFIGS: [(&[(u32, u32)], u32); 35] = [
    (&[(1_200_301, 1), (1_200_401, 1)], 100), // id=1  (rank 0, lv 0)
    (&[(1_200_201, 1), (1_200_201, 1)], 100), // id=2  (rank 0, lv 1)
    (&[(1_200_101, 1), (1_200_401, 1)], 200), // id=3  (rank 0, lv 2)
    (&[(1_200_201, 1), (1_200_201, 1)], 200), // id=4  (rank 0, lv 3)
    (&[(1_200_101, 1), (1_200_201, 1), (1_200_301, 1)], 0), // id=5  (rank 0, lv 4)
    (&[(1_200_202, 1), (1_200_301, 1)], 100), // id=6  (rank 1, lv 0)
    (&[(1_200_202, 1), (1_200_401, 1)], 100), // id=7  (rank 1, lv 1)
    (&[(1_200_202, 1), (1_200_201, 1), (1_200_302, 1)], 200), // id=8  (rank 1, lv 2)
    (&[(1_200_102, 1), (1_200_101, 1), (1_200_402, 1)], 200), // id=9  (rank 1, lv 3)
    (
        &[
            (1_200_102, 1),
            (1_200_202, 1),
            (1_200_301, 1),
            (1_200_401, 1),
        ],
        0,
    ), // id=10 (rank 1, lv 4)
    (&[(1_200_203, 1), (1_200_302, 1)], 100), // id=11 (rank 2, lv 0)
    (&[(1_200_203, 1), (1_200_402, 1)], 100), // id=12 (rank 2, lv 1)
    (&[(1_200_203, 1), (1_200_202, 1), (1_200_303, 1)], 200), // id=13 (rank 2, lv 2)
    (&[(1_200_103, 1), (1_200_102, 1), (1_200_403, 1)], 200), // id=14 (rank 2, lv 3)
    (
        &[
            (1_200_103, 1),
            (1_200_203, 1),
            (1_200_302, 1),
            (1_200_402, 1),
        ],
        0,
    ), // id=15 (rank 2, lv 4)
    (&[(1_200_304, 1), (1_200_203, 1), (1_200_302, 1)], 100), // id=16 (rank 3, lv 0)
    (&[(1_200_404, 1), (1_200_203, 1), (1_200_402, 1)], 100), // id=17 (rank 3, lv 1)
    (
        &[
            (1_200_204, 1),
            (1_200_203, 1),
            (1_200_202, 1),
            (1_200_303, 1),
        ],
        200,
    ), // id=18 (rank 3, lv 2)
    (
        &[
            (1_200_104, 1),
            (1_200_103, 1),
            (1_200_102, 1),
            (1_200_403, 1),
        ],
        200,
    ), // id=19 (rank 3, lv 3)
    (
        &[
            (1_200_104, 1),
            (1_200_204, 1),
            (1_200_202, 1),
            (1_200_302, 1),
            (1_200_402, 1),
        ],
        0,
    ), // id=20 (rank 3, lv 4)
    (&[(1_200_305, 1), (1_200_203, 1), (1_200_302, 1)], 100), // id=21 (rank 4, lv 0)
    (&[(1_200_405, 1), (1_200_203, 1), (1_200_402, 1)], 100), // id=22 (rank 4, lv 1)
    (
        &[
            (1_200_205, 1),
            (1_200_203, 1),
            (1_200_202, 1),
            (1_200_303, 1),
        ],
        200,
    ), // id=23 (rank 4, lv 2)
    (
        &[
            (1_200_105, 1),
            (1_200_103, 1),
            (1_200_102, 1),
            (1_200_403, 1),
        ],
        200,
    ), // id=24 (rank 4, lv 3)
    (
        &[
            (1_200_105, 1),
            (1_200_205, 1),
            (1_200_203, 1),
            (1_200_303, 1),
            (1_200_403, 1),
        ],
        0,
    ), // id=25 (rank 4, lv 4)
    (&[(1_200_305, 1), (1_200_103, 1), (1_200_302, 1)], 100), // id=26 (rank 5, lv 0)
    (&[(1_200_405, 1), (1_200_103, 1), (1_200_402, 1)], 100), // id=27 (rank 5, lv 1)
    (
        &[
            (1_200_205, 1),
            (1_200_203, 1),
            (1_200_202, 1),
            (1_200_303, 1),
        ],
        200,
    ), // id=28 (rank 5, lv 2)
    (
        &[
            (1_200_105, 1),
            (1_200_103, 1),
            (1_200_102, 1),
            (1_200_403, 1),
        ],
        200,
    ), // id=29 (rank 5, lv 3)
    (
        &[
            (1_200_305, 1),
            (1_200_205, 1),
            (1_200_203, 1),
            (1_200_303, 1),
            (1_200_403, 1),
        ],
        0,
    ), // id=30 (rank 5, lv 4)
    (&[(1_200_305, 1), (1_200_103, 1), (1_200_302, 1)], 100), // id=31 (rank 6, lv 0)
    (&[(1_200_405, 1), (1_200_103, 1), (1_200_402, 1)], 100), // id=32 (rank 6, lv 1)
    (
        &[
            (1_200_205, 1),
            (1_200_203, 1),
            (1_200_202, 1),
            (1_200_303, 1),
        ],
        200,
    ), // id=33 (rank 6, lv 2)
    (
        &[
            (1_200_105, 1),
            (1_200_103, 1),
            (1_200_102, 1),
            (1_200_403, 1),
        ],
        200,
    ), // id=34 (rank 6, lv 3)
    (
        &[
            (1_200_405, 1),
            (1_200_205, 1),
            (1_200_203, 1),
            (1_200_303, 1),
            (1_200_403, 1),
        ],
        0,
    ), // id=35 (rank 6, lv 4 / max rank 7)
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
            .or_else(|| {
                gserver_data::exp_curve_by_id(curve_id).map(|c| c.total_exp_for_level(level.max(1)))
            })
            .unwrap_or(0)
    }

    pub fn new(hid: u64, htid: u32, level: u32) -> Self {
        let level = level.max(1);
        Self {
            hid,
            htid,
            dress_id: 0,
            skin_id: 0,
            level,
            exp: Self::min_total_exp_for_level(htid, level),
            evolve_level: 0,
            upgrade_level: 0,
            destiny: 0,
            is_lock: 0,
            hero_star_pos: 0,
            hero_star_level: 1,
            awake_rank: 0,
            awake_level: 0,
            gold_rank: 0,
            gold_level: 0,
            gold_status: 0,
            dark_gold_rank: 0,
            dark_gold_level: 0,
            purple_gold_rank: 0,
            purple_gold_level: 0,
            color_gold_rank: 0,
            color_gold_level: 0,
            nirvana_gold_rank: 0,
            nirvana_gold_level: 0,
            gild_gold_rank: 0,
            gild_gold_level: 0,
            iron_gold_rank: 0,
            iron_gold_level: 0,
            hero_pill_rank: 0,
            hero_pill_level: 0,
            wash_times: 0,
            talent: Vec::new(),
            va_fail_reward: BTreeMap::new(),
            va_use_wash: BTreeMap::new(),
            va_last_wash: BTreeMap::new(),
            va_wash_count: BTreeMap::new(),
            va_inlay: BTreeMap::new(),
        }
    }

    pub const fn is_protagonist(&self) -> bool {
        self.htid >= 1 && self.htid <= 36
    }

    pub fn resolved_battle_skills(&self) -> gserver_data::ResolvedHeroBattleSkills {
        gserver_data::resolve_hero_battle_skills_with_awake(self.htid, self.awake_rank)
    }

    pub fn battle_skill_ids(&self) -> (u32, u32) {
        let res = self.resolved_battle_skills();
        (res.normal_skill_id, res.rage_skill_id)
    }
}

pub const VIP_RECHARGE_REQUIRE: [u64; 17] = [
    0, 60, 300, 1_000, 3_000, 5_000, 10_000, 20_000, 40_000, 60_000, 100_000, 150_000, 200_000,
    300_000, 500_000, 700_000, 1_000_000,
];

pub fn parse_server_id_from_group(group_id: &str, fallback: u32) -> u32 {
    group_id
        .strip_prefix("game")
        .unwrap_or(group_id)
        .trim()
        .parse::<u32>()
        .unwrap_or(fallback)
}

pub fn vip_exp_for_level(vip_lv: u32) -> u64 {
    let idx = (vip_lv as usize).min(VIP_RECHARGE_REQUIRE.len() - 1);
    VIP_RECHARGE_REQUIRE[idx]
}

pub fn vip_level_from_exp(vip_exp: u64) -> u32 {
    VIP_RECHARGE_REQUIRE
        .iter()
        .take_while(|&&req| vip_exp >= req)
        .count()
        .saturating_sub(1) as u32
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
    pub currencies: CurrencyWallet,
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
        currencies: CurrencyWallet,
        dress_id: u32,
        attr_dress_id: u32,
        server_open_time: String,
        now_ts: u64,
    ) -> Self {
        let protagonist_hid = 10_000_001u64;
        let heroes = BTreeMap::from([(
            protagonist_hid,
            HeroInstance::new(protagonist_hid, utid, level),
        )]);
        Self {
            uid,
            pid,
            server_id,
            group_id,
            uname,
            utid,
            protagonist_hid,
            level,
            exp,
            vip,
            vip_exp: vip_exp.max(vip_exp_for_level(vip)),
            fc: 0,
            fight_force_max: 0,
            is_recharge,
            gold_recharge_accum_all,
            currencies,
            execution_time: now_ts,
            buy_execution_accum: 0,
            buy_execution_time: now_ts,
            energy_time: now_ts,
            buy_copper_accum: 0,
            buy_copper_time: now_ts,
            dress_id,
            attr_dress_id,
            dress_info: BTreeMap::from([(dress_id, 1)]),
            dress_expire: BTreeMap::new(),
            dress_hero_info: Vec::new(),
            avatar_id: 0,
            va_avatar: Vec::new(),
            destiny: -1,
            destiny_star: 0,
            camp: 0,
            country: 1,
            post: 0,
            guild_id: 0,
            cross_guild_id: 0,
            town_id: 1,
            hero_bag_buy_times: 0,
            uname_change_num: 0,
            transfer_sex_count: 0,
            transfer_sex_buy_time: 0,
            create_time: now_ts,
            login_time: now_ts,
            last_login_time: now_ts,
            online_accum_time: 0,
            ban_chat_time: 0,
            server_open_time,
            va_config: BTreeMap::from([(
                LAST_DAILY_RESET_DAY_KEY.to_owned(),
                JsonValue::from(utc7_day_index(now_ts)),
            )]),
            copy_progress: BTreeMap::new(),
            raffle_state: BTreeMap::new(),
            va_recharge: BTreeMap::new(),
            event_state: BTreeMap::new(),
            act_star_claimed: Vec::new(),
            act_star_sign_claimed: Vec::new(),
            heroes,
            formation: FormationState::with_protagonist(protagonist_hid),
            inventory: InventoryState::new(),
            next_hid: protagonist_hid + 1,
            next_item_id: 1_000_001,
            revision: 1,
            tm_profile: None,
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
            return Err(PlayerError::InvalidParameter(
                "character uname must be 1..=15 Unicode characters".into(),
            ));
        }
        if starter.server_open_time.len() < 14 {
            return Err(PlayerError::InvalidParameter(
                "server_open_time must be at least 14 chars (YYYYMMDDHHMMSS)".into(),
            ));
        }

        let mut currencies = CurrencyWallet::new();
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
        let resolved_group = if trimmed_group.is_empty() {
            starter.default_group_id.clone()
        } else {
            trimmed_group.to_string()
        };
        let resolved_server_id = parse_server_id_from_group(&resolved_group, starter.server_id);
        let init_lv = starter.initial_level.max(1);
        let init_exp =
            gserver_data::exp_curve_by_id(1).map_or(0, |c| c.total_exp_for_level(init_lv));

        let mut profile = Self::base_shell(
            uid,
            pid.into(),
            resolved_server_id,
            resolved_group,
            trimmed.to_string(),
            utid,
            init_lv,
            init_exp,
            starter.initial_vip,
            starter.initial_vip_exp,
            u8::from(starter.initial_vip > 0),
            starter.initial_vip_exp,
            currencies,
            fashion_id,
            fashion_id,
            starter.server_open_time.clone(),
            now_ts,
        );

        for seed in &starter.companion_heroes {
            let hid = profile.summon_hero(seed.htid, seed.level)?;
            if seed.evolve_level > 0 {
                if let Some(h) = profile.heroes.get_mut(&hid) {
                    h.evolve_level = seed.evolve_level;
                }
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
        let mut currencies = CurrencyWallet::new();
        currencies.insert(CurrencyType::Gold, main.currency(CurrencyType::Gold));
        currencies.insert(CurrencyType::Copper, 50_000);
        currencies.insert(CurrencyType::Execution, 150);
        currencies.insert(CurrencyType::Energy, 30);

        let mut profile = Self::base_shell(
            main.uid,
            main.pid.clone(),
            main.server_id,
            main.group_id.clone(),
            main.uname.clone(),
            main.utid,
            1,
            0,
            main.vip,
            main.vip_exp,
            main.is_recharge,
            main.gold_recharge_accum_all,
            currencies,
            main.dress_id.max(1),
            main.attr_dress_id.max(1),
            main.server_open_time.clone(),
            now_ts,
        );
        profile.avatar_id = main.avatar_id;
        profile.va_avatar = main.va_avatar.clone();
        profile.country = main.country;
        profile
            .va_config
            .insert("_is_tm_profile".into(), JsonValue::Bool(true));

        if starter_htid > 0 {
            let starter_hid = profile.summon_hero(starter_htid, 1)?;
            let _ = profile.set_squad_slot(2, starter_hid);
        }
        profile.recalculate_fight_force();
        profile.revision = 1;
        Ok(profile)
    }

    #[inline]
    pub const fn currency(&self, currency: CurrencyType) -> u64 {
        let v = self.currencies.get_val(currency);
        if v > MAX_LUA_SAFE_INT {
            MAX_LUA_SAFE_INT
        } else {
            v
        }
    }

    pub const fn max_hero_capacity(&self) -> u32 {
        200 + 10 * self.hero_bag_buy_times
    }

    pub fn is_tm_profile(&self) -> bool {
        self.uid >= 1_000_000_000
            || self
                .va_config
                .get("_is_tm_profile")
                .and_then(JsonValue::as_bool)
                == Some(true)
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
        let raw_rune = u32_of("rune_id", 0).max(u32_of("runeId", 0));
        if raw_rune > 0 {
            let rune_tid = if raw_rune < 1_000_000 {
                let base = match gserver_data::AuthenticGameDb::global()
                    .equips
                    .get(&item.item_template_id)
                    .map(|e| e.sub_type)
                {
                    Some(2) => 1_000_300,
                    Some(3) => 1_000_200,
                    Some(4) => 1_000_500,
                    _ => 1_000_100,
                };
                base + raw_rune.min(8)
            } else {
                raw_rune
            };
            gem_tids.push(rune_tid);
        }
        if let Some(gem_map) = item
            .va_item_text
            .get("godArm_va_gem")
            .and_then(JsonValue::as_object)
        {
            for v in gem_map.values() {
                if let Some(gtid) = v
                    .as_u64()
                    .and_then(|n| u32::try_from(n).ok())
                    .filter(|&n| n > 0)
                {
                    gem_tids.push(gtid);
                }
            }
        }
        let mut wash_attrs = Vec::new();
        for wkey in ["wash", "godArm_wash", "wash_attr"] {
            if let Some(wval) = item.va_item_text.get(wkey) {
                if let Some(wmap) = wval.as_object() {
                    if let Some(wid) = wmap
                        .get("currWashId")
                        .and_then(JsonValue::as_u64)
                        .filter(|&v| v > 0)
                    {
                        if let Some((_, aid, val)) =
                            gserver_data::equip_progression::arm_wash_entry(wid as u32)
                        {
                            if aid > 0 && val > 0 {
                                wash_attrs.push((aid, i64::from(val)));
                            }
                        }
                    }
                    if let Some(nested) = wmap.get("attr").and_then(JsonValue::as_object) {
                        for (ak, av) in nested {
                            if let (Ok(affix), Some(val)) = (ak.parse::<u16>(), av.as_i64()) {
                                wash_attrs.push((affix, val));
                            }
                        }
                    }
                    for (ak, av) in wmap {
                        if let (Ok(affix), Some(val)) = (ak.parse::<u16>(), av.as_i64()) {
                            wash_attrs.push((affix, val));
                        }
                    }
                } else if wkey == "godArm_wash" {
                    if let Some(arr) = wval.as_array() {
                        let hp = arr.first().and_then(JsonValue::as_i64).unwrap_or(0);
                        let atk = arr.get(1).and_then(JsonValue::as_i64).unwrap_or(0);
                        let def = arr.get(2).and_then(JsonValue::as_i64).unwrap_or(0);
                        if hp != 0 {
                            wash_attrs.push((1, hp));
                        }
                        if atk != 0 {
                            wash_attrs.push((9, atk));
                        }
                        if def != 0 {
                            wash_attrs.push((4, def));
                            wash_attrs.push((5, def));
                        }
                    }
                }
            }
        }
        let rune_lv = u32_of("rune_id", 0).max(u32_of("runeId", 0));
        if rune_lv > 0 && rune_lv <= 9 {
            let r = i64::from(rune_lv);
            wash_attrs.push((1, r * 20_000));
            wash_attrs.push((9, r * 2_000));
            wash_attrs.push((4, r * 2_000));
            wash_attrs.push((5, r * 2_000));
        }
        let tier_steps = u32_of("red_rank", 0) * 5
            + u32_of("red_level", 0)
            + u32_of("gold_rank", 0) * 8
            + u32_of("gold_level", 0)
            + u32_of("dark_gold_rank", 0) * 10
            + u32_of("dark_gold_level", 0)
            + u32_of("purple_gold_rank", 0) * 12
            + u32_of("purple_gold_level", 0)
            + u32_of("color_gold_rank", 0) * 15
            + u32_of("color_gold_level", 0)
            + u32_of("nirvana_gold_rank", 0) * 18
            + u32_of("nirvana_gold_level", 0)
            + u32_of("gild_gold_rank", 0) * 20
            + u32_of("gild_gold_level", 0)
            + u32_of("iron_gold_rank", 0) * 24
            + u32_of("iron_gold_level", 0)
            + u32_of("evolve_level", 0) * 10
            + u32_of("godArm_red_rank", 0) * 8
            + u32_of("godArm_gold_rank", 0) * 12;
        if tier_steps > 0 {
            let ts = i64::from(tier_steps);
            wash_attrs.push((1, ts * 4_000));
            wash_attrs.push((9, ts * 400));
            wash_attrs.push((4, ts * 200));
            wash_attrs.push((5, ts * 200));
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

    fn hero_to_calc_input(
        &self,
        hero: &HeroInstance,
        slot_opt: Option<u8>,
    ) -> gserver_data::HeroCalcInput {
        let is_protag = hero.is_protagonist() || hero.hid == self.protagonist_hid;
        let (country, sex) = gserver_data::hero_by_htid(hero.htid)
            .map(|h| (h.kingdom as u8, h.sex))
            .or_else(|| gserver_data::authentic_hero(hero.htid).map(|h| (h.country, 1)))
            .unwrap_or((
                self.country.max(1),
                if self.utid.is_multiple_of(2) { 2 } else { 1 },
            ));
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
            for sub_outer in [
                &self.formation.yan_wu,
                &self.formation.brochure,
                &self.formation.soul_skill,
            ] {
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
        let mut slots: [Option<gserver_data::HeroCalcInput>; 6] =
            [None, None, None, None, None, None];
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
                    let blv = self
                        .formation
                        .buddy_level_info
                        .get(&bslot)
                        .copied()
                        .unwrap_or(1);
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
        let fashions: Vec<(u32, u32)> = self
            .dress_info
            .iter()
            .map(|(&fid, &lv)| (fid, lv))
            .collect();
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

    pub(crate) fn compute_undeployed_hero_combat_stats(
        &self,
        hero: &HeroInstance,
    ) -> gserver_data::HeroCombatStats {
        let h_in = self.hero_to_calc_input(hero, None);
        gserver_data::AuthenticGameDb::global().compute_single_hero(&h_in, self.is_tm_profile())
    }

    pub fn compute_single_hero_combat_stats(
        &self,
        hero: &HeroInstance,
    ) -> gserver_data::HeroCombatStats {
        let slot_opt = self.formation.squad_slot_of(hero.hid);
        if let Some(slot) = slot_opt {
            let squad_out = self.compute_squad_combat_stats();
            if let Some(st) = &squad_out.slot_stats[(slot - 1) as usize] {
                return st.clone();
            }
        }
        self.compute_undeployed_hero_combat_stats(hero)
    }

    pub fn recalculate_fight_force(&mut self) {
        self.inventory.sync_indices_if_needed();
        let input = self.build_squad_calc_input();
        let db = gserver_data::AuthenticGameDb::global();
        let out = db.compute_squad(&input);
        db.cache_player_squad_input(self.uid, input.is_tm, input);
        self.fc = out.total_fight_force;
        self.fight_force_max = self.fight_force_max.max(self.fc);
    }

    pub fn record_recharge_nb(&mut self, nb_equiv: u64, now_ts: u64) {
        if nb_equiv == 0 {
            return;
        }
        self.gold_recharge_accum_all = self.gold_recharge_accum_all.saturating_add(nb_equiv);
        self.vip_exp = self
            .vip_exp
            .max(vip_exp_for_level(self.vip))
            .saturating_add(nb_equiv);
        self.vip = self.vip.max(vip_level_from_exp(self.vip_exp));
        self.is_recharge = 1;

        let day_bucket = utc7_day_index(now_ts);
        let mut sign_map = self
            .event_state
            .get("sign")
            .and_then(JsonValue::as_object)
            .cloned()
            .unwrap_or_default();
        let same_day = sign_map
            .get("recharge_day_bucket")
            .and_then(JsonValue::as_u64)
            == Some(day_bucket);
        let today_nb = (if same_day {
            sign_map
                .get("today_recharge_nb")
                .and_then(JsonValue::as_u64)
                .unwrap_or(0)
        } else {
            0
        })
        .saturating_add(nb_equiv);
        let mut va_rs = if same_day {
            sign_map
                .get("va_recharge_sign")
                .and_then(JsonValue::as_object)
                .cloned()
                .unwrap_or_default()
        } else {
            BTreeMap::new()
        };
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
        self.event_state
            .insert("sign".into(), JsonValue::Object(sign_map));

        let rmb_equiv = (nb_equiv / 10).max(1);
        let prev_act_rech = self
            .event_state
            .get("act_recharge_rmb")
            .and_then(JsonValue::as_u64)
            .unwrap_or(0);
        self.event_state.insert(
            "act_recharge_rmb".into(),
            JsonValue::from(prev_act_rech.saturating_add(rmb_equiv)),
        );

        let mut single_map = self
            .event_state
            .get("act_single_recharge")
            .and_then(JsonValue::as_object)
            .cloned()
            .unwrap_or_default();
        for req_rmb in [6u64, 30, 98, 198, 328, 648] {
            if rmb_equiv >= req_rmb {
                let k = req_rmb.to_string();
                let mut entry = single_map
                    .get(&k)
                    .and_then(JsonValue::as_object)
                    .cloned()
                    .unwrap_or_default();
                let cur_max = entry
                    .get("max_num")
                    .and_then(JsonValue::as_u64)
                    .unwrap_or(0);
                let cur_now = entry
                    .get("now_num")
                    .and_then(JsonValue::as_u64)
                    .unwrap_or(0);
                entry.insert("max_num".into(), JsonValue::from((cur_max + 1).min(5)));
                entry.insert("now_num".into(), JsonValue::from(cur_now));
                single_map.insert(k, JsonValue::Object(entry));
            }
        }
        self.event_state
            .insert("act_single_recharge".into(), JsonValue::Object(single_map));
        self.bump_revision();
    }
}
