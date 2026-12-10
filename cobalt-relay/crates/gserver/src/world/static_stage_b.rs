//! Declarative Stage B static & time-anchored `*.getInfo` stub dispatcher.
//!
//! Static empty-array routes and time-independent reply tables are pre-indexed into a lock-free
//! [`ArcSwap`] snapshot (`STAGE_B_STATIC_SNAPSHOT`) so concurrent RPC threads serve Stage B
//! queries via O(1) atomic pointer load + hash lookup without linear scans or repeated map rebuilds.

use std::collections::{HashMap, HashSet};
use std::sync::{Arc, LazyLock};

use arc_swap::ArcSwap;
use gserver_protocol::Value;
use gserver_rpc_catalog::bootstrap::{BarrageState, EnterViewSnapshot};

use gserver_gameplay::state_sync::u64_to_amf3;

struct StageBStaticSnapshot {
    empty_array_methods: HashSet<&'static str>,
    static_replies: HashMap<&'static str, Value>,
}

impl StageBStaticSnapshot {
    fn build_default() -> Self {
        let empty_array_methods: HashSet<&'static str> =
            STAGE_B_EMPTY_ARRAY_METHODS.iter().copied().collect();
        let ea = Value::empty_array;
        let mut static_replies: HashMap<&'static str, Value> = HashMap::new();
        static_replies.insert("assistant.getInfo", build_assistant_info());
        static_replies.insert("collection.getInfo", build_collection_info());
        static_replies.insert("collection.getOtherInfo", build_collection_info());
        static_replies.insert("top.getOtherCollectionInfo", build_collection_info());
        static_replies.insert("book.getBookInfo", build_collection_info());
        static_replies.insert(
            "dressBrightBook.getInfo",
            vmap! {
                "attr_list" => ea(),
                "book_list" => Value::map((1..=12).map(|id| (id.to_string(), ea()))),
            },
        );
        static_replies.insert("firstRide.getBaseInfo", build_first_ride_base_info());
        static_replies.insert("firstRide.getInfo", build_first_ride_base_info());
        static_replies.insert(
            "crossServerRobGrain.getInfo",
            build_cross_server_rob_grain_info(),
        );
        Self {
            empty_array_methods,
            static_replies,
        }
    }
}

fn build_assistant_info() -> Value {
    let ea = Value::empty_array;
    let mut info_assoc: Vec<(String, Value)> = Vec::with_capacity(20);
    for id in 1..=20i32 {
        let cfg = vmap! {
            "copyId" => 1001,
            "cityId" => 1,
            "layer" => 1,
            "num" => 1,
        };
        let entry = vmap! {
            "is_open" => 0,
            "is_auto_cost" => 0,
            "totalNum" => 0,
            "va_config" => cfg,
        };
        info_assoc.push((id.to_string(), entry));
    }
    vmap! {
        "AssistInfo" => Value::Array { dense: Vec::new(), assoc: info_assoc },
        "log" => ea(),
        "batch" => 0,
    }
}

fn build_collection_info() -> Value {
    let ea = Value::empty_array;
    let mut entries: Vec<(String, Value)> = (1..=10).map(|i| (i.to_string(), ea())).collect();
    let pages = Value::map((1..=5).map(|i| (format!("page_{i}"), ea())));
    entries.extend([
        ("scoreRewardStatus".into(), pages),
        ("likedRewardStatus".into(), ea()),
        ("likedNum".into(), Value::Int(0)),
        ("todayLikeNum".into(), Value::Int(0)),
    ]);
    Value::map(entries)
}

fn build_first_ride_base_info() -> Value {
    let ea = Value::empty_array;
    vmap! {
        "my_country_id" => 1,
        "isEnrolled" => false,
        "isAutoEnroll" => false,
        "isLeader" => false,
        "isReady" => false,
        "squadId" => 0,
        "posId" => 0,
        "refuse_invitation" => false,
        "lastInviteTime" => 0,
        "my_camp_rank" => 0,
        "my_final_all_rank" => 0,
        "my_final_score" => 0,
        "my_final" => 0,
        "squadInfo" => ea(),
        "cheerInfo" => ea(),
        "task" => ea(),
        "va_buy" => vmap! { "1" => 0, "2" => 0 },
        "vs" => vmap! {
            "left" => vmap! { "country" => Value::dense_array(vec![Value::Int(1), Value::Int(2)]) },
            "right" => vmap! { "country" => Value::dense_array(vec![Value::Int(3), Value::Int(4)]) },
        },
    }
}

