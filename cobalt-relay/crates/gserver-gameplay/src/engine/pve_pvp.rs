use std::collections::BTreeMap;

use crate::battle_copy::{AwakeCopyEngine, CopyCampaignEngine, EliteCopyEngine};
use crate::mail::RewardEntry;
use crate::player::PlayerState;
use crate::protocol::{rpc, DtoValue, PushPacket, RpcRequest};

use super::daily_credit::credit_daily_tasks as dt;
use super::social_town::build_player_other_formation_dto;
use super::{
    dto_to_key_string, parse_nonneg_u32_or_default, parse_optional_positive_dto_u32,
    parse_positive_id_arg_or_default, push_res, req_id_u32, req_nonneg_u32, req_nonneg_u64,
    req_pos_u32, req_pos_u64, GameplayEngine,
};

fn as_dto_vals(v: &DtoValue) -> Vec<&DtoValue> {
    match v {
        DtoValue::Array(items) => items.iter().collect(),
        DtoValue::Map(map) => map.values().collect(),
        _ => Vec::new(),
    }
}

fn restore_stage_zero(restore_doc: &mut DtoValue, ach: u32, acp: u32, is_tm: bool) {
    let ct_key = (if (2001..3000).contains(&ach) {
        2u32
    } else if ach >= 3000 {
        3
    } else {
        1
    })
    .to_string();
    let zero_stage = DtoValue::map([
        ("stars", DtoValue::from(0u32)),
        ("attacks_today", DtoValue::from(0u32)),
        ("resets_today", DtoValue::from(0u32)),
        ("box_claimed", DtoValue::Bool(false)),
    ]);
    let DtoValue::Map(ref mut top_m) = restore_doc else {
        return;
    };
    let scope_m = if is_tm {
        let entry = top_m
            .entry("tm".to_owned())
            .or_insert_with(|| DtoValue::Map(BTreeMap::new()));
        let DtoValue::Map(ref mut tm_m) = entry else {
            return;
        };
        tm_m
    } else {
        top_m
    };
    let ct_entry = scope_m
        .entry(ct_key)
        .or_insert_with(|| DtoValue::Map(BTreeMap::new()));
    let DtoValue::Map(ref mut chaps_m) = ct_entry else {
        return;
    };
    let ch_entry = chaps_m.entry(ach.to_string()).or_insert_with(|| {
        DtoValue::map([
            ("prize_mask", DtoValue::from(0u32)),
            ("stages", DtoValue::Map(BTreeMap::new())),
        ])
    });
    let DtoValue::Map(ref mut ch_m) = ch_entry else {
        return;
    };
    let st_entry = ch_m
        .entry("stages".to_owned())
        .or_insert_with(|| DtoValue::Map(BTreeMap::new()));
    if let DtoValue::Map(ref mut st_m) = st_entry {
        st_m.entry(acp.to_string()).or_insert(zero_stage);
    }
}

fn reset_copy_attack_batch(
    copy: &mut CopyCampaignEngine,
    player: &mut PlayerState,
    first: &DtoValue,
    is_tm: bool,
    now_ts: u64,
    client_pushes: &mut Vec<PushPacket>,
) -> Result<DtoValue, &'static str> {
    let uid = player.uid;
    let batch_pairs: Vec<(u32, u32)> = as_dto_vals(first)
        .into_iter()
        .filter_map(|entry| {
            let pv = as_dto_vals(entry);
            if pv.len() < 2 {
                return None;
            }
            let (ch, cp) = (
                parse_positive_id_arg_or_default(Some(pv[0]), 0),
                parse_positive_id_arg_or_default(Some(pv[1]), 0),
            );
            (ch > 0 && cp > 0).then_some((ch, cp))
        })
        .collect();
    let default_ok = || {
        DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("reset_num", DtoValue::from(0u32)),
        ])
    };
    if batch_pairs.is_empty() {
        return Ok(default_ok());
    }
    let player_progress_before = copy.export_player_progress(uid);
    let lookup_resets_before = |ch: u32, cp: u32| -> u32 {
        let copy_type = if (2001..3000).contains(&ch) {
            2u32
        } else if ch >= 3000 {
            3
        } else {
            1
        };
        let root = if is_tm {
            player_progress_before.get("tm")
        } else {
            Some(&player_progress_before)
        };
        root.and_then(|m| m.get(&copy_type.to_string()))
            .and_then(|cm| cm.get(&ch.to_string()))
            .and_then(|c| c.get("stages"))
            .and_then(|sm| sm.get(&cp.to_string()))
            .and_then(|s| s.get("resets_today"))
            .and_then(DtoValue::as_u32)
            .unwrap_or(0)
    };
    let player_gold_before = player.gold;
    let mut sim_gold = player_gold_before;
    let mut sim_resets: BTreeMap<(u32, u32), u32> = BTreeMap::new();
    for &(chapter_id, copy_id) in &batch_pairs {
        let valid_stage = chapter_id >= 1000
            && copy_id >= 100_000
            && copy_id / 100 == chapter_id
            && (crate::battle_copy::chapter_stage_ids(chapter_id).contains(&copy_id)
                || (is_tm
                    && crate::battle_copy::tm_chapter_stage_ids(chapter_id).contains(&copy_id)));
        if !valid_stage {
            return Err("invalid_copy_stage");
        }
        let cur = *sim_resets
            .entry((chapter_id, copy_id))
            .or_insert_with(|| lookup_resets_before(chapter_id, copy_id));
        let cost = match cur {
            0 => 20i64,
            1 => 50,
            _ => 100,
        };
        if sim_gold < cost {
            return Err("not_enough_gold");
        }
        sim_gold -= cost;
        *sim_resets.get_mut(&(chapter_id, copy_id)).unwrap() = cur + 1;
    }

    let (mut staged_pushes, mut last_ret, mut applied_pairs) =
        (Vec::new(), default_ok(), Vec::new());
    for (chapter_id, copy_id) in batch_pairs {
        match copy.reset_attack_count_ext(player, chapter_id, copy_id, now_ts, is_tm) {
            Ok((ret, pushes)) => {
                applied_pairs.push((chapter_id, copy_id));
                staged_pushes.extend(pushes);
                last_ret = ret;
            }
            Err(e) => {
                player.gold = player_gold_before;
                let mut restore_doc = player_progress_before;
                for (ach, acp) in applied_pairs {
                    restore_stage_zero(&mut restore_doc, ach, acp, is_tm);
                }
                copy.import_player_progress(uid, &restore_doc);
                return Err(e);
            }
        }
    }
    client_pushes.extend(staged_pushes);
    Ok(last_ret)
}

