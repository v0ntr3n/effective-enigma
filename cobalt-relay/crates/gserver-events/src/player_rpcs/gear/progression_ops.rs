//! Authentic DB-backed progression helpers for TopAnimal, Brochure, BrochureStrategy,
//! SoulStone, SoulJade, YanWu, and SoulSkill RPC handlers.

use gserver_player::{BagDelta, CurrencyType, JsonValue as PlayerJson, PlayerError, PlayerProfile};

use super::helpers::{mutate_item_anywhere, va_u32_p};
use crate::rpc_ctx::resolve_bag_gid;

pub(super) fn advance_item_db_step(
    p: &mut PlayerProfile,
    item_id: u64,
    kind: &str,
    va_field: &str,
    default_cap: u32,
    max_steps: u32,
    now_ts: u64,
) -> Result<(u32, u32, BagDelta), PlayerError> {
    let snap = p.peek_item_anywhere(item_id).map(|(it, _)| it)?;
    let cur_lv = if va_field == "upgrade_level" {
        va_u32_p(&snap, "upgrade_level", 0).max(va_u32_p(&snap, "reinforce_level", 0))
    } else if va_field == "reinforce_level" {
        va_u32_p(&snap, "reinforce_level", 0)
    } else {
        va_u32_p(&snap, va_field, 0)
    };
    let db = gserver_data::progression_costs::progression_costs_db();
    let sched = db.schedule(false, kind, snap.item_template_id);
    let max_lv = sched.map_or(default_cap, |(m, _)| m.max_step.max(1));
    let next_tid = sched.and_then(|(m, _)| (m.next_tid > 0).then_some(m.next_tid));
    if cur_lv >= max_lv && next_tid.is_none() {
        return Err(PlayerError::InvalidParameter("item_max_level".into()));
    }
    let mut delta = BagDelta::new();
    let mut steps_done = 0u32;
    let limit = max_steps.clamp(1, 20);
    for s in 0..limit {
        let step_idx = cur_lv.saturating_add(s);
        if step_idx >= max_lv && next_tid.is_none() {
            break;
        }
        let step_cost = sched
            .and_then(|(_, st)| st.get(step_idx as usize))
            .cloned()
            .unwrap_or_else(|| gserver_data::progression_costs::ProgressionStep {
                items: Vec::new(),
                copper: 5_000,
                gold: 0,
                extra: Vec::new(),
            });
        match p.consume_progression_step(&step_cost, Some(item_id), 0, now_ts) {
            Ok(d) => {
                delta.merge(d);
                steps_done += 1;
            }
            Err(e) if steps_done == 0 => return Err(e),
            Err(_) => break,
        }
        if cur_lv.saturating_add(steps_done) >= max_lv {
            break;
        }
    }
    if steps_done == 0 {
        return Err(PlayerError::InvalidParameter("item_max_level".into()));
    }
    let ((out_lv, out_exp), d_item) = mutate_item_anywhere(p, item_id, |it| {
        let next = cur_lv.saturating_add(steps_done);
        if kind == "yanwu_progress" && next >= max_lv {
            if let Some(nt) = next_tid {
                it.item_template_id = nt;
                it.va_item_text
                    .insert("progress_level".into(), PlayerJson::from(0u32));
                return (0u32, 0u32);
            }
        }
        let clamped = next.min(max_lv);
        it.va_item_text
            .insert(va_field.into(), PlayerJson::from(clamped));
        if va_field == "upgrade_level" || va_field == "reinforce_level" {
            let next_exp =
                va_u32_p(it, "reinforce_exp", 0).saturating_add(steps_done.saturating_mul(100));
            it.va_item_text
                .insert("reinforce_level".into(), PlayerJson::from(clamped));
            it.va_item_text
                .insert("reinforce_exp".into(), PlayerJson::from(next_exp));
            (clamped, next_exp)
        } else {
            (clamped, 0u32)
        }
    })?;
    delta.merge(d_item);
    Ok((out_lv, out_exp, delta))
}

