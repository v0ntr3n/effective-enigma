use std::collections::{BTreeMap, HashMap};

use gserver_data::GameDataStore;
use gserver_gameplay::engine::GameplayEngine;
use gserver_gameplay::state_sync::{
    import_gameplay_engines_from_profile_with_options, import_raffle_state_from_profile,
    player_json_to_dto, profile_to_gameplay_state_with_store,
};
use gserver_http::RoleSummary;
use gserver_player::{JsonValue as PlayerJson, PlayerProfile, PlayerStore};

pub(super) fn is_mutating_cross_guild_method(norm_method: &str) -> bool {
    let sub = norm_method
        .strip_prefix("crossGuild.")
        .or_else(|| norm_method.strip_prefix("guild."));
    if let Some(action) = sub {
        return matches!(
            action,
            "applyGuild"
                | "cancelApply"
                | "createGuild"
                | "sign"
                | "quitGuild"
                | "dismiss"
                | "agreeApply"
                | "refuseApply"
                | "refuseAllApply"
                | "kickMember"
                | "setMemberType"
                | "transPresident"
                | "impeach"
                | "modifyPost"
                | "modifySlogan"
                | "modifyName"
                | "modifyPassWd"
                | "modifyQQ"
                | "modifyIcon"
                | "contribute"
                | "upgradeBuild"
                | "getReward"
        );
    }
    matches!(norm_method, "crossGuildTech.levelUp" | "guildTech.levelUp")
}

fn import_profile_into_gameplay(
    profile: &PlayerProfile,
    data_store: &GameDataStore,
    gameplay: &mut GameplayEngine,
    import_cross_guild: bool,
) {
    let is_tm = profile.is_tm_profile();
    let mut gp = profile_to_gameplay_state_with_store(profile, Some(data_store));
    gp.is_tm = is_tm;
    gameplay.register_player(gp);
    if let Some(raffle_st) = import_raffle_state_from_profile(profile) {
        if is_tm {
            gameplay.tm_raffle.import_state(profile.uid, raffle_st);
        } else {
            gameplay.raffle.import_state(profile.uid, raffle_st);
        }
    }
    if !profile.copy_progress.is_empty() {
        let mut cp_clone = profile.copy_progress.clone();
        if is_tm {
            let mut tm_only = BTreeMap::new();
            if let Some(tm_v) = cp_clone.remove("tm") {
                tm_only.insert("tm".to_owned(), tm_v);
            }
            if !tm_only.is_empty() {
                let cp_dto = player_json_to_dto(&PlayerJson::Object(tm_only));
                gameplay.copy.import_player_progress(profile.uid, &cp_dto);
            }
        } else {
            if profile.tm_profile.is_some() {
                cp_clone.remove("tm");
            }
            if !cp_clone.is_empty() {
                let cp_dto = player_json_to_dto(&PlayerJson::Object(cp_clone));
                gameplay.copy.import_player_progress(profile.uid, &cp_dto);
            }
        }
    }
    import_gameplay_engines_from_profile_with_options(gameplay, profile, import_cross_guild);
}

pub fn ensure_player_loaded_in_gameplay(
    store: &PlayerStore,
    gameplay: &mut GameplayEngine,
    data_store: &GameDataStore,
    uid: u64,
) {
    if !gameplay.players.contains_key(&uid) {
        if let Some(main_prof) = store.get_main_player(uid).cloned() {
            import_profile_into_gameplay(
                &main_prof,
                data_store,
                gameplay,
                store.cross_guild_state().is_none(),
            );
            gameplay.cross_guild.sync_players(&mut gameplay.players);
        }
    }
    if !gameplay.tm_players.contains_key(&uid) {
        if let Some(mut tm_prof) = store
            .get_main_player(uid)
            .and_then(|mp| mp.tm_profile.as_deref())
            .cloned()
        {
            tm_prof
                .va_config
                .insert("_is_tm_profile".to_owned(), PlayerJson::Bool(true));
            import_profile_into_gameplay(&tm_prof, data_store, gameplay, false);
        }
    }
}

