#![forbid(unsafe_code)]
//! Authentic progression, advance, star, quality-tier, and fragment-compose
//! cost tables packed from official OMG3Q SQLite databases.

use std::collections::HashMap;
use std::io::Read;
use std::sync::OnceLock;

const PROGRESSION_COSTS_ZLIB: &[u8] = include_bytes!("data/progression_costs.tsv.zlib");

/// Single progression step cost extracted from official DB tables.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct ProgressionStep {
    /// Material `(item_template_id, qty)` pairs consumed by this step.
    pub items: Vec<(u32, u32)>,
    /// Copper (silver) consumed by this step.
    pub copper: u64,
    /// Gold (Yuanbao) consumed by this step.
    pub gold: u64,
    /// Extra costs: duplicate `(hero_tid, qty)` for `hero_upgrade`/`hero_awake`,
    /// or `(currency_type, qty)` for `starsoul_node`.
    pub extra: Vec<(u32, u32)>,
}

/// Schedule metadata mapping a `(is_tm, kind, key)` to an interned step list.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ScheduleMeta {
    pub sched_id: u32,
    pub max_step: u32,
    pub next_tid: u32,
    pub univ_ratio: u32,
}

/// Hero evolution and upgrade metadata from `hero.db::hero` / `timeMachine_hero.db`.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub struct HeroMeta {
    pub base_htid: u32,
    pub upgrade_steps: u32,
    pub red_id: u32,
    pub gold_id: u32,
    pub dark_gold_id: u32,
    pub purple_gold_id: u32,
    pub color_gold_id: u32,
    pub tray_gold_id: u32,
    pub gild_gold_id: u32,
    pub iron_gold_id: u32,
}

impl HeroMeta {
    /// Target evolved `htid` when completing the given quality tier.
    #[must_use]
    pub fn tier_target_htid(&self, tier_tag: &str) -> Option<u32> {
        let tid = match tier_tag {
            "Red" => self.red_id,
            "Gold" => self.gold_id,
            "DarkGold" => self.dark_gold_id,
            "PurpleGold" => self.purple_gold_id,
            "ColorGold" => self.color_gold_id,
            "TrayGold" | "NirvanaGold" => self.tray_gold_id,
            "GildGold" => self.gild_gold_id,
            "IronGold" => self.iron_gold_id,
            _ => 0,
        };
        (tid > 0).then_some(tid)
    }
}

/// Brochure Strategy configuration from `brochure.db::brochure_strategy`.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct BrochureStrategyConfig {
    pub strengthen_add: [u32; 5],
    pub strengthen_max_value: Vec<[u32; 5]>,
    pub strengthen_cost: u32,
    pub upgrade_cost: Vec<u32>,
    pub upgrade_limit: u32,
}

impl Default for BrochureStrategyConfig {
    fn default() -> Self {
        Self {
            strengthen_add: [20, 20, 100, 20, 20],
            strengthen_max_value: vec![
                [500, 500, 2500, 500, 500],
                [760, 760, 3800, 760, 760],
                [1020, 1020, 5100, 1020, 1020],
                [1280, 1280, 6400, 1280, 1280],
            ],
            strengthen_cost: 1,
            upgrade_cost: vec![150, 215, 300],
            upgrade_limit: 4,
        }
    }
}

/// Loaded singleton containing all authentic progression & fragment-compose tables.
#[derive(Debug)]
pub struct ProgressionCostsDb {
    frags: HashMap<(bool, u32), (u32, u32)>,
    hero_meta: HashMap<(bool, u32), HeroMeta>,
    hero_star: HashMap<u32, Vec<u32>>,
    schedules: Vec<Vec<ProgressionStep>>,
    smap: HashMap<(bool, String, u32), ScheduleMeta>,
    brochure_strategy: BrochureStrategyConfig,
}

static DB: OnceLock<ProgressionCostsDb> = OnceLock::new();

