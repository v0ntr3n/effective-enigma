//! Player state, `BagData` inventory grids, `HerosData` roster, `HeroFormationData` lineup,
//! and live `user.updateUser` / `bag.update` / `re.hero.new` delta push builders.

use std::collections::BTreeMap;

use crate::protocol::{push, DtoValue, PushPacket};

macro_rules! define_bag_categories {
    ($(($var:ident, $key:literal, $lo:literal, $hi:literal, $max:literal, $stack:literal)),+ $(,)?) => {
        #[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
        pub enum BagCategory { $($var),+ }

        impl BagCategory {
            pub const ALL: [BagCategory; 42] = [$(Self::$var),+];

            pub const fn key_name(self) -> &'static str {
                match self { $(Self::$var => $key),+ }
            }

            pub const fn gid_range(self) -> (u32, u32) {
                match self { $(Self::$var => ($lo, $hi)),+ }
            }

            pub const fn default_max_grids(self) -> u32 {
                match self { $(Self::$var => $max),+ }
            }

            pub const fn is_stackable(self) -> bool {
                match self { $(Self::$var => $stack),+ }
            }

            pub const fn is_stackable_for_template(self, tid: u32) -> bool {
                self.is_stackable()
                    || (matches!(self, Self::Treasure) && matches!(tid, 181_001 | 181_002))
            }
        }
    };
}

define_bag_categories! {
    (Treasure, "treasure", 10_001, 20_000, 150, false),
    (Arm, "arm", 20_001, 30_000, 200, false),
    (Item, "item", 30_001, 40_000, 300, true),
    (ArmFrag, "fragment", 40_001, 50_000, 10_000, true),
    (HeroFrag, "soul", 50_001, 60_000, 10_000, true),
    (Awake, "awake", 60_001, 70_000, 100, false),
    (AwakeFrag, "awake_fragment", 70_001, 80_000, 10_000, true),
    (TreasFrag, "treasure_fragment", 80_001, 90_000, 10_000, true),
    (Spirit, "spirit", 90_001, 100_000, 200, false),
    (Pet, "pet", 100_001, 110_000, 200, false),
    (PetFrag, "pet_fragment", 200_001, 210_000, 10_000, true),
    (GodArm, "god_arm", 210_001, 220_000, 200, false),
    (GodArmFrag, "god_arm_fragment", 220_001, 230_000, 10_000, true),
    (HalidomFrag, "halidom_fragment", 230_001, 240_000, 10_000, true),
    (Gem, "gem", 240_001, 250_000, 200, true),
    (GodAnimal, "god_animal", 310_001, 320_000, 100, false),
    (GodAnimalFrag, "god_animal_fragment", 320_001, 330_000, 10_000, true),
    (HeroLegend, "hero_legend", 410_001, 420_000, 10_000, true),
    (HeroLegendFrag, "hero_legend_fragment", 420_001, 430_000, 10_000, true),
    (Brochure, "brochure", 510_001, 520_000, 10_000, true),
    (BrochureFrag, "brochure_fragment", 520_001, 530_000, 10_000, true),
    (BingFuFrag, "bingfu_fragment", 530_001, 540_000, 10_000, true),
    (SoulSkill, "soul_skill", 540_001, 550_000, 10_000, true),
    (StatueFrag, "statue_fragment", 550_001, 560_000, 10_000, true),
    (BingShuFrag, "bingshu_fragment", 560_001, 570_000, 10_000, true),
    (JobSkillFrag, "jobskill_fragment", 570_001, 580_000, 10_000, true),
    (YanWu, "yanwu", 580_001, 590_000, 200, false),
    (YanWuFrag, "yanwu_fragment", 590_001, 600_000, 10_000, true),
    (YanWuSoul, "yanwu_soul", 600_001, 610_000, 10_000, true),
    (Counsellor, "counsellor", 610_001, 620_000, 10_000, false),
    (CounsellorFrag, "counsellor_fragment", 620_001, 630_000, 10_000, true),
    (CounsellorEquip, "counsellor_equip", 630_001, 640_000, 10_000, false),
    (CounsellorEquipFrag, "counsellor_equip_fragment", 640_001, 650_000, 10_000, true),
    (SoulStone, "soul_stone", 650_001, 660_000, 10_000, false),
    (SoulStoneFrag, "soul_stone_fragment", 660_001, 670_000, 10_000, true),
    (SoulJade, "soul_jade", 670_001, 680_000, 10_000, false),
    (SoulJadeFrag, "soul_jade_fragment", 680_001, 690_000, 10_000, true),
    (WareHouse, "ware_house", 690_001, 700_000, 10_000, true),
    (PloyFrag, "ploy_fragment", 700_001, 710_000, 10_000, true),
    (TopAnimal, "top_animal", 710_001, 720_000, 200, false),
    (TopAnimalFrag, "top_animal_fragment", 720_001, 730_000, 10_000, true),
    (GreatSealFrag, "great_seal_fragment", 730_001, 740_000, 10_000, true),
}

impl BagCategory {
    pub const fn grid_start(self) -> u32 {
        self.gid_range().0
    }
    pub const fn grid_end(self) -> u32 {
        self.gid_range().1
    }

    pub fn from_gid(gid: u32) -> Option<Self> {
        Self::ALL.into_iter().find(|c| {
            let (lo, hi) = c.gid_range();
            gid >= lo && gid <= hi
        })
    }

    pub fn from_template_id(tid: u32) -> Self {
        match tid {
            10_001..=40_000
            | 1_100_001..=1_300_000
            | 1_500_001..=1_600_000
            | 1_800_001..=1_850_000 => Self::Item,
            50_001..=60_000 => Self::HeroFrag,
            100_001..=180_000 => Self::Arm,
            180_001..=200_000 => Self::Treasure,
            200_001..=300_000 => Self::Spirit,
            300_001..=400_000 => Self::Awake,
            400_001..=500_000 | 5_000_001..=5_200_000 => Self::Pet,
            500_001..=600_000 => Self::GodArm,
            600_001..=700_000 => Self::GodAnimal,
            700_001..=800_000 => Self::HeroLegend,
            800_001..=900_000 => Self::Brochure,
            900_001..=1_000_000 => Self::HalidomFrag,
            1_000_001..=1_100_000 => Self::Gem,
            1_300_001..=1_400_000 => Self::BingFuFrag,
            1_400_001..=1_500_000 => Self::SoulSkill,
            1_600_001..=1_700_000 => Self::StatueFrag,
            1_700_001..=1_800_000 => Self::BingShuFrag,
            1_850_001..=1_900_000 => Self::JobSkillFrag,
            3_100_001..=3_200_000 => Self::ArmFrag,
            3_200_001..=3_300_000 | 400_000_001..=500_000_000 => Self::TreasFrag,
            3_300_001..=3_400_000 => Self::AwakeFrag,
            3_400_001..=3_500_000 => Self::PetFrag,
            3_500_001..=3_600_000 => Self::GodArmFrag,
            3_600_001..=3_700_000 => Self::GodAnimalFrag,
            3_700_001..=3_800_000 => Self::HeroLegendFrag,
            3_800_001..=3_900_000 => Self::BrochureFrag,
            3_900_001..=4_000_000 => Self::YanWu,
            4_000_001..=4_100_000 => Self::YanWuFrag,
            4_100_001..=4_200_000 => Self::YanWuSoul,
            4_200_001..=4_300_000 => Self::CounsellorFrag,
            4_300_001..=4_400_000 => Self::Counsellor,
            4_400_001..=4_500_000 => Self::CounsellorEquip,
            4_500_001..=4_600_000 => Self::CounsellorEquipFrag,
            4_600_001..=4_700_000 => Self::SoulStone,
            4_700_001..=4_800_000 => Self::SoulStoneFrag,
            4_800_001..=4_900_000 => Self::SoulJade,
            4_900_001..=5_000_000 => Self::SoulJadeFrag,
            5_200_001..=5_300_000 => Self::WareHouse,
            5_300_001..=5_400_000 => Self::PloyFrag,
            5_400_001..=5_500_000 => Self::TopAnimal,
            5_500_001..=5_600_000 => Self::TopAnimalFrag,
            5_600_001..=5_700_000 => Self::GreatSealFrag,
            _ => Self::Item,
        }
    }
}

