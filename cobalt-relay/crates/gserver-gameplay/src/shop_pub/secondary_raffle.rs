//! Unified Parameterized Secondary Raffle Engine (`godarmRaffle.*`, `heroLegendRaffle.*`,
//! `activitySoulStoneRecruit.*`, `activityFamousRaffle.*`, `activityTopAnimalRecruit.*`, `raffleArm.*`).

use std::collections::{BTreeMap, BTreeSet};

use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::{BagState, PlayerState};
use crate::protocol::{DtoValue, PushPacket};

use super::tavern::{TavernRaffleEngine, ORANGE_HERO_FRAGS, RED_HERO_FRAGS};
use super::{dto_u32_set, item_drop_dto, parse_u32_set, vip_secondary_recruit_cap, Rng64};

fn parse_optional_box_id_arg(args: &[DtoValue]) -> Result<u32, &'static str> {
    let Some(first) = args.first() else {
        return Ok(1);
    };
    if matches!(first, DtoValue::Null) {
        return Ok(1);
    }
    if let Some(inner) = first.get("boxId") {
        return Ok(
            crate::engine::parse_optional_positive_dto_u32(Some(inner), "invalid_box_id")?
                .unwrap_or(1),
        );
    }
    if matches!(first, DtoValue::Map(_)) {
        return Ok(1);
    }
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
            keys.iter()
                .find_map(|k| m.get(*k).and_then(DtoValue::as_u32))
                .unwrap_or(def)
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
            free_ts: m
                .get("free_ts")
                .or_else(|| m.get("get_free_time"))
                .and_then(DtoValue::as_u64)
                .unwrap_or(0),
            score: u32_any(&["score", "luck_num", "lucky_num", "point"], 0),
            aux_u32: u32_any(
                &["aux_u32", "gold_num_today", "idx_to_pity", "gold_num"],
                def_aux,
            ),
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
    pub(super) rng: Rng64,
    pub(super) states: BTreeMap<(u64, u8), SecondaryRaffleState>,
}

impl ParameterizedSecondaryEngine {
    fn new(seed: u64, salt: u64) -> Self {
        Self {
            rng: Rng64::new(seed ^ salt),
            states: BTreeMap::new(),
        }
    }

    pub(super) fn entry_mut(
        &mut self,
        uid: u64,
        sub: u8,
        def_free: u32,
        def_aux: u32,
    ) -> &mut SecondaryRaffleState {
        self.states
            .entry((uid, sub))
            .or_insert_with(|| SecondaryRaffleState {
                free_val: def_free,
                aux_u32: def_aux,
                ..Default::default()
            })
    }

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
            if st.count >= cap {
                return Err("box_round_limit_reached");
            }
        }
        if st.score < req_score {
            return Err(score_err);
        }
        if !st.claimed_boxes.insert(box_key) {
            return Err("box_already_claimed");
        }
        if let Some((clen, csub, inc_round)) = cycle_len {
            if st.claimed_boxes.len() >= clen {
                st.score = st.score.saturating_sub(csub);
                if inc_round {
                    st.count += 1;
                }
                st.claimed_boxes.clear();
            }
        }
        let new_score = st.score;
        let pushes = grant_rewards_to_player(player, rewards, now_ts)?;
        self.states.insert((uid, sub), st);
        Ok((
            if return_score {
                DtoValue::from(new_score)
            } else {
                DtoValue::from("ok")
            },
            pushes,
        ))
    }

    fn draw_festival(
        &mut self,
        sub: u8,
        player: &mut PlayerState,
        count: u32,
        token_tid: u32,
        seal_mode: Option<bool>,
        err_code: &'static str,
        score_mult: u32,
        now_ts: u64,
        mut roll_fn: impl FnMut(&mut Rng64, u32) -> (u32, u32),
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let seal_tid = TavernRaffleEngine::TOKEN_RECRUIT_SEAL;
        let (consume_tid, consume_qty) = match seal_mode {
            Some(true) => {
                if player.bag.count_by_tid(seal_tid) < 300 * count {
                    return Err(err_code);
                }
                (seal_tid, 300 * count)
            }
            Some(false) => {
                if player.bag.count_by_tid(token_tid) < count {
                    return Err(err_code);
                }
                (token_tid, count)
            }
            None if player.bag.count_by_tid(token_tid) >= count => (token_tid, count),
            None if player.bag.count_by_tid(seal_tid) >= count * 300 => (seal_tid, count * 300),
            None => return Err(err_code),
        };
        let mut st = self.entry_mut(player.uid, sub, 0, 0).clone();
        st.score = st.score.saturating_add(count * score_mult);
        let mut rolled = Vec::with_capacity(count as usize);
        for i in 0..count {
            rolled.push(roll_fn(&mut self.rng, i));
        }
        if !player
            .bag
            .can_fit_items_after_consuming(Some((consume_tid, consume_qty)), rolled.iter().copied())
        {
            return Err("bag_full");
        }
        let mut bag_deltas = player.bag.consume_item(consume_tid, consume_qty)?;
        let mut drops = Vec::with_capacity(count as usize);
        for (tid, qty) in rolled {
            bag_deltas.extend(player.bag.add_item(tid, qty, now_ts)?);
            drops.push(item_drop_dto(tid, qty));
        }
        self.states.insert((player.uid, sub), st);
        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) {
            pushes.push(bp);
        }
        Ok((DtoValue::Array(drops), pushes))
    }

    fn export_sub(&self, uid: u64, sub: u8) -> Option<DtoValue> {
        self.states
            .get(&(uid, sub))
            .map(SecondaryRaffleState::to_dto)
    }

    fn import_sub(
        &mut self,
        uid: u64,
        sub: u8,
        m: &BTreeMap<String, DtoValue>,
        def_free: u32,
        def_aux: u32,
    ) {
        self.states.insert(
            (uid, sub),
            SecondaryRaffleState::from_dto(m, def_free, def_aux),
        );
    }
}

