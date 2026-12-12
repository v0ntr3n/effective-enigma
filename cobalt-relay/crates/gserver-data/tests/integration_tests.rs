#![forbid(unsafe_code)]

use std::fs;
use std::path::PathBuf;
use std::sync::Mutex;

static RUNTIME_KEY_TEST_LOCK: Mutex<()> = Mutex::new(());

use gserver_data::bt_row::{
    parse_babeltime_data_row, parse_babeltime_schema_row, BtFieldValue, RewardTriple,
};
use gserver_data::{
    bt_decrypt_strict, bt_encrypt_vec, decrypt_basic_in_place, embedded_curated_json,
    exp_curve_by_id, has_decrypt_keys, is_bt_encrypted_buffer, is_valid_item_tid, DecryptStatus,
    ExportedDatabaseDir, GameDataStore, BT_DECRYPT_HEADER_SIZE, BT_DEFAULT_KEY_TABLES, HEROES,
    ITEMS, LEVEL_EXP_CURVES,
};

const REAL_ENC_LUA: &[u8] = include_bytes!("../data/test_vectors/MainTownSceneReader.lua.enc");
const REAL_DEC_LUA: &[u8] = include_bytes!("../data/test_vectors/MainTownSceneReader.lua.dec");

// 1. Verify all 16 compiled-in keys match 07_bt_decrypt_keys.inc lengths (KEY_04 = 10, others = 32)
#[test]
fn test_01_key_table_inventory_and_lengths() {
    assert!(has_decrypt_keys());
    assert_eq!(BT_DEFAULT_KEY_TABLES.len(), 16);
    for (idx, key) in BT_DEFAULT_KEY_TABLES.iter().enumerate() {
        if idx == 4 {
            assert_eq!(key.len(), 10, "KEY_04 (fibonacci) must be 10 bytes");
        } else {
            assert_eq!(key.len(), 32, "KEY_{idx:02X} must be 32 bytes");
        }
    }
}

// 2. Byte-for-byte verification of bt_decrypt against a REAL encrypted client Lua file!
#[test]
fn test_02_bt_decrypt_real_encrypted_client_lua_byte_for_byte() {
    assert!(is_bt_encrypted_buffer(REAL_ENC_LUA));
    assert_eq!(REAL_ENC_LUA.len(), 1729);
    assert_eq!(REAL_DEC_LUA.len(), 1697);

    let decrypted = bt_decrypt_strict(REAL_ENC_LUA).expect("real client Lua must decrypt cleanly");
    assert_eq!(
        decrypted, REAL_DEC_LUA,
        "byte-for-byte match against real client Lua"
    );

    let text = std::str::from_utf8(&decrypted).expect("decrypted Lua is valid UTF-8");
    assert!(text.contains("MainTownSceneReader"));
    assert!(text.contains("databaseName = \"common\", tableName = \"mainTown_scene\""));
}

// 4. Roundtrip encrypt -> decrypt across ALL 16 key slots (0..=15) and both algo modes (0 and 1)
#[test]
fn test_04_roundtrip_all_16_keys_even_and_odd_payload_lengths() {
    let _guard = RUNTIME_KEY_TEST_LOCK
        .lock()
        .unwrap_or_else(|e| e.into_inner());
    let sample_even = b"GCLIENT vnsg2 SQLite & Lua test payload (even len)!";
    let sample_odd = b"GCLIENT vnsg2 odd-length payload 12345";

    for algo in [0u8, 1u8] {
        for key_idx in 0u8..=15u8 {
            let enc_a = bt_encrypt_vec(sample_even, algo, key_idx).unwrap();
            assert!(is_bt_encrypted_buffer(&enc_a));
            assert_eq!(enc_a.len(), sample_even.len() + BT_DECRYPT_HEADER_SIZE);
            let dec_a = bt_decrypt_strict(&enc_a).unwrap();
            assert_eq!(dec_a.as_slice(), sample_even);

            let enc_b = bt_encrypt_vec(sample_odd, algo, key_idx).unwrap();
            let dec_b = bt_decrypt_strict(&enc_b).unwrap();
            assert_eq!(dec_b.as_slice(), sample_odd);
        }
    }
}

