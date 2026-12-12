//! Unified event & festival task progress tracker (`#313`/`#317`).
//!
//! Feeds `activity9Years` (`HĐ Khánh Điển -> Nhiệm Vụ Ngày`, 15 tasks), `activity8Years`,
//! `activitySecretEdict`, `activityHunShiXiLianAct`, `activityCounsellorXiLian`,
//! `activityActiveTaskShop`, `activityHeroesTreasure`, `activityWeekly`/`Monthly`/`Beauty`,
//! `activityActiveCelebration`, `activitySaveGoldExchange`, `activityAllServerGift`,
//! `activitytask`, and `activityBattlePass` from live gameplay RPCs in one atomic player write.

use std::collections::BTreeMap;

use gserver_player::{JsonValue as PlayerJson, PlayerProfile, PlayerStore};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use super::DailyTaskCreditCtx;
use crate::rpc_ctx::vmap;

/// Official `activity_9years.db::activity_9years_battlePass_task`: `(id, goal, edict_score)`.
pub const NINE_YEARS_TASKS: [(u32, u32, u64); 15] = [
    (1, 1, 10),
    (2, 5, 15),
    (3, 5, 15),
    (4, 3, 15),
    (5, 3, 10),
    (6, 20, 10),
    (7, 3, 10),
    (8, 3, 10),
    (9, 5, 15),
    (10, 1, 10),
    (11, 1, 10),
    (12, 1, 10),
    (13, 1, 10),
    (14, 5, 10),
    (15, 1, 20),
];

/// Official `activity_eightYears.db::activity_8years_task`: `(id, goal)`.
pub const EIGHT_YEARS_TASKS: [(u32, u32); 15] = [
    (1, 5),
    (2, 5),
    (3, 3),
    (4, 3),
    (5, 20),
    (6, 3),
    (7, 3),
    (8, 5),
    (9, 1),
    (10, 3),
    (11, 1),
    (12, 1),
    (13, 1),
    (14, 5),
    (15, 1),
];

/// Official `activity_secretPass.db::activity_secret_edict_task`: `(id, goal, score)`.
pub const SECRET_EDICT_TASKS: [(u32, u32, u64); 15] = [
    (1, 3, 50),
    (2, 3, 50),
    (3, 3, 50),
    (4, 1, 50),
    (5, 10, 50),
    (6, 3, 50),
    (7, 1, 50),
    (8, 5, 50),
    (9, 1, 50),
    (10, 3, 50),
    (11, 1, 50),
    (12, 1, 50),
    (13, 1, 50),
    (14, 3, 50),
    (15, 1, 200),
];

#[derive(Debug, Clone, Copy)]
enum EventAction {
    NormalCopy(u32),
    EliteCopy(u32),
    HellCopy(u32),
    HeroLvUp(u32),
    SpiritPrey(u32),
    Arena(u32),
    BuyCopper(u32),
    SoulWash(u32),
    CounsellorWash(u32),
    GoldRecruit(u32),
    WorldBoss(u32),
    DevilCopy(u32),
    PassCity(u32),
    TowerPurgatory(u32),
    EquipReinforce(u32),
    DailyTaskScore(u32),
    Recharge(u32),
    SpendExecution(u32),
}

fn first_count_arg(req: &RpcRequest, idx: usize, max_v: u32) -> u32 {
    req.args
        .get(idx)
        .and_then(Value::as_i64)
        .filter(|&n| n > 0)
        .map_or(1, |n| (n as u32).clamp(1, max_v))
}

