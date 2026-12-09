//! Unified stateful RPC router (`GameplayEngine`) wiring together Player, Town/ImperialCity,
//! Chat/GM, Mail/Reward Center, Shop/Tavern & Secondary Raffles, PvE Copy/Dungeons/WorldBoss/Rebel,
//! Arena (`arena.*` & `timeMachineArena.*`), and Sign/Online/DailyTask/Achievement/EatChicken modules.

use std::collections::BTreeMap;

use crate::battle_copy::{
    AchievementEngine, ArenaEngine, AwakeCopyEngine, BabelTowerEngine, CopyCampaignEngine,
    DailyCopyEngine, DailyTaskEngine, DevilCopyEngine, DiscoverEngine, DotaTowerEngine,
    EatChickenService, EliteCopyEngine, FindBackEngine, HeroBookEngine, SignAndOnlineService,
    SoaringCopyEngine, SuperMapEngine, SuperMapTaskEngine, TmProgressEngine, TmTreasureBoxEngine,
    WorldBossAndRebelEngine,
};
use crate::chat_gm::{build_chat_push_dto, ChatChannel, ChatErrorCode, ChatMsgType, ChatService};
use crate::cross_guild::CrossGuildEngine;
use crate::festival_conf::EventScheduleDb;
use crate::mail::{grant_rewards_to_player, MailAndRewardCenter, RewardEntry};
use crate::player::PlayerState;
use crate::protocol::{push, rpc, DtoValue, PushPacket, RpcRequest, RpcResponse};
use crate::shop_pub::{
    ActivityDiscountShopEngine, BabelTowerShopEngine, RafflePool, SecondaryRaffleHub, ShopEngine,
    TavernRaffleEngine, TimeMachineTraderEngine,
};
use crate::town::TownRoomManager;

#[derive(Debug, Clone)]
pub struct DispatchOutcome {
    pub response: RpcResponse,
    pub client_pushes: Vec<PushPacket>,
    pub peer_pushes: Vec<(u64, PushPacket)>,
}

#[derive(Debug, Clone)]
pub struct GameplayEngine {
    pub players: BTreeMap<u64, PlayerState>,
    pub tm_players: BTreeMap<u64, PlayerState>,
    pub town: TownRoomManager,
    pub chat: ChatService,
    pub mail_center: MailAndRewardCenter,
    pub raffle: TavernRaffleEngine,
    pub tm_raffle: TavernRaffleEngine,
    pub secondary_raffle: SecondaryRaffleHub,
    pub tm_secondary_raffle: SecondaryRaffleHub,
    pub shop: ShopEngine,
    pub trader_shop: TimeMachineTraderEngine,
    pub babel_shop: BabelTowerShopEngine,
    pub activity_shop: ActivityDiscountShopEngine,
    pub copy: CopyCampaignEngine,
    pub daily_copy: DailyCopyEngine,
    pub tm_daily_copy: DailyCopyEngine,
    pub babel_tower: BabelTowerEngine,
    pub dota_tower: DotaTowerEngine,
    pub tm_dota_tower: DotaTowerEngine,
    pub awake_copy: AwakeCopyEngine,
    pub world_boss_rebel: WorldBossAndRebelEngine,
    pub discover: DiscoverEngine,
    pub devil_copy: DevilCopyEngine,
    pub soaring_copy: SoaringCopyEngine,
    pub arena: ArenaEngine,
    pub sign_online: SignAndOnlineService,
    pub tm_sign_online: SignAndOnlineService,
    pub daily_task: DailyTaskEngine,
    pub tm_daily_task: DailyTaskEngine,
    pub achievements: AchievementEngine,
    pub tm_achievements: AchievementEngine,
    pub eat_chicken: EatChickenService,
    pub tm_eat_chicken: EatChickenService,
    pub find_back: FindBackEngine,
    pub tm_find_back: FindBackEngine,
    pub tm_progress: TmProgressEngine,
    pub tm_treasure_box: TmTreasureBoxEngine,
    pub hero_book: HeroBookEngine,
    pub super_map_tasks: SuperMapTaskEngine,
    pub super_map: SuperMapEngine,
    pub cross_guild: CrossGuildEngine,
    pub events_db: EventScheduleDb,
    pub bound_tcp_port: u16,
}

impl Default for GameplayEngine {
    fn default() -> Self { Self::new(0x564E_5347_325F_3351) }
}

pub fn rewrite_push_for_tm(pkt: &mut PushPacket) {
    if let Some(rest) = pkt.callback_name.strip_prefix("guildWar.") {
        pkt.callback_name = format!("tmGuildWar.{rest}");
        return;
    }
    if let Some(rest) = pkt.callback_name.strip_prefix("re.crossGuild.") {
        pkt.callback_name = if rest == "boxProgress" || rest == "CGWScoreEnough" {
            format!("tmRe.crossGuild.{rest}")
        } else {
            format!("re.tmCrossGuild.{rest}")
        };
        return;
    }
    for (pfx, target_pfx) in [("re.crossGuildWar.", "re.tmCrossGuildWar."), ("re.crossGuildCopy.", "re.tmCrossGuildCopy.")] {
        if let Some(rest) = pkt.callback_name.strip_prefix(pfx) {
            pkt.callback_name = format!("{target_pfx}{rest}");
            return;
        }
    }
    let mapped = match pkt.callback_name.as_str() {
        "user.updateUser" => Some("tmUser.updateUser"),
        "bag.update" => Some("tmBag.update"),
        "re.hero.new" => Some("re.tmHero.new"),
        "re.mail.newMail" => Some("tmRe.mail.newMail"),
        "re.reward.new" => Some("re.tmReward.new"),
        "shop.open" => Some("tmShop.open"),
        "sc.recruitment.addnum" => Some("tmSc.recruitment.addnum"),
        "re.arena.dataRefresh" => Some("tmRe.arena.dataRefresh"),
        "re.activity.newConf" => Some("tmRe.activity.newConf"),
        "re.monthCard.updateCardInfo" => Some("tmRe.monthCard.updateCardInfo"),
        "re.mainpop" => Some("tmRe.mainpop"),
        "re.ploy.pushUnlockSlot" => Some("re.tmPloy.pushUnlockSlot"),
        "re.heroTitle.getNewHeroTitle" => Some("re.tmHeroTitle.getNewHeroTitle"),
        "dailytask.updateTask" => Some("tmDailytask.updateTask"),
        "sc.achievements.getNewAchievement" => Some("sc.tmAchievements.getNewAchievement"),
        "sc.achievements.getNewAchievement_player_title" => Some("sc.tmAchievements.getNewAchievement_player_title"),
        _ => None,
    };
    if let Some(target) = mapped {
        pkt.callback_name = target.to_owned();
    }
}

fn normalize_gameplay_method(method: &str) -> (String, bool) {
    if let Some(rest) = method.strip_prefix("timeMachineCopy_daily.").or_else(|| method.strip_prefix("tmCopyDaily.")) {
        return (format!("copy_daily.{rest}"), true);
    }
    if method.starts_with("timeMachine")
        || matches!(method, "tmChat.sendCrossGuild" | "tmChat.getCrossGuildLastMsgs")
        || ["tmMail.", "tmReward.", "tmArena.", "traderShop.", "ployGift."].iter().any(|p| method.starts_with(p))
    {
        return (method.to_owned(), true);
    }
    if let Some(rest) = method.strip_prefix("tm") {
        let mut chars = rest.chars();
        if let Some(first) = chars.next().filter(char::is_ascii_uppercase) {
            let mut norm = String::with_capacity(rest.len());
            norm.push(first.to_ascii_lowercase());
            norm.push_str(chars.as_str());
            return (norm, true);
        }
    }
    (method.to_owned(), false)
}

fn dto_to_key_string(val: Option<&DtoValue>) -> String {
    match val {
        Some(DtoValue::Str(s)) => s.clone(),
        Some(DtoValue::Int(n)) => n.to_string(),
        Some(DtoValue::Float(f)) => (*f as i64).to_string(),
        _ => String::new(),
    }
}

fn dto_to_u32_vec(val: Option<&DtoValue>) -> Vec<u32> {
    match val {
        Some(DtoValue::Array(arr)) => arr.iter().filter_map(DtoValue::as_u32).collect(),
        Some(DtoValue::Map(m)) => m.values().filter_map(DtoValue::as_u32).collect(),
        _ => Vec::new(),
    }
}