const GODARM_ORANGE_ITEMS: &[u32] = &[
    500401, 500402, 500403, 500404, 500405, 500406, 500407, 500408,
];
const GODARM_PURPLE_ITEMS: &[u32] = &[500301, 500302, 500304, 500305, 500306, 500307, 500308];
const GODARM_CHOICE_FRAGS: &[u32] = &[
    3_500_401, 3_500_402, 3_500_403, 3_500_404, 3_500_405, 3_500_406, 3_500_407, 3_500_408,
];

pub type PlayerGodArmRaffleState = SecondaryRaffleState;
pub type PlayerHeroLegendRaffleState = SecondaryRaffleState;
pub type PlayerFestivalRaffleState = SecondaryRaffleState;
pub type PlayerLimitArmState = SecondaryRaffleState;

#[derive(Debug, Clone)]
pub struct GodArmRaffleEngine(pub(super) ParameterizedSecondaryEngine);

impl GodArmRaffleEngine {
    pub const TOKEN_GODARM: u32 = 19009;
    pub fn new(seed: u64) -> Self {
        Self(ParameterizedSecondaryEngine::new(seed, 0xA11C_E551))
    }

    fn sync(&mut self, uid: u64, now_ts: u64) -> &mut SecondaryRaffleState {
        let st = self.0.entry_mut(uid, 0, 0, 0);
        let day = gserver_player::utc7_day_index(now_ts);
        if st.day_bucket == 0 {
            (st.day_bucket, st.free_ts) = (day, now_ts);
        } else if day > st.day_bucket {
            (st.day_bucket, st.free_val, st.free_ts, st.aux_u32) = (day, 0, 0, 0);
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
            (
                "godarm_first_muti_raffle",
                DtoValue::from(u32::from(st.flag)),
            ),
            ("va_godarm_luck_hero", dto_u32_set(&st.claimed_boxes)),
        ])
    }

    pub fn draw(
        &mut self,
        player: &mut PlayerState,
        is_multi: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let (count, gold_cost): (u32, i64) = if is_multi { (5, 1_400) } else { (1, 300) };
        let mut st = self.sync(player.uid, now_ts).clone();
        enum GodArmPay {
            Free,
            Token(u32),
            Gold(i64),
        }
        let pay = if !is_multi && st.free_val == 0 {
            (st.free_val, st.free_ts) = (1, now_ts);
            GodArmPay::Free
        } else if player.bag.count_by_tid(Self::TOKEN_GODARM) >= count {
            GodArmPay::Token(count)
        } else {
            if st.aux_u32 + count > vip_secondary_recruit_cap(player.vip) {
                return Err("exceed_vip_godarm_limit");
            }
            if player.gold < gold_cost {
                return Err("not_enough_gold");
            }
            st.aux_u32 += count;
            if is_multi {
                st.flag = true;
            }
            GodArmPay::Gold(gold_cost)
        };

        let (mut rolled, mut reward_dtos, mut last_boom, mut boom_count) = (
            Vec::with_capacity(count as usize),
            Vec::with_capacity(count as usize),
            1u32,
            0u32,
        );
        for _ in 0..count {
            st.count += 1;
            let force_high = (st.count + 1).is_multiple_of(5) || st.count.is_multiple_of(5);
            let (gain, mult) = TavernRaffleEngine::roll_luck(&mut self.0.rng, 8_500, 9_500);
            st.score = (st.score + gain).min(1_500);
            last_boom = mult;
            if mult > 1 {
                boom_count += 1;
            }
            let (tid, qty) = if force_high {
                (self.0.rng.pick(GODARM_ORANGE_ITEMS), 1)
            } else if self.0.rng.gen_below(100) < 40 {
                (self.0.rng.pick(GODARM_PURPLE_ITEMS), 1)
            } else {
                (self.0.rng.pick(GODARM_CHOICE_FRAGS), 5)
            };
            rolled.push((tid, qty));
            reward_dtos.push(item_drop_dto(tid, qty));
        }

        let consume_opt = match pay {
            GodArmPay::Token(q) => Some((Self::TOKEN_GODARM, q)),
            _ => None,
        };
        if !player
            .bag
            .can_fit_items_after_consuming(consume_opt, rolled.iter().copied())
        {
            return Err("bag_full");
        }

        let (mut bag_deltas, mut spent_gold) = (Vec::new(), false);
        match pay {
            GodArmPay::Free => {}
            GodArmPay::Token(q) => {
                bag_deltas.extend(player.bag.consume_item(Self::TOKEN_GODARM, q)?)
            }
            GodArmPay::Gold(g) => {
                player.gold -= g;
                spent_gold = true;
            }
        }
        player.copper =
            (player.copper + if is_multi { 10_000 } else { 2_000 }).min(PlayerState::COPPER_CAP);
        for (tid, qty) in rolled {
            bag_deltas.extend(player.bag.add_item(tid, qty, now_ts)?);
        }

        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) {
            pushes.push(bp);
        }
        let mut ufields = vec![("copper", DtoValue::from(player.copper))];
        if spent_gold {
            ufields.push(("gold", DtoValue::from(player.gold)));
        }
        pushes.push(PlayerState::build_user_update_push(ufields, now_ts));

        let cur_luck = st.score;
        self.0.states.insert((player.uid, 0), st);
        let boom_kv = if is_multi {
            ("luck_boom_num", DtoValue::from(boom_count))
        } else {
            ("luck_boom", DtoValue::from(last_boom))
        };
        Ok((
            DtoValue::map([
                ("reward", DtoValue::Array(reward_dtos)),
                ("godarm_luck_num", DtoValue::from(cur_luck)),
                boom_kv,
            ]),
            pushes,
        ))
    }

    pub fn receive_luck_gift(
        &mut self,
        player: &mut PlayerState,
        luck_score: u32,
        choice_idx: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let req = match luck_score {
            500 | 1000 | 1500 => luck_score,
            1..=3 => luck_score * 500,
            _ => return Err("invalid_godarm_luck_score"),
        };
        let &frag_tid = GODARM_CHOICE_FRAGS
            .get(choice_idx as usize)
            .ok_or("invalid_godarm_choice")?;
        let _ = self.sync(player.uid, now_ts);
        self.0.claim_box(
            player.uid,
            0,
            0,
            0,
            player,
            req,
            req,
            "luck_not_enough",
            Some((3, 1_500, false)),
            None,
            &[RewardEntry::Item {
                tid: frag_tid,
                qty: if req == 1500 { 40 } else { 30 },
            }],
            true,
            now_ts,
        )
    }
}

