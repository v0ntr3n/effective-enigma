use std::collections::BTreeSet;
use std::fs;
use std::path::PathBuf;
use std::sync::Arc;

use gserver::{ConnectionSession, DaemonConfig, ServerWorld};
use gserver_data::{
    BAG_LIMITS, GEAR_SUITS, HEROES, HERO_SKILL_ENTRIES, ITEMS, LEVEL_EXP_CURVES, PROTAGONISTS,
    TOWNS, VALIDATED_SKILL_IDS,
};
use gserver_gameplay::player::{BagCategory, PlayerState};
use gserver_gameplay::protocol::{
    decode_amf3 as gp_decode_amf3, encode_amf3 as gp_encode_amf3, DtoValue,
};
use gserver_gameplay::shop_pub::{
    hot_rotation_entry, red_rotation_entry, ActivityDiscountShopEngine, ActivityRecruitEngine,
    BabelTowerShopEngine, GodArmRaffleEngine, HeroLegendRaffleEngine, LimitArmRaffleEngine,
    ShopEngine, TavernRaffleEngine, TimeMachineTraderEngine, DIVINE_CHEST_29002_HEROES,
    DIVINE_CHEST_29003_HEROES, ORANGE_HERO_FRAGS, RED_HERO_FRAGS,
};
use gserver_http::{MapiService, ServerConfig as HttpMapiConfig};
use gserver_player::bag::classify_template_id;
use gserver_player::{CurrencyType, HeroInstance, PlayerProfile, StarterPackConfig};
use gserver_protocol::amf3::{decode as proto_decode, encode as proto_encode, Value as ProtoValue};
use gserver_protocol::RpcRequest as ProtoRpcRequest;
use gserver_rpc_catalog::amf3::{decode_amf3 as cat_decode, encode_amf3 as cat_encode};
use gserver_rpc_catalog::net_const::ALL_NET_CONSTS;

fn json_esc(s: &str) -> String {
    let mut out = String::with_capacity(s.len() + 8);
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 || (c as u32) >= 0x7f => {
                out.push_str(&format!("\\u{:04x}", c as u32))
            }
            c => out.push(c),
        }
    }
    out
}

fn to_hex(bytes: &[u8]) -> String {
    let mut s = String::with_capacity(bytes.len() * 2);
    for b in bytes {
        s.push_str(&format!("{b:02x}"));
    }
    s
}

fn from_hex(hex: &str) -> Vec<u8> {
    let mut out = Vec::with_capacity(hex.len() / 2);
    let bytes = hex.as_bytes();
    let mut i = 0;
    while i + 1 < bytes.len() {
        let s = std::str::from_utf8(&bytes[i..i + 2]).unwrap_or("00");
        out.push(u8::from_str_radix(s, 16).unwrap_or(0));
        i += 2;
    }
    out
}

fn dto_to_json_str(v: &DtoValue) -> String {
    match v {
        DtoValue::Null => "null".to_string(),
        DtoValue::Bool(b) => b.to_string(),
        DtoValue::Int(i) => i.to_string(),
        DtoValue::Float(f) => {
            if f.is_finite() {
                format!("{f}")
            } else {
                "null".to_string()
            }
        }
        DtoValue::Str(s) => format!("\"{}\"", json_esc(s)),
        DtoValue::Bytes(b) => format!("\"<bytes:{}>\"", to_hex(b)),
        DtoValue::Array(arr) => {
            let parts: Vec<String> = arr.iter().map(dto_to_json_str).collect();
            format!("[{}]", parts.join(","))
        }
        DtoValue::Map(m) => {
            let parts: Vec<String> = m
                .iter()
                .map(|(k, val)| format!("\"{}\":{}", json_esc(k), dto_to_json_str(val)))
                .collect();
            format!("{{{}}}", parts.join(","))
        }
    }
}

