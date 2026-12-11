//! Wave 3 Audit Remediation Regression Suite (`#153` final wave).
//! Covers `hero.upgrade` 5-stage cap + `htid` transition, Color/Nirvana/Gild/IronGold
//! hero gifts + cold-restart persistence, `destiny.addNode` star deduction + protagonist
//! milestone upgrade, material/cost enforcement across progression systems, Refinery &
//! HeroSkin refund math, VNSG2 `va_use_wash` decoding, and full LC (`fight_force`) parity.

use super::*;
use gserver_http::ServerConfig as HttpMapiConfig;
use gserver_player::{CurrencyType, JsonValue as PlayerJson};
use std::path::PathBuf;
use std::sync::atomic::{AtomicU64, Ordering as AtomicOrdering};

static AUDIT_W3_SEQ: AtomicU64 = AtomicU64::new(1);

struct W3Client {
    world: Arc<ServerWorld>,
    s: ConnectionSession,
    seq: u32,
}

impl W3Client {
    fn open(cfg: DaemonConfig, mapi: Arc<MapiService>) -> Self {
        Self {
            world: ServerWorld::open(cfg, mapi).expect("open world"),
            s: ConnectionSession::default(),
            seq: 0,
        }
    }

    fn call_raw(
        &mut self,
        method: &str,
        args: Vec<Value>,
        ts: u64,
    ) -> (String, Value, Vec<S2cEnvelope>) {
        self.seq += 1;
        let cb = format!("{method}_{}", self.seq);
        let tok = if self.s.session_token.is_empty() {
            "0"
        } else {
            self.s.session_token.as_str()
        };
        let req = RpcRequest::new(method, args, tok, cb.clone());
        let out = self.world.handle_rpc_at(&mut self.s, &req, ts);
        let env = out
            .caller_envelopes
            .iter()
            .find(|e| e.callback_name.as_deref() == Some(cb.as_str()))
            .cloned()
            .unwrap_or_else(|| out.caller_envelopes[0].clone());
        let pushes = out
            .caller_envelopes
            .into_iter()
            .filter(|e| e.callback_name.as_deref() != Some(cb.as_str()))
            .collect();
        (env.err, env.ret, pushes)
    }

    fn ok(&mut self, method: &str, args: Vec<Value>, ts: u64) -> (Value, Vec<S2cEnvelope>) {
        let (err, ret, pushes) = self.call_raw(method, args, ts);
        assert_eq!(err, "ok", "{method} failed: err={err} ret={ret:?}");
        (ret, pushes)
    }

    fn err(&mut self, method: &str, args: Vec<Value>, ts: u64) -> String {
        let (err, ret, _) = self.call_raw(method, args, ts);
        assert_ne!(err, "ok", "{method} unexpectedly succeeded: ret={ret:?}");
        err
    }

    fn login_new(&mut self, pid: &str, uname: &str, ts: u64) -> u64 {
        self.ok(
            "user.login",
            vec![Value::map([
                ("pid", Value::String(pid.into())),
                ("serverID", Value::String("game2900161".into())),
            ])],
            ts,
        );
        self.ok(
            "user.createUser",
            vec![Value::Int(1), Value::String(uname.into())],
            ts + 1,
        );
        let (b4, _) = self.ok("user.getUserBeforLogin", vec![], ts + 2);
        let uid = b4.get_field("uid").and_then(Value::as_i64).unwrap() as u64;
        self.ok("user.userLogin", vec![Value::Int(uid as i32)], ts + 3);
        uid
    }

    fn relogin(&mut self, pid: &str, uid: u64, ts: u64) {
        self.ok(
            "user.login",
            vec![Value::map([
                ("pid", Value::String(pid.into())),
                ("serverID", Value::String("game2900161".into())),
            ])],
            ts,
        );
        self.ok("user.userLogin", vec![Value::Int(uid as i32)], ts + 1);
    }

    fn user_fc(&mut self, ts: u64) -> i64 {
        self.ok("user.getUser", vec![], ts)
            .0
            .get_field("fight_force")
            .and_then(Value::as_i64)
            .unwrap()
    }