pub fn gp_register_and_role(
    profile: &PlayerProfile,
    data_store: &GameDataStore,
    gameplay: &mut GameplayEngine,
    roles_by_pid: &mut HashMap<String, Vec<RoleSummary>>,
    import_cross_guild: bool,
) {
    import_profile_into_gameplay(profile, data_store, gameplay, import_cross_guild);
    if let Some(ref tm_box) = profile.tm_profile {
        let mut tm_prof = (**tm_box).clone();
        tm_prof
            .va_config
            .insert("_is_tm_profile".to_owned(), PlayerJson::Bool(true));
        import_profile_into_gameplay(&tm_prof, data_store, gameplay, false);
    }
    roles_by_pid
        .entry(profile.pid.clone())
        .or_default()
        .push(RoleSummary {
            uid: profile.uid,
            uname: profile.uname.clone(),
            level: profile.level,
            quality: 6,
            groupid: profile.group_id.clone(),
            groupname: format!("S161.Võ Xương ({})", profile.group_id),
            maintainflag: 0,
            vip: profile.vip,
        });
}

use gserver_gameplay::festival_conf::OfficialEventRecord;
use gserver_player::EventCatalogRow;
use gserver_protocol::S2cEnvelope;

pub fn sync_events_catalog_from_turso(
    store: &PlayerStore,
    gameplay: &mut GameplayEngine,
    now_ts: u64,
) {
    let seed_rows: Vec<EventCatalogRow> = gameplay
        .events_db
        .catalog()
        .values()
        .map(|rec| EventCatalogRow {
            event_key: rec.key.clone(),
            bucket: rec.bucket.clone(),
            duration_days: rec.duration_days,
            version: u64::from(rec.version),
            enabled: true,
            csv_data: rec.csv_data.clone(),
        })
        .collect();
    let _ = store.seed_events_catalog_if_empty(&seed_rows, now_ts);
    if let Ok(db_rows) = store.load_events_catalog() {
        let enabled_records: Vec<OfficialEventRecord> = db_rows
            .into_iter()
            .filter(|r| r.enabled)
            .map(|r| OfficialEventRecord {
                key: r.event_key,
                duration_days: r.duration_days,
                bucket: r.bucket,
                version: r.version as u32,
                csv_data: r.csv_data,
            })
            .collect();
        if !enabled_records.is_empty() {
            gameplay
                .events_db
                .replace_catalog_from_records(enabled_records);
        }
    }
}

pub fn collect_mapi_roles(store: &PlayerStore, pid: &str) -> Option<(String, Vec<RoleSummary>)> {
    let acc = store.get_account(pid)?;
    let mut roles = Vec::new();
    for (gid, &uid) in &acc.characters {
        if let Some(p) = store.get_main_player(uid) {
            roles.push(RoleSummary {
                uid: p.uid,
                uname: p.uname.clone(),
                level: p.level,
                quality: 6,
                groupid: gid.clone(),
                groupname: format!("S161.Võ Xương ({gid})"),
                maintainflag: 0,
                vip: p.vip,
            });
        }
    }
    Some((pid.to_string(), roles))
}

pub fn migrate_stranded_tm_box_pushes(
    store: &mut PlayerStore,
    hydrated_revisions: &mut rustc_hash::FxHashMap<(u64, bool), super::HydratedProfileSig>,
    uid: u64,
    is_tm_realm: bool,
    has_tm_profile: bool,
    now_ts: u64,
    now_i64: i64,
) -> (Vec<S2cEnvelope>, bool) {
    let mut pushes = Vec::new();
    let mut replace_stale_tm_bag_push = false;
    if !is_tm_realm && has_tm_profile {
        if let Ok((main_d, tm_d)) = store.migrate_stranded_tm_box_items(uid, now_ts) {
            if !main_d.is_empty() || !tm_d.is_empty() {
                hydrated_revisions.remove(&(uid, false));
                hydrated_revisions.remove(&(uid, true));
                if let Some(bp) = crate::rpc_ctx::build_bag_delta_env(&main_d, false, now_i64) {
                    pushes.push(bp);
                }
                if let Some(tbp) = crate::rpc_ctx::build_bag_delta_env(&tm_d, true, now_i64) {
                    pushes.push(tbp);
                    replace_stale_tm_bag_push = true;
                }
            }
        }
    }
    (pushes, replace_stale_tm_bag_push)
}

pub fn assemble_ordered_caller_envelopes(
    main_env: S2cEnvelope,
    pushes: Vec<S2cEnvelope>,
) -> Vec<S2cEnvelope> {
    assemble_ordered_caller_envelopes_for_method("", main_env, pushes)
}

