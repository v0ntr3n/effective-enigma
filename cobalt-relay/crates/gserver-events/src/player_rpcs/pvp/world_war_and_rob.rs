use super::*;
use crate::tivo_world_snapshot::TivoWorldSnapshot;
use gserver_gameplay::state_sync::u64_to_amf3;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let snap = TivoWorldSnapshot::global();
    match m {
        // ====================================================================
        // 5. clanRobGrain & 6. crossServerRobGrain (Cướp Lương & Áp Tiêu LSV)
        // ====================================================================
        "clanRobGrain.getMyInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "world_robgrain");
            let Some(mut j) = snap.rpc_rebased("clanRobGrain.getMyInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                obj.insert(
                    "rob_num".into(),
                    PlayerJson::from(st_u64(&st, "rob_num", 0)),
                );
                obj.insert(
                    "trans_num".into(),
                    PlayerJson::from(st_u64(&st, "trans_num", 0)),
                );
                obj.insert(
                    "car_tid".into(),
                    PlayerJson::from(st_u64(&st, "car_tid", 1).max(1)),
                );
            }
            player_json_to_amf3(&j)
        }),
        "clanRobGrain.getMapData" | "clanRobGrain.refreshMap" => {
            rpc_ok(snap_amf("clanRobGrain.getMapData", now_ts))
        }
        "clanRobGrain.getRankListInfo" => {
            ctx.read_profile(|p| snap_with_self("clanRobGrain.getRankListInfo(1)", p, now_ts))
        }
        "clanRobGrain.getCanOfferListInfo" | "clanRobGrain.getOfferList" => {
            rpc_ok(snap_amf("clanRobGrain.getCanOfferListInfo", now_ts))
        }
        "clanRobGrain.refreshCar" | "clanRobGrain.refresh" | "clanRobGrain.callCar" => ctx
            .mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_robgrain");
                    let next_tid = (st_u64(&st, "car_tid", 1) + 1).min(5);
                    st.insert("car_tid".into(), PlayerJson::from(next_tid));
                    save_mode_state(p, "world_robgrain", st);
                    Ok(next_tid)
                },
                |_, tid| vmap!("ret" => "ok", "car_tid" => tid as i32),
            ),
        "clanRobGrain.depart" | "clanRobGrain.escort" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "world_robgrain");
                st.insert(
                    "trans_num".into(),
                    PlayerJson::from(st_u64(&st, "trans_num", 0) + 1),
                );
                save_mode_state(p, "world_robgrain", st);
                p.grant_currency(CurrencyType::Copper, 120_000, now_ts);
                p.grant_currency(CurrencyType::Gold, 40, now_ts);
                Ok(())
            },
            |_, ()| vmap!("ret" => "ok", "arrive_time" => u64_to_amf3(now_ts + 300)),
        ),
        "clanRobGrain.robGrain" | "clanRobGrain.rob" => {
            let Some(btl) = run_tivo_battle(ctx, 0, 720_003, "ÁpTiêu_HộVệ", 105, 550_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_robgrain");
                    st.insert(
                        "rob_num".into(),
                        PlayerJson::from(st_u64(&st, "rob_num", 0) + 1),
                    );
                    save_mode_state(p, "world_robgrain", st);
                    p.grant_currency(CurrencyType::Copper, 100_000, now_ts);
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
        "clanRobGrain.fetchReward" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_robgrain");
                    claim_mode_id(&mut st, "rewards", rid)?;
                    save_mode_state(p, "world_robgrain", st);
                    p.grant_currency(CurrencyType::Gold, 80, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "crossServerRobGrain.getInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "world_cs_robgrain");
            let pay_st = get_mode_state(p, "cross_rob_grain");
            let Some(mut j) = snap.rpc_rebased("crossServerRobGrain.getInfo", now_ts) else {
                return Value::empty_array();
            };
            if let PlayerJson::Object(ref mut obj) = j {
                let rob_used = st_u64(&st, "rob_used", 0);
                let esc_used = st_u64(&st, "escort_used", 0);
                obj.insert(
                    "loot_num".into(),
                    PlayerJson::from(5u64.saturating_sub(rob_used)),
                );
                obj.insert(
                    "self_trans_num".into(),
                    PlayerJson::from(3u64.saturating_sub(esc_used)),
                );
                let r1 = st_u64(&pay_st, "recharge_1", 0);
                let mut r_map = BTreeMap::new();
                r_map.insert("1".into(), PlayerJson::from(r1));
                obj.insert("recharge_info".into(), PlayerJson::Object(r_map));
                obj.insert(
                    "fast_self_trans_num".into(),
                    PlayerJson::from(st_u64(&pay_st, "fast_self_trans_num", 0)),
                );
                obj.insert(
                    "card_end_time".into(),
                    PlayerJson::from(st_u64(&pay_st, "card_end_time", 0)),
                );
                obj.insert(
                    "card_daily_reward".into(),
                    PlayerJson::Bool(
                        st_u64(&pay_st, "card_daily_day_bucket", 0)
                            == gserver_player::utc7_day_index(now_ts),
                    ),
                );
            }
            player_json_to_amf3(&j)
        }),
        "crossServerRobGrain.getRobReport" => {
            rpc_ok(snap_amf("crossServerRobGrain.getRobReport", now_ts))
        }
        "crossServerRobGrain.getCartReport" => {
            rpc_ok(snap_amf("crossServerRobGrain.getCartReport", now_ts))
        }
        "crossServerRobGrain.refreshCartQuality" | "crossServerRobGrain.refresh" => {
            rpc_ok(vmap!("ret" => "ok", "quality" => 5))
        }
        "crossServerRobGrain.refreshMapInfo" | "crossServerRobGrain.getCartListByCGID" => {
            rpc_ok(vmap!(
                "ret" => "ok",
                "data" => vmap!(
                    "self_cart" => Value::empty_array(),
                    "group_cart" => Value::empty_array(),
                    "fast_cart" => Value::empty_array(),
                    "treasure_cart" => Value::empty_array(),
                    "last_refresh_time" => u64_to_amf3(now_ts),
                ),
            ))
        }
        "crossServerRobGrain.departSelfCart"
        | "crossServerRobGrain.departMultipleCart"
        | "crossServerRobGrain.departTreasureCart"
        | "crossServerRobGrain.escort" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "world_cs_robgrain");
                st.insert(
                    "escort_used".into(),
                    PlayerJson::from(st_u64(&st, "escort_used", 0) + 1),
                );
                save_mode_state(p, "world_cs_robgrain", st);
                p.grant_currency(CurrencyType::Copper, 150_000, now_ts);
                p.grant_currency(CurrencyType::Gold, 50, now_ts);
                Ok(())
            },
            |_, ()| vmap!("ret" => "ok", "arrive_time" => u64_to_amf3(now_ts + 300)),
        ),
        "crossServerRobGrain.robSelfCart"
        | "crossServerRobGrain.robMultipleCart"
        | "crossServerRobGrain.robTreasureCart"
        | "crossServerRobGrain.rob" => {
            let Some(btl) = run_tivo_battle(ctx, 0, 720_004, "ÁpTiêuLSV_HộVệ", 115, 650_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_cs_robgrain");
                    st.insert(
                        "rob_used".into(),
                        PlayerJson::from(st_u64(&st, "rob_used", 0) + 1),
                    );
                    save_mode_state(p, "world_cs_robgrain", st);
                    p.grant_currency(CurrencyType::Copper, 120_000, now_ts);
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
        "crossServerRobGrain.fetchReward" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_cs_robgrain");
                    claim_mode_id(&mut st, "rewards", rid)?;
                    save_mode_state(p, "world_cs_robgrain", st);
                    p.grant_currency(CurrencyType::Gold, 100, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        // ====================================================================
        // 7. crossClanBattle (Thiên Quân Tranh Bá)
        // ====================================================================
        "crossClanBattle.getMyInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "world_crossclan");
            let Some(mut j) = snap.rpc_rebased("crossClanBattle.getMyInfo", now_ts) else {
                return vmap!("ret" => "ok", "round" => 8, "status" => 0);
            };
            if let PlayerJson::Object(ref mut obj) = j {
                if let Some(wt) = st.get("worship_time").and_then(PlayerJson::as_u64) {
                    obj.insert("worship_time".into(), PlayerJson::from(wt));
                }
            }
            player_json_to_amf3(&j)
        }),
        "crossClanBattle.enter"
        | "crossClanBattle.leave"
        | "crossClanBattle.register"
        | "crossClanBattle.inspirate"
        | "crossClanBattle.buyStreak"
        | "crossClanBattle.updateFightInfo" => rpc_ok_str(),
        "crossClanBattle.getServerList" => {
            rpc_ok(snap_amf("crossClanBattle.getServerList", now_ts))
        }
        "crossClanBattle.getPromotionInfo" => ctx.read_profile(|_| {
            let Some(mut j) = snap.rpc_rebased("crossClanBattle.getPromotionInfo", now_ts) else {
                return vmap!("arrProGuild" => Value::empty_array(), "round" => 0, "status" => 0);
            };
            if let PlayerJson::Object(ref mut obj) = j {
                obj.entry("arrProGuild".into())
                    .or_insert_with(|| PlayerJson::Array(Vec::new()));
            }
            player_json_to_amf3(&j)
        }),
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
        // 8. countryWar (Công Thành Lược Địa / Quốc Chiến)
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
                            .get("task_id")
                            .or_else(|| cell.get("id"))
                            .and_then(PlayerJson::as_u64)
                            .map(|n| n.to_string())
                            .unwrap_or_default();
                        if !id_k.is_empty() && st_u64(&claimed, &id_k, 0) > 0 {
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
            rpc_ok(vmap!(
                "city_id" => cid,
                "country_id" => 1,
                "battling" => 0,
                "defenders" => Value::empty_array(),
                "attackers" => Value::empty_array(),
            ))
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
                |_, ()| vmap!("ret" => "ok", "city_id" => cid as i32),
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
                    st.insert(
                        "kills".into(),
                        PlayerJson::from(st_u64(&st, "kills", 0) + 1),
                    );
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
        "countryWar.receiveTaskReward" | "countryWar.receiveTaskRewardOneKey" => {
            let rid = arg_u64_loose(req, 0).unwrap_or(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_countrywar");
                    if m == "countryWar.receiveTaskRewardOneKey" {
                        let mut claimed = st_obj(&st, "tasks");
                        let mut any = false;
                        for id in 1..=18u32 {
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
