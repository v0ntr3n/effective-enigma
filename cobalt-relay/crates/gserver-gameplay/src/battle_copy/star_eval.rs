use crate::protocol::{decode_amf3, DtoValue};

use super::decode_zlib_amf3;

/// Battle performance metrics used to evaluate stage 3-star conditions (`copy_small.db::get_star`).
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub struct BattleStarTelemetry {
    pub is_win: bool,
    pub rounds: u32,
    pub ally_total: u32,
    pub ally_alive: u32,
    pub ally_dead: u32,
    /// Remaining ally HP / total ally max HP in basis points (`0..=10_000`).
    pub ally_hp_bps: u32,
    /// Damage dealt to enemies / total enemy max HP in basis points (`0..=10_000`).
    pub enemy_dmg_bps: u32,
}

/// Extracts raw byte slice from a `DtoValue` battle report argument if present and non-empty.
pub fn extract_dto_report_bytes(val: Option<&DtoValue>) -> Option<&[u8]> {
    match val {
        Some(DtoValue::Bytes(b)) if !b.is_empty() => Some(b.as_slice()),
        Some(DtoValue::Str(s)) if !s.is_empty() => Some(s.as_bytes()),
        _ => None,
    }
}

/// Parses a client-submitted battle report (`GameUtil:zipData(amf3.encode(fightReport))` or raw AMF3)
/// into [`BattleStarTelemetry`].
///
/// Returns `None` when the blob cannot be decoded or lacks real combat telemetry (e.g. empty array
/// `{}` in automated tests or quick-skip stubs `{ isUserJump = true, appraisal = 50 }` without
/// `heroResoultInfo`), allowing callers to cleanly fall back to server simulation telemetry.
pub fn parse_client_fight_report_telemetry(blob: &[u8]) -> Option<BattleStarTelemetry> {
    if blob.len() < 4 {
        return None;
    }
    let decoded = decode_zlib_amf3(blob)
        .ok()
        .or_else(|| decode_amf3(blob).ok())?;
    let report = decoded.as_map()?;
    let appraisal = report.get("appraisal").and_then(DtoValue::as_u32)?;
    let is_win = appraisal >= 50;

    let hero_results = report.get("heroResoultInfo").and_then(DtoValue::as_array)?;
    let last_wave = hero_results.last()?.as_map()?;
    let team1 = last_wave.get("team1").and_then(DtoValue::as_array)?;
    if team1.is_empty() {
        return None;
    }

    let rounds = report
        .get("round")
        .and_then(DtoValue::as_u32)
        .unwrap_or(1)
        .max(1);

    let mut ally_total = 0u32;
    let mut ally_alive = 0u32;
    let mut ally_cur_hp = 0u128;
    let mut ally_est_max_hp = 0u128;
    let mut ally_hids = Vec::with_capacity(team1.len());

    for entry in team1 {
        let Some(m) = entry.as_map() else {
            continue;
        };
        ally_total += 1;
        if let Some(hid) = m.get("hid").and_then(DtoValue::as_u64) {
            ally_hids.push(hid);
        }
        let cur_hp = m
            .get("curHp")
            .and_then(DtoValue::as_i64)
            .unwrap_or(0)
            .max(0) as u128;
        let cost_hp = m
            .get("costHp")
            .and_then(DtoValue::as_i64)
            .unwrap_or(0)
            .max(0) as u128;
        if cur_hp > 0 {
            ally_alive += 1;
        }
        ally_cur_hp = ally_cur_hp.saturating_add(cur_hp);
        ally_est_max_hp = ally_est_max_hp.saturating_add(cur_hp.saturating_add(cost_hp));
    }

    if ally_total == 0 {
        return None;
    }
    let ally_dead = ally_total.saturating_sub(ally_alive);

    // Prefer exact client-computed `heroPercentInfo` (avg hp_percent across team1) when present.
    let mut pct_sum = 0.0f64;
    let mut pct_cnt = 0u32;
    if let Some(pct_arr) = report.get("heroPercentInfo").and_then(DtoValue::as_array) {
        for item in pct_arr {
            let Some(m) = item.as_map() else {
                continue;
            };
            let Some(hid) = m.get("hid").and_then(DtoValue::as_u64) else {
                continue;
            };
            if !ally_hids.contains(&hid) {
                continue;
            }
            let hp_pct = match m.get("hp_percent") {
                Some(DtoValue::Float(f)) => Some(*f),
                Some(DtoValue::Int(i)) => Some(*i as f64),
                _ => None,
            };
            if let Some(hp_pct) = hp_pct {
                pct_sum += hp_pct.clamp(0.0, 100.0);
                pct_cnt += 1;
            }
        }
    }
    let ally_hp_bps = if pct_cnt > 0 {
        ((pct_sum / f64::from(pct_cnt)) * 100.0).round() as u32
    } else if let Some(bps) = ally_cur_hp
        .saturating_mul(10_000)
        .checked_div(ally_est_max_hp)
    {
        bps.min(10_000) as u32
    } else if ally_alive > 0 {
        ((u64::from(ally_alive) * 10_000) / u64::from(ally_total)) as u32
    } else {
        0
    };

    let enemy_dmg_bps = if is_win {
        10_000
    } else if let Some(team2) = last_wave.get("team2").and_then(DtoValue::as_array) {
        let mut e_cur = 0u128;
        let mut e_cost = 0u128;
        for entry in team2 {
            if let Some(m) = entry.as_map() {
                e_cur = e_cur.saturating_add(
                    m.get("curHp")
                        .and_then(DtoValue::as_i64)
                        .unwrap_or(0)
                        .max(0) as u128,
                );
                e_cost = e_cost.saturating_add(
                    m.get("costHp")
                        .and_then(DtoValue::as_i64)
                        .unwrap_or(0)
                        .max(0) as u128,
                );
            }
        }
        let e_tot = e_cur.saturating_add(e_cost);
        e_cost
            .saturating_mul(10_000)
            .checked_div(e_tot)
            .unwrap_or(0)
            .min(10_000) as u32
    } else {
        0
    };

    Some(BattleStarTelemetry {
        is_win,
        rounds,
        ally_total,
        ally_alive,
        ally_dead,
        ally_hp_bps,
        enemy_dmg_bps,
    })
}

