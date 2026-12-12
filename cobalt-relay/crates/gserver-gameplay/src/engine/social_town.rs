use std::collections::BTreeMap;

use crate::chat_gm::{build_chat_push_dto, ChatChannel, ChatErrorCode, ChatMsgType, ChatService};
use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::PlayerState;
use crate::protocol::{push, rpc, DtoValue, PushPacket, RpcRequest};
use crate::town::TownRoomManager;

use super::daily_credit::credit_daily_tasks as dt;
use super::{
    clamp_i32_arg, dto_to_key_string, parse_optional_nonneg_dto_u64, push_res, push_tup,
    req_nonneg_u32, req_nonneg_u64, req_pos_u32, GameplayEngine,
};

pub(super) fn build_player_other_formation_dto(other: &PlayerState) -> DtoValue {
    let empty_subslots = |count: u8| -> DtoValue {
        DtoValue::Map(
            (1..=count)
                .map(|sub| (sub.to_string(), DtoValue::Map(BTreeMap::new())))
                .collect(),
        )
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
    let utid = if (1..=2).contains(&other.utid) {
        other.utid
    } else {
        1
    };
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
    pub(super) fn try_dispatch_social_town(
        &mut self,
        uid: u64,
        use_tm_realm: bool,
        is_tm: bool,
        req: &RpcRequest,
        m: &str,
        now_ts: u64,
        client_pushes: &mut Vec<PushPacket>,
        peer_pushes: &mut Vec<(u64, PushPacket)>,
    ) -> Option<Result<DtoValue, &'static str>> {
        let bound_tcp_port = self.bound_tcp_port;
        let Self {
            players,
            tm_players,
            town,
            chat,
            mail_center,
            raffle,
            tm_raffle,
            copy,
            super_map_tasks,
            super_map,
            cross_guild,
            daily_task,
            tm_daily_task,
            events_db,
            ..
        } = self;
        let active_players = if use_tm_realm { tm_players } else { players };
        let active_raffle = if use_tm_realm { tm_raffle } else { raffle };
        let active_daily_task = if use_tm_realm {
            tm_daily_task
        } else {
            daily_task
        };

        let out: Result<Option<DtoValue>, &'static str> = (|| {
            let ret: Result<DtoValue, &'static str> = match m {
                // --- User, Bag, Hero & Formation ---
                rpc::USER_GET_USER => Ok(active_players[&uid].to_user_dto()),
                rpc::BAG_INFO => Ok(active_players[&uid].bag.to_bag_info_dto()),
                rpc::HERO_GET_ALL => Ok(active_players[&uid].roster.to_all_heroes_dto()),
                rpc::FORMATION_GET_POSITION_INFO => {
                    Ok(active_players[&uid].roster.to_formation_position_info_dto())
                }

                // --- Town, City, RoyalCity, ImperialCity & Castle ---
                rpc::CITY_ENTER => {
                    let town_id = req_pos_u32(req, 0, 1, "invalid_town_id")?;
                    town.enter_town(
                        &active_players[&uid],
                        town_id,
                        clamp_i32_arg(req.args.get(1)),
                        clamp_i32_arg(req.args.get(2)),
                        now_ts,
                    )
                    .map(|(ret, b)| {
                        peer_pushes.extend(b);
                        ret
                    })
                }
                rpc::CITY_ENTER_SHADOW_INFO => Ok(town.enter_shadow_info(
                    &active_players[&uid],
                    req_pos_u32(req, 0, 1, "invalid_town_id")?,
                )),
                rpc::ROYALCITY_ENTER | "royalcity.enter" => town
                    .enter_town(
                        &active_players[&uid],
                        999,
                        clamp_i32_arg(req.args.first()),
                        clamp_i32_arg(req.args.get(1)),
                        now_ts,
                    )
                    .map(|(ret, b)| {
                        peer_pushes.extend(b);
                        ret
                    }),
                rpc::IMPERIALCITY_HOST
                | "imperialcity.getEnterInfo"
                | "crossGuildWar.getHostInfo" => Ok(TownRoomManager::imperial_city_host_dto(
                    "127.0.0.1",
                    bound_tcp_port,
                    &req.token,
                )),
                rpc::IMPERIALCITY_LOGIN => Ok(TownRoomManager::imperial_city_login_dto(
                    uid,
                    &active_players[&uid].server_id,
                )),
                rpc::CITY_LEAVE | rpc::ROYALCITY_LEAVE | "royalcity.leave" => {
                    let (ret, b) = town.leave_town(uid, now_ts);
                    peer_pushes.extend(b);
                    Ok(ret)
                }
                rpc::CITY_GET_ENTER_LIST => Ok(town.get_enter_list(uid)),
                rpc::TOWN_MOVE | rpc::ROYALCITY_MOVE | "royalcity.move" => {
                    let (raw_x, raw_y) = match req.args.get(1) {
                        Some(DtoValue::Array(arr)) if arr.len() >= 2 => (
                            arr[0].as_i64().unwrap_or(100),
                            arr[1].as_i64().unwrap_or(100),
                        ),
                        Some(DtoValue::Map(map)) => (
                            map.get("x")
                                .or_else(|| map.get("1"))
                                .and_then(DtoValue::as_i64)
                                .unwrap_or(100),
                            map.get("y")
                                .or_else(|| map.get("2"))
                                .and_then(DtoValue::as_i64)
                                .unwrap_or(100),
                        ),
                        _ => (
                            req.args.first().and_then(DtoValue::as_i64).unwrap_or(100),
                            req.args.get(1).and_then(DtoValue::as_i64).unwrap_or(100),
                        ),
                    };
                    let x = raw_x.clamp(i64::from(i32::MIN), i64::from(i32::MAX)) as i32;
                    let y = raw_y.clamp(i64::from(i32::MIN), i64::from(i32::MAX)) as i32;
                    town.move_player(uid, x, y, now_ts).map(|(ret, b)| {
                        peer_pushes.extend(b);
                        ret
                    })
                }
                rpc::CASTLE_GET_INFO
                | rpc::HALL_GET_INFO
                | rpc::MARKET_GET_INFO
                | rpc::WORKSHOP_GET_INFO
                | rpc::SMITHY_GET_INFO => Ok(TownRoomManager::castle_building_info_dto(m)),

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
                    let msg_type = req
                        .args
                        .first()
                        .and_then(DtoValue::as_i64)
                        .map_or(ChatMsgType::Normal, ChatMsgType::from_i64);
                    let text = req
                        .args
                        .get(1)
                        .and_then(DtoValue::as_str)
                        .or_else(|| req.args.first().and_then(DtoValue::as_str))
                        .unwrap_or("");
                    let mut sender = active_players.remove(&uid).ok_or("user_not_found")?;
                    let trimmed = text.trim();
                    if sender.gm_enabled
                        && (trimmed.eq_ignore_ascii_case("/event")
                            || trimmed.to_ascii_lowercase().starts_with("/event "))
                    {
                        let summary = events_db
                            .handle_gm_command(trimmed.get(6..).unwrap_or("").trim(), now_ts);
                        let gm_push = PushPacket::new(
                            push::CHAT_GET_MSG,
                            build_chat_push_dto(
                                ChatChannel::Private,
                                ChatMsgType::Normal,
                                &summary,
                                0,
                                "[GM]",
                                1,
                                99,
                                15,
                                6,
                                0,
                                &sender.uname,
                                sender.quality,
                                now_ts,
                            ),
                            now_ts,
                        );
                        let ret = ChatService::send_response_dto(ChatErrorCode::Succ, &summary, 0);
                        active_players.insert(uid, sender);
                        client_pushes.push(gm_push);
                        Ok(ret)
                    } else if sender.gm_enabled && trimmed.starts_with('/') {
                        let (ret, sp, pp) = chat.send_channel_message(
                            channel,
                            msg_type,
                            text,
                            &mut sender,
                            &[],
                            mail_center,
                            town,
                            now_ts,
                        );
                        active_players.insert(uid, sender);
                        client_pushes.extend(sp);
                        peer_pushes.extend(pp);
                        Ok(ret)
                    } else {
                        let online_uids: Vec<u64> = if channel == ChatChannel::Guild {
                            if sender.guild_id > 0 {
                                let gid = sender.guild_id;
                                active_players
                                    .iter()
                                    .filter_map(|(&u, p)| (p.guild_id == gid).then_some(u))
                                    .collect()
                            } else if !sender.guild_name.is_empty() {
                                let gname = sender.guild_name.as_str();
                                active_players
                                    .iter()
                                    .filter_map(|(&u, p)| (p.guild_name == gname).then_some(u))
                                    .collect()
                            } else {
                                Vec::new()
                            }
                        } else {
                            active_players.keys().copied().collect()
                        };
                        let (ret, sp, pp) = chat.send_channel_message(
                            channel,
                            msg_type,
                            text,
                            &mut sender,
                            &online_uids,
                            mail_center,
                            town,
                            now_ts,
                        );
                        active_players.insert(uid, sender);
                        client_pushes.extend(sp);
                        peer_pushes.extend(pp);
                        Ok(ret)
                    }
                }
                rpc::CHAT_SEND_PERSONAL => {
                    let target_name = req.args.first().and_then(DtoValue::as_str).unwrap_or("");
                    let msg_type = req
                        .args
                        .get(1)
                        .and_then(DtoValue::as_i64)
                        .map_or(ChatMsgType::Normal, ChatMsgType::from_i64);
                    let text = req.args.get(2).and_then(DtoValue::as_str).unwrap_or("");
                    if text.trim_start().starts_with('/')
                        && active_players.get(&uid).is_some_and(|p| p.gm_enabled)
                    {
                        let mut sender = active_players.remove(&uid).ok_or("user_not_found")?;
                        let (ret, sp, pp) = chat.send_channel_message(
                            ChatChannel::Private,
                            msg_type,
                            text,
                            &mut sender,
                            &[],
                            mail_center,
                            town,
                            now_ts,
                        );
                        active_players.insert(uid, sender);
                        client_pushes.extend(sp);
                        peer_pushes.extend(pp);
                        Ok(ret)
                    } else {
                        let target_lookup = active_players
                            .values()
                            .find(|p| p.uname == target_name)
                            .map(|p| (p.uid, p.uname.clone(), p.quality));
                        let target_ref = target_lookup
                            .as_ref()
                            .map(|(tuid, tname, tq)| (tuid, tname.as_str(), *tq));
                        let (ret, sp, pp) = chat.send_personal_message(
                            &active_players[&uid],
                            target_ref,
                            msg_type,
                            text,
                            now_ts,
                        );
                        client_pushes.extend(sp);
                        peer_pushes.extend(pp);
                        Ok(ret)
                    }
                }
                rpc::CHAT_GET_WORLD_LAST => Ok(chat.get_channel_last_msgs(ChatChannel::World)),
                rpc::CHAT_GET_GUILD_LAST => Ok(chat.get_channel_last_msgs(ChatChannel::Guild)),
                rpc::CHAT_GET_CROSS_GUILD_LAST => {
                    Ok(chat.get_channel_last_msgs(ChatChannel::CrossGuild))
                }
                rpc::CHAT_GET_CROSS_TEAM_LAST => {
                    Ok(chat.get_channel_last_msgs(ChatChannel::CrossTeam))
                }
                rpc::CHAT_GET_COUNTRY_LAST => Ok(chat.get_channel_last_msgs(ChatChannel::Country)),
                rpc::TM_CHAT_GET_CROSS_GUILD_LAST => {
                    Ok(chat.get_channel_last_msgs(ChatChannel::TimeMachine))
                }
                rpc::CHAT_GET_PERSONAL_LAST => Ok(chat.get_personal_last_msgs(uid)),
                rpc::CHAT_GET_LAST_MAIN_POP => {
                    let offset = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0) as usize;
                    let limit = req.args.get(1).and_then(DtoValue::as_u64).unwrap_or(20) as usize;
                    let raffle_pop = active_raffle.get_last_main_pop(offset, limit);
                    Ok(if raffle_pop.as_array().is_some_and(|a| !a.is_empty()) {
                        raffle_pop
                    } else {
                        chat.get_last_main_pop(offset, limit)
                    })
                }

                // --- Mail & Reward Center ---
                rpc::MAIL_GET_LIST | "mail.getMailList" => Ok(mail_center.get_mail_list(uid)),
                "mail.getMailDetail" | "tmMail.getMailDetail" => {
                    let mid = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0);
                    let is_tm_mail = m.starts_with("tm");
                    let found = mail_center
                        .read_mail_detail(uid, mid, is_tm_mail)
                        .unwrap_or_else(|| {
                            DtoValue::map([
                                ("mid", DtoValue::from(mid)),
                                ("content", DtoValue::from("")),
                            ])
                        });
                    Ok(found)
                }
                "tmMail.getMailBoxList" | "tmMail.getMailList" => {
                    Ok(mail_center.get_tm_mail_list(uid))
                }
                rpc::MAIL_READ_ALL => Ok(mail_center.read_all_mail(uid)),
                "tmMail.readAllMail" => Ok(mail_center.read_all_tm_mail(uid)),
                rpc::MAIL_SEND | "tmMail.sendMail" => {
                    let target_uid = req.args.first().and_then(DtoValue::as_u64).unwrap_or(uid);
                    let subject = req.args.get(1).and_then(DtoValue::as_str).unwrap_or("Mail");
                    let content = req.args.get(2).and_then(DtoValue::as_str).unwrap_or("");
                    let (ret, pkt) = if m == "tmMail.sendMail" {
                        mail_center.send_tm_player_mail(
                            &active_players[&uid],
                            target_uid,
                            subject,
                            content,
                            now_ts,
                        )
                    } else {
                        mail_center.send_player_mail(
                            &active_players[&uid],
                            target_uid,
                            subject,
                            content,
                            now_ts,
                        )
                    };
                    if target_uid == uid {
                        client_pushes.push(pkt);
                    } else {
                        peer_pushes.push((target_uid, pkt));
                    }
                    Ok(ret)
                }
                rpc::MAIL_DRAW_ITEMS | "mail.fetchItem" => {
                    let mid = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0);
                    push_res(
                        mail_center.draw_mail_items(
                            active_players.get_mut(&uid).unwrap(),
                            mid,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "tmMail.drawMailItems" | "tmMail.fetchItem" => {
                    let mid = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0);
                    let player = active_players.get_mut(&uid).ok_or("user_not_found")?;
                    let out = mail_center
                        .draw_tm_mail_items(player, mid, now_ts)
                        .or_else(|e| {
                            if !use_tm_realm && e == "mail_items_not_found" {
                                mail_center.draw_mail_items(player, mid, now_ts)
                            } else {
                                Err(e)
                            }
                        });
                    push_res(out, client_pushes)
                }
                rpc::MAIL_DRAW_ALL_ITEMS | "mail.fetchAllItems" => push_res(
                    mail_center.draw_all_mail_items(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),
                "tmMail.drawAllMailItems" | "tmMail.fetchAllItems" => push_res(
                    mail_center
                        .draw_tm_all_mail_items(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),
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
                    push_res(
                        mail_center.receive_reward(
                            active_players.get_mut(&uid).unwrap(),
                            rid,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "tmReward.receiveReward" => {
                    let rid = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0);
                    push_res(
                        mail_center.receive_tm_by_rid_arr(
                            active_players.get_mut(&uid).unwrap(),
                            &[rid],
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                rpc::REWARD_RECEIVE_BY_RID_ARR | "tmReward.receiveByRidArr" => {
                    let rids: Vec<u64> = req
                        .args
                        .first()
                        .and_then(DtoValue::as_array)
                        .map(|arr| arr.iter().filter_map(DtoValue::as_u64).collect())
                        .unwrap_or_default();
                    let player = active_players.get_mut(&uid).ok_or("user_not_found")?;
                    let out = if m == "tmReward.receiveByRidArr" {
                        mail_center
                            .receive_tm_by_rid_arr(player, &rids, now_ts)
                            .or_else(|e| {
                                if !use_tm_realm {
                                    mail_center.receive_by_rid_arr(player, &rids, now_ts)
                                } else {
                                    Err(e)
                                }
                            })
                    } else {
                        mail_center.receive_by_rid_arr(player, &rids, now_ts)
                    };
                    push_res(out, client_pushes)
                }
                rpc::REWARD_GIFT_BY_CODE | "tmReward.giftByCode" => {
                    let code = req.args.first().and_then(DtoValue::as_str).unwrap_or("");
                    push_res(
                        mail_center.redeem_gift_code(
                            active_players.get_mut(&uid).unwrap(),
                            code,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }

                // --- CrossGuildWar / SuperMap, WorldChampion & Praise ---
                "crossGuildWar.getTaskInfo" => Ok(super_map_tasks.get_task_info(uid)),
                "crossGuildWar.login" => Ok(DtoValue::map([
                    ("ret", DtoValue::from("ok")),
                    ("uid", DtoValue::from(uid)),
                    (
                        "server_id",
                        DtoValue::from(active_players[&uid].server_id.as_str()),
                    ),
                ])),
                "crossGuildWar.userEnter" => push_tup(
                    super_map.user_enter(&active_players[&uid], active_players, now_ts),
                    client_pushes,
                ),
                "crossGuildWar.userLeave" => Ok(super_map.user_leave(uid)),
                "crossGuildWar.justPlay" => {
                    push_tup(super_map.just_play(uid, now_ts), client_pushes)
                }
                "crossGuildWar.preMarch" => {
                    Ok(super_map.pre_march(uid, req_pos_u32(req, 0, 100_301, "invalid_target")?))
                }
                "crossGuildWar.march" => push_tup(
                    super_map.march(uid, req_pos_u32(req, 0, 100_301, "invalid_target")?, now_ts),
                    client_pushes,
                ),
                "crossGuildWar.marchSpeedUp" => {
                    push_tup(super_map.march_speed_up(uid, now_ts), client_pushes)
                }
                "crossGuildWar.reborn" => push_tup(super_map.reborn(uid, now_ts), client_pushes),
                "crossGuildWar.revive" => push_tup(super_map.revive(uid, now_ts), client_pushes),
                "crossGuildWar.challenge" => {
                    let target_uid = req_nonneg_u64(req, 0, 0, "invalid_target_uid")?;
                    push_tup(
                        super_map.challenge(
                            active_players.get_mut(&uid).unwrap(),
                            target_uid,
                            copy,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "crossGuildWar.register" => Ok(super_map.register(&active_players[&uid])),
                "crossGuildWar.getProceedInfo" => Ok(super_map.get_proceed_info(uid, now_ts)),
                "crossGuildWar.receivePorceed" | "crossGuildWar.receiveProceed" => push_res(
                    super_map.receive_proceed(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),
                "crossGuildWar.getGuildRankList" => {
                    Ok(super_map.get_guild_rank_list(&active_players[&uid], active_players))
                }
                "crossGuildWar.getPersonalRankList" => {
                    Ok(super_map.get_personal_rank_list(&active_players[&uid], active_players))
                }
                "crossGuildWar.getPromoted" => {
                    Ok(super_map.get_promoted(&active_players[&uid], active_players))
                }
                "crossGuildWar.getJointMemberList" => {
                    let gid = parse_optional_nonneg_dto_u64(
                        req.args.get(1).or_else(|| req.args.first()),
                        "invalid_guild_id",
                    )?
                    .unwrap_or(0);
                    Ok(super_map.get_joint_member_list(gid, &active_players[&uid], active_players))
                }
                "crossGuildWar.getGuildBattleLog" | "crossGuildWar.GetGuildBattleLog" => {
                    Ok(super_map.get_guild_battle_log(&active_players[&uid], active_players))
                }
                "crossGuildWar.receiveGuildGift" => {
                    let (prod_id, gift_idx) = (
                        req_pos_u32(req, 0, 1, "invalid_product_id")?,
                        req_nonneg_u32(req, 1, 1, "invalid_gift_idx")?,
                    );
                    push_res(
                        super_map.receive_guild_gift(
                            active_players.get_mut(&uid).unwrap(),
                            prod_id,
                            gift_idx,
                            now_ts,
                        ),
                        client_pushes,
                    )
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
                    (
                        "end_time",
                        DtoValue::from(now_ts.saturating_add(7 * 86_400)),
                    ),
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
                "worldChampion.support"
                | "worldChampion.doPraise"
                | "worldChampion.updateFightInfo" => Ok(DtoValue::from("ok")),
                "praise.doPraise" | "praise.doPraiseFPFF" | "praise.doPraiseWFF" => {
                    let player = active_players.get_mut(&uid).ok_or("player_missing")?;
                    client_pushes.extend(grant_rewards_to_player(
                        player,
                        &[RewardEntry::Copper(50_000)],
                        now_ts,
                    )?);
                    Ok(DtoValue::from("ok"))
                }

                // --- Cross-Server Guild ---
                "crossGuild.getGuildList" | "crossGuild.getGuildListByName" => {
                    let offset = req.args.first().and_then(DtoValue::as_u64).unwrap_or(0) as usize;
                    let limit = req.args.get(1).and_then(DtoValue::as_u64).unwrap_or(10) as usize;
                    let q = (m == "crossGuild.getGuildListByName")
                        .then(|| dto_to_key_string(req.args.get(2)));
                    Ok(
                        cross_guild.get_guild_list(
                            uid,
                            offset,
                            limit,
                            q.as_deref(),
                            active_players,
                        ),
                    )
                }
                "crossGuild.applyGuild" | "guild.applyGuild" => Ok(cross_guild.apply_guild(
                    &active_players[&uid],
                    req_nonneg_u64(req, 0, 0, "invalid_guild_id")?,
                    now_ts,
                )),
                "crossGuild.cancelApply" | "guild.cancelApply" => {
                    Ok(cross_guild
                        .cancel_apply(uid, req_nonneg_u64(req, 0, 0, "invalid_guild_id")?))
                }
                "crossGuild.createGuild" | "guild.createGuild" => {
                    let name = dto_to_key_string(req.args.first());
                    cross_guild
                        .create_guild(active_players.get_mut(&uid).unwrap(), &name, now_ts)
                        .map(|(ret, pushes)| {
                            cross_guild.sync_players(active_players);
                            client_pushes.extend(pushes);
                            ret
                        })
                }
                "crossGuild.getGuildInfo" => {
                    Ok(cross_guild.get_guild_info(uid, active_players, now_ts))
                }
                "crossGuild.getMemberInfo" => {
                    let target_sid = req.args.first().and_then(DtoValue::as_u32);
                    let target_pid = dto_to_key_string(req.args.get(1));
                    Ok(cross_guild.get_member_info(
                        uid,
                        target_sid,
                        (!target_pid.is_empty()).then_some(target_pid.as_str()),
                        active_players,
                        now_ts,
                    ))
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
                "crossGuild.getDynamicList" | "guild.getDynamicList" => {
                    Ok(cross_guild.get_dynamic_list(uid))
                }
                "crossGuild.upgradeBuild" | "guild.upgradeBuild" => {
                    let bt = req_pos_u32(req, 0, 1, "invalid_build_type")?;
                    Ok(cross_guild.upgrade_build(uid, bt, now_ts))
                }
                "crossGuild.sign" | "guild.sign" | "crossGuild.contribute" | "guild.contribute" => {
                    let out = if m.ends_with(".sign") {
                        cross_guild.sign(active_players.get_mut(&uid).unwrap(), now_ts)
                    } else {
                        let bt = req_pos_u32(req, 0, 1, "invalid_build_type")?;
                        cross_guild.contribute(active_players.get_mut(&uid).unwrap(), bt, now_ts)
                    };
                    if out.as_ref().is_ok_and(|(r, _)| r.as_str() == Some("ok")) {
                        dt(active_daily_task, uid, &[16], 1, client_pushes);
                    }
                    push_res(out, client_pushes)
                }
                "crossGuild.quitGuild" | "crossGuild.dismiss" => {
                    let ret = if m == "crossGuild.quitGuild" {
                        let mut caller = active_players.remove(&uid).ok_or("user_not_found")?;
                        let r = cross_guild.quit_guild(&mut caller, active_players, now_ts);
                        active_players.insert(uid, caller);
                        r
                    } else {
                        cross_guild.dismiss(uid, active_players, now_ts)
                    };
                    cross_guild.sync_players(active_players);
                    if ret.as_str() == Some("ok") {
                        client_pushes.push(PlayerState::build_user_update_push(
                            [
                                ("cross_guild_id", DtoValue::from(0u32)),
                                ("tm_cross_guild_id", DtoValue::from(0u32)),
                            ],
                            now_ts,
                        ));
                    }
                    Ok(ret)
                }
                "crossGuild.agreeApply" => {
                    let qid = dto_to_key_string(req.args.first())
                        .parse::<u64>()
                        .unwrap_or(0);
                    let (ret, pushes) = cross_guild.agree_apply(uid, qid, active_players, now_ts);
                    cross_guild.sync_players(active_players);
                    peer_pushes.extend(pushes);
                    Ok(ret)
                }
                "crossGuild.refuseApply" => Ok(cross_guild.refuse_apply(
                    uid,
                    dto_to_key_string(req.args.first())
                        .parse::<u64>()
                        .unwrap_or(0),
                )),
                "crossGuild.refuseAllApply" => Ok(cross_guild.refuse_all_apply(uid)),
                "crossGuild.kickMember" => {
                    let (sid, pid) = (
                        req_nonneg_u32(req, 0, 0, "invalid_server_id")?,
                        dto_to_key_string(req.args.get(1)),
                    );
                    let (ret, pushes) =
                        cross_guild.kick_member(uid, sid, &pid, active_players, now_ts);
                    cross_guild.sync_players(active_players);
                    peer_pushes.extend(pushes);
                    Ok(ret)
                }
                "crossGuild.setMemberType" => {
                    let (sid, pid, nt) = (
                        req_nonneg_u32(req, 0, 0, "invalid_server_id")?,
                        dto_to_key_string(req.args.get(1)),
                        req_pos_u32(req, 2, 3, "invalid_member_type")?,
                    );
                    Ok(cross_guild.set_member_type(uid, sid, &pid, nt, now_ts))
                }
                "crossGuild.transPresident" => {
                    let (sid, pid) = (
                        req_nonneg_u32(req, 0, 0, "invalid_server_id")?,
                        dto_to_key_string(req.args.get(1)),
                    );
                    Ok(cross_guild.trans_president(uid, sid, &pid, now_ts))
                }
                "crossGuild.impeach" => Ok(cross_guild.impeach(uid, now_ts)),
                "crossGuild.modifyPost" => {
                    Ok(cross_guild.modify_post(uid, &dto_to_key_string(req.args.first())))
                }
                "crossGuild.modifySlogan" => {
                    Ok(cross_guild.modify_slogan(uid, &dto_to_key_string(req.args.first())))
                }
                "crossGuild.modifyName" => {
                    let (new_name, password) = (
                        dto_to_key_string(req.args.first()),
                        dto_to_key_string(req.args.get(1)),
                    );
                    let (ret, pushes) = cross_guild.modify_name(
                        active_players.get_mut(&uid).unwrap(),
                        &new_name,
                        &password,
                        now_ts,
                    );
                    cross_guild.sync_players(active_players);
                    client_pushes.extend(pushes);
                    Ok(ret)
                }
                "crossGuild.modifyPassWd" => Ok(cross_guild.modify_pass_wd(
                    uid,
                    &dto_to_key_string(req.args.first()),
                    &dto_to_key_string(req.args.get(1)),
                )),
                "crossGuild.modifyQQ" => {
                    Ok(cross_guild.modify_qq(uid, &dto_to_key_string(req.args.first())))
                }
                "crossGuild.modifyIcon" => {
                    let ret =
                        cross_guild.modify_icon(uid, req_pos_u32(req, 0, 1, "invalid_icon_id")?);
                    cross_guild.sync_players(active_players);
                    Ok(ret)
                }
                "crossGuild.getReward" => {
                    let bt = req_pos_u32(req, 0, 1, "invalid_box_id")?;
                    push_res(
                        cross_guild.get_reward(active_players.get_mut(&uid).unwrap(), bt, now_ts),
                        client_pushes,
                    )
                }
                "crossGuildNameActivity.getInfo" => {
                    Ok(cross_guild.get_name_activity_info(uid, now_ts))
                }
                "crossGuildNameActivity.recReward"
                | "cGCBBoss.getBaseInfo"
                | "CGCBBoss.getBaseInfo" => Ok(DtoValue::from("close")),
                "crossGuildTech.getInfo" => Ok(cross_guild.get_tech_info(uid)),
                "crossGuildTech.levelUp" => {
                    let tid = req_pos_u32(req, 0, 1, "invalid_tech_id")?;
                    push_res(
                        cross_guild.tech_level_up_with_cost(
                            active_players.get_mut(&uid).unwrap(),
                            tid,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }

                _ => return Ok(None),
            };
            ret.map(Some)
        })();
        out.transpose()
    }
}
