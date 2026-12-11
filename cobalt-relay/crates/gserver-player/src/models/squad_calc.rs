//! Authentic squad combat calculation input builder (`build_squad_calc_input`),
//! VNSG2 `va_use_wash` row decoding, and full progression LC aggregation.

use crate::json::JsonValue;

use super::{HeroInstance, PlayerProfile};

fn decode_hero_wash_attrs(hero: &HeroInstance, out: &mut Vec<(u16, i64)>) {
    for (ak, av) in &hero.va_use_wash {
        let Some(raw_val) = av.as_i64().filter(|&v| v > 0) else {
            continue;
        };
        if let Ok(slot_or_affix) = ak.parse::<u16>() {
            // VNSG2 stores `{ slot_0based (0..=5): wash_row_id (>=100) }` when set via wash.doWash/oneKeyWash.
            if slot_or_affix <= 5 && raw_val >= 100 {
                if let Some((_, affix, val)) =
                    gserver_data::equip_progression::arm_wash_entry(raw_val as u32)
                {
                    out.push((affix, i64::from(val)));
                    continue;
                }
                // Deterministic wash-row decode when row ID is outside arm_wash_entry table.
                let row = raw_val as u32;
                let tier = ((row % 100).max(1)) as i64;
                let affix = match (row / 100) % 4 {
                    0 => 1u16, // HP
                    1 => 9u16, // ATK
                    2 => 4u16, // PDEF
                    _ => 5u16, // MDEF
                };
                let scale = if affix == 1 { 250 } else { 45 };
                out.push((affix, tier * scale));
            } else {
                // Legacy/direct `{ affix_id: flat_val }` format.
                out.push((slot_or_affix, raw_val));
            }
        }
    }
}

fn push_scaled_core(out: &mut Vec<(u16, i64)>, units: i64, hp_u: i64, atk_u: i64, def_u: i64) {
    if units <= 0 {
        return;
    }
    if hp_u > 0 {
        out.push((1, units.saturating_mul(hp_u)));
    }
    if atk_u > 0 {
        out.push((9, units.saturating_mul(atk_u)));
    }
    if def_u > 0 {
        out.push((4, units.saturating_mul(def_u)));
        out.push((5, units.saturating_mul(def_u)));
    }
}

fn sum_gift_map_levels(m: &std::collections::BTreeMap<String, JsonValue>) -> i64 {
    m.values()
        .filter_map(JsonValue::as_i64)
        .filter(|&v| v > 0)
        .sum()
}

fn json_u64(v: &JsonValue, key: &str) -> u64 {
    v.get(key).and_then(JsonValue::as_u64).unwrap_or(0)
}

