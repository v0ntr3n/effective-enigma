use super::*;
use crate::tivo_world_snapshot::{overlay_player_fields, TivoWorldSnapshot};
use gserver_gameplay::state_sync::u64_to_amf3;
use gserver_player::PlayerProfile;
use gserver_protocol::S2cEnvelope;

fn build_trinity_member(p: &PlayerProfile, slot: u32, is_robot: bool) -> Value {
    if !is_robot {
        vmap!(
            "uid" => p.uid as i32,
            "pid" => p.pid.as_str(),
            "server_id" => p.server_id.max(1) as i32,
            "uname" => p.uname.as_str(),
            "utid" => p.utid.max(1) as i32,
            "level" => p.level.max(1) as i32,
            "quality" => 5,
            "dress_id" => p.dress_id.clamp(1, 124) as i32,
            "fight_force" => u64_to_amf3(p.fc.max(1)),
            "godAnimal_fight_force" => 0,
            "is_leader" => 1,
            "is_ready" => 1,
            "pos" => slot as i32,
            "arrHero" => Value::empty_array(),
        )
    } else {
        let rpid = 7_500_000 + slot;
        vmap!(
            "uid" => rpid as i32,
            "pid" => rpid.to_string(),
            "server_id" => p.server_id.max(1) as i32,
            "uname" => format!("KíchĐấu_ĐồngĐội_{slot}"),
            "utid" => (16 + slot) as i32,
            "level" => p.level.max(80) as i32,
            "quality" => 5,
            "dress_id" => 1,
            "fight_force" => u64_to_amf3(p.fc.max(400_000)),
            "godAnimal_fight_force" => 0,
            "is_leader" => 0,
            "is_ready" => 1,
            "pos" => slot as i32,
            "arrHero" => Value::empty_array(),
        )
    }
}

fn build_trinity_members_map(p: &PlayerProfile, full_three: bool) -> Value {
    let mut rows = vec![("1".to_owned(), build_trinity_member(p, 1, false))];
    if full_three {
        rows.push(("2".to_owned(), build_trinity_member(p, 2, true)));
        rows.push(("3".to_owned(), build_trinity_member(p, 3, true)));
    }
    Value::map(rows)
}

