use std::collections::{BTreeMap, BTreeSet};

use crate::bag::{classify_template_id, BagDelta, BagItem, BagType, ItemClass};
use crate::error::{PlayerError, Result};
use crate::json::{jobj, JsonValue};
use crate::models::{CurrencyType, HeroInstance, PlayerProfile, StarterItemSeed};

use super::{
    build_refinery_reward_views, default_sell_copper_per_unit, json_u64_flexible,
    lookup_item_db_row, parse_db_reward_triplets, parse_db_u64, va_u64,
};

#[derive(Clone, Debug, PartialEq)]
pub enum UseItemEffect {
    NoOp,
    GrantCurrency {
        currency: CurrencyType,
        amount_per_item: u64,
    },
    AddPlayerExp {
        exp_per_item: u64,
    },
    SummonHero {
        htid: u32,
    },
    GrantItems {
        items_per_use: Vec<StarterItemSeed>,
    },
}

#[derive(Clone, Debug, PartialEq)]
pub struct UseItemOutcome {
    pub consumed_template_id: u32,
    pub consumed_count: u32,
    pub remaining_in_grid: u32,
    pub daily_used_total: u32,
    pub summoned_hids: Vec<u64>,
    pub granted_items: Vec<BagItem>,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct SellBagEntry {
    pub gid: u32,
    pub item_id: Option<u64>,
    pub num: Option<u32>,
}

impl SellBagEntry {
    pub const fn gid_only(gid: u32) -> Self {
        Self {
            gid,
            item_id: None,
            num: None,
        }
    }
    pub const fn full(gid: u32, item_id: u64, num: u32) -> Self {
        Self {
            gid,
            item_id: Some(item_id),
            num: Some(num),
        }
    }

    pub fn from_json(val: &JsonValue) -> Result<Self> {
        if let Some(gid_u64) = val.as_u64() {
            let gid = u32::try_from(gid_u64)
                .map_err(|_| PlayerError::InvalidParameter("sell gid overflow".into()))?;
            return Ok(Self::gid_only(gid));
        }
        if let Some(arr) = val.as_array() {
            if arr.is_empty() {
                return Err(PlayerError::InvalidParameter(
                    "empty sell entry array".into(),
                ));
            }
            let gid_u64 = json_u64_flexible(&arr[0])
                .ok_or_else(|| PlayerError::InvalidParameter("invalid sell gid".into()))?;
            let gid = u32::try_from(gid_u64)
                .map_err(|_| PlayerError::InvalidParameter("sell gid overflow".into()))?;
            let item_id = arr.get(1).and_then(json_u64_flexible).filter(|&id| id > 0);
            let num = match arr.get(2) {
                None | Some(JsonValue::Null) => None,
                Some(v) => Some(
                    json_u64_flexible(v)
                        .and_then(|n| u32::try_from(n).ok())
                        .filter(|&n| n > 0)
                        .ok_or_else(|| {
                            PlayerError::InvalidParameter("invalid sell quantity".into())
                        })?,
                ),
            };
            return Ok(Self { gid, item_id, num });
        }
        Err(PlayerError::InvalidParameter(
            "sell entry must be [gid, item_id, num], [gid], or gid".into(),
        ))
    }
}

#[derive(Clone, Debug, PartialEq)]
pub struct SellBagOutcome {
    pub copper_added: u64,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum RefinerySellKind {
    Fragment,
    Soul,
    HeroLegend,
}

#[derive(Clone, Debug, PartialEq)]
pub struct RefinerySellOutcome {
    pub ret: &'static str,
    pub rewards: BTreeMap<CurrencyType, u64>,
    pub reward_json: JsonValue,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct UseBagItemOutcome {
    pub consumed_template_id: u32,
    pub consumed_count: u32,
    pub drop: JsonValue,
    pub granted_items: Vec<BagItem>,
    pub summoned_hids: Vec<u64>,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct OpenBoxOutcome {
    pub chest_tid: u32,
    pub open_count: u32,
    pub drops: Vec<JsonValue>,
    pub gold_spent: u64,
    pub bag_deltas: BagDelta,
    pub open_box_info: JsonValue,
}

#[derive(Clone, Debug, PartialEq)]
pub struct BagExpandOutcome {
    pub bag_type: BagType,
    pub added_grids: u32,
    pub new_max_grids: u32,
    pub new_open_times: u32,
    pub gold_spent: u64,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct ComposeHeroOutcome {
    pub frag_tid: u32,
    pub consumed_frags: u32,
    pub heroes: Vec<HeroInstance>,
    pub summoned_hids: Vec<u64>,
    pub bag_deltas: BagDelta,
}

#[derive(Clone, Debug, PartialEq)]
pub struct ComposeItemOutcome {
    pub created_items: Vec<BagItem>,
    pub consumed_fragments: BTreeMap<u32, u32>,
    pub bag_deltas: BagDelta,
}

impl PlayerProfile {
    pub fn add_item(&mut self, template_id: u32, count: u32, now_ts: u64) -> Result<Vec<BagItem>> {
        Ok(self.add_item_with_delta(template_id, count, now_ts)?.0)
    }

    pub fn add_item_with_delta(
        &mut self,
        template_id: u32,
        count: u32,
        now_ts: u64,
    ) -> Result<(Vec<BagItem>, BagDelta)> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter(
                "item count to add must be > 0".into(),
            ));
        }
        let (_, bag_type) = classify_template_id(template_id)?;
        let mut delta = BagDelta::new();

        if bag_type.is_template_stackable(template_id) {
            if let Some(existing) = self.inventory.bags.get_mut(&bag_type).and_then(|sub| {
                sub.values_mut()
                    .find(|it| it.item_template_id == template_id)
            }) {
                existing.item_num = existing.item_num.saturating_add(count);
                if now_ts > 0 {
                    existing.item_time = now_ts;
                }
                let updated = existing.clone();
                delta.record_item(updated.clone());
                self.bump_revision();
                return Ok((vec![updated], delta));
            }
            let gid = self.inventory.next_free_gid(bag_type)?;
            let item = BagItem::new(gid, self.next_item_id, template_id, count, now_ts)?;
            self.next_item_id += 1;
            self.inventory.insert_at_gid(bag_type, gid, item.clone());
            delta.record_item(item.clone());
            self.bump_revision();
            Ok((vec![item], delta))
        } else {
            self.ensure_bag_grid_capacity(bag_type, count)?;
            let mut created = Vec::with_capacity(count as usize);
            for _ in 0..count {
                let gid = self.inventory.next_free_gid(bag_type)?;
                let item = BagItem::new(gid, self.next_item_id, template_id, 1, now_ts)?;
                self.next_item_id += 1;
                self.inventory.insert_at_gid(bag_type, gid, item.clone());
                delta.record_item(item.clone());
                created.push(item);
            }
            self.bump_revision();
            Ok((created, delta))
        }
    }

    pub fn remove_item_by_gid(&mut self, gid: u32, count: u32) -> Result<BagItem> {
        Ok(self.remove_item_by_gid_with_delta(gid, count)?.0)
    }

