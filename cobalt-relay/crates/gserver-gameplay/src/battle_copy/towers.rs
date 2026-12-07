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
// Section 2.3: Babel Tower (`babeltower.*` / `tmBabeltower.*`)
// ============================================================================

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

/// Babel Tower Engine (`BabelTowerData.lua`, `BabelTowerProxy.lua`, `BabelTowerNpcItem.lua`, `babelTower_*.json`).
#[derive(Debug, Clone, Default)]
pub struct BabelTowerEngine {
    pub(super) players: BTreeMap<u64, BabelPlayerState>,
}

impl BabelTowerEngine {
    pub const MAX_FLOOR: u32 = 100;
    pub const SCORE_PER_FLOOR: u32 = 100;

    fn build_floor_info_dto(floor: u32) -> DtoValue {
        let mut npc_info = BTreeMap::new();
        // NPC 1: Type 1 (PvP fight, Trương Liêu npc=1)
        npc_info.insert(
            "1".to_owned(),
            DtoValue::map([
                ("type", DtoValue::from(1u32)),
                ("npc", DtoValue::from(1u32)),
                (
                    "extra",
                    DtoValue::map([
                        ("buff", DtoValue::array([DtoValue::from(1001u32)])),
                        (
                            "enemy",
                            DtoValue::map([
                                ("uid", DtoValue::from(900_100u64 + u64::from(floor))),
                                ("uname", DtoValue::from("Trương Liêu")),
                                ("utid", DtoValue::from(1u32)),
                                ("quality", DtoValue::from(5u32)),
                                ("fight_force", DtoValue::from(5_000u64 * u64::from(floor.max(1)))),
                                ("dress_id", DtoValue::from(0u32)),
                                ("formation", DtoValue::Array(Vec::new())),
                            ]),
                        ),
                    ]),
                ),
            ]),
        );
        // NPC 2: Type 2 (PvE fight, Triệu Vân npc=2)
        npc_info.insert(
            "2".to_owned(),
            DtoValue::map([
                ("type", DtoValue::from(2u32)),
                ("npc", DtoValue::from(2u32)),
                ("extra", DtoValue::Map(BTreeMap::new())),
            ]),
        );
        // NPC 3: Type 4 (Answer Quiz, npc=38 [team 1011 Mạnh Hoạch], question id=1 where right=1)
        npc_info.insert(
            "3".to_owned(),
            DtoValue::map([
                ("type", DtoValue::from(4u32)),
                ("npc", DtoValue::from(38u32)),
                ("extra", DtoValue::from(1u32)),
            ]),
        );
        // NPC 4: Type 5 (Direct Pass Chest, npc=46 [team 1013 Mã Lương])
        npc_info.insert(
            "4".to_owned(),
            DtoValue::map([
                ("type", DtoValue::from(5u32)),
                ("npc", DtoValue::from(46u32)),
                ("extra", DtoValue::Map(BTreeMap::new())),
            ]),
        );
        // NPC 5: Type 8 (Buff Shrine, npc=74 [team 1021 Tân Hiến Anh], buff_id=1001)
        npc_info.insert(
            "5".to_owned(),
            DtoValue::map([
                ("type", DtoValue::from(8u32)),
                ("npc", DtoValue::from(74u32)),
                ("extra", DtoValue::from(1001u32)),
            ]),
        );

        DtoValue::map([
            ("addBuff", DtoValue::from(1001u32)),
            ("npcInfo", DtoValue::Map(npc_info)),
        ])
    }

    /// Returns `babeltower.getInfo` / `babeltower.getBabeltowerInfo` matching `BabelTowerData:parseData` verbatim!
    pub fn get_babeltower_info(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        let mut score_reward_map = BTreeMap::new();
        for &sc in &st.claimed_score_rewards {
            score_reward_map.insert(sc.to_string(), DtoValue::from(1u32));
        }
        let mut floor_reward_map = BTreeMap::new();
        for &fl in &st.claimed_floor_rewards {
            floor_reward_map.insert(fl.to_string(), DtoValue::from(1u32));
        }
        let attr_arr: Vec<DtoValue> = st
            .attr_buffs
            .iter()
            .map(|(&bid, &cnt)| DtoValue::map([(bid.to_string(), DtoValue::from(cnt))]))
            .collect();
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

    /// Returns `babeltowerBag.getInfo` (`BabelTowerBagData:parseData`).
    pub fn get_bag_info(&mut self, uid: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        let mut map = BTreeMap::new();
        for (&tid, &cnt) in &st.bag_items {
            if cnt > 0 {
                map.insert(tid.to_string(), DtoValue::from(cnt));
            }
        }
        DtoValue::Map(map)
    }

    /// Selects an NPC on the current floor (`babeltower.setIdx`, `args = [floor, idx]`).
    pub fn set_idx(&mut self, uid: u64, floor: u32, idx: u32) -> Result<DtoValue, &'static str> {
        if !(1..=5).contains(&idx) {
            return Err("invalid_npc_idx");
        }
        let st = self.players.entry(uid).or_default();
        if floor != 0 && floor != st.floor {
            return Err("floor_mismatch");
        }
        st.idx = idx;
        Ok(DtoValue::from("ok"))
    }

