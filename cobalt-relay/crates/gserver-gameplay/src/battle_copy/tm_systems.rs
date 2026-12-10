use std::collections::{BTreeMap, BTreeSet, HashMap};

use super::*;
use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::{BagState, PlayerState};
use crate::protocol::{DtoValue, PushPacket};

#[derive(Debug, Clone, Default)]
pub struct TmProgressEngine {
    pub(super) claimed: BTreeMap<u64, BTreeSet<u32>>,
}

impl TmProgressEngine {
    const COINS_25: [u64; 25] = [
        100, 100, 100, 100, 100, 200, 200, 200, 200, 200, 400, 400, 600, 600, 800, 800, 1000, 1000,
        1200, 1500, 1500, 1500, 1500, 1500, 1500,
    ];
    const GOALS_TYPE1: [u64; 25] = [
        2_000_000,
        5_000_000,
        10_000_000,
        20_000_000,
        50_000_000,
        100_000_000,
        200_000_000,
        400_000_000,
        600_000_000,
        800_000_000,
        1_000_000_000,
        1_300_000_000,
        1_600_000_000,
        2_000_000_000,
        2_500_000_000,
        3_000_000_000,
        3_500_000_000,
        4_000_000_000,
        4_500_000_000,
        5_000_000_000,
        6_000_000_000,
        7_000_000_000,
        8_000_000_000,
        9_000_000_000,
        10_000_000_000,
    ];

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

    fn lookup_reward(id: u32) -> Option<(u8, u64, Vec<RewardEntry>)> {
        let (kind, idx, goal, items): (u8, usize, u64, &[u32]) = match id {
            101..=125 => {
                let idx = (id - 101) as usize;
                let items: &[u32] = match id {
                    101 => &[20005, 20006],
                    102 => &[20005, 20007],
                    103 => &[20005, 20008],
                    104 => &[20005, 20009],
                    105 => &[20005, 20008, 20007],
                    106 => &[20005, 20008, 20009],
                    107 => &[20005, 20009, 20007],
                    _ => &[20005, 20009, 20007, 20008],
                };
                (1, idx, Self::GOALS_TYPE1[idx], items)
            }
            201..=225 => {
                let idx = (id - 201) as usize;
                let goal = if id <= 220 {
                    100_010 + u64::from(id - 200) * 500
                } else {
                    110_010 + u64::from(id - 220) * 1_000
                };
                (2, idx, goal, &[19180, 20005])
            }
            301..=325 => {
                let idx = (id - 301) as usize;
                let goal = if id <= 305 {
                    10_000 + u64::from(id - 300) * 20
                } else {
                    10_100 + u64::from(id - 305) * 10
                };
                let items: &[u32] = match id {
                    301 => &[19181, 20006, 20007],
                    302 | 305 | 308 => &[19181, 20008, 20007],
                    303 | 306 | 309 => &[19181, 20008, 20009],
                    304 | 307 => &[19181, 20009, 20007],
                    _ => &[19181, 20008, 20007, 20009],
                };
                (3, idx, goal, items)
            }
            _ => return None,
        };
        let mut entries = Vec::with_capacity(1 + items.len());
        entries.push(RewardEntry::TmTreasureCoin(Self::COINS_25[idx]));
        for &tid in items {
            entries.push(RewardEntry::Item { tid, qty: 200 });
        }
        Some((kind, goal, entries))
    }

    pub fn get_info(
        &self,
        player: &PlayerState,
        max_copy_stage_id: u32,
        max_dota_layer: u32,
    ) -> DtoValue {
        let data_map = BTreeMap::from([
            ("1".to_owned(), DtoValue::from(player.fight_force())),
            ("2".to_owned(), DtoValue::from(max_copy_stage_id)),
            (
                "3".to_owned(),
                DtoValue::from(Self::mht_progress_id(max_dota_layer)),
            ),
        ]);
        let status_map: BTreeMap<String, DtoValue> = self
            .claimed
            .get(&player.uid)
            .map(|set| {
                set.iter()
                    .map(|id| (id.to_string(), DtoValue::Bool(true)))
                    .collect()
            })
            .unwrap_or_default();
        DtoValue::map([
            ("data", DtoValue::Map(data_map)),
            ("status", DtoValue::Map(status_map)),
        ])
    }

