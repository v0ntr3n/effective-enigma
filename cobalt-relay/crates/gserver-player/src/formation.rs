use std::collections::BTreeMap;

use crate::bag::{classify_template_id, BagItem, ItemClass};
use crate::error::{PlayerError, Result};
use crate::json::{jobj, JsonObjReader, JsonValue};
use crate::models::{HeroInstance, PlayerProfile};

pub const DEFAULT_SQUAD_TO_GRID: [u8; 6] = [3, 6, 9, 2, 5, 8];
pub const VALID_BATTLE_GRID_CELLS: [u8; 6] = [2, 3, 5, 6, 8, 9];

#[inline]
pub const fn is_valid_battle_grid_cell(cell: u8) -> bool {
    matches!(cell, 2 | 3 | 5 | 6 | 8 | 9)
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum EquipSlotType {
    Weapon = 1,
    Helmet = 2,
    Armor = 3,
    Belt = 4,
    AttackTreasure = 5,
    DefenseTreasure = 6,
    Awake = 7,
    Pet = 8,
    GodArm = 9,
}

impl EquipSlotType {
    pub fn from_u8(slot: u8) -> Result<Self> {
        Ok(match slot {
            1 => Self::Weapon,
            2 => Self::Helmet,
            3 => Self::Armor,
            4 => Self::Belt,
            5 => Self::AttackTreasure,
            6 => Self::DefenseTreasure,
            7 => Self::Awake,
            8 => Self::Pet,
            9 => Self::GodArm,
            _ => {
                return Err(PlayerError::InvalidFormationSlot(format!(
                    "equipment slot type must be in 1..=9, got {slot}"
                )))
            }
        })
    }

    pub fn validate_item(self, item_template_id: u32) -> Result<()> {
        let (class, _) = classify_template_id(item_template_id)?;
        let expected = match self {
            Self::Weapon | Self::Helmet | Self::Armor | Self::Belt => ItemClass::Arm,
            Self::AttackTreasure | Self::DefenseTreasure => ItemClass::Treasure,
            Self::Awake => ItemClass::Awake,
            Self::Pet => ItemClass::Pet,
            Self::GodArm => ItemClass::GodArm,
        };
        if class != expected {
            return Err(PlayerError::EquipTypeMismatch {
                slot_type: self as u8,
                item_template_id,
            });
        }
        Ok(())
    }
}

#[derive(Clone, Debug, Default, PartialEq)]
pub struct FormationBookState {
    pub cur_use: u32,
    pub lv_info: BTreeMap<u32, u32>,
    pub reset_num: u32,
}

impl FormationBookState {
    pub fn to_json(&self) -> JsonValue {
        jobj! {
            "cur_use" => self.cur_use,
            "lv_info" => JsonValue::Object(self.lv_info.iter().map(|(k, v)| (k.to_string(), JsonValue::from(*v))).collect()),
            "reset_num" => self.reset_num,
        }
    }

    pub fn from_json(val: &JsonValue) -> Result<Self> {
        let r = JsonObjReader::new(val, "FormationBookState")?;
        let mut lv_info = BTreeMap::new();
        if let Some(lv) = r.opt_obj("lv_info")? {
            for (k, v) in lv {
                let id: u32 = k
                    .parse()
                    .map_err(|_| PlayerError::Json("invalid formationBook lv_info key".into()))?;
                lv_info.insert(
                    id,
                    v.as_u64().and_then(|n| u32::try_from(n).ok()).unwrap_or(0),
                );
            }
        }
        Ok(Self {
            cur_use: r.opt_u32("cur_use", 0)?,
            lv_info,
            reset_num: r.opt_u32("reset_num", 0)?,
        })
    }
}

#[derive(Clone, Debug, PartialEq)]
pub struct FormationState {
    pub position: BTreeMap<u8, u64>,
    pub grid_formation: BTreeMap<u8, u64>,
    pub partner: BTreeMap<u8, u64>,
    pub buddy: BTreeMap<u8, u64>,
    pub buddy_level_info: BTreeMap<u8, u32>,
    pub arming: BTreeMap<u8, BTreeMap<u8, BagItem>>,
    pub spirit: BTreeMap<u8, BTreeMap<u8, BagItem>>,
    pub yan_wu: BTreeMap<u8, BTreeMap<u8, BagItem>>,
    pub brochure: BTreeMap<u8, BTreeMap<u8, BagItem>>,
    pub soul_skill: BTreeMap<u8, BTreeMap<u8, BagItem>>,
    pub soul_stone: BTreeMap<u8, BagItem>,
    pub soul_jade: BTreeMap<u8, BagItem>,
    pub counsellor: BTreeMap<u8, BagItem>,
    pub counsellor_equips: BTreeMap<u8, BTreeMap<u8, BagItem>>,
    pub bingfu: BTreeMap<u8, u32>,
    pub bingshu: BTreeMap<u8, u32>,
    pub godanimal: BTreeMap<u8, Option<BagItem>>,
    pub topanimal: BTreeMap<u8, Option<BagItem>>,
    pub protection: BTreeMap<u8, Option<BagItem>>,
    pub attr_skins: BTreeMap<u8, u32>,
    pub joint_skill: Vec<u32>,
    pub attr_extra: BTreeMap<u32, i64>,
    pub more_power_open_count: u32,
    pub formation_book: FormationBookState,
    pub soul_power: u32,
    pub soul_jade_qi: u32,
}

impl Default for FormationState {
    fn default() -> Self {
        Self::new()
    }
}

fn empty_6_submaps() -> BTreeMap<u8, BTreeMap<u8, BagItem>> {
    (1..=6).map(|pos| (pos, BTreeMap::new())).collect()
}

fn map_to_obj<K: ToString, V: Copy + Into<JsonValue>>(m: &BTreeMap<K, V>) -> JsonValue {
    JsonValue::Object(m.iter().map(|(k, &v)| (k.to_string(), v.into())).collect())
}

impl FormationState {
    pub fn new() -> Self {
        Self {
            position: BTreeMap::new(),
            grid_formation: BTreeMap::new(),
            partner: BTreeMap::from([(1, 0)]),
            buddy: BTreeMap::new(),
            buddy_level_info: BTreeMap::new(),
            arming: empty_6_submaps(),
            spirit: empty_6_submaps(),
            yan_wu: empty_6_submaps(),
            brochure: empty_6_submaps(),
            soul_skill: empty_6_submaps(),
            soul_stone: BTreeMap::new(),
            soul_jade: BTreeMap::new(),
            counsellor: BTreeMap::new(),
            counsellor_equips: BTreeMap::new(),
            bingfu: BTreeMap::new(),
            bingshu: BTreeMap::new(),
            godanimal: BTreeMap::new(),
            topanimal: BTreeMap::new(),
            protection: BTreeMap::new(),
            attr_skins: BTreeMap::new(),
            joint_skill: Vec::new(),
            attr_extra: BTreeMap::new(),
            more_power_open_count: 0,
            formation_book: FormationBookState::default(),
            soul_power: 0,
            soul_jade_qi: 0,
        }
    }

    pub fn with_protagonist(protagonist_hid: u64) -> Self {
        let mut f = Self::new();
        f.position.insert(1, protagonist_hid);
        f.grid_formation
            .insert(DEFAULT_SQUAD_TO_GRID[0], protagonist_hid);
        f
    }

    pub fn is_hero_deployed(&self, hid: u64) -> bool {
        hid != 0
            && [
                self.position.values().any(|&h| h == hid),
                self.partner.values().any(|&h| h == hid),
                self.buddy.values().any(|&h| h == hid),
            ]
            .into_iter()
            .any(|x| x)
    }

    /// Iterates across all 10 equipped-item maps (`arming`, `spirit`, `yan_wu`, `brochure`,
    /// `soul_skill`, `soul_stone`, `soul_jade`, `godanimal`, `topanimal`, `protection`).
    pub fn iter_equipped_items(&self) -> impl Iterator<Item = &BagItem> {
        [
            &self.arming,
            &self.spirit,
            &self.yan_wu,
            &self.brochure,
            &self.soul_skill,
        ]
        .into_iter()
        .flat_map(|outer| outer.values().flat_map(|m| m.values()))
        .chain(self.soul_stone.values())
        .chain(self.soul_jade.values())
        .chain(self.counsellor.values())
        .chain(
            self.counsellor_equips
                .values()
                .flat_map(|m| m.values()),
        )
        .chain(
            [&self.godanimal, &self.topanimal, &self.protection]
                .into_iter()
                .flat_map(|m| m.values().flatten()),
        )
    }

    /// Mutable iterator across all equipped-item maps.
    pub fn iter_equipped_items_mut(&mut self) -> impl Iterator<Item = &mut BagItem> {
        [
            &mut self.arming,
            &mut self.spirit,
            &mut self.yan_wu,
            &mut self.brochure,
            &mut self.soul_skill,
        ]
        .into_iter()
        .flat_map(|outer| outer.values_mut().flat_map(|m| m.values_mut()))
        .chain(self.soul_stone.values_mut())
        .chain(self.soul_jade.values_mut())
        .chain(self.counsellor.values_mut())
        .chain(
            self.counsellor_equips
                .values_mut()
                .flat_map(|m| m.values_mut()),
        )
        .chain(
            [
                &mut self.godanimal,
                &mut self.topanimal,
                &mut self.protection,
            ]
            .into_iter()
            .flat_map(|m| m.values_mut().flatten()),
        )
    }

    fn serialize_counsellors(&self) -> JsonValue {
        let mut out = BTreeMap::new();
        for (&pos, c_item) in &self.counsellor {
            let mut item_copy = c_item.clone();
            let mut eq_map = BTreeMap::new();
            if let Some(equips) = self.counsellor_equips.get(&pos) {
                for (&slot, eq) in equips {
                    eq_map.insert(slot.to_string(), eq.to_wire_json());
                }
            }
            item_copy
                .va_item_text
                .insert("counsellor_equip_items".into(), JsonValue::Object(eq_map));
            out.insert(pos.to_string(), item_copy.to_wire_json());
        }
        JsonValue::Object(out)
    }

    pub fn is_item_equipped(&self, item_id: u64) -> bool {
        item_id != 0 && self.iter_equipped_items().any(|it| it.item_id == item_id)
    }

    pub fn squad_slot_of(&self, hid: u64) -> Option<u8> {
        self.position
            .iter()
            .find_map(|(&slot, &h)| (h == hid).then_some(slot))
    }

    pub fn update_partner_slot_and_recalc(
        profile: &mut PlayerProfile,
        slot: u8,
        hid: u64,
    ) -> Option<u64> {
        let prev = profile.formation.partner.insert(slot, hid);
        profile.recalculate_fight_force();
        prev
    }

    pub fn clear_partner_slots_and_recalc(profile: &mut PlayerProfile, slots: &[u8]) -> Vec<u64> {
        let mut removed = Vec::new();
        for &s in slots {
            if let Some(val) = profile
                .formation
                .partner
                .get_mut(&s)
                .filter(|&&mut v| v > 0)
            {
                removed.push(*val);
                *val = 0;
            }
        }
        profile.recalculate_fight_force();
        removed
    }

    pub fn update_buddy_slot_and_recalc(
        profile: &mut PlayerProfile,
        slot: u8,
        hid: u64,
    ) -> Option<u64> {
        if hid > 0 {
            profile.formation.buddy_level_info.entry(slot).or_insert(1);
        }
        let prev = profile.formation.buddy.insert(slot, hid);
        profile.recalculate_fight_force();
        prev
    }

    pub fn sync_grid_with_squad(&mut self) {
        let active_hids: Vec<u64> = self.position.values().copied().collect();
        let mut seen = Vec::with_capacity(6);
        self.grid_formation.retain(|&cell, hid| {
            is_valid_battle_grid_cell(cell)
                && active_hids.contains(hid)
                && if seen.contains(hid) {
                    false
                } else {
                    seen.push(*hid);
                    true
                }
        });

        for (&slot, &hid) in &self.position {
            if hid == 0 || self.grid_formation.values().any(|&h| h == hid) {
                continue;
            }
            let pref = DEFAULT_SQUAD_TO_GRID
                .get(usize::from(slot.saturating_sub(1)))
                .copied()
                .unwrap_or(3);
            if is_valid_battle_grid_cell(pref) && !self.grid_formation.contains_key(&pref) {
                self.grid_formation.insert(pref, hid);
            } else if let Some(g) = DEFAULT_SQUAD_TO_GRID
                .into_iter()
                .find(|g| !self.grid_formation.contains_key(g))
            {
                self.grid_formation.insert(g, hid);
            }
        }
    }

    pub fn to_vnsg2_formation_get(&self) -> JsonValue {
        let f_map = self
            .grid_formation
            .iter()
            .filter(|(&g, &h)| h > 0 && is_valid_battle_grid_cell(g))
            .map(|(g, &h)| (g.to_string(), JsonValue::from(h)))
            .collect();
        jobj! { "formation" => JsonValue::Object(f_map) }
    }

    fn build_subslot_dict(map_opt: Option<&BTreeMap<u8, BagItem>>, min_slots: u8) -> JsonValue {
        let max_slot = map_opt
            .and_then(|m| m.keys().copied().max())
            .unwrap_or(min_slots)
            .max(min_slots);
        JsonValue::Object(
            (1..=max_slot)
                .map(|sub| {
                    let val = map_opt
                        .and_then(|m| m.get(&sub))
                        .map_or_else(JsonValue::empty_object, BagItem::to_wire_json);
                    (sub.to_string(), val)
                })
                .collect(),
        )
    }

    fn serialize_animal_map(
        map: &BTreeMap<u8, Option<BagItem>>,
        include_empty_zero: bool,
    ) -> JsonValue {
        let mut out = BTreeMap::new();
        for (&slot, entry) in map {
            match entry {
                Some(item) => {
                    out.insert(slot.to_string(), item.to_wire_json());
                }
                None if include_empty_zero => {
                    out.insert(slot.to_string(), JsonValue::from(0u32));
                }
                None => {}
            }
        }
        JsonValue::Object(out)
    }

    fn serialize_support_map(
        map: &BTreeMap<u8, u64>,
        max_slot: u8,
        heroes: &BTreeMap<u64, HeroInstance>,
    ) -> (JsonValue, Vec<JsonValue>) {
        let (mut obj, mut arr) = (BTreeMap::new(), Vec::new());
        for (&slot, &hid) in map {
            if (1..=max_slot).contains(&slot) {
                let valid = if hid > 0 && heroes.contains_key(&hid) {
                    hid
                } else {
                    0
                };
                obj.insert(slot.to_string(), JsonValue::from(valid));
                arr.push(JsonValue::from(valid));
            }
        }
        (JsonValue::Object(obj), arr)
    }

    pub fn to_vnsg2_position_info(&self, heroes: &BTreeMap<u64, HeroInstance>) -> JsonValue {
        let (mut pos_obj, mut classic_squad) = (BTreeMap::new(), Vec::with_capacity(6));
        for slot in 1..=6u8 {
            if let Some(&hid) = self
                .position
                .get(&slot)
                .filter(|&&h| h > 0 && heroes.contains_key(&h))
            {
                pos_obj.insert(slot.to_string(), JsonValue::from(hid));
                classic_squad.push(JsonValue::from(hid));
            } else {
                classic_squad.push(JsonValue::from(0u64));
            }
        }
        let (partner_val, arr_little_friend) =
            Self::serialize_support_map(&self.partner, 12, heroes);
        let (buddy_val, _) = Self::serialize_support_map(&self.buddy, 8, heroes);

        let mut buddy_lv_obj = BTreeMap::new();
        for slot in 1..=8u8 {
            if let Some(&lv) = self.buddy_level_info.get(&slot) {
                buddy_lv_obj.insert(slot.to_string(), JsonValue::from(lv));
            } else if self.buddy.contains_key(&slot) {
                buddy_lv_obj.insert(slot.to_string(), JsonValue::from(0u32));
            }
        }

        let (mut arming_arr, mut spirit_arr, mut yan_wu_arr, mut brochure_arr, mut soul_skill_arr) = (
            Vec::with_capacity(6),
            Vec::with_capacity(6),
            Vec::with_capacity(6),
            Vec::with_capacity(6),
            Vec::with_capacity(6),
        );
        let (mut soul_stone_obj, mut soul_jade_obj) = (BTreeMap::new(), BTreeMap::new());

        for slot in 1..=6u8 {
            let slot_arm = self
                .arming
                .get(&slot)
                .map(|m| {
                    m.iter()
                        .filter(|(&k, _)| (1..=9).contains(&k))
                        .map(|(k, it)| (k.to_string(), it.to_wire_json()))
                        .collect()
                })
                .unwrap_or_default();
            arming_arr.push(JsonValue::Object(slot_arm));
            spirit_arr.push(Self::build_subslot_dict(self.spirit.get(&slot), 6));
            yan_wu_arr.push(Self::build_subslot_dict(self.yan_wu.get(&slot), 4));
            brochure_arr.push(Self::build_subslot_dict(self.brochure.get(&slot), 6));
            soul_skill_arr.push(Self::build_subslot_dict(self.soul_skill.get(&slot), 6));
            soul_stone_obj.insert(
                slot.to_string(),
                self.soul_stone
                    .get(&slot)
                    .map_or_else(JsonValue::empty_object, BagItem::to_wire_json),
            );
            soul_jade_obj.insert(
                slot.to_string(),
                self.soul_jade
                    .get(&slot)
                    .map_or_else(JsonValue::empty_object, BagItem::to_wire_json),
            );
        }

        let bounded_u32 = |m: &BTreeMap<u8, u32>| {
            JsonValue::Object(
                m.iter()
                    .filter(|(&p, _)| (1..=6).contains(&p))
                    .map(|(p, &t)| (p.to_string(), JsonValue::from(t)))
                    .collect(),
            )
        };
        let attr_skins_obj = self
            .attr_skins
            .iter()
            .filter(|(&p, &s)| (1..=6).contains(&p) && s > 0)
            .map(|(p, &s)| (p.to_string(), jobj! { "skin_id" => s }))
            .collect();

        jobj! {
            "position" => JsonValue::Object(pos_obj),
            "partner" => partner_val,
            "buddy" => buddy_val,
            "buddyLevelInfo" => JsonValue::Object(buddy_lv_obj),
            "arming" => JsonValue::Array(arming_arr),
            "spirit" => JsonValue::Array(spirit_arr),
            "yanWu" => JsonValue::Array(yan_wu_arr),
            "brochure" => JsonValue::Array(brochure_arr),
            "soulSkill" => JsonValue::Array(soul_skill_arr),
            "soulStone" => JsonValue::Object(soul_stone_obj),
            "soulJade" => JsonValue::Object(soul_jade_obj),
            "allHeros" => JsonValue::Object(heroes.iter().map(|(hid, h)| (hid.to_string(), h.to_vnsg2_hero_info())).collect()),
            "bingfu" => bounded_u32(&self.bingfu),
            "bingshu" => bounded_u32(&self.bingshu),
            "jobSkill" => JsonValue::empty_object(),
            "arrCounsellor" => self.serialize_counsellors(),
            "attrSkins" => JsonValue::Object(attr_skins_obj),
            "godanimal" => Self::serialize_animal_map(&self.godanimal, true),
            "topanimal" => Self::serialize_animal_map(&self.topanimal, true),
            "protection" => Self::serialize_animal_map(&self.protection, true),
            "jointSkill" => JsonValue::Array(self.joint_skill.iter().map(|&id| JsonValue::from(id)).collect()),
            "morePowerOpenCount" => self.more_power_open_count,
            "formationBook" => self.formation_book.to_json(),
            "soulPower" => self.soul_power,
            "soulPowerGift" => JsonValue::empty_object(),
            "soulJadeQi" => self.soul_jade_qi,
            "soulJadeQiGift" => JsonValue::empty_object(),
            "squad" => JsonValue::Array(classic_squad),
            "arrLittleFriend" => JsonValue::Array(arr_little_friend),
            "attrExtra" => map_to_obj(&self.attr_extra),
        }
    }

    /// Builds a fully hydrated `bag.bagInfo` projection containing every item currently equipped
    /// on this formation across all 10 equipment maps (`arming`, `spirit`, `yan_wu`, `brochure`,
    /// `soul_skill`, `soul_stone`, `soul_jade`, `godanimal`, `topanimal`, `protection`) and all
    /// VNSG2 & classic sub-table aliases.
    pub fn build_other_equipped_bag_info(&self) -> JsonValue {
        let mut root = BTreeMap::new();
        let mut next_synthetic_gid: BTreeMap<&'static str, u32> = BTreeMap::new();
        let mut push_equipped = |item: &BagItem| {
            let Ok((_, bt)) = crate::bag::classify_template_id(item.item_template_id) else {
                return;
            };
            let key = bt.vnsg2_key();
            let gid_counter = next_synthetic_gid
                .entry(key)
                .or_insert_with(|| bt.grid_start());
            let gid = if item.gid >= bt.grid_start() && item.gid <= bt.grid_end() {
                item.gid
            } else {
                let g = *gid_counter;
                *gid_counter = gid_counter.saturating_add(1);
                g
            };
            let mut cloned = item.clone();
            cloned.gid = gid;
            if let Some(JsonValue::Object(sub)) = root.get_mut(key) {
                sub.insert(gid.to_string(), cloned.to_wire_json());
            } else {
                root.insert(
                    key.into(),
                    JsonValue::Object(BTreeMap::from([(gid.to_string(), cloned.to_wire_json())])),
                );
            }
        };

        for item in self.iter_equipped_items() {
            push_equipped(item);
        }

        crate::bag::InventoryState::hydrate_bag_info_subtables(&mut root);
        JsonValue::Object(root)
    }

    pub fn to_vnsg2_other_position_info(&self, profile: &PlayerProfile) -> JsonValue {
        let mut user_map = BTreeMap::from([
            ("uid".into(), JsonValue::from(profile.uid)),
            ("pid".into(), JsonValue::from(profile.pid.clone())),
            ("server_id".into(), JsonValue::from(profile.server_id)),
            ("uname".into(), JsonValue::from(profile.uname.clone())),
            ("utid".into(), JsonValue::from(profile.utid)),
            ("level".into(), JsonValue::from(profile.level)),
            ("vip".into(), JsonValue::from(profile.vip)),
            ("avatar_id".into(), JsonValue::from(profile.avatar_id)),
            ("fc".into(), JsonValue::from(profile.fc)),
            ("fight_force".into(), JsonValue::from(profile.fc)),
            ("guild_id".into(), JsonValue::from(profile.guild_id)),
        ]);
        // Only emit `dress_id` inside `userInfo` when `> 0`: in Lua, `0` is truthy so
        // `if self.userInfo.dress_id` would index `fashionReader:getRowById(0)` -> `nil` crash!
        if profile.dress_id > 0 {
            user_map.insert("dress_id".into(), JsonValue::from(profile.dress_id));
        }
        let user_entry = JsonValue::Object(user_map);

        let mut pos_obj = BTreeMap::new();
        let mut classic_squad = Vec::with_capacity(6);
        for s in 1..=6u8 {
            let hid = self
                .position
                .get(&s)
                .copied()
                .filter(|&h| h > 0 && profile.heroes.contains_key(&h))
                .unwrap_or(0);
            classic_squad.push(JsonValue::from(hid));
            if hid > 0 {
                pos_obj.insert(s.to_string(), JsonValue::from(hid));
            }
        }
        let (partner_val, arr_little_friend) =
            Self::serialize_support_map(&self.partner, 12, &profile.heroes);
        let (buddy_val, _) = Self::serialize_support_map(&self.buddy, 8, &profile.heroes);

        let squad_stats = profile.compute_squad_combat_stats();
        let mut all_heros = BTreeMap::new();
        let mut arr_hero = BTreeMap::new();
        let mut pill_overview = BTreeMap::new();
        for (&hid, hero) in &profile.heroes {
            let mut h_val = hero.to_vnsg2_hero_info();
            let slot = self.squad_slot_of(hid);
            if let JsonValue::Object(ref mut hm) = h_val {
                let (normal_sk, rage_sk) = hero.battle_skill_ids();
                let mut arr_skill = BTreeMap::new();
                for sk in [normal_sk, rage_sk] {
                    if sk > 0 {
                        arr_skill.insert(sk.to_string(), JsonValue::from(1u32));
                    }
                }
                hm.insert("arrSkill".into(), JsonValue::Object(arr_skill));
                let fallback_st;
                let st = if let Some(slot_st) = profile
                    .formation
                    .squad_slot_of(hid)
                    .and_then(|s| squad_stats.slot_stats.get(usize::from(s - 1)))
                    .and_then(Option::as_ref)
                {
                    slot_st
                } else {
                    fallback_st = profile.compute_undeployed_hero_combat_stats(hero);
                    &fallback_st
                };
                hm.insert("hero_fight_force".into(), JsonValue::from(st.fight_force));
                hm.insert(
                    "heroAttr".into(),
                    jobj! {
                        "hpBase" => st.max_hp,
                        "meleeDefBase" => st.pdef,
                        "magicDefBase" => st.mdef,
                        "generalAtkBase" => st.effective_atk,
                        "physicalAtkBase" => st.effective_atk,
                        "magicAtkBase" => st.effective_atk,
                    },
                );
                let equip_obj = slot
                    .and_then(|s| self.arming.get(&s))
                    .map(|m| {
                        m.iter()
                            .map(|(k, it)| (k.to_string(), it.to_wire_json()))
                            .collect()
                    })
                    .unwrap_or_default();
                hm.insert("equip".into(), JsonValue::Object(equip_obj));
                hm.insert(
                    "spirit".into(),
                    Self::build_subslot_dict(slot.and_then(|s| self.spirit.get(&s)), 6),
                );
                hm.insert(
                    "yanWu".into(),
                    Self::build_subslot_dict(slot.and_then(|s| self.yan_wu.get(&s)), 4),
                );
                hm.insert(
                    "brochure".into(),
                    Self::build_subslot_dict(slot.and_then(|s| self.brochure.get(&s)), 6),
                );
            }
            if let Some(s) = slot {
                arr_hero.insert(s.to_string(), h_val.clone());
                pill_overview.insert(hid.to_string(), hero.to_vnsg2_pill_summary());
            } else if hero.hero_pill_rank > 0
                || hero.hero_pill_level > 0
                || !hero.va_inlay.is_empty()
            {
                pill_overview.insert(hid.to_string(), hero.to_vnsg2_pill_summary());
            }
            all_heros.insert(hid.to_string(), h_val);
        }

        let single_slots = |m: &BTreeMap<u8, BagItem>| {
            JsonValue::Object(
                (1..=6u8)
                    .map(|s| {
                        (
                            s.to_string(),
                            m.get(&s)
                                .map_or_else(JsonValue::empty_object, BagItem::to_wire_json),
                        )
                    })
                    .collect(),
            )
        };
        let bingfu_obj: BTreeMap<String, JsonValue> = self
            .bingfu
            .iter()
            .filter(|(_, &tid)| tid > 0)
            .map(|(pos, &tid)| (pos.to_string(), jobj! { "tid" => tid, "star" => 0u32 }))
            .collect();
        let bingshu_obj: BTreeMap<String, JsonValue> = self
            .bingshu
            .iter()
            .filter(|(_, &tid)| tid > 0)
            .map(|(pos, &tid)| (pos.to_string(), jobj! { "tid" => tid, "star" => 0u32 }))
            .collect();

        jobj! {
            "userInfo" => JsonValue::Object(BTreeMap::from([(profile.uid.to_string(), user_entry)])),
            "uid" => profile.uid,
            "uname" => profile.uname.clone(),
            "utid" => profile.utid,
            "level" => profile.level,
            "vip" => profile.vip,
            "dress_id" => profile.dress_id,
            "fc" => profile.fc,
            "fight_force" => profile.fc,
            "position" => JsonValue::Object(pos_obj),
            "squad" => JsonValue::Array(classic_squad),
            "arrHero" => JsonValue::Object(arr_hero),
            "partner" => partner_val.clone(),
            "littleFriend" => partner_val,
            "arrLittleFriend" => JsonValue::Array(arr_little_friend),
            "buddy" => buddy_val,
            "attrExtra" => map_to_obj(&self.attr_extra),
            "pill" => JsonValue::Object(pill_overview),
            "bagInfo" => self.build_other_equipped_bag_info(),
            "godanimal" => Self::serialize_animal_map(&self.godanimal, false),
            "topanimal" => Self::serialize_animal_map(&self.topanimal, false),
            "allHeros" => JsonValue::Object(all_heros),
            "soulStone" => single_slots(&self.soul_stone),
            "soulJade" => single_slots(&self.soul_jade),
            "bingfu" => JsonValue::Object(bingfu_obj),
            "bingshu" => JsonValue::Object(bingshu_obj),
            "jobSkill" => JsonValue::empty_object(),
            "arrCounsellor" => self.serialize_counsellors(),
            "morePowerOpenCount" => self.more_power_open_count,
            "morale" => 0u32,
            "job" => jobj! { "level" => 0u32, "name" => "" },
        }
    }

    pub fn to_storage_json(&self) -> JsonValue {
        let nested = |outer: &BTreeMap<u8, BTreeMap<u8, BagItem>>| {
            JsonValue::Object(
                outer
                    .iter()
                    .filter(|(_, sub)| !sub.is_empty())
                    .map(|(pos, sub)| {
                        (
                            pos.to_string(),
                            JsonValue::Object(
                                sub.iter()
                                    .map(|(k, it)| (k.to_string(), it.to_wire_json()))
                                    .collect(),
                            ),
                        )
                    })
                    .collect(),
            )
        };
        let single = |m: &BTreeMap<u8, BagItem>| {
            JsonValue::Object(
                m.iter()
                    .map(|(pos, it)| (pos.to_string(), it.to_wire_json()))
                    .collect(),
            )
        };
        jobj! {
            "position" => map_to_obj(&self.position),
            "grid_formation" => map_to_obj(&self.grid_formation),
            "partner" => map_to_obj(&self.partner),
            "buddy" => map_to_obj(&self.buddy),
            "buddy_level_info" => map_to_obj(&self.buddy_level_info),
            "arming" => nested(&self.arming),
            "spirit" => nested(&self.spirit),
            "yan_wu" => nested(&self.yan_wu),
            "brochure" => nested(&self.brochure),
            "soul_skill" => nested(&self.soul_skill),
            "soul_stone" => single(&self.soul_stone),
            "soul_jade" => single(&self.soul_jade),
            "counsellor" => single(&self.counsellor),
            "counsellor_equips" => nested(&self.counsellor_equips),
            "bingfu" => map_to_obj(&self.bingfu),
            "bingshu" => map_to_obj(&self.bingshu),
            "attr_skins" => map_to_obj(&self.attr_skins),
            "godanimal" => Self::serialize_animal_map(&self.godanimal, true),
            "topanimal" => Self::serialize_animal_map(&self.topanimal, true),
            "protection" => Self::serialize_animal_map(&self.protection, true),
            "joint_skill" => JsonValue::Array(self.joint_skill.iter().map(|&v| JsonValue::from(v)).collect()),
            "attr_extra" => map_to_obj(&self.attr_extra),
            "more_power_open_count" => self.more_power_open_count,
            "formation_book" => self.formation_book.to_json(),
            "soul_power" => self.soul_power,
            "soul_jade_qi" => self.soul_jade_qi,
        }
    }

    pub fn from_storage_json(val: &JsonValue) -> Result<Self> {
        let mut state = Self::new();
        state.partner.clear();
        let r = JsonObjReader::new(val, "FormationState")?;

        let read_u8_u64 = |opt: Option<&BTreeMap<String, JsonValue>>| -> Result<BTreeMap<u8, u64>> {
            let mut out = BTreeMap::new();
            for (k, v) in opt.into_iter().flatten() {
                let slot: u8 = k
                    .parse()
                    .map_err(|_| PlayerError::Json(format!("invalid slot key '{k}'")))?;
                out.insert(
                    slot,
                    v.as_u64()
                        .ok_or_else(|| PlayerError::Json("invalid u64 in formation map".into()))?,
                );
            }
            Ok(out)
        };
        let read_u8_u32 = |opt: Option<&BTreeMap<String, JsonValue>>| -> Result<BTreeMap<u8, u32>> {
            let mut out = BTreeMap::new();
            for (k, v) in opt.into_iter().flatten() {
                let slot: u8 = k
                    .parse()
                    .map_err(|_| PlayerError::Json(format!("invalid slot key '{k}'")))?;
                let id = v
                    .as_u64()
                    .and_then(|n| u32::try_from(n).ok())
                    .ok_or_else(|| PlayerError::Json("invalid u32 in formation map".into()))?;
                out.insert(slot, id);
            }
            Ok(out)
        };
        let read_nested = |opt: Option<&BTreeMap<String, JsonValue>>,
                           target: &mut BTreeMap<u8, BTreeMap<u8, BagItem>>|
         -> Result<()> {
            for (pos_str, slot_val) in opt.into_iter().flatten() {
                let pos: u8 = pos_str
                    .parse()
                    .map_err(|_| PlayerError::Json("invalid nested slot pos".into()))?;
                let slot_map = slot_val
                    .as_object()
                    .ok_or_else(|| PlayerError::Json("nested equip slot must be object".into()))?;
                let dest = target.entry(pos).or_default();
                for (sub_str, item_val) in slot_map {
                    let sub: u8 = sub_str
                        .parse()
                        .map_err(|_| PlayerError::Json("invalid nested sub-slot".into()))?;
                    if item_val.as_object().is_some_and(|o| !o.is_empty()) {
                        dest.insert(sub, BagItem::from_json(item_val)?);
                    }
                }
            }
            Ok(())
        };
        let read_single =
            |opt: Option<&BTreeMap<String, JsonValue>>| -> Result<BTreeMap<u8, BagItem>> {
                let mut out = BTreeMap::new();
                for (pos_str, item_val) in opt.into_iter().flatten() {
                    let pos: u8 = pos_str
                        .parse()
                        .map_err(|_| PlayerError::Json("invalid single item slot".into()))?;
                    if item_val.as_object().is_some_and(|o| !o.is_empty()) {
                        out.insert(pos, BagItem::from_json(item_val)?);
                    }
                }
                Ok(out)
            };
        let read_animals = |opt: Option<&BTreeMap<String, JsonValue>>,
                            default_tid: u32|
         -> Result<BTreeMap<u8, Option<BagItem>>> {
            let mut out = BTreeMap::new();
            for (k, v) in opt.into_iter().flatten() {
                let slot: u8 = k
                    .parse()
                    .map_err(|_| PlayerError::Json(format!("invalid animal slot '{k}'")))?;
                if v.as_object().is_some_and(|o| !o.is_empty()) {
                    out.insert(slot, Some(BagItem::from_json(v)?));
                } else if let Some(n) = v.as_u64() {
                    out.insert(
                        slot,
                        if n == 0 {
                            None
                        } else {
                            Some(BagItem::new(0, n, default_tid, 1, 0)?)
                        },
                    );
                }
            }
            Ok(out)
        };

        state.position = read_u8_u64(r.opt_obj("position")?)?;
        state.position.retain(|_, &mut hid| hid > 0);
        state.grid_formation = read_u8_u64(r.opt_obj("grid_formation")?)?;
        state.partner = read_u8_u64(r.opt_obj("partner")?)?;
        state.buddy = read_u8_u64(r.opt_obj("buddy")?)?;
        state.buddy_level_info = read_u8_u32(r.opt_obj("buddy_level_info")?)?;
        state.bingfu = read_u8_u32(r.opt_obj("bingfu")?)?;
        state.bingshu = read_u8_u32(r.opt_obj("bingshu")?)?;
        state.attr_skins = read_u8_u32(r.opt_obj("attr_skins")?)?;
        state.godanimal = read_animals(r.opt_obj("godanimal")?, 604_001)?;
        state.topanimal = read_animals(r.opt_obj("topanimal")?, 5_400_001)?;
        state.protection = read_animals(r.opt_obj("protection")?, 604_001)?;

        for (key, target) in [
            ("arming", &mut state.arming),
            ("spirit", &mut state.spirit),
            ("yan_wu", &mut state.yan_wu),
            ("brochure", &mut state.brochure),
            ("soul_skill", &mut state.soul_skill),
        ] {
            read_nested(r.opt_obj(key)?, target)?;
        }
        state.soul_stone = read_single(r.opt_obj("soul_stone")?)?;
        state.soul_jade = read_single(r.opt_obj("soul_jade")?)?;
        state.counsellor = read_single(r.opt_obj("counsellor")?)?;
        read_nested(r.opt_obj("counsellor_equips")?, &mut state.counsellor_equips)?;

        if let Some(js) = r.opt_arr("joint_skill")? {
            state.joint_skill.extend(
                js.iter()
                    .filter_map(|v| v.as_u64().and_then(|n| u32::try_from(n).ok())),
            );
        }
        if let Some(ae) = r.opt_obj("attr_extra")? {
            for (k, v) in ae {
                let attr_id: u32 = k
                    .parse()
                    .map_err(|_| PlayerError::Json("invalid attr_extra key".into()))?;
                state.attr_extra.insert(
                    attr_id,
                    v.as_i64()
                        .ok_or_else(|| PlayerError::Json("invalid attr_extra value".into()))?,
                );
            }
        }

        state.more_power_open_count = r.opt_u32("more_power_open_count", 0)?;
        if let Some(fb) = r.raw().get("formation_book") {
            state.formation_book = FormationBookState::from_json(fb)?;
        }
        state.soul_power = r.opt_u32("soul_power", 0)?;
        state.soul_jade_qi = r.opt_u32("soul_jade_qi", 0)?;
        if state
            .grid_formation
            .keys()
            .any(|&c| !is_valid_battle_grid_cell(c))
        {
            state.sync_grid_with_squad();
        }
        Ok(state)
    }
}

#[cfg(test)]
mod pillar31_tests {
    use crate::models::{
        is_authentic_item_pill_tid, pill_config_cost_items, pill_config_id_for_rank_level,
        PlayerProfile, StarterPackConfig,
    };

    #[test]
    fn other_position_info_hydrates_all_bag_subtables_and_omits_zero_dress_id() {
        let cfg = StarterPackConfig::default();
        let mut p = PlayerProfile::new_character(
            88_001,
            "pid_other_88001",
            "2900161",
            1,
            "TriệuVân",
            1_700_000_000,
            &cfg,
        )
        .expect("new character");
        p.dress_id = 0;

        // Equip weapon 101_101 on slot 1 and inlay authentic pills on protagonist
        let wpn = p.add_item(101_101, 1, 1_700_000_010).expect("add weapon")[0].clone();
        p.equip_item(1, crate::EquipSlotType::Weapon, wpn.gid)
            .expect("equip weapon");
        let main_hid = p.protagonist_hid;
        p.add_item(1_200_301, 2, 1_700_000_010)
            .expect("add pill 1200301");
        let (cfg_id, pos, _) = p
            .hero_pill_inlay(main_hid, Some(1), 1_700_000_020)
            .expect("inlay slot 1");
        assert_eq!(cfg_id, 1);
        assert_eq!(pos, 1);
        assert_eq!(p.inventory.count_by_template(1_200_301), 1);

        let dto = p.to_vnsg2_other_position_info();
        let root = dto.as_object().expect("root object");

        // userInfo[uid] must omit dress_id when 0 so Lua fashionReader:getRowById never receives 0
        let uinfo = root
            .get("userInfo")
            .and_then(|v| v.get("88001"))
            .and_then(|v| v.as_object())
            .expect("userInfo entry");
        assert!(
            !uinfo.contains_key("dress_id"),
            "dress_id == 0 must not be emitted in userInfo"
        );
        assert_eq!(root.get("uname").and_then(|v| v.as_str()), Some("TriệuVân"));

        // Must carry VNSG2 + classic keys: arrHero, squad, littleFriend, attrExtra, pill, bagInfo
        assert!(root
            .get("arrHero")
            .and_then(|v| v.as_object())
            .is_some_and(|m| !m.is_empty()));
        assert_eq!(
            root.get("squad")
                .and_then(|v| v.as_array())
                .map(|a| a.len()),
            Some(6)
        );
        assert!(root
            .get("littleFriend")
            .and_then(|v| v.as_object())
            .is_some());
        assert!(root.get("attrExtra").and_then(|v| v.as_object()).is_some());

        // Pill summary must reference authentic pill_config 1..=35 and authentic item_pill TIDs
        let pill_entry = root
            .get("pill")
            .and_then(|v| v.get(&main_hid.to_string()))
            .expect("protagonist pill summary");
        assert_eq!(
            pill_entry.get("config_id").and_then(|v| v.as_u64()),
            Some(1)
        );
        let inlaid_tid = pill_entry
            .get("items")
            .and_then(|v| v.get("1"))
            .and_then(|v| v.as_u64())
            .unwrap_or(0) as u32;
        assert!(is_authentic_item_pill_tid(inlaid_tid));

        // bagInfo must hydrate all sub-tables so pack_gamedata / ArenaScene never hit nil
        let bag_info = root
            .get("bagInfo")
            .and_then(|v| v.as_object())
            .expect("bagInfo object");
        for sub in [
            "arm",
            "treas",
            "treasure",
            "godarm",
            "god_arm",
            "fightSoul",
            "spirit",
            "pocket",
            "brochure",
            "tally",
            "bingfu_fragment",
            "chariot",
            "pet",
            "awake",
            "god_animal",
            "godanimal",
            "top_animal",
            "topanimal",
            "props",
            "item",
            "gridStart",
            "gridMaxNum",
            "gridOpenTimes",
        ] {
            assert!(
                bag_info.get(sub).and_then(|v| v.as_object()).is_some(),
                "bagInfo.{sub} must be hydrated non-nil object"
            );
        }
        assert!(
            !bag_info
                .get("arm")
                .and_then(|v| v.as_object())
                .unwrap()
                .is_empty(),
            "equipped weapon must be projected into opponent bagInfo.arm"
        );
    }

    #[test]
    fn pill_config_progression_and_compose_match_authentic_db() {
        for cfg_id in 1..=35 {
            let costs = pill_config_cost_items(cfg_id);
            assert!((2..=5).contains(&costs.len()));
            for &(tid, cnt) in costs {
                assert!(is_authentic_item_pill_tid(tid));
                assert_eq!(cnt, 1);
            }
        }
        assert_eq!(pill_config_id_for_rank_level(0, 0), 1);
        assert_eq!(pill_config_id_for_rank_level(0, 4), 5);
        assert_eq!(pill_config_id_for_rank_level(1, 0), 6);
        assert_eq!(pill_config_id_for_rank_level(6, 4), 35);
        assert_eq!(pill_config_id_for_rank_level(7, 0), 35);
    }
}
