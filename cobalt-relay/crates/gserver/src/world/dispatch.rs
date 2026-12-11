//! Top-level RPC dispatcher coordinating Stage A auth, Stage B static cache, player RPCs,
//! world RPCs, and GameplayEngine dispatch.

use gserver_events::gameplay_dispatch::{DailyTaskCreditCtx, HydratedProfileSig};
use gserver_events::{normalize_player_method, try_handle_player_rpc};
use gserver_gameplay::state_sync::dto_to_amf3;
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use super::{
    is_allowed_secondary_rpc, ConnectionSession, HandledRpc, LoggedInRpcCtx, ServerWorld,
    WorldInner,
};

fn rewrite_tm_envelopes(envelopes: &mut [S2cEnvelope]) {
    for env in envelopes {
        if let Some(ref mut cb) = env.callback_name {
            match cb.as_str() {
                "user.updateUser" => *cb = "tmUser.updateUser".to_string(),
                "bag.update" => *cb = "tmBag.update".to_string(),
                "re.hero.new" => *cb = "re.tmHero.new".to_string(),
                "re.dress.addDress" => *cb = "re.tmDress.addDress".to_string(),
                "re.dresshero.addDress" => *cb = "re.tmDresshero.addDress".to_string(),
                "re.heroSkin.addSkin" => *cb = "re.tmHeroSkin.addSkin".to_string(),
                "re.heroTitle.getNewHeroTitle" => {
                    *cb = "re.tmHeroTitle.getNewHeroTitle".to_string();
                }
                "dailytask.updateTask" => *cb = "tmDailytask.updateTask".to_string(),
                _ => {}
            }
        }
    }
}