    pub fn receive_reward(
        &mut self,
        player: &mut PlayerState,
        max_copy_stage_id: u32,
        max_dota_layer: u32,
        id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let (task_type, goal, rewards) = Self::lookup_reward(id).ok_or("invalid_progress_id")?;
        let cur = match task_type {
            1 => player.fight_force(),
            2 => u64::from(max_copy_stage_id),
            _ => Self::mht_progress_id(max_dota_layer),
        };
        if cur < goal {
            return Err("goal_not_reached");
        }
        if self
            .claimed
            .get(&player.uid)
            .is_some_and(|s| s.contains(&id))
        {
            return Ok((DtoValue::from("received"), Vec::new()));
        }
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.claimed.entry(player.uid).or_default().insert(id);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let set = self.claimed.get(&uid).filter(|s| !s.is_empty())?;
        Some(DtoValue::Array(
            set.iter().copied().map(DtoValue::from).collect(),
        ))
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

#[derive(Debug, Clone, Default)]
pub struct TmTreasureBoxEngine {
    pub(super) boxes: BTreeMap<u64, [(u32, u64); 4]>,
}

impl TmTreasureBoxEngine {
    const BOX_SPECS: [(u32, u64); 4] = [(19_178, 5), (19_179, 6), (19_180, 15), (19_181, 20)];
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
        let slots = self.ensure_player_mut(uid);
        let mut out = Vec::with_capacity(4);
        for (i, &(lv, exp)) in slots.iter().enumerate() {
            out.push(DtoValue::map([
                ("id", DtoValue::from((i + 1) as u32)),
                ("level", DtoValue::from(lv)),
                ("exp", DtoValue::from(exp)),
            ]));
        }
        DtoValue::Array(out)
    }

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
        let lv_idx = usize::try_from(cur_lv.saturating_sub(1))
            .unwrap_or(0)
            .min(9);
        let count = match explicit_count {
            Some(c) if c > 0 => c.min(owned),
            _ => {
                let cap = if box_id <= 2 {
                    Self::OPEN_CAPS_SMALL[lv_idx]
                } else {
                    Self::OPEN_CAPS_LARGE[lv_idx]
                };
                let mut open_num = owned.min(cap).max(1);
                if let Some(&next_req) = Self::LEVEL_EXP
                    .get(cur_lv as usize)
                    .filter(|&&req| cur_exp < req)
                {
                    if cur_exp + u64::from(open_num) * box_exp > next_req {
                        open_num = u32::try_from((next_req - cur_exp).div_ceil(box_exp))
                            .unwrap_or(open_num);
                    }
                }
                open_num.min(owned).max(1)
            }
        };

        let lv_scale = u64::from(cur_lv.max(1));
        let mut seed = player.uid.wrapping_mul(0x9E37_79B9_7F4A_7C15)
            ^ now_ts.wrapping_mul(0xBF58_476D_1CE4_E5B9)
            ^ (u64::from(box_id) << 32)
            ^ cur_exp
            ^ u64::from(count);
        let mut next_u64 = || {
            seed = seed.wrapping_add(0x9E37_79B9_7F4A_7C15);
            let mut z = (seed ^ (seed >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
            z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
            z ^ (z >> 31)
        };

        let pool: &[(u32, u32)] = match box_id {
            1 => &[
                (10_010, 40),
                (17_004, 8),
                (10_029, 10),
                (10_031, 8),
                (10_204, 15),
                (10_021, 12),
            ],
            2 => &[
                (18_201, 10),
                (18_234, 8),
                (19_062, 6),
                (18_209, 2),
                (19_028, 2),
                (19_064, 2),
            ],
            3 => &[
                (50_101, 2),
                (50_102, 2),
                (50_201, 2),
                (50_202, 2),
                (50_301, 2),
                (50_302, 2),
                (50_401, 2),
                (50_402, 2),
            ],
            _ => &[
                (5_201_001, 2),
                (5_201_002, 2),
                (10_022, 6),
                (10_023, 6),
                (10_024, 6),
                (10_025, 6),
                (10_015, 15),
            ],
        };

        let mut rolled_items: BTreeMap<u32, u32> = BTreeMap::new();
        let rolls = count.min(64);
        let mult = (count / rolls).max(1);
        let rem = count.saturating_sub(rolls * mult);
        for i in 0..rolls {
            let (tid, base_qty) = pool[(next_u64() as usize) % pool.len()];
            let batches = mult + u32::from(i < rem);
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

        let needs_new_slot = rolled_items
            .keys()
            .any(|&tid| player.bag.count_by_tid(tid) == 0);
        let saved_bag = needs_new_slot.then(|| player.bag.clone());

        let mut pushes = Vec::with_capacity(3);
        let deltas = player.bag.consume_item(cost_tid, count)?;
        if let Some(bp) = BagState::build_update_push(&deltas, now_ts) {
            pushes.push(bp);
        }
        match grant_rewards_to_player(player, &reward_entries, now_ts) {
            Ok(reward_pushes) => pushes.extend(reward_pushes),
            Err(e) => {
                if let Some(backup) = saved_bag {
                    player.bag = backup;
                }
                return Err(e);
            }
        }

        self.ensure_player_mut(player.uid)[idx].1 += u64::from(count) * box_exp;
        let item_map = rolled_items
            .into_iter()
            .map(|(tid, qty)| (tid.to_string(), DtoValue::from(qty)))
            .collect();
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
        let new_lv = Self::LEVEL_EXP
            .iter()
            .enumerate()
            .filter(|(_, &req)| req <= exp)
            .map(|(i, _)| (i + 1) as u32)
            .max()
            .unwrap_or(lv);
        if new_lv <= lv {
            return Err("not_enough_box_exp");
        }
        self.ensure_player_mut(uid)[idx].0 = new_lv;
        Ok(DtoValue::from("ok"))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let arr = self
            .boxes
            .get(&uid)
            .filter(|a| *a != &[(1, 0), (1, 0), (1, 0), (1, 0)])?;
        Some(DtoValue::Array(
            arr.iter()
                .map(|&(lv, exp)| DtoValue::array([DtoValue::from(lv), DtoValue::from(exp)]))
                .collect(),
        ))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(arr) = data.as_array().filter(|a| a.len() == 4) else {
            return;
        };
        let mut parsed = [(1u32, 0u64); 4];
        for (i, entry) in arr.iter().enumerate() {
            if let Some(pair) = entry.as_array() {
                parsed[i] = (
                    pair.first().and_then(DtoValue::as_u32).unwrap_or(1).max(1),
                    pair.get(1).and_then(DtoValue::as_u64).unwrap_or(0),
                );
            }
        }
        self.boxes.insert(uid, parsed);
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum HeroUnlockCondition {
    Level(u32),
    FightForce(u64),
}

#[derive(Debug, Clone, Default)]
pub struct HeroBookEngine {
    pub(super) activated: BTreeMap<u64, BTreeSet<u32>>,
    notified: BTreeMap<u64, BTreeSet<u32>>,
}

impl HeroBookEngine {
    pub const UNLOCKABLE_HERO_HTIDS: [u32; 32] = [
        101, 102, 103, 104, 106, 107, 109, 116, 201, 202, 203, 204, 205, 206, 207, 208, 301, 302,
        303, 304, 305, 306, 307, 312, 401, 402, 403, 404, 405, 406, 407, 409,
    ];

    pub const UNLOCKABLE_HERO_RULES: [(u32, HeroUnlockCondition); 32] = [
        (402, HeroUnlockCondition::Level(10)),
        (302, HeroUnlockCondition::Level(20)),
        (102, HeroUnlockCondition::Level(30)),
        (202, HeroUnlockCondition::Level(40)),
        (403, HeroUnlockCondition::Level(80)),
        (303, HeroUnlockCondition::Level(85)),
        (203, HeroUnlockCondition::Level(90)),
        (103, HeroUnlockCondition::Level(95)),
        (104, HeroUnlockCondition::Level(110)),
        (204, HeroUnlockCondition::Level(115)),
        (304, HeroUnlockCondition::Level(120)),
        (404, HeroUnlockCondition::Level(125)),
        (405, HeroUnlockCondition::Level(135)),
        (305, HeroUnlockCondition::Level(140)),
        (205, HeroUnlockCondition::Level(145)),
        (106, HeroUnlockCondition::Level(150)),
        (107, HeroUnlockCondition::FightForce(200_000)),
        (206, HeroUnlockCondition::FightForce(400_000)),
        (306, HeroUnlockCondition::FightForce(600_000)),
        (406, HeroUnlockCondition::FightForce(800_000)),
        (407, HeroUnlockCondition::FightForce(2_000_000)),
        (307, HeroUnlockCondition::FightForce(4_000_000)),
        (207, HeroUnlockCondition::FightForce(6_000_000)),
        (109, HeroUnlockCondition::FightForce(8_000_000)),
        (116, HeroUnlockCondition::FightForce(10_000_000)),
        (208, HeroUnlockCondition::FightForce(15_000_000)),
        (312, HeroUnlockCondition::FightForce(20_000_000)),
        (409, HeroUnlockCondition::FightForce(25_000_000)),
        (401, HeroUnlockCondition::FightForce(50_000_000)),
        (301, HeroUnlockCondition::FightForce(55_000_000)),
        (201, HeroUnlockCondition::FightForce(60_000_000)),
        (101, HeroUnlockCondition::FightForce(65_000_000)),
    ];

    pub fn is_unlockable_htid(htid: u32) -> bool {
        Self::UNLOCKABLE_HERO_HTIDS.binary_search(&htid).is_ok()
    }

    pub fn unlock_condition(htid: u32) -> Option<HeroUnlockCondition> {
        Self::UNLOCKABLE_HERO_RULES
            .iter()
            .find_map(|&(id, cond)| (id == htid).then_some(cond))
    }

    const fn is_condition_met_with_fc(
        level: u32,
        player_fc: u64,
        cond: HeroUnlockCondition,
    ) -> bool {
        match cond {
            HeroUnlockCondition::Level(req_lv) => level >= req_lv,
            HeroUnlockCondition::FightForce(req_ff) => player_fc >= req_ff,
        }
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

    pub fn get_info(&self, player: &PlayerState) -> DtoValue {
        let act_set = self.activated.get(&player.uid);
        let player_fc = player.fight_force();
        let mut out = BTreeMap::new();
        for &(htid, cond) in &Self::UNLOCKABLE_HERO_RULES {
            let st = if act_set.is_some_and(|s| s.contains(&htid)) {
                2u32
            } else if Self::is_condition_met_with_fc(player.level, player_fc, cond)
                || player.roster.heroes.values().any(|h| h.htid == htid)
            {
                1
            } else {
                0
            };
            out.insert(htid.to_string(), DtoValue::from(st));
        }
        DtoValue::Map(out)
    }

    pub fn collect_newly_unlockable_push(
        &mut self,
        player: &PlayerState,
        now_ts: u64,
    ) -> Option<PushPacket> {
        let act_set = self.activated.get(&player.uid);
        let notif_set = self.notified.entry(player.uid).or_default();
        let player_fc = player.fight_force();
        let mut delta = BTreeMap::new();
        for &(htid, cond) in &Self::UNLOCKABLE_HERO_RULES {
            if Self::is_condition_met_with_fc(player.level, player_fc, cond)
                && !act_set.is_some_and(|s| s.contains(&htid))
                && !notif_set.contains(&htid)
                && !player.roster.heroes.values().any(|h| h.htid == htid)
            {
                notif_set.insert(htid);
                delta.insert(htid.to_string(), DtoValue::from(1u32));
            }
        }
        (!delta.is_empty())
            .then(|| PushPacket::new("re.tmHeroBook.notify", DtoValue::Map(delta), now_ts))
    }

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
            pushes.push(player.roster.recruit_hero_to_bench(htid, 1, now_ts).1);
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let set: Vec<DtoValue> = self
            .activated
            .get(&uid)?
            .iter()
            .copied()
            .filter(|&h| Self::is_unlockable_htid(h))
            .map(DtoValue::from)
            .collect();
        (!set.is_empty()).then_some(DtoValue::Array(set))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        if let Some(arr) = data.as_array() {
            let set: BTreeSet<u32> = arr
                .iter()
                .filter_map(DtoValue::as_u32)
                .filter(|&h| Self::is_unlockable_htid(h))
                .collect();
            if !set.is_empty() {
                self.activated.insert(uid, set);
            }
        }
    }
}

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
        let out: BTreeMap<String, DtoValue> = self
            .tasks
            .get(&uid)
            .map(|m| {
                m.iter()
                    .filter(|(&tid, _)| Self::is_valid_task_id(tid))
                    .map(|(&tid, &(cur, claimed))| {
                        (
                            tid.to_string(),
                            DtoValue::array([DtoValue::from(cur), DtoValue::from(claimed)]),
                        )
                    })
                    .collect()
            })
            .unwrap_or_default();
        DtoValue::Map(out)
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let map = self.tasks.get(&uid).filter(|m| !m.is_empty())?;
        Some(DtoValue::Map(
            map.iter()
                .map(|(&tid, &(c, cl))| {
                    (
                        tid.to_string(),
                        DtoValue::array([DtoValue::from(c), DtoValue::from(cl)]),
                    )
                })
                .collect(),
        ))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else { return };
        let parsed: BTreeMap<u32, (u32, u32)> = m
            .iter()
            .filter_map(|(k, v)| {
                let tid = k
                    .parse::<u32>()
                    .ok()
                    .filter(|&t| Self::is_valid_task_id(t))?;
                let arr = v.as_array()?;
                Some((
                    tid,
                    (
                        arr.first().and_then(DtoValue::as_u32).unwrap_or(0),
                        arr.get(1).and_then(DtoValue::as_u32).unwrap_or(0),
                    ),
                ))
            })
            .collect();
        if !parsed.is_empty() {
            self.tasks.insert(uid, parsed);
        }
    }
}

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
            state: 1,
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

#[derive(Debug, Clone, Default)]
pub struct SuperMapEngine {
    pub(super) players: BTreeMap<u64, SuperMapPlayerState>,
    pub(super) player_snapshots: HashMap<u64, CombatPlayerSnapshot>,
}

impl SuperMapEngine {
    pub fn new() -> Self {
        Self::default()
    }

    fn sync_single_player(&mut self, player: &PlayerState) {
        if let Some(existing) = self.player_snapshots.get_mut(&player.uid) {
            existing.update_from_player(player);
        } else {
            self.player_snapshots
                .insert(player.uid, CombatPlayerSnapshot::from_player(player));
        }
    }

    pub fn sync_players(&mut self, all_players: &BTreeMap<u64, PlayerState>) {
        self.player_snapshots.reserve(
            all_players
                .len()
                .saturating_sub(self.player_snapshots.len()),
        );
        for p in all_players.values() {
            self.sync_single_player(p);
        }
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

    fn build_base_user_info_dto_with_fc(p: &PlayerState, fc: u64) -> DtoValue {
        DtoValue::map([
            ("Uid", DtoValue::from(p.uid)),
            ("Pid", DtoValue::from(p.pid.as_str())),
            ("RoleName", DtoValue::from(p.uname.as_str())),
            (
                "ServerId",
                DtoValue::from(parse_server_id_num(&p.server_id)),
            ),
            ("Power", DtoValue::from(fc)),
            ("GuildId", DtoValue::from(Self::effective_guild_id(p))),
            ("UtID", DtoValue::from(p.utid.max(1))),
            ("DressID", DtoValue::from(p.dress_id)),
            ("TitleID", DtoValue::from(p.title_id)),
            ("AvatarID", DtoValue::from(p.avatar_id)),
            ("Quality", DtoValue::from(p.quality.max(2))),
            ("Level", DtoValue::from(p.level)),
            ("Vip", DtoValue::from(p.vip)),
        ])
    }

    fn build_base_user_info_dto(p: &PlayerState) -> DtoValue {
        Self::build_base_user_info_dto_with_fc(p, p.fight_force())
    }

    fn build_all_data_dto(
        &self,
        player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> DtoValue {
        let default_st = SuperMapPlayerState::default();
        let st = self.players.get(&player.uid).unwrap_or(&default_st);
        let my_gid = Self::effective_guild_id(player);
        let sid = parse_server_id_num(&player.server_id);
        let self_info = DtoValue::map([
            ("ReviveReduction", DtoValue::from(0u32)),
            ("Points", DtoValue::from(st.points)),
            ("DeadNum", DtoValue::from(st.dead_num)),
            ("LastDeadTime", DtoValue::from(st.last_dead_time)),
            ("FreeReviveNum", DtoValue::from(st.free_revive_num)),
            ("Power", DtoValue::from(player.fight_force())),
            ("UserWarInfo", Self::build_war_info_dto(st)),
        ]);

        let mut user_list = Vec::with_capacity(all_players.len().saturating_sub(1));
        let mut guild_map: BTreeMap<u64, (String, u32)> =
            BTreeMap::from([(my_gid, (Self::effective_guild_name(player), sid))]);
        for (&other_uid, other) in all_players {
            if other_uid != player.uid {
                let ost = self.players.get(&other_uid).unwrap_or(&default_st);
                guild_map
                    .entry(Self::effective_guild_id(other))
                    .or_insert_with(|| {
                        (
                            Self::effective_guild_name(other),
                            parse_server_id_num(&other.server_id),
                        )
                    });
                user_list.push(DtoValue::map([
                    ("UserWarInfo", Self::build_war_info_dto(ost)),
                    ("UserInfo", Self::build_base_user_info_dto(other)),
                ]));
            }
        }
        let rival_gid = 99_001u64;
        guild_map
            .entry(rival_gid)
            .or_insert_with(|| ("Bá Nghiệp Quân".to_owned(), sid));

        let build = |bid: u32, hp: u32, gid: u64, tid: u32, pos: u64| {
            DtoValue::map([
                ("BuildId", DtoValue::from(bid)),
                ("BuildHP", DtoValue::from(hp)),
                ("GuildId", DtoValue::from(gid)),
                ("InitGuildId", DtoValue::from(gid)),
                ("BuildTId", DtoValue::from(tid)),
                ("TiledPos", DtoValue::from(pos)),
                ("DoBattleQueue", DtoValue::Array(Vec::new())),
            ])
        };
        let build_list = DtoValue::Array(vec![
            build(100_601, 15, my_gid, 1003, 23_017),
            build(100_301, 25, 0, 1002, 24_017),
            build(100_302, 60, rival_gid, 1005, 25_017),
        ]);
        let mut join_guilds = Vec::with_capacity(guild_map.len());
        for (gid, (gname, gsid)) in guild_map {
            join_guilds.push(DtoValue::map([
                ("GuildId", DtoValue::from(gid)),
                ("GuildName", DtoValue::from(gname)),
                ("ServerId", DtoValue::from(gsid)),
            ]));
        }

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
        self.sync_players(all_players);
        self.sync_single_player(player);
        let st = self.players.entry(player.uid).or_default();
        st.in_map = true;
        if st.proceed_start_time == 0 {
            st.proceed_start_time = now_ts.saturating_sub(3_600);
        }
        let pushes = vec![PushPacket::new(
            "guildWar.PushUserMapAllData",
            self.build_all_data_dto(player, all_players),
            now_ts,
        )];
        let ret = DtoValue::map([
            ("err", DtoValue::from(0u32)),
            ("ret", DtoValue::from("ok")),
            ("guild_gift", DtoValue::Map(BTreeMap::new())),
            ("speed_up_cost", DtoValue::from(20u32)),
        ]);
        (ret, pushes)
    }

    pub fn user_leave(&mut self, uid: u64) -> DtoValue {
        self.players.entry(uid).or_default().in_map = false;
        DtoValue::map([("err", DtoValue::from(0u32)), ("ret", DtoValue::from("ok"))])
    }

    pub fn just_play(&mut self, uid: u64, now_ts: u64) -> (DtoValue, Vec<PushPacket>) {
        let st = self.players.entry(uid).or_default();
        st.in_map = true;
        st.state = 3;
        let push = PushPacket::new(
            "guildWar.PushUserStateChange",
            DtoValue::map([
                ("Uid", DtoValue::from(uid)),
                ("State", DtoValue::from(st.state)),
            ]),
            now_ts,
        );
        (
            DtoValue::map([
                ("err", DtoValue::from(0u32)),
                ("ReviveReduction", DtoValue::from(0u32)),
                ("speed_up_cost", DtoValue::from(20u32)),
            ]),
            vec![push],
        )
    }

    pub fn pre_march(&self, _uid: u64, target_build_id: u32) -> DtoValue {
        DtoValue::map([
            ("err", DtoValue::from(0u32)),
            (
                "ret",
                DtoValue::from(if target_build_id > 0 { 5u32 } else { 0 }),
            ),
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
        st.state = 2;
        st.target_build_id = target;
        st.march_start_time = now_ts;
        st.march_need_sec = 5;
        st.energy = st.energy.saturating_sub(1);
        let push = PushPacket::new(
            "guildWar.PushUserMarch",
            DtoValue::map([
                ("Uid", DtoValue::from(uid)),
                ("State", DtoValue::from(st.state)),
                ("MarchData", Self::build_march_dto(st)),
            ]),
            now_ts,
        );
        (
            DtoValue::map([
                ("err", DtoValue::from(0u32)),
                ("Uid", DtoValue::from(uid)),
                ("TargetBuildId", DtoValue::from(target)),
            ]),
            vec![push],
        )
    }

    pub fn march_speed_up(&mut self, uid: u64, now_ts: u64) -> (DtoValue, Vec<PushPacket>) {
        let st = self.players.entry(uid).or_default();
        if st.target_build_id > 0 {
            st.current_build_id = st.target_build_id;
        }
        st.target_build_id = 0;
        st.march_need_sec = 0;
        st.state = 3;
        let push = PushPacket::new(
            "guildWar.PushUserChangePos",
            DtoValue::map([
                ("Uid", DtoValue::from(uid)),
                ("State", DtoValue::from(st.state)),
                ("MarchData", Self::build_march_dto(st)),
            ]),
            now_ts,
        );
        (
            DtoValue::map([("err", DtoValue::from(0u32)), ("ret", DtoValue::from("ok"))]),
            vec![push],
        )
    }

    pub fn reborn(&mut self, uid: u64, now_ts: u64) -> (DtoValue, Vec<PushPacket>) {
        let st = self.players.entry(uid).or_default();
        st.state = 4;
        st.dead_num = st.dead_num.saturating_add(1);
        st.last_dead_time = now_ts;
        let push = PushPacket::new(
            "guildWar.PushUserStateChange",
            DtoValue::map([
                ("Uid", DtoValue::from(uid)),
                ("State", DtoValue::from(st.state)),
                ("DeadNum", DtoValue::from(st.dead_num)),
                ("LastDeadTime", DtoValue::from(st.last_dead_time)),
            ]),
            now_ts,
        );
        (
            DtoValue::map([("err", DtoValue::from(0u32)), ("ret", DtoValue::from("ok"))]),
            vec![push],
        )
    }

    pub fn revive(&mut self, uid: u64, now_ts: u64) -> (DtoValue, Vec<PushPacket>) {
        let st = self.players.entry(uid).or_default();
        st.state = 3;
        st.free_revive_num = st.free_revive_num.saturating_add(1);
        st.energy = st.energy.max(100);
        let push = PushPacket::new(
            "guildWar.PushUserRevive",
            DtoValue::map([
                ("Uid", DtoValue::from(uid)),
                ("State", DtoValue::from(st.state)),
                ("FreeReviveNum", DtoValue::from(st.free_revive_num)),
            ]),
            now_ts,
        );
        (
            DtoValue::map([("err", DtoValue::from(0u32)), ("ret", DtoValue::from("ok"))]),
            vec![push],
        )
    }

    pub fn challenge(
        &mut self,
        player: &mut PlayerState,
        target_uid: u64,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> (DtoValue, Vec<PushPacket>) {
        self.challenge_internal(player, target_uid, None, copy_engine, now_ts)
    }

    pub fn challenge_with_players(
        &mut self,
        player: &mut PlayerState,
        target_uid: u64,
        all_players: &BTreeMap<u64, PlayerState>,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> (DtoValue, Vec<PushPacket>) {
        if target_uid != 0 {
            if let Some(def_p) = all_players.get(&target_uid) {
                self.sync_single_player(def_p);
            }
        }
        self.challenge_internal(player, target_uid, Some(all_players), copy_engine, now_ts)
    }

    fn challenge_internal(
        &mut self,
        player: &mut PlayerState,
        target_uid: u64,
        all_players: Option<&BTreeMap<u64, PlayerState>>,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> (DtoValue, Vec<PushPacket>) {
        self.sync_single_player(player);
        let brid = copy_engine.alloc_brid();
        let (t1, my_fc) = extract_player_combat_units_with_fc(player);
        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            my_fc,
            player.dress_id,
        );

        let is_pvp = target_uid != 0;
        let (t2, u2) = if is_pvp {
            if let Some(def_p) = all_players.and_then(|m| m.get(&target_uid)) {
                let (def_units, def_fc) = extract_player_combat_units_with_fc(def_p);
                (
                    def_units,
                    build_user_battle_dto_with_utid(
                        def_p.uid,
                        &def_p.uname,
                        def_p.utid,
                        def_p.level,
                        def_p.vip,
                        def_fc,
                        def_p.dress_id,
                    ),
                )
            } else if let Some(def_snap) = self.player_snapshots.get(&target_uid) {
                let (def_units, def_fc) = def_snap.extract_combat_units_with_fc();
                (
                    def_units,
                    build_user_battle_dto_with_utid(
                        def_snap.uid,
                        &def_snap.uname,
                        def_snap.utid,
                        def_snap.level,
                        def_snap.vip,
                        def_fc,
                        def_snap.dress_id,
                    ),
                )
            } else {
                let guard_fc = (my_fc * 4 / 5).max(1_000);
                (
                    build_scaled_guard_team(90_000_001, 401, player.level.max(1), guard_fc),
                    build_user_battle_dto(
                        target_uid,
                        "Đối Thủ Bá Nghiệp",
                        player.level.max(1),
                        0,
                        guard_fc,
                        0,
                    ),
                )
            }
        } else {
            let guard_fc = (my_fc / 2).max(1_000);
            (
                build_scaled_guard_team(90_000_001, 310, player.level.max(1), guard_fc),
                build_user_battle_dto(0, "Thủ Vệ Thành Trì", player.level.max(1), 0, guard_fc, 0),
            )
        };

        let sim = simulate_battle(brid, is_pvp, &t1, &t2, u1, u2, &[]);
        let is_win = sim.is_win;
        copy_engine.record_battle(sim);

        let st = self.players.entry(player.uid).or_default();
        st.points = st
            .points
            .saturating_add(if is_win && target_uid != 0 { 10 } else { 1 });
        st.energy = st
            .energy
            .saturating_sub(if target_uid == 0 { 1 } else { 5 });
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
            st.battle_logs.drain(0..(st.battle_logs.len() - 50));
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
        self.sync_single_player(player);
        let st = self.players.entry(player.uid).or_default();
        let ret_status = if st.registered { "have_reg" } else { "ok" };
        st.registered = true;
        DtoValue::map([
            ("ret", DtoValue::from(ret_status)),
            (
                "limit",
                DtoValue::map([
                    ("mem_num", DtoValue::from(15u32)),
                    (
                        "fight_force",
                        DtoValue::from(player.fight_force().max(10_000_000)),
                    ),
                    ("sign_num", DtoValue::from(5u32)),
                ]),
            ),
        ])
    }

    fn default_build_info() -> DtoValue {
        DtoValue::map([
            ("1001", DtoValue::from(1u32)),
            ("1002", DtoValue::from(1u32)),
        ])
    }

    pub fn get_proceed_info(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        if st.proceed_start_time == 0 {
            st.proceed_start_time = now_ts.saturating_sub(3_600);
        }
        DtoValue::map([
            ("build_code", DtoValue::from(3u32)),
            ("start_time", DtoValue::from(st.proceed_start_time)),
            ("build_info", Self::default_build_info()),
        ])
    }

    pub fn receive_proceed(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let rewards = [RewardEntry::Copper(50_000)];
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.players
            .entry(player.uid)
            .or_default()
            .proceed_start_time = now_ts;
        Ok((
            DtoValue::map([
                ("build_code", DtoValue::from(3u32)),
                ("start_time", DtoValue::from(now_ts)),
                ("build_info", Self::default_build_info()),
                (
                    "reward",
                    DtoValue::Array(
                        rewards
                            .into_iter()
                            .map(RewardEntry::to_triplet_dto)
                            .collect(),
                    ),
                ),
            ]),
            pushes,
        ))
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
            let pts = self.players.get(&p.uid).map_or(0, |s| s.points);
            let entry = by_guild.entry(gid).or_insert_with(|| {
                (
                    Self::effective_guild_name(p),
                    parse_server_id_num(&p.server_id),
                    0,
                    0,
                    Self::effective_guild_level(p),
                    Self::effective_guild_icon(p),
                )
            });
            entry.2 = entry.2.saturating_add(p.fight_force());
            entry.3 = entry.3.saturating_add(pts);
        }
        let my_gid = Self::effective_guild_id(player);
        let mut rows: Vec<(u64, (String, u32, u64, u32, u32, u32))> =
            Vec::with_capacity(by_guild.len());
        rows.extend(by_guild);
        rows.sort_unstable_by(|a, b| (b.1).3.cmp(&(a.1).3).then_with(|| (b.1).2.cmp(&(a.1).2)));

        let mut rank_list = BTreeMap::new();
        let (mut self_rank, mut self_point) = (1u32, 0u32);
        for (idx, (gid, (name, sid, fc, pts, lv, icon))) in rows.into_iter().take(50).enumerate() {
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
        let mut entries: Vec<(&PlayerState, u32, u64)> = Vec::with_capacity(all_players.len());
        for p in all_players.values() {
            entries.push((
                p,
                self.players.get(&p.uid).map_or(0, |s| s.points),
                p.fight_force(),
            ));
        }
        entries.sort_unstable_by(|a, b| b.1.cmp(&a.1).then_with(|| b.2.cmp(&a.2)));

        let mut rank_list = BTreeMap::new();
        let (mut self_rank, mut self_point) = (1u32, 0u32);
        for (idx, (p, pts, fc)) in entries.into_iter().take(50).enumerate() {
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
                    ("fight_force", DtoValue::from(fc)),
                    ("server_id", DtoValue::from(sid)),
                    ("points", DtoValue::from(pts)),
                    ("cross_guild_id", DtoValue::from(gid)),
                    ("guild_id", DtoValue::from(gid)),
                    ("guild_name", DtoValue::from(Self::effective_guild_name(p))),
                    (
                        "guild_level",
                        DtoValue::from(Self::effective_guild_level(p)),
                    ),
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
        let to_dto = |p: &PlayerState, gid: u64| {
            DtoValue::map([
                ("cross_guild_id", DtoValue::from(gid)),
                ("guild_name", DtoValue::from(Self::effective_guild_name(p))),
                (
                    "guild_sid",
                    DtoValue::from(parse_server_id_num(&p.server_id)),
                ),
                ("fight_force", DtoValue::from(p.fight_force())),
                ("guild_icon", DtoValue::from(Self::effective_guild_icon(p))),
                (
                    "guild_level",
                    DtoValue::from(Self::effective_guild_level(p)),
                ),
            ])
        };
        let mut guild_entries = Vec::with_capacity(all_players.len().max(1));
        let mut seen = BTreeSet::new();
        for p in all_players.values() {
            let gid = Self::effective_guild_id(p);
            if seen.insert(gid) {
                guild_entries.push(to_dto(p, gid));
            }
        }
        if guild_entries.is_empty() {
            guild_entries.push(to_dto(player, Self::effective_guild_id(player)));
        }
        let group = |first: Vec<DtoValue>| {
            DtoValue::map([
                ("1", DtoValue::Array(first)),
                ("2", DtoValue::Array(Vec::new())),
                ("3", DtoValue::Array(Vec::new())),
                ("4", DtoValue::Array(Vec::new())),
            ])
        };
        DtoValue::map([("1", group(guild_entries)), ("2", group(Vec::new()))])
    }

    pub fn get_joint_member_list(
        &self,
        target_guild_id: u64,
        fallback_player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> DtoValue {
        let to_dto = |p: &PlayerState| {
            DtoValue::map([
                ("uid", DtoValue::from(p.uid)),
                ("pid", DtoValue::from(p.pid.as_str())),
                ("uname", DtoValue::from(p.uname.as_str())),
                ("fight_force", DtoValue::from(p.fight_force())),
                (
                    "server_id",
                    DtoValue::from(parse_server_id_num(&p.server_id)),
                ),
                ("quality", DtoValue::from(p.quality.max(2))),
                ("dress_id", DtoValue::from(p.dress_id.max(1))),
                ("avatar_id", DtoValue::from(p.avatar_id)),
                ("title_id", DtoValue::from(p.title_id)),
                ("utid", DtoValue::from(p.utid.max(1))),
                ("level", DtoValue::from(p.level)),
            ])
        };
        let mut members = Vec::with_capacity(all_players.len().max(1));
        for p in all_players.values() {
            if target_guild_id == 0 || Self::effective_guild_id(p) == target_guild_id {
                members.push(to_dto(p));
            }
        }
        if members.is_empty() {
            members.push(to_dto(fallback_player));
        }
        DtoValue::Array(members)
    }

    pub fn get_guild_battle_log(
        &self,
        player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> DtoValue {
        let my_gid = Self::effective_guild_id(player);
        let mut guild_user_list = Vec::with_capacity(all_players.len());
        let mut user_ex_list = Vec::with_capacity(all_players.len());
        let mut battle_logs = Vec::new();
        let mut rival_user_list = BTreeMap::new();

        for p in all_players.values() {
            let st_opt = self.players.get(&p.uid);
            let u_dto = Self::build_base_user_info_dto(p);
            if Self::effective_guild_id(p) == my_gid {
                guild_user_list.push(u_dto);
                let (pvp_kills, pve_kills) = st_opt.map_or((0, 0), |s| (s.pvp_kills, s.pve_kills));
                user_ex_list.push(DtoValue::map([
                    ("Uid", DtoValue::from(p.uid)),
                    ("PvPKillNum", DtoValue::from(pvp_kills)),
                    ("PvEKillNum", DtoValue::from(pve_kills)),
                ]));
                if let Some(st) = st_opt {
                    battle_logs.reserve(st.battle_logs.len());
                    for &(atk_uid, def_uid, build_id, is_atk_win, ref rid, btime) in &st.battle_logs
                    {
                        battle_logs.push(DtoValue::map([
                            ("AtkUid", DtoValue::from(atk_uid)),
                            ("DefUid", DtoValue::from(def_uid)),
                            ("BuildId", DtoValue::from(build_id)),
                            ("IsAtkWin", DtoValue::from(is_atk_win)),
                            ("ReportId", DtoValue::from(rid.as_str())),
                            ("BattleTime", DtoValue::from(btime)),
                        ]));
                    }
                }
            } else {
                rival_user_list.insert(p.uid.to_string(), u_dto);
            }
        }
        let rival_copy = DtoValue::Map(rival_user_list.clone());
        let guild_copy = DtoValue::Array(guild_user_list.clone());
        DtoValue::map([
            ("err", DtoValue::from(0u32)),
            ("RivalUserList", rival_copy),
            ("GuildUserList", guild_copy),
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
        if !st.registered
            && !st.in_map
            && st.points == 0
            && st.dead_num == 0
            && st.free_revive_num == 0
            && st.proceed_start_time == 0
            && st.claimed_guild_gifts.is_empty()
            && st.battle_logs.is_empty()
        {
            return None;
        }
        let mut logs = Vec::with_capacity(st.battle_logs.len());
        for (a, d, b, w, r, t) in &st.battle_logs {
            logs.push(DtoValue::map([
                ("atk_uid", DtoValue::from(*a)),
                ("def_uid", DtoValue::from(*d)),
                ("build_id", DtoValue::from(*b)),
                ("is_atk_win", DtoValue::from(*w)),
                ("rid", DtoValue::from(r.as_str())),
                ("btime", DtoValue::from(*t)),
            ]));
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
            ("battle_logs", DtoValue::Array(logs)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else { return };
        let u32_or = |k: &str, def: u32| m.get(k).and_then(DtoValue::as_u32).unwrap_or(def);
        let u64_or = |k: &str, def: u64| m.get(k).and_then(DtoValue::as_u64).unwrap_or(def);
        let mut st = SuperMapPlayerState {
            registered: m
                .get("registered")
                .and_then(DtoValue::as_bool)
                .unwrap_or(false),
            points: u32_or("points", 0),
            energy: u32_or("energy", 100),
            dead_num: u32_or("dead_num", 0),
            last_dead_time: u64_or("last_dead_time", 0),
            free_revive_num: u32_or("free_revive_num", 0),
            current_build_id: u32_or("current_build_id", 100_601),
            proceed_start_time: u64_or("proceed_start_time", 0),
            pvp_kills: u32_or("pvp_kills", 0),
            pve_kills: u32_or("pve_kills", 0),
            ..Default::default()
        };
        if let Some(arr) = m.get("claimed_guild_gifts").and_then(DtoValue::as_array) {
            st.claimed_guild_gifts = arr
                .iter()
                .filter_map(|v| v.as_str().map(str::to_owned))
                .collect();
        }
        if let Some(arr) = m.get("battle_logs").and_then(DtoValue::as_array) {
            let mut logs = Vec::with_capacity(arr.len());
            for item in arr {
                logs.push((
                    item.get("atk_uid").and_then(DtoValue::as_u64).unwrap_or(0),
                    item.get("def_uid").and_then(DtoValue::as_u64).unwrap_or(0),
                    item.get("build_id").and_then(DtoValue::as_u32).unwrap_or(0),
                    item.get("is_atk_win")
                        .and_then(DtoValue::as_u32)
                        .unwrap_or(1),
                    item.get("rid")
                        .and_then(DtoValue::as_str)
                        .unwrap_or_default()
                        .to_owned(),
                    item.get("btime").and_then(DtoValue::as_u64).unwrap_or(0),
                ));
            }
            st.battle_logs = logs;
        }
        self.players.insert(uid, st);
    }
}