// 8. Reject payload length mismatch, invalid algo_index, and out-of-range key_index
#[test]
fn test_08_header_validation_errors() {
    let mut framed = bt_encrypt_vec(b"hello world", 1, 3).unwrap();

    // Corrupt payload_len at [4..8]
    framed[4] ^= 0xFF;
    let err_len = decrypt_basic_in_place(&mut framed).expect_err("mismatch must fail");
    assert_eq!(err_len.status, DecryptStatus::PayloadLengthMismatch);
    framed[4] ^= 0xFF;

    // Unsupported algo_index = 2
    framed[8] = 2;
    let err_algo = bt_decrypt_strict(&framed).expect_err("algo 2 must fail");
    assert_eq!(err_algo.status, DecryptStatus::UnsupportedAlgoIndex);
    framed[8] = 1;

    // Out-of-range key_index = 16
    framed[9] = 16;
    let err_key = bt_decrypt_strict(&framed).expect_err("key 16 must fail");
    assert_eq!(err_key.status, DecryptStatus::InvalidKeyIndex);
}

// 11. Babeltime data row & RewardTriple parsing
#[test]
fn test_11_babeltime_data_row_and_reward_triple_parsing() {
    let schema = parse_babeltime_schema_row("des,online_seconds,reward\\~,,array");
    let row = parse_babeltime_data_row(
        &schema,
        "Online 5 phút có thể nhận,300,4|17002|5\\~1|0|150000",
    );

    assert_eq!(
        row.get("online_seconds").and_then(BtFieldValue::as_i64),
        Some(300)
    );
    match row.get("reward") {
        Some(BtFieldValue::Array(items)) => {
            assert_eq!(items.len(), 2);
            assert_eq!(items[0], vec!["4", "17002", "5"]);
        }
        other => panic!("unexpected reward field: {other:?}"),
    }

    let triple = RewardTriple::parse("4|22102|1").expect("valid reward triple");
    assert_eq!(triple.reward_type, 4);
    assert_eq!(triple.template_id, 22102);
    assert_eq!(triple.count, 1);
    assert!(is_valid_item_tid(triple.template_id));
}

// 19. Authentic `level_up_exp.db` curves & exact `LevelUpExpReader.lua` parity
#[test]
fn test_19_level_exp_curve_lua_parity() {
    assert_eq!(LEVEL_EXP_CURVES.len(), 8);

    let player_curve = exp_curve_by_id(1).expect("Protagonist curve id=1");
    assert_eq!(player_curve.max_level, 231);
    assert_eq!(player_curve.next_level_need_exp(1), 20);
    assert_eq!(player_curve.next_level_need_exp(2), 40);
    assert_eq!(player_curve.next_level_need_exp(10), 1000);
    assert_eq!(player_curve.next_level_need_exp(100), 3_100_000);
    assert_eq!(player_curve.next_level_need_exp(230), 57_700_070);

    // Cumulative XP: Lv1 = 0, Lv2 = 20, Lv3 = 20 + 40 = 60, Lv4 = 20 + 40 + 60 = 120
    assert_eq!(player_curve.total_exp_for_level(1), 0);
    assert_eq!(player_curve.total_exp_for_level(2), 20);
    assert_eq!(player_curve.total_exp_for_level(3), 60);
    assert_eq!(player_curve.total_exp_for_level(4), 120);

    // Level resolution from total XP
    assert_eq!(player_curve.level_from_total_exp(0, 1), 1);
    assert_eq!(player_curve.level_from_total_exp(19, 1), 1);
    assert_eq!(player_curve.level_from_total_exp(20, 1), 2);
    assert_eq!(player_curve.level_from_total_exp(59, 1), 2);
    assert_eq!(player_curve.level_from_total_exp(60, 1), 3);

    // Red Hero curve (id = 7)
    let red_hero_curve = exp_curve_by_id(7).expect("Red Hero curve id=7");
    assert_eq!(red_hero_curve.next_level_need_exp(1), 190);
    assert_eq!(red_hero_curve.next_level_need_exp(230), 491_420);
}

