//! Layers 1 & 2 of the Comprehensive Testing Strategy:
//! 1. AMF3 / Lua 5.1 wire-compatibility linter unit tests (`assert_amf3_lua_compatible`).
//! 2. RPC Response Snapshot Suite across all 8 core RPC domains
//!    (bootstrap, event_pay, combat, forge, gear, hero, pvp, economy)
//!    asserting exact keys & AMF3 value types to catch implicit schema drift.
//! 3. RPC Coverage Matrix cross-checking active C2S opcodes in `gserver-rpc-catalog`
//!    (`ALL_NET_CONSTS` + `ALL_TM_NET_CONSTS`) against live `ServerWorld` / `gserver-events`
//!    handlers, plus negative-path (invalid/negative/empty args) zero-panic & zero-mutation checks.
//! 4. Cross-Variant (`vnsg2` Mainline vs `tm` Time Machine) parity & alias-consistency suite.

use std::collections::BTreeSet;

use crate::common::{
    assert_amf3_lua_compatible, direct_cfg, find_bag_entry_by_tid, parse_copper, DirectWorldClient,
    TempDirGuard, ValExt, LUA_EXACT_INT_MAX,
};
use gserver_protocol::{amf3, Amf3Object, Value};
use gserver_rpc_catalog::{net_const::tm::ALL_TM_NET_CONSTS, RpcDirection, ALL_NET_CONSTS};

const BASE_TS: u64 = 1_797_060_000;

/// Coarse AMF3 wire type used by the RPC Response Snapshot Suite to lock schemas
/// against implicit type drift (e.g. Int accidentally turned into String or Null).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Amf3Kind {
    Int,
    Double,
    /// Either AMF3 Int (29-bit signed) or Double (IEEE-754 f64) — both decode to Lua `number`.
    Number,
    String,
    Bool,
    Array,
    Object,
    /// Either AMF3 Object or Array — both decode to Lua `table` (empty PHP arrays serialize as `Array`).
    Table,
    Bytes,
}

impl Amf3Kind {
    fn matches(self, v: &Value) -> bool {
        match self {
            Self::Int => matches!(v, Value::Int(_)),
            Self::Double => matches!(v, Value::Double(_)),
            Self::Number => matches!(v, Value::Int(_) | Value::Double(_)),
            Self::String => matches!(v, Value::String(_)),
            Self::Bool => matches!(v, Value::Bool(_)),
            Self::Array => matches!(v, Value::Array { .. }),
            Self::Object => matches!(v, Value::Object(_)),
            Self::Table => matches!(v, Value::Object(_) | Value::Array { .. }),
            Self::Bytes => matches!(v, Value::ByteArray(_) | Value::ByteString(_)),
        }
    }

    fn actual(v: &Value) -> &'static str {
        match v {
            Value::Undefined => "Undefined",
            Value::Null => "Null",
            Value::Bool(_) => "Bool",
            Value::Int(_) => "Int",
            Value::Double(_) => "Double",
            Value::String(_) => "String",
            Value::ByteString(_) => "ByteString",
            Value::XmlDoc(_) => "XmlDoc",
            Value::Date(_) => "Date",
            Value::Array { .. } => "Array",
            Value::Object(_) => "Object",
            Value::Xml(_) => "Xml",
            Value::ByteArray(_) => "ByteArray",
        }
    }
}

/// Asserts that `val` is an `Object` containing every `(key, Amf3Kind)` pair in `schema`,
/// and (when `exact_keys` is true) no unexpected extra keys.
fn assert_object_schema(method: &str, val: &Value, schema: &[(&str, Amf3Kind)], exact_keys: bool) {
    assert_amf3_lua_compatible(val, method);
    // Verify lossless AMF3 wire round-trip on every golden snapshot.
    let encoded = amf3::encode(val).unwrap_or_else(|e| panic!("{method}: amf3 encode failed: {e}"));
    let (decoded, consumed) =
        amf3::decode(&encoded).unwrap_or_else(|e| panic!("{method}: amf3 decode failed: {e}"));
    assert_eq!(
        consumed,
        encoded.len(),
        "{method}: trailing bytes after AMF3 decode"
    );
    assert_amf3_lua_compatible(&decoded, &format!("{method}(roundtrip)"));

    let Value::Object(obj) = val else {
        panic!(
            "{method}: expected AMF3 Object, got {}",
            Amf3Kind::actual(val)
        );
    };

    for &(key, expected_kind) in schema {
        let field = obj
            .get(key)
            .unwrap_or_else(|| panic!("{method}: missing required schema key {key:?}"));
        assert!(
            expected_kind.matches(field),
            "{method}.{key}: expected AMF3 {expected_kind:?}, got {} ({field:?})",
            Amf3Kind::actual(field)
        );
    }

    if exact_keys {
        let expected: BTreeSet<&str> = schema.iter().map(|(k, _)| *k).collect();
        let actual: BTreeSet<&str> = obj.iter().map(|(k, _)| k).collect();
        assert_eq!(
            actual, expected,
            "{method}: exact key set drifted (left=actual, right=expected)"
        );
    }
}

