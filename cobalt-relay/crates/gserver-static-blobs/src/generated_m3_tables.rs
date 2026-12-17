//! Compact runtime loader for M3 authentic game tables unpacked from `gserver_tables.bin.z`.

use std::sync::OnceLock;

pub struct M3Tables {
    pub monster_skill_pairs: Vec<(u32, u32)>,
    pub monster_skill_index: Vec<(u64, u16)>,
    pub stage_extra_monsters: Vec<(u32, Vec<u32>)>,
    pub function_node_rules: Vec<(u32, u32, u32)>,
    pub tm_function_node_rules: Vec<(u32, u32, u32)>,
    pub strongh_daily_limits: Vec<(u32, u32)>,
    pub tm_strongh_daily_limits: Vec<(u32, u32)>,
}

static TABLES: OnceLock<M3Tables> = OnceLock::new();

pub fn parse_m3_tables(raw_tsv: &str) -> M3Tables {
    let mut t = M3Tables {
        monster_skill_pairs: Vec::with_capacity(400),
        monster_skill_index: Vec::with_capacity(48_000),
        stage_extra_monsters: Vec::with_capacity(24),
        function_node_rules: Vec::with_capacity(270),
        tm_function_node_rules: Vec::with_capacity(260),
        strongh_daily_limits: Vec::with_capacity(3_150),
        tm_strongh_daily_limits: Vec::with_capacity(2_650),
    };
    let mut sec = "";
    for raw in raw_tsv.lines() {
        let line = raw.trim();
        if line.is_empty() {
            continue;
        }
        if let Some(name) = line.strip_prefix('[').and_then(|s| s.strip_suffix(']')) {
            sec = name;
            continue;
        }
        let mut it = line.split('\t');
        match sec {
            "MONSTER_SKILL_PAIRS" => {
                if let (Some(a), Some(b)) = (
                    it.next().and_then(|s| s.parse().ok()),
                    it.next().and_then(|s| s.parse().ok()),
                ) {
                    t.monster_skill_pairs.push((a, b));
                }
            }
            "MONSTER_SKILL_INDEX" => {
                if let (Some(a), Some(b)) = (
                    it.next().and_then(|s| s.parse().ok()),
                    it.next().and_then(|s| s.parse().ok()),
                ) {
                    t.monster_skill_index.push((a, b));
                }
            }
            "STAGE_EXTRA_MONSTERS" => {
                if let (Some(sid), Some(mids)) = (it.next().and_then(|s| s.parse().ok()), it.next())
                {
                    t.stage_extra_monsters.push((
                        sid,
                        mids.split(',').filter_map(|s| s.parse().ok()).collect(),
                    ));
                }
            }
            "FUNCTION_NODE_RULES" | "TM_FUNCTION_NODE_RULES" => {
                if let (Some(a), Some(b), Some(c)) = (
                    it.next().and_then(|s| s.parse().ok()),
                    it.next().and_then(|s| s.parse().ok()),
                    it.next().and_then(|s| s.parse().ok()),
                ) {
                    if sec == "FUNCTION_NODE_RULES" {
                        t.function_node_rules.push((a, b, c));
                    } else {
                        t.tm_function_node_rules.push((a, b, c));
                    }
                }
            }
            "STRONGH_DAILY_LIMITS" | "TM_STRONGH_DAILY_LIMITS" => {
                if let (Some(a), Some(b)) = (
                    it.next().and_then(|s| s.parse().ok()),
                    it.next().and_then(|s| s.parse().ok()),
                ) {
                    if sec == "STRONGH_DAILY_LIMITS" {
                        t.strongh_daily_limits.push((a, b));
                    } else {
                        t.tm_strongh_daily_limits.push((a, b));
                    }
                }
            }
            _ => {}
        }
    }
    t
}

pub fn hydrate_from_section(raw_tsv: &str) {
    let _ = TABLES.get_or_init(|| parse_m3_tables(raw_tsv));
}

pub fn tables_with(ensure_hydrated: fn()) -> &'static M3Tables {
    if let Some(t) = TABLES.get() {
        return t;
    }
    ensure_hydrated();
    TABLES.get().expect("M3Tables hydrated")
}
