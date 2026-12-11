use std::collections::{BTreeMap, BTreeSet};

use super::*;
use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::{BagState, PlayerState};
use crate::protocol::{DtoValue, PushPacket};

#[derive(Debug, Clone)]
pub struct RebelInstance {
    pub id: u64,
    pub finder_uid: u64,
    pub tid: u32,
    pub level: u32,
    pub hp: i64,
    pub max_hp: i64,
    pub begin_time: u64,
    pub killer: u64,
    pub atk_count: u32,
    pub die_time: u64,
}

impl RebelInstance {
    fn to_dto(&self) -> DtoValue {
        DtoValue::map([
            ("id", DtoValue::from(self.id)),
            ("uid", DtoValue::from(self.finder_uid)),
            ("tid", DtoValue::from(self.tid)),
            ("level", DtoValue::from(self.level)),
            ("hp", DtoValue::from(self.hp.max(0))),
            ("maxHp", DtoValue::from(self.max_hp.max(1))),
            ("begin_time", DtoValue::from(self.begin_time)),
            ("killer", DtoValue::from(self.killer)),
            ("atk_count", DtoValue::from(self.atk_count)),
            ("die_time", DtoValue::from(self.die_time)),
            ("is_share", DtoValue::from(0u32)),
            ("can_thank", DtoValue::from(0u32)),
            ("find_reward_time", DtoValue::from(0u64)),
            ("kill_reward_time", DtoValue::from(0u64)),
            ("thank_time", DtoValue::from(0u64)),
            (
                "va_reward",
                DtoValue::map([
                    ("find_drop", DtoValue::Map(BTreeMap::new())),
                    ("kill_drop", DtoValue::Map(BTreeMap::new())),
                ]),
            ),
        ])
    }
}

#[derive(Debug, Clone)]
pub struct RebelPlayerState {
    pub atk_count: u32,
    pub use_count: u32,
    pub damage: u64,
    pub max_damage: u64,
    pub share_count: u32,
    pub attack_share_count: u32,
    pub last_recovery_time: u64,
    pub damage_reward_claimed: BTreeSet<u32>,
}

impl Default for RebelPlayerState {
    fn default() -> Self {
        Self {
            atk_count: 10,
            use_count: 0,
            damage: 0,
            max_damage: 0,
            share_count: 0,
            attack_share_count: 0,
            last_recovery_time: 0,
            damage_reward_claimed: BTreeSet::new(),
        }
    }
}

pub const REBEL_RECOVER_SECS: u64 = 3_600;

pub const fn rebel_attack_limit_for_level(level: u32) -> u32 {
    match level {
        0..=44 => 10,
        45..=49 => 11,
        50..=54 => 12,
        55..=59 => 13,
        60..=64 => 14,
        65..=69 => 16,
        70..=74 => 18,
        75..=79 => 20,
        80..=84 => 22,
        85..=89 => 24,
        90..=100 => 26,
        101..=110 => 28,
        _ => 30,
    }
}

#[derive(Debug, Clone)]
pub struct WorldBossAndRebelEngine {
    pub boss_max_hp: i64,
    pub boss_cur_hp: i64,
    pub fiend_max_hp: i64,
    pub fiend_cur_hp: i64,
    pub(super) boss_damage: BTreeMap<u64, u64>,
    pub(super) boss_attack_num: BTreeMap<u64, u32>,
    pub(super) boss_last_attack_time: BTreeMap<u64, u64>,
    pub(super) boss_open_box_day: BTreeMap<u64, u64>,
    pub(super) boss_open_box_num: BTreeMap<u64, u32>,
    pub(super) fiend_open_box_day: BTreeMap<u64, u64>,
    pub(super) rebel_players: BTreeMap<u64, RebelPlayerState>,
    pub(super) active_rebels: BTreeMap<u64, Vec<RebelInstance>>,
}

impl Default for WorldBossAndRebelEngine {
    fn default() -> Self {
        Self::new()
    }
}

impl WorldBossAndRebelEngine {
    pub fn new() -> Self {
        Self {
            boss_max_hp: 10_000_000,
            boss_cur_hp: 10_000_000,
            fiend_max_hp: 5_000_000,
            fiend_cur_hp: 5_000_000,
            boss_damage: BTreeMap::new(),
            boss_attack_num: BTreeMap::new(),
            boss_last_attack_time: BTreeMap::new(),
            boss_open_box_day: BTreeMap::new(),
            boss_open_box_num: BTreeMap::new(),
            fiend_open_box_day: BTreeMap::new(),
            rebel_players: BTreeMap::new(),
            active_rebels: BTreeMap::new(),
        }
    }

    fn compute_recovered_rebel_tokens(
        cur_atk: u32,
        last_rec: u64,
        player_level: u32,
        now_ts: u64,
    ) -> (u32, u64) {
        let max_atk = rebel_attack_limit_for_level(player_level);
        if last_rec == 0 || last_rec > now_ts || cur_atk >= max_atk {
            return (cur_atk, now_ts);
        }
        let ticks = (now_ts.saturating_sub(last_rec) / REBEL_RECOVER_SECS) as u32;
        if ticks > 0 {
            let next_atk = cur_atk.saturating_add(ticks).min(max_atk);
            let next_ts = if next_atk >= max_atk {
                now_ts
            } else {
                last_rec.saturating_add(u64::from(ticks) * REBEL_RECOVER_SECS)
            };
            (next_atk, next_ts)
        } else {
            (cur_atk, last_rec)
        }
    }

    fn normalize_rebel_recovery(st: &mut RebelPlayerState, player_level: u32, now_ts: u64) {
        let (atk, ts) = Self::compute_recovered_rebel_tokens(
            st.atk_count,
            st.last_recovery_time,
            player_level,
            now_ts,
        );
        st.atk_count = atk;
        st.last_recovery_time = ts;
    }

    fn build_rebel_squad_for_tid(tid: u32, rebel_lv: u32) -> Vec<CombatUnit> {
        let row_id = ((tid.saturating_sub(1)) % 48) + 1;
        match gserver_data::authentic_mode("rebel", row_id) {
            Some(row) if !row.monsters.is_empty() => {
                build_authentic_mode_team2(&row.monsters, 95_000_001, rebel_lv, 16_010_111)
            }
            _ => {
                let dyn_id = 16_000_000u64 + u64::from(row_id) * 10_000 + 111;
                vec![CombatUnit::monster(95_000_001, dyn_id, 0, rebel_lv)]
            }
        }
    }

    fn ensure_player_rebels(
        &mut self,
        player: &PlayerState,
        now_ts: u64,
    ) -> &mut Vec<RebelInstance> {
        let rebel_lv = player.level.max(30);
        let begin_ts = if now_ts > 0 {
            now_ts
        } else {
            self.rebel_players
                .get(&player.uid)
                .map(|s| s.last_recovery_time)
                .filter(|&t| t > 0)
                .unwrap_or(1_795_500_000)
        };
        let list = self.active_rebels.entry(player.uid).or_default();
        if list.is_empty() || list.iter().all(|r| r.hp <= 0) {
            list.clear();
            list.reserve(3);
            for slot_idx in 0..3u32 {
                let tid = slot_idx + 1;
                let squad = Self::build_rebel_squad_for_tid(tid, rebel_lv);
                let total_hp: i64 = squad
                    .iter()
                    .map(|u| u.max_hp.max(1))
                    .sum::<i64>()
                    .max(10_000);
                list.push(RebelInstance {
                    id: if slot_idx == 0 {
                        1
                    } else {
                        player.uid.saturating_mul(10) + u64::from(tid)
                    },
                    finder_uid: player.uid,
                    tid,
                    level: rebel_lv,
                    hp: total_hp,
                    max_hp: total_hp,
                    begin_time: begin_ts,
                    killer: 0,
                    atk_count: 0,
                    die_time: 0,
                });
            }
        } else {
            for r in list.iter_mut() {
                if r.level < rebel_lv && r.hp == r.max_hp {
                    let squad = Self::build_rebel_squad_for_tid(r.tid, rebel_lv);
                    let total_hp: i64 = squad
                        .iter()
                        .map(|u| u.max_hp.max(1))
                        .sum::<i64>()
                        .max(10_000);
                    r.level = rebel_lv;
                    r.max_hp = total_hp;
                    r.hp = total_hp;
                }
            }
        }
        list
    }

