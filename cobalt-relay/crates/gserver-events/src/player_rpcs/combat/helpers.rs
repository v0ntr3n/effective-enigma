use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::{dto_to_amf3, player_json_to_amf3, u64_to_amf3};
use gserver_player::{CurrencyType, JsonValue as PlayerJson, PlayerProfile};
use gserver_protocol::Value;
use std::collections::BTreeMap;

pub(super) fn ensure_ch_mut(
    st: &mut BTreeMap<String, PlayerJson>,
    ch: u32,
) -> &mut BTreeMap<String, PlayerJson> {
    st.entry("chapters".into())
        .or_insert_with(PlayerJson::empty_object)
        .as_object_mut()
        .expect("obj")
        .entry(ch.to_string())
        .or_insert_with(PlayerJson::empty_object)
        .as_object_mut()
        .expect("obj")
}

pub(super) fn ensure_sh_mut(
    ch_obj: &mut BTreeMap<String, PlayerJson>,
    sid: u32,
) -> &mut BTreeMap<String, PlayerJson> {
    ch_obj
        .entry("strongholds".into())
        .or_insert_with(PlayerJson::empty_object)
        .as_object_mut()
        .expect("obj")
        .entry(sid.to_string())
        .or_insert_with(PlayerJson::empty_object)
        .as_object_mut()
        .expect("obj")
}

pub(super) fn animal_copy_neighbors(pos: u32) -> &'static [u32] {
    match pos {
        0 => &[1, 2, 3],
        1 => &[4],
        2 => &[5],
        3 => &[6],
        4 => &[5, 7],
        5 => &[4, 6, 8],
        6 => &[5, 9],
        7 => &[8, 10],
        8 => &[7, 9, 11],
        9 => &[8, 12],
        10 => &[11],
        11 => &[10, 12],
        12 => &[11],
        _ => &[],
    }
}

pub(crate) struct PreparedAttacker {
    pub(crate) level: u32,
    pub(crate) fc: u64,
    pub(crate) energy: u64,
    pub(crate) formation: [u64; 6],
    pub(crate) team1: Vec<gserver_gameplay::battle_copy::CombatUnit>,
    pub(crate) u1: gserver_gameplay::protocol::DtoValue,
}

pub(crate) fn p13_extract_combat_team_and_dto(
    ctx: &RpcCtx<'_>,
    target_uid: u64,
    prof: &PlayerProfile,
) -> (
    u32,
    [u64; 6],
    Vec<gserver_gameplay::battle_copy::CombatUnit>,
    gserver_gameplay::protocol::DtoValue,
) {
    gserver_gameplay::battle_copy::cache_player_battle_companions_from_profile_for_uid(
        target_uid, prof,
    );
    if prof.uid != target_uid {
        gserver_gameplay::battle_copy::cache_player_battle_companions_from_profile(prof);
    }
    if let Some(gp) = ctx
        .gameplay
        .players_map(ctx.is_tm)
        .get(&prof.uid)
        .or_else(|| ctx.gameplay.players_map(ctx.is_tm).get(&target_uid))
    {
        let team = gserver_gameplay::battle_copy::extract_player_combat_units(gp);
        let dto = gserver_gameplay::battle_copy::build_user_battle_dto_with_utid(
            target_uid,
            &prof.uname,
            prof.utid,
            prof.level,
            prof.vip,
            prof.fc.max(gp.fight_force()),
            prof.dress_id,
        );
        (gp.level, gp.roster.formation, team, dto)
    } else {
        let gp = gserver_gameplay::state_sync::profile_to_gameplay_state_with_store(
            prof,
            Some(ctx.data_store),
        );
        let team = gserver_gameplay::battle_copy::extract_player_combat_units(&gp);
        let dto = gserver_gameplay::battle_copy::build_user_battle_dto_with_utid(
            target_uid,
            &prof.uname,
            prof.utid,
            prof.level,
            prof.vip,
            prof.fc.max(gp.fight_force()),
            prof.dress_id,
        );
        (gp.level, gp.roster.formation, team, dto)
    }
}

pub(crate) fn p13_prepare_attacker(
    ctx: &RpcCtx<'_>,
    state_key: &str,
) -> Option<(PreparedAttacker, BTreeMap<String, PlayerJson>)> {
    let prof = ctx.store.get_player(ctx.uid)?;
    let (gp_lv, formation, team1, u1) = p13_extract_combat_team_and_dto(ctx, ctx.uid, prof);
    let st = p13_load_state(prof, state_key);
    Some((
        PreparedAttacker {
            level: gp_lv.max(prof.level),
            fc: prof.fc,
            energy: prof.currency(CurrencyType::Energy),
            formation,
            team1,
            u1,
        },
        st,
    ))
}

#[inline]
pub(crate) fn p13_state_ref<'a>(
    p: &'a PlayerProfile,
    key: &str,
) -> Option<&'a BTreeMap<String, PlayerJson>> {
    p.va_config.get(key).and_then(PlayerJson::as_object)
}

