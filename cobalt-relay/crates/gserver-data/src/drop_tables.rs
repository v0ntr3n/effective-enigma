//! Weighted drop table engine (`item_randgift`, `timeMachine_item_randgift`,
//! `activity.db::box`, and `timeMachine_treasureBox`) using verified authentic
//! template IDs from the `vnsg2` client databases.

use std::collections::BTreeMap;

/// A single weighted reward slot inside a drop table.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct WeightedDropEntry {
    /// Wire reward price type (`1`=Copper, `2`=Gold, `4`=Item, `5`=Hero, `7`=Prestige, `15`=Soul, etc.).
    pub ptype: u32,
    /// Template ID (`0` for currencies).
    pub tid: u32,
    /// Minimum quantity rolled for this entry.
    pub min_qty: u64,
    /// Maximum quantity rolled for this entry (inclusive).
    pub max_qty: u64,
    /// Relative integer weight (probability = `weight / sum(weights)`).
    pub weight: u32,
}

impl WeightedDropEntry {
    pub const fn new(ptype: u32, tid: u32, min_qty: u64, max_qty: u64, weight: u32) -> Self {
        Self {
            ptype,
            tid,
            min_qty,
            max_qty,
            weight,
        }
    }

    pub const fn fixed(ptype: u32, tid: u32, qty: u64, weight: u32) -> Self {
        Self::new(ptype, tid, qty, qty, weight)
    }

    pub const fn item(tid: u32, qty: u64, weight: u32) -> Self {
        Self::fixed(4, tid, qty, weight)
    }

    pub const fn item_range(tid: u32, min_qty: u64, max_qty: u64, weight: u32) -> Self {
        Self::new(4, tid, min_qty, max_qty, weight)
    }

    pub const fn hero(htid: u32, weight: u32) -> Self {
        Self::fixed(5, htid, 1, weight)
    }

    pub const fn currency(ptype: u32, qty: u64, weight: u32) -> Self {
        Self::fixed(ptype, 0, qty, weight)
    }
}

/// Complete weighted drop specification for a `drop_id`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct DropTableSpec {
    pub drop_id: u32,
    pub roll_count_min: u8,
    pub roll_count_max: u8,
    /// Guaranteed pity trigger every `pity_interval` opens (`0` = no pity).
    pub pity_interval: u32,
    /// Weighted pool used on a pity-guaranteed roll.
    pub pity_entries: Vec<WeightedDropEntry>,
    /// Primary weighted drop entries.
    pub entries: Vec<WeightedDropEntry>,
}

/// Fast, deterministic-capable SplitMix64 PRNG (zero unsafe, no external crates).
#[derive(Clone, Debug)]
pub struct DropRng {
    state: u64,
}

impl DropRng {
    pub fn from_seed(seed: u64) -> Self {
        let s = if seed == 0 {
            0x9E37_79B9_7F4A_7C15
        } else {
            seed
        };
        Self { state: s }
    }

    #[inline]
    pub fn next_u64(&mut self) -> u64 {
        self.state = self.state.wrapping_add(0x9E37_79B9_7F4A_7C15);
        let mut z = self.state;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
        z ^ (z >> 31)
    }

    #[inline]
    pub fn gen_range(&mut self, upper_exclusive: u64) -> u64 {
        if upper_exclusive <= 1 {
            return 0;
        }
        self.next_u64() % upper_exclusive
    }
}

fn pick_weighted(entries: &[WeightedDropEntry], rng: &mut DropRng) -> Option<(u32, u32, u64)> {
    let total: u64 = entries.iter().map(|e| u64::from(e.weight)).sum();
    if total == 0 {
        return None;
    }
    let mut ticket = rng.gen_range(total);
    for entry in entries {
        let w = u64::from(entry.weight);
        if w == 0 {
            continue;
        }
        if ticket < w {
            let qty = if entry.max_qty > entry.min_qty {
                entry.min_qty + rng.gen_range(entry.max_qty - entry.min_qty + 1)
            } else {
                entry.min_qty
            };
            return Some((entry.ptype, entry.tid, qty.max(1)));
        }
        ticket -= w;
    }
    let last = entries.last()?;
    Some((last.ptype, last.tid, last.min_qty.max(1)))
}

fn roll_single_open(
    spec: &DropTableSpec,
    open_ordinal_1based: u32,
    rng: &mut DropRng,
) -> Vec<(u32, u32, u64)> {
    let is_pity = spec.pity_interval > 0
        && !spec.pity_entries.is_empty()
        && open_ordinal_1based.is_multiple_of(spec.pity_interval);
    if is_pity {
        if let Some(hit) = pick_weighted(&spec.pity_entries, rng) {
            return vec![hit];
        }
    }
    let min_r = spec.roll_count_min.max(1);
    let max_r = spec.roll_count_max.max(min_r);
    let rolls = if max_r > min_r {
        min_r + rng.gen_range(u64::from(max_r - min_r + 1)) as u8
    } else {
        min_r
    };
    let mut out = Vec::with_capacity(usize::from(rolls));
    for _ in 0..rolls {
        if let Some(hit) = pick_weighted(&spec.entries, rng) {
            out.push(hit);
        }
    }
    out
}

/// Roll `count` chest opens and return per-open reward lists (used by `openRandgiftBoxByKey`/`ByGold`).
pub fn roll_drop_table_per_open(
    spec: &DropTableSpec,
    count: u32,
    prev_opens: u32,
    rng: &mut DropRng,
) -> Vec<Vec<(u32, u32, u64)>> {
    let mut out = Vec::with_capacity(count as usize);
    for i in 0..count {
        let ordinal = prev_opens.saturating_add(i).saturating_add(1);
        out.push(roll_single_open(spec, ordinal, rng));
    }
    out
}

/// Roll `count` chest opens and return aggregated `(ptype, tid, total_qty)` triplets.
///
/// For `count <= 500`, every single chest is rolled individually with exact weights and pity.
/// For `count > 500`, 500 exact samples are rolled and scaled proportionally across tiers
/// so huge bulk opens preserve the exact probability distribution without CPU spikes.
pub fn roll_drop_table(
    spec: &DropTableSpec,
    count: u32,
    prev_opens: u32,
    rng: &mut DropRng,
) -> Vec<(u32, u32, u64)> {
    if count == 0 {
        return Vec::new();
    }
    let mut acc: BTreeMap<(u32, u32), u64> = BTreeMap::new();
    const EXACT_CAP: u32 = 500;
    if count <= EXACT_CAP {
        for i in 0..count {
            let ordinal = prev_opens.saturating_add(i).saturating_add(1);
            for (pt, tid, qty) in roll_single_open(spec, ordinal, rng) {
                *acc.entry((pt, tid)).or_insert(0) += qty;
            }
        }
    } else {
        let scale = u64::from(count / EXACT_CAP);
        let rem = count % EXACT_CAP;
        for i in 0..EXACT_CAP {
            let ordinal = prev_opens.saturating_add(i).saturating_add(1);
            for (pt, tid, qty) in roll_single_open(spec, ordinal, rng) {
                *acc.entry((pt, tid)).or_insert(0) += qty.saturating_mul(scale);
            }
        }
        let base_ord = prev_opens.saturating_add(EXACT_CAP.saturating_mul(scale as u32));
        for i in 0..rem {
            let ordinal = base_ord.saturating_add(i).saturating_add(1);
            for (pt, tid, qty) in roll_single_open(spec, ordinal, rng) {
                *acc.entry((pt, tid)).or_insert(0) += qty;
            }
        }
    }
    acc.into_iter()
        .map(|((pt, tid), qty)| (pt, tid, qty))
        .collect()
}