    pub fn get_rebel_info(&mut self, player: &PlayerState, now_ts: u64) -> DtoValue {
        let st = self.rebel_players.entry(player.uid).or_default();
        Self::normalize_rebel_recovery(st, player.level, now_ts);
        let claimed_arr: Vec<DtoValue> = st
            .damage_reward_claimed
            .iter()
            .copied()
            .map(DtoValue::from)
            .collect();
        let last_rec = st.last_recovery_time;
        let max_damage = st.max_damage;
        let damage = st.damage;
        let use_count = st.use_count;
        let atk_count = st.atk_count;
        let share_count = st.share_count;
        let attack_share_count = st.attack_share_count;

        let rebels = self.ensure_player_rebels(player, now_ts);
        let has_alive = rebels.iter().any(|r| r.hp > 0);
        let self_rebel = rebels.first().map_or_else(
            || {
                DtoValue::map([
                    ("killer", DtoValue::from(0u64)),
                    (
                        "va_reward",
                        DtoValue::map([
                            ("find_drop", DtoValue::Map(BTreeMap::new())),
                            ("kill_drop", DtoValue::Map(BTreeMap::new())),
                        ]),
                    ),
                ])
            },
            RebelInstance::to_dto,
        );

        DtoValue::map([
            ("level_record", DtoValue::from(player.level.max(1))),
            ("have_reward", DtoValue::from(false)),
            ("max_damage", DtoValue::from(max_damage)),
            ("damage", DtoValue::from(damage)),
            ("total_exploit", DtoValue::from(damage)),
            ("use_count", DtoValue::from(use_count)),
            ("atk_count", DtoValue::from(atk_count)),
            ("last_recovery_time", DtoValue::from(last_rec)),
            ("share_count", DtoValue::from(share_count)),
            ("attack_share_count", DtoValue::from(attack_share_count)),
            ("is_have_rebel", DtoValue::from(has_alive)),
            ("self_rebel", self_rebel),
            ("damage_reward", DtoValue::Array(claimed_arr)),
        ])
    }

    pub fn enter_rebel(&mut self, player: &PlayerState) -> DtoValue {
        let rebels = self.ensure_player_rebels(player, 0);
        let mut rebel_dtos = Vec::with_capacity(rebels.len());
        for r in rebels.iter() {
            rebel_dtos.push(r.to_dto());
        }
        let extend_info = BTreeMap::from([(
            player.uid.to_string(),
            DtoValue::map([
                ("uname", DtoValue::from(player.uname.as_str())),
                (
                    "utid",
                    DtoValue::from(normalize_protagonist_utid(player.utid, player.uid)),
                ),
                ("dress_id", DtoValue::from(player.dress_id)),
                ("guild_name", DtoValue::from(player.guild_name.as_str())),
            ]),
        )]);
        let has_dmg = self
            .rebel_players
            .get(&player.uid)
            .is_some_and(|s| s.damage > 0);
        DtoValue::map([
            ("rebel", DtoValue::Array(rebel_dtos)),
            ("extendInfo", DtoValue::Map(extend_info)),
            (
                "max_damage_rank",
                DtoValue::from(if has_dmg { 1i32 } else { -1 }),
            ),
            (
                "damage_rank",
                DtoValue::from(if has_dmg { 1i32 } else { -1 }),
            ),
            ("specialTimeIndex", DtoValue::from(1u32)),
        ])
    }

    pub fn attack_rebel(
        &mut self,
        player: &mut PlayerState,
        rebel_id: u64,
        attack_mode: u32,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let cost_count = if attack_mode == 2 { 2u32 } else { 1 };
        let (cur_atk, last_rec) = self
            .rebel_players
            .get(&player.uid)
            .map_or((10, 0), |s| (s.atk_count, s.last_recovery_time));
        let (recovered_atk, _) =
            Self::compute_recovered_rebel_tokens(cur_atk, last_rec, player.level, now_ts);
        if recovered_atk < cost_count {
            return Err("not_enough_rebel_atk");
        }
        let next_atk_count = recovered_atk - cost_count;

        let rebel_lv = player.level.max(30);
        let _ = self.ensure_player_rebels(player, now_ts);
        let rebel_tid = self
            .active_rebels
            .get(&player.uid)
            .and_then(|list| {
                list.iter()
                    .find(|r| r.id == rebel_id)
                    .or_else(|| list.first())
            })
            .map_or_else(|| ((rebel_id as u32).saturating_sub(1) % 48) + 1, |r| r.tid);

        let brid = copy_engine.alloc_brid();
        let (mut t1, my_fc) = extract_player_combat_units_with_fc(player);
        if attack_mode == 2 {
            for u in &mut t1 {
                u.melee_atk = (u.melee_atk * 5) / 2;
                u.magic_atk = (u.magic_atk * 5) / 2;
                u.gen_atk = (u.gen_atk * 5) / 2;
                u.atk = (u.atk * 5) / 2;
            }
        }
        let t2 = Self::build_rebel_squad_for_tid(rebel_tid, rebel_lv);
        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            my_fc,
            player.dress_id,
        );
        let sim = simulate_battle(
            brid,
            false,
            &t1,
            &t2,
            u1,
            build_user_battle_dto(
                0,
                "Quân Phản Loạn",
                rebel_lv,
                0,
                u64::from(rebel_lv) * 600,
                0,
            ),
            &[],
        );
        let dmg = sim
            .steps
            .iter()
            .filter(|s| t1.iter().any(|u| u.hid == s.attacker_hid))
            .map(|s| s.damage.max(0) as u64)
            .sum::<u64>()
            .max(1);
        let report_blob = sim.to_amf3_report_bytes();

