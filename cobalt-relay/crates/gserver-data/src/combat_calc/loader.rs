use std::collections::BTreeMap;
use std::sync::RwLock;

use super::{
    AuthenticGameDb, BuddyStatRow, BuddyUpgradeRow, DressHeroStatRow, EquipStatRow, FashionStatRow,
    HeroDestinyNodeRow, HeroGiftRow, HeroStatRow, MonsterCombatRecord, SuitStatRow, UnionStatRow,
    ATTR_INLINE_CAP,
};

#[inline]
pub(super) fn split_tabs<const N: usize>(line: &str) -> Option<[&str; N]> {
    let mut it = line.split('\t');
    let mut out = [""; N];
    for slot in &mut out {
        *slot = it.next()?;
    }
    Some(out)
}

macro_rules! impl_fast_uint {
    ($($vis:vis fn $name:ident -> $ty:ty [$max_len:literal];)+) => {
        $(
            #[inline(always)]
            $vis fn $name(s: &str) -> Option<$ty> {
                let bytes = s.as_bytes();
                if bytes.is_empty() || bytes.len() > $max_len {
                    return s.parse().ok();
                }
                let mut acc: $ty = 0;
                for &b in bytes {
                    let d = b.wrapping_sub(b'0');
                    if d > 9 {
                        return s.parse().ok();
                    }
                    acc = acc * 10 + <$ty>::from(d);
                }
                Some(acc)
            }
        )+
    };
}

impl_fast_uint! {
    pub(super) fn fast_u64 -> u64 [19];
    fn fast_u32 -> u32 [9];
    fn fast_u16 -> u16 [4];
    pub(super) fn fast_u8 -> u8 [2];
}

#[inline(always)]
fn fast_i64(s: &str) -> Option<i64> {
    let bytes = s.as_bytes();
    if bytes.is_empty() {
        return None;
    }
    let (neg, digits) = if bytes[0] == b'-' {
        (true, &bytes[1..])
    } else {
        (false, bytes)
    };
    if digits.is_empty() || digits.len() > 18 {
        return s.parse().ok();
    }
    let mut acc = 0i64;
    for &b in digits {
        let d = b.wrapping_sub(b'0');
        if d > 9 {
            return s.parse().ok();
        }
        acc = acc * 10 + i64::from(d);
    }
    Some(if neg { -acc } else { acc })
}

#[inline]
pub(super) fn count_delim(s: &str, sep: u8) -> usize {
    s.as_bytes().iter().filter(|&&b| b == sep).count() + 1
}

fn parse_kv_pairs<K, V>(
    s: &str,
    sep: char,
    parse_k: fn(&str) -> Option<K>,
    parse_v: fn(&str) -> Option<V>,
) -> Vec<(K, V)> {
    if s.is_empty() {
        return Vec::new();
    }
    let mut out = Vec::with_capacity(count_delim(s, sep as u8));
    for tok in s.split(sep) {
        if let Some((a, b)) = tok.split_once(':') {
            if let (Some(k), Some(v)) = (parse_k(a), parse_v(b)) {
                out.push((k, v));
            }
        }
    }
    out
}

fn parse_delimited_i64_pairs(s: &str, sep: char) -> Vec<(u16, i64)> {
    parse_kv_pairs(s, sep, fast_u16, fast_i64)
}

pub(super) fn parse_i64_pairs(s: &str) -> Vec<(u16, i64)> {
    parse_delimited_i64_pairs(s, ',')
}

fn parse_u32_pairs(s: &str) -> Vec<(u32, u32)> {
    parse_kv_pairs(s, ',', fast_u32, fast_u32)
}

fn parse_u32_i64_pairs(s: &str) -> Vec<(u32, i64)> {
    parse_kv_pairs(s, ',', fast_u32, fast_i64)
}

fn parse_u32_list(s: &str) -> Vec<u32> {
    if s.is_empty() {
        return Vec::new();
    }
    let mut out = Vec::with_capacity(count_delim(s, b','));
    for tok in s.split(',') {
        if let Some(v) = fast_u32(tok) {
            out.push(v);
        }
    }
    out
}

#[inline]
fn parse_equip_suit_fields(s: &str) -> [u32; 7] {
    let mut out = [0u32; 7];
    if !s.is_empty() {
        for (slot, val) in out.iter_mut().zip(s.split(',').filter_map(fast_u32)) {
            *slot = val;
        }
    }
    out
}

