pub type Triplet = (u32, u32, u64);

mod builders;
mod eight_years_info;
mod state_ops;
mod tables_daily;
mod tables_recharge;
mod tables_week_gift;

pub(crate) use builders::*;
pub(crate) use eight_years_info::{build_eight_years_info, handle_eight_years_buy_free_gift};
pub(crate) use state_ops::*;
pub(crate) use tables_daily::*;
pub(crate) use tables_recharge::*;
#[cfg(test)]
pub(crate) use tables_week_gift::ACT_WEEK_GIFT_ROWS;

pub use state_ops::grant_triplets;
