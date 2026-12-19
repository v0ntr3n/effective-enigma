use std::collections::BTreeMap;

use crate::bag::{BagDelta, BagType, ItemClass};
use crate::error::{PlayerError, Result};
use crate::json::JsonValue;
use crate::models::{CurrencyType, PlayerProfile};

use super::forge_furnace::{ExploreSoulOutcome, GodArmAction};
use super::va_u32;

impl PlayerProfile {
    pub fn godarm_attach_gem(
        &mut self,
        item_id: u64,
        gem_id_or_gid: u64,
        slot_idx: u32,
        now_ts: u64,
    ) -> Result<BagDelta> {
        let godarm_snap =
            self.require_item_class(item_id, ItemClass::GodArm, "godarm_attach_gem")?;
        let gem_gid = self.resolve_bag_gid_by_id_or_gid(gem_id_or_gid)?;
        let gem_snap = self
            .inventory
            .get_by_gid(gem_gid)
            .cloned()
            .ok_or_else(|| PlayerError::ItemNotFound(format!("gem gid={gem_gid} missing")))?;
        let gem_class = crate::bag::classify_template_id(gem_snap.item_template_id)
            .map(|(c, _)| c)
            .ok();
        if !matches!(gem_class, Some(ItemClass::Gem | ItemClass::GodArmGem)) {
            return Err(PlayerError::InvalidParameter(format!(
                "item gid={gem_gid} (tid={}) is not a Gem",
                gem_snap.item_template_id
            )));
        }
        if gem_snap.is_locked() || self.formation.is_item_equipped(gem_snap.item_id) {
            return Err(PlayerError::ResourceLockedOrDeployed(format!(
                "gem item_id={} is locked or equipped",
                gem_snap.item_id
            )));
        }
        let slot_zero = (slot_idx.clamp(1, 4) - 1) as usize;
        let slot_key = slot_idx.clamp(1, 4).to_string();
        let prev_gem_tid = match godarm_snap.va_item_text.get("godArm_va_gem") {
            Some(JsonValue::Array(arr)) => arr
                .get(slot_zero)
                .and_then(JsonValue::as_u64)
                .unwrap_or(0) as u32,
            Some(JsonValue::Object(m)) => m
                .get(&slot_key)
                .and_then(JsonValue::as_u64)
                .unwrap_or(0) as u32,
            _ => 0,
        };
        let mut bag_deltas = self.remove_item_by_gid_with_delta(gem_gid, 1)?.1;
        if prev_gem_tid > 0 {
            if let Ok((_, ret_delta)) = self.add_item_with_delta(prev_gem_tid, 1, now_ts) {
                bag_deltas.merge(ret_delta);
            }
        }
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let mut gem_arr = match it.va_item_text.get("godArm_va_gem") {
                Some(JsonValue::Array(arr)) => {
                    let mut v = arr.clone();
                    v.resize(4, JsonValue::Null);
                    v
                }
                Some(JsonValue::Object(m)) => (1..=4u32)
                    .map(|i| {
                        m.get(&i.to_string())
                            .and_then(JsonValue::as_u64)
                            .filter(|&tid| tid > 0)
                            .map(JsonValue::from)
                            .unwrap_or(JsonValue::Null)
                    })
                    .collect(),
                _ => vec![JsonValue::Null; 4],
            };
            gem_arr[slot_zero] = JsonValue::from(gem_snap.item_template_id);
            it.va_item_text
                .insert("godArm_va_gem".into(), JsonValue::Array(gem_arr));
        })?;
        Ok(bag_deltas)
    }

    pub fn godarm_wash_upgrade(
        &mut self,
        item_id: u64,
        action: GodArmAction,
        is_ten: bool,
        now_ts: u64,
    ) -> Result<(JsonValue, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::GodArm, "godarm_wash_upgrade")?;
        let cur_up = va_u32(&snap, "upgrade_level", 0);
        let max_up = gserver_data::equip_progression::GODARM_WASH_MAX_TABLE.len() as u32;
        let steps = match action {
            GodArmAction::Upgrade => {
                if cur_up >= max_up {
                    return Err(PlayerError::InvalidParameter("already_max_level".into()));
                }
                (if is_ten { 10u32 } else { 1 }).min(max_up - cur_up)
            }
            _ => {
                if is_ten {
                    10u32
                } else {
                    1
                }
            }
        };
        let mut bag_deltas = BagDelta::new();
        let mut spent_19007 = 0u32;
        let mut upgrade_steps_done = steps;
        match action {
            GodArmAction::Upgrade => {
                let is_tm = self.is_tm_profile();
                let db = gserver_data::progression_costs::progression_costs_db();
                let mut done = 0u32;
                for s in 0..steps {
                    let idx = cur_up.saturating_add(s);
                    let step_cost = db
                        .step(is_tm, "godarm_upgrade", snap.item_template_id, idx)
                        .map(|(_, st)| st.clone())
                        .unwrap_or_else(|| gserver_data::progression_costs::ProgressionStep {
                            items: vec![(19_008, idx.saturating_add(1).saturating_mul(360))],
                            copper: u64::from(idx.saturating_add(1)) * 100_000,
                            gold: 0,
                            extra: Vec::new(),
                        });
                    match self.consume_progression_step(&step_cost, Some(item_id), 0, now_ts) {
                        Ok(d) => {
                            bag_deltas.merge(d);
                            done += 1;
                        }
                        Err(e) if done == 0 => return Err(e),
                        Err(_) => break,
                    }
                }
                upgrade_steps_done = done;
            }
            GodArmAction::Evolve => {
                let cur_prog = va_u32(&snap, "progress_level", 0);
                if cur_prog >= 50 {
                    return Err(PlayerError::InvalidParameter("godarm_evolve_max".into()));
                }
                let need_19008 = cur_prog.saturating_add(1).saturating_mul(200);
                let avail = self.inventory.count_by_template(19_008);
                if avail < u64::from(need_19008) {
                    return Err(PlayerError::InsufficientItemCount {
                        template_id: 19_008,
                        available: avail,
                        required: u64::from(need_19008),
                    });
                }
                self.consume_currency(CurrencyType::Copper, 25_000, now_ts)?;
                bag_deltas.merge(
                    self.remove_item_by_template_with_delta(19_008, need_19008)?
                        .1,
                );
            }
            GodArmAction::Wash => {
                let need_19007 = godarm_wash_stone_cost(cur_up).saturating_mul(steps);
                let avail = self.inventory.count_by_template(19_007);
                if avail < u64::from(need_19007) {
                    return Err(PlayerError::InsufficientItemCount {
                        template_id: 19_007,
                        available: avail,
                        required: u64::from(need_19007),
                    });
                }
                bag_deltas.merge(
                    self.remove_item_by_template_with_delta(19_007, need_19007)?
                        .1,
                );
                spent_19007 = need_19007;
            }
            GodArmAction::ReplaceWash => {}
        }

        let va_json = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let up = va_u32(it, "upgrade_level", 0);
            let max_v = godarm_wash_max(up);
            match action {
                GodArmAction::Upgrade => {
                    let next = up.saturating_add(upgrade_steps_done).min(max_up);
                    it.va_item_text
                        .insert("upgrade_level".into(), JsonValue::from(next));
                    it.va_item_text
                        .insert("godArm_wash".into(), godarm_triple_json([0, 0, 0]));
                    it.va_item_text
                        .insert("godArm_last_wash".into(), godarm_triple_json([0, 0, 0]));
                }
                GodArmAction::Evolve => {
                    let next = va_u32(it, "progress_level", 0).saturating_add(1).min(50);
                    it.va_item_text
                        .insert("progress_level".into(), JsonValue::from(next));
                }
                GodArmAction::Wash => {
                    let cur_v = read_godarm_triple(&it.va_item_text, "godArm_wash");
                    let step_v = [
                        (max_v[0] / 10).max(120),
                        (max_v[1] / 10).max(12),
                        (max_v[2] / 10).max(12),
                    ];
                    let delta = [
                        step_v[0]
                            .saturating_mul(steps)
                            .min(max_v[0].saturating_sub(cur_v[0])),
                        step_v[1]
                            .saturating_mul(steps)
                            .min(max_v[1].saturating_sub(cur_v[1])),
                        step_v[2]
                            .saturating_mul(steps)
                            .min(max_v[2].saturating_sub(cur_v[2])),
                    ];
                    it.va_item_text
                        .insert("godArm_last_wash".into(), godarm_triple_json(delta));
                    if spent_19007 > 0 {
                        record_godarm_wash_cost(&mut it.va_item_text, spent_19007);
                    }
                }
                GodArmAction::ReplaceWash => {
                    let cur_v = read_godarm_triple(&it.va_item_text, "godArm_wash");
                    let last_v = read_godarm_triple(&it.va_item_text, "godArm_last_wash");
                    let merged = [
                        cur_v[0].saturating_add(last_v[0]).min(max_v[0]),
                        cur_v[1].saturating_add(last_v[1]).min(max_v[1]),
                        cur_v[2].saturating_add(last_v[2]).min(max_v[2]),
                    ];
                    it.va_item_text
                        .insert("godArm_wash".into(), godarm_triple_json(merged));
                    it.va_item_text
                        .insert("godArm_last_wash".into(), godarm_triple_json([0, 0, 0]));
                }
            }
            JsonValue::Object(it.va_item_text.clone())
        })?;
        Ok((va_json, bag_deltas))
    }

    pub fn godarm_one_key_wash(
        &mut self,
        item_id: u64,
        now_ts: u64,
    ) -> Result<([u32; 3], u32, BagDelta)> {
        let snap = self.require_item_class(item_id, ItemClass::GodArm, "godarm_one_key_wash")?;
        let cur_up = va_u32(&snap, "upgrade_level", 0);
        let max_v = godarm_wash_max(cur_up);
        let cur_v = read_godarm_triple(&snap.va_item_text, "godArm_wash");
        let step_v = [
            (max_v[0] / 10).max(120),
            (max_v[1] / 10).max(12),
            (max_v[2] / 10).max(12),
        ];
        let need_steps = (0..3)
            .map(|i| max_v[i].saturating_sub(cur_v[i]).div_ceil(step_v[i]))
            .max()
            .unwrap_or(0);
        if need_steps == 0 {
            return Ok((cur_v, 0, BagDelta::new()));
        }

        let per_step = godarm_wash_stone_cost(cur_up);
        let avail_19007 = self
            .inventory
            .count_by_template(19_007)
            .min(u64::from(u32::MAX)) as u32;
        let mut bag_deltas = BagDelta::new();
        let (do_steps, spent_19007) = if avail_19007 >= per_step {
            let ds = need_steps.min(avail_19007 / per_step).max(1);
            let spent = ds.saturating_mul(per_step);
            bag_deltas.merge(self.remove_item_by_template_with_delta(19_007, spent)?.1);
            (ds, spent)
        } else {
            let _ = now_ts;
            return Err(PlayerError::InsufficientItemCount {
                template_id: 19_007,
                available: u64::from(avail_19007),
                required: u64::from(per_step),
            });
        };

        let next_v = self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let merged = [
                cur_v[0]
                    .saturating_add(step_v[0].saturating_mul(do_steps))
                    .min(max_v[0]),
                cur_v[1]
                    .saturating_add(step_v[1].saturating_mul(do_steps))
                    .min(max_v[1]),
                cur_v[2]
                    .saturating_add(step_v[2].saturating_mul(do_steps))
                    .min(max_v[2]),
            ];
            it.va_item_text
                .insert("godArm_wash".into(), godarm_triple_json(merged));
            it.va_item_text
                .insert("godArm_last_wash".into(), godarm_triple_json([0, 0, 0]));
            if spent_19007 > 0 {
                record_godarm_wash_cost(&mut it.va_item_text, spent_19007);
            }
            merged
        })?;
        Ok((next_v, spent_19007, bag_deltas))
    }

    pub fn godarm_cancel_wash(&mut self, item_id: u64) -> Result<BagDelta> {
        self.require_item_class(item_id, ItemClass::GodArm, "godarm_cancel_wash")?;
        let mut bag_deltas = BagDelta::new();
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            it.va_item_text
                .insert("godArm_last_wash".into(), godarm_triple_json([0, 0, 0]));
        })?;
        Ok(bag_deltas)
    }

    pub fn godarm_set_lock(&mut self, item_id: u64, locked: bool) -> Result<BagDelta> {
        self.require_item_class(item_id, ItemClass::GodArm, "godarm_set_lock")?;
        let mut bag_deltas = BagDelta::new();
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            it.va_item_text
                .insert("godArm_lock".into(), JsonValue::from(u32::from(locked)));
        })?;
        Ok(bag_deltas)
    }

    pub fn godarm_real_wash(
        &mut self,
        item_id: u64,
        slot_idx: usize,
        now_ts: u64,
    ) -> Result<(u32, bool, BagDelta)> {
        self.require_item_class(item_id, ItemClass::GodArm, "godarm_real_wash")?;
        let idx = slot_idx.min(3);
        let mut bag_deltas = BagDelta::new();
        let used_gold = if self.inventory.count_by_template(19_011) >= 1 {
            bag_deltas.merge(self.remove_item_by_template_with_delta(19_011, 1)?.1);
            false
        } else {
            self.consume_currency(CurrencyType::Gold, 20, now_ts)?;
            true
        };
        let pool = gserver_data::equip_progression::godarm_realwash_pool(idx);
        let pick_idx = (now_ts
            .wrapping_add(self.revision)
            .wrapping_add(idx as u64 * 7)
            .wrapping_add(item_id)) as usize
            % pool.len().max(1);
        let wash_id = pool.get(pick_idx).copied().unwrap_or(101);
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let mut last = read_godarm_quad(&it.va_item_text, "godArm_real_wash_last_info");
            last[idx] = wash_id;
            it.va_item_text
                .insert("godArm_real_wash_last_info".into(), godarm_quad_json(last));
            let mut cnt = read_godarm_quad(&it.va_item_text, "godArm_real_wash_count");
            cnt[idx] = cnt[idx].saturating_add(1);
            it.va_item_text
                .insert("godArm_real_wash_count".into(), godarm_quad_json(cnt));
        })?;
        Ok((wash_id, used_gold, bag_deltas))
    }

    pub fn godarm_real_wash_commit(
        &mut self,
        item_id: u64,
        slot_idx: usize,
        save: bool,
    ) -> Result<BagDelta> {
        self.require_item_class(item_id, ItemClass::GodArm, "godarm_real_wash_commit")?;
        let idx = slot_idx.min(3);
        let mut bag_deltas = BagDelta::new();
        self.mutate_item_and_finish(item_id, &mut bag_deltas, |it| {
            let mut last = read_godarm_quad(&it.va_item_text, "godArm_real_wash_last_info");
            if save && last[idx] > 0 {
                let mut cur = read_godarm_quad(&it.va_item_text, "godArm_real_wash");
                cur[idx] = last[idx];
                it.va_item_text
                    .insert("godArm_real_wash".into(), godarm_quad_json(cur));
            }
            last[idx] = 0;
            it.va_item_text
                .insert("godArm_real_wash_last_info".into(), godarm_quad_json(last));
        })?;
        Ok(bag_deltas)
    }

    pub fn godarm_real_wash_swap(
        &mut self,
        src_id: u64,
        dst_id: u64,
        now_ts: u64,
    ) -> Result<BagDelta> {
        if src_id == dst_id {
            return Err(PlayerError::InvalidParameter(
                "godarm_real_wash_swap requires two distinct GodArm items".into(),
            ));
        }
        let src_snap =
            self.require_item_class(src_id, ItemClass::GodArm, "godarm_real_wash_swap")?;
        let dst_snap =
            self.require_item_class(dst_id, ItemClass::GodArm, "godarm_real_wash_swap")?;
        // Authentic godarm_realwash.db::godarm_realwash_config.realwash_change_use = 2|0|100
        self.consume_currency(CurrencyType::Gold, 100, now_ts)?;
        let src_rw = read_godarm_quad(&src_snap.va_item_text, "godArm_real_wash");
        let dst_rw = read_godarm_quad(&dst_snap.va_item_text, "godArm_real_wash");
        let mut bag_deltas = BagDelta::new();
        self.mutate_item_and_finish(src_id, &mut bag_deltas, |it| {
            it.va_item_text
                .insert("godArm_real_wash".into(), godarm_quad_json(dst_rw));
        })?;
        self.mutate_item_and_finish(dst_id, &mut bag_deltas, |it| {
            it.va_item_text
                .insert("godArm_real_wash".into(), godarm_quad_json(src_rw));
        })?;
        Ok(bag_deltas)
    }

    pub fn explore_soul(
        &mut self,
        times: u32,
        quick: bool,
        use_gold: bool,
        now_ts: u64,
    ) -> Result<ExploreSoulOutcome> {
        const STAGE_SPIRIT_POOLS: [[u32; 6]; 5] = [
            [200_002, 201_001, 201_002, 201_003, 201_004, 201_006],
            [200_003, 202_001, 202_002, 202_003, 202_004, 202_006],
            [200_004, 203_001, 203_002, 203_003, 203_004, 203_006],
            [204_001, 204_002, 204_003, 204_004, 204_005, 204_006],
            [204_001, 204_006, 205_001, 205_002, 205_003, 205_006],
        ];
        let count = (if quick { times.max(10) } else { times.max(1) }).min(50);
        self.ensure_bag_grid_capacity(BagType::Spirit, count)?;

        let (copper_spent, gold_spent) = if use_gold {
            let gc = u64::from(count) * 20;
            self.consume_currency(CurrencyType::Gold, gc, now_ts)?;
            (0, gc)
        } else {
            let cc = u64::from(count) * 8_000;
            self.consume_currency(CurrencyType::Copper, cc, now_ts)?;
            (cc, 0)
        };

        let mut npc_stage = self
            .raffle_state
            .get("spirit_npc")
            .and_then(JsonValue::as_u64)
            .unwrap_or(1) as u32;
        let (mut created_spirits, mut bag_deltas) =
            (Vec::with_capacity(count as usize), BagDelta::new());

        for i in 0..count {
            let pool = &STAGE_SPIRIT_POOLS[if use_gold {
                3
            } else {
                (npc_stage.clamp(1, 5) - 1) as usize
            }];
            let pick = (now_ts as usize)
                .wrapping_add(i as usize * 7)
                .wrapping_add(self.revision as usize)
                % pool.len();
            let (added, d) = self.add_item_with_delta(pool[pick], 1, now_ts)?;
            bag_deltas.merge(d);
            created_spirits.extend(added);
            npc_stage = if npc_stage >= 5 { 1 } else { npc_stage + 1 };
        }

        let spirit_coin_gained = u64::from(count) * 50;
        self.grant_currency(CurrencyType::SpiritCoin, spirit_coin_gained, now_ts);
        self.raffle_state
            .insert("spirit_npc".into(), JsonValue::from(npc_stage));
        self.bump_revision();
        Ok(ExploreSoulOutcome {
            created_spirits,
            spirit_coin_gained,
            copper_spent,
            gold_spent,
            npc_stage,
            bag_deltas,
        })
    }
}

