use gserver_protocol::{Amf3Object, S2cEnvelope, Value};

use crate::bootstrap::{BAG_GRID_OPEN_TIMES_DEFAULTS, BAG_GRID_START_DEFAULTS, BAG_SUBBAG_KEYS};
use crate::net_const;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct LuaSchemaViolation {
    pub method: String,
    pub field_path: String,
    pub reason: String,
}

fn fail(
    errs: &mut Vec<LuaSchemaViolation>,
    method: &str,
    path: impl Into<String>,
    reason: impl Into<String>,
) {
    errs.push(LuaSchemaViolation {
        method: method.to_owned(),
        field_path: path.into(),
        reason: reason.into(),
    });
}

#[inline]
fn is_lua_table(val: &Value) -> bool {
    matches!(val, Value::Object(_) | Value::Array { .. })
}

#[inline]
fn as_bool(val: &Value) -> Option<bool> {
    if let Value::Bool(b) = val {
        Some(*b)
    } else {
        None
    }
}

#[inline]
fn as_f64(val: &Value) -> Option<f64> {
    match val {
        Value::Int(n) => Some(f64::from(*n)),
        Value::Double(f) if f.is_finite() => Some(*f),
        _ => None,
    }
}

#[inline]
fn is_lua_tonumber_compatible(val: &Value) -> bool {
    as_f64(val).is_some()
        || val
            .as_str()
            .is_some_and(|s| !s.trim().is_empty() && s.trim().parse::<f64>().is_ok())
}

#[inline]
fn as_dense_array(val: &Value) -> Option<&[Value]> {
    match val {
        Value::Array { dense, assoc } if assoc.is_empty() => Some(dense.as_slice()),
        _ => None,
    }
}

#[inline]
fn as_object(val: &Value) -> Option<&Amf3Object> {
    if let Value::Object(obj) = val {
        Some(obj)
    } else {
        None
    }
}

