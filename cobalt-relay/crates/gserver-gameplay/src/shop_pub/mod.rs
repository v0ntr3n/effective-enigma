//! Tavern Gacha (`raffle.*`, `tmRaffle.*`, `recruitment.*`, `chat.getLastMainPop`),
//! Parameterized Secondary Raffle Engines (`godarmRaffle.*`, `heroLegendRaffle.*`,
//! `activity*Recruit.*`, `activityFamousRaffle.*`, `raffleArm.*`), and Unified Shop Engines.

use std::collections::{BTreeMap, BTreeSet};

use crate::protocol::{push, DtoValue, PushPacket};

mod daily_reset;
mod mystery_shop;
mod quick_buy;
mod secondary_raffle;
mod shops;
mod tavern;
#[cfg(test)]
mod tests;

pub use secondary_raffle::{
    ActivityRecruitEngine, GodArmRaffleEngine, HeroLegendRaffleEngine, LimitArmRaffleEngine,
    ParameterizedSecondaryEngine, PlayerFestivalRaffleState, PlayerGodArmRaffleState,
    PlayerHeroLegendRaffleState, PlayerLimitArmState, SecondaryRaffleHub, SecondaryRaffleState,
};
pub use shops::{
    ActivityDiscountShopEngine, ActivityShopEngine, BabelShopEngine, BabelTowerShopEngine,
    PlayerTraderShopState, ShopEngine, TimeMachineTraderEngine, TraderShopEngine,
};
pub use tavern::{
    HotRotationEntry, PlayerRaffleState, RaffleEngine, RaffleMarqueeEntry, RafflePool,
    TavernRaffleEngine, DIVINE_CHEST_29002_HEROES, DIVINE_CHEST_29003_HEROES, ORANGE_HERO_FRAGS,
    RED_HERO_FRAGS,
};

pub const PUSH_RECRUITMENT_ADD_NUM: &str = "sc.recruitment.addnum";

pub const SHOP_REFRESH_TOKEN_TID: u32 = 16001;
pub const SHOP_REFRESH_TYPE_FREE: u32 = 1;
pub const SHOP_REFRESH_TYPE_ITEM: u32 = 2;
pub const SHOP_REFRESH_TYPE_MONEY: u32 = 3;
pub const SHOP_REFRESH_TYPE_ADD_FREE: u32 = 4;

/// Maps internal refresh-cost type codes to the exact Lua `g.shopConst.SHOP_REFRESH_TYPE_*` keys.
pub fn shop_refresh_type_wire_key(code: u32) -> &'static str {
    match code {
        SHOP_REFRESH_TYPE_FREE => "free",
        SHOP_REFRESH_TYPE_ITEM => "item",
        SHOP_REFRESH_TYPE_MONEY => "money",
        SHOP_REFRESH_TYPE_ADD_FREE => "add_free",
        _ => "money",
    }
}

pub(super) fn encode_refresh_cost_type_map(counts: [u32; 4]) -> DtoValue {
    let mut map = BTreeMap::new();
    for (idx, count) in counts.into_iter().enumerate() {
        if count > 0 {
            map.insert(
                shop_refresh_type_wire_key((idx + 1) as u32).to_string(),
                DtoValue::from(count),
            );
        }
    }
    DtoValue::Map(map)
}

pub fn partition_pushes_around_response(
    pushes: Vec<PushPacket>,
) -> (Vec<PushPacket>, Vec<PushPacket>) {
    pushes.into_iter().partition(|p| {
        p.callback_name != push::USER_UPDATE && p.callback_name != "tmUser.updateUser"
    })
}

pub(super) fn dto_u32_set(s: &BTreeSet<u32>) -> DtoValue {
    DtoValue::Array(s.iter().copied().map(DtoValue::from).collect())
}

pub(super) fn parse_u32_set(m: &BTreeMap<String, DtoValue>, key: &str) -> BTreeSet<u32> {
    m.get(key)
        .and_then(DtoValue::as_array)
        .map(|a| a.iter().filter_map(DtoValue::as_u32).collect())
        .unwrap_or_default()
}

pub(super) fn item_drop_dto(tid: u32, qty: u32) -> DtoValue {
    DtoValue::map([(
        "item",
        DtoValue::map([(tid.to_string(), DtoValue::from(qty))]),
    )])
}

pub(super) fn next_midnight_ts(now_ts: u64) -> u64 {
    gserver_player::next_utc7_midnight_ts(now_ts)
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Rng64 {
    state: u64,
}

impl Rng64 {
    pub fn new(seed: u64) -> Self {
        Self {
            state: if seed == 0 {
                0x9E37_79B9_7F4A_7C15
            } else {
                seed
            },
        }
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
    pub(super) fn pick<T: Copy>(&mut self, slice: &[T]) -> T {
        slice[self.gen_below(slice.len() as u32) as usize]
    }
}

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
        (30, 15),
        (40, 20),
        (50, 25),
        (60, 30),
        (70, 40),
        (80, 45),
        (90, 50),
        (100, 55),
        (110, 60),
        (125, 65),
        (140, 70),
        (160, 75),
        (180, 78),
        (200, 80),
    ];
    if (vip as usize) < CAPS.len() {
        CAPS[vip as usize]
    } else {
        (200, 100)
    }
}