fn assert_value_kind(method: &str, val: &Value, expected_kind: Amf3Kind) {
    assert_amf3_lua_compatible(val, method);
    assert!(
        expected_kind.matches(val),
        "{method}: expected AMF3 {expected_kind:?}, got {} ({val:?})",
        Amf3Kind::actual(val)
    );
}

// ============================================================================
// Layer 1: Unit tests for `assert_amf3_lua_compatible`
// ============================================================================

#[test]
fn amf3_lua_compat_accepts_valid_payloads() {
    let valid = Value::map([
        ("uid", Value::Int(10001)),
        ("big_exact", Value::Double(LUA_EXACT_INT_MAX)),
        ("huge_str", Value::String("9007199254740993".into())),
        ("flag", Value::Bool(true)),
        ("cart", Value::Null), // allowlisted optional key
        (
            "items",
            Value::dense_array(vec![Value::Int(1), Value::Int(2), Value::Int(3)]),
        ),
        ("nested", Value::map([("k", Value::String("v".into()))])),
    ]);
    assert_amf3_lua_compatible(&valid, "valid_payload");
    assert_amf3_lua_compatible(&Value::Null, "bare_ack");
}

#[test]
#[should_panic(expected = "non-finite float")]
fn amf3_lua_compat_rejects_nan() {
    let bad = Value::map([("x", Value::Double(f64::NAN))]);
    assert_amf3_lua_compatible(&bad, "nan_case");
}

#[test]
#[should_panic(expected = "non-finite float")]
fn amf3_lua_compat_rejects_infinity() {
    let bad = Value::map([("x", Value::Double(f64::INFINITY))]);
    assert_amf3_lua_compatible(&bad, "inf_case");
}

#[test]
#[should_panic(expected = "exceeds exact f64 integer range")]
fn amf3_lua_compat_rejects_double_above_2_pow_53() {
    let bad = Value::map([("copper", Value::Double(LUA_EXACT_INT_MAX * 2.0))]);
    assert_amf3_lua_compatible(&bad, "huge_num");
}

#[test]
#[should_panic(expected = "unexpected Null")]
fn amf3_lua_compat_rejects_unexpected_null_in_map() {
    let bad = Value::map([("gold_num", Value::Null)]);
    assert_amf3_lua_compatible(&bad, "null_map_val");
}

#[test]
#[should_panic(expected = "hole (Null/Undefined) in dense array")]
fn amf3_lua_compat_rejects_hole_in_dense_array() {
    let bad = Value::dense_array(vec![Value::Int(1), Value::Null, Value::Int(3)]);
    assert_amf3_lua_compatible(&bad, "dense_hole");
}

#[test]
#[should_panic(expected = "collides with 1-based dense range")]
fn amf3_lua_compat_rejects_zero_based_assoc_index() {
    let bad = Value::Array {
        dense: vec![Value::Int(10)],
        assoc: vec![("0".into(), Value::Int(99))],
    };
    assert_amf3_lua_compatible(&bad, "zero_based_arr");
}

#[test]
#[should_panic(expected = "duplicate key")]
fn amf3_lua_compat_rejects_duplicate_object_keys() {
    let mut obj = Amf3Object::anonymous_dynamic();
    obj.dynamic_members.push(("uid".into(), Value::Int(1)));
    obj.dynamic_members.push(("uid".into(), Value::Int(2)));
    assert_amf3_lua_compatible(&Value::Object(obj), "dup_keys");
}

// ============================================================================
// Layer 2A: RPC Response Snapshot Suite (8 Core Domains)
// ============================================================================

