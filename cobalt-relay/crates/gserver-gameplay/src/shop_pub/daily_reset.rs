//! Centralized UTC+7 daily rollover implementations for all `shop_pub` engines
//! (Tavern Raffle, Secondary Raffles, Unified BaseShopData Shops, TM Trader, Babel & Activity Shops).

use gserver_player::LogicalClock;

use super::{
    config_for_shop_type, ActivityDiscountShopEngine, BabelTowerShopEngine, PlayerShopSheet,
    SecondaryRaffleHub, ShopEngine, ShopOffer, ShopTypeConfig, TavernRaffleEngine,
    TimeMachineTraderEngine,
};

/// Returns `true` when an offer is an authentic `ware_type == 0` permanent one-time lifetime
/// milestone reward (`Quà` tab in Arena / Guild / Tower / TM Tower) that MUST NOT reset daily.
/// Normal daily offers (`ware_type == 1`) always reset at UTC+7 midnight even when `max_buy == 1`.
#[inline]
pub(super) fn is_lifetime_shop_offer(
    shop_type: u32,
    is_time_machine: bool,
    offer: &ShopOffer,
) -> bool {
    super::shops::is_static_lifetime_ware(shop_type, is_time_machine, offer.id)
}

impl ShopEngine {
    /// Checks `sheet.day_bucket` against UTC+7 today and resets daily refresh counters plus
    /// daily-limited offer `bought` counts while preserving permanent one-time milestone items.
    pub(super) fn rollover_sheet_if_new_day(
        sheet: &mut PlayerShopSheet,
        cfg: ShopTypeConfig,
        now_ts: u64,
    ) {
        if now_ts == 0 {
            return;
        }
        let today = LogicalClock::from_unix_ts(now_ts).logical_day();
        if sheet.day_bucket == 0 {
            sheet.day_bucket = today;
            return;
        }
        if today <= sheet.day_bucket {
            return;
        }
        sheet.day_bucket = today;
        sheet.refresh_free_num = 0;
        sheet.refresh_num = 0;
        sheet.refresh_item_num = 0;
        sheet.free_num = cfg.free_upper_limit;
        sheet.last_free_num_time = now_ts;
        for offer in &mut sheet.offers {
            if !is_lifetime_shop_offer(sheet.shop_type, sheet.is_time_machine, offer) {
                offer.bought = 0;
            }
        }
    }

    /// Rolls over every hydrated shop sheet owned by `(uid, is_tm)` for the new UTC+7 day.
    pub fn rollover_daily(&mut self, uid: u64, is_tm: bool, now_ts: u64) {
        let today = LogicalClock::from_unix_ts(now_ts).logical_day();
        for (&(p_uid, _), sheet) in &mut self.sheets {
            if p_uid == uid && sheet.is_time_machine == is_tm {
                let cfg = config_for_shop_type(sheet.shop_type);
                if sheet.day_bucket < today {
                    // Force rollover even if an older persisted sheet had `day_bucket == 0`.
                    sheet.day_bucket = today.saturating_sub(1);
                    Self::rollover_sheet_if_new_day(sheet, cfg, now_ts);
                }
            }
        }
    }
}

impl TavernRaffleEngine {
    /// Rolls over all 4 Tavern pools (`Warrior`, `Divine`, `HotLimit`, `RedHero`) for the new UTC+7 day,
    /// restoring daily free draws & daily counts while preserving pity/luck/claimed boxes.
    pub fn rollover_daily(&mut self, uid: u64, now_ts: u64) {
        let today = LogicalClock::from_unix_ts(now_ts).logical_day();
        if let Some(st) = self.state_opt_mut(uid) {
            if st.day_bucket == 0 {
                st.day_bucket = today.saturating_sub(1);
            }
            st.sync_timers(now_ts);
        }
    }
}

impl SecondaryRaffleHub {
    /// Rolls over daily free draws & daily draw limits across all secondary raffle engines
    /// (`GodArm`, `HeroLegend`, `Festival` SoulStone/Famous/TopAnimal, `LimitArm`) on new UTC+7 day,
    /// preserving cumulative luck/score/claimed boxes.
    pub fn rollover_daily(&mut self, uid: u64, now_ts: u64) {
        let today = LogicalClock::from_unix_ts(now_ts).logical_day();
        // GodArm (`sub = 0`, `free_val = free_used` -> 0, `aux_u32 = gold_num_today` -> 0)
        if let Some(st) = self.godarm.0.states.get_mut(&(uid, 0)) {
            if st.day_bucket < today {
                st.day_bucket = today;
                st.free_val = 0;
                st.free_ts = 0;
                st.aux_u32 = 0;
            }
        }
        // HeroLegend (`sub = 0`, `free_val = free_remaining` -> 1, `count = today_num` -> 0; preserve `aux_u32` pity!)
        if let Some(st) = self.hero_legend.0.states.get_mut(&(uid, 0)) {
            if st.day_bucket < today {
                st.day_bucket = today;
                st.free_val = 1;
                st.free_ts = 0;
                st.count = 0;
            }
        }
        // Festival Recruit (`sub = 0..=2`: SoulStone / Famous / TopAnimal): reset daily free draw flag/ts
        for ((p_uid, _), st) in &mut self.festival.inner.states {
            if *p_uid == uid && st.day_bucket < today {
                st.day_bucket = today;
                st.free_val = 0;
                st.free_ts = 0;
            }
        }
        // LimitArm (`sub = 0`): reset daily free draw timestamp/flag if used
        if let Some(st) = self.limit_arm.0.states.get_mut(&(uid, 0)) {
            if st.day_bucket < today {
                st.day_bucket = today;
                st.free_val = 0;
                st.free_ts = 0;
            }
        }
    }
}

impl TimeMachineTraderEngine {
    /// Resets TM Trader's daily free purchase counter on UTC+7 midnight while preserving fund progress.
    pub fn rollover_daily(&mut self, uid: u64, now_ts: u64) {
        let _ = self.get_info(uid, now_ts);
    }
}

impl BabelTowerShopEngine {
    /// Resets daily Babel Tower shop purchase counts while preserving accumulated tower score.
    pub fn rollover_daily(&mut self, uid: u64) {
        self.bought.remove(&uid);
    }
}

impl ActivityDiscountShopEngine {
    /// Resets daily Activity Discount shop purchase counts for `uid`.
    pub fn rollover_daily(&mut self, uid: u64) {
        self.purchases.retain(|&(p_uid, _, _), _| p_uid != uid);
    }
}
