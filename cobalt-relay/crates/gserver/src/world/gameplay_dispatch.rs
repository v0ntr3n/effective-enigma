//! GameplayEngine realm hydration (`hydrated_revisions`), dispatch (`gameplay.dispatch_in_realm`),
//! read-only writeback bypass (`is_pure_readonly`), `(uid, is_tm)` scoped persistence + `SquadBaseCache`
//! refresh, and ordered S2C `caller_envelopes` / `peer_envelopes` assembly.

use std::collections::{BTreeMap, BTreeSet, HashMap};

use parking_lot::MutexGuard as FastMutexGuard;

use gserver_data::GameDataStore;
use gserver_gameplay::engine::GameplayEngine;
use gserver_gameplay::protocol::DtoValue;
use gserver_http::RoleSummary;
use gserver_player::{JsonValue as PlayerJson, PlayerProfile, PlayerStore};
use gserver_protocol::{S2cEnvelope, Value};

use gserver_gameplay::state_sync::{
    dto_to_amf3, dto_to_player_json, export_gameplay_engines_to_profile,
    export_raffle_state_to_profile, import_gameplay_engines_from_profile_with_options,
    import_raffle_state_from_profile, player_json_to_amf3, player_json_to_dto,
    profile_to_gameplay_state_with_store, sync_gameplay_back_to_profile, to_gameplay_request,
};

use super::{
    assemble_ordered_caller_envelopes, ConnectionSession, HandledRpc, HydratedProfileSig,
    LoggedInRpcCtx, ServerWorld, WorldInner,
};