fn classify_event_actions(norm_method: &str, req: &RpcRequest) -> Vec<EventAction> {
    let mut out = Vec::new();
    match norm_method {
        "copy.attack" | "copy.pass" | "copy.battle" => {
            out.push(EventAction::NormalCopy(1));
            out.push(EventAction::SpendExecution(5));
        }
        "copy.sweep" | "copy.sweepNormal" | "copy.oneKeySweep" | "copy.oneKeySweepCopy" => {
            let n = first_count_arg(req, 1, 20).max(first_count_arg(req, 2, 20));
            out.push(EventAction::NormalCopy(n));
            out.push(EventAction::SpendExecution(5 * n));
        }
        "ecopy.attack" | "ecopy.pass" | "eliteCopy.attack" | "eliteCopy.pass" => {
            out.push(EventAction::EliteCopy(1));
            out.push(EventAction::SpendExecution(10));
        }
        "ecopy.sweep" | "ecopy.oneKeySweep" | "eliteCopy.sweep" => {
            let n = first_count_arg(req, 1, 10);
            out.push(EventAction::EliteCopy(n));
            out.push(EventAction::SpendExecution(10 * n));
        }
        "devilCopy.attack" | "devilCopy.pass" | "devilCopy.sweep" => {
            let n = if norm_method.ends_with("sweep") {
                first_count_arg(req, 1, 10)
            } else {
                1
            };
            out.push(EventAction::DevilCopy(n));
            out.push(EventAction::HellCopy(n));
            out.push(EventAction::SpendExecution(5 * n));
        }
        "dota.attackPurgatory"
        | "dota.passPurgatory"
        | "dota.sweepPurgatory"
        | "purgatory.attack"
        | "purgatory.sweep" => {
            let n = if norm_method.contains("sweep") { 3 } else { 1 };
            out.push(EventAction::TowerPurgatory(n));
            out.push(EventAction::HellCopy(n));
        }
        "hero.upgrade" | "hero.levelUp" | "hero.enforce" | "formation.heroLevelUp" => {
            out.push(EventAction::HeroLvUp(1));
        }
        "spirit.prey" | "spirit.oneKeyPrey" | "spirit.hunt" => {
            let n = if norm_method.contains("oneKey") {
                10
            } else {
                1
            };
            out.push(EventAction::SpiritPrey(n));
        }
        "arena.challenge" | "arena.sweep" | "arena.luckyChallenge" | "arena.attack" => {
            let n = if norm_method.ends_with("sweep") {
                first_count_arg(req, 1, 10)
            } else {
                1
            };
            out.push(EventAction::Arena(n));
        }
        "user.buyCopper" | "buyCoin.buy" | "levy.levy" | "levy.buy" => {
            let n = first_count_arg(req, 0, 10);
            out.push(EventAction::BuyCopper(n));
        }
        "soulStone.wash" | "soulStone.washTen" | "soulStone.refine" | "soulJade.wash"
        | "soulJade.washTen" | "hunshi.wash" => {
            let n = if norm_method.contains("Ten") { 10 } else { 1 };
            out.push(EventAction::SoulWash(n));
        }
        "counsellor.wash" | "counsellor.washTen" | "counsellor.refine" | "counsellor.xilian" => {
            let n = if norm_method.contains("Ten") { 10 } else { 1 };
            out.push(EventAction::CounsellorWash(n));
        }
        "pub.goldRecruit" | "pub.godRecruit" | "pub.redRecruit" | "pub.buyHero"
        | "pub.goldRecruitTen" => {
            out.push(EventAction::GoldRecruit(1));
        }
        "boss.attack" | "worldBoss.attack" | "rebel.attack" | "guildBoss.attack" => {
            out.push(EventAction::WorldBoss(1));
        }
        "passCity.attack" | "passCity.pass" | "passCity.sweep" | "pass.attack" | "pass.pass" => {
            out.push(EventAction::PassCity(1));
        }
        "forge.reinforce"
        | "forge.reinforceOneKey"
        | "forge.armReinforce"
        | "forge.upgradeTreasure"
        | "forge.oneKeyUpgradeTreasure"
        | "forge.upgradeAwake"
        | "forge.oneKeyUpgradeAwake" => {
            let n = if norm_method.contains("OneKey") { 5 } else { 1 };
            out.push(EventAction::EquipReinforce(n));
        }
        "dailytask.receive"
        | "dailytask.receiveTaskReward"
        | "dailytask.fetchReward"
        | "dailytask.receiveScoreReward" => {
            out.push(EventAction::DailyTaskScore(20));
        }
        m if m.starts_with("pay.")
            || m.starts_with("tmPay.")
            || m.ends_with(".instantBuy")
            || m == "voucher.recharge" =>
        {
            out.push(EventAction::Recharge(1));
        }
        _ => {}
    }
    out
}

fn ensure_event_obj(p: &mut PlayerProfile, key: &str) -> BTreeMap<String, PlayerJson> {
    p.event_state
        .get(key)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default()
}

fn j_u64(m: &BTreeMap<String, PlayerJson>, k: &str, def: u64) -> u64 {
    m.get(k)
        .and_then(|v| {
            v.as_u64()
                .or_else(|| v.as_i64().and_then(|n| u64::try_from(n).ok()))
        })
        .unwrap_or(def)
}

