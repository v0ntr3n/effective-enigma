use super::*;
use crate::tivo_world_snapshot::{json_u64, overlay_player_fields, TivoWorldSnapshot};
use gserver_gameplay::state_sync::u64_to_amf3;
use gserver_player::PlayerProfile;

fn build_contest_page_info(
    snap: &TivoWorldSnapshot,
    now_ts: u64,
    page: u32,
    my_pos: i64,
    p: &PlayerProfile,
) -> Value {
    let start = (page.saturating_sub(1)) * 8 + 1;
    let base_rows: Vec<PlayerJson> = snap
        .rpc_rebased("contest.getPageInfo(1)", now_ts)
        .and_then(|j| j.as_object().cloned())
        .map(|m| m.into_values().collect())
        .unwrap_or_default();
    let mut out = Vec::with_capacity(8);
    for pos in start..start + 8 {
        if i64::from(pos) == my_pos {
            let sid = p.server_id.max(1);
            out.push((
                pos.to_string(),
                vmap!(
                    "pos" => pos as i32,
                    "npc_id" => 0,
                    "pid" => p.pid.as_str(),
                    "server_id" => sid as i32,
                    "va_info" => vmap!(
                        "fight_force" => u64_to_amf3(p.fc.max(1)),
                        "name" => p.uname.as_str(),
                        "level" => p.level.max(1) as i32,
                        "utid" => p.utid.max(1) as i32,
                        "dress_id" => p.dress_id.clamp(1, 124) as i32,
                        "avatar_id" => p.avatar_id as i32,
                    ),
                ),
            ));
            continue;
        }
        let idx = (pos - 1) as usize;
        let entry = if !base_rows.is_empty() {
            let mut row = base_rows[idx % base_rows.len()].clone();
            if let PlayerJson::Object(ref mut obj) = row {
                let wrap = (idx / base_rows.len()) as u64;
                if wrap > 0 {
                    let base_pid = json_u64(obj.get("pid")).unwrap_or(8_100_000 + u64::from(pos));
                    obj.insert(
                        "pid".into(),
                        PlayerJson::from(base_pid + wrap * 100_000 + u64::from(pos)),
                    );
                }
                obj.insert("pos".into(), PlayerJson::from(pos));
                obj.insert("npc_id".into(), PlayerJson::from(0u32));
            }
            player_json_to_amf3(&row)
        } else {
            vmap!(
                "pos" => pos as i32,
                "npc_id" => 0,
                "pid" => u64_to_amf3(8_100_000 + u64::from(pos)),
                "server_id" => 2_900_161,
                "va_info" => vmap!(
                    "fight_force" => u64_to_amf3(600_000),
                    "name" => format!("LôiĐài_{pos}"),
                    "level" => 120,
                    "utid" => 17,
                    "dress_id" => 1,
                    "avatar_id" => 0,
                ),
            )
        };
        out.push((pos.to_string(), entry));
    }
    Value::map(out)
}

