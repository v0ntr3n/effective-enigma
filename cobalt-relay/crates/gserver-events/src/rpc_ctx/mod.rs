use gserver_data::GameDataStore;
use gserver_gameplay::engine::GameplayEngine;
use gserver_player::{
    BagDelta, BagItem, HeroInstance, JsonValue as PlayerJson, PlayerError, PlayerProfile,
    PlayerStore,
};
use gserver_protocol::{S2cEnvelope, Value};

use gserver_gameplay::state_sync::{
    player_json_to_amf3, profile_to_gameplay_state_with_store, u64_to_amf3,
};

pub struct PlayerRpcSuccess {
    pub ret: Value,
    pub caller_pushes: Vec<S2cEnvelope>,
    pub peer_pushes: Vec<(u64, S2cEnvelope)>,
    pub refresh_roles_pid: Option<String>,
}

pub(crate) type RpcResult = Option<Result<PlayerRpcSuccess, String>>;

pub(crate) trait IntoAmfVal {
    fn into_amf(self) -> Value;
}
impl IntoAmfVal for Value {
    fn into_amf(self) -> Value {
        self
    }
}
impl IntoAmfVal for bool {
    fn into_amf(self) -> Value {
        Value::Bool(self)
    }
}
impl IntoAmfVal for i32 {
    fn into_amf(self) -> Value {
        Value::Int(self)
    }
}
impl IntoAmfVal for u64 {
    fn into_amf(self) -> Value {
        u64_to_amf3(self)
    }
}
impl IntoAmfVal for &str {
    fn into_amf(self) -> Value {
        Value::String(self.to_string())
    }
}
impl IntoAmfVal for String {
    fn into_amf(self) -> Value {
        Value::String(self)
    }
}

macro_rules! vmap {
    ($($k:expr => $v:expr),+ $(,)?) => {
        Value::map([$(($k, $crate::rpc_ctx::IntoAmfVal::into_amf($v))),+])
    };
}
pub(crate) use vmap;

#[inline]
pub(crate) fn rpc_ok(ret: Value) -> RpcResult {
    rpc_ok_with_pushes(ret, Vec::new())
}

#[inline]
pub(crate) fn rpc_ok_with_pushes(ret: Value, caller_pushes: Vec<S2cEnvelope>) -> RpcResult {
    Some(Ok(PlayerRpcSuccess {
        ret,
        caller_pushes,
        peer_pushes: Vec::new(),
        refresh_roles_pid: None,
    }))
}

#[inline]
pub(crate) fn rpc_ok_str() -> RpcResult {
    rpc_ok(Value::String("ok".into()))
}

#[inline]
pub(crate) fn rpc_ok_ret(status: &str) -> RpcResult {
    rpc_ok(vmap!("ret" => status))
}

#[inline]
pub(crate) fn rpc_err(code: impl Into<String>) -> RpcResult {
    Some(Err(code.into()))
}

pub(crate) struct RpcCtx<'a> {
    pub store: &'a mut PlayerStore,
    pub gameplay: &'a mut GameplayEngine,
    pub data_store: &'a GameDataStore,
    pub uid: u64,
    pub is_tm: bool,
    pub now_ts: u64,
    pub now_i64: i64,
}

impl<'a> RpcCtx<'a> {
    #[inline]
    pub fn clock(&self) -> gserver_player::LogicalClock {
        gserver_player::LogicalClock::from_unix_ts(self.now_ts)
    }

    #[inline]
    pub fn logical_day(&self) -> u64 {
        self.clock().logical_day()
    }

    #[inline]
    pub fn read_profile(&self, f: impl FnOnce(&PlayerProfile) -> Value) -> RpcResult {
        let Some(p) = self.store.get_player(self.uid) else {
            return rpc_err("player_missing");
        };
        rpc_ok(f(p))
    }

