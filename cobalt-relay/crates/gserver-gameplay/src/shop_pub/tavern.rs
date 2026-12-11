//! Main Tavern Recruitment (`raffle.*` / `tmRaffle.*` / `recruitment.*` / `chat.getLastMainPop`).

use std::collections::{BTreeMap, BTreeSet};

use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::{BagState, PlayerState};
use crate::protocol::{DtoValue, PushPacket};

use super::{
    dto_u32_set, item_drop_dto, next_midnight_ts, partition_pushes_around_response,
    vip_free_raffle_cd_release, vip_limit_raffle_caps, vip_open_first_pick, Rng64,
    PUSH_RECRUITMENT_ADD_NUM,
};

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
const PURPLE_HEROES: &[u32] = &[
    121, 122, 123, 124, 125, 220, 221, 222, 223, 320, 321, 322, 419, 420, 421,
];
const ORANGE_HEROES: &[u32] = &[106, 406, 314, 113, 203, 313, 310, 114, 410, 112, 208];

pub const DIVINE_CHEST_29002_HEROES: &[u32] = &[
    108, 110, 111, 112, 113, 114, 115, 117, 209, 210, 211, 212, 213, 215, 216, 217, 308, 309, 310,
    311, 313, 314, 315, 317, 408, 410, 411, 412, 413, 414, 415, 417, 105, 214, 316, 418,
];
pub const DIVINE_CHEST_29003_HEROES: &[u32] =
    &[106, 107, 109, 203, 207, 208, 306, 307, 312, 406, 407, 409];
pub const RED_HERO_FRAGS: &[u32] = &[50102, 50202, 50302, 50402, 50101, 50201, 50301, 50401];
pub const ORANGE_HERO_FRAGS: &[u32] = &[
    50116, 50204, 50303, 50403, 50103, 50206, 50304, 50404, 50104, 50205, 50305, 50405,
];
pub(super) const BONUS_ITEMS: &[u32] = &[17002, 22102, 22202];

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct HotRotationEntry {
    pub raffle_hot_id: u32,
    pub main_htid: u32,
    pub main_frag_tid: u32,
    pub other1_frags: [u32; 3],
    pub other2_frags: [u32; 7],
}

const fn rot(id: u32, htid: u32, frag: u32, o1: [u32; 3], o2: [u32; 7]) -> HotRotationEntry {
    HotRotationEntry {
        raffle_hot_id: id,
        main_htid: htid,
        main_frag_tid: frag,
        other1_frags: o1,
        other2_frags: o2,
    }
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
    rot(1, 116, 50116, WEI_O1, WEI_O2),
    rot(2, 204, 50204, SHU_O1, SHU_O2),
    rot(3, 303, 50303, WU_O1, WU_O2),
    rot(4, 403, 50403, QUN_O1, QUN_O2),
    rot(5, 103, 50103, WEI_O1, WEI_O2),
    rot(6, 206, 50206, SHU_O1, SHU_O2),
    rot(7, 304, 50304, WU_O1, WU_O2),
    rot(8, 404, 50404, QUN_O1, QUN_O2),
    rot(9, 104, 50104, WEI_O1, WEI_O2),
    rot(10, 205, 50205, SHU_O1, SHU_O2),
    rot(11, 305, 50305, WU_O1, WU_O2),
    rot(12, 405, 50405, QUN_O1, QUN_O2),
];

