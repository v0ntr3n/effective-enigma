//! Authentic OMG3Q equipment progression tables (runes, arm wash, godarm realwash,
//! treasure/awake costs, quality-tier caps, and template evolution transitions).

pub use crate::generated_equip_progression::*;

/// Resolves an evolved equipment template ID (e.g., Red/Gold/DarkGold/etc. Treasure, Awake,
/// GodArm, Spirit) back to its base Orange progress material template ID (matching
/// `item.db::progress_item_cost[0]`, e.g., `186002` `Chân-Phi Điện` -> `185002` `Phi Điện`,
/// `325010` -> `315010` -> `305010`).
pub fn base_progress_material_tid(tid: u32) -> u32 {
    let mut cur = tid;
    for _ in 0..16 {
        let prev = ITEM_EVOLUTIONS
            .iter()
            .filter(|&&(_, _, dst)| dst == cur)
            .map(|&(src, _, _)| src)
            .min();
        match prev {
            Some(src) if src != cur => cur = src,
            _ => break,
        }
    }
    if cur == tid && (315_001..=315_999).contains(&cur) {
        cur -= 10_000;
    }
    cur
}
