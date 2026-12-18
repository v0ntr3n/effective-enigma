use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::{dto_to_amf3, player_json_to_amf3, u64_to_amf3};
use gserver_player::{JsonValue as PlayerJson, PlayerProfile};
use gserver_protocol::Value;
use std::collections::BTreeMap;

pub(super) fn load_json_map(p: &PlayerProfile, key: &str) -> BTreeMap<String, PlayerJson> {
    p.va_config
        .get(key)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default()
}

pub(super) fn upgrade_star_soul_node_db(
    p: &mut PlayerProfile,
    point_id: u32,
    now_ts: u64,
) -> Result<(), gserver_player::PlayerError> {
    let page_id = (point_id / 10_000).max(1);
    let mut st = load_json_map(p, "star_soul_state");
    let pts = st
        .entry("pages".into())
        .or_insert_with(PlayerJson::empty_object)
        .as_object_mut()
        .expect("object")
        .entry(page_id.to_string())
        .or_insert_with(PlayerJson::empty_object)
        .as_object_mut()
        .expect("object")
        .entry("star_soul".into())
        .or_insert_with(PlayerJson::empty_object)
        .as_object_mut()
        .expect("object");
    let cur_lv = pts
        .get(&point_id.to_string())
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0) as u32;
    let db = gserver_data::progression_costs::progression_costs_db();
    let (ss_cost, copper_cost) =
        if let Some((meta, step)) = db.step(false, "starsoul_node", point_id, cur_lv) {
            if cur_lv >= meta.max_step {
                return Err(gserver_player::PlayerError::InvalidParameter(
                    "star_soul_max".into(),
                ));
            }
            let ss = step.extra.first().map_or(0, |&(_, q)| u64::from(q));
            (ss, step.copper)
        } else {
            (
                50 + u64::from(cur_lv) * 50,
                30_000 + u64::from(cur_lv) * 10_000,
            )
        };
    let cur_ss = p
        .va_config
        .get("_ext_star_soul")
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0);
    if cur_ss < ss_cost {
        return Err(gserver_player::PlayerError::InsufficientCurrency {
            currency: "star_soul",
            available: cur_ss,
            required: ss_cost,
        });
    }
    if copper_cost > 0 {
        p.consume_currency(gserver_player::CurrencyType::Copper, copper_cost, now_ts)?;
    }
    p.va_config
        .insert("_ext_star_soul".into(), PlayerJson::from(cur_ss - ss_cost));
    pts.insert(
        point_id.to_string(),
        PlayerJson::from(cur_lv.saturating_add(1)),
    );
    p.va_config
        .insert("star_soul_state".into(), PlayerJson::Object(st));
    p.recalculate_fight_force();
    Ok(())
}

pub(super) fn ensure_skin_entry_defaults(entry: &mut BTreeMap<String, PlayerJson>, skin_id: u32) {
    entry.insert("skin_id".into(), PlayerJson::from(skin_id));
    for key in ["lv", "cur_exp", "start_lv", "star_lv", "num", "pos"] {
        entry
            .entry(key.into())
            .or_insert_with(|| PlayerJson::from(0u32));
    }
}

pub(super) fn clear_skin_pos_for_slot(skins: &mut BTreeMap<String, PlayerJson>, pos: u64) {
    for obj in skins.values_mut() {
        if let Some(m_obj) = obj.as_object_mut() {
            if m_obj.get("pos").and_then(PlayerJson::as_u64) == Some(pos) {
                m_obj.insert("pos".into(), PlayerJson::from(0u32));
            }
        }
    }
}

pub(super) fn enrich_arena_npc_dto(
    target_uid: u64,
    dto: gserver_gameplay::protocol::DtoValue,
) -> Value {
    let hydrated_bag =
        player_json_to_amf3(&gserver_player::InventoryState::new().to_vnsg2_bag_info());
    let mut base = dto_to_amf3(&dto, true);
    let uinfo = dto
        .get("userInfo")
        .and_then(|u| u.get(&target_uid.to_string()));
    let uname = uinfo
        .and_then(|u| u.get("uname"))
        .and_then(|v| v.as_str())
        .unwrap_or("ĐấuSĩ")
        .to_owned();
    let level = uinfo
        .and_then(|u| u.get("level"))
        .and_then(|v| v.as_i64())
        .unwrap_or(1) as i32;
    let fc = uinfo
        .and_then(|u| u.get("fight_force"))
        .and_then(|v| v.as_u64())
        .unwrap_or(1_000);
    let arr_hero = base
        .get_field("allHeros")
        .cloned()
        .unwrap_or_else(Value::empty_array);
    let pos = base
        .get_field("position")
        .cloned()
        .unwrap_or_else(Value::empty_array);
    if let Value::Array { ref mut assoc, .. } = base {
        for (k, v) in [
            ("uid", u64_to_amf3(target_uid)),
            ("uname", Value::String(uname)),
            ("level", Value::Int(level)),
            ("vip", Value::Int(0)),
            ("fight_force", u64_to_amf3(fc)),
            ("fc", u64_to_amf3(fc)),
            ("arrHero", arr_hero),
            ("squad", pos),
            ("littleFriend", Value::empty_array()),
            ("arrLittleFriend", Value::empty_array()),
            ("attrExtra", Value::empty_array()),
            ("pill", Value::empty_array()),
            ("bagInfo", hydrated_bag),
        ] {
            if !assoc.iter().any(|(ek, _)| ek == k) {
                assoc.push((k.to_owned(), v));
            }
        }
    }
    base
}

pub(super) fn try_resolve_other_formation(
    ctx: &RpcCtx<'_>,
    caller_uid: u64,
    cand: u64,
    allow_pid_lookup: bool,
) -> Option<Value> {
    if let Some(other) = ctx.store.get_player(cand) {
        return Some(player_json_to_amf3(&other.to_vnsg2_other_position_info()));
    }
    if allow_pid_lookup {
        if let Some(by_pid) = ctx
            .store
            .all_players()
            .find(|pl| pl.pid == cand.to_string())
        {
            return Some(player_json_to_amf3(&by_pid.to_vnsg2_other_position_info()));
        }
    }
    let active_players = ctx.gameplay.players_map(ctx.is_tm);
    if let Some(npc_dto) = ctx
        .gameplay
        .arena
        .build_other_formation_dto(cand, ctx.is_tm)
    {
        return Some(enrich_arena_npc_dto(cand, npc_dto));
    }
    if active_players.contains_key(&cand) || (900_001..=900_050).contains(&cand) {
        let fb = active_players
            .get(&caller_uid)
            .cloned()
            .unwrap_or_else(|| gserver_gameplay::player::PlayerState::new(caller_uid, "Player", 1));
        let npc_dto = ctx.gameplay.arena.build_other_formation_for_target(
            &cand.to_string(),
            &fb,
            active_players,
            ctx.is_tm,
        );
        return Some(enrich_arena_npc_dto(cand, npc_dto));
    }
    None
}
