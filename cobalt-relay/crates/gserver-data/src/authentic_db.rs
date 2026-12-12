//! Full authentic OMG 3Q (`vnsg2`) static game database tables unpacked from `gserver_tables.bin.z`.

use std::collections::BTreeMap;
use std::sync::{LazyLock, OnceLock};

use crate::bt_row::RewardTriple;

#[inline]
fn split_tabs<const N: usize>(line: &str) -> Option<[&str; N]> {
    let mut it = line.split('\t');
    let mut out = [""; N];
    for slot in &mut out {
        *slot = it.next()?;
    }
    Some(out)
}

/// Raw reward triple parsed from Babeltime `type|id|qty` strings.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct AuthenticRewardTriple {
    pub rtype: u32,
    pub id: u32,
    pub qty: u64,
}

impl From<RewardTriple> for AuthenticRewardTriple {
    #[inline]
    fn from(value: RewardTriple) -> Self {
        Self {
            rtype: value.reward_type,
            id: value.template_id,
            qty: value.count,
        }
    }
}

impl From<&RewardTriple> for AuthenticRewardTriple {
    #[inline]
    fn from(value: &RewardTriple) -> Self {
        Self::from(*value)
    }
}

/// Parses a Babeltime `\~`-separated list of `type|id|qty` reward triples.
pub fn parse_reward_triples(raw: &str) -> Vec<AuthenticRewardTriple> {
    raw.split(r"\~")
        .filter_map(|part| {
            let t = part.trim();
            if t.is_empty() {
                return None;
            }
            let mut it = t.split('|');
            let rt = it.next()?.trim().parse::<u32>().ok()?;
            let id = it
                .next()
                .and_then(|s| s.trim().parse::<u32>().ok())
                .unwrap_or(0);
            let qty = it
                .next()
                .and_then(|s| s.trim().parse::<u64>().ok())
                .unwrap_or(0);
            (rt > 0 && qty > 0).then_some(AuthenticRewardTriple { rtype: rt, id, qty })
        })
        .collect()
}

fn parse_u32_csv(raw: &str) -> Vec<u32> {
    raw.split(',')
        .filter_map(|s| s.trim().parse::<u32>().ok())
        .filter(|&v| v > 0)
        .collect()
}

fn parse_monster_pairs(raw: &str) -> Vec<(u32, u8)> {
    let mut out = Vec::new();
    for token in raw.split(',') {
        let t = token.trim();
        if t.is_empty() {
            continue;
        }
        let mut it = t.split(':');
        let Some(mid) = it.next().and_then(|s| s.parse::<u32>().ok()) else {
            continue;
        };
        let pos = it
            .next()
            .and_then(|s| s.parse::<u8>().ok())
            .unwrap_or(out.len() as u8 % 6);
        if mid > 0 {
            out.push((mid, pos.min(5)));
        }
    }
    out
}

#[derive(Debug, Clone)]
pub struct AuthenticHeroRow {
    pub htid: u32,
    pub country: u8,
    pub quality: u8,
    pub qualification: u16,
    pub exp_id: u32,
    pub com_atk: u32,
    pub angry_atk: u32,
    pub base_hp: u32,
    pub base_atk: u32,
    pub base_pdef: u32,
    pub base_mdef: u32,
    pub frag_id: u32,
    pub frag_cnt: u16,
    pub name: String,
}

#[derive(Debug, Clone)]
pub struct AuthenticItemRow {
    pub tid: u32,
    pub table: String,
    pub quality: u8,
    pub top_limit: u32,
    pub sell_price: u32,
}

struct PrecomputedAuthenticExp {
    curve_ref: &'static AuthenticExpCurve,
    cum_by_end: Vec<u64>,
    next_zero: Vec<u32>,
}

#[derive(Debug, Clone)]
pub struct AuthenticExpCurve {
    pub curve_id: u32,
    pub exp_by_level: Vec<u64>,
}

