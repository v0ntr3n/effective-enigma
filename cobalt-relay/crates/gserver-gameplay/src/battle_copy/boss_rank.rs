//! World Boss BXH (`re.Boss.topFive` / `boss.getTotalTop` / `boss.getMaxTop`) and CD reset.

use std::collections::BTreeMap;

use crate::player::PlayerState;
use crate::protocol::{DtoValue, PushPacket};

use super::WorldBossAndRebelEngine;

impl WorldBossAndRebelEngine {
    pub(super) fn boss_top_entry(player: &PlayerState, total_dmg: u64) -> DtoValue {
        DtoValue::array([
            DtoValue::from(player.uname.as_str()),
            DtoValue::from(6u32),
            DtoValue::from(total_dmg),
            DtoValue::from(player.uid),
            DtoValue::from(player.level),
        ])
    }

    pub fn boss_top_list(&self, players: &BTreeMap<u64, PlayerState>) -> DtoValue {
        let mut rows: Vec<(u64, u64)> = self
            .boss_damage
            .iter()
            .filter(|(_, &d)| d > 0)
            .map(|(&u, &d)| (u, d))
            .collect();
        rows.sort_by_key(|b| std::cmp::Reverse(b.1));
        DtoValue::Array(
            rows.into_iter()
                .take(10)
                .map(|(uid, dmg)| {
                    if let Some(p) = players.get(&uid) {
                        Self::boss_top_entry(p, dmg)
                    } else {
                        DtoValue::array([
                            DtoValue::from("Chủ Công"),
                            DtoValue::from(6u32),
                            DtoValue::from(dmg),
                            DtoValue::from(uid),
                            DtoValue::from(1u32),
                        ])
                    }
                })
                .collect(),
        )
    }

    pub fn reset_boss_cd(
        &mut self,
        player: &mut PlayerState,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let mut pushes = Vec::new();
        if player.gold >= 100 {
            player.gold -= 100;
            pushes.push(PlayerState::build_user_update_push(
                [("gold", DtoValue::from(player.gold))],
                now_ts,
            ));
        }
        self.boss_last_attack_time.remove(&player.uid);
        Ok((DtoValue::from("ok"), pushes))
    }
}
