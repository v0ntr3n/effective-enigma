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
