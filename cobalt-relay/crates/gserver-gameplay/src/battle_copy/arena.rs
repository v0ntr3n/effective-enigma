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
// Section 3: PvP Arena (`arena.*` & `timeMachineArena.*`)
// ============================================================================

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
            ("teamId", DtoValue::from(if self.is_npc { self.position } else { 0 })),
        ])
    }
}

#[derive(Debug, Clone)]
pub struct ArenaEngine {
    pub(super) ladder: BTreeMap<u32, ArenaCompetitor>,
    pub(super) uid_to_pos: BTreeMap<u64, u32>,
    pub(super) history_min_pos: BTreeMap<u64, u32>,
    pub(super) attacks_used: BTreeMap<u64, u32>,
    pub(super) attacks_bought: BTreeMap<u64, u32>,
    pub(super) wins_today: BTreeMap<u64, u32>,
    pub(super) claimed_num_rewards: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) last_reward_time: BTreeMap<u64, u64>,
    pub(super) tm_atk_num: BTreeMap<u64, u32>,
    pub(super) tm_rec_day: BTreeMap<u64, u32>,
    pub(super) tm_rec_challenge: BTreeMap<u64, u32>,
    pub(super) tm_defend_num: BTreeMap<u64, u32>,
    pub(super) tm_last_match_refresh: BTreeMap<u64, u64>,
    pub(super) tm_claimed_rank_days: BTreeMap<u64, BTreeSet<u64>>,
}

impl Default for ArenaEngine {
    fn default() -> Self {
        Self::new()
    }
}

impl ArenaEngine {
    /// Matches `arena.db` (`arena_config.begin_times = 20`, `arena_config.buy_times = 5`).
    pub const BASE_DAILY_LIMIT: u32 = 20;
    pub const BUY_TIMES_PER_PACK: u32 = 5;

    const GUARD_HTIDS: [u32; 15] = [
        401, 201, 101, 301, 204, 106, 312, 406, 107, 207, 304, 403, 116, 314, 310,
    ];