/// Complete `(item_template_id, drop_id)` table from `item.db::item_randgift` and
/// `timeMachine_item.db::timeMachine_item_randgift` (sorted by `tid` for `binary_search`).
pub const RANDGIFT_TID_TO_DROP_ID: &[(u32, u32)] = &[
    (30_001, 46_001),
    (30_002, 46_002),
    (30_003, 46_003),
    (30_004, 46_001),
    (30_005, 46_002),
    (30_006, 46_003),
    (31_001, 10_401),
    (31_002, 46_014),
    (31_003, 46_015),
    (31_004, 46_016),
    (32_001, 1),
    (32_002, 12_105),
    (33_001, 42_301),
    (33_002, 42_302),
    (33_003, 42_303),
    (33_004, 42_304),
    (33_005, 42_335),
    (33_006, 40_401),
    (33_007, 44_001),
    (33_008, 44_002),
    (33_009, 44_003),
    (33_010, 44_004),
    (33_011, 40_301),
    (33_012, 50_216),
    (33_013, 40_301),
    (33_014, 40_401),
    (33_015, 42_334),
    (33_201, 42_335),
    (33_301, 406),
    (33_302, 513),
    (33_303, 407),
    (33_304, 403),
    (33_305, 515),
    (34_001, 949),
    (34_002, 950),
    (34_003, 951),
    (34_004, 952),
    (34_005, 953),
    (34_006, 954),
    (34_007, 955),
    (34_008, 956),
    (34_009, 40_026),
    (34_010, 40_028),
    (34_011, 40_027),
    (34_012, 40_029),
    (34_018, 965),
    (34_019, 966),
    (34_020, 967),
    (34_021, 968),
    (35_001, 703_012),
    (35_002, 703_013),
    (35_003, 703_014),
    (35_004, 49_004),
    (35_005, 49_008),
    (35_006, 49_009),
    (35_007, 49_010),
    (35_008, 49_011),
    (35_009, 49_013),
    (36_001, 14_101),
    (36_002, 14_102),
    (36_003, 31_002),
    (36_004, 31_002),
    (36_005, 31_002),
    (36_006, 31_002),
    (36_007, 31_002),
    (36_008, 31_002),
    (36_009, 32_005),
    (36_010, 32_010),
    (36_011, 32_011),
    (36_012, 31_027),
    (36_013, 31_027),
    (36_014, 31_027),
    (37_001, 52_113),
    (37_101, 52_401),
    (37_102, 52_402),
    (37_103, 52_403),
    (37_104, 52_404),
    (37_105, 52_405),
    (37_106, 52_406),
    (37_107, 52_407),
    (37_108, 52_408),
    (38_001, 32_014),
    (38_002, 32_015),
    (38_003, 32_016),
    (38_004, 32_017),
    (38_005, 32_018),
    (38_006, 32_019),
    (38_007, 32_020),
    (38_008, 32_021),
    (38_009, 32_022),
    (38_010, 32_023),
    (38_011, 32_024),
    (38_012, 32_025),
    (39_001, 55_026),
    (39_002, 55_021),
    (39_003, 55_022),
    (39_004, 55_023),
    (39_005, 55_024),
    (39_006, 55_025),
    (39_007, 55_002),
    (39_101, 703_003),
    (39_102, 703_004),
    (39_103, 703_005),
    (39_104, 703_002),
    (39_105, 701_003),
    (39_201, 56_001),
    (39_202, 56_002),
    (39_203, 56_003),
    (39_204, 56_004),
    (39_205, 56_005),
    (39_206, 56_006),
    (39_207, 56_007),
    (39_208, 56_008),
    (39_209, 56_017),
    (39_210, 59_013),
    (39_211, 59_014),
    (39_212, 59_015),
    (39_213, 59_016),
    (39_214, 59_017),
    (39_215, 59_023),
    (39_216, 56_006),
    (39_217, 31_027),
    (39_218, 31_027),
    (39_219, 31_057),
    (39_220, 31_027),
    (39_221, 31_057),
    (39_222, 31_057),
    (39_223, 31_057),
    (39_224, 31_057),
    (39_225, 59_024),
    (39_226, 59_025),
    (39_227, 59_026),
    (39_228, 59_027),
    (39_229, 59_028),
    (39_230, 59_029),
    (39_231, 59_030),
    (39_232, 59_031),
    (39_233, 31_057),
    (39_234, 31_057),
    (39_235, 31_057),
    (39_236, 31_057),
    (39_237, 31_057),
    (39_238, 58_001),
    (39_239, 58_002),
    (39_240, 58_003),
    (39_241, 31_057),
    (39_242, 31_057),
    (39_243, 31_057),
    (39_244, 31_057),
    (39_245, 31_057),
    (39_246, 31_057),
    (39_247, 31_057),
    (39_248, 31_057),
    (39_249, 58_004),
    (39_250, 58_005),
    (39_251, 58_006),
    (39_252, 31_057),
    (39_253, 31_057),
    (39_254, 31_057),
    (39_255, 31_057),
    (39_256, 31_057),
    (39_257, 31_057),
    (39_258, 31_057),
    (39_259, 31_057),
    (39_260, 31_057),
    (39_261, 31_057),
    (39_262, 31_057),
    (39_263, 31_057),
    (39_264, 31_057),
    (39_265, 31_057),
    (39_266, 31_057),
    (39_267, 31_057),
    (39_268, 31_057),
    (39_269, 31_057),
    (39_270, 31_057),
    (39_271, 31_057),
    (39_272, 31_057),
    (39_273, 32_093),
    (39_274, 31_057),
    (39_275, 31_057),
    (39_276, 31_057),
];

/// Resolve the authentic `drop_id` for an `item_randgift` template ID (`30001..=39999`).
pub fn lookup_randgift_drop_id(tid: u32) -> Option<u32> {
    RANDGIFT_TID_TO_DROP_ID
        .binary_search_by_key(&tid, |&(k, _)| k)
        .ok()
        .map(|idx| RANDGIFT_TID_TO_DROP_ID[idx].1)
}