        let pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(15_000)], now_ts)?;
        copy_engine.record_battle(sim);
        let st = self.rebel_players.entry(player.uid).or_default();
        st.atk_count = next_atk_count;
        st.last_recovery_time = now_ts;
        st.damage = st.damage.saturating_add(dmg);
        st.max_damage = st.max_damage.max(dmg);

        let mut target_dto = DtoValue::map([
            ("id", DtoValue::from(rebel_id.max(1))),
            ("killer", DtoValue::from(player.uid)),
            ("hp", DtoValue::from(0u32)),
            ("atk_count", DtoValue::from(1u32)),
            ("die_time", DtoValue::from(now_ts)),
            ("can_thank", DtoValue::from(0u32)),
        ]);
        if let Some(list) = self.active_rebels.get_mut(&player.uid) {
            let target_idx = list.iter().position(|r| r.id == rebel_id).unwrap_or(0);
            if let Some(inst) = list.get_mut(target_idx) {
                inst.hp = (inst.hp - (dmg.min(i64::MAX as u64) as i64)).max(0);
                inst.atk_count = inst.atk_count.saturating_add(1);
                if inst.hp == 0 && inst.killer == 0 {
                    inst.killer = player.uid;
                    inst.die_time = now_ts;
                }
                target_dto = inst.to_dto();
            }
        }

        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("brid", DtoValue::from(brid)),
                ("damage", DtoValue::from(dmg)),
                ("cost_count", DtoValue::from(cost_count)),
                ("damage_rank", DtoValue::from(1u32)),
                ("max_damage_rank", DtoValue::from(1u32)),
                ("battle_record", DtoValue::Bytes(report_blob)),
                ("rebel", target_dto),
            ]),
            pushes,
        ))
    }

    pub fn buy_rebel_atk_num(
        &mut self,
        player: &mut PlayerState,
        count: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if count == 0 {
            return Err("invalid_count");
        }
        let cur = self.rebel_players.get(&player.uid);
        let new_atk = cur
            .map_or(10, |s| s.atk_count)
            .checked_add(count)
            .ok_or("buy_limit_reached")?;
        let new_use = cur
            .map_or(0, |s| s.use_count)
            .checked_add(count)
            .ok_or("buy_limit_reached")?;
        let mut pushes = Vec::with_capacity(1);
        if player.bag.count_by_tid(15007) >= count {
            let deltas = player.bag.consume_item(15007, count)?;
            if let Some(bp) = BagState::build_update_push(&deltas, now_ts) {
                pushes.push(bp);
            }
        } else {
            let cost = i64::from(count).checked_mul(5).ok_or("price_overflow")?;
            if player.gold < cost {
                return Err("not_enough_gold");
            }
            player.gold -= cost;
            pushes.push(PlayerState::build_user_update_push(
                [("gold", DtoValue::from(player.gold))],
                now_ts,
            ));
        }
        let st = self.rebel_players.entry(player.uid).or_default();
        st.atk_count = new_atk;
        st.use_count = new_use;
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn get_rebel_damage_reward(
        &mut self,
        player: &mut PlayerState,
        reward_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if reward_id == 0 {
            return Err("invalid_reward_id");
        }
        if self
            .rebel_players
            .get(&player.uid)
            .is_some_and(|s| s.damage_reward_claimed.contains(&reward_id))
        {
            return Err("already_claimed");
        }
        let rewards = [
            RewardEntry::Copper(25_000),
            RewardEntry::Item {
                tid: 17_002,
                qty: 2,
            },
        ];
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.rebel_players
            .entry(player.uid)
            .or_default()
            .damage_reward_claimed
            .insert(reward_id);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn one_key_rebel_damage_reward(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let mut to_claim = Vec::new();
        {
            let st = self.rebel_players.entry(player.uid).or_default();
            if st.damage > 0 {
                for id in 1..=20u32 {
                    if !st.damage_reward_claimed.contains(&id) {
                        to_claim.push(id);
                    }
                }
            }
        }
        if to_claim.is_empty() {
            return Err("already_claimed");
        }
        let n = to_claim.len() as i64;
        let rewards = [
            RewardEntry::Copper(25_000 * n),
            RewardEntry::Item {
                tid: 17_002,
                qty: (2 * to_claim.len()) as u32,
            },
        ];
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        let st = self.rebel_players.entry(player.uid).or_default();
        for id in to_claim {
            st.damage_reward_claimed.insert(id);
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn boss_open_box(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let day = super::utc7_day_index(now_ts);
        let same_day = self.boss_open_box_day.get(&player.uid).copied() == Some(day);
        let opened = if same_day {
            self.boss_open_box_num
                .get(&player.uid)
                .copied()
                .unwrap_or(0)
        } else {
            0
        };
        if opened >= 1 {
            return Err("already_claimed");
        }
        let rewards = [RewardEntry::Gold(50), RewardEntry::Copper(50_000)];
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.boss_open_box_day.insert(player.uid, day);
        self.boss_open_box_num.insert(player.uid, opened + 1);
        let rw_dto = DtoValue::Array(
            rewards
                .into_iter()
                .map(RewardEntry::to_triplet_dto)
                .collect(),
        );
        Ok((
            DtoValue::map([("ret", DtoValue::from("ok")), ("reward", rw_dto)]),
            pushes,
        ))
    }

    pub fn fiend_open_box(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let day = super::utc7_day_index(now_ts);
        if self.fiend_open_box_day.get(&player.uid).copied() == Some(day) {
            return Err("already_claimed");
        }
        let rewards = [RewardEntry::Gold(50), RewardEntry::Copper(50_000)];
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.fiend_open_box_day.insert(player.uid, day);
        let rw_dto = DtoValue::Array(
            rewards
                .into_iter()
                .map(RewardEntry::to_triplet_dto)
                .collect(),
        );
        Ok((
            DtoValue::map([("ret", DtoValue::from("ok")), ("reward", rw_dto)]),
            pushes,
        ))
    }

    pub fn get_boss_data(&self, player: &PlayerState, now_ts: u64) -> DtoValue {
        let atk_hp = self.boss_damage.get(&player.uid).copied().unwrap_or(0);
        DtoValue::map([
            (
                "atker",
                DtoValue::map([
                    ("uid", DtoValue::from(player.uid)),
                    ("uname", DtoValue::from(player.uname.as_str())),
                    ("rank", DtoValue::from(u32::from(atk_hp > 0))),
                    ("atk_hp", DtoValue::from(atk_hp)),
                    ("inspire_num", DtoValue::from(0u32)),
                    ("revive_num", DtoValue::from(0u32)),
                    ("cd_time", DtoValue::from(0u64)),
                ]),
            ),
            (
                "boss",
                DtoValue::map([
                    ("id", DtoValue::from(1u32)),
                    ("level", DtoValue::from(50u32)),
                    ("hp", DtoValue::from(self.boss_cur_hp.max(0))),
                    ("maxHp", DtoValue::from(self.boss_max_hp)),
                    ("start_time", DtoValue::from(now_ts)),
                ]),
            ),
            (
                "shop",
                DtoValue::map([
                    ("maxHp", DtoValue::from(atk_hp)),
                    ("total_atk_num", DtoValue::from(u32::from(atk_hp > 0))),
                ]),
            ),
            ("top", DtoValue::Array(Vec::new())),
            ("killer", DtoValue::Map(BTreeMap::new())),
        ])
    }

    pub fn attack_boss(
        &mut self,
        player: &mut PlayerState,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if self.boss_cur_hp <= 0 {
            self.boss_cur_hp = self.boss_max_hp;
        }
        let brid = copy_engine.alloc_brid();
        let (t1, my_fc) = extract_player_combat_units_with_fc(player);
        let mut boss_unit = CombatUnit::monster(95_100_001, 500_101u64, 1, 50);
        boss_unit.max_hp = self.boss_max_hp.max(boss_unit.max_hp);
        boss_unit.cur_hp = self.boss_cur_hp.max(1);
        let t2 = [boss_unit];

        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            my_fc,
            player.dress_id,
        );
        let sim = simulate_battle(
            brid,
            false,
            &t1,
            &t2,
            u1,
            build_user_battle_dto(0, "Trương Giác Ma Hóa", 50, 0, 500_000, 0),
            &[],
        );
        let dmg = sim
            .steps
            .iter()
            .filter(|s| t1.iter().any(|u| u.hid == s.attacker_hid))
            .map(|s| s.damage.max(0) as u64)
            .sum::<u64>()
            .max(1);
        let report_blob = sim.to_amf3_report_bytes();

        let mut pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(25_000)], now_ts)?;
        copy_engine.record_battle(sim);
        self.boss_cur_hp = (self.boss_cur_hp - (dmg.min(i64::MAX as u64) as i64)).max(0);
        let total = self.boss_damage.entry(player.uid).or_insert(0);
        *total += dmg;
        let total_dmg = *total;
        *self.boss_attack_num.entry(player.uid).or_insert(0) += 1;
        self.boss_last_attack_time.insert(player.uid, now_ts);
        pushes.push(PushPacket::new(
            "re.Boss.topFive",
            DtoValue::array([Self::boss_top_entry(player, total_dmg)]),
            now_ts,
        ));
        let is_kill = self.boss_cur_hp == 0;
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from(if is_kill { 2u32 } else { 1u32 })),
                ("brid", DtoValue::from(brid)),
                ("atk_hp", DtoValue::from(dmg)),
                ("attack_time", DtoValue::from(now_ts)),
                ("damage", DtoValue::from(dmg)),
                ("boss_hp", DtoValue::from(self.boss_cur_hp)),
                ("rank", DtoValue::from(1u32)),
                ("br", DtoValue::Bytes(report_blob.clone())),
                ("fightRet", DtoValue::Bytes(report_blob)),
            ]),
            pushes,
        ))
    }

    pub fn get_boss_fiend_info(&self, player: &PlayerState, now_ts: u64) -> DtoValue {
        let atk_hp = self.boss_damage.get(&player.uid).copied().unwrap_or(0);
        let day = super::utc7_day_index(now_ts);
        let open_box_num = if self.boss_open_box_day.get(&player.uid).copied() == Some(day) {
            self.boss_open_box_num
                .get(&player.uid)
                .copied()
                .unwrap_or(0)
        } else {
            0
        };
        DtoValue::map([
            (
                "boss",
                DtoValue::map([
                    ("boss_id", DtoValue::from(1u32)),
                    ("id", DtoValue::from(1u32)),
                    ("hp", DtoValue::from(self.boss_cur_hp.max(0))),
                    ("max_hp", DtoValue::from(self.boss_max_hp)),
                    ("maxHp", DtoValue::from(self.boss_max_hp)),
                    ("level", DtoValue::from(50u32)),
                    ("va_box_record", DtoValue::Array(Vec::new())),
                    ("va_kill_uid", DtoValue::Array(Vec::new())),
                    ("yesterday_list", DtoValue::Array(Vec::new())),
                    ("gen_time", DtoValue::from(now_ts)),
                ]),
            ),
            (
                "atker",
                DtoValue::map([
                    ("uid", DtoValue::from(player.uid)),
                    ("va_open_envelope", DtoValue::Array(Vec::new())),
                    ("is_out_line", DtoValue::from(0u32)),
                    ("atk_hp", DtoValue::from(atk_hp)),
                    ("total_atk_hp", DtoValue::from(atk_hp)),
                    ("cd_num", DtoValue::from(0u32)),
                    ("open_num", DtoValue::from(open_box_num)),
                    ("open_box_num", DtoValue::from(open_box_num)),
                    (
                        "attack_time",
                        DtoValue::from(
                            self.boss_last_attack_time
                                .get(&player.uid)
                                .copied()
                                .unwrap_or(0),
                        ),
                    ),
                    (
                        "attack_num",
                        DtoValue::from(self.boss_attack_num.get(&player.uid).copied().unwrap_or(0)),
                    ),
                    ("buy_num", DtoValue::from(0u32)),
                    ("rank", DtoValue::from(u32::from(atk_hp > 0))),
                ]),
            ),
            ("yesterday_list", DtoValue::Array(Vec::new())),
            ("envelope_close", DtoValue::from(0u32)),
            ("open_gold_list", DtoValue::Array(Vec::new())),
            ("open_gold_min", DtoValue::from(0u32)),
        ])
    }

    pub fn get_fiend_info(&self, now_ts: u64) -> DtoValue {
        self.get_fiend_info_for_uid(0, now_ts)
    }

    pub fn get_fiend_info_for_uid(&self, uid: u64, now_ts: u64) -> DtoValue {
        let day = super::utc7_day_index(now_ts);
        let is_open_box = uid > 0 && self.fiend_open_box_day.get(&uid).copied() == Some(day);
        DtoValue::map([
            ("is_open_box", DtoValue::from(is_open_box)),
            ("kill_uid", DtoValue::from(0u64)),
            (
                "magic",
                DtoValue::map([
                    ("cur_magic", DtoValue::from(0u32)),
                    ("max_magic", DtoValue::from(100u32)),
                    ("level", DtoValue::from(1u32)),
                    ("reset_time", DtoValue::from(now_ts)),
                ]),
            ),
            (
                "fiend",
                DtoValue::map([
                    ("id", DtoValue::from(1u32)),
                    ("fiend_id", DtoValue::from(1u32)),
                    ("hp", DtoValue::from(self.fiend_cur_hp.max(0))),
                    ("max_hp", DtoValue::from(self.fiend_max_hp)),
                    ("maxHp", DtoValue::from(self.fiend_max_hp)),
                    ("gen_time", DtoValue::from(now_ts)),
                ]),
            ),
            (
                "atker",
                DtoValue::map([
                    ("his_max_damage", DtoValue::from(1u64)),
                    ("cd_time", DtoValue::from(0u64)),
                    ("atk_num", DtoValue::from(5u32)),
                    ("buy_num", DtoValue::from(0u32)),
                    ("total_atk_hp", DtoValue::from(0u64)),
                    ("rank", DtoValue::from(0u32)),
                    ("atk_time", DtoValue::from(0u64)),
                    ("max_atk_hp", DtoValue::from(0u64)),
                ]),
            ),
        ])
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let dmg = self.boss_damage.get(&uid).copied();
        let atk_num = self.boss_attack_num.get(&uid).copied();
        let last_atk = self.boss_last_attack_time.get(&uid).copied();
        let boss_box_day = self.boss_open_box_day.get(&uid).copied();
        let boss_box_num = self.boss_open_box_num.get(&uid).copied();
        let fiend_box_day = self.fiend_open_box_day.get(&uid).copied();
        let rebel = self.rebel_players.get(&uid);
        if dmg.is_none()
            && atk_num.is_none()
            && last_atk.is_none()
            && boss_box_day.is_none()
            && fiend_box_day.is_none()
            && rebel.is_none()
        {
            return None;
        }
        let mut root = BTreeMap::from([
            ("boss_damage".to_owned(), DtoValue::from(dmg.unwrap_or(0))),
            (
                "boss_attack_num".to_owned(),
                DtoValue::from(atk_num.unwrap_or(0)),
            ),
            (
                "boss_last_attack_time".to_owned(),
                DtoValue::from(last_atk.unwrap_or(0)),
            ),
            (
                "boss_open_box_day".to_owned(),
                DtoValue::from(boss_box_day.unwrap_or(0)),
            ),
            (
                "boss_open_box_num".to_owned(),
                DtoValue::from(boss_box_num.unwrap_or(0)),
            ),
            (
                "fiend_open_box_day".to_owned(),
                DtoValue::from(fiend_box_day.unwrap_or(0)),
            ),
        ]);
        if let Some(r) = rebel {
            root.insert(
                "rebel".to_owned(),
                DtoValue::map([
                    ("atk_count", DtoValue::from(r.atk_count)),
                    ("use_count", DtoValue::from(r.use_count)),
                    ("damage", DtoValue::from(r.damage)),
                    ("max_damage", DtoValue::from(r.max_damage)),
                    ("share_count", DtoValue::from(r.share_count)),
                    ("attack_share_count", DtoValue::from(r.attack_share_count)),
                    ("last_recovery_time", DtoValue::from(r.last_recovery_time)),
                    (
                        "damage_reward_claimed",
                        DtoValue::Array(
                            r.damage_reward_claimed
                                .iter()
                                .copied()
                                .map(DtoValue::from)
                                .collect(),
                        ),
                    ),
                ]),
            );
        }
        Some(DtoValue::Map(root))
    }

    pub fn import_player_state(&mut self, uid: u64, val: &DtoValue) {
        let Some(m) = val.as_map() else { return };
        if let Some(v) = m
            .get("boss_damage")
            .and_then(DtoValue::as_u64)
            .filter(|&v| v > 0)
        {
            self.boss_damage.insert(uid, v);
        }
        if let Some(v) = m
            .get("boss_attack_num")
            .and_then(DtoValue::as_u32)
            .filter(|&v| v > 0)
        {
            self.boss_attack_num.insert(uid, v);
        }
        if let Some(v) = m
            .get("boss_last_attack_time")
            .and_then(DtoValue::as_u64)
            .filter(|&v| v > 0)
        {
            self.boss_last_attack_time.insert(uid, v);
        }
        if let Some(v) = m
            .get("boss_open_box_day")
            .and_then(DtoValue::as_u64)
            .filter(|&v| v > 0)
        {
            self.boss_open_box_day.insert(uid, v);
        }
        if let Some(v) = m
            .get("boss_open_box_num")
            .and_then(DtoValue::as_u32)
            .filter(|&v| v > 0)
        {
            self.boss_open_box_num.insert(uid, v);
        }
        if let Some(v) = m
            .get("fiend_open_box_day")
            .and_then(DtoValue::as_u64)
            .filter(|&v| v > 0)
        {
            self.fiend_open_box_day.insert(uid, v);
        }
        if let Some(rm) = m.get("rebel").and_then(DtoValue::as_map) {
            let mut st = RebelPlayerState::default();
            if let Some(v) = rm.get("atk_count").and_then(DtoValue::as_u32) {
                st.atk_count = v;
            }
            if let Some(v) = rm.get("use_count").and_then(DtoValue::as_u32) {
                st.use_count = v;
            }
            if let Some(v) = rm.get("damage").and_then(DtoValue::as_u64) {
                st.damage = v;
            }
            if let Some(v) = rm.get("max_damage").and_then(DtoValue::as_u64) {
                st.max_damage = v;
            }
            if let Some(v) = rm.get("share_count").and_then(DtoValue::as_u32) {
                st.share_count = v;
            }
            if let Some(v) = rm.get("attack_share_count").and_then(DtoValue::as_u32) {
                st.attack_share_count = v;
            }
            if let Some(v) = rm.get("last_recovery_time").and_then(DtoValue::as_u64) {
                st.last_recovery_time = v;
            }
            if let Some(arr) = rm.get("damage_reward_claimed").and_then(DtoValue::as_array) {
                st.damage_reward_claimed = arr.iter().filter_map(DtoValue::as_u32).collect();
            }
            self.rebel_players.insert(uid, st);
        }
    }
}