fn default_va_item_text_dto(cat: BagCategory, tid: u32) -> DtoValue {
    match cat {
        BagCategory::GodAnimal | BagCategory::TopAnimal => {
            let origin_q =
                u32::from(gserver_data::AuthenticGameDb::global().item_origin_quality(tid));
            DtoValue::map([
                ("reinforce_level", DtoValue::from(1u32)),
                ("reinforce_exp", DtoValue::from(0u32)),
                ("reinforce_cost", DtoValue::from(0u32)),
                ("progress_level", DtoValue::from(0u32)),
                ("progress_exp", DtoValue::from(0u32)),
                ("star_level", DtoValue::from(0u32)),
                ("rune_id", DtoValue::from(0u32)),
                ("route", DtoValue::from(0u32)),
                ("purple_gold_route", DtoValue::from(0u32)),
                ("color_gold_route", DtoValue::from(0u32)),
                ("nirvana_gold_route", DtoValue::from(0u32)),
                ("origin_quality", DtoValue::from(origin_q)),
            ])
        }
        BagCategory::Arm
        | BagCategory::Treasure
        | BagCategory::Awake
        | BagCategory::Pet
        | BagCategory::GodArm
        | BagCategory::Spirit => DtoValue::map([
            ("reinforce_level", DtoValue::from(1u32)),
            ("reinforce_exp", DtoValue::from(0u32)),
            ("reinforce_cost", DtoValue::from(0u32)),
            ("progress_level", DtoValue::from(0u32)),
            ("progress_exp", DtoValue::from(0u32)),
            ("star_level", DtoValue::from(0u32)),
            ("rune_id", DtoValue::from(0u32)),
        ]),
        _ => DtoValue::Map(BTreeMap::new()),
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct BagItem {
    pub gid: u32,
    pub item_id: u64,
    pub item_template_id: u32,
    pub item_num: u32,
    pub item_time: u64,
}

impl BagItem {
    pub fn to_dto(&self) -> DtoValue {
        DtoValue::map([
            ("item_id", DtoValue::from(self.item_id)),
            ("item_template_id", DtoValue::from(self.item_template_id)),
            ("item_num", DtoValue::from(self.item_num)),
            ("item_time", DtoValue::from(self.item_time)),
            (
                "va_item_text",
                default_va_item_text_dto(
                    BagCategory::from_template_id(self.item_template_id),
                    self.item_template_id,
                ),
            ),
        ])
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum BagDelta {
    Upsert(BagItem),
    Remove { gid: u32 },
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct BagState {
    pub slots: BTreeMap<u32, BagItem>,
    pub grid_max: BTreeMap<BagCategory, u32>,
    next_item_id: u64,
}

impl Default for BagState {
    fn default() -> Self {
        Self::new()
    }
}

impl BagState {
    pub fn new() -> Self {
        Self {
            slots: BTreeMap::new(),
            grid_max: BagCategory::ALL
                .into_iter()
                .map(|c| (c, c.default_max_grids()))
                .collect(),
            next_item_id: 90_000_001,
        }
    }

    pub fn next_item_id(&self) -> u64 {
        self.next_item_id
    }

    pub fn set_next_item_id(&mut self, next_id: u64) {
        if next_id > self.next_item_id {
            self.next_item_id = next_id;
        }
    }

    pub fn count_by_tid(&self, tid: u32) -> u32 {
        let (start, end) = BagCategory::from_template_id(tid).gid_range();
        self.slots
            .range(start..=end)
            .filter(|(_, it)| it.item_template_id == tid)
            .map(|(_, it)| it.item_num)
            .fold(0u32, u32::saturating_add)
    }

    pub fn can_fit_item(&self, tid: u32, qty: u32) -> bool {
        self.can_fit_items([(tid, qty)])
    }

    pub fn can_fit_items(&self, items: impl IntoIterator<Item = (u32, u32)>) -> bool {
        self.can_fit_items_after_consuming(None, items)
    }

    pub fn can_fit_items_after_consuming(
        &self,
        consume_opt: Option<(u32, u32)>,
        items: impl IntoIterator<Item = (u32, u32)>,
    ) -> bool {
        let mut consume_cat: Option<BagCategory> = None;
        let mut freed_total = 0u32;
        let mut freed_in_cap = 0u32;
        let mut surviving_consumed_tid = false;
        let mut consumed_tid_active: Option<u32> = None;

        if let Some((c_tid, c_qty)) = consume_opt {
            if c_qty > 0 {
                consumed_tid_active = Some(c_tid);
                let cat = BagCategory::from_template_id(c_tid);
                consume_cat = Some(cat);
                let (c_start, c_end) = cat.gid_range();
                let c_max = self.max_grids(cat);
                let c_cap_end = c_start.saturating_add(c_max.saturating_sub(1)).min(c_end);
                let mut rem = c_qty;
                for (&gid, slot) in self.slots.range(c_start..=c_end) {
                    if slot.item_template_id == c_tid {
                        if rem > 0 && slot.item_num <= rem {
                            rem -= slot.item_num;
                            freed_total += 1;
                            if c_max > 0 && gid <= c_cap_end {
                                freed_in_cap += 1;
                            }
                        } else {
                            rem = 0;
                            surviving_consumed_tid = true;
                        }
                    }
                }
            }
        }

        let mut needed_slots = [0u32; 42];
        let mut any_needed = false;
        let mut first_new_tid: Option<u32> = None;
        let mut extra_new_tids: Vec<u32> = Vec::new();

        for (tid, qty) in items {
            if qty == 0 {
                continue;
            }
            let cat = BagCategory::from_template_id(tid);
            let idx = cat as usize;
            if cat.is_stackable_for_template(tid) {
                let exists_in_bag = if consumed_tid_active == Some(tid) {
                    surviving_consumed_tid
                } else {
                    let (start, end) = cat.gid_range();
                    self.slots
                        .range(start..=end)
                        .any(|(_, it)| it.item_template_id == tid)
                };
                if !exists_in_bag && first_new_tid != Some(tid) && !extra_new_tids.contains(&tid) {
                    if first_new_tid.is_none() {
                        first_new_tid = Some(tid);
                    } else {
                        extra_new_tids.push(tid);
                    }
                    needed_slots[idx] = needed_slots[idx].saturating_add(1);
                    any_needed = true;
                }
            } else {
                needed_slots[idx] = needed_slots[idx].saturating_add(qty);
                any_needed = true;
            }
        }

        if !any_needed {
            return true;
        }

        for cat in BagCategory::ALL {
            let needed = needed_slots[cat as usize];
            if needed == 0 {
                continue;
            }
            let max_g = self.max_grids(cat);
            if max_g == 0 {
                return false;
            }
            let (start, range_end) = cat.gid_range();
            let cap_end = start.saturating_add(max_g.saturating_sub(1)).min(range_end);
            let eff_cap = cap_end - start + 1;
            let (f_tot, f_cap) = if Some(cat) == consume_cat {
                (freed_total, freed_in_cap)
            } else {
                (0, 0)
            };
            let used_tot = self.used_grids(cat).saturating_sub(f_tot);
            if used_tot.saturating_add(needed) > max_g {
                return false;
            }
            let used_cap = (self.slots.range(start..=cap_end).count() as u32).saturating_sub(f_cap);
            if used_cap.saturating_add(needed) > eff_cap {
                return false;
            }
        }
        true
    }

    pub fn used_grids(&self, cat: BagCategory) -> u32 {
        let (start, end) = cat.gid_range();
        self.slots.range(start..=end).count() as u32
    }

    fn max_grids(&self, cat: BagCategory) -> u32 {
        self.grid_max
            .get(&cat)
            .copied()
            .unwrap_or(cat.default_max_grids())
    }

    pub fn is_category_full(&self, cat: BagCategory) -> bool {
        self.used_grids(cat) >= self.max_grids(cat)
    }

    fn allocate_single_slot(
        &mut self,
        cat: BagCategory,
        tid: u32,
        qty: u32,
        now_ts: u64,
    ) -> Result<BagItem, &'static str> {
        if self.is_category_full(cat) {
            return Err("bag_full");
        }
        let (start, range_end) = cat.gid_range();
        let cap_end = start
            .saturating_add(self.max_grids(cat).saturating_sub(1))
            .min(range_end);
        let gid = (start..=cap_end)
            .find(|c| !self.slots.contains_key(c))
            .ok_or("bag_full")?;
        let item_id = self.next_item_id;
        self.next_item_id += 1;
        let item = BagItem {
            gid,
            item_id,
            item_template_id: tid,
            item_num: qty,
            item_time: now_ts,
        };
        self.slots.insert(gid, item.clone());
        Ok(item)
    }

    pub fn add_item(
        &mut self,
        tid: u32,
        qty: u32,
        now_ts: u64,
    ) -> Result<Vec<BagDelta>, &'static str> {
        if qty == 0 {
            return Ok(Vec::new());
        }
        let cat = BagCategory::from_template_id(tid);
        if cat.is_stackable_for_template(tid) {
            let (start, end) = cat.gid_range();
            if let Some((_, existing)) = self
                .slots
                .range_mut(start..=end)
                .find(|(_, it)| it.item_template_id == tid)
            {
                existing.item_num = existing.item_num.saturating_add(qty);
                existing.item_time = now_ts;
                return Ok(vec![BagDelta::Upsert(existing.clone())]);
            }
            return Ok(vec![BagDelta::Upsert(
                self.allocate_single_slot(cat, tid, qty, now_ts)?,
            )]);
        }
        if self.used_grids(cat).saturating_add(qty) > self.max_grids(cat) {
            return Err("bag_full");
        }
        (0..qty)
            .map(|_| {
                self.allocate_single_slot(cat, tid, 1, now_ts)
                    .map(BagDelta::Upsert)
            })
            .collect()
    }

    pub fn consume_item(&mut self, tid: u32, qty: u32) -> Result<Vec<BagDelta>, &'static str> {
        if qty == 0 {
            return Ok(Vec::new());
        }
        let (start, end) = BagCategory::from_template_id(tid).gid_range();
        let mut total = 0u32;
        let mut gids = Vec::new();
        for (&g, it) in self.slots.range(start..=end) {
            if it.item_template_id == tid {
                total = total.saturating_add(it.item_num);
                gids.push(g);
                if total >= qty {
                    break;
                }
            }
        }
        if total < qty {
            return Err("not_enough_items");
        }
        let mut remaining = qty;
        let mut deltas = Vec::with_capacity(gids.len());
        for gid in gids {
            if remaining == 0 {
                break;
            }
            if let Some(slot) = self.slots.get_mut(&gid) {
                if slot.item_num <= remaining {
                    remaining -= slot.item_num;
                    self.slots.remove(&gid);
                    deltas.push(BagDelta::Remove { gid });
                } else {
                    slot.item_num -= remaining;
                    remaining = 0;
                    deltas.push(BagDelta::Upsert(slot.clone()));
                }
            }
        }
        Ok(deltas)
    }

    pub fn to_bag_info_dto(&self) -> DtoValue {
        let mut grid_start = BTreeMap::new();
        let mut grid_max_num = BTreeMap::new();
        let mut grid_open_times = BTreeMap::new();
        let mut root = BTreeMap::new();

        for cat in BagCategory::ALL {
            let name = cat.key_name().to_owned();
            let (start, end) = cat.gid_range();
            grid_start.insert(name.clone(), DtoValue::from(start));
            grid_max_num.insert(name.clone(), DtoValue::from(self.max_grids(cat)));
            grid_open_times.insert(name.clone(), DtoValue::from(0u32));
            let sub_map: BTreeMap<String, DtoValue> = self
                .slots
                .range(start..=end)
                .filter(|(_, item)| item.item_num > 0)
                .map(|(&gid, item)| (gid.to_string(), item.to_dto()))
                .collect();
            root.insert(name, DtoValue::Map(sub_map));
        }
        root.insert("daily_use".to_owned(), DtoValue::Map(BTreeMap::new()));
        root.insert("gridStart".to_owned(), DtoValue::Map(grid_start));
        root.insert("gridMaxNum".to_owned(), DtoValue::Map(grid_max_num));
        root.insert("gridOpenTimes".to_owned(), DtoValue::Map(grid_open_times));
        DtoValue::Map(root)
    }

    pub fn build_update_push(deltas: &[BagDelta], now_ts: u64) -> Option<PushPacket> {
        if deltas.is_empty() {
            return None;
        }
        let map: BTreeMap<String, DtoValue> = deltas
            .iter()
            .map(|d| match d {
                BagDelta::Upsert(item) if item.item_num > 0 => {
                    (item.gid.to_string(), item.to_dto())
                }
                BagDelta::Upsert(item) => (item.gid.to_string(), DtoValue::Map(BTreeMap::new())),
                BagDelta::Remove { gid } => (gid.to_string(), DtoValue::Map(BTreeMap::new())),
            })
            .collect();
        Some(PushPacket::new(
            push::BAG_UPDATE,
            DtoValue::array([DtoValue::Map(map)]),
            now_ts,
        ))
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct HeroInstance {
    pub hid: u64,
    pub htid: u32,
    pub level: u32,
    pub exp: u64,
    pub evolve_level: u32,
    pub upgrade_level: u32,
    pub hero_star_level: u32,
    pub hero_star_pos: u32,
    pub awake_rank: u32,
    pub awake_level: u32,
    pub dress_id: u32,
    pub country: u32,
    pub quality: u32,
    pub atk_type: u8,
    pub max_hp: i64,
    pub cur_hp: i64,
    pub atk: i64,
    pub pdef: i64,
    pub mdef: i64,
    pub speed: i64,
    pub final_dmg: i64,
    pub final_avoid: i64,
    pub normal_skill_id: u32,
    pub rage_skill_id: u32,
    pub equipped_arms: Vec<gserver_data::EquippedItemInput>,
    pub equipped_spirits: Vec<gserver_data::EquippedItemInput>,
}

impl HeroInstance {
    pub fn from_template(hid: u64, htid: u32, level: u32) -> Self {
        Self::from_template_with_awake(hid, htid, level, 0)
    }

    pub fn from_template_with_awake(hid: u64, htid: u32, level: u32, awake_rank: u32) -> Self {
        let country = gserver_data::hero_skill_entry_by_htid(htid)
            .filter(|e| e.country > 0)
            .map(|e| u32::from(e.country))
            .unwrap_or_else(|| match htid / 100 {
                1 | 101 => 1,
                2 | 102 => 2,
                3 | 103 => 3,
                4 | 104 => 4,
                _ => (htid % 4) + 1,
            });
        let quality = gserver_data::hero_by_htid(htid)
            .map(|tpl| u32::from(tpl.init_quality))
            .unwrap_or_else(|| {
                if htid >= 20_000 || matches!(htid, 101 | 102 | 201 | 202 | 301 | 302 | 401 | 402) {
                    6
                } else if (103..=418).contains(&htid) && (htid % 100) < 20 {
                    5
                } else if (htid % 100) < 55 {
                    4
                } else if (htid % 100) < 62 {
                    3
                } else {
                    2
                }
            });
        let lv_clamped = level.max(1);
        let curve_id = if htid <= 36 {
            1
        } else {
            gserver_data::authentic_hero(htid)
                .map(|h| h.exp_id)
                .or_else(|| gserver_data::hero_by_htid(htid).map(|h| h.exp_curve_id))
                .unwrap_or(2)
        };
        let init_exp = gserver_data::authentic_exp_curve(curve_id)
            .map(|c| c.total_exp_for_level(lv_clamped))
            .or_else(|| {
                gserver_data::exp_curve_by_id(curve_id).map(|c| c.total_exp_for_level(lv_clamped))
            })
            .unwrap_or(0);
        let skills = gserver_data::resolve_hero_battle_skills_with_awake(htid, awake_rank);
        let mut inst = Self {
            hid,
            htid,
            level: lv_clamped,
            exp: init_exp,
            evolve_level: 0,
            upgrade_level: 0,
            hero_star_level: 1,
            hero_star_pos: 0,
            awake_rank,
            awake_level: 0,
            dress_id: 0,
            country,
            quality,
            atk_type: 1,
            max_hp: 400,
            cur_hp: 400,
            atk: 40,
            pdef: 15,
            mdef: 15,
            speed: 100,
            final_dmg: 0,
            final_avoid: 0,
            normal_skill_id: skills.normal_skill_id,
            rage_skill_id: skills.rage_skill_id,
            equipped_arms: Vec::new(),
            equipped_spirits: Vec::new(),
        };
        inst.recalculate_stats();
        inst
    }

    pub fn to_calc_input(&self) -> gserver_data::HeroCalcInput {
        let mut h = gserver_data::HeroCalcInput::basic(self.hid, self.htid, self.level.max(1));
        h.country = self.country.clamp(1, 4) as u8;
        h.evolve_level = self.evolve_level;
        h.upgrade_level = self.upgrade_level;
        h.hero_star_level = self.hero_star_level.max(1);
        h.hero_star_pos = self.hero_star_pos;
        h.awake_rank = self.awake_rank;
        h.awake_level = self.awake_level;
        h.dress_id = self.dress_id;
        h.arms = self.equipped_arms.clone();
        h.spirits = self.equipped_spirits.clone();
        h
    }

    pub fn equip_item(&mut self, item: gserver_data::EquippedItemInput) {
        let is_spirit = gserver_data::AuthenticGameDb::global()
            .equip_row(item.item_template_id)
            .is_some_and(|r| r.kind == 6);
        if is_spirit {
            if item.subslot > 0 {
                self.equipped_spirits.retain(|x| x.subslot != item.subslot);
            }
            self.equipped_spirits.push(item);
        } else {
            if item.subslot > 0 {
                self.equipped_arms.retain(|x| x.subslot != item.subslot);
            }
            self.equipped_arms.push(item);
        }
        self.recalculate_stats();
    }

    pub fn recalculate_stats(&mut self) {
        let db = gserver_data::AuthenticGameDb::global();
        let st = db.compute_single_hero(&self.to_calc_input(), false);
        self.atk_type = st.atk_type;
        self.quality = u32::from(st.quality).max(self.quality.min(1));
        self.max_hp = st.max_hp.max(1);
        self.cur_hp = self.max_hp;
        self.atk = st.effective_atk.max(10);
        self.pdef = st.pdef.max(0);
        self.mdef = st.mdef.max(0);
        self.speed = st.speed.max(1);
        self.final_dmg = st.final_dmg;
        self.final_avoid = st.final_avoid;
        let skills =
            gserver_data::resolve_hero_battle_skills_with_awake(self.htid, self.awake_rank);
        self.normal_skill_id = skills.normal_skill_id;
        self.rage_skill_id = skills.rage_skill_id;
    }

    pub fn fight_force(&self) -> u64 {
        gserver_data::AuthenticGameDb::global()
            .compute_single_hero(&self.to_calc_input(), false)
            .fight_force
    }

    pub fn to_hero_dto(&self) -> DtoValue {
        let mut m = BTreeMap::from([
            ("hid".to_owned(), DtoValue::from(self.hid)),
            ("htid".to_owned(), DtoValue::from(self.htid)),
            ("level".to_owned(), DtoValue::from(self.level)),
            ("exp".to_owned(), DtoValue::from(self.exp)),
            ("evolve_level".to_owned(), DtoValue::from(self.evolve_level)),
            (
                "upgrade_level".to_owned(),
                DtoValue::from(self.upgrade_level),
            ),
            ("awake_rank".to_owned(), DtoValue::from(self.awake_rank)),
            ("awake_level".to_owned(), DtoValue::from(self.awake_level)),
            ("dress_id".to_owned(), DtoValue::from(self.dress_id)),
            (
                "hero_star_level".to_owned(),
                DtoValue::from(self.hero_star_level.max(1)),
            ),
            (
                "hero_star_pos".to_owned(),
                DtoValue::from(self.hero_star_pos),
            ),
            (
                "va_hero".to_owned(),
                DtoValue::map([
                    ("skillBook", DtoValue::Map(BTreeMap::new())),
                    ("lock", DtoValue::from(0u32)),
                    ("wash", DtoValue::Map(BTreeMap::new())),
                    ("star", DtoValue::Map(BTreeMap::new())),
                ]),
            ),
        ]);
        for k in [
            "soul",
            "gold_rank",
            "gold_level",
            "gold_status",
            "dark_gold_rank",
            "dark_gold_level",
            "purple_gold_rank",
            "purple_gold_level",
            "color_gold_rank",
            "color_gold_level",
            "nirvana_gold_rank",
            "nirvana_gold_level",
            "gild_gold_rank",
            "gild_gold_level",
            "iron_gold_rank",
            "iron_gold_level",
            "hero_pill_rank",
            "hero_pill_level",
            "is_lock",
        ] {
            m.insert(k.to_owned(), DtoValue::from(0u32));
        }
        for k in [
            "va_fail_reward",
            "va_use_wash",
            "va_last_wash",
            "va_wash_count",
            "va_inlay",
            "va_color_gold_gift",
            "va_nirvana_gold_gift",
            "va_gild_gold_gift",
            "va_iron_gold_gift",
        ] {
            m.insert(k.to_owned(), DtoValue::Map(BTreeMap::new()));
        }
        DtoValue::Map(m)
    }
}

#[derive(Clone, Default)]
struct SquadBaseCache(Option<std::sync::Arc<gserver_data::SquadCalcInput>>);

impl std::fmt::Debug for SquadBaseCache {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str("SquadBaseCache(..)")
    }
}

impl PartialEq for SquadBaseCache {
    fn eq(&self, _other: &Self) -> bool {
        true
    }
}

impl Eq for SquadBaseCache {}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct HeroRoster {
    pub heroes: BTreeMap<u64, HeroInstance>,
    pub formation: [u64; 6],
    next_hid: u64,
    squad_base: SquadBaseCache,
}

impl HeroRoster {
    pub fn set_next_hid(&mut self, next_hid: u64) {
        if next_hid > self.next_hid {
            self.next_hid = next_hid;
        }
    }

    pub fn new_with_protagonist(protagonist_htid: u32, level: u32) -> Self {
        let main_hid = 10_000_001;
        let mut heroes = BTreeMap::new();
        heroes.insert(
            main_hid,
            HeroInstance::from_template(main_hid, protagonist_htid, level),
        );
        Self {
            heroes,
            formation: [main_hid, 0, 0, 0, 0, 0],
            next_hid: main_hid + 1,
            squad_base: SquadBaseCache::default(),
        }
    }

    pub fn set_squad_base(&mut self, input: gserver_data::SquadCalcInput) {
        self.squad_base.0 = Some(std::sync::Arc::new(input));
    }

    pub fn squad_base_arc(&self) -> Option<std::sync::Arc<gserver_data::SquadCalcInput>> {
        self.squad_base.0.clone()
    }

    pub fn recruit_hero_to_bench(
        &mut self,
        htid: u32,
        level: u32,
        now_ts: u64,
    ) -> (HeroInstance, PushPacket) {
        let hid = self.next_hid;
        self.next_hid += 1;
        let hero = HeroInstance::from_template(hid, htid, level);
        self.heroes.insert(hid, hero.clone());
        let pkt = PushPacket::new(
            push::HERO_NEW,
            DtoValue::Map(BTreeMap::from([(hid.to_string(), hero.to_hero_dto())])),
            now_ts,
        );
        (hero, pkt)
    }

    pub fn recruit_hero(
        &mut self,
        htid: u32,
        level: u32,
        now_ts: u64,
    ) -> (HeroInstance, PushPacket) {
        let (hero, pkt) = self.recruit_hero_to_bench(htid, level, now_ts);
        if !self.formation.contains(&hero.hid) {
            if let Some(slot) = self.formation.iter_mut().skip(1).find(|&&mut h| h == 0) {
                *slot = hero.hid;
            }
        }
        (hero, pkt)
    }

    pub fn remove_bench_heroes_by_htid(
        &mut self,
        htid: u32,
        count: u32,
    ) -> Result<Vec<u64>, &'static str> {
        if count == 0 {
            return Ok(Vec::new());
        }
        let candidates: Vec<u64> = self
            .heroes
            .iter()
            .filter(|(&hid, h)| h.htid == htid && !self.formation.contains(&hid))
            .take(count as usize)
            .map(|(&hid, _)| hid)
            .collect();
        if candidates.len() < count as usize {
            return Err("not_enough_sacrifice_heroes");
        }
        for &hid in &candidates {
            self.heroes.remove(&hid);
        }
        Ok(candidates)
    }

    pub fn heal_all(&mut self) -> usize {
        let mut count = 0;
        for h in self.heroes.values_mut() {
            if h.cur_hp < h.max_hp {
                count += 1;
            }
            h.cur_hp = h.max_hp;
        }
        count
    }

    pub fn build_squad_calc_input(&self, uid: u64, is_tm: bool) -> gserver_data::SquadCalcInput {
        let mut squad = self
            .squad_base
            .0
            .as_deref()
            .cloned()
            .or_else(|| {
                gserver_data::AuthenticGameDb::global().cached_player_squad_input(uid, is_tm)
            })
            .unwrap_or_else(|| gserver_data::SquadCalcInput {
                is_tm,
                ..gserver_data::SquadCalcInput::default()
            });
        squad.is_tm = is_tm;
        for (idx, &hid) in self.formation.iter().enumerate() {
            if hid == 0 {
                squad.slots[idx] = None;
                continue;
            }
            let Some(live_hero) = self.heroes.get(&hid) else {
                squad.slots[idx] = None;
                continue;
            };
            let mut h_in = live_hero.to_calc_input();
            if let Some(prev_slot) = squad.slots[idx].take() {
                if h_in.arms.is_empty() {
                    h_in.arms = prev_slot.arms;
                }
                if h_in.spirits.is_empty() {
                    h_in.spirits = prev_slot.spirits;
                }
                if h_in.extra_equips.is_empty() {
                    h_in.extra_equips = prev_slot.extra_equips;
                }
                if prev_slot.hid == hid {
                    h_in.hero_star_level = h_in.hero_star_level.max(prev_slot.hero_star_level);
                    h_in.hero_star_pos = h_in.hero_star_pos.max(prev_slot.hero_star_pos);
                    h_in.gold_rank = prev_slot.gold_rank;
                    h_in.gold_level = prev_slot.gold_level;
                    h_in.dark_gold_rank = prev_slot.dark_gold_rank;
                    h_in.purple_gold_rank = prev_slot.purple_gold_rank;
                    h_in.color_gold_rank = prev_slot.color_gold_rank;
                    h_in.nirvana_gold_rank = prev_slot.nirvana_gold_rank;
                    h_in.gild_gold_rank = prev_slot.gild_gold_rank;
                    h_in.iron_gold_rank = prev_slot.iron_gold_rank;
                    if h_in.wash_attrs.is_empty() {
                        h_in.wash_attrs = prev_slot.wash_attrs;
                    }
                }
            }
            squad.slots[idx] = Some(h_in);
        }
        squad
    }

    pub fn compute_squad_combat_output(
        &self,
        uid: u64,
        is_tm: bool,
    ) -> gserver_data::SquadCalcOutput {
        let input = self.build_squad_calc_input(uid, is_tm);
        gserver_data::AuthenticGameDb::global().compute_squad(&input)
    }

    pub fn total_fight_force(&self) -> u64 {
        self.compute_squad_combat_output(0, false).total_fight_force
    }

    pub fn to_all_heroes_dto(&self) -> DtoValue {
        DtoValue::Map(
            self.heroes
                .iter()
                .map(|(&hid, h)| (hid.to_string(), h.to_hero_dto()))
                .collect(),
        )
    }

    pub fn to_formation_position_info_dto(&self) -> DtoValue {
        let empty = || DtoValue::Map(BTreeMap::new());
        let zeros = |n| DtoValue::array((0..n).map(|_| DtoValue::from(0u32)));
        DtoValue::map([
            (
                "position",
                DtoValue::array(self.formation.iter().copied().map(DtoValue::from)),
            ),
            ("partner", zeros(8)),
            ("buddy", DtoValue::Array(Vec::new())),
            ("buddyLevelInfo", DtoValue::Array(Vec::new())),
            ("godanimal", zeros(6)),
            ("topanimal", zeros(6)),
            ("allHeros", self.to_all_heroes_dto()),
            ("jointSkill", empty()),
            ("arming", DtoValue::array((0..6).map(|_| empty()))),
            (
                "spirit",
                DtoValue::array((0..6).map(|_| DtoValue::array((0..6).map(|_| empty())))),
            ),
            (
                "yanWu",
                DtoValue::array((0..6).map(|_| DtoValue::array((0..4).map(|_| empty())))),
            ),
            ("brochure", empty()),
            ("soulSkill", empty()),
            ("bingfu", empty()),
            ("bingshu", empty()),
            ("jobSkill", empty()),
            ("arrCounsellor", DtoValue::Array(Vec::new())),
            ("soulStone", empty()),
            ("soulJade", empty()),
            ("soulPower", DtoValue::from(0u32)),
            ("soulJadeQi", DtoValue::from(0u32)),
        ])
    }
}

macro_rules! for_u64_currencies {
    ($m:ident) => {
        $m! {
            (prestige, "prestige", 7, true, true),
            (arena_coin, "arena_coin", 9, true, true),
            (hero_soul, "hero_soul", 15, true, true),
            (fame, "fame", 27, true, true),
            (tower_num, "tower_coin", 10, true, true),
            (business_coin, "business_coin", 16, false, true),
            (clan_contri, "guild_point", 17 | 38, true, true),
            (boss_coin, "boss_coin", 19, true, true),
            (awake_coin, "awakeArm_coin", 20, true, true),
            (rebel_coin, "rebel_coin", 23, true, true),
            (pet_coin, "pet_coin", 28, true, true),
            (world_coin, "world_team_coin", 29, true, true),
            (world_person_score, "world_person_score", 31, false, true),
            (lordwar_coin, "lordwar_coin", 32, false, true),
            (godarm_coin, "godarm_coin", 33, true, true),
            (god_animal_coin, "godanimal_coin", 34, true, true),
            (god_animal_explore_coin, "god_animal_explore_coin", 65, false, true),
            (star_soul, "star_soul", 37, true, true),
            (hero_legend_coin, "hero_legend_coin", 39, true, true),
            (brochure_coin, "brochure_coin", 46, false, true),
            (huntdeer_coin, "huntdeer_coin", 50, false, true),
            (bingfu_coin, "bingfu_coin", 53, false, true),
            (darkgold_coin, "darkgold_coin", 57, false, true),
            (classic_war_coin, "classic_war_coin", 61, false, true),
            (bingshu_coin, "bingshu_coin", 63, false, true),
            (devil_coin, "devil_coin", 64, false, true),
            (country_war_coin, "country_war_coin", 66, false, true),
            (skincoin_purple, "skincoin_purple", 67, false, true),
            (skincoin_orange, "skincoin_orange", 68, false, true),
            (skincoin_red, "skincoin_red", 69, false, true),
            (skincoin_gold, "skincoin_gold", 70, false, true),
            (skincoin_darkgold, "skincoin_darkgold", 71, false, true),
            (unify_coin, "unify_coin", 72, false, true),
            (first_ride_coin, "first_ride_coin", 77, false, true),
            (soaring_coin, "soaring_coin", 78, false, true),
            (cross_guild_coin, "cross_guild_coin", 81, false, true),
            (qushuiyan_coin, "qushuiyan_coin", 82, false, true),
            (voucher_coin, "voucher_coin", 87, false, true),
            (time_machine_voucher_coin, "time_machine_voucher_coin", 99, false, true),
            (babel_tower_coin, "babel_tower_coin", 100, false, false),
            (iron_gold_coin, "iron_gold_coin", 106, false, true),
            (tm_treasure_shop_coin, "tm_treasure_shop_coin", 201, false, true),
        }
    };
}

fn squad_calc_inputs_eq(
    a: &gserver_data::SquadCalcInput,
    b: &gserver_data::SquadCalcInput,
) -> bool {
    let gserver_data::SquadCalcInput {
        is_tm,
        slots,
        partner_htids,
        buddies,
        god_animals,
        top_animals,
        fashions,
        astrolabe_max_node,
    } = a;
    *is_tm == b.is_tm
        && *astrolabe_max_node == b.astrolabe_max_node
        && slots == &b.slots
        && partner_htids == &b.partner_htids
        && buddies == &b.buddies
        && god_animals == &b.god_animals
        && top_animals == &b.top_animals
        && fashions == &b.fashions
}

#[derive(Default)]
struct FightForceCache(std::sync::Mutex<Option<Box<(gserver_data::SquadCalcInput, u64)>>>);

impl std::fmt::Debug for FightForceCache {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str("FightForceCache(..)")
    }
}

impl Clone for FightForceCache {
    fn clone(&self) -> Self {
        let cached = self.0.lock().ok().and_then(|g| g.clone());
        Self(std::sync::Mutex::new(cached))
    }
}

impl PartialEq for FightForceCache {
    fn eq(&self, _other: &Self) -> bool {
        true
    }
}

impl Eq for FightForceCache {}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PlayerState {
    pub uid: u64,
    pub is_tm: bool,
    pub pid: String,
    pub uname: String,
    pub utid: u32,
    pub level: u32,
    pub exp: u64,
    pub vip: u32,
    pub vip_exp: u64,
    pub is_recharge: u8,
    pub gold_recharge_accum_all: u64,
    pub gold: i64,
    pub gold_bind: i64,
    pub copper: i64,
    pub execution: u32,
    pub execution_max: u32,
    pub execution_time: u64,
    pub energy: u32,
    pub energy_max: u32,
    pub energy_time: u64,
    pub prestige: u64,
    pub arena_coin: u64,
    pub hero_soul: u64,
    pub fame: u64,
    pub tower_num: u64,
    pub business_coin: u64,
    pub clan_contri: u64,
    pub boss_coin: u64,
    pub awake_coin: u64,
    pub rebel_coin: u64,
    pub pet_coin: u64,
    pub world_coin: u64,
    pub world_person_score: u64,
    pub lordwar_coin: u64,
    pub godarm_coin: u64,
    pub god_animal_coin: u64,
    pub god_animal_explore_coin: u64,
    pub star_soul: u64,
    pub hero_legend_coin: u64,
    pub legend_book_coin: u64,
    pub brochure_coin: u64,
    pub huntdeer_coin: u64,
    pub bingfu_coin: u64,
    pub darkgold_coin: u64,
    pub classic_war_coin: u64,
    pub bingshu_coin: u64,
    pub devil_coin: u64,
    pub country_war_coin: u64,
    pub skincoin_purple: u64,
    pub skincoin_orange: u64,
    pub skincoin_red: u64,
    pub skincoin_gold: u64,
    pub skincoin_darkgold: u64,
    pub unify_coin: u64,
    pub first_ride_coin: u64,
    pub soaring_coin: u64,
    pub cross_guild_coin: u64,
    pub qushuiyan_coin: u64,
    pub voucher_coin: u64,
    pub time_machine_voucher_coin: u64,
    pub babel_tower_coin: u64,
    pub iron_gold_coin: u64,
    pub tm_treasure_shop_coin: u64,
    pub dress_id: u32,
    pub title_id: u32,
    pub avatar_id: u32,
    pub quality: u32,
    pub guild_id: u64,
    pub guild_name: String,
    pub cross_guild_id: u64,
    pub cross_guild_name: String,
    pub cross_guild_level: u32,
    pub cross_guild_icon: u32,
    pub server_id: String,
    pub server_open_time: String,
    pub gm_enabled: bool,
    pub chat_ban_until: u64,
    pub online_accum_secs: u64,
    pub bag: BagState,
    pub roster: HeroRoster,
    fc_cache: FightForceCache,
}

fn tick_pool(val: &mut u32, ts: &mut u64, cap: u32, interval: u64, now_ts: u64) {
    if now_ts > *ts && *ts > 0 {
        if *val < cap {
            let ticks = (now_ts - *ts) / interval;
            if ticks > 0 {
                let next = val
                    .saturating_add(ticks.min(u32::MAX as u64) as u32)
                    .min(cap);
                *val = next;
                *ts = if next >= cap {
                    now_ts
                } else {
                    *ts + ticks * interval
                };
            }
        } else {
            *ts = now_ts;
        }
    }
}

impl PlayerState {
    pub const COPPER_CAP: i64 = 2_000_000_000;
    pub const VIP_RECHARGE_REQUIRE: [u64; 17] = [
        0, 60, 300, 1_000, 3_000, 5_000, 10_000, 20_000, 40_000, 60_000, 100_000, 150_000, 200_000,
        300_000, 500_000, 700_000, 1_000_000,
    ];

    pub fn tick_stamina_recovery(&mut self, now_ts: u64) {
        let exec_cap = self.execution_max.max(150);
        let energy_cap = self.energy_max.max(50);
        tick_pool(
            &mut self.execution,
            &mut self.execution_time,
            exec_cap,
            360,
            now_ts,
        );
        tick_pool(
            &mut self.energy,
            &mut self.energy_time,
            energy_cap,
            900,
            now_ts,
        );
    }

    pub fn vip_level_from_exp(vip_exp: u64) -> u32 {
        Self::VIP_RECHARGE_REQUIRE
            .iter()
            .enumerate()
            .take_while(|(_, &req)| vip_exp >= req)
            .last()
            .map_or(0, |(idx, _)| idx as u32)
    }

    pub fn record_recharge_nb(&mut self, nb: u64) {
        if nb == 0 {
            return;
        }
        self.gold = self
            .gold
            .saturating_add(i64::try_from(nb).unwrap_or(i64::MAX));
        self.gold_recharge_accum_all = self.gold_recharge_accum_all.saturating_add(nb);
        self.vip_exp = self.vip_exp.saturating_add(nb);
        self.vip = self.vip.max(Self::vip_level_from_exp(self.vip_exp));
        self.is_recharge = 1;
    }

    pub fn new(uid: u64, uname: impl Into<String>, utid: u32) -> Self {
        macro_rules! zero_fields {
            ($(($field:ident, $wire:literal, $pat:pat, $add:literal, $dto:literal)),+ $(,)?) => {
                Self {
                    uid,
                    is_tm: uid >= 1_000_000_000,
                    pid: format!("pid_{uid}"),
                    uname: uname.into(),
                    utid,
                    level: 1,
                    exp: 0,
                    vip: 0,
                    vip_exp: 0,
                    is_recharge: 0,
                    gold_recharge_accum_all: 0,
                    gold: 500,
                    gold_bind: 0,
                    copper: 100_000,
                    execution: 120,
                    execution_max: 120,
                    execution_time: 0,
                    energy: 30,
                    energy_max: 30,
                    energy_time: 0,
                    $($field: 0,)+
                    legend_book_coin: 0,
                    dress_id: 0,
                    title_id: 0,
                    avatar_id: utid,
                    quality: 4,
                    guild_id: 0,
                    guild_name: String::new(),
                    cross_guild_id: 0,
                    cross_guild_name: String::new(),
                    cross_guild_level: 1,
                    cross_guild_icon: 1,
                    server_id: "game2900161".to_owned(),
                    server_open_time: "20260101090000".to_owned(),
                    gm_enabled: true,
                    chat_ban_until: 0,
                    online_accum_secs: 1_800,
                    bag: BagState::new(),
                    roster: HeroRoster::new_with_protagonist(utid, 1),
                    fc_cache: FightForceCache::default(),
                }
            };
        }
        for_u64_currencies!(zero_fields)
    }

    pub fn new_tm(uid: u64, uname: impl Into<String>, utid: u32) -> Self {
        Self::new(uid, uname, utid).with_is_tm(true)
    }

    pub const fn with_is_tm(mut self, is_tm: bool) -> Self {
        self.is_tm = is_tm;
        self
    }

    pub const fn realm_key(&self) -> (u64, bool) {
        (self.uid, self.is_tm)
    }

    pub fn protagonist_hid(&self) -> u64 {
        self.roster
            .heroes
            .iter()
            .find_map(|(&hid, h)| gserver_data::is_protagonist_htid(h.htid).then_some(hid))
            .or_else(|| (self.roster.formation[0] != 0).then_some(self.roster.formation[0]))
            .unwrap_or(10_000_001)
    }

    pub fn compute_squad_combat_output(&self) -> gserver_data::SquadCalcOutput {
        self.roster
            .compute_squad_combat_output(self.uid, self.is_tm)
    }

    pub fn recompute_fight_force(&self) -> u64 {
        let input = self.roster.build_squad_calc_input(self.uid, self.is_tm);
        let fc = gserver_data::AuthenticGameDb::global()
            .compute_squad(&input)
            .total_fight_force;
        if let Ok(mut guard) = self.fc_cache.0.lock() {
            *guard = Some(Box::new((input, fc)));
        }
        fc
    }

    pub fn fight_force(&self) -> u64 {
        let input = self.roster.build_squad_calc_input(self.uid, self.is_tm);
        if let Ok(guard) = self.fc_cache.0.lock() {
            if let Some(ref cached) = *guard {
                if squad_calc_inputs_eq(&cached.0, &input) {
                    return cached.1;
                }
            }
        }
        let fc = gserver_data::AuthenticGameDb::global()
            .compute_squad(&input)
            .total_fight_force;
        if let Ok(mut guard) = self.fc_cache.0.lock() {
            *guard = Some(Box::new((input, fc)));
        }
        fc
    }

    pub fn currency_by_price_type(&self, price_type: u32) -> u64 {
        macro_rules! get_curr {
            ($(($field:ident, $wire:literal, $pat:pat, $add:literal, $dto:literal)),+ $(,)?) => {
                match price_type {
                    1 => self.copper.max(0) as u64,
                    2 => self.gold.max(0) as u64,
                    3 => self.gold_bind.max(0) as u64,
                    14 => u64::from(self.execution),
                    18 => u64::from(self.energy),
                    $($pat => self.$field,)+
                    _ => 0,
                }
            };
        }
        for_u64_currencies!(get_curr)
    }

    pub fn spend_currency_by_price_type(
        &mut self,
        price_type: u32,
        amount: u64,
    ) -> Result<Option<(&'static str, DtoValue)>, &'static str> {
        if amount == 0 {
            return Ok(None);
        }
        if self.currency_by_price_type(price_type) < amount {
            return Err(match price_type {
                1 => "not_enough_copper",
                2 => "not_enough_gold",
                9 => "not_enough_arena_coin",
                10 => "not_enough_tower_coin",
                15 => "not_enough_hero_soul",
                17 => "not_enough_clan_contri",
                20 => "not_enough_awake_coin",
                23 => "not_enough_rebel_coin",
                27 => "not_enough_fame",
                28 => "not_enough_pet_coin",
                29 => "not_enough_world_coin",
                33 => "not_enough_godarm_coin",
                34 => "not_enough_god_animal_coin",
                39 => "not_enough_hero_legend_coin",
                _ => "not_enough_currency",
            });
        }
        macro_rules! spend_curr {
            ($(($field:ident, $wire:literal, $pat:pat, $add:literal, $dto:literal)),+ $(,)?) => {
                match price_type {
                    1 => { self.copper -= amount as i64; ("copper", DtoValue::from(self.copper)) }
                    2 => { self.gold -= amount as i64; ("gold", DtoValue::from(self.gold)) }
                    3 => { self.gold_bind -= amount as i64; ("gold_bind", DtoValue::from(self.gold_bind)) }
                    14 => { self.execution = self.execution.saturating_sub(amount as u32); ("execution", DtoValue::from(self.execution)) }
                    18 => { self.energy = self.energy.saturating_sub(amount as u32); ("energy", DtoValue::from(self.energy)) }
                    $($pat => { self.$field -= amount; ($wire, DtoValue::from(self.$field)) })+
                    _ => return Err("unsupported_currency"),
                }
            };
        }
        Ok(Some(for_u64_currencies!(spend_curr)))
    }

    pub fn add_currency_by_price_type(
        &mut self,
        price_type: u32,
        amount: u64,
    ) -> Option<(&'static str, DtoValue)> {
        if amount == 0 {
            return None;
        }
        macro_rules! add_curr {
            ($(($field:ident, $wire:literal, $pat:pat, $add:literal, $dto:literal)),+ $(,)?) => {
                match price_type {
                    1 => {
                        self.copper = self.copper.saturating_add(i64::try_from(amount).unwrap_or(i64::MAX)).min(Self::COPPER_CAP);
                        Some(("copper", DtoValue::from(self.copper)))
                    }
                    2 => {
                        self.gold = self.gold.saturating_add(i64::try_from(amount).unwrap_or(i64::MAX));
                        Some(("gold", DtoValue::from(self.gold)))
                    }
                    3 => {
                        self.gold_bind = self.gold_bind.saturating_add(i64::try_from(amount).unwrap_or(i64::MAX));
                        Some(("gold_bind", DtoValue::from(self.gold_bind)))
                    }
                    14 => {
                        self.execution = self.execution.saturating_add(u32::try_from(amount).unwrap_or(u32::MAX));
                        Some(("execution", DtoValue::from(self.execution)))
                    }
                    18 => {
                        self.energy = self.energy.saturating_add(u32::try_from(amount).unwrap_or(u32::MAX));
                        Some(("energy", DtoValue::from(self.energy)))
                    }
                    $($pat if $add => {
                        self.$field = self.$field.saturating_add(amount);
                        Some(($wire, DtoValue::from(self.$field)))
                    })+
                    _ => None,
                }
            };
        }
        for_u64_currencies!(add_curr)
    }

    pub fn hero_position_map(&self) -> BTreeMap<String, DtoValue> {
        [1u32, 1, 10, 18, 26, 32]
            .iter()
            .enumerate()
            .map(|(idx, &req)| ((idx + 1).to_string(), DtoValue::from(self.level >= req)))
            .collect()
    }

    pub fn build_user_update_push(
        fields: impl IntoIterator<Item = (&'static str, DtoValue)>,
        now_ts: u64,
    ) -> PushPacket {
        PushPacket::new(push::USER_UPDATE, DtoValue::map(fields), now_ts)
    }

    pub fn to_user_dto(&self) -> DtoValue {
        let mut pairs: Vec<(&str, DtoValue)> = vec![
            ("uid", DtoValue::from(self.uid)),
            ("pid", DtoValue::from(self.pid.as_str())),
            ("uname", DtoValue::from(self.uname.as_str())),
            ("utid", DtoValue::from(self.utid)),
            ("htid", DtoValue::from(self.utid)),
            ("level", DtoValue::from(self.level)),
            ("exp", DtoValue::from(self.exp)),
            ("vip", DtoValue::from(self.vip)),
            ("vip_exp", DtoValue::from(self.vip_exp)),
            ("is_recharge", DtoValue::from(u32::from(self.is_recharge))),
            (
                "gold_recharge_accum_all",
                DtoValue::from(self.gold_recharge_accum_all),
            ),
            ("gold", DtoValue::from(self.gold)),
            ("gold_bind", DtoValue::from(self.gold_bind)),
            ("copper", DtoValue::from(self.copper)),
            ("execution", DtoValue::from(self.execution)),
            ("execution_time", DtoValue::from(self.execution_time)),
            ("energy", DtoValue::from(self.energy)),
            ("energy_time", DtoValue::from(self.energy_time)),
            ("jewel_num", DtoValue::from(self.awake_coin)),
            ("legend_book_coin", DtoValue::from(self.legend_book_coin)),
            ("pet_close", DtoValue::from(false)),
            ("godArm_close", DtoValue::from(false)),
            ("yanwu_close", DtoValue::from(false)),
            ("halidom_close", DtoValue::from(false)),
            ("fight_force", DtoValue::from(self.fight_force())),
            ("dress_id", DtoValue::from(self.dress_id)),
            ("title_id", DtoValue::from(self.title_id)),
            ("server_id", DtoValue::from(self.server_id.as_str())),
            (
                "server_open_time",
                DtoValue::from(self.server_open_time.as_str()),
            ),
            ("dress_info", DtoValue::Map(BTreeMap::new())),
            ("dress_expire", DtoValue::Map(BTreeMap::new())),
            ("va_user", DtoValue::Map(BTreeMap::new())),
        ];
        macro_rules! push_dto_curr {
            ($(($field:ident, $wire:literal, $pat:pat, $add:literal, $dto:literal)),+ $(,)?) => {
                $(if $dto { pairs.push(($wire, DtoValue::from(self.$field))); })+
            };
        }
        for_u64_currencies!(push_dto_curr);
        DtoValue::map(pairs)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn bag_category_gids_match_bagdata_lua_get_bag_type_by_gid() {
        for (cat, expected) in [
            (BagCategory::Treasure, (10_001, 20_000)),
            (BagCategory::Arm, (20_001, 30_000)),
            (BagCategory::Item, (30_001, 40_000)),
            (BagCategory::ArmFrag, (40_001, 50_000)),
            (BagCategory::HeroFrag, (50_001, 60_000)),
            (BagCategory::Awake, (60_001, 70_000)),
            (BagCategory::AwakeFrag, (70_001, 80_000)),
            (BagCategory::TreasFrag, (80_001, 90_000)),
            (BagCategory::Spirit, (90_001, 100_000)),
            (BagCategory::Pet, (100_001, 110_000)),
            (BagCategory::GodArm, (210_001, 220_000)),
            (BagCategory::GodArmFrag, (220_001, 230_000)),
            (BagCategory::HeroLegend, (410_001, 420_000)),
            (BagCategory::HeroLegendFrag, (420_001, 430_000)),
            (BagCategory::SoulStone, (650_001, 660_000)),
            (BagCategory::SoulStoneFrag, (660_001, 670_000)),
            (BagCategory::TopAnimal, (710_001, 720_000)),
            (BagCategory::TopAnimalFrag, (720_001, 730_000)),
        ] {
            assert_eq!(cat.gid_range(), expected);
        }
        for (tid, expected) in [
            (16_013, BagCategory::Item),
            (29_002, BagCategory::Item),
            (50_101, BagCategory::HeroFrag),
            (50_116, BagCategory::HeroFrag),
            (101_001, BagCategory::Arm),
            (181_001, BagCategory::Treasure),
            (400_000_001, BagCategory::TreasFrag),
            (500_401, BagCategory::GodArm),
            (3_500_401, BagCategory::GodArmFrag),
            (702_001, BagCategory::HeroLegend),
            (4_600_101, BagCategory::SoulStone),
            (4_700_110, BagCategory::SoulStoneFrag),
            (5_400_001, BagCategory::TopAnimal),
            (5_500_001, BagCategory::TopAnimalFrag),
        ] {
            assert_eq!(BagCategory::from_template_id(tid), expected);
        }
    }

    #[test]
    fn bag_update_push_emits_authentic_gid_and_empty_map_on_zero_stack() {
        let mut bag = BagState::new();
        let d1 = bag.add_item(16_013, 300, 1_700_000_000).unwrap();
        assert_eq!(BagCategory::from_gid(30_001), Some(BagCategory::Item));
        assert!(matches!(&d1[0], BagDelta::Upsert(it) if it.gid == 30_001));
        let d_frag = bag.add_item(50_101, 20, 1_700_000_000).unwrap();
        assert!(matches!(&d_frag[0], BagDelta::Upsert(it) if it.gid == 50_001));
        let d_rem = bag.consume_item(16_013, 300).unwrap();
        let pkt = BagState::build_update_push(&d_rem, 1_700_000_001).unwrap();
        assert!(pkt.ret.as_array().unwrap()[0]
            .get("30001")
            .unwrap()
            .as_map()
            .unwrap()
            .is_empty());
    }

    #[test]
    fn hero_dto_and_bench_recruitment_preserve_maintown_and_star_invariants() {
        let mut p = PlayerState::new(1001, "MainHero", 1);
        let (_, hero_push) = p.roster.recruit_hero_to_bench(102, 1, 1_700_000_000);
        assert_eq!(p.roster.formation[1..], [0, 0, 0, 0, 0]);
        let dto = hero_push.ret.get("10000002").expect("new hero dto");
        assert_eq!(
            dto.get("hero_star_level").and_then(DtoValue::as_u32),
            Some(1)
        );
        assert_eq!(dto.get("is_lock").and_then(DtoValue::as_u32), Some(0));
        assert!(dto.get("va_hero").and_then(DtoValue::as_map).is_some());

        p.tower_num = 5_000;
        p.awake_coin = 2_000;
        p.godarm_coin = 800;
        let (_, val) = p.spend_currency_by_price_type(10, 1_200).unwrap().unwrap();
        assert_eq!(val.as_u64(), Some(3_800));
        let user_dto = p.to_user_dto();
        assert_eq!(
            user_dto.get("tower_coin").and_then(DtoValue::as_u64),
            Some(3_800)
        );
        assert_eq!(
            user_dto.get("awakeArm_coin").and_then(DtoValue::as_u64),
            Some(2_000)
        );
        assert_eq!(
            user_dto.get("godarm_coin").and_then(DtoValue::as_u64),
            Some(800)
        );
    }

    #[test]
    fn fight_force_cache_hits_invalidates_on_mutation_and_preserves_partial_eq() {
        let mut p1 = PlayerState::new(5001, "CacheHero", 1);
        let p2 = p1.clone();
        assert_eq!(p1, p2);

        let fc0 = p1.fight_force();
        assert!(fc0 > 0);
        // p1 now has populated fc_cache while p2 has empty fc_cache; PartialEq must remain true
        assert_eq!(p1, p2);
        assert_eq!(p1.fight_force(), fc0);

        let main_hid = p1.protagonist_hid();
        p1.roster.heroes.get_mut(&main_hid).unwrap().level = 50;
        p1.roster
            .heroes
            .get_mut(&main_hid)
            .unwrap()
            .recalculate_stats();
        let fc1 = p1.fight_force();
        assert!(fc1 > fc0);
        assert_eq!(p1.fight_force(), p1.recompute_fight_force());

        let (_, _) = p1.roster.recruit_hero(201, 50, 1_700_000_000);
        let fc2 = p1.fight_force();
        assert!(fc2 > fc1);
        assert_eq!(fc2, p1.recompute_fight_force());
    }

    #[test]
    fn bag_can_fit_items_and_category_range_consume_cover_stackable_and_nonstackable() {
        let mut bag = BagState::new();
        bag.grid_max.insert(BagCategory::Item, 2);
        bag.grid_max.insert(BagCategory::Arm, 2);

        assert!(bag.can_fit_items([(16_011, 5), (16_011, 3), (16_012, 1)]));
        assert!(!bag.can_fit_items([(16_011, 1), (16_012, 1), (16_013, 1)]));
        assert!(bag.can_fit_items([(101_001, 2)]));
        assert!(!bag.can_fit_items([(101_001, 3)]));

        bag.add_item(16_011, 10, 1_700_000_000).unwrap();
        bag.add_item(16_012, 5, 1_700_000_000).unwrap();
        assert!(!bag.can_fit_item(16_013, 1));
        assert!(bag.can_fit_items_after_consuming(Some((16_011, 10)), [(16_013, 1)]));
        assert!(!bag.can_fit_items_after_consuming(Some((16_011, 9)), [(16_013, 1)]));

        assert_eq!(bag.count_by_tid(16_011), 10);
        bag.consume_item(16_011, 4).unwrap();
        assert_eq!(bag.count_by_tid(16_011), 6);
        bag.consume_item(16_011, 6).unwrap();
        assert_eq!(bag.count_by_tid(16_011), 0);
        assert!(bag.can_fit_item(16_013, 1));
    }
}
