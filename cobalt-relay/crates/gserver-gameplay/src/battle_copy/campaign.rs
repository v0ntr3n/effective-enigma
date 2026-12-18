use std::collections::{BTreeMap, BTreeSet};

use super::*;
use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::PlayerState;
use crate::protocol::{DtoValue, PushPacket};

pub fn chapter_stage_ids(chapter_id: u32) -> Vec<u32> {
    match chapter_id {
        1000 => vec![100_001],
        1001 => vec![100_101, 100_102, 100_103, 100_105, 100_106],
        1002 => (1..=6).map(|i| 100_200 + i).collect(),
        1003 => (1..=8).map(|i| 100_300 + i).collect(),
        1111 => (1..=30).map(|i| 111_100 + i).collect(),
        1004..=1204 => (1..=10).map(|i| chapter_id * 100 + i).collect(),
        2001 | 2002 => (1..=3).map(|i| chapter_id * 100 + i).collect(),
        2003..=2170 => (1..=4).map(|i| chapter_id * 100 + i).collect(),
        _ => Vec::new(),
    }
}

pub fn tm_chapter_stage_ids(chapter_id: u32) -> Vec<u32> {
    match chapter_id {
        1001..=1150 => (1..=10).map(|i| chapter_id * 100 + i).collect(),
        _ => chapter_stage_ids(chapter_id),
    }
}

const fn is_stage_in_main_chapter(chapter_id: u32, copy_id: u32) -> bool {
    if chapter_id < 1000 || copy_id < 100_000 || copy_id / 100 != chapter_id {
        return false;
    }
    let idx = copy_id % 100;
    match chapter_id {
        1000 => idx == 1,
        1001 => matches!(idx, 1 | 2 | 3 | 5 | 6),
        1002 => idx >= 1 && idx <= 6,
        1003 => idx >= 1 && idx <= 8,
        1111 => idx >= 1 && idx <= 30,
        1004..=1204 => idx >= 1 && idx <= 10,
        2001 | 2002 => idx >= 1 && idx <= 3,
        2003..=2170 => idx >= 1 && idx <= 4,
        _ => false,
    }
}

const fn is_stage_in_chapter_for_mode(chapter_id: u32, copy_id: u32, is_tm: bool) -> bool {
    if is_tm && chapter_id >= 1001 && chapter_id <= 1150 {
        if copy_id / 100 != chapter_id {
            return false;
        }
        let idx = copy_id % 100;
        if chapter_id == 1111 {
            (idx >= 21 && idx <= 30) || (idx >= 1 && idx <= 10)
        } else {
            idx >= 1 && idx <= 10
        }
    } else {
        is_stage_in_main_chapter(chapter_id, copy_id)
    }
}

const fn chapter_has_stages(chapter_id: u32, is_tm: bool) -> bool {
    if is_tm && chapter_id >= 1001 && chapter_id <= 1150 {
        true
    } else {
        matches!(chapter_id, 1000..=1204 | 2001..=2170)
    }
}

pub(super) const fn last_stage_for_chapter(chapter_id: u32, is_tm: bool) -> Option<u32> {
    if is_tm && chapter_id >= 1001 && chapter_id <= 1150 {
        return Some(if chapter_id == 1111 {
            111_130
        } else {
            chapter_id * 100 + 10
        });
    }
    match chapter_id {
        1000 => Some(100_001),
        1001 => Some(100_106),
        1002 => Some(100_206),
        1003 => Some(100_308),
        1111 => Some(111_130),
        1004..=1204 => Some(chapter_id * 100 + 10),
        2001 | 2002 => Some(chapter_id * 100 + 3),
        2003..=2170 => Some(chapter_id * 100 + 4),
        _ => None,
    }
}

const fn prev_stage_in_chapter(chapter_id: u32, copy_id: u32, is_tm: bool) -> Option<u32> {
    let idx = copy_id % 100;
    if is_tm && chapter_id >= 1001 && chapter_id <= 1150 {
        if chapter_id == 1111 {
            return if idx > 21 || (idx >= 2 && idx <= 10) {
                Some(copy_id - 1)
            } else {
                None
            };
        }
        return if idx > 1 { Some(copy_id - 1) } else { None };
    }
    if chapter_id == 1001 {
        return match idx {
            1 => None,
            2 => Some(100_101),
            3 => Some(100_102),
            5 => Some(100_103),
            6 => Some(100_105),
            _ => None,
        };
    }
    if idx > 1 {
        Some(copy_id - 1)
    } else {
        None
    }
}

pub fn next_open_chapter_id(chapter_id: u32) -> Option<u32> {
    match chapter_id {
        1000..=1203 | 2001..=2169 => Some(chapter_id + 1),
        _ => None,
    }
}

pub fn chapter_star_thresholds_for_mode(chapter_id: u32, is_tm: bool) -> &'static [u32] {
    if is_tm && (1001..=1150).contains(&chapter_id) {
        return &[10, 20, 30];
    }
    chapter_star_thresholds(chapter_id)
}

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

fn calc_star_status(chapter_id: u32, stars: u32) -> u32 {
    if chapter_id < 2001 || stars == 0 {
        0
    } else if stars >= 3 {
        7
    } else if stars == 2 {
        3
    } else {
        1
    }
}

fn build_exec_exp_push(player: &PlayerState, prev_level: u32, now_ts: u64) -> PushPacket {
    let mut fields = Vec::with_capacity(5);
    fields.extend_from_slice(&[
        ("execution", DtoValue::from(player.execution)),
        ("execution_time", DtoValue::from(player.execution_time)),
        ("exp", DtoValue::from(player.exp)),
        ("fight_force", DtoValue::from(player.fight_force())),
    ]);
    if player.level != prev_level {
        fields.push(("level", DtoValue::from(player.level)));
    }
    PlayerState::build_user_update_push(fields, now_ts)
}

#[derive(Debug, Clone, Default)]
pub struct StageRecord {
    pub stars: u32,
    pub star_mask: u32,
    pub attacks_today: u32,
    pub resets_today: u32,
    pub box_claimed: bool,
}

#[derive(Debug, Clone, Default)]
pub struct ChapterProgress {
    pub stages: BTreeMap<u32, StageRecord>,
    pub prize_mask: u32,
    pub first_pass_claimed: bool,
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

#[derive(Debug, Clone)]
pub struct CopyCampaignEngine {
    pub(super) next_brid: u64,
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
    pub const MAX_BATTLE_RECORDS: usize = 512;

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
        self.next_brid = self.next_brid.saturating_add(1);
        id
    }

    pub fn record_battle(&mut self, sim: SimulatedBattle) {
        if sim.brid >= self.next_brid {
            self.next_brid = sim.brid.saturating_add(1);
        }
        while self.battle_records.len() >= Self::MAX_BATTLE_RECORDS {
            let _ = self.battle_records.pop_first();
        }
        self.battle_records.insert(sim.brid, sim);
    }