impl GameplayEngine {
    pub(super) fn try_dispatch_pve_pvp(
        &mut self,
        uid: u64,
        use_tm_realm: bool,
        is_tm: bool,
        req: &RpcRequest,
        m: &str,
        now_ts: u64,
        client_pushes: &mut Vec<PushPacket>,
        peer_pushes: &mut Vec<(u64, PushPacket)>,
    ) -> Option<Result<DtoValue, &'static str>> {
        let Self {
            players,
            tm_players,
            trader_shop,
            copy,
            daily_copy,
            tm_daily_copy,
            babel_tower,
            dota_tower,
            tm_dota_tower,
            awake_copy,
            world_boss_rebel,
            discover,
            devil_copy,
            soaring_copy,
            arena,
            tm_arena,
            daily_task,
            tm_daily_task,
            achievements,
            tm_achievements,
            ..
        } = self;

        let active_players = if use_tm_realm { tm_players } else { players };
        let active_daily_task = if use_tm_realm {
            tm_daily_task
        } else {
            daily_task
        };
        let active_achievements = if use_tm_realm {
            tm_achievements
        } else {
            achievements
        };
        let active_arena =
            if is_tm || m.starts_with("timeMachineArena.") || m.starts_with("tmArena.") {
                tm_arena
            } else {
                arena
            };
        let tm_copy_pair = || -> (u32, u32) {
            if req.args.len() >= 2 {
                (req_id_u32(req, 0, 1001), req_id_u32(req, 1, 100_101))
            } else {
                let cid = req_id_u32(req, 0, 100_101);
                (if cid == 0 { 0 } else { (cid / 100).max(1001) }, cid)
            }
        };

