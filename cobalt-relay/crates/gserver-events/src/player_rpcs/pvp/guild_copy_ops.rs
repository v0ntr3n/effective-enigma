use super::*;
use gserver_gameplay::state_sync::u64_to_amf3;

const STRONGH_PER_CHAPTER: u32 = 6;
const DEFAULT_MAX_HP: u64 = 100_000;

fn chapter_strongh_ids(copy_id: u32) -> impl Iterator<Item = u32> {
    let base = copy_id.saturating_sub(1) * STRONGH_PER_CHAPTER;
    (1..=STRONGH_PER_CHAPTER).map(move |i| base + i)
}

fn ensure_chapter_hps(
    st: &mut BTreeMap<String, PlayerJson>,
    copy_id: u32,
) -> BTreeMap<String, PlayerJson> {
    let mut chapters = st_obj(st, "chapters");
    let ck = copy_id.to_string();
    let existing = chapters
        .get(&ck)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default();
    if !existing.is_empty() {
        return existing;
    }
    let mut stronghs = BTreeMap::new();
    for sid in chapter_strongh_ids(copy_id) {
        stronghs.insert(
            sid.to_string(),
            PlayerJson::Object(BTreeMap::from([
                ("strongh_id".into(), PlayerJson::from(sid)),
                ("cur_hp".into(), PlayerJson::from(DEFAULT_MAX_HP)),
                ("max_hp".into(), PlayerJson::from(DEFAULT_MAX_HP)),
                ("max_damage".into(), PlayerJson::from(0u64)),
                ("damage_name".into(), PlayerJson::from("")),
                ("force".into(), PlayerJson::from(1u32)),
            ])),
        );
    }
    chapters.insert(ck, PlayerJson::Object(stronghs.clone()));
    st.insert("chapters".into(), PlayerJson::Object(chapters));
    stronghs
}