#[test]
fn amf3_golden_rpc_response_snapshot_suite_all_8_domains() {
    let dir = TempDirGuard::new("amf3_snapshot_suite");
    let cfg = direct_cfg(dir.path.clone());
    let mut c = DirectWorldClient::open(cfg);
    let ts = BASE_TS;
    let _uid = c.login_new("snap_pid_001", "SnapshotHero", ts);

    // ------------------------------------------------------------------
    // 1. BOOTSTRAP domain
    // ------------------------------------------------------------------
    let user = c.ok("user.getUser", vargs![], ts + 1);
    assert_object_schema(
        "user.getUser",
        &user,
        &[
            ("uid", Amf3Kind::Number),
            ("uname", Amf3Kind::String),
            ("utid", Amf3Kind::Int),
            ("level", Amf3Kind::Int),
            ("vip", Amf3Kind::Int),
            ("vip_exp", Amf3Kind::Number),
            ("gold_num", Amf3Kind::Number),
            ("copper", Amf3Kind::Number),
            ("execution", Amf3Kind::Int),
            ("energy", Amf3Kind::Int),
            ("create_time", Amf3Kind::Double),
            ("country", Amf3Kind::Int),
        ],
        false,
    );

    let va_cfg = c.ok("user.getVaConfig", vargs![], ts + 2);
    assert_object_schema(
        "user.getVaConfig",
        &va_cfg,
        &[
            ("guide_id", Amf3Kind::Int),
            ("guide_once_ids", Amf3Kind::Array),
            ("is_first_fighten", Amf3Kind::Bool),
            ("last_daily_reset_day", Amf3Kind::Int),
            ("opened_copy_chapters", Amf3Kind::Array),
        ],
        true,
    );

    let bag = c.ok("bag.bagInfo", vec![Value::empty_array()], ts + 3);
    assert_object_schema(
        "bag.bagInfo",
        &bag,
        &[
            ("arm", Amf3Kind::Table),
            ("armFrag", Amf3Kind::Table),
            ("heroFrag", Amf3Kind::Table),
            ("item", Amf3Kind::Table),
            ("treasure", Amf3Kind::Table),
            ("gridMaxNum", Amf3Kind::Object),
            ("gridOpenTimes", Amf3Kind::Object),
        ],
        false,
    );

    let formation = c.ok("formation.get", vargs![], ts + 4);
    assert_object_schema(
        "formation.get",
        &formation,
        &[
            ("formation", Amf3Kind::Object),
            ("grid_formation", Amf3Kind::Object),
        ],
        true,
    );

    let switches = c.ok("switchfunc.getSwitch", vargs![], ts + 5);
    assert_value_kind("switchfunc.getSwitch", &switches, Amf3Kind::Array);

    let copy_list = c.ok("copy.getList", vargs![1], ts + 6);
    assert_object_schema(
        "copy.getList",
        &copy_list,
        &[
            ("copyData", Amf3Kind::Object),
            ("fresherRewardIndex", Amf3Kind::Int),
        ],
        true,
    );

    let copy_1001 = c.ok("copy.getCopy", vargs![1001], ts + 7);
    assert_object_schema(
        "copy.getCopy",
        &copy_1001,
        &[
            ("chapter_id", Amf3Kind::Int),
            ("prize", Amf3Kind::Int),
            ("prized_num", Amf3Kind::Int),
            ("score", Amf3Kind::Int),
            ("va_copy", Amf3Kind::Object),
            ("va_copy_info", Amf3Kind::Table),
        ],
        true,
    );

    let rewards = c.ok("reward.getRewardList", vargs![0, 0], ts + 8);
    assert_value_kind("reward.getRewardList", &rewards, Amf3Kind::Array);

    let mails = c.ok("mail.getMailBoxList", vargs![], ts + 9);
    assert_value_kind("mail.getMailBoxList", &mails, Amf3Kind::Array);

    let friend = c.ok("friend.getFriendInfo", vargs![], ts + 10);
    assert_object_schema(
        "friend.getFriendInfo",
        &friend,
        &[
            ("blackList", Amf3Kind::Array),
            ("friendList", Amf3Kind::Array),
            ("todayPresentUids", Amf3Kind::Array),
            ("todayReceiveTimes", Amf3Kind::Int),
        ],
        true,
    );

    // ------------------------------------------------------------------
    // 2. EVENT_PAY domain
    // ------------------------------------------------------------------
    let act_conf = c.ok("activity.getActivityConf", vargs![], ts + 11);
    assert_object_schema(
        "activity.getActivityConf",
        &act_conf,
        &[("arrData", Amf3Kind::Object)],
        false,
    );

    let all_act = c.ok("allActivity.getActivityInfo", vargs![], ts + 12);
    assert_object_schema(
        "allActivity.getActivityInfo",
        &all_act,
        &[
            ("activity_consume", Amf3Kind::Object),
            ("activity_groupon", Amf3Kind::Table),
            ("activity_login_reward", Amf3Kind::Object),
            ("activity_month_fund", Amf3Kind::Object),
            ("activity_recharge", Amf3Kind::Object),
        ],
        false,
    );

    let vip_gift = c.ok("user.getVipGiftInfo", vargs![], ts + 13);
    assert_value_kind("user.getVipGiftInfo", &vip_gift, Amf3Kind::Table);

    let pay_ret = c.ok("pay.instantBuy", vargs!["00", 1, 0, 0], ts + 14);
    assert_object_schema(
        "pay.instantBuy",
        &pay_ret,
        &[
            ("buy_type", Amf3Kind::Int),
            ("gold_recharge_accum_all", Amf3Kind::Number),
            ("item_id", Amf3Kind::Int),
            ("pay_id", Amf3Kind::Int),
            ("pay_type", Amf3Kind::String),
            ("ret", Amf3Kind::String),
            ("reward", Amf3Kind::Array),
            ("show_gain_popup", Amf3Kind::Bool),
            ("vip", Amf3Kind::Int),
            ("vip_exp", Amf3Kind::Number),
            ("vip_exp_added", Amf3Kind::Number),
        ],
        true,
    );

    // ------------------------------------------------------------------
    // 3. COMBAT domain
    // ------------------------------------------------------------------
    let atk = c.ok("copy.attack", vargs![1001, 100101], ts + 15);
    assert_object_schema(
        "copy.attack",
        &atk,
        &[
            ("appraisal", Amf3Kind::Int),
            ("arrSeed", Amf3Kind::Array),
            ("atkTurn", Amf3Kind::Int),
            ("battleInfo", Amf3Kind::Object),
            ("brid", Amf3Kind::Number),
            ("drop", Amf3Kind::Object),
            ("fightRet", Amf3Kind::Bytes),
            ("ret", Amf3Kind::String),
            ("userInfo", Amf3Kind::Object),
        ],
        true,
    );

    let pass = c.ok(
        "copy.pass",
        vargs![1001, 100101, Value::empty_array()],
        ts + 16,
    );
    assert_object_schema(
        "copy.pass",
        &pass,
        &[
            ("battle_result", Amf3Kind::Int),
            ("brid", Amf3Kind::Number),
            ("drop", Amf3Kind::Object),
            ("exp", Amf3Kind::Int),
            ("new_copy_or_base", Amf3Kind::Table),
            ("ret", Amf3Kind::String),
            ("reward", Amf3Kind::Object),
            ("score", Amf3Kind::Int),
            ("star", Amf3Kind::Int),
            ("star_fragment", Amf3Kind::Table),
            ("star_status", Amf3Kind::Int),
        ],
        true,
    );

    let sweep = c.ok("copy.sweep", vargs![1001, 100101, 2], ts + 17);
    assert_value_kind("copy.sweep", &sweep, Amf3Kind::Array);

    // ------------------------------------------------------------------
    // 4. GEAR & 5. FORGE domains
    // ------------------------------------------------------------------
    let compose_arm = c.ok("exchange.composeArm", vargs![3_113_001, 1], ts + 18);
    assert_value_kind("exchange.composeArm", &compose_arm, Amf3Kind::String);
    assert_eq!(compose_arm.as_str(), Some("ok"));

    let bag_now = c.ok("bag.bagInfo", vec![Value::empty_array()], ts + 19);
    let (wpn_gid, _) =
        find_bag_entry_by_tid(&bag_now, "arm", 112_001).expect("starter weapon 112_001");
    let (crafted_gid, _) =
        find_bag_entry_by_tid(&bag_now, "arm", 113_001).expect("crafted weapon 113_001");

    let add_arm = c.ok("formation.addArming", vargs![1, 1, wpn_gid], ts + 20);
    assert_object_schema(
        "formation.addArming",
        &add_arm,
        &[("ret", Amf3Kind::String), ("fight_force", Amf3Kind::Int)],
        true,
    );

    let auto_rf = c.ok("forge.autoReinforceArm", vargs![1], ts + 21);
    assert_value_kind("forge.autoReinforceArm", &auto_rf, Amf3Kind::Object);

    // Grant reinforce stones for `forge.upgradeArm` on crafted arming in bag.
    c.ok("chat.sendWorld", vargs!["/item 10201 20"], ts + 22);
    let upg_arm = c.ok("forge.upgradeArm", vargs![crafted_gid, 2], ts + 23);
    assert_object_schema(
        "forge.upgradeArm",
        &upg_arm,
        &[("reinforce_level", Amf3Kind::Int)],
        false,
    );

    let rm_arm = c.ok("formation.removeArming", vargs![1, 1], ts + 24);
    assert_object_schema(
        "formation.removeArming",
        &rm_arm,
        &[
            ("ret", Amf3Kind::String),
            ("gid", Amf3Kind::Int),
            ("fight_force", Amf3Kind::Int),
        ],
        true,
    );

    // ------------------------------------------------------------------
    // 6. HERO domain
    // ------------------------------------------------------------------
    let comp_hero = c.ok("exchange.composeHero", vargs![50_101, 1], ts + 25);
    assert_object_schema(
        "exchange.composeHero",
        &comp_hero,
        &[
            ("heroes", Amf3Kind::Object),
            ("hid", Amf3Kind::Number),
            ("hids", Amf3Kind::Array),
            ("htid", Amf3Kind::Int),
            ("ret", Amf3Kind::String),
        ],
        true,
    );
    let hid = comp_hero.i64("hid").expect("composed hid") as i32;

    let all_heroes = c.ok("hero.getAllHeroes", vargs![], ts + 26);
    assert_value_kind("hero.getAllHeroes", &all_heroes, Amf3Kind::Object);

    let lv_up = c.ok("hero.heroLevelUp", vargs![hid, 5], ts + 27);
    assert_object_schema(
        "hero.heroLevelUp",
        &lv_up,
        &[("level", Amf3Kind::Int)],
        false,
    );

    let lock_res = c.ok("hero.lock", vargs![hid], ts + 28);
    assert_value_kind("hero.lock", &lock_res, Amf3Kind::String);
    let unlock_res = c.ok("hero.unLock", vargs![hid], ts + 29);
    assert_value_kind("hero.unLock", &unlock_res, Amf3Kind::String);

    // ------------------------------------------------------------------
    // 7. PVP domain
    // ------------------------------------------------------------------
    let arena = c.ok("arena.enterArena", vargs![], ts + 30);
    assert_object_schema(
        "arena.enterArena",
        &arena,
        &[
            ("attack_num", Amf3Kind::Int),
            ("buy_num", Amf3Kind::Int),
            ("history_min_position", Amf3Kind::Int),
            ("is_have_challeged", Amf3Kind::Int),
            ("num_reward", Amf3Kind::Table),
            ("position", Amf3Kind::Int),
            ("res", Amf3Kind::Object),
            ("ret", Amf3Kind::String),
            ("reward_time", Amf3Kind::Double),
            ("win_num", Amf3Kind::Int),
        ],
        true,
    );

    let wa = c.ok("worldarena.getInfo", vargs![], ts + 31);
    assert_value_kind("worldarena.getInfo", &wa, Amf3Kind::Table);

    // ------------------------------------------------------------------
    // 8. ECONOMY domain
    // ------------------------------------------------------------------
    let shop = c.ok("shop.getInfo", vargs![1], ts + 32);
    assert_object_schema(
        "shop.getInfo",
        &shop,
        &[
            ("free_num", Amf3Kind::Int),
            ("free_refresh_num", Amf3Kind::Int),
            ("gold_refresh_num", Amf3Kind::Int),
            ("goods_key", Amf3Kind::String),
            ("goods_list", Amf3Kind::Object),
            ("last_free_num_time", Amf3Kind::Double),
            ("multi_tag", Amf3Kind::Int),
            ("normal_auto_buy_gold_limit", Amf3Kind::Int),
            ("open", Amf3Kind::Bool),
            ("open_time", Amf3Kind::Double),
            ("point", Amf3Kind::Int),
            ("refresh_cd", Amf3Kind::Double),
            ("refresh_free_num", Amf3Kind::Int),
            ("refresh_item_num", Amf3Kind::Int),
            ("refresh_num", Amf3Kind::Int),
            ("refresh_time", Amf3Kind::Double),
            ("va_normal_auto_buy", Amf3Kind::Table),
            ("va_quick_buy", Amf3Kind::Object),
            ("va_shop", Amf3Kind::Table),
        ],
        true,
    );

    let expand = c.ok("bag.openGridByGold", vargs![5, "arm"], ts + 33);
    assert_value_kind("bag.openGridByGold", &expand, Amf3Kind::String);
    assert_eq!(expand.as_str(), Some("ok"));

    let buy_copper = c.ok("user.buyCopper", vargs![2], ts + 34);
    assert_value_kind("user.buyCopper", &buy_copper, Amf3Kind::Array);

    let raffle = c.ok("raffle.getInfo", vargs![], ts + 35);
    assert_object_schema(
        "raffle.getInfo",
        &raffle,
        &[
            ("hot_raffle", Amf3Kind::Object),
            ("raffle", Amf3Kind::Object),
            ("red_raffle", Amf3Kind::Object),
        ],
        true,
    );
}