pub fn validate_response_for_method(
    method: &str,
    request_args: &[Value],
    resp: &S2cEnvelope,
    require_main_town_bypass: bool,
) -> Result<(), Vec<LuaSchemaViolation>> {
    let mut errs = Vec::new();
    if resp.err != "ok" {
        fail(
            &mut errs,
            method,
            "envelope.err",
            format!("Network.lua requires err == 'ok', got '{}'", resp.err),
        );
    }
    if resp.callback_name.as_deref().unwrap_or("").is_empty() {
        fail(
            &mut errs,
            method,
            "envelope.callback.callbackName",
            "callback.callbackName must be non-empty",
        );
    }
    if resp.time.unwrap_or(0) <= 0 {
        fail(
            &mut errs,
            method,
            "envelope.time",
            "TimeManager.lua requires positive Unix timestamp in seconds",
        );
    }
    if resp.token.as_deref().unwrap_or("").is_empty() {
        fail(
            &mut errs,
            method,
            "envelope.token",
            "Network.lua requires non-empty string session token",
        );
    }

    let ret = &resp.ret;
    match method {
        net_const::CS_USER_LOGIN | "barrage.enterRoom" => {
            if matches!(ret, Value::Null | Value::Undefined) {
                fail(&mut errs, method, "ret", "expects non-nil acknowledgement");
            }
        }
        net_const::CS_GET_USER_BEFRO_LOGIN => {
            if !is_lua_table(ret) {
                fail(
                    &mut errs,
                    method,
                    "ret",
                    "LoginProxy:onGetUserBeforLogin requires Lua table",
                );
            } else if let Some(obj) = as_object(ret) {
                if let Some(uid_val) = obj.get("uid") {
                    if uid_val.as_i64().is_none() {
                        fail(
                            &mut errs,
                            method,
                            "ret.uid",
                            "existing role `ret.uid` must be numeric",
                        );
                    }
                    if !matches!(obj.get("utid").and_then(Value::as_i64), Some(1 | 2)) {
                        fail(
                            &mut errs,
                            method,
                            "ret.utid",
                            "existing role `ret.utid` must be 1 or 2",
                        );
                    }
                }
            } else if as_dense_array(ret).is_some_and(|a| !a.is_empty()) {
                fail(
                    &mut errs,
                    method,
                    "ret",
                    "non-empty 1-based array in getUserBeforLogin has `ret.uid == nil`",
                );
            }
        }
        net_const::CS_USER_GET_RANDOM_NAME => match as_dense_array(ret) {
            Some(items) if !items.is_empty() => {
                for (idx, item) in items.iter().enumerate() {
                    if item
                        .get_field("name")
                        .and_then(Value::as_str)
                        .is_none_or(str::is_empty)
                    {
                        fail(
                            &mut errs,
                            method,
                            format!("ret[{}].name", idx + 1),
                            "each element must have non-empty string `name`",
                        );
                    }
                }
            }
            _ => fail(
                &mut errs,
                method,
                "ret",
                "CreateUserScene expects non-empty 1-based AMF3 Array of `{ name }`",
            ),
        },
        net_const::CS_USER_CREATEUSER | net_const::CS_USER_USERLOGIN
            if ret.as_str() != Some("ok") =>
        {
            fail(
                &mut errs,
                method,
                "ret",
                "requires literal string `ret == 'ok'`",
            );
        }
        net_const::CS_USER_CREATEUSER | net_const::CS_USER_USERLOGIN => {}
        net_const::CS_GET_USER => validate_get_user(method, ret, &mut errs),
        net_const::CS_OPENSWITCH_GETSWITCH => {
            if !is_lua_table(ret) {
                fail(
                    &mut errs,
                    method,
                    "ret",
                    "OpenSwitchData:parseData expects Lua table",
                );
            }
            if let Some(arr) = as_dense_array(ret) {
                for (i, item) in arr.iter().enumerate() {
                    if item.as_i64().is_none() {
                        fail(
                            &mut errs,
                            method,
                            format!("ret[{}]", i + 1),
                            "switch node ID must be an integer",
                        );
                    }
                }
            }
        }
        net_const::CS_USER_GET_VA_CONFIG => {
            if !is_lua_table(ret) {
                fail(
                    &mut errs,
                    method,
                    "ret",
                    "ConfigData:parseData expects a string-keyed Lua table",
                );
            } else if require_main_town_bypass
                && !matches!(
                    ret.get_field("guide_id").and_then(Value::as_i64),
                    Some(240 | 360)
                )
            {
                fail(
                    &mut errs,
                    method,
                    "ret.guide_id",
                    "MainTown direct entry requires guide_id == 240 or 360",
                );
            }
        }
        net_const::CS_FORMATION_GET => match ret.get_field("formation") {
            Some(Value::Object(m))
                if m.iter().next().is_some()
                    && m.iter().all(|(_, v)| v.as_i64().is_some_and(|hid| hid > 0)) => {}
            Some(Value::Array { dense, assoc })
                if assoc.is_empty()
                    && !dense.is_empty()
                    && dense.len() <= 6
                    && dense.iter().all(|v| v.as_i64().is_some()) => {}
            _ => fail(
                &mut errs,
                method,
                "ret.formation",
                "FormationData:parseData requires non-empty `ret.formation`",
            ),
        },
        net_const::CS_ALL_ACTIVITY_GETACTIVITYINFO
        | "halidom.getInfo"
        | net_const::CS_REWARD_GETREWARDLIST
        | net_const::CS_CHAT_WORLD_GET
        | net_const::CS_CHAT_GUILD_GET
        | "barrage.getBarrageRecord"
            if !is_lua_table(ret) =>
        {
            fail(
                &mut errs,
                method,
                "ret",
                "requires a non-nil Lua table/array",
            );
        }
        net_const::CS_ALL_ACTIVITY_GETACTIVITYINFO
        | "halidom.getInfo"
        | net_const::CS_REWARD_GETREWARDLIST
        | net_const::CS_CHAT_WORLD_GET
        | net_const::CS_CHAT_GUILD_GET
        | "barrage.getBarrageRecord" => {}
        net_const::CS_GET_BAG_DATA => {
            if request_args.len() != 1 || !is_lua_table(&request_args[0]) {
                fail(
                    &mut errs,
                    method,
                    "request.args",
                    "BagData:getParam sends `{ {} }`",
                );
            }
            validate_bag_info(method, ret, &mut errs);
        }
        net_const::CS_FORMATION_GET_POSITION_INFO => validate_position_info(method, ret, &mut errs),
        net_const::CS_COPY_LIST => {
            if request_args.first().and_then(Value::as_i64).is_none() {
                fail(
                    &mut errs,
                    method,
                    "request.args[1]",
                    "CopyData requests `copy.getList` with `[ 1 ]`",
                );
            }
            if ret
                .get_field("fresherRewardIndex")
                .and_then(Value::as_i64)
                .is_none()
            {
                fail(
                    &mut errs,
                    method,
                    "ret.fresherRewardIndex",
                    "CopyData requires numeric `fresherRewardIndex`",
                );
            }
            if !ret.get_field("copyData").is_some_and(is_lua_table) {
                fail(
                    &mut errs,
                    method,
                    "ret.copyData",
                    "CopyData:parseData expects table `ret.copyData`",
                );
            }
        }
        net_const::CS_COPY_CHAPTERINFO => {
            let chap = request_args.first().and_then(Value::as_i64).unwrap_or(1001);
            match ret.get_field("va_copy") {
                Some(vc) if is_lua_table(vc) => {
                    if chap == 1001 && require_main_town_bypass {
                        let stars = vc
                            .get_field("100101")
                            .and_then(|s| s.get_field("normal_star"))
                            .and_then(Value::as_i64)
                            .unwrap_or(0);
                        if stars < 1 {
                            fail(
                                &mut errs,
                                method,
                                "ret.va_copy['100101'].normal_star",
                                "normal_star must be >= 1 to enter MainTown",
                            );
                        }
                    }
                }
                _ => fail(
                    &mut errs,
                    method,
                    "ret.va_copy",
                    "CopyInfoDataController expects `ret.va_copy` map",
                ),
            }
        }
        net_const::CS_SMALLGAME_GETINFO => match ret.get_field("adopt_list") {
            Some(al) if is_lua_table(al) => {
                if require_main_town_bypass && al.get_field("1").and_then(Value::as_i64) != Some(1)
                {
                    fail(
                        &mut errs,
                        method,
                        "ret.adopt_list['1']",
                        "adopt_list['1']=1 prevents EnterViewProxy hijack",
                    );
                }
            }
            _ => fail(
                &mut errs,
                method,
                "ret.adopt_list",
                "`adopt_list` must be a non-nil table",
            ),
        },
        "barrage.get" => {
            if ret.get_field("is_open").and_then(as_bool).is_none() {
                fail(
                    &mut errs,
                    method,
                    "ret.is_open",
                    "BarrageProxy:onGetState reads boolean `ret['is_open']`",
                );
            }
            if ret.get_field("send_time").and_then(Value::as_i64).is_none() {
                fail(
                    &mut errs,
                    method,
                    "ret.send_time",
                    "BarrageProxy:onGetState reads numeric `ret['send_time']`",
                );
            }
        }
        net_const::CS_COPY_ATTACK => {
            if ret.get_field("brid").and_then(Value::as_i64).unwrap_or(0) <= 0 {
                fail(
                    &mut errs,
                    method,
                    "ret.brid",
                    "FightProxy:parseBattleInfo requires positive integer `brid`",
                );
            }
            match ret.get_field("drop") {
                Some(d) if is_lua_table(d) => {
                    if d.get_field("copper").and_then(Value::as_i64).is_none() {
                        fail(
                            &mut errs,
                            method,
                            "ret.drop.copper",
                            "CopyProxy:groupDrops reads numeric `data.copper`",
                        );
                    }
                    if !d.get_field("item").is_some_and(is_lua_table) {
                        fail(
                            &mut errs,
                            method,
                            "ret.drop.item",
                            "CopyProxy:groupDrops iterates `pairs(data.item)`",
                        );
                    }
                }
                _ => fail(
                    &mut errs,
                    method,
                    "ret.drop",
                    "CopyFightProxy requires `ret['drop']` table",
                ),
            }
            match ret
                .get_field("battleInfo")
                .and_then(|bi| bi.get_field("arrTeam1"))
                .and_then(|t1| {
                    as_dense_array(t1)
                        .and_then(|a| a.first())
                        .or_else(|| t1.get_field("1"))
                })
                .and_then(|w1| w1.get_field("arrHero"))
                .and_then(as_object)
            {
                Some(heroes) if heroes.iter().next().is_some() => {
                    for (slot_k, unit) in heroes.iter() {
                        let ok = unit
                            .get_field("arrSkill")
                            .and_then(as_dense_array)
                            .is_some_and(|skills| {
                                skills.len() >= 2
                                    && skills.iter().all(|sk| {
                                        as_dense_array(sk)
                                            .and_then(|p| p.first())
                                            .and_then(Value::as_i64)
                                            .is_some_and(|sid| sid > 0)
                                    })
                            });
                        if !ok {
                            fail(
                                &mut errs,
                                method,
                                format!(
                                    "ret.battleInfo.arrTeam1['1'].arrHero['{slot_k}'].arrSkill"
                                ),
                                "requires positive skill IDs",
                            );
                        }
                    }
                }
                _ => fail(
                    &mut errs,
                    method,
                    "ret.battleInfo.arrTeam1['1'].arrHero",
                    "requires non-empty `arrHero` map",
                ),
            }
            match ret.get_field("userInfo") {
                Some(Value::Object(m)) if m.get("1").is_some() && m.get("2").is_some() => {}
                Some(Value::Array { dense, assoc }) if assoc.is_empty() && dense.len() >= 2 => {}
                _ => fail(
                    &mut errs,
                    method,
                    "ret.userInfo",
                    "requires `userInfo` table with keys '1' & '2'",
                ),
            }
        }
        net_const::CS_COPY_PASS => {
            if ret
                .get_field("battle_result")
                .and_then(Value::as_i64)
                .is_none()
            {
                fail(
                    &mut errs,
                    method,
                    "ret.battle_result",
                    "CopyProxy:fightEnd checks `tonumber(ret.battle_result)`",
                );
            }
            if !ret.get_field("drop").is_some_and(is_lua_table) {
                fail(
                    &mut errs,
                    method,
                    "ret.drop",
                    "CopyProxy:fightEnd passes `ret['drop']` to `groupDrops`",
                );
            }
        }
        net_const::CS_ACTIVITY_STAR_CODE_OPEN_GETINFO => {
            if !is_lua_table(ret) {
                fail(
                    &mut errs,
                    method,
                    "ret",
                    "ActStarCodeData:parseData requires table",
                );
            } else if let Some(obj) = as_object(ret) {
                for (k, v) in obj.iter() {
                    if as_bool(v).is_none() {
                        fail(
                            &mut errs,
                            method,
                            format!("ret['{k}']"),
                            "ActStarCodeData expects boolean flag",
                        );
                    }
                }
            }
        }
        net_const::CS_ACTIVITY_STAR_CODE_OPEN_RECEIVE => {
            match ret.get_field("reward").and_then(as_dense_array) {
                Some(arr) if !arr.is_empty() => {
                    for (idx, item) in arr.iter().enumerate() {
                        match as_dense_array(item) {
                            Some(tr) if tr.len() == 3 => {
                                let (ptype, tid, qty) = (
                                    tr[0].as_i64().unwrap_or(0),
                                    tr[1].as_i64().unwrap_or(0),
                                    tr[2].as_i64().unwrap_or(0),
                                );
                                if ptype <= 0 || qty <= 0 || (ptype == 4 && tid <= 0) {
                                    fail(
                                        &mut errs,
                                        method,
                                        format!("ret.reward[{}]", idx + 1),
                                        "invalid `[priceType, id, num]` triplet",
                                    );
                                }
                            }
                            _ => fail(
                                &mut errs,
                                method,
                                format!("ret.reward[{}]", idx + 1),
                                "expects 3-element `[type, id, num]` array",
                            ),
                        }
                    }
                }
                _ => fail(
                    &mut errs,
                    method,
                    "ret.reward",
                    "ActStar gift claim must return non-empty `reward` triplet array",
                ),
            }
        }
        _ => {}
    }

    if errs.is_empty() {
        Ok(())
    } else {
        Err(errs)
    }
}