fn proto_shape_json(v: &ProtoValue) -> String {
    match v {
        ProtoValue::Undefined => "{\"kind\":\"Undefined\"}".to_string(),
        ProtoValue::Null => "{\"kind\":\"Null\"}".to_string(),
        ProtoValue::Bool(b) => format!("{{\"kind\":\"Bool\",\"val\":{b}}}"),
        ProtoValue::Int(i) => format!("{{\"kind\":\"Int\",\"val\":{i}}}"),
        ProtoValue::Double(d) => {
            if d.is_finite() {
                let neg_zero = *d == 0.0 && d.is_sign_negative();
                format!("{{\"kind\":\"Double\",\"val\":{d},\"neg_zero\":{neg_zero}}}")
            } else {
                format!("{{\"kind\":\"Double\",\"val\":\"{d}\"}}")
            }
        }
        ProtoValue::String(s) => format!("{{\"kind\":\"String\",\"val\":\"{}\"}}", json_esc(s)),
        ProtoValue::ByteString(b) => {
            format!("{{\"kind\":\"ByteString\",\"len\":{}}}", b.len())
        }
        ProtoValue::Date(ms) => format!("{{\"kind\":\"Date\",\"ms\":{ms}}}"),
        ProtoValue::XmlDoc(b) => format!("{{\"kind\":\"XmlDoc\",\"len\":{}}}", b.len()),
        ProtoValue::Xml(b) => format!("{{\"kind\":\"Xml\",\"len\":{}}}", b.len()),
        ProtoValue::ByteArray(b) => format!("{{\"kind\":\"ByteArray\",\"len\":{}}}", b.len()),
        ProtoValue::Array { dense, assoc } => {
            let keys: Vec<String> = assoc
                .iter()
                .map(|(k, _)| format!("\"{}\"", json_esc(k)))
                .collect();
            let first_elem = dense
                .first()
                .map(proto_shape_json)
                .unwrap_or_else(|| "null".to_string());
            format!(
                "{{\"kind\":\"Array\",\"dense_len\":{},\"assoc_keys\":[{}],\"first_elem\":{}}}",
                dense.len(),
                keys.join(","),
                first_elem
            )
        }
        ProtoValue::Object(obj) => {
            let keys: Vec<String> = obj
                .iter()
                .map(|(k, _)| format!("\"{}\"", json_esc(k)))
                .collect();
            let sample_fields: Vec<String> = obj
                .iter()
                .take(25)
                .map(|(k, fv)| {
                    let fk = match fv {
                        ProtoValue::Undefined => "Undefined",
                        ProtoValue::Null => "Null",
                        ProtoValue::Bool(_) => "Bool",
                        ProtoValue::Int(_) => "Int",
                        ProtoValue::Double(_) => "Double",
                        ProtoValue::String(_) => "String",
                        ProtoValue::ByteString(_) => "ByteString",
                        ProtoValue::Date(_) => "Date",
                        ProtoValue::XmlDoc(_) => "XmlDoc",
                        ProtoValue::Xml(_) => "Xml",
                        ProtoValue::ByteArray(_) => "ByteArray",
                        ProtoValue::Array { dense, assoc } => {
                            if dense.is_empty() && assoc.is_empty() {
                                "EmptyArray"
                            } else if assoc.is_empty() {
                                "DenseArray"
                            } else {
                                "AssocArray"
                            }
                        }
                        ProtoValue::Object(_) => "Object",
                    };
                    format!("\"{}\":\"{}\"", json_esc(k), fk)
                })
                .collect();
            format!(
                "{{\"kind\":\"Object\",\"key_count\":{},\"keys\":[{}],\"field_kinds\":{{{}}}}}",
                keys.len(),
                keys.join(","),
                sample_fields.join(",")
            )
        }
    }
}