impl AuthenticExpCurve {
    #[inline]
    fn precomputed(&self) -> Option<&'static PrecomputedAuthenticExp> {
        let entry = EXP_PRECOMPUTED_DB.get(&self.curve_id)?;
        std::ptr::eq(self, entry.curve_ref).then_some(entry)
    }

    pub fn max_level(&self) -> u32 {
        self.exp_by_level.len().saturating_sub(1) as u32
    }

    pub fn next_level_need_exp(&self, current_level: u32) -> u64 {
        self.exp_by_level
            .get(current_level as usize)
            .copied()
            .unwrap_or(0)
    }

    pub fn total_exp_for_level(&self, target_level: u32) -> u64 {
        if target_level <= 1 || self.exp_by_level.is_empty() {
            return 0;
        }
        let end = (target_level as usize - 1).min(self.exp_by_level.len().saturating_sub(1));
        if let Some(pre) = self.precomputed() {
            return pre.cum_by_end[end];
        }
        self.exp_by_level[..=end]
            .iter()
            .fold(0u64, |acc, &v| acc.saturating_add(v))
    }

    pub fn level_from_total_exp(&self, total_exp: u64, old_level: u32) -> u32 {
        let mut lv = old_level.max(1);
        let max_lv = self.max_level().max(1);
        if lv >= max_lv {
            return lv;
        }
        if let Some(pre) = self.precomputed() {
            let start_idx = lv as usize;
            if start_idx >= pre.next_zero.len() {
                return lv;
            }
            let eff_end = pre.next_zero[start_idx] as usize;
            if eff_end <= start_idx {
                return lv;
            }
            let gain = pre.cum_by_end[start_idx..eff_end].partition_point(|&need| need <= total_exp)
                as u32;
            return lv + gain;
        }

        let mut cum = if lv == 1 {
            self.exp_by_level.first().copied().unwrap_or(0)
        } else {
            self.total_exp_for_level(lv)
        };
        while lv < max_lv {
            let step = self.next_level_need_exp(lv);
            if step == 0 {
                break;
            }
            let next_total = cum.saturating_add(step);
            if total_exp < next_total {
                break;
            }
            cum = next_total;
            lv += 1;
        }
        lv
    }
}

#[derive(Debug, Clone)]
pub struct AuthenticVipRow {
    pub vip: u32,
    pub recharge_req: u32,
    pub gift_price: u32,
    pub buy_stamina_limit: u32,
    pub buy_coin_limit: u32,
    pub copy_reset_limit: u32,
    pub hero_bag_add: u32,
    pub arm_bag_add: u32,
    pub treasure_bag_add: u32,
    pub vip_gift: Vec<AuthenticRewardTriple>,
}

#[derive(Debug, Clone)]
pub struct AuthenticStageRow {
    pub stage_id: u32,
    pub is_tm: bool,
    pub stamina_cost: u32,
    pub copper_base: u32,
    pub copper_lv: u32,
    pub exp_lv: u32,
    pub show_loops: Vec<u32>,
    pub drop_hero_equip: Vec<u32>,
    pub box_reward: Vec<AuthenticRewardTriple>,
}

#[derive(Debug, Clone)]
pub struct AuthenticChapterRow {
    pub chapter_id: u32,
    pub is_tm: bool,
    pub reward_1: Vec<AuthenticRewardTriple>,
    pub reward_2: Vec<AuthenticRewardTriple>,
    pub reward_3: Vec<AuthenticRewardTriple>,
    pub first_pass_reward: Vec<AuthenticRewardTriple>,
}

#[derive(Debug, Clone)]
pub struct AuthenticDiscoverCityRow {
    pub city_id: u32,
    pub boss_id: u32,
    pub boss_name: String,
    pub first_reward: Vec<AuthenticRewardTriple>,
    pub pass_reward: Vec<AuthenticRewardTriple>,
    pub reward_scan: Vec<AuthenticRewardTriple>,
    pub boss_monsters: Vec<(u32, u8)>,
}

#[derive(Debug, Clone)]
pub struct AuthenticModeRow {
    pub kind: String,
    pub id: u32,
    pub extra: String,
    pub monsters: Vec<(u32, u8)>,
    pub rewards: Vec<AuthenticRewardTriple>,
}

#[derive(Debug, Clone, Copy)]
pub struct AuthenticRaffleEntry {
    pub htid: u32,
    pub quality: u8,
    pub country: u8,
    pub weight: u32,
}

