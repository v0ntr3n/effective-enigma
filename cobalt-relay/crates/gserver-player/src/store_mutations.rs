//! Realm-scoped transactional and zero-clone in-place player mutations for [`PlayerStore`].

use std::collections::BTreeSet;

use crate::error::{PlayerError, Result};
use crate::models::PlayerProfile;
use crate::store::{PlayerStore, Realm};
use crate::wal::WalOp;

pub(crate) fn project_realm_mut(
    working: &mut PlayerProfile,
    realm: Realm,
) -> Result<&mut PlayerProfile> {
    match realm {
        Realm::Main => Ok(working),
        Realm::TimeMachine => {
            if working.uid >= 1_000_000_000 {
                Ok(working)
            } else if let Some(ref mut tm) = working.tm_profile {
                Ok(tm.as_mut())
            } else {
                Err(PlayerError::TmUserNotCreated(working.uid))
            }
        }
    }
}

pub(crate) fn finalize_realm_revision(
    working: &mut PlayerProfile,
    realm: Realm,
    prev_rev: u64,
    prev_tm_rev: Option<u64>,
) {
    if realm == Realm::TimeMachine && working.uid < 1_000_000_000 {
        if let (Some(ref mut tm), Some(prev_tr)) = (&mut working.tm_profile, prev_tm_rev) {
            if tm.revision <= prev_tr {
                tm.revision = prev_tr + 1;
            }
        }
    }
    if working.revision <= prev_rev {
        working.revision = prev_rev + 1;
    }
}

impl PlayerStore {
    fn persist_single_player(&mut self, working: &PlayerProfile, now_ts: u64) -> Result<()> {
        if self.turso_only {
            return self.turso.enqueue_player_write_behind(working, now_ts);
        }
        self.turso.upsert_player(working, now_ts)?;
        if let Some(ref mut wal) = self.wal {
            wal.append(now_ts, WalOp::UpsertPlayer(Box::new(working.clone())))?;
        }
        self.write_player_snapshot(working)?;
        self.maybe_auto_compact_wal(now_ts)?;
        Ok(())
    }

    /// Mutates a player's active realm directly **in-place** with zero `PlayerProfile::clone()`
    /// and zero equality diffing. Use for infallible writebacks (e.g., gameplay engine sync)
    /// where the closure cannot return `Err` and rollback is unnecessary.
    pub fn mutate_player_in_place_in_realm<R, F>(
        &mut self,
        uid: u64,
        realm: Realm,
        now_ts: u64,
        f: F,
    ) -> Result<R>
    where
        F: FnOnce(&mut PlayerProfile) -> R,
    {
        let (out, old_pid, new_pid) = {
            let player = self
                .players
                .get_mut(&uid)
                .ok_or(PlayerError::CharacterNotFound(uid))?;
            let old_pid = player.pid.clone();
            let prev_rev = player.revision;
            let prev_tm_rev = player.tm_profile.as_ref().map(|tm| tm.revision);
            let target = project_realm_mut(player, realm)?;
            let out = f(target);
            finalize_realm_revision(player, realm, prev_rev, prev_tm_rev);
            let new_pid = player.pid.clone();
            (out, old_pid, new_pid)
        };

        if old_pid != new_pid {
            self.reconcile_pid_index_after_change(uid, &old_pid, &new_pid);
        }

        if self.turso_only {
            if let Some(player) = self.players.get(&uid) {
                self.turso.enqueue_player_write_behind(player, now_ts)?;
            }
        } else if let Some(player_snapshot) = self.players.get(&uid).cloned() {
            self.persist_single_player(&player_snapshot, now_ts)?;
        }
        Ok(out)
    }

    pub fn mutate_player_in_place<R, F>(&mut self, uid: u64, now_ts: u64, f: F) -> Result<R>
    where
        F: FnOnce(&mut PlayerProfile) -> R,
    {
        self.mutate_player_in_place_in_realm(uid, Realm::from_is_tm(self.tm_scope), now_ts, f)
    }

