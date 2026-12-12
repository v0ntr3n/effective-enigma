//! GameplayEngine realm hydration, dispatch, writeback & ordered envelope assembly.

use std::collections::{BTreeMap, BTreeSet};

use rustc_hash::FxHashMap;

use gserver_data::GameDataStore;
use gserver_gameplay::engine::GameplayEngine;
use gserver_gameplay::protocol::DtoValue;
use gserver_gameplay::state_sync::{
    dto_to_amf3, dto_to_player_json, export_gameplay_engines_to_profile,
    export_raffle_state_to_profile, player_json_to_amf3, profile_to_gameplay_state_with_store,
    sync_gameplay_back_to_profile, to_gameplay_request,
};
use gserver_http::RoleSummary;
use gserver_player::{JsonValue as PlayerJson, PlayerStore};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use crate::world_rpcs::{err_reply, ok_reply, WorldRpcOutput};

pub mod event_task_credits;
mod helpers;
pub use event_task_credits::{
    apply_event_task_credits, build_daily_event_task_map_amf, EIGHT_YEARS_TASKS, NINE_YEARS_TASKS,
    SECRET_EDICT_TASKS,
};
use helpers::is_mutating_cross_guild_method;
pub use helpers::{
    apply_daily_task_credits, assemble_ordered_caller_envelopes,
    assemble_ordered_caller_envelopes_for_method, collect_mapi_roles, daily_task_credits_for_rpc,
    ensure_player_loaded_in_gameplay, gp_register_and_role, sync_events_catalog_from_turso,
    DailyTaskCreditCtx,
};

pub type HydratedProfileSig = (u64, u64, u64, u64, u64);

pub struct GameplayDispatchEnv<'a> {
    pub store: &'a mut PlayerStore,
    pub gameplay: &'a mut GameplayEngine,
    pub hydrated_revisions: &'a mut FxHashMap<(u64, bool), HydratedProfileSig>,
    pub data_store: &'a GameDataStore,
    pub strict_rpc: bool,
    pub req: &'a RpcRequest,
    pub norm_world_method: &'a str,
    pub req_is_tm: bool,
    pub uid: u64,
    pub has_tm_profile: bool,
    pub chat_has_tm_prefix: bool,
    pub is_tm_realm: bool,
    pub is_tm_wire_or_realm: bool,
    pub session_token: &'a str,
    pub now_ts: u64,
    pub now_i64: i64,
}

pub struct GameplayDispatchOutput {
    pub output: WorldRpcOutput,
    pub pending_role_updates: BTreeMap<String, Vec<RoleSummary>>,
}

impl GameplayDispatchOutput {
    pub fn from_world(output: WorldRpcOutput) -> Self {
        Self {
            output,
            pending_role_updates: BTreeMap::new(),
        }
    }
}