static HEROES_DB: OnceLock<BTreeMap<u32, AuthenticHeroRow>> = OnceLock::new();
static ITEMS_DB: OnceLock<BTreeMap<u32, AuthenticItemRow>> = OnceLock::new();
static EXP_DB: OnceLock<BTreeMap<u32, AuthenticExpCurve>> = OnceLock::new();
static VIP_DB: OnceLock<BTreeMap<u32, AuthenticVipRow>> = OnceLock::new();
static STAGES_DB: OnceLock<BTreeMap<(bool, u32), AuthenticStageRow>> = OnceLock::new();
static CHAPTERS_DB: OnceLock<BTreeMap<(bool, u32), AuthenticChapterRow>> = OnceLock::new();
static DISCOVER_DB: OnceLock<BTreeMap<u32, AuthenticDiscoverCityRow>> = OnceLock::new();
static MODES_DB: OnceLock<BTreeMap<(String, u32), AuthenticModeRow>> = OnceLock::new();
static RAFFLE_DB: OnceLock<BTreeMap<String, Vec<AuthenticRaffleEntry>>> = OnceLock::new();

static EXP_PRECOMPUTED_DB: LazyLock<BTreeMap<u32, PrecomputedAuthenticExp>> = LazyLock::new(|| {
    let mut m = BTreeMap::new();
    for (&curve_id, curve) in authentic_exp_curves() {
        let len = curve.exp_by_level.len();
        let mut cum_by_end = Vec::with_capacity(len);
        let mut acc = 0u64;
        for &v in &curve.exp_by_level {
            acc = acc.saturating_add(v);
            cum_by_end.push(acc);
        }
        let cap = len.saturating_sub(1);
        let mut next_zero = vec![cap as u32; len];
        for i in (0..len).rev() {
            if i >= cap || curve.exp_by_level[i] == 0 {
                next_zero[i] = i as u32;
            } else if i + 1 < cap {
                next_zero[i] = next_zero[i + 1];
            } else {
                next_zero[i] = cap as u32;
            }
        }
        m.insert(
            curve_id,
            PrecomputedAuthenticExp {
                curve_ref: curve,
                cum_by_end,
                next_zero,
            },
        );
    }
    m
});

type ModesByKindMap = BTreeMap<&'static str, Vec<(u32, &'static AuthenticModeRow)>>;

static MODES_BY_KIND: LazyLock<ModesByKindMap> = LazyLock::new(|| {
    let mut m: ModesByKindMap = BTreeMap::new();
    for ((kind, id), row) in authentic_modes() {
        m.entry(kind.as_str()).or_default().push((*id, row));
    }
    m
});

