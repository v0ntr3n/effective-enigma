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
// Section 2.1: Normal Copy, TimeMachine Copy & Elite Copy (`CopyCampaignEngine`)
// ============================================================================

/// Returns the exact stronghold IDs for a chapter from `copy/copy.json` & `copy_small/copy_elite.json`
/// (e.g. Chapter `1001` has 5 stages `[100101, 100102, 100103, 100105, 100106]` — `100104` does NOT exist!).
pub fn chapter_stage_ids(chapter_id: u32) -> Vec<u32> {
    match chapter_id {
        1000 => vec![100_001],
        1001 => vec![100_101, 100_102, 100_103, 100_105, 100_106],
        1002 => (1..=6).map(|i| 100_200 + i).collect(),
        1003 => (1..=8).map(|i| 100_300 + i).collect(),
        1111 => (1..=30).map(|i| 111_100 + i).collect(),
        1004..=1204 => (1..=10).map(|i| chapter_id * 100 + i).collect(),
        // Elite Copy (`copy_small/copy_elite.json`: `2001`..`2002` have 3 stages, `2003`..`2170` have 4 stages)
        2001 | 2002 => (1..=3).map(|i| chapter_id * 100 + i).collect(),
        2003..=2170 => (1..=4).map(|i| chapter_id * 100 + i).collect(),
        _ => Vec::new(),
    }
}

/// Returns the exact Time Machine stronghold IDs from `timeMachine_copy/timeMachine_copy.json` (`1001..=1150`, 10 stages each).
pub fn tm_chapter_stage_ids(chapter_id: u32) -> Vec<u32> {
    match chapter_id {
        1001..=1150 => (1..=10).map(|i| chapter_id * 100 + i).collect(),
        _ => chapter_stage_ids(chapter_id),
    }
}

/// Returns the exact `open_copy_id` unlocked upon clearing the final stronghold of `chapter_id`.
pub fn next_open_chapter_id(chapter_id: u32) -> Option<u32> {
    match chapter_id {
        1000..=1203 => Some(chapter_id + 1),
        1204 => None,
        2001..=2169 => Some(chapter_id + 1),
        2170 => None,
        _ => None,
    }
}

/// Returns the exact `score_require` star chest thresholds from `copy/copy.json` & `copy_elite.json`.
pub fn chapter_star_thresholds(chapter_id: u32) -> &'static [u32] {
    match chapter_id {
        1000 => &[],
        1001 => &[5, 10, 15],
        1002 => &[6, 12, 18],
        1003 => &[8, 16, 24],
        1111 => &[30, 60, 90],
        1004..=1204 => &[10, 20, 30],
        2001 | 2002 => &[9],
        2003..=2170 => &[12],
        _ => &[10, 20, 30],
    }
}

#[derive(Debug, Clone, Default)]
pub struct StageRecord {
    pub stars: u32,
    pub attacks_today: u32,
    pub resets_today: u32,
    pub box_claimed: bool,
}

#[derive(Debug, Clone, Default)]
pub struct ChapterProgress {
    pub stages: BTreeMap<u32, StageRecord>,
    /// Bitmask of claimed chapter star chests (`box_idx` `0..=2`).
    pub prize_mask: u32,
}

#[derive(Debug, Clone)]
pub struct PendingStageBattle {
    pub brid: u64,
    pub is_tm: bool,
    pub chapter_id: u32,
    pub copy_id: u32,
    pub sim: SimulatedBattle,
    pub drops: Vec<RewardEntry>,
}

/// Manages Normal/Elite/Celebrity/TimeMachine campaign progression, `copy.attack`, `copy.pass`,
/// `copy.sweep`, `copy.fetchPrize`, `copy.fetchBoxReward`, `copy.resetAtk`, and `battle.getRecord`.
#[derive(Debug, Clone)]
pub struct CopyCampaignEngine {
    pub(super) next_brid: u64,
    /// `(uid, is_tm, copy_type) -> (chapter_id -> ChapterProgress)`
    pub(super) progress: BTreeMap<(u64, bool, u32), BTreeMap<u32, ChapterProgress>>,
    pub(super) fresher_reward_index: BTreeMap<u64, u32>,
    pub(super) famous_pass_times: BTreeMap<u64, u32>,
    pub(super) pending_battles: BTreeMap<(u64, bool), PendingStageBattle>,
    pub(super) battle_records: BTreeMap<u64, SimulatedBattle>,
}

impl Default for CopyCampaignEngine {
    fn default() -> Self {
        Self::new()
    }
}

impl CopyCampaignEngine {
    pub const EXEC_COST_PER_STAGE: u32 = 6;
    pub const ELITE_EXEC_COST_PER_STAGE: u32 = 12;
    pub const MAX_DAILY_ATTACKS: u32 = 10;
    pub const MAX_ELITE_DAILY_ATTACKS: u32 = 3;

    pub fn new() -> Self {
        Self {
            next_brid: 700_001,
            progress: BTreeMap::new(),
            fresher_reward_index: BTreeMap::new(),
            famous_pass_times: BTreeMap::new(),
            pending_battles: BTreeMap::new(),
            battle_records: BTreeMap::new(),
        }
    }

    pub fn alloc_brid(&mut self) -> u64 {
        let id = self.next_brid;
        self.next_brid += 1;
        id
    }

    pub fn record_battle(&mut self, sim: SimulatedBattle) {
        self.battle_records.insert(sim.brid, sim);
    }

    pub fn get_record(&self, brid: u64) -> Option<&SimulatedBattle> {
        self.battle_records.get(&brid)
    }

    pub fn get_record_blob(&self, brid: u64) -> Option<Vec<u8>> {
        self.battle_records
            .get(&brid)
            .map(SimulatedBattle::to_amf3_report_bytes)
    }

    pub fn get_zlib_record_blob(&self, brid: u64) -> Option<Vec<u8>> {
        self.battle_records
            .get(&brid)
            .map(SimulatedBattle::to_zlib_amf3_report_bytes)
    }

    fn copy_type_for_chapter(chapter_id: u32) -> u32 {
        if (2001..3000).contains(&chapter_id) {
            2
        } else if chapter_id >= 3000 {
            3
        } else {
            1
        }
    }

    fn max_daily_attacks_for_chapter(chapter_id: u32) -> u32 {
        if Self::copy_type_for_chapter(chapter_id) == 2 {
            Self::MAX_ELITE_DAILY_ATTACKS
        } else {
            Self::MAX_DAILY_ATTACKS
        }
    }

    /// Resolves authentic per-stage daily attack/sweep limit from `copy.db:strongh.default_limit`
    /// (or `timeMachine_copy.db:timeMachine_strongh.default_limit` under `is_tm`), falling back
    /// to chapter defaults (`10` normal / `3` elite) only when `default_limit` is absent.
    pub fn max_daily_attacks_for_stage(chapter_id: u32, copy_id: u32, is_tm: bool) -> u32 {
        gserver_data::strongh_daily_limit(copy_id, is_tm)
            .filter(|&lim| lim > 0)
            .unwrap_or_else(|| Self::max_daily_attacks_for_chapter(chapter_id))
    }

    fn exec_cost_for_chapter(chapter_id: u32) -> u32 {
        if Self::copy_type_for_chapter(chapter_id) == 2 {
            Self::ELITE_EXEC_COST_PER_STAGE
        } else {
            Self::EXEC_COST_PER_STAGE
        }
    }

    /// Resolves authentic stamina (`execution`) cost from `copy.db:strongh.stamina_cost_win`,
    /// falling back to chapter default only when absent.
    pub fn exec_cost_for_stage(chapter_id: u32, copy_id: u32, is_tm: bool) -> u32 {
        gserver_data::authentic_stage(copy_id, is_tm)
            .map(|s| s.stamina_cost)
            .filter(|&c| c > 0)
            .unwrap_or_else(|| Self::exec_cost_for_chapter(chapter_id))
    }

    fn ensure_player_chapters(
        &mut self,
        uid: u64,
        is_tm: bool,
        copy_type: u32,
    ) -> &mut BTreeMap<u32, ChapterProgress> {
        let chapters = self.progress.entry((uid, is_tm, copy_type)).or_default();
        match copy_type {
            1 => {
                chapters.entry(1001).or_default();
            }
            2 => {
                chapters.entry(2001).or_default();
            }
            _ => {}
        }
        chapters
    }

