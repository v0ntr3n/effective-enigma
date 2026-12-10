//! `PlayerRaffleState <-> PlayerProfile::raffle_state` persistence codecs.

use std::collections::{BTreeMap, BTreeSet};

use gserver_player::{JsonValue as PlayerJson, PlayerProfile};

use crate::shop_pub::PlayerRaffleState;

// ============================================================================
// `PlayerRaffleState <-> profile.raffle_state` WAL Persistence (`B-19`)
// ============================================================================

fn set_to_json_array(set: &BTreeSet<u32>) -> PlayerJson {
    PlayerJson::Array(set.iter().copied().map(PlayerJson::from).collect())
}

fn json_array_to_set(val: Option<&PlayerJson>) -> BTreeSet<u32> {
    val.and_then(|v| v.as_array())
        .map(|arr| {
            arr.iter()
                .filter_map(|x| x.as_u64().map(|n| n as u32))
                .collect()
        })
        .unwrap_or_default()
}

fn va_hots_to_json(slots: &[(u32, [u32; 2]); 2]) -> PlayerJson {
    PlayerJson::Array(
        slots
            .iter()
            .map(|&(p, [s0, s1])| {
                PlayerJson::Array(vec![
                    PlayerJson::from(p),
                    PlayerJson::from(s0),
                    PlayerJson::from(s1),
                ])
            })
            .collect(),
    )
}

fn json_to_va_hots(
    val: Option<&PlayerJson>,
    default: [(u32, [u32; 2]); 2],
) -> [(u32, [u32; 2]); 2] {
    let Some(arr) = val.and_then(|v| v.as_array()) else {
        return default;
    };
    if arr.len() < 2 {
        return default;
    }
    let mut out = default;
    for i in 0..2 {
        if let Some(sub) = arr[i].as_array() {
            if sub.len() >= 3 {
                let p = sub[0].as_u64().unwrap_or(0) as u32;
                let s0 = sub[1].as_u64().unwrap_or(0) as u32;
                let s1 = sub[2].as_u64().unwrap_or(0) as u32;
                out[i] = (p, [s0, s1]);
            }
        }
    }
    out
}

fn pair_to_json(pair: [u32; 2]) -> PlayerJson {
    PlayerJson::Array(vec![PlayerJson::from(pair[0]), PlayerJson::from(pair[1])])
}

fn json_to_pair(val: Option<&PlayerJson>, default: [u32; 2]) -> [u32; 2] {
    let Some(arr) = val.and_then(|v| v.as_array()) else {
        return default;
    };
    if arr.len() >= 2 {
        [
            arr[0].as_u64().unwrap_or(u64::from(default[0])) as u32,
            arr[1].as_u64().unwrap_or(u64::from(default[1])) as u32,
        ]
    } else {
        default
    }
}

/// Serializes `TavernRaffleEngine`'s `PlayerRaffleState` into `profile.raffle_state["tavern"]`
/// without clobbering `open_box_counts` or other entries stored in `profile.raffle_state`!
pub fn export_raffle_state_to_profile(st: &PlayerRaffleState, profile: &mut PlayerProfile) {
    let mut m = BTreeMap::new();
    m.insert("day_bucket".into(), PlayerJson::from(st.day_bucket));
    m.insert(
        "warrior_free_ready_at".into(),
        PlayerJson::from(st.warrior_free_ready_at),
    );
    m.insert(
        "warrior_free_left_today".into(),
        PlayerJson::from(st.warrior_free_left_today),
    );
    m.insert(
        "warrior_get_free_time".into(),
        PlayerJson::from(st.warrior_get_free_time),
    );
    m.insert(
        "divine_free_ready_at".into(),
        PlayerJson::from(st.divine_free_ready_at),
    );
    m.insert(
        "divine_free_used_today".into(),
        PlayerJson::from(st.divine_free_used_today),
    );
    m.insert(
        "divine_get_free_time".into(),
        PlayerJson::from(st.divine_get_free_time),
    );
    m.insert(
        "hot_free_ready_at".into(),
        PlayerJson::from(st.hot_free_ready_at),
    );
    m.insert("hot_free_used".into(), PlayerJson::from(st.hot_free_used));
    m.insert(
        "hot_get_free_time".into(),
        PlayerJson::from(st.hot_get_free_time),
    );
    m.insert(
        "red_free_ready_at".into(),
        PlayerJson::from(st.red_free_ready_at),
    );
    m.insert("red_free_used".into(), PlayerJson::from(st.red_free_used));
    m.insert(
        "red_get_free_time".into(),
        PlayerJson::from(st.red_get_free_time),
    );
    m.insert(
        "warrior_pity_counter".into(),
        PlayerJson::from(st.warrior_pity_counter),
    );
    m.insert(
        "divine_pity_counter".into(),
        PlayerJson::from(st.divine_pity_counter),
    );
    m.insert(
        "first_divine_ten_used".into(),
        PlayerJson::from(st.first_divine_ten_used),
    );
    m.insert("divine_luck".into(), PlayerJson::from(st.divine_luck));
    m.insert("hot_luck".into(), PlayerJson::from(st.hot_luck));
    m.insert("red_luck".into(), PlayerJson::from(st.red_luck));
    m.insert(
        "claimed_divine_boxes".into(),
        set_to_json_array(&st.claimed_divine_boxes),
    );
    m.insert(
        "claimed_hot_boxes".into(),
        set_to_json_array(&st.claimed_hot_boxes),
    );
    m.insert(
        "claimed_red_boxes".into(),
        set_to_json_array(&st.claimed_red_boxes),
    );
    m.insert("hot_spot_index".into(), PlayerJson::from(st.hot_spot_index));
    m.insert(
        "hot_refresh_count".into(),
        PlayerJson::from(st.hot_refresh_count),
    );
    m.insert("hot_num_today".into(), PlayerJson::from(st.hot_num_today));
    m.insert("red_num_today".into(), PlayerJson::from(st.red_num_today));
    m.insert("hot_va_hots".into(), va_hots_to_json(&st.hot_va_hots));
    m.insert("hot_next_pos".into(), pair_to_json(st.hot_next_pos));
    m.insert("red_va_hots".into(), va_hots_to_json(&st.red_va_hots));
    m.insert("red_next_pos".into(), pair_to_json(st.red_next_pos));
    m.insert(
        "recruitment_num".into(),
        PlayerJson::from(st.recruitment_num),
    );
    m.insert(
        "claimed_recruitment_tiers".into(),
        set_to_json_array(&st.claimed_recruitment_tiers),
    );
    profile
        .raffle_state
        .insert("tavern".into(), PlayerJson::Object(m));
}

