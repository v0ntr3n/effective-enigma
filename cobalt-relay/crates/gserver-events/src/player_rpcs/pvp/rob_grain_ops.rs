use super::*;
use crate::tivo_world_snapshot::TivoWorldSnapshot;
use gserver_gameplay::state_sync::u64_to_amf3;

fn clan_car_dto(car_id: u64, car_tid: u32, uid: u64, name: &str, fc: u64, end_time: u64) -> Value {
    vmap!(
        "car_id" => u64_to_amf3(car_id),
        "car_tid" => car_tid as i32,
        "uid" => u64_to_amf3(uid),
        "pid" => u64_to_amf3(uid),
        "name" => name,
        "uname" => name,
        "utid" => 1,
        "quality" => 6,
        "fight_force" => u64_to_amf3(fc),
        "end_time" => u64_to_amf3(end_time),
        "be_attack_num" => 0,
        "gold_num" => 100,
        "help_name" => "",
        "help_utid" => 0,
        "help_quality" => 0,
        "help_fight_force" => 0,
    )
}

fn clan_car_json(
    car_id: u64,
    car_tid: u32,
    uid: u64,
    name: &str,
    fc: u64,
    end_time: u64,
) -> PlayerJson {
    PlayerJson::Object(BTreeMap::from([
        ("car_id".into(), PlayerJson::from(car_id)),
        ("car_tid".into(), PlayerJson::from(car_tid)),
        ("uid".into(), PlayerJson::from(uid)),
        ("pid".into(), PlayerJson::from(uid)),
        ("name".into(), PlayerJson::from(name)),
        ("uname".into(), PlayerJson::from(name)),
        ("utid".into(), PlayerJson::from(1u32)),
        ("quality".into(), PlayerJson::from(6u32)),
        ("fight_force".into(), PlayerJson::from(fc)),
        ("end_time".into(), PlayerJson::from(end_time)),
        ("be_attack_num".into(), PlayerJson::from(0u32)),
        ("gold_num".into(), PlayerJson::from(100u32)),
        ("help_name".into(), PlayerJson::from("")),
        ("help_utid".into(), PlayerJson::from(0u32)),
        ("help_quality".into(), PlayerJson::from(0u32)),
        ("help_fight_force".into(), PlayerJson::from(0u32)),
    ]))
}

fn clan_default_cars(p: &gserver_player::PlayerProfile, now_ts: u64) -> Vec<Value> {
    let st = get_mode_state(p, "world_robgrain");
    let mut cars = vec![
        clan_car_dto(800_101, 2, 760_101, "LươngThảo_Giáp", 480_000, now_ts + 240),
        clan_car_dto(800_102, 3, 760_102, "LươngThảo_Ất", 560_000, now_ts + 270),
        clan_car_dto(800_103, 4, 760_103, "LươngThảo_Bính", 640_000, now_ts + 300),
    ];
    if let Some(my_cart) = st.get("cart") {
        cars.insert(0, player_json_to_amf3(my_cart));
    }
    cars
}

fn cs_hero_formation_dto(base_htid: i32) -> Value {
    let htids = [base_htid, 201, 406, 1306, 1302];
    Value::dense_array(
        htids
            .iter()
            .enumerate()
            .map(|(i, &htid)| {
                vmap!(
                    "hid" => 800_000 + i as i32,
                    "htid" => htid,
                    "level" => 115,
                    "evolve_level" => 10,
                    "dress_id" => 0,
                    "pos" => (i + 1) as i32,
                )
            })
            .collect(),
    )
}

fn cs_cart_tid(kind: i32, quality: i32) -> i32 {
    let q = quality.clamp(1, 5);
    match kind {
        2 => 5 + q,
        3 => 10 + q,
        4 => 16,
        _ => q,
    }
}