    #[inline]
    pub fn mutate_quiet<F>(&mut self, f: F) -> RpcResult
    where
        F: FnOnce(&mut PlayerProfile) -> Result<Value, PlayerError>,
    {
        match self.store.mutate_player(self.uid, self.now_ts, f) {
            Ok(ret) => rpc_ok(ret),
            Err(e) => rpc_err(map_player_err(e)),
        }
    }

    #[allow(clippy::too_many_arguments)]
    fn finish_sync_inner(
        &mut self,
        delta: Option<&BagDelta>,
        new_hids: &[u64],
        push_user: bool,
        extra_pushes: Vec<S2cEnvelope>,
        peer_pushes: Vec<(u64, S2cEnvelope)>,
        refresh_pid: bool,
        sync_cross_guild: bool,
        make_ret: impl FnOnce(&PlayerProfile) -> Value,
    ) -> RpcResult {
        resync_gameplay_with_store_opts(
            self.store,
            self.gameplay,
            self.data_store,
            self.uid,
            sync_cross_guild,
        );
        let updated = self.store.get_player(self.uid).expect("exists");
        let mut pushes = Vec::new();
        if let Some(hp) = build_new_heroes_env(updated, new_hids, self.is_tm, self.now_i64) {
            pushes.push(hp);
        }
        if let Some(bp) = delta.and_then(|d| build_bag_delta_env(d, self.is_tm, self.now_i64)) {
            pushes.push(bp);
        }
        pushes.extend(extra_pushes);
        if push_user {
            pushes.push(build_user_update_env(updated, self.is_tm, self.now_i64));
        }
        let refresh_roles_pid = refresh_pid.then(|| updated.pid.clone());
        Some(Ok(PlayerRpcSuccess {
            ret: make_ret(updated),
            caller_pushes: pushes,
            peer_pushes,
            refresh_roles_pid,
        }))
    }

    #[allow(clippy::too_many_arguments)]
    pub fn finish_sync(
        &mut self,
        delta: Option<&BagDelta>,
        new_hids: &[u64],
        push_user: bool,
        extra_pushes: Vec<S2cEnvelope>,
        peer_pushes: Vec<(u64, S2cEnvelope)>,
        refresh_pid: bool,
        make_ret: impl FnOnce(&PlayerProfile) -> Value,
    ) -> RpcResult {
        self.finish_sync_inner(
            delta,
            new_hids,
            push_user,
            extra_pushes,
            peer_pushes,
            refresh_pid,
            true,
            make_ret,
        )
    }

    pub fn finish_sync_bag_only(
        &mut self,
        delta: &BagDelta,
        make_ret: impl FnOnce(&PlayerProfile) -> Value,
    ) -> RpcResult {
        self.finish_sync_inner(
            Some(delta),
            &[],
            false,
            Vec::new(),
            Vec::new(),
            false,
            false,
            make_ret,
        )
    }

    pub fn finish_sync_appearance(
        &mut self,
        make_ret: impl FnOnce(&PlayerProfile) -> Value,
    ) -> RpcResult {
        resync_gameplay_with_store_opts(self.store, self.gameplay, self.data_store, self.uid, true);
        let peer_pushes = crate::player_rpcs::mine::collect_town_peer_pushes(
            self.gameplay,
            self.uid,
            self.now_ts,
            self.now_i64,
        );
        let updated = self.store.get_player(self.uid).expect("exists");
        let pushes = vec![build_user_update_env(updated, self.is_tm, self.now_i64)];
        let refresh_roles_pid = Some(updated.pid.clone());
        Some(Ok(PlayerRpcSuccess {
            ret: make_ret(updated),
            caller_pushes: pushes,
            peer_pushes,
            refresh_roles_pid,
        }))
    }