    fn gold(&mut self, ts: u64) -> i64 {
        self.ok("user.getUser", vec![], ts)
            .0
            .get_field("gold")
            .and_then(Value::as_i64)
            .unwrap()
    }
}

fn temp_w3_cfg(tag: &str) -> (PathBuf, DaemonConfig, Arc<MapiService>) {
    let seq = AUDIT_W3_SEQ.fetch_add(1, AtomicOrdering::Relaxed);
    let tmp = std::env::temp_dir().join(format!(
        "gserver_audit_w3_{tag}_{}_{}",
        std::process::id(),
        seq
    ));
    let _ = std::fs::remove_dir_all(&tmp);
    std::fs::create_dir_all(&tmp).expect("mkdir");
    let cfg = DaemonConfig {
        data_dir: tmp.clone(),
        verify_tickets: false,
        bxh_snapshot_path: None,
        ..DaemonConfig::default()
    };
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
    (tmp, cfg, mapi)
}

#[test]
fn wave3_hero_upgrade_gifts_destiny_and_cold_restart_regressions() {
    let (tmp, cfg, mapi) = temp_w3_cfg("hero_gifts");
    let ts = 1_796_930_000u64;
    let uid;
    let red_hero_hid: u64;
    let expected_red_htid: u32;

    {
        let mut c = W3Client::open(cfg.clone(), Arc::clone(&mapi));
        uid = c.login_new("pid_w3_hero", "Wave3Hero", ts);
        c.ok(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/level 100".into())],
            ts + 5,
        );
        c.ok(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/copper 50000000".into())],
            ts + 6,
        );
        c.ok(
            "chat.sendWorld",
            vec![Value::Int(1), Value::String("/gold 50000".into())],
            ts + 7,
        );

        // Pick an authentic hero template that has a `red_evolved_htid > 0`.
        let tpl = gserver_data::HEROES
            .iter()
            .find(|h| h.red_evolved_htid > 0 && h.htid >= 100)
            .expect("template with red_evolved_htid");
        expected_red_htid = tpl.red_evolved_htid;
        red_hero_hid = {
            let mut g = c.world.inner.lock();
            g.store
                .mutate_player(uid, ts + 8, |p| p.summon_hero(tpl.htid, 50))
                .expect("summon hero")
        };

        // 1. hero.upgrade: 5 stages max; stage 5 transitions htid -> red_evolved_htid; 6th fails!
        for step in 1..=5 {
            let (ret, _) = c.ok(
                "hero.upgrade",
                vec![Value::Int(red_hero_hid as i32)],
                ts + 10 + step as u64,
            );
            assert_eq!(
                ret.get_field("upgrade_level").and_then(Value::as_i64),
                Some(step)
            );
        }
        assert!(c
            .err(
                "hero.upgrade",
                vec![Value::Int(red_hero_hid as i32)],
                ts + 20
            )
            .contains("hero_max_upgrade_level"));
        {
            let g = c.world.inner.lock();
            let h = &g.store.get_player(uid).unwrap().heroes[&red_hero_hid];
            assert_eq!(
                h.htid, expected_red_htid,
                "hero.upgrade stage 5 must transition htid to red_evolved_htid"
            );
        }

        // 2. ColorGold / TrayGold / GildGold / IronGold gifts persist on HeroInstance & wire!
        let (ok_gold, _) = c.ok(
            "heroGold.oneKeyGold",
            vec![Value::Int(red_hero_hid as i32)],
            ts + 25,
        );
        assert!(
            ok_gold.get_field("gild_gold_rank").is_some()
                && ok_gold.get_field("iron_gold_rank").is_some(),
            "oneKey response must include gild/iron gold fields"
        );
        assert!(
            ok_gold
                .get_field("hero_gold_rank")
                .and_then(Value::as_i64)
                .unwrap_or(0)
                >= 1,
            "oneKeyGold must roll full rank tier (5 sub-steps)"
        );

        c.ok(
            "colorGold.addGift",
            vec![Value::Int(red_hero_hid as i32), Value::Int(101)],
            ts + 26,
        );
        c.ok(
            "trayGold.addGift",
            vec![Value::Int(red_hero_hid as i32), Value::Int(201)],
            ts + 27,
        );
        c.ok(
            "gildGold.addGift",
            vec![Value::Int(red_hero_hid as i32), Value::Int(301)],
            ts + 28,
        );
        c.ok(
            "ironGold.addGift",
            vec![Value::Int(red_hero_hid as i32), Value::Int(401)],
            ts + 29,
        );
        let g_pre_rst = c.gold(ts + 30);
        c.ok(
            "colorGold.resetGift",
            vec![Value::Int(red_hero_hid as i32)],
            ts + 31,
        );
        assert_eq!(
            c.gold(ts + 32),
            g_pre_rst - 200,
            "gift reset must deduct 200 Gold"
        );
        // Re-add colorGold gift 102 so all 4 gift maps are populated for cold-restart check.
        c.ok(
            "colorGold.addGift",
            vec![Value::Int(red_hero_hid as i32), Value::Int(102)],
            ts + 33,
        );

        // 3. Destiny: rejects at 0 stars, deducts stars (never adds!), upgrades protagonist at node 12!
        assert!(c
            .err("destiny.addNode", vec![Value::Int(1)], ts + 40)
            .contains("not_enough_destiny_star"));
        {
            let mut g = c.world.inner.lock();
            g.store
                .mutate_player(uid, ts + 41, |p| {
                    p.destiny_star = 15;
                    Ok(())
                })
                .expect("seed destiny stars");
        }
        let (d1, _) = c.ok("destiny.addNode", vec![Value::Int(1)], ts + 42);
        assert_eq!(d1.get_field("destiny").and_then(Value::as_i64), Some(1));
        assert_eq!(
            d1.get_field("destiny_star").and_then(Value::as_i64),
            Some(14),
            "destiny.addNode must DEDUCT destiny_star, not add"
        );
        // Batch light up to node 12 -> upgrades protagonist utid/htid to quality tier 1!
        c.ok("destiny.oneKeyAddNode", vec![Value::Int(11)], ts + 43);
        c.ok("destiny.addNode", vec![Value::Int(12)], ts + 44);
        {
            let g = c.world.inner.lock();
            let p = g.store.get_player(uid).unwrap();
            assert_eq!(p.destiny, 12);
            assert_eq!(p.destiny_star, 3);
            assert_ne!(
                p.utid, 1,
                "reaching astrolabe node 12 must upgrade protagonist utid"
            );
        }

        c.world.flush_persistence().expect("flush");
    }

    // Cold SQLite restart: verify red_evolved_htid, all 4 gold gift maps, and destiny/utid persisted!
    {
        let mut c2 = W3Client::open(cfg, mapi);
        c2.relogin("pid_w3_hero", uid, ts + 200);
        let (all_h, _) = c2.ok("hero.getAllHeroes", vec![], ts + 205);
        let h_wire = all_h
            .get_field(&red_hero_hid.to_string())
            .expect("persisted hero");
        assert_eq!(
            h_wire.get_field("htid").and_then(Value::as_i64),
            Some(i64::from(expected_red_htid))
        );
        assert_eq!(
            h_wire
                .get_field("va_color_gold_gift")
                .and_then(|m| m.get_field("102"))
                .and_then(Value::as_i64),
            Some(1),
            "va_color_gold_gift must persist and be emitted in wire JSON"
        );
        assert_eq!(
            h_wire
                .get_field("va_nirvana_gold_gift")
                .and_then(|m| m.get_field("201"))
                .and_then(Value::as_i64),
            Some(1)
        );
        assert_eq!(
            h_wire
                .get_field("va_gild_gold_gift")
                .and_then(|m| m.get_field("301"))
                .and_then(Value::as_i64),
            Some(1)
        );
        assert_eq!(
            h_wire
                .get_field("va_iron_gold_gift")
                .and_then(|m| m.get_field("401"))
                .and_then(Value::as_i64),
            Some(1)
        );
    }

    let _ = std::fs::remove_dir_all(&tmp);
}