fn build_worldteam_team_info(p: &PlayerProfile, with_npcs: bool) -> Value {
    let mut members = vec![vmap!(
        "uid" => p.uid as i32,
        "pid" => p.pid.as_str(),
        "server_id" => p.server_id.max(1) as i32,
        "uname" => p.uname.as_str(),
        "utid" => p.utid.max(1) as i32,
        "level" => p.level.max(1) as i32,
        "dress_id" => p.dress_id.clamp(1, 124) as i32,
        "fight_force" => u64_to_amf3(p.fc.max(1)),
        "isLeader" => 1,
        "isReady" => 1,
        "pos" => 1,
        "extra" => vmap!("isNpc" => 0),
    )];
    if with_npcs {
        for slot in 2..=3u32 {
            let npid = 7_600_000 + slot;
            members.push(vmap!(
                "uid" => npid as i32,
                "pid" => npid.to_string(),
                "server_id" => p.server_id.max(1) as i32,
                "uname" => format!("TổĐội_NPC_{slot}"),
                "utid" => (15 + slot) as i32,
                "level" => p.level.max(80) as i32,
                "dress_id" => 1,
                "fight_force" => u64_to_amf3(p.fc.max(500_000)),
                "isLeader" => 0,
                "isReady" => 1,
                "pos" => slot as i32,
                "extra" => vmap!("isNpc" => 2),
            ));
        }
    }
    vmap!(
        "tid" => 30_001,
        "leader_uid" => p.uid as i32,
        "is_open" => 1,
        "members" => Value::dense_array(members),
    )
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let now_i64 = ctx.now_i64;
    let snap = TivoWorldSnapshot::global();
    match m {
        // ====================================================================
        // 1. worldTrinity (Tam Quốc Kích Đấu)
        // ====================================================================
        "worldTrinity.getNoticeInfo" => rpc_ok(snap_amf("worldTrinity.getNoticeInfo", now_ts)),
        "worldTrinity.getBaseInfo" => ctx.read_profile(|p| {
            let Some(mut j) = snap.rpc_rebased("worldTrinity.getBaseInfo", now_ts) else {
                return vmap!("ret" => "ok");
            };
            if let PlayerJson::Object(ref mut obj) = j {
                obj.insert("ret".into(), PlayerJson::from("ok"));
                overlay_player_fields(obj, p);
            }
            player_json_to_amf3(&j)
        }),
        "worldTrinity.getRankList" => rpc_ok(snap_amf("worldTrinity.getRankList", now_ts)),
        "worldTrinity.getPromotionInfo" => {
            rpc_ok(snap_amf("worldTrinity.getPromotionInfo", now_ts))
        }
        "worldTrinity.getPromotionReport" => rpc_ok(vmap!(
            "report" => Value::empty_array(),
            "noFight" => true,
        )),
        "worldTrinity.getSupportList" => rpc_ok(snap_amf("worldTrinity.getSupportList", now_ts)),
        "worldTrinity.getBattleList" => rpc_ok(snap_amf("worldTrinity.getBattleList(1)", now_ts)),
        "worldTrinity.getInviteList" => rpc_ok(Value::empty_array()),
        "worldTrinity.getUserFormationInfo" => rpc_ok(formation_for_args(ctx, req)),
        "worldTrinity.getTeamFormation"
        | "worldTrinity.getTeamFormationByTid"
        | "worldTrinity.getOtherTeamFormation" => {
            ctx.read_profile(|p| build_trinity_members_map(p, true))
        }
        "worldTrinity.getBattleRecordByRecordId" => {
            let brid = arg_u64_loose(req, 0).unwrap_or(0);
            let blob = if brid > 0 {
                ctx.gameplay
                    .copy
                    .get_record_blob(brid)
                    .map(Value::ByteArray)
                    .unwrap_or_else(Value::empty_array)
            } else {
                Value::empty_array()
            };
            rpc_ok(vmap!("atkRet" => blob))
        }
        "worldTrinity.createTeam" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_trinity");
                st.insert("in_team".into(), PlayerJson::from(1u32));
                save_mode_state(p, "tivo_trinity", st);
                Ok(())
            },
            |p, ()| build_trinity_members_map(p, false),
        ),
        "worldTrinity.enterRoom" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_trinity");
            let full = st_u64(&st, "has_robots", 0) > 0;
            vmap!(
                "ret" => "ok",
                "tid" => 20_001,
                "member" => build_trinity_members_map(p, full),
            )
        }),
        "worldTrinity.autoInviteRobot" => {
            let Some(p_snap) = ctx.store.get_player(ctx.uid).cloned() else {
                return rpc_err("player_missing");
            };
            if let Err(e) = ctx.store.mutate_player(ctx.uid, now_ts, |p| {
                let mut st = get_mode_state(p, "tivo_trinity");
                st.insert("in_team".into(), PlayerJson::from(1u32));
                st.insert("has_robots".into(), PlayerJson::from(1u32));
                save_mode_state(p, "tivo_trinity", st);
                Ok(())
            }) {
                return rpc_err(map_player_err(e));
            }
            let members = build_trinity_members_map(&p_snap, true);
            let push = S2cEnvelope::push(
                "re.worldTrinity.refreshTeam",
                vmap!("tid" => 20_001, "member" => members),
            )
            .with_time(now_i64);
            rpc_ok_with_pushes(Value::String("ok".into()), vec![push])
        }
        "worldTrinity.register" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_trinity");
                st.insert("is_reg".into(), PlayerJson::from(1u32));
                save_mode_state(p, "tivo_trinity", st);
                Ok(())
            },
            |p, ()| {
                vmap!(
                    "ret" => "ok",
                    "tid" => 20_001,
                    "name" => format!("Đội_{}", p.uname),
                    "team_icon" => 1,
                    "server_id" => p.server_id.max(1) as i32,
                    "fight_force" => u64_to_amf3(p.fc.max(1).saturating_mul(3)),
                )
            },
        ),
        "worldTrinity.updateBattleInfo" => rpc_ok(vmap!(
            "ret" => "ok",
            "change" => 1,
            "formation" => Value::empty_array(),
        )),
        "worldTrinity.changeFormation" => rpc_ok(vmap!("ret" => "ok")),
        "worldTrinity.ready"
        | "worldTrinity.quitTeam"
        | "worldTrinity.leave"
        | "worldTrinity.support"
        | "worldTrinity.invite"
        | "worldTrinity.kickOut"
        | "worldTrinity.teamChat" => rpc_ok_str(),
        "worldTrinity.matchEnemy" | "worldTrinity.attack" => {
            let Some(btl) = run_tivo_battle(ctx, 0, 710_007, "KíchĐấu_Đội", 120, 750_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_trinity");
                    let sc = st_u64(&st, "score", 0) + if btl.is_win { 50 } else { 15 };
                    st.insert("score".into(), PlayerJson::from(sc));
                    save_mode_state(p, "tivo_trinity", st);
                    p.grant_currency(CurrencyType::Gold, 60, now_ts);
                    p.grant_currency(CurrencyType::Copper, 60_000, now_ts);
                    Ok(sc)
                },
                |p, sc| {
                    let va_member = Value::dense_array(vec![
                        build_trinity_member(p, 1, true),
                        build_trinity_member(p, 2, true),
                        build_trinity_member(p, 3, true),
                    ]);
                    vmap!(
                        "ret" => "ok",
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "fightStr" => btl.fight_amf.clone(),
                        "br" => vmap!(
                            "score" => sc as i32,
                            "result" => i32::from(btl.is_win),
                            "brid" => u64_to_amf3(btl.brid),
                            "battleRecord" => btl.fight_amf.clone(),
                            "fightStr" => btl.fight_amf.clone(),
                        ),
                        "enemy" => vmap!(
                            "tid" => 20_002,
                            "name" => "KíchĐấu_Đội",
                            "team_icon" => 2,
                            "server_id" => 2_900_161,
                            "fight_force" => u64_to_amf3(750_000),
                            "va_member" => va_member,
                        ),
                    )
                },
            )
        }

        // ====================================================================
        // 2. worldteam (Tổ Đội Liên SV)
        // ====================================================================
        "worldteam.getWorldTeamInfo" => ctx.read_profile(|p| {
            let Some(mut j) = snap.rpc_rebased("worldteam.getWorldTeamInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                overlay_player_fields(obj, p);
                obj.insert("today_level".into(), PlayerJson::from(p.level.max(1)));
                // Ensure `WorldTeamInfo:isInAttackTime()` (`period_bgn_time < now < attack_end_time`) is live.
                let mut tc = obj
                    .get("time_config")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                tc.insert(
                    "period_bgn_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(3_600)),
                );
                tc.insert(
                    "attack_bgn_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(3_600)),
                );
                tc.insert(
                    "attack_end_time".into(),
                    PlayerJson::from(now_ts.saturating_add(86_400)),
                );
                tc.insert(
                    "period_end_time".into(),
                    PlayerJson::from(now_ts.saturating_add(172_800)),
                );
                obj.insert("time_config".into(), PlayerJson::Object(tc));
            }
            player_json_to_amf3(&j)
        }),
        "worldteam.getRankList" => {
            ctx.read_profile(|p| snap_with_self("worldteam.getRankList", p, now_ts))
        }
        "worldteam.getFormation" => rpc_ok(formation_for_args(ctx, req)),
        "worldteam.getGuildMember" => rpc_ok(Value::empty_array()),
        "worldteam.createTeam"
        | "worldteam.matchTeam"
        | "worldteam.oneKeyInvite"
        | "worldteam.autoInviteRobot" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_worldteam");
                st.insert("in_team".into(), PlayerJson::from(1u32));
                if matches!(m, "worldteam.oneKeyInvite" | "worldteam.autoInviteRobot") {
                    st.insert("has_npcs".into(), PlayerJson::from(1u32));
                }
                let with_npcs = st_u64(&st, "has_npcs", 0) > 0 || m == "worldteam.matchTeam";
                save_mode_state(p, "tivo_worldteam", st);
                Ok(with_npcs)
            },
            |p, with_npcs| {
                vmap!(
                    "ret" => "ok",
                    "tid" => 30_001,
                    "team_info" => build_worldteam_team_info(p, with_npcs),
                )
            },
        ),
        "worldteam.buyRewardNum" => {
            let cnt = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 20);
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, cnt * 50, now_ts)?;
                    let mut st = get_mode_state(p, "tivo_worldteam");
                    st.insert(
                        "buy_reward_num".into(),
                        PlayerJson::from(st_u64(&st, "buy_reward_num", 0) + cnt),
                    );
                    save_mode_state(p, "tivo_worldteam", st);
                    Ok(())
                },
                |_, ()| vmap!("ret" => "ok"),
            )
        }
        "worldteam.stop"
        | "worldteam.ready"
        | "worldteam.cancelReady"
        | "worldteam.quit"
        | "worldteam.setOpenStatus"
        | "worldteam.adjust"
        | "worldteam.kick"
        | "worldteam.invite"
        | "worldteam.sendInfo" => rpc_ok(vmap!("ret" => "ok")),
        "worldteam.start" => {
            let Some(btl) = run_tivo_battle(ctx, 0, 710_008, "TổĐội_ĐốiThủ", 120, 750_000)
            else {
                return rpc_err("player_not_found");
            };
            if let Err(e) = ctx.store.mutate_player(ctx.uid, now_ts, |p| {
                p.grant_currency(CurrencyType::WorldTeamCoin, 100, now_ts);
                p.grant_currency(CurrencyType::Gold, 60, now_ts);
                p.grant_currency(CurrencyType::Copper, 60_000, now_ts);
                Ok(())
            }) {
                return rpc_err(map_player_err(e));
            }
            let p_start = S2cEnvelope::push("push.worldteam.startMatch", vmap!("ret" => "ok"))
                .with_time(now_i64);
            let p_done = S2cEnvelope::push(
                "push.worldteam.doneBattle",
                vmap!(
                    "ret" => "ok",
                    "result" => i32::from(btl.is_win),
                    "point" => if btl.is_win { 50 } else { 20 },
                    "point_bonus" => 10,
                    "world_team_coin" => 100,
                    "world_team_coin_bonus" => 20,
                    "brid" => u64_to_amf3(btl.brid),
                    "battleRecord" => btl.fight_amf.clone(),
                ),
            )
            .with_time(now_i64);
            ctx.finish_sync(
                None,
                &[],
                true,
                vec![p_start, p_done],
                Vec::new(),
                false,
                |_| vmap!("ret" => "ok"),
            )
        }
        "worldteam.attack" => {
            let Some(btl) = run_tivo_battle(ctx, 0, 710_008, "TổĐội_ĐốiThủ", 120, 750_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    p.grant_currency(CurrencyType::WorldTeamCoin, 100, now_ts);
                    p.grant_currency(CurrencyType::Gold, 60, now_ts);
                    p.grant_currency(CurrencyType::Copper, 60_000, now_ts);
                    Ok(())
                },
                |_, ()| {
                    vmap!(
                        "ret" => "ok",
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "fightStr" => btl.fight_amf.clone(),
                    )
                },
            )
        }
        "worldteam.fetchReward" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_worldteam");
                    claim_mode_id(&mut st, "rewards", rid)?;
                    save_mode_state(p, "tivo_worldteam", st);
                    p.grant_currency(CurrencyType::Gold, 120, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        _ => None,
    }
}
