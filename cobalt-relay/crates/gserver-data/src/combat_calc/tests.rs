use super::calculator::{add_attr, get_attr};
use super::*;

#[test]
fn authentic_game_db_matches_client_4layer_fight_force_matrix() {
    let db = AuthenticGameDb::global();
    // Verify 25 canonical combat_multi weights
    assert_eq!(db.combat_weight(1), 10_000);
    assert_eq!(db.combat_weight(9), 100_000);
    assert_eq!(db.combat_weight(4), 50_000);
    assert_eq!(db.combat_weight(5), 50_000);
    assert_eq!(db.combat_weight(170), 1_000_000);

    // TM01: Lv.1 Protagonist (950 LC) + Lv.1 Sima Yi 102 (6,300 LC) = 7,250 LC
    let mut tm_squad = SquadCalcInput {
        is_tm: true,
        ..SquadCalcInput::default()
    };
    tm_squad.slots[0] = Some(HeroCalcInput::basic(10_000_001, 1, 1));
    tm_squad.slots[1] = Some(HeroCalcInput::basic(10_000_002, 102, 1));
    let tm_out = db.compute_squad(&tm_squad);
    assert_eq!(tm_out.slot_stats[0].as_ref().unwrap().fight_force, 950);
    assert_eq!(tm_out.slot_stats[1].as_ref().unwrap().fight_force, 6_300);
    assert_eq!(tm_out.total_fight_force, 7_250);

    // Protagonist Lv.10 = 1,580 LC; Lv.200 = 14,880 LC (+13,300 LC)
    let mut p10 = HeroCalcInput::basic(10_000_001, 1, 10);
    assert_eq!(db.compute_single_hero(&p10, false).fight_force, 1_580);
    p10.level = 200;
    let base_lv200 = db.compute_single_hero(&p10, false);
    assert_eq!(base_lv200.fight_force, 14_880);

    // M05: Equip Blue Weapon 113001 (activates union 1021 +15% ATK -> +1,645 LC)
    p10.arms.push(EquippedItemInput {
        subslot: 1,
        ..EquippedItemInput::new(113_001, 1, 0)
    });
    let after_blue = db.compute_single_hero(&p10, false);
    assert_eq!(after_blue.fight_force - base_lv200.fight_force, 1_645);

    // M06: Swap to Iron-Gold/Gild-Gold Weapon 169101 -> delta = +4,017,955 LC (> 4,000,000 LC!)
    p10.arms[0] = EquippedItemInput {
        subslot: 1,
        ..EquippedItemInput::new(169_101, 1, 0)
    };
    let after_169101 = db.compute_single_hero(&p10, false);
    assert!(after_169101.fight_force - base_lv200.fight_force > 4_000_000);
    assert_eq!(after_169101.pdef - base_lv200.pdef, 800_000);

    // M07..M13: Reinforce weapon (+480 LC), equip/reinforce/refine treasure 185001,
    // evolve +1 (+1,726 LC), and upgrade hero_star_pos 0 -> 1 (+102 LC)!
    p10.arms[0].reinforce_level = 2;
    let after_reinf = db.compute_single_hero(&p10, false);
    assert_eq!(after_reinf.fight_force - after_169101.fight_force, 480);

    p10.arms.push(EquippedItemInput {
        subslot: 5,
        ..EquippedItemInput::new(185_001, 5, 1)
    });
    let before_evolve = db.compute_single_hero(&p10, false);
    p10.evolve_level = 1;
    let after_evolve = db.compute_single_hero(&p10, false);
    assert_eq!(after_evolve.fight_force - before_evolve.fight_force, 1_726);

    p10.hero_star_pos = 1;
    let after_star_pos = db.compute_single_hero(&p10, false);
    assert_eq!(after_star_pos.fight_force - after_evolve.fight_force, 102);
}

#[test]
fn attr_map_overflow_and_bounded_squad_cache() {
    let mut m = AttrMap::new();
    add_attr(&mut m, 1, 100.0);
    add_attr(&mut m, 319, 25.0);
    add_attr(&mut m, 320, 50.0);
    add_attr(&mut m, 500, 75.0);
    assert_eq!(get_attr(&m, 1), 100.0);
    assert_eq!(get_attr(&m, 319), 25.0);
    assert_eq!(get_attr(&m, 320), 50.0);
    assert_eq!(get_attr(&m, 500), 75.0);
    assert_eq!(get_attr(&m, 999), 0.0);

    let mut dst = AttrMap::new();
    dst.merge_from(&m);
    assert_eq!(get_attr(&dst, 320), 50.0);
    assert_eq!(get_attr(&dst, 500), 75.0);

    let db = AuthenticGameDb::global();
    for uid in 1..=(MAX_SQUAD_CACHE_ENTRIES as u64 + 10) {
        db.cache_player_squad_input(uid, false, SquadCalcInput::default());
    }
    let cache_len = db.squad_cache.read().unwrap().len();
    assert!(cache_len <= MAX_SQUAD_CACHE_ENTRIES);
    assert_eq!(
        db.cached_player_squad_input(MAX_SQUAD_CACHE_ENTRIES as u64 + 10, false),
        Some(SquadCalcInput::default())
    );
}

