use super::*;
use crate::tivo_world_snapshot::{overlay_player_fields, TivoWorldSnapshot};
use gserver_gameplay::state_sync::u64_to_amf3;
use gserver_player::PlayerProfile;

fn build_worldarena_player_maps(
    snap: &TivoWorldSnapshot,
    now_ts: u64,
    p: &PlayerProfile,
    st: &BTreeMap<String, PlayerJson>,
) -> (
    BTreeMap<String, PlayerJson>,
    BTreeMap<String, PlayerJson>,
    Option<u64>,
) {
    let mut players = BTreeMap::new();
    let mut top_players = BTreeMap::new();
    if let Some(PlayerJson::Object(root)) = snap.rpc_rebased("worldarena.getWorldArenaInfo", now_ts)
    {
        if let Some(PlayerJson::Object(extra)) = root.get("extra") {
            if let Some(PlayerJson::Object(pm)) = extra.get("player") {
                players = pm.clone();
            }
            if let Some(PlayerJson::Object(tm)) = extra.get("topPlayer") {
                top_players = tm.clone();
            }
        }
    }

    let mut self_rank_key: Option<String> = None;
    for (rk, entry) in &mut players {
        if let PlayerJson::Object(ref mut obj) = entry {
            obj.insert("protect_time".into(), PlayerJson::from(0u32));
            if obj.get("self").and_then(PlayerJson::as_u64) == Some(1) {
                self_rank_key = Some(rk.clone());
            }
        }
    }
    if self_rank_key.is_none() {
        self_rank_key = players.keys().last().cloned();
    }

    let hp_percent = st_u64(st, "hp_percent", 10_000).clamp(1, 10_000);
    if let Some(ref cur_rk) = self_rank_key {
        if let Some(PlayerJson::Object(ref mut obj)) = players.get_mut(cur_rk) {
            overlay_player_fields(obj, p);
            obj.insert("self".into(), PlayerJson::from(1u32));
            obj.insert("hp_percent".into(), PlayerJson::from(hp_percent));
            obj.insert("protect_time".into(), PlayerJson::from(0u32));
            obj.insert("dress".into(), PlayerJson::from(p.dress_id.max(1)));
            obj.insert("htid".into(), PlayerJson::from(p.utid.max(1)));
        }
        let target_rank = st_u64(st, "my_rank", 0);
        if target_rank > 0 {
            let target_key = target_rank.to_string();
            if target_key != *cur_rk && players.contains_key(&target_key) {
                if let (Some(mut self_entry), Some(mut other_entry)) =
                    (players.remove(cur_rk), players.remove(&target_key))
                {
                    if let PlayerJson::Object(ref mut o) = other_entry {
                        o.insert("self".into(), PlayerJson::from(0u32));
                    }
                    if let PlayerJson::Object(ref mut s) = self_entry {
                        s.insert("self".into(), PlayerJson::from(1u32));
                    }
                    players.insert(cur_rk.clone(), other_entry);
                    players.insert(target_key.clone(), self_entry);
                    self_rank_key = Some(target_key);
                }
            }
        }
    }

    for rank_i in 1..=3u32 {
        let rk = rank_i.to_string();
        top_players.entry(rk).or_insert_with(|| {
            players
                .values()
                .nth((rank_i - 1) as usize)
                .cloned()
                .unwrap_or_else(|| {
                    PlayerJson::Object(BTreeMap::from([
                        ("server_id".into(), PlayerJson::from(2_900_161u32)),
                        ("server_name".into(), PlayerJson::from("s161")),
                        ("pid".into(), PlayerJson::from(7_100_000 + rank_i)),
                        ("uname".into(), PlayerJson::from(format!("CaoThủ_{rank_i}"))),
                        ("utid".into(), PlayerJson::from(17u32)),
                        ("htid".into(), PlayerJson::from(17u32)),
                        ("level".into(), PlayerJson::from(180u32)),
                        ("vip".into(), PlayerJson::from(12u32)),
                        ("fight_force".into(), PlayerJson::from("50000000")),
                        ("dress".into(), PlayerJson::from(1u32)),
                        ("hp_percent".into(), PlayerJson::from(10_000u32)),
                        ("protect_time".into(), PlayerJson::from(0u32)),
                        ("self".into(), PlayerJson::from(0u32)),
                    ]))
                })
        });
    }

    let cur_rank_num = self_rank_key.and_then(|k| k.parse::<u64>().ok());
    (players, top_players, cur_rank_num)
}

