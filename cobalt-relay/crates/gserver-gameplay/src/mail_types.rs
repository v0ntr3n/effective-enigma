//! Reward entry codecs, reward granting, and mail type discriminants.

use crate::player::{BagState, PlayerState};
use crate::protocol::{push, DtoValue, PushPacket};

pub const PUSH_TM_MAIL_NEW: &str = "tmRe.mail.newMail";
pub const PUSH_TM_REWARD_NEW: &str = "re.tmReward.new";

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum RewardEntry {
    Copper(i64),
    Gold(i64),
    Item { tid: u32, qty: u32 },
    HeroSoul(u64),
    ArenaCoin(u64),
    TowerCoin(u64),
    Hero { htid: u32, count: u32 },
    TmTreasureCoin(u64),
    LordwarCoin(u64),
    Exp(u64),
}

impl RewardEntry {
    pub fn to_triplet_dto(self) -> DtoValue {
        match self {
            Self::Copper(amt) => {
                DtoValue::array([DtoValue::from(1), DtoValue::from(0), DtoValue::from(amt)])
            }
            Self::Gold(amt) => {
                DtoValue::array([DtoValue::from(2), DtoValue::from(0), DtoValue::from(amt)])
            }
            Self::Item { tid, qty } => {
                DtoValue::array([DtoValue::from(4), DtoValue::from(tid), DtoValue::from(qty)])
            }
            Self::HeroSoul(amt) => {
                DtoValue::array([DtoValue::from(15), DtoValue::from(0), DtoValue::from(amt)])
            }
            Self::ArenaCoin(amt) => {
                DtoValue::array([DtoValue::from(9), DtoValue::from(0), DtoValue::from(amt)])
            }
            Self::TowerCoin(amt) => {
                DtoValue::array([DtoValue::from(10), DtoValue::from(0), DtoValue::from(amt)])
            }
            Self::Hero { htid, count } => DtoValue::array([
                DtoValue::from(5),
                DtoValue::from(htid),
                DtoValue::from(count),
            ]),
            Self::TmTreasureCoin(amt) => {
                DtoValue::array([DtoValue::from(201), DtoValue::from(0), DtoValue::from(amt)])
            }
            Self::LordwarCoin(amt) => {
                DtoValue::array([DtoValue::from(32), DtoValue::from(0), DtoValue::from(amt)])
            }
            Self::Exp(amt) => {
                DtoValue::array([DtoValue::from(999), DtoValue::from(0), DtoValue::from(amt)])
            }
        }
    }

    pub fn from_triplet_dto(val: &DtoValue) -> Option<Self> {
        let arr = val.as_array()?;
        if arr.len() < 3 {
            return None;
        }
        let (kind, tid, amt) = (
            arr[0].as_u32()?,
            arr[1].as_u32().unwrap_or(0),
            arr[2].as_i64().unwrap_or(0),
        );
        let u64_amt = amt.max(0) as u64;
        let u32_amt = amt.max(0) as u32;
        match kind {
            1 => Some(Self::Copper(amt)),
            2 => Some(Self::Gold(amt)),
            4 => Some(Self::Item { tid, qty: u32_amt }),
            5 => Some(Self::Hero {
                htid: tid,
                count: u32_amt,
            }),
            7 | 15 => Some(Self::HeroSoul(u64_amt)),
            8 | 9 => Some(Self::ArenaCoin(u64_amt)),
            10 if tid == 0 => Some(Self::TowerCoin(u64_amt)),
            10 => Some(Self::Hero {
                htid: tid,
                count: u32_amt,
            }),
            32 => Some(Self::LordwarCoin(u64_amt)),
            201 => Some(Self::TmTreasureCoin(u64_amt)),
            999 => Some(Self::Exp(u64_amt)),
            _ => None,
        }
    }
}