fn cs_cart_dto(
    cart_id: u64,
    kind: i32,
    quality: i32,
    uid: u64,
    uname: &str,
    fc: u64,
    now_ts: u64,
) -> Value {
    let tid = cs_cart_tid(kind, quality);
    let make_defender = |d_uid: u64, d_name: &str, d_fc: u64| {
        vmap!(
            "server_id" => 1,
            "server_name" => "S161.Võ Xương",
            "pid" => u64_to_amf3(d_uid),
            "uid" => u64_to_amf3(d_uid),
            "cross_guild_uid" => u64_to_amf3(d_uid),
            "uname" => d_name,
            "name" => d_name,
            "utid" => 1,
            "htid" => 10_001,
            "dress_id" => 1,
            "avatar" => 1,
            "level" => 115,
            "quality" => 6,
            "guild_name" => "QuầnHùng",
            "fight_force" => u64_to_amf3(d_fc),
            "hero_formation" => cs_hero_formation_dto(10_001),
        )
    };
    let leader = make_defender(uid, uname, fc);
    let defender = if kind == 4 {
        leader.clone()
    } else if kind == 2 || kind == 3 {
        let d2 = make_defender(uid + 1, "HộTiêu_Ất", fc);
        let d3 = make_defender(uid + 2, "HộTiêu_Bính", fc);
        Value::dense_array(vec![leader.clone(), d2, d3])
    } else {
        Value::dense_array(vec![leader.clone()])
    };
    let passenger = vmap!(
        "1" => Value::empty_array(),
        "2" => Value::empty_array(),
        "3" => Value::empty_array(),
        "4" => Value::empty_array(),
    );
    vmap!(
        "id" => u64_to_amf3(cart_id),
        "cart_id" => u64_to_amf3(cart_id),
        "cart_tid" => tid,
        "type" => kind,
        "quality" => quality.clamp(1, 5),
        "server_id" => 1,
        "server_name" => "S161.Võ Xương",
        "pid" => u64_to_amf3(uid),
        "uid" => u64_to_amf3(uid),
        "uname" => uname,
        "name" => uname,
        "utid" => 1,
        "htid" => 10_001,
        "level" => 115,
        "fight_force" => u64_to_amf3(fc),
        "guild_name" => "QuầnHùng",
        "start_time" => u64_to_amf3(now_ts),
        "end_time" => u64_to_amf3(now_ts + 300),
        "be_rob_num" => 0,
        "rob_num" => 0,
        "is_same_legion" => Value::Bool(false),
        "reward_refresh_id" => 1,
        "leader" => leader.clone(),
        "defender" => defender,
        "passenger" => passenger,
        "member" => Value::dense_array(vec![leader]),
    )
}

fn drop_triplets(rows: &[(i32, i32, i32)]) -> Value {
    Value::dense_array(
        rows.iter()
            .map(|&(t, id, num)| {
                Value::dense_array(vec![Value::Int(t), Value::Int(id), Value::Int(num)])
            })
            .collect(),
    )
}