#[derive(Debug, Clone, Copy)]
pub(super) struct DiscoverCityState {
    pub(super) monster_id: u32,
    pub(super) cur_hp: i64,
    pub(super) max_hp: i64,
    pub(super) attack_times: u32,
    pub(super) kill_num: u32,
}

#[derive(Debug, Clone, Default)]
pub struct DiscoverEngine {
    pub(super) passed_cities: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) claimed_first_rewards: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) city_states: BTreeMap<(u64, u32), DiscoverCityState>,
    pub(super) patrolling_cities: BTreeMap<(u64, u32), u64>,
    pub(super) pending_boss: BTreeMap<u64, (u32, u64, bool)>,
    pub(super) elite_max_layer: BTreeMap<u64, u32>,
    pub(super) elite_attack_num: BTreeMap<u64, u32>,
    pub(super) elite_buy_num: BTreeMap<u64, u32>,
}

impl DiscoverEngine {
    pub const MAX_CITY_ID: u32 = 66;
    pub const MOB_HP: i64 = 20;
    pub const BOSS_HP: i64 = 170;
    pub const NEED_KILL_NUM: u32 = 10;

    fn city_mob_spec(city_id: u32) -> (u32, u32, u32) {
        let cid = city_id.clamp(1, Self::MAX_CITY_ID);
        let first_mob = match cid {
            1 => 1,
            2 => 9,
            3 => 17,
            n => 25 + (n - 4) * 12,
        };
        (first_mob, if cid <= 3 { 8 } else { 12 }, 1_000 + cid)
    }