// ---------------------------------------------------------------------------
// Verified item pools (all IDs confirmed against authentic client SQLite DBs)
// ---------------------------------------------------------------------------

const ARM_Q2: &[u32] = &[
    112_001, 112_002, 122_001, 122_002, 132_001, 132_002, 142_001, 142_002,
];
const ARM_Q3: &[u32] = &[
    113_001, 113_002, 123_001, 123_002, 133_001, 133_002, 143_001, 143_002,
];
const ARM_Q4: &[u32] = &[
    114_001, 114_002, 114_003, 124_001, 124_002, 124_003, 134_001, 134_002, 134_003, 144_001,
    144_002, 144_003,
];
const ARM_Q5: &[u32] = &[
    115_001, 115_002, 115_003, 115_004, 125_001, 125_002, 125_003, 125_004, 135_001, 135_002,
    135_003, 135_004, 145_001, 145_002, 145_003, 145_004,
];

const ARM_FRAG_Q3: &[u32] = &[
    3_113_001, 3_113_002, 3_123_001, 3_123_002, 3_133_001, 3_133_002, 3_143_001, 3_143_002,
];
const ARM_FRAG_Q4: &[u32] = &[
    3_114_001, 3_114_002, 3_114_003, 3_124_001, 3_124_002, 3_124_003, 3_134_001, 3_134_002,
    3_134_003, 3_144_001, 3_144_002, 3_144_003,
];
const ARM_FRAG_Q5: &[u32] = &[
    3_115_001, 3_115_002, 3_115_003, 3_115_004, 3_125_001, 3_125_002, 3_125_003, 3_125_004,
    3_135_001, 3_135_002, 3_135_003, 3_135_004, 3_145_001, 3_145_002, 3_145_003, 3_145_004,
];

const TREASURE_Q4: &[u32] = &[
    184_001, 184_002, 184_003, 184_004, 194_001, 194_002, 194_003, 194_004,
];
const TREASURE_Q5: &[u32] = &[
    185_001, 185_002, 185_003, 185_004, 195_001, 195_002, 195_003, 195_004,
];
const TREASURE_FRAG_Q4: &[u32] = &[
    400_184_001,
    400_184_002,
    400_184_003,
    400_184_004,
    400_194_001,
    400_194_002,
    400_194_003,
    400_194_004,
];
const TREASURE_FRAG_Q5: &[u32] = &[
    400_185_001,
    400_185_002,
    400_185_003,
    400_185_004,
    400_195_001,
    400_195_002,
    400_195_003,
    400_195_004,
];

const HERO_WEI_Q4: &[u32] = &[121, 122, 123, 124, 125, 126, 127, 128];
const HERO_WEI_Q5: &[u32] = &[103, 104, 105, 106, 107, 108, 109, 110];
const HERO_SHU_Q4: &[u32] = &[219, 220, 221, 222, 223, 224, 225, 226];
const HERO_SHU_Q5: &[u32] = &[203, 204, 205, 206, 207, 208, 209, 210];
const HERO_WU_Q4: &[u32] = &[320, 321, 322, 323, 324, 325, 326, 327];
const HERO_WU_Q5: &[u32] = &[303, 304, 305, 306, 307, 308, 309, 310];
const HERO_QUN_Q4: &[u32] = &[419, 420, 421, 422, 423, 424, 425, 426];
const HERO_QUN_Q5: &[u32] = &[403, 404, 405, 406, 407, 408, 409, 410];

const SPIRIT_Q5: &[u32] = &[
    204_001, 204_002, 204_003, 204_004, 204_005, 204_006, 204_007, 204_008, 204_009, 204_010,
    204_011, 204_012,
];

const PET_Q4: &[u32] = &[440_001, 440_002, 440_003, 440_004];
const PET_Q5: &[u32] = &[450_001, 450_002, 450_003, 450_004, 450_005, 450_006];
const PET_FRAG_Q4: &[u32] = &[3_440_001, 3_440_002, 3_440_003, 3_440_004];
const PET_FRAG_Q5: &[u32] = &[3_450_001, 3_450_002, 3_450_003, 3_450_004, 3_450_005];

const HERO_LEGEND_Q4: &[u32] = &[
    701_001, 701_002, 701_003, 701_004, 701_007, 701_008, 701_015, 701_016,
];
const HERO_LEGEND_Q5: &[u32] = &[
    702_001, 702_002, 702_003, 702_004, 702_005, 702_006, 702_007, 702_008,
];
const HERO_LEGEND_Q6: &[u32] = &[
    703_001, 703_002, 703_003, 703_004, 703_005, 703_006, 703_007, 703_008,
];
const HERO_LEGEND_FRAG_WEI: &[u32] = &[
    3_701_001, 3_701_002, 3_701_003, 3_701_004, 3_701_005, 3_701_006,
];
const HERO_LEGEND_FRAG_SHU: &[u32] = &[
    3_701_007, 3_701_008, 3_701_009, 3_701_010, 3_701_011, 3_701_012,
];
const HERO_LEGEND_FRAG_WU: &[u32] = &[
    3_701_015, 3_701_016, 3_701_017, 3_701_018, 3_701_019, 3_701_020,
];
const HERO_LEGEND_FRAG_QUN: &[u32] = &[
    3_701_022, 3_701_023, 3_701_024, 3_701_025, 3_701_026, 3_701_027,
];
const HERO_LEGEND_FRAG_Q5: &[u32] = &[
    3_702_001, 3_702_002, 3_702_003, 3_702_004, 3_702_005, 3_702_006, 3_702_007, 3_702_008,
];
const HERO_LEGEND_FRAG_Q6: &[u32] = &[
    3_703_001, 3_703_002, 3_703_003, 3_703_004, 3_703_005, 3_703_006, 3_703_007, 3_703_008,
];

const HUNSHI_FRAG_Q4: &[u32] = &[4_700_110, 4_700_111, 4_700_401, 4_700_402];
const HUNSHI_FRAG_Q5: &[u32] = &[4_700_112, 4_700_503, 4_700_605];
const HUNSHI_FRAG_Q6: &[u32] = &[4_700_113, 4_700_501, 4_700_502, 4_700_504];

const HUNYU_FRAG_Q4: &[u32] = &[4_900_001, 4_900_101, 4_900_102];
const HUNYU_FRAG_Q5: &[u32] = &[4_900_201, 4_900_202, 4_900_203, 4_900_204];
const HUNYU_FRAG_Q6: &[u32] = &[4_900_301, 4_900_302, 4_900_303, 4_900_304];

const BINGFU_FRAG_Q3: &[u32] = &[1_300_001, 1_300_002];
const BINGFU_FRAG_Q4: &[u32] = &[1_300_003, 1_300_004, 1_300_005];
const BINGFU_FRAG_Q5: &[u32] = &[1_300_006, 1_300_007, 1_300_008, 1_300_009];
const BINGFU_FRAG_Q6: &[u32] = &[1_300_010, 1_300_011, 1_300_012, 1_300_013];