struct ArenaRankIndex {
    ranges: Vec<(u32, u32, &'static AuthenticModeRow)>,
    fallback: Option<&'static AuthenticModeRow>,
    sorted_disjoint: bool,
}

static ARENA_RANK_INDEX: LazyLock<ArenaRankIndex> = LazyLock::new(|| {
    let mut ranges: Vec<(u32, u32, &'static AuthenticModeRow)> = Vec::new();
    let mut fallback: Option<&'static AuthenticModeRow> = None;
    if let Some(rows) = MODES_BY_KIND.get("arena_rank") {
        for &(_, row) in rows {
            fallback = Some(row);
            if let Some((lo, hi)) = row
                .extra
                .split_once('-')
                .and_then(|(a, b)| Some((a.parse::<u32>().ok()?, b.parse::<u32>().ok()?)))
            {
                ranges.push((lo, hi, row));
            }
        }
    }
    let sorted_disjoint =
        ranges.iter().all(|&(lo, hi, _)| lo <= hi) && ranges.windows(2).all(|w| w[0].1 < w[1].0);
    ArenaRankIndex {
        ranges,
        fallback,
        sorted_disjoint,
    }
});

fn parse_heroes(raw: &str) -> BTreeMap<u32, AuthenticHeroRow> {
    let mut m = BTreeMap::new();
    for line in raw.lines().skip(1) {
        if let Some(p) = split_tabs::<14>(line) {
            if let Ok(htid) = p[0].parse::<u32>() {
                m.insert(
                    htid,
                    AuthenticHeroRow {
                        htid,
                        country: p[1].parse().unwrap_or(0),
                        quality: p[2].parse().unwrap_or(1),
                        qualification: p[3].parse().unwrap_or(10),
                        exp_id: p[4].parse().unwrap_or(5),
                        com_atk: p[5].parse().unwrap_or(0),
                        angry_atk: p[6].parse().unwrap_or(0),
                        base_hp: p[7].parse().unwrap_or(0),
                        base_atk: p[8].parse().unwrap_or(0),
                        base_pdef: p[9].parse().unwrap_or(0),
                        base_mdef: p[10].parse().unwrap_or(0),
                        frag_id: p[11].parse().unwrap_or(0),
                        frag_cnt: p[12].parse().unwrap_or(0),
                        name: p[13].to_owned(),
                    },
                );
            }
        }
    }
    m
}

fn parse_items(raw: &str) -> BTreeMap<u32, AuthenticItemRow> {
    let mut m = BTreeMap::new();
    for line in raw.lines().skip(1) {
        if let Some(p) = split_tabs::<5>(line) {
            if let Ok(tid) = p[0].parse::<u32>() {
                m.insert(
                    tid,
                    AuthenticItemRow {
                        tid,
                        table: p[1].to_owned(),
                        quality: p[2].parse().unwrap_or(1),
                        top_limit: p[3].parse().unwrap_or(9999),
                        sell_price: p[4].parse().unwrap_or(0),
                    },
                );
            }
        }
    }
    m
}

fn parse_exp_curves(raw: &str) -> BTreeMap<u32, AuthenticExpCurve> {
    let mut m = BTreeMap::new();
    for line in raw.lines().skip(1) {
        if let Some((id_s, vals_s)) = line.split_once('\t') {
            if let Ok(curve_id) = id_s.parse::<u32>() {
                let exp_by_level = vals_s
                    .split(',')
                    .map(|s| s.trim().parse::<u64>().unwrap_or(0))
                    .collect();
                m.insert(
                    curve_id,
                    AuthenticExpCurve {
                        curve_id,
                        exp_by_level,
                    },
                );
            }
        }
    }
    m
}

fn parse_vips(raw: &str) -> BTreeMap<u32, AuthenticVipRow> {
    let mut m = BTreeMap::new();
    for line in raw.lines().skip(1) {
        if let Some(p) = split_tabs::<10>(line) {
            if let Ok(vip) = p[0].parse::<u32>() {
                m.insert(
                    vip,
                    AuthenticVipRow {
                        vip,
                        recharge_req: p[1].parse().unwrap_or(0),
                        gift_price: p[2].parse().unwrap_or(0),
                        buy_stamina_limit: p[3].parse().unwrap_or(5),
                        buy_coin_limit: p[4].parse().unwrap_or(5),
                        copy_reset_limit: p[5].parse().unwrap_or(1),
                        hero_bag_add: p[6].parse().unwrap_or(0),
                        arm_bag_add: p[7].parse().unwrap_or(0),
                        treasure_bag_add: p[8].parse().unwrap_or(0),
                        vip_gift: parse_reward_triples(p[9]),
                    },
                );
            }
        }
    }
    m
}

fn parse_stages(raw: &str) -> BTreeMap<(bool, u32), AuthenticStageRow> {
    let mut m = BTreeMap::new();
    for line in raw.lines().skip(1) {
        if let Some(p) = split_tabs::<9>(line) {
            if let Ok(stage_id) = p[0].parse::<u32>() {
                let is_tm = p[1] == "1";
                m.insert(
                    (is_tm, stage_id),
                    AuthenticStageRow {
                        stage_id,
                        is_tm,
                        stamina_cost: p[2].parse().unwrap_or(5),
                        copper_base: p[3].parse().unwrap_or(190),
                        copper_lv: p[4].parse().unwrap_or(30),
                        exp_lv: p[5].parse().unwrap_or(20),
                        show_loops: parse_u32_csv(p[6]),
                        drop_hero_equip: parse_u32_csv(p[7]),
                        box_reward: parse_reward_triples(p[8]),
                    },
                );
            }
        }
    }
    m
}

fn parse_chapters(raw: &str) -> BTreeMap<(bool, u32), AuthenticChapterRow> {
    let mut m = BTreeMap::new();
    for line in raw.lines().skip(1) {
        if let Some(p) = split_tabs::<6>(line) {
            if let Ok(chapter_id) = p[0].parse::<u32>() {
                let is_tm = p[1] == "1";
                m.insert(
                    (is_tm, chapter_id),
                    AuthenticChapterRow {
                        chapter_id,
                        is_tm,
                        reward_1: parse_reward_triples(p[2]),
                        reward_2: parse_reward_triples(p[3]),
                        reward_3: parse_reward_triples(p[4]),
                        first_pass_reward: parse_reward_triples(p[5]),
                    },
                );
            }
        }
    }
    m
}

fn parse_discover(raw: &str) -> BTreeMap<u32, AuthenticDiscoverCityRow> {
    let mut m = BTreeMap::new();
    for line in raw.lines().skip(1) {
        if let Some(p) = split_tabs::<7>(line) {
            if let Ok(city_id) = p[0].parse::<u32>() {
                m.insert(
                    city_id,
                    AuthenticDiscoverCityRow {
                        city_id,
                        boss_id: p[1].parse().unwrap_or(1000 + city_id),
                        boss_name: p[2].to_owned(),
                        first_reward: parse_reward_triples(p[3]),
                        pass_reward: parse_reward_triples(p[4]),
                        reward_scan: parse_reward_triples(p[5]),
                        boss_monsters: parse_monster_pairs(p[6]),
                    },
                );
            }
        }
    }
    m
}

fn parse_modes(raw: &str) -> BTreeMap<(String, u32), AuthenticModeRow> {
    let mut m = BTreeMap::new();
    for line in raw.lines().skip(1) {
        if let Some(p) = split_tabs::<5>(line) {
            if let Ok(id) = p[1].parse::<u32>() {
                let kind = p[0].to_owned();
                m.insert(
                    (kind.clone(), id),
                    AuthenticModeRow {
                        kind,
                        id,
                        extra: p[2].to_owned(),
                        monsters: parse_monster_pairs(p[3]),
                        rewards: parse_reward_triples(p[4]),
                    },
                );
            }
        }
    }
    m
}

fn parse_raffle(raw: &str) -> BTreeMap<String, Vec<AuthenticRaffleEntry>> {
    let mut m: BTreeMap<String, Vec<AuthenticRaffleEntry>> = BTreeMap::new();
    for line in raw.lines().skip(1) {
        if let Some(p) = split_tabs::<5>(line) {
            if let Ok(htid) = p[1].parse::<u32>() {
                if crate::templates::is_valid_hero_htid(htid)
                    && !crate::combat_calc::is_qa_test_hero_htid(htid)
                {
                    m.entry(p[0].to_owned())
                        .or_default()
                        .push(AuthenticRaffleEntry {
                            htid,
                            quality: p[2].parse().unwrap_or(4),
                            country: p[3].parse().unwrap_or(1),
                            weight: p[4].parse().unwrap_or(100),
                        });
                }
            }
        }
    }
    m
}

pub(crate) struct AuthenticDbSections<'a> {
    pub heroes: &'a str,
    pub items: &'a str,
    pub exp_curves: &'a str,
    pub vip: &'a str,
    pub stages: &'a str,
    pub chapters: &'a str,
    pub discover: &'a str,
    pub modes: &'a str,
    pub raffle: &'a str,
}

pub(crate) fn hydrate_from_sections(sections: &AuthenticDbSections<'_>) {
    let _ = HEROES_DB.get_or_init(|| parse_heroes(sections.heroes));
    let _ = ITEMS_DB.get_or_init(|| parse_items(sections.items));
    let _ = EXP_DB.get_or_init(|| parse_exp_curves(sections.exp_curves));
    let _ = VIP_DB.get_or_init(|| parse_vips(sections.vip));
    let _ = STAGES_DB.get_or_init(|| parse_stages(sections.stages));
    let _ = CHAPTERS_DB.get_or_init(|| parse_chapters(sections.chapters));
    let _ = DISCOVER_DB.get_or_init(|| parse_discover(sections.discover));
    let _ = MODES_DB.get_or_init(|| parse_modes(sections.modes));
    let _ = RAFFLE_DB.get_or_init(|| parse_raffle(sections.raffle));
}

pub fn authentic_heroes() -> &'static BTreeMap<u32, AuthenticHeroRow> {
    if let Some(m) = HEROES_DB.get() {
        return m;
    }
    crate::ensure_core_tables_hydrated();
    HEROES_DB.get().expect("HEROES_DB hydrated")
}