    fn default_city_state(city_id: u32) -> DiscoverCityState {
        let (first_mob, _, _) = Self::city_mob_spec(city_id);
        DiscoverCityState {
            monster_id: first_mob,
            cur_hp: Self::MOB_HP,
            max_hp: Self::MOB_HP,
            attack_times: 0,
            kill_num: 0,
        }
    }

    fn ensure_city_unlocked(&self, uid: u64, city_id: u32) -> Result<(), &'static str> {
        if city_id == 0 || city_id > Self::MAX_CITY_ID {
            return Err("invalid_city");
        }
        if city_id > 1
            && !self
                .passed_cities
                .get(&uid)
                .is_some_and(|s| s.contains(&(city_id - 1)))
        {
            return Err("city_locked");
        }
        Ok(())
    }

    pub fn get_reward_city(&self, uid: u64) -> DtoValue {
        let passed = self.passed_cities.get(&uid);
        let claimed = self.claimed_first_rewards.get(&uid);
        let pass_city: Vec<DtoValue> = passed
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        let reward: Vec<DtoValue> = passed
            .map(|s| {
                let mut out = Vec::with_capacity(s.len());
                for &cid in s {
                    if !claimed.is_some_and(|c| c.contains(&cid)) {
                        out.push(DtoValue::from(cid));
                    }
                }
                out
            })
            .unwrap_or_default();
        let kill_num: Vec<DtoValue> = self
            .city_states
            .range((uid, 0)..=(uid, u32::MAX))
            .filter(|(_, st)| st.kill_num > 0)
            .map(|(&(_, cid), st)| {
                DtoValue::map([
                    ("city", DtoValue::from(cid)),
                    ("kill_num", DtoValue::from(st.kill_num)),
                ])
            })
            .collect();
        let elite_max = self.elite_max_layer.get(&uid).copied().unwrap_or(0);
        DtoValue::map([
            ("reward", DtoValue::Array(reward)),
            ("pass_city", DtoValue::Array(pass_city)),
            ("kill_num", DtoValue::Array(kill_num)),
            ("elite_max_layer", DtoValue::from(elite_max)),
            ("elite_cur_layer", DtoValue::from((elite_max + 1).max(1))),
            (
                "elite_attack_num",
                DtoValue::from(self.elite_attack_num.get(&uid).copied().unwrap_or(0)),
            ),
            (
                "elite_buy_attack_num",
                DtoValue::from(self.elite_buy_num.get(&uid).copied().unwrap_or(0)),
            ),
        ])
    }

    pub fn get_discover(&self, uid: u64, city_id: u32) -> DtoValue {
        let is_pass = self
            .passed_cities
            .get(&uid)
            .is_some_and(|s| s.contains(&city_id));
        let claimed = self
            .claimed_first_rewards
            .get(&uid)
            .is_some_and(|s| s.contains(&city_id));
        let st = self
            .city_states
            .get(&(uid, city_id))
            .copied()
            .unwrap_or_else(|| Self::default_city_state(city_id));
        DtoValue::map([
            ("city_id", DtoValue::from(city_id)),
            ("cur_hp", DtoValue::from(st.cur_hp)),
            ("max_hp", DtoValue::from(st.max_hp)),
            ("monster_id", DtoValue::from(st.monster_id)),
            ("attack_times", DtoValue::from(st.attack_times)),
            ("kill_num", DtoValue::from(st.kill_num)),
            ("is_pass", DtoValue::from(u32::from(is_pass))),
            ("have_first_reward", DtoValue::from(u32::from(claimed))),
        ])
    }

    fn tap_mob_internal(
        &mut self,
        player: &mut PlayerState,
        city_id: u32,
        is_quick: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_city_unlocked(player.uid, city_id)?;
        let (first_mob, mob_count, boss_id) = Self::city_mob_spec(city_id);
        let cur_st = self
            .city_states
            .get(&(player.uid, city_id))
            .copied()
            .unwrap_or_else(|| Self::default_city_state(city_id));
        if cur_st.monster_id == boss_id {
            self.city_states
                .entry((player.uid, city_id))
                .or_insert(cur_st);
            return Ok((
                DtoValue::map([
                    ("damage", DtoValue::from(0u32)),
                    (
                        "new",
                        DtoValue::map([
                            ("monster_id", DtoValue::from(boss_id)),
                            ("cur_hp", DtoValue::from(Self::BOSS_HP)),
                        ]),
                    ),
                ]),
                Vec::new(),
            ));
        }
        if player.energy < 1 {
            return Ok((
                DtoValue::map([("energy", DtoValue::from(player.energy))]),
                Vec::new(),
            ));
        }
        let mut st = cur_st;
        let (taps, raw_dmg) = if is_quick {
            let t = (((st.cur_hp + 2) / 3).max(1) as u32).min(player.energy);
            (t, i64::from(t) * 3)
        } else {
            (
                1u32,
                if (st.attack_times + st.kill_num).is_multiple_of(3) {
                    4i64
                } else {
                    3
                },
            )
        };

        let dmg = raw_dmg.min(st.cur_hp.max(1));
        st.cur_hp = st.cur_hp.saturating_sub(dmg);
        st.attack_times = st.attack_times.saturating_add(taps);

        let mut rewards = Vec::with_capacity(4);
        rewards.push(RewardEntry::Copper(
            (95 + i64::from(player.level.max(1)) * 15) * i64::from(taps),
        ));
        rewards.push(RewardEntry::Exp(
            u64::from(player.level.max(1)).saturating_mul(dmg.max(0) as u64),
        ));
        let mut resp_map = BTreeMap::from([
            ("damage".to_owned(), DtoValue::from(dmg)),
            ("sub_energy".to_owned(), DtoValue::from(taps)),
        ]);

        if st.cur_hp <= 0 {
            st.kill_num = st.kill_num.saturating_add(1);
            st.attack_times = 0;
            let (next_id, next_hp) = if st.kill_num >= Self::NEED_KILL_NUM {
                (boss_id, Self::BOSS_HP)
            } else {
                (first_mob + (st.kill_num % mob_count), Self::MOB_HP)
            };
            st.monster_id = next_id;
            st.cur_hp = next_hp;
            st.max_hp = next_hp;

            let scan_item = gserver_data::authentic_discover_city(city_id)
                .map(|c| authentic_triples_to_rewards(&c.reward_scan))
                .filter(|r| !r.is_empty())
                .map_or(
                    RewardEntry::Item {
                        tid: 181_001,
                        qty: 1,
                    },
                    |r| r[(st.kill_num as usize) % r.len()],
                );
            let kill_rewards = [
                RewardEntry::Copper(1_500 + i64::from(city_id) * 200),
                scan_item,
            ];
            rewards.extend_from_slice(&kill_rewards);
            resp_map.insert(
                "new".to_owned(),
                DtoValue::map([
                    ("monster_id", DtoValue::from(next_id)),
                    ("cur_hp", DtoValue::from(next_hp)),
                ]),
            );
            resp_map.insert("kill_reward".to_owned(), build_copy_drop_dto(&kill_rewards));
        }

        let mut pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        player.energy = player.energy.saturating_sub(taps);
        player.energy_time = now_ts;
        self.city_states.insert((player.uid, city_id), st);
        pushes.push(PlayerState::build_user_update_push(
            [
                ("energy", DtoValue::from(player.energy)),
                ("stamina", DtoValue::from(player.energy)),
                ("energy_time", DtoValue::from(player.energy_time)),
            ],
            now_ts,
        ));
        Ok((DtoValue::Map(resp_map), pushes))
    }

    pub fn attack_mob(
        &mut self,
        player: &mut PlayerState,
        city_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.tap_mob_internal(player, city_id, false, now_ts)
    }

    pub fn quick_attack(
        &mut self,
        player: &mut PlayerState,
        city_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.tap_mob_internal(player, city_id, true, now_ts)
    }

    pub fn attack(
        &mut self,
        player: &PlayerState,
        city_id: u32,
        copy_engine: &mut CopyCampaignEngine,
    ) -> Result<DtoValue, &'static str> {
        self.ensure_city_unlocked(player.uid, city_id)?;
        let brid = copy_engine.alloc_brid();
        let (t1, my_fc) = extract_player_combat_units_with_fc(player);
        let city = gserver_data::authentic_discover_city(city_id);
        let boss_lv = (city_id * 3).max(1);
        let t2 = match city {
            Some(c) if !c.boss_monsters.is_empty() => {
                build_authentic_mode_team2(&c.boss_monsters, 96_000_001, boss_lv, 1_010_111)
            }
            _ => vec![CombatUnit::monster(96_000_001, 1_010_111, 0, boss_lv)],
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
        let fallback_name;
        let boss_name =
            if let Some(s) = city.map(|c| c.boss_name.as_str()).filter(|s| !s.is_empty()) {
                s
            } else {
                fallback_name = format!("Thủ Lĩnh_{city_id}");
                &fallback_name
            };
        let mut sim = simulate_battle(
            brid,
            false,
            &t1,
            &t2,
            u1,
            build_user_battle_dto(0, boss_name, boss_lv, 0, 5_000 * u64::from(city_id), 0),
            &[],
        );
        let sim_dmg: u64 = sim
            .steps
            .iter()
            .filter(|s| t1.iter().any(|u| u.hid == s.attacker_hid))
            .map(|s| s.damage.max(0) as u64)
            .sum::<u64>()
            .max(1);
        let mut dto = std::mem::replace(&mut sim.server_attack_dto, DtoValue::Null);
        if let DtoValue::Map(ref mut m) = dto {
            m.insert("damage".to_owned(), DtoValue::from(sim_dmg));
        }
        self.pending_boss
            .insert(player.uid, (city_id, brid, sim.is_win));
        copy_engine.record_battle(sim);
        Ok(dto)
    }

    pub fn pass(
        &mut self,
        player: &mut PlayerState,
        city_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_city_unlocked(player.uid, city_id)?;
        let Some((pend_cid, _brid, is_win)) = self.pending_boss.get(&player.uid).copied() else {
            return Err("no_pending_battle");
        };
        if pend_cid != city_id {
            return Err("no_pending_battle");
        }
        if !is_win {
            self.pending_boss.remove(&player.uid);
            return Err("battle_lost");
        }

        let db_rewards = gserver_data::authentic_discover_city(city_id)
            .map(|c| authentic_triples_to_rewards(&c.pass_reward))
            .unwrap_or_default();
        let mut boss_rewards = Vec::with_capacity(1 + db_rewards.len().max(1));
        boss_rewards.push(RewardEntry::Copper(20_000 + i64::from(city_id) * 2_000));
        if db_rewards.is_empty() {
            boss_rewards.push(RewardEntry::Item {
                tid: 181_002,
                qty: 1,
            });
        } else {
            boss_rewards.extend(db_rewards);
        }
        let pushes = grant_rewards_to_player(player, &boss_rewards, now_ts)?;
        self.pending_boss.remove(&player.uid);
        self.passed_cities
            .entry(player.uid)
            .or_default()
            .insert(city_id);
        let fresh = Self::default_city_state(city_id);
        self.city_states.insert((player.uid, city_id), fresh);
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("kill_reward", build_copy_drop_dto(&boss_rewards)),
                (
                    "new",
                    DtoValue::map([
                        ("cur_hp", DtoValue::from(fresh.cur_hp)),
                        ("monster_id", DtoValue::from(fresh.monster_id)),
                    ]),
                ),
            ]),
            pushes,
        ))
    }

    pub fn receive_pass_reward(
        &mut self,
        player: &mut PlayerState,
        city_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if city_id == 0 || city_id > Self::MAX_CITY_ID {
            return Err("invalid_city");
        }
        if !self
            .passed_cities
            .get(&player.uid)
            .is_some_and(|s| s.contains(&city_id))
        {
            return Err("city_not_passed");
        }
        if self
            .claimed_first_rewards
            .get(&player.uid)
            .is_some_and(|s| s.contains(&city_id))
        {
            return Err("already_claimed");
        }
        let mut rewards = gserver_data::authentic_discover_city(city_id)
            .map(|c| authentic_triples_to_rewards(&c.first_reward))
            .unwrap_or_default();
        if rewards.is_empty() {
            rewards = vec![
                RewardEntry::Gold(150 + i64::from(city_id.min(40)) * 50),
                RewardEntry::Item {
                    tid: 181_002,
                    qty: 2,
                },
            ];
        }
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.claimed_first_rewards
            .entry(player.uid)
            .or_default()
            .insert(city_id);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn patrol(
        &mut self,
        uid: u64,
        city_id: u32,
        now_ts: u64,
    ) -> Result<DtoValue, &'static str> {
        self.ensure_city_unlocked(uid, city_id)?;
        self.patrolling_cities.insert((uid, city_id), now_ts);
        Ok(DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("city_id", DtoValue::from(city_id)),
            ("start_time", DtoValue::from(now_ts)),
        ]))
    }

    pub fn receive_patrol_reward(
        &mut self,
        player: &mut PlayerState,
        city_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !self.patrolling_cities.contains_key(&(player.uid, city_id)) {
            return Err("not_patrolling");
        }
        let rewards = [
            RewardEntry::Gold(30),
            RewardEntry::Item { tid: 17002, qty: 2 },
        ];
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.patrolling_cities.remove(&(player.uid, city_id));
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("drop", build_copy_drop_dto(&rewards)),
            ]),
            pushes,
        ))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let passed: Vec<DtoValue> = self
            .passed_cities
            .get(&uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        let claimed: Vec<DtoValue> = self
            .claimed_first_rewards
            .get(&uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        let cities: BTreeMap<String, DtoValue> = self
            .city_states
            .range((uid, 0)..=(uid, u32::MAX))
            .map(|(&(_, cid), st)| {
                (
                    cid.to_string(),
                    DtoValue::map([
                        ("monster_id", DtoValue::from(st.monster_id)),
                        ("cur_hp", DtoValue::from(st.cur_hp)),
                        ("max_hp", DtoValue::from(st.max_hp)),
                        ("attack_times", DtoValue::from(st.attack_times)),
                        ("kill_num", DtoValue::from(st.kill_num)),
                    ]),
                )
            })
            .collect();
        let patrols: BTreeMap<String, DtoValue> = self
            .patrolling_cities
            .range((uid, 0)..=(uid, u32::MAX))
            .map(|(&(_, cid), &ts)| (cid.to_string(), DtoValue::from(ts)))
            .collect();
        let elite_max = self.elite_max_layer.get(&uid).copied().unwrap_or(0);
        let elite_atk = self.elite_attack_num.get(&uid).copied().unwrap_or(0);
        let elite_buy = self.elite_buy_num.get(&uid).copied().unwrap_or(0);
        if passed.is_empty()
            && claimed.is_empty()
            && cities.is_empty()
            && patrols.is_empty()
            && elite_max == 0
            && elite_atk == 0
            && elite_buy == 0
        {
            return None;
        }
        Some(DtoValue::map([
            ("passed_cities", DtoValue::Array(passed)),
            ("claimed_first_rewards", DtoValue::Array(claimed)),
            ("city_states", DtoValue::Map(cities)),
            ("patrolling_cities", DtoValue::Map(patrols)),
            ("elite_max_layer", DtoValue::from(elite_max)),
            ("elite_attack_num", DtoValue::from(elite_atk)),
            ("elite_buy_num", DtoValue::from(elite_buy)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, val: &DtoValue) {
        let Some(m) = val.as_map() else { return };
        if let Some(arr) = m.get("passed_cities").and_then(DtoValue::as_array) {
            self.passed_cities
                .entry(uid)
                .or_default()
                .extend(arr.iter().filter_map(DtoValue::as_u32));
        }
        if let Some(arr) = m.get("claimed_first_rewards").and_then(DtoValue::as_array) {
            self.claimed_first_rewards
                .entry(uid)
                .or_default()
                .extend(arr.iter().filter_map(DtoValue::as_u32));
        }
        if let Some(cm) = m.get("city_states").and_then(DtoValue::as_map) {
            for (k, v) in cm {
                if let (Ok(cid), Some(sm)) = (k.parse::<u32>(), v.as_map()) {
                    let def = Self::default_city_state(cid);
                    self.city_states.insert(
                        (uid, cid),
                        DiscoverCityState {
                            monster_id: sm
                                .get("monster_id")
                                .and_then(DtoValue::as_u32)
                                .unwrap_or(def.monster_id),
                            cur_hp: sm
                                .get("cur_hp")
                                .and_then(DtoValue::as_i64)
                                .unwrap_or(def.cur_hp),
                            max_hp: sm
                                .get("max_hp")
                                .and_then(DtoValue::as_i64)
                                .unwrap_or(def.max_hp),
                            attack_times: sm
                                .get("attack_times")
                                .and_then(DtoValue::as_u32)
                                .unwrap_or(0),
                            kill_num: sm.get("kill_num").and_then(DtoValue::as_u32).unwrap_or(0),
                        },
                    );
                }
            }
        }
        if let Some(pm) = m.get("patrolling_cities").and_then(DtoValue::as_map) {
            for (k, v) in pm {
                if let (Ok(cid), Some(ts)) = (k.parse::<u32>(), v.as_u64()) {
                    self.patrolling_cities.insert((uid, cid), ts);
                }
            }
        }
        for (k, dst) in [
            ("elite_max_layer", &mut self.elite_max_layer),
            ("elite_attack_num", &mut self.elite_attack_num),
            ("elite_buy_num", &mut self.elite_buy_num),
        ] {
            if let Some(v) = m.get(k).and_then(DtoValue::as_u32).filter(|&v| v > 0) {
                dst.insert(uid, v);
            }
        }
    }
}

#[derive(Debug, Clone, Default)]
pub(super) struct BossRushState {
    pub(super) win_chapter: u32,
    pub(super) defeat_num: u32,
    pub(super) buy_num: u32,
    pub(super) cleared_ids: BTreeSet<u32>,
    pub(super) pending: Option<(u32, u64, bool)>,
}

pub(super) fn build_boss_rush_va_copy(cleared: &BTreeSet<u32>, label: &str) -> DtoValue {
    let mut va_copy = BTreeMap::new();
    for id in 1..=10u32 {
        let max_hp = i64::from(id) * 50_000;
        let cur_hp = if cleared.contains(&id) { 0 } else { max_hp };
        let boss_label = format!("{label}_{id}");
        va_copy.insert(
            id.to_string(),
            DtoValue::map([
                ("va_curhp", DtoValue::map([("1", DtoValue::from(cur_hp))])),
                ("va_maxhp", DtoValue::map([("1", DtoValue::from(max_hp))])),
                (
                    "va_player_extra",
                    DtoValue::map([
                        ("name", DtoValue::from(boss_label.as_str())),
                        ("uname", DtoValue::from(boss_label)),
                        ("utid", DtoValue::from(1u32)),
                        ("server_id", DtoValue::from(10_001u32)),
                        ("quality", DtoValue::from(6u32)),
                        ("fight_force", DtoValue::from(u64::from(id) * 50_000)),
                    ]),
                ),
            ]),
        );
    }
    DtoValue::Map(va_copy)
}

struct BossRushSpec {
    mode_key: &'static str,
    invalid_err: &'static str,
    va_label: &'static str,
    team_prefix: &'static str,
    boss_name: &'static str,
    base_hid: u64,
    fallback_htid: u64,
    fc_unit: u64,
    is_soaring: bool,
}

const DEVIL_SPEC: BossRushSpec = BossRushSpec {
    mode_key: "devil",
    invalid_err: "invalid_devil_stage",
    va_label: "MaHoaThuLinh",
    team_prefix: "MaHoaThuLinh",
    boss_name: "Ma Hóa Cường Đạo",
    base_hid: 97_000_001,
    fallback_htid: 180_000_105,
    fc_unit: 50_000,
    is_soaring: false,
};

const SOARING_SPEC: BossRushSpec = BossRushSpec {
    mode_key: "soaring",
    invalid_err: "invalid_soaring_stage",
    va_label: "TienGioiThuLinh",
    team_prefix: "Lạc Tiên Nữ",
    boss_name: "Lạc Tiên Nữ",
    base_hid: 98_000_001,
    fallback_htid: 190_000_105,
    fc_unit: 60_000,
    is_soaring: true,
};

fn validate_boss_rush_stage_opt(
    st: Option<&BossRushState>,
    stage_id: u32,
    spec: &BossRushSpec,
) -> Result<(), &'static str> {
    if !(1..=10).contains(&stage_id) {
        return Err(spec.invalid_err);
    }
    if let Some(st) = st {
        if st.cleared_ids.contains(&stage_id) {
            return Err("stage_already_cleared");
        }
        if stage_id > 1 && !st.cleared_ids.contains(&(stage_id - 1)) {
            return Err("stage_locked");
        }
        if st.defeat_num >= 3u32.saturating_add(st.buy_num) {
            return Err("attack_limit_reached");
        }
    } else if stage_id > 1 {
        return Err("stage_locked");
    }
    Ok(())
}

fn simulate_boss_rush_stage(
    brid: u64,
    player: &PlayerState,
    stage_id: u32,
    spec: &BossRushSpec,
) -> SimulatedBattle {
    let (t1, my_fc) = extract_player_combat_units_with_fc(player);
    let t2 = build_devil_soaring_team2(
        stage_id,
        spec.is_soaring,
        &t1,
        spec.base_hid,
        spec.fallback_htid,
    );
    let u1 = build_user_battle_dto_with_utid(
        player.uid,
        &player.uname,
        player.utid,
        player.level,
        player.vip,
        my_fc,
        player.dress_id,
    );
    let row = gserver_data::authentic_mode(spec.mode_key, stage_id);
    let bname = row
        .map(|r| r.extra.as_str())
        .filter(|s| !s.is_empty())
        .unwrap_or(spec.boss_name);
    simulate_battle(
        brid,
        false,
        &t1,
        &t2,
        u1,
        build_user_battle_dto(
            0,
            bname,
            stage_id * 10,
            0,
            u64::from(stage_id) * spec.fc_unit,
            0,
        ),
        &[],
    )
}

fn settle_boss_rush_outcome(
    states: &mut BTreeMap<u64, BossRushState>,
    player: &mut PlayerState,
    stage_id: u32,
    is_win: bool,
    report_blob: Vec<u8>,
    now_ts: u64,
    spec: &BossRushSpec,
) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
    if !is_win {
        let st = states.entry(player.uid).or_default();
        st.pending = None;
        st.defeat_num += 1;
        return Ok((
            DtoValue::map([
                ("battle_result", DtoValue::from(2u32)),
                ("va_copy", DtoValue::Map(BTreeMap::new())),
                ("fightReport", DtoValue::Bytes(report_blob)),
            ]),
            Vec::new(),
        ));
    }

    let grant = if spec.is_soaring {
        RewardEntry::Copper(30_000 * i64::from(stage_id))
    } else {
        RewardEntry::Item {
            tid: 19090,
            qty: 10 * stage_id,
        }
    };
    let pushes = grant_rewards_to_player(player, &[grant], now_ts)?;
    let st = states.entry(player.uid).or_default();
    st.pending = None;
    st.cleared_ids.insert(stage_id);
    if stage_id == 10 && st.win_chapter < 4 {
        st.win_chapter += 1;
        if st.win_chapter < 4 {
            st.cleared_ids.clear();
        }
    }
    let pass_copy_reward = if spec.is_soaring {
        DtoValue::array([
            DtoValue::array([
                DtoValue::from(78u32),
                DtoValue::from(0u32),
                DtoValue::from(300 * stage_id),
            ]),
            DtoValue::array([
                DtoValue::from(106u32),
                DtoValue::from(0u32),
                DtoValue::from(100 * stage_id),
            ]),
        ])
    } else {
        DtoValue::array([
            DtoValue::array([
                DtoValue::from(64u32),
                DtoValue::from(0u32),
                DtoValue::from(150 * stage_id),
            ]),
            DtoValue::array([
                DtoValue::from(4u32),
                DtoValue::from(19090u32),
                DtoValue::from(10 * stage_id),
            ]),
        ])
    };
    Ok((
        DtoValue::map([
            ("battle_result", DtoValue::from(1u32)),
            ("va_curhp", DtoValue::map([("1", DtoValue::from(0i64))])),
            ("va_copy", DtoValue::Map(BTreeMap::new())),
            ("passCopyReward", pass_copy_reward),
            ("fightReport", DtoValue::Bytes(report_blob)),
        ]),
        pushes,
    ))
}

fn boss_rush_login_info(states: &mut BTreeMap<u64, BossRushState>, uid: u64) -> DtoValue {
    let st = states.entry(uid).or_default();
    DtoValue::map([
        ("win_chapter", DtoValue::from(st.win_chapter)),
        ("defeat_num", DtoValue::from(st.defeat_num)),
        ("buy_num", DtoValue::from(st.buy_num)),
    ])
}

fn boss_rush_info(
    states: &mut BTreeMap<u64, BossRushState>,
    uid: u64,
    spec: &BossRushSpec,
) -> DtoValue {
    let st = states.entry(uid).or_default();
    DtoValue::map([
        ("win_chapter", DtoValue::from(st.win_chapter)),
        ("defeat_num", DtoValue::from(st.defeat_num)),
        ("buy_num", DtoValue::from(st.buy_num)),
        (
            "va_copy",
            build_boss_rush_va_copy(&st.cleared_ids, spec.va_label),
        ),
    ])
}

fn boss_rush_copy(stage_id: u32, spec: &BossRushSpec) -> DtoValue {
    DtoValue::map([(
        "va_team",
        DtoValue::map([
            (
                "name",
                DtoValue::from(format!("{}_{stage_id}", spec.team_prefix)),
            ),
            ("quality", DtoValue::from(6u32)),
            (
                "fight_force",
                DtoValue::from(u64::from(stage_id.max(1)) * spec.fc_unit),
            ),
        ]),
    )])
}

fn boss_rush_attack(
    states: &mut BTreeMap<u64, BossRushState>,
    player: &PlayerState,
    stage_id: u32,
    copy_engine: &mut CopyCampaignEngine,
    spec: &BossRushSpec,
) -> Result<DtoValue, &'static str> {
    validate_boss_rush_stage_opt(states.get(&player.uid), stage_id, spec)?;
    let brid = copy_engine.alloc_brid();
    let mut sim = simulate_boss_rush_stage(brid, player, stage_id, spec);
    let dto = std::mem::replace(&mut sim.server_attack_dto, DtoValue::Null);
    let is_win = sim.is_win;
    copy_engine.record_battle(sim);
    states.entry(player.uid).or_default().pending = Some((stage_id, brid, is_win));
    Ok(dto)
}

fn boss_rush_pass(
    states: &mut BTreeMap<u64, BossRushState>,
    player: &mut PlayerState,
    stage_id: u32,
    copy_engine: &mut CopyCampaignEngine,
    now_ts: u64,
    spec: &BossRushSpec,
) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
    let pend = {
        let cur_st = states.get(&player.uid);
        validate_boss_rush_stage_opt(cur_st, stage_id, spec)?;
        cur_st.and_then(|s| s.pending)
    };
    let Some((pend_stage, brid, is_win)) = pend else {
        return Err("no_pending_battle");
    };
    if pend_stage != stage_id {
        return Err("no_pending_battle");
    }
    let report_blob = copy_engine.get_record_blob(brid).unwrap_or_default();
    settle_boss_rush_outcome(states, player, stage_id, is_win, report_blob, now_ts, spec)
}