    pub fn mutate_sync<R, F, G>(&mut self, f: F, make_ret: G) -> RpcResult
    where
        F: FnOnce(&mut PlayerProfile) -> Result<(BagDelta, R), PlayerError>,
        G: FnOnce(&PlayerProfile, R) -> Value,
    {
        match self.store.mutate_player(self.uid, self.now_ts, f) {
            Ok((delta, out)) => self.finish_sync(
                Some(&delta),
                &[],
                true,
                Vec::new(),
                Vec::new(),
                false,
                |u| make_ret(u, out),
            ),
            Err(e) => rpc_err(map_player_err(e)),
        }
    }

    pub fn mutate_sync_ok<F>(&mut self, f: F) -> RpcResult
    where
        F: FnOnce(&mut PlayerProfile) -> Result<BagDelta, PlayerError>,
    {
        self.mutate_sync(|p| Ok((f(p)?, ())), |_, ()| Value::String("ok".into()))
    }

    pub fn mutate_sync_user<R, F, G>(&mut self, f: F, make_ret: G) -> RpcResult
    where
        F: FnOnce(&mut PlayerProfile) -> Result<R, PlayerError>,
        G: FnOnce(&PlayerProfile, R) -> Value,
    {
        match self.store.mutate_player(self.uid, self.now_ts, f) {
            Ok(out) => self.finish_sync(None, &[], true, Vec::new(), Vec::new(), false, |u| {
                make_ret(u, out)
            }),
            Err(e) => rpc_err(map_player_err(e)),
        }
    }

    pub fn mutate_sync_bag_only<R, F, G>(&mut self, f: F, make_ret: G) -> RpcResult
    where
        F: FnOnce(&mut PlayerProfile) -> Result<(BagDelta, R), PlayerError>,
        G: FnOnce(&PlayerProfile, R) -> Value,
    {
        match self.store.mutate_player(self.uid, self.now_ts, f) {
            Ok((delta, out)) => self.finish_sync_bag_only(&delta, |u| make_ret(u, out)),
            Err(e) => rpc_err(map_player_err(e)),
        }
    }
}

pub fn normalize_player_method(method: &str) -> (String, bool) {
    if let Some(rest) = method.strip_prefix("emExchange.") {
        return (format!("exchange.{rest}"), false);
    }
    if let Some(rest) = method.strip_prefix("tmEmExchange.") {
        return (format!("exchange.{rest}"), true);
    }
    if matches!(
        method,
        "tmActivityStarPlayOpen.getInfo"
            | "tmActivityStarPlayOpen.receiveGift"
            | "tmActivityStarPlaySignOpen.getInfo"
            | "tmActivityStarPlaySignOpen.receiveReward"
    ) {
        let stripped = method.strip_prefix("tm").unwrap();
        let mut chars = stripped.chars();
        let first = chars.next().unwrap().to_ascii_lowercase();
        return (format!("{first}{}", chars.as_str()), true);
    }
    if let Some(rest) = method.strip_prefix("tmSwitchFunc.") {
        return (format!("switchfunc.{rest}"), true);
    }
    if let Some(rest) = method.strip_prefix("tmImperialCity.") {
        return (format!("imperialcity.{rest}"), true);
    }
    if let Some(rest) = method.strip_prefix("imperialCity.") {
        return (format!("imperialcity.{rest}"), false);
    }
    if let Some(rest) = method.strip_prefix("tmPassCity.") {
        return (format!("passcity.{rest}"), true);
    }
    if let Some(rest) = method.strip_prefix("passCity.") {
        return (format!("passcity.{rest}"), false);
    }
    if let Some(rest) = method.strip_prefix("tmRobTreasure.") {
        return (format!("robtreasure.{rest}"), true);
    }
    if let Some(rest) = method.strip_prefix("robTreasure.") {
        return (format!("robtreasure.{rest}"), false);
    }
    if let Some(rest) = method.strip_prefix("tmFragSeize.") {
        return (format!("fragseize.{rest}"), true);
    }
    if let Some(rest) = method.strip_prefix("fragSeize.") {
        return (format!("fragseize.{rest}"), false);
    }
    for (tm_prefix, canon_prefix) in [
        ("tmBingFu.", "bingfu."),
        ("tmBingShu.", "bingshu."),
        ("tmGodAnimal.", "godanimal."),
        ("tmTopAnimal.", "topanimal."),
        ("tmGodArm.", "godarm."),
        ("tmHeroStar.", "herostar."),
        ("tmHeroBook.", "book."),
    ] {
        if let Some(rest) = method.strip_prefix(tm_prefix) {
            return (format!("{canon_prefix}{rest}"), true);
        }
    }
    if let Some(rest) = method.strip_prefix("tm") {
        let mut chars = rest.chars();
        if let Some(first) = chars.next().filter(char::is_ascii_uppercase) {
            let mut out = String::with_capacity(rest.len());
            out.push(first.to_ascii_lowercase());
            out.push_str(chars.as_str());
            return (out, true);
        }
    }
    (method.to_owned(), false)
}