// 20. Embedded `curated_templates.json` parses cleanly with zero external crates
#[test]
fn test_20_embedded_curated_json_integrity() {
    let doc = embedded_curated_json().expect("embedded curated_templates.json must parse");
    assert_eq!(
        doc.get("game").and_then(|v| v.as_str()),
        Some("GServer (vnsg2)")
    );
    assert_eq!(
        doc.get("protagonists")
            .and_then(|v| v.as_array())
            .map(|a| a.len()),
        Some(2)
    );
    assert_eq!(
        doc.get("heroes")
            .and_then(|v| v.as_array())
            .map(|a| a.len()),
        Some(HEROES.len())
    );
    assert_eq!(
        doc.get("items").and_then(|v| v.as_array()).map(|a| a.len()),
        Some(ITEMS.len())
    );
    assert_eq!(
        doc.get("towns").and_then(|v| v.as_array()).map(|a| a.len()),
        Some(4)
    );
}

// 22. End-to-end ExportedDatabaseDir + GameDataStore directory loader test
#[test]
fn test_22_exported_database_dir_and_game_data_store() {
    let tmp_dir: PathBuf =
        std::env::temp_dir().join(format!("gserver_loader_test_{}", std::process::id()));
    let _ = fs::remove_dir_all(&tmp_dir);
    fs::create_dir_all(tmp_dir.join("town")).unwrap();
    fs::create_dir_all(tmp_dir.join("hero")).unwrap();

    let manifest = r#"{
      "format_version": 1,
      "generator": "gserver-data/export_db_to_json.py",
      "database_count": 2,
      "table_count": 2,
      "databases": [
        {"database": "town", "source_file": "town.db", "file_encrypted": false, "table_count": 1},
        {"database": "hero", "source_file": "hero.db", "file_encrypted": false, "table_count": 1}
      ],
      "tables": [
        {"database": "town", "table": "town", "relative_path": "town/town.json", "row_count": 1, "column_count": 2},
        {"database": "hero", "table": "heroes", "relative_path": "hero/heroes.json", "row_count": 1, "column_count": 2}
      ]
    }"#;
    fs::write(tmp_dir.join("manifest.json"), manifest).unwrap();

    let town_json = r#"{
      "database": "town",
      "table": "town",
      "columns": [{"name": "name", "kind": "scalar"}],
      "row_count": 1,
      "rows": [{"id": 777, "name": "Custom Admin Town"}]
    }"#;
    fs::write(tmp_dir.join("town/town.json"), town_json).unwrap();

    let hero_json = r#"{
      "database": "hero",
      "table": "heroes",
      "columns": [{"name": "name", "kind": "scalar"}],
      "row_count": 1,
      "rows": [{"id": 8888, "name": "Custom Admin Hero"}]
    }"#;
    fs::write(tmp_dir.join("hero/heroes.json"), hero_json).unwrap();

    let exported = ExportedDatabaseDir::load_eager(&tmp_dir).expect("load exported dir");
    assert_eq!(exported.loaded_table_count(), 2);
    assert_eq!(
        exported
            .get_row_by_id("town", "town", 777)
            .and_then(|r| r.get("name"))
            .and_then(|v| v.as_str()),
        Some("Custom Admin Town")
    );

    let store = GameDataStore::from_export_dir(&tmp_dir).expect("store from export dir");
    // Embedded templates work
    assert!(store.contains_hero_htid(201));
    assert!(store.contains_item_tid(22102));
    assert!(store.contains_town_id(1));
    // Custom exported DB IDs also work!
    assert!(store.contains_hero_htid(8888));
    assert!(store.contains_town_id(777));

    let _ = fs::remove_dir_all(&tmp_dir);
}