fn boss_rush_quick_attack(
    states: &mut BTreeMap<u64, BossRushState>,
    next_quick_brid: &mut u64,
    player: &mut PlayerState,
    copy_id: u32,
    now_ts: u64,
    spec: &BossRushSpec,
) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
    validate_boss_rush_stage_opt(states.get(&player.uid), copy_id, spec)?;
    if *next_quick_brid < 790_001 {
        *next_quick_brid = 790_001;
    }
    let brid = *next_quick_brid;
    *next_quick_brid += 1;
    let sim = simulate_boss_rush_stage(brid, player, copy_id, spec);
    let report_blob = sim.to_amf3_report_bytes();
    settle_boss_rush_outcome(
        states,
        player,
        copy_id,
        sim.is_win,
        report_blob,
        now_ts,
        spec,
    )
}

fn boss_rush_buy_times(
    states: &mut BTreeMap<u64, BossRushState>,
    player: &mut PlayerState,
    count: u32,
    now_ts: u64,
) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
    if count == 0 {
        return Err("invalid_count");
    }
    let cost = i64::from(count).checked_mul(20).ok_or("price_overflow")?;
    if player.gold < cost {
        return Err("not_enough_gold");
    }
    let new_buy = states
        .get(&player.uid)
        .map_or(0, |s| s.buy_num)
        .checked_add(count)
        .ok_or("buy_limit_reached")?;
    player.gold -= cost;
    states.entry(player.uid).or_default().buy_num = new_buy;
    Ok((
        DtoValue::from("ok"),
        vec![PlayerState::build_user_update_push(
            [("gold", DtoValue::from(player.gold))],
            now_ts,
        )],
    ))
}

