use super::*;
use crate::tivo_world_snapshot::TivoWorldSnapshot;
use gserver_gameplay::state_sync::u64_to_amf3;

fn cw_fighter_dto(pid: u64, uname: &str, fc: u64, country_id: i32) -> Value {
    vmap!(
        "server_id" => 1,
        "server_name" => "S161.Võ Xương",
        "pid" => u64_to_amf3(pid),
        "uid" => u64_to_amf3(pid),
        "uname" => uname,
        "utid" => 1,
        "htid" => 10_001,
        "dress_id" => 1,
        "level" => 120,
        "quality" => 6,
        "country_id" => country_id,
        "fight_force" => u64_to_amf3(fc),
        "hp_percent" => 100,
    )
}

fn replay_or_fallback_blob(ctx: &mut RpcCtx<'_>, brid: u64, strongh: u32, label: &str) -> Value {
    if brid > 0 {
        if let Some(blob) = ctx.gameplay.copy.get_record_blob(brid) {
            return Value::ByteArray(blob);
        }
    }
    if let Some(btl) = run_tivo_battle(ctx, 0, strongh, label, 120, 700_000) {
        return btl.fight_amf;
    }
    Value::ByteArray(Vec::new())
}

fn enable_city_actions(cities: &mut PlayerJson) {
    match cities {
        PlayerJson::Object(map) => {
            for v in map.values_mut() {
                if let PlayerJson::Object(cell) = v {
                    cell.insert("can_declare".into(), PlayerJson::from(1u32));
                    cell.insert("can_defend".into(), PlayerJson::from(1u32));
                }
            }
        }
        PlayerJson::Array(arr) => {
            for v in arr.iter_mut() {
                if let PlayerJson::Object(cell) = v {
                    cell.insert("can_declare".into(), PlayerJson::from(1u32));
                    cell.insert("can_defend".into(), PlayerJson::from(1u32));
                }
            }
        }
        _ => {}
    }
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let snap = TivoWorldSnapshot::global();
    match m {
        // ====================================================================
        // 1. crossClanBattle (Thiên Quân Tranh Bá)
        // ====================================================================
        "crossClanBattle.getInfo" | "crossClanBattle.getMyInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "world_crossclan");
            let Some(mut j) = snap.rpc_rebased("crossClanBattle.getMyInfo", now_ts) else {
                return vmap!("ret" => "ok", "round" => 1, "status" => 1);
            };
            if let PlayerJson::Object(ref mut obj) = j {
                // Keep tournament in active open window instead of ended round=8/status=0.
                obj.insert("ret".into(), PlayerJson::from("ok"));
                obj.insert("round".into(), PlayerJson::from(1u32));
                obj.insert("status".into(), PlayerJson::from(1u32));
                if let Some(rt) = st.get("register_time").and_then(PlayerJson::as_u64) {
                    obj.insert("register_time".into(), PlayerJson::from(rt));
                }
                obj.insert(
                    "buy_streak_num".into(),
                    PlayerJson::from(st_u64(&st, "buy_streak_num", 0)),
                );
                obj.insert(
                    "ins_num".into(),
                    PlayerJson::from(st_u64(&st, "ins_num", 0)),
                );
                if let Some(wt) = st.get("worship_time").and_then(PlayerJson::as_u64) {
                    obj.insert("worship_time".into(), PlayerJson::from(wt));
                }
            }
            player_json_to_amf3(&j)
        }),
        "crossClanBattle.register" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "world_crossclan");
                st.insert("register_time".into(), PlayerJson::from(now_ts));
                save_mode_state(p, "world_crossclan", st);
                Ok(())
            },
            |_, ()| vmap!("ret" => "ok", "register_time" => u64_to_amf3(now_ts)),
        ),
        "crossClanBattle.buyStreak" => ctx.mutate_sync_user(
            |p| {
                p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                let mut st = get_mode_state(p, "world_crossclan");
                st.insert(
                    "buy_streak_num".into(),
                    PlayerJson::from(st_u64(&st, "buy_streak_num", 0) + 1),
                );
                save_mode_state(p, "world_crossclan", st);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),
        "crossClanBattle.inspirate" => {
            let mode = arg_u64_loose(req, 0).unwrap_or(1);
            ctx.mutate_sync_user(
                |p| {
                    if mode == 2 {
                        p.consume_currency(CurrencyType::Gold, 20, now_ts)?;
                    } else {
                        p.consume_currency(CurrencyType::Copper, 50_000, now_ts)?;
                    }
                    let mut st = get_mode_state(p, "world_crossclan");
                    st.insert("ins_num".into(), PlayerJson::from(st_u64(&st, "ins_num", 0) + 1));
                    save_mode_state(p, "world_crossclan", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "crossClanBattle.enter"
        | "crossClanBattle.leave"
        | "crossClanBattle.updateFightInfo"
        | "crossClanBattle.saveCombatants" => rpc_ok_str(),
        "crossClanBattle.getBetNum" => rpc_ok(vmap!("num" => 0)),
        "crossClanBattle.getGuildMemberInfo" => ctx.read_profile(|p| {
            Value::dense_array(vec![vmap!(
                "uid" => u64_to_amf3(p.uid),
                "pid" => u64_to_amf3(p.uid),
                "uname" => p.uname.as_str(),
                "utid" => 1,
                "level" => p.level as i32,
                "fight_force" => u64_to_amf3(p.fc.max(250_000)),
                "is_combatant" => 1,
            )])
        }),
        "crossClanBattle.getPromotionTeamList" => rpc_ok(Value::empty_array()),
        "crossClanBattle.getPromotionBtl" => {
            rpc_ok(vmap!("ret" => "ok", "report" => Value::empty_array()))
        }
        "crossClanBattle.getRecordById" | "crossClanBattle.getBtlById" => {
            let brid = arg_u64_loose(req, 0).unwrap_or(0);
            rpc_ok(replay_or_fallback_blob(ctx, brid, 720_006, "ThiênQuân_Địch"))
        }
        "crossClanBattle.getCrashById" => rpc_ok(vmap!("ret" => "ok")),
        "crossClanBattle.getServerList" => {
            rpc_ok(snap_amf("crossClanBattle.getServerList", now_ts))
        }
        "crossClanBattle.getPromotionInfo" | "crossClanBattle.getHisPromotionInfo" => {
            ctx.read_profile(|_| {
                let Some(mut j) = snap.rpc_rebased("crossClanBattle.getPromotionInfo", now_ts)
                else {
                    return vmap!("arrProGuild" => Value::empty_array(), "round" => 1, "status" => 1);
                };
                if let PlayerJson::Object(ref mut obj) = j {
                    obj.entry("arrProGuild".into())
                        .or_insert_with(|| PlayerJson::Array(Vec::new()));
                }
                player_json_to_amf3(&j)
            })
        }
        "crossClanBattle.getTempleInfo" => {
            rpc_ok(snap_amf("crossClanBattle.getTempleInfo", now_ts))
        }
        "crossClanBattle.getGuildInsInfo" => {
            rpc_ok(snap_amf("crossClanBattle.getGuildInsInfo", now_ts))
        }
        "crossClanBattle.getMySupportInfo" => {
            rpc_ok(snap_amf("crossClanBattle.getMySupportInfo", now_ts))
        }
        "crossClanBattle.getMyGuildRecord" => {
            rpc_ok(snap_amf("crossClanBattle.getMyGuildRecord", now_ts))
        }
        "crossClanBattle.bet" | "crossClanBattle.support" | "crossClanBattle.cheer" => {
            let gid = arg_u64_loose(req, 0).unwrap_or(1);
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_crossclan");
                    st.insert("support_gid".into(), PlayerJson::from(gid));
                    save_mode_state(p, "world_crossclan", st);
                    p.grant_currency(CurrencyType::Copper, 40_000, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "crossClanBattle.worship" => ctx.mutate_sync_user(
            |p| {
                let today = gserver_player::utc7_day_index(now_ts);
                let mut st = get_mode_state(p, "world_crossclan");
                if st_u64(&st, "worship_day", u64::MAX) == today {
                    return Err(PlayerError::InvalidParameter("already_claimed".into()));
                }
                st.insert("worship_day".into(), PlayerJson::from(today));
                st.insert("worship_time".into(), PlayerJson::from(now_ts));
                save_mode_state(p, "world_crossclan", st);
                p.grant_currency(CurrencyType::Gold, 60, now_ts);
                p.grant_currency(CurrencyType::Copper, 60_000, now_ts);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),

        // ====================================================================
        // 2. countryWar (Công Thành Lược Địa / Quốc Chiến)
        // ====================================================================
        "countryWar.getInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "world_countrywar");
            let Some(mut j) = snap.rpc_rebased("countryWar.getInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                if let Some(PlayerJson::Object(ref mut u)) = obj.get_mut("user") {
                    if let Some(cid) = st.get("city_id").and_then(PlayerJson::as_u64) {
                        u.insert("city_id".into(), PlayerJson::from(cid));
                    }
                }
                if let Some(all_city) = obj.get_mut("allCity") {
                    enable_city_actions(all_city);
                }
                let declaring: Vec<PlayerJson> = st_obj(&st, "declaring")
                    .keys()
                    .filter_map(|k| k.parse::<u32>().ok().map(PlayerJson::from))
                    .collect();
                if !declaring.is_empty() {
                    obj.insert("declaring".into(), PlayerJson::Array(declaring));
                }
                let defending: Vec<PlayerJson> = st_obj(&st, "defending")
                    .keys()
                    .filter_map(|k| k.parse::<u32>().ok().map(PlayerJson::from))
                    .collect();
                if !defending.is_empty() {
                    obj.insert("defending".into(), PlayerJson::Array(defending));
                }
            }
            player_json_to_amf3(&j)
        }),
        "countryWar.getTaskInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "world_countrywar");
            let claimed = st_obj(&st, "tasks");
            let Some(mut j) = snap.rpc_rebased("countryWar.getTaskInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Array(ref mut arr) = j {
                for row in arr.iter_mut() {
                    if let PlayerJson::Object(ref mut cell) = row {
                        let id_k = cell
                            .get("id")
                            .or_else(|| cell.get("task_id"))
                            .and_then(PlayerJson::as_u64)
                            .map(|n| n.to_string())
                            .unwrap_or_default();
                        if !id_k.is_empty() && st_u64(&claimed, &id_k, 0) > 0 {
                            // Lua reads cell.state == 3 as claimed.
                            cell.insert("state".into(), PlayerJson::from(3u32));
                            cell.insert("status".into(), PlayerJson::from(2u32));
                            cell.insert("is_receive".into(), PlayerJson::from(1u32));
                        }
                    }
                }
            }
            player_json_to_amf3(&j)
        }),
        "countryWar.getCountryInfo" => rpc_ok(snap_amf("countryWar.getCountryInfo", now_ts)),
        "countryWar.getCountryRank" => {
            ctx.read_profile(|p| snap_with_self("countryWar.getCountryRank", p, now_ts))
        }
        "countryWar.getDefendRank" => {
            ctx.read_profile(|p| snap_with_self("countryWar.getDefendRank", p, now_ts))
        }
        "countryWar.getDamageRank" => {
            ctx.read_profile(|p| snap_with_self("countryWar.getDamageRank", p, now_ts))
        }
        "countryWar.getKillRank" => {
            ctx.read_profile(|p| snap_with_self("countryWar.getKillRank", p, now_ts))
        }
        "countryWar.getWorldLog" => {
            ctx.read_profile(|p| snap_with_self("countryWar.getWorldLog", p, now_ts))
        }
        "countryWar.getPersonalLog" => {
            ctx.read_profile(|p| snap_with_self("countryWar.getPersonalLog", p, now_ts))
        }
        "countryWar.enterCountryWar" | "countryWar.leaveCountryWar" => rpc_ok_str(),
        "countryWar.getCityInfo" => {
            let cid = arg_u64_loose(req, 0).unwrap_or(1) as i32;
            ctx.read_profile(|p| {
                let defs = Value::dense_array(vec![
                    cw_fighter_dto(750_001, "ThủThành_Giáp", 620_000, 1),
                    cw_fighter_dto(750_002, "ThủThành_Ất", 680_000, 1),
                ]);
                let atks = Value::dense_array(vec![cw_fighter_dto(
                    p.uid,
                    &p.uname,
                    p.fc.max(250_000),
                    2,
                )]);
                vmap!(
                    "city_id" => cid,
                    "country_id" => 1,
                    "battling" => 0,
                    "user_def" => defs.clone(),
                    "user_atk" => atks.clone(),
                    "defenders" => defs,
                    "attackers" => atks,
                )
            })
        }
        "countryWar.adjustPosition" | "countryWar.move" => {
            let cid = arg_u64_loose(req, 0).unwrap_or(1);
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_countrywar");
                    st.insert("city_id".into(), PlayerJson::from(cid));
                    save_mode_state(p, "world_countrywar", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "countryWar.attack" | "countryWar.defend" => {
            let cid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            let Some(btl) =
                run_tivo_battle(ctx, 0, 720_005 + cid, "QuốcChiến_ThủThành", 120, 700_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_countrywar");
                    st.insert("city_id".into(), PlayerJson::from(cid));
                    st.insert("kills".into(), PlayerJson::from(st_u64(&st, "kills", 0) + 1));
                    let bucket = if m == "countryWar.attack" {
                        "declaring"
                    } else {
                        "defending"
                    };
                    let mut list = st_obj(&st, bucket);
                    list.insert(cid.to_string(), PlayerJson::from(1u32));
                    st.insert(bucket.into(), PlayerJson::Object(list));
                    save_mode_state(p, "world_countrywar", st);
                    p.grant_currency(CurrencyType::Gold, 50, now_ts);
                    p.grant_currency(CurrencyType::Copper, 80_000, now_ts);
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
        "countryWar.userAttack" => {
            let target_pid = arg_u64_loose(req, 1)
                .or_else(|| arg_u64_loose(req, 0))
                .unwrap_or(0);
            let Some(btl) =
                run_tivo_battle(ctx, target_pid, 720_008, "QuốcChiến_ĐốiThủ", 120, 700_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_countrywar");
                    st.insert("kills".into(), PlayerJson::from(st_u64(&st, "kills", 0) + 1));
                    save_mode_state(p, "world_countrywar", st);
                    p.grant_currency(CurrencyType::Gold, 40, now_ts);
                    p.grant_currency(CurrencyType::Copper, 60_000, now_ts);
                    Ok(())
                },
                // Lua expects raw fight ByteArray directly from countryWar.userAttack.
                |_, ()| btl.fight_amf.clone(),
            )
        }
        "countryWar.getFormationInfo" => rpc_ok(formation_for_args(ctx, req)),
        "countryWar.getBattleRecord"
        | "countryWar.getBattleRecordInCity"
        | "countryWar.getKillRankByRecordId"
        | "countryWar.getDamageRankByRecordId" => rpc_ok(Value::empty_array()),
        "countryWar.sendWorldMessage" | "countryWar.sendPersonMessage" => {
            let msg = req
                .args
                .iter()
                .rev()
                .find_map(Value::as_str)
                .unwrap_or("")
                .to_owned();
            rpc_ok(vmap!("error_code" => 10_000, "message" => msg))
        }
        "countryWar.receiveTaskReward" | "countryWar.receiveTaskRewardOneKey" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1001) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_countrywar");
                    if m == "countryWar.receiveTaskRewardOneKey" {
                        let mut claimed = st_obj(&st, "tasks");
                        let mut any = false;
                        // Authentic Country War task IDs are 1001..=1018.
                        for id in 1001..=1018u32 {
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
                    save_mode_state(p, "world_countrywar", st);
                    p.grant_currency(CurrencyType::Gold, 100, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        _ => None,
    }
}
