use std::collections::{BTreeMap, BTreeSet, HashMap};

use super::*;
use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::{BagState, HeroInstance, PlayerState};
use crate::protocol::{push, DtoValue, PushPacket};

#[derive(Debug, Clone)]
pub struct ArenaCompetitor {
    pub uid: u64,
    pub uname: String,
    pub level: u32,
    pub fight_force: u64,
    pub position: u32,
    pub is_npc: bool,
    pub utid: u32,
    pub lead_htid: u32,
}

impl ArenaCompetitor {
    pub fn protagonist_utid(&self) -> u32 {
        normalize_protagonist_utid(self.utid, self.uid)
    }

    pub fn to_dto(&self) -> DtoValue {
        DtoValue::map([
            ("uid", DtoValue::from(self.uid)),
            ("uname", DtoValue::from(self.uname.as_str())),
            ("utid", DtoValue::from(self.protagonist_utid())),
            ("htid", DtoValue::from(self.lead_htid.max(1))),
            ("level", DtoValue::from(self.level)),
            ("quality", DtoValue::from(4u32)),
            ("dress_id", DtoValue::from(0u32)),
            ("fight_force", DtoValue::from(self.fight_force)),
            ("position", DtoValue::from(self.position)),
            (
                "teamId",
                DtoValue::from(if self.is_npc { self.position } else { 0 }),
            ),
        ])
    }

    fn to_tm_dto(&self, rank: u32, server_num: u32) -> DtoValue {
        DtoValue::map([
            ("rank", DtoValue::from(rank)),
            ("server_id", DtoValue::from(server_num)),
            ("uid", DtoValue::from(self.uid)),
            ("pid", DtoValue::from(format!("pid_{}", self.uid))),
            ("utid", DtoValue::from(self.protagonist_utid())),
            ("uname", DtoValue::from(self.uname.as_str())),
            ("level", DtoValue::from(self.level)),
            ("fight_force", DtoValue::from(self.fight_force)),
            ("avatar_id", DtoValue::from(self.lead_htid.max(1))),
            ("quality", DtoValue::from(5u32)),
            ("title_id", DtoValue::from(0u32)),
            ("guild_name", DtoValue::from("")),
        ])
    }
}

#[derive(Debug, Clone)]
pub struct ArenaEngine {
    pub(super) ladder: BTreeMap<u32, ArenaCompetitor>,
    pub(super) uid_to_pos: HashMap<u64, u32>,
    pub(super) pid_to_uid: HashMap<String, u64>,
    pub(super) player_snapshots: HashMap<u64, CombatPlayerSnapshot>,
    pub(super) history_min_pos: BTreeMap<u64, u32>,
    pub(super) attacks_used: BTreeMap<u64, u32>,
    pub(super) attacks_bought: BTreeMap<u64, u32>,
    pub(super) wins_today: BTreeMap<u64, u32>,
    pub(super) claimed_num_rewards: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) last_reward_time: BTreeMap<u64, u64>,
    pub(super) rank_reward_claimed_day: BTreeMap<u64, u64>,
    pub(super) tm_atk_num: BTreeMap<u64, u32>,
    pub(super) tm_rec_day: BTreeMap<u64, u32>,
    pub(super) tm_rec_challenge: BTreeMap<u64, u32>,
    pub(super) tm_defend_num: BTreeMap<u64, u32>,
    pub(super) tm_last_match_refresh: BTreeMap<u64, u64>,
    pub(super) tm_claimed_rank_days: BTreeMap<u64, BTreeSet<u64>>,
    pub(super) tm_day_bucket: BTreeMap<u64, u64>,
}

impl Default for ArenaEngine {
    fn default() -> Self {
        Self::new()
    }
}

impl ArenaEngine {
    pub const BASE_DAILY_LIMIT: u32 = 20;
    pub const BUY_TIMES_PER_PACK: u32 = 5;
    const GUARD_HTIDS: [u32; 15] = [
        401, 201, 101, 301, 204, 106, 312, 406, 107, 207, 304, 403, 116, 314, 310,
    ];

    fn default_guard_competitor(pos: u32) -> ArenaCompetitor {
        let clamped = pos.clamp(1, 15);
        let npc_uid = u64::from(clamped);
        ArenaCompetitor {
            uid: npc_uid,
            uname: format!("ArenaGuard_{clamped}"),
            level: 10 + clamped * 2,
            fight_force: 3_000 + u64::from(16 - clamped) * 1_200,
            position: clamped,
            is_npc: true,
            utid: 1 + (npc_uid % 2) as u32,
            lead_htid: Self::GUARD_HTIDS[(clamped - 1) as usize],
        }
    }

    pub fn new() -> Self {
        let mut ladder = BTreeMap::new();
        let mut uid_to_pos = HashMap::with_capacity(32);
        for pos in 1..=15u32 {
            let guard = Self::default_guard_competitor(pos);
            uid_to_pos.insert(guard.uid, pos);
            ladder.insert(pos, guard);
        }
        Self {
            ladder,
            uid_to_pos,
            pid_to_uid: HashMap::new(),
            player_snapshots: HashMap::new(),
            history_min_pos: BTreeMap::new(),
            attacks_used: BTreeMap::new(),
            attacks_bought: BTreeMap::new(),
            wins_today: BTreeMap::new(),
            claimed_num_rewards: BTreeMap::new(),
            last_reward_time: BTreeMap::new(),
            rank_reward_claimed_day: BTreeMap::new(),
            tm_atk_num: BTreeMap::new(),
            tm_rec_day: BTreeMap::new(),
            tm_rec_challenge: BTreeMap::new(),
            tm_defend_num: BTreeMap::new(),
            tm_last_match_refresh: BTreeMap::new(),
            tm_claimed_rank_days: BTreeMap::new(),
            tm_day_bucket: BTreeMap::new(),
        }
    }

    fn resolve_player_lead_htid(player: &PlayerState) -> u32 {
        player
            .roster
            .formation
            .iter()
            .copied()
            .find(|&hid| hid != 0)
            .and_then(|hid| player.roster.heroes.get(&hid))
            .map(|h| h.htid)
            .filter(|&htid| htid > 0)
            .unwrap_or_else(|| player.utid.max(1))
    }

