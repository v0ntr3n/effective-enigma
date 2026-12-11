use std::collections::{BTreeMap, BTreeSet};

use super::*;
use crate::festival_rewards::lookup_daily_task_exp_per_level as task_exp_lv;
use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::{BagCategory, BagDelta, BagState, PlayerState};
use crate::protocol::{DtoValue, PushPacket};

fn set_to_dto_vec(map: &BTreeMap<u64, BTreeSet<u32>>, uid: u64) -> Vec<DtoValue> {
    map.get(&uid)
        .map(|s| s.iter().copied().map(DtoValue::from).collect())
        .unwrap_or_default()
}

fn import_u32_set(
    m: &BTreeMap<String, DtoValue>,
    key: &str,
    uid: u64,
    dst: &mut BTreeMap<u64, BTreeSet<u32>>,
) {
    if let Some(arr) = m.get(key).and_then(DtoValue::as_array) {
        let set: BTreeSet<u32> = arr.iter().filter_map(DtoValue::as_u32).collect();
        if !set.is_empty() {
            dst.insert(uid, set);
        }
    }
}

#[derive(Debug, Clone, Default)]
pub struct SignAndOnlineService {
    pub(super) sign_days: BTreeMap<u64, u32>,
    pub(super) last_sign_day_bucket: BTreeMap<u64, u64>,
    pub(super) last_sign_timestamps: BTreeMap<u64, u64>,
    pub(super) last_sign_vip_claimed: BTreeMap<u64, bool>,
    pub(super) acc_sign_claimed: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) recharge_sign_claimed: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) super_checkin_days: BTreeMap<u64, BTreeMap<u32, u32>>,
    pub(super) super_checkin_acc: BTreeMap<u64, u32>,
    pub(super) claimed_online_tiers: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) claimed_open_online_tiers: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) online_day_bucket: BTreeMap<u64, u64>,
}

impl SignAndOnlineService {
    pub fn online_tier_spec(tier_id: u32) -> Option<(u64, RewardEntry)> {
        match tier_id {
            1 => Some((300, RewardEntry::Item { tid: 17002, qty: 5 })),
            2 => Some((600, RewardEntry::Copper(150_000))),
            3 => Some((600, RewardEntry::Item { tid: 17002, qty: 5 })),
            4 => Some((900, RewardEntry::Item { tid: 22202, qty: 2 })),
            5 => Some((1200, RewardEntry::Item { tid: 22102, qty: 2 })),
            _ => None,
        }
    }

    pub fn clear_player_state(&mut self, uid: u64) {
        self.sign_days.remove(&uid);
        self.last_sign_day_bucket.remove(&uid);
        self.last_sign_timestamps.remove(&uid);
        self.last_sign_vip_claimed.remove(&uid);
        self.acc_sign_claimed.remove(&uid);
        self.recharge_sign_claimed.remove(&uid);
        self.super_checkin_days.remove(&uid);
        self.super_checkin_acc.remove(&uid);
        self.claimed_online_tiers.remove(&uid);
        self.claimed_open_online_tiers.remove(&uid);
        self.online_day_bucket.remove(&uid);
    }

    pub fn get_sign_info(&self, uid: u64, now_ts: u64) -> DtoValue {
        self.get_sign_info_with_recharge(uid, 0, now_ts)
    }

    pub fn get_sign_info_with_recharge(&self, uid: u64, recharge_nb: u64, now_ts: u64) -> DtoValue {
        let signed_today =
            self.last_sign_day_bucket.get(&uid).copied() == Some(super::utc7_day_index(now_ts));
        let sign_num = self.sign_days.get(&uid).copied().unwrap_or(0);
        let last_sign_ts = self.last_sign_timestamps.get(&uid).copied().unwrap_or(0);
        let vip_multi_int = u32::from(
            self.last_sign_vip_claimed
                .get(&uid)
                .copied()
                .unwrap_or(false),
        );

        let mut va_recharge_sign = BTreeMap::new();
        for t in [8u32, 40, 100] {
            if recharge_nb >= u64::from(t) {
                va_recharge_sign.insert(t.to_string(), DtoValue::from(false));
            }
        }
        if let Some(claimed) = self.recharge_sign_claimed.get(&uid) {
            for &tier in claimed {
                va_recharge_sign.insert(tier.to_string(), DtoValue::from(true));
            }
        }
        DtoValue::map([
            ("uid", DtoValue::from(uid)),
            ("sign_num", DtoValue::from(sign_num)),
            ("month_sign_num", DtoValue::from(sign_num)),
            ("signed_today", DtoValue::from(signed_today)),
            ("level_sign", DtoValue::from(0u32)),
            ("level_recharge", DtoValue::from(1u32)),
            ("last_sign_vip_multi", DtoValue::from(vip_multi_int)),
            ("vip_multi", DtoValue::from(vip_multi_int)),
            ("rechargeRmb", DtoValue::from(0u32)),
            ("today_gold_all", DtoValue::from(0u32)),
            (
                "va_sign",
                DtoValue::Array((1..=sign_num).map(DtoValue::from).collect()),
            ),
            ("va_recharge_sign", DtoValue::Map(va_recharge_sign)),
            ("recharge_sign_num", DtoValue::from(0u32)),
            ("sign_time", DtoValue::from(last_sign_ts)),
            ("last_sign_time", DtoValue::from(last_sign_ts)),
            ("last_recharge_sign_time", DtoValue::from(0u64)),
            ("vip_sign_time", DtoValue::from(0u64)),
        ])
    }

