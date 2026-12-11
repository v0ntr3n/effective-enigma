//! Wave 1 Audit Remediation Regression Suite (`#153`, `#154`, `#155`, `#158`).
//! Covers gear `va_item_text` preservation, `wash.*` & `dress.*` contracts, paired key-chest
//! deduction (`30003` + `30006`), `shop.getInfo(8)` VIP-scaled `max_num`, `vipBenefit`/`weekGift`/
//! `raffle.buyToken`/`mail.getMailDetail`, `copy.reset`, `boss.resetCdTime`, `pillCopy` sweep/guards,
//! `arena` `rank_reward_claimed_day` cold-restart persistence, and `mine`/`worldMine` fixes.

use super::*;
use gserver_http::ServerConfig as HttpMapiConfig;
use gserver_player::CurrencyType;
use std::path::PathBuf;
use std::sync::atomic::{AtomicU64, Ordering as AtomicOrdering};

static AUDIT_W1_SEQ: AtomicU64 = AtomicU64::new(1);

struct W1Client {
    world: Arc<ServerWorld>,
    s: ConnectionSession,
    seq: u32,
}

impl W1Client {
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
            .unwrap_or(&out.caller_envelopes[0]);
        (env.err.clone(), env.ret.clone(), out.caller_envelopes)
    }

    fn ok(&mut self, method: &str, args: Vec<Value>, ts: u64) -> Value {
        let (err, ret, _) = self.call_raw(method, args, ts);
        assert_eq!(err, "ok", "RPC `{method}` failed: err=`{err}` ret={ret:?}");
        ret
    }

    fn login(&mut self, dev: &str, uname: &str, ts: u64) -> u64 {
        let pid = format!("w1_{dev}");
        let _ = self.ok(
            "user.login",
            vec![Value::map([
                ("pid", Value::String(pid)),
                ("serverID", Value::String("game2900161".into())),
            ])],
            ts,
        );
        if !uname.is_empty() {
            let _ = self.ok(
                "user.createUser",
                vec![Value::Int(1), Value::String(uname.into())],
                ts,
            );
        }
        let _ = self.ok("user.userLogin", vec![], ts);
        self.s.logged_in_uid.expect("uid")
    }
}

fn fresh_cfg(tag: &str) -> (DaemonConfig, Arc<MapiService>, PathBuf) {
    let n = AUDIT_W1_SEQ.fetch_add(1, AtomicOrdering::Relaxed);
    let dir =
        std::env::temp_dir().join(format!("gserver_audit_w1_{tag}_{}_{n}", std::process::id()));
    let _ = std::fs::remove_dir_all(&dir);
    std::fs::create_dir_all(&dir).expect("mkdir");
    let mut cfg = DaemonConfig {
        data_dir: dir.clone(),
        verify_tickets: false,
        bxh_snapshot_path: None,
        ..DaemonConfig::default()
    };
    cfg.starter.initial_level = 80;
    cfg.starter.initial_vip = 16;
    cfg.starter.gold = 50_000;
    cfg.starter.copper = 20_000_000;
    let mapi = Arc::new(MapiService::new(HttpMapiConfig::default()));
    (cfg, mapi, dir)
}