pub fn authentic_hero(htid: u32) -> Option<&'static AuthenticHeroRow> {
    authentic_heroes().get(&htid)
}

pub fn authentic_items() -> &'static BTreeMap<u32, AuthenticItemRow> {
    if let Some(m) = ITEMS_DB.get() {
        return m;
    }
    crate::ensure_core_tables_hydrated();
    ITEMS_DB.get().expect("ITEMS_DB hydrated")
}

pub fn authentic_item(tid: u32) -> Option<&'static AuthenticItemRow> {
    authentic_items().get(&tid)
}

pub fn authentic_exp_curves() -> &'static BTreeMap<u32, AuthenticExpCurve> {
    if let Some(m) = EXP_DB.get() {
        return m;
    }
    crate::ensure_core_tables_hydrated();
    EXP_DB.get().expect("EXP_DB hydrated")
}

pub fn authentic_exp_curve(curve_id: u32) -> Option<&'static AuthenticExpCurve> {
    authentic_exp_curves().get(&curve_id)
}

pub fn authentic_vips() -> &'static BTreeMap<u32, AuthenticVipRow> {
    if let Some(m) = VIP_DB.get() {
        return m;
    }
    crate::ensure_core_tables_hydrated();
    VIP_DB.get().expect("VIP_DB hydrated")
}

