//! Tavern Gacha (`raffle.*`, `tmRaffle.*`, `recruitment.*`, `chat.getLastMainPop`),
//! Parameterized Secondary Raffle Engines (`godarmRaffle.*`, `heroLegendRaffle.*`,
//! `activity*Recruit.*`, `activityFamousRaffle.*`, `raffleArm.*`), and Unified Shop Engines.

use std::collections::{BTreeMap, BTreeSet, HashMap};
use std::sync::OnceLock;

use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::{BagDelta, BagState, PlayerState};
use crate::protocol::{push, DtoValue, PushPacket};

pub const PUSH_RECRUITMENT_ADD_NUM: &str = "sc.recruitment.addnum";

pub fn partition_pushes_around_response(pushes: Vec<PushPacket>) -> (Vec<PushPacket>, Vec<PushPacket>) {
    pushes
        .into_iter()
        .partition(|p| p.callback_name != push::USER_UPDATE && p.callback_name != "tmUser.updateUser")
}

fn dto_u32_set(s: &BTreeSet<u32>) -> DtoValue {
    DtoValue::Array(s.iter().copied().map(DtoValue::from).collect())
}

fn parse_u32_set(m: &BTreeMap<String, DtoValue>, key: &str) -> BTreeSet<u32> {
    m.get(key)
        .and_then(DtoValue::as_array)
        .map(|a| a.iter().filter_map(DtoValue::as_u32).collect())
        .unwrap_or_default()
}

