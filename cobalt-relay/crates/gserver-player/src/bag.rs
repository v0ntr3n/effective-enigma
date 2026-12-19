use std::collections::{BTreeMap, BTreeSet, HashMap};

use crate::error::{PlayerError, Result};
use crate::json::{jobj, JsonObjReader, JsonValue};

macro_rules! define_bag_types {
    ($(($var:ident, $key:literal, $db_id:literal, $lo:literal, $hi:literal)),+ $(,)?) => {
        #[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Hash)]
        pub enum BagType { $($var),+ }

        impl BagType {
            pub const ALL: [BagType; 42] = [$(Self::$var),+];

            #[inline]
            pub(crate) const fn index(self) -> usize {
                self as usize
            }

            pub const fn vnsg2_key(self) -> &'static str {
                match self { $(Self::$var => $key),+ }
            }

            pub const fn bag_db_id(self) -> u32 {
                match self { $(Self::$var => $db_id),+ }
            }

            pub const fn gid_range(self) -> (u32, u32) {
                match self { $(Self::$var => ($lo, $hi)),+ }
            }
        }
    };
}

define_bag_types! {
    (Treasure, "treasure", 3, 10_001, 20_000),
    (Arm, "arm", 2, 20_001, 30_000),
    (Item, "item", 4, 30_001, 40_000),
    (Fragment, "fragment", 6, 40_001, 50_000),
    (Soul, "soul", 5, 50_001, 60_000),
    (Awake, "awake", 7, 60_001, 70_000),
    (AwakeFragment, "awake_fragment", 8, 70_001, 80_000),
    (TreasureFragment, "treasure_fragment", 9, 80_001, 90_000),
    (Spirit, "spirit", 10, 90_001, 100_000),
    (Pet, "pet", 11, 100_001, 110_000),
    (PetFragment, "pet_fragment", 12, 200_001, 210_000),
    (GodArm, "god_arm", 13, 210_001, 220_000),
    (GodArmFragment, "god_arm_fragment", 14, 220_001, 230_000),
    (HalidomFragment, "halidom_fragment", 21, 230_001, 240_000),
    (Gem, "gem", 22, 240_001, 250_000),
    (GodAnimal, "god_animal", 15, 310_001, 320_000),
    (GodAnimalFragment, "god_animal_fragment", 16, 320_001, 330_000),
    (HeroLegend, "hero_legend", 17, 410_001, 420_000),
    (HeroLegendFragment, "hero_legend_fragment", 18, 420_001, 430_000),
    (Brochure, "brochure", 19, 510_001, 520_000),
    (BrochureFragment, "brochure_fragment", 20, 520_001, 530_000),
    (BingFuFragment, "bingfu_fragment", 23, 530_001, 540_000),
    (SoulSkill, "soul_skill", 24, 540_001, 550_000),
    (StatueFragment, "statue_fragment", 25, 550_001, 560_000),
    (BingShuFragment, "bingshu_fragment", 26, 560_001, 570_000),
    (JobSkillFragment, "jobskill_fragment", 27, 570_001, 580_000),
    (YanWu, "yanwu", 28, 580_001, 590_000),
    (YanWuFragment, "yanwu_fragment", 29, 590_001, 600_000),
    (YanWuSoul, "yanwu_soul", 30, 600_001, 610_000),
    (Counsellor, "counsellor", 31, 610_001, 620_000),
    (CounsellorFragment, "counsellor_fragment", 32, 620_001, 630_000),
    (CounsellorEquip, "counsellor_equip", 33, 630_001, 640_000),
    (CounsellorEquipFragment, "counsellor_equip_fragment", 34, 640_001, 650_000),
    (SoulStone, "soul_stone", 35, 650_001, 660_000),
    (SoulStoneFragment, "soul_stone_fragment", 36, 660_001, 670_000),
    (SoulJade, "soul_jade", 37, 670_001, 680_000),
    (SoulJadeFragment, "soul_jade_fragment", 38, 680_001, 690_000),
    (WareHouse, "ware_house", 39, 690_001, 700_000),
    (PloyFragment, "ploy_fragment", 40, 700_001, 710_000),
    (TopAnimal, "top_animal", 41, 710_001, 720_000),
    (TopAnimalFragment, "top_animal_fragment", 42, 720_001, 730_000),
    (GreatSealFragment, "great_seal_fragment", 43, 730_001, 740_000),
}

impl BagType {
    pub fn from_key(key: &str) -> Option<Self> {
        if let Some(found) = Self::ALL.into_iter().find(|b| b.vnsg2_key() == key) {
            return Some(found);
        }
        Some(match key {
            "props" | "normal" | "dress" => Self::Item,
            "treas" => Self::Treasure,
            "armFrag" => Self::Fragment,
            "heroFrag" | "soul_fragment" => Self::Soul,
            "awakeFrag" => Self::AwakeFragment,
            "treasureFrag" | "treasFrag" => Self::TreasureFragment,
            "petFrag" => Self::PetFragment,
            "godarm" | "god" => Self::GodArm,
            "godarmFrag" | "godFrag" => Self::GodArmFragment,
            "halidomFrag" => Self::HalidomFragment,
            "rune" => Self::Gem,
            "godAnimal" | "godanimal" => Self::GodAnimal,
            "godAnimalFrag" | "godanimalFrag" => Self::GodAnimalFragment,
            "fightSoul" => Self::Spirit,
            "pocket" => Self::Brochure,
            "tally" | "tallyFrag" => Self::BingFuFragment,
            "job_skill_fragment" => Self::JobSkillFragment,
            "bag_ware_house" => Self::WareHouse,
            "topanimal" => Self::TopAnimal,
            "topanimalFrag" => Self::TopAnimalFragment,
            "heroLegend" => Self::HeroLegend,
            "heroLegendFrag" => Self::HeroLegendFragment,
            "brochureFrag" => Self::BrochureFragment,
            "bingfu" | "bingfuFrag" => Self::BingFuFragment,
            "bingshu" | "bingshuFrag" => Self::BingShuFragment,
            "soulSkill" | "soulSkillFrag" => Self::SoulSkill,
            "statueFrag" => Self::StatueFragment,
            "jobskill" | "jobskillFrag" | "jobSkillFrag" => Self::JobSkillFragment,
            "yanWu" => Self::YanWu,
            "yanWuFrag" => Self::YanWuFragment,
            "yanWuSoul" => Self::YanWuSoul,
            "counsellorFrag" => Self::CounsellorFragment,
            "counsellorEquip" | "counsellor_arm" => Self::CounsellorEquip,
            "counsellorEquipFrag" | "counsellor_arm_fragment" => Self::CounsellorEquipFragment,
            "soulStone" => Self::SoulStone,
            "soulStoneFrag" => Self::SoulStoneFragment,
            "soulJade" => Self::SoulJade,
            "soulJadeFrag" => Self::SoulJadeFragment,
            "wareHouse" => Self::WareHouse,
            "ployFrag" => Self::PloyFragment,
            "topAnimal" => Self::TopAnimal,
            "topAnimalFrag" => Self::TopAnimalFragment,
            "greatSealFrag" => Self::GreatSealFragment,
            _ => return None,
        })
    }