pub fn authentic_vip(vip: u32) -> Option<&'static AuthenticVipRow> {
    authentic_vips().get(&vip)
}

pub fn authentic_stages() -> &'static BTreeMap<(bool, u32), AuthenticStageRow> {
    if let Some(m) = STAGES_DB.get() {
        return m;
    }
    crate::ensure_core_tables_hydrated();
    STAGES_DB.get().expect("STAGES_DB hydrated")
}

pub fn authentic_stage(stage_id: u32, is_tm: bool) -> Option<&'static AuthenticStageRow> {
    authentic_stages().get(&(is_tm, stage_id))
}

pub fn authentic_chapters() -> &'static BTreeMap<(bool, u32), AuthenticChapterRow> {
    if let Some(m) = CHAPTERS_DB.get() {
        return m;
    }
    crate::ensure_core_tables_hydrated();
    CHAPTERS_DB.get().expect("CHAPTERS_DB hydrated")
}

pub fn authentic_chapter(chapter_id: u32, is_tm: bool) -> Option<&'static AuthenticChapterRow> {
    authentic_chapters().get(&(is_tm, chapter_id))
}

pub fn authentic_discover_cities() -> &'static BTreeMap<u32, AuthenticDiscoverCityRow> {
    if let Some(m) = DISCOVER_DB.get() {
        return m;
    }
    crate::ensure_core_tables_hydrated();
    DISCOVER_DB.get().expect("DISCOVER_DB hydrated")
}

pub fn authentic_discover_city(city_id: u32) -> Option<&'static AuthenticDiscoverCityRow> {
    authentic_discover_cities().get(&city_id)
}

pub fn authentic_modes() -> &'static BTreeMap<(String, u32), AuthenticModeRow> {
    if let Some(m) = MODES_DB.get() {
        return m;
    }
    crate::ensure_core_tables_hydrated();
    MODES_DB.get().expect("MODES_DB hydrated")
}

#[inline]
pub fn authentic_mode(kind: &str, id: u32) -> Option<&'static AuthenticModeRow> {
    let rows = MODES_BY_KIND.get(kind)?;
    rows.binary_search_by_key(&id, |&(rid, _)| rid)
        .ok()
        .map(|idx| rows[idx].1)
}

pub fn authentic_arena_rank_reward(rank: u32) -> Option<&'static AuthenticModeRow> {
    let target = rank.max(1);
    let idx_data = &*ARENA_RANK_INDEX;
    if idx_data.sorted_disjoint {
        let pos = idx_data.ranges.partition_point(|&(lo, _, _)| lo <= target);
        if pos > 0 {
            let (lo, hi, row) = idx_data.ranges[pos - 1];
            if (lo..=hi).contains(&target) {
                return Some(row);
            }
        }
        return idx_data.fallback;
    }
    for &(lo, hi, row) in &idx_data.ranges {
        if (lo..=hi).contains(&target) {
            return Some(row);
        }
    }
    idx_data.fallback
}

pub fn authentic_raffle_pools() -> &'static BTreeMap<String, Vec<AuthenticRaffleEntry>> {
    if let Some(m) = RAFFLE_DB.get() {
        return m;
    }
    crate::ensure_core_tables_hydrated();
    RAFFLE_DB.get().expect("RAFFLE_DB hydrated")
}

