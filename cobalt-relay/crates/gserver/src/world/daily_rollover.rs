//! ServerWorld O(1) lazy UTC+7 daily rollover coordinator (Mainline + Time Machine).

use gserver_gameplay::state_sync::dto_to_amf3;
use gserver_player::LogicalClock;
use gserver_protocol::S2cEnvelope;

use super::{ServerWorld, WorldInner};

impl ServerWorld {
    /// Checks `last_daily_reset_day` in O(1) for `(uid, is_tm_realm)` and, whenever a new UTC+7
    /// calendar day has begun, rolls over BOTH `PlayerProfile` AND all `GameplayEngine` subsystems
    /// atomically, delivers new-day Arena rank & expired Mine/WorldMine settlement rewards into
    /// Reward Center (`reward.getRewardList`) + Mail, persists snapshots back to `PlayerStore`,
    /// and returns live push envelopes (`re.reward.new` / `re.mail.newMail`).
    pub(super) fn ensure_player_daily_rollover(
        &self,
        guard: &mut WorldInner,
        uid: u64,
        is_tm_realm: bool,
        now_ts: u64,
    ) -> Vec<S2cEnvelope> {
        let clock = LogicalClock::from_unix_ts(now_ts);
        let prev_scope = guard.store.is_tm_scope();
        guard.store.set_tm_scope(is_tm_realm);
        let needs_rollover = guard
            .store
            .get_player(uid)
            .is_some_and(|p| p.needs_daily_rollover_at(clock));
        if !needs_rollover {
            guard.store.set_tm_scope(prev_scope);
            return Vec::new();
        }
        {
            let WorldInner {
                ref store,
                ref mut gameplay,
                ..
            } = *guard;
            gserver_events::gameplay_dispatch::ensure_player_loaded_in_gameplay(
                store,
                gameplay,
                &self.data_store,
                uid,
            );
        }
        let now_i64 = now_ts as i64;
        let gp_pushes = guard
            .gameplay
            .rollover_player_daily_at(uid, is_tm_realm, clock);
        let mut out_pushes: Vec<S2cEnvelope> = gp_pushes
            .into_iter()
            .map(|pkt| {
                S2cEnvelope::push(pkt.callback_name, dto_to_amf3(&pkt.ret, true)).with_time(now_i64)
            })
            .collect();
        {
            let WorldInner {
                ref mut store,
                ref mut gameplay,
                ..
            } = *guard;
            out_pushes.extend(gserver_events::settle_all_expired_mines_for_rollover(
                store,
                gameplay,
                uid,
                is_tm_realm,
                now_ts,
            ));
        }
        let copy_prog = gserver_gameplay::state_sync::dto_to_player_json(
            &guard.gameplay.copy.export_player_progress(uid),
        );
        let raffle_opt = if is_tm_realm {
            guard.gameplay.tm_raffle.export_state(uid)
        } else {
            guard.gameplay.raffle.export_state(uid)
        };
        let WorldInner {
            ref mut store,
            ref gameplay,
            ref mut hydrated_revisions,
            ..
        } = *guard;
        let _ = store.mutate_player_in_place(uid, now_ts, |profile| {
            profile.rollover_daily_at(clock);
            if let gserver_player::JsonValue::Object(mut cp_map) = copy_prog {
                if is_tm_realm {
                    let mut tm_only = std::collections::BTreeMap::new();
                    if let Some(tm_v) = cp_map.remove("tm") {
                        tm_only.insert("tm".to_owned(), tm_v);
                    }
                    profile.copy_progress = tm_only;
                } else {
                    if profile.tm_profile.is_some() {
                        cp_map.remove("tm");
                    }
                    profile.copy_progress = cp_map;
                }
            }
            if let Some(ref rst) = raffle_opt {
                gserver_gameplay::state_sync::export_raffle_state_to_profile(rst, profile);
            }
            gserver_gameplay::state_sync::export_gameplay_engines_to_profile(
                gameplay, uid, profile,
            );
        });
        hydrated_revisions.remove(&(uid, is_tm_realm));
        store.set_tm_scope(prev_scope);
        out_pushes
    }

    pub(super) fn ensure_player_daily_rollover_all_realms(
        &self,
        guard: &mut WorldInner,
        uid: u64,
        now_ts: u64,
    ) -> Vec<S2cEnvelope> {
        let has_tm = guard
            .store
            .get_main_player(uid)
            .is_some_and(|p| p.tm_profile.is_some());
        let mut pushes = self.ensure_player_daily_rollover(guard, uid, false, now_ts);
        if has_tm {
            pushes.extend(self.ensure_player_daily_rollover(guard, uid, true, now_ts));
        }
        pushes
    }
}