// ============================================================================
// Layer 2B: RPC Coverage Matrix (Catalog C2S <-> Live Handlers + Negative Paths)
// ============================================================================

#[test]
fn amf3_golden_rpc_coverage_matrix_and_negative_paths() {
    let dir = TempDirGuard::new("amf3_coverage_matrix");
    let cfg = direct_cfg(dir.path.clone());
    let mut c = DirectWorldClient::open(cfg);
    let ts = BASE_TS + 1_000;
    c.login_new("matrix_pid_001", "MatrixHero", ts);
    // Create TM profile so TM C2S opcodes exercise their real handlers rather than `tm_user_not_created`.
    c.ok("tmUser.createUser", vargs![102], ts + 5);

    // 1. Cross-check every active ClientToServer opcode in `ALL_NET_CONSTS` (Mainline)
    //    and `ALL_TM_NET_CONSTS` (Time Machine) against live `ServerWorld` dispatch:
    //    - zero panics
    //    - zero `unsupported_method`
    //    - every `ok` response automatically validated by `assert_amf3_lua_compatible` inside `call_raw`.
    let mut mainline_checked = 0usize;
    let mut tm_checked = 0usize;
    let mut unsupported: Vec<String> = Vec::new();

    // Session-lifecycle methods are covered separately so the matrix loop keeps its session active.
    let is_lifecycle = |m: &str| {
        m.contains("login")
            || m.contains("Login")
            || m.ends_with(".leave")
            || m.ends_with(".createUser")
            || m.ends_with(".deleteUser")
    };

    for entry in ALL_NET_CONSTS
        .iter()
        .filter(|e| e.direction == RpcDirection::ClientToServer && !is_lifecycle(e.method))
    {
        let (err, _, _) = c.call_raw(entry.method, vec![], ts + 10);
        if err == "unsupported_method" || err == "unknown_method" {
            unsupported.push(format!("main:{}", entry.method));
        }
        mainline_checked += 1;
    }

    c.ok("tmUser.enter", vargs![], ts + 20);
    for entry in ALL_TM_NET_CONSTS
        .iter()
        .filter(|e| e.direction == RpcDirection::ClientToServer && !is_lifecycle(e.method))
    {
        let (err, _, _) = c.call_raw(entry.method, vec![], ts + 30);
        if err == "unsupported_method" || err == "unknown_method" {
            unsupported.push(format!("tm:{}", entry.method));
        }
        tm_checked += 1;
    }
    c.ok("tmUser.leave", vargs![], ts + 40);

    assert!(
        mainline_checked >= 1_500,
        "expected >=1500 Mainline C2S opcodes checked, got {mainline_checked}"
    );
    assert!(
        tm_checked >= 1_500,
        "expected >=1500 TM C2S opcodes checked, got {tm_checked}"
    );
    assert!(
        unsupported.is_empty(),
        "catalog C2S opcodes returned unsupported_method: {unsupported:?}"
    );

    // 2. Negative-path matrix: invalid / negative / empty args must return clean non-"ok"
    //    errors without panicking AND without mutating player currencies!
    let snap_before = c.ok("user.getUser", vargs![], ts + 50);
    let gold_before = snap_before.i64("gold_num").expect("gold_num");
    let copper_before = parse_copper(&snap_before);
    let exec_before = snap_before.i64("execution").expect("execution");
    let energy_before = snap_before.i64("energy").expect("energy");
    let vip_exp_before = snap_before.i64("vip_exp").expect("vip_exp");

    let negative_cases: &[(&str, Vec<Value>)] = &[
        ("user.changeUname", vargs![]),
        ("user.changeUname", vargs!["   "]),
        ("user.buyVipGift", vargs![]),
        ("user.buyVipGift", vargs![-1]),
        ("user.buyVipGift", vargs![999]),
        ("user.setVaConfig", vargs![]),
        ("bag.openGridByGold", vargs![]),
        ("bag.openGridByGold", vargs![-5, "nonexistent_bag"]),
        ("bag.sellItems", vargs![]),
        ("exchange.useItemInBag", vargs![]),
        ("exchange.useItemInBag", vargs![-1, 1]),
        ("exchange.useItemInBagByTpl", vargs![]),
        ("exchange.composeHero", vargs![]),
        ("exchange.composeHero", vargs![-1, 1]),
        ("exchange.composeHero", vargs![999_999, 1]),
        ("exchange.composeArm", vargs![]),
        ("exchange.composeArm", vargs![-1, 1]),
        ("exchange.composeTreasure", vargs![]),
        ("hero.heroLevelUp", vargs![]),
        ("hero.heroLevelUp", vargs![-1, 5]),
        ("hero.heroLevelUp", vargs![10_000_001, 1]),
        ("hero.skillLevelUp", vargs![]),
        ("evolve.doEvolve", vargs![]),
        ("evolve.surmount", vargs![]),
        ("formation.addArming", vargs![]),
        ("formation.addArming", vargs![-1, -1, -1]),
        ("formation.removeArming", vargs![]),
        ("formation.set", vargs![]),
        ("formation.getOtherPositionInfo", vargs![]),
        ("forge.reinforceArm", vargs![]),
        ("forge.upgradeArm", vargs![]),
        ("forge.upgradeArm", vargs![-1, 1]),
        ("battle.getRecord", vargs![999_999_999]),
        ("reward.giftByCode", vargs![]),
        ("reward.giftByCode", vargs!["INVALID_CODE_XYZ"]),
        ("reward.receiveByRidArr", vargs![]),
        ("arena.challenge", vargs![9999, 9998, 0, "ghost"]),
        ("arena.quickChallenge", vargs![]),
        ("refinery.refineryArm", vargs![]),
        ("refinery.rebornHero", vargs![]),
    ];

    for (method, args) in negative_cases {
        let err = c.err(method, args.clone(), ts + 60);
        assert!(
            !err.is_empty() && err != "ok",
            "negative case {method}({args:?}) must return non-empty error"
        );
    }

    let snap_after = c.ok("user.getUser", vargs![], ts + 70);
    assert_eq!(
        snap_after.i64("gold_num"),
        Some(gold_before),
        "negative-path calls must not mutate gold_num"
    );
    assert_eq!(
        parse_copper(&snap_after),
        copper_before,
        "negative-path calls must not mutate copper"
    );
    assert_eq!(
        snap_after.i64("execution"),
        Some(exec_before),
        "negative-path calls must not mutate execution"
    );
    assert_eq!(
        snap_after.i64("energy"),
        Some(energy_before),
        "negative-path calls must not mutate energy"
    );
    assert_eq!(
        snap_after.i64("vip_exp"),
        Some(vip_exp_before),
        "negative-path calls must not mutate vip_exp"
    );
}