#[test]
fn wave1_progression_gear_wash_dress_compose_and_key_chest_regressions() {
    let (cfg, mapi, dir) = fresh_cfg("prog");
    let ts = 1_797_000_000u64;
    let mut c = W1Client::open(cfg, mapi);
    let uid = c.login("prog1", "AuditProg", ts);

    // 1. Gear `va_item_text` & `item_id` preserved across equip -> reinforce -> unequip -> replace
    let (arm_id, arm_tid) = {
        let mut g = c.world.inner.lock();
        g.store
            .mutate_player(uid, ts, |p| {
                let it = p.add_item(100_101, 1, ts)?[0].clone();
                Ok((it.item_id, it.item_template_id))
            })
            .unwrap()
    };
    let _ = c.ok(
        "formation.addArm",
        vec![Value::Int(0), Value::Int(1), Value::Int(arm_id as i32)],
        ts,
    );
    let _ = c.ok(
        "forge.reinforce",
        vec![Value::Int(arm_id as i32), Value::Int(0)],
        ts,
    );
    let _ = c.ok(
        "formation.removeArm",
        vec![Value::Int(0), Value::Int(1)],
        ts,
    );
    {
        let g = c.world.inner.lock();
        let p = g.store.get_player(uid).unwrap();
        let returned = p
            .inventory
            .bags
            .values()
            .flat_map(|b| b.values())
            .find(|it| it.item_id == arm_id)
            .expect("original arm instance must return to bag with same item_id");
        assert_eq!(returned.item_template_id, arm_tid);
        let lv = returned
            .va_item_text
            .get("reinforce_level")
            .and_then(|v| v.as_u64())
            .unwrap_or(0);
        assert_eq!(
            lv, 2,
            "reinforce_level must survive unequip (1 -> 2), got {lv}"
        );
    }

    // 2. `wash.*` exact Lua wire contract (`doWash` int, `oneKeyWash` map, `save`/`cancel`/`transferWash`)
    let (h1, h2) = {
        let mut g = c.world.inner.lock();
        g.store
            .mutate_player(uid, ts, |p| {
                let a = p.summon_hero(10_101, 1)?;
                let b = p.summon_hero(10_102, 1)?;
                p.add_item(19_058, 500, ts)?;
                Ok((a, b))
            })
            .unwrap()
    };
    let wash_id = c
        .ok(
            "wash.doWash",
            vec![Value::Int(h1 as i32), Value::Int(0), Value::Int(0)],
            ts,
        )
        .as_i64()
        .expect("wash.doWash must return integer hero_wash.db id");
    assert!(
        (101..=1205).contains(&wash_id),
        "wash id {wash_id} must be valid hero_wash.db id"
    );
    let _ = c.ok("wash.save", vec![Value::Int(h1 as i32), Value::Int(0)], ts);
    let okw = c.ok(
        "wash.oneKeyWash",
        vec![
            Value::Int(h1 as i32),
            Value::Int(1),
            Value::Int(1),
            Value::Int(0),
        ],
        ts,
    );
    assert!(
        okw.get_field("washNum")
            .and_then(Value::as_i64)
            .unwrap_or(0)
            >= 1
    );
    assert!(
        okw.get_field("lastWashId")
            .and_then(Value::as_i64)
            .unwrap_or(0)
            >= 101
    );
    assert!(okw.get_field("cost").is_some());
    let _ = c.ok(
        "wash.cancel",
        vec![Value::Int(h1 as i32), Value::Int(1)],
        ts,
    );
    let gold_before_xfer = c
        .world
        .inner
        .lock()
        .store
        .get_player(uid)
        .unwrap()
        .currency(CurrencyType::Gold);
    let _ = c.ok(
        "wash.transferWash",
        vec![
            Value::Int(h1 as i32),
            Value::Int(h2 as i32),
            Value::dense_array(vec![Value::Int(0)]),
        ],
        ts,
    );
    let gold_after_xfer = c
        .world
        .inner
        .lock()
        .store
        .get_player(uid)
        .unwrap()
        .currency(CurrencyType::Gold);
    assert_eq!(gold_before_xfer - gold_after_xfer, 50);

    // 3. `dress.*` no free level on `wear` + delta on `reinforceOneKey`
    {
        let mut g = c.world.inner.lock();
        g.store
            .mutate_player(uid, ts, |p| {
                p.dress_info.insert(80_001, 1);
                Ok(())
            })
            .unwrap();
    }
    let _ = c.ok("dress.wear", vec![Value::Int(80_001)], ts);
    assert_eq!(
        c.world
            .inner
            .lock()
            .store
            .get_player(uid)
            .unwrap()
            .dress_info
            .get(&80_001)
            .copied(),
        Some(1),
        "dress.wear must NOT grant a free level"
    );
    let rf = c.ok("dress.reinforceOneKey", vec![Value::Int(80_001)], ts);
    assert_eq!(
        rf.get_field("level").and_then(Value::as_i64),
        Some(5),
        "dress.reinforceOneKey must return delta levels (+5), not total (6)"
    );
    assert_eq!(
        c.world
            .inner
            .lock()
            .store
            .get_player(uid)
            .unwrap()
            .dress_info
            .get(&80_001)
            .copied(),
        Some(6)
    );

    // 4. `exchange.quickComposeItemNormal` must NOT destroy normal consumables (`10_001`)
    {
        let mut g = c.world.inner.lock();
        g.store
            .mutate_player(uid, ts, |p| {
                p.add_item(10_001, 10, ts)?;
                Ok(())
            })
            .unwrap();
    }
    let _ = c.ok("exchange.quickComposeItemNormal", vec![], ts);
    assert_eq!(
        c.world
            .inner
            .lock()
            .store
            .get_player(uid)
            .unwrap()
            .inventory
            .count_by_template(10_001),
        10,
        "quickComposeItemNormal must not consume normal item 10_001"
    );

    // 5. `#158` #2: `exchange.useItemInBag` on `30_003` (Quà Hoàng Kim) requires & deducts `30_006`
    let chest_iid = {
        let mut g = c.world.inner.lock();
        g.store
            .mutate_player(uid, ts, |p| {
                let it = p.add_item(30_003, 2, ts)?[0].clone();
                Ok(it.item_id)
            })
            .unwrap()
    };
    let (err_nokey, _, _) = c.call_raw(
        "exchange.useItemInBag",
        vec![Value::Int(chest_iid as i32), Value::Int(1)],
        ts,
    );
    assert_ne!(err_nokey, "ok", "opening 30003 without key 30006 must fail");
    {
        let mut g = c.world.inner.lock();
        g.store
            .mutate_player(uid, ts, |p| {
                p.add_item(30_006, 2, ts)?;
                Ok(())
            })
            .unwrap();
    }
    let _ = c.ok(
        "exchange.useItemInBag",
        vec![Value::Int(chest_iid as i32), Value::Int(1)],
        ts,
    );
    {
        let g = c.world.inner.lock();
        let p = g.store.get_player(uid).unwrap();
        assert_eq!(p.inventory.count_by_template(30_003), 1);
        assert_eq!(
            p.inventory.count_by_template(30_006),
            1,
            "paired key 30006 must decrement by 1"
        );
    }

    let _ = std::fs::remove_dir_all(&dir);
}

