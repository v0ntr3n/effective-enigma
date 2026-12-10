use std::collections::BTreeMap;

use gserver_player::{JsonValue as PlayerJson, PlayerProfile};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

#[derive(Debug, Clone)]
pub struct SecondaryGatewayGrant {
    pub uid: u64,
    pub pid: String,
    pub is_super_map: bool,
    pub token: String,
    pub expires_at: u64,
}

#[derive(Debug, Clone)]
pub struct HeroEvalEntry {
    pub eid: u32,
    pub sender_uid: u64,
    pub sender_uname: String,
    pub sender_utid: u32,
    pub message: String,
    pub praise: u32,
    pub negative: u32,
    pub praised_uids: std::collections::BTreeSet<u64>,
}

/// Output envelopes returned by world-level RPC handlers.
pub struct WorldRpcOutput {
    pub caller_envelopes: Vec<S2cEnvelope>,
    pub peer_envelopes: Vec<(u64, S2cEnvelope)>,
}

pub fn ok_reply(req: &RpcRequest, session_token: &str, ret: Value, now_i64: i64) -> WorldRpcOutput {
    let mut env = S2cEnvelope::ok_response(&req.callback_name, ret).with_time(now_i64);
    if !session_token.is_empty() {
        env = env.with_token(session_token.to_string());
    }
    WorldRpcOutput {
        caller_envelopes: vec![env],
        peer_envelopes: Vec::new(),
    }
}

pub fn err_reply(req: &RpcRequest, code: &str, now_i64: i64) -> WorldRpcOutput {
    let env = S2cEnvelope::error_response(&req.callback_name, code).with_time(now_i64);
    WorldRpcOutput {
        caller_envelopes: vec![env],
        peer_envelopes: Vec::new(),
    }
}

pub fn collect_all_persisted_profiles(store: &gserver_player::PlayerStore) -> Vec<PlayerProfile> {
    store.all_players().cloned().collect()
}

#[derive(Debug, Default, Clone)]
pub(super) struct HeroLegendStronghRec {
    pub(super) is_pass: bool,
    pub(super) star_status: u32,
    pub(super) box_reward: bool,
}

#[derive(Debug, Clone, Default)]
pub(super) struct HeroLegendChapterRec {
    pub(super) star: u32,
    pub(super) prize: u32,
    pub(super) is_pass: bool,
    pub(super) stronghs: BTreeMap<u32, HeroLegendStronghRec>,
}

#[derive(Debug, Clone)]
pub(super) struct HeroLegendCopyState {
    pub(super) day_key: u64,
    pub(super) attack_num: u32,
    pub(super) chapters: BTreeMap<u32, HeroLegendChapterRec>,
}

pub(super) fn load_hero_legend_copy_state(
    profile: Option<&gserver_player::PlayerProfile>,
    day_key: u64,
) -> HeroLegendCopyState {
    let mut state = HeroLegendCopyState {
        day_key,
        attack_num: 0,
        chapters: BTreeMap::new(),
    };
    if let Some(obj) = profile
        .and_then(|p| p.raffle_state.get("hero_legend_copy"))
        .and_then(PlayerJson::as_object)
    {
        let saved_day = obj
            .get("day_key")
            .and_then(PlayerJson::as_u64)
            .unwrap_or(day_key);
        if saved_day == day_key {
            state.attack_num = obj
                .get("attack_num")
                .and_then(PlayerJson::as_u64)
                .unwrap_or(0) as u32;
        }
        if let Some(ch_map) = obj.get("chapters").and_then(PlayerJson::as_object) {
            for (k, v) in ch_map {
                let Ok(chap_id) = k.parse::<u32>() else {
                    continue;
                };
                let Some(co) = v.as_object() else { continue };
                let mut rec = HeroLegendChapterRec {
                    star: co.get("star").and_then(PlayerJson::as_u64).unwrap_or(0) as u32,
                    prize: co.get("prize").and_then(PlayerJson::as_u64).unwrap_or(0) as u32,
                    is_pass: co.get("is_pass").and_then(PlayerJson::as_u64).unwrap_or(0) != 0,
                    stronghs: BTreeMap::new(),
                };
                if let Some(sm) = co.get("stronghs").and_then(PlayerJson::as_object) {
                    for (sk, sv) in sm {
                        let Ok(sid) = sk.parse::<u32>() else { continue };
                        let Some(so) = sv.as_object() else { continue };
                        rec.stronghs.insert(
                            sid,
                            HeroLegendStronghRec {
                                is_pass: so
                                    .get("is_pass")
                                    .and_then(PlayerJson::as_u64)
                                    .unwrap_or(0)
                                    != 0,
                                star_status: so
                                    .get("star_status")
                                    .and_then(PlayerJson::as_u64)
                                    .unwrap_or(0)
                                    as u32,
                                box_reward: so
                                    .get("box_reward")
                                    .and_then(PlayerJson::as_u64)
                                    .unwrap_or(0)
                                    != 0,
                            },
                        );
                    }
                }
                state.chapters.insert(chap_id, rec);
            }
        }
    }
    state.chapters.entry(7001).or_default();
    state
}

