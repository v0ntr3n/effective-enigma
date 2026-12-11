//! Unified stateful RPC router (`GameplayEngine`) wiring together Player, Town/ImperialCity,
//! Chat/GM, Mail/Reward Center, Shop/Tavern & Secondary Raffles, PvE Copy/Dungeons/WorldBoss/Rebel,
//! Arena (`arena.*` & `timeMachineArena.*`), and Sign/Online/DailyTask/Achievement/EatChicken modules.

mod daily_credit;
mod daily_rollover;
mod pve_pvp;
mod shop_welfare;
mod social_town;
#[cfg(test)]
mod tests;

use std::collections::BTreeMap;

use crate::battle_copy::{
    AchievementEngine, ArenaEngine, AwakeCopyEngine, BabelTowerEngine, CopyCampaignEngine,
    DailyCopyEngine, DailyTaskEngine, DevilCopyEngine, DiscoverEngine, DotaTowerEngine,
    EatChickenService, FindBackEngine, HeroBookEngine, SignAndOnlineService, SoaringCopyEngine,
    SuperMapEngine, SuperMapTaskEngine, TmProgressEngine, TmTreasureBoxEngine,
    WorldBossAndRebelEngine,
};
use crate::chat_gm::ChatService;
use crate::cross_guild::CrossGuildEngine;
use crate::festival_conf::EventScheduleDb;
use crate::mail::MailAndRewardCenter;
use crate::player::PlayerState;
use crate::protocol::{DtoValue, PushPacket, RpcRequest, RpcResponse};
use crate::shop_pub::{
    ActivityDiscountShopEngine, BabelTowerShopEngine, SecondaryRaffleHub, ShopEngine,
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
    pub tm_arena: ArenaEngine,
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
    pub tm_hero_book: HeroBookEngine,
    pub super_map_tasks: SuperMapTaskEngine,
    pub super_map: SuperMapEngine,
    pub cross_guild: CrossGuildEngine,
    pub events_db: EventScheduleDb,
    pub bound_tcp_port: u16,
}

impl Default for GameplayEngine {
    fn default() -> Self {
        Self::new(0x564E_5347_325F_3351)
    }
}

pub fn rewrite_push_for_tm(pkt: &mut PushPacket) {
    let cb = pkt.callback_name.as_str();
    let mapped: Option<&'static str> = match cb {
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
        "sc.achievements.getNewAchievement_player_title" => {
            Some("sc.tmAchievements.getNewAchievement_player_title")
        }
        "re.crossGuild.boxProgress" => Some("tmRe.crossGuild.boxProgress"),
        "re.crossGuild.CGWScoreEnough" => Some("tmRe.crossGuild.CGWScoreEnough"),
        "sc.switch.newSwitch" => Some("sc.tmSwitch.newSwitch"),
        "re.user.copperOverMax" => Some("tmRe.user.copperOverMax"),
        "town.addPlayer" => Some("tmTown.addPlayer"),
        "town.delPlayer" => Some("tmTown.delPlayer"),
        "town.move" => Some("tmTown.move"),
        _ => None,
    };
    if let Some(target) = mapped {
        pkt.callback_name.clear();
        pkt.callback_name.push_str(target);
        return;
    }
    if cb.starts_with("guildWar.") {
        pkt.callback_name.replace_range(0..1, "tmG");
    } else if cb.starts_with("re.crossGuild.")
        || cb.starts_with("re.crossGuildWar.")
        || cb.starts_with("re.crossGuildCopy.")
    {
        pkt.callback_name.replace_range(3..4, "tmC");
    }
}

fn normalize_gameplay_method(method: &str) -> (std::borrow::Cow<'_, str>, bool) {
    use std::borrow::Cow;
    if let Some(rest) = method
        .strip_prefix("timeMachineCopy_daily.")
        .or_else(|| method.strip_prefix("tmCopyDaily."))
    {
        return (Cow::Owned(format!("copy_daily.{rest}")), true);
    }
    if method.starts_with("timeMachine")
        || matches!(
            method,
            "tmChat.sendCrossGuild" | "tmChat.getCrossGuildLastMsgs"
        )
        || [
            "tmMail.",
            "tmReward.",
            "tmArena.",
            "traderShop.",
            "ployGift.",
        ]
        .iter()
        .any(|p| method.starts_with(p))
    {
        return (Cow::Borrowed(method), true);
    }
    if let Some(rest) = method.strip_prefix("tm") {
        let mut chars = rest.chars();
        if let Some(first) = chars.next().filter(char::is_ascii_uppercase) {
            let mut norm = String::with_capacity(rest.len());
            norm.push(first.to_ascii_lowercase());
            norm.push_str(chars.as_str());
            return (Cow::Owned(norm), true);
        }
    }
    (Cow::Borrowed(method), false)
}

