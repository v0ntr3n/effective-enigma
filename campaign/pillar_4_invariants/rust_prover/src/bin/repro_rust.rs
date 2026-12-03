use std::fs;
use std::path::PathBuf;
use std::sync::Arc;

use gserver::{ConnectionSession, DaemonConfig, ServerWorld};
use gserver_data::{hero_skill_entry_by_htid, is_valid_hero_htid, VALIDATED_SKILL_IDS};
use gserver_gameplay::mail::RewardEntry;
use gserver_gameplay::player::BagCategory;
use gserver_gameplay::protocol::{decode_amf3 as gp_decode_amf3, encode_amf3 as gp_encode_amf3};
use gserver_http::{MapiService, ServerConfig as HttpMapiConfig};
use gserver_player::bag::classify_template_id;
use gserver_player::{PlayerProfile, StarterPackConfig};
use gserver_protocol::amf3::Value as ProtoValue;
use gserver_protocol::RpcRequest as ProtoRpcRequest;
use gserver_rpc_catalog::amf3::{decode_amf3 as cat_decode, encode_amf3 as cat_encode};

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

fn make_world(base_dir: &PathBuf, strict_rpc: bool, suffix: &str) -> (Arc<ServerWorld>, ConnectionSession, PathBuf) {
    let tmp_dir = base_dir.join(format!("tmp_repro_{suffix}_{}", std::process::id()));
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
            vec![ProtoValue::Int(1), ProtoValue::String(format!("Rpr_{suffix}"))],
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
}

