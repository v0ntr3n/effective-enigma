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

pub fn assemble_ordered_caller_envelopes(
    main_env: S2cEnvelope,
    pushes: Vec<S2cEnvelope>,
) -> Vec<S2cEnvelope> {
    let mut out = Vec::with_capacity(1 + pushes.len());
    let mut post_pushes = Vec::new();
    for p in pushes {
        if matches!(
            p.callback_name.as_deref(),
            Some(
                "user.updateUser"
                    | "tmUser.updateUser"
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
            )
        ) {
            post_pushes.push(p);
        } else {
            out.push(p);
        }
    }
    out.push(main_env);
    out.extend(post_pushes);
    out
}
