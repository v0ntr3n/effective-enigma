//! Universal generative Property-Based Test (PBT) & automatic counterexample-shrinking suite
//! guarding historical bug families (`#3`, `#10`, `ZD-07`, `I1`, `I3`, `I7`, `I16`, `I17`) across
//! `gserver`, `gserver-player`, `gserver-gameplay`, `gserver-data`, and `gserver-protocol`.

use std::sync::Arc;
use std::time::{SystemTime, UNIX_EPOCH};

use gserver::{ConnectionSession, DaemonConfig, ServerWorld};
use gserver_data::{
    is_valid_hero_htid, is_validated_skill_id, resolve_hero_battle_skills_with_awake,
};
use gserver_gameplay::engine::rewrite_push_for_tm;
use gserver_gameplay::mail::RewardEntry;
use gserver_gameplay::protocol::{DtoValue, PushPacket};
use gserver_http::{MapiService, ServerConfig as HttpMapiConfig};
use gserver_player::bag::BagType;
use gserver_player::{CurrencyType, PlayerProfile, StarterPackConfig, MAX_LUA_SAFE_INT};
use gserver_protocol::{RpcRequest, Value};

struct SplitMix64(u64);

impl SplitMix64 {
    const fn new(seed: u64) -> Self {
        Self(seed)
    }

    fn next_u64(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9e37_79b9_7f4a_7c15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xbf58_476d_1ce4_e5b9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94d0_49bb_1331_11eb);
        z ^ (z >> 31)
    }

    fn range_u64(&mut self, lo: u64, hi: u64) -> u64 {
        if hi <= lo {
            return lo;
        }
        let span = hi - lo;
        if span == u64::MAX {
            self.next_u64()
        } else {
            lo + (self.next_u64() % (span + 1))
        }
    }
}

fn shrink_u64(val: u64, mut fails: impl FnMut(u64) -> bool) -> u64 {
    if val == 0 || fails(0) {
        return 0;
    }
    let mut lo = 0u64;
    let mut hi = val;
    while hi - lo > 1 {
        let mid = lo + (hi - lo) / 2;
        if fails(mid) {
            hi = mid;
        } else {
            lo = mid;
        }
    }
    hi
}

fn count_template_in_profile(p: &PlayerProfile, tid: u32) -> u32 {
    p.inventory
        .bags
        .values()
        .flat_map(|sub| sub.values())
        .filter(|it| it.item_template_id == tid)
        .map(|it| it.item_num)
        .sum()
}

fn first_triplet_type(dto: DtoValue) -> Option<i64> {
    if let DtoValue::Array(items) = dto {
        items.first().and_then(DtoValue::as_i64)
    } else {
        None
    }
}

#[test]
fn pbt_shrinker_converges_to_exact_threshold() {
    let shrunk = shrink_u64(16_266_743_767_398_911_137, |x| x >= 9_007_199_254_682_104);
    assert_eq!(shrunk, 9_007_199_254_682_104);
}

#[test]
fn pbt_zd07_all_currencies_clamp_to_lua_safe_int() {
    let mut rng = SplitMix64::new(0xb0ba_2026_c0ba_1703);
    let sample_currencies = [
        CurrencyType::Copper,
        CurrencyType::Gold,
        CurrencyType::GoldBind,
        CurrencyType::Prestige,
        CurrencyType::ArenaCoin,
        CurrencyType::HeroSoul,
        CurrencyType::JewelNum,
        CurrencyType::AwakeArmCoin,
        CurrencyType::ClanContri,
        CurrencyType::GuildPoint,
        CurrencyType::WorldCoin,
        CurrencyType::WorldTeamCoin,
    ];
    for trial in 0..300u64 {
        let grant = match trial % 4 {
            0 => rng.range_u64(0, 1_000_000),
            1 => MAX_LUA_SAFE_INT - rng.range_u64(0, 250),
            2 => MAX_LUA_SAFE_INT + rng.range_u64(1, 50_000),
            _ => u64::MAX - rng.range_u64(0, 1_000),
        };
        let mut p = PlayerProfile::new_character(
            80_000 + trial,
            "pid_pbt",
            "2900161",
            (1 + (trial % 2)) as u32,
            "SafeIntPbt",
            1_795_500_000,
            &StarterPackConfig::default(),
        )
        .expect("new_character");
        for &cty in &sample_currencies {
            p.grant_currency(cty, grant, 1_795_500_001);
            let bal = p.currency(cty);
            assert!(
                bal <= MAX_LUA_SAFE_INT,
                "Currency {cty:?} exceeded MAX_LUA_SAFE_INT: {bal}"
            );
        }
    }
}