    pub const fn grid_start(self) -> u32 {
        self.gid_range().0
    }
    pub const fn grid_end(self) -> u32 {
        self.gid_range().1
    }

    pub const fn default_max_grids(self) -> u32 {
        match self {
            Self::Arm
            | Self::Treasure
            | Self::Spirit
            | Self::Pet
            | Self::GodArm
            | Self::Gem
            | Self::YanWuSoul
            | Self::Counsellor
            | Self::CounsellorEquip
            | Self::Awake
            | Self::GodAnimal
            | Self::TopAnimal => 5_000,
            _ => 10_000,
        }
    }

    pub const fn buy_storage_step(self) -> Option<u32> {
        match self {
            Self::Arm | Self::Treasure | Self::Spirit | Self::Pet | Self::CounsellorEquip => {
                Some(10)
            }
            Self::Awake
            | Self::GodArm
            | Self::GodAnimal
            | Self::Gem
            | Self::YanWuSoul
            | Self::Counsellor
            | Self::TopAnimal => Some(5),
            _ => None,
        }
    }

    pub const fn buy_storage_limit(self) -> Option<u32> {
        match self {
            Self::Arm
            | Self::Treasure
            | Self::Spirit
            | Self::Pet
            | Self::Gem
            | Self::YanWuSoul
            | Self::Counsellor
            | Self::CounsellorEquip => Some(40),
            Self::Awake => Some(100),
            Self::GodArm => Some(80),
            Self::GodAnimal | Self::TopAnimal => Some(20),
            _ => None,
        }
    }

    pub const fn buy_storage_gold_cost(next_open_index_1based: u32) -> u64 {
        match next_open_index_1based {
            0 | 1 => 10,
            2 => 20,
            3 => 50,
            4 => 100,
            _ => 200,
        }
    }

    pub const fn is_stackable(self) -> bool {
        !matches!(
            self,
            Self::Arm
                | Self::Treasure
                | Self::Awake
                | Self::Spirit
                | Self::Pet
                | Self::GodArm
                | Self::GodAnimal
                | Self::Brochure
                | Self::SoulSkill
                | Self::YanWu
                | Self::Counsellor
                | Self::CounsellorEquip
                | Self::SoulStone
                | Self::SoulJade
                | Self::TopAnimal
        )
    }

    pub const fn is_template_stackable(self, template_id: u32) -> bool {
        self.is_stackable()
            || (matches!(self, Self::Treasure) && matches!(template_id, 181_001 | 181_002))
    }