pub const fn vip_secondary_recruit_cap(vip: u32) -> u32 {
    if vip >= 10 {
        100
    } else {
        50 + (vip / 2) * 10
    }
}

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

/// Closed-form stepped pricing calculator over `(up_to_count, extra_price)` brackets.
pub fn total_cost_for_stepped(
    unit_price: u64,
    bought: u32,
    increase_steps: &[(u32, u64)],
    buy_num: u32,
) -> Option<u64> {
    if buy_num == 0 {
        return Some(0);
    }
    if increase_steps.is_empty() {
        return u64::try_from(u128::from(unit_price).checked_mul(u128::from(buy_num))?).ok();
    }
    let mut cursor = u64::from(bought);
    let end = cursor + u64::from(buy_num);
    let mut total = 0u128;
    for &(up_to, step_add) in increase_steps {
        let step_end = if up_to == u32::MAX {
            end
        } else {
            end.min(u64::from(up_to))
        };
        if cursor < step_end {
            let unit = u128::from(unit_price).checked_add(u128::from(step_add))?;
            total = total.checked_add(u128::from(step_end - cursor).checked_mul(unit)?)?;
            cursor = step_end;
            if cursor >= end {
                break;
            }
        }
    }
    if cursor < end {
        let tail_add = increase_steps.last().map_or(0, |s| s.1);
        let unit = u128::from(unit_price).checked_add(u128::from(tail_add))?;
        total = total.checked_add(u128::from(end - cursor).checked_mul(unit)?)?;
    }
    u64::try_from(total).ok()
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
        if self.max_buy == u32::MAX {
            return u32::MAX;
        }
        let mut limit = if is_multi {
            self.max_buy.saturating_mul(5)
        } else {
            self.max_buy
        };
        if !self.vip_buy_table.is_empty() {
            let extra = self
                .vip_buy_table
                .iter()
                .find(|&&(v_lv, _)| vip <= v_lv)
                .or_else(|| self.vip_buy_table.last())
                .map_or(0, |s| s.1);
            limit = limit.saturating_add(extra);
        } else if self.vip_lv_inc > 0 {
            limit = limit.saturating_add(vip.saturating_mul(self.vip_lv_inc));
        }
        limit
    }

    pub fn total_cost_for(&self, buy_num: u32) -> Option<u64> {
        total_cost_for_stepped(self.unit_price, self.bought, self.increase_steps, buy_num)
    }

    pub fn to_dto(&self) -> DtoValue {
        self.to_dto_for_vip(0, false)
    }

    pub fn to_dto_for_vip(&self, vip: u32, is_multi: bool) -> DtoValue {
        let eff = self.effective_max_buy(vip, is_multi);
        let wire_max = if eff == u32::MAX { -1 } else { i64::from(eff) };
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

#[derive(Debug, Clone)]
pub struct PlayerShopSheet {
    pub shop_type: u32,
    pub is_time_machine: bool,
    pub day_bucket: u64,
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
    pub normal_auto_buy_items: Vec<(u32, u32, u32)>,
    pub quick_buy_items: Vec<u32>,
    pub quick_buy_heroes: Vec<u32>,
    pub quick_buy_coin_type: u32,
    pub quick_buy_gold_limit: u64,
    pub quick_buy_consume: Vec<u32>,
    pub offers: Vec<ShopOffer>,
}

#[derive(Debug, Clone, Copy)]
pub(super) struct ShopTypeConfig {
    pub(super) is_random_refresh: bool,
    pub(super) slot_count: usize,
    pub(super) free_upper_limit: u32,
    pub(super) free_cd_secs: u64,
    pub(super) refresh_token_qty: u32,
    pub(super) refresh_res_type: Option<u32>,
    pub(super) refresh_price: u64,
    pub(super) daily_refresh_limit: u32,
}

pub(super) fn config_for_shop_type(shop_type: u32) -> ShopTypeConfig {
    let (
        is_random_refresh,
        slot_count,
        free_upper_limit,
        free_cd_secs,
        refresh_token_qty,
        refresh_res_type,
        refresh_price,
        daily_refresh_limit,
    ) = match shop_type {
        1 => (true, 6, 3, 7_200, 1, None, 20, 40),
        3 => (true, 6, 10, 7_200, 1, Some(15), 20, 40),
        10 => (true, 6, 10, 7_200, 1, Some(23), 200, 20),
        12 => (true, 24, 0, 7_200, 2, Some(15), 100, 20),
        14 => (true, 6, 10, 7_200, 1, Some(28), 20, 18),
        19 => (true, 8, 10, 7_200, 1, Some(34), 20, 15),
        21 => (true, 6, 10, 7_200, 1, Some(46), 20, 20),
        22 => (true, 6, 10, 21_600, 1, Some(50), 20, 20),
        23 => (true, 6, 10, 21_600, 1, Some(53), 20, 30),
        _ => (false, 0, 0, 86_400, 0, None, 20, 20),
    };
    ShopTypeConfig {
        is_random_refresh,
        slot_count,
        free_upper_limit,
        free_cd_secs,
        refresh_token_qty,
        refresh_res_type,
        refresh_price,
        daily_refresh_limit,
    }
}

pub(super) type StaticWareRow = (u32, u32, u32, u32, u32, u64, i32, u32, u32, u32);

pub(super) const INC_STAMINA_PILL: &[(u32, u64)] = &[
    (3, 0),
    (5, 10),
    (7, 20),
    (9, 30),
    (11, 40),
    (13, 50),
    (15, 60),
    (17, 70),
    (999, 80),
];
pub(super) const INC_EXP_BOOK: &[(u32, u64)] = &[
    (2, 0),
    (4, 10),
    (6, 20),
    (8, 30),
    (10, 40),
    (12, 50),
    (14, 60),
    (16, 70),
    (999, 80),
];
pub(super) const INC_REVIVE: &[(u32, u64)] = &[
    (1, 0),
    (2, 10),
    (3, 20),
    (4, 30),
    (5, 40),
    (6, 50),
    (7, 60),
    (8, 70),
    (9, 80),
    (10, 90),
];
pub(super) const INC_COMPASS: &[(u32, u64)] = &[
    (3, 0),
    (6, 10),
    (9, 20),
    (12, 30),
    (15, 40),
    (18, 50),
    (21, 60),
    (24, 70),
    (27, 80),
    (30, 90),
    (33, 100),
    (36, 110),
    (39, 120),
    (42, 130),
    (45, 140),
    (99_999, 150),
];
pub(super) const INC_REBEL_TOKEN: &[(u32, u64)] =
    &[(5, 0), (10, 5), (20, 10), (30, 20), (40, 25), (999, 30)];
pub(super) const INC_PET_BOX: &[(u32, u64)] = &[(1, 0), (2, 20), (999, 40)];

pub(super) const VIP_BUY_PILL: &[(u32, u32)] = &[
    (0, 5),
    (1, 14),
    (2, 17),
    (3, 18),
    (4, 19),
    (5, 20),
    (6, 22),
    (7, 24),
    (8, 26),
    (9, 28),
    (10, 30),
    (11, 32),
    (12, 34),
    (13, 36),
    (14, 38),
    (15, 40),
    (16, 42),
];
pub(super) const VIP_BUY_GOLD_BOX: &[(u32, u32)] = &[
    (0, 0),
    (1, 1),
    (2, 3),
    (3, 5),
    (4, 7),
    (5, 9),
    (6, 11),
    (7, 13),
    (8, 15),
    (9, 17),
    (10, 19),
    (11, 21),
    (12, 23),
    (13, 25),
    (14, 27),
    (15, 29),
    (16, 31),
];
pub(super) const VIP_BUY_EXP_BOOK: &[(u32, u32)] = &[
    (0, 0),
    (1, 2),
    (2, 4),
    (3, 6),
    (4, 8),
    (5, 10),
    (6, 12),
    (7, 14),
    (8, 16),
    (9, 18),
    (10, 20),
    (11, 22),
    (12, 24),
    (13, 26),
    (14, 28),
    (15, 30),
    (16, 32),
];
pub(super) const VIP_BUY_BLUE_TREAS: &[(u32, u32)] = &[
    (0, 0),
    (1, 4),
    (2, 8),
    (3, 12),
    (4, 16),
    (5, 20),
    (6, 24),
    (7, 28),
    (8, 32),
    (9, 36),
    (10, 40),
    (11, 44),
    (12, 48),
    (13, 52),
    (14, 56),
    (15, 60),
    (16, 64),
];
pub(super) const VIP_BUY_REBEL: &[(u32, u32)] = &[
    (0, 0),
    (1, 5),
    (2, 10),
    (3, 15),
    (4, 20),
    (5, 25),
    (6, 30),
    (7, 35),
    (8, 40),
    (9, 45),
    (10, 50),
    (11, 55),
    (12, 60),
    (13, 65),
    (14, 70),
    (15, 75),
    (16, 80),
];

pub(super) fn offer_from_static_row(idx: u32, row: StaticWareRow) -> ShopOffer {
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
        need_item: (nkind > 0).then_some(ShopNeedItem {
            kind: nkind,
            tid: ntid,
            qty: nqty,
        }),
        increase_steps: &[],
        vip_lv_inc: 0,
        vip_buy_table: &[],
    }
}