    /// Enters/attacks a Babel Tower NPC (`babeltower.enterLevel` / `babeltower.attack`, `args = [floor, idx]`),
    /// returning Type B `record` + `result = "success"` + `reward`.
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
            if floor != 0 && floor != st.floor {
                return Err("floor_mismatch");
            }
            st.floor
        };

        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(player);
        let babel_row = gserver_data::authentic_mode("babel", cur_floor);
        let npc_htid = if idx == 1 { 103 } else { 201 };
        let t2 = match babel_row {
            Some(row) if !row.monsters.is_empty() => build_authentic_mode_team2(
                &row.monsters,
                92_000_000 + u64::from(cur_floor) * 10 + u64::from(idx),
                cur_floor * 2,
                npc_htid,
            ),
            _ => vec![CombatUnit::monster(
                92_000_000 + u64::from(cur_floor) * 10 + u64::from(idx),
                npc_htid,
                0,
                cur_floor * 2,
            )],
        };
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
            900_100 + u64::from(cur_floor),
            "Thủ Vệ Thông Thiên",
            cur_floor * 2,
            0,
            u64::from(cur_floor) * 3_500,
            0,
        );
        let sim = simulate_battle(brid, idx == 1, &t1, &t2, u1, u2, &[]);
        let report_blob = sim.to_amf3_report_bytes();
        let is_win = sim.is_win;
        copy_engine.record_battle(sim);

        let st = self.players.entry(player.uid).or_default();
        let mut pushes = Vec::new();
        let result_str = if is_win {
            st.passed_idx.insert(idx);
            st.pass_tag = 1;
            st.last_max_floor = st.last_max_floor.max(cur_floor);
            *st.bag_items.entry(1001).or_insert(0) += 1;
            pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(10_000)], now_ts)?;
            "success"
        } else {
            st.attack_num += 1;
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

    pub fn enter_level(
        &mut self,
        player: &mut PlayerState,
        floor: u32,
        idx: u32,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.attack(player, floor, idx, copy_engine, now_ts)
    }

    /// Advances to the next floor (`babeltower.passFloor`, `args = [floor]`) after `pass_tag == 1`.
    pub fn pass_floor(&mut self, uid: u64, floor: u32) -> Result<DtoValue, &'static str> {
        let st = self.players.entry(uid).or_default();
        if floor != 0 && floor != st.floor {
            return Err("floor_mismatch");
        }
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

    /// Answers a quiz NPC (`babeltower.answer`, `args = [floor, idx, answerOption]`).
    pub fn answer(
        &mut self,
        player: &mut PlayerState,
        floor: u32,
        idx: u32,
        choice: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let st = self.players.entry(player.uid).or_default();
        if floor != 0 && floor != st.floor {
            return Err("floor_mismatch");
        }
        // Question id=1 ("Quan Vũ là người nơi nào?") has `right = 1` in `babelTower_answer.json`
        if choice == 1 {
            st.passed_idx.insert(idx);
            st.pass_tag = 1;
            st.last_max_floor = st.last_max_floor.max(st.floor);
            let pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(8_000)], now_ts)?;
            Ok((
                DtoValue::map([
                    ("result", DtoValue::from("success")),
                    ("reward", DtoValue::map([("copper", DtoValue::from(8_000i64))])),
                ]),
                pushes,
            ))
        } else {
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

    /// Resolves non-combat chest/shrine NPCs (`babeltower.specialEvent`, `args = [floor, idx]`).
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
        let st = self.players.entry(player.uid).or_default();
        if floor != 0 && floor != st.floor {
            return Err("floor_mismatch");
        }
        st.passed_idx.insert(idx);
        let mut pushes = Vec::new();
        if idx == 4 {
            // NPC 4 is Type 5 (Direct Pass Chest)
            st.pass_tag = 1;
            st.last_max_floor = st.last_max_floor.max(st.floor);
            pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(12_000)], now_ts)?;
        } else {
            // Buff Shrine (Type 8)
            *st.attr_buffs.entry(1001).or_insert(0) += 1;
            st.idx = 0;
        }
        Ok((
            DtoValue::map([
                ("result", DtoValue::from("success")),
                ("reward", DtoValue::map([("copper", DtoValue::from(12_000i64))])),
            ]),
            pushes,
        ))
    }

    /// Sweeps Babel Tower up to `last_max_floor` (`babeltower.sweep`).
    pub fn sweep(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let st = self.players.entry(player.uid).or_default();
        let target_floor = st.last_max_floor.max(1);
        st.floor = target_floor;
        st.pass_tag = 1;
        st.is_sweep = 1;
        let gained_score = target_floor * Self::SCORE_PER_FLOOR;
        st.score = st.score.max(gained_score);
        let copper_gain = i64::from(target_floor) * 10_000;
        *st.bag_items.entry(1001).or_insert(0) += target_floor;

        let pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(copper_gain)], now_ts)?;
        let ret = DtoValue::map([
            ("ret", DtoValue::from("ok")),
            (
                "babel_tower",
                DtoValue::map([("1001", DtoValue::from(target_floor))]),
            ),
            ("copper", DtoValue::from(copper_gain)),
            ("score", DtoValue::from(st.score)),
        ]);
        Ok((ret, pushes))
    }

    /// Resets current Babel Tower run (`babeltower.reset`).
    pub fn reset(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        st.floor = 1;
        st.pass_tag = 0;
        st.idx = 0;
        st.is_over = 0;
        st.passed_idx.clear();
        st.attr_buffs.clear();
        self.get_babeltower_info(uid, now_ts)
    }

    /// Buys extra Babel Tower challenge attempts (`babeltower.buyAtkNum`, `args = [count]` -> `"ok"`).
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
        let (new_buy, new_unused) = {
            let cur = self.players.get(&player.uid);
            let cur_buy = cur.map_or(0, |s| s.buy_attack_num);
            let cur_unused = cur.map_or(0, |s| s.unused_buy_num);
            (
                cur_buy.checked_add(count).ok_or("buy_limit_reached")?,
                cur_unused.checked_add(count).ok_or("buy_limit_reached")?,
            )
        };
        player.gold -= cost;
        let st = self.players.entry(player.uid).or_default();
        st.buy_attack_num = new_buy;
        st.unused_buy_num = new_unused;
        let pushes = vec![PlayerState::build_user_update_push(
            [("gold", DtoValue::from(player.gold))],
            now_ts,
        )];
        Ok((DtoValue::from("ok"), pushes))
    }

    /// Claims a single floor (`reward_type = 1`) or score (`reward_type = 2`) chest (`babeltower.receiveReward`).
    pub fn receive_reward(
        &mut self,
        player: &mut PlayerState,
        reward_type: u32,
        target_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let st = self.players.entry(player.uid).or_default();
        match reward_type {
            1 => {
                let cleared = st.floor > target_id || (st.floor == target_id && st.pass_tag == 1);
                if !cleared || target_id == 0 {
                    return Err("floor_reward_locked");
                }
                if !st.claimed_floor_rewards.insert(target_id) {
                    return Err("already_claimed");
                }
            }
            2 => {
                if st.score < target_id || target_id == 0 {
                    return Err("score_reward_locked");
                }
                if !st.claimed_score_rewards.insert(target_id) {
                    return Err("already_claimed");
                }
            }
            _ => return Err("invalid_reward_type"),
        }
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Gold(50), RewardEntry::Copper(20_000)],
            now_ts,
        )?;
        Ok((DtoValue::from("ok"), pushes))
    }

    /// Claims all eligible floor (`1`) or score (`2`) chests (`babeltower.autoReceiveReward` -> `{ receive = [...] }`).
    pub fn auto_receive_reward(
        &mut self,
        player: &mut PlayerState,
        reward_type: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let st = self.players.entry(player.uid).or_default();
        let mut claimed_now = Vec::new();
        match reward_type {
            1 => {
                let max_cleared = if st.pass_tag == 1 {
                    st.floor
                } else {
                    st.floor.saturating_sub(1)
                };
                for fl in 1..=max_cleared {
                    if st.claimed_floor_rewards.insert(fl) {
                        claimed_now.push(fl);
                    }
                }
            }
            2 => {
                let max_step = st.score / 100;
                for step in 1..=max_step {
                    let req = step * 100;
                    if st.claimed_score_rewards.insert(req) {
                        claimed_now.push(req);
                    }
                }
            }
            _ => return Err("invalid_reward_type"),
        }
        let pushes = if claimed_now.is_empty() {
            Vec::new()
        } else {
            let n = claimed_now.len() as i64;
            grant_rewards_to_player(
                player,
                &[RewardEntry::Gold(50 * n), RewardEntry::Copper(20_000 * n)],
                now_ts,
            )?
        };
        let receive_arr = DtoValue::Array(claimed_now.into_iter().map(DtoValue::from).collect());
        Ok((DtoValue::map([("receive", receive_arr)]), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let st = self.players.get(&uid)?;
        let passed_idx: Vec<DtoValue> = st.passed_idx.iter().copied().map(DtoValue::from).collect();
        let claimed_floor: Vec<DtoValue> = st
            .claimed_floor_rewards
            .iter()
            .copied()
            .map(DtoValue::from)
            .collect();
        let claimed_score: Vec<DtoValue> = st
            .claimed_score_rewards
            .iter()
            .copied()
            .map(DtoValue::from)
            .collect();
        let attr_buffs: BTreeMap<String, DtoValue> = st
            .attr_buffs
            .iter()
            .map(|(k, v)| (k.to_string(), DtoValue::from(*v)))
            .collect();
        let bag_items: BTreeMap<String, DtoValue> = st
            .bag_items
            .iter()
            .map(|(k, v)| (k.to_string(), DtoValue::from(*v)))
            .collect();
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
            ("passed_idx", DtoValue::Array(passed_idx)),
            ("attr_buffs", DtoValue::Map(attr_buffs)),
            ("claimed_floor_rewards", DtoValue::Array(claimed_floor)),
            ("claimed_score_rewards", DtoValue::Array(claimed_score)),
            ("bag_items", DtoValue::Map(bag_items)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, val: &DtoValue) {
        let Some(m) = val.as_map() else {
            return;
        };
        let mut st = BabelPlayerState::default();
        if let Some(v) = m.get("floor").and_then(DtoValue::as_u32) {
            st.floor = v;
        }
        if let Some(v) = m.get("last_max_floor").and_then(DtoValue::as_u32) {
            st.last_max_floor = v;
        }
        if let Some(v) = m.get("attack_num").and_then(DtoValue::as_u32) {
            st.attack_num = v;
        }
        if let Some(v) = m.get("buy_attack_num").and_then(DtoValue::as_u32) {
            st.buy_attack_num = v;
        }
        if let Some(v) = m.get("unused_buy_num").and_then(DtoValue::as_u32) {
            st.unused_buy_num = v;
        }
        if let Some(v) = m.get("score").and_then(DtoValue::as_u32) {
            st.score = v;
        }
        if let Some(v) = m.get("pass_tag").and_then(DtoValue::as_u32) {
            st.pass_tag = v;
        }
        if let Some(v) = m.get("idx").and_then(DtoValue::as_u32) {
            st.idx = v;
        }
        if let Some(v) = m.get("is_sweep").and_then(DtoValue::as_u32) {
            st.is_sweep = v;
        }
        if let Some(v) = m.get("is_over").and_then(DtoValue::as_u32) {
            st.is_over = v;
        }
        if let Some(arr) = m.get("passed_idx").and_then(DtoValue::as_array) {
            for v in arr {
                if let Some(id) = v.as_u32() {
                    st.passed_idx.insert(id);
                }
            }
        }
        if let Some(bm) = m.get("attr_buffs").and_then(DtoValue::as_map) {
            for (k, v) in bm {
                if let (Ok(id), Some(n)) = (k.parse::<u32>(), v.as_u32()) {
                    st.attr_buffs.insert(id, n);
                }
            }
        }
        if let Some(arr) = m.get("claimed_floor_rewards").and_then(DtoValue::as_array) {
            for v in arr {
                if let Some(id) = v.as_u32() {
                    st.claimed_floor_rewards.insert(id);
                }
            }
        }
        if let Some(arr) = m.get("claimed_score_rewards").and_then(DtoValue::as_array) {
            for v in arr {
                if let Some(id) = v.as_u32() {
                    st.claimed_score_rewards.insert(id);
                }
            }
        }
        if let Some(bm) = m.get("bag_items").and_then(DtoValue::as_map) {
            for (k, v) in bm {
                if let (Ok(id), Some(n)) = (k.parse::<u32>(), v.as_u32()) {
                    st.bag_items.insert(id, n);
                }
            }
        }
        self.players.insert(uid, st);
    }
}

// ============================================================================
// Section 2.4: Dota / Trial Tower & Purgatory (`dota.*`, `tmDota.*`, `purgatory.*`, `tmPurgatory.*`)
// ============================================================================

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
    pub top_claimed_rank_days: BTreeSet<u64>,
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
            top_claimed_rank_days: BTreeSet::new(),
        }
    }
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
        (1, 1) => (50_000u64, 500u64),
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
    let mut out = vec![RewardEntry::TowerCoin(tower_coin)];
    if treasure_coin > 0 {
        out.push(RewardEntry::TmTreasureCoin(treasure_coin));
    }
    out
}