fn build_cross_server_rob_grain_info() -> Value {
    let ea = Value::empty_array;
    vmap! {
        "cross_guild_uid" => 0, "cross_guild_position" => 0, "new_cart_quality" => ea(),
        "self_cart" => ea(), "group_cart" => ea(), "fast_cart" => ea(),
        "last_refresh_time" => 0, "last_rob_time" => 0, "recharge_info" => vmap! { "1" => 0 },
        "self_refresh_num" => 0, "multiple_refresh_num" => 0, "refresh" => 0,
        "self_trans_num" => 1, "group_trans_num" => 1, "fast_self_trans_num" => 1, "fast_group_trans_num" => 1,
        "goon_num" => 2, "passenger_num" => 2, "loot_num" => 2, "help_loot_num" => 2,
        "treasure_group_trans_num" => 0, "treasure_passenger_num" => 0,
        "treasure_cart" => ea(), "passenger_treasure_cart" => ea(),
        "card_end_time" => 0, "card_daily_reward" => false,
    }
}

static STAGE_B_STATIC_SNAPSHOT: LazyLock<ArcSwap<StageBStaticSnapshot>> =
    LazyLock::new(|| ArcSwap::from_pointee(StageBStaticSnapshot::build_default()));

pub fn refresh_stage_b_static_snapshot() {
    STAGE_B_STATIC_SNAPSHOT.store(Arc::new(StageBStaticSnapshot::build_default()));
}

const STAGE_B_EMPTY_ARRAY_METHODS: &[&str] = &[
    "friendEnergy.getReceiveEnergyList",
    "friend.getRequestFriendList",
    "friend.getRecommendFriendList",
    "friend.getBlackList",
    "friend.findFriend",
    "lordwar.getTempleInfo",
    "crossClanBattle.getTempleInfo",
    "activityAnswer.getInfo",
    "bingfu.getInfo",
    "bingshu.getInfo",
    "activityRechargeGiftOpen.getInfo",
    "share.getSharedInfo",
    "returnServerSign.getInfo",
    "activityLoginGiveGold.getInfo",
    "activityPower.getInfo",
    "joss.getJossInfo",
    "huntDeer.getInfo",
    "activityTKCeremony.getBaseInfo",
    "activityFestivalLanternriddle.getInfo",
    "activityTimeLimitGift.getInfo",
    "activityPhoto.getInfo",
    "activityForwardPurchase.getInfo",
    "barrage.getBarrageRecord",
    "survival.getInfo",
    "happyLottery.getInfo",
    "furnacesTreasures.getInfo",
    // Special Copy / World / PvP / Cross-Server empty-table & list routes
    "kingRoad.getStronghInfo",
    "kingRoad.getRank",
    "activityMonsterNian.getStronghInfo",
    "team.enter",
    "guildWar.getCityList",
    "guildWar.getAllSignupNum",
    "guildWar.getGuildSignUpList",
    "guildWar.getSignUpList",
    "guildWar.getWarInfo",
    "guildWar.getLastWarInfo",
    "clanRobGrain.refreshMap",
    "clanRobGrain.getInviteList",
    "clanRobGrain.getRankListInfo",
    "clanRobGrain.getCanOfferListInfo",
    "clanRobGrain.getOfferList",
    "boss.getTotalTop",
    "boss.getMaxTop",
    "lordwar.getMyteamInfo",
    "lordwar.getMySupport",
    "lordwar.getMyRecord",
    "lordwar.getSupportSucTop",
    "lordwar.serverReward",
    "lordwar.recordAdInfo",
    "worldteam.getRankList",
    "worldteam.getGuildMember",
    "unify.getWorldLastMsgs",
    "unify.getTopInfo",
    "unify.getRank",
    "unify.getSoloInfo",
    "unify.getSoloApplyList",
    "unify.getUserRecord",
    "unify.getCountryRecord",
    "unify.getCountryHomeUser",
    "countryWar.getTaskInfo",
    "countryWar.getWorldLastMsgs",
    "countryWar.getDamageRank",
    "countryWar.getKillRank",
    "countryWar.getDefendRank",
    "countryWar.getWorldLog",
    "countryWar.getPersonalLog",
    "countryWar.getCountryInfo",
    "huntDeer.getTop",
    "huntDeer.getUserRankList",
    "huntDeer.getGuildRankList",
    "huntDeer.getSelfBr",
    "heroGoldTask.getRankList",
    "firstRide.getTaskInfo",
    "firstRide.getRoomList",
    "firstRide.getInviteList",
    "firstRide.getWorshipInfo",
    "firstRide.getMyEncourage",
    "firstRide.getEncourageCountry",
    "firstRide.getEncouragePerson",
    "crossGuildCopy.getTaskInfo",
    "crossGuildCopy.getGuildRankList",
    "crossGuildCopy.getJointMemberList",
    "fodderBattle.getSchedule",
    "fodderBattle.getBattleMember",
    "fodderBattle.getTaskInfo",
    "fodderBattle.getJointMemberList",
    "fodderBattle.getBattleLogListMain",
    "crossGuildWarDev.getJointMemberList",
    "crossCrazyWar.getJointMemberList",
];

