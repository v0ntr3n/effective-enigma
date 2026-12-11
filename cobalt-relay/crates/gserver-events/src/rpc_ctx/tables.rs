pub fn vip_gift_gold_cost(vip_lv: u32) -> u64 {
    const COSTS: [u64; 17] = [
        88, 188, 288, 388, 488, 688, 888, 1_088, 1_288, 1_688, 2_088, 2_688, 3_288, 3_888, 4_688,
        5_688, 6_688,
    ];
    COSTS.get(vip_lv as usize).copied().unwrap_or(6_688)
}

pub fn vip_gift_reward_triplets(vip_lv: u32) -> &'static [(u32, u32, u64)] {
    const REWARDS: [&[(u32, u32, u64)]; 17] = [
        &[
            (4, 33_011, 1),
            (4, 22_102, 1),
            (4, 22_202, 1),
            (1, 0, 50_000),
        ],
        &[(4, 16_012, 2), (4, 22_202, 2), (1, 0, 100_000)],
        &[
            (4, 124_003, 1),
            (4, 22_102, 2),
            (4, 17_003, 5),
            (1, 0, 150_000),
        ],
        &[
            (4, 134_003, 1),
            (4, 22_202, 3),
            (4, 181_001, 5),
            (1, 0, 200_000),
        ],
        &[
            (4, 144_003, 1),
            (4, 22_102, 3),
            (4, 17_004, 10),
            (1, 0, 300_000),
        ],
        &[
            (4, 114_003, 1),
            (4, 22_202, 5),
            (4, 181_001, 10),
            (1, 0, 500_000),
        ],
        &[
            (4, 27_215, 1),
            (4, 22_102, 5),
            (4, 10_014, 200),
            (4, 33_002, 5),
        ],
        &[
            (4, 125_001, 1),
            (4, 22_202, 8),
            (4, 10_012, 200),
            (1, 0, 800_000),
        ],
        &[
            (4, 135_001, 1),
            (4, 22_102, 8),
            (4, 10_014, 400),
            (4, 33_002, 10),
        ],
        &[
            (4, 115_001, 1),
            (4, 145_001, 1),
            (4, 22_202, 10),
            (4, 10_012, 400),
            (1, 0, 1_000_000),
        ],
        &[
            (4, 27_501, 1),
            (4, 28_006, 1),
            (4, 22_102, 10),
            (4, 10_204, 50),
            (4, 33_003, 10),
        ],
        &[
            (4, 28_202, 1),
            (4, 22_202, 12),
            (4, 15_005, 2_000),
            (1, 0, 1_500_000),
        ],
        &[
            (4, 135_004, 1),
            (4, 125_004, 1),
            (4, 22_102, 12),
            (4, 10_204, 100),
            (4, 33_003, 20),
        ],
        &[
            (4, 145_004, 1),
            (4, 115_004, 1),
            (4, 22_202, 15),
            (4, 15_005, 3_000),
            (1, 0, 2_000_000),
        ],
        &[
            (4, 27_506, 2),
            (4, 28_006, 1),
            (4, 22_102, 15),
            (4, 10_014, 5_000),
            (1, 0, 3_000_000),
        ],
        &[
            (4, 204_019, 1),
            (4, 28_006, 1),
            (4, 22_202, 20),
            (4, 181_002, 30),
            (1, 0, 4_000_000),
        ],
        &[
            (4, 28_301, 1),
            (4, 22_102, 20),
            (4, 10_014, 8_000),
            (1, 0, 5_000_000),
        ],
    ];
    REWARDS.get(vip_lv as usize).copied().unwrap_or(REWARDS[16])
}

pub(crate) struct ActStarGiftTier {
    pub(crate) id: u32,
    pub(crate) req_level: u32,
    pub(crate) gold: u64,
    pub(crate) copper: u64,
    pub(crate) items: &'static [(u32, u32)],
}

pub(crate) const ACT_STAR_GIFT_TIERS: &[ActStarGiftTier] = &[
    ActStarGiftTier {
        id: 1,
        req_level: 1,
        gold: 0,
        copper: 0,
        items: &[(29_011, 1)],
    },
    ActStarGiftTier {
        id: 2,
        req_level: 1,
        gold: 0,
        copper: 0,
        items: &[(27_724, 1)],
    },
    ActStarGiftTier {
        id: 3,
        req_level: 1,
        gold: 0,
        copper: 0,
        items: &[(29_013, 1)],
    },
    ActStarGiftTier {
        id: 4,
        req_level: 1,
        gold: 0,
        copper: 0,
        items: &[(29_014, 1)],
    },
    ActStarGiftTier {
        id: 5,
        req_level: 10,
        gold: 0,
        copper: 0,
        items: &[(29_015, 1)],
    },
    ActStarGiftTier {
        id: 6,
        req_level: 10,
        gold: 0,
        copper: 0,
        items: &[(29_017, 1)],
    },
    ActStarGiftTier {
        id: 7,
        req_level: 10,
        gold: 0,
        copper: 0,
        items: &[(29_016, 1)],
    },
    ActStarGiftTier {
        id: 8,
        req_level: 15,
        gold: 0,
        copper: 0,
        items: &[(29_018, 1)],
    },
    ActStarGiftTier {
        id: 9,
        req_level: 15,
        gold: 0,
        copper: 0,
        items: &[(29_019, 1)],
    },
    ActStarGiftTier {
        id: 10,
        req_level: 15,
        gold: 0,
        copper: 0,
        items: &[(27_725, 1)],
    },
];

pub(crate) const ACT_STAR_SIGN_TIERS: &[(u32, u32)] =
    &[(20, 33_301), (30, 33_302), (40, 33_303), (50, 33_305)];