fn parse_monster_row(line: &str) -> Option<MonsterCombatRecord> {
    let mut it = line.split('\t');
    let id = fast_u64(it.next()?)?;
    let prototype_id = fast_u32(it.next()?).unwrap_or(0);
    let level = fast_u32(it.next()?).unwrap_or(1);

    let mut flags_it = it.next()?.split(',');
    let country = flags_it.next().and_then(fast_u8).unwrap_or(4);
    let career = flags_it.next().and_then(fast_u8).unwrap_or(1);
    let is_protagonist = flags_it.next() == Some("1");
    let atk_type = flags_it.next().and_then(fast_u8).unwrap_or(1);
    let dynamic_kind = flags_it.next().and_then(fast_u8).unwrap_or(0);

    let mut skills_it = it.next()?.split(',');
    let com_atk = skills_it.next().and_then(fast_u32).unwrap_or(0);
    let angry_atk = skills_it.next().and_then(fast_u32).unwrap_or(0);

    let mut core_it = it.next()?.split(',');
    let max_hp = core_it.next().and_then(fast_i64).unwrap_or(0);
    let gen_atk = core_it.next().and_then(fast_i64).unwrap_or(0);
    let pdef = core_it.next().and_then(fast_i64).unwrap_or(0);
    let mdef = core_it.next().and_then(fast_i64).unwrap_or(0);

    let extra_s = it.next().unwrap_or("");
    let immune_s = it.next().unwrap_or("");
    let passive_s = it.next().unwrap_or("");

    let mut rec = MonsterCombatRecord {
        id,
        prototype_id,
        level,
        country,
        career,
        is_protagonist,
        atk_type,
        com_atk,
        angry_atk,
        max_hp,
        gen_atk,
        pdef,
        mdef,
        lead: 70,
        force: 70,
        intellect: 70,
        max_rage: 100,
        crit_damage_ratio: 5_000,
        parry_undamage_ratio: 5_000,
        immune_ids: parse_u32_list(immune_s),
        passive_ids: parse_u32_list(passive_s),
        dynamic_kind,
        ..MonsterCombatRecord::default()
    };

    if !extra_s.is_empty() {
        for tok in extra_s.split(',') {
            if let Some((k_s, v_s)) = tok.split_once(':') {
                if let (Some(k), Some(v)) = (fast_u16(k_s), fast_i64(v_s)) {
                    rec.apply_extra_affix(k, v);
                }
            }
        }
    }
    Some(rec)
}