fn j_obj(m: &BTreeMap<String, PlayerJson>, k: &str) -> BTreeMap<String, PlayerJson> {
    m.get(k)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default()
}

fn bump_task_cell(
    tasks: &mut BTreeMap<String, PlayerJson>,
    tid: u32,
    delta: u32,
    goal: u32,
) -> Option<u32> {
    if delta == 0 {
        return None;
    }
    let tk = tid.to_string();
    let mut cell = j_obj(tasks, &tk);
    let prev_status = j_u64(&cell, "status", 1);
    let prev_rate = j_u64(&cell, "rate", 0) as u32;
    let new_rate = prev_rate.saturating_add(delta);
    let new_status = if prev_status >= 3 {
        3u32
    } else if new_rate >= goal {
        2u32
    } else {
        1u32
    };
    cell.insert("rate".into(), PlayerJson::from(new_rate));
    cell.insert("status".into(), PlayerJson::from(new_status));
    tasks.insert(tk, PlayerJson::Object(cell));
    Some(new_rate)
}

/// Builds the full 15-task AMF3 map `{ "1": { rate, status }, ..., "15": ... }` for
/// `activity9Years.getInfo.task` (`is_nine_years == true`) or
/// `activitySecretEdict.getInfo.task_info` (`is_nine_years == false`), respecting UTC+7 daily reset.
pub fn build_daily_event_task_map_amf(
    st: &BTreeMap<String, PlayerJson>,
    field: &str,
    is_nine_years: bool,
    now_ts: u64,
) -> Value {
    let today = gserver_player::utc7_day_index(now_ts);
    let same_day = j_u64(st, "task_day_bucket", u64::MAX) == today;
    let saved = if same_day {
        st.get(field).and_then(PlayerJson::as_object)
    } else {
        None
    };
    let mut entries = Vec::with_capacity(15);
    for idx in 0..15usize {
        let (tid, goal) = if is_nine_years {
            (NINE_YEARS_TASKS[idx].0, NINE_YEARS_TASKS[idx].1)
        } else {
            (SECRET_EDICT_TASKS[idx].0, SECRET_EDICT_TASKS[idx].1)
        };
        let tk = tid.to_string();
        let cell = saved
            .and_then(|m| m.get(&tk))
            .and_then(PlayerJson::as_object);
        let mut rate = cell.map_or(0, |c| j_u64(c, "rate", 0)) as u32;
        let saved_status = cell.map_or(1, |c| j_u64(c, "status", 1)) as u32;
        if is_nine_years && tid == 1 && rate == 0 {
            rate = 1;
        }
        let status = if saved_status >= 3 {
            3
        } else if rate >= goal {
            2
        } else {
            1
        };
        entries.push((tk, vmap!("rate" => rate as i32, "status" => status as i32)));
    }
    Value::map(entries)
}

/// Claims either one explicit `activity9Years` task (`explicit_rid = Some(id)`) or all completed
/// tasks (`explicit_rid = None`, authentic 0-arg 1-key claim-ALL) and adds authentic `edict_score`.
pub fn claim_nine_years_task_reward(
    st: &mut BTreeMap<String, PlayerJson>,
    sub: &mut BTreeMap<String, PlayerJson>,
    explicit_rid: Option<u32>,
    now_ts: u64,
) -> Result<(), gserver_player::PlayerError> {
    let today = gserver_player::utc7_day_index(now_ts);
    if j_u64(st, "task_day_bucket", u64::MAX) != today {
        sub.clear();
        st.insert("task_day_bucket".into(), PlayerJson::from(today));
    }
    if !sub.contains_key("1") {
        sub.insert(
            "1".into(),
            PlayerJson::Object(BTreeMap::from([
                ("rate".into(), PlayerJson::from(1u32)),
                ("status".into(), PlayerJson::from(2u32)),
            ])),
        );
    }
    let mut score_gain = 0u64;
    if let Some(tid) = explicit_rid {
        let tk = tid.to_string();
        let mut cell = j_obj(sub, &tk);
        if j_u64(&cell, "status", 0) >= 3 {
            return Err(gserver_player::PlayerError::InvalidParameter(
                "already_claimed".into(),
            ));
        }
        let (goal, pts) = NINE_YEARS_TASKS
            .iter()
            .find(|&&(id, _, _)| id == tid)
            .map_or((1, 10), |&(_, g, s)| (g, s));
        let cur_rate = j_u64(&cell, "rate", 0).max(u64::from(goal));
        cell.insert("rate".into(), PlayerJson::from(cur_rate));
        cell.insert("status".into(), PlayerJson::from(3u32));
        sub.insert(tk, PlayerJson::Object(cell));
        score_gain = pts;
    } else {
        for &(tid, goal, pts) in &NINE_YEARS_TASKS {
            let tk = tid.to_string();
            let mut cell = j_obj(sub, &tk);
            let status = j_u64(&cell, "status", 1);
            let rate = j_u64(&cell, "rate", 0) as u32;
            if status < 3 && (status == 2 || rate >= goal) {
                cell.insert("rate".into(), PlayerJson::from(rate.max(goal)));
                cell.insert("status".into(), PlayerJson::from(3u32));
                sub.insert(tk, PlayerJson::Object(cell));
                score_gain = score_gain.saturating_add(pts);
            }
        }
        if score_gain == 0 {
            return Err(gserver_player::PlayerError::InvalidParameter(
                "already_claimed".into(),
            ));
        }
    }
    st.insert(
        "edict_score".into(),
        PlayerJson::from(j_u64(st, "edict_score", 0).saturating_add(score_gain)),
    );
    Ok(())
}

