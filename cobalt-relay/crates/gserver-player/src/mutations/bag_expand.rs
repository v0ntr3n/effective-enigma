use crate::bag::{BagDelta, BagType};
use crate::error::{PlayerError, Result};
use crate::models::{CurrencyType, PlayerProfile};

use super::inventory_use::BagExpandOutcome;
use super::parse_db_u64;

pub(super) fn parse_db_require_ids(val: &gserver_data::JsonValue) -> Vec<(u32, u32)> {
    let mut parsed_reqs = Vec::new();
    match val {
        gserver_data::JsonValue::Array(req_arr) => {
            let is_1d_pair = req_arr.len() == 2
                && !matches!(req_arr[0], gserver_data::JsonValue::Array(_))
                && !matches!(req_arr[1], gserver_data::JsonValue::Array(_));
            if is_1d_pair {
                parsed_reqs.push((
                    parse_db_u64(req_arr.first()).unwrap_or(0) as u32,
                    parse_db_u64(req_arr.get(1)).unwrap_or(0) as u32,
                ));
            } else {
                for pair in req_arr {
                    if let gserver_data::JsonValue::Array(p) = pair {
                        parsed_reqs.push((
                            parse_db_u64(p.first()).unwrap_or(0) as u32,
                            parse_db_u64(p.get(1)).unwrap_or(0) as u32,
                        ));
                    }
                }
            }
        }
        gserver_data::JsonValue::Str(s) => {
            for part in s.split("\\~").flat_map(|c| c.split(',')) {
                let segs: Vec<&str> = part.trim().split('|').collect();
                if segs.len() >= 2 {
                    if let (Ok(t), Ok(q)) =
                        (segs[0].trim().parse::<u32>(), segs[1].trim().parse::<u32>())
                    {
                        parsed_reqs.push((t, q));
                    }
                }
            }
        }
        _ => {}
    }
    parsed_reqs
}

impl PlayerProfile {
    fn validate_bag_expand(
        &self,
        bag_type: BagType,
        steps: u32,
        fn_name: &str,
    ) -> Result<(u32, u32)> {
        if steps == 0 {
            return Err(PlayerError::InvalidParameter(format!(
                "{fn_name} steps must be > 0"
            )));
        }
        let step_size = bag_type.buy_storage_step().ok_or_else(|| {
            PlayerError::InvalidParameter(format!(
                "sub-bag '{}' is an uncapped stack bag and cannot be expanded",
                bag_type.vnsg2_key()
            ))
        })?;
        let limit = bag_type.buy_storage_limit().unwrap_or(40);
        let cur_times = self
            .inventory
            .grid_open_times
            .get(&bag_type)
            .copied()
            .unwrap_or(0);
        if cur_times.saturating_add(steps) > limit {
            return Err(PlayerError::BagExpandLimitReached {
                bag_type: bag_type.vnsg2_key(),
                max_open_times: limit,
            });
        }
        Ok((step_size, cur_times))
    }

    fn finish_bag_expand(
        &mut self,
        bag_type: BagType,
        step_size: u32,
        steps: u32,
        gold_spent: u64,
        bag_deltas: BagDelta,
    ) -> BagExpandOutcome {
        let added_grids = step_size.saturating_mul(steps);
        self.inventory
            .expand_bag_grids(bag_type, added_grids, steps);
        self.bump_revision();
        BagExpandOutcome {
            bag_type,
            added_grids,
            new_max_grids: self.inventory.grid_max_num[&bag_type],
            new_open_times: self.inventory.grid_open_times[&bag_type],
            gold_spent,
            bag_deltas,
        }
    }

    pub fn open_bag_grid_by_gold(
        &mut self,
        bag_type: BagType,
        steps: u32,
        now_ts: u64,
    ) -> Result<BagExpandOutcome> {
        let (step_size, cur_times) =
            self.validate_bag_expand(bag_type, steps, "open_bag_grid_by_gold")?;
        let gold_cost: u64 = (1..=steps)
            .map(|i| BagType::buy_storage_gold_cost(cur_times + i))
            .sum();
        self.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
        Ok(self.finish_bag_expand(bag_type, step_size, steps, gold_cost, BagDelta::new()))
    }

    pub fn open_bag_grid_by_item(
        &mut self,
        bag_type: BagType,
        expand_item_tid: Option<u32>,
        steps: u32,
        _now_ts: u64,
    ) -> Result<BagExpandOutcome> {
        let (step_size, _) = self.validate_bag_expand(bag_type, steps, "open_bag_grid_by_item")?;
        let token_tid = expand_item_tid.unwrap_or_else(|| {
            if self.inventory.count_by_template(10_028) < u64::from(steps)
                && self.inventory.count_by_template(10_029) >= u64::from(steps)
            {
                10_029
            } else {
                10_028
            }
        });
        let (_, bag_deltas) = self.remove_item_by_template_with_delta(token_tid, steps)?;
        Ok(self.finish_bag_expand(bag_type, step_size, steps, 0, bag_deltas))
    }

    pub fn open_hero_bag_by_gold(&mut self, steps: u32, now_ts: u64) -> Result<(u32, u64)> {
        if steps == 0 {
            return Err(PlayerError::InvalidParameter(
                "open_hero_bag_by_gold steps must be > 0".into(),
            ));
        }
        if self.hero_bag_buy_times.saturating_add(steps) > 40 {
            return Err(PlayerError::BagExpandLimitReached {
                bag_type: "hero",
                max_open_times: 40,
            });
        }
        let gold_cost: u64 = (1..=steps)
            .map(|i| BagType::buy_storage_gold_cost(self.hero_bag_buy_times + i))
            .sum();
        self.consume_currency(CurrencyType::Gold, gold_cost, now_ts)?;
        self.hero_bag_buy_times += steps;
        self.bump_revision();
        Ok((self.max_hero_capacity(), gold_cost))
    }
}