fn godarm_wash_max(cur_up: u32) -> [u32; 3] {
    gserver_data::equip_progression::godarm_wash_max_authentic(cur_up)
}

fn godarm_wash_stone_cost(cur_up: u32) -> u32 {
    match cur_up {
        0..=1 => 1,
        2..=4 => 2,
        5..=7 => 3,
        _ => 4,
    }
}

fn read_godarm_triple(va: &BTreeMap<String, JsonValue>, key: &str) -> [u32; 3] {
    let mut out = [0u32; 3];
    if let Some(arr) = va.get(key).and_then(JsonValue::as_array) {
        for (i, slot) in out.iter_mut().enumerate() {
            *slot = arr.get(i).and_then(JsonValue::as_u64).unwrap_or(0) as u32;
        }
    }
    out
}

fn godarm_triple_json(v: [u32; 3]) -> JsonValue {
    JsonValue::Array(vec![
        JsonValue::from(v[0]),
        JsonValue::from(v[1]),
        JsonValue::from(v[2]),
    ])
}

fn read_godarm_quad(va: &BTreeMap<String, JsonValue>, key: &str) -> [u32; 4] {
    let mut out = [0u32; 4];
    if let Some(arr) = va.get(key).and_then(JsonValue::as_array) {
        for (i, slot) in out.iter_mut().enumerate() {
            *slot = arr.get(i).and_then(JsonValue::as_u64).unwrap_or(0) as u32;
        }
    }
    out
}

fn godarm_quad_json(v: [u32; 4]) -> JsonValue {
    JsonValue::Array(vec![
        JsonValue::from(v[0]),
        JsonValue::from(v[1]),
        JsonValue::from(v[2]),
        JsonValue::from(v[3]),
    ])
}

fn record_godarm_wash_cost(va: &mut BTreeMap<String, JsonValue>, spent_19007: u32) {
    let mut cost_obj = va
        .get("godArm_wash_cost")
        .and_then(JsonValue::as_object)
        .cloned()
        .unwrap_or_default();
    let prev = cost_obj
        .get("19007")
        .and_then(JsonValue::as_u64)
        .unwrap_or(0);
    cost_obj.insert(
        "19007".into(),
        JsonValue::from(prev.saturating_add(u64::from(spent_19007))),
    );
    va.insert("godArm_wash_cost".into(), JsonValue::Object(cost_obj));
}