fn parse_dto_opt_i64(val: Option<&DtoValue>, err_code: &'static str) -> Result<Option<i64>, &'static str> {
    let Some(v) = val else { return Ok(None) };
    if matches!(v, DtoValue::Null) {
        return Ok(None);
    }
    let parsed = match v {
        DtoValue::Int(n) => Some(*n),
        DtoValue::Float(d) if d.is_finite() && d.fract() == 0.0 && *d >= (i64::MIN as f64) && *d < (i64::MAX as f64) && (*d as i64 as f64) == *d => Some(*d as i64),
        DtoValue::Str(s) => s.trim().parse::<i64>().ok(),
        _ => None,
    };
    parsed.map(Some).ok_or(err_code)
}

pub(crate) fn parse_optional_positive_dto_u32(val: Option<&DtoValue>, err_code: &'static str) -> Result<Option<u32>, &'static str> {
    match parse_dto_opt_i64(val, err_code)? {
        None => Ok(None),
        Some(n) if n > 0 => u32::try_from(n).map(Some).map_err(|_| err_code),
        _ => Err(err_code),
    }
}

pub(crate) fn parse_optional_nonneg_dto_u32(val: Option<&DtoValue>, err_code: &'static str) -> Result<Option<u32>, &'static str> {
    match parse_dto_opt_i64(val, err_code)? {
        None => Ok(None),
        Some(n) if n >= 0 => u32::try_from(n).map(Some).map_err(|_| err_code),
        _ => Err(err_code),
    }
}

pub(crate) fn parse_optional_positive_dto_u64(val: Option<&DtoValue>, err_code: &'static str) -> Result<Option<u64>, &'static str> {
    match parse_dto_opt_i64(val, err_code)? {
        None => Ok(None),
        Some(n) if n > 0 => Ok(Some(n as u64)),
        _ => Err(err_code),
    }
}

pub(crate) fn parse_optional_nonneg_dto_u64(val: Option<&DtoValue>, err_code: &'static str) -> Result<Option<u64>, &'static str> {
    match parse_dto_opt_i64(val, err_code)? {
        None => Ok(None),
        Some(n) if n >= 0 => Ok(Some(n as u64)),
        _ => Err(err_code),
    }
}

fn parse_positive_id_arg_or_default(val: Option<&DtoValue>, default: u32) -> u32 {
    match val {
        None => default,
        Some(v) => parse_optional_positive_dto_u32(Some(v), "").ok().flatten().unwrap_or(0),
    }
}

fn parse_nonneg_u32_or_default(val: Option<&DtoValue>, default: u32) -> u32 {
    match val {
        None => default,
        Some(v) => match parse_dto_opt_i64(Some(v), "") {
            Ok(Some(n)) if n >= 0 => u32::try_from(n).unwrap_or(u32::MAX),
            _ => u32::MAX,
        },
    }
}

fn parse_pos_and_count(req: &RpcRequest, default_count: u32) -> Result<(u32, u32), &'static str> {
    let check_cnt = |v: Option<&DtoValue>| -> Result<u32, &'static str> {
        match parse_optional_positive_dto_u32(v, "invalid_raffle_num")? {
            Some(n) if n == 1 || n == 10 => Ok(n),
            Some(_) => Err("invalid_raffle_num"),
            None => Ok(default_count),
        }
    };
    if let Some(z) = req.arg_zero() {
        Ok((parse_optional_nonneg_dto_u32(Some(z), "invalid_raffle_pos")?.unwrap_or(0), check_cnt(req.arg_at_lua0(1))?))
    } else if req.args.len() == 1 && parse_optional_nonneg_dto_u32(req.args.first(), "invalid_raffle_pos")? == Some(10) {
        Ok((0, 10))
    } else {
        Ok((parse_optional_nonneg_dto_u32(req.args.first(), "invalid_raffle_pos")?.unwrap_or(0), check_cnt(req.args.get(1))?))
    }
}

fn clamp_i32_arg(val: Option<&DtoValue>) -> Option<i32> {
    val.and_then(DtoValue::as_i64).map(|v| v.clamp(i64::from(i32::MIN), i64::from(i32::MAX)) as i32)
}

fn build_player_other_formation_dto(other: &PlayerState) -> DtoValue {
    let empty_subslots = |count: u8| -> DtoValue {
        DtoValue::Map((1..=count).map(|sub| (sub.to_string(), DtoValue::Map(BTreeMap::new()))).collect())
    };
    let mut pos_map = BTreeMap::new();
    let mut all_heros = BTreeMap::new();
    for (slot_idx, &hid) in other.roster.formation.iter().enumerate() {
        if hid != 0 {
            if let Some(hero) = other.roster.heroes.get(&hid) {
                pos_map.insert((slot_idx + 1).to_string(), DtoValue::from(hid));
                let mut hdto = hero.to_hero_dto();
                if let DtoValue::Map(ref mut hm) = hdto {
                    let mut arr_skill = BTreeMap::new();
                    if hero.normal_skill_id > 0 {
                        arr_skill.insert(hero.normal_skill_id.to_string(), DtoValue::from(1u32));
                    }
                    if hero.rage_skill_id > 0 {
                        arr_skill.insert(hero.rage_skill_id.to_string(), DtoValue::from(1u32));
                    }
                    hm.insert("equip".to_owned(), DtoValue::Map(BTreeMap::new()));
                    hm.insert("spirit".to_owned(), empty_subslots(6));
                    hm.insert("yanWu".to_owned(), empty_subslots(4));
                    hm.insert("brochure".to_owned(), empty_subslots(6));
                    hm.insert("arrSkill".to_owned(), DtoValue::Map(arr_skill));
                    hm.insert(
                        "heroAttr".to_owned(),
                        DtoValue::map([
                            ("hpBase", DtoValue::from(hero.max_hp.max(1_000))),
                            ("meleeDefBase", DtoValue::from(hero.pdef.max(100))),
                            ("magicDefBase", DtoValue::from(hero.mdef.max(100))),
                            ("generalAtkBase", DtoValue::from(hero.atk.max(200))),
                        ]),
                    );
                }
                all_heros.insert(hid.to_string(), hdto);
            }
        }
    }
    let fc = other.fight_force();
    let utid = if (1..=2).contains(&other.utid) { other.utid } else { 1 };
    let user_info = BTreeMap::from([(
        other.uid.to_string(),
        DtoValue::map([
            ("uid", DtoValue::from(other.uid)),
            ("pid", DtoValue::from(other.pid.as_str())),
            ("uname", DtoValue::from(other.uname.as_str())),
            ("level", DtoValue::from(other.level.max(1))),
            ("utid", DtoValue::from(utid)),
            ("fc", DtoValue::from(fc)),
            ("fight_force", DtoValue::from(fc)),
            ("vip", DtoValue::from(other.vip)),
            ("dress_id", DtoValue::from(other.dress_id)),
            ("quality", DtoValue::from(5u32)),
            ("avatar_id", DtoValue::from(other.utid.max(1))),
            ("guild_id", DtoValue::from(other.guild_id)),
            ("guild_name", DtoValue::from("")),
        ]),
    )]);
    DtoValue::map([
        ("userInfo", DtoValue::Map(user_info)),
        ("position", DtoValue::Map(pos_map)),
        ("partner", DtoValue::Map(BTreeMap::new())),
        ("buddy", DtoValue::Map(BTreeMap::new())),
        ("godanimal", DtoValue::Map(BTreeMap::new())),
        ("topanimal", DtoValue::Map(BTreeMap::new())),
        ("soulStone", empty_subslots(6)),
        ("soulJade", empty_subslots(6)),
        ("bingfu", DtoValue::Map(BTreeMap::new())),
        ("bingshu", DtoValue::Map(BTreeMap::new())),
        ("jobSkill", DtoValue::Map(BTreeMap::new())),
        ("arrCounsellor", DtoValue::Map(BTreeMap::new())),
        ("morePowerOpenCount", DtoValue::from(0u32)),
        ("morale", DtoValue::from(0u32)),
        ("allHeros", DtoValue::Map(all_heros)),
    ])
}

impl GameplayEngine {
    pub fn new(rng_seed: u64) -> Self {
        Self {
            players: BTreeMap::new(),
            tm_players: BTreeMap::new(),
            town: TownRoomManager::new(),
            chat: ChatService::new(),
            mail_center: MailAndRewardCenter::new(),
            raffle: TavernRaffleEngine::new(rng_seed),
            tm_raffle: TavernRaffleEngine::new(rng_seed ^ 0x544D_5241_4646_4C45),
            secondary_raffle: SecondaryRaffleHub::new(rng_seed ^ 0xA5A5_5A5A_F0F0_0F0F),
            tm_secondary_raffle: SecondaryRaffleHub::new(rng_seed ^ 0x544D_5345_435F_5241),
            shop: ShopEngine::new(),
            trader_shop: TimeMachineTraderEngine::new(),
            babel_shop: BabelTowerShopEngine::new(),
            activity_shop: ActivityDiscountShopEngine::new(),
            copy: CopyCampaignEngine::new(),
            daily_copy: DailyCopyEngine::default(),
            tm_daily_copy: DailyCopyEngine::default(),
            babel_tower: BabelTowerEngine::default(),
            dota_tower: DotaTowerEngine::default(),
            tm_dota_tower: DotaTowerEngine::default(),
            awake_copy: AwakeCopyEngine::default(),
            world_boss_rebel: WorldBossAndRebelEngine::new(),
            discover: DiscoverEngine::default(),
            devil_copy: DevilCopyEngine::default(),
            soaring_copy: SoaringCopyEngine::default(),
            arena: ArenaEngine::new(),
            sign_online: SignAndOnlineService::default(),
            tm_sign_online: SignAndOnlineService::default(),
            daily_task: DailyTaskEngine::default(),
            tm_daily_task: DailyTaskEngine::default(),
            achievements: AchievementEngine::default(),
            tm_achievements: AchievementEngine::default(),
            eat_chicken: EatChickenService::default(),
            tm_eat_chicken: EatChickenService::default(),
            find_back: FindBackEngine::default(),
            tm_find_back: FindBackEngine::default(),
            tm_progress: TmProgressEngine::new(),
            tm_treasure_box: TmTreasureBoxEngine::new(),
            hero_book: HeroBookEngine::new(),
            super_map_tasks: SuperMapTaskEngine::new(),
            super_map: SuperMapEngine::new(),
            cross_guild: CrossGuildEngine::new(),
            events_db: EventScheduleDb::new(),
            bound_tcp_port: 9001,
        }
    }

    pub fn set_bound_tcp_port(&mut self, port: u16) {
        if port > 0 {
            self.bound_tcp_port = port;
        }
    }

    #[inline]
    pub fn players_map(&self, is_tm: bool) -> &BTreeMap<u64, PlayerState> {
        if is_tm { &self.tm_players } else { &self.players }
    }

    #[inline]
    pub fn players_map_mut(&mut self, is_tm: bool) -> &mut BTreeMap<u64, PlayerState> {
        if is_tm { &mut self.tm_players } else { &mut self.players }
    }

    pub fn register_player(&mut self, player: PlayerState) {
        if player.is_tm {
            self.tm_players.insert(player.uid, player);
        } else {
            self.players.insert(player.uid, player);
        }
    }

    pub fn reset_tm_subsystems_for_player(&mut self, uid: u64) {
        self.tm_raffle.clear_player_state(uid);
        self.tm_secondary_raffle.clear_player_state(uid);
        self.shop.clear_player_realm_state(uid, true);
        self.tm_sign_online.clear_player_state(uid);
        self.tm_daily_task.clear_player_state(uid);
        self.tm_achievements.clear_player_state(uid);
        self.tm_eat_chicken.clear_player_state(uid);
        self.tm_find_back.clear_player_state(uid);
    }

    pub fn dispatch(&mut self, uid: u64, req: &RpcRequest, now_ts: u64) -> DispatchOutcome {
        let (_, wire_is_tm) = normalize_gameplay_method(&req.method);
        let is_cross_server_wire = matches!(
            req.method.as_str(),
            "tmChat.sendCrossGuild"
                | "tmChat.getCrossGuildLastMsgs"
                | "tmTimeMachine.getInfo"
                | "timeMachine.getInfo"
        ) || req.method.starts_with("tmCrossGuild.")
            || req.method.starts_with("crossGuild.")
            || req.method.starts_with("tmCrossGuildTech.")
            || req.method.starts_with("crossGuildTech.");
        let auto_tm = wire_is_tm && !is_cross_server_wire && self.tm_players.contains_key(&uid);
        self.dispatch_in_realm(uid, auto_tm, req, now_ts)
    }

    pub fn dispatch_in_realm(
        &mut self,
        uid: u64,
        session_tm_realm: bool,
        req: &RpcRequest,
        now_ts: u64,
    ) -> DispatchOutcome {
        let use_tm_realm = session_tm_realm;
        if let Some(player) = self.players_map_mut(use_tm_realm).get_mut(&uid) {
            player.tick_stamina_recovery(now_ts);
        } else {
            return DispatchOutcome {
                response: RpcResponse::error(
                    req,
                    if use_tm_realm { "tm_user_not_created" } else { "user_not_found" },
                    now_ts,
                ),
                client_pushes: Vec::new(),
                peer_pushes: Vec::new(),
            };
        }

        let (norm_method, wire_is_tm) = normalize_gameplay_method(&req.method);
        let is_tm = use_tm_realm || wire_is_tm;
        let m = norm_method.as_str();
        let mut client_pushes = Vec::new();
        let mut peer_pushes = Vec::new();

        macro_rules! push_res {
            ($e:expr) => {
                ($e).map(|(ret, p)| {
                    client_pushes.extend(p);
                    ret
                })
            };
        }
        macro_rules! push_tup {
            ($e:expr) => {{
                let (ret, p) = $e;
                client_pushes.extend(p);
                Ok(ret)
            }};
        }

        let pos_u32 = |i: usize, def: u32, err: &'static str| parse_optional_positive_dto_u32(req.args.get(i), err).map(|o| o.unwrap_or(def));
        let nonneg_u32 = |i: usize, def: u32, err: &'static str| parse_optional_nonneg_dto_u32(req.args.get(i), err).map(|o| o.unwrap_or(def));
        let pos_u64 = |i: usize, def: u64, err: &'static str| parse_optional_positive_dto_u64(req.args.get(i), err).map(|o| o.unwrap_or(def));
        let nonneg_u64 = |i: usize, def: u64, err: &'static str| parse_optional_nonneg_dto_u64(req.args.get(i), err).map(|o| o.unwrap_or(def));
        let id_u32 = |i: usize, def: u32| parse_positive_id_arg_or_default(req.args.get(i), def);
        let tm_copy_pair = || -> (u32, u32) {
            if req.args.len() >= 2 {
                (id_u32(0, 1001), id_u32(1, 100_101))
            } else {
                let cid = id_u32(0, 100_101);
                (if cid == 0 { 0 } else { (cid / 100).max(1001) }, cid)
            }
        };

        let synthesized_named_args;
        let sec_args: &[DtoValue] = if req.args.is_empty() && !req.named_args.is_empty() {
            synthesized_named_args = vec![DtoValue::map(req.named_args.iter().cloned())];
            &synthesized_named_args[..]
        } else {
            &req.args[..]
        };

        let bound_tcp_port = self.bound_tcp_port;
        let Self {
            players,
            tm_players,
            town,
            chat,
            mail_center,
            raffle,
            tm_raffle,
            secondary_raffle,
            tm_secondary_raffle,
            shop,
            trader_shop,
            babel_shop,
            activity_shop,
            copy,
            daily_copy,
            tm_daily_copy,
            babel_tower,
            dota_tower,
            tm_dota_tower,
            awake_copy,
            world_boss_rebel,
            discover,
            devil_copy,
            soaring_copy,
            arena,
            sign_online,
            tm_sign_online,
            daily_task,
            tm_daily_task,
            achievements,
            tm_achievements,
            eat_chicken,
            tm_eat_chicken,
            find_back,
            tm_find_back,
            tm_progress,
            tm_treasure_box,
            hero_book,
            super_map_tasks,
            super_map,
            cross_guild,
            events_db,
            ..
        } = self;

        let active_players = if use_tm_realm { tm_players } else { players };
        let active_raffle = if use_tm_realm { tm_raffle } else { raffle };
        let active_sec_raffle = if use_tm_realm { tm_secondary_raffle } else { secondary_raffle };
        let active_sign_online = if use_tm_realm { tm_sign_online } else { sign_online };
        let active_daily_task = if use_tm_realm { tm_daily_task } else { daily_task };
        let active_achievements = if use_tm_realm { tm_achievements } else { achievements };
        let active_eat_chicken = if use_tm_realm { tm_eat_chicken } else { eat_chicken };
        let active_find_back = if use_tm_realm { tm_find_back } else { find_back };

        let sec_res = {
            let player = active_players.get_mut(&uid).unwrap();
            active_sec_raffle
                .dispatch_rpc(&req.method, sec_args, player, now_ts)
                .or_else(|| active_sec_raffle.dispatch_rpc(m, sec_args, player, now_ts))
        };

        let res: Result<DtoValue, &'static str> = if let Some(sr) = sec_res {
            push_res!(sr)
        } else {
            (|| -> Result<DtoValue, &'static str> {
                match m {
                    // --- User, Bag, Hero & Formation ---
                    rpc::USER_GET_USER => Ok(active_players[&uid].to_user_dto()),
                    rpc::BAG_INFO => Ok(active_players[&uid].bag.to_bag_info_dto()),
                    rpc::HERO_GET_ALL => Ok(active_players[&uid].roster.to_all_heroes_dto()),
                    rpc::FORMATION_GET_POSITION_INFO => Ok(active_players[&uid].roster.to_formation_position_info_dto()),

                    // --- Town, City, RoyalCity, ImperialCity & Castle ---
                    rpc::CITY_ENTER => {
                        let town_id = pos_u32(0, 1, "invalid_town_id")?;
                        town.enter_town(&active_players[&uid], town_id, clamp_i32_arg(req.args.get(1)), clamp_i32_arg(req.args.get(2)), now_ts).map(|(ret, b)| {
                            peer_pushes.extend(b);
                            ret
                        })
                    }
                    rpc::CITY_ENTER_SHADOW_INFO => Ok(town.enter_shadow_info(&active_players[&uid], pos_u32(0, 1, "invalid_town_id")?)),
                    rpc::ROYALCITY_ENTER | "royalcity.enter" => {
                        town.enter_town(&active_players[&uid], 999, clamp_i32_arg(req.args.first()), clamp_i32_arg(req.args.get(1)), now_ts).map(|(ret, b)| {
                            peer_pushes.extend(b);
                            ret
                        })
                    }
                    rpc::IMPERIALCITY_HOST | "imperialcity.getEnterInfo" | "crossGuildWar.getHostInfo" => {
                        Ok(TownRoomManager::imperial_city_host_dto("127.0.0.1", bound_tcp_port, &req.token))
                    }
                    rpc::IMPERIALCITY_LOGIN => Ok(TownRoomManager::imperial_city_login_dto(uid, &active_players[&uid].server_id)),
                    rpc::CITY_LEAVE | rpc::ROYALCITY_LEAVE | "royalcity.leave" => {
                        let (ret, b) = town.leave_town(uid, now_ts);
                        peer_pushes.extend(b);
                        Ok(ret)
                    }
                    rpc::CITY_GET_ENTER_LIST => Ok(town.get_enter_list(uid)),
                    rpc::TOWN_MOVE | rpc::ROYALCITY_MOVE | "royalcity.move" => {
                        let (raw_x, raw_y) = match req.args.get(1) {
                            Some(DtoValue::Array(arr)) if arr.len() >= 2 => (arr[0].as_i64().unwrap_or(100), arr[1].as_i64().unwrap_or(100)),
                            Some(DtoValue::Map(map)) => (
                                map.get("x").or_else(|| map.get("1")).and_then(DtoValue::as_i64).unwrap_or(100),
                                map.get("y").or_else(|| map.get("2")).and_then(DtoValue::as_i64).unwrap_or(100),
                            ),
                            _ => (req.args.first().and_then(DtoValue::as_i64).unwrap_or(100), req.args.get(1).and_then(DtoValue::as_i64).unwrap_or(100)),
                        };
                        let x = raw_x.clamp(i64::from(i32::MIN), i64::from(i32::MAX)) as i32;
                        let y = raw_y.clamp(i64::from(i32::MIN), i64::from(i32::MAX)) as i32;
                        town.move_player(uid, x, y, now_ts).map(|(ret, b)| {
                            peer_pushes.extend(b);
                            ret
                        })
                    }
                    rpc::CASTLE_GET_INFO | rpc::HALL_GET_INFO | rpc::MARKET_GET_INFO | rpc::WORKSHOP_GET_INFO | rpc::SMITHY_GET_INFO => {
                        Ok(TownRoomManager::castle_building_info_dto(m))
                    }

                    // --- Chat & In-Game GM Slash Commands ---
                    rpc::CHAT_SEND_WORLD
                    | rpc::CHAT_SEND_GUILD
                    | rpc::CHAT_SEND_CROSS_GUILD
                    | rpc::CHAT_SEND_CROSS_TEAM
                    | rpc::CHAT_SEND_COUNTRY
                    | rpc::TM_CHAT_SEND_CROSS_GUILD => {
                        let channel = match m {
                            rpc::CHAT_SEND_GUILD => ChatChannel::Guild,
                            rpc::CHAT_SEND_CROSS_GUILD => ChatChannel::CrossGuild,
                            rpc::CHAT_SEND_CROSS_TEAM => ChatChannel::CrossTeam,
                            rpc::CHAT_SEND_COUNTRY => ChatChannel::Country,
                            rpc::TM_CHAT_SEND_CROSS_GUILD => ChatChannel::TimeMachine,
                            _ if is_tm => ChatChannel::TimeMachine,
                            _ => ChatChannel::World,
                        };
                        let msg_type = req.args.first().and_then(DtoValue::as_i64).map_or(ChatMsgType::Normal, ChatMsgType::from_i64);
                        let text = req.args.get(1).and_then(DtoValue::as_str).or_else(|| req.args.first().and_then(DtoValue::as_str)).unwrap_or("");
                        let online_uids: Vec<u64> = active_players.keys().copied().collect();
                        let mut sender = active_players.remove(&uid).unwrap();
                        let trimmed = text.trim();
                        if sender.gm_enabled && (trimmed.eq_ignore_ascii_case("/event") || trimmed.to_ascii_lowercase().starts_with("/event ")) {
                            let summary = events_db.handle_gm_command(trimmed.get(6..).unwrap_or("").trim(), now_ts);
                            let gm_push = PushPacket::new(
                                push::CHAT_GET_MSG,
                                build_chat_push_dto(ChatChannel::Private, ChatMsgType::Normal, &summary, 0, "[GM]", 1, 99, 15, 6, 0, &sender.uname, sender.quality, now_ts),
                                now_ts,
                            );
                            let ret = ChatService::send_response_dto(ChatErrorCode::Succ, &summary, 0);
                            active_players.insert(uid, sender);
                            client_pushes.push(gm_push);
                            Ok(ret)
                        } else {
                            let (ret, sp, pp) = chat.send_channel_message(channel, msg_type, text, &mut sender, &online_uids, mail_center, town, now_ts);
                            active_players.insert(uid, sender);
                            client_pushes.extend(sp);
                            peer_pushes.extend(pp);
                            Ok(ret)
                        }
                    }
                    rpc::CHAT_SEND_PERSONAL => {
                        let target_name = req.args.first().and_then(DtoValue::as_str).unwrap_or("");
                        let msg_type = req.args.get(1).and_then(DtoValue::as_i64).map_or(ChatMsgType::Normal, ChatMsgType::from_i64);
                        let text = req.args.get(2).and_then(DtoValue::as_str).unwrap_or("");
                        if text.trim_start().starts_with('/') && active_players[&uid].gm_enabled {
                            let online_uids: Vec<u64> = active_players.keys().copied().collect();
                            let mut sender = active_players.remove(&uid).unwrap();
                            let (ret, sp, pp) = chat.send_channel_message(ChatChannel::Private, msg_type, text, &mut sender, &online_uids, mail_center, town, now_ts);
                            active_players.insert(uid, sender);
                            client_pushes.extend(sp);
                            peer_pushes.extend(pp);
                            Ok(ret)
                        } else {
                            let target_lookup = active_players.values().find(|p| p.uname == target_name).map(|p| (p.uid, p.uname.clone(), p.quality));
                            let target_ref = target_lookup.as_ref().map(|(tuid, tname, tq)| (tuid, tname.as_str(), *tq));
                            let (ret, sp, pp) = chat.send_personal_message(&active_players[&uid], target_ref, msg_type, text, now_ts);
                            client_pushes.extend(sp);
                            peer_pushes.extend(pp);
                            Ok(ret)
                        }
                    }
                    rpc::CHAT_GET_WORLD_LAST => Ok(chat.get_channel_last_msgs(ChatChannel::World)),
                    rpc::CHAT_GET_GUILD_LAST => Ok(chat.get_channel_last_msgs(ChatChannel::Guild)),
                    rpc::CHAT_GET_CROSS_GUILD_LAST => Ok(chat.get_channel_last_msgs(ChatChannel::CrossGuild)),
                    rpc::CHAT_GET_CROSS_TEAM_LAST => Ok(chat.get_channel_last_msgs(ChatChannel::CrossTeam)),
                    rpc::CHAT_GET_COUNTRY_LAST => Ok(chat.get_channel_last_msgs(ChatChannel::Country)),
                    rpc::TM_CHAT_GET_CROSS_GUILD_LAST => Ok(chat.get_channel_last_msgs(ChatChannel::TimeMachine)),
                    rpc::CHAT_GET_PERSONAL_LAST => Ok(chat.get_personal_last_msgs(uid)),
                    rpc::CHAT_GET_LAST_MAIN_POP => {
                        let offset = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0) as usize;
                        let limit = req.args.get(1).and_then(DtoValue::as_u64).unwrap_or(20) as usize;
                        let raffle_pop = active_raffle.get_last_main_pop(offset, limit);
                        Ok(if raffle_pop.as_array().is_some_and(|a| !a.is_empty()) { raffle_pop } else { chat.get_last_main_pop(offset, limit) })
                    }

                    // --- Mail & Reward Center ---
                    rpc::MAIL_GET_LIST | "mail.getMailList" => Ok(mail_center.get_mail_list(uid)),
                    "mail.getMailDetail" | "tmMail.getMailDetail" => {
                        let mid = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0);
                        let list = if m.starts_with("tm") { mail_center.get_tm_mail_list(uid) } else { mail_center.get_mail_list(uid) };
                        let found = list.get("list").and_then(DtoValue::as_array).and_then(|arr| {
                            arr.iter().find(|it| it.get("mid").and_then(DtoValue::as_u64) == Some(mid)).cloned()
                        }).unwrap_or_else(|| DtoValue::map([("mid", DtoValue::from(mid)), ("content", DtoValue::from(""))]));
                        Ok(found)
                    }
                    "tmMail.getMailBoxList" | "tmMail.getMailList" => Ok(mail_center.get_tm_mail_list(uid)),
                    rpc::MAIL_READ_ALL => Ok(mail_center.read_all_mail(uid)),
                    "tmMail.readAllMail" => Ok(mail_center.read_all_tm_mail(uid)),
                    rpc::MAIL_SEND | "tmMail.sendMail" => {
                        let target_uid = req.args.first().and_then(DtoValue::as_u64).unwrap_or(uid);
                        let subject = req.args.get(1).and_then(DtoValue::as_str).unwrap_or("Mail");
                        let content = req.args.get(2).and_then(DtoValue::as_str).unwrap_or("");
                        let (ret, pkt) = if m == "tmMail.sendMail" {
                            mail_center.send_tm_player_mail(&active_players[&uid], target_uid, subject, content, now_ts)
                        } else {
                            mail_center.send_player_mail(&active_players[&uid], target_uid, subject, content, now_ts)
                        };
                        if target_uid == uid { client_pushes.push(pkt); } else { peer_pushes.push((target_uid, pkt)); }
                        Ok(ret)
                    }
                    rpc::MAIL_DRAW_ITEMS | "mail.fetchItem" => {
                        let mid = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0);
                        push_res!(mail_center.draw_mail_items(active_players.get_mut(&uid).unwrap(), mid, now_ts))
                    }
                    "tmMail.drawMailItems" | "tmMail.fetchItem" => {
                        let mid = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0);
                        let player = active_players.get_mut(&uid).unwrap();
                        let out = mail_center.draw_tm_mail_items(player, mid, now_ts).or_else(|e| {
                            if e == "mail_items_not_found" { mail_center.draw_mail_items(player, mid, now_ts) } else { Err(e) }
                        });
                        push_res!(out)
                    }
                    rpc::MAIL_DRAW_ALL_ITEMS | "mail.fetchAllItems" => push_res!(mail_center.draw_all_mail_items(active_players.get_mut(&uid).unwrap(), now_ts)),
                    "tmMail.drawAllMailItems" | "tmMail.fetchAllItems" => push_res!(mail_center.draw_tm_all_mail_items(active_players.get_mut(&uid).unwrap(), now_ts)),
                    rpc::REWARD_GET_LIST | "tmReward.getRewardList" => {
                        let offset = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0) as usize;
                        let limit = req.args.get(1).and_then(DtoValue::as_u64).unwrap_or(100) as usize;
                        Ok(if m == "tmReward.getRewardList" {
                            mail_center.get_tm_reward_list(uid, offset, limit, now_ts)
                        } else {
                            mail_center.get_reward_list(uid, offset, limit, now_ts)
                        })
                    }
                    rpc::REWARD_RECEIVE => {
                        let rid = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0);
                        push_res!(mail_center.receive_reward(active_players.get_mut(&uid).unwrap(), rid, now_ts))
                    }
                    "tmReward.receiveReward" => {
                        let rid = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0);
                        push_res!(mail_center.receive_tm_by_rid_arr(active_players.get_mut(&uid).unwrap(), &[rid], now_ts))
                    }
                    rpc::REWARD_RECEIVE_BY_RID_ARR | "tmReward.receiveByRidArr" => {
                        let rids: Vec<u64> = req.args.first().and_then(DtoValue::as_array).map(|arr| arr.iter().filter_map(DtoValue::as_u64).collect()).unwrap_or_default();
                        let player = active_players.get_mut(&uid).unwrap();
                        let out = if m == "tmReward.receiveByRidArr" {
                            mail_center.receive_tm_by_rid_arr(player, &rids, now_ts).or_else(|_| mail_center.receive_by_rid_arr(player, &rids, now_ts))
                        } else {
                            mail_center.receive_by_rid_arr(player, &rids, now_ts)
                        };
                        push_res!(out)
                    }
                    rpc::REWARD_GIFT_BY_CODE | "tmReward.giftByCode" => {
                        let code = req.args.first().and_then(DtoValue::as_str).unwrap_or("");
                        push_res!(mail_center.redeem_gift_code(active_players.get_mut(&uid).unwrap(), code, now_ts))
                    }

                    // --- Shops ---
                    rpc::SHOP_GET_INFO
                    | "shop.getShopInfo"
                    | "arenashop.getShopInfo"
                    | "soulshop.getShopInfo"
                    | "clanshop.getShopInfo"
                    | "towershop.getShopInfo"
                    | "mysteryshop.getShopInfo" => {
                        let def = match m {
                            "arenashop.getShopInfo" => 2,
                            "soulshop.getShopInfo" => 3,
                            "clanshop.getShopInfo" => 5,
                            "towershop.getShopInfo" => 7,
                            "mysteryshop.getShopInfo" => 12,
                            "shop.getShopInfo" => 8,
                            _ => 1,
                        };
                        Ok(shop.get_info_ext(uid, pos_u32(0, def, "invalid_shop_type")?, is_tm, now_ts))
                    }
                    rpc::SHOP_BUY => {
                        let (shop_type, goods_key) = (pos_u32(0, 1, "invalid_shop_type")?, dto_to_key_string(req.args.get(1)));
                        let (idx, id, buy_num) = (nonneg_u32(2, 1, "invalid_offer_idx")?, nonneg_u32(3, 0, "invalid_offer_id")?, pos_u32(4, 1, "invalid_buy_num")?);
                        let out = shop.buy_ext(active_players.get_mut(&uid).unwrap(), shop_type, is_tm, &goods_key, idx, id, buy_num, now_ts);
                        if out.is_ok() {
                            active_daily_task.record_progress(uid, 4, 1, 1);
                        }
                        push_res!(out)
                    }
                    rpc::SHOP_REFRESH => {
                        let st = pos_u32(0, 1, "invalid_shop_type")?;
                        push_res!(shop.refresh_ext(active_players.get_mut(&uid).unwrap(), st, is_tm, now_ts))
                    }
                    rpc::SHOP_MULTI_REFRESH => {
                        let st = pos_u32(0, 1, "invalid_shop_type")?;
                        push_res!(shop.multi_refresh_ext(active_players.get_mut(&uid).unwrap(), st, is_tm, now_ts))
                    }
                    rpc::SHOP_QUICK_BUY => {
                        let (st, items, heroes) = (pos_u32(0, 1, "invalid_shop_type")?, dto_to_u32_vec(req.args.get(1)), dto_to_u32_vec(req.args.get(2)));
                        let (rm, gl, mr) = (nonneg_u32(3, 1, "invalid_refresh_mode")?, nonneg_u64(4, 500, "invalid_gold_limit")?, nonneg_u32(5, 5, "invalid_max_refresh")?);
                        push_res!(shop.quick_buy_ext(active_players.get_mut(&uid).unwrap(), st, is_tm, &items, &heroes, rm, gl, mr, now_ts))
                    }
                    rpc::SHOP_AUTO_BUY => {
                        let shop_type = pos_u32(0, 1, "invalid_shop_type")?;
                        let mut quick_tb = Vec::new();
                        if let Some(DtoValue::Array(arr)) = req.args.get(1) {
                            for entry in arr {
                                if let Some(sub) = entry.as_array() {
                                    quick_tb.push((
                                        parse_optional_positive_dto_u32(sub.first(), "invalid_offer_idx")?.unwrap_or(1),
                                        parse_optional_nonneg_dto_u32(sub.get(1), "invalid_offer_id")?.unwrap_or(0),
                                        parse_optional_positive_dto_u32(sub.get(2), "invalid_buy_num")?.unwrap_or(1),
                                    ));
                                }
                            }
                        }
                        let gold_limit = nonneg_u32(2, 1_000, "invalid_gold_limit")?;
                        push_res!(shop.normal_shop_auto_buy_ext(active_players.get_mut(&uid).unwrap(), shop_type, is_tm, &quick_tb, gold_limit, now_ts))
                    }
                    "timeMachineTrader.getInfo" | "traderShop.getInfo" => Ok(trader_shop.get_info(uid, now_ts)),
                    "timeMachineTrader.buyFreeGift" | "traderShop.buyFreeGift" | "traderShop.buy" => {
                        let gift_id = pos_u32(0, 1, "invalid_trader_gift")?;
                        push_res!(trader_shop.buy_free_gift(active_players.get_mut(&uid).unwrap(), gift_id, now_ts))
                    }
                    "timeMachineTrader.recvFundReward" | "traderShop.recvFundReward" => {
                        let fund_id = pos_u32(0, 1, "invalid_fund_id")?;
                        push_res!(trader_shop.recv_fund_reward(active_players.get_mut(&uid).unwrap(), fund_id, now_ts))
                    }
                    "babeltowerShop.getShopInfo" | "babeltowerShop.getInfo" => Ok(babel_shop.get_shop_info(uid)),
                    "babeltowerShop.buy" | "babeltower.buy" => {
                        let (goods_id, num) = if req.args.len() >= 4 {
                            (pos_u32(2, 1001, "invalid_goods_id")?, pos_u32(3, 1, "invalid_buy_num")?)
                        } else {
                            (pos_u32(0, 1001, "invalid_goods_id")?, pos_u32(1, 1, "invalid_buy_num")?)
                        };
                        push_res!(babel_shop.buy_floor_item(active_players.get_mut(&uid).unwrap(), goods_id, num, now_ts))
                    }
                    "babeltowerShop.buyGoods" => {
                        let mut buy_tb = Vec::new();
                        if let Some(DtoValue::Map(map)) = req.args.first() {
                            for (k, v) in map {
                                let gid = k.parse::<u32>().map_err(|_| "invalid_buy_num")?;
                                if gid == 0 {
                                    return Err("invalid_goods_id");
                                }
                                buy_tb.push((gid, parse_optional_positive_dto_u32(Some(v), "invalid_buy_num")?.ok_or("invalid_buy_num")?));
                            }
                        } else if let Some(gid_val) = req.args.first() {
                            if let Some(gid) = parse_optional_positive_dto_u32(Some(gid_val), "invalid_goods_id")? {
                                buy_tb.push((gid, pos_u32(1, 1, "invalid_buy_num")?));
                            }
                        }
                        push_res!(babel_shop.buy_sweep_goods(active_players.get_mut(&uid).unwrap(), &buy_tb, now_ts))
                    }
                    "limitShop.getInfo" | "discount.getInfo" | "mergeDiscount.getInfo" | "dailyDiscount.getInfo" => {
                        Ok(activity_shop.get_info(uid, "limit"))
                    }
                    "activityBusinessman.getInfo" => {
                        let base = activity_shop.get_info(uid, "businessman");
                        let va_buy = base.get("va_buy").cloned().unwrap_or_else(|| DtoValue::Map(BTreeMap::new()));
                        let va_discount_info = DtoValue::Map(
                            (1..=12u32).map(|i| (i.to_string(), DtoValue::from(0u32))).collect(),
                        );
                        let mut m = BTreeMap::from([
                            ("schedule".to_owned(), DtoValue::from(0u32)),
                            ("va_discount_buy".to_owned(), va_buy),
                            ("va_discount_info".to_owned(), va_discount_info),
                            ("va_all".to_owned(), DtoValue::Map(BTreeMap::new())),
                            ("all_num".to_owned(), DtoValue::from(0u32)),
                            ("recharge_id".to_owned(), DtoValue::from(0u32)),
                            ("recharge_num".to_owned(), DtoValue::from(0u32)),
                            ("schedule_full_time".to_owned(), DtoValue::from(0u64)),
                        ]);
                        for i in 1..=12u32 {
                            m.insert(format!("discount_num_{i}"), DtoValue::from(0u32));
                        }
                        Ok(DtoValue::Map(m))
                    }
                    "activityBusinessman.buyDiscount" => {
                        let mut m = BTreeMap::from([
                            ("all_num".to_owned(), DtoValue::from(1u32)),
                            ("recharge_id".to_owned(), DtoValue::from(0u32)),
                            ("schedule_full_time".to_owned(), DtoValue::from(0u64)),
                        ]);
                        for i in 1..=12u32 {
                            m.insert(format!("discount_num_{i}"), DtoValue::from(1u32));
                        }
                        Ok(DtoValue::Map(m))
                    }
                    "activityBusinessman.getReward" | "activityBusinessman.receiveRechargeGold" => {
                        Ok(DtoValue::from("ok"))
                    }
                    "weekendShop.getInfo" | "weekGift.getInfo" | "activityWeekGift.getInfo" => Ok(activity_shop.get_info(uid, "weekend")),
                    "scoreShop.getInfo" | "activityAnniversary6Shop.getInfo" => Ok(activity_shop.get_info(uid, "score")),
                    "limitShop.buy"
                    | "discount.buy"
                    | "mergeDiscount.buy"
                    | "dailyDiscount.buy"
                    | "activityBusinessman.buy"
                    | "weekendShop.buy"
                    | "weekGift.buy"
                    | "activityWeekGift.buy"
                    | "scoreShop.buy"
                    | "scoreShop.exchange"
                    | "activityActiveTaskShop.buy"
                    | "activityAnniversary6Shop.buy"
                    | "activity8Years.exchangeYearShop"
                    | "activity9Years.exchangeShop"
                    | "activity9Years.cakeExchange"
                    | "happyLottery.happyLotteryShop"
                    | "activitySaveGoldExchange.exchangeReward"
                    | "activityRareTreasure.exchangeByDailyScore"
                    | "activityDoubleGift.exchange" => {
                        let (pack_id, qty) = (pos_u32(0, 1, "invalid_pack_id")?, pos_u32(1, 1, "invalid_buy_num")?);
                        let (kind, cost, cap, tid, per_qty) = if matches!(m, "limitShop.buy" | "discount.buy" | "mergeDiscount.buy" | "dailyDiscount.buy" | "activityBusinessman.buy") {
                            ("limit", 100, 10, 16012, 1)
                        } else if matches!(m, "weekendShop.buy" | "weekGift.buy" | "activityWeekGift.buy") {
                            ("weekend", 150, 5, 22102, 2)
                        } else {
                            ("score", 50, 20, 17002, 5)
                        };
                        push_res!(activity_shop.buy_pack(active_players.get_mut(&uid).unwrap(), kind, pack_id, qty, cost, cap, tid, per_qty, now_ts))
                    }

                    // --- Tavern Raffle & Recruitment ---
                    rpc::RAFFLE_GET_INFO => Ok(active_raffle.get_info(uid, now_ts)),
                    rpc::RAFFLE_SINGLE | "raffle.raffle" | rpc::RAFFLE_MULTI => {
                        let is_multi = m == rpc::RAFFLE_MULTI;
                        let pool = RafflePool::from_u32(pos_u32(0, 2, "invalid_raffle_pool")?).ok_or("invalid_raffle_pool")?;
                        let count = if is_multi { 10 } else { 1 };
                        let out = active_raffle.draw_standard(active_players.get_mut(&uid).unwrap(), pool, count, !is_multi, now_ts);
                        if out.is_ok() {
                            active_daily_task.record_progress(uid, 2, count, 1);
                        }
                        push_res!(out)
                    }
                    rpc::RAFFLE_AUTO => {
                        let out = active_raffle.draw_auto_warrior(active_players.get_mut(&uid).unwrap(), now_ts);
                        if out.is_ok() {
                            active_daily_task.record_progress(uid, 2, 1, 1);
                        }
                        push_res!(out)
                    }
                    rpc::RAFFLE_HOT | rpc::RAFFLE_MULTI_HOT | rpc::RAFFLE_RED => {
                        let (pool, def_cnt, force_10) = match m {
                            rpc::RAFFLE_MULTI_HOT => (RafflePool::HotLimit, 10, true),
                            rpc::RAFFLE_RED => (RafflePool::RedHero, 1, false),
                            _ => (RafflePool::HotLimit, 1, false),
                        };
                        let (pos, cnt) = parse_pos_and_count(req, def_cnt)?;
                        push_res!(active_raffle.draw_hot_or_red(active_players.get_mut(&uid).unwrap(), pool, pos, if force_10 { 10 } else { cnt }, now_ts))
                    }
                    rpc::RAFFLE_BUY_TOKEN | "raffle.buyRaffleToken" => {
                        let a0 = pos_u32(0, 1, "invalid_buy_num")?;
                        let qty_opt = (req.args.len() >= 2 && a0 >= 10_000).then(|| pos_u32(1, 1, "invalid_buy_num")).transpose()?;
                        let player = active_players.get_mut(&uid).unwrap();
                        push_res!(match qty_opt {
                            Some(qty) => active_raffle.buy_token_by_tid(player, a0, qty, now_ts),
                            None => active_raffle.buy_token(player, a0, now_ts),
                        })
                    }
                    rpc::RAFFLE_RECEIVE_LUCK | rpc::RAFFLE_RECEIVE_LUCK_HOT | rpc::RAFFLE_RECEIVE_LUCK_RED => {
                        let (pool, def_idx, err2) = match m {
                            rpc::RAFFLE_RECEIVE_LUCK_HOT => (RafflePool::HotLimit, 250, "invalid_raffle_pos"),
                            rpc::RAFFLE_RECEIVE_LUCK_RED => (RafflePool::RedHero, 250, "invalid_raffle_pos"),
                            _ => (RafflePool::Divine, 500, "invalid_hero_choice_index"),
                        };
                        let (luck_or_idx, second) = (pos_u32(0, def_idx, "invalid_box_index")?, nonneg_u32(1, 0, err2)?);
                        push_res!(active_raffle.receive_luck_box(active_players.get_mut(&uid).unwrap(), pool, luck_or_idx, second, now_ts))
                    }
                    rpc::RAFFLE_REFRESH_HOT => push_res!(active_raffle.refresh_hot_by_hand(active_players.get_mut(&uid).unwrap(), now_ts)),
                    rpc::RECRUITMENT_GET_INFO => Ok(active_raffle.get_recruitment_info(uid)),
                    rpc::RECRUITMENT_RECEIVE_REWARD | "recruitment.receiveReward" => {
                        let tier = pos_u32(0, 1, "invalid_recruitment_tier")?;
                        push_res!(active_raffle.receive_recruitment_reward(active_players.get_mut(&uid).unwrap(), tier, now_ts))
                    }

                    // --- PvE Campaign Copy, TimeMachineCopy & Battle Record ---
                    rpc::COPY_GET_LIST | "timeMachineCopy.getList" => {
                        Ok(copy.get_list_ext(uid, pos_u32(0, 1, "invalid_copy_type")?, is_tm || m == "timeMachineCopy.getList"))
                    }
                    rpc::COPY_GET_COPY | "timeMachineCopy.getCopy" => {
                        let ch = id_u32(0, 1001);
                        if ch == 0 { Err("invalid_copy_stage") } else { Ok(copy.get_chapter_ext(uid, ch, is_tm || m == "timeMachineCopy.getCopy")) }
                    }
                    rpc::USER_BEFORE_LOGIN_BATTLE => copy.attack_stage(&active_players[&uid], 1001, 100_101, true),
                    rpc::COPY_ATTACK => {
                        if is_tm {
                            let (ch, cid) = tm_copy_pair();
                            copy.attack_tm_stage(&active_players[&uid], ch, cid)
                        } else {
                            copy.attack_stage(&active_players[&uid], id_u32(0, 1001), id_u32(1, 100_101), false)
                        }
                    }
                    "timeMachineCopy.attack" => {
                        let (ch, cid) = tm_copy_pair();
                        copy.attack_tm_stage(&active_players[&uid], ch, cid)
                    }
                    rpc::COPY_PASS => {
                        if is_tm {
                            let (ch, cid) = tm_copy_pair();
                            let out = copy.pass_tm_stage(active_players.get_mut(&uid).unwrap(), ch, cid, now_ts);
                            if out.is_ok() {
                                active_daily_task.record_progress(uid, 1, 1, 1);
                                trader_shop.add_fund_exp(uid, 10, now_ts);
                            }
                            push_res!(out)
                        } else {
                            let (ch, cid) = (id_u32(0, 1001), id_u32(1, 100_101));
                            let out = copy.pass_stage(active_players.get_mut(&uid).unwrap(), ch, cid, now_ts);
                            if out.is_ok() {
                                active_daily_task.record_progress(uid, 1, 1, 1);
                                active_achievements.record_achievement(uid, 100_001, 1);
                            }
                            push_res!(out)
                        }
                    }
                    "timeMachineCopy.pass" => {
                        let (ch, cid) = tm_copy_pair();
                        let out = copy.pass_tm_stage(active_players.get_mut(&uid).unwrap(), ch, cid, now_ts);
                        if out.is_ok() {
                            active_daily_task.record_progress(uid, 1, 1, 1);
                            trader_shop.add_fund_exp(uid, 10, now_ts);
                        }
                        push_res!(out)
                    }
                    rpc::COPY_FAIL | "copy.fail" | "timeMachineCopy.fail" | "timeMachineCopy.battleFail" => {
                        copy.battle_fail_ext(uid, id_u32(0, 1001), id_u32(1, 100_101), is_tm)
                    }
                    rpc::COPY_SWEEP | "timeMachineCopy.sweep" => {
                        let (ch, cid, num) = (id_u32(0, 1001), id_u32(1, 100_101), pos_u32(2, 1, "invalid_sweep_count")?);
                        let out = copy.sweep_stage_ext(active_players.get_mut(&uid).unwrap(), ch, cid, num, now_ts, is_tm);
                        if let Ok((ref ret, _)) = out {
                            let actual = ret.as_array().and_then(|a| u32::try_from(a.len()).ok()).unwrap_or(1).max(1);
                            active_daily_task.record_progress(uid, 1, actual, 1);
                            if is_tm {
                                trader_shop.add_fund_exp(uid, actual.saturating_mul(10), now_ts);
                            }
                        }
                        push_res!(out)
                    }
                    "timeMachineCopy.oneKeySweepCopy" => {
                        let out = copy.one_key_sweep_tm_copy(active_players.get_mut(&uid).unwrap(), now_ts);
                        if let Ok((ref ret, _)) = out {
                            let actual = ret.get("strongh_num").and_then(DtoValue::as_u32).unwrap_or(1).max(1);
                            active_daily_task.record_progress(uid, 1, actual, 1);
                            trader_shop.add_fund_exp(uid, actual.saturating_mul(10), now_ts);
                        }
                        push_res!(out)
                    }
                    rpc::COPY_RESET_ATK
                    | "copy.resetAtkNum"
                    | rpc::COPY_ONE_KEY_RESET_ATK
                    | "timeMachineCopy.resetAtk"
                    | "timeMachineCopy.resetAtkNum"
                    | "timeMachineCopy.oneKeyResetAtk" => {
                        fn as_vals(v: &DtoValue) -> Vec<&DtoValue> {
                            match v {
                                DtoValue::Array(items) => items.iter().collect(),
                                DtoValue::Map(map) => map.values().collect(),
                                _ => Vec::new(),
                            }
                        }
                        if let Some(first) = req.args.first().filter(|v| matches!(v, DtoValue::Array(_) | DtoValue::Map(_))) {
                            let batch_pairs: Vec<(u32, u32)> = as_vals(first)
                                .into_iter()
                                .filter_map(|entry| {
                                    let pv = as_vals(entry);
                                    if pv.len() < 2 { return None; }
                                    let (ch, cp) = (parse_positive_id_arg_or_default(Some(pv[0]), 0), parse_positive_id_arg_or_default(Some(pv[1]), 0));
                                    (ch > 0 && cp > 0).then_some((ch, cp))
                                })
                                .collect();
                            let default_ok = || DtoValue::map([("ret", DtoValue::from("ok")), ("reset_num", DtoValue::from(0u32))]);
                            if batch_pairs.is_empty() {
                                return Ok(default_ok());
                            }
                            let player = active_players.get_mut(&uid).unwrap();
                            let (player_backup, copy_backup) = (player.clone(), copy.clone());
                            let (mut staged_pushes, mut last_ret) = (Vec::new(), default_ok());
                            for (chapter_id, copy_id) in batch_pairs {
                                match copy.reset_attack_count_ext(player, chapter_id, copy_id, now_ts, is_tm) {
                                    Ok((ret, pushes)) => {
                                        staged_pushes.extend(pushes);
                                        last_ret = ret;
                                    }
                                    Err(e) => {
                                        *player = player_backup;
                                        *copy = copy_backup;
                                        return Err(e);
                                    }
                                }
                            }
                            client_pushes.extend(staged_pushes);
                            Ok(last_ret)
                        } else {
                            let (ch, cid) = (id_u32(0, 1001), id_u32(1, 100_101));
                            push_res!(copy.reset_attack_count_ext(active_players.get_mut(&uid).unwrap(), ch, cid, now_ts, is_tm))
                        }
                    }
                    rpc::COPY_FETCH_PRIZE | rpc::COPY_GET_PRIZE | "timeMachineCopy.fetchPrize" | "timeMachineCopy.getPrize" => {
                        let (ch, box_idx) = (id_u32(0, 1001), parse_nonneg_u32_or_default(req.args.get(1), 0));
                        push_res!(copy.fetch_chapter_prize_ext(active_players.get_mut(&uid).unwrap(), ch, box_idx, now_ts, is_tm))
                    }
                    rpc::COPY_FETCH_BOX_REWARD | "timeMachineCopy.fetchBoxReward" => {
                        let (ch, cid) = (id_u32(0, 1001), id_u32(1, 100_101));
                        push_res!(copy.fetch_stage_box_reward_ext(active_players.get_mut(&uid).unwrap(), ch, cid, now_ts, is_tm))
                    }
                    rpc::COPY_FETCH_FRESHER_REWARD | "timeMachineCopy.fetchFresherReward" => {
                        push_res!(copy.fetch_fresher_reward(active_players.get_mut(&uid).unwrap(), now_ts))
                    }
                    rpc::COPY_GET_FAMOUS_PASS_TIMES => Ok(copy.get_famous_pass_times(uid)),
                    rpc::COPY_GET_STRONGH_RECORD => Ok(DtoValue::Array(Vec::new())),
                    rpc::BATTLE_GET_RECORD => {
                        copy.get_record_blob(nonneg_u64(0, 0, "battle_record_not_found")?).map(DtoValue::Bytes).ok_or("battle_record_not_found")
                    }

                    // --- Elite Copy (`ecopy.*` / `copy_elite.*`) ---
                    "ecopy.getEliteCopyInfo" | "ecopy.getInfo" | "copy_elite.getEliteCopyInfo" | "copy_elite.getInfo" => {
                        Ok(EliteCopyEngine::get_elite_copy_info(copy, uid))
                    }
                    "ecopy.getCopy" | "copy_elite.getCopy" => {
                        let ch = id_u32(0, 2001);
                        if !(2001..=2170).contains(&ch) { Err("invalid_elite_chapter") } else { Ok(EliteCopyEngine::get_chapter(copy, uid, ch)) }
                    }
                    "ecopy.attack" | "copy_elite.attack" => EliteCopyEngine::attack(copy, &active_players[&uid], id_u32(0, 2001), id_u32(1, 200_101)),
                    "ecopy.pass" | "copy_elite.pass" => {
                        let (ch, stage) = (id_u32(0, 2001), id_u32(1, 200_101));
                        push_res!(EliteCopyEngine::pass(copy, active_players.get_mut(&uid).unwrap(), ch, stage, now_ts))
                    }
                    "ecopy.sweep" | "copy_elite.sweep" => {
                        let (ch, stage, num) = (id_u32(0, 2001), id_u32(1, 200_101), pos_u32(2, 1, "invalid_sweep_count")?);
                        push_res!(EliteCopyEngine::sweep(copy, active_players.get_mut(&uid).unwrap(), ch, stage, num, now_ts))
                    }
                    "ecopy.reset" | "ecopy.resetAtkNum" | "copy_elite.reset" | "copy_elite.resetAtkNum" => {
                        let (ch, stage) = (id_u32(0, 2001), id_u32(1, 200_101));
                        push_res!(EliteCopyEngine::reset(copy, active_players.get_mut(&uid).unwrap(), ch, stage, now_ts))
                    }

                    // --- Daily Copy (`copy_daily.*` / `acopy.*`) ---
                    "copy_daily.getDailyCopyInfo" | "copy_daily.getInfo" | "copyDaily.getInfo" | "acopy.getCopyList" | "acopy.getInfo" => {
                        let cid = parse_optional_positive_dto_u32(req.args.first(), "invalid_daily_copy")?;
                        Ok((if is_tm { tm_daily_copy } else { daily_copy }).get_info(uid, cid))
                    }
                    "copy_daily.attack" | "copyDaily.attack" | "acopy.attack" => {
                        let (cid, pid) = (pos_u32(0, 1, "invalid_daily_copy")?, pos_u32(1, 101, "invalid_daily_point")?);
                        (if is_tm { tm_daily_copy } else { daily_copy }).attack(&active_players[&uid], cid, pid, copy)
                    }
                    "copy_daily.pass" | "copyDaily.pass" | "acopy.pass" => {
                        let (cid, pid) = (pos_u32(0, 1, "invalid_daily_copy")?, pos_u32(1, 101, "invalid_daily_point")?);
                        let dc = if is_tm { tm_daily_copy } else { daily_copy };
                        push_res!(dc.pass(active_players.get_mut(&uid).unwrap(), cid, pid, now_ts))
                    }
                    "copy_daily.sweep" | "copyDaily.sweep" | "acopy.sweep" => {
                        let (cid, pid) = (pos_u32(0, 1, "invalid_daily_copy")?, pos_u32(1, 101, "invalid_daily_point")?);
                        let dc = if is_tm { tm_daily_copy } else { daily_copy };
                        push_res!(dc.sweep(active_players.get_mut(&uid).unwrap(), cid, pid, now_ts))
                    }
                    "copy_daily.buyAtkNum" | "copy_daily.addNum" | "copyDaily.buyAtkNum" | "acopy.buyAtkNum" => {
                        let (cid, cnt) = (pos_u32(0, 1, "invalid_daily_copy")?, pos_u32(1, 1, "invalid_buy_num")?);
                        let dc = if is_tm { tm_daily_copy } else { daily_copy };
                        push_res!(dc.buy_atk_num(active_players.get_mut(&uid).unwrap(), cid, cnt, now_ts))
                    }
                    "copy_daily.oneKeySweep" | "copyDaily.oneKeySweep" | "acopy.oneKeySweep" => {
                        let dc = if is_tm { tm_daily_copy } else { daily_copy };
                        push_res!(dc.one_key_sweep(active_players.get_mut(&uid).unwrap(), is_tm, now_ts))
                    }

                    // --- Babel Tower (`babeltower.*`) ---
                    "babeltower.getBabeltowerInfo" | "babeltower.getInfo" => Ok(babel_tower.get_babeltower_info(uid, now_ts)),
                    "babeltower.getBagInfo" | "babeltowerBag.getInfo" => Ok(babel_tower.get_bag_info(uid)),
                    "babeltower.setIdx" => babel_tower.set_idx(uid, pos_u32(0, 1, "invalid_floor")?, nonneg_u32(1, 1, "invalid_idx")?),
                    "babeltower.attack" | "babeltower.enterLevel" => {
                        let (fl, idx) = (pos_u32(0, 1, "invalid_floor")?, nonneg_u32(1, 1, "invalid_idx")?);
                        push_res!(babel_tower.attack(active_players.get_mut(&uid).unwrap(), fl, idx, copy, now_ts))
                    }
                    "babeltower.passFloor" | "babeltower.pass" => babel_tower.pass_floor(uid, nonneg_u32(0, 0, "invalid_floor")?),
                    "babeltower.answer" => {
                        let (fl, idx, ch) = (nonneg_u32(0, 0, "invalid_floor")?, nonneg_u32(1, 2, "invalid_idx")?, nonneg_u32(2, 1, "invalid_choice")?);
                        push_res!(babel_tower.answer(active_players.get_mut(&uid).unwrap(), fl, idx, ch, now_ts))
                    }
                    "babeltower.specialEvent" => {
                        let (fl, idx) = (nonneg_u32(0, 0, "invalid_floor")?, nonneg_u32(1, 4, "invalid_idx")?);
                        push_res!(babel_tower.special_event(active_players.get_mut(&uid).unwrap(), fl, idx, now_ts))
                    }
                    "babeltower.sweep" => push_res!(babel_tower.sweep(active_players.get_mut(&uid).unwrap(), now_ts)),
                    "babeltower.reset" => Ok(babel_tower.reset(uid, now_ts)),
                    "babeltower.buyAtkNum" => {
                        let cnt = pos_u32(0, 1, "invalid_buy_num")?;
                        push_res!(babel_tower.buy_atk_num(active_players.get_mut(&uid).unwrap(), cnt, now_ts))
                    }
                    "babeltower.receiveReward" => {
                        let (rt, tid) = (pos_u32(0, 1, "invalid_reward_type")?, pos_u32(1, 1, "invalid_reward_target")?);
                        push_res!(babel_tower.receive_reward(active_players.get_mut(&uid).unwrap(), rt, tid, now_ts))
                    }
                    "babeltower.autoReceiveReward" => {
                        let rt = pos_u32(0, 1, "invalid_reward_type")?;
                        push_res!(babel_tower.auto_receive_reward(active_players.get_mut(&uid).unwrap(), rt, now_ts))
                    }

                    // --- Trial Tower & Purgatory (`dota.*`, `tmDota.*`, `timeMachineDotaTop.*`, `purgatory.*`) ---
                    "dota.getInfo" | "dota.getDotaInfo" | "purgatory.getInfo" | "purgatory.getPurgatoryInfo" => {
                        Ok((if is_tm { tm_dota_tower } else { dota_tower }).get_info(uid))
                    }
                    "dota.attack" | "dota.attackNormalTower" | "dota.attackElite" | "dota.attackEliteTower" | "purgatory.attack" | "purgatory.attackPurgatory" => {
                        let mode = if m.starts_with("purgatory.") { 2 } else if m.contains("Elite") { 1 } else { 0 };
                        let layer = pos_u32(0, 1, "invalid_layer")?;
                        (if is_tm { tm_dota_tower } else { dota_tower }).attack_mode(&active_players[&uid], mode, layer, is_tm, copy)
                    }
                    "dota.pass"
                    | "dota.battleResult"
                    | "dota.resultNormalTower"
                    | "dota.passElite"
                    | "dota.passEliteTower"
                    | "purgatory.pass"
                    | "purgatory.passPurgatory" => {
                        let mode = if m.starts_with("purgatory.") { 2 } else if m.contains("Elite") { 1 } else { 0 };
                        let layer = pos_u32(0, 1, "invalid_layer")?;
                        let is_win = req
                            .args
                            .get(2)
                            .and_then(DtoValue::as_bool)
                            .or_else(|| req.args.get(1).and_then(DtoValue::as_bool))
                            .unwrap_or(true);
                        let tower = if is_tm { tm_dota_tower } else { dota_tower };
                        push_res!(tower.pass(active_players.get_mut(&uid).unwrap(), mode, layer, is_win, now_ts))
                    }
                    "dota.openBox" | "dota.openBoxReward" | "purgatory.openBox" => {
                        let tower = if is_tm { tm_dota_tower } else { dota_tower };
                        push_res!(tower.open_box_ext(active_players.get_mut(&uid).unwrap(), is_tm, now_ts))
                    }
                    "dota.sweep" | "dota.sweepNormalTower" | "dota.sweepElite" | "dota.sweepEliteTower" | "purgatory.sweep" | "purgatory.sweepPurgatory" => {
                        let mode = if m.starts_with("purgatory.") { 2 } else if m.contains("Elite") { 1 } else { 0 };
                        let tower = if is_tm { tm_dota_tower } else { dota_tower };
                        push_res!(tower.sweep(active_players.get_mut(&uid).unwrap(), mode, now_ts))
                    }
                    "dota.sweepNormalTowerQuick" => {
                        let tower = if is_tm { tm_dota_tower } else { dota_tower };
                        push_res!(tower.quick_sweep(active_players.get_mut(&uid).unwrap(), is_tm, now_ts))
                    }
                    "dota.oneKeySweepNormalTower" => {
                        let tower = if is_tm { tm_dota_tower } else { dota_tower };
                        push_res!(tower.one_key_sweep_normal_tower(active_players.get_mut(&uid).unwrap(), is_tm, now_ts))
                    }
                    "dota.reset" | "dota.resetNormalTower" | "purgatory.reset" => {
                        let tower = if is_tm { tm_dota_tower } else { dota_tower };
                        push_res!(tower.reset(active_players.get_mut(&uid).unwrap(), now_ts))
                    }
                    "dota.buyAtkNum"
                    | "dota.buyNormalAttackNum"
                    | "dota.buyEliteAtkNum"
                    | "dota.buyEliteAttackNum"
                    | "purgatory.buyAtkNum"
                    | "purgatory.buyTime"
                    | "purgatory.buyPurgatoryNum" => {
                        let mode = if m.starts_with("purgatory.") { 2 } else if m.contains("Elite") { 1 } else { 0 };
                        let cnt = pos_u32(0, 1, "invalid_buy_num")?;
                        let tower = if is_tm { tm_dota_tower } else { dota_tower };
                        push_res!(tower.buy_atk_num(active_players.get_mut(&uid).unwrap(), mode, cnt, now_ts))
                    }
                    "timeMachineDotaTop.getInfo" => Ok(tm_dota_tower.top_get_info(uid)),
                    "timeMachineDotaTop.getLayerRank" => Ok(tm_dota_tower.top_get_layer_rank(&active_players[&uid], active_players)),
                    "timeMachineDotaTop.getRankHistory" => Ok(tm_dota_tower.top_get_rank_history(uid, now_ts)),
                    "timeMachineDotaTop.recTodayReward" => push_res!(tm_dota_tower.top_rec_today_reward(active_players.get_mut(&uid).unwrap(), now_ts)),
                    "timeMachineDotaTop.recRankReward" => {
                        let day = nonneg_u64(0, 0, "invalid_activity_day")?;
                        push_res!(tm_dota_tower.top_rec_rank_reward(active_players.get_mut(&uid).unwrap(), day, now_ts))
                    }
                    "timeMachineDotaTop.getFormation" | "timeMachineArena.getFormation" | "tmArena.getFormation" => {
                        let target_pid = dto_to_key_string(req.args.get(1).or_else(|| req.args.first()));
                        let parsed_uid = target_pid.strip_prefix("pid_").unwrap_or(&target_pid).parse::<u64>().ok();
                        let real_other = parsed_uid
                            .and_then(|id| active_players.get(&id))
                            .or_else(|| active_players.values().find(|p| p.pid == target_pid));
                        if let Some(other) = real_other {
                            Ok(build_player_other_formation_dto(other))
                        } else if let Some(guard_dto) = parsed_uid
                            .and_then(|id| arena.build_other_formation_dto(id, is_tm))
                            .or_else(|| arena.build_other_formation_dto(1, is_tm))
                        {
                            Ok(guard_dto)
                        } else {
                            Ok(build_player_other_formation_dto(&active_players[&uid]))
                        }
                    }

                    // --- Awake Copy (`awakeCopy.*`) ---
                    "awakeCopy.getAwakeCopyInfo" | "awakeCopy.getInfo" => Ok(awake_copy.get_info(uid)),
                    "awakeCopy.getRoomList" | "team.getRoomList" => Ok(AwakeCopyEngine::get_room_list()),
                    "awakeCopy.quickBattle" | "awakeCopy.attack" => {
                        let cid = pos_u32(0, 1, "invalid_copy_stage")?;
                        push_res!(awake_copy.quick_battle(active_players.get_mut(&uid).unwrap(), cid, copy, now_ts))
                    }
                    "awakeCopy.buyNum" | "awakeCopy.buyAtkNum" => {
                        let cnt = pos_u32(0, 1, "invalid_buy_num")?;
                        push_res!(awake_copy.buy_num(active_players.get_mut(&uid).unwrap(), cnt, now_ts))
                    }

                    // --- Rebel Army, World Boss & Fiend (`rebel.*`, `boss.*`, `fiend.*`) ---
                    "rebel.getRebelInfo" | "rebel.getInfo" => Ok(world_boss_rebel.get_rebel_info(&active_players[&uid], now_ts)),
                    "rebel.enterRebel" | "rebel.enter" => Ok(world_boss_rebel.enter_rebel(&active_players[&uid])),
                    "rebel.attackRebel" | "rebel.attack" => {
                        let (rid, mode) = (pos_u64(0, 1, "invalid_rebel_id")?, pos_u32(1, 1, "invalid_attack_mode")?);
                        push_res!(world_boss_rebel.attack_rebel(active_players.get_mut(&uid).unwrap(), rid, mode, copy, now_ts))
                    }
                    "rebel.buyRebelAtkNum" | "rebel.buyAtkNum" => {
                        let cnt = pos_u32(0, 1, "invalid_buy_num")?;
                        push_res!(world_boss_rebel.buy_rebel_atk_num(active_players.get_mut(&uid).unwrap(), cnt, now_ts))
                    }
                    "boss.getBossData" | "boss.getInfo" => Ok(world_boss_rebel.get_boss_data(&active_players[&uid], now_ts)),
                    "boss.attack" | "boss.attackBoss" => push_res!(world_boss_rebel.attack_boss(active_players.get_mut(&uid).unwrap(), copy, now_ts)),
                    "boss.getFiendInfo" => Ok(world_boss_rebel.get_boss_fiend_info(&active_players[&uid], now_ts)),
                    "fiend.getFiendInfo" | "fiend.enter" => Ok(world_boss_rebel.get_fiend_info(now_ts)),

                    // --- Territory Exploration (`discover.*`) ---
                    "discover.getRewardCity" | "discover.getInfo" => Ok(discover.get_reward_city(uid)),
                    "discover.getDiscover" => Ok(discover.get_discover(uid, pos_u32(0, 1, "invalid_city_id")?)),
                    "discover.attack" => {
                        let cid = pos_u32(0, 1, "invalid_city_id")?;
                        push_res!(discover.attack_mob(active_players.get_mut(&uid).unwrap(), cid, now_ts))
                    }
                    "discover.quickAttack" => {
                        let cid = pos_u32(0, 1, "invalid_city_id")?;
                        push_res!(discover.quick_attack(active_players.get_mut(&uid).unwrap(), cid, now_ts))
                    }
                    "discover.attackBoss" => discover.attack(&active_players[&uid], pos_u32(0, 1, "invalid_city_id")?, copy),
                    "discover.pass" | "discover.passBoss" | "discover.attackBossBack" => {
                        let cid = pos_u32(0, 1, "invalid_city_id")?;
                        push_res!(discover.pass(active_players.get_mut(&uid).unwrap(), cid, now_ts))
                    }
                    "discover.receivePassReward" => {
                        let cid = pos_u32(0, 1, "invalid_city_id")?;
                        push_res!(discover.receive_pass_reward(active_players.get_mut(&uid).unwrap(), cid, now_ts))
                    }
                    "discover.patrol" => discover.patrol(uid, pos_u32(0, 1, "invalid_city_id")?, now_ts),
                    "discover.receivePatrolReward" => {
                        let cid = pos_u32(0, 1, "invalid_city_id")?;
                        push_res!(discover.receive_patrol_reward(active_players.get_mut(&uid).unwrap(), cid, now_ts))
                    }

                    // --- Devil Copy & Soaring Copy ---
                    "devilCopy.getLoginInfo" => Ok(devil_copy.get_login_info(uid)),
                    "devilCopy.getInfo" => Ok(devil_copy.get_info(uid)),
                    "devilCopy.getCopy" => Ok(devil_copy.get_copy(pos_u32(0, 1, "invalid_copy_stage")?)),
                    "devilCopy.attack" => devil_copy.attack(&active_players[&uid], pos_u32(0, 1, "invalid_copy_stage")?, copy),
                    "devilCopy.pass" => {
                        let sid = pos_u32(0, 1, "invalid_copy_stage")?;
                        push_res!(devil_copy.pass(active_players.get_mut(&uid).unwrap(), sid, copy, now_ts))
                    }
                    "devilCopy.quickAttack" => {
                        let sid = pos_u32(0, 1, "invalid_copy_stage")?;
                        push_res!(devil_copy.quick_attack(active_players.get_mut(&uid).unwrap(), sid, now_ts))
                    }
                    "devilCopy.buyAttackTimes" | "devilCopy.buyAtkNum" => {
                        let cnt = pos_u32(0, 1, "invalid_buy_num")?;
                        push_res!(devil_copy.buy_attack_times(active_players.get_mut(&uid).unwrap(), cnt, now_ts))
                    }
                    "soaringCopy.getLoginInfo" => Ok(soaring_copy.get_login_info(uid)),
                    "soaringCopy.getInfo" => Ok(soaring_copy.get_info(uid)),
                    "soaringCopy.getCopy" => Ok(soaring_copy.get_copy(pos_u32(0, 1, "invalid_copy_stage")?)),
                    "soaringCopy.attack" => soaring_copy.attack(&active_players[&uid], pos_u32(0, 1, "invalid_copy_stage")?, copy),
                    "soaringCopy.pass" => {
                        let sid = pos_u32(0, 1, "invalid_copy_stage")?;
                        push_res!(soaring_copy.pass(active_players.get_mut(&uid).unwrap(), sid, copy, now_ts))
                    }
                    "soaringCopy.quickAttack" => {
                        let sid = pos_u32(0, 1, "invalid_copy_stage")?;
                        push_res!(soaring_copy.quick_attack(active_players.get_mut(&uid).unwrap(), sid, now_ts))
                    }
                    "soaringCopy.buyAttackTimes" | "soaringCopy.buyAtkNum" => {
                        let cnt = pos_u32(0, 1, "invalid_buy_num")?;
                        push_res!(soaring_copy.buy_attack_times(active_players.get_mut(&uid).unwrap(), cnt, now_ts))
                    }

                    // --- Arena (`arena.*`, `timeMachineArena.*`, `tmArena.*`) ---
                    rpc::ARENA_ENTER | rpc::ARENA_GET_BASE_DATA | rpc::ARENA_GET_ARENA_INFO => Ok(arena.enter_arena_at(&active_players[&uid], now_ts)),
                    rpc::ARENA_GET_RANK_LIST => Ok(arena.get_rank_list()),
                    rpc::ARENA_LEAVE | "tmArena.leaveArena" | "timeMachineArena.leaveArena" => Ok(DtoValue::map([("ret", DtoValue::from("ok"))])),
                    rpc::ARENA_CHALLENGE => {
                        let target_pos = parse_positive_id_arg_or_default(req.args.get(1).or_else(|| req.args.first()), 1);
                        let out = arena.challenge(active_players.get_mut(&uid).unwrap(), target_pos, copy, now_ts);
                        if out.is_ok() {
                            active_daily_task.record_progress(uid, 3, 1, 1);
                        }
                        out.map(|(ret, sp, pp)| {
                            client_pushes.extend(sp);
                            peer_pushes.extend(pp);
                            ret
                        })
                    }
                    rpc::ARENA_QUICK_CHALLENGE | "tmArena.quickChallenge" | rpc::ARENA_SWEEP | "tmArena.sweep" => {
                        let is_quick = matches!(m, rpc::ARENA_QUICK_CHALLENGE | "tmArena.quickChallenge");
                        let my_pos = arena.ensure_registered(&active_players[&uid]);
                        let a0 = id_u32(0, 1);
                        let (target_pos, count) = if is_quick {
                            if req.args.len() >= 3 || (a0 == my_pos && req.args.len() == 2) {
                                (id_u32(1, 1), 1u32)
                            } else if req.args.len() == 2 {
                                (a0, pos_u32(1, 1, "invalid_sweep_count")?)
                            } else {
                                (a0, 1u32)
                            }
                        } else if a0 == my_pos && req.args.len() >= 2 {
                            (id_u32(1, 1), pos_u32(2, 5, "invalid_sweep_count")?)
                        } else {
                            (a0, pos_u32(1, 5, "invalid_sweep_count")?)
                        };
                        let out = arena.sweep(active_players.get_mut(&uid).unwrap(), target_pos, count, now_ts);
                        if let Ok((ref ret, _)) = out {
                            let actual = ret.get("rounds").and_then(DtoValue::as_array).and_then(|a| u32::try_from(a.len()).ok()).unwrap_or(1).max(1);
                            active_daily_task.record_progress(uid, 3, actual, 1);
                        }
                        push_res!(out)
                    }
                    rpc::ARENA_BUY_TIMES
                    | "arena.buyAtkNum"
                    | "arena.buyAddedChallenge"
                    | "tmArena.buyChallengeTimes"
                    | "tmArena.buyAtkNum"
                    | "tmArena.buyAddedChallenge" => {
                        let cnt = pos_u32(0, 1, "invalid_buy_num")?;
                        push_res!(arena.buy_atk_num(active_players.get_mut(&uid).unwrap(), cnt, now_ts))
                    }
                    rpc::ARENA_FETCH_REWARD
                    | "arena.receiveRankReward"
                    | "arena.sendRankReward"
                    | "tmArena.fetchReward"
                    | "tmArena.receiveRankReward"
                    | "tmArena.sendRankReward" => push_res!(arena.receive_rank_reward(active_players.get_mut(&uid).unwrap(), now_ts)),
                    "arena.refreshPlayerList" | "tmArena.refreshPlayerList" => Ok(arena.refresh_player_list(&active_players[&uid])),
                    "arena.clearFightCd" | "tmArena.clearFightCd" => Ok(DtoValue::map([("ret", DtoValue::from("ok")), ("my_fightCD", DtoValue::from(0u32))])),
                    rpc::ARENA_FETCH_NUM_REWARD | "tmArena.fetchChallengeNumReward" => {
                        let rid = pos_u32(0, 1, "invalid_reward_id")?;
                        push_res!(arena.fetch_challenge_num_reward(active_players.get_mut(&uid).unwrap(), rid, now_ts))
                    }
                    "timeMachineArena.getInfo"
                    | "timeMachineArena.getArenaInfo"
                    | "timeMachineArena.getBaseData"
                    | "timeMachineArena.enterArena"
                    | "tmArena.getInfo"
                    | "tmArena.getArenaInfo"
                    | "tmArena.getBaseData"
                    | "tmArena.enterArena" => Ok(arena.tm_get_info_with_time(&active_players[&uid], now_ts)),
                    "timeMachineArena.enter" | "tmArena.enter" => {
                        let _ = arena.ensure_registered(&active_players[&uid]);
                        Ok(DtoValue::from("ok"))
                    }
                    "timeMachineArena.leave" | "tmArena.leave" => Ok(DtoValue::from("ok")),
                    "timeMachineArena.match" | "tmArena.match" => Ok(arena.tm_match(&active_players[&uid], false, now_ts)),
                    "timeMachineArena.refreshMatchPlayer" | "tmArena.refreshMatchPlayer" => Ok(arena.tm_match(&active_players[&uid], true, now_ts)),
                    "timeMachineArena.attackMatchPlayer" | "tmArena.attackMatchPlayer" => {
                        let target_pid = dto_to_key_string(req.args.get(1).or_else(|| req.args.first()));
                        let snapshot = active_players.clone();
                        push_res!(arena.tm_attack_match_player(active_players.get_mut(&uid).unwrap(), &target_pid, &snapshot, copy, now_ts))
                    }
                    "timeMachineArena.challengeWinner" | "tmArena.challengeWinner" => {
                        let target_pid = dto_to_key_string(req.args.get(1).or_else(|| req.args.first()));
                        let snapshot = active_players.clone();
                        let out = arena.tm_challenge_winner(active_players.get_mut(&uid).unwrap(), &target_pid, &snapshot, copy, now_ts);
                        if let Ok((ref ret, _)) = out {
                            if ret.get("err").and_then(DtoValue::as_str) == Some("ok") {
                                active_daily_task.record_progress(uid, 3, 1, 1);
                            }
                        }
                        push_res!(out)
                    }
                    "timeMachineArena.getDefendRank" | "tmArena.getDefendRank" => Ok(arena.tm_get_defend_rank(&active_players[&uid], active_players)),
                    "timeMachineArena.getRankHistory" | "tmArena.getRankHistory" => Ok(arena.tm_get_rank_history(uid, now_ts)),
                    "timeMachineArena.recRankReward" | "tmArena.recRankReward" => {
                        let day = nonneg_u64(0, 0, "invalid_activity_day")?;
                        push_res!(arena.tm_rec_rank_reward(active_players.get_mut(&uid).unwrap(), day, now_ts))
                    }
                    "timeMachineArena.challenge" | "tmArena.challenge" => {
                        let out = arena.tm_challenge(active_players.get_mut(&uid).unwrap(), copy, now_ts);
                        if out.is_ok() {
                            active_daily_task.record_progress(uid, 3, 1, 1);
                        }
                        push_res!(out)
                    }
                    "timeMachineArena.recTodayReward" | "tmArena.recTodayReward" => push_res!(arena.tm_rec_today_reward(active_players.get_mut(&uid).unwrap(), now_ts)),
                    "timeMachineArena.recChallengeReward" | "tmArena.recChallengeReward" => push_res!(arena.tm_rec_challenge_reward(active_players.get_mut(&uid).unwrap(), now_ts)),

                    // --- Time Machine Progress, TreasureBox, HeroBook, CrossGuildWar, WorldChampion ---
                    "progress.getInfo" => Ok(tm_progress.get_info(&active_players[&uid], copy.max_tm_copy_stage_id(uid), tm_dota_tower.max_normal_layer(uid))),
                    "progress.receiveReward" => {
                        let id = pos_u32(0, 0, "invalid_reward_id")?;
                        let (mc, md) = (copy.max_tm_copy_stage_id(uid), tm_dota_tower.max_normal_layer(uid));
                        push_res!(tm_progress.receive_reward(active_players.get_mut(&uid).unwrap(), mc, md, id, now_ts))
                    }
                    "timeMachineTreasureBox.getInfo" => Ok(tm_treasure_box.get_info(uid)),
                    "timeMachineTreasureBox.openBox" => {
                        let (box_id, explicit_count) = (pos_u32(0, 1, "invalid_box_id")?, parse_optional_positive_dto_u32(req.args.get(1), "invalid_open_count")?);
                        push_res!(tm_treasure_box.open_box(active_players.get_mut(&uid).unwrap(), box_id, explicit_count, now_ts))
                    }
                    "timeMachineTreasureBox.boxLevelUp" => tm_treasure_box.box_level_up(uid, pos_u32(0, 1, "invalid_box_id")?),
                    "heroBook.getInfo" => Ok(hero_book.get_info(&active_players[&uid])),
                    "heroBook.activate" => {
                        let htid = pos_u32(0, 0, "invalid_hero_id")?;
                        push_res!(hero_book.activate(active_players.get_mut(&uid).ok_or("user_not_found")?, htid, now_ts))
                    }
                    "crossGuildWar.getTaskInfo" => Ok(super_map_tasks.get_task_info(uid)),
                    "crossGuildWar.login" => Ok(DtoValue::map([
                        ("ret", DtoValue::from("ok")),
                        ("uid", DtoValue::from(uid)),
                        ("server_id", DtoValue::from(active_players[&uid].server_id.as_str())),
                    ])),
                    "crossGuildWar.userEnter" => push_tup!(super_map.user_enter(&active_players[&uid], active_players, now_ts)),
                    "crossGuildWar.userLeave" => Ok(super_map.user_leave(uid)),
                    "crossGuildWar.justPlay" => push_tup!(super_map.just_play(uid, now_ts)),
                    "crossGuildWar.preMarch" => Ok(super_map.pre_march(uid, pos_u32(0, 100_301, "invalid_target")?)),
                    "crossGuildWar.march" => push_tup!(super_map.march(uid, pos_u32(0, 100_301, "invalid_target")?, now_ts)),
                    "crossGuildWar.marchSpeedUp" => push_tup!(super_map.march_speed_up(uid, now_ts)),
                    "crossGuildWar.reborn" => push_tup!(super_map.reborn(uid, now_ts)),
                    "crossGuildWar.revive" => push_tup!(super_map.revive(uid, now_ts)),
                    "crossGuildWar.challenge" => {
                        let target_uid = nonneg_u64(0, 0, "invalid_target_uid")?;
                        push_tup!(super_map.challenge(active_players.get_mut(&uid).unwrap(), target_uid, copy, now_ts))
                    }
                    "crossGuildWar.register" => Ok(super_map.register(&active_players[&uid])),
                    "crossGuildWar.getProceedInfo" => Ok(super_map.get_proceed_info(uid, now_ts)),
                    "crossGuildWar.receivePorceed" | "crossGuildWar.receiveProceed" => {
                        push_res!(super_map.receive_proceed(active_players.get_mut(&uid).unwrap(), now_ts))
                    }
                    "crossGuildWar.getGuildRankList" => Ok(super_map.get_guild_rank_list(&active_players[&uid], active_players)),
                    "crossGuildWar.getPersonalRankList" => Ok(super_map.get_personal_rank_list(&active_players[&uid], active_players)),
                    "crossGuildWar.getPromoted" => Ok(super_map.get_promoted(&active_players[&uid], active_players)),
                    "crossGuildWar.getJointMemberList" => {
                        let gid = parse_optional_nonneg_dto_u64(req.args.get(1).or_else(|| req.args.first()), "invalid_guild_id")?.unwrap_or(0);
                        Ok(super_map.get_joint_member_list(gid, &active_players[&uid], active_players))
                    }
                    "crossGuildWar.getGuildBattleLog" | "crossGuildWar.GetGuildBattleLog" => Ok(super_map.get_guild_battle_log(&active_players[&uid], active_players)),
                    "crossGuildWar.receiveGuildGift" => {
                        let (prod_id, gift_idx) = (pos_u32(0, 1, "invalid_product_id")?, nonneg_u32(1, 1, "invalid_gift_idx")?);
                        push_res!(super_map.receive_guild_gift(active_players.get_mut(&uid).unwrap(), prod_id, gift_idx, now_ts))
                    }
                    "worldChampion.getInfo" | "worldChampion.getPageInfo" => Ok(DtoValue::map([
                        ("ret", DtoValue::from("ok")),
                        ("stage", DtoValue::from(1u32)),
                        ("round", DtoValue::from(1u32)),
                        ("rank", DtoValue::from(1u32)),
                        ("score", DtoValue::from(1000u32)),
                        ("win_num", DtoValue::from(0u32)),
                        ("atk_num", DtoValue::from(5u32)),
                        ("buy_num", DtoValue::from(0u32)),
                        ("end_time", DtoValue::from(now_ts.saturating_add(7 * 86_400))),
                        ("va_info", DtoValue::Map(BTreeMap::new())),
                        ("list", DtoValue::Array(Vec::new())),
                    ])),
                    "worldChampion.getPromotionInfo"
                    | "worldChampion.getPromotionReport"
                    | "worldChampion.getTempleInfo"
                    | "worldChampion.getAuditionRecord"
                    | "worldChampion.getBattleDataOfUser"
                    | "worldChampion.getBattleRecordByRecordId"
                    | "worldChampion.getFightForceRank" => Ok(DtoValue::map([
                        ("ret", DtoValue::from("ok")),
                        ("list", DtoValue::Array(Vec::new())),
                        ("rank_list", DtoValue::Array(Vec::new())),
                    ])),
                    "worldChampion.challenge" | "worldChampion.userAttack" => Ok(DtoValue::map([
                        ("ret", DtoValue::from("ok")),
                        ("result", DtoValue::from("win")),
                        ("challenge_time", DtoValue::from(now_ts)),
                    ])),
                    "worldChampion.support" | "worldChampion.doPraise" | "worldChampion.updateFightInfo" => Ok(DtoValue::from("ok")),
                    "praise.doPraise" | "praise.doPraiseFPFF" | "praise.doPraiseWFF" => {
                        let player = active_players.get_mut(&uid).ok_or("player_missing")?;
                        client_pushes.extend(grant_rewards_to_player(player, &[RewardEntry::Copper(50_000)], now_ts)?);
                        Ok(DtoValue::from("ok"))
                    }
                    "dota.sweepNormalByAssistant" | "dota.sweepEliteByAssistant" | "purgatory.sweepByAssistant" => {
                        let player = active_players.get_mut(&uid).ok_or("player_missing")?;
                        let mode = match m {
                            "dota.sweepEliteByAssistant" => 1u32,
                            "purgatory.sweepByAssistant" => 2u32,
                            _ => 0u32,
                        };
                        let sweep_num = req.args.last().and_then(DtoValue::as_u32).unwrap_or(1).clamp(1, 20);
                        let tower = if is_tm { tm_dota_tower } else { dota_tower };
                        let mut completed = 0u32;
                        for _ in 0..sweep_num {
                            let Ok((_, pushes)) = tower.sweep(player, mode, now_ts) else { break };
                            completed += 1;
                            client_pushes.extend(pushes);
                        }
                        if completed == 0 {
                            return Err("nothing_to_sweep");
                        }
                        let reward_dto: Vec<DtoValue> = [
                            RewardEntry::Copper(60_000i64 * i64::from(completed)),
                            RewardEntry::TowerCoin(500u64 * u64::from(completed)),
                        ]
                        .into_iter()
                        .map(RewardEntry::to_triplet_dto)
                        .collect();
                        Ok(DtoValue::map([("reward", DtoValue::Array(reward_dto)), ("sweep_num", DtoValue::from(completed))]))
                    }

                    // --- Cross-Server Guild ---
                    "crossGuild.getGuildList" | "crossGuild.getGuildListByName" => {
                        let offset = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0) as usize;
                        let limit = req.args.get(1).and_then(DtoValue::as_u64).unwrap_or(10) as usize;
                        let q = (m == "crossGuild.getGuildListByName").then(|| dto_to_key_string(req.args.get(2)));
                        Ok(cross_guild.get_guild_list(uid, offset, limit, q.as_deref(), active_players))
                    }
                    "crossGuild.applyGuild" | "guild.applyGuild" => Ok(cross_guild.apply_guild(&active_players[&uid], nonneg_u64(0, 0, "invalid_guild_id")?, now_ts)),
                    "crossGuild.cancelApply" | "guild.cancelApply" => Ok(cross_guild.cancel_apply(uid, nonneg_u64(0, 0, "invalid_guild_id")?)),
                    "crossGuild.createGuild" | "guild.createGuild" => {
                        let name = dto_to_key_string(req.args.first());
                        let res = cross_guild.create_guild(active_players.get_mut(&uid).unwrap(), &name, now_ts);
                        res.map(|(ret, pushes)| {
                            cross_guild.sync_players(active_players);
                            client_pushes.extend(pushes);
                            ret
                        })
                    }
                    "crossGuild.getGuildInfo" => Ok(cross_guild.get_guild_info(uid, active_players, now_ts)),
                    "crossGuild.getMemberInfo" => {
                        let target_sid = req.args.first().and_then(DtoValue::as_u32);
                        let target_pid = dto_to_key_string(req.args.get(1));
                        Ok(cross_guild.get_member_info(uid, target_sid, (!target_pid.is_empty()).then_some(target_pid.as_str()), active_players, now_ts))
                    }
                    "crossGuild.getGuildApplyList" | "guild.getGuildApplyList" => {
                        let offset = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0) as usize;
                        let limit = req.args.get(1).and_then(DtoValue::as_u64).unwrap_or(10) as usize;
                        Ok(cross_guild.get_guild_apply_list(uid, offset, limit))
                    }
                    "crossGuild.getMemberList" => {
                        let offset = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0) as usize;
                        let limit = req.args.get(1).and_then(DtoValue::as_u64).unwrap_or(25) as usize;
                        Ok(cross_guild.get_member_list(uid, offset, limit, active_players, now_ts))
                    }
                    "crossGuild.getDynamicList" | "guild.getDynamicList" => Ok(cross_guild.get_dynamic_list(uid)),
                    "crossGuild.sign" => push_res!(cross_guild.sign(active_players.get_mut(&uid).unwrap(), now_ts)),
                    "crossGuild.quitGuild" => {
                        let mut caller = active_players[&uid].clone();
                        let ret = cross_guild.quit_guild(&mut caller, active_players, now_ts);
                        if let Some(slot) = active_players.get_mut(&uid) {
                            *slot = caller;
                        }
                        cross_guild.sync_players(active_players);
                        Ok(ret)
                    }
                    "crossGuild.dismiss" => {
                        let ret = cross_guild.dismiss(uid, active_players, now_ts);
                        cross_guild.sync_players(active_players);
                        Ok(ret)
                    }
                    "crossGuild.agreeApply" => {
                        let qid = dto_to_key_string(req.args.first()).parse::<u64>().unwrap_or(0);
                        let (ret, pushes) = cross_guild.agree_apply(uid, qid, active_players, now_ts);
                        cross_guild.sync_players(active_players);
                        peer_pushes.extend(pushes);
                        Ok(ret)
                    }
                    "crossGuild.refuseApply" => Ok(cross_guild.refuse_apply(uid, dto_to_key_string(req.args.first()).parse::<u64>().unwrap_or(0))),
                    "crossGuild.refuseAllApply" => Ok(cross_guild.refuse_all_apply(uid)),
                    "crossGuild.kickMember" => {
                        let (sid, pid) = (nonneg_u32(0, 0, "invalid_server_id")?, dto_to_key_string(req.args.get(1)));
                        let (ret, pushes) = cross_guild.kick_member(uid, sid, &pid, active_players, now_ts);
                        cross_guild.sync_players(active_players);
                        peer_pushes.extend(pushes);
                        Ok(ret)
                    }
                    "crossGuild.setMemberType" => {
                        let (sid, pid, nt) = (nonneg_u32(0, 0, "invalid_server_id")?, dto_to_key_string(req.args.get(1)), pos_u32(2, 3, "invalid_member_type")?);
                        Ok(cross_guild.set_member_type(uid, sid, &pid, nt, now_ts))
                    }
                    "crossGuild.transPresident" => {
                        let (sid, pid) = (nonneg_u32(0, 0, "invalid_server_id")?, dto_to_key_string(req.args.get(1)));
                        Ok(cross_guild.trans_president(uid, sid, &pid, now_ts))
                    }
                    "crossGuild.impeach" => Ok(cross_guild.impeach(uid, now_ts)),
                    "crossGuild.modifyPost" => Ok(cross_guild.modify_post(uid, &dto_to_key_string(req.args.first()))),
                    "crossGuild.modifySlogan" => Ok(cross_guild.modify_slogan(uid, &dto_to_key_string(req.args.first()))),
                    "crossGuild.modifyName" => {
                        let (new_name, password) = (dto_to_key_string(req.args.first()), dto_to_key_string(req.args.get(1)));
                        let (ret, pushes) = cross_guild.modify_name(active_players.get_mut(&uid).unwrap(), &new_name, &password, now_ts);
                        cross_guild.sync_players(active_players);
                        client_pushes.extend(pushes);
                        Ok(ret)
                    }
                    "crossGuild.modifyPassWd" => Ok(cross_guild.modify_pass_wd(uid, &dto_to_key_string(req.args.first()), &dto_to_key_string(req.args.get(1)))),
                    "crossGuild.modifyQQ" => Ok(cross_guild.modify_qq(uid, &dto_to_key_string(req.args.first()))),
                    "crossGuild.modifyIcon" => {
                        let ret = cross_guild.modify_icon(uid, pos_u32(0, 1, "invalid_icon_id")?);
                        cross_guild.sync_players(active_players);
                        Ok(ret)
                    }
                    "crossGuild.contribute" => {
                        let bt = pos_u32(0, 1, "invalid_build_type")?;
                        push_res!(cross_guild.contribute(active_players.get_mut(&uid).unwrap(), bt, now_ts))
                    }
                    "crossGuild.getReward" => {
                        let bt = pos_u32(0, 1, "invalid_box_id")?;
                        push_res!(cross_guild.get_reward(active_players.get_mut(&uid).unwrap(), bt, now_ts))
                    }
                    "crossGuildNameActivity.getInfo" => Ok(cross_guild.get_name_activity_info(uid, now_ts)),
                    "crossGuildNameActivity.recReward" | "cGCBBoss.getBaseInfo" | "CGCBBoss.getBaseInfo" => Ok(DtoValue::from("close")),
                    "crossGuildTech.getInfo" => Ok(cross_guild.get_tech_info(uid)),
                    "crossGuildTech.levelUp" => Ok(cross_guild.tech_level_up(uid, pos_u32(0, 1, "invalid_tech_id")?)),

                    // --- Sign, SuperCheckin, Online, DailyTask, MainTask, Achievements, EatChicken & FindBack ---
                    rpc::SIGN_GET_INFO | "sign.getSignInfo" | "sign.getNormalInfo" => {
                        Ok(active_sign_online.get_sign_info_with_recharge(uid, active_players.get(&uid).map_or(0, |p| p.gold_recharge_accum_all), now_ts))
                    }
                    rpc::SIGN_TODAY | rpc::SIGN_GAIN_NORMAL => push_res!(active_sign_online.sign_today(active_players.get_mut(&uid).unwrap(), now_ts)),
                    rpc::SIGN_GAIN_ACC => {
                        let days = pos_u32(0, 1, "invalid_sign_days")?;
                        push_res!(active_sign_online.gain_acc_sign_reward(active_players.get_mut(&uid).unwrap(), days, now_ts))
                    }
                    rpc::SIGN_GAIN_VIP => {
                        let vip = pos_u32(0, 1, "invalid_vip_level")?;
                        push_res!(active_sign_online.gain_vip_sign_reward(active_players.get_mut(&uid).unwrap(), vip, now_ts))
                    }
                    rpc::SIGN_GAIN_RECHARGE => {
                        let tier = pos_u32(0, 1, "invalid_recharge_sign_tier")?;
                        push_res!(active_sign_online.gain_recharge_sign_reward(active_players.get_mut(&uid).unwrap(), tier, now_ts))
                    }
                    rpc::SUPER_CHECKIN_GET_INFO | "superSign.getInfo" => Ok(active_sign_online.get_super_checkin_info(uid, now_ts)),
                    rpc::SUPER_CHECKIN_SIGN | "superSign.sign" => {
                        let day = pos_u32(0, (((now_ts / 86_400) % 30) + 1) as u32, "invalid_day")?;
                        push_res!(active_sign_online.super_checkin_sign(active_players.get_mut(&uid).unwrap(), day, now_ts))
                    }
                    rpc::SUPER_CHECKIN_FETCH | "superSign.receiveAccReward" | "superCheckin.fetch" | "superCheckin.gainReward" => {
                        push_res!(active_sign_online.super_checkin_fetch_reward(active_players.get_mut(&uid).unwrap(), now_ts))
                    }
                    rpc::ONLINE_GET_INFO | rpc::OPEN_ONLINE_GET_INFO | "online.getOnlineInfo" => Ok(active_sign_online.get_online_info(&active_players[&uid])),
                    rpc::ONLINE_FETCH | rpc::OPEN_ONLINE_RECEIVE | "online.fetchOnlineReward" | "online.recv" => {
                        let tier = pos_u32(0, 1, "invalid_online_tier")?;
                        push_res!(active_sign_online.fetch_online_reward(active_players.get_mut(&uid).unwrap(), tier, now_ts))
                    }
                    "dailytask.getInfo" | "dailytask.getDailyTaskInfo" => Ok(active_daily_task.get_info(&active_players[&uid])),
                    "dailytask.receiveTask" | "dailytask.complete" | "dailytask.getTaskPrize" => {
                        let tid = pos_u32(0, 1, "invalid_task_id")?;
                        push_res!(active_daily_task.receive_task(active_players.get_mut(&uid).unwrap(), tid, now_ts))
                    }
                    "dailytask.receiveActivePoint" | "dailytask.fetchReward" | "dailytask.receiveActivePrize" => {
                        let sc = pos_u32(0, 20, "invalid_active_score")?;
                        push_res!(active_daily_task.receive_active_point(active_players.get_mut(&uid).unwrap(), sc, now_ts))
                    }
                    "dailytask.receiveAllTask" | "dailytask.oneKeyReceive" => push_res!(active_daily_task.receive_all_task(active_players.get_mut(&uid).unwrap(), now_ts)),
                    "task.getAllTask" | "task.getAllMainTasks" | "task.getInfo" => Ok(active_daily_task.get_all_main_tasks(uid)),
                    "task.completeMainTask" | "task.complete" => {
                        let tid = pos_u32(0, 1, "invalid_task_id")?;
                        push_res!(active_daily_task.complete_main_task(active_players.get_mut(&uid).unwrap(), tid, now_ts))
                    }
                    "achievements.getShowAchievements" | "achievements.getInfo" => Ok(active_achievements.get_show_achievements(uid)),
                    "achievements.getPointRewardInfo" | "achievements.getShowAchievementsPointReward" => Ok(active_achievements.get_point_reward_info(uid)),
                    "achievements.receiveAchievementPrize" | "achievements.receivePrize" | "achievements.fetchPrize" => {
                        let aid = pos_u32(0, 1, "invalid_achievement_id")?;
                        push_res!(active_achievements.receive_achievement_prize(active_players.get_mut(&uid).unwrap(), aid, now_ts))
                    }
                    "achievements.receiveAchievementPointPrize" | "achievements.receivePointPrize" => {
                        let bid = pos_u32(0, 1, "invalid_box_id")?;
                        push_res!(active_achievements.receive_achievement_point_prize(active_players.get_mut(&uid).unwrap(), bid, now_ts))
                    }
                    "eatChicken.getInfo" => Ok(active_eat_chicken.get_info(uid, now_ts)),
                    "eatChicken.eat" | "eatChicken.eatChicken" => push_res!(active_eat_chicken.eat_chicken(active_players.get_mut(&uid).unwrap(), now_ts)),
                    "recoverReward.getInfo" => Ok(active_find_back.get_info(&active_players[&uid], now_ts)),
                    "recoverReward.recover" => {
                        let (rt, id) = (pos_u32(0, 1, "invalid_recover_type")?, pos_u32(1, 0, "invalid_recover_id")?);
                        push_res!(active_find_back.recover(active_players.get_mut(&uid).unwrap(), rt, id, now_ts))
                    }
                    "recoverReward.recoverAll" => {
                        let (rt, ids) = (pos_u32(0, 1, "invalid_recover_type")?, dto_to_u32_vec(req.args.get(1)));
                        push_res!(active_find_back.recover_all(active_players.get_mut(&uid).unwrap(), rt, &ids, now_ts))
                    }
                    rpc::ACTIVITY_GET_CONF => Ok(events_db.build_activity_conf_dto(now_ts)),

                    _ => Err("unsupported_method"),
                }
            })()
        };

        if is_tm {
            if res.is_ok() && !matches!(req.method.as_str(), "tmHeroBook.getInfo" | "heroBook.getInfo") {
                if let Some(notify_pkt) = active_players.get(&uid).and_then(|p| hero_book.collect_newly_unlockable_push(p, now_ts)) {
                    client_pushes.push(notify_pkt);
                }
            }
            for pkt in &mut client_pushes {
                rewrite_push_for_tm(pkt);
            }
            if wire_is_tm {
                for (_, pkt) in &mut peer_pushes {
                    rewrite_push_for_tm(pkt);
                }
            }
        }

        let response = match res {
            Ok(ret) => RpcResponse::ok(req, ret, now_ts),
            Err(code) => RpcResponse::error(req, code, now_ts),
        };
        DispatchOutcome { response, client_pushes, peer_pushes }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn mk_req(method: &str, args: Vec<DtoValue>) -> RpcRequest {
        RpcRequest::new(method, args, 1)
    }

    #[test]
    fn engine_isolates_mainline_and_tm_players_raffle_shop_and_tasks() {
        let mut engine = GameplayEngine::new(12_345);
        let uid = 10_001u64;
        let now_ts = 1_780_000_000u64;

        let mut main_p = PlayerState::new(uid, "MainHero", 1);
        main_p.level = 120;
        main_p.gold = 80_000;
        main_p.copper = 5_000_000;
        engine.register_player(main_p);

        let mut tm_p = PlayerState::new_tm(uid, "MainHero", 1);
        tm_p.level = 1;
        tm_p.gold = 10_000;
        tm_p.copper = 200_000;
        engine.register_player(tm_p);

        assert_eq!(engine.players[&uid].level, 120);
        assert_eq!(engine.tm_players[&uid].level, 1);

        // TM multi-raffle spends TM gold and advances TM raffle + TM daily task ONLY
        let tm_draw = engine.dispatch_in_realm(
            uid,
            true,
            &mk_req("tmRaffle.multiRaffle", vec![DtoValue::from(2u32)]),
            now_ts,
        );
        assert_eq!(tm_draw.response.err, "ok");
        assert_eq!(engine.players[&uid].gold, 80_000, "Mainline gold must stay untouched");
        assert!(engine.tm_players[&uid].gold < 10_000, "TM gold must be spent");
        assert!(tm_draw.client_pushes.iter().all(|p| p.callback_name != "user.updateUser"));

        let main_raffle_info = engine.dispatch_in_realm(
            uid,
            false,
            &mk_req("raffle.getInfo", vec![]),
            now_ts,
        );
        let tm_raffle_info = engine.dispatch_in_realm(
            uid,
            true,
            &mk_req("tmRaffle.getInfo", vec![]),
            now_ts,
        );
        assert_ne!(
            main_raffle_info.response.ret,
            tm_raffle_info.response.ret,
            "Mainline and TM raffle pity/state must be strictly isolated"
        );

        let main_dt = engine.dispatch_in_realm(
            uid,
            false,
            &mk_req("dailytask.getInfo", vec![]),
            now_ts,
        );
        let tm_dt = engine.dispatch_in_realm(
            uid,
            true,
            &mk_req("tmDailytask.getInfo", vec![]),
            now_ts,
        );
        assert_ne!(
            main_dt.response.ret,
            tm_dt.response.ret,
            "Mainline and TM daily task progress must be strictly isolated"
        );
    }

    #[test]
    fn dota_pass_elite_and_purgatory_respect_is_win_false_and_strict_routes_resolve() {
        let mut engine = GameplayEngine::new(99);
        let uid = 10_002u64;
        let now_ts = 1_780_000_000u64;
        let mut p = PlayerState::new(uid, "TowerTester", 1);
        p.level = 120;
        p.gold = 50_000;
        engine.register_player(p);

        // Advance normal layer 1 so elite/purgatory can be tested, then pass is_win = false to passElite
        let _ = engine.dispatch(uid, &mk_req("dota.attack", vec![DtoValue::from(1u32)]), now_ts);
        let _ = engine.dispatch(uid, &mk_req("dota.pass", vec![DtoValue::from(1u32), DtoValue::from(true)]), now_ts);
        let gold_before = engine.players[&uid].gold;
        let tower_before = engine.players[&uid].tower_num;

        let no_pending = engine.dispatch(
            uid,
            &mk_req("dota.passElite", vec![DtoValue::from(1u32), DtoValue::from(true)]),
            now_ts,
        );
        assert_eq!(no_pending.response.err, "no_pending_battle");

        let _ = engine.dispatch(uid, &mk_req("dota.attackElite", vec![DtoValue::from(1u32)]), now_ts);
        let elite_lose = engine.dispatch(
            uid,
            &mk_req("dota.passElite", vec![DtoValue::from(1u32), DtoValue::from(false)]),
            now_ts,
        );
        assert_eq!(elite_lose.response.err, "ok");
        assert_eq!(engine.players[&uid].gold, gold_before);
        assert_eq!(engine.players[&uid].tower_num, tower_before, "failed dota.passElite must not award tower coins");
        assert_eq!(engine.dota_tower.get_info(uid).get("elite_max_layer").and_then(DtoValue::as_u32), Some(0));

        let _ = engine.dispatch(uid, &mk_req("purgatory.attack", vec![DtoValue::from(1u32)]), now_ts);
        let purg_lose = engine.dispatch(
            uid,
            &mk_req("purgatory.pass", vec![DtoValue::from(1u32), DtoValue::from(false)]),
            now_ts,
        );
        assert_eq!(purg_lose.response.err, "ok");
        assert_eq!(engine.dota_tower.get_info(uid).get("purgatory_max_layer").and_then(DtoValue::as_u32), Some(0));

        // Verify strict-rpc routes do not return `unsupported_method`
        for (m, args) in [
            ("copy_daily.oneKeySweep", vec![]),
            ("tmCopyDaily.oneKeySweep", vec![]),
            ("devilCopy.quickAttack", vec![DtoValue::from(1u32)]),
            ("soaringCopy.quickAttack", vec![DtoValue::from(1u32)]),
        ] {
            let out = engine.dispatch(uid, &mk_req(m, args), now_ts);
            assert_ne!(out.response.err, "unsupported_method", "route {m} must be wired");
        }
    }
}