    /// Returns `copy.getList` (`args = [copyType]`) matching `CopyData:parseData` & `EliteCopyData:parseData`.
    pub fn get_list(&mut self, uid: u64, copy_type: u32) -> DtoValue {
        self.get_list_ext(uid, copy_type, false)
    }

    pub fn get_list_ext(&mut self, uid: u64, copy_type: u32, is_tm: bool) -> DtoValue {
        let fresher_idx = self.fresher_reward_index.get(&uid).copied().unwrap_or(0);
        let chapters = self.ensure_player_chapters(uid, is_tm, copy_type);
        let mut copy_data = BTreeMap::new();
        for (&chap_id, chap) in chapters.iter() {
            let total_star: u32 = chap.stages.values().map(|s| s.stars).sum();
            let passed_count = chap.stages.values().filter(|s| s.stars > 0).count() as u32;
            let box_num = chap.stages.values().filter(|s| s.box_claimed).count() as u32;
            copy_data.insert(
                chap_id.to_string(),
                DtoValue::map([
                    ("star", DtoValue::from(total_star)),
                    ("score", DtoValue::from(total_star)),
                    ("prize", DtoValue::from(chap.prize_mask)),
                    ("prized_num", DtoValue::from(chap.prize_mask)),
                    ("pass_strongh", DtoValue::from(passed_count)),
                    ("box_reward_num", DtoValue::from(box_num)),
                ]),
            );
        }
        DtoValue::map([
            ("fresherRewardIndex", DtoValue::from(fresher_idx)),
            ("copyData", DtoValue::Map(copy_data)),
        ])
    }

    /// Returns `copy.getCopy` (`args = [chapterId]`) stage details matching `CopyInfoDataController:_initChapterData`.
    /// Emits accurate `va_copy` (`pass = attacks_today`, never fabricating fake 3-star clears on uncleared stages!)
    /// alongside `va_copy_info`, `score`, `prize`, and `prized_num`.
    pub fn get_chapter(&mut self, uid: u64, chapter_id: u32) -> DtoValue {
        self.get_chapter_ext(uid, chapter_id, false)
    }

    pub fn get_chapter_ext(&mut self, uid: u64, chapter_id: u32, is_tm: bool) -> DtoValue {
        let copy_type = Self::copy_type_for_chapter(chapter_id);
        let chapters = self.ensure_player_chapters(uid, is_tm, copy_type);
        let chap_opt = chapters.get(&chapter_id);
        let total_score: u32 =
            chap_opt.map_or(0, |chap| chap.stages.values().map(|s| s.stars).sum());
        let prize_mask = chap_opt.map_or(0, |chap| chap.prize_mask);
        let mut strongholds = BTreeMap::new();
        let mut va_copy = BTreeMap::new();

        if let Some(chap) = chap_opt {
            for (&copy_id, rec) in &chap.stages {
                let daily_cap = Self::max_daily_attacks_for_stage(chapter_id, copy_id, is_tm);
                let total_allowed = (rec.resets_today + 1) * daily_cap;
                let less_num = total_allowed.saturating_sub(rec.attacks_today);
                let star_status = if chapter_id < 2001 {
                    0u32
                } else if rec.stars >= 3 {
                    7u32
                } else if rec.stars == 2 {
                    3u32
                } else if rec.stars == 1 {
                    1u32
                } else {
                    0u32
                };
                strongholds.insert(
                    copy_id.to_string(),
                    DtoValue::map([
                        ("copy_id", DtoValue::from(copy_id)),
                        ("star", DtoValue::from(rec.stars)),
                        ("less_num", DtoValue::from(less_num)),
                        ("pass", DtoValue::from(rec.attacks_today)),
                        ("reset_num", DtoValue::from(rec.resets_today)),
                        (
                            "box_status",
                            DtoValue::from(if rec.box_claimed {
                                2u32
                            } else if rec.stars > 0 {
                                1u32
                            } else {
                                0u32
                            }),
                        ),
                    ]),
                );
                va_copy.insert(
                    copy_id.to_string(),
                    DtoValue::map([
                        ("reset", DtoValue::from(rec.resets_today)),
                        ("normal_star", DtoValue::from(rec.stars)),
                        ("star_status", DtoValue::from(star_status)),
                        // `CopyInfoDataController`: `canDefeatNum = (reset + 1) * limit - pass`!
                        ("pass", DtoValue::from(rec.attacks_today)),
                        (
                            "box_reward",
                            DtoValue::from(if rec.box_claimed { 1u32 } else { 0u32 }),
                        ),
                    ]),
                );
            }
        }

        DtoValue::map([
            ("chapter_id", DtoValue::from(chapter_id)),
            ("score", DtoValue::from(total_score)),
            ("prize", DtoValue::from(prize_mask)),
            ("prized_num", DtoValue::from(prize_mask)),
            ("va_copy", DtoValue::Map(va_copy)),
            ("va_copy_info", DtoValue::Map(strongholds)),
        ])
    }

    fn validate_stage_in_chapter(chapter_id: u32, copy_id: u32, allow_tm: bool) -> bool {
        if chapter_id < 1000 || copy_id < 100_000 || copy_id / 100 != chapter_id {
            return false;
        }
        let valid_normal = chapter_stage_ids(chapter_id);
        if valid_normal.contains(&copy_id) {
            return true;
        }
        allow_tm && tm_chapter_stage_ids(chapter_id).contains(&copy_id)
    }

    fn validate_stage_unlocked(
        &mut self,
        uid: u64,
        chapter_id: u32,
        copy_id: u32,
        is_tutorial_before_login: bool,
        is_tm: bool,
    ) -> Result<(), &'static str> {
        if !Self::validate_stage_in_chapter(chapter_id, copy_id, is_tm) {
            return Err("invalid_copy_stage");
        }
        if is_tutorial_before_login || chapter_id == 1000 {
            return Ok(());
        }
        let copy_type = Self::copy_type_for_chapter(chapter_id);
        let stage_list = if is_tm {
            tm_chapter_stage_ids(chapter_id)
        } else {
            chapter_stage_ids(chapter_id)
        };
        let Some(stage_idx) = stage_list.iter().position(|&id| id == copy_id) else {
            return Err("invalid_copy_stage");
        };

        let chapters = self.ensure_player_chapters(uid, is_tm, copy_type);
        let already_cleared_target = chapters
            .get(&chapter_id)
            .and_then(|c| c.stages.get(&copy_id))
            .is_some_and(|r| r.stars > 0);
        if already_cleared_target {
            return Ok(());
        }

        // Chapter gate: starting chapters (`1001` normal, `2001` elite) are open from the start;
        // subsequent chapters require clearing the previous chapter's final stronghold.
        let is_starting_chapter = (copy_type == 1 && chapter_id == 1001)
            || (copy_type == 2 && chapter_id == 2001);
        if !is_starting_chapter {
            let prev_chapter = chapter_id.saturating_sub(1);
            let prev_stages = if is_tm {
                tm_chapter_stage_ids(prev_chapter)
            } else {
                chapter_stage_ids(prev_chapter)
            };
            let prev_chapter_cleared = prev_stages.last().copied().is_some_and(|last_stage| {
                chapters
                    .get(&prev_chapter)
                    .and_then(|c| c.stages.get(&last_stage))
                    .is_some_and(|r| r.stars > 0)
            });
            if !prev_chapter_cleared {
                return Err("chapter_locked");
            }
        }