/// Declarative Stage B static & time-anchored `*.getInfo` stub dispatcher.
pub(super) fn stage_b_static_reply(method: &str, now_ts: u64, now_i64: i64) -> Option<Value> {
    let snap = STAGE_B_STATIC_SNAPSHOT.load();
    if snap.empty_array_methods.contains(method) {
        return Some(Value::empty_array());
    }
    if let Some(cached) = snap.static_replies.get(method) {
        return Some(cached.clone());
    }
    let ea = Value::empty_array;
    Some(match method {
        "barrage.enterRoom" | "barrage.leaveRoom" | "barrage.set" | "messageBoard.sendMessage" => {
            Value::Bool(true)
        }
        "envelopRain.getInfo" => {
            // `starPlay.db` `activity_red_packet` windows: 12:00..12:30 (43200..45000) & 18:00..18:30 (64800..66600)
            let sec_of_day = now_ts % 86_400;
            let in_window =
                (43_200..45_000).contains(&sec_of_day) || (64_800..66_600).contains(&sec_of_day);
            Value::Bool(in_window)
        }
        "activityRechargeRebate.recieveReward"
        | "friend.refuseAllFriend"
        | "guildWar.leaveHall"
        | "boss.enter"
        | "boss.leave"
        | "boss.setIsOutLine"
        | "lordwar.enterLordwar"
        | "lordwar.leaveLordwar"
        | "messageBoard.leave"
        | "messageBoard.sendCrossPersonal"
        | "unify.enterUnify"
        | "unify.leaveUnify"
        | "countryWar.enterCountryWar"
        | "countryWar.leaveCountryWar"
        | "huntDeer.leave"
        | "firstRide.leave"
        | "firstRide.leaveRoom"
        | "team.leave"
        | "team.quit"
        | "pillCopy.buyAttackTimes"
        | "pillCopy.fetchPrize"
        | "pillCopy.fetchBoxReward"
        | "darkGoldCopy.buyAttackTimes"
        | "darkGoldCopy.fetchPrize"
        | "darkGoldCopy.fetchBoxReward"
        | "jointSkillCopy.buyAttackTimes"
        | "jointSkillCopy.fetchPrize"
        | "jointSkillCopy.fetchBoxReward"
        | "statueCopy.buyAttackTimes"
        | "statueCopy.fetchPrize"
        | "kingRoad.getReward"
        | "activityRechargeGiftOpen.receiveRechargeGiftOpen"
        | "smallgame.smallGameEvent"
        | "smallgame.enterPass"
        | "smallgame.finishPass"
        | "smallgame.leavePass"
        | "survival.enterSurvival"
        | "survival.leaveSurvival"
        | "activityMonsterNian.fetchReward" => Value::String("ok".into()),
        "godAnimalAdventure.getInfo" => vmap! {
            "va_map" => ea(),
            "va_adventure_buy" => Value::dense_array(vec![Value::Int(0), Value::Int(0), Value::Int(0)]),
            "va_map_buy" => Value::dense_array(vec![Value::Int(0)]),
        },
        "clanRobGrain.getMyInfo" => vmap! {
            "team_id" => 1,
            "car_tid" => 1,
            "trans_num" => 0,
            "rob_num" => 0,
            "refresh_car_num" => 0,
            "last_refresh_time" => 0,
            "last_rob_time" => 0,
            "server_list" => Value::dense_array(vec![vmap! { "server_id" => 2900161, "server_name" => "S1" }]),
        },
        "firstRide.getAllRankList" | "firstRide.getRankList" | "firstRide.getCampRankList" => {
            vmap! {
                "rank_list" => ea(),
                "my_score" => 0,
                "my_rank" => 0,
            }
        }
        "imperialcity.getServerList" => Value::dense_array(vec![vmap! {
            "server_id" => 2900161,
            "name" => "S1",
            "server_name" => "S1",
        }]),
        "assistant.getExeLog" => ea(),
        "assistant.setOpen"
        | "assistant.setAutoUse"
        | "assistant.setParams"
        | "fodderBattle.sendChatMsg"
        | "shareInvite.recInviteReward" => Value::String("ok".into()),
        "activityTimeLimitGift.openByFront" => vmap! { "ret" => "ok" },
        "assistant.runAssist" => vmap! {
            "log" => vmap! {
                "num" => 1,
                "last_num" => 1,
                "va_reward" => vmap! { "reward" => ea() },
            },
            "cost" => vmap! { "reward_type" => ea() },
        },
        "top.getAttackNum" => vmap! { "num" => 0, "buy_num" => 0 },
        "tmTop.getFormation"
        | "rebel.getRebelRank"
        | "worldarena.getRankList"
        | "worldRank.getRankList"
        | "guildcopy.getAtkRank"
        | "GuildWeekExp.getWeekExpRank"
        | "brochureCopy.getRank"
        | "clanRobGrain.getGuildPresidentInfo"
        | "fodderBattle.getLastChatMsg" => ea(),
        "smallgame.getInfo" => EnterViewSnapshot::default().to_amf3(),
        "barrage.get" => BarrageState::default().to_amf3(),
        "activityRechargeRebate.getLotteryReward" => Value::dense_array(vec![
            Value::Int(((now_i64.unsigned_abs() % 10) + 1) as i32),
            Value::Int(1),
        ]),
        "lordwar.getLordInfo" | "crossClanBattle.getInfo" | "crossClanBattle.getMyInfo" => {
            vmap! { "ret" => "no", "round" => 0 }
        }
        "crossClanBattle.getPromotionInfo" => {
            vmap! { "arrProGuild" => ea(), "round" => 0, "status" => 0, "subRound" => 0 }
        }
        "shareInvite.getInfo" | "activityShareInvite.getInfo" => {
            vmap! { "va_rec_share" => ea(), "va_rec_invite" => ea() }
        }
        "activity4YearBonFire.getInfo" => vmap! {
            "score" => 0, "num" => 0, "position" => 0, "total_num" => 0, "va_reward" => ea(), "va_server_reward" => ea()
        },
        "activityBinding.getInfo" => vmap! { "isOpen" => false, "isBind" => 1, "isReceive" => 1 },
        "lordwar.getPromotionInfo" => vmap! {
            "round" => 0, "winSubround" => 0, "loseSubround" => 0, "status" => 0, "loseLord" => ea(), "winLord" => ea()
        },
        "activityRechargeRebate.getInfo" => {
            let va_reward = (1..=6u32).map(|day| {
                let (ach, sum) = if day == 1 { (1, 2000) } else { (0, 0) };
                (
                    day.to_string(),
                    vmap! { "achieved" => ach, "received" => 0, "recharge_gold_sum" => sum },
                )
            });
            vmap! { "gift" => 0, "reached" => 0, "raffle" => 3, "va_reward" => Value::map(va_reward) }
        }
        "brochureStrategy.getInfo" => vmap! {
            "brochure_strategy_level" => 1, "va_brochure_strategy" => ea(), "va_get_brochure_strategy" => ea()
        },
        "timeMachine.getInfo" => vmap! { "ret" => "ok", "is_open" => true },
        "timeMachineCopy.getStronghRecord" => {
            vmap! { "first" => ea(), "min_fight_force" => ea(), "top10" => ea() }
        }
        "playerTitle.getAllPlayerTitle" => {
            vmap! { "titleArr" => ea(), "equipTitle" => 0, "equipAttrTitle" => 0 }
        }
        "activityFestivalCouplet.getInfo" => vmap! {
            "reward" => 0, "today" => Value::dense_array(vec![Value::Int(1), Value::Int(2), Value::Int(3)])
        },
        "kingRoad.getInfo" => vmap! { "va_copy" => ea(), "pass_num" => 0 },
        "babeltower.getCrossRank" | "babeltower.getInnerRank" => vmap! {
            "my_cross_rank" => 0, "my_inner_rank" => 0, "rank_info" => ea()
        },
        "guildcopy.getGuildCopyInfo" => vmap! {
            "farthestCopy" => 0, "resetCopyCount" => 0, "atkNum" => 0, "atkbuyNum" => 0,
            "isAllFight" => false, "userBoxReward" => ea(), "passInfo" => ea(),
            "last_box_num" => ea(), "stronghInfo" => ea(), "userBoxOldReward" => ea(),
            "last_box_num_old" => ea(), "autoReset" => 0
        },
        "guildarmy.getInfo" => vmap! {
            "user" => vmap! { "score" => 0, "stop_num" => 0, "va_score_reward" => ea() }, "army" => ea()
        },
        "celebration.getInfo" => vmap! {
            "user" => Value::dense_array(vec![vmap! {
                "va_reward" => ea(), "va_world" => ea(), "weight" => 0, "end_time" => u64_to_amf3(now_ts + 7 * 86_400)
            }]),
            "world" => Value::dense_array(vec![vmap! { "weight" => 0 }]),
        },
        "worldarena.getWorldArenaState" => vmap! { "isClose" => false, "stage" => "signup" },
        "worldarena.getWorldArenaInfo" => vmap! {
            "ret" => "ok",
            "isClose" => false,
            "stage" => "signup",
            "team_id" => 1,
            "room_id" => 1,
            "signup_num" => 0,
            "signup_time" => 0,
            "period_bgn_time" => u64_to_amf3(now_ts.saturating_sub(3_600)),
            "signup_bgn_time" => u64_to_amf3(now_ts.saturating_sub(1_800)),
            "auto_signup_bgn_time" => u64_to_amf3(now_ts + 3_600),
            "signup_end_time" => u64_to_amf3(now_ts + 7_200),
            "attack_bgn_time" => u64_to_amf3(now_ts + 10_800),
            "attack_end_time" => u64_to_amf3(now_ts + 86_400),
            "reward_bgn_time" => u64_to_amf3(now_ts + 90_000),
            "reward_end_time" => u64_to_amf3(now_ts + 172_800),
            "period_end_time" => u64_to_amf3(now_ts + 172_800),
            "cd_duration_before_end" => 0,
            "atk_num" => 10,
            "buy_atk_num" => 0,
            "last_recover_time" => u64_to_amf3(now_ts),
            "silver_reset_num" => 0,
            "gold_reset_num" => 0,
            "last_silver_reset_time" => u64_to_amf3(now_ts),
            "kill_num" => 0,
            "cur_conti_num" => 0,
            "max_conti_num" => 0,
            "last_attack_time" => 0,
            "pos" => ea(),
            "extra" => vmap! {
                "update_fmt_time" => u64_to_amf3(now_ts),
                "atk_num" => 10,
                "buy_atk_num" => 0,
                "silver_reset_num" => 0,
                "gold_reset_num" => 0,
                "kill_num" => 0,
                "cur_conti_num" => 0,
                "max_conti_num" => 0,
                "last_attack_time" => 0,
                "player" => ea(),
                "topPlayer" => ea(),
            },
        },
        "book.getAllData" => vmap! { "va_tids" => ea(), "va_progress" => ea(), "reset_count" => 0 },
        "book.getBaseData" => vmap! { "va_tids" => ea() },
        "passcity.getInfo" => vmap! {
            "max_no_kill_layer" => 0, "max_layer" => 0, "begin_layer" => 0, "now_layer" => 0, "stage" => 2,
            "attack_num" => 0, "recover_num" => 0, "recover_num_free" => 0, "buy_attack_num" => 0,
            "elite_attack_num" => 0, "elite_buy_attack_num" => 0, "elite_max_layer" => 0, "elite_cur_layer" => 0,
            "end_layer" => 0, "va_list" => ea(), "va_position" => ea(),
            "va_team" => vmap! { "arrHero" => ea() }, "va_box" => ea(),
        },
        "worldTrinity.getNoticeInfo" => vmap! { "haveTeam" => false },
        "worldRank.getInfo" => vmap! {
            "ret" => "no", "score" => 0, "max_score" => 0, "reward_time" => 0,
            "inner_rank" => 0, "cross_rank" => 0, "point" => 0, "is_skip" => 0,
        },
        "worldperson.getInfo" => vmap! {
            "stage" => "battle",
            "enemies" => ea(),
            "topList" => ea(),
            "win_num" => 0,
            "atk_num" => 10,
            "is_angry" => 0,
            "refresh_num" => 0,
            "buy_angry_num" => 0,
            "buy_atk_num" => 0,
            "fetch_win_reward_info" => ea(),
            "score" => 0,
            "hero_max_fight_force" => 100_000,
        },
        "godarmMonster.getInfo" => {
            vmap! { "total_count" => 0, "max_layer" => 0, "buy_count" => 0, "attack_count" => 0, "last_layer" => 0 }
        }
        "contest.getContestInfo" => vmap! { "ret" => "data_empty" },
        "animalCopy.getInfo" => vmap! {
            "reset_num" => 0, "challenge_num" => 0, "pass_layer" => 0, "cur_layer" => 1,
            "cur_pos" => 0, "challenge_buy_num" => 0, "va_box" => ea(), "is_skip" => 0,
        },
        "trialRoad.getInfo" => vmap! {
            "errCode" => "ok", "begin_time" => u64_to_amf3(now_ts.saturating_sub(86_400)),
            "score" => 0, "last_score" => 0, "hp" => 3, "attack_time" => 0, "refresh_enemy_time" => 0,
            "refresh_free_num" => 0, "repel_free_num" => 0, "repel_pay_num" => 0, "va_map" => ea(),
            "va_task" => vmap! { "typeData" => ea(), "rewardData" => ea() },
        },
        "brochureCopy.getInfo" => vmap! {
            "isOpen" => true, "challenge_num" => 3, "progress" => 1, "score" => 0,
            "hero_gift" => ea(), "star_coin" => 0, "buy_num" => 0, "sweep_data" => ea(),
        },
        "activityDiagramsWheel.getInfo" => vmap! {
            "stage_one" => vmap! { "box_data" => ea() }, "stage_two" => vmap! { "exchange_items" => 0 },
        },
        "activityMonsterNian.getInfo" => vmap! { "va_copy" => ea(), "left_num" => 0 },
        "activity3KCelebration.getInfo" => vmap! {
            "taskData" => ea(), "rechargeData" => ea(), "exchangeData" => ea(),
            "resetNum" => 0, "signIn" => false, "score" => 0, "chestIndex" => 0,
        },
        "activityBack.getInfo" => vmap! {
            "ret" => false,
            "backData" => vmap! {
                "ret" => false,
                "logoff_days" => 0,
                "login_num" => 1,
                "recharge_num" => 0,
                "start_time" => u64_to_amf3(now_ts),
                "va_login" => ea(),
                "va_recharge" => ea(),
                "va_gift" => ea(),
            },
        },
        "pillCopy.getBaseInfo"
        | "darkGoldCopy.getBaseInfo"
        | "jointSkillCopy.getBaseInfo"
        | "statueCopy.getBaseInfo" => vmap! { "buy_num" => 0, "left_num" => 3, "va_copy" => ea() },
        "pillCopy.getCopy"
        | "darkGoldCopy.getCopy"
        | "jointSkillCopy.getCopy"
        | "statueCopy.getCopy" => vmap! { "va_copy" => ea() },
        "clanRobGrain.getMapData" => vmap! { "guild_grain" => 0, "cars" => ea() },
        "messageBoard.getMessageRecord" => vmap! { "count" => 0, "message" => ea() },
        "huntDeer.enterHall" => vmap! {
            "city_id" => 1,
            "position" => 1,
            "converge_city_id" => 1,
            "score" => 0,
            "score_guild" => 0,
            "arr_city" => ea(),
            "va_enemy" => ea(),
        },
        "heroGoldTask.getTop3" => vmap! { "rankList" => ea() },
        "unify.getBuffRecord" => vmap! { "va_buff_attack" => ea(), "va_buff_attack_user" => ea() },
        "heroGoldTask.getInfo" => vmap! {
            "err_code" => "ok",
            "completeNum" => 0,
            "freeRefreshNum" => 0,
            "normalRefreshNum" => 0,
            "ensureRefreshNum" => 0,
            "currentTask" => 0,
            "top3Available" => 0,
            "top3List" => ea(),
            "taskTable" => Value::dense_array(
                (500_000_101..=500_000_103i32)
                    .map(|id| vmap! { "id" => id, "progress" => 0, "status" => 0, "isGottenReward" => 0 })
                    .collect()
            ),
            "weeklyTask" => ea(),
        },
        "countryWar.getCountryRank" => Value::dense_array(
            (1..=4i32)
                .map(|cid| vmap! { "country_id" => cid, "score" => 0 })
                .collect(),
        ),
        "guildWar.getBaseData" => vmap! { "round" => 0, "status" => 0, "session" => 1 },
        "guildWar.enterHall" => ea(),
        "guildWar.getCurGuildSignUpList" => vmap! { "cityInfo" => ea() },
        "guildWar.isHaveCaputured" => Value::Bool(false),
        "crossGuildCopy.getBaseInfo"
        | "fodderBattle.getBaseInfo"
        | "fodderBattle.getInfo"
        | "crossGuildWarDev.getBaseInfo"
        | "crossGuildWarDev.getInfo"
        | "crossCrazyWar.getBaseInfo"
        | "crossCrazyWar.getInfo" => vmap! {
            "status" => 1,
            "stage" => 1,
            "itemBuyNum" => ea(),
            "buy_info" => ea(),
            "guild_gift" => ea(),
        },
        "crossGuildCopy.userLeave"
        | "crossGuildCopy.justPlay"
        | "fodderBattle.userLeave"
        | "fodderBattle.justPlay"
        | "crossGuildWarDev.userLeave"
        | "crossGuildWarDev.justPlay"
        | "crossCrazyWar.userLeave"
        | "crossCrazyWar.justPlay" => vmap! { "err" => 0, "ret" => "ok", "ReviveReduction" => 0 },
        "crossGuildCopy.GetGuildBattleLog"
        | "crossGuildCopy.getGuildBattleLog"
        | "fodderBattle.getGuildBattleLog"
        | "crossGuildWarDev.getGuildBattleLog"
        | "crossCrazyWar.getGuildBattleLog" => vmap! {
            "err" => 0,
            "GuildUserList" => ea(),
            "RivalUserList" => ea(),
            "ret" => vmap! { "GuildUserList" => ea(), "RivalUserList" => ea() },
        },
        "crossGuildCopy.getProceedInfo" => vmap! { "err" => 0, "ret" => ea() },
        "activityFestivalCeremony.getInfo" => vmap! {
            "score_num" => 0, "recharge_num" => 0, "dt_score_time" => 0, "va_score" => ea(), "va_recharge" => ea(),
        },
        "activitySaveGoldExchange.getInfo" => vmap! {
            "gold_num" => 0, "score" => 0, "ticket" => 0,
            "va_data" => vmap! { "task" => ea(), "goods" => ea(), "reward" => ea() },
        },
        "armHouse.getInfo" => vmap! { "exp" => 0, "rank" => 0, "todayExp" => 0 },
        "twinsBattle.getBaseInfo" => {
            vmap! { "is_open" => false, "bHaveTeam" => false, "tasks" => ea() }
        }
        _ => return None,
    })
}