impl AuthenticGameDb {
    fn load_section_row(&mut self, sec: &str, line: &str) {
        match sec {
            "MONSTER" => {
                if let Some(rec) = parse_monster_row(line) {
                    self.monsters.push(rec);
                }
            }
            "COMBAT_MULTI" => {
                if let Some(p) = split_tabs::<2>(line) {
                    if let (Ok(k), Ok(w)) = (p[0].parse::<u16>(), p[1].parse::<i64>()) {
                        if usize::from(k) < ATTR_INLINE_CAP {
                            self.combat_weights[usize::from(k)] = w;
                        }
                        self.combat_multi.insert(k, w);
                    }
                }
            }
            "HERO" | "TM_HERO" => {
                if let Some(p) = split_tabs::<15>(line) {
                    if let Ok(htid) = p[0].parse::<u32>() {
                        let row = HeroStatRow {
                            htid,
                            atk_type: p[1].parse().unwrap_or(1),
                            quality: p[2].parse().unwrap_or(4),
                            star_lv: p[3].parse().unwrap_or(4),
                            destiny_group: p[4].parse().unwrap_or(1),
                            base_attrs: parse_i64_pairs(p[5]),
                            grow_attrs: parse_i64_pairs(p[6]),
                            progress_attrs: parse_i64_pairs(p[7]),
                            upgrade_base: parse_i64_pairs(p[8]),
                            upgrade_grow: parse_i64_pairs(p[9]),
                            evolve_gifts: parse_u32_pairs(p[10]),
                            destiny_gifts: parse_u32_pairs(p[11]),
                            awake_gifts: parse_u32_pairs(p[12]),
                            gold_gifts: parse_u32_pairs(p[13]),
                            union_ids: parse_u32_list(p[14]),
                        };
                        if sec == "TM_HERO" {
                            self.tm_heroes.insert(htid, row);
                        } else {
                            self.heroes.insert(htid, row);
                        }
                    }
                }
            }
            "HERO_DESTINY" => {
                if let Some(p) = split_tabs::<6>(line) {
                    if let (Ok(id), Ok(group_id), Ok(position)) = (
                        p[0].parse::<u32>(),
                        p[1].parse::<u32>(),
                        p[2].parse::<u32>(),
                    ) {
                        self.destiny_by_group.entry(group_id).or_default().push(
                            HeroDestinyNodeRow {
                                id,
                                group_id,
                                position,
                                grow_attrs: parse_i64_pairs(p[3]),
                                grow_attrs2: parse_i64_pairs(p[4]),
                                grow_basis_attrs: parse_i64_pairs(p[5]),
                            },
                        );
                    }
                }
            }
            "EQUIP" => {
                if let Some(p) = split_tabs::<12>(line) {
                    if let (Ok(tid), Ok(kind)) = (p[0].parse::<u32>(), p[1].parse::<u8>()) {
                        let s = parse_equip_suit_fields(p[8]);
                        self.equips.insert(
                            tid,
                            EquipStatRow {
                                tid,
                                kind,
                                sub_type: p[2].parse().unwrap_or(0),
                                quality: p[3].parse().unwrap_or(1),
                                base_attrs: parse_i64_pairs(p[4]),
                                grow_attrs: parse_i64_pairs(p[5]),
                                progress_attrs: parse_i64_pairs(p[6]),
                                star_attrs: parse_i64_pairs(p[7]),
                                suit_id: s[0],
                                pg_suit: s[1],
                                cg_suit: s[2],
                                tg_suit: s[3],
                                gg_suit: s[4],
                                suit_confort_grp: s[5] as u8,
                                suit_confort_lv: s[6] as u8,
                                strength_gifts: parse_u32_pairs(p[9]),
                                advanced_gifts: parse_u32_pairs(p[10]),
                                attr_rates: parse_u32_i64_pairs(p[11]),
                            },
                        );
                    }
                }
            }
            "SUIT" => {
                if let Some(p) = split_tabs::<7>(line) {
                    if let Ok(suit_id) = p[0].parse::<u32>() {
                        let lock_nums = p[2]
                            .split(',')
                            .filter(|x| !x.is_empty())
                            .filter_map(|x| x.parse::<u32>().ok().map(|v| v as u8))
                            .collect();
                        self.suits.insert(
                            suit_id,
                            SuitStatRow {
                                suit_id,
                                quality: p[1].parse().unwrap_or(0),
                                lock_nums,
                                ast_attrs: [
                                    parse_i64_pairs(p[3]),
                                    parse_i64_pairs(p[4]),
                                    parse_i64_pairs(p[5]),
                                    parse_i64_pairs(p[6]),
                                ],
                            },
                        );
                    }
                }
            }
            "UNION" => {
                if let Some(p) = split_tabs::<4>(line) {
                    if let Ok(union_id) = p[0].parse::<u32>() {
                        self.unions.insert(
                            union_id,
                            UnionStatRow {
                                union_id,
                                union_type: p[1].parse().unwrap_or(1),
                                use_ids: parse_u32_list(p[2]),
                                attributes: parse_i64_pairs(p[3]),
                            },
                        );
                    }
                }
            }
            "FASHION" => {
                if let Some(p) = split_tabs::<5>(line) {
                    if let Ok(fashion_id) = p[0].parse::<u32>() {
                        self.fashions.insert(
                            fashion_id,
                            FashionStatRow {
                                fashion_id,
                                quality: p[1].parse().unwrap_or(1),
                                base_attr: parse_i64_pairs(p[2]),
                                grow_attr: parse_i64_pairs(p[3]),
                                strength_gifts: parse_u32_pairs(p[4]),
                            },
                        );
                    }
                }
            }
            "DRESS_HERO" => {
                if let Some(p) = split_tabs::<3>(line) {
                    if let Ok(dress_id) = p[0].parse::<u32>() {
                        self.dress_heroes.insert(
                            dress_id,
                            DressHeroStatRow {
                                dress_id,
                                base_attr: parse_i64_pairs(p[1]),
                                per_attr: parse_i64_pairs(p[2]),
                            },
                        );
                    }
                }
            }
            "DESTINY_NODE" => {
                if let Some(p) = split_tabs::<2>(line) {
                    if let Ok(nid) = p[0].parse::<u32>() {
                        self.destiny_nodes.insert(nid, parse_i64_pairs(p[1]));
                    }
                }
            }
            "BUDDY" => {
                if let Some(p) = split_tabs::<3>(line) {
                    if let Ok(buddy_id) = p[0].parse::<u32>() {
                        self.buddies.insert(
                            buddy_id,
                            BuddyStatRow {
                                buddy_id,
                                base_pct: parse_i64_pairs(p[1]),
                                upgrade_ids: parse_u32_list(p[2]),
                            },
                        );
                    }
                }
            }
            "BUDDY_UPGRADE" => {
                if let Some(p) = split_tabs::<3>(line) {
                    if let Ok(id) = p[0].parse::<u32>() {
                        self.buddy_upgrades.insert(
                            id,
                            BuddyUpgradeRow {
                                id,
                                lv: p[1].parse().unwrap_or(1),
                                plus_pct: parse_i64_pairs(p[2]),
                            },
                        );
                    }
                }
            }
            "LV_UP_MASTER" => {
                if let Some(p) = split_tabs::<2>(line) {
                    if let Ok(mid) = p[0].parse::<u32>() {
                        let tiers = p[1]
                            .split(';')
                            .filter(|s| !s.is_empty())
                            .filter_map(|seg| {
                                let (lv_s, pairs_s) = seg.split_once('@')?;
                                Some((
                                    lv_s.parse::<u32>().ok()?,
                                    parse_delimited_i64_pairs(pairs_s, '|'),
                                ))
                            })
                            .collect();
                        self.lv_up_masters.insert(mid, tiers);
                    }
                }
            }
            "HEROGIFT" => {
                if let Some(p) = split_tabs::<4>(line) {
                    if let Ok(gift_id) = p[0].parse::<u32>() {
                        self.gifts.insert(
                            gift_id,
                            HeroGiftRow {
                                gift_id,
                                attri_ids: parse_i64_pairs(p[1]),
                                add_all_type: p[2].parse().unwrap_or(0),
                                add_all_attri: parse_i64_pairs(p[3]),
                            },
                        );
                    }
                }
            }
            other => self.load_monster_stage_section(other, line),
        }
    }