pub(crate) fn map_player_err(err: PlayerError) -> String {
    match err {
        PlayerError::InsufficientCurrency { currency, .. } => {
            format!("insufficient_currency:{currency}")
        }
        PlayerError::InsufficientItemCount { .. } => "insufficient_item_count".to_string(),
        PlayerError::ItemNotFound(_) => "item_not_found".to_string(),
        PlayerError::BagFull { bag_type, .. } => format!("bag_full:{bag_type}"),
        PlayerError::HeroNotFound(_) => "hero_not_found".to_string(),
        PlayerError::HeroBagFull { .. } => "hero_bag_full".to_string(),
        PlayerError::ProtagonistCannotBeRemoved { .. } => {
            "protagonist_cannot_be_removed".to_string()
        }
        PlayerError::DuplicateHeroTemplateInSquad { .. } => "duplicate_htid_in_squad".to_string(),
        PlayerError::InvalidFormationSlot(_) => "invalid_formation_slot".to_string(),
        PlayerError::EquipTypeMismatch { .. } => "equip_type_mismatch".to_string(),
        PlayerError::InvalidParameter(msg) => {
            if msg.contains("protagonist level") {
                "protagonist_cannot_level_directly".to_string()
            } else if msg.contains("locked hero") {
                "locked_hero_cannot_sacrifice".to_string()
            } else if msg.contains("deployed hero") {
                "deployed_hero_cannot_sacrifice".to_string()
            } else if msg.contains("locked") {
                "item_is_locked".to_string()
            } else {
                format!("invalid_parameter:{msg}")
            }
        }
        other => format!("player_error:{other}"),
    }
}

pub fn build_user_update_env(profile: &PlayerProfile, is_tm: bool, now_i64: i64) -> S2cEnvelope {
    let cb = if is_tm {
        "tmUser.updateUser"
    } else {
        "user.updateUser"
    };
    S2cEnvelope::push(cb, player_json_to_amf3(&profile.to_vnsg2_user_update())).with_time(now_i64)
}

pub(crate) fn build_bag_delta_env(
    delta: &BagDelta,
    is_tm: bool,
    now_i64: i64,
) -> Option<S2cEnvelope> {
    if delta.is_empty() {
        return None;
    }
    let cb = if is_tm { "tmBag.update" } else { "bag.update" };
    Some(
        S2cEnvelope::push(cb, player_json_to_amf3(&delta.to_bag_update_payload()))
            .with_time(now_i64),
    )
}

pub(crate) fn bag_delta_from_upserted(upserted: Vec<BagItem>) -> BagDelta {
    let mut d = BagDelta::new();
    d.record_items(upserted);
    d
}

