#[allow(unused_imports)]
use std::collections::{BTreeMap, BTreeSet};

#[allow(unused_imports)]
use crate::mail::{grant_rewards_to_player, RewardEntry};
#[allow(unused_imports)]
use crate::player::{BagCategory, BagDelta, BagState, HeroInstance, PlayerState};
#[allow(unused_imports)]
use crate::protocol::{decode_amf3, encode_amf3, push, DtoValue, PushPacket};
#[allow(unused_imports)]
use super::*;

// ============================================================================
// Section 3.5: Time Machine Progress (`tmProgress.*`), TreasureBox (`timeMachineTreasureBox.*`),
// HeroBook (`tmHeroBook.*` / `heroBook.*`), & SuperMap Tasks (`tmCrossGuildWar.*` / `crossGuildWar.*`)
// ============================================================================

/// `timeMachine_progress_reward.db` milestone tracker (`TreasureData.lua` & `TreasureProxy.lua`).
#[derive(Debug, Clone, Default)]
pub struct TmProgressEngine {
    pub(super) claimed: BTreeMap<u64, BTreeSet<u32>>,
}

type TmProgressRewardRow = (u8, u64, &'static [(u32, u32, u64)]);

impl TmProgressEngine {
    pub fn new() -> Self {
        Self::default()
    }

    fn mht_progress_id(max_dota_layer: u32) -> u64 {
        if max_dota_layer > 0 {
            10_000 + u64::from(max_dota_layer)
        } else {
            0
        }
    }

    /// Exact 75 rows from `timeMachine_treasure.db:timeMachine_progress_reward` (`101..=125`, `201..=225`, `301..=325`).
    #[allow(clippy::type_complexity)]
    fn lookup_raw_row(id: u32) -> Option<TmProgressRewardRow> {
        match id {
            101 => Some((1, 2_000_000, &[(201, 0, 100), (4, 20005, 200), (4, 20006, 200)])),
            102 => Some((1, 5_000_000, &[(201, 0, 100), (4, 20005, 200), (4, 20007, 200)])),
            103 => Some((1, 10_000_000, &[(201, 0, 100), (4, 20005, 200), (4, 20008, 200)])),
            104 => Some((1, 20_000_000, &[(201, 0, 100), (4, 20005, 200), (4, 20009, 200)])),
            105 => Some((1, 50_000_000, &[(201, 0, 100), (4, 20005, 200), (4, 20008, 200), (4, 20007, 200)])),
            106 => Some((1, 100_000_000, &[(201, 0, 200), (4, 20005, 200), (4, 20008, 200), (4, 20009, 200)])),
            107 => Some((1, 200_000_000, &[(201, 0, 200), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200)])),
            108 => Some((1, 400_000_000, &[(201, 0, 200), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            109 => Some((1, 600_000_000, &[(201, 0, 200), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            110 => Some((1, 800_000_000, &[(201, 0, 200), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            111 => Some((1, 1_000_000_000, &[(201, 0, 400), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            112 => Some((1, 1_300_000_000, &[(201, 0, 400), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            113 => Some((1, 1_600_000_000, &[(201, 0, 600), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            114 => Some((1, 2_000_000_000, &[(201, 0, 600), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            115 => Some((1, 2_500_000_000, &[(201, 0, 800), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            116 => Some((1, 3_000_000_000, &[(201, 0, 800), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            117 => Some((1, 3_500_000_000, &[(201, 0, 1000), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            118 => Some((1, 4_000_000_000, &[(201, 0, 1000), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            119 => Some((1, 4_500_000_000, &[(201, 0, 1200), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            120 => Some((1, 5_000_000_000, &[(201, 0, 1500), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            121 => Some((1, 6_000_000_000, &[(201, 0, 1500), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            122 => Some((1, 7_000_000_000, &[(201, 0, 1500), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            123 => Some((1, 8_000_000_000, &[(201, 0, 1500), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            124 => Some((1, 9_000_000_000, &[(201, 0, 1500), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            125 => Some((1, 10_000_000_000, &[(201, 0, 1500), (4, 20005, 200), (4, 20009, 200), (4, 20007, 200), (4, 20008, 200)])),
            201 => Some((2, 100_510, &[(201, 0, 100), (4, 19180, 200), (4, 20005, 200)])),
            202 => Some((2, 101_010, &[(201, 0, 100), (4, 19180, 200), (4, 20005, 200)])),
            203 => Some((2, 101_510, &[(201, 0, 100), (4, 19180, 200), (4, 20005, 200)])),
            204 => Some((2, 102_010, &[(201, 0, 100), (4, 19180, 200), (4, 20005, 200)])),
            205 => Some((2, 102_510, &[(201, 0, 100), (4, 19180, 200), (4, 20005, 200)])),
            206 => Some((2, 103_010, &[(201, 0, 200), (4, 19180, 200), (4, 20005, 200)])),
            207 => Some((2, 103_510, &[(201, 0, 200), (4, 19180, 200), (4, 20005, 200)])),
            208 => Some((2, 104_010, &[(201, 0, 200), (4, 19180, 200), (4, 20005, 200)])),
            209 => Some((2, 104_510, &[(201, 0, 200), (4, 19180, 200), (4, 20005, 200)])),
            210 => Some((2, 105_010, &[(201, 0, 200), (4, 19180, 200), (4, 20005, 200)])),
            211 => Some((2, 105_510, &[(201, 0, 400), (4, 19180, 200), (4, 20005, 200)])),
            212 => Some((2, 106_010, &[(201, 0, 400), (4, 19180, 200), (4, 20005, 200)])),
            213 => Some((2, 106_510, &[(201, 0, 600), (4, 19180, 200), (4, 20005, 200)])),
            214 => Some((2, 107_010, &[(201, 0, 600), (4, 19180, 200), (4, 20005, 200)])),
            215 => Some((2, 107_510, &[(201, 0, 800), (4, 19180, 200), (4, 20005, 200)])),
            216 => Some((2, 108_010, &[(201, 0, 800), (4, 19180, 200), (4, 20005, 200)])),
            217 => Some((2, 108_510, &[(201, 0, 1000), (4, 19180, 200), (4, 20005, 200)])),
            218 => Some((2, 109_010, &[(201, 0, 1000), (4, 19180, 200), (4, 20005, 200)])),
            219 => Some((2, 109_510, &[(201, 0, 1200), (4, 19180, 200), (4, 20005, 200)])),
            220 => Some((2, 110_010, &[(201, 0, 1500), (4, 19180, 200), (4, 20005, 200)])),
            221 => Some((2, 111_010, &[(201, 0, 1500), (4, 19180, 200), (4, 20005, 200)])),
            222 => Some((2, 112_010, &[(201, 0, 1500), (4, 19180, 200), (4, 20005, 200)])),
            223 => Some((2, 113_010, &[(201, 0, 1500), (4, 19180, 200), (4, 20005, 200)])),
            224 => Some((2, 114_010, &[(201, 0, 1500), (4, 19180, 200), (4, 20005, 200)])),
            225 => Some((2, 115_010, &[(201, 0, 1500), (4, 19180, 200), (4, 20005, 200)])),
            301 => Some((3, 10_020, &[(201, 0, 100), (4, 19181, 200), (4, 20006, 200), (4, 20007, 200)])),
            302 => Some((3, 10_040, &[(201, 0, 100), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200)])),
            303 => Some((3, 10_060, &[(201, 0, 100), (4, 19181, 200), (4, 20008, 200), (4, 20009, 200)])),
            304 => Some((3, 10_080, &[(201, 0, 100), (4, 19181, 200), (4, 20009, 200), (4, 20007, 200)])),
            305 => Some((3, 10_100, &[(201, 0, 100), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200)])),
            306 => Some((3, 10_110, &[(201, 0, 200), (4, 19181, 200), (4, 20008, 200), (4, 20009, 200)])),
            307 => Some((3, 10_120, &[(201, 0, 200), (4, 19181, 200), (4, 20009, 200), (4, 20007, 200)])),
            308 => Some((3, 10_130, &[(201, 0, 200), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200)])),
            309 => Some((3, 10_140, &[(201, 0, 200), (4, 19181, 200), (4, 20008, 200), (4, 20009, 200)])),
            310 => Some((3, 10_150, &[(201, 0, 200), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            311 => Some((3, 10_160, &[(201, 0, 400), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            312 => Some((3, 10_170, &[(201, 0, 400), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            313 => Some((3, 10_180, &[(201, 0, 600), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            314 => Some((3, 10_190, &[(201, 0, 600), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            315 => Some((3, 10_200, &[(201, 0, 800), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            316 => Some((3, 10_210, &[(201, 0, 800), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            317 => Some((3, 10_220, &[(201, 0, 1000), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            318 => Some((3, 10_230, &[(201, 0, 1000), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            319 => Some((3, 10_240, &[(201, 0, 1200), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            320 => Some((3, 10_250, &[(201, 0, 1500), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            321 => Some((3, 10_260, &[(201, 0, 1500), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            322 => Some((3, 10_270, &[(201, 0, 1500), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            323 => Some((3, 10_280, &[(201, 0, 1500), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            324 => Some((3, 10_290, &[(201, 0, 1500), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            325 => Some((3, 10_300, &[(201, 0, 1500), (4, 19181, 200), (4, 20008, 200), (4, 20007, 200), (4, 20009, 200)])),
            _ => None,
        }
    }

    fn lookup_reward(id: u32) -> Option<(u8, u64, Vec<RewardEntry>)> {
        let (kind, goal, trips) = Self::lookup_raw_row(id)?;
        let entries = trips
            .iter()
            .filter_map(|&(rtype, tid, qty)| match rtype {
                201 => Some(RewardEntry::TmTreasureCoin(qty)),
                4 => Some(RewardEntry::Item {
                    tid,
                    qty: qty.min(u64::from(u32::MAX)) as u32,
                }),
                1 => Some(RewardEntry::Copper(qty as i64)),
                2 => Some(RewardEntry::Gold(qty as i64)),
                _ => None,
            })
            .collect();
        Some((kind, goal, entries))
    }

    /// Returns `tmProgress.getInfo` (`TreasureData.lua` & `TreasurePanel.lua:161-183`).
    pub fn get_info(
        &self,
        player: &PlayerState,
        max_copy_stage_id: u32,
        max_dota_layer: u32,
    ) -> DtoValue {
        let mut data_map = BTreeMap::new();
        data_map.insert("1".to_owned(), DtoValue::from(player.fight_force()));
        data_map.insert("2".to_owned(), DtoValue::from(max_copy_stage_id));
        data_map.insert("3".to_owned(), DtoValue::from(Self::mht_progress_id(max_dota_layer)));

        let mut status_map = BTreeMap::new();
        if let Some(set) = self.claimed.get(&player.uid) {
            for &id in set {
                status_map.insert(id.to_string(), DtoValue::Bool(true));
            }
        }
        DtoValue::map([
            ("data", DtoValue::Map(data_map)),
            ("status", DtoValue::Map(status_map)),
        ])
    }

    /// Claims a Time Machine Progress milestone (`tmProgress.receiveReward`, `TreasureProxy.lua:21-46`).
    pub fn receive_reward(
        &mut self,
        player: &mut PlayerState,
        max_copy_stage_id: u32,
        max_dota_layer: u32,
        id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let Some((task_type, goal, rewards)) = Self::lookup_reward(id) else {
            return Err("invalid_progress_id");
        };
        let cur = match task_type {
            1 => player.fight_force(),
            2 => u64::from(max_copy_stage_id),
            _ => Self::mht_progress_id(max_dota_layer),
        };
        if cur < goal {
            return Err("goal_not_reached");
        }
        if self.claimed.get(&player.uid).is_some_and(|s| s.contains(&id)) {
            return Ok((DtoValue::from("received"), Vec::new()));
        }
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.claimed.entry(player.uid).or_default().insert(id);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let set = self.claimed.get(&uid)?;
        if set.is_empty() {
            return None;
        }
        Some(DtoValue::Array(set.iter().copied().map(DtoValue::from).collect()))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        if let Some(arr) = data.as_array() {
            let set: BTreeSet<u32> = arr.iter().filter_map(DtoValue::as_u32).collect();
            if !set.is_empty() {
                self.claimed.insert(uid, set);
            }
        }
    }
}

/// `timeMachine_treasureBox.db` & `timeMachine_treasureBox_level.db` (`TreasureBoxData.lua` & `TreasureBoxProxy.lua`).
#[derive(Debug, Clone, Default)]
pub struct TmTreasureBoxEngine {
    pub(super) boxes: BTreeMap<u64, [(u32, u64); 4]>,
}

impl TmTreasureBoxEngine {
    const BOX_SPECS: [(u32, u64); 4] = [
        (19_178, 5),
        (19_179, 6),
        (19_180, 15),
        (19_181, 20),
    ];
    const LEVEL_EXP: [u64; 10] = [
        0, 4_000, 10_000, 18_000, 30_000, 50_000, 75_000, 100_000, 150_000, 250_000,
    ];
    const OPEN_CAPS_SMALL: [u32; 10] = [50, 100, 150, 200, 300, 350, 350, 400, 450, 500];
    const OPEN_CAPS_LARGE: [u32; 10] = [20, 40, 60, 100, 125, 150, 175, 200, 225, 250];

    pub fn new() -> Self {
        Self::default()
    }

    fn ensure_player_mut(&mut self, uid: u64) -> &mut [(u32, u64); 4] {
        self.boxes
            .entry(uid)
            .or_insert([(1, 0), (1, 0), (1, 0), (1, 0)])
    }

    pub fn get_info(&mut self, uid: u64) -> DtoValue {
        let arr = self.ensure_player_mut(uid);
        let list: Vec<DtoValue> = arr
            .iter()
            .enumerate()
            .map(|(i, &(level, exp))| {
                DtoValue::map([
                    ("id", DtoValue::from((i + 1) as u32)),
                    ("level", DtoValue::from(level)),
                    ("exp", DtoValue::from(exp)),
                ])
            })
            .collect();
        DtoValue::Array(list)
    }

    /// Opens `count` (or client-computed `openBoxNum`) boxes of `box_id` (`1..=4`),
    /// returning a drop dict compatible with `g.util:parseDropsToTable(ret)`.
    pub fn open_box(
        &mut self,
        player: &mut PlayerState,
        box_id: u32,
        explicit_count: Option<u32>,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(1..=4).contains(&box_id) {
            return Err("invalid_box_id");
        }
        let idx = (box_id - 1) as usize;
        let (cost_tid, box_exp) = Self::BOX_SPECS[idx];
        let owned = player.bag.count_by_tid(cost_tid);
        if owned == 0 {
            return Err("not_enough_items");
        }
        let (cur_lv, cur_exp) = self.ensure_player_mut(player.uid)[idx];
        let lv_idx = usize::try_from(cur_lv.saturating_sub(1)).unwrap_or(0).min(9);
        let count = match explicit_count {
            Some(c) if c > 0 => c.min(owned),
            _ => {
                let cap = if box_id <= 2 {
                    Self::OPEN_CAPS_SMALL[lv_idx]
                } else {
                    Self::OPEN_CAPS_LARGE[lv_idx]
                };
                let mut open_num = owned.min(cap).max(1);
                if (cur_lv as usize) < Self::LEVEL_EXP.len() {
                    let next_req = Self::LEVEL_EXP[cur_lv as usize];
                    if cur_exp < next_req {
                        let rem = next_req - cur_exp;
                        if cur_exp + u64::from(open_num) * box_exp > next_req {
                            open_num = u32::try_from(rem.div_ceil(box_exp)).unwrap_or(open_num);
                        }
                    }
                }
                open_num.min(owned).max(1)
            }
        };

        let mut staged_player = player.clone();
        let mut pushes = Vec::new();
        let deltas = staged_player.bag.consume_item(cost_tid, count)?;
        if let Some(bp) = BagState::build_update_push(&deltas, now_ts) {
            pushes.push(bp);
        }

        let lv_scale = u64::from(cur_lv.max(1));
        let mut seed = player
            .uid
            .wrapping_mul(0x9E37_79B9_7F4A_7C15)
            ^ now_ts.wrapping_mul(0xBF58_476D_1CE4_E5B9)
            ^ (u64::from(box_id) << 32)
            ^ cur_exp
            ^ u64::from(count);
        let mut next_u64 = || {
            seed = seed.wrapping_add(0x9E37_79B9_7F4A_7C15);
            let mut z = seed;
            z = (z ^ (z >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
            z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
            z ^ (z >> 31)
        };

        // Authentic level-scaled drop pools matching `timeMachine_treasureBox.db` + `timeMachine_item.db`:
        // 1 (`19178`): Rương Nguyên Liệu (Tướng, Trang Bị, Bạc)
        // 2 (`19179`): Rương Tăng Phẩm Chất (Tăng Kim / Ám Kim / Tử Kim)
        // 3 (`19180`): Rương Tướng (Mảnh Võ Tướng Đỏ/Kim thật từ `timeMachine_item_soul`)
        // 4 (`19181`): Rương Thần Binh (Thần Binh, Bảo Vật, Trang Sức, Trang Bị)
        let pool: &[(u32, u32)] = match box_id {
            1 => &[
                (10_010, 40), // Tiến Cấp Đơn
                (17_004, 8),  // Sách EXP Cam
                (10_029, 10), // Đột Phá Đơn
                (10_031, 8),  // Giác Tỉnh Đơn
                (10_204, 15), // Đá Luyện Trang Bị
                (10_021, 12), // Đá Tiến Cấp T.Bị Đỏ
            ],
            2 => &[
                (18_201, 10), // Tăng Kim Đơn
                (18_234, 8),  // Ám Kim Chân Quyết
                (19_062, 6),  // Tinh Hoa Tử Kim
                (18_209, 2),  // Mảnh Tăng Kim Hồn
                (19_028, 2),  // Mảnh Đá Long Hồn
                (19_064, 2),  // Mảnh Đá Hồn Tử Kim
            ],
            3 => &[
                (50_101, 2), // Mảnh Trương Liêu
                (50_102, 2), // Mảnh Tư Mã Ý
                (50_201, 2), // Mảnh Triệu Vân
                (50_202, 2), // Mảnh Gia Cát Lượng
                (50_301, 2), // Mảnh Chu Du
                (50_302, 2), // Mảnh Tôn Sách
                (50_401, 2), // Mảnh Lữ Bố
                (50_402, 2), // Mảnh Tả Từ
            ],
            _ => &[
                (5_201_001, 2), // Túi Chọn Mảnh Thần Binh Đỏ
                (5_201_002, 2), // Túi Chọn Mảnh Cẩm Nang Đỏ
                (10_022, 6),    // Vũ Khí-Tinh Hoa
                (10_023, 6),    // Nón-Tinh Hoa
                (10_024, 6),    // Giáp-Tinh Hoa
                (10_025, 6),    // Dây Chuyền-Tinh Hoa
                (10_015, 15),   // Tinh Hoa
            ],
        };

        let mut rolled_items: BTreeMap<u32, u32> = BTreeMap::new();
        let rolls = count.min(64);
        let mult = (count / rolls).max(1);
        let rem = count.saturating_sub(rolls * mult);
        for i in 0..rolls {
            let (tid, base_qty) = pool[(next_u64() as usize) % pool.len()];
            let batches = mult + if i < rem { 1 } else { 0 };
            let qty = u64::from(base_qty)
                .saturating_mul(lv_scale)
                .saturating_mul(u64::from(batches))
                .min(u64::from(u32::MAX)) as u32;
            let entry = rolled_items.entry(tid).or_insert(0);
            *entry = entry.saturating_add(qty.max(1));
        }

        let copper_gain = i64::from(count)
            .saturating_mul(i64::from(cur_lv.max(1)))
            .saturating_mul(match box_id {
                1 => 20_000,
                2 => 25_000,
                3 => 15_000,
                _ => 30_000,
            });
        let mut reward_entries = Vec::with_capacity(rolled_items.len() + 1);
        reward_entries.push(RewardEntry::Copper(copper_gain));
        for (&tid, &qty) in &rolled_items {
            reward_entries.push(RewardEntry::Item { tid, qty });
        }

        pushes.extend(grant_rewards_to_player(
            &mut staged_player,
            &reward_entries,
            now_ts,
        )?);

        *player = staged_player;
        let state = self.ensure_player_mut(player.uid);
        state[idx].1 += u64::from(count) * box_exp;

        let mut item_map = BTreeMap::new();
        for (tid, qty) in rolled_items {
            item_map.insert(tid.to_string(), DtoValue::from(qty));
        }
        Ok((
            DtoValue::map([
                ("copper", DtoValue::from(copper_gain)),
                ("item", DtoValue::Map(item_map)),
            ]),
            pushes,
        ))
    }

    pub fn box_level_up(&mut self, uid: u64, box_id: u32) -> Result<DtoValue, &'static str> {
        if !(1..=4).contains(&box_id) {
            return Err("invalid_box_id");
        }
        let idx = (box_id - 1) as usize;
        let (lv, exp) = self.ensure_player_mut(uid)[idx];
        let mut new_lv = lv;
        for (i, &req_exp) in Self::LEVEL_EXP.iter().enumerate() {
            if req_exp <= exp {
                new_lv = (i + 1) as u32;
            }
        }
        if new_lv <= lv {
            return Err("not_enough_box_exp");
        }
        self.ensure_player_mut(uid)[idx].0 = new_lv;
        Ok(DtoValue::from("ok"))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let arr = self.boxes.get(&uid)?;
        if arr == &[(1, 0), (1, 0), (1, 0), (1, 0)] {
            return None;
        }
        Some(DtoValue::Array(
            arr.iter()
                .map(|&(lv, exp)| DtoValue::array([DtoValue::from(lv), DtoValue::from(exp)]))
                .collect(),
        ))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(arr) = data.as_array() else {
            return;
        };
        if arr.len() != 4 {
            return;
        }
        let mut parsed = [(1u32, 0u64); 4];
        for (i, entry) in arr.iter().enumerate() {
            if let Some(pair) = entry.as_array() {
                let lv = pair.first().and_then(DtoValue::as_u32).unwrap_or(1).max(1);
                let exp = pair.get(1).and_then(DtoValue::as_u64).unwrap_or(0);
                parsed[i] = (lv, exp);
            }
        }
        self.boxes.insert(uid, parsed);
    }
}

/// Authentic unlock condition for a Time Machine Hero Book entry
/// (`timeMachine_hero.db:achievement_id` -> `timeMachine_achievement_hero.db`).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum HeroUnlockCondition {
    /// Achievement `type = 202`: player `level >= target`.
    Level(u32),
    /// Achievement `type = 203`: player `fight_force() >= target`.
    FightForce(u64),
}

/// Time Machine Hero Book (`tmHeroBook.*` / `heroBook.*`, `HeroUnlockData.lua`).
#[derive(Debug, Clone, Default)]
pub struct HeroBookEngine {
    pub(super) activated: BTreeMap<u64, BTreeSet<u32>>,
    /// Session-local set of `htid`s already pushed via `re.tmHeroBook.notify` as unlockable (`1`).
    notified: BTreeMap<u64, BTreeSet<u32>>,
}

impl HeroBookEngine {
    /// Exact 32 `htid`s with non-empty `achievement_id` in `timeMachine_hero.db`
    /// (verified against `timeMachine_achievement_hero.db`).
    pub const UNLOCKABLE_HERO_HTIDS: [u32; 32] = [
        101, 102, 103, 104, 106, 107, 109, 116, 201, 202, 203, 204, 205, 206, 207, 208, 301, 302,
        303, 304, 305, 306, 307, 312, 401, 402, 403, 404, 405, 406, 407, 409,
    ];

    /// Authentic `(htid, unlock_condition)` table extracted directly from
    /// `timeMachine_hero.db` + `timeMachine_achievement_hero.db` (16 Level + 16 FightForce).
    pub const UNLOCKABLE_HERO_RULES: [(u32, HeroUnlockCondition); 32] = [
        // 16 Level-gated heroes (`type = 202`)
        (402, HeroUnlockCondition::Level(10)),  // Tả Từ (Lv10)
        (302, HeroUnlockCondition::Level(20)),  // Tôn Sách (Lv20)
        (102, HeroUnlockCondition::Level(30)),  // Tư Mã Ý (Lv30)
        (202, HeroUnlockCondition::Level(40)),  // Gia Cát Lượng (Lv40)
        (403, HeroUnlockCondition::Level(80)),  // Vu Cát (Lv80)
        (303, HeroUnlockCondition::Level(85)),  // Lữ Mông (Lv85)
        (203, HeroUnlockCondition::Level(90)),  // Lưu Bị (Lv90)
        (103, HeroUnlockCondition::Level(95)),  // Quách Gia (Lv95)
        (104, HeroUnlockCondition::Level(110)), // Tuân Úc (Lv110)
        (204, HeroUnlockCondition::Level(115)), // Quan Vũ (Lv115)
        (304, HeroUnlockCondition::Level(120)), // Cam Ninh (Lv120)
        (404, HeroUnlockCondition::Level(125)), // Nam Hoa (Lv125)
        (405, HeroUnlockCondition::Level(135)), // Lô Trực (Lv135)
        (305, HeroUnlockCondition::Level(140)), // Văn Ương (Lv140)
        (205, HeroUnlockCondition::Level(145)), // Khương Duy (Lv145)
        (106, HeroUnlockCondition::Level(150)), // Tào Tháo (Lv150)
        // 16 Fight-Force-gated heroes (`type = 203`)
        (107, HeroUnlockCondition::FightForce(200_000)),    // Hạ Hầu Đôn (20 vạn)
        (206, HeroUnlockCondition::FightForce(400_000)),    // Bàng Thống (40 vạn)
        (306, HeroUnlockCondition::FightForce(600_000)),    // Thái Sử Từ (60 vạn)
        (406, HeroUnlockCondition::FightForce(800_000)),    // Điêu Thuyền (80 vạn)
        (407, HeroUnlockCondition::FightForce(2_000_000)),  // Giả Hủ (200 vạn)
        (307, HeroUnlockCondition::FightForce(4_000_000)),  // Lục Tốn (400 vạn)
        (207, HeroUnlockCondition::FightForce(6_000_000)),  // Mã Siêu (600 vạn)
        (109, HeroUnlockCondition::FightForce(8_000_000)),  // Hứa Chử (800 vạn)
        (116, HeroUnlockCondition::FightForce(10_000_000)), // Điển Vi (1000 vạn)
        (208, HeroUnlockCondition::FightForce(15_000_000)), // Trương Phi (1500 vạn)
        (312, HeroUnlockCondition::FightForce(20_000_000)), // Tôn Quyền (2000 vạn)
        (409, HeroUnlockCondition::FightForce(25_000_000)), // Đổng Trác (2500 vạn)
        (401, HeroUnlockCondition::FightForce(50_000_000)), // Lữ Bố (5000 vạn)
        (301, HeroUnlockCondition::FightForce(55_000_000)), // Chu Du (5500 vạn)
        (201, HeroUnlockCondition::FightForce(60_000_000)), // Triệu Vân (6000 vạn)
        (101, HeroUnlockCondition::FightForce(65_000_000)), // Trương Liêu (6500 vạn)
    ];

    pub fn is_unlockable_htid(htid: u32) -> bool {
        Self::UNLOCKABLE_HERO_HTIDS.contains(&htid)
    }

    pub fn unlock_condition(htid: u32) -> Option<HeroUnlockCondition> {
        Self::UNLOCKABLE_HERO_RULES
            .iter()
            .find_map(|&(id, cond)| (id == htid).then_some(cond))
    }

    pub fn is_condition_met(player: &PlayerState, cond: HeroUnlockCondition) -> bool {
        match cond {
            HeroUnlockCondition::Level(req_lv) => player.level >= req_lv,
            HeroUnlockCondition::FightForce(req_ff) => player.fight_force() >= req_ff,
        }
    }

    pub fn new() -> Self {
        Self::default()
    }

    /// Returns map `{ [htid_str]: 0 (locked) | 1 (unlockable) | 2 (activated) }`
    /// (`HeroUnlockData:parseData` & `BagSoulPanel:addUnlockHero`),
    /// excluding protagonist `1`/`2` and all non-book hero templates.
    pub fn get_info(&self, player: &PlayerState) -> DtoValue {
        let mut out = BTreeMap::new();
        let act_set = self.activated.get(&player.uid);
        for &(htid, cond) in &Self::UNLOCKABLE_HERO_RULES {
            let status = if act_set.is_some_and(|s| s.contains(&htid)) {
                2u32
            } else if player.roster.heroes.values().any(|h| h.htid == htid)
                || Self::is_condition_met(player, cond)
            {
                1u32
            } else {
                0u32
            };
            out.insert(htid.to_string(), DtoValue::from(status));
        }
        DtoValue::Map(out)
    }

    /// Computes any newly unlockable (`status == 1`) heroes that have not yet been notified
    /// to `player.uid` in this session, returning a `re.tmHeroBook.notify` delta payload.
    pub fn collect_newly_unlockable_push(
        &mut self,
        player: &PlayerState,
        now_ts: u64,
    ) -> Option<PushPacket> {
        let act_set = self.activated.get(&player.uid);
        let notif_set = self.notified.entry(player.uid).or_default();
        let mut delta = BTreeMap::new();
        for &(htid, cond) in &Self::UNLOCKABLE_HERO_RULES {
            if act_set.is_some_and(|s| s.contains(&htid)) {
                continue;
            }
            if player.roster.heroes.values().any(|h| h.htid == htid) {
                continue;
            }
            if Self::is_condition_met(player, cond) && notif_set.insert(htid) {
                delta.insert(htid.to_string(), DtoValue::from(1u32));
            }
        }
        if delta.is_empty() {
            None
        } else {
            Some(PushPacket::new(
                "re.tmHeroBook.notify",
                DtoValue::Map(delta),
                now_ts,
            ))
        }
    }

    /// Activates an unlockable Time Machine hero (`tmHeroBook.activate`), granting the hero
    /// into `player.roster` (with `re.hero.new` -> `re.tmHero.new` push) if not already owned.
    pub fn activate(
        &mut self,
        player: &mut PlayerState,
        htid: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let cond = Self::unlock_condition(htid).ok_or("invalid_htid")?;
        let already_owned = player.roster.heroes.values().any(|h| h.htid == htid);
        if !already_owned && !Self::is_condition_met(player, cond) {
            return Err("unlock_condition_not_met");
        }
        let inserted = self.activated.entry(player.uid).or_default().insert(htid);
        let mut pushes = Vec::new();
        if inserted && !already_owned {
            let (_hero, hero_push) = player.roster.recruit_hero_to_bench(htid, 1, now_ts);
            pushes.push(hero_push);
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let set: Vec<DtoValue> = self
            .activated
            .get(&uid)?
            .iter()
            .copied()
            .filter(|&htid| Self::is_unlockable_htid(htid))
            .map(DtoValue::from)
            .collect();
        if set.is_empty() {
            return None;
        }
        Some(DtoValue::Array(set))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        if let Some(arr) = data.as_array() {
            let set: BTreeSet<u32> = arr
                .iter()
                .filter_map(DtoValue::as_u32)
                .filter(|&htid| Self::is_unlockable_htid(htid))
                .collect();
            if !set.is_empty() {
                self.activated.insert(uid, set);
            }
        }
    }
}

/// Time Machine Cross-Guild Super Map Tasks (`tmCrossGuildWar.getTaskInfo`, `SuperMapTaskData.lua:37-47`).
/// Every returned key MUST exist in `timeMachine_clanContend_task.db` (`101..=110`, `151..=165`).
#[derive(Debug, Clone, Default)]
pub struct SuperMapTaskEngine {
    pub(super) tasks: BTreeMap<u64, BTreeMap<u32, (u32, u32)>>,
}

impl SuperMapTaskEngine {
    pub fn new() -> Self {
        Self::default()
    }

    pub fn is_valid_task_id(task_id: u32) -> bool {
        (101..=110).contains(&task_id) || (151..=165).contains(&task_id)
    }

    pub fn get_task_info(&self, uid: u64) -> DtoValue {
        let mut out = BTreeMap::new();
        if let Some(map) = self.tasks.get(&uid) {
            for (&tid, &(cur, claimed)) in map {
                if Self::is_valid_task_id(tid) {
                    out.insert(
                        tid.to_string(),
                        DtoValue::array([DtoValue::from(cur), DtoValue::from(claimed)]),
                    );
                }
            }
        }
        DtoValue::Map(out)
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let map = self.tasks.get(&uid)?;
        if map.is_empty() {
            return None;
        }
        let mut out = BTreeMap::new();
        for (&tid, &(cur, claimed)) in map {
            out.insert(
                tid.to_string(),
                DtoValue::array([DtoValue::from(cur), DtoValue::from(claimed)]),
            );
        }
        Some(DtoValue::Map(out))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else {
            return;
        };
        let mut parsed = BTreeMap::new();
        for (k, v) in m {
            if let (Ok(tid), Some(arr)) = (k.parse::<u32>(), v.as_array()) {
                if Self::is_valid_task_id(tid) {
                    let cur = arr.first().and_then(DtoValue::as_u32).unwrap_or(0);
                    let claimed = arr.get(1).and_then(DtoValue::as_u32).unwrap_or(0);
                    parsed.insert(tid, (cur, claimed));
                }
            }
        }
        if !parsed.is_empty() {
            self.tasks.insert(uid, parsed);
        }
    }
}

/// Persistent per-player SuperMap battle state (`[tm]CrossGuildWar.*`).
#[derive(Debug, Clone)]
pub struct SuperMapPlayerState {
    pub registered: bool,
    pub in_map: bool,
    pub state: u32,
    pub points: u32,
    pub energy: u32,
    pub dead_num: u32,
    pub last_dead_time: u64,
    pub free_revive_num: u32,
    pub current_build_id: u32,
    pub target_build_id: u32,
    pub march_start_time: u64,
    pub march_need_sec: u32,
    pub proceed_start_time: u64,
    pub pvp_kills: u32,
    pub pve_kills: u32,
    pub claimed_guild_gifts: BTreeSet<String>,
    pub battle_logs: Vec<(u64, u64, u32, u32, String, u64)>,
}

impl Default for SuperMapPlayerState {
    fn default() -> Self {
        Self {
            registered: false,
            in_map: false,
            state: 1, // GWUS_WATCH
            points: 0,
            energy: 100,
            dead_num: 0,
            last_dead_time: 0,
            free_revive_num: 0,
            current_build_id: 100_601,
            target_build_id: 0,
            march_start_time: 0,
            march_need_sec: 0,
            proceed_start_time: 0,
            pvp_kills: 0,
            pve_kills: 0,
            claimed_guild_gifts: BTreeSet::new(),
            battle_logs: Vec::new(),
        }
    }
}

/// Time Machine & Base Cross-Guild SuperMap Engine (`[tm]CrossGuildWar.*`, `SuperMap*Proxy.lua`).
#[derive(Debug, Clone, Default)]
pub struct SuperMapEngine {
    pub(super) players: BTreeMap<u64, SuperMapPlayerState>,
}

impl SuperMapEngine {
    pub fn new() -> Self {
        Self::default()
    }

    fn effective_guild_id(p: &PlayerState) -> u64 {
        if p.cross_guild_id > 0 {
            p.cross_guild_id
        } else if p.guild_id > 0 {
            p.guild_id
        } else {
            10_000 + (p.uid % 10_000)
        }
    }

    fn effective_guild_name(p: &PlayerState) -> String {
        if !p.cross_guild_name.is_empty() {
            p.cross_guild_name.clone()
        } else if !p.guild_name.is_empty() {
            p.guild_name.clone()
        } else {
            format!("Quân Đoàn {}", p.uname)
        }
    }

    fn effective_guild_level(p: &PlayerState) -> u32 {
        if p.cross_guild_id > 0 {
            p.cross_guild_level.max(1)
        } else {
            5
        }
    }

    fn effective_guild_icon(p: &PlayerState) -> u32 {
        if p.cross_guild_id > 0 {
            p.cross_guild_icon.max(1)
        } else {
            1
        }
    }

    fn build_march_dto(st: &SuperMapPlayerState) -> DtoValue {
        let march_end = if st.march_need_sec > 0 {
            st.march_start_time + u64::from(st.march_need_sec)
        } else {
            0
        };
        DtoValue::map([
            ("CurrentBuildId", DtoValue::from(st.current_build_id)),
            ("TargetBuildId", DtoValue::from(st.target_build_id)),
            ("MarchStartTime", DtoValue::from(st.march_start_time)),
            ("MarchEndTime", DtoValue::from(march_end)),
            ("MarchNeedSec", DtoValue::from(st.march_need_sec)),
        ])
    }

    fn build_war_info_dto(st: &SuperMapPlayerState) -> DtoValue {
        DtoValue::map([
            ("State", DtoValue::from(st.state)),
            ("Energy", DtoValue::from(st.energy)),
            ("MarchData", Self::build_march_dto(st)),
        ])
    }

    fn build_base_user_info_dto(p: &PlayerState) -> DtoValue {
        let sid = parse_server_id_num(&p.server_id);
        let gid = Self::effective_guild_id(p);
        DtoValue::map([
            ("Uid", DtoValue::from(p.uid)),
            ("Pid", DtoValue::from(p.pid.as_str())),
            ("RoleName", DtoValue::from(p.uname.as_str())),
            ("ServerId", DtoValue::from(sid)),
            ("Power", DtoValue::from(p.fight_force())),
            ("GuildId", DtoValue::from(gid)),
            ("UtID", DtoValue::from(p.utid.max(1))),
            ("DressID", DtoValue::from(p.dress_id)),
            ("TitleID", DtoValue::from(p.title_id)),
            ("AvatarID", DtoValue::from(p.avatar_id)),
            ("Quality", DtoValue::from(p.quality.max(2))),
            ("Level", DtoValue::from(p.level)),
            ("Vip", DtoValue::from(p.vip)),
        ])
    }

    fn build_all_data_dto(
        &self,
        player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> DtoValue {
        let st = self.players.get(&player.uid).cloned().unwrap_or_default();
        let my_gid = Self::effective_guild_id(player);
        let my_gname = Self::effective_guild_name(player);
        let sid = parse_server_id_num(&player.server_id);

        let self_info = DtoValue::map([
            ("ReviveReduction", DtoValue::from(0u32)),
            ("Points", DtoValue::from(st.points)),
            ("DeadNum", DtoValue::from(st.dead_num)),
            ("LastDeadTime", DtoValue::from(st.last_dead_time)),
            ("FreeReviveNum", DtoValue::from(st.free_revive_num)),
            ("Power", DtoValue::from(player.fight_force())),
            ("UserWarInfo", Self::build_war_info_dto(&st)),
        ]);

        let mut user_list = Vec::new();
        let mut guild_map: BTreeMap<u64, (String, u32)> = BTreeMap::new();
        guild_map.insert(my_gid, (my_gname, sid));
        for (&other_uid, other) in all_players {
            if other_uid == player.uid {
                continue;
            }
            let ost = self.players.get(&other_uid).cloned().unwrap_or_default();
            let ogid = Self::effective_guild_id(other);
            guild_map
                .entry(ogid)
                .or_insert_with(|| (Self::effective_guild_name(other), parse_server_id_num(&other.server_id)));
            user_list.push(DtoValue::map([
                ("UserWarInfo", Self::build_war_info_dto(&ost)),
                ("UserInfo", Self::build_base_user_info_dto(other)),
            ]));
        }

        let rival_gid = 99_001u64;
        guild_map
            .entry(rival_gid)
            .or_insert_with(|| ("Bá Nghiệp Quân".to_owned(), sid));

        // Authentic `timeMachine_clanContend_city` (`100601`, `100301`, `100302`) and
        // `timeMachine_clanContend_build` (`1003`, `1002`, `1005`) IDs.
        let build_list = DtoValue::Array(vec![
            DtoValue::map([
                ("BuildId", DtoValue::from(100_601u32)),
                ("BuildHP", DtoValue::from(15u32)),
                ("GuildId", DtoValue::from(my_gid)),
                ("InitGuildId", DtoValue::from(my_gid)),
                ("BuildTId", DtoValue::from(1003u32)),
                ("TiledPos", DtoValue::from(23_017u64)),
                ("DoBattleQueue", DtoValue::Array(Vec::new())),
            ]),
            DtoValue::map([
                ("BuildId", DtoValue::from(100_301u32)),
                ("BuildHP", DtoValue::from(25u32)),
                ("GuildId", DtoValue::from(0u64)),
                ("InitGuildId", DtoValue::from(0u64)),
                ("BuildTId", DtoValue::from(1002u32)),
                ("TiledPos", DtoValue::from(24_017u64)),
                ("DoBattleQueue", DtoValue::Array(Vec::new())),
            ]),
            DtoValue::map([
                ("BuildId", DtoValue::from(100_302u32)),
                ("BuildHP", DtoValue::from(60u32)),
                ("GuildId", DtoValue::from(rival_gid)),
                ("InitGuildId", DtoValue::from(rival_gid)),
                ("BuildTId", DtoValue::from(1005u32)),
                ("TiledPos", DtoValue::from(25_017u64)),
                ("DoBattleQueue", DtoValue::Array(Vec::new())),
            ]),
        ]);

        let join_guilds: Vec<DtoValue> = guild_map
            .into_iter()
            .map(|(gid, (gname, gsid))| {
                DtoValue::map([
                    ("GuildId", DtoValue::from(gid)),
                    ("GuildName", DtoValue::from(gname)),
                    ("ServerId", DtoValue::from(gsid)),
                ])
            })
            .collect();

        DtoValue::map([
            ("BattleField", DtoValue::from(1u32)),
            ("SelfUserInfo", self_info),
            ("UserList", DtoValue::Array(user_list)),
            ("BuildList", build_list),
            ("JoinGuildInfo", DtoValue::Array(join_guilds)),
        ])
    }

    pub fn user_enter(
        &mut self,
        player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
        now_ts: u64,
    ) -> (DtoValue, Vec<PushPacket>) {
        {
            let st = self.players.entry(player.uid).or_default();
            st.in_map = true;
            if st.proceed_start_time == 0 {
                st.proceed_start_time = now_ts.saturating_sub(3_600);
            }
        }
        let all_data = self.build_all_data_dto(player, all_players);
        let pushes = vec![PushPacket::new("guildWar.PushUserMapAllData", all_data, now_ts)];
        let ret = DtoValue::map([
            ("err", DtoValue::from(0u32)),
            ("ret", DtoValue::from("ok")),
            ("guild_gift", DtoValue::Map(BTreeMap::new())),
            ("speed_up_cost", DtoValue::from(20u32)),
        ]);
        (ret, pushes)
    }

    pub fn user_leave(&mut self, uid: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        st.in_map = false;
        DtoValue::map([
            ("err", DtoValue::from(0u32)),
            ("ret", DtoValue::from("ok")),
        ])
    }

    pub fn just_play(&mut self, uid: u64, now_ts: u64) -> (DtoValue, Vec<PushPacket>) {
        let st = self.players.entry(uid).or_default();
        st.in_map = true;
        st.state = 3; // GWUS_DEF_ATK
        let state_push = PushPacket::new(
            "guildWar.PushUserStateChange",
            DtoValue::map([
                ("Uid", DtoValue::from(uid)),
                ("State", DtoValue::from(st.state)),
            ]),
            now_ts,
        );
        let ret = DtoValue::map([
            ("err", DtoValue::from(0u32)),
            ("ReviveReduction", DtoValue::from(0u32)),
            ("speed_up_cost", DtoValue::from(20u32)),
        ]);
        (ret, vec![state_push])
    }

    pub fn pre_march(&self, _uid: u64, target_build_id: u32) -> DtoValue {
        let sec = if target_build_id > 0 { 5u32 } else { 0u32 };
        DtoValue::map([
            ("err", DtoValue::from(0u32)),
            ("ret", DtoValue::from(sec)),
        ])
    }

    pub fn march(
        &mut self,
        uid: u64,
        target_build_id: u32,
        now_ts: u64,
    ) -> (DtoValue, Vec<PushPacket>) {
        let target = if target_build_id > 0 {
            target_build_id
        } else {
            100_301
        };
        let st = self.players.entry(uid).or_default();
        st.state = 2; // GWUS_MARCH
        st.target_build_id = target;
        st.march_start_time = now_ts;
        st.march_need_sec = 5;
        st.energy = st.energy.saturating_sub(1);
        let march_push = PushPacket::new(
            "guildWar.PushUserMarch",
            DtoValue::map([
                ("Uid", DtoValue::from(uid)),
                ("State", DtoValue::from(st.state)),
                ("MarchData", Self::build_march_dto(st)),
            ]),
            now_ts,
        );
        let ret = DtoValue::map([
            ("err", DtoValue::from(0u32)),
            ("Uid", DtoValue::from(uid)),
            ("TargetBuildId", DtoValue::from(target)),
        ]);
        (ret, vec![march_push])
    }

    pub fn march_speed_up(&mut self, uid: u64, now_ts: u64) -> (DtoValue, Vec<PushPacket>) {
        let st = self.players.entry(uid).or_default();
        if st.target_build_id > 0 {
            st.current_build_id = st.target_build_id;
        }
        st.target_build_id = 0;
        st.march_need_sec = 0;
        st.state = 3; // GWUS_DEF_ATK
        let pos_push = PushPacket::new(
            "guildWar.PushUserChangePos",
            DtoValue::map([
                ("Uid", DtoValue::from(uid)),
                ("State", DtoValue::from(st.state)),
                ("MarchData", Self::build_march_dto(st)),
            ]),
            now_ts,
        );
        let ret = DtoValue::map([
            ("err", DtoValue::from(0u32)),
            ("ret", DtoValue::from("ok")),
        ]);
        (ret, vec![pos_push])
    }

    pub fn reborn(&mut self, uid: u64, now_ts: u64) -> (DtoValue, Vec<PushPacket>) {
        let st = self.players.entry(uid).or_default();
        st.state = 4; // GWUS_DEAD
        st.dead_num = st.dead_num.saturating_add(1);
        st.last_dead_time = now_ts;
        let state_push = PushPacket::new(
            "guildWar.PushUserStateChange",
            DtoValue::map([
                ("Uid", DtoValue::from(uid)),
                ("State", DtoValue::from(st.state)),
                ("DeadNum", DtoValue::from(st.dead_num)),
                ("LastDeadTime", DtoValue::from(st.last_dead_time)),
            ]),
            now_ts,
        );
        let ret = DtoValue::map([
            ("err", DtoValue::from(0u32)),
            ("ret", DtoValue::from("ok")),
        ]);
        (ret, vec![state_push])
    }

    pub fn revive(&mut self, uid: u64, now_ts: u64) -> (DtoValue, Vec<PushPacket>) {
        let st = self.players.entry(uid).or_default();
        st.state = 3; // GWUS_DEF_ATK
        st.free_revive_num = st.free_revive_num.saturating_add(1);
        st.energy = st.energy.max(100);
        let revive_push = PushPacket::new(
            "guildWar.PushUserRevive",
            DtoValue::map([
                ("Uid", DtoValue::from(uid)),
                ("State", DtoValue::from(st.state)),
                ("FreeReviveNum", DtoValue::from(st.free_revive_num)),
            ]),
            now_ts,
        );
        let ret = DtoValue::map([
            ("err", DtoValue::from(0u32)),
            ("ret", DtoValue::from("ok")),
        ]);
        (ret, vec![revive_push])
    }

    pub fn challenge(
        &mut self,
        player: &mut PlayerState,
        target_uid: u64,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> (DtoValue, Vec<PushPacket>) {
        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(player);
        let t2 = vec![CombatUnit::monster(90_000_001, 100_101, 0, player.level.max(1))];
        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            player.fight_force(),
            player.dress_id,
        );
        let u2 = build_user_battle_dto(
            target_uid,
            if target_uid == 0 {
                "Thủ Vệ Thành Trì"
            } else {
                "Đối Thủ Bá Nghiệp"
            },
            player.level.max(1),
            0,
            player.fight_force() / 2,
            0,
        );
        let sim = simulate_battle(brid, false, &t1, &t2, u1, u2, &[]);
        let is_win = sim.is_win;
        copy_engine.record_battle(sim);

        let st = self.players.entry(player.uid).or_default();
        let gain_pts = if is_win {
            if target_uid == 0 { 1 } else { 10 }
        } else {
            1
        };
        st.points = st.points.saturating_add(gain_pts);
        st.energy = st.energy.saturating_sub(if target_uid == 0 { 1 } else { 5 });
        if is_win {
            if target_uid == 0 {
                st.pve_kills = st.pve_kills.saturating_add(1);
            } else {
                st.pvp_kills = st.pvp_kills.saturating_add(1);
            }
        }
        st.battle_logs.push((
            player.uid,
            target_uid,
            st.current_build_id,
            u32::from(is_win),
            brid.to_string(),
            now_ts,
        ));
        if st.battle_logs.len() > 50 {
            let excess = st.battle_logs.len() - 50;
            st.battle_logs.drain(0..excess);
        }

        let pts_push = PushPacket::new(
            "guildWar.PushUserPointsChange",
            DtoValue::map([
                ("Uid", DtoValue::from(player.uid)),
                ("Points", DtoValue::from(st.points)),
            ]),
            now_ts,
        );
        let ret = DtoValue::map([
            ("err", DtoValue::from(0u32)),
            ("ret", DtoValue::from("ok")),
            ("brid", DtoValue::from(brid)),
            ("isWin", DtoValue::from(is_win)),
            ("points", DtoValue::from(st.points)),
        ]);
        (ret, vec![pts_push])
    }

    pub fn register(&mut self, player: &PlayerState) -> DtoValue {
        let st = self.players.entry(player.uid).or_default();
        let ret_status = if st.registered { "have_reg" } else { "ok" };
        st.registered = true;
        let fc = player.fight_force().max(10_000_000);
        DtoValue::map([
            ("ret", DtoValue::from(ret_status)),
            (
                "limit",
                DtoValue::map([
                    ("mem_num", DtoValue::from(15u32)),
                    ("fight_force", DtoValue::from(fc)),
                    ("sign_num", DtoValue::from(5u32)),
                ]),
            ),
        ])
    }

    pub fn get_proceed_info(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        if st.proceed_start_time == 0 {
            st.proceed_start_time = now_ts.saturating_sub(3_600);
        }
        let mut build_info = BTreeMap::new();
        build_info.insert("1001".to_owned(), DtoValue::from(1u32));
        build_info.insert("1002".to_owned(), DtoValue::from(1u32));
        DtoValue::map([
            ("build_code", DtoValue::from(3u32)),
            ("start_time", DtoValue::from(st.proceed_start_time)),
            ("build_info", DtoValue::Map(build_info)),
        ])
    }

    pub fn receive_proceed(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let rewards = [RewardEntry::Copper(50_000)];
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.players.entry(player.uid).or_default().proceed_start_time = now_ts;
        let reward_arr = DtoValue::Array(rewards.iter().copied().map(RewardEntry::to_triplet_dto).collect());
        let mut build_info = BTreeMap::new();
        build_info.insert("1001".to_owned(), DtoValue::from(1u32));
        build_info.insert("1002".to_owned(), DtoValue::from(1u32));
        let ret = DtoValue::map([
            ("build_code", DtoValue::from(3u32)),
            ("start_time", DtoValue::from(now_ts)),
            ("build_info", DtoValue::Map(build_info)),
            ("reward", reward_arr),
        ]);
        Ok((ret, pushes))
    }

    pub fn receive_guild_gift(
        &mut self,
        player: &mut PlayerState,
        product_id: u32,
        gift_index: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let key = format!("{product_id}_{gift_index}");
        if self
            .players
            .get(&player.uid)
            .is_some_and(|st| st.claimed_guild_gifts.contains(&key))
        {
            return Ok((DtoValue::from("busy"), Vec::new()));
        }
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Copper(25_000), RewardEntry::TmTreasureCoin(50)],
            now_ts,
        )?;
        self.players
            .entry(player.uid)
            .or_default()
            .claimed_guild_gifts
            .insert(key);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn get_guild_rank_list(
        &self,
        player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> DtoValue {
        let mut by_guild: BTreeMap<u64, (String, u32, u64, u32, u32, u32)> = BTreeMap::new();
        for p in all_players.values() {
            let gid = Self::effective_guild_id(p);
            let sid = parse_server_id_num(&p.server_id);
            let pts = u64::from(self.players.get(&p.uid).map_or(0, |s| s.points));
            let entry = by_guild.entry(gid).or_insert_with(|| {
                (
                    Self::effective_guild_name(p),
                    sid,
                    0,
                    0,
                    Self::effective_guild_level(p),
                    Self::effective_guild_icon(p),
                )
            });
            entry.2 = entry.2.saturating_add(p.fight_force());
            entry.3 = entry.3.saturating_add(pts as u32);
        }
        let my_gid = Self::effective_guild_id(player);
        let mut rows: Vec<(u64, String, u32, u64, u32, u32, u32)> = by_guild
            .into_iter()
            .map(|(gid, (name, sid, fc, pts, lv, icon))| (gid, name, sid, fc, pts, lv, icon))
            .collect();
        rows.sort_by(|a, b| b.4.cmp(&a.4).then_with(|| b.3.cmp(&a.3)));

        let mut rank_list = BTreeMap::new();
        let mut self_rank = 1u32;
        let mut self_point = 0u32;
        for (idx, (gid, name, sid, fc, pts, lv, icon)) in rows.into_iter().take(50).enumerate() {
            let r = (idx + 1) as u32;
            if gid == my_gid {
                self_rank = r;
                self_point = pts;
            }
            rank_list.insert(
                r.to_string(),
                DtoValue::map([
                    ("cross_guild_id", DtoValue::from(gid)),
                    ("guild_id", DtoValue::from(gid)),
                    ("guild_name", DtoValue::from(name)),
                    ("guild_level", DtoValue::from(lv)),
                    ("fight_force", DtoValue::from(fc)),
                    ("guild_fight_force", DtoValue::from(fc)),
                    ("guild_icon", DtoValue::from(icon)),
                    ("guild_sid", DtoValue::from(sid)),
                    ("server_id", DtoValue::from(sid)),
                    ("points", DtoValue::from(pts)),
                    ("grain_num", DtoValue::from(0u32)),
                ]),
            );
        }

        DtoValue::map([
            ("rank_list", DtoValue::Map(rank_list)),
            ("bf_index", DtoValue::from(1u32)),
            ("self_rank", DtoValue::from(self_rank)),
            ("self_point", DtoValue::from(self_point)),
        ])
    }

    pub fn get_personal_rank_list(
        &self,
        player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> DtoValue {
        let mut entries: Vec<(&PlayerState, u32)> = all_players
            .values()
            .map(|p| (p, self.players.get(&p.uid).map_or(0, |s| s.points)))
            .collect();
        entries.sort_by(|a, b| b.1.cmp(&a.1).then_with(|| b.0.fight_force().cmp(&a.0.fight_force())));

        let mut rank_list = BTreeMap::new();
        let mut self_rank = 1u32;
        let mut self_point = 0u32;
        for (idx, (p, pts)) in entries.into_iter().take(50).enumerate() {
            let r = (idx + 1) as u32;
            if p.uid == player.uid {
                self_rank = r;
                self_point = pts;
            }
            let sid = parse_server_id_num(&p.server_id);
            let gid = Self::effective_guild_id(p);
            rank_list.insert(
                r.to_string(),
                DtoValue::map([
                    ("uid", DtoValue::from(p.uid)),
                    ("cg_uid", DtoValue::from(p.uid)),
                    ("pid", DtoValue::from(p.pid.as_str())),
                    ("uname", DtoValue::from(p.uname.as_str())),
                    ("quality", DtoValue::from(p.quality.max(2))),
                    ("vip", DtoValue::from(p.vip)),
                    ("dress_id", DtoValue::from(p.dress_id.max(1))),
                    ("avatar_id", DtoValue::from(p.avatar_id)),
                    ("title_id", DtoValue::from(p.title_id)),
                    ("htid", DtoValue::from(p.utid.max(1))),
                    ("utid", DtoValue::from(p.utid.max(1))),
                    ("level", DtoValue::from(p.level)),
                    ("fight_force", DtoValue::from(p.fight_force())),
                    ("server_id", DtoValue::from(sid)),
                    ("points", DtoValue::from(pts)),
                    ("cross_guild_id", DtoValue::from(gid)),
                    ("guild_id", DtoValue::from(gid)),
                    ("guild_name", DtoValue::from(Self::effective_guild_name(p))),
                    ("guild_level", DtoValue::from(Self::effective_guild_level(p))),
                    ("guild_icon", DtoValue::from(Self::effective_guild_icon(p))),
                    ("guild_sid", DtoValue::from(sid)),
                ]),
            );
        }

        DtoValue::map([
            ("rank_list", DtoValue::Map(rank_list)),
            ("self_rank", DtoValue::from(self_rank)),
            ("self_point", DtoValue::from(self_point)),
        ])
    }

    pub fn get_promoted(
        &self,
        player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> DtoValue {
        let mut guild_entries = Vec::new();
        let mut seen = BTreeSet::new();
        for p in all_players.values() {
            let gid = Self::effective_guild_id(p);
            if seen.insert(gid) {
                guild_entries.push(DtoValue::map([
                    ("cross_guild_id", DtoValue::from(gid)),
                    ("guild_name", DtoValue::from(Self::effective_guild_name(p))),
                    ("guild_sid", DtoValue::from(parse_server_id_num(&p.server_id))),
                    ("fight_force", DtoValue::from(p.fight_force())),
                    ("guild_icon", DtoValue::from(Self::effective_guild_icon(p))),
                    ("guild_level", DtoValue::from(Self::effective_guild_level(p))),
                ]));
            }
        }
        if guild_entries.is_empty() {
            let gid = Self::effective_guild_id(player);
            guild_entries.push(DtoValue::map([
                ("cross_guild_id", DtoValue::from(gid)),
                ("guild_name", DtoValue::from(Self::effective_guild_name(player))),
                ("guild_sid", DtoValue::from(parse_server_id_num(&player.server_id))),
                ("fight_force", DtoValue::from(player.fight_force())),
                ("guild_icon", DtoValue::from(Self::effective_guild_icon(player))),
                ("guild_level", DtoValue::from(Self::effective_guild_level(player))),
            ]));
        }

        let empty_group = DtoValue::map([
            ("1", DtoValue::Array(Vec::new())),
            ("2", DtoValue::Array(Vec::new())),
            ("3", DtoValue::Array(Vec::new())),
            ("4", DtoValue::Array(Vec::new())),
        ]);
        let page1 = DtoValue::map([
            ("1", DtoValue::Array(guild_entries)),
            ("2", DtoValue::Array(Vec::new())),
            ("3", DtoValue::Array(Vec::new())),
            ("4", DtoValue::Array(Vec::new())),
        ]);
        DtoValue::map([("1", page1), ("2", empty_group)])
    }

    pub fn get_joint_member_list(
        &self,
        target_guild_id: u64,
        fallback_player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> DtoValue {
        let mut members: Vec<DtoValue> = all_players
            .values()
            .filter(|p| target_guild_id == 0 || Self::effective_guild_id(p) == target_guild_id)
            .map(|p| {
                DtoValue::map([
                    ("uid", DtoValue::from(p.uid)),
                    ("pid", DtoValue::from(p.pid.as_str())),
                    ("uname", DtoValue::from(p.uname.as_str())),
                    ("fight_force", DtoValue::from(p.fight_force())),
                    ("server_id", DtoValue::from(parse_server_id_num(&p.server_id))),
                    ("quality", DtoValue::from(p.quality.max(2))),
                    ("dress_id", DtoValue::from(p.dress_id.max(1))),
                    ("avatar_id", DtoValue::from(p.avatar_id)),
                    ("title_id", DtoValue::from(p.title_id)),
                    ("utid", DtoValue::from(p.utid.max(1))),
                    ("level", DtoValue::from(p.level)),
                ])
            })
            .collect();
        if members.is_empty() {
            members.push(DtoValue::map([
                ("uid", DtoValue::from(fallback_player.uid)),
                ("pid", DtoValue::from(fallback_player.pid.as_str())),
                ("uname", DtoValue::from(fallback_player.uname.as_str())),
                ("fight_force", DtoValue::from(fallback_player.fight_force())),
                (
                    "server_id",
                    DtoValue::from(parse_server_id_num(&fallback_player.server_id)),
                ),
                ("quality", DtoValue::from(fallback_player.quality.max(2))),
                ("dress_id", DtoValue::from(fallback_player.dress_id.max(1))),
                ("avatar_id", DtoValue::from(fallback_player.avatar_id)),
                ("title_id", DtoValue::from(fallback_player.title_id)),
                ("utid", DtoValue::from(fallback_player.utid.max(1))),
                ("level", DtoValue::from(fallback_player.level)),
            ]));
        }
        DtoValue::Array(members)
    }

    pub fn get_guild_battle_log(
        &self,
        player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> DtoValue {
        let my_gid = Self::effective_guild_id(player);
        let mut guild_user_list = Vec::new();
        let mut rival_user_list = BTreeMap::new();
        let mut user_ex_list = Vec::new();
        let mut battle_logs = Vec::new();

        for p in all_players.values() {
            let st = self.players.get(&p.uid).cloned().unwrap_or_default();
            let u_dto = Self::build_base_user_info_dto(p);
            if Self::effective_guild_id(p) == my_gid {
                guild_user_list.push(u_dto);
                user_ex_list.push(DtoValue::map([
                    ("Uid", DtoValue::from(p.uid)),
                    ("PvPKillNum", DtoValue::from(st.pvp_kills)),
                    ("PvEKillNum", DtoValue::from(st.pve_kills)),
                ]));
                for &(atk_uid, def_uid, build_id, is_atk_win, ref rid, btime) in &st.battle_logs {
                    battle_logs.push(DtoValue::map([
                        ("AtkUid", DtoValue::from(atk_uid)),
                        ("DefUid", DtoValue::from(def_uid)),
                        ("BuildId", DtoValue::from(build_id)),
                        ("IsAtkWin", DtoValue::from(is_atk_win)),
                        ("ReportId", DtoValue::from(rid.as_str())),
                        ("BattleTime", DtoValue::from(btime)),
                    ]));
                }
            } else {
                rival_user_list.insert(p.uid.to_string(), u_dto);
            }
        }

        DtoValue::map([
            ("err", DtoValue::from(0u32)),
            (
                "ret",
                DtoValue::map([
                    ("RivalUserList", DtoValue::Map(rival_user_list)),
                    ("GuildUserList", DtoValue::Array(guild_user_list)),
                    ("UserExList", DtoValue::Array(user_ex_list)),
                    ("UserBattleLogList", DtoValue::Array(battle_logs)),
                ]),
            ),
        ])
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let st = self.players.get(&uid)?;
        let is_default = !st.registered
            && !st.in_map
            && st.points == 0
            && st.dead_num == 0
            && st.free_revive_num == 0
            && st.proceed_start_time == 0
            && st.claimed_guild_gifts.is_empty()
            && st.battle_logs.is_empty();
        if is_default {
            return None;
        }
        Some(DtoValue::map([
            ("registered", DtoValue::from(st.registered)),
            ("points", DtoValue::from(st.points)),
            ("energy", DtoValue::from(st.energy)),
            ("dead_num", DtoValue::from(st.dead_num)),
            ("last_dead_time", DtoValue::from(st.last_dead_time)),
            ("free_revive_num", DtoValue::from(st.free_revive_num)),
            ("current_build_id", DtoValue::from(st.current_build_id)),
            ("proceed_start_time", DtoValue::from(st.proceed_start_time)),
            ("pvp_kills", DtoValue::from(st.pvp_kills)),
            ("pve_kills", DtoValue::from(st.pve_kills)),
            (
                "claimed_guild_gifts",
                DtoValue::Array(
                    st.claimed_guild_gifts
                        .iter()
                        .map(|k| DtoValue::from(k.as_str()))
                        .collect(),
                ),
            ),
            (
                "battle_logs",
                DtoValue::Array(
                    st.battle_logs
                        .iter()
                        .map(|(atk_uid, def_uid, build_id, is_atk_win, rid, btime)| {
                            DtoValue::map([
                                ("atk_uid", DtoValue::from(*atk_uid)),
                                ("def_uid", DtoValue::from(*def_uid)),
                                ("build_id", DtoValue::from(*build_id)),
                                ("is_atk_win", DtoValue::from(*is_atk_win)),
                                ("rid", DtoValue::from(rid.as_str())),
                                ("btime", DtoValue::from(*btime)),
                            ])
                        })
                        .collect(),
                ),
            ),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else {
            return;
        };
        let mut st = SuperMapPlayerState {
            registered: m.get("registered").and_then(DtoValue::as_bool).unwrap_or(false),
            points: m.get("points").and_then(DtoValue::as_u32).unwrap_or(0),
            energy: m.get("energy").and_then(DtoValue::as_u32).unwrap_or(100),
            dead_num: m.get("dead_num").and_then(DtoValue::as_u32).unwrap_or(0),
            last_dead_time: m.get("last_dead_time").and_then(DtoValue::as_u64).unwrap_or(0),
            free_revive_num: m.get("free_revive_num").and_then(DtoValue::as_u32).unwrap_or(0),
            current_build_id: m
                .get("current_build_id")
                .and_then(DtoValue::as_u32)
                .unwrap_or(100_601),
            proceed_start_time: m
                .get("proceed_start_time")
                .and_then(DtoValue::as_u64)
                .unwrap_or(0),
            pvp_kills: m.get("pvp_kills").and_then(DtoValue::as_u32).unwrap_or(0),
            pve_kills: m.get("pve_kills").and_then(DtoValue::as_u32).unwrap_or(0),
            ..Default::default()
        };
        if let Some(arr) = m.get("claimed_guild_gifts").and_then(DtoValue::as_array) {
            for item in arr {
                if let Some(s) = item.as_str() {
                    st.claimed_guild_gifts.insert(s.to_owned());
                }
            }
        }
        if let Some(arr) = m.get("battle_logs").and_then(DtoValue::as_array) {
            for item in arr {
                let atk_uid = item.get("atk_uid").and_then(DtoValue::as_u64).unwrap_or(0);
                let def_uid = item.get("def_uid").and_then(DtoValue::as_u64).unwrap_or(0);
                let build_id = item.get("build_id").and_then(DtoValue::as_u32).unwrap_or(0);
                let is_atk_win = item
                    .get("is_atk_win")
                    .and_then(DtoValue::as_u32)
                    .unwrap_or(1);
                let rid = item
                    .get("rid")
                    .and_then(DtoValue::as_str)
                    .unwrap_or_default()
                    .to_owned();
                let btime = item.get("btime").and_then(DtoValue::as_u64).unwrap_or(0);
                st.battle_logs
                    .push((atk_uid, def_uid, build_id, is_atk_win, rid, btime));
            }
        }
        self.players.insert(uid, st);
    }
}