fn build_chapter_strongh_array(copy_id: u32, stronghs: &BTreeMap<String, PlayerJson>) -> Value {
    let mut rows = Vec::new();
    for sid in chapter_strongh_ids(copy_id) {
        let sk = sid.to_string();
        let cell = stronghs.get(&sk).and_then(PlayerJson::as_object);
        let cur_hp = cell
            .and_then(|c| c.get("cur_hp"))
            .and_then(PlayerJson::as_u64)
            .unwrap_or(DEFAULT_MAX_HP);
        let max_hp = cell
            .and_then(|c| c.get("max_hp"))
            .and_then(PlayerJson::as_u64)
            .unwrap_or(DEFAULT_MAX_HP);
        let max_dmg = cell
            .and_then(|c| c.get("max_damage"))
            .and_then(PlayerJson::as_u64)
            .unwrap_or(0);
        let dmg_name = cell
            .and_then(|c| c.get("damage_name"))
            .and_then(PlayerJson::as_str)
            .unwrap_or("");
        rows.push(vmap!(
            "strongh_id" => sid as i32,
            "cur_hp" => u64_to_amf3(cur_hp),
            "max_hp" => u64_to_amf3(max_hp),
            "max_damage" => u64_to_amf3(max_dmg),
            "damage_name" => dmg_name,
            "force" => 1,
        ));
    }
    Value::dense_array(vec![vmap!(
        "copy_id" => copy_id as i32,
        "strongh_info" => Value::dense_array(rows),
    )])
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    match m {
        "guildcopy.getGuildCopyInfo" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "guild_copy_state");
            let chapters = st_obj(&st, "chapters");
            let mut hp_summary = BTreeMap::new();
            for (ck, cv) in &chapters {
                if let Some(smap) = cv.as_object() {
                    let (mut cur, mut max) = (0u64, 0u64);
                    for sv in smap.values() {
                        cur = cur.saturating_add(
                            sv.get("cur_hp").and_then(PlayerJson::as_u64).unwrap_or(0),
                        );
                        max = max.saturating_add(
                            sv.get("max_hp")
                                .and_then(PlayerJson::as_u64)
                                .unwrap_or(DEFAULT_MAX_HP),
                        );
                    }
                    hp_summary.insert(
                        ck.clone(),
                        vmap!("cur_hp" => u64_to_amf3(cur), "max_hp" => u64_to_amf3(max)),
                    );
                }
            }
            let pass_info = player_json_to_amf3(&PlayerJson::Object(st_obj(&st, "pass_info")));
            let user_box = player_json_to_amf3(&PlayerJson::Object(st_obj(&st, "user_box")));
            let user_box_old =
                player_json_to_amf3(&PlayerJson::Object(st_obj(&st, "user_box_old")));
            let hp_val = if hp_summary.is_empty() {
                Value::empty_array()
            } else {
                Value::map(hp_summary)
            };
            vmap!(
                "farthestCopy" => st_u64(&st, "farthest_copy", 0) as i32,
                "resetCopyCount" => st_u64(&st, "reset_count", 0) as i32,
                "atkNum" => st_u64(&st, "atk_num", 0) as i32,
                "atkbuyNum" => st_u64(&st, "atk_buy_num", 0) as i32,
                "isAllFight" => st_u64(&st, "is_all_fight", 0) > 0,
                "userBoxReward" => user_box,
                "passInfo" => pass_info,
                "last_box_num" => Value::map([("1".to_owned(), Value::Int(10))]),
                "stronghInfo" => hp_val,
                "userBoxOldReward" => user_box_old,
                "last_box_num_old" => Value::empty_array(),
                "autoReset" => st_u64(&st, "auto_reset", 0) as i32,
            )
        }),

        "guildcopy.choiceCopy" => {
            let copy_id = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 50) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "guild_copy_state");
                    st.insert("current_copy".into(), PlayerJson::from(copy_id));
                    ensure_chapter_hps(&mut st, copy_id);
                    save_mode_state(p, "guild_copy_state", st);
                    Ok(())
                },
                |_, ()| vmap!("ret" => "ok", "copy_id" => copy_id as i32),
            )
        }

        "guildcopy.getStrongInfo" => {
            let copy_id = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 50) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "guild_copy_state");
                    let stronghs = ensure_chapter_hps(&mut st, copy_id);
                    let atk_time = st_u64(&st, "atk_time", 0);
                    let box_status = st_obj(&st, &format!("box_status_{copy_id}"));
                    save_mode_state(p, "guild_copy_state", st);
                    Ok((stronghs, atk_time, box_status))
                },
                |_, (stronghs, atk_time, box_status)| {
                    let bs_amf = if box_status.is_empty() {
                        Value::empty_array()
                    } else {
                        player_json_to_amf3(&PlayerJson::Object(box_status))
                    };
                    vmap!(
                        "boxNum" => 10,
                        "boxRewardStatus" => bs_amf,
                        "boxRewardOld" => Value::empty_array(),
                        "atk_time" => u64_to_amf3(atk_time),
                        "stronghInfo" => build_chapter_strongh_array(copy_id, &stronghs),
                    )
                },
            )
        }

        "guildcopy.attack" | "guildcopy.pass" => {
            let copy_id = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 50) as u32;
            let default_sid = (copy_id - 1) * STRONGH_PER_CHAPTER + 1;
            let strongh_id = arg_u64_loose(req, 1).unwrap_or(u64::from(default_sid)) as u32;
            let times = arg_u64_loose(req, 2).unwrap_or(1).clamp(1, 10);
            let Some(btl) = run_tivo_battle(ctx, 0, 1_301_011, "PhóBảnBang_ThủThành", 110, 500_000)
            else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "guild_copy_state");
                    let mut stronghs = ensure_chapter_hps(&mut st, copy_id);
                    let sk = strongh_id.to_string();
                    let mut cell = stronghs
                        .get(&sk)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_else(|| {
                            BTreeMap::from([
                                ("strongh_id".into(), PlayerJson::from(strongh_id)),
                                ("cur_hp".into(), PlayerJson::from(DEFAULT_MAX_HP)),
                                ("max_hp".into(), PlayerJson::from(DEFAULT_MAX_HP)),
                                ("max_damage".into(), PlayerJson::from(0u64)),
                                ("damage_name".into(), PlayerJson::from("")),
                                ("force".into(), PlayerJson::from(1u32)),
                            ])
                        });
                    let cur_hp = st_u64(&cell, "cur_hp", DEFAULT_MAX_HP);
                    let max_hp = st_u64(&cell, "max_hp", DEFAULT_MAX_HP);
                    let dmg = if btl.is_win {
                        cur_hp.max(50_000 * times)
                    } else {
                        (35_000 * times).min(cur_hp)
                    };
                    let next_hp = cur_hp.saturating_sub(dmg);
                    let is_kill = next_hp == 0;
                    let prev_max_dmg = st_u64(&cell, "max_damage", 0);
                    cell.insert("cur_hp".into(), PlayerJson::from(next_hp));
                    if dmg >= prev_max_dmg {
                        cell.insert("max_damage".into(), PlayerJson::from(dmg));
                        cell.insert("damage_name".into(), PlayerJson::from(p.uname.as_str()));
                    }
                    stronghs.insert(sk, PlayerJson::Object(cell));
                    let all_dead = stronghs
                        .values()
                        .all(|sv| sv.get("cur_hp").and_then(PlayerJson::as_u64).unwrap_or(0) == 0);
                    let mut chapters = st_obj(&st, "chapters");
                    chapters.insert(copy_id.to_string(), PlayerJson::Object(stronghs));
                    st.insert("chapters".into(), PlayerJson::Object(chapters));
                    st.insert(
                        "atk_num".into(),
                        PlayerJson::from(st_u64(&st, "atk_num", 0).saturating_add(times)),
                    );
                    st.insert("atk_time".into(), PlayerJson::from(now_ts));
                    st.insert(
                        "total_damage".into(),
                        PlayerJson::from(st_u64(&st, "total_damage", 0).saturating_add(dmg)),
                    );
                    if all_dead || is_kill {
                        let mut pass_info = st_obj(&st, "pass_info");
                        pass_info.insert(copy_id.to_string(), PlayerJson::from(1u32));
                        st.insert("pass_info".into(), PlayerJson::Object(pass_info));
                        let prev_far = st_u64(&st, "farthest_copy", 0);
                        st.insert(
                            "farthest_copy".into(),
                            PlayerJson::from(prev_far.max(u64::from(copy_id))),
                        );
                    }
                    save_mode_state(p, "guild_copy_state", st);
                    p.grant_currency(CurrencyType::Copper, 10_000 * times, now_ts);
                    p.grant_currency(
                        CurrencyType::ClanContri,
                        100 * times + if is_kill { 300 } else { 0 },
                        now_ts,
                    );
                    Ok((dmg, is_kill, next_hp, max_hp, p.uname.clone()))
                },
                |_, (dmg, is_kill, next_hp, max_hp, uname)| {
                    vmap!(
                        "ret" => "ok",
                        "brid" => u64_to_amf3(btl.brid),
                        "appraisal" => btl.appraisal.as_str(),
                        "fightStr" => btl.fight_amf.clone(),
                        "battleRecord" => btl.fight_amf.clone(),
                        "damage" => u64_to_amf3(dmg),
                        "is_kill" => is_kill,
                        "cur_hp" => u64_to_amf3(next_hp),
                        "max_hp" => u64_to_amf3(max_hp),
                        "max_damage_name" => uname,
                    )
                },
            )
        }

        "guildcopy.getRewardBox" | "guildcopy.getRewardBoxOld" => {
            let copy_id = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 50) as u32;
            let pos = arg_u64_loose(req, 1).unwrap_or(1).clamp(1, 20) as u32;
            let is_old = m == "guildcopy.getRewardBoxOld";
            // Authentic clan_copy_reward ID format: 10000 + copy_id * 100 + 1 (e.g. 10101).
            let reward_id = 10_000 + copy_id.min(10) * 100 + 1;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "guild_copy_state");
                    let bucket = if is_old { "user_box_old" } else { "user_box" };
                    claim_mode_id(&mut st, bucket, copy_id)?;
                    if !is_old {
                        let bkey = format!("box_status_{copy_id}");
                        let mut bs = st_obj(&st, &bkey);
                        bs.insert(
                            pos.to_string(),
                            PlayerJson::Array(vec![
                                PlayerJson::from(reward_id),
                                PlayerJson::from(p.uname.as_str()),
                            ]),
                        );
                        st.insert(bkey, PlayerJson::Object(bs));
                    }
                    save_mode_state(p, "guild_copy_state", st);
                    p.grant_currency(CurrencyType::Copper, 200_000, now_ts);
                    p.grant_currency(CurrencyType::Gold, 200, now_ts);
                    Ok(())
                },
                |_, ()| Value::Int(reward_id as i32),
            )
        }

        "guildcopy.buyAtkNum" => {
            let cnt = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 20);
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, cnt * 50, now_ts)?;
                    let mut st = get_mode_state(p, "guild_copy_state");
                    st.insert(
                        "atk_buy_num".into(),
                        PlayerJson::from(st_u64(&st, "atk_buy_num", 0).saturating_add(cnt)),
                    );
                    save_mode_state(p, "guild_copy_state", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "guildcopy.allFight" => ctx.mutate_sync_user(
            |p| {
                let mut st = get_mode_state(p, "guild_copy_state");
                st.insert("is_all_fight".into(), PlayerJson::from(1u32));
                save_mode_state(p, "guild_copy_state", st);
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),

        "guildcopy.resetCopy" => {
            let copy_id = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 50) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "guild_copy_state");
                    st.insert(
                        "reset_count".into(),
                        PlayerJson::from(st_u64(&st, "reset_count", 0) + 1),
                    );
                    let mut chapters = st_obj(&st, "chapters");
                    chapters.remove(&copy_id.to_string());
                    st.insert("chapters".into(), PlayerJson::Object(chapters));
                    ensure_chapter_hps(&mut st, copy_id);
                    save_mode_state(p, "guild_copy_state", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "guildcopy.autoReset" => {
            let flag = req
                .args
                .first()
                .and_then(Value::as_i64)
                .unwrap_or(0)
                .clamp(0, 1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "guild_copy_state");
                    st.insert("auto_reset".into(), PlayerJson::from(flag));
                    save_mode_state(p, "guild_copy_state", st);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "guildcopy.getBaseReward" => {
            let copy_id = arg_u64_loose(req, 0).unwrap_or(1).clamp(1, 50) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = get_mode_state(p, "guild_copy_state");
                    claim_mode_id(&mut st, "base_rewards", copy_id)?;
                    save_mode_state(p, "guild_copy_state", st);
                    p.grant_currency(CurrencyType::ClanContri, 500, now_ts);
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "guildcopy.getAtkRank" => ctx.read_profile(|p| {
            let st = get_mode_state(p, "guild_copy_state");
            let dmg = st_u64(&st, "total_damage", 0);
            if dmg == 0 {
                Value::empty_array()
            } else {
                Value::dense_array(vec![vmap!(
                    "uid" => u64_to_amf3(p.uid),
                    "uname" => p.uname.as_str(),
                    "utid" => p.utid.max(1) as i32,
                    "level" => p.level as i32,
                    "damage" => u64_to_amf3(dmg),
                    "rank" => 1,
                )])
            }
        }),

        _ => None,
    }
}