fn validate_get_user(method: &str, ret: &Value, errs: &mut Vec<LuaSchemaViolation>) {
    let Some(map) = as_object(ret) else {
        return fail(
            errs,
            method,
            "ret",
            "UserData:parseData requires string-keyed AMF3 Object map",
        );
    };
    for k in [
        "uid",
        "utid",
        "level",
        "vip",
        "exp",
        "gold",
        "gold_bind",
        "gold_recharge_accum_all",
        "execution",
        "execution_time",
        "buy_execution_accum",
        "buy_execution_time",
        "energy",
        "energy_time",
        "server_id",
        "destiny",
        "fc",
        "fight_force_max",
    ] {
        if map.get(k).and_then(as_f64).is_none() {
            fail(
                errs,
                method,
                format!("ret.{k}"),
                format!("UserData:parseData requires numeric `{k}`"),
            );
        }
    }
    if !matches!(map.get("utid").and_then(Value::as_i64), Some(1 | 2)) {
        fail(
            errs,
            method,
            "ret.utid",
            "protagonist `utid` must be 1 or 2",
        );
    }
    if !map.get("copper").is_some_and(is_lua_tonumber_compatible) {
        fail(
            errs,
            method,
            "ret.copper",
            "`copper` must be number or numeric string",
        );
    }
    if map
        .get("uname")
        .and_then(Value::as_str)
        .is_none_or(str::is_empty)
    {
        fail(
            errs,
            method,
            "ret.uname",
            "requires non-empty string `uname`",
        );
    }
    if !map
        .get("pid")
        .is_some_and(|v| v.as_str().is_some() || v.as_i64().is_some())
    {
        fail(errs, method, "ret.pid", "requires `pid`");
    }
    if !map
        .get("server_open_time")
        .and_then(Value::as_str)
        .is_some_and(|s| s.len() == 14 && s.bytes().all(|b| b.is_ascii_digit()))
    {
        fail(
            errs,
            method,
            "ret.server_open_time",
            "MUST be 14-digit 'YYYYMMDDHHMMSS' string",
        );
    }
    for k in ["dress_info", "dress_expire", "dress_hero_info", "va_avatar"] {
        if !map.get(k).is_some_and(is_lua_table) {
            fail(
                errs,
                method,
                format!("ret.{k}"),
                format!("UserData requires table `{k}`"),
            );
        }
    }
}