fn find_target_rank_by_pid(
    players: &BTreeMap<String, PlayerJson>,
    target_pid_str: &str,
    target_pid_u64: u64,
    cur_rank: Option<u64>,
) -> Option<u64> {
    if !target_pid_str.is_empty() {
        for (rk, entry) in players {
            let ep = entry.get("pid").and_then(|v| {
                v.as_str()
                    .map(str::to_owned)
                    .or_else(|| v.as_u64().map(|n| n.to_string()))
            });
            let is_self = entry.get("self").and_then(PlayerJson::as_u64) == Some(1);
            if !is_self
                && (ep.as_deref() == Some(target_pid_str)
                    || (target_pid_u64 > 0
                        && entry.get("pid").and_then(PlayerJson::as_u64) == Some(target_pid_u64)))
            {
                if let Ok(r) = rk.parse::<u64>() {
                    return Some(r);
                }
            }
        }
    }
    let my_r = cur_rank?;
    players
        .keys()
        .filter_map(|k| k.parse::<u64>().ok())
        .filter(|&r| r < my_r)
        .max()
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let snap = TivoWorldSnapshot::global();
    match m {
        "worldarena.getWorldArenaState" => ctx.read_profile(|p| {
            let Some(mut j) = snap.rpc_rebased("worldarena.getWorldArenaState", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                overlay_player_fields(obj, p);
                obj.insert("stage".into(), PlayerJson::from("attack"));
                obj.insert(
                    "team_begin_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(172_800)),
                );
                obj.insert(
                    "signup_bgn_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(172_800)),
                );
                obj.insert(
                    "signup_end_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(7_200)),
                );
                obj.insert(
                    "signup_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(86_400)),
                );
                obj.insert(
                    "attack_bgn_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(3_600)),
                );
                obj.insert(
                    "attack_end_time".into(),
                    PlayerJson::from(now_ts.saturating_add(86_400)),
                );
                obj.insert(
                    "reward_bgn_time".into(),
                    PlayerJson::from(now_ts.saturating_add(86_400)),
                );
                obj.insert(
                    "reward_end_time".into(),
                    PlayerJson::from(now_ts.saturating_add(172_800)),
                );
                obj.insert(
                    "team_end_time".into(),
                    PlayerJson::from(now_ts.saturating_add(172_800)),
                );
            }
            player_json_to_amf3(&j)
        }),

        "worldarena.getWorldArenaInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_worldarena");
            let Some(mut j) = snap.rpc_rebased("worldarena.getWorldArenaInfo", now_ts) else {
                return Value::empty_array();
            };
            let (players, top_players, _) = build_worldarena_player_maps(snap, now_ts, p, &st);
            if let PlayerJson::Object(ref mut obj) = j {
                overlay_player_fields(obj, p);
                let atk_used = st_u64(&st, "atk_used", 0);
                let buy_num = st_u64(&st, "buy_num", 0);
                let wins = st_u64(&st, "wins", 0);
                let cur_conti = st_u64(&st, "cur_conti_num", wins);
                let max_conti = st_u64(&st, "max_conti_num", wins.max(cur_conti));
                let left = (10u64 + buy_num).saturating_sub(atk_used);
                let signup_time = st_u64(&st, "signup_time", now_ts.saturating_sub(7_200));
                let fetch_reward_time = st_u64(&st, "fetch_reward_time", 0);
                let last_attack_time = st_u64(&st, "last_attack_time", 0);
                let last_recover_time = st_u64(&st, "last_recover_time", now_ts);
                let silver_reset_num = st_u64(&st, "silver_reset_num", 0);
                let last_silver_reset_time = st_u64(&st, "last_silver_reset_time", 0);
                let gold_reset_num = st_u64(&st, "gold_reset_num", 0);
                let update_fmt_time = st_u64(&st, "update_fmt_time", 0);

                obj.insert("stage".into(), PlayerJson::from("attack"));
                obj.insert("signup_time".into(), PlayerJson::from(signup_time));
                obj.insert(
                    "fetch_reward_time".into(),
                    PlayerJson::from(fetch_reward_time),
                );
                obj.insert("update_fmt_time".into(), PlayerJson::from(update_fmt_time));
                obj.insert(
                    "period_bgn_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(86_400)),
                );
                obj.insert(
                    "signup_bgn_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(86_400)),
                );
                obj.insert(
                    "auto_signup_bgn_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(43_200)),
                );
                obj.insert(
                    "signup_end_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(3_600)),
                );
                obj.insert(
                    "attack_bgn_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(3_600)),
                );
                obj.insert(
                    "attack_end_time".into(),
                    PlayerJson::from(now_ts.saturating_add(86_400)),
                );
                obj.insert(
                    "reward_bgn_time".into(),
                    PlayerJson::from(now_ts.saturating_add(86_400)),
                );
                obj.insert(
                    "reward_end_time".into(),
                    PlayerJson::from(now_ts.saturating_add(172_800)),
                );
                obj.insert(
                    "period_end_time".into(),
                    PlayerJson::from(now_ts.saturating_add(172_800)),
                );

                // Write mutated stats inside `extra` because `ArenaCsProxy:parseData` copies
                // `extra.*` onto `self._mainData`, overwriting any top-level duplicates.
                let mut extra = obj
                    .get("extra")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                extra.insert("atk_num".into(), PlayerJson::from(left));
                extra.insert("buy_atk_num".into(), PlayerJson::from(buy_num));
                extra.insert("kill_num".into(), PlayerJson::from(wins));
                extra.insert("cur_conti_num".into(), PlayerJson::from(cur_conti));
                extra.insert("max_conti_num".into(), PlayerJson::from(max_conti));
                extra.insert(
                    "last_attack_time".into(),
                    PlayerJson::from(last_attack_time),
                );
                extra.insert(
                    "last_recover_time".into(),
                    PlayerJson::from(last_recover_time),
                );
                extra.insert(
                    "silver_reset_num".into(),
                    PlayerJson::from(silver_reset_num),
                );
                extra.insert(
                    "last_silver_reset_time".into(),
                    PlayerJson::from(last_silver_reset_time),
                );
                extra.insert("gold_reset_num".into(), PlayerJson::from(gold_reset_num));
                extra.insert("player".into(), PlayerJson::Object(players));
                extra.insert("topPlayer".into(), PlayerJson::Object(top_players));
                obj.insert("extra".into(), PlayerJson::Object(extra));
            }
            player_json_to_amf3(&j)
        }),

        "worldarena.getAllRank" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_worldarena");
            let (players, top_players, cur_rank) =
                build_worldarena_player_maps(snap, now_ts, p, &st);
            let j = super::world_arena_ranks::build_worldarena_all_rank(
                snap,
                &players,
                &top_players,
                p,
                &st,
                cur_rank,
            );
            player_json_to_amf3(&j)
        }),

        "worldarena.getRankList" => {
            let tab = req
                .args
                .first()
                .and_then(Value::as_str)
                .unwrap_or("pos")
                .to_owned();
            ctx.read_profile(|p| {
                let st = get_mode_state(p, "tivo_worldarena");
                let (players, top_players, cur_rank) =
                    build_worldarena_player_maps(snap, now_ts, p, &st);
                let j = super::world_arena_ranks::build_worldarena_rank_list(
                    snap,
                    &players,
                    &top_players,
                    p,
                    &st,
                    cur_rank,
                    &tab,
                );
                player_json_to_amf3(&j)
            })
        }

        "worldarena.getRecordList" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_worldarena");
            let j = super::world_arena_ranks::build_worldarena_record_list(snap, now_ts, &st);
            player_json_to_amf3(&j)
        }),

        "worldarena.getAccountData" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_worldarena");
            let (_, top_players, cur_rank) = build_worldarena_player_maps(snap, now_ts, p, &st);
            let j = super::world_arena_ranks::build_worldarena_account_data(
                &top_players,
                p,
                &st,
                cur_rank,
            );
            player_json_to_amf3(&j)
        }),
        "worldarena.getFormation" => rpc_ok(formation_for_args(ctx, req)),
        "worldarena.leaveWorldArena" => rpc_ok_str(),

        "worldarena.signUp" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_worldarena");
                st.insert("signup_time".into(), PlayerJson::from(now_ts));
                save_mode_state(p, "tivo_worldarena", st);
                Ok(())
            },
            |_, ()| u64_to_amf3(now_ts),
        ),

        "worldarena.updateFmt" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_worldarena");
                st.insert("update_fmt_time".into(), PlayerJson::from(now_ts));
                save_mode_state(p, "tivo_worldarena", st);
                Ok(())
            },
            |_, ()| u64_to_amf3(now_ts),
        ),

        "worldarena.reset" => {
            let mode = req
                .args
                .first()
                .and_then(Value::as_str)
                .unwrap_or("copper")
                .to_owned();
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldarena");
                    if mode == "gold" {
                        p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                        let n = st_u64(&st, "gold_reset_num", 0) + 1;
                        st.insert("gold_reset_num".into(), PlayerJson::from(n));
                    } else {
                        let n = st_u64(&st, "silver_reset_num", 0);
                        if n >= 5 {
                            return Err(PlayerError::InvalidParameter("reset_limit".into()));
                        }
                        p.consume_currency(CurrencyType::Copper, 50_000, now_ts)?;
                        st.insert("silver_reset_num".into(), PlayerJson::from(n + 1));
                        st.insert("last_silver_reset_time".into(), PlayerJson::from(now_ts));
                    }
                    st.insert("hp_percent".into(), PlayerJson::from(10_000u32));
                    save_mode_state(p, "tivo_worldarena", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "worldarena.buyAtkNum" => {
            let cnt = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 20);
            ctx.mutate_sync_user(
                |p| {
                    // Authentic `arenaCs.db`: `buy_num = 999|20` (20 Gold per +1 attack).
                    p.consume_currency(CurrencyType::Gold, cnt * 20, now_ts)?;
                    let mut st = get_mode_state(p, "tivo_worldarena");
                    let cur = st_u64(&st, "buy_num", 0) + cnt;
                    st.insert("buy_num".into(), PlayerJson::from(cur));
                    let left = (10u64 + cur).saturating_sub(st_u64(&st, "atk_used", 0));
                    save_mode_state(p, "tivo_worldarena", st);
                    Ok((cur, left))
                },
                |_, (bn, left)| {
                    vmap!(
                        "ret" => "ok",
                        "buy_atk_num" => bn as i32,
                        "atk_num" => left as i32,
                    )
                },
            )
        }

        "worldarena.attack" => {
            let target_server_id = arg_u64_loose(req, 0).map(|v| v as u32);
            let target_pid_str = req
                .args
                .get(1)
                .map(|v| match v {
                    Value::String(s) => s.clone(),
                    Value::Int(i) => i.to_string(),
                    Value::Double(d) => (*d as i64).to_string(),
                    _ => String::new(),
                })
                .unwrap_or_default();
            let target = arg_u64_loose(req, 1)
                .or_else(|| arg_u64_loose(req, 0))
                .unwrap_or(0);
            let target_meta = ctx
                .store
                .get_player(ctx.uid)
                .map(|p| {
                    let st = get_mode_state(p, "tivo_worldarena");
                    let (players, top_players, _) =
                        build_worldarena_player_maps(snap, now_ts, p, &st);
                    super::world_arena_ranks::resolve_worldarena_target(
                        &players,
                        &top_players,
                        &target_pid_str,
                        target,
                        target_server_id,
                    )
                })
                .unwrap_or_default();
            let Some(btl) = run_tivo_battle_with_opponent(
                ctx,
                target,
                710_001,
                &target_meta.uname,
                Some(target_meta.utid),
                target_meta.level,
                target_meta.fight_force,
                target_meta.dress_id,
            ) else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldarena");
                    let used = st_u64(&st, "atk_used", 0);
                    let bought = st_u64(&st, "buy_num", 0);
                    let max_atk = 10u64 + bought;
                    if used >= max_atk {
                        return Err(PlayerError::InvalidParameter("no_atk_num".into()));
                    }
                    let new_used = used + 1;
                    let left = max_atk.saturating_sub(new_used);
                    st.insert("atk_used".into(), PlayerJson::from(new_used));
                    let wins = st_u64(&st, "wins", 0) + u64::from(btl.is_win);
                    let cur_conti = if btl.is_win {
                        st_u64(&st, "cur_conti_num", 0) + 1
                    } else {
                        0
                    };
                    let max_conti = st_u64(&st, "max_conti_num", 0).max(cur_conti);
                    st.insert("wins".into(), PlayerJson::from(wins));
                    st.insert("cur_conti_num".into(), PlayerJson::from(cur_conti));
                    st.insert("max_conti_num".into(), PlayerJson::from(max_conti));
                    st.insert("last_attack_time".into(), PlayerJson::from(now_ts));
                    st.insert("last_recover_time".into(), PlayerJson::from(now_ts));

                    let (pre_players, _, cur_rank) =
                        build_worldarena_player_maps(snap, now_ts, p, &st);
                    let mut eff_rank = cur_rank.unwrap_or(100);
                    if btl.is_win {
                        if let Some(new_rank) =
                            find_target_rank_by_pid(&pre_players, &target_pid_str, target, cur_rank)
                        {
                            if cur_rank.is_none_or(|r| new_rank < r) {
                                st.insert("my_rank".into(), PlayerJson::from(new_rank));
                                eff_rank = new_rank;
                            }
                        }
                    }

                    super::world_arena_ranks::append_worldarena_record(
                        &mut st,
                        p,
                        &target_meta,
                        eff_rank,
                        cur_conti,
                        btl.is_win,
                        btl.brid,
                        now_ts,
                    );

                    // Authentic `arenaCs.db`: `win_reward = 27|0|100`, `lose_reward = 27|0|50`.
                    p.grant_currency(
                        CurrencyType::Fame,
                        if btl.is_win { 100 } else { 50 },
                        now_ts,
                    );
                    p.grant_currency(CurrencyType::Copper, 50_000, now_ts);

                    let (players, top_players, _) =
                        build_worldarena_player_maps(snap, now_ts, p, &st);
                    save_mode_state(p, "tivo_worldarena", st);
                    Ok((left, wins, cur_conti, max_conti, players, top_players))
                },
                |_, (left, wins, cur_conti, max_conti, players, top_players)| {
                    let reward = if btl.is_win {
                        vmap!(
                            "win_reward" => Value::dense_array(vec![Value::dense_array(vec![
                                Value::Int(27),
                                Value::Int(0),
                                Value::Int(100),
                            ])]),
                        )
                    } else {
                        vmap!(
                            "lose_reward" => Value::dense_array(vec![Value::dense_array(vec![
                                Value::Int(27),
                                Value::Int(0),
                                Value::Int(50),
                            ])]),
                        )
                    };
                    vmap!(
                        "ret" => "ok",
                        "result" => i32::from(btl.is_win),
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "fightRet" => btl.fight_amf.clone(),
                        "fightStr" => btl.fight_amf.clone(),
                        "atk_num" => left as i32,
                        "last_recover_time" => u64_to_amf3(now_ts),
                        "last_attack_time" => u64_to_amf3(now_ts),
                        "kill_num" => wins as i32,
                        "cur_conti_num" => cur_conti as i32,
                        "max_conti_num" => max_conti as i32,
                        "conti_num" => cur_conti as i32,
                        "player" => player_json_to_amf3(&PlayerJson::Object(players)),
                        "topPlayer" => player_json_to_amf3(&PlayerJson::Object(top_players)),
                        "reward" => reward,
                        "recover_rate" => 0,
                    )
                },
            )
        }

        "worldarena.fetchReward" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldarena");
                    claim_mode_id(&mut st, "rewards", rid)?;
                    st.insert("fetch_reward_time".into(), PlayerJson::from(now_ts));
                    save_mode_state(p, "tivo_worldarena", st);
                    p.grant_currency(CurrencyType::Gold, 150, now_ts);
                    p.grant_currency(CurrencyType::Copper, 100_000, now_ts);
                    Ok(())
                },
                |_, ()| u64_to_amf3(now_ts),
            )
        }

        _ => None,
    }
}
