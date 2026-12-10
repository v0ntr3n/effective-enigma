use std::collections::BTreeMap;

use gserver_protocol::{Amf3Object, RpcRequest, S2cEnvelope, Value};

use crate::net_const;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum BootstrapPhase {
    StageAAuthAndRole,
    StageBLoginInitAndFestival,
    StageCGuideAndCopyInit,
    StageDMainSceneToMainTown100,
    StageEPostMainTownBackground,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct BootstrapRpcSpec {
    pub step_order: u16,
    pub phase: BootstrapPhase,
    pub net_const_name: &'static str,
    pub method: &'static str,
    pub unconditional_on_login: bool,
    pub lua_caller: &'static str,
    pub request_args_schema: &'static str,
    pub response_ret_schema: &'static str,
}

const fn spec(
    step_order: u16,
    phase: BootstrapPhase,
    net_const_name: &'static str,
    method: &'static str,
    unconditional_on_login: bool,
    lua_caller: &'static str,
    request_args_schema: &'static str,
    response_ret_schema: &'static str,
) -> BootstrapRpcSpec {
    BootstrapRpcSpec {
        step_order,
        phase,
        net_const_name,
        method,
        unconditional_on_login,
        lua_caller,
        request_args_schema,
        response_ret_schema,
    }
}

use BootstrapPhase::{
    StageAAuthAndRole as SA, StageBLoginInitAndFestival as SB, StageCGuideAndCopyInit as SC,
    StageDMainSceneToMainTown100 as SD, StageEPostMainTownBackground as SE,
};

pub const BOOTSTRAP_SEQUENCE: &[BootstrapRpcSpec] = &[
    spec(
        1,
        SA,
        "CS_USER_LOGIN",
        net_const::CS_USER_LOGIN,
        true,
        "LoginProxy:loginGame -> onUserLogin",
        "[loginHashTable, uuid, scrVersion]",
        "\"ok\"",
    ),
    spec(
        2,
        SA,
        "CS_GET_USER_BEFRO_LOGIN",
        net_const::CS_GET_USER_BEFRO_LOGIN,
        true,
        "LoginProxy:getUserBeforLogin -> onGetUserBeforLogin",
        "[]",
        "Map { uid?, uname?, utid?, level? }",
    ),
    spec(
        3,
        SA,
        "CS_USER_GET_RANDOM_NAME",
        net_const::CS_USER_GET_RANDOM_NAME,
        false,
        "CreateUserScene -> CreateUserProxy:getRandomName",
        "[count, gender]",
        "Array [{ name }]",
    ),
    spec(
        4,
        SA,
        "<inline>",
        "user.stat",
        false,
        "Stat:sendStat",
        "[statPointId]",
        "\"ok\"",
    ),
    spec(
        5,
        SA,
        "CS_USER_CREATEUSER",
        net_const::CS_USER_CREATEUSER,
        false,
        "CreateUserProxy:createUser",
        "[utid, uname]",
        "\"ok\"",
    ),
    spec(
        6,
        SA,
        "CS_USER_USERLOGIN",
        net_const::CS_USER_USERLOGIN,
        true,
        "LoginProxy:loginUid -> onLoginUid",
        "[uid]",
        "\"ok\"",
    ),
    spec(
        7,
        SB,
        "CS_GET_USER",
        net_const::CS_GET_USER,
        true,
        "LoginInitDataProxy -> UserData:parseData",
        "[]",
        "Map UserData",
    ),
    spec(
        8,
        SB,
        "CS_OPENSWITCH_GETSWITCH",
        net_const::CS_OPENSWITCH_GETSWITCH,
        true,
        "LoginInitDataProxy -> OpenSwitchData:parseData",
        "[]",
        "Array [open_node_id]",
    ),
    spec(
        9,
        SB,
        "CS_USER_GET_VA_CONFIG",
        net_const::CS_USER_GET_VA_CONFIG,
        true,
        "LoginInitDataProxy -> ConfigData:parseData",
        "[]",
        "Map { guide_id, guide_once_ids, is_first_fighten, opened_copy_chapters }",
    ),
    spec(
        10,
        SB,
        "CS_FORMATION_GET",
        net_const::CS_FORMATION_GET,
        true,
        "LoginInitDataProxy -> FormationData:parseData",
        "[]",
        "Map { formation }",
    ),
    spec(
        11,
        SB,
        "CS_ALL_ACTIVITY_GETACTIVITYINFO",
        net_const::CS_ALL_ACTIVITY_GETACTIVITYINFO,
        true,
        "FestivalManager:initDb / ActivityData:parseData",
        "[]",
        "Map {}",
    ),
    spec(
        12,
        SC,
        "CS_GET_BAG_DATA",
        net_const::CS_GET_BAG_DATA,
        true,
        "CopyProxy:essentialData -> BagData:parseData",
        "[{}]",
        "Map BagData",
    ),
    spec(
        13,
        SC,
        "CS_FORMATION_GET_POSITION_INFO",
        net_const::CS_FORMATION_GET_POSITION_INFO,
        true,
        "CopyProxy:essentialData -> HeroFormationData:parseData",
        "[]",
        "Map HeroFormationData",
    ),
    spec(
        14,
        SC,
        "<inline>",
        "halidom.getInfo",
        true,
        "CopyProxy:essentialData -> HalidomData:parseData",
        "[]",
        "Map {}",
    ),
    spec(
        15,
        SC,
        "CS_COPY_LIST",
        net_const::CS_COPY_LIST,
        true,
        "CopyProxy:essentialData -> CopyData:parseData",
        "[1]",
        "Map { fresherRewardIndex, copyData }",
    ),
    spec(
        16,
        SC,
        "CS_COPY_CHAPTERINFO",
        net_const::CS_COPY_CHAPTERINFO,
        true,
        "GuideManager:_dataAviable -> CopyInfoDataController:requestData",
        "[1001]",
        "Map { va_copy }",
    ),
    spec(
        17,
        SD,
        "CS_SMALLGAME_GETINFO",
        net_const::CS_SMALLGAME_GETINFO,
        true,
        "MainProxy:essentialData -> EnterViewData:parseData",
        "[]",
        "Map { adopt_list }",
    ),
    spec(
        18,
        SD,
        "CS_REWARD_GETREWARDLIST",
        net_const::CS_REWARD_GETREWARDLIST,
        true,
        "MainProxy:essentialData -> RewardData:parseData",
        "[0, 100]",
        "Array []",
    ),
    spec(
        19,
        SD,
        "CS_CHAT_WORLD_GET",
        net_const::CS_CHAT_WORLD_GET,
        true,
        "EnChatProxy:initData",
        "[]",
        "Array []",
    ),
    spec(
        20,
        SD,
        "CS_CHAT_GUILD_GET",
        net_const::CS_CHAT_GUILD_GET,
        true,
        "EnChatProxy:initData",
        "[]",
        "Array []",
    ),
    spec(
        21,
        SD,
        "CS_ACTIVITY_OPEN_CARNIVAL_GET_OPEN_ACHIEVE",
        net_const::CS_ACTIVITY_OPEN_CARNIVAL_GET_OPEN_ACHIEVE,
        false,
        "ActSevenDayProxy:checkDataAvialable",
        "[]",
        "Map {}",
    ),
    spec(
        22,
        SD,
        "<inline>",
        "barrage.get",
        true,
        "BarrageProxy:getState",
        "[]",
        "Map { is_open, send_time }",
    ),
    spec(
        23,
        SD,
        "<inline>",
        "barrage.enterRoom",
        true,
        "MainTownBarrageProxy:enterRoom",
        "[roomId]",
        "true",
    ),
    spec(
        24,
        SD,
        "<inline>",
        "barrage.getBarrageRecord",
        true,
        "BarrageProxy:getBarrageRecord",
        "[roomId]",
        "Array []",
    ),
    spec(
        25,
        SE,
        "CS_LORDWAR_GET_TOP",
        net_const::CS_LORDWAR_GET_TOP,
        true,
        "worldSoloData:sendGetTopUser",
        "[]",
        "Map {}",
    ),
    spec(
        26,
        SE,
        "CS_CROSSCLANBATTLE_GET_TOP",
        net_const::CS_CROSSCLANBATTLE_GET_TOP,
        true,
        "legionCrossData:sendGetTopUser",
        "[]",
        "Map {}",
    ),
    spec(
        27,
        SE,
        "CS_CROSSCLANBATTLE_ROUNDINFO",
        net_const::CS_CROSSCLANBATTLE_ROUNDINFO,
        true,
        "legionCrossData:sendGetPromotionInfo",
        "[]",
        "Map {}",
    ),
    spec(
        28,
        SE,
        "CS_MILLIONQUIZ_GETINFO",
        net_const::CS_MILLIONQUIZ_GETINFO,
        true,
        "millionQuizData",
        "[]",
        "Map {}",
    ),
];

pub const BAG_SUBBAG_KEYS: &[&str] = &[
    "item",
    "arm",
    "treasure",
    "fragment",
    "soul",
    "awake",
    "awake_fragment",
    "treasure_fragment",
    "spirit",
    "pet",
    "pet_fragment",
    "god_arm",
    "god_arm_fragment",
    "god_animal",
    "god_animal_fragment",
    "top_animal",
    "top_animal_fragment",
    "hero_legend",
    "hero_legend_fragment",
    "brochure",
    "brochure_fragment",
    "halidom_fragment",
    "bingfu_fragment",
    "gem",
    "soul_skill",
    "statue_fragment",
    "bingshu_fragment",
    "jobskill_fragment",
    "yanwu",
    "yanwu_fragment",
    "yanwu_soul",
    "counsellor",
    "counsellor_fragment",
    "counsellor_equip",
    "counsellor_equip_fragment",
    "soul_stone",
    "soul_stone_fragment",
    "soul_jade",
    "soul_jade_fragment",
    "ploy_fragment",
    "great_seal_fragment",
];

pub const BAG_GRID_START_DEFAULTS: &[(&str, i64)] = &[
    ("treasure", 10_001),
    ("arm", 20_001),
    ("item", 30_001),
    ("fragment", 40_001),
    ("soul", 50_001),
    ("awake", 60_001),
    ("awake_fragment", 70_001),
    ("treasure_fragment", 80_001),
    ("spirit", 90_001),
    ("pet", 100_001),
    ("pet_fragment", 200_001),
    ("god_arm", 210_001),
    ("god_arm_fragment", 220_001),
    ("halidom_fragment", 230_001),
    ("gem", 240_001),
    ("god_animal", 310_001),
    ("god_animal_fragment", 320_001),
    ("hero_legend", 410_001),
    ("hero_legend_fragment", 420_001),
    ("brochure", 510_001),
    ("brochure_fragment", 520_001),
    ("bingfu_fragment", 530_001),
    ("soul_skill", 540_001),
    ("yanwu", 580_001),
    ("yanwu_fragment", 590_001),
    ("yanwu_soul", 600_001),
    ("counsellor_equip", 630_001),
    ("top_animal", 710_001),
    ("top_animal_fragment", 720_001),
];

pub const BAG_GRID_MAX_DEFAULTS: &[(&str, i64)] = &[
    ("item", 10_000),
    ("arm", 200),
    ("treasure", 200),
    ("fragment", 10_000),
    ("soul", 10_000),
    ("awake", 200),
    ("awake_fragment", 10_000),
    ("treasure_fragment", 10_000),
    ("spirit", 200),
    ("pet", 200),
    ("pet_fragment", 10_000),
    ("god_arm", 200),
    ("god_arm_fragment", 10_000),
    ("halidom_fragment", 10_000),
    ("gem", 1_000),
    ("god_animal", 200),
    ("god_animal_fragment", 10_000),
    ("hero_legend", 500),
    ("hero_legend_fragment", 10_000),
    ("brochure", 500),
    ("brochure_fragment", 10_000),
    ("bingfu_fragment", 10_000),
    ("soul_skill", 500),
    ("yanwu", 500),
    ("yanwu_fragment", 10_000),
    ("yanwu_soul", 500),
    ("counsellor_equip", 500),
    ("top_animal", 200),
    ("top_animal_fragment", 10_000),
];

pub const BAG_GRID_OPEN_TIMES_DEFAULTS: &[(&str, i64)] = &[
    ("arm", 0),
    ("treasure", 0),
    ("awake", 0),
    ("spirit", 0),
    ("pet", 0),
    ("god_arm", 0),
    ("god_animal", 0),
    ("yanwu", 0),
    ("yanwu_soul", 0),
    ("gem", 0),
    ("counsellor_equip", 0),
    ("top_animal", 0),
];

#[derive(Debug, Clone, PartialEq)]
pub struct UserProfile {
    pub uid: i64,
    pub pid: String,
    pub uname: String,
    pub utid: i64,
    pub level: i64,
    pub vip: i64,
    pub vip_exp: i64,
    pub exp: i64,
    pub copper: i64,
    pub gold: i64,
    pub gold_bind: i64,
    pub gold_recharge_accum_all: i64,
    pub is_recharge: i64,
    pub execution: i64,
    pub execution_time: i64,
    pub buy_execution_accum: i64,
    pub buy_execution_time: i64,
    pub energy: i64,
    pub energy_time: i64,
    pub server_open_time: String,
    pub server_id: i64,
    pub group_id: String,
    pub login_time: i64,
    pub last_login_time: i64,
    pub online_accum_time: i64,
    pub destiny: i64,
    pub destiny_star: i64,
    pub fc: i64,
    pub fight_force_max: i64,
    pub major_hid: i64,
}

impl Default for UserProfile {
    fn default() -> Self {
        let now = 1_795_496_852_i64;
        Self {
            uid: 100_001,
            pid: "636df6782106606d".into(),
            uname: "ChúaCôngVN".into(),
            utid: 1,
            level: 10,
            vip: 0,
            vip_exp: 0,
            exp: 0,
            copper: 100_000,
            gold: 500,
            gold_bind: 0,
            gold_recharge_accum_all: 0,
            is_recharge: 0,
            execution: 120,
            execution_time: now,
            buy_execution_accum: 0,
            buy_execution_time: now,
            energy: 30,
            energy_time: now,
            server_open_time: "20260101000000".into(),
            server_id: 1,
            group_id: "game1".into(),
            login_time: now,
            last_login_time: now,
            online_accum_time: 0,
            destiny: -1,
            destiny_star: 0,
            fc: 12_500,
            fight_force_max: 12_500,
            major_hid: 10_000_001,
        }
    }
}

impl UserProfile {
    pub fn to_before_login_amf3(&self) -> Value {
        Value::map([
            ("uid", Value::from(self.uid)),
            ("uname", Value::String(self.uname.clone())),
            ("utid", Value::from(self.utid)),
            ("level", Value::from(self.level)),
            ("vip", Value::from(self.vip)),
            ("dress_id", Value::Int(0)),
        ])
    }

    pub fn to_get_user_amf3(&self) -> Value {
        let mut obj = Amf3Object::anonymous_dynamic();
        for (k, v) in [
            ("uid", self.uid),
            ("utid", self.utid),
            ("level", self.level),
            ("vip", self.vip),
            ("vip_exp", self.vip_exp),
            ("exp", self.exp),
            ("copper", self.copper),
            ("gold", self.gold),
            ("gold_bind", self.gold_bind),
            ("gold_recharge_accum_all", self.gold_recharge_accum_all),
            ("is_recharge", self.is_recharge),
            ("execution", self.execution),
            ("execution_time", self.execution_time),
            ("buy_execution_accum", self.buy_execution_accum),
            ("buy_execution_time", self.buy_execution_time),
            ("energy", self.energy),
            ("energy_time", self.energy_time),
            ("server_id", self.server_id),
            ("login_time", self.login_time),
            ("last_login_time", self.last_login_time),
            ("online_accum_time", self.online_accum_time),
            ("destiny", self.destiny),
            ("destiny_star", self.destiny_star),
            ("fc", self.fc),
            ("fight_force_max", self.fight_force_max),
            ("dress_id", 0),
            ("attr_dress_id", 0),
            ("avatar_id", 0),
            ("guild_id", 0),
            ("prestige", 0),
            ("arena_coin", 0),
            ("godarm_coin", 0),
            ("tower_coin", 0),
            ("rebel_coin", 0),
            ("hero_soul", 0),
            ("pet_coin", 0),
            ("awakeArm_coin", 0),
            ("lordwar_coin", 0),
            ("world_team_coin", 0),
            ("world_person_score", 0),
            ("voucher_coin", 0),
            ("time_machine_voucher_coin", 0),
            ("iron_gold_coin", 0),
        ] {
            obj.insert(k, Value::from(v));
        }
        for (k, s) in [
            ("pid", &self.pid),
            ("uname", &self.uname),
            ("server_open_time", &self.server_open_time),
            ("group_id", &self.group_id),
        ] {
            obj.insert(k, Value::String(s.clone()));
        }
        for k in ["dress_info", "dress_expire", "dress_hero_info", "va_avatar"] {
            obj.insert(k, Value::empty_array());
        }
        for k in ["fiend_close", "cross_guild_close", "open_carnival2_close"] {
            obj.insert(k, Value::Bool(false));
        }
        Value::Object(obj)
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct VaConfig {
    pub guide_id: i64,
    pub guide_once_ids: Vec<i64>,
    pub is_first_fighten: bool,
    pub opened_copy_chapters: Vec<i64>,
}

impl Default for VaConfig {
    fn default() -> Self {
        Self {
            guide_id: 240,
            guide_once_ids: vec![10_001, 10_010, 10_101, 10_201, 10_301, 10_401, 10_501],
            is_first_fighten: true,
            opened_copy_chapters: vec![1001],
        }
    }
}

impl VaConfig {
    pub fn to_amf3(&self) -> Value {
        Value::map([
            ("guide_id", Value::from(self.guide_id)),
            (
                "guide_once_ids",
                Value::dense_array(
                    self.guide_once_ids
                        .iter()
                        .copied()
                        .map(Value::from)
                        .collect(),
                ),
            ),
            ("is_first_fighten", Value::Bool(self.is_first_fighten)),
            (
                "opened_copy_chapters",
                Value::dense_array(
                    self.opened_copy_chapters
                        .iter()
                        .copied()
                        .map(Value::from)
                        .collect(),
                ),
            ),
        ])
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct FormationSquad {
    pub slots: [i64; 6],
}

impl FormationSquad {
    pub fn with_major_hero(major_hid: i64) -> Self {
        Self {
            slots: [major_hid, 0, 0, 0, 0, 0],
        }
    }

    pub fn to_amf3(&self) -> Value {
        Value::map([(
            "formation",
            Value::dense_array(self.slots.into_iter().map(Value::from).collect()),
        )])
    }
}

#[derive(Debug, Clone, Default, PartialEq)]
pub struct BagSnapshot {
    pub items: BTreeMap<String, Value>,
}

impl BagSnapshot {
    pub fn to_amf3(&self) -> Value {
        let map_table =
            |pairs: &[(&str, i64)]| Value::map(pairs.iter().map(|&(k, v)| (k, Value::from(v))));
        let mut root = Amf3Object::anonymous_dynamic();
        root.insert("daily_use", Value::empty_array());
        root.insert("gridStart", map_table(BAG_GRID_START_DEFAULTS));
        root.insert("gridMaxNum", map_table(BAG_GRID_MAX_DEFAULTS));
        root.insert("gridOpenTimes", map_table(BAG_GRID_OPEN_TIMES_DEFAULTS));
        for &sub in BAG_SUBBAG_KEYS {
            let val = if sub == "item" && !self.items.is_empty() {
                Value::map(self.items.iter().map(|(k, v)| (k.clone(), v.clone())))
            } else {
                Value::empty_array()
            };
            root.insert(sub, val);
        }
        Value::Object(root)
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct HeroDto {
    pub hid: i64,
    pub htid: i64,
    pub level: i64,
    pub evolve_level: i64,
}

impl HeroDto {
    pub fn protagonist(hid: i64, utid: i64, level: i64) -> Self {
        Self {
            hid,
            htid: utid,
            level,
            evolve_level: 0,
        }
    }

    pub fn to_amf3(&self) -> Value {
        let mut obj = Amf3Object::anonymous_dynamic();
        for (k, v) in [
            ("hid", self.hid),
            ("htid", self.htid),
            ("level", self.level),
            ("exp", 0),
            ("evolve_level", self.evolve_level),
            ("dress_id", 0),
            ("upgrade_level", 0),
            ("is_lock", 0),
            ("awake_rank", 0),
            ("awake_level", 0),
            ("gold_rank", 0),
            ("gold_level", 0),
            ("gold_status", 0),
            ("dark_gold_rank", 0),
            ("dark_gold_level", 0),
            ("purple_gold_rank", 0),
            ("purple_gold_level", 0),
            ("color_gold_rank", 0),
            ("color_gold_level", 0),
            ("nirvana_gold_rank", 0),
            ("nirvana_gold_level", 0),
            ("gild_gold_rank", 0),
            ("gild_gold_level", 0),
            ("iron_gold_rank", 0),
            ("iron_gold_level", 0),
            ("hero_pill_rank", 0),
            ("hero_pill_level", 0),
            ("hero_star_pos", 0),
            ("hero_star_level", 1),
        ] {
            obj.insert(k, Value::from(v));
        }
        for k in [
            "va_fail_reward",
            "va_use_wash",
            "va_last_wash",
            "va_wash_count",
            "va_color_gold_gift",
            "va_nirvana_gold_gift",
            "va_gild_gold_gift",
            "va_iron_gold_gift",
            "va_inlay",
        ] {
            obj.insert(k, Value::empty_array());
        }
        Value::Object(obj)
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct HeroFormationSnapshot {
    pub position: [i64; 6],
    pub heroes: Vec<HeroDto>,
}

impl HeroFormationSnapshot {
    pub fn with_protagonist(major_hid: i64, utid: i64, level: i64) -> Self {
        Self {
            position: [major_hid, 0, 0, 0, 0, 0],
            heroes: vec![HeroDto::protagonist(major_hid, utid, level)],
        }
    }

    pub fn to_amf3(&self) -> Value {
        let all_heros = if self.heroes.is_empty() {
            Value::empty_array()
        } else {
            Value::map(self.heroes.iter().map(|h| (h.hid.to_string(), h.to_amf3())))
        };
        let six_by_n = |n: usize| {
            Value::dense_array(
                (0..6)
                    .map(|_| Value::dense_array((0..n).map(|_| Value::empty_array()).collect()))
                    .collect(),
            )
        };
        let mut root = Amf3Object::anonymous_dynamic();
        root.insert(
            "position",
            Value::dense_array(self.position.into_iter().map(Value::from).collect()),
        );
        root.insert("allHeros", all_heros);
        root.insert(
            "arming",
            Value::dense_array((0..6).map(|_| Value::empty_array()).collect()),
        );
        for (k, n) in [
            ("spirit", 6),
            ("yanWu", 4),
            ("brochure", 6),
            ("soulSkill", 6),
        ] {
            root.insert(k, six_by_n(n));
        }
        for k in [
            "partner",
            "buddy",
            "buddyLevelInfo",
            "godanimal",
            "topanimal",
            "protection",
            "jointSkill",
            "bingfu",
            "bingshu",
            "jobSkill",
            "arrCounsellor",
            "soulStone",
            "soulJade",
            "attrSkins",
        ] {
            root.insert(k, Value::empty_array());
        }
        root.insert("morePowerOpenCount", Value::Int(0));
        root.insert(
            "formationBook",
            Value::map([
                ("cur_use", Value::Int(0)),
                ("lv_info", Value::empty_array()),
                ("reset_num", Value::Int(0)),
            ]),
        );
        Value::Object(root)
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CopyListSnapshot {
    pub fresher_reward_index: i64,
    pub chapter_1001_stars: i64,
}

impl Default for CopyListSnapshot {
    fn default() -> Self {
        Self {
            fresher_reward_index: 0,
            chapter_1001_stars: 3,
        }
    }
}

impl CopyListSnapshot {
    pub fn to_amf3(&self) -> Value {
        Value::map([
            ("fresherRewardIndex", Value::from(self.fresher_reward_index)),
            (
                "copyData",
                Value::map([(
                    "1001",
                    Value::map([
                        ("star", Value::from(self.chapter_1001_stars)),
                        ("prize", Value::Int(0)),
                        ("pass_strongh", Value::Int(1)),
                        ("box_reward_num", Value::Int(0)),
                    ]),
                )]),
            ),
        ])
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CopyChapterSnapshot {
    pub chapter_id: i64,
    pub first_stage_normal_star: i64,
    pub first_stage_pass: i64,
}

impl Default for CopyChapterSnapshot {
    fn default() -> Self {
        Self {
            chapter_id: 1001,
            first_stage_normal_star: 3,
            first_stage_pass: 1,
        }
    }
}

impl CopyChapterSnapshot {
    pub fn to_amf3(&self) -> Value {
        let stage_key = format!("{}01", self.chapter_id);
        Value::map([(
            "va_copy",
            Value::map([(
                stage_key.as_str(),
                Value::map([
                    ("reset", Value::Int(0)),
                    ("normal_star", Value::from(self.first_stage_normal_star)),
                    ("star_status", Value::Int(0)),
                    ("pass", Value::from(self.first_stage_pass)),
                    ("box_reward", Value::Int(0)),
                ]),
            )]),
        )])
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct EnterViewSnapshot {
    pub adopted_gates: Vec<i64>,
}

impl Default for EnterViewSnapshot {
    fn default() -> Self {
        Self {
            adopted_gates: vec![1, 2],
        }
    }
}

impl EnterViewSnapshot {
    pub fn to_amf3(&self) -> Value {
        let adopt_list = if self.adopted_gates.is_empty() {
            Value::empty_array()
        } else {
            Value::map(
                self.adopted_gates
                    .iter()
                    .map(|g| (g.to_string(), Value::Int(1))),
            )
        };
        Value::map([("adopt_list", adopt_list)])
    }
}

#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub struct BarrageState {
    pub is_open: bool,
    pub send_time: i64,
}

impl BarrageState {
    pub fn to_amf3(&self) -> Value {
        Value::map([
            ("is_open", Value::Bool(self.is_open)),
            ("send_time", Value::from(self.send_time)),
        ])
    }
}

pub fn build_random_names_ret(count: usize, gender: i64) -> Value {
    let pool = if gender == 0 {
        &[
            "ĐiêuThuyền",
            "TiểuKiều",
            "ĐạiKiều",
            "TônThượngHương",
            "ChânCơ",
        ][..]
    } else {
        &["LongVương", "ChiếnThần", "TriệuVânVN", "QuanVũVN", "LữBốVN"][..]
    };
    let n = count.clamp(1, 20);
    Value::dense_array(
        (0..n)
            .map(|i| {
                Value::map([(
                    "name",
                    Value::String(format!("{}{}", pool[i % pool.len()], i + 1)),
                )])
            })
            .collect(),
    )
}

#[derive(Debug, Clone)]
pub struct BootstrapSession {
    pub has_created_role: bool,
    pub profile: UserProfile,
    pub open_switches: Vec<i64>,
    pub va_config: VaConfig,
    pub bag: BagSnapshot,
    pub copy_list: CopyListSnapshot,
    pub copy_chapter_1001: CopyChapterSnapshot,
    pub enter_view: EnterViewSnapshot,
    pub barrage_state: BarrageState,
    pub server_time: i64,
    pub session_token: String,
    pub main_town_ready_100_percent: bool,
    pub handled_methods: Vec<String>,
}

impl BootstrapSession {
    pub fn new_account(server_time: i64) -> Self {
        Self {
            has_created_role: false,
            profile: UserProfile {
                login_time: server_time,
                last_login_time: server_time,
                execution_time: server_time,
                buy_execution_time: server_time,
                energy_time: server_time,
                ..UserProfile::default()
            },
            open_switches: Vec::new(),
            va_config: VaConfig::default(),
            bag: BagSnapshot::default(),
            copy_list: CopyListSnapshot::default(),
            copy_chapter_1001: CopyChapterSnapshot::default(),
            enter_view: EnterViewSnapshot::default(),
            barrage_state: BarrageState::default(),
            server_time,
            session_token: "vnsg2_tok_0001".into(),
            main_town_ready_100_percent: false,
            handled_methods: Vec::new(),
        }
    }

    pub fn existing_role(profile: UserProfile, server_time: i64) -> Self {
        let mut s = Self::new_account(server_time);
        s.has_created_role = true;
        s.profile = profile;
        s
    }

    pub fn handle_request(&mut self, req: &RpcRequest) -> S2cEnvelope {
        self.handled_methods.push(req.method.clone());
        let ret = match req.method.as_str() {
            net_const::CS_USER_LOGIN
            | "user.stat"
            | "user.guideEvent"
            | net_const::CS_USER_USERLOGIN => Value::String("ok".into()),
            net_const::CS_GET_USER_BEFRO_LOGIN => {
                if self.has_created_role {
                    self.profile.to_before_login_amf3()
                } else {
                    Value::empty_array()
                }
            }
            net_const::CS_USER_GET_RANDOM_NAME => {
                let count = req.args.first().and_then(Value::as_i64).unwrap_or(20) as usize;
                let gender = req.args.get(1).and_then(Value::as_i64).unwrap_or(1);
                build_random_names_ret(count, gender)
            }
            net_const::CS_USER_CREATEUSER => {
                if let Some(utid) = req.args.first().and_then(Value::as_i64) {
                    self.profile.utid = utid;
                }
                if let Some(uname) = req.args.get(1).and_then(Value::as_str) {
                    self.profile.uname = uname.to_owned();
                }
                self.has_created_role = true;
                Value::String("ok".into())
            }
            net_const::CS_GET_USER => self.profile.to_get_user_amf3(),
            net_const::CS_OPENSWITCH_GETSWITCH => Value::dense_array(
                self.open_switches
                    .iter()
                    .copied()
                    .map(Value::from)
                    .collect(),
            ),
            net_const::CS_USER_GET_VA_CONFIG => self.va_config.to_amf3(),
            net_const::CS_FORMATION_GET => {
                FormationSquad::with_major_hero(self.profile.major_hid).to_amf3()
            }
            net_const::CS_GET_BAG_DATA => self.bag.to_amf3(),
            net_const::CS_FORMATION_GET_POSITION_INFO => HeroFormationSnapshot::with_protagonist(
                self.profile.major_hid,
                self.profile.utid,
                self.profile.level,
            )
            .to_amf3(),
            net_const::CS_COPY_LIST => self.copy_list.to_amf3(),
            net_const::CS_COPY_CHAPTERINFO => {
                let chap = req.args.first().and_then(Value::as_i64).unwrap_or(1001);
                if chap == 1001 {
                    self.copy_chapter_1001.to_amf3()
                } else {
                    CopyChapterSnapshot {
                        chapter_id: chap,
                        first_stage_normal_star: 0,
                        first_stage_pass: 0,
                    }
                    .to_amf3()
                }
            }
            net_const::CS_SMALLGAME_GETINFO => self.enter_view.to_amf3(),
            net_const::CS_REWARD_GETREWARDLIST
            | net_const::CS_CHAT_WORLD_GET
            | net_const::CS_CHAT_GUILD_GET
            | net_const::CS_CHAT_GUILD_CROSS_SERVER_GET
            | net_const::CS_CHAT_CHAT_CROSS_SERVER_GET
            | net_const::CS_CHAT_TIMEMACHINE_GET
            | "barrage.getBarrageRecord" => Value::empty_array(),
            net_const::CS_PLAYER_TITLE_GET_ALL => Value::map([
                ("titleArr", Value::empty_array()),
                ("equipTitle", Value::Int(0)),
                ("equipAttrTitle", Value::Int(0)),
            ]),
            net_const::CS_HERO_TITLE_GET_ALL => Value::map([
                ("equipTitle", Value::empty_array()),
                ("equipAttrTitle", Value::empty_array()),
                ("titleData", Value::empty_array()),
            ]),
            net_const::CS_LEGION_MEMBERINFO => Value::String("not_In_Guild".into()),
            "barrage.get" => self.barrage_state.to_amf3(),
            "barrage.enterRoom" => {
                self.main_town_ready_100_percent = true;
                Value::Bool(true)
            }
            _ => Value::empty_array(),
        };
        S2cEnvelope::ok_response(req.callback_name.clone(), ret)
            .with_time(self.server_time)
            .with_token(self.session_token.clone())
    }
}
