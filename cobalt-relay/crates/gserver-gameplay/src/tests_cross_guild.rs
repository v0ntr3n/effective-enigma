use super::*;
use crate::player::BagCategory;

#[test]
fn rem5_cross_guild_sign_and_get_reward_are_atomic_on_bag_full() {
    const TS: u64 = 1_700_000_000;
    let mut cg = CrossGuildEngine::new();
    let mut p = PlayerState::new(901, "GuildAtomicTester", 1);
    p.level = 50;
    p.gold = 10_000;
    p.copper = 1_000_000_000;

    let (create_ret, _) = cg.create_guild(&mut p, "Atomic", TS).unwrap();
    assert_eq!(create_ret.get("ret").and_then(DtoValue::as_str), Some("ok"));
    let gid = cg.player_guild[&p.uid];
    let seq_before = cg.guilds[&gid].state_seq;
    let dyn_len_before = cg.guilds[&gid].dynamics.len();

    for cat in BagCategory::ALL {
        p.bag.grid_max.insert(cat, 0);
    }
    assert_eq!(cg.sign(&mut p, TS).unwrap_err(), "bag_full");
    let g = &cg.guilds[&gid];
    let m = &g.members[&p.uid];
    assert_eq!(
        (m.last_sign_day, m.sign_num, g.curr_exp, g.guild_level),
        (0, 0, 0, 1)
    );
    assert_eq!(
        (g.dynamics.len(), g.state_seq, p.cross_guild_level),
        (dyn_len_before, seq_before, 1)
    );

    cg.guilds.get_mut(&gid).unwrap().daily_progress = 500;
    assert_eq!(cg.get_reward(&mut p, 1, TS).unwrap_err(), "bag_full");
    assert!(cg.guilds[&gid].members[&p.uid].va_reward_type.is_empty());
    assert_eq!(cg.guilds[&gid].state_seq, seq_before);

    for cat in BagCategory::ALL {
        p.bag.grid_max.insert(cat, 300);
    }
    assert_eq!(cg.sign(&mut p, TS).expect("sign").0.as_str(), Some("ok"));
    assert_eq!(cg.guilds[&gid].members[&p.uid].sign_num, 1);
    assert_eq!(
        cg.get_reward(&mut p, 1, TS).expect("get_reward").0.as_str(),
        Some("ok")
    );
    assert!(cg.guilds[&gid].members[&p.uid].va_reward_type.contains(&1));
}

#[test]
fn upgrade_build_and_tech_level_up_strictly_deduct_exp_and_contri() {
    const TS: u64 = 1_700_000_000;
    let mut cg = CrossGuildEngine::new();
    let mut p = PlayerState::new(902, "GuildCostTester", 1);
    p.level = 50;
    p.gold = 10_000;
    p.copper = 1_000_000_000;

    let (create_ret, _) = cg.create_guild(&mut p, "Cost", TS).unwrap();
    assert_eq!(create_ret.get("ret").and_then(DtoValue::as_str), Some("ok"));
    let gid = cg.player_guild[&p.uid];

    // upgrade_build rejects when guild.curr_exp < 80_000
    assert_eq!(
        cg.upgrade_build(p.uid, 1, TS).as_str(),
        Some("not_enough_exp")
    );
    cg.guilds.get_mut(&gid).unwrap().curr_exp = 100_000;
    let ok = cg.upgrade_build(p.uid, 1, TS + 1);
    assert_eq!(ok.get("ret").and_then(DtoValue::as_str), Some("ok"));
    assert_eq!(ok.get("guild_level").and_then(DtoValue::as_u32), Some(2));
    assert_eq!(ok.get("curr_exp").and_then(DtoValue::as_u64), Some(20_000));
    assert_eq!(cg.guilds[&gid].curr_exp, 20_000);

    // tech_level_up_with_cost rejects when player.clan_contri < 500
    p.clan_contri = 0;
    assert_eq!(
        cg.tech_level_up_with_cost(&mut p, 1, TS + 2).unwrap_err(),
        "not_enough_clan_contri"
    );
    p.clan_contri = 1_000;
    let copper_before = p.copper;
    let (tech_ok, pushes) = cg
        .tech_level_up_with_cost(&mut p, 1, TS + 3)
        .expect("tech ok");
    assert_eq!(tech_ok.get("ret").and_then(DtoValue::as_str), Some("ok"));
    assert_eq!(tech_ok.get("level").and_then(DtoValue::as_u32), Some(1));
    assert_eq!(p.clan_contri, 500);
    assert_eq!(p.copper, copper_before - 20_000);
    assert!(!pushes.is_empty());
}