pub(super) fn dto_to_key_string(val: Option<&DtoValue>) -> String {
    match val {
        Some(DtoValue::Str(s)) => s.clone(),
        Some(DtoValue::Int(n)) => n.to_string(),
        Some(DtoValue::Float(f)) => (*f as i64).to_string(),
        _ => String::new(),
    }
}

pub(super) fn dto_to_u32_vec(val: Option<&DtoValue>) -> Vec<u32> {
    match val {
        Some(DtoValue::Array(arr)) => arr.iter().filter_map(DtoValue::as_u32).collect(),
        Some(DtoValue::Map(m)) => m.values().filter_map(DtoValue::as_u32).collect(),
        _ => Vec::new(),
    }
}

fn parse_dto_opt_i64(
    val: Option<&DtoValue>,
    err_code: &'static str,
) -> Result<Option<i64>, &'static str> {
    let Some(v) = val else { return Ok(None) };
    if matches!(v, DtoValue::Null) {
        return Ok(None);
    }
    let parsed = match v {
        DtoValue::Int(n) => Some(*n),
        DtoValue::Float(d)
            if d.is_finite()
                && d.fract() == 0.0
                && *d >= (i64::MIN as f64)
                && *d < (i64::MAX as f64)
                && (*d as i64 as f64) == *d =>
        {
            Some(*d as i64)
        }
        DtoValue::Str(s) => s.trim().parse::<i64>().ok(),
        _ => None,
    };
    parsed.map(Some).ok_or(err_code)
}

pub(crate) fn parse_optional_positive_dto_u32(
    val: Option<&DtoValue>,
    err_code: &'static str,
) -> Result<Option<u32>, &'static str> {
    match parse_dto_opt_i64(val, err_code)? {
        None => Ok(None),
        Some(n) if n > 0 => u32::try_from(n).map(Some).map_err(|_| err_code),
        _ => Err(err_code),
    }
}

pub(crate) fn parse_optional_nonneg_dto_u32(
    val: Option<&DtoValue>,
    err_code: &'static str,
) -> Result<Option<u32>, &'static str> {
    match parse_dto_opt_i64(val, err_code)? {
        None => Ok(None),
        Some(n) if n >= 0 => u32::try_from(n).map(Some).map_err(|_| err_code),
        _ => Err(err_code),
    }
}

pub(crate) fn parse_optional_positive_dto_u64(
    val: Option<&DtoValue>,
    err_code: &'static str,
) -> Result<Option<u64>, &'static str> {
    match parse_dto_opt_i64(val, err_code)? {
        None => Ok(None),
        Some(n) if n > 0 => Ok(Some(n as u64)),
        _ => Err(err_code),
    }
}

pub(crate) fn parse_optional_nonneg_dto_u64(
    val: Option<&DtoValue>,
    err_code: &'static str,
) -> Result<Option<u64>, &'static str> {
    match parse_dto_opt_i64(val, err_code)? {
        None => Ok(None),
        Some(n) if n >= 0 => Ok(Some(n as u64)),
        _ => Err(err_code),
    }
}

pub(super) fn parse_positive_id_arg_or_default(val: Option<&DtoValue>, default: u32) -> u32 {
    match val {
        None => default,
        Some(v) => parse_optional_positive_dto_u32(Some(v), "")
            .ok()
            .flatten()
            .unwrap_or(0),
    }
}

pub(super) fn parse_nonneg_u32_or_default(val: Option<&DtoValue>, default: u32) -> u32 {
    match val {
        None => default,
        Some(v) => match parse_dto_opt_i64(Some(v), "") {
            Ok(Some(n)) if n >= 0 => u32::try_from(n).unwrap_or(u32::MAX),
            _ => u32::MAX,
        },
    }
}

pub(super) fn clamp_i32_arg(val: Option<&DtoValue>) -> Option<i32> {
    val.and_then(DtoValue::as_i64)
        .map(|v| v.clamp(i64::from(i32::MIN), i64::from(i32::MAX)) as i32)
}

#[inline]
pub(super) fn req_pos_u32(
    req: &RpcRequest,
    i: usize,
    def: u32,
    err: &'static str,
) -> Result<u32, &'static str> {
    parse_optional_positive_dto_u32(req.args.get(i), err).map(|o| o.unwrap_or(def))
}

#[inline]
pub(super) fn req_nonneg_u32(
    req: &RpcRequest,
    i: usize,
    def: u32,
    err: &'static str,
) -> Result<u32, &'static str> {
    parse_optional_nonneg_dto_u32(req.args.get(i), err).map(|o| o.unwrap_or(def))
}

#[inline]
pub(super) fn req_pos_u64(
    req: &RpcRequest,
    i: usize,
    def: u64,
    err: &'static str,
) -> Result<u64, &'static str> {
    parse_optional_positive_dto_u64(req.args.get(i), err).map(|o| o.unwrap_or(def))
}