/// Trial Tower & Purgatory Engine (`DotaData.lua`, `DotaProxy.lua` Main & TM, `timeMachine_dota_*.json`).
#[derive(Debug, Clone, Default)]
pub struct DotaTowerEngine {
    pub(super) players: BTreeMap<u64, DotaPlayerState>,
}

impl DotaTowerEngine {
    pub const MAX_NORMAL_LAYER: u32 = 270;
    pub const MAX_TM_NORMAL_LAYER: u32 = 310;
    pub const DEFEAT_LIMIT: u32 = 10;

    pub fn max_normal_layer(&self, uid: u64) -> u32 {
        self.players
            .get(&uid)
            .map_or(0, |st| st.normal_max_layer)
    }

    /// Returns `dota.getInfo` / `tmDota.getInfo` matching `DotaData:parseData` (`DotaData.lua:136-166`).
    pub fn get_info(&mut self, uid: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        let normal_lives = (Self::DEFEAT_LIMIT + st.normal_buy_attack_num)
            .saturating_sub(st.defeat_num + st.normal_buy_attack_num_used);
        let elite_lives = (3 + st.elite_buy_attack_num).saturating_sub(st.elite_attack_num);
        let purgatory_lives = (3 + st.purgatory_buy_time).saturating_sub(st.purgatory_attack_time);
        let has_rank_reward = st.normal_max_layer > 0 && st.top_claimed_rank_days.is_empty();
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

    /// Starts a Trial Tower or Purgatory battle (`dota.attack`, `dota.attackElite`, `purgatory.attackPurgatory`),
    /// returning Type A `serverData`.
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

    /// Starts a Tháp Ma Hồn battle for `mode`:
    /// - `0` = Normal (`dota_monster`, `strongh_id = 10_000 + layer_id`, floors `1..=270` / `310` TM)
    /// - `1` = Elite (`dota_elite`, `strongh_id = 20_000 + layer_id`, floors `1..=36`)
    /// - `2` = Purgatory (`dota_purgatory`, `strongh_id = 30_000 + layer_id`, floors `1..=27`)
    pub fn attack_mode(
        &mut self,
        player: &PlayerState,
        mode: u32,
        raw_layer_id: u32,
        is_tm: bool,
        copy_engine: &mut CopyCampaignEngine,
    ) -> Result<DtoValue, &'static str> {
        let (base_strongh, max_layer) = match mode {
            1 => (20_000u32, 36u32),
            2 => (30_000u32, 26u32),
            _ => (
                10_000u32,
                if is_tm {
                    Self::MAX_TM_NORMAL_LAYER
                } else {
                    Self::MAX_NORMAL_LAYER
                },
            ),
        };
        let layer_id = if raw_layer_id > base_strongh && raw_layer_id <= base_strongh + max_layer {
            raw_layer_id - base_strongh
        } else {
            raw_layer_id
        };
        if layer_id == 0 || layer_id > max_layer {
            return Err("invalid_tower_layer");
        }
        let st = self.players.entry(player.uid).or_default();
        match mode {
            1 => {
                let lives = (3 + st.elite_buy_attack_num).saturating_sub(st.elite_attack_num);
                if lives == 0 {
                    return Err("dota_no_lives");
                }
                st.elite_cur_layer = layer_id;
            }
            2 => {
                let lives =
                    (3 + st.purgatory_buy_time).saturating_sub(st.purgatory_attack_time);
                if lives == 0 {
                    return Err("dota_no_lives");
                }
                st.purgatory_last_layer = layer_id;
            }
            _ => {
                let lives = (Self::DEFEAT_LIMIT + st.normal_buy_attack_num)
                    .saturating_sub(st.defeat_num + st.normal_buy_attack_num_used);
                if lives == 0 {
                    return Err("dota_no_lives");
                }
                st.normal_max_attack_layer = st.normal_max_attack_layer.max(layer_id);
            }
        }

        let strongh_id = base_strongh + layer_id;
        let monster_lv = match mode {
            1 => (layer_id * 5).max(5),
            2 => (layer_id * 8).max(20),
            _ => layer_id.max(1),
        };
        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(player);
        let t2 = build_stage_team2_for_realm(strongh_id, 93_000_001, monster_lv, is_tm);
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
            player.fight_force(),
            player.dress_id,
        );
        let guard_name = match mode {
            1 => format!("Tháp Tinh Anh {layer_id}"),
            2 => format!("Tháp Luyện Ngục {layer_id}"),
            _ => format!("Tháp Ma Hồn Tầng {layer_id}"),
        };
        let u2 = build_user_battle_dto(
            0,
            &guard_name,
            monster_lv,
            0,
            squad_fight_force(&t2),
            0,
        );
        let extra_monsters = build_stage_extra_monsters(strongh_id, &t1, monster_lv);
        let sim = simulate_battle_with_extra(
            brid,
            false,
            &t1,
            &t2,
            u1,
            u2,
            &drops,
            extra_monsters,
        );
        let server_dto = sim.server_attack_dto.clone();
        copy_engine.record_battle(sim);
        Ok(server_dto)
    }

    /// Settles a Trial Tower / Elite / Purgatory floor (`dota.battleResult`, `dota.passElite`, `purgatory.passPurgatory`).
    /// `mode`: `0` = Normal, `1` = Elite, `2` = Purgatory.
    pub fn pass(
        &mut self,
        player: &mut PlayerState,
        mode: u32,
        layer_id: u32,
        is_win: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if layer_id == 0 {
            return Err("invalid_tower_layer");
        }
        if !is_win {
            let st = self.players.entry(player.uid).or_default();
            if mode == 0 {
                st.defeat_num += 1;
            }
            return Ok((DtoValue::from("fail"), Vec::new()));
        }
        let mut staged_st = self.players.get(&player.uid).cloned().unwrap_or_default();
        match mode {
            0 => {
                staged_st.normal_layer = staged_st.normal_layer.max(layer_id);
                staged_st.normal_max_layer = staged_st.normal_max_layer.max(layer_id);
                staged_st.is_open = 0;
            }
            1 => {
                staged_st.elite_attack_num += 1;
                staged_st.elite_cur_layer = layer_id;
                staged_st.elite_max_layer = staged_st.elite_max_layer.max(layer_id);
            }
            _ => {
                staged_st.purgatory_attack_time += 1;
                staged_st.purgatory_last_layer = layer_id;
                staged_st.purgatory_max_layer = staged_st.purgatory_max_layer.max(layer_id);
            }
        }
        let mut pushes = grant_rewards_to_player(
            player,
            &[
                RewardEntry::Copper(50_000 + i64::from(layer_id) * 5_000),
                RewardEntry::Item { tid: 17002, qty: 1 },
            ],
            now_ts,
        )?;
        self.players.insert(player.uid, staged_st);
        if let Some(field) = player.add_currency_by_price_type(10, 500 + u64::from(layer_id) * 50) {
            pushes.push(PlayerState::build_user_update_push([field], now_ts));
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    /// Opens a chest floor in Trial Tower (`dota.openBox` / `tmDota.openBox`).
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
        let mut staged_st = self.players.get(&player.uid).cloned().unwrap_or_default();
        staged_st.is_open = 1;
        staged_st.normal_layer = (staged_st.normal_layer + 1).min(max_layer);
        staged_st.normal_max_layer = staged_st.normal_max_layer.max(staged_st.normal_layer);
        let mut pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Gold(30), RewardEntry::Item { tid: 30002, qty: 1 }],
            now_ts,
        )?;
        self.players.insert(player.uid, staged_st);
        if let Some(field) = player.add_currency_by_price_type(10, 1_000) {
            pushes.push(PlayerState::build_user_update_push([field], now_ts));
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    /// Sweeps Trial Tower / Elite / Purgatory (`dota.sweep`, `dota.sweepElite`, `purgatory.sweepPurgatory`).
    pub fn sweep(
        &mut self,
        player: &mut PlayerState,
        mode: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let mut staged_st = self.players.get(&player.uid).cloned().unwrap_or_default();
        match mode {
            0 => {
                if staged_st.normal_layer >= staged_st.normal_max_layer {
                    return Err("nothing_to_sweep");
                }
                staged_st.normal_layer += 1;
            }
            1 => {
                if staged_st.elite_max_layer == 0 {
                    return Err("nothing_to_sweep");
                }
                staged_st.elite_attack_num += 1;
            }
            _ => {
                if staged_st.purgatory_max_layer == 0 {
                    return Err("nothing_to_sweep");
                }
                staged_st.purgatory_attack_time += 1;
            }
        }
        let mut pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(60_000)], now_ts)?;
        self.players.insert(player.uid, staged_st);
        if let Some(field) = player.add_currency_by_price_type(10, 500) {
            pushes.push(PlayerState::build_user_update_push([field], now_ts));
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    /// Resets Normal Trial Tower back to floor 0 (`dota.reset` / `tmDota.reset`).
    pub fn reset(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let st = self.players.entry(player.uid).or_default();
        let cost = if st.normal_reset_num == 0 { 0i64 } else { 50i64 };
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        player.gold -= cost;
        st.normal_reset_num += 1;
        st.normal_layer = 0;
        st.defeat_num = 0;
        st.is_open = 0;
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

    /// Buys extra attempts (`mode`: `0` = Normal, `1` = Elite, `2` = Purgatory).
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
        let unit_cost = match mode {
            0 => 50i64,
            1 => 30i64,
            _ => 100i64,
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
        let pushes = vec![PlayerState::build_user_update_push(
            [("gold", DtoValue::from(player.gold))],
            now_ts,
        )];
        Ok((DtoValue::from("ok"), pushes))
    }

    /// Quick-sweeps Normal Trial Tower from `normal_layer` up to `normal_max_layer`
    /// (`dota.sweepNormalTowerQuick`, `DotaProxy.lua:479-540`).
    pub fn quick_sweep(
        &mut self,
        player: &mut PlayerState,
        is_tm: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let max_cap = if is_tm {
            Self::MAX_TM_NORMAL_LAYER
        } else {
            Self::MAX_NORMAL_LAYER
        };
        let mut staged_st = self.players.get(&player.uid).cloned().unwrap_or_default();
        if staged_st.normal_layer >= staged_st.normal_max_layer {
            return Err("nothing_to_sweep");
        }
        let target = staged_st.normal_max_layer.min(max_cap);
        let mut total_copper: i64 = 0;
        let mut total_tower_coin: u64 = 0;
        let mut box_count: u32 = 0;
        for floor in (staged_st.normal_layer + 1)..=target {
            total_copper += 50_000 + i64::from(floor) * 5_000;
            total_tower_coin += 500 + u64::from(floor) * 50;
            if floor % 5 == 0 {
                box_count += 1;
            }
        }
        staged_st.normal_layer = target;
        staged_st.is_open = 0;

        let mut rewards = vec![RewardEntry::Copper(total_copper)];
        if box_count > 0 {
            rewards.push(RewardEntry::Item {
                tid: 19_178,
                qty: box_count * 10,
            });
        }
        let mut pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.players.insert(player.uid, staged_st);
        if let Some(field) = player.add_currency_by_price_type(10, total_tower_coin) {
            pushes.push(PlayerState::build_user_update_push([field], now_ts));
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    /// One-key sweeps Time Machine Normal Trial Tower (`tmDota.oneKeySweepNormalTower`,
    /// `DotaProxy.lua:492-530` in `game_TM`), returning `{ dota_reward, box_reward, layer }`.
    pub fn one_key_sweep_normal_tower(
        &mut self,
        player: &mut PlayerState,
        is_tm: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let max_cap = if is_tm {
            Self::MAX_TM_NORMAL_LAYER
        } else {
            Self::MAX_NORMAL_LAYER
        };
        let mut staged_st = self.players.get(&player.uid).cloned().unwrap_or_default();
        let start_layer = staged_st.normal_layer;
        let end_layer = if staged_st.normal_layer < staged_st.normal_max_layer {
            staged_st.normal_max_layer.min(max_cap)
        } else if staged_st.normal_layer < max_cap {
            (staged_st.normal_layer + 5).min(max_cap)
        } else {
            return Err("nothing_to_sweep");
        };

        let mut total_copper: i64 = 0;
        let mut total_tower_coin: u64 = 0;
        let mut box_key_qty: u32 = 0;
        for floor in (start_layer + 1)..=end_layer {
            total_copper += 50_000 + i64::from(floor) * 5_000;
            total_tower_coin += 500 + u64::from(floor) * 50;
            if floor % 5 == 0 {
                box_key_qty += 20;
            }
        }
        staged_st.normal_layer = end_layer;
        staged_st.normal_max_layer = staged_st.normal_max_layer.max(end_layer);
        staged_st.normal_max_attack_layer = staged_st.normal_max_attack_layer.max(end_layer);
        staged_st.is_open = 0;

        let dota_entries = vec![
            RewardEntry::TowerCoin(total_tower_coin),
            RewardEntry::Copper(total_copper),
        ];
        let box_entries: Vec<RewardEntry> = if box_key_qty > 0 {
            vec![RewardEntry::Item {
                tid: 19_178,
                qty: box_key_qty,
            }]
        } else {
            Vec::new()
        };
        let mut all_grants = dota_entries.clone();
        all_grants.extend(box_entries.iter().copied());
        let pushes = grant_rewards_to_player(player, &all_grants, now_ts)?;
        self.players.insert(player.uid, staged_st);

        let dota_reward_dto: Vec<DtoValue> = dota_entries
            .into_iter()
            .map(RewardEntry::to_triplet_dto)
            .collect();
        let box_reward_dto: Vec<DtoValue> = box_entries
            .into_iter()
            .map(RewardEntry::to_triplet_dto)
            .collect();
        let ret = DtoValue::map([
            ("dota_reward", DtoValue::Array(dota_reward_dto)),
            ("box_reward", DtoValue::Array(box_reward_dto)),
            ("layer", DtoValue::from(end_layer)),
        ]);
        Ok((ret, pushes))
    }

    // --- Time Machine Trial Tower Ranking (`timeMachineDotaTop.*`) ---

    /// Returns `timeMachineDotaTop.getInfo` (`DotaProxy.lua:447-465` & `DotaData.lua:203-206`).
    pub fn top_get_info(&mut self, uid: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        DtoValue::map([
            ("err", DtoValue::from("ok")),
            ("curStage", DtoValue::from(1u32)),
            ("isRecDay", DtoValue::from(st.top_is_rec_day)),
        ])
    }

    /// Returns `timeMachineDotaTop.getLayerRank` (`DotaProxy.lua:367-381`, `DotaRankPanel.lua:335-337`, `RankUserCell.lua`).
    pub fn top_get_layer_rank(
        &mut self,
        player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> DtoValue {
        let _ = self.players.entry(player.uid).or_default();
        let server_num = parse_server_id_num(&player.server_id);
        let mut entries: Vec<(u64, String, u32, u64, u32, u32, String)> = all_players
            .values()
            .map(|p| {
                let layer = self.players.get(&p.uid).map_or(0, |s| s.normal_max_layer);
                (
                    p.uid,
                    p.uname.clone(),
                    layer,
                    p.fight_force(),
                    p.utid.max(1),
                    p.dress_id,
                    p.pid.clone(),
                )
            })
            .collect();
        entries.sort_by(|a, b| b.2.cmp(&a.2).then_with(|| b.3.cmp(&a.3)));

        let mut self_rank = 0u32;
        let mut rank_list = Vec::with_capacity(entries.len().min(50));
        for (idx, (uid, uname, layer, fc, utid, dress_id, pid)) in
            entries.into_iter().take(50).enumerate()
        {
            let r = (idx + 1) as u32;
            if uid == player.uid {
                self_rank = r;
            }
            let mut row = vec![
                ("rank", DtoValue::from(r)),
                ("server_id", DtoValue::from(server_num)),
                ("uid", DtoValue::from(uid)),
                ("pid", DtoValue::from(pid)),
                ("uname", DtoValue::from(uname)),
                ("guild_name", DtoValue::from("")),
                ("layer", DtoValue::from(layer)),
                ("fight_force", DtoValue::from(fc)),
                ("utid", DtoValue::from(utid)),
                ("quality", DtoValue::from(5u32)),
                ("avatar_id", DtoValue::from(utid)),
                ("title_id", DtoValue::from(0u32)),
            ];
            if dress_id > 0 {
                row.push(("dress_id", DtoValue::from(dress_id)));
            }
            rank_list.push(DtoValue::map(row));
        }

        let my_layer = self
            .players
            .get(&player.uid)
            .map_or(0, |s| s.normal_max_layer);
        let mut self_row = vec![
            ("uname", DtoValue::from(player.uname.as_str())),
            ("guild_name", DtoValue::from("")),
            ("layer", DtoValue::from(my_layer)),
            ("fight_force", DtoValue::from(player.fight_force())),
            ("rank", DtoValue::from(self_rank)),
            ("utid", DtoValue::from(normalize_protagonist_utid(player.utid, player.uid))),
            ("quality", DtoValue::from(5u32)),
            ("avatar_id", DtoValue::from(normalize_protagonist_utid(player.utid, player.uid))),
            ("title_id", DtoValue::from(0u32)),
        ];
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

    /// Returns `timeMachineDotaTop.getRankHistory` (`DotaProxy.lua:383-399` & `RankAccountCell.lua`).
    pub fn top_get_rank_history(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.players.entry(uid).or_default();
        let mut history = Vec::new();
        let yesterday_ts = (now_ts / 86_400).saturating_sub(1) * 86_400;
        if st.normal_max_layer > 0 || !st.top_claimed_rank_days.is_empty() {
            let claimed = st.top_claimed_rank_days.contains(&yesterday_ts);
            history.push(DtoValue::map([
                ("activityDay", DtoValue::from(yesterday_ts)),
                ("layer", DtoValue::from(st.normal_max_layer.max(1))),
                ("rank", DtoValue::from(1u32)),
                ("teamType", DtoValue::from(1u32)),
                ("isRewardRec", DtoValue::from(claimed)),
            ]));
        }
        DtoValue::map([
            ("err", DtoValue::from("ok")),
            ("rankInfo", DtoValue::Array(history)),
        ])
    }

    /// Claims daily Tower Rank free gift (`timeMachineDotaTop.recTodayReward`, `DotaProxy.lua:401-421`).
    pub fn top_rec_today_reward(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if self.players.get(&player.uid).is_some_and(|st| st.top_is_rec_day == 1) {
            return Ok((DtoValue::from("received"), Vec::new()));
        }
        let pushes = grant_rewards_to_player(player, &[RewardEntry::TowerCoin(10_000)], now_ts)?;
        self.players.entry(player.uid).or_default().top_is_rec_day = 1;
        Ok((DtoValue::from("ok"), pushes))
    }

    /// Claims Tower Rank history settlement reward (`timeMachineDotaTop.recRankReward`, `DotaProxy.lua:423-445`).
    pub fn top_rec_rank_reward(
        &mut self,
        player: &mut PlayerState,
        activity_day: u64,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let day = if activity_day == 0 {
            (now_ts / 86_400).saturating_sub(1) * 86_400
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
        let rewards = dota_rank_rewards_for(1, 1);
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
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
            && st.elite_max_layer == 0
            && st.purgatory_max_layer == 0
            && st.top_is_rec_day == 0
            && st.top_claimed_rank_days.is_empty()
        {
            return None;
        }
        let claimed: Vec<DtoValue> = st
            .top_claimed_rank_days
            .iter()
            .copied()
            .map(DtoValue::from)
            .collect();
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
            ("purgatory_max_layer", DtoValue::from(st.purgatory_max_layer)),
            ("purgatory_buy_time", DtoValue::from(st.purgatory_buy_time)),
            (
                "purgatory_attack_time",
                DtoValue::from(st.purgatory_attack_time),
            ),
            ("purgatory_last_layer", DtoValue::from(st.purgatory_last_layer)),
            ("top_is_rec_day", DtoValue::from(st.top_is_rec_day)),
            ("top_claimed_days", DtoValue::Array(claimed)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else {
            return;
        };
        let st = self.players.entry(uid).or_default();
        st.normal_layer = m.get("normal_layer").and_then(DtoValue::as_u32).unwrap_or(0);
        st.normal_max_layer = m
            .get("normal_max_layer")
            .and_then(DtoValue::as_u32)
            .unwrap_or(0);
        st.normal_max_attack_layer = m
            .get("normal_max_attack_layer")
            .and_then(DtoValue::as_u32)
            .unwrap_or(0);
        st.is_open = m.get("is_open").and_then(DtoValue::as_u32).unwrap_or(0);
        st.defeat_num = m.get("defeat_num").and_then(DtoValue::as_u32).unwrap_or(0);
        st.normal_reset_num = m
            .get("normal_reset_num")
            .and_then(DtoValue::as_u32)
            .unwrap_or(0);
        st.normal_buy_attack_num = m
            .get("normal_buy_attack_num")
            .and_then(DtoValue::as_u32)
            .unwrap_or(0);
        st.normal_buy_attack_num_used = m
            .get("normal_buy_attack_num_used")
            .and_then(DtoValue::as_u32)
            .unwrap_or(0);
        st.elite_attack_num = m
            .get("elite_attack_num")
            .and_then(DtoValue::as_u32)
            .unwrap_or(0);
        st.elite_max_layer = m
            .get("elite_max_layer")
            .and_then(DtoValue::as_u32)
            .unwrap_or(0);
        st.elite_buy_attack_num = m
            .get("elite_buy_attack_num")
            .and_then(DtoValue::as_u32)
            .unwrap_or(0);
        st.elite_cur_layer = m
            .get("elite_cur_layer")
            .and_then(DtoValue::as_u32)
            .unwrap_or(1);
        st.purgatory_max_layer = m
            .get("purgatory_max_layer")
            .and_then(DtoValue::as_u32)
            .unwrap_or(0);
        st.purgatory_buy_time = m
            .get("purgatory_buy_time")
            .and_then(DtoValue::as_u32)
            .unwrap_or(0);
        st.purgatory_attack_time = m
            .get("purgatory_attack_time")
            .and_then(DtoValue::as_u32)
            .unwrap_or(0);
        st.purgatory_last_layer = m
            .get("purgatory_last_layer")
            .and_then(DtoValue::as_u32)
            .unwrap_or(1);
        st.top_is_rec_day = m
            .get("top_is_rec_day")
            .and_then(DtoValue::as_u32)
            .unwrap_or(0);
        if let Some(arr) = m.get("top_claimed_days").and_then(DtoValue::as_array) {
            st.top_claimed_rank_days = arr.iter().filter_map(DtoValue::as_u64).collect();
        }
    }
}

// ============================================================================
// Section 2.5: Awake Copy, World Boss / Fiend / Rebel, Discover, Devil & Soaring
// ============================================================================

/// Awake Copy Co-op Engine (`AwakeCopyData.lua`, `awakeCopy.*`, `team.*`).
#[derive(Debug, Clone, Default)]
pub struct AwakeCopyEngine {
    pub(super) passed: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) left_attack_num: BTreeMap<u64, u32>,
    pub(super) left_help_num: BTreeMap<u64, u32>,
    pub(super) buy_num: BTreeMap<u64, u32>,
}

impl AwakeCopyEngine {
    /// Returns `awakeCopy.getAwakeCopyInfo` / `tmAwakeCopy.getAwakeCopyInfo` (`AwakeCopyData.lua:90-102`).
    pub fn get_info(&mut self, uid: u64) -> DtoValue {
        let pass_arr: Vec<DtoValue> = self
            .passed
            .entry(uid)
            .or_default()
            .iter()
            .copied()
            .map(DtoValue::from)
            .collect();
        let atk = *self.left_attack_num.entry(uid).or_insert(3);
        let help = *self.left_help_num.entry(uid).or_insert(3);
        let buy = *self.buy_num.entry(uid).or_insert(0);
        DtoValue::map([
            ("pass_str", DtoValue::Array(pass_arr)),
            ("last_attack_num", DtoValue::from(atk)),
            ("last_help_num", DtoValue::from(help)),
            ("buy_num", DtoValue::from(buy)),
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
        let cur_atk = self.left_attack_num.get(&player.uid).copied().unwrap_or(3);
        if cur_atk == 0 {
            return Err("awake_copy_no_attempts");
        }

        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(player);
        let awake_row = gserver_data::authentic_mode("awake", copy_id);
        let t2 = match awake_row {
            Some(row) if !row.monsters.is_empty() => {
                build_authentic_mode_team2(&row.monsters, 94_000_001, player.level.max(1), 101_011)
            }
            _ => build_stage_team2(copy_id, 94_000_001, player.level.max(1)),
        };
        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            player.fight_force(),
            player.dress_id,
        );
        let boss_name = awake_row
            .map(|r| r.extra.as_str())
            .filter(|s| !s.is_empty())
            .unwrap_or("Giác Tỉnh Thủ Lĩnh");
        let u2 = build_user_battle_dto(0, boss_name, player.level.max(1), 0, 10_000, 0);
        let sim = simulate_battle(brid, false, &t1, &t2, u1, u2, &[]);
        let report_blob = sim.to_amf3_report_bytes();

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
        copy_engine.record_battle(sim);
        *self.left_attack_num.entry(player.uid).or_insert(3) = cur_atk - 1;
        self.passed
            .entry(player.uid)
            .or_default()
            .insert(copy_id.max(1));
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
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
        let cur_buy = self.buy_num.get(&player.uid).copied().unwrap_or(0);
        let cur_left = self.left_attack_num.get(&player.uid).copied().unwrap_or(3);
        let new_buy = cur_buy.checked_add(count).ok_or("buy_limit_reached")?;
        let new_left = cur_left.checked_add(count).ok_or("buy_limit_reached")?;
        player.gold -= cost;
        self.buy_num.insert(player.uid, new_buy);
        self.left_attack_num.insert(player.uid, new_left);
        let pushes = vec![PlayerState::build_user_update_push(
            [("gold", DtoValue::from(player.gold))],
            now_ts,
        )];
        Ok((DtoValue::from("ok"), pushes))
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
        let mut root = BTreeMap::new();
        root.insert("passed".into(), DtoValue::Array(passed));
        if let Some(v) = left_atk {
            root.insert("left_attack_num".into(), DtoValue::from(v));
        }
        if let Some(v) = left_help {
            root.insert("left_help_num".into(), DtoValue::from(v));
        }
        if let Some(v) = buy {
            root.insert("buy_num".into(), DtoValue::from(v));
        }
        Some(DtoValue::Map(root))
    }

    pub fn import_player_state(&mut self, uid: u64, val: &DtoValue) {
        let Some(m) = val.as_map() else {
            return;
        };
        if let Some(arr) = m.get("passed").and_then(DtoValue::as_array) {
            let entry = self.passed.entry(uid).or_default();
            for v in arr {
                if let Some(id) = v.as_u32() {
                    entry.insert(id);
                }
            }
        }
        if let Some(v) = m.get("left_attack_num").and_then(DtoValue::as_u32) {
            self.left_attack_num.insert(uid, v);
        }
        if let Some(v) = m.get("left_help_num").and_then(DtoValue::as_u32) {
            self.left_help_num.insert(uid, v);
        }
        if let Some(v) = m.get("buy_num").and_then(DtoValue::as_u32) {
            self.buy_num.insert(uid, v);
        }
    }
}