fn validate_bag_info(method: &str, ret: &Value, errs: &mut Vec<LuaSchemaViolation>) {
    let Some(map) = as_object(ret) else {
        return fail(
            errs,
            method,
            "ret",
            "BagData:parseData requires string-keyed AMF3 Object map",
        );
    };
    if !map.get("daily_use").is_some_and(is_lua_table) {
        fail(
            errs,
            method,
            "ret.daily_use",
            "BagData requires `daily_use` table",
        );
    }
    match map.get("gridStart").and_then(as_object) {
        Some(gs) => {
            for &(key, _) in &BAG_GRID_START_DEFAULTS[..9] {
                if gs.get(key).and_then(Value::as_i64).is_none() {
                    fail(
                        errs,
                        method,
                        format!("ret.gridStart.{key}"),
                        "missing required gridStart key",
                    );
                }
            }
        }
        None => fail(errs, method, "ret.gridStart", "missing `gridStart`"),
    }
    if map.get("gridMaxNum").and_then(as_object).is_none() {
        fail(errs, method, "ret.gridMaxNum", "missing `gridMaxNum`");
    }
    match map.get("gridOpenTimes").and_then(as_object) {
        Some(go) => {
            for &(key, _) in &BAG_GRID_OPEN_TIMES_DEFAULTS[..4] {
                if go.get(key).and_then(Value::as_i64).is_none() {
                    fail(
                        errs,
                        method,
                        format!("ret.gridOpenTimes.{key}"),
                        "missing required gridOpenTimes key",
                    );
                }
            }
        }
        None => fail(errs, method, "ret.gridOpenTimes", "missing `gridOpenTimes`"),
    }
    for &sub in BAG_SUBBAG_KEYS {
        if !map.get(sub).is_some_and(is_lua_table) {
            fail(
                errs,
                method,
                format!("ret.{sub}"),
                format!("BagData expects sub-bag table `{sub}`"),
            );
        }
    }
}

