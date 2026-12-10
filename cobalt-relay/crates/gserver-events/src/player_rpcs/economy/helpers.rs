use crate::rpc_ctx::*;
use gserver_gameplay::state_sync::player_json_to_amf3;
use gserver_player::{BagType, JsonValue as PlayerJson, PlayerProfile};
use gserver_protocol::{S2cEnvelope, Value};
use std::collections::BTreeMap;

pub(super) fn has_composable_treasure_candidate(p: &PlayerProfile, cands: &[u32]) -> bool {
    let used = p
        .inventory
        .bags
        .get(&BagType::Treasure)
        .map_or(0, BTreeMap::len) as u32;
    let max_grids = p
        .inventory
        .grid_max_num
        .get(&BagType::Treasure)
        .copied()
        .unwrap_or_else(|| BagType::Treasure.default_max_grids());
    if used >= max_grids {
        return false;
    }
    cands.iter().any(|&treasure_tid| {
        let offset = treasure_tid.saturating_sub(180_000);
        if p.inventory.count_by_template(3_200_000 + offset) >= 20 {
            return true;
        }
        [
            400_000_000u32.saturating_add(offset.saturating_mul(10)),
            3_200_000u32.saturating_add(offset.saturating_mul(10)),
        ]
        .into_iter()
        .any(|base| {
            (1..=6u32)
                .filter(|&part| p.inventory.count_by_template(base.saturating_add(part)) > 0)
                .count()
                >= 3
        })
    })
}