pub fn assemble_ordered_caller_envelopes_for_method(
    norm_method: &str,
    main_env: S2cEnvelope,
    pushes: Vec<S2cEnvelope>,
) -> Vec<S2cEnvelope> {
    let mut out = Vec::with_capacity(1 + pushes.len());
    let mut post_item_pushes = Vec::new();
    let mut post_pushes = Vec::new();
    let post_bag_and_hero = matches!(
        norm_method,
        "shop.buy"
            | "shop.quickBuy"
            | "babeltowerShop.buy"
            | "timeMachineTrader.buy"
            | "activityShop.buy"
    );
    for p in pushes {
        if post_bag_and_hero
            && matches!(
                p.callback_name.as_deref(),
                Some(
                    "bag.update"
                        | "tmBag.update"
                        | "hero.add"
                        | "tmHero.add"
                        | "re.hero.new"
                        | "re.tmHero.new"
                )
            )
        {
            post_item_pushes.push(p);
            continue;
        }
        if matches!(
            p.callback_name.as_deref(),
            Some(
                "user.updateUser"
                    | "tmUser.updateUser"
                    | "dailytask.updateTask"
                    | "tmDailytask.updateTask"
                    | "activity9Years.updateTask"
                    | "tmActivity9Years.updateTask"
                    | "activitySecretEdict.updateTask"
                    | "tmActivitySecretEdict.updateTask"
                    | "re.activityHeroesTreasure.completeTask"
                    | "tmRe.activityHeroesTreasure.completeTask"
                    | "dailyDiscount.normalUpdate"
                    | "tmDailyDiscount.normalUpdate"
                    | "dailyDiscount.preBuyUpdate"
                    | "tmDailyDiscount.preBuyUpdate"
                    | "activityDailyRecharge2.update"
                    | "tmActivityDailyRecharge2.update"
                    | "activityQuarter.update"
                    | "tmActivityQuarter.update"
                    | "re.monthCard.updateCardInfo"
                    | "tmRe.monthCard.updateCardInfo"
                    | "activityWeekly.update"
                    | "tmActivityWeekly.update"
                    | "activityMonthly.update"
                    | "tmActivityMonthly.update"
                    | "activityBeauty.update"
                    | "tmActivityBeauty.update"
                    | "activityActiveTaskShop.pushNormalPay"
                    | "tmActivityActiveTaskShop.pushNormalPay"
                    | "activity8Years.pushNormalPay"
                    | "tmActivity8Years.pushNormalPay"
                    | "activityBattlePass.pushNormalPay"
                    | "multipleFunds.buy"
                    | "tmMultipleFunds.buy"
                    | "voucher.recharge"
                    | "re.crossGuildWar.buyUpdate"
                    | "re.tmCrossGuildWar.buyUpdate"
                    | "timeMachine.pushNormalPay"
                    | "re.TMPloyGift.pushNormalPay"
                    | "activityForwardPurchase.updateForwardPurchase"
                    | "activityDoubleGift.pushNormalPay"
                    | "activityActiveCelebration.update"
                    | "re.crossGuildWar.buyGuildGift"
                    | "re.tmCrossGuildWar.buyGuildGift"
                    | "activitySoulStoneRecruit.pushNormalPay"
                    | "activityTopAnimalRecruit.pushNormalPay"
                    | "activityDailyFundDraw.pushNormalPay"
                    | "activityHunShiXiLianAct.pushNormalPay"
                    | "activityClanBattle.buy"
                    | "crossServerRobGrain.pushNormalPay"
                    | "tmCrossServerRobGrain.pushNormalPay"
                    | "CrossGuildClanBattleBoss.buy"
                    | "tmCrossGuildClanBattleBoss.buy"
                    | "activitySecretEdict.pushNormalPay"
                    | "activityDream.update"
                    | "activityCounsellorXiLian.pushNormalPay"
                    | "activityCounsellorXiLian.activityFundPay"
                    | "activity9Years.pushNormalPay"
                    | "re.activityAllServerGift.buyGift"
                    | "halidomCollection.pushNormalPay"
                    | "activityTopAnimalRecharge.update"
                    | "re.worldTrinity.refreshTeam"
                    | "push.worldteam.startMatch"
                    | "push.worldteam.doneBattle"
            )
        ) {
            post_pushes.push(p);
        } else {
            out.push(p);
        }
    }
    out.push(main_env);
    out.extend(post_item_pushes);
    out.extend(post_pushes);
    out
}

fn count_amf3_collection(v: Option<&gserver_protocol::Value>) -> u32 {
    match v {
        Some(gserver_protocol::Value::Array { dense, assoc }) => {
            (dense.len() + assoc.len()).clamp(1, 50) as u32
        }
        Some(gserver_protocol::Value::Object(m)) => {
            (m.dynamic_members.len() + m.sealed_members.len()).clamp(1, 50) as u32
        }
        _ => 1,
    }
}