pub fn dispatch_gameplay_rpc(env: &mut GameplayDispatchEnv<'_>) -> GameplayDispatchOutput {
    let req = env.req;
    let norm_world_method = env.norm_world_method;
    let req_is_tm = env.req_is_tm;
    let uid = env.uid;
    let is_tm_realm = env.is_tm_realm;
    let now_ts = env.now_ts;
    let now_i64 = env.now_i64;

    // Route all Town, Chat/GM, Mail, Reward, Raffle, Shop, Copy/Battle, Arena, Sign & Online RPCs!
    {
        ensure_player_loaded_in_gameplay(env.store, env.gameplay, env.data_store, uid);
    }
    let mut gp_req = to_gameplay_request(req);
    if env.chat_has_tm_prefix {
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
    if is_tm_realm && !env.has_tm_profile {
        return GameplayDispatchOutput::from_world(err_reply(req, "tm_user_not_created", now_i64));
    }
    if is_tm_realm && gp_req.method == "chat.sendWorld" {
        gp_req.method = "tmChat.sendWorld".to_string();
    } else if let Some(rest) = norm_world_method.strip_prefix("guild.") {
        gp_req.method = if req_is_tm {
            format!("tmCrossGuild.{rest}")
        } else {
            format!("crossGuild.{rest}")
        };
        if matches!(
            rest,
            "getMemberInfo" | "kickMember" | "setMemberType" | "transPresident"
        ) && !req.args.is_empty()
        {
            if let Some(target_uid) = req
                .args
                .first()
                .and_then(Value::as_i64)
                .filter(|&n| n > 0)
                .map(|n| n as u64)
            {
                if rest == "getMemberInfo" && req.args.len() == 1 && target_uid == uid {
                    gp_req.args.clear();
                } else if (rest != "setMemberType" && req.args.len() == 1)
                    || (rest == "setMemberType" && req.args.len() == 2)
                {
                    if let Some(tp) = env.store.get_main_player(target_uid) {
                        let mut mapped =
                            vec![DtoValue::from(tp.server_id), DtoValue::from(tp.pid.clone())];
                        if rest == "setMemberType" {
                            if let Some(nt) = gp_req.args.get(1).cloned() {
                                mapped.push(nt);
                            }
                        }
                        gp_req.args = mapped;
                    }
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
        sync_events_catalog_from_turso(env.store, env.gameplay, now_ts);
        if let Ok(Some(saved_events_json)) = env.store.get_kv_json("events_schedule") {
            env.gameplay
                .events_db
                .apply_persisted_json(&saved_events_json);
        }
    }
    // Sync the active scoped profile into the exact realm map (`players` vs `tm_players`)
    // and capture `pre_existing_hids` BEFORE dispatch so `/level` never emits `re.hero.new`
    // for an already-existing protagonist (Pillar 3.2)!
    let (pre_existing_hids, pre_role_sig) = (*env.store)
        .get_player(uid)
        .map(|p| {
            (
                p.heroes.keys().copied().collect::<BTreeSet<u64>>(),
                (p.uname.clone(), p.level, p.vip, p.utid),
            )
        })
        .unwrap_or_default();
    {
        let (store, gameplay, hydrated_revisions) = (
            &mut *env.store,
            &mut *env.gameplay,
            &mut *env.hydrated_revisions,
        );
        let _ = (&store, &gameplay, &hydrated_revisions);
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
                    profile_to_gameplay_state_with_store(active_prof, Some(env.data_store));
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
        if let Some(gp_p) = env.gameplay.players.get_mut(&uid) {
            let orig_gold = gp_p.gold;
            let orig_copper = gp_p.copper;
            if use_gold {
                if orig_gold < 500 {
                    return GameplayDispatchOutput::from_world(err_reply(
                        req,
                        "insufficient_currency:gold",
                        now_i64,
                    ));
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
    let prev_events_ver = env.gameplay.events_db.conf_version;
    let outcome = env
        .gameplay
        .dispatch_in_realm(uid, is_tm_realm, &gp_req, now_ts);
    if let Some((orig_gold, orig_copper, expected_after_copper)) = regular_guild_create_snapshot {
        let created_ok = outcome.response.err == "ok"
            && outcome.response.ret.get("ret").and_then(|v| v.as_str()) == Some("ok");
        if let Some(gp_p) = env.gameplay.players.get_mut(&uid) {
            if created_ok {
                gp_p.copper = expected_after_copper;
            } else {
                gp_p.gold = orig_gold;
                gp_p.copper = orig_copper;
            }
        }
    }
    if env.gameplay.events_db.conf_version != prev_events_ver {
        let rendered = env.gameplay.events_db.to_persisted_json(now_ts);
        let _ = env.store.set_kv_json("events_schedule", &rendered, now_ts);
    }

    if outcome.response.err == "unsupported_method" {
        if env.strict_rpc {
            return GameplayDispatchOutput::from_world(err_reply(
                req,
                "unsupported_method",
                now_i64,
            ));
        }
        let mut out = ok_reply(req, env.session_token, Value::empty_array(), now_i64);
        apply_daily_task_credits(
            env.store,
            env.gameplay,
            &DailyTaskCreditCtx {
                uid,
                is_tm_realm,
                norm_method: norm_world_method,
                req,
                ret: None,
                now_ts,
            },
            &mut out.caller_envelopes,
        );
        return GameplayDispatchOutput::from_world(out);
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
            let cg_json = dto_to_player_json(&env.gameplay.cross_guild.export_world_state());
            let _ = env.store.save_cross_guild_state(now_ts, cg_json);
            let changed_uids: Vec<u64> = env
                .gameplay
                .players
                .iter()
                .filter_map(|(&pu, gp)| {
                    let stored_cg = (*env.store)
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
            env.store.set_tm_scope(dirty_is_tm);
            let (store, gameplay, hydrated_revisions) = (
                &mut *env.store,
                &mut *env.gameplay,
                &mut *env.hydrated_revisions,
            );
            let _ = (&store, &gameplay, &hydrated_revisions);
            let Some(gp_state) = gameplay.players_map(dirty_is_tm).get(&dirty_uid).cloned() else {
                continue;
            };
            if gp_state.is_tm != dirty_is_tm {
                continue;
            }
            let copy_prog = dto_to_player_json(&gameplay.copy.export_player_progress(dirty_uid));
            let raffle_opt = if dirty_is_tm {
                gameplay.tm_raffle.export_state(dirty_uid)
            } else {
                gameplay.raffle.export_state(dirty_uid)
            };
            let pid_opt = store.get_main_player(dirty_uid).map(|p| p.pid.clone());
            let _ = store.mutate_player_in_place(dirty_uid, now_ts, |profile| {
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
            });
            let refreshed_squad = env.store.get_player(dirty_uid).map(|updated_prof| {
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
                env.hydrated_revisions
                    .insert((dirty_uid, dirty_is_tm), new_sig);
                if let Some(gp_live) = env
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
                if let Some((r_pid, roles)) = collect_mapi_roles(env.store, pid) {
                    pending_role_updates.insert(r_pid, roles);
                }
            }
        }

        // Persist shared `gp_arena` / `gp_mail` snapshots onto Mainline container without mutating Mainline PlayerState
        if !shared_engine_peer_uids.is_empty() {
            env.store.set_tm_scope(false);
            for suid in shared_engine_peer_uids {
                if env.store.get_main_player(suid).is_none() {
                    continue;
                }
                let (store, gameplay, hydrated_revisions) = (
                    &mut *env.store,
                    &mut *env.gameplay,
                    &mut *env.hydrated_revisions,
                );
                let _ = (&store, &gameplay, &hydrated_revisions);
                let arena_opt = gameplay.arena.export_player_state(suid);
                let mail_opt = gameplay.mail_center.export_player_state(suid);
                let _ = store.mutate_player_in_place(suid, now_ts, |main_prof| {
                    for (k, opt) in [("gp_arena", arena_opt), ("gp_mail", mail_opt)] {
                        if let Some(v) = opt {
                            main_prof
                                .raffle_state
                                .insert(k.to_owned(), dto_to_player_json(&v));
                        } else {
                            main_prof.raffle_state.remove(k);
                        }
                    }
                });
            }
        }
        env.store.set_tm_scope(is_tm_realm);
    }

    let (migrated_tm_box_pushes, replace_stale_tm_bag_push) =
        helpers::migrate_stranded_tm_box_pushes(
            env.store,
            env.hydrated_revisions,
            uid,
            is_tm_realm,
            env.has_tm_profile,
            now_ts,
            now_i64,
        );

    let main_env = if outcome.response.err == "ok" {
        S2cEnvelope::ok_response(&req.callback_name, dto_to_amf3(&outcome.response.ret, true))
    } else {
        S2cEnvelope::error_response(&req.callback_name, outcome.response.err)
    }
    .with_token(env.session_token.to_string())
    .with_time(now_i64);

    let mut converted_pushes: Vec<S2cEnvelope> = {
        let (store, gameplay, hydrated_revisions) = (
            &mut *env.store,
            &mut *env.gameplay,
            &mut *env.hydrated_revisions,
        );
        let _ = (&store, &gameplay, &hydrated_revisions);
        let active_prof_ref = store.get_player(uid);
        let mut cached_user_update: Option<Value> = None;
        outcome
            .client_pushes
            .into_iter()
            .filter_map(|cp| {
                if replace_stale_tm_bag_push && cp.callback_name == "tmBag.update" {
                    return None;
                }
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
                            m.insert("cross_guild_id".to_string(), PlayerJson::from(live_cg_id));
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
                                .and_then(|h| active_prof_ref.and_then(|prof| prof.heroes.get(&h)))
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
    converted_pushes.extend(migrated_tm_box_pushes);
    let caller_envelopes =
        assemble_ordered_caller_envelopes_for_method(norm_world_method, main_env, converted_pushes);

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

    GameplayDispatchOutput {
        output: WorldRpcOutput {
            caller_envelopes,
            peer_envelopes,
        },
        pending_role_updates,
    }
}