fn lookup_recorded_battle_amf(ctx: &RpcCtx<'_>, brid: u64) -> Value {
    if brid > 0 {
        if let Some(blob) = ctx.gameplay.copy.get_record_blob(brid) {
            return Value::ByteArray(blob);
        }
    }
    Value::empty_array()
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let snap = TivoWorldSnapshot::global();
    match m {
        // ====================================================================
        // 1. contest (Đấu Lôi Đài)
        // ====================================================================
        "contest.getContestInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_contest");
            let Some(mut j) = snap.rpc_rebased("contest.getContestInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                overlay_player_fields(obj, p);
                // Active audition window (`preliminaries_last_time = 172_800s`) so
                // `ContestData` resolves `CONTEST_TIME_STATE_GET32` + `CONTEST_STATE_TIME2`.
                obj.insert(
                    "begin_time".into(),
                    PlayerJson::from(now_ts.saturating_sub(600)),
                );
                obj.insert("fight_force".into(), PlayerJson::from(p.fc.max(1)));
                obj.insert(
                    "update_fmt_time".into(),
                    PlayerJson::from(st_u64(&st, "update_fmt_time", 0)),
                );
                obj.insert(
                    "challenge_time".into(),
                    PlayerJson::from(st_u64(&st, "challenge_time", 0)),
                );
                if let Some(sp) = st.get("support_pos").and_then(PlayerJson::as_u64) {
                    obj.insert("support_pos".into(), PlayerJson::from(sp));
                }
                let persisted_pos = st.get("pos").and_then(PlayerJson::as_i64);
                if let Some(pos) = persisted_pos {
                    obj.insert("pos".into(), PlayerJson::from(pos));
                } else if st_u64(&st, "signed_up", 0) > 0 {
                    obj.insert("pos".into(), PlayerJson::from(1u32));
                } else {
                    obj.insert("pos".into(), PlayerJson::from(-1i32));
                }
            }
            player_json_to_amf3(&j)
        }),
        "contest.enterContest" | "contest.leaveContest" => rpc_ok_str(),
        "contest.updateFightInfo" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_contest");
                st.insert("update_fmt_time".into(), PlayerJson::from(now_ts));
                save_mode_state(p, "tivo_contest", st);
                Ok(p.fc.max(1))
            },
            |_, fc| {
                vmap!(
                    "ret" => "ok",
                    "fight_force" => u64_to_amf3(fc),
                    "update_fmt_time" => u64_to_amf3(now_ts),
                )
            },
        ),
        "contest.getPageInfo" => {
            let page = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 4) as u32;
            ctx.read_profile(|p| {
                let st = get_mode_state(p, "tivo_contest");
                let my_pos = st.get("pos").and_then(PlayerJson::as_i64).unwrap_or(
                    if st_u64(&st, "signed_up", 0) > 0 {
                        1
                    } else {
                        -1
                    },
                );
                build_contest_page_info(snap, now_ts, page, my_pos, p)
            })
        }
        "contest.getAuditionRecord" => rpc_ok(snap_amf("contest.getAuditionRecord", now_ts)),
        "contest.getPromotionReport" => rpc_ok(vmap!(
            "report" => Value::empty_array(),
            "noFight" => true,
        )),
        "contest.getBattleRecordByRecordId" => {
            let brid = arg_u64_loose(req, 0).unwrap_or(0);
            rpc_ok(lookup_recorded_battle_amf(ctx, brid))
        }
        "contest.getPromotionInfo" => rpc_ok(snap_amf("contest.getPromotionInfo", now_ts)),
        "contest.getTempleInfo" => rpc_ok(snap_amf("contest.getTempleInfo", now_ts)),
        "contest.getBattleDataOfUser" => rpc_ok(formation_for_args(ctx, req)),
        "contest.getMySupport" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_contest");
            vmap!("support_pos" => st_u64(&st, "support_pos", 0) as i32)
        }),
        "contest.signUp" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_contest");
                st.insert("signed_up".into(), PlayerJson::from(1u32));
                save_mode_state(p, "tivo_contest", st);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),
        "contest.support" | "contest.cheer" => {
            let pos = arg_u64_loose(req, 0).unwrap_or(1);
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_contest");
                    st.insert("support_pos".into(), PlayerJson::from(pos));
                    save_mode_state(p, "tivo_contest", st);
                    p.grant_currency(CurrencyType::Copper, 30_000, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "contest.worship" => ctx.mutate_sync_user(
            |p| {
                let today = gserver_player::utc7_day_index(now_ts);
                let mut st = get_mode_state(p, "tivo_contest");
                if st_u64(&st, "worship_day", u64::MAX) == today {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                st.insert("worship_day".into(), PlayerJson::from(today));
                save_mode_state(p, "tivo_contest", st);
                p.grant_currency(CurrencyType::Gold, 50, now_ts);
                p.grant_currency(CurrencyType::Copper, 50_000, now_ts);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),
        "contest.challenge" | "contest.attack" => {
            let target_pos = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 32);
            let target_pid = arg_u64_loose(req, 2).unwrap_or(0);
            let Some(btl) =
                run_tivo_battle(ctx, target_pid, 710_002, "LôiĐài_ĐốiThủ", 110, 600_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_contest");
                    let wins = st_u64(&st, "wins", 0) + u64::from(btl.is_win);
                    st.insert("wins".into(), PlayerJson::from(wins));
                    st.insert("challenge_time".into(), PlayerJson::from(now_ts));
                    if btl.is_win {
                        st.insert("pos".into(), PlayerJson::from(target_pos));
                    }
                    save_mode_state(p, "tivo_contest", st);
                    p.grant_currency(CurrencyType::Gold, if btl.is_win { 60 } else { 20 }, now_ts);
                    p.grant_currency(CurrencyType::Copper, 50_000, now_ts);
                    Ok(())
                },
                |_, ()| {
                    vmap!(
                        "ret" => "ok",
                        "result" => i32::from(btl.is_win),
                        "challenge_time" => u64_to_amf3(now_ts),
                        "battleRecord" => btl.fight_amf.clone(),
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "fightStr" => btl.fight_amf.clone(),
                    )
                },
            )
        }

        // ====================================================================
        // 2. lordwar (Quần Hùng Tranh Bá)
        // ====================================================================
        "lordwar.getLordInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "tivo_lordwar");
            let Some(mut j) = snap.rpc_rebased("lordwar.getLordInfo", now_ts) else {
                return vmap!("ret" => "ok", "round" => 0, "worship_time" => 0, "room_id" => 1, "team_id" => 1);
            };
            if let PlayerJson::Object(ref mut obj) = j {
                if let Some(wt) = st.get("worship_time").and_then(PlayerJson::as_u64) {
                    obj.insert("worship_time".into(), PlayerJson::from(wt));
                }
                if let Some(ut) = st.get("update_fmt_time").and_then(PlayerJson::as_u64) {
                    obj.insert("update_fmt_time".into(), PlayerJson::from(ut));
                }
            }
            player_json_to_amf3(&j)
        }),
        "lordwar.enterLordwar" | "lordwar.leaveLordwar" | "lordwar.clearFmtCd" => rpc_ok_str(),
        "lordwar.updateFightInfo" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_lordwar");
                st.insert("update_fmt_time".into(), PlayerJson::from(now_ts));
                save_mode_state(p, "tivo_lordwar", st);
                Ok(())
            },
            |_, ()| vmap!("update" => "ok", "time" => u64_to_amf3(now_ts)),
        ),
        "lordwar.getPromotionInfo" => rpc_ok(snap_amf("lordwar.getPromotionInfo", now_ts)),
        "lordwar.getPromotionBtl" => rpc_ok(vmap!("ret" => "ok", "report" => Value::empty_array())),
        "lordwar.getBattleDataOfUser" => rpc_ok(formation_for_args(ctx, req)),
        "lordwar.serverReward" => rpc_ok(vmap!("ret" => "ok")),
        "lordwar.recordAdInfo" => rpc_ok(Value::empty_array()),
        "lordwar.getTempleInfo" => rpc_ok(snap_amf("lordwar.getTempleInfo", now_ts)),
        "lordwar.getMyteamInfo" => rpc_ok(snap_amf("lordwar.getMyteamInfo", now_ts)),
        "lordwar.getMyRecord" => rpc_ok(snap_amf("lordwar.getMyRecord", now_ts)),
        "lordwar.getMySupport" => rpc_ok(snap_amf("lordwar.getMySupport", now_ts)),
        "lordwar.getSupportSucTop" => rpc_ok(snap_amf("lordwar.getSupportSucTop(0)", now_ts)),
        "lordwar.register" | "lordwar.signUp" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "tivo_lordwar");
                st.insert("registered".into(), PlayerJson::from(1u32));
                save_mode_state(p, "tivo_lordwar", st);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),
        "lordwar.support" | "lordwar.cheer" => {
            let tid = arg_u64_loose(req, 0).unwrap_or(1);
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "tivo_lordwar");
                    st.insert("support_id".into(), PlayerJson::from(tid));
                    save_mode_state(p, "tivo_lordwar", st);
                    p.grant_currency(CurrencyType::Copper, 30_000, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "lordwar.worship" => ctx.mutate_sync_user(
            |p| {
                let today = gserver_player::utc7_day_index(now_ts);
                let mut st = get_mode_state(p, "tivo_lordwar");
                if st_u64(&st, "worship_day", u64::MAX) == today {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                st.insert("worship_day".into(), PlayerJson::from(today));
                st.insert("worship_time".into(), PlayerJson::from(now_ts));
                save_mode_state(p, "tivo_lordwar", st);
                p.grant_currency(CurrencyType::Gold, 60, now_ts);
                p.grant_currency(CurrencyType::Copper, 60_000, now_ts);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),

        _ => None,
    }
}