#[test]
fn pbt_i1_hero_exp_books_preserve_treasure_stones_and_tm_warehouse_isolation() {
    let mut rng = SplitMix64::new(0x1111_2026_aaaa_5555);
    for trial in 0..120u64 {
        let mut p = PlayerProfile::new_character(
            90_000 + trial,
            "pid_i1",
            "2900161",
            1,
            "TreasureGuard",
            1_795_500_000,
            &StarterPackConfig::default(),
        )
        .expect("new_character");
        p.level = 80;
        let stones_10012 = (rng.next_u64() % 7 + 1) as u32;
        let stones_10014 = (rng.next_u64() % 7 + 1) as u32;
        p.add_item(10_012, stones_10012, 1_795_500_010).unwrap();
        p.add_item(10_014, stones_10014, 1_795_500_010).unwrap();
        p.add_item(17_004, 10, 1_795_500_010).unwrap();
        p.add_item(5_209_005, 2, 1_795_500_010).unwrap();

        let target_hid = *p
            .heroes
            .iter()
            .find(|(_, h)| !gserver_data::is_protagonist_htid(h.htid))
            .map(|(k, _)| k)
            .expect("companion hero");
        let add_lv = (rng.next_u64() % 5 + 1) as u32;
        p.hero_level_up_vnsg2(target_hid, add_lv, 1_795_500_020)
            .expect("hero_level_up_vnsg2");

        assert_eq!(count_template_in_profile(&p, 10_012), stones_10012);
        assert_eq!(count_template_in_profile(&p, 10_014), stones_10014);

        let main_bag = p.inventory.to_vnsg2_bag_info();
        let tm_bag = p.inventory.to_vnsg2_tm_bag_info();
        let wh_key = BagType::WareHouse.vnsg2_key();
        assert_eq!(
            main_bag
                .get(wh_key)
                .and_then(|v| v.as_object())
                .map(|m| m.len()),
            Some(0),
            "Mainline bag.bagInfo must omit TM-only WareHouse items"
        );
        assert_eq!(
            tm_bag
                .get(wh_key)
                .and_then(|v| v.as_object())
                .map(|m| m.len()),
            Some(1),
            "TM tmBag.bagInfo must include WareHouse items"
        );
    }
}

#[test]
fn pbt_i3_i7_i16_i17_cross_system_invariants() {
    // I3: Unvalidated skill heroes 283 & 501 rejected; all valid heroes resolve validated skill IDs
    assert!(!is_valid_hero_htid(283));
    assert!(!is_valid_hero_htid(501));
    for htid in 1..=120_000u32 {
        if is_valid_hero_htid(htid) {
            let res = resolve_hero_battle_skills_with_awake(htid, 0);
            assert!(is_validated_skill_id(res.normal_skill_id));
            assert!(is_validated_skill_id(res.rage_skill_id));
        }
    }

    // I7: TM S2C push rewrites
    for (src_cb, exp_cb) in [
        ("re.reward.new", "re.tmReward.new"),
        ("dailytask.updateTask", "tmDailytask.updateTask"),
        (
            "sc.achievements.getNewAchievement",
            "sc.tmAchievements.getNewAchievement",
        ),
    ] {
        let mut pkt = PushPacket::new(src_cb, DtoValue::Null, 1_795_500_000);
        rewrite_push_for_tm(&mut pkt);
        assert_eq!(pkt.callback_name, exp_cb);
    }

    // I16: PriceTypeConst alignment (Hero=5, ArenaCoin=9, HeroSoul=15)
    assert_eq!(
        first_triplet_type(RewardEntry::HeroSoul(50).to_triplet_dto()),
        Some(15)
    );
    assert_eq!(
        first_triplet_type(RewardEntry::ArenaCoin(50).to_triplet_dto()),
        Some(9)
    );
    assert_eq!(
        first_triplet_type(
            RewardEntry::Hero {
                htid: 10001,
                count: 1
            }
            .to_triplet_dto()
        ),
        Some(5)
    );

    // I17: tmSwitchFunc.getSwitch under --strict-rpc
    let nanos = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap()
        .as_nanos();
    let dir = std::env::temp_dir().join(format!("cobalt_pbt_i17_{nanos}"));
    std::fs::create_dir_all(&dir).unwrap();
    let mut cfg = DaemonConfig::strict_all(dir.clone());
    cfg.verify_tickets = false;
    cfg.strict_rpc = true;
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
    let world = ServerWorld::open(cfg, mapi).unwrap();

    let mut session = ConnectionSession {
        authenticated_pid: Some("pid_i17".into()),
        qid: "pid_i17".into(),
        group_id: "2900161".into(),
        logged_in_uid: None,
        session_token: "0".into(),
        session_epoch: 0,
        is_tm: false,
        is_royal_city: false,
        is_secondary_channel: false,
    };
    let _ = world.handle_rpc(
        &mut session,
        &RpcRequest::new(
            "user.login",
            vec![Value::map([
                ("pid", Value::String("pid_i17".into())),
                ("qid", Value::String("pid_i17".into())),
                ("serverID", Value::String("game2900161".into())),
            ])],
            "0",
            "cb_login",
        ),
    );
    let tok = session.session_token.clone();
    let _ = world.handle_rpc(
        &mut session,
        &RpcRequest::new(
            "user.createUser",
            vec![Value::Int(1), Value::String("PbtSwitchHero".into())],
            &tok,
            "cb_create",
        ),
    );
    let tok = session.session_token.clone();
    let b4 = world.handle_rpc(
        &mut session,
        &RpcRequest::new("user.getUserBeforLogin", vec![], &tok, "cb_b4"),
    );
    let uid = b4.caller_envelopes[0]
        .ret
        .get_field("uid")
        .and_then(Value::as_i64)
        .expect("uid from getUserBeforLogin");
    let tok = session.session_token.clone();
    let _ = world.handle_rpc(
        &mut session,
        &RpcRequest::new(
            "user.userLogin",
            vec![Value::Int(uid as i32)],
            &tok,
            "cb_ulogin",
        ),
    );

    let tok = session.session_token.clone();
    let sw_reply = world.handle_rpc(
        &mut session,
        &RpcRequest::new("tmSwitchFunc.getSwitch", vec![], &tok, "cb_tmsw"),
    );
    assert_eq!(sw_reply.caller_envelopes[0].err, "ok");
    let _ = std::fs::remove_dir_all(&dir);
}