/// Evaluates a single `copy_small.db::get_star` condition ID against [`BattleStarTelemetry`].
#[must_use]
pub fn evaluate_star_condition(cond_id: u32, t: &BattleStarTelemetry) -> bool {
    match cond_id {
        // type=0, is_win=1: Win the battle
        101 | 201 => t.is_win,
        // type=5, is_win=1: Ally deaths <= data_2
        102 => t.is_win && t.ally_dead <= 1,
        103 => t.is_win && t.ally_dead == 0,
        202 => t.is_win && t.ally_dead <= 2,
        // type=9, is_win=1: Win within data_2 rounds
        203 | 3002 => t.is_win && t.rounds <= 5,
        3001 => t.is_win && t.rounds <= 6,
        3003 => t.is_win && t.rounds <= 4,
        3004 => t.is_win && t.rounds <= 3,
        3005 => t.is_win && t.rounds <= 2,
        // type=6, is_win=1: Ally alive >= data_1 (6 surviving heroes)
        204 => t.is_win && t.ally_alive >= 6,
        // type=3, is_win=1: Remaining ally HP % >= threshold
        300 => t.is_win && t.ally_hp_bps >= 3_000,
        301 => t.is_win && t.ally_hp_bps >= 5_000,
        302 => t.is_win && t.ally_hp_bps >= 8_000,
        // type=1, is_win=1: Enemy damage % >= threshold
        401 => t.is_win && t.enemy_dmg_bps >= 3_000,
        402 => t.is_win && t.enemy_dmg_bps >= 5_000,
        403 => t.is_win && t.enemy_dmg_bps >= 8_000,
        // type=3, is_win=0: Daily copy remaining ally HP %
        1001 => t.ally_hp_bps >= 3_000,
        1002 => t.ally_hp_bps >= 5_000,
        1003 => t.ally_hp_bps >= 8_000,
        // type=10, is_win=0: Daily copy enemy damage % (10%..100%)
        2001..=2010 => t.enemy_dmg_bps >= (cond_id - 2000) * 1_000,
        _ => t.is_win,
    }
}

/// Returns the 3 `get_star` condition IDs for a stage (`copy.db::strongh.get_star`).
#[must_use]
pub const fn stage_star_conditions(stage_id: u32) -> [u32; 3] {
    let chapter_id = stage_id / 100;
    if chapter_id < 2001 {
        // Normal Copy & Time Machine Copy: Win, <=1 death, 0 deaths
        [101, 102, 103]
    } else if (chapter_id >= 6000 && chapter_id <= 7999)
        || (chapter_id >= 10000 && chapter_id <= 10999)
    {
        // KingRoad (6xxx), HeroLegendCopy / Liệt Truyện (7xxx), ActMonsterNian (10xxx):
        // Win, <=5 rounds, >=6 allies alive
        [201, 203, 204]
    } else {
        // Elite Copy (2xxx), 3xxx, PillCopy (9xxx), JointSkillCopy (11xxx),
        // DarkGoldCopy (12xxx), StatueCopy (13xxx):
        // Win, <=2 deaths, <=5 rounds
        [201, 202, 203]
    }
}