    pub fn mutate_player_in_realm<R, F>(
        &mut self,
        uid: u64,
        realm: Realm,
        now_ts: u64,
        f: F,
    ) -> Result<R>
    where
        F: FnOnce(&mut PlayerProfile) -> Result<R>,
    {
        // Fast path for TimeMachine realm: clone and diff ONLY `tm_profile`, never the Mainline container.
        if realm == Realm::TimeMachine && uid < 1_000_000_000 {
            let (mut tm_working, prev_rev, prev_tm_rev) = {
                let existing = self
                    .players
                    .get(&uid)
                    .ok_or(PlayerError::CharacterNotFound(uid))?;
                let tm = existing
                    .tm_profile
                    .as_deref()
                    .ok_or(PlayerError::TmUserNotCreated(uid))?;
                (tm.clone(), existing.revision, tm.revision)
            };
            let out = f(&mut tm_working)?;
            if self
                .players
                .get(&uid)
                .and_then(|ex| ex.tm_profile.as_deref())
                .is_some_and(|ex_tm| ex_tm == &tm_working)
            {
                return Ok(out);
            }
            if tm_working.revision <= prev_tm_rev {
                tm_working.revision = prev_tm_rev + 1;
            }
            if self.turso_only {
                if let Some(existing) = self.players.get_mut(&uid) {
                    existing.tm_profile = Some(Box::new(tm_working));
                    if existing.revision <= prev_rev {
                        existing.revision = prev_rev + 1;
                    }
                    self.turso.enqueue_player_write_behind(existing, now_ts)?;
                }
            } else {
                let mut updated = self
                    .players
                    .get(&uid)
                    .cloned()
                    .ok_or(PlayerError::CharacterNotFound(uid))?;
                updated.tm_profile = Some(Box::new(tm_working));
                if updated.revision <= prev_rev {
                    updated.revision = prev_rev + 1;
                }
                self.persist_single_player(&updated, now_ts)?;
                self.put_player_in_memory(updated);
            }
            return Ok(out);
        }

        // Mainline realm (or legacy uid >= 1_000_000_000): detach `tm_profile` before cloning so
        // Mainline mutations never clone or diff the TimeMachine sub-profile.
        let (mut working, saved_tm, prev_rev) = {
            let existing = self
                .players
                .get_mut(&uid)
                .ok_or(PlayerError::CharacterNotFound(uid))?;
            let saved_tm = existing.tm_profile.take();
            let prev_rev = existing.revision;
            let working = existing.clone();
            (working, saved_tm, prev_rev)
        };

        let res = f(&mut working);
        let out = match res {
            Ok(val) => val,
            Err(err) => {
                if let Some(existing) = self.players.get_mut(&uid) {
                    existing.tm_profile = saved_tm;
                }
                return Err(err);
            }
        };

        let unchanged = self
            .players
            .get(&uid)
            .is_some_and(|existing| &working == existing);
        if unchanged {
            if let Some(existing) = self.players.get_mut(&uid) {
                existing.tm_profile = saved_tm;
            }
            return Ok(out);
        }

        working.tm_profile = saved_tm;
        if working.revision <= prev_rev {
            working.revision = prev_rev + 1;
        }

        if let Err(err) = self.persist_single_player(&working, now_ts) {
            if let Some(existing) = self.players.get_mut(&uid) {
                existing.tm_profile = working.tm_profile.take();
            }
            return Err(err);
        }
        self.put_player_in_memory(working);
        Ok(out)
    }

    pub fn mutate_player<F, R>(&mut self, uid: u64, now_ts: u64, f: F) -> Result<R>
    where
        F: FnOnce(&mut PlayerProfile) -> Result<R>,
    {
        self.mutate_player_in_realm(uid, Realm::from_is_tm(self.tm_scope), now_ts, f)
    }