#[inline]
pub(super) fn req_nonneg_u64(
    req: &RpcRequest,
    i: usize,
    def: u64,
    err: &'static str,
) -> Result<u64, &'static str> {
    parse_optional_nonneg_dto_u64(req.args.get(i), err).map(|o| o.unwrap_or(def))
}

#[inline]
pub(super) fn req_id_u32(req: &RpcRequest, i: usize, def: u32) -> u32 {
    parse_positive_id_arg_or_default(req.args.get(i), def)
}

#[inline]
pub(super) fn push_res(
    out: Result<(DtoValue, Vec<PushPacket>), &'static str>,
    client_pushes: &mut Vec<PushPacket>,
) -> Result<DtoValue, &'static str> {
    out.map(|(ret, p)| {
        client_pushes.extend(p);
        ret
    })
}

#[inline]
pub(super) fn push_tup(
    out: (DtoValue, Vec<PushPacket>),
    client_pushes: &mut Vec<PushPacket>,
) -> Result<DtoValue, &'static str> {
    let (ret, p) = out;
    client_pushes.extend(p);
    Ok(ret)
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
            tm_arena: ArenaEngine::new(),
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
            tm_hero_book: HeroBookEngine::new(),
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
        if is_tm {
            &self.tm_players
        } else {
            &self.players
        }
    }

    #[inline]
    pub fn players_map_mut(&mut self, is_tm: bool) -> &mut BTreeMap<u64, PlayerState> {
        if is_tm {
            &mut self.tm_players
        } else {
            &mut self.players
        }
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
        let (norm_method, wire_is_tm) = normalize_gameplay_method(&req.method);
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
        self.dispatch_in_realm_normalized(uid, auto_tm, req, &norm_method, wire_is_tm, now_ts)
    }

    pub fn dispatch_in_realm(
        &mut self,
        uid: u64,
        session_tm_realm: bool,
        req: &RpcRequest,
        now_ts: u64,
    ) -> DispatchOutcome {
        let (norm_method, wire_is_tm) = normalize_gameplay_method(&req.method);
        self.dispatch_in_realm_normalized(
            uid,
            session_tm_realm,
            req,
            &norm_method,
            wire_is_tm,
            now_ts,
        )
    }

    fn dispatch_in_realm_normalized(
        &mut self,
        uid: u64,
        session_tm_realm: bool,
        req: &RpcRequest,
        m: &str,
        wire_is_tm: bool,
        now_ts: u64,
    ) -> DispatchOutcome {
        let use_tm_realm = session_tm_realm;
        if let Some(player) = self.players_map_mut(use_tm_realm).get_mut(&uid) {
            player.tick_stamina_recovery(now_ts);
        } else {
            return DispatchOutcome {
                response: RpcResponse::error(
                    req,
                    if use_tm_realm {
                        "tm_user_not_created"
                    } else {
                        "user_not_found"
                    },
                    now_ts,
                ),
                client_pushes: Vec::new(),
                peer_pushes: Vec::new(),
            };
        }

        let is_tm = use_tm_realm || wire_is_tm;
        if is_tm {
            self.tm_daily_task.ensure_day(uid, now_ts);
        } else {
            self.daily_task.ensure_day(uid, now_ts);
        }
        let mut client_pushes = Vec::new();
        let mut peer_pushes = Vec::new();

        let res = self
            .try_dispatch_shop_welfare(uid, use_tm_realm, is_tm, req, m, now_ts, &mut client_pushes)
            .or_else(|| {
                self.try_dispatch_social_town(
                    uid,
                    use_tm_realm,
                    is_tm,
                    req,
                    m,
                    now_ts,
                    &mut client_pushes,
                    &mut peer_pushes,
                )
            })
            .or_else(|| {
                self.try_dispatch_pve_pvp(
                    uid,
                    use_tm_realm,
                    is_tm,
                    req,
                    m,
                    now_ts,
                    &mut client_pushes,
                    &mut peer_pushes,
                )
            })
            .unwrap_or(Err("unsupported_method"));

        if is_tm {
            if res.is_ok()
                && !matches!(
                    req.method.as_str(),
                    "tmHeroBook.getInfo" | "heroBook.getInfo"
                )
            {
                let notify_pkt = {
                    let active_players = if use_tm_realm {
                        &self.tm_players
                    } else {
                        &self.players
                    };
                    let active_book = if use_tm_realm {
                        &mut self.tm_hero_book
                    } else {
                        &mut self.hero_book
                    };
                    active_players
                        .get(&uid)
                        .and_then(|p| active_book.collect_newly_unlockable_push(p, now_ts))
                };
                if let Some(pkt) = notify_pkt {
                    client_pushes.push(pkt);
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
        DispatchOutcome {
            response,
            client_pushes,
            peer_pushes,
        }
    }
}