// 26. Programmatic validation report across all 919 `hero.db` + `timeMachine_hero.db` rows & `skill.db`
#[test]
fn test_26_validate_all_919_hero_skill_mappings_summary_report() {
    let report = gserver_data::validate_embedded_hero_skill_mappings();
    assert_eq!(report.total_templates_inspected, 919);
    assert_eq!(report.valid_normal_skill_count, 911);
    assert_eq!(report.valid_rage_skill_count, 911);
    assert_eq!(report.fully_valid_hero_count, 911);
    assert_eq!(report.missing_or_invalid_template_count, 8);
    assert_eq!(report.missing_or_invalid_skill_ref_count, 16);
    assert_eq!(report.fallback_template_count, 8);
    assert_eq!(report.fallback_skill_slot_count, 16);
    assert_eq!(report.validated_skill_set_size, 8358);

    // Exactly 8 templates across `hero.db` + `timeMachine_hero.db` safely fall back to `(1001, 2001)`:
    // - `htid=283` (`Vương Việt`: `28302`/`28301` absent from `skill.db`)
    // - `htid=501` (`Trương Nhiệm`: `50102`/`50101` absent from `skill.db`)
    // - `htid=667` (`Chân-Thủy Kính`), `1002` (`Ma Long`), `10103..=10106` (`Quân Sư *`): null `com_atk`/`angry_atk`
    let fallback_ids: Vec<u32> = report
        .missing_or_invalid_details
        .iter()
        .map(|d| d.htid)
        .collect();
    assert_eq!(
        fallback_ids,
        vec![283, 501, 667, 1002, 10103, 10104, 10105, 10106]
    );
    for d in &report.missing_or_invalid_details {
        match d.htid {
            283 => {
                assert_eq!(
                    d.normal_error,
                    Some(gserver_data::SkillIdValidationError::Unvalidated(28302))
                );
                assert_eq!(
                    d.rage_error,
                    Some(gserver_data::SkillIdValidationError::Unvalidated(28301))
                );
            }
            501 => {
                assert_eq!(
                    d.normal_error,
                    Some(gserver_data::SkillIdValidationError::Unvalidated(50102))
                );
                assert_eq!(
                    d.rage_error,
                    Some(gserver_data::SkillIdValidationError::Unvalidated(50101))
                );
            }
            667 | 1002 | 10103..=10106 => {
                assert_eq!(
                    d.normal_error,
                    Some(gserver_data::SkillIdValidationError::Missing)
                );
                assert_eq!(
                    d.rage_error,
                    Some(gserver_data::SkillIdValidationError::Missing)
                );
            }
            other => panic!("unexpected fallback htid={other}"),
        }
        assert_eq!(
            d.resolved_normal_skill_id,
            gserver_data::FALLBACK_NORMAL_SKILL_ID
        );
        assert_eq!(
            d.resolved_rage_skill_id,
            gserver_data::FALLBACK_RAGE_SKILL_ID
        );
    }

    // Standard-only heroes (`37..=40`, `6101+`) resolve directly from `hero.db` with `skill.db`-verified IDs
    assert_eq!(
        (
            gserver_data::resolve_hero_battle_skills(37).normal_skill_id,
            gserver_data::resolve_hero_battle_skills(37).rage_skill_id
        ),
        (353, 355)
    );
    assert_eq!(
        (
            gserver_data::resolve_hero_battle_skills(6101).normal_skill_id,
            gserver_data::resolve_hero_battle_skills(6101).rage_skill_id
        ),
        (6610102, 6610101)
    );

    // 100% of curated protagonists (`1..=36`) and curated hero tiers (330 distinct htids) are valid
    assert_eq!(report.curated_protagonist_templates_count, 2);
    assert_eq!(report.curated_protagonist_htids_inspected, 36);
    assert_eq!(report.curated_protagonist_valid_normal_count, 36);
    assert_eq!(report.curated_protagonist_valid_rage_count, 36);
    assert_eq!(report.curated_hero_templates_count, 59);
    assert_eq!(report.curated_hero_tier_htids_inspected, 330);
    assert_eq!(report.curated_hero_tier_valid_normal_count, 330);
    assert_eq!(report.curated_hero_tier_valid_rage_count, 330);

    // Verify `HERO_SKILL_ENTRIES` and `VALIDATED_SKILL_IDS` are strictly sorted for binary search
    let entries = gserver_data::all_hero_skill_entries();
    assert!(entries.windows(2).all(|w| w[0].htid < w[1].htid));
    let skill_ids = gserver_data::all_validated_skill_ids();
    assert!(skill_ids.windows(2).all(|w| w[0] < w[1]));
}

