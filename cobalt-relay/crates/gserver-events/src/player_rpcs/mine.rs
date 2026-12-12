use crate::rpc_ctx::vmap;
use gserver_gameplay::engine::GameplayEngine;
use gserver_gameplay::state_sync::dto_to_amf3;
use gserver_player::{JsonValue as PlayerJson, PlayerProfile, PlayerStore};
use gserver_protocol::{S2cEnvelope, Value};
use std::collections::BTreeMap;

pub(super) use super::mine_settle::{
    deliver_mine_settlements_to_reward_center, mine_cs_prop_spec, mine_cs_quick_search_page,
    mine_cs_template_id, mine_quick_search_page, normalize_mine_reports_amf3, push_mine_report,
    settle_expired_mine_captures_if_needed, settle_expired_mine_captures_in_profile,
    MineReportSpec, SettledMineCapture,
};
pub use super::mine_settle::{
    settle_all_expired_mines_for_rollover, REWARD_SOURCE_MINE_CAPTURE,
    REWARD_SOURCE_WORLD_MINE_CAPTURE,
};

pub(super) fn mine_state_key(m: &str) -> (&'static str, bool) {
    let is_cs = m.starts_with("worldMine.");
    (
        if is_cs {
            "world_mine_state"
        } else {
            "mine_state"
        },
        is_cs,
    )
}

pub(super) fn shared_mine_kv_key(is_cs: bool, is_tm: bool) -> &'static str {
    match (is_cs, is_tm) {
        (false, false) => "shared_mine_pits_v1_main",
        (false, true) => "shared_mine_pits_v1_tm",
        (true, false) => "shared_world_mine_pits_v1_main",
        (true, true) => "shared_world_mine_pits_v1_tm",
    }
}

pub(super) const MINE_DEFAULT_DURATION_SECS: u64 = 28_800;

#[inline]
pub(super) fn pit_max_duration_secs(extend_num: u64) -> u64 {
    MINE_DEFAULT_DURATION_SECS.saturating_mul(extend_num.saturating_add(1))
}

pub(super) fn mine_tech_bonus(st: Option<&PlayerJson>) -> i32 {
    st.and_then(|v| v.get("opened_tech"))
        .and_then(PlayerJson::as_array)
        .map_or(0, |a| (a.len() as i32) * 500)
}

#[inline]
pub(super) fn apply_mine_tech_bonus(base_copper: u64, bonus_bps: i32) -> u64 {
    let mult = 10_000u64.saturating_add(bonus_bps.max(0) as u64);
    base_copper.saturating_mul(mult) / 10_000
}

#[inline]
pub(super) fn mine_settle_copper_reward(
    elapsed_secs: u64,
    base_flat: u64,
    per_sec: u64,
    bonus_bps: i32,
) -> u64 {
    let base = base_flat.saturating_add(elapsed_secs.saturating_mul(per_sec));
    apply_mine_tech_bonus(base, bonus_bps)
}

pub(super) fn is_shared_pit_active(pit: &BTreeMap<String, PlayerJson>, now_ts: u64) -> bool {
    let occ_uid = pit
        .get("occupant_uid")
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0);
    if occ_uid == 0 {
        return false;
    }
    let bt = pit
        .get("begin_time")
        .or_else(|| pit.get("occupy_time"))
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0);
    let ext = pit
        .get("extend_num")
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0);
    let expire_at =
        bt.saturating_add(MINE_DEFAULT_DURATION_SECS.saturating_mul(ext.saturating_add(1)));
    now_ts < expire_at
}