/// Updates ALL active event/festival task trackers in one `store.mutate_player` call and emits
/// live update pushes (`activity9Years.updateTask`, `activitySecretEdict.updateTask`,
/// `re.activityHeroesTreasure.completeTask`).
pub fn apply_event_task_credits(
    store: &mut PlayerStore,
    ctx: &DailyTaskCreditCtx<'_>,
    out_pushes: &mut Vec<S2cEnvelope>,
) {
    let actions = classify_event_actions(ctx.norm_method, ctx.req);
    if actions.is_empty() {
        return;
    }
    let today = gserver_player::utc7_day_index(ctx.now_ts);
    let now_i64 = ctx.now_ts as i64;
    let mut nine_years_changed: Vec<(u32, u32)> = Vec::new();
    let mut secret_edict_changed = false;
    let mut heroes_treasure_changed: Vec<(u32, u32)> = Vec::new();

    let _ = store.mutate_player(ctx.uid, ctx.now_ts, |p| {
        // 1. activity9Years (`act_nine_years.task["1".."15"]`)
        let mut ny = ensure_event_obj(p, "act_nine_years");
        let mut ny_tasks = if j_u64(&ny, "task_day_bucket", u64::MAX) == today {
            j_obj(&ny, "task")
        } else {
            BTreeMap::new()
        };
        ny.insert("task_day_bucket".into(), PlayerJson::from(today));
        if !ny_tasks.contains_key("1") {
            let _ = bump_task_cell(&mut ny_tasks, 1, 1, 1);
        }

        // 2. activity8Years (`eight_years.task_progress["1".."15"]`)
        let mut ey = ensure_event_obj(p, "eight_years");
        let mut ey_prog = if j_u64(&ey, "task_day_bucket", u64::MAX) == today {
            j_obj(&ey, "task_progress")
        } else {
            BTreeMap::new()
        };
        ey.insert("task_day_bucket".into(), PlayerJson::from(today));

        // 3. activitySecretEdict (`act_secret_edict.task_info["1".."15"]`)
        let mut se = ensure_event_obj(p, "act_secret_edict");
        let mut se_tasks = if j_u64(&se, "task_day_bucket", u64::MAX) == today {
            j_obj(&se, "task_info")
        } else {
            BTreeMap::new()
        };
        se.insert("task_day_bucket".into(), PlayerJson::from(today));

        // 4. Sibling task buckets
        let mut hunshi = ensure_event_obj(p, "act_hunshi_xilian");
        let mut counsellor = ensure_event_obj(p, "act_counsellor_xilian");
        let mut ats = ensure_event_obj(p, "active_task_shop");
        if j_u64(&ats, "day_bucket", u64::MAX) != today {
            ats.insert("day_bucket".into(), PlayerJson::from(today));
            ats.insert("daily_execution".into(), PlayerJson::from(0u32));
            ats.insert("active_point".into(), PlayerJson::from(0u32));
        }
        let mut ht = ensure_event_obj(p, "act_heroes_treasure");
        let mut ht_tasks = j_obj(&ht, "task");
        let mut wk = ensure_event_obj(p, "act_weekly");
        let mut ac = ensure_event_obj(p, "act_active_celebration");
        let mut sge = ensure_event_obj(p, "act_save_gold_exchange");
        if j_u64(&sge, "task_day_bucket", u64::MAX) != today {
            sge.insert("task_day_bucket".into(), PlayerJson::from(today));
            sge.insert("task".into(), PlayerJson::empty_object());
        }
        let mut sge_tasks = j_obj(&sge, "task");
        let mut rot = ensure_event_obj(p, "rotating_event_state");
        let mut at_counts = j_obj(&rot, "activitytask_counts");
        let mut bp = ensure_event_obj(p, "battle_pass");

        let mut ny_dirty = false;
        let mut ey_dirty = false;
        let mut se_dirty = false;
        let mut hunshi_dirty = false;
        let mut counsellor_dirty = false;
        let mut ats_dirty = false;
        let mut ht_dirty = false;
        let mut pass_dirty = false;
        let mut ac_dirty = false;
        let mut sge_dirty = false;
        let mut rot_dirty = false;
        let mut bp_dirty = false;

        for &act in &actions {
            let (ny_id, ey_id, ht_id, at_type, n): (
                Option<u32>,
                Option<u32>,
                Option<u32>,
                Option<u32>,
                u32,
            ) = match act {
                EventAction::NormalCopy(n) => (Some(2), Some(1), Some(1), Some(1), n),
                EventAction::EliteCopy(n) => (Some(3), Some(2), Some(2), None, n),
                EventAction::HellCopy(n) => (Some(4), Some(3), None, None, n),
                EventAction::HeroLvUp(n) => (Some(5), Some(4), Some(3), None, n),
                EventAction::SpiritPrey(n) => (Some(6), Some(5), Some(4), None, n),
                EventAction::Arena(n) => (Some(7), Some(6), Some(5), Some(3), n),
                EventAction::BuyCopper(n) => (Some(8), Some(7), None, None, n),
                EventAction::SoulWash(n) => (Some(9), Some(8), None, None, n),
                EventAction::GoldRecruit(n) => (Some(10), Some(9), Some(6), None, n),
                EventAction::WorldBoss(n) => (None, Some(10), None, Some(6), n),
                EventAction::DevilCopy(n) => (Some(11), Some(11), None, None, n),
                EventAction::PassCity(n) => (Some(12), Some(12), None, None, n),
                EventAction::TowerPurgatory(n) => (Some(13), Some(13), None, None, n),
                EventAction::EquipReinforce(n) => (Some(14), Some(14), Some(7), None, n),
                EventAction::Recharge(n) => (Some(15), Some(15), Some(8), None, n),
                EventAction::CounsellorWash(n) => (None, None, None, None, n),
                EventAction::DailyTaskScore(n) => (None, None, None, None, n),
                EventAction::SpendExecution(n) => (None, None, None, None, n),
            };

            if let Some(tid) = ny_id {
                let goal = NINE_YEARS_TASKS[(tid - 1) as usize].1;
                if let Some(nr) = bump_task_cell(&mut ny_tasks, tid, n, goal) {
                    nine_years_changed.push((tid, nr));
                    ny_dirty = true;
                }
                let k = tid.to_string();
                let cur = j_u64(&sge_tasks, &k, 0);
                sge_tasks.insert(k, PlayerJson::from(cur.saturating_add(u64::from(n))));
                sge_dirty = true;
            }
            if let Some(tid) = ey_id {
                let tk = tid.to_string();
                let prev = j_u64(&ey_prog, &tk, 0);
                ey_prog.insert(tk, PlayerJson::from(prev.saturating_add(u64::from(n))));
                ey_dirty = true;

                let se_goal = SECRET_EDICT_TASKS[(tid - 1) as usize].1;
                if bump_task_cell(&mut se_tasks, tid, n, se_goal).is_some() {
                    secret_edict_changed = true;
                    se_dirty = true;
                }
            }
            if let Some(tid) = ht_id {
                let tk = tid.to_string();
                let nr = (j_u64(&ht_tasks, &tk, 0) as u32).saturating_add(n);
                ht_tasks.insert(tk, PlayerJson::from(nr));
                heroes_treasure_changed.push((tid, nr));
                ht_dirty = true;
            }
            if let Some(t) = at_type {
                let tk = t.to_string();
                let cur = j_u64(&at_counts, &tk, 0);
                at_counts.insert(tk, PlayerJson::from(cur.saturating_add(u64::from(n))));
                rot_dirty = true;
            }

            match act {
                EventAction::SoulWash(n) => {
                    let mut tl = j_obj(&hunshi, "task_list");
                    for &(tid, goal) in &[(1u32, 50u32), (2, 50), (3, 3), (4, 3)] {
                        let _ = bump_task_cell(&mut tl, tid, n, goal);
                    }
                    hunshi.insert("task_list".into(), PlayerJson::Object(tl));
                    hunshi_dirty = true;
                }
                EventAction::CounsellorWash(n) => {
                    let mut tl = j_obj(&counsellor, "task_list");
                    for &(tid, goal) in &[(1u32, 5u32), (2, 10), (3, 10), (4, 10)] {
                        let _ = bump_task_cell(&mut tl, tid, n, goal);
                    }
                    counsellor.insert("task_list".into(), PlayerJson::Object(tl));
                    counsellor_dirty = true;
                }
                EventAction::SpendExecution(n) => {
                    let cur = j_u64(&ats, "daily_execution", 0);
                    ats.insert(
                        "daily_execution".into(),
                        PlayerJson::from(cur.saturating_add(u64::from(n))),
                    );
                    ats_dirty = true;
                }
                EventAction::DailyTaskScore(n) => {
                    let add = u64::from(n);
                    ats.insert(
                        "active_point".into(),
                        PlayerJson::from(j_u64(&ats, "active_point", 0).saturating_add(add)),
                    );
                    ats_dirty = true;
                    ac.insert(
                        "activePoint".into(),
                        PlayerJson::from(j_u64(&ac, "activePoint", 0).saturating_add(add)),
                    );
                    ac_dirty = true;
                    wk.insert(
                        "daily_task_finish".into(),
                        PlayerJson::from(j_u64(&wk, "daily_task_finish", 0).saturating_add(1)),
                    );
                    pass_dirty = true;
                    bp.insert(
                        "pass_score".into(),
                        PlayerJson::from(j_u64(&bp, "pass_score", 0).saturating_add(add)),
                    );
                    bp_dirty = true;
                }
                _ => {}
            }
        }

        for (dirty, key, map) in [
            (ny_dirty, "act_nine_years", {
                if ny_dirty {
                    ny.insert("task".into(), PlayerJson::Object(ny_tasks));
                }
                ny
            }),
            (ey_dirty, "eight_years", {
                if ey_dirty {
                    ey.insert("task_progress".into(), PlayerJson::Object(ey_prog));
                }
                ey
            }),
            (se_dirty, "act_secret_edict", {
                if se_dirty {
                    se.insert("task_info".into(), PlayerJson::Object(se_tasks));
                }
                se
            }),
            (hunshi_dirty, "act_hunshi_xilian", hunshi),
            (counsellor_dirty, "act_counsellor_xilian", counsellor),
            (ats_dirty, "active_task_shop", ats),
            (ht_dirty, "act_heroes_treasure", {
                if ht_dirty {
                    ht.insert("task".into(), PlayerJson::Object(ht_tasks));
                }
                ht
            }),
            (pass_dirty, "act_weekly", wk),
            (ac_dirty, "act_active_celebration", ac),
            (sge_dirty, "act_save_gold_exchange", {
                if sge_dirty {
                    sge.insert("task".into(), PlayerJson::Object(sge_tasks));
                }
                sge
            }),
            (rot_dirty, "rotating_event_state", {
                if rot_dirty {
                    rot.insert("activitytask_counts".into(), PlayerJson::Object(at_counts));
                }
                rot
            }),
            (bp_dirty, "battle_pass", bp),
        ] {
            if dirty {
                p.event_state.insert(key.into(), PlayerJson::Object(map));
            }
        }
        Ok(())
    });

    if !nine_years_changed.is_empty() {
        let task_map = Value::map(
            nine_years_changed
                .into_iter()
                .map(|(tid, nr)| (tid.to_string(), Value::Int(nr as i32))),
        );
        out_pushes.push(
            S2cEnvelope::push("activity9Years.updateTask", vmap!("task" => task_map))
                .with_time(now_i64),
        );
    }
    if secret_edict_changed {
        out_pushes.push(
            S2cEnvelope::push("activitySecretEdict.updateTask", vmap!("ret" => "ok"))
                .with_time(now_i64),
        );
    }
    for (tid, nr) in heroes_treasure_changed {
        out_pushes.push(
            S2cEnvelope::push(
                "re.activityHeroesTreasure.completeTask",
                vmap!("id" => tid as i32, "num" => nr as i32),
            )
            .with_time(now_i64),
        );
    }
}