#[test]
fn test_30_m3_monster_skills_extra_monsters_and_switch_rules() {
    use gserver_data::{
        monster_skills_by_id, resolve_unit_or_monster_battle_skills, stage_extra_monsters,
        FALLBACK_NORMAL_SKILL_ID, FALLBACK_RAGE_SKILL_ID, FUNCTION_NODE_RULES,
        TM_FUNCTION_NODE_RULES,
    };

    assert_eq!(
        (FALLBACK_NORMAL_SKILL_ID, FALLBACK_RAGE_SKILL_ID),
        (102, 101)
    );
    assert_eq!(monster_skills_by_id(1010111), Some((101502, 101501)));
    assert_eq!(monster_skills_by_id(1010113), Some((101202, 101201)));
    assert_eq!(monster_skills_by_id(10010292), Some((40302, 93)));
    assert_eq!(
        resolve_unit_or_monster_battle_skills(1010111),
        (101502, 101501)
    );
    assert_eq!(
        resolve_unit_or_monster_battle_skills(1010113),
        (101202, 101201)
    );
    assert_eq!(stage_extra_monsters(100102), &[10010292, 10010293]);
    assert_eq!(stage_extra_monsters(100101), &[1]);
    assert!(FUNCTION_NODE_RULES
        .iter()
        .any(|&(id, lv, _)| id == 46 && lv == 18));
    assert!(FUNCTION_NODE_RULES
        .iter()
        .any(|&(id, lv, _)| id == 133 && lv == 80));
    assert!(!TM_FUNCTION_NODE_RULES.is_empty());
}

#[test]
fn test_31_strongh_daily_limits_generated_for_main_and_tm() {
    use gserver_data::{strongh_daily_limit, STRONGH_DAILY_LIMITS, TM_STRONGH_DAILY_LIMITS};

    assert!(!STRONGH_DAILY_LIMITS.is_empty());
    assert!(!TM_STRONGH_DAILY_LIMITS.is_empty());
    assert_eq!(strongh_daily_limit(100101, false), Some(99));
    assert_eq!(strongh_daily_limit(100102, false), Some(10));
    assert_eq!(strongh_daily_limit(100106, false), Some(5));
    assert_eq!(strongh_daily_limit(200101, false), Some(5));
    assert_eq!(strongh_daily_limit(100101, true), Some(99));
    assert_eq!(strongh_daily_limit(999_999_999, false), None);
}