        let out: Result<Option<DtoValue>, &'static str> = (|| {
            let ret: Result<DtoValue, &'static str> = match m {
                // --- PvE Campaign Copy, TimeMachineCopy & Battle Record ---
                rpc::COPY_GET_LIST | "timeMachineCopy.getList" => {
                    let ctype = req_pos_u32(req, 0, 1, "invalid_copy_type")?;
                    let eff_tm = is_tm || m == "timeMachineCopy.getList";
                    if ctype == 1 {
                        if let Some(p) = active_players.get_mut(&uid) {
                            let bf = copy.backfill_first_pass_rewards(p, eff_tm, now_ts);
                            client_pushes.extend(bf);
                        }
                    }
                    Ok(copy.get_list_ext(uid, ctype, eff_tm))
                }
                rpc::COPY_GET_COPY | "timeMachineCopy.getCopy" => {
                    let ch = req_id_u32(req, 0, 1001);
                    if ch == 0 {
                        Err("invalid_copy_stage")
                    } else {
                        Ok(copy.get_chapter_ext(uid, ch, is_tm || m == "timeMachineCopy.getCopy"))
                    }
                }
                rpc::USER_BEFORE_LOGIN_BATTLE => {
                    copy.attack_stage(&active_players[&uid], 1001, 100_101, true)
                }
                rpc::COPY_ATTACK => {
                    if is_tm {
                        let (ch, cid) = tm_copy_pair();
                        copy.attack_tm_stage(&active_players[&uid], ch, cid)
                    } else {
                        copy.attack_stage(
                            &active_players[&uid],
                            req_id_u32(req, 0, 1001),
                            req_id_u32(req, 1, 100_101),
                            false,
                        )
                    }
                }
                "timeMachineCopy.attack" => {
                    let (ch, cid) = tm_copy_pair();
                    copy.attack_tm_stage(&active_players[&uid], ch, cid)
                }
                rpc::COPY_PASS => {
                    let report = crate::battle_copy::extract_dto_report_bytes(req.args.get(2));
                    if is_tm {
                        let (ch, cid) = tm_copy_pair();
                        let out = copy.pass_tm_stage_with_report(
                            active_players.get_mut(&uid).unwrap(),
                            ch,
                            cid,
                            now_ts,
                            report,
                        );
                        if out.is_ok() {
                            dt(active_daily_task, uid, &[1], 1, client_pushes);
                            trader_shop.add_fund_exp(uid, 10, now_ts);
                        }
                        push_res(out, client_pushes)
                    } else {
                        let (ch, cid) = (req_id_u32(req, 0, 1001), req_id_u32(req, 1, 100_101));
                        let out = copy.pass_stage_with_report(
                            active_players.get_mut(&uid).unwrap(),
                            ch,
                            cid,
                            now_ts,
                            report,
                        );
                        if out.is_ok() {
                            dt(active_daily_task, uid, &[1], 1, client_pushes);
                            active_achievements.record_achievement(uid, 100_001, 1);
                        }
                        push_res(out, client_pushes)
                    }
                }
                "timeMachineCopy.pass" => {
                    let report = crate::battle_copy::extract_dto_report_bytes(req.args.get(2));
                    let (ch, cid) = tm_copy_pair();
                    let out = copy.pass_tm_stage_with_report(
                        active_players.get_mut(&uid).unwrap(),
                        ch,
                        cid,
                        now_ts,
                        report,
                    );
                    if out.is_ok() {
                        dt(active_daily_task, uid, &[1], 1, client_pushes);
                        trader_shop.add_fund_exp(uid, 10, now_ts);
                    }
                    push_res(out, client_pushes)
                }
                rpc::COPY_FAIL
                | "copy.fail"
                | "timeMachineCopy.fail"
                | "timeMachineCopy.battleFail" => copy.battle_fail_ext(
                    uid,
                    req_id_u32(req, 0, 1001),
                    req_id_u32(req, 1, 100_101),
                    is_tm,
                ),
                rpc::COPY_SWEEP | "timeMachineCopy.sweep" => {
                    let (ch, cid, num) = (
                        req_id_u32(req, 0, 1001),
                        req_id_u32(req, 1, 100_101),
                        req_pos_u32(req, 2, 1, "invalid_sweep_count")?,
                    );
                    let ignore_cap = req.args.get(4).and_then(DtoValue::as_bool).unwrap_or(false);
                    let out = copy.sweep_stage_with_opts(
                        active_players.get_mut(&uid).unwrap(),
                        ch,
                        cid,
                        num,
                        now_ts,
                        is_tm,
                        ignore_cap,
                    );
                    if let Ok((ref ret, _)) = out {
                        let actual = ret
                            .as_array()
                            .and_then(|a| u32::try_from(a.len()).ok())
                            .unwrap_or(1)
                            .max(1);
                        dt(active_daily_task, uid, &[1], actual, client_pushes);
                        if is_tm {
                            trader_shop.add_fund_exp(uid, actual.saturating_mul(10), now_ts);
                        }
                    }
                    push_res(out, client_pushes)
                }
                "timeMachineCopy.oneKeySweepCopy" => {
                    let out =
                        copy.one_key_sweep_tm_copy(active_players.get_mut(&uid).unwrap(), now_ts);
                    if let Ok((ref ret, _)) = out {
                        let actual = ret
                            .get("strongh_num")
                            .and_then(DtoValue::as_u32)
                            .unwrap_or(1)
                            .max(1);
                        dt(active_daily_task, uid, &[1], actual, client_pushes);
                        trader_shop.add_fund_exp(uid, actual.saturating_mul(10), now_ts);
                    }
                    push_res(out, client_pushes)
                }
                rpc::COPY_RESET_ATK
                | "copy.resetAtkNum"
                | rpc::COPY_ONE_KEY_RESET_ATK
                | "timeMachineCopy.resetAtk"
                | "timeMachineCopy.resetAtkNum"
                | "timeMachineCopy.oneKeyResetAtk" => {
                    if let Some(first) = req
                        .args
                        .first()
                        .filter(|v| matches!(v, DtoValue::Array(_) | DtoValue::Map(_)))
                    {
                        reset_copy_attack_batch(
                            copy,
                            active_players.get_mut(&uid).unwrap(),
                            first,
                            is_tm,
                            now_ts,
                            client_pushes,
                        )
                    } else {
                        let (ch, cid) = (req_id_u32(req, 0, 1001), req_id_u32(req, 1, 100_101));
                        push_res(
                            copy.reset_attack_count_ext(
                                active_players.get_mut(&uid).unwrap(),
                                ch,
                                cid,
                                now_ts,
                                is_tm,
                            ),
                            client_pushes,
                        )
                    }
                }
                rpc::COPY_FETCH_PRIZE
                | rpc::COPY_GET_PRIZE
                | "timeMachineCopy.fetchPrize"
                | "timeMachineCopy.getPrize" => {
                    let (ch, box_idx) = (
                        req_id_u32(req, 0, 1001),
                        parse_nonneg_u32_or_default(req.args.get(1), 0),
                    );
                    push_res(
                        copy.fetch_chapter_prize_ext(
                            active_players.get_mut(&uid).unwrap(),
                            ch,
                            box_idx,
                            now_ts,
                            is_tm,
                        ),
                        client_pushes,
                    )
                }
                rpc::COPY_FETCH_BOX_REWARD | "timeMachineCopy.fetchBoxReward" => {
                    let (ch, cid) = (req_id_u32(req, 0, 1001), req_id_u32(req, 1, 100_101));
                    push_res(
                        copy.fetch_stage_box_reward_ext(
                            active_players.get_mut(&uid).unwrap(),
                            ch,
                            cid,
                            now_ts,
                            is_tm,
                        ),
                        client_pushes,
                    )
                }
                rpc::COPY_FETCH_FRESHER_REWARD | "timeMachineCopy.fetchFresherReward" => push_res(
                    copy.fetch_fresher_reward(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),
                rpc::COPY_GET_FAMOUS_PASS_TIMES => Ok(copy.get_famous_pass_times(uid)),
                rpc::COPY_GET_STRONGH_RECORD => Ok(DtoValue::Array(Vec::new())),
                rpc::BATTLE_GET_RECORD => copy
                    .get_record_blob(req_nonneg_u64(req, 0, 0, "battle_record_not_found")?)
                    .map(DtoValue::Bytes)
                    .ok_or("battle_record_not_found"),

                // --- Elite Copy (`ecopy.*` / `copy_elite.*`) ---
                "ecopy.getEliteCopyInfo"
                | "ecopy.getInfo"
                | "copy_elite.getEliteCopyInfo"
                | "copy_elite.getInfo" => Ok(EliteCopyEngine::get_elite_copy_info(copy, uid)),
                "ecopy.getCopy" | "copy_elite.getCopy" => {
                    let ch = req_id_u32(req, 0, 2001);
                    if !(2001..=2170).contains(&ch) {
                        Err("invalid_elite_chapter")
                    } else {
                        Ok(EliteCopyEngine::get_chapter(copy, uid, ch))
                    }
                }
                "ecopy.attack" | "copy_elite.attack" => EliteCopyEngine::attack(
                    copy,
                    &active_players[&uid],
                    req_id_u32(req, 0, 2001),
                    req_id_u32(req, 1, 200_101),
                ),
                "ecopy.pass" | "copy_elite.pass" => {
                    let report = crate::battle_copy::extract_dto_report_bytes(req.args.get(2));
                    let (ch, stage) = (req_id_u32(req, 0, 2001), req_id_u32(req, 1, 200_101));
                    let out = EliteCopyEngine::pass_with_report(
                        copy,
                        active_players.get_mut(&uid).unwrap(),
                        ch,
                        stage,
                        now_ts,
                        report,
                    );
                    if out.is_ok() {
                        if let Some(tp) = active_daily_task.record_progress_push(uid, 17, 1) {
                            client_pushes.push(tp);
                        }
                    }
                    push_res(out, client_pushes)
                }
                "ecopy.sweep" | "copy_elite.sweep" => {
                    let (ch, stage, num) = (
                        req_id_u32(req, 0, 2001),
                        req_id_u32(req, 1, 200_101),
                        req_pos_u32(req, 2, 1, "invalid_sweep_count")?,
                    );
                    let out = EliteCopyEngine::sweep(
                        copy,
                        active_players.get_mut(&uid).unwrap(),
                        ch,
                        stage,
                        num,
                        now_ts,
                    );
                    if let Ok((ref ret, _)) = out {
                        let actual = ret.as_array().map_or(num, |a| a.len() as u32).max(1);
                        dt(active_daily_task, uid, &[17], actual, client_pushes);
                    }
                    push_res(out, client_pushes)
                }
                "ecopy.reset"
                | "ecopy.resetAtkNum"
                | "copy_elite.reset"
                | "copy_elite.resetAtkNum" => {
                    let (ch, stage) = (req_id_u32(req, 0, 2001), req_id_u32(req, 1, 200_101));
                    push_res(
                        EliteCopyEngine::reset(
                            copy,
                            active_players.get_mut(&uid).unwrap(),
                            ch,
                            stage,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }

                // --- Daily Copy (`copy_daily.*` / `acopy.*`) ---
                "copy_daily.getDailyCopyInfo"
                | "copy_daily.getInfo"
                | "copyDaily.getInfo"
                | "acopy.getCopyList"
                | "acopy.getInfo" => {
                    let cid =
                        parse_optional_positive_dto_u32(req.args.first(), "invalid_daily_copy")?;
                    Ok((if is_tm { tm_daily_copy } else { daily_copy }).get_info(uid, cid))
                }
                "copy_daily.attack" | "copyDaily.attack" | "acopy.attack" => {
                    let (cid, pid) = (
                        req_pos_u32(req, 0, 1, "invalid_daily_copy")?,
                        req_pos_u32(req, 1, 101, "invalid_daily_point")?,
                    );
                    (if is_tm { tm_daily_copy } else { daily_copy }).attack(
                        &active_players[&uid],
                        cid,
                        pid,
                        copy,
                    )
                }
                "copy_daily.pass" | "copyDaily.pass" | "acopy.pass" => {
                    let (cid, pid) = (
                        req_pos_u32(req, 0, 1, "invalid_daily_copy")?,
                        req_pos_u32(req, 1, 101, "invalid_daily_point")?,
                    );
                    let dc = if is_tm { tm_daily_copy } else { daily_copy };
                    let out = dc.pass(active_players.get_mut(&uid).unwrap(), cid, pid, now_ts);
                    if out.as_ref().is_ok_and(|(dto, _)| {
                        dto.get("reward").and_then(DtoValue::as_u32).unwrap_or(0) > 0
                    }) {
                        dt(active_daily_task, uid, &[18], 1, client_pushes);
                    }
                    push_res(out, client_pushes)
                }
                "copy_daily.sweep" | "copyDaily.sweep" | "acopy.sweep" => {
                    let (cid, pid) = (
                        req_pos_u32(req, 0, 1, "invalid_daily_copy")?,
                        req_pos_u32(req, 1, 101, "invalid_daily_point")?,
                    );
                    let dc = if is_tm { tm_daily_copy } else { daily_copy };
                    let out = dc.sweep(active_players.get_mut(&uid).unwrap(), cid, pid, now_ts);
                    if out.is_ok() {
                        dt(active_daily_task, uid, &[18], 1, client_pushes);
                    }
                    push_res(out, client_pushes)
                }
                "copy_daily.buyAtkNum"
                | "copy_daily.addNum"
                | "copyDaily.buyAtkNum"
                | "acopy.buyAtkNum" => {
                    let (cid, cnt) = (
                        req_pos_u32(req, 0, 1, "invalid_daily_copy")?,
                        req_pos_u32(req, 1, 1, "invalid_buy_num")?,
                    );
                    let dc = if is_tm { tm_daily_copy } else { daily_copy };
                    push_res(
                        dc.buy_atk_num(active_players.get_mut(&uid).unwrap(), cid, cnt, now_ts),
                        client_pushes,
                    )
                }
                "copy_daily.oneKeySweep" | "copyDaily.oneKeySweep" | "acopy.oneKeySweep" => {
                    let dc = if is_tm { tm_daily_copy } else { daily_copy };
                    let out =
                        dc.one_key_sweep(active_players.get_mut(&uid).unwrap(), is_tm, now_ts);
                    if out.is_ok() {
                        dt(active_daily_task, uid, &[18], 1, client_pushes);
                    }
                    push_res(out, client_pushes)
                }

                // --- Babel Tower (`babeltower.*`) ---
                "babeltower.getBabeltowerInfo" | "babeltower.getInfo" => {
                    Ok(babel_tower.get_babeltower_info(uid, now_ts))
                }
                "babeltower.getBagInfo" | "babeltowerBag.getInfo" => {
                    Ok(babel_tower.get_bag_info(uid))
                }
                "babeltower.setIdx" => babel_tower.set_idx(
                    uid,
                    req_pos_u32(req, 0, 1, "invalid_floor")?,
                    req_nonneg_u32(req, 1, 1, "invalid_idx")?,
                ),
                "babeltower.attack" | "babeltower.enterLevel" => {
                    let (fl, idx) = (
                        req_pos_u32(req, 0, 1, "invalid_floor")?,
                        req_nonneg_u32(req, 1, 1, "invalid_idx")?,
                    );
                    push_res(
                        babel_tower.attack(
                            active_players.get_mut(&uid).unwrap(),
                            fl,
                            idx,
                            copy,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "babeltower.passFloor" | "babeltower.pass" => {
                    let out =
                        babel_tower.pass_floor(uid, req_nonneg_u32(req, 0, 0, "invalid_floor")?);
                    if out.is_ok() {
                        dt(active_daily_task, uid, &[15], 1, client_pushes);
                    }
                    out
                }
                "babeltower.answer" => {
                    let (fl, idx, ch) = (
                        req_nonneg_u32(req, 0, 0, "invalid_floor")?,
                        req_nonneg_u32(req, 1, 2, "invalid_idx")?,
                        req_nonneg_u32(req, 2, 1, "invalid_choice")?,
                    );
                    push_res(
                        babel_tower.answer(
                            active_players.get_mut(&uid).unwrap(),
                            fl,
                            idx,
                            ch,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "babeltower.specialEvent" => {
                    let (fl, idx) = (
                        req_nonneg_u32(req, 0, 0, "invalid_floor")?,
                        req_nonneg_u32(req, 1, 4, "invalid_idx")?,
                    );
                    push_res(
                        babel_tower.special_event(
                            active_players.get_mut(&uid).unwrap(),
                            fl,
                            idx,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "babeltower.sweep" => {
                    let out = babel_tower.sweep(active_players.get_mut(&uid).unwrap(), now_ts);
                    if out.is_ok() {
                        dt(active_daily_task, uid, &[15], 3, client_pushes);
                    }
                    push_res(out, client_pushes)
                }
                "babeltower.reset" => push_res(
                    babel_tower.reset_with_cost(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),
                "babeltower.useItemInBag" => push_res(
                    babel_tower.use_item_in_bag(
                        active_players.get_mut(&uid).unwrap(),
                        req_pos_u32(req, 0, 1001, "invalid_babel_item")?,
                        req_pos_u32(req, 1, 1, "invalid_count")?,
                        now_ts,
                    ),
                    client_pushes,
                ),
                "babeltower.buyAtkNum" => {
                    let cnt = req_pos_u32(req, 0, 1, "invalid_buy_num")?;
                    push_res(
                        babel_tower.buy_atk_num(active_players.get_mut(&uid).unwrap(), cnt, now_ts),
                        client_pushes,
                    )
                }
                "babeltower.receiveReward" => {
                    let (rt, tid) = (
                        req_pos_u32(req, 0, 1, "invalid_reward_type")?,
                        req_pos_u32(req, 1, 1, "invalid_reward_target")?,
                    );
                    push_res(
                        babel_tower.receive_reward(
                            active_players.get_mut(&uid).unwrap(),
                            rt,
                            tid,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "babeltower.autoReceiveReward" => {
                    let rt = req_pos_u32(req, 0, 1, "invalid_reward_type")?;
                    push_res(
                        babel_tower.auto_receive_reward(
                            active_players.get_mut(&uid).unwrap(),
                            rt,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }

                // --- Trial Tower & Purgatory (`dota.*`, `tmDota.*`, `timeMachineDotaTop.*`, `purgatory.*`) ---
                "dota.getInfo"
                | "dota.getDotaInfo"
                | "purgatory.getInfo"
                | "purgatory.getPurgatoryInfo" => {
                    Ok((if is_tm { tm_dota_tower } else { dota_tower }).get_info_at(uid, now_ts))
                }
                "dota.attack"
                | "dota.attackNormalTower"
                | "dota.attackElite"
                | "dota.attackEliteTower"
                | "purgatory.attack"
                | "purgatory.attackPurgatory" => {
                    let mode = if m.starts_with("purgatory.") {
                        2
                    } else if m.contains("Elite") {
                        1
                    } else {
                        0
                    };
                    let layer = req_pos_u32(req, 0, 1, "invalid_layer")?;
                    let tower = if is_tm { tm_dota_tower } else { dota_tower };
                    tower.rollover_daily(uid, now_ts);
                    tower.attack_mode(&active_players[&uid], mode, layer, is_tm, copy)
                }
                "dota.pass"
                | "dota.battleResult"
                | "dota.resultNormalTower"
                | "dota.passElite"
                | "dota.passEliteTower"
                | "purgatory.pass"
                | "purgatory.passPurgatory" => {
                    let mode = if m.starts_with("purgatory.") {
                        2
                    } else if m.contains("Elite") {
                        1
                    } else {
                        0
                    };
                    let layer = req_pos_u32(req, 0, 1, "invalid_layer")?;
                    let is_win = req
                        .args
                        .get(2)
                        .and_then(DtoValue::as_bool)
                        .or_else(|| req.args.get(1).and_then(DtoValue::as_bool))
                        .unwrap_or(true);
                    let tower = if is_tm { tm_dota_tower } else { dota_tower };
                    let out = tower.pass(
                        active_players.get_mut(&uid).unwrap(),
                        mode,
                        layer,
                        is_win,
                        now_ts,
                    );
                    if out.is_ok() {
                        dt(active_daily_task, uid, &[15], 1, client_pushes);
                        if mode == 2 && is_win {
                            dt(active_daily_task, uid, &[44], 1, client_pushes);
                        }
                    }
                    push_res(out, client_pushes)
                }
                "dota.openBox" | "dota.openBoxReward" | "purgatory.openBox" => {
                    let tower = if is_tm { tm_dota_tower } else { dota_tower };
                    push_res(
                        tower.open_box_ext(active_players.get_mut(&uid).unwrap(), is_tm, now_ts),
                        client_pushes,
                    )
                }
                "dota.sweep"
                | "dota.sweepNormalTower"
                | "dota.sweepElite"
                | "dota.sweepEliteTower"
                | "purgatory.sweep"
                | "purgatory.sweepPurgatory" => {
                    let mode = if m.starts_with("purgatory.") {
                        2
                    } else if m.contains("Elite") {
                        1
                    } else {
                        0
                    };
                    let tower = if is_tm { tm_dota_tower } else { dota_tower };
                    let out = tower.sweep(active_players.get_mut(&uid).unwrap(), mode, now_ts);
                    if out.is_ok() {
                        dt(active_daily_task, uid, &[15], 1, client_pushes);
                        if mode == 2 {
                            dt(active_daily_task, uid, &[44], 1, client_pushes);
                        }
                    }
                    push_res(out, client_pushes)
                }
                "dota.sweepNormalTowerQuick" => {
                    let tower = if is_tm { tm_dota_tower } else { dota_tower };
                    let out =
                        tower.quick_sweep(active_players.get_mut(&uid).unwrap(), is_tm, now_ts);
                    if out.is_ok() {
                        dt(active_daily_task, uid, &[15], 3, client_pushes);
                    }
                    push_res(out, client_pushes)
                }
                "dota.oneKeySweepNormalTower" => {
                    let tower = if is_tm { tm_dota_tower } else { dota_tower };
                    let out = tower.one_key_sweep_normal_tower(
                        active_players.get_mut(&uid).unwrap(),
                        is_tm,
                        now_ts,
                    );
                    if out.is_ok() {
                        dt(active_daily_task, uid, &[15], 3, client_pushes);
                    }
                    push_res(out, client_pushes)
                }
                "dota.reset" | "dota.resetNormalTower" | "purgatory.reset" => {
                    let tower = if is_tm { tm_dota_tower } else { dota_tower };
                    let cap = if is_tm { 1 } else { 3 };
                    push_res(
                        tower.reset_with_cap(active_players.get_mut(&uid).unwrap(), cap, now_ts),
                        client_pushes,
                    )
                }
                "dota.buyAtkNum"
                | "dota.buyNormalAttackNum"
                | "dota.buyEliteAtkNum"
                | "dota.buyEliteAttackNum"
                | "purgatory.buyAtkNum"
                | "purgatory.buyTime"
                | "purgatory.buyPurgatoryNum" => {
                    let mode = if m.starts_with("purgatory.") {
                        2
                    } else if m.contains("Elite") {
                        1
                    } else {
                        0
                    };
                    let cnt = req_pos_u32(req, 0, 1, "invalid_buy_num")?;
                    let tower = if is_tm { tm_dota_tower } else { dota_tower };
                    push_res(
                        tower.buy_atk_num(active_players.get_mut(&uid).unwrap(), mode, cnt, now_ts),
                        client_pushes,
                    )
                }
                "dota.sweepNormalByAssistant"
                | "dota.sweepEliteByAssistant"
                | "purgatory.sweepByAssistant" => {
                    let player = active_players.get_mut(&uid).ok_or("player_missing")?;
                    let mode = match m {
                        "dota.sweepEliteByAssistant" => 1u32,
                        "purgatory.sweepByAssistant" => 2u32,
                        _ => 0u32,
                    };
                    let sweep_num = req
                        .args
                        .last()
                        .and_then(DtoValue::as_u32)
                        .unwrap_or(1)
                        .clamp(1, 20);
                    let tower = if is_tm { tm_dota_tower } else { dota_tower };
                    let mut completed = 0u32;
                    for _ in 0..sweep_num {
                        let Ok((_, pushes)) = tower.sweep(player, mode, now_ts) else {
                            break;
                        };
                        completed += 1;
                        client_pushes.extend(pushes);
                    }
                    if completed == 0 {
                        return Err("nothing_to_sweep");
                    }
                    let tids: &[u32] = if mode == 2 { &[15, 44] } else { &[15] };
                    dt(active_daily_task, uid, tids, completed, client_pushes);
                    let reward_dto: Vec<DtoValue> = [
                        RewardEntry::Copper(60_000i64 * i64::from(completed)),
                        RewardEntry::TowerCoin(500u64 * u64::from(completed)),
                    ]
                    .into_iter()
                    .map(RewardEntry::to_triplet_dto)
                    .collect();
                    Ok(DtoValue::map([
                        ("reward", DtoValue::Array(reward_dto)),
                        ("sweep_num", DtoValue::from(completed)),
                    ]))
                }
                "timeMachineDotaTop.getInfo" => Ok(tm_dota_tower.top_get_info_at(uid, now_ts)),
                "timeMachineDotaTop.getLayerRank" => {
                    Ok(tm_dota_tower.top_get_layer_rank(&active_players[&uid], active_players))
                }
                "timeMachineDotaTop.getRankHistory" => {
                    Ok(tm_dota_tower.top_get_rank_history(uid, now_ts))
                }
                "timeMachineDotaTop.recTodayReward" => push_res(
                    tm_dota_tower
                        .top_rec_today_reward(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),
                "timeMachineDotaTop.recRankReward" => {
                    let day = req_nonneg_u64(req, 0, 0, "invalid_activity_day")?;
                    push_res(
                        tm_dota_tower.top_rec_rank_reward(
                            active_players.get_mut(&uid).unwrap(),
                            day,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "timeMachineDotaTop.getFormation"
                | "timeMachineArena.getFormation"
                | "tmArena.getFormation" => {
                    let target_pid =
                        dto_to_key_string(req.args.get(1).or_else(|| req.args.first()));
                    let parsed_uid = target_pid
                        .strip_prefix("pid_")
                        .unwrap_or(&target_pid)
                        .parse::<u64>()
                        .ok();
                    let real_other = parsed_uid
                        .and_then(|id| active_players.get(&id))
                        .or_else(|| active_players.values().find(|p| p.pid == target_pid));
                    if let Some(other) = real_other {
                        Ok(build_player_other_formation_dto(other))
                    } else if let Some(guard_dto) = parsed_uid
                        .and_then(|id| active_arena.build_other_formation_dto(id, is_tm))
                        .or_else(|| active_arena.build_other_formation_dto(1, is_tm))
                    {
                        Ok(guard_dto)
                    } else {
                        Ok(build_player_other_formation_dto(&active_players[&uid]))
                    }
                }

                // --- Awake Copy (`awakeCopy.*`) ---
                "awakeCopy.getAwakeCopyInfo" | "awakeCopy.getInfo" => Ok(awake_copy.get_info(uid)),
                "awakeCopy.getRoomList" | "team.getRoomList" => {
                    Ok(AwakeCopyEngine::get_room_list())
                }
                "awakeCopy.quickBattle" | "awakeCopy.attack" => {
                    let cid = req_pos_u32(req, 0, 1, "invalid_copy_stage")?;
                    let out = awake_copy.quick_battle(
                        active_players.get_mut(&uid).unwrap(),
                        cid,
                        copy,
                        now_ts,
                    );
                    if out.is_ok() {
                        dt(active_daily_task, uid, &[24, 30], 1, client_pushes);
                    }
                    push_res(out, client_pushes)
                }
                "awakeCopy.buyNum" | "awakeCopy.buyAtkNum" => {
                    let cnt = req_pos_u32(req, 0, 1, "invalid_buy_num")?;
                    push_res(
                        awake_copy.buy_num(active_players.get_mut(&uid).unwrap(), cnt, now_ts),
                        client_pushes,
                    )
                }

                // --- Rebel Army, World Boss & Fiend (`rebel.*`, `boss.*`, `fiend.*`) ---
                "rebel.getRebelInfo" | "rebel.getInfo" => {
                    Ok(world_boss_rebel.get_rebel_info(&active_players[&uid], now_ts))
                }
                "rebel.enterRebel" | "rebel.enter" => {
                    Ok(world_boss_rebel.enter_rebel(&active_players[&uid], now_ts))
                }
                "rebel.attackRebel" | "rebel.attack" => {
                    let (rid, mode) = (
                        req_pos_u64(req, 0, 1, "invalid_rebel_id")?,
                        req_pos_u32(req, 1, 1, "invalid_attack_mode")?,
                    );
                    let out = world_boss_rebel.attack_rebel(
                        active_players.get_mut(&uid).unwrap(),
                        rid,
                        mode,
                        copy,
                        now_ts,
                    );
                    if out.is_ok() {
                        dt(active_daily_task, uid, &[3, 14, 31], 1, client_pushes);
                    }
                    push_res(out, client_pushes)
                }
                "rebel.buyRebelAtkNum" | "rebel.buyAtkNum" => {
                    let cnt = req_pos_u32(req, 0, 1, "invalid_buy_num")?;
                    push_res(
                        world_boss_rebel.buy_rebel_atk_num(
                            active_players.get_mut(&uid).unwrap(),
                            cnt,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "rebel.getDamageReward" => {
                    let rid = req_pos_u32(req, 0, 1, "invalid_reward_id")?;
                    push_res(
                        world_boss_rebel.get_rebel_damage_reward(
                            active_players.get_mut(&uid).unwrap(),
                            rid,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "rebel.oneKeyGetDamageReward" => push_res(
                    world_boss_rebel
                        .one_key_rebel_damage_reward(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),
                "boss.getBossData" | "boss.getInfo" => {
                    Ok(world_boss_rebel.get_boss_data(&active_players[&uid], now_ts))
                }
                "boss.enter" => {
                    let top = world_boss_rebel.boss_top_list(active_players);
                    if top.as_array().is_some_and(|a| !a.is_empty()) {
                        client_pushes.push(PushPacket::new("re.Boss.topFive", top, now_ts));
                    }
                    Ok(DtoValue::from("ok"))
                }
                "boss.getTotalTop" | "boss.getMaxTop" => {
                    Ok(world_boss_rebel.boss_top_list(active_players))
                }
                "boss.resetCdTime" => push_res(
                    world_boss_rebel.reset_boss_cd(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),
                "boss.setIsOutLine" => Ok(DtoValue::from(1u32)),
                "boss.attack" | "boss.attackBoss" | "boss.attackAndResetCd" => {
                    let out = world_boss_rebel.attack_boss(
                        active_players.get_mut(&uid).unwrap(),
                        copy,
                        now_ts,
                    );
                    if out.is_ok() {
                        dt(active_daily_task, uid, &[13], 1, client_pushes);
                    }
                    push_res(out, client_pushes)
                }
                "boss.openBox" => push_res(
                    world_boss_rebel.boss_open_box(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),
                "boss.getFiendInfo" => {
                    Ok(world_boss_rebel.get_boss_fiend_info(&active_players[&uid], now_ts))
                }
                "fiend.getFiendInfo" | "fiend.enter" => {
                    Ok(world_boss_rebel.get_fiend_info_for_uid(uid, now_ts))
                }
                "fiend.openBox" => push_res(
                    world_boss_rebel.fiend_open_box(active_players.get_mut(&uid).unwrap(), now_ts),
                    client_pushes,
                ),

                // --- Territory Exploration (`discover.*`) ---
                "discover.getRewardCity" | "discover.getInfo" => Ok(discover.get_reward_city(uid)),
                "discover.getDiscover" => {
                    Ok(discover.get_discover(uid, req_pos_u32(req, 0, 1, "invalid_city_id")?))
                }
                "discover.attack" => {
                    let cid = req_pos_u32(req, 0, 1, "invalid_city_id")?;
                    let out =
                        discover.attack_mob(active_players.get_mut(&uid).unwrap(), cid, now_ts);
                    if out.is_ok() {
                        dt(
                            active_daily_task,
                            uid,
                            &[3, 14, 19, 31, 36],
                            1,
                            client_pushes,
                        );
                    }
                    push_res(out, client_pushes)
                }
                "discover.quickAttack" | "discover.attackBossBack" => {
                    let cid = req_pos_u32(req, 0, 1, "invalid_city_id")?;
                    let out =
                        discover.quick_attack(active_players.get_mut(&uid).unwrap(), cid, now_ts);
                    if out.is_ok() {
                        dt(
                            active_daily_task,
                            uid,
                            &[3, 14, 19, 31, 36],
                            1,
                            client_pushes,
                        );
                    }
                    push_res(out, client_pushes)
                }
                "discover.attackBoss" => discover.attack(
                    &active_players[&uid],
                    req_pos_u32(req, 0, 1, "invalid_city_id")?,
                    copy,
                ),
                "discover.pass" | "discover.passBoss" => {
                    let cid = req_pos_u32(req, 0, 1, "invalid_city_id")?;
                    let out = discover.pass(active_players.get_mut(&uid).unwrap(), cid, now_ts);
                    if out.is_ok() {
                        dt(
                            active_daily_task,
                            uid,
                            &[3, 14, 19, 31, 36],
                            1,
                            client_pushes,
                        );
                    }
                    push_res(out, client_pushes)
                }
                "discover.receivePassReward" => {
                    let cid = req_pos_u32(req, 0, 1, "invalid_city_id")?;
                    push_res(
                        discover.receive_pass_reward(
                            active_players.get_mut(&uid).unwrap(),
                            cid,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "discover.patrol" => {
                    discover.patrol(uid, req_pos_u32(req, 0, 1, "invalid_city_id")?, now_ts)
                }
                "discover.receivePatrolReward" => {
                    let cid = req_pos_u32(req, 0, 1, "invalid_city_id")?;
                    push_res(
                        discover.receive_patrol_reward(
                            active_players.get_mut(&uid).unwrap(),
                            cid,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }

                // --- Devil Copy & Soaring Copy ---
                "devilCopy.getLoginInfo" => Ok(devil_copy.get_login_info(uid)),
                "devilCopy.getInfo" => Ok(devil_copy.get_info(uid)),
                "devilCopy.getCopy" => {
                    Ok(devil_copy.get_copy(req_pos_u32(req, 0, 1, "invalid_copy_stage")?))
                }
                "devilCopy.attack" => devil_copy.attack(
                    &active_players[&uid],
                    req_pos_u32(req, 0, 1, "invalid_copy_stage")?,
                    copy,
                ),
                "devilCopy.pass" => {
                    let sid = req_pos_u32(req, 0, 1, "invalid_copy_stage")?;
                    let out =
                        devil_copy.pass(active_players.get_mut(&uid).unwrap(), sid, copy, now_ts);
                    if out.is_ok() {
                        if let Some(tp) = active_daily_task.record_progress_push(uid, 46, 1) {
                            client_pushes.push(tp);
                        }
                    }
                    push_res(out, client_pushes)
                }
                "devilCopy.quickAttack" => {
                    let sid = req_pos_u32(req, 0, 1, "invalid_copy_stage")?;
                    let out =
                        devil_copy.quick_attack(active_players.get_mut(&uid).unwrap(), sid, now_ts);
                    if out.is_ok() {
                        if let Some(tp) = active_daily_task.record_progress_push(uid, 46, 1) {
                            client_pushes.push(tp);
                        }
                    }
                    push_res(out, client_pushes)
                }
                "devilCopy.buyAttackTimes" | "devilCopy.buyAtkNum" => {
                    let cnt = req_pos_u32(req, 0, 1, "invalid_buy_num")?;
                    push_res(
                        devil_copy.buy_attack_times(
                            active_players.get_mut(&uid).unwrap(),
                            cnt,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "soaringCopy.getLoginInfo" => Ok(soaring_copy.get_login_info(uid)),
                "soaringCopy.getInfo" => Ok(soaring_copy.get_info(uid)),
                "soaringCopy.getCopy" => {
                    Ok(soaring_copy.get_copy(req_pos_u32(req, 0, 1, "invalid_copy_stage")?))
                }
                "soaringCopy.attack" => soaring_copy.attack(
                    &active_players[&uid],
                    req_pos_u32(req, 0, 1, "invalid_copy_stage")?,
                    copy,
                ),
                "soaringCopy.pass" => {
                    let sid = req_pos_u32(req, 0, 1, "invalid_copy_stage")?;
                    push_res(
                        soaring_copy.pass(active_players.get_mut(&uid).unwrap(), sid, copy, now_ts),
                        client_pushes,
                    )
                }
                "soaringCopy.quickAttack" => {
                    let sid = req_pos_u32(req, 0, 1, "invalid_copy_stage")?;
                    push_res(
                        soaring_copy.quick_attack(
                            active_players.get_mut(&uid).unwrap(),
                            sid,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "soaringCopy.buyAttackTimes" | "soaringCopy.buyAtkNum" => {
                    let cnt = req_pos_u32(req, 0, 1, "invalid_buy_num")?;
                    push_res(
                        soaring_copy.buy_attack_times(
                            active_players.get_mut(&uid).unwrap(),
                            cnt,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }

                // --- Arena (`arena.*`, `timeMachineArena.*`, `tmArena.*`) ---
                rpc::ARENA_ENTER | rpc::ARENA_GET_BASE_DATA | rpc::ARENA_GET_ARENA_INFO => {
                    Ok(active_arena.enter_arena_at(&active_players[&uid], now_ts))
                }
                rpc::ARENA_GET_RANK_LIST => Ok(active_arena.get_rank_list()),
                rpc::ARENA_LEAVE | "tmArena.leaveArena" | "timeMachineArena.leaveArena" => {
                    Ok(DtoValue::map([("ret", DtoValue::from("ok"))]))
                }
                rpc::ARENA_CHALLENGE => {
                    let target_pos = parse_positive_id_arg_or_default(
                        req.args.get(1).or_else(|| req.args.first()),
                        1,
                    );
                    let out = active_arena.challenge(
                        active_players.get_mut(&uid).ok_or("user_not_found")?,
                        target_pos,
                        copy,
                        now_ts,
                    );
                    if out.is_ok() {
                        if let Some(tp) = active_daily_task.record_progress_push(uid, 2, 1) {
                            client_pushes.push(tp);
                        }
                    }
                    out.map(|(ret, sp, pp)| {
                        client_pushes.extend(sp);
                        peer_pushes.extend(pp);
                        ret
                    })
                }
                rpc::ARENA_QUICK_CHALLENGE
                | "tmArena.quickChallenge"
                | rpc::ARENA_SWEEP
                | "tmArena.sweep" => {
                    let is_quick =
                        matches!(m, rpc::ARENA_QUICK_CHALLENGE | "tmArena.quickChallenge");
                    let my_pos = active_arena.ensure_registered(&active_players[&uid]);
                    let a0 = req_id_u32(req, 0, 1);
                    let (target_pos, count) = if is_quick {
                        if req.args.len() >= 3 || (a0 == my_pos && req.args.len() == 2) {
                            (req_id_u32(req, 1, 1), 1u32)
                        } else if req.args.len() == 2 {
                            (a0, req_pos_u32(req, 1, 1, "invalid_sweep_count")?)
                        } else {
                            (a0, 1u32)
                        }
                    } else if a0 == my_pos && req.args.len() >= 2 {
                        (
                            req_id_u32(req, 1, 1),
                            req_pos_u32(req, 2, 5, "invalid_sweep_count")?,
                        )
                    } else {
                        (a0, req_pos_u32(req, 1, 5, "invalid_sweep_count")?)
                    };
                    let out = active_arena.sweep(
                        active_players.get_mut(&uid).ok_or("user_not_found")?,
                        target_pos,
                        count,
                        now_ts,
                    );
                    if let Ok((ref ret, _)) = out {
                        let actual = ret
                            .get("rounds")
                            .and_then(DtoValue::as_array)
                            .and_then(|a| u32::try_from(a.len()).ok())
                            .unwrap_or(1)
                            .max(1);
                        dt(active_daily_task, uid, &[2], actual, client_pushes);
                    }
                    push_res(out, client_pushes)
                }
                rpc::ARENA_BUY_TIMES
                | "arena.buyAtkNum"
                | "arena.buyAddedChallenge"
                | "tmArena.buyChallengeTimes"
                | "tmArena.buyAtkNum"
                | "tmArena.buyAddedChallenge" => {
                    let cnt = req_pos_u32(req, 0, 1, "invalid_buy_num")?;
                    push_res(
                        active_arena.buy_atk_num(
                            active_players.get_mut(&uid).ok_or("user_not_found")?,
                            cnt,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                rpc::ARENA_FETCH_REWARD
                | "arena.receiveRankReward"
                | "arena.sendRankReward"
                | "tmArena.fetchReward"
                | "tmArena.receiveRankReward"
                | "tmArena.sendRankReward" => push_res(
                    active_arena.receive_rank_reward(
                        active_players.get_mut(&uid).ok_or("user_not_found")?,
                        now_ts,
                    ),
                    client_pushes,
                ),
                "arena.refreshPlayerList" | "tmArena.refreshPlayerList" => {
                    Ok(active_arena.refresh_player_list(&active_players[&uid]))
                }
                "arena.clearFightCd" | "tmArena.clearFightCd" => Ok(DtoValue::map([
                    ("ret", DtoValue::from("ok")),
                    ("my_fightCD", DtoValue::from(0u32)),
                ])),
                rpc::ARENA_FETCH_NUM_REWARD | "tmArena.fetchChallengeNumReward" => {
                    let rid = req_pos_u32(req, 0, 1, "invalid_reward_id")?;
                    push_res(
                        active_arena.fetch_challenge_num_reward(
                            active_players.get_mut(&uid).ok_or("user_not_found")?,
                            rid,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "timeMachineArena.getInfo"
                | "timeMachineArena.getArenaInfo"
                | "timeMachineArena.getBaseData"
                | "timeMachineArena.enterArena"
                | "tmArena.getInfo"
                | "tmArena.getArenaInfo"
                | "tmArena.getBaseData"
                | "tmArena.enterArena" => {
                    Ok(active_arena.tm_get_info_with_time(&active_players[&uid], now_ts))
                }
                "timeMachineArena.enter" | "tmArena.enter" => {
                    let _ = active_arena.ensure_registered(&active_players[&uid]);
                    Ok(DtoValue::from("ok"))
                }
                "timeMachineArena.leave" | "tmArena.leave" => Ok(DtoValue::from("ok")),
                "timeMachineArena.match" | "tmArena.match" => {
                    Ok(active_arena.tm_match(&active_players[&uid], false, now_ts))
                }
                "timeMachineArena.refreshMatchPlayer" | "tmArena.refreshMatchPlayer" => {
                    Ok(active_arena.tm_match(&active_players[&uid], true, now_ts))
                }
                "timeMachineArena.attackMatchPlayer" | "tmArena.attackMatchPlayer" => {
                    let target_pid =
                        dto_to_key_string(req.args.get(1).or_else(|| req.args.first()));
                    let mut caller = active_players.remove(&uid).ok_or("user_not_found")?;
                    active_arena.sync_player_snapshot(&caller);
                    let out = active_arena.tm_attack_match_player(
                        &mut caller,
                        &target_pid,
                        active_players,
                        copy,
                        now_ts,
                    );
                    active_players.insert(uid, caller);
                    push_res(out, client_pushes)
                }
                "timeMachineArena.challengeWinner" | "tmArena.challengeWinner" => {
                    let target_pid =
                        dto_to_key_string(req.args.get(1).or_else(|| req.args.first()));
                    let mut caller = active_players.remove(&uid).ok_or("user_not_found")?;
                    active_arena.sync_player_snapshot(&caller);
                    let out = active_arena.tm_challenge_winner(
                        &mut caller,
                        &target_pid,
                        active_players,
                        copy,
                        now_ts,
                    );
                    active_players.insert(uid, caller);
                    if let Ok((ref ret, _)) = out {
                        if ret.get("err").and_then(DtoValue::as_str) == Some("ok") {
                            if let Some(tp) = active_daily_task.record_progress_push(uid, 2, 1) {
                                client_pushes.push(tp);
                            }
                        }
                    }
                    push_res(out, client_pushes)
                }
                "timeMachineArena.getDefendRank" | "tmArena.getDefendRank" => {
                    Ok(active_arena.tm_get_defend_rank(&active_players[&uid], active_players))
                }
                "timeMachineArena.getRankHistory" | "tmArena.getRankHistory" => {
                    Ok(active_arena.tm_get_rank_history(uid, now_ts))
                }
                "timeMachineArena.recRankReward" | "tmArena.recRankReward" => {
                    let day = req_nonneg_u64(req, 0, 0, "invalid_activity_day")?;
                    push_res(
                        active_arena.tm_rec_rank_reward(
                            active_players.get_mut(&uid).ok_or("user_not_found")?,
                            day,
                            now_ts,
                        ),
                        client_pushes,
                    )
                }
                "timeMachineArena.challenge" | "tmArena.challenge" => {
                    let out = active_arena.tm_challenge(
                        active_players.get_mut(&uid).ok_or("user_not_found")?,
                        copy,
                        now_ts,
                    );
                    if out.is_ok() {
                        if let Some(tp) = active_daily_task.record_progress_push(uid, 2, 1) {
                            client_pushes.push(tp);
                        }
                    }
                    push_res(out, client_pushes)
                }
                "timeMachineArena.recTodayReward" | "tmArena.recTodayReward" => push_res(
                    active_arena.tm_rec_today_reward(
                        active_players.get_mut(&uid).ok_or("user_not_found")?,
                        now_ts,
                    ),
                    client_pushes,
                ),
                "timeMachineArena.recChallengeReward" | "tmArena.recChallengeReward" => push_res(
                    active_arena.tm_rec_challenge_reward(
                        active_players.get_mut(&uid).ok_or("user_not_found")?,
                        now_ts,
                    ),
                    client_pushes,
                ),

                _ => return Ok(None),
            };
            ret.map(Some)
        })();
        out.transpose()
    }
}
