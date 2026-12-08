//! Complete persistent `PlayerProfile` + `GameplayEngine` RPC handlers covering BOTH Base (`vnsg2`)
//! and Time Machine (`game_TM` / `tm*`) namespaces, plus client typo `emExchange.composeTreasure`.

use std::collections::BTreeMap;

use gserver_data::GameDataStore;
use gserver_gameplay::engine::GameplayEngine;
use gserver_player::{
    BagDelta, BagItem, BagType, CurrencyType, EquipSlotType, GodArmAction, HeroInstance,
    JsonValue as PlayerJson, PlayerError, PlayerProfile, PlayerStore, RefineryDecomposeKind,
    RefineryRebornKind, RefinerySellKind, SellBagEntry,
};
use gserver_protocol::{RpcRequest, S2cEnvelope, Value};

use crate::bridge::{
    dto_to_amf3, player_json_to_amf3, profile_to_gameplay_state_with_store, u64_to_amf3,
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
        Value::map([$(($k, $crate::player_rpcs::IntoAmfVal::into_amf($v))),+])
    };
}
#[allow(unused_imports)]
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
        resync_gameplay_with_store(self.store, self.gameplay, self.data_store, self.uid);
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
        self.mutate_sync(
            |p| Ok((f(p)?, ())),
            |_, ()| Value::String("ok".into()),
        )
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
            Ok((delta, out)) => self.finish_sync(
                Some(&delta),
                &[],
                false,
                Vec::new(),
                Vec::new(),
                false,
                |u| make_ret(u, out),
            ),
            Err(e) => rpc_err(map_player_err(e)),
        }
    }
}

/// Normalizes `tm*` method prefixes (`tmFormation.*` -> `formation.*`, `tmHero.*` -> `hero.*`, etc.)
/// and the Lua client typo `emExchange.*` -> `exchange.*`, returning `(canonical_method, is_tm)`.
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
        PlayerError::InsufficientCurrency { currency, .. } => format!("insufficient_currency:{currency}"),
        PlayerError::InsufficientItemCount { .. } => "insufficient_item_count".to_string(),
        PlayerError::ItemNotFound(_) => "item_not_found".to_string(),
        PlayerError::BagFull { bag_type, .. } => format!("bag_full:{bag_type}"),
        PlayerError::HeroNotFound(_) => "hero_not_found".to_string(),
        PlayerError::HeroBagFull { .. } => "hero_bag_full".to_string(),
        PlayerError::ProtagonistCannotBeRemoved { .. } => "protagonist_cannot_be_removed".to_string(),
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

pub(crate) fn build_user_update_env(profile: &PlayerProfile, is_tm: bool, now_i64: i64) -> S2cEnvelope {
    let cb = if is_tm { "tmUser.updateUser" } else { "user.updateUser" };
    S2cEnvelope::push(cb, player_json_to_amf3(&profile.to_vnsg2_user_update())).with_time(now_i64)
}

pub(crate) fn build_bag_delta_env(delta: &BagDelta, is_tm: bool, now_i64: i64) -> Option<S2cEnvelope> {
    if delta.is_empty() {
        return None;
    }
    let cb = if is_tm { "tmBag.update" } else { "bag.update" };
    Some(S2cEnvelope::push(cb, player_json_to_amf3(&delta.to_bag_update_payload())).with_time(now_i64))
}

fn bag_delta_from_upserted(upserted: Vec<BagItem>) -> BagDelta {
    let mut d = BagDelta::new();
    d.record_items(upserted);
    d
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
                .map(|h| (hid.to_string(), player_json_to_amf3(&h.to_vnsg2_hero_info())))
        })
        .collect();
    if entries.is_empty() {
        return None;
    }
    let cb = if is_tm { "re.tmHero.new" } else { "re.hero.new" };
    Some(S2cEnvelope::push(cb, Value::map(entries)).with_time(now_i64))
}

pub(crate) fn resync_gameplay_with_store(
    store: &PlayerStore,
    gameplay: &mut GameplayEngine,
    data_store: &GameDataStore,
    uid: u64,
) {
    if let Some(profile) = store.get_player(uid) {
        let mut gp = profile_to_gameplay_state_with_store(profile, Some(data_store));
        if let Some(prev) = gameplay.players.get(&uid) {
            gp.online_accum_secs = prev.online_accum_secs;
            gp.chat_ban_until = prev.chat_ban_until;
        }
        gameplay.register_player(gp);
        if let Some(idx) = profile.va_config.get("fresher_reward_index").and_then(PlayerJson::as_u64) {
            gameplay.copy.set_fresher_reward_index(uid, idx as u32);
        } else if profile.va_config.get("fresher_reward_claimed").and_then(PlayerJson::as_bool) == Some(true) {
            gameplay.copy.set_fresher_reward_index(uid, 2);
        }
        gameplay.cross_guild.sync_players(&mut gameplay.players);
    }
}

