//! Time Machine Treasure Box (`timeMachine_treasureBox.db` / `timeMachineTreasureBox.*`)
//! progression & weighted level-scaled drop execution.

use crate::error::{PlayerError, Result};
use crate::json::{jobj, JsonValue};
use crate::models::PlayerProfile;

use super::inventory_use::UseBagItemOutcome;

pub(crate) const TM_BOX_ITEMS: [u32; 4] = [19_178, 19_179, 19_180, 19_181];
const TM_BOX_EXP_PER_OPEN: [u64; 4] = [5, 6, 15, 20];
const TM_BOX_DROP_BASES: [u32; 4] = [10_000, 11_000, 12_000, 13_000];
const TM_BOX_LEVEL_EXPS: [u64; 10] = [
    0, 4_000, 10_000, 18_000, 30_000, 50_000, 75_000, 100_000, 150_000, 250_000,
];
const TM_BOX_OPEN_CAPS: [[u32; 4]; 10] = [
    [50, 50, 20, 20],
    [100, 100, 40, 40],
    [150, 150, 60, 60],
    [200, 200, 100, 100],
    [300, 300, 125, 125],
    [350, 350, 150, 150],
    [350, 350, 175, 175],
    [400, 400, 200, 200],
    [450, 450, 225, 225],
    [500, 500, 250, 250],
];

#[derive(Clone, Copy, Debug)]
struct TmBoxSlot {
    level: u32,
    exp: u64,
    opens: u32,
}

impl Default for TmBoxSlot {
    fn default() -> Self {
        Self {
            level: 1,
            exp: 0,
            opens: 0,
        }
    }
}

impl PlayerProfile {
    fn read_tm_box_slots(&self) -> [TmBoxSlot; 4] {
        let mut slots = [TmBoxSlot::default(); 4];
        if let Some(JsonValue::Array(arr)) = self.raffle_state.get("tm_treasure_box") {
            for (slot, entry) in slots.iter_mut().zip(arr.iter()) {
                if let Some(obj) = entry.as_object() {
                    slot.level = obj
                        .get("level")
                        .and_then(JsonValue::as_u64)
                        .unwrap_or(1)
                        .clamp(1, 10) as u32;
                    slot.exp = obj.get("exp").and_then(JsonValue::as_u64).unwrap_or(0);
                    slot.opens = obj.get("opens").and_then(JsonValue::as_u64).unwrap_or(0) as u32;
                }
            }
        }
        slots
    }

    fn write_tm_box_slots(&mut self, slots: &[TmBoxSlot; 4]) {
        let arr: Vec<JsonValue> = slots
            .iter()
            .map(|s| {
                jobj! {
                    "level" => s.level,
                    "exp" => s.exp,
                    "opens" => s.opens,
                }
            })
            .collect();
        self.raffle_state
            .insert("tm_treasure_box".into(), JsonValue::Array(arr));
    }

    /// Returns `true` when this Mainline profile has a `tm_profile` AND holds stranded Time
    /// Machine Treasure Box items (`19178..=19181`) in its Mainline bag.
    pub fn has_stranded_tm_box_items(&self) -> bool {
        self.tm_profile.is_some()
            && TM_BOX_ITEMS
                .iter()
                .any(|&tid| self.inventory.count_by_template(tid) > 0)
    }

    /// Returns the 4-element `TreasureBoxData` array (`[{level, exp}, ...]`) expected by Lua.
    pub fn get_tm_treasure_box_info(&self) -> JsonValue {
        let slots = self.read_tm_box_slots();
        JsonValue::Array(
            slots
                .iter()
                .map(|s| {
                    jobj! {
                        "level" => s.level,
                        "exp" => s.exp,
                    }
                })
                .collect(),
        )
    }