#[derive(Debug, Clone)]
pub struct HeroLegendRaffleEngine(pub(super) ParameterizedSecondaryEngine);

impl HeroLegendRaffleEngine {
    pub fn new(seed: u64) -> Self {
        Self(ParameterizedSecondaryEngine::new(seed, 0xB22D_F662))
    }

    fn sync(&mut self, uid: u64, now_ts: u64) -> &mut SecondaryRaffleState {
        let st = self.0.entry_mut(uid, 0, 1, 9);
        let day = gserver_player::utc7_day_index(now_ts);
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

    pub fn buy_token(
        &mut self,
        player: &mut PlayerState,
        num: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if num == 0 || num > 100_000 {
            return Err("invalid_buy_num");
        }
        let cost = i64::from(num);
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        player.gold -= cost;
        player.legend_book_coin = player.legend_book_coin.saturating_add(u64::from(num));
        let p = PlayerState::build_user_update_push(
            [
                ("gold", DtoValue::from(player.gold)),
                ("legend_book_coin", DtoValue::from(player.legend_book_coin)),
            ],
            now_ts,
        );
        Ok((DtoValue::from("ok"), vec![p]))
    }

    pub fn raffle(
        &mut self,
        player: &mut PlayerState,
        times: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if times != 1 && times != 5 {
            return Err("invalid_herolegend_times");
        }
        let all_cost: u64 = if times == 1 { 400 } else { 1_888 };
        let mut st = self.sync(player.uid, now_ts).clone();
        let currency_spend = if times == 1 && st.free_val > 0 {
            st.free_val -= 1;
            None
        } else {
            if st.count + times > vip_secondary_recruit_cap(player.vip) {
                return Err("exceed_vip_herolegend_limit");
            }
            let coin_part = player.legend_book_coin.min(all_cost);
            let shortfall = (all_cost - coin_part) as i64;
            if player.gold < shortfall {
                return Err("not_enough_gold_or_legend_coin");
            }
            st.count += times;
            Some((coin_part, shortfall))
        };

        let (mut rolled_tids, mut reward_dtos, mut max_boom) = (
            Vec::with_capacity(times as usize),
            Vec::with_capacity(times as usize),
            1u32,
        );
        for _ in 0..times {
            let (gain, mult) = TavernRaffleEngine::roll_luck(&mut self.0.rng, 8_500, 9_500);
            st.score = (st.score + gain).min(1_500);
            max_boom = max_boom.max(mult);
            let force_high = st.aux_u32 == 0;
            st.aux_u32 = if force_high { 9 } else { st.aux_u32 - 1 };
            let tid = if force_high {
                if self.0.rng.gen_below(100) < 25 {
                    703_001 + self.0.rng.gen_below(8)
                } else {
                    702_001 + self.0.rng.gen_below(61)
                }
            } else {
                701_001 + self.0.rng.gen_below(24)
            };
            rolled_tids.push(tid);
            reward_dtos.push(item_drop_dto(tid, 1));
        }

        if !player
            .bag
            .can_fit_items(rolled_tids.iter().map(|&tid| (tid, 1)))
        {
            return Err("bag_full");
        }

        let spent_currency = if let Some((coin_part, shortfall)) = currency_spend {
            player.legend_book_coin -= coin_part;
            player.gold -= shortfall;
            true
        } else {
            false
        };
        player.copper =
            (player.copper + if times == 1 { 10_000 } else { 50_000 }).min(PlayerState::COPPER_CAP);
        let mut bag_deltas = Vec::new();
        for tid in rolled_tids {
            bag_deltas.extend(player.bag.add_item(tid, 1, now_ts)?);
        }

        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) {
            pushes.push(bp);
        }
        let mut ufields = vec![("copper", DtoValue::from(player.copper))];
        if spent_currency {
            ufields.push(("gold", DtoValue::from(player.gold)));
            ufields.push(("legend_book_coin", DtoValue::from(player.legend_book_coin)));
        }
        pushes.push(PlayerState::build_user_update_push(ufields, now_ts));

        let lucky_num = st.score;
        self.0.states.insert((player.uid, 0), st);
        Ok((
            DtoValue::map([
                ("reward", DtoValue::Array(reward_dtos)),
                ("lucky_num", DtoValue::from(lucky_num)),
                ("boom", DtoValue::from(max_boom)),
            ]),
            pushes,
        ))
    }