fn item_drop_dto(tid: u32, qty: u32) -> DtoValue {
    DtoValue::map([("item", DtoValue::map([(tid.to_string(), DtoValue::from(qty))]))])
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Rng64 {
    state: u64,
}

impl Rng64 {
    pub fn new(seed: u64) -> Self {
        Self { state: if seed == 0 { 0x9E37_79B9_7F4A_7C15 } else { seed } }
    }
    pub fn next_u64(&mut self) -> u64 {
        let mut x = self.state;
        x ^= x >> 12;
        x ^= x << 25;
        x ^= x >> 27;
        self.state = x;
        x.wrapping_mul(0x2545_F491_4F6C_DD1D)
    }
    pub fn gen_below(&mut self, bound: u32) -> u32 {
        (self.next_u64() % u64::from(bound.max(1))) as u32
    }
    fn pick<T: Copy>(&mut self, slice: &[T]) -> T {
        slice[self.gen_below(slice.len() as u32) as usize]
    }
}

fn next_midnight_ts(now_ts: u64) -> u64 {
    ((now_ts / 86_400) + 1) * 86_400
}

// ============================================================================
// 1. Main Tavern Recruitment (`raffle.*` / `tmRaffle.*` / `recruitment.*`)
// ============================================================================

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub enum RafflePool {
    Warrior = 1,
    Divine = 2,
    HotLimit = 3,
    RedHero = 4,
}

impl RafflePool {
    pub fn from_u32(id: u32) -> Option<Self> {
        match id {
            1 => Some(Self::Warrior),
            2 => Some(Self::Divine),
            3 => Some(Self::HotLimit),
            4 => Some(Self::RedHero),
            _ => None,
        }
    }
}

const GREEN_HEROES: &[u32] = &[168, 169, 170, 263, 264, 365, 366, 464, 465];
const BLUE_HEROES: &[u32] = &[153, 154, 155, 251, 253, 356, 357, 454, 455];
const PURPLE_HEROES: &[u32] = &[121, 122, 123, 124, 125, 220, 221, 222, 223, 320, 321, 322, 419, 420, 421];
const ORANGE_HEROES: &[u32] = &[106, 406, 314, 113, 203, 313, 310, 114, 410, 112, 208];

pub const DIVINE_CHEST_29002_HEROES: &[u32] = &[
    108, 110, 111, 112, 113, 114, 115, 117, 209, 210, 211, 212, 213, 215, 216, 217, 308, 309, 310,
    311, 313, 314, 315, 317, 408, 410, 411, 412, 413, 414, 415, 417, 105, 214, 316, 418,
];
pub const DIVINE_CHEST_29003_HEROES: &[u32] = &[106, 107, 109, 203, 207, 208, 306, 307, 312, 406, 407, 409];
pub const RED_HERO_FRAGS: &[u32] = &[50102, 50202, 50302, 50402, 50101, 50201, 50301, 50401];
pub const ORANGE_HERO_FRAGS: &[u32] = &[50116, 50204, 50303, 50403, 50103, 50206, 50304, 50404, 50104, 50205, 50305, 50405];
const BONUS_ITEMS: &[u32] = &[17002, 22102, 22202];

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct HotRotationEntry {
    pub raffle_hot_id: u32,
    pub main_htid: u32,
    pub main_frag_tid: u32,
    pub other1_frags: [u32; 3],
    pub other2_frags: [u32; 7],
}

const fn rot(id: u32, htid: u32, frag: u32, o1: [u32; 3], o2: [u32; 7]) -> HotRotationEntry {
    HotRotationEntry { raffle_hot_id: id, main_htid: htid, main_frag_tid: frag, other1_frags: o1, other2_frags: o2 }
}

const WEI_O1: [u32; 3] = [50106, 50107, 50109];
const SHU_O1: [u32; 3] = [50203, 50207, 50208];
const WU_O1: [u32; 3] = [50312, 50307, 50306];
const QUN_O1: [u32; 3] = [50409, 50406, 50407];
const WEI_O2: [u32; 7] = [50108, 50110, 50111, 50112, 50113, 50114, 50115];
const SHU_O2: [u32; 7] = [50209, 50210, 50211, 50212, 50213, 50215, 50216];
const WU_O2: [u32; 7] = [50308, 50309, 50310, 50311, 50313, 50314, 50315];
const QUN_O2: [u32; 7] = [50408, 50410, 50411, 50412, 50413, 50414, 50415];

const HOT_ROTATION_TABLE: [HotRotationEntry; 12] = [
    rot(1, 116, 50116, WEI_O1, WEI_O2), rot(2, 204, 50204, SHU_O1, SHU_O2),
    rot(3, 303, 50303, WU_O1, WU_O2),   rot(4, 403, 50403, QUN_O1, QUN_O2),
    rot(5, 103, 50103, WEI_O1, WEI_O2), rot(6, 206, 50206, SHU_O1, SHU_O2),
    rot(7, 304, 50304, WU_O1, WU_O2),   rot(8, 404, 50404, QUN_O1, QUN_O2),
    rot(9, 104, 50104, WEI_O1, WEI_O2), rot(10, 205, 50205, SHU_O1, SHU_O2),
    rot(11, 305, 50305, WU_O1, WU_O2),  rot(12, 405, 50405, QUN_O1, QUN_O2),
];

const RED_ROTATION_TABLE: [HotRotationEntry; 8] = [
    rot(13, 102, 50102, WEI_O1, WEI_O2), rot(14, 202, 50202, SHU_O1, SHU_O2),
    rot(15, 302, 50302, WU_O1, WU_O2),   rot(16, 402, 50402, QUN_O1, QUN_O2),
    rot(17, 101, 50101, WEI_O1, WEI_O2), rot(18, 201, 50201, SHU_O1, SHU_O2),
    rot(19, 301, 50301, WU_O1, WU_O2),   rot(20, 401, 50401, QUN_O1, QUN_O2),
];


pub fn vip_free_raffle_cd_release(vip: u32) -> u64 {
    match vip {
        0 | 1 => 0,
        2 | 3 => 60,
        4 | 5 => 120,
        6 | 7 => 180,
        8 | 9 => 240,
        10 | 11 => 360,
        _ => 480,
    }
}

pub const fn vip_open_first_pick(vip: u32) -> bool {
    vip >= 5
}

pub const fn vip_limit_raffle_caps(vip: u32) -> (u32, u32) {
    const CAPS: [(u32, u32); 14] = [
        (30, 15), (40, 20), (50, 25), (60, 30), (70, 40), (80, 45), (90, 50),
        (100, 55), (110, 60), (125, 65), (140, 70), (160, 75), (180, 78), (200, 80),
    ];
    if (vip as usize) < CAPS.len() { CAPS[vip as usize] } else { (200, 100) }
}

pub const fn vip_secondary_recruit_cap(vip: u32) -> u32 {
    if vip >= 10 { 100 } else { 50 + (vip / 2) * 10 }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RaffleMarqueeEntry {
    pub id: u64,
    pub uname: String,
    pub time: u64,
    pub raffle_type: u32,
    pub hero_htid: Option<u32>,
    pub item_tid: Option<u32>,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PlayerRaffleState {
    pub day_bucket: u64,
    pub warrior_free_ready_at: u64,
    pub warrior_free_left_today: u32,
    pub warrior_get_free_time: u64,
    pub divine_free_ready_at: u64,
    pub divine_free_used_today: u32,
    pub divine_get_free_time: u64,
    pub hot_free_ready_at: u64,
    pub hot_free_used: u32,
    pub hot_get_free_time: u64,
    pub red_free_ready_at: u64,
    pub red_free_used: u32,
    pub red_get_free_time: u64,
    pub warrior_pity_counter: u32,
    pub divine_pity_counter: u32,
    pub first_divine_ten_used: bool,
    pub divine_luck: u32,
    pub hot_luck: u32,
    pub red_luck: u32,
    pub claimed_divine_boxes: BTreeSet<u32>,
    pub claimed_hot_boxes: BTreeSet<u32>,
    pub claimed_red_boxes: BTreeSet<u32>,
    pub hot_spot_index: u32,
    pub hot_refresh_count: u32,
    pub hot_num_today: u32,
    pub red_num_today: u32,
    pub hot_va_hots: [(u32, [u32; 2]); 2],
    pub hot_next_pos: [u32; 2],
    pub red_va_hots: [(u32, [u32; 2]); 2],
    pub red_next_pos: [u32; 2],
    pub recruitment_num: u32,
    pub claimed_recruitment_tiers: BTreeSet<u32>,
}

impl Default for PlayerRaffleState {
    fn default() -> Self {
        Self {
            day_bucket: 0,
            warrior_free_ready_at: 0,
            warrior_free_left_today: 5,
            warrior_get_free_time: 0,
            divine_free_ready_at: 0,
            divine_free_used_today: 0,
            divine_get_free_time: 0,
            hot_free_ready_at: 0,
            hot_free_used: 0,
            hot_get_free_time: 0,
            red_free_ready_at: 0,
            red_free_used: 0,
            red_get_free_time: 0,
            warrior_pity_counter: 0,
            divine_pity_counter: 0,
            first_divine_ten_used: false,
            divine_luck: 0,
            hot_luck: 0,
            red_luck: 0,
            claimed_divine_boxes: BTreeSet::new(),
            claimed_hot_boxes: BTreeSet::new(),
            claimed_red_boxes: BTreeSet::new(),
            hot_spot_index: 0,
            hot_refresh_count: 0,
            hot_num_today: 0,
            red_num_today: 0,
            hot_va_hots: [(0, [0, 0]), (1, [1, 1])],
            hot_next_pos: [2, 3],
            red_va_hots: [(0, [0, 0]), (1, [1, 1])],
            red_next_pos: [2, 3],
            recruitment_num: 0,
            claimed_recruitment_tiers: BTreeSet::new(),
        }
    }
}

impl PlayerRaffleState {
    pub fn sync_timers(&mut self, now_ts: u64) {
        let cur_day = now_ts / 86_400;
        if self.day_bucket == 0 {
            self.day_bucket = cur_day;
            if self.warrior_get_free_time == 0 { self.warrior_get_free_time = now_ts; }
            if self.divine_get_free_time == 0 { self.divine_get_free_time = now_ts; }
        } else if cur_day > self.day_bucket {
            self.day_bucket = cur_day;
            self.warrior_free_left_today = 5;
            self.warrior_free_ready_at = 0;
            self.warrior_get_free_time = now_ts;
            self.divine_free_used_today = 0;
            self.divine_free_ready_at = 0;
            self.divine_get_free_time = now_ts;
            self.hot_num_today = 0;
            self.red_num_today = 0;
            self.hot_refresh_count = 0;
            self.hot_va_hots[0].0 = self.hot_next_pos[0] % 12;
            self.hot_va_hots[1].0 = self.hot_next_pos[1] % 12;
            self.hot_next_pos = [(self.hot_va_hots[0].0 + 2) % 12, (self.hot_va_hots[1].0 + 2) % 12];
            self.red_va_hots[0].0 = self.red_next_pos[0] % 8;
            self.red_va_hots[1].0 = self.red_next_pos[1] % 8;
            self.red_next_pos = [(self.red_va_hots[0].0 + 2) % 8, (self.red_va_hots[1].0 + 2) % 8];
        }
        if self.divine_free_used_today > 0 && self.divine_free_ready_at > 0 && now_ts >= self.divine_free_ready_at {
            self.divine_free_used_today = 0;
            self.divine_free_ready_at = 0;
            self.divine_get_free_time = now_ts;
        }
        if self.hot_free_used > 0 && now_ts >= self.hot_free_ready_at {
            self.hot_free_used = 0;
            self.hot_free_ready_at = 0;
        }
        if self.red_free_used > 0 && now_ts >= self.red_free_ready_at {
            self.red_free_used = 0;
            self.red_free_ready_at = 0;
        }
    }
}

#[derive(Debug, Clone)]
pub struct TavernRaffleEngine {
    rng: Rng64,
    states: BTreeMap<u64, PlayerRaffleState>,
    marquee_seq: u64,
    marquee_log: Vec<RaffleMarqueeEntry>,
}

impl TavernRaffleEngine {
    pub const TOKEN_WARRIOR: u32 = 16011;
    pub const TOKEN_DIVINE: u32 = 16012;
    pub const TOKEN_RECRUIT_SEAL: u32 = 16013;

    pub fn new(seed: u64) -> Self {
        Self { rng: Rng64::new(seed), states: BTreeMap::new(), marquee_seq: 1, marquee_log: Vec::new() }
    }
    pub fn state_mut(&mut self, uid: u64) -> &mut PlayerRaffleState {
        self.states.entry(uid).or_default()
    }
    pub fn export_state(&self, uid: u64) -> Option<PlayerRaffleState> {
        self.states.get(&uid).cloned()
    }
    pub fn import_state(&mut self, uid: u64, state: PlayerRaffleState) {
        self.states.insert(uid, state);
    }
    pub fn clear_player_state(&mut self, uid: u64) {
        self.states.remove(&uid);
    }

    fn record_marquee(&mut self, uname: &str, now_ts: u64, raffle_type: u32, hero_htid: Option<u32>, item_tid: Option<u32>) {
        let id = self.marquee_seq;
        self.marquee_seq += 1;
        self.marquee_log.push(RaffleMarqueeEntry { id, uname: uname.to_owned(), time: now_ts, raffle_type, hero_htid, item_tid });
        if self.marquee_log.len() > 100 {
            self.marquee_log.drain(0..self.marquee_log.len() - 100);
        }
    }

    pub fn get_info(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.state_mut(uid);
        st.sync_timers(now_ts);
        let refresh_ts = next_midnight_ts(now_ts);
        let rot_dto = |slots: &[(u32, [u32; 2]); 2], next: &[u32; 2], m: u32| {
            DtoValue::map([
                ("va_hots", DtoValue::array(slots.iter().map(|&(pos, hp)| {
                    DtoValue::map([
                        ("pos", DtoValue::from(pos % m)),
                        ("hot_pos", DtoValue::array([DtoValue::from(hp[0] % 3), DtoValue::from(hp[1] % 7)])),
                    ])
                }))),
                ("next_hot_pos", DtoValue::array([DtoValue::from(next[0] % m), DtoValue::from(next[1] % m)])),
                ("hot_refresh_time", DtoValue::from(refresh_ts)),
            ])
        };
        DtoValue::map([
            ("raffle", DtoValue::map([
                ("primary_free_num", DtoValue::from(5u32.saturating_sub(st.warrior_free_left_today))),
                ("primary_free_time", DtoValue::from(st.warrior_free_ready_at)),
                ("primary_get_free_time", DtoValue::from(st.warrior_get_free_time)),
                ("senior_free_num", DtoValue::from(u32::from(st.divine_free_used_today > 0))),
                ("senior_free_time", DtoValue::from(st.divine_free_ready_at)),
                ("senior_get_free_time", DtoValue::from(st.divine_get_free_time)),
                ("primary_raffle_num", DtoValue::from(st.warrior_pity_counter)),
                ("senior_raffle_num", DtoValue::from(st.divine_pity_counter)),
                ("senior_first_muti_raffle", DtoValue::from(u32::from(st.first_divine_ten_used))),
                ("va_senior_luck_hero", dto_u32_set(&st.claimed_divine_boxes)),
                ("senior_luck_num", DtoValue::from(st.divine_luck)),
                ("hot_free_num", DtoValue::from(u32::from(st.hot_free_used > 0))),
                ("hot_free_time", DtoValue::from(0u32)),
                ("hot_get_free_time", DtoValue::from(st.hot_get_free_time)),
                ("hot_luck_num", DtoValue::from(st.hot_luck)),
                ("va_hot_luck_hero", dto_u32_set(&st.claimed_hot_boxes)),
                ("hot_num_today", DtoValue::from(st.hot_num_today)),
                ("red_free_num", DtoValue::from(u32::from(st.red_free_used > 0))),
                ("red_free_time", DtoValue::from(0u32)),
                ("red_get_free_time", DtoValue::from(st.red_get_free_time)),
                ("red_luck_num", DtoValue::from(st.red_luck)),
                ("va_red_luck_hero", dto_u32_set(&st.claimed_red_boxes)),
                ("red_num_today", DtoValue::from(st.red_num_today)),
            ])),
            ("hot_raffle", rot_dto(&st.hot_va_hots, &st.hot_next_pos, 12)),
            ("red_raffle", rot_dto(&st.red_va_hots, &st.red_next_pos, 8)),
        ])
    }

    fn roll_warrior(rng: &mut Rng64, force_purple: bool) -> u32 {
        let seed = rng.next_u64();
        if force_purple {
            return gserver_data::pick_authentic_raffle_hero("pity_purple", None, seed)
                .map_or_else(|| rng.pick(PURPLE_HEROES), |p| p.htid);
        }
        let r = rng.gen_below(1000);
        if r < 75 {
            gserver_data::pick_authentic_raffle_hero("pity_purple", None, seed)
                .map_or_else(|| rng.pick(PURPLE_HEROES), |p| p.htid)
        } else if let Some(pick) = gserver_data::pick_authentic_raffle_hero("warrior", None, seed) {
            pick.htid
        } else if r < 575 {
            rng.pick(BLUE_HEROES)
        } else {
            rng.pick(GREEN_HEROES)
        }
    }

    fn roll_divine(rng: &mut Rng64, force_orange: bool) -> u32 {
        let seed = rng.next_u64();
        if force_orange {
            return gserver_data::pick_authentic_raffle_hero("pity_orange", None, seed)
                .map_or_else(|| rng.pick(ORANGE_HEROES), |p| p.htid);
        }
        let r = rng.gen_below(1000);
        if r < 48 {
            gserver_data::pick_authentic_raffle_hero("pity_orange", None, seed)
                .map_or_else(|| rng.pick(ORANGE_HEROES), |p| p.htid)
        } else if r < 348 {
            gserver_data::pick_authentic_raffle_hero("pity_purple", None, seed)
                .map_or_else(|| rng.pick(PURPLE_HEROES), |p| p.htid)
        } else if let Some(pick) = gserver_data::pick_authentic_raffle_hero("famous", None, seed) {
            pick.htid
        } else {
            rng.pick(BLUE_HEROES)
        }
    }

    fn roll_luck(rng: &mut Rng64, t1: u32, t2: u32) -> (u32, u32) {
        let r = rng.gen_below(10_000);
        let mult = if r < t1 { 1 } else if r < t2 { 2 } else { 4 };
        (10 * mult, mult)
    }

    pub fn draw_auto_warrior(&mut self, player: &mut PlayerState, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let remaining = {
            let st = self.states.entry(player.uid).or_default();
            st.sync_timers(now_ts);
            if st.warrior_free_left_today == 0 || now_ts < st.warrior_free_ready_at {
                return Err("no_free_warrior_draws");
            }
            st.warrior_free_left_today
        };
        self.draw_standard(player, RafflePool::Warrior, remaining, true, now_ts)
    }

    pub fn draw_standard(
        &mut self,
        player: &mut PlayerState,
        pool: RafflePool,
        count: u32,
        allow_free: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(1..=10).contains(&count) { return Err("invalid_draw_count"); }
        if !matches!(pool, RafflePool::Warrior | RafflePool::Divine) { return Err("unsupported_standard_pool"); }

        let mut sp = player.clone();
        let mut st = self.states.entry(sp.uid).or_default().clone();
        st.sync_timers(now_ts);
        let (mut bag_deltas, mut gold_spent) = (Vec::new(), false);

        if pool == RafflePool::Warrior {
            if allow_free && st.warrior_free_left_today >= count && now_ts >= st.warrior_free_ready_at {
                st.warrior_free_left_today -= count;
                if count == 1 && st.warrior_free_left_today > 0 {
                    st.warrior_free_ready_at = now_ts + 300u64.saturating_sub(vip_free_raffle_cd_release(sp.vip));
                } else if st.warrior_free_left_today == 0 {
                    st.warrior_free_ready_at = next_midnight_ts(now_ts);
                }
            } else if sp.bag.count_by_tid(Self::TOKEN_WARRIOR) >= count {
                bag_deltas.extend(sp.bag.consume_item(Self::TOKEN_WARRIOR, count)?);
            } else {
                return Err("not_enough_warrior_tokens");
            }
        } else if count == 1 && allow_free && st.divine_free_used_today == 0 && now_ts >= st.divine_free_ready_at {
            st.divine_free_used_today = 1;
            st.divine_free_ready_at = next_midnight_ts(now_ts);
        } else if sp.bag.count_by_tid(Self::TOKEN_DIVINE) >= count {
            bag_deltas.extend(sp.bag.consume_item(Self::TOKEN_DIVINE, count)?);
        } else {
            let disc = count == 10 && !st.first_divine_ten_used && vip_open_first_pick(sp.vip);
            let seal_cost = if count == 1 { 300 } else if disc { 900 } else if count == 10 { 2_850 } else { 300 * count };
            if sp.bag.count_by_tid(Self::TOKEN_RECRUIT_SEAL) >= seal_cost {
                bag_deltas.extend(sp.bag.consume_item(Self::TOKEN_RECRUIT_SEAL, seal_cost)?);
            } else if sp.gold >= i64::from(seal_cost) {
                sp.gold -= i64::from(seal_cost);
                gold_spent = true;
            } else {
                return Err("not_enough_gold_or_tokens");
            }
            if count == 10 { st.first_divine_ten_used = true; }
        }

        let unit_copper = if pool == RafflePool::Warrior { 1_000 } else { 2_000 };
        sp.copper = sp.copper.saturating_add(unit_copper * i64::from(count)).min(PlayerState::COPPER_CAP);

        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) { pushes.push(bp); }

        let (mut reward_list, mut last_boom, mut boom_count, mut marquee_heroes) = (Vec::with_capacity(count as usize), 0u32, 0u32, Vec::new());
        for _ in 0..count {
            st.recruitment_num = st.recruitment_num.saturating_add(1);
            let htid = if pool == RafflePool::Warrior {
                st.warrior_pity_counter += 1;
                let force = (st.warrior_pity_counter + 1).is_multiple_of(10) || st.warrior_pity_counter.is_multiple_of(10);
                Self::roll_warrior(&mut self.rng, force)
            } else {
                st.divine_pity_counter += 1;
                let force = (st.divine_pity_counter + 3).is_multiple_of(10) || st.divine_pity_counter.is_multiple_of(10);
                let (gain, mult) = Self::roll_luck(&mut self.rng, 7_000, 9_000);
                st.divine_luck = (st.divine_luck + gain).min(1_500);
                last_boom = mult;
                if mult > 1 { boom_count += 1; }
                Self::roll_divine(&mut self.rng, force)
            };
            let (hero, hero_push) = sp.roster.recruit_hero_to_bench(htid, 1, now_ts);
            if hero.quality >= 5 { marquee_heroes.push(hero.htid); }
            pushes.push(hero_push);
            reward_list.push(DtoValue::map([(hero.htid.to_string(), DtoValue::from(hero.hid))]));
        }

        for m_htid in marquee_heroes {
            self.record_marquee(&sp.uname, now_ts, pool as u32, Some(m_htid), None);
        }
        pushes.push(PushPacket::new(PUSH_RECRUITMENT_ADD_NUM, DtoValue::from(count), now_ts));
        let mut user_fields = vec![("copper", DtoValue::from(sp.copper)), ("fight_force", DtoValue::from(sp.fight_force()))];
        if gold_spent { user_fields.push(("gold", DtoValue::from(sp.gold))); }
        pushes.push(PlayerState::build_user_update_push(user_fields, now_ts));

        let cur_luck = st.divine_luck;
        self.states.insert(sp.uid, st);
        *player = sp;

        let ret = if pool == RafflePool::Warrior {
            DtoValue::map([("reward", DtoValue::Array(reward_list))])
        } else {
            let boom_kv = if count == 1 { ("luck_boom", DtoValue::from(last_boom)) } else { ("luck_boom_num", DtoValue::from(boom_count)) };
            DtoValue::map([("reward", DtoValue::Array(reward_list)), ("senior_luck_num", DtoValue::from(cur_luck)), boom_kv])
        };
        Ok((ret, pushes))
    }

    pub fn draw_hot_or_red(
        &mut self,
        player: &mut PlayerState,
        pool: RafflePool,
        pos: u32,
        count: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !matches!(pool, RafflePool::HotLimit | RafflePool::RedHero) || (count != 1 && count != 10) {
            return Err("invalid_limit_draw");
        }
        let is_hot = pool == RafflePool::HotLimit;
        let slot_idx = (pos as usize) % 2;
        let needed_seal: u32 = if count == 1 { if is_hot { 300 } else { 500 } } else { 4_000 };
        let (hot_cap, red_cap) = vip_limit_raffle_caps(player.vip);

        let mut sp = player.clone();
        let mut st = self.states.entry(sp.uid).or_default().clone();
        st.sync_timers(now_ts);
        let (mut bag_deltas, mut spent_gold) = (Vec::new(), false);

        let is_free = count == 1 && if is_hot {
            st.hot_free_used == 0 && now_ts >= st.hot_free_ready_at
        } else {
            st.red_free_used == 0 && now_ts >= st.red_free_ready_at
        };

        if is_free {
            if is_hot {
                (st.hot_free_used, st.hot_get_free_time, st.hot_free_ready_at) = (1, now_ts, now_ts + 172_800);
            } else {
                (st.red_free_used, st.red_get_free_time, st.red_free_ready_at) = (1, now_ts, now_ts + 172_800);
            }
        } else {
            if is_hot && st.hot_num_today + count > hot_cap { return Err("exceed_vip_hot_limit"); }
            if !is_hot && st.red_num_today + count > red_cap { return Err("exceed_vip_red_limit"); }
            if sp.bag.count_by_tid(Self::TOKEN_RECRUIT_SEAL) >= needed_seal {
                bag_deltas.extend(sp.bag.consume_item(Self::TOKEN_RECRUIT_SEAL, needed_seal)?);
            } else if sp.gold >= i64::from(needed_seal) {
                sp.gold -= i64::from(needed_seal);
                spent_gold = true;
            } else {
                return Err("not_enough_gold_or_seal");
            }
            if is_hot { st.hot_num_today += count; } else { st.red_num_today += count; }
        }

        let (rot_entry, sub_pos) = if is_hot {
            let (p, s) = st.hot_va_hots[slot_idx];
            (HOT_ROTATION_TABLE[(p as usize) % 12], s)
        } else {
            let (p, s) = st.red_va_hots[slot_idx];
            (RED_ROTATION_TABLE[(p as usize) % 8], s)
        };
        let bonus_copper = if count == 1 { if is_hot { 3_000i64 } else { 5_000i64 } } else { 0 };
        if bonus_copper > 0 {
            sp.copper = sp.copper.saturating_add(bonus_copper).min(PlayerState::COPPER_CAP);
        }

        let (sub1, sub2) = (rot_entry.other1_frags[(sub_pos[0] as usize) % 3], rot_entry.other2_frags[(sub_pos[1] as usize) % 7]);
        let (mut reward_entries, mut reward_dtos, mut last_boom, mut boom_count) = (Vec::with_capacity(count as usize), Vec::with_capacity(count as usize), 1u32, 0u32);
        let (p_main, p_s1, p_s2) = if is_hot { (35, 55, 75) } else { (50, 65, 80) };

        for _ in 0..count {
            if is_hot {
                let (gain, mult) = Self::roll_luck(&mut self.rng, 8_500, 9_500);
                st.hot_luck = (st.hot_luck + gain).min(1_000);
                last_boom = mult;
                if mult > 1 { boom_count += 1; }
            } else {
                st.red_luck = (st.red_luck + 10).min(1_000);
            }
            let r = self.rng.gen_below(100);
            let (tid, qty) = if r < p_main { (rot_entry.main_frag_tid, 5) }
                else if r < p_s1 { (sub1, 3) }
                else if r < p_s2 { (sub2, 3) }
                else { (self.rng.pick(BONUS_ITEMS), 2) };
            reward_entries.push(RewardEntry::Item { tid, qty });
            reward_dtos.push(item_drop_dto(tid, qty));
        }

        let granted = grant_rewards_to_player(&mut sp, &reward_entries, now_ts)?;
        let (mut pre_pushes, mut post_pushes) = partition_pushes_around_response(granted);
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) { pre_pushes.insert(0, bp); }
        if spent_gold || bonus_copper > 0 {
            let mut ufields = vec![("copper", DtoValue::from(sp.copper))];
            if spent_gold { ufields.push(("gold", DtoValue::from(sp.gold))); }
            post_pushes.push(PlayerState::build_user_update_push(ufields, now_ts));
        }
        pre_pushes.extend(post_pushes);

        let ret = if is_hot {
            let boom_kv = if count == 1 { ("luck_boom", DtoValue::from(last_boom)) } else { ("luck_boom_num", DtoValue::from(boom_count)) };
            DtoValue::map([("reward", DtoValue::Array(reward_dtos)), ("hot_luck_num", DtoValue::from(st.hot_luck)), ("luck_num", DtoValue::from(st.hot_luck)), boom_kv])
        } else {
            DtoValue::map([("reward", DtoValue::Array(reward_dtos)), ("red_luck_num", DtoValue::from(st.red_luck)), ("luck_num", DtoValue::from(st.red_luck)), ("luck_boom", DtoValue::from(last_boom))])
        };
        self.states.insert(sp.uid, st);
        *player = sp;
        Ok((ret, pre_pushes))
    }

    pub fn draw_limit_or_red(&mut self, player: &mut PlayerState, pool: RafflePool, count_or_pos: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        match (pool, count_or_pos) {
            (RafflePool::RedHero, p @ (0 | 1)) => self.draw_hot_or_red(player, pool, p, 1, now_ts),
            (_, c @ (1 | 10)) => self.draw_hot_or_red(player, pool, 0, c, now_ts),
            _ => Err("invalid_limit_draw"),
        }
    }

    pub fn buy_token(&mut self, player: &mut PlayerState, qty: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.buy_token_by_tid(player, Self::TOKEN_RECRUIT_SEAL, qty, now_ts)
    }

    pub fn buy_token_by_tid(&mut self, player: &mut PlayerState, tid: u32, qty: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if qty == 0 { return Err("invalid_qty"); }
        let target_tid = if tid == Self::TOKEN_DIVINE || tid == Self::TOKEN_RECRUIT_SEAL { tid } else { Self::TOKEN_RECRUIT_SEAL };
        let cost = i64::from(qty);
        if player.gold < cost { return Err("not_enough_gold"); }
        let mut sp = player.clone();
        sp.gold -= cost;
        let deltas = sp.bag.add_item(target_tid, qty, now_ts)?;
        *player = sp;
        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&deltas, now_ts) { pushes.push(bp); }
        pushes.push(PlayerState::build_user_update_push([("gold", DtoValue::from(player.gold))], now_ts));
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn receive_luck_box(
        &mut self,
        player: &mut PlayerState,
        pool: RafflePool,
        luck_or_idx: u32,
        choice_or_pos: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let mut sp = player.clone();
        let mut st = self.states.entry(sp.uid).or_default().clone();
        st.sync_timers(now_ts);

        let resolve_tier = |thresholds: &[u32]| -> Result<(u32, usize), &'static str> {
            if let Some(pos) = thresholds.iter().position(|&t| t == luck_or_idx) {
                Ok((luck_or_idx, pos))
            } else if luck_or_idx >= 1 && (luck_or_idx as usize) <= thresholds.len() {
                let pos = (luck_or_idx - 1) as usize;
                Ok((thresholds[pos], pos))
            } else {
                Err("invalid_box_index")
            }
        };

        let mut pushes = Vec::new();
        let new_luck = match pool {
            RafflePool::Divine => {
                let (req, _) = resolve_tier(&[500, 1000, 1500])?;
                if st.divine_luck < req { return Err("luck_not_enough"); }
                if !st.claimed_divine_boxes.insert(req) { return Err("box_already_claimed"); }
                let choices = if req == 1500 { DIVINE_CHEST_29003_HEROES } else { DIVINE_CHEST_29002_HEROES };
                let &htid = choices.get(choice_or_pos as usize).ok_or("invalid_hero_choice_index")?;
                pushes.push(sp.roster.recruit_hero_to_bench(htid, 1, now_ts).1);
                if st.claimed_divine_boxes.len() >= 3 {
                    st.divine_luck = st.divine_luck.saturating_sub(1_500);
                    st.claimed_divine_boxes.clear();
                }
                st.divine_luck
            }
            RafflePool::HotLimit | RafflePool::RedHero => {
                let is_hot = pool == RafflePool::HotLimit;
                let (req, idx) = resolve_tier(&[250, 500, 750, 1000])?;
                let (cur_luck, claimed, frag_tid, qty) = if is_hot {
                    let hp = (st.hot_va_hots[(choice_or_pos as usize) % 2].0 as usize) % 12;
                    (&mut st.hot_luck, &mut st.claimed_hot_boxes, HOT_ROTATION_TABLE[hp].main_frag_tid, [10, 20, 30, 40][idx])
                } else {
                    let rp = (st.red_va_hots[(choice_or_pos as usize) % 2].0 as usize) % 8;
                    (&mut st.red_luck, &mut st.claimed_red_boxes, RED_ROTATION_TABLE[rp].main_frag_tid, [20, 35, 45, 60][idx])
                };
                if *cur_luck < req { return Err("luck_not_enough"); }
                if !claimed.insert(req) { return Err("box_already_claimed"); }
                let deltas = sp.bag.add_item(frag_tid, qty, now_ts)?;
                if let Some(bp) = BagState::build_update_push(&deltas, now_ts) { pushes.push(bp); }
                if claimed.len() >= 4 {
                    *cur_luck = cur_luck.saturating_sub(1_000);
                    claimed.clear();
                }
                *cur_luck
            }
            RafflePool::Warrior => return Err("pool_has_no_luck_box"),
        };

        self.states.insert(sp.uid, st);
        *player = sp;
        Ok((DtoValue::from(new_luck), pushes))
    }


    pub fn refresh_hot_by_hand(&mut self, player: &mut PlayerState, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let next_n = self.states.entry(player.uid).or_default().hot_refresh_count + 1;
        let cost: i64 = match next_n { 1 => 100, 2 => 200, _ => 300 };
        if player.gold < cost { return Err("not_enough_gold"); }
        player.gold -= cost;
        {
            let st = self.states.entry(player.uid).or_default();
            st.sync_timers(now_ts);
            st.hot_refresh_count = next_n;
            let (p0, p1) = (st.hot_next_pos[0] % 12, st.hot_next_pos[1] % 12);
            st.hot_va_hots = [
                (p0, [self.rng.gen_below(3), self.rng.gen_below(7)]),
                (p1, [self.rng.gen_below(3), self.rng.gen_below(7)]),
            ];
            st.hot_next_pos = [(p0 + 2) % 12, (p1 + 2) % 12];
            st.hot_spot_index = p0;
        }
        let mut info = self.get_info(player.uid, now_ts);
        if let Some(hot_sub) = info.get("hot_raffle").cloned() {
            if let (Some(vh), Some(np), DtoValue::Map(m)) = (hot_sub.get("va_hots").cloned(), hot_sub.get("next_hot_pos").cloned(), &mut info) {
                m.insert("va_hots".into(), vh);
                m.insert("next_hot_pos".into(), np);
            }
        }
        Ok((info, vec![PlayerState::build_user_update_push([("gold", DtoValue::from(player.gold))], now_ts)]))
    }

    pub fn get_recruitment_info(&mut self, uid: u64) -> DtoValue {
        let st = self.state_mut(uid);
        DtoValue::map([("num", DtoValue::from(st.recruitment_num)), ("reward", dto_u32_set(&st.claimed_recruitment_tiers))])
    }

    pub fn receive_recruitment_reward(&mut self, player: &mut PlayerState, tier_idx: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        const CONDITIONS: [u32; 9] = [10, 20, 40, 60, 80, 100, 130, 160, 200];
        if !(1..=9).contains(&tier_idx) { return Err("invalid_recruitment_tier"); }
        let mut st = self.state_mut(player.uid).clone();
        if st.recruitment_num < CONDITIONS[(tier_idx - 1) as usize] { return Err("recruitment_num_not_enough"); }
        if !st.claimed_recruitment_tiers.insert(tier_idx) { return Err("recruitment_reward_already_claimed"); }
        let rewards: &[RewardEntry] = match tier_idx {
            1 => &[RewardEntry::Gold(100), RewardEntry::Item { tid: 16012, qty: 1 }],
            2 => &[RewardEntry::Gold(200), RewardEntry::Item { tid: 16012, qty: 2 }],
            _ => &[RewardEntry::Item { tid: 33006, qty: 1 }],
        };
        let pushes = grant_rewards_to_player(player, rewards, now_ts)?;
        self.states.insert(player.uid, st);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn get_last_main_pop(&self, offset: usize, limit: usize) -> DtoValue {
        DtoValue::Array(
            self.marquee_log
                .iter()
                .rev()
                .skip(offset)
                .take(limit.clamp(1, 50))
                .map(|e| {
                    let mut va_item = BTreeMap::new();
                    if let Some(h) = e.hero_htid { va_item.insert("1".into(), DtoValue::array([DtoValue::from(h)])); }
                    if let Some(t) = e.item_tid { va_item.insert("2".into(), DtoValue::array([DtoValue::from(t)])); }
                    DtoValue::map([
                        ("id", DtoValue::from(e.id)),
                        ("uname", DtoValue::from(e.uname.as_str())),
                        ("time", DtoValue::from(e.time)),
                        ("raffle_type", DtoValue::from(e.raffle_type)),
                        ("va_item", DtoValue::Map(va_item)),
                    ])
                })
                .collect(),
        )
    }
}

// ============================================================================
// 2. Unified Parameterized Secondary Raffle Engine (`B-22..B-27`)
// ============================================================================


fn parse_optional_box_id_arg(args: &[DtoValue]) -> Result<u32, &'static str> {
    let Some(first) = args.first() else { return Ok(1) };
    if matches!(first, DtoValue::Null) { return Ok(1); }
    if let Some(inner) = first.get("boxId") {
        return Ok(crate::engine::parse_optional_positive_dto_u32(Some(inner), "invalid_box_id")?.unwrap_or(1));
    }
    if matches!(first, DtoValue::Map(_)) { return Ok(1); }
    Ok(crate::engine::parse_optional_positive_dto_u32(Some(first), "invalid_box_id")?.unwrap_or(1))
}