#[allow(clippy::too_many_arguments)]
pub(super) fn build_shared_pit_record(
    p: &PlayerProfile,
    uid: u64,
    page: u32,
    position: u32,
    begin_time: u64,
    protect_time: u64,
    extend_num: u32,
    bonus: i32,
) -> PlayerJson {
    let eff_guild = p.guild_id.max(p.cross_guild_id);
    PlayerJson::Object(BTreeMap::from([
        ("domain_id".into(), PlayerJson::from(page)),
        ("page".into(), PlayerJson::from(page)),
        ("pit_id".into(), PlayerJson::from(position)),
        ("position".into(), PlayerJson::from(position)),
        ("occupant_uid".into(), PlayerJson::from(uid)),
        ("uid".into(), PlayerJson::from(uid)),
        ("pid".into(), PlayerJson::from(p.pid.clone())),
        ("server_id".into(), PlayerJson::from(p.server_id.max(1))),
        ("uname".into(), PlayerJson::from(p.uname.clone())),
        ("level".into(), PlayerJson::from(p.level.max(1))),
        ("fight_force".into(), PlayerJson::from(p.fc)),
        ("utid".into(), PlayerJson::from(p.utid.max(1))),
        ("dress_id".into(), PlayerJson::from(p.dress_id)),
        ("guild_id".into(), PlayerJson::from(eff_guild)),
        ("occupy_time".into(), PlayerJson::from(begin_time)),
        ("begin_time".into(), PlayerJson::from(begin_time)),
        ("protect_time".into(), PlayerJson::from(protect_time)),
        ("extend_num".into(), PlayerJson::from(extend_num)),
        ("bonus".into(), PlayerJson::from(bonus)),
    ]))
}

pub(super) fn load_shared_mine_pits(
    store: &PlayerStore,
    is_cs: bool,
    is_tm: bool,
    now_ts: u64,
    seed_player: Option<(&PlayerProfile, &str)>,
) -> BTreeMap<String, BTreeMap<String, PlayerJson>> {
    let kv_key = shared_mine_kv_key(is_cs, is_tm);
    let mut out = BTreeMap::new();
    if let Ok(Some(raw_str)) = store.get_kv_json(kv_key) {
        if let Ok(PlayerJson::Object(raw_map)) = PlayerJson::parse(&raw_str) {
            for (k, v) in raw_map {
                if let Some(obj) = v.as_object() {
                    if is_shared_pit_active(obj, now_ts) {
                        out.insert(k, obj.clone());
                    }
                }
            }
        }
    }

    if let Some((p, state_key)) = seed_player {
        let bonus = mine_tech_bonus(p.va_config.get(state_key));
        if let Some(caps) = p
            .va_config
            .get(state_key)
            .and_then(|v| v.get("captures"))
            .and_then(PlayerJson::as_object)
        {
            for (k, cap) in caps {
                if out.contains_key(k) {
                    continue;
                }
                let page = cap.get("page").and_then(PlayerJson::as_u64).unwrap_or(1001) as u32;
                let pos = cap
                    .get("position")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(1) as u32;
                let bt = cap
                    .get("begin_time")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(now_ts);
                let ext = cap
                    .get("extend_num")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(0) as u32;
                if let PlayerJson::Object(rec) =
                    build_shared_pit_record(p, p.uid, page, pos, bt, 0, ext, bonus)
                {
                    if is_shared_pit_active(&rec, now_ts) {
                        out.insert(k.clone(), rec);
                    }
                }
            }
        }
    }
    out
}

pub(super) fn save_shared_mine_pits(
    store: &mut PlayerStore,
    is_cs: bool,
    is_tm: bool,
    pits: &BTreeMap<String, BTreeMap<String, PlayerJson>>,
    now_ts: u64,
) {
    let kv_key = shared_mine_kv_key(is_cs, is_tm);
    let root = PlayerJson::Object(
        pits.iter()
            .map(|(k, v)| (k.clone(), PlayerJson::Object(v.clone())))
            .collect(),
    );
    let _ = store.set_kv_json(kv_key, &root.to_json_string(), now_ts);
}

fn resolve_mine_guild(
    gameplay: &GameplayEngine,
    uid: u64,
    fallback_gid: u64,
) -> (u64, String, i32) {
    if let Some(cg) = gameplay.cross_guild.get_guild_for_player(uid) {
        return (cg.guild_id, cg.guild_name.clone(), cg.guild_icon as i32);
    }
    if fallback_gid > 0 {
        if let Some(cg) = gameplay.cross_guild.all_guilds().get(&fallback_gid) {
            return (cg.guild_id, cg.guild_name.clone(), cg.guild_icon as i32);
        }
    }
    (fallback_gid, String::new(), 0)
}