/// Access the lazily decompressed authentic progression cost database.
#[must_use]
pub fn progression_costs_db() -> &'static ProgressionCostsDb {
    DB.get_or_init(ProgressionCostsDb::load)
}

fn parse_pairs(s: &str) -> Vec<(u32, u32)> {
    if s.is_empty() {
        return Vec::new();
    }
    s.split(',')
        .filter_map(|tok| {
            let (a, b) = tok.split_once(':')?;
            let id = a.parse::<u32>().ok()?;
            let qty = b.parse::<u32>().ok()?;
            (id > 0 && qty > 0).then_some((id, qty))
        })
        .collect()
}

fn parse_schedule(raw: &str) -> Vec<ProgressionStep> {
    raw.split(';')
        .map(|step_s| {
            let mut parts = step_s.split('|');
            let items = parse_pairs(parts.next().unwrap_or(""));
            let copper = parts
                .next()
                .and_then(|v| v.parse::<u64>().ok())
                .unwrap_or(0);
            let gold = parts
                .next()
                .and_then(|v| v.parse::<u64>().ok())
                .unwrap_or(0);
            let extra = parse_pairs(parts.next().unwrap_or(""));
            ProgressionStep {
                items,
                copper,
                gold,
                extra,
            }
        })
        .collect()
}

fn parse_five_u32(raw: &str) -> [u32; 5] {
    let mut out = [0u32; 5];
    for (slot, val) in out.iter_mut().zip(raw.split('|')) {
        *slot = val.trim().parse::<u32>().unwrap_or(0);
    }
    out
}