    pub fn sync_player_snapshot(&mut self, player: &PlayerState) {
        if !player.pid.is_empty()
            && self.pid_to_uid.get(player.pid.as_str()).copied() != Some(player.uid)
        {
            self.pid_to_uid.insert(player.pid.clone(), player.uid);
        }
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
            self.sync_player_snapshot(p);
        }
    }

    pub fn seed_competitors_with_htid(&mut self, entries: Vec<(u64, String, u32, u64, u32, u32)>) {
        if entries.is_empty() {
            return;
        }
        self.ladder.clear();
        self.uid_to_pos.clear();
        self.uid_to_pos.reserve(entries.len());
        for (uid, uname, level, fight_force, position, lead_htid) in entries {
            if position == 0 {
                continue;
            }
            let resolved_htid = if is_valid_hero_template_id(lead_htid) {
                lead_htid
            } else {
                Self::GUARD_HTIDS[((position - 1) as usize) % Self::GUARD_HTIDS.len()]
            };
            self.ladder.insert(
                position,
                ArenaCompetitor {
                    uid,
                    uname,
                    level: level.max(1),
                    fight_force,
                    position,
                    is_npc: true,
                    utid: normalize_protagonist_utid(lead_htid, uid),
                    lead_htid: resolved_htid,
                },
            );
            self.uid_to_pos.insert(uid, position);
        }
    }

    fn ensure_registered_with_fc(&mut self, player: &PlayerState, player_fc: u64) -> u32 {
        self.sync_player_snapshot(player);
        let lead_htid = Self::resolve_player_lead_htid(player);
        let utid = normalize_protagonist_utid(player.utid, player.uid);
        if let Some(&pos) = self.uid_to_pos.get(&player.uid) {
            if let Some(entry) = self.ladder.get_mut(&pos) {
                if entry.uname != player.uname {
                    entry.uname.clone_from(&player.uname);
                }
                entry.level = player.level;
                entry.fight_force = player_fc;
                entry.is_npc = false;
                entry.utid = utid;
                entry.lead_htid = lead_htid;
            }
            self.history_min_pos
                .entry(player.uid)
                .and_modify(|m| *m = (*m).min(pos))
                .or_insert(pos);
            return pos;
        }
        let next_pos = self.ladder.last_key_value().map_or(1, |(&k, _)| k + 1);
        self.ladder.insert(
            next_pos,
            ArenaCompetitor {
                uid: player.uid,
                uname: player.uname.clone(),
                level: player.level,
                fight_force: player_fc,
                position: next_pos,
                is_npc: false,
                utid,
                lead_htid,
            },
        );
        self.uid_to_pos.insert(player.uid, next_pos);
        self.history_min_pos.insert(player.uid, next_pos);
        next_pos
    }

    pub fn ensure_registered(&mut self, player: &PlayerState) -> u32 {
        self.ensure_registered_with_fc(player, player.fight_force())
    }

    fn resolve_defender_party(
        &self,
        defender: &ArenaCompetitor,
        all_players: Option<&BTreeMap<u64, PlayerState>>,
        guard_hid_base: u64,
    ) -> (Vec<CombatUnit>, DtoValue, u64) {
        if let Some(def_p) = all_players.and_then(|m| m.get(&defender.uid)) {
            let (units, def_fc) = extract_player_combat_units_with_fc(def_p);
            let u2 = build_user_battle_dto_with_utid(
                def_p.uid,
                &def_p.uname,
                def_p.utid,
                def_p.level,
                def_p.vip,
                def_fc,
                def_p.dress_id,
            );
            return (units, u2, def_fc);
        }

        if let Some(def_snap) = self.player_snapshots.get(&defender.uid) {
            let (units, def_fc) = def_snap.extract_combat_units_with_fc();
            let u2 = build_user_battle_dto_with_utid(
                def_snap.uid,
                &def_snap.uname,
                def_snap.utid,
                def_snap.level,
                def_snap.vip,
                def_fc,
                def_snap.dress_id,
            );
            return (units, u2, def_fc);
        }

        let def_htid = if defender.lead_htid > 0 {
            defender.lead_htid
        } else {
            310
        };
        let def_fc = defender.fight_force.max(500);
        let units =
            build_scaled_guard_team(guard_hid_base, def_htid, defender.level.max(1), def_fc);
        let u2 = build_user_battle_dto_with_utid(
            defender.uid,
            &defender.uname,
            defender.protagonist_utid(),
            defender.level.max(1),
            0,
            def_fc,
            0,
        );
        (units, u2, def_fc)
    }

    fn top10_and_opponents(&self, my_pos: u32) -> (Vec<DtoValue>, Vec<DtoValue>) {
        let mut top10 = Vec::with_capacity(10);
        for (_, c) in self.ladder.range(1..=10) {
            top10.push(c.to_dto());
        }
        let start = my_pos.saturating_sub(4).max(1);
        let end = (my_pos + 3).max(start);
        let mut opponents = Vec::with_capacity((end - start + 1) as usize);
        for (&pos, c) in self.ladder.range(start..=end) {
            if pos != my_pos {
                opponents.push(c.to_dto());
            }
        }
        (top10, opponents)
    }

    fn build_flop_draw_dto() -> DtoValue {
        DtoValue::map([
            (
                "real",
                DtoValue::map([("copper", DtoValue::from(5_000i64))]),
            ),
            ("show1", DtoValue::map([("gold", DtoValue::from(10i64))])),
            ("show2", DtoValue::map([("soul", DtoValue::from(50u64))])),
        ])
    }

    pub fn enter_arena(&mut self, player: &PlayerState) -> DtoValue {
        self.enter_arena_at(player, 0)
    }

    pub fn enter_arena_at(&mut self, player: &PlayerState, now_ts: u64) -> DtoValue {
        let my_pos = self.ensure_registered(player);
        let hist_min = self
            .history_min_pos
            .get(&player.uid)
            .copied()
            .unwrap_or(my_pos);
        let (top10, opponents) = self.top10_and_opponents(my_pos);
        let used = self.attacks_used.get(&player.uid).copied().unwrap_or(0);
        let bought = self.attacks_bought.get(&player.uid).copied().unwrap_or(0);
        let wins = self.wins_today.get(&player.uid).copied().unwrap_or(0);
        let entry = self.last_reward_time.entry(player.uid).or_insert(now_ts);
        if *entry == 0 && now_ts > 0 {
            *entry = now_ts;
        }
        let reward_time = *entry;
        let num_reward: Vec<DtoValue> = self
            .claimed_num_rewards
            .get(&player.uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();

        DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("is_have_challeged", DtoValue::from(u32::from(used > 0))),
            ("position", DtoValue::from(my_pos)),
            ("history_min_position", DtoValue::from(hist_min)),
            ("attack_num", DtoValue::from(used)),
            ("buy_num", DtoValue::from(bought)),
            ("win_num", DtoValue::from(wins)),
            ("reward_time", DtoValue::from(reward_time)),
            ("num_reward", DtoValue::Array(num_reward)),
            (
                "res",
                DtoValue::map([
                    ("position", DtoValue::from(my_pos)),
                    ("history_min_position", DtoValue::from(hist_min)),
                    ("attack_num", DtoValue::from(used)),
                    ("buy_num", DtoValue::from(bought)),
                    ("win_num", DtoValue::from(wins)),
                    ("reward_time", DtoValue::from(reward_time)),
                    ("my_fightCD", DtoValue::from(0u32)),
                    ("reset_cdnum", DtoValue::from(0u32)),
                    ("refresh_num", DtoValue::from(0u32)),
                    ("top10", DtoValue::Array(top10)),
                    ("opponents", DtoValue::Array(opponents)),
                ]),
            ),
        ])
    }

    pub fn get_rank_list(&self) -> DtoValue {
        let mut list = Vec::with_capacity(self.ladder.len().min(50));
        for (_, c) in self.ladder.range(1..=50) {
            list.push(c.to_dto());
        }
        DtoValue::Array(list)
    }

    pub fn refresh_player_list(&mut self, player: &PlayerState) -> DtoValue {
        let my_pos = self.ensure_registered(player);
        let (top10, opponents) = self.top10_and_opponents(my_pos);
        DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("position", DtoValue::from(my_pos)),
            ("top10", DtoValue::Array(top10)),
            ("opponents", DtoValue::Array(opponents)),
        ])
    }

    fn max_today_attacks(&self, uid: u64) -> (u32, u32) {
        let used = self.attacks_used.get(&uid).copied().unwrap_or(0);
        let bought = self.attacks_bought.get(&uid).copied().unwrap_or(0);
        (
            used,
            Self::BASE_DAILY_LIMIT.saturating_add(bought.saturating_mul(Self::BUY_TIMES_PER_PACK)),
        )
    }

    #[allow(clippy::type_complexity)]
    pub fn challenge(
        &mut self,
        player: &mut PlayerState,
        target_pos: u32,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>, Vec<(u64, PushPacket)>), &'static str> {
        self.challenge_internal(player, target_pos, None, copy_engine, now_ts)
    }

    #[allow(clippy::type_complexity)]
    pub fn challenge_with_players(
        &mut self,
        player: &mut PlayerState,
        target_pos: u32,
        all_players: &BTreeMap<u64, PlayerState>,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>, Vec<(u64, PushPacket)>), &'static str> {
        if let Some(def_uid) = self.ladder.get(&target_pos).map(|c| c.uid) {
            if let Some(def_p) = all_players.get(&def_uid) {
                self.sync_player_snapshot(def_p);
            }
        }
        self.challenge_internal(player, target_pos, Some(all_players), copy_engine, now_ts)
    }

    #[allow(clippy::type_complexity)]
    fn challenge_internal(
        &mut self,
        player: &mut PlayerState,
        target_pos: u32,
        all_players: Option<&BTreeMap<u64, PlayerState>>,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>, Vec<(u64, PushPacket)>), &'static str> {
        let (t1, my_fc) = extract_player_combat_units_with_fc(player);
        let my_pos = self.ensure_registered_with_fc(player, my_fc);
        if my_pos == target_pos || (target_pos <= 10 && my_pos > 20) {
            return Err("position_err");
        }
        if !self.ladder.contains_key(&target_pos) {
            return Err("opponents_err");
        }
        let (used, max_today) = self.max_today_attacks(player.uid);
        if used >= max_today {
            return Err("attack_limit_reached");
        }

        let (t2, u2, def_fc) = {
            let defender = &self.ladder[&target_pos];
            self.resolve_defender_party(defender, all_players, defender.uid.max(800_001))
        };
        let brid = copy_engine.alloc_brid();
        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            my_fc,
            player.dress_id,
        );
        let mut sim = simulate_battle(brid, true, &t1, &t2, u1, u2, &[]);
        let report_blob = sim.to_amf3_report_bytes();
        let server_data_dto = std::mem::replace(&mut sim.server_attack_dto, DtoValue::Null);
        let won = sim.is_win;

        let rewards = [
            RewardEntry::ArenaCoin(if won { 50 } else { 25 }),
            RewardEntry::Copper(5_000),
        ];
        let self_pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        copy_engine.record_battle(sim);

        *self.attacks_used.entry(player.uid).or_insert(0) += 1;
        if won {
            *self.wins_today.entry(player.uid).or_insert(0) += 1;
        }

        let mut peer_pushes = Vec::new();
        let mut new_pos = my_pos;
        if won && target_pos < my_pos {
            new_pos = target_pos;
            let mut my_entry = self.ladder.remove(&my_pos).unwrap();
            let mut def_entry = self.ladder.remove(&target_pos).unwrap();
            my_entry.position = target_pos;
            def_entry.position = my_pos;
            self.uid_to_pos.insert(player.uid, target_pos);
            self.uid_to_pos.insert(def_entry.uid, my_pos);
            self.history_min_pos
                .entry(player.uid)
                .and_modify(|m| *m = (*m).min(target_pos))
                .or_insert(target_pos);
            let (def_uid, def_is_npc) = (def_entry.uid, def_entry.is_npc);
            self.ladder.insert(target_pos, my_entry);
            self.ladder.insert(my_pos, def_entry);

            if !def_is_npc {
                let (def_top10, def_opps) = self.top10_and_opponents(my_pos);
                peer_pushes.push((
                    def_uid,
                    PushPacket::new(
                        push::ARENA_DATA_REFRESH,
                        DtoValue::map([
                            ("position", DtoValue::from(my_pos)),
                            ("top10", DtoValue::Array(def_top10)),
                            ("opponents", DtoValue::Array(def_opps)),
                        ]),
                        now_ts,
                    ),
                ));
            }
        }

        let (top10, opponents) = self.top10_and_opponents(new_pos);
        let draw = Self::build_flop_draw_dto();
        let ret = DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("brid", DtoValue::from(brid)),
            ("result", DtoValue::from(u32::from(won))),
            ("position", DtoValue::from(new_pos)),
            ("rank", DtoValue::from(new_pos)),
            (
                "rank_change",
                DtoValue::from(my_pos.saturating_sub(new_pos)),
            ),
            ("oppo_fight_force", DtoValue::from(def_fc)),
            ("top10", DtoValue::Array(top10)),
            ("opponents", DtoValue::Array(opponents)),
            ("draw", draw.clone()),
            ("flop", draw),
            ("reward", build_copy_drop_dto(&rewards)),
            ("serverData", server_data_dto),
            ("battleRecord", DtoValue::Bytes(report_blob.clone())),
            ("fightRet", DtoValue::Bytes(report_blob)),
        ]);
        Ok((ret, self_pushes, peer_pushes))
    }

    pub fn sweep(
        &mut self,
        player: &mut PlayerState,
        target_pos: u32,
        count: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let my_fc = player.fight_force();
        let my_pos = self.ensure_registered_with_fc(player, my_fc);
        if my_pos == target_pos || (target_pos <= 10 && my_pos > 20) {
            return Err("position_err");
        }
        let Some(&ArenaCompetitor {
            uid: def_uid,
            fight_force: comp_fc,
            ..
        }) = self.ladder.get(&target_pos)
        else {
            return Err("opponents_err");
        };
        if count == 0 {
            return Err("invalid_sweep_count");
        }
        let n = count.clamp(1, 5);
        let (used, max_today) = self.max_today_attacks(player.uid);
        if used.saturating_add(n) > max_today {
            return Err("attack_limit_reached");
        }

        let def_fc = self
            .player_snapshots
            .get(&def_uid)
            .map_or(comp_fc, CombatPlayerSnapshot::fight_force);
        let won = (target_pos > my_pos && my_fc.saturating_mul(2) >= def_fc) || my_fc >= def_fc;
        let res_code = u32::from(won);
        let draw = Self::build_flop_draw_dto();
        let mut rounds = Vec::with_capacity(n as usize);
        for _ in 0..n {
            rounds.push(DtoValue::map([
                ("result", DtoValue::from(res_code)),
                ("draw", draw.clone()),
            ]));
        }
        let coin_per_round = if won { 50u64 } else { 25u64 };
        let rewards = [
            RewardEntry::ArenaCoin(coin_per_round * u64::from(n)),
            RewardEntry::Copper(5_000 * i64::from(n)),
        ];
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.attacks_used.insert(player.uid, used + n);
        if won {
            let entry = self.wins_today.entry(player.uid).or_insert(0);
            *entry = entry.saturating_add(n);
        }
        let ret = DtoValue::map([
            ("ret", DtoValue::from("ok")),
            (
                "res",
                DtoValue::map([
                    ("result", DtoValue::from(res_code)),
                    ("draw", draw),
                    ("rounds", DtoValue::Array(rounds.clone())),
                ]),
            ),
            ("rounds", DtoValue::Array(rounds)),
        ]);
        Ok((ret, pushes))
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
        let cost = i64::from(count).checked_mul(20).ok_or("price_overflow")?;
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        let new_bought = self
            .attacks_bought
            .get(&player.uid)
            .copied()
            .unwrap_or(0)
            .checked_add(count)
            .ok_or("buy_limit_reached")?;
        player.gold -= cost;
        self.attacks_bought.insert(player.uid, new_bought);
        let pushes = vec![PlayerState::build_user_update_push(
            [("gold", DtoValue::from(player.gold))],
            now_ts,
        )];
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("buy_num", DtoValue::from(new_bought)),
            ]),
            pushes,
        ))
    }

    pub fn receive_rank_reward(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let cur_day = super::utc7_day_index(now_ts);
        if self.rank_reward_claimed_day.get(&player.uid).copied() == Some(cur_day) {
            return Err("already_claimed");
        }
        let my_pos = self.ensure_registered(player);
        let mut rewards = gserver_data::authentic_arena_rank_reward(my_pos)
            .map(|r| authentic_triples_to_rewards(&r.rewards))
            .unwrap_or_default();
        if rewards.is_empty() {
            rewards = vec![
                RewardEntry::ArenaCoin((300u64).saturating_sub(u64::from(my_pos) * 5).max(50)),
                RewardEntry::Gold(if my_pos <= 10 { 100 } else { 30 }),
                RewardEntry::Copper(50_000),
            ];
        }
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.last_reward_time.insert(player.uid, now_ts);
        self.rank_reward_claimed_day.insert(player.uid, cur_day);
        let triplets = DtoValue::Array(
            rewards
                .into_iter()
                .map(RewardEntry::to_triplet_dto)
                .collect(),
        );
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("reward_time", DtoValue::from(now_ts)),
                ("rewards", triplets),
            ]),
            pushes,
        ))
    }

    pub fn fetch_challenge_num_reward(
        &mut self,
        player: &mut PlayerState,
        reward_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if reward_id == 0 {
            return Err("invalid_reward_id");
        }
        if self
            .claimed_num_rewards
            .get(&player.uid)
            .is_some_and(|s| s.contains(&reward_id))
        {
            return Err("already_claimed");
        }
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::ArenaCoin(100), RewardEntry::Copper(20_000)],
            now_ts,
        )?;
        self.claimed_num_rewards
            .entry(player.uid)
            .or_default()
            .insert(reward_id);
        Ok((DtoValue::map([("ret", DtoValue::from("ok"))]), pushes))
    }

    fn ensure_tm_day(&mut self, uid: u64, now_ts: u64) {
        if now_ts == 0 {
            return;
        }
        let day = super::utc7_day_index(now_ts);
        let prev = self.tm_day_bucket.get(&uid).copied().unwrap_or(day);
        if prev != day {
            self.tm_atk_num.insert(uid, 0);
            self.tm_rec_day.insert(uid, 0);
            self.tm_rec_challenge.insert(uid, 0);
        }
        self.tm_day_bucket.insert(uid, day);
    }

    pub fn tm_get_info(&mut self, player: &PlayerState) -> DtoValue {
        self.tm_get_info_with_time(player, 1_700_000_000)
    }

    pub fn tm_get_info_with_time(&mut self, player: &PlayerState, now_ts: u64) -> DtoValue {
        self.ensure_tm_day(player.uid, now_ts);
        let _ = self.ensure_registered(player);
        let server_num = parse_server_id_num(&player.server_id);
        let mut top_info = Vec::with_capacity(3);
        for (&rank, c) in self.ladder.range(1..=3) {
            top_info.push(c.to_tm_dto(rank, server_num));
        }
        DtoValue::map([
            ("err", DtoValue::from("ok")),
            (
                "atkNum",
                DtoValue::from(self.tm_atk_num.get(&player.uid).copied().unwrap_or(0)),
            ),
            ("curStage", DtoValue::from(1u32)),
            (
                "isRecDay",
                DtoValue::from(self.tm_rec_day.get(&player.uid).copied().unwrap_or(0)),
            ),
            (
                "isRecChallenge",
                DtoValue::from(self.tm_rec_challenge.get(&player.uid).copied().unwrap_or(0)),
            ),
            (
                "rankInfo",
                DtoValue::Array(self.tm_rank_history_entries(player.uid, now_ts)),
            ),
            ("topInfo", DtoValue::Array(top_info)),
        ])
    }

    fn tm_rank_history_entries(&self, uid: u64, now_ts: u64) -> Vec<DtoValue> {
        let atk = self.tm_atk_num.get(&uid).copied().unwrap_or(0);
        let defend = self.tm_defend_num.get(&uid).copied().unwrap_or(0);
        let claimed_days = self.tm_claimed_rank_days.get(&uid);
        let yesterday_ts = super::prev_utc7_midnight_ts(now_ts);
        if atk > 0 || defend > 0 || claimed_days.is_some_and(|s| !s.is_empty()) {
            vec![DtoValue::map([
                ("activityDay", DtoValue::from(yesterday_ts)),
                ("defendNum", DtoValue::from(defend)),
                (
                    "rank",
                    DtoValue::from(self.uid_to_pos.get(&uid).copied().unwrap_or(1).max(1)),
                ),
                ("teamType", DtoValue::from(1u32)),
                (
                    "isRewardRec",
                    DtoValue::from(claimed_days.is_some_and(|s| s.contains(&yesterday_ts))),
                ),
            ])]
        } else {
            Vec::new()
        }
    }

    pub fn tm_match(&mut self, player: &PlayerState, force_refresh: bool, now_ts: u64) -> DtoValue {
        let _ = self.ensure_registered(player);
        let server_num = parse_server_id_num(&player.server_id);
        let last_refresh = self.tm_last_match_refresh.get(&player.uid).copied();
        let in_cd =
            force_refresh && last_refresh.is_some_and(|last| now_ts.saturating_sub(last) < 3);
        if force_refresh && !in_cd {
            self.tm_last_match_refresh.insert(player.uid, now_ts);
        }
        let rem_cd = if force_refresh {
            if in_cd {
                3u64.saturating_sub(now_ts.saturating_sub(last_refresh.unwrap_or(now_ts)))
            } else {
                3
            }
        } else {
            0
        };
        let mut player_info = Vec::with_capacity(4);
        for (&rank, c) in &self.ladder {
            if c.uid != player.uid {
                player_info.push(c.to_tm_dto(rank, server_num));
                if player_info.len() == 4 {
                    break;
                }
            }
        }
        use crate::contracts::{IntoDto, TmArenaMatchResponse, TmArenaMatchStatus};
        TmArenaMatchResponse {
            status: if in_cd {
                TmArenaMatchStatus::InCooldown
            } else {
                TmArenaMatchStatus::Ok
            },
            match_refresh_time: rem_cd,
            atk_num: self.tm_atk_num.get(&player.uid).copied().unwrap_or(0),
            player_info,
        }
        .into_dto()
    }

    fn lookup_uid_by_pid_or_uid(
        &self,
        target_pid_or_uid: &str,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> Option<u64> {
        target_pid_or_uid
            .strip_prefix("pid_")
            .unwrap_or(target_pid_or_uid)
            .parse::<u64>()
            .ok()
            .or_else(|| self.pid_to_uid.get(target_pid_or_uid).copied())
            .or_else(|| {
                all_players
                    .values()
                    .find_map(|p| (p.pid == target_pid_or_uid).then_some(p.uid))
            })
    }

    fn resolve_tm_target<'a>(
        &'a self,
        target_pid_or_uid: &str,
        fallback_level: u32,
        all_players: &'a BTreeMap<u64, PlayerState>,
    ) -> (u64, &'a str, u32, u64, u32, Vec<CombatUnit>) {
        let resolved_uid = self.lookup_uid_by_pid_or_uid(target_pid_or_uid, all_players);
        if let Some(other) = resolved_uid.and_then(|id| all_players.get(&id)) {
            let (units, fc) = extract_player_combat_units_with_fc(other);
            return (
                other.uid,
                other.uname.as_str(),
                other.level.max(1),
                fc,
                Self::resolve_player_lead_htid(other),
                units,
            );
        }
        if let Some(snap) = resolved_uid
            .and_then(|id| self.player_snapshots.get(&id))
            .or_else(|| {
                self.player_snapshots
                    .values()
                    .find(|s| s.pid == target_pid_or_uid)
            })
        {
            let (units, fc) = snap.extract_combat_units_with_fc();
            return (
                snap.uid,
                snap.uname.as_str(),
                snap.level.max(1),
                fc,
                snap.lead_htid(),
                units,
            );
        }
        let parsed_uid = target_pid_or_uid
            .strip_prefix("pid_")
            .unwrap_or(target_pid_or_uid)
            .parse::<u64>()
            .ok();
        if let Some((pos, comp)) = parsed_uid
            .and_then(|id| self.uid_to_pos.get(&id).copied())
            .and_then(|pos| self.ladder.get(&pos).map(|c| (pos, c)))
            .or_else(|| self.ladder.get(&1).map(|c| (1, c)))
        {
            let monster_hid =
                if pos == 1 && parsed_uid.is_none_or(|id| !self.uid_to_pos.contains_key(&id)) {
                    890_001
                } else {
                    890_000 + u64::from(pos % 200)
                };
            let def_fc = comp.fight_force.max(500);
            return (
                comp.uid,
                comp.uname.as_str(),
                comp.level.max(1),
                def_fc,
                comp.lead_htid.max(1),
                build_scaled_guard_team(
                    monster_hid,
                    comp.lead_htid.max(1),
                    comp.level.max(1),
                    def_fc,
                ),
            );
        }
        let lvl = fallback_level.max(1);
        (
            1,
            "Lôi Chủ Thời Không",
            lvl,
            8_000,
            401,
            build_scaled_guard_team(890_001, 401, lvl, 8_000),
        )
    }

    fn tm_battle_dto(brid: u64, is_win: bool, report_blob: Vec<u8>) -> DtoValue {
        DtoValue::map([
            ("err", DtoValue::from("ok")),
            ("isWin", DtoValue::from(is_win)),
            ("brid", DtoValue::from(brid)),
            ("battleRecord", DtoValue::Bytes(report_blob)),
        ])
    }

    pub fn tm_attack_match_player(
        &mut self,
        player: &mut PlayerState,
        target_pid: &str,
        all_players: &BTreeMap<u64, PlayerState>,
        copy_engine: &mut CopyCampaignEngine,
        _now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.sync_player_snapshot(player);
        if let Some(t_uid) = self.lookup_uid_by_pid_or_uid(target_pid, all_players) {
            if let Some(tp) = all_players.get(&t_uid) {
                self.sync_player_snapshot(tp);
            }
        }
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
        let sim = {
            let (t_uid, t_name, t_level, t_fc, _, t2) =
                self.resolve_tm_target(target_pid, player.level, all_players);
            simulate_battle(
                brid,
                true,
                &t1,
                &t2,
                u1,
                build_user_battle_dto(t_uid, t_name, t_level, 0, t_fc, 0),
                &[],
            )
        };
        let (blob, is_win) = (sim.to_amf3_report_bytes(), sim.is_win);
        copy_engine.record_battle(sim);
        Ok((Self::tm_battle_dto(brid, is_win, blob), Vec::new()))
    }

    pub fn tm_challenge_winner(
        &mut self,
        player: &mut PlayerState,
        target_pid: &str,
        all_players: &BTreeMap<u64, PlayerState>,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if let Some(t_uid) = self.lookup_uid_by_pid_or_uid(target_pid, all_players) {
            if let Some(tp) = all_players.get(&t_uid) {
                self.sync_player_snapshot(tp);
            }
        }
        self.ensure_tm_day(player.uid, now_ts);
        let need_ticket = self.tm_atk_num.get(&player.uid).copied().unwrap_or(0) >= 2;
        if need_ticket && player.bag.count_by_tid(19_186) == 0 {
            return Ok((
                DtoValue::map([("err", DtoValue::from("no item"))]),
                Vec::new(),
            ));
        }

        let brid = copy_engine.alloc_brid();
        let (t1, my_fc) = extract_player_combat_units_with_fc(player);
        let u1 = build_user_battle_dto(
            player.uid,
            &player.uname,
            player.level,
            player.vip,
            my_fc,
            player.dress_id,
        );
        let sim = {
            let (t_uid, t_name, t_level, t_fc, _, t2) =
                self.resolve_tm_target(target_pid, player.level, all_players);
            simulate_battle(
                brid,
                true,
                &t1,
                &t2,
                u1,
                build_user_battle_dto(t_uid, t_name, t_level, 0, t_fc, 0),
                &[],
            )
        };
        let (blob, is_win) = (sim.to_amf3_report_bytes(), sim.is_win);

        let mut pushes = Vec::with_capacity(3);
        let saved_bag = if need_ticket {
            let backup = player.bag.clone();
            let deltas = player.bag.consume_item(19_186, 1)?;
            if let Some(bp) = BagState::build_update_push(&deltas, now_ts) {
                pushes.push(bp);
            }
            Some(backup)
        } else {
            None
        };

        match grant_rewards_to_player(
            player,
            &[
                RewardEntry::Item {
                    tid: 10_015,
                    qty: if is_win { 2_000 } else { 1_000 },
                },
                RewardEntry::ArenaCoin(60),
            ],
            now_ts,
        ) {
            Ok(reward_pushes) => pushes.extend(reward_pushes),
            Err(e) => {
                if let Some(backup) = saved_bag {
                    player.bag = backup;
                }
                return Err(e);
            }
        }

        self.sync_player_snapshot(player);
        copy_engine.record_battle(sim);
        *self.tm_atk_num.entry(player.uid).or_insert(0) += 1;
        if is_win {
            *self.tm_defend_num.entry(player.uid).or_insert(0) += 1;
        }
        Ok((Self::tm_battle_dto(brid, is_win, blob), pushes))
    }

    pub fn tm_challenge(
        &mut self,
        player: &mut PlayerState,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let (t1, my_fc) = extract_player_combat_units_with_fc(player);
        let _ = self.ensure_registered_with_fc(player, my_fc);
        let brid = copy_engine.alloc_brid();
        let fallback_guard;
        let target_comp = if let Some(c) = self.ladder.values().find(|c| c.uid != player.uid) {
            c
        } else {
            fallback_guard = Self::default_guard_competitor(1);
            &fallback_guard
        };
        let (t2, u2, _) = self.resolve_defender_party(target_comp, None, 890_001);
        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            my_fc,
            player.dress_id,
        );
        let sim = simulate_battle(brid, true, &t1, &t2, u1, u2, &[]);
        let (blob, is_win) = (sim.to_amf3_report_bytes(), sim.is_win);
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::ArenaCoin(60), RewardEntry::Copper(10_000)],
            now_ts,
        )?;
        copy_engine.record_battle(sim);
        *self.tm_atk_num.entry(player.uid).or_insert(0) += 1;
        Ok((Self::tm_battle_dto(brid, is_win, blob), pushes))
    }

    pub fn tm_get_defend_rank(
        &mut self,
        player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> DtoValue {
        let my_fc = player.fight_force();
        let _ = self.ensure_registered_with_fc(player, my_fc);
        let server_num = parse_server_id_num(&player.server_id);

        let mut sort_keys: Vec<(u32, u32)> = Vec::with_capacity(self.ladder.len());
        for (&pos, comp) in &self.ladder {
            let defend_num = if comp.is_npc {
                0
            } else {
                self.tm_defend_num.get(&comp.uid).copied().unwrap_or(0)
            };
            sort_keys.push((defend_num, pos));
        }
        sort_keys.sort_unstable_by(|a, b| b.0.cmp(&a.0).then_with(|| a.1.cmp(&b.1)));

        let mut self_rank = 0u32;
        let mut rank_list = Vec::with_capacity(sort_keys.len().min(50));
        for (idx, (defend_num, pos)) in sort_keys.into_iter().take(50).enumerate() {
            let comp = &self.ladder[&pos];
            let uid = comp.uid;
            let r = (idx + 1) as u32;
            if uid == player.uid {
                self_rank = r;
            }
            let p_info = all_players.get(&uid);
            let uname_dto = p_info.map_or_else(
                || DtoValue::from(comp.uname.as_str()),
                |p| DtoValue::from(p.uname.as_str()),
            );
            let pid_dto = p_info.map_or_else(
                || DtoValue::from(format!("pid_{uid}")),
                |p| DtoValue::from(p.pid.as_str()),
            );
            let utid = p_info.map_or_else(
                || comp.protagonist_utid(),
                |p| normalize_protagonist_utid(p.utid, p.uid),
            );
            let ff = if uid == player.uid {
                my_fc
            } else {
                p_info.map_or(comp.fight_force, PlayerState::fight_force)
            };
            let dress_id = p_info.map_or(0, |p| p.dress_id);

            let mut row = Vec::with_capacity(13);
            row.extend_from_slice(&[
                ("rank", DtoValue::from(r)),
                ("server_id", DtoValue::from(server_num)),
                ("uid", DtoValue::from(uid)),
                ("pid", pid_dto),
                ("uname", uname_dto),
                ("guild_name", DtoValue::from("")),
                ("defend_num", DtoValue::from(defend_num)),
                ("fight_force", DtoValue::from(ff)),
                ("utid", DtoValue::from(utid)),
                ("quality", DtoValue::from(5u32)),
                ("avatar_id", DtoValue::from(utid)),
                ("title_id", DtoValue::from(0u32)),
            ]);
            if dress_id > 0 {
                row.push(("dress_id", DtoValue::from(dress_id)));
            }
            rank_list.push(DtoValue::map(row));
        }

        let p_utid = normalize_protagonist_utid(player.utid, player.uid);
        let mut self_row = Vec::with_capacity(11);
        self_row.extend_from_slice(&[
            ("teamType", DtoValue::from(1u32)),
            ("uname", DtoValue::from(player.uname.as_str())),
            ("guild_name", DtoValue::from("")),
            (
                "defend_num",
                DtoValue::from(self.tm_defend_num.get(&player.uid).copied().unwrap_or(0)),
            ),
            ("fight_force", DtoValue::from(my_fc)),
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
            ("self", DtoValue::map(self_row)),
            ("rank", DtoValue::Array(rank_list)),
        ])
    }

    pub fn tm_get_rank_history(&self, uid: u64, now_ts: u64) -> DtoValue {
        DtoValue::map([
            ("err", DtoValue::from("ok")),
            (
                "rankInfo",
                DtoValue::Array(self.tm_rank_history_entries(uid, now_ts)),
            ),
        ])
    }

    pub fn tm_rec_rank_reward(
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
            .tm_claimed_rank_days
            .get(&player.uid)
            .is_some_and(|s| s.contains(&day))
        {
            return Ok((DtoValue::from("received"), Vec::new()));
        }
        let rewards = [
            RewardEntry::Item {
                tid: 10_015,
                qty: 10_000,
            },
            RewardEntry::Item {
                tid: 28_929,
                qty: 1,
            },
            RewardEntry::Item {
                tid: 20_413,
                qty: 2,
            },
            RewardEntry::TmTreasureCoin(800),
        ];
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.tm_claimed_rank_days
            .entry(player.uid)
            .or_default()
            .insert(day);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn tm_rec_today_reward(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_tm_day(player.uid, now_ts);
        if self.tm_rec_day.get(&player.uid).copied() == Some(1) {
            return Ok((DtoValue::from("received"), Vec::new()));
        }
        let pushes = grant_rewards_to_player(player, &[RewardEntry::Gold(50)], now_ts)?;
        self.tm_rec_day.insert(player.uid, 1);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn tm_rec_challenge_reward(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_tm_day(player.uid, now_ts);
        if self.tm_rec_challenge.get(&player.uid).copied() == Some(1) {
            return Ok((DtoValue::from("received"), Vec::new()));
        }
        let pushes = grant_rewards_to_player(
            player,
            &[
                RewardEntry::TmTreasureCoin(300),
                RewardEntry::ArenaCoin(100),
            ],
            now_ts,
        )?;
        self.tm_rec_challenge.insert(player.uid, 1);
        Ok((DtoValue::from("ok"), pushes))
    }

    #[allow(clippy::too_many_arguments)]
    fn assemble_vnsg2_formation_dto(
        uid: u64,
        pid: &str,
        uname: &str,
        level: u32,
        utid: u32,
        fc: u64,
        vip: u32,
        dress_id: u32,
        avatar_id: u32,
        slot_heroes: &[(u8, &HeroInstance, CombatUnit)],
        is_tm: bool,
    ) -> DtoValue {
        let empty_subslots = |count: u8| -> DtoValue {
            DtoValue::Map(
                (1..=count)
                    .map(|sub| (sub.to_string(), DtoValue::Map(BTreeMap::new())))
                    .collect(),
            )
        };
        let empty_six_arr = || -> DtoValue {
            let mut arr = Vec::with_capacity(6);
            for _ in 0..6 {
                arr.push(DtoValue::Map(BTreeMap::new()));
            }
            DtoValue::Array(arr)
        };

        let mut pos_map = BTreeMap::new();
        let mut arr_hero = BTreeMap::new();
        let mut all_heros = BTreeMap::new();
        let mut squad_vec = vec![DtoValue::from(0u64); 6];

        for (slot_1based, hero, unit) in slot_heroes {
            let s_idx = (*slot_1based).clamp(1, 6);
            squad_vec[(s_idx - 1) as usize] = DtoValue::from(hero.hid);
            let slot_key = s_idx.to_string();
            pos_map.insert(slot_key.clone(), DtoValue::from(hero.hid));

            let mut hdto = hero.to_hero_dto();
            if let DtoValue::Map(ref mut hm) = hdto {
                let mut arr_skill = BTreeMap::new();
                if unit.normal_skill_id > 0 {
                    arr_skill.insert(unit.normal_skill_id.to_string(), DtoValue::from(1u32));
                }
                if unit.rage_skill_id > 0 {
                    arr_skill.insert(unit.rage_skill_id.to_string(), DtoValue::from(1u32));
                }
                hm.insert("equip".to_owned(), DtoValue::Map(BTreeMap::new()));
                hm.insert("spirit".to_owned(), empty_subslots(6));
                hm.insert("yanWu".to_owned(), empty_subslots(4));
                hm.insert("brochure".to_owned(), empty_subslots(6));
                hm.insert("arrSkill".to_owned(), DtoValue::Map(arr_skill));
                hm.insert(
                    "heroAttr".to_owned(),
                    DtoValue::map([
                        ("hpBase", DtoValue::from(unit.max_hp.max(1))),
                        ("meleeAtkBase", DtoValue::from(unit.melee_atk.max(0))),
                        ("magicAtkBase", DtoValue::from(unit.magic_atk.max(0))),
                        ("meleeDefBase", DtoValue::from(unit.pdef.max(0))),
                        ("magicDefBase", DtoValue::from(unit.mdef.max(0))),
                        (
                            "generalAtkBase",
                            DtoValue::from(unit.gen_atk.max(unit.atk).max(1)),
                        ),
                    ]),
                );
            }
            arr_hero.insert(slot_key, hdto.clone());
            all_heros.insert(hero.hid.to_string(), hdto);
        }

        let user_entry = DtoValue::map([
            ("uid", DtoValue::from(uid)),
            ("pid", DtoValue::from(pid)),
            ("uname", DtoValue::from(uname)),
            ("level", DtoValue::from(level.max(1))),
            ("utid", DtoValue::from(utid)),
            ("fc", DtoValue::from(fc)),
            ("fight_force", DtoValue::from(fc)),
            ("vip", DtoValue::from(vip)),
            ("dress_id", DtoValue::from(dress_id)),
            ("quality", DtoValue::from(5u32)),
            ("avatar_id", DtoValue::from(avatar_id)),
            ("guild_id", DtoValue::from(0u64)),
            ("guild_name", DtoValue::from("")),
        ]);
        let user_info = BTreeMap::from([(uid.to_string(), user_entry)]);

        let bag_info = DtoValue::map([
            ("arm", DtoValue::Map(BTreeMap::new())),
            ("treas", DtoValue::Map(BTreeMap::new())),
            ("godwp", DtoValue::Map(BTreeMap::new())),
            ("pet", DtoValue::Map(BTreeMap::new())),
            ("jewel", DtoValue::Map(BTreeMap::new())),
            ("spirit", DtoValue::Map(BTreeMap::new())),
        ]);

        let mut root = BTreeMap::from([
            ("userInfo".to_owned(), DtoValue::Map(user_info)),
            ("uid".to_owned(), DtoValue::from(uid)),
            ("uname".to_owned(), DtoValue::from(uname)),
            ("utid".to_owned(), DtoValue::from(utid)),
            ("level".to_owned(), DtoValue::from(level.max(1))),
            ("vip".to_owned(), DtoValue::from(vip)),
            ("dress_id".to_owned(), DtoValue::from(dress_id)),
            ("fc".to_owned(), DtoValue::from(fc)),
            ("fight_force".to_owned(), DtoValue::from(fc)),
            ("position".to_owned(), DtoValue::Map(pos_map)),
            ("squad".to_owned(), DtoValue::Array(squad_vec)),
            ("arrHero".to_owned(), DtoValue::Map(arr_hero)),
            ("allHeros".to_owned(), DtoValue::Map(all_heros)),
            ("bagInfo".to_owned(), bag_info),
            ("arming".to_owned(), empty_six_arr()),
            ("spirit".to_owned(), empty_six_arr()),
            ("yanWu".to_owned(), empty_six_arr()),
            ("brochure".to_owned(), empty_six_arr()),
            ("soulSkill".to_owned(), empty_six_arr()),
            ("arrLittleFriend".to_owned(), DtoValue::Array(Vec::new())),
            ("partner".to_owned(), DtoValue::Map(BTreeMap::new())),
            ("buddy".to_owned(), DtoValue::Map(BTreeMap::new())),
            ("buddyLevelInfo".to_owned(), DtoValue::Map(BTreeMap::new())),
            ("godanimal".to_owned(), DtoValue::Map(BTreeMap::new())),
            ("soulStone".to_owned(), empty_subslots(6)),
            ("soulJade".to_owned(), empty_subslots(6)),
            ("bingfu".to_owned(), DtoValue::Map(BTreeMap::new())),
            ("bingshu".to_owned(), DtoValue::Map(BTreeMap::new())),
            ("jobSkill".to_owned(), DtoValue::Map(BTreeMap::new())),
            ("arrCounsellor".to_owned(), DtoValue::Map(BTreeMap::new())),
            ("morePowerOpenCount".to_owned(), DtoValue::from(0u32)),
            ("morale".to_owned(), DtoValue::from(0u32)),
        ]);
        if !is_tm {
            root.insert("topanimal".to_owned(), DtoValue::Map(BTreeMap::new()));
        }
        DtoValue::Map(root)
    }

    fn build_formation_dto_from_parts<'a, F>(
        uid: u64,
        pid: &str,
        uname: &str,
        level: u32,
        utid: u32,
        vip: u32,
        dress_id: u32,
        formation: &[u64; 6],
        mut units: Vec<CombatUnit>,
        fc: u64,
        is_tm: bool,
        get_hero: F,
    ) -> DtoValue
    where
        F: Fn(u64) -> Option<&'a HeroInstance>,
    {
        let mut slot_heroes = Vec::with_capacity(6);
        for (slot_idx, &hid) in formation.iter().enumerate() {
            if hid != 0 {
                if let Some(hero) = get_hero(hid) {
                    let unit = if let Some(u_pos) = units.iter().position(|u| u.hid == hid) {
                        units.swap_remove(u_pos)
                    } else {
                        CombatUnit::from_hero(hero, slot_idx as u32)
                    };
                    slot_heroes.push(((slot_idx + 1) as u8, hero, unit));
                }
            }
        }
        let syn_hero_holder;
        if slot_heroes.is_empty() {
            syn_hero_holder = HeroInstance::from_template(90_000_001, utid.max(1), level.max(1));
            let syn_unit = CombatUnit::from_hero(&syn_hero_holder, 0);
            slot_heroes.push((1, &syn_hero_holder, syn_unit));
        }
        Self::assemble_vnsg2_formation_dto(
            uid,
            pid,
            uname,
            level.max(1),
            normalize_protagonist_utid(utid, uid),
            fc,
            vip,
            dress_id,
            utid.max(1),
            &slot_heroes,
            is_tm,
        )
    }

    fn build_formation_dto_for_player(other: &PlayerState, is_tm: bool) -> DtoValue {
        let (units, fc) = extract_player_combat_units_with_fc(other);
        Self::build_formation_dto_from_parts(
            other.uid,
            &other.pid,
            &other.uname,
            other.level,
            other.utid,
            other.vip,
            other.dress_id,
            &other.roster.formation,
            units,
            fc,
            is_tm,
            |hid| other.roster.heroes.get(&hid),
        )
    }

    fn build_formation_dto_for_snapshot(snap: &CombatPlayerSnapshot, is_tm: bool) -> DtoValue {
        let (units, fc) = snap.extract_combat_units_with_fc();
        Self::build_formation_dto_from_parts(
            snap.uid,
            &snap.pid,
            &snap.uname,
            snap.level,
            snap.utid,
            snap.vip,
            snap.dress_id,
            &snap.formation,
            units,
            fc,
            is_tm,
            |hid| snap.hero_by_hid(hid),
        )
    }

    pub fn build_other_formation_dto(&self, target_uid: u64, is_tm: bool) -> Option<DtoValue> {
        if target_uid == 0 {
            return None;
        }
        if let Some(snap) = self.player_snapshots.get(&target_uid) {
            return Some(Self::build_formation_dto_for_snapshot(snap, is_tm));
        }
        let fallback_guard;
        let comp = if let Some(&pos) = self.uid_to_pos.get(&target_uid) {
            self.ladder.get(&pos)?
        } else if (1..=15).contains(&target_uid) {
            fallback_guard = Self::default_guard_competitor(target_uid as u32);
            &fallback_guard
        } else {
            return None;
        };

        let syn_hid = 90_000_000u64 + comp.uid;
        let lead_htid = if is_valid_hero_template_id(comp.lead_htid) {
            comp.lead_htid
        } else {
            310
        };
        let scaled_unit = build_scaled_guard_team(
            syn_hid,
            lead_htid,
            comp.level.max(1),
            comp.fight_force.max(500),
        )
        .into_iter()
        .next()
        .unwrap();
        let mut syn_hero = HeroInstance::from_template(syn_hid, lead_htid, comp.level.max(1));
        syn_hero.max_hp = scaled_unit.max_hp;
        syn_hero.cur_hp = scaled_unit.cur_hp;
        syn_hero.atk = scaled_unit.atk;
        syn_hero.pdef = scaled_unit.pdef;
        syn_hero.mdef = scaled_unit.mdef;
        let pid = format!("pid_{}", comp.uid);

        Some(Self::assemble_vnsg2_formation_dto(
            comp.uid,
            &pid,
            &comp.uname,
            comp.level.max(1),
            comp.protagonist_utid(),
            comp.fight_force,
            0,
            0,
            lead_htid,
            &[(1, &syn_hero, scaled_unit)],
            is_tm,
        ))
    }

    pub fn build_other_formation_for_target(
        &self,
        target_pid_or_uid: &str,
        fallback_player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
        is_tm: bool,
    ) -> DtoValue {
        let resolved_uid = self.lookup_uid_by_pid_or_uid(target_pid_or_uid, all_players);
        if let Some(other) = resolved_uid.and_then(|id| all_players.get(&id)) {
            return Self::build_formation_dto_for_player(other, is_tm);
        }
        if let Some(dto) = resolved_uid.and_then(|id| self.build_other_formation_dto(id, is_tm)) {
            return dto;
        }
        self.build_other_formation_dto(1, is_tm)
            .unwrap_or_else(|| Self::build_formation_dto_for_player(fallback_player, is_tm))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let pos = self.uid_to_pos.get(&uid).copied().unwrap_or(0);
        let used = self.attacks_used.get(&uid).copied().unwrap_or(0);
        let bought = self.attacks_bought.get(&uid).copied().unwrap_or(0);
        let wins = self.wins_today.get(&uid).copied().unwrap_or(0);
        let hist_min = self.history_min_pos.get(&uid).copied().unwrap_or(pos);
        let reward_time = self.last_reward_time.get(&uid).copied().unwrap_or(0);
        let rank_claimed_day = self.rank_reward_claimed_day.get(&uid).copied().unwrap_or(0);
        let tm_atk = self.tm_atk_num.get(&uid).copied().unwrap_or(0);
        let tm_day = self.tm_rec_day.get(&uid).copied().unwrap_or(0);
        let tm_chal = self.tm_rec_challenge.get(&uid).copied().unwrap_or(0);
        let tm_defend = self.tm_defend_num.get(&uid).copied().unwrap_or(0);
        let tm_day_bkt = self.tm_day_bucket.get(&uid).copied().unwrap_or(0);
        let tm_rank_days: Vec<DtoValue> = self
            .tm_claimed_rank_days
            .get(&uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();
        let claimed: Vec<DtoValue> = self
            .claimed_num_rewards
            .get(&uid)
            .map(|s| s.iter().copied().map(DtoValue::from).collect())
            .unwrap_or_default();

        if pos == 0
            && used == 0
            && bought == 0
            && wins == 0
            && claimed.is_empty()
            && rank_claimed_day == 0
            && tm_atk == 0
            && tm_day == 0
            && tm_chal == 0
            && tm_defend == 0
            && tm_rank_days.is_empty()
        {
            return None;
        }
        let comp_dto = self
            .ladder
            .get(&pos)
            .filter(|c| c.uid == uid)
            .map_or(DtoValue::Null, |c| {
                DtoValue::map([
                    ("uname", DtoValue::from(c.uname.as_str())),
                    ("level", DtoValue::from(c.level)),
                    ("fight_force", DtoValue::from(c.fight_force)),
                    ("utid", DtoValue::from(c.protagonist_utid())),
                    ("lead_htid", DtoValue::from(c.lead_htid)),
                ])
            });
        Some(DtoValue::map([
            ("pos", DtoValue::from(pos)),
            ("hist_min", DtoValue::from(hist_min)),
            ("used", DtoValue::from(used)),
            ("bought", DtoValue::from(bought)),
            ("wins", DtoValue::from(wins)),
            ("reward_time", DtoValue::from(reward_time)),
            ("rank_reward_claimed_day", DtoValue::from(rank_claimed_day)),
            ("claimed_num", DtoValue::Array(claimed)),
            ("tm_atk", DtoValue::from(tm_atk)),
            ("tm_day", DtoValue::from(tm_day)),
            ("tm_chal", DtoValue::from(tm_chal)),
            ("tm_defend", DtoValue::from(tm_defend)),
            ("tm_day_bucket", DtoValue::from(tm_day_bkt)),
            ("tm_rank_days", DtoValue::Array(tm_rank_days)),
            ("comp", comp_dto),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else { return };
        let pos = m.get("pos").and_then(DtoValue::as_u32).unwrap_or(0);
        if pos > 0 {
            if let Some(old_pos) = self.uid_to_pos.insert(uid, pos) {
                if old_pos != pos && self.ladder.get(&old_pos).is_some_and(|c| c.uid == uid) {
                    self.ladder.remove(&old_pos);
                }
            }
            if let Some(comp_m) = m.get("comp").and_then(DtoValue::as_map) {
                let comp = ArenaCompetitor {
                    uid,
                    uname: comp_m
                        .get("uname")
                        .and_then(DtoValue::as_str)
                        .unwrap_or("")
                        .to_owned(),
                    level: comp_m.get("level").and_then(DtoValue::as_u32).unwrap_or(1),
                    fight_force: comp_m
                        .get("fight_force")
                        .and_then(DtoValue::as_u64)
                        .unwrap_or(1000),
                    position: pos,
                    is_npc: false,
                    utid: comp_m.get("utid").and_then(DtoValue::as_u32).map_or_else(
                        || normalize_protagonist_utid(0, uid),
                        |u| normalize_protagonist_utid(u, uid),
                    ),
                    lead_htid: comp_m
                        .get("lead_htid")
                        .and_then(DtoValue::as_u32)
                        .unwrap_or(1),
                };
                if let Some(mut existing) = self.ladder.insert(pos, comp) {
                    if existing.uid != uid && existing.is_npc {
                        let next_pos = self
                            .ladder
                            .last_key_value()
                            .map_or(16, |(&k, _)| k.max(15) + 1);
                        existing.position = next_pos;
                        self.uid_to_pos.insert(existing.uid, next_pos);
                        self.ladder.insert(next_pos, existing);
                    }
                }
            }
        }
        for (key, dst) in [
            ("hist_min", &mut self.history_min_pos),
            ("used", &mut self.attacks_used),
            ("bought", &mut self.attacks_bought),
            ("wins", &mut self.wins_today),
            ("tm_atk", &mut self.tm_atk_num),
            ("tm_day", &mut self.tm_rec_day),
            ("tm_chal", &mut self.tm_rec_challenge),
            ("tm_defend", &mut self.tm_defend_num),
        ] {
            if let Some(v) = m.get(key).and_then(DtoValue::as_u32) {
                dst.insert(uid, v);
            }
        }
        if let Some(v) = m
            .get("reward_time")
            .and_then(DtoValue::as_u64)
            .filter(|&v| v > 0)
        {
            self.last_reward_time.insert(uid, v);
        }
        if let Some(v) = m
            .get("rank_reward_claimed_day")
            .and_then(DtoValue::as_u64)
            .filter(|&v| v > 0)
        {
            self.rank_reward_claimed_day.insert(uid, v);
        }
        if let Some(v) = m
            .get("tm_day_bucket")
            .and_then(DtoValue::as_u64)
            .filter(|&v| v > 0)
        {
            self.tm_day_bucket.insert(uid, v);
        }
        if let Some(arr) = m.get("claimed_num").and_then(DtoValue::as_array) {
            let set: BTreeSet<u32> = arr.iter().filter_map(DtoValue::as_u32).collect();
            if !set.is_empty() {
                self.claimed_num_rewards.insert(uid, set);
            }
        }
        if let Some(arr) = m.get("tm_rank_days").and_then(DtoValue::as_array) {
            let set: BTreeSet<u64> = arr.iter().filter_map(DtoValue::as_u64).collect();
            if !set.is_empty() {
                self.tm_claimed_rank_days.insert(uid, set);
            }
        }
    }
}
