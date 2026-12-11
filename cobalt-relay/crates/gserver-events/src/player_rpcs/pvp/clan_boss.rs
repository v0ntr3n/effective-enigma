use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let is_tm = ctx.is_tm;
    let now_ts = ctx.now_ts;
    let _ = (uid, is_tm, now_ts);
    let boss_sub = m
        .strip_prefix("clanBattleBoss.")
        .or_else(|| m.strip_prefix("CGCBBoss."))
        .or_else(|| m.strip_prefix("cGCBBoss."));

    if let Some(sub) = boss_sub {
        let p_state_key = if is_tm {
            "clan_battle_boss_pstate_tm"
        } else {
            "clan_battle_boss_pstate_main"
        };
        let eff_guild_id = {
            let Some(caller_ref) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            if is_tm {
                caller_ref.cross_guild_id.max(caller_ref.guild_id).max(1)
            } else {
                caller_ref.guild_id.max(caller_ref.cross_guild_id).max(1)
            }
        };
        let guild_key = eff_guild_id.to_string();

        return match sub {
            "getInfo" | "getBaseInfo" => {
                let mut kv_root = load_clan_boss_kv(ctx.store, is_tm);
                let (g_entry, inserted) = ensure_guild_boss_entry(&mut kv_root, &guild_key);
                if inserted {
                    save_clan_boss_kv(ctx.store, is_tm, &kv_root, now_ts);
                }

                let active_boss_id = g_entry
                    .get("active_boss_id")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(u64::from(CLAN_BOSS_IDS[0]))
                    as u32;
                let boss_idx = CLAN_BOSS_IDS
                    .iter()
                    .position(|&b| b == active_boss_id)
                    .unwrap_or(0);
                let max_hp = CLAN_BOSS_MAX_HPS[boss_idx];
                let hp_obj = g_entry.get("boss_hp").and_then(PlayerJson::as_object);
                let cur_hp = hp_obj
                    .and_then(|m| m.get(&active_boss_id.to_string()))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(max_hp);
                let total_damage = g_entry
                    .get("total_damage")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                let guild_integral = g_entry
                    .get("integral")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                let my_damage = g_entry
                    .get("member_damage")
                    .and_then(|m| m.get(&uid.to_string()))
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);

                let caller_snap = ctx.store.get_player(uid).expect("checked");
                let pst = p13_state_ref(caller_snap, p_state_key);
                let used = pst
                    .and_then(|m| m.get("used"))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0) as i32;
                let vip_buy = pst
                    .and_then(|m| m.get("vip_buy"))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0) as i32;
                let free = 5i32;
                let all = (free + vip_buy - used).max(0);
                let my_integral = pst
                    .and_then(|m| m.get("integral"))
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(my_damage / 10);

                let bosses_entries: Vec<(String, Value)> = CLAN_BOSS_IDS
                    .iter()
                    .enumerate()
                    .map(|(idx, &bid)| {
                        let mhp = CLAN_BOSS_MAX_HPS[idx];
                        let chp = hp_obj
                            .and_then(|m| m.get(&bid.to_string()))
                            .and_then(PlayerJson::as_i64)
                            .unwrap_or(mhp);
                        (
                            bid.to_string(),
                            vmap!(
                                "boss_id" => bid as i32,
                                "cur_hp" => chp as u64,
                                "max_hp" => mhp as u64,
                                "is_dead" => chp <= 0,
                            ),
                        )
                    })
                    .collect();

                rpc_ok(vmap!(
                    "ret" => "ok",
                    "guild_id" => eff_guild_id,
                    "boss_id" => active_boss_id as i32,
                    "boss_index" => (boss_idx + 1) as i32,
                    "cur_hp" => cur_hp.max(0) as u64,
                    "max_hp" => max_hp as u64,
                    "total_damage" => total_damage,
                    "my_damage" => my_damage,
                    "integral" => my_integral,
                    "self_rank" => 1,
                    "self_rank_in_guild" => 1,
                    "lastRefreshRobListTime" => now_ts,
                    "lastRefreshRevengeListTime" => now_ts,
                    "buff" => Value::empty_array(),
                    "boss_num" => vmap!("all" => all, "free" => free, "vip_buy" => vip_buy, "gift" => 0, "used" => used),
                    "plunder_num" => vmap!("all" => 5, "free" => 5, "vip_buy" => 0, "gift" => 0, "used" => 0),
                    "revenge_num" => vmap!("all" => 5, "free" => 5, "vip_buy" => 0, "gift" => 0, "used" => 0),
                    "cross_guild" => vmap!("guild_id" => eff_guild_id, "integral" => guild_integral, "buff" => Value::empty_array()),
                    "match_cross_guild" => vmap!("guild_id" => eff_guild_id + 1, "integral" => 0, "buff" => Value::empty_array()),
                    "buy_num" => caller_snap.event_state.get("clean_battle_boss").and_then(PlayerJson::as_object).and_then(|m| m.get("buy_num")).map_or_else(Value::empty_array, player_json_to_amf3),
                    "buy_gift_info" => caller_snap.event_state.get("clean_battle_boss").and_then(PlayerJson::as_object).and_then(|m| m.get("buy_gift_info")).map_or_else(Value::empty_array, player_json_to_amf3),
                    "bosses" => Value::map(bosses_entries),
                ))
            }
            "attack" | "attackBoss" | "attackNpc" | "quickAttack" => {
                let Some((atk, pst)) = p13_prepare_attacker(ctx, p_state_key) else {
                    return rpc_err("player_missing");
                };
                let PreparedAttacker { team1, u1, .. } = atk;
                let used = pst.get("used").and_then(PlayerJson::as_i64).unwrap_or(0);
                let vip_buy = pst.get("vip_buy").and_then(PlayerJson::as_i64).unwrap_or(0);
                if 5 + vip_buy - used <= 0 {
                    return rpc_err("no_boss_challenge_times");
                }

                let mut kv_root = load_clan_boss_kv(ctx.store, is_tm);
                let (mut g_entry, _) = ensure_guild_boss_entry(&mut kv_root, &guild_key);
                let mut hp_map = g_entry
                    .get("boss_hp")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();

                let first_alive_idx = CLAN_BOSS_IDS
                    .iter()
                    .enumerate()
                    .find(|&(idx, &bid)| {
                        hp_map
                            .get(&bid.to_string())
                            .and_then(PlayerJson::as_i64)
                            .unwrap_or(CLAN_BOSS_MAX_HPS[idx])
                            > 0
                    })
                    .map(|(idx, _)| idx);
                let Some(boss_idx) = first_alive_idx else {
                    return rpc_err("all_clan_bosses_defeated");
                };
                let active_boss_id = CLAN_BOSS_IDS[boss_idx];

                if let Some(raw_bid) = arg_i64(req, 0).filter(|&v| v > 0) {
                    let req_bid = if (1..=5).contains(&raw_bid) {
                        CLAN_BOSS_IDS[(raw_bid - 1) as usize]
                    } else {
                        raw_bid as u32
                    };
                    if CLAN_BOSS_IDS.contains(&req_bid) && req_bid != active_boss_id {
                        return rpc_err("clan_boss_locked_or_defeated");
                    }
                }

                let max_hp = CLAN_BOSS_MAX_HPS[boss_idx];
                let cur_hp_before = hp_map
                    .get(&active_boss_id.to_string())
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(max_hp)
                    .clamp(1, max_hp);

                let boss_hid = 96_600_101 + boss_idx as u64;
                let boss_lv = (20 + boss_idx as u32 * 15).max(1);
                let mut boss_unit = gserver_gameplay::battle_copy::CombatUnit::monster(
                    boss_hid,
                    active_boss_id,
                    1,
                    boss_lv,
                );
                boss_unit.max_hp = max_hp;
                boss_unit.cur_hp = cur_hp_before;

                let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                    0,
                    &format!("BossQuânĐoàn_{active_boss_id}"),
                    boss_lv,
                    0,
                    max_hp as u64,
                    0,
                );
                let brid = ctx.gameplay.copy.alloc_brid();
                let team2 = vec![boss_unit];
                let sim = gserver_gameplay::battle_copy::simulate_battle_with_extra(
                    brid,
                    false,
                    &team1,
                    &team2,
                    u1,
                    u2,
                    &[],
                    BTreeMap::new(),
                );
                ctx.gameplay.copy.record_battle(sim.clone());

                let raw_dmg: i64 = sim
                    .steps
                    .iter()
                    .filter(|s| s.defender_hid == boss_hid)
                    .map(|s| s.damage)
                    .sum();
                let damage_dealt = raw_dmg.clamp(1, cur_hp_before) as u64;
                let cur_hp_after = (cur_hp_before - damage_dealt as i64).max(0);
                let is_kill = cur_hp_after == 0;
                let next_active_boss = if is_kill && boss_idx + 1 < CLAN_BOSS_IDS.len() {
                    CLAN_BOSS_IDS[boss_idx + 1]
                } else {
                    active_boss_id
                };

                hp_map.insert(active_boss_id.to_string(), PlayerJson::from(cur_hp_after));
                let prev_total = g_entry
                    .get("total_damage")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                let new_total = prev_total.saturating_add(damage_dealt);
                let add_integral = (damage_dealt / 10).max(10) + if is_kill { 500 } else { 0 };
                let prev_g_int = g_entry
                    .get("integral")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);

                let mut member_dmg = g_entry
                    .get("member_damage")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                let my_new_dmg = member_dmg
                    .get(&uid.to_string())
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0)
                    .saturating_add(damage_dealt);
                member_dmg.insert(uid.to_string(), PlayerJson::from(my_new_dmg));

                g_entry.insert("active_boss_id".into(), PlayerJson::from(next_active_boss));
                g_entry.insert("boss_hp".into(), PlayerJson::Object(hp_map));
                g_entry.insert("total_damage".into(), PlayerJson::from(new_total));
                g_entry.insert(
                    "integral".into(),
                    PlayerJson::from(prev_g_int + add_integral),
                );
                g_entry.insert("member_damage".into(), PlayerJson::Object(member_dmg));
                kv_root.insert(guild_key, PlayerJson::Object(g_entry));
                save_clan_boss_kv(ctx.store, is_tm, &kv_root, now_ts);

                let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                    let mut st = p13_load_state(p, p_state_key);
                    st.insert("used".into(), PlayerJson::from(used + 1));
                    let prev_int = st.get("integral").and_then(PlayerJson::as_u64).unwrap_or(0);
                    st.insert("integral".into(), PlayerJson::from(prev_int + add_integral));
                    st.insert("last_damage".into(), PlayerJson::from(damage_dealt));
                    p.va_config
                        .insert(p_state_key.into(), PlayerJson::Object(st));
                    p.grant_currency(
                        CurrencyType::ClanContri,
                        100 + if is_kill { 300 } else { 0 },
                        now_ts,
                    );
                    p.grant_currency(CurrencyType::Copper, 10_000, now_ts);
                    Ok(())
                });

                let (fight_ret, battle_zlib) = sim.to_both_report_bytes();
                let atk_amf = dto_to_amf3(&sim.server_attack_dto, false);
                let user_info = atk_amf
                    .get_field("userInfo")
                    .cloned()
                    .unwrap_or_else(Value::empty_array);
                let battle_info = atk_amf
                    .get_field("battleInfo")
                    .cloned()
                    .unwrap_or_else(Value::empty_array);

                ctx.finish_sync(None, &[], true, Vec::new(), Vec::new(), false, |_| {
                    vmap!(
                        "ret" => "ok",
                        "boss_id" => active_boss_id as i32,
                        "next_boss_id" => next_active_boss as i32,
                        "cur_hp" => cur_hp_after as u64,
                        "max_hp" => max_hp as u64,
                        "damage" => damage_dealt,
                        "total_damage" => new_total,
                        "my_damage" => my_new_dmg,
                        "is_kill" => is_kill,
                        "is_win" => is_kill || sim.is_win,
                        "result" => i32::from(is_kill || sim.is_win),
                        "addIntegral" => add_integral,
                        "brid" => brid,
                        "userInfo" => user_info,
                        "battleInfo" => battle_info,
                        "fightReport" => Value::ByteArray(battle_zlib.clone()),
                        "battleRecord" => Value::ByteArray(battle_zlib),
                        "fightRet" => Value::ByteArray(fight_ret),
                    )
                })
            }
            "pass" => ctx.read_profile(|p| {
                let st = p13_load_state(p, p_state_key);
                let dmg = st
                    .get("last_damage")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0);
                let score = st.get("integral").and_then(PlayerJson::as_u64).unwrap_or(0);
                vmap!("ret" => "ok", "damage" => dmg, "score" => score)
            }),
            "buyNum" => {
                let cnt = arg_i64(req, 1)
                    .or_else(|| arg_i64(req, 0))
                    .unwrap_or(1)
                    .clamp(1, 20) as u64;
                ctx.mutate_sync_user(
                    |p| {
                        p.consume_currency(CurrencyType::Gold, 30 * cnt, now_ts)?;
                        let mut st = p13_load_state(p, p_state_key);
                        let vb = st.get("vip_buy").and_then(PlayerJson::as_u64).unwrap_or(0);
                        st.insert("vip_buy".into(), PlayerJson::from(vb + cnt));
                        p.va_config
                            .insert(p_state_key.into(), PlayerJson::Object(st));
                        Ok(())
                    },
                    |_, ()| Value::String("ok".into()),
                )
            }
            "useVoucher" | "useBuyGift" => rpc_ok_str(),
            "getRankList" | "getUserRankList" | "getGuildRankList" => {
                let kv_root = load_clan_boss_kv(ctx.store, is_tm);
                let member_dmg = kv_root
                    .get(&guild_key)
                    .and_then(|g| g.get("member_damage"))
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                let mut rows: Vec<(u64, Value)> = member_dmg
                    .iter()
                    .filter_map(|(u_str, d_val)| {
                        let m_uid = u_str.parse::<u64>().ok()?;
                        let dmg = d_val.as_u64().unwrap_or(0);
                        let p = ctx.store.get_player(m_uid)?;
                        Some((
                            dmg,
                            vmap!(
                                "uid" => m_uid,
                                "uname" => p.uname.clone(),
                                "utid" => p.utid as i32,
                                "level" => p.level as i32,
                                "fight_force" => p.fc,
                                "damage" => dmg,
                                "integral" => dmg / 10,
                            ),
                        ))
                    })
                    .collect();
                rows.sort_by_key(|a| std::cmp::Reverse(a.0));
                let list: Vec<Value> = rows
                    .into_iter()
                    .enumerate()
                    .map(|(idx, (_, mut v))| {
                        if let Value::Array { ref mut assoc, .. } = v {
                            assoc.push(("rank".into(), Value::Int((idx + 1) as i32)));
                        }
                        v
                    })
                    .collect();
                rpc_ok(Value::dense_array(list))
            }
            "getPvpList" => {
                rpc_ok(vmap!("lastRefreshTime" => now_ts, "data" => Value::empty_array()))
            }
            "getPvpRecords" => rpc_ok(Value::empty_array()),
            "attackUser" => {
                let target_pid_or_uid = arg_i64(req, 2).unwrap_or(960_001).max(1) as u64;
                let Some((atk, _)) = p13_prepare_attacker(ctx, p_state_key) else {
                    return rpc_err("player_missing");
                };
                let PreparedAttacker {
                    level: atk_lv,
                    team1,
                    u1,
                    ..
                } = atk;
                let opp = build_pvp_combat_opponent(
                    ctx,
                    target_pid_or_uid,
                    96_800_000,
                    PvpGuardFallback {
                        dto_uid: target_pid_or_uid,
                        stronghold_id: 100_101,
                        hid_base: 96_800_000,
                        uname: "ĐốiThủQuânĐoàn",
                        utid: None,
                        level: atk_lv.max(1),
                        fight_force: 5_000,
                        dress_id: 0,
                    },
                );
                let brid = ctx.gameplay.copy.alloc_brid();
                let sim = gserver_gameplay::battle_copy::simulate_battle_with_extra(
                    brid,
                    true,
                    &team1,
                    &opp.team,
                    u1,
                    opp.user_dto,
                    &[],
                    BTreeMap::new(),
                );
                ctx.gameplay.copy.record_battle(sim.clone());
                let is_win = sim.is_win;
                let add_int = if is_win { 50u64 } else { 10u64 };
                let (fight_ret, battle_zlib) = sim.to_both_report_bytes();
                let new_integral = match ctx.store.mutate_player(uid, now_ts, |p| {
                    let mut pst = p13_load_state(p, p_state_key);
                    let used = pst
                        .get("plunder_used")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    if used >= 5 {
                        return Err(PlayerError::InvalidParameter("no_plunder_times".into()));
                    }
                    pst.insert("plunder_used".into(), PlayerJson::from(used + 1));
                    let prev_int = pst
                        .get("integral")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    let next_int = prev_int.saturating_add(add_int);
                    pst.insert("integral".into(), PlayerJson::from(next_int));
                    p.va_config
                        .insert(p_state_key.into(), PlayerJson::Object(pst));
                    Ok(next_int)
                }) {
                    Ok(v) => v,
                    Err(e) => return rpc_err(map_player_err(e)),
                };
                rpc_ok(vmap!(
                    "ret" => "ok",
                    "is_win" => is_win,
                    "result" => i32::from(is_win),
                    "addIntegral" => add_int as i32,
                    "integral" => new_integral,
                    "integral_2" => 100,
                    "subIntegral" => if is_win { 25 } else { 0 },
                    "brid" => brid,
                    "battle" => Value::ByteArray(battle_zlib.clone()),
                    "battleRecord" => Value::ByteArray(battle_zlib),
                    "fightRet" => Value::ByteArray(fight_ret),
                ))
            }
            _ => None,
        };
    }

    None
}