/// Unified per-player state used by the parameterized secondary raffle engine.
#[derive(Debug, Clone, Default)]
pub struct SecondaryRaffleState {
    pub day_bucket: u64,
    pub count: u32,
    pub free_val: u32,
    pub free_ts: u64,
    pub score: u32,
    pub aux_u32: u32,
    pub flag: bool,
    pub claimed_boxes: BTreeSet<u32>,
    pub claimed_tasks: BTreeSet<u32>,
}

impl SecondaryRaffleState {
    fn to_dto(&self) -> DtoValue {
        DtoValue::map([
            ("day_bucket", DtoValue::from(self.day_bucket)),
            ("raffle_num", DtoValue::from(self.count)),
            ("count", DtoValue::from(self.count)),
            ("today_num", DtoValue::from(self.count)),
            ("got_num", DtoValue::from(self.count)),
            ("free_val", DtoValue::from(self.free_val)),
            ("free_ts", DtoValue::from(self.free_ts)),
            ("score", DtoValue::from(self.score)),
            ("luck_num", DtoValue::from(self.score)),
            ("lucky_num", DtoValue::from(self.score)),
            ("point", DtoValue::from(self.score)),
            ("aux_u32", DtoValue::from(self.aux_u32)),
            ("flag", DtoValue::from(u32::from(self.flag))),
            ("claimed_boxes", dto_u32_set(&self.claimed_boxes)),
            ("claimed_tasks", dto_u32_set(&self.claimed_tasks)),
        ])
    }

    fn from_dto(m: &BTreeMap<String, DtoValue>, def_free: u32, def_aux: u32) -> Self {
        let u32_any = |keys: &[&str], def: u32| {
            keys.iter().find_map(|k| m.get(*k).and_then(DtoValue::as_u32)).unwrap_or(def)
        };
        let boxes = ["claimed_boxes", "claimed_luck_scores"]
            .iter()
            .map(|k| parse_u32_set(m, k))
            .find(|s| !s.is_empty())
            .unwrap_or_default();
        Self {
            day_bucket: m.get("day_bucket").and_then(DtoValue::as_u64).unwrap_or(0),
            count: u32_any(&["count", "raffle_num", "today_num", "got_num"], 0),
            free_val: u32_any(&["free_val", "free_used", "free_remaining"], def_free),
            free_ts: m.get("free_ts").or_else(|| m.get("get_free_time")).and_then(DtoValue::as_u64).unwrap_or(0),
            score: u32_any(&["score", "luck_num", "lucky_num", "point"], 0),
            aux_u32: u32_any(&["aux_u32", "gold_num_today", "idx_to_pity", "gold_num"], def_aux),
            flag: u32_any(&["flag", "first_multi_used"], 0) != 0,
            claimed_boxes: boxes,
            claimed_tasks: parse_u32_set(m, "claimed_tasks"),
        }
    }
}

/// Shared parameterized engine powering `GodArmRaffleEngine`, `HeroLegendRaffleEngine`,
/// `ActivityRecruitEngine`, and `LimitArmRaffleEngine`.
#[derive(Debug, Clone)]
pub struct ParameterizedSecondaryEngine {
    rng: Rng64,
    states: BTreeMap<(u64, u8), SecondaryRaffleState>,
}

impl ParameterizedSecondaryEngine {
    fn new(seed: u64, salt: u64) -> Self {
        Self { rng: Rng64::new(seed ^ salt), states: BTreeMap::new() }
    }

    fn entry_mut(&mut self, uid: u64, sub: u8, def_free: u32, def_aux: u32) -> &mut SecondaryRaffleState {
        self.states.entry((uid, sub)).or_insert_with(|| SecondaryRaffleState {
            free_val: def_free,
            aux_u32: def_aux,
            ..Default::default()
        })
    }

    #[allow(clippy::too_many_arguments)]
    fn claim_box(
        &mut self,
        uid: u64,
        sub: u8,
        def_free: u32,
        def_aux: u32,
        player: &mut PlayerState,
        box_key: u32,
        req_score: u32,
        score_err: &'static str,
        cycle_len: Option<(usize, u32, bool)>,
        round_cap: Option<u32>,
        rewards: &[RewardEntry],
        return_score: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let mut st = self.entry_mut(uid, sub, def_free, def_aux).clone();
        if let Some(cap) = round_cap {
            if st.count >= cap { return Err("box_round_limit_reached"); }
        }
        if st.score < req_score { return Err(score_err); }
        if !st.claimed_boxes.insert(box_key) { return Err("box_already_claimed"); }
        if let Some((clen, csub, inc_round)) = cycle_len {
            if st.claimed_boxes.len() >= clen {
                st.score = st.score.saturating_sub(csub);
                if inc_round { st.count += 1; }
                st.claimed_boxes.clear();
            }
        }
        let new_score = st.score;
        let pushes = grant_rewards_to_player(player, rewards, now_ts)?;
        self.states.insert((uid, sub), st);
        Ok((if return_score { DtoValue::from(new_score) } else { DtoValue::from("ok") }, pushes))
    }

    #[allow(clippy::too_many_arguments)]
    fn draw_festival(
        &mut self,
        sub: u8,
        player: &mut PlayerState,
        count: u32,
        token_tid: u32,
        seal_mode: Option<bool>, // None = token fallback 300x seal, Some(true) = seal only, Some(false) = token only
        err_code: &'static str,
        score_mult: u32,
        now_ts: u64,
        mut roll_fn: impl FnMut(&mut Rng64, u32) -> (u32, u32),
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let mut sp = player.clone();
        let mut st = self.entry_mut(sp.uid, sub, 0, 0).clone();
        let seal_tid = TavernRaffleEngine::TOKEN_RECRUIT_SEAL;
        let mut bag_deltas: Vec<BagDelta> = match seal_mode {
            Some(true) => {
                if sp.bag.count_by_tid(seal_tid) < 300 * count { return Err(err_code); }
                sp.bag.consume_item(seal_tid, 300 * count)?
            }
            Some(false) => {
                if sp.bag.count_by_tid(token_tid) < count { return Err(err_code); }
                sp.bag.consume_item(token_tid, count)?
            }
            None if sp.bag.count_by_tid(token_tid) >= count => sp.bag.consume_item(token_tid, count)?,
            None if sp.bag.count_by_tid(seal_tid) >= count * 300 => sp.bag.consume_item(seal_tid, count * 300)?,
            None => return Err(err_code),
        };
        st.score = st.score.saturating_add(count * score_mult);
        let mut drops = Vec::with_capacity(count as usize);
        for i in 0..count {
            let (tid, qty) = roll_fn(&mut self.rng, i);
            bag_deltas.extend(sp.bag.add_item(tid, qty, now_ts)?);
            drops.push(item_drop_dto(tid, qty));
        }
        self.states.insert((sp.uid, sub), st);
        *player = sp;
        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) { pushes.push(bp); }
        Ok((DtoValue::Array(drops), pushes))
    }

    fn export_sub(&self, uid: u64, sub: u8) -> Option<DtoValue> {
        self.states.get(&(uid, sub)).map(SecondaryRaffleState::to_dto)
    }

    fn import_sub(&mut self, uid: u64, sub: u8, m: &BTreeMap<String, DtoValue>, def_free: u32, def_aux: u32) {
        self.states.insert((uid, sub), SecondaryRaffleState::from_dto(m, def_free, def_aux));
    }
}

const GODARM_ORANGE_ITEMS: &[u32] = &[500401, 500402, 500403, 500404, 500405, 500406, 500407, 500408];
const GODARM_PURPLE_ITEMS: &[u32] = &[500301, 500302, 500304, 500305, 500306, 500307, 500308];
const GODARM_CHOICE_FRAGS: &[u32] = &[3_500_401, 3_500_402, 3_500_403, 3_500_404, 3_500_405, 3_500_406, 3_500_407, 3_500_408];

pub type PlayerGodArmRaffleState = SecondaryRaffleState;
pub type PlayerHeroLegendRaffleState = SecondaryRaffleState;
pub type PlayerFestivalRaffleState = SecondaryRaffleState;
pub type PlayerLimitArmState = SecondaryRaffleState;

#[derive(Debug, Clone)]
pub struct GodArmRaffleEngine(ParameterizedSecondaryEngine);

impl GodArmRaffleEngine {
    pub const TOKEN_GODARM: u32 = 19009;
    pub fn new(seed: u64) -> Self { Self(ParameterizedSecondaryEngine::new(seed, 0xA11C_E551)) }

    fn sync(&mut self, uid: u64, now_ts: u64) -> &mut SecondaryRaffleState {
        let st = self.0.entry_mut(uid, 0, 0, 0);
        let day = now_ts / 86_400;
        if st.day_bucket == 0 {
            (st.day_bucket, st.free_ts) = (day, now_ts);
        } else if day > st.day_bucket {
            (st.day_bucket, st.aux_u32) = (day, 0);
        }
        if st.free_val > 0 && now_ts >= st.free_ts + 172_800 {
            (st.free_val, st.free_ts) = (0, now_ts);
        }
        st
    }

    pub fn get_info(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.sync(uid, now_ts);
        DtoValue::map([
            ("godarm_raffle_num", DtoValue::from(st.count)),
            ("godarm_free_num", DtoValue::from(st.free_val)),
            ("godarm_get_free_time", DtoValue::from(st.free_ts)),
            ("godarm_luck_num", DtoValue::from(st.score)),
            ("gold_num_today", DtoValue::from(st.aux_u32)),
            ("godarm_first_muti_raffle", DtoValue::from(u32::from(st.flag))),
            ("va_godarm_luck_hero", dto_u32_set(&st.claimed_boxes)),
        ])
    }

    pub fn draw(&mut self, player: &mut PlayerState, is_multi: bool, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let (count, gold_cost): (u32, i64) = if is_multi { (5, 1_400) } else { (1, 300) };
        let mut sp = player.clone();
        let mut st = self.sync(sp.uid, now_ts).clone();
        let (mut bag_deltas, mut spent_gold) = (Vec::new(), false);

        if !is_multi && st.free_val == 0 {
            (st.free_val, st.free_ts) = (1, now_ts);
        } else if sp.bag.count_by_tid(Self::TOKEN_GODARM) >= count {
            bag_deltas.extend(sp.bag.consume_item(Self::TOKEN_GODARM, count)?);
        } else {
            if st.aux_u32 + count > vip_secondary_recruit_cap(sp.vip) { return Err("exceed_vip_godarm_limit"); }
            if sp.gold < gold_cost { return Err("not_enough_gold"); }
            sp.gold -= gold_cost;
            st.aux_u32 += count;
            if is_multi { st.flag = true; }
            spent_gold = true;
        }
        sp.copper = (sp.copper + if is_multi { 10_000 } else { 2_000 }).min(PlayerState::COPPER_CAP);

        let (mut reward_dtos, mut last_boom, mut boom_count) = (Vec::with_capacity(count as usize), 1u32, 0u32);
        for _ in 0..count {
            st.count += 1;
            let force_high = (st.count + 1).is_multiple_of(5) || st.count.is_multiple_of(5);
            let (gain, mult) = TavernRaffleEngine::roll_luck(&mut self.0.rng, 8_500, 9_500);
            st.score = (st.score + gain).min(1_500);
            last_boom = mult;
            if mult > 1 { boom_count += 1; }
            let (tid, qty) = if force_high { (self.0.rng.pick(GODARM_ORANGE_ITEMS), 1) }
                else if self.0.rng.gen_below(100) < 40 { (self.0.rng.pick(GODARM_PURPLE_ITEMS), 1) }
                else { (self.0.rng.pick(GODARM_CHOICE_FRAGS), 5) };
            bag_deltas.extend(sp.bag.add_item(tid, qty, now_ts)?);
            reward_dtos.push(item_drop_dto(tid, qty));
        }

        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) { pushes.push(bp); }
        let mut ufields = vec![("copper", DtoValue::from(sp.copper))];
        if spent_gold { ufields.push(("gold", DtoValue::from(sp.gold))); }
        pushes.push(PlayerState::build_user_update_push(ufields, now_ts));

        let cur_luck = st.score;
        self.0.states.insert((sp.uid, 0), st);
        *player = sp;
        let boom_kv = if is_multi { ("luck_boom_num", DtoValue::from(boom_count)) } else { ("luck_boom", DtoValue::from(last_boom)) };
        Ok((DtoValue::map([("reward", DtoValue::Array(reward_dtos)), ("godarm_luck_num", DtoValue::from(cur_luck)), boom_kv]), pushes))
    }

    pub fn receive_luck_gift(&mut self, player: &mut PlayerState, luck_score: u32, choice_idx: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let req = match luck_score {
            500 | 1000 | 1500 => luck_score,
            1..=3 => luck_score * 500,
            _ => return Err("invalid_godarm_luck_score"),
        };
        let &frag_tid = GODARM_CHOICE_FRAGS.get(choice_idx as usize).ok_or("invalid_godarm_choice")?;
        let _ = self.sync(player.uid, now_ts);
        self.0.claim_box(
            player.uid, 0, 0, 0, player, req, req, "luck_not_enough",
            Some((3, 1_500, false)), None,
            &[RewardEntry::Item { tid: frag_tid, qty: if req == 1500 { 40 } else { 30 } }],
            true, now_ts,
        )
    }
}

#[derive(Debug, Clone)]
pub struct HeroLegendRaffleEngine(ParameterizedSecondaryEngine);

impl HeroLegendRaffleEngine {
    pub fn new(seed: u64) -> Self { Self(ParameterizedSecondaryEngine::new(seed, 0xB22D_F662)) }

    fn sync(&mut self, uid: u64, now_ts: u64) -> &mut SecondaryRaffleState {
        let st = self.0.entry_mut(uid, 0, 1, 9);
        let day = now_ts / 86_400;
        if st.day_bucket == 0 {
            st.day_bucket = day;
        } else if day > st.day_bucket {
            (st.day_bucket, st.free_val, st.count) = (day, 1, 0);
        }
        st
    }

    pub fn get_info(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.sync(uid, now_ts);
        DtoValue::map([
            ("lucky_box", dto_u32_set(&st.claimed_boxes)),
            ("lucky_num", DtoValue::from(st.score)),
            ("idx", DtoValue::from(st.aux_u32)),
            ("free_num", DtoValue::from(st.free_val)),
            ("today_num", DtoValue::from(st.count)),
        ])
    }

    pub fn buy_token(&mut self, player: &mut PlayerState, num: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if num == 0 || num > 100_000 { return Err("invalid_buy_num"); }
        let cost = i64::from(num);
        if player.gold < cost { return Err("not_enough_gold"); }
        player.gold -= cost;
        player.legend_book_coin = player.legend_book_coin.saturating_add(u64::from(num));
        let p = PlayerState::build_user_update_push([("gold", DtoValue::from(player.gold)), ("legend_book_coin", DtoValue::from(player.legend_book_coin))], now_ts);
        Ok((DtoValue::from("ok"), vec![p]))
    }

    pub fn raffle(&mut self, player: &mut PlayerState, times: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if times != 1 && times != 5 { return Err("invalid_herolegend_times"); }
        let all_cost: u64 = if times == 1 { 400 } else { 1_888 };
        let mut sp = player.clone();
        let mut st = self.sync(sp.uid, now_ts).clone();
        let mut spent_currency = false;

        if times == 1 && st.free_val > 0 {
            st.free_val -= 1;
        } else {
            if st.count + times > vip_secondary_recruit_cap(sp.vip) { return Err("exceed_vip_herolegend_limit"); }
            let coin_part = sp.legend_book_coin.min(all_cost);
            let shortfall = (all_cost - coin_part) as i64;
            if sp.gold < shortfall { return Err("not_enough_gold_or_legend_coin"); }
            sp.legend_book_coin -= coin_part;
            sp.gold -= shortfall;
            st.count += times;
            spent_currency = true;
        }
        sp.copper = (sp.copper + if times == 1 { 10_000 } else { 50_000 }).min(PlayerState::COPPER_CAP);

        let (mut bag_deltas, mut reward_dtos, mut max_boom) = (Vec::new(), Vec::with_capacity(times as usize), 1u32);
        for _ in 0..times {
            let (gain, mult) = TavernRaffleEngine::roll_luck(&mut self.0.rng, 8_500, 9_500);
            st.score = (st.score + gain).min(1_500);
            max_boom = max_boom.max(mult);
            let force_high = st.aux_u32 == 0;
            st.aux_u32 = if force_high { 9 } else { st.aux_u32 - 1 };
            let tid = if force_high {
                if self.0.rng.gen_below(100) < 25 { 703_001 + self.0.rng.gen_below(8) } else { 702_001 + self.0.rng.gen_below(61) }
            } else {
                701_001 + self.0.rng.gen_below(24)
            };
            bag_deltas.extend(sp.bag.add_item(tid, 1, now_ts)?);
            reward_dtos.push(item_drop_dto(tid, 1));
        }

        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) { pushes.push(bp); }
        let mut ufields = vec![("copper", DtoValue::from(sp.copper))];
        if spent_currency {
            ufields.push(("gold", DtoValue::from(sp.gold)));
            ufields.push(("legend_book_coin", DtoValue::from(sp.legend_book_coin)));
        }
        pushes.push(PlayerState::build_user_update_push(ufields, now_ts));

        let lucky_num = st.score;
        self.0.states.insert((sp.uid, 0), st);
        *player = sp;
        Ok((DtoValue::map([("reward", DtoValue::Array(reward_dtos)), ("lucky_num", DtoValue::from(lucky_num)), ("boom", DtoValue::from(max_boom))]), pushes))
    }

    pub fn receive_reward(&mut self, player: &mut PlayerState, reward_id: u32, choose_idx: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let (req_luck, tid) = match reward_id {
            1 | 2 if choose_idx < 61 => (reward_id * 500, 702_001 + choose_idx),
            3 if choose_idx < 8 => (1_500, 703_001 + choose_idx),
            1..=3 => return Err("invalid_herolegend_choice"),
            _ => return Err("invalid_herolegend_box"),
        };
        let _ = self.sync(player.uid, now_ts);
        self.0.claim_box(
            player.uid, 0, 1, 9, player, reward_id, req_luck, "luck_not_enough",
            Some((3, 1_500, false)), None, &[RewardEntry::Item { tid, qty: 1 }], false, now_ts,
        )
    }
}

#[derive(Debug, Clone, Default)]
struct RecruitPayTracker {
    va_buy: BTreeMap<u32, u32>,
    recharge_num: u64,
}

#[derive(Debug, Clone)]
pub struct ActivityRecruitEngine {
    inner: ParameterizedSecondaryEngine,
    pay_trackers: BTreeMap<(u64, u8), RecruitPayTracker>,
}

impl ActivityRecruitEngine {
    pub const TOKEN_FAMOUS: u32 = 19074;
    pub const TOKEN_SOUL_STONE: u32 = 19144;
    pub const TOKEN_TOP_ANIMAL: u32 = 19207;

    const SUB_SOUL: u8 = 0;
    const SUB_FAMOUS: u8 = 1;
    const SUB_ANIMAL: u8 = 2;

    pub fn new(seed: u64) -> Self {
        Self {
            inner: ParameterizedSecondaryEngine::new(seed, 0xC33E_0773),
            pay_trackers: BTreeMap::new(),
        }
    }

    pub fn record_soul_stone_pay(&mut self, uid: u64, index: u32, add_nb: u64) {
        let tr = self.pay_trackers.entry((uid, Self::SUB_SOUL)).or_default();
        *tr.va_buy.entry(index.max(1)).or_insert(0) += 1;
        tr.recharge_num = tr.recharge_num.saturating_add(add_nb);
    }