pub(super) fn save_hero_legend_copy_state(
    profile: &mut gserver_player::PlayerProfile,
    st: &HeroLegendCopyState,
) {
    let mut ch_obj = BTreeMap::new();
    for (&chap_id, ch) in &st.chapters {
        let mut s_obj = BTreeMap::new();
        for (&sid, s) in &ch.stronghs {
            let mut sm = BTreeMap::new();
            sm.insert("is_pass".to_owned(), PlayerJson::from(u32::from(s.is_pass)));
            sm.insert("star_status".to_owned(), PlayerJson::from(s.star_status));
            sm.insert(
                "box_reward".to_owned(),
                PlayerJson::from(u32::from(s.box_reward)),
            );
            s_obj.insert(sid.to_string(), PlayerJson::Object(sm));
        }
        let mut cm = BTreeMap::new();
        cm.insert("star".to_owned(), PlayerJson::from(ch.star));
        cm.insert("prize".to_owned(), PlayerJson::from(ch.prize));
        cm.insert(
            "is_pass".to_owned(),
            PlayerJson::from(u32::from(ch.is_pass)),
        );
        cm.insert("stronghs".to_owned(), PlayerJson::Object(s_obj));
        ch_obj.insert(chap_id.to_string(), PlayerJson::Object(cm));
    }
    let mut root = BTreeMap::new();
    root.insert("day_key".to_owned(), PlayerJson::from(st.day_key));
    root.insert("attack_num".to_owned(), PlayerJson::from(st.attack_num));
    root.insert("chapters".to_owned(), PlayerJson::Object(ch_obj));
    profile
        .raffle_state
        .insert("hero_legend_copy".to_owned(), PlayerJson::Object(root));
}

pub(super) fn apply_praise_counts_to_rank_amf3(val: &mut Value, counts: &BTreeMap<String, u64>) {
    if counts.is_empty() {
        return;
    }
    if let Value::Array { dense, assoc } = val {
        // Check if this map itself is a player rank row (has `uid` or `pid`)
        let row_uid = assoc
            .iter()
            .find(|(k, _)| k == "uid")
            .and_then(|(_, v)| v.as_i64())
            .filter(|&n| n > 0)
            .map(|n| n as u64);
        let row_sid = assoc
            .iter()
            .find(|(k, _)| k == "server_id")
            .and_then(|(_, v)| v.as_i64())
            .unwrap_or(0)
            .max(0) as u32;
        let row_pid = assoc
            .iter()
            .find(|(k, _)| k == "pid")
            .and_then(|(_, v)| v.as_str())
            .map(ToOwned::to_owned);
        let mut delta = 0u64;
        if let Some(u) = row_uid {
            delta = delta.saturating_add(counts.get(&format!("uid:{u}")).copied().unwrap_or(0));
        }
        if let Some(ref pid) = row_pid {
            delta = delta.saturating_add(
                counts
                    .get(&format!("sp:{row_sid}:{pid}"))
                    .copied()
                    .unwrap_or(0),
            );
        }
        if delta > 0 {
            if let Some((_, pval)) = assoc.iter_mut().find(|(k, _)| k == "praised_num") {
                let base = pval.as_i64().unwrap_or(0).max(0) as u64;
                *pval = Value::Int(base.saturating_add(delta) as i32);
            } else {
                assoc.push(("praised_num".to_owned(), Value::Int(delta as i32)));
            }
        }
        for item in dense.iter_mut() {
            apply_praise_counts_to_rank_amf3(item, counts);
        }
        for (_, v) in assoc.iter_mut() {
            apply_praise_counts_to_rank_amf3(v, counts);
        }
    }
}

pub fn format_open_server_time_for_ts(unix_secs: u64) -> String {
    let days = (unix_secs / 86_400) as i64;
    let z = days + 719_468;
    let era = if z >= 0 { z } else { z - 146_096 } / 146_097;
    let doe = (z - era * 146_097) as u64;
    let yoe = (doe - doe / 1_460 + doe / 36_524 - doe / 146_096) / 365;
    let y = (yoe as i64) + era * 400;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    let y = if m <= 2 { y + 1 } else { y };
    format!("{y:04}{m:02}{d:02}080000")
}

pub fn normalize_live_server_open_time(raw: &str, now_ts: u64) -> String {
    if raw.len() < 14
        || !raw.bytes().take(14).all(|b| b.is_ascii_digit())
        || matches!(raw, "20261124080000" | "20261124090000")
    {
        format_open_server_time_for_ts(now_ts)
    } else {
        raw[..14].to_string()
    }
}