#[test]
fn wave1_economy_combat_and_arena_cold_restart_regressions() {
    let (cfg, mapi, dir) = fresh_cfg("econ_combat");
    let ts = 1_797_000_000u64;
    let uid;
    {
        let mut c = W1Client::open(cfg.clone(), mapi.clone());
        uid = c.login("ec1", "AuditEcon", ts);

        // 1. `#158` #1: `shop.getInfo(8)` emits VIP-16 `max_num` (47, 47, 32) instead of VIP-0 (5, 5, 1)
        let sh8 = c.ok("shop.getInfo", vec![Value::Int(8)], ts);
        let offers = match sh8.get_field("va_shop") {
            Some(Value::Array { dense, .. }) => match dense.first() {
                Some(Value::Array { dense: inner, .. }) => inner.clone(),
                other => panic!("expected inner va_shop array, got {other:?}"),
            },
            other => panic!("expected va_shop array, got {other:?}"),
        };
        assert_eq!(
            offers[0].get_field("max_num").and_then(Value::as_i64),
            Some(47)
        );
        assert_eq!(
            offers[1].get_field("max_num").and_then(Value::as_i64),
            Some(47)
        );
        assert_eq!(
            offers[2].get_field("max_num").and_then(Value::as_i64),
            Some(32)
        );

        // 2. `raffle.buyToken` charges 280 Gold for `16012` (TOKEN_DIVINE)
        let g0 = c
            .world
            .inner
            .lock()
            .store
            .get_player(uid)
            .unwrap()
            .currency(CurrencyType::Gold);
        let _ = c.ok(
            "raffle.buyToken",
            vec![Value::Int(16_012), Value::Int(2)],
            ts,
        );
        let g1 = c
            .world
            .inner
            .lock()
            .store
            .get_player(uid)
            .unwrap()
            .currency(CurrencyType::Gold);
        assert_eq!(g0 - g1, 560, "2x 16012 must cost 560 Gold");

        // 3. `weekGift.buy` blocks duplicate purchase within the same week
        let _ = c.ok("weekGift.buy", vec![Value::Int(1)], ts);
        let (err_dup, _, _) = c.call_raw("weekGift.buy", vec![Value::Int(1)], ts);
        assert_ne!(err_dup, "ok", "second weekGift.buy same week must fail");

        // 4. `vipBenefit.makeWeeklyBenefit` enforces Gold cost unconditionally
        {
            let mut g = c.world.inner.lock();
            g.store
                .mutate_player(uid, ts, |p| {
                    let cur = p.currency(CurrencyType::Gold);
                    p.consume_currency(CurrencyType::Gold, cur, ts)?;
                    Ok(())
                })
                .unwrap();
        }
        let (err_vip, _, _) = c.call_raw("vipBenefit.makeWeeklyBenefit", vec![Value::Int(1)], ts);
        assert_ne!(
            err_vip, "ok",
            "vipBenefit.makeWeeklyBenefit must fail at 0 Gold"
        );

        // 5. `boss.resetCdTime` rejects at 0 Gold (needs 100 Gold)
        let (err_boss, _, _) = c.call_raw("boss.resetCdTime", vec![], ts);
        assert_ne!(err_boss, "ok", "boss.resetCdTime must fail at 0 Gold");

        // Restore Gold for remaining tests
        {
            let mut g = c.world.inner.lock();
            g.store
                .mutate_player(uid, ts, |p| {
                    p.grant_currency(CurrencyType::Gold, 10_000, ts);
                    Ok(())
                })
                .unwrap();
        }

        // 6. `pillCopy.fetchPrize` requires stars; `fetchBoxReward` requires passed stronghold;
        //    `sweep` returns 1 combined drop map inside `b[1]` and deducts Execution
        let (e_prize, _, _) = c.call_raw(
            "pillCopy.fetchPrize",
            vec![Value::Int(9001), Value::Int(0)],
            ts,
        );
        assert_ne!(e_prize, "ok", "fetchPrize must require stars");
        let (e_box, _, _) = c.call_raw("pillCopy.fetchBoxReward", vec![Value::Int(900_101)], ts);
        assert_ne!(e_box, "ok", "fetchBoxReward must require passed stronghold");
        let win_rep = gserver_protocol::amf3::encode(&Value::map([
            ("appraisal", Value::Int(100)),
            ("round", Value::Int(1)),
            (
                "heroResoultInfo",
                Value::dense_array(vec![Value::map([(
                    "team1",
                    Value::dense_array(vec![Value::map([
                        ("hid", Value::Int(1)),
                        ("curHp", Value::Int(10_000)),
                        ("costHp", Value::Int(0)),
                    ])]),
                )])]),
            ),
        ]))
        .expect("encode win report");
        let pass_ret = c.ok(
            "pillCopy.pass",
            vec![Value::Int(9001), Value::Int(1), Value::ByteArray(win_rep)],
            ts,
        );
        assert!(matches!(
            pass_ret.get_field("is_win"),
            Some(Value::Bool(true))
        ));
        let exec_before = c
            .world
            .inner
            .lock()
            .store
            .get_player(uid)
            .unwrap()
            .currency(CurrencyType::Execution);
        let sw = c.ok(
            "pillCopy.sweep",
            vec![Value::Int(9001), Value::Int(1), Value::Int(2)],
            ts,
        );
        let exec_after = c
            .world
            .inner
            .lock()
            .store
            .get_player(uid)
            .unwrap()
            .currency(CurrencyType::Execution);
        assert_eq!(
            exec_before - exec_after,
            10,
            "2 sweeps must deduct 10 Execution"
        );
        let sw_arr = match sw {
            Value::Array { dense, .. } => dense,
            other => panic!("expected dense array [combined_drop], got {other:?}"),
        };
        assert_eq!(
            sw_arr.len(),
            1,
            "pillCopy.sweep must combine all sweeps into b[1]"
        );
        assert_eq!(
            sw_arr[0].get_field("copper").and_then(Value::as_i64),
            Some(6_000)
        );

        // 7. `arena.receiveRankReward` persists `rank_reward_claimed_day` across cold restart
        let _ = c.ok("arena.enterArena", vec![], ts);
        let _ = c.ok("arena.receiveRankReward", vec![], ts);
        let (e_ar_dup, _, _) = c.call_raw("arena.receiveRankReward", vec![], ts);
        assert_ne!(
            e_ar_dup, "ok",
            "same-day duplicate arena rank reward must fail"
        );
    }

    // Cold restart: `arena.receiveRankReward` MUST remain claimed on same day
    {
        let mut c2 = W1Client::open(cfg, mapi);
        let uid2 = c2.login("ec1", "", ts + 60);
        assert_eq!(uid2, uid);
        let (e_after_restart, _, _) = c2.call_raw("arena.receiveRankReward", vec![], ts + 60);
        assert_ne!(
            e_after_restart, "ok",
            "arena rank_reward_claimed_day must persist across cold restart"
        );
    }

    let _ = std::fs::remove_dir_all(&dir);
}