pub(super) fn build_costume_unlock_pushes(
    profile: &PlayerProfile,
    drop: &PlayerJson,
    is_tm: bool,
    now_i64: i64,
) -> Vec<S2cEnvelope> {
    let mut pushes = Vec::new();
    if let Some(dress_obj) = drop.get("dress").and_then(PlayerJson::as_object) {
        let cb = if is_tm {
            "re.tmDress.addDress"
        } else {
            "re.dress.addDress"
        };
        for k in dress_obj.keys() {
            if let Ok(fid) = k.parse::<i32>() {
                pushes.push(
                    S2cEnvelope::push(cb, Value::dense_array(vec![Value::Int(fid)]))
                        .with_time(now_i64),
                );
            }
        }
    }
    if let Some(dh_obj) = drop.get("dress_hero").and_then(PlayerJson::as_object) {
        let ids: Vec<Value> = dh_obj
            .keys()
            .filter_map(|k| k.parse::<i32>().ok().map(Value::Int))
            .collect();
        if !ids.is_empty() {
            let cb = if is_tm {
                "re.tmDresshero.addDress"
            } else {
                "re.dresshero.addDress"
            };
            pushes.push(S2cEnvelope::push(cb, Value::dense_array(ids)).with_time(now_i64));
        }
    }
    if let Some(sk_obj) = drop.get("hero_skin").and_then(PlayerJson::as_object) {
        let skins_cfg = profile
            .va_config
            .get("hero_skins")
            .and_then(PlayerJson::as_object);
        let mut entries = Vec::new();
        for k in sk_obj.keys() {
            if let Ok(sid) = k.parse::<i32>() {
                let num = skins_cfg
                    .and_then(|m| m.get(k))
                    .and_then(|o| o.get("num"))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0) as i32;
                entries.push((k.clone(), vmap!("skin_id" => sid, "num" => num)));
            }
        }
        if !entries.is_empty() {
            let cb = if is_tm {
                "re.tmHeroSkin.addSkin"
            } else {
                "re.heroSkin.addSkin"
            };
            pushes.push(S2cEnvelope::push(cb, Value::map(entries)).with_time(now_i64));
        }
    }
    if let Some(ht_obj) = drop.get("hero_title").and_then(PlayerJson::as_object) {
        let titles_cfg = profile
            .va_config
            .get("hero_titles")
            .and_then(PlayerJson::as_object);
        let mut entries = Vec::new();
        for k in ht_obj.keys() {
            let dup_num = titles_cfg
                .and_then(|m| m.get(k))
                .and_then(|o| o.get("last_dup"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(0) as i32;
            entries.push((k.clone(), vmap!("data" => 1, "num" => dup_num)));
        }
        if !entries.is_empty() {
            let cb = if is_tm {
                "re.tmHeroTitle.getNewHeroTitle"
            } else {
                "re.heroTitle.getNewHeroTitle"
            };
            pushes.push(S2cEnvelope::push(cb, Value::map(entries)).with_time(now_i64));
        }
    }
    pushes
}

pub(super) fn ensure_collection_state_obj(
    p: &mut gserver_player::PlayerProfile,
) -> &mut BTreeMap<String, PlayerJson> {
    let entry = p
        .va_config
        .entry("collection_state".to_owned())
        .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
    if !matches!(entry, PlayerJson::Object(_)) {
        *entry = PlayerJson::Object(BTreeMap::new());
    }
    match entry {
        PlayerJson::Object(m) => m,
        _ => unreachable!(),
    }
}

pub(super) fn build_collection_info_amf3(p: &gserver_player::PlayerProfile, today: u64) -> Value {
    let root = p
        .va_config
        .get("collection_state")
        .and_then(PlayerJson::as_object);
    let unlocked = root
        .and_then(|r| r.get("unlocked"))
        .and_then(PlayerJson::as_object);
    let score_pages = root
        .and_then(|r| r.get("scoreRewardStatus"))
        .and_then(PlayerJson::as_object);
    let liked_status = root
        .and_then(|r| r.get("likedRewardStatus"))
        .and_then(PlayerJson::as_object);
    let liked_num = root
        .and_then(|r| r.get("likedNum"))
        .and_then(PlayerJson::as_i64)
        .unwrap_or(0) as i32;
    let like_day = root
        .and_then(|r| r.get("likeDay"))
        .and_then(PlayerJson::as_u64)
        .unwrap_or(0);
    let today_like = if like_day == today {
        root.and_then(|r| r.get("todayLikeNum"))
            .and_then(PlayerJson::as_i64)
            .unwrap_or(0) as i32
    } else {
        0
    };

    let mut entries: Vec<(String, Value)> = (1..=10u32)
        .map(|i| {
            let k = i.to_string();
            let v = unlocked
                .and_then(|u| u.get(&k))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            (k, v)
        })
        .collect();
    let pages = Value::map((1..=5u32).map(|i| {
        let pk = format!("page_{i}");
        let v = score_pages
            .and_then(|sp| sp.get(&pk))
            .map(player_json_to_amf3)
            .unwrap_or_else(Value::empty_array);
        (pk, v)
    }));
    let liked_amf = liked_status
        .map(|m| player_json_to_amf3(&PlayerJson::Object(m.clone())))
        .unwrap_or_else(Value::empty_array);
    entries.extend([
        ("scoreRewardStatus".into(), pages),
        ("likedRewardStatus".into(), liked_amf),
        ("likedNum".into(), Value::Int(liked_num)),
        ("todayLikeNum".into(), Value::Int(today_like)),
    ]);
    Value::map(entries)
}

const PRAISE_COUNTS_KV_KEY: &str = "praise_counts_v1";

pub fn load_praise_counts(store: &gserver_player::PlayerStore) -> BTreeMap<String, u64> {
    let Ok(Some(raw)) = store.get_kv_json(PRAISE_COUNTS_KV_KEY) else {
        return BTreeMap::new();
    };
    let Ok(PlayerJson::Object(map)) = gserver_player::JsonValue::parse(&raw) else {
        return BTreeMap::new();
    };
    map.into_iter()
        .filter_map(|(k, v)| v.as_u64().map(|n| (k, n)))
        .collect()
}

pub(super) fn increment_praise_count_kv(
    store: &mut gserver_player::PlayerStore,
    key: &str,
    now_ts: u64,
) {
    let mut counts = load_praise_counts(store);
    let next = counts.get(key).copied().unwrap_or(0).saturating_add(1);
    counts.insert(key.to_owned(), next);
    let obj: BTreeMap<String, PlayerJson> = counts
        .into_iter()
        .map(|(k, v)| (k, PlayerJson::from(v)))
        .collect();
    let payload = PlayerJson::Object(obj).to_json_string();
    let _ = store.set_kv_json(PRAISE_COUNTS_KV_KEY, &payload, now_ts);
}

pub(super) fn bump_player_praised_num(
    store: &mut gserver_player::PlayerStore,
    target_uid: u64,
    now_ts: u64,
) {
    if store.get_player(target_uid).is_none() {
        return;
    }
    let _ = store.mutate_player(target_uid, now_ts, |tp| {
        let cur = tp
            .va_config
            .get("praised_num")
            .and_then(PlayerJson::as_u64)
            .unwrap_or(0);
        tp.va_config.insert(
            "praised_num".into(),
            PlayerJson::from(cur.saturating_add(1)),
        );
        Ok(())
    });
}

pub(super) fn ensure_praise_state_obj(
    p: &mut gserver_player::PlayerProfile,
    today: u64,
) -> &mut BTreeMap<String, PlayerJson> {
    let entry = p
        .va_config
        .entry("praise_state".to_owned())
        .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
    let needs_reset = entry
        .as_object()
        .and_then(|m| m.get("day"))
        .and_then(PlayerJson::as_u64)
        != Some(today);
    if needs_reset {
        *entry = PlayerJson::Object(BTreeMap::from([
            ("day".into(), PlayerJson::from(today)),
            ("praise_num".into(), PlayerJson::from(0u32)),
            ("va_praise".into(), PlayerJson::Object(BTreeMap::new())),
            ("va_wff_praise".into(), PlayerJson::Array(Vec::new())),
        ]));
    }
    match entry {
        PlayerJson::Object(m) => m,
        _ => unreachable!(),
    }
}

pub(super) fn build_praise_info_amf3(p: &gserver_player::PlayerProfile, today: u64) -> Value {
    let root = p
        .va_config
        .get("praise_state")
        .and_then(PlayerJson::as_object);
    let same_day = root.and_then(|m| m.get("day")).and_then(PlayerJson::as_u64) == Some(today);
    if !same_day {
        return Value::map([
            ("praise_num", Value::Int(0)),
            ("va_praise", Value::empty_array()),
            ("va_wff_praise", Value::empty_array()),
        ]);
    }
    let m = root.expect("verified");
    let praise_num = m
        .get("praise_num")
        .and_then(PlayerJson::as_i64)
        .unwrap_or(0) as i32;
    let va_praise = m
        .get("va_praise")
        .map(player_json_to_amf3)
        .unwrap_or_else(Value::empty_array);
    let va_wff = m
        .get("va_wff_praise")
        .map(player_json_to_amf3)
        .unwrap_or_else(Value::empty_array);
    Value::map([
        ("praise_num", Value::Int(praise_num)),
        ("va_praise", va_praise),
        ("va_wff_praise", va_wff),
    ])
}

pub(super) fn ensure_wc_praise_obj(
    p: &mut gserver_player::PlayerProfile,
    today: u64,
) -> &mut BTreeMap<String, PlayerJson> {
    let entry = p
        .va_config
        .entry("world_champion_praise".to_owned())
        .or_insert_with(|| PlayerJson::Object(BTreeMap::new()));
    let needs_reset = entry
        .as_object()
        .and_then(|m| m.get("day"))
        .and_then(PlayerJson::as_u64)
        != Some(today);
    if needs_reset {
        *entry = PlayerJson::Object(BTreeMap::from([
            ("day".into(), PlayerJson::from(today)),
            ("praise_use_num".into(), PlayerJson::from(0u32)),
            ("va_praise".into(), PlayerJson::Array(Vec::new())),
        ]));
    }
    match entry {
        PlayerJson::Object(m) => m,
        _ => unreachable!(),
    }
}

pub(super) fn read_world_champion_praise_amf3(
    p: &gserver_player::PlayerProfile,
    today: u64,
) -> (i32, Value) {
    let Some(m) = p
        .va_config
        .get("world_champion_praise")
        .and_then(PlayerJson::as_object)
    else {
        return (0, Value::empty_array());
    };
    if m.get("day").and_then(PlayerJson::as_u64) != Some(today) {
        return (0, Value::empty_array());
    }
    let num = m
        .get("praise_use_num")
        .and_then(PlayerJson::as_i64)
        .unwrap_or(0) as i32;
    let arr = m
        .get("va_praise")
        .map(player_json_to_amf3)
        .unwrap_or_else(Value::empty_array);
    (num, arr)
}