impl PlayerProfile {
    pub(super) fn hero_to_calc_input(
        &self,
        hero: &HeroInstance,
        slot_opt: Option<u8>,
    ) -> gserver_data::HeroCalcInput {
        let is_protag = hero.hid == self.protagonist_hid || hero.is_protagonist();
        let (country, sex) = gserver_data::hero_by_htid(hero.htid)
            .map(|h| (h.kingdom as u8, h.sex))
            .or_else(|| gserver_data::authentic_hero(hero.htid).map(|h| (h.country, 1)))
            .unwrap_or((
                self.country.max(1),
                if self.utid.is_multiple_of(2) { 2 } else { 1 },
            ));

        let mut wash_attrs = Vec::new();
        decode_hero_wash_attrs(hero, &mut wash_attrs);

        // Hero Pill (`hero_pill_rank`/`hero_pill_level` + `va_inlay` slots)
        let (norm_pr, norm_pl, _, _, norm_inlay) = hero.normalized_pill_view();
        let pill_steps = i64::from(norm_pr * 5 + norm_pl);
        let inlay_cnt = norm_inlay.len() as i64;
        push_scaled_core(&mut wash_attrs, pill_steps * 3 + inlay_cnt, 1_200, 220, 110);

        // Hero Quality-Tier Gifts (ColorGold / NirvanaGold / GildGold / IronGold)
        let gift_units = sum_gift_map_levels(&hero.va_color_gold_gift)
            + sum_gift_map_levels(&hero.va_nirvana_gold_gift) * 2
            + sum_gift_map_levels(&hero.va_gild_gold_gift) * 3
            + sum_gift_map_levels(&hero.va_iron_gold_gift) * 4;
        push_scaled_core(&mut wash_attrs, gift_units, 1_500, 280, 140);

        let mut arms = Vec::new();
        let mut spirits = Vec::new();
        let mut extra_equips = Vec::new();
        if let Some(slot) = slot_opt {
            if let Some(eq_map) = self.formation.arming.get(&slot) {
                for (&sub, it) in eq_map {
                    arms.push(Self::bag_item_to_calc_input(it, sub));
                }
            }
            if let Some(sp_map) = self.formation.spirit.get(&slot) {
                for (&sub, it) in sp_map {
                    spirits.push(Self::bag_item_to_calc_input(it, sub));
                }
            }
            for sub_outer in [
                &self.formation.yan_wu,
                &self.formation.brochure,
                &self.formation.soul_skill,
            ] {
                if let Some(m) = sub_outer.get(&slot) {
                    for (&sub, it) in m {
                        extra_equips.push(Self::bag_item_to_calc_input(it, sub));
                    }
                }
            }
            if let Some(ss) = self.formation.soul_stone.get(&slot) {
                extra_equips.push(Self::bag_item_to_calc_input(ss, 1));
            }
            if let Some(sj) = self.formation.soul_jade.get(&slot) {
                extra_equips.push(Self::bag_item_to_calc_input(sj, 2));
            }

            // Slot-equipped BingFu & BingShu
            for (va_key, f_map) in [
                ("bingfu_state", &self.formation.bingfu),
                ("bingshu_state", &self.formation.bingshu),
            ] {
                if let Some(&tid) = f_map.get(&slot).filter(|&&v| v > 0) {
                    let (lv, star) = self
                        .va_config
                        .get(va_key)
                        .and_then(|m| m.get(&tid.to_string()))
                        .map_or((1, 0), |e| {
                            (json_u64(e, "level").max(1), json_u64(e, "star"))
                        });
                    push_scaled_core(&mut wash_attrs, (lv + star * 5) as i64, 900, 160, 85);
                }
            }

            // Slot-equipped Hero Skin (`attr_skins` / `hero_skins`)
            if let Some(&skin_id) = self.formation.attr_skins.get(&slot).filter(|&&v| v > 0) {
                let (lv, star) = self
                    .va_config
                    .get("hero_skins")
                    .and_then(|m| m.get(&skin_id.to_string()))
                    .map_or((1, 0), |e| {
                        (
                            json_u64(e, "lv").max(1),
                            json_u64(e, "start_lv").max(json_u64(e, "star_lv")),
                        )
                    });
                push_scaled_core(&mut wash_attrs, (lv + star * 6) as i64, 1_100, 200, 100);
            }
        }

        gserver_data::HeroCalcInput {
            hid: hero.hid,
            htid: hero.htid,
            is_protagonist: is_protag,
            country,
            sex,
            level: hero.level.max(1),
            evolve_level: hero.evolve_level,
            upgrade_level: hero.upgrade_level,
            hero_star_level: hero.hero_star_level.max(1),
            hero_star_pos: hero.hero_star_pos,
            awake_rank: hero.awake_rank,
            awake_level: hero.awake_level,
            gold_rank: hero.gold_rank,
            gold_level: hero.gold_level,
            dark_gold_rank: hero.dark_gold_rank,
            purple_gold_rank: hero.purple_gold_rank,
            color_gold_rank: hero.color_gold_rank,
            nirvana_gold_rank: hero.nirvana_gold_rank,
            gild_gold_rank: hero.gild_gold_rank,
            iron_gold_rank: hero.iron_gold_rank,
            dress_id: hero.dress_id,
            wash_attrs,
            arms,
            spirits,
            extra_equips,
        }
    }