impl ProgressionCostsDb {
    fn load() -> Self {
        let mut decoder = flate2::read::ZlibDecoder::new(PROGRESSION_COSTS_ZLIB);
        let mut raw = String::new();
        decoder
            .read_to_string(&mut raw)
            .expect("valid progression_costs.tsv.zlib");

        let mut frags = HashMap::with_capacity(2048);
        let mut hero_meta = HashMap::with_capacity(1200);
        let mut hero_star = HashMap::with_capacity(16);
        let mut schedules: Vec<Vec<ProgressionStep>> = Vec::with_capacity(2500);
        let mut smap = HashMap::with_capacity(24_000);
        let mut brochure_strategy = BrochureStrategyConfig::default();

        for line in raw.lines() {
            let mut cols = line.split('\t');
            let Some(tag) = cols.next() else { continue };
            match tag {
                "FRAG" => {
                    let is_tm = cols.next() == Some("1");
                    let fid = cols.next().and_then(|v| v.parse::<u32>().ok()).unwrap_or(0);
                    let aim = cols.next().and_then(|v| v.parse::<u32>().ok()).unwrap_or(0);
                    let cnt = cols.next().and_then(|v| v.parse::<u32>().ok()).unwrap_or(0);
                    if fid > 0 {
                        frags.insert((is_tm, fid), (aim, cnt));
                    }
                }
                "HMETA" => {
                    let is_tm = cols.next() == Some("1");
                    let htid = cols.next().and_then(|v| v.parse::<u32>().ok()).unwrap_or(0);
                    let base_htid = cols
                        .next()
                        .and_then(|v| v.parse::<u32>().ok())
                        .unwrap_or(htid);
                    let upgrade_steps =
                        cols.next().and_then(|v| v.parse::<u32>().ok()).unwrap_or(0);
                    let mut t = [0u32; 8];
                    for slot in &mut t {
                        *slot = cols.next().and_then(|v| v.parse::<u32>().ok()).unwrap_or(0);
                    }
                    if htid > 0 {
                        hero_meta.insert(
                            (is_tm, htid),
                            HeroMeta {
                                base_htid,
                                upgrade_steps,
                                red_id: t[0],
                                gold_id: t[1],
                                dark_gold_id: t[2],
                                purple_gold_id: t[3],
                                color_gold_id: t[4],
                                tray_gold_id: t[5],
                                gild_gold_id: t[6],
                                iron_gold_id: t[7],
                            },
                        );
                    }
                }
                "HSTAR" => {
                    let pos = cols.next().and_then(|v| v.parse::<u32>().ok()).unwrap_or(0);
                    let qtys: Vec<u32> = cols
                        .next()
                        .unwrap_or("")
                        .split(',')
                        .filter_map(|v| v.parse::<u32>().ok())
                        .collect();
                    if pos > 0 && !qtys.is_empty() {
                        hero_star.insert(pos, qtys);
                    }
                }
                "BSTRAT" => {
                    let add_s = cols.next().unwrap_or("");
                    let max_s = cols.next().unwrap_or("");
                    let scost_s = cols.next().unwrap_or("");
                    let up_s = cols.next().unwrap_or("");
                    let ulim = cols.next().and_then(|v| v.parse::<u32>().ok()).unwrap_or(4);
                    let first_add = add_s
                        .replace("\\~", "~")
                        .split('~')
                        .next()
                        .unwrap_or("")
                        .to_owned();
                    let scost = scost_s
                        .replace("\\~", "~")
                        .split('~')
                        .next()
                        .and_then(|v| v.trim().parse::<u32>().ok())
                        .unwrap_or(1);
                    let max_vals: Vec<[u32; 5]> = max_s
                        .replace("\\~", "~")
                        .split('~')
                        .filter(|s| !s.is_empty())
                        .map(parse_five_u32)
                        .collect();
                    let up_costs: Vec<u32> = up_s
                        .replace("\\~", "~")
                        .split('~')
                        .filter_map(|s| s.trim().parse::<u32>().ok())
                        .collect();
                    brochure_strategy = BrochureStrategyConfig {
                        strengthen_add: parse_five_u32(&first_add),
                        strengthen_max_value: if max_vals.is_empty() {
                            BrochureStrategyConfig::default().strengthen_max_value
                        } else {
                            max_vals
                        },
                        strengthen_cost: scost.max(1),
                        upgrade_cost: if up_costs.is_empty() {
                            BrochureStrategyConfig::default().upgrade_cost
                        } else {
                            up_costs
                        },
                        upgrade_limit: ulim.max(1),
                    };
                }
                "SCHED" => {
                    let sid = cols
                        .next()
                        .and_then(|v| v.parse::<usize>().ok())
                        .unwrap_or(0);
                    let body = cols.next().unwrap_or("");
                    let parsed = parse_schedule(body);
                    if sid == schedules.len() {
                        schedules.push(parsed);
                    } else {
                        if sid >= schedules.len() {
                            schedules.resize_with(sid + 1, Vec::new);
                        }
                        schedules[sid] = parsed;
                    }
                }
                "SMAP" => {
                    let is_tm = cols.next() == Some("1");
                    let kind = cols.next().unwrap_or("").to_owned();
                    let key = cols.next().and_then(|v| v.parse::<u32>().ok()).unwrap_or(0);
                    let sched_id = cols.next().and_then(|v| v.parse::<u32>().ok()).unwrap_or(0);
                    let max_step = cols.next().and_then(|v| v.parse::<u32>().ok()).unwrap_or(0);
                    let next_tid = cols.next().and_then(|v| v.parse::<u32>().ok()).unwrap_or(0);
                    let univ_ratio = cols.next().and_then(|v| v.parse::<u32>().ok()).unwrap_or(0);
                    smap.insert(
                        (is_tm, kind, key),
                        ScheduleMeta {
                            sched_id,
                            max_step,
                            next_tid,
                            univ_ratio,
                        },
                    );
                }
                _ => {}
            }
        }

        Self {
            frags,
            hero_meta,
            hero_star,
            schedules,
            smap,
            brochure_strategy,
        }
    }