    pub fn new() -> Self {
        let mut ladder = BTreeMap::new();
        let mut uid_to_pos = BTreeMap::new();
        for pos in 1..=15u32 {
            let npc_uid = u64::from(pos);
            let lead_htid = Self::GUARD_HTIDS[(pos - 1) as usize];
            let comp = ArenaCompetitor {
                uid: npc_uid,
                uname: format!("ArenaGuard_{pos}"),
                level: 10 + pos * 2,
                fight_force: 3_000 + u64::from(16 - pos) * 1_200,
                position: pos,
                is_npc: true,
                utid: 1 + (npc_uid % 2) as u32,
                lead_htid,
            };
            ladder.insert(pos, comp);
            uid_to_pos.insert(npc_uid, pos);
        }
        Self {
            ladder,
            uid_to_pos,
            history_min_pos: BTreeMap::new(),
            attacks_used: BTreeMap::new(),
            attacks_bought: BTreeMap::new(),
            wins_today: BTreeMap::new(),
            claimed_num_rewards: BTreeMap::new(),
            last_reward_time: BTreeMap::new(),
            tm_atk_num: BTreeMap::new(),
            tm_rec_day: BTreeMap::new(),
            tm_rec_challenge: BTreeMap::new(),
            tm_defend_num: BTreeMap::new(),
            tm_last_match_refresh: BTreeMap::new(),
            tm_claimed_rank_days: BTreeMap::new(),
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

    /// Replaces the default NPC ladder with real snapshot competitors `(uid, uname, level, fight_force, position)`.
    pub fn seed_competitors(&mut self, entries: Vec<(u64, String, u32, u64, u32)>) {
        let expanded = entries
            .into_iter()
            .map(|(uid, uname, level, fight_force, position)| {
                let fallback_htid =
                    Self::GUARD_HTIDS[((position.max(1) - 1) as usize) % Self::GUARD_HTIDS.len()];
                (uid, uname, level, fight_force, position, fallback_htid)
            })
            .collect();
        self.seed_competitors_with_htid(expanded);
    }

    /// Replaces the default NPC ladder with real snapshot competitors including `lead_htid`.
    pub fn seed_competitors_with_htid(&mut self, entries: Vec<(u64, String, u32, u64, u32, u32)>) {
        if entries.is_empty() {
            return;
        }
        self.ladder.clear();
        self.uid_to_pos.clear();
        for (uid, uname, level, fight_force, position, lead_htid) in entries {
            if position == 0 {
                continue;
            }
            let resolved_htid = if is_valid_hero_template_id(lead_htid) {
                lead_htid
            } else {
                Self::GUARD_HTIDS[((position - 1) as usize) % Self::GUARD_HTIDS.len()]
            };
            let comp = ArenaCompetitor {
                uid,
                uname,
                level: level.max(1),
                fight_force,
                position,
                is_npc: true,
                utid: normalize_protagonist_utid(lead_htid, uid),
                lead_htid: resolved_htid,
            };
            self.ladder.insert(position, comp);
            self.uid_to_pos.insert(uid, position);
        }
    }

    pub fn ensure_registered(&mut self, player: &PlayerState) -> u32 {
        let lead_htid = Self::resolve_player_lead_htid(player);
        let utid = normalize_protagonist_utid(player.utid, player.uid);
        if let Some(&pos) = self.uid_to_pos.get(&player.uid) {
            if let Some(entry) = self.ladder.get_mut(&pos) {
                entry.uname = player.uname.clone();
                entry.level = player.level;
                entry.fight_force = player.fight_force();
                entry.utid = utid;
                entry.lead_htid = lead_htid;
            }
            self.history_min_pos
                .entry(player.uid)
                .and_modify(|m| *m = (*m).min(pos))
                .or_insert(pos);
            return pos;
        }
        let next_pos = self.ladder.keys().copied().max().unwrap_or(0) + 1;
        let comp = ArenaCompetitor {
            uid: player.uid,
            uname: player.uname.clone(),
            level: player.level,
            fight_force: player.fight_force(),
            position: next_pos,
            is_npc: false,
            utid,
            lead_htid,
        };
        self.ladder.insert(next_pos, comp);
        self.uid_to_pos.insert(player.uid, next_pos);
        self.history_min_pos.insert(player.uid, next_pos);
        next_pos
    }

    fn top10_and_opponents(&self, my_pos: u32) -> (Vec<DtoValue>, Vec<DtoValue>) {
        let top10: Vec<DtoValue> = self
            .ladder
            .range(1..=10)
            .map(|(_, c)| c.to_dto())
            .collect();
        let start = my_pos.saturating_sub(4).max(1);
        let end = (my_pos + 2).max(start);
        let opponents: Vec<DtoValue> = self
            .ladder
            .range(start..=end)
            .map(|(_, c)| c.to_dto())
            .collect();
        (top10, opponents)
    }

    fn build_flop_draw_dto() -> DtoValue {
        DtoValue::map([
            ("real", DtoValue::map([("copper", DtoValue::from(5_000i64))])),
            ("show1", DtoValue::map([("gold", DtoValue::from(10i64))])),
            ("show2", DtoValue::map([("soul", DtoValue::from(50u64))])),
        ])
    }

    /// Returns `arena.enterArena` / `arena.getBaseData` / `arena.getArenaInfo` with `reward_time`
    /// in both root and `res` so `ArenaProxy:fetchReward()` (`ArenaProxy.lua:226`) never crashes!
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
        let reward_time = {
            let entry = self.last_reward_time.entry(player.uid).or_insert(now_ts);
            if *entry == 0 && now_ts > 0 {
                *entry = now_ts;
            }
            *entry
        };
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

    pub fn get_arena_info(&mut self, player: &PlayerState) -> DtoValue {
        self.enter_arena(player)
    }

    pub fn get_arena_info_at(&mut self, player: &PlayerState, now_ts: u64) -> DtoValue {
        self.enter_arena_at(player, now_ts)
    }

    pub fn get_rank_list(&self) -> DtoValue {
        DtoValue::Array(self.ladder.range(1..=50).map(|(_, c)| c.to_dto()).collect())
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

    /// Executes `arena.challenge`, swapping ranks on win and returning `brid`, `top10`, `opponents`,
    /// `draw` / `flop` (3-card flop), `reward`, `serverData`, and `battleRecord` / `fightRet`!
    #[allow(clippy::type_complexity)]
    pub fn challenge(
        &mut self,
        player: &mut PlayerState,
        target_pos: u32,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>, Vec<(u64, PushPacket)>), &'static str> {
        let my_pos = self.ensure_registered(player);
        if my_pos == target_pos {
            return Err("position_err");
        }
        let Some(defender) = self.ladder.get(&target_pos).cloned() else {
            return Err("opponents_err");
        };
        let used = self.attacks_used.get(&player.uid).copied().unwrap_or(0);
        let bought = self.attacks_bought.get(&player.uid).copied().unwrap_or(0);
        let max_today =
            Self::BASE_DAILY_LIMIT.saturating_add(bought.saturating_mul(Self::BUY_TIMES_PER_PACK));
        if used >= max_today {
            return Err("attack_limit_reached");
        }

        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(player);
        let def_htid = if defender.lead_htid > 0 {
            defender.lead_htid
        } else {
            310
        };
        let t2 = vec![CombatUnit::monster(
            defender.uid.max(800_001),
            def_htid,
            0,
            defender.level,
        )];
        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            player.fight_force(),
            player.dress_id,
        );
        let u2 = build_user_battle_dto_with_utid(
            defender.uid,
            &defender.uname,
            defender.protagonist_utid(),
            defender.level,
            0,
            defender.fight_force,
            0,
        );
        let sim = simulate_battle(brid, true, &t1, &t2, u1, u2, &[]);
        let report_blob = sim.to_amf3_report_bytes();
        let server_data_dto = sim.server_attack_dto.clone();
        let won = sim.is_win;

        let coin_gain = if won { 50u64 } else { 25u64 };
        let rewards = [RewardEntry::ArenaCoin(coin_gain), RewardEntry::Copper(5_000)];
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
            let def_uid = def_entry.uid;
            let def_is_npc = def_entry.is_npc;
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
            ("result", DtoValue::from(if won { 1u32 } else { 0u32 })),
            ("position", DtoValue::from(new_pos)),
            ("rank", DtoValue::from(new_pos)),
            ("rank_change", DtoValue::from(my_pos.saturating_sub(new_pos))),
            ("oppo_fight_force", DtoValue::from(defender.fight_force)),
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

    /// Executes `arena.quickChallenge` / sweep (`ArenaProxy:onQuickChallenge` at `ArenaProxy.lua:137-166`),
    /// returning `{ ret = "ok", res = { result = 1, draw = ... }, rounds = [...] }`!
    pub fn sweep(
        &mut self,
        player: &mut PlayerState,
        target_pos: u32,
        count: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let my_pos = self.ensure_registered(player);
        if my_pos == target_pos {
            return Err("position_err");
        }
        if !self.ladder.contains_key(&target_pos) {
            return Err("opponents_err");
        }
        if count == 0 {
            return Err("invalid_sweep_count");
        }
        let n = count.clamp(1, 5);
        let used = self.attacks_used.get(&player.uid).copied().unwrap_or(0);
        let bought = self.attacks_bought.get(&player.uid).copied().unwrap_or(0);
        let max_today =
            Self::BASE_DAILY_LIMIT.saturating_add(bought.saturating_mul(Self::BUY_TIMES_PER_PACK));
        if used.saturating_add(n) > max_today {
            return Err("attack_limit_reached");
        }
        let draw = Self::build_flop_draw_dto();
        let mut rounds = Vec::with_capacity(n as usize);
        for _ in 0..n {
            rounds.push(DtoValue::map([
                ("result", DtoValue::from(1u32)),
                ("draw", draw.clone()),
            ]));
        }
        let rewards = [
            RewardEntry::ArenaCoin(50 * u64::from(n)),
            RewardEntry::Copper(5_000 * i64::from(n)),
        ];
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        *self.attacks_used.entry(player.uid).or_insert(0) = used + n;
        *self.wins_today.entry(player.uid).or_insert(0) =
            self.wins_today.get(&player.uid).copied().unwrap_or(0).saturating_add(n);
        let ret = DtoValue::map([
            ("ret", DtoValue::from("ok")),
            (
                "res",
                DtoValue::map([
                    ("result", DtoValue::from(1u32)),
                    ("draw", draw),
                    ("rounds", DtoValue::Array(rounds.clone())),
                ]),
            ),
            ("rounds", DtoValue::Array(rounds)),
        ]);
        Ok((ret, pushes))
    }

    /// Buys extra Arena challenge attempts (`arena.buyChallengeTimes`), syncing `self.attacks_bought`!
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
        let cur_bought = self.attacks_bought.get(&player.uid).copied().unwrap_or(0);
        let new_bought = cur_bought.checked_add(count).ok_or("buy_limit_reached")?;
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

    /// Claims daily rank reward (`arena.fetchReward`, `ArenaProxy:onFetchReward`).
    pub fn receive_rank_reward(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let my_pos = self.ensure_registered(player);
        let mut rewards = gserver_data::authentic_arena_rank_reward(my_pos)
            .map(|r| authentic_triples_to_rewards(&r.rewards))
            .unwrap_or_default();
        if rewards.is_empty() {
            let coin_amt = (300u64).saturating_sub(u64::from(my_pos) * 5).max(50);
            let gold_amt = if my_pos <= 10 { 100i64 } else { 30i64 };
            rewards = vec![
                RewardEntry::ArenaCoin(coin_amt),
                RewardEntry::Gold(gold_amt),
                RewardEntry::Copper(50_000),
            ];
        }
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.last_reward_time.insert(player.uid, now_ts);
        let reward_triplets = DtoValue::Array(
            rewards
                .iter()
                .copied()
                .map(RewardEntry::to_triplet_dto)
                .collect(),
        );
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("reward_time", DtoValue::from(now_ts)),
                ("rewards", reward_triplets),
            ]),
            pushes,
        ))
    }

    /// Claims challenge-count milestone box (`arena.fetchChallengeNumReward`).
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

    // --- Time Machine Arena (`timeMachineArena.*`, `TmArenaData.lua` & `TmArenaProxy.lua`) ---

    pub fn tm_get_info(&mut self, player: &PlayerState) -> DtoValue {
        self.tm_get_info_with_time(player, 1_700_000_000)
    }

    pub fn tm_get_info_with_time(&mut self, player: &PlayerState, now_ts: u64) -> DtoValue {
        let _ = self.ensure_registered(player);
        let server_num = parse_server_id_num(&player.server_id);
        let top_info: Vec<DtoValue> = self
            .ladder
            .range(1..=3)
            .map(|(&rank, c)| {
                DtoValue::map([
                    ("rank", DtoValue::from(rank)),
                    ("server_id", DtoValue::from(server_num)),
                    ("uid", DtoValue::from(c.uid)),
                    ("pid", DtoValue::from(format!("pid_{}", c.uid))),
                    ("utid", DtoValue::from(c.protagonist_utid())),
                    ("uname", DtoValue::from(c.uname.as_str())),
                    ("level", DtoValue::from(c.level)),
                    ("fight_force", DtoValue::from(c.fight_force)),
                    ("avatar_id", DtoValue::from(c.lead_htid.max(1))),
                    ("quality", DtoValue::from(5u32)),
                    ("title_id", DtoValue::from(0u32)),
                    ("guild_name", DtoValue::from("")),
                ])
            })
            .collect();
        let atk_num = self.tm_atk_num.get(&player.uid).copied().unwrap_or(0);
        let is_rec_day = self.tm_rec_day.get(&player.uid).copied().unwrap_or(0);
        let is_rec_clg = self
            .tm_rec_challenge
            .get(&player.uid)
            .copied()
            .unwrap_or(0);
        let rank_info = self.tm_rank_history_entries(player.uid, now_ts);

        DtoValue::map([
            ("err", DtoValue::from("ok")),
            ("atkNum", DtoValue::from(atk_num)),
            ("curStage", DtoValue::from(1u32)),
            ("isRecDay", DtoValue::from(is_rec_day)),
            ("isRecChallenge", DtoValue::from(is_rec_clg)),
            ("rankInfo", DtoValue::Array(rank_info)),
            ("topInfo", DtoValue::Array(top_info)),
        ])
    }

    fn tm_rank_history_entries(&self, uid: u64, now_ts: u64) -> Vec<DtoValue> {
        let atk = self.tm_atk_num.get(&uid).copied().unwrap_or(0);
        let defend = self.tm_defend_num.get(&uid).copied().unwrap_or(0);
        let claimed_days = self.tm_claimed_rank_days.get(&uid);
        let yesterday_ts = (now_ts / 86_400).saturating_sub(1) * 86_400;
        if atk > 0 || defend > 0 || claimed_days.is_some_and(|s| !s.is_empty()) {
            let claimed = claimed_days.is_some_and(|s| s.contains(&yesterday_ts));
            let rank = self.uid_to_pos.get(&uid).copied().unwrap_or(1).max(1);
            vec![DtoValue::map([
                ("activityDay", DtoValue::from(yesterday_ts)),
                ("defendNum", DtoValue::from(defend)),
                ("rank", DtoValue::from(rank)),
                ("teamType", DtoValue::from(1u32)),
                ("isRewardRec", DtoValue::from(claimed)),
            ])]
        } else {
            Vec::new()
        }
    }

    /// Returns `timeMachineArena.match` / `timeMachineArena.refreshMatchPlayer` (`TmArenaProxy.lua:152-166`).
    pub fn tm_match(
        &mut self,
        player: &PlayerState,
        force_refresh: bool,
        now_ts: u64,
    ) -> DtoValue {
        let _ = self.ensure_registered(player);
        let server_num = parse_server_id_num(&player.server_id);
        let in_cd = if force_refresh {
            if let Some(&last) = self.tm_last_match_refresh.get(&player.uid) {
                now_ts.saturating_sub(last) < 3
            } else {
                false
            }
        } else {
            false
        };
        if force_refresh && !in_cd {
            self.tm_last_match_refresh.insert(player.uid, now_ts);
        }
        let player_info: Vec<DtoValue> = self
            .ladder
            .iter()
            .filter(|(_, c)| c.uid != player.uid)
            .take(4)
            .map(|(&rank, c)| {
                DtoValue::map([
                    ("rank", DtoValue::from(rank)),
                    ("server_id", DtoValue::from(server_num)),
                    ("uid", DtoValue::from(c.uid)),
                    ("pid", DtoValue::from(format!("pid_{}", c.uid))),
                    ("utid", DtoValue::from(c.protagonist_utid())),
                    ("uname", DtoValue::from(c.uname.as_str())),
                    ("level", DtoValue::from(c.level)),
                    ("fight_force", DtoValue::from(c.fight_force)),
                    ("avatar_id", DtoValue::from(c.lead_htid.max(1))),
                    ("quality", DtoValue::from(5u32)),
                    ("title_id", DtoValue::from(0u32)),
                    ("guild_name", DtoValue::from("")),
                ])
            })
            .collect();
        let atk_num = self.tm_atk_num.get(&player.uid).copied().unwrap_or(0);
        DtoValue::map([
            ("err", DtoValue::from(if in_cd { "incd" } else { "ok" })),
            ("atkNum", DtoValue::from(atk_num)),
            ("playerInfo", DtoValue::Array(player_info)),
        ])
    }

    fn resolve_tm_target(
        &self,
        target_pid_or_uid: &str,
        fallback_level: u32,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> (u64, String, u32, u64, u32, Vec<CombatUnit>) {
        let stripped = target_pid_or_uid
            .strip_prefix("pid_")
            .unwrap_or(target_pid_or_uid);
        let parsed_uid = stripped.parse::<u64>().ok();
        let real_target = parsed_uid
            .and_then(|id| all_players.get(&id))
            .or_else(|| {
                all_players
                    .values()
                    .find(|p| p.pid == target_pid_or_uid)
            });
        if let Some(other) = real_target {
            let units = extract_player_combat_units(other);
            return (
                other.uid,
                other.uname.clone(),
                other.level.max(1),
                other.fight_force(),
                Self::resolve_player_lead_htid(other),
                units,
            );
        }
        if let Some(id) = parsed_uid {
            if let Some(&pos) = self.uid_to_pos.get(&id) {
                if let Some(comp) = self.ladder.get(&pos) {
                    let units = vec![CombatUnit::monster(
                        890_000 + u64::from(pos % 200),
                        comp.lead_htid.max(1),
                        0,
                        comp.level.max(1),
                    )];
                    return (
                        comp.uid,
                        comp.uname.clone(),
                        comp.level.max(1),
                        comp.fight_force,
                        comp.lead_htid.max(1),
                        units,
                    );
                }
            }
        }
        if let Some(top) = self.ladder.get(&1) {
            let units = vec![CombatUnit::monster(
                890_001,
                top.lead_htid.max(1),
                0,
                top.level.max(1),
            )];
            return (
                top.uid,
                top.uname.clone(),
                top.level.max(1),
                top.fight_force,
                top.lead_htid.max(1),
                units,
            );
        }
        let lvl = fallback_level.max(1);
        (
            1,
            "Lôi Chủ Thời Không".to_owned(),
            lvl,
            8_000,
            401,
            vec![CombatUnit::monster(890_001, 401, 0, lvl)],
        )
    }

    /// Practice duel against matched player (`timeMachineArena.attackMatchPlayer`, `TmArenaProxy.lua:189-239`).
    pub fn tm_attack_match_player(
        &mut self,
        player: &mut PlayerState,
        target_pid: &str,
        all_players: &BTreeMap<u64, PlayerState>,
        copy_engine: &mut CopyCampaignEngine,
        _now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(player);
        let (t_uid, t_name, t_level, t_fc, _t_htid, t2) =
            self.resolve_tm_target(target_pid, player.level, all_players);
        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            player.fight_force(),
            player.dress_id,
        );
        let u2 = build_user_battle_dto(t_uid, &t_name, t_level, 0, t_fc, 0);
        let sim = simulate_battle(brid, true, &t1, &t2, u1, u2, &[]);
        let report_blob = sim.to_amf3_report_bytes();
        let is_win = sim.is_win;
        copy_engine.record_battle(sim);

        Ok((
            DtoValue::map([
                ("err", DtoValue::from("ok")),
                ("isWin", DtoValue::from(is_win)),
                ("brid", DtoValue::from(brid)),
                ("battleRecord", DtoValue::Bytes(report_blob)),
            ]),
            Vec::new(),
        ))
    }

    /// Ranked defender challenge (`timeMachineArena.challengeWinner`, `TmArenaProxy.lua:267-317`).
    /// Grants `is_win_drop_free` (`4|10015|2000`) / `is_loss_drop_free` (`4|10015|1000`) for 2 free tries,
    /// then consumes `19186` x 1 per `timeMachine_challenge_config`.
    pub fn tm_challenge_winner(
        &mut self,
        player: &mut PlayerState,
        target_pid: &str,
        all_players: &BTreeMap<u64, PlayerState>,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let mut staged_player = player.clone();
        let mut pushes = Vec::new();
        let used = self.tm_atk_num.get(&staged_player.uid).copied().unwrap_or(0);
        if used >= 2 {
            if staged_player.bag.count_by_tid(19_186) == 0 {
                return Ok((
                    DtoValue::map([("err", DtoValue::from("no item"))]),
                    Vec::new(),
                ));
            }
            let deltas = staged_player.bag.consume_item(19_186, 1)?;
            if let Some(bp) = BagState::build_update_push(&deltas, now_ts) {
                pushes.push(bp);
            }
        }

        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(&staged_player);
        let (t_uid, t_name, t_level, t_fc, _t_htid, t2) =
            self.resolve_tm_target(target_pid, staged_player.level, all_players);
        let u1 = build_user_battle_dto(
            staged_player.uid,
            &staged_player.uname,
            staged_player.level,
            staged_player.vip,
            staged_player.fight_force(),
            staged_player.dress_id,
        );
        let u2 = build_user_battle_dto(t_uid, &t_name, t_level, 0, t_fc, 0);
        let sim = simulate_battle(brid, true, &t1, &t2, u1, u2, &[]);
        let report_blob = sim.to_amf3_report_bytes();
        let is_win = sim.is_win;

        let drop_qty = if is_win { 2_000 } else { 1_000 };
        pushes.extend(grant_rewards_to_player(
            &mut staged_player,
            &[
                RewardEntry::Item {
                    tid: 10_015,
                    qty: drop_qty,
                },
                RewardEntry::ArenaCoin(60),
            ],
            now_ts,
        )?);
        *player = staged_player;
        copy_engine.record_battle(sim);
        *self.tm_atk_num.entry(player.uid).or_insert(0) += 1;
        if is_win {
            *self.tm_defend_num.entry(player.uid).or_insert(0) += 1;
        }
        Ok((
            DtoValue::map([
                ("err", DtoValue::from("ok")),
                ("isWin", DtoValue::from(is_win)),
                ("brid", DtoValue::from(brid)),
                ("battleRecord", DtoValue::Bytes(report_blob)),
            ]),
            pushes,
        ))
    }

    pub fn tm_challenge(
        &mut self,
        player: &mut PlayerState,
        copy_engine: &mut CopyCampaignEngine,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let brid = copy_engine.alloc_brid();
        let t1 = extract_player_combat_units(player);
        let t2 = vec![CombatUnit::monster(890_001, 401, 0, player.level.max(1))];
        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            player.fight_force(),
            player.dress_id,
        );
        let u2 = build_user_battle_dto(1, "Lôi Chủ Thời Không", player.level.max(1), 0, 8_000, 0);
        let sim = simulate_battle(brid, true, &t1, &t2, u1, u2, &[]);
        let report_blob = sim.to_amf3_report_bytes();
        let is_win = sim.is_win;

        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::ArenaCoin(60), RewardEntry::Copper(10_000)],
            now_ts,
        )?;
        copy_engine.record_battle(sim);
        *self.tm_atk_num.entry(player.uid).or_insert(0) += 1;
        Ok((
            DtoValue::map([
                ("err", DtoValue::from("ok")),
                ("isWin", DtoValue::from(is_win)),
                ("brid", DtoValue::from(brid)),
                ("battleRecord", DtoValue::Bytes(report_blob)),
            ]),
            pushes,
        ))
    }

    /// Returns `timeMachineArena.getDefendRank` (`TmArenaProxy.lua:136-150` & `TmArenaRankPanel.lua:338-339`).
    pub fn tm_get_defend_rank(
        &mut self,
        player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> DtoValue {
        struct TmDefendRankRow {
            uid: u64,
            defend_num: u32,
            uname: String,
            utid: u32,
            fight_force: u64,
            dress_id: u32,
            pos: u32,
            pid: String,
        }
        let _ = self.ensure_registered(player);
        let server_num = parse_server_id_num(&player.server_id);
        let mut entries: Vec<TmDefendRankRow> = Vec::new();
        for (&pos, comp) in &self.ladder {
            let defend_num = if comp.is_npc {
                0
            } else {
                self.tm_defend_num.get(&comp.uid).copied().unwrap_or(0)
            };
            let p_info = all_players.get(&comp.uid);
            entries.push(TmDefendRankRow {
                uid: comp.uid,
                defend_num,
                uname: p_info.map_or_else(|| comp.uname.clone(), |p| p.uname.clone()),
                utid: p_info.map_or_else(
                    || comp.protagonist_utid(),
                    |p| normalize_protagonist_utid(p.utid, p.uid),
                ),
                fight_force: p_info.map_or(comp.fight_force, PlayerState::fight_force),
                dress_id: p_info.map_or(0, |p| p.dress_id),
                pos,
                pid: p_info.map_or_else(|| format!("pid_{}", comp.uid), |p| p.pid.clone()),
            });
        }
        entries.sort_by(|a, b| b.defend_num.cmp(&a.defend_num).then_with(|| a.pos.cmp(&b.pos)));

        let mut self_rank = 0u32;
        let mut rank_list = Vec::with_capacity(entries.len().min(50));
        for (idx, row_entry) in entries.into_iter().take(50).enumerate() {
            let r = (idx + 1) as u32;
            if row_entry.uid == player.uid {
                self_rank = r;
            }
            let mut row = vec![
                ("rank", DtoValue::from(r)),
                ("server_id", DtoValue::from(server_num)),
                ("uid", DtoValue::from(row_entry.uid)),
                ("pid", DtoValue::from(row_entry.pid)),
                ("uname", DtoValue::from(row_entry.uname)),
                ("guild_name", DtoValue::from("")),
                ("defend_num", DtoValue::from(row_entry.defend_num)),
                ("fight_force", DtoValue::from(row_entry.fight_force)),
                ("utid", DtoValue::from(row_entry.utid)),
                ("quality", DtoValue::from(5u32)),
                ("avatar_id", DtoValue::from(row_entry.utid)),
                ("title_id", DtoValue::from(0u32)),
            ];
            if row_entry.dress_id > 0 {
                row.push(("dress_id", DtoValue::from(row_entry.dress_id)));
            }
            rank_list.push(DtoValue::map(row));
        }

        let my_defend = self.tm_defend_num.get(&player.uid).copied().unwrap_or(0);
        let mut self_row = vec![
            ("teamType", DtoValue::from(1u32)),
            ("uname", DtoValue::from(player.uname.as_str())),
            ("guild_name", DtoValue::from("")),
            ("defend_num", DtoValue::from(my_defend)),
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
            ("self", DtoValue::map(self_row)),
            ("rank", DtoValue::Array(rank_list)),
        ])
    }

    /// Returns `timeMachineArena.getRankHistory` (`TmArenaProxy.lua:173-187`).
    pub fn tm_get_rank_history(&self, uid: u64, now_ts: u64) -> DtoValue {
        DtoValue::map([
            ("err", DtoValue::from("ok")),
            ("rankInfo", DtoValue::Array(self.tm_rank_history_entries(uid, now_ts))),
        ])
    }

    /// Claims `timeMachineArena.recRankReward` (`TmArenaProxy.lua:106-134`, `timeMachine_challenge_reward` rank 1).
    pub fn tm_rec_rank_reward(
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
        if self.tm_rec_challenge.get(&player.uid).copied() == Some(1) {
            return Ok((DtoValue::from("received"), Vec::new()));
        }
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::TmTreasureCoin(300), RewardEntry::ArenaCoin(100)],
            now_ts,
        )?;
        self.tm_rec_challenge.insert(player.uid, 1);
        Ok((DtoValue::from("ok"), pushes))
    }

    /// Builds `HeroFormationInfo:init(ret)` payload for `timeMachineArena.getFormation`,
    /// `timeMachineDotaTop.getFormation`, and synthetic rank/other-player formation views.
    /// Emits 1-based slot keys `"1".."6"`, omits unoccupied (`hid == 0`) slots, and includes
    /// full non-TM `HeroFormationInfo` fields (`soulStone`, `soulJade`, `topanimal`, `bingfu`,
    /// `bingshu`, `jobSkill`, `arrCounsellor`, `morePowerOpenCount`, `spirit`, `yanWu`, `brochure`).
    pub fn build_other_formation_dto(
        &self,
        target_pid_or_uid: &str,
        fallback_player: &PlayerState,
        all_players: &BTreeMap<u64, PlayerState>,
    ) -> DtoValue {
        fn empty_subslots(count: u8) -> DtoValue {
            let mut m = BTreeMap::new();
            for sub in 1..=count {
                m.insert(sub.to_string(), DtoValue::Map(BTreeMap::new()));
            }
            DtoValue::Map(m)
        }

        fn enrich_hero_dto(hero: &HeroInstance) -> DtoValue {
            let mut hdto = hero.to_hero_dto();
            if let DtoValue::Map(ref mut hm) = hdto {
                let mut arr_skill = BTreeMap::new();
                if hero.normal_skill_id > 0 {
                    arr_skill.insert(hero.normal_skill_id.to_string(), DtoValue::from(1u32));
                }
                if hero.rage_skill_id > 0 {
                    arr_skill.insert(hero.rage_skill_id.to_string(), DtoValue::from(1u32));
                }
                let mut hero_attr = BTreeMap::new();
                hero_attr.insert("hpBase".to_owned(), DtoValue::from(hero.max_hp.max(1_000)));
                hero_attr.insert("meleeDefBase".to_owned(), DtoValue::from(hero.pdef.max(100)));
                hero_attr.insert("magicDefBase".to_owned(), DtoValue::from(hero.mdef.max(100)));
                hero_attr.insert("generalAtkBase".to_owned(), DtoValue::from(hero.atk.max(200)));

                hm.insert("equip".to_owned(), DtoValue::Map(BTreeMap::new()));
                hm.insert("spirit".to_owned(), empty_subslots(6));
                hm.insert("yanWu".to_owned(), empty_subslots(4));
                hm.insert("brochure".to_owned(), empty_subslots(6));
                hm.insert("arrSkill".to_owned(), DtoValue::Map(arr_skill));
                hm.insert("heroAttr".to_owned(), DtoValue::Map(hero_attr));
            }
            hdto
        }

        fn assemble_root(
            user_info: BTreeMap<String, DtoValue>,
            pos_map: BTreeMap<String, DtoValue>,
            all_heros: BTreeMap<String, DtoValue>,
        ) -> DtoValue {
            DtoValue::map([
                ("userInfo", DtoValue::Map(user_info)),
                ("position", DtoValue::Map(pos_map)),
                ("partner", DtoValue::Map(BTreeMap::new())),
                ("buddy", DtoValue::Map(BTreeMap::new())),
                ("godanimal", DtoValue::Map(BTreeMap::new())),
                ("topanimal", DtoValue::Map(BTreeMap::new())),
                ("soulStone", empty_subslots(6)),
                ("soulJade", empty_subslots(6)),
                ("bingfu", DtoValue::Map(BTreeMap::new())),
                ("bingshu", DtoValue::Map(BTreeMap::new())),
                ("jobSkill", DtoValue::Map(BTreeMap::new())),
                ("arrCounsellor", DtoValue::Map(BTreeMap::new())),
                ("morePowerOpenCount", DtoValue::from(0u32)),
                ("morale", DtoValue::from(0u32)),
                ("allHeros", DtoValue::Map(all_heros)),
            ])
        }

        let stripped = target_pid_or_uid
            .strip_prefix("pid_")
            .unwrap_or(target_pid_or_uid);
        let parsed_uid = stripped.parse::<u64>().ok();
        let real_target = parsed_uid
            .and_then(|id| all_players.get(&id))
            .or_else(|| all_players.values().find(|p| p.pid == target_pid_or_uid));

        if let Some(other) = real_target {
            let mut user_info = BTreeMap::new();
            let fc = other.fight_force();
            user_info.insert(
                other.uid.to_string(),
                DtoValue::map([
                    ("uid", DtoValue::from(other.uid)),
                    ("pid", DtoValue::from(other.pid.as_str())),
                    ("uname", DtoValue::from(other.uname.as_str())),
                    ("level", DtoValue::from(other.level)),
                    ("utid", DtoValue::from(normalize_protagonist_utid(other.utid, other.uid))),
                    ("fc", DtoValue::from(fc)),
                    ("fight_force", DtoValue::from(fc)),
                    ("vip", DtoValue::from(other.vip)),
                    ("dress_id", DtoValue::from(other.dress_id)),
                    ("quality", DtoValue::from(5u32)),
                    ("avatar_id", DtoValue::from(other.utid.max(1))),
                    ("guild_id", DtoValue::from(0u64)),
                    ("guild_name", DtoValue::from("")),
                ]),
            );
            let mut pos_map = BTreeMap::new();
            let mut all_heros = BTreeMap::new();
            for (slot_idx, &hid) in other.roster.formation.iter().enumerate() {
                if hid != 0 {
                    if let Some(hero) = other.roster.heroes.get(&hid) {
                        let slot = slot_idx + 1;
                        pos_map.insert(slot.to_string(), DtoValue::from(hid));
                        all_heros.insert(hid.to_string(), enrich_hero_dto(hero));
                    }
                }
            }
            if all_heros.is_empty() {
                let syn_hid = 90_000_001u64;
                let hdto = enrich_hero_dto(&HeroInstance::from_template(
                    syn_hid,
                    other.utid.max(1),
                    other.level.max(1),
                ));
                pos_map.insert("1".to_owned(), DtoValue::from(syn_hid));
                all_heros.insert(syn_hid.to_string(), hdto);
            }
            return assemble_root(user_info, pos_map, all_heros);
        }

        let (t_uid, t_name, t_level, t_fc, t_utid, t_htid) = parsed_uid
            .and_then(|id| self.uid_to_pos.get(&id).and_then(|pos| self.ladder.get(pos)))
            .or_else(|| self.ladder.get(&1))
            .map_or_else(
                || {
                    (
                        1u64,
                        "Lôi Chủ Thời Không".to_owned(),
                        fallback_player.level.max(1),
                        8_000u64,
                        1u32,
                        401u32,
                    )
                },
                |c| {
                    (
                        c.uid,
                        c.uname.clone(),
                        c.level.max(1),
                        c.fight_force,
                        c.protagonist_utid(),
                        c.lead_htid.max(1),
                    )
                },
            );

        let mut user_info = BTreeMap::new();
        user_info.insert(
            t_uid.to_string(),
            DtoValue::map([
                ("uid", DtoValue::from(t_uid)),
                ("pid", DtoValue::from(format!("pid_{t_uid}"))),
                ("uname", DtoValue::from(t_name)),
                ("level", DtoValue::from(t_level)),
                ("utid", DtoValue::from(t_utid)),
                ("fc", DtoValue::from(t_fc)),
                ("fight_force", DtoValue::from(t_fc)),
                ("vip", DtoValue::from(0u32)),
                ("dress_id", DtoValue::from(1u32)),
                ("quality", DtoValue::from(5u32)),
                ("avatar_id", DtoValue::from(t_htid)),
                ("guild_id", DtoValue::from(0u64)),
                ("guild_name", DtoValue::from("")),
            ]),
        );
        let syn_hid = 90_000_001u64;
        let hdto = enrich_hero_dto(&HeroInstance::from_template(syn_hid, t_htid, t_level));
        let mut pos_map = BTreeMap::new();
        pos_map.insert("1".to_owned(), DtoValue::from(syn_hid));
        let mut all_heros = BTreeMap::new();
        all_heros.insert(syn_hid.to_string(), hdto);

        assemble_root(user_info, pos_map, all_heros)
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let pos = self.uid_to_pos.get(&uid).copied().unwrap_or(0);
        let used = self.attacks_used.get(&uid).copied().unwrap_or(0);
        let bought = self.attacks_bought.get(&uid).copied().unwrap_or(0);
        let wins = self.wins_today.get(&uid).copied().unwrap_or(0);
        let hist_min = self.history_min_pos.get(&uid).copied().unwrap_or(pos);
        let reward_time = self.last_reward_time.get(&uid).copied().unwrap_or(0);
        let tm_atk = self.tm_atk_num.get(&uid).copied().unwrap_or(0);
        let tm_day = self.tm_rec_day.get(&uid).copied().unwrap_or(0);
        let tm_chal = self.tm_rec_challenge.get(&uid).copied().unwrap_or(0);
        let tm_defend = self.tm_defend_num.get(&uid).copied().unwrap_or(0);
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
            && tm_atk == 0
            && tm_day == 0
            && tm_chal == 0
            && tm_defend == 0
            && tm_rank_days.is_empty()
        {
            return None;
        }

        let comp_dto = self.ladder.get(&pos).filter(|c| c.uid == uid).map(|c| {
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
            ("claimed_num", DtoValue::Array(claimed)),
            ("tm_atk", DtoValue::from(tm_atk)),
            ("tm_day", DtoValue::from(tm_day)),
            ("tm_chal", DtoValue::from(tm_chal)),
            ("tm_defend", DtoValue::from(tm_defend)),
            ("tm_rank_days", DtoValue::Array(tm_rank_days)),
            ("comp", comp_dto.unwrap_or(DtoValue::Null)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else {
            return;
        };
        let pos = m.get("pos").and_then(DtoValue::as_u32).unwrap_or(0);
        if pos > 0 {
            if let Some(old_pos) = self.uid_to_pos.insert(uid, pos) {
                if old_pos != pos
                    && self
                        .ladder
                        .get(&old_pos)
                        .is_some_and(|c| c.uid == uid)
                {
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
                    utid: comp_m
                        .get("utid")
                        .and_then(DtoValue::as_u32)
                        .map_or_else(|| normalize_protagonist_utid(0, uid), |u| normalize_protagonist_utid(u, uid)),
                    lead_htid: comp_m
                        .get("lead_htid")
                        .and_then(DtoValue::as_u32)
                        .unwrap_or(1),
                };
                if let Some(existing) = self.ladder.insert(pos, comp) {
                    if existing.uid != uid && existing.is_npc {
                        let next_pos = self
                            .ladder
                            .keys()
                            .next_back()
                            .copied()
                            .unwrap_or(15)
                            + 1;
                        let mut moved = existing;
                        moved.position = next_pos;
                        self.uid_to_pos.insert(moved.uid, next_pos);
                        self.ladder.insert(next_pos, moved);
                    }
                }
            }
        }
        if let Some(v) = m.get("hist_min").and_then(DtoValue::as_u32) {
            self.history_min_pos.insert(uid, v);
        }
        if let Some(v) = m.get("used").and_then(DtoValue::as_u32) {
            self.attacks_used.insert(uid, v);
        }
        if let Some(v) = m.get("bought").and_then(DtoValue::as_u32) {
            self.attacks_bought.insert(uid, v);
        }
        if let Some(v) = m.get("wins").and_then(DtoValue::as_u32) {
            self.wins_today.insert(uid, v);
        }
        if let Some(v) = m.get("reward_time").and_then(DtoValue::as_u64) {
            if v > 0 {
                self.last_reward_time.insert(uid, v);
            }
        }
        if let Some(arr) = m.get("claimed_num").and_then(DtoValue::as_array) {
            let set: BTreeSet<u32> = arr.iter().filter_map(DtoValue::as_u32).collect();
            if !set.is_empty() {
                self.claimed_num_rewards.insert(uid, set);
            }
        }
        if let Some(v) = m.get("tm_atk").and_then(DtoValue::as_u32) {
            self.tm_atk_num.insert(uid, v);
        }
        if let Some(v) = m.get("tm_day").and_then(DtoValue::as_u32) {
            self.tm_rec_day.insert(uid, v);
        }
        if let Some(v) = m.get("tm_chal").and_then(DtoValue::as_u32) {
            self.tm_rec_challenge.insert(uid, v);
        }
        if let Some(v) = m.get("tm_defend").and_then(DtoValue::as_u32) {
            self.tm_defend_num.insert(uid, v);
        }
        if let Some(arr) = m.get("tm_rank_days").and_then(DtoValue::as_array) {
            let set: BTreeSet<u64> = arr.iter().filter_map(DtoValue::as_u64).collect();
            if !set.is_empty() {
                self.tm_claimed_rank_days.insert(uid, set);
            }
        }
    }
}