    pub fn get_record_blob(&self, brid: u64) -> Option<Vec<u8>> {
        self.battle_records
            .get(&brid)
            .or_else(|| {
                self.pending_battles
                    .values()
                    .find_map(|p| (p.brid == brid).then_some(&p.sim))
            })
            .map(SimulatedBattle::to_amf3_report_bytes)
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

    pub fn max_daily_attacks_for_stage(chapter_id: u32, copy_id: u32, is_tm: bool) -> u32 {
        gserver_data::strongh_daily_limit(copy_id, is_tm)
            .filter(|&lim| lim > 0)
            .unwrap_or_else(|| {
                if Self::copy_type_for_chapter(chapter_id) == 2 {
                    Self::MAX_ELITE_DAILY_ATTACKS
                } else {
                    Self::MAX_DAILY_ATTACKS
                }
            })
    }

    pub fn exec_cost_for_stage(chapter_id: u32, copy_id: u32, is_tm: bool) -> u32 {
        gserver_data::authentic_stage(copy_id, is_tm)
            .map(|s| s.stamina_cost)
            .filter(|&c| c > 0)
            .unwrap_or_else(|| {
                if Self::copy_type_for_chapter(chapter_id) == 2 {
                    Self::ELITE_EXEC_COST_PER_STAGE
                } else {
                    Self::EXEC_COST_PER_STAGE
                }
            })
    }

    pub(super) fn ensure_player_chapters(
        &mut self,
        uid: u64,
        is_tm: bool,
        copy_type: u32,
    ) -> &mut BTreeMap<u32, ChapterProgress> {
        let chapters = self.progress.entry((uid, is_tm, copy_type)).or_default();
        if copy_type == 1 {
            chapters.entry(1001).or_default();
        } else if copy_type == 2 {
            chapters.entry(2001).or_default();
        }
        chapters
    }

    pub fn get_list(&mut self, uid: u64, copy_type: u32) -> DtoValue {
        self.get_list_ext(uid, copy_type, false)
    }

    pub fn get_list_ext(&mut self, uid: u64, copy_type: u32, is_tm: bool) -> DtoValue {
        let fresher_idx = self.fresher_reward_index.get(&uid).copied().unwrap_or(0);
        let chapters = self.ensure_player_chapters(uid, is_tm, copy_type);
        let mut copy_data = BTreeMap::new();
        for (&chap_id, chap) in chapters.iter() {
            let (mut total_star, mut passed_count, mut box_num) = (0u32, 0u32, 0u32);
            for s in chap.stages.values() {
                total_star += s.stars;
                if s.stars > 0 {
                    passed_count += 1;
                }
                if s.box_claimed {
                    box_num += 1;
                }
            }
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

    pub fn get_chapter(&mut self, uid: u64, chapter_id: u32) -> DtoValue {
        self.get_chapter_ext(uid, chapter_id, false)
    }

    pub fn get_chapter_ext(&mut self, uid: u64, chapter_id: u32, is_tm: bool) -> DtoValue {
        let copy_type = Self::copy_type_for_chapter(chapter_id);
        let chap_opt = self
            .ensure_player_chapters(uid, is_tm, copy_type)
            .get(&chapter_id);
        let mut total_score = 0u32;
        let prize_mask = chap_opt.map_or(0, |c| c.prize_mask);
        let mut strongholds = BTreeMap::new();
        let mut va_copy = BTreeMap::new();

        if let Some(chap) = chap_opt {
            for (&copy_id, rec) in &chap.stages {
                total_score += rec.stars;
                let daily_cap = Self::max_daily_attacks_for_stage(chapter_id, copy_id, is_tm);
                let less_num =
                    ((rec.resets_today + 1) * daily_cap).saturating_sub(rec.attacks_today);
                let key = copy_id.to_string();
                strongholds.insert(
                    key.clone(),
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
                                1
                            } else {
                                0
                            }),
                        ),
                    ]),
                );
                va_copy.insert(
                    key,
                    DtoValue::map([
                        ("reset", DtoValue::from(rec.resets_today)),
                        ("normal_star", DtoValue::from(rec.stars)),
                        (
                            "star_status",
                            DtoValue::from(if chapter_id >= 2001 {
                                if rec.star_mask > 0 {
                                    rec.star_mask
                                } else {
                                    calc_star_status(chapter_id, rec.stars)
                                }
                            } else {
                                0
                            }),
                        ),
                        ("pass", DtoValue::from(rec.attacks_today)),
                        ("box_reward", DtoValue::from(u32::from(rec.box_claimed))),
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
        is_stage_in_main_chapter(chapter_id, copy_id)
            || (allow_tm && is_stage_in_chapter_for_mode(chapter_id, copy_id, true))
    }

    fn validate_stage_unlocked(
        &mut self,
        uid: u64,
        chapter_id: u32,
        copy_id: u32,
        is_tutorial: bool,
        is_tm: bool,
    ) -> Result<(), &'static str> {
        if !Self::validate_stage_in_chapter(chapter_id, copy_id, is_tm) {
            return Err("invalid_copy_stage");
        }
        if is_tutorial || chapter_id == 1000 {
            return Ok(());
        }
        if !is_stage_in_chapter_for_mode(chapter_id, copy_id, is_tm) {
            return Err("invalid_copy_stage");
        }
        let copy_type = Self::copy_type_for_chapter(chapter_id);
        let chapters = self.ensure_player_chapters(uid, is_tm, copy_type);
        if chapters
            .get(&chapter_id)
            .and_then(|c| c.stages.get(&copy_id))
            .is_some_and(|r| r.stars > 0)
        {
            return Ok(());
        }
        let is_start =
            (copy_type == 1 && chapter_id == 1001) || (copy_type == 2 && chapter_id == 2001);
        if !is_start {
            let prev_chapter = chapter_id.saturating_sub(1);
            let prev_ok = last_stage_for_chapter(prev_chapter, is_tm).is_some_and(|last| {
                chapters
                    .get(&prev_chapter)
                    .and_then(|c| c.stages.get(&last))
                    .is_some_and(|r| r.stars > 0)
            });
            if !prev_ok {
                return Err("chapter_locked");
            }
        }
        if let Some(prev_stage) = prev_stage_in_chapter(chapter_id, copy_id, is_tm) {
            if chapters
                .get(&chapter_id)
                .and_then(|c| c.stages.get(&prev_stage))
                .is_none_or(|r| r.stars == 0)
            {
                return Err("stage_locked");
            }
        }
        Ok(())
    }

    fn check_exec_and_daily_cap(
        &self,
        player: &PlayerState,
        chapter_id: u32,
        copy_id: u32,
        is_tm: bool,
    ) -> Result<(u32, u32), &'static str> {
        let copy_type = Self::copy_type_for_chapter(chapter_id);
        let exec_cost = Self::exec_cost_for_stage(chapter_id, copy_id, is_tm);
        if player.execution < exec_cost {
            return Err("not_enough_execution");
        }
        let daily_cap = Self::max_daily_attacks_for_stage(chapter_id, copy_id, is_tm);
        let (attacks, resets) = self
            .progress
            .get(&(player.uid, is_tm, copy_type))
            .and_then(|chaps| chaps.get(&chapter_id))
            .and_then(|chap| chap.stages.get(&copy_id))
            .map_or((0, 0), |rec| (rec.attacks_today, rec.resets_today));
        if attacks >= resets.saturating_add(1).saturating_mul(daily_cap) {
            return Err("attack_limit_reached");
        }
        Ok((copy_type, exec_cost))
    }

    pub fn attack_stage(
        &mut self,
        player: &PlayerState,
        chapter_id: u32,
        copy_id: u32,
        is_tutorial: bool,
    ) -> Result<DtoValue, &'static str> {
        self.attack_stage_ext(player, chapter_id, copy_id, is_tutorial, false)
    }