    pub fn record_top_animal_pay(&mut self, uid: u64, index: u32, add_nb: u64) {
        let tr = self.pay_trackers.entry((uid, Self::SUB_ANIMAL)).or_default();
        *tr.va_buy.entry(index.max(1)).or_insert(0) += 1;
        tr.recharge_num = tr.recharge_num.saturating_add(add_nb);
    }

    fn info_dto(&mut self, uid: u64, sub: u8, include_rounds: bool) -> DtoValue {
        let tr_snap = self.pay_trackers.get(&(uid, sub)).cloned().unwrap_or_default();
        let st = self.inner.entry_mut(uid, sub, 0, 0);
        let va_box: BTreeMap<String, DtoValue> = st.claimed_boxes.iter().map(|b| (b.to_string(), DtoValue::from(true))).collect();
        let (thresholds, reward_tid, hero_ids, hero_names, luck_top): (&[u32], u32, &[u32], &str, u32) = match sub {
            Self::SUB_FAMOUS => (&[30, 60, 120, 200], 50_101, &[904, 901], "Bàng Đức,Lữ Linh Khởi", 200),
            Self::SUB_ANIMAL => (&[50, 100, 200, 300, 400], 5_500_001, &[5_400_001, 5_400_002], "Côn Bằng,Chúc Long", 400),
            _ => (&[50, 100, 200, 300, 400], 39_238, &[4_600_101, 4_600_102, 4_600_103, 4_600_104], "Hồn Thạch", 400),
        };
        let box_list: Vec<DtoValue> = thresholds
            .iter()
            .enumerate()
            .map(|(idx, &need_score)| {
                let box_id = (idx + 1) as u32;
                let state: i32 = if st.claimed_boxes.contains(&box_id) {
                    -1
                } else if st.score >= need_score {
                    1
                } else {
                    0
                };
                DtoValue::map([
                    ("id", DtoValue::from(box_id)),
                    ("needScore", DtoValue::from(need_score)),
                    ("score", DtoValue::from(need_score)),
                    ("state", DtoValue::from(state)),
                    (
                        "rewards",
                        DtoValue::array([DtoValue::array([
                            DtoValue::from(7u32),
                            DtoValue::from(reward_tid),
                            DtoValue::from(10u32),
                        ])]),
                    ),
                ])
            })
            .collect();
        let hero_list = DtoValue::Array(hero_ids.iter().copied().map(DtoValue::from).collect());
        let mut m = BTreeMap::from([
            ("goldNum".into(), DtoValue::from(st.aux_u32)),
            ("dailygoldsummon".into(), DtoValue::from(20u32)),
            ("score".into(), DtoValue::from(st.score)),
            ("curScore".into(), DtoValue::from(st.score)),
            ("luckTop".into(), DtoValue::from(luck_top)),
            ("eachScore".into(), DtoValue::from(10u32)),
            ("boxNumLimit".into(), DtoValue::from(5u32)),
            ("vaBox".into(), DtoValue::Map(va_box)),
            ("boxList".into(), DtoValue::Array(box_list)),
            ("heroList".into(), hero_list),
            ("heroListName".into(), DtoValue::from(hero_names)),
            ("rechargeNum".into(), DtoValue::from(tr_snap.recharge_num)),
            ("todayRechargeNum".into(), DtoValue::from(tr_snap.recharge_num)),
            ("totalActivePoint".into(), DtoValue::from(100u32)),
            ("todayActivePoint".into(), DtoValue::from(100u32)),
            ("taskRewardStatus".into(), DtoValue::Map(BTreeMap::new())),
        ]);
        if include_rounds {
            let vb: BTreeMap<String, DtoValue> = tr_snap
                .va_buy
                .iter()
                .map(|(k, v)| (k.to_string(), DtoValue::from(*v)))
                .collect();
            m.insert("gotNum".into(), DtoValue::from(st.count));
            m.insert("vaBuy".into(), DtoValue::Map(vb));
        }
        DtoValue::Map(m)
    }

    pub fn soul_stone_get_info(&mut self, uid: u64) -> DtoValue { self.info_dto(uid, Self::SUB_SOUL, true) }
    pub fn famous_get_info(&mut self, uid: u64) -> DtoValue { self.info_dto(uid, Self::SUB_FAMOUS, false) }
    pub fn top_animal_get_info(&mut self, uid: u64) -> DtoValue { self.info_dto(uid, Self::SUB_ANIMAL, true) }

    pub fn soul_stone_raffle(&mut self, player: &mut PlayerState, _pos: u32, is_ten: bool, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        const WHOLE: &[u32] = &[4_600_101, 4_600_102, 4_600_103, 4_600_104];
        const FRAGS: &[u32] = &[4_700_110, 4_700_111, 4_700_112, 4_700_113, 4_700_401];
        self.inner.draw_festival(Self::SUB_SOUL, player, if is_ten { 10 } else { 1 }, Self::TOKEN_SOUL_STONE, None, "not_enough_soul_stone_tokens", 1, now_ts, |rng, i| {
            if (is_ten && i == 9) || rng.gen_below(100) < 15 { (rng.pick(WHOLE), 1) } else { (rng.pick(FRAGS), 5) }
        })
    }

    pub fn famous_raffle(&mut self, player: &mut PlayerState, pos: u32, use_type: u32, is_ten: bool, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let featured = RED_HERO_FRAGS[(pos.saturating_sub(1) as usize) % RED_HERO_FRAGS.len()];
        let err = if use_type == 0 { "not_enough_recruit_seal" } else { "not_enough_famous_tokens" };
        self.inner.draw_festival(Self::SUB_FAMOUS, player, if is_ten { 10 } else { 1 }, Self::TOKEN_FAMOUS, Some(use_type == 0), err, 10, now_ts, |rng, _| {
            if rng.gen_below(100) < 45 { (featured, 5) } else { (rng.pick(ORANGE_HERO_FRAGS), 5) }
        })
    }

    pub fn top_animal_raffle(&mut self, player: &mut PlayerState, pos: u32, is_ten: bool, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let idx = pos.saturating_sub(1) % 2;
        self.inner.draw_festival(Self::SUB_ANIMAL, player, if is_ten { 10 } else { 1 }, Self::TOKEN_TOP_ANIMAL, None, "not_enough_top_animal_tokens", 1, now_ts, |rng, i| {
            if (is_ten && i == 9) || rng.gen_below(100) < 10 { (5_400_001 + idx, 1) } else { (5_500_001 + idx, 5) }
        })
    }

    pub fn soul_stone_open_box(&mut self, player: &mut PlayerState, box_id: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let &req = [50u32, 100, 200, 300, 400].get(box_id.wrapping_sub(1) as usize).ok_or("invalid_box_id")?;
        let (etid, eqty) = match box_id { 1..=4 => (39238, 10 << (box_id - 1)), _ => (20080, 80) };
        self.inner.claim_box(
            player.uid, Self::SUB_SOUL, 0, 0, player, box_id, req, "score_not_enough",
            Some((5, 400, true)), Some(4),
            &[RewardEntry::Item { tid: Self::TOKEN_SOUL_STONE, qty: 10 }, RewardEntry::Item { tid: etid, qty: eqty }],
            false, now_ts,
        )
    }

    pub fn famous_open_box(&mut self, player: &mut PlayerState, box_id: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let &req = [100u32, 300, 600, 1000].get(box_id.wrapping_sub(1) as usize).ok_or("invalid_box_id")?;
        let frag_tid = RED_HERO_FRAGS[(box_id as usize) % RED_HERO_FRAGS.len()];
        self.inner.claim_box(
            player.uid, Self::SUB_FAMOUS, 0, 0, player, box_id, req, "score_not_enough",
            None, None, &[RewardEntry::Item { tid: frag_tid, qty: box_id * 10 }], false, now_ts,
        )
    }

    pub fn top_animal_open_box(&mut self, player: &mut PlayerState, box_id: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let &req = [50u32, 100, 200, 300, 400].get(box_id.wrapping_sub(1) as usize).ok_or("invalid_box_id")?;
        self.inner.claim_box(
            player.uid, Self::SUB_ANIMAL, 0, 0, player, box_id, req, "score_not_enough",
            Some((5, 400, true)), None,
            &[RewardEntry::Item { tid: Self::TOKEN_TOP_ANIMAL, qty: 5 }, RewardEntry::Item { tid: 5_500_001, qty: box_id * 5 }],
            false, now_ts,
        )
    }

    pub fn claim_task_reward(&mut self, player: &mut PlayerState, token_tid: u32, task_id: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let sub = match token_tid {
            Self::TOKEN_SOUL_STONE => Self::SUB_SOUL,
            Self::TOKEN_TOP_ANIMAL => Self::SUB_ANIMAL,
            _ => Self::SUB_FAMOUS,
        };
        let mut st = self.inner.entry_mut(player.uid, sub, 0, 0).clone();
        if !st.claimed_tasks.insert(task_id) { return Err("task_already_claimed"); }
        let pushes = grant_rewards_to_player(player, &[RewardEntry::Item { tid: token_tid, qty: 2 }], now_ts)?;
        self.inner.states.insert((player.uid, sub), st);
        Ok((DtoValue::array([DtoValue::array([DtoValue::from(4u32), DtoValue::from(token_tid), DtoValue::from(2u32)])]), pushes))
    }
}

#[derive(Debug, Clone)]
pub struct LimitArmRaffleEngine(ParameterizedSecondaryEngine);

impl LimitArmRaffleEngine {
    pub fn new(seed: u64) -> Self { Self(ParameterizedSecondaryEngine::new(seed, 0xD44F_1884)) }

    pub fn get_info(&mut self, uid: u64) -> DtoValue {
        let st = self.0.entry_mut(uid, 0, 0, 0);
        DtoValue::map([
            ("count", DtoValue::from(st.count)),
            ("point", DtoValue::from(st.score)),
            ("myRank", DtoValue::from(u32::from(st.score > 0))),
            ("rank", DtoValue::Array(Vec::new())),
            ("boxReward", dto_u32_set(&st.claimed_boxes)),
        ])
    }

    pub fn raffle(&mut self, player: &mut PlayerState, num: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if num != 1 && num != 10 { return Err("invalid_arm_raffle_num"); }
        let cost: i64 = if num == 1 { 280 } else { 2_680 };
        if player.gold < cost { return Err("not_enough_gold"); }
        let mut sp = player.clone();
        let mut st = self.0.entry_mut(sp.uid, 0, 0, 0).clone();
        sp.gold -= cost;
        st.count += num;
        st.score += num * 10;

        const ARM_FRAGS: &[u32] = &[3_145_001, 3_145_002, 3_145_003, 3_145_004];
        let (mut item_map, mut bag_deltas) = (BTreeMap::new(), Vec::new());
        for _ in 0..num {
            let tid = self.0.rng.pick(ARM_FRAGS);
            bag_deltas.extend(sp.bag.add_item(tid, 2, now_ts)?);
            let prev = item_map.get(&tid.to_string()).and_then(DtoValue::as_u32).unwrap_or(0);
            item_map.insert(tid.to_string(), DtoValue::from(prev + 2));
        }
        self.0.states.insert((sp.uid, 0), st);
        *player = sp;
        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) { pushes.push(bp); }
        pushes.push(PlayerState::build_user_update_push([("gold", DtoValue::from(player.gold))], now_ts));
        Ok((DtoValue::map([("myRank", DtoValue::from(1u32)), ("rank", DtoValue::Array(Vec::new())), ("drop", DtoValue::map([("item", DtoValue::Map(item_map))]))]), pushes))
    }

    pub fn get_box_reward(&mut self, player: &mut PlayerState, box_idx_0based: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let &req = [50u32, 150, 300, 600].get(box_idx_0based as usize).ok_or("invalid_arm_box")?;
        self.0.claim_box(
            player.uid, 0, 0, 0, player, box_idx_0based, req, "point_not_enough",
            None, None, &[RewardEntry::Item { tid: 3_145_001, qty: 5 * (box_idx_0based + 1) }], false, now_ts,
        )
    }
}

#[derive(Debug, Clone)]
pub struct SecondaryRaffleHub {
    pub godarm: GodArmRaffleEngine,
    pub hero_legend: HeroLegendRaffleEngine,
    pub festival: ActivityRecruitEngine,
    pub limit_arm: LimitArmRaffleEngine,
}

impl SecondaryRaffleHub {
    pub fn new(seed: u64) -> Self {
        Self {
            godarm: GodArmRaffleEngine::new(seed),
            hero_legend: HeroLegendRaffleEngine::new(seed),
            festival: ActivityRecruitEngine::new(seed),
            limit_arm: LimitArmRaffleEngine::new(seed),
        }
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let mut root = BTreeMap::new();
        for (k, v) in [
            ("godarm", self.godarm.0.export_sub(uid, 0)),
            ("hero_legend", self.hero_legend.0.export_sub(uid, 0)),
            ("soul_stone", self.festival.inner.export_sub(uid, ActivityRecruitEngine::SUB_SOUL)),
            ("famous_hero", self.festival.inner.export_sub(uid, ActivityRecruitEngine::SUB_FAMOUS)),
            ("top_animal", self.festival.inner.export_sub(uid, ActivityRecruitEngine::SUB_ANIMAL)),
            ("limit_arm", self.limit_arm.0.export_sub(uid, 0)),
        ] {
            if let Some(dto) = v { root.insert(k.into(), dto); }
        }
        (!root.is_empty()).then_some(DtoValue::Map(root))
    }

    pub fn clear_player_state(&mut self, uid: u64) {
        for sub in 0..=4 {
            self.godarm.0.states.remove(&(uid, sub));
            self.hero_legend.0.states.remove(&(uid, sub));
            self.festival.inner.states.remove(&(uid, sub));
            self.festival.pay_trackers.remove(&(uid, sub));
            self.limit_arm.0.states.remove(&(uid, sub));
        }
    }

    pub fn import_player_state(&mut self, uid: u64, val: &DtoValue) {
        let Some(root) = val.as_map() else { return };
        if let Some(m) = root.get("godarm").and_then(DtoValue::as_map) { self.godarm.0.import_sub(uid, 0, m, 0, 0); }
        if let Some(m) = root.get("hero_legend").and_then(DtoValue::as_map) { self.hero_legend.0.import_sub(uid, 0, m, 1, 9); }
        if let Some(m) = root.get("soul_stone").and_then(DtoValue::as_map) { self.festival.inner.import_sub(uid, ActivityRecruitEngine::SUB_SOUL, m, 0, 0); }
        if let Some(m) = root.get("famous_hero").and_then(DtoValue::as_map) { self.festival.inner.import_sub(uid, ActivityRecruitEngine::SUB_FAMOUS, m, 0, 0); }
        if let Some(m) = root.get("top_animal").and_then(DtoValue::as_map) { self.festival.inner.import_sub(uid, ActivityRecruitEngine::SUB_ANIMAL, m, 0, 0); }
        if let Some(m) = root.get("limit_arm").and_then(DtoValue::as_map) { self.limit_arm.0.import_sub(uid, 0, m, 0, 0); }
    }

    pub fn dispatch_rpc(
        &mut self,
        method: &str,
        args: &[DtoValue],
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Option<Result<(DtoValue, Vec<PushPacket>), &'static str>> {
        let norm = method.strip_prefix("tm").and_then(|r| {
            let mut c = r.chars();
            let first = c.next()?;
            first.is_ascii_uppercase().then(|| format!("{}{}", first.to_ascii_lowercase(), c.as_str()))
        });
        let m = norm.as_deref().unwrap_or(method);
        let pos_u32 = |i: usize, def: u32, err: &'static str| crate::engine::parse_optional_positive_dto_u32(args.get(i), err).map(|o| o.unwrap_or(def));
        let nonneg_u32 = |i: usize, def: u32, err: &'static str| crate::engine::parse_optional_nonneg_dto_u32(args.get(i), err).map(|o| o.unwrap_or(def));

        let mut run = || -> Result<Option<(DtoValue, Vec<PushPacket>)>, &'static str> {
            Ok(Some(match m {
                "godarmRaffle.getInfo" => (self.godarm.get_info(player.uid, now_ts), Vec::new()),
                "godarmRaffle.singleRaffle" => self.godarm.draw(player, false, now_ts)?,
                "godarmRaffle.multiRaffle" => self.godarm.draw(player, true, now_ts)?,
                "godarmRaffle.receiveLuckHeroGift" => self.godarm.receive_luck_gift(
                    player, pos_u32(0, 500, "invalid_godarm_luck_score")?, nonneg_u32(1, 0, "invalid_godarm_choice")?, now_ts,
                )?,
                "heroLegendRaffle.getInfo" => (self.hero_legend.get_info(player.uid, now_ts), Vec::new()),
                "heroLegendRaffle.buyToken" => self.hero_legend.buy_token(player, pos_u32(0, 1, "invalid_buy_num")?, now_ts)?,
                "heroLegendRaffle.raffle" => self.hero_legend.raffle(player, pos_u32(0, 1, "invalid_raffle_num")?, now_ts)?,
                "heroLegendRaffle.receiveReward" => self.hero_legend.receive_reward(
                    player, pos_u32(0, 1, "invalid_herolegend_box")?, nonneg_u32(1, 0, "invalid_herolegend_choice")?, now_ts,
                )?,
                "activitySoulStoneRecruit.getInfo" => (self.festival.soul_stone_get_info(player.uid), Vec::new()),
                "activitySoulStoneRecruit.raffle" => self.festival.soul_stone_raffle(
                    player, pos_u32(0, 1, "invalid_raffle_pos")?, args.get(1).and_then(DtoValue::as_bool).unwrap_or(false), now_ts,
                )?,
                "activitySoulStoneRecruit.openBox" => self.festival.soul_stone_open_box(player, parse_optional_box_id_arg(args)?, now_ts)?,
                "activitySoulStoneRecruit.getTaskReward" => self.festival.claim_task_reward(
                    player, ActivityRecruitEngine::TOKEN_SOUL_STONE, pos_u32(0, 1, "invalid_task_id")?, now_ts,
                )?,
                "activityFamousRaffle.getInfo" => (self.festival.famous_get_info(player.uid), Vec::new()),
                "activityFamousRaffle.raffle" => self.festival.famous_raffle(
                    player, pos_u32(0, 1, "invalid_raffle_pos")?, nonneg_u32(1, 1, "invalid_use_type")?,
                    args.get(2).and_then(DtoValue::as_bool).unwrap_or(false), now_ts,
                )?,
                "activityFamousRaffle.openBox" => self.festival.famous_open_box(player, parse_optional_box_id_arg(args)?, now_ts)?,
                "activityFamousRaffle.getTaskReward" => self.festival.claim_task_reward(
                    player, ActivityRecruitEngine::TOKEN_FAMOUS, pos_u32(0, 1, "invalid_task_id")?, now_ts,
                )?,
                "activityTopAnimalRecruit.getInfo" => (self.festival.top_animal_get_info(player.uid), Vec::new()),
                "activityTopAnimalRecruit.raffle" => self.festival.top_animal_raffle(
                    player, pos_u32(0, 1, "invalid_raffle_pos")?, args.get(1).and_then(DtoValue::as_bool).unwrap_or(false), now_ts,
                )?,
                "activityTopAnimalRecruit.openBox" => self.festival.top_animal_open_box(player, parse_optional_box_id_arg(args)?, now_ts)?,
                "activityTopAnimalRecruit.getTaskReward" => self.festival.claim_task_reward(
                    player, ActivityRecruitEngine::TOKEN_TOP_ANIMAL, pos_u32(0, 1, "invalid_task_id")?, now_ts,
                )?,
                "raffleArm.getInfo" => (self.limit_arm.get_info(player.uid), Vec::new()),
                "raffleArm.raffle" => self.limit_arm.raffle(player, pos_u32(0, 1, "invalid_arm_raffle_num")?, now_ts)?,
                "raffleArm.getBoxReward" => self.limit_arm.get_box_reward(player, nonneg_u32(0, 0, "invalid_arm_box")?, now_ts)?,
                "activitySoulStoneRecruit.useVoucher"
                | "activityTopAnimalRecruit.useVoucher"
                | "raffleArm.reciveRankReward"
                | "raffleArm.enter"
                | "raffleArm.leave" => (DtoValue::from("ok"), Vec::new()),
                _ => return Ok(None),
            }))
        };
        run().transpose()
    }
}