pub(super) fn upgrade_brochure_strategy_db(
    p: &mut PlayerProfile,
    is_upgrade: bool,
    is_one_key: bool,
    idx: u32,
    now_ts: u64,
) -> Result<u32, PlayerError> {
    let cfg = gserver_data::progression_costs::progression_costs_db().brochure_strategy();
    let mut st = p
        .va_config
        .get("brochure_strategy")
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default();
    let lv = st
        .get("brochure_strategy_level")
        .and_then(PlayerJson::as_u64)
        .unwrap_or(1)
        .max(1) as u32;
    let out_val = if is_upgrade {
        if lv >= cfg.upgrade_limit {
            return Err(PlayerError::InvalidParameter("strategy_max_level".into()));
        }
        let cost = u64::from(
            cfg.upgrade_cost
                .get(lv.saturating_sub(1) as usize)
                .copied()
                .unwrap_or(150),
        );
        p.consume_currency(CurrencyType::Strategy, cost, now_ts)?;
        let next_lv = lv.saturating_add(1).min(cfg.upgrade_limit);
        st.insert("brochure_strategy_level".into(), PlayerJson::from(next_lv));
        st.insert("va_brochure_strategy".into(), PlayerJson::empty_object());
        next_lv
    } else {
        let mut map = st
            .get("va_brochure_strategy")
            .and_then(PlayerJson::as_object)
            .cloned()
            .unwrap_or_default();
        let slot_i = (idx as usize).min(4);
        let add_per = cfg.strengthen_add[slot_i].max(1);
        let max_v = cfg
            .strengthen_max_value
            .get(lv.saturating_sub(1) as usize)
            .or_else(|| cfg.strengthen_max_value.last())
            .map_or(500, |row| row[slot_i])
            .max(add_per);
        let cur = map
            .get(&idx.to_string())
            .and_then(PlayerJson::as_u64)
            .unwrap_or(0) as u32;
        if cur >= max_v {
            return Err(PlayerError::InvalidParameter("strategy_max_evolve".into()));
        }
        let rem_steps = max_v.saturating_sub(cur).div_ceil(add_per).max(1);
        let cost_per = u64::from(cfg.strengthen_cost.max(1));
        let steps = if is_one_key {
            let afford = (p.currency(CurrencyType::Strategy) / cost_per) as u32;
            rem_steps.min(afford).max(1)
        } else {
            1
        };
        p.consume_currency(CurrencyType::Strategy, u64::from(steps) * cost_per, now_ts)?;
        let next_val = cur.saturating_add(steps.saturating_mul(add_per)).min(max_v);
        map.insert(idx.to_string(), PlayerJson::from(next_val));
        st.insert("va_brochure_strategy".into(), PlayerJson::Object(map));
        next_val
    };
    p.va_config
        .insert("brochure_strategy".into(), PlayerJson::Object(st));
    p.recalculate_fight_force();
    Ok(out_val)
}

pub(super) fn upgrade_soul_gift_db(
    p: &mut PlayerProfile,
    is_jade: bool,
    now_ts: u64,
) -> Result<(BagDelta, u32), PlayerError> {
    let (va_key, kind) = if is_jade {
        ("soul_jade_qi_gift_level", "souljade_gift")
    } else {
        ("soul_power_gift_level", "soulstone_gift")
    };
    let cur_lv = p
        .va_config
        .get(va_key)
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0) as u32;
    let db = gserver_data::progression_costs::progression_costs_db();
    let (max_lv, step_cost) = if let Some((meta, step)) = db.step(false, kind, 0, cur_lv) {
        (meta.max_step, step.clone())
    } else {
        return Err(PlayerError::InvalidParameter("qi_gift_max".into()));
    };
    if cur_lv >= max_lv {
        return Err(PlayerError::InvalidParameter("qi_gift_max".into()));
    }
    let delta = p.consume_progression_step(&step_cost, None, 0, now_ts)?;
    let next_lv = cur_lv.saturating_add(1).min(max_lv);
    p.va_config.insert(va_key.into(), PlayerJson::from(next_lv));
    p.recalculate_fight_force();
    Ok((delta, next_lv))
}

pub(super) fn consume_soul_wash_cost(
    p: &mut PlayerProfile,
    item_id: u64,
    now_ts: u64,
) -> Result<BagDelta, PlayerError> {
    let snap = p.peek_item_anywhere(item_id).map(|(it, _)| it)?;
    let locked_cnt = snap
        .va_item_text
        .get("lock_attr")
        .and_then(PlayerJson::as_object)
        .map_or(0u32, |o| o.len() as u32);
    let mut items = vec![(19_135u32, 30u32)];
    if locked_cnt > 0 {
        items.push((19_136u32, locked_cnt));
    }
    let step = gserver_data::progression_costs::ProgressionStep {
        items,
        copper: 0,
        gold: 0,
        extra: Vec::new(),
    };
    p.consume_progression_step(&step, Some(item_id), 0, now_ts)
}

pub(super) fn handle_soul_skill_upgrade_awake(
    p: &mut PlayerProfile,
    item_id: u64,
    is_awake: bool,
    mat_ids: &[u64],
    now_ts: u64,
) -> Result<BagDelta, PlayerError> {
    let mut delta = BagDelta::new();
    p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
    for &mid in mat_ids {
        if mid == item_id {
            continue;
        }
        if let Some(gid) = resolve_bag_gid(p, mid) {
            delta.merge(p.remove_item_by_gid_with_delta(gid, 1)?.1);
        }
    }
    let (_, d) = mutate_item_anywhere(p, item_id, |it| {
        if is_awake {
            let next = va_u32_p(it, "awake_level", 0).saturating_add(1).min(50);
            it.va_item_text
                .insert("awake_level".into(), PlayerJson::from(next));
        } else {
            let next = va_u32_p(it, "progress_level", 0).saturating_add(1).min(15);
            it.va_item_text
                .insert("progress_level".into(), PlayerJson::from(next));
        }
    })?;
    delta.merge(d);
    Ok(delta)
}
