use std::collections::{BTreeMap, BTreeSet};

use super::{
    per_add_affix, per_final_affix, percent_final_affix, AttrMap, AuthenticGameDb, EquipStatRow,
    EquippedItemInput, HeroCalcInput, HeroCombatStats, SquadCalcInput, SquadCalcOutput,
    ATTR_INLINE_CAP, COMBAT_KEY_LIST, MAX_SQUAD_CACHE_ENTRIES,
};

impl AttrMap {
    #[inline]
    pub(super) const fn new() -> Self {
        Self {
            inline: [0.0; ATTR_INLINE_CAP],
            max_inline: 0,
            overflow: None,
        }
    }

    #[inline]
    fn for_each_nonzero(&self, mut f: impl FnMut(u16, f64)) {
        let upper = usize::from(self.max_inline);
        for (idx, &val) in self.inline[..=upper].iter().enumerate().skip(1) {
            if val != 0.0 {
                f(idx as u16, val);
            }
        }
        if let Some(ov) = &self.overflow {
            for (&k, &v) in ov {
                if v != 0.0 {
                    f(k, v);
                }
            }
        }
    }

    #[inline]
    pub(super) fn merge_from(&mut self, other: &Self) {
        self.merge_scaled(other, 1.0);
    }

    #[inline]
    fn merge_scaled(&mut self, other: &Self, scale: f64) {
        if scale == 0.0 {
            return;
        }
        let upper = usize::from(other.max_inline);
        if upper > 0 {
            for idx in 1..=upper {
                let v = other.inline[idx];
                if v != 0.0 {
                    self.inline[idx] += v * scale;
                }
            }
            if other.max_inline > self.max_inline {
                self.max_inline = other.max_inline;
            }
        }
        if let Some(ov) = &other.overflow {
            for (&k, &v) in ov {
                add_attr(self, k, v * scale);
            }
        }
    }
}

struct ActiveHtidSet {
    inline: [u32; 32],
    len: usize,
    overflow: Option<BTreeSet<u32>>,
}

impl ActiveHtidSet {
    #[inline]
    const fn new() -> Self {
        Self {
            inline: [0; 32],
            len: 0,
            overflow: None,
        }
    }

    #[inline]
    fn insert(&mut self, htid: u32) {
        if htid == 0 || self.contains(htid) {
            return;
        }
        if self.len < self.inline.len() {
            self.inline[self.len] = htid;
            self.len += 1;
        } else {
            self.overflow.get_or_insert_with(BTreeSet::new).insert(htid);
        }
    }

    #[inline]
    fn contains(&self, htid: u32) -> bool {
        self.inline[..self.len].contains(&htid)
            || self.overflow.as_ref().is_some_and(|ov| ov.contains(&htid))
    }
}

type TeamAuraList<'a> = Vec<(u8, &'a [(u16, i64)])>;

#[inline]
pub(super) fn add_attr(map: &mut AttrMap, affix: u16, val: f64) {
    if affix == 0 || val == 0.0 {
        return;
    }
    let idx = usize::from(affix);
    if idx < ATTR_INLINE_CAP {
        map.inline[idx] += val;
        if affix > map.max_inline {
            map.max_inline = affix;
        }
    } else {
        *map.overflow
            .get_or_insert_with(BTreeMap::new)
            .entry(affix)
            .or_insert(0.0) += val;
    }
}

#[inline]
fn add_pairs_scaled(map: &mut AttrMap, pairs: &[(u16, i64)], scale: f64) {
    if scale == 0.0 {
        return;
    }
    for &(k, v) in pairs {
        add_attr(map, k, (v as f64) * scale);
    }
}

#[inline]
pub(super) fn get_attr(map: &AttrMap, affix: u16) -> f64 {
    let idx = usize::from(affix);
    if idx < ATTR_INLINE_CAP {
        map.inline[idx]
    } else {
        map.overflow
            .as_ref()
            .and_then(|ov| ov.get(&affix).copied())
            .unwrap_or(0.0)
    }
}

impl AuthenticGameDb {
    /// Stores the latest authoritative equipment/support snapshot computed by `PlayerProfile`
    /// so `GameplayEngine` and `CombatUnit` stay 100% synchronized across `bridge.rs`.
    pub fn cache_player_squad_input(&self, uid: u64, is_tm: bool, input: SquadCalcInput) {
        if uid == 0 {
            return;
        }
        if let Ok(mut guard) = self.squad_cache.write() {
            if guard.len() >= MAX_SQUAD_CACHE_ENTRIES && !guard.contains_key(&(uid, is_tm)) {
                let evict_n = (MAX_SQUAD_CACHE_ENTRIES / 10).max(1);
                for _ in 0..evict_n {
                    if guard.pop_first().is_none() {
                        break;
                    }
                }
            }
            guard.insert((uid, is_tm), input);
        }
    }