// ============================================================================
// 3. Unified `BaseShopData` Shop Subsystem (`shop.*` & `tmShop.*`, `shop_type` 1..=35)
// ============================================================================

pub const SHOP_REFRESH_TOKEN_TID: u32 = 16001;
pub const SHOP_REFRESH_TYPE_FREE: u32 = 1;
pub const SHOP_REFRESH_TYPE_ITEM: u32 = 2;
pub const SHOP_REFRESH_TYPE_MONEY: u32 = 3;
pub const SHOP_REFRESH_TYPE_ADD_FREE: u32 = 4;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ShopCurrency {
    Copper,
    Gold,
    ArenaCoin,
    HeroSoul,
    PriceType(u32),
}

impl ShopCurrency {
    pub const fn from_price_type(pt: u32) -> Self {
        match pt {
            1 => Self::Copper,
            2 => Self::Gold,
            9 => Self::ArenaCoin,
            15 => Self::HeroSoul,
            other => Self::PriceType(other),
        }
    }
    pub const fn price_type_id(self) -> u32 {
        match self {
            Self::Copper => 1,
            Self::Gold => 2,
            Self::ArenaCoin => 9,
            Self::HeroSoul => 15,
            Self::PriceType(pt) => pt,
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ShopNeedItem {
    pub kind: u32,
    pub tid: u32,
    pub qty: u32,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ShopOffer {
    pub idx: u32,
    pub id: u32,
    pub reward_type: u32,
    pub item_tid: u32,
    pub item_qty: u32,
    pub currency: ShopCurrency,
    pub unit_price: u64,
    pub max_buy: u32,
    pub bought: u32,
    pub need_item: Option<ShopNeedItem>,
    pub increase_steps: &'static [(u32, u64)],
    pub vip_lv_inc: u32,
    pub vip_buy_table: &'static [(u32, u32)],
}

impl ShopOffer {
    pub fn effective_max_buy(&self, vip: u32, is_multi: bool) -> u32 {
        if self.max_buy == u32::MAX { return u32::MAX; }
        let mut limit = if is_multi { self.max_buy.saturating_mul(5) } else { self.max_buy };
        if !self.vip_buy_table.is_empty() {
            let extra = self.vip_buy_table.iter().find(|&&(v_lv, _)| vip <= v_lv).or_else(|| self.vip_buy_table.last()).map_or(0, |s| s.1);
            limit = limit.saturating_add(extra);
        } else if self.vip_lv_inc > 0 {
            limit = limit.saturating_add(vip.saturating_mul(self.vip_lv_inc));
        }
        limit
    }

    pub fn total_cost_for(&self, buy_num: u32) -> Option<u64> {
        if buy_num == 0 { return Some(0); }
        if self.increase_steps.is_empty() {
            return u64::try_from(u128::from(self.unit_price).checked_mul(u128::from(buy_num))?).ok();
        }
        let mut cursor = u64::from(self.bought);
        let end = cursor + u64::from(buy_num);
        let mut total = 0u128;
        for &(up_to, step_add) in self.increase_steps {
            let step_end = if up_to == u32::MAX { end } else { end.min(u64::from(up_to)) };
            if cursor < step_end {
                let unit = u128::from(self.unit_price).checked_add(u128::from(step_add))?;
                total = total.checked_add(u128::from(step_end - cursor).checked_mul(unit)?)?;
                cursor = step_end;
                if cursor >= end { break; }
            }
        }
        if cursor < end {
            let tail_add = self.increase_steps.last().map_or(0, |s| s.1);
            let unit = u128::from(self.unit_price).checked_add(u128::from(tail_add))?;
            total = total.checked_add(u128::from(end - cursor).checked_mul(unit)?)?;
        }
        u64::try_from(total).ok()
    }

    pub fn to_dto(&self) -> DtoValue {
        let wire_max = if self.max_buy == u32::MAX { -1 } else { i64::from(self.max_buy) };
        DtoValue::map([
            ("idx", DtoValue::from(self.idx)),
            ("id", DtoValue::from(self.id)),
            ("num", DtoValue::from(self.bought)),
            ("buy_num", DtoValue::from(self.bought)),
            ("item_tid", DtoValue::from(self.item_tid)),
            ("item_num", DtoValue::from(self.item_qty)),
            ("price", DtoValue::from(self.unit_price)),
            ("max_num", DtoValue::from(wire_max)),
        ])
    }
}

type StaticWareRow = (u32, u32, u32, u32, u32, u64, i32, u32, u32, u32);

const INC_STAMINA_PILL: &[(u32, u64)] = &[(3, 0), (5, 10), (7, 20), (9, 30), (11, 40), (13, 50), (15, 60), (17, 70), (999, 80)];
const INC_EXP_BOOK: &[(u32, u64)] = &[(2, 0), (4, 10), (6, 20), (8, 30), (10, 40), (12, 50), (14, 60), (16, 70), (999, 80)];
const INC_REVIVE: &[(u32, u64)] = &[(1, 0), (2, 10), (3, 20), (4, 30), (5, 40), (6, 50), (7, 60), (8, 70), (9, 80), (10, 90)];
const INC_COMPASS: &[(u32, u64)] = &[
    (3, 0), (6, 10), (9, 20), (12, 30), (15, 40), (18, 50), (21, 60), (24, 70),
    (27, 80), (30, 90), (33, 100), (36, 110), (39, 120), (42, 130), (45, 140), (99_999, 150),
];
const INC_REBEL_TOKEN: &[(u32, u64)] = &[(5, 0), (10, 5), (20, 10), (30, 20), (40, 25), (999, 30)];
const INC_PET_BOX: &[(u32, u64)] = &[(1, 0), (2, 20), (999, 40)];

const VIP_BUY_PILL: &[(u32, u32)] = &[(0, 5), (1, 14), (2, 17), (3, 18), (4, 19), (5, 20), (6, 22), (7, 24), (8, 26), (9, 28), (10, 30), (11, 32), (12, 34), (13, 36), (14, 38), (15, 40), (16, 42)];
const VIP_BUY_GOLD_BOX: &[(u32, u32)] = &[(0, 0), (1, 1), (2, 3), (3, 5), (4, 7), (5, 9), (6, 11), (7, 13), (8, 15), (9, 17), (10, 19), (11, 21), (12, 23), (13, 25), (14, 27), (15, 29), (16, 31)];
const VIP_BUY_EXP_BOOK: &[(u32, u32)] = &[(0, 0), (1, 2), (2, 4), (3, 6), (4, 8), (5, 10), (6, 12), (7, 14), (8, 16), (9, 18), (10, 20), (11, 22), (12, 24), (13, 26), (14, 28), (15, 30), (16, 32)];
const VIP_BUY_BLUE_TREAS: &[(u32, u32)] = &[(0, 0), (1, 4), (2, 8), (3, 12), (4, 16), (5, 20), (6, 24), (7, 28), (8, 32), (9, 36), (10, 40), (11, 44), (12, 48), (13, 52), (14, 56), (15, 60), (16, 64)];
const VIP_BUY_REBEL: &[(u32, u32)] = &[(0, 0), (1, 5), (2, 10), (3, 15), (4, 20), (5, 25), (6, 30), (7, 35), (8, 40), (9, 45), (10, 50), (11, 55), (12, 60), (13, 65), (14, 70), (15, 75), (16, 80)];

struct ShopStaticData {
    wares: HashMap<(u32, bool, u32), StaticWareRow>,
    catalogs: HashMap<u32, Vec<StaticWareRow>>,
}

fn shop_static_data() -> &'static ShopStaticData {
    static DATA: OnceLock<ShopStaticData> = OnceLock::new();
    DATA.get_or_init(|| {
        let raw = crate::decode_zlib_str(include_bytes!("data/shop_wares.tsv.zlib"));
        let (wares_part, cat_part) = raw.split_once("\n---CATALOG---\n").expect("catalog section in shop_wares.tsv.zlib");
        let mut wares = HashMap::with_capacity(4096);
        for line in wares_part.lines() {
            let mut it = line.split('\t');
            let (Some(st), Some(tm), Some(id), Some(rt), Some(tid), Some(qty), Some(pt), Some(pr), Some(lim)) = (
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse::<u8>().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
            ) else { continue };
            wares.insert((st, tm != 0, id), (id, rt, tid, qty, pt, pr, lim, 0, 0, 0));
        }
        let mut catalogs: HashMap<u32, Vec<StaticWareRow>> = HashMap::with_capacity(32);
        for line in cat_part.lines() {
            let mut it = line.split('\t');
            let (Some(ck), Some(id), Some(rt), Some(tid), Some(qty), Some(pt), Some(pr), Some(lim), Some(nk), Some(ntid), Some(nqty)) = (
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
                it.next().and_then(|s| s.parse().ok()),
            ) else { continue };
            catalogs.entry(ck).or_default().push((id, rt, tid, qty, pt, pr, lim, nk, ntid, nqty));
        }
        ShopStaticData { wares, catalogs }
    })
}

fn catalog_rows_for_shop(shop_type: u32, is_time_machine: bool) -> &'static [StaticWareRow] {
    let key = match (shop_type, is_time_machine) {
        (7, true) => 107,
        (11, _) | (18, _) => 18,
        (st @ (2 | 3 | 5 | 7 | 9 | 10 | 12..=17 | 19..=32 | 34 | 35), _) => st,
        _ => 2,
    };
    shop_static_data().catalogs.get(&key).map_or(&[], Vec::as_slice)
}

fn build_gold_shop_offers() -> Vec<ShopOffer> {
    shop_static_data()
        .catalogs
        .get(&8)
        .map_or(&[][..], Vec::as_slice)
        .iter()
        .enumerate()
        .map(|(i, &row)| {
            let mut o = offer_from_static_row((i as u32) + 1, row);
            o.increase_steps = match o.id {
                1 | 2 => INC_STAMINA_PILL,
                9 => INC_EXP_BOOK,
                18 => INC_REVIVE,
                19 => INC_COMPASS,
                20 => INC_REBEL_TOKEN,
                23 => INC_PET_BOX,
                _ => &[],
            };
            o.vip_buy_table = match o.id {
                1 | 2 => VIP_BUY_PILL,
                3 => VIP_BUY_GOLD_BOX,
                9 => VIP_BUY_EXP_BOOK,
                11 => VIP_BUY_BLUE_TREAS,
                20 => VIP_BUY_REBEL,
                _ => &[],
            };
            o.vip_lv_inc = match o.id { 4 => 5, 19 => 3, _ => 0 };
            o
        })
        .collect()
}

#[derive(Debug, Clone, Copy)]
struct ShopTypeConfig {
    is_random_refresh: bool,
    slot_count: usize,
    free_upper_limit: u32,
    free_cd_secs: u64,
    refresh_token_qty: u32,
    refresh_res_type: Option<u32>,
    refresh_price: u64,
    daily_refresh_limit: u32,
}

fn config_for_shop_type(shop_type: u32) -> ShopTypeConfig {
    let (is_random_refresh, slot_count, free_upper_limit, free_cd_secs, refresh_token_qty, refresh_res_type, refresh_price, daily_refresh_limit) = match shop_type {
        1  => (true,  6,  3,  7_200, 1, None,     20, 40),
        3  => (true,  6, 10,  7_200, 1, Some(15), 20, 40),
        10 => (true,  6, 10,  7_200, 1, Some(23), 200, 20),
        12 => (true,  6,  0,  7_200, 2, None,    100, 20),
        14 => (true,  6, 10,  7_200, 1, Some(28), 20, 18),
        19 => (true,  8, 10,  7_200, 1, Some(34), 20, 15),
        21 => (true,  6, 10,  7_200, 1, Some(46), 20, 20),
        22 => (true,  6, 10, 21_600, 1, Some(50), 20, 20),
        23 => (true,  6, 10, 21_600, 1, Some(53), 20, 30),
        _  => (false, 0,  0, 86_400, 0, None,     20, 20),
    };
    ShopTypeConfig { is_random_refresh, slot_count, free_upper_limit, free_cd_secs, refresh_token_qty, refresh_res_type, refresh_price, daily_refresh_limit }
}

fn offer_from_static_row(idx: u32, row: StaticWareRow) -> ShopOffer {
    let (id, reward_type, item_tid, item_qty, pt, unit_price, lim, nkind, ntid, nqty) = row;
    ShopOffer {
        idx,
        id,
        reward_type,
        item_tid,
        item_qty,
        currency: ShopCurrency::from_price_type(pt),
        unit_price,
        max_buy: if lim < 0 { u32::MAX } else { lim as u32 },
        bought: 0,
        need_item: (nkind > 0).then_some(ShopNeedItem { kind: nkind, tid: ntid, qty: nqty }),
        increase_steps: &[],
        vip_lv_inc: 0,
        vip_buy_table: &[],
    }
}

#[derive(Debug, Clone)]
pub struct PlayerShopSheet {
    pub shop_type: u32,
    pub is_time_machine: bool,
    pub goods_key_int: u32,
    pub goods_key: String,
    pub refresh_epoch: u64,
    pub free_num: u32,
    pub refresh_free_num: u32,
    pub refresh_num: u32,
    pub refresh_item_num: u32,
    pub last_free_num_time: u64,
    pub is_multi: bool,
    pub normal_auto_buy_gold_limit: u32,
    pub quick_buy_items: Vec<u32>,
    pub quick_buy_heroes: Vec<u32>,
    pub offers: Vec<ShopOffer>,
}

#[derive(Debug, Clone)]
pub struct ShopEngine {
    sheets: BTreeMap<(u64, u32), PlayerShopSheet>,
    rng: Rng64,
    seq: u64,
}

impl Default for ShopEngine {
    fn default() -> Self { Self::new() }
}

impl ShopEngine {
    pub fn new() -> Self {
        Self { sheets: BTreeMap::new(), rng: Rng64::new(0x5A09_CA7A_1065_BEEF), seq: 0 }
    }

    fn generate_offers(rng: &mut Rng64, shop_type: u32, is_time_machine: bool) -> Vec<ShopOffer> {
        if shop_type == 1 {
            return vec![
                offer_from_static_row(1, (101, 4, 16011, 1, 1, 10_000, 5, 0, 0, 0)),
                offer_from_static_row(2, (102, 4, 16012, 1, 2, 250, 3, 0, 0, 0)),
                offer_from_static_row(3, (103, 4, 17002, 5, 2, 100, 10, 0, 0, 0)),
                offer_from_static_row(4, (1, 1, 0, 10_000, 2, 10, 1, 0, 0, 0)),
                offer_from_static_row(5, (2, 1, 0, 30_000, 2, 30, 1, 0, 0, 0)),
                offer_from_static_row(6, (3, 1, 0, 50_000, 2, 50, 1, 0, 0, 0)),
            ];
        }
        if shop_type == 8 { return build_gold_shop_offers(); }
        let cfg = config_for_shop_type(shop_type);
        let pool = catalog_rows_for_shop(shop_type, is_time_machine);
        if cfg.is_random_refresh && pool.len() > cfg.slot_count && cfg.slot_count > 0 {
            let start = rng.gen_below(pool.len() as u32) as usize;
            return (0..cfg.slot_count).map(|i| offer_from_static_row((i as u32) + 1, pool[(start + i) % pool.len()])).collect();
        }
        pool.iter().enumerate().map(|(i, &row)| offer_from_static_row((i as u32) + 1, row)).collect()
    }

    fn sheet_map_key(shop_type: u32, is_tm: bool) -> u32 {
        if is_tm { shop_type | 0x8000_0000 } else { shop_type }
    }

    fn normalize_free_timer(sheet: &mut PlayerShopSheet, cfg: ShopTypeConfig, now_ts: u64) {
        if sheet.last_free_num_time == 0 || sheet.last_free_num_time > now_ts {
            sheet.last_free_num_time = now_ts;
        }
        if cfg.free_upper_limit == 0 || cfg.free_cd_secs == 0 {
            sheet.free_num = 0;
            return;
        }
        if sheet.free_num >= cfg.free_upper_limit {
            (sheet.free_num, sheet.last_free_num_time) = (cfg.free_upper_limit, now_ts);
            return;
        }
        let ticks = (now_ts.saturating_sub(sheet.last_free_num_time) / cfg.free_cd_secs) as u32;
        if ticks > 0 {
            sheet.free_num = sheet.free_num.saturating_add(ticks).min(cfg.free_upper_limit);
            sheet.last_free_num_time = if sheet.free_num >= cfg.free_upper_limit {
                now_ts
            } else {
                sheet.last_free_num_time.saturating_add(u64::from(ticks) * cfg.free_cd_secs)
            };
        }
    }

    fn ensure_sheet_ext(&mut self, uid: u64, shop_type: u32, is_time_machine: bool, now_ts: u64) -> &mut PlayerShopSheet {
        let key = Self::sheet_map_key(shop_type, is_time_machine);
        let cfg = config_for_shop_type(shop_type);
        let (rng, seq) = (&mut self.rng, &mut self.seq);
        let sheet = self.sheets.entry((uid, key)).or_insert_with(|| {
            *seq += 1;
            PlayerShopSheet {
                shop_type,
                is_time_machine,
                goods_key_int: 0,
                goods_key: "0".into(),
                refresh_epoch: 0,
                free_num: cfg.free_upper_limit,
                refresh_free_num: 0,
                refresh_num: 0,
                refresh_item_num: 0,
                last_free_num_time: now_ts,
                is_multi: false,
                normal_auto_buy_gold_limit: 0,
                quick_buy_items: Vec::new(),
                quick_buy_heroes: Vec::new(),
                offers: Self::generate_offers(rng, shop_type, is_time_machine),
            }
        });
        Self::normalize_free_timer(sheet, cfg, now_ts);
        sheet
    }

    fn encode_va_shop(offers: &[ShopOffer], goods_key_int: u32) -> DtoValue {
        let mut groups = vec![DtoValue::Array(Vec::new()); goods_key_int as usize];
        groups.push(DtoValue::Array(offers.iter().map(ShopOffer::to_dto).collect()));
        DtoValue::Array(groups)
    }

    fn encode_goods_list_map(offers: &[ShopOffer]) -> DtoValue {
        DtoValue::Map(offers.iter().map(|o| (o.idx.to_string(), o.to_dto())).collect())
    }

    pub fn get_info(&mut self, uid: u64, shop_type: u32, now_ts: u64) -> DtoValue {
        self.get_info_ext(uid, shop_type, false, now_ts)
    }

    pub fn get_info_ext(&mut self, uid: u64, shop_type: u32, is_time_machine: bool, now_ts: u64) -> DtoValue {
        let cfg = config_for_shop_type(shop_type);
        let sheet = self.ensure_sheet_ext(uid, shop_type, is_time_machine, now_ts);
        let wire_goods_key = if shop_type == 1 && sheet.refresh_epoch == 0 {
            DtoValue::from(sheet.goods_key.as_str())
        } else {
            DtoValue::from(sheet.goods_key_int)
        };
        let refresh_cd = now_ts + cfg.free_cd_secs;
        DtoValue::map([
            ("open", DtoValue::from(true)),
            ("open_time", DtoValue::from(now_ts)),
            ("refresh_time", DtoValue::from(refresh_cd)),
            ("refresh_cd", DtoValue::from(refresh_cd)),
            ("refresh_free_num", DtoValue::from(sheet.refresh_free_num)),
            ("free_refresh_num", DtoValue::from(sheet.free_num)),
            ("refresh_num", DtoValue::from(sheet.refresh_num)),
            ("gold_refresh_num", DtoValue::from(sheet.refresh_num)),
            ("refresh_item_num", DtoValue::from(sheet.refresh_item_num)),
            ("goods_key", wire_goods_key),
            ("free_num", DtoValue::from(sheet.free_num)),
            ("last_free_num_time", DtoValue::from(sheet.last_free_num_time)),
            ("multi_tag", DtoValue::from(u32::from(sheet.is_multi))),
            ("point", DtoValue::from(0u32)),
            ("va_shop", Self::encode_va_shop(&sheet.offers, sheet.goods_key_int)),
            ("goods_list", Self::encode_goods_list_map(&sheet.offers)),
            ("va_quick_buy", DtoValue::map([
                ("item", DtoValue::array(sheet.quick_buy_items.iter().copied().map(DtoValue::from))),
                ("hero", DtoValue::array(sheet.quick_buy_heroes.iter().copied().map(DtoValue::from))),
            ])),
            ("va_normal_auto_buy", DtoValue::Array(Vec::new())),
            ("normal_auto_buy_gold_limit", DtoValue::from(sheet.normal_auto_buy_gold_limit)),
        ])
    }

    #[allow(clippy::too_many_arguments)]
    pub fn buy(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        goods_key: &str,
        idx: u32,
        offer_id: u32,
        buy_num: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let is_tm = player.is_tm;
        self.buy_ext(player, shop_type, is_tm, goods_key, idx, offer_id, buy_num, now_ts)
    }

    #[allow(clippy::too_many_arguments)]
    pub fn buy_ext(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        is_time_machine: bool,
        goods_key: &str,
        idx: u32,
        offer_id: u32,
        buy_num: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if buy_num == 0 { return Err("invalid_buy_num"); }
        let vip = player.vip;
        let (matched_idx, offer) = {
            let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
            if !goods_key.is_empty() && goods_key != sheet.goods_key && goods_key != sheet.goods_key_int.to_string() {
                return Err("stale_goods_key");
            }
            let pos = sheet.offers.iter().position(|o| {
                (o.idx == idx && (offer_id == 0 || o.id == offer_id)) || (offer_id != 0 && o.id == offer_id)
            });
            let found = if let Some(p) = pos {
                &sheet.offers[p]
            } else {
                let lookup_id = if offer_id != 0 { offer_id } else { idx };
                let table = &shop_static_data().wares;
                let static_row = table
                    .get(&(shop_type, is_time_machine, lookup_id))
                    .or_else(|| is_time_machine.then(|| table.get(&(shop_type, false, lookup_id))).flatten())
                    .copied()
                    .ok_or("offer_not_found")?;
                let next_idx = if idx != 0 && !sheet.offers.iter().any(|o| o.idx == idx) {
                    idx
                } else {
                    sheet.offers.iter().map(|o| o.idx).max().unwrap_or(0).saturating_add(1)
                };
                sheet.offers.push(offer_from_static_row(next_idx, static_row));
                sheet.offers.last().unwrap()
            };
            let max_buy = found.effective_max_buy(vip, sheet.is_multi);
            if max_buy != u32::MAX && found.bought.saturating_add(buy_num) > max_buy {
                return Err("exceed_buy_limit");
            }
            (found.idx, found.clone())
        };

        let total_qty = offer.item_qty.checked_mul(buy_num).ok_or("exceed_buy_limit")?;
        if offer.reward_type == 5 && total_qty > 1_000 { return Err("exceed_buy_limit"); }
        let total_cost = offer.total_cost_for(buy_num).ok_or("price_overflow")?;
        let price_type = offer.currency.price_type_id();

        if total_cost > 0 && player.currency_by_price_type(price_type) < total_cost {
            return Err(match price_type {
                1 => "not_enough_copper",
                2 => "not_enough_gold",
                9 => "not_enough_arena_coin",
                15 => "not_enough_hero_soul",
                _ => "not_enough_currency",
            });
        }
        let need_req_qty = if let Some(need) = offer.need_item {
            let err = if need.kind == 4 { "not_enough_need_items" } else { "not_enough_sacrifice_heroes" };
            let req_qty = need.qty.checked_mul(buy_num).ok_or(err)?;
            if need.kind == 4 && player.bag.count_by_tid(need.tid) < req_qty { return Err(err); }
            if need.kind == 5 {
                let bench = player.roster.heroes.iter().filter(|(&hid, h)| h.htid == need.tid && !player.roster.formation.contains(&hid)).count() as u32;
                if bench < req_qty { return Err(err); }
            }
            Some((need, req_qty))
        } else {
            None
        };

        let mut sp = player.clone();
        let (mut user_delta, mut bag_deltas, mut pre_pushes, mut deleted_hids) = (Vec::new(), Vec::new(), Vec::new(), Vec::new());

        if let Some(field) = sp.spend_currency_by_price_type(price_type, total_cost)? {
            user_delta.push(field);
        }
        if let Some((need, req_qty)) = need_req_qty {
            if need.kind == 4 { bag_deltas.extend(sp.bag.consume_item(need.tid, req_qty)?); }
            else if need.kind == 5 { deleted_hids = sp.roster.remove_bench_heroes_by_htid(need.tid, req_qty)?; }
        }
        match offer.reward_type {
            4 => bag_deltas.extend(sp.bag.add_item(offer.item_tid, total_qty, now_ts)?),
            5 => for _ in 0..total_qty { pre_pushes.push(sp.roster.recruit_hero_to_bench(offer.item_tid, 1, now_ts).1); },
            other_pt => if let Some(f) = sp.add_currency_by_price_type(other_pt, u64::from(total_qty)) { user_delta.push(f); },
        }

        if let Some(o) = self.ensure_sheet_ext(sp.uid, shop_type, is_time_machine, now_ts).offers.iter_mut().find(|o| o.idx == matched_idx) {
            o.bought = o.bought.saturating_add(buy_num);
        }
        *player = sp;

        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) { pre_pushes.insert(0, bp); }
        if !user_delta.is_empty() { pre_pushes.push(PlayerState::build_user_update_push(user_delta, now_ts)); }

        let ret = if deleted_hids.is_empty() {
            DtoValue::map([("ret", DtoValue::from("ok"))])
        } else {
            DtoValue::map([("ret", DtoValue::from("ok")), ("arr_del_hid", DtoValue::array(deleted_hids.into_iter().map(DtoValue::from)))])
        };
        Ok((ret, pre_pushes))
    }

    #[allow(clippy::type_complexity)]
    fn step_one_refresh(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        is_time_machine: bool,
        now_ts: u64,
    ) -> Result<(u32, Vec<BagDelta>, Option<(&'static str, DtoValue)>), &'static str> {
        let cfg = config_for_shop_type(shop_type);
        let max_paid = cfg.daily_refresh_limit + player.vip * 10;
        let (has_add_free, used_paid) = {
            let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
            (sheet.free_num > 0, sheet.refresh_num + sheet.refresh_item_num)
        };
        let (mut bag_deltas, mut user_field) = (Vec::new(), None);

        let cos_type = if has_add_free {
            let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
            sheet.free_num -= 1;
            sheet.last_free_num_time = now_ts;
            SHOP_REFRESH_TYPE_ADD_FREE
        } else {
            if used_paid >= max_paid { return Err("exceed_refresh_limit"); }
            if cfg.refresh_token_qty > 0 && player.bag.count_by_tid(SHOP_REFRESH_TOKEN_TID) >= cfg.refresh_token_qty {
                bag_deltas.extend(player.bag.consume_item(SHOP_REFRESH_TOKEN_TID, cfg.refresh_token_qty)?);
                self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts).refresh_item_num += 1;
                SHOP_REFRESH_TYPE_ITEM
            } else {
                let (pt, price) = if let Some(res_pt) = cfg.refresh_res_type.filter(|&pt| player.currency_by_price_type(pt) >= cfg.refresh_price) {
                    (res_pt, cfg.refresh_price)
                } else {
                    (2, if shop_type == 10 { 20 } else { cfg.refresh_price })
                };
                user_field = player.spend_currency_by_price_type(pt, price)?;
                self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts).refresh_num += 1;
                SHOP_REFRESH_TYPE_MONEY
            }
        };

        self.seq += 1;
        let next_seq = self.seq;
        let new_offers = Self::generate_offers(&mut self.rng, shop_type, is_time_machine);
        let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
        sheet.refresh_epoch = next_seq;
        sheet.goods_key_int = 1;
        sheet.goods_key = if shop_type == 1 { next_seq.to_string() } else { "1".into() };
        sheet.offers = new_offers;
        Ok((cos_type, bag_deltas, user_field))
    }

    pub fn refresh(&mut self, player: &mut PlayerState, shop_type: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let is_tm = player.is_tm;
        self.refresh_ext(player, shop_type, is_tm, now_ts)
    }

    pub fn refresh_ext(&mut self, player: &mut PlayerState, shop_type: u32, is_time_machine: bool, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let (cos_type, bag_deltas, user_field) = self.step_one_refresh(player, shop_type, is_time_machine, now_ts)?;
        let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
        sheet.is_multi = false;
        let (va_shop, goods_list) = (Self::encode_va_shop(&sheet.offers, 1), Self::encode_goods_list_map(&sheet.offers));
        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) { pushes.push(bp); }
        if let Some(uf) = user_field { pushes.push(PlayerState::build_user_update_push([uf], now_ts)); }
        Ok((DtoValue::map([("ret", DtoValue::from("ok")), ("cos_type", DtoValue::from(cos_type)), ("goods_key", DtoValue::from(1u32)), ("va_shop", va_shop), ("goods_list", goods_list)]), pushes))
    }