#[test]
fn monster_db_sanitization_and_u64_inheritance_rules() {
    let db = AuthenticGameDb::global();
    // Dummy placeholder 20000000 is excluded -> 47,922 - 1 = 47,921 monsters
    assert_eq!(db.monsters.len(), 47_921);
    assert!(db.monster_record(20_000_000).is_none());

    // 1. Row > u32::MAX (`10001010101`, `actMonsterNian.db`) + 241 total u64 rows > u32::MAX
    let u64_count = db
        .monsters
        .iter()
        .filter(|m| m.id > u64::from(u32::MAX))
        .count();
    assert_eq!(u64_count, 241);
    let nian = db
        .monster_record(10_001_010_101)
        .expect("u64 monster 10001010101");
    assert_eq!(nian.prototype_id, 7003);
    assert_eq!((nian.com_atk, nian.angry_atk), (20_003_102, 20_003_101));
    assert_eq!(nian.max_hp, 3_802);
    assert_eq!(nian.gen_atk, 422);
    assert_eq!(
        crate::resolve_unit_or_monster_battle_skills_u64(10_001_010_101),
        (20_003_102, 20_003_101)
    );
    let nian_stage = db.resolve_stage_monsters(1_000_101, false);
    assert_eq!(nian_stage.len(), 6);
    assert_eq!(nian_stage[0], (10_001_010_101, 0));

    // 2. Rule (a): BabelTower `80000001` split 3-tuple `[27, 10034, 3911]` -> `27 -> 100`, `34 -> 3911` (+ herogifts)
    let babel1 = db.monster_record(80_000_001).expect("BabelTower 80000001");
    assert_eq!(babel1.init_rage, 100);
    assert_eq!(babel1.max_rage, 100);
    assert_eq!(babel1.max_hp, 484_446);
    assert_eq!(babel1.gen_atk, 36_456);
    // Base `3911` from split tuple + `4950` from `mt[1076]` `gift_type == 1` gifts (`101201`, `101204`, `101206`)
    assert_eq!(babel1.hit_bonus, 8_861);
    assert_eq!(babel1.new_com_atk_dmg_add, 1_480);
    assert_eq!(babel1.new_rage_atk_dmg_add, 300);

    // 3. Rule (b): PassCity `14010112` null `[27, None]` skip preserves template default `27 -> 0`
    let pass_city = db.monster_record(14_010_112).expect("PassCity 14010112");
    assert_eq!(pass_city.init_rage, 0);
    assert_eq!(pass_city.max_rage, 100);
    assert_eq!(pass_city.pdef, 3_584);
    assert_eq!(pass_city.mdef, 3_584);

    // 4. Rule (c): Ordered duplicate affix override (`600101` CleanBattleBoss: `[5, 999999999]` -> `[5, 666666]`)
    let clean_boss = db.monster_record(600_101).expect("CleanBattleBoss 600101");
    assert_eq!(clean_boss.max_hp, 900_000_000_000);
    assert_eq!(clean_boss.pdef, 999_999_999);
    assert_eq!(clean_boss.mdef, 666_666);
    assert_eq!(clean_boss.ignore_deduction_blood, 9_900);

    // 5. Rule (d): Dynamic placeholders (`Rebel`, `Devil`, `Soaring`) & `devil_soaring_scale`
    assert_eq!(db.monster_record(16_010_111).unwrap().dynamic_kind, 1);
    assert_eq!(db.monster_record(180_000_101).unwrap().dynamic_kind, 2);
    assert_eq!(db.monster_record(190_000_101).unwrap().dynamic_kind, 3);

    let (devil1_attrs, devil1_fr) = db.devil_soaring_scale(1, false).expect("devil copy 1");
    assert!(!devil1_attrs.is_empty());
    assert_eq!(devil1_fr, 0);
    let (devil3_attrs, devil3_fr) = db.devil_soaring_scale(3, false).expect("devil copy 3");
    assert!(devil3_attrs.is_empty());
    assert_eq!(devil3_fr, 6_500);
    let (_, soar9_fr) = db.devil_soaring_scale(9, true).expect("soaring copy 9");
    assert_eq!(soar9_fr, 9_000);

    // 6. Skill channels & Boss immunities
    assert_eq!(db.skill_channel(41), 1);
    assert_eq!(db.skill_channel(42), 2);
    assert_eq!(db.skill_channel(42_601), 3);
    assert_eq!(db.skill_channel(42_602), 5);
    let boss_imm = db
        .monster_record(10_981_015)
        .expect("boss with immune gift 600001");
    assert!(!boss_imm.immune_ids.is_empty());
}