    pub fn sign_today(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let day_bucket = super::utc7_day_index(now_ts);
        if self.last_sign_day_bucket.get(&player.uid).copied() == Some(day_bucket) {
            return Err("already_signed_today");
        }
        let cur_day = self.sign_days.get(&player.uid).copied().unwrap_or(0) + 1;
        let pushes = grant_rewards_to_player(
            player,
            &[
                RewardEntry::Gold(50 + i64::from(cur_day) * 10),
                RewardEntry::Copper(50_000),
            ],
            now_ts,
        )?;
        self.sign_days.insert(player.uid, cur_day);
        self.last_sign_day_bucket.insert(player.uid, day_bucket);
        self.last_sign_timestamps.insert(player.uid, now_ts);
        self.last_sign_vip_claimed.insert(player.uid, false);
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("sign_num", DtoValue::from(cur_day)),
                ("month_sign_num", DtoValue::from(cur_day)),
                ("last_sign_time", DtoValue::from(now_ts)),
                ("vip_multi", DtoValue::from(false)),
            ]),
            pushes,
        ))
    }

    pub fn gain_acc_sign_reward(
        &mut self,
        player: &mut PlayerState,
        req_days: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if req_days == 0 || self.sign_days.get(&player.uid).copied().unwrap_or(0) < req_days {
            return Err("sign_days_not_enough");
        }
        if self
            .acc_sign_claimed
            .get(&player.uid)
            .is_some_and(|set| set.contains(&req_days))
        {
            return Err("acc_reward_already_claimed");
        }
        let pushes = grant_rewards_to_player(
            player,
            &[
                RewardEntry::Gold(100),
                RewardEntry::Item { tid: 16012, qty: 1 },
            ],
            now_ts,
        )?;
        self.acc_sign_claimed
            .entry(player.uid)
            .or_default()
            .insert(req_days);
        Ok((DtoValue::map([("ret", DtoValue::from("ok"))]), pushes))
    }

    pub fn gain_vip_sign_reward(
        &mut self,
        player: &mut PlayerState,
        req_vip: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if self.last_sign_day_bucket.get(&player.uid).copied()
            != Some(super::utc7_day_index(now_ts))
        {
            return Err("not_signed_today");
        }
        if player.vip < req_vip.max(1) {
            return Err("vip_not_enough");
        }
        if self
            .last_sign_vip_claimed
            .get(&player.uid)
            .copied()
            .unwrap_or(false)
        {
            return Err("vip_bonus_already_claimed");
        }
        let cur_day = self.sign_days.get(&player.uid).copied().unwrap_or(1);
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Gold(50 + i64::from(cur_day) * 10)],
            now_ts,
        )?;
        self.last_sign_vip_claimed.insert(player.uid, true);
        Ok((DtoValue::map([("ret", DtoValue::from("ok"))]), pushes))
    }

    pub fn gain_recharge_sign_reward(
        &mut self,
        player: &mut PlayerState,
        charge_tier: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if charge_tier == 0 {
            return Err("invalid_charge_tier");
        }
        if self
            .recharge_sign_claimed
            .get(&player.uid)
            .is_some_and(|set| set.contains(&charge_tier))
        {
            return Err("already_claimed");
        }
        let pushes = grant_rewards_to_player(
            player,
            &[
                RewardEntry::Gold(100),
                RewardEntry::Item { tid: 22102, qty: 2 },
            ],
            now_ts,
        )?;
        self.recharge_sign_claimed
            .entry(player.uid)
            .or_default()
            .insert(charge_tier);
        Ok((DtoValue::map([("ret", DtoValue::from("ok"))]), pushes))
    }

    pub fn get_super_checkin_info(&self, uid: u64, now_ts: u64) -> DtoValue {
        let va_sign: BTreeMap<String, DtoValue> = self
            .super_checkin_days
            .get(&uid)
            .map(|days| {
                days.iter()
                    .map(|(&d, &st)| (d.to_string(), DtoValue::from(st)))
                    .collect()
            })
            .unwrap_or_default();
        DtoValue::map([
            (
                "cur_day",
                DtoValue::from(((super::utc7_day_index(now_ts) % 30) + 1) as u32),
            ),
            (
                "acc_num",
                DtoValue::from(self.super_checkin_acc.get(&uid).copied().unwrap_or(0)),
            ),
            ("va_sign", DtoValue::Map(va_sign)),
            ("va_reward", DtoValue::Array(Vec::new())),
        ])
    }

    pub fn super_checkin_sign(
        &mut self,
        player: &mut PlayerState,
        day: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if !(1..=30).contains(&day) {
            return Err("invalid_day");
        }
        if self
            .super_checkin_days
            .get(&player.uid)
            .is_some_and(|days| days.contains_key(&day))
        {
            return Err("already_checked_in");
        }
        let cur_day = ((super::utc7_day_index(now_ts) % 30) + 1) as u32;
        let prev_gold = player.gold;
        let mut pushes = Vec::with_capacity(3);
        let state = if day < cur_day {
            if player.gold < 20 {
                return Err("not_enough_gold");
            }
            player.gold -= 20;
            pushes.push(PlayerState::build_user_update_push(
                [("gold", DtoValue::from(player.gold))],
                now_ts,
            ));
            2u32
        } else {
            1u32
        };
        match grant_rewards_to_player(
            player,
            &[RewardEntry::Gold(50), RewardEntry::Copper(30_000)],
            now_ts,
        ) {
            Ok(reward_pushes) => pushes.extend(reward_pushes),
            Err(e) => {
                player.gold = prev_gold;
                return Err(e);
            }
        }
        self.super_checkin_days
            .entry(player.uid)
            .or_default()
            .insert(day, state);
        Ok((DtoValue::map([("ret", DtoValue::from("ok"))]), pushes))
    }

    pub fn super_checkin_fetch_reward(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let signed_total = (self
            .super_checkin_days
            .get(&player.uid)
            .map_or(0, BTreeMap::len) as u32)
            .max(self.sign_days.get(&player.uid).copied().unwrap_or(0));
        let acc_claimed = self
            .super_checkin_acc
            .get(&player.uid)
            .copied()
            .unwrap_or(0);
        if acc_claimed >= signed_total {
            return Err("not_enough_sign_days");
        }
        let pushes = grant_rewards_to_player(
            player,
            &[
                RewardEntry::Gold(150),
                RewardEntry::Item { tid: 16012, qty: 1 },
            ],
            now_ts,
        )?;
        *self.super_checkin_acc.entry(player.uid).or_insert(0) += 1;
        Ok((DtoValue::map([("ret", DtoValue::from("ok"))]), pushes))
    }

    pub fn get_online_info(&self, player: &PlayerState) -> DtoValue {
        self.get_online_info_ext(player, false, 0)
    }

    pub fn get_online_info_ext(
        &self,
        player: &PlayerState,
        is_open_online: bool,
        now_ts: u64,
    ) -> DtoValue {
        let day = super::utc7_day_index(now_ts);
        let same_day = is_open_online
            || now_ts == 0
            || self
                .online_day_bucket
                .get(&player.uid)
                .copied()
                .unwrap_or(day)
                == day;
        let claimed = if is_open_online {
            set_to_dto_vec(&self.claimed_open_online_tiers, player.uid)
        } else if same_day {
            set_to_dto_vec(&self.claimed_online_tiers, player.uid)
        } else {
            Vec::new()
        };
        let step = claimed.len() as u32;
        let count_down = Self::online_tier_spec(step + 1)
            .map_or(0, |(secs, _)| secs)
            .saturating_sub(player.online_accum_secs);
        DtoValue::map([
            ("step", DtoValue::from(step)),
            ("begin_time", DtoValue::from(player.execution_time)),
            ("last_login_time", DtoValue::from(player.execution_time)),
            (
                "total_online_time",
                DtoValue::from(player.online_accum_secs),
            ),
            (
                "accum_online_secs",
                DtoValue::from(player.online_accum_secs),
            ),
            ("online_time", DtoValue::from(player.online_accum_secs)),
            ("count_down", DtoValue::from(count_down)),
            ("va_fetched", DtoValue::Array(claimed.clone())),
            ("claimed_ids", DtoValue::Array(claimed.clone())),
            ("received", DtoValue::Array(claimed)),
        ])
    }

    pub fn fetch_online_reward(
        &mut self,
        player: &mut PlayerState,
        tier_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.fetch_online_reward_ext(player, tier_id, false, now_ts)
    }

    pub fn fetch_online_reward_ext(
        &mut self,
        player: &mut PlayerState,
        tier_id: u32,
        is_open_online: bool,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let (req_secs, entry) = Self::online_tier_spec(tier_id).ok_or("invalid_online_tier")?;
        if player.online_accum_secs < req_secs {
            return Err("online_time_not_enough");
        }
        if !is_open_online && now_ts > 0 {
            let day = super::utc7_day_index(now_ts);
            if self
                .online_day_bucket
                .get(&player.uid)
                .copied()
                .unwrap_or(day)
                != day
            {
                self.claimed_online_tiers.remove(&player.uid);
            }
            self.online_day_bucket.insert(player.uid, day);
        }
        let target_map = if is_open_online {
            &mut self.claimed_open_online_tiers
        } else {
            &mut self.claimed_online_tiers
        };
        if target_map
            .get(&player.uid)
            .is_some_and(|c| c.contains(&tier_id))
        {
            return Err("online_tier_already_claimed");
        }
        let pushes = grant_rewards_to_player(player, &[entry], now_ts)?;
        target_map.entry(player.uid).or_default().insert(tier_id);
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("id", DtoValue::from(tier_id)),
            ]),
            pushes,
        ))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let sign_days = self.sign_days.get(&uid).copied().unwrap_or(0);
        let day_bucket = self.last_sign_day_bucket.get(&uid).copied().unwrap_or(0);
        let last_ts = self.last_sign_timestamps.get(&uid).copied().unwrap_or(0);
        let vip_claimed = self
            .last_sign_vip_claimed
            .get(&uid)
            .copied()
            .unwrap_or(false);
        let acc_sign = set_to_dto_vec(&self.acc_sign_claimed, uid);
        let rec_sign = set_to_dto_vec(&self.recharge_sign_claimed, uid);
        let super_days: BTreeMap<String, DtoValue> = self
            .super_checkin_days
            .get(&uid)
            .map(|m| {
                m.iter()
                    .map(|(&k, &v)| (k.to_string(), DtoValue::from(v)))
                    .collect()
            })
            .unwrap_or_default();
        let super_acc = self.super_checkin_acc.get(&uid).copied().unwrap_or(0);
        let online_tiers = set_to_dto_vec(&self.claimed_online_tiers, uid);
        let open_online_tiers = set_to_dto_vec(&self.claimed_open_online_tiers, uid);
        let online_day = self.online_day_bucket.get(&uid).copied().unwrap_or(0);

        if sign_days == 0
            && day_bucket == 0
            && last_ts == 0
            && !vip_claimed
            && acc_sign.is_empty()
            && rec_sign.is_empty()
            && super_days.is_empty()
            && super_acc == 0
            && online_tiers.is_empty()
            && open_online_tiers.is_empty()
        {
            return None;
        }
        Some(DtoValue::map([
            ("sign_days", DtoValue::from(sign_days)),
            ("day_bucket", DtoValue::from(day_bucket)),
            ("last_ts", DtoValue::from(last_ts)),
            ("vip_claimed", DtoValue::Bool(vip_claimed)),
            ("acc_sign", DtoValue::Array(acc_sign)),
            ("rec_sign", DtoValue::Array(rec_sign)),
            ("super_days", DtoValue::Map(super_days)),
            ("super_acc", DtoValue::from(super_acc)),
            ("online_tiers", DtoValue::Array(online_tiers)),
            ("open_online_tiers", DtoValue::Array(open_online_tiers)),
            ("online_day", DtoValue::from(online_day)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else { return };
        if let Some(v) = m
            .get("sign_days")
            .and_then(DtoValue::as_u32)
            .filter(|&v| v > 0)
        {
            self.sign_days.insert(uid, v);
        }
        if let Some(v) = m
            .get("day_bucket")
            .and_then(DtoValue::as_u64)
            .filter(|&v| v > 0)
        {
            self.last_sign_day_bucket.insert(uid, v);
        }
        if let Some(v) = m
            .get("last_ts")
            .and_then(DtoValue::as_u64)
            .filter(|&v| v > 0)
        {
            self.last_sign_timestamps.insert(uid, v);
        }
        if let Some(v) = m.get("vip_claimed").and_then(DtoValue::as_bool) {
            self.last_sign_vip_claimed.insert(uid, v);
        }
        import_u32_set(m, "acc_sign", uid, &mut self.acc_sign_claimed);
        import_u32_set(m, "rec_sign", uid, &mut self.recharge_sign_claimed);
        import_u32_set(m, "online_tiers", uid, &mut self.claimed_online_tiers);
        import_u32_set(
            m,
            "open_online_tiers",
            uid,
            &mut self.claimed_open_online_tiers,
        );
        if let Some(v) = m
            .get("online_day")
            .and_then(DtoValue::as_u64)
            .filter(|&v| v > 0)
        {
            self.online_day_bucket.insert(uid, v);
        }
        if let Some(sm) = m.get("super_days").and_then(DtoValue::as_map) {
            let map: BTreeMap<u32, u32> = sm
                .iter()
                .filter_map(|(k, v)| Some((k.parse().ok()?, v.as_u32()?)))
                .collect();
            if !map.is_empty() {
                self.super_checkin_days.insert(uid, map);
            }
        }
        if let Some(v) = m
            .get("super_acc")
            .and_then(DtoValue::as_u32)
            .filter(|&v| v > 0)
        {
            self.super_checkin_acc.insert(uid, v);
        }
    }
}

#[derive(Debug, Clone, Default)]
pub struct DailyTaskProgress {
    pub status: u32,
    pub num: u32,
    pub target: u32,
    pub score: u32,
}

#[derive(Debug, Clone, Default)]
pub struct DailyTaskEngine {
    pub(super) tasks: BTreeMap<u64, BTreeMap<u32, DailyTaskProgress>>,
    pub(super) active_points: BTreeMap<u64, u32>,
    pub(super) claimed_score_boxes: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) completed_main_tasks: BTreeMap<u64, BTreeSet<u32>>,
    pub(super) day_buckets: BTreeMap<u64, u64>,
}

fn daily_task_spec(task_id: u32) -> (u32, u32) {
    match task_id {
        1 => (10, 15), // Phó Bản Thường 10 lần
        2 => (5, 10),  // Chiến Luận Võ 5 lần
        3 => (3, 10),  // Tiêu diệt 3 Quân Phỉ
        4 => (5, 5),   // Cường hóa trang bị 5 lần
        5 => (3, 5),   // Luyện trang bị 3 lần
        6 => (3, 10),  // Cường hóa trang sức 3 lần
        7 => (1, 5),   // Tăng cấp Võ Tướng 1 lần
        8 => (3, 10),  // Chiêu mộ Tướng 3 lần
        9 => (1, 10),  // Dùng NB chiêu mộ Tướng 1 lần
        10 => (5, 10), // Mua 5 Thể Lực Đơn
        11 => (5, 10), // Mua 5 Hoạt Lực Đơn
        12 => (1, 5),  // Dùng Điểm Kim 1 lần
        13 => (3, 10), // Khiêu chiến Boss TG 3 lần
        14 => (3, 10), // Khiêu chiến địch 3 lần
        15 => (3, 10), // Khiêu chiến Tháp Ma Hồn 3 lần
        16 => (1, 5),  // Cống hiến bang 1 lần
        17 => (5, 10), // Tấn công Phó Bản Tinh Anh 5 lần
        18 => (1, 10), // Phó Bản Ngày 1 lần
        19 => (3, 10), // Diệt Cường Địch 3 lần
        20 => (1, 5),  // Mua thẻ 2 tháng
        21 => (10, 5), // Liệp Hồn 10 lần
        22 => (1, 5),  // Chiếm khoáng 1 lần
        23 => (1, 10), // Vượt Ải Trảm Tướng 1 lần
        24 => (1, 10), // Tổ đội Quần Anh Tranh Bá 1 lần
        25 => (1, 5),  // Tỷ võ liên server 1 lần
        26 => (1, 5),  // Chiến Thần Binh Chủng 1 lần
        27 => (1, 10), // Tạo mới Thần Thú Động 1 lần
        28 => (10, 5), // Tặng hoạt lực 10 hảo hữu
        29 => (2, 5),  // Chiến Phó Bản Bang 2 lần
        30 => (1, 5),  // Chiến Thí Luyện Bang 1 lần
        31 => (5, 10), // Tiêu diệt Địch Thế Giới 5 lần
        32 => (1, 5),  // Nuôi Pet 1 lần
        33 => (1, 10), // Chiêu mộ Thần Binh Đài 1 lần
        34..=46 => (1, 5),
        _ => (1, 10),
    }
}

fn lua_daily_task_status(internal_status: u32) -> u32 {
    match internal_status {
        0 => 2, // TaskConsts.STATUS_ACCEPT
        1 => 3, // TaskConsts.STATUS_CAN_SUBMIT
        _ => 4, // TaskConsts.STATUS_COMPLETE
    }
}

fn daily_task_entry_dto(prog: &DailyTaskProgress) -> DtoValue {
    DtoValue::map([
        (
            "task_status",
            DtoValue::from(lua_daily_task_status(prog.status)),
        ),
        ("status", DtoValue::from(prog.status)),
        ("num", DtoValue::from(prog.num)),
    ])
}

impl DailyTaskEngine {
    fn ensure_seeded(&mut self, uid: u64) {
        let map = self.tasks.entry(uid).or_default();
        if map.is_empty() {
            for tid in 1..=46u32 {
                let (target, score) = daily_task_spec(tid);
                map.insert(
                    tid,
                    DailyTaskProgress {
                        status: 0,
                        num: 0,
                        target,
                        score,
                    },
                );
            }
        }
    }

    pub fn clear_player_state(&mut self, uid: u64) {
        self.tasks.remove(&uid);
        self.active_points.remove(&uid);
        self.claimed_score_boxes.remove(&uid);
        self.completed_main_tasks.remove(&uid);
        self.day_buckets.remove(&uid);
    }

    pub fn ensure_day(&mut self, uid: u64, now_ts: u64) {
        if now_ts == 0 {
            return;
        }
        let day = super::utc7_day_index(now_ts);
        let prev = self.day_buckets.get(&uid).copied().unwrap_or(day);
        if prev != day {
            self.tasks.remove(&uid);
            self.active_points.remove(&uid);
            self.claimed_score_boxes.remove(&uid);
        }
        self.day_buckets.insert(uid, day);
    }

    pub fn record_progress(&mut self, uid: u64, task_id: u32, add_num: u32, _target: u32) {
        let _ = self.record_progress_push(uid, task_id, add_num);
    }

    pub fn ensure_min_progress(&mut self, uid: u64, task_id: u32, min_num: u32, now_ts: u64) {
        if task_id == 0 || min_num == 0 {
            return;
        }
        self.ensure_day(uid, now_ts);
        self.ensure_seeded(uid);
        let cur = self
            .tasks
            .get(&uid)
            .and_then(|m| m.get(&task_id))
            .map_or(0, |p| p.num);
        if cur < min_num {
            let _ = self.record_progress_push(uid, task_id, min_num - cur);
        }
    }

    pub fn record_progress_push(
        &mut self,
        uid: u64,
        task_id: u32,
        add_num: u32,
    ) -> Option<PushPacket> {
        if task_id == 0 || add_num == 0 {
            return None;
        }
        self.ensure_seeded(uid);
        let (target, score) = daily_task_spec(task_id);
        let entry =
            self.tasks
                .entry(uid)
                .or_default()
                .entry(task_id)
                .or_insert(DailyTaskProgress {
                    status: 0,
                    num: 0,
                    target,
                    score,
                });
        if entry.status < 2 {
            entry.target = target;
            entry.score = score;
            entry.num = entry.num.saturating_add(add_num);
            if entry.num >= entry.target.max(1) {
                entry.status = 1;
            }
            let payload = DtoValue::map([(task_id.to_string(), daily_task_entry_dto(entry))]);
            return Some(PushPacket {
                callback_name: "dailytask.updateTask".to_owned(),
                ret: payload,
                time: 0,
            });
        }
        None
    }

    pub fn get_info_at(&mut self, player: &PlayerState, now_ts: u64) -> DtoValue {
        self.ensure_day(player.uid, now_ts);
        self.get_info(player)
    }

    pub fn get_info(&mut self, player: &PlayerState) -> DtoValue {
        self.ensure_seeded(player.uid);
        let point = self.active_points.get(&player.uid).copied().unwrap_or(0);
        let mut dailytask_map = BTreeMap::new();
        let mut va_active_task = BTreeMap::new();
        for (&tid, prog) in &self.tasks[&player.uid] {
            let key = tid.to_string();
            dailytask_map.insert(key.clone(), daily_task_entry_dto(prog));
            va_active_task.insert(key, DtoValue::from(prog.num));
        }
        let mut va_receive_point = BTreeMap::new();
        let va_active_reward = if let Some(boxes) = self.claimed_score_boxes.get(&player.uid) {
            let mut arr = Vec::with_capacity(boxes.len());
            for &sc in boxes {
                va_receive_point.insert(sc.to_string(), DtoValue::from(1u32));
                arr.push(DtoValue::from(sc));
            }
            arr
        } else {
            Vec::new()
        };
        DtoValue::map([
            ("point", DtoValue::from(point)),
            ("active_point", DtoValue::from(point)),
            ("super_checkin_score", DtoValue::from(point)),
            ("level", DtoValue::from(player.level.max(1))),
            ("va_receive_point", DtoValue::Map(va_receive_point)),
            (
                "va_active",
                DtoValue::map([
                    ("task", DtoValue::Map(va_active_task)),
                    ("reward", DtoValue::Array(va_active_reward)),
                ]),
            ),
            ("dailytask", DtoValue::Map(dailytask_map)),
        ])
    }

    pub fn receive_task(
        &mut self,
        player: &mut PlayerState,
        task_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_day(player.uid, now_ts);
        self.ensure_seeded(player.uid);
        let gained_score = {
            let prog = self
                .tasks
                .get(&player.uid)
                .and_then(|m| m.get(&task_id))
                .ok_or("task_not_found")?;
            if prog.status == 2 {
                return Err("task_already_claimed");
            }
            if prog.num < prog.target {
                return Err("task_not_finished");
            }
            prog.score.max(5)
        };
        let mut task_rewards = gserver_data::authentic_mode("daily_task", task_id)
            .map(|r| authentic_triples_to_rewards(&r.rewards))
            .unwrap_or_default();
        if task_rewards.is_empty() {
            task_rewards = vec![RewardEntry::Gold(20), RewardEntry::Copper(20_000)];
        }
        task_rewards.push(RewardEntry::Exp(
            task_exp_lv(task_id) * u64::from(player.level.max(1)),
        ));
        let mut pushes = grant_rewards_to_player(player, &task_rewards, now_ts)?;
        if let Some(prog) = self
            .tasks
            .get_mut(&player.uid)
            .and_then(|m| m.get_mut(&task_id))
        {
            prog.status = 2;
            pushes.push(PushPacket {
                callback_name: "dailytask.updateTask".to_owned(),
                ret: DtoValue::map([(task_id.to_string(), daily_task_entry_dto(prog))]),
                time: now_ts,
            });
        }
        let p = self.active_points.entry(player.uid).or_insert(0);
        *p += gained_score;
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("point", DtoValue::from(*p)),
                ("active_point", DtoValue::from(*p)),
                ("super_checkin_score", DtoValue::from(*p)),
            ]),
            pushes,
        ))
    }

    pub fn receive_active_point(
        &mut self,
        player: &mut PlayerState,
        score_threshold: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_day(player.uid, now_ts);
        if score_threshold == 0
            || self.active_points.get(&player.uid).copied().unwrap_or(0) < score_threshold
        {
            return Err("active_point_not_enough");
        }
        if self
            .claimed_score_boxes
            .get(&player.uid)
            .is_some_and(|s| s.contains(&score_threshold))
        {
            return Err("box_already_claimed");
        }
        let pushes = grant_rewards_to_player(
            player,
            &[
                RewardEntry::Gold(50),
                RewardEntry::Item { tid: 22102, qty: 1 },
            ],
            now_ts,
        )?;
        self.claimed_score_boxes
            .entry(player.uid)
            .or_default()
            .insert(score_threshold);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn receive_all_task(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        const ACTIVE_BOX_SCORES: [u32; 5] = [30, 60, 90, 120, 185];
        self.ensure_day(player.uid, now_ts);
        self.ensure_seeded(player.uid);
        let (mut claimed_tasks, mut added_score, mut total_exp) = (0u32, 0u32, 0u64);
        let lv = u64::from(player.level.max(1));
        if let Some(task_map) = self.tasks.get(&player.uid) {
            for (&tid, prog) in task_map {
                if prog.status < 2 && prog.num >= prog.target {
                    claimed_tasks += 1;
                    added_score += prog.score.max(5);
                    total_exp += task_exp_lv(tid) * lv;
                }
            }
        }
        let total_pts = self.active_points.get(&player.uid).copied().unwrap_or(0) + added_score;
        let existing_boxes = self.claimed_score_boxes.get(&player.uid);
        let claimed_boxes = ACTIVE_BOX_SCORES
            .into_iter()
            .filter(|&s| total_pts >= s && !existing_boxes.is_some_and(|b| b.contains(&s)))
            .count() as u32;
        let total_gold = i64::from(claimed_tasks * 20 + claimed_boxes * 50);
        let mut pushes = if total_gold > 0 || total_exp > 0 {
            grant_rewards_to_player(
                player,
                &[
                    RewardEntry::Gold(total_gold),
                    RewardEntry::Copper(i64::from(claimed_tasks) * 20_000),
                    RewardEntry::Exp(total_exp),
                ],
                now_ts,
            )?
        } else {
            Vec::new()
        };
        let mut updated_map = BTreeMap::new();
        if let Some(task_map) = self.tasks.get_mut(&player.uid) {
            for (&tid, prog) in task_map.iter_mut() {
                if prog.status < 2 && prog.num >= prog.target {
                    prog.status = 2;
                    updated_map.insert(tid.to_string(), daily_task_entry_dto(prog));
                }
            }
        }
        if !updated_map.is_empty() {
            pushes.push(PushPacket {
                callback_name: "dailytask.updateTask".to_owned(),
                ret: DtoValue::Map(updated_map),
                time: now_ts,
            });
        }
        self.active_points.insert(player.uid, total_pts);
        let boxes_mut = self.claimed_score_boxes.entry(player.uid).or_default();
        for s in ACTIVE_BOX_SCORES {
            if total_pts >= s {
                boxes_mut.insert(s);
            }
        }
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("point", DtoValue::from(total_pts)),
                ("active_point", DtoValue::from(total_pts)),
                ("super_checkin_score", DtoValue::from(total_pts)),
            ]),
            pushes,
        ))
    }

    pub fn get_all_main_tasks(&self, _uid: u64) -> DtoValue {
        DtoValue::Map(BTreeMap::new())
    }

    pub fn complete_main_task(
        &mut self,
        player: &mut PlayerState,
        task_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if task_id == 0 {
            return Err("invalid_task_id");
        }
        if self
            .completed_main_tasks
            .get(&player.uid)
            .is_some_and(|s| s.contains(&task_id))
        {
            return Err("task_already_completed");
        }
        let pushes = grant_rewards_to_player(
            player,
            &[RewardEntry::Gold(50), RewardEntry::Copper(25_000)],
            now_ts,
        )?;
        self.completed_main_tasks
            .entry(player.uid)
            .or_default()
            .insert(task_id);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let tasks_map: BTreeMap<String, DtoValue> = self
            .tasks
            .get(&uid)
            .map(|m| {
                m.iter()
                    .filter(|(_, p)| p.status > 0 || p.num > 0)
                    .map(|(&tid, p)| {
                        (
                            tid.to_string(),
                            DtoValue::array([
                                DtoValue::from(p.status),
                                DtoValue::from(p.num),
                                DtoValue::from(p.target),
                                DtoValue::from(p.score),
                            ]),
                        )
                    })
                    .collect()
            })
            .unwrap_or_default();
        let active_pt = self.active_points.get(&uid).copied().unwrap_or(0);
        let boxes = set_to_dto_vec(&self.claimed_score_boxes, uid);
        let main_tasks = set_to_dto_vec(&self.completed_main_tasks, uid);
        let day_bucket = self.day_buckets.get(&uid).copied().unwrap_or(0);
        if tasks_map.is_empty() && active_pt == 0 && boxes.is_empty() && main_tasks.is_empty() {
            return None;
        }
        Some(DtoValue::map([
            ("tasks", DtoValue::Map(tasks_map)),
            ("active_points", DtoValue::from(active_pt)),
            ("claimed_boxes", DtoValue::Array(boxes)),
            ("completed_main", DtoValue::Array(main_tasks)),
            ("day_bucket", DtoValue::from(day_bucket)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else { return };
        self.ensure_seeded(uid);
        if let Some(d) = m
            .get("day_bucket")
            .and_then(DtoValue::as_u64)
            .filter(|&d| d > 0)
        {
            self.day_buckets.insert(uid, d);
        }
        if let Some(tm) = m.get("tasks").and_then(DtoValue::as_map) {
            let map = self.tasks.entry(uid).or_default();
            for (k, v) in tm {
                let Ok(tid) = k.parse::<u32>() else { continue };
                let Some(arr) = v.as_array().filter(|a| a.len() >= 4) else {
                    continue;
                };
                let (target, score) = daily_task_spec(tid);
                let num = arr[1].as_u32().unwrap_or(0);
                let saved_status = arr[0].as_u32().unwrap_or(0);
                let status = if saved_status >= 2 {
                    2
                } else if num >= target {
                    1
                } else {
                    0
                };
                map.insert(
                    tid,
                    DailyTaskProgress {
                        status,
                        num,
                        target,
                        score,
                    },
                );
            }
        }
        if let Some(v) = m
            .get("active_points")
            .and_then(DtoValue::as_u32)
            .filter(|&v| v > 0)
        {
            self.active_points.insert(uid, v);
        }
        import_u32_set(m, "claimed_boxes", uid, &mut self.claimed_score_boxes);
        import_u32_set(m, "completed_main", uid, &mut self.completed_main_tasks);
    }
}

#[derive(Debug, Clone, Default)]
pub struct AchievementEngine {
    pub(super) progress: BTreeMap<u64, BTreeMap<u32, (u32, u32)>>,
    pub(super) points: BTreeMap<u64, u32>,
    pub(super) claimed_boxes: BTreeMap<u64, BTreeSet<u32>>,
}

impl AchievementEngine {
    pub fn clear_player_state(&mut self, uid: u64) {
        self.progress.remove(&uid);
        self.points.remove(&uid);
        self.claimed_boxes.remove(&uid);
    }

    pub fn record_achievement(&mut self, uid: u64, achieve_id: u32, progress_val: u32) {
        let entry = self
            .progress
            .entry(uid)
            .or_default()
            .entry(achieve_id)
            .or_insert((0, 0));
        entry.0 = entry.0.max(progress_val);
    }

    pub fn get_show_achievements(&mut self, uid: u64) -> DtoValue {
        let map = self.progress.entry(uid).or_default();
        if map.is_empty() {
            map.insert(100_001, (1, 0));
        }
        let mut achievements_arr = Vec::with_capacity(map.len());
        for (&aid, &(data, reward_send)) in map.iter() {
            achievements_arr.push(DtoValue::map([
                ("achieve_id", DtoValue::from(aid)),
                ("data", DtoValue::from(data)),
                ("reward_send", DtoValue::from(reward_send)),
            ]));
        }
        DtoValue::map([
            (
                "point",
                DtoValue::from(self.points.get(&uid).copied().unwrap_or(0)),
            ),
            ("achievements", DtoValue::Array(achievements_arr)),
            (
                "have_receive",
                DtoValue::Array(set_to_dto_vec(&self.claimed_boxes, uid)),
            ),
        ])
    }

    pub fn get_point_reward_info(&self, uid: u64) -> DtoValue {
        DtoValue::Array(set_to_dto_vec(&self.claimed_boxes, uid))
    }

    pub fn receive_achievement_prize(
        &mut self,
        player: &mut PlayerState,
        achieve_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if achieve_id == 0 {
            return Err("invalid_achieve_id");
        }
        if self
            .progress
            .get(&player.uid)
            .and_then(|m| m.get(&achieve_id))
            .is_some_and(|e| e.1 == 1)
        {
            return Err("achievement_already_claimed");
        }
        let mode = gserver_data::authentic_mode("achievement", achieve_id);
        let mut ach_rewards = mode
            .map(|r| authentic_triples_to_rewards(&r.rewards))
            .unwrap_or_default();
        if ach_rewards.is_empty() {
            ach_rewards = vec![RewardEntry::Gold(100), RewardEntry::Copper(50_000)];
        }
        let ach_score = mode
            .and_then(|r| r.extra.parse::<u32>().ok())
            .filter(|&v| v > 0)
            .unwrap_or(10);
        let pushes = grant_rewards_to_player(player, &ach_rewards, now_ts)?;
        self.progress
            .entry(player.uid)
            .or_default()
            .entry(achieve_id)
            .or_insert((1, 0))
            .1 = 1;
        *self.points.entry(player.uid).or_insert(0) += ach_score;
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn receive_achievement_point_prize(
        &mut self,
        player: &mut PlayerState,
        box_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if box_id == 0 {
            return Err("invalid_box_id");
        }
        if self
            .claimed_boxes
            .get(&player.uid)
            .is_some_and(|s| s.contains(&box_id))
        {
            return Err("box_already_claimed");
        }
        let mut box_rewards = gserver_data::authentic_mode("achievement_point", box_id)
            .map(|r| authentic_triples_to_rewards(&r.rewards))
            .unwrap_or_default();
        if box_rewards.is_empty() {
            box_rewards = vec![
                RewardEntry::Gold(150),
                RewardEntry::Item { tid: 16012, qty: 2 },
            ];
        }
        let pushes = grant_rewards_to_player(player, &box_rewards, now_ts)?;
        self.claimed_boxes
            .entry(player.uid)
            .or_default()
            .insert(box_id);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let prog_map: BTreeMap<String, DtoValue> = self
            .progress
            .get(&uid)
            .map(|m| {
                m.iter()
                    .map(|(&aid, &(d, r))| {
                        (
                            aid.to_string(),
                            DtoValue::array([DtoValue::from(d), DtoValue::from(r)]),
                        )
                    })
                    .collect()
            })
            .unwrap_or_default();
        let pts = self.points.get(&uid).copied().unwrap_or(0);
        let boxes = set_to_dto_vec(&self.claimed_boxes, uid);
        if prog_map.is_empty() && pts == 0 && boxes.is_empty() {
            return None;
        }
        Some(DtoValue::map([
            ("progress", DtoValue::Map(prog_map)),
            ("points", DtoValue::from(pts)),
            ("claimed_boxes", DtoValue::Array(boxes)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else { return };
        if let Some(pm) = m.get("progress").and_then(DtoValue::as_map) {
            let map: BTreeMap<u32, (u32, u32)> = pm
                .iter()
                .filter_map(|(k, v)| {
                    let arr = v.as_array().filter(|a| a.len() >= 2)?;
                    Some((
                        k.parse().ok()?,
                        (arr[0].as_u32().unwrap_or(0), arr[1].as_u32().unwrap_or(0)),
                    ))
                })
                .collect();
            if !map.is_empty() {
                self.progress.insert(uid, map);
            }
        }
        if let Some(v) = m
            .get("points")
            .and_then(DtoValue::as_u32)
            .filter(|&v| v > 0)
        {
            self.points.insert(uid, v);
        }
        import_u32_set(m, "claimed_boxes", uid, &mut self.claimed_boxes);
    }
}

#[derive(Debug, Clone, Default)]
pub struct EatChickenService {
    pub(super) eaten_slots: BTreeSet<(u64, u64, u32)>,
}

impl EatChickenService {
    pub const EXEC_GAIN: u32 = 50;
    pub const ENERGY_GAIN: u32 = 10;
    pub const BONUS_GOLD: i64 = 50;

    pub fn window_for_timestamp(now_ts: u64) -> u32 {
        let local_ts = now_ts.saturating_add(7 * 3_600);
        match (local_ts % 86_400) / 3_600 {
            12..=13 => 1,
            18..=19 => 2,
            21..=22 => 3,
            _ => 0,
        }
    }

    pub fn clear_player_state(&mut self, uid: u64) {
        let to_remove: Vec<(u64, u64, u32)> = self
            .eaten_slots
            .range((uid, 0, 0)..=(uid, u64::MAX, u32::MAX))
            .copied()
            .collect();
        for key in to_remove {
            self.eaten_slots.remove(&key);
        }
    }

    pub fn get_info(&self, uid: u64, now_ts: u64) -> DtoValue {
        let local_day = super::utc7_day_index(now_ts);
        let window = Self::window_for_timestamp(now_ts);
        if window == 0 {
            return DtoValue::Bool(false);
        }
        DtoValue::Bool(!self.eaten_slots.contains(&(uid, local_day, window)))
    }

    pub fn eat_chicken(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let local_day = super::utc7_day_index(now_ts);
        let slot = Self::window_for_timestamp(now_ts).max(1);
        if !self.eaten_slots.insert((player.uid, local_day, slot)) {
            return Err("already_eaten");
        }
        player.execution = player.execution.saturating_add(Self::EXEC_GAIN);
        player.execution_time = now_ts;
        player.energy = player.energy.saturating_add(Self::ENERGY_GAIN);
        player.energy_time = now_ts;
        player.gold = player.gold.saturating_add(Self::BONUS_GOLD);
        let pushes = vec![PlayerState::build_user_update_push(
            [
                ("execution", DtoValue::from(player.execution)),
                ("execution_time", DtoValue::from(player.execution_time)),
                ("energy", DtoValue::from(player.energy)),
                ("energy_time", DtoValue::from(player.energy_time)),
                ("gold", DtoValue::from(player.gold)),
            ],
            now_ts,
        )];
        let drop = DtoValue::map([
            ("execution", DtoValue::from(Self::EXEC_GAIN)),
            ("energy", DtoValue::from(Self::ENERGY_GAIN)),
            ("gold", DtoValue::from(Self::BONUS_GOLD)),
        ]);
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("power", DtoValue::from(Self::EXEC_GAIN)),
                ("vit", DtoValue::from(Self::ENERGY_GAIN)),
                ("drop", drop),
            ]),
            pushes,
        ))
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let slots: Vec<DtoValue> = self
            .eaten_slots
            .range((uid, 0, 0)..=(uid, u64::MAX, u32::MAX))
            .map(|&(_, day, slot)| DtoValue::array([DtoValue::from(day), DtoValue::from(slot)]))
            .collect();
        (!slots.is_empty()).then_some(DtoValue::Array(slots))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(arr) = data.as_array() else { return };
        for item in arr {
            if let Some(pair) = item.as_array().filter(|p| p.len() >= 2) {
                if let (Some(day), Some(slot)) = (pair[0].as_u64(), pair[1].as_u32()) {
                    self.eaten_slots.insert((uid, day, slot));
                }
            }
        }
    }
}

#[derive(Debug, Clone, Copy)]
pub(super) struct RecoverRewardSpec {
    pub(super) id: u32,
    pub(super) gold_cost: u64,
    pub(super) copper_cost: u64,
    pub(super) percentage: u64,
    pub(super) rewards: &'static [(u32, u32, u64)],
}

pub(super) const RECOVER_REWARD_SPECS: &[RecoverRewardSpec] = &[
    RecoverRewardSpec {
        id: 1,
        gold_cost: 20,
        copper_cost: 100_000,
        percentage: 8_000,
        rewards: &[(9, 0, 700), (4, 15005, 70)],
    },
    RecoverRewardSpec {
        id: 2,
        gold_cost: 20,
        copper_cost: 100_000,
        percentage: 8_000,
        rewards: &[(1, 0, 50_000), (4, 17002, 2)],
    },
    RecoverRewardSpec {
        id: 3,
        gold_cost: 50,
        copper_cost: 200_000,
        percentage: 8_000,
        rewards: &[(10, 0, 1_000), (4, 19002, 2)],
    },
    RecoverRewardSpec {
        id: 4,
        gold_cost: 20,
        copper_cost: 100_000,
        percentage: 8_000,
        rewards: &[(14, 0, 60)],
    },
    RecoverRewardSpec {
        id: 5,
        gold_cost: 20,
        copper_cost: 100_000,
        percentage: 8_000,
        rewards: &[(9, 0, 1_000), (6, 0, 1_000), (4, 15005, 40)],
    },
    RecoverRewardSpec {
        id: 6,
        gold_cost: 50,
        copper_cost: 200_000,
        percentage: 8_000,
        rewards: &[(20, 0, 500), (1, 0, 100_000)],
    },
    RecoverRewardSpec {
        id: 7,
        gold_cost: 20,
        copper_cost: 100_000,
        percentage: 8_000,
        rewards: &[(19, 0, 500), (4, 16012, 1)],
    },
];

#[derive(Debug, Clone, Default)]
pub(super) struct FindBackPlayerState {
    pub(super) seeded: bool,
    pub(super) last_day: u64,
    pub(super) counts: BTreeMap<u32, u32>,
}

#[derive(Debug, Clone, Default)]
pub struct FindBackEngine {
    pub(super) players: BTreeMap<u64, FindBackPlayerState>,
}

impl FindBackEngine {
    fn spec_for_id(id: u32) -> Option<&'static RecoverRewardSpec> {
        RECOVER_REWARD_SPECS.iter().find(|s| s.id == id)
    }

    fn ensure_player_state(
        &mut self,
        player: &PlayerState,
        now_ts: u64,
    ) -> &mut FindBackPlayerState {
        let now_day = super::utc7_day_index(now_ts);
        let st = self.players.entry(player.uid).or_default();
        if !st.seeded {
            if player.level >= 30 {
                st.seeded = true;
                st.last_day = now_day;
                for id in [1u32, 4, 5] {
                    st.counts.entry(id).or_insert(1);
                }
            }
            return st;
        }
        if now_day > st.last_day {
            let missed = (now_day - st.last_day).min(3) as u32;
            st.last_day = now_day;
            for id in [1u32, 4, 5] {
                let entry = st.counts.entry(id).or_insert(0);
                *entry = entry.saturating_add(missed).min(3);
            }
        }
        st
    }

    pub fn clear_player_state(&mut self, uid: u64) {
        self.players.remove(&uid);
    }

    pub fn get_info(&mut self, player: &PlayerState, now_ts: u64) -> DtoValue {
        let st = self.ensure_player_state(player, now_ts);
        let mut out = Vec::with_capacity(st.counts.len());
        for (&id, &num) in &st.counts {
            if num == 0 {
                continue;
            }
            let Some(spec) = Self::spec_for_id(id) else {
                continue;
            };
            let mut reward_arr = Vec::with_capacity(spec.rewards.len());
            for &(pt, tid, qty) in spec.rewards {
                reward_arr.push(DtoValue::array([
                    DtoValue::from(pt),
                    DtoValue::from(tid),
                    DtoValue::from(qty),
                ]));
            }
            out.push(DtoValue::map([
                ("id", DtoValue::from(id)),
                ("num", DtoValue::from(num)),
                ("reward", DtoValue::Array(reward_arr)),
            ]));
        }
        DtoValue::Array(out)
    }

    fn apply_batch_recovery(
        player: &mut PlayerState,
        recover_type: u32,
        ids: &[u32],
        available_counts: &mut BTreeMap<u32, u32>,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        if recover_type != 1 && recover_type != 2 {
            return Err("invalid_recover_type");
        }
        if ids.is_empty() {
            return Err("no_recover_reward");
        }
        let mut req_counts: BTreeMap<u32, u32> = BTreeMap::new();
        let mut total_cost: u64 = 0;
        let mut pending_rewards: Vec<(u32, u32, u64)> = Vec::with_capacity(ids.len() * 2);

        for &id in ids {
            let spec = Self::spec_for_id(id).ok_or("invalid_recover_id")?;
            let req = req_counts.entry(id).or_insert(0);
            *req += 1;
            if *req > available_counts.get(&id).copied().unwrap_or(0) {
                return Err("no_recover_reward");
            }
            total_cost = total_cost.saturating_add(if recover_type == 1 {
                spec.gold_cost
            } else {
                spec.copper_cost
            });
            for &(pt, tid, qty) in spec.rewards {
                let scaled = if recover_type == 2 {
                    (qty.saturating_mul(spec.percentage).saturating_add(9_999)) / 10_000
                } else {
                    qty
                };
                if scaled > 0 {
                    pending_rewards.push((pt, tid, scaled));
                }
            }
        }

        let cost_pt = if recover_type == 1 { 2 } else { 1 };
        if player.currency_by_price_type(cost_pt) < total_cost {
            return Err(if recover_type == 1 {
                "not_enough_gold"
            } else {
                "not_enough_copper"
            });
        }
        let mut item_reward_count = 0usize;
        for &(pt, tid, qty) in &pending_rewards {
            if pt == 4 && qty > 0 {
                item_reward_count += 1;
                if player.bag.count_by_tid(tid) == 0
                    && player
                        .bag
                        .is_category_full(BagCategory::from_template_id(tid))
                {
                    return Err("bag_full");
                }
            }
        }

        let saved_bag = (item_reward_count > 1).then(|| player.bag.clone());
        let mut bag_deltas: Vec<BagDelta> = Vec::with_capacity(item_reward_count);
        for &(pt, tid, qty) in &pending_rewards {
            if pt == 4 {
                match player.bag.add_item(tid, qty as u32, now_ts) {
                    Ok(deltas) => bag_deltas.extend(deltas),
                    Err(e) => {
                        if let Some(backup) = saved_bag {
                            player.bag = backup;
                        }
                        return Err(e);
                    }
                }
            }
        }

        let mut user_fields: BTreeMap<&'static str, DtoValue> = BTreeMap::new();
        if let Some((k, v)) = player.spend_currency_by_price_type(cost_pt, total_cost)? {
            user_fields.insert(k, v);
        }
        for (pt, _tid, qty) in pending_rewards {
            match pt {
                4 => {}
                6 => {
                    if let Some((k, v)) = player.add_currency_by_price_type(
                        1,
                        qty.saturating_mul(u64::from(player.level.max(1))),
                    ) {
                        user_fields.insert(k, v);
                    }
                }
                other_pt => {
                    if let Some((k, v)) = player.add_currency_by_price_type(other_pt, qty) {
                        user_fields.insert(k, v);
                    }
                }
            }
        }

        for (id, used) in req_counts {
            if let Some(cur) = available_counts.get_mut(&id) {
                *cur = cur.saturating_sub(used);
                if *cur == 0 {
                    available_counts.remove(&id);
                }
            }
        }
        let mut pushes = Vec::with_capacity(2);
        if let Some(bp) = BagState::build_update_push(&bag_deltas, now_ts) {
            pushes.push(bp);
        }
        if !user_fields.is_empty() {
            pushes.push(PlayerState::build_user_update_push(user_fields, now_ts));
        }
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn recover(
        &mut self,
        player: &mut PlayerState,
        recover_type: u32,
        id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.recover_all(player, recover_type, &[id], now_ts)
    }

    pub fn recover_all(
        &mut self,
        player: &mut PlayerState,
        recover_type: u32,
        ids: &[u32],
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        self.ensure_player_state(player, now_ts);
        let st = self.players.entry(player.uid).or_default();
        Self::apply_batch_recovery(player, recover_type, ids, &mut st.counts, now_ts)
    }

    pub fn export_player_state(&self, uid: u64) -> Option<DtoValue> {
        let st = self.players.get(&uid)?;
        if !st.seeded && st.last_day == 0 && st.counts.is_empty() {
            return None;
        }
        let counts_map: BTreeMap<String, DtoValue> = st
            .counts
            .iter()
            .filter(|(_, &n)| n > 0)
            .map(|(&id, &n)| (id.to_string(), DtoValue::from(n)))
            .collect();
        Some(DtoValue::map([
            ("seeded", DtoValue::from(st.seeded)),
            ("last_day", DtoValue::from(st.last_day)),
            ("counts", DtoValue::Map(counts_map)),
        ]))
    }

    pub fn import_player_state(&mut self, uid: u64, data: &DtoValue) {
        let Some(m) = data.as_map() else { return };
        let counts: BTreeMap<u32, u32> = m
            .get("counts")
            .and_then(DtoValue::as_map)
            .map(|cm| {
                cm.iter()
                    .filter_map(|(k, v)| {
                        let id = k.parse::<u32>().ok()?;
                        let num = v.as_u32().filter(|&n| n > 0)?;
                        Self::spec_for_id(id).map(|_| (id, num))
                    })
                    .collect()
            })
            .unwrap_or_default();
        self.players.insert(
            uid,
            FindBackPlayerState {
                seeded: m.get("seeded").and_then(DtoValue::as_bool).unwrap_or(false),
                last_day: m.get("last_day").and_then(DtoValue::as_u64).unwrap_or(0),
                counts,
            },
        );
    }
}