fn main() {
    let base_dir = PathBuf::from("/home/spark/tmp_build/ambitious_campaign/pillar_4_invariants");
    let mut out = String::with_capacity(4 * 1024 * 1024);
    out.push_str("{\n");

    // 1. Exhaustive empirical interval sweep on `classify_template_id` & `BagCategory::from_template_id`
    let mut player_runs: Vec<(u32, u32, String)> = Vec::new();
    let mut gp_runs: Vec<(u32, u32, String)> = Vec::new();

    let sweep_ranges: &[(u32, u32)] = &[
        (0, 6_000_005),
        (399_999_998, 400_000_005),
        (499_999_998, 500_000_005),
    ];
    for &(lo, hi) in sweep_ranges {
        for tid in lo..=hi {
            let p_label = match classify_template_id(tid) {
                Ok((cls, bt)) => format!("{cls:?}/{bt:?}"),
                Err(_) => "ERR".to_string(),
            };
            if let Some(last) = player_runs.last_mut() {
                if last.1 + 1 == tid && last.2 == p_label {
                    last.1 = tid;
                } else {
                    player_runs.push((tid, tid, p_label));
                }
            } else {
                player_runs.push((tid, tid, p_label));
            }

            let g_label = format!("{:?}", BagCategory::from_template_id(tid));
            if let Some(last) = gp_runs.last_mut() {
                if last.1 + 1 == tid && last.2 == g_label {
                    last.1 = tid;
                } else {
                    gp_runs.push((tid, tid, g_label));
                }
            } else {
                gp_runs.push((tid, tid, g_label));
            }
        }
    }

    out.push_str("  \"player_bag_runs\": [\n");
    for (i, (lo, hi, lbl)) in player_runs.iter().enumerate() {
        let comma = if i + 1 < player_runs.len() { "," } else { "" };
        out.push_str(&format!(
            "    {{\"lo\":{lo},\"hi\":{hi},\"label\":\"{}\"}}{comma}\n",
            json_esc(lbl)
        ));
    }
    out.push_str("  ],\n  \"gameplay_bag_runs\": [\n");
    for (i, (lo, hi, lbl)) in gp_runs.iter().enumerate() {
        let comma = if i + 1 < gp_runs.len() { "," } else { "" };
        out.push_str(&format!(
            "    {{\"lo\":{lo},\"hi\":{hi},\"label\":\"{}\"}}{comma}\n",
            json_esc(lbl)
        ));
    }
    out.push_str("  ],\n");

    // 2. Dump gserver-data ITEMS, GEAR_SUITS, PROTAGONISTS, HEROES, HERO_SKILL_ENTRIES, VALIDATED_SKILL_IDS
    out.push_str("  \"gserver_data_items\": [");
    for (i, item) in ITEMS.iter().enumerate() {
        if i > 0 {
            out.push(',');
        }
        out.push_str(&format!(
            "{{\"tid\":{},\"db_table\":\"{}\",\"stack_limit\":{}}}",
            item.item_tid,
            json_esc(item.db_table),
            item.stack_limit
        ));
    }
    out.push_str("],\n  \"gserver_data_suit_items\": [");
    let mut suit_pairs: Vec<String> = Vec::new();
    for s in GEAR_SUITS.iter() {
        for &tid in s.suit_items {
            suit_pairs.push(format!("{{\"suit_id\":{},\"tid\":{}}}", s.suit_id, tid));
        }
    }
    out.push_str(&suit_pairs.join(","));
    out.push_str("],\n  \"gserver_data_protagonists\": [");
    for (i, p) in PROTAGONISTS.iter().enumerate() {
        if i > 0 {
            out.push(',');
        }
        let qh: Vec<String> = p.quality_htids.iter().map(|x| x.to_string()).collect();
        out.push_str(&format!(
            "{{\"utid\":{},\"starter_htid\":{},\"spine_res_id\":{},\"destiny_treasure_id\":{},\"com_atk\":{},\"angry_atk\":{},\"quality_htids\":[{}]}}",
            p.utid, p.starter_htid, p.spine_res_id, p.destiny_treasure_id, p.com_atk, p.angry_atk, qh.join(",")
        ));
    }
    out.push_str("],\n  \"gserver_data_heroes\": [");
    for (i, h) in HEROES.iter().enumerate() {
        if i > 0 {
            out.push(',');
        }
        out.push_str(&format!(
            "{{\"htid\":{},\"fragment_tid\":{},\"awakened_htid\":{},\"red_evolved_htid\":{},\"gold_htid\":{},\"dark_gold_htid\":{},\"purple_gold_htid\":{},\"color_gold_htid\":{},\"com_atk\":{},\"angry_atk\":{},\"exp_curve_id\":{}}}",
            h.htid, h.fragment_tid, h.awakened_htid, h.red_evolved_htid, h.gold_htid, h.dark_gold_htid, h.purple_gold_htid, h.color_gold_htid, h.com_atk, h.angry_atk, h.exp_curve_id
        ));
    }
    out.push_str("],\n  \"gserver_data_hero_skill_entries\": [");
    for (i, e) in HERO_SKILL_ENTRIES.iter().enumerate() {
        if i > 0 {
            out.push(',');
        }
        out.push_str(&format!(
            "{{\"htid\":{},\"prototype_htid\":{},\"com_atk\":{},\"angry_atk\":{},\"awake_com_atk\":{},\"awake_angry_atk\":{},\"tray_gold_htid\":{},\"gild_gold_htid\":{}}}",
            e.htid,
            e.prototype_htid,
            e.com_atk.unwrap_or(0),
            e.angry_atk.unwrap_or(0),
            e.awake_com_atk.unwrap_or(0),
            e.awake_angry_atk.unwrap_or(0),
            e.tray_gold_htid,
            e.gild_gold_htid
        ));
    }
    out.push_str("],\n  \"validated_skill_ids_count\": ");
    out.push_str(&VALIDATED_SKILL_IDS.len().to_string());
    out.push_str(",\n  \"towns\": [");
    for (i, t) in TOWNS.iter().enumerate() {
        if i > 0 {
            out.push(',');
        }
        out.push_str(&format!("{{\"town_id\":{}}}", t.town_id));
    }
    out.push_str("],\n  \"bag_limits\": [");
    for (i, b) in BAG_LIMITS.iter().enumerate() {
        if i > 0 {
            out.push(',');
        }
        out.push_str(&format!(
            "{{\"bag_id\":{},\"bag_type\":{},\"base_capacity\":{},\"buy_limit\":{},\"buy_step\":{}}}",
            b.bag_id, b.bag_type, b.base_capacity, b.buy_storage_limit, b.buy_storage_step
        ));
    }
    out.push_str("],\n");

    // 3. ShopEngine offers across shop_type 1..=45 (Mainline & TM) + companion shops + Raffle pools
    let mut shop_eng = ShopEngine::new();
    out.push_str("  \"shop_sheets\": [\n");
    let mut shop_entries = Vec::new();
    for shop_type in 1..=45u32 {
        for &is_tm in &[false, true] {
            let dto = shop_eng.get_info_ext(1001, shop_type, is_tm, 1_795_500_500);
            shop_entries.push(format!(
                "    {{\"shop_type\":{shop_type},\"is_tm\":{is_tm},\"info\":{}}}",
                dto_to_json_str(&dto)
            ));
        }
    }
    out.push_str(&shop_entries.join(",\n"));
    out.push_str("\n  ],\n");

    let mut trader = TimeMachineTraderEngine::new();
    let trader_dto = trader.get_info(1001, 1_795_500_500);
    let mut babel_shop = BabelTowerShopEngine::new();
    let babel_dto = babel_shop.get_shop_info(1001);
    let disc_shop = ActivityDiscountShopEngine::new();
    let disc_limit = disc_shop.get_info(1001, "limit");
    let disc_weekend = disc_shop.get_info(1001, "weekend");
    let disc_score = disc_shop.get_info(1001, "score");
    let mut raffle_eng = TavernRaffleEngine::new(42);
    let raffle_dto = raffle_eng.get_info(1001, 1_795_500_500);
    let mut godarm_raf = GodArmRaffleEngine::new(42);
    let godarm_dto = godarm_raf.get_info(1001, 1_795_500_500);
    let mut heroleg_raf = HeroLegendRaffleEngine::new(42);
    let heroleg_dto = heroleg_raf.get_info(1001, 1_795_500_500);
    let mut act_rec = ActivityRecruitEngine::new(42);
    let ss_dto = act_rec.soul_stone_get_info(1001);
    let fam_dto = act_rec.famous_get_info(1001);
    let ta_dto = act_rec.top_animal_get_info(1001);
    let mut lim_arm = LimitArmRaffleEngine::new(42);
    let lim_arm_dto = lim_arm.get_info(1001);

    out.push_str(&format!(
        "  \"companion_shops_and_raffles\": {{\"tm_trader\":{},\"babel_shop\":{},\"disc_limit\":{},\"disc_weekend\":{},\"disc_score\":{},\"raffle\":{},\"godarm_raffle\":{},\"herolegend_raffle\":{},\"soul_stone_raffle\":{},\"famous_raffle\":{},\"top_animal_raffle\":{},\"limit_arm_raffle\":{}}},\n",
        dto_to_json_str(&trader_dto),
        dto_to_json_str(&babel_dto),
        dto_to_json_str(&disc_limit),
        dto_to_json_str(&disc_weekend),
        dto_to_json_str(&disc_score),
        dto_to_json_str(&raffle_dto),
        dto_to_json_str(&godarm_dto),
        dto_to_json_str(&heroleg_dto),
        dto_to_json_str(&ss_dto),
        dto_to_json_str(&fam_dto),
        dto_to_json_str(&ta_dto),
        dto_to_json_str(&lim_arm_dto)
    ));

    let mut hot_rots = Vec::new();
    for pos in 0..12 {
        let e = hot_rotation_entry(pos);
        hot_rots.push(format!(
            "{{\"id\":{},\"htid\":{},\"frag\":{},\"o1\":{:?},\"o2\":{:?}}}",
            e.raffle_hot_id, e.main_htid, e.main_frag_tid, e.other1_frags, e.other2_frags
        ));
    }
    let mut red_rots = Vec::new();
    for pos in 0..8 {
        let e = red_rotation_entry(pos);
        red_rots.push(format!(
            "{{\"id\":{},\"htid\":{},\"frag\":{},\"o1\":{:?},\"o2\":{:?}}}",
            e.raffle_hot_id, e.main_htid, e.main_frag_tid, e.other1_frags, e.other2_frags
        ));
    }
    out.push_str(&format!(
        "  \"raffle_pools\": {{\"divine_29002\":{:?},\"divine_29003\":{:?},\"red_frags\":{:?},\"orange_frags\":{:?},\"hot_rot\":[{}],\"red_rot\":[{}]}},\n",
        DIVINE_CHEST_29002_HEROES,
        DIVINE_CHEST_29003_HEROES,
        RED_HERO_FRAGS,
        ORANGE_HERO_FRAGS,
        hot_rots.join(","),
        red_rots.join(",")
    ));

    // 4. Differential AMF3 codec tests across ALL 3 Rust codecs
    let wire_probes: &[(&str, &str)] = &[
        ("int_min_minus_1", "05c1b0000001000000"),
        ("int_min", "04c0808000"),
        ("minus_1", "04ffffffff"),
        ("neg_zero", "058000000000000000"),
        ("zero", "0400"),
        ("int_max", "04bfffffff"),
        ("int_max_plus_1", "0541b0000000000000"),
        ("i32_max", "0541dfffffffc00000"),
        ("max_safe_int", "05433fffffffffffff"),
        ("two_pow_53", "054340000000000000"),
        ("empty_array", "090101"),
        ("empty_object", "0a0b0101"),
        ("dense_123", "090701040104020403"),
        ("zero_idx_obj", "0a0b010330042a01"),
        ("assoc_arr_zero_dense", "0901036b06037601"),
        ("mixed_arr_k_and_1", "0903036b06037601060361"),
        ("collide_str1_and_dense1", "0903033106077374720106076e756d"),
        ("externalizable_obj", "0a0701042a"),
        ("sealed_obj_with_trait_ref", "0905010a1307466f6f036104010a010402"),
        ("shared_obj_ref_array", "0905010a0b0103780409010a02"),
        ("self_cyclic_array", "0903010900"),
        ("date_val", "08014279ef8239400000"),
        ("xmldoc_val", "070b3c782f3e"),
        ("xml_val", "0b0b3c782f3e"),
        ("bytearray_val", "0c0900ff0102"),
    ];
    out.push_str("  \"amf3_rust_probes\": [\n");
    for (idx, &(name, hex)) in wire_probes.iter().enumerate() {
        let bytes = from_hex(hex);
        let p_res = match proto_decode(&bytes) {
            Ok((val, pos)) => {
                let re = proto_encode(&val).map(|b| to_hex(&b)).unwrap_or_default();
                let g1 = val
                    .get_field("1")
                    .map(proto_shape_json)
                    .unwrap_or_else(|| "null".to_string());
                format!(
                    "{{\"ok\":true,\"consumed\":{pos},\"shape\":{},\"get_field_1\":{g1},\"re_hex\":\"{re}\"}}",
                    proto_shape_json(&val)
                )
            }
            Err(e) => format!("{{\"ok\":false,\"err\":\"{}\"}}", json_esc(&e.to_string())),
        };
        let c_res = match cat_decode(&bytes) {
            Ok(val) => {
                let re = to_hex(&cat_encode(&val));
                let g1 = val
                    .get_field("1")
                    .map(|x| format!("\"{}\"", json_esc(&format!("{x:?}"))))
                    .unwrap_or_else(|| "null".to_string());
                format!(
                    "{{\"ok\":true,\"dbg\":\"{}\",\"get_field_1\":{g1},\"re_hex\":\"{re}\"}}",
                    json_esc(&format!("{val:?}"))
                )
            }
            Err(e) => format!("{{\"ok\":false,\"err\":\"{}\"}}", json_esc(&e.to_string())),
        };
        let g_res = match gp_decode_amf3(&bytes) {
            Ok(val) => {
                let re = to_hex(&gp_encode_amf3(&val));
                format!(
                    "{{\"ok\":true,\"val\":{},\"re_hex\":\"{re}\"}}",
                    dto_to_json_str(&val)
                )
            }
            Err(e) => format!("{{\"ok\":false,\"err\":\"{}\"}}", json_esc(&e.to_string())),
        };
        let comma = if idx + 1 < wire_probes.len() { "," } else { "" };
        out.push_str(&format!(
            "    {{\"name\":\"{name}\",\"hex\":\"{hex}\",\"gserver_protocol\":{p_res},\"gserver_rpc_catalog\":{c_res},\"gserver_gameplay\":{g_res}}}{comma}\n"
        ));
    }
    out.push_str("  ],\n");

    // 5. Level-exp curve & fight_force monotonicity checks
    out.push_str("  \"exp_curves\": [\n");
    for (idx, c) in LEVEL_EXP_CURVES.iter().enumerate() {
        let mut mono_ok = true;
        let mut roundtrip_mismatches = Vec::new();
        let mut prev_total = 0u64;
        for lv in 1..=c.max_level {
            let tot = c.total_exp_for_level(lv);
            if lv > 1 && tot <= prev_total && c.can_level_up(lv - 1) {
                mono_ok = false;
            }
            let back = c.level_from_total_exp(tot, 1);
            if back != lv && c.can_level_up(lv.saturating_sub(1).max(1)) {
                roundtrip_mismatches.push((lv, tot, back));
            }
            prev_total = tot;
        }
        let comma = if idx + 1 < LEVEL_EXP_CURVES.len() {
            ","
        } else {
            ""
        };
        out.push_str(&format!(
            "    {{\"curve_id\":{},\"max_level\":{},\"exp_0\":{},\"exp_1\":{},\"mono_ok\":{mono_ok},\"mismatches\":\"{}\"}}{comma}\n",
            c.curve_id,
            c.max_level,
            c.exp_by_index[0],
            c.exp_by_index[1],
            json_esc(&format!("{roundtrip_mismatches:?}"))
        ));
    }
    out.push_str("  ],\n");

    // Test PlayerProfile fc/fight_force_max & add_player_exp across levels 1..=220
    let mut profile = PlayerProfile::new_character(
        9001,
        "pid_mono",
        "2900161",
        1,
        "MonoCheck",
        1_795_500_500,
        &StarterPackConfig::default(),
    )
    .expect("create profile");
    let mut ff_non_decreasing = true;
    let mut ff_positive = profile.fc > 0 && profile.fight_force_max > 0;
    let mut prev_ff = profile.fc;
    let mut prev_lv = profile.level;
    let mut lv_monotonic = true;
    for _step in 0..400 {
        let (old_lv, new_lv) = profile.add_player_exp(1_000_000);
        if new_lv < old_lv || new_lv < prev_lv {
            lv_monotonic = false;
        }
        profile.recalculate_fight_force();
        if profile.fc < prev_ff || profile.fight_force_max < profile.fc {
            ff_non_decreasing = false;
        }
        if profile.fc == 0 {
            ff_positive = false;
        }
        prev_ff = profile.fc;
        prev_lv = new_lv;
    }
    // Also test gserver_gameplay::player::PlayerState fight_force across levels 1..=220
    let mut gp_ff_ok = true;
    let mut gp_prev_ff = 0u64;
    for lv in 1..=220u32 {
        let mut ps = PlayerState::new(1001, "MonoGP", 201);
        ps.level = lv;
        
        if ps.fight_force() == 0 || ps.fight_force() < gp_prev_ff {
            gp_ff_ok = false;
        }
        gp_prev_ff = ps.fight_force();
        let _ = HeroInstance::new(1, 201, lv);
    }
    out.push_str(&format!(
        "  \"fight_force_checks\": {{\"lv_monotonic\":{lv_monotonic},\"ff_non_decreasing\":{ff_non_decreasing},\"ff_positive\":{ff_positive},\"final_lv\":{},\"final_fc\":{},\"final_ff_max\":{},\"gameplay_ff_ok\":{gp_ff_ok}}},\n",
        profile.level, profile.fc, profile.fight_force_max
    ));

    let mut price_types = Vec::new();
    for key in [
        "gold", "silver", "soul_num", "prestige", "jewel", "stamina", "execution",
        "guild_point", "tower_num", "honor", "merit", "grain", "god_coin", "book_num",
        "tally_point", "cross_honor", "jh", "fs_exp", "book_exp",
    ] {
        price_types.push(format!(
            "\"{}\":{}",
            key,
            CurrencyType::from_key(key).is_some()
        ));
    }
    out.push_str(&format!(
        "  \"currency_keys\": {{{}}},\n",
        price_types.join(",")
    ));

    // 6. Live ServerWorld dispatch over ALL RPC methods (strict_rpc=true AND strict_rpc=false)
    let methods_file = base_dir.join("all_rpc_methods.txt");
    let mut all_methods: BTreeSet<String> = BTreeSet::new();
    for entry in ALL_NET_CONSTS {
        all_methods.insert(entry.method.to_string());
    }
    if let Ok(txt) = fs::read_to_string(&methods_file) {
        for line in txt.lines() {
            let trimmed = line.trim();
            if !trimmed.is_empty() {
                all_methods.insert(trimmed.to_string());
            }
        }
    }

    let make_logged_in_world = |strict_rpc: bool, suffix: &str| -> (Arc<ServerWorld>, ConnectionSession, PathBuf) {
        let tmp_dir = base_dir.join(format!("tmp_world_{suffix}_{}", std::process::id()));
        let _ = fs::remove_dir_all(&tmp_dir);
        fs::create_dir_all(&tmp_dir).expect("create world dir");
        let cfg = DaemonConfig {
            data_dir: tmp_dir.clone(),
            verify_tickets: false,
            strict_rpc,
            ..DaemonConfig::default()
        };
        let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
        let world = ServerWorld::open(cfg, mapi).expect("open world");
        let mut sess = ConnectionSession::default();
        let _ = world.handle_rpc(
            &mut sess,
            &ProtoRpcRequest::with_seq_id(
                "user.login",
                1u64,
                vec![ProtoValue::map([
                    ("pid", ProtoValue::String(format!("pid_{suffix}"))),
                    ("serverID", ProtoValue::String("game2900161".into())),
                ])],
                "0",
            ),
        );
        let tok = sess.session_token.clone();
        let _ = world.handle_rpc(
            &mut sess,
            &ProtoRpcRequest::with_seq_id(
                "user.createUser",
                2u64,
                vec![ProtoValue::Int(1), ProtoValue::String(format!("Prv_{suffix}"))],
                tok.as_str(),
            ),
        );
        let before = world.handle_rpc(
            &mut sess,
            &ProtoRpcRequest::with_seq_id("user.getUserBeforLogin", 3u64, vec![], tok.as_str()),
        );
        let uid = before.caller_envelopes[0]
            .ret
            .get_field("uid")
            .and_then(ProtoValue::as_i64)
            .unwrap_or(10001);
        let _ = world.handle_rpc(
            &mut sess,
            &ProtoRpcRequest::with_seq_id(
                "user.userLogin",
                4u64,
                vec![ProtoValue::Int(uid as i32)],
                tok.as_str(),
            ),
        );
        (world, sess, tmp_dir)
    };

    let (w_strict, s_strict_template, d_strict) = make_logged_in_world(true, "strict");
    let (w_perm, s_perm_template, d_perm) = make_logged_in_world(false, "perm");

    out.push_str("  \"rpc_dispatch\": [\n");
    let methods_vec: Vec<String> = all_methods.into_iter().collect();
    for (idx, method) in methods_vec.iter().enumerate() {
        let mut s_st = s_strict_template.clone();
        let tok_st = s_st.session_token.clone();
        let req_st = ProtoRpcRequest::with_seq_id(method.as_str(), 100 + idx as u64, vec![], tok_st.as_str());
        let cb_expected = req_st.callback_name.clone();
        let res_st = w_strict.handle_rpc(&mut s_st, &req_st);
        let main_st = res_st
            .caller_envelopes
            .iter()
            .find(|e| e.callback_name.as_deref() == Some(cb_expected.as_str()))
            .or_else(|| res_st.caller_envelopes.first());

        let mut s_pm = s_perm_template.clone();
        let tok_pm = s_pm.session_token.clone();
        let req_pm = ProtoRpcRequest::with_seq_id(method.as_str(), 100 + idx as u64, vec![], tok_pm.as_str());
        let res_pm = w_perm.handle_rpc(&mut s_pm, &req_pm);
        let main_pm = res_pm
            .caller_envelopes
            .iter()
            .find(|e| e.callback_name.as_deref() == Some(cb_expected.as_str()))
            .or_else(|| res_pm.caller_envelopes.first());

        let st_err = main_st.map(|e| e.err.as_str()).unwrap_or("missing");
        let st_shape = main_st
            .map(|e| proto_shape_json(&e.ret))
            .unwrap_or_else(|| "null".to_string());
        let pm_err = main_pm.map(|e| e.err.as_str()).unwrap_or("missing");
        let pm_shape = main_pm
            .map(|e| proto_shape_json(&e.ret))
            .unwrap_or_else(|| "null".to_string());

        let mut pushes_json = Vec::new();
        for env in &res_st.caller_envelopes {
            let cb_str = env.callback_name.as_deref().unwrap_or("");
            if cb_str != cb_expected && cb_str != "ping" && !cb_str.is_empty() {
                pushes_json.push(format!(
                    "{{\"cb\":\"{}\",\"shape\":{}}}",
                    json_esc(cb_str),
                    proto_shape_json(&env.ret)
                ));
            }
        }

        let comma = if idx + 1 < methods_vec.len() { "," } else { "" };
        out.push_str(&format!(
            "    {{\"method\":\"{}\",\"strict_err\":\"{}\",\"strict_ret\":{},\"perm_err\":\"{}\",\"perm_ret\":{},\"pushes\":[{}]}}{comma}\n",
            json_esc(method),
            json_esc(st_err),
            st_shape,
            json_esc(pm_err),
            pm_shape,
            pushes_json.join(",")
        ));
    }
    out.push_str("  ],\n");

    // 7. Trigger active push scenarios (Mainline & TM) to inspect EVERY live push payload shape!
    let (w_push, mut s_push, d_push) = make_logged_in_world(false, "push");
    let tok_p = s_push.session_token.clone();
    let push_scenarios: Vec<(&str, bool, &str, Vec<ProtoValue>)> = vec![
        ("gm_gold_main", false, "chat.sendWorld", vec![ProtoValue::Int(1), ProtoValue::String("/gold 5000".into())]),
        ("gm_item_main", false, "chat.sendWorld", vec![ProtoValue::Int(1), ProtoValue::String("/item 10001 3".into())]),
        ("gm_hero_main", false, "chat.sendWorld", vec![ProtoValue::Int(1), ProtoValue::String("/hero 203".into())]),
        ("gm_mail_main", false, "chat.sendWorld", vec![ProtoValue::Int(1), ProtoValue::String("/mail".into())]),
        ("gm_level_main", false, "chat.sendWorld", vec![ProtoValue::Int(1), ProtoValue::String("/level 30".into())]),
        ("raffle_warrior_main", false, "raffle.singleRaffle", vec![ProtoValue::Int(1), ProtoValue::Int(1)]),
        ("gift_code_main", false, "reward.giftByCode", vec![ProtoValue::String("VIP888".into())]),
        ("city_enter_main", false, "city.enter", vec![ProtoValue::Int(1)]),
        ("tm_enter", true, "tmUser.getUser", vec![]),
        ("gm_gold_tm", true, "tmChat.sendCrossGuild", vec![ProtoValue::String("/gold 1000".into())]),
        ("raffle_warrior_tm", true, "tmRaffle.singleRaffle", vec![ProtoValue::Int(1), ProtoValue::Int(1)]),
        ("gm_mail_in_tm", true, "chat.sendWorld", vec![ProtoValue::Int(1), ProtoValue::String("/mail".into())]),
        ("gm_item_in_tm", true, "chat.sendWorld", vec![ProtoValue::Int(1), ProtoValue::String("/item 10002 2".into())]),
        ("gm_hero_in_tm", true, "chat.sendWorld", vec![ProtoValue::Int(1), ProtoValue::String("/hero 106".into())]),
    ];

    out.push_str("  \"live_push_probes\": [\n");
    let sc_len = push_scenarios.len();
    for (idx, (sc_name, force_tm, method, args)) in push_scenarios.into_iter().enumerate() {
        s_push.is_tm = force_tm;
        let req = ProtoRpcRequest::with_seq_id(method, 9000 + idx as u64, args, tok_p.as_str());
        let cb_exp = req.callback_name.clone();
        let res = w_push.handle_rpc(&mut s_push, &req);
        let mut envs = Vec::new();
        for env in &res.caller_envelopes {
            let cb_str = env.callback_name.as_deref().unwrap_or("");
            envs.push(format!(
                "{{\"cb\":\"{}\",\"is_push\":{},\"err\":\"{}\",\"shape\":{}}}",
                json_esc(cb_str),
                cb_str != cb_exp,
                json_esc(&env.err),
                proto_shape_json(&env.ret)
            ));
        }
        let comma = if idx + 1 < sc_len { "," } else { "" };
        out.push_str(&format!(
            "    {{\"scenario\":\"{sc_name}\",\"method\":\"{method}\",\"is_tm\":{},\"envelopes\":[{}]}}{comma}\n",
            s_push.is_tm,
            envs.join(",")
        ));
    }
    out.push_str("  ]\n}\n");

    drop(w_strict);
    drop(w_perm);
    drop(w_push);
    let _ = fs::remove_dir_all(&d_strict);
    let _ = fs::remove_dir_all(&d_perm);
    let _ = fs::remove_dir_all(&d_push);

    let out_path = base_dir.join("rust_runtime_facts.json");
    fs::write(&out_path, out).expect("write rust_runtime_facts.json");
    println!("Wrote {:?} successfully!", out_path);
}