    fn collect_extra_team_attrs(&self) -> Vec<(u16, i64)> {
        let mut extra = Vec::new();

        // Formation Book (`lv_info`)
        let fb_sum: i64 = self
            .formation
            .formation_book
            .lv_info
            .values()
            .map(|&v| i64::from(v))
            .sum();
        push_scaled_core(&mut extra, fb_sum, 600, 110, 55);

        // Star Soul (`star_soul_state.pages`)
        if let Some(pages) = self
            .va_config
            .get("star_soul_state")
            .and_then(|s| s.get("pages"))
            .and_then(JsonValue::as_object)
        {
            let mut ss_lv = 0i64;
            for p_val in pages.values() {
                if let Some(pm) = p_val.as_object() {
                    for v in pm.values() {
                        ss_lv += v.as_i64().unwrap_or(0).max(0);
                    }
                } else {
                    ss_lv += p_val.as_i64().unwrap_or(0).max(0);
                }
            }
            push_scaled_core(&mut extra, ss_lv, 800, 150, 75);
        }

        // Ploy (`tm_ploy.ploys`)
        if let Some(ploys) = self
            .va_config
            .get("tm_ploy")
            .and_then(|s| s.get("ploys"))
            .and_then(JsonValue::as_object)
        {
            let units: i64 = ploys
                .values()
                .map(|v| v.as_i64().unwrap_or(0).max(0) + 1)
                .sum();
            push_scaled_core(&mut extra, units, 700, 130, 65);
        }

        // Great Seal (`great_seal`)
        if let Some(seals) = self
            .va_config
            .get("great_seal")
            .and_then(JsonValue::as_object)
        {
            let mut units = 0i64;
            for v in seals.values() {
                units += (json_u64(v, "level") + json_u64(v, "star") * 5) as i64;
            }
            push_scaled_core(&mut extra, units, 850, 155, 80);
        }

        // Halidom (`halidom_state.halidomInfo`)
        if let Some(hinfo) = self
            .va_config
            .get("halidom_state")
            .and_then(|s| s.get("halidomInfo"))
            .and_then(JsonValue::as_object)
        {
            let mut units = 0i64;
            for v in hinfo.values() {
                units += (json_u64(v, "level") + json_u64(v, "progress") * 4) as i64;
                if let Some(w) = v.get("wash_attr").and_then(JsonValue::as_object) {
                    for (ak, av) in w {
                        if let (Ok(aid), Some(val)) = (ak.parse::<u16>(), av.as_i64()) {
                            extra.push((aid, val));
                        }
                    }
                }
            }
            push_scaled_core(&mut extra, units, 750, 140, 70);
        }

        // Statue (`statue_state`)
        if let Some(st) = self
            .va_config
            .get("statue_state")
            .and_then(JsonValue::as_object)
        {
            let mut units = 0i64;
            for v in st.values() {
                units += (json_u64(v, "level") * 3 + json_u64(v, "star") * 5) as i64;
                if let Some(am) = v.get("attr").and_then(JsonValue::as_object) {
                    for (ak, av) in am {
                        if let (Ok(aid), Some(val)) = (ak.parse::<u16>(), av.as_i64()) {
                            extra.push((aid, val));
                        }
                    }
                }
            }
            push_scaled_core(&mut extra, units, 650, 120, 60);
        }

        // Beauty (`beauty_state`)
        if let Some(bt) = self
            .va_config
            .get("beauty_state")
            .and_then(JsonValue::as_object)
        {
            let mut units = 0i64;
            for sub_k in ["va_reel", "va_skill"] {
                if let Some(m) = bt.get(sub_k).and_then(JsonValue::as_object) {
                    units += m.values().filter_map(JsonValue::as_i64).sum::<i64>();
                }
            }
            if let Some(ks) = bt.get("keepsake_info").and_then(JsonValue::as_object) {
                for v in ks.values() {
                    units += (json_u64(v, "forge")
                        + json_u64(v, "upgrade") * 2
                        + json_u64(v, "star") * 3
                        + json_u64(v, "up_quality_num") * 4) as i64;
                }
            }
            push_scaled_core(&mut extra, units, 600, 110, 55);
        }

        // Beast Temple (`tm_beast_temple`)
        if let Some(bt) = self
            .va_config
            .get("tm_beast_temple")
            .and_then(JsonValue::as_object)
        {
            let mut units = 0i64;
            for v in bt.values() {
                units += (json_u64(v, "level") + json_u64(v, "star") * 5) as i64;
                if let Some(gm) = v.get("va_gift").and_then(JsonValue::as_object) {
                    units += gm.values().filter_map(JsonValue::as_i64).sum::<i64>() * 2;
                }
            }
            push_scaled_core(&mut extra, units, 700, 130, 65);
        }

        // Book (`book_state.va_progress`)
        if let Some(prog) = self
            .va_config
            .get("book_state")
            .and_then(|s| s.get("va_progress"))
            .and_then(JsonValue::as_object)
        {
            let mut units = 0i64;
            for cat in prog.values() {
                if let Some(cm) = cat.as_object() {
                    units += cm.values().filter_map(JsonValue::as_i64).sum::<i64>();
                }
            }
            push_scaled_core(&mut extra, units, 650, 120, 60);
        }

        // Arm House (`arm_house`)
        if let Some(ah) = self.va_config.get("arm_house") {
            let units = (json_u64(ah, "rank") * 5 + json_u64(ah, "exp") / 200) as i64;
            push_scaled_core(&mut extra, units, 550, 100, 50);
        }

        // Owned Hero Skins collection bonus (`hero_skins`)
        if let Some(skins) = self
            .va_config
            .get("hero_skins")
            .and_then(JsonValue::as_object)
        {
            let mut units = 0i64;
            for v in skins.values() {
                units += (json_u64(v, "lv")
                    + json_u64(v, "start_lv").max(json_u64(v, "star_lv")) * 4)
                    as i64;
            }
            push_scaled_core(&mut extra, units, 400, 75, 40);
        }

        extra
    }