/// Complete Daily Task (IDs 1..=46) credit mapping for player/world/event RPCs outside
/// `GameplayEngine`'s internal shop/copy/tower/raffle/guild hooks.
pub fn daily_task_credits_for_rpc(
    norm_method: &str,
    req: &gserver_protocol::RpcRequest,
    ret: Option<&gserver_protocol::Value>,
) -> Vec<(u32, u32)> {
    use gserver_protocol::Value;
    let first_i64 = req.args.first().and_then(Value::as_i64);
    match norm_method {
        "forge.reinforceArm" | "forge.reinforce" => {
            let is_once = req
                .args
                .get(1)
                .map(|v| match v {
                    Value::Bool(b) => *b,
                    other => other.as_i64().is_none_or(|n| n != 0),
                })
                .unwrap_or(true);
            vec![(4, if is_once { 1 } else { 5 })]
        }
        "forge.autoReinforceArm" | "forge.autoReinforceAll" => vec![(4, 5)],
        "forge.upgradeArm" | "forge.upgrade" => vec![(5, 1)],
        "forge.upgradeArmUpLevel" => vec![(5, 3)],
        "forge.reinforceTreasure" => {
            let mats = count_amf3_collection(req.args.get(1));
            fn find_up_i64(pairs: &[(String, Value)]) -> Option<i64> {
                pairs
                    .iter()
                    .find(|(k, _)| k == "upLevel" || k == "up_level")
                    .and_then(|(_, v)| v.as_i64())
            }
            let up_lv = ret
                .and_then(|v| match v {
                    Value::Object(m) => {
                        find_up_i64(&m.dynamic_members).or_else(|| find_up_i64(&m.sealed_members))
                    }
                    Value::Array { assoc, .. } => find_up_i64(assoc),
                    _ => None,
                })
                .unwrap_or(1)
                .max(1) as u32;
            vec![(6, mats.max(up_lv).clamp(1, 5))]
        }
        "forge.upgradeTreasure" | "forge.evolveTreasure" | "forge.upgradeStarTreasure" => {
            vec![(6, 1)]
        }
        "forge.oneKeyUpgradeTreasure" => vec![(6, 3)],
        "hero.heroLevelUp" | "hero.levelUp" | "hero.addExp" => vec![(7, 1)],
        "user.buyCopper" => vec![(12, first_i64.unwrap_or(1).clamp(1, 50) as u32)],
        "alchemy.alchemy" | "alchemy.buy" => vec![(12, 1)],
        "bosselite.attackBosselite" | "bosselite.passBosselite" => vec![(19, 1), (31, 1)],
        "monthCard.receiveReward" | "monthCard.buy" | "activityMonthFund.recReward" => {
            vec![(20, 1)]
        }
        "pay.instantBuy" => {
            let buy_type = req
                .args
                .get(2)
                .and_then(Value::as_str)
                .or_else(|| req.args.first().and_then(Value::as_str))
                .unwrap_or("");
            if buy_type == "02" || buy_type == "03" {
                vec![(20, 1)]
            } else {
                Vec::new()
            }
        }
        "forge.exploreSoul"
        | "exploreSoul.explore"
        | "exploreSoul.attack"
        | "exploreSoul.pass"
        | "exploreSoul.call" => vec![(21, first_i64.unwrap_or(1).clamp(1, 50) as u32)],
        "exploreSoul.quickExplore" => vec![(21, 10)],
        "mine.attack" | "mine.capture" | "mine.occupy" | "mine.sendResult" => vec![(22, 1)],
        "worldMine.attack" | "worldMine.sendResult" => vec![(22, 1), (34, 1)],
        "passcity.attack" | "passcity.pass" | "passcity.sweep" | "passcity.sweepByAssistant" => {
            vec![(23, 1), (43, 1)]
        }
        "passcity.passEliteNPC" => vec![(23, 1), (43, 1)],
        "team.start" | "team.enter" | "worldTrinity.matchEnemy" | "worldTrinity.register" => {
            vec![(24, 1)]
        }
        "worldarena.attack" | "worldRank.match" | "crossClanBattle.register" => vec![(25, 1)],
        "worldperson.attack" => vec![(25, 1), (31, 1)],
        "godarmMonster.attack" | "godarmMonster.pass" | "godarmMonster.sweep" => vec![(26, 1)],
        "animalCopy.attack"
        | "animalCopy.pass"
        | "animalCopy.sweep"
        | "animalCopy.enterLayerEnemy"
        | "animalCopy.reset"
        | "animal.attackAnimal"
        | "animal.createAnimalByGold" => vec![(27, 1)],
        "friendEnergy.presentEnergy" => vec![(28, 1)],
        "friendEnergy.presentEnergyForList" => vec![(28, count_amf3_collection(req.args.first()))],
        "friendEnergy.oneKeyReceiveAndPresent" => vec![(28, 10)],
        "guildcopy.attack"
        | "guildcopy.allFight"
        | "crossGuildCopy.challenge"
        | "crossGuildCopy.march"
        | "crossGuildCopy.justPlay" => vec![(29, 1)],
        "guildarmy.sweep" | "guildarmy.sweepNew" | "guildarmy.attack" => vec![(30, 1)],
        "forge.reinforcePet"
        | "forge.upgradePet"
        | "forge.breakPet"
        | "forge.reinforceGodAnimal"
        | "forge.upgradeGodAnimal"
        | "pet.feed"
        | "pet.feedOneKey"
        | "pet.reinforce" => vec![(32, 1)],
        "guildWar.captureCity"
        | "guildWar.signUp"
        | "unify.attack"
        | "crossGuildWar.march"
        | "crossCrazyWar.challenge"
        | "crossCrazyWar.march" => vec![(34, 1)],
        "soulGeneral.attack" | "soulGeneral.pass" | "soulGeneral.sweep" => vec![(35, 1)],
        "trialRoad.attack" => vec![(36, 1)],
        "brochureCopy.attack" | "brochureCopy.pass" | "brochureCopy.sweep" => vec![(37, 1)],
        "pillCopy.attack" | "pillCopy.pass" | "pillCopy.sweep" | "statueCopy.attack"
        | "statueCopy.pass" | "statueCopy.sweep" => vec![(38, 1)],
        "twinsBattle.attack" | "twinsBattle.sweep" | "twinsBattle.regTeam" => vec![(39, 1)],
        "jointSkillCopy.attack" | "jointSkillCopy.pass" | "jointSkillCopy.sweep" => vec![(40, 1)],
        "darkGoldCopy.attack" | "darkGoldCopy.pass" | "darkGoldCopy.sweep" => vec![(41, 1)],
        "heroLegendCopy.attack" => vec![(42, 1)],
        "fodderBattle.challenge" | "fodderBattle.march" | "fodderBattle.justPlay" => {
            vec![(45, 1)]
        }
        _ => Vec::new(),
    }
}