pub(super) fn build_shared_mine_pit_dto(
    store: &PlayerStore,
    gameplay: &GameplayEngine,
    pit: &BTreeMap<String, PlayerJson>,
    is_cs: bool,
    state_key: &str,
) -> Value {
    let occ_uid = pit
        .get("occupant_uid")
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0);
    let page = pit
        .get("page")
        .or_else(|| pit.get("domain_id"))
        .and_then(PlayerJson::as_i64)
        .unwrap_or(1001) as i32;
    let position = pit
        .get("position")
        .or_else(|| pit.get("pit_id"))
        .and_then(PlayerJson::as_i64)
        .unwrap_or(1) as i32;
    let begin_time = pit
        .get("begin_time")
        .or_else(|| pit.get("occupy_time"))
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0);
    let protect_time = pit
        .get("protect_time")
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0);
    let extend_num = pit
        .get("extend_num")
        .and_then(PlayerJson::as_i64)
        .unwrap_or(0) as i32;

    if let Some(live) = store.get_player(occ_uid) {
        let bonus = mine_tech_bonus(live.va_config.get(state_key));
        return build_mine_capture_dto_ext(
            live,
            gameplay,
            occ_uid,
            is_cs,
            bonus,
            page,
            position,
            begin_time,
            protect_time,
            extend_num,
        );
    }

    let wire_pid = pit
        .get("pid")
        .and_then(PlayerJson::as_str)
        .map(str::to_owned)
        .or_else(|| {
            pit.get("pid")
                .and_then(PlayerJson::as_u64)
                .map(|n| n.to_string())
        })
        .unwrap_or_else(|| occ_uid.to_string());
    let uname = pit
        .get("uname")
        .and_then(PlayerJson::as_str)
        .unwrap_or("ChủMỏ")
        .to_owned();
    let level = pit.get("level").and_then(PlayerJson::as_i64).unwrap_or(1) as i32;
    let fc = pit
        .get("fight_force")
        .and_then(PlayerJson::as_u64)
        .unwrap_or(1_000);
    let utid = pit.get("utid").and_then(PlayerJson::as_i64).unwrap_or(1) as i32;
    let dress_id = pit
        .get("dress_id")
        .and_then(PlayerJson::as_i64)
        .unwrap_or(0) as i32;
    let stored_guild_id = pit
        .get("guild_id")
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0);
    let (guild_id, guild_name, guild_icon) = resolve_mine_guild(gameplay, occ_uid, stored_guild_id);
    let server_id = pit
        .get("server_id")
        .and_then(PlayerJson::as_i64)
        .unwrap_or(1) as i32;
    let bonus = pit.get("bonus").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;

    if is_cs {
        let va_extra = vmap!(
            "uname" => uname,
            "level" => level,
            "quality" => 1,
            "dressId" => dress_id,
            "fightForce" => fc,
            "guildName" => guild_name,
            "guildIcon" => guild_icon,
            "uid" => occ_uid as i32,
            "utid" => utid,
            "bonus" => bonus,
        );
        vmap!(
            "domain_id" => page,
            "pit_id" => position,
            "occupant_uid" => occ_uid as i32,
            "page" => page,
            "position" => position,
            "server_id" => server_id,
            "pid" => wire_pid,
            "occupy_time" => begin_time,
            "begin_time" => begin_time,
            "protect_time" => protect_time,
            "extend_num" => extend_num,
            "guild_id" => guild_id,
            "group_id" => 1,
            "va_extra" => va_extra,
        )
    } else {
        vmap!(
            "domain_id" => page,
            "pit_id" => position,
            "occupant_uid" => occ_uid as i32,
            "uid" => occ_uid as i32,
            "pid" => wire_pid,
            "uname" => uname,
            "utid" => utid,
            "level" => level,
            "fight_force" => fc,
            "page" => page,
            "position" => position,
            "occupy_time" => begin_time,
            "begin_time" => begin_time,
            "protect_time" => protect_time,
            "extend_num" => extend_num,
            "guild_id" => guild_id,
            "guild" => guild_name,
            "guild_icon" => guild_icon,
            "bonus" => bonus,
            "quality" => 1,
            "dress_id" => dress_id,
        )
    }
}