        // Stronghold gate (`require_strongh_id`): each stage after the first requires the prior stage cleared.
        if stage_idx > 0 {
            let prev_stage = stage_list[stage_idx - 1];
            let prev_stage_cleared = chapters
                .get(&chapter_id)
                .and_then(|c| c.stages.get(&prev_stage))
                .is_some_and(|r| r.stars > 0);
            if !prev_stage_cleared {
                return Err("stage_locked");
            }
        }
        Ok(())
    }

    /// Starts a PvE stage fight (`copy.attack`, `timeMachineCopy.attack`, or `user.beforLoginBattle`),
    /// returning crash-proof `serverData` (`brid`, `arrSeed`, `atkTurn`, `drop`, `battleInfo`, `userInfo` map).
    pub fn attack_stage(
        &mut self,
        player: &PlayerState,
        chapter_id: u32,
        copy_id: u32,
        is_tutorial_before_login: bool,
    ) -> Result<DtoValue, &'static str> {
        self.attack_stage_ext(player, chapter_id, copy_id, is_tutorial_before_login, false)
    }

    pub fn attack_tm_stage(
        &mut self,
        player: &PlayerState,
        chapter_id: u32,
        copy_id: u32,
    ) -> Result<DtoValue, &'static str> {
        self.attack_stage_ext(player, chapter_id, copy_id, false, true)
    }

    fn attack_stage_ext(
        &mut self,
        player: &PlayerState,
        chapter_id: u32,
        copy_id: u32,
        is_tutorial_before_login: bool,
        is_tm: bool,
    ) -> Result<DtoValue, &'static str> {
        self.validate_stage_unlocked(
            player.uid,
            chapter_id,
            copy_id,
            is_tutorial_before_login,
            is_tm,
        )?;
        let copy_type = Self::copy_type_for_chapter(chapter_id);
        let exec_cost = Self::exec_cost_for_stage(chapter_id, copy_id, is_tm);
        let daily_cap = Self::max_daily_attacks_for_stage(chapter_id, copy_id, is_tm);

        if !is_tutorial_before_login {
            if player.execution < exec_cost {
                return Err("not_enough_execution");
            }
            let (attacks_today, resets_today) = self
                .progress
                .get(&(player.uid, is_tm, copy_type))
                .and_then(|chaps| chaps.get(&chapter_id))
                .and_then(|chap| chap.stages.get(&copy_id))
                .map_or((0, 0), |rec| (rec.attacks_today, rec.resets_today));
            let max_today = resets_today.saturating_add(1).saturating_mul(daily_cap);
            if attacks_today >= max_today {
                return Err("attack_limit_reached");
            }
        }

        let brid = self.alloc_brid();
        let stage_idx = (copy_id % 100).max(1);
        let base_chap = if copy_type == 2 { 2001 } else { 1001 };
        let monster_lv = if is_tutorial_before_login {
            1
        } else {
            ((chapter_id.saturating_sub(base_chap)) * 5 + stage_idx).max(1)
        };

        let team1 = extract_player_combat_units(player);
        let team2 = build_stage_team2_for_realm(copy_id, 90_000_001, monster_lv, is_tm);

        let drops = build_authentic_stage_drops(copy_id, is_tm, player.level, brid);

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
            0,
            &format!("StageBoss_{copy_id}"),
            monster_lv,
            0,
            squad_fight_force(&team2),
            0,
        );

        let extra_monsters = build_stage_extra_monsters(copy_id, &team1, monster_lv);
        let sim = simulate_battle_with_extra(
            brid,
            false,
            &team1,
            &team2,
            u1,
            u2,
            &drops,
            extra_monsters,
        );
        let mut attack_dto = sim.server_attack_dto.clone();
        if let DtoValue::Map(ref mut m) = attack_dto {
            m.insert("ret".to_owned(), DtoValue::from("ok"));
            m.insert("appraisal".to_owned(), DtoValue::from(sim.appraisal));
            m.insert(
                "fightRet".to_owned(),
                DtoValue::Bytes(sim.to_amf3_report_bytes()),
            );
        }
        self.battle_records.insert(brid, sim.clone());
        self.pending_battles.insert(
            (player.uid, is_tm),
            PendingStageBattle {
                brid,
                is_tm,
                chapter_id,
                copy_id,
                sim,
                drops,
            },
        );
        Ok(attack_dto)
    }

    /// Settles a cleared stage (`copy.pass`, `args = [chapterId, copyId, fightInfo]`), deducting
    /// execution, awarding stars/exp/drops, unlocking `open_copy_id` ONLY when the chapter's real
    /// final stronghold is cleared (`100106`, `100206`, `100308`, `111130`, `XXXX10`), and emitting pushes.
    pub fn pass_stage(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.pass_stage_ext(player, chapter_id, copy_id, now_ts, false)
    }

    pub fn pass_tm_stage(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.pass_stage_ext(player, chapter_id, copy_id, now_ts, true)
    }

    fn pass_stage_ext(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
        is_tm: bool,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.validate_stage_unlocked(player.uid, chapter_id, copy_id, false, is_tm)?;
        let copy_type = Self::copy_type_for_chapter(chapter_id);
        let exec_cost = Self::exec_cost_for_stage(chapter_id, copy_id, is_tm);
        let daily_cap = Self::max_daily_attacks_for_stage(chapter_id, copy_id, is_tm);
        if player.execution < exec_cost {
            return Err("not_enough_execution");
        }
        let (attacks_today, resets_today) = self
            .progress
            .get(&(player.uid, is_tm, copy_type))
            .and_then(|chaps| chaps.get(&chapter_id))
            .and_then(|chap| chap.stages.get(&copy_id))
            .map_or((0, 0), |rec| (rec.attacks_today, rec.resets_today));
        let max_today = resets_today.saturating_add(1).saturating_mul(daily_cap);
        if attacks_today >= max_today {
            return Err("attack_limit_reached");
        }

        let pending = match self.pending_battles.remove(&(player.uid, is_tm)) {
            Some(p) if p.chapter_id == chapter_id && p.copy_id == copy_id && p.is_tm == is_tm => p,
            _ => {
                let _ = self.attack_stage_ext(player, chapter_id, copy_id, false, is_tm)?;
                self.pending_battles
                    .remove(&(player.uid, is_tm))
                    .ok_or("no_active_battle")?
            }
        };

        if !pending.sim.is_win {
            return Ok((
                DtoValue::map([
                    ("battle_result", DtoValue::from(0u32)),
                    ("star", DtoValue::from(0u32)),
                    ("star_status", DtoValue::from(0u32)),
                    ("drop", build_copy_drop_dto(&[])),
                ]),
                Vec::new(),
            ));
        }

        let mut staged_player = player.clone();
        let prev_progress = self.progress.get(&(staged_player.uid, is_tm, copy_type)).cloned();
        let prev_elite = if !is_tm && copy_type == 1 {
            self.progress.get(&(staged_player.uid, false, 2)).cloned()
        } else {
            None
        };

        staged_player.execution = staged_player.execution.saturating_sub(exec_cost);
        staged_player.execution_time = now_ts;
        let exp_gain = u64::from(staged_player.level.max(1)) * 60;
        Self::add_player_exp_with_level_up(&mut staged_player, exp_gain);

        let new_stars = pending.sim.stars.max(1);
        let stage_list = if is_tm {
            tm_chapter_stage_ids(chapter_id)
        } else {
            chapter_stage_ids(chapter_id)
        };
        let is_final_stage = stage_list.last().copied() == Some(copy_id);

        let mut unlocked_chapters = Vec::new();
        let chap_score = {
            let chapters = self.ensure_player_chapters(staged_player.uid, is_tm, copy_type);
            let chap = chapters.entry(chapter_id).or_default();
            let rec = chap.stages.entry(copy_id).or_default();
            rec.stars = rec.stars.max(new_stars);
            rec.attacks_today += 1;
            let total_score: u32 = chap.stages.values().map(|s| s.stars).sum();

            if is_final_stage {
                if let Some(next_chap) = next_open_chapter_id(chapter_id) {
                    if !chapters.contains_key(&next_chap) {
                        chapters.entry(next_chap).or_default();
                        unlocked_chapters.push(next_chap);
                    }
                }
            }
            total_score
        };

        // If clearing Normal chapter `1001`..`1170` final stage and level >= 26, ensure matching Elite chapter can open
        if !is_tm
            && copy_type == 1
            && is_final_stage
            && staged_player.level >= 26
            && (1001..=1170).contains(&chapter_id)
        {
            let elite_chap = chapter_id + 1000;
            let elite_chaps = self.ensure_player_chapters(staged_player.uid, false, 2);
            if elite_chap == 2001
                || elite_chaps
                    .get(&(elite_chap - 1))
                    .and_then(|prev| {
                        chapter_stage_ids(elite_chap - 1)
                            .last()
                            .and_then(|last_s| prev.stages.get(last_s))
                    })
                    .is_some_and(|r| r.stars > 0)
            {
                elite_chaps.entry(elite_chap).or_default();
            }
        }

        let mut pushes = match grant_rewards_to_player(&mut staged_player, &pending.drops, now_ts) {
            Ok(p) => p,
            Err(e) => {
                if let Some(prev) = prev_progress {
                    self.progress
                        .insert((staged_player.uid, is_tm, copy_type), prev);
                } else {
                    self.progress.remove(&(staged_player.uid, is_tm, copy_type));
                }
                if !is_tm && copy_type == 1 {
                    if let Some(prev_el) = prev_elite {
                        self.progress.insert((staged_player.uid, false, 2), prev_el);
                    } else {
                        self.progress.remove(&(staged_player.uid, false, 2));
                    }
                }
                self.pending_battles
                    .insert((staged_player.uid, is_tm), pending);
                return Err(e);
            }
        };
        let prev_level = player.level;
        *player = staged_player;
        let mut user_fields = vec![
            ("execution", DtoValue::from(player.execution)),
            ("execution_time", DtoValue::from(player.execution_time)),
            ("exp", DtoValue::from(player.exp)),
            ("fight_force", DtoValue::from(player.fight_force())),
        ];
        if player.level != prev_level {
            user_fields.push(("level", DtoValue::from(player.level)));
        }
        pushes.insert(0, PlayerState::build_user_update_push(user_fields, now_ts));

        let star_status = if chapter_id < 2001 {
            0u32
        } else if new_stars >= 3 {
            7u32
        } else if new_stars == 2 {
            3u32
        } else {
            1u32
        };
        let drop_dto = build_copy_drop_dto(&pending.drops);
        let new_copy_dto = DtoValue::Array(unlocked_chapters.into_iter().map(DtoValue::from).collect());
        let ret = DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("battle_result", DtoValue::from(1u32)),
            ("brid", DtoValue::from(pending.brid)),
            ("star", DtoValue::from(new_stars)),
            ("score", DtoValue::from(chap_score)),
            ("star_status", DtoValue::from(star_status)),
            ("exp", DtoValue::from(exp_gain)),
            ("drop", drop_dto.clone()),
            ("reward", drop_dto),
            ("new_copy_or_base", new_copy_dto),
            ("star_fragment", DtoValue::Map(BTreeMap::new())),
        ]);
        Ok((ret, pushes))
    }

    pub fn battle_fail(
        &mut self,
        uid: u64,
        chapter_id: u32,
        copy_id: u32,
    ) -> Result<DtoValue, &'static str> {
        self.battle_fail_ext(uid, chapter_id, copy_id, false)
    }

    pub fn battle_fail_ext(
        &mut self,
        uid: u64,
        chapter_id: u32,
        copy_id: u32,
        is_tm: bool,
    ) -> Result<DtoValue, &'static str> {
        if !Self::validate_stage_in_chapter(chapter_id, copy_id, is_tm) {
            return Err("invalid_copy_stage");
        }
        self.pending_battles.remove(&(uid, is_tm));
        Ok(DtoValue::map([("ret", DtoValue::from("ok"))]))
    }

    fn add_player_exp_with_level_up(player: &mut PlayerState, exp_gain: u64) {
        player.level = player.level.clamp(1, 200);
        if let Some(curve) = gserver_data::exp_curve_by_id(1) {
            let min_exp = curve.total_exp_for_level(player.level);
            player.exp = player.exp.max(min_exp).saturating_add(exp_gain);
            player.level = curve.level_from_total_exp(player.exp, player.level).min(200);
        } else {
            player.exp = player.exp.saturating_add(exp_gain);
            while player.level < 200 {
                let threshold = u64::from(player.level.max(1)) * 200;
                if player.exp >= threshold {
                    player.level = (player.level + 1).min(200);
                } else {
                    break;
                }
            }
        }
        let main_hid = player.roster.formation[0];
        if let Some(mh) = player.roster.heroes.get_mut(&main_hid) {
            let level_changed = mh.level != player.level;
            mh.level = player.level;
            mh.exp = player.exp;
            if level_changed {
                mh.recalculate_stats();
            }
        }
    }

    /// Sweeps a 3-star cleared stage (`copy.sweep` / `timeMachineCopy.sweep`, `args = [chapterId, copyId, num, isMultiple]`).
    /// Returns a **top-level 1-indexed `DtoValue::Array`** of per-sweep drop dictionaries so
    /// `CopySweepPanel.lua:79` (`if type(c) == "table" and c[1] then`) displays every sweep round!
    pub fn sweep_stage(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        sweep_num: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.sweep_stage_ext(player, chapter_id, copy_id, sweep_num, now_ts, false)
    }

    pub fn sweep_stage_ext(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        sweep_num: u32,
        now_ts: u64,
        is_tm: bool,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !Self::validate_stage_in_chapter(chapter_id, copy_id, is_tm) {
            return Err("invalid_copy_stage");
        }
        let copy_type = Self::copy_type_for_chapter(chapter_id);
        let exec_cost = Self::exec_cost_for_stage(chapter_id, copy_id, is_tm);
        let daily_cap = Self::max_daily_attacks_for_stage(chapter_id, copy_id, is_tm);
        let n = sweep_num.clamp(1, daily_cap.max(1));
        let needed_exec = exec_cost.checked_mul(n).ok_or("not_enough_execution")?;
        if player.execution < needed_exec {
            return Err("not_enough_execution");
        }
        {
            let chapters = self.ensure_player_chapters(player.uid, is_tm, copy_type);
            let rec = chapters
                .get(&chapter_id)
                .and_then(|c| c.stages.get(&copy_id))
                .ok_or("stage_not_cleared")?;
            if rec.stars < 3 {
                return Err("requires_3_stars");
            }
            let max_today = rec
                .resets_today
                .saturating_add(1)
                .saturating_mul(daily_cap);
            if rec.attacks_today.saturating_add(n) > max_today {
                return Err("attack_limit_reached");
            }
        }

        let mut all_rewards = Vec::with_capacity(n as usize * 4);
        let mut round_drops = Vec::with_capacity(n as usize);
        for round_idx in 0..n {
            let seed = now_ts
                .wrapping_add(u64::from(copy_id))
                .wrapping_add(u64::from(round_idx));
            let round_drop = build_authentic_stage_drops(copy_id, is_tm, player.level, seed);
            all_rewards.extend_from_slice(&round_drop);
            round_drops.push(round_drop);
        }

        // Apply bag/reward grants before mutating execution/exp/level/attacks so `bag_full` rolls back cleanly.
        let mut pushes = grant_rewards_to_player(player, &all_rewards, now_ts)?;

        let prev_level = player.level;
        player.execution -= needed_exec;
        player.execution_time = now_ts;
        let exp_lv_factor = gserver_data::authentic_stage(copy_id, is_tm)
            .map(|s| u64::from(s.exp_lv.max(20)) * 3)
            .unwrap_or(60);
        let mut sweep_rounds = Vec::with_capacity(n as usize);
        for round_drop in round_drops {
            let exp_per_round = u64::from(player.level.max(1)) * exp_lv_factor;
            Self::add_player_exp_with_level_up(player, exp_per_round);
            let mut drop_map = match build_copy_drop_dto(&round_drop) {
                DtoValue::Map(m) => m,
                _ => BTreeMap::new(),
            };
            drop_map.insert("exp".to_owned(), DtoValue::from(exp_per_round));
            drop_map.insert("extra".to_owned(), DtoValue::Map(BTreeMap::new()));
            sweep_rounds.push(DtoValue::Map(drop_map));
        }
        {
            let chapters = self.ensure_player_chapters(player.uid, is_tm, copy_type);
            if let Some(rec) = chapters
                .entry(chapter_id)
                .or_default()
                .stages
                .get_mut(&copy_id)
            {
                rec.attacks_today += n;
            }
        }

        let mut user_fields = vec![
            ("execution", DtoValue::from(player.execution)),
            ("execution_time", DtoValue::from(player.execution_time)),
            ("exp", DtoValue::from(player.exp)),
            ("fight_force", DtoValue::from(player.fight_force())),
        ];
        if player.level != prev_level {
            user_fields.push(("level", DtoValue::from(player.level)));
        }
        pushes.insert(0, PlayerState::build_user_update_push(user_fields, now_ts));

        Ok((DtoValue::Array(sweep_rounds), pushes))
    }

    /// Resets daily attack count on a stage (`copy.resetAtk` / `copy.resetCopyFightNum`, `args = [chapterId, copyId]`).
    pub fn reset_attack_count(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.reset_attack_count_ext(player, chapter_id, copy_id, now_ts, false)
    }

    pub fn reset_attack_count_ext(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
        is_tm: bool,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !Self::validate_stage_in_chapter(chapter_id, copy_id, is_tm) {
            return Err("invalid_copy_stage");
        }
        let copy_type = Self::copy_type_for_chapter(chapter_id);
        let cur_resets = self
            .progress
            .get(&(player.uid, is_tm, copy_type))
            .and_then(|chaps| chaps.get(&chapter_id))
            .and_then(|c| c.stages.get(&copy_id))
            .map_or(0, |r| r.resets_today);
        let cost = match cur_resets {
            0 => 20i64,
            1 => 50i64,
            _ => 100i64,
        };
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        player.gold -= cost;
        let chapters = self.ensure_player_chapters(player.uid, is_tm, copy_type);
        let rec = chapters
            .entry(chapter_id)
            .or_default()
            .stages
            .entry(copy_id)
            .or_default();
        rec.attacks_today = 0;
        rec.resets_today += 1;
        let resets_today = rec.resets_today;

        let pushes = vec![PlayerState::build_user_update_push(
            [("gold", DtoValue::from(player.gold))],
            now_ts,
        )];
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("reset_num", DtoValue::from(resets_today)),
            ]),
            pushes,
        ))
    }

    pub fn reset_atk_num(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.reset_attack_count(player, chapter_id, copy_id, now_ts)
    }

    /// Claims a chapter star chest (`copy.fetchPrize`, `args = [chapterId, boxIdx0Based]`)
    /// using authentic `score_require` thresholds from `copy/copy.json` (`[5,10,15]`, `[6,12,18]`, `[8,16,24]`, `[10,20,30]`, `[30,60,90]`).
    pub fn fetch_chapter_prize(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        box_idx_zero_based: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.fetch_chapter_prize_ext(player, chapter_id, box_idx_zero_based, now_ts, false)
    }

    pub fn fetch_chapter_prize_ext(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        box_idx_zero_based: u32,
        now_ts: u64,
        is_tm: bool,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let valid_chapter = if is_tm {
            !tm_chapter_stage_ids(chapter_id).is_empty()
        } else {
            !chapter_stage_ids(chapter_id).is_empty()
        };
        if !valid_chapter {
            return Err("invalid_copy_stage");
        }
        let thresholds = chapter_star_thresholds(chapter_id);
        let Some(&req_stars) = thresholds.get(box_idx_zero_based as usize) else {
            return Err("invalid_box_idx");
        };
        let bit = 1u32 << box_idx_zero_based;
        let copy_type = Self::copy_type_for_chapter(chapter_id);

        let cur_stars = {
            let chapters = self.ensure_player_chapters(player.uid, is_tm, copy_type);
            let chap = chapters.entry(chapter_id).or_default();
            let cur_stars: u32 = chap.stages.values().map(|s| s.stars).sum();
            if cur_stars < req_stars {
                return Err("stars_not_enough");
            }
            if (chap.prize_mask & bit) != 0 {
                return Err("prize_already_claimed");
            }
            cur_stars
        };

        let mut reward = gserver_data::authentic_chapter(chapter_id, is_tm)
            .map(|ch| {
                let triples = match box_idx_zero_based {
                    0 => &ch.reward_1,
                    1 => &ch.reward_2,
                    _ => &ch.reward_3,
                };
                authentic_triples_to_rewards(triples)
            })
            .unwrap_or_default();
        if reward.is_empty() {
            reward = vec![
                RewardEntry::Gold(100 * i64::from(box_idx_zero_based + 1)),
                RewardEntry::Item { tid: 16012, qty: 1 },
            ];
        }
        let pushes = grant_rewards_to_player(player, &reward, now_ts)?;
        let prize_mask = {
            let chapters = self.ensure_player_chapters(player.uid, is_tm, copy_type);
            let chap = chapters.entry(chapter_id).or_default();
            chap.prize_mask |= bit;
            chap.prize_mask
        };
        let reward_dto = DtoValue::Array(reward.iter().copied().map(RewardEntry::to_triplet_dto).collect());
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("prize", DtoValue::from(prize_mask)),
                ("prized_num", DtoValue::from(prize_mask)),
                ("score", DtoValue::from(cur_stars)),
                ("reward", reward_dto),
            ]),
            pushes,
        ))
    }

    pub fn get_prize(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        box_idx_zero_based: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.fetch_chapter_prize(player, chapter_id, box_idx_zero_based, now_ts)
    }

    /// Claims a stage point chest (`copy.fetchBoxReward`, `args = [chapterId, copyId]` -> `"ok"`).
    pub fn fetch_stage_box_reward(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.fetch_stage_box_reward_ext(player, chapter_id, copy_id, now_ts, false)
    }

    pub fn fetch_stage_box_reward_ext(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
        is_tm: bool,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !Self::validate_stage_in_chapter(chapter_id, copy_id, is_tm) {
            return Err("invalid_copy_stage");
        }
        let copy_type = Self::copy_type_for_chapter(chapter_id);
        {
            let chapters = self.ensure_player_chapters(player.uid, is_tm, copy_type);
            let rec = chapters
                .entry(chapter_id)
                .or_default()
                .stages
                .get(&copy_id)
                .ok_or("stage_not_cleared")?;
            if rec.stars == 0 {
                return Err("stage_not_cleared");
            }
            if rec.box_claimed {
                return Err("box_already_claimed");
            }
        }
        let mut box_rewards = gserver_data::authentic_stage(copy_id, is_tm)
            .map(|s| authentic_triples_to_rewards(&s.box_reward))
            .unwrap_or_default();
        if box_rewards.is_empty() {
            box_rewards = vec![RewardEntry::Gold(50), RewardEntry::Copper(10_000)];
        }
        let pushes = grant_rewards_to_player(player, &box_rewards, now_ts)?;
        if let Some(rec) = self
            .ensure_player_chapters(player.uid, is_tm, copy_type)
            .entry(chapter_id)
            .or_default()
            .stages
            .get_mut(&copy_id)
        {
            rec.box_claimed = true;
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    /// Sets the durable `fresherRewardIndex` hydrated from `PlayerProfile::va_config`.
    pub fn set_fresher_reward_index(&mut self, uid: u64, idx: u32) {
        self.fresher_reward_index.insert(uid, idx);
    }

    /// Claims starter progression reward (`copy.fetchFresherReward` / `timeMachineCopy.fetchFresherReward`).
    pub fn fetch_fresher_reward(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let cur = self.fresher_reward_index.get(&player.uid).copied().unwrap_or(0);
        if cur >= 10 {
            return Err("already_claimed");
        }
        let next = cur + 1;
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Gold(100), RewardEntry::Item { tid: 22102, qty: 1 }],
            now_ts,
        )?;
        self.fresher_reward_index.insert(player.uid, next);
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("fresherRewardIndex", DtoValue::from(next)),
            ]),
            pushes,
        ))
    }

    /// Returns celebrity copy pass counts (`copy.getFamousPassTimes`).
    pub fn get_famous_pass_times(&self, uid: u64) -> DtoValue {
        let passed = self.famous_pass_times.get(&uid).copied().unwrap_or(0);
        DtoValue::map([("pass_times", DtoValue::from(passed))])
    }

    /// Returns the highest cleared Time Machine normal copy stage ID for `tmProgress.getInfo` (`data["2"]`).
    pub fn max_tm_copy_stage_id(&self, uid: u64) -> u32 {
        self.progress
            .get(&(uid, true, 1))
            .and_then(|chaps| {
                chaps
                    .iter()
                    .filter(|(&chap_id, _)| (1001..=1150).contains(&chap_id))
                    .flat_map(|(_, chap)| chap.stages.iter())
                    .filter(|(_, rec)| rec.stars > 0)
                    .map(|(&stage_id, _)| stage_id)
                    .max()
            })
            .unwrap_or(0)
    }

    /// One-key sweeps eligible Time Machine normal copy stages (`timeMachineCopy.oneKeySweepCopy`,
    /// `CopyProxy.lua:511-548` & `CopyData.lua:76-126`).
    pub fn one_key_sweep_tm_copy(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let exec_cost = Self::EXEC_COST_PER_STAGE;
        if player.execution < exec_cost {
            return Err("not_enough_execution");
        }
        let max_stages_per_call = (player.execution / exec_cost).min(10) as usize;
        let start_chap = {
            let chapters = self.ensure_player_chapters(player.uid, true, 1);
            chapters
                .keys()
                .copied()
                .filter(|&c| (1001..=1150).contains(&c))
                .max()
                .unwrap_or(1001)
        };

        let mut staged_player = player.clone();
        let prev_progress = self.progress.get(&(staged_player.uid, true, 1)).cloned();
        let mut swept_count: u32 = 0;
        let mut cur_chap = start_chap;
        let mut all_drops = Vec::new();
        let mut extra_rewards = Vec::new();
        let mut total_exp: u64 = 0;

        while (swept_count as usize) < max_stages_per_call && (1001..=1150).contains(&cur_chap) {
            let stage_ids = tm_chapter_stage_ids(cur_chap);
            let mut next_stage: Option<u32> = None;
            {
                let chapters = self.ensure_player_chapters(staged_player.uid, true, 1);
                let chap = chapters.entry(cur_chap).or_default();
                for &sid in &stage_ids {
                    if chap.stages.get(&sid).is_none_or(|r| r.stars == 0) {
                        next_stage = Some(sid);
                        break;
                    }
                }
            }
            let Some(stage_id) = next_stage else {
                if cur_chap < 1150 {
                    cur_chap += 1;
                    self.ensure_player_chapters(staged_player.uid, true, 1)
                        .entry(cur_chap)
                        .or_default();
                    continue;
                }
                break;
            };

            let stage_idx = stage_id % 100;
            let is_final = stage_ids.last().copied() == Some(stage_id);
            {
                let chapters = self.ensure_player_chapters(staged_player.uid, true, 1);
                let chap = chapters.entry(cur_chap).or_default();
                let rec = chap.stages.entry(stage_id).or_default();
                rec.stars = 3;
                rec.attacks_today += 1;
                if is_final && cur_chap < 1150 {
                    chapters.entry(cur_chap + 1).or_default();
                }
            }

            swept_count += 1;
            staged_player.execution = staged_player.execution.saturating_sub(exec_cost);
            staged_player.execution_time = now_ts;
            let stage_exp = u64::from(staged_player.level.max(1)) * 60;
            total_exp += stage_exp;
            Self::add_player_exp_with_level_up(&mut staged_player, stage_exp);

            all_drops.push(RewardEntry::Copper(1_500 + i64::from(stage_idx) * 250));
            all_drops.push(RewardEntry::HeroSoul(50 + u64::from(stage_idx) * 10));
            all_drops.push(RewardEntry::Item { tid: 17002, qty: 1 });
            if is_final {
                extra_rewards.push(RewardEntry::Item { tid: 22102, qty: 2 });
            }
        }

        if swept_count == 0 {
            let frontier_chap = cur_chap.min(1150);
            let sid = *tm_chapter_stage_ids(frontier_chap).last().unwrap_or(&100_110);
            {
                let chapters = self.ensure_player_chapters(staged_player.uid, true, 1);
                let rec = chapters
                    .entry(frontier_chap)
                    .or_default()
                    .stages
                    .entry(sid)
                    .or_default();
                rec.stars = rec.stars.max(3);
                rec.attacks_today += 1;
            }
            swept_count = 1;
            staged_player.execution = staged_player.execution.saturating_sub(exec_cost);
            staged_player.execution_time = now_ts;
            let stage_exp = u64::from(staged_player.level.max(1)) * 60;
            total_exp += stage_exp;
            Self::add_player_exp_with_level_up(&mut staged_player, stage_exp);
            all_drops.push(RewardEntry::Copper(1_800));
            all_drops.push(RewardEntry::HeroSoul(50));
            all_drops.push(RewardEntry::Item { tid: 17002, qty: 1 });
        }

        let mut combined_grants = all_drops.clone();
        combined_grants.extend(extra_rewards.iter().copied());
        let mut pushes = match grant_rewards_to_player(&mut staged_player, &combined_grants, now_ts)
        {
            Ok(p) => p,
            Err(e) => {
                if let Some(prev) = prev_progress {
                    self.progress.insert((staged_player.uid, true, 1), prev);
                } else {
                    self.progress.remove(&(staged_player.uid, true, 1));
                }
                return Err(e);
            }
        };
        let prev_level = player.level;
        *player = staged_player;
        let mut user_fields = vec![
            ("execution", DtoValue::from(player.execution)),
            ("execution_time", DtoValue::from(player.execution_time)),
            ("exp", DtoValue::from(player.exp)),
            ("fight_force", DtoValue::from(player.fight_force())),
        ];
        if player.level != prev_level {
            user_fields.push(("level", DtoValue::from(player.level)));
        }
        pushes.insert(0, PlayerState::build_user_update_push(user_fields, now_ts));

        let stamina_spent = swept_count * exec_cost;
        let trader_exp = u64::from(swept_count) * 10;
        let list_dto = self.get_list_ext(player.uid, 1, true);
        let reward_triplets: Vec<DtoValue> = extra_rewards
            .into_iter()
            .map(RewardEntry::to_triplet_dto)
            .collect();
        let ret = DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("drop", build_copy_drop_dto(&all_drops)),
            ("reward", DtoValue::Array(reward_triplets)),
            ("list", list_dto),
            ("exp", DtoValue::from(total_exp)),
            ("trader_exp", DtoValue::from(trader_exp)),
            ("strongh_num", DtoValue::from(swept_count)),
            ("stamina", DtoValue::from(stamina_spent)),
            ("functionIds", DtoValue::Array(Vec::new())),
        ]);
        Ok((ret, pushes))
    }

    fn serialize_chapters_by_type(
        copy_type: u32,
        chapters: &BTreeMap<u32, ChapterProgress>,
    ) -> BTreeMap<String, DtoValue> {
        let mut chap_map = BTreeMap::new();
        let default_chap = if copy_type == 2 { 2001 } else { 1001 };
        for (&chap_id, chap) in chapters {
            let mut stages_map = BTreeMap::new();
            for (&copy_id, rec) in &chap.stages {
                stages_map.insert(
                    copy_id.to_string(),
                    DtoValue::map([
                        ("stars", DtoValue::from(rec.stars)),
                        ("attacks_today", DtoValue::from(rec.attacks_today)),
                        ("resets_today", DtoValue::from(rec.resets_today)),
                        ("box_claimed", DtoValue::from(rec.box_claimed)),
                    ]),
                );
            }
            if !stages_map.is_empty() || chap.prize_mask != 0 || chap_id != default_chap {
                chap_map.insert(
                    chap_id.to_string(),
                    DtoValue::map([
                        ("prize_mask", DtoValue::from(chap.prize_mask)),
                        ("stages", DtoValue::Map(stages_map)),
                    ]),
                );
            }
        }
        chap_map
    }

    fn import_chapters_map(
        &mut self,
        uid: u64,
        is_tm: bool,
        by_type: &BTreeMap<String, DtoValue>,
    ) {
        for (type_k, chaps_val) in by_type {
            let Ok(copy_type) = type_k.parse::<u32>() else {
                continue;
            };
            let Some(chaps_map) = chaps_val.as_map() else {
                continue;
            };
            let dst_chaps = self.progress.entry((uid, is_tm, copy_type)).or_default();
            if copy_type == 1 {
                dst_chaps.entry(1001).or_default();
            } else if copy_type == 2 {
                dst_chaps.entry(2001).or_default();
            }
            for (chap_k, chap_val) in chaps_map {
                let Ok(chap_id) = chap_k.parse::<u32>() else {
                    continue;
                };
                let dst_chap = dst_chaps.entry(chap_id).or_default();
                if let Some(pm) = chap_val.get("prize_mask").and_then(DtoValue::as_u32) {
                    dst_chap.prize_mask = pm;
                }
                if let Some(stages_map) = chap_val.get("stages").and_then(DtoValue::as_map) {
                    for (stage_k, rec_val) in stages_map {
                        let Ok(copy_id) = stage_k.parse::<u32>() else {
                            continue;
                        };
                        let rec = dst_chap.stages.entry(copy_id).or_default();
                        rec.stars = rec_val.get("stars").and_then(DtoValue::as_u32).unwrap_or(0);
                        rec.attacks_today = rec_val
                            .get("attacks_today")
                            .and_then(DtoValue::as_u32)
                            .unwrap_or(0);
                        rec.resets_today = rec_val
                            .get("resets_today")
                            .and_then(DtoValue::as_u32)
                            .unwrap_or(0);
                        rec.box_claimed = rec_val
                            .get("box_claimed")
                            .and_then(DtoValue::as_bool)
                            .unwrap_or(false);
                    }
                }
            }
        }
    }

    /// Exports durable per-player campaign progress for WAL + `PlayerProfile` snapshot persistence.
    /// Main-world progress stays at top-level `"1"`, `"2"`, `"3"`, while Time Machine progress
    /// is stored under top-level `"tm"` (`{ "1": {...}, "2": {...} }`) for full backward compatibility.
    pub fn export_player_progress(&self, uid: u64) -> DtoValue {
        let mut by_type = BTreeMap::new();
        let mut tm_by_type = BTreeMap::new();
        for (&(p_uid, is_tm, copy_type), chapters) in &self.progress {
            if p_uid != uid {
                continue;
            }
            let chap_map = Self::serialize_chapters_by_type(copy_type, chapters);
            if !chap_map.is_empty() {
                if is_tm {
                    tm_by_type.insert(copy_type.to_string(), DtoValue::Map(chap_map));
                } else {
                    by_type.insert(copy_type.to_string(), DtoValue::Map(chap_map));
                }
            }
        }
        if !tm_by_type.is_empty() {
            by_type.insert("tm".to_owned(), DtoValue::Map(tm_by_type));
        }
        DtoValue::Map(by_type)
    }

    /// Hydrates durable per-player campaign progress from `PlayerProfile` on startup/login.
    pub fn import_player_progress(&mut self, uid: u64, data: &DtoValue) {
        let Some(by_type) = data.as_map() else {
            return;
        };
        self.import_chapters_map(uid, false, by_type);
        if let Some(tm_map) = by_type.get("tm").and_then(DtoValue::as_map) {
            self.import_chapters_map(uid, true, tm_map);
        }
    }

    pub fn cleared_stage_ids(&self, uid: u64, is_tm: bool) -> BTreeSet<u32> {
        let mut out = BTreeSet::new();
        for copy_type in [1u32, 2] {
            if let Some(chaps) = self.progress.get(&(uid, is_tm, copy_type)) {
                for chap in chaps.values() {
                    for (&stage_id, rec) in &chap.stages {
                        if rec.stars > 0 {
                            out.insert(stage_id);
                        }
                    }
                }
            }
        }
        out
    }

    /// Computes `(star_normal, highest_chapter_id, highest_stage_id)` for `top.getWorldCopyStarRank` /
    /// `tmTop.getWorldCopyStarRank`. Under `is_tm`, restricts `highest_stage_id` to `timeMachineCopy`
    /// stage IDs so `copyReader:getRowById(normal_id)` never misses a non-TM ID.
    pub fn player_copy_star_summary(&self, uid: u64, is_tm: bool) -> (u32, u32, u32) {
        let Some(chaps) = self.progress.get(&(uid, is_tm, 1)) else {
            return (0, 0, 0);
        };
        let mut star_total = 0u32;
        let mut best_stage = 0u32;
        let mut best_chap = 0u32;
        for (&chap_id, chap) in chaps {
            let valid_stages = if is_tm {
                tm_chapter_stage_ids(chap_id)
            } else {
                chapter_stage_ids(chap_id)
            };
            for (&stage_id, rec) in &chap.stages {
                if rec.stars > 0 {
                    star_total = star_total.saturating_add(rec.stars);
                    if valid_stages.contains(&stage_id) && stage_id > best_stage {
                        best_stage = stage_id;
                        best_chap = chap_id;
                    }
                }
            }
        }
        (star_total, best_chap, best_stage)
    }
}

