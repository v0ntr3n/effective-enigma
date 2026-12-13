//! Time Machine Treasure Box (`timeMachine_treasureBox_level`) weighted drop pools
//! (`10001..=13010`), extracted from `drop_tables.rs` to keep both modules cleanly bounded.

use crate::drop_tables::{
    push_items, DropTableSpec, WeightedDropEntry, ARM_FRAG_Q5, ARM_Q5, TREASURE_FRAG_Q5,
    TREASURE_Q5,
};

/// Exact 24 authentic Time Machine Orange Q5 (Tư chất 12, 6 per faction) hero souls
/// from `timeMachine_item.db::timeMachine_item_direct[20005]` (`Túi Chọn Mảnh Võ Tướng`).
pub(crate) const TM_HERO_SOUL_Q5: &[u32] = &[
    50_103, 50_104, 50_106, 50_107, 50_109, 50_116, // Ngụy
    50_203, 50_204, 50_205, 50_206, 50_207, 50_208, // Thục
    50_303, 50_304, 50_305, 50_306, 50_307, 50_312, // Ngô
    50_403, 50_404, 50_405, 50_406, 50_407, 50_409, // Quần
];
/// Exact 8 authentic Time Machine Red Q6 (Tư chất 16, 2 per faction) hero souls
/// from `timeMachine_item.db::timeMachine_item_direct[20005]` (`Túi Chọn Mảnh Võ Tướng`).
pub(crate) const TM_HERO_SOUL_Q6: &[u32] = &[
    50_101, 50_102, // Ngụy (Trương Liêu, Tư Mã Ý)
    50_201, 50_202, // Thục (Triệu Vân, Gia Cát Lượng)
    50_301, 50_302, // Ngô (Chu Du, Tôn Sách)
    50_401, 50_402, // Quần (Lữ Bố, Tả Từ)
];

const TM_ARM_Q6: &[u32] = &[
    116_001, 116_002, 116_003, 116_004, 126_001, 126_002, 126_003, 126_004, 136_001, 136_002,
    136_003, 136_004, 146_001, 146_002, 146_003, 146_004,
];
const TM_ARM_FRAG_Q6: &[u32] = &[
    3_116_001, 3_116_002, 3_116_003, 3_126_001, 3_126_002, 3_126_003, 3_136_001, 3_136_002,
    3_136_003, 3_146_001, 3_146_002, 3_146_003,
];
const TM_TREASURE_Q6: &[u32] = &[
    186_001, 186_002, 186_003, 186_004, 196_001, 196_002, 196_003, 196_004,
];
const TM_TREASURE_FRAG_Q6: &[u32] = &[
    400_186_001,
    400_186_002,
    400_186_003,
    400_186_004,
    400_196_001,
    400_196_002,
    400_196_003,
    400_196_004,
];
const TM_JEWEL_Q5: &[u32] = &[
    305_010, 305_020, 305_101, 305_102, 305_103, 305_104, 305_105, 305_106,
];
const TM_JEWEL_Q6: &[u32] = &[
    315_010, 315_020, 315_101, 315_102, 315_103, 315_104, 315_105, 315_106,
];
const TM_JEWEL_FRAG_Q5: &[u32] = &[
    3_305_010, 3_305_020, 3_305_101, 3_305_102, 3_305_103, 3_305_104, 3_305_105, 3_305_106,
];
const TM_GODARM_Q5: &[u32] = &[
    500_301, 500_302, 500_303, 500_304, 500_305, 500_306, 500_307, 500_308,
];
const TM_GODARM_Q6: &[u32] = &[
    500_501, 500_502, 500_503, 500_504, 500_505, 500_506, 500_507, 500_508,
];

const TM_QUAL_RED: &[u32] = &[
    10_029, 19_006, 10_031, 10_021, 10_022, 10_023, 10_024, 10_025, 10_026, 10_027, 10_028, 19_008,
];
const TM_QUAL_GOLD: &[u32] = &[
    18_201, 18_202, 18_209, 18_210, 18_211, 18_215, 18_216, 18_219, 18_220, 18_221, 18_222, 18_223,
    18_224,
];
const TM_QUAL_DARK_GOLD: &[u32] = &[
    18_234, 18_235, 18_236, 18_239, 18_240, 19_032, 19_038, 19_039, 19_040, 19_041, 19_042, 19_043,
];
const TM_QUAL_PURPLE_GOLD: &[u32] = &[
    19_062, 19_063, 19_071, 19_075, 19_076, 19_077, 19_078, 19_079, 19_083, 19_084, 19_087,
];