pub fn grant_rewards_to_player(
    player: &mut PlayerState,
    rewards: &[RewardEntry],
    now_ts: u64,
) -> Result<Vec<PushPacket>, &'static str> {
    if !player
        .bag
        .can_fit_items(rewards.iter().filter_map(|e| match *e {
            RewardEntry::Item { tid, qty } if qty > 0 => Some((tid, qty)),
            _ => None,
        }))
    {
        return Err("bag_full");
    }

    let (
        mut gold_ch,
        mut copper_ch,
        mut copper_over,
        mut soul_ch,
        mut arena_ch,
        mut tower_ch,
        mut tm_ch,
        mut lordwar_ch,
        mut exp_ch,
    ) = (
        false, false, false, false, false, false, false, false, false,
    );
    let (mut bag_deltas, mut pushes) = (Vec::new(), Vec::new());

    for &entry in rewards {
        match entry {
            RewardEntry::Copper(amt) => {
                let next = player.copper.saturating_add(amt);
                player.copper = next.min(PlayerState::COPPER_CAP);
                copper_over |= next > PlayerState::COPPER_CAP;
                copper_ch = true;
            }
            RewardEntry::Gold(amt) => {
                player.gold = player.gold.saturating_add(amt);
                gold_ch = true;
            }
            RewardEntry::HeroSoul(amt) => {
                player.hero_soul = player.hero_soul.saturating_add(amt);
                soul_ch = true;
            }
            RewardEntry::ArenaCoin(amt) => {
                player.arena_coin = player.arena_coin.saturating_add(amt);
                arena_ch = true;
            }
            RewardEntry::TowerCoin(amt) => {
                player.tower_num = player.tower_num.saturating_add(amt);
                tower_ch = true;
            }
            RewardEntry::TmTreasureCoin(amt) => {
                player.tm_treasure_shop_coin = player.tm_treasure_shop_coin.saturating_add(amt);
                tm_ch = true;
            }
            RewardEntry::LordwarCoin(amt) => {
                player.lordwar_coin = player.lordwar_coin.saturating_add(amt);
                lordwar_ch = true;
            }
            RewardEntry::Item { tid, qty } => {
                bag_deltas.extend(player.bag.add_item(tid, qty, now_ts)?)
            }
            RewardEntry::Hero { htid, count } => {
                for _ in 0..count {
                    pushes.push(player.roster.recruit_hero(htid, 1, now_ts).1);
                }
            }
            RewardEntry::Exp(amt) => {
                if amt > 0 {
                    add_player_exp_with_level_up(player, amt);
                    exp_ch = true;
                }
            }
        }
    }

    let mut user_fields = Vec::new();
    for (flag, k, v) in [
        (gold_ch, "gold", DtoValue::from(player.gold)),
        (copper_ch, "copper", DtoValue::from(player.copper)),
        (soul_ch, "hero_soul", DtoValue::from(player.hero_soul)),
        (arena_ch, "arena_coin", DtoValue::from(player.arena_coin)),
        (tower_ch, "tower_coin", DtoValue::from(player.tower_num)),
        (
            tm_ch,
            "tm_treasure_shop_coin",
            DtoValue::from(player.tm_treasure_shop_coin),
        ),
        (
            lordwar_ch,
            "lordwar_coin",
            DtoValue::from(player.lordwar_coin),
        ),
        (exp_ch, "level", DtoValue::from(player.level)),
        (exp_ch, "exp", DtoValue::from(player.exp)),
        (exp_ch, "exp_num", DtoValue::from(player.exp)),
    ] {
        if flag {
            user_fields.push((k, v));
        }
    }
    if !user_fields.is_empty() {
        pushes.insert(0, PlayerState::build_user_update_push(user_fields, now_ts));
    }
    if copper_over {
        pushes.push(PushPacket::new(
            push::USER_COPPER_OVER_MAX,
            DtoValue::from(1u32),
            now_ts,
        ));
    }
    if let Some(bag_push) = BagState::build_update_push(&bag_deltas, now_ts) {
        pushes.push(bag_push);
    }
    Ok(pushes)
}

/// Applies cumulative protagonist EXP using authentic `level_up_exp.db` curve `id = 1`
/// and keeps the protagonist hero instance (`formation[0]`) synchronized.
pub fn add_player_exp_with_level_up(player: &mut PlayerState, exp_gain: u64) {
    if exp_gain == 0 {
        return;
    }
    player.level = player.level.clamp(1, 200);
    if let Some(curve) = gserver_data::exp_curve_by_id(1) {
        let max_exp = curve.total_exp_for_level(200);
        player.exp = player
            .exp
            .max(curve.total_exp_for_level(player.level))
            .saturating_add(exp_gain)
            .min(max_exp);
        player.level = curve
            .level_from_total_exp(player.exp, player.level)
            .min(200);
        if player.level >= 200 {
            player.exp = max_exp;
        }
    } else {
        player.exp = player.exp.saturating_add(exp_gain);
        while player.level < 200 && player.exp >= u64::from(player.level.max(1)) * 200 {
            player.level = (player.level + 1).min(200);
        }
    }
    let main_hid = player.roster.formation[0];
    let target_hid = if player.roster.heroes.contains_key(&main_hid) {
        Some(main_hid)
    } else {
        player
            .roster
            .heroes
            .iter()
            .find_map(|(&hid, h)| gserver_data::is_protagonist_htid(h.htid).then_some(hid))
    };
    if let Some(mh) = target_hid.and_then(|hid| player.roster.heroes.get_mut(&hid)) {
        let changed = mh.level != player.level;
        mh.level = player.level;
        mh.exp = player.exp;
        if changed {
            mh.recalculate_stats();
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum MailType {
    Player = 1,
    System = 2,
    Battle = 3,
}

impl MailType {
    #[allow(non_upper_case_globals)]
    pub const Social: Self = Self::Player;
    pub fn wire_code(self) -> u32 {
        if matches!(self, Self::Player) {
            1
        } else {
            2
        }
    }
}
