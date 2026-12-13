//! Thiên Mệnh (`destiny.addNode`, `destiny.oneKeyAddNode`, `newDestiny.addNode`,
//! `newDestiny.oneKeyAddNode`) using authentic `destiny.db:destiny` and
//! `timeMachine_destiny.db:timeMachine_destiny` node graphs (`1002 -> 1004 -> 2002 -> ...`).

use super::*;

fn apply_authentic_node(
    p: &mut PlayerProfile,
    node: &gserver_data::AuthenticDestinyNode,
    is_tm_destiny: bool,
    now_ts: u64,
    delta: &mut BagDelta,
) -> Result<(), PlayerError> {
    if node.cost_item_tid > 0
        && node.cost_item_qty > 0
        && p.inventory.count_by_template(node.cost_item_tid) < u64::from(node.cost_item_qty)
    {
        return Err(PlayerError::InvalidParameter(
            "not_enough_destiny_item".into(),
        ));
    }
    if node.cost_destiny_star > 0 && p.destiny_star < node.cost_destiny_star {
        return Err(PlayerError::InvalidParameter(
            "not_enough_destiny_star".into(),
        ));
    }
    if node.cost_item_tid > 0 && node.cost_item_qty > 0 {
        let (_, d) =
            p.remove_item_by_template_with_delta(node.cost_item_tid, node.cost_item_qty)?;
        delta.merge(d);
    }
    if node.cost_destiny_star > 0 {
        p.destiny_star -= node.cost_destiny_star;
    }
    for rw in &node.rewards {
        if rw.rtype == 4 && rw.id > 0 && rw.qty > 0 {
            let (_, d) = p.add_item_with_delta(rw.id, rw.qty as u32, now_ts)?;
            delta.merge(d);
        } else if let Some(ct) = CurrencyType::from_price_type(rw.rtype) {
            p.grant_currency(ct, rw.qty, now_ts);
        }
    }
    let is_female = p.utid.is_multiple_of(2);
    let new_htid = node.change_hero_for(is_tm_destiny, is_female);
    if new_htid > 0 && new_htid > p.utid {
        p.utid = new_htid;
        if let Some(ph) = p.heroes.get_mut(&p.protagonist_hid) {
            ph.htid = new_htid;
        }
    }
    p.destiny = node.id;
    Ok(())
}

fn apply_legacy_small_destiny(
    p: &mut PlayerProfile,
    req_node: i32,
    is_one_key: bool,
    now_ts: u64,
    delta: &mut BagDelta,
) -> Result<(), PlayerError> {
    let cur = p.destiny.max(0);
    let target = if is_one_key {
        if req_node > cur {
            req_node.min(cur.saturating_add(10))
        } else {
            cur.saturating_add(5)
        }
    } else if req_node > cur {
        req_node
    } else {
        cur.saturating_add(1)
    };
    let want_steps = (target - cur).max(1) as u32;
    let mut lit = 0u32;
    for _ in 0..want_steps {
        if p.destiny_star >= 1 {
            p.destiny_star -= 1;
            lit += 1;
        } else if p.inventory.count_by_template(10_015) >= 1 {
            delta.merge(p.remove_item_by_template_with_delta(10_015, 1)?.1);
            lit += 1;
        } else {
            break;
        }
    }
    if lit == 0 {
        return Err(PlayerError::InvalidParameter(
            "not_enough_destiny_star".into(),
        ));
    }
    p.destiny = cur.saturating_add(lit as i32);
    p.grant_currency(CurrencyType::Copper, u64::from(lit) * 10_000, now_ts);
    p.grant_currency(CurrencyType::Gold, u64::from(lit) * 10, now_ts);
    let tier_idx = if p.destiny >= 48 {
        3usize
    } else if p.destiny >= 24 {
        2
    } else if p.destiny >= 12 {
        1
    } else {
        0
    };
    if tier_idx > 0 {
        if let Some(proto) = gserver_data::PROTAGONISTS
            .iter()
            .find(|pr| pr.quality_htids.contains(&p.utid))
        {
            let cur_idx = proto
                .quality_htids
                .iter()
                .position(|&id| id == p.utid)
                .unwrap_or(0);
            if tier_idx > cur_idx {
                if let Some(&new_htid) = proto.quality_htids.get(tier_idx) {
                    p.utid = new_htid;
                    if let Some(ph) = p.heroes.get_mut(&p.protagonist_hid) {
                        ph.htid = new_htid;
                    }
                }
            }
        }
    }
    Ok(())
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    if !matches!(
        m,
        "destiny.addNode"
            | "destiny.oneKeyAddNode"
            | "newDestiny.addNode"
            | "newDestiny.oneKeyAddNode"
    ) {
        return None;
    }
    let req_node = arg_i64(req, 0).unwrap_or(0).max(0) as i32;
    let is_one_key = matches!(m, "destiny.oneKeyAddNode" | "newDestiny.oneKeyAddNode");
    let is_tm_destiny = ctx.is_tm || m.starts_with("newDestiny.");
    let now_ts = ctx.now_ts;

    ctx.mutate_sync(
        |p| {
            let mut delta = BagDelta::new();
            let cur = p.destiny.max(0);
            let use_legacy =
                (cur > 0 && cur < 1000 && gserver_data::authentic_destiny_node(cur).is_none())
                    || (cur == 0
                        && req_node > 0
                        && req_node < 1000
                        && gserver_data::authentic_destiny_node(req_node).is_none());

            if use_legacy {
                apply_legacy_small_destiny(p, req_node, is_one_key, now_ts, &mut delta)?;
            } else {
                let expected = gserver_data::authentic_destiny_next_node(cur, is_tm_destiny)
                    .ok_or_else(|| PlayerError::InvalidParameter("destiny_max_level".into()))?;
                let start_node = if req_node == 0 {
                    expected
                } else {
                    let requested =
                        gserver_data::authentic_destiny_node(req_node).ok_or_else(|| {
                            PlayerError::InvalidParameter("invalid_destiny_node".into())
                        })?;
                    if cur >= requested.id {
                        return Err(PlayerError::InvalidParameter("destiny_already_lit".into()));
                    }
                    if requested.id != expected.id {
                        return Err(PlayerError::InvalidParameter(
                            "destiny_prereq_not_met".into(),
                        ));
                    }
                    requested
                };

                apply_authentic_node(p, start_node, is_tm_destiny, now_ts, &mut delta)?;
                if is_one_key {
                    let mut cur_node = start_node;
                    for _ in 0..500 {
                        let next_id = cur_node.back_id(is_tm_destiny);
                        if next_id <= 0 {
                            break;
                        }
                        let Some(next_node) = gserver_data::authentic_destiny_node(next_id) else {
                            break;
                        };
                        if apply_authentic_node(p, next_node, is_tm_destiny, now_ts, &mut delta)
                            .is_err()
                        {
                            break;
                        }
                        cur_node = next_node;
                    }
                }
            }
            p.recalculate_fight_force();
            Ok((delta, (p.destiny, p.destiny_star)))
        },
        |_, (dest, star)| {
            if is_one_key {
                Value::Int(dest)
            } else {
                vmap!("ret" => "ok", "destiny" => dest, "destiny_star" => star as i32)
            }
        },
    )
}