const RED_ROTATION_TABLE: [HotRotationEntry; 8] = [
    rot(13, 102, 50102, WEI_O1, WEI_O2),
    rot(14, 202, 50202, SHU_O1, SHU_O2),
    rot(15, 302, 50302, WU_O1, WU_O2),
    rot(16, 402, 50402, QUN_O1, QUN_O2),
    rot(17, 101, 50101, WEI_O1, WEI_O2),
    rot(18, 201, 50201, SHU_O1, SHU_O2),
    rot(19, 301, 50301, WU_O1, WU_O2),
    rot(20, 401, 50401, QUN_O1, QUN_O2),
];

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
        let cur_day = gserver_player::utc7_day_index(now_ts);
        if self.day_bucket == 0 {
            self.day_bucket = cur_day;
            if self.warrior_get_free_time == 0 {
                self.warrior_get_free_time = now_ts;
            }
            if self.divine_get_free_time == 0 {
                self.divine_get_free_time = now_ts;
            }
        } else if cur_day > self.day_bucket {
            self.day_bucket = cur_day;
            self.warrior_free_left_today = 5;
            self.warrior_free_ready_at = 0;
            self.warrior_get_free_time = 0;
            self.divine_free_used_today = 0;
            self.divine_free_ready_at = 0;
            self.divine_get_free_time = 0;
            self.hot_free_used = 0;
            self.hot_free_ready_at = 0;
            self.hot_get_free_time = 0;
            self.red_free_used = 0;
            self.red_free_ready_at = 0;
            self.red_get_free_time = 0;
            self.hot_num_today = 0;
            self.red_num_today = 0;
            self.hot_refresh_count = 0;
            self.hot_va_hots[0].0 = self.hot_next_pos[0] % 12;
            self.hot_va_hots[1].0 = self.hot_next_pos[1] % 12;
            self.hot_next_pos = [
                (self.hot_va_hots[0].0 + 2) % 12,
                (self.hot_va_hots[1].0 + 2) % 12,
            ];
            self.red_va_hots[0].0 = self.red_next_pos[0] % 8;
            self.red_va_hots[1].0 = self.red_next_pos[1] % 8;
            self.red_next_pos = [
                (self.red_va_hots[0].0 + 2) % 8,
                (self.red_va_hots[1].0 + 2) % 8,
            ];
        }
        if self.divine_free_used_today > 0
            && self.divine_free_ready_at > 0
            && now_ts >= self.divine_free_ready_at
        {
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

pub type RaffleEngine = TavernRaffleEngine;

impl TavernRaffleEngine {
    pub const TOKEN_WARRIOR: u32 = 16011;
    pub const TOKEN_DIVINE: u32 = 16012;
    pub const TOKEN_RECRUIT_SEAL: u32 = 16013;

    pub fn new(seed: u64) -> Self {
        Self {
            rng: Rng64::new(seed),
            states: BTreeMap::new(),
            marquee_seq: 1,
            marquee_log: Vec::new(),
        }
    }
    pub fn state_mut(&mut self, uid: u64) -> &mut PlayerRaffleState {
        self.states.entry(uid).or_default()
    }
    pub(super) fn state_opt_mut(&mut self, uid: u64) -> Option<&mut PlayerRaffleState> {
        self.states.get_mut(&uid)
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

    fn record_marquee(
        &mut self,
        uname: &str,
        now_ts: u64,
        raffle_type: u32,
        hero_htid: Option<u32>,
        item_tid: Option<u32>,
    ) {
        let id = self.marquee_seq;
        self.marquee_seq += 1;
        self.marquee_log.push(RaffleMarqueeEntry {
            id,
            uname: uname.to_owned(),
            time: now_ts,
            raffle_type,
            hero_htid,
            item_tid,
        });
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
                (
                    "va_hots",
                    DtoValue::array(slots.iter().map(|&(pos, hp)| {
                        DtoValue::map([
                            ("pos", DtoValue::from(pos % m)),
                            (
                                "hot_pos",
                                DtoValue::array([
                                    DtoValue::from(hp[0] % 3),
                                    DtoValue::from(hp[1] % 7),
                                ]),
                            ),
                        ])
                    })),
                ),
                (
                    "next_hot_pos",
                    DtoValue::array([DtoValue::from(next[0] % m), DtoValue::from(next[1] % m)]),
                ),
                ("hot_refresh_time", DtoValue::from(refresh_ts)),
            ])
        };
        DtoValue::map([
            (
                "raffle",
                DtoValue::map([
                    (
                        "primary_free_num",
                        DtoValue::from(5u32.saturating_sub(st.warrior_free_left_today)),
                    ),
                    (
                        "primary_free_time",
                        DtoValue::from(st.warrior_free_ready_at),
                    ),
                    (
                        "primary_get_free_time",
                        DtoValue::from(st.warrior_get_free_time),
                    ),
                    (
                        "senior_free_num",
                        DtoValue::from(u32::from(st.divine_free_used_today > 0)),
                    ),
                    ("senior_free_time", DtoValue::from(st.divine_free_ready_at)),
                    (
                        "senior_get_free_time",
                        DtoValue::from(st.divine_get_free_time),
                    ),
                    (
                        "primary_raffle_num",
                        DtoValue::from(st.warrior_pity_counter),
                    ),
                    ("senior_raffle_num", DtoValue::from(st.divine_pity_counter)),
                    (
                        "senior_first_muti_raffle",
                        DtoValue::from(u32::from(st.first_divine_ten_used)),
                    ),
                    ("va_senior_luck_hero", dto_u32_set(&st.claimed_divine_boxes)),
                    ("senior_luck_num", DtoValue::from(st.divine_luck)),
                    (
                        "hot_free_num",
                        DtoValue::from(u32::from(st.hot_free_used > 0)),
                    ),
                    ("hot_free_time", DtoValue::from(0u32)),
                    ("hot_get_free_time", DtoValue::from(st.hot_get_free_time)),
                    ("hot_luck_num", DtoValue::from(st.hot_luck)),
                    ("va_hot_luck_hero", dto_u32_set(&st.claimed_hot_boxes)),
                    ("hot_num_today", DtoValue::from(st.hot_num_today)),
                    (
                        "red_free_num",
                        DtoValue::from(u32::from(st.red_free_used > 0)),
                    ),
                    ("red_free_time", DtoValue::from(0u32)),
                    ("red_get_free_time", DtoValue::from(st.red_get_free_time)),
                    ("red_luck_num", DtoValue::from(st.red_luck)),
                    ("va_red_luck_hero", dto_u32_set(&st.claimed_red_boxes)),
                    ("red_num_today", DtoValue::from(st.red_num_today)),
                ]),
            ),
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

    pub(super) fn roll_luck(rng: &mut Rng64, t1: u32, t2: u32) -> (u32, u32) {
        let r = rng.gen_below(10_000);
        let mult = if r < t1 {
            1
        } else if r < t2 {
            2
        } else {
            4
        };
        (10 * mult, mult)
    }

    pub fn draw_auto_warrior(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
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
        if !(1..=10).contains(&count) {
            return Err("invalid_draw_count");
        }
        if !matches!(pool, RafflePool::Warrior | RafflePool::Divine) {
            return Err("unsupported_standard_pool");
        }

        let mut st = self.states.entry(player.uid).or_default().clone();
        st.sync_timers(now_ts);
        enum StandardPay {
            Free,
            Token(u32, u32),
            Gold(i64),
        }
        let pay = if pool == RafflePool::Warrior {
            if allow_free
                && st.warrior_free_left_today >= count
                && now_ts >= st.warrior_free_ready_at
            {
                st.warrior_free_left_today -= count;
                if count == 1 && st.warrior_free_left_today > 0 {
                    st.warrior_free_ready_at =
                        now_ts + 300u64.saturating_sub(vip_free_raffle_cd_release(player.vip));
                } else if st.warrior_free_left_today == 0 {
                    st.warrior_free_ready_at = next_midnight_ts(now_ts);
                }
                StandardPay::Free
            } else if player.bag.count_by_tid(Self::TOKEN_WARRIOR) >= count {
                StandardPay::Token(Self::TOKEN_WARRIOR, count)
            } else {
                return Err("not_enough_warrior_tokens");
            }
        } else if count == 1
            && allow_free
            && st.divine_free_used_today == 0
            && now_ts >= st.divine_free_ready_at
        {
            st.divine_free_used_today = 1;
            st.divine_free_ready_at = next_midnight_ts(now_ts);
            StandardPay::Free
        } else if player.bag.count_by_tid(Self::TOKEN_DIVINE) >= count {
            StandardPay::Token(Self::TOKEN_DIVINE, count)
        } else {
            let disc = count == 10 && !st.first_divine_ten_used && vip_open_first_pick(player.vip);
            let seal_cost = if count == 1 {
                300
            } else if disc {
                900
            } else if count == 10 {
                2_850
            } else {
                300 * count
            };
            let p = if player.bag.count_by_tid(Self::TOKEN_RECRUIT_SEAL) >= seal_cost {
                StandardPay::Token(Self::TOKEN_RECRUIT_SEAL, seal_cost)
            } else if player.gold >= i64::from(seal_cost) {
                StandardPay::Gold(i64::from(seal_cost))
            } else {
                return Err("not_enough_gold_or_tokens");
            };
            if count == 10 {
                st.first_divine_ten_used = true;
            }
            p
        };

        let (mut bag_deltas, mut gold_spent) = (Vec::new(), false);
        match pay {
            StandardPay::Free => {}
            StandardPay::Token(tok_tid, tok_qty) => {
                bag_deltas.extend(player.bag.consume_item(tok_tid, tok_qty)?)
            }
            StandardPay::Gold(g) => {
                player.gold -= g;
                gold_spent = true;
            }
        }

        let unit_copper = if pool == RafflePool::Warrior {
            1_000
        } else {
            2_000
        };
        player.copper = player
            .copper
            .saturating_add(unit_copper * i64::from(count))
            .min(PlayerState::COPPER_CAP);

        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) {
            pushes.push(bp);
        }

        let (mut reward_list, mut last_boom, mut boom_count, mut marquee_heroes) =
            (Vec::with_capacity(count as usize), 0u32, 0u32, Vec::new());
        for _ in 0..count {
            st.recruitment_num = st.recruitment_num.saturating_add(1);
            let htid = if pool == RafflePool::Warrior {
                st.warrior_pity_counter += 1;
                let force = (st.warrior_pity_counter + 1).is_multiple_of(10)
                    || st.warrior_pity_counter.is_multiple_of(10);
                Self::roll_warrior(&mut self.rng, force)
            } else {
                st.divine_pity_counter += 1;
                let force = (st.divine_pity_counter + 3).is_multiple_of(10)
                    || st.divine_pity_counter.is_multiple_of(10);
                let (gain, mult) = Self::roll_luck(&mut self.rng, 7_000, 9_000);
                st.divine_luck = (st.divine_luck + gain).min(1_500);
                last_boom = mult;
                if mult > 1 {
                    boom_count += 1;
                }
                Self::roll_divine(&mut self.rng, force)
            };
            let (hero, hero_push) = player.roster.recruit_hero_to_bench(htid, 1, now_ts);
            if hero.quality >= 5 {
                marquee_heroes.push(hero.htid);
            }
            pushes.push(hero_push);
            reward_list.push(DtoValue::map([(
                hero.htid.to_string(),
                DtoValue::from(hero.hid),
            )]));
        }

        for m_htid in marquee_heroes {
            self.record_marquee(&player.uname, now_ts, pool as u32, Some(m_htid), None);
        }
        pushes.push(PushPacket::new(
            PUSH_RECRUITMENT_ADD_NUM,
            DtoValue::from(count),
            now_ts,
        ));
        let mut user_fields = vec![
            ("copper", DtoValue::from(player.copper)),
            ("fight_force", DtoValue::from(player.fight_force())),
        ];
        if gold_spent {
            user_fields.push(("gold", DtoValue::from(player.gold)));
        }
        pushes.push(PlayerState::build_user_update_push(user_fields, now_ts));

        let cur_luck = st.divine_luck;
        self.states.insert(player.uid, st);

        let ret = if pool == RafflePool::Warrior {
            DtoValue::map([("reward", DtoValue::Array(reward_list))])
        } else {
            let boom_kv = if count == 1 {
                ("luck_boom", DtoValue::from(last_boom))
            } else {
                ("luck_boom_num", DtoValue::from(boom_count))
            };
            DtoValue::map([
                ("reward", DtoValue::Array(reward_list)),
                ("senior_luck_num", DtoValue::from(cur_luck)),
                boom_kv,
            ])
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
        if !matches!(pool, RafflePool::HotLimit | RafflePool::RedHero)
            || (count != 1 && count != 10)
        {
            return Err("invalid_limit_draw");
        }
        let is_hot = pool == RafflePool::HotLimit;
        let slot_idx = (pos as usize) % 2;
        let needed_seal: u32 = if count == 1 {
            if is_hot {
                300
            } else {
                500
            }
        } else {
            4_000
        };
        let (hot_cap, red_cap) = vip_limit_raffle_caps(player.vip);

        let mut st = self.states.entry(player.uid).or_default().clone();
        st.sync_timers(now_ts);

        let is_free = count == 1
            && if is_hot {
                st.hot_free_used == 0 && now_ts >= st.hot_free_ready_at
            } else {
                st.red_free_used == 0 && now_ts >= st.red_free_ready_at
            };

        enum HotRedPay {
            Free,
            Seal(u32),
            Gold(i64),
        }
        let pay = if is_free {
            if is_hot {
                (st.hot_free_used, st.hot_get_free_time, st.hot_free_ready_at) =
                    (1, now_ts, now_ts + 172_800);
            } else {
                (st.red_free_used, st.red_get_free_time, st.red_free_ready_at) =
                    (1, now_ts, now_ts + 172_800);
            }
            HotRedPay::Free
        } else {
            if is_hot && st.hot_num_today + count > hot_cap {
                return Err("exceed_vip_hot_limit");
            }
            if !is_hot && st.red_num_today + count > red_cap {
                return Err("exceed_vip_red_limit");
            }
            let p = if player.bag.count_by_tid(Self::TOKEN_RECRUIT_SEAL) >= needed_seal {
                HotRedPay::Seal(needed_seal)
            } else if player.gold >= i64::from(needed_seal) {
                HotRedPay::Gold(i64::from(needed_seal))
            } else {
                return Err("not_enough_gold_or_seal");
            };
            if is_hot {
                st.hot_num_today += count;
            } else {
                st.red_num_today += count;
            }
            p
        };

        let (rot_entry, sub_pos) = if is_hot {
            let (p, s) = st.hot_va_hots[slot_idx];
            (HOT_ROTATION_TABLE[(p as usize) % 12], s)
        } else {
            let (p, s) = st.red_va_hots[slot_idx];
            (RED_ROTATION_TABLE[(p as usize) % 8], s)
        };
        let bonus_copper = if count == 1 {
            if is_hot {
                3_000i64
            } else {
                5_000i64
            }
        } else {
            0
        };

        let (sub1, sub2) = (
            rot_entry.other1_frags[(sub_pos[0] as usize) % 3],
            rot_entry.other2_frags[(sub_pos[1] as usize) % 7],
        );
        let (mut reward_entries, mut reward_dtos, mut last_boom, mut boom_count) = (
            Vec::with_capacity(count as usize),
            Vec::with_capacity(count as usize),
            1u32,
            0u32,
        );
        let (p_main, p_s1, p_s2) = if is_hot { (35, 55, 75) } else { (50, 65, 80) };

        for _ in 0..count {
            if is_hot {
                let (gain, mult) = Self::roll_luck(&mut self.rng, 8_500, 9_500);
                st.hot_luck = (st.hot_luck + gain).min(1_000);
                last_boom = mult;
                if mult > 1 {
                    boom_count += 1;
                }
            } else {
                st.red_luck = (st.red_luck + 10).min(1_000);
            }
            let r = self.rng.gen_below(100);
            let (tid, qty) = if r < p_main {
                (rot_entry.main_frag_tid, 5)
            } else if r < p_s1 {
                (sub1, 3)
            } else if r < p_s2 {
                (sub2, 3)
            } else {
                (self.rng.pick(BONUS_ITEMS), 2)
            };
            reward_entries.push(RewardEntry::Item { tid, qty });
            reward_dtos.push(item_drop_dto(tid, qty));
        }

        let consume_opt = match pay {
            HotRedPay::Seal(q) => Some((Self::TOKEN_RECRUIT_SEAL, q)),
            _ => None,
        };
        if !player.bag.can_fit_items_after_consuming(
            consume_opt,
            reward_entries.iter().filter_map(|e| match *e {
                RewardEntry::Item { tid, qty } if qty > 0 => Some((tid, qty)),
                _ => None,
            }),
        ) {
            return Err("bag_full");
        }

        let (mut bag_deltas, mut spent_gold) = (Vec::new(), false);
        match pay {
            HotRedPay::Free => {}
            HotRedPay::Seal(q) => {
                bag_deltas.extend(player.bag.consume_item(Self::TOKEN_RECRUIT_SEAL, q)?)
            }
            HotRedPay::Gold(g) => {
                player.gold -= g;
                spent_gold = true;
            }
        }
        if bonus_copper > 0 {
            player.copper = player
                .copper
                .saturating_add(bonus_copper)
                .min(PlayerState::COPPER_CAP);
        }

        let granted = grant_rewards_to_player(player, &reward_entries, now_ts)?;
        let (mut pre_pushes, mut post_pushes) = partition_pushes_around_response(granted);
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) {
            pre_pushes.insert(0, bp);
        }
        if spent_gold || bonus_copper > 0 {
            let mut ufields = vec![("copper", DtoValue::from(player.copper))];
            if spent_gold {
                ufields.push(("gold", DtoValue::from(player.gold)));
            }
            post_pushes.push(PlayerState::build_user_update_push(ufields, now_ts));
        }
        pre_pushes.extend(post_pushes);

        let ret = if is_hot {
            let boom_kv = if count == 1 {
                ("luck_boom", DtoValue::from(last_boom))
            } else {
                ("luck_boom_num", DtoValue::from(boom_count))
            };
            DtoValue::map([
                ("reward", DtoValue::Array(reward_dtos)),
                ("hot_luck_num", DtoValue::from(st.hot_luck)),
                ("luck_num", DtoValue::from(st.hot_luck)),
                boom_kv,
            ])
        } else {
            DtoValue::map([
                ("reward", DtoValue::Array(reward_dtos)),
                ("red_luck_num", DtoValue::from(st.red_luck)),
                ("luck_num", DtoValue::from(st.red_luck)),
                ("luck_boom", DtoValue::from(last_boom)),
            ])
        };
        self.states.insert(player.uid, st);
        Ok((ret, pre_pushes))
    }

    pub fn draw_limit_or_red(
        &mut self,
        player: &mut PlayerState,
        pool: RafflePool,
        count_or_pos: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        match (pool, count_or_pos) {
            (RafflePool::RedHero, p @ (0 | 1)) => self.draw_hot_or_red(player, pool, p, 1, now_ts),
            (_, c @ (1 | 10)) => self.draw_hot_or_red(player, pool, 0, c, now_ts),
            _ => Err("invalid_limit_draw"),
        }
    }

    pub fn buy_token(
        &mut self,
        player: &mut PlayerState,
        qty: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.buy_token_by_tid(player, Self::TOKEN_RECRUIT_SEAL, qty, now_ts)
    }

    pub fn buy_token_by_tid(
        &mut self,
        player: &mut PlayerState,
        tid: u32,
        qty: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if qty == 0 {
            return Err("invalid_qty");
        }
        let target_tid = if tid == Self::TOKEN_DIVINE || tid == Self::TOKEN_RECRUIT_SEAL {
            tid
        } else {
            Self::TOKEN_RECRUIT_SEAL
        };
        let unit_cost = if target_tid == Self::TOKEN_DIVINE {
            280i64
        } else {
            1i64
        };
        let cost = i64::from(qty).saturating_mul(unit_cost);
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        if !player.bag.can_fit_item(target_tid, qty) {
            return Err("bag_full");
        }
        player.gold -= cost;
        let deltas = player.bag.add_item(target_tid, qty, now_ts)?;
        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&deltas, now_ts) {
            pushes.push(bp);
        }
        pushes.push(PlayerState::build_user_update_push(
            [("gold", DtoValue::from(player.gold))],
            now_ts,
        ));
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
        let mut st = self.states.entry(player.uid).or_default().clone();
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
                if st.divine_luck < req {
                    return Err("luck_not_enough");
                }
                if !st.claimed_divine_boxes.insert(req) {
                    return Err("box_already_claimed");
                }
                let choices = if req == 1500 {
                    DIVINE_CHEST_29003_HEROES
                } else {
                    DIVINE_CHEST_29002_HEROES
                };
                let &htid = choices
                    .get(choice_or_pos as usize)
                    .ok_or("invalid_hero_choice_index")?;
                pushes.push(player.roster.recruit_hero_to_bench(htid, 1, now_ts).1);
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
                    (
                        &mut st.hot_luck,
                        &mut st.claimed_hot_boxes,
                        HOT_ROTATION_TABLE[hp].main_frag_tid,
                        [10, 20, 30, 40][idx],
                    )
                } else {
                    let rp = (st.red_va_hots[(choice_or_pos as usize) % 2].0 as usize) % 8;
                    (
                        &mut st.red_luck,
                        &mut st.claimed_red_boxes,
                        RED_ROTATION_TABLE[rp].main_frag_tid,
                        [20, 35, 45, 60][idx],
                    )
                };
                if *cur_luck < req {
                    return Err("luck_not_enough");
                }
                if !claimed.insert(req) {
                    return Err("box_already_claimed");
                }
                if !player.bag.can_fit_item(frag_tid, qty) {
                    return Err("bag_full");
                }
                let deltas = player.bag.add_item(frag_tid, qty, now_ts)?;
                if let Some(bp) = BagState::build_update_push(&deltas, now_ts) {
                    pushes.push(bp);
                }
                if claimed.len() >= 4 {
                    *cur_luck = cur_luck.saturating_sub(1_000);
                    claimed.clear();
                }
                *cur_luck
            }
            RafflePool::Warrior => return Err("pool_has_no_luck_box"),
        };

        self.states.insert(player.uid, st);
        Ok((DtoValue::from(new_luck), pushes))
    }

    pub fn refresh_hot_by_hand(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let next_n = {
            let st = self.states.entry(player.uid).or_default();
            st.sync_timers(now_ts);
            st.hot_refresh_count + 1
        };
        let cost: i64 = match next_n {
            1 => 100,
            2 => 200,
            _ => 300,
        };
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        player.gold -= cost;
        {
            let st = self.states.entry(player.uid).or_default();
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
            if let (Some(vh), Some(np), DtoValue::Map(m)) = (
                hot_sub.get("va_hots").cloned(),
                hot_sub.get("next_hot_pos").cloned(),
                &mut info,
            ) {
                m.insert("va_hots".into(), vh);
                m.insert("next_hot_pos".into(), np);
            }
        }
        Ok((
            info,
            vec![PlayerState::build_user_update_push(
                [("gold", DtoValue::from(player.gold))],
                now_ts,
            )],
        ))
    }

    pub fn get_recruitment_info(&mut self, uid: u64) -> DtoValue {
        let st = self.state_mut(uid);
        DtoValue::map([
            ("num", DtoValue::from(st.recruitment_num)),
            ("reward", dto_u32_set(&st.claimed_recruitment_tiers)),
        ])
    }

    pub fn receive_recruitment_reward(
        &mut self,
        player: &mut PlayerState,
        tier_idx: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        const CONDITIONS: [u32; 9] = [10, 20, 40, 60, 80, 100, 130, 160, 200];
        if !(1..=9).contains(&tier_idx) {
            return Err("invalid_recruitment_tier");
        }
        let mut st = self.state_mut(player.uid).clone();
        if st.recruitment_num < CONDITIONS[(tier_idx - 1) as usize] {
            return Err("recruitment_num_not_enough");
        }
        if !st.claimed_recruitment_tiers.insert(tier_idx) {
            return Err("recruitment_reward_already_claimed");
        }
        let rewards: &[RewardEntry] = match tier_idx {
            1 => &[
                RewardEntry::Gold(100),
                RewardEntry::Item { tid: 16012, qty: 1 },
            ],
            2 => &[
                RewardEntry::Gold(200),
                RewardEntry::Item { tid: 16012, qty: 2 },
            ],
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
                    if let Some(h) = e.hero_htid {
                        va_item.insert("1".into(), DtoValue::array([DtoValue::from(h)]));
                    }
                    if let Some(t) = e.item_tid {
                        va_item.insert("2".into(), DtoValue::array([DtoValue::from(t)]));
                    }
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