#[test]
fn test_32_pillar_1_1_authentic_monster_and_tm_stage_resolution() {
    use gserver_data::{
        monster_skills_by_id, resolve_unit_or_monster_battle_skills_u64, AuthenticGameDb,
        MONSTER_SKILL_INDEX,
    };

    let db = AuthenticGameDb::global();

    // All 47,921 valid monster.db rows (including 241 u64 rows > u32::MAX) are indexed
    assert_eq!(MONSTER_SKILL_INDEX.len(), 47_921);
    assert_eq!(
        monster_skills_by_id(10_001_010_101),
        Some((20_003_102, 20_003_101))
    );
    assert_eq!(
        resolve_unit_or_monster_battle_skills_u64(10_001_010_101),
        (20_003_102, 20_003_101)
    );
    let m_u64 = db.monster_record(10_001_010_101).expect("u64 Nian monster");
    assert_eq!(m_u64.id, 10_001_010_101);
    assert_eq!(m_u64.max_hp, 3_802);

    // Sanitization rules: BabelTower 80000001 split (27, 34), PassCity 14010112 null skip, dummy 20000000 excluded
    let babel = db.monster_record(80_000_001).expect("BabelTower 80000001");
    assert_eq!(babel.init_rage, 100);
    assert_eq!(babel.hit_bonus, 8_861);
    let pass_city = db.monster_record(14_010_112).expect("PassCity 14010112");
    assert_eq!(pass_city.init_rage, 0);
    assert!(db.monster_record(20_000_000).is_none());

    // 4-tier TM stage monster resolution (no Mainline team.db collision!)
    let tm_10111 = db.resolve_stage_monsters(10_111, true);
    assert_eq!(tm_10111.len(), 6);
    assert_eq!(tm_10111[0], (38_120_111, 0));
    assert_eq!(tm_10111[5], (38_120_116, 5));
    let m_38120111 = db
        .monster_record(38_120_111)
        .expect("TM Dota 10111 monster");
    assert_eq!(m_38120111.max_hp, 124_360_752);
    assert_eq!(m_38120111.gen_atk, 4_981_118);
    assert_eq!(m_38120111.pdef, 642_473);
    assert_eq!(m_38120111.mdef, 642_473);

    // TM Dota Normal 10121, Purgatory 30001, TM Elite 200101, Daily Copy 1001
    let tm_10121 = db.resolve_stage_monsters(10_121, true);
    assert_eq!(tm_10121[0], (38_130_111, 0));
    let tm_30001 = db.resolve_stage_monsters(30_001, true);
    assert_eq!(tm_30001[0], (30_000_001, 0));
    let tm_200101 = db.resolve_stage_monsters(200_101, true);
    assert_eq!(tm_200101[0], (20_010_111, 0));
    assert!(!db.resolve_stage_monsters(1_001, true).is_empty());

    // Public AuthenticGameDb methods: stage_combat_power, dota_one_key_pass_per, skill_channel, devil_soaring_scale
    assert_eq!(db.stage_combat_power(10_111, true), Some(290_108_052));
    assert_eq!(db.stage_combat_power(100_101, true), Some(7_000));
    assert_eq!(db.stage_combat_power(100_101, false), Some(1_000));
    assert_eq!(db.dota_one_key_pass_per(111, true), 3_000);
    assert_eq!(db.skill_channel(100_801), 2);
    assert!(db.devil_soaring_scale(1, false).is_some());
    assert!(db.devil_soaring_scale(9, true).is_some());
}

#[test]
fn test_34_wave2_snapshot_residency_and_reward_triple_conversions() {
    use gserver_data::{data_section, parse_reward_triples, AuthenticRewardTriple};

    // Bidirectional From / Into conversions between RewardTriple and AuthenticRewardTriple
    let parsed_bt = RewardTriple::parse("4|22102|5").expect("valid bt_row RewardTriple");
    let auth_from_val: AuthenticRewardTriple = parsed_bt.into();
    let auth_from_ref = AuthenticRewardTriple::from(&parsed_bt);
    assert_eq!(
        auth_from_val,
        AuthenticRewardTriple {
            rtype: 4,
            id: 22_102,
            qty: 5,
        }
    );
    assert_eq!(auth_from_ref, auth_from_val);

    let roundtrip_val: RewardTriple = auth_from_val.into();
    let roundtrip_ref = RewardTriple::from(&auth_from_val);
    assert_eq!(roundtrip_val, parsed_bt);
    assert_eq!(roundtrip_ref, parsed_bt);

    let triples = parse_reward_triples(r"1|0|1000\~4|22102|3");
    let mapped: Vec<RewardTriple> = triples.iter().map(RewardTriple::from).collect();
    assert_eq!(
        mapped,
        vec![
            RewardTriple {
                reward_type: 1,
                template_id: 0,
                count: 1000,
            },
            RewardTriple {
                reward_type: 4,
                template_id: 22_102,
                count: 3,
            },
        ]
    );

    // Direct data_section interner preserves stable &'static str pointer identity across calls
    let s1 = data_section("hero_skills.tsv");
    let s2 = data_section("hero_skills.tsv");
    assert!(!s1.is_empty());
    assert!(std::ptr::eq(s1, s2));

    let v1 = data_section("authentic_vip.tsv");
    let v2 = data_section("authentic_vip.tsv");
    assert!(v1.lines().count() >= 17);
    assert!(std::ptr::eq(v1, v2));
}