    pub fn from_gid(gid: u32) -> Option<Self> {
        Self::ALL.into_iter().find(|b| {
            let (lo, hi) = b.gid_range();
            gid >= lo && gid <= hi
        })
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ItemClass {
    Normal,
    Direct,
    RandGift,
    Dress,
    HeroFragment,
    Arm,
    Treasure,
    Spirit,
    Awake,
    Pet,
    GodArm,
    GodAnimal,
    HeroLegend,
    Brochure,
    HalidomFragment,
    Gem,
    GodArmGem,
    Pill,
    BingFuFragment,
    SoulSkill,
    SoulSkillFragment,
    Virtual,
    StatueFragment,
    BingShuFragment,
    JobSkill,
    JobSkillFragment,
    ArmFragment,
    AwakeFragment,
    PetFragment,
    GodArmFragment,
    GodAnimalFragment,
    HeroLegendFragment,
    BrochureFragment,
    YanWu,
    YanWuFragment,
    YanWuSoul,
    CounsellorFragment,
    Counsellor,
    CounsellorEquip,
    CounsellorEquipFragment,
    SoulStone,
    SoulStoneFragment,
    SoulJade,
    SoulJadeFragment,
    WareHouse,
    PloyFragment,
    TopAnimal,
    TopAnimalFragment,
    GreatSealFragment,
    TreasureFragment,
}

pub fn classify_template_id(tid: u32) -> Result<(ItemClass, BagType)> {
    use {BagType as B, ItemClass as C};
    Ok(match tid {
        10_001..=20_000 => (C::Normal, B::Item),
        20_001..=30_000 => (C::Direct, B::Item),
        30_001..=40_000 => (C::RandGift, B::Item),
        40_001..=50_000 | 80_001..=90_000 => (C::Dress, B::Item),
        50_001..=60_000 => (C::HeroFragment, B::Soul),
        100_001..=180_000 => (C::Arm, B::Arm),
        180_001..=200_000 => (C::Treasure, B::Treasure),
        200_001..=300_000 => (C::Spirit, B::Spirit),
        300_001..=400_000 => (C::Awake, B::Awake),
        400_001..=500_000 | 5_000_001..=5_200_000 => (C::Pet, B::Pet),
        500_001..=600_000 => (C::GodArm, B::GodArm),
        600_001..=700_000 => (C::GodAnimal, B::GodAnimal),
        700_001..=800_000 => (C::HeroLegend, B::HeroLegend),
        800_001..=900_000 => (C::Brochure, B::Brochure),
        900_001..=1_000_000 => (C::HalidomFragment, B::HalidomFragment),
        1_000_001..=1_100_000 => (C::Gem, B::Gem),
        1_100_001..=1_200_000 => (C::GodArmGem, B::Item),
        1_200_001..=1_300_000 => (C::Pill, B::Item),
        1_300_001..=1_400_000 => (C::BingFuFragment, B::BingFuFragment),
        1_400_001..=1_500_000 => (C::SoulSkill, B::SoulSkill),
        1_500_001..=1_600_000 => (C::Virtual, B::Item),
        1_600_001..=1_700_000 => (C::StatueFragment, B::StatueFragment),
        1_700_001..=1_800_000 => (C::BingShuFragment, B::BingShuFragment),
        1_800_001..=1_850_000 => (C::JobSkill, B::Item),
        1_850_001..=1_900_000 => (C::JobSkillFragment, B::JobSkillFragment),
        1_900_001..=2_000_000 => (C::SoulSkillFragment, B::Item),
        3_100_001..=3_200_000 => (C::ArmFragment, B::Fragment),
        3_200_001..=3_300_000 | 400_000_001..=500_000_000 => {
            (C::TreasureFragment, B::TreasureFragment)
        }
        3_300_001..=3_400_000 => (C::AwakeFragment, B::AwakeFragment),
        3_400_001..=3_500_000 => (C::PetFragment, B::PetFragment),
        3_500_001..=3_600_000 => (C::GodArmFragment, B::GodArmFragment),
        3_600_001..=3_700_000 => (C::GodAnimalFragment, B::GodAnimalFragment),
        3_700_001..=3_800_000 => (C::HeroLegendFragment, B::HeroLegendFragment),
        3_800_001..=3_900_000 => (C::BrochureFragment, B::BrochureFragment),
        3_900_001..=4_000_000 => (C::YanWu, B::YanWu),
        4_000_001..=4_100_000 => (C::YanWuFragment, B::YanWuFragment),
        4_100_001..=4_200_000 => (C::YanWuSoul, B::YanWuSoul),
        4_200_001..=4_300_000 => (C::CounsellorFragment, B::CounsellorFragment),
        4_300_001..=4_400_000 => (C::Counsellor, B::Counsellor),
        4_400_001..=4_500_000 => (C::CounsellorEquip, B::CounsellorEquip),
        4_500_001..=4_600_000 => (C::CounsellorEquipFragment, B::CounsellorEquipFragment),
        4_600_001..=4_700_000 => (C::SoulStone, B::SoulStone),
        4_700_001..=4_800_000 => (C::SoulStoneFragment, B::SoulStoneFragment),
        4_800_001..=4_900_000 => (C::SoulJade, B::SoulJade),
        4_900_001..=5_000_000 => (C::SoulJadeFragment, B::SoulJadeFragment),
        5_200_001..=5_300_000 => (C::WareHouse, B::WareHouse),
        5_300_001..=5_400_000 => (C::PloyFragment, B::PloyFragment),
        5_400_001..=5_500_000 => (C::TopAnimal, B::TopAnimal),
        5_500_001..=5_600_000 => (C::TopAnimalFragment, B::TopAnimalFragment),
        5_600_001..=5_700_000 => (C::GreatSealFragment, B::GreatSealFragment),
        _ => {
            return Err(PlayerError::InvalidParameter(format!(
                "item_template_id {tid} is outside all ItemFactory.lua ranges"
            )))
        }
    })
}

pub fn default_va_item_text(class: ItemClass) -> BTreeMap<String, JsonValue> {
    let mut m = BTreeMap::new();
    let set_u32 = |m: &mut BTreeMap<String, JsonValue>, kvs: &[(&str, u32)]| {
        for &(k, v) in kvs {
            m.insert(k.into(), JsonValue::from(v));
        }
    };
    let set_obj = |m: &mut BTreeMap<String, JsonValue>, keys: &[&str]| {
        for &k in keys {
            m.insert(k.into(), JsonValue::empty_object());
        }
    };
    let set_gold = |m: &mut BTreeMap<String, JsonValue>| {
        for p in [
            "gold",
            "dark_gold",
            "purple_gold",
            "color_gold",
            "nirvana_gold",
            "gild_gold",
            "iron_gold",
        ] {
            m.insert(format!("{p}_rank"), JsonValue::from(0u32));
            m.insert(format!("{p}_level"), JsonValue::from(0u32));
        }
    };

    match class {
        ItemClass::Arm => {
            set_u32(
                &mut m,
                &[
                    ("reinforce_level", 1),
                    ("reinforce_exp", 0),
                    ("reinforce_cost", 0),
                    ("progress_level", 0),
                    ("progress_exp", 0),
                    ("star_level", 0),
                    ("rune_id", 0),
                    ("runeId", 0),
                ],
            );
            m.insert("refineryLock".into(), JsonValue::from(false));
            set_obj(&mut m, &["wash"]);
            set_gold(&mut m);
        }
        ItemClass::Treasure => {
            set_u32(
                &mut m,
                &[
                    ("reinforce_level", 1),
                    ("reinforce_exp", 0),
                    ("reinforce_cost", 0),
                    ("progress_level", 0),
                    ("progress_exp", 0),
                    ("star_level", 0),
                ],
            );
            set_gold(&mut m);
        }
        ItemClass::Awake => {
            set_u32(
                &mut m,
                &[
                    ("reinforce_level", 1),
                    ("reinforce_exp", 0),
                    ("progress_level", 0),
                    ("progress_exp", 0),
                    ("star_level", 0),
                ],
            );
            set_gold(&mut m);
        }
        ItemClass::Pet => {
            set_u32(
                &mut m,
                &[
                    ("reinforce_level", 1),
                    ("reinforce_exp", 0),
                    ("exp", 0),
                    ("reinforce_cost", 0),
                    ("progress_level", 1),
                    ("progress_exp", 0),
                    ("break_level", 0),
                ],
            );
            set_gold(&mut m);
        }
        ItemClass::GodArm => {
            set_u32(
                &mut m,
                &[
                    ("upgrade_level", 0),
                    ("progress_level", 0),
                    ("godArm_lock", 0),
                    ("godArm_red_rank", 0),
                    ("godArm_gold_rank", 0),
                ],
            );
            set_obj(
                &mut m,
                &[
                    "godArm_wash",
                    "godArm_last_wash",
                    "godArm_wash_cost",
                    "godArm_real_wash",
                    "godArm_real_wash_count",
                    "godArm_real_wash_last_info",
                    "godArm_va_gem",
                ],
            );
            set_gold(&mut m);
        }
        ItemClass::Spirit => set_u32(
            &mut m,
            &[
                ("reinforce_level", 1),
                ("reinforce_exp", 0),
                ("progress_level", 0),
                ("total_exp", 0),
                ("gold_rank", 0),
                ("dark_gold_rank", 0),
                ("purple_gold_rank", 0),
            ],
        ),
        ItemClass::Dress => set_u32(
            &mut m,
            &[
                ("dress_level", 1),
                ("reinforce_level", 1),
                ("progress_level", 0),
                ("exp", 0),
            ],
        ),
        ItemClass::GodAnimal => {
            set_u32(
                &mut m,
                &[
                    ("reinforce_level", 1),
                    ("reinforce_exp", 0),
                    ("exp", 0),
                    ("reinforce_cost", 0),
                    ("star_level", 0),
                    ("progress_level", 0),
                    ("progress_exp", 0),
                    ("godAnimal_red_rank", 0),
                    ("godAnimal_red_level", 0),
                    ("route", 0),
                    ("purple_gold_route", 0),
                    ("color_gold_route", 0),
                    ("nirvana_gold_route", 0),
                    ("origin_quality", 6),
                ],
            );
            set_gold(&mut m);
        }
        ItemClass::TopAnimal => {
            set_u32(
                &mut m,
                &[
                    ("reinforce_level", 1),
                    ("reinforce_exp", 0),
                    ("exp", 0),
                    ("reinforce_cost", 0),
                    ("star_level", 0),
                    ("progress_level", 0),
                    ("progress_exp", 0),
                    ("topAnimal_red_rank", 0),
                    ("topAnimal_red_level", 0),
                    ("route", 0),
                    ("purple_gold_route", 0),
                    ("color_gold_route", 0),
                    ("nirvana_gold_route", 0),
                    ("origin_quality", 11),
                ],
            );
            set_gold(&mut m);
        }
        ItemClass::Brochure => {
            set_u32(
                &mut m,
                &[
                    ("brochure_lock", 0),
                    ("reinforce_level", 0),
                    ("reinforce_exp", 0),
                    ("progress_level", 0),
                    ("red_rank", 0),
                    ("red_level", 0),
                ],
            );
            set_gold(&mut m);
        }
        ItemClass::SoulSkill => set_u32(
            &mut m,
            &[
                ("reinforce_level", 1),
                ("reinforce_exp", 0),
                ("reinforce_cost", 0),
                ("star_level", 0),
                ("progress_level", 0),
            ],
        ),
        ItemClass::YanWu => {
            set_u32(&mut m, &[("reinforce_level", 0), ("progress_level", 1)]);
            set_obj(&mut m, &["yanwu_soul"]);
        }
        ItemClass::Counsellor => {
            set_u32(
                &mut m,
                &[
                    ("progress_level", 1),
                    ("total_exp", 0),
                    ("star_level", 0),
                    ("counsellor_awake", 0),
                ],
            );
            let mut wash_slots = Vec::with_capacity(6);
            for slot in 1..=6u32 {
                let mut cell = BTreeMap::new();
                cell.insert("is_lock".into(), JsonValue::Bool(slot > 2));
                cell.insert("is_lock_attr".into(), JsonValue::Bool(false));
                wash_slots.push(JsonValue::Object(cell));
            }
            m.insert("counsellor_wash".into(), JsonValue::Array(wash_slots));
            m.insert("wash_tmp".into(), JsonValue::empty_object());
            m.insert("counsellor_wash_return".into(), JsonValue::Array(Vec::new()));
            m.insert("counsellor_equip_items".into(), JsonValue::empty_object());
        }
        ItemClass::CounsellorEquip => set_u32(&mut m, &[("progress_level", 0), ("star_level", 0)]),
        ItemClass::SoulStone | ItemClass::SoulJade => {
            let key = if class == ItemClass::SoulStone {
                "soul_stone_power"
            } else {
                "soul_jade_qi"
            };
            set_u32(
                &mut m,
                &[
                    ("upgrade_level", 0),
                    ("star_level", 0),
                    ("wash_num", 0),
                    (key, 0),
                ],
            );
            set_obj(&mut m, &["item_unlock", "wash_attr", "halo_attr"]);
        }
        _ => {}
    }
    m
}

fn sync_va_item_key_aliases(item_template_id: u32, va: &mut BTreeMap<String, JsonValue>) {
    match classify_template_id(item_template_id) {
        Ok((ItemClass::Arm, _)) if va.contains_key("rune_id") || va.contains_key("runeId") => {
            let rune = va
                .get("rune_id")
                .and_then(JsonValue::as_u64)
                .unwrap_or(0)
                .max(va.get("runeId").and_then(JsonValue::as_u64).unwrap_or(0));
            va.insert("rune_id".into(), JsonValue::from(rune));
            va.insert("runeId".into(), JsonValue::from(rune));
        }
        Ok((ItemClass::Pet | ItemClass::GodAnimal | ItemClass::TopAnimal, _))
            if va.contains_key("reinforce_exp") || va.contains_key("exp") =>
        {
            let exp = va
                .get("reinforce_exp")
                .and_then(JsonValue::as_u64)
                .unwrap_or(0)
                .max(va.get("exp").and_then(JsonValue::as_u64).unwrap_or(0));
            va.insert("reinforce_exp".into(), JsonValue::from(exp));
            va.insert("exp".into(), JsonValue::from(exp));
        }
        Ok((ItemClass::SoulStone | ItemClass::SoulJade, _))
            if va.contains_key("upgrade_level") || va.contains_key("reinforce_level") =>
        {
            let lv = va
                .get("upgrade_level")
                .and_then(JsonValue::as_u64)
                .unwrap_or(0)
                .max(
                    va.get("reinforce_level")
                        .and_then(JsonValue::as_u64)
                        .unwrap_or(0),
                );
            va.insert("upgrade_level".into(), JsonValue::from(lv));
            va.insert("reinforce_level".into(), JsonValue::from(lv));
        }
        _ => {}
    }
}

#[derive(Clone, Debug, PartialEq)]
pub struct BagItem {
    pub gid: u32,
    pub item_id: u64,
    pub item_template_id: u32,
    pub item_num: u32,
    pub item_time: u64,
    pub item_bind: u8,
    pub va_item_text: BTreeMap<String, JsonValue>,
}

impl BagItem {
    pub fn new(
        gid: u32,
        item_id: u64,
        item_template_id: u32,
        item_num: u32,
        item_time: u64,
    ) -> Result<Self> {
        let (class, _) = classify_template_id(item_template_id)?;
        let mut va_item_text = default_va_item_text(class);
        if matches!(class, ItemClass::GodAnimal | ItemClass::TopAnimal) {
            let origin_q = u32::from(
                gserver_data::AuthenticGameDb::global().item_origin_quality(item_template_id),
            );
            va_item_text.insert("origin_quality".into(), JsonValue::from(origin_q));
            va_item_text
                .entry("route".into())
                .or_insert(JsonValue::Int(0));
        }
        Ok(Self {
            gid,
            item_id,
            item_template_id,
            item_num,
            item_time,
            item_bind: 0,
            va_item_text,
        })
    }

    pub fn is_locked(&self) -> bool {
        self.va_item_text
            .get("refineryLock")
            .and_then(JsonValue::as_bool)
            == Some(true)
            || ["godArm_lock", "brochure_lock"].iter().any(|k| {
                self.va_item_text
                    .get(*k)
                    .and_then(JsonValue::as_u64)
                    .unwrap_or(0)
                    != 0
            })
    }

    pub fn to_wire_json(&self) -> JsonValue {
        let mut va = self.va_item_text.clone();
        sync_va_item_key_aliases(self.item_template_id, &mut va);
        if matches!(
            classify_template_id(self.item_template_id),
            Ok((ItemClass::GodAnimal | ItemClass::TopAnimal, _))
        ) {
            va.entry("route".into()).or_insert(JsonValue::Int(0));
            va.entry("origin_quality".into()).or_insert_with(|| {
                JsonValue::from(u32::from(
                    gserver_data::AuthenticGameDb::global()
                        .item_origin_quality(self.item_template_id),
                ))
            });
        }
        jobj! {
            "gid" => self.gid,
            "item_id" => self.item_id,
            "item_template_id" => self.item_template_id,
            "item_num" => self.item_num,
            "item_time" => self.item_time,
            "item_bind" => self.item_bind,
            "va_item_text" => JsonValue::Object(va),
        }
    }

    pub fn from_json(val: &JsonValue) -> Result<Self> {
        let r = JsonObjReader::new(val, "BagItem")?;
        let item_template_id = r.req_u32("item_template_id")?;
        let mut va_item_text = r.opt_obj("va_item_text")?.cloned().unwrap_or_default();
        sync_va_item_key_aliases(item_template_id, &mut va_item_text);
        Ok(Self {
            gid: r.opt_u32("gid", 0)?,
            item_id: r.req_u64("item_id")?,
            item_template_id,
            item_num: r.req_u32("item_num")?,
            item_time: r.opt_u64("item_time", 0)?,
            item_bind: r.opt_u8("item_bind", 0)?,
            va_item_text,
        })
    }
}

#[derive(Clone, Debug, Default, PartialEq)]
pub struct BagDelta {
    pub upserted: BTreeMap<u32, BagItem>,
    pub removed_gids: BTreeSet<u32>,
}

impl BagDelta {
    pub fn new() -> Self {
        Self::default()
    }
    pub fn is_empty(&self) -> bool {
        self.upserted.is_empty() && self.removed_gids.is_empty()
    }

    pub fn record_item(&mut self, item: BagItem) {
        if item.gid == 0 {
            return;
        }
        if item.item_num == 0 {
            self.record_remove(item.gid);
        } else {
            self.removed_gids.remove(&item.gid);
            self.upserted.insert(item.gid, item);
        }
    }

    pub fn record_items<I: IntoIterator<Item = BagItem>>(&mut self, items: I) {
        for item in items {
            self.record_item(item);
        }
    }

    pub fn record_remove(&mut self, gid: u32) {
        if gid != 0 {
            self.upserted.remove(&gid);
            self.removed_gids.insert(gid);
        }
    }

    pub fn merge(&mut self, other: BagDelta) {
        for gid in other.removed_gids {
            self.record_remove(gid);
        }
        for (_, item) in other.upserted {
            self.record_item(item);
        }
    }

    pub fn to_gid_map_json(&self) -> JsonValue {
        let mut map = BTreeMap::new();
        for &gid in &self.removed_gids {
            map.insert(gid.to_string(), JsonValue::empty_object());
        }
        for (&gid, item) in &self.upserted {
            let v = if item.item_num == 0 {
                JsonValue::empty_object()
            } else {
                item.to_wire_json()
            };
            map.insert(gid.to_string(), v);
        }
        JsonValue::Object(map)
    }

    pub fn to_bag_update_payload(&self) -> JsonValue {
        JsonValue::Array(vec![self.to_gid_map_json()])
    }
}

#[derive(Clone, Debug)]
pub struct InventoryState {
    pub daily_use: BTreeMap<u32, u32>,
    pub grid_max_num: BTreeMap<BagType, u32>,
    pub grid_open_times: BTreeMap<BagType, u32>,
    pub bags: BTreeMap<BagType, BTreeMap<u32, BagItem>>,
    item_index: HashMap<u64, (BagType, u32)>,
    next_free_gid_hints: [u32; 42],
}

impl PartialEq for InventoryState {
    fn eq(&self, other: &Self) -> bool {
        self.daily_use == other.daily_use
            && self.grid_max_num == other.grid_max_num
            && self.grid_open_times == other.grid_open_times
            && self.bags == other.bags
    }
}

impl Default for InventoryState {
    fn default() -> Self {
        Self::new()
    }
}

impl InventoryState {
    pub fn new() -> Self {
        let (mut grid_max_num, mut grid_open_times, mut bags) =
            (BTreeMap::new(), BTreeMap::new(), BTreeMap::new());
        let mut next_free_gid_hints = [0u32; 42];
        for bag in BagType::ALL {
            grid_max_num.insert(bag, bag.default_max_grids());
            grid_open_times.insert(bag, 0);
            bags.insert(bag, BTreeMap::new());
            next_free_gid_hints[bag.index()] = bag.grid_start();
        }
        Self {
            daily_use: BTreeMap::new(),
            grid_max_num,
            grid_open_times,
            bags,
            item_index: HashMap::new(),
            next_free_gid_hints,
        }
    }

    #[inline]
    fn bags_total_len(&self) -> usize {
        self.bags.values().map(BTreeMap::len).sum()
    }

    pub fn rebuild_indices(&mut self) {
        self.item_index.clear();
        for bag in BagType::ALL {
            let (start, hard_end) = bag.gid_range();
            let mut hint = start;
            if let Some(sub) = self.bags.get(&bag) {
                for (&gid, it) in sub {
                    self.item_index.insert(it.item_id, (bag, gid));
                }
                while hint <= hard_end && sub.contains_key(&hint) {
                    hint += 1;
                }
            }
            self.next_free_gid_hints[bag.index()] = hint;
        }
    }

    pub(crate) fn sync_indices_if_needed(&mut self) {
        if self.bags_total_len() != self.item_index.len() {
            self.rebuild_indices();
            return;
        }
        for bag in BagType::ALL {
            let hint = self.next_free_gid_hints[bag.index()];
            let Some(sub) = self.bags.get(&bag) else {
                continue;
            };
            if sub.is_empty() {
                if hint != bag.grid_start() {
                    self.next_free_gid_hints[bag.index()] = bag.grid_start();
                }
                continue;
            }
            if sub.contains_key(&hint) {
                self.rebuild_indices();
                return;
            }
            if let Some((&fgid, fit)) = sub.first_key_value() {
                if self.item_index.get(&fit.item_id) != Some(&(bag, fgid)) {
                    self.rebuild_indices();
                    return;
                }
            }
            if let Some((&lgid, lit)) = sub.last_key_value() {
                if self.item_index.get(&lit.item_id) != Some(&(bag, lgid)) {
                    self.rebuild_indices();
                    return;
                }
            }
        }
    }

    pub(crate) fn insert_at_gid(&mut self, bag_type: BagType, gid: u32, item: BagItem) {
        let item_id = item.item_id;
        let sub = self.bags.entry(bag_type).or_default();
        if let Some(prev) = sub.insert(gid, item) {
            if prev.item_id != item_id
                && self.item_index.get(&prev.item_id) == Some(&(bag_type, gid))
            {
                self.item_index.remove(&prev.item_id);
            }
        }
        self.item_index.insert(item_id, (bag_type, gid));
        let idx = bag_type.index();
        if gid == self.next_free_gid_hints[idx] {
            let hard_end = bag_type.grid_end();
            let mut h = gid.saturating_add(1);
            while h <= hard_end && sub.contains_key(&h) {
                h += 1;
            }
            self.next_free_gid_hints[idx] = h;
        }
    }

    pub(crate) fn remove_at_gid(&mut self, bag_type: BagType, gid: u32) -> Option<BagItem> {
        let removed = self.bags.get_mut(&bag_type)?.remove(&gid)?;
        if self.item_index.get(&removed.item_id) == Some(&(bag_type, gid)) {
            self.item_index.remove(&removed.item_id);
        }
        let idx = bag_type.index();
        if gid >= bag_type.grid_start() && gid < self.next_free_gid_hints[idx] {
            self.next_free_gid_hints[idx] = gid;
        }
        Some(removed)
    }

    pub fn count_by_template(&self, template_id: u32) -> u64 {
        let Ok((_, bag_type)) = classify_template_id(template_id) else {
            return 0;
        };
        self.bags.get(&bag_type).map_or(0, |sub| {
            sub.values()
                .filter(|it| it.item_template_id == template_id)
                .map(|it| u64::from(it.item_num))
                .sum()
        })
    }

    pub fn get_by_gid(&self, gid: u32) -> Option<&BagItem> {
        self.bags.get(&BagType::from_gid(gid)?)?.get(&gid)
    }

    pub fn get_mut_by_gid(&mut self, gid: u32) -> Option<&mut BagItem> {
        self.bags.get_mut(&BagType::from_gid(gid)?)?.get_mut(&gid)
    }

    fn scan_by_item_id(&self, item_id: u64) -> Option<(BagType, &BagItem)> {
        self.bags.iter().find_map(|(&bt, sub)| {
            sub.values()
                .find(|it| it.item_id == item_id)
                .map(|it| (bt, it))
        })
    }

    pub fn get_by_item_id(&self, item_id: u64) -> Option<(BagType, &BagItem)> {
        if let Some(&(bt, gid)) = self.item_index.get(&item_id) {
            if let Some(it) = self.bags.get(&bt).and_then(|sub| sub.get(&gid)) {
                if it.item_id == item_id {
                    return Some((bt, it));
                }
            }
            return self.scan_by_item_id(item_id);
        }
        if self.bags_total_len() != self.item_index.len() {
            return self.scan_by_item_id(item_id);
        }
        None
    }

    pub fn get_mut_by_item_id(&mut self, item_id: u64) -> Option<(BagType, &mut BagItem)> {
        if let Some(&(bt, gid)) = self.item_index.get(&item_id) {
            let valid = self
                .bags
                .get(&bt)
                .and_then(|sub| sub.get(&gid))
                .is_some_and(|it| it.item_id == item_id);
            if valid {
                return self
                    .bags
                    .get_mut(&bt)
                    .and_then(|sub| sub.get_mut(&gid))
                    .map(|it| (bt, it));
            }
            self.rebuild_indices();
        } else if self.bags_total_len() != self.item_index.len() {
            self.rebuild_indices();
        } else {
            return None;
        }
        let &(bt, gid) = self.item_index.get(&item_id)?;
        self.bags
            .get_mut(&bt)
            .and_then(|sub| sub.get_mut(&gid))
            .map(|it| (bt, it))
    }

    pub fn find_first_by_template(&self, template_id: u32) -> Option<&BagItem> {
        let (_, bag_type) = classify_template_id(template_id).ok()?;
        self.bags
            .get(&bag_type)?
            .values()
            .find(|it| it.item_template_id == template_id)
    }

    pub fn next_free_gid(&self, bag_type: BagType) -> Result<u32> {
        let (start, hard_end) = bag_type.gid_range();
        let max_grids = self
            .grid_max_num
            .get(&bag_type)
            .copied()
            .unwrap_or_else(|| bag_type.default_max_grids());
        let sub = self
            .bags
            .get(&bag_type)
            .ok_or_else(|| PlayerError::InvalidParameter("missing sub-bag".into()))?;
        if sub.len() as u32 >= max_grids {
            return Err(PlayerError::BagFull {
                bag_type: bag_type.vnsg2_key(),
                max_grids,
            });
        }
        if sub.is_empty() {
            return Ok(start);
        }
        let cap_end = start
            .saturating_add(max_grids.saturating_sub(1))
            .min(hard_end);
        let hint = self.next_free_gid_hints[bag_type.index()].max(start);
        if hint <= cap_end && !sub.contains_key(&hint) {
            return Ok(hint);
        }
        let wrap_end = hint.min(cap_end.saturating_add(1));
        (start..wrap_end)
            .chain(hint..=cap_end)
            .find(|cand| !sub.contains_key(cand))
            .ok_or(PlayerError::BagFull {
                bag_type: bag_type.vnsg2_key(),
                max_grids,
            })
    }

    pub fn insert_instance(&mut self, mut item: BagItem) -> Result<BagItem> {
        let (_, bag_type) = classify_template_id(item.item_template_id)?;
        if bag_type.is_template_stackable(item.item_template_id) {
            if let Some(existing) = self.bags.get_mut(&bag_type).and_then(|sub| {
                sub.values_mut()
                    .find(|it| it.item_template_id == item.item_template_id)
            }) {
                existing.item_num = existing.item_num.saturating_add(item.item_num.max(1));
                return Ok(existing.clone());
            }
        }
        item.gid = self.next_free_gid(bag_type)?;
        self.insert_at_gid(bag_type, item.gid, item.clone());
        Ok(item)
    }

    pub fn expand_bag_grids(&mut self, bag_type: BagType, add_grids: u32, add_times: u32) {
        let hard_cap = bag_type.grid_end() - bag_type.grid_start() + 1;
        let max_entry = self
            .grid_max_num
            .entry(bag_type)
            .or_insert_with(|| bag_type.default_max_grids());
        *max_entry = max_entry.saturating_add(add_grids).min(hard_cap);
        let times_entry = self.grid_open_times.entry(bag_type).or_insert(0);
        *times_entry = times_entry.saturating_add(add_times);
    }

    pub fn to_bag_update_payload(delta: &BagDelta) -> JsonValue {
        delta.to_bag_update_payload()
    }
    pub fn to_vnsg2_bag_info(&self) -> JsonValue {
        self.to_vnsg2_bag_info_filtered(false)
    }
    pub fn to_vnsg2_tm_bag_info(&self) -> JsonValue {
        self.to_vnsg2_bag_info_filtered(true)
    }

    fn to_vnsg2_bag_info_filtered(&self, include_tm_warehouse: bool) -> JsonValue {
        let mut root = BTreeMap::new();
        root.insert(
            "daily_use".into(),
            JsonValue::Object(
                self.daily_use
                    .iter()
                    .map(|(tid, c)| (tid.to_string(), JsonValue::from(*c)))
                    .collect(),
            ),
        );

        let (mut grid_start, mut grid_max, mut grid_open) =
            (BTreeMap::new(), BTreeMap::new(), BTreeMap::new());
        for bag in BagType::ALL {
            let key = bag.vnsg2_key();
            grid_start.insert(key.into(), JsonValue::from(bag.grid_start()));
            grid_max.insert(
                key.into(),
                JsonValue::from(
                    self.grid_max_num
                        .get(&bag)
                        .copied()
                        .unwrap_or_else(|| bag.default_max_grids()),
                ),
            );
            grid_open.insert(
                key.into(),
                JsonValue::from(self.grid_open_times.get(&bag).copied().unwrap_or(0)),
            );

            let mut sub_obj = BTreeMap::new();
            if bag != BagType::WareHouse || include_tm_warehouse {
                if let Some(sub) = self.bags.get(&bag) {
                    for (gid, item) in sub {
                        if !(include_tm_warehouse
                            && bag == BagType::Item
                            && matches!(item.item_template_id, 20911 | 21000))
                        {
                            sub_obj.insert(gid.to_string(), item.to_wire_json());
                        }
                    }
                }
            }
            root.insert(key.into(), JsonValue::Object(sub_obj));
        }

        root.insert("gridStart".into(), JsonValue::Object(grid_start));
        root.insert("gridMaxNum".into(), JsonValue::Object(grid_max));
        root.insert("gridOpenTimes".into(), JsonValue::Object(grid_open));
        Self::hydrate_bag_info_subtables(&mut root);
        JsonValue::Object(root)
    }

    /// Hydrates all VNSG2 & classic equipment/bag sub-tables (`arm`, `treas`, `treasure`,
    /// `godarm`, `god_arm`, `fightSoul`, `spirit`, `pocket`, `brochure`, `tally`, `chariot`,
    /// `pet`, `awake`, `god_animal`, `top_animal`, `props`, `item`, etc.) and mirrors their
    /// grid metadata so opponent/arena/ranking formation inspection never hits nil sub-tables.
    pub fn hydrate_bag_info_subtables(root: &mut BTreeMap<String, JsonValue>) {
        const ALIASES: &[(&str, &str)] = &[
            ("props", "item"),
            ("heroFrag", "soul"),
            ("treas", "treasure"),
            ("armFrag", "fragment"),
            ("awakeFrag", "awake_fragment"),
            ("treasFrag", "treasure_fragment"),
            ("petFrag", "pet_fragment"),
            ("godarm", "god_arm"),
            ("godarmFrag", "god_arm_fragment"),
            ("fightSoul", "spirit"),
            ("pocket", "brochure"),
            ("tally", "bingfu_fragment"),
            ("tallyFrag", "bingfu_fragment"),
            ("rune", "gem"),
            ("godanimal", "god_animal"),
            ("godAnimal", "god_animal"),
            ("topanimal", "top_animal"),
            ("topAnimal", "top_animal"),
            ("counsellor_arm", "counsellor_equip"),
            ("counsellor_arm_fragment", "counsellor_equip_fragment"),
            ("job_skill_fragment", "jobskill_fragment"),
            ("bag_ware_house", "ware_house"),
        ];

        for bag in BagType::ALL {
            root.entry(bag.vnsg2_key().into())
                .or_insert_with(JsonValue::empty_object);
        }
        for &(alias, src) in ALIASES {
            let val = root
                .get(src)
                .cloned()
                .unwrap_or_else(JsonValue::empty_object);
            root.entry(alias.into()).or_insert(val);
        }
        for empty_sub in ["dress", "chariot", "chariotFrag"] {
            root.entry(empty_sub.into())
                .or_insert_with(JsonValue::empty_object);
        }
        root.entry("daily_use".into())
            .or_insert_with(JsonValue::empty_object);

        for (meta_key, default_fn) in [
            ("gridStart", BagType::grid_start as fn(BagType) -> u32),
            (
                "gridMaxNum",
                BagType::default_max_grids as fn(BagType) -> u32,
            ),
        ] {
            let mut meta = root
                .get(meta_key)
                .and_then(JsonValue::as_object)
                .cloned()
                .unwrap_or_default();
            for bag in BagType::ALL {
                meta.entry(bag.vnsg2_key().into())
                    .or_insert_with(|| JsonValue::from(default_fn(bag)));
            }
            for &(alias, src) in ALIASES {
                if let Some(v) = meta.get(src).cloned() {
                    meta.entry(alias.into()).or_insert(v);
                }
            }
            meta.entry("chariot".into())
                .or_insert_with(|| JsonValue::from(200u32));
            root.insert(meta_key.into(), JsonValue::Object(meta));
        }

        let mut open_meta = root
            .get("gridOpenTimes")
            .and_then(JsonValue::as_object)
            .cloned()
            .unwrap_or_default();
        for bag in BagType::ALL {
            open_meta
                .entry(bag.vnsg2_key().into())
                .or_insert_with(|| JsonValue::from(0u32));
        }
        for &(alias, src) in ALIASES {
            if let Some(v) = open_meta.get(src).cloned() {
                open_meta.entry(alias.into()).or_insert(v);
            }
        }
        open_meta
            .entry("chariot".into())
            .or_insert_with(|| JsonValue::from(0u32));
        root.insert("gridOpenTimes".into(), JsonValue::Object(open_meta));
    }

    pub fn to_storage_json(&self) -> JsonValue {
        let (mut grid_max, mut grid_open, mut bags_obj) =
            (BTreeMap::new(), BTreeMap::new(), BTreeMap::new());
        for bag in BagType::ALL {
            let key = bag.vnsg2_key();
            grid_max.insert(
                key.into(),
                JsonValue::from(
                    self.grid_max_num
                        .get(&bag)
                        .copied()
                        .unwrap_or_else(|| bag.default_max_grids()),
                ),
            );
            grid_open.insert(
                key.into(),
                JsonValue::from(self.grid_open_times.get(&bag).copied().unwrap_or(0)),
            );
            if let Some(sub) = self.bags.get(&bag).filter(|s| !s.is_empty()) {
                bags_obj.insert(
                    key.into(),
                    JsonValue::Object(
                        sub.iter()
                            .map(|(gid, it)| (gid.to_string(), it.to_wire_json()))
                            .collect(),
                    ),
                );
            }
        }
        jobj! {
            "daily_use" => JsonValue::Object(self.daily_use.iter().map(|(tid, c)| (tid.to_string(), JsonValue::from(*c))).collect()),
            "grid_max_num" => JsonValue::Object(grid_max),
            "grid_open_times" => JsonValue::Object(grid_open),
            "bags" => JsonValue::Object(bags_obj),
        }
    }

    pub fn from_storage_json(val: &JsonValue) -> Result<Self> {
        let mut state = Self::new();
        let r = JsonObjReader::new(val, "InventoryState")?;
        if let Some(daily) = r.opt_obj("daily_use")? {
            for (k, v) in daily {
                let tid: u32 = k
                    .parse()
                    .map_err(|_| PlayerError::Json(format!("invalid daily_use key '{k}'")))?;
                let num = v
                    .as_u64()
                    .and_then(|n| u32::try_from(n).ok())
                    .ok_or_else(|| PlayerError::Json("invalid daily_use count".into()))?;
                state.daily_use.insert(tid, num);
            }
        }
        for (field, is_max) in [("grid_open_times", false), ("grid_max_num", true)] {
            if let Some(obj) = r.opt_obj(field)? {
                for (k, v) in obj {
                    if let (Some(bt), Some(n)) = (
                        BagType::from_key(k),
                        v.as_u64().and_then(|x| u32::try_from(x).ok()),
                    ) {
                        if is_max {
                            let extra = state.grid_open_times.get(&bt).copied().unwrap_or(0)
                                * bt.buy_storage_step().unwrap_or(0);
                            let cap = bt.grid_end() - bt.grid_start() + 1;
                            let floor = bt.default_max_grids().saturating_add(extra).min(cap);
                            state.grid_max_num.insert(bt, n.max(floor));
                        } else {
                            state.grid_open_times.insert(bt, n);
                        }
                    }
                }
            }
        }
        if let Some(bags_obj) = r.opt_obj("bags")? {
            for (k, sub_val) in bags_obj {
                let bt = BagType::from_key(k)
                    .ok_or_else(|| PlayerError::Json(format!("unknown sub-bag key '{k}'")))?;
                let sub_map = sub_val
                    .as_object()
                    .ok_or_else(|| PlayerError::Json(format!("sub-bag '{k}' must be object")))?;
                let target = state.bags.entry(bt).or_default();
                for (gid_str, item_val) in sub_map {
                    let gid: u32 = gid_str
                        .parse()
                        .map_err(|_| PlayerError::Json(format!("invalid gid '{gid_str}'")))?;
                    let mut item = BagItem::from_json(item_val)?;
                    item.gid = gid;
                    target.insert(gid, item);
                }
            }
        }
        state.rebuild_indices();
        Ok(state)
    }
}