    pub fn receive_reward(
        &mut self,
        player: &mut PlayerState,
        reward_id: u32,
        choose_idx: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let (req_luck, tid) = match reward_id {
            1 | 2 if choose_idx < 61 => (reward_id * 500, 702_001 + choose_idx),
            3 if choose_idx < 8 => (1_500, 703_001 + choose_idx),
            1..=3 => return Err("invalid_herolegend_choice"),
            _ => return Err("invalid_herolegend_box"),
        };
        let _ = self.sync(player.uid, now_ts);
        self.0.claim_box(
            player.uid,
            0,
            1,
            9,
            player,
            reward_id,
            req_luck,
            "luck_not_enough",
            Some((3, 1_500, false)),
            None,
            &[RewardEntry::Item { tid, qty: 1 }],
            false,
            now_ts,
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
    pub(super) inner: ParameterizedSecondaryEngine,
    pay_trackers: BTreeMap<(u64, u8), RecruitPayTracker>,
}

impl ActivityRecruitEngine {
    pub const TOKEN_FAMOUS: u32 = 19074;
    pub const TOKEN_SOUL_STONE: u32 = 19144;
    pub const TOKEN_TOP_ANIMAL: u32 = 19207;

    pub(super) const SUB_SOUL: u8 = 0;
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
        let tr = self
            .pay_trackers
            .entry((uid, Self::SUB_ANIMAL))
            .or_default();
        *tr.va_buy.entry(index.max(1)).or_insert(0) += 1;
        tr.recharge_num = tr.recharge_num.saturating_add(add_nb);
    }

    fn info_dto(&mut self, uid: u64, sub: u8, include_rounds: bool) -> DtoValue {
        let tr_snap = self
            .pay_trackers
            .get(&(uid, sub))
            .cloned()
            .unwrap_or_default();
        let st = self.inner.entry_mut(uid, sub, 0, 0);
        let va_box: BTreeMap<String, DtoValue> = st
            .claimed_boxes
            .iter()
            .map(|b| (b.to_string(), DtoValue::from(true)))
            .collect();
        let (thresholds, reward_tid, hero_ids, hero_names, luck_top): (
            &[u32],
            u32,
            &[u32],
            &str,
            u32,
        ) = match sub {
            Self::SUB_FAMOUS => (
                &[30, 60, 120, 200],
                50_101,
                &[904, 901],
                "Bàng Đức,Lữ Linh Khởi",
                200,
            ),
            Self::SUB_ANIMAL => (
                &[50, 100, 200, 300, 400],
                5_500_001,
                &[5_400_001, 5_400_002],
                "Côn Bằng,Chúc Long",
                400,
            ),
            _ => (
                &[50, 100, 200, 300, 400],
                39_238,
                &[4_600_101, 4_600_102, 4_600_103, 4_600_104],
                "Hồn Thạch",
                400,
            ),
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
                            DtoValue::from(4u32),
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
            (
                "todayRechargeNum".into(),
                DtoValue::from(tr_snap.recharge_num),
            ),
            ("totalActivePoint".into(), DtoValue::from(100u32)),
            ("todayActivePoint".into(), DtoValue::from(100u32)),
            (
                "taskRewardStatus".into(),
                DtoValue::Map(
                    st.claimed_tasks
                        .iter()
                        .map(|t| (t.to_string(), DtoValue::from(true)))
                        .collect(),
                ),
            ),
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

    pub fn soul_stone_get_info(&mut self, uid: u64) -> DtoValue {
        self.info_dto(uid, Self::SUB_SOUL, true)
    }
    pub fn famous_get_info(&mut self, uid: u64) -> DtoValue {
        self.info_dto(uid, Self::SUB_FAMOUS, false)
    }
    pub fn top_animal_get_info(&mut self, uid: u64) -> DtoValue {
        self.info_dto(uid, Self::SUB_ANIMAL, true)
    }

    pub fn soul_stone_raffle(
        &mut self,
        player: &mut PlayerState,
        _pos: u32,
        is_ten: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        const WHOLE: &[u32] = &[4_600_101, 4_600_102, 4_600_103, 4_600_104];
        const FRAGS: &[u32] = &[4_700_110, 4_700_111, 4_700_112, 4_700_113, 4_700_401];
        self.inner.draw_festival(
            Self::SUB_SOUL,
            player,
            if is_ten { 10 } else { 1 },
            Self::TOKEN_SOUL_STONE,
            None,
            "not_enough_soul_stone_tokens",
            10,
            now_ts,
            |rng, i| {
                if (is_ten && i == 9) || rng.gen_below(100) < 15 {
                    (rng.pick(WHOLE), 1)
                } else {
                    (rng.pick(FRAGS), 5)
                }
            },
        )
    }

    pub fn famous_raffle(
        &mut self,
        player: &mut PlayerState,
        pos: u32,
        use_type: u32,
        is_ten: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let featured = RED_HERO_FRAGS[(pos.saturating_sub(1) as usize) % RED_HERO_FRAGS.len()];
        let err = if use_type == 0 {
            "not_enough_recruit_seal"
        } else {
            "not_enough_famous_tokens"
        };
        self.inner.draw_festival(
            Self::SUB_FAMOUS,
            player,
            if is_ten { 10 } else { 1 },
            Self::TOKEN_FAMOUS,
            Some(use_type == 0),
            err,
            10,
            now_ts,
            |rng, _| {
                if rng.gen_below(100) < 45 {
                    (featured, 5)
                } else {
                    (rng.pick(ORANGE_HERO_FRAGS), 5)
                }
            },
        )
    }

    pub fn top_animal_raffle(
        &mut self,
        player: &mut PlayerState,
        pos: u32,
        is_ten: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let idx = pos.saturating_sub(1) % 2;
        self.inner.draw_festival(
            Self::SUB_ANIMAL,
            player,
            if is_ten { 10 } else { 1 },
            Self::TOKEN_TOP_ANIMAL,
            None,
            "not_enough_top_animal_tokens",
            10,
            now_ts,
            |rng, i| {
                if (is_ten && i == 9) || rng.gen_below(100) < 10 {
                    (5_400_001 + idx, 1)
                } else {
                    (5_500_001 + idx, 5)
                }
            },
        )
    }

    pub fn soul_stone_open_box(
        &mut self,
        player: &mut PlayerState,
        box_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let &req = [50u32, 100, 200, 300, 400]
            .get(box_id.wrapping_sub(1) as usize)
            .ok_or("invalid_box_id")?;
        let (etid, eqty) = match box_id {
            1..=4 => (39238, 10 << (box_id - 1)),
            _ => (20080, 80),
        };
        self.inner.claim_box(
            player.uid,
            Self::SUB_SOUL,
            0,
            0,
            player,
            box_id,
            req,
            "score_not_enough",
            Some((5, 400, true)),
            Some(4),
            &[
                RewardEntry::Item {
                    tid: Self::TOKEN_SOUL_STONE,
                    qty: 10,
                },
                RewardEntry::Item {
                    tid: etid,
                    qty: eqty,
                },
            ],
            false,
            now_ts,
        )
    }

    pub fn famous_open_box(
        &mut self,
        player: &mut PlayerState,
        box_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let &req = [30u32, 60, 120, 200]
            .get(box_id.wrapping_sub(1) as usize)
            .ok_or("invalid_box_id")?;
        let frag_tid = RED_HERO_FRAGS[(box_id as usize) % RED_HERO_FRAGS.len()];
        self.inner.claim_box(
            player.uid,
            Self::SUB_FAMOUS,
            0,
            0,
            player,
            box_id,
            req,
            "score_not_enough",
            None,
            None,
            &[RewardEntry::Item {
                tid: frag_tid,
                qty: box_id * 10,
            }],
            false,
            now_ts,
        )
    }

    pub fn top_animal_open_box(
        &mut self,
        player: &mut PlayerState,
        box_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let &req = [50u32, 100, 200, 300, 400]
            .get(box_id.wrapping_sub(1) as usize)
            .ok_or("invalid_box_id")?;
        self.inner.claim_box(
            player.uid,
            Self::SUB_ANIMAL,
            0,
            0,
            player,
            box_id,
            req,
            "score_not_enough",
            Some((5, 400, true)),
            None,
            &[
                RewardEntry::Item {
                    tid: Self::TOKEN_TOP_ANIMAL,
                    qty: 5,
                },
                RewardEntry::Item {
                    tid: 5_500_001,
                    qty: box_id * 5,
                },
            ],
            false,
            now_ts,
        )
    }

    pub fn claim_task_reward(
        &mut self,
        player: &mut PlayerState,
        token_tid: u32,
        task_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let sub = match token_tid {
            Self::TOKEN_SOUL_STONE => Self::SUB_SOUL,
            Self::TOKEN_TOP_ANIMAL => Self::SUB_ANIMAL,
            _ => Self::SUB_FAMOUS,
        };
        if !(1..=20).contains(&task_id) {
            return Err("invalid_task_id");
        }
        let mut st = self.inner.entry_mut(player.uid, sub, 0, 0).clone();
        if !st.claimed_tasks.insert(task_id) {
            return Err("task_already_claimed");
        }
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Item {
                tid: token_tid,
                qty: 2,
            }],
            now_ts,
        )?;
        self.inner.states.insert((player.uid, sub), st);
        Ok((
            DtoValue::array([DtoValue::array([
                DtoValue::from(4u32),
                DtoValue::from(token_tid),
                DtoValue::from(2u32),
            ])]),
            pushes,
        ))
    }
}

#[derive(Debug, Clone)]
pub struct LimitArmRaffleEngine(pub(super) ParameterizedSecondaryEngine);

impl LimitArmRaffleEngine {
    pub fn new(seed: u64) -> Self {
        Self(ParameterizedSecondaryEngine::new(seed, 0xD44F_1884))
    }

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