    /// Atomically migrates any Time Machine Treasure Box items (`19178..=19181`) stranded in the
    /// Mainline bag into `tm_profile.inventory`. Returns `(main_deltas, tm_deltas)` and is a zero-cost
    /// no-op when `tm_profile` is absent or Mainline holds 0 stranded TM boxes.
    pub fn migrate_stranded_tm_box_items(
        &mut self,
        uid: u64,
        now_ts: u64,
    ) -> Result<(crate::bag::BagDelta, crate::bag::BagDelta)> {
        use crate::bag::BagDelta;
        use crate::mutations::tm_treasure_box::TM_BOX_ITEMS;
        if !self
            .players
            .get(&uid)
            .is_some_and(PlayerProfile::has_stranded_tm_box_items)
        {
            return Ok((BagDelta::new(), BagDelta::new()));
        }
        let (moved, main_deltas) = self.mutate_player_in_realm(uid, Realm::Main, now_ts, |mp| {
            let mut moved = Vec::new();
            let mut deltas = BagDelta::new();
            for &tid in &TM_BOX_ITEMS {
                let qty = mp.inventory.count_by_template(tid).min(u64::from(u32::MAX)) as u32;
                if qty > 0 {
                    let (_, rm_d) = mp.remove_item_by_template_with_delta(tid, qty)?;
                    deltas.merge(rm_d);
                    moved.push((tid, qty));
                }
            }
            Ok((moved, deltas))
        })?;
        if moved.is_empty() {
            return Ok((main_deltas, BagDelta::new()));
        }
        match self.mutate_player_in_realm(uid, Realm::TimeMachine, now_ts, |tp| {
            let mut deltas = BagDelta::new();
            for &(tid, qty) in &moved {
                let (_, add_d) = tp.add_item_with_delta(tid, qty, now_ts)?;
                deltas.merge(add_d);
            }
            Ok(deltas)
        }) {
            Ok(tm_deltas) => Ok((main_deltas, tm_deltas)),
            Err(err) => {
                // Roll back Mainline removal so zero items can ever be lost on TM bag overflow.
                let _ = self.mutate_player_in_realm(uid, Realm::Main, now_ts, |mp| {
                    for &(tid, qty) in &moved {
                        let _ = mp.add_item_with_delta(tid, qty, now_ts)?;
                    }
                    Ok(())
                });
                Err(err)
            }
        }
    }

    pub fn mutate_two_players_in_realm<R, F>(
        &mut self,
        uid_a: u64,
        uid_b: u64,
        realm: Realm,
        now_ts: u64,
        f: F,
    ) -> Result<R>
    where
        F: FnOnce(&mut PlayerProfile, &mut PlayerProfile) -> Result<R>,
    {
        if uid_a == uid_b {
            return Err(PlayerError::InvalidParameter(format!(
                "mutate_two_players_in_realm requires distinct uids (got {uid_a})"
            )));
        }
        let mut working_a = self
            .players
            .get(&uid_a)
            .cloned()
            .ok_or(PlayerError::CharacterNotFound(uid_a))?;
        let mut working_b = self
            .players
            .get(&uid_b)
            .cloned()
            .ok_or(PlayerError::CharacterNotFound(uid_b))?;
        let prev_rev_a = working_a.revision;
        let prev_tm_rev_a = working_a.tm_profile.as_ref().map(|tm| tm.revision);
        let prev_rev_b = working_b.revision;
        let prev_tm_rev_b = working_b.tm_profile.as_ref().map(|tm| tm.revision);

        let out = {
            let target_a = project_realm_mut(&mut working_a, realm)?;
            let target_b = project_realm_mut(&mut working_b, realm)?;
            f(target_a, target_b)?
        };

        let dirty_a = !self.players.get(&uid_a).is_some_and(|ex| &working_a == ex);
        let dirty_b = !self.players.get(&uid_b).is_some_and(|ex| &working_b == ex);
        if !dirty_a && !dirty_b {
            return Ok(out);
        }

        if dirty_a {
            finalize_realm_revision(&mut working_a, realm, prev_rev_a, prev_tm_rev_a);
        }
        if dirty_b {
            finalize_realm_revision(&mut working_b, realm, prev_rev_b, prev_tm_rev_b);
        }

        if self.turso_only {
            if dirty_a {
                self.turso.enqueue_player_write_behind(&working_a, now_ts)?;
            }
            if dirty_b {
                self.turso.enqueue_player_write_behind(&working_b, now_ts)?;
            }
        } else {
            let mut batch_refs = Vec::with_capacity(2);
            if dirty_a {
                batch_refs.push(&working_a);
            }
            if dirty_b {
                batch_refs.push(&working_b);
            }
            self.turso.upsert_players_batch(batch_refs, now_ts)?;

            let mut wal_ops = 0u64;
            if let Some(ref mut wal) = self.wal {
                if dirty_a {
                    wal.append(now_ts, WalOp::UpsertPlayer(Box::new(working_a.clone())))?;
                    wal_ops += 1;
                }
                if dirty_b {
                    wal.append(now_ts, WalOp::UpsertPlayer(Box::new(working_b.clone())))?;
                    wal_ops += 1;
                }
            }
            if dirty_a {
                self.write_player_snapshot(&working_a)?;
            }
            if dirty_b {
                self.write_player_snapshot(&working_b)?;
            }
            self.maybe_auto_compact_wal_ops(now_ts, wal_ops.max(1))?;
        }
        if dirty_a {
            self.put_player_in_memory(working_a);
        }
        if dirty_b {
            self.put_player_in_memory(working_b);
        }
        Ok(out)
    }