#[allow(clippy::too_many_arguments)]
pub(super) fn build_mine_capture_dto_ext(
    p: &PlayerProfile,
    gameplay: &GameplayEngine,
    uid: u64,
    is_cs: bool,
    bonus: i32,
    page: i32,
    position: i32,
    begin_time: u64,
    protect_time: u64,
    extend_num: i32,
) -> Value {
    let wire_pid = p.pid.clone();
    let (eff_guild, guild_name, guild_icon) =
        resolve_mine_guild(gameplay, uid, p.guild_id.max(p.cross_guild_id));
    if is_cs {
        let va_extra = vmap!(
            "uname" => p.uname.clone(),
            "level" => p.level as i32,
            "quality" => 1,
            "dressId" => p.dress_id as i32,
            "fightForce" => p.fc,
            "guildName" => guild_name,
            "guildIcon" => guild_icon,
            "uid" => uid as i32,
            "utid" => p.utid as i32,
            "bonus" => bonus,
        );
        vmap!(
            "domain_id" => page,
            "pit_id" => position,
            "occupant_uid" => uid as i32,
            "page" => page,
            "position" => position,
            "server_id" => p.server_id.max(1) as i32,
            "pid" => wire_pid,
            "occupy_time" => begin_time,
            "begin_time" => begin_time,
            "protect_time" => protect_time,
            "extend_num" => extend_num,
            "guild_id" => eff_guild,
            "group_id" => 1,
            "va_extra" => va_extra,
        )
    } else {
        vmap!(
            "domain_id" => page,
            "pit_id" => position,
            "occupant_uid" => uid as i32,
            "uid" => uid as i32,
            "pid" => wire_pid,
            "uname" => p.uname.clone(),
            "utid" => p.utid as i32,
            "level" => p.level as i32,
            "fight_force" => p.fc,
            "page" => page,
            "position" => position,
            "occupy_time" => begin_time,
            "begin_time" => begin_time,
            "protect_time" => protect_time,
            "extend_num" => extend_num,
            "guild_id" => eff_guild,
            "guild" => guild_name,
            "guild_icon" => guild_icon,
            "bonus" => bonus,
            "quality" => 1,
            "dress_id" => p.dress_id as i32,
        )
    }
}

pub(super) fn build_mine_clear_dto(is_cs: bool, page: i32, position: i32) -> Value {
    if is_cs {
        vmap!(
            "page" => page, "position" => position, "server_id" => 0, "pid" => 0,
            "begin_time" => 0, "extend_num" => 0, "guild_id" => 0, "group_id" => 0,
            "va_extra" => Value::empty_array(),
        )
    } else {
        vmap!(
            "uid" => 0, "pid" => 0, "uname" => "", "utid" => 1, "level" => 0, "fight_force" => 0,
            "page" => page, "position" => position, "begin_time" => 0, "extend_num" => 0,
            "guild_id" => 0, "guild" => "", "guild_icon" => 0, "bonus" => 0, "quality" => 1, "dress_id" => 0,
        )
    }
}

pub(super) fn mine_refresh_push(
    is_cs: bool,
    is_tm: bool,
    payload: Value,
    now_i64: i64,
) -> S2cEnvelope {
    let cb = match (is_cs, is_tm) {
        (true, true) => "tmRe.worldMine.refreshMine",
        (true, false) => "re.worldMine.refreshMine",
        (false, true) => "tmRe.mine.refreshMine",
        (false, false) => "re.mine.refreshMine",
    };
    S2cEnvelope::push(cb, payload).with_time(now_i64)
}

pub(crate) fn collect_town_peer_pushes(
    gameplay: &mut GameplayEngine,
    uid: u64,
    now_ts: u64,
    now_i64: i64,
) -> Vec<(u64, S2cEnvelope)> {
    let Some(gp) = gameplay.players.get(&uid) else {
        return Vec::new();
    };
    gameplay
        .town
        .sync_player_appearance(gp, now_ts)
        .into_iter()
        .map(|(t_uid, pkt)| {
            (
                t_uid,
                S2cEnvelope::push(pkt.callback_name, dto_to_amf3(&pkt.ret, true))
                    .with_time(now_i64),
            )
        })
        .collect()
}
