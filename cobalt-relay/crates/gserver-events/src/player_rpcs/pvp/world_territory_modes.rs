use super::*;
use crate::tivo_world_snapshot::TivoWorldSnapshot;
use gserver_gameplay::state_sync::u64_to_amf3;

fn hunt_deer_user_dto(
    pid: u64,
    uname: &str,
    city_id: u32,
    pos: u32,
    fc: u64,
    guild_name: &str,
    score: u64,
) -> Value {
    vmap!(
        "pid" => u64_to_amf3(pid),
        "uid" => u64_to_amf3(pid),
        "server_id" => 1,
        "uname" => uname,
        "utid" => 1,
        "htid" => 10_001,
        "dress_id" => 1,
        "quality" => 6,
        "fight_force" => u64_to_amf3(fc),
        "guild_name" => guild_name,
        "city_id" => city_id as i32,
        "position" => pos as i32,
        "score" => u64_to_amf3(score),
    )
}

fn hunt_deer_position_map(p: &gserver_player::PlayerProfile, city_id: u32, page: u32) -> Value {
    let st = get_mode_state(p, "world_huntdeer");
    let my_city = st_u64(&st, "city_id", 1) as u32;
    let my_pos = st_u64(&st, "position", 1) as u32;
    let my_score = st_u64(&st, "score", 0);
    let base_pos = page.saturating_sub(1) * 5;
    let mut assoc = Vec::with_capacity(5);
    for idx in 1..=5u32 {
        let pos = base_pos + idx;
        let dto = if city_id == my_city && pos == my_pos {
            hunt_deer_user_dto(
                p.uid,
                &p.uname,
                city_id,
                pos,
                p.fc.max(250_000),
                "QuânĐoànTa",
                my_score,
            )
        } else {
            let pid = 780_000 + u64::from(city_id) * 100 + u64::from(pos);
            let label = format!("TrụcLộc_{city_id}_{pos}");
            hunt_deer_user_dto(
                pid,
                &label,
                city_id,
                pos,
                450_000 + u64::from(pos) * 35_000,
                "QuầnHùng",
                100 + u64::from(pos) * 20,
            )
        };
        assoc.push((pos.to_string(), dto));
    }
    Value::Array {
        dense: Vec::new(),
        assoc,
    }
}