pub(crate) fn arg_val(req: &RpcRequest, idx: usize) -> Option<&Value> {
    if req.arg_zero().is_some() {
        if idx == 0 { req.arg_zero() } else { req.arg_at_lua0(idx) }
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

fn value_as_list(val: &Value) -> Vec<&Value> {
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

fn collect_u64_ids_from_value(val: &Value, out: &mut Vec<u64>) {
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

fn parse_target_id_list(req: &RpcRequest) -> Vec<u64> {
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

pub(crate) fn parse_optional_positive_u32(val: Option<&Value>, err_code: &str) -> Result<Option<u32>, String> {
    let Some(v) = val.filter(|v| !matches!(v, Value::Null | Value::Undefined)) else {
        return Ok(None);
    };
    match val_as_i64_loose(v) {
        Some(n) if n > 0 => u32::try_from(n).map(Some).map_err(|_| err_code.to_string()),
        _ => Err(err_code.to_string()),
    }
}

pub(crate) fn parse_optional_nonneg_u32(val: Option<&Value>, err_code: &str) -> Result<Option<u32>, String> {
    let Some(v) = val.filter(|v| !matches!(v, Value::Null | Value::Undefined)) else {
        return Ok(None);
    };
    match val_as_i64_loose(v) {
        Some(n) if n >= 0 => u32::try_from(n).map(Some).map_err(|_| err_code.to_string()),
        _ => Err(err_code.to_string()),
    }
}

pub(crate) fn parse_optional_positive_u64(val: Option<&Value>, err_code: &str) -> Result<Option<u64>, String> {
    let Some(v) = val.filter(|v| !matches!(v, Value::Null | Value::Undefined)) else {
        return Ok(None);
    };
    match val_as_i64_loose(v) {
        Some(n) if n > 0 => Ok(Some(n as u64)),
        _ => Err(err_code.to_string()),
    }
}

#[allow(dead_code)]
pub(crate) fn parse_optional_nonneg_u64(val: Option<&Value>, err_code: &str) -> Result<Option<u64>, String> {
    let Some(v) = val.filter(|v| !matches!(v, Value::Null | Value::Undefined)) else {
        return Ok(None);
    };
    match val_as_i64_loose(v) {
        Some(n) if n >= 0 => Ok(Some(n as u64)),
        _ => Err(err_code.to_string()),
    }
}

pub(crate) fn parse_positive_u32_arg(val: Option<&Value>) -> Option<u32> {
    val.and_then(val_as_i64_loose)
        .filter(|&n| n > 0)
        .and_then(|n| u32::try_from(n).ok())
}

fn parse_single_sell_entry(val: &Value) -> Result<Option<SellBagEntry>, String> {
    if let Some(gid) = parse_positive_u32_arg(Some(val)) {
        return Ok(Some(SellBagEntry::gid_only(gid)));
    }
    match val {
        Value::Array { dense, assoc } => {
            if let Some((_, v0)) = assoc.iter().find(|(k, _)| k == "0") {
                let Some(gid) = parse_positive_u32_arg(Some(v0)) else { return Ok(None) };
                let item_id = dense
                    .first()
                    .or_else(|| assoc.iter().find(|(k, _)| k == "1").map(|(_, v)| v))
                    .and_then(val_as_i64_loose)
                    .filter(|&id| id > 0)
                    .map(|id| id as u64);
                let num_val = dense.get(1).or_else(|| assoc.iter().find(|(k, _)| k == "2").map(|(_, v)| v));
                let num = parse_optional_positive_u32(num_val, "invalid_sell_quantity")?;
                Ok(Some(SellBagEntry { gid, item_id, num }))
            } else if !dense.is_empty() {
                let Some(gid) = parse_positive_u32_arg(Some(&dense[0])) else { return Ok(None) };
                let (item_id, num) = if dense.len() >= 3 {
                    (
                        val_as_i64_loose(&dense[1]).filter(|&id| id > 0).map(|id| id as u64),
                        parse_optional_positive_u32(dense.get(2), "invalid_sell_quantity")?,
                    )
                } else if dense.len() == 2 {
                    (None, parse_optional_positive_u32(dense.get(1), "invalid_sell_quantity")?)
                } else {
                    (None, None)
                };
                Ok(Some(SellBagEntry { gid, item_id, num }))
            } else {
                Ok(None)
            }
        }
        Value::Object(obj) => {
            let base = if obj.get("0").is_some() { 0 } else if obj.get("1").is_some() { 1 } else { return Ok(None) };
            let Some(gid) = parse_positive_u32_arg(obj.get(&base.to_string())) else { return Ok(None) };
            let item_id = obj
                .get(&(base + 1).to_string())
                .and_then(val_as_i64_loose)
                .filter(|&id| id > 0)
                .map(|id| id as u64);
            let num = parse_optional_positive_u32(obj.get(&(base + 2).to_string()), "invalid_sell_quantity")?;
            Ok(Some(SellBagEntry { gid, item_id, num }))
        }
        _ => Ok(None),
    }
}

fn parse_sell_bag_entries(req: &RpcRequest) -> Result<Vec<SellBagEntry>, String> {
    let mut entries = Vec::new();
    if let Some(z) = req.arg_zero() {
        if let Some(gid) = parse_positive_u32_arg(Some(z)) {
            let item_id = req.arg_at_lua0(1).and_then(val_as_i64_loose).filter(|&id| id > 0).map(|id| id as u64);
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
                if assoc.iter().find(|(k, _)| k == "0").and_then(|(_, v)| val_as_i64_loose(v)).is_some() {
                    entries.push(parse_single_sell_entry(first)?.ok_or_else(|| "invalid_sell_entry".to_string())?);
                    return Ok(entries);
                }
                let mut assoc_keyed: Vec<(usize, &Value)> = assoc
                    .iter()
                    .map(|(k, v)| k.parse::<usize>().map(|idx| (idx, v)).map_err(|_| "invalid_sell_entry".to_string()))
                    .collect::<Result<_, _>>()?;
                assoc_keyed.sort_by_key(|(idx, _)| *idx);
                for (_, v) in assoc_keyed {
                    entries.push(parse_single_sell_entry(v)?.ok_or_else(|| "invalid_sell_entry".to_string())?);
                }
                for item in dense {
                    entries.push(parse_single_sell_entry(item)?.ok_or_else(|| "invalid_sell_entry".to_string())?);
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
                    .map(|(k, v)| k.parse::<usize>().map(|idx| (idx, v)).map_err(|_| "invalid_sell_entry".to_string()))
                    .collect::<Result<_, _>>()?;
                keyed.sort_by_key(|(idx, _)| *idx);
                for (_, item) in keyed {
                    entries.push(parse_single_sell_entry(item)?.ok_or_else(|| "invalid_sell_entry".to_string())?);
                }
                if !entries.is_empty() {
                    return Ok(entries);
                }
            }
            _ => {
                let Some(gid) = parse_optional_positive_u32(Some(first), "invalid_sell_entry")? else {
                    return Err("invalid_sell_entry".to_string());
                };
                let (item_id, raw_num) = if req.args.len() >= 3 {
                    (req.args.get(1).and_then(val_as_i64_loose).filter(|&id| id > 0).map(|id| id as u64), req.args.get(2))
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

fn resolve_bag_type_from_val(v: &Value) -> Option<BagType> {
    if let Some(s) = v.as_str() {
        return BagType::from_key(s);
    }
    let u = parse_positive_u32_arg(Some(v))?;
    BagType::ALL
        .into_iter()
        .find(|b| b.bag_db_id() == u)
        .or(if u == 1 { Some(BagType::Arm) } else { None })
}

fn parse_bag_expand_args(req: &RpcRequest, allow_item_tid: bool) -> Result<(BagType, u32, Option<u32>), String> {
    let a0 = req.arg_zero().or_else(|| req.args.first());
    let a1 = arg_val(req, 1);
    let a2 = arg_val(req, 2);

    if let Some(bt) = a1.and_then(|v| v.as_str().and_then(BagType::from_key)) {
        let raw_n = parse_optional_positive_u32(a0, "invalid_expand_count")?.unwrap_or(5);
        let step_sz = bt.buy_storage_step().unwrap_or(5).max(1);
        let steps = if raw_n >= step_sz { (raw_n / step_sz).max(1) } else { raw_n };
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
            let steps = parse_optional_positive_u32(a2, "invalid_expand_count")?.unwrap_or(1).min(20);
            return Ok((bt, steps, Some(n1)));
        }
        return Ok((bt, n1.min(20), None));
    }
    let Some(bt) = a1.and_then(resolve_bag_type_from_val) else {
        return Err("invalid_bag_type".to_string());
    };
    let raw_n = parse_optional_positive_u32(a0, "invalid_expand_count")?.unwrap_or(1);
    let step_sz = bt.buy_storage_step().unwrap_or(5).max(1);
    let steps = if raw_n >= step_sz { (raw_n / step_sz).max(1) } else { raw_n };
    Ok((bt, steps, None))
}

fn extract_option_idx(val: Option<&Value>) -> Option<usize> {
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

fn parse_hid_and_slot(args: &[Value], max_slot: u64, allow_zero_hid: bool) -> Result<(u64, u8), String> {
    let a = args.first().and_then(val_as_i64_loose).ok_or_else(|| "missing_first_arg".to_string())?;
    let b = args.get(1).and_then(val_as_i64_loose).ok_or_else(|| "missing_second_arg".to_string())?;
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

fn resolve_bag_gid(profile: &PlayerProfile, gid_or_item_id: u64) -> Option<u32> {
    if let Ok(gid_u32) = u32::try_from(gid_or_item_id) {
        if profile.inventory.get_by_gid(gid_u32).is_some() {
            return Some(gid_u32);
        }
    }
    profile.inventory.get_by_item_id(gid_or_item_id).map(|(_, it)| it.gid)
}

fn resolve_any_item_id(profile: &PlayerProfile, item_id_or_gid: u64) -> Option<u64> {
    for m in profile.formation.arming.values().chain(profile.formation.spirit.values()) {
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

fn resolve_req_item_id(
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

fn resolve_req_mat_ids(store: &PlayerStore, uid: u64, req: &RpcRequest) -> Vec<u64> {
    let mut mat_ids = Vec::new();
    if let Some(second) = req.args.get(1) {
        collect_u64_ids_from_value(second, &mut mat_ids);
    }
    if let Some(cur) = store.get_player(uid) {
        mat_ids = mat_ids.into_iter().filter_map(|id| resolve_any_item_id(cur, id)).collect();
    }
    mat_ids
}

fn bump_item_va_u32_anywhere(
    p: &mut PlayerProfile,
    tid_u64: u64,
    field_key: &str,
) -> Result<Vec<BagItem>, PlayerError> {
    let mut bag_upserted = Vec::new();
    let mut found = false;
    if let Some(gid) = resolve_bag_gid(p, tid_u64) {
        if let Some(bt) = BagType::from_gid(gid) {
            if let Some(it) = p.inventory.bags.get_mut(&bt).and_then(|s| s.get_mut(&gid)) {
                let cur = it.va_item_text.get(field_key).and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
                it.va_item_text.insert(field_key.into(), PlayerJson::from(cur.saturating_add(1)));
                bag_upserted.push(it.clone());
                found = true;
            }
        }
    }
    if !found {
        for sm in p.formation.arming.values_mut() {
            for it in sm.values_mut() {
                if it.item_id == tid_u64 {
                    let cur = it.va_item_text.get(field_key).and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
                    it.va_item_text.insert(field_key.into(), PlayerJson::from(cur.saturating_add(1)));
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

fn read_u32_set_from_va(profile: &PlayerProfile, key: &str) -> Vec<u32> {
    profile
        .va_config
        .get(key)
        .and_then(PlayerJson::as_array)
        .map(|arr| arr.iter().filter_map(|x| x.as_u64().and_then(|n| u32::try_from(n).ok())).collect())
        .unwrap_or_default()
}

fn write_u32_set_to_va(profile: &mut PlayerProfile, key: &str, vals: &[u32]) {
    let arr = vals.iter().map(|&n| PlayerJson::from(n)).collect();
    let _ = profile.set_user_config(key, PlayerJson::Array(arr));
}

pub fn vip_gift_gold_cost(vip_lv: u32) -> u64 {
    const COSTS: [u64; 17] = [
        88, 188, 288, 388, 488, 688, 888, 1_088, 1_288, 1_688, 2_088, 2_688, 3_288, 3_888, 4_688, 5_688, 6_688,
    ];
    COSTS.get(vip_lv as usize).copied().unwrap_or(6_688)
}

/// Authentic `vip.db` `vip_gift` `(price_type, tid, qty)` reward rows for VIP `0..=16`.
pub fn vip_gift_reward_triplets(vip_lv: u32) -> &'static [(u32, u32, u64)] {
    const REWARDS: [&[(u32, u32, u64)]; 17] = [
        &[(4, 33_011, 1), (4, 22_102, 1), (4, 22_202, 1), (1, 0, 50_000)],
        &[(4, 16_012, 2), (4, 22_202, 2), (1, 0, 100_000)],
        &[(4, 124_003, 1), (4, 22_102, 2), (4, 17_003, 5), (1, 0, 150_000)],
        &[(4, 134_003, 1), (4, 22_202, 3), (4, 181_001, 5), (1, 0, 200_000)],
        &[(4, 144_003, 1), (4, 22_102, 3), (4, 17_004, 10), (1, 0, 300_000)],
        &[(4, 114_003, 1), (4, 22_202, 5), (4, 181_001, 10), (1, 0, 500_000)],
        &[(4, 27_215, 1), (4, 22_102, 5), (4, 10_014, 200), (4, 33_002, 5)],
        &[(4, 125_001, 1), (4, 22_202, 8), (4, 10_012, 200), (1, 0, 800_000)],
        &[(4, 135_001, 1), (4, 22_102, 8), (4, 10_014, 400), (4, 33_002, 10)],
        &[(4, 115_001, 1), (4, 145_001, 1), (4, 22_202, 10), (4, 10_012, 400), (1, 0, 1_000_000)],
        &[(4, 27_501, 1), (4, 28_006, 1), (4, 22_102, 10), (4, 10_204, 50), (4, 33_003, 10)],
        &[(4, 28_202, 1), (4, 22_202, 12), (4, 15_005, 2_000), (1, 0, 1_500_000)],
        &[(4, 135_004, 1), (4, 125_004, 1), (4, 22_102, 12), (4, 10_204, 100), (4, 33_003, 20)],
        &[(4, 145_004, 1), (4, 115_004, 1), (4, 22_202, 15), (4, 15_005, 3_000), (1, 0, 2_000_000)],
        &[(4, 27_506, 2), (4, 28_006, 1), (4, 22_102, 15), (4, 10_014, 5_000), (1, 0, 3_000_000)],
        &[(4, 204_019, 1), (4, 28_006, 1), (4, 22_202, 20), (4, 181_002, 30), (1, 0, 4_000_000)],
        &[(4, 28_301, 1), (4, 22_102, 20), (4, 10_014, 8_000), (1, 0, 5_000_000)],
    ];
    REWARDS.get(vip_lv as usize).copied().unwrap_or(REWARDS[16])
}

struct ActStarGiftTier {
    id: u32,
    req_level: u32,
    gold: u64,
    copper: u64,
    items: &'static [(u32, u32)],
}

const ACT_STAR_GIFT_TIERS: &[ActStarGiftTier] = &[
    ActStarGiftTier { id: 1, req_level: 1, gold: 188, copper: 50_000, items: &[(10_010, 20), (50_406, 10)] },
    ActStarGiftTier { id: 2, req_level: 10, gold: 288, copper: 100_000, items: &[(22_102, 2), (50_406, 15)] },
    ActStarGiftTier { id: 3, req_level: 20, gold: 388, copper: 150_000, items: &[(16_012, 3), (50_406, 20)] },
    ActStarGiftTier { id: 4, req_level: 30, gold: 588, copper: 200_000, items: &[(22_202, 3), (50_406, 25)] },
    ActStarGiftTier { id: 5, req_level: 40, gold: 888, copper: 300_000, items: &[(17_002, 10), (50_406, 30)] },
    ActStarGiftTier { id: 6, req_level: 50, gold: 1_288, copper: 500_000, items: &[(30_003, 2), (15_201, 5)] },
    ActStarGiftTier { id: 7, req_level: 60, gold: 1_888, copper: 800_000, items: &[(31_001, 1), (14_085, 5)] },
];

const ACT_STAR_SIGN_LEVELS: &[u32] = &[5, 10, 20, 30, 40, 50, 60];

fn decompose_kind_for_method(m: &str) -> Option<(RefineryDecomposeKind, bool, bool)> {
    let (base, preview) = m.strip_suffix("Preview").map_or((m, false), |s| (s, true));
    let (kind, ret_triplets) = match base {
        "refinery.refineryHeroes" | "refinery.refineryHeros" | "refinery.refineryHero" => (RefineryDecomposeKind::Heroes, false),
        "refinery.refineryArm" => (RefineryDecomposeKind::Arm, false),
        "refinery.refineryTreasure" => (RefineryDecomposeKind::Treasure, false),
        "refinery.refineryAwake" | "refinery.refineryAwakeItem" => (RefineryDecomposeKind::Awake, false),
        "refinery.refineryPet" => (RefineryDecomposeKind::Pet, false),
        "refinery.refinerySpirit" => (RefineryDecomposeKind::Spirit, false),
        "refinery.resolveSpirit" | "spirit.resolveSpirit" => (RefineryDecomposeKind::ResolveSpirit, false),
        "refinery.refineryGodArm" => (RefineryDecomposeKind::GodArm, false),
        "refinery.refineryGodAnimal" | "refinery.refineryTopAnimal" => (RefineryDecomposeKind::GodAnimal, false),
        "refinery.refineryBrochures" | "refinery.refineryBrochure" => (RefineryDecomposeKind::Brochures, false),
        "refinery.refineryYanWu" => (RefineryDecomposeKind::YanWu, false),
        "soulSkill.refinery" | "refinery.refinerySoulSkill" => (RefineryDecomposeKind::SoulSkill, true),
        _ => return None,
    };
    Some((kind, preview, ret_triplets))
}

fn reborn_kind_for_method(m: &str) -> Option<(RefineryRebornKind, bool, bool)> {
    let (base, preview) = m
        .strip_suffix("Preview")
        .or_else(|| m.strip_suffix("CostShow"))
        .map_or((m, false), |s| (s, true));
    let (kind, ret_triplets) = match base {
        "refinery.rebornHero" => (RefineryRebornKind::Hero, false),
        "refinery.rebornOrangeHero" => (RefineryRebornKind::OrangeHero, false),
        "refinery.rebornArm" => (RefineryRebornKind::Arm, false),
        "refinery.rebornTreasure" => (RefineryRebornKind::Treasure, false),
        "refinery.rebornAwake" | "refinery.rebornAwakeItem" => (RefineryRebornKind::Awake, false),
        "refinery.rebornSpirit" => (RefineryRebornKind::Spirit, false),
        "refinery.rebornPet" => (RefineryRebornKind::Pet, false),
        "refinery.rebornGodArm" => (RefineryRebornKind::GodArm, false),
        "refinery.rebornGodAnimal" => (RefineryRebornKind::GodAnimal, false),
        "refinery.rebornTopAnimal" => (RefineryRebornKind::TopAnimal, false),
        "refinery.rebornBrochure" => (RefineryRebornKind::Brochure, false),
        "refinery.rebornCounsellorEquip" => (RefineryRebornKind::CounsellorEquip, false),
        "refinery.rebornSoulStone" => (RefineryRebornKind::SoulStone, false),
        "refinery.rebornSoulJade" => (RefineryRebornKind::SoulJade, false),
        "refinery.rebornRune" | "refinery.rebornGem" => (RefineryRebornKind::Rune, false),
        "heroPill.reborn" | "refinery.rebornHeroPill" => (RefineryRebornKind::HeroPill, true),
        "dress.rebornDress" | "heroSkin.reborn" | "refinery.rebornDress" => (RefineryRebornKind::Dress, false),
        "soulSkill.reborn" | "refinery.rebornSoulSkill" => (RefineryRebornKind::SoulSkill, true),
        _ => return None,
    };
    Some((kind, preview, ret_triplets))
}

// ============================================================================
// Declarative Quality Promotion Table (`heroGold.*`, `darkGold.*`, `purpleGold.*`,
// `colorGold.*`, `nirvanaGold.*`, `trayGold.*`, `gildGold.*`, `ironGold.*`, `forge.to*`)
// ============================================================================

#[derive(Clone, Copy)]
enum HeroTierField {
    Red,
    Gold,
    DarkGold,
    PurpleGold,
    ColorGold,
    NirvanaGold,
    GildGold,
    IronGold,
}

impl HeroTierField {
    fn roll(self, h: &mut HeroInstance) {
        if matches!(self, Self::Red) {
            h.evolve_level = h.evolve_level.saturating_add(1);
            return;
        }
        let (rank, level) = match self {
            Self::Red => unreachable!(),
            Self::Gold => (&mut h.gold_rank, &mut h.gold_level),
            Self::DarkGold => (&mut h.dark_gold_rank, &mut h.dark_gold_level),
            Self::PurpleGold => (&mut h.purple_gold_rank, &mut h.purple_gold_level),
            Self::ColorGold => (&mut h.color_gold_rank, &mut h.color_gold_level),
            Self::NirvanaGold => (&mut h.nirvana_gold_rank, &mut h.nirvana_gold_level),
            Self::GildGold => (&mut h.gild_gold_rank, &mut h.gild_gold_level),
            Self::IronGold => (&mut h.iron_gold_rank, &mut h.iron_gold_level),
        };
        *level = level.saturating_add(1);
        if *level >= 5 {
            *rank = rank.saturating_add(1);
            *level = 0;
        } else {
            *rank = (*rank).max(1);
        }
    }
}

struct QualityTierSpec {
    prefix: &'static str,
    forge_tag: &'static str,
    hero_field: HeroTierField,
    equip_rank_key: &'static str,
    equip_level_key: &'static str,
    route_key: Option<&'static str>,
    gift_key: Option<&'static str>,
}

const QUALITY_TIER_SPECS: &[QualityTierSpec] = &[
    QualityTierSpec {
        prefix: "ironGold.",
        forge_tag: "IronGold",
        hero_field: HeroTierField::IronGold,
        equip_rank_key: "iron_gold_rank",
        equip_level_key: "iron_gold_level",
        route_key: Some("iron_gold_route"),
        gift_key: Some("iron_gold_gift"),
    },
    QualityTierSpec {
        prefix: "gildGold.",
        forge_tag: "GildGold",
        hero_field: HeroTierField::GildGold,
        equip_rank_key: "gild_gold_rank",
        equip_level_key: "gild_gold_level",
        route_key: Some("gild_gold_route"),
        gift_key: Some("gild_gold_gift"),
    },
    QualityTierSpec {
        prefix: "nirvanaGold.",
        forge_tag: "NirvanaGold",
        hero_field: HeroTierField::NirvanaGold,
        equip_rank_key: "nirvana_gold_rank",
        equip_level_key: "nirvana_gold_level",
        route_key: Some("nirvana_gold_route"),
        gift_key: Some("nirvana_gold_gift"),
    },
    QualityTierSpec {
        prefix: "trayGold.",
        forge_tag: "TrayGold",
        hero_field: HeroTierField::NirvanaGold,
        equip_rank_key: "nirvana_gold_rank",
        equip_level_key: "nirvana_gold_level",
        route_key: Some("nirvana_gold_route"),
        gift_key: Some("nirvana_gold_gift"),
    },
    QualityTierSpec {
        prefix: "colorGold.",
        forge_tag: "ColorGold",
        hero_field: HeroTierField::ColorGold,
        equip_rank_key: "color_gold_rank",
        equip_level_key: "color_gold_level",
        route_key: Some("color_gold_route"),
        gift_key: Some("color_gold_gift"),
    },
    QualityTierSpec {
        prefix: "purpleGold.",
        forge_tag: "PurpleGold",
        hero_field: HeroTierField::PurpleGold,
        equip_rank_key: "purple_gold_rank",
        equip_level_key: "purple_gold_level",
        route_key: Some("purple_gold_route"),
        gift_key: None,
    },
    QualityTierSpec {
        prefix: "darkGold.",
        forge_tag: "DarkGold",
        hero_field: HeroTierField::DarkGold,
        equip_rank_key: "dark_gold_rank",
        equip_level_key: "dark_gold_level",
        route_key: None,
        gift_key: None,
    },
    QualityTierSpec {
        prefix: "heroRed.",
        forge_tag: "Red",
        hero_field: HeroTierField::Red,
        equip_rank_key: "red_rank",
        equip_level_key: "red_level",
        route_key: None,
        gift_key: None,
    },
    QualityTierSpec {
        prefix: "heroGold.",
        forge_tag: "Gold",
        hero_field: HeroTierField::Gold,
        equip_rank_key: "gold_rank",
        equip_level_key: "gold_level",
        route_key: None,
        gift_key: None,
    },
];

fn match_quality_tier(m: &str) -> Option<(&'static QualityTierSpec, bool)> {
    if let Some(rest) = m
        .strip_prefix("forge.to")
        .or_else(|| m.strip_prefix("forge.oneKeyTo"))
        .or_else(|| m.strip_prefix("forge.choose"))
        .or_else(|| m.strip_prefix("forge.add"))
        .or_else(|| m.strip_prefix("forge.reset"))
    {
        if let Some(spec) = QUALITY_TIER_SPECS
            .iter()
            .find(|s| rest.starts_with(s.forge_tag))
        {
            return Some((spec, true));
        }
        if m.starts_with("forge.to") || m.starts_with("forge.oneKeyTo") {
            return Some((&QUALITY_TIER_SPECS[QUALITY_TIER_SPECS.len() - 1], true));
        }
    }
    QUALITY_TIER_SPECS
        .iter()
        .find(|s| m.starts_with(s.prefix))
        .map(|s| (s, false))
}

fn apply_item_tier_promotion(
    it: &mut BagItem,
    spec: &QualityTierSpec,
    m: &str,
    arg1_u32: u32,
) {
    if m.starts_with("forge.choose") && m.contains("Route") {
        let rk = spec.route_key.unwrap_or("color_gold_route");
        it.va_item_text.insert(rk.into(), PlayerJson::from(arg1_u32.max(1)));
        return;
    }
    if m.starts_with("forge.reset") && m.contains("Gift") {
        if let Some(gk) = spec.gift_key {
            it.va_item_text.insert(format!("va_{gk}"), PlayerJson::empty_object());
        }
        return;
    }
    if m.starts_with("forge.add") && m.contains("Gift") {
        let gk = spec.gift_key.unwrap_or("color_gold_gift");
        let va_key = format!("va_{gk}");
        let mut gmap = it
            .va_item_text
            .get(&va_key)
            .and_then(PlayerJson::as_object)
            .cloned()
            .unwrap_or_default();
        let k = arg1_u32.max(1).to_string();
        let cur = gmap.get(&k).and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
        gmap.insert(k, PlayerJson::from(cur.saturating_add(1)));
        it.va_item_text.insert(va_key, PlayerJson::Object(gmap));
        return;
    }

    let cur_rank = it
        .va_item_text
        .get(spec.equip_rank_key)
        .and_then(PlayerJson::as_i64)
        .unwrap_or(0)
        .max(0) as u32;
    let cur_level = it
        .va_item_text
        .get(spec.equip_level_key)
        .and_then(PlayerJson::as_i64)
        .unwrap_or(0)
        .max(0) as u32;
    let mut next_rank = cur_rank;
    let mut next_level = cur_level.saturating_add(1);
    if next_level >= 5 {
        next_rank = next_rank.saturating_add(1);
        next_level = 0;
    } else {
        next_rank = next_rank.max(1);
    }

    it.va_item_text
        .insert(spec.equip_rank_key.into(), PlayerJson::from(next_rank));
    it.va_item_text
        .insert(spec.equip_level_key.into(), PlayerJson::from(next_level));
    if let Some(rk) = spec.route_key {
        it.va_item_text
            .entry(rk.into())
            .or_insert_with(|| PlayerJson::from(1u32));
    }
    match spec.forge_tag {
        "Red" => {
            it.va_item_text.insert("star_level".into(), PlayerJson::from(next_rank));
            it.va_item_text.insert("godArm_red_rank".into(), PlayerJson::from(next_rank));
            it.va_item_text.insert("godAnimal_red_rank".into(), PlayerJson::from(next_rank));
            it.va_item_text.insert("godAnimal_red_level".into(), PlayerJson::from(next_level));
            it.va_item_text.insert("topAnimal_red_rank".into(), PlayerJson::from(next_rank));
            it.va_item_text.insert("topAnimal_red_level".into(), PlayerJson::from(next_level));
        }
        "Gold" => {
            it.va_item_text.insert("godArm_gold_rank".into(), PlayerJson::from(next_rank));
            it.va_item_text.insert("godAnimal_gold_rank".into(), PlayerJson::from(next_rank));
            it.va_item_text.insert("godAnimal_gold_level".into(), PlayerJson::from(next_level));
            it.va_item_text.insert("topAnimal_gold_rank".into(), PlayerJson::from(next_rank));
            it.va_item_text.insert("topAnimal_gold_level".into(), PlayerJson::from(next_level));
        }
        _ => {}
    }
}

fn promote_item_quality_tier_anywhere(
    p: &mut PlayerProfile,
    tid_u64: u64,
    spec: &QualityTierSpec,
    m: &str,
    arg1_u32: u32,
) -> Result<Vec<BagItem>, PlayerError> {
    let mut bag_upserted = Vec::new();
    let mut found = false;
    if let Some(gid) = resolve_bag_gid(p, tid_u64) {
        if let Some(bt) = BagType::from_gid(gid) {
            if let Some(it) = p.inventory.bags.get_mut(&bt).and_then(|s| s.get_mut(&gid)) {
                apply_item_tier_promotion(it, spec, m, arg1_u32);
                bag_upserted.push(it.clone());
                found = true;
            }
        }
    }
    if !found {
        for sm in p
            .formation
            .arming
            .values_mut()
            .chain(p.formation.spirit.values_mut())
        {
            for it in sm.values_mut() {
                if it.item_id == tid_u64 || (it.gid > 0 && u64::from(it.gid) == tid_u64) {
                    apply_item_tier_promotion(it, spec, m, arg1_u32);
                    found = true;
                }
            }
        }
    }
    if !found {
        for it in p
            .formation
            .godanimal
            .values_mut()
            .flatten()
            .chain(p.formation.topanimal.values_mut().flatten())
        {
            if it.item_id == tid_u64 || (it.gid > 0 && u64::from(it.gid) == tid_u64) {
                apply_item_tier_promotion(it, spec, m, arg1_u32);
                found = true;
            }
        }
    }
    if !found {
        return Err(PlayerError::ItemNotFound(tid_u64.to_string()));
    }
    p.recalculate_fight_force();
    Ok(bag_upserted)
}

fn handle_quality_promotion(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let _ = bump_item_va_u32_anywhere;
    let (spec, is_forge_to) = match_quality_tier(m)?;
    let target = arg_i64(req, 0).unwrap_or(0);
    if target <= 0 {
        return rpc_err("invalid_promotion_target");
    }
    let tid_u64 = target as u64;
    let is_gift_add = m.contains("addHero") && m.ends_with("Gift");
    let is_gift_reset = m.contains("resetHero") && m.ends_with("Gift");
    let is_item_aux = is_forge_to
        && (m.starts_with("forge.choose")
            || m.starts_with("forge.add")
            || m.starts_with("forge.reset"));
    let arg1_u32 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
    let gift_id_arg = arg1_u32.to_string();
    let now_ts = ctx.now_ts;

    ctx.mutate_sync(
        |p| {
            let has_hero = !is_forge_to && p.heroes.contains_key(&tid_u64);
            let has_item = resolve_any_item_id(p, tid_u64).is_some();
            if !has_hero && !has_item && !p.heroes.contains_key(&tid_u64) {
                return Err(if is_forge_to {
                    PlayerError::ItemNotFound(tid_u64.to_string())
                } else {
                    PlayerError::HeroNotFound(tid_u64)
                });
            }
            if !is_gift_add && !is_gift_reset && !is_item_aux && m != "heroGold.activateTask" {
                p.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;
            }
            if !is_forge_to || !has_item {
                if let Some(h) = p.heroes.get_mut(&tid_u64) {
                    if m == "heroGold.activateTask" {
                        h.gold_status = 1;
                    } else if m == "heroGold.receiveTask" {
                        h.gold_status = 2;
                        h.gold_rank = h.gold_rank.max(1);
                    } else if is_gift_add || is_gift_reset {
                        let tier_key = spec.gift_key.unwrap_or("color_gold_gift");
                        let cfg_key = format!("hero_gift_{tid_u64}_{tier_key}");
                        if is_gift_reset {
                            p.va_config.insert(cfg_key, PlayerJson::empty_object());
                        } else {
                            let mut gmap = p
                                .va_config
                                .get(&cfg_key)
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            let cur = gmap.get(&gift_id_arg).and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
                            gmap.insert(gift_id_arg, PlayerJson::from(cur.saturating_add(1)));
                            p.va_config.insert(cfg_key, PlayerJson::Object(gmap));
                        }
                    } else {
                        spec.hero_field.roll(h);
                    }
                    p.recalculate_fight_force();
                    return Ok((BagDelta::new(), ()));
                }
            }
            let upserted = promote_item_quality_tier_anywhere(p, tid_u64, spec, m, arg1_u32)?;
            Ok((bag_delta_from_upserted(upserted), ()))
        },
        |updated, ()| {
            if matches!(
                m,
                "heroGold.oneKeyGold"
                    | "darkGold.oneKeyDarkGold"
                    | "purpleGold.oneKeyPurpleGold"
                    | "colorGold.oneKeyPromote"
                    | "trayGold.oneKeyTrayGold"
                    | "trayGold.oneKeyPromote"
            ) {
                let h = updated.heroes.get(&tid_u64);
                vmap!(
                    "ret" => "ok",
                    "hero_gold_rank" => h.map_or(1, |x| x.gold_rank as i32),
                    "hero_gold_level" => h.map_or(0, |x| x.gold_level as i32),
                    "hero_dark_gold_rank" => h.map_or(1, |x| x.dark_gold_rank as i32),
                    "hero_dark_gold_level" => h.map_or(0, |x| x.dark_gold_level as i32),
                    "hero_purple_gold_rank" => h.map_or(1, |x| x.purple_gold_rank as i32),
                    "hero_purple_gold_level" => h.map_or(0, |x| x.purple_gold_level as i32),
                    "hero_color_gold_rank" => h.map_or(1, |x| x.color_gold_rank as i32),
                    "hero_color_gold_level" => h.map_or(0, |x| x.color_gold_level as i32),
                )
            } else {
                Value::String("ok".into())
            }
        },
    )
}

// ============================================================================
// Mineral Pit (`mine.*` & Cross-Server `worldMine.*`) Shared Builders
// ============================================================================

fn mine_state_key(m: &str) -> (&'static str, bool) {
    let is_cs = m.starts_with("worldMine.");
    (if is_cs { "world_mine_state" } else { "mine_state" }, is_cs)
}

fn mine_tech_bonus(st: Option<&PlayerJson>) -> i32 {
    st.and_then(|v| v.get("opened_tech"))
        .and_then(PlayerJson::as_array)
        .map_or(0, |a| (a.len() as i32) * 500)
}

#[allow(clippy::too_many_arguments)]
fn build_mine_capture_dto(
    p: &PlayerProfile,
    uid: u64,
    is_cs: bool,
    bonus: i32,
    page: i32,
    position: i32,
    begin_time: u64,
    extend_num: i32,
) -> Value {
    let num_pid = p.pid.parse::<i64>().unwrap_or(uid as i64).max(0) as u64;
    if is_cs {
        let va_extra = vmap!(
            "uname" => p.uname.clone(),
            "level" => p.level as i32,
            "quality" => 1,
            "dressId" => p.dress_id as i32,
            "fightForce" => p.fc,
            "guildName" => "",
            "guildIcon" => 0,
            "uid" => uid as i32,
            "utid" => p.utid as i32,
            "bonus" => bonus,
        );
        vmap!(
            "page" => page,
            "position" => position,
            "server_id" => 1,
            "pid" => num_pid,
            "begin_time" => begin_time,
            "extend_num" => extend_num,
            "guild_id" => p.guild_id,
            "group_id" => 1,
            "va_extra" => va_extra,
        )
    } else {
        vmap!(
            "uid" => uid as i32,
            "pid" => num_pid,
            "uname" => p.uname.clone(),
            "utid" => p.utid as i32,
            "level" => p.level as i32,
            "fight_force" => p.fc,
            "page" => page,
            "position" => position,
            "begin_time" => begin_time,
            "extend_num" => extend_num,
            "guild_id" => p.guild_id,
            "guild" => "",
            "guild_icon" => 0,
            "bonus" => bonus,
            "quality" => 1,
            "dress_id" => p.dress_id as i32,
        )
    }
}

fn build_mine_clear_dto(is_cs: bool, page: i32, position: i32) -> Value {
    if is_cs {
        vmap!(
            "page" => page, "position" => position, "server_id" => 0, "pid" => 0,
            "begin_time" => 0, "extend_num" => 0, "guild_id" => 0, "group_id" => 0,
        )
    } else {
        vmap!(
            "uid" => 0, "pid" => 0, "uname" => "", "utid" => 1, "level" => 0, "fight_force" => 0,
            "page" => page, "position" => position, "begin_time" => 0, "extend_num" => 0,
            "guild_id" => 0, "guild" => "", "guild_icon" => 0, "bonus" => 0, "quality" => 1, "dress_id" => 0,
        )
    }
}

fn mine_refresh_push(is_cs: bool, is_tm: bool, payload: Value, now_i64: i64) -> S2cEnvelope {
    let cb = match (is_cs, is_tm) {
        (true, true) => "tmRe.worldMine.refreshMine",
        (true, false) => "re.worldMine.refreshMine",
        (false, true) => "tmRe.mine.refreshMine",
        (false, false) => "re.mine.refreshMine",
    };
    S2cEnvelope::push(cb, payload).with_time(now_i64)
}

fn collect_town_peer_pushes(
    gameplay: &mut GameplayEngine,
    uid: u64,
    now_ts: u64,
    now_i64: i64,
) -> Vec<(u64, S2cEnvelope)> {
    let Some(gp) = gameplay.players.get(&uid) else { return Vec::new() };
    gameplay
        .town
        .sync_player_appearance(gp, now_ts)
        .into_iter()
        .map(|(t_uid, pkt)| {
            (
                t_uid,
                S2cEnvelope::push(pkt.callback_name, dto_to_amf3(&pkt.ret, true)).with_time(now_i64),
            )
        })
        .collect()
}

pub fn try_handle_player_rpc(
    store: &mut PlayerStore,
    gameplay: &mut GameplayEngine,
    data_store: &GameDataStore,
    uid: u64,
    req: &RpcRequest,
    now_ts: u64,
) -> Option<Result<PlayerRpcSuccess, String>> {
    let now_i64 = now_ts as i64;
    let (norm_method, is_tm) = normalize_player_method(&req.method);
    let m = norm_method.as_str();
    let mut ctx = RpcCtx {
        store,
        gameplay,
        data_store,
        uid,
        is_tm,
        now_ts,
        now_i64,
    };

    if let Some((decomp_kind, preview_only, ret_triplets)) = decompose_kind_for_method(m) {
        let target_ids = parse_target_id_list(req);
        if target_ids.is_empty() {
            return rpc_err("empty_refinery_targets");
        }
        let make_ret = |o: &gserver_player::RefineryOutcome| {
            player_json_to_amf3(if ret_triplets { &o.reward_triplets } else { &o.reward_dict })
        };
        if preview_only {
            let Some(mut cloned) = ctx.store.get_player(uid).cloned() else {
                return rpc_err("player_missing");
            };
            return match cloned.refinery_decompose(decomp_kind, &target_ids, true, now_ts) {
                Ok(out) => rpc_ok(make_ret(&out)),
                Err(e) => rpc_err(map_player_err(e)),
            };
        }
        return ctx.mutate_sync(
            |p| {
                let out = p.refinery_decompose(decomp_kind, &target_ids, false, now_ts)?;
                let ret = make_ret(&out);
                Ok((out.bag_deltas, ret))
            },
            |_, ret| ret,
        );
    }

    if let Some((reborn_kind, preview_only, ret_triplets)) = reborn_kind_for_method(m) {
        let target_ids = parse_target_id_list(req);
        let Some(&target_id) = target_ids.first() else {
            return rpc_err("invalid_reborn_target");
        };
        let keep_destiny = req
            .args
            .get(1)
            .and_then(|v| match v { Value::Bool(b) => Some(*b), _ => v.as_i64().map(|n| n != 0) });
        let make_ret = |o: &gserver_player::RefineryOutcome| {
            player_json_to_amf3(if ret_triplets { &o.reward_triplets } else { &o.reward_dict })
        };
        if preview_only {
            let Some(mut cloned) = ctx.store.get_player(uid).cloned() else {
                return rpc_err("player_missing");
            };
            return match cloned.refinery_reborn(reborn_kind, target_id, keep_destiny, true, now_ts) {
                Ok(out) => rpc_ok(make_ret(&out)),
                Err(e) => rpc_err(map_player_err(e)),
            };
        }
        return ctx.mutate_sync(
            |p| {
                let mut first_out = p.refinery_reborn(reborn_kind, target_id, keep_destiny, false, now_ts)?;
                for &extra_id in target_ids.iter().skip(1) {
                    let next = p.refinery_reborn(reborn_kind, extra_id, keep_destiny, false, now_ts)?;
                    first_out.bag_deltas.merge(next.bag_deltas);
                }
                let ret = make_ret(&first_out);
                Ok((first_out.bag_deltas, ret))
            },
            |_, ret| ret,
        );
    }

    if let Some(res) = handle_quality_promotion(&mut ctx, req, m) {
        return Some(res);
    }

    match m {
        "bag.takeTmpBag" | "mine.leaveMine" | "worldMine.leaveMine" => rpc_ok_str(),
        "mine.sendResult" | "worldMine.sendResult" => rpc_ok_ret("ok"),
        "wash.getInfo"
        | "dress.getInfo"
        | "arena.getTopReports"
        | "mine.getEnemyInfo"
        | "mine.getAllReport"
        | "worldMine.getEnemyInfo"
        | "worldMine.getAllReport" => rpc_ok(Value::empty_array()),

        // ====================================================================
        // Economy, Rename, BuyCopper, Stamina & VIP Gifts (`[tm]User.*`)
        // ====================================================================
        "user.changeUname" => {
            let raw_name = req.args.first().and_then(Value::as_str).unwrap_or("").trim().to_string();
            if raw_name.is_empty() || raw_name.chars().count() > 15 {
                return rpc_err("invalid_uname");
            }
            let Some(cur_profile) = ctx.store.get_player(uid) else {
                return rpc_err("player_missing");
            };
            if cur_profile.uname == raw_name {
                return rpc_err("uname_unchanged");
            }
            if ctx.gameplay.players.values().any(|p| p.uid != uid && p.uname == raw_name) {
                return rpc_err("uname_used");
            }
            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                if p.uname_change_num > 0 {
                    p.consume_currency(CurrencyType::Gold, 100, now_ts)?;
                }
                p.uname = raw_name;
                p.uname_change_num = p.uname_change_num.saturating_add(1);
                Ok(())
            }) {
                return rpc_err(map_player_err(e));
            }
            resync_gameplay_with_store(ctx.store, ctx.gameplay, ctx.data_store, uid);
            let peer_pushes = collect_town_peer_pushes(ctx.gameplay, uid, now_ts, now_i64);
            ctx.finish_sync(None, &[], true, Vec::new(), peer_pushes, true, |_| Value::String("ok".into()))
        }

        "transferSex.getInfo" => ctx.read_profile(|p| {
            vmap!("count" => p.transfer_sex_count as i32, "buy_time" => p.transfer_sex_buy_time)
        }),

        "transferSex.transSex" => {
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            if cur.transfer_sex_count >= 2 {
                return rpc_err("transfer_sex_limit_reached");
            }
            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                if p.transfer_sex_count >= 2 {
                    return Err(PlayerError::InvalidParameter("transfer_sex_limit_reached".into()));
                }
                if !is_tm {
                    p.consume_currency(CurrencyType::Gold, 500, now_ts)?;
                }
                p.utid = if p.utid % 2 == 1 { p.utid + 1 } else { p.utid.saturating_sub(1).max(1) };
                if let Some(hero) = p.heroes.get_mut(&p.protagonist_hid) {
                    hero.htid = if (1..=36).contains(&hero.htid) {
                        if hero.htid % 2 == 1 { hero.htid + 1 } else { hero.htid - 1 }
                    } else {
                        p.utid
                    };
                }
                p.transfer_sex_count = p.transfer_sex_count.saturating_add(1);
                p.transfer_sex_buy_time = now_ts;
                Ok(())
            }) {
                let code = map_player_err(e);
                return rpc_err(if code.contains("transfer_sex_limit_reached") {
                    "transfer_sex_limit_reached".into()
                } else {
                    code
                });
            }
            resync_gameplay_with_store(ctx.store, ctx.gameplay, ctx.data_store, uid);
            let peer_pushes = collect_town_peer_pushes(ctx.gameplay, uid, now_ts, now_i64);
            ctx.finish_sync(None, &[], true, Vec::new(), peer_pushes, true, |_| Value::Bool(true))
        }

        "user.buyCopper" => {
            let count = match parse_optional_positive_u32(arg_val(req, 0), "invalid_buy_count") {
                Ok(Some(n)) => u64::from(n.min(50)),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            let unit_copper = 100_000u64;
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, 20 * count, now_ts)?;
                    p.grant_currency(CurrencyType::Copper, unit_copper * count, now_ts);
                    p.buy_copper_accum = p.buy_copper_accum.saturating_add(count as u32);
                    p.buy_copper_time = now_ts;
                    Ok(())
                },
                |_, ()| {
                    Value::dense_array(
                        (0..count)
                            .map(|_| Value::dense_array(vec![Value::Int(1), u64_to_amf3(unit_copper)]))
                            .collect(),
                    )
                },
            )
        }

        "user.buyExecution" | "user.addEnergy" | "user.buyStamina" => {
            let is_exec = m == "user.buyExecution";
            let count = match parse_optional_positive_u32(arg_val(req, 0), "invalid_buy_count") {
                Ok(Some(n)) => u64::from(n.min(20)),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, 20 * count, now_ts)?;
                    if is_exec {
                        p.grant_currency(CurrencyType::Execution, 25 * count, now_ts);
                        p.buy_execution_accum = p.buy_execution_accum.saturating_add(count as u32);
                        p.buy_execution_time = now_ts;
                    } else {
                        p.grant_currency(CurrencyType::Energy, 10 * count, now_ts);
                    }
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "user.openHeroBag" | "user.openHeroGrid" => {
            let times = match parse_optional_positive_u32(arg_val(req, 0), "invalid_expand_count") {
                Ok(Some(n)) => n.min(10),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| p.open_hero_bag_by_gold(times, now_ts).map(|_| ()),
                |_, ()| Value::Bool(true),
            )
        }

        "user.getVipGiftInfo" => ctx.read_profile(|p| {
            let mut bought = read_u32_set_from_va(p, "vip_gift_bought");
            bought.sort_unstable();
            bought.dedup();
            Value::dense_array(bought.into_iter().map(|v| Value::Int(v as i32)).collect())
        }),

        "user.buyVipGift" => {
            let vip_lv = arg_i64(req, 0).unwrap_or(-1);
            if !(0..=16).contains(&vip_lv) {
                return rpc_err("invalid_vip_level");
            }
            let vip_u32 = vip_lv as u32;
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            if cur.vip < vip_u32 {
                return rpc_err("vip_too_low");
            }
            let mut bought = read_u32_set_from_va(cur, "vip_gift_bought");
            if bought.contains(&vip_u32) {
                return rpc_err("vip_gift_already_bought");
            }
            let cost_gold = vip_gift_gold_cost(vip_u32);
            let gift_triplets = vip_gift_reward_triplets(vip_u32);
            ctx.mutate_sync_ok(|p| {
                p.consume_currency(CurrencyType::Gold, cost_gold, now_ts)?;
                let (delta, _) = crate::event_pay_rpcs::grant_triplets(p, gift_triplets, now_ts)?;
                bought.push(vip_u32);
                bought.sort_unstable();
                bought.dedup();
                write_u32_set_to_va(p, "vip_gift_bought", &bought);
                Ok(delta)
            })
        }

        // ====================================================================
        // Bag Expansion, Selling, Item Use, OpenBox & Fragment Synthesis
        // ====================================================================
        "bag.openGridByGold" => {
            let (bag_type, steps, _) = match parse_bag_expand_args(req, false) {
                Ok(parsed) => parsed,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| p.open_bag_grid_by_gold(bag_type, steps, now_ts).map(|_| ()),
                |_, ()| Value::String("ok".into()),
            )
        }

        "bag.openGridByItem" => {
            let (bag_type, steps, item_tid) = match parse_bag_expand_args(req, true) {
                Ok(parsed) => parsed,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| Ok(p.open_bag_grid_by_item(bag_type, item_tid, steps, now_ts)?.bag_deltas))
        }

        "bag.sellItems" | "bag.sellItem" => {
            let entries = match parse_sell_bag_entries(req) {
                Ok(list) => list,
                Err(code) => return rpc_err(code),
            };
            let ds = ctx.data_store;
            ctx.mutate_sync_ok(|p| Ok(p.sell_bag_items(&entries, Some(ds), now_ts)?.bag_deltas))
        }

        "refinery.refineryFragment" | "refinery.refinerySoul" | "refinery.refineryHeroLegend" => {
            let sell_kind = match m {
                "refinery.refinerySoul" => RefinerySellKind::Soul,
                "refinery.refineryHeroLegend" => RefinerySellKind::HeroLegend,
                _ => RefinerySellKind::Fragment,
            };
            let ids = parse_target_id_list(req);
            if ids.is_empty() {
                return rpc_err("empty_sell_list");
            }
            let ds = ctx.data_store;
            ctx.mutate_sync_ok(|p| {
                Ok(p.refinery_sell_fragments_or_props(sell_kind, &ids, Some(ds), now_ts)?.bag_deltas)
            })
        }

        "bag.useItem" | "exchange.useItemInBag" | "shop.use" => {
            let target_raw = arg_i64(req, 0).unwrap_or(0);
            if target_raw <= 0 {
                return rpc_err("invalid_gid");
            }
            let target_id = target_raw as u64;
            let Some(cur_prof) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            let Some(existing) = u32::try_from(target_id)
                .ok()
                .and_then(|g| cur_prof.inventory.get_by_gid(g))
                .or_else(|| cur_prof.inventory.get_by_item_id(target_id).map(|(_, it)| it))
                .cloned()
            else {
                return rpc_err("item_not_found");
            };
            let (a1_val, a2_val, a3_val) = (arg_val(req, 1), arg_val(req, 2), arg_val(req, 3));
            let (count, option_idx) = if let Some(a1_num) = a1_val.and_then(val_as_i64_loose) {
                if (a1_num >= 0 && a1_num as u64 == existing.item_id)
                    || (a1_num >= 1_000_000 && a2_val.is_some())
                {
                    if a1_num < 0 || a1_num as u64 != existing.item_id {
                        return rpc_err("item_id_mismatch");
                    }
                    let c = match parse_optional_positive_u32(a2_val, "invalid_item_count") {
                        Ok(Some(n)) => n,
                        Ok(None) => 1,
                        Err(code) => return rpc_err(code),
                    };
                    (c, extract_option_idx(a3_val))
                } else {
                    let c = match parse_optional_positive_u32(a1_val, "invalid_item_count") {
                        Ok(Some(n)) => n,
                        Ok(None) => 1,
                        Err(code) => return rpc_err(code),
                    };
                    (c, extract_option_idx(a2_val))
                }
            } else {
                let c = match parse_optional_positive_u32(a1_val, "invalid_item_count") {
                    Ok(Some(n)) => n,
                    Ok(None) => 1,
                    Err(code) => return rpc_err(code),
                };
                (c, extract_option_idx(a2_val))
            };
            let ds = ctx.data_store;
            let out = match ctx.store.mutate_player(uid, now_ts, |p| {
                p.use_item_in_bag(u64::from(existing.gid), count, option_idx, Some(ds), now_ts)
            }) {
                Ok(o) => o,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            ctx.finish_sync(
                Some(&out.bag_deltas),
                &out.summoned_hids,
                true,
                Vec::new(),
                Vec::new(),
                true,
                |_| player_json_to_amf3(&out.drop),
            )
        }

        "exchange.useItemInBagByTpl" => {
            let Ok(Some(tid)) = parse_optional_positive_u32(arg_val(req, 0), "invalid_item_args") else {
                return rpc_err("invalid_item_args");
            };
            let count = match parse_optional_positive_u32(arg_val(req, 1), "invalid_item_count") {
                Ok(Some(n)) => n,
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            let option_idx = extract_option_idx(arg_val(req, 2));
            let ds = ctx.data_store;
            let out = match ctx.store.mutate_player(uid, now_ts, |p| {
                p.use_item_by_tpl(tid, count, option_idx, Some(ds), now_ts)
            }) {
                Ok(o) => o,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            ctx.finish_sync(
                Some(&out.bag_deltas),
                &out.summoned_hids,
                true,
                Vec::new(),
                Vec::new(),
                false,
                |_| player_json_to_amf3(&out.drop),
            )
        }

        "exchange.getOpenBoxInfo" => ctx.read_profile(|p| player_json_to_amf3(&p.get_open_box_info())),

        "exchange.openRandgiftBoxByKey" | "exchange.openRandgiftBoxByGold" => {
            let chest_tid = match parse_optional_positive_u32(arg_val(req, 0), "invalid_box_id") {
                Ok(Some(t)) => t,
                Ok(None) => 33_001,
                Err(code) => return rpc_err(code),
            };
            let num = match parse_optional_positive_u32(arg_val(req, 1), "invalid_open_count") {
                Ok(Some(n)) => n.min(50),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            let by_gold = m == "exchange.openRandgiftBoxByGold";
            ctx.mutate_sync(
                |p| {
                    let out = if by_gold {
                        p.open_randgift_box_by_gold(chest_tid, num, now_ts)?
                    } else {
                        p.open_randgift_box_by_key(chest_tid, num, now_ts)?
                    };
                    let drops: Vec<Value> = out.drops.iter().map(player_json_to_amf3).collect();
                    Ok((out.bag_deltas, drops))
                },
                |_, drops| Value::dense_array(drops),
            )
        }

        // ====================================================================
        // Synthesis (`[tm]Exchange.compose*`, `emExchange.composeTreasure`, `quickCompose*`)
        // ====================================================================
        "exchange.composeHero" => {
            let raw_id = arg_i64(req, 0).unwrap_or(0);
            if raw_id <= 0 {
                return rpc_err("invalid_fragment_id");
            }
            let count = match parse_optional_positive_u32(arg_val(req, 1), "invalid_compose_count") {
                Ok(Some(n)) => n.min(20),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            let Some(frag_tid) = u32::try_from(raw_id)
                .ok()
                .filter(|&tid| (50_001..=60_000).contains(&tid) && cur.inventory.count_by_template(tid) > 0)
                .or_else(|| {
                    u32::try_from(raw_id)
                        .ok()
                        .and_then(|g| cur.inventory.get_by_gid(g).map(|it| it.item_template_id).filter(|&tid| (50_001..=60_000).contains(&tid)))
                        .or_else(|| cur.inventory.get_by_item_id(raw_id as u64).map(|(_, it)| it.item_template_id))
                        .or_else(|| u32::try_from(raw_id).ok())
                })
            else {
                return rpc_err("invalid_fragment_id");
            };
            if !(50_001..=60_000).contains(&frag_tid) {
                return rpc_err("not_hero_fragment");
            }
            let ds = ctx.data_store;
            let out = match ctx.store.mutate_player(uid, now_ts, |p| {
                p.compose_hero_from_frag(frag_tid, count, Some(ds), now_ts)
            }) {
                Ok(o) => o,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            let first_hid = out.summoned_hids.first().copied().unwrap_or(0);
            let first_htid = out.heroes.first().map_or(0, |h| h.htid);
            let heroes_map: Vec<(String, Value)> = out
                .heroes
                .iter()
                .map(|h| (h.hid.to_string(), player_json_to_amf3(&h.to_vnsg2_hero_info())))
                .collect();
            let hids_arr: Vec<Value> = out.summoned_hids.iter().copied().map(u64_to_amf3).collect();
            ctx.finish_sync(
                Some(&out.bag_deltas),
                &out.summoned_hids,
                false,
                Vec::new(),
                Vec::new(),
                false,
                |_| {
                    vmap!(
                        "ret" => "ok",
                        "hid" => first_hid,
                        "htid" => first_htid as i32,
                        "hids" => Value::dense_array(hids_arr),
                        "heroes" => Value::map(heroes_map),
                    )
                },
            )
        }

        "exchange.composeArm"
        | "exchange.composeTreasureByFragment"
        | "exchange.composeAwake"
        | "exchange.composeGodArm"
        | "exchange.composePet"
        | "exchange.composeNormal"
        | "exchange.composeGem"
        | "exchange.composeGodAnimal"
        | "exchange.composeTopAnimal"
        | "exchange.composeBrochure"
        | "exchange.composeYanWu"
        | "exchange.composeCounsellor"
        | "exchange.composeCounsellorEquip"
        | "exchange.composeSoulStone"
        | "exchange.composeSoulJade"
        | "exchange.composeHeroLegend"
        | "forge.composeSoulSkill" => {
            let raw_id = arg_i64(req, 0).unwrap_or(0);
            if raw_id <= 0 {
                return rpc_err("invalid_fragment_id");
            }
            let count = match arg_val(req, 1) {
                Some(Value::Array { .. } | Value::Object(_)) => 1,
                other => match parse_optional_positive_u32(other, "invalid_compose_count") {
                    Ok(Some(n)) => n.min(50),
                    Ok(None) => 1,
                    Err(code) => return rpc_err(code),
                },
            };
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            let ds = ctx.data_store;
            let Some(frag_tid) = u32::try_from(raw_id)
                .ok()
                .filter(|&tid| PlayerProfile::resolve_item_frag_recipe(tid, Some(ds)).is_ok() && cur.inventory.count_by_template(tid) > 0)
                .or_else(|| {
                    u32::try_from(raw_id)
                        .ok()
                        .and_then(|g| cur.inventory.get_by_gid(g).map(|it| it.item_template_id).filter(|&tid| PlayerProfile::resolve_item_frag_recipe(tid, Some(ds)).is_ok()))
                        .or_else(|| cur.inventory.get_by_item_id(raw_id as u64).map(|(_, it)| it.item_template_id))
                        .or_else(|| u32::try_from(raw_id).ok())
                })
            else {
                return rpc_err("invalid_fragment_id");
            };
            ctx.mutate_sync_bag_only(
                |p| Ok((p.compose_item_from_frag(frag_tid, count, Some(ds), now_ts)?.bag_deltas, ())),
                |_, ()| Value::String("ok".into()),
            )
        }

        "exchange.composeTreasure" => {
            let tid = match arg_val(req, 0) {
                Some(v @ (Value::Array { .. } | Value::Object(_))) => {
                    let mut ids = Vec::new();
                    collect_u64_ids_from_value(v, &mut ids);
                    if let Some(first_u32) = ids.into_iter().find_map(|id| u32::try_from(id).ok()) {
                        first_u32
                    } else if !value_as_list(v).is_empty() {
                        1
                    } else {
                        return rpc_err("invalid_treasure_id");
                    }
                }
                other => match parse_optional_positive_u32(other, "invalid_treasure_id") {
                    Ok(Some(t)) => t,
                    _ => return rpc_err("invalid_treasure_id"),
                },
            };
            let count = match arg_val(req, 1) {
                Some(Value::Array { .. } | Value::Object(_)) => 1,
                other => match parse_optional_positive_u32(other, "invalid_compose_count") {
                    Ok(Some(n)) => n.min(50),
                    Ok(None) => 1,
                    Err(code) => return rpc_err(code),
                },
            };
            let ds = ctx.data_store;
            ctx.mutate_sync_bag_only(
                |p| {
                    let out = if (400_000_001..=500_000_000).contains(&tid) {
                        p.compose_item_from_frag(tid, count, Some(ds), now_ts)?
                    } else {
                        p.compose_treasure(tid, count, Some(ds), now_ts)?
                    };
                    let first = out.created_items.first().map_or((0, 0, 0), |i| (i.item_template_id, i.gid, i.item_id));
                    Ok((out.bag_deltas, first))
                },
                |_, (ftid, fgid, fid)| {
                    vmap!("ret" => "ok", "item_template_id" => ftid as i32, "gid" => fgid as i32, "item_id" => fid)
                },
            )
        }

        "exchange.oneKeycomposeTreasure" | "exchange.oneKeyComposeTreasure" => {
            let ds = ctx.data_store;
            if arg_val(req, 0).is_none() {
                let mut found_out = None;
                let _ = ctx.store.mutate_player(uid, now_ts, |p| {
                    for cand in [182_001u32, 182_002, 182_003, 181_001, 181_002, 181_003] {
                        if let Ok(out) = p.one_key_compose_treasure(cand, Some(ds), now_ts) {
                            found_out = Some(out);
                            break;
                        }
                    }
                    Ok(())
                });
                let Some(out) = found_out else {
                    return rpc_ok(vmap!("ret" => "ok", "num" => 0, "gid" => 0));
                };
                let count = out.created_items.len() as i32;
                let fgid = out.created_items.first().map_or(0, |i| i.gid as i32);
                return ctx.finish_sync(Some(&out.bag_deltas), &[], false, Vec::new(), Vec::new(), false, |_| {
                    vmap!("ret" => "ok", "num" => count, "gid" => fgid)
                });
            }
            let Ok(Some(tid)) = parse_optional_positive_u32(arg_val(req, 0), "invalid_treasure_id") else {
                return rpc_err("invalid_treasure_id");
            };
            ctx.mutate_sync_bag_only(
                |p| {
                    let out = p.one_key_compose_treasure(tid, Some(ds), now_ts)?;
                    let info = (out.created_items.len() as i32, out.created_items.first().map_or(0, |i| i.gid as i32));
                    Ok((out.bag_deltas, info))
                },
                |_, (num, gid)| vmap!("ret" => "ok", "num" => num, "gid" => gid),
            )
        }

        "exchange.quickComposeArm"
        | "exchange.quickComposeTreasure"
        | "exchange.quickComposeAwake"
        | "exchange.quickComposeGodArm"
        | "exchange.quickComposeGem"
        | "exchange.quickCompose"
        | "exchange.quickComposeYanWuSoul" => {
            let is_yanwu = m == "exchange.quickComposeYanWuSoul";
            let filter = match m {
                "exchange.quickComposeArm" => Some(BagType::Fragment),
                "exchange.quickComposeTreasure" => Some(BagType::TreasureFragment),
                "exchange.quickComposeAwake" => Some(BagType::AwakeFragment),
                "exchange.quickComposeGodArm" => Some(BagType::GodArmFragment),
                "exchange.quickComposeGem" => Some(BagType::Gem),
                "exchange.quickComposeYanWuSoul" => Some(BagType::YanWuSoul),
                _ => None,
            };
            let ds = ctx.data_store;
            ctx.mutate_sync_bag_only(
                |p| {
                    let out = p.quick_compose_from_frag(filter, Some(ds), now_ts)?;
                    let mut counts: BTreeMap<u32, i32> = BTreeMap::new();
                    for it in &out.created_items {
                        *counts.entry(it.item_template_id).or_insert(0) += it.item_num.max(1) as i32;
                    }
                    Ok((out.bag_deltas, counts))
                },
                |_, counts| {
                    if is_yanwu && counts.is_empty() {
                        Value::empty_array()
                    } else {
                        Value::map(counts.into_iter().map(|(tid, cnt)| (tid.to_string(), Value::Int(cnt))))
                    }
                },
            )
        }

        "exchange.exchangeAwake" => {
            let Ok(Some(target_tid)) = parse_optional_positive_u32(arg_val(req, 0), "invalid_awake_id") else {
                return rpc_err("invalid_awake_id");
            };
            let universal_tid = match parse_optional_nonneg_u32(arg_val(req, 1), "invalid_universal_id") {
                Ok(opt) => opt.unwrap_or(0),
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| p.exchange_awake_vnsg2(target_tid, universal_tid, now_ts))
        }

        // ====================================================================
        // Hero Roster, LevelUp, Skill, Evolve, Awake, Star, Wash, Pill & Dress
        // ====================================================================
        "hero.getAllHeroes" => ctx.read_profile(|p| {
            if p.heroes.is_empty() {
                Value::empty_array()
            } else {
                Value::map(
                    p.heroes
                        .iter()
                        .map(|(hid, h)| (hid.to_string(), player_json_to_amf3(&h.to_vnsg2_hero_info()))),
                )
            }
        }),

        "hero.heroLevelUp" | "hero.levelUp" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let raw_levels_arg = req
                .args
                .get(1)
                .or_else(|| req.arg_zero().and_then(|_| req.arg_at_lua0(2)));
            let levels = match parse_optional_positive_u32(raw_levels_arg, "invalid_level_count") {
                Ok(Some(n)) => n.min(50),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    let out = p.hero_level_up_vnsg2(hid as u64, levels, now_ts)?;
                    let d = out.bag_deltas.clone();
                    Ok((d, out))
                },
                |updated, out| {
                    let item_cost = if out.item_cost.is_empty() {
                        Value::empty_array()
                    } else {
                        Value::map(out.item_cost.iter().map(|(t, c)| (t.to_string(), Value::Int(*c as i32))))
                    };
                    vmap!(
                        "ret" => "ok",
                        "hid" => out.hid,
                        "oldLv" => out.old_lv as i32,
                        "newlv" => out.newlv as i32,
                        "level" => out.newlv as i32,
                        "exp" => out.exp,
                        "itemCost" => item_cost,
                        "fight_force" => updated.fc,
                    )
                },
            )
        }

        "hero.skillLevelUp" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let explicit_skill_id = match parse_optional_positive_u32(arg_val(req, 1), "invalid_skill_id") {
                Ok(v) => v,
                Err(code) => return rpc_err(code),
            };
            let ds = ctx.data_store;
            ctx.mutate_sync_user(
                |p| {
                    if !p.heroes.contains_key(&(hid as u64)) {
                        return Err(PlayerError::HeroNotFound(hid as u64));
                    }
                    p.consume_currency(CurrencyType::Copper, 2_000, now_ts)?;
                    let hero = p.heroes.get_mut(&(hid as u64)).expect("checked");
                    let skill_id = explicit_skill_id.unwrap_or_else(|| {
                        ds.resolve_hero_battle_skills(hero.htid, hero.awake_rank).normal_skill_id
                    });
                    if !hero.talent.contains(&skill_id) {
                        hero.talent.push(skill_id);
                    }
                    hero.hero_star_level = hero.hero_star_level.saturating_add(1);
                    let lv = hero.hero_star_level;
                    p.recalculate_fight_force();
                    Ok(lv)
                },
                |_, lv| vmap!("ret" => "ok", "hid" => hid as u64, "skill_lv" => lv as i32),
            )
        }

        "evolve.doEvolve" | "evolve.oneKeyEvolve" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let one_key = m == "evolve.oneKeyEvolve";
            let mut explicit_sac_hids = Vec::new();
            if let Some(second) = req.args.get(1) {
                collect_u64_ids_from_value(second, &mut explicit_sac_hids);
            }
            ctx.mutate_sync(
                |p| {
                    if !explicit_sac_hids.is_empty() {
                        let ev = p.evolve_hero(hid as u64, &explicit_sac_hids, 5_000, now_ts)?;
                        Ok((BagDelta::new(), (ev, explicit_sac_hids)))
                    } else {
                        let out = p.evolve_hero_vnsg2(hid as u64, one_key, now_ts)?;
                        Ok((out.bag_deltas, (out.new_evolve_lv, out.del_hero_hids)))
                    }
                },
                |updated, (new_ev, del_hids)| {
                    vmap!(
                        "ret" => "ok",
                        "hid" => hid as u64,
                        "newEvolvelv" => new_ev as i32,
                        "evolve_level" => new_ev as i32,
                        "delHeroHids" => Value::dense_array(del_hids.into_iter().map(u64_to_amf3).collect()),
                        "fight_force" => updated.fc,
                    )
                },
            )
        }

        "evolve.surmount" | "hero.upgrade" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            ctx.mutate_sync_user(
                |p| p.upgrade_hero(hid as u64, 5_000, now_ts),
                |updated, new_up| {
                    vmap!(
                        "ret" => "ok",
                        "hid" => hid as u64,
                        "upgrade_level" => new_up as i32,
                        "delHeroHids" => Value::empty_array(),
                        "fight_force" => updated.fc,
                    )
                },
            )
        }

        "hero.awake" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            ctx.mutate_sync(
                |p| {
                    let (rk, lv, d) = p.awake_hero(hid as u64, now_ts)?;
                    Ok((d, (rk, lv)))
                },
                |updated, (rk, lv)| {
                    vmap!(
                        "ret" => "ok",
                        "hid" => hid as u64,
                        "awake_rank" => rk as i32,
                        "awake_level" => lv as i32,
                        "delHeroHids" => Value::empty_array(),
                        "fight_force" => updated.fc,
                    )
                },
            )
        }

        "hero.lock" | "hero.unLock" | "hero.unlock" => {
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let lock = m == "hero.lock";
            ctx.mutate_quiet(|p| p.set_hero_lock(hid as u64, lock).map(|()| Value::String("ok".into())))
        }

        "herostar.levelUp"
        | "herostar.oneKeylevelUp"
        | "herostar.oneKeyLevelUp"
        | "herostar.levelUpToMax"
        | "hero.upgradeStar" => {
            let hid = arg_i64(req, 0).unwrap_or_else(|| {
                ctx.store.get_player(uid).map_or(0, |p| p.protagonist_hid as i64)
            });
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            let is_auto = m != "herostar.levelUp";
            ctx.mutate_sync(
                |p| {
                    let (lv, pos, d) = p.upgrade_hero_star(hid as u64, is_auto, now_ts)?;
                    Ok((d, (lv, pos)))
                },
                |_, (lv, pos)| {
                    if !is_auto {
                        Value::Bool(true)
                    } else {
                        vmap!("curPos" => pos as i32, "curLevel" => lv as i32, "failPos" => Value::empty_array())
                    }
                },
            )
        }

        "wash.doWash"
        | "wash.wash"
        | "wash.oneKeyWash"
        | "wash.save"
        | "wash.replaceWash"
        | "wash.cancel"
        | "wash.transferWash"
        | "wash.getBox" => {
            if matches!(m, "wash.cancel" | "wash.getBox") {
                return rpc_ok_str();
            }
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            if m == "wash.transferWash" {
                let to_hid = arg_i64(req, 1).unwrap_or(0);
                return ctx.mutate_sync_user(
                    |p| {
                        let from_wash = p
                            .heroes
                            .get(&(hid as u64))
                            .ok_or(PlayerError::HeroNotFound(hid as u64))?
                            .va_use_wash
                            .clone();
                        let target_hid = if to_hid > 0 && to_hid != hid {
                            if let Some(dst) = p.heroes.get_mut(&(to_hid as u64)) {
                                dst.va_use_wash.extend(from_wash);
                                Some(to_hid as u64)
                            } else {
                                None
                            }
                        } else {
                            Some(hid as u64)
                        };
                        let wj = target_hid
                            .and_then(|id| p.heroes.get(&id))
                            .and_then(|h| h.to_vnsg2_hero_info().get("va_hero")?.get("wash").cloned())
                            .unwrap_or_else(PlayerJson::empty_object);
                        p.recalculate_fight_force();
                        Ok(wj)
                    },
                    |_, wj| player_json_to_amf3(&wj),
                );
            }
            let apply_replace = matches!(m, "wash.save" | "wash.replaceWash");
            let times = if m == "wash.oneKeyWash" {
                5
            } else {
                match arg_val(req, 1) {
                    Some(Value::Array { .. } | Value::Object(_)) => 1,
                    Some(v) if val_as_i64_loose(v) == Some(0) => 1,
                    other => match parse_optional_positive_u32(other, "invalid_wash_times") {
                        Ok(Some(n)) => n.min(10),
                        Ok(None) => 1,
                        Err(code) => return rpc_err(code),
                    },
                }
            };
            let use_gold = arg_i64(req, 2).unwrap_or(0) != 0;
            ctx.mutate_sync(
                |p| {
                    let (wj, d) = p.wash_hero(hid as u64, times, apply_replace, use_gold, now_ts)?;
                    Ok((d, wj))
                },
                |_, wj| player_json_to_amf3(&wj),
            )
        }

        "heroPill.addPill"
        | "heroPill.oneKeyAddPill"
        | "heroPill.levelUp"
        | "heroPill.promote"
        | "heroPill.inlay"
        | "heroPill.inlayOnekey"
        | "heroPill.compose"
        | "heroPill.composeOnekey" => {
            if matches!(m, "heroPill.compose" | "heroPill.composeOnekey") {
                return rpc_ok_ret("ok");
            }
            let hid = arg_i64(req, 0).unwrap_or(0);
            if hid <= 0 {
                return rpc_err("invalid_hid");
            }
            ctx.mutate_sync_user(
                |p| {
                    let h = p.heroes.get_mut(&(hid as u64)).ok_or(PlayerError::HeroNotFound(hid as u64))?;
                    h.hero_pill_level = h.hero_pill_level.saturating_add(1);
                    if h.hero_pill_level >= 10 {
                        h.hero_pill_level = 0;
                        h.hero_pill_rank = h.hero_pill_rank.saturating_add(1);
                    }
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| {
                    if matches!(m, "heroPill.promote" | "heroPill.levelUp") {
                        Value::empty_array()
                    } else {
                        Value::String("ok".into())
                    }
                },
            )
        }

        "dress.wear"
        | "dress.setDress"
        | "dressHero.setDress"
        | "dress.set"
        | "dress.setAttrDress"
        | "dress.strengthen"
        | "dress.reinforce"
        | "dress.reinforceOneKey" => {
            let dress_id = if matches!(m, "dress.set" | "dress.setAttrDress") {
                match parse_optional_nonneg_u32(arg_val(req, 0), "invalid_dress_id") {
                    Ok(opt) => opt.unwrap_or(0),
                    Err(code) => return rpc_err(code),
                }
            } else {
                match parse_optional_positive_u32(arg_val(req, 0), "invalid_dress_id") {
                    Ok(opt) => opt.unwrap_or(1),
                    Err(code) => return rpc_err(code),
                }
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut out = (0u32, 0u64);
                    match m {
                        "dress.setAttrDress" => p.attr_dress_id = dress_id,
                        "dress.reinforce" | "dress.reinforceOneKey" => {
                            let step = if m == "dress.reinforceOneKey" { 5 } else { 1 };
                            let cost = u64::from(step) * 10_000;
                            p.consume_currency(CurrencyType::Copper, cost, now_ts)?;
                            let lv = p.dress_info.entry(dress_id).or_insert(0);
                            *lv = (*lv).saturating_add(step);
                            out = (*lv, cost);
                        }
                        "dress.set" => {
                            p.dress_id = dress_id;
                            if dress_id > 0 {
                                p.dress_info.entry(dress_id).or_insert(1);
                            }
                        }
                        _ => {
                            p.dress_id = dress_id;
                            p.attr_dress_id = dress_id;
                            if dress_id > 0 {
                                let lv = p.dress_info.entry(dress_id).or_insert(0);
                                *lv = (*lv).saturating_add(1);
                            }
                        }
                    }
                    p.recalculate_fight_force();
                    Ok(out)
                },
                |_, (lv, copper)| {
                    if m == "dress.reinforceOneKey" {
                        vmap!("level" => lv as i32, "copper" => copper)
                    } else {
                        Value::Bool(true)
                    }
                },
            )
        }

        // Protagonist Star Soul (`[tm]starSoul.*`)
        "starSoul.getStarSoul" => ctx.read_profile(|p| {
            let st = p.va_config.get("star_soul_state").cloned().unwrap_or_else(PlayerJson::empty_object);
            let pages_val = st.get("pages").map(player_json_to_amf3).unwrap_or_else(Value::empty_array);
            let angry = st.get("angry_skill").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
            let gift = st.get("gift_skill").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
            let reset_num = st.get("reset_num").and_then(PlayerJson::as_i64).unwrap_or(0) as i32;
            Value::dense_array(vec![
                pages_val,
                vmap!("angry_skill" => angry, "gift_skill" => gift),
                vmap!("reset_num" => reset_num),
            ])
        }),

        "starSoul.upgradeStarSoul" => {
            let point_id = arg_i64(req, 0).unwrap_or(10101).max(1) as u32;
            let page_id = (point_id / 10_000).max(1);
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p.va_config.get("star_soul_state").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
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
                    let cur_lv = pts.get(&point_id.to_string()).and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    p.consume_currency(CurrencyType::Copper, 30_000 + u64::from(cur_lv) * 10_000, now_ts)?;
                    let ss_cost = 50 + u64::from(cur_lv) * 50;
                    if let Some(cur_ss) = p.va_config.get("star_soul").and_then(PlayerJson::as_u64).filter(|&s| s >= ss_cost) {
                        p.va_config.insert("star_soul".into(), PlayerJson::from(cur_ss - ss_cost));
                    }
                    pts.insert(point_id.to_string(), PlayerJson::from(cur_lv.saturating_add(1)));
                    p.va_config.insert("star_soul_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "starSoul.setSkill" | "starSoul.unsetSkill" => {
            let skill_id = arg_i64(req, 0).unwrap_or(0).max(0) as u32;
            let val = if m == "starSoul.unsetSkill" { 0 } else { skill_id };
            let key = if matches!(skill_id, 2 | 5 | 8 | 11 | 14 | 17 | 20 | 23 | 26 | 29) {
                "angry_skill"
            } else {
                "gift_skill"
            };
            ctx.mutate_quiet(|p| {
                let mut st = p.va_config.get("star_soul_state").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                st.insert(key.into(), PlayerJson::from(val));
                p.va_config.insert("star_soul_state".into(), PlayerJson::Object(st));
                Ok(Value::String("ok".into()))
            })
        }

        "starSoul.resetStarSoul" => ctx.mutate_sync_user(
            |p| {
                let mut st = p.va_config.get("star_soul_state").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                let rn = st.get("reset_num").and_then(PlayerJson::as_u64).unwrap_or(0).saturating_add(1);
                p.consume_currency(CurrencyType::Gold, 200, now_ts)?;
                st.insert("pages".into(), PlayerJson::empty_object());
                st.insert("angry_skill".into(), PlayerJson::from(0));
                st.insert("gift_skill".into(), PlayerJson::from(0));
                st.insert("reset_num".into(), PlayerJson::from(rn));
                p.va_config.insert("star_soul_state".into(), PlayerJson::Object(st));
                Ok(())
            },
            |_, ()| Value::String("ok".into()),
        ),

        "destiny.addNode" | "destiny.oneKeyAddNode" | "newDestiny.addNode" => {
            let req_node = arg_i64(req, 0).unwrap_or(0).max(0) as i32;
            let step = if m == "destiny.oneKeyAddNode" { 5u32 } else { 1u32 };
            ctx.mutate_sync_user(
                |p| {
                    p.destiny = if req_node > 0 { p.destiny.max(req_node) } else { p.destiny.saturating_add(step as i32) };
                    p.destiny_star = p.destiny_star.saturating_add(step);
                    p.recalculate_fight_force();
                    Ok((p.destiny, p.destiny_star))
                },
                |_, (dest, star)| {
                    if m == "destiny.oneKeyAddNode" {
                        Value::Int(dest)
                    } else {
                        vmap!("ret" => "ok", "destiny" => dest, "destiny_star" => star as i32)
                    }
                },
            )
        }

        "formationBook.levelUp" | "formationBook.useFormationBook" | "formationBook.reset" => {
            let book_id = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    match m {
                        "formationBook.levelUp" => {
                            let lv = p.formation.formation_book.lv_info.entry(book_id).or_insert(0);
                            *lv = lv.saturating_add(1);
                        }
                        "formationBook.useFormationBook" => {
                            p.formation.formation_book.cur_use = book_id;
                            p.formation.formation_book.lv_info.entry(book_id).or_insert(1);
                        }
                        _ => {
                            p.formation.formation_book.lv_info.remove(&book_id);
                            if p.formation.formation_book.cur_use == book_id {
                                p.formation.formation_book.cur_use = 0;
                            }
                        }
                    }
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "ploy.getInfo" => ctx.read_profile(|p| {
            let state = p.va_config.get("tm_ploy").and_then(PlayerJson::as_object);
            let ploys = state
                .and_then(|s| s.get("ploys"))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            let raw_slot = state.and_then(|s| s.get("slot")).and_then(PlayerJson::as_object);
            let slot_entries: Vec<(String, Value)> = (1..=5u32)
                .map(|idx| {
                    let k = idx.to_string();
                    let pid = raw_slot
                        .and_then(|m| m.get(&k))
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0)
                        .max(0) as i32;
                    (k, Value::Int(pid))
                })
                .collect();
            let slot_val = Value::map(slot_entries);
            vmap!("ploys" => ploys, "slot" => slot_val.clone(), "slots" => slot_val)
        }),

        "ploy.getPloy" | "ploy.upgradePloy" | "ploy.equipPloy" | "ploy.removePloy" | "ploy.transPloy" => {
            let a0 = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let a1 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut root = p.va_config.get("tm_ploy").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut ploys = root.get("ploys").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut slot = root.get("slot").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    match m {
                        "ploy.getPloy" => {
                            ploys.entry(a0.to_string()).or_insert_with(|| PlayerJson::from(1u32));
                        }
                        "ploy.upgradePloy" => {
                            let cur = ploys.get(&a0.to_string()).and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
                            ploys.insert(a0.to_string(), PlayerJson::from(cur.saturating_add(1)));
                        }
                        "ploy.equipPloy" => {
                            slot.insert(a0.to_string(), PlayerJson::from(a1));
                        }
                        "ploy.removePloy" => {
                            slot.remove(&a0.to_string());
                        }
                        _ => {
                            if let Some(val) = slot.remove(&a0.to_string()) {
                                slot.insert(a1.to_string(), val);
                            }
                        }
                    }
                    root.insert("ploys".into(), PlayerJson::Object(ploys));
                    root.insert("slot".into(), PlayerJson::Object(slot));
                    p.va_config.insert("tm_ploy".into(), PlayerJson::Object(root));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "greatSeal.getInfo" => ctx.read_profile(|p| {
            p.va_config.get("great_seal").map(player_json_to_amf3).unwrap_or_else(Value::empty_array)
        }),

        "greatSeal.compose"
        | "greatSeal.levelUp"
        | "greatSeal.addStar"
        | "greatSeal.equip"
        | "greatSeal.unload"
        | "greatSeal.transfer"
        | "greatSeal.reborn" => {
            let seal_id = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let pos = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut seals = p.va_config.get("great_seal").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let key = seal_id.to_string();
                    let mut entry = seals.get(&key).and_then(PlayerJson::as_object).cloned().unwrap_or_else(|| {
                        BTreeMap::from([
                            ("id".into(), PlayerJson::from(seal_id)),
                            ("level".into(), PlayerJson::from(1u32)),
                            ("star".into(), PlayerJson::from(0u32)),
                            ("pos".into(), PlayerJson::from(0u32)),
                        ])
                    });
                    match m {
                        "greatSeal.compose" => {}
                        "greatSeal.levelUp" => {
                            let lv = entry.get("level").and_then(PlayerJson::as_i64).unwrap_or(1) as u32;
                            entry.insert("level".into(), PlayerJson::from(lv.saturating_add(1)));
                        }
                        "greatSeal.addStar" => {
                            let st = entry.get("star").and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
                            entry.insert("star".into(), PlayerJson::from(st.saturating_add(1)));
                        }
                        "greatSeal.equip" => {
                            entry.insert("pos".into(), PlayerJson::from(pos));
                        }
                        "greatSeal.transfer" => {
                            let mut moved = false;
                            for v in seals.values_mut() {
                                if let Some(obj) = v.as_object_mut() {
                                    let cur_p = obj.get("pos").and_then(PlayerJson::as_i64).unwrap_or(0) as u32;
                                    if cur_p == seal_id {
                                        obj.insert("pos".into(), PlayerJson::from(pos));
                                        moved = true;
                                    } else if cur_p == pos {
                                        obj.insert("pos".into(), PlayerJson::from(seal_id));
                                    }
                                }
                            }
                            if moved {
                                p.va_config.insert("great_seal".into(), PlayerJson::Object(seals));
                                p.recalculate_fight_force();
                                return Ok(());
                            }
                            entry.insert("pos".into(), PlayerJson::from(pos));
                        }
                        "greatSeal.unload" => {
                            let mut unloaded = false;
                            for v in seals.values_mut() {
                                if let Some(obj) = v.as_object_mut() {
                                    if obj.get("pos").and_then(PlayerJson::as_i64).unwrap_or(0) as u32 == seal_id {
                                        obj.insert("pos".into(), PlayerJson::from(0u32));
                                        unloaded = true;
                                    }
                                }
                            }
                            if unloaded {
                                p.va_config.insert("great_seal".into(), PlayerJson::Object(seals));
                                p.recalculate_fight_force();
                                return Ok(());
                            }
                            entry.insert("pos".into(), PlayerJson::from(0u32));
                        }
                        _ => {
                            entry.insert("level".into(), PlayerJson::from(1u32));
                            entry.insert("star".into(), PlayerJson::from(0u32));
                        }
                    }
                    seals.insert(key, PlayerJson::Object(entry));
                    p.va_config.insert("great_seal".into(), PlayerJson::Object(seals));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.armEvolve"
        | "forge.upgradeStar"
        | "forge.upgradeStarAwake"
        | "forge.upgradeStarTreasure" => {
            let target = arg_i64(req, 0).unwrap_or(0);
            if target <= 0 {
                return rpc_err("invalid_item_id");
            }
            let field_key = if m == "forge.armEvolve" { "evolve_level" } else { "star_level" };
            ctx.mutate_sync_ok(|p| Ok(bag_delta_from_upserted(bump_item_va_u32_anywhere(p, target as u64, field_key)?)))
        }

        // ====================================================================
        // Squad, Battle Grid, Partner, Buddy, Arming, Spirit, Animals & MorePower
        // ====================================================================
        "formation.getHeroes" | "formation.getSquad" | "formation.getExtra" => {
            let is_extra = m == "formation.getExtra";
            ctx.read_profile(|p| {
                let (max_slot, map) = if is_extra {
                    (8u8, &p.formation.partner)
                } else {
                    (6u8, &p.formation.position)
                };
                Value::dense_array(
                    (1..=max_slot)
                        .map(|slot| {
                            let hid = map.get(&slot).copied().unwrap_or(0);
                            u64_to_amf3(if hid > 0 && p.heroes.contains_key(&hid) { hid } else { 0 })
                        })
                        .collect(),
                )
            })
        }

        "formation.getOtherPositionInfo" | "formation.getOtherServerPositionInfo" => {
            let a0 = arg_i64(req, 0).unwrap_or(0);
            let a1 = arg_i64(req, 1).unwrap_or(0);
            let enrich = |other: &PlayerProfile| {
                let mut pos_json = other.formation.to_vnsg2_position_info(&other.heroes);
                if let PlayerJson::Object(ref mut map) = pos_json {
                    map.insert("uid".into(), PlayerJson::from(other.uid));
                    map.insert("uname".into(), PlayerJson::from(other.uname.clone()));
                    map.insert("level".into(), PlayerJson::from(other.level));
                    map.insert("vip".into(), PlayerJson::from(other.vip));
                    map.insert("fight_force".into(), PlayerJson::from(other.fc));
                }
                player_json_to_amf3(&pos_json)
            };
            if m == "formation.getOtherServerPositionInfo" {
                if a0 <= 0 && a1 <= 0 {
                    return rpc_err("invalid_target_uid");
                }
                if let Some(other) = (a0 > 0)
                    .then(|| ctx.store.get_player(a0 as u64))
                    .flatten()
                    .or_else(|| (a1 > 0).then(|| ctx.store.get_player(a1 as u64)).flatten())
                {
                    return rpc_ok(enrich(other));
                }
                let fallback_uid = if a1 > 0 { a1 as u64 } else { a0 as u64 };
                let fallback = PlayerJson::Object(BTreeMap::from([
                    ("uid".into(), PlayerJson::from(fallback_uid)),
                    ("uname".into(), PlayerJson::from(format!("Player_{fallback_uid}"))),
                    ("level".into(), PlayerJson::from(1u32)),
                    ("vip".into(), PlayerJson::from(0u32)),
                    ("fight_force".into(), PlayerJson::from(0u64)),
                    ("squad".into(), PlayerJson::empty_object()),
                    ("extra".into(), PlayerJson::empty_object()),
                    ("attrExtra".into(), PlayerJson::empty_object()),
                ]));
                return rpc_ok(player_json_to_amf3(&fallback));
            }
            if a0 <= 0 {
                return rpc_err("invalid_target_uid");
            }
            let Some(other) = ctx.store.get_player(a0 as u64) else {
                return rpc_err("target_player_not_found");
            };
            rpc_ok(enrich(other))
        }

        "formation.setHeroToPosition" => {
            let (hid, slot) = match parse_hid_and_slot(&req.args, 6, false) {
                Ok(pair) => pair,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_user(
                |p| p.set_hero_to_position(slot, hid).map(|_| ()),
                |_, ()| Value::Bool(true),
            )
        }

        "formation.unsetHeroFromPosition" => {
            let slot_i64 = arg_i64(req, 0).unwrap_or(0);
            if !(1..=6).contains(&slot_i64) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync(
                |p| Ok((p.unset_hero_from_position(slot_i64 as u8)?.1, ())),
                |_, ()| Value::Bool(true),
            )
        }

        "formation.transHero" => {
            let (sa, sb) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0));
            if !(1..=6).contains(&sa) || !(1..=6).contains(&sb) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync_user(
                |p| p.trans_hero(sa as u8, sb as u8),
                |_, ()| Value::Bool(true),
            )
        }

        "formation.set" => {
            let Some(first) = req.args.first() else { return rpc_err("missing_grid_formation") };
            let mut grid_map: BTreeMap<u8, u64> = BTreeMap::new();
            match first {
                Value::Array { dense, assoc } => {
                    for (idx, v) in dense.iter().enumerate() {
                        if let Some(hid) = val_as_i64_loose(v).filter(|&h| h > 0) {
                            let Ok(cell) = u8::try_from(idx + 1) else { return rpc_err("invalid_grid_formation") };
                            grid_map.insert(cell, hid as u64);
                        }
                    }
                    for (k, v) in assoc {
                        if let Some(hid) = val_as_i64_loose(v).filter(|&h| h > 0) {
                            grid_map.insert(k.parse().unwrap_or(0), hid as u64);
                        }
                    }
                }
                Value::Object(obj) => {
                    for (k, v) in obj.iter() {
                        if let Some(hid) = val_as_i64_loose(v).filter(|&h| h > 0) {
                            grid_map.insert(k.parse().unwrap_or(0), hid as u64);
                        }
                    }
                }
                _ => return rpc_err("invalid_grid_formation"),
            }
            ctx.mutate_quiet(|p| p.set_grid_formation(grid_map).map(|()| Value::String("ok".into())))
        }

        "formation.openPartner" | "formation.openBuddy" => {
            let is_partner = m == "formation.openPartner";
            let max_s = if is_partner { 12 } else { 8 };
            let slot = arg_i64(req, 0).unwrap_or(0);
            if !(1..=max_s).contains(&slot) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_quiet(|p| {
                if is_partner {
                    p.open_partner(slot as u8, 0, now_ts)?;
                } else {
                    p.open_buddy(slot as u8, 0, now_ts)?;
                }
                Ok(Value::String("ok".into()))
            })
        }

        "formation.setPartner" | "formation.setBuddy" => {
            let is_partner = m == "formation.setPartner";
            let max_s = if is_partner { 12 } else { 8 };
            let (hid, slot) = match parse_hid_and_slot(&req.args, max_s, true) {
                Ok(pair) => pair,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_quiet(|p| {
                if is_partner { p.set_partner(slot, hid)?; } else { p.set_buddy(slot, hid)?; }
                Ok(Value::Bool(true))
            })
        }

        "formation.unsetMultiPartner" => {
            let mut slots = Vec::new();
            if let Some(Value::Array { dense, .. }) = req.args.first() {
                for v in dense {
                    if let Some(s) = val_as_i64_loose(v) {
                        if !(1..=12).contains(&s) {
                            return rpc_err("invalid_formation_slot");
                        }
                        slots.push(s as u8);
                    }
                }
            }
            ctx.mutate_quiet(|p| {
                p.unset_multi_partner((!slots.is_empty()).then_some(slots.as_slice()))?;
                Ok(Value::Bool(true))
            })
        }

        "formation.buddyLvUp" => {
            let slot = arg_i64(req, 0).unwrap_or(1);
            if !(1..=8).contains(&slot) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync_user(
                |p| p.buddy_lv_up(slot as u8, 10_000, now_ts),
                |_, lv| vmap!("ret" => "ok", "level" => lv as i32),
            )
        }

        "formation.rebornBuddy" => {
            let slot = arg_i64(req, 0).unwrap_or(1);
            if !(1..=8).contains(&slot) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync_user(
                |p| Ok(p.reborn_buddy(slot as u8, 20, now_ts)?.1),
                |_, refund| vmap!("ret" => "ok", "copper" => refund),
            )
        }

        "formation.activateMorePower" | "formation.morePowerAutoLvUp" => ctx.mutate_sync_user(
            |p| {
                p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                p.formation.more_power_open_count = p.formation.more_power_open_count.saturating_add(1).min(12);
                p.recalculate_fight_force();
                Ok(p.formation.more_power_open_count)
            },
            |_, lv| vmap!("ret" => "ok", "morePowerOpenCount" => lv as i32),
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
            ctx.mutate_sync(
                |p| Ok((p.add_arming(sq as u8, es, id as u64)?.1, ())),
                |u, ()| vmap!("ret" => "ok", "fight_force" => u.fc),
            )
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
            let (from_s, to_s, es_raw) = (
                arg_i64(req, 0).unwrap_or(0),
                arg_i64(req, 1).unwrap_or(0),
                arg_i64(req, 2).unwrap_or(1),
            );
            if !(1..=6).contains(&from_s) || !(1..=6).contains(&to_s) || !(1..=9).contains(&es_raw) {
                return rpc_err("invalid_equip_args");
            }
            let es = match EquipSlotType::from_u8(es_raw as u8) {
                Ok(e) => e,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            ctx.mutate_sync_user(
                |p| p.transfer_arming(from_s as u8, to_s as u8, es),
                |_, ()| Value::String("ok".into()),
            )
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
            let from_sq = arg_i64(req, 0).unwrap_or(0);
            let to_sq = arg_i64(req, 1).unwrap_or(0);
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
                Ok(if is_top {
                    p.add_top_animal(slot as u8, id as u64)?.1
                } else {
                    p.add_god_animal(slot as u8, id as u64)?.1
                })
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
                Ok(if is_top {
                    p.remove_top_animal(slot as u8)?.1
                } else {
                    p.remove_god_animal(slot as u8)?.1
                })
            })
        }

        // ====================================================================
        // Forge (`[tm]Forge.*`) & Spirit Explore (`[tm]ExploreSoul.*`)
        // ====================================================================
        "forge.reinforceArm" | "forge.reinforce" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "invalid_forge_target") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let is_once = req
                .args
                .get(1)
                .and_then(|v| match v { Value::Bool(b) => Some(*b), _ => v.as_i64().map(|n| n <= 1) })
                .unwrap_or(true);
            ctx.mutate_sync(
                |p| {
                    let out = p.reinforce_arm_vnsg2(item_id, is_once, now_ts)?;
                    let d = out.bag_deltas.clone();
                    Ok((d, out))
                },
                |updated, out| {
                    vmap!(
                        "ret" => "ok",
                        "level" => out.level as i32,
                        "upLevel" => out.up_level as i32,
                        "up_level" => out.up_level as i32,
                        "reinforce_level" => out.level as i32,
                        "cost_copper" => out.cost_copper,
                        "fight_force" => updated.fc,
                    )
                },
            )
        }

        "forge.autoReinforceArm" | "forge.autoReinforceAll" => {
            let squad_pos = arg_i64(req, 0).unwrap_or(1);
            if !(1..=6).contains(&squad_pos) {
                return rpc_err("invalid_formation_slot");
            }
            ctx.mutate_sync_user(
                |p| p.auto_reinforce_arm_vnsg2(squad_pos as u8, now_ts),
                |_, steps| {
                    if steps.is_empty() {
                        Value::empty_array()
                    } else {
                        Value::map(steps.into_iter().map(|(id, st)| (id, player_json_to_amf3(&st.to_wire_json()))))
                    }
                },
            )
        }

        "forge.upgradeArm" | "forge.upgradeArmUpLevel" | "forge.upgrade" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "invalid_forge_target") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let mut mat_map: BTreeMap<u32, u32> = BTreeMap::new();
            let second_opt = arg_val(req, 1);
            let mut insert_mat = |k: &str, v: &Value| -> Result<(), &'static str> {
                let tid = k.parse::<u32>().ok().filter(|&t| t > 0).ok_or("invalid_material_tid")?;
                let cnt = parse_optional_positive_u32(Some(v), "invalid_material_count")
                    .ok()
                    .flatten()
                    .ok_or("invalid_material_count")?;
                mat_map.insert(tid, cnt);
                Ok(())
            };
            if let Some(second) = second_opt {
                match second {
                    Value::Object(obj) => {
                        for (k, v) in obj.iter() {
                            if let Err(c) = insert_mat(k, v) { return rpc_err(c); }
                        }
                        if mat_map.is_empty() { return rpc_err("empty_material_map"); }
                    }
                    Value::Array { dense, assoc } => {
                        if !assoc.is_empty() {
                            for (k, v) in assoc {
                                if let Err(c) = insert_mat(k, v) { return rpc_err(c); }
                            }
                        } else if !dense.is_empty() || assoc.is_empty() {
                            return rpc_err("invalid_upgrade_levels");
                        }
                    }
                    _ => {}
                }
            }
            if !mat_map.is_empty() {
                return ctx.mutate_sync(
                    |p| {
                        let out = p.upgrade_arm_vnsg2(item_id, &mat_map, now_ts)?;
                        let d = out.bag_deltas.clone();
                        Ok((d, out))
                    },
                    |updated, out| {
                        let consume = Value::map(mat_map.iter().map(|(t, c)| (t.to_string(), Value::Int(*c as i32))));
                        vmap!(
                            "ret" => "ok",
                            "level" => out.level as i32,
                            "exp" => out.exp as i32,
                            "consume" => consume,
                            "fight_force" => updated.fc,
                        )
                    },
                );
            }
            let levels = match parse_optional_positive_u32(second_opt, "invalid_upgrade_levels") {
                Ok(Some(n)) => n.min(20),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            let cost_copper = u64::from(levels) * 1_500;
            ctx.mutate_sync(
                |p| {
                    let in_arming = p.formation.arming.values().any(|sm| sm.values().any(|it| it.item_id == item_id));
                    let in_bag = p.inventory.get_by_item_id(item_id).is_some();
                    if !in_arming && !in_bag {
                        return Err(PlayerError::ItemNotFound(item_id.to_string()));
                    }
                    p.consume_currency(CurrencyType::Copper, cost_copper, now_ts)?;
                    let max_lv = (p.level * 2).max(20);
                    let mut new_lv = 1u32;
                    let mut upserted = Vec::new();
                    let mut found = false;
                    for sm in p.formation.arming.values_mut() {
                        for it in sm.values_mut() {
                            if it.item_id == item_id {
                                let cur = it.va_item_text.get("reinforce_level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32;
                                new_lv = cur.saturating_add(levels).min(max_lv);
                                it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(new_lv));
                                found = true;
                            }
                        }
                    }
                    if !found {
                        if let Some((bt, it_ref)) = p.inventory.get_by_item_id(item_id) {
                            let gid = it_ref.gid;
                            if let Some(it) = p.inventory.bags.get_mut(&bt).and_then(|s| s.get_mut(&gid)) {
                                let cur = it.va_item_text.get("reinforce_level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32;
                                new_lv = cur.saturating_add(levels).min(max_lv);
                                it.va_item_text.insert("reinforce_level".into(), PlayerJson::from(new_lv));
                                upserted.push(it.clone());
                            }
                        }
                    }
                    p.recalculate_fight_force();
                    Ok((bag_delta_from_upserted(upserted), new_lv))
                },
                |updated, lv| {
                    vmap!(
                        "ret" => "ok",
                        "level" => lv as i32,
                        "reinforce_level" => lv as i32,
                        "cost_copper" => cost_copper,
                        "fight_force" => updated.fc,
                    )
                },
            )
        }

        "forge.armWashCancel" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_bag_only(
                |p| Ok((p.arm_wash_cancel(item_id)?, ())),
                |_, ()| Value::String("ok".into()),
            )
        }

        "forge.armWashTransfer" => {
            let (raw_src, raw_dst) = (arg_i64(req, 0).unwrap_or(0), arg_i64(req, 1).unwrap_or(0));
            if raw_src <= 0 || raw_dst <= 0 {
                return rpc_err("item_not_found");
            }
            let Some((src_id, dst_id)) = ctx.store.get_player(uid).and_then(|p| {
                Some((resolve_any_item_id(p, raw_src as u64)?, resolve_any_item_id(p, raw_dst as u64)?))
            }) else {
                return rpc_err("item_not_found");
            };
            ctx.mutate_sync_ok(|p| p.arm_wash_transfer(src_id, dst_id))
        }

        "forge.armWashRefresh" | "forge.armWashApply" | "forge.armOneKeyWash" | "forge.wash" => {
            let Ok(Some(raw_target)) = parse_optional_positive_u64(arg_val(req, 0), "item_not_found") else {
                return rpc_err("item_not_found");
            };
            let Some(item_id) = ctx.store.get_player(uid).and_then(|p| resolve_any_item_id(p, raw_target)) else {
                return rpc_err("item_not_found");
            };
            let apply = m == "forge.armWashApply";
            let (lock_mask, use_gold) = match m {
                "forge.armOneKeyWash" => (0u32, arg_i64(req, 2).is_none_or(|v| v > 0)),
                "forge.armWashRefresh" => {
                    let mask = match arg_val(req, 1) {
                        Some(Value::Bool(_) | Value::Array { .. } | Value::Object(_)) => 0,
                        Some(v) if val_as_i64_loose(v).is_some_and(|n| n < 0) => 0,
                        other => match parse_optional_nonneg_u32(other, "invalid_lock_mask") {
                            Ok(opt) => opt.unwrap_or(0),
                            Err(code) => return rpc_err(code),
                        },
                    };
                    if req.args.len() == 2 && arg_val(req, 2).is_none() {
                        (0u32, mask > 0)
                    } else {
                        (mask, arg_i64(req, 2).unwrap_or(0) > 0)
                    }
                }
                _ => {
                    let mask = match parse_optional_nonneg_u32(arg_val(req, 1), "invalid_lock_mask") {
                        Ok(opt) => opt.unwrap_or(0),
                        Err(code) => return rpc_err(code),
                    };
                    (mask, arg_i64(req, 2).unwrap_or(0) != 0)
                }
            };
            ctx.mutate_sync(
                |p| {
                    let (wj, d) = p.arm_wash(item_id, apply, lock_mask, use_gold, now_ts)?;
                    Ok((d, wj))
                },
                |_, wj| player_json_to_amf3(&wj),
            )
        }

        "forge.upgradeRune" | "forge.breakPet" | "forge.upgradeStarGodAnimal" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync_ok(|p| {
                Ok(match m {
                    "forge.upgradeRune" => p.upgrade_rune_vnsg2(item_id, now_ts)?.1,
                    "forge.breakPet" => p.break_pet_vnsg2(item_id, now_ts)?.1,
                    _ => p.upgrade_star_god_animal_vnsg2(item_id, now_ts)?.1,
                })
            })
        }

        "forge.reinforcePet" | "forge.reinforceGodAnimal" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let num = match parse_optional_positive_u32(arg_val(req, 1), "invalid_reinforce_count") {
                Ok(Some(n)) => n.min(50),
                Ok(None) => 1,
                Err(code) => return rpc_err(code),
            };
            let is_pet = m == "forge.reinforcePet";
            ctx.mutate_sync(
                |p| {
                    let (lv, exp, d) = if is_pet {
                        p.reinforce_pet_vnsg2(item_id, num, now_ts)?
                    } else {
                        p.reinforce_god_animal_vnsg2(item_id, num, now_ts)?
                    };
                    Ok((d, (lv, exp)))
                },
                |_, (lv, exp)| vmap!("newlv" => lv as i32, "exp" => exp),
            )
        }

        "forge.upgradePet" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            ctx.mutate_sync(
                |p| {
                    let (lv, d) = p.upgrade_pet_vnsg2(item_id, now_ts)?;
                    Ok((d, lv))
                },
                |_, lv| Value::Int(lv as i32),
            )
        }

        "forge.upgradeGodAnimal" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let num = match arg_val(req, 1) {
                Some(v @ (Value::Array { .. } | Value::Object(_))) => {
                    let entries = value_as_list(v);
                    let mut total: u64 = 0;
                    for entry in &entries {
                        let parts = value_as_list(entry);
                        let cnt = if parts.len() >= 2 {
                            val_as_i64_loose(parts[1]).unwrap_or(1).max(1) as u64
                        } else {
                            val_as_i64_loose(entry).filter(|&x| x > 0).map_or(1, |n| n as u64)
                        };
                        total = total.saturating_add(cnt);
                    }
                    total.max(entries.len().max(1) as u64).min(50) as u32
                }
                other => match parse_optional_positive_u32(other, "invalid_upgrade_count") {
                    Ok(Some(n)) => n.min(50),
                    Ok(None) => 1,
                    Err(code) => return rpc_err(code),
                },
            };
            ctx.mutate_sync(
                |p| {
                    let (lv, exp, d) = p.upgrade_god_animal_vnsg2(item_id, num, now_ts)?;
                    Ok((d, (lv, exp)))
                },
                |_, (lv, exp)| vmap!("newlv" => lv as i32, "exp" => exp),
            )
        }

        "forge.armRefineryLock" | "forge.armRefineryUnLock" => {
            let raw_target = arg_i64(req, 0).unwrap_or(0);
            if raw_target <= 0 {
                return rpc_err("item_not_found");
            }
            let lock = m == "forge.armRefineryLock";
            let mut bag_upserted = Vec::new();
            if let Err(e) = ctx.store.mutate_player(uid, now_ts, |p| {
                let item_id = resolve_any_item_id(p, raw_target as u64)
                    .ok_or_else(|| PlayerError::ItemNotFound("lock target missing".into()))?;
                if let Some((bt, it_ref)) = p.inventory.get_by_item_id(item_id) {
                    let gid = it_ref.gid;
                    if let Some(it) = p.inventory.bags.get_mut(&bt).and_then(|s| s.get_mut(&gid)) {
                        it.va_item_text.insert("refineryLock".into(), PlayerJson::from(lock));
                        bag_upserted.push(it.clone());
                    }
                }
                Ok(())
            }) {
                return rpc_err(map_player_err(e));
            }
            let delta = bag_delta_from_upserted(bag_upserted);
            let pushes = build_bag_delta_env(&delta, is_tm, now_i64).into_iter().collect();
            Some(Ok(PlayerRpcSuccess {
                ret: Value::String("ok".into()),
                caller_pushes: pushes,
                peer_pushes: Vec::new(),
                refresh_roles_pid: None,
            }))
        }

        "forge.reinforceTreasure" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let mat_ids = resolve_req_mat_ids(ctx.store, uid, req);
            ctx.mutate_sync(
                |p| {
                    let out = p.reinforce_treasure_vnsg2(item_id, &mat_ids, now_ts)?;
                    let d = out.bag_deltas.clone();
                    Ok((d, out))
                },
                |updated, out| {
                    vmap!(
                        "ret" => "ok",
                        "level" => out.level as i32,
                        "upLevel" => out.up_level as i32,
                        "up_level" => out.up_level as i32,
                        "exp" => out.exp as i32,
                        "fight_force" => updated.fc,
                    )
                },
            )
        }

        "forge.upgradeTreasure"
        | "forge.oneKeyUpgradeTreasure"
        | "forge.evolveTreasure"
        | "forge.upgradeAwake"
        | "forge.oneKeyUpgradeAwake"
        | "awake.upgrade" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let is_treasure = m.ends_with("Treasure");
            let one_key = m.contains("oneKey");
            if is_treasure {
                ctx.mutate_sync(
                    |p| {
                        let out = p.upgrade_treasure_vnsg2(item_id, one_key, now_ts)?;
                        Ok((out.bag_deltas, out.progress_level))
                    },
                    |updated, plv| {
                        vmap!("ret" => "ok", "progress_level" => plv as i32, "level" => plv as i32, "fight_force" => updated.fc)
                    },
                )
            } else {
                ctx.mutate_sync(
                    |p| {
                        let out = p.upgrade_awake_vnsg2(item_id, one_key, now_ts)?;
                        Ok((out.bag_deltas, (out.reinforce_level, out.progress_level)))
                    },
                    |updated, (rlv, plv)| {
                        vmap!("ret" => "ok", "reinforce_level" => rlv as i32, "progress_level" => plv as i32, "fight_force" => updated.fc)
                    },
                )
            }
        }

        "forge.godArmUpgrade"
        | "forge.godArmEvolve"
        | "forge.godArmWash"
        | "forge.godArmOneKeyWash"
        | "forge.godArmReplaceWash"
        | "forge.godArmSaveWash"
        | "forge.godArmCancelWash"
        | "forge.godArmRealWash"
        | "forge.godArmOneKeyRealWash"
        | "forge.godArmRealWashSave"
        | "forge.godArmRealWashCancel"
        | "forge.godArmRealWashSwap"
        | "forge.godArmLock"
        | "forge.godArmUnLock"
        | "forge.attachGemToGodArm"
        | "godarm.upgrade"
        | "godarm.evolve"
        | "godarm.wash"
        | "godarm.replaceWash" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let action = match m {
                "forge.godArmEvolve" | "godarm.evolve" => GodArmAction::Evolve,
                "forge.godArmWash" | "forge.godArmOneKeyWash" | "godarm.wash" => GodArmAction::Wash,
                "forge.godArmReplaceWash" | "forge.godArmSaveWash" | "godarm.replaceWash" => GodArmAction::ReplaceWash,
                "forge.godArmCancelWash" => return rpc_ok_str(),
                _ => GodArmAction::Upgrade,
            };
            let is_ten = if m == "forge.godArmOneKeyWash" {
                true
            } else {
                match arg_val(req, 1) {
                    Some(Value::Bool(b)) => *b,
                    other => match parse_optional_positive_u32(other, "invalid_wash_count") {
                        Ok(Some(n)) => n >= 10,
                        Ok(None) => false,
                        Err(code) => return rpc_err(code),
                    },
                }
            };
            ctx.mutate_sync(
                |p| {
                    let (j, d) = p.godarm_wash_upgrade(item_id, action, is_ten, now_ts)?;
                    Ok((d, j))
                },
                |_, j| player_json_to_amf3(&j),
            )
        }

        "forge.reinforceSpirit"
        | "forge.reinforceSpiritOneKey"
        | "forge.upgradeSpirit"
        | "spirit.reinforce"
        | "spirit.upgrade" => {
            let item_id = match resolve_req_item_id(ctx.store, uid, req, "item_not_found") {
                Ok(id) => id,
                Err(code) => return rpc_err(code),
            };
            let mat_ids = resolve_req_mat_ids(ctx.store, uid, req);
            let default_exp = if m == "forge.reinforceSpiritOneKey" { 300 } else { 100 };
            let spirit_coin_exp = if mat_ids.is_empty() {
                let second_opt = arg_val(req, 1);
                if matches!(second_opt, Some(Value::Array { .. } | Value::Object(_))) {
                    default_exp
                } else {
                    match parse_optional_positive_u32(second_opt, "invalid_spirit_exp") {
                        Ok(Some(n)) if m == "forge.reinforceSpiritOneKey" && n <= 60 => u64::from(n) * 300,
                        Ok(Some(n)) => u64::from(n),
                        Ok(None) => default_exp,
                        Err(code) => return rpc_err(code),
                    }
                }
            } else {
                0
            };
            let prev_lv = ctx
                .store
                .get_player(uid)
                .and_then(|p| p.peek_item_anywhere(item_id).ok())
                .and_then(|(it, _)| it.va_item_text.get("reinforce_level").and_then(PlayerJson::as_u64))
                .unwrap_or(0) as u32;
            ctx.mutate_sync(
                |p| {
                    let out = p.reinforce_spirit_vnsg2(item_id, &mat_ids, spirit_coin_exp, now_ts)?;
                    let d = out.bag_deltas.clone();
                    Ok((d, out))
                },
                |_, out| {
                    vmap!(
                        "ret" => "ok",
                        "level" => out.level as i32,
                        "upLevel" => out.level.saturating_sub(prev_lv) as i32,
                        "exp" => out.exp as i32,
                        "total_exp" => out.total_exp as i32,
                    )
                },
            )
        }

        "exploreSoul.getInfo" => ctx.read_profile(|p| {
            let get_i32 = |k: &str, def: u64| p.raffle_state.get(k).and_then(PlayerJson::as_u64).unwrap_or(def) as i32;
            let cur_tid = get_i32("spirit_npc", 1).clamp(1, 5);
            let call_count = get_i32("spirit_call_count", 0);
            vmap!(
                "passTids" => Value::dense_array((1..=5).map(Value::Int).collect()),
                "points" => get_i32("spirit_points", 0),
                "failTid" => 0,
                "curTid" => cur_tid,
                "curAttackTid" => 0,
                "attackBeginTime" => 0,
                "count" => get_i32("spirit_count", 1),
                "callCount" => call_count,
                "use_free_count" => get_i32("spirit_use_free", 0),
                "npc" => cur_tid,
                "gold_times" => call_count,
            )
        }),

        "exploreSoul.call" => {
            let call_id = arg_val(req, 0).and_then(Value::as_i64).unwrap_or(4).clamp(1, 5) as u32;
            ctx.mutate_sync_user(
                |p| {
                    p.consume_currency(CurrencyType::Gold, 200, now_ts)?;
                    p.raffle_state.insert("spirit_npc".into(), PlayerJson::from(call_id));
                    let cc = p.raffle_state.get("spirit_call_count").and_then(PlayerJson::as_u64).unwrap_or(0).saturating_add(1);
                    p.raffle_state.insert("spirit_call_count".into(), PlayerJson::from(cc));
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "exploreSoul.attack" => {
            let gp = ctx.gameplay.players.get(&uid).cloned().unwrap_or_else(|| {
                let p = ctx.store.get_player(uid).expect("exists");
                gserver_gameplay::player::PlayerState::new(uid, &p.uname, p.level)
            });
            let team1 = gserver_gameplay::battle_copy::extract_player_combat_units(&gp);
            let team2 = gserver_gameplay::battle_copy::build_stage_team2(300_000, 9_300_000, gp.level);
            let u1 = gserver_gameplay::battle_copy::build_user_battle_dto(uid, &gp.uname, gp.level, gp.vip, gp.fight_force(), gp.utid);
            let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(0, "PreySpirit", gp.level, 0, 100_000, 109);
            let dto = gserver_gameplay::battle_copy::build_attack_server_dto(300_000, true, &team1, &team2, u1, u2, &[]);
            rpc_ok(dto_to_amf3(&dto, false))
        }

        "exploreSoul.pass" => {
            let is_win = !matches!(arg_val(req, 0), Some(Value::Bool(false)));
            ctx.read_profile(|p| {
                let cur_tid = p.raffle_state.get("spirit_npc").and_then(PlayerJson::as_u64).unwrap_or(1).clamp(1, 5) as i32;
                vmap!("result" => is_win, "nextTid" => cur_tid)
            })
        }

        "exploreSoul.exploreNums" => {
            let req_num = match parse_optional_positive_u32(arg_val(req, 0), "invalid_explore_count") {
                Ok(Some(n)) => n.min(20),
                Ok(None) => 20,
                Err(code) => return rpc_err(code),
            };
            let is_guanyu = matches!(arg_val(req, 1), Some(Value::Bool(true)));
            ctx.mutate_sync(
                |p| {
                    let max_grids = p.inventory.grid_max_num.get(&BagType::Spirit).copied().unwrap_or_else(|| BagType::Spirit.default_max_grids());
                    let used = p.inventory.bags.get(&BagType::Spirit).map_or(0, |b| b.len() as u32);
                    let actual = req_num.min(max_grids.saturating_sub(used)).max(1);
                    let mut st = (p.raffle_state.get("spirit_npc").and_then(PlayerJson::as_u64).unwrap_or(1) as u32).clamp(1, 5);
                    let mut explore_list = Vec::with_capacity(actual as usize);
                    for _ in 0..actual {
                        if is_guanyu && st < 4 { st = 4; }
                        explore_list.push(Value::Int(st as i32));
                        st = if st >= 5 { 1 } else { st + 1 };
                    }
                    let out = p.explore_soul(actual, false, false, now_ts)?;
                    let cnt = p.raffle_state.get("spirit_count").and_then(PlayerJson::as_u64).unwrap_or(0).saturating_add(u64::from(actual));
                    p.raffle_state.insert("spirit_count".into(), PlayerJson::from(cnt));
                    let use_free = p.raffle_state.get("spirit_use_free").and_then(PlayerJson::as_u64).unwrap_or(0);
                    let d = out.bag_deltas.clone();
                    Ok((d, (out, use_free, explore_list)))
                },
                |_, (out, use_free, explore_list)| {
                    let drop_arr: Vec<Value> = out
                        .created_spirits
                        .iter()
                        .map(|i| vmap!("item" => Value::map([(i.item_template_id.to_string(), Value::Int(1))])))
                        .collect();
                    vmap!(
                        "cost" => Value::dense_array(vec![Value::dense_array(vec![Value::Int(1), u64_to_amf3(out.copper_spent)])]),
                        "useFreeCount" => use_free as i32,
                        "nextTid" => out.npc_stage as i32,
                        "drop" => Value::dense_array(drop_arr),
                        "autoCallNum" => 0,
                        "exploreList" => Value::dense_array(explore_list),
                    )
                },
            )
        }

        "exploreSoul.explore"
        | "exploreSoul.quickExplore"
        | "exploreSoul.huntSoul"
        | "exploreSoul.callHighNpc" => {
            let quick = m == "exploreSoul.quickExplore";
            let use_gold = m == "exploreSoul.callHighNpc";
            let times = if quick {
                5
            } else {
                match parse_optional_positive_u32(arg_val(req, 0), "invalid_explore_count") {
                    Ok(Some(n)) => n.min(10),
                    Ok(None) => 1,
                    Err(code) => return rpc_err(code),
                }
            };
            ctx.mutate_sync(
                |p| {
                    let out = p.explore_soul(times, quick, use_gold, now_ts)?;
                    let cnt = p.raffle_state.get("spirit_count").and_then(PlayerJson::as_u64).unwrap_or(0).saturating_add(u64::from(times));
                    p.raffle_state.insert("spirit_count".into(), PlayerJson::from(cnt));
                    let use_free = p.raffle_state.get("spirit_use_free").and_then(PlayerJson::as_u64).unwrap_or(0).saturating_add(1).min(5);
                    p.raffle_state.insert("spirit_use_free".into(), PlayerJson::from(use_free));
                    let d = out.bag_deltas.clone();
                    Ok((d, (out, use_free)))
                },
                |_, (out, use_free)| {
                    let items_arr: Vec<Value> = out.created_spirits.iter().map(|i| Value::Int(i.item_template_id as i32)).collect();
                    let mut drop_map: BTreeMap<String, i32> = BTreeMap::new();
                    for sp in &out.created_spirits {
                        *drop_map.entry(sp.item_template_id.to_string()).or_insert(0) += 1;
                    }
                    let drop_dto = vmap!("item" => Value::map(drop_map.into_iter().map(|(k, v)| (k, Value::Int(v)))));
                    vmap!(
                        "ret" => "ok",
                        "nextTid" => out.npc_stage as i32,
                        "useFreeCount" => use_free as i32,
                        "drop" => drop_dto,
                        "npc" => out.npc_stage as i32,
                        "spirit_coin" => out.spirit_coin_gained,
                        "items" => Value::dense_array(items_arr),
                    )
                },
            )
        }

        // ====================================================================
        // Mineral Pit / Chiếm Khoáng (`mine.*` & Cross-Server `worldMine.*`)
        // ====================================================================
        "mine.getSelfInfo" | "worldMine.getMyInfo" => {
            let (state_key, is_cs) = mine_state_key(m);
            ctx.read_profile(|p| {
                let st = p.va_config.get(state_key);
                let bonus = mine_tech_bonus(st);
                let self_arr: Vec<Value> = st
                    .and_then(|v| v.get("captures"))
                    .and_then(PlayerJson::as_object)
                    .map(|caps| {
                        caps.values()
                            .map(|cap| {
                                build_mine_capture_dto(
                                    p,
                                    uid,
                                    is_cs,
                                    bonus,
                                    cap.get("page").and_then(PlayerJson::as_i64).unwrap_or(1001) as i32,
                                    cap.get("position").and_then(PlayerJson::as_i64).unwrap_or(1) as i32,
                                    cap.get("begin_time").and_then(PlayerJson::as_i64).unwrap_or(now_i64).max(0) as u64,
                                    cap.get("extend_num").and_then(PlayerJson::as_i64).unwrap_or(0) as i32,
                                )
                            })
                            .collect()
                    })
                    .unwrap_or_default();
                if is_cs {
                    vmap!("teamId" => 1, "room_id" => 1, "selfInfo" => Value::dense_array(self_arr))
                } else {
                    vmap!("selfInfo" => Value::dense_array(self_arr))
                }
            })
        }

        "mine.getMyPageInfo" | "mine.getPageInfo" | "worldMine.getMyPageInfo" | "worldMine.getPageInfo" => {
            let (state_key, is_cs) = mine_state_key(m);
            let is_my = m.ends_with(".getMyPageInfo");
            ctx.read_profile(|p| {
                let st = p.va_config.get(state_key);
                let bonus = mine_tech_bonus(st);
                let mut page_ids = Vec::new();
                if is_my {
                    let req_field = arg_i64(req, 0).unwrap_or(1);
                    let default_page = req
                        .args
                        .get(1)
                        .and_then(val_as_i64_loose)
                        .filter(|&id| id > 0)
                        .unwrap_or(if req_field == 2 { 2001 } else { 1001 });
                    let first_cap = st
                        .and_then(|v| v.get("captures"))
                        .and_then(PlayerJson::as_object)
                        .and_then(|m| {
                            m.values()
                                .filter_map(|c| c.get("page").and_then(PlayerJson::as_i64))
                                .find(|&id| id > 0 && ((req_field == 2 && id >= 2000) || (req_field != 2 && id < 2000)))
                        });
                    page_ids.push(first_cap.unwrap_or(default_page));
                } else {
                    if let Some(first) = req.args.first() {
                        match first {
                            Value::Array { dense, assoc } => {
                                for v in dense.iter().chain(assoc.iter().map(|(_, v)| v)) {
                                    if let Some(id) = val_as_i64_loose(v).filter(|&id| id > 0) {
                                        page_ids.push(id);
                                    }
                                }
                            }
                            v => {
                                if let Some(id) = val_as_i64_loose(v).filter(|&id| id > 0) {
                                    page_ids.push(id);
                                }
                            }
                        }
                    }
                    if page_ids.is_empty() {
                        page_ids.push(1001);
                    }
                }
                let caps = st.and_then(|v| v.get("captures")).and_then(PlayerJson::as_object);
                let out_pages = page_ids
                    .into_iter()
                    .map(|pid| {
                        let pos_dense: Vec<Value> = caps
                            .map(|c| {
                                c.values()
                                    .filter(|cap| cap.get("page").and_then(PlayerJson::as_i64).unwrap_or(0) == pid)
                                    .map(|cap| {
                                        build_mine_capture_dto(
                                            p,
                                            uid,
                                            is_cs,
                                            bonus,
                                            pid as i32,
                                            cap.get("position").and_then(PlayerJson::as_i64).unwrap_or(1) as i32,
                                            cap.get("begin_time").and_then(PlayerJson::as_i64).unwrap_or(now_i64).max(0) as u64,
                                            cap.get("extend_num").and_then(PlayerJson::as_i64).unwrap_or(0) as i32,
                                        )
                                    })
                                    .collect()
                            })
                            .unwrap_or_default();
                        (pid.to_string(), Value::dense_array(pos_dense))
                    })
                    .collect();
                Value::Array { dense: Vec::new(), assoc: out_pages }
            })
        }

        "mine.getTechInfo" | "worldMine.getTechInfo" => {
            let (state_key, _) = mine_state_key(m);
            ctx.read_profile(|p| {
                let st = p.va_config.get(state_key);
                let cap_time = st.and_then(|v| v.get("capture_time")).and_then(PlayerJson::as_u64).unwrap_or(0);
                let opened: Vec<Value> = st
                    .and_then(|v| v.get("opened_tech"))
                    .and_then(PlayerJson::as_array)
                    .map(|arr| arr.iter().filter_map(PlayerJson::as_i64).map(|id| Value::Int(id as i32)).collect())
                    .unwrap_or_default();
                vmap!("capture_time" => cap_time, "opened_tech" => Value::dense_array(opened))
            })
        }

        "mine.openTech" | "worldMine.openTech" => {
            let (state_key, _) = mine_state_key(m);
            let tech_id = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p.va_config.get(state_key).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                    let mut opened: Vec<u32> = st
                        .get("opened_tech")
                        .and_then(PlayerJson::as_array)
                        .map(|arr| arr.iter().filter_map(PlayerJson::as_u64).map(|v| v as u32).collect())
                        .unwrap_or_default();
                    if !opened.contains(&tech_id) {
                        p.consume_currency(CurrencyType::Copper, 10_000, now_ts)?;
                        opened.push(tech_id);
                    }
                    st.insert("opened_tech".into(), PlayerJson::Array(opened.into_iter().map(PlayerJson::from).collect()));
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "mine.quickSearch" | "worldMine.quickSearch" => {
            let (state_key, is_cs) = mine_state_key(m);
            let page_id: i64 = if arg_i64(req, 0).unwrap_or(1) == 2 { 2001 } else { 1001 };
            ctx.read_profile(|p| {
                let st = p.va_config.get(state_key);
                let bonus = mine_tech_bonus(st);
                let pos_dense: Vec<Value> = st
                    .and_then(|v| v.get("captures"))
                    .and_then(PlayerJson::as_object)
                    .map(|caps| {
                        caps.values()
                            .filter(|c| c.get("page").and_then(PlayerJson::as_i64).unwrap_or(0) == page_id)
                            .map(|cap| {
                                build_mine_capture_dto(
                                    p,
                                    uid,
                                    is_cs,
                                    bonus,
                                    page_id as i32,
                                    cap.get("position").and_then(PlayerJson::as_i64).unwrap_or(1) as i32,
                                    cap.get("begin_time").and_then(PlayerJson::as_i64).unwrap_or(now_i64).max(0) as u64,
                                    cap.get("extend_num").and_then(PlayerJson::as_i64).unwrap_or(0) as i32,
                                )
                            })
                            .collect()
                    })
                    .unwrap_or_default();
                vmap!("ret" => "ok", "pageInfo" => Value::map([(page_id.to_string(), Value::dense_array(pos_dense))]))
            })
        }

        "mine.attack" | "worldMine.attack" => {
            let (state_key, is_cs) = mine_state_key(m);
            let page = arg_i64(req, 0).unwrap_or(1001).max(1) as u32;
            let position = arg_i64(req, 1).unwrap_or(1).clamp(1, 9) as u32;
            let max_caps = if is_cs { 1usize } else { 2usize };
            let gp = ctx.gameplay.players.get(&uid).cloned().unwrap_or_else(|| {
                let p = ctx.store.get_player(uid).expect("exists");
                gserver_gameplay::player::PlayerState::new(uid, &p.uname, p.level)
            });
            let team1 = gserver_gameplay::battle_copy::extract_player_combat_units(&gp);
            let guard_lv = gp.level.saturating_sub(2).max(1);
            let team2 = gserver_gameplay::battle_copy::build_stage_team2(100_101, 9_400_000 + u64::from(position), guard_lv);
            let u1 = gserver_gameplay::battle_copy::build_user_battle_dto(uid, &gp.uname, gp.level, gp.vip, gp.fight_force(), gp.utid);
            let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(0, "Thủ Vệ Mỏ", guard_lv, 0, gp.fight_force() / 2, 109);
            let sim = gserver_gameplay::battle_copy::simulate_battle(100_101, true, &team1, &team2, u1, u2, &[]);
            let key = format!("{page}_{position}");
            let (captured, limit_reached) = match ctx.store.mutate_player(uid, now_ts, |p| {
                let mut st = p.va_config.get(state_key).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                let (is_new, len) = st.get("captures").and_then(PlayerJson::as_object).map_or((true, 0), |m| (!m.contains_key(&key), m.len()));
                if is_new && len >= max_caps {
                    return Ok((false, true));
                }
                p.consume_currency(CurrencyType::Execution, 5, now_ts)?;
                if sim.is_win {
                    let caps = st.entry("captures".into()).or_insert_with(PlayerJson::empty_object).as_object_mut().expect("object");
                    caps.insert(
                        key,
                        PlayerJson::Object(BTreeMap::from([
                            ("page".into(), PlayerJson::from(page)),
                            ("position".into(), PlayerJson::from(position)),
                            ("begin_time".into(), PlayerJson::from(now_ts)),
                            ("extend_num".into(), PlayerJson::from(0u32)),
                        ])),
                    );
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    return Ok((true, false));
                }
                Ok((false, false))
            }) {
                Ok(pair) => pair,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            if limit_reached {
                return rpc_ok_ret("capture_limit");
            }
            let extra = if captured {
                let updated = ctx.store.get_player(uid).expect("exists");
                let bonus = mine_tech_bonus(updated.va_config.get(state_key));
                let dto = build_mine_capture_dto(updated, uid, is_cs, bonus, page as i32, position as i32, now_ts, 0);
                vec![mine_refresh_push(is_cs, is_tm, dto, now_i64)]
            } else {
                Vec::new()
            };
            let battle_bytes = gserver_gameplay::battle_copy::encode_zlib_amf3(&sim.fight_report_dto);
            ctx.finish_sync(None, &[], true, extra, Vec::new(), false, |_| {
                vmap!("ret" => "ok", "fight_force" => gp.fight_force() / 2, "battleRecord" => Value::ByteArray(battle_bytes))
            })
        }

        "mine.endCapture" | "worldMine.endCapture" => {
            let (state_key, is_cs) = mine_state_key(m);
            let page = arg_i64(req, 0).unwrap_or(1001).max(1) as u32;
            let position = arg_i64(req, 1).unwrap_or(1).clamp(1, 9) as u32;
            let key = format!("{page}_{position}");
            let was_owned = match ctx.store.mutate_player(uid, now_ts, |p| {
                let mut st = p.va_config.get(state_key).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                if let Some(old) = st.get_mut("captures").and_then(PlayerJson::as_object_mut).and_then(|c| c.remove(&key)) {
                    let bt = old.get("begin_time").and_then(PlayerJson::as_u64).unwrap_or(now_ts);
                    let ext = old.get("extend_num").and_then(PlayerJson::as_u64).unwrap_or(0);
                    let elapsed = now_ts.saturating_sub(bt).max(60).min(14_400u64.saturating_mul(ext.saturating_add(1)));
                    let prev_ct = st.get("capture_time").and_then(PlayerJson::as_u64).unwrap_or(0);
                    st.insert("capture_time".into(), PlayerJson::from(prev_ct.saturating_add(elapsed)));
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                    p.grant_currency(CurrencyType::Copper, 50_000 + elapsed.saturating_mul(100), now_ts);
                    return Ok(true);
                }
                Ok(false)
            }) {
                Ok(b) => b,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            if !was_owned {
                return rpc_ok_ret("not_owner");
            }
            let extra = vec![mine_refresh_push(is_cs, is_tm, build_mine_clear_dto(is_cs, page as i32, position as i32), now_i64)];
            ctx.finish_sync(None, &[], true, extra, Vec::new(), false, |_| vmap!("ret" => "ok"))
        }

        "mine.extend" | "worldMine.extend" => {
            let (state_key, is_cs) = mine_state_key(m);
            let page = arg_i64(req, 0).unwrap_or(1001).max(1) as u32;
            let position = arg_i64(req, 1).unwrap_or(1).clamp(1, 9) as u32;
            let key = format!("{page}_{position}");
            let (status, bt_out, new_ext) = match ctx.store.mutate_player(uid, now_ts, |p| {
                let mut st = p.va_config.get(state_key).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                let mut out = ("not_owner", now_ts, 0u32);
                if let Some(entry) = st.get_mut("captures").and_then(PlayerJson::as_object_mut).and_then(|c| c.get_mut(&key)).and_then(PlayerJson::as_object_mut) {
                    let cur = entry.get("extend_num").and_then(PlayerJson::as_u64).unwrap_or(0) as u32;
                    if cur >= 3 {
                        return Ok(("extend_limit", now_ts, cur));
                    }
                    p.consume_currency(CurrencyType::Gold, 20, now_ts)?;
                    let next_ext = cur.saturating_add(1);
                    let bt = entry.get("begin_time").and_then(PlayerJson::as_u64).unwrap_or(now_ts);
                    entry.insert("extend_num".into(), PlayerJson::from(next_ext));
                    out = ("ok", bt, next_ext);
                }
                if out.0 == "ok" {
                    p.va_config.insert(state_key.into(), PlayerJson::Object(st));
                }
                Ok(out)
            }) {
                Ok(res) => res,
                Err(e) => return rpc_err(map_player_err(e)),
            };
            if status != "ok" {
                return rpc_ok_ret(status);
            }
            let updated = ctx.store.get_player(uid).expect("exists");
            let bonus = mine_tech_bonus(updated.va_config.get(state_key));
            let dto = build_mine_capture_dto(updated, uid, is_cs, bonus, page as i32, position as i32, bt_out, new_ext as i32);
            let extra = vec![mine_refresh_push(is_cs, is_tm, dto, now_i64)];
            ctx.finish_sync(None, &[], true, extra, Vec::new(), false, |_| vmap!("ret" => "ok"))
        }

        "mine.getGuildMine" | "worldMine.getGuildMine" => {
            let (state_key, _) = mine_state_key(m);
            let req_field = arg_i64(req, 0).unwrap_or(1);
            ctx.read_profile(|p| {
                let mut counts: BTreeMap<i64, i32> = BTreeMap::new();
                if p.guild_id > 0 {
                    if let Some(caps) = p.va_config.get(state_key).and_then(|v| v.get("captures")).and_then(PlayerJson::as_object) {
                        for page in caps.values().filter_map(|c| c.get("page").and_then(PlayerJson::as_i64)) {
                            if (req_field == 2 && page >= 2000) || (req_field != 2 && page < 2000) {
                                *counts.entry(page).or_insert(0) += 1;
                            }
                        }
                    }
                }
                Value::Array {
                    dense: Vec::new(),
                    assoc: counts.into_iter().map(|(page, cnt)| (page.to_string(), Value::Int(cnt))).collect(),
                }
            })
        }

        "mine.getMineByUid" | "worldMine.getMineByServerIdAndPid" => {
            let (state_key, is_cs) = mine_state_key(m);
            let target_uid = arg_i64(req, usize::from(is_cs))
                .filter(|&v| v > 0)
                .map_or(uid, |v| v as u64);
            let mut arr = Vec::new();
            if let Some(cap) = ctx
                .store
                .get_player(target_uid)
                .and_then(|p| p.va_config.get(state_key))
                .and_then(|v| v.get("captures"))
                .and_then(PlayerJson::as_object)
                .and_then(|c| c.values().next())
            {
                arr.push(vmap!(
                    "page" => cap.get("page").and_then(PlayerJson::as_i64).unwrap_or(1001) as i32,
                    "position" => cap.get("position").and_then(PlayerJson::as_i64).unwrap_or(1) as i32,
                ));
            }
            rpc_ok(Value::dense_array(arr))
        }

        "worldMine.getFormationData" => {
            let target_uid = arg_i64(req, 2)
                .or_else(|| arg_i64(req, 1))
                .filter(|&v| v > 0)
                .map_or(uid, |v| v as u64);
            let p = ctx.store.get_player(target_uid).or_else(|| ctx.store.get_player(uid)).expect("exists");
            rpc_ok(vmap!(
                "uid" => p.uid as i32,
                "uname" => p.uname.clone(),
                "utid" => p.utid as i32,
                "level" => p.level as i32,
                "fight_force" => p.fc,
                "squad" => Value::empty_array(),
            ))
        }

        // ====================================================================
        // Castle, Fresher Reward & ActStar Event
        // ====================================================================
        "castle.levelUp" => ctx.mutate_sync_user(
            |p| {
                p.consume_currency(CurrencyType::Copper, 5_000, now_ts)?;
                let next_lv = (p.va_config.get("castle_level").and_then(PlayerJson::as_u64).unwrap_or(1) as u32).saturating_add(1);
                p.set_user_config("castle_level", PlayerJson::from(next_lv))?;
                Ok(next_lv)
            },
            |_, lv| vmap!("ret" => "ok", "level" => lv as i32),
        ),

        "copy.fetchFresherReward" => {
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            let already_done = cur.va_config.get("fresher_reward_claimed").and_then(PlayerJson::as_bool) == Some(true)
                || cur.va_config.get("fresher_reward_index").and_then(PlayerJson::as_u64).unwrap_or(0) >= 2;
            if already_done {
                ctx.gameplay.copy.set_fresher_reward_index(uid, 2);
                return rpc_err("already_claimed");
            }
            ctx.mutate_sync(
                |p| {
                    p.grant_currency(CurrencyType::Gold, 500, now_ts);
                    p.grant_currency(CurrencyType::Copper, 50_000, now_ts);
                    let (_, delta) = p.add_item_with_delta(33_014, 1, now_ts)?;
                    p.set_user_config("fresher_reward_index", PlayerJson::from(2u32))?;
                    p.set_user_config("fresher_reward_claimed", PlayerJson::Bool(true))?;
                    Ok((delta, ()))
                },
                |_, ()| vmap!("ret" => "ok", "fresherRewardIndex" => 2, "gold" => 500, "copper" => 50_000),
            )
        }

        "activityStarPlayOpen.getInfo" => ctx.read_profile(|p| {
            if p.act_star_claimed.is_empty() {
                Value::empty_array()
            } else {
                Value::map(p.act_star_claimed.iter().map(|&id| (id.to_string(), Value::Bool(true))))
            }
        }),

        "activityStarPlayOpen.receiveGift" => {
            let Some(gift_id) = parse_positive_u32_arg(req.args.first()) else { return rpc_err("invalid_gift_id") };
            let Some(tier) = ACT_STAR_GIFT_TIERS.iter().find(|t| t.id == gift_id) else { return rpc_err("invalid_gift_id") };
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            if cur.act_star_claimed.contains(&gift_id) { return rpc_err("already_claimed"); }
            if cur.level < tier.req_level { return rpc_err("level_not_enough"); }

            ctx.mutate_sync(
                |p| {
                    if p.act_star_claimed.contains(&gift_id) {
                        return Err(PlayerError::InvalidParameter("already_claimed".into()));
                    }
                    if p.level < tier.req_level {
                        return Err(PlayerError::InvalidParameter("level_not_enough".into()));
                    }
                    if tier.gold > 0 { p.grant_currency(CurrencyType::Gold, tier.gold, now_ts); }
                    if tier.copper > 0 { p.grant_currency(CurrencyType::Copper, tier.copper, now_ts); }
                    let mut delta = BagDelta::new();
                    for &(tid, count) in tier.items {
                        delta.merge(p.add_item_with_delta(tid, count, now_ts)?.1);
                    }
                    p.act_star_claimed.push(gift_id);
                    p.act_star_claimed.sort_unstable();
                    p.act_star_claimed.dedup();
                    Ok((delta, ()))
                },
                |_, ()| {
                    let mut reward_triplets = Vec::new();
                    if tier.gold > 0 {
                        reward_triplets.push(Value::dense_array(vec![Value::Int(2), Value::Int(0), u64_to_amf3(tier.gold)]));
                    }
                    if tier.copper > 0 {
                        reward_triplets.push(Value::dense_array(vec![Value::Int(1), Value::Int(0), u64_to_amf3(tier.copper)]));
                    }
                    let mut item_drop_entries = Vec::new();
                    for &(tid, count) in tier.items {
                        reward_triplets.push(Value::dense_array(vec![Value::Int(4), Value::Int(tid as i32), Value::Int(count as i32)]));
                        item_drop_entries.push((tid.to_string(), Value::Int(count as i32)));
                    }
                    vmap!(
                        "ret" => "ok",
                        "id" => gift_id as i32,
                        "reward" => Value::dense_array(reward_triplets),
                        "drop" => vmap!("gold" => tier.gold, "copper" => tier.copper, "item" => Value::map(item_drop_entries)),
                    )
                },
            )
        }

        "activityStarPlaySignOpen.getInfo" => ctx.read_profile(|p| {
            let maked = if p.act_star_sign_claimed.is_empty() {
                Value::empty_array()
            } else {
                Value::map(p.act_star_sign_claimed.iter().map(|&lv| (lv.to_string(), Value::Bool(true))))
            };
            vmap!("maked" => maked)
        }),

        "activityStarPlaySignOpen.receiveReward" => {
            let Some(req_lv) = parse_positive_u32_arg(req.args.first()).filter(|lv| ACT_STAR_SIGN_LEVELS.contains(lv)) else {
                return rpc_err("invalid_level_tier");
            };
            let Some(cur) = ctx.store.get_player(uid) else { return rpc_err("player_missing") };
            if cur.act_star_sign_claimed.contains(&req_lv) { return rpc_err("already_claimed"); }
            if cur.level < req_lv { return rpc_err("level_not_enough"); }

            ctx.mutate_sync(
                |p| {
                    p.grant_currency(CurrencyType::Gold, 100, now_ts);
                    let (_, delta) = p.add_item_with_delta(17_002, 5, now_ts)?;
                    p.act_star_sign_claimed.push(req_lv);
                    p.act_star_sign_claimed.sort_unstable();
                    p.act_star_sign_claimed.dedup();
                    Ok((delta, ()))
                },
                |_, ()| {
                    vmap!(
                        "ret" => "ok",
                        "lv" => req_lv as i32,
                        "reward" => Value::dense_array(vec![
                            Value::dense_array(vec![Value::Int(2), Value::Int(0), Value::Int(100)]),
                            Value::dense_array(vec![Value::Int(4), Value::Int(17_002), Value::Int(5)]),
                        ]),
                    )
                },
            )
        }

        // ------------------------------------------------------------------
        // SoulGeneral (`soulGeneral.*`), GeneralBook (`generalBook.*`), Job (`job.*`),
        // Halidom (`halidom.*`), Statue (`statue.*`), Beauty (`beauty.*`) & SwapCountry
        // ------------------------------------------------------------------
        "soulGeneral.getInfo" => ctx.read_profile(|p| {
            let st = p.va_config.get("soul_general").and_then(PlayerJson::as_object);
            let get_i32 = |k: &str, def: i64| {
                st.and_then(|m| m.get(k)).and_then(PlayerJson::as_i64).unwrap_or(def) as i32
            };
            // `soul_generals.db` valid IDs are 1..=5 (1 = Ha Hau Don). Never return 0 or nil!
            let cur_id = get_i32("current_id", 1).clamp(1, 5);
            vmap!(
                "current_id" => cur_id,
                "free_refresh_num" => get_i32("free_refresh_num", 0).max(0),
                "buy_refresh_num" => get_i32("buy_refresh_num", 0).max(0),
                "attack_num" => get_i32("attack_num", 0).max(0),
                "buy_attack_num" => get_i32("buy_attack_num", 0).max(0),
                "skip" => get_i32("skip", 0).clamp(0, 1),
            )
        }),

        "soulGeneral.refresh" => ctx.mutate_sync_user(
            |p| {
                let mut st = p
                    .va_config
                    .get("soul_general")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                let cur = st
                    .get("current_id")
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(1)
                    .clamp(1, 5) as u32;
                let next_id = (cur % 5) + 1;
                let free_used = st
                    .get("free_refresh_num")
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0)
                    .max(0) as u32;
                if free_used < 5 {
                    st.insert("free_refresh_num".into(), PlayerJson::from(free_used + 1));
                } else {
                    let buy_used = st
                        .get("buy_refresh_num")
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0)
                        .max(0) as u32;
                    st.insert("buy_refresh_num".into(), PlayerJson::from(buy_used + 1));
                }
                st.insert("current_id".into(), PlayerJson::from(next_id));
                p.va_config.insert("soul_general".into(), PlayerJson::Object(st));
                Ok(next_id)
            },
            |_, next_id| vmap!("ret" => "ok", "newId" => next_id as i32, "current_id" => next_id as i32),
        ),

        "soulGeneral.buyAttackNum" => {
            let add_n = arg_i64(req, 0).unwrap_or(1).clamp(1, 50) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p
                        .va_config
                        .get("soul_general")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let prev = st
                        .get("buy_attack_num")
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0)
                        .max(0) as u32;
                    st.insert("buy_attack_num".into(), PlayerJson::from(prev.saturating_add(add_n)));
                    p.va_config.insert("soul_general".into(), PlayerJson::Object(st));
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "soulGeneral.setIsSkip" => {
            let skip = arg_i64(req, 0).unwrap_or(0).clamp(0, 1) as u32;
            ctx.mutate_quiet(|p| {
                let mut st = p
                    .va_config
                    .get("soul_general")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                st.insert("skip".into(), PlayerJson::from(skip));
                p.va_config.insert("soul_general".into(), PlayerJson::Object(st));
                Ok(Value::String("ok".into()))
            })
        }

        "soulGeneral.attack" => {
            let gp = ctx.gameplay.players.get(&uid).cloned().unwrap_or_else(|| {
                let p = ctx.store.get_player(uid).expect("exists");
                gserver_gameplay::player::PlayerState::new(uid, &p.uname, p.level)
            });
            let team1 = gserver_gameplay::battle_copy::extract_player_combat_units(&gp);
            let team2 = gserver_gameplay::battle_copy::build_stage_team2(300_000, 9_300_000, gp.level);
            let u1 = gserver_gameplay::battle_copy::build_user_battle_dto(
                uid, &gp.uname, gp.level, gp.vip, gp.fight_force(), gp.utid,
            );
            let u2 = gserver_gameplay::battle_copy::build_user_battle_dto(
                0, "SoulGeneral", gp.level, 0, 100_000, 109,
            );
            let battle_dto = gserver_gameplay::battle_copy::build_attack_server_dto(
                300_000, true, &team1, &team2, u1, u2, &[],
            );
            let record_val = dto_to_amf3(&battle_dto, false)
                .get_field("fightStr")
                .cloned()
                .unwrap_or_else(|| Value::String(String::new()));
            ctx.mutate_sync(
                |p| {
                    let mut st = p
                        .va_config
                        .get("soul_general")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let cur = st
                        .get("current_id")
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(1)
                        .clamp(1, 5) as u32;
                    let next_id = (cur % 5) + 1;
                    let atk = st
                        .get("attack_num")
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0)
                        .max(0) as u32;
                    st.insert("attack_num".into(), PlayerJson::from(atk + 1));
                    st.insert("current_id".into(), PlayerJson::from(next_id));
                    p.va_config.insert("soul_general".into(), PlayerJson::Object(st));
                    p.grant_currency(CurrencyType::Copper, 10_000, now_ts);
                    Ok((BagDelta::new(), next_id))
                },
                |_, next_id| {
                    vmap!(
                        "ret" => "ok",
                        "state" => 1,
                        "curId" => next_id as i32,
                        "record" => record_val,
                        "drop" => vmap!("copper" => 10_000i32, "item" => Value::empty_array()),
                    )
                },
            )
        }

        "generalBook.getInfo" => ctx.read_profile(|p| {
            // Default `level => 0` for all 3 books when un-upgraded so `GeneralBookInfoReader:getLevelAttr`
            // uses `levelData[id][0] = {}` (`+0` phantom fight force) while keeping `attrList = {}` non-nil!
            let books = p.va_config.get("general_book").and_then(PlayerJson::as_object);
            Value::map((1..=3u32).map(|book_id| {
                let k = book_id.to_string();
                let sub = books.and_then(|m| m.get(&k)).and_then(PlayerJson::as_object);
                let lv = sub
                    .and_then(|s| s.get("level"))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0)
                    .max(0) as i32;
                let total_exp = sub
                    .and_then(|s| s.get("total_exp"))
                    .and_then(PlayerJson::as_i64)
                    .unwrap_or(0)
                    .max(0) as i32;
                let star_exp = sub
                    .and_then(|s| s.get("star_exp"))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array);
                (
                    k,
                    vmap!("level" => lv, "total_exp" => total_exp, "star_exp" => star_exp),
                )
            }))
        }),

        "generalBook.levelUpUseItem" | "generalBook.levelUpByStar" => {
            let book_id = arg_i64(req, 0).unwrap_or(1).clamp(1, 3) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut books = p
                        .va_config
                        .get("general_book")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let k = book_id.to_string();
                    let mut sub = books
                        .get(&k)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let next_lv = sub
                        .get("level")
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0)
                        .max(0)
                        .saturating_add(1) as u32;
                    let next_exp = sub
                        .get("total_exp")
                        .and_then(PlayerJson::as_i64)
                        .unwrap_or(0)
                        .max(0)
                        .saturating_add(100) as u32;
                    sub.insert("level".into(), PlayerJson::from(next_lv));
                    sub.insert("total_exp".into(), PlayerJson::from(next_exp));
                    books.insert(k, PlayerJson::Object(sub));
                    p.va_config.insert("general_book".into(), PlayerJson::Object(books));
                    p.recalculate_fight_force();
                    Ok((next_lv, next_exp))
                },
                |_, (lv, exp)| {
                    vmap!(
                        "ret" => "ok",
                        "level" => lv as i32,
                        "total_exp" => exp as i32,
                        "star_exp" => Value::empty_array(),
                    )
                },
            )
        }

        "job.getInfo" => ctx.read_profile(|p| {
            // Default `job => 1, level => 0, name => 1` so `jobListReader:getRowById(1)` succeeds in
            // `JobMainPanel` / `JobUpPanel` while `d = jobSubLevel = 0` contributes `+0` phantom LC!
            let st = p.va_config.get("job_state").and_then(PlayerJson::as_object);
            let job_id = st
                .and_then(|m| m.get("job"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(1)
                .max(1) as i32;
            let lv = st
                .and_then(|m| m.get("level"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(0)
                .max(0) as i32;
            let name_id = st
                .and_then(|m| m.get("name"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(i64::from(job_id))
                .max(1) as i32;
            let va_skill = st
                .and_then(|m| m.get("va_skill"))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            let va_equip = st
                .and_then(|m| m.get("va_equip"))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            vmap!(
                "job" => job_id,
                "level" => lv,
                "name" => name_id,
                "va_skill" => va_skill,
                "va_equip" => va_equip,
            )
        }),

        "job.upgrade"
        | "job.setName"
        | "job.getSkill"
        | "job.upgradeSkill"
        | "job.setSkill"
        | "job.unLoad"
        | "job.resetSkill" => {
            let a0 = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            let a1 = arg_i64(req, 1).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p
                        .va_config
                        .get("job_state")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    match m {
                        "job.upgrade" => {
                            let mut job_id = st.get("job").and_then(PlayerJson::as_i64).unwrap_or(1).max(1) as u32;
                            let mut lv = st.get("level").and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                            lv += 1;
                            if lv >= 3 && job_id < 87 {
                                job_id += 1;
                                lv = 0;
                            }
                            st.insert("job".into(), PlayerJson::from(job_id));
                            st.insert("level".into(), PlayerJson::from(lv));
                            st.insert("name".into(), PlayerJson::from(job_id));
                        }
                        "job.setName" => {
                            st.insert("name".into(), PlayerJson::from(a0.min(87)));
                        }
                        "job.getSkill" | "job.upgradeSkill" => {
                            let mut sk = st
                                .get("va_skill")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            let k = a0.to_string();
                            let cur = sk.get(&k).and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                            sk.insert(k, PlayerJson::from(cur + 1));
                            st.insert("va_skill".into(), PlayerJson::Object(sk));
                        }
                        "job.setSkill" => {
                            let mut eq = st
                                .get("va_equip")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            eq.insert(a0.to_string(), PlayerJson::from(a1));
                            st.insert("va_equip".into(), PlayerJson::Object(eq));
                        }
                        "job.unLoad" => {
                            let mut eq = st
                                .get("va_equip")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            eq.remove(&a0.to_string());
                            st.insert("va_equip".into(), PlayerJson::Object(eq));
                        }
                        _ => {
                            let mut sk = st
                                .get("va_skill")
                                .and_then(PlayerJson::as_object)
                                .cloned()
                                .unwrap_or_default();
                            sk.insert(a0.to_string(), PlayerJson::from(1u32));
                            st.insert("va_skill".into(), PlayerJson::Object(sk));
                        }
                    }
                    p.va_config.insert("job_state".into(), PlayerJson::Object(st));
                    p.recalculate_fight_force();
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "halidom.getInfo" => ctx.read_profile(|p| {
            let st = p.va_config.get("halidom_state").and_then(PlayerJson::as_object);
            let cur = st
                .and_then(|m| m.get("current"))
                .and_then(PlayerJson::as_i64)
                .unwrap_or(1)
                .max(1) as i32;
            let info = st
                .and_then(|m| m.get("halidomInfo"))
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array);
            vmap!("current" => cur, "halidomInfo" => info)
        }),

        "halidom.leave" | "halidom.composeHaildom" => {
            let hid = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            ctx.mutate_quiet(|p| {
                let mut st = p
                    .va_config
                    .get("halidom_state")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                if m == "halidom.leave" {
                    st.insert("current".into(), PlayerJson::from(hid));
                } else {
                    let mut info = st
                        .get("halidomInfo")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    info.entry(hid.to_string()).or_insert_with(|| {
                        PlayerJson::Object(BTreeMap::from([
                            ("id".into(), PlayerJson::from(hid)),
                            ("level".into(), PlayerJson::from(1u32)),
                            ("progress".into(), PlayerJson::from(0u32)),
                        ]))
                    });
                    st.insert("halidomInfo".into(), PlayerJson::Object(info));
                }
                p.va_config.insert("halidom_state".into(), PlayerJson::Object(st));
                Ok(Value::String("ok".into()))
            })
        }

        "statue.getInfo" => ctx.read_profile(|p| {
            p.va_config
                .get("statue_state")
                .map(player_json_to_amf3)
                .unwrap_or_else(Value::empty_array)
        }),

        "statue.light" | "statue.break" | "statue.upgrade" => {
            let sid = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = p
                        .va_config
                        .get("statue_state")
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let k = sid.to_string();
                    let mut row = st
                        .get(&k)
                        .and_then(PlayerJson::as_object)
                        .cloned()
                        .unwrap_or_else(|| {
                            BTreeMap::from([
                                ("id".into(), PlayerJson::from(sid)),
                                ("level".into(), PlayerJson::from(0u32)),
                                ("star".into(), PlayerJson::from(0u32)),
                            ])
                        });
                    if m == "statue.upgrade" {
                        let star = row.get("star").and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                        row.insert("star".into(), PlayerJson::from(star + 1));
                    } else {
                        let lv = row.get("level").and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                        row.insert("level".into(), PlayerJson::from(lv + 1));
                    }
                    let out_json = PlayerJson::Object(row);
                    st.insert(k, out_json.clone());
                    p.va_config.insert("statue_state".into(), PlayerJson::Object(st));
                    Ok(out_json)
                },
                |_, out_json| player_json_to_amf3(&out_json),
            )
        }

        "beauty.getInfo" => ctx.read_profile(|p| {
            let st = p.va_config.get("beauty_state").and_then(PlayerJson::as_object);
            let get_i32 = |k: &str, def: i64| {
                st.and_then(|m| m.get(k)).and_then(PlayerJson::as_i64).unwrap_or(def) as i32
            };
            let sub_amf = |k: &str| {
                st.and_then(|m| m.get(k))
                    .map(player_json_to_amf3)
                    .unwrap_or_else(Value::empty_array)
            };
            vmap!(
                "red_charm_point" => get_i32("red_charm_point", 0),
                "gold_charm_point" => get_i32("gold_charm_point", 0),
                "dark_gold_charm_point" => get_i32("dark_gold_charm_point", 0),
                "purple_gold_charm_point" => get_i32("purple_gold_charm_point", 0),
                "color_gold_charm_point" => get_i32("color_gold_charm_point", 0),
                "nirvana_gold_charm_point" => get_i32("nirvana_gold_charm_point", 0),
                "red_background_pic" => get_i32("red_background_pic", -1),
                "gold_background_pic" => get_i32("gold_background_pic", -1),
                "dark_gold_background_pic" => get_i32("dark_gold_background_pic", -1),
                "purple_gold_background_pic" => get_i32("purple_gold_background_pic", -1),
                "color_gold_background_pic" => get_i32("color_gold_background_pic", -1),
                "nirvana_gold_background_pic" => get_i32("nirvana_gold_background_pic", -1),
                "va_skill" => sub_amf("va_skill"),
                "va_reset" => sub_amf("va_reset"),
                "va_reel" => sub_amf("va_reel"),
                "keepsake_info" => sub_amf("keepsake_info"),
            )
        }),

        "beauty.upgradeReel"
        | "beauty.upgradeSkill"
        | "beauty.setBackgroud"
        | "beauty.resetSkill"
        | "beauty.forge"
        | "beauty.upgrade"
        | "beauty.star"
        | "beauty.quality" => {
            let id_arg = arg_i64(req, 0).unwrap_or(1).max(1) as u32;
            ctx.mutate_quiet(|p| {
                let mut st = p
                    .va_config
                    .get("beauty_state")
                    .and_then(PlayerJson::as_object)
                    .cloned()
                    .unwrap_or_default();
                let k = id_arg.to_string();
                match m {
                    "beauty.upgradeReel" => {
                        let mut sub = st.get("va_reel").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        let cur = sub.get(&k).and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                        sub.insert(k, PlayerJson::from(cur + 1));
                        st.insert("va_reel".into(), PlayerJson::Object(sub));
                    }
                    "beauty.upgradeSkill" => {
                        let mut sub = st.get("va_skill").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        let cur = sub.get(&k).and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                        sub.insert(k, PlayerJson::from(cur + 1));
                        st.insert("va_skill".into(), PlayerJson::Object(sub));
                    }
                    "beauty.setBackgroud" => {
                        st.insert("red_background_pic".into(), PlayerJson::from(id_arg));
                    }
                    "beauty.resetSkill" => {
                        let mut sub = st.get("va_skill").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        sub.insert(k, PlayerJson::from(0u32));
                        st.insert("va_skill".into(), PlayerJson::Object(sub));
                    }
                    _ => {
                        let mut ks = st.get("keepsake_info").and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        let mut item = ks.get(&k).and_then(PlayerJson::as_object).cloned().unwrap_or_default();
                        let field = match m {
                            "beauty.forge" => "forge",
                            "beauty.upgrade" => "upgrade",
                            "beauty.star" => "star",
                            _ => "up_quality_num",
                        };
                        let cur = item.get(field).and_then(PlayerJson::as_i64).unwrap_or(0).max(0) as u32;
                        item.insert(field.into(), PlayerJson::from(cur + 1));
                        ks.insert(k, PlayerJson::Object(item));
                        st.insert("keepsake_info".into(), PlayerJson::Object(ks));
                    }
                }
                p.va_config.insert("beauty_state".into(), PlayerJson::Object(st));
                Ok(Value::String("ok".into()))
            })
        }

        "newswap.getSwapCountryNum" => ctx.read_profile(|p| {
            let used = p
                .va_config
                .get("swap_country_num")
                .and_then(PlayerJson::as_i64)
                .unwrap_or(0)
                .max(0) as i32;
            Value::Int(used)
        }),

        _ => crate::event_pay_rpcs::try_handle_event_or_pay_rpc(
            ctx.store, ctx.gameplay, ctx.data_store, uid, req, m, is_tm, now_ts,
        ),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn boot_player_env(
        suffix: &str,
        pid: &str,
        uname: &str,
        now_ts: u64,
    ) -> (std::path::PathBuf, PlayerStore, GameplayEngine, GameDataStore, u64) {
        let tmp_dir = std::env::temp_dir().join(format!("{suffix}_{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&tmp_dir);
        std::fs::create_dir_all(&tmp_dir).expect("create temp test dir");
        let mut store = PlayerStore::open(&tmp_dir, gserver_player::StarterPackConfig::default())
            .expect("open PlayerStore");
        store.register_account(pid, pid, uname, "tok", now_ts).expect("register account");
        let uid = store.create_character(pid, "game2900161", 1, uname, now_ts).expect("create character").uid;
        let mut gameplay = GameplayEngine::new(1);
        let data_store = GameDataStore::new_embedded();
        resync_gameplay_with_store(&store, &mut gameplay, &data_store, uid);
        (tmp_dir, store, gameplay, data_store, uid)
    }

    #[allow(clippy::too_many_arguments)]
    fn call(
        store: &mut PlayerStore,
        gameplay: &mut GameplayEngine,
        data_store: &GameDataStore,
        uid: u64,
        now_ts: u64,
        seq: u64,
        method: &str,
        args: Vec<Value>,
    ) -> Result<PlayerRpcSuccess, String> {
        try_handle_player_rpc(
            store,
            gameplay,
            data_store,
            uid,
            &RpcRequest::with_seq_id(method, seq, args, "tok"),
            now_ts,
        )
        .expect("handled")
    }

    #[test]
    fn cb8_parse_sell_bag_entries_rejects_invalid_assoc0_and_preserves_valid_forms() {
        for (seq, assoc_key, assoc_val) in [
            (1u64, "0", Value::dense_array(vec![Value::Int(0), Value::Int(1)])),
            (4u64, "1", Value::dense_array(vec![Value::Int(0), Value::Int(1)])),
            (5u64, "stray", Value::dense_array(vec![Value::Int(30005), Value::Int(1)])),
        ] {
            let req = RpcRequest::with_seq_id(
                "bag.sellItems",
                seq,
                vec![Value::Array {
                    dense: vec![Value::dense_array(vec![Value::Int(30005), Value::Int(1)])],
                    assoc: vec![(assoc_key.to_string(), assoc_val)],
                }],
                "tok",
            );
            assert_eq!(parse_sell_bag_entries(&req).unwrap_err(), "invalid_sell_entry");
        }

        let mut zero_req = RpcRequest::with_seq_id("bag.sellItems", 2, vec![], "tok");
        zero_req.raw_args = Some(Value::Array {
            dense: vec![Value::Int(1)],
            assoc: vec![("0".to_string(), Value::Int(0))],
        });
        assert_eq!(parse_sell_bag_entries(&zero_req).unwrap_err(), "invalid_sell_entry");

        let scalar_req = RpcRequest::with_seq_id("bag.sellItem", 3, vec![Value::Int(30005), Value::Int(2)], "tok");
        let parsed = parse_sell_bag_entries(&scalar_req).expect("valid scalar sellItem");
        assert_eq!(parsed.len(), 1);
        assert_eq!((parsed[0].gid, parsed[0].num), (30005, Some(2)));
    }

    #[test]
    fn rem6_compose_rejects_unmatched_u64_truncation_and_preserves_item_id_lookup() {
        let now_ts = 1_700_000_000u64;
        let (tmp_dir, mut store, mut gameplay, data_store, uid) =
            boot_player_env("gserver_player_rpcs_rem6_test", "pid_rem6", "Rem6Unit", now_ts);

        let large_hero_item_id: u64 = (1u64 << 33) + 50_105;
        let large_arm_item_id: u64 = (1u64 << 33) + 3_113_001;
        store
            .mutate_player(uid, now_ts, |p| {
                p.grant_currency(CurrencyType::Copper, 1_000_000, now_ts);
                p.inventory.insert_instance(BagItem::new(0, large_hero_item_id, 50_105, 100, now_ts)?)?;
                p.inventory.insert_instance(BagItem::new(0, large_arm_item_id, 3_113_001, 40, now_ts)?)?;
                for tid in [3_220_011, 3_220_012, 3_220_013] {
                    p.add_item_with_delta(tid, 5, now_ts)?;
                }
                Ok(())
            })
            .expect("seed player items");

        let bad_hero_id = ((1i64 << 32) + 50_105) as f64;
        let bad_arm_id = ((1i64 << 32) + 3_113_001) as f64;
        let bad_treas_id = ((1i64 << 32) + 182_001) as f64;

        assert_eq!(
            call(&mut store, &mut gameplay, &data_store, uid, now_ts, 10, "exchange.composeHero", vec![Value::Double(bad_hero_id), Value::Int(1)]).err(),
            Some("invalid_fragment_id".to_string())
        );
        for sibling in ["exchange.composeArm", "exchange.composeTreasureByFragment", "forge.composeSoulSkill"] {
            assert_eq!(
                call(&mut store, &mut gameplay, &data_store, uid, now_ts, 11, sibling, vec![Value::Double(bad_arm_id), Value::Int(1)]).err(),
                Some("invalid_fragment_id".to_string()),
                "{sibling} must reject unmatched >= 2^32"
            );
        }
        for treas_m in ["exchange.oneKeycomposeTreasure", "exchange.oneKeyComposeTreasure"] {
            assert_eq!(
                call(&mut store, &mut gameplay, &data_store, uid, now_ts, 12, treas_m, vec![Value::Double(bad_treas_id)]).err(),
                Some("invalid_treasure_id".to_string())
            );
            assert!(call(&mut store, &mut gameplay, &data_store, uid, now_ts, 13, treas_m, vec![]).is_ok());
        }
        assert!(call(&mut store, &mut gameplay, &data_store, uid, now_ts, 14, "exchange.composeHero", vec![Value::Double(large_hero_item_id as f64), Value::Int(1)]).is_ok());
        assert!(call(&mut store, &mut gameplay, &data_store, uid, now_ts, 15, "exchange.composeArm", vec![Value::Double(large_arm_item_id as f64), Value::Int(1)]).is_ok());
        assert_eq!(
            call(&mut store, &mut gameplay, &data_store, uid, now_ts, 16, "spirit.transferSpirit", vec![Value::Int(1), Value::Int(2), Value::Int(257), Value::Int(258)]).err(),
            Some("invalid_spirit_args".to_string())
        );

        store
            .mutate_player(uid, now_ts, |p| {
                p.add_item_with_delta(101_001, 1, now_ts)?;
                p.add_item_with_delta(5_400_001, 1, now_ts)?;
                Ok(())
            })
            .expect("seed arm and topanimal");
        let (frag_gid, arm_gid, ta_gid, frag_count_before) = {
            let p = store.get_player(uid).expect("exists");
            let gid_of = |bt: BagType, tid: u32| {
                p.inventory.bags.get(&bt).and_then(|s| s.values().find(|it| it.item_template_id == tid)).unwrap().gid
            };
            (gid_of(BagType::Soul, 50_105), gid_of(BagType::Arm, 101_001), gid_of(BagType::TopAnimal, 5_400_001), p.inventory.count_by_template(50_105))
        };
        for (method, bad_gid) in [
            ("formation.addTopAnimal", frag_gid),
            ("topanimal.addTopAnimal", frag_gid),
            ("formation.addTopAnimal", arm_gid),
            ("topanimal.addTopAnimal", arm_gid),
        ] {
            assert_eq!(
                call(&mut store, &mut gameplay, &data_store, uid, now_ts, 17, method, vec![Value::Int(1), Value::Int(bad_gid as i32)]).err(),
                Some("equip_type_mismatch".to_string())
            );
        }
        assert_eq!(store.get_player(uid).unwrap().inventory.count_by_template(50_105), frag_count_before);
        assert!(call(&mut store, &mut gameplay, &data_store, uid, now_ts, 18, "topanimal.addTopAnimal", vec![Value::Int(1), Value::Int(ta_gid as i32)]).is_ok());
        {
            let p = store.get_player(uid).unwrap();
            let equipped = p.formation.topanimal.get(&1).and_then(|o| o.as_ref()).expect("equipped topanimal");
            assert_eq!((equipped.item_num, equipped.gid, p.inventory.count_by_template(5_400_001)), (1, 0, 0));
        }
        assert!(call(&mut store, &mut gameplay, &data_store, uid, now_ts, 19, "topanimal.removeTopAnimal", vec![Value::Int(1)]).is_ok());
        assert_eq!(store.get_player(uid).unwrap().inventory.count_by_template(5_400_001), 1);

        let _ = std::fs::remove_dir_all(&tmp_dir);
    }

    #[test]
    fn lua_rpc_payload_compat_all_15_fixes() {
        let now_ts = 1_700_000_100u64;
        let (tmp_dir, mut store, mut gameplay, data_store, uid) =
            boot_player_env("gserver_player_rpcs_lua15_test", "pid_lua15", "Lua15Unit", now_ts);

        let (main_hid, arm_id, spirit_id, ga_id, ta_id, godarm_id) = {
            store
                .mutate_player(uid, now_ts, |p| {
                    p.grant_currency(CurrencyType::Gold, 100_000, now_ts);
                    p.grant_currency(CurrencyType::Copper, 10_000_000, now_ts);
                    p.grant_currency(CurrencyType::SpiritCoin, 100_000, now_ts);
                    p.grant_currency(CurrencyType::GodarmCoin, 100_000, now_ts);
                    for (tid, qty) in [
                        (101_001, 1), (200_001, 1), (600_001, 1), (5_400_001, 1),
                        (500_001, 1), (3_113_001, 40), (3_220_011, 5), (3_220_012, 5), (3_220_013, 5),
                    ] {
                        p.add_item_with_delta(tid, qty, now_ts)?;
                    }
                    Ok(())
                })
                .expect("seed lua15 items");
            let p = store.get_player(uid).expect("exists");
            let hid = *p.heroes.keys().next().expect("protagonist hero");
            let find_id = |bt: BagType, tid: u32| {
                p.inventory.bags.get(&bt).and_then(|m| m.values().find(|it| it.item_template_id == tid)).unwrap().item_id
            };
            (
                hid,
                find_id(BagType::Arm, 101_001),
                find_id(BagType::Spirit, 200_001),
                find_id(BagType::GodAnimal, 600_001),
                find_id(BagType::TopAnimal, 5_400_001),
                find_id(BagType::GodArm, 500_001),
            )
        };

        for (seq, method, args) in [
            (1, "formation.addMultiArming", vec![Value::dense_array(vec![Value::dense_array(vec![Value::Int(1), Value::Int(1), u64_to_amf3(arm_id)])])]),
            (2, "spirit.addMultiSpirit", vec![Value::dense_array(vec![Value::dense_array(vec![Value::Int(1), Value::Int(1), u64_to_amf3(spirit_id)])])]),
            (3, "formation.addGodAnimal", vec![u64_to_amf3(ga_id), Value::Int(1)]),
            (4, "formation.addTopAnimal", vec![u64_to_amf3(ta_id), Value::Int(1)]),
            (5, "formation.getOtherServerPositionInfo", vec![Value::Int(999), Value::Int(123_456)]),
            (6, "wash.doWash", vec![u64_to_amf3(main_hid), Value::Int(0), Value::Int(0)]),
            (7, "wash.save", vec![u64_to_amf3(main_hid), Value::Int(0)]),
            (8, "wash.transferWash", vec![u64_to_amf3(main_hid), u64_to_amf3(main_hid), Value::dense_array(vec![Value::Int(0)])]),
            (9, "forge.godArmWash", vec![u64_to_amf3(godarm_id), Value::Bool(true)]),
            (10, "forge.upgradeGodAnimal", vec![u64_to_amf3(ga_id), Value::dense_array(vec![Value::dense_array(vec![Value::Int(5_200_001), Value::Int(2)])])]),
            (11, "forge.composeSoulSkill", vec![Value::Int(3_113_001), Value::dense_array(vec![Value::Int(1001)])]),
            (12, "exchange.composeTreasure", vec![Value::dense_array(vec![Value::Int(182_001)])]),
            (13, "exchange.oneKeycomposeTreasure", vec![]),
            (14, "forge.armWashRefresh", vec![u64_to_amf3(arm_id), Value::Int(0)]),
            (15, "forge.armOneKeyWash", vec![u64_to_amf3(arm_id), Value::Int(4), Value::Int(0)]),
            (19, "trayGold.promote", vec![u64_to_amf3(main_hid)]),
            (20, "tmTrayGold.addHeroTrayGoldGift", vec![u64_to_amf3(main_hid), Value::Int(1)]),
            (21, "forge.toTrayGold", vec![u64_to_amf3(arm_id)]),
        ] {
            let res = call(&mut store, &mut gameplay, &data_store, uid, now_ts, seq, method, args);
            assert!(res.is_ok(), "{method} failed: {:?}", res.err());
        }

        let r12 = call(&mut store, &mut gameplay, &data_store, uid, now_ts, 16, "forge.reinforceSpiritOneKey", vec![u64_to_amf3(spirit_id), Value::Int(2)])
            .expect("reinforceSpiritOneKey ok");
        let lv_after = r12.ret.get_field("level").and_then(Value::as_i64).unwrap_or(0);
        assert!(lv_after >= 3, "expected spirit level >= 3 after addLevel=2, got {lv_after}");

        for m in ["dress.set", "dress.setAttrDress", "dress.reinforce", "dress.reinforceOneKey"] {
            assert!(call(&mut store, &mut gameplay, &data_store, uid, now_ts, 17, m, vec![Value::Int(1)]).is_ok(), "{m} failed");
        }
        for m in ["heroPill.promote", "heroPill.inlay", "heroPill.inlayOnekey", "heroPill.compose", "heroPill.composeOnekey"] {
            assert!(call(&mut store, &mut gameplay, &data_store, uid, now_ts, 18, m, vec![u64_to_amf3(main_hid)]).is_ok(), "{m} failed");
        }

        let _ = std::fs::remove_dir_all(&tmp_dir);
    }
}
