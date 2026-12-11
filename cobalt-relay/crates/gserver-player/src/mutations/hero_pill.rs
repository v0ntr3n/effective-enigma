//! Hero Pill inlay, promotion, and composition mutations (`heroPill.*`),
//! extracted from `hero_roster.rs` to stay cleanly under the Gate 1 byte ratchet.

use crate::bag::BagDelta;
use crate::error::{PlayerError, Result};
use crate::json::JsonValue;
use crate::models::{
    is_authentic_item_pill_tid, normalize_pill_rank_and_level, pill_config_cost_items,
    pill_config_id_for_rank_level, pill_config_level_stone_cost, PlayerProfile,
};

impl PlayerProfile {
    /// Inlays a single `pill.db` (`pill_config` `1..=35`) slot `1..=#cost_item` on `hid`,
    /// deducting the authentic `item_pill` (`1200101..=1200405`) from bag when present.
    pub fn hero_pill_inlay(
        &mut self,
        hid: u64,
        req_pos: Option<u32>,
        _now_ts: u64,
    ) -> Result<(u32, u32, BagDelta)> {
        let (mut rank, mut level, mut cfg_id, _, mut cur_map) = {
            let h = self
                .heroes
                .get(&hid)
                .ok_or(PlayerError::HeroNotFound(hid))?;
            h.normalized_pill_view()
        };
        if rank >= 7 {
            return Err(PlayerError::InvalidParameter(
                "hero pill already at max rank 7".into(),
            ));
        }
        let mut costs = pill_config_cost_items(cfg_id);
        let pos = match req_pos {
            Some(p) => {
                if p == 0 || (p as usize) > costs.len() {
                    return Err(PlayerError::InvalidParameter(format!(
                        "invalid pill slot pos={p} for pill_config id={cfg_id} (slots=1..={})",
                        costs.len()
                    )));
                }
                p
            }
            None => {
                if let Some(free_pos) =
                    (1..=costs.len() as u32).find(|p| !cur_map.contains_key(&p.to_string()))
                {
                    free_pos
                } else {
                    let (nr, nl) = normalize_pill_rank_and_level(rank, level + 1);
                    if nr >= 7 {
                        let h = self.heroes.get_mut(&hid).expect("verified");
                        h.hero_pill_rank = 7;
                        h.hero_pill_level = 0;
                        h.va_inlay.clear();
                        self.recalculate_fight_force();
                        self.bump_revision();
                        return Ok((35, 1, BagDelta::new()));
                    }
                    rank = nr;
                    level = nl;
                    cfg_id = pill_config_id_for_rank_level(rank, level);
                    costs = pill_config_cost_items(cfg_id);
                    cur_map.clear();
                    1
                }
            }
        };

        let (pill_tid, req_cnt) = costs[(pos - 1) as usize];
        let mut delta = BagDelta::new();
        if !cur_map.contains_key(&pos.to_string()) {
            let avail = self.inventory.count_by_template(pill_tid);
            if avail < u64::from(req_cnt) {
                return Err(PlayerError::InsufficientItemCount {
                    template_id: pill_tid,
                    available: avail,
                    required: u64::from(req_cnt),
                });
            }
            delta.merge(
                self.remove_item_by_template_with_delta(pill_tid, req_cnt)?
                    .1,
            );
        }
        cur_map.insert(pos.to_string(), JsonValue::from(pill_tid));
        if let Some(h) = self.heroes.get_mut(&hid) {
            h.hero_pill_rank = rank;
            h.hero_pill_level = level;
            h.va_inlay = cur_map;
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((cfg_id, pos, delta))
    }

    /// One-key inlays all remaining slots `1..=#cost_item` of the hero's current `pill_config` (`1..=35`).
    pub fn hero_pill_inlay_onekey(
        &mut self,
        hid: u64,
        _now_ts: u64,
    ) -> Result<(u32, Vec<u32>, BagDelta)> {
        let (rank, level, cfg_id, _, mut cur_map) = {
            let h = self
                .heroes
                .get(&hid)
                .ok_or(PlayerError::HeroNotFound(hid))?;
            h.normalized_pill_view()
        };
        if rank >= 7 {
            return Ok((35, Vec::new(), BagDelta::new()));
        }
        let costs = pill_config_cost_items(cfg_id);
        let mut inlaid_now = Vec::new();
        let mut delta = BagDelta::new();
        for (idx, &(pill_tid, req_cnt)) in costs.iter().enumerate() {
            let pos = (idx + 1) as u32;
            let k = pos.to_string();
            if cur_map.contains_key(&k) {
                continue;
            }
            if self.inventory.count_by_template(pill_tid) < u64::from(req_cnt) {
                continue;
            }
            delta.merge(
                self.remove_item_by_template_with_delta(pill_tid, req_cnt)?
                    .1,
            );
            cur_map.insert(k, JsonValue::from(pill_tid));
            inlaid_now.push(pos);
        }
        if inlaid_now.is_empty() {
            let (first_tid, first_req) = costs.first().copied().unwrap_or((1_200_101, 1));
            return Err(PlayerError::InsufficientItemCount {
                template_id: first_tid,
                available: self.inventory.count_by_template(first_tid),
                required: u64::from(first_req),
            });
        }
        if let Some(h) = self.heroes.get_mut(&hid) {
            h.hero_pill_rank = rank;
            h.hero_pill_level = level;
            h.va_inlay = cur_map;
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((cfg_id, inlaid_now, delta))
    }

    /// Promotes hero pill level (`pill_number = [7, 5]`: 5 levels `0..=4` per rank `0..=6`, max `(7, 0)` -> `pill_config` 35),
    /// requiring all inlay slots filled and deducting `level_cost` (`10029`).
    pub fn hero_pill_promote(
        &mut self,
        hid: u64,
        _now_ts: u64,
    ) -> Result<(u32, u32, u32, BagDelta)> {
        let (rank, level, cfg_id, _, cur_map) = {
            let h = self
                .heroes
                .get(&hid)
                .ok_or(PlayerError::HeroNotFound(hid))?;
            h.normalized_pill_view()
        };
        if rank >= 7 {
            return Ok((7, 0, 35, BagDelta::new()));
        }
        let required_slots = pill_config_cost_items(cfg_id).len();
        if cur_map.len() < required_slots {
            return Err(PlayerError::InvalidParameter("pill_slots_not_full".into()));
        }
        let mut delta = BagDelta::new();
        let stone_cost = pill_config_level_stone_cost(cfg_id);
        if stone_cost > 0 {
            let avail = self.inventory.count_by_template(10_029);
            if avail < u64::from(stone_cost) {
                return Err(PlayerError::InsufficientItemCount {
                    template_id: 10_029,
                    available: avail,
                    required: u64::from(stone_cost),
                });
            }
            delta.merge(
                self.remove_item_by_template_with_delta(10_029, stone_cost)?
                    .1,
            );
        }
        let (next_rank, next_level) = normalize_pill_rank_and_level(rank, level + 1);
        let next_cfg_id = pill_config_id_for_rank_level(next_rank, next_level);
        if let Some(h) = self.heroes.get_mut(&hid) {
            h.hero_pill_rank = next_rank;
            h.hero_pill_level = next_level;
            h.va_inlay.clear();
        }
        self.recalculate_fight_force();
        self.bump_revision();
        Ok((next_rank, next_level, next_cfg_id, delta))
    }

    /// Composes `item_pill` (`1200101..=1200405`) using `compose_count = 2` (`before_id -> target_id`).
    pub fn hero_pill_compose(
        &mut self,
        pill_tid: u32,
        one_key: bool,
        now_ts: u64,
    ) -> Result<BagDelta> {
        if !is_authentic_item_pill_tid(pill_tid) {
            return Ok(BagDelta::new());
        }
        let grade = pill_tid % 100;
        let (src_tid, dst_tid) = if grade >= 2 {
            (pill_tid - 1, pill_tid)
        } else {
            (pill_tid, pill_tid + 1)
        };
        let avail = self.inventory.count_by_template(src_tid);
        if avail < 2 {
            return Ok(BagDelta::new());
        }
        let crafts = if one_key {
            u32::try_from(avail / 2).unwrap_or(1).max(1)
        } else {
            1
        };
        let mut delta = self
            .remove_item_by_template_with_delta(src_tid, crafts * 2)?
            .1;
        delta.merge(self.add_item_with_delta(dst_tid, crafts, now_ts)?.1);
        self.bump_revision();
        Ok(delta)
    }
}