impl ServerWorld {
    /// Checks `last_daily_reset_day` in O(1) for `(uid, is_tm_realm)` and, whenever a new UTC+7
    /// calendar day has begun, rolls over BOTH `PlayerProfile` AND all `GameplayEngine` subsystems
    /// atomically and persists the rolled-over snapshots back to `PlayerStore`.
    pub(super) fn ensure_player_daily_rollover(
        &self,
        guard: &mut WorldInner,
        uid: u64,
        is_tm_realm: bool,
        now_ts: u64,
    ) {
        let prev_scope = guard.store.is_tm_scope();
        guard.store.set_tm_scope(is_tm_realm);
        let needs_rollover = guard
            .store
            .get_player(uid)
            .is_some_and(|p| p.needs_daily_rollover(now_ts));
        if !needs_rollover {
            guard.store.set_tm_scope(prev_scope);
            return;
        }
        {
            let WorldInner {
                ref store,
                ref mut gameplay,
                ..
            } = *guard;
            gserver_events::gameplay_dispatch::ensure_player_loaded_in_gameplay(
                store,
                gameplay,
                &self.data_store,
                uid,
            );
        }
        guard
            .gameplay
            .rollover_player_daily(uid, is_tm_realm, now_ts);
        let copy_prog = gserver_gameplay::state_sync::dto_to_player_json(
            &guard.gameplay.copy.export_player_progress(uid),
        );
        let raffle_opt = if is_tm_realm {
            guard.gameplay.tm_raffle.export_state(uid)
        } else {
            guard.gameplay.raffle.export_state(uid)
        };
        let WorldInner {
            ref mut store,
            ref gameplay,
            ref mut hydrated_revisions,
            ..
        } = *guard;
        let _ = store.mutate_player_in_place(uid, now_ts, |profile| {
            profile.rollover_daily_if_needed(now_ts);
            if let gserver_player::JsonValue::Object(mut cp_map) = copy_prog {
                if is_tm_realm {
                    let mut tm_only = std::collections::BTreeMap::new();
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
                gserver_gameplay::state_sync::export_raffle_state_to_profile(rst, profile);
            }
            gserver_gameplay::state_sync::export_gameplay_engines_to_profile(
                gameplay, uid, profile,
            );
        });
        hydrated_revisions.remove(&(uid, is_tm_realm));
        store.set_tm_scope(prev_scope);
    }

    pub(super) fn ensure_player_daily_rollover_all_realms(
        &self,
        guard: &mut WorldInner,
        uid: u64,
        now_ts: u64,
    ) {
        let has_tm = guard
            .store
            .get_main_player(uid)
            .is_some_and(|p| p.tm_profile.is_some());
        self.ensure_player_daily_rollover(guard, uid, false, now_ts);
        if has_tm {
            self.ensure_player_daily_rollover(guard, uid, true, now_ts);
        }
    }

    pub fn handle_rpc(&self, session: &mut ConnectionSession, req: &RpcRequest) -> HandledRpc {
        self.handle_rpc_at(session, req, Self::now_unix_secs())
    }

    pub fn handle_rpc_at(
        &self,
        session: &mut ConnectionSession,
        req: &RpcRequest,
        now_ts: u64,
    ) -> HandledRpc {
        let now_i64 = now_ts as i64;

        if matches!(req.method.as_str(), "ping" | "user.ping" | "tmUser.ping") {
            return HandledRpc {
                caller_envelopes: vec![S2cEnvelope::ping().with_time(now_i64)],
                peer_envelopes: Vec::new(),
            };
        }

        let (norm_world_method, req_is_tm) = normalize_player_method(&req.method);

        if norm_world_method == "user.login" {
            return self.handle_user_login(session, req, req_is_tm, now_ts, now_i64);
        }

        if Self::is_stage_a_rpc(&norm_world_method) {
            return self.handle_stage_a_rpc(
                session,
                req,
                &norm_world_method,
                req_is_tm,
                now_ts,
                now_i64,
            );
        }

        let mut guard = self.inner.lock();
        guard.store.set_tm_scope(false);

        let Some(uid) = session.logged_in_uid else {
            return Self::err_reply(req, "user_not_logged_in", now_i64);
        };
        if self.config.strict_session && req.token != session.session_token {
            return Self::err_reply(req, "invalid_session_token", now_i64);
        }
        if session.is_secondary_channel && !is_allowed_secondary_rpc(&norm_world_method) {
            return Self::err_reply(req, "secondary_channel_forbidden", now_i64);
        }

        if let Some(handled) = Self::apply_logged_in_session_lifecycle(
            session,
            req,
            &norm_world_method,
            req_is_tm,
            now_i64,
        ) {
            return handled;
        }

        let has_tm_profile = guard
            .store
            .get_main_player(uid)
            .is_some_and(|mp| mp.tm_profile.is_some());
        let chat_has_tm_prefix = norm_world_method.starts_with("chat.")
            && req.args.iter().any(|a| {
                a.as_str().is_some_and(|s| {
                    let trimmed = s.trim_start();
                    trimmed.starts_with("/tm ") || trimmed.starts_with("/TM ")
                })
            });
        let is_mainline_or_cross_server_rpc = matches!(
            req.method.as_str(),
            "tmTimeMachine.getInfo"
                | "timeMachine.getInfo"
                | "tmChat.sendCrossGuild"
                | "tmChat.getCrossGuildLastMsgs"
        ) || matches!(
            norm_world_method.as_str(),
            "timeMachine.getInfo" | "chat.sendCrossGuild" | "chat.getCrossGuildLastMsgs"
        ) || norm_world_method.starts_with("crossGuild.")
            || norm_world_method.starts_with("crossGuildTech.")
            || norm_world_method.starts_with("crossGuildWar.")
            || norm_world_method.starts_with("guild.")
            || norm_world_method.starts_with("guildTech.")
            || norm_world_method.starts_with("top.")
            || norm_world_method.starts_with("praise.")
            || norm_world_method.starts_with("heroLegend.")
            || norm_world_method.starts_with("heroLegendCopy.")
            || (!req_is_tm
                && (norm_world_method.starts_with("onlineFestival")
                    || norm_world_method == "pay.instantBuy"
                    || norm_world_method.starts_with("activity8Years.")
                    || norm_world_method.starts_with("activity9Years.")
                    || norm_world_method.starts_with("activitySecretEdict.")
                    || norm_world_method.starts_with("activityBattlePass.")
                    || norm_world_method.starts_with("activityDream.")
                    || norm_world_method.starts_with("activityDailyFundDraw.")
                    || norm_world_method.starts_with("activityHeroesTreasure.")
                    || norm_world_method.starts_with("activityPowerWheel.")
                    || norm_world_method.starts_with("activityFestival")
                    || norm_world_method.starts_with("activityTimeLimitGift.")
                    || norm_world_method.starts_with("activityWeekGift.")
                    || norm_world_method.starts_with("activityBack.")
                    || norm_world_method.starts_with("activityDoubleGift.")
                    || norm_world_method.starts_with("activitySevenDay")
                    || norm_world_method.starts_with("activityThirtyDay.")
                    || norm_world_method.starts_with("activityReturn")
                    || norm_world_method.starts_with("activitySign")
                    || norm_world_method.starts_with("activityHeroGift.")
                    || norm_world_method.starts_with("activityFirstGift.")
                    || norm_world_method.starts_with("activityGroupOn.")
                    || norm_world_method.starts_with("activityMonthFund.")
                    || norm_world_method.starts_with("activityWeekFund.")
                    || norm_world_method.starts_with("activityRecharge")
                    || norm_world_method.starts_with("activityConsume")
                    || norm_world_method.starts_with("activityTask.")
                    || norm_world_method.starts_with("activityActiveTaskShop.")
                    || norm_world_method.starts_with("activityDaily")
                    || norm_world_method.starts_with("activityQuarter.")
                    || norm_world_method.starts_with("activityWeekly.")
                    || norm_world_method.starts_with("activityMonthly.")
                    || norm_world_method.starts_with("activityBeauty.")
                    || norm_world_method.starts_with("activityStarPlayOpen.")
                    || norm_world_method.starts_with("activityStarPlaySignOpen.")
                    || norm_world_method.starts_with("activitySoulStoneRecruit.")
                    || norm_world_method.starts_with("activityTopAnimalRecruit.")
                    || norm_world_method.starts_with("activityFamousRaffle.")
                    || norm_world_method.starts_with("sign.")
                    || norm_world_method.starts_with("superSign.")
                    || norm_world_method.starts_with("monthCard.")
                    || norm_world_method.starts_with("weekGift.")
                    || norm_world_method.starts_with("growUp.")
                    || norm_world_method.starts_with("growthFund.")
                    || norm_world_method.starts_with("firstWeek.")
                    || norm_world_method.starts_with("loginGiveGold.")
                    || norm_world_method.starts_with("loginReward.")
                    || norm_world_method.starts_with("juBaoPen.")
                    || norm_world_method.starts_with("openCarnival")
                    || norm_world_method.starts_with("vipBenefit.")
                    || norm_world_method.starts_with("discount.")
                    || norm_world_method.starts_with("mergeDiscount.")));

        let explicit_tm_char_rpc = !is_mainline_or_cross_server_rpc
            && (req_is_tm
                || req.method.starts_with("timeMachine")
                || req.method.starts_with("traderShop.")
                || req.method.starts_with("ployGift."));
        let is_tm_realm = !is_mainline_or_cross_server_rpc
            && (session.is_tm || ((explicit_tm_char_rpc || chat_has_tm_prefix) && has_tm_profile));
        let is_tm_wire_or_realm = is_tm_realm || explicit_tm_char_rpc;
        guard.store.set_tm_scope(is_tm_realm);
        self.ensure_player_daily_rollover(&mut guard, uid, is_tm_realm, now_ts);

        // Keep realm-specific gameplay combat snapshot hydrated before player_rpcs combat helpers run.
        if !guard.gameplay.players_map(is_tm_realm).contains_key(&uid) {
            let WorldInner {
                ref store,
                ref mut gameplay,
                ..
            } = *guard;
            gserver_events::gameplay_dispatch::ensure_player_loaded_in_gameplay(
                store,
                gameplay,
                &self.data_store,
                uid,
            );
        }
        if let Some(cur_prof) = guard.store.get_player(uid).cloned() {
            let cur_sig: HydratedProfileSig = (
                cur_prof.revision,
                cur_prof.currency(gserver_player::CurrencyType::Execution),
                cur_prof.currency(gserver_player::CurrencyType::Energy),
                cur_prof.currency(gserver_player::CurrencyType::Gold),
                cur_prof.currency(gserver_player::CurrencyType::Copper),
            );
            let needs_hydrate = guard.hydrated_revisions.get(&(uid, is_tm_realm)).copied()
                != Some(cur_sig)
                || !guard.gameplay.players_map(is_tm_realm).contains_key(&uid);
            if needs_hydrate {
                let mut gp_state =
                    gserver_gameplay::state_sync::profile_to_gameplay_state_with_store(
                        &cur_prof,
                        Some(&self.data_store),
                    );
                gp_state.is_tm = is_tm_realm;
                guard.gameplay.register_player(gp_state);
                guard.hydrated_revisions.insert((uid, is_tm_realm), cur_sig);
            }
        }

        // Check `PlayerStore`-backed progression, bag, hero, squad, arming, forge & extended RPCs
        let WorldInner {
            ref mut store,
            ref mut gameplay,
            ..
        } = *guard;
        if let Some(player_res) =
            try_handle_player_rpc(store, gameplay, &self.data_store, uid, req, now_ts)
        {
            if matches!(
                norm_world_method.as_str(),
                "formation.getOtherPositionInfo" | "formation.getOtherServerPositionInfo"
            ) {
                if let Err(ref code) = player_res {
                    if code == "target_player_not_found" {
                        if let Some(target_uid) = req.args.first().and_then(Value::as_i64) {
                            if target_uid > 0 {
                                let tuid = target_uid as u64;
                                if let Some(snap_form) =
                                    self.bxh_snapshot.load().get_other_formation(tuid)
                                {
                                    return Self::ok_reply(req, session, snap_form, now_i64);
                                }
                                // Pillar 3.1: Fallback for NPC Arena Guards (`ArenaGuard_1..15`, UIDs 1..=15)
                                if let Some(guard_dto) =
                                    gameplay.arena.build_other_formation_dto(tuid, is_tm_realm)
                                {
                                    return Self::ok_reply(
                                        req,
                                        session,
                                        dto_to_amf3(&guard_dto, true),
                                        now_i64,
                                    );
                                }
                            }
                        }
                    }
                }
            }
            return match player_res {
                Ok(mut ok) => {
                    gserver_events::gameplay_dispatch::apply_daily_task_credits(
                        store,
                        gameplay,
                        &DailyTaskCreditCtx {
                            uid,
                            is_tm_realm,
                            norm_method: &norm_world_method,
                            req,
                            ret: Some(&ok.ret),
                            now_ts,
                        },
                        &mut ok.caller_pushes,
                    );
                    if is_tm_realm {
                        rewrite_tm_envelopes(&mut ok.caller_pushes);
                    }
                    let pending_roles = ok.refresh_roles_pid.as_deref().and_then(|pid| {
                        gserver_events::gameplay_dispatch::collect_mapi_roles(store, pid)
                    });
                    drop(guard);
                    if let Some((r_pid, roles)) = pending_roles {
                        self.mapi.set_roles_for_pid(r_pid, roles);
                    }
                    let mut main_env =
                        S2cEnvelope::ok_response(&req.callback_name, ok.ret).with_time(now_i64);
                    if !session.session_token.is_empty() {
                        main_env = main_env.with_token(session.session_token.clone());
                    }
                    let caller_envelopes =
                        gserver_events::gameplay_dispatch::assemble_ordered_caller_envelopes(
                            main_env,
                            ok.caller_pushes,
                        );
                    HandledRpc {
                        caller_envelopes,
                        peer_envelopes: ok.peer_pushes,
                    }
                }
                Err(code) => {
                    let norm_err = if code == "player_error:tm_user_not_created"
                        || (is_tm_realm
                            && !has_tm_profile
                            && code == "player_missing"
                            && store.get_main_player(uid).is_some())
                    {
                        "tm_user_not_created"
                    } else {
                        code.as_str()
                    };
                    Self::err_reply(req, norm_err, now_i64)
                }
            };
        }

        let missing_player_err =
            if is_tm_realm && !has_tm_profile && guard.store.get_main_player(uid).is_some() {
                "tm_user_not_created"
            } else {
                "player_missing"
            };

        let ctx = LoggedInRpcCtx {
            req,
            norm_world_method: &norm_world_method,
            req_is_tm,
            uid,
            has_tm_profile,
            chat_has_tm_prefix,
            is_tm_realm,
            is_tm_wire_or_realm,
            missing_player_err,
            now_ts,
            now_i64,
        };

        {
            let bxh_guard = self.bxh_snapshot.load();
            let online_peer_uids: Vec<u64> = self.peers.read().keys().copied().collect();
            let public_host = self.config.public_host.as_str();
            let bound_tcp_port = self.tcp_port();
            let WorldInner {
                ref mut store,
                ref mut gameplay,
                ref mut evaluates,
                ref mut eval_seq,
                ref mut secondary_grants,
                ref mut hydrated_revisions,
                ..
            } = *guard;
            let mut env = gserver_events::world_rpcs::WorldRpcEnv {
                store,
                gameplay,
                data_store: &self.data_store,
                bxh_snapshot: &bxh_guard,
                evaluates,
                eval_seq,
                secondary_grants,
                hydrated_revisions,
                online_peer_uids: &online_peer_uids,
                bound_tcp_port,
                public_host,
                req: ctx.req,
                norm_world_method: ctx.norm_world_method,
                req_is_tm: ctx.req_is_tm,
                uid: ctx.uid,
                has_tm_profile: ctx.has_tm_profile,
                is_tm_realm: ctx.is_tm_realm,
                is_tm_wire_or_realm: ctx.is_tm_wire_or_realm,
                missing_player_err: ctx.missing_player_err,
                session_token: &session.session_token,
                authenticated_pid: session.authenticated_pid.as_deref(),
                qid: &session.qid,
                group_id: &session.group_id,
                session_is_tm: session.is_tm,
                now_ts: ctx.now_ts,
                now_i64: ctx.now_i64,
            };
            if let Some(mut out) =
                gserver_events::world_rpcs::try_handle_logged_in_bootstrap_rpc(&mut env)
            {
                if ctx.is_tm_realm {
                    rewrite_tm_envelopes(&mut out.caller_envelopes);
                }
                return HandledRpc {
                    caller_envelopes: out.caller_envelopes,
                    peer_envelopes: out.peer_envelopes,
                };
            }
            if let Some(mut out) = gserver_events::world_rpcs::try_handle_world_rpc(&mut env) {
                let succeeded = out.caller_envelopes.iter().any(|e| e.err == "ok");
                if succeeded {
                    gserver_events::gameplay_dispatch::apply_daily_task_credits(
                        env.store,
                        env.gameplay,
                        &DailyTaskCreditCtx {
                            uid: ctx.uid,
                            is_tm_realm: ctx.is_tm_realm,
                            norm_method: ctx.norm_world_method,
                            req: ctx.req,
                            ret: None,
                            now_ts: ctx.now_ts,
                        },
                        &mut out.caller_envelopes,
                    );
                }
                if ctx.is_tm_realm {
                    rewrite_tm_envelopes(&mut out.caller_envelopes);
                }
                return HandledRpc {
                    caller_envelopes: out.caller_envelopes,
                    peer_envelopes: out.peer_envelopes,
                };
            }
        }

        if let Some(ret_val) = gserver_events::static_stage_b::stage_b_static_reply(
            ctx.norm_world_method,
            now_ts,
            now_i64,
        ) {
            let mut reply = Self::ok_reply(req, session, ret_val, now_i64);
            let WorldInner {
                ref mut store,
                ref mut gameplay,
                ..
            } = *guard;
            gserver_events::gameplay_dispatch::apply_daily_task_credits(
                store,
                gameplay,
                &DailyTaskCreditCtx {
                    uid: ctx.uid,
                    is_tm_realm: ctx.is_tm_realm,
                    norm_method: ctx.norm_world_method,
                    req: ctx.req,
                    ret: None,
                    now_ts: ctx.now_ts,
                },
                &mut reply.caller_envelopes,
            );
            return reply;
        }

        let gp_out = {
            let WorldInner {
                ref mut store,
                ref mut gameplay,
                ref mut hydrated_revisions,
                ..
            } = *guard;
            let mut gp_env = gserver_events::gameplay_dispatch::GameplayDispatchEnv {
                store,
                gameplay,
                hydrated_revisions,
                data_store: &self.data_store,
                strict_rpc: self.config.strict_rpc,
                req: ctx.req,
                norm_world_method: ctx.norm_world_method,
                req_is_tm: ctx.req_is_tm,
                uid: ctx.uid,
                has_tm_profile: ctx.has_tm_profile,
                chat_has_tm_prefix: ctx.chat_has_tm_prefix,
                is_tm_realm: ctx.is_tm_realm,
                is_tm_wire_or_realm: ctx.is_tm_wire_or_realm,
                session_token: &session.session_token,
                now_ts: ctx.now_ts,
                now_i64: ctx.now_i64,
            };
            gserver_events::gameplay_dispatch::dispatch_gameplay_rpc(&mut gp_env)
        };
        drop(guard);
        for (r_pid, roles) in gp_out.pending_role_updates {
            self.mapi.set_roles_for_pid(r_pid, roles);
        }
        HandledRpc {
            caller_envelopes: gp_out.output.caller_envelopes,
            peer_envelopes: gp_out.output.peer_envelopes,
        }
    }
}
