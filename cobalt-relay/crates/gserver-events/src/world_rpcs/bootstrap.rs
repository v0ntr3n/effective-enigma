use std::collections::{BTreeMap, BTreeSet};

use gserver_data::{FUNCTION_NODE_RULES, TM_FUNCTION_NODE_RULES};
use gserver_gameplay::state_sync::{amf3_to_player_json, player_json_to_amf3, u64_to_amf3};
use gserver_player::{is_valid_battle_grid_cell, JsonValue as PlayerJson};
use gserver_protocol::Value;
use gserver_rpc_catalog::bootstrap::VaConfig;

use super::{err_reply, ok_reply, WorldRpcEnv, WorldRpcOutput};

pub fn try_handle_logged_in_bootstrap_rpc(env: &mut WorldRpcEnv<'_>) -> Option<WorldRpcOutput> {
    let req = env.req;
    let uid = env.uid;
    let now_ts = env.now_ts;
    let now_i64 = env.now_i64;
    let missing_player_err = env.missing_player_err;
    let handled = match env.norm_world_method {
        "user.getUser" | "user.enter" => {
            let is_enter = env.norm_world_method == "user.enter";
            if is_enter && env.req_is_tm && !env.has_tm_profile {
                return Some(ok_reply(
                    req,
                    env.session_token,
                    Value::map([("ret", Value::String("no_user".into()))]),
                    now_i64,
                ));
            }
            let Some(profile) = env.store.get_player(uid) else {
                return Some(err_reply(req, missing_player_err, now_i64));
            };
            let cur_day = gserver_gameplay::battle_copy::utc7_day_index(now_ts);
            let stale_copper = profile.buy_copper_accum > 0
                && (profile.buy_copper_time == 0
                    || gserver_gameplay::battle_copy::utc7_day_index(profile.buy_copper_time)
                        != cur_day);
            let stale_exec = profile.buy_execution_accum > 0
                && (profile.buy_execution_time == 0
                    || gserver_gameplay::battle_copy::utc7_day_index(profile.buy_execution_time)
                        != cur_day);
            if stale_copper || stale_exec {
                let _ = env.store.mutate_player(uid, now_ts, |p| {
                    if stale_copper {
                        p.buy_copper_accum = 0;
                    }
                    if stale_exec {
                        p.buy_execution_accum = 0;
                    }
                    Ok(())
                });
            }
            let Some(profile) = env.store.get_player(uid) else {
                return Some(err_reply(req, missing_player_err, now_i64));
            };
            let live_cg_id = env
                .gameplay
                .cross_guild
                .get_guild_for_player(uid)
                .map_or(0, |g| g.guild_id);
            let live_sot =
                super::normalize_live_server_open_time(&profile.server_open_time, now_ts);
            let mut user_json = profile.to_vnsg2_get_user();
            if let PlayerJson::Object(ref mut map) = user_json {
                map.insert("server_open_time".to_string(), PlayerJson::Str(live_sot));
                map.insert(
                    "fight_force_max".to_string(),
                    PlayerJson::UInt(profile.fight_force_max),
                );
                map.insert("guild_id".to_string(), PlayerJson::from(live_cg_id));
                map.insert("cross_guild_id".to_string(), PlayerJson::from(live_cg_id));
                map.insert(
                    "tm_cross_guild_id".to_string(),
                    PlayerJson::from(live_cg_id),
                );
                map.insert(
                    "open_carnival3_info".to_string(),
                    PlayerJson::Object(BTreeMap::from([(
                        "time".to_string(),
                        PlayerJson::from(profile.create_time.max(1)),
                    )])),
                );
                map.remove("hero_position_map");
                map.remove("hero_partner_map");
                if is_enter {
                    map.insert("ret".to_string(), PlayerJson::Str("ok".to_string()));
                }
            }
            ok_reply(
                req,
                env.session_token,
                player_json_to_amf3(&user_json),
                now_i64,
            )
        }

        "switchfunc.getSwitch"
        | "switchFunc.getSwitch"
        | "tmSwitchFunc.getSwitch"
        | "tmswitchfunc.getSwitch" => {
            let Some(profile) = env.store.get_player(uid) else {
                return Some(err_reply(req, missing_player_err, now_i64));
            };
            let player_lv = profile.level;
            let cleared = env
                .gameplay
                .copy
                .cleared_stage_ids(uid, env.is_tm_wire_or_realm);

            // Switch 163 ("Chức vị", require_lv = 115 in function_node.db) unlocks dynamically
            // via `FUNCTION_NODE_RULES` once `player_lv >= 115`.
            let mut unlocked_set: BTreeSet<u32> = [
                1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 14, 15, 16, 18, 20, 24, 25, 30, 31, 32, 35,
                36, 44, 48, 49, 51, 56, 57, 58, 62, 67, 122, 129, 168, 186, 200, 203, 209, 220,
                221, 237, 239, 242, 244, 246, 247, 249, 250, 251, 252, 253, 254, 256, 262,
            ]
            .into_iter()
            .collect();

            let rules: &[(u32, u32, u32)] = if env.is_tm_wire_or_realm {
                *TM_FUNCTION_NODE_RULES
            } else {
                *FUNCTION_NODE_RULES
            };
            for &(node_id, req_lv, req_strongh) in rules {
                let lv_ok = req_lv > 0 && req_lv < 999 && player_lv >= req_lv;
                let stage_ok = req_strongh > 0 && cleared.contains(&req_strongh);
                let free_ok = req_lv == 0 && req_strongh == 0;
                if lv_ok || stage_ok || free_ok {
                    unlocked_set.insert(node_id);
                }
            }

            let unlocked = Value::dense_array(
                unlocked_set
                    .into_iter()
                    .map(|id| Value::Int(id as i32))
                    .collect(),
            );
            ok_reply(req, env.session_token, unlocked, now_i64)
        }

        "user.getVaConfig" => {
            let Some(profile) = env.store.get_player(uid) else {
                return Some(err_reply(req, missing_player_err, now_i64));
            };
            // Start from `VaConfig::default()` (`guide_id = 240`, `is_first_fighten = true`, etc.)
            // and overlay any custom keys stored in `profile.va_config`!
            let mut base = VaConfig::default().to_amf3();
            if let Value::Object(ref mut obj) = base {
                for (k, v) in &profile.va_config {
                    obj.insert(k.clone(), player_json_to_amf3(v));
                }
            }
            ok_reply(req, env.session_token, base, now_i64)
        }

        "user.setVaConfig" => {
            let Some(k) = req.args.first().and_then(Value::as_str) else {
                return Some(err_reply(req, "missing_vaconfig_key", now_i64));
            };
            let Some(v) = req.args.get(1) else {
                return Some(err_reply(req, "missing_vaconfig_val", now_i64));
            };
            let key_owned = k.to_string();
            let pj = amf3_to_player_json(v);
            if let Err(e) = env
                .store
                .mutate_player(uid, now_ts, |p| p.set_user_config(key_owned, pj))
            {
                let code = e
                    .wire_error_code()
                    .map(ToOwned::to_owned)
                    .unwrap_or_else(|| format!("vaconfig_failed:{e}"));
                return Some(err_reply(req, &code, now_i64));
            }
            ok_reply(req, env.session_token, Value::String("ok".into()), now_i64)
        }

        "formation.get" => {
            let Some(profile) = env.store.get_player(uid) else {
                return Some(err_reply(req, missing_player_err, now_i64));
            };
            // `FormationPanel.lua:20` ONLY renders the 6 visible cells `pos_list = {2, 3, 5, 6, 8, 9}`
            // (`DEFAULT_CELLS = [3, 6, 9, 2, 5, 8]`), and every hid must exist in `allHeros`!
            const DEFAULT_CELLS: [u8; 6] = [3, 6, 9, 2, 5, 8];
            let mut used_cells: BTreeMap<u8, u64> = BTreeMap::new();
            let mut unplaced_hids: Vec<u64> = Vec::new();
            for (&cell, &hid) in &profile.formation.grid_formation {
                if hid > 0 && profile.heroes.contains_key(&hid) {
                    if is_valid_battle_grid_cell(cell) && !used_cells.contains_key(&cell) {
                        used_cells.insert(cell, hid);
                    } else {
                        unplaced_hids.push(hid);
                    }
                }
            }
            for hid in unplaced_hids {
                if let Some(&free_cell) = DEFAULT_CELLS.iter().find(|c| !used_cells.contains_key(c))
                {
                    used_cells.insert(free_cell, hid);
                }
            }
            if used_cells.is_empty() {
                for (idx, slot) in (1..=6u8).enumerate() {
                    if let Some(&hid) = profile.formation.position.get(&slot) {
                        if hid > 0 && profile.heroes.contains_key(&hid) {
                            used_cells.insert(DEFAULT_CELLS[idx], hid);
                        }
                    }
                }
            }
            let grid_entries: Vec<(String, Value)> = used_cells
                .into_iter()
                .map(|(cell, hid)| (cell.to_string(), u64_to_amf3(hid)))
                .collect();
            let formation_val = if grid_entries.is_empty() {
                Value::empty_array()
            } else {
                Value::map(grid_entries.clone())
            };
            let grid_val = if grid_entries.is_empty() {
                Value::empty_array()
            } else {
                Value::map(grid_entries)
            };
            let ret_val = Value::map([("formation", formation_val), ("grid_formation", grid_val)]);
            ok_reply(req, env.session_token, ret_val, now_i64)
        }

        "formation.getPositionInfo" => {
            let Some(profile) = env.store.get_player(uid) else {
                return Some(err_reply(req, missing_player_err, now_i64));
            };
            let mut pos_json = profile.formation.to_vnsg2_position_info(&profile.heroes);
            // Keep `position` occupied-only (no 0 entries, because HeroFormationData.lua:185-188
            // iterates `pairs(self["position"])` without skipping hid == 0)
            // AND ensure `allHeros` contains every hero in `profile.heroes`!
            if let PlayerJson::Object(ref mut map) = pos_json {
                let mut heros_map = BTreeMap::new();
                for (&hid, hero) in &profile.heroes {
                    heros_map.insert(hid.to_string(), hero.to_vnsg2_hero_info());
                }
                map.insert("allHeros".to_string(), PlayerJson::Object(heros_map));
            }
            let ret_val = player_json_to_amf3(&pos_json);
            ok_reply(req, env.session_token, ret_val, now_i64)
        }

        "bag.bagInfo" => {
            if env.is_tm_wire_or_realm {
                let _ = env.store.migrate_stranded_tm_box_items(uid, now_ts);
            }
            let Some(profile) = env.store.get_player(uid) else {
                return Some(err_reply(req, missing_player_err, now_i64));
            };
            let bag_json = if env.is_tm_wire_or_realm {
                profile.inventory.to_vnsg2_tm_bag_info()
            } else {
                profile.inventory.to_vnsg2_bag_info()
            };
            let ret_val = player_json_to_amf3(&bag_json);
            ok_reply(req, env.session_token, ret_val, now_i64)
        }

        _ => return None,
    };

    Some(handled)
}