    pub fn raffle(
        &mut self,
        player: &mut PlayerState,
        num: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if num != 1 && num != 10 {
            return Err("invalid_arm_raffle_num");
        }
        let cost: i64 = if num == 1 { 280 } else { 2_680 };
        if player.gold < cost {
            return Err("not_enough_gold");
        }
        let mut st = self.0.entry_mut(player.uid, 0, 0, 0).clone();
        st.count += num;
        st.score += num * 10;

        const ARM_FRAGS: &[u32] = &[3_145_001, 3_145_002, 3_145_003, 3_145_004];
        let mut rolled_tids = Vec::with_capacity(num as usize);
        for _ in 0..num {
            rolled_tids.push(self.0.rng.pick(ARM_FRAGS));
        }
        if !player
            .bag
            .can_fit_items(rolled_tids.iter().map(|&tid| (tid, 2)))
        {
            return Err("bag_full");
        }

        player.gold -= cost;
        let (mut item_map, mut bag_deltas) = (BTreeMap::new(), Vec::new());
        for tid in rolled_tids {
            bag_deltas.extend(player.bag.add_item(tid, 2, now_ts)?);
            let prev = item_map
                .get(&tid.to_string())
                .and_then(DtoValue::as_u32)
                .unwrap_or(0);
            item_map.insert(tid.to_string(), DtoValue::from(prev + 2));
        }
        self.0.states.insert((player.uid, 0), st);
        let mut pushes = Vec::new();
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) {
            pushes.push(bp);
        }
        pushes.push(PlayerState::build_user_update_push(
            [("gold", DtoValue::from(player.gold))],
            now_ts,
        ));
        Ok((
            DtoValue::map([
                ("myRank", DtoValue::from(1u32)),
                ("rank", DtoValue::Array(Vec::new())),
                ("drop", DtoValue::map([("item", DtoValue::Map(item_map))])),
            ]),
            pushes,
        ))
    }

