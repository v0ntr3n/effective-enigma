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

/// Exact `rebel.db.rebel_config` row 1 `attack_limit` schedule by player level.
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

/// World Boss, Fiend & Rebel Suppression Engine (`WorldBossData.lua`, `FiendData.lua`, `RebelData.lua`, `RebelProxy.lua`).
///
/// **CRITICAL SHOP DEPENDENCY**: All 26 `BaseShopProxy` shops require `RebelData` (`rebel.getRebelInfo` / `rebel.getInfo`)
/// to initialize without throwing in `RebelData:parseData(data)` (`RebelData.lua:53-122`).
#[derive(Debug, Clone)]
pub struct WorldBossAndRebelEngine {
    pub boss_max_hp: i64,
    pub boss_cur_hp: i64,
    pub fiend_max_hp: i64,
    pub fiend_cur_hp: i64,
    pub(super) boss_damage: BTreeMap<u64, u64>,
    pub(super) boss_attack_num: BTreeMap<u64, u32>,
    pub(super) boss_last_attack_time: BTreeMap<u64, u64>,
    pub(super) rebel_players: BTreeMap<u64, RebelPlayerState>,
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
            rebel_players: BTreeMap::new(),
        }
    }

    fn normalize_rebel_recovery(st: &mut RebelPlayerState, player_level: u32, now_ts: u64) {
        let max_atk = rebel_attack_limit_for_level(player_level);
        if st.last_recovery_time == 0 || st.last_recovery_time > now_ts {
            st.last_recovery_time = now_ts;
        }
        if st.atk_count >= max_atk {
            st.last_recovery_time = now_ts;
            return;
        }
        let elapsed = now_ts.saturating_sub(st.last_recovery_time);
        let ticks = (elapsed / REBEL_RECOVER_SECS) as u32;
        if ticks > 0 {
            st.atk_count = st.atk_count.saturating_add(ticks).min(max_atk);
            if st.atk_count >= max_atk {
                st.last_recovery_time = now_ts;
            } else {
                st.last_recovery_time = st
                    .last_recovery_time
                    .saturating_add(u64::from(ticks) * REBEL_RECOVER_SECS);
            }
        }
    }

    /// Exact `rebel.getRebelInfo` / `rebel.getInfo` / `tmRebel.getInfo` response required by `RebelData:parseData`
    /// (`RebelData.lua:53-122` & `:399-437`) so NONE of the 26 `BaseShopProxy` shops ever hang on `DataLoading`!
    pub fn get_rebel_info(&mut self, player: &PlayerState, now_ts: u64) -> DtoValue {
        let st = self.rebel_players.entry(player.uid).or_default();
        Self::normalize_rebel_recovery(st, player.level, now_ts);
        let claimed_arr: Vec<DtoValue> = st
            .damage_reward_claimed
            .iter()
            .copied()
            .map(DtoValue::from)
            .collect();
        let self_rebel = DtoValue::map([
            ("killer", DtoValue::from(0u64)),
            (
                "va_reward",
                DtoValue::map([
                    ("find_drop", DtoValue::Map(BTreeMap::new())),
                    ("kill_drop", DtoValue::Map(BTreeMap::new())),
                ]),
            ),
        ]);

        DtoValue::map([
            ("level_record", DtoValue::from(player.level.max(1))),
            ("have_reward", DtoValue::from(false)),
            ("max_damage", DtoValue::from(st.max_damage)),
            ("damage", DtoValue::from(st.damage)),
            ("total_exploit", DtoValue::from(st.damage)),
            ("use_count", DtoValue::from(st.use_count)),
            ("atk_count", DtoValue::from(st.atk_count)),
            ("last_recovery_time", DtoValue::from(st.last_recovery_time)),
            ("share_count", DtoValue::from(st.share_count)),
            ("attack_share_count", DtoValue::from(st.attack_share_count)),
            ("is_have_rebel", DtoValue::from(false)),
            ("self_rebel", self_rebel),
            ("damage_reward", DtoValue::Array(claimed_arr)),
        ])
    }

    /// Returns `rebel.enter` (`RebelProxy:parseData`).
    pub fn enter_rebel(&mut self, player: &PlayerState) -> DtoValue {
        let mut extend_info = BTreeMap::new();
        extend_info.insert(
            player.uid.to_string(),
            DtoValue::map([
                ("uname", DtoValue::from(player.uname.as_str())),
                ("utid", DtoValue::from(player.utid.max(1))),
                ("dress_id", DtoValue::from(player.dress_id)),
                ("guild_name", DtoValue::from(player.guild_name.as_str())),
            ]),
        );
        DtoValue::map([
            ("rebel", DtoValue::Array(Vec::new())),
            ("extendInfo", DtoValue::Map(extend_info)),
            ("max_damage_rank", DtoValue::from(-1i32)),
            ("damage_rank", DtoValue::from(-1i32)),
            ("specialTimeIndex", DtoValue::from(1u32)),
        ])
    }

    /// Attacks a rebel army (`rebel.attack`, `args = [rebelId, attackMode]`).
    pub fn attack_rebel(
        &mut self,
        player: &mut PlayerState,
        rebel_id: u64,
        attack_mode: u32,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let cost_count = if attack_mode == 2 { 2u32 } else { 1u32 };
        let mut staged_st = self.rebel_players.get(&player.uid).cloned().unwrap_or_default();
        Self::normalize_rebel_recovery(&mut staged_st, player.level, now_ts);
        if staged_st.atk_count < cost_count {
            return Err("not_enough_rebel_atk");
        }
        staged_st.atk_count -= cost_count;
        staged_st.last_recovery_time = now_ts;

        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(player);
        let rebel_row_id = ((rebel_id as u32).saturating_sub(1) % 48) + 1;
        let t2 = match gserver_data::authentic_mode("rebel", rebel_row_id) {
            Some(row) if !row.monsters.is_empty() => {
                build_authentic_mode_team2(&row.monsters, 95_000_001, player.level.max(1), 500_101)
            }
            _ => vec![CombatUnit::monster(
                95_000_001,
                500_101,
                0,
                player.level.max(1),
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
        let u2 = build_user_battle_dto(0, "Quân Phản Loạn", player.level.max(1), 0, 8_000, 0);
        let sim = simulate_battle(brid, false, &t1, &t2, u1, u2, &[]);
        let dmg: u64 = sim
            .steps
            .iter()
            .filter(|s| t1.iter().any(|u| u.hid == s.attacker_hid))
            .map(|s| s.damage.max(0) as u64)
            .sum::<u64>()
            .max(1_000);
        let report_blob = sim.to_amf3_report_bytes();

        let pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(15_000)], now_ts)?;
        copy_engine.record_battle(sim);
        staged_st.damage = staged_st.damage.saturating_add(dmg);
        staged_st.max_damage = staged_st.max_damage.max(dmg);
        self.rebel_players.insert(player.uid, staged_st);
        let ret = DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("brid", DtoValue::from(brid)),
            ("damage", DtoValue::from(dmg)),
            ("cost_count", DtoValue::from(cost_count)),
            ("damage_rank", DtoValue::from(1u32)),
            ("max_damage_rank", DtoValue::from(1u32)),
            ("battle_record", DtoValue::Bytes(report_blob)),
            (
                "rebel",
                DtoValue::map([
                    ("id", DtoValue::from(rebel_id.max(1))),
                    ("killer", DtoValue::from(player.uid)),
                    ("hp", DtoValue::from(0u32)),
                    ("atk_count", DtoValue::from(1u32)),
                    ("die_time", DtoValue::from(now_ts)),
                    ("can_thank", DtoValue::from(0u32)),
                ]),
            ),
        ]);
        Ok((ret, pushes))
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
        let (new_atk, new_use) = {
            let cur = self.rebel_players.get(&player.uid);
            let cur_atk = cur.map_or(10, |s| s.atk_count);
            let cur_use = cur.map_or(0, |s| s.use_count);
            (
                cur_atk.checked_add(count).ok_or("buy_limit_reached")?,
                cur_use.checked_add(count).ok_or("buy_limit_reached")?,
            )
        };
        let mut pushes = Vec::new();
        if player.bag.count_by_tid(15007) >= count {
            let deltas = player.bag.consume_item(15007, count)?;
            if let Some(bp) = crate::player::BagState::build_update_push(&deltas, now_ts) {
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

    /// Returns `boss.getBossData` (`WorldBossData:parseData` at `WorldBossData.lua:37-51`).
    pub fn get_boss_data(&self, player: &PlayerState, now_ts: u64) -> DtoValue {
        let atk_hp = self.boss_damage.get(&player.uid).copied().unwrap_or(0);
        DtoValue::map([
            (
                "atker",
                DtoValue::map([
                    ("uid", DtoValue::from(player.uid)),
                    ("uname", DtoValue::from(player.uname.as_str())),
                    ("rank", DtoValue::from(if atk_hp > 0 { 1u32 } else { 0u32 })),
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

    /// Attacks World Boss (`boss.attack`).
    pub fn attack_boss(
        &mut self,
        player: &mut PlayerState,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(player);
        let t2 = vec![CombatUnit::monster(95_100_001, 500_101, 0, 50)];
        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            player.fight_force(),
            player.dress_id,
        );
        let u2 = build_user_battle_dto(0, "Trương Giác Ma Hóa", 50, 0, 500_000, 0);
        let sim = simulate_battle(brid, false, &t1, &t2, u1, u2, &[]);
        let dmg = (player.fight_force() / 2).max(5_000);
        let report_blob = sim.to_amf3_report_bytes();

        let pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(25_000)], now_ts)?;
        copy_engine.record_battle(sim);
        self.boss_cur_hp = (self.boss_cur_hp - dmg as i64).max(0);
        *self.boss_damage.entry(player.uid).or_insert(0) += dmg;
        *self.boss_attack_num.entry(player.uid).or_insert(0) += 1;
        self.boss_last_attack_time.insert(player.uid, now_ts);
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from(1u32)),
                ("brid", DtoValue::from(brid)),
                ("atk_hp", DtoValue::from(dmg)),
                ("attack_time", DtoValue::from(now_ts)),
                ("damage", DtoValue::from(dmg)),
                ("boss_hp", DtoValue::from(self.boss_cur_hp)),
                ("br", DtoValue::Bytes(report_blob.clone())),
                ("fightRet", DtoValue::Bytes(report_blob)),
            ]),
            pushes,
        ))
    }

    /// Returns `boss.getFiendInfo` (`BossProxy:parseData` at `BossProxy.lua:62-84`).
    pub fn get_boss_fiend_info(&self, player: &PlayerState, now_ts: u64) -> DtoValue {
        let atk_hp = self.boss_damage.get(&player.uid).copied().unwrap_or(0);
        let atk_num = self.boss_attack_num.get(&player.uid).copied().unwrap_or(0);
        let attack_time = self
            .boss_last_attack_time
            .get(&player.uid)
            .copied()
            .unwrap_or(0);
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
                    ("attack_time", DtoValue::from(attack_time)),
                    ("attack_num", DtoValue::from(atk_num)),
                    ("buy_num", DtoValue::from(0u32)),
                    ("rank", DtoValue::from(if atk_hp > 0 { 1u32 } else { 0u32 })),
                ]),
            ),
            ("yesterday_list", DtoValue::Array(Vec::new())),
            ("envelope_close", DtoValue::from(0u32)),
            ("open_gold_list", DtoValue::Array(Vec::new())),
            ("open_gold_min", DtoValue::from(0u32)),
        ])
    }

    /// Returns `fiend.getFiendInfo` / `fiend.enter` (`FiendData:parseData` at `FiendData.lua:44-57`).
    pub fn get_fiend_info(&self, now_ts: u64) -> DtoValue {
        DtoValue::map([
            ("is_open_box", DtoValue::from(false)),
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
        let rebel = self.rebel_players.get(&uid);
        if dmg.is_none() && atk_num.is_none() && last_atk.is_none() && rebel.is_none() {
            return None;
        }
        let mut root = BTreeMap::new();
        root.insert("boss_damage".into(), DtoValue::from(dmg.unwrap_or(0)));
        root.insert("boss_attack_num".into(), DtoValue::from(atk_num.unwrap_or(0)));
        root.insert(
            "boss_last_attack_time".into(),
            DtoValue::from(last_atk.unwrap_or(0)),
        );
        if let Some(r) = rebel {
            let claimed: Vec<DtoValue> = r
                .damage_reward_claimed
                .iter()
                .copied()
                .map(DtoValue::from)
                .collect();
            root.insert(
                "rebel".into(),
                DtoValue::map([
                    ("atk_count", DtoValue::from(r.atk_count)),
                    ("use_count", DtoValue::from(r.use_count)),
                    ("damage", DtoValue::from(r.damage)),
                    ("max_damage", DtoValue::from(r.max_damage)),
                    ("share_count", DtoValue::from(r.share_count)),
                    ("attack_share_count", DtoValue::from(r.attack_share_count)),
                    ("last_recovery_time", DtoValue::from(r.last_recovery_time)),
                    ("damage_reward_claimed", DtoValue::Array(claimed)),
                ]),
            );
        }
        Some(DtoValue::Map(root))
    }

    pub fn import_player_state(&mut self, uid: u64, val: &DtoValue) {
        let Some(m) = val.as_map() else {
            return;
        };
        if let Some(v) = m.get("boss_damage").and_then(DtoValue::as_u64) {
            if v > 0 {
                self.boss_damage.insert(uid, v);
            }
        }
        if let Some(v) = m.get("boss_attack_num").and_then(DtoValue::as_u32) {
            if v > 0 {
                self.boss_attack_num.insert(uid, v);
            }
        }
        if let Some(v) = m.get("boss_last_attack_time").and_then(DtoValue::as_u64) {
            if v > 0 {
                self.boss_last_attack_time.insert(uid, v);
            }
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
                for item in arr {
                    if let Some(id) = item.as_u32() {
                        st.damage_reward_claimed.insert(id);
                    }
                }
            }
            self.rebel_players.insert(uid, st);
        }
    }
}

