use gserver_player::{
    crc32_ieee, BagType, CurrencyType, JsonValue, PlayerError, PlayerProfile, PlayerStore, Realm,
    RefineryDecomposeKind, RefineryRebornKind, StarterPackConfig, WalOp, WriteAheadLog,
};
use std::collections::BTreeMap;
use std::fs::{self, OpenOptions};
use std::io::Write;
use std::path::PathBuf;
use std::sync::atomic::{AtomicU64, Ordering};
static TEST_DIR_SEQ: AtomicU64 = AtomicU64::new(1);
struct TempTestDir {
    path: PathBuf,
}
impl TempTestDir {
    fn new(label: &str) -> Self {
        let id = TEST_DIR_SEQ.fetch_add(1, Ordering::Relaxed);
        let pid = std::process::id();
        let path = std::env::temp_dir().join(format!("gserver_player_test_{label}_{pid}_{id}"));
        let _ = fs::remove_dir_all(&path);
        fs::create_dir_all(&path).expect("create temp test dir");
        Self { path }
    }
}
impl Drop for TempTestDir {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.path);
    }
}
#[test]
fn test_01_json_roundtrip_primitives_escapes_and_surrogate_pairs() {
    let raw = r#"{
        "null_v": null,
        "bool_t": true,
        "bool_f": false,
        "neg": -9876543210,
        "big_u64": 18446744073709551610,
        "float_v": 12.5e2,
        "escaped": "line1\nline2\t\"quote\"\\slash\/",
        "vietnamese": "Chúa Công Thiếu Niên 3Q",
        "emoji_surrogate": "\uD83D\uDE80"
    }"#;
    let parsed = JsonValue::parse(raw).expect("valid JSON");
    assert_eq!(parsed.get("null_v"), Some(&JsonValue::Null));
    assert_eq!(parsed.get("bool_t").and_then(|v| v.as_bool()), Some(true));
    assert_eq!(parsed.get("bool_f").and_then(|v| v.as_bool()), Some(false));
    assert_eq!(
        parsed.get("neg").and_then(|v| v.as_i64()),
        Some(-9_876_543_210)
    );
    assert_eq!(
        parsed.get("big_u64").and_then(|v| v.as_u64()),
        Some(18_446_744_073_709_551_610)
    );
    assert_eq!(parsed.get("float_v").and_then(|v| v.as_f64()), Some(1250.0));
    assert_eq!(
        parsed.get("emoji_surrogate").and_then(|v| v.as_str()),
        Some("🚀")
    );
    let compact = parsed.to_json_string();
    let reparsed = JsonValue::parse(&compact).expect("reparse compact");
    assert_eq!(parsed, reparsed);
    let pretty = parsed.to_json_pretty();
    let reparsed_pretty = JsonValue::parse(&pretty).expect("reparse pretty");
    assert_eq!(parsed, reparsed_pretty);
}
#[test]
fn test_03_json_deterministic_key_sorting_and_depth_guard() {
    let mut m = BTreeMap::new();
    m.insert("z_key".to_string(), JsonValue::from(1u32));
    m.insert("a_key".to_string(), JsonValue::from(2u32));
    m.insert("m_key".to_string(), JsonValue::from(3u32));
    let s = JsonValue::Object(m).to_json_string();
    assert_eq!(s, r#"{"a_key":2,"m_key":3,"z_key":1}"#);
    let deep = "[".repeat(140) + &"]".repeat(140);
    assert!(
        JsonValue::parse(&deep).is_err(),
        "excessive nesting must be rejected cleanly"
    );
}
#[test]
fn test_04_crc32_ieee_standard_check_vector() {
    assert_eq!(crc32_ieee(b"123456789"), 0xCBF4_3926);
    assert_ne!(crc32_ieee(b"123456789"), crc32_ieee(b"123456780"));
}
#[test]
fn test_10_vnsg2_formation_position_info_no_zero_hids_and_non_nil_subtables() {
    let cfg = StarterPackConfig::default();
    let p =
        PlayerProfile::new_character(52592, "pid_a", "2900161", 1, "LưuBị", 1_700_000_000, &cfg)
            .unwrap();
    let pos_info = p.formation.to_vnsg2_position_info(&p.heroes);
    let obj = pos_info.as_object().unwrap();
    let pos_map = obj.get("position").and_then(|v| v.as_object()).unwrap();
    let all_heros = obj.get("allHeros").and_then(|v| v.as_object()).unwrap();
    assert_eq!(pos_map.len(), 2);
    for hid_val in pos_map.values() {
        let hid = hid_val.as_u64().unwrap();
        assert!(hid > 0, "position must never contain hid == 0");
        assert!(
            all_heros.contains_key(&hid.to_string()),
            "every hid in position must exist in allHeros"
        );
    }
    for arr_key in ["arming", "spirit", "yanWu", "brochure", "soulSkill"] {
        assert_eq!(
            obj.get(arr_key).and_then(|v| v.as_array()).unwrap().len(),
            6,
            "{arr_key} must be 6-element array"
        );
    }
    for required_table in [
        "partner",
        "buddy",
        "buddyLevelInfo",
        "bingfu",
        "bingshu",
        "jobSkill",
        "arrCounsellor",
        "godanimal",
        "topanimal",
        "formationBook",
        "attrSkins",
        "protection",
        "soulStone",
        "soulJade",
    ] {
        assert!(
            obj.get(required_table)
                .and_then(|v| v.as_object())
                .is_some(),
            "HeroFormationData.{required_table} must be non-nil object"
        );
    }
    assert!(obj.get("jointSkill").and_then(|v| v.as_array()).is_some());
    assert_eq!(
        obj.get("squad").and_then(|v| v.as_array()).unwrap().len(),
        6
    );
    let f_get = p.formation.to_vnsg2_formation_get();
    let grid = f_get.get("formation").and_then(|v| v.as_object()).unwrap();
    assert_eq!(
        grid.get("3").and_then(|v| v.as_u64()),
        Some(p.protagonist_hid)
    );
}
#[test]
fn test_14_currency_grant_consume_and_insufficient_balance_atomicity() {
    let cfg = StarterPackConfig::default();
    let mut p =
        PlayerProfile::new_character(52592, "pid_a", "2900161", 1, "LữBố", 1_700_000_000, &cfg)
            .unwrap();
    let start_gold = p.currency(CurrencyType::Gold);
    assert_eq!(
        p.grant_currency(CurrencyType::Gold, 1_112, 1_700_000_010),
        start_gold + 1_112
    );
    assert_eq!(
        p.consume_currency(CurrencyType::Gold, 10_000, 1_700_000_020)
            .unwrap(),
        start_gold + 1_112 - 10_000
    );
    let rev_before = p.revision;
    let err = p
        .consume_currency(CurrencyType::Gold, 999_999_999, 1_700_000_030)
        .unwrap_err();
    assert!(matches!(err, PlayerError::InsufficientCurrency { .. }));
    assert_eq!(p.revision, rev_before);
}
#[test]
fn test_18_bag_remove_by_gid_and_by_template_atomic_rollback_on_shortfall() {
    let mut cfg = StarterPackConfig::default();
    cfg.starter_items.clear();
    let mut p = PlayerProfile::new_character(
        52592,
        "pid_a",
        "2900161",
        1,
        "HoàngTrung",
        1_700_000_000,
        &cfg,
    )
    .unwrap();
    p.add_item(101_301, 3, 100).unwrap();
    assert_eq!(p.inventory.count_by_template(101_301), 3);
    let err = p.remove_item_by_template(101_301, 4).unwrap_err();
    assert!(matches!(err, PlayerError::InsufficientItemCount { .. }));
    assert_eq!(p.inventory.count_by_template(101_301), 3);
    let removed = p.remove_item_by_template(101_301, 2).unwrap();
    assert_eq!(removed.len(), 2);
    assert_eq!(p.inventory.count_by_template(101_301), 1);
}
#[test]
fn test_24_squad_set_unset_swap_and_protagonist_irremovable_invariant() {
    let cfg = StarterPackConfig::default();
    let mut p =
        PlayerProfile::new_character(52592, "pid_a", "2900161", 1, "TônSách", 1_700_000_000, &cfg)
            .unwrap();
    assert!(matches!(
        p.unset_squad_slot(1).unwrap_err(),
        PlayerError::ProtagonistCannotBeRemoved { .. }
    ));
    let h3 = p.summon_hero(301, 10).unwrap();
    assert!(matches!(
        p.set_squad_slot(1, h3).unwrap_err(),
        PlayerError::ProtagonistCannotBeRemoved { .. }
    ));
    p.swap_squad_slots(1, 2).unwrap();
    assert_eq!(p.formation.position.get(&2), Some(&p.protagonist_hid));
    p.set_squad_slot(3, h3).unwrap();
    assert_eq!(p.formation.position.get(&3), Some(&h3));
    assert_eq!(p.unset_squad_slot(3).unwrap(), h3);
    assert!(!p.formation.position.contains_key(&3));
}
#[test]
fn test_25_squad_and_partner_reject_duplicate_hero_template_htid() {
    let cfg = StarterPackConfig::default();
    let mut p = PlayerProfile::new_character(
        52592,
        "pid_a",
        "2900161",
        1,
        "QuáchGia",
        1_700_000_000,
        &cfg,
    )
    .unwrap();
    let dup_426 = p.summon_hero(426, 1).unwrap();
    assert!(matches!(
        p.set_squad_slot(3, dup_426).unwrap_err(),
        PlayerError::DuplicateHeroTemplateInSquad { htid: 426 }
    ));
    assert!(matches!(
        p.set_partner_slot(1, dup_426).unwrap_err(),
        PlayerError::DuplicateHeroTemplateInSquad { htid: 426 }
    ));
    let unique_partner = p.summon_hero(205, 1).unwrap();
    p.open_partner_slot(2).unwrap();
    p.set_partner_slot(2, unique_partner).unwrap();
    assert_eq!(p.formation.partner.get(&2), Some(&unique_partner));
}
#[test]
fn test_29_store_end_to_end_persistence_reload_accounts_and_players_json() {
    let dir = TempTestDir::new("e2e_persist");
    let data_dir = dir.path.join("data");
    let created_uid = {
        let mut store = PlayerStore::open(&data_dir, StarterPackConfig::default()).unwrap();
        store
            .register_account(
                "636df6782106606d",
                "124383197",
                "kaiaoaoa",
                "tok_xyz",
                1_700_000_000,
            )
            .unwrap();
        assert_eq!(
            store
                .get_user_before_login("636df6782106606d", "2900161")
                .unwrap(),
            JsonValue::empty_object()
        );
        let player = store
            .create_character("636df6782106606d", "2900161", 1, "Kaiaoaoa", 1_700_000_010)
            .unwrap();
        store
            .mutate_player(player.uid, 1_700_000_020, |p| {
                p.grant_currency(CurrencyType::Gold, 10_000, 1_700_000_020);
                p.set_user_config("skip_anim", JsonValue::from(1u32))?;
                Ok(())
            })
            .unwrap();
        assert!(data_dir.join("accounts.json").exists());
        assert!(data_dir
            .join("players")
            .join(format!("{}.json", player.uid))
            .exists());
        player.uid
    };
    let reopened = PlayerStore::open(&data_dir, StarterPackConfig::default()).unwrap();
    let loaded = reopened.get_player(created_uid).expect("reloaded player");
    assert_eq!(loaded.uname, "Kaiaoaoa");
    assert_eq!(loaded.currency(CurrencyType::Gold), 68_888);
    assert_eq!(
        loaded.va_config.get("skip_anim").and_then(|v| v.as_u64()),
        Some(1)
    );
    let summaries = reopened
        .list_character_summaries("636df6782106606d")
        .unwrap();
    assert_eq!(summaries.len(), 1);
}
#[test]
fn test_30_store_transactional_rollback_leaves_disk_and_memory_untouched_on_error() {
    let dir = TempTestDir::new("tx_rollback");
    let data_dir = dir.path.join("data");
    let mut store = PlayerStore::open(&data_dir, StarterPackConfig::default()).unwrap();
    store
        .register_account("pid_tx", "qid_1", "tx_user", "tok", 1_700_000_000)
        .unwrap();
    let player = store
        .create_character("pid_tx", "2900161", 1, "TxHero", 1_700_000_001)
        .unwrap();
    let gold_before = player.currency(CurrencyType::Gold);
    let err = store
        .mutate_player(player.uid, 1_700_000_010, |p| {
            p.grant_currency(CurrencyType::Gold, 50_000, 1_700_000_010);
            p.consume_currency(CurrencyType::Copper, 999_999_999_999, 1_700_000_010)?;
            Ok(())
        })
        .unwrap_err();
    assert!(matches!(err, PlayerError::InsufficientCurrency { .. }));
    assert_eq!(
        store
            .get_player(player.uid)
            .unwrap()
            .currency(CurrencyType::Gold),
        gold_before
    );
    let reopened = PlayerStore::open(&data_dir, StarterPackConfig::default()).unwrap();
    assert_eq!(
        reopened
            .get_player(player.uid)
            .unwrap()
            .currency(CurrencyType::Gold),
        gold_before
    );
}
#[test]
fn test_31_crash_recovery_replays_committed_wal_when_player_snapshot_missed_write() {
    let dir = TempTestDir::new("wal_replay");
    let data_dir = dir.path.join("data");
    let uid = {
        let mut store = PlayerStore::open(&data_dir, StarterPackConfig::default()).unwrap();
        store
            .register_account("pid_wal", "qid_wal", "wal_user", "tok", 1_700_000_000)
            .unwrap();
        let p = store
            .create_character("pid_wal", "2900161", 1, "WalGeneral", 1_700_000_005)
            .unwrap();
        p.uid
    };
    {
        let stale_disk_txt =
            fs::read_to_string(data_dir.join("players").join(format!("{uid}.json"))).unwrap();
        let mut advanced_player =
            PlayerProfile::from_storage_json(&JsonValue::parse(&stale_disk_txt).unwrap()).unwrap();
        advanced_player.grant_currency(CurrencyType::Gold, 777_000, 1_700_000_999);
        let new_hid = advanced_player.summon_hero(207, 50).unwrap();
        assert!(new_hid > 0);
        let wal_path = data_dir.join("wal").join("operations.wal");
        let (mut wal, _) = WriteAheadLog::open_and_recover(&wal_path).unwrap();
        wal.append(
            1_700_000_999,
            WalOp::UpsertPlayer(Box::new(advanced_player)),
        )
        .unwrap();
    }
    let recovered = PlayerStore::open(&data_dir, StarterPackConfig::default()).unwrap();
    assert!(recovered.last_recovery_report().replayed_wal_players >= 1);
    let p = recovered.get_player(uid).unwrap();
    assert_eq!(p.currency(CurrencyType::Gold), 58_888 + 777_000);
    assert!(p.heroes.values().any(|h| h.htid == 207 && h.level == 50));
}
#[test]
fn test_32_crash_recovery_truncates_torn_wal_tail_and_cleans_orphan_tmp_files() {
    let dir = TempTestDir::new("torn_wal");
    let data_dir = dir.path.join("data");
    let uid = {
        let mut store = PlayerStore::open(&data_dir, StarterPackConfig::default()).unwrap();
        store
            .register_account("pid_torn", "qid_torn", "torn_user", "tok", 1_700_000_000)
            .unwrap();
        store
            .create_character("pid_torn", "2900161", 2, "TornTest", 1_700_000_010)
            .unwrap()
            .uid
    };
    let orphan_a = data_dir.join(".accounts.json.tmp.9999.1");
    let orphan_b = data_dir
        .join("players")
        .join(format!(".{uid}.json.tmp.9999.2"));
    fs::write(&orphan_a, b"{\"partial_garbage\":").unwrap();
    fs::write(&orphan_b, b"{\"partial_player\":").unwrap();
    let wal_path = data_dir.join("wal").join("operations.wal");
    {
        let mut wf = OpenOptions::new().append(true).open(&wal_path).unwrap();
        wf.write_all(b"{\"seq\":999,\"ts\":1700000999,\"op\":\"upsert_player\",\"crc32\":123")
            .unwrap();
        wf.sync_all().unwrap();
    }
    let reopened = PlayerStore::open(&data_dir, StarterPackConfig::default()).unwrap();
    let rep = reopened.last_recovery_report();
    assert_eq!(rep.cleaned_orphan_tmp_files, 2);
    assert!(rep.truncated_corrupt_wal_bytes > 0);
    assert!(!orphan_a.exists());
    assert!(!orphan_b.exists());
    assert_eq!(reopened.get_player(uid).unwrap().uname, "TornTest");
}
#[test]
fn test_38_bag_delta_emits_empty_json_object_on_zero_stack_or_deletion() {
    let mut cfg = StarterPackConfig::default();
    cfg.starter_items.clear();
    let mut p = PlayerProfile::new_character(
        70002,
        "pid_38",
        "2900161",
        1,
        "DeltaTest",
        1_700_000_000,
        &cfg,
    )
    .unwrap();
    let (items, add_delta) = p.add_item_with_delta(10_010, 5, 100).unwrap();
    let gid = items[0].gid;
    let gid_str = gid.to_string();
    let add_payload = add_delta.to_bag_update_payload();
    assert_eq!(
        add_payload.as_array().unwrap()[0]
            .get(&gid_str)
            .and_then(|v| v.get("item_num"))
            .and_then(|v| v.as_u64()),
        Some(5)
    );
    let (_, part_delta) = p.remove_item_by_gid_with_delta(gid, 3).unwrap();
    assert_eq!(
        part_delta.to_bag_update_payload().as_array().unwrap()[0]
            .get(&gid_str)
            .and_then(|v| v.get("item_num"))
            .and_then(|v| v.as_u64()),
        Some(2)
    );
    let (_, del_delta) = p.remove_item_by_gid_with_delta(gid, 2).unwrap();
    let del_payload = del_delta.to_bag_update_payload();
    let slot_val = del_payload.as_array().unwrap()[0]
        .get(&gid_str)
        .expect("gid key present in deletion delta");
    assert_eq!(slot_val, &JsonValue::empty_object());
}
#[test]
fn test_43_furnace_refinery_decompose_heroes_arm_treasure_awake_pet_spirit_godarm_soulskill() {
    let mut cfg = StarterPackConfig::default();
    cfg.starter_items.clear();
    let mut p =
        PlayerProfile::new_character(70007, "pid_43", "2900161", 1, "Melter", 1_700_000_000, &cfg)
            .unwrap();
    let deployed_comp = p.formation.position[&2];
    assert!(matches!(
        p.refinery_decompose(
            RefineryDecomposeKind::Heroes,
            &[p.protagonist_hid],
            false,
            100
        )
        .unwrap_err(),
        PlayerError::ProtagonistCannotBeRemoved { .. }
    ));
    assert!(matches!(
        p.refinery_decompose(RefineryDecomposeKind::Heroes, &[deployed_comp], false, 100)
            .unwrap_err(),
        PlayerError::ResourceLockedOrDeployed(_)
    ));
    let fodder_hid = p.summon_hero(103, 15).unwrap();
    p.heroes.get_mut(&fodder_hid).unwrap().evolve_level = 2;
    let preview = p
        .refinery_decompose(RefineryDecomposeKind::Heroes, &[fodder_hid], true, 105)
        .unwrap();
    assert!(
        p.heroes.contains_key(&fodder_hid),
        "preview must not delete hero"
    );
    assert!(
        preview
            .reward_dict
            .get("soul")
            .and_then(|v| v.as_u64())
            .unwrap()
            > 0
    );
    let soul_0 = p.currency(CurrencyType::HeroSoul);
    let dec_hero = p
        .refinery_decompose(RefineryDecomposeKind::Heroes, &[fodder_hid], false, 110)
        .unwrap();
    assert!(!p.heroes.contains_key(&fodder_hid));
    assert!(p.currency(CurrencyType::HeroSoul) > soul_0);
    assert_eq!(p.inventory.count_by_template(10_010), 100);
    assert!(dec_hero
        .reward_dict
        .get("item")
        .unwrap()
        .as_object()
        .is_some());
    let arm = p.add_item(112_001, 1, 115).unwrap()[0].clone();
    p.reinforce_arm_vnsg2(arm.item_id, false, 116).unwrap();
    let dec_arm = p
        .refinery_decompose(RefineryDecomposeKind::Arm, &[arm.item_id], false, 120)
        .unwrap();
    assert!(dec_arm.bag_deltas.removed_gids.contains(&arm.gid));
    assert!(dec_arm.reward_currencies[&CurrencyType::Copper] > 5_000);
    let sp = p.add_item(200_101, 1, 125).unwrap()[0].clone();
    let dec_sp = p
        .refinery_decompose(
            RefineryDecomposeKind::ResolveSpirit,
            &[sp.item_id],
            false,
            130,
        )
        .unwrap();
    assert!(dec_sp.reward_currencies[&CurrencyType::SpiritCoin] >= 200);
    let ss = p.add_item(1_400_001, 1, 135).unwrap()[0].clone();
    let ss_prev = p
        .refinery_decompose(RefineryDecomposeKind::SoulSkill, &[ss.item_id], true, 136)
        .unwrap();
    assert!(p.inventory.get_by_gid(ss.gid).is_some());
    assert!(!ss_prev.reward_triplets.as_array().unwrap().is_empty());
    let ss_commit = p
        .refinery_decompose(RefineryDecomposeKind::SoulSkill, &[ss.item_id], false, 137)
        .unwrap();
    assert!(ss_commit.bag_deltas.removed_gids.contains(&ss.gid));
}
#[test]
fn test_44_furnace_refinery_reborn_hero_arm_treasure_awake_spirit_pet_godarm_pill_dress() {
    let mut cfg = StarterPackConfig::default();
    cfg.starter_items.clear();
    let mut p = PlayerProfile::new_character(
        70008,
        "pid_44",
        "2900161",
        1,
        "Reborner",
        1_700_000_000,
        &cfg,
    )
    .unwrap();
    let hid = p.summon_hero(105, 20).unwrap();
    {
        let h = p.heroes.get_mut(&hid).unwrap();
        h.evolve_level = 4;
        h.destiny = 3;
    }
    let gold_before = p.currency(CurrencyType::Gold);
    let rb_hero = p
        .refinery_reborn(RefineryRebornKind::Hero, hid, Some(true), false, 100)
        .unwrap();
    assert_eq!(rb_hero.gold_spent, 50);
    assert_eq!(p.currency(CurrencyType::Gold), gold_before - 50);
    let h_after = &p.heroes[&hid];
    assert_eq!(h_after.level, 1);
    assert_eq!(h_after.evolve_level, 0);
    assert_eq!(
        h_after.destiny, 3,
        "keep_destiny=Some(true) preserves destiny"
    );
    assert_eq!(p.inventory.count_by_template(50_105), 80);
    let arm = p.add_item(101_201, 1, 110).unwrap()[0].clone();
    p.reinforce_arm_vnsg2(arm.item_id, false, 111).unwrap();
    p.add_item(10_012, 10, 112).unwrap();
    let mut mats = BTreeMap::new();
    mats.insert(10_012, 5);
    p.upgrade_arm_vnsg2(arm.item_id, &mats, 113).unwrap();
    let rb_arm = p
        .refinery_reborn(RefineryRebornKind::Arm, arm.item_id, None, false, 115)
        .unwrap();
    assert_eq!(rb_arm.reset_item_id, Some(arm.item_id));
    let arm_reset = p.inventory.get_by_gid(arm.gid).unwrap();
    assert_eq!(
        arm_reset
            .va_item_text
            .get("reinforce_level")
            .and_then(|v| v.as_u64()),
        Some(1)
    );
    assert_eq!(
        arm_reset
            .va_item_text
            .get("progress_level")
            .and_then(|v| v.as_u64()),
        Some(0)
    );
    p.heroes.get_mut(&hid).unwrap().hero_pill_rank = 2;
    let rb_pill = p
        .refinery_reborn(RefineryRebornKind::HeroPill, hid, None, false, 120)
        .unwrap();
    assert_eq!(p.heroes[&hid].hero_pill_rank, 0);
    assert!(rb_pill.reward_items.get(&1_200_101).copied().unwrap_or(0) >= 2);
    assert!(rb_pill.reward_items.get(&1_200_202).copied().unwrap_or(0) >= 2);
    assert!(rb_pill.reward_items.get(&10_029).copied().unwrap_or(0) >= 1_000);
    p.dress_info.insert(1, 4);
    let rb_dress = p
        .refinery_reborn(RefineryRebornKind::Dress, 1, None, false, 125)
        .unwrap();
    assert_eq!(p.dress_info[&1], 1);
    assert_eq!(rb_dress.reward_items.get(&10_015), Some(&30));
    assert_eq!(
        rb_dress.reward_currencies.get(&CurrencyType::Copper),
        Some(&30_000)
    );
}
#[test]
fn test_pillar_2_2_1_tm_scope_hard_isolation_no_mainline_fallback() {
    let dir = TempTestDir::new("tm_scope_hard_isolation");
    let data_dir = dir.path.join("data");
    let mut store = PlayerStore::open(&data_dir, StarterPackConfig::default()).unwrap();
    store
        .register_account(
            "pid_tm_iso_1",
            "qid_tm_1",
            "tm_iso_user_1",
            "tok1",
            1_700_000_000,
        )
        .unwrap();
    store
        .register_account(
            "pid_tm_iso_2",
            "qid_tm_2",
            "tm_iso_user_2",
            "tok2",
            1_700_000_000,
        )
        .unwrap();
    let p1 = store
        .create_character("pid_tm_iso_1", "2900161", 1, "MainlineHeroA", 1_700_000_001)
        .unwrap();
    let p2 = store
        .create_character("pid_tm_iso_2", "2900161", 2, "MainlineHeroB", 1_700_000_002)
        .unwrap();

    // Advance p1 on Mainline
    store
        .mutate_player(p1.uid, 1_700_000_010, |mp| {
            mp.level = 120;
            mp.grant_currency(CurrencyType::Gold, 100_000, 1_700_000_010);
            mp.grant_currency(CurrencyType::Copper, 25_000_000, 1_700_000_010);
            Ok(())
        })
        .unwrap();
    let main_gold_before = store
        .get_player(p1.uid)
        .unwrap()
        .currency(CurrencyType::Gold);
    let main_copper_before = store
        .get_player(p1.uid)
        .unwrap()
        .currency(CurrencyType::Copper);

    // Enable tm_scope BEFORE creating tm_profile
    store.set_tm_scope(true);
    assert!(store.is_tm_scope());

    // 1. get_player MUST return None when tm_profile is None (no Mainline fallback!)
    assert!(store.get_player(p1.uid).is_none());
    assert!(store.get_player(p2.uid).is_none());
    assert!(store
        .get_player_for_account("pid_tm_iso_1", "2900161")
        .is_none());

    // 2. all_players under tm_scope == true MUST NOT return Mainline profiles without tm_profile
    assert_eq!(store.all_players().count(), 0);

    // 3. mutate_player under tm_scope == true without tm_profile MUST fail with TmUserNotCreated ("tm_user_not_created")
    //    and leave Mainline untouched!
    let err = store
        .mutate_player(p1.uid, 1_700_000_020, |tm| {
            tm.level = 99;
            tm.grant_currency(CurrencyType::Gold, 999_999, 1_700_000_020);
            Ok(())
        })
        .unwrap_err();
    assert!(matches!(err, PlayerError::TmUserNotCreated(u) if u == p1.uid));
    assert_eq!(err.to_string(), "tm_user_not_created");
    assert_eq!(err.wire_error_code(), Some("tm_user_not_created"));

    // Verify Mainline was completely untouched
    let main_p1 = store.get_main_player(p1.uid).unwrap();
    assert_eq!(main_p1.level, 120);
    assert_eq!(main_p1.currency(CurrencyType::Gold), main_gold_before);
    assert_eq!(main_p1.currency(CurrencyType::Copper), main_copper_before);

    // 4. create_tm_character MUST initialize tm_profile directly even while tm_scope == true
    let tm_created = store
        .create_tm_character(p1.uid, 109, 1_700_000_030)
        .unwrap();
    assert!(tm_created.is_tm_profile());
    assert_eq!(tm_created.level, 1);

    // Now get_player(p1.uid) returns tm_profile, get_player(p2.uid) is still None, and all_players() yields only p1's tm_profile!
    let tm_p1 = store.get_player(p1.uid).expect("tm_profile now exists");
    assert!(tm_p1.is_tm_profile());
    assert_eq!(tm_p1.level, 1);
    assert!(store.get_player(p2.uid).is_none());
    let tm_all: Vec<_> = store.all_players().collect();
    assert_eq!(tm_all.len(), 1);
    assert_eq!(tm_all[0].uid, p1.uid);
    assert!(tm_all[0].is_tm_profile());

    // Mutate TM profile and verify Mainline currencies/level remain isolated across WAL reopen
    store
        .mutate_player(p1.uid, 1_700_000_040, |tm| {
            tm.level = 55;
            tm.consume_currency(CurrencyType::Gold, 10_000, 1_700_000_040)?;
            tm.grant_currency(CurrencyType::Copper, 777_000, 1_700_000_040);
            Ok(())
        })
        .unwrap();

    drop(store);
    let mut reopened = PlayerStore::open(&data_dir, StarterPackConfig::default()).unwrap();
    let main_re = reopened.get_player(p1.uid).unwrap();
    assert!(!main_re.is_tm_profile());
    assert_eq!(main_re.level, 120);
    assert_eq!(main_re.currency(CurrencyType::Gold), main_gold_before);
    assert_eq!(main_re.currency(CurrencyType::Copper), main_copper_before);

    reopened.set_tm_scope(true);
    let tm_re = reopened.get_player(p1.uid).unwrap();
    assert!(tm_re.is_tm_profile());
    assert_eq!(tm_re.level, 55);
    assert_eq!(
        tm_re.currency(CurrencyType::Gold),
        main_gold_before - 10_000
    );
    assert_eq!(tm_re.currency(CurrencyType::Copper), 50_000 + 777_000);
    assert!(reopened.get_player(p2.uid).is_none());
}

#[test]
fn test_wave1_inventory_o1_secondary_index_and_gid_cursor_consistency() {
    let mut cfg = StarterPackConfig::default();
    cfg.starter_items.clear();
    let mut p = PlayerProfile::new_character(
        91_004,
        "pid_w1_inv",
        "2900161",
        1,
        "BagIndexer",
        1_700_000_000,
        &cfg,
    )
    .unwrap();

    let arms = p.add_item(112_001, 5, 100).unwrap();
    for (i, arm) in arms.iter().enumerate() {
        assert_eq!(arm.gid, 20_001 + i as u32);
        assert_eq!(
            p.inventory
                .get_by_item_id(arm.item_id)
                .map(|(bt, it)| (bt, it.gid)),
            Some((BagType::Arm, arm.gid))
        );
    }
    assert_eq!(p.inventory.next_free_gid(BagType::Arm).unwrap(), 20_006);

    // Punch holes at 20_002 and 20_004 and verify cursor reuses lowest free GIDs in O(1)
    p.remove_item_by_gid(20_004, 1).unwrap();
    assert!(p.inventory.get_by_item_id(arms[3].item_id).is_none());
    assert_eq!(p.inventory.next_free_gid(BagType::Arm).unwrap(), 20_004);

    p.remove_item_by_gid(20_002, 1).unwrap();
    assert!(p.inventory.get_by_item_id(arms[1].item_id).is_none());
    assert_eq!(p.inventory.next_free_gid(BagType::Arm).unwrap(), 20_002);

    let refill_1 = p.add_item(122_001, 1, 105).unwrap()[0].clone();
    assert_eq!(refill_1.gid, 20_002);
    assert_eq!(p.inventory.next_free_gid(BagType::Arm).unwrap(), 20_004);

    let refill_2 = p.add_item(122_001, 1, 106).unwrap()[0].clone();
    assert_eq!(refill_2.gid, 20_004);
    assert_eq!(p.inventory.next_free_gid(BagType::Arm).unwrap(), 20_006);

    // Storage roundtrip must rebuild secondary index and free-GID cursors identically
    let restored = PlayerProfile::from_storage_json(&p.to_storage_json()).unwrap();
    assert_eq!(restored.inventory, p.inventory);
    assert_eq!(
        restored
            .inventory
            .get_by_item_id(refill_2.item_id)
            .map(|(_, it)| it.gid),
        Some(20_004)
    );
    assert_eq!(
        restored.inventory.next_free_gid(BagType::Arm).unwrap(),
        20_006
    );
}

#[test]
fn test_gate4_concurrent_wal_group_commit_zero_sqlite_busy_and_under_32mb() {
    use std::sync::atomic::{AtomicU64, Ordering};
    use std::sync::Arc;
    use std::thread;

    const THREADS: usize = 8;
    const OPS_PER_THREAD: u64 = 260;
    const MAX_WAL_BUDGET_BYTES: u64 = 32 * 1024 * 1024;

    let dir = std::env::temp_dir().join(format!("gserver_gate4_wal_stress_{}", std::process::id()));
    let _ = fs::remove_dir_all(&dir);
    fs::create_dir_all(&dir).expect("create gate4 temp dir");
    let db_path = dir.join("gserver.db");
    let cfg = StarterPackConfig::default();

    {
        let db = Arc::new(gserver_player::TursoDb::open(&db_path).expect("open sqlite db"));
        let max_wal_seen = Arc::new(AtomicU64::new(0));
        let mut handles = Vec::with_capacity(THREADS);

        for t in 0..THREADS {
            let db_clone = Arc::clone(&db);
            let max_wal_clone = Arc::clone(&max_wal_seen);
            let cfg_clone = cfg.clone();
            handles.push(thread::spawn(move || {
                let uid = 95_000 + t as u64;
                let mut profile = PlayerProfile::new_character(
                    uid,
                    format!("pid_stress_{t}"),
                    "2900161",
                    1,
                    format!("StressHero_{t}"),
                    1_796_000_000,
                    &cfg_clone,
                )
                .expect("create stress profile");

                for i in 0..OPS_PER_THREAD {
                    let ts = 1_796_000_001 + i;
                    profile.grant_currency(CurrencyType::Copper, 100, ts);
                    profile.revision = profile.revision.saturating_add(1);
                    db_clone.upsert_player(&profile, ts).unwrap_or_else(|err| {
                        panic!("Gate 4 SQLITE_BUSY / write error on thread {t} op {i}: {err}")
                    });
                    if i % 16 == 0 {
                        let cur_wal = db_clone.wal_file_size_bytes();
                        max_wal_clone.fetch_max(cur_wal, Ordering::Relaxed);
                    }
                }
            }));
        }

        for h in handles {
            h.join().expect("stress writer thread must not panic");
        }

        let peak_wal = max_wal_seen
            .load(Ordering::Relaxed)
            .max(db.wal_file_size_bytes());
        let stats = db.group_commit_stats();
        let total_expected = (THREADS as u64) * OPS_PER_THREAD;

        assert_eq!(stats.total_write_ops, total_expected);
        assert!(
            stats.total_commit_batches < total_expected,
            "Group-commit must coalesce concurrent writes into shared transactions (ops={}, batches={})",
            stats.total_write_ops,
            stats.total_commit_batches
        );
        assert!(
            stats.total_wal_checkpoints >= 2,
            "Proactive PRAGMA wal_checkpoint(TRUNCATE) must trigger every 1,000 ops (got {})",
            stats.total_wal_checkpoints
        );
        assert!(
            peak_wal < MAX_WAL_BUDGET_BYTES,
            "Gate 4 WAL disk budget exceeded: peak {peak_wal} B >= {MAX_WAL_BUDGET_BYTES} B"
        );
    }

    // Verify clean shutdown checkpoint truncated `.db-wal` and all 8 profiles persisted durably.
    let reopened = gserver_player::TursoDb::open(&db_path).expect("reopen sqlite db");
    let loaded = reopened.load_all_players().expect("load stress players");
    assert_eq!(loaded.len(), THREADS);
    for t in 0..THREADS {
        let uid = 95_000 + t as u64;
        let p = loaded.get(&uid).expect("persisted stress profile");
        assert!(
            p.revision >= OPS_PER_THREAD,
            "profile {uid} revision {} < {OPS_PER_THREAD}",
            p.revision
        );
        assert!(
            p.currency(CurrencyType::Copper) >= OPS_PER_THREAD * 100,
            "profile {uid} copper did not persist all writes"
        );
    }
    let _ = fs::remove_dir_all(&dir);
}

#[test]
fn test_phase1_async_write_behind_coalesces_burst_and_flushes_durably() {
    let dir = TempTestDir::new("phase1_write_behind");
    let now_ts = 1_796_210_000u64;
    let uid;
    {
        let mut store = PlayerStore::open_turso_only(&dir.path, StarterPackConfig::default())
            .expect("open turso");
        store
            .register_account("pid_wb", "qid_wb", "wb_user", "tok_wb", now_ts)
            .expect("register");
        let prof = store
            .create_character("pid_wb", "game2900161", 1, "BurstHero", now_ts)
            .expect("create char");
        uid = prof.uid;

        let stats_before = store.db_group_commit_stats();
        for i in 0..100u64 {
            if i % 2 == 0 {
                store
                    .mutate_player(uid, now_ts + i, |p| {
                        p.grant_currency(CurrencyType::Gold, 10, now_ts + i);
                        Ok(())
                    })
                    .expect("mutate_player");
            } else {
                store
                    .mutate_player_in_place(uid, now_ts + i, |p| {
                        p.grant_currency(CurrencyType::Copper, 25, now_ts + i);
                        let _ = p.set_user_config("last_burst_step", JsonValue::UInt(i));
                    })
                    .expect("mutate_player_in_place");
            }
        }
        store.flush_sync().expect("flush_sync");
        let stats_after = store.db_group_commit_stats();
        let added_batches = stats_after
            .total_commit_batches
            .saturating_sub(stats_before.total_commit_batches);
        assert!(
            stats_after.total_coalesced_writes > 0,
            "100 burst mutations on same UID must coalesce writes (stats={stats_after:?})"
        );
        assert!(
            added_batches < 100,
            "100 burst mutations must commit in far fewer than 100 SQLite batches (got {added_batches})"
        );
    }

    // Cold reopen must observe the final coalesced state.
    let reopened = PlayerStore::open_turso_only(&dir.path, StarterPackConfig::default())
        .expect("reopen turso");
    let loaded = reopened.get_main_player(uid).expect("persisted profile");
    assert_eq!(
        loaded.va_config.get("last_burst_step"),
        Some(&JsonValue::UInt(99))
    );
    assert!(
        loaded.revision >= 100,
        "revision must advance across all 100 mutations (got {})",
        loaded.revision
    );
}

#[test]
fn test_phase1_realm_scoped_mutate_preserves_opposite_realm_and_rollback() {
    let dir = TempTestDir::new("phase1_realm_scoped");
    let now_ts = 1_796_220_000u64;
    let mut store =
        PlayerStore::open_turso_only(&dir.path, StarterPackConfig::default()).expect("open turso");
    store
        .register_account("pid_rs", "qid_rs", "rs_user", "tok_rs", now_ts)
        .expect("register");
    let prof = store
        .create_character("pid_rs", "game2900161", 1, "RealmHero", now_ts)
        .expect("create char");
    let uid = prof.uid;
    store
        .create_tm_character(uid, 10002, now_ts)
        .expect("create tm");

    let initial_tm_gold = store
        .get_player_in_realm(uid, Realm::TimeMachine)
        .expect("tm")
        .currency(CurrencyType::Gold);
    let initial_main_gold = store
        .get_player_in_realm(uid, Realm::Main)
        .expect("main")
        .currency(CurrencyType::Gold);

    // Mainline rollback must preserve both Mainline state AND attached `tm_profile`.
    let err = store.mutate_player_in_realm(uid, Realm::Main, now_ts + 1, |p| {
        p.grant_currency(CurrencyType::Gold, 777, now_ts + 1);
        Err::<(), _>(PlayerError::InvalidParameter("forced rollback".into()))
    });
    assert!(err.is_err());
    assert_eq!(
        store
            .get_player_in_realm(uid, Realm::Main)
            .unwrap()
            .currency(CurrencyType::Gold),
        initial_main_gold
    );
    assert_eq!(
        store
            .get_player_in_realm(uid, Realm::TimeMachine)
            .expect("tm_profile must remain intact after Mainline rollback")
            .currency(CurrencyType::Gold),
        initial_tm_gold
    );

    // TM no-op must not bump revision; TM mutation must not touch Mainline gold.
    let tm_rev_before = store
        .get_player_in_realm(uid, Realm::TimeMachine)
        .unwrap()
        .revision;
    store
        .mutate_player_in_realm(uid, Realm::TimeMachine, now_ts + 2, |_| Ok(()))
        .expect("tm noop");
    assert_eq!(
        store
            .get_player_in_realm(uid, Realm::TimeMachine)
            .unwrap()
            .revision,
        tm_rev_before
    );
    store
        .mutate_player_in_realm(uid, Realm::TimeMachine, now_ts + 3, |tm| {
            tm.grant_currency(CurrencyType::Gold, 333, now_ts + 3);
            Ok(())
        })
        .expect("tm gold grant");
    assert_eq!(
        store
            .get_player_in_realm(uid, Realm::TimeMachine)
            .unwrap()
            .currency(CurrencyType::Gold),
        initial_tm_gold + 333
    );
    assert_eq!(
        store
            .get_player_in_realm(uid, Realm::Main)
            .unwrap()
            .currency(CurrencyType::Gold),
        initial_main_gold
    );

    store.flush_sync().expect("flush");
}

#[test]
fn test_raised_bag_and_hero_capacities_and_legacy_save_upgrade() {
    use gserver_player::InventoryState;

    // 1. Fresh profiles get 5_000 grids on equipment/treasure/awake/etc. bags and 2_000 hero slots.
    let mut prof = PlayerProfile::new_character(
        99001,
        "pid_cap",
        "2900161",
        1,
        "CapHero",
        1_796_220_000,
        &StarterPackConfig::default(),
    )
    .expect("new_character");
    for bt in [
        BagType::Arm,
        BagType::Treasure,
        BagType::Spirit,
        BagType::Pet,
        BagType::GodArm,
        BagType::Gem,
        BagType::YanWuSoul,
        BagType::Counsellor,
        BagType::CounsellorEquip,
        BagType::Awake,
        BagType::GodAnimal,
        BagType::TopAnimal,
    ] {
        assert_eq!(bt.default_max_grids(), 5_000, "{bt:?}");
        assert_eq!(prof.inventory.grid_max_num.get(&bt).copied(), Some(5_000));
    }
    assert_eq!(prof.max_hero_capacity(), 2_000);

    // 2. Mass-adding 1_200 non-stackable equipment items succeeds without hitting bag_full:arm.
    for _ in 0..1_200 {
        prof.add_item_with_delta(111_001, 1, 1_796_220_000)
            .expect("add non-stackable arm");
    }
    assert!(
        prof.inventory
            .bags
            .get(&BagType::Arm)
            .map_or(0, std::collections::BTreeMap::len)
            >= 1_200
    );

    // 3. Legacy saved JSON with old 200/100 capacities automatically upgrades to >= 5_000
    //    while preserving prior purchased grid expansions.
    let legacy_json = JsonValue::parse(
        r#"{
            "daily_use": {},
            "grid_max_num": { "arm": 200, "awake": 100, "treasure": 220, "spirit": 5500 },
            "grid_open_times": { "treasure": 2 },
            "bags": {}
        }"#,
    )
    .expect("parse legacy json");
    let upgraded = InventoryState::from_storage_json(&legacy_json).expect("load legacy inventory");
    assert_eq!(
        upgraded.grid_max_num.get(&BagType::Arm).copied(),
        Some(5_000)
    );
    assert_eq!(
        upgraded.grid_max_num.get(&BagType::Awake).copied(),
        Some(5_000)
    );
    assert_eq!(
        upgraded.grid_max_num.get(&BagType::Treasure).copied(),
        Some(5_020)
    );
    assert_eq!(
        upgraded.grid_max_num.get(&BagType::Spirit).copied(),
        Some(5_500)
    );
}

