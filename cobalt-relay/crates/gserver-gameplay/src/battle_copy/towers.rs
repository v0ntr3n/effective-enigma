use std::collections::{BTreeMap, BTreeSet};

use super::*;
use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::PlayerState;
use crate::protocol::{DtoValue, PushPacket};

#[derive(Debug, Clone)]
pub struct BabelPlayerState {
    pub floor: u32,
    pub last_max_floor: u32,
    pub attack_num: u32,
    pub buy_attack_num: u32,
    pub unused_buy_num: u32,
    pub score: u32,
    pub pass_tag: u32,
    pub idx: u32,
    pub is_sweep: u32,
    pub is_over: u32,
    pub passed_idx: BTreeSet<u32>,
    pub attr_buffs: BTreeMap<u32, u32>,
    pub claimed_floor_rewards: BTreeSet<u32>,
    pub claimed_score_rewards: BTreeSet<u32>,
    pub bag_items: BTreeMap<u32, u32>,
}

impl Default for BabelPlayerState {
    fn default() -> Self {
        Self {
            floor: 1,
            last_max_floor: 0,
            attack_num: 0,
            buy_attack_num: 0,
            unused_buy_num: 0,
            score: 0,
            pass_tag: 0,
            idx: 0,
            is_sweep: 0,
            is_over: 0,
            passed_idx: BTreeSet::new(),
            attr_buffs: BTreeMap::new(),
            claimed_floor_rewards: BTreeSet::new(),
            claimed_score_rewards: BTreeSet::new(),
            bag_items: BTreeMap::new(),
        }
    }
}

#[derive(Debug, Clone, Default)]
pub struct BabelTowerEngine {
    pub(super) players: BTreeMap<u64, BabelPlayerState>,
}

impl BabelTowerEngine {
    pub const MAX_FLOOR: u32 = 100;
    pub const SCORE_PER_FLOOR: u32 = 100;
    pub const BASE_DEFEAT_LIMIT: u32 = 3;

    fn build_floor_info_dto(floor: u32) -> DtoValue {
        let npc = |ty: u32, id: u32, extra: DtoValue| {
            DtoValue::map([
                ("type", DtoValue::from(ty)),
                ("npc", DtoValue::from(id)),
                ("extra", extra),
            ])
        };
        let enemy = DtoValue::map([
            ("uid", DtoValue::from(900_100u64 + u64::from(floor))),
            ("uname", DtoValue::from("Trương Liêu")),
            ("utid", DtoValue::from(1u32)),
            ("quality", DtoValue::from(5u32)),
            (
                "fight_force",
                DtoValue::from(5_000u64 * u64::from(floor.max(1))),
            ),
            ("dress_id", DtoValue::from(0u32)),
            ("formation", DtoValue::Array(Vec::new())),
        ]);
        let npc_info = BTreeMap::from([
            (
                "1".to_owned(),
                npc(
                    1,
                    1,
                    DtoValue::map([
                        ("buff", DtoValue::array([DtoValue::from(1001u32)])),
                        ("enemy", enemy),
                    ]),
                ),
            ),
            ("2".to_owned(), npc(2, 2, DtoValue::Map(BTreeMap::new()))),
            ("3".to_owned(), npc(4, 38, DtoValue::from(1u32))),
            ("4".to_owned(), npc(5, 46, DtoValue::Map(BTreeMap::new()))),
            ("5".to_owned(), npc(8, 74, DtoValue::from(1001u32))),
        ]);
        DtoValue::map([
            ("addBuff", DtoValue::from(1001u32)),
            ("npcInfo", DtoValue::Map(npc_info)),
        ])
    }

    pub fn get_babeltower_info(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        let score_reward_map: BTreeMap<String, DtoValue> = st
            .claimed_score_rewards
            .iter()
            .map(|sc| (sc.to_string(), DtoValue::from(1u32)))
            .collect();
        let floor_reward_map: BTreeMap<String, DtoValue> = st
            .claimed_floor_rewards
            .iter()
            .map(|fl| (fl.to_string(), DtoValue::from(1u32)))
            .collect();
        let mut attr_arr = Vec::with_capacity(st.attr_buffs.len());
        for (&bid, &cnt) in &st.attr_buffs {
            attr_arr.push(DtoValue::map([(bid.to_string(), DtoValue::from(cnt))]));
        }
        let passed_arr: Vec<DtoValue> = st.passed_idx.iter().copied().map(DtoValue::from).collect();

        DtoValue::map([
            ("end_time", DtoValue::from(now_ts + 7 * 86_400)),
            ("floor", DtoValue::from(st.floor)),
            ("attack_num", DtoValue::from(st.attack_num)),
            ("buy_attack_num", DtoValue::from(st.buy_attack_num)),
            ("unused_buy_num", DtoValue::from(st.unused_buy_num)),
            ("help_num", DtoValue::from(0u32)),
            ("score", DtoValue::from(st.score)),
            ("pass_tag", DtoValue::from(st.pass_tag)),
            ("idx", DtoValue::from(st.idx)),
            ("last_max_floor", DtoValue::from(st.last_max_floor)),
            ("is_sweep", DtoValue::from(st.is_sweep)),
            ("is_over", DtoValue::from(st.is_over)),
            ("va_score_reward", DtoValue::Map(score_reward_map)),
            ("va_floor_reward", DtoValue::Map(floor_reward_map)),
            (
                "va_buff",
                DtoValue::map([
                    ("gift", DtoValue::Map(BTreeMap::new())),
                    ("attr", DtoValue::Array(attr_arr)),
                ]),
            ),
            ("va_passed_idx", DtoValue::Array(passed_arr)),
            ("floorInfo", Self::build_floor_info_dto(st.floor)),
        ])
    }

    pub fn get_bag_info(&mut self, uid: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        DtoValue::Map(
            st.bag_items
                .iter()
                .filter(|(_, &cnt)| cnt > 0)
                .map(|(&tid, &cnt)| (tid.to_string(), DtoValue::from(cnt)))
                .collect(),
        )
    }