/// Parameter bundle for [`apply_daily_task_credits`].
pub struct DailyTaskCreditCtx<'a> {
    pub uid: u64,
    pub is_tm_realm: bool,
    pub norm_method: &'a str,
    pub req: &'a gserver_protocol::RpcRequest,
    pub ret: Option<&'a gserver_protocol::Value>,
    pub now_ts: u64,
}

/// Applies all daily task credits for `ctx.norm_method`, appends `dailytask.updateTask` pushes,
/// and persists the updated `gp_daily_task` snapshot onto `store`.
pub fn apply_daily_task_credits(
    store: &mut PlayerStore,
    gameplay: &mut GameplayEngine,
    ctx: &DailyTaskCreditCtx<'_>,
    out_pushes: &mut Vec<gserver_protocol::S2cEnvelope>,
) {
    super::event_task_credits::apply_event_task_credits(store, ctx, out_pushes);
    let credits = daily_task_credits_for_rpc(ctx.norm_method, ctx.req, ctx.ret);
    if credits.is_empty() {
        return;
    }
    let dt = if ctx.is_tm_realm {
        &mut gameplay.tm_daily_task
    } else {
        &mut gameplay.daily_task
    };
    let cb = if ctx.is_tm_realm {
        "tmDailytask.updateTask"
    } else {
        "dailytask.updateTask"
    };
    let mut changed = false;
    let now_i64 = ctx.now_ts as i64;
    dt.ensure_day(ctx.uid, ctx.now_ts);
    for (task_id, add_num) in credits {
        if let Some(tp) = dt.record_progress_push(ctx.uid, task_id, add_num) {
            out_pushes.push(
                gserver_protocol::S2cEnvelope::push(
                    cb,
                    gserver_gameplay::state_sync::dto_to_amf3(&tp.ret, true),
                )
                .with_time(now_i64),
            );
            changed = true;
        }
    }
    if changed {
        if let Some(exp) = dt.export_player_state(ctx.uid) {
            let exp_json = gserver_gameplay::state_sync::dto_to_player_json(&exp);
            let _ = store.mutate_player(ctx.uid, ctx.now_ts, |p| {
                p.raffle_state.insert("gp_daily_task".to_owned(), exp_json);
                Ok(())
            });
        }
    }
}