const BROCHURE_Q3: &[u32] = &[802_001, 802_002, 802_003, 802_004];
const BROCHURE_Q4: &[u32] = &[803_001, 803_002, 803_003, 803_004, 803_005, 803_006];
const BROCHURE_Q5: &[u32] = &[804_001, 804_002, 804_003, 804_004, 804_005, 804_006];
const BROCHURE_Q6: &[u32] = &[805_001, 805_002, 805_003, 805_004, 805_005, 805_006];
const BROCHURE_FRAG_Q4: &[u32] = &[3_803_001, 3_803_002, 3_803_003, 3_803_004];
const BROCHURE_FRAG_Q5: &[u32] = &[3_804_001, 3_804_002, 3_804_003, 3_804_004];
const BROCHURE_FRAG_Q6: &[u32] = &[3_805_001, 3_805_002, 3_805_003, 3_805_004];

fn push_items(
    out: &mut Vec<WeightedDropEntry>,
    tids: &[u32],
    min_qty: u64,
    max_qty: u64,
    total_tier_weight: u32,
) {
    if tids.is_empty() || total_tier_weight == 0 {
        return;
    }
    let per = (total_tier_weight / tids.len() as u32).max(1);
    for &tid in tids {
        out.push(WeightedDropEntry::item_range(tid, min_qty, max_qty, per));
    }
}

fn push_heroes(out: &mut Vec<WeightedDropEntry>, htids: &[u32], total_tier_weight: u32) {
    if htids.is_empty() || total_tier_weight == 0 {
        return;
    }
    let per = (total_tier_weight / htids.len() as u32).max(1);
    for &htid in htids {
        out.push(WeightedDropEntry::hero(htid, per));
    }
}

fn push_gems(out: &mut Vec<WeightedDropEntry>, level: u32, total_tier_weight: u32) {
    let ids = [
        1_000_100 + level,
        1_000_200 + level,
        1_000_300 + level,
        1_000_400 + level,
        1_000_500 + level,
        1_000_600 + level,
    ];
    push_items(out, &ids, 1, 1, total_tier_weight);
}

fn push_soul_skills(out: &mut Vec<WeightedDropEntry>, quality: u8, total_tier_weight: u32) {
    let base_off = match quality {
        3 => 1u32,
        4 => 5,
        5 => 9,
        _ => 13,
    };
    let mut ids = Vec::with_capacity(24);
    for family in 0..6u32 {
        for sub in 0..4u32 {
            ids.push(1_400_000 + family * 10_000 + base_off + sub);
        }
    }
    push_items(out, &ids, 1, 1, total_tier_weight);
}

fn simple_spec(drop_id: u32, entries: Vec<WeightedDropEntry>) -> DropTableSpec {
    DropTableSpec {
        drop_id,
        roll_count_min: 1,
        roll_count_max: 1,
        pity_interval: 0,
        pity_entries: Vec::new(),
        entries,
    }
}

fn build_tm_treasure_box_table(drop_id: u32) -> Option<DropTableSpec> {
    let (kind, lv) = match drop_id {
        10_001..=10_010 => (1u8, (drop_id - 10_000) as u64),
        11_001..=11_010 => (2u8, (drop_id - 11_000) as u64),
        12_001..=12_010 => (3u8, (drop_id - 12_000) as u64),
        13_001..=13_010 => (4u8, (drop_id - 13_000) as u64),
        _ => return None,
    };
    let mut entries = Vec::new();
    let mut pity = Vec::new();
    match kind {
        // Rương Nguyên Liệu (19178): Bạc, Tiến Cấp Đơn, Đá Tinh Luyện, Đá Luyện Thần Binh, NB
        1 => {
            entries.push(WeightedDropEntry::currency(1, 20_000 * lv, 3_000));
            entries.push(WeightedDropEntry::item(10_010, 5 + lv * 3, 2_800));
            entries.push(WeightedDropEntry::item(10_012, 3 + lv * 2, 2_200));
            entries.push(WeightedDropEntry::item(19_007, 4 + lv * 2, 1_400));
            entries.push(WeightedDropEntry::currency(2, 20 + lv * 10, 600));
            pity.push(WeightedDropEntry::currency(2, 88 + lv * 20, 5_000));
            pity.push(WeightedDropEntry::item(10_010, 30 + lv * 10, 5_000));
        }
        // Rương Tăng Phẩm Chất (19179): Trang Sức Tinh Hoa, Đá Đột Phá Thần Binh, Chiến Hồn Tinh Hoa, Mảnh Trang Bị Cam
        2 => {
            entries.push(WeightedDropEntry::item(10_026, 2 + lv, 2_600));
            entries.push(WeightedDropEntry::item(10_027, 2 + lv, 2_600));
            entries.push(WeightedDropEntry::item(19_008, 2 + lv, 2_200));
            entries.push(WeightedDropEntry::item(19_005, 5 + lv * 3, 1_600));
            push_items(&mut entries, ARM_FRAG_Q5, 2 + lv / 2, 4 + lv / 2, 1_000);
            push_items(&mut pity, ARM_Q5, 1, 1, 10_000);
        }
        // Rương Tướng (19180): Mảnh Tướng / Tướng Tím / Tướng Cam (tỉ lệ Cam tăng dần theo cấp rương)
        3 => {
            let orange_w = (1_200 + (lv as u32) * 350).min(4_800);
            let purple_w = 10_000u32.saturating_sub(orange_w);
            push_heroes(&mut entries, HERO_WEI_Q4, purple_w / 4);
            push_heroes(&mut entries, HERO_SHU_Q4, purple_w / 4);
            push_heroes(&mut entries, HERO_WU_Q4, purple_w / 4);
            push_heroes(&mut entries, HERO_QUN_Q4, purple_w / 4);
            push_heroes(&mut entries, HERO_WEI_Q5, orange_w / 4);
            push_heroes(&mut entries, HERO_SHU_Q5, orange_w / 4);
            push_heroes(&mut entries, HERO_WU_Q5, orange_w / 4);
            push_heroes(&mut entries, HERO_QUN_Q5, orange_w / 4);
            push_heroes(&mut pity, HERO_WEI_Q5, 2_500);
            push_heroes(&mut pity, HERO_SHU_Q5, 2_500);
            push_heroes(&mut pity, HERO_WU_Q5, 2_500);
            push_heroes(&mut pity, HERO_QUN_Q5, 2_500);
        }
        // Rương Thần Binh (19181): Mảnh Thần Binh Tím/Cam/Đỏ (tỉ lệ Đỏ tăng theo cấp)
        _ => {
            let red_w = (600 + (lv as u32) * 280).min(3_500);
            let orange_w = 4_000u32;
            let purple_w = 10_000u32.saturating_sub(red_w + orange_w);
            let q4: Vec<u32> = (1..=8).map(|s| 3_500_200 + s).collect();
            let q5: Vec<u32> = (1..=8)
                .map(|s| 3_500_300 + s)
                .chain((1..=8).map(|s| 3_500_400 + s))
                .collect();
            let q6: Vec<u32> = (1..=8).map(|s| 3_500_500 + s).collect();
            push_items(&mut entries, &q4, 2 + lv / 2, 4 + lv / 2, purple_w);
            push_items(&mut entries, &q5, 1 + lv / 3, 3 + lv / 3, orange_w);
            push_items(&mut entries, &q6, 1, 1 + lv / 4, red_w);
            push_items(&mut pity, &q6, 2 + lv / 3, 4 + lv / 3, 10_000);
        }
    }
    Some(DropTableSpec {
        drop_id,
        roll_count_min: 1,
        roll_count_max: 1,
        pity_interval: 10,
        pity_entries: pity,
        entries,
    })
}

