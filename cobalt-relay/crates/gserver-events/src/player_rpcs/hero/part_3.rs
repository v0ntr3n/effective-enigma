use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let uid = ctx.uid;
    let now_ts = ctx.now_ts;
    let _ = (uid, now_ts);
    match m {
        "formation.rebornBuddy" => {
            let slot = arg_i64(req, 0).unwrap_or(1);
            if !(1..=8).contains(&slot) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync_user(|p| Ok(p.reborn_buddy(slot as u8, 20, now_ts)?.1), |_, _refund| Value::String("ok".into()))
        }

        "formation.activateMorePower" | "formation.morePowerAutoLvUp" => ctx.mutate_sync_user(
            |p| {
                p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                p.formation.more_power_open_count = p.formation.more_power_open_count.saturating_add(1).min(12);
                p.recalculate_fight_force();
                Ok(p.formation.more_power_open_count)
            },
            |_, lv| vmap!("ret" => "ok", "morePowerOpenCount" => lv as i32, "partner" => Value::empty_array()),
        ),

        "formation.addArming" | "hero.addArming" => {
            let (sq, es_raw, id) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0), arg_i64(req, 2).unwrap_or(0));
            if !(1..=6).contains(&sq) || !(1..=9).contains(&es_raw) || id <= 0 {
                return rpc_err("invalid_equip_args");
            }
            let es = match EquipSlotType::from_u8(es_raw as u8) {
                Ok(e) => e,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            ctx.mutate_sync(|p| Ok((p.add_arming(sq as u8, es, id as u64)?.1, ())), |u, ()| vmap!("ret" => "ok", "fight_force" => u.fc))
        }

        "formation.addMultiArming" | "hero.addMultiArming" => {
            if let Some(first @ (Value::Array { .. } | Value::Object(_))) = arg_val(req, 0) {
                let mut triples = Vec::new();
                for entry in value_as_list(first) {
                    let parts = value_as_list(entry);
                    if parts.len() >= 3 {
                        let (pos, arm_type, item_id) = (
                            val_as_i64_loose(parts[0]).unwrap_or(0),
                            val_as_i64_loose(parts[1]).unwrap_or(0),
                            val_as_i64_loose(parts[2]).unwrap_or(0),
                        );
                        if !(1..=6).contains(&pos) || item_id <= 0 {
                            continue;
                        }
                        let Ok(slot_u8) = u8::try_from(arm_type) else { return rpc_err("invalid_equip_args") };
                        let es = match EquipSlotType::from_u8(slot_u8) {
                            Ok(e) => e,
                            Err(err) => return rpc_err(map_player_err(err)),
                        };
                        triples.push((pos as u8, es, item_id as u64));
                    }
                }
                if triples.is_empty() {
                    return rpc_err("empty_arming_list");
                }
                return ctx.mutate_sync_ok(|p| {
                    let mut delta = BagDelta::new();
                    for (pos, es, item_id) in triples {
                        delta.merge(p.add_arming(pos, es, item_id)?.1);
                    }
                    Ok(delta)
                });
            }
            let sq = arg_i64(req, 0).unwrap_or(0);
            if !(1..=6).contains(&sq) {
                return rpc_err("invalid_formation_slot");
            }
            let mut pairs = Vec::new();
            let mut parse_kv = |k: u8, v: &Value| -> Result<(), String> {
                let es = EquipSlotType::from_u8(k).map_err(map_player_err)?;
                if let Some(id) = val_as_i64_loose(v).filter(|&x| x > 0) {
                    pairs.push((es, id as u64));
                }
                Ok(())
            };
            if let Some(Value::Array { dense, assoc }) = req.args.get(1) {
                for (idx, v) in dense.iter().enumerate() {
                    if val_as_i64_loose(v).is_some_and(|x| x > 0) {
                        let Ok(s) = u8::try_from(idx + 1) else { return rpc_err("invalid_equip_args") };
                        if let Err(c) = parse_kv(s, v) { return rpc_err(c); }
                    }
                }
                for (k, v) in assoc {
                    if let Err(c) = parse_kv(k.parse().unwrap_or(0), v) { return rpc_err(c); }
                }
            } else if let Some(Value::Object(obj)) = req.args.get(1) {
                for (k, v) in obj.iter() {
                    if let Err(c) = parse_kv(k.parse().unwrap_or(0), v) { return rpc_err(c); }
                }
            }
            if pairs.is_empty() {
                return rpc_err("empty_arming_list");
            }
            ctx.mutate_sync_ok(|p| Ok(p.add_multi_arming(sq as u8, &pairs)?.1))
        }

        "formation.removeArming" | "hero.removeArming" => {
            let (sq, es_raw) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0));
            if !(1..=6).contains(&sq) || !(1..=9).contains(&es_raw) {
                return rpc_err("invalid_equip_args");
            }
            let es = match EquipSlotType::from_u8(es_raw as u8) {
                Ok(e) => e,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            ctx.mutate_sync(
                |p| {
                    let (it, d) = p.remove_arming(sq as u8, es)?;
                    Ok((d, it.gid))
                },
                |u, gid| vmap!("ret" => "ok", "gid" => gid as i32, "fight_force" => u.fc),
            )
        }

        "formation.transferArming" | "hero.transferArming" => {
            let (from_s, to_s, es_raw) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0), arg_i64(req, 2).unwrap_or(1));
            if !(1..=6).contains(&from_s) || !(1..=6).contains(&to_s) || !(1..=9).contains(&es_raw) {
                return rpc_err("invalid_equip_args");
            }
            let es = match EquipSlotType::from_u8(es_raw as u8) {
                Ok(e) => e,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            ctx.mutate_sync_user(|p| p.transfer_arming(from_s as u8, to_s as u8, es), |_, ()| Value::String("ok".into()))
        }

        "spirit.addSpirit" | "formation.addSpirit" => {
            let (sq, pos, id) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0), arg_i64(req, 2).unwrap_or(0));
            if !(1..=6).contains(&sq) || !(1..=8).contains(&pos) || id <= 0 {
                return rpc_err("invalid_spirit_args");
            }
            ctx.mutate_sync_ok(|p| Ok(p.add_spirit(sq as u8, pos as u8, id as u64)?.1))
        }

        "spirit.addMultiSpirit" | "formation.addMultiSpirit" => {
            if let Some(first @ (Value::Array { .. } | Value::Object(_))) = arg_val(req, 0) {
                let mut triples = Vec::new();
                for entry in value_as_list(first) {
                    let parts = value_as_list(entry);
                    if parts.len() >= 3 {
                        let (pos, sp_pos, id) = (
                            val_as_i64_loose(parts[0]).unwrap_or(0),
                            val_as_i64_loose(parts[1]).unwrap_or(0),
                            val_as_i64_loose(parts[2]).unwrap_or(0),
                        );
                        if (1..=6).contains(&pos) && (1..=8).contains(&sp_pos) && id > 0 {
                            triples.push((pos as u8, sp_pos as u8, id as u64));
                        }
                    }
                }
                if triples.is_empty() {
                    return rpc_err("empty_spirit_list");
                }
                return ctx.mutate_sync_ok(|p| {
                    let mut delta = BagDelta::new();
                    for (pos, sp_pos, id) in triples {
                        delta.merge(p.add_spirit(pos, sp_pos, id)?.1);
                    }
                    Ok(delta)
                });
            }
            let sq = arg_i64(req, 0).unwrap_or(0);
            if !(1..=6).contains(&sq) {
                return rpc_err("invalid_formation_slot");
            }
            let mut pairs = Vec::new();
            if let Some(Value::Array { dense, assoc }) = req.args.get(1) {
                for (idx, v) in dense.iter().enumerate() {
                    if let Some(id) = val_as_i64_loose(v).filter(|&x| x > 0) {
                        let Ok(pos) = u8::try_from(idx + 1) else { return rpc_err("invalid_spirit_args") };
                        pairs.push((pos, id as u64));
                    }
                }
                for (k, v) in assoc {
                    if let (Ok(pos), Some(id)) = (k.parse::<u8>(), val_as_i64_loose(v).filter(|&x| x > 0)) {
                        pairs.push((pos, id as u64));
                    }
                }
            } else if let Some(Value::Object(obj)) = req.args.get(1) {
                for (k, v) in obj.iter() {
                    if let (Ok(pos), Some(id)) = (k.parse::<u8>(), val_as_i64_loose(v).filter(|&x| x > 0)) {
                        pairs.push((pos, id as u64));
                    }
                }
            }
            if pairs.is_empty() {
                return rpc_err("empty_spirit_list");
            }
            ctx.mutate_sync_ok(|p| Ok(p.add_multi_spirit(sq as u8, &pairs)?.1))
        }

        "spirit.removeSpirit" | "formation.removeSpirit" => {
            let (sq, pos) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0));
            if !(1..=6).contains(&sq) || !(1..=8).contains(&pos) {
                return rpc_err("invalid_spirit_args");
            }
            ctx.mutate_sync_ok(|p| Ok(p.remove_spirit(sq as u8, pos as u8)?.1))
        }

        "spirit.transferSpirit" | "formation.transferSpirit" => {
            let (from_sq, to_sq) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0));
            let from_pos = arg_i64(req, 2).unwrap_or(1);
            let to_pos = arg_i64(req, 3).unwrap_or(from_pos);
            if !(1..=6).contains(&from_sq)
                || !(1..=6).contains(&to_sq)
                || !(1..=8).contains(&from_pos)
                || !(1..=8).contains(&to_pos)
            {
                return rpc_err("invalid_spirit_args");
            }
            ctx.mutate_sync_user(
                |p| p.transfer_spirit(from_sq as u8, to_sq as u8, from_pos as u8, to_pos as u8),
                |_, ()| Value::String("ok".into()),
            )
        }

        "formation.addGodAnimal"
        | "godanimal.addGodAnimal"
        | "formation.addTopAnimal"
        | "topanimal.addTopAnimal" => {
            let is_top = m.ends_with("TopAnimal");
            let err_code = if is_top { "invalid_top_animal_args" } else { "invalid_god_animal_args" };
            let (a0, a1) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0));
            let (slot, id) = if (1..=6).contains(&a0) && a1 > 6 {
                (a0, a1)
            } else if (1..=6).contains(&a1) && a0 > 0 {
                (a1, a0)
            } else {
                (a0, a1)
            };
            if !(1..=6).contains(&slot) || id <= 0 {
                return rpc_err(err_code);
            }
            ctx.mutate_sync_ok(|p| {
                Ok(if is_top { p.add_top_animal(slot as u8, id as u64)?.1 } else { p.add_god_animal(slot as u8, id as u64)?.1 })
            })
        }

        "formation.removeGodAnimal"
        | "godanimal.removeGodAnimal"
        | "formation.removeTopAnimal"
        | "topanimal.removeTopAnimal" => {
            let is_top = m.ends_with("TopAnimal");
            let err_code = if is_top { "invalid_top_animal_args" } else { "invalid_god_animal_args" };
            let slot = arg_i64(req, 0).unwrap_or(0);
            if !(1..=6).contains(&slot) {
                return rpc_err(err_code);
            }
            ctx.mutate_sync_ok(|p| {
                Ok(if is_top { p.remove_top_animal(slot as u8)?.1 } else { p.remove_god_animal(slot as u8)?.1 })
            })
        }
        _ => None,
    }
}