/// Grants authentic chapter first-pass rewards (`pillCopy` / `statueCopy` / `darkGoldCopy` /
/// `heroLegendCopy`) onto a [`PlayerProfile`], merging any item additions into `delta`.
pub(crate) fn grant_themed_copy_first_pass(
    p: &mut PlayerProfile,
    chapter_id: u32,
    now_ts: u64,
    delta: &mut BagDelta,
) -> Result<bool, PlayerError> {
    let triples = gserver_data::authentic_themed_copy_first_pass_reward(chapter_id);
    if triples.is_empty() {
        return Ok(false);
    }
    let mut granted = false;
    for rw in triples {
        if rw.rtype == 4 && rw.id > 0 && rw.qty > 0 {
            let (_, d) = p.add_item_with_delta(rw.id, rw.qty as u32, now_ts)?;
            delta.merge(d);
            granted = true;
        } else if let Some(ct) = gserver_player::CurrencyType::from_price_type(rw.rtype) {
            p.grant_currency(ct, rw.qty, now_ts);
            granted = true;
        }
    }
    Ok(granted)
}

pub(crate) fn hero_wire_amf3(h: &HeroInstance) -> Value {
    let mut j = h.to_vnsg2_hero_info();
    if let PlayerJson::Object(ref mut m) = j {
        if let Some(slots) = m.remove("va_inlay_slots") {
            m.insert("va_inlay".into(), slots);
        }
    }
    player_json_to_amf3(&j)
}

pub(crate) fn build_new_heroes_env(
    profile: &PlayerProfile,
    hids: &[u64],
    is_tm: bool,
    now_i64: i64,
) -> Option<S2cEnvelope> {
    if hids.is_empty() {
        return None;
    }
    let entries: Vec<(String, Value)> = hids
        .iter()
        .filter_map(|&hid| {
            profile
                .heroes
                .get(&hid)
                .map(|h| (hid.to_string(), hero_wire_amf3(h)))
        })
        .collect();
    if entries.is_empty() {
        return None;
    }
    let cb = if is_tm {
        "re.tmHero.new"
    } else {
        "re.hero.new"
    };
    Some(S2cEnvelope::push(cb, Value::map(entries)).with_time(now_i64))
}

pub(crate) const MAX_HISTORY_ENTRIES: usize = 50;

#[inline]
pub(crate) fn push_capped_history(vec: &mut Vec<PlayerJson>, entry: PlayerJson) {
    vec.push(entry);
    if vec.len() > MAX_HISTORY_ENTRIES {
        vec.drain(0..vec.len() - MAX_HISTORY_ENTRIES);
    }
}

pub(crate) fn resync_gameplay_with_store_opts(
    store: &PlayerStore,
    gameplay: &mut GameplayEngine,
    data_store: &GameDataStore,
    uid: u64,
    sync_cross_guild: bool,
) {
    if let Some(profile) = store.get_player(uid) {
        let mut gp = profile_to_gameplay_state_with_store(profile, Some(data_store));
        let gp_uid = gp.uid;
        let map = gameplay.players_map(profile.is_tm_profile());
        if let Some(prev) = map.get(&gp_uid).or_else(|| map.get(&uid)) {
            gp.online_accum_secs = prev.online_accum_secs;
            gp.chat_ban_until = prev.chat_ban_until;
        }
        gameplay.register_player(gp);
        if let Some(idx) = profile
            .va_config
            .get("fresher_reward_index")
            .and_then(PlayerJson::as_u64)
        {
            gameplay.copy.set_fresher_reward_index(uid, idx as u32);
        } else if profile
            .va_config
            .get("fresher_reward_claimed")
            .and_then(PlayerJson::as_bool)
            == Some(true)
        {
            gameplay.copy.set_fresher_reward_index(uid, 2);
        }
        if sync_cross_guild {
            gameplay.cross_guild.sync_players(&mut gameplay.players);
        }
    }
}

pub(crate) fn resync_gameplay_with_store(
    store: &PlayerStore,
    gameplay: &mut GameplayEngine,
    data_store: &GameDataStore,
    uid: u64,
) {
    resync_gameplay_with_store_opts(store, gameplay, data_store, uid, true);
}

mod args;
mod tables;

pub use args::*;
pub use tables::*;
