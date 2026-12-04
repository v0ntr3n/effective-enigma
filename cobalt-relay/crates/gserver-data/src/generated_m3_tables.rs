//! Compact runtime loader for M3 authentic game tables (`src/data/m3_tables.tsv`)
//! replacing 9,898 lines of generated Rust static arrays.

use std::sync::LazyLock;

const M3_TABLES_TSV: &str = include_str!("data/m3_tables.tsv");

struct M3Tables {
    monster_skill_pairs: Vec<(u32, u32)>,
    monster_skill_index: Vec<(u64, u16)>,
    stage_extra_monsters: Vec<(u32, Vec<u32>)>,
    function_node_rules: Vec<(u32, u32, u32)>,
    tm_function_node_rules: Vec<(u32, u32, u32)>,
    strongh_daily_limits: Vec<(u32, u32)>,
    tm_strongh_daily_limits: Vec<(u32, u32)>,
}

static TABLES: LazyLock<M3Tables> = LazyLock::new(|| {
    let mut t = M3Tables {
        monster_skill_pairs: Vec::with_capacity(384),
        monster_skill_index: Vec::with_capacity(48_000),
        stage_extra_monsters: Vec::with_capacity(24),
        function_node_rules: Vec::with_capacity(270),
        tm_function_node_rules: Vec::with_capacity(260),
        strongh_daily_limits: Vec::with_capacity(3_150),
        tm_strongh_daily_limits: Vec::with_capacity(2_650),
    };
    let mut sec = "";
    for raw in M3_TABLES_TSV.lines() {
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
                if let (Some(a), Some(b)) = (it.next().and_then(|s| s.parse().ok()), it.next().and_then(|s| s.parse().ok())) {
                    t.monster_skill_pairs.push((a, b));
                }
            }
            "MONSTER_SKILL_INDEX" => {
                if let (Some(a), Some(b)) = (it.next().and_then(|s| s.parse().ok()), it.next().and_then(|s| s.parse().ok())) {
                    t.monster_skill_index.push((a, b));
                }
            }
            "STAGE_EXTRA_MONSTERS" => {
                if let (Some(sid), Some(mids)) = (it.next().and_then(|s| s.parse().ok()), it.next()) {
                    let list = mids.split(',').filter_map(|s| s.parse().ok()).collect();
                    t.stage_extra_monsters.push((sid, list));
                }
            }
            "FUNCTION_NODE_RULES" => {
                if let (Some(a), Some(b), Some(c)) = (
                    it.next().and_then(|s| s.parse().ok()),
                    it.next().and_then(|s| s.parse().ok()),
                    it.next().and_then(|s| s.parse().ok()),
                ) {
                    t.function_node_rules.push((a, b, c));
                }
            }
            "TM_FUNCTION_NODE_RULES" => {
                if let (Some(a), Some(b), Some(c)) = (
                    it.next().and_then(|s| s.parse().ok()),
                    it.next().and_then(|s| s.parse().ok()),
                    it.next().and_then(|s| s.parse().ok()),
                ) {
                    t.tm_function_node_rules.push((a, b, c));
                }
            }
            "STRONGH_DAILY_LIMITS" => {
                if let (Some(a), Some(b)) = (it.next().and_then(|s| s.parse().ok()), it.next().and_then(|s| s.parse().ok())) {
                    t.strongh_daily_limits.push((a, b));
                }
            }
            "TM_STRONGH_DAILY_LIMITS" => {
                if let (Some(a), Some(b)) = (it.next().and_then(|s| s.parse().ok()), it.next().and_then(|s| s.parse().ok())) {
                    t.tm_strongh_daily_limits.push((a, b));
                }
            }
            _ => {}
        }
    }
    t
});

pub static MONSTER_SKILL_PAIRS: LazyLock<&'static [(u32, u32)]> =
    LazyLock::new(|| TABLES.monster_skill_pairs.as_slice());
pub static MONSTER_SKILL_INDEX: LazyLock<&'static [(u64, u16)]> =
    LazyLock::new(|| TABLES.monster_skill_index.as_slice());
pub static STAGE_EXTRA_MONSTERS: LazyLock<&'static [(u32, Vec<u32>)]> =
    LazyLock::new(|| TABLES.stage_extra_monsters.as_slice());
pub static FUNCTION_NODE_RULES: LazyLock<&'static [(u32, u32, u32)]> =
    LazyLock::new(|| TABLES.function_node_rules.as_slice());
pub static TM_FUNCTION_NODE_RULES: LazyLock<&'static [(u32, u32, u32)]> =
    LazyLock::new(|| TABLES.tm_function_node_rules.as_slice());
pub static STRONGH_DAILY_LIMITS: LazyLock<&'static [(u32, u32)]> =
    LazyLock::new(|| TABLES.strongh_daily_limits.as_slice());
pub static TM_STRONGH_DAILY_LIMITS: LazyLock<&'static [(u32, u32)]> =
    LazyLock::new(|| TABLES.tm_strongh_daily_limits.as_slice());