fn boss_rush_export(states: &BTreeMap<u64, BossRushState>, uid: u64) -> Option<DtoValue> {
    let st = states.get(&uid)?;
    Some(DtoValue::map([
        ("win_chapter", DtoValue::from(st.win_chapter)),
        ("defeat_num", DtoValue::from(st.defeat_num)),
        ("buy_num", DtoValue::from(st.buy_num)),
        (
            "cleared_ids",
            DtoValue::Array(st.cleared_ids.iter().copied().map(DtoValue::from).collect()),
        ),
    ]))
}

fn boss_rush_import(states: &mut BTreeMap<u64, BossRushState>, uid: u64, val: &DtoValue) {
    let Some(m) = val.as_map() else { return };
    states.insert(
        uid,
        BossRushState {
            win_chapter: m.get("win_chapter").and_then(DtoValue::as_u32).unwrap_or(0),
            defeat_num: m.get("defeat_num").and_then(DtoValue::as_u32).unwrap_or(0),
            buy_num: m.get("buy_num").and_then(DtoValue::as_u32).unwrap_or(0),
            cleared_ids: m
                .get("cleared_ids")
                .and_then(DtoValue::as_array)
                .map(|a| a.iter().filter_map(DtoValue::as_u32).collect())
                .unwrap_or_default(),
            pending: None,
        },
    );
}