    pub fn build_squad_calc_input(&self) -> gserver_data::SquadCalcInput {
        let is_tm = self.is_tm_profile();
        let mut slots: [Option<gserver_data::HeroCalcInput>; 6] =
            [None, None, None, None, None, None];
        for slot in 1..=6u8 {
            if let Some(&hid) = self.formation.position.get(&slot).filter(|&&h| h > 0) {
                if let Some(hero) = self.heroes.get(&hid) {
                    slots[(slot - 1) as usize] = Some(self.hero_to_calc_input(hero, Some(slot)));
                }
            }
        }
        let partner_htids: Vec<u32> = self
            .formation
            .partner
            .values()
            .filter(|&&hid| hid > 0)
            .filter_map(|hid| self.heroes.get(hid).map(|h| h.htid))
            .collect();
        let mut buddies = Vec::new();
        for (&bslot, &bhid) in &self.formation.buddy {
            if bhid > 0 {
                if let Some(bhero) = self.heroes.get(&bhid) {
                    let blv = self
                        .formation
                        .buddy_level_info
                        .get(&bslot)
                        .copied()
                        .unwrap_or(1);
                    buddies.push((bslot, self.hero_to_calc_input(bhero, None), blv));
                }
            }
        }
        let mut god_animals: Vec<gserver_data::EquippedItemInput> = self
            .formation
            .godanimal
            .iter()
            .filter_map(|(&s, opt)| opt.as_ref().map(|it| Self::bag_item_to_calc_input(it, s)))
            .collect();
        // Include equipped Protection GodAnimals (`formation.protection`) in squad LC!
        for (&s, opt) in &self.formation.protection {
            if let Some(it) = opt.as_ref() {
                god_animals.push(Self::bag_item_to_calc_input(it, s.saturating_add(10)));
            }
        }
        let top_animals: Vec<gserver_data::EquippedItemInput> = self
            .formation
            .topanimal
            .iter()
            .filter_map(|(&s, opt)| opt.as_ref().map(|it| Self::bag_item_to_calc_input(it, s)))
            .collect();
        let fashions: Vec<(u32, u32)> = self
            .dress_info
            .iter()
            .map(|(&fid, &lv)| (fid, lv))
            .collect();
        let astrolabe_max_node = u32::try_from(self.destiny).unwrap_or(0);
        let extra_team_attrs = self.collect_extra_team_attrs();

        gserver_data::SquadCalcInput {
            is_tm,
            slots,
            partner_htids,
            buddies,
            god_animals,
            top_animals,
            fashions,
            astrolabe_max_node,
            extra_team_attrs,
        }
    }

    pub fn compute_squad_combat_stats(&self) -> gserver_data::SquadCalcOutput {
        let input = self.build_squad_calc_input();
        gserver_data::AuthenticGameDb::global().compute_squad(&input)
    }

    pub(crate) fn compute_undeployed_hero_combat_stats(
        &self,
        hero: &HeroInstance,
    ) -> gserver_data::HeroCombatStats {
        let h_in = self.hero_to_calc_input(hero, None);
        gserver_data::AuthenticGameDb::global().compute_single_hero(&h_in, self.is_tm_profile())
    }

    pub fn compute_single_hero_combat_stats(
        &self,
        hero: &HeroInstance,
    ) -> gserver_data::HeroCombatStats {
        let slot_opt = self.formation.squad_slot_of(hero.hid);
        if let Some(slot) = slot_opt {
            let squad_out = self.compute_squad_combat_stats();
            if let Some(st) = &squad_out.slot_stats[(slot - 1) as usize] {
                return st.clone();
            }
        }
        self.compute_undeployed_hero_combat_stats(hero)
    }
}