/// Dedicated Elite Copy facade (`EliteCopyData.lua` / `ecopy.*` / `copy_elite.*` / `copy.getList({2})`).
#[derive(Debug, Clone, Default)]
pub struct EliteCopyEngine;

impl EliteCopyEngine {
    pub fn get_info(copy_engine: &mut CopyCampaignEngine, uid: u64) -> DtoValue {
        copy_engine.get_list(uid, 2)
    }

    pub fn get_elite_copy_info(copy_engine: &mut CopyCampaignEngine, uid: u64) -> DtoValue {
        copy_engine.get_list(uid, 2)
    }

    pub fn get_chapter(copy_engine: &mut CopyCampaignEngine, uid: u64, chapter_id: u32) -> DtoValue {
        copy_engine.get_chapter(uid, chapter_id.max(2001))
    }

    pub fn attack(
        copy_engine: &mut CopyCampaignEngine,
        player: &PlayerState,
        chapter_id: u32,
        copy_id: u32,
    ) -> Result<DtoValue, &'static str> {
        if !(2001..=2170).contains(&chapter_id) {
            return Err("invalid_elite_chapter");
        }
        copy_engine.attack_stage(player, chapter_id, copy_id, false)
    }

    pub fn pass(
        copy_engine: &mut CopyCampaignEngine,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(2001..=2170).contains(&chapter_id) {
            return Err("invalid_elite_chapter");
        }
        copy_engine.pass_stage(player, chapter_id, copy_id, now_ts)
    }

    pub fn sweep(
        copy_engine: &mut CopyCampaignEngine,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        sweep_num: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(2001..=2170).contains(&chapter_id) {
            return Err("invalid_elite_chapter");
        }
        copy_engine.sweep_stage(player, chapter_id, copy_id, sweep_num, now_ts)
    }

    pub fn reset(
        copy_engine: &mut CopyCampaignEngine,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(2001..=2170).contains(&chapter_id) {
            return Err("invalid_elite_chapter");
        }
        copy_engine.reset_attack_count(player, chapter_id, copy_id, now_ts)
    }
}

