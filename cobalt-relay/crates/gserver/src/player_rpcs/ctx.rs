use gserver_data::GameDataStore;
use gserver_gameplay::engine::GameplayEngine;
use gserver_player::{
    BagDelta, BagItem, BagType, HeroInstance, JsonValue as PlayerJson, PlayerError, PlayerProfile,
    PlayerStore, SellBagEntry,
};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use crate::bridge::{player_json_to_amf3, profile_to_gameplay_state_with_store, u64_to_amf3};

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
        Value::map([$(($k, $crate::player_rpcs::IntoAmfVal::into_amf($v))),+])
    };
}
pub(crate) use vmap;

#[inline]
pub(crate) fn rpc_ok(ret: Value) -> RpcResult {
    Some(Ok(PlayerRpcSuccess {
        ret,
        caller_pushes: Vec::new(),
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
        let peer_pushes = super::mine::collect_town_peer_pushes(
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

pub(crate) fn build_user_update_env(
    profile: &PlayerProfile,
    is_tm: bool,
    now_i64: i64,
) -> S2cEnvelope {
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

pub(crate) fn arg_val(req: &RpcRequest, idx: usize) -> Option<&Value> {
    if req.arg_zero().is_some() {
        if idx == 0 {
            req.arg_zero()
        } else {
            req.arg_at_lua0(idx)
        }
    } else {
        req.args.get(idx)
    }
}

pub(crate) fn arg_i64(req: &RpcRequest, idx: usize) -> Option<i64> {
    if let Some(n) = req.args.get(idx).and_then(val_as_i64_loose) {
        return Some(n);
    }
    if idx == 0 {
        if let Some(z) = req.arg_zero() {
            return val_as_i64_loose(z);
        }
    }
    req.arg_at_lua0(idx + 1).and_then(val_as_i64_loose)
}

pub(crate) fn val_as_i64_loose(v: &Value) -> Option<i64> {
    v.as_i64()
        .or_else(|| v.as_str().and_then(|s| s.trim().parse::<i64>().ok()))
}

pub(crate) fn value_as_list(val: &Value) -> Vec<&Value> {
    match val {
        Value::Array { dense, assoc } => {
            let mut out = Vec::new();
            if let Some((_, v0)) = assoc.iter().find(|(k, _)| k == "0") {
                out.push(v0);
            }
            out.extend(dense.iter());
            let mut numeric_assoc: Vec<(usize, &Value)> = assoc
                .iter()
                .filter(|(k, _)| k.as_str() != "0")
                .filter_map(|(k, v)| k.parse::<usize>().ok().map(|idx| (idx, v)))
                .collect();
            numeric_assoc.sort_by_key(|(idx, _)| *idx);
            out.extend(numeric_assoc.into_iter().map(|(_, v)| v));
            out
        }
        Value::Object(obj) => {
            let mut keyed: Vec<(usize, &Value)> = obj
                .iter()
                .filter_map(|(k, v)| k.parse::<usize>().ok().map(|idx| (idx, v)))
                .collect();
            keyed.sort_by_key(|(idx, _)| *idx);
            if !keyed.is_empty() {
                keyed.into_iter().map(|(_, v)| v).collect()
            } else {
                obj.iter().map(|(_, v)| v).collect()
            }
        }
        _ => Vec::new(),
    }
}

pub(crate) fn collect_u64_ids_from_value(val: &Value, out: &mut Vec<u64>) {
    if let Some(n) = val_as_i64_loose(val) {
        if n > 0 {
            out.push(n as u64);
        }
        return;
    }
    for item in value_as_list(val) {
        collect_u64_ids_from_value(item, out);
    }
}

pub(crate) fn parse_target_id_list(req: &RpcRequest) -> Vec<u64> {
    let mut ids = Vec::new();
    if let Some(z) = req.arg_zero() {
        collect_u64_ids_from_value(z, &mut ids);
    }
    for v in &req.args {
        collect_u64_ids_from_value(v, &mut ids);
    }
    if ids.is_empty() {
        if let Some(raw) = &req.raw_args {
            collect_u64_ids_from_value(raw, &mut ids);
        }
    }
    ids
}

pub(crate) fn parse_optional_positive_u32(
    val: Option<&Value>,
    err_code: &str,
) -> Result<Option<u32>, String> {
    let Some(v) = val.filter(|v| !matches!(v, Value::Null | Value::Undefined)) else {
        return Ok(None);
    };
    match val_as_i64_loose(v) {
        Some(n) if n > 0 => u32::try_from(n).map(Some).map_err(|_| err_code.to_string()),
        _ => Err(err_code.to_string()),
    }
}

pub(crate) fn parse_optional_nonneg_u32(
    val: Option<&Value>,
    err_code: &str,
) -> Result<Option<u32>, String> {
    let Some(v) = val.filter(|v| !matches!(v, Value::Null | Value::Undefined)) else {
        return Ok(None);
    };
    match val_as_i64_loose(v) {
        Some(n) if n >= 0 => u32::try_from(n).map(Some).map_err(|_| err_code.to_string()),
        _ => Err(err_code.to_string()),
    }
}

pub(crate) fn parse_optional_positive_u64(
    val: Option<&Value>,
    err_code: &str,
) -> Result<Option<u64>, String> {
    let Some(v) = val.filter(|v| !matches!(v, Value::Null | Value::Undefined)) else {
        return Ok(None);
    };
    match val_as_i64_loose(v) {
        Some(n) if n > 0 => Ok(Some(n as u64)),
        _ => Err(err_code.to_string()),
    }
}

pub(crate) fn parse_positive_u32_arg(val: Option<&Value>) -> Option<u32> {
    val.and_then(val_as_i64_loose)
        .filter(|&n| n > 0)
        .and_then(|n| u32::try_from(n).ok())
}

pub(crate) fn parse_single_sell_entry(val: &Value) -> Result<Option<SellBagEntry>, String> {
    if let Some(gid) = parse_positive_u32_arg(Some(val)) {
        return Ok(Some(SellBagEntry::gid_only(gid)));
    }
    match val {
        Value::Array { dense, assoc } => {
            if let Some((_, v0)) = assoc.iter().find(|(k, _)| k == "0") {
                let Some(gid) = parse_positive_u32_arg(Some(v0)) else {
                    return Ok(None);
                };
                let item_id = dense
                    .first()
                    .or_else(|| assoc.iter().find(|(k, _)| k == "1").map(|(_, v)| v))
                    .and_then(val_as_i64_loose)
                    .filter(|&id| id > 0)
                    .map(|id| id as u64);
                let num_val = dense
                    .get(1)
                    .or_else(|| assoc.iter().find(|(k, _)| k == "2").map(|(_, v)| v));
                let num = parse_optional_positive_u32(num_val, "invalid_sell_quantity")?;
                Ok(Some(SellBagEntry { gid, item_id, num }))
            } else if !dense.is_empty() {
                let Some(gid) = parse_positive_u32_arg(Some(&dense[0])) else {
                    return Ok(None);
                };
                let (item_id, num) = if dense.len() >= 3 {
                    (
                        val_as_i64_loose(&dense[1])
                            .filter(|&id| id > 0)
                            .map(|id| id as u64),
                        parse_optional_positive_u32(dense.get(2), "invalid_sell_quantity")?,
                    )
                } else if dense.len() == 2 {
                    (
                        None,
                        parse_optional_positive_u32(dense.get(1), "invalid_sell_quantity")?,
                    )
                } else {
                    (None, None)
                };
                Ok(Some(SellBagEntry { gid, item_id, num }))
            } else {
                Ok(None)
            }
        }
        Value::Object(obj) => {
            let base = if obj.get("0").is_some() {
                0
            } else if obj.get("1").is_some() {
                1
            } else {
                return Ok(None);
            };
            let Some(gid) = parse_positive_u32_arg(obj.get(&base.to_string())) else {
                return Ok(None);
            };
            let item_id = obj
                .get(&(base + 1).to_string())
                .and_then(val_as_i64_loose)
                .filter(|&id| id > 0)
                .map(|id| id as u64);
            let num = parse_optional_positive_u32(
                obj.get(&(base + 2).to_string()),
                "invalid_sell_quantity",
            )?;
            Ok(Some(SellBagEntry { gid, item_id, num }))
        }
        _ => Ok(None),
    }
}

pub(crate) fn parse_sell_bag_entries(req: &RpcRequest) -> Result<Vec<SellBagEntry>, String> {
    let mut entries = Vec::new();
    if let Some(z) = req.arg_zero() {
        if let Some(gid) = parse_positive_u32_arg(Some(z)) {
            let item_id = req
                .arg_at_lua0(1)
                .and_then(val_as_i64_loose)
                .filter(|&id| id > 0)
                .map(|id| id as u64);
            let num = parse_optional_positive_u32(req.arg_at_lua0(2), "invalid_sell_quantity")?;
            return Ok(vec![SellBagEntry { gid, item_id, num }]);
        }
        if let Some(e) = parse_single_sell_entry(z)? {
            entries.push(e);
        } else if !matches!(z, Value::Null | Value::Undefined) {
            return Err("invalid_sell_entry".to_string());
        }
    }
    if let Some(first) = req.args.first() {
        match first {
            Value::Array { dense, assoc } => {
                if assoc
                    .iter()
                    .find(|(k, _)| k == "0")
                    .and_then(|(_, v)| val_as_i64_loose(v))
                    .is_some()
                {
                    entries.push(
                        parse_single_sell_entry(first)?
                            .ok_or_else(|| "invalid_sell_entry".to_string())?,
                    );
                    return Ok(entries);
                }
                let mut assoc_keyed: Vec<(usize, &Value)> = assoc
                    .iter()
                    .map(|(k, v)| {
                        k.parse::<usize>()
                            .map(|idx| (idx, v))
                            .map_err(|_| "invalid_sell_entry".to_string())
                    })
                    .collect::<Result<_, _>>()?;
                assoc_keyed.sort_by_key(|(idx, _)| *idx);
                for (_, v) in assoc_keyed {
                    entries.push(
                        parse_single_sell_entry(v)?
                            .ok_or_else(|| "invalid_sell_entry".to_string())?,
                    );
                }
                for item in dense {
                    entries.push(
                        parse_single_sell_entry(item)?
                            .ok_or_else(|| "invalid_sell_entry".to_string())?,
                    );
                }
                if !entries.is_empty() {
                    return Ok(entries);
                }
            }
            Value::Object(obj) => {
                if obj.get("0").and_then(val_as_i64_loose).is_some() {
                    if let Some(single) = parse_single_sell_entry(first)? {
                        entries.push(single);
                        return Ok(entries);
                    }
                }
                let mut keyed: Vec<(usize, &Value)> = obj
                    .iter()
                    .map(|(k, v)| {
                        k.parse::<usize>()
                            .map(|idx| (idx, v))
                            .map_err(|_| "invalid_sell_entry".to_string())
                    })
                    .collect::<Result<_, _>>()?;
                keyed.sort_by_key(|(idx, _)| *idx);
                for (_, item) in keyed {
                    entries.push(
                        parse_single_sell_entry(item)?
                            .ok_or_else(|| "invalid_sell_entry".to_string())?,
                    );
                }
                if !entries.is_empty() {
                    return Ok(entries);
                }
            }
            _ => {
                let Some(gid) = parse_optional_positive_u32(Some(first), "invalid_sell_entry")?
                else {
                    return Err("invalid_sell_entry".to_string());
                };
                let (item_id, raw_num) = if req.args.len() >= 3 {
                    (
                        req.args
                            .get(1)
                            .and_then(val_as_i64_loose)
                            .filter(|&id| id > 0)
                            .map(|id| id as u64),
                        req.args.get(2),
                    )
                } else if req.args.len() == 2 {
                    (None, req.args.get(1))
                } else {
                    (None, None)
                };
                let num = parse_optional_positive_u32(raw_num, "invalid_sell_quantity")?;
                entries.push(SellBagEntry { gid, item_id, num });
            }
        }
    }
    if entries.is_empty() {
        Err("empty_sell_list".to_string())
    } else {
        Ok(entries)
    }
}

pub(crate) fn resolve_bag_type_from_val(v: &Value) -> Option<BagType> {
    if let Some(s) = v.as_str() {
        return BagType::from_key(s);
    }
    let u = parse_positive_u32_arg(Some(v))?;
    BagType::ALL
        .into_iter()
        .find(|b| b.bag_db_id() == u)
        .or(if u == 1 { Some(BagType::Arm) } else { None })
}

pub(crate) fn parse_bag_expand_args(
    req: &RpcRequest,
    allow_item_tid: bool,
) -> Result<(BagType, u32, Option<u32>), String> {
    let a0 = req.arg_zero().or_else(|| req.args.first());
    let a1 = arg_val(req, 1);
    let a2 = arg_val(req, 2);

    if let Some(bt) = a1.and_then(|v| v.as_str().and_then(BagType::from_key)) {
        let raw_n = parse_optional_positive_u32(a0, "invalid_expand_count")?.unwrap_or(5);
        let step_sz = bt.buy_storage_step().unwrap_or(5).max(1);
        let steps = if raw_n >= step_sz {
            (raw_n / step_sz).max(1)
        } else {
            raw_n
        };
        let item_tid = if allow_item_tid {
            parse_optional_positive_u32(a2, "invalid_item_tid")?.filter(|&t| t >= 10_000)
        } else {
            None
        };
        return Ok((bt, steps, item_tid));
    }
    if let Some(bt) = a0.and_then(resolve_bag_type_from_val) {
        let n1 = parse_optional_positive_u32(a1, "invalid_expand_count")?.unwrap_or(1);
        if allow_item_tid && n1 >= 10_000 {
            let steps = parse_optional_positive_u32(a2, "invalid_expand_count")?
                .unwrap_or(1)
                .min(20);
            return Ok((bt, steps, Some(n1)));
        }
        return Ok((bt, n1.min(20), None));
    }
    let Some(bt) = a1.and_then(resolve_bag_type_from_val) else {
        return Err("invalid_bag_type".to_string());
    };
    let raw_n = parse_optional_positive_u32(a0, "invalid_expand_count")?.unwrap_or(1);
    let step_sz = bt.buy_storage_step().unwrap_or(5).max(1);
    let steps = if raw_n >= step_sz {
        (raw_n / step_sz).max(1)
    } else {
        raw_n
    };
    Ok((bt, steps, None))
}

pub(crate) fn extract_option_idx(val: Option<&Value>) -> Option<usize> {
    let v = val?;
    if let Some(idx) = val_as_i64_loose(v).and_then(|n| usize::try_from(n).ok()) {
        return Some(idx);
    }
    match v {
        Value::Array { dense, assoc } => assoc
            .iter()
            .find(|(k, _)| k == "0")
            .map(|(_, v0)| v0)
            .or_else(|| dense.first())
            .and_then(val_as_i64_loose)
            .and_then(|n| usize::try_from(n).ok()),
        Value::Object(obj) => obj
            .get("0")
            .or_else(|| obj.get("1"))
            .or_else(|| obj.get("chooseIdx"))
            .and_then(val_as_i64_loose)
            .and_then(|n| usize::try_from(n).ok()),
        _ => None,
    }
}

pub(crate) fn parse_hid_and_slot(
    args: &[Value],
    max_slot: u64,
    allow_zero_hid: bool,
) -> Result<(u64, u8), String> {
    let a = args
        .first()
        .and_then(val_as_i64_loose)
        .ok_or_else(|| "missing_first_arg".to_string())?;
    let b = args
        .get(1)
        .and_then(val_as_i64_loose)
        .ok_or_else(|| "missing_second_arg".to_string())?;
    if a < 0 || b < 0 {
        return Err("negative_formation_arg".to_string());
    }
    let (ua, ub) = (a as u64, b as u64);
    if (1..=max_slot).contains(&ub) && (ua > max_slot || (allow_zero_hid && ua == 0)) {
        Ok((ua, ub as u8))
    } else if (1..=max_slot).contains(&ua) && (ub > max_slot || (allow_zero_hid && ub == 0)) {
        Ok((ub, ua as u8))
    } else {
        Err("invalid_formation_slot".to_string())
    }
}

pub(crate) fn resolve_bag_gid(profile: &PlayerProfile, gid_or_item_id: u64) -> Option<u32> {
    if let Ok(gid_u32) = u32::try_from(gid_or_item_id) {
        if profile.inventory.get_by_gid(gid_u32).is_some() {
            return Some(gid_u32);
        }
    }
    profile
        .inventory
        .get_by_item_id(gid_or_item_id)
        .map(|(_, it)| it.gid)
}

pub(crate) fn resolve_any_item_id(profile: &PlayerProfile, item_id_or_gid: u64) -> Option<u64> {
    for m in profile
        .formation
        .arming
        .values()
        .chain(profile.formation.spirit.values())
    {
        for it in m.values() {
            if it.item_id == item_id_or_gid || u64::from(it.gid) == item_id_or_gid {
                return Some(it.item_id);
            }
        }
    }
    for it in profile
        .formation
        .godanimal
        .values()
        .flatten()
        .chain(profile.formation.topanimal.values().flatten())
    {
        if it.item_id == item_id_or_gid || (it.gid > 0 && u64::from(it.gid) == item_id_or_gid) {
            return Some(it.item_id);
        }
    }
    if let Some((_, it)) = profile.inventory.get_by_item_id(item_id_or_gid) {
        return Some(it.item_id);
    }
    u32::try_from(item_id_or_gid)
        .ok()
        .and_then(|gid| profile.inventory.get_by_gid(gid))
        .map(|it| it.item_id)
}

pub(crate) fn resolve_req_item_id(
    store: &PlayerStore,
    uid: u64,
    req: &RpcRequest,
    invalid_err: &str,
) -> Result<u64, String> {
    let raw = arg_i64(req, 0).unwrap_or(0);
    if raw <= 0 {
        return Err(invalid_err.to_string());
    }
    store
        .get_player(uid)
        .and_then(|p| resolve_any_item_id(p, raw as u64))
        .ok_or_else(|| "item_not_found".to_string())
}

pub(crate) fn resolve_req_mat_ids(store: &PlayerStore, uid: u64, req: &RpcRequest) -> Vec<u64> {
    let mut mat_ids = Vec::new();
    if let Some(second) = req.args.get(1) {
        collect_u64_ids_from_value(second, &mut mat_ids);
    }
    if let Some(cur) = store.get_player(uid) {
        mat_ids = mat_ids
            .into_iter()
            .filter_map(|id| resolve_any_item_id(cur, id))
            .collect();
    }
    mat_ids
}

pub(crate) fn bump_item_va_u32_anywhere(
    p: &mut PlayerProfile,
    tid_u64: u64,
    field_key: &str,
) -> Result<Vec<BagItem>, PlayerError> {
    let mut bag_upserted = Vec::new();
    let mut found = false;
    if let Some(gid) = resolve_bag_gid(p, tid_u64) {
        if let Some(bt) = BagType::from_gid(gid) {
            if let Some(it) = p.inventory.bags.get_mut(&bt).and_then(|s| s.get_mut(&gid)) {
                let cur = it
                    .va_item_text
                    .get(field_key)
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0) as u32;
                it.va_item_text
                    .insert(field_key.into(), PlayerJson::from(cur.saturating_add(1)));
                bag_upserted.push(it.clone());
                found = true;
            }
        }
    }
    if !found {
        for sm in p.formation.arming.values_mut() {
            for it in sm.values_mut() {
                if it.item_id == tid_u64 {
                    let cur = it
                        .va_item_text
                        .get(field_key)
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0) as u32;
                    it.va_item_text
                        .insert(field_key.into(), PlayerJson::from(cur.saturating_add(1)));
                    found = true;
                }
            }
        }
    }
    if !found {
        return Err(PlayerError::ItemNotFound(tid_u64.to_string()));
    }
    p.recalculate_fight_force();
    Ok(bag_upserted)
}

pub(crate) fn read_u32_set_from_va(profile: &PlayerProfile, key: &str) -> Vec<u32> {
    profile
        .va_config
        .get(key)
        .and_then(PlayerJson::as_array)
        .map(|arr| {
            arr.iter()
                .filter_map(|x| x.as_u64().and_then(|n| u32::try_from(n).ok()))
                .collect()
        })
        .unwrap_or_default()
}

pub(crate) fn write_u32_set_to_va(profile: &mut PlayerProfile, key: &str, vals: &[u32]) {
    let arr = vals.iter().map(|&n| PlayerJson::from(n)).collect();
    let _ = profile.set_user_config(key, PlayerJson::Array(arr));
}

pub fn vip_gift_gold_cost(vip_lv: u32) -> u64 {
    const COSTS: [u64; 17] = [
        88, 188, 288, 388, 488, 688, 888, 1_088, 1_288, 1_688, 2_088, 2_688, 3_288, 3_888, 4_688,
        5_688, 6_688,
    ];
    COSTS.get(vip_lv as usize).copied().unwrap_or(6_688)
}

pub fn vip_gift_reward_triplets(vip_lv: u32) -> &'static [(u32, u32, u64)] {
    const REWARDS: [&[(u32, u32, u64)]; 17] = [
        &[
            (4, 33_011, 1),
            (4, 22_102, 1),
            (4, 22_202, 1),
            (1, 0, 50_000),
        ],
        &[(4, 16_012, 2), (4, 22_202, 2), (1, 0, 100_000)],
        &[
            (4, 124_003, 1),
            (4, 22_102, 2),
            (4, 17_003, 5),
            (1, 0, 150_000),
        ],
        &[
            (4, 134_003, 1),
            (4, 22_202, 3),
            (4, 181_001, 5),
            (1, 0, 200_000),
        ],
        &[
            (4, 144_003, 1),
            (4, 22_102, 3),
            (4, 17_004, 10),
            (1, 0, 300_000),
        ],
        &[
            (4, 114_003, 1),
            (4, 22_202, 5),
            (4, 181_001, 10),
            (1, 0, 500_000),
        ],
        &[
            (4, 27_215, 1),
            (4, 22_102, 5),
            (4, 10_014, 200),
            (4, 33_002, 5),
        ],
        &[
            (4, 125_001, 1),
            (4, 22_202, 8),
            (4, 10_012, 200),
            (1, 0, 800_000),
        ],
        &[
            (4, 135_001, 1),
            (4, 22_102, 8),
            (4, 10_014, 400),
            (4, 33_002, 10),
        ],
        &[
            (4, 115_001, 1),
            (4, 145_001, 1),
            (4, 22_202, 10),
            (4, 10_012, 400),
            (1, 0, 1_000_000),
        ],
        &[
            (4, 27_501, 1),
            (4, 28_006, 1),
            (4, 22_102, 10),
            (4, 10_204, 50),
            (4, 33_003, 10),
        ],
        &[
            (4, 28_202, 1),
            (4, 22_202, 12),
            (4, 15_005, 2_000),
            (1, 0, 1_500_000),
        ],
        &[
            (4, 135_004, 1),
            (4, 125_004, 1),
            (4, 22_102, 12),
            (4, 10_204, 100),
            (4, 33_003, 20),
        ],
        &[
            (4, 145_004, 1),
            (4, 115_004, 1),
            (4, 22_202, 15),
            (4, 15_005, 3_000),
            (1, 0, 2_000_000),
        ],
        &[
            (4, 27_506, 2),
            (4, 28_006, 1),
            (4, 22_102, 15),
            (4, 10_014, 5_000),
            (1, 0, 3_000_000),
        ],
        &[
            (4, 204_019, 1),
            (4, 28_006, 1),
            (4, 22_202, 20),
            (4, 181_002, 30),
            (1, 0, 4_000_000),
        ],
        &[
            (4, 28_301, 1),
            (4, 22_102, 20),
            (4, 10_014, 8_000),
            (1, 0, 5_000_000),
        ],
    ];
    REWARDS.get(vip_lv as usize).copied().unwrap_or(REWARDS[16])
}

pub(super) struct ActStarGiftTier {
    pub(super) id: u32,
    pub(super) req_level: u32,
    pub(super) gold: u64,
    pub(super) copper: u64,
    pub(super) items: &'static [(u32, u32)],
}

pub(super) const ACT_STAR_GIFT_TIERS: &[ActStarGiftTier] = &[
    ActStarGiftTier {
        id: 1,
        req_level: 1,
        gold: 188,
        copper: 50_000,
        items: &[(10_010, 20), (50_406, 10)],
    },
    ActStarGiftTier {
        id: 2,
        req_level: 10,
        gold: 288,
        copper: 100_000,
        items: &[(22_102, 2), (50_406, 15)],
    },
    ActStarGiftTier {
        id: 3,
        req_level: 20,
        gold: 388,
        copper: 150_000,
        items: &[(16_012, 3), (50_406, 20)],
    },
    ActStarGiftTier {
        id: 4,
        req_level: 30,
        gold: 588,
        copper: 200_000,
        items: &[(22_202, 3), (50_406, 25)],
    },
    ActStarGiftTier {
        id: 5,
        req_level: 40,
        gold: 888,
        copper: 300_000,
        items: &[(17_002, 10), (50_406, 30)],
    },
    ActStarGiftTier {
        id: 6,
        req_level: 50,
        gold: 1_288,
        copper: 500_000,
        items: &[(30_003, 2), (15_201, 5)],
    },
    ActStarGiftTier {
        id: 7,
        req_level: 60,
        gold: 1_888,
        copper: 800_000,
        items: &[(31_001, 1), (14_085, 5)],
    },
    ActStarGiftTier {
        id: 8,
        req_level: 15,
        gold: 288,
        copper: 100_000,
        items: &[(29_018, 1)],
    },
    ActStarGiftTier {
        id: 9,
        req_level: 15,
        gold: 288,
        copper: 100_000,
        items: &[(29_019, 1)],
    },
    ActStarGiftTier {
        id: 10,
        req_level: 15,
        gold: 288,
        copper: 100_000,
        items: &[(29_020, 1)],
    },
];

pub(super) const ACT_STAR_SIGN_LEVELS: &[u32] = &[5, 10, 20, 30, 40, 50, 60];