fn hunt_deer_trace_enemy(
    city_id: u32,
    seq: u64,
    old_score: Option<u64>,
    fight: Option<Value>,
) -> Value {
    const ROSTER_HTIDS: [i32; 8] = [101, 102, 201, 202, 301, 302, 401, 402];
    let pos = ((seq % 20) + 1) as u32;
    let pid = 790_000 + u64::from(city_id) * 100 + seq;
    let uname = format!("ĐịchTrụcLộc_{city_id}_{pos}");
    let score = 120 + (seq % 5) * 30;
    let level = 115 + (seq % 6) as i32;
    let formation = Value::dense_array(
        (0..5usize)
            .map(|slot| {
                let htid = ROSTER_HTIDS[(seq as usize + slot) % ROSTER_HTIDS.len()];
                vmap!(
                    "htid" => htid,
                    "evolve_level" => 8,
                    "awake_rank" => 0,
                    "title_id" => 0,
                )
            })
            .collect(),
    );
    let mut assoc = vec![
        ("pid".to_owned(), u64_to_amf3(pid)),
        ("server_id".to_owned(), Value::Int(1)),
        ("uname".to_owned(), Value::String(uname)),
        ("utid".to_owned(), Value::Int(1)),
        ("quality".to_owned(), Value::Int(6)),
        ("level".to_owned(), Value::Int(level)),
        ("score".to_owned(), u64_to_amf3(score)),
        (
            "fight_force".to_owned(),
            u64_to_amf3(580_000 + (seq % 5) * 40_000),
        ),
        (
            "guild_name".to_owned(),
            Value::String("QuầnHùng".to_owned()),
        ),
        ("city_id".to_owned(), Value::Int(city_id as i32)),
        ("position".to_owned(), Value::Int(pos as i32)),
        ("formation".to_owned(), formation),
    ];
    if let Some(os) = old_score {
        assoc.push(("old_score".to_owned(), u64_to_amf3(os)));
    }
    if let Some(f) = fight {
        assoc.push(("fightStr".to_owned(), f));
    }
    Value::Array {
        dense: Vec::new(),
        assoc,
    }
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let snap = TivoWorldSnapshot::global();
    match m {
        // ====================================================================
        // 1. seperateTeam (Cross-Server Zone Divisions 1/2/3)
        // ====================================================================
        "seperateTeam.getServerInfo" => {
            let zone = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 3);
            let key = format!("seperateTeam.getServerInfo({zone})");
            rpc_ok(snap_amf(&key, now_ts))
        }

        // ====================================================================
        // 2. huntDeer (Quần Hùng Trục Lộc / Săn Hươu)
        // ====================================================================
        "huntDeer.getInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "world_huntdeer");
            let Some(mut j) = snap.rpc_rebased("huntDeer.getInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                obj.insert(
                    "attack_num".into(),
                    PlayerJson::from(st_u64(&st, "attack_num", 0)),
                );
                obj.insert(
                    "suc_num".into(),
                    PlayerJson::from(st_u64(&st, "suc_num", 0)),
                );
                // chase_num is USED chase count (Lua computes free + buy_chase_num - chase_num).
                obj.insert(
                    "chase_num".into(),
                    PlayerJson::from(st_u64(&st, "chase_num", 0)),
                );
                obj.insert(
                    "buy_chase_num".into(),
                    PlayerJson::from(st_u64(&st, "buy_chase_num", 0)),
                );
                if let Some(cid) = st.get("city_id").and_then(PlayerJson::as_u64) {
                    obj.insert("city_id".into(), PlayerJson::from(cid));
                }
                if let Some(pos) = st.get("position").and_then(PlayerJson::as_u64) {
                    obj.insert("position".into(), PlayerJson::from(pos));
                }
                if let Some(sc) = st.get("score").and_then(PlayerJson::as_u64) {
                    obj.insert("score".into(), PlayerJson::from(sc));
                }
                let claimed_ids: Vec<PlayerJson> = st_obj(&st, "tasks")
                    .keys()
                    .filter_map(|k| k.parse::<u32>().ok().map(PlayerJson::from))
                    .collect();
                obj.insert("va_task".into(), PlayerJson::Array(claimed_ids));
            }
            player_json_to_amf3(&j)
        }),
        "huntDeer.enterHall" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "world_huntdeer");
            let city_id = st_u64(&st, "city_id", 1) as i32;
            let position = st_u64(&st, "position", 1) as i32;
            let score = st_u64(&st, "score", 0);
            vmap!(
                "city_id" => city_id,
                "position" => position,
                "converge_city_id" => city_id,
                "score" => u64_to_amf3(score),
                "score_guild" => u64_to_amf3(score),
                "arr_city" => Value::empty_array(),
                "va_enemy" => Value::empty_array(),
            )
        }),
        "huntDeer.leave" | "huntDeer.converge" => rpc_ok_str(),
        "huntDeer.getCityGuildInfo" => rpc_ok(snap_amf("huntDeer.getCityGuildInfo", now_ts)),
        "huntDeer.getUserRankList" => {
            ctx.read_profile(|p| snap_with_self("huntDeer.getUserRankList", p, now_ts))
        }
        "huntDeer.getGuildRankList" | "huntDeer.getCityGuildRankList" => {
            ctx.read_profile(|p| snap_with_self("huntDeer.getGuildRankList", p, now_ts))
        }
        "huntDeer.getTop" => ctx.read_profile(|p| snap_with_self("huntDeer.getTop", p, now_ts)),
        "huntDeer.getMemberInfo" => rpc_ok(snap_amf("huntDeer.getMemberInfo", now_ts)),
        "huntDeer.getSelfBr" => rpc_ok(snap_amf("huntDeer.getSelfBr", now_ts)),
        "huntDeer.enterCity" => {
            let city_id = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.read_profile(|p| {
                vmap!(
                    "page" => 1,
                    "max_pos" => 20,
                    "guild_occupy_num" => 1,
                    "rank_list" => Value::empty_array(),
                    "page_info" => hunt_deer_position_map(p, city_id, 1),
                )
            })
        }
        "huntDeer.getPositionInfo" => {
            let city_id = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            let page = arg_u64_loose(req, 1).unwrap_or(1).max(1) as u32;
            // Direct position_id -> HuntDeerUserItem map (never wrap in {"ret":"ok"}).
            ctx.read_profile(|p| hunt_deer_position_map(p, city_id, page))
        }
        "huntDeer.getEnemyInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "world_huntdeer");
            let city_id = st_u64(&st, "city_id", 1).max(1) as u32;
            let seq = st_u64(&st, "refresh_seq", 1);
            hunt_deer_trace_enemy(city_id, seq, None, None)
        }),
        "huntDeer.refreshEnemy" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "world_huntdeer");
                let next_seq = st_u64(&st, "refresh_seq", 1) + 1;
                let city_id = st_u64(&st, "city_id", 1).max(1) as u32;
                st.insert("refresh_seq".into(), PlayerJson::from(next_seq));
                save_mode_state(p, "world_huntdeer", st);
                Ok((city_id, next_seq))
            },
            |_, (city_id, seq)| hunt_deer_trace_enemy(city_id, seq, None, None),
        ),
        "huntDeer.buyChaseNum" => {
            let cnt = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 20);
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, cnt * 50, now_ts)?;
                    let mut st = get_mode_state(p, "world_huntdeer");
                    // Only buy_chase_num increases; chase_num is the USED counter.
                    st.insert(
                        "buy_chase_num".into(),
                        PlayerJson::from(st_u64(&st, "buy_chase_num", 0) + cnt),
                    );
                    save_mode_state(p, "world_huntdeer", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "huntDeer.attack" => {
            let target_city = arg_u64_loose(req, 2)
                .or_else(|| arg_u64_loose(req, 0))
                .unwrap_or(1) as u32;
            let target_pos = arg_u64_loose(req, 3)
                .or_else(|| arg_u64_loose(req, 1))
                .unwrap_or(1) as u32;
            let target_pid = arg_u64_loose(req, 5).unwrap_or(0);
            let Some(btl) = run_tivo_battle(ctx, target_pid, 720_002, "TrụcLộc_Địch", 115, 650_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_huntdeer");
                    st.insert(
                        "attack_num".into(),
                        PlayerJson::from(st_u64(&st, "attack_num", 0) + 1),
                    );
                    st.insert(
                        "suc_num".into(),
                        PlayerJson::from(st_u64(&st, "suc_num", 0) + u64::from(btl.is_win)),
                    );
                    let new_score = st_u64(&st, "score", 0) + if btl.is_win { 120 } else { 30 };
                    st.insert("score".into(), PlayerJson::from(new_score));
                    if btl.is_win {
                        st.insert("city_id".into(), PlayerJson::from(target_city));
                        st.insert("position".into(), PlayerJson::from(target_pos));
                    }
                    save_mode_state(p, "world_huntdeer", st);
                    p.grant_currency(CurrencyType::Gold, 50, now_ts);
                    p.grant_currency(CurrencyType::Copper, 75_000, now_ts);
                    Ok(new_score)
                },
                |_, new_score| {
                    vmap!(
                        "ret" => "ok",
                        "result" => Value::Bool(btl.is_win),
                        "br" => btl.fight_amf.clone(),
                        "fightStr" => btl.fight_amf.clone(),
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "guild_occupy_num" => 1,
                        "is_chase" => false,
                        "score" => u64_to_amf3(new_score),
                        "newEnemy" => vmap!(
                            "enemy_city_id" => target_city as i32,
                            "enemy_position" => target_pos as i32,
                        ),
                    )
                },
            )
        }
        "huntDeer.sweepEnemy" => {
            let Some(btl) = run_tivo_battle(ctx, 0, 720_002, "TrụcLộc_Địch", 115, 650_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_huntdeer");
                    let old_score = st_u64(&st, "score", 0);
                    let next_seq = st_u64(&st, "refresh_seq", 1) + 1;
                    let city_id = st_u64(&st, "city_id", 1).max(1) as u32;
                    st.insert(
                        "attack_num".into(),
                        PlayerJson::from(st_u64(&st, "attack_num", 0) + 1),
                    );
                    st.insert(
                        "chase_num".into(),
                        PlayerJson::from(st_u64(&st, "chase_num", 0) + 1),
                    );
                    st.insert(
                        "suc_num".into(),
                        PlayerJson::from(st_u64(&st, "suc_num", 0) + u64::from(btl.is_win)),
                    );
                    st.insert("score".into(), PlayerJson::from(old_score + 100));
                    st.insert("refresh_seq".into(), PlayerJson::from(next_seq));
                    save_mode_state(p, "world_huntdeer", st);
                    p.grant_currency(CurrencyType::Gold, 50, now_ts);
                    p.grant_currency(CurrencyType::Copper, 75_000, now_ts);
                    Ok((city_id, next_seq, old_score))
                },
                |_, (city_id, seq, old_score)| {
                    hunt_deer_trace_enemy(
                        city_id,
                        seq,
                        Some(old_score),
                        Some(btl.fight_amf.clone()),
                    )
                },
            )
        }
        "huntDeer.receiveTaskReward" | "huntDeer.oneKeyReceiveTaskReward" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_huntdeer");
                    if m == "huntDeer.oneKeyReceiveTaskReward" {
                        let mut claimed = st_obj(&st, "tasks");
                        let mut any = false;
                        for id in 1..=12u32 {
                            let k = id.to_string();
                            if st_u64(&claimed, &k, 0) == 0 {
                                claimed.insert(k, PlayerJson::from(1u32));
                                any = true;
                            }
                        }
                        if !any {
                            return Err(PlayerError::InvalidParameter("already_claimed".into()));
                        }
                        st.insert("tasks".into(), PlayerJson::Object(claimed));
                    } else {
                        claim_mode_id(&mut st, "tasks", rid)?;
                    }
                    save_mode_state(p, "world_huntdeer", st);
                    p.grant_currency(CurrencyType::Gold, 100, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        // ====================================================================
        // 3. guildWar (Quân Đoàn Chiến)
        // ====================================================================
        "guildWar.getCityList" => rpc_ok(snap_amf("guildWar.getCityList", now_ts)),
        "guildWar.getBaseData" => rpc_ok(snap_amf("guildWar.getBaseData", now_ts)),
        "guildWar.getAllSignupNum" => rpc_ok(snap_amf("guildWar.getAllSignupNum", now_ts)),
        "guildWar.getSignUpList" | "guildWar.getArrCitySignUpList" | "guildWar.getLastWarInfo" => {
            rpc_ok(Value::empty_array())
        }
        "guildWar.getWarInfo" => {
            let city_id = arg_u64_loose(req, 0).unwrap_or(1) as i32;
            ctx.read_profile(|p| {
                let atk = vmap!(
                    "guild_id" => 10_001,
                    "guild_name" => p.uname.as_str(),
                    "guild_icon" => 1,
                    "fight_force" => u64_to_amf3(p.fc.max(250_000)),
                    "server_id" => p.server_id.max(1) as i32,
                );
                let def = vmap!(
                    "guild_id" => 10_002,
                    "guild_name" => "ThủThànhQuân",
                    "guild_icon" => 2,
                    "fight_force" => 650_000,
                    "server_id" => 1,
                );
                Value::map([(
                    "1".to_owned(),
                    vmap!(
                        "city_id" => city_id,
                        "is_over" => false,
                        "winner" => 0,
                        "attack_guild" => atk,
                        "defend_guild" => def,
                    ),
                )])
            })
        }
        "guildWar.getGuildSignUpList" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "world_guildwar");
            let signed: Vec<Value> = st_obj(&st, "signed")
                .keys()
                .filter_map(|k| k.parse::<i32>().ok().map(Value::Int))
                .collect();
            vmap!("sign" => Value::dense_array(signed), "occupy" => Value::empty_array())
        }),
        "guildWar.getCurGuildSignUpList" => rpc_ok(vmap!("cityInfo" => Value::empty_array())),
        "guildWar.getBattleInfo" => rpc_ok(vmap!("ret" => 0)),
        "guildWar.getRewardType" => rpc_ok(Value::Int(1)),
        "guildWar.enterHall" | "guildWar.leaveHall" | "guildWar.enter" | "guildWar.leave"
        | "guildWar.inspirate" => rpc_ok_str(),
        "guildWar.signUp" => {
            let city_id = arg_u64_loose(req, 0).unwrap_or(1);
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_guildwar");
                    let mut signed = st_obj(&st, "signed");
                    signed.insert(city_id.to_string(), PlayerJson::from(1u32));
                    st.insert("signed".into(), PlayerJson::Object(signed));
                    save_mode_state(p, "world_guildwar", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "guildWar.receiveReward" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_guildwar");
                    claim_mode_id(&mut st, "rewards", rid)?;
                    save_mode_state(p, "world_guildwar", st);
                    p.grant_currency(CurrencyType::Gold, 100, now_ts);
                    p.grant_currency(CurrencyType::ClanContri, 500, now_ts);
                    p.grant_currency(CurrencyType::Grain, 500, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        _ => None,
    }
}