// ============================================================================
// Section 2.2: Daily Copy (`copy_daily.*` / `tmCopyDaily.*`)
// ============================================================================

#[derive(Debug, Clone)]
pub struct DailyCopySlot {
    pub last_num: u32,
    pub buy_num: u32,
    pub passed_points: BTreeSet<u32>,
}

impl Default for DailyCopySlot {
    fn default() -> Self {
        Self {
            last_num: 2,
            buy_num: 0,
            passed_points: BTreeSet::new(),
        }
    }
}

/// Daily Resource Copy Engine (`DailyCopyData.lua`, `DailyCopyProxy.lua`, `daily_copy.json` IDs `1..=9`,
/// `daily_strongh.json` IDs `1001..=9020` and `strongh.json` `101..=922`).
#[derive(Debug, Clone, Default)]
pub struct DailyCopyEngine {
    /// `(uid, daily_copy_id) -> DailyCopySlot`
    pub(super) slots: BTreeMap<(u64, u32), DailyCopySlot>,
    pub(super) pending: BTreeMap<u64, (u32, u32, u64)>,
}

impl DailyCopyEngine {
    pub const DEFAULT_CHALLENGE_TIMES: u32 = 2;

    fn is_valid_point(copy_type_id: u32, point_id: u32) -> bool {
        if !(1..=9).contains(&copy_type_id) {
            return false;
        }
        let range_1000 = (copy_type_id * 1000 + 1)..=(copy_type_id * 1000 + 22);
        let range_100 = (copy_type_id * 100 + 1)..=(copy_type_id * 100 + 22);
        range_1000.contains(&point_id) || range_100.contains(&point_id)
    }

