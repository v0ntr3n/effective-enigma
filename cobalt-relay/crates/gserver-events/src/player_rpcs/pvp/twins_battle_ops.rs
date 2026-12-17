use super::*;
use crate::tivo_world_snapshot::TivoWorldSnapshot;
use gserver_gameplay::state_sync::u64_to_amf3;
use gserver_player::PlayerProfile;

fn build_twins_va_team(p: &PlayerProfile, has_robot: bool, is_ready: bool) -> Value {
    let leader = vmap!(
        "uid" => p.uid as i32,
        "pid" => p.pid.as_str(),
        "server_id" => p.server_id.max(1) as i32,
        "uname" => p.uname.as_str(),
        "utid" => p.utid.max(1) as i32,
        "level" => p.level.max(1) as i32,
        "dress_id" => p.dress_id.clamp(1, 124) as i32,
        "quality" => 5,
        "fight_force" => u64_to_amf3(p.fc.max(1)),
        "isLeader" => 1,
        "isReady" => i32::from(is_ready),
    );
    let mut members = vec![("1".to_owned(), leader)];
    if has_robot {
        let robot = vmap!(
            "uid" => 7_400_002,
            "pid" => "7400002",
            "server_id" => p.server_id.max(1) as i32,
            "uname" => "ĐồngĐội_Robot",
            "utid" => 17,
            "level" => p.level.max(60) as i32,
            "dress_id" => 1,
            "quality" => 5,
            "fight_force" => u64_to_amf3(p.fc.max(500_000)),
            "isLeader" => 0,
            "isReady" => 1,
            "isRobot" => 1,
        );
        members.push(("2".to_owned(), robot));
    }
    Value::map(members)
}

fn build_twins_heroes_formation_enemy(p: &PlayerProfile) -> (Value, Value, Value, Value) {
    let mut heroes = Vec::new();
    let mut formation = Vec::new();
    for (idx, (&slot, &hid)) in p.formation.position.iter().take(6).enumerate() {
        let htid = p.heroes.get(&hid).map_or(10_001, |h| h.htid);
        let lv = p.heroes.get(&hid).map_or(p.level.max(1), |h| h.level);
        heroes.push(vmap!(
            "hid" => hid as i32,
            "htid" => htid as i32,
            "level" => lv as i32,
            "hp_percent" => 10_000,
            "curHp" => 100_000,
            "maxHp" => 100_000,
            "owner" => p.uid as i32,
            "pos" => slot as i32,
        ));
        formation.push(((idx + 1).to_string(), Value::Int(hid as i32)));
    }
    if heroes.is_empty() {
        heroes.push(vmap!(
            "hid" => 10_000_001,
            "htid" => 10_001,
            "level" => p.level.max(1) as i32,
            "hp_percent" => 10_000,
            "curHp" => 100_000,
            "maxHp" => 100_000,
            "owner" => p.uid as i32,
            "pos" => 1,
        ));
        formation.push(("1".to_owned(), Value::Int(10_000_001)));
    }
    let enemy = Value::map([(
        "1".to_owned(),
        vmap!(
            "id" => 1,
            "uname" => "SongHùng_Boss",
            "utid" => 17,
            "level" => p.level.max(80) as i32,
            "fight_force" => u64_to_amf3((p.fc / 2).max(200_000)),
            "hp_percent" => 10_000,
            "defeat" => 0,
        ),
    )]);
    let local_item = Value::map([
        ("1".to_owned(), Value::Int(3)),
        ("2".to_owned(), Value::Int(3)),
    ]);
    (
        Value::dense_array(heroes),
        Value::map(formation),
        enemy,
        local_item,
    )
}