    fn validate_active_floor(st: &BabelPlayerState, floor: u32) -> Result<(), &'static str> {
        if st.is_over != 0 {
            return Err("tower_completed");
        }
        if floor > Self::MAX_FLOOR {
            return Err("invalid_floor");
        }
        if floor != 0 && floor != st.floor {
            return Err("floor_mismatch");
        }
        if st.floor > st.last_max_floor.saturating_add(1) {
            return Err("floor_locked");
        }
        Ok(())
    }

    pub fn set_idx(&mut self, uid: u64, floor: u32, idx: u32) -> Result<DtoValue, &'static str> {
        if !(1..=5).contains(&idx) {
            return Err("invalid_npc_idx");
        }
        let st = self.players.entry(uid).or_default();
        Self::validate_active_floor(st, floor)?;
        st.idx = idx;
        Ok(DtoValue::from("ok"))
    }

    pub fn attack(
        &mut self,
        player: &mut PlayerState,
        floor: u32,
        idx: u32,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(1..=5).contains(&idx) {
            return Err("invalid_npc_idx");
        }
        let cur_floor = {
            let st = self.players.entry(player.uid).or_default();
            Self::validate_active_floor(st, floor)?;
            if st.attack_num >= Self::BASE_DEFEAT_LIMIT.saturating_add(st.buy_attack_num) {
                return Err("attack_limit_reached");
            }
            st.floor
        };

        let brid = copy_engine.alloc_brid();
        let (t1, my_fc) = extract_player_combat_units_with_fc(player);
        let npc_htid = if idx == 1 { 103 } else { 201 };
        let base_hid = 92_000_000 + u64::from(cur_floor) * 10 + u64::from(idx);
        let t2 = match gserver_data::authentic_mode("babel", cur_floor) {
            Some(row) if !row.monsters.is_empty() => {
                build_authentic_mode_team2(&row.monsters, base_hid, cur_floor * 2, npc_htid)
            }
            _ => vec![CombatUnit::monster(base_hid, npc_htid, 0, cur_floor * 2)],
        };
        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            my_fc,
            player.dress_id,
        );
        let u2 = build_user_battle_dto(
            900_100 + u64::from(cur_floor),
            "Thủ Vệ Thông Thiên",
            cur_floor * 2,
            0,
            u64::from(cur_floor) * 3_500,
            0,
        );
        let sim = simulate_battle(brid, idx == 1, &t1, &t2, u1, u2, &[]);
        let (report_blob, is_win) = (sim.to_amf3_report_bytes(), sim.is_win);
        copy_engine.record_battle(sim);

        let mut pushes = Vec::new();
        let result_str = if is_win {
            pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(10_000)], now_ts)?;
            let st = self.players.entry(player.uid).or_default();
            st.passed_idx.insert(idx);
            st.pass_tag = 1;
            st.last_max_floor = st.last_max_floor.max(cur_floor);
            *st.bag_items.entry(1001).or_insert(0) += 1;
            "success"
        } else {
            let st = self.players.entry(player.uid).or_default();
            st.attack_num += 1;
            if st.unused_buy_num > 0 && st.attack_num > Self::BASE_DEFEAT_LIMIT {
                st.unused_buy_num -= 1;
            }
            st.idx = 0;
            st.attr_buffs.clear();
            "fail"
        };
        let ret = DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("result", DtoValue::from(result_str)),
            ("brid", DtoValue::from(brid)),
            ("record", DtoValue::Bytes(report_blob.clone())),
            ("fightRet", DtoValue::Bytes(report_blob)),
            (
                "reward",
                DtoValue::map([("copper", DtoValue::from(if is_win { 10_000i64 } else { 0 }))]),
            ),
        ]);
        Ok((ret, pushes))
    }

    pub fn pass_floor(&mut self, uid: u64, floor: u32) -> Result<DtoValue, &'static str> {
        let st = self.players.entry(uid).or_default();
        Self::validate_active_floor(st, floor)?;
        if st.pass_tag == 0 {
            return Err("floor_not_passed");
        }
        st.score += Self::SCORE_PER_FLOOR;
        st.last_max_floor = st.last_max_floor.max(st.floor);
        *st.attr_buffs.entry(1001).or_insert(0) += 1;
        st.idx = 0;
        st.passed_idx.clear();
        if st.floor >= Self::MAX_FLOOR {
            st.is_over = 1;
            return Ok(DtoValue::Map(BTreeMap::new()));
        }
        st.floor += 1;
        st.pass_tag = 0;
        Ok(Self::build_floor_info_dto(st.floor))
    }

    pub fn answer(
        &mut self,
        player: &mut PlayerState,
        floor: u32,
        idx: u32,
        choice: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(1..=5).contains(&idx) {
            return Err("invalid_npc_idx");
        }
        {
            let st = self.players.entry(player.uid).or_default();
            Self::validate_active_floor(st, floor)?;
        }
        if choice == 1 {
            let pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(8_000)], now_ts)?;
            let st = self.players.entry(player.uid).or_default();
            st.passed_idx.insert(idx);
            st.pass_tag = 1;
            st.last_max_floor = st.last_max_floor.max(st.floor);
            Ok((
                DtoValue::map([
                    ("result", DtoValue::from("success")),
                    (
                        "reward",
                        DtoValue::map([("copper", DtoValue::from(8_000i64))]),
                    ),
                ]),
                pushes,
            ))
        } else {
            let st = self.players.entry(player.uid).or_default();
            st.attack_num += 1;
            st.idx = 0;
            st.attr_buffs.clear();
            Ok((
                DtoValue::map([
                    ("result", DtoValue::from("fail")),
                    ("reward", DtoValue::Map(BTreeMap::new())),
                ]),
                Vec::new(),
            ))
        }
    }

    pub fn special_event(
        &mut self,
        player: &mut PlayerState,
        floor: u32,
        idx: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(1..=5).contains(&idx) {
            return Err("invalid_npc_idx");
        }
        {
            let st = self.players.entry(player.uid).or_default();
            Self::validate_active_floor(st, floor)?;
        }
        let mut pushes = Vec::new();
        if idx == 4 {
            pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(12_000)], now_ts)?;
            let st = self.players.entry(player.uid).or_default();
            st.passed_idx.insert(idx);
            st.pass_tag = 1;
            st.last_max_floor = st.last_max_floor.max(st.floor);
        } else {
            let st = self.players.entry(player.uid).or_default();
            st.passed_idx.insert(idx);
            *st.attr_buffs.entry(1001).or_insert(0) += 1;
            st.idx = 0;
        }
        Ok((
            DtoValue::map([
                ("result", DtoValue::from("success")),
                (
                    "reward",
                    DtoValue::map([("copper", DtoValue::from(12_000i64))]),
                ),
            ]),
            pushes,
        ))
    }

    pub fn sweep(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let target_floor = {
            let st = self.players.entry(player.uid).or_default();
            if st.last_max_floor == 0 {
                return Err("nothing_to_sweep");
            }
            if st.is_sweep != 0 {
                return Err("already_swept");
            }
            st.last_max_floor
        };
        let copper_gain = i64::from(target_floor) * 10_000;
        let pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(copper_gain)], now_ts)?;
        let st = self.players.entry(player.uid).or_default();
        st.floor = target_floor;
        st.pass_tag = 1;
        st.is_sweep = 1;
        st.score = st.score.max(target_floor * Self::SCORE_PER_FLOOR);
        *st.bag_items.entry(1001).or_insert(0) += target_floor;
        let score = st.score;
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                (
                    "babel_tower",
                    DtoValue::map([("1001", DtoValue::from(target_floor))]),
                ),
                ("copper", DtoValue::from(copper_gain)),
                ("score", DtoValue::from(score)),
            ]),
            pushes,
        ))
    }

    pub fn reset(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        st.floor = 1;
        st.pass_tag = 0;
        st.idx = 0;
        st.is_sweep = 0;
        st.is_over = 0;
        st.passed_idx.clear();
        st.attr_buffs.clear();
        self.get_babeltower_info(uid, now_ts)
    }

    pub fn buy_atk_num(
        &mut self,
        player: &mut PlayerState,
        count: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if count == 0 {
            return Err("invalid_count");
        }
        let cost = i64::from(count).checked_mul(50).ok_or("price_overflow")?;
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        let cur = self.players.get(&player.uid);
        let (new_buy, new_unused) = (
            cur.map_or(0, |s| s.buy_attack_num)
                .checked_add(count)
                .ok_or("buy_limit_reached")?,
            cur.map_or(0, |s| s.unused_buy_num)
                .checked_add(count)
                .ok_or("buy_limit_reached")?,
        );
        player.gold -= cost;
        let st = self.players.entry(player.uid).or_default();
        st.buy_attack_num = new_buy;
        st.unused_buy_num = new_unused;
        Ok((
            DtoValue::from("ok"),
            vec![PlayerState::build_user_update_push(
                [("gold", DtoValue::from(player.gold))],
                now_ts,
            )],
        ))
    }

    pub fn receive_reward(
        &mut self,
        player: &mut PlayerState,
        reward_type: u32,
        target_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        {
            let st = self.players.entry(player.uid).or_default();
            match reward_type {
                1 => {
                    if target_id == 0
                        || !(st.floor > target_id
                            || (st.floor == target_id && st.pass_tag == 1)
                            || st.last_max_floor >= target_id)
                    {
                        return Err("floor_reward_locked");
                    }
                    if st.claimed_floor_rewards.contains(&target_id) {
                        return Err("already_claimed");
                    }
                }
                2 => {
                    if target_id == 0 || st.score < target_id {
                        return Err("score_reward_locked");
                    }
                    if st.claimed_score_rewards.contains(&target_id) {
                        return Err("already_claimed");
                    }
                }
                _ => return Err("invalid_reward_type"),
            }
        }
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Gold(50), RewardEntry::Copper(20_000)],
            now_ts,
        )?;
        let st = self.players.entry(player.uid).or_default();
        if reward_type == 1 {
            st.claimed_floor_rewards.insert(target_id);
        } else {
            st.claimed_score_rewards.insert(target_id);
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn auto_receive_reward(
        &mut self,
        player: &mut PlayerState,
        reward_type: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let claimed_now = {
            let st = self.players.entry(player.uid).or_default();
            match reward_type {
                1 => {
                    let max_cleared = if st.pass_tag == 1 {
                        st.floor
                    } else {
                        st.floor.saturating_sub(1)
                    }
                    .max(st.last_max_floor);
                    let mut list = Vec::with_capacity(max_cleared as usize);
                    for fl in 1..=max_cleared {
                        if !st.claimed_floor_rewards.contains(&fl) {
                            list.push(fl);
                        }
                    }
                    list
                }
                2 => {
                    const SCORE_MILESTONES: [u32; 20] = [
                        5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65, 70, 75, 80, 85, 90, 95,
                        100,
                    ];
                    let mut list = Vec::new();
                    for sc in SCORE_MILESTONES {
                        if st.score >= sc && !st.claimed_score_rewards.contains(&sc) {
                            list.push(sc);
                        }
                    }
                    list
                }
                _ => return Err("invalid_reward_type"),
            }
        };
        let pushes = if claimed_now.is_empty() {
            Vec::new()
        } else {
            let n = claimed_now.len() as i64;
            let p = grant_rewards_to_player(
                player,
                &[RewardEntry::Gold(50 * n), RewardEntry::Copper(20_000 * n)],
                now_ts,
            )?;
            let st = self.players.entry(player.uid).or_default();
            for &id in &claimed_now {
                if reward_type == 1 {
                    st.claimed_floor_rewards.insert(id);
                } else {
                    st.claimed_score_rewards.insert(id);
                }
            }
            p
        };
        Ok((
            DtoValue::map([(
                "receive",
                DtoValue::Array(claimed_now.into_iter().map(DtoValue::from).collect()),
            )]),
            pushes,
        ))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let st = self.players.get(&uid)?;
        let set_arr =
            |s: &BTreeSet<u32>| DtoValue::Array(s.iter().copied().map(DtoValue::from).collect());
        let map_dto = |m: &BTreeMap<u32, u32>| {
            DtoValue::Map(
                m.iter()
                    .map(|(k, v)| (k.to_string(), DtoValue::from(*v)))
                    .collect(),
            )
        };
        Some(DtoValue::map([
            ("floor", DtoValue::from(st.floor)),
            ("last_max_floor", DtoValue::from(st.last_max_floor)),
            ("attack_num", DtoValue::from(st.attack_num)),
            ("buy_attack_num", DtoValue::from(st.buy_attack_num)),
            ("unused_buy_num", DtoValue::from(st.unused_buy_num)),
            ("score", DtoValue::from(st.score)),
            ("pass_tag", DtoValue::from(st.pass_tag)),
            ("idx", DtoValue::from(st.idx)),
            ("is_sweep", DtoValue::from(st.is_sweep)),
            ("is_over", DtoValue::from(st.is_over)),
            ("passed_idx", set_arr(&st.passed_idx)),
            ("attr_buffs", map_dto(&st.attr_buffs)),
            ("claimed_floor_rewards", set_arr(&st.claimed_floor_rewards)),
            ("claimed_score_rewards", set_arr(&st.claimed_score_rewards)),
            ("bag_items", map_dto(&st.bag_items)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, val: &DtoValue) {
        let Some(m) = val.as_map() else { return };
        let u32_or = |k: &str, def: u32| m.get(k).and_then(DtoValue::as_u32).unwrap_or(def);
        let parse_set = |k: &str| {
            m.get(k)
                .and_then(DtoValue::as_array)
                .map(|a| a.iter().filter_map(DtoValue::as_u32).collect())
                .unwrap_or_default()
        };
        let parse_map = |k: &str| {
            m.get(k)
                .and_then(DtoValue::as_map)
                .map(|bm| {
                    bm.iter()
                        .filter_map(|(key, v)| Some((key.parse().ok()?, v.as_u32()?)))
                        .collect()
                })
                .unwrap_or_default()
        };
        self.players.insert(
            uid,
            BabelPlayerState {
                floor: u32_or("floor", 1),
                last_max_floor: u32_or("last_max_floor", 0),
                attack_num: u32_or("attack_num", 0),
                buy_attack_num: u32_or("buy_attack_num", 0),
                unused_buy_num: u32_or("unused_buy_num", 0),
                score: u32_or("score", 0),
                pass_tag: u32_or("pass_tag", 0),
                idx: u32_or("idx", 0),
                is_sweep: u32_or("is_sweep", 0),
                is_over: u32_or("is_over", 0),
                passed_idx: parse_set("passed_idx"),
                attr_buffs: parse_map("attr_buffs"),
                claimed_floor_rewards: parse_set("claimed_floor_rewards"),
                claimed_score_rewards: parse_set("claimed_score_rewards"),
                bag_items: parse_map("bag_items"),
            },
        );
    }
}

#[derive(Debug, Clone)]
pub struct DotaPlayerState {
    pub normal_layer: u32,
    pub normal_max_layer: u32,
    pub normal_max_attack_layer: u32,
    pub is_open: u32,
    pub defeat_num: u32,
    pub normal_reset_num: u32,
    pub normal_buy_attack_num: u32,
    pub normal_buy_attack_num_used: u32,
    pub elite_attack_num: u32,
    pub elite_max_layer: u32,
    pub elite_buy_attack_num: u32,
    pub elite_cur_layer: u32,
    pub purgatory_max_layer: u32,
    pub purgatory_buy_time: u32,
    pub purgatory_attack_time: u32,
    pub purgatory_last_layer: u32,
    pub top_is_rec_day: u32,
    pub top_rec_day_bucket: u64,
    pub top_claimed_rank_days: BTreeSet<u64>,
    pub daily_reset_day: u64,
}

impl Default for DotaPlayerState {
    fn default() -> Self {
        Self {
            normal_layer: 0,
            normal_max_layer: 0,
            normal_max_attack_layer: 0,
            is_open: 0,
            defeat_num: 0,
            normal_reset_num: 0,
            normal_buy_attack_num: 0,
            normal_buy_attack_num_used: 0,
            elite_attack_num: 0,
            elite_max_layer: 0,
            elite_buy_attack_num: 0,
            elite_cur_layer: 1,
            purgatory_max_layer: 0,
            purgatory_buy_time: 0,
            purgatory_attack_time: 0,
            purgatory_last_layer: 1,
            top_is_rec_day: 0,
            top_rec_day_bucket: 0,
            top_claimed_rank_days: BTreeSet::new(),
            daily_reset_day: 0,
        }
    }
}

#[derive(Debug, Clone)]
pub struct PendingDotaBattle {
    pub mode: u32,
    pub layer_id: u32,
    pub is_tm: bool,
    pub brid: u64,
    pub is_win: bool,
}

pub(super) fn parse_server_id_num(server_id: &str) -> u32 {
    server_id
        .strip_prefix("game")
        .unwrap_or(server_id)
        .parse::<u32>()
        .unwrap_or(2_900_161)
}

pub(super) fn dota_rank_rewards_for(stage: u32, rank: u32) -> Vec<RewardEntry> {
    if rank == 0 || rank > 200 {
        return Vec::new();
    }
    let (tower_coin, treasure_coin) = match (stage, rank) {
        (1, 1) => (50_000, 500),
        (1, 2) => (30_000, 300),
        (1, 3) => (20_000, 200),
        (1, 4..=10) => (10_000, 150),
        (1, 11..=20) => (5_000, 100),
        (1, _) => (2_000, 0),
        (2, 1) => (80_000, 1_000),
        (2, 2) => (50_000, 500),
        (2, 3) => (30_000, 300),
        (2, 4..=10) => (20_000, 200),
        (2, 11..=20) => (10_000, 150),
        (2, _) => (4_000, 0),
        (_, 1) => (120_000, 1_500),
        (_, 2) => (70_000, 1_000),
        (_, 3) => (50_000, 500),
        (_, 4..=10) => (30_000, 300),
        (_, 11..=20) => (15_000, 200),
        (_, _) => (6_000, 0),
    };
    let mut out = Vec::with_capacity(2);
    out.push(RewardEntry::TowerCoin(tower_coin));
    if treasure_coin > 0 {
        out.push(RewardEntry::TmTreasureCoin(treasure_coin));
    }
    out
}

#[derive(Debug, Clone, Default)]
pub struct DotaTowerEngine {
    pub(super) players: BTreeMap<u64, DotaPlayerState>,
    pub(super) pending_battles: BTreeMap<(u64, u32), PendingDotaBattle>,
}

impl DotaTowerEngine {
    pub const MAX_NORMAL_LAYER: u32 = 270;
    pub const MAX_TM_NORMAL_LAYER: u32 = 310;
    pub const MAX_ELITE_LAYER: u32 = 36;
    pub const MAX_PURGATORY_LAYER: u32 = 26;
    pub const DEFEAT_LIMIT: u32 = 10;
    pub const ELITE_DAILY_FREE_LIMIT: u32 = 3;
    pub const PURGATORY_DAILY_FREE_LIMIT: u32 = 3;

    pub fn max_normal_layer(&self, uid: u64) -> u32 {
        self.players.get(&uid).map_or(0, |st| st.normal_max_layer)
    }

    pub const fn is_box_floor(layer_id: u32) -> bool {
        layer_id > 0 && layer_id.is_multiple_of(5)
    }

    fn mode_bounds(mode: u32, is_tm: bool) -> (u32, u32) {
        match mode {
            1 => (20_000, Self::MAX_ELITE_LAYER),
            2 => (30_000, Self::MAX_PURGATORY_LAYER),
            _ => (
                10_000,
                if is_tm {
                    Self::MAX_TM_NORMAL_LAYER
                } else {
                    Self::MAX_NORMAL_LAYER
                },
            ),
        }
    }

    fn normalize_layer_id(mode: u32, raw_layer_id: u32, is_tm: bool) -> Result<u32, &'static str> {
        let (base_strongh, max_layer) = Self::mode_bounds(mode, is_tm);
        let layer_id = if raw_layer_id > base_strongh && raw_layer_id <= base_strongh + max_layer {
            raw_layer_id - base_strongh
        } else {
            raw_layer_id
        };
        if layer_id == 0 || layer_id > max_layer {
            return Err("invalid_tower_layer");
        }
        Ok(layer_id)
    }

    fn check_sequential_layer_opt(
        st: Option<&DotaPlayerState>,
        mode: u32,
        layer_id: u32,
    ) -> Result<(), &'static str> {
        let allowed = match (mode, st) {
            (1, Some(s)) => layer_id <= s.elite_max_layer.saturating_add(1),
            (2, Some(s)) => layer_id <= s.purgatory_max_layer.saturating_add(1),
            (_, Some(s)) => {
                layer_id <= s.normal_max_layer.saturating_add(1)
                    && layer_id <= s.normal_layer.saturating_add(1)
            }
            (_, None) => layer_id <= 1,
        };
        if !allowed {
            return Err("layer_locked");
        }
        Ok(())
    }

    fn remaining_lives_opt(st: Option<&DotaPlayerState>, mode: u32) -> u32 {
        match (mode, st) {
            (1, Some(s)) => (Self::ELITE_DAILY_FREE_LIMIT + s.elite_buy_attack_num)
                .saturating_sub(s.elite_attack_num),
            (1, None) => Self::ELITE_DAILY_FREE_LIMIT,
            (2, Some(s)) => (Self::PURGATORY_DAILY_FREE_LIMIT + s.purgatory_buy_time)
                .saturating_sub(s.purgatory_attack_time),
            (2, None) => Self::PURGATORY_DAILY_FREE_LIMIT,
            (_, Some(s)) => (Self::DEFEAT_LIMIT + s.normal_buy_attack_num)
                .saturating_sub(s.defeat_num + s.normal_buy_attack_num_used),
            (_, None) => Self::DEFEAT_LIMIT,
        }
    }

    fn can_one_key_pass_floor(player_fc: u64, layer_id: u32, is_tm: bool) -> bool {
        let strongh_id = 10_000 + layer_id;
        let db = gserver_data::AuthenticGameDb::global();
        let stage_combat = db
            .stage_combat_power(strongh_id, is_tm)
            .unwrap_or_else(|| u64::from(layer_id) * if is_tm { 2_500 } else { 1_500 });
        let one_key_pass_per = u64::from(db.dota_one_key_pass_per(layer_id, is_tm));
        let threshold = (u128::from(stage_combat) * u128::from(10_000 + one_key_pass_per)) / 10_000;
        u128::from(player_fc) > threshold
    }

    fn rollover_daily_state(st: &mut DotaPlayerState, now_ts: u64) {
        if now_ts == 0 {
            return;
        }
        let today = super::utc7_day_index(now_ts);
        if st.daily_reset_day != today {
            st.daily_reset_day = today;
            st.normal_reset_num = 0;
            st.defeat_num = 0;
            st.normal_buy_attack_num = 0;
            st.normal_buy_attack_num_used = 0;
            st.elite_attack_num = 0;
            st.elite_buy_attack_num = 0;
            st.purgatory_attack_time = 0;
            st.purgatory_buy_time = 0;
        }
    }

    pub fn rollover_daily(&mut self, uid: u64, now_ts: u64) {
        if now_ts == 0 {
            return;
        }
        let st = self.players.entry(uid).or_default();
        Self::rollover_daily_state(st, now_ts);
    }

    pub fn get_info(&mut self, uid: u64) -> DtoValue {
        self.get_info_at(uid, 0)
    }

    pub fn get_info_at(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        Self::rollover_daily_state(st, now_ts);
        let normal_lives = (Self::DEFEAT_LIMIT + st.normal_buy_attack_num)
            .saturating_sub(st.defeat_num + st.normal_buy_attack_num_used);
        let elite_lives = (Self::ELITE_DAILY_FREE_LIMIT + st.elite_buy_attack_num)
            .saturating_sub(st.elite_attack_num);
        let purgatory_lives = (Self::PURGATORY_DAILY_FREE_LIMIT + st.purgatory_buy_time)
            .saturating_sub(st.purgatory_attack_time);
        let has_rank_reward = if now_ts > 0 {
            let yesterday_ts = super::prev_utc7_midnight_ts(now_ts);
            st.normal_max_layer > 0 && !st.top_claimed_rank_days.contains(&yesterday_ts)
        } else {
            st.normal_max_layer > 0 && st.top_claimed_rank_days.is_empty()
        };
        DtoValue::map([
            ("normal_layer", DtoValue::from(st.normal_layer)),
            ("normal_max_layer", DtoValue::from(st.normal_max_layer)),
            (
                "normal_max_attack_layer",
                DtoValue::from(st.normal_max_attack_layer),
            ),
            ("is_open", DtoValue::from(st.is_open)),
            ("defeat_num", DtoValue::from(st.defeat_num)),
            ("normal_reset_num", DtoValue::from(st.normal_reset_num)),
            (
                "normal_buy_attack_num",
                DtoValue::from(st.normal_buy_attack_num),
            ),
            (
                "normal_buy_attack_num_used",
                DtoValue::from(st.normal_buy_attack_num_used),
            ),
            ("normal_now_attack_num", DtoValue::from(normal_lives)),
            ("normal_now_attack_recover_time", DtoValue::from(0u32)),
            ("elite_attack_num", DtoValue::from(st.elite_attack_num)),
            ("elite_max_layer", DtoValue::from(st.elite_max_layer)),
            (
                "elite_buy_attack_num",
                DtoValue::from(st.elite_buy_attack_num),
            ),
            ("elite_cur_layer", DtoValue::from(st.elite_cur_layer.max(1))),
            ("elite_now_attack_num", DtoValue::from(elite_lives)),
            ("elite_now_attack_recover_time", DtoValue::from(0u32)),
            (
                "purgatory_max_layer",
                DtoValue::from(st.purgatory_max_layer),
            ),
            ("purgatory_buy_time", DtoValue::from(st.purgatory_buy_time)),
            (
                "purgatory_attack_time",
                DtoValue::from(st.purgatory_attack_time),
            ),
            (
                "purgatory_last_layer",
                DtoValue::from(st.purgatory_last_layer.max(1)),
            ),
            ("attack_num", DtoValue::from(purgatory_lives)),
            ("attack_num_recover_time", DtoValue::from(0u32)),
            ("rank_reward", DtoValue::from(has_rank_reward)),
        ])
    }

    pub fn attack(
        &mut self,
        player: &PlayerState,
        layer_id: u32,
        copy_engine: &mut CopyCampaignEngine,
    ) -> Result<DtoValue, &'static str> {
        self.attack_mode(player, 0, layer_id, false, copy_engine)
    }

    pub fn attack_ext(
        &mut self,
        player: &PlayerState,
        layer_id: u32,
        is_tm: bool,
        copy_engine: &mut CopyCampaignEngine,
    ) -> Result<DtoValue, &'static str> {
        self.attack_mode(player, 0, layer_id, is_tm, copy_engine)
    }

    pub fn attack_mode(
        &mut self,
        player: &PlayerState,
        mode: u32,
        raw_layer_id: u32,
        is_tm: bool,
        copy_engine: &mut CopyCampaignEngine,
    ) -> Result<DtoValue, &'static str> {
        let (base_strongh, _) = Self::mode_bounds(mode, is_tm);
        let layer_id = Self::normalize_layer_id(mode, raw_layer_id, is_tm)?;
        {
            let cur_st = self.players.get(&player.uid);
            Self::check_sequential_layer_opt(cur_st, mode, layer_id)?;
            if Self::remaining_lives_opt(cur_st, mode) == 0 {
                return Err("dota_no_lives");
            }
        }
        let st = self.players.entry(player.uid).or_default();
        match mode {
            1 => st.elite_cur_layer = layer_id,
            2 => st.purgatory_last_layer = layer_id,
            _ => st.normal_max_attack_layer = st.normal_max_attack_layer.max(layer_id),
        }

        let strongh_id = base_strongh + layer_id;
        let monster_lv = match mode {
            1 => (layer_id * 5).max(5),
            2 => (layer_id * 8).max(20),
            _ => layer_id.max(1),
        };
        let brid = copy_engine.alloc_brid();
        let (t1, my_fc) = extract_player_combat_units_with_fc(player);
        let t2 = build_stage_team2_ext(strongh_id, is_tm, 93_000_001, monster_lv);
        let drops = if is_tm {
            match mode {
                2 => vec![
                    RewardEntry::Item { tid: 19179, qty: 2 },
                    RewardEntry::Item { tid: 19181, qty: 2 },
                ],
                1 => vec![
                    RewardEntry::TowerCoin(2_000 + u64::from(layer_id) * 200),
                    RewardEntry::Copper(500_000 + i64::from(layer_id) * 50_000),
                ],
                _ => vec![
                    RewardEntry::TowerCoin(1_000 + u64::from(layer_id).min(200) * 20),
                    RewardEntry::Copper(1_000_000 + i64::from(layer_id.min(200)) * 20_000),
                ],
            }
        } else {
            vec![
                RewardEntry::Copper(50_000 + i64::from(layer_id) * 5_000),
                RewardEntry::HeroSoul(100),
            ]
        };
        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            my_fc,
            player.dress_id,
        );
        let guard_name = match mode {
            1 => format!("Tháp Tinh Anh {layer_id}"),
            2 => format!("Tháp Luyện Ngục {layer_id}"),
            _ => format!("Tháp Ma Hồn Tầng {layer_id}"),
        };
        let mut sim = simulate_battle_with_extra(
            brid,
            false,
            &t1,
            &t2,
            u1,
            build_user_battle_dto(
                0,
                &guard_name,
                monster_lv,
                0,
                u64::from(monster_lv) * 2_000,
                0,
            ),
            &drops,
            build_stage_extra_monsters(strongh_id, &t1, monster_lv),
        );
        let mut server_dto = std::mem::replace(&mut sim.server_attack_dto, DtoValue::Null);
        if let DtoValue::Map(ref mut m) = server_dto {
            m.insert("appraisal".to_owned(), DtoValue::from(sim.appraisal));
        }
        self.pending_battles.insert(
            (player.uid, mode),
            PendingDotaBattle {
                mode,
                layer_id,
                is_tm,
                brid,
                is_win: sim.is_win,
            },
        );
        copy_engine.record_battle(sim);
        Ok(server_dto)
    }

    pub fn pass(
        &mut self,
        player: &mut PlayerState,
        mode: u32,
        raw_layer_id: u32,
        is_win: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.rollover_daily(player.uid, now_ts);
        let pend_info = self
            .pending_battles
            .get(&(player.uid, mode))
            .map(|p| (p.mode, p.layer_id, p.is_tm, p.is_win));
        let is_tm = pend_info.map_or(player.is_tm, |(_, _, tm, _)| tm);
        let layer_id = Self::normalize_layer_id(mode, raw_layer_id, is_tm)?;
        {
            let cur_st = self.players.get(&player.uid);
            Self::check_sequential_layer_opt(cur_st, mode, layer_id)?;
        }

        let Some((p_mode, p_layer, _, pend_win)) =
            pend_info.filter(|&(m, l, _, _)| l == layer_id && m == mode)
        else {
            return Err("no_pending_battle");
        };
        let _ = p_mode;
        let _ = p_layer;

        if !is_win {
            self.pending_battles.remove(&(player.uid, mode));
            if mode == 0 {
                self.players.entry(player.uid).or_default().defeat_num += 1;
            }
            return Ok((DtoValue::from("fail"), Vec::new()));
        }
        // Client `FightScene_h` simulates combat deterministically locally and calls
        // `pass` / `passEliteTower` / `passPurgatory` with `is_win = true` only upon victory.
        // Honor the client-reported victory (as long as a valid pending battle exists) instead
        // of rejecting with `Err("battle_lost")` when the server's coarse mock sim disagreed,
        // which would otherwise leave `DotaEliteFightScene` frozen with no callback.
        let _ = pend_win;

        if Self::remaining_lives_opt(self.players.get(&player.uid), mode) == 0 {
            return Err("dota_no_lives");
        }

        let mut pushes = grant_rewards_to_player(
            player,
            &[
                RewardEntry::Copper(50_000 + i64::from(layer_id) * 5_000),
                RewardEntry::Item { tid: 17002, qty: 1 },
            ],
            now_ts,
        )?;
        self.pending_battles.remove(&(player.uid, mode));
        let st = self.players.entry(player.uid).or_default();
        match mode {
            0 => {
                st.normal_layer = st.normal_layer.max(layer_id);
                st.normal_max_layer = st.normal_max_layer.max(layer_id);
                st.is_open = 0;
            }
            1 => {
                st.elite_attack_num += 1;
                st.elite_cur_layer = layer_id;
                st.elite_max_layer = st.elite_max_layer.max(layer_id);
            }
            _ => {
                st.purgatory_attack_time += 1;
                st.purgatory_last_layer = layer_id;
                st.purgatory_max_layer = st.purgatory_max_layer.max(layer_id);
            }
        }
        if let Some(field) = player.add_currency_by_price_type(10, 500 + u64::from(layer_id) * 50) {
            pushes.push(PlayerState::build_user_update_push([field], now_ts));
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn open_box(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.open_box_ext(player, false, now_ts)
    }

    pub fn open_box_ext(
        &mut self,
        player: &mut PlayerState,
        is_tm: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let max_layer = if is_tm {
            Self::MAX_TM_NORMAL_LAYER
        } else {
            Self::MAX_NORMAL_LAYER
        };
        let (normal_layer, is_open) = self
            .players
            .get(&player.uid)
            .map_or((0, 0), |s| (s.normal_layer, s.is_open));
        if normal_layer == 0 || normal_layer > max_layer || !Self::is_box_floor(normal_layer) {
            return Err("box_not_available");
        }
        if is_open != 0 {
            return Err("box_already_opened");
        }
        let mut pushes = grant_rewards_to_player(
            player,
            &[
                RewardEntry::Gold(30),
                RewardEntry::Item { tid: 30002, qty: 1 },
            ],
            now_ts,
        )?;
        self.players.entry(player.uid).or_default().is_open = 1;
        if let Some(field) = player.add_currency_by_price_type(10, 1_000) {
            pushes.push(PlayerState::build_user_update_push([field], now_ts));
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn sweep(
        &mut self,
        player: &mut PlayerState,
        mode: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.rollover_daily(player.uid, now_ts);
        {
            let cur_st = self.players.get(&player.uid);
            match mode {
                0 => {
                    let (cur, max_l) =
                        cur_st.map_or((0, 0), |s| (s.normal_layer, s.normal_max_layer));
                    if cur >= max_l {
                        return Err("nothing_to_sweep");
                    }
                }
                1 => {
                    let (max_l, atk, buy) = cur_st.map_or((0, 0, 0), |s| {
                        (
                            s.elite_max_layer,
                            s.elite_attack_num,
                            s.elite_buy_attack_num,
                        )
                    });
                    if max_l == 0 {
                        return Err("nothing_to_sweep");
                    }
                    if atk >= Self::ELITE_DAILY_FREE_LIMIT.saturating_add(buy) {
                        return Err("attack_limit_reached");
                    }
                }
                _ => {
                    let (max_l, atk, buy) = cur_st.map_or((0, 0, 0), |s| {
                        (
                            s.purgatory_max_layer,
                            s.purgatory_attack_time,
                            s.purgatory_buy_time,
                        )
                    });
                    if max_l == 0 {
                        return Err("nothing_to_sweep");
                    }
                    if atk >= Self::PURGATORY_DAILY_FREE_LIMIT.saturating_add(buy) {
                        return Err("attack_limit_reached");
                    }
                }
            }
        }
        let mut pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(60_000)], now_ts)?;
        let st = self.players.entry(player.uid).or_default();
        match mode {
            0 => {
                st.normal_layer += 1;
                st.is_open = 0;
            }
            1 => st.elite_attack_num += 1,
            _ => st.purgatory_attack_time += 1,
        }
        if let Some(field) = player.add_currency_by_price_type(10, 500) {
            pushes.push(PlayerState::build_user_update_push([field], now_ts));
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn reset(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.reset_with_cap(player, 3, now_ts)
    }

    pub fn reset_with_cap(
        &mut self,
        player: &mut PlayerState,
        max_resets: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let st = self.players.entry(player.uid).or_default();
        Self::rollover_daily_state(st, now_ts);
        if st.normal_reset_num >= max_resets {
            return Err("reset_limit_reached");
        }
        let cost = if st.normal_reset_num == 0 { 0i64 } else { 50 };
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        player.gold -= cost;
        st.normal_reset_num += 1;
        st.normal_layer = 0;
        st.defeat_num = 0;
        st.is_open = 0;
        self.pending_battles.remove(&(player.uid, 0));
        let pushes = if cost > 0 {
            vec![PlayerState::build_user_update_push(
                [("gold", DtoValue::from(player.gold))],
                now_ts,
            )]
        } else {
            Vec::new()
        };
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn buy_atk_num(
        &mut self,
        player: &mut PlayerState,
        mode: u32,
        count: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if count == 0 {
            return Err("invalid_count");
        }
        self.rollover_daily(player.uid, now_ts);
        let unit_cost = match mode {
            0 => 50i64,
            1 => 30,
            _ => 100,
        };
        let cost = unit_cost
            .checked_mul(i64::from(count))
            .ok_or("price_overflow")?;
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        let cur_val = self.players.get(&player.uid).map_or(0, |s| match mode {
            0 => s.normal_buy_attack_num,
            1 => s.elite_buy_attack_num,
            _ => s.purgatory_buy_time,
        });
        let new_val = cur_val.checked_add(count).ok_or("buy_limit_reached")?;
        player.gold -= cost;
        let st = self.players.entry(player.uid).or_default();
        match mode {
            0 => st.normal_buy_attack_num = new_val,
            1 => st.elite_buy_attack_num = new_val,
            _ => st.purgatory_buy_time = new_val,
        }
        Ok((
            DtoValue::from("ok"),
            vec![PlayerState::build_user_update_push(
                [("gold", DtoValue::from(player.gold))],
                now_ts,
            )],
        ))
    }

    fn accum_floor_rewards(
        start_exclusive: u32,
        end_inclusive: u32,
        key_per_box: u32,
    ) -> (i64, u64, u32) {
        let (mut copper, mut tower_coin, mut keys) = (0i64, 0u64, 0u32);
        for floor in (start_exclusive + 1)..=end_inclusive {
            copper += 50_000 + i64::from(floor) * 5_000;
            tower_coin += 500 + u64::from(floor) * 50;
            if Self::is_box_floor(floor) {
                keys += key_per_box;
            }
        }
        (copper, tower_coin, keys)
    }

    pub fn quick_sweep(
        &mut self,
        player: &mut PlayerState,
        is_tm: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.rollover_daily(player.uid, now_ts);
        let max_cap = if is_tm {
            Self::MAX_TM_NORMAL_LAYER
        } else {
            Self::MAX_NORMAL_LAYER
        };
        let (normal_layer, normal_max_layer) = self
            .players
            .get(&player.uid)
            .map_or((0, 0), |s| (s.normal_layer, s.normal_max_layer));
        if normal_layer >= normal_max_layer {
            return Err("nothing_to_sweep");
        }
        let target = normal_max_layer.min(max_cap);
        let (total_copper, total_tower_coin, keys) =
            Self::accum_floor_rewards(normal_layer, target, 10);

        let mut rewards = Vec::with_capacity(2);
        rewards.push(RewardEntry::Copper(total_copper));
        if keys > 0 {
            rewards.push(RewardEntry::Item {
                tid: if is_tm { 19_178 } else { 10_012 },
                qty: keys,
            });
        }
        let mut pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        let st = self.players.entry(player.uid).or_default();
        st.normal_layer = target;
        st.is_open = u32::from(Self::is_box_floor(target));
        if let Some(field) = player.add_currency_by_price_type(10, total_tower_coin) {
            pushes.push(PlayerState::build_user_update_push([field], now_ts));
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn one_key_sweep_normal_tower(
        &mut self,
        player: &mut PlayerState,
        is_tm: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.rollover_daily(player.uid, now_ts);
        let max_cap = if is_tm {
            Self::MAX_TM_NORMAL_LAYER
        } else {
            Self::MAX_NORMAL_LAYER
        };
        let (normal_layer, normal_max_layer) = self
            .players
            .get(&player.uid)
            .map_or((0, 0), |s| (s.normal_layer, s.normal_max_layer));
        if normal_layer >= max_cap {
            return Err("nothing_to_sweep");
        }

        let end_layer = if normal_layer < normal_max_layer {
            normal_max_layer.min(max_cap)
        } else {
            let player_fc = player.fight_force();
            let step_cap = (normal_layer + 5).min(max_cap);
            let mut cur = normal_layer;
            for fl in (normal_layer + 1)..=step_cap {
                if Self::can_one_key_pass_floor(player_fc, fl, is_tm) {
                    cur = fl;
                } else {
                    break;
                }
            }
            if cur == normal_layer {
                return Err("fight_force_not_enough");
            }
            cur
        };

        let (total_copper, total_tower_coin, box_key_qty) =
            Self::accum_floor_rewards(normal_layer, end_layer, 20);
        let dota_entries = [
            RewardEntry::TowerCoin(total_tower_coin),
            RewardEntry::Copper(total_copper),
        ];
        let box_tid = if is_tm { 19_178 } else { 10_012 };
        let mut all_grants = Vec::with_capacity(3);
        all_grants.extend_from_slice(&dota_entries);
        if box_key_qty > 0 {
            all_grants.push(RewardEntry::Item {
                tid: box_tid,
                qty: box_key_qty,
            });
        }
        let pushes = grant_rewards_to_player(player, &all_grants, now_ts)?;
        let st = self.players.entry(player.uid).or_default();
        st.normal_layer = end_layer;
        st.normal_max_layer = st.normal_max_layer.max(end_layer);
        st.normal_max_attack_layer = st.normal_max_attack_layer.max(end_layer);
        st.is_open = u32::from(Self::is_box_floor(end_layer));

        let dota_dto = DtoValue::Array(
            dota_entries
                .into_iter()
                .map(RewardEntry::to_triplet_dto)
                .collect(),
        );
        let box_dto = if box_key_qty > 0 {
            DtoValue::Array(vec![RewardEntry::Item {
                tid: box_tid,
                qty: box_key_qty,
            }
            .to_triplet_dto()])
        } else {
            DtoValue::Array(Vec::new())
        };
        Ok((
            DtoValue::map([
                ("dota_reward", dota_dto),
                ("box_reward", box_dto),
                ("layer", DtoValue::from(end_layer)),
            ]),
            pushes,
        ))
    }

    pub fn top_get_info(&mut self, uid: u64) -> DtoValue {
        self.top_get_info_at(uid, 0)
    }

    pub fn top_get_info_at(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        let is_rec_day = if now_ts > 0 {
            let day = super::utc7_day_index(now_ts);
            u32::from(
                st.top_is_rec_day == 1
                    && (st.top_rec_day_bucket == 0 || st.top_rec_day_bucket == day),
            )
        } else {
            st.top_is_rec_day
        };
        DtoValue::map([
            ("err", DtoValue::from("ok")),
            ("curStage", DtoValue::from(1u32)),
            ("isRecDay", DtoValue::from(is_rec_day)),
        ])
    }

    pub fn top_get_layer_rank(
        &mut self,
        player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> DtoValue {
        let _ = self.players.entry(player.uid).or_default();
        let server_num = parse_server_id_num(&player.server_id);
        let mut self_fc_cached = None;
        let mut entries: Vec<(&PlayerState, u32, u64)> = Vec::with_capacity(all_players.len());
        for p in all_players.values() {
            let fc = p.fight_force();
            if p.uid == player.uid {
                self_fc_cached = Some(fc);
            }
            entries.push((
                p,
                self.players.get(&p.uid).map_or(0, |s| s.normal_max_layer),
                fc,
            ));
        }
        entries.sort_unstable_by(|a, b| b.1.cmp(&a.1).then_with(|| b.2.cmp(&a.2)));

        let mut self_rank = 0u32;
        let mut rank_list = Vec::with_capacity(entries.len().min(50));
        for (idx, (p, layer, fc)) in entries.into_iter().take(50).enumerate() {
            let r = (idx + 1) as u32;
            if p.uid == player.uid {
                self_rank = r;
            }
            let utid = p.utid.max(1);
            let mut row = Vec::with_capacity(13);
            row.extend_from_slice(&[
                ("rank", DtoValue::from(r)),
                ("server_id", DtoValue::from(server_num)),
                ("uid", DtoValue::from(p.uid)),
                ("pid", DtoValue::from(p.pid.as_str())),
                ("uname", DtoValue::from(p.uname.as_str())),
                ("guild_name", DtoValue::from("")),
                ("layer", DtoValue::from(layer)),
                ("fight_force", DtoValue::from(fc)),
                ("utid", DtoValue::from(utid)),
                ("quality", DtoValue::from(5u32)),
                ("avatar_id", DtoValue::from(utid)),
                ("title_id", DtoValue::from(0u32)),
            ]);
            if p.dress_id > 0 {
                row.push(("dress_id", DtoValue::from(p.dress_id)));
            }
            rank_list.push(DtoValue::map(row));
        }

        let self_fc = self_fc_cached.unwrap_or_else(|| player.fight_force());
        let p_utid = normalize_protagonist_utid(player.utid, player.uid);
        let mut self_row = Vec::with_capacity(10);
        self_row.extend_from_slice(&[
            ("uname", DtoValue::from(player.uname.as_str())),
            ("guild_name", DtoValue::from("")),
            (
                "layer",
                DtoValue::from(
                    self.players
                        .get(&player.uid)
                        .map_or(0, |s| s.normal_max_layer),
                ),
            ),
            ("fight_force", DtoValue::from(self_fc)),
            ("rank", DtoValue::from(self_rank)),
            ("utid", DtoValue::from(p_utid)),
            ("quality", DtoValue::from(5u32)),
            ("avatar_id", DtoValue::from(p_utid)),
            ("title_id", DtoValue::from(0u32)),
        ]);
        if player.dress_id > 0 {
            self_row.push(("dress_id", DtoValue::from(player.dress_id)));
        }
        DtoValue::map([
            ("err", DtoValue::from("ok")),
            ("teamType", DtoValue::from(1u32)),
            ("self", DtoValue::map(self_row)),
            ("rank", DtoValue::Array(rank_list)),
        ])
    }

    pub fn top_get_rank_history(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        let yesterday_ts = super::prev_utc7_midnight_ts(now_ts);
        let history = if st.normal_max_layer > 0 || !st.top_claimed_rank_days.is_empty() {
            vec![DtoValue::map([
                ("activityDay", DtoValue::from(yesterday_ts)),
                ("layer", DtoValue::from(st.normal_max_layer.max(1))),
                ("rank", DtoValue::from(1u32)),
                ("teamType", DtoValue::from(1u32)),
                (
                    "isRewardRec",
                    DtoValue::from(st.top_claimed_rank_days.contains(&yesterday_ts)),
                ),
            ])]
        } else {
            Vec::new()
        };
        DtoValue::map([
            ("err", DtoValue::from("ok")),
            ("rankInfo", DtoValue::Array(history)),
        ])
    }

    pub fn top_rec_today_reward(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let day = super::utc7_day_index(now_ts);
        if self.players.get(&player.uid).is_some_and(|st| {
            st.top_is_rec_day == 1 && (st.top_rec_day_bucket == 0 || st.top_rec_day_bucket == day)
        }) {
            return Ok((DtoValue::from("received"), Vec::new()));
        }
        let pushes = grant_rewards_to_player(player, &[RewardEntry::TowerCoin(10_000)], now_ts)?;
        let st = self.players.entry(player.uid).or_default();
        st.top_is_rec_day = 1;
        st.top_rec_day_bucket = day;
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn top_rec_rank_reward(
        &mut self,
        player: &mut PlayerState,
        activity_day: u64,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let day = if activity_day == 0 {
            super::prev_utc7_midnight_ts(now_ts)
        } else {
            activity_day
        };
        if self
            .players
            .get(&player.uid)
            .is_some_and(|st| st.top_claimed_rank_days.contains(&day))
        {
            return Ok((DtoValue::from("received"), Vec::new()));
        }
        let pushes = grant_rewards_to_player(player, &dota_rank_rewards_for(1, 1), now_ts)?;
        self.players
            .entry(player.uid)
            .or_default()
            .top_claimed_rank_days
            .insert(day);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let st = self.players.get(&uid)?;
        if st.normal_layer == 0
            && st.normal_max_layer == 0
            && st.normal_reset_num == 0
            && st.normal_buy_attack_num == 0
            && st.elite_max_layer == 0
            && st.elite_buy_attack_num == 0
            && st.purgatory_max_layer == 0
            && st.purgatory_buy_time == 0
            && st.defeat_num == 0
            && st.top_is_rec_day == 0
            && st.top_claimed_rank_days.is_empty()
        {
            return None;
        }
        Some(DtoValue::map([
            ("normal_layer", DtoValue::from(st.normal_layer)),
            ("normal_max_layer", DtoValue::from(st.normal_max_layer)),
            (
                "normal_max_attack_layer",
                DtoValue::from(st.normal_max_attack_layer),
            ),
            ("is_open", DtoValue::from(st.is_open)),
            ("defeat_num", DtoValue::from(st.defeat_num)),
            ("normal_reset_num", DtoValue::from(st.normal_reset_num)),
            (
                "normal_buy_attack_num",
                DtoValue::from(st.normal_buy_attack_num),
            ),
            (
                "normal_buy_attack_num_used",
                DtoValue::from(st.normal_buy_attack_num_used),
            ),
            ("elite_attack_num", DtoValue::from(st.elite_attack_num)),
            ("elite_max_layer", DtoValue::from(st.elite_max_layer)),
            (
                "elite_buy_attack_num",
                DtoValue::from(st.elite_buy_attack_num),
            ),
            ("elite_cur_layer", DtoValue::from(st.elite_cur_layer)),
            (
                "purgatory_max_layer",
                DtoValue::from(st.purgatory_max_layer),
            ),
            ("purgatory_buy_time", DtoValue::from(st.purgatory_buy_time)),
            (
                "purgatory_attack_time",
                DtoValue::from(st.purgatory_attack_time),
            ),
            (
                "purgatory_last_layer",
                DtoValue::from(st.purgatory_last_layer),
            ),
            ("top_is_rec_day", DtoValue::from(st.top_is_rec_day)),
            ("top_rec_day_bucket", DtoValue::from(st.top_rec_day_bucket)),
            ("daily_reset_day", DtoValue::from(st.daily_reset_day)),
            (
                "top_claimed_days",
                DtoValue::Array(
                    st.top_claimed_rank_days
                        .iter()
                        .copied()
                        .map(DtoValue::from)
                        .collect(),
                ),
            ),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else { return };
        let u32_or = |k: &str, def: u32| m.get(k).and_then(DtoValue::as_u32).unwrap_or(def);
        let st = self.players.entry(uid).or_default();
        st.normal_layer = u32_or("normal_layer", 0);
        st.normal_max_layer = u32_or("normal_max_layer", 0);
        st.normal_max_attack_layer = u32_or("normal_max_attack_layer", 0);
        st.is_open = u32_or("is_open", 0);
        st.defeat_num = u32_or("defeat_num", 0);
        st.normal_reset_num = u32_or("normal_reset_num", 0);
        st.normal_buy_attack_num = u32_or("normal_buy_attack_num", 0);
        st.normal_buy_attack_num_used = u32_or("normal_buy_attack_num_used", 0);
        st.elite_attack_num = u32_or("elite_attack_num", 0);
        st.elite_max_layer = u32_or("elite_max_layer", 0);
        st.elite_buy_attack_num = u32_or("elite_buy_attack_num", 0);
        st.elite_cur_layer = u32_or("elite_cur_layer", 1);
        st.purgatory_max_layer = u32_or("purgatory_max_layer", 0);
        st.purgatory_buy_time = u32_or("purgatory_buy_time", 0);
        st.purgatory_attack_time = u32_or("purgatory_attack_time", 0);
        st.purgatory_last_layer = u32_or("purgatory_last_layer", 1);
        st.top_is_rec_day = u32_or("top_is_rec_day", 0);
        st.top_rec_day_bucket = m
            .get("top_rec_day_bucket")
            .and_then(DtoValue::as_u64)
            .unwrap_or(0);
        st.daily_reset_day = m
            .get("daily_reset_day")
            .and_then(DtoValue::as_u64)
            .unwrap_or(0);
        if let Some(arr) = m.get("top_claimed_days").and_then(DtoValue::as_array) {
            st.top_claimed_rank_days = arr.iter().filter_map(DtoValue::as_u64).collect();
        }
    }
}

#[derive(Debug, Clone, Default)]
pub struct AwakeCopyEngine {
    pub(super) passed: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) left_attack_num: BTreeMap<u64, u32>,
    pub(super) left_help_num: BTreeMap<u64, u32>,
    pub(super) buy_num: BTreeMap<u64, u32>,
}

impl AwakeCopyEngine {
    pub fn get_info(&mut self, uid: u64) -> DtoValue {
        let pass_arr: Vec<DtoValue> = self
            .passed
            .entry(uid)
            .or_default()
            .iter()
            .copied()
            .map(DtoValue::from)
            .collect();
        DtoValue::map([
            ("pass_str", DtoValue::Array(pass_arr)),
            (
                "last_attack_num",
                DtoValue::from(*self.left_attack_num.entry(uid).or_insert(3)),
            ),
            (
                "last_help_num",
                DtoValue::from(*self.left_help_num.entry(uid).or_insert(3)),
            ),
            (
                "buy_num",
                DtoValue::from(*self.buy_num.entry(uid).or_insert(0)),
            ),
        ])
    }

    pub fn get_room_list() -> DtoValue {
        DtoValue::Array(Vec::new())
    }

    pub fn quick_battle(
        &mut self,
        player: &mut PlayerState,
        copy_id: u32,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if copy_id == 0 {
            return Err("invalid_copy_stage");
        }
        let cur_atk = self.left_attack_num.get(&player.uid).copied().unwrap_or(3);
        if cur_atk == 0 {
            return Err("awake_copy_no_attempts");
        }
        let brid = copy_engine.alloc_brid();
        let (t1, my_fc) = extract_player_combat_units_with_fc(player);
        let awake_row = gserver_data::authentic_mode("awake", copy_id);
        let t2 = match awake_row {
            Some(row) if !row.monsters.is_empty() => {
                build_authentic_mode_team2(&row.monsters, 94_000_001, player.level.max(1), 101_011)
            }
            _ => build_stage_team2_ext(copy_id, player.is_tm, 94_000_001, player.level.max(1)),
        };
        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            my_fc,
            player.dress_id,
        );
        let boss_name = awake_row
            .map(|r| r.extra.as_str())
            .filter(|s| !s.is_empty())
            .unwrap_or("Giác Tỉnh Thủ Lĩnh");
        let sim = simulate_battle(
            brid,
            false,
            &t1,
            &t2,
            u1,
            build_user_battle_dto(0, boss_name, player.level.max(1), 0, 10_000, 0),
            &[],
        );
        let (is_win, report_blob) = (sim.is_win, sim.to_amf3_report_bytes());
        copy_engine.record_battle(sim);

        if !is_win {
            return Ok((
                DtoValue::map([
                    ("ret", DtoValue::from("fail")),
                    ("result", DtoValue::from(0u32)),
                    ("isWin", DtoValue::from(false)),
                    ("brid", DtoValue::from(brid)),
                    ("fightRet", DtoValue::Bytes(report_blob)),
                    ("drop", build_copy_drop_dto(&[])),
                ]),
                Vec::new(),
            ));
        }

        let mut rewards = awake_row
            .map(|r| authentic_triples_to_rewards(&r.rewards))
            .unwrap_or_default();
        if rewards.is_empty() {
            rewards = vec![
                RewardEntry::Copper(25_000),
                RewardEntry::Item { tid: 17002, qty: 2 },
            ];
        } else {
            rewards.push(RewardEntry::Copper(25_000));
        }
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.left_attack_num.insert(player.uid, cur_atk - 1);
        self.passed.entry(player.uid).or_default().insert(copy_id);
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("result", DtoValue::from(1u32)),
                ("isWin", DtoValue::from(true)),
                ("brid", DtoValue::from(brid)),
                ("fightRet", DtoValue::Bytes(report_blob)),
                ("drop", build_copy_drop_dto(&rewards)),
            ]),
            pushes,
        ))
    }

    pub fn buy_num(
        &mut self,
        player: &mut PlayerState,
        count: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if count == 0 {
            return Err("invalid_count");
        }
        let cost = i64::from(count).checked_mul(30).ok_or("price_overflow")?;
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        let new_buy = self
            .buy_num
            .get(&player.uid)
            .copied()
            .unwrap_or(0)
            .checked_add(count)
            .ok_or("buy_limit_reached")?;
        let new_left = self
            .left_attack_num
            .get(&player.uid)
            .copied()
            .unwrap_or(3)
            .checked_add(count)
            .ok_or("buy_limit_reached")?;
        player.gold -= cost;
        self.buy_num.insert(player.uid, new_buy);
        self.left_attack_num.insert(player.uid, new_left);
        Ok((
            DtoValue::from("ok"),
            vec![PlayerState::build_user_update_push(
                [("gold", DtoValue::from(player.gold))],
                now_ts,
            )],
        ))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let passed: Vec<DtoValue> = self
            .passed
            .get(&uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        let left_atk = self.left_attack_num.get(&uid).copied();
        let left_help = self.left_help_num.get(&uid).copied();
        let buy = self.buy_num.get(&uid).copied();
        if passed.is_empty() && left_atk.is_none() && left_help.is_none() && buy.is_none() {
            return None;
        }
        let mut root = BTreeMap::from([("passed".to_owned(), DtoValue::Array(passed))]);
        for (k, v) in [
            ("left_attack_num", left_atk),
            ("left_help_num", left_help),
            ("buy_num", buy),
        ] {
            if let Some(val) = v {
                root.insert(k.to_owned(), DtoValue::from(val));
            }
        }
        Some(DtoValue::Map(root))
    }

    pub fn import_player_state(&mut self, uid: u64, val: &DtoValue) {
        let Some(m) = val.as_map() else { return };
        if let Some(arr) = m.get("passed").and_then(DtoValue::as_array) {
            self.passed
                .entry(uid)
                .or_default()
                .extend(arr.iter().filter_map(DtoValue::as_u32));
        }
        for (k, dst) in [
            ("left_attack_num", &mut self.left_attack_num),
            ("left_help_num", &mut self.left_help_num),
            ("buy_num", &mut self.buy_num),
        ] {
            if let Some(v) = m.get(k).and_then(DtoValue::as_u32) {
                dst.insert(uid, v);
            }
        }
    }
}
