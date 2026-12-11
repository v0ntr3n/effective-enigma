use crate::player_rpcs::quality_tier::{decompose_kind_for_method, reborn_kind_for_method};
use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::player_json_to_amf3;
use gserver_player::{JsonValue as PlayerJson, RefineryOutcome};
use gserver_protocol::{RpcRequest, Value};

pub(crate) fn handle_refinery_decompose_or_reborn(
    ctx: &mut RpcCtx<'_>,
    req: &RpcRequest,
    m: &str,
) -> RpcResult {
    let uid = ctx.uid;
    let now_ts = ctx.now_ts;
    if let Some((decomp_kind, preview_only, ret_triplets)) = decompose_kind_for_method(m) {
        let is_soul_skill = matches!(m, "soulSkill.refinery" | "refinery.refinerySoulSkill");
        let soul_skill_preview =
            is_soul_skill && arg_val(req, 1).and_then(Value::as_i64) == Some(0);
        let effective_preview = preview_only || soul_skill_preview;
        let target_ids = if matches!(m, "refinery.resolveSpirit" | "refinery.refineryGodArm") {
            let mut ids = Vec::new();
            if let Some(Value::Object(map)) = arg_val(req, 0) {
                for (k, _) in map.iter() {
                    if let Ok(id) = k.parse::<u64>() {
                        if id > 0 {
                            ids.push(id);
                        }
                    }
                }
            }
            if ids.is_empty() {
                parse_target_id_list(req)
            } else {
                ids
            }
        } else if is_soul_skill {
            let mut ids = Vec::new();
            if let Some(first) = arg_val(req, 0) {
                collect_u64_ids_from_value(first, &mut ids);
            }
            ids
        } else {
            parse_target_id_list(req)
        };
        if target_ids.is_empty() {
            return rpc_err("empty_refinery_targets");
        }
        let make_ret = |o: &RefineryOutcome| {
            if !effective_preview && !ret_triplets && m != "refinery.refineryYanWu" {
                Value::String("ok".into())
            } else {
                player_json_to_amf3(if ret_triplets {
                    &o.reward_triplets
                } else {
                    &o.reward_dict
                })
            }
        };
        if effective_preview {
            let Some(mut cloned) = ctx.store.get_player(uid).cloned() else {
                return rpc_err("player_missing");
            };
            return match cloned.refinery_decompose(decomp_kind, &target_ids, true, now_ts) {
                Ok(out) => rpc_ok(make_ret(&out)),
                Err(e) => rpc_err(map_player_err(e)),
            };
        }
        return ctx.mutate_sync(
            |p| {
                let out = p.refinery_decompose(decomp_kind, &target_ids, false, now_ts)?;
                let ret = make_ret(&out);
                Ok((out.bag_deltas, ret))
            },
            |_, ret| ret,
        );
    }

    if let Some((reborn_kind, preview_only, ret_triplets)) = reborn_kind_for_method(m) {
        let is_soul_skill = matches!(m, "soulSkill.reborn" | "refinery.rebornSoulSkill");
        let soul_skill_preview =
            is_soul_skill && arg_val(req, 1).and_then(Value::as_i64) == Some(0);
        let effective_preview = preview_only || soul_skill_preview;
        let target_ids = if is_soul_skill {
            let mut ids = Vec::new();
            if let Some(first) = arg_val(req, 0) {
                collect_u64_ids_from_value(first, &mut ids);
            }
            ids
        } else {
            parse_target_id_list(req)
        };
        let Some(&target_id) = target_ids.first() else {
            return rpc_err("invalid_reborn_target");
        };
        let keep_destiny = if is_soul_skill {
            None
        } else {
            req.args.get(1).and_then(|v| match v {
                Value::Bool(b) => Some(*b),
                _ => v.as_i64().map(|n| n != 0),
            })
        };
        let returns_dict_on_exec = matches!(m, "dress.rebornDress" | "refinery.rebornDress");
        let make_ret = |o: &RefineryOutcome| {
            if !effective_preview && !ret_triplets && !returns_dict_on_exec {
                Value::String("ok".into())
            } else {
                player_json_to_amf3(if ret_triplets {
                    &o.reward_triplets
                } else {
                    &o.reward_dict
                })
            }
        };
        if effective_preview {
            let Some(mut cloned) = ctx.store.get_player(uid).cloned() else {
                return rpc_err("player_missing");
            };
            return match cloned.refinery_reborn(reborn_kind, target_id, keep_destiny, true, now_ts)
            {
                Ok(out) => rpc_ok(make_ret(&out)),
                Err(e) => rpc_err(map_player_err(e)),
            };
        }
        return ctx.mutate_sync(
            |p| {
                let mut first_out =
                    p.refinery_reborn(reborn_kind, target_id, keep_destiny, false, now_ts)?;
                for &extra_id in target_ids.iter().skip(1) {
                    let next =
                        p.refinery_reborn(reborn_kind, extra_id, keep_destiny, false, now_ts)?;
                    first_out.bag_deltas.merge(next.bag_deltas);
                    for (ct, amt) in next.reward_currencies {
                        *first_out.reward_currencies.entry(ct).or_insert(0) += amt;
                    }
                    for (tid, cnt) in next.reward_items {
                        *first_out.reward_items.entry(tid).or_insert(0) += cnt;
                    }
                    if let (PlayerJson::Array(ref mut dst), PlayerJson::Array(src)) =
                        (&mut first_out.reward_triplets, next.reward_triplets)
                    {
                        dst.extend(src);
                    }
                    if let (PlayerJson::Object(ref mut dst), PlayerJson::Object(src)) =
                        (&mut first_out.reward_dict, next.reward_dict)
                    {
                        for (k, v) in src {
                            match (dst.get_mut(&k), v) {
                                (Some(PlayerJson::Int(a)), PlayerJson::Int(b)) => {
                                    *a = a.saturating_add(b);
                                }
                                (Some(PlayerJson::Object(am)), PlayerJson::Object(bm)) => {
                                    for (ik, iv) in bm {
                                        if let (Some(PlayerJson::Int(a)), PlayerJson::Int(b)) =
                                            (am.get_mut(&ik), iv.clone())
                                        {
                                            *a = a.saturating_add(b);
                                        } else {
                                            am.insert(ik, iv);
                                        }
                                    }
                                }
                                (_, other) => {
                                    dst.insert(k, other);
                                }
                            }
                        }
                    }
                }
                let ret = make_ret(&first_out);
                Ok((first_out.bag_deltas, ret))
            },
            |_, ret| ret,
        );
    }

    None
}