    pub fn attack_tm_stage(
        &mut self,
        player: &PlayerState,
        chapter_id: u32,
        copy_id: u32,
    ) -> Result<DtoValue, &'static str> {
        self.attack_stage_ext(player, chapter_id, copy_id, false, true)
    }

    pub fn attack_custom_stage(
        &mut self,
        player: &PlayerState,
        copy_id: u32,
        monster_lv: u32,
    ) -> DtoValue {
        let brid = self.alloc_brid();
        let mlv = monster_lv.max(1);
        let (team1, my_fc) = extract_player_combat_units_with_fc(player);
        let team2 = build_stage_team2_ext(copy_id, false, 95_000_001, mlv);
        let drops = build_authentic_stage_drops(copy_id, false, player.level, brid);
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
            0,
            &format!("LegendBoss_{copy_id}"),
            mlv,
            0,
            u64::from(mlv) * 1_500,
            0,
        );
        let mut sim = simulate_battle_with_extra(
            brid,
            false,
            &team1,
            &team2,
            u1,
            u2,
            &drops,
            build_stage_extra_monsters(copy_id, &team1, mlv),
        );
        let report_bytes = sim.to_amf3_report_bytes();
        let mut attack_dto = std::mem::replace(&mut sim.server_attack_dto, DtoValue::Null);
        if let DtoValue::Map(ref mut m) = attack_dto {
            m.insert("ret".to_owned(), DtoValue::from("ok"));
            m.insert("appraisal".to_owned(), DtoValue::from(sim.appraisal));
            m.insert("fightRet".to_owned(), DtoValue::Bytes(report_bytes));
        }
        let telemetry = sim.telemetry;
        self.battle_records.insert(brid, sim);
        let _ = telemetry;
        attack_dto
    }

    pub fn attack_custom_stage_with_telemetry(
        &mut self,
        player: &PlayerState,
        copy_id: u32,
        monster_lv: u32,
    ) -> (DtoValue, BattleStarTelemetry) {
        let dto = self.attack_custom_stage(player, copy_id, monster_lv);
        let telemetry = self
            .battle_records
            .values()
            .next_back()
            .map(|b| b.telemetry)
            .unwrap_or_default();
        (dto, telemetry)
    }

    fn attack_stage_ext(
        &mut self,
        player: &PlayerState,
        chapter_id: u32,
        copy_id: u32,
        is_tutorial: bool,
        is_tm: bool,
    ) -> Result<DtoValue, &'static str> {
        self.validate_stage_unlocked(player.uid, chapter_id, copy_id, is_tutorial, is_tm)?;
        if !is_tutorial {
            self.check_exec_and_daily_cap(player, chapter_id, copy_id, is_tm)?;
        }
        let copy_type = Self::copy_type_for_chapter(chapter_id);
        let brid = self.alloc_brid();
        let base_chap = if copy_type == 2 { 2001 } else { 1001 };
        let monster_lv = if is_tutorial {
            1
        } else {
            ((chapter_id.saturating_sub(base_chap)) * 5 + (copy_id % 100).max(1)).max(1)
        };

        let (team1, my_fc) = extract_player_combat_units_with_fc(player);
        let team2 = build_stage_team2_ext(copy_id, is_tm, 90_000_001, monster_lv);
        let drops = build_authentic_stage_drops(copy_id, is_tm, player.level, brid);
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
            0,
            &format!("StageBoss_{copy_id}"),
            monster_lv,
            0,
            u64::from(monster_lv) * 1_500,
            0,
        );
        let mut sim = simulate_battle_with_extra(
            brid,
            false,
            &team1,
            &team2,
            u1,
            u2,
            &drops,
            build_stage_extra_monsters(copy_id, &team1, monster_lv),
        );

        let report_bytes = sim.to_amf3_report_bytes();
        let mut attack_dto = std::mem::replace(&mut sim.server_attack_dto, DtoValue::Null);
        if let DtoValue::Map(ref mut m) = attack_dto {
            m.insert("ret".to_owned(), DtoValue::from("ok"));
            m.insert("appraisal".to_owned(), DtoValue::from(sim.appraisal));
            m.insert("fightRet".to_owned(), DtoValue::Bytes(report_bytes));
        }
        if let Some(prev_pending) = self.pending_battles.insert(
            (player.uid, is_tm),
            PendingStageBattle {
                brid,
                is_tm,
                chapter_id,
                copy_id,
                sim,
                drops,
            },
        ) {
            self.battle_records
                .insert(prev_pending.brid, prev_pending.sim);
        }
        Ok(attack_dto)
    }

    pub fn pass_stage(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.pass_stage_ext(player, chapter_id, copy_id, now_ts, false, None)
    }

    pub fn pass_stage_with_report(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
        client_report: Option<&[u8]>,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.pass_stage_ext(player, chapter_id, copy_id, now_ts, false, client_report)
    }

    pub fn pass_tm_stage(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.pass_stage_ext(player, chapter_id, copy_id, now_ts, true, None)
    }

    pub fn pass_tm_stage_with_report(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
        client_report: Option<&[u8]>,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.pass_stage_ext(player, chapter_id, copy_id, now_ts, true, client_report)
    }

    fn pass_stage_ext(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
        is_tm: bool,
        client_report: Option<&[u8]>,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.validate_stage_unlocked(player.uid, chapter_id, copy_id, false, is_tm)?;
        let (copy_type, exec_cost) =
            self.check_exec_and_daily_cap(player, chapter_id, copy_id, is_tm)?;
        let pending = match self.pending_battles.remove(&(player.uid, is_tm)) {
            Some(p) if p.chapter_id == chapter_id && p.copy_id == copy_id && p.is_tm == is_tm => p,
            other_opt => {
                if let Some(old_p) = other_opt {
                    self.battle_records.insert(old_p.brid, old_p.sim);
                }
                let _ = self.attack_stage_ext(player, chapter_id, copy_id, false, is_tm)?;
                self.pending_battles
                    .remove(&(player.uid, is_tm))
                    .ok_or("no_active_battle")?
            }
        };
        let telemetry = client_report
            .and_then(parse_client_fight_report_telemetry)
            .unwrap_or(pending.sim.telemetry);
        if !telemetry.is_win {
            self.battle_records.insert(pending.brid, pending.sim);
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

        let mut pushes = match grant_rewards_to_player(player, &pending.drops, now_ts) {
            Ok(p) => p,
            Err(e) => {
                self.pending_battles.insert((player.uid, is_tm), pending);
                return Err(e);
            }
        };

        let prev_level = player.level;
        player.execution = player.execution.saturating_sub(exec_cost);
        player.execution_time = now_ts;
        let exp_gain = Self::stage_exp_gain(copy_id, is_tm, prev_level);
        Self::add_player_exp_with_level_up(player, exp_gain);

        let (eval_mask, eval_stars) = evaluate_stage_stars(copy_id, &telemetry);
        let new_stars = eval_stars.max(1);
        let new_star_status = if chapter_id >= 2001 {
            eval_mask.max(1)
        } else {
            0
        };
        let is_final_stage = last_stage_for_chapter(chapter_id, is_tm) == Some(copy_id);
        let mut unlocked_chapters = Vec::new();
        let (chap_score, persisted_star_status, award_first_pass) = {
            let chapters = self.ensure_player_chapters(player.uid, is_tm, copy_type);
            let chap = chapters.entry(chapter_id).or_default();
            let rec = chap.stages.entry(copy_id).or_default();
            if chapter_id >= 2001 {
                if rec.star_mask == 0 && rec.stars > 0 {
                    rec.star_mask = calc_star_status(chapter_id, rec.stars);
                }
                rec.star_mask |= new_star_status;
                rec.stars = rec.star_mask.count_ones();
            } else {
                rec.stars = rec.stars.max(new_stars);
            }
            let persisted_mask = if chapter_id >= 2001 { rec.star_mask } else { 0 };
            rec.attacks_today += 1;
            let total_score: u32 = chap.stages.values().map(|s| s.stars).sum();
            let should_fp = copy_type == 1 && is_final_stage && !chap.first_pass_claimed;
            if is_final_stage {
                if let Some(next_chap) =
                    next_open_chapter_id(chapter_id).filter(|nc| !chapters.contains_key(nc))
                {
                    chapters.entry(next_chap).or_default();
                    unlocked_chapters.push(DtoValue::from(next_chap));
                }
            }
            (total_score, persisted_mask, should_fp)
        };
        let star_fragment = if award_first_pass {
            self.claim_chapter_first_pass(
                player,
                chapter_id,
                copy_type,
                is_tm,
                now_ts,
                &mut pushes,
            )?
        } else {
            BTreeMap::new()
        };

        if !is_tm
            && copy_type == 1
            && is_final_stage
            && player.level >= 26
            && (1001..=1170).contains(&chapter_id)
        {
            let elite_chap = chapter_id + 1000;
            let elite_chaps = self.ensure_player_chapters(player.uid, false, 2);
            if elite_chap == 2001
                || last_stage_for_chapter(elite_chap - 1, false)
                    .and_then(|s| {
                        elite_chaps
                            .get(&(elite_chap - 1))
                            .and_then(|prev| prev.stages.get(&s))
                    })
                    .is_some_and(|r| r.stars > 0)
            {
                elite_chaps.entry(elite_chap).or_default();
            }
        }

        let brid = pending.brid;
        let drop_dto = build_copy_drop_dto(&pending.drops);
        self.battle_records.insert(brid, pending.sim);
        pushes.insert(0, build_exec_exp_push(player, prev_level, now_ts));

        let ret = DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("battle_result", DtoValue::from(1u32)),
            ("brid", DtoValue::from(brid)),
            ("star", DtoValue::from(new_stars)),
            ("score", DtoValue::from(chap_score)),
            ("star_status", DtoValue::from(persisted_star_status)),
            ("exp", DtoValue::from(exp_gain)),
            ("drop", drop_dto.clone()),
            ("reward", drop_dto),
            ("new_copy_or_base", DtoValue::Array(unlocked_chapters)),
            ("star_fragment", DtoValue::Map(star_fragment)),
        ]);
        Ok((ret, pushes))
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
        if let Some(p) = self.pending_battles.remove(&(uid, is_tm)) {
            self.battle_records.insert(p.brid, p.sim);
        }
        Ok(DtoValue::map([("ret", DtoValue::from("ok"))]))
    }

    fn stage_exp_gain(copy_id: u32, is_tm: bool, player_level: u32) -> u64 {
        let base = gserver_data::authentic_stage(copy_id, is_tm)
            .map_or(20, |s| u64::from(s.exp_lv.max(20)));
        if is_tm {
            // `timeMachine_copy.db::timeMachine_strongh.normal_player_reward` is a flat per-stage EXP
            // (see `tm_copy.lua`: `a._expLbl:setText(a._copyDto["exp_1_hero"])`).
            base
        } else {
            // `copy.db::strongh.normal_player_reward` is a per-level multiplier (`20 * player.level`,
            // see `mod_copy_01.lua` / `mod_copy_02.lua`).
            u64::from(player_level.max(1)).saturating_mul(base)
        }
    }

    fn add_player_exp_with_level_up(player: &mut PlayerState, exp_gain: u64) {
        crate::mail_types::add_player_exp_with_level_up(player, exp_gain);
    }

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
        self.sweep_stage_with_opts(player, chapter_id, copy_id, sweep_num, now_ts, is_tm, false)
    }

    pub fn sweep_stage_with_opts(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        sweep_num: u32,
        now_ts: u64,
        is_tm: bool,
        ignore_daily_cap: bool,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !Self::validate_stage_in_chapter(chapter_id, copy_id, is_tm) {
            return Err("invalid_copy_stage");
        }
        let copy_type = Self::copy_type_for_chapter(chapter_id);
        let exec_cost = Self::exec_cost_for_stage(chapter_id, copy_id, is_tm);
        let daily_cap = Self::max_daily_attacks_for_stage(chapter_id, copy_id, is_tm);
        let max_n = if ignore_daily_cap {
            daily_cap.max(10_000)
        } else {
            daily_cap.max(1)
        };
        let n = sweep_num.clamp(1, max_n);
        let needed_exec = exec_cost.checked_mul(n).ok_or("not_enough_execution")?;
        if player.execution < needed_exec {
            return Err("not_enough_execution");
        }
        {
            let rec = self
                .ensure_player_chapters(player.uid, is_tm, copy_type)
                .get(&chapter_id)
                .and_then(|c| c.stages.get(&copy_id))
                .ok_or("stage_not_cleared")?;
            if rec.stars < 3 {
                return Err("requires_3_stars");
            }
            if !ignore_daily_cap
                && rec.attacks_today.saturating_add(n)
                    > rec.resets_today.saturating_add(1).saturating_mul(daily_cap)
            {
                return Err("attack_limit_reached");
            }
        }

        let mut all_rewards = Vec::with_capacity(n as usize * 4);
        let mut round_drops = Vec::with_capacity(n as usize);
        for idx in 0..n {
            let drop = build_authentic_stage_drops(
                copy_id,
                is_tm,
                player.level,
                now_ts
                    .wrapping_add(u64::from(copy_id))
                    .wrapping_add(u64::from(idx)),
            );
            all_rewards.extend_from_slice(&drop);
            round_drops.push(drop);
        }
        let mut pushes = grant_rewards_to_player(player, &all_rewards, now_ts)?;

        let prev_level = player.level;
        player.execution -= needed_exec;
        player.execution_time = now_ts;
        let sweep_rounds = if n > 50 {
            let mut total_exp = 0u64;
            for _ in 0..n {
                let exp_per_round = Self::stage_exp_gain(copy_id, is_tm, player.level);
                Self::add_player_exp_with_level_up(player, exp_per_round);
                total_exp = total_exp.saturating_add(exp_per_round);
            }
            let mut drop_map = match build_copy_drop_dto(&all_rewards) {
                DtoValue::Map(m) => m,
                _ => BTreeMap::new(),
            };
            drop_map.insert("exp".to_owned(), DtoValue::from(total_exp));
            drop_map.insert("extra".to_owned(), DtoValue::Map(BTreeMap::new()));
            vec![DtoValue::Map(drop_map)]
        } else {
            let mut rounds = Vec::with_capacity(n as usize);
            for round_drop in round_drops {
                let exp_per_round = Self::stage_exp_gain(copy_id, is_tm, player.level);
                Self::add_player_exp_with_level_up(player, exp_per_round);
                let mut drop_map = match build_copy_drop_dto(&round_drop) {
                    DtoValue::Map(m) => m,
                    _ => BTreeMap::new(),
                };
                drop_map.insert("exp".to_owned(), DtoValue::from(exp_per_round));
                drop_map.insert("extra".to_owned(), DtoValue::Map(BTreeMap::new()));
                rounds.push(DtoValue::Map(drop_map));
            }
            rounds
        };
        if let Some(rec) = self
            .ensure_player_chapters(player.uid, is_tm, copy_type)
            .entry(chapter_id)
            .or_default()
            .stages
            .get_mut(&copy_id)
        {
            rec.attacks_today += n;
        }
        pushes.insert(0, build_exec_exp_push(player, prev_level, now_ts));
        Ok((DtoValue::Array(sweep_rounds), pushes))
    }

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
            1 => 50,
            _ => 100,
        };
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        player.gold -= cost;
        let rec = self
            .ensure_player_chapters(player.uid, is_tm, copy_type)
            .entry(chapter_id)
            .or_default()
            .stages
            .entry(copy_id)
            .or_default();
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

    pub fn fetch_chapter_prize(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        box_idx: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.fetch_chapter_prize_ext(player, chapter_id, box_idx, now_ts, false)
    }

    pub fn fetch_chapter_prize_ext(
        &mut self,
        player: &mut PlayerState,
        chapter_id: u32,
        box_idx: u32,
        now_ts: u64,
        is_tm: bool,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !chapter_has_stages(chapter_id, is_tm) {
            return Err("invalid_copy_stage");
        }
        let &req_stars = chapter_star_thresholds_for_mode(chapter_id, is_tm)
            .get(box_idx as usize)
            .ok_or("invalid_box_idx")?;
        let bit = 1u32 << box_idx;
        let copy_type = Self::copy_type_for_chapter(chapter_id);
        let cur_stars = {
            let chap = self
                .ensure_player_chapters(player.uid, is_tm, copy_type)
                .entry(chapter_id)
                .or_default();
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
                authentic_triples_to_rewards(match box_idx {
                    0 => &ch.reward_1,
                    1 => &ch.reward_2,
                    _ => &ch.reward_3,
                })
            })
            .unwrap_or_default();
        if reward.is_empty() {
            reward = vec![
                RewardEntry::Gold(100 * i64::from(box_idx + 1)),
                RewardEntry::Item { tid: 16012, qty: 1 },
            ];
        }
        let pushes = grant_rewards_to_player(player, &reward, now_ts)?;
        let chap = self
            .ensure_player_chapters(player.uid, is_tm, copy_type)
            .entry(chapter_id)
            .or_default();
        chap.prize_mask |= bit;
        let prize_mask = chap.prize_mask;
        let reward_dto = DtoValue::Array(
            reward
                .into_iter()
                .map(RewardEntry::to_triplet_dto)
                .collect(),
        );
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
            let rec = self
                .ensure_player_chapters(player.uid, is_tm, copy_type)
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

    pub fn set_fresher_reward_index(&mut self, uid: u64, idx: u32) {
        self.fresher_reward_index.insert(uid, idx);
    }

    pub fn fetch_fresher_reward(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let cur = self
            .fresher_reward_index
            .get(&player.uid)
            .copied()
            .unwrap_or(0);
        if cur >= 10 {
            return Err("already_claimed");
        }
        let next = cur + 1;
        let pushes = grant_rewards_to_player(
            player,
            &[
                RewardEntry::Gold(100),
                RewardEntry::Item { tid: 22102, qty: 1 },
            ],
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

    pub fn get_famous_pass_times(&self, uid: u64) -> DtoValue {
        DtoValue::map([(
            "pass_times",
            DtoValue::from(self.famous_pass_times.get(&uid).copied().unwrap_or(0)),
        )])
    }

    pub fn max_tm_copy_stage_id(&self, uid: u64) -> u32 {
        self.progress
            .get(&(uid, true, 1))
            .and_then(|chaps| {
                chaps
                    .range(1001..=1150)
                    .flat_map(|(_, ch)| ch.stages.iter())
                    .filter(|(_, r)| r.stars > 0)
                    .map(|(&s, _)| s)
                    .max()
            })
            .unwrap_or(0)
    }

    pub fn one_key_sweep_tm_copy(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let exec_cost = Self::EXEC_COST_PER_STAGE;
        if player.execution < exec_cost {
            return Err("not_enough_execution");
        }
        let max_stages = (player.execution / exec_cost).min(10) as usize;
        let start_chap = self
            .ensure_player_chapters(player.uid, true, 1)
            .range(1001..=1150)
            .next_back()
            .map_or(1001, |(&c, _)| c);

        let orig_level = player.level;
        let orig_exp = player.exp;
        let orig_exec = player.execution;
        let orig_exec_time = player.execution_time;
        let orig_main_hero_lv_exp = player
            .roster
            .heroes
            .get(&player.roster.formation[0])
            .map(|h| (h.level, h.exp));

        let rollback_player = |p: &mut PlayerState| {
            p.level = orig_level;
            p.exp = orig_exp;
            p.execution = orig_exec;
            p.execution_time = orig_exec_time;
            if let Some((hlv, hexp)) = orig_main_hero_lv_exp {
                if let Some(mh) = p.roster.heroes.get_mut(&p.roster.formation[0]) {
                    let changed = mh.level != hlv;
                    mh.level = hlv;
                    mh.exp = hexp;
                    if changed {
                        mh.recalculate_stats();
                    }
                }
            }
        };

        let mut committed_steps: Vec<(u32, u32, bool, bool)> = Vec::with_capacity(max_stages);
        let (mut swept_count, mut cur_chap, mut total_exp) = (0u32, start_chap, 0u64);
        let mut all_drops = Vec::with_capacity(max_stages * 5 + 4);
        let mut extra_rewards = Vec::with_capacity(2);

        while (swept_count as usize) < max_stages && (1001..=1150).contains(&cur_chap) {
            let next_stage = {
                let chaps = self.progress.get(&(player.uid, true, 1));
                let chap_opt = chaps.and_then(|m| m.get(&cur_chap));
                let stage_range = if cur_chap == 1111 {
                    21..=30u32
                } else {
                    1..=10u32
                };
                stage_range.map(|i| cur_chap * 100 + i).find(|sid| {
                    let already_swept_now = committed_steps
                        .iter()
                        .any(|&(c, s, _, _)| c == cur_chap && s == *sid);
                    !already_swept_now
                        && chap_opt
                            .and_then(|c| c.stages.get(sid))
                            .is_none_or(|r| r.stars == 0)
                })
            };
            let Some(stage_id) = next_stage else {
                if cur_chap < 1150 {
                    cur_chap += 1;
                    continue;
                }
                break;
            };

            let stage_exec = Self::exec_cost_for_stage(stage_id / 100, stage_id, true);
            if player.execution < stage_exec {
                break;
            }
            let is_final =
                stage_id == last_stage_for_chapter(cur_chap, true).unwrap_or(cur_chap * 100 + 10);
            committed_steps.push((cur_chap, stage_id, true, is_final));
            swept_count += 1;
            player.execution = player.execution.saturating_sub(stage_exec);
            player.execution_time = now_ts;
            let stage_exp = Self::stage_exp_gain(stage_id, true, player.level);
            total_exp += stage_exp;
            Self::add_player_exp_with_level_up(player, stage_exp);
            all_drops.extend(build_authentic_stage_drops(
                stage_id,
                true,
                player.level,
                now_ts.wrapping_add(u64::from(swept_count)),
            ));
            if is_final {
                extra_rewards.push(RewardEntry::Item { tid: 22102, qty: 2 });
            }
        }

        if swept_count == 0 {
            let frontier_chap = cur_chap.min(1150);
            let sid =
                last_stage_for_chapter(frontier_chap, true).unwrap_or(frontier_chap * 100 + 10);
            let sid_exec = Self::exec_cost_for_stage(sid / 100, sid, true);
            if player.execution < sid_exec {
                rollback_player(player);
                return Err("not_enough_execution");
            }
            let already_3star = self
                .ensure_player_chapters(player.uid, true, 1)
                .get(&frontier_chap)
                .and_then(|c| c.stages.get(&sid))
                .is_some_and(|r| r.stars >= 3);
            if !already_3star {
                rollback_player(player);
                return Err("nothing_to_sweep");
            }
            committed_steps.push((frontier_chap, sid, false, false));
            swept_count = 1;
            player.execution = player.execution.saturating_sub(sid_exec);
            player.execution_time = now_ts;
            let stage_exp = Self::stage_exp_gain(sid, true, player.level);
            total_exp += stage_exp;
            Self::add_player_exp_with_level_up(player, stage_exp);
            all_drops.extend(build_authentic_stage_drops(sid, true, player.level, now_ts));
        }

        let drop_dto = build_copy_drop_dto(&all_drops);
        all_drops.extend(extra_rewards.iter().copied());
        let mut pushes = match grant_rewards_to_player(player, &all_drops, now_ts) {
            Ok(p) => p,
            Err(e) => {
                rollback_player(player);
                return Err(e);
            }
        };

        {
            let chapters = self.ensure_player_chapters(player.uid, true, 1);
            for (chap_id, sid, set_stars, is_final) in committed_steps {
                let rec = chapters
                    .entry(chap_id)
                    .or_default()
                    .stages
                    .entry(sid)
                    .or_default();
                if set_stars {
                    rec.stars = 3;
                }
                rec.attacks_today += 1;
                if is_final && chap_id < 1150 {
                    chapters.entry(chap_id + 1).or_default();
                }
            }
        }

        pushes.insert(0, build_exec_exp_push(player, orig_level, now_ts));

        let reward_triplets: Vec<DtoValue> = extra_rewards
            .into_iter()
            .map(RewardEntry::to_triplet_dto)
            .collect();
        let ret = DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("drop", drop_dto),
            ("reward", DtoValue::Array(reward_triplets)),
            ("list", self.get_list_ext(player.uid, 1, true)),
            ("exp", DtoValue::from(total_exp)),
            ("trader_exp", DtoValue::from(u64::from(swept_count) * 10)),
            ("strongh_num", DtoValue::from(swept_count)),
            ("stamina", DtoValue::from(swept_count * exec_cost)),
            ("functionIds", DtoValue::Array(Vec::new())),
        ]);
        Ok((ret, pushes))
    }

    fn serialize_chapters_by_type(
        copy_type: u32,
        chapters: &BTreeMap<u32, ChapterProgress>,
    ) -> BTreeMap<String, DtoValue> {
        let default_chap = if copy_type == 2 { 2001 } else { 1001 };
        let mut out = BTreeMap::new();
        for (&chap_id, chap) in chapters {
            if chap.stages.is_empty() && chap.prize_mask == 0 && chap_id == default_chap {
                continue;
            }
            let mut stages_map = BTreeMap::new();
            for (&copy_id, rec) in &chap.stages {
                stages_map.insert(
                    copy_id.to_string(),
                    DtoValue::map([
                        ("stars", DtoValue::from(rec.stars)),
                        ("star_mask", DtoValue::from(rec.star_mask)),
                        ("attacks_today", DtoValue::from(rec.attacks_today)),
                        ("resets_today", DtoValue::from(rec.resets_today)),
                        ("box_claimed", DtoValue::from(rec.box_claimed)),
                    ]),
                );
            }
            out.insert(
                chap_id.to_string(),
                DtoValue::map([
                    ("prize_mask", DtoValue::from(chap.prize_mask)),
                    (
                        "first_pass_claimed",
                        DtoValue::from(chap.first_pass_claimed),
                    ),
                    ("stages", DtoValue::Map(stages_map)),
                ]),
            );
        }
        out
    }

    fn import_chapters_map(&mut self, uid: u64, is_tm: bool, by_type: &BTreeMap<String, DtoValue>) {
        for (type_k, chaps_val) in by_type {
            let (Ok(copy_type), Some(chaps_map)) = (type_k.parse::<u32>(), chaps_val.as_map())
            else {
                continue;
            };
            let dst_chaps = self.ensure_player_chapters(uid, is_tm, copy_type);
            for (chap_k, chap_val) in chaps_map {
                let Ok(chap_id) = chap_k.parse::<u32>() else {
                    continue;
                };
                let dst_chap = dst_chaps.entry(chap_id).or_default();
                if let Some(pm) = chap_val.get("prize_mask").and_then(DtoValue::as_u32) {
                    dst_chap.prize_mask = pm;
                }
                if let Some(fp) = chap_val
                    .get("first_pass_claimed")
                    .and_then(DtoValue::as_bool)
                {
                    dst_chap.first_pass_claimed = fp;
                }
                if let Some(stages_map) = chap_val.get("stages").and_then(DtoValue::as_map) {
                    for (stage_k, rec_val) in stages_map {
                        if let Ok(copy_id) = stage_k.parse::<u32>() {
                            let rec = dst_chap.stages.entry(copy_id).or_default();
                            rec.stars =
                                rec_val.get("stars").and_then(DtoValue::as_u32).unwrap_or(0);
                            rec.star_mask = rec_val
                                .get("star_mask")
                                .and_then(DtoValue::as_u32)
                                .unwrap_or_else(|| calc_star_status(chap_id, rec.stars));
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
    }

    pub fn export_player_progress(&self, uid: u64) -> DtoValue {
        let mut by_type = BTreeMap::new();
        let mut tm_by_type = BTreeMap::new();
        for (&(_, is_tm, copy_type), chapters) in
            self.progress.range((uid, false, 0)..=(uid, true, u32::MAX))
        {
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
        if let Some(&fidx) = self.fresher_reward_index.get(&uid).filter(|&&v| v > 0) {
            by_type.insert("fresher_reward_index".to_owned(), DtoValue::from(fidx));
        }
        DtoValue::Map(by_type)
    }

    pub fn import_player_progress(&mut self, uid: u64, data: &DtoValue) {
        let Some(by_type) = data.as_map() else { return };
        self.import_chapters_map(uid, false, by_type);
        if let Some(tm_map) = by_type.get("tm").and_then(DtoValue::as_map) {
            self.import_chapters_map(uid, true, tm_map);
        }
        if let Some(fidx) = by_type
            .get("fresher_reward_index")
            .and_then(DtoValue::as_u32)
            .filter(|&v| v > 0)
        {
            self.fresher_reward_index.insert(uid, fidx);
        }
    }

    pub fn cleared_stage_ids(&self, uid: u64, is_tm: bool) -> BTreeSet<u32> {
        [1u32, 2]
            .into_iter()
            .filter_map(|ct| self.progress.get(&(uid, is_tm, ct)))
            .flat_map(|chaps| chaps.values().flat_map(|c| c.stages.iter()))
            .filter(|(_, rec)| rec.stars > 0)
            .map(|(&sid, _)| sid)
            .collect()
    }

    pub fn player_copy_star_summary(&self, uid: u64, is_tm: bool) -> (u32, u32, u32) {
        let Some(chaps) = self.progress.get(&(uid, is_tm, 1)) else {
            return (0, 0, 0);
        };
        let (mut star_total, mut best_chap, mut best_stage) = (0u32, 0u32, 0u32);
        for (&chap_id, chap) in chaps {
            for (&stage_id, rec) in &chap.stages {
                if rec.stars > 0 {
                    star_total = star_total.saturating_add(rec.stars);
                    if is_stage_in_chapter_for_mode(chap_id, stage_id, is_tm)
                        && stage_id > best_stage
                    {
                        best_stage = stage_id;
                        best_chap = chap_id;
                    }
                }
            }
        }
        (star_total, best_chap, best_stage)
    }
}

#[derive(Debug, Clone, Default)]
pub struct EliteCopyEngine;

impl EliteCopyEngine {
    fn ensure_elite(chapter_id: u32) -> Result<(), &'static str> {
        (2001..=2170)
            .contains(&chapter_id)
            .then_some(())
            .ok_or("invalid_elite_chapter")
    }

    pub fn get_info(copy_engine: &mut CopyCampaignEngine, uid: u64) -> DtoValue {
        copy_engine.get_list(uid, 2)
    }
    pub fn get_elite_copy_info(copy_engine: &mut CopyCampaignEngine, uid: u64) -> DtoValue {
        copy_engine.get_list(uid, 2)
    }
    pub fn get_chapter(
        copy_engine: &mut CopyCampaignEngine,
        uid: u64,
        chapter_id: u32,
    ) -> DtoValue {
        copy_engine.get_chapter(uid, chapter_id.max(2001))
    }

    pub fn attack(
        copy_engine: &mut CopyCampaignEngine,
        player: &PlayerState,
        chapter_id: u32,
        copy_id: u32,
    ) -> Result<DtoValue, &'static str> {
        Self::ensure_elite(chapter_id)?;
        copy_engine.attack_stage(player, chapter_id, copy_id, false)
    }

    pub fn pass(
        copy_engine: &mut CopyCampaignEngine,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        Self::ensure_elite(chapter_id)?;
        copy_engine.pass_stage(player, chapter_id, copy_id, now_ts)
    }

    pub fn pass_with_report(
        copy_engine: &mut CopyCampaignEngine,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
        client_report: Option<&[u8]>,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        Self::ensure_elite(chapter_id)?;
        copy_engine.pass_stage_with_report(player, chapter_id, copy_id, now_ts, client_report)
    }

    pub fn sweep(
        copy_engine: &mut CopyCampaignEngine,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        sweep_num: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        Self::ensure_elite(chapter_id)?;
        copy_engine.sweep_stage(player, chapter_id, copy_id, sweep_num, now_ts)
    }

    pub fn reset(
        copy_engine: &mut CopyCampaignEngine,
        player: &mut PlayerState,
        chapter_id: u32,
        copy_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        Self::ensure_elite(chapter_id)?;
        copy_engine.reset_attack_count(player, chapter_id, copy_id, now_ts)
    }
}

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

#[derive(Debug, Clone, Copy)]
pub struct PendingDailyBattle {
    pub copy_type_id: u32,
    pub point_id: u32,
    pub brid: u64,
    pub reward_tier: u8,
}

#[derive(Debug, Clone, Default)]
pub struct DailyCopyEngine {
    pub(super) slots: BTreeMap<(u64, u32), DailyCopySlot>,
    pub(super) pending: BTreeMap<u64, PendingDailyBattle>,
}

impl DailyCopyEngine {
    pub const DEFAULT_CHALLENGE_TIMES: u32 = 2;

    fn is_valid_point(copy_type_id: u32, point_id: u32) -> bool {
        (1..=9).contains(&copy_type_id)
            && (((copy_type_id * 1000 + 1)..=(copy_type_id * 1000 + 22)).contains(&point_id)
                || ((copy_type_id * 100 + 1)..=(copy_type_id * 100 + 22)).contains(&point_id))
    }

    fn is_point_unlocked_opt(
        slot: Option<&DailyCopySlot>,
        copy_type_id: u32,
        point_id: u32,
    ) -> bool {
        let tier = point_id % 100;
        if tier <= 1 {
            return true;
        }
        let Some(slot) = slot else {
            return false;
        };
        if slot.passed_points.contains(&point_id) {
            return true;
        }
        let prev_tier = tier - 1;
        slot.passed_points
            .contains(&(copy_type_id * 1000 + prev_tier))
            || slot
                .passed_points
                .contains(&(copy_type_id * 100 + prev_tier))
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

    pub fn get_info(&mut self, uid: u64, copy_type_id: Option<u32>) -> DtoValue {
        if let Some(cid) = copy_type_id.filter(|&c| (1..=9).contains(&c)) {
            let slot = self.slots.entry((uid, cid)).or_default();
            return DtoValue::map([
                ("id", DtoValue::from(cid)),
                ("last_num", DtoValue::from(slot.last_num)),
                ("buy_num", DtoValue::from(slot.buy_num)),
                (
                    "pass",
                    DtoValue::Array(
                        slot.passed_points
                            .iter()
                            .copied()
                            .map(DtoValue::from)
                            .collect(),
                    ),
                ),
            ]);
        }
        let mut copy_map = BTreeMap::new();
        let mut all_passed = Vec::with_capacity(18);
        for cid in 1..=9u32 {
            let slot = self.slots.entry((uid, cid)).or_default();
            let max_pass = slot
                .passed_points
                .iter()
                .copied()
                .max_by_key(|&p| (p % 100, p))
                .unwrap_or(0);
            all_passed.extend(slot.passed_points.iter().copied().map(DtoValue::from));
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
        DtoValue::map([
            (
                "last_num",
                DtoValue::from(self.slots.get(&(uid, 1)).map_or(2, |s| s.last_num)),
            ),
            ("pass", DtoValue::Array(all_passed)),
            ("copy", DtoValue::Map(copy_map)),
        ])
    }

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
        {
            let cur_slot = self.slots.get(&(player.uid, copy_type_id));
            if !Self::is_point_unlocked_opt(cur_slot, copy_type_id, point_id) {
                return Err("point_locked");
            }
            if cur_slot.is_some_and(|s| s.last_num == 0 && s.passed_points.contains(&point_id)) {
                return Err("daily_copy_no_attempts");
            }
        }
        let _ = self.slots.entry((player.uid, copy_type_id)).or_default();
        let brid = copy_engine.alloc_brid();
        let tier = (point_id % 100).max(1);
        let (team1, my_fc) = extract_player_combat_units_with_fc(player);
        let team2 = build_stage_team2_ext(point_id, player.is_tm, 91_000_001, tier * 3);
        let drops = Self::point_rewards(copy_type_id, point_id);
        let u1 = build_user_battle_dto_with_utid(
            player.uid,
            &player.uname,
            player.utid,
            player.level,
            player.vip,
            my_fc,
            player.dress_id,
        );
        let mut sim = simulate_battle(
            brid,
            false,
            &team1,
            &team2,
            u1,
            build_user_battle_dto(
                0,
                &format!("DailyBoss_{point_id}"),
                tier * 3,
                0,
                u64::from(tier) * 2_000,
                0,
            ),
            &drops,
        );
        let reward_tier: u8 = if copy_type_id == 4 {
            if sim.is_win {
                7u32.saturating_sub(sim.rounds).clamp(1, 5) as u8
            } else {
                0
            }
        } else if sim.is_win {
            10
        } else {
            let hp: i64 = team2.iter().map(|u| u.max_hp.max(1)).sum::<i64>().max(1);
            let dmg: i64 = sim
                .steps
                .iter()
                .filter(|s| {
                    team1.iter().any(|u| u.hid == s.attacker_hid)
                        && team2.iter().any(|e| e.hid == s.defender_hid)
                })
                .map(|s| s.damage.max(0))
                .sum();
            (dmg.saturating_mul(10) / hp).clamp(0, 9) as u8
        };
        let server_dto = std::mem::replace(&mut sim.server_attack_dto, DtoValue::Null);
        copy_engine.record_battle(sim);
        self.pending.insert(
            player.uid,
            PendingDailyBattle {
                copy_type_id,
                point_id,
                brid,
                reward_tier,
            },
        );
        Ok(server_dto)
    }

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
        let Some(pend) = self.pending.get(&player.uid).copied() else {
            return Err("no_pending_battle");
        };
        if pend.copy_type_id != copy_type_id || pend.point_id != point_id {
            return Err("no_pending_battle");
        }
        let max_tiers: u8 = if copy_type_id == 4 { 5 } else { 10 };
        let is_pass = if copy_type_id == 4 {
            pend.reward_tier > 0
        } else {
            pend.reward_tier >= max_tiers
        };
        let cur_last = self
            .slots
            .get(&(player.uid, copy_type_id))
            .map_or(2, |s| s.last_num);
        if pend.reward_tier == 0 || (!is_pass && cur_last == 0) {
            self.pending.remove(&player.uid);
            return Ok((
                DtoValue::map([
                    ("ret", DtoValue::from("ok")),
                    ("is_pass", DtoValue::from(0u32)),
                    ("reward", DtoValue::from(0u32)),
                    ("last_num", DtoValue::from(cur_last)),
                    ("drop", DtoValue::Map(BTreeMap::new())),
                ]),
                Vec::new(),
            ));
        }

        let already_passed = {
            let cur_slot = self.slots.get(&(player.uid, copy_type_id));
            if !Self::is_point_unlocked_opt(cur_slot, copy_type_id, point_id) {
                return Err("point_locked");
            }
            let passed = cur_slot.is_some_and(|s| s.passed_points.contains(&point_id));
            if passed && cur_last == 0 {
                return Err("daily_copy_no_attempts");
            }
            passed
        };
        let mut rewards = Self::point_rewards(copy_type_id, point_id);
        if pend.reward_tier < max_tiers {
            let (n, d) = (i64::from(pend.reward_tier), i64::from(max_tiers));
            for r in &mut rewards {
                match r {
                    RewardEntry::Copper(v) => *v = (*v * n / d).max(1),
                    RewardEntry::HeroSoul(v) => *v = (*v * n as u64 / d as u64).max(1),
                    RewardEntry::Item { qty, .. } => *qty = ((*qty as i64 * n / d).max(1)) as u32,
                    _ => {}
                }
            }
        }
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        self.pending.remove(&player.uid);
        let slot = self.slots.entry((player.uid, copy_type_id)).or_default();
        if is_pass && !already_passed {
            slot.passed_points.insert(point_id);
        } else {
            slot.last_num = slot.last_num.saturating_sub(1);
        }
        let last_num = slot.last_num;
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("is_pass", DtoValue::from(u32::from(is_pass))),
                ("reward", DtoValue::from(1u32 << (pend.reward_tier - 1))),
                ("last_num", DtoValue::from(last_num)),
                ("drop", build_copy_drop_dto(&rewards)),
            ]),
            pushes,
        ))
    }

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
        {
            let cur_slot = self.slots.get(&(player.uid, copy_type_id));
            if !cur_slot.is_some_and(|s| s.passed_points.contains(&point_id)) {
                return Err("point_not_passed");
            }
            if cur_slot.map_or(2, |s| s.last_num) == 0 {
                return Err("daily_copy_no_attempts");
            }
        }
        let rewards = Self::point_rewards(copy_type_id, point_id);
        let pushes = grant_rewards_to_player(player, &rewards, now_ts)?;
        let slot = self.slots.entry((player.uid, copy_type_id)).or_default();
        slot.last_num -= 1;
        let last_num = slot.last_num;
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("last_num", DtoValue::from(last_num)),
                ("drop", build_copy_drop_dto(&rewards)),
            ]),
            pushes,
        ))
    }

    pub fn one_key_sweep(
        &mut self,
        player: &mut PlayerState,
        _is_tm: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let mut swept_pairs: Vec<(u32, u32)> = Vec::with_capacity(9);
        let mut total_rewards: Vec<RewardEntry> = Vec::with_capacity(18);

        for (&(_, cid), slot) in self.slots.range((player.uid, 1)..=(player.uid, 9)) {
            if slot.last_num > 0 {
                if let Some(max_point) = slot
                    .passed_points
                    .iter()
                    .copied()
                    .max_by_key(|&p| (p % 100, p))
                {
                    let unit_rewards = Self::point_rewards(cid, max_point);
                    for _ in 0..slot.last_num {
                        total_rewards.extend_from_slice(&unit_rewards);
                    }
                    swept_pairs.push((cid, max_point));
                }
            }
        }
        if swept_pairs.is_empty() {
            return Err("nothing_to_sweep");
        }

        let pushes = grant_rewards_to_player(player, &total_rewards, now_ts)?;
        for &(cid, _) in &swept_pairs {
            if let Some(slot) = self.slots.get_mut(&(player.uid, cid)) {
                slot.last_num = 0;
            }
        }
        let dto_arr: Vec<DtoValue> = swept_pairs
            .into_iter()
            .map(|(cid, max_point)| {
                DtoValue::array([DtoValue::from(cid), DtoValue::from(max_point)])
            })
            .collect();
        Ok((DtoValue::Array(dto_arr), pushes))
    }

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
        let (cur_buy, cur_last) = self
            .slots
            .get(&(player.uid, copy_type_id))
            .map_or((0, 2), |s| (s.buy_num, s.last_num));
        let max_buy = 5u32.saturating_add(player.vip / 2);
        let new_buy = cur_buy.checked_add(count).ok_or("buy_limit_reached")?;
        if new_buy > max_buy {
            return Err("buy_limit_reached");
        }
        let cost: i64 = (cur_buy..new_buy)
            .try_fold(0i64, |acc, idx| {
                acc.checked_add(i64::from(idx + 1).saturating_mul(20))
            })
            .ok_or("price_overflow")?;
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        let new_last = cur_last.checked_add(count).ok_or("buy_limit_reached")?;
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
                ("last_num", DtoValue::from(new_last)),
                ("buy_num", DtoValue::from(new_buy)),
            ]),
            pushes,
        ))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let slots_map: BTreeMap<String, DtoValue> = self
            .slots
            .range((uid, 0)..=(uid, u32::MAX))
            .map(|(&(_, ctype), slot)| {
                (
                    ctype.to_string(),
                    DtoValue::map([
                        ("last_num", DtoValue::from(slot.last_num)),
                        ("buy_num", DtoValue::from(slot.buy_num)),
                        (
                            "passed_points",
                            DtoValue::Array(
                                slot.passed_points
                                    .iter()
                                    .copied()
                                    .map(DtoValue::from)
                                    .collect(),
                            ),
                        ),
                    ]),
                )
            })
            .collect();
        (!slots_map.is_empty()).then_some(DtoValue::Map(slots_map))
    }

    pub fn import_player_state(&mut self, uid: u64, val: &DtoValue) {
        let Some(m) = val.as_map() else { return };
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
                    slot.passed_points = arr.iter().filter_map(DtoValue::as_u32).collect();
                }
                self.slots.insert((uid, ctype), slot);
            }
        }
    }
}