fn build_twins_enter_info(
    _snap: &TivoWorldSnapshot,
    now_ts: u64,
    p: &PlayerProfile,
    st: &BTreeMap<String, PlayerJson>,
) -> Value {
    let base = snap_with_self("twinsBattle.getEnterInfo", p, now_ts);
    let in_team = st_u64(st, "in_team", 0) > 0;
    let is_reg = st_u64(st, "is_reg", 0) > 0;
    let has_robot = st_u64(st, "has_robot", 0) > 0;
    let is_ready = st_u64(st, "is_ready", 1) > 0;
    let (heroes, formation, enemy, local_item) = build_twins_heroes_formation_enemy(p);
    let mut fields = match base {
        Value::Object(obj) => obj.dynamic_members,
        _ => Vec::new(),
    };
    let mut upsert = |k: &str, v: Value| {
        if let Some(pos) = fields.iter().position(|(ek, _)| ek == k) {
            fields[pos].1 = v;
        } else {
            fields.push((k.to_owned(), v));
        }
    };
    upsert("tid", Value::Int(if in_team { 10_001 } else { 0 }));
    upsert("isReg", Value::Int(i32::from(is_reg)));
    upsert("point", Value::Int(st_u64(st, "point", 0) as i32));
    upsert(
        "va_team",
        if in_team {
            build_twins_va_team(p, has_robot, is_ready)
        } else {
            Value::empty_array()
        },
    );
    upsert("heroes", heroes);
    upsert("formation", formation);
    upsert("enemy", enemy);
    upsert("localItem", local_item);
    Value::map(fields)
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let snap = TivoWorldSnapshot::global();
    match m {
        "twinsBattle.getBaseInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_twins");
            let Some(mut j) = snap.rpc_rebased("twinsBattle.getBaseInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                obj.insert("is_open".into(), PlayerJson::from(true));
                let claimed = st_obj(&st, "tasks");
                if let Some(PlayerJson::Object(ref mut tasks)) = obj.get_mut("tasks") {
                    for (tk, tv) in tasks.iter_mut() {
                        if let PlayerJson::Object(ref mut cell) = tv {
                            if st_u64(&claimed, tk, 0) > 0 {
                                cell.insert("done".into(), PlayerJson::from(1u32));
                                cell.insert("gotten".into(), PlayerJson::from(1u32));
                            }
                        }
                    }
                }
            }
            player_json_to_amf3(&j)
        }),
        "twinsBattle.getEnterInfo" | "twinsBattle.refreshBattleInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_twins");
            build_twins_enter_info(snap, now_ts, p, &st)
        }),
        "twinsBattle.getRankList" => {
            ctx.read_profile(|p| snap_with_self("twinsBattle.getRankList", p, now_ts))
        }
        "twinsBattle.getReports" => rpc_ok(snap_amf("twinsBattle.getReports", now_ts)),
        "twinsBattle.getReportByBrid" => {
            let brid = arg_u64_loose(req, 0).unwrap_or(0);
            let out = if brid > 0 {
                ctx.gameplay
                    .copy
                    .get_record_blob(brid)
                    .map(Value::ByteArray)
                    .unwrap_or_else(Value::empty_array)
            } else {
                Value::empty_array()
            };
            rpc_ok(out)
        }
        "twinsBattle.getPlayerFormation" | "twinsBattle.getEnemyFormation" => {
            rpc_ok(formation_for_args(ctx, req))
        }
        "twinsBattle.getInviteList" => rpc_ok(Value::empty_array()),

        "twinsBattle.createTeam" | "twinsBattle.enterTeam" | "twinsBattle.autoInviteRobot" => ctx
            .mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_twins");
                    st.insert("in_team".into(), PlayerJson::from(1u32));
                    if m == "twinsBattle.autoInviteRobot" {
                        st.insert("has_robot".into(), PlayerJson::from(1u32));
                    }
                    let has_robot = st_u64(&st, "has_robot", 0) > 0;
                    let is_ready = st_u64(&st, "is_ready", 1) > 0;
                    save_mode_state(p, "tivo_twins", st);
                    Ok((has_robot, is_ready))
                },
                |p, (has_robot, is_ready)| {
                    vmap!(
                        "ret" => "ok",
                        "tid" => 10_001,
                        "va_team" => build_twins_va_team(p, has_robot, is_ready),
                    )
                },
            ),

        "twinsBattle.regTeam" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_twins");
                st.insert("in_team".into(), PlayerJson::from(1u32));
                st.insert("has_robot".into(), PlayerJson::from(1u32));
                st.insert("is_reg".into(), PlayerJson::from(1u32));
                save_mode_state(p, "tivo_twins", st);
                Ok(())
            },
            |p, ()| {
                let (heroes, formation, enemy, local_item) = build_twins_heroes_formation_enemy(p);
                vmap!(
                    "ret" => "ok",
                    "tid" => 10_001,
                    "heroes" => heroes,
                    "formation" => formation,
                    "enemy" => enemy,
                    "localItem" => local_item,
                )
            },
        ),

        "twinsBattle.ready"
        | "twinsBattle.leaveTeam"
        | "twinsBattle.changeFormation"
        | "twinsBattle.kick"
        | "twinsBattle.invite"
        | "twinsBattle.chat" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_twins");
                match m {
                    "twinsBattle.ready" => {
                        st.insert("is_ready".into(), PlayerJson::from(1u32));
                    }
                    "twinsBattle.leaveTeam" => {
                        st.insert("in_team".into(), PlayerJson::from(0u32));
                        st.insert("has_robot".into(), PlayerJson::from(0u32));
                        st.insert("is_reg".into(), PlayerJson::from(0u32));
                    }
                    "twinsBattle.kick" => {
                        st.insert("has_robot".into(), PlayerJson::from(0u32));
                    }
                    _ => {}
                }
                save_mode_state(p, "tivo_twins", st);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),

        "twinsBattle.leaveTeamAfterReg" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_twins");
                st.insert("in_team".into(), PlayerJson::from(0u32));
                st.insert("has_robot".into(), PlayerJson::from(0u32));
                st.insert("is_reg".into(), PlayerJson::from(0u32));
                save_mode_state(p, "tivo_twins", st);
                Ok(())
            },
            |p, ()| {
                let st = get_mode_state(p, "tivo_twins");
                build_twins_enter_info(snap, now_ts, p, &st)
            },
        ),

        "twinsBattle.useItem" => ctx.read_profile(|p| {
            let (heroes, _, _, local_item) = build_twins_heroes_formation_enemy(p);
            vmap!("ret" => "ok", "heroes" => heroes, "localItem" => local_item)
        }),

        "twinsBattle.attack" => {
            let Some(btl) = run_tivo_battle(ctx, 0, 710_006, "SongHùng_Boss", 110, 600_000) else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_twins");
                    let pt = st_u64(&st, "point", 0) + 100;
                    st.insert("point".into(), PlayerJson::from(pt));
                    save_mode_state(p, "tivo_twins", st);
                    p.grant_currency(CurrencyType::Gold, 60, now_ts);
                    p.grant_currency(CurrencyType::Copper, 80_000, now_ts);
                    Ok(pt)
                },
                |p, pt| {
                    let (heroes, formation, enemy, local_item) =
                        build_twins_heroes_formation_enemy(p);
                    vmap!(
                        "ret" => "ok",
                        "result" => i32::from(btl.is_win),
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "battleRecord" => btl.fight_amf.clone(),
                        "fightStr" => btl.fight_amf.clone(),
                        "point" => pt as i32,
                        "heroes" => heroes,
                        "formation" => formation,
                        "enemy" => enemy,
                        "localItem" => local_item,
                        "drop" => Value::dense_array(vec![Value::dense_array(vec![
                            Value::Int(1),
                            Value::Int(0),
                            Value::Int(50_000),
                        ])]),
                    )
                },
            )
        }

        "twinsBattle.sweep" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_twins");
                let pt = st_u64(&st, "point", 0) + 100;
                st.insert("point".into(), PlayerJson::from(pt));
                save_mode_state(p, "tivo_twins", st);
                p.grant_currency(CurrencyType::Gold, 60, now_ts);
                p.grant_currency(CurrencyType::Copper, 80_000, now_ts);
                Ok(pt)
            },
            |p, pt| {
                let (_, _, enemy, local_item) = build_twins_heroes_formation_enemy(p);
                let rw = Value::dense_array(vec![
                    Value::dense_array(vec![Value::Int(1), Value::Int(0), Value::Int(80_000)]),
                    Value::dense_array(vec![Value::Int(2), Value::Int(0), Value::Int(60)]),
                ]);
                vmap!(
                    "ret" => "ok",
                    "point" => pt as i32,
                    "reward" => rw.clone(),
                    "drop" => rw,
                    "localItem" => local_item,
                    "enemy" => enemy,
                )
            },
        ),

        "twinsBattle.fetchTaskReward" | "twinsBattle.fetchTaskRewardOneKey" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(2001) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_twins");
                    if m == "twinsBattle.fetchTaskRewardOneKey" {
                        let mut claimed = st_obj(&st, "tasks");
                        let mut any = false;
                        for tid in 2001..=2008u32 {
                            let tk = tid.to_string();
                            if st_u64(&claimed, &tk, 0) == 0 {
                                claimed.insert(tk, PlayerJson::from(1u32));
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
                    save_mode_state(p, "tivo_twins", st);
                    p.grant_currency(CurrencyType::Gold, 150, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        _ => None,
    }
}