    /// Opens Time Machine Treasure Box `box_index` (`1..=4`) using weighted level-scaled drops.
    pub fn open_tm_treasure_box(
        &mut self,
        box_index: u32,
        requested_count: Option<u32>,
        now_ts: u64,
    ) -> Result<UseBagItemOutcome> {
        if !(1..=4).contains(&box_index) {
            return Err(PlayerError::InvalidParameter(format!(
                "invalid tm treasure box index {box_index}"
            )));
        }
        let idx = (box_index - 1) as usize;
        let item_tid = TM_BOX_ITEMS[idx];
        let have = self.inventory.count_by_template(item_tid);
        if have == 0 {
            return Err(PlayerError::InsufficientItemCount {
                template_id: item_tid,
                available: 0,
                required: 1,
            });
        }
        let mut slots = self.read_tm_box_slots();
        let slot = &mut slots[idx];
        let lv = slot.level.clamp(1, 10);
        let lv_idx = (lv - 1) as usize;
        let cap = requested_count.map_or(TM_BOX_OPEN_CAPS[lv_idx][idx], |n| n.max(1));
        let mut open_num = (have.min(u64::from(cap))) as u32;
        if requested_count.is_none() && lv < 10 {
            let next_exp = TM_BOX_LEVEL_EXPS[lv as usize];
            let exp_per = TM_BOX_EXP_PER_OPEN[idx];
            if slot.exp < next_exp {
                let rem_exp = next_exp - slot.exp;
                if u64::from(open_num).saturating_mul(exp_per) > rem_exp {
                    let needed = rem_exp.div_ceil(exp_per);
                    open_num = open_num.min(needed.max(1) as u32);
                }
            }
        }
        let drop_id = TM_BOX_DROP_BASES[idx] + lv;
        let spec = gserver_data::drop_tables::lookup_drop_table(drop_id).ok_or_else(|| {
            PlayerError::InvalidParameter(format!("missing drop table for tm box drop {drop_id}"))
        })?;
        let prev_opens = slot.opens;
        let seed = self
            .uid
            .wrapping_mul(0x9E37_79B9_7F4A_7C15)
            .wrapping_add(self.revision.wrapping_mul(0xBF58_476D_1CE4_E5B9))
            ^ now_ts.wrapping_mul(0x94D0_49BB_1331_11EB)
            ^ u64::from(drop_id).wrapping_shl(16)
            ^ u64::from(prev_opens);
        let mut rng = gserver_data::drop_tables::DropRng::from_seed(seed);
        let triplets =
            gserver_data::drop_tables::roll_drop_table(&spec, open_num, prev_opens, &mut rng);

        let (_, mut bag_deltas) = self.remove_item_by_template_with_delta(item_tid, open_num)?;
        slot.exp = slot
            .exp
            .saturating_add(u64::from(open_num).saturating_mul(TM_BOX_EXP_PER_OPEN[idx]));
        slot.opens = slot.opens.saturating_add(open_num);
        self.write_tm_box_slots(&slots);

        self.apply_bag_item_use_plan(
            item_tid,
            open_num,
            (triplets, Vec::new()),
            &mut bag_deltas,
            now_ts,
        )
    }

    /// Levels up Time Machine Treasure Box `box_index` (`1..=4`) once EXP meets threshold.
    pub fn level_up_tm_treasure_box(&mut self, box_index: u32) -> Result<u32> {
        if !(1..=4).contains(&box_index) {
            return Err(PlayerError::InvalidParameter(format!(
                "invalid tm treasure box index {box_index}"
            )));
        }
        let idx = (box_index - 1) as usize;
        let mut slots = self.read_tm_box_slots();
        let slot = &mut slots[idx];
        let mut new_lv = slot.level.clamp(1, 10);
        for (i, &req_exp) in TM_BOX_LEVEL_EXPS.iter().enumerate() {
            if slot.exp >= req_exp {
                new_lv = new_lv.max((i + 1) as u32);
            }
        }
        if new_lv <= slot.level {
            return Err(PlayerError::InvalidParameter("insufficient_box_exp".into()));
        }
        slot.level = new_lv;
        self.write_tm_box_slots(&slots);
        self.bump_revision();
        Ok(new_lv)
    }
}