#[test]
fn wave3_materials_refinery_skins_and_lc_parity_regressions() {
    let (tmp, cfg, mapi) = temp_w3_cfg("mats_lc");
    let ts = 1_796_930_000u64;

    let mut c = W3Client::open(cfg, mapi);
    let uid = c.login_new("pid_w3_mats", "Wave3Mats", ts);
    c.ok(
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/level 100".into())],
        ts + 5,
    );
    c.ok(
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/copper 50000000".into())],
        ts + 6,
    );
    c.ok(
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/gold 50000".into())],
        ts + 7,
    );

    // 1. heroPill.promote enforces filled inlay slots AND 10029 stones.
    assert!(c
        .err("heroPill.promote", vec![Value::Int(10_000_001)], ts + 10)
        .contains("pill_slots_not_full"));
    c.ok(
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/item 1200301 5".into())],
        ts + 11,
    );
    c.ok(
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/item 1200401 5".into())],
        ts + 12,
    );
    c.ok(
        "heroPill.inlayOnekey",
        vec![Value::Int(10_000_001)],
        ts + 13,
    );
    // Inlay slots filled, but 0 stones (10029) -> must reject!
    assert!(c
        .err("heroPill.promote", vec![Value::Int(10_000_001)], ts + 14)
        .contains("insufficient_item"));
    c.ok(
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/item 10029 200".into())],
        ts + 15,
    );
    let fc_pre_pill = c.user_fc(ts + 16);
    c.ok("heroPill.promote", vec![Value::Int(10_000_001)], ts + 17);
    assert!(
        c.user_fc(ts + 18) > fc_pre_pill,
        "heroPill.promote must increase hero LC"
    );

    // 2. forge.upgradeRune strictly requires rune item 19030 (no free 5k Copper bypass).
    let arm_id = {
        let mut g = c.world.inner.lock();
        g.store
            .mutate_player(uid, ts + 20, |p| {
                let it = p.add_item(112_001, 1, ts + 20)?[0].clone();
                Ok(it.item_id)
            })
            .expect("add arm")
    };
    assert!(c
        .err(
            "forge.upgradeRune",
            vec![Value::Int(arm_id as i32)],
            ts + 21
        )
        .contains("insufficient_item"));
    c.ok(
        "chat.sendWorld",
        vec![Value::Int(1), Value::String("/item 19030 60".into())],
        ts + 22,
    );
    c.ok(
        "forge.upgradeRune",
        vec![Value::Int(arm_id as i32)],
        ts + 23,
    );

    // 3. forge.composeSoulSkill rejects empty materials.
    assert!(c
        .err(
            "forge.composeSoulSkill",
            vec![Value::Int(5_600_101)],
            ts + 25
        )
        .contains("missing_compose_materials"));

    // 4. heroSkin.upgrade / upgradeStar / reborn enforce materials, copies, and 50g reborn refund!
    assert!(c
        .err("heroSkin.upgrade", vec![Value::Int(1)], ts + 30)
        .contains("insufficient_skin_materials"));
    assert!(c
        .err("heroSkin.upgradeStar", vec![Value::Int(1)], ts + 31)
        .contains("insufficient_skin_copies"));
    {
        let mut g = c.world.inner.lock();
        g.store
            .mutate_player(uid, ts + 32, |p| {
                let mut skins = std::collections::BTreeMap::new();
                skins.insert(
                    "1".into(),
                    PlayerJson::Object(std::collections::BTreeMap::from([
                        ("skin_id".into(), PlayerJson::from(1u32)),
                        ("lv".into(), PlayerJson::from(3u32)),
                        ("num".into(), PlayerJson::from(1u32)),
                    ])),
                );
                p.va_config
                    .insert("hero_skins".into(), PlayerJson::Object(skins));
                Ok(())
            })
            .expect("seed skin");
    }
    c.ok("heroSkin.upgradeStar", vec![Value::Int(1)], ts + 33);
    let g_pre_rb = c.gold(ts + 34);
    c.ok("heroSkin.reborn", vec![Value::Int(1)], ts + 35);
    assert_eq!(c.gold(ts + 36), g_pre_rb - 50);
    {
        let g = c.world.inner.lock();
        let p = g.store.get_player(uid).unwrap();
        let sk = p.va_config["hero_skins"].get("1").unwrap();
        assert_eq!(sk.get("start_lv").and_then(PlayerJson::as_u64), Some(0));
        assert_eq!(
            sk.get("num").and_then(PlayerJson::as_u64),
            Some(1),
            "heroSkin.reborn must refund star copies back into num"
        );
    }

    // 5. VNSG2 `va_use_wash` row decoding & progression LC parity across bingfu/book/beauty/statue/armHouse!
    let fc0 = c.user_fc(ts + 40);
    {
        let mut g = c.world.inner.lock();
        g.store
            .mutate_player(uid, ts + 41, |p| {
                if let Some(h) = p.heroes.get_mut(&10_000_001) {
                    h.va_use_wash.insert("0".into(), PlayerJson::from(101u32));
                }
                p.recalculate_fight_force();
                Ok(())
            })
            .expect("set wash row");
    }
    let fc_wash = c.user_fc(ts + 42);
    assert!(
        fc_wash > fc0,
        "VNSG2 slot->wash_row_id in va_use_wash must increase hero LC ({fc_wash} > {fc0})"
    );

    c.ok("bingfu.compose", vec![Value::Int(1)], ts + 45);
    c.ok(
        "bingfu.levelUp",
        vec![Value::Int(1), Value::Int(5)],
        ts + 46,
    );
    c.ok("bingfu.equip", vec![Value::Int(1), Value::Int(1)], ts + 47);
    let fc_bf = c.user_fc(ts + 48);
    assert!(fc_bf > fc_wash, "equipped bingfu must increase squad LC");

    c.ok(
        "formationBook.levelUp",
        vec![Value::Int(1), Value::Int(5)],
        ts + 49,
    );
    let fc_fb = c.user_fc(ts + 50);
    assert!(
        fc_fb > fc_bf,
        "formationBook.levelUp must increase squad LC"
    );

    c.ok("armHouse.levelUp", vec![], ts + 51);
    c.ok("armHouse.rankUp", vec![], ts + 52);
    let fc_ah = c.user_fc(ts + 53);
    assert!(fc_ah > fc_fb, "armHouse upgrades must increase squad LC");

    c.ok("beauty.upgradeReel", vec![Value::Int(1)], ts + 54);
    let fc_bt = c.user_fc(ts + 55);
    assert!(fc_bt > fc_ah, "beauty.upgradeReel must increase squad LC");

    // 6. Multi-target refinery.rebornArm aggregates rewards across ALL targets.
    let (arm_a, arm_b) = {
        let mut g = c.world.inner.lock();
        g.store
            .mutate_player(uid, ts + 60, |p| {
                let a = p.add_item(101_201, 1, ts + 60)?[0].clone();
                let b = p.add_item(101_201, 1, ts + 60)?[0].clone();
                p.reinforce_arm_vnsg2(a.item_id, false, ts + 61)?;
                p.reinforce_arm_vnsg2(b.item_id, false, ts + 61)?;
                Ok((a.item_id, b.item_id))
            })
            .expect("seed two arms")
    };
    let cop_before = {
        let g = c.world.inner.lock();
        g.store
            .get_player(uid)
            .unwrap()
            .currency(CurrencyType::Copper)
    };
    c.ok(
        "refinery.rebornArm",
        vec![Value::dense_array(vec![
            Value::Int(arm_a as i32),
            Value::Int(arm_b as i32),
        ])],
        ts + 62,
    );
    let cop_after = {
        let g = c.world.inner.lock();
        g.store
            .get_player(uid)
            .unwrap()
            .currency(CurrencyType::Copper)
    };
    assert!(
        cop_after > cop_before,
        "multi-target rebornArm must refund copper for both arms"
    );

    let _ = std::fs::remove_dir_all(&tmp);
}