fn cs_battle_record_blob(ctx: &mut RpcCtx<'_>, brid: u64) -> Value {
    if brid > 0 {
        if let Some(blob) = ctx.gameplay.copy.get_record_blob(brid) {
            return Value::ByteArray(blob);
        }
    }
    if let Some(btl) = run_tivo_battle(ctx, 0, 720_004, "ÁpTiêuLSV_HộVệ", 115, 650_000) {
        return btl.fight_amf;
    }
    Value::ByteArray(Vec::new())
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let snap = TivoWorldSnapshot::global();
    match m {
        // ====================================================================
        // 1. clanRobGrain (Cướp Lương Quân Đoàn)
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
                    PlayerJson::from(st_u64(&st, "car_tid", 1).clamp(1, 4)),
                );
                if let Some(my_cart) = st.get("cart").cloned() {
                    obj.insert("myCart".into(), my_cart);
                }
            }
            player_json_to_amf3(&j)
        }),
        "clanRobGrain.getMapData" => ctx.read_profile(|p| {
            let cars = clan_default_cars(p, now_ts);
            vmap!(
                "guild_grain" => 5_000,
                "cars" => Value::dense_array(cars),
            )
        }),
        "clanRobGrain.refreshMap" => {
            // Lua expects top-level array of carts directly.
            ctx.read_profile(|p| Value::dense_array(clan_default_cars(p, now_ts)))
        }
        "clanRobGrain.getCarInfo" => {
            let car_id = arg_u64_loose(req, 0).unwrap_or(800_101);
            ctx.read_profile(|p| {
                let st = get_mode_state(p, "world_robgrain");
                if let Some(cart) = st.get("cart") {
                    if cart.get("car_id").and_then(PlayerJson::as_u64) == Some(car_id) {
                        return player_json_to_amf3(cart);
                    }
                }
                clan_car_dto(car_id, 3, 760_101, "LươngThảo_HộVệ", 560_000, now_ts + 260)
            })
        }
        "clanRobGrain.canOfferListSearch" => rpc_ok(Value::dense_array(vec![
            clan_car_dto(800_201, 3, 760_201, "ChiếnHữu_Giáp", 520_000, now_ts + 280),
            clan_car_dto(800_202, 4, 760_202, "ChiếnHữu_Ất", 610_000, now_ts + 290),
        ])),
        "clanRobGrain.offer" => {
            let car_id = arg_u64_loose(req, 0).unwrap_or(800_201);
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_robgrain");
                    st.insert("offer_car_id".into(), PlayerJson::from(car_id));
                    save_mode_state(p, "world_robgrain", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }
        "clanRobGrain.getRankListInfo" => {
            ctx.read_profile(|p| snap_with_self("clanRobGrain.getRankListInfo(1)", p, now_ts))
        }
        "clanRobGrain.getCanOfferListInfo" | "clanRobGrain.getOfferList" => {
            rpc_ok(snap_amf("clanRobGrain.getCanOfferListInfo", now_ts))
        }
        "clanRobGrain.callCar" => ctx.mutate_sync_user(
            |p| {
                p.consume_currency(CurrencyType::Gold, 50, now_ts)?;
                let mut st = get_mode_state(p, "world_robgrain");
                st.insert("car_tid".into(), PlayerJson::from(4u32));
                save_mode_state(p, "world_robgrain", st);
                Ok(())
            },
            |_, ()| vmap!("ret" => "ok", "car_tid" => 4),
        ),
        "clanRobGrain.refreshCar" | "clanRobGrain.refresh" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "world_robgrain");
                let next_tid = (st_u64(&st, "car_tid", 1) + 1).min(4);
                st.insert("car_tid".into(), PlayerJson::from(next_tid));
                save_mode_state(p, "world_robgrain", st);
                Ok(next_tid)
            },
            |_, tid| vmap!("ret" => "ok", "car_tid" => tid as i32),
        ),
        "clanRobGrain.depart" | "clanRobGrain.escort" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "world_robgrain");
                let trans_num = st_u64(&st, "trans_num", 0) + 1;
                let car_tid = st_u64(&st, "car_tid", 1).clamp(1, 4) as u32;
                let car_id = 810_000 + p.uid % 10_000 + trans_num;
                let arrive = now_ts + 300;
                let cart =
                    clan_car_json(car_id, car_tid, p.uid, &p.uname, p.fc.max(250_000), arrive);
                st.insert("trans_num".into(), PlayerJson::from(trans_num));
                st.insert("cart".into(), cart.clone());
                save_mode_state(p, "world_robgrain", st);
                p.grant_currency(CurrencyType::Grain, 200, now_ts);
                p.grant_currency(CurrencyType::Copper, 120_000, now_ts);
                p.grant_currency(CurrencyType::Gold, 40, now_ts);
                Ok((arrive, cart))
            },
            |_, (arrive, cart)| {
                vmap!(
                    "ret" => "ok",
                    "arrive_time" => u64_to_amf3(arrive),
                    "myCart" => player_json_to_amf3(&cart),
                )
            },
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
                    p.grant_currency(CurrencyType::Grain, 150, now_ts);
                    p.grant_currency(CurrencyType::Copper, 100_000, now_ts);
                    Ok(())
                },
                |_, ()| {
                    vmap!(
                        "ret" => "ok",
                        "result" => Value::Bool(btl.is_win),
                        "battleRecord" => btl.fight_amf.clone(),
                        "fightStr" => btl.fight_amf.clone(),
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "loss_rate" => 2_000,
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
                    p.grant_currency(CurrencyType::Grain, 200, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        // ====================================================================
        // 2. crossServerRobGrain (Áp Tiêu Liên Server)
        // ====================================================================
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
                let q = st_u64(&st, "quality", 1).clamp(1, 5);
                obj.insert("quality".into(), PlayerJson::from(q));
                obj.insert("cart_tid".into(), PlayerJson::from(q));
                obj.insert("cross_guild_position".into(), PlayerJson::Bool(true));
                obj.insert("last_rob_time".into(), PlayerJson::from(0u32));
                obj.insert(
                    "new_cart_quality".into(),
                    PlayerJson::Array(vec![
                        PlayerJson::from(q),
                        PlayerJson::from(q),
                        PlayerJson::from(q),
                    ]),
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
        "crossServerRobGrain.refreshCartQuality" | "crossServerRobGrain.refresh" => ctx
            .mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_cs_robgrain");
                    st.insert("quality".into(), PlayerJson::from(5u32));
                    save_mode_state(p, "world_cs_robgrain", st);
                    Ok(())
                },
                |_, ()| vmap!("ret" => "ok", "quality" => 5, "data" => vmap!("quality" => 5)),
            ),
        "crossServerRobGrain.refreshMapInfo" | "crossServerRobGrain.getCartListByCGID" => {
            let mode = arg_i64(req, 0).unwrap_or(1);
            let last_ref = if mode == 2 { now_ts } else { 0 };
            rpc_ok(vmap!(
                "ret" => "ok",
                "data" => vmap!(
                    "self_cart" => Value::dense_array(vec![
                        cs_cart_dto(900_101, 1, 4, 770_101, "TiêuXaĐơn_Giáp", 550_000, now_ts),
                        cs_cart_dto(900_102, 1, 5, 770_102, "TiêuXaĐơn_Ất", 620_000, now_ts),
                    ]),
                    "group_cart" => Value::dense_array(vec![
                        cs_cart_dto(900_201, 2, 4, 770_201, "TiêuXaĐội_Giáp", 680_000, now_ts),
                        cs_cart_dto(900_202, 2, 5, 770_202, "TiêuXaĐội_Ất", 740_000, now_ts),
                    ]),
                    "fast_cart" => Value::dense_array(vec![
                        cs_cart_dto(900_301, 3, 5, 770_301, "TiêuXaNhanh_Giáp", 600_000, now_ts),
                    ]),
                    "treasure_cart" => Value::dense_array(vec![
                        cs_cart_dto(900_401, 4, 5, 770_401, "BảoXaLSV_Giáp", 780_000, now_ts),
                    ]),
                    "last_refresh_time" => u64_to_amf3(last_ref),
                ),
            ))
        }
        "crossServerRobGrain.getCartInfo" => {
            let cid = arg_u64_loose(req, 0).unwrap_or(900_101);
            let kind = arg_i64(req, 1).unwrap_or_else(|| {
                if (900_200..900_300).contains(&cid) {
                    2
                } else if (900_300..900_400).contains(&cid) {
                    3
                } else if cid >= 900_400 {
                    4
                } else {
                    1
                }
            }) as i32;
            rpc_ok(cs_cart_dto(
                cid,
                kind,
                5,
                770_101,
                "TiêuXaLSV_HộVệ",
                620_000,
                now_ts,
            ))
        }
        "crossServerRobGrain.checkDepart" => {
            let kind = arg_i64(req, 0).unwrap_or(2).clamp(1, 4) as i32;
            let cart_id = 910_000 + (ctx.uid % 10_000) + kind as u64;
            rpc_ok(vmap!(
                "ret" => "ok",
                "data" => vmap!(
                    "can_depart" => 1,
                    "id" => u64_to_amf3(cart_id),
                    "cart_tid" => cs_cart_tid(kind, 5),
                ),
            ))
        }
        "crossServerRobGrain.robMultipleCartCheck" => ctx.read_profile(|p| {
            vmap!(
                "ret" => "ok",
                "data" => vmap!(
                    "can_rob" => 1,
                    "fight_force" => u64_to_amf3(p.fc.max(250_000)),
                    "cross_guild_uid" => u64_to_amf3(p.uid),
                    "hero_formation" => cs_hero_formation_dto(10_001),
                ),
            )
        }),
        "crossServerRobGrain.robRevengeCheck" => rpc_ok(vmap!(
            "ret" => "ok",
            "data" => vmap!(
                "can_rob" => 1,
                "self_cart" => 1,
                "group_cart" => 1,
                "fast_cart" => 1,
            ),
        )),
        "crossServerRobGrain.getInviteList" | "crossServerRobGrain.getTreasureCartInviteList" => {
            let invitees: Vec<Value> = [
                (771_001u64, "Triệu Vân Hộ Vệ", 680_000u64, 201),
                (771_002, "Quan Vũ Hộ Vệ", 720_000, 406),
                (771_003, "Lữ Bố Hộ Vệ", 810_000, 1306),
                (771_004, "Tôn Sách Hộ Vệ", 760_000, 1302),
            ]
            .into_iter()
            .map(|(id, name, fc, htid)| {
                vmap!(
                    "cross_guild_uid" => u64_to_amf3(id),
                    "uid" => u64_to_amf3(id),
                    "name" => name,
                    "uname" => name,
                    "server_id" => 1,
                    "level" => 115,
                    "guild_name" => "QuầnHùng",
                    "fight_force" => u64_to_amf3(fc),
                    "utid" => 1,
                    "htid" => htid,
                    "quality" => 6,
                    "dress_id" => 1,
                    "avatar" => 1,
                    "status" => 0,
                )
            })
            .collect();
            rpc_ok(vmap!("ret" => "ok", "data" => Value::dense_array(invitees)))
        }
        "crossServerRobGrain.robInvite" => rpc_ok(vmap!(
            "ret" => "ok",
            "data" => vmap!(
                "hero_formation" => cs_hero_formation_dto(201),
            ),
        )),
        "crossServerRobGrain.groupCartInvite"
        | "crossServerRobGrain.fastCartInvite"
        | "crossServerRobGrain.treasureCartInvite" => rpc_ok(vmap!(
            "ret" => "ok",
            "data" => vmap!(
                "hero_formation" => cs_hero_formation_dto(201),
            ),
        )),
        "crossServerRobGrain.groupCartUnInvite"
        | "crossServerRobGrain.fastCartUnInvite"
        | "crossServerRobGrain.robUnInvite"
        | "crossServerRobGrain.clearCartInfo"
        | "crossServerRobGrain.treasureCartUnInvite"
        | "crossServerRobGrain.clearTreasureCartInfo" => rpc_ok_str(),
        "crossServerRobGrain.callTreasureCart" => ctx.read_profile(|p| {
            vmap!(
                "ret" => "ok",
                "data" => cs_cart_dto(900_499, 4, 5, p.uid, &p.uname, p.fc.max(250_000), now_ts),
            )
        }),
        "crossServerRobGrain.checkTreasureCart" => rpc_ok(vmap!("ret" => "no treasure cart")),
        "crossServerRobGrain.refreshTreasureCartReward" => rpc_ok(vmap!(
            "ret" => "ok",
            "data" => vmap!(
                "reward_refresh_id" => 2,
                "reward" => drop_triplets(&[(1, 0, 200_000), (38, 0, 300)]),
            ),
        )),
        "crossServerRobGrain.getBattleFormation" => rpc_ok(formation_for_args(ctx, req)),
        "crossServerRobGrain.getMultipleBattleDataByRecordId"
        | "crossServerRobGrain.getselfBattleDataByRecordId" => {
            let brid = arg_u64_loose(req, 0).unwrap_or(0);
            let blob = cs_battle_record_blob(ctx, brid);
            rpc_ok(vmap!("ret" => "ok", "data" => vmap!("battle_record" => blob)))
        }
        "crossServerRobGrain.departSelfCart"
        | "crossServerRobGrain.departMultipleCart"
        | "crossServerRobGrain.departTreasureCart"
        | "crossServerRobGrain.escort" => {
            let kind = match m {
                "crossServerRobGrain.departMultipleCart" => 2,
                "crossServerRobGrain.departTreasureCart" => 4,
                _ => 1,
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "world_cs_robgrain");
                    let esc_used = st_u64(&st, "escort_used", 0) + 1;
                    let quality = st_u64(&st, "quality", 5).clamp(1, 5) as i32;
                    let cart_id = 910_000 + p.uid % 10_000 + esc_used;
                    st.insert("escort_used".into(), PlayerJson::from(esc_used));
                    st.insert("last_cart_id".into(), PlayerJson::from(cart_id));
                    save_mode_state(p, "world_cs_robgrain", st);
                    p.grant_currency(CurrencyType::Grain, 250, now_ts);
                    p.grant_currency(CurrencyType::Copper, 150_000, now_ts);
                    p.grant_currency(CurrencyType::Gold, 50, now_ts);
                    Ok((cart_id, quality))
                },
                |p, (cart_id, quality)| {
                    let cart = cs_cart_dto(
                        cart_id,
                        kind,
                        quality,
                        p.uid,
                        &p.uname,
                        p.fc.max(250_000),
                        now_ts,
                    );
                    vmap!(
                        "ret" => "ok",
                        "arrive_time" => u64_to_amf3(now_ts + 300),
                        "data" => cart,
                    )
                },
            )
        }
        "crossServerRobGrain.robMultipleCart" => {
            let Some(btl) = run_tivo_battle(ctx, 0, 720_004, "ÁpTiêuLSV_ĐộiHộVệ", 115, 650_000)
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
                    p.grant_currency(CurrencyType::Grain, 300, now_ts);
                    p.grant_currency(CurrencyType::Copper, 150_000, now_ts);
                    Ok(())
                },
                |p, ()| {
                    let winner = if btl.is_win { 1 } else { 2 };
                    let atk_member = vmap!(
                        "pid" => u64_to_amf3(p.uid),
                        "uid" => u64_to_amf3(p.uid),
                        "uname" => p.uname.as_str(),
                        "utid" => 1,
                        "dress_id" => 1,
                        "fight_force" => u64_to_amf3(p.fc.max(250_000)),
                    );
                    let def_member = vmap!(
                        "pid" => 770_201,
                        "uid" => 770_201,
                        "uname" => "ÁpTiêuLSV_ĐộiHộVệ",
                        "utid" => 1,
                        "dress_id" => 1,
                        "fight_force" => 650_000,
                    );
                    let win_uid = if btl.is_win {
                        u64_to_amf3(p.uid)
                    } else {
                        Value::Int(770_201)
                    };
                    let atk_ret = Value::dense_array(vec![Value::dense_array(vec![
                        u64_to_amf3(p.uid),
                        Value::Int(770_201),
                        u64_to_amf3(btl.brid),
                        Value::Int(1),
                        Value::Int(1),
                        win_uid,
                    ])]);
                    vmap!(
                        "ret" => "ok",
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "fightStr" => btl.fight_amf.clone(),
                        "data" => vmap!(
                            "winnerTeam" => winner,
                            "result" => Value::Bool(btl.is_win),
                            "battle_record" => btl.fight_amf.clone(),
                            "brid" => u64_to_amf3(btl.brid),
                            "atkRet" => atk_ret,
                            "attack_team" => vmap!(
                                "tid" => 1,
                                "name" => p.uname.as_str(),
                                "va_member" => vmap!("1" => atk_member.clone()),
                                "members" => Value::dense_array(vec![atk_member]),
                            ),
                            "defend_team" => vmap!(
                                "tid" => 2,
                                "name" => "HộTiêuĐội",
                                "va_member" => vmap!("1" => def_member.clone()),
                                "members" => Value::dense_array(vec![def_member]),
                            ),
                            "reward" => drop_triplets(&[(1, 0, 150_000), (38, 0, 300)]),
                        ),
                    )
                },
            )
        }
        "crossServerRobGrain.robSelfCart"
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
                    p.grant_currency(CurrencyType::Grain, 200, now_ts);
                    p.grant_currency(CurrencyType::Copper, 120_000, now_ts);
                    Ok(())
                },
                |_, ()| {
                    vmap!(
                        "ret" => "ok",
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "fightStr" => btl.fight_amf.clone(),
                        "data" => vmap!(
                            "result" => Value::Bool(btl.is_win),
                            "battle_record" => btl.fight_amf.clone(),
                            "brid" => u64_to_amf3(btl.brid),
                            "drop_reward" => drop_triplets(&[(1, 0, 120_000), (38, 0, 200)]),
                        ),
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
                    p.grant_currency(CurrencyType::Grain, 250, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        _ => None,
    }
}