    pub fn cached_player_squad_input(&self, uid: u64, is_tm: bool) -> Option<SquadCalcInput> {
        if uid == 0 {
            return None;
        }
        self.squad_cache.read().ok()?.get(&(uid, is_tm)).cloned()
    }

    /// Computes standalone 4-layer stats & fight force for a single hero (with any inline items).
    pub fn compute_single_hero(&self, hero: &HeroCalcInput, is_tm: bool) -> HeroCombatStats {
        let mut squad = SquadCalcInput {
            is_tm,
            ..SquadCalcInput::default()
        };
        squad.slots[0] = Some(hero.clone());
        self.compute_squad(&squad)
            .slot_stats
            .into_iter()
            .next()
            .flatten()
            .unwrap_or_else(|| HeroCombatStats {
                hid: hero.hid,
                htid: hero.htid,
                slot: 1,
                atk_type: 1,
                quality: 4,
                star_lv: 4,
                max_hp: 400,
                gen_atk: 40,
                effective_atk: 40,
                pdef: 15,
                mdef: 15,
                speed: 100,
                hit: 10_000,
                crit: 500,
                raw_fc: 9_500_000.0,
                fight_force: 950,
                ..HeroCombatStats::default()
            })
    }

    #[inline]
    fn apply_gift<'a>(
        &'a self,
        gift_id: u32,
        self_map: &mut AttrMap,
        team_auras: Option<&mut TeamAuraList<'a>>,
    ) {
        if let Some(g) = self.gifts.get(&gift_id) {
            add_pairs_scaled(self_map, &g.attri_ids, 1.0);
            if g.add_all_type > 0 && !g.add_all_attri.is_empty() {
                if let Some(auras) = team_auras {
                    auras.push((g.add_all_type, g.add_all_attri.as_slice()));
                }
            }
        }
    }

    #[inline]
    fn apply_gift_thresholds<'a>(
        &'a self,
        gifts: &[(u32, u32)],
        achieved: u32,
        target_map: &mut AttrMap,
        mut team_auras: Option<&mut TeamAuraList<'a>>,
    ) {
        for &(req_lv, gid) in gifts {
            if achieved >= req_lv {
                self.apply_gift(gid, target_map, team_auras.as_deref_mut());
            }
        }
    }

    fn compute_hero_self_attrs<'a>(
        &'a self,
        hero: &HeroCalcInput,
        is_tm: bool,
        active_hero_htids: &ActiveHtidSet,
        mut team_auras: Option<&mut TeamAuraList<'a>>,
    ) -> (AttrMap, u8, u8, u8) {
        let mut out = AttrMap::new();
        let Some(row) = self.hero_row(hero.htid, is_tm) else {
            let lv = f64::from(hero.level.max(1) - 1);
            add_attr(&mut out, 1, 400.0 + 30.0 * lv);
            add_attr(&mut out, 9, 40.0 + 3.0 * lv);
            add_attr(&mut out, 4, 15.0 + lv);
            add_attr(&mut out, 5, 15.0 + lv);
            return (out, 1, 4, 4);
        };

        // 1. StarInfo (`hero_star_level` + each individual `hero_star_pos` node!)
        let mut star_grow = AttrMap::new();
        let mut star_basis_bp = AttrMap::new();
        let star_lv = hero.hero_star_level.max(1);
        let star_pos = hero.hero_star_pos;
        if let Some(nodes) = self.destiny_by_group.get(&row.destiny_group) {
            for node in nodes {
                let mut g = star_lv;
                if node.position > star_pos {
                    g = g.saturating_sub(1);
                }
                if g > 0 {
                    let (g1, g2) = if g > 100 { (100, g - 100) } else { (g, 0) };
                    add_pairs_scaled(&mut star_grow, &node.grow_attrs, f64::from(g1));
                    if g2 > 0 {
                        add_pairs_scaled(&mut star_grow, &node.grow_attrs2, f64::from(g2));
                    }
                    add_pairs_scaled(
                        &mut star_basis_bp,
                        &node.grow_basis_attrs,
                        f64::from(g1 + g2),
                    );
                }
            }
        }
        let completed_star_cycles = if star_pos >= 8 {
            star_lv
        } else {
            star_lv.saturating_sub(1)
        };
        self.apply_gift_thresholds(
            &row.destiny_gifts,
            completed_star_cycles,
            &mut star_grow,
            team_auras.as_deref_mut(),
        );

        // 2. Hero base + level grow + evolve progress + upgrade, scaled by StarInfo basis %
        let mut base_pool = AttrMap::new();
        let lv_m1 = f64::from(hero.level.max(1) - 1);
        let ev = f64::from(hero.evolve_level);
        let up = f64::from(hero.upgrade_level);
        add_pairs_scaled(&mut base_pool, &row.base_attrs, 1.0);
        add_pairs_scaled(&mut base_pool, &row.grow_attrs, lv_m1);
        add_pairs_scaled(&mut base_pool, &row.progress_attrs, ev);
        if up > 0.0 {
            add_pairs_scaled(&mut base_pool, &row.upgrade_base, 1.0);
            add_pairs_scaled(&mut base_pool, &row.upgrade_grow, up);
        }
        base_pool.for_each_nonzero(|k, v| {
            let basis_mult = 1.0 + get_attr(&star_basis_bp, k) / 10_000.0;
            add_attr(&mut out, k, v * basis_mult);
        });
        out.merge_from(&star_grow);

        // 3. Evolve / Awake / Gold herogifts
        self.apply_gift_thresholds(
            &row.evolve_gifts,
            hero.evolve_level,
            &mut out,
            team_auras.as_deref_mut(),
        );
        self.apply_gift_thresholds(
            &row.awake_gifts,
            hero.awake_rank,
            &mut out,
            team_auras.as_deref_mut(),
        );
        self.apply_gift_thresholds(&row.gold_gifts, hero.gold_rank, &mut out, team_auras);

        // 3b. Sub-tier & high-quality promotion bonuses (`awake_level`, `gold_level`, dark..iron gold ranks)
        let sub_tier_bp = f64::from(hero.awake_level) * 150.0 + f64::from(hero.gold_level) * 200.0;
        let high_rank_bp = f64::from(hero.dark_gold_rank) * 800.0
            + f64::from(hero.purple_gold_rank) * 1_100.0
            + f64::from(hero.color_gold_rank) * 1_500.0
            + f64::from(hero.nirvana_gold_rank) * 2_000.0
            + f64::from(hero.gild_gold_rank) * 2_600.0
            + f64::from(hero.iron_gold_rank) * 3_400.0;
        let total_tier_bp = sub_tier_bp + high_rank_bp;
        if total_tier_bp > 0.0 {
            add_attr(&mut out, 11, total_tier_bp);
            add_attr(&mut out, 19, total_tier_bp);
            add_attr(&mut out, 14, total_tier_bp);
            add_attr(&mut out, 15, total_tier_bp);
        }

        // 4. Hero Wash & Hero Skin (`dress_hero.db`)
        add_pairs_scaled(&mut out, &hero.wash_attrs, 1.0);
        if hero.dress_id > 0 {
            if let Some(dh) = self.dress_heroes.get(&hero.dress_id) {
                add_pairs_scaled(&mut out, &dh.base_attr, 1.0);
                add_pairs_scaled(&mut out, &dh.per_attr, 1.0);
            }
        }

        // 5. Unions (`hero_union.db`: hero bonds + equipped arm/treasure/godarm bonds)
        let hero_proto = crate::hero_skills::hero_skill_entry_by_htid(hero.htid)
            .map_or(hero.htid, |e| e.prototype_htid);
        for &uid in &row.union_ids {
            let Some(u) = self.unions.get(&uid) else {
                continue;
            };
            let active = match u.union_type {
                1 | 4 => {
                    !u.use_ids.is_empty()
                        && u.use_ids.iter().all(|&req_h| {
                            req_h == hero.htid
                                || req_h == hero_proto
                                || active_hero_htids.contains(req_h)
                        })
                }
                2 | 3 => u.use_ids.iter().any(|&req_t| {
                    req_t > 0
                        && hero
                            .arms
                            .iter()
                            .chain(hero.extra_equips.iter())
                            .any(|a| a.item_template_id == req_t)
                }),
                _ => false,
            };
            if active {
                add_pairs_scaled(&mut out, &u.attributes, 1.0);
            }
        }

        (out, row.atk_type, row.quality, row.star_lv)
    }

    fn apply_arm_suit_bonuses(
        &self,
        arm_subslots: &[Option<(&EquippedItemInput, &EquipStatRow)>; 4],
        out: &mut AttrMap,
    ) {
        let mut suit_counts = [(0u32, 0u8); 4];
        let mut suit_len = 0usize;
        let mut has_high_suit = false;

        for (_, erow) in arm_subslots.iter().flatten() {
            if erow.suit_id > 0 {
                if let Some(existing) = suit_counts[..suit_len]
                    .iter_mut()
                    .find(|(sid, _)| *sid == erow.suit_id)
                {
                    existing.1 += 1;
                } else {
                    suit_counts[suit_len] = (erow.suit_id, 1);
                    suit_len += 1;
                }
            }
            if erow.quality >= 9
                && (erow.gg_suit > 0 || erow.tg_suit > 0 || erow.cg_suit > 0 || erow.pg_suit > 0)
            {
                has_high_suit = true;
            }
        }

        suit_counts[..suit_len].sort_unstable_by_key(|&(sid, _)| sid);
        for &(sid, cnt) in &suit_counts[..suit_len] {
            if let Some(srow) = self.suits.get(&sid) {
                for (idx, &req) in srow.lock_nums.iter().enumerate().take(4) {
                    if cnt >= req {
                        add_pairs_scaled(out, &srow.ast_attrs[idx], 1.0);
                    }
                }
            }
        }

        if !has_high_suit {
            return;
        }

        let mut high_suits: BTreeMap<u8, BTreeMap<u32, (u8, u8)>> = BTreeMap::new();
        for (_, erow) in arm_subslots.iter().flatten() {
            let high_suit_id = match erow.quality {
                12.. => erow.gg_suit,
                11 => erow.tg_suit,
                10 => erow.cg_suit,
                9 => erow.pg_suit,
                _ => 0,
            };
            if high_suit_id > 0 {
                let grp = erow.suit_confort_grp.max(1);
                let lv = erow.suit_confort_lv.max(1);
                high_suits
                    .entry(grp)
                    .or_default()
                    .entry(high_suit_id)
                    .or_insert((0, lv))
                    .0 += 1;
            }
        }
        for grp_map in high_suits.values() {
            let mut tier_best: [Option<(u32, u8)>; 5] = [None; 5];
            for (&sid, &(cnt, lv)) in grp_map {
                let mut compat_cnt = cnt;
                for &(other_cnt, other_lv) in grp_map.values() {
                    if other_lv > lv {
                        compat_cnt = compat_cnt.saturating_add(other_cnt);
                    }
                }
                let slot_k = usize::from(compat_cnt.min(4));
                if slot_k > 0 && tier_best[slot_k].is_none_or(|(_, prev_lv)| prev_lv < lv) {
                    tier_best[slot_k] = Some((sid, lv));
                }
            }
            for q in (1..=3).rev() {
                if tier_best[q].is_none() {
                    tier_best[q] = tier_best[q + 1];
                }
            }
            for (count_t, best_opt) in tier_best.iter().enumerate().take(5).skip(1) {
                if let Some((sid, _)) = *best_opt {
                    if let Some(srow) = self.suits.get(&sid) {
                        for (idx, &req) in srow.lock_nums.iter().enumerate().take(4) {
                            if usize::from(req) == count_t {
                                add_pairs_scaled(out, &srow.ast_attrs[idx], 1.0);
                            }
                        }
                    }
                }
            }
        }
    }

    fn apply_subslot_masters(
        &self,
        subslots: &[Option<(&EquippedItemInput, &EquipStatRow)>],
        reinf_master_id: u32,
        prog_master_id: u32,
        out: &mut AttrMap,
    ) {
        if subslots.iter().all(Option::is_some) {
            let min_reinf = subslots
                .iter()
                .flatten()
                .map(|(it, _)| it.reinforce_level.max(1))
                .min()
                .unwrap_or(1);
            let min_prog = subslots
                .iter()
                .flatten()
                .map(|(it, _)| it.progress_level)
                .min()
                .unwrap_or(0);
            self.apply_lv_up_master(reinf_master_id, min_reinf, out);
            self.apply_lv_up_master(prog_master_id, min_prog, out);
        }
    }

    fn compute_slot_equip_attrs<'a>(
        &'a self,
        hero: &HeroCalcInput,
        team_auras: &mut TeamAuraList<'a>,
    ) -> AttrMap {
        let mut out = AttrMap::new();
        let mut arm_subslots: [Option<(&EquippedItemInput, &EquipStatRow)>; 4] = [None; 4];
        let mut treasure_subslots: [Option<(&EquippedItemInput, &EquipStatRow)>; 2] = [None; 2];

        for item in &hero.arms {
            add_pairs_scaled(&mut out, &item.wash_attrs, 1.0);
            for &gtid in &item.gem_tids {
                if let Some(gem) = self.equips.get(&gtid) {
                    add_pairs_scaled(&mut out, &gem.base_attrs, 1.0);
                }
            }
            let Some(erow) = self.equips.get(&item.item_template_id) else {
                continue;
            };
            match erow.kind {
                1..=3 => {
                    if erow.kind == 1 {
                        let idx = if (1..=4).contains(&item.subslot) {
                            (item.subslot - 1) as usize
                        } else if (1..=4).contains(&erow.sub_type) {
                            (erow.sub_type - 1) as usize
                        } else {
                            0
                        };
                        arm_subslots[idx] = Some((item, erow));
                    } else if erow.kind == 2 {
                        let idx = usize::from(item.subslot == 6 || erow.sub_type == 6);
                        treasure_subslots[idx] = Some((item, erow));
                    }
                    let reinf = f64::from(item.reinforce_level.max(1) - 1);
                    let prog = f64::from(item.progress_level);
                    add_pairs_scaled(&mut out, &erow.base_attrs, 1.0);
                    add_pairs_scaled(&mut out, &erow.grow_attrs, reinf);
                    add_pairs_scaled(&mut out, &erow.progress_attrs, prog);
                    if item.star_level > 0 {
                        if erow.kind == 1 {
                            for &(k, v) in erow.star_attrs.iter().take(item.star_level as usize) {
                                add_attr(&mut out, k, v as f64);
                            }
                        } else {
                            add_pairs_scaled(
                                &mut out,
                                &erow.star_attrs,
                                f64::from(item.star_level),
                            );
                        }
                    }
                    if erow.kind <= 2 {
                        self.apply_gift_thresholds(
                            &erow.strength_gifts,
                            item.reinforce_level,
                            &mut out,
                            Some(team_auras),
                        );
                    }
                    self.apply_gift_thresholds(
                        &erow.advanced_gifts,
                        item.progress_level,
                        &mut out,
                        Some(team_auras),
                    );
                }
                4 => {
                    let reinf = f64::from(item.reinforce_level.max(1) - 1);
                    let prog = f64::from(item.progress_level.saturating_sub(1));
                    add_pairs_scaled(&mut out, &erow.base_attrs, 1.0);
                    add_pairs_scaled(&mut out, &erow.grow_attrs, reinf);
                    add_pairs_scaled(&mut out, &erow.progress_attrs, prog);
                    add_pairs_scaled(&mut out, &erow.star_attrs, f64::from(item.break_level));
                }
                5 => {
                    let upg = item.upgrade_level.saturating_add(item.progress_level);
                    add_pairs_scaled(&mut out, &erow.base_attrs, 1.0);
                    add_pairs_scaled(&mut out, &erow.grow_attrs, f64::from(upg));
                    self.apply_gift_thresholds(
                        &erow.strength_gifts,
                        upg,
                        &mut out,
                        Some(team_auras),
                    );
                }
                _ => {
                    let reinf = f64::from(item.reinforce_level.max(1) - 1);
                    add_pairs_scaled(&mut out, &erow.base_attrs, 1.0);
                    add_pairs_scaled(&mut out, &erow.grow_attrs, reinf);
                }
            }
        }

        self.apply_arm_suit_bonuses(&arm_subslots, &mut out);
        self.apply_subslot_masters(&arm_subslots, 1, 2, &mut out);
        self.apply_subslot_masters(&treasure_subslots, 3, 4, &mut out);

        for sp in &hero.spirits {
            if let Some(erow) = self.equips.get(&sp.item_template_id) {
                let reinf = f64::from(sp.reinforce_level.max(1) - 1);
                let prog = sp.progress_level;
                let mut sp_map = AttrMap::new();
                add_pairs_scaled(&mut sp_map, &erow.base_attrs, 1.0);
                add_pairs_scaled(&mut sp_map, &erow.grow_attrs, reinf);
                add_pairs_scaled(&mut sp_map, &erow.progress_attrs, f64::from(prog));
                if prog > 0 && !erow.star_attrs.is_empty() {
                    let mut per_bp = AttrMap::new();
                    for &(k, v) in erow.star_attrs.iter().take(prog as usize) {
                        add_attr(&mut per_bp, k, v as f64);
                    }
                    sp_map.for_each_nonzero(|k, v| {
                        let mult = 1.0 + get_attr(&per_bp, k) / 10_000.0;
                        add_attr(&mut out, k, v * mult);
                    });
                } else {
                    out.merge_from(&sp_map);
                }
            }
        }

        for ex in &hero.extra_equips {
            add_pairs_scaled(&mut out, &ex.wash_attrs, 1.0);
            if let Some(erow) = self.equips.get(&ex.item_template_id) {
                let lv = ex.upgrade_level.max(ex.reinforce_level.saturating_sub(1));
                add_pairs_scaled(&mut out, &erow.base_attrs, 1.0);
                add_pairs_scaled(&mut out, &erow.grow_attrs, f64::from(lv));
                add_pairs_scaled(&mut out, &erow.progress_attrs, f64::from(ex.progress_level));
            }
        }

        out
    }

    fn apply_lv_up_master(&self, master_id: u32, achieved_lv: u32, out: &mut AttrMap) {
        if let Some(tiers) = self.lv_up_masters.get(&master_id) {
            let mut best: Option<&[(u16, i64)]> = None;
            for (req_lv, pairs) in tiers {
                if achieved_lv >= *req_lv {
                    best = Some(pairs.as_slice());
                } else {
                    break;
                }
            }
            if let Some(pairs) = best {
                add_pairs_scaled(out, pairs, 1.0);
            }
        }
    }

    fn compute_animal_attrs_and_fc<'a>(
        &'a self,
        animal: &EquippedItemInput,
        team_attrs: &mut AttrMap,
        team_auras: &mut TeamAuraList<'a>,
    ) -> f64 {
        let Some(erow) = self.equips.get(&animal.item_template_id) else {
            return 0.0;
        };
        let reinf = f64::from(animal.reinforce_level.max(1) - 1);
        let star = f64::from(animal.star_level);
        let mut a_map = AttrMap::new();
        add_pairs_scaled(&mut a_map, &erow.base_attrs, 1.0);
        add_pairs_scaled(&mut a_map, &erow.grow_attrs, reinf);
        if star > 0.0 {
            let star_mult = if erow.kind == 8 { star } else { reinf * star };
            add_pairs_scaled(&mut a_map, &erow.star_attrs, star_mult);
        }

        let mut raw_fc = 0.0;
        for &k in &COMBAT_KEY_LIST {
            let i_val = get_attr(&a_map, k);
            let j_mult = 1.0 + per_add_affix(k).map_or(0.0, |pk| get_attr(&a_map, pk) / 10_000.0);
            let k_final = per_final_affix(k).map_or(0.0, |fk| get_attr(&a_map, fk));
            let n = i_val * j_mult + k_final;
            if n != 0.0 {
                raw_fc += n * (self.combat_weight(k) as f64);
            }
        }

        let prog = animal.progress_level;
        if erow.kind == 8 {
            team_attrs.merge_from(&a_map);
            for &(req_star, gid) in &erow.advanced_gifts {
                if animal.star_level == req_star {
                    self.apply_gift(gid, team_attrs, Some(team_auras));
                }
            }
        } else {
            if prog > 0 {
                add_pairs_scaled(team_attrs, &erow.progress_attrs, f64::from(prog));
            }
            let rate_bp: i64 = erow
                .attr_rates
                .iter()
                .filter(|&&(req_lv, _)| prog >= req_lv)
                .map(|&(_, rt)| rt)
                .sum();
            if rate_bp > 0 {
                team_attrs.merge_scaled(&a_map, (rate_bp as f64) / 10_000.0);
            }
            self.apply_gift_thresholds(&erow.strength_gifts, prog, team_attrs, Some(team_auras));
        }
        raw_fc
    }

    /// Computes complete 4-layer attributes and DB-authentic `fight_force` for a 6-slot squad.
    pub fn compute_squad(&self, squad: &SquadCalcInput) -> SquadCalcOutput {
        let mut active_htids = ActiveHtidSet::new();
        let mut insert_hero_and_proto = |htid: u32| {
            if htid == 0 {
                return;
            }
            active_htids.insert(htid);
            if let Some(entry) = crate::hero_skills::hero_skill_entry_by_htid(htid) {
                if entry.prototype_htid > 0 && entry.prototype_htid != htid {
                    active_htids.insert(entry.prototype_htid);
                }
            }
        };
        for h in squad.slots.iter().flatten() {
            if h.hid > 0 && h.htid > 0 {
                insert_hero_and_proto(h.htid);
            }
        }
        for &p_htid in &squad.partner_htids {
            insert_hero_and_proto(p_htid);
        }
        for (_, bh, _) in &squad.buddies {
            if bh.hid > 0 && bh.htid > 0 {
                insert_hero_and_proto(bh.htid);
            }
        }

        let mut team_attrs = AttrMap::new();
        let mut protag_only_attrs = AttrMap::new();
        let mut team_auras: TeamAuraList<'_> = Vec::new();

        if squad.astrolabe_max_node > 0 {
            for (&nid, pairs) in &self.destiny_nodes {
                if nid <= squad.astrolabe_max_node {
                    add_pairs_scaled(&mut team_attrs, pairs, 1.0);
                }
            }
        }
        if !squad.extra_team_attrs.is_empty() {
            add_pairs_scaled(&mut team_attrs, &squad.extra_team_attrs, 1.0);
        }

        for &(fid, dress_lv) in &squad.fashions {
            if let Some(f) = self.fashions.get(&fid) {
                let lv_m1 = f64::from(dress_lv.max(1) - 1);
                add_pairs_scaled(&mut protag_only_attrs, &f.base_attr, 1.0);
                add_pairs_scaled(&mut protag_only_attrs, &f.grow_attr, lv_m1);
                self.apply_gift_thresholds(
                    &f.strength_gifts,
                    dress_lv,
                    &mut protag_only_attrs,
                    Some(&mut team_auras),
                );
            }
        }

        for &(buddy_slot, ref buddy_hero, buddy_lv) in &squad.buddies {
            if buddy_hero.hid == 0 || buddy_hero.htid == 0 {
                continue;
            }
            let Some(brow) = self.buddies.get(&u32::from(buddy_slot)) else {
                continue;
            };
            let mut pct_map = AttrMap::new();
            add_pairs_scaled(&mut pct_map, &brow.base_pct, 1.0);
            for &up_id in brow.upgrade_ids.iter().take(buddy_lv as usize) {
                if let Some(urow) = self.buddy_upgrades.get(&up_id) {
                    if buddy_lv >= urow.lv {
                        add_pairs_scaled(&mut pct_map, &urow.plus_pct, 1.0);
                    }
                }
            }
            let (b_self, _, _, _) =
                self.compute_hero_self_attrs(buddy_hero, squad.is_tm, &active_htids, None);
            pct_map.for_each_nonzero(|k, bp| {
                let r = bp / 10_000.0;
                let s = get_attr(&b_self, k);
                let u = 1.0 + per_add_affix(k).map_or(0.0, |pk| get_attr(&b_self, pk) / 10_000.0);
                add_attr(&mut team_attrs, k, (s * u) * r);
            });
        }

        let mut god_animal_raw_fc = 0.0;
        for ga in &squad.god_animals {
            god_animal_raw_fc +=
                self.compute_animal_attrs_and_fc(ga, &mut team_attrs, &mut team_auras);
        }
        let mut top_animal_raw_fc = 0.0;
        if !squad.is_tm {
            for ta in &squad.top_animals {
                top_animal_raw_fc +=
                    self.compute_animal_attrs_and_fc(ta, &mut team_attrs, &mut team_auras);
            }
        }

        let mut per_slot_pools: [Option<(AttrMap, u8, u8, u8)>; 6] =
            [None, None, None, None, None, None];
        for (idx, slot_opt) in squad.slots.iter().enumerate() {
            let Some(hero) = slot_opt.as_ref().filter(|h| h.hid > 0 && h.htid > 0) else {
                continue;
            };
            let (mut h_map, atk_type, quality, star_lv) = self.compute_hero_self_attrs(
                hero,
                squad.is_tm,
                &active_htids,
                Some(&mut team_auras),
            );
            let eq_map = self.compute_slot_equip_attrs(hero, &mut team_auras);
            h_map.merge_from(&eq_map);
            per_slot_pools[idx] = Some((h_map, atk_type, quality, star_lv));
        }

        let mut slot_stats: [Option<HeroCombatStats>; 6] = [None, None, None, None, None, None];
        let mut sum_hero_raw_fc = 0.0;

        for (idx, (hero_opt, pool_slot)) in squad
            .slots
            .iter()
            .zip(per_slot_pools.iter_mut())
            .enumerate()
        {
            let (Some(hero), Some((mut tot, atk_type, quality, star_lv))) =
                (hero_opt, pool_slot.take())
            else {
                continue;
            };
            tot.merge_from(&team_attrs);
            if hero.is_protagonist {
                tot.merge_from(&protag_only_attrs);
            }
            for &(aura_type, pairs) in &team_auras {
                let matches_target = match aura_type {
                    1 => true,
                    2 => hero.country == 1,
                    3 => hero.country == 2,
                    4 => hero.country == 3,
                    5 => hero.country == 4,
                    6 => hero.sex == 2,
                    7 => hero.sex == 1,
                    _ => false,
                };
                if matches_target {
                    add_pairs_scaled(&mut tot, pairs, 1.0);
                }
            }

            let eval_4layer = |c: u16| -> f64 {
                let o = get_attr(&tot, c);
                let q = 1.0 + per_add_affix(c).map_or(0.0, |n| get_attr(&tot, n) / 10_000.0);
                let s = per_final_affix(c).map_or(0.0, |t| get_attr(&tot, t));
                let v = 1.0 + percent_final_affix(c).map_or(0.0, |w| get_attr(&tot, w) / 10_000.0);
                (o * q + s) * v
            };

            let mut raw_fc = 0.0;
            for &k in &COMBAT_KEY_LIST {
                let raw_val = eval_4layer(k);
                if raw_val != 0.0 {
                    raw_fc += raw_val * (self.combat_weight(k) as f64);
                }
            }
            sum_hero_raw_fc += raw_fc;

            let max_hp = (eval_4layer(1).floor() as i64).max(1);
            let phy_atk = eval_4layer(2).floor() as i64;
            let mag_atk = eval_4layer(3).floor() as i64;
            let gen_atk = eval_4layer(9).floor() as i64;
            let spec_atk = if atk_type == 2 { mag_atk } else { phy_atk };
            let effective_atk = (gen_atk + spec_atk).max(10);
            let pdef = (eval_4layer(4).floor() as i64).max(0);
            let mdef = (eval_4layer(5).floor() as i64).max(0);
            let raw_spd = eval_4layer(10).floor() as i64;
            let speed = if raw_spd > 0 {
                raw_spd
            } else {
                100 + i64::from(quality) * 15 + i64::from(hero.level.max(1)) * 2
            };
            let hit_bonus = (eval_4layer(34) + eval_4layer(81)).floor() as i64;

            *slot_stats.get_mut(idx).unwrap() = Some(HeroCombatStats {
                hid: hero.hid,
                htid: hero.htid,
                slot: (idx + 1) as u8,
                atk_type,
                quality,
                star_lv,
                max_hp,
                phy_atk,
                mag_atk,
                gen_atk,
                effective_atk,
                pdef,
                mdef,
                speed,
                final_dmg: eval_4layer(32).floor() as i64,
                final_avoid: eval_4layer(33).floor() as i64,
                pvp_dmg_bp: eval_4layer(98).floor() as i64,
                pvp_avoid_bp: eval_4layer(99).floor() as i64,
                pve_dmg_bp: eval_4layer(100).floor() as i64,
                pve_avoid_bp: eval_4layer(101).floor() as i64,
                lead: eval_4layer(6).floor() as i64,
                force: eval_4layer(7).floor() as i64,
                intellect: eval_4layer(8).floor() as i64,
                hit: (10_000 + hit_bonus).max(1_000),
                hit_bonus,
                crit: (eval_4layer(35).floor() as i64).max(0),
                parry: (eval_4layer(36).floor() as i64).max(0),
                dodge: (eval_4layer(37).floor() as i64).max(0),
                crit_resist: (eval_4layer(38).floor() as i64).max(0),
                parry_resist: (eval_4layer(39).floor() as i64).max(0),
                parry_undamage_ratio: eval_4layer(40).floor() as i64,
                crit_damage_ratio: eval_4layer(42).floor() as i64,
                final_damage_add: eval_4layer(51).floor() as i64,
                final_undamage_add: eval_4layer(52).floor() as i64,
                new_rage_atk_dmg_add: (eval_4layer(138) + eval_4layer(49)).floor() as i64,
                new_rage_atk_undmg_add: (eval_4layer(139) + eval_4layer(50)).floor() as i64,
                new_com_atk_dmg_add: (eval_4layer(140) + eval_4layer(47)).floor() as i64,
                new_com_atk_undmg_add: (eval_4layer(141) + eval_4layer(48)).floor() as i64,
                angryness_resis: eval_4layer(126).floor() as i64,
                ignore_deduction_blood: eval_4layer(183).floor() as i64,
                immune_ids: Vec::new(),
                raw_fc,
                fight_force: (raw_fc / 10_000.0).floor() as u64,
            });
        }

        let total_raw = sum_hero_raw_fc + god_animal_raw_fc + top_animal_raw_fc;
        SquadCalcOutput {
            slot_stats,
            god_animal_raw_fc,
            top_animal_raw_fc,
            total_fight_force: (total_raw / 10_000.0).floor() as u64,
        }
    }
}