fn pick_raffle_from(
    entries: &[AuthenticRaffleEntry],
    seed: u64,
    pred: impl Fn(&AuthenticRaffleEntry) -> bool,
) -> Option<AuthenticRaffleEntry> {
    let total: u64 = entries
        .iter()
        .filter(|e| pred(e))
        .map(|e| u64::from(e.weight.max(1)))
        .sum();
    if total == 0 {
        return None;
    }
    let mut roll = seed % total;
    for &e in entries.iter().filter(|e| pred(e)) {
        let w = u64::from(e.weight.max(1));
        if roll < w {
            return Some(e);
        }
        roll -= w;
    }
    entries.iter().rev().find(|e| pred(e)).copied()
}

pub fn pick_authentic_raffle_hero(
    pool_name: &str,
    country_filter: Option<u8>,
    seed: u64,
) -> Option<AuthenticRaffleEntry> {
    let entries = authentic_raffle_pools().get(pool_name)?;
    pick_raffle_from(entries, seed, |e| {
        country_filter.is_none_or(|c| c == 0 || e.country == c)
    })
    .or_else(|| pick_raffle_from(entries, seed, |_| true))
}

pub fn pick_authentic_raffle_hero_quality(
    pool_name: &str,
    quality: u8,
    seed: u64,
) -> Option<AuthenticRaffleEntry> {
    let entries = authentic_raffle_pools().get(pool_name)?;
    pick_raffle_from(entries, seed, |e| e.quality == quality)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn authentic_db_tables_load_complete_official_datasets() {
        assert!(authentic_heroes().len() >= 900);
        assert!(authentic_items().len() >= 10_000);
        assert!(authentic_exp_curves().len() >= 80);
        assert_eq!(authentic_vips().len(), 17);
        assert!(authentic_stages().len() >= 8_000);
        assert!(authentic_chapters().len() >= 300);
        assert_eq!(authentic_discover_cities().len(), 66);

        let c1 = authentic_exp_curve(1).expect("protagonist curve 1");
        assert_eq!(c1.next_level_need_exp(1), 20);
        assert_eq!(c1.next_level_need_exp(2), 40);
        assert_eq!(c1.total_exp_for_level(3), 60);
        assert_eq!(c1.level_from_total_exp(60, 1), 3);

        let c205 = authentic_exp_curve(205).expect("orange treasure curve 205");
        assert!(c205.total_exp_for_level(25) > 100_000);

        let s102906 = authentic_stage(102906, false).expect("stage 102906");
        assert_eq!(s102906.stamina_cost, 5);
        assert!(s102906.drop_hero_equip.contains(&50213));
        assert!(!s102906.box_reward.is_empty());

        let city1 = authentic_discover_city(1).expect("discover city 1");
        assert_eq!(city1.boss_id, 1001);
        assert!(!city1.boss_monsters.is_empty());
        assert!(!city1.first_reward.is_empty());
        assert!(!city1.reward_scan.is_empty());

        for (k, id) in [
            ("babel", 1),
            ("devil", 1),
            ("soaring", 1),
            ("rebel", 1),
            ("awake", 500001),
        ] {
            assert!(authentic_mode(k, id).is_some_and(|r| !r.monsters.is_empty()));
        }
        assert!(authentic_arena_rank_reward(1).is_some_and(|r| !r.rewards.is_empty()));
        assert!(authentic_arena_rank_reward(9_999_999).is_some_and(|r| r.id == 21));
        for (k, id) in [("daily_task", 1), ("achievement", 80001), ("online", 1)] {
            assert!(authentic_mode(k, id).is_some_and(|r| !r.rewards.is_empty()));
        }
        for pool in [
            "warrior",
            "famous",
            "pity_purple",
            "pity_orange",
            "hot",
            "red",
        ] {
            let pick = pick_authentic_raffle_hero(pool, None, 12345).expect("raffle pick");
            assert!(authentic_hero(pick.htid).is_some());
        }
        for (pool_name, entries) in authentic_raffle_pools() {
            for e in entries {
                assert!(
                    !crate::combat_calc::is_qa_test_hero_htid(e.htid),
                    "QA test hero htid={} leaked into raffle pool {pool_name}",
                    e.htid
                );
            }
        }
    }
}
