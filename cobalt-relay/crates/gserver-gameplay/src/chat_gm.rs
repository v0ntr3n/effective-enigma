use std::collections::{BTreeMap, VecDeque};

use crate::mail::{MailAndRewardCenter, RewardEntry};
use crate::player::{BagState, PlayerState};
use crate::protocol::{encode_amf3, push, DtoValue, PushPacket};
use crate::town::TownRoomManager;

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub enum ChatChannel {
    World = 1,
    System = 2,
    Guild = 3,
    CrossGuild = 4,
    Private = 5,
    CrossTeam = 8,
    TimeMachine = 10,
    Country = 11,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ChatMsgType {
    Normal = 1,
    Voice = 3,
    BattleReport = 4,
    RedEnvelope = 5,
}

impl ChatMsgType {
    pub fn from_i64(v: i64) -> Self {
        match v {
            3 => Self::Voice,
            4 => Self::BattleReport,
            5 => Self::RedEnvelope,
            _ => Self::Normal,
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ChatErrorCode {
    Succ = 10000,
    Offline = 10001,
    BlackName = 10002,
    NoTeam = 10003,
    NotOpen = 10004,
    Illegal = 10100,
    NoName = 10111,
    Ban = 11111,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum GmCommand {
    Help,
    Gold(i64),
    Recharge(u64),
    Silver(i64),
    Vip(u32),
    Level(u32),
    Item { tid: u32, qty: u32 },
    Hero { htid: u32 },
    Mail { tid: u32, qty: u32 },
    Heal,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum GmParseError {
    NotAGmCommand,
    UnknownCommand(String),
    MissingArg(&'static str),
    InvalidNumber(&'static str),
}

pub fn parse_gm_command(input: &str) -> Result<GmCommand, GmParseError> {
    let trimmed = input.trim();
    if !trimmed.starts_with('/') {
        return Err(GmParseError::NotAGmCommand);
    }
    let mut parts = trimmed[1..].split_whitespace();
    let Some(cmd_raw) = parts.next() else {
        return Err(GmParseError::UnknownCommand(String::new()));
    };
    fn req_arg<'a>(
        it: &mut std::str::SplitWhitespace<'a>,
        usage: &'static str,
    ) -> Result<&'a str, GmParseError> {
        it.next().ok_or(GmParseError::MissingArg(usage))
    }
    let cmd = cmd_raw.to_ascii_lowercase();
    match cmd.as_str() {
        "help" | "h" | "?" => Ok(GmCommand::Help),
        "gold" => Ok(GmCommand::Gold(
            req_arg(&mut parts, "/gold <amt>")?
                .parse()
                .map_err(|_| GmParseError::InvalidNumber("gold amount"))?,
        )),
        "recharge" => {
            let nb: u64 = req_arg(&mut parts, "/recharge <nb>")?
                .parse()
                .map_err(|_| GmParseError::InvalidNumber("recharge nb"))?;
            if nb == 0 {
                Err(GmParseError::InvalidNumber("recharge nb must be >= 1"))
            } else {
                Ok(GmCommand::Recharge(nb))
            }
        }
        "silver" | "copper" => Ok(GmCommand::Silver(
            req_arg(&mut parts, "/silver <amt>")?
                .parse()
                .map_err(|_| GmParseError::InvalidNumber("silver amount"))?,
        )),
        "vip" => Ok(GmCommand::Vip(
            req_arg(&mut parts, "/vip <lvl>")?
                .parse::<u32>()
                .map_err(|_| GmParseError::InvalidNumber("vip level"))?
                .min(18),
        )),
        "level" | "lv" => {
            let lvl: u32 = req_arg(&mut parts, "/level <lvl>")?
                .parse()
                .map_err(|_| GmParseError::InvalidNumber("player level"))?;
            if lvl == 0 {
                Err(GmParseError::InvalidNumber("level must be >= 1"))
            } else {
                Ok(GmCommand::Level(lvl.min(200)))
            }
        }
        "item" => {
            let tid: u32 = req_arg(&mut parts, "/item <tid> <qty>")?
                .parse()
                .map_err(|_| GmParseError::InvalidNumber("item tid"))?;
            let qty: u32 = parts
                .next()
                .unwrap_or("1")
                .parse()
                .map_err(|_| GmParseError::InvalidNumber("item qty"))?;
            if qty == 0 {
                Err(GmParseError::InvalidNumber("item qty must be >= 1"))
            } else {
                Ok(GmCommand::Item { tid, qty })
            }
        }
        "hero" => Ok(GmCommand::Hero {
            htid: req_arg(&mut parts, "/hero <htid>")?
                .parse()
                .map_err(|_| GmParseError::InvalidNumber("hero htid"))?,
        }),
        "mail" => {
            let tid = parts.next().map_or(Ok(16012), |s| {
                s.parse()
                    .map_err(|_| GmParseError::InvalidNumber("mail item tid"))
            })?;
            let qty = parts.next().map_or(Ok(10u32), |s| {
                s.parse()
                    .map_err(|_| GmParseError::InvalidNumber("mail item qty"))
            })?;
            Ok(GmCommand::Mail {
                tid,
                qty: qty.max(1),
            })
        }
        "heal" => Ok(GmCommand::Heal),
        _ => Err(GmParseError::UnknownCommand(cmd)),
    }
}

#[derive(Debug, Clone)]
pub struct GmExecutionResult {
    pub summary: String,
    pub client_pushes: Vec<PushPacket>,
    pub town_broadcasts: Vec<(u64, PushPacket)>,
}

fn gm_feedback_push(msg: &str, player: &PlayerState, now_ts: u64) -> PushPacket {
    PushPacket::new(
        push::CHAT_GET_MSG,
        build_chat_push_dto(
            ChatChannel::Private,
            ChatMsgType::Normal,
            msg,
            0,
            "[GM]",
            1,
            99,
            15,
            6,
            0,
            &player.uname,
            player.quality,
            now_ts,
        ),
        now_ts,
    )
}

pub fn execute_gm_command(
    cmd: GmCommand,
    player: &mut PlayerState,
    mail_center: &mut MailAndRewardCenter,
    town_mgr: &mut TownRoomManager,
    now_ts: u64,
) -> Result<GmExecutionResult, &'static str> {
    if !player.gm_enabled {
        return Err("gm_permission_denied");
    }
    let (mut client_pushes, mut town_broadcasts) = (Vec::new(), Vec::new());
    let summary = match cmd {
        GmCommand::Help => "GM Commands: /help | /gold <amt> | /recharge <nb> | /silver <amt> | /vip <0..16> | /level <1..200> | /item <tid> <qty> | /hero <htid> | /mail [tid] [qty] | /heal | /event [list|reroll|day +3|open|close|reset]".into(),
        GmCommand::Gold(delta) => {
            player.gold = player.gold.saturating_add(delta).max(0);
            client_pushes.push(PlayerState::build_user_update_push([("gold", DtoValue::from(player.gold))], now_ts));
            format!("[GM] Gold updated -> {}", player.gold)
        }
        GmCommand::Recharge(nb) => {
            let prev_vip = player.vip;
            player.record_recharge_nb(nb);
            client_pushes.push(PlayerState::build_user_update_push(
                [
                    ("gold", DtoValue::from(player.gold)),
                    ("vip", DtoValue::from(player.vip)),
                    ("vip_exp", DtoValue::from(player.vip_exp)),
                    ("is_recharge", DtoValue::from(u32::from(player.is_recharge))),
                    ("gold_recharge_accum_all", DtoValue::from(player.gold_recharge_accum_all)),
                ],
                now_ts,
            ));
            if player.vip != prev_vip {
                town_broadcasts.extend(town_mgr.sync_player_appearance(player, now_ts));
            }
            format!("[GM] Recharged +{nb} NB -> gold={}, vip={} (vip_exp={}, accum={})", player.gold, player.vip, player.vip_exp, player.gold_recharge_accum_all)
        }
        GmCommand::Silver(delta) => {
            let raw = player.copper.saturating_add(delta).max(0);
            player.copper = raw.min(PlayerState::COPPER_CAP);
            client_pushes.push(PlayerState::build_user_update_push([("copper", DtoValue::from(player.copper))], now_ts));
            if raw > PlayerState::COPPER_CAP {
                client_pushes.push(PushPacket::new(push::USER_COPPER_OVER_MAX, DtoValue::from(1u32), now_ts));
            }
            format!("[GM] Silver/Copper updated -> {}", player.copper)
        }
        GmCommand::Vip(vip_lv) => {
            player.vip = vip_lv;
            player.vip_exp = gserver_player::vip_exp_for_level(vip_lv);
            client_pushes.push(PlayerState::build_user_update_push([("vip", DtoValue::from(player.vip)), ("vip_exp", DtoValue::from(player.vip_exp))], now_ts));
            town_broadcasts.extend(town_mgr.sync_player_appearance(player, now_ts));
            format!("[GM] VIP level set -> VIP {}", player.vip)
        }
        GmCommand::Level(lv) => {
            let min_exp = gserver_data::authentic_exp_curve(1)
                .map(|c| c.total_exp_for_level(lv))
                .or_else(|| gserver_data::exp_curve_by_id(1).map(|c| c.total_exp_for_level(lv)))
                .unwrap_or(0);
            player.level = lv;
            player.exp = min_exp;
            let main_hid = player.protagonist_hid();
            let mut main_hero_dto = None;
            if let Some(h) = player.roster.heroes.get_mut(&main_hid) {
                h.level = lv;
                h.exp = min_exp;
                h.recalculate_stats();
                main_hero_dto = Some((main_hid, h.to_hero_dto()));
            }
            let ff = player.fight_force();
            client_pushes.push(PlayerState::build_user_update_push(
                [
                    ("level", DtoValue::from(lv)),
                    ("exp", DtoValue::from(min_exp)),
                    ("exp_num", DtoValue::from(min_exp)),
                    ("fight_force", DtoValue::from(ff)),
                ],
                now_ts,
            ));
            if let Some((mhid, hdto)) = main_hero_dto {
                client_pushes.push(PushPacket::new(
                    push::HERO_NEW,
                    DtoValue::Map(std::collections::BTreeMap::from([(mhid.to_string(), hdto)])),
                    now_ts,
                ));
            }
            let mut unlocked: std::collections::BTreeSet<u32> = [
                1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 14, 15, 16, 18, 20, 24, 25, 30, 31, 32,
                35, 36, 44, 48, 49, 51, 56, 57, 58, 62, 67, 122, 129, 168, 186, 200, 203, 209,
                220, 221, 237, 239, 242, 244, 246, 247, 249, 250, 251, 252, 253, 254, 256, 262,
            ]
            .into_iter()
            .collect();
            for &(node_id, req_lv, _req_stage) in *gserver_data::FUNCTION_NODE_RULES {
                if req_lv > 0 && req_lv < 999 && lv >= req_lv {
                    unlocked.insert(node_id);
                }
            }
            client_pushes.push(PushPacket::new(
                push::SWITCH_NEW,
                DtoValue::Array(unlocked.into_iter().map(DtoValue::from).collect()),
                now_ts,
            ));
            town_broadcasts.extend(town_mgr.sync_player_appearance(player, now_ts));
            format!("[GM] Level set -> Lv.{lv} (FightForce={ff})")
        }
        GmCommand::Item { tid, qty } => {
            let deltas = player.bag.add_item(tid, qty, now_ts)?;
            if let Some(p) = BagState::build_update_push(&deltas, now_ts) {
                client_pushes.push(p);
            }
            format!("[GM] Added item tid={tid} x{qty} (bag total={})", player.bag.count_by_tid(tid))
        }
        GmCommand::Hero { htid } => {
            let (hero, hero_push) = player.roster.recruit_hero(htid, player.level.max(1), now_ts);
            client_pushes.push(hero_push);
            client_pushes.push(PlayerState::build_user_update_push([("fight_force", DtoValue::from(player.fight_force()))], now_ts));
            town_broadcasts.extend(town_mgr.sync_player_appearance(player, now_ts));
            format!("[GM] Recruited hero htid={htid} -> hid={} (quality={})", hero.hid, hero.quality)
        }
        GmCommand::Mail { tid, qty } => {
            let subject = "GM Gift Delivery";
            let content = format!("GM dispatched item {tid} x{qty} + 500 Gold to your Reward Center.");
            let attachments = vec![RewardEntry::Gold(500), RewardEntry::Item { tid, qty }];
            let (mail, bundle, mail_pushes) = if player.is_tm {
                mail_center.send_tm_system_mail(player.uid, 0, subject, content, attachments, now_ts)
            } else {
                mail_center.send_system_mail(player.uid, 0, subject, content, attachments, now_ts)
            };
            client_pushes.extend(mail_pushes);
            format!("[GM] Sent system mail mid={} & reward rid={}", mail.mid, bundle.map_or(0, |b| b.rid))
        }
        GmCommand::Heal => {
            let healed = player.roster.heal_all();
            (player.execution, player.energy, player.execution_time, player.energy_time) = (player.execution_max, player.energy_max, now_ts, now_ts);
            client_pushes.push(PlayerState::build_user_update_push(
                [
                    ("execution", DtoValue::from(player.execution)),
                    ("execution_time", DtoValue::from(now_ts)),
                    ("energy", DtoValue::from(player.energy)),
                    ("energy_time", DtoValue::from(now_ts)),
                ],
                now_ts,
            ));
            format!("[GM] Healed {healed} injured heroes; restored execution={} & energy={}", player.execution, player.energy)
        }
    };
    client_pushes.push(gm_feedback_push(&summary, player, now_ts));
    Ok(GmExecutionResult {
        summary,
        client_pushes,
        town_broadcasts,
    })
}

#[allow(clippy::too_many_arguments)]
pub fn build_chat_push_dto(
    channel: ChatChannel,
    msg_type: ChatMsgType,
    text: &str,
    uid: u64,
    uname: &str,
    utid: u32,
    level: u32,
    vip: u32,
    quality: u32,
    fight_force: u64,
    to_name: &str,
    to_quality: u32,
    now_ts: u64,
) -> DtoValue {
    DtoValue::map([
        (
            "message",
            DtoValue::map([
                ("channel", DtoValue::from(channel as u32)),
                ("message", DtoValue::from(text)),
                ("type", DtoValue::from(msg_type as u32)),
            ]),
        ),
        (
            "user_info",
            DtoValue::map([
                ("uid", DtoValue::from(uid)),
                ("uname", DtoValue::from(uname)),
                ("utid", DtoValue::from(utid)),
                ("level", DtoValue::from(level)),
                ("vip", DtoValue::from(vip)),
                ("quality", DtoValue::from(quality)),
                ("fight_force", DtoValue::from(fight_force)),
                ("dress_id", DtoValue::from(0u32)),
                ("avatar_id", DtoValue::from(utid)),
                ("title_id", DtoValue::from(0u32)),
                ("guild_name", DtoValue::from("")),
                ("time", DtoValue::from(now_ts)),
                ("toName", DtoValue::from(to_name)),
                ("toQuality", DtoValue::from(to_quality)),
            ]),
        ),
    ])
}

#[derive(Debug, Clone)]
pub struct ChatService {
    pub max_history_per_channel: usize,
    pub max_char_len: usize,
    history: BTreeMap<ChatChannel, VecDeque<Vec<u8>>>,
    personal_history: BTreeMap<u64, VecDeque<Vec<u8>>>,
    main_pop_history: VecDeque<DtoValue>,
    next_pop_id: u64,
}

impl Default for ChatService {
    fn default() -> Self {
        Self::new()
    }
}

impl ChatService {
    pub fn new() -> Self {
        Self {
            max_history_per_channel: 50,
            max_char_len: 120,
            history: BTreeMap::new(),
            personal_history: BTreeMap::new(),
            main_pop_history: VecDeque::new(),
            next_pop_id: 1,
        }
    }

    pub fn send_response_dto(code: ChatErrorCode, filtered_msg: &str, ban_end: u64) -> DtoValue {
        DtoValue::map([
            ("error_code", DtoValue::from(code as u32)),
            ("message", DtoValue::from(filtered_msg)),
            ("ban_end_time", DtoValue::from(ban_end)),
        ])
    }

    pub fn record_main_pop(
        &mut self,
        uname: &str,
        raffle_type: u32,
        hero_htids: &[u32],
        item_tids: &[u32],
        now_ts: u64,
    ) {
        if hero_htids.is_empty() && item_tids.is_empty() {
            return;
        }
        let id = self.next_pop_id;
        self.next_pop_id += 1;
        let mut va_item = BTreeMap::new();
        if !hero_htids.is_empty() {
            va_item.insert(
                "1".into(),
                DtoValue::Array(hero_htids.iter().copied().map(DtoValue::from).collect()),
            );
        }
        if !item_tids.is_empty() {
            va_item.insert(
                "2".into(),
                DtoValue::Array(item_tids.iter().copied().map(DtoValue::from).collect()),
            );
        }
        if self.main_pop_history.len() >= 100 {
            self.main_pop_history.pop_back();
        }
        self.main_pop_history.push_front(DtoValue::map([
            ("id", DtoValue::from(id)),
            ("uname", DtoValue::from(uname)),
            ("time", DtoValue::from(now_ts)),
            ("raffle_type", DtoValue::from(raffle_type)),
            ("va_item", DtoValue::Map(va_item)),
        ]));
    }

    pub fn get_last_main_pop(&self, offset: usize, limit: usize) -> DtoValue {
        let cap = if limit == 0 { 20 } else { limit.min(50) };
        DtoValue::Array(
            self.main_pop_history
                .iter()
                .skip(offset)
                .take(cap)
                .cloned()
                .collect(),
        )
    }

    #[allow(clippy::too_many_arguments)]
    pub fn send_channel_message(
        &mut self,
        channel: ChatChannel,
        msg_type: ChatMsgType,
        raw_text: &str,
        sender: &mut PlayerState,
        all_online_uids: &[u64],
        mail_center: &mut MailAndRewardCenter,
        town_mgr: &mut TownRoomManager,
        now_ts: u64,
    ) -> (DtoValue, Vec<PushPacket>, Vec<(u64, PushPacket)>) {
        if raw_text.trim_start().starts_with('/') && sender.gm_enabled {
            return match parse_gm_command(raw_text) {
                Ok(cmd) => match execute_gm_command(cmd, sender, mail_center, town_mgr, now_ts) {
                    Ok(exec) => (
                        Self::send_response_dto(ChatErrorCode::Succ, &exec.summary, 0),
                        exec.client_pushes,
                        exec.town_broadcasts,
                    ),
                    Err(e) => (
                        Self::send_response_dto(ChatErrorCode::Succ, e, 0),
                        vec![gm_feedback_push(&format!("[GM Error] {e}"), sender, now_ts)],
                        Vec::new(),
                    ),
                },
                Err(pe) => {
                    let msg = format!("[GM Syntax] {pe:?} (try /help)");
                    (
                        Self::send_response_dto(ChatErrorCode::Succ, &msg, 0),
                        vec![gm_feedback_push(&msg, sender, now_ts)],
                        Vec::new(),
                    )
                }
            };
        }

        let fail = |code, ban| {
            (
                Self::send_response_dto(code, "", ban),
                Vec::new(),
                Vec::new(),
            )
        };
        if sender.chat_ban_until > now_ts {
            return fail(ChatErrorCode::Ban, sender.chat_ban_until);
        }
        let text = raw_text.trim();
        if text.is_empty() || text.chars().count() > self.max_char_len {
            return fail(ChatErrorCode::Illegal, 0);
        }
        if channel != ChatChannel::Guild && sender.level < 40 && sender.vip < 2 {
            return fail(ChatErrorCode::NotOpen, 0);
        }
        if channel == ChatChannel::Guild && sender.guild_id == 0 && sender.guild_name.is_empty() {
            return fail(ChatErrorCode::NoTeam, 0);
        }

        let push_dto = build_chat_push_dto(
            channel,
            msg_type,
            text,
            sender.uid,
            &sender.uname,
            sender.utid,
            sender.level,
            sender.vip,
            sender.quality,
            sender.fight_force(),
            "",
            0,
            now_ts,
        );
        let encoded_bytes = encode_amf3(&push_dto);
        let q = self.history.entry(channel).or_default();
        if q.len() >= self.max_history_per_channel {
            q.pop_front();
        }
        q.push_back(encoded_bytes);

        let pkt = PushPacket::new(push::CHAT_GET_MSG, push_dto, now_ts);
        let peers = all_online_uids
            .iter()
            .copied()
            .filter(|&u| u != sender.uid)
            .map(|u| (u, pkt.clone()))
            .collect();
        (
            Self::send_response_dto(ChatErrorCode::Succ, text, 0),
            vec![pkt],
            peers,
        )
    }

    pub fn send_personal_message(
        &mut self,
        sender: &PlayerState,
        target: Option<(&u64, &str, u32)>,
        msg_type: ChatMsgType,
        raw_text: &str,
        now_ts: u64,
    ) -> (DtoValue, Vec<PushPacket>, Vec<(u64, PushPacket)>) {
        let fail = |code, ban| {
            (
                Self::send_response_dto(code, "", ban),
                Vec::new(),
                Vec::new(),
            )
        };
        if sender.chat_ban_until > now_ts {
            return fail(ChatErrorCode::Ban, sender.chat_ban_until);
        }
        if sender.level < 40 && sender.vip < 2 {
            return fail(ChatErrorCode::NotOpen, 0);
        }
        let text = raw_text.trim();
        if text.is_empty() || text.chars().count() > self.max_char_len {
            return fail(ChatErrorCode::Illegal, 0);
        }
        let Some((&target_uid, target_uname, target_quality)) = target else {
            return fail(ChatErrorCode::Offline, 0);
        };

        let dto = build_chat_push_dto(
            ChatChannel::Private,
            msg_type,
            text,
            sender.uid,
            &sender.uname,
            sender.utid,
            sender.level,
            sender.vip,
            sender.quality,
            sender.fight_force(),
            target_uname,
            target_quality,
            now_ts,
        );
        let encoded_bytes = encode_amf3(&dto);
        let max_len = self.max_history_per_channel;
        let mut push_personal = |uid: u64, bytes: Vec<u8>| {
            let q = self.personal_history.entry(uid).or_default();
            if q.len() >= max_len {
                q.pop_front();
            }
            q.push_back(bytes);
        };
        if sender.uid == target_uid {
            push_personal(sender.uid, encoded_bytes);
        } else {
            push_personal(sender.uid, encoded_bytes.clone());
            push_personal(target_uid, encoded_bytes);
        }
        let pkt = PushPacket::new(push::CHAT_GET_MSG, dto, now_ts);
        let peers = if target_uid != sender.uid {
            vec![(target_uid, pkt.clone())]
        } else {
            Vec::new()
        };
        (
            Self::send_response_dto(ChatErrorCode::Succ, text, 0),
            vec![pkt],
            peers,
        )
    }

    pub fn get_channel_last_msgs(&self, channel: ChatChannel) -> DtoValue {
        self.history.get(&channel).map_or_else(
            || DtoValue::Array(Vec::new()),
            |q| DtoValue::Array(q.iter().rev().map(|b| DtoValue::Bytes(b.clone())).collect()),
        )
    }

    pub fn get_personal_last_msgs(&self, uid: u64) -> DtoValue {
        self.personal_history.get(&uid).map_or_else(
            || DtoValue::Array(Vec::new()),
            |q| DtoValue::Array(q.iter().rev().map(|b| DtoValue::Bytes(b.clone())).collect()),
        )
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn tavern_main_pop_marquee_matches_raffle_message_item_lua_schema() {
        let mut chat = ChatService::new();
        assert!(chat.get_last_main_pop(0, 20).as_array().unwrap().is_empty());
        chat.record_main_pop("ChuaCongA", 2, &[401, 201], &[16012], 1_700_000_000);
        let page1 = chat.get_last_main_pop(0, 20);
        let arr = page1.as_array().unwrap();
        assert_eq!(arr.len(), 1);
        let row = &arr[0];
        assert_eq!(
            (
                row.get("uname").and_then(DtoValue::as_str),
                row.get("raffle_type").and_then(DtoValue::as_u32)
            ),
            (Some("ChuaCongA"), Some(2))
        );
        let va_item = row.get("va_item").unwrap();
        assert_eq!(
            va_item.get("1").and_then(DtoValue::as_array).unwrap()[0].as_u32(),
            Some(401)
        );
        assert_eq!(
            va_item.get("1").and_then(DtoValue::as_array).unwrap()[1].as_u32(),
            Some(201)
        );
        assert_eq!(
            va_item.get("2").and_then(DtoValue::as_array).unwrap()[0].as_u32(),
            Some(16012)
        );
        assert!(chat
            .get_last_main_pop(20, 20)
            .as_array()
            .unwrap()
            .is_empty());
    }

    #[test]
    fn gm_gold_silver_and_recharge_saturate_without_wrapping() {
        let mut p = PlayerState::new(7777, "GmSatHero", 1);
        (p.gm_enabled, p.gold, p.copper) = (true, 88_888, 10_050_000);
        let (mut mail, mut town) = (MailAndRewardCenter::new(), TownRoomManager::new());

        let res_gold = execute_gm_command(
            GmCommand::Gold(i64::MAX),
            &mut p,
            &mut mail,
            &mut town,
            1_700_000_000,
        )
        .unwrap();
        assert_eq!(p.gold, i64::MAX);
        assert!(res_gold.summary.contains(&i64::MAX.to_string()));

        let res_silver = execute_gm_command(
            GmCommand::Silver(i64::MAX),
            &mut p,
            &mut mail,
            &mut town,
            1_700_000_001,
        )
        .unwrap();
        assert_eq!(p.copper, PlayerState::COPPER_CAP);
        assert!(res_silver
            .summary
            .contains(&PlayerState::COPPER_CAP.to_string()));

        execute_gm_command(
            GmCommand::Gold(i64::MIN),
            &mut p,
            &mut mail,
            &mut town,
            1_700_000_002,
        )
        .unwrap();
        execute_gm_command(
            GmCommand::Silver(i64::MIN),
            &mut p,
            &mut mail,
            &mut town,
            1_700_000_003,
        )
        .unwrap();
        assert_eq!((p.gold, p.copper), (0, 0));

        p.gold = 500;
        execute_gm_command(
            GmCommand::Recharge(u64::MAX),
            &mut p,
            &mut mail,
            &mut town,
            1_700_000_004,
        )
        .unwrap();
        assert_eq!(p.gold, i64::MAX);
    }

    #[test]
    fn gm_level_updates_protagonist_in_place_even_when_moved_slots_and_preserves_arms() {
        let mut p = PlayerState::new(8888, "ProtagSlot3", 1);
        let (comp, _) = p.roster.recruit_hero_to_bench(102, 10, 1_700_000_000);
        // Move companion to slot 0 and protagonist to slot 2 (0-indexed)
        let protag_hid = p.protagonist_hid();
        p.roster.formation[0] = comp.hid;
        p.roster.formation[2] = protag_hid;
        p.roster
            .heroes
            .get_mut(&protag_hid)
            .unwrap()
            .equip_item(gserver_data::EquippedItemInput {
                item_template_id: 169_101,
                subslot: 1,
                reinforce_level: 10,
                progress_level: 0,
                star_level: 0,
                gem_tids: Vec::new(),
                wash_attrs: Vec::new(),
                ..Default::default()
            });
        let fc_before = p.fight_force();
        let (mut mail, mut town) = (MailAndRewardCenter::new(), TownRoomManager::new());
        execute_gm_command(
            GmCommand::Level(100),
            &mut p,
            &mut mail,
            &mut town,
            1_700_000_010,
        )
        .unwrap();

        assert_eq!(p.level, 100);
        assert_eq!(p.roster.heroes[&protag_hid].level, 100);
        assert_eq!(
            p.roster.heroes[&comp.hid].level, 10,
            "companion in slot 1 must not be leveled by /level"
        );
        assert_eq!(p.roster.formation[0], comp.hid);
        assert_eq!(p.roster.formation[2], protag_hid);
        assert_eq!(
            p.roster.heroes[&protag_hid].equipped_arms.len(),
            1,
            "equipped weapon must be preserved in place"
        );
        assert!(p.fight_force() > fc_before);
    }
}