impl ServerWorld {
    pub(super) fn dispatch_gameplay_rpc(
        &self,
        mut guard: FastMutexGuard<'_, WorldInner>,
        session: &ConnectionSession,
        ctx: &LoggedInRpcCtx<'_>,
    ) -> HandledRpc {
        let req = ctx.req;
        let norm_world_method = ctx.norm_world_method;
        let req_is_tm = ctx.req_is_tm;
        let uid = ctx.uid;
        let is_tm_realm = ctx.is_tm_realm;
        let now_ts = ctx.now_ts;
        let now_i64 = ctx.now_i64;

        // Route all Town, Chat/GM, Mail, Reward, Raffle, Shop, Copy/Battle, Arena, Sign & Online RPCs!
        {
            let WorldInner {
                ref store,
                ref mut gameplay,
                ..
            } = *guard;
            ensure_player_loaded_in_gameplay(store, gameplay, &self.data_store, uid);
        }
        let mut gp_req = to_gameplay_request(req);
        if ctx.chat_has_tm_prefix {
            for arg in &mut gp_req.args {
                if let DtoValue::Str(ref mut s) = arg {
                    let trimmed = s.trim_start();
                    if let Some(rest) = trimmed
                        .strip_prefix("/tm ")
                        .or_else(|| trimmed.strip_prefix("/TM "))
                    {
                        *s = rest.trim_start().to_string();
                    }
                }
            }
        }
        if is_tm_realm && !ctx.has_tm_profile {
            return Self::err_reply(req, "tm_user_not_created", now_i64);
        }
        if is_tm_realm && gp_req.method == "chat.sendWorld" {
            gp_req.method = "tmChat.sendWorld".to_string();
        } else if let Some(rest) = norm_world_method.strip_prefix("guild.") {
            gp_req.method = if req_is_tm {
                format!("tmCrossGuild.{rest}")
            } else {
                format!("crossGuild.{rest}")
            };
            if rest == "getMemberInfo" && req.args.len() == 1 {
                if let Some(target_uid) = req
                    .args
                    .first()
                    .and_then(Value::as_i64)
                    .filter(|&n| n > 0)
                    .map(|n| n as u64)
                {
                    if target_uid == uid {
                        gp_req.args.clear();
                    } else if let Some(tp) = guard.store.get_main_player(target_uid) {
                        gp_req.args =
                            vec![DtoValue::from(tp.server_id), DtoValue::from(tp.pid.clone())];
                    }
                }
            }
        } else if let Some(rest) = norm_world_method.strip_prefix("guildTech.") {
            gp_req.method = if req_is_tm {
                format!("tmCrossGuildTech.{rest}")
            } else {
                format!("crossGuildTech.{rest}")
            };
        }
        if norm_world_method.starts_with("chat.")
            && req.args.iter().any(|a| {
                a.as_str()
                    .map(|s| s.trim().to_ascii_lowercase().starts_with("/event reload"))
                    .unwrap_or(false)
            })
        {
            let WorldInner {
                ref store,
                ref mut gameplay,
                ..
            } = *guard;
            Self::sync_events_catalog_from_turso(store, gameplay, now_ts);
            if let Ok(Some(saved_events_json)) = store.get_kv_json("events_schedule") {
                gameplay.events_db.apply_persisted_json(&saved_events_json);
            }
        }
        // Sync the active scoped profile into the exact realm map (`players` vs `tm_players`)
        // and capture `pre_existing_hids` BEFORE dispatch so `/level` never emits `re.hero.new`
        // for an already-existing protagonist (Pillar 3.2)!
        let (pre_existing_hids, pre_role_sig) = guard
            .store
            .get_player(uid)
            .map(|p| {
                (
                    p.heroes.keys().copied().collect::<BTreeSet<u64>>(),
                    (p.uname.clone(), p.level, p.vip, p.utid),
                )
            })
            .unwrap_or_default();
        {
            let WorldInner {
                ref store,
                ref mut gameplay,
                ref mut hydrated_revisions,
                ..
            } = *guard;
            if let Some(active_prof) = store.get_player(uid) {
                let cur_sig: HydratedProfileSig = (
                    active_prof.revision,
                    active_prof.currency(gserver_player::CurrencyType::Execution),
                    active_prof.currency(gserver_player::CurrencyType::Energy),
                    active_prof.currency(gserver_player::CurrencyType::Gold),
                    active_prof.currency(gserver_player::CurrencyType::Copper),
                );
                let already_current = gameplay.players_map(is_tm_realm).contains_key(&uid)
                    && hydrated_revisions.get(&(uid, is_tm_realm)).copied() == Some(cur_sig);
                if !already_current {
                    let mut gp_p =
                        profile_to_gameplay_state_with_store(active_prof, Some(&self.data_store));
                    gp_p.is_tm = is_tm_realm;
                    if let Some(prev) = gameplay
                        .players_map(is_tm_realm)
                        .get(&uid)
                        .or_else(|| gameplay.players.get(&uid))
                    {
                        gp_p.guild_id = prev.guild_id;
                        gp_p.cross_guild_id = prev.cross_guild_id;
                        gp_p.online_accum_secs = gp_p.online_accum_secs.max(prev.online_accum_secs);
                        gp_p.chat_ban_until = prev.chat_ban_until;
                    }
                    gameplay.register_player(gp_p);
                    hydrated_revisions.insert((uid, is_tm_realm), cur_sig);
                }
                if !is_tm_realm
                    && matches!(
                        norm_world_method,
                        "dailytask.getInfo" | "dailytask.getDailyTaskInfo"
                    )
                    && active_prof.buy_copper_accum > 0
                    && active_prof.buy_copper_time > 0
                    && gserver_gameplay::battle_copy::utc7_day_index(active_prof.buy_copper_time)
                        == gserver_gameplay::battle_copy::utc7_day_index(now_ts)
                {
                    gameplay.daily_task.ensure_min_progress(uid, 12, 1, now_ts);
                }
            }
        }
        // Regular Lv30 `guild.createGuild` costs 500 Gold (arg1==1) or 500,000 Copper (arg1==0),
        // whereas `CrossGuildEngine::BUILD_COST_COPPER` is 500,000,000 for Lv120 CrossGuild.
        let mut regular_guild_create_snapshot: Option<(i64, i64, i64)> = None;
        if norm_world_method == "guild.createGuild" {
            let use_gold = req.args.get(1).and_then(Value::as_i64) == Some(1);
            if let Some(gp_p) = guard.gameplay.players.get_mut(&uid) {
                let orig_gold = gp_p.gold;
                let orig_copper = gp_p.copper;
                if use_gold {
                    if orig_gold < 500 {
                        return Self::err_reply(req, "insufficient_currency:gold", now_i64);
                    }
                    gp_p.gold -= 500;
                    gp_p.copper = orig_copper.saturating_add(500_000_000);
                    regular_guild_create_snapshot = Some((orig_gold, orig_copper, orig_copper));
                } else if orig_copper >= 500_000 {
                    let target_copper = orig_copper - 500_000;
                    gp_p.copper = target_copper.saturating_add(500_000_000);
                    regular_guild_create_snapshot = Some((orig_gold, orig_copper, target_copper));
                }
            }
        }
        let prev_events_ver = guard.gameplay.events_db.conf_version;
        let outcome = guard
            .gameplay
            .dispatch_in_realm(uid, is_tm_realm, &gp_req, now_ts);
        if let Some((orig_gold, orig_copper, expected_after_copper)) = regular_guild_create_snapshot
        {
            let created_ok = outcome.response.err == "ok"
                && outcome.response.ret.get("ret").and_then(|v| v.as_str()) == Some("ok");
            if let Some(gp_p) = guard.gameplay.players.get_mut(&uid) {
                if created_ok {
                    gp_p.copper = expected_after_copper;
                } else {
                    gp_p.gold = orig_gold;
                    gp_p.copper = orig_copper;
                }
            }
        }
        if guard.gameplay.events_db.conf_version != prev_events_ver {
            let rendered = guard.gameplay.events_db.to_persisted_json(now_ts);
            let _ = guard
                .store
                .set_kv_json("events_schedule", &rendered, now_ts);
        }

        if outcome.response.err == "unsupported_method" {
            if self.config.strict_rpc {
                return Self::err_reply(req, "unsupported_method", now_i64);
            }
            return Self::ok_reply(req, session, Value::empty_array(), now_i64);
        }

        // Pillar 2.2.2: Persist state changes back to `PlayerStore` strictly scoped by `(uid, is_tm)`!
        // Peer pushes from chat/town/arena/mail/guild NEVER write TM `PlayerState` onto Mainline or vice versa.
        let is_pure_readonly = regular_guild_create_snapshot.is_none()
            && outcome.client_pushes.is_empty()
            && outcome.peer_pushes.is_empty()
            && matches!(
                norm_world_method,
                "chat.getWorldLastMsgs"
                    | "chat.getGuildLastMsgs"
                    | "chat.getPersonalLastMsgs"
                    | "chat.getCountryLastMsgs"
                    | "chat.getCrossServerLastMsgs"
                    | "chat.getCrossGuildLastMsgs"
                    | "chat.getTimeMachineLastMsgs"
                    | "chat.getLastMainPop"
                    | "tmChat.getCrossGuildLastMsgs"
                    | "mail.getMailBoxList"
                    | "mail.getMailList"
                    | "mail.getMailDetail"
                    | "tmMail.getMailBoxList"
                    | "tmMail.getMailList"
                    | "tmMail.getMailDetail"
                    | "reward.getRewardList"
                    | "tmReward.getRewardList"
                    | "activity.getActivityConf"
                    | "town.getBuildingInfo"
                    | "crossGuild.getGuildList"
                    | "crossGuild.getMemberList"
                    | "crossGuild.getGuildInfo"
                    | "crossGuild.getMemberInfo"
                    | "guild.getGuildList"
                    | "guild.getMemberList"
                    | "guild.getGuildInfo"
                    | "guild.getMemberInfo"
                    | "copy.getCopyList"
                    | "copy.getList"
            );
        let mut pending_role_updates: BTreeMap<String, Vec<RoleSummary>> = BTreeMap::new();
        if outcome.response.err == "ok" && !is_pure_readonly {
            let mut dirty_records: BTreeSet<(u64, bool)> = BTreeSet::new();
            dirty_records.insert((uid, is_tm_realm));

            let mut shared_engine_peer_uids: BTreeSet<u64> = BTreeSet::new();
            if is_tm_realm {
                // Persist shared account-level `gp_arena` / `gp_mail` onto `main_profile.raffle_state`
                // without touching Mainline currencies, bag, heroes, raffle, shop, or tasks.
                shared_engine_peer_uids.insert(uid);
            }
            for &(peer_uid, ref pkt) in &outcome.peer_pushes {
                if peer_uid != uid
                    && (pkt.callback_name.contains("mail.") || pkt.callback_name.contains("arena."))
                {
                    shared_engine_peer_uids.insert(peer_uid);
                }
            }

            if is_mutating_cross_guild_method(norm_world_method) {
                let cg_json = dto_to_player_json(&guard.gameplay.cross_guild.export_world_state());
                let _ = guard.store.save_cross_guild_state(now_ts, cg_json);
                let changed_uids: Vec<u64> = guard
                    .gameplay
                    .players
                    .iter()
                    .filter_map(|(&pu, gp)| {
                        let stored_cg = guard
                            .store
                            .get_main_player(pu)
                            .map_or(0, |p| p.cross_guild_id);
                        (gp.cross_guild_id != stored_cg).then_some(pu)
                    })
                    .collect();
                for cu in changed_uids {
                    dirty_records.insert((cu, false));
                }
            }

            for (dirty_uid, dirty_is_tm) in dirty_records {
                guard.store.set_tm_scope(dirty_is_tm);
                let WorldInner {
                    ref mut store,
                    ref gameplay,
                    ..
                } = *guard;
                let Some(gp_state) = gameplay.players_map(dirty_is_tm).get(&dirty_uid).cloned()
                else {
                    continue;
                };
                if gp_state.is_tm != dirty_is_tm {
                    continue;
                }
                let copy_prog =
                    dto_to_player_json(&gameplay.copy.export_player_progress(dirty_uid));
                let raffle_opt = if dirty_is_tm {
                    gameplay.tm_raffle.export_state(dirty_uid)
                } else {
                    gameplay.raffle.export_state(dirty_uid)
                };
                let pid_opt = store.get_main_player(dirty_uid).map(|p| p.pid.clone());
                let _ = store.mutate_player(dirty_uid, now_ts, |profile| {
                    sync_gameplay_back_to_profile(&gp_state, profile, now_ts);
                    if let PlayerJson::Object(mut cp_map) = copy_prog {
                        if dirty_is_tm {
                            let mut tm_only = BTreeMap::new();
                            if let Some(tm_v) = cp_map.remove("tm") {
                                tm_only.insert("tm".to_owned(), tm_v);
                            }
                            profile.copy_progress = tm_only;
                        } else {
                            if profile.tm_profile.is_some() {
                                cp_map.remove("tm");
                            }
                            profile.copy_progress = cp_map;
                        }
                    }
                    if let Some(ref rst) = raffle_opt {
                        export_raffle_state_to_profile(rst, profile);
                    }
                    export_gameplay_engines_to_profile(gameplay, dirty_uid, profile);
                    Ok(())
                });
                let refreshed_squad = guard.store.get_player(dirty_uid).map(|updated_prof| {
                    let new_sig: HydratedProfileSig = (
                        updated_prof.revision,
                        updated_prof.currency(gserver_player::CurrencyType::Execution),
                        updated_prof.currency(gserver_player::CurrencyType::Energy),
                        updated_prof.currency(gserver_player::CurrencyType::Gold),
                        updated_prof.currency(gserver_player::CurrencyType::Copper),
                    );
                    let mut sq = updated_prof.build_squad_calc_input();
                    sq.is_tm = dirty_is_tm;
                    (new_sig, sq)
                });
                if let Some((new_sig, sq)) = refreshed_squad {
                    guard
                        .hydrated_revisions
                        .insert((dirty_uid, dirty_is_tm), new_sig);
                    if let Some(gp_live) = guard
                        .gameplay
                        .players_map_mut(dirty_is_tm)
                        .get_mut(&dirty_uid)
                    {
                        gp_live.roster.set_squad_base(sq);
                    }
                }
                let role_changed = !dirty_is_tm
                    && (dirty_uid != uid
                        || (
                            gp_state.uname.as_str(),
                            gp_state.level,
                            gp_state.vip,
                            gp_state.utid,
                        ) != (
                            pre_role_sig.0.as_str(),
                            pre_role_sig.1,
                            pre_role_sig.2,
                            pre_role_sig.3,
                        ));
                if let (true, Some(pid)) = (role_changed, pid_opt.as_deref()) {
                    if let Some((r_pid, roles)) = Self::collect_mapi_roles(&guard.store, pid) {
                        pending_role_updates.insert(r_pid, roles);
                    }
                }
            }

            // Persist shared `gp_arena` / `gp_mail` snapshots onto Mainline container without mutating Mainline PlayerState
            if !shared_engine_peer_uids.is_empty() {
                guard.store.set_tm_scope(false);
                for suid in shared_engine_peer_uids {
                    if guard.store.get_main_player(suid).is_none() {
                        continue;
                    }
                    let WorldInner {
                        ref mut store,
                        ref gameplay,
                        ..
                    } = *guard;
                    let arena_opt = gameplay.arena.export_player_state(suid);
                    let mail_opt = gameplay.mail_center.export_player_state(suid);
                    let _ = store.mutate_player(suid, now_ts, |main_prof| {
                        for (k, opt) in [("gp_arena", arena_opt), ("gp_mail", mail_opt)] {
                            if let Some(v) = opt {
                                main_prof
                                    .raffle_state
                                    .insert(k.to_owned(), dto_to_player_json(&v));
                            } else {
                                main_prof.raffle_state.remove(k);
                            }
                        }
                        Ok(())
                    });
                }
            }
            guard.store.set_tm_scope(is_tm_realm);
        }

        let main_env = if outcome.response.err == "ok" {
            S2cEnvelope::ok_response(&req.callback_name, dto_to_amf3(&outcome.response.ret, true))
        } else {
            S2cEnvelope::error_response(&req.callback_name, outcome.response.err)
        }
        .with_token(session.session_token.clone())
        .with_time(now_i64);

        let converted_pushes: Vec<S2cEnvelope> = {
            let WorldInner {
                ref store,
                ref gameplay,
                ..
            } = *guard;
            let active_prof_ref = store.get_player(uid);
            let mut cached_user_update: Option<Value> = None;
            outcome
                .client_pushes
                .into_iter()
                .filter_map(|cp| {
                    if matches!(
                        cp.callback_name.as_str(),
                        "user.updateUser" | "tmUser.updateUser"
                    ) {
                        let payload = if let Some(ref cached) = cached_user_update {
                            cached.clone()
                        } else if let Some(p) = active_prof_ref {
                            let live_cg_id = gameplay
                                .cross_guild
                                .get_guild_for_player(uid)
                                .map_or(0, |g| g.guild_id);
                            let mut uj = p.to_vnsg2_user_update();
                            if let PlayerJson::Object(ref mut m) = uj {
                                m.insert("guild_id".to_string(), PlayerJson::from(live_cg_id));
                                m.insert(
                                    "cross_guild_id".to_string(),
                                    PlayerJson::from(live_cg_id),
                                );
                                m.insert(
                                    "tm_cross_guild_id".to_string(),
                                    PlayerJson::from(live_cg_id),
                                );
                            }
                            let val = player_json_to_amf3(&uj);
                            cached_user_update = Some(val.clone());
                            val
                        } else {
                            dto_to_amf3(&cp.ret, true)
                        };
                        return Some(
                            S2cEnvelope::push(cp.callback_name, payload).with_time(cp.time as i64),
                        );
                    }
                    if matches!(cp.callback_name.as_str(), "re.hero.new" | "re.tmHero.new") {
                        if let Some(map) = cp.ret.as_map() {
                            let mut kept = Vec::new();
                            for (k, v) in map {
                                let hid_opt = k.parse::<u64>().ok();
                                if hid_opt.is_some_and(|h| pre_existing_hids.contains(&h)) {
                                    // Pillar 3.2: NEVER emit `re.hero.new` for an already-existing
                                    // hero (e.g. protagonist on `/level`), which would wipe
                                    // `formationPos` & `armInfo` on Lua client!
                                    continue;
                                }
                                let val_amf = hid_opt
                                    .and_then(|h| {
                                        active_prof_ref.and_then(|prof| prof.heroes.get(&h))
                                    })
                                    .map(|h| player_json_to_amf3(&h.to_vnsg2_hero_info()))
                                    .unwrap_or_else(|| dto_to_amf3(v, true));
                                kept.push((k.clone(), val_amf));
                            }
                            if kept.is_empty() {
                                return None;
                            }
                            return Some(
                                S2cEnvelope::push(cp.callback_name, Value::map(kept))
                                    .with_time(cp.time as i64),
                            );
                        }
                    }
                    Some(
                        S2cEnvelope::push(cp.callback_name, dto_to_amf3(&cp.ret, true))
                            .with_time(cp.time as i64),
                    )
                })
                .collect()
        };
        let caller_envelopes = assemble_ordered_caller_envelopes(main_env, converted_pushes);

        let peer_envelopes = outcome
            .peer_pushes
            .into_iter()
            .map(|(target_uid, pp)| {
                (
                    target_uid,
                    S2cEnvelope::push(pp.callback_name, dto_to_amf3(&pp.ret, true))
                        .with_time(pp.time as i64),
                )
            })
            .collect();

        drop(guard);
        for (r_pid, roles) in pending_role_updates {
            self.mapi.set_roles_for_pid(r_pid, roles);
        }

        HandledRpc {
            caller_envelopes,
            peer_envelopes,
        }
    }
}

fn is_mutating_cross_guild_method(norm_method: &str) -> bool {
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

pub(super) fn ensure_player_loaded_in_gameplay(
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

pub(super) fn gp_register_and_role(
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