    pub fn multi_refresh(&mut self, player: &mut PlayerState, shop_type: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let is_tm = player.is_tm;
        self.multi_refresh_ext(player, shop_type, is_tm, now_ts)
    }

    pub fn multi_refresh_ext(&mut self, player: &mut PlayerState, shop_type: u32, is_time_machine: bool, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let (mut counts, mut all_bag_deltas, mut user_fields) = ([0u32; 4], Vec::new(), BTreeMap::new());
        let mut sp = player.clone();
        let sheet_key = (sp.uid, Self::sheet_map_key(shop_type, is_time_machine));
        let prev_sheet = self.sheets.get(&sheet_key).cloned();

        for _ in 0..5 {
            match self.step_one_refresh(&mut sp, shop_type, is_time_machine, now_ts) {
                Ok((ct, bdeltas, ufield)) => {
                    if (1..=4).contains(&ct) { counts[(ct - 1) as usize] += 1; }
                    all_bag_deltas.extend(bdeltas);
                    if let Some((k, v)) = ufield { user_fields.insert(k, v); }
                }
                Err(e) => {
                    if let Some(sh) = prev_sheet { self.sheets.insert(sheet_key, sh); } else { self.sheets.remove(&sheet_key); }
                    return Err(e);
                }
            }
        }
        *player = sp;
        let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
        sheet.is_multi = true;
        let (va_shop, goods_list) = (Self::encode_va_shop(&sheet.offers, 1), Self::encode_goods_list_map(&sheet.offers));
        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&all_bag_deltas, now_ts) { pushes.push(bp); }
        if !user_fields.is_empty() { pushes.push(PlayerState::build_user_update_push(user_fields, now_ts)); }
        Ok((DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("cos_type", DtoValue::array(counts.into_iter().map(DtoValue::from))),
            ("goods_key", DtoValue::from(1u32)),
            ("va_shop", va_shop),
            ("goods_list", goods_list),
        ]), pushes))
    }

    #[allow(clippy::too_many_arguments)]
    pub fn quick_buy(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        target_items: &[u32],
        target_heroes: &[u32],
        refresh_mode: u32,
        gold_limit: u64,
        max_refresh: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let is_tm = player.is_tm;
        self.quick_buy_ext(player, shop_type, is_tm, target_items, target_heroes, refresh_mode, gold_limit, max_refresh, now_ts)
    }

    #[allow(clippy::too_many_arguments)]
    pub fn quick_buy_ext(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        is_time_machine: bool,
        target_items: &[u32],
        target_heroes: &[u32],
        refresh_mode: u32,
        gold_limit: u64,
        max_refresh: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        {
            let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
            sheet.quick_buy_items = target_items.to_vec();
            sheet.quick_buy_heroes = target_heroes.to_vec();
        }
        let (mut cost_type_counts, mut refresh_done, mut gold_spent_refresh) = ([0u32; 4], 0u32, 0u64);
        let (mut resource_spent, mut reward_items, mut reward_heroes, mut all_pushes) = (BTreeMap::<u32, u64>::new(), BTreeMap::<u32, u32>::new(), BTreeMap::<u32, u32>::new(), Vec::new());
        let cap = max_refresh.min(20);

        loop {
            let candidates: Vec<_> = {
                let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
                sheet.offers.iter()
                    .filter(|o| o.bought < o.effective_max_buy(player.vip, sheet.is_multi)
                        && ((o.reward_type == 4 && target_items.contains(&o.item_tid)) || (o.reward_type == 5 && target_heroes.contains(&o.item_tid))))
                    .map(|o| (o.idx, o.id, o.reward_type, o.item_tid, o.item_qty, o.currency.price_type_id()))
                    .collect()
            };
            for (idx, id, rtype, tid, qty, pt) in candidates {
                let before = player.currency_by_price_type(pt);
                if let Ok((_, bp)) = self.buy_ext(player, shop_type, is_time_machine, "", idx, id, 1, now_ts) {
                    let diff = before.saturating_sub(player.currency_by_price_type(pt));
                    if pt == 2 { gold_spent_refresh += diff; }
                    else if diff > 0 { *resource_spent.entry(pt).or_insert(0) += diff; }
                    *if rtype == 5 { &mut reward_heroes } else { &mut reward_items }.entry(tid).or_insert(0) += qty;
                    all_pushes.extend(bp);
                }
            }
            if refresh_done >= cap { break; }
            let has_free = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts).free_num > 0;
            if !has_free && player.bag.count_by_tid(SHOP_REFRESH_TOKEN_TID) < 1 && (refresh_mode == 2 || gold_spent_refresh + 20 > gold_limit || player.gold < 20) {
                break;
            }
            let before_gold = player.gold;
            let Ok((ct, bdeltas, ufield)) = self.step_one_refresh(player, shop_type, is_time_machine, now_ts) else { break };
            refresh_done += 1;
            if (1..=4).contains(&ct) { cost_type_counts[(ct - 1) as usize] += 1; }
            gold_spent_refresh += (before_gold - player.gold).max(0) as u64;
            if let Some(bp) = BagState::build_update_push(&bdeltas, now_ts) { all_pushes.push(bp); }
            if let Some(uf) = ufield { all_pushes.push(PlayerState::build_user_update_push([uf], now_ts)); }
        }

        let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
        (sheet.is_multi, sheet.goods_key_int) = (false, 1);
        let va_shop = Self::encode_va_shop(&sheet.offers, 1);
        let mut reward_map = BTreeMap::new();
        if !reward_items.is_empty() { reward_map.insert("4".into(), DtoValue::Map(reward_items.into_iter().map(|(k, v)| (k.to_string(), DtoValue::from(v))).collect())); }
        if !reward_heroes.is_empty() { reward_map.insert("5".into(), DtoValue::Map(reward_heroes.into_iter().map(|(k, v)| (k.to_string(), DtoValue::from(v))).collect())); }
        Ok((DtoValue::map([
            ("costType", DtoValue::array(cost_type_counts.into_iter().map(DtoValue::from))),
            ("refreshNum", DtoValue::from(refresh_done)),
            ("goods_key", DtoValue::from(1u32)),
            ("va_shop", va_shop),
            ("cost", DtoValue::map([
                ("resource", DtoValue::Map(resource_spent.into_iter().map(|(k, v)| (k.to_string(), DtoValue::from(v))).collect())),
                ("gold", DtoValue::from(gold_spent_refresh)),
            ])),
            ("reward", DtoValue::Map(reward_map)),
        ]), all_pushes))
    }

    pub fn normal_shop_auto_buy(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        quick_tb: &[(u32, u32, u32)],
        gold_limit: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let is_tm = player.is_tm;
        self.normal_shop_auto_buy_ext(player, shop_type, is_tm, quick_tb, gold_limit, now_ts)
    }

    pub fn normal_shop_auto_buy_ext(
        &mut self,
        player: &mut PlayerState,
        shop_type: u32,
        is_time_machine: bool,
        quick_tb: &[(u32, u32, u32)],
        gold_limit: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts).normal_auto_buy_gold_limit = gold_limit;
        let (mut gold_spent, mut results, mut all_pushes) = (0u64, Vec::new(), Vec::new());

        for &(gid, db_id, want_num) in quick_tb {
            if want_num == 0 { continue; }
            let (idx, id, is_gold, buy_cnt) = {
                let sheet = self.ensure_sheet_ext(player.uid, shop_type, is_time_machine, now_ts);
                let Some(offer) = sheet.offers.iter().find(|o| o.idx == gid || o.id == db_id) else { continue };
                let (mut allowed, mut lo, mut hi) = (0u32, 1u32, want_num.min(offer.effective_max_buy(player.vip, sheet.is_multi).saturating_sub(offer.bought)));
                while lo <= hi {
                    let mid = lo + (hi - lo) / 2;
                    let fits = offer.total_cost_for(mid).is_some_and(|c| {
                        !(offer.currency == ShopCurrency::Gold && gold_limit > 0 && gold_spent.saturating_add(c) > u64::from(gold_limit))
                            && player.currency_by_price_type(offer.currency.price_type_id()) >= c
                            && offer.item_qty.checked_mul(mid).is_some_and(|tq| offer.reward_type != 5 || tq <= 1_000)
                            && offer.need_item.is_none_or(|n| n.qty.checked_mul(mid).is_some())
                    });
                    if fits {
                        allowed = mid;
                        if mid == u32::MAX { break; }
                        lo = mid + 1;
                    } else {
                        hi = mid - 1;
                    }
                }
                (offer.idx, offer.id, offer.currency == ShopCurrency::Gold, allowed)
            };
            if buy_cnt == 0 { continue; }
            let before_gold = player.gold;
            if let Ok((_, bp)) = self.buy_ext(player, shop_type, is_time_machine, "", idx, id, buy_cnt, now_ts) {
                if is_gold { gold_spent += (before_gold - player.gold).max(0) as u64; }
                results.push(DtoValue::array([DtoValue::from(gid), DtoValue::from(buy_cnt)]));
                all_pushes.extend(bp);
            }
        }
        Ok((DtoValue::Array(results), all_pushes))
    }

    pub fn clear_player_realm_state(&mut self, uid: u64, is_tm: bool) {
        self.sheets.retain(|&(u, _), s| !(u == uid && s.is_time_machine == is_tm));
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        self.export_player_state_filtered(uid, None)
    }

    pub fn export_player_state_for_realm(&self, uid: u64, is_tm: bool) -> Option<DtoValue> {
        self.export_player_state_filtered(uid, Some(is_tm))
    }

    fn export_player_state_filtered(&self, uid: u64, realm_filter: Option<bool>) -> Option<DtoValue> {
        let sheet_arr: Vec<DtoValue> = self.sheets.iter()
            .filter(|&(&(u, _), s)| u == uid && realm_filter.is_none_or(|tm| s.is_time_machine == tm))
            .map(|(_, s)| {
                let offers = s.offers.iter().map(|o| DtoValue::map([
                    ("idx", DtoValue::from(o.idx)),
                    ("id", DtoValue::from(o.id)),
                    ("reward_type", DtoValue::from(o.reward_type)),
                    ("item_tid", DtoValue::from(o.item_tid)),
                    ("item_qty", DtoValue::from(o.item_qty)),
                    ("price_type", DtoValue::from(o.currency.price_type_id())),
                    ("unit_price", DtoValue::from(o.unit_price)),
                    ("max_buy", DtoValue::from(o.max_buy)),
                    ("bought", DtoValue::from(o.bought)),
                    ("need_item", o.need_item.map_or(DtoValue::Null, |n| DtoValue::array([DtoValue::from(n.kind), DtoValue::from(n.tid), DtoValue::from(n.qty)]))),
                ])).collect();
                DtoValue::map([
                    ("shop_type", DtoValue::from(s.shop_type)),
                    ("is_tm", DtoValue::Bool(s.is_time_machine)),
                    ("goods_key_int", DtoValue::from(s.goods_key_int)),
                    ("goods_key", DtoValue::from(s.goods_key.as_str())),
                    ("refresh_epoch", DtoValue::from(s.refresh_epoch)),
                    ("free_num", DtoValue::from(s.free_num)),
                    ("refresh_free_num", DtoValue::from(s.refresh_free_num)),
                    ("refresh_num", DtoValue::from(s.refresh_num)),
                    ("refresh_item_num", DtoValue::from(s.refresh_item_num)),
                    ("last_free_num_time", DtoValue::from(s.last_free_num_time)),
                    ("is_multi", DtoValue::Bool(s.is_multi)),
                    ("normal_auto_buy_gold_limit", DtoValue::from(s.normal_auto_buy_gold_limit)),
                    ("quick_buy_items", DtoValue::Array(s.quick_buy_items.iter().copied().map(DtoValue::from).collect())),
                    ("quick_buy_heroes", DtoValue::Array(s.quick_buy_heroes.iter().copied().map(DtoValue::from).collect())),
                    ("offers", DtoValue::Array(offers)),
                ])
            })
            .collect();
        (!sheet_arr.is_empty()).then_some(DtoValue::Array(sheet_arr))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(arr) = data.as_array() else { return };
        for m in arr.iter().filter_map(DtoValue::as_map) {
            let shop_type = m.get("shop_type").and_then(DtoValue::as_u32).unwrap_or(0);
            if shop_type == 0 { continue; }
            let is_tm = m.get("is_tm").and_then(DtoValue::as_bool).unwrap_or(false);
            let gold_defaults = if shop_type == 8 { build_gold_shop_offers() } else { Vec::new() };
            let static_pool = catalog_rows_for_shop(shop_type, is_tm);
            let mut offers = Vec::new();
            for om in m.get("offers").and_then(DtoValue::as_array).into_iter().flatten().filter_map(DtoValue::as_map) {
                let idx = om.get("idx").and_then(DtoValue::as_u32).unwrap_or(1);
                let id = om.get("id").and_then(DtoValue::as_u32).unwrap_or(0);
                let bought = om.get("bought").and_then(DtoValue::as_u32).unwrap_or(0);
                if let Some(mut base) = gold_defaults.iter().find(|o| o.id == id).cloned() {
                    (base.idx, base.bought) = (idx, bought);
                    offers.push(base);
                } else if let Some(&row) = static_pool.iter().find(|r| r.0 == id) {
                    let mut base = offer_from_static_row(idx, row);
                    base.bought = bought;
                    offers.push(base);
                } else {
                    let need_item = om.get("need_item").and_then(DtoValue::as_array).filter(|a| a.len() >= 3).map(|a| ShopNeedItem {
                        kind: a[0].as_u32().unwrap_or(4),
                        tid: a[1].as_u32().unwrap_or(0),
                        qty: a[2].as_u32().unwrap_or(0),
                    });
                    offers.push(ShopOffer {
                        idx,
                        id,
                        reward_type: om.get("reward_type").and_then(DtoValue::as_u32).unwrap_or(4),
                        item_tid: om.get("item_tid").and_then(DtoValue::as_u32).unwrap_or(0),
                        item_qty: om.get("item_qty").and_then(DtoValue::as_u32).unwrap_or(1),
                        currency: ShopCurrency::from_price_type(om.get("price_type").and_then(DtoValue::as_u32).unwrap_or(2)),
                        unit_price: om.get("unit_price").and_then(DtoValue::as_u64).unwrap_or(0),
                        max_buy: om.get("max_buy").and_then(DtoValue::as_u32).unwrap_or(1),
                        bought,
                        need_item,
                        increase_steps: &[],
                        vip_lv_inc: 0,
                        vip_buy_table: &[],
                    });
                }
            }
            let cfg = config_for_shop_type(shop_type);
            let u32_f = |k: &str, d: u32| m.get(k).and_then(DtoValue::as_u32).unwrap_or(d);
            let vec_f = |k: &str| m.get(k).and_then(DtoValue::as_array).map(|a| a.iter().filter_map(DtoValue::as_u32).collect()).unwrap_or_default();
            self.sheets.insert((uid, Self::sheet_map_key(shop_type, is_tm)), PlayerShopSheet {
                shop_type,
                is_time_machine: is_tm,
                goods_key_int: u32_f("goods_key_int", 0),
                goods_key: m.get("goods_key").and_then(DtoValue::as_str).unwrap_or("0").to_owned(),
                refresh_epoch: m.get("refresh_epoch").and_then(DtoValue::as_u64).unwrap_or(0),
                free_num: u32_f("free_num", cfg.free_upper_limit),
                refresh_free_num: u32_f("refresh_free_num", 0),
                refresh_num: u32_f("refresh_num", 0),
                refresh_item_num: u32_f("refresh_item_num", 0),
                last_free_num_time: m.get("last_free_num_time").and_then(DtoValue::as_u64).unwrap_or(0),
                is_multi: m.get("is_multi").and_then(DtoValue::as_bool).unwrap_or(false),
                normal_auto_buy_gold_limit: u32_f("normal_auto_buy_gold_limit", 0),
                quick_buy_items: vec_f("quick_buy_items"),
                quick_buy_heroes: vec_f("quick_buy_heroes"),
                offers,
            });
        }
    }
}