    pub fn mutate_players_batch_in_realm<R, F>(
        &mut self,
        uids: &[u64],
        realm: Realm,
        now_ts: u64,
        f: F,
    ) -> Result<R>
    where
        F: FnOnce(&mut [&mut PlayerProfile]) -> Result<R>,
    {
        let mut seen = BTreeSet::new();
        let mut working_list = Vec::with_capacity(uids.len());
        let mut prev_revs = Vec::with_capacity(uids.len());
        for &uid in uids {
            if !seen.insert(uid) {
                return Err(PlayerError::InvalidParameter(format!(
                    "mutate_players_batch_in_realm requires distinct uids (duplicate {uid})"
                )));
            }
            let w = self
                .players
                .get(&uid)
                .cloned()
                .ok_or(PlayerError::CharacterNotFound(uid))?;
            prev_revs.push((w.revision, w.tm_profile.as_ref().map(|tm| tm.revision)));
            working_list.push(w);
        }

        let out = {
            let mut targets = Vec::with_capacity(working_list.len());
            for w in &mut working_list {
                targets.push(project_realm_mut(w, realm)?);
            }
            f(&mut targets)?
        };

        let mut dirty_indices = Vec::new();
        for (idx, w) in working_list.iter_mut().enumerate() {
            let uid = w.uid;
            if !self.players.get(&uid).is_some_and(|ex| w == ex) {
                let (prev_rev, prev_tm_rev) = prev_revs[idx];
                finalize_realm_revision(w, realm, prev_rev, prev_tm_rev);
                dirty_indices.push(idx);
            }
        }
        if dirty_indices.is_empty() {
            return Ok(out);
        }

        if self.turso_only {
            for &idx in &dirty_indices {
                self.turso
                    .enqueue_player_write_behind(&working_list[idx], now_ts)?;
            }
        } else {
            self.turso.upsert_players_batch(
                dirty_indices.iter().map(|&idx| &working_list[idx]),
                now_ts,
            )?;

            let mut wal_ops = 0u64;
            if let Some(ref mut wal) = self.wal {
                for &idx in &dirty_indices {
                    wal.append(
                        now_ts,
                        WalOp::UpsertPlayer(Box::new(working_list[idx].clone())),
                    )?;
                    wal_ops += 1;
                }
            }
            for &idx in &dirty_indices {
                self.write_player_snapshot(&working_list[idx])?;
            }
            self.maybe_auto_compact_wal_ops(now_ts, wal_ops.max(1))?;
        }
        let dirty_mask: BTreeSet<usize> = dirty_indices.into_iter().collect();
        for (idx, w) in working_list.into_iter().enumerate() {
            if dirty_mask.contains(&idx) {
                self.put_player_in_memory(w);
            }
        }
        Ok(out)
    }

    pub fn mutate_players_batch<R, F>(&mut self, uids: &[u64], now_ts: u64, f: F) -> Result<R>
    where
        F: FnOnce(&mut [&mut PlayerProfile]) -> Result<R>,
    {
        self.mutate_players_batch_in_realm(uids, Realm::from_is_tm(self.tm_scope), now_ts, f)
    }
}