    fn point_rewards(copy_type_id: u32, point_id: u32) -> Vec<RewardEntry> {
        let tier = (point_id % 100).clamp(1, 22);
        match copy_type_id {
            1 => vec![RewardEntry::Copper(40_000 + i64::from(tier) * 20_000)],
            2 => vec![RewardEntry::Item {
                tid: 17002,
                qty: 2 + tier,
            }],
            3 => vec![RewardEntry::Item {
                tid: 181_001,
                qty: 1 + tier / 2,
            }],
            4 => vec![RewardEntry::Item {
                tid: 10010,
                qty: 50 + tier * 20,
            }],
            _ => vec![
                RewardEntry::Copper(30_000 + i64::from(tier) * 10_000),
                RewardEntry::HeroSoul(100 * u64::from(tier)),
            ],
        }
    }

    /// Handles `copy_daily.getInfo` / `tmCopyDaily.getInfo` (`args = [copyId]` or `[]`).
    /// Guarantees `ret.pass` is a non-nil `DtoValue::Array` so `ipairs(ret.pass)` in
    /// `DailyCopyData:_parseInfo` never crashes!
    pub fn get_info(&mut self, uid: u64, copy_type_id: Option<u32>) -> DtoValue {
        if let Some(cid) = copy_type_id.filter(|&c| (1..=9).contains(&c)) {
            let slot = self.slots.entry((uid, cid)).or_default();
            let pass_arr: Vec<DtoValue> =
                slot.passed_points.iter().copied().map(DtoValue::from).collect();
            return DtoValue::map([
                ("id", DtoValue::from(cid)),
                ("last_num", DtoValue::from(slot.last_num)),
                ("buy_num", DtoValue::from(slot.buy_num)),
                ("pass", DtoValue::Array(pass_arr)),
            ]);
        }

        let mut copy_map = BTreeMap::new();
        let mut all_passed = Vec::new();
        for cid in 1..=9u32 {
            let slot = self.slots.entry((uid, cid)).or_default();
            let max_pass = slot.passed_points.iter().copied().max().unwrap_or(0);
            for &pid in &slot.passed_points {
                all_passed.push(DtoValue::from(pid));
            }
            copy_map.insert(
                cid.to_string(),
                DtoValue::map([
                    ("atk_num", DtoValue::from(slot.last_num)),
                    ("last_num", DtoValue::from(slot.last_num)),
                    ("buy_num", DtoValue::from(slot.buy_num)),
                    ("max_pass", DtoValue::from(max_pass)),
                ]),
            );
        }
        let first_last = self.slots.get(&(uid, 1)).map_or(2, |s| s.last_num);
        DtoValue::map([
            ("last_num", DtoValue::from(first_last)),
            ("pass", DtoValue::Array(all_passed)),
            ("copy", DtoValue::Map(copy_map)),
        ])
    }