/// Per-city suppression progress tracked per `(uid, city_id)` in `DiscoverEngine`.
#[derive(Debug, Clone)]
pub(super) struct DiscoverCityState {
    pub(super) monster_id: u32,
    pub(super) cur_hp: i64,
    pub(super) max_hp: i64,
    pub(super) attack_times: u32,
    pub(super) kill_num: u32,
}

/// Territory Patrol & Suppression Engine (`DiscoverData.lua`, `DiscoverProxy.lua`, `discover.*`).
#[derive(Debug, Clone, Default)]
pub struct DiscoverEngine {
    pub(super) passed_cities: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) claimed_first_rewards: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) city_states: BTreeMap<(u64, u32), DiscoverCityState>,
    pub(super) patrolling_cities: BTreeMap<(u64, u32), u64>,
    pub(super) elite_max_layer: BTreeMap<u64, u32>,
    pub(super) elite_attack_num: BTreeMap<u64, u32>,
    pub(super) elite_buy_num: BTreeMap<u64, u32>,
}

impl DiscoverEngine {
    pub const MOB_HP: i64 = 20;
    pub const BOSS_HP: i64 = 170;
    pub const NEED_KILL_NUM: u32 = 10;

    /// Authentic `discover.db::discover_choose` mapping verified across all 66 cities:
    /// `(first_mob_id, mob_count, boss_id)`.
    fn city_mob_spec(city_id: u32) -> (u32, u32, u32) {
        let cid = city_id.clamp(1, 66);
        let first_mob = match cid {
            1 => 1,
            2 => 9,
            3 => 17,
            n => 25 + (n - 4) * 12,
        };
        let mob_count = if cid <= 3 { 8 } else { 12 };
        let boss_id = 1_000 + cid;
        (first_mob, mob_count, boss_id)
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

    /// Returns `discover.getRewardCity` (`DiscoverData:parseData`).
    pub fn get_reward_city(&self, uid: u64) -> DtoValue {
        let passed = self.passed_cities.get(&uid);
        let claimed = self.claimed_first_rewards.get(&uid);
        let pass_city: Vec<DtoValue> = passed
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        // `reward` lists passed cities whose first-clear reward has NOT yet been claimed.
        let reward: Vec<DtoValue> = passed
            .map(|s| {
                s.iter()
                    .copied()
                    .filter(|cid| !claimed.is_some_and(|c| c.contains(cid)))
                    .map(DtoValue::from)
                    .collect()
            })
            .unwrap_or_default();
        let kill_num: Vec<DtoValue> = self
            .city_states
            .iter()
            .filter(|&(&(u, _), st)| u == uid && st.kill_num > 0)
            .map(|(&(_, cid), st)| {
                DtoValue::map([
                    ("city", DtoValue::from(cid)),
                    ("kill_num", DtoValue::from(st.kill_num)),
                ])
            })
            .collect();
        let elite_max = self.elite_max_layer.get(&uid).copied().unwrap_or(0);
        let elite_atk = self.elite_attack_num.get(&uid).copied().unwrap_or(0);
        let elite_buy = self.elite_buy_num.get(&uid).copied().unwrap_or(0);
        DtoValue::map([
            ("reward", DtoValue::Array(reward)),
            ("pass_city", DtoValue::Array(pass_city)),
            ("kill_num", DtoValue::Array(kill_num)),
            ("elite_max_layer", DtoValue::from(elite_max)),
            ("elite_cur_layer", DtoValue::from((elite_max + 1).max(1))),
            ("elite_attack_num", DtoValue::from(elite_atk)),
            ("elite_buy_attack_num", DtoValue::from(elite_buy)),
        ])
    }

    /// Returns `discover.getDiscover` (`args = [cityId]`) with live per-city HP & kill progress.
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
            .cloned()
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

    /// Single tap attack on a normal Diệt Phỉ mob (`discover.attack`).
    /// Deducts 1 `energy` (Hoạt Lực), tracks HP accurately, returns `{"energy": 0}` to stop
    /// Auto-Discover cleanly when out of energy, and emits `"new"` + `"kill_reward"` on mob death
    /// (spawning the chapter Boss `1000 + city_id` once `kill_num == 10`).
    pub fn attack_mob(
        &mut self,
        player: &mut PlayerState,
        city_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if city_id == 0 {
            return Err("invalid_city");
        }
        let (first_mob, mob_count, boss_id) = Self::city_mob_spec(city_id);
        let st = self
            .city_states
            .entry((player.uid, city_id))
            .or_insert_with(|| Self::default_city_state(city_id));

        // If already standing on the Boss, return `new` pointing at Boss so client switches to `attackBoss`.
        if st.monster_id == boss_id {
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
        player.energy = player.energy.saturating_sub(1);
        player.energy_time = now_ts;

        // Authentic critical-weighted tap damage (2 or 4, clamped to cur_hp -> ~6-7 taps per 20-HP mob).
        let raw_dmg = if (st.attack_times + st.kill_num).is_multiple_of(3) { 4i64 } else { 3i64 };
        let dmg = raw_dmg.min(st.cur_hp.max(1));
        st.cur_hp = st.cur_hp.saturating_sub(dmg);
        st.attack_times = st.attack_times.saturating_add(1);

        let tap_copper = 95 + i64::from(player.level.max(1)) * 15;
        let mut rewards = vec![RewardEntry::Copper(tap_copper)];
        let mut resp_map = BTreeMap::new();
        resp_map.insert("damage".to_owned(), DtoValue::from(dmg));
        resp_map.insert("sub_energy".to_owned(), DtoValue::from(1u32));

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

            let mut kill_rewards = vec![RewardEntry::Copper(1_500 + i64::from(city_id) * 200)];
            if let Some(city) = gserver_data::authentic_discover_city(city_id) {
                let scan_rewards = authentic_triples_to_rewards(&city.reward_scan);
                if !scan_rewards.is_empty() {
                    let pick = scan_rewards[(st.kill_num as usize) % scan_rewards.len()];
                    kill_rewards.push(pick);
                } else {
                    kill_rewards.push(RewardEntry::Item { tid: 181_001, qty: 1 });
                }
            } else {
                kill_rewards.push(RewardEntry::Item { tid: 181_001, qty: 1 });
            }
            rewards.extend_from_slice(&kill_rewards);
            resp_map.insert(
                "new".to_owned(),
                DtoValue::map([
                    ("monster_id", DtoValue::from(next_id)),
                    ("cur_hp", DtoValue::from(next_hp)),
                ]),
            );
            resp_map.insert(
                "kill_reward".to_owned(),
                build_copy_drop_dto(&kill_rewards),
            );
        }

        let mut pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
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

    /// One-tap mob sweep (`discover.quickAttack` / `CS_DISCOVER_SWEEP`) consuming exact remaining taps
    /// up to `player.energy`.
    pub fn quick_attack(
        &mut self,
        player: &mut PlayerState,
        city_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if city_id == 0 {
            return Err("invalid_city");
        }
        let (first_mob, mob_count, boss_id) = Self::city_mob_spec(city_id);
        let st = self
            .city_states
            .entry((player.uid, city_id))
            .or_insert_with(|| Self::default_city_state(city_id));

        if st.monster_id == boss_id {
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

        let taps_needed = ((st.cur_hp + 2) / 3).max(1) as u32;
        let taps = taps_needed.min(player.energy);
        player.energy = player.energy.saturating_sub(taps);
        player.energy_time = now_ts;

        let dmg = (i64::from(taps) * 3).min(st.cur_hp.max(1));
        st.cur_hp = st.cur_hp.saturating_sub(dmg);
        st.attack_times = st.attack_times.saturating_add(taps);

        let tap_copper = (95 + i64::from(player.level.max(1)) * 15) * i64::from(taps);
        let mut rewards = vec![RewardEntry::Copper(tap_copper)];
        let mut resp_map = BTreeMap::new();
        resp_map.insert("damage".to_owned(), DtoValue::from(dmg));
        resp_map.insert("sub_energy".to_owned(), DtoValue::from(taps));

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

            let mut kill_rewards = vec![RewardEntry::Copper(1_500 + i64::from(city_id) * 200)];
            if let Some(city) = gserver_data::authentic_discover_city(city_id) {
                let scan_rewards = authentic_triples_to_rewards(&city.reward_scan);
                if !scan_rewards.is_empty() {
                    let pick = scan_rewards[(st.kill_num as usize) % scan_rewards.len()];
                    kill_rewards.push(pick);
                } else {
                    kill_rewards.push(RewardEntry::Item { tid: 181_001, qty: 1 });
                }
            } else {
                kill_rewards.push(RewardEntry::Item { tid: 181_001, qty: 1 });
            }
            rewards.extend_from_slice(&kill_rewards);
            resp_map.insert(
                "new".to_owned(),
                DtoValue::map([
                    ("monster_id", DtoValue::from(next_id)),
                    ("cur_hp", DtoValue::from(next_hp)),
                ]),
            );
            resp_map.insert(
                "kill_reward".to_owned(),
                build_copy_drop_dto(&kill_rewards),
            );
        }

        let mut pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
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

    /// Starts a Diệt Phỉ Boss battle (`discover.attackBoss` / legacy `attack`).
    pub fn attack(
        &mut self,
        player: &PlayerState,
        city_id: u32,
        copy_engine: &mut CopyCampaignEngine,
    ) -> Result<DtoValue, &'static str> {
        if city_id == 0 {
            return Err("invalid_city");
        }
        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(player);
        let city = gserver_data::authentic_discover_city(city_id);
        let t2 = match city {
            Some(c) if !c.boss_monsters.is_empty() => {
                build_authentic_mode_team2(&c.boss_monsters, 96_000_001, player.level.max(1), 1_010_111)
            }
            _ => vec![CombatUnit::monster(
                96_000_001,
                1_010_111,
                0,
                player.level.max(1),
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
        let fallback_boss_name = format!("Thủ Lĩnh_{city_id}");
        let boss_name = city
            .map(|c| c.boss_name.as_str())
            .filter(|s| !s.is_empty())
            .unwrap_or(&fallback_boss_name);
        let u2 = build_user_battle_dto(0, boss_name, player.level.max(1), 0, 5_000, 0);
        let sim = simulate_battle(brid, false, &t1, &t2, u1, u2, &[]);
        let mut dto = sim.server_attack_dto.clone();
        let dmg = (player.fight_force() / 10).max(1_000);
        if let DtoValue::Map(ref mut m) = dto {
            m.insert("damage".to_owned(), DtoValue::from(dmg));
        }
        copy_engine.record_battle(sim);
        Ok(dto)
    }

    /// Settles Diệt Phỉ Boss victory (`discover.passBoss`, `discover.pass`, `discover.attackBossBack`),
    /// marking `city_id` cleared (`is_pass = 1`), resetting `kill_num = 0`, and spawning fresh mob #1.
    pub fn pass(
        &mut self,
        player: &mut PlayerState,
        city_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if city_id == 0 {
            return Err("invalid_city");
        }
        let mut boss_rewards = vec![RewardEntry::Copper(20_000 + i64::from(city_id) * 2_000)];
        if let Some(city) = gserver_data::authentic_discover_city(city_id) {
            let db_rewards = authentic_triples_to_rewards(&city.pass_reward);
            if !db_rewards.is_empty() {
                boss_rewards.extend(db_rewards);
            } else {
                boss_rewards.push(RewardEntry::Item { tid: 181_002, qty: 1 });
            }
        } else {
            boss_rewards.push(RewardEntry::Item { tid: 181_002, qty: 1 });
        }
        let pushes = grant_rewards_to_player(player, &boss_rewards, now_ts)?;
        self.passed_cities.entry(player.uid).or_default().insert(city_id);
        let fresh = Self::default_city_state(city_id);
        let monster_id = fresh.monster_id;
        let cur_hp = fresh.cur_hp;
        self.city_states.insert((player.uid, city_id), fresh);
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("kill_reward", build_copy_drop_dto(&boss_rewards)),
                (
                    "new",
                    DtoValue::map([
                        ("cur_hp", DtoValue::from(cur_hp)),
                        ("monster_id", DtoValue::from(monster_id)),
                    ]),
                ),
            ]),
            pushes,
        ))
    }

    /// Claims one-time first-clear reward for a passed Diệt Phỉ city (`discover.receivePassReward`).
    pub fn receive_pass_reward(
        &mut self,
        player: &mut PlayerState,
        city_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if city_id == 0 {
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
                RewardEntry::Item { tid: 181_002, qty: 2 },
            ];
        }
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.claimed_first_rewards
            .entry(player.uid)
            .or_default()
            .insert(city_id);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn patrol(&mut self, uid: u64, city_id: u32, now_ts: u64) -> Result<DtoValue, &'static str> {
        if city_id == 0 {
            return Err("invalid_city");
        }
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
        let mut cities = BTreeMap::new();
        for (&(u, cid), st) in &self.city_states {
            if u == uid {
                cities.insert(
                    cid.to_string(),
                    DtoValue::map([
                        ("monster_id", DtoValue::from(st.monster_id)),
                        ("cur_hp", DtoValue::from(st.cur_hp)),
                        ("max_hp", DtoValue::from(st.max_hp)),
                        ("attack_times", DtoValue::from(st.attack_times)),
                        ("kill_num", DtoValue::from(st.kill_num)),
                    ]),
                );
            }
        }
        let mut patrols = BTreeMap::new();
        for (&(u, cid), &ts) in &self.patrolling_cities {
            if u == uid {
                patrols.insert(cid.to_string(), DtoValue::from(ts));
            }
        }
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
        let Some(m) = val.as_map() else {
            return;
        };
        if let Some(arr) = m.get("passed_cities").and_then(DtoValue::as_array) {
            let entry = self.passed_cities.entry(uid).or_default();
            for v in arr {
                if let Some(cid) = v.as_u32() {
                    entry.insert(cid);
                }
            }
        }
        if let Some(arr) = m.get("claimed_first_rewards").and_then(DtoValue::as_array) {
            let entry = self.claimed_first_rewards.entry(uid).or_default();
            for v in arr {
                if let Some(cid) = v.as_u32() {
                    entry.insert(cid);
                }
            }
        }
        if let Some(cm) = m.get("city_states").and_then(DtoValue::as_map) {
            for (k, v) in cm {
                if let (Ok(cid), Some(sm)) = (k.parse::<u32>(), v.as_map()) {
                    let def = Self::default_city_state(cid);
                    let st = DiscoverCityState {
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
                        kill_num: sm
                            .get("kill_num")
                            .and_then(DtoValue::as_u32)
                            .unwrap_or(0),
                    };
                    self.city_states.insert((uid, cid), st);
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
        if let Some(v) = m.get("elite_max_layer").and_then(DtoValue::as_u32) {
            if v > 0 {
                self.elite_max_layer.insert(uid, v);
            }
        }
        if let Some(v) = m.get("elite_attack_num").and_then(DtoValue::as_u32) {
            if v > 0 {
                self.elite_attack_num.insert(uid, v);
            }
        }
        if let Some(v) = m.get("elite_buy_num").and_then(DtoValue::as_u32) {
            if v > 0 {
                self.elite_buy_num.insert(uid, v);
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
}

pub(super) fn build_boss_rush_va_copy(cleared: &BTreeSet<u32>, label: &str) -> DtoValue {
    let mut va_copy = BTreeMap::new();
    for id in 1..=10u32 {
        let max_hp = i64::from(id) * 50_000;
        let cur_hp = if cleared.contains(&id) { 0 } else { max_hp };
        va_copy.insert(
            id.to_string(),
            DtoValue::map([
                ("va_curhp", DtoValue::map([("1", DtoValue::from(cur_hp))])),
                ("va_maxhp", DtoValue::map([("1", DtoValue::from(max_hp))])),
                (
                    "va_player_extra",
                    DtoValue::map([
                        ("name", DtoValue::from(format!("{label}_{id}"))),
                        ("quality", DtoValue::from(6u32)),
                        ("fight_force", DtoValue::from(u64::from(id) * 50_000)),
                    ]),
                ),
            ]),
        );
    }
    DtoValue::Map(va_copy)
}

/// Devil Copy Engine (`DevilCopyData.lua`, `DevilCopyProxy.lua`, `devil/devil_copy.json` IDs `1..=10`).
#[derive(Debug, Clone, Default)]
pub struct DevilCopyEngine {
    pub(super) states: BTreeMap<u64, BossRushState>,
}

impl DevilCopyEngine {
    pub fn get_login_info(&mut self, uid: u64) -> DtoValue {
        let st = self.states.entry(uid).or_default();
        DtoValue::map([
            ("win_chapter", DtoValue::from(st.win_chapter)),
            ("defeat_num", DtoValue::from(st.defeat_num)),
            ("buy_num", DtoValue::from(st.buy_num)),
        ])
    }

    pub fn get_info(&mut self, uid: u64) -> DtoValue {
        let st = self.states.entry(uid).or_default();
        DtoValue::map([
            ("win_chapter", DtoValue::from(st.win_chapter)),
            ("defeat_num", DtoValue::from(st.defeat_num)),
            ("buy_num", DtoValue::from(st.buy_num)),
            (
                "va_copy",
                build_boss_rush_va_copy(&st.cleared_ids, "MaHoaThuLinh"),
            ),
        ])
    }

    pub fn get_copy(&self, stage_id: u32) -> DtoValue {
        DtoValue::map([(
            "va_team",
            DtoValue::map([
                ("name", DtoValue::from(format!("MaHoaThuLinh_{stage_id}"))),
                ("quality", DtoValue::from(6u32)),
                ("fight_force", DtoValue::from(u64::from(stage_id.max(1)) * 50_000)),
            ]),
        )])
    }

    pub fn attack(
        &mut self,
        player: &PlayerState,
        stage_id: u32,
        copy_engine: &mut CopyCampaignEngine,
    ) -> Result<DtoValue, &'static str> {
        if !(1..=10).contains(&stage_id) {
            return Err("invalid_devil_stage");
        }
        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(player);
        let devil_row = gserver_data::authentic_mode("devil", stage_id);
        let t2 = match devil_row {
            Some(row) if !row.monsters.is_empty() => {
                build_authentic_mode_team2(&row.monsters, 97_000_001, stage_id * 10, 600_101)
            }
            _ => vec![CombatUnit::monster(97_000_001, 600_101, 0, stage_id * 10)],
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
        let boss_name = devil_row
            .map(|r| r.extra.as_str())
            .filter(|s| !s.is_empty())
            .unwrap_or("Ma Hóa Cường Đạo");
        let u2 = build_user_battle_dto(0, boss_name, stage_id * 10, 0, 50_000, 0);
        let sim = simulate_battle(brid, false, &t1, &t2, u1, u2, &[]);
        let dto = sim.server_attack_dto.clone();
        copy_engine.record_battle(sim);
        Ok(dto)
    }

    pub fn pass(
        &mut self,
        player: &mut PlayerState,
        stage_id: u32,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(1..=10).contains(&stage_id) {
            return Err("invalid_devil_stage");
        }
        {
            let st = self.states.entry(player.uid).or_default();
            if st.cleared_ids.contains(&stage_id) {
                return Err("stage_already_cleared");
            }
            if st.defeat_num >= 3u32.saturating_add(st.buy_num) {
                return Err("attack_limit_reached");
            }
        }
        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(player);
        let devil_row = gserver_data::authentic_mode("devil", stage_id);
        let t2 = match devil_row {
            Some(row) if !row.monsters.is_empty() => {
                build_authentic_mode_team2(&row.monsters, 97_000_002, stage_id * 10, 180_000_101)
            }
            _ => vec![CombatUnit::monster(97_000_002, 180_000_101, 0, stage_id * 10)],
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
        let u2 = build_user_battle_dto(0, "Ma Hóa Cường Đạo", stage_id, 0, 5_000, 0);
        let sim = simulate_battle(brid, false, &t1, &t2, u1, u2, &[]);
        let won = sim.is_win;
        let report_blob = sim.to_amf3_report_bytes();

        if !won {
            copy_engine.record_battle(sim);
            let st = self.states.entry(player.uid).or_default();
            st.defeat_num = st.defeat_num.saturating_add(1);
            return Ok((
                DtoValue::map([
                    ("battle_result", DtoValue::from(2u32)),
                    ("va_copy", DtoValue::Map(BTreeMap::new())),
                    ("fightReport", DtoValue::Bytes(report_blob)),
                ]),
                Vec::new(),
            ));
        }
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Item {
                tid: 19090,
                qty: 10 * stage_id,
            }],
            now_ts,
        )?;
        copy_engine.record_battle(sim);
        let st = self.states.entry(player.uid).or_default();
        st.cleared_ids.insert(stage_id);
        if stage_id == 10 && st.win_chapter < 4 {
            st.win_chapter += 1;
            if st.win_chapter < 4 {
                st.cleared_ids.clear();
            }
        }
        let pass_copy_reward = DtoValue::array([
            DtoValue::array([
                DtoValue::from(64u32),
                DtoValue::from(0u32),
                DtoValue::from(150u32 * stage_id),
            ]),
            DtoValue::array([
                DtoValue::from(4u32),
                DtoValue::from(19090u32),
                DtoValue::from(10u32 * stage_id),
            ]),
        ]);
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

    pub fn buy_attack_times(
        &mut self,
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
        let cur_buy = self.states.get(&player.uid).map_or(0, |s| s.buy_num);
        let new_buy = cur_buy.checked_add(count).ok_or("buy_limit_reached")?;
        player.gold -= cost;
        self.states.entry(player.uid).or_default().buy_num = new_buy;
        let pushes = vec![PlayerState::build_user_update_push(
            [("gold", DtoValue::from(player.gold))],
            now_ts,
        )];
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let st = self.states.get(&uid)?;
        let cleared: Vec<DtoValue> = st.cleared_ids.iter().copied().map(DtoValue::from).collect();
        Some(DtoValue::map([
            ("win_chapter", DtoValue::from(st.win_chapter)),
            ("defeat_num", DtoValue::from(st.defeat_num)),
            ("buy_num", DtoValue::from(st.buy_num)),
            ("cleared_ids", DtoValue::Array(cleared)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, val: &DtoValue) {
        let Some(m) = val.as_map() else {
            return;
        };
        let mut st = BossRushState {
            win_chapter: m.get("win_chapter").and_then(DtoValue::as_u32).unwrap_or(0),
            defeat_num: m.get("defeat_num").and_then(DtoValue::as_u32).unwrap_or(0),
            buy_num: m.get("buy_num").and_then(DtoValue::as_u32).unwrap_or(0),
            cleared_ids: BTreeSet::new(),
        };
        if let Some(arr) = m.get("cleared_ids").and_then(DtoValue::as_array) {
            for v in arr {
                if let Some(id) = v.as_u32() {
                    st.cleared_ids.insert(id);
                }
            }
        }
        self.states.insert(uid, st);
    }
}

/// Soaring Copy Engine (`SoaringCopyData.lua`, `SoaringCopyProxy.lua`, `soaring/soaring_copy.json` IDs `1..=10`).
#[derive(Debug, Clone, Default)]
pub struct SoaringCopyEngine {
    pub(super) states: BTreeMap<u64, BossRushState>,
}

impl SoaringCopyEngine {
    pub fn get_login_info(&mut self, uid: u64) -> DtoValue {
        let st = self.states.entry(uid).or_default();
        DtoValue::map([
            ("win_chapter", DtoValue::from(st.win_chapter)),
            ("defeat_num", DtoValue::from(st.defeat_num)),
            ("buy_num", DtoValue::from(st.buy_num)),
        ])
    }

    pub fn get_info(&mut self, uid: u64) -> DtoValue {
        let st = self.states.entry(uid).or_default();
        DtoValue::map([
            ("win_chapter", DtoValue::from(st.win_chapter)),
            ("defeat_num", DtoValue::from(st.defeat_num)),
            ("buy_num", DtoValue::from(st.buy_num)),
            (
                "va_copy",
                build_boss_rush_va_copy(&st.cleared_ids, "TienGioiThuLinh"),
            ),
        ])
    }

    pub fn get_copy(&self, stage_id: u32) -> DtoValue {
        DtoValue::map([(
            "va_team",
            DtoValue::map([
                ("name", DtoValue::from(format!("Lạc Tiên Nữ_{stage_id}"))),
                ("quality", DtoValue::from(6u32)),
                ("fight_force", DtoValue::from(u64::from(stage_id.max(1)) * 60_000)),
            ]),
        )])
    }

    pub fn attack(
        &mut self,
        player: &PlayerState,
        stage_id: u32,
        copy_engine: &mut CopyCampaignEngine,
    ) -> Result<DtoValue, &'static str> {
        if !(1..=10).contains(&stage_id) {
            return Err("invalid_soaring_stage");
        }
        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(player);
        let soaring_row = gserver_data::authentic_mode("soaring", stage_id);
        let t2 = match soaring_row {
            Some(row) if !row.monsters.is_empty() => {
                build_authentic_mode_team2(&row.monsters, 98_000_001, stage_id * 10, 600_102)
            }
            _ => vec![CombatUnit::monster(98_000_001, 600_102, 0, stage_id * 10)],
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
        let boss_name = soaring_row
            .map(|r| r.extra.as_str())
            .filter(|s| !s.is_empty())
            .unwrap_or("Lạc Tiên Nữ");
        let u2 = build_user_battle_dto(0, boss_name, stage_id * 10, 0, 60_000, 0);
        let sim = simulate_battle(brid, false, &t1, &t2, u1, u2, &[]);
        let dto = sim.server_attack_dto.clone();
        copy_engine.record_battle(sim);
        Ok(dto)
    }

    pub fn pass(
        &mut self,
        player: &mut PlayerState,
        stage_id: u32,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(1..=10).contains(&stage_id) {
            return Err("invalid_soaring_stage");
        }
        {
            let st = self.states.entry(player.uid).or_default();
            if st.cleared_ids.contains(&stage_id) {
                return Err("stage_already_cleared");
            }
            if st.defeat_num >= 3u32.saturating_add(st.buy_num) {
                return Err("attack_limit_reached");
            }
        }
        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(player);
        let soaring_row = gserver_data::authentic_mode("soaring", stage_id);
        let t2 = match soaring_row {
            Some(row) if !row.monsters.is_empty() => {
                build_authentic_mode_team2(&row.monsters, 98_000_002, stage_id * 10, 180_000_101)
            }
            _ => vec![CombatUnit::monster(98_000_002, 180_000_101, 0, stage_id * 10)],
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
        let u2 = build_user_battle_dto(0, "Lạc Tiên Nữ", stage_id, 0, 6_000, 0);
        let sim = simulate_battle(brid, false, &t1, &t2, u1, u2, &[]);
        let won = sim.is_win;
        let report_blob = sim.to_amf3_report_bytes();

        if !won {
            copy_engine.record_battle(sim);
            let st = self.states.entry(player.uid).or_default();
            st.defeat_num = st.defeat_num.saturating_add(1);
            return Ok((
                DtoValue::map([
                    ("battle_result", DtoValue::from(2u32)),
                    ("va_copy", DtoValue::Map(BTreeMap::new())),
                    ("fightReport", DtoValue::Bytes(report_blob)),
                ]),
                Vec::new(),
            ));
        }
        let pushes = grant_rewards_to_player(player, &[RewardEntry::Copper(30_000)], now_ts)?;
        copy_engine.record_battle(sim);
        let st = self.states.entry(player.uid).or_default();
        st.cleared_ids.insert(stage_id);
        if stage_id == 10 && st.win_chapter < 4 {
            st.win_chapter += 1;
            if st.win_chapter < 4 {
                st.cleared_ids.clear();
            }
        }
        let pass_copy_reward = DtoValue::array([
            DtoValue::array([
                DtoValue::from(78u32),
                DtoValue::from(0u32),
                DtoValue::from(300u32 * stage_id),
            ]),
            DtoValue::array([
                DtoValue::from(106u32),
                DtoValue::from(0u32),
                DtoValue::from(100u32 * stage_id),
            ]),
        ]);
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

    pub fn buy_attack_times(
        &mut self,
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
        let cur_buy = self.states.get(&player.uid).map_or(0, |s| s.buy_num);
        let new_buy = cur_buy.checked_add(count).ok_or("buy_limit_reached")?;
        player.gold -= cost;
        self.states.entry(player.uid).or_default().buy_num = new_buy;
        let pushes = vec![PlayerState::build_user_update_push(
            [("gold", DtoValue::from(player.gold))],
            now_ts,
        )];
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let st = self.states.get(&uid)?;
        let cleared: Vec<DtoValue> = st.cleared_ids.iter().copied().map(DtoValue::from).collect();
        Some(DtoValue::map([
            ("win_chapter", DtoValue::from(st.win_chapter)),
            ("defeat_num", DtoValue::from(st.defeat_num)),
            ("buy_num", DtoValue::from(st.buy_num)),
            ("cleared_ids", DtoValue::Array(cleared)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, val: &DtoValue) {
        let Some(m) = val.as_map() else {
            return;
        };
        let mut st = BossRushState {
            win_chapter: m.get("win_chapter").and_then(DtoValue::as_u32).unwrap_or(0),
            defeat_num: m.get("defeat_num").and_then(DtoValue::as_u32).unwrap_or(0),
            buy_num: m.get("buy_num").and_then(DtoValue::as_u32).unwrap_or(0),
            cleared_ids: BTreeSet::new(),
        };
        if let Some(arr) = m.get("cleared_ids").and_then(DtoValue::as_array) {
            for v in arr {
                if let Some(id) = v.as_u32() {
                    st.cleared_ids.insert(id);
                }
            }
        }
        self.states.insert(uid, st);
    }
}