fn main() {
    let base_dir = PathBuf::from("/home/spark/tmp_build/ambitious_campaign/pillar_4_invariants");

    // --- I1(a): hero_level_up_vnsg2 returns InsufficientItemCount { template_id: 10_011 } & consumes 10_014 before 17_004 ---
    let mut prof = PlayerProfile::new_character(
        9101,
        "pid_i1",
        "2900161",
        1,
        "I1Repro",
        1_795_500_500,
        &StarterPackConfig::default(),
    )
    .expect("create profile");
    prof.level = 50;
    let hid = prof.summon_hero(101, 1).expect("summon hero 101");
    prof.inventory.bags.clear();
    let empty_err = format!("{:?}", prof.hero_level_up_vnsg2(hid, 1, 1_795_500_502).unwrap_err());
    use gserver_player::bag::BagItem;
    prof.inventory.insert_instance(BagItem::new(10_001, 900_001, 10_014, 1, 1_795_500_503)).unwrap();
    prof.inventory.insert_instance(BagItem::new(10_002, 900_002, 17_004, 1, 1_795_500_503)).unwrap();
    let before_10014 = prof.inventory.count_by_template(10_014);
    let before_17004 = prof.inventory.count_by_template(17_004);
    let lv_res = prof.hero_level_up_vnsg2(hid, 5, 1_795_500_504).expect("level up hero");
    let after_10014 = prof.inventory.count_by_template(10_014);
    let after_17004 = prof.inventory.count_by_template(17_004);

    // --- I1(b): tmCrossGuildWar.useVoucher grants TM-only 5_209_005 into shared Mainline bag_ware_house[690001] ---
    let (w_perm, mut s_perm, d_perm) = make_world(&base_dir, false, "i1_tm");
    let tok = s_perm.session_token.clone();
    let _ = w_perm.handle_rpc(
        &mut s_perm,
        &ProtoRpcRequest::with_seq_id("tmCrossGuildWar.useVoucher", 10u64, vec![ProtoValue::Int(1)], tok.as_str()),
    );
    let bag_out = w_perm.handle_rpc(
        &mut s_perm,
        &ProtoRpcRequest::with_seq_id("bag.bagInfo", 11u64, vec![], tok.as_str()),
    );
    let wh_690001_tid = bag_out.caller_envelopes[0]
        .ret
        .get_field("bag_ware_house")
        .and_then(|w| w.get_field("690001"))
        .and_then(|it| it.get_field("item_template_id"))
        .and_then(ProtoValue::as_i64)
        .unwrap_or(-1);

    // --- I2: Interval partition & dual-bag divergences ---
    let i2_40001 = format!("{:?}", classify_template_id(40_001));
    let i2_1500001 = format!("{:?}", classify_template_id(1_500_001));
    let i2_1800001 = format!("{:?}", classify_template_id(1_800_001));
    let i2_60001_player = format!("{:?}", classify_template_id(60_001));
    let i2_60001_gp = format!("{:?}", BagCategory::from_template_id(60_001));
    let i2_800001_gp_stack = BagCategory::from_template_id(800_001).is_stackable();

    // --- I3: htid 283 & 501 accepted by is_valid_hero_htid with unvalidated skill IDs ---
    let h283_valid = is_valid_hero_htid(283);
    let h501_valid = is_valid_hero_htid(501);
    let e283 = hero_skill_entry_by_htid(283).expect("entry 283");
    let e501 = hero_skill_entry_by_htid(501).expect("entry 501");
    let c283 = e283.com_atk.unwrap_or(0);
    let a283 = e283.angry_atk.unwrap_or(0);
    let c501 = e501.com_atk.unwrap_or(0);
    let a501 = e501.angry_atk.unwrap_or(0);
    let sk_28302_in_db = VALIDATED_SKILL_IDS.binary_search(&c283).is_ok();
    let sk_28301_in_db = VALIDATED_SKILL_IDS.binary_search(&a283).is_ok();
    let sk_50102_in_db = VALIDATED_SKILL_IDS.binary_search(&c501).is_ok();
    let sk_50101_in_db = VALIDATED_SKILL_IDS.binary_search(&a501).is_ok();

    // --- I5: AMF3 mixed array & object-reference failures ---
    let mixed_arr_hex = "0903036b06037601060361";
    let cat_reencoded_hex = to_hex(&cat_encode(&cat_decode(&from_hex(mixed_arr_hex)).unwrap()));
    let gp_reencoded_hex = to_hex(&gp_encode_amf3(&gp_decode_amf3(&from_hex(mixed_arr_hex)).unwrap()));
    let shared_ref_hex = "0905010a0b0103780409010a02";
    let gp_shared_ref_err = gp_decode_amf3(&from_hex(shared_ref_hex)).unwrap_err().to_string();
    let cat_trait_ref_err = cat_decode(&from_hex("0905010a1307466f6f036104010a010402")).unwrap_err().to_string();

    // --- I6: --strict-rpc rejection vs permissive {} fallback ---
    let (w_strict, mut s_strict, d_strict) = make_world(&base_dir, true, "i6_st");
    let tok_st = s_strict.session_token.clone();
    let st_sweep = w_strict.handle_rpc(
        &mut s_strict,
        &ProtoRpcRequest::with_seq_id("timeMachineCopy.oneKeySweepCopy", 20u64, vec![], tok_st.as_str()),
    );
    let st_sweep_err = st_sweep.caller_envelopes[0].err.clone();
    let perm_sweep = w_perm.handle_rpc(
        &mut s_perm,
        &ProtoRpcRequest::with_seq_id("timeMachineCopy.oneKeySweepCopy", 21u64, vec![], tok.as_str()),
    );
    let perm_sweep_ret = format!("{:?}", perm_sweep.caller_envelopes[0].ret);

    // --- I7: tmChat.sendCrossGuild emits re.chat.getMsg instead of re.tmChat.getMsg ---
    let tm_chat_out = w_perm.handle_rpc(
        &mut s_perm,
        &ProtoRpcRequest::with_seq_id(
            "tmChat.sendCrossGuild",
            30u64,
            vec![ProtoValue::String("/gold 100".into())],
            tok.as_str(),
        ),
    );
    let tm_chat_pushes: Vec<String> = tm_chat_out
        .caller_envelopes
        .iter()
        .filter_map(|e| e.callback_name.as_deref()).map(|cb| format!("\"{}\"", json_esc(cb)))
        .collect();

    // --- I16: RewardEntry::Hero emits price_type=10 (TOWER_COIN) ---
    let hero_reward_dto = format!("{:?}", RewardEntry::Hero { htid: 101, count: 1 }.to_triplet_dto());
    let soul_reward_dto = format!("{:?}", RewardEntry::HeroSoul(500).to_triplet_dto());
    let arena_reward_dto = format!("{:?}", RewardEntry::ArenaCoin(250).to_triplet_dto());

    // --- I17: tmSwitchFunc.getSwitch & switchfunc.getSwitch at Lv 200 ---
    let _ = w_perm.handle_rpc(
        &mut s_perm,
        &ProtoRpcRequest::with_seq_id(
            "chat.sendWorld",
            40u64,
            vec![ProtoValue::String("/level 200".into())],
            tok.as_str(),
        ),
    );
    let tm_sw_st = w_strict.handle_rpc(
        &mut s_strict,
        &ProtoRpcRequest::with_seq_id("tmSwitchFunc.getSwitch", 41u64, vec![], tok_st.as_str()),
    );
    let tm_sw_perm = w_perm.handle_rpc(
        &mut s_perm,
        &ProtoRpcRequest::with_seq_id("tmSwitchFunc.getSwitch", 42u64, vec![], tok.as_str()),
    );
    let main_sw_perm = w_perm.handle_rpc(
        &mut s_perm,
        &ProtoRpcRequest::with_seq_id("switchfunc.getSwitch", 43u64, vec![], tok.as_str()),
    );
    let tm_sw_perm_len = match &tm_sw_perm.caller_envelopes[0].ret {
        ProtoValue::Array { dense, .. } => dense.len(),
        _ => 999,
    };
    let main_sw_perm_len = match &main_sw_perm.caller_envelopes[0].ret {
        ProtoValue::Array { dense, .. } => dense.len(),
        _ => 0,
    };

    let _ = fs::remove_dir_all(&d_perm);
    let _ = fs::remove_dir_all(&d_strict);

    let json = format!(
        "{{\n  \"I1\": {{\n    \"empty_bag_err\": \"{}\",\n    \"before_10014\": {before_10014},\n    \"after_10014\": {after_10014},\n    \"before_17004\": {before_17004},\n    \"after_17004\": {after_17004},\n    \"new_hero_lv\": {},\n    \"bag_ware_house_690001_tid\": {wh_690001_tid}\n  }},\n  \"I2\": {{\n    \"tid_40001\": \"{}\",\n    \"tid_1500001\": \"{}\",\n    \"tid_1800001\": \"{}\",\n    \"tid_60001_player\": \"{}\",\n    \"tid_60001_gameplay\": \"{}\",\n    \"tid_800001_gameplay_stackable\": {i2_800001_gp_stack}\n  }},\n  \"I3\": {{\n    \"htid_283_valid\": {h283_valid},\n    \"htid_501_valid\": {h501_valid},\n    \"htid_283_skills\": [{c283}, {a283}],\n    \"htid_283_skills_in_db\": [{sk_28302_in_db}, {sk_28301_in_db}],\n    \"htid_501_skills\": [{c501}, {a501}],\n    \"htid_501_skills_in_db\": [{sk_50102_in_db}, {sk_50101_in_db}]\n  }},\n  \"I5\": {{\n    \"mixed_arr_input_hex\": \"{mixed_arr_hex}\",\n    \"catalog_reencoded_hex\": \"{cat_reencoded_hex}\",\n    \"gameplay_reencoded_hex\": \"{gp_reencoded_hex}\",\n    \"gameplay_shared_ref_err\": \"{}\",\n    \"catalog_trait_ref_err\": \"{}\"\n  }},\n  \"I6\": {{\n    \"strict_sweep_err\": \"{}\",\n    \"permissive_sweep_ret\": \"{}\"\n  }},\n  \"I7\": {{\n    \"tm_chat_emitted_pushes\": [{}]\n  }},\n  \"I16\": {{\n    \"hero_reward_dto\": \"{}\",\n    \"soul_reward_dto\": \"{}\",\n    \"arena_reward_dto\": \"{}\"\n  }},\n  \"I17\": {{\n    \"tm_switch_strict_err\": \"{}\",\n    \"tm_switch_perm_len\": {tm_sw_perm_len},\n    \"main_switch_perm_len_at_lv200\": {main_sw_perm_len}\n  }}\n}}\n",
        json_esc(&empty_err),
        lv_res.newlv,
        json_esc(&i2_40001),
        json_esc(&i2_1500001),
        json_esc(&i2_1800001),
        json_esc(&i2_60001_player),
        json_esc(&i2_60001_gp),
        json_esc(&gp_shared_ref_err),
        json_esc(&cat_trait_ref_err),
        json_esc(&st_sweep_err),
        json_esc(&perm_sweep_ret),
        tm_chat_pushes.join(", "),
        json_esc(&hero_reward_dto),
        json_esc(&soul_reward_dto),
        json_esc(&arena_reward_dto),
        json_esc(&tm_sw_st.caller_envelopes[0].err),
    );
    print!("{json}");
}