    pub fn get_box_reward(
        &mut self,
        player: &mut PlayerState,
        box_idx_0based: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let &req = [50u32, 150, 300, 600]
            .get(box_idx_0based as usize)
            .ok_or("invalid_arm_box")?;
        self.0.claim_box(
            player.uid,
            0,
            0,
            0,
            player,
            box_idx_0based,
            req,
            "point_not_enough",
            None,
            None,
            &[RewardEntry::Item {
                tid: 3_145_001,
                qty: 5 * (box_idx_0based + 1),
            }],
            false,
            now_ts,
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
            (
                "soul_stone",
                self.festival
                    .inner
                    .export_sub(uid, ActivityRecruitEngine::SUB_SOUL),
            ),
            (
                "famous_hero",
                self.festival
                    .inner
                    .export_sub(uid, ActivityRecruitEngine::SUB_FAMOUS),
            ),
            (
                "top_animal",
                self.festival
                    .inner
                    .export_sub(uid, ActivityRecruitEngine::SUB_ANIMAL),
            ),
            ("limit_arm", self.limit_arm.0.export_sub(uid, 0)),
        ] {
            if let Some(dto) = v {
                root.insert(k.into(), dto);
            }
        }
        let mut pt_map = BTreeMap::new();
        for sub in [
            ActivityRecruitEngine::SUB_SOUL,
            ActivityRecruitEngine::SUB_FAMOUS,
            ActivityRecruitEngine::SUB_ANIMAL,
        ] {
            if let Some(tr) = self.festival.pay_trackers.get(&(uid, sub)) {
                if tr.recharge_num > 0 || !tr.va_buy.is_empty() {
                    let vb: BTreeMap<String, DtoValue> = tr
                        .va_buy
                        .iter()
                        .map(|(k, v)| (k.to_string(), DtoValue::from(*v)))
                        .collect();
                    pt_map.insert(
                        sub.to_string(),
                        DtoValue::map([
                            ("recharge_num", DtoValue::from(tr.recharge_num)),
                            ("va_buy", DtoValue::Map(vb)),
                        ]),
                    );
                }
            }
        }
        if !pt_map.is_empty() {
            root.insert("pay_trackers".into(), DtoValue::Map(pt_map));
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
        if let Some(m) = root.get("godarm").and_then(DtoValue::as_map) {
            self.godarm.0.import_sub(uid, 0, m, 0, 0);
        }
        if let Some(m) = root.get("hero_legend").and_then(DtoValue::as_map) {
            self.hero_legend.0.import_sub(uid, 0, m, 1, 9);
        }
        if let Some(m) = root.get("soul_stone").and_then(DtoValue::as_map) {
            self.festival
                .inner
                .import_sub(uid, ActivityRecruitEngine::SUB_SOUL, m, 0, 0);
        }
        if let Some(m) = root.get("famous_hero").and_then(DtoValue::as_map) {
            self.festival
                .inner
                .import_sub(uid, ActivityRecruitEngine::SUB_FAMOUS, m, 0, 0);
        }
        if let Some(m) = root.get("top_animal").and_then(DtoValue::as_map) {
            self.festival
                .inner
                .import_sub(uid, ActivityRecruitEngine::SUB_ANIMAL, m, 0, 0);
        }
        if let Some(m) = root.get("limit_arm").and_then(DtoValue::as_map) {
            self.limit_arm.0.import_sub(uid, 0, m, 0, 0);
        }
        if let Some(pm) = root.get("pay_trackers").and_then(DtoValue::as_map) {
            for (k, v) in pm {
                if let (Ok(sub), Some(sm)) = (k.parse::<u8>(), v.as_map()) {
                    let recharge_num = sm
                        .get("recharge_num")
                        .and_then(DtoValue::as_u64)
                        .unwrap_or(0);
                    let va_buy = sm
                        .get("va_buy")
                        .and_then(DtoValue::as_map)
                        .map(|vm| {
                            vm.iter()
                                .filter_map(|(bk, bv)| {
                                    Some((bk.parse::<u32>().ok()?, bv.as_u32()?))
                                })
                                .collect()
                        })
                        .unwrap_or_default();
                    self.festival.pay_trackers.insert(
                        (uid, sub),
                        RecruitPayTracker {
                            va_buy,
                            recharge_num,
                        },
                    );
                }
            }
        }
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
            first
                .is_ascii_uppercase()
                .then(|| format!("{}{}", first.to_ascii_lowercase(), c.as_str()))
        });
        let m = norm.as_deref().unwrap_or(method);
        let pos_u32 = |i: usize, def: u32, err: &'static str| {
            crate::engine::parse_optional_positive_dto_u32(args.get(i), err)
                .map(|o| o.unwrap_or(def))
        };
        let nonneg_u32 = |i: usize, def: u32, err: &'static str| {
            crate::engine::parse_optional_nonneg_dto_u32(args.get(i), err).map(|o| o.unwrap_or(def))
        };

        let mut run = || -> Result<Option<(DtoValue, Vec<PushPacket>)>, &'static str> {
            Ok(Some(match m {
                "godarmRaffle.getInfo" => (self.godarm.get_info(player.uid, now_ts), Vec::new()),
                "godarmRaffle.singleRaffle" => self.godarm.draw(player, false, now_ts)?,
                "godarmRaffle.multiRaffle" => self.godarm.draw(player, true, now_ts)?,
                "godarmRaffle.receiveLuckHeroGift" => self.godarm.receive_luck_gift(
                    player,
                    pos_u32(0, 500, "invalid_godarm_luck_score")?,
                    nonneg_u32(1, 0, "invalid_godarm_choice")?,
                    now_ts,
                )?,
                "heroLegendRaffle.getInfo" => {
                    (self.hero_legend.get_info(player.uid, now_ts), Vec::new())
                }
                "heroLegendRaffle.buyToken" => {
                    self.hero_legend
                        .buy_token(player, pos_u32(0, 1, "invalid_buy_num")?, now_ts)?
                }
                "heroLegendRaffle.raffle" => {
                    self.hero_legend
                        .raffle(player, pos_u32(0, 1, "invalid_raffle_num")?, now_ts)?
                }
                "heroLegendRaffle.receiveReward" => self.hero_legend.receive_reward(
                    player,
                    pos_u32(0, 1, "invalid_herolegend_box")?,
                    nonneg_u32(1, 0, "invalid_herolegend_choice")?,
                    now_ts,
                )?,
                "activitySoulStoneRecruit.getInfo" => {
                    (self.festival.soul_stone_get_info(player.uid), Vec::new())
                }
                "activitySoulStoneRecruit.raffle" => self.festival.soul_stone_raffle(
                    player,
                    pos_u32(0, 1, "invalid_raffle_pos")?,
                    args.get(1).and_then(DtoValue::as_bool).unwrap_or(false),
                    now_ts,
                )?,
                "activitySoulStoneRecruit.openBox" => self.festival.soul_stone_open_box(
                    player,
                    parse_optional_box_id_arg(args)?,
                    now_ts,
                )?,
                "activitySoulStoneRecruit.getTaskReward" => self.festival.claim_task_reward(
                    player,
                    ActivityRecruitEngine::TOKEN_SOUL_STONE,
                    pos_u32(0, 1, "invalid_task_id")?,
                    now_ts,
                )?,
                "activityFamousRaffle.getInfo" => {
                    (self.festival.famous_get_info(player.uid), Vec::new())
                }
                "activityFamousRaffle.raffle" => self.festival.famous_raffle(
                    player,
                    pos_u32(0, 1, "invalid_raffle_pos")?,
                    nonneg_u32(1, 1, "invalid_use_type")?,
                    args.get(2).and_then(DtoValue::as_bool).unwrap_or(false),
                    now_ts,
                )?,
                "activityFamousRaffle.openBox" => self.festival.famous_open_box(
                    player,
                    parse_optional_box_id_arg(args)?,
                    now_ts,
                )?,
                "activityFamousRaffle.getTaskReward" => self.festival.claim_task_reward(
                    player,
                    ActivityRecruitEngine::TOKEN_FAMOUS,
                    pos_u32(0, 1, "invalid_task_id")?,
                    now_ts,
                )?,
                "activityTopAnimalRecruit.getInfo" => {
                    (self.festival.top_animal_get_info(player.uid), Vec::new())
                }
                "activityTopAnimalRecruit.raffle" => self.festival.top_animal_raffle(
                    player,
                    pos_u32(0, 1, "invalid_raffle_pos")?,
                    args.get(1).and_then(DtoValue::as_bool).unwrap_or(false),
                    now_ts,
                )?,
                "activityTopAnimalRecruit.openBox" => self.festival.top_animal_open_box(
                    player,
                    parse_optional_box_id_arg(args)?,
                    now_ts,
                )?,
                "activityTopAnimalRecruit.getTaskReward" => self.festival.claim_task_reward(
                    player,
                    ActivityRecruitEngine::TOKEN_TOP_ANIMAL,
                    pos_u32(0, 1, "invalid_task_id")?,
                    now_ts,
                )?,
                "raffleArm.getInfo" => (self.limit_arm.get_info(player.uid), Vec::new()),
                "raffleArm.raffle" => self.limit_arm.raffle(
                    player,
                    pos_u32(0, 1, "invalid_arm_raffle_num")?,
                    now_ts,
                )?,
                "raffleArm.getBoxReward" => self.limit_arm.get_box_reward(
                    player,
                    nonneg_u32(0, 0, "invalid_arm_box")?,
                    now_ts,
                )?,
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