macro_rules! impl_boss_rush_engine {
    ($name:ident, $spec:ident) => {
        #[derive(Debug, Clone, Default)]
        pub struct $name {
            pub(super) states: BTreeMap<u64, BossRushState>,
            pub(super) next_quick_brid: u64,
        }

        impl $name {
            pub fn get_login_info(&mut self, uid: u64) -> DtoValue {
                boss_rush_login_info(&mut self.states, uid)
            }
            pub fn get_info(&mut self, uid: u64) -> DtoValue {
                boss_rush_info(&mut self.states, uid, &$spec)
            }
            pub fn get_copy(&self, stage_id: u32) -> DtoValue {
                boss_rush_copy(stage_id, &$spec)
            }
            pub fn attack(
                &mut self,
                player: &PlayerState,
                stage_id: u32,
                copy_engine: &mut CopyCampaignEngine,
            ) -> Result<DtoValue, &'static str> {
                boss_rush_attack(&mut self.states, player, stage_id, copy_engine, &$spec)
            }
            pub fn pass(
                &mut self,
                player: &mut PlayerState,
                stage_id: u32,
                copy_engine: &mut CopyCampaignEngine,
                now_ts: u64,
            ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
                boss_rush_pass(
                    &mut self.states,
                    player,
                    stage_id,
                    copy_engine,
                    now_ts,
                    &$spec,
                )
            }
            pub fn quick_attack(
                &mut self,
                player: &mut PlayerState,
                copy_id: u32,
                now_ts: u64,
            ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
                boss_rush_quick_attack(
                    &mut self.states,
                    &mut self.next_quick_brid,
                    player,
                    copy_id,
                    now_ts,
                    &$spec,
                )
            }
            pub fn buy_attack_times(
                &mut self,
                player: &mut PlayerState,
                count: u32,
                now_ts: u64,
            ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
                boss_rush_buy_times(&mut self.states, player, count, now_ts)
            }
            pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
                boss_rush_export(&self.states, uid)
            }
            pub fn import_player_state(&mut self, uid: u64, val: &DtoValue) {
                boss_rush_import(&mut self.states, uid, val)
            }
        }
    };
}

impl_boss_rush_engine!(DevilCopyEngine, DEVIL_SPEC);
impl_boss_rush_engine!(SoaringCopyEngine, SOARING_SPEC);