pub(crate) fn build_tm_treasure_box_table(drop_id: u32) -> Option<DropTableSpec> {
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
        // Box 1 — Rương Nguyên Liệu (19178):
        // "Mở nhận nguyên liệu bồi dưỡng Tướng, Trang Bị và Bạc." (NO gold/NB in Time Machine)
        1 => {
            let exp_book_tid = if lv >= 6 {
                17_004
            } else if lv >= 3 {
                17_003
            } else {
                17_002
            };
            let refine_stone_tid = if lv >= 6 {
                10_204
            } else if lv >= 3 {
                10_203
            } else {
                10_202
            };
            entries.push(WeightedDropEntry::currency(1, 25_000 * lv, 2_200));
            entries.push(WeightedDropEntry::item(10_010, 6 + lv * 4, 2_200));
            entries.push(WeightedDropEntry::item(exp_book_tid, 2 + lv, 1_800));
            entries.push(WeightedDropEntry::item(refine_stone_tid, 3 + lv * 2, 1_400));
            entries.push(WeightedDropEntry::item(10_012, 3 + lv * 2, 1_000));
            entries.push(WeightedDropEntry::item(10_014, 3 + lv * 2, 800));
            entries.push(WeightedDropEntry::item(19_007, 3 + lv * 2, 600));
            pity.push(WeightedDropEntry::item(17_004, 4 + lv * 2, 4_000));
            pity.push(WeightedDropEntry::item(10_204, 6 + lv * 3, 3_000));
            pity.push(WeightedDropEntry::item(10_010, 30 + lv * 10, 3_000));
        }
        // Box 2 — Rương Tăng Phẩm Chất (19179):
        2 => {
            let (red_w, gold_w, dark_w, purple_w) = match lv {
                1..=2 => (10_000u32, 0u32, 0u32, 0u32),
                3..=5 => (5_500, 4_500, 0, 0),
                6..=7 => (3_000, 4_000, 3_000, 0),
                _ => (1_800, 3_000, 3_200, 2_000),
            };
            push_items(&mut entries, TM_QUAL_RED, 2 + lv, 4 + lv * 2, red_w);
            push_items(&mut entries, TM_QUAL_GOLD, 1 + lv / 2, 3 + lv, gold_w);
            push_items(
                &mut entries,
                TM_QUAL_DARK_GOLD,
                1 + lv / 3,
                2 + lv / 2,
                dark_w,
            );
            push_items(&mut entries, TM_QUAL_PURPLE_GOLD, 1, 1 + lv / 4, purple_w);

            let pity_pool = match lv {
                1..=2 => TM_QUAL_RED,
                3..=5 => TM_QUAL_GOLD,
                6..=7 => TM_QUAL_DARK_GOLD,
                _ => TM_QUAL_PURPLE_GOLD,
            };
            push_items(&mut pity, pity_pool, 3 + lv / 2, 5 + lv, 10_000);
        }
        // Box 3 — Rương Tướng (19180): ONLY the 32 official TM milestone heroes (24 Q5 tc12 + 8 Q6 tc16)
        3 => {
            let (q5_w, q6_w) = match lv {
                1..=2 => (7_500u32, 2_500u32),
                3..=5 => (6_500, 3_500),
                6..=7 => (5_000, 5_000),
                _ => (3_500, 6_500),
            };
            push_items(&mut entries, TM_HERO_SOUL_Q5, 2 + lv / 2, 4 + lv / 2, q5_w);
            push_items(&mut entries, TM_HERO_SOUL_Q6, 1 + lv / 4, 2 + lv / 3, q6_w);
            if lv >= 3 {
                push_items(&mut pity, TM_HERO_SOUL_Q6, 2 + lv / 3, 4 + lv / 2, 10_000);
            } else {
                push_items(&mut pity, TM_HERO_SOUL_Q5, 4 + lv, 6 + lv, 10_000);
            }
        }
        // Box 4 — Rương Thần Binh (19181): Orange Q5 & Red Q6 ONLY (zero Purple Q4!)
        _ => {
            let godarm_frag_q5: Vec<u32> = (1..=8).map(|s| 3_500_300 + s).collect();
            let godarm_frag_q6: Vec<u32> = (1..=8).map(|s| 3_500_500 + s).collect();

            if lv <= 3 {
                push_items(&mut entries, &godarm_frag_q5, 2, 4, 2_200);
                push_items(&mut entries, ARM_FRAG_Q5, 2, 4, 2_200);
                push_items(&mut entries, TREASURE_FRAG_Q5, 2, 4, 2_200);
                push_items(&mut entries, TM_JEWEL_FRAG_Q5, 2, 4, 2_200);
                push_items(&mut entries, TM_GODARM_Q5, 1, 1, 300);
                push_items(&mut entries, ARM_Q5, 1, 1, 300);
                push_items(&mut entries, TREASURE_Q5, 1, 1, 300);
                push_items(&mut entries, TM_JEWEL_Q5, 1, 1, 300);
                push_items(&mut pity, TM_GODARM_Q5, 1, 1, 2_500);
                push_items(&mut pity, ARM_Q5, 1, 1, 2_500);
                push_items(&mut pity, TREASURE_Q5, 1, 1, 2_500);
                push_items(&mut pity, TM_JEWEL_Q5, 1, 1, 2_500);
            } else if lv <= 6 {
                push_items(&mut entries, &godarm_frag_q5, 2, 4, 1_500);
                push_items(&mut entries, &godarm_frag_q6, 1, 2, 700);
                push_items(&mut entries, ARM_FRAG_Q5, 2, 4, 1_500);
                push_items(&mut entries, TM_ARM_FRAG_Q6, 1, 2, 700);
                push_items(&mut entries, TREASURE_FRAG_Q5, 2, 4, 1_500);
                push_items(&mut entries, TM_TREASURE_FRAG_Q6, 1, 2, 700);
                push_items(&mut entries, TM_JEWEL_FRAG_Q5, 2, 4, 2_200);
                push_items(&mut entries, TM_GODARM_Q5, 1, 1, 300);
                push_items(&mut entries, ARM_Q5, 1, 1, 300);
                push_items(&mut entries, TREASURE_Q5, 1, 1, 300);
                push_items(&mut entries, TM_JEWEL_Q5, 1, 1, 300);
                push_items(&mut pity, TM_GODARM_Q6, 1, 1, 2_500);
                push_items(&mut pity, TM_ARM_Q6, 1, 1, 2_500);
                push_items(&mut pity, TM_TREASURE_Q6, 1, 1, 2_500);
                push_items(&mut pity, TM_JEWEL_Q6, 1, 1, 2_500);
            } else {
                push_items(&mut entries, &godarm_frag_q5, 2, 4, 900);
                push_items(&mut entries, &godarm_frag_q6, 1 + lv / 5, 3, 1_300);
                push_items(&mut entries, ARM_FRAG_Q5, 2, 4, 900);
                push_items(&mut entries, TM_ARM_FRAG_Q6, 1 + lv / 5, 3, 1_300);
                push_items(&mut entries, TREASURE_FRAG_Q5, 2, 4, 900);
                push_items(&mut entries, TM_TREASURE_FRAG_Q6, 1 + lv / 5, 3, 1_300);
                push_items(&mut entries, TM_JEWEL_FRAG_Q5, 3, 5, 2_200);
                push_items(&mut entries, TM_GODARM_Q6, 1, 1, 300);
                push_items(&mut entries, TM_ARM_Q6, 1, 1, 300);
                push_items(&mut entries, TM_TREASURE_Q6, 1, 1, 300);
                push_items(&mut entries, TM_JEWEL_Q6, 1, 1, 300);
                push_items(&mut pity, TM_GODARM_Q6, 1, 1, 2_500);
                push_items(&mut pity, TM_ARM_Q6, 1, 1, 2_500);
                push_items(&mut pity, TM_TREASURE_Q6, 1, 1, 2_500);
                push_items(&mut pity, TM_JEWEL_Q6, 1, 1, 2_500);
            }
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