// ============================================================================
// Layer 2C: Cross-Variant (`vnsg2` Mainline vs `tm` Time Machine) Parity Test
// ============================================================================

#[test]
fn amf3_golden_cross_variant_vnsg2_vs_tm_parity() {
    let dir = TempDirGuard::new("amf3_cross_variant_parity");
    let cfg = direct_cfg(dir.path.clone());
    let mut c = DirectWorldClient::open(cfg);
    let ts = BASE_TS + 2_000;
    c.login_new("parity_pid_001", "ParityHero", ts);
    c.ok("tmUser.createUser", vargs![102], ts + 5);

    // Paired Mainline (`vnsg2`) vs Time Machine (`tm`) RPCs across core domains.
    // Every pair must return `err == "ok"`, identical coarse AMF3 kind, and identical
    // required schema keys — catching alias / static-table divergence immediately.
    let read_pairs: &[(&str, &str, Vec<Value>, &[&str])] = &[
        (
            "user.getUser",
            "tmUser.getUser",
            vargs![],
            &["uid", "uname", "level", "vip", "gold_num", "copper"],
        ),
        (
            "bag.bagInfo",
            "tmBag.bagInfo",
            vec![Value::empty_array()],
            &["arm", "item", "treasure", "gridMaxNum", "gridOpenTimes"],
        ),
        (
            "formation.get",
            "tmFormation.get",
            vargs![],
            &["formation", "grid_formation"],
        ),
        (
            "copy.getList",
            "tmCopy.getList",
            vargs![1],
            &["copyData", "fresherRewardIndex"],
        ),
        (
            "copy.getCopy",
            "tmCopy.getCopy",
            vargs![1001],
            &["chapter_id", "prize", "score", "va_copy"],
        ),
        (
            "shop.getInfo",
            "tmShop.getInfo",
            vargs![1],
            &["goods_key", "goods_list", "refresh_num", "open"],
        ),
        (
            "worldChampion.getInfo",
            "tmWorldChampion.getInfo",
            vargs![],
            &["ret", "can_challenge"],
        ),
        ("dota.getInfo", "tmDota.getInfo", vargs![], &[]),
        (
            "raffle.getInfo",
            "tmRaffle.getInfo",
            vargs![],
            &["hot_raffle", "raffle", "red_raffle"],
        ),
        (
            "friend.getFriendInfo",
            "tmFriend.getFriendInfo",
            vargs![],
            &[
                "blackList",
                "friendList",
                "todayPresentUids",
                "todayReceiveTimes",
            ],
        ),
        (
            "switchfunc.getSwitch",
            "tmSwitchFunc.getSwitch",
            vargs![],
            &[],
        ),
        (
            "reward.getRewardList",
            "tmReward.getRewardList",
            vargs![0, 0],
            &[],
        ),
        (
            "mail.getMailBoxList",
            "tmMail.getMailBoxList",
            vargs![],
            &[],
        ),
        ("hero.getAllHeroes", "tmHero.getAllHeroes", vargs![], &[]),
        (
            "allActivity.getActivityInfo",
            "tmAllActivity.getActivityInfo",
            vargs![],
            &["activity_consume", "activity_recharge"],
        ),
    ];

    // 1. Collect Mainline (`vnsg2`) responses.
    let mut main_results: Vec<(&str, Value)> = Vec::with_capacity(read_pairs.len());
    for &(main_m, _, ref args, _) in read_pairs {
        let ret = c.ok(main_m, args.clone(), ts + 10);
        main_results.push((main_m, ret));
    }

    // Record Mainline copper & gold before entering TM to prove realm isolation on mutations.
    let main_user_before = c.ok("user.getUser", vargs![], ts + 15);
    let main_copper_before = parse_copper(&main_user_before);
    let main_gold_before = main_user_before.i64("gold_num").expect("main gold");

    // 2. Enter TM realm and collect Time Machine (`tm`) responses.
    c.ok("tmUser.enter", vargs![], ts + 20);
    for (idx, &(main_m, tm_m, ref args, required_keys)) in read_pairs.iter().enumerate() {
        let tm_ret = c.ok(tm_m, args.clone(), ts + 25);
        let (_, ref main_ret) = main_results[idx];

        let main_kind = Amf3Kind::actual(main_ret);
        let tm_kind = Amf3Kind::actual(&tm_ret);
        // Treat Object/Array as compatible Lua table when one realm has an empty table.
        let kinds_compatible = main_kind == tm_kind
            || (matches!(main_ret, Value::Object(_) | Value::Array { .. })
                && matches!(tm_ret, Value::Object(_) | Value::Array { .. }));
        assert!(
            kinds_compatible,
            "vnsg2 vs tm kind divergence for {main_m} ({main_kind}) vs {tm_m} ({tm_kind})"
        );

        for &key in required_keys {
            let mv = main_ret
                .get_field(key)
                .unwrap_or_else(|| panic!("{main_m} missing parity key {key:?}"));
            let tv = tm_ret
                .get_field(key)
                .unwrap_or_else(|| panic!("{tm_m} missing parity key {key:?}"));
            let mk = Amf3Kind::actual(mv);
            let tk = Amf3Kind::actual(tv);
            let field_ok = mk == tk
                || (matches!(mv, Value::Int(_) | Value::Double(_))
                    && matches!(tv, Value::Int(_) | Value::Double(_)))
                || (matches!(mv, Value::Object(_) | Value::Array { .. })
                    && matches!(tv, Value::Object(_) | Value::Array { .. }));
            assert!(
                field_ok,
                "vnsg2 vs tm field type divergence at {main_m}.{key} ({mk}) vs {tm_m}.{key} ({tk})"
            );
        }
    }

    // 3. Mutating parity checks in TM + verify zero bleed into Mainline.
    let tm_expand = c.ok("tmBag.openGridByGold", vargs![5, "arm"], ts + 30);
    assert_eq!(tm_expand.as_str(), Some("ok"));
    let tm_copper = c.ok("tmUser.buyCopper", vargs![1], ts + 31);
    assert_value_kind("tmUser.buyCopper", &tm_copper, Amf3Kind::Array);
    let tm_pay = c.ok("tmPay.instantBuy", vargs!["00", 1, 0, 0], ts + 32);
    assert_eq!(tm_pay.str_f("ret"), Some("ok"));

    c.ok("tmUser.leave", vargs![], ts + 35);
    let main_user_after = c.ok("user.getUser", vargs![], ts + 36);
    assert_eq!(
        parse_copper(&main_user_after),
        main_copper_before,
        "TM copper mutation must not bleed into Mainline profile"
    );
    assert_eq!(
        main_user_after.i64("gold_num"),
        Some(main_gold_before),
        "TM gold mutation must not bleed into Mainline profile"
    );
}