pub(crate) fn p13_enrich_attack_amf3(
    sim: &gserver_gameplay::battle_copy::SimulatedBattle,
    extra_fields: Vec<(&str, Value)>,
) -> Value {
    let mut base = dto_to_amf3(&sim.server_attack_dto, false);
    let (raw_rep, zlib_rep) = sim.to_both_report_bytes();
    let fight_ret = Value::ByteArray(raw_rep);
    let battle_rec = Value::ByteArray(zlib_rep);
    if let Value::Object(ref mut obj) = base {
        obj.dynamic_members
            .push(("ret".into(), Value::String("ok".into())));
        obj.dynamic_members
            .push(("is_win".into(), Value::Bool(sim.is_win)));
        obj.dynamic_members
            .push(("result".into(), Value::Int(i32::from(sim.is_win))));
        obj.dynamic_members
            .push(("appraisal".into(), Value::Int(sim.appraisal as i32)));
        obj.dynamic_members.push(("fightRet".into(), fight_ret));
        obj.dynamic_members
            .push(("battleRecord".into(), battle_rec));
        for (k, v) in extra_fields {
            obj.dynamic_members.retain(|(ek, _)| ek != k);
            obj.dynamic_members.push((k.into(), v));
        }
        return base;
    }
    let mut assoc = vec![
        ("ret".into(), Value::String("ok".into())),
        ("brid".into(), u64_to_amf3(sim.brid)),
        ("is_win".into(), Value::Bool(sim.is_win)),
        ("result".into(), Value::Int(i32::from(sim.is_win))),
        ("appraisal".into(), Value::Int(sim.appraisal as i32)),
        ("fightRet".into(), fight_ret),
        ("battleRecord".into(), battle_rec),
    ];
    if let Value::Array {
        assoc: ref old_assoc,
        ..
    } = base
    {
        for (k, v) in old_assoc {
            if !assoc.iter().any(|(ak, _)| ak == k) {
                assoc.push((k.clone(), v.clone()));
            }
        }
    }
    for (k, v) in extra_fields {
        assoc.retain(|(ek, _)| ek != k);
        assoc.push((k.into(), v));
    }
    Value::Array {
        dense: Vec::new(),
        assoc,
    }
}

pub(crate) fn p13_load_state(p: &PlayerProfile, key: &str) -> BTreeMap<String, PlayerJson> {
    p.va_config
        .get(key)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default()
}

pub(super) fn build_passcity_info_value(p: &PlayerProfile, state_key: &str) -> Value {
    let st = p13_load_state(p, state_key);
    let get_i32 = |k: &str, d: i32| {
        st.get(k)
            .and_then(PlayerJson::as_i64)
            .map_or(d, |v| v as i32)
    };
    let now_layer = get_i32("now_layer", 0);
    let max_layer = get_i32("max_layer", 0).max(now_layer);
    let saved_hp = st
        .get("hero_hp")
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default();
    let saved_rage = st
        .get("hero_rage")
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default();

    let mut arr_hero_entries = Vec::new();
    let mut arr_hero_hids = Vec::new();
    for (&slot, &hid) in &p.formation.position {
        if hid == 0 {
            continue;
        }
        let Some(h) = p.heroes.get(&hid) else {
            continue;
        };
        let stats = p.compute_single_hero_combat_stats(h);
        let max_hp = stats.max_hp.max(1);
        let cur_hp = saved_hp
            .get(&hid.to_string())
            .and_then(PlayerJson::as_i64)
            .unwrap_or(max_hp)
            .clamp(0, max_hp);
        let cur_rage = saved_rage
            .get(&hid.to_string())
            .and_then(PlayerJson::as_i64)
            .unwrap_or(50)
            .clamp(0, 100) as i32;
        let hp_pct = ((cur_hp.saturating_mul(100)) / max_hp).clamp(0, 100) as i32;
        let hero_fc = (stats.max_hp / 5 + stats.effective_atk * 4 + stats.pdef * 2 + stats.mdef * 2)
            .max(1) as u64;
        arr_hero_hids.push(u64_to_amf3(hid));
        arr_hero_entries.push(vmap!(
            "hid" => hid,
            "htid" => h.htid as i32,
            "level" => h.level as i32,
            "evolve_level" => h.evolve_level as i32,
            "hero_fight_force" => hero_fc,
            "hpPercent" => hp_pct,
            "curHp" => cur_hp as u64,
            "currHp" => cur_hp as u64,
            "maxHp" => max_hp as u64,
            "curRage" => cur_rage,
            "maxRage" => 100i32,
            "position" => (slot.saturating_sub(1)) as i32,
        ));
    }
    let va_box_arr: Vec<Value> = st
        .get("opened_boxes")
        .and_then(PlayerJson::as_array)
        .map(|a| {
            a.iter()
                .filter_map(PlayerJson::as_i64)
                .map(|v| Value::Int(v as i32))
                .collect()
        })
        .unwrap_or_default();

    vmap!(
        "max_no_kill_layer" => max_layer,
        "max_layer" => max_layer,
        "begin_layer" => get_i32("begin_layer", 0),
        "now_layer" => now_layer,
        "stage" => get_i32("stage", 2),
        "attack_num" => get_i32("attack_num", 0),
        "recover_num" => get_i32("recover_num", 0),
        "recover_num_free" => get_i32("recover_num_free", 0),
        "buy_attack_num" => get_i32("buy_attack_num", 0),
        "elite_attack_num" => get_i32("elite_attack_num", 0),
        "elite_buy_attack_num" => get_i32("elite_buy_attack_num", 0),
        "elite_max_layer" => get_i32("elite_max_layer", (max_layer / 6).clamp(1, 20)),
        "elite_cur_layer" => get_i32("elite_cur_layer", 0),
        "end_layer" => get_i32("end_layer", 0),
        "va_list" => Value::dense_array(arr_hero_hids),
        "va_position" => st
            .get("va_position")
            .map(player_json_to_amf3)
            .unwrap_or_else(Value::empty_array),
        "va_team" => vmap!("arrHero" => Value::dense_array(arr_hero_entries)),
        "va_box" => Value::dense_array(va_box_arr),
    )
}