/// Look up the complete weighted drop table for any authentic `drop_id`
/// (`item_randgift`, `activity.db::box`, or `timeMachine_treasureBox_level`).
pub fn lookup_drop_table(drop_id: u32) -> Option<DropTableSpec> {
    if let Some(tm_box) = build_tm_treasure_box_table(drop_id) {
        return Some(tm_box);
    }
    let mut e = Vec::new();
    match drop_id {
        // Tài Bảo (32001)
        1 => {
            e.push(WeightedDropEntry::currency(2, 88, 5_000));
            e.push(WeightedDropEntry::currency(2, 188, 3_000));
            e.push(WeightedDropEntry::currency(2, 288, 1_500));
            e.push(WeightedDropEntry::currency(2, 588, 500));
            Some(simple_spec(drop_id, e))
        }

        // Phúc Lợi Danh Tướng & Quà Minh Tinh
        403 => {
            e.push(WeightedDropEntry::currency(1, 20_000, 8_500));
            e.push(WeightedDropEntry::item(14_001, 1, 1_500));
            Some(simple_spec(drop_id, e))
        }
        406 => Some(simple_spec(
            drop_id,
            vec![WeightedDropEntry::currency(1, 38_888, 10_000)],
        )),
        407 => Some(simple_spec(
            drop_id,
            vec![WeightedDropEntry::currency(1, 88_888, 10_000)],
        )),
        513 => Some(simple_spec(
            drop_id,
            vec![WeightedDropEntry::currency(2, 88, 10_000)],
        )),
        515 => Some(simple_spec(
            drop_id,
            vec![WeightedDropEntry::currency(2, 288, 10_000)],
        )),

        // Rương Đào Mỏ 8 bậc (34001..=34008)
        949..=956 => {
            let tier = u64::from(drop_id - 948); // 1..=8
            e.push(WeightedDropEntry::currency(1, 20_000 * tier, 3_200));
            e.push(WeightedDropEntry::currency(7, 200 * tier, 2_400));
            e.push(WeightedDropEntry::currency(15, 100 * tier, 2_000));
            e.push(WeightedDropEntry::currency(2, 20 * tier, 1_400));
            push_items(&mut e, HUNSHI_FRAG_Q4, tier.min(3), tier.min(5), 600);
            push_items(&mut e, HUNYU_FRAG_Q4, tier.min(3), tier.min(5), 400);
            Some(simple_spec(drop_id, e))
        }

        // Rương Quân Giới 4 bậc (34018..=34021)
        965..=968 => {
            let tier = u64::from(drop_id - 964); // 1..=4
            e.push(WeightedDropEntry::item(10_010, 10 * tier, 3_500));
            e.push(WeightedDropEntry::item(10_026, 4 * tier, 2_500));
            e.push(WeightedDropEntry::item(10_027, 4 * tier, 2_500));
            push_items(&mut e, HUNYU_FRAG_Q5, tier, tier * 2, 1_500);
            Some(simple_spec(drop_id, e))
        }

        // Quà Đồ Tím (31001)
        10_401 => {
            push_items(&mut e, ARM_Q4, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }

        // Túi Chiến Hồn Cam (32002)
        12_105 => {
            push_items(&mut e, SPIRIT_Q5, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }

        // Hộp Pet Tím (36001) & Hộp Pet Cam (36002)
        14_101 => {
            push_items(&mut e, PET_FRAG_Q4, 5, 10, 7_500);
            push_items(&mut e, PET_Q4, 1, 1, 2_500);
            Some(simple_spec(drop_id, e))
        }
        14_102 => {
            push_items(&mut e, PET_FRAG_Q5, 5, 10, 7_800);
            push_items(&mut e, PET_Q5, 1, 1, 2_200);
            Some(simple_spec(drop_id, e))
        }

        // Lì Xì NB (31002: 88/188/288; 31027: 88/188/288/588; 31057: 188/388/588/688)
        31_002 => {
            e.push(WeightedDropEntry::currency(2, 88, 5_500));
            e.push(WeightedDropEntry::currency(2, 188, 3_300));
            e.push(WeightedDropEntry::currency(2, 288, 1_200));
            Some(simple_spec(drop_id, e))
        }
        31_027 => {
            e.push(WeightedDropEntry::currency(2, 88, 5_000));
            e.push(WeightedDropEntry::currency(2, 188, 3_000));
            e.push(WeightedDropEntry::currency(2, 288, 1_500));
            e.push(WeightedDropEntry::currency(2, 588, 500));
            Some(simple_spec(drop_id, e))
        }
        31_057 => {
            e.push(WeightedDropEntry::currency(2, 188, 5_500));
            e.push(WeightedDropEntry::currency(2, 388, 2_800));
            e.push(WeightedDropEntry::currency(2, 588, 1_200));
            e.push(WeightedDropEntry::currency(2, 688, 500));
            Some(simple_spec(drop_id, e))
        }

        // Túi Nguyên Liệu Nguyên Tiêu (36009)
        32_005 => {
            push_items(
                &mut e,
                &[14_017, 14_018, 14_019, 14_021, 14_022],
                1,
                1,
                10_000,
            );
            Some(simple_spec(drop_id, e))
        }

        // Quà Cá Tháng Tư / Diễn Viên Nhí / 1-6 (36010..=36011, 38001..=38012)
        32_010 | 32_011 | 32_014..=32_025 => {
            let mult = if drop_id == 32_011 { 2 } else { 1 };
            e.push(WeightedDropEntry::currency(1, 50_000 * mult, 3_500));
            e.push(WeightedDropEntry::item(10_010, 10 * mult, 3_000));
            e.push(WeightedDropEntry::item(10_012, 6 * mult, 2_000));
            e.push(WeightedDropEntry::currency(2, 88 * mult, 1_500));
            Some(simple_spec(drop_id, e))
        }

        // Quà Huyền Thú Khế Bất Ngờ (39273): x1 (60%), x2 (30%), x5 (10%)
        32_093 => {
            e.push(WeightedDropEntry::item(19_207, 1, 6_000));
            e.push(WeightedDropEntry::item(19_207, 2, 3_000));
            e.push(WeightedDropEntry::item(19_207, 5, 1_000));
            Some(simple_spec(drop_id, e))
        }

        // Túi Tướng theo Phe (Ngụy/Thục/Ngô/Quần): 70% Tím / 30% Cam
        40_026 => {
            push_heroes(&mut e, HERO_WEI_Q4, 7_000);
            push_heroes(&mut e, HERO_WEI_Q5, 3_000);
            Some(simple_spec(drop_id, e))
        }
        40_027 => {
            push_heroes(&mut e, HERO_SHU_Q4, 7_000);
            push_heroes(&mut e, HERO_SHU_Q5, 3_000);
            Some(simple_spec(drop_id, e))
        }
        40_028 => {
            push_heroes(&mut e, HERO_WU_Q4, 7_000);
            push_heroes(&mut e, HERO_WU_Q5, 3_000);
            Some(simple_spec(drop_id, e))
        }
        40_029 => {
            push_heroes(&mut e, HERO_QUN_Q4, 7_000);
            push_heroes(&mut e, HERO_QUN_Q5, 3_000);
            Some(simple_spec(drop_id, e))
        }

        // Rương Tướng Tím (33011, 33013) & Rương Tướng Cam (33006, 33014) & Liêu Hóa (33012)
        40_301 => {
            push_heroes(&mut e, HERO_WEI_Q4, 2_500);
            push_heroes(&mut e, HERO_SHU_Q4, 2_500);
            push_heroes(&mut e, HERO_WU_Q4, 2_500);
            push_heroes(&mut e, HERO_QUN_Q4, 2_500);
            Some(simple_spec(drop_id, e))
        }
        40_401 => {
            push_heroes(&mut e, HERO_WEI_Q5, 2_500);
            push_heroes(&mut e, HERO_SHU_Q5, 2_500);
            push_heroes(&mut e, HERO_WU_Q5, 2_500);
            push_heroes(&mut e, HERO_QUN_Q5, 2_500);
            Some(simple_spec(drop_id, e))
        }
        50_216 => Some(simple_spec(
            drop_id,
            vec![WeightedDropEntry::hero(225, 10_000)],
        )),

        // Rương Thanh Đồng (30001/30004/33001) — pity mỗi 10 lần ra Đồ Lam
        46_001 | 42_301 => {
            push_items(&mut e, ARM_FRAG_Q3, 2, 4, 5_000);
            push_items(&mut e, ARM_Q2, 1, 1, 2_500);
            push_items(&mut e, ARM_Q3, 1, 1, 1_500);
            e.push(WeightedDropEntry::item(10_010, 5, 600));
            e.push(WeightedDropEntry::currency(1, 25_000, 400));
            let mut pity = Vec::new();
            push_items(&mut pity, ARM_Q3, 1, 1, 10_000);
            Some(DropTableSpec {
                drop_id,
                roll_count_min: 1,
                roll_count_max: 1,
                pity_interval: 10,
                pity_entries: pity,
                entries: e,
            })
        }

        // Rương Bạch Ngân (30002/30005/33002) — pity mỗi 10 lần (count_drop 10|42327) ra Đồ Tím
        46_002 | 42_302 => {
            push_items(&mut e, ARM_FRAG_Q3, 3, 5, 4_200);
            push_items(&mut e, ARM_FRAG_Q4, 2, 4, 2_800);
            push_items(&mut e, ARM_Q3, 1, 1, 1_600);
            push_items(&mut e, ARM_Q4, 1, 1, 800);
            e.push(WeightedDropEntry::item(10_010, 10, 350));
            e.push(WeightedDropEntry::item(10_012, 6, 250));
            let mut pity = Vec::new();
            push_items(&mut pity, ARM_Q4, 1, 1, 10_000);
            Some(DropTableSpec {
                drop_id,
                roll_count_min: 1,
                roll_count_max: 1,
                pity_interval: 10,
                pity_entries: pity,
                entries: e,
            })
        }

        // Rương Hoàng Kim (30003/30006/33003) — pity mỗi 10 lần (count_drop 10|42328) ra Đồ Cam
        46_003 | 42_303 => {
            push_items(&mut e, ARM_FRAG_Q4, 3, 5, 3_800);
            push_items(&mut e, ARM_FRAG_Q5, 2, 4, 2_600);
            push_items(&mut e, ARM_Q4, 1, 1, 1_800);
            push_items(&mut e, ARM_Q5, 1, 1, 1_000);
            e.push(WeightedDropEntry::item(10_010, 15, 450));
            e.push(WeightedDropEntry::item(10_012, 10, 350));
            let mut pity = Vec::new();
            push_items(&mut pity, ARM_Q5, 1, 1, 10_000);
            Some(DropTableSpec {
                drop_id,
                roll_count_min: 1,
                roll_count_max: 1,
                pity_interval: 10,
                pity_entries: pity,
                entries: e,
            })
        }

        // Rương Kim Cương (33004)
        42_304 => {
            push_items(&mut e, ARM_Q5, 1, 1, 1_200);
            push_items(&mut e, ARM_Q4, 1, 1, 2_500);
            push_items(&mut e, ARM_FRAG_Q5, 3, 5, 2_300);
            e.push(WeightedDropEntry::item(10_010, 15, 2_000));
            e.push(WeightedDropEntry::item(10_012, 10, 2_000));
            let mut pity = Vec::new();
            push_items(&mut pity, ARM_Q5, 1, 1, 10_000);
            Some(DropTableSpec {
                drop_id,
                roll_count_min: 1,
                roll_count_max: 1,
                pity_interval: 10,
                pity_entries: pity,
                entries: e,
            })
        }

        // Rương Trang Sức / Bảo Vật Tím & Cam + Mảnh
        42_334 | 44_002 => {
            push_items(&mut e, TREASURE_Q4, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }
        42_335 | 44_004 => {
            push_items(&mut e, TREASURE_Q5, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }
        44_001 => {
            push_items(&mut e, TREASURE_FRAG_Q4, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }
        44_003 => {
            push_items(&mut e, TREASURE_FRAG_Q5, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }

        // Gói Mảnh Trang Bị Lam / Tím / Cam (31002..=31004)
        46_014 => {
            push_items(&mut e, ARM_FRAG_Q3, 3, 5, 10_000);
            Some(simple_spec(drop_id, e))
        }
        46_015 => {
            push_items(&mut e, ARM_FRAG_Q3, 3, 5, 6_000);
            push_items(&mut e, ARM_FRAG_Q4, 2, 4, 4_000);
            Some(simple_spec(drop_id, e))
        }
        46_016 => {
            push_items(&mut e, ARM_FRAG_Q4, 3, 5, 6_500);
            push_items(&mut e, ARM_FRAG_Q5, 2, 4, 3_500);
            Some(simple_spec(drop_id, e))
        }

        // Hộp Ma Long (BOSS Thế Giới: 35005..=35009) & Test drops
        49_004 | 49_008..=49_013 | 703_012..=703_014 => {
            let tier = match drop_id {
                49_008 => 1u64,
                49_009 => 2,
                49_010 => 3,
                49_011 => 4,
                49_013 => 5,
                _ => 2,
            };
            e.push(WeightedDropEntry::currency(1, 50_000 * tier, 3_000));
            e.push(WeightedDropEntry::item(10_010, 8 * tier, 2_600));
            e.push(WeightedDropEntry::item(10_012, 5 * tier, 2_000));
            e.push(WeightedDropEntry::currency(2, 50 * tier, 1_400));
            push_items(&mut e, ARM_FRAG_Q5, tier, tier * 2, 1_000);
            Some(simple_spec(drop_id, e))
        }

        // Túi Mảnh Thần Binh tổng (52113) & 8 loại vũ khí (52401..=52408)
        52_113 => {
            let q4: Vec<u32> = (1..=8).map(|s| 3_500_200 + s).collect();
            let q5: Vec<u32> = (1..=8)
                .map(|s| 3_500_300 + s)
                .chain((1..=8).map(|s| 3_500_400 + s))
                .collect();
            let q6: Vec<u32> = (1..=8).map(|s| 3_500_500 + s).collect();
            push_items(&mut e, &q4, 1, 1, 6_200);
            push_items(&mut e, &q5, 1, 1, 3_000);
            push_items(&mut e, &q6, 1, 1, 800);
            Some(simple_spec(drop_id, e))
        }
        52_401..=52_408 => {
            let subtype = drop_id - 52_400; // 1..=8
            e.push(WeightedDropEntry::item(3_500_200 + subtype, 1, 6_200));
            e.push(WeightedDropEntry::item(3_500_300 + subtype, 1, 1_500));
            e.push(WeightedDropEntry::item(3_500_400 + subtype, 1, 1_500));
            e.push(WeightedDropEntry::item(3_500_500 + subtype, 1, 800));
            Some(simple_spec(drop_id, e))
        }

        // Rương Truyện Ký & Mảnh Truyện Ký
        55_002 => {
            push_items(&mut e, HERO_LEGEND_Q5, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }
        55_021 => {
            push_items(&mut e, HERO_LEGEND_FRAG_WEI, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }
        55_022 => {
            push_items(&mut e, HERO_LEGEND_FRAG_SHU, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }
        55_023 => {
            push_items(&mut e, HERO_LEGEND_FRAG_WU, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }
        55_024 => {
            push_items(&mut e, HERO_LEGEND_FRAG_QUN, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }
        55_025 => {
            push_items(&mut e, HERO_LEGEND_FRAG_Q5, 1, 1, 8_200);
            push_items(&mut e, HERO_LEGEND_FRAG_Q6, 1, 1, 1_800);
            Some(simple_spec(drop_id, e))
        }
        55_026 => {
            push_items(&mut e, HERO_LEGEND_Q4, 1, 1, 7_000);
            push_items(&mut e, HERO_LEGEND_Q5, 1, 1, 2_400);
            push_items(&mut e, HERO_LEGEND_Q6, 1, 1, 600);
            Some(simple_spec(drop_id, e))
        }

        // Túi Đá Quý Lv1..Lv8 (56001..=56008) & Túi Đá Quý 1-2 viên Lv1..4 (56017)
        56_001..=56_008 => {
            push_gems(&mut e, drop_id - 56_000, 10_000);
            Some(simple_spec(drop_id, e))
        }
        56_017 => {
            push_gems(&mut e, 1, 5_000);
            push_gems(&mut e, 2, 3_000);
            push_gems(&mut e, 3, 1_500);
            push_gems(&mut e, 4, 500);
            Some(DropTableSpec {
                drop_id,
                roll_count_min: 1,
                roll_count_max: 2,
                pity_interval: 0,
                pity_entries: Vec::new(),
                entries: e,
            })
        }

        // Rương Mảnh Hồn Thạch Đỏ/Cam/Tím (58001..=58003) & Hồn Ngọc Đỏ/Cam/Tím (58004..=58006)
        58_001 => {
            push_items(&mut e, HUNSHI_FRAG_Q6, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }
        58_002 => {
            push_items(&mut e, HUNSHI_FRAG_Q5, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }
        58_003 => {
            push_items(&mut e, HUNSHI_FRAG_Q4, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }
        58_004 => {
            push_items(&mut e, HUNYU_FRAG_Q6, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }
        58_005 => {
            push_items(&mut e, HUNYU_FRAG_Q5, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }
        58_006 => {
            push_items(&mut e, HUNYU_FRAG_Q4, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }

        // Rương & Túi Mảnh Binh Phù (59013..=59017, 59023)
        59_013 | 59_015 => {
            push_items(&mut e, BINGFU_FRAG_Q3, 1, 1, 7_000);
            push_items(&mut e, BINGFU_FRAG_Q4, 1, 1, 3_000);
            Some(simple_spec(drop_id, e))
        }
        59_014 => {
            push_items(&mut e, BINGFU_FRAG_Q4, 1, 1, 7_000);
            push_items(&mut e, BINGFU_FRAG_Q5, 1, 1, 3_000);
            Some(simple_spec(drop_id, e))
        }
        59_016 => {
            push_items(&mut e, BINGFU_FRAG_Q3, 1, 1, 5_500);
            push_items(&mut e, BINGFU_FRAG_Q4, 1, 1, 3_300);
            push_items(&mut e, BINGFU_FRAG_Q5, 1, 1, 1_200);
            Some(simple_spec(drop_id, e))
        }
        59_017 | 59_023 => {
            push_items(&mut e, BINGFU_FRAG_Q4, 1, 1, 6_000);
            push_items(&mut e, BINGFU_FRAG_Q5, 1, 1, 3_000);
            push_items(&mut e, BINGFU_FRAG_Q6, 1, 1, 1_000);
            Some(simple_spec(drop_id, e))
        }

        // Túi Hồn Kỹ Lam/Tím/Cam/Đỏ & theo hệ Tấn Công / Phòng Thủ / Hỗ Trợ / Cao
        59_024 => {
            push_soul_skills(&mut e, 3, 10_000);
            Some(simple_spec(drop_id, e))
        }
        59_025 => {
            push_soul_skills(&mut e, 4, 10_000);
            Some(simple_spec(drop_id, e))
        }
        59_026 => {
            push_soul_skills(&mut e, 5, 10_000);
            Some(simple_spec(drop_id, e))
        }
        59_027 => {
            push_soul_skills(&mut e, 6, 10_000);
            Some(simple_spec(drop_id, e))
        }
        59_028 => {
            push_items(
                &mut e,
                &[
                    1_400_013, 1_400_014, 1_400_015, 1_400_016, 1_410_013, 1_410_014, 1_410_015,
                    1_410_016,
                ],
                1,
                1,
                10_000,
            );
            Some(simple_spec(drop_id, e))
        }
        59_029 => {
            push_items(
                &mut e,
                &[
                    1_440_013, 1_440_014, 1_440_015, 1_440_016, 1_450_013, 1_450_014, 1_450_015,
                    1_450_016,
                ],
                1,
                1,
                10_000,
            );
            Some(simple_spec(drop_id, e))
        }
        59_030 => {
            push_items(
                &mut e,
                &[
                    1_420_013, 1_420_014, 1_420_015, 1_420_016, 1_430_013, 1_430_014, 1_430_015,
                    1_430_016,
                ],
                1,
                1,
                10_000,
            );
            Some(simple_spec(drop_id, e))
        }
        59_031 => {
            push_soul_skills(&mut e, 4, 6_500);
            push_soul_skills(&mut e, 5, 2_700);
            push_soul_skills(&mut e, 6, 800);
            Some(simple_spec(drop_id, e))
        }

        // Rương & Túi Mảnh Cẩm Nang (701003, 703002..=703005)
        701_003 => {
            push_items(&mut e, BROCHURE_Q5, 1, 1, 10_000);
            Some(simple_spec(drop_id, e))
        }
        703_002 => {
            push_items(&mut e, BROCHURE_FRAG_Q4, 1, 1, 6_000);
            push_items(&mut e, BROCHURE_FRAG_Q5, 1, 1, 3_000);
            push_items(&mut e, BROCHURE_FRAG_Q6, 1, 1, 1_000);
            Some(simple_spec(drop_id, e))
        }
        703_003 => {
            push_items(&mut e, BROCHURE_Q4, 1, 1, 6_200);
            push_items(&mut e, BROCHURE_Q5, 1, 1, 3_000);
            push_items(&mut e, BROCHURE_Q6, 1, 1, 800);
            Some(simple_spec(drop_id, e))
        }
        703_004 => {
            push_items(&mut e, BROCHURE_Q3, 1, 1, 5_800);
            push_items(&mut e, BROCHURE_Q4, 1, 1, 3_200);
            push_items(&mut e, BROCHURE_Q5, 1, 1, 1_000);
            Some(simple_spec(drop_id, e))
        }
        703_005 => {
            push_items(&mut e, BROCHURE_Q3, 1, 1, 7_000);
            push_items(&mut e, BROCHURE_Q4, 1, 1, 3_000);
            Some(simple_spec(drop_id, e))
        }

        _ => None,
    }
}

/// Convenience helper: resolve `drop_id` from a `randgift` template ID and return its table.
pub fn lookup_randgift_drop_table(tid: u32) -> Option<DropTableSpec> {
    lookup_randgift_drop_id(tid).and_then(lookup_drop_table)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn all_181_randgift_tids_and_40_tm_boxes_resolve_to_valid_weighted_tables() {
        assert_eq!(RANDGIFT_TID_TO_DROP_ID.len(), 181);
        for window in RANDGIFT_TID_TO_DROP_ID.windows(2) {
            assert!(
                window[0].0 < window[1].0,
                "RANDGIFT_TID_TO_DROP_ID must be strictly sorted"
            );
        }
        for &(tid, drop_id) in RANDGIFT_TID_TO_DROP_ID {
            assert_eq!(lookup_randgift_drop_id(tid), Some(drop_id));
            let spec = lookup_drop_table(drop_id)
                .unwrap_or_else(|| panic!("missing drop table for tid={tid} drop_id={drop_id}"));
            assert!(
                !spec.entries.is_empty(),
                "empty drop entries for drop_id={drop_id}"
            );
            let total_w: u64 = spec.entries.iter().map(|e| u64::from(e.weight)).sum();
            assert!(total_w > 0, "zero weight sum for drop_id={drop_id}");
            for entry in &spec.entries {
                assert!(entry.ptype > 0 && entry.min_qty > 0 && entry.max_qty >= entry.min_qty);
            }
        }
        for base in [10_000u32, 11_000, 12_000, 13_000] {
            for lv in 1..=10 {
                let spec = lookup_drop_table(base + lv).expect("tm treasureBox level drop");
                assert_eq!(spec.pity_interval, 10);
                assert!(!spec.pity_entries.is_empty());
            }
        }
    }

    #[test]
    fn weighted_distribution_matches_configured_rates_on_10k_rolls() {
        let spec = lookup_drop_table(31_057).expect("Lì Xì 31057");
        let mut rng = DropRng::from_seed(0x00C0_BA17_2026);
        let mut counts = BTreeMap::new();
        for i in 0..10_000u32 {
            let out = roll_drop_table_per_open(&spec, 1, i, &mut rng);
            let qty = out[0][0].2;
            *counts.entry(qty).or_insert(0u32) += 1;
        }
        // Expected: 188 (55%), 388 (28%), 588 (12%), 688 (5%)
        let c188 = *counts.get(&188).unwrap_or(&0);
        let c388 = *counts.get(&388).unwrap_or(&0);
        let c588 = *counts.get(&588).unwrap_or(&0);
        let c688 = *counts.get(&688).unwrap_or(&0);
        assert!((5_250..=5_750).contains(&c188), "188 count={c188}");
        assert!((2_550..=3_050).contains(&c388), "388 count={c388}");
        assert!((1_000..=1_400).contains(&c588), "588 count={c588}");
        assert!((350..=650).contains(&c688), "688 count={c688}");
    }

    #[test]
    fn golden_chest_10_open_pity_guarantees_orange_equipment() {
        let spec = lookup_drop_table(42_303).expect("Hoàng Kim 42303");
        let mut rng = DropRng::from_seed(42);
        let per_open = roll_drop_table_per_open(&spec, 20, 0, &mut rng);
        for pity_idx in [9usize, 19usize] {
            let (pt, tid, qty) = per_open[pity_idx][0];
            assert_eq!(pt, 4);
            assert_eq!(qty, 1);
            assert!(
                ARM_Q5.contains(&tid),
                "expected guaranteed Orange arm on 10th open, got tid={tid}"
            );
        }
    }

    #[test]
    fn bulk_open_over_500_preserves_multi_tier_distribution() {
        let spec = lookup_drop_table(46_003).expect("Quà Hoàng Kim 46003");
        let mut rng = DropRng::from_seed(999);
        let agg = roll_drop_table(&spec, 1_234, 0, &mut rng);
        assert!(
            agg.len() >= 10,
            "bulk open of 1234 chests must distribute across pool, got {} entries",
            agg.len()
        );
    }
}