// ============================================================================
// 4. Companion Non-`BaseShopData` Shops (`timeMachineTrader.*`, `babeltowerShop.*`, Activity Shops)
// ============================================================================

#[derive(Debug, Clone, Default)]
pub struct PlayerTraderShopState {
    pub day_bucket: u64,
    pub fund_exp: u32,
    pub fund_high: bool,
    pub claimed_normal: BTreeSet<u32>,
    pub claimed_high: BTreeSet<u32>,
    pub daily_free_bought: u32,
    pub paid_gifts: BTreeMap<u32, u32>,
}

#[derive(Debug, Clone, Default)]
pub struct TimeMachineTraderEngine {
    states: BTreeMap<u64, PlayerTraderShopState>,
}

const TRADER_NORMAL: [&[(u32, u32)]; 30] = [
    &[(0, 50_000_000)], &[(17004, 500)], &[(10010, 100_000)], &[(10029, 2000)], &[(0, 50_000_000)],
    &[(10204, 3000)], &[(10021, 3500)], &[(10022, 200), (10023, 200), (10024, 200), (10025, 200)],
    &[(10033, 2), (10034, 2), (10035, 2), (10036, 2)], &[(181002, 4000)],
    &[(10012, 50_000)], &[(19007, 5000)], &[(19008, 5000)], &[(10014, 20_000)], &[(10028, 1000)],
    &[(18201, 2000)], &[(18234, 2000)], &[(19062, 2000)],
    &[(18219, 500), (18220, 500), (18221, 500), (18222, 500)],
    &[(19038, 200), (19039, 200), (19040, 200), (19041, 200)],
    &[(19075, 400), (19076, 400), (19077, 400), (19078, 400)],
    &[(18215, 2500), (18216, 2500)], &[(18239, 1500), (18240, 1500)], &[(19083, 3000), (19084, 3000)],
    &[(19032, 2500)], &[(19087, 3000)], &[(18211, 3500)], &[(18236, 2000)], &[(19071, 4000)], &[(10015, 10_000)],
];

const TRADER_HIGH: [(u32, u32); 30] = [
    (19181, 50), (19180, 50), (19180, 50), (19180, 50), (19178, 100),
    (19178, 100), (19178, 100), (19178, 100), (19178, 100), (19179, 100),
    (19179, 100), (19179, 100), (19179, 100), (19179, 100), (19179, 100),
    (18210, 2), (18235, 2), (19063, 2), (18224, 2), (19042, 2),
    (19079, 2), (18218, 2), (18241, 2), (19085, 2), (19181, 50),
    (19181, 50), (18214, 2), (18237, 2), (19072, 2), (19181, 50),
];

impl TimeMachineTraderEngine {
    pub fn new() -> Self { Self::default() }

    fn sync_day(&mut self, uid: u64, now_ts: u64) -> &mut PlayerTraderShopState {
        let st = self.states.entry(uid).or_default();
        let day = now_ts / 86_400;
        if st.day_bucket == 0 {
            (st.day_bucket, st.fund_exp) = (day, 100);
        } else if day > st.day_bucket {
            (st.day_bucket, st.daily_free_bought) = (day, 0);
        }
        st
    }

    pub fn get_info(&mut self, uid: u64, now_ts: u64) -> DtoValue {
        let st = self.sync_day(uid, now_ts);
        let fund_info: BTreeMap<String, DtoValue> = (1..=30u32)
            .map(|id| (id.to_string(), DtoValue::map([
                ("normal", DtoValue::from(st.claimed_normal.contains(&id))),
                ("high", DtoValue::from(st.claimed_high.contains(&id))),
            ])))
            .collect();
        let mut gift_info = BTreeMap::from([("1".to_string(), DtoValue::from(st.daily_free_bought))]);
        for (gid, cnt) in &st.paid_gifts {
            if *gid != 1 {
                gift_info.insert(gid.to_string(), DtoValue::from(*cnt));
            }
        }
        DtoValue::map([
            ("fund_exp", DtoValue::from(st.fund_exp)),
            ("fund_high", DtoValue::from(st.fund_high)),
            ("fund_info", DtoValue::Map(fund_info)),
            ("gift_info", DtoValue::Map(gift_info)),
        ])
    }

    pub fn unlock_high_fund(&mut self, uid: u64, now_ts: u64) { self.sync_day(uid, now_ts).fund_high = true; }
    pub fn record_paid_gift(&mut self, uid: u64, gift_id: u32, now_ts: u64) {
        let st = self.sync_day(uid, now_ts);
        *st.paid_gifts.entry(gift_id.max(1)).or_insert(0) += 1;
    }
    pub fn add_fund_exp(&mut self, uid: u64, delta: u32, now_ts: u64) {
        if delta > 0 {
            let st = self.sync_day(uid, now_ts);
            st.fund_exp = st.fund_exp.saturating_add(delta).min(3_000);
        }
    }