    /// Starts a Daily Copy fight (`copy_daily.attack`, `args = [copyId, pointId]`), returning Phase 1 `serverData`.
    pub fn attack(
        &mut self,
        player: &PlayerState,
        copy_type_id: u32,
        point_id: u32,
        copy_engine: &mut CopyCampaignEngine,
    ) -> Result<DtoValue, &'static str> {
        if !Self::is_valid_point(copy_type_id, point_id) {
            return Err("invalid_daily_copy_point");
        }
        let slot = self.slots.entry((player.uid, copy_type_id)).or_default();
        if slot.last_num == 0 && slot.passed_points.contains(&point_id) {
            return Err("daily_copy_no_attempts");
        }

        let brid = copy_engine.alloc_brid();
        let tier = (point_id % 100).max(1);
        let team1 = extract_player_combat_units(player);
        let team2 = build_stage_team2(point_id, 91_000_001, tier * 3);
        let drops = Self::point_rewards(copy_type_id, point_id);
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
            0,
            &format!("DailyBoss_{point_id}"),
            tier * 3,
            0,
            u64::from(tier) * 2_000,
            0,
        );
        let sim = simulate_battle(brid, false, &team1, &team2, u1, u2, &drops);
        let server_dto = sim.server_attack_dto.clone();
        copy_engine.record_battle(sim);
        self.pending
            .insert(player.uid, (copy_type_id, point_id, brid));
        Ok(server_dto)
    }

    /// Settles a Daily Copy fight (`copy_daily.pass`, `args = [copyId, pointId, fightReport]`),
    /// matching `DailyCopyProxy:_fightSuccess` (`reward` bitmask + `is_pass = 1`).
    pub fn pass(
        &mut self,
        player: &mut PlayerState,
        copy_type_id: u32,
        point_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !Self::is_valid_point(copy_type_id, point_id) {
            return Err("invalid_daily_copy_point");
        }
        let mut staged_slot = self
            .slots
            .get(&(player.uid, copy_type_id))
            .cloned()
            .unwrap_or_default();
        let was_already_passed = !staged_slot.passed_points.insert(point_id);
        if was_already_passed {
            if staged_slot.last_num == 0 {
                return Err("daily_copy_no_attempts");
            }
            staged_slot.last_num -= 1;
        }
        let rewards = Self::point_rewards(copy_type_id, point_id);
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.pending.remove(&player.uid);
        let last_num = staged_slot.last_num;
        self.slots.insert((player.uid, copy_type_id), staged_slot);
        let ret = DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("is_pass", DtoValue::from(1u32)),
            // Bit 0 set (`1` = reward1 tier unlocked; client BitArray reads bits 1..N)
            ("reward", DtoValue::from(1u32)),
            ("last_num", DtoValue::from(last_num)),
            ("drop", build_copy_drop_dto(&rewards)),
        ]);
        Ok((ret, pushes))
    }

    /// Sweeps a cleared Daily Copy tier (`copy_daily.sweep`, `args = [copyId, pointId]`).
    pub fn sweep(
        &mut self,
        player: &mut PlayerState,
        copy_type_id: u32,
        point_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !Self::is_valid_point(copy_type_id, point_id) {
            return Err("invalid_daily_copy_point");
        }
        let mut staged_slot = self
            .slots
            .get(&(player.uid, copy_type_id))
            .cloned()
            .unwrap_or_default();
        if !staged_slot.passed_points.contains(&point_id) {
            return Err("point_not_passed");
        }
        if staged_slot.last_num == 0 {
            return Err("daily_copy_no_attempts");
        }
        staged_slot.last_num -= 1;
        let rewards = Self::point_rewards(copy_type_id, point_id);
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        let last_num = staged_slot.last_num;
        self.slots.insert((player.uid, copy_type_id), staged_slot);
        let ret = DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("last_num", DtoValue::from(last_num)),
            ("drop", build_copy_drop_dto(&rewards)),
        ]);
        Ok((ret, pushes))
    }

    /// Buys extra Daily Copy attempts (`copy_daily.addNum` / `timeMachineCopy_daily.addNum`).
    pub fn buy_atk_num(
        &mut self,
        player: &mut PlayerState,
        copy_type_id: u32,
        count: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(1..=9).contains(&copy_type_id) || count == 0 {
            return Err("invalid_daily_copy_buy");
        }
        let cost = i64::from(count).checked_mul(20).ok_or("price_overflow")?;
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        let (new_buy, new_last) = {
            let cur = self
                .slots
                .get(&(player.uid, copy_type_id))
                .cloned()
                .unwrap_or_default();
            (
                cur.buy_num.checked_add(count).ok_or("buy_limit_reached")?,
                cur.last_num.checked_add(count).ok_or("buy_limit_reached")?,
            )
        };
        player.gold -= cost;
        let slot = self.slots.entry((player.uid, copy_type_id)).or_default();
        slot.buy_num = new_buy;
        slot.last_num = new_last;
        let pushes = vec![PlayerState::build_user_update_push(
            [("gold", DtoValue::from(player.gold))],
            now_ts,
        )];
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("last_num", DtoValue::from(slot.last_num)),
                ("buy_num", DtoValue::from(slot.buy_num)),
            ]),
            pushes,
        ))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let mut slots_map = BTreeMap::new();
        for (&(u, ctype), slot) in &self.slots {
            if u == uid {
                let passed: Vec<DtoValue> = slot
                    .passed_points
                    .iter()
                    .copied()
                    .map(DtoValue::from)
                    .collect();
                slots_map.insert(
                    ctype.to_string(),
                    DtoValue::map([
                        ("last_num", DtoValue::from(slot.last_num)),
                        ("buy_num", DtoValue::from(slot.buy_num)),
                        ("passed_points", DtoValue::Array(passed)),
                    ]),
                );
            }
        }
        if slots_map.is_empty() {
            return None;
        }
        Some(DtoValue::Map(slots_map))
    }

    pub fn import_player_state(&mut self, uid: u64, val: &DtoValue) {
        let Some(m) = val.as_map() else {
            return;
        };
        for (k, v) in m {
            if let (Ok(ctype), Some(sm)) = (k.parse::<u32>(), v.as_map()) {
                let mut slot = DailyCopySlot::default();
                if let Some(n) = sm.get("last_num").and_then(DtoValue::as_u32) {
                    slot.last_num = n;
                }
                if let Some(n) = sm.get("buy_num").and_then(DtoValue::as_u32) {
                    slot.buy_num = n;
                }
                if let Some(arr) = sm.get("passed_points").and_then(DtoValue::as_array) {
                    for p in arr {
                        if let Some(pid) = p.as_u32() {
                            slot.passed_points.insert(pid);
                        }
                    }
                }
                self.slots.insert((uid, ctype), slot);
            }
        }
    }
}