    pub fn remove_item_by_gid_with_delta(
        &mut self,
        gid: u32,
        count: u32,
    ) -> Result<(BagItem, BagDelta)> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter(
                "item count to remove must be > 0".into(),
            ));
        }
        let bag_type = BagType::from_gid(gid).ok_or_else(|| {
            PlayerError::ItemNotFound(format!("gid={gid} outside all bag ranges"))
        })?;
        let snapshot = {
            let sub = self.inventory.bags.get_mut(&bag_type).ok_or_else(|| {
                PlayerError::ItemNotFound(format!("missing sub-bag for gid={gid}"))
            })?;
            let item = sub
                .get_mut(&gid)
                .ok_or_else(|| PlayerError::ItemNotFound(format!("no item at gid={gid}")))?;
            if item.item_num < count {
                return Err(PlayerError::InsufficientItemCount {
                    template_id: item.item_template_id,
                    available: u64::from(item.item_num),
                    required: u64::from(count),
                });
            }
            item.item_num -= count;
            item.clone()
        };
        let mut delta = BagDelta::new();
        if snapshot.item_num == 0 {
            self.inventory.remove_at_gid(bag_type, gid);
            delta.record_remove(gid);
        } else {
            delta.record_item(snapshot.clone());
        }
        self.bump_revision();
        Ok((snapshot, delta))
    }

    pub fn remove_item_by_template(
        &mut self,
        template_id: u32,
        count: u32,
    ) -> Result<Vec<(u32, u32)>> {
        Ok(self
            .remove_item_by_template_with_delta(template_id, count)?
            .0)
    }

    pub fn remove_item_by_template_with_delta(
        &mut self,
        template_id: u32,
        count: u32,
    ) -> Result<(Vec<(u32, u32)>, BagDelta)> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter(
                "item count to remove must be > 0".into(),
            ));
        }
        let available = self.inventory.count_by_template(template_id);
        if available < u64::from(count) {
            return Err(PlayerError::InsufficientItemCount {
                template_id,
                available,
                required: u64::from(count),
            });
        }
        let (_, bag_type) = classify_template_id(template_id)?;
        let matching_gids: Vec<u32> = self
            .inventory
            .bags
            .get(&bag_type)
            .map(|sub| {
                sub.iter()
                    .filter(|(_, it)| it.item_template_id == template_id)
                    .map(|(&gid, _)| gid)
                    .collect()
            })
            .unwrap_or_default();

        let (mut rem, mut affected, mut delta) = (count, Vec::new(), BagDelta::new());
        for gid in matching_gids {
            if rem == 0 {
                break;
            }
            let step = self
                .inventory
                .bags
                .get_mut(&bag_type)
                .and_then(|sub| sub.get_mut(&gid))
                .map(|it| {
                    let take = it.item_num.min(rem);
                    it.item_num -= take;
                    rem -= take;
                    it.clone()
                });
            if let Some(snapshot) = step {
                let left = snapshot.item_num;
                if left == 0 {
                    self.inventory.remove_at_gid(bag_type, gid);
                    delta.record_remove(gid);
                } else {
                    delta.record_item(snapshot);
                }
                affected.push((gid, left));
            }
        }
        self.bump_revision();
        Ok((affected, delta))
    }

    pub fn sell_bag_items(
        &mut self,
        entries: &[SellBagEntry],
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<SellBagOutcome> {
        if entries.is_empty() {
            return Err(PlayerError::InvalidParameter(
                "sell_bag_items requires at least one entry".into(),
            ));
        }
        let mut requested_by_gid: BTreeMap<u32, (Option<u64>, u32)> = BTreeMap::new();
        for entry in entries {
            let item = self.inventory.get_by_gid(entry.gid).ok_or_else(|| {
                PlayerError::ItemNotFound(format!("no item at gid={}", entry.gid))
            })?;
            if item.is_locked() {
                return Err(PlayerError::ResourceLockedOrDeployed(format!(
                    "item gid={} (item_id={}) is locked",
                    entry.gid, item.item_id
                )));
            }
            if let Some(exp_id) = entry.item_id.filter(|&id| id != 0 && id != item.item_id) {
                return Err(PlayerError::InvalidParameter(format!(
                    "sell item_id mismatch at gid={}: expected {}, got {exp_id}",
                    entry.gid, item.item_id
                )));
            }
            if entry.num == Some(0) {
                return Err(PlayerError::InvalidParameter(
                    "sell quantity must be positive".into(),
                ));
            }
            let slot = requested_by_gid
                .entry(entry.gid)
                .or_insert((entry.item_id, 0));
            slot.1 = slot
                .1
                .saturating_add(entry.num.unwrap_or(item.item_num).max(1));
            if slot.1 > item.item_num {
                return Err(PlayerError::InsufficientItemCount {
                    template_id: item.item_template_id,
                    available: u64::from(item.item_num),
                    required: u64::from(slot.1),
                });
            }
        }

        let (mut total_copper, mut bag_deltas) = (0u64, BagDelta::new());
        for (gid, (_, sell_num)) in requested_by_gid {
            let item = self
                .inventory
                .get_by_gid(gid)
                .cloned()
                .expect("pre-validated");
            let (class, _) = classify_template_id(item.item_template_id)?;
            let unit_price = data_store
                .and_then(|ds| lookup_item_db_row(ds, item.item_template_id, self.is_tm_profile()))
                .and_then(|row| {
                    parse_db_u64(row.get("sell_num"))
                        .or_else(|| parse_db_u64(row.get("sell_price")))
                        .or_else(|| parse_db_u64(row.get("count")))
                        .filter(|&v| v > 0)
                })
                .or_else(|| {
                    gserver_data::authentic_item(item.item_template_id)
                        .map(|r| u64::from(r.sell_price))
                        .filter(|&v| v > 0)
                })
                .unwrap_or_else(|| default_sell_copper_per_unit(item.item_template_id, class));
            let invested = va_u64(&item, "reinforce_cost", 0);
            let (_, delta) = self.remove_item_by_gid_with_delta(gid, sell_num)?;
            bag_deltas.merge(delta);
            total_copper = total_copper
                .saturating_add(unit_price.saturating_mul(u64::from(sell_num)))
                .saturating_add(invested);
        }
        if total_copper > 0 {
            self.grant_currency(CurrencyType::Copper, total_copper, now_ts);
        }
        Ok(SellBagOutcome {
            copper_added: total_copper,
            bag_deltas,
        })
    }

    pub fn sell_bag_items_json(
        &mut self,
        raw_entries: &JsonValue,
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<SellBagOutcome> {
        let arr = raw_entries.as_array().ok_or_else(|| {
            PlayerError::InvalidParameter("sellItems arg must be an array".into())
        })?;
        let parsed: Vec<SellBagEntry> = arr
            .iter()
            .map(SellBagEntry::from_json)
            .collect::<Result<_>>()?;
        self.sell_bag_items(&parsed, data_store, now_ts)
    }

    pub fn refinery_sell_fragments_or_props(
        &mut self,
        kind: RefinerySellKind,
        item_ids_or_gids: &[u64],
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<RefinerySellOutcome> {
        if item_ids_or_gids.is_empty() {
            return Err(PlayerError::InvalidParameter(
                "refinery_sell requires at least one item".into(),
            ));
        }
        let (mut gids, mut seen) = (Vec::with_capacity(item_ids_or_gids.len()), BTreeSet::new());
        for &raw_id in item_ids_or_gids {
            let gid = self.resolve_bag_gid_by_id_or_gid(raw_id)?;
            if !seen.insert(gid) {
                return Err(PlayerError::InvalidParameter(format!(
                    "duplicate item gid={gid} in refinery sell"
                )));
            }
            let item = self.inventory.get_by_gid(gid).expect("resolved");
            if item.is_locked() {
                return Err(PlayerError::ResourceLockedOrDeployed(format!(
                    "item gid={gid} is locked"
                )));
            }
            let (class, _) = classify_template_id(item.item_template_id)?;
            if (kind == RefinerySellKind::Soul && class != ItemClass::HeroFragment)
                || (kind == RefinerySellKind::HeroLegend
                    && !matches!(class, ItemClass::HeroLegend | ItemClass::HeroLegendFragment))
            {
                return Err(PlayerError::InvalidParameter(format!(
                    "refinery sell {kind:?} incompatible with {class:?}"
                )));
            }
            gids.push(gid);
        }

        let (mut rewards, mut bag_deltas) = (BTreeMap::new(), BagDelta::new());
        for gid in gids {
            let item = self.inventory.get_by_gid(gid).cloned().expect("verified");
            let count = u64::from(item.item_num);
            let (class, _) = classify_template_id(item.item_template_id)?;
            let db_triplets = data_store
                .and_then(|ds| lookup_item_db_row(ds, item.item_template_id, self.is_tm_profile()))
                .map(|row| {
                    parse_db_reward_triplets(
                        row.get("refinery_reward")
                            .or_else(|| row.get("hero_refinery_reward")),
                    )
                })
                .unwrap_or_default();

            if !db_triplets.is_empty() {
                for (ptype, _, amt) in db_triplets {
                    if let Some(ct) = CurrencyType::from_price_type(ptype) {
                        *rewards.entry(ct).or_insert(0) += amt.saturating_mul(count);
                    }
                }
            } else {
                match class {
                    ItemClass::HeroFragment => {
                        let per = match gserver_data::hero_by_htid(
                            item.item_template_id.saturating_sub(50_000),
                        )
                        .map_or(3, |h| h.init_quality)
                        {
                            6..=u8::MAX => 50,
                            5 => 25,
                            4 => 20,
                            _ => 5,
                        };
                        *rewards.entry(CurrencyType::HeroSoul).or_insert(0) += per * count;
                    }
                    ItemClass::AwakeFragment => {
                        *rewards.entry(CurrencyType::AwakeArmCoin).or_insert(0) += 25 * count
                    }
                    ItemClass::GodArmFragment => {
                        *rewards.entry(CurrencyType::GodarmCoin).or_insert(0) += 25 * count
                    }
                    ItemClass::PetFragment => {
                        *rewards.entry(CurrencyType::PetCoin).or_insert(0) += 25 * count
                    }
                    ItemClass::GodAnimalFragment | ItemClass::TopAnimalFragment => {
                        *rewards.entry(CurrencyType::GodanimalCoin).or_insert(0) += 25 * count
                    }
                    ItemClass::BrochureFragment => {
                        *rewards.entry(CurrencyType::BrochureCoin).or_insert(0) += 20 * count
                    }
                    ItemClass::HeroLegend | ItemClass::HeroLegendFragment => {
                        *rewards.entry(CurrencyType::HeroLegendCoin).or_insert(0) += 50 * count;
                        *rewards.entry(CurrencyType::Copper).or_insert(0) += 2_000 * count;
                    }
                    ItemClass::ArmFragment | ItemClass::TreasureFragment => {
                        *rewards.entry(CurrencyType::Copper).or_insert(0) += 2_000 * count
                    }
                    _ => {
                        *rewards.entry(CurrencyType::Copper).or_insert(0) +=
                            default_sell_copper_per_unit(item.item_template_id, class) * count
                    }
                }
            }
            let (_, delta) = self.remove_item_by_gid_with_delta(gid, item.item_num)?;
            bag_deltas.merge(delta);
        }

        for (&ct, &amt) in &rewards {
            if amt > 0 {
                self.grant_currency(ct, amt, now_ts);
            }
        }
        let (mut reward_json, _) = build_refinery_reward_views(&rewards, &BTreeMap::new());
        if let JsonValue::Object(ref mut m) = reward_json {
            m.insert("ret".into(), JsonValue::from("ok"));
        }
        Ok(RefinerySellOutcome {
            ret: "ok",
            rewards,
            reward_json,
            bag_deltas,
        })
    }

    pub fn use_item(
        &mut self,
        gid: u32,
        count: u32,
        effect: UseItemEffect,
        now_ts: u64,
    ) -> Result<UseItemOutcome> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter(
                "use_item count must be > 0".into(),
            ));
        }
        let existing = self
            .inventory
            .get_by_gid(gid)
            .cloned()
            .ok_or_else(|| PlayerError::ItemNotFound(format!("no item at gid={gid}")))?;
        if existing.item_num < count {
            return Err(PlayerError::InsufficientItemCount {
                template_id: existing.item_template_id,
                available: u64::from(existing.item_num),
                required: u64::from(count),
            });
        }
        if let UseItemEffect::SummonHero { htid } = &effect {
            if gserver_data::is_protagonist_htid(*htid) {
                return Err(PlayerError::InvalidParameter(
                    "cannot summon additional protagonist template via item".into(),
                ));
            }
            if (self.heroes.len() as u32).saturating_add(count) > self.max_hero_capacity() {
                return Err(PlayerError::HeroBagFull {
                    max_heroes: self.max_hero_capacity(),
                });
            }
        }
        let after_remove = self.remove_item_by_gid(gid, count)?;
        let daily_entry = self
            .inventory
            .daily_use
            .entry(existing.item_template_id)
            .or_insert(0);
        *daily_entry = daily_entry.saturating_add(count);
        let daily_used_total = *daily_entry;

        let (mut summoned_hids, mut granted_items) = (Vec::new(), Vec::new());
        match effect {
            UseItemEffect::NoOp => {}
            UseItemEffect::GrantCurrency {
                currency,
                amount_per_item,
            } => {
                self.grant_currency(
                    currency,
                    amount_per_item.saturating_mul(u64::from(count)),
                    now_ts,
                );
            }
            UseItemEffect::AddPlayerExp { exp_per_item } => {
                self.add_player_exp(exp_per_item.saturating_mul(u64::from(count)));
            }
            UseItemEffect::SummonHero { htid } => {
                for _ in 0..count {
                    summoned_hids.push(self.summon_hero(htid, 1)?);
                }
            }
            UseItemEffect::GrantItems { items_per_use } => {
                for seed in items_per_use {
                    let total_cnt = seed.count.saturating_mul(count);
                    if total_cnt > 0 {
                        granted_items.extend(self.add_item(
                            seed.item_template_id,
                            total_cnt,
                            now_ts,
                        )?);
                    }
                }
            }
        }
        Ok(UseItemOutcome {
            consumed_template_id: existing.item_template_id,
            consumed_count: count,
            remaining_in_grid: after_remove.item_num,
            daily_used_total,
            summoned_hids,
            granted_items,
        })
    }

    pub fn use_item_in_bag(
        &mut self,
        item_id_or_gid: u64,
        count: u32,
        option_idx: Option<usize>,
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<UseBagItemOutcome> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter(
                "use_item_in_bag count must be > 0".into(),
            ));
        }
        let gid = self.resolve_bag_gid_by_id_or_gid(item_id_or_gid)?;
        let item = self.inventory.get_by_gid(gid).cloned().expect("resolved");
        if item.item_num < count {
            return Err(PlayerError::InsufficientItemCount {
                template_id: item.item_template_id,
                available: u64::from(item.item_num),
                required: u64::from(count),
            });
        }
        let plan =
            self.plan_bag_item_use(item.item_template_id, count, option_idx, data_store, now_ts)?;
        let (_, mut bag_deltas) = self.remove_item_by_gid_with_delta(gid, count)?;
        self.apply_bag_item_use_plan(item.item_template_id, count, plan, &mut bag_deltas, now_ts)
    }

    pub fn use_item_by_tpl(
        &mut self,
        template_id: u32,
        count: u32,
        option_idx: Option<usize>,
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<UseBagItemOutcome> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter(
                "use_item_by_tpl count must be > 0".into(),
            ));
        }
        let avail = self.inventory.count_by_template(template_id);
        if avail < u64::from(count) {
            return Err(PlayerError::InsufficientItemCount {
                template_id,
                available: avail,
                required: u64::from(count),
            });
        }
        let plan = self.plan_bag_item_use(template_id, count, option_idx, data_store, now_ts)?;
        let (_, mut bag_deltas) = self.remove_item_by_template_with_delta(template_id, count)?;
        self.apply_bag_item_use_plan(template_id, count, plan, &mut bag_deltas, now_ts)
    }

    #[allow(clippy::type_complexity)]
    fn plan_bag_item_use(
        &self,
        tid: u32,
        count: u32,
        option_idx: Option<usize>,
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<(Vec<(u32, u32, u64)>, Vec<(u32, u32)>)> {
        let (class, _) = classify_template_id(tid)?;
        let mut required_extra_items = Vec::new();
        let mut db_drop_id: Option<u32> = None;
        let count64 = u64::from(count);
        let pick_choice = |list: &[(u32, u32, u64)]| -> Result<Vec<(u32, u32, u64)>> {
            let idx = option_idx.ok_or_else(|| {
                PlayerError::InvalidParameter(format!("choose-box item {tid} requires option_idx"))
            })?;
            let &(pt, tpl, amt) = list.get(idx).ok_or_else(|| {
                PlayerError::InvalidParameter(format!(
                    "option_idx {idx} out of range (len={}) for item {tid}",
                    list.len()
                ))
            })?;
            Ok(vec![(pt, tpl, amt.saturating_mul(count64))])
        };

        let is_tm = self.is_tm_profile();
        if let Some(ds) = data_store {
            if let Some(row) = lookup_item_db_row(ds, tid, is_tm) {
                let min_lv = parse_db_u64(row.get("use_level_min").or_else(|| row.get("level")))
                    .unwrap_or(1) as u32;
                if self.level < min_lv {
                    return Err(PlayerError::InvalidParameter(format!(
                        "player level {} < required level {min_lv} for item {tid}",
                        self.level
                    )));
                }
                if let Some(gserver_data::JsonValue::Array(req_arr)) = row.get("require_ids") {
                    for pair in req_arr {
                        if let gserver_data::JsonValue::Array(p) = pair {
                            let (req_tid, req_cnt) = (
                                parse_db_u64(p.first()).unwrap_or(0) as u32,
                                parse_db_u64(p.get(1)).unwrap_or(0) as u32,
                            );
                            if req_tid > 0 && req_cnt > 0 {
                                let (need, have) = (
                                    req_cnt.saturating_mul(count),
                                    self.inventory.count_by_template(req_tid),
                                );
                                if have < u64::from(need) {
                                    return Err(PlayerError::InsufficientItemCount {
                                        template_id: req_tid,
                                        available: have,
                                        required: u64::from(need),
                                    });
                                }
                                required_extra_items.push((req_tid, need));
                            }
                        }
                    }
                }
                let choose_list = parse_db_reward_triplets(row.get("choose"));
                if !choose_list.is_empty() {
                    return Ok((pick_choice(&choose_list)?, required_extra_items));
                }
                let reward_list = parse_db_reward_triplets(row.get("reward"));
                if !reward_list.is_empty() {
                    return Ok((
                        reward_list
                            .into_iter()
                            .map(|(pt, tpl, amt)| (pt, tpl, amt.saturating_mul(count64)))
                            .collect(),
                        required_extra_items,
                    ));
                }
                if let Some(did) = parse_db_u64(row.get("drop_id")).filter(|&v| v > 0) {
                    db_drop_id = Some(did as u32);
                }
            }
            if class == ItemClass::Direct {
                if let Some(entry) = ds.lookup_direct_item_reward_for_realm(tid, is_tm) {
                    let trips = if entry.is_choose {
                        pick_choice(&entry.triplets)?
                    } else {
                        entry
                            .triplets
                            .iter()
                            .map(|&(pt, tpl, amt)| (pt, tpl, amt.saturating_mul(count64)))
                            .collect()
                    };
                    return Ok((trips, required_extra_items));
                }
            }
        }

        let built_in = match tid {
            22_101 => Some((14, 10)),
            22_102 => Some((14, 25)),
            22_103 => Some((14, 50)),
            22_201 => Some((18, 5)),
            22_202 => Some((18, 10)),
            22_203 => Some((18, 20)),
            22_301 => Some((1, 100_000)),
            22_401 => Some((2, 100)),
            22_501 => Some((15, 200)),
            _ => None,
        };
        if let Some((pt, amt)) = built_in {
            return Ok((vec![(pt, 0, amt * count64)], required_extra_items));
        }

        if option_idx.is_some() {
            return Ok((
                pick_choice(&[
                    (4, 50_101, 10),
                    (4, 50_204, 10),
                    (4, 50_301, 10),
                    (4, 50_401, 10),
                ])?,
                required_extra_items,
            ));
        }

        let triplets = match class {
            ItemClass::Direct => match tid {
                20_001 => vec![(1, 0, 10_000 * count64)],
                20_002 | 20_101 => vec![(2, 0, 100 * count64)],
                20_003 => vec![(15, 0, 200 * count64)],
                _ => vec![(1, 0, 25_000 * count64)],
            },
            ItemClass::RandGift => {
                let spec = db_drop_id
                    .and_then(gserver_data::drop_tables::lookup_drop_table)
                    .or_else(|| gserver_data::drop_tables::lookup_randgift_drop_table(tid))
                    .or_else(|| gserver_data::drop_tables::lookup_drop_table(46_002))
                    .expect("fallback weighted randgift table");
                let prev_opens = self.inventory.daily_use.get(&tid).copied().unwrap_or(0);
                let seed = self
                    .uid
                    .wrapping_mul(0x9E37_79B9_7F4A_7C15)
                    .wrapping_add(self.revision.wrapping_mul(0xBF58_476D_1CE4_E5B9))
                    ^ now_ts.wrapping_mul(0x94D0_49BB_1331_11EB)
                    ^ u64::from(tid).wrapping_shl(17)
                    ^ u64::from(prev_opens);
                let mut rng = gserver_data::drop_tables::DropRng::from_seed(seed);
                gserver_data::drop_tables::roll_drop_table(&spec, count, prev_opens, &mut rng)
            }
            ItemClass::Dress => vec![(1, 0, 0)],
            _ => {
                return Err(PlayerError::InvalidParameter(format!(
                    "item tid={tid} ({class:?}) cannot be directly used via useItemInBag"
                )))
            }
        };
        Ok((triplets, required_extra_items))
    }

    #[allow(clippy::type_complexity)]
    pub(super) fn apply_bag_item_use_plan(
        &mut self,
        tid: u32,
        count: u32,
        plan: (Vec<(u32, u32, u64)>, Vec<(u32, u32)>),
        bag_deltas: &mut BagDelta,
        now_ts: u64,
    ) -> Result<UseBagItemOutcome> {
        let (triplets, extra_reqs) = plan;
        for (req_tid, req_cnt) in extra_reqs {
            let (_, d) = self.remove_item_by_template_with_delta(req_tid, req_cnt)?;
            bag_deltas.merge(d);
        }
        let daily = self.inventory.daily_use.entry(tid).or_insert(0);
        *daily = daily.saturating_add(count);
        let mut drop_map: BTreeMap<String, JsonValue> = BTreeMap::new();
        let mut sub_drops: BTreeMap<&'static str, BTreeMap<String, u64>> = BTreeMap::new();
        let mut needs_fc_recalc = false;
        if matches!(classify_template_id(tid), Ok((ItemClass::Dress, _))) {
            self.dress_info.entry(tid).or_insert(1);
            needs_fc_recalc = true;
            *sub_drops
                .entry("dress")
                .or_default()
                .entry(tid.to_string())
                .or_insert(0) += u64::from(count);
        }
        let (mut granted_items, mut summoned_hids) = (Vec::new(), Vec::new());
        let add_scalar = |m: &mut BTreeMap<String, JsonValue>, key: &str, amt: u64| -> u64 {
            let next = m.get(key).and_then(JsonValue::as_u64).unwrap_or(0) + amt;
            m.insert(key.into(), JsonValue::from(next));
            next
        };

        for (ptype, tpl_id, amount) in triplets {
            if amount == 0 {
                continue;
            }
            match ptype {
                4 if tpl_id > 0 => {
                    let (added, d) = self.add_item_with_delta(
                        tpl_id,
                        u32::try_from(amount).unwrap_or(u32::MAX),
                        now_ts,
                    )?;
                    bag_deltas.merge(d);
                    if matches!(
                        classify_template_id(tpl_id),
                        Ok((ItemClass::TreasureFragment, _))
                    ) {
                        *sub_drops
                            .entry("treasure_fragment")
                            .or_default()
                            .entry(tpl_id.to_string())
                            .or_insert(0) += amount;
                    }
                    *sub_drops
                        .entry("item")
                        .or_default()
                        .entry(tpl_id.to_string())
                        .or_insert(0) += amount;
                    granted_items.extend(added);
                }
                5 | 6 if tpl_id > 0 => {
                    for _ in 0..amount {
                        summoned_hids.push(self.summon_hero(tpl_id, 1)?);
                    }
                    *sub_drops
                        .entry("hero")
                        .or_default()
                        .entry(tpl_id.to_string())
                        .or_insert(0) += amount;
                }
                11 | 999 => {
                    self.grant_authentic_exp_no_recalc(amount);
                    needs_fc_recalc = true;
                    add_scalar(&mut drop_map, "master_exp", amount);
                }
                12 => {
                    self.destiny_star = self
                        .destiny_star
                        .saturating_add(u32::try_from(amount).unwrap_or(u32::MAX));
                    add_scalar(&mut drop_map, "destiny_star", amount);
                }
                22 => {
                    self.vip_exp = self.vip_exp.saturating_add(amount);
                    add_scalar(&mut drop_map, "recharge_count", amount);
                }
                26 if tpl_id > 0 => {
                    self.dress_info.entry(tpl_id).or_insert(1);
                    needs_fc_recalc = true;
                    *sub_drops
                        .entry("dress")
                        .or_default()
                        .entry(tpl_id.to_string())
                        .or_insert(0) += amount;
                }
                35 if tpl_id > 0 => {
                    if !self.va_avatar.contains(&tpl_id) {
                        self.va_avatar.push(tpl_id);
                    }
                    *sub_drops
                        .entry("avatar")
                        .or_default()
                        .entry(tpl_id.to_string())
                        .or_insert(0) += amount;
                }
                36 if tpl_id > 0 => {
                    if !self.dress_hero_info.contains(&tpl_id) {
                        self.dress_hero_info.push(tpl_id);
                    }
                    *sub_drops
                        .entry("dress_hero")
                        .or_default()
                        .entry(tpl_id.to_string())
                        .or_insert(0) += amount;
                }
                37 => {
                    add_scalar(&mut drop_map, "star_soul", amount);
                }
                52 if tpl_id > 0 => {
                    let mut titles = self
                        .va_config
                        .get("hero_titles")
                        .and_then(JsonValue::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let key = tpl_id.to_string();
                    let prev = titles.get(&key).and_then(JsonValue::as_object);
                    let already_had = prev
                        .and_then(|o| o.get("data"))
                        .and_then(JsonValue::as_u64)
                        .unwrap_or(0)
                        >= 1;
                    let dup_add = if already_had {
                        amount
                    } else {
                        amount.saturating_sub(1)
                    };
                    let prev_time = prev
                        .and_then(|o| o.get("time"))
                        .and_then(JsonValue::as_i64)
                        .unwrap_or(0);
                    let prev_dup = prev
                        .and_then(|o| o.get("num"))
                        .and_then(JsonValue::as_u64)
                        .unwrap_or(0);
                    let prev_last = prev
                        .and_then(|o| o.get("last_dup"))
                        .and_then(JsonValue::as_u64)
                        .unwrap_or(0);
                    let accum_last = if sub_drops
                        .get("hero_title")
                        .and_then(|m| m.get(&key))
                        .is_some()
                    {
                        prev_last.saturating_add(dup_add)
                    } else {
                        dup_add
                    };
                    titles.insert(
                        key.clone(),
                        jobj! {
                            "data" => 1u32,
                            "time" => prev_time,
                            "num" => prev_dup.saturating_add(dup_add),
                            "last_dup" => accum_last,
                        },
                    );
                    self.va_config
                        .insert("hero_titles".into(), JsonValue::Object(titles));
                    *sub_drops
                        .entry("hero_title")
                        .or_default()
                        .entry(key)
                        .or_insert(0) += amount;
                }
                98 if tpl_id > 0 => {
                    let mut skins = self
                        .va_config
                        .get("hero_skins")
                        .and_then(JsonValue::as_object)
                        .cloned()
                        .unwrap_or_default();
                    let key = tpl_id.to_string();
                    let prev = skins.get(&key).and_then(JsonValue::as_object);
                    let already_had = prev.is_some();
                    let prev_lv = prev
                        .and_then(|o| o.get("lv"))
                        .and_then(JsonValue::as_u64)
                        .unwrap_or(0);
                    let prev_exp = prev
                        .and_then(|o| o.get("cur_exp"))
                        .and_then(JsonValue::as_u64)
                        .unwrap_or(0);
                    let prev_star = prev
                        .and_then(|o| o.get("start_lv"))
                        .and_then(JsonValue::as_u64)
                        .unwrap_or(0);
                    let prev_num = prev
                        .and_then(|o| o.get("num"))
                        .and_then(JsonValue::as_u64)
                        .unwrap_or(0);
                    let prev_pos = prev
                        .and_then(|o| o.get("pos"))
                        .and_then(JsonValue::as_u64)
                        .unwrap_or(0);
                    let next_num = if already_had {
                        prev_num.saturating_add(amount)
                    } else {
                        amount.saturating_sub(1)
                    };
                    skins.insert(
                        key.clone(),
                        jobj! {
                            "skin_id" => tpl_id,
                            "lv" => prev_lv,
                            "cur_exp" => prev_exp,
                            "start_lv" => prev_star,
                            "star_lv" => prev_star,
                            "num" => next_num,
                            "pos" => prev_pos,
                        },
                    );
                    self.va_config
                        .insert("hero_skins".into(), JsonValue::Object(skins));
                    needs_fc_recalc = true;
                    *sub_drops
                        .entry("hero_skin")
                        .or_default()
                        .entry(key)
                        .or_insert(0) += amount;
                }
                99 => {
                    drop_map.insert("time_machine_voucher_coin".into(), jobj! { "0" => amount });
                }
                _ => {
                    if let Some(ct) = CurrencyType::from_price_type(ptype) {
                        self.grant_currency(ct, amount, now_ts);
                        let next = add_scalar(&mut drop_map, ct.vnsg2_key(), amount);
                        if ct == CurrencyType::Copper {
                            drop_map.insert("silver".into(), JsonValue::from(next));
                        }
                    }
                }
            }
        }

        if needs_fc_recalc {
            self.recalculate_fight_force();
        }
        for (key, map_vals) in sub_drops {
            if !map_vals.is_empty() {
                drop_map.insert(
                    key.into(),
                    JsonValue::Object(
                        map_vals
                            .into_iter()
                            .map(|(k, v)| (k, JsonValue::from(v)))
                            .collect(),
                    ),
                );
            }
        }
        self.bump_revision();
        Ok(UseBagItemOutcome {
            consumed_template_id: tid,
            consumed_count: count,
            drop: JsonValue::Object(drop_map),
            granted_items,
            summoned_hids,
            bag_deltas: bag_deltas.clone(),
        })
    }

    pub fn get_open_box_info(&self) -> JsonValue {
        let mut out: BTreeMap<String, JsonValue> = [33_001u32, 33_002, 33_003]
            .into_iter()
            .map(|tid| (tid.to_string(), jobj! { "open_times" => 0u32, "gold_open_times" => 0u32, "last_gold_open_time" => 0u64 }))
            .collect();
        if let Some(JsonValue::Object(saved)) = self.raffle_state.get("open_box") {
            for (k, v) in saved {
                out.insert(k.clone(), v.clone());
            }
        }
        JsonValue::Object(out)
    }

    pub fn open_randgift_box_by_key(
        &mut self,
        chest_tid: u32,
        num: u32,
        now_ts: u64,
    ) -> Result<OpenBoxOutcome> {
        self.open_randgift_box(chest_tid, num, false, now_ts)
    }

    pub fn open_randgift_box_by_gold(
        &mut self,
        chest_tid: u32,
        num: u32,
        now_ts: u64,
    ) -> Result<OpenBoxOutcome> {
        self.open_randgift_box(chest_tid, num, true, now_ts)
    }

    pub fn open_randgift_box(
        &mut self,
        chest_tid: u32,
        num: u32,
        by_gold: bool,
        now_ts: u64,
    ) -> Result<OpenBoxOutcome> {
        if num == 0 || num > 50 {
            return Err(PlayerError::InvalidParameter(
                "open_randgift_box num must be in 1..=50".into(),
            ));
        }
        let cur_info = self.get_open_box_info();
        let chest_key = chest_tid.to_string();
        let (mut open_times, mut gold_open_times) = cur_info
            .get(&chest_key)
            .and_then(JsonValue::as_object)
            .map_or((0, 0), |m| {
                (
                    m.get("open_times").and_then(JsonValue::as_u64).unwrap_or(0) as u32,
                    m.get("gold_open_times")
                        .and_then(JsonValue::as_u64)
                        .unwrap_or(0) as u32,
                )
            });

        let (mut bag_deltas, mut gold_spent) = (BagDelta::new(), 0u64);
        if by_gold {
            let (base, step, cap) = if chest_tid >= 33_003 {
                (40u64, 20u64, 200u64)
            } else {
                (20, 10, 100)
            };
            gold_spent = (0..num)
                .map(|i| (base + u64::from(gold_open_times + i) * step).min(cap))
                .sum();
            self.consume_currency(CurrencyType::Gold, gold_spent, now_ts)?;
            gold_open_times = gold_open_times.saturating_add(num);
        } else {
            let paired_key = match chest_tid {
                33_001..=33_003 => chest_tid - 2_990,
                30_001..=30_003 => chest_tid + 3,
                _ => chest_tid,
            };
            let (have_chest, have_key) = (
                self.inventory.count_by_template(chest_tid) >= u64::from(num),
                self.inventory.count_by_template(paired_key) >= u64::from(num),
            );
            if have_chest && have_key && paired_key != chest_tid {
                bag_deltas.merge(self.remove_item_by_template_with_delta(chest_tid, num)?.1);
                bag_deltas.merge(self.remove_item_by_template_with_delta(paired_key, num)?.1);
            } else if have_key {
                bag_deltas.merge(self.remove_item_by_template_with_delta(paired_key, num)?.1);
            } else {
                bag_deltas.merge(self.remove_item_by_template_with_delta(chest_tid, num)?.1);
            }
        }

        let spec = gserver_data::drop_tables::lookup_randgift_drop_table(chest_tid)
            .or_else(|| gserver_data::drop_tables::lookup_drop_table(42_302))
            .expect("default box drop table");
        let seed = self
            .uid
            .wrapping_mul(0x9E37_79B9_7F4A_7C15)
            .wrapping_add(self.revision.wrapping_mul(0xBF58_476D_1CE4_E5B9))
            ^ now_ts.wrapping_mul(0x94D0_49BB_1331_11EB)
            ^ u64::from(chest_tid).wrapping_shl(16)
            ^ u64::from(open_times);
        let mut rng = gserver_data::drop_tables::DropRng::from_seed(seed);
        let rolled =
            gserver_data::drop_tables::roll_drop_table_per_open(&spec, num, open_times, &mut rng);
        let mut drops = Vec::with_capacity(num as usize);
        for single in rolled {
            let mut drop_obj: BTreeMap<String, JsonValue> = BTreeMap::new();
            let mut item_map: BTreeMap<String, JsonValue> = BTreeMap::new();
            let mut hero_map: BTreeMap<String, JsonValue> = BTreeMap::new();
            for (pt, reward_tid, qty) in single {
                if qty == 0 {
                    continue;
                }
                match pt {
                    4 if reward_tid > 0 => {
                        let cnt = u32::try_from(qty).unwrap_or(u32::MAX);
                        bag_deltas.merge(self.add_item_with_delta(reward_tid, cnt, now_ts)?.1);
                        let key = reward_tid.to_string();
                        let prev = item_map.get(&key).and_then(JsonValue::as_u64).unwrap_or(0);
                        item_map.insert(key, JsonValue::from(prev.saturating_add(qty)));
                    }
                    5 | 6 if reward_tid > 0 => {
                        for _ in 0..qty {
                            let _ = self.summon_hero(reward_tid, 1)?;
                        }
                        let key = reward_tid.to_string();
                        let prev = hero_map.get(&key).and_then(JsonValue::as_u64).unwrap_or(0);
                        hero_map.insert(key, JsonValue::from(prev.saturating_add(qty)));
                    }
                    _ => {
                        if let Some(ct) = CurrencyType::from_price_type(pt) {
                            self.grant_currency(ct, qty, now_ts);
                            let key = ct.vnsg2_key().to_string();
                            let prev = drop_obj.get(&key).and_then(JsonValue::as_u64).unwrap_or(0);
                            let next = prev.saturating_add(qty);
                            drop_obj.insert(key, JsonValue::from(next));
                            if ct == CurrencyType::Copper {
                                drop_obj.insert("silver".into(), JsonValue::from(next));
                            }
                        }
                    }
                }
            }
            if !item_map.is_empty() {
                drop_obj.insert("item".into(), JsonValue::Object(item_map));
            }
            if !hero_map.is_empty() {
                drop_obj.insert("hero".into(), JsonValue::Object(hero_map));
            }
            drops.push(JsonValue::Object(drop_obj));
        }

        open_times = open_times.saturating_add(num);
        let mut ob_root = match self.raffle_state.remove("open_box") {
            Some(JsonValue::Object(m)) => m,
            _ => BTreeMap::new(),
        };
        ob_root.insert(
            chest_key,
            jobj! {
                "open_times" => open_times,
                "gold_open_times" => gold_open_times,
                "last_gold_open_time" => if by_gold { now_ts } else { 0 },
            },
        );
        self.raffle_state
            .insert("open_box".into(), JsonValue::Object(ob_root));
        let open_box_info = self.get_open_box_info();
        self.bump_revision();
        Ok(OpenBoxOutcome {
            chest_tid,
            open_count: num,
            drops,
            gold_spent,
            bag_deltas,
            open_box_info,
        })
    }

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

    pub fn compose_hero_from_frag(
        &mut self,
        frag_tid: u32,
        count: u32,
        data_store: Option<&gserver_data::GameDataStore>,
        _now_ts: u64,
    ) -> Result<ComposeHeroOutcome> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter(
                "compose_hero_from_frag count must be > 0".into(),
            ));
        }
        let (class, _) = classify_template_id(frag_tid)?;
        if class != ItemClass::HeroFragment {
            return Err(PlayerError::InvalidParameter(format!(
                "tid={frag_tid} is {class:?}, expected HeroFragment (50001..=60000)"
            )));
        }

        let resolved = data_store
            .and_then(|ds| lookup_item_db_row(ds, frag_tid, self.is_tm_profile()))
            .and_then(|row| {
                let htid = parse_db_u64(
                    row.get("composit_hero_id")
                        .or_else(|| row.get("aimItem"))
                        .or_else(|| row.get("composit_id")),
                )
                .unwrap_or(0) as u32;
                let need = parse_db_u64(
                    row.get("need_part_num")
                        .or_else(|| row.get("frag_count"))
                        .or_else(|| row.get("maxStack"))
                        .or_else(|| row.get("top_limit")),
                )
                .unwrap_or(0) as u32;
                (htid > 0 && (1..=500).contains(&need)).then_some((htid, need))
            })
            .or_else(|| {
                gserver_data::HEROES
                    .iter()
                    .find(|h| h.fragment_tid == frag_tid)
                    .map(|h| (h.htid, u32::from(h.fragment_count.max(1))))
            })
            .unwrap_or_else(|| {
                let htid = frag_tid - 50_000;
                let need = match gserver_data::hero_by_htid(htid).map(|h| h.init_quality) {
                    Some(6..=u8::MAX) => 120,
                    Some(5) => 80,
                    Some(4) => 40,
                    _ if htid < 400 => 80,
                    _ => 40,
                };
                (htid, need)
            });
        let (htid, frag_need) = resolved;

        if gserver_data::is_protagonist_htid(htid) || htid == 0 {
            return Err(PlayerError::InvalidParameter(format!(
                "invalid synthesized hero htid={htid} for fragment {frag_tid}"
            )));
        }
        if (self.heroes.len() as u32).saturating_add(count) > self.max_hero_capacity() {
            return Err(PlayerError::HeroBagFull {
                max_heroes: self.max_hero_capacity(),
            });
        }

        let total_frags = frag_need.saturating_mul(count);
        let (_, bag_deltas) = self.remove_item_by_template_with_delta(frag_tid, total_frags)?;
        let (mut summoned_hids, mut heroes) = (
            Vec::with_capacity(count as usize),
            Vec::with_capacity(count as usize),
        );
        for _ in 0..count {
            let hid = self.summon_hero(htid, 1)?;
            summoned_hids.push(hid);
            heroes.push(self.heroes[&hid].clone());
        }
        Ok(ComposeHeroOutcome {
            frag_tid,
            consumed_frags: total_frags,
            heroes,
            summoned_hids,
            bag_deltas,
        })
    }

    pub fn resolve_item_frag_recipe(
        frag_tid: u32,
        data_store: Option<&gserver_data::GameDataStore>,
    ) -> Result<(u32, u32)> {
        if let Some(row) = data_store.and_then(|ds| lookup_item_db_row(ds, frag_tid, false)) {
            let aim = parse_db_u64(
                row.get("aimItem")
                    .or_else(|| row.get("composit_id"))
                    .or_else(|| row.get("composit_item_id"))
                    .or_else(|| row.get("composite_after"))
                    .or_else(|| row.get("after")),
            )
            .unwrap_or(0) as u32;
            let need = parse_db_u64(
                row.get("need_part_num")
                    .or_else(|| row.get("frag_count"))
                    .or_else(|| row.get("composite_number"))
                    .or_else(|| row.get("maxStack")),
            )
            .unwrap_or_else(|| if row.get("after").is_some() { 3 } else { 0 })
                as u32;
            if aim > 0 && need > 0 && classify_template_id(aim).is_ok() {
                return Ok((aim, need));
            }
        }
        let (class, _) = classify_template_id(frag_tid)?;
        let (aim, need) = match class {
            ItemClass::ArmFragment => (100_000 + (frag_tid - 3_100_000).clamp(1, 79_999), 20),
            ItemClass::TreasureFragment => {
                let off = if frag_tid >= 400_000_001 {
                    ((frag_tid - 400_000_000) % 19_999).max(1)
                } else {
                    (frag_tid - 3_200_000).clamp(1, 19_999)
                };
                (180_000 + off, 20)
            }
            ItemClass::AwakeFragment => (300_000 + (frag_tid - 3_300_000), 20),
            ItemClass::PetFragment => (400_000 + (frag_tid - 3_400_000), 40),
            ItemClass::GodArmFragment => (500_000 + (frag_tid - 3_500_000), 40),
            ItemClass::GodAnimalFragment => (600_000 + (frag_tid - 3_600_000), 50),
            ItemClass::TopAnimalFragment => (5_400_000 + (frag_tid - 5_500_000), 50),
            ItemClass::HeroLegendFragment => (700_000 + (frag_tid - 3_700_000), 30),
            ItemClass::BrochureFragment => (800_000 + (frag_tid - 3_800_000), 30),
            ItemClass::YanWuFragment => (3_900_000 + (frag_tid - 4_000_000), 20),
            ItemClass::YanWuSoul if frag_tid < 4_200_000 => (frag_tid + 1, 3),
            ItemClass::CounsellorFragment => (4_300_000 + (frag_tid - 4_200_000), 50),
            ItemClass::CounsellorEquipFragment => (4_400_000 + (frag_tid - 4_500_000), 30),
            ItemClass::SoulStoneFragment => (4_600_000 + (frag_tid - 4_700_000), 40),
            ItemClass::SoulJadeFragment => (4_800_000 + (frag_tid - 4_900_000), 40),
            ItemClass::SoulSkillFragment => (1_400_000 + (frag_tid - 1_900_000), 40),
            ItemClass::Gem if frag_tid < 1_100_000 => (frag_tid + 1, 3),
            ItemClass::GodArmGem if frag_tid < 1_200_000 => (frag_tid + 1, 2),
            ItemClass::Normal if frag_tid < 20_000 => (frag_tid + 1, 5),
            _ => {
                return Err(PlayerError::InvalidParameter(format!(
                    "tid={frag_tid} ({class:?}) is not a synthesizable item fragment"
                )))
            }
        };
        classify_template_id(aim)?;
        Ok((aim, need))
    }

    pub fn compose_item_from_frag(
        &mut self,
        frag_tid: u32,
        count: u32,
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<ComposeItemOutcome> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter(
                "compose_item_from_frag count must be > 0".into(),
            ));
        }
        let (aim_tid, need_num) = Self::resolve_item_frag_recipe(frag_tid, data_store)?;
        let (_, aim_bag) = classify_template_id(aim_tid)?;
        if !aim_bag.is_template_stackable(aim_tid) {
            self.ensure_bag_grid_capacity(aim_bag, count)?;
        }
        let total_frags = need_num.saturating_mul(count);
        let (_, mut bag_deltas) = self.remove_item_by_template_with_delta(frag_tid, total_frags)?;
        let (created_items, add_delta) = self.add_item_with_delta(aim_tid, count, now_ts)?;
        bag_deltas.merge(add_delta);
        Ok(ComposeItemOutcome {
            created_items,
            consumed_fragments: BTreeMap::from([(frag_tid, total_frags)]),
            bag_deltas,
        })
    }

    pub fn quick_compose_from_frag(
        &mut self,
        bag_filter: Option<BagType>,
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<ComposeItemOutcome> {
        let candidate_bags: &[BagType] = match bag_filter.as_ref() {
            Some(bt) => std::slice::from_ref(bt),
            None => &[
                BagType::Fragment,
                BagType::TreasureFragment,
                BagType::AwakeFragment,
                BagType::PetFragment,
                BagType::GodArmFragment,
                BagType::GodAnimalFragment,
                BagType::TopAnimalFragment,
                BagType::HeroLegendFragment,
                BagType::BrochureFragment,
                BagType::YanWuFragment,
                BagType::CounsellorFragment,
                BagType::CounsellorEquipFragment,
                BagType::SoulStoneFragment,
                BagType::SoulJadeFragment,
            ],
        };
        let frag_tids: BTreeSet<u32> = candidate_bags
            .iter()
            .filter_map(|bt| self.inventory.bags.get(bt))
            .flat_map(|sub| sub.values().map(|it| it.item_template_id))
            .collect();

        let (mut created_items, mut consumed_fragments, mut bag_deltas) =
            (Vec::new(), BTreeMap::new(), BagDelta::new());
        for frag_tid in frag_tids {
            let Ok((aim_tid, need_num)) = Self::resolve_item_frag_recipe(frag_tid, data_store)
            else {
                continue;
            };
            let mut max_make = (self.inventory.count_by_template(frag_tid) as u32) / need_num;
            if max_make == 0 {
                continue;
            }
            let (_, aim_bag) = classify_template_id(aim_tid)?;
            if !aim_bag.is_template_stackable(aim_tid) {
                let (used, max_grids) = self.bag_grid_usage(aim_bag);
                max_make = max_make.min(max_grids.saturating_sub(used));
            }
            if max_make > 0 {
                let out = self.compose_item_from_frag(frag_tid, max_make, data_store, now_ts)?;
                created_items.extend(out.created_items);
                for (k, v) in out.consumed_fragments {
                    *consumed_fragments.entry(k).or_insert(0) += v;
                }
                bag_deltas.merge(out.bag_deltas);
            }
        }
        Ok(ComposeItemOutcome {
            created_items,
            consumed_fragments,
            bag_deltas,
        })
    }

    fn resolve_treasure_compose_parts(&self, treasure_tid: u32) -> Result<Vec<(u32, u32)>> {
        let (class, _) = classify_template_id(treasure_tid)?;
        if class != ItemClass::Treasure {
            return Err(PlayerError::InvalidParameter(format!(
                "tid={treasure_tid} is {class:?}, expected Treasure (180001..=200000)"
            )));
        }
        let offset = treasure_tid - 180_000;
        for base in [
            400_000_000u32.saturating_add(offset.saturating_mul(10)),
            3_200_000u32.saturating_add(offset.saturating_mul(10)),
        ] {
            let parts: Vec<(u32, u32)> = (1..=6u32)
                .map(|p| base.saturating_add(p))
                .filter(|&cand| {
                    classify_template_id(cand).is_ok() && self.inventory.count_by_template(cand) > 0
                })
                .map(|cand| (cand, 1))
                .collect();
            if parts.len() >= 3 {
                return Ok(parts);
            }
        }
        let direct_frag = 3_200_000 + offset;
        if self.inventory.count_by_template(direct_frag) > 0 {
            return Ok(vec![(direct_frag, 20)]);
        }
        let b = 3_200_000 + offset * 10;
        Ok(vec![(b + 1, 1), (b + 2, 1), (b + 3, 1)])
    }

    pub fn compose_treasure(
        &mut self,
        treasure_tid: u32,
        count: u32,
        _data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<ComposeItemOutcome> {
        if count == 0 {
            return Err(PlayerError::InvalidParameter(
                "compose_treasure count must be > 0".into(),
            ));
        }
        let parts = self.resolve_treasure_compose_parts(treasure_tid)?;
        for &(frag_tid, per_unit) in &parts {
            let (req, avail) = (
                u64::from(per_unit.saturating_mul(count)),
                self.inventory.count_by_template(frag_tid),
            );
            if avail < req {
                return Err(PlayerError::InsufficientItemCount {
                    template_id: frag_tid,
                    available: avail,
                    required: req,
                });
            }
        }
        self.ensure_bag_grid_capacity(BagType::Treasure, count)?;

        let (mut bag_deltas, mut consumed_fragments) = (BagDelta::new(), BTreeMap::new());
        for (frag_tid, per_unit) in parts {
            let take = per_unit * count;
            bag_deltas.merge(self.remove_item_by_template_with_delta(frag_tid, take)?.1);
            *consumed_fragments.entry(frag_tid).or_insert(0) += take;
        }
        let (created_items, add_d) = self.add_item_with_delta(treasure_tid, count, now_ts)?;
        bag_deltas.merge(add_d);
        Ok(ComposeItemOutcome {
            created_items,
            consumed_fragments,
            bag_deltas,
        })
    }

    pub fn one_key_compose_treasure(
        &mut self,
        treasure_tid: u32,
        data_store: Option<&gserver_data::GameDataStore>,
        now_ts: u64,
    ) -> Result<ComposeItemOutcome> {
        let parts = self.resolve_treasure_compose_parts(treasure_tid)?;
        let (used, max_grids) = self.bag_grid_usage(BagType::Treasure);
        let max_count = parts.iter().fold(
            max_grids.saturating_sub(used),
            |acc, &(frag_tid, per_unit)| {
                acc.min((self.inventory.count_by_template(frag_tid) as u32) / per_unit.max(1))
            },
        );
        if max_count == 0 {
            let (first_frag, per_unit) = parts[0];
            return Err(PlayerError::InsufficientItemCount {
                template_id: first_frag,
                available: self.inventory.count_by_template(first_frag),
                required: u64::from(per_unit),
            });
        }
        self.compose_treasure(treasure_tid, max_count, data_store, now_ts)
    }

    pub fn has_quick_mergeable_treasures(&self) -> bool {
        let Some(sub) = self.inventory.bags.get(&BagType::Treasure) else {
            return false;
        };
        let mut counts = [0u32; 5];
        for it in sub.values() {
            if let Some(q) = is_treasure_item_composable(it) {
                let idx = usize::from(q);
                if idx < counts.len() {
                    counts[idx] = counts[idx].saturating_add(1);
                    if counts[idx] >= 5 {
                        return true;
                    }
                }
            }
        }
        false
    }

    pub fn merge_five_treasures(
        &mut self,
        item_ids: &[u64],
        now_ts: u64,
    ) -> Result<ComposeItemOutcome> {
        if item_ids.len() != 5 {
            return Err(PlayerError::InvalidParameter(format!(
                "merge_five_treasures requires 5 treasure items, got {}",
                item_ids.len()
            )));
        }
        let mut gids = Vec::with_capacity(5);
        let mut seen = BTreeSet::new();
        let mut quality: Option<u8> = None;
        let mut id_mix = 0u64;
        for &raw_id in item_ids {
            let gid = self.resolve_bag_gid_by_id_or_gid(raw_id)?;
            if !seen.insert(gid) {
                return Err(PlayerError::InvalidParameter(format!(
                    "duplicate treasure gid={gid} in merge_five_treasures"
                )));
            }
            let it = self.inventory.get_by_gid(gid).expect("resolved");
            let q = is_treasure_item_composable(it).ok_or_else(|| {
                PlayerError::InvalidParameter(format!(
                    "treasure tid={} gid={gid} cannot be composed",
                    it.item_template_id
                ))
            })?;
            match quality {
                Some(prev) if prev != q => {
                    return Err(PlayerError::InvalidParameter(format!(
                        "treasure quality mismatch: expected {prev}, got {q}"
                    )));
                }
                None => quality = Some(q),
                _ => {}
            }
            id_mix = id_mix.wrapping_add(it.item_id.wrapping_mul(2_654_435_761));
            gids.push(gid);
        }
        let q = quality.expect("5 items validated");
        let pool = next_quality_treasure_pool(q).ok_or_else(|| {
            PlayerError::InvalidParameter(format!("treasure quality {q} cannot be promoted"))
        })?;
        let seed = (self.uid ^ self.revision ^ now_ts ^ id_mix) as usize;
        let out_tid = pool[seed % pool.len()];

        let (mut bag_deltas, mut consumed_fragments) = (BagDelta::new(), BTreeMap::new());
        for gid in gids {
            let (removed, delta) = self.remove_item_by_gid_with_delta(gid, 1)?;
            bag_deltas.merge(delta);
            *consumed_fragments
                .entry(removed.item_template_id)
                .or_insert(0) += 1;
        }
        let (created_items, add_d) = self.add_item_with_delta(out_tid, 1, now_ts)?;
        bag_deltas.merge(add_d);
        Ok(ComposeItemOutcome {
            created_items,
            consumed_fragments,
            bag_deltas,
        })
    }

    pub fn quick_merge_five_treasures(&mut self, now_ts: u64) -> Result<ComposeItemOutcome> {
        let mut by_quality: BTreeMap<u8, Vec<u64>> = BTreeMap::new();
        if let Some(sub) = self.inventory.bags.get(&BagType::Treasure) {
            for it in sub.values() {
                if let Some(q) = is_treasure_item_composable(it) {
                    by_quality.entry(q).or_default().push(it.item_id);
                }
            }
        }
        let (mut created_items, mut consumed_fragments, mut bag_deltas) =
            (Vec::new(), BTreeMap::new(), BagDelta::new());
        for (_q, ids) in by_quality {
            for chunk in ids.as_chunks::<5>().0 {
                let out = self.merge_five_treasures(chunk, now_ts)?;
                created_items.extend(out.created_items);
                for (k, v) in out.consumed_fragments {
                    *consumed_fragments.entry(k).or_insert(0) += v;
                }
                bag_deltas.merge(out.bag_deltas);
            }
        }
        Ok(ComposeItemOutcome {
            created_items,
            consumed_fragments,
            bag_deltas,
        })
    }
}

fn treasure_compose_quality(tid: u32) -> Option<u8> {
    if (181_000..182_000).contains(&tid) {
        return None;
    }
    match tid {
        182_001 | 182_002 | 192_001 | 192_002 => Some(2),
        183_001 | 183_002 | 193_001 | 193_002 => Some(3),
        184_001..=184_004 | 194_001..=194_004 => Some(4),
        _ => None,
    }
}

fn next_quality_treasure_pool(quality: u8) -> Option<&'static [u32]> {
    match quality {
        2 => Some(&[183_001, 183_002, 193_001, 193_002]),
        3 => Some(&[
            184_001, 184_002, 184_003, 184_004, 194_001, 194_002, 194_003, 194_004,
        ]),
        4 => Some(&[
            185_001, 185_002, 185_003, 185_004, 195_001, 195_002, 195_003, 195_004,
        ]),
        _ => None,
    }
}

fn is_treasure_item_composable(it: &BagItem) -> Option<u8> {
    if it.is_locked() {
        return None;
    }
    let q = treasure_compose_quality(it.item_template_id)?;
    let rlv = va_u64(it, "treasureLevel", 0).max(va_u64(it, "reinforce_level", 0));
    let rexp = va_u64(it, "treasureExp", 0).max(va_u64(it, "reinforce_exp", 0));
    let plv = va_u64(it, "treasureEvolve", 0).max(va_u64(it, "progress_level", 0));
    if rlv > 1 || rexp > 0 || plv > 0 {
        return None;
    }
    Some(q)
}