/// Restores `PlayerRaffleState` from `profile.raffle_state["tavern"]` if previously persisted.
pub fn import_raffle_state_from_profile(profile: &PlayerProfile) -> Option<PlayerRaffleState> {
    let m = profile.raffle_state.get("tavern")?.as_object()?;
    let def = PlayerRaffleState::default();
    let u32_of = |k: &str, d: u32| m.get(k).and_then(|v| v.as_u64()).map_or(d, |n| n as u32);
    let u64_of = |k: &str, d: u64| m.get(k).and_then(|v| v.as_u64()).unwrap_or(d);
    let bool_of = |k: &str, d: bool| m.get(k).and_then(|v| v.as_bool()).unwrap_or(d);

    Some(PlayerRaffleState {
        day_bucket: u64_of("day_bucket", def.day_bucket),
        warrior_free_ready_at: u64_of("warrior_free_ready_at", def.warrior_free_ready_at),
        warrior_free_left_today: u32_of("warrior_free_left_today", def.warrior_free_left_today),
        warrior_get_free_time: u64_of("warrior_get_free_time", def.warrior_get_free_time),
        divine_free_ready_at: u64_of("divine_free_ready_at", def.divine_free_ready_at),
        divine_free_used_today: u32_of("divine_free_used_today", def.divine_free_used_today),
        divine_get_free_time: u64_of("divine_get_free_time", def.divine_get_free_time),
        hot_free_ready_at: u64_of("hot_free_ready_at", def.hot_free_ready_at),
        hot_free_used: u32_of("hot_free_used", def.hot_free_used),
        hot_get_free_time: u64_of("hot_get_free_time", def.hot_get_free_time),
        red_free_ready_at: u64_of("red_free_ready_at", def.red_free_ready_at),
        red_free_used: u32_of("red_free_used", def.red_free_used),
        red_get_free_time: u64_of("red_get_free_time", def.red_get_free_time),
        warrior_pity_counter: u32_of("warrior_pity_counter", def.warrior_pity_counter),
        divine_pity_counter: u32_of("divine_pity_counter", def.divine_pity_counter),
        first_divine_ten_used: bool_of("first_divine_ten_used", def.first_divine_ten_used),
        divine_luck: u32_of("divine_luck", def.divine_luck),
        hot_luck: u32_of("hot_luck", def.hot_luck),
        red_luck: u32_of("red_luck", def.red_luck),
        claimed_divine_boxes: json_array_to_set(m.get("claimed_divine_boxes")),
        claimed_hot_boxes: json_array_to_set(m.get("claimed_hot_boxes")),
        claimed_red_boxes: json_array_to_set(m.get("claimed_red_boxes")),
        hot_spot_index: u32_of("hot_spot_index", def.hot_spot_index),
        hot_refresh_count: u32_of("hot_refresh_count", def.hot_refresh_count),
        hot_num_today: u32_of("hot_num_today", def.hot_num_today),
        red_num_today: u32_of("red_num_today", def.red_num_today),
        hot_va_hots: json_to_va_hots(m.get("hot_va_hots"), def.hot_va_hots),
        hot_next_pos: json_to_pair(m.get("hot_next_pos"), def.hot_next_pos),
        red_va_hots: json_to_va_hots(m.get("red_va_hots"), def.red_va_hots),
        red_next_pos: json_to_pair(m.get("red_next_pos"), def.red_next_pos),
        recruitment_num: u32_of("recruitment_num", def.recruitment_num),
        claimed_recruitment_tiers: json_array_to_set(m.get("claimed_recruitment_tiers")),
    })
}