    pub fn buy_free_gift(&mut self, player: &mut PlayerState, gift_id: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if gift_id != 1 { return Err("invalid_trader_gift"); }
        let mut st = self.sync_day(player.uid, now_ts).clone();
        if st.daily_free_bought >= 1 { return Err("free_gift_already_claimed"); }
        st.daily_free_bought = 1;
        let pushes = grant_rewards_to_player(player, &[RewardEntry::Item { tid: 22102, qty: 25 }], now_ts)?;
        self.states.insert(player.uid, st);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn recv_fund_reward(&mut self, player: &mut PlayerState, fund_id: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(1..=30).contains(&fund_id) { return Err("invalid_fund_id"); }
        let mut st = self.sync_day(player.uid, now_ts).clone();
        if st.fund_exp < fund_id * 100 { return Err("fund_exp_not_enough"); }
        let (grant_normal, grant_high) = (!st.claimed_normal.contains(&fund_id), st.fund_high && !st.claimed_high.contains(&fund_id));
        if !grant_normal && !grant_high { return Err("fund_reward_already_claimed"); }
        st.claimed_normal.insert(fund_id);
        if st.fund_high { st.claimed_high.insert(fund_id); }

        let mut entries = Vec::new();
        let idx = (fund_id - 1) as usize;
        if grant_normal {
            for &(tid, qty) in TRADER_NORMAL[idx] {
                entries.push(if tid == 0 { RewardEntry::Copper(i64::from(qty)) } else { RewardEntry::Item { tid, qty } });
            }
        }
        if grant_high {
            let (tid, qty) = TRADER_HIGH[idx];
            entries.push(RewardEntry::Item { tid, qty });
        }
        let pushes = grant_rewards_to_player(player, &entries, now_ts)?;
        self.states.insert(player.uid, st);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let st = self.states.get(&uid)?;
        let paid_map: BTreeMap<String, DtoValue> = st
            .paid_gifts
            .iter()
            .map(|(k, v)| (k.to_string(), DtoValue::from(*v)))
            .collect();
        Some(DtoValue::map([
            ("day_bucket", DtoValue::from(st.day_bucket)),
            ("fund_exp", DtoValue::from(st.fund_exp)),
            ("fund_high", DtoValue::Bool(st.fund_high)),
            ("claimed_normal", dto_u32_set(&st.claimed_normal)),
            ("claimed_high", dto_u32_set(&st.claimed_high)),
            ("daily_free_bought", DtoValue::from(st.daily_free_bought)),
            ("paid_gifts", DtoValue::Map(paid_map)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else { return };
        let paid_gifts = m
            .get("paid_gifts")
            .and_then(DtoValue::as_map)
            .map(|pm| {
                pm.iter()
                    .filter_map(|(k, v)| Some((k.parse::<u32>().ok()?, v.as_u32()?)))
                    .collect()
            })
            .unwrap_or_default();
        self.states.insert(uid, PlayerTraderShopState {
            day_bucket: m.get("day_bucket").and_then(DtoValue::as_u64).unwrap_or(0),
            fund_exp: m.get("fund_exp").and_then(DtoValue::as_u32).unwrap_or(100),
            fund_high: m.get("fund_high").and_then(DtoValue::as_bool).unwrap_or(false),
            claimed_normal: parse_u32_set(m, "claimed_normal"),
            claimed_high: parse_u32_set(m, "claimed_high"),
            daily_free_bought: m.get("daily_free_bought").and_then(DtoValue::as_u32).unwrap_or(0),
            paid_gifts,
        });
    }
}

#[derive(Debug, Clone, Default)]
pub struct BabelTowerShopEngine {
    bought: BTreeMap<u64, BTreeMap<u32, u32>>,
    scores: BTreeMap<u64, u64>,
}

impl BabelTowerShopEngine {
    pub fn new() -> Self { Self::default() }

    fn item_price_and_score(goods_id: u32) -> (u64, u64) {
        match goods_id { 2001..=2024 => (150, 150), 3001..=3042 => (200, 200), _ => (100, 100) }
    }

    pub fn get_shop_info(&mut self, uid: u64) -> DtoValue {
        let ub = self.bought.entry(uid).or_default();
        DtoValue::Map([1001u32, 1002, 2001, 2017, 3001, 3041, 3042].into_iter().map(|id| (id.to_string(), DtoValue::from(ub.get(&id).copied().unwrap_or(0)))).collect())
    }

    pub fn buy_floor_item(&mut self, player: &mut PlayerState, goods_id: u32, num: u32, now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.buy_sweep_goods(player, &[(goods_id, num)], now_ts)
    }

    pub fn buy_sweep_goods(&mut self, player: &mut PlayerState, buy_tb: &[(u32, u32)], now_ts: u64) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if buy_tb.is_empty() { return Err("empty_buy_table"); }
        let (mut total_gold, mut total_score, mut staged_bought) = (0u64, 0u64, BTreeMap::new());
        let existing = self.bought.get(&player.uid);
        for &(gid, qty) in buy_tb {
            if qty == 0 { return Err("invalid_buy_num"); }
            let (ug, us) = Self::item_price_and_score(gid);
            total_gold = total_gold.checked_add(ug.checked_mul(u64::from(qty)).ok_or("price_overflow")?).ok_or("price_overflow")?;
            total_score = total_score.checked_add(us.checked_mul(u64::from(qty)).ok_or("price_overflow")?).ok_or("price_overflow")?;
            let cur = staged_bought.get(&gid).copied().unwrap_or_else(|| existing.and_then(|m| m.get(&gid)).copied().unwrap_or(0));
            staged_bought.insert(gid, cur.checked_add(qty).ok_or("buy_limit_reached")?);
        }
        let cost = i64::try_from(total_gold).map_err(|_| "price_overflow")?;
        let new_score = self.scores.get(&player.uid).copied().unwrap_or(0).checked_add(total_score).ok_or("price_overflow")?;
        if player.gold < cost { return Err("not_enough_gold"); }
        player.gold -= cost;
        self.bought.entry(player.uid).or_default().extend(staged_bought);
        self.scores.insert(player.uid, new_score);
        Ok((DtoValue::from("ok"), vec![PlayerState::build_user_update_push([("gold", DtoValue::from(player.gold))], now_ts)]))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let bought_map: BTreeMap<String, DtoValue> = self.bought.get(&uid).map(|m| m.iter().map(|(&g, &c)| (g.to_string(), DtoValue::from(c))).collect()).unwrap_or_default();
        let score = self.scores.get(&uid).copied().unwrap_or(0);
        (!bought_map.is_empty() || score != 0).then(|| DtoValue::map([("bought", DtoValue::Map(bought_map)), ("score", DtoValue::from(score))]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else { return };
        if let Some(bm) = m.get("bought").and_then(DtoValue::as_map) {
            let map: BTreeMap<u32, u32> = bm.iter().filter_map(|(k, v)| Some((k.parse().ok()?, v.as_u32()?))).collect();
            if !map.is_empty() { self.bought.insert(uid, map); }
        }
        if let Some(v) = m.get("score").and_then(DtoValue::as_u64).filter(|&v| v > 0) {
            self.scores.insert(uid, v);
        }
    }
}

#[derive(Debug, Clone, Default)]
pub struct ActivityDiscountShopEngine {
    purchases: BTreeMap<(u64, &'static str, u32), u32>,
}

impl ActivityDiscountShopEngine {
    pub fn new() -> Self { Self::default() }

    pub fn get_info(&self, uid: u64, category: &'static str) -> DtoValue {
        let bought: BTreeMap<String, DtoValue> = self.purchases.iter()
            .filter(|&(&(u, cat, _), _)| u == uid && cat == category)
            .map(|(&(_, _, pid), &cnt)| (pid.to_string(), DtoValue::from(cnt)))
            .collect();
        DtoValue::map([("ret", DtoValue::from("ok")), ("buy_info", DtoValue::Map(bought))])
    }

    #[allow(clippy::too_many_arguments)]
    pub fn buy_pack(
        &mut self,
        player: &mut PlayerState,
        category: &'static str,
        pack_id: u32,
        qty: u32,
        unit_gold_cost: u64,
        max_limit: u32,
        reward_tid: u32,
        reward_qty: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if qty == 0 { return Err("invalid_qty"); }
        let next_cur = self.purchases.get(&(player.uid, category, pack_id)).copied().unwrap_or(0).checked_add(qty).ok_or("buy_limit_reached")?;
        if next_cur > max_limit { return Err("exceed_pack_limit"); }
        let total_gold = i64::try_from(unit_gold_cost.checked_mul(u64::from(qty)).ok_or("price_overflow")?).map_err(|_| "price_overflow")?;
        if player.gold < total_gold { return Err("not_enough_gold"); }
        let deltas = player.bag.add_item(reward_tid, reward_qty.checked_mul(qty).ok_or("buy_limit_reached")?, now_ts)?;
        player.gold -= total_gold;
        self.purchases.insert((player.uid, category, pack_id), next_cur);
        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&deltas, now_ts) { pushes.push(bp); }
        pushes.push(PlayerState::build_user_update_push([("gold", DtoValue::from(player.gold))], now_ts));
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let mut by_cat: BTreeMap<String, BTreeMap<String, DtoValue>> = BTreeMap::new();
        for (&(u, cat, pid), &cnt) in &self.purchases {
            if u == uid { by_cat.entry(cat.to_owned()).or_default().insert(pid.to_string(), DtoValue::from(cnt)); }
        }
        (!by_cat.is_empty()).then(|| DtoValue::Map(by_cat.into_iter().map(|(c, m)| (c, DtoValue::Map(m))).collect()))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else { return };
        for (cat, v) in m {
            let cs = match cat.as_str() { "limit" => Some("limit"), "weekend" => Some("weekend"), "score" => Some("score"), _ => None };
            if let (Some(c), Some(pm)) = (cs, v.as_map()) {
                for (pid_s, cnt_v) in pm {
                    if let (Ok(pid), Some(cnt)) = (pid_s.parse::<u32>(), cnt_v.as_u32()) {
                        self.purchases.insert((uid, c, pid), cnt);
                    }
                }
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    const NOW: u64 = 1_795_500_500;
    #[test]
    fn raffle_get_info_includes_hot_and_red_raffle_and_used_free_counts() {
        let mut eng = TavernRaffleEngine::new(7);
        let mut p = PlayerState::new(1, "Tester", 1);
        (p.level, p.vip) = (95, 10);
        let info0 = eng.get_info(1, NOW);
        let r0 = info0.get("raffle").unwrap();
        for k in ["primary_free_num", "senior_free_num", "hot_free_num", "red_free_num"] {
            assert_eq!(r0.get(k).and_then(DtoValue::as_u32), Some(0));
        }
        assert!(info0.get("hot_raffle").and_then(|h| h.get("va_hots")).is_some());
        assert!(info0.get("red_raffle").and_then(|h| h.get("va_hots")).is_some());
        assert!(info0.get("hot_raffle").and_then(|h| h.get("hot_refresh_time")).and_then(DtoValue::as_u64).unwrap() > NOW);
        let (s1, _) = eng.draw_standard(&mut p, RafflePool::Warrior, 1, true, NOW).unwrap();
        assert_eq!(s1.get("reward").unwrap().as_array().unwrap().len(), 1);
        let (ar, _) = eng.draw_auto_warrior(&mut p, NOW + 1).unwrap();
        assert_eq!(ar.get("reward").unwrap().as_array().unwrap().len(), 4);
        assert_eq!(eng.get_info(1, NOW + 2).get("raffle").unwrap().get("primary_free_num").and_then(DtoValue::as_u32), Some(5));
    }
    #[test]
    fn raffle_buy_token_1_gold_and_divine_consumes_16013_without_double_charging_gold() {
        let mut eng = TavernRaffleEngine::new(99);
        let mut p = PlayerState::new(2, "Whale", 1);
        (p.gold, p.vip) = (5_000, 5);
        let (bt_ret, bt_pushes) = eng.buy_token(&mut p, 900, NOW).unwrap();
        assert_eq!((bt_ret.as_str(), p.gold, p.bag.count_by_tid(16013)), (Some("ok"), 4_100, 900));
        let (pre, post) = partition_pushes_around_response(bt_pushes);
        assert_eq!((pre[0].callback_name.as_str(), post[0].callback_name.as_str()), (push::BAG_UPDATE, push::USER_UPDATE));
        let (ten_ret, ten_pushes) = eng.draw_standard(&mut p, RafflePool::Divine, 10, false, NOW).unwrap();
        assert_eq!((p.gold, p.bag.count_by_tid(16013)), (4_100, 0));
        let rewards = ten_ret.get("reward").unwrap().as_array().unwrap();
        assert_eq!(rewards.len(), 10);
        assert!(rewards.iter().all(|r| r.as_map().unwrap().len() == 1));
        assert!(ten_ret.get("senior_luck_num").and_then(DtoValue::as_u32).unwrap() >= 100);
        assert!(ten_ret.get("luck_boom_num").is_some());
        let (pre_draw, post_draw) = partition_pushes_around_response(ten_pushes);
        assert!(pre_draw.iter().any(|pk| pk.callback_name == push::HERO_NEW));
        assert!(pre_draw.iter().any(|pk| pk.callback_name == push::BAG_UPDATE));
        assert_eq!(post_draw[0].callback_name, push::USER_UPDATE);
    }
    #[test]
    fn raffle_hot_and_red_fragments_pos0_and_luck_box_plain_int_cycle_reset() {
        let mut eng = TavernRaffleEngine::new(123);
        let mut p = PlayerState::new(3, "RedCollector", 1);
        (p.gold, p.vip) = (200_000, 14);
        let (red0, _) = eng.draw_limit_or_red(&mut p, RafflePool::RedHero, 0, NOW).unwrap();
        let tid: u32 = red0.get("reward").unwrap().as_array().unwrap()[0].get("item").unwrap().as_map().unwrap().keys().next().unwrap().parse().unwrap();
        assert!((50_101..=50_499).contains(&tid) || BONUS_ITEMS.contains(&tid));
        assert_eq!(red0.get("red_luck_num").and_then(DtoValue::as_u32), Some(10));
        eng.state_mut(3).divine_luck = 1_500;
        for (req, ch, exp) in [(500, 0, 1_500u32), (1_000, 1, 1_500), (1_500, 11, 0)] {
            assert_eq!(eng.receive_luck_box(&mut p, RafflePool::Divine, req, ch, NOW).unwrap().0, DtoValue::from(exp));
        }
        let g_before = p.gold;
        let _ = eng.refresh_hot_by_hand(&mut p, NOW).unwrap();
        assert_eq!(g_before - p.gold, 100);
        let _ = eng.refresh_hot_by_hand(&mut p, NOW).unwrap();
        assert_eq!(g_before - p.gold, 300);
    }
    #[test]
    fn secondary_raffle_hub_covers_godarm_herolegend_soulstone_famous_topanimal_and_arm() {
        let mut hub = SecondaryRaffleHub::new(555);
        let mut p = PlayerState::new(9, "AllModes", 1);
        (p.gold, p.legend_book_coin) = (100_000, 1_000);
        for (tid, q) in [(19074, 2), (19144, 12), (19207, 2)] { p.bag.add_item(tid, q, NOW).unwrap(); }
        let (ga_info, _) = hub.dispatch_rpc("godarmRaffle.getInfo", &[], &mut p, NOW).unwrap().unwrap();
        assert_eq!(ga_info.get("godarm_free_num").and_then(DtoValue::as_u32), Some(0));
        let (ga_5, _) = hub.dispatch_rpc("godarmRaffle.multiRaffle", &[DtoValue::from(1u32)], &mut p, NOW).unwrap().unwrap();
        assert_eq!(ga_5.get("reward").unwrap().as_array().unwrap().len(), 5);
        let gold_pre_hl = p.gold;
        let (hl_5, _) = hub.dispatch_rpc("heroLegendRaffle.raffle", &[DtoValue::from(5u32)], &mut p, NOW).unwrap().unwrap();
        assert_eq!((p.legend_book_coin, gold_pre_hl - p.gold, hl_5.get("reward").unwrap().as_array().unwrap().len()), (0, 888, 5));
        let (ss_10, _) = hub.dispatch_rpc("activitySoulStoneRecruit.raffle", &[DtoValue::from(1u32), DtoValue::from(true)], &mut p, NOW).unwrap().unwrap();
        assert_eq!(ss_10.as_array().unwrap().len(), 10);
        hub.festival.inner.entry_mut(9, ActivityRecruitEngine::SUB_SOUL, 0, 0).score = 60;
        let (ss_box, _) = hub.dispatch_rpc("activitySoulStoneRecruit.openBox", &[DtoValue::map([("boxId", DtoValue::from(1u32))])], &mut p, NOW).unwrap().unwrap();
        assert_eq!(ss_box.as_str(), Some("ok"));
        assert!(hub.dispatch_rpc("activityFamousRaffle.raffle", &[DtoValue::from(1u32), DtoValue::from(1u32), DtoValue::from(false)], &mut p, NOW).unwrap().is_ok());
        assert!(hub.dispatch_rpc("activityTopAnimalRecruit.raffle", &[DtoValue::from(1u32), DtoValue::from(false)], &mut p, NOW).unwrap().is_ok());
        assert!(hub.dispatch_rpc("raffleArm.raffle", &[DtoValue::from(1u32)], &mut p, NOW).unwrap().is_ok());
    }
    #[test]
    fn shop_engine_all_types_awake_365_gold_stepped_exchange_hero_and_refresh_key_1() {
        let mut shop = ShopEngine::new();
        let mut p = PlayerState::new(10, "Shopper", 1);
        (p.gold, p.vip, p.rebel_coin, p.awake_coin, p.hero_soul) = (50_000, 2, 10_000, 10_000, 10_000);
        let awake_info = shop.get_info(10, 10, NOW);
        assert_eq!(awake_info.get("goods_key"), Some(&DtoValue::from(0u32)));
        let g1 = awake_info.get("va_shop").unwrap().as_array().unwrap()[0].as_array().unwrap();
        assert_eq!(g1.len(), 6);
        assert!(g1.iter().all(|it| it.get("id").and_then(DtoValue::as_u32).unwrap() >= 365));
        let (ref1, _) = shop.refresh(&mut p, 10, NOW).unwrap();
        assert_eq!(ref1.get("goods_key"), Some(&DtoValue::from(1u32)));
        assert_eq!(ref1.get("cos_type"), Some(&DtoValue::from(SHOP_REFRESH_TYPE_ADD_FREE)));
        assert_eq!(ref1.get("va_shop").unwrap().as_array().unwrap().len(), 2);
        let _ = shop.get_info(10, 8, NOW);
        let gold_before = p.gold;
        let _ = shop.buy(&mut p, 8, "0", 1, 1, 5, NOW).unwrap();
        assert_eq!((gold_before - p.gold, p.bag.count_by_tid(22102)), (120, 5));
        assert_eq!(shop.get_info(10, 8, NOW).get("va_shop").unwrap().as_array().unwrap()[0].as_array().unwrap()[0].get("num").and_then(DtoValue::as_u32), Some(5));
        let (sac_hero, _) = p.roster.recruit_hero_to_bench(101, 1, NOW);
        let (ex_ret, _) = shop.buy(&mut p, 27, "", 1, 1, 1, NOW).unwrap();
        assert_eq!(ex_ret.get("arr_del_hid").unwrap().as_array().unwrap()[0].as_u64(), Some(sac_hero.hid));
        assert_eq!(p.bag.count_by_tid(19081), 1);
        assert_eq!(shop.multi_refresh(&mut p, 3, NOW).unwrap().0.get("goods_key"), Some(&DtoValue::from(1u32)));
        assert!(shop.quick_buy(&mut p, 3, &[181001, 17002], &[108], 1, 200, 3, NOW).unwrap().0.get("costType").is_some());
        assert_eq!(shop.normal_shop_auto_buy(&mut p, 8, &[(2, 2, 2)], 200, NOW).unwrap().0.as_array().unwrap().len(), 1);
        assert_eq!(p.bag.count_by_tid(22202), 2);
        let mut trader = TimeMachineTraderEngine::new();
        assert!(trader.get_info(10, NOW).get("fund_info").is_some());
        trader.buy_free_gift(&mut p, 1, NOW).unwrap();
        assert_eq!(p.bag.count_by_tid(22102), 30);
        let mut babel = BabelTowerShopEngine::new();
        assert!(babel.get_shop_info(10).as_map().is_some());
        babel.buy_sweep_goods(&mut p, &[(1001, 2)], NOW).unwrap();
        let mut act_shop = ActivityDiscountShopEngine::new();
        act_shop.buy_pack(&mut p, "weekend", 1, 1, 188, 2, 16012, 5, NOW).unwrap();
        assert_eq!(p.bag.count_by_tid(16012), 5);
    }
    #[test]
    fn shop_free_refresh_timer_normalization_and_import_recovery() {
        let mut shop = ShopEngine::new();
        let mut p = PlayerState::new(77, "TimerShopper", 1);
        p.gold = 10_000;
        let _ = shop.get_info(77, 10, NOW);
        for dt in [0, 100, 200] { shop.refresh(&mut p, 10, NOW + dt).unwrap(); }
        let after = NOW + 200 + 10_800;
        let info = shop.get_info(77, 10, after);
        assert_eq!(info.get("free_num").and_then(DtoValue::as_u32), Some(8));
        assert_eq!(info.get("last_free_num_time").and_then(DtoValue::as_u64).unwrap() + 7_200 - after, 3_600);
        let exported = shop.export_player_state(77).unwrap();
        let mut shop2 = ShopEngine::new();
        shop2.import_player_state(77, &exported);
        let sheet = shop2.sheets.get_mut(&(77, 10)).unwrap();
        (sheet.free_num, sheet.last_free_num_time) = (4, 0);
        let info2 = shop2.get_info(77, 10, after);
        assert_eq!(info2.get("free_num").and_then(DtoValue::as_u32), Some(4));
        assert_eq!(info2.get("last_free_num_time").and_then(DtoValue::as_u64), Some(after));
    }
    #[test]
    fn cb2_activity_shop_and_babel_shop_reject_u32_overflow_without_wrap() {
        let mut p = PlayerState::new(88, "WrapTester", 1);
        p.gold = i64::MAX / 2;
        let mut act = ActivityDiscountShopEngine::new();
        act.buy_pack(&mut p, "score", 1, 1, 50, 20, 17002, 5, NOW).unwrap();
        let (gold1, bag1) = (p.gold, p.bag.count_by_tid(17002));
        assert_eq!(bag1, 5);
        for lim in [20, u32::MAX] {
            assert_eq!(act.buy_pack(&mut p, "score", 1, u32::MAX, 50, lim, 17002, 5, NOW).unwrap_err(), "buy_limit_reached");
        }
        assert_eq!((p.gold, p.bag.count_by_tid(17002)), (gold1, bag1));
        let mut babel = BabelTowerShopEngine::new();
        babel.buy_floor_item(&mut p, 1001, 1, NOW).unwrap();
        let gold_b = p.gold;
        assert_eq!(babel.buy_floor_item(&mut p, 1001, u32::MAX, NOW).unwrap_err(), "buy_limit_reached");
        assert_eq!(babel.buy_sweep_goods(&mut p, &[(1001, u32::MAX)], NOW).unwrap_err(), "buy_limit_reached");
        assert_eq!(p.gold, gold_b);
    }
    #[test]
    fn new1_total_cost_for_closed_form_matches_stepped_and_handles_u32_max() {
        let brute = |o: &ShopOffer, n: u32| -> u64 {
            (1..=n).map(|k| {
                let nth = o.bought.saturating_add(k);
                o.unit_price + o.increase_steps.iter().find(|&&(u, _)| nth <= u).or_else(|| o.increase_steps.last()).map_or(0, |s| s.1)
            }).sum()
        };
        let shadowed: &[(u32, u64)] = &[(5, 10), (3, 99), (10, 30)];
        for steps in [&[][..], INC_STAMINA_PILL, INC_EXP_BOOK, INC_REVIVE, INC_REBEL_TOKEN, INC_PET_BOX, shadowed] {
            for bought in 0..=15u32 {
                let mut o = offer_from_static_row(1, (1, 4, 22102, 1, 2, 20, -1, 0, 0, 0));
                (o.bought, o.increase_steps) = (bought, steps);
                for n in 0..=25u32 { assert_eq!(o.total_cost_for(n), Some(brute(&o, n))); }
            }
        }
        let mut shop = ShopEngine::new();
        let mut p = PlayerState::new(101, "DosTester", 1);
        p.gold = 100_000;
        let _ = shop.get_info(101, 8, NOW);
        let t0 = std::time::Instant::now();
        assert_eq!(shop.buy(&mut p, 8, "", 18, 18, u32::MAX, NOW).unwrap_err(), "not_enough_gold");
        assert!(t0.elapsed() < std::time::Duration::from_millis(50) && p.gold == 100_000);
        let mut ov = offer_from_static_row(1, (1, 4, 22102, 1, 2, u64::MAX / 2, -1, 0, 0, 0));
        ov.increase_steps = INC_REVIVE;
        assert_eq!(ov.total_cost_for(10), None);
        let _ = shop.get_info(101, 27, NOW);
        assert_eq!(shop.buy(&mut p, 27, "", 9, 9, u32::MAX, NOW).unwrap_err(), "exceed_buy_limit");
        let t1 = std::time::Instant::now();
        let _ = shop.normal_shop_auto_buy(&mut p, 8, &[(18, 18, u32::MAX)], 500, NOW);
        assert!(t1.elapsed() < std::time::Duration::from_millis(50));
    }
    #[test]
    fn new4_secondary_raffle_hub_rejects_invalid_and_negative_quantities() {
        let mut hub = SecondaryRaffleHub::new(999);
        let mut p = PlayerState::new(102, "RaffleTester", 1);
        p.gold = 50_000;
        for bad in [DtoValue::from(0i32), DtoValue::from(-5i32), DtoValue::from("abc"), DtoValue::from(1i64 << 32), DtoValue::from((1i64 << 32) + 1)] {
            for (methods, err) in [(["heroLegendRaffle.buyToken", "tmHeroLegendRaffle.buyToken"], "invalid_buy_num"),
                (["heroLegendRaffle.raffle", "tmHeroLegendRaffle.raffle"], "invalid_raffle_num"),
                (["raffleArm.raffle", "tmRaffleArm.raffle"], "invalid_arm_raffle_num")] {
                for m in methods {
                    assert_eq!(hub.dispatch_rpc(m, std::slice::from_ref(&bad), &mut p, NOW).unwrap().unwrap_err(), err);
                }
            }
        }
        assert_eq!(p.gold, 50_000);
    }
    #[test]
    fn rem1_shop_buy_and_raffles_are_atomic_on_bag_full() {
        let mut shop = ShopEngine::default();
        let mut p = PlayerState::new(103, "AtomicTester", 1);
        (p.gold, p.vip) = (1_000_000, 10);
        let _ = shop.get_info(p.uid, 8, NOW);
        let (gold_before, bag_before) = (p.gold, p.bag.to_bag_info_dto());
        assert_eq!(shop.buy_ext(&mut p, 8, false, "", 10, 10, 200, NOW).unwrap_err(), "bag_full");
        assert_eq!((p.gold, p.bag.to_bag_info_dto()), (gold_before, bag_before));
        assert!(shop.buy_ext(&mut p, 8, false, "", 18, 18, 1, NOW).is_ok());
        assert_eq!(p.gold, gold_before - 10);
        let mut pf = PlayerState::new(104, "FullBagTester", 1);
        (pf.gold, pf.vip) = (500_000, 10);
        for cat in crate::player::BagCategory::ALL { pf.bag.grid_max.insert(cat, 0); }
        let (fbag, fgold) = (pf.bag.to_bag_info_dto(), pf.gold);
        assert_eq!(TavernRaffleEngine::new(77).buy_token_by_tid(&mut pf, 16_013, 10, NOW).unwrap_err(), "bag_full");
        assert_eq!((pf.gold, &pf.bag.to_bag_info_dto()), (fgold, &fbag));
        let mut hub = SecondaryRaffleHub::new(78);
        for (m, args) in [("godarmRaffle.singleRaffle", &[][..]), ("heroLegendRaffle.raffle", &[DtoValue::from(1u32)]), ("raffleArm.raffle", &[DtoValue::from(1u32)])] {
            assert_eq!(hub.dispatch_rpc(m, args, &mut pf, NOW).unwrap().unwrap_err(), "bag_full");
            assert_eq!((pf.gold, &pf.bag.to_bag_info_dto()), (fgold, &fbag));
        }
        assert_eq!(hub.godarm.0.states.get(&(pf.uid, 0)).map_or(0, |s| s.count), 0);
        assert_eq!(hub.hero_legend.0.states.get(&(pf.uid, 0)).map_or(0, |s| s.count), 0);
        assert_eq!(hub.limit_arm.0.states.get(&(pf.uid, 0)).map_or(0, |s| s.count), 0);
    }
}