/// Evaluates all 3 stage star conditions independently.
///
/// Returns `(star_mask, star_count)` where `star_mask` is a 3-bit mask (`bit0 | bit1 | bit2`,
/// `0..=7`) and `star_count = star_mask.count_ones()` (`0..=3`).
#[must_use]
pub fn evaluate_stage_stars(stage_id: u32, t: &BattleStarTelemetry) -> (u32, u32) {
    if !t.is_win {
        return (0, 0);
    }
    let conds = stage_star_conditions(stage_id);
    let mut mask = 0u32;
    for (idx, &cid) in conds.iter().enumerate() {
        if evaluate_star_condition(cid, t) {
            mask |= 1u32 << idx;
        }
    }
    let count = mask.count_ones();
    (mask, count)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::battle_copy::encode_zlib_amf3;

    #[test]
    fn evaluate_hero_legend_independent_star_bits() {
        // Liệt Truyện (700101): [201=win, 203=<=5 rounds, 204=>=6 alive]
        let slow_full_team = BattleStarTelemetry {
            is_win: true,
            rounds: 7,
            ally_total: 6,
            ally_alive: 6,
            ally_dead: 0,
            ally_hp_bps: 9_000,
            enemy_dmg_bps: 10_000,
        };
        // Win (bit0=1) + >=6 alive (bit2=1), failed <=5 rounds (bit1=0) => 0b101 = 5 (2 stars)
        assert_eq!(evaluate_stage_stars(700_101, &slow_full_team), (0b101, 2));

        let fast_small_team = BattleStarTelemetry {
            is_win: true,
            rounds: 3,
            ally_total: 4,
            ally_alive: 4,
            ally_dead: 0,
            ally_hp_bps: 10_000,
            enemy_dmg_bps: 10_000,
        };
        // Win (bit0=1) + <=5 rounds (bit1=1), failed >=6 alive (bit2=0) => 0b011 = 3 (2 stars)
        assert_eq!(evaluate_stage_stars(700_101, &fast_small_team), (0b011, 2));

        let perfect = BattleStarTelemetry {
            is_win: true,
            rounds: 4,
            ally_total: 6,
            ally_alive: 6,
            ally_dead: 0,
            ally_hp_bps: 10_000,
            enemy_dmg_bps: 10_000,
        };
        assert_eq!(evaluate_stage_stars(700_101, &perfect), (0b111, 3));
    }

    #[test]
    fn evaluate_elite_and_normal_copy_star_conditions() {
        // Elite Copy (200101): [201=win, 202=<=2 dead, 203=<=5 rounds]
        let slow_win = BattleStarTelemetry {
            is_win: true,
            rounds: 8,
            ally_total: 6,
            ally_alive: 5,
            ally_dead: 1,
            ally_hp_bps: 8_000,
            enemy_dmg_bps: 10_000,
        };
        assert_eq!(evaluate_stage_stars(200_101, &slow_win), (0b011, 2));

        let bloody_fast_win = BattleStarTelemetry {
            is_win: true,
            rounds: 4,
            ally_total: 6,
            ally_alive: 3,
            ally_dead: 3,
            ally_hp_bps: 4_000,
            enemy_dmg_bps: 10_000,
        };
        // Win (bit0=1) + <=5 rounds (bit2=1), failed <=2 dead (bit1=0) => 0b101 = 5 (2 stars)
        assert_eq!(evaluate_stage_stars(200_101, &bloody_fast_win), (0b101, 2));

        // Normal Copy (100101): [101=win, 102=<=1 dead, 103=0 dead]
        assert_eq!(evaluate_stage_stars(100_101, &slow_win), (0b011, 2));
        assert_eq!(evaluate_stage_stars(100_101, &bloody_fast_win), (0b001, 1));
    }

    #[test]
    fn parse_zlib_client_fight_report_extracts_exact_rounds_and_alive_count() {
        let report = DtoValue::map([
            ("appraisal", DtoValue::from(50u32)),
            ("round", DtoValue::from(6u32)),
            (
                "heroResoultInfo",
                DtoValue::array([DtoValue::map([(
                    "team1",
                    DtoValue::array([
                        DtoValue::map([
                            ("hid", DtoValue::from(1u64)),
                            ("curHp", DtoValue::from(500i64)),
                            ("costHp", DtoValue::from(500i64)),
                        ]),
                        DtoValue::map([
                            ("hid", DtoValue::from(2u64)),
                            ("curHp", DtoValue::from(0i64)),
                            ("costHp", DtoValue::from(1000i64)),
                        ]),
                        DtoValue::map([
                            ("hid", DtoValue::from(3u64)),
                            ("curHp", DtoValue::from(1000i64)),
                            ("costHp", DtoValue::from(0i64)),
                        ]),
                    ]),
                )])]),
            ),
        ]);
        let blob = encode_zlib_amf3(&report);
        let tele = parse_client_fight_report_telemetry(&blob).expect("telemetry");
        assert!(tele.is_win);
        assert_eq!(tele.rounds, 6);
        assert_eq!(
            (tele.ally_total, tele.ally_alive, tele.ally_dead),
            (3, 2, 1)
        );
        assert_eq!(tele.ally_hp_bps, 5_000);
        // On Elite Copy: win (bit0) + <=2 dead (bit1), failed <=5 rounds (bit2) => 0b011
        assert_eq!(evaluate_stage_stars(200_101, &tele), (0b011, 2));
        // On Liệt Truyện: win (bit0), failed <=5 rounds (bit1), failed >=6 alive (bit2) => 0b001
        assert_eq!(evaluate_stage_stars(700_101, &tele), (0b001, 1));
    }
}