    /// Look up fragment/soul/gem compose recipe `(target_tid, need_count)`.
    /// Returns `Some((0, 0))` when a max-level gem/soul explicitly cannot be composed further.
    #[must_use]
    pub fn frag_recipe(&self, is_tm: bool, frag_tid: u32) -> Option<(u32, u32)> {
        self.frags.get(&(is_tm, frag_tid)).copied().or_else(|| {
            is_tm
                .then(|| self.frags.get(&(false, frag_tid)).copied())
                .flatten()
        })
    }

    /// Look up hero evolution/upgrade metadata.
    #[must_use]
    pub fn hero_meta(&self, is_tm: bool, htid: u32) -> Option<HeroMeta> {
        self.hero_meta.get(&(is_tm, htid)).copied().or_else(|| {
            is_tm
                .then(|| self.hero_meta.get(&(false, htid)).copied())
                .flatten()
        })
    }

    /// Resolve any evolved hero `htid` (Gold/DarkGold/.../IronGold) back to its base `htid`.
    #[must_use]
    pub fn hero_base_htid(&self, is_tm: bool, htid: u32) -> u32 {
        self.hero_meta(is_tm, htid)
            .map(|m| m.base_htid)
            .unwrap_or(htid)
    }

    /// Look up exact Star Map (`herostar.levelUp`) cost in Star Souls (`15005`) for `(pos 1..=8, level 0..200)`.
    #[must_use]
    pub fn hero_star_cost(&self, pos: u32, cur_level: u32) -> Option<u32> {
        let row = self
            .hero_star
            .get(&pos)
            .or_else(|| self.hero_star.get(&1))?;
        let idx = usize::try_from(cur_level).ok()?;
        let qty = *row.get(idx)?;
        (qty > 0).then_some(qty)
    }

    /// Look up schedule metadata & step slice for `(is_tm, kind, key)`.
    #[must_use]
    pub fn schedule(
        &self,
        is_tm: bool,
        kind: &str,
        key: u32,
    ) -> Option<(ScheduleMeta, &[ProgressionStep])> {
        let meta = self
            .smap
            .get(&(is_tm, kind.to_owned(), key))
            .or_else(|| {
                is_tm
                    .then(|| self.smap.get(&(false, kind.to_owned(), key)))
                    .flatten()
            })
            .copied()?;
        let steps = self.schedules.get(meta.sched_id as usize)?.as_slice();
        Some((meta, steps))
    }

    /// Look up a single step `(meta, step)` at 0-based `step_idx`.
    #[must_use]
    pub fn step(
        &self,
        is_tm: bool,
        kind: &str,
        key: u32,
        step_idx: u32,
    ) -> Option<(ScheduleMeta, &ProgressionStep)> {
        let (meta, steps) = self.schedule(is_tm, kind, key)?;
        let step = steps.get(step_idx as usize)?;
        Some((meta, step))
    }

    /// Look up a hero quality tier step (`Gold`..`IronGold`) for Mainline or TM, regular or protag.
    #[must_use]
    pub fn hero_tier_step(
        &self,
        is_tm: bool,
        is_protag: bool,
        tier_tag: &str,
        step_idx: u32,
    ) -> Option<(ScheduleMeta, &ProgressionStep)> {
        let norm = if tier_tag == "NirvanaGold" {
            "TrayGold"
        } else {
            tier_tag
        };
        let kind = format!("hero_tier_{norm}");
        let key = u32::from(is_protag);
        self.step(is_tm, &kind, key, step_idx)
            .or_else(|| self.step(is_tm, &kind, 0, step_idx))
    }