#[test]
fn tm_4tier_and_mainline_stage_monster_resolution() {
    let db = AuthenticGameDb::global();

    // Tier (3): TM Dota Normal Floor 111 (`10111 -> 38120111..38120116`: 124,360,752 HP, 4,981,118 ATK, 642,473 DEF)
    let tm_10111 = db.resolve_stage_monsters(10_111, true);
    let expected_10111: Vec<(u64, u8)> = (1..=6)
        .map(|s| (38_120_110 + u64::from(s), s - 1))
        .collect();
    assert_eq!(tm_10111, expected_10111);
    for &(mid, _) in &tm_10111 {
        let rec = db.monster_record(mid).expect("3812011x monster");
        assert_eq!(rec.max_hp, 124_360_752);
        assert_eq!(rec.gen_atk, 4_981_118);
        assert_eq!(rec.pdef, 642_473);
        assert_eq!(rec.mdef, 642_473);
    }
    assert_eq!(db.stage_combat_power(10_111, true), Some(290_108_052));

    // Mainline Dota `10111` resolves distinctly (`18120111..18120116`) without TM collision
    let main_10111 = db.resolve_stage_monsters(10_111, false);
    assert_eq!(main_10111[0].0, 18_120_111);

    // Tier (1): TM Dota Normal Floor 121 (`10121 -> 38130111..38130116`) & Floor 310 (`10310`)
    let tm_10121 = db.resolve_stage_monsters(10_121, true);
    let expected_10121: Vec<(u64, u8)> = (1..=6)
        .map(|s| (38_130_110 + u64::from(s), s - 1))
        .collect();
    assert_eq!(tm_10121, expected_10121);
    assert_eq!(db.stage_combat_power(10_121, true), Some(668_632_014));
    let tm_10310 = db.resolve_stage_monsters(10_310, true);
    assert_eq!(tm_10310.len(), 6);
    assert_eq!(tm_10310[0], (38_149_011, 0));

    // Tier (2): TM Dota Purgatory Floor 1 (`30001 -> 30000001..30000006`)
    let tm_30001 = db.resolve_stage_monsters(30_001, true);
    let expected_30001: Vec<(u64, u8)> = (1..=6)
        .map(|s| (30_000_000 + u64::from(s), s - 1))
        .collect();
    assert_eq!(tm_30001, expected_30001);
    assert!(db.stage_combat_power(30_001, true).is_some_and(|fc| fc > 0));

    // Tier (4): TM Elite Copy `200101` fallback to `team.db` (`3->0, 6->1, 9->2, 2->3, 5->4, 8->5`)
    let tm_200101 = db.resolve_stage_monsters(200_101, true);
    let expected_200101: Vec<(u64, u8)> = (1..=6)
        .map(|s| (20_010_110 + u64::from(s), s - 1))
        .collect();
    assert_eq!(tm_200101, expected_200101);
    assert_eq!(db.stage_combat_power(200_101, true), Some(2_000));

    // Mainline Copy `100101`, BabelTower floor `1`, and `dota_one_key_pass_per`
    assert_eq!(
        db.resolve_stage_monsters(100_101, false),
        vec![(10_010_112, 1), (10_010_115, 4)]
    );
    assert_eq!(db.stage_combat_power(100_101, false), Some(1_000));
    assert_eq!(db.resolve_stage_monsters(1, false).len(), 6);
    assert_eq!(db.stage_combat_power(1, false), Some(3_780_000));
    assert_eq!(db.dota_one_key_pass_per(1, true), 3_000);
    assert_eq!(db.dota_one_key_pass_per(121, false), 3_000);
    assert_eq!(db.stage_combat_power(999_999_999, false), None);

    // Chapter 2 boss `100206` must exclude cutscene NPC `10020695` (250k HP / 10k ATK) from enemy
    // `team2` while preserving both actors in `stage_extra_monsters(100206)` for plot dialog 20602.
    let ch2_boss = db.resolve_stage_monsters(100_206, false);
    assert_eq!(ch2_boss, vec![(10_020_692, 0)]);
    let zj = db.monster_record(10_020_692).expect("10020692 Zhang Jiao");
    assert!(
        zj.max_hp <= 5_000,
        "10020692 HP must be beatable: {}",
        zj.max_hp
    );
    let extra_100206 = crate::stage_extra_monsters(100_206);
    assert!(extra_100206.contains(&10_020_692) && extra_100206.contains(&10_020_695));
}