    pub(super) fn load_from_embedded_snapshot() -> Self {
        let mut db = Self {
            combat_multi: BTreeMap::new(),
            combat_weights: [0; ATTR_INLINE_CAP],
            heroes: BTreeMap::new(),
            tm_heroes: BTreeMap::new(),
            destiny_by_group: BTreeMap::new(),
            equips: BTreeMap::new(),
            suits: BTreeMap::new(),
            unions: BTreeMap::new(),
            fashions: BTreeMap::new(),
            dress_heroes: BTreeMap::new(),
            destiny_nodes: BTreeMap::new(),
            buddies: BTreeMap::new(),
            buddy_upgrades: BTreeMap::new(),
            lv_up_masters: BTreeMap::new(),
            gifts: BTreeMap::new(),
            monsters: Vec::with_capacity(48_000),
            stage_monsters: BTreeMap::new(),
            stage_combat: BTreeMap::new(),
            dota_one_key_pass_bp: [3_000u32, 3_000u32],
            skill_channels: Vec::with_capacity(8_400),
            devil_soaring_scales: BTreeMap::new(),
            squad_cache: RwLock::new(BTreeMap::new()),
        };

        let mut sec = String::with_capacity(32);
        crate::stream_combat_stats_lines(|raw| {
            let line = raw.trim_end_matches('\r');
            if line.is_empty() {
                return;
            }
            if line.starts_with('[') && line.ends_with(']') {
                sec.clear();
                sec.push_str(&line[1..line.len() - 1]);
                return;
            }
            db.load_section_row(&sec, line);
        });
        for nodes in db.destiny_by_group.values_mut() {
            nodes.sort_by_key(|n| n.position);
        }
        if !db.monsters.is_sorted_by_key(|r| r.id) {
            db.monsters.sort_by_key(|r| r.id);
        }
        if !db.skill_channels.is_sorted_by_key(|&(id, _)| id) {
            db.skill_channels.sort_by_key(|&(id, _)| id);
        }

        db
    }
}