    /// Look up an item quality tier step (`Red`..`IronGold`) for a concrete `item_template_id`,
    /// with automatic fallback to shared `treasure_tier_*`, `jewel_tier_*`, `brochure_tier_DarkGold`.
    #[must_use]
    pub fn item_tier_step(
        &self,
        is_tm: bool,
        item_category: &str,
        tier_tag: &str,
        item_tid: u32,
        step_idx: u32,
    ) -> Option<(ScheduleMeta, &ProgressionStep)> {
        let norm = if tier_tag == "NirvanaGold" {
            "TrayGold"
        } else {
            tier_tag
        };
        let kind = format!("tier_{norm}");
        if let Some(found) = self.step(is_tm, &kind, item_tid, step_idx) {
            return Some(found);
        }
        // Fallback to shared tables for Treasure / Awake (Jewel) / Brochure DarkGold & PurpleGold
        match (item_category, norm) {
            ("Treasure", "DarkGold" | "PurpleGold") => {
                // Horse (type 5) = even/182..188 series or default 5; Book (type 6) = 191..199 series
                let is_book = (item_tid / 1000) % 10 >= 9 || (190_000..200_000).contains(&item_tid);
                let key = if is_book { 6 } else { 5 };
                self.step(is_tm, &format!("treasure_tier_{norm}"), key, step_idx)
            }
            ("Awake", "DarkGold" | "PurpleGold") => {
                self.step(is_tm, &format!("jewel_tier_{norm}"), 0, step_idx)
            }
            ("Brochure", "DarkGold") => self.step(is_tm, "brochure_tier_DarkGold", 0, step_idx),
            _ => None,
        }
    }

    /// Brochure Strategy configuration from `brochure.db::brochure_strategy`.
    #[must_use]
    pub fn brochure_strategy(&self) -> &BrochureStrategyConfig {
        &self.brochure_strategy
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn spot_check_authentic_progression_tables() {
        let db = progression_costs_db();

        // Fragment recipes
        assert_eq!(db.frag_recipe(false, 50101), Some((101, 160)));
        assert_eq!(db.frag_recipe(false, 3113001), Some((113001, 20)));
        assert_eq!(db.frag_recipe(false, 3304001), Some((304001, 10)));
        assert_eq!(db.frag_recipe(false, 1100101), Some((1100201, 2)));
        assert_eq!(db.frag_recipe(false, 4100101), Some((4100102, 3)));
        assert_eq!(db.frag_recipe(false, 4100108), Some((0, 0)));
        assert_eq!(db.frag_recipe(false, 3430001), Some((430001, 10)));
        assert_eq!(db.frag_recipe(false, 400181001), Some((181001, 5)));

        // Hero star (1,600 cells: pos 1..8 x lv 0..199)
        assert_eq!(db.hero_star_cost(1, 0), Some(1));
        assert_eq!(db.hero_star_cost(8, 199), Some(1032));

        // Spirit toRed = 10043 x 1000 + 500 Gold
        let (_, sp_red) = db
            .item_tier_step(false, "Spirit", "Red", 204001, 0)
            .unwrap();
        assert_eq!(sp_red.items, vec![(10043, 1000)]);
        assert_eq!(sp_red.gold, 500);
        assert_eq!(sp_red.copper, 0);

        // Jewel toRed = dup + 10028 + 5000 Gold (0 in TM)
        let (_, jw_red) = db.item_tier_step(false, "Awake", "Red", 305010, 0).unwrap();
        assert_eq!(jw_red.gold, 5000);
        assert!(jw_red.items.contains(&(305010, 45)));
        assert!(jw_red.items.contains(&(10028, 150)));

        // GodArm upgrade step 0
        let (ga_meta, ga_s0) = db.step(false, "godarm_upgrade", 500301, 0).unwrap();
        assert_eq!(ga_meta.max_step, 10);
        assert_eq!(ga_s0.items, vec![(500301, 1), (19008, 360)]);
        assert_eq!(ga_s0.copper, 100_000);

        // Pet break step 0 (0 Copper!)
        let (_, pet_b0) = db.step(false, "pet_break", 450001, 0).unwrap();
        assert_eq!(pet_b0.items, vec![(10037, 400), (450001, 4)]);
        assert_eq!(pet_b0.copper, 0);

        // Brochure strategy
        let bs = db.brochure_strategy();
        assert_eq!(bs.strengthen_add, [20, 20, 100, 20, 20]);
        assert_eq!(bs.strengthen_cost, 1);
        assert_eq!(bs.upgrade_limit, 4);
    }
}