#[test]
fn test_paired_chest_and_key_both_deduct_in_main_and_tm() {
    let ts = 1_760_000_000u64;
    for is_tm in [false, true] {
        let mut prof = PlayerProfile::new_character(
            99_002,
            "pid_chest_key",
            "2900161",
            1,
            "ChestKeyHero",
            ts,
            &StarterPackConfig::default(),
        )
        .expect("new_character");
        if is_tm {
            prof.va_config
                .insert("__realm_tag".into(), JsonValue::from("tm"));
        }
        prof.add_item_with_delta(30_003, 10, ts).unwrap(); // Quà Hoàng Kim
        prof.add_item_with_delta(30_006, 10, ts).unwrap(); // Hoàng Kim Lệnh

        // Clicking key (30_006) deducts BOTH key and chest (30_003)
        let out_key = prof.use_item_by_tpl(30_006, 4, None, None, ts).unwrap();
        assert_eq!(prof.inventory.count_by_template(30_006), 6);
        assert_eq!(prof.inventory.count_by_template(30_003), 6);
        assert!(
            out_key.bag_deltas.upserted.len() >= 2,
            "bag_deltas must include both key and chest updates"
        );

        // Clicking chest (30_003) deducts BOTH chest and key (30_006)
        prof.use_item_by_tpl(30_003, 6, None, None, ts).unwrap();
        assert_eq!(prof.inventory.count_by_template(30_006), 0);
        assert_eq!(prof.inventory.count_by_template(30_003), 0);

        // Using key without chest must fail with InsufficientItemCount
        prof.add_item_with_delta(30_006, 2, ts).unwrap();
        let err = prof.use_item_by_tpl(30_006, 1, None, None, ts).unwrap_err();
        assert!(
            matches!(
                err,
                PlayerError::InsufficientItemCount {
                    template_id: 30_003,
                    ..
                }
            ),
            "expected InsufficientItemCount for 30_003, got {err:?}"
        );
    }
}