fn validate_position_info(method: &str, ret: &Value, errs: &mut Vec<LuaSchemaViolation>) {
    let Some(map) = as_object(ret) else {
        return fail(
            errs,
            method,
            "ret",
            "HeroFormationData:parseData requires string-keyed AMF3 Object map",
        );
    };
    let major_hid = match map.get("position") {
        Some(Value::Object(pm))
            if pm.iter().next().is_some()
                && pm
                    .iter()
                    .all(|(_, v)| v.as_i64().is_some_and(|hid| hid > 0)) =>
        {
            pm.get("1").and_then(Value::as_i64).unwrap_or(0)
        }
        Some(Value::Array { dense: pos, assoc })
            if assoc.is_empty()
                && !pos.is_empty()
                && pos.len() <= 6
                && pos.iter().all(|v| v.as_i64().is_some()) =>
        {
            pos[0].as_i64().unwrap_or(0)
        }
        _ => {
            fail(
                errs,
                method,
                "ret.position",
                "requires non-empty occupied `position` map or array",
            );
            0
        }
    };
    match map.get("allHeros").and_then(as_object) {
        Some(heros) if heros.iter().next().is_some() => {
            if major_hid > 0 && heros.get(&major_hid.to_string()).is_none() {
                fail(
                    errs,
                    method,
                    format!("ret.allHeros['{major_hid}']"),
                    "deployed hid missing in `allHeros`",
                );
            }
            for (hid_key, hero_val) in heros.iter() {
                let Some(hm) = as_object(hero_val) else {
                    fail(
                        errs,
                        method,
                        format!("ret.allHeros['{hid_key}']"),
                        "hero entry must be an AMF3 Object map",
                    );
                    continue;
                };
                if !hm.get("va_fail_reward").is_some_and(is_lua_table) {
                    fail(
                        errs,
                        method,
                        format!("ret.allHeros['{hid_key}'].va_fail_reward"),
                        "missing `va_fail_reward` table",
                    );
                }
                for req_num in ["hid", "htid", "level", "evolve_level"] {
                    if hm.get(req_num).and_then(Value::as_i64).is_none() {
                        fail(
                            errs,
                            method,
                            format!("ret.allHeros['{hid_key}'].{req_num}"),
                            format!("requires integer `{req_num}`"),
                        );
                    }
                }
            }
        }
        _ => fail(
            errs,
            method,
            "ret.allHeros",
            "requires non-empty string-keyed `allHeros` map",
        ),
    }
    if !map.get("bingfu").is_some_and(is_lua_table) {
        fail(errs, method, "ret.bingfu", "missing `bingfu` table");
    }
    for slot_arr in ["arming", "spirit", "yanWu", "brochure", "soulSkill"] {
        if map
            .get(slot_arr)
            .and_then(as_dense_array)
            .is_none_or(|a| a.len() != 6)
        {
            fail(
                errs,
                method,
                format!("ret.{slot_arr}"),
                format!("requires 6-formation-slot array `{slot_arr}`"),
            );
        }
    }
    let fb_ok = map
        .get("formationBook")
        .and_then(as_object)
        .is_some_and(|fb| {
            fb.get("cur_use").and_then(Value::as_i64).is_some()
                && fb.get("lv_info").is_some_and(is_lua_table)
        });
    if !fb_ok {
        fail(
            errs,
            method,
            "ret.formationBook",
            "FormationBookInfo requires `{ cur_use:int, lv_info:table, reset_num:int }`",
        );
    }
}
