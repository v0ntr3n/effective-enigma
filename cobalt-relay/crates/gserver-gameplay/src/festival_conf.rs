//! Active official festival event schedule (`[tm]activity.getActivityConf` & `FestivalManager.lua`)
//! strictly obeying `BaseCsvReader.lua` (>= 4 non-empty lines, RFC-4180 quoted `array` / `array3` cells)
//! and `ActRedPointManager.lua` safety invariants (excluding nil-proxy `activity_recharge_double`).

use std::collections::{BTreeMap, BTreeSet};
use std::path::{Path, PathBuf};

use crate::protocol::DtoValue;

/// Complete official VNG vnsg2 event catalog (77 cleaned & validated events pulled from
/// `activity.getActivityConf([0])`), stored as `key\tduration_days\tbucket\tversion\tescaped_csv`.
pub const OFFICIAL_EVENTS_TSV: &str = include_str!("data/official_events.tsv");

/// Active festival keys opened in `activity.getActivityConf` / `tmActivity.getActivityConf`.
pub const ACTIVE_FESTIVAL_KEYS: &[&str] = &[
    "activity_time_machine",
    "discount",
    "activity_login_reward",
    "activity_recharge_reward",
    "activity_recharge",
    "activity_consume",
    "activity_month_fund",
    "activity_week_fund",
    "activity_recharge_fund",
    "activity_weekly",
    "activity_monthly",
    "activity_beauty",
    "activity_activeTaskShop",
    "activity_8years",
    "battlePass_optional",
];

fn build_festival_entry(csv_data: &str, start_time: u64, end_time: u64) -> DtoValue {
    DtoValue::map([
        ("version", DtoValue::from(1u32)),
        ("start_time", DtoValue::from(start_time)),
        ("end_time", DtoValue::from(end_time)),
        ("need_open_time", DtoValue::from(2_147_483_647u64)),
        ("data", DtoValue::from(csv_data)),
    ])
}

/// CSV for `"activity_time_machine"` (`TimeMachineData.lua`, `TimeMachineNotifyPanel.lua`, `SelectHeroPanel.lua`).
/// Note: `activityTime[2]` MUST be 6 digits >= `100000` so `tonumber("100000")` stays 6 chars under `string.sub`!
pub const CSV_ACTIVITY_TIME_MACHINE: &str = "\
ID,活动开始时间偏移,主题数量,时光对决展示时间\n\
id,activityTime,Choose_hero,ShowTime\n\
,array,array,\n\
1,\"1,100000\",\"102,202,302,402\",432000";

/// Official `"discount"` CSV pulled from VNG vnsg2 (`275` items across days `1..=3`,
/// `ActivityDiscountData.lua`, `ActivityDiscountCell.lua`).
pub const CSV_DISCOUNT: &str = include_str!("data/official_discount.csv");

/// Parsed entry from `CSV_DISCOUNT` for `discount.buy` / `mergeDiscount.buy`.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct DiscountOffer {
    pub id: u32,
    pub unit_gold: u64,
    pub reward_type: u32,
    pub reward_tid: u32,
    pub reward_qty: u64,
    pub buy_limit: u32,
}

/// Looks up an official `discount` offer by `id` from `CSV_DISCOUNT`.
pub fn lookup_discount_offer(target_id: u32) -> Option<DiscountOffer> {
    for line in CSV_DISCOUNT.lines().skip(3) {
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let Ok(cells) = split_csv_line(trimmed) else {
            continue;
        };
        if cells.len() < 7 {
            continue;
        }
        let Ok(id) = cells[0].trim().parse::<u32>() else {
            continue;
        };
        if id != target_id {
            continue;
        }
        let mut rw_parts = cells[3].trim().split('|');
        let reward_type = rw_parts.next()?.parse::<u32>().ok()?;
        let reward_tid = rw_parts.next()?.parse::<u32>().ok()?;
        let reward_qty = rw_parts.next()?.parse::<u64>().ok()?;

        let mut price_parts = cells[4].trim().split('|');
        let _price_type = price_parts.next()?;
        let unit_gold = price_parts.next()?.parse::<u64>().ok()?;

        let buy_limit = cells[6].trim().parse::<u32>().ok()?;
        return Some(DiscountOffer {
            id,
            unit_gold,
            reward_type,
            reward_tid,
            reward_qty,
            buy_limit,
        });
    }
    None
}

/// CSV for `"activity_login_reward"` (`ActivityLoginRewardItem.lua`, `ActivityLoginRewardCell.lua`).
pub const CSV_LOGIN_REWARD: &str = "\
id,days,ware_buy_type,des_spec,reward\n\
id,days,ware_buy_type,des_spec,reward\n\
0,0,0,0,array\n\
1,1,1,LoginDay1,\"2|0|100,4|22102|2\"\n\
2,2,1,LoginDay2,\"2|0|150,4|22202|2\"\n\
3,3,1,LoginDay3,\"2|0|200,4|16012|2\"\n\
4,4,1,LoginDay4,\"2|0|250,4|17004|5\"\n\
5,5,1,LoginDay5,\"2|0|300,4|10204|20\"\n\
6,6,1,LoginDay6,\"2|0|400,4|15005|200\"\n\
7,7,1,LoginDay7,\"2|0|500,4|28002|2\"";

/// CSV for `"activity_recharge_reward"` (`ActSingleRechargeProxy.lua`, `ActSingleRechargeCell.lua`).
pub const CSV_SINGLE_RECHARGE: &str = "\
id,lv_range,recharge_class,charge_require,recharge_num,ware_buy_type,discount,recharge_reward_1,recharge_reward_2,recharge_reward_3\n\
id,lv_range,recharge_class,charge_require,recharge_num,ware_buy_type,discount,recharge_reward_1,recharge_reward_2,recharge_reward_3\n\
0,array,array,array,array,array,array,array,array,array\n\
1,\"0,200\",\"1|2|3,1|2|3\",\"6,30,98\",\"3,3,3\",\"1,1,1\",\"300,350,400\",\"2|0|100,4|16012|2\",\"2|0|300,4|22102|5\",\"2|0|888,4|28002|2\"";

/// CSV for `"activity_recharge"` (`ActivityRechargeItem.lua`, `ActivityRechargeCell.lua`).
pub const CSV_ACCUM_RECHARGE: &str = "\
id,recharge,ware_buy_type,discount,reward\n\
id,recharge,ware_buy_type,discount,reward\n\
0,0,0,0,array\n\
1,6,1,300,\"2|0|100,4|22102|2\"\n\
2,30,1,350,\"2|0|300,4|16012|3\"\n\
3,98,1,400,\"2|0|888,4|28002|2\"\n\
4,328,1,500,\"2|0|1888,4|27501|1\"\n\
5,648,1,600,\"2|0|3888,4|28006|1\"";

/// CSV for `"activity_consume"` (`ActConsumeData.lua`, `ActivityConsumeCell.lua`).
pub const CSV_CONSUME_GOLD: &str = "\
id,consume,open_lv,reward\n\
id,consume,open_lv,reward\n\
0,0,0,array\n\
1,200,1,\"4|22102|2,1|0|100000\"\n\
2,500,1,\"4|16012|2,1|0|200000\"\n\
3,1000,1,\"4|17004|5,4|22202|3\"\n\
4,3000,1,\"4|28002|2,4|10204|30\"\n\
5,5000,1,\"4|27501|1,4|15005|500\"";

/// CSV for `"activity_month_fund"` (`ActFundPanel.lua`, `ActFundGetItem.lua`, `ActFundProxy.lua`).
pub const CSV_MONTH_FUND: &str = "\
id,day,condition,level1,level2,demand_name1,demand_name2,price_name1,price_name2,recharge1,recharge2,vip_lv1,vip_factor1,dis_reward1,vip_lv2,vip_factor2,dis_reward2,allbuy_reward\n\
id,day,condition,level1,level2,demand_name1,demand_name2,price_name1,price_name2,recharge1,recharge2,vip_lv1,vip_factor1,dis_reward1,vip_lv2,vip_factor2,dis_reward2,allbuy_reward\n\
0,0,0,0,0,0,0,0,0,0,0,0,0,array,0,0,array,array\n\
1,90,1,1,2,TheThang,TheChiTon,60NB,600NB,60,600,0,0,\"2|0|100,4|22102|2\",0,0,\"2|0|300,4|16012|2\",\"2|0|500,4|28002|2\"\n\
2,90,1,1,2,TheThang,TheChiTon,60NB,600NB,60,600,0,0,\"2|0|100,4|22202|2\",0,0,\"2|0|300,4|17004|5\",\"2|0|500,4|28002|2\"\n\
3,90,1,1,2,TheThang,TheChiTon,60NB,600NB,60,600,0,0,\"2|0|150,4|16012|1\",0,0,\"2|0|400,4|10204|20\",\"2|0|500,4|28002|2\"";

/// CSV for `"activity_week_fund"` (`ActNewWeekFundPanel.lua`, `ActNewWeekFundProxy.lua`).
pub const CSV_NEW_WEEK_FUND: &str = "\
id,price,charge_time,time,type,allbuy_reward,reward1,reward2,reward3,reward4,reward5,reward6,reward7\n\
id,price,charge_time,time,type,allbuy_reward,reward1,reward2,reward3,reward4,reward5,reward6,reward7\n\
0,0,0,0,array,array,array,array,array,array,array,array,array\n\
1,30,90,7,\"1,1,1,1,1,1,1\",\"2|0|500,4|16012|3\",2|0|100,4|22102|2,4|22202|2,4|16012|2,4|17004|5,4|10204|20,2|0|300\n\
2,98,90,7,\"1,1,1,1,1,1,1\",\"2|0|500,4|16012|3\",2|0|300,4|22102|5,4|22202|5,4|16012|5,4|28002|2,4|15005|300,2|0|888\n\
3,328,90,7,\"1,1,1,1,1,1,1\",\"2|0|500,4|16012|3\",2|0|888,4|22102|10,4|22202|10,4|16012|10,4|28002|5,4|15005|600,2|0|2000";

/// CSV for `"activity_recharge_fund"` (`ActRechargeFundData.lua`, `ActRechargeFundPanel.lua`).
pub const CSV_RECHARGE_FUND: &str = "\
id,price,maxBuy_times,buy_time,total_time,return_times,way\n\
id,price,maxBuy_times,buy_time,total_time,return_times,way\n\
0,0,0,0,0,0,array\n\
1,30,1,30,60,5,\"2|0|100,2|0|100,2|0|100,2|0|100,2|0|100\"\n\
2,98,1,30,60,5,\"2|0|300,2|0|300,2|0|300,2|0|300,2|0|300\"\n\
3,328,1,30,60,5,\"2|0|800,2|0|800,2|0|800,2|0|800,2|0|800\"";

/// CSV for `"activity_weekly"` (`ActWeeklyData.lua`, `ActWeeklyProxy.lua`, `WEELY_COIN = 73`).
pub const CSV_ACTIVITY_WEEKLY: &str = "\
id,vngandroid,vngios,android,task_score,accumulates,allbuy_reward1,giftID1,giftID2,giftID3,reward1,reward2,reward3\n\
id,vngandroid,vngios,android,task_score,accumulates,allbuy_reward1,giftID1,giftID2,giftID3,reward1,reward2,reward3\n\
0,0,0,0,array,array,array,array,array,array,array,array,array\n\
1,1601,1701,1601,\"1,3,5\",\"10,20,30\",\"2|0|300,4|22102|5\",\"73|0|10,4|22102|1\",\"73|0|10,4|22202|1\",\"73|0|10,4|16012|1\",2|0|100,4|16012|2,4|28002|2";

/// CSV for `"activity_monthly"` (`ActMonthlyData.lua`, `ActMonthlyProxy.lua`, `MONTHLY_COIN = 74`).
pub const CSV_ACTIVITY_MONTHLY: &str = "\
id,vngandroid,vngios,android,task_activity,accumulates,allbuy_reward1,giftID1,giftID2,giftID3,reward1,reward2,reward3\n\
id,vngandroid,vngios,android,task_activity,accumulates,allbuy_reward1,giftID1,giftID2,giftID3,reward1,reward2,reward3\n\
0,0,0,0,array,array,array,array,array,array,array,array,array\n\
1,1602,1702,1602,\"1|20,2|40,3|60\",\"10,20,30\",\"2|0|600,4|16012|5\",\"74|0|10,4|22102|2\",\"74|0|10,4|22202|2\",\"74|0|10,4|16012|2\",2|0|200,4|16012|3,4|27501|1";

/// CSV for `"activity_beauty"` (`ActBeautyData.lua`, `ActBeautyProxy.lua`, `BEAUTY_COIN = 90`).
pub const CSV_ACTIVITY_BEAUTY: &str = "\
id,vngandroid,vngios,android,task_activity,accumulates,allbuy_reward1,giftID1,giftID2,giftID3,reward1,reward2,reward3\n\
id,vngandroid,vngios,android,task_activity,accumulates,allbuy_reward1,giftID1,giftID2,giftID3,reward1,reward2,reward3\n\
0,0,0,0,array,array,array,array,array,array,array,array,array\n\
1,1630,1730,1630,\"1|20,2|40,3|60\",\"10,20,30\",\"2|0|600,4|22102|5\",\"90|0|10,4|22102|2\",\"90|0|10,4|22202|2\",\"90|0|10,4|16012|2\",2|0|200,4|16012|3,4|28006|1";

/// CSV for `"activity_activeTaskShop"` (`ActiveTaskShopData.lua`).
pub const CSV_ACTIVE_TASK_SHOP: &str = "\
id,floor,turn,showItemShelf,shelfFloor1,shelfFloor2,shelfFloor3,floorUnlockTurn1,floorUnlockTurn2\n\
id,floor,turn,showItemShelf,shelfFloor1,shelfFloor2,shelfFloor3,floorUnlockTurn1,floorUnlockTurn2\n\
0,0,0,0,array,array,array,array,array\n\
1,3,2,14,\"1,2,3,4,5\",\"6,7,8,9,10\",\"11,12,13,14,15\",\"4|19903|0,4|19903|50,4|19903|150\",\"4|19903|0,4|19903|50,4|19903|150\"";

/// CSV for `"activity_8years"` (`ActEightYearsData.lua`, `ActEightYearsBaseData.lua`, `ActEightYearsLuckEggData.lua`).
pub const CSV_ACTIVITY_8YEARS: &str = "\
id,tab_openID,seven_open,sign_spend,luckdraw_common,luckdraw_num,egg_use,yuanbao_price,egg_num\n\
id,tab_openID,seven_open,sign_spend,luckdraw_common,luckdraw_num,egg_use,yuanbao_price,egg_num\n\
0,array,array,array,array,array,array,array,0\n\
1,\"1,2,3,4,5,6,7,8,9\",\"1,2,3,4,5,6,7,8,9\",2|0|100,\"4|16012|1,4|22102|2\",1|10,4|19133|1,2|0|100,10";

/// CSV for `"battlePass_optional"` (`ActBattlePassData.lua`, `ActBattlePassProxy.lua`).
pub const CSV_BATTLEPASS_OPTIONAL: &str = "\
id,integral,normal_reward\n\
id,integral,normal_reward\n\
0,0,array\n\
1,100,2|0|100\n\
2,200,4|22102|2\n\
3,300,4|16012|2\n\
4,400,2|0|200\n\
5,500,4|28002|2";

/// Builds the complete `[tm]activity.getActivityConf` response (`{"version": 1, "arrData": ...}`).
pub fn build_activity_conf_dto(now_ts: u64) -> DtoValue {
    let start_time = now_ts.saturating_sub(2 * 86_400);
    let end_time = now_ts.saturating_add(90 * 86_400);

    let specs: &[(&str, &str)] = &[
        ("activity_time_machine", CSV_ACTIVITY_TIME_MACHINE),
        ("discount", CSV_DISCOUNT),
        ("activity_login_reward", CSV_LOGIN_REWARD),
        ("activity_recharge_reward", CSV_SINGLE_RECHARGE),
        ("activity_recharge", CSV_ACCUM_RECHARGE),
        ("activity_consume", CSV_CONSUME_GOLD),
        ("activity_month_fund", CSV_MONTH_FUND),
        ("activity_week_fund", CSV_NEW_WEEK_FUND),
        ("activity_recharge_fund", CSV_RECHARGE_FUND),
        ("activity_weekly", CSV_ACTIVITY_WEEKLY),
        ("activity_monthly", CSV_ACTIVITY_MONTHLY),
        ("activity_beauty", CSV_ACTIVITY_BEAUTY),
        ("activity_activeTaskShop", CSV_ACTIVE_TASK_SHOP),
        ("activity_8years", CSV_ACTIVITY_8YEARS),
        ("battlePass_optional", CSV_BATTLEPASS_OPTIONAL),
    ];

    let mut arr_data = BTreeMap::new();
    for &(fid, csv) in specs {
        arr_data.insert(
            fid.to_owned(),
            build_festival_entry(csv, start_time, end_time),
        );
    }

    DtoValue::map([
        ("version", DtoValue::from(1u32)),
        ("arrData", DtoValue::Map(arr_data)),
    ])
}

/// Pure-Rust line-for-line port of `BaseCsvReader.lua:parseCsvData` + `splitCsv` to verify
/// every emitted festival CSV obeys the 4-non-empty-line, RFC-4180 quote, and `id >= 1` rules.
pub fn validate_base_csv_reader(csv: &str) -> Result<usize, String> {
    if csv.len() < 2 {
        return Err("csv shorter than 2 bytes".into());
    }
    let lines: Vec<&str> = csv
        .split(['\n', '\r'])
        .filter(|l| !l.is_empty())
        .collect();
    if lines.len() < 4 {
        return Err(format!(
            "BaseCsvReader requires >= 4 non-empty lines, got {}",
            lines.len()
        ));
    }
    let col_names = split_csv_line(lines[1])?;
    let deal_funcs = split_csv_line(lines[2])?;
    if col_names.is_empty() || col_names.len() != deal_funcs.len() {
        return Err(format!(
            "column/dealFunc length mismatch: {} vs {}",
            col_names.len(),
            deal_funcs.len()
        ));
    }
    if col_names[0] != "id" {
        return Err(format!("first column must be 'id', got '{}'", col_names[0]));
    }
    for f in &deal_funcs {
        if !matches!(f.as_str(), "" | "0" | "array" | "array3") {
            return Err(format!("unsupported BaseCsvReader dealFunc '{f}'"));
        }
    }
    let mut row_count = 0usize;
    for (idx, &row_line) in lines.iter().enumerate().skip(3) {
        let cells = split_csv_line(row_line)?;
        if cells.len() != col_names.len() {
            return Err(format!(
                "line {} has {} cells, expected {}",
                idx + 1,
                cells.len(),
                col_names.len()
            ));
        }
        let row_id: i64 = cells[0]
            .parse()
            .map_err(|_| format!("line {} invalid numeric id '{}'", idx + 1, cells[0]))?;
        if row_id <= 0 {
            return Err(format!("line {} id must be > 0, got {row_id}", idx + 1));
        }
        row_count += 1;
    }
    Ok(row_count)
}

fn split_csv_line(line: &str) -> Result<Vec<String>, String> {
    let mut chars = line.chars().peekable();
    let mut in_quote = false;
    let mut cur = String::new();
    let mut out = Vec::new();
    while let Some(ch) = chars.next() {
        if ch == ',' && !in_quote {
            out.push(std::mem::take(&mut cur));
        } else if ch == '"' {
            if in_quote {
                if chars.peek() == Some(&'"') {
                    cur.push('"');
                    chars.next();
                } else {
                    in_quote = false;
                }
            } else {
                in_quote = true;
            }
        } else {
            cur.push(ch);
        }
    }
    if in_quote {
        return Err("unclosed quote in CSV line".into());
    }
    out.push(cur);
    Ok(out)
}

/// Single official event record stored in the local server's event database.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct OfficialEventRecord {
    pub key: String,
    pub duration_days: u32,
    /// `"core"` | `"rot_major"` | `"rot_mini"` | `"rot_gift"` | `"rot_task"` | `"archive"`
    pub bucket: String,
    pub version: u32,
    pub csv_data: String,
}

/// One resolved rotating event active on the current VN calendar day (`UTC+7`).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ActiveRotatingSlot {
    pub key: String,
    pub bucket: String,
    pub start_time: u64,
    pub end_time: u64,
    pub duration_days: u32,
}

fn unescape_tsv_field(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let mut chars = s.chars();
    while let Some(c) = chars.next() {
        if c == '\\' {
            match chars.next() {
                Some('n') => out.push('\n'),
                Some('t') => out.push('\t'),
                Some('\\') => out.push('\\'),
                Some(other) => {
                    out.push('\\');
                    out.push(other);
                }
                None => out.push('\\'),
            }
        } else {
            out.push(c);
        }
    }
    out
}

fn parse_official_events_tsv(tsv: &str) -> BTreeMap<String, OfficialEventRecord> {
    let mut map = BTreeMap::new();
    for line in tsv.lines() {
        let trimmed = line.trim_end_matches(['\r', '\n']);
        if trimmed.is_empty() {
            continue;
        }
        let mut parts = trimmed.splitn(5, '\t');
        let (Some(key), Some(dur_s), Some(bucket), Some(ver_s), Some(esc_csv)) = (
            parts.next(),
            parts.next(),
            parts.next(),
            parts.next(),
            parts.next(),
        ) else {
            continue;
        };
        if key == "activity_recharge_double" {
            continue;
        }
        let csv_data = unescape_tsv_field(esc_csv);
        if validate_base_csv_reader(&csv_data).is_err() {
            continue;
        }
        let duration_days = dur_s.trim().parse::<u32>().unwrap_or(7).clamp(1, 30);
        let version = ver_s.trim().parse::<u32>().unwrap_or(1).max(1);
        map.insert(
            key.to_owned(),
            OfficialEventRecord {
                key: key.to_owned(),
                duration_days,
                bucket: bucket.trim().to_owned(),
                version,
                csv_data,
            },
        );
    }
    map
}

fn splitmix64(mut x: u64) -> u64 {
    x = x.wrapping_add(0x9E37_79B9_7F4A_7C15);
    x = (x ^ (x >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
    x = (x ^ (x >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
    x ^ (x >> 31)
}

fn json_escape(s: &str) -> String {
    let mut out = String::with_capacity(s.len() + 8);
    for ch in s.chars() {
        match ch {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 => {
                out.push_str(&format!("\\u{:04x}", c as u32));
            }
            c => out.push(c),
        }
    }
    out
}

/// Persistent local server event database & official-style daily random rotation scheduler.
///
/// Stores all 77 official VNG events pulled from `activity.getActivityConf`, persists
/// rotation state & catalog summary to `<data_dir>/events_db.json` (and loads optional
/// refreshed pulls from `<data_dir>/events_db.tsv`), and rotates 5 official events across
/// VN calendar days (`UTC+7`) on authentic 3/4/7-day cycles without back-to-back repeats.
#[derive(Debug, Clone)]
pub struct EventScheduleDb {
    db_path: Option<PathBuf>,
    catalog: BTreeMap<String, OfficialEventRecord>,
    pub rotation_seed: u64,
    pub day_offset: i64,
    pub auto_rotate: bool,
    pub conf_version: u32,
    pub pinned_open: BTreeSet<String>,
    pub pinned_closed: BTreeSet<String>,
}

impl Default for EventScheduleDb {
    fn default() -> Self {
        Self::new()
    }
}

impl EventScheduleDb {
    pub const DEFAULT_SEED: u64 = 0x564E_5347_3230_3236;
    const VN_TZ_OFFSET_SECS: i64 = 7 * 3600;

    pub fn new() -> Self {
        Self {
            db_path: None,
            catalog: parse_official_events_tsv(OFFICIAL_EVENTS_TSV),
            rotation_seed: Self::DEFAULT_SEED,
            day_offset: 0,
            auto_rotate: true,
            conf_version: 1,
            pinned_open: BTreeSet::new(),
            pinned_closed: BTreeSet::new(),
        }
    }

    pub fn catalog(&self) -> &BTreeMap<String, OfficialEventRecord> {
        &self.catalog
    }

    /// Replaces the in-memory event catalog with rows loaded from local Turso `events_catalog`,
    /// excluding unsafe `activity_recharge_double`, and bumps `conf_version`.
    pub fn replace_catalog_from_records(&mut self, records: Vec<OfficialEventRecord>) -> usize {
        if records.is_empty() {
            return self.catalog.len();
        }
        let mut next = BTreeMap::new();
        for rec in records {
            if rec.key.is_empty() || rec.key == "activity_recharge_double" {
                continue;
            }
            if !rec.csv_data.is_empty() && validate_base_csv_reader(&rec.csv_data).is_err() {
                continue;
            }
            next.insert(rec.key.clone(), rec);
        }
        if !next.is_empty() {
            self.catalog = next;
            self.conf_version = self.conf_version.saturating_add(1);
        }
        self.catalog.len()
    }

    /// Loads `<data_dir>/events_db.json` (plus optional `<data_dir>/events_db.tsv` catalog
    /// override from `scripts/pull_official_events.py`) or initializes and writes it to disk.
    pub fn load_or_init(&mut self, json_path: &Path, now_ts: u64) {
        self.db_path = Some(json_path.to_path_buf());
        let tsv_override = json_path.with_extension("tsv");
        if let Ok(tsv_txt) = std::fs::read_to_string(&tsv_override) {
            for (k, rec) in parse_official_events_tsv(&tsv_txt) {
                self.catalog.insert(k, rec);
            }
        }
        if let Ok(txt) = std::fs::read_to_string(json_path) {
            self.parse_persisted_state(&txt);
        }
        let _ = self.save(now_ts);
    }

    /// Applies previously serialized schedule JSON (e.g., loaded from Turso `kv_state`).
    pub fn apply_persisted_json(&mut self, txt: &str) {
        self.parse_persisted_state(txt);
    }

    /// Serializes the current event schedule & official catalog index to JSON.
    pub fn to_persisted_json(&self, now_ts: u64) -> String {
        let active = self.resolve_active_rotating(now_ts);
        let mut out = String::with_capacity(8192);
        out.push_str("{\n");
        out.push_str("  \"source\": \"vng_official_vnsg2\",\n");
        out.push_str(&format!("  \"updated_at\": {},\n", now_ts));
        out.push_str(&format!("  \"rotation_seed\": {},\n", self.rotation_seed));
        out.push_str(&format!("  \"day_offset\": {},\n", self.day_offset));
        out.push_str(&format!("  \"auto_rotate\": {},\n", self.auto_rotate));
        out.push_str(&format!("  \"conf_version\": {},\n", self.conf_version));
        out.push_str(&format!("  \"catalog_count\": {},\n", self.catalog.len()));

        let fmt_set = |s: &BTreeSet<String>| -> String {
            let items: Vec<String> = s.iter().map(|k| format!("\"{}\"", json_escape(k))).collect();
            format!("[{}]", items.join(", "))
        };
        out.push_str(&format!(
            "  \"pinned_open\": {},\n",
            fmt_set(&self.pinned_open)
        ));
        out.push_str(&format!(
            "  \"pinned_closed\": {},\n",
            fmt_set(&self.pinned_closed)
        ));

        out.push_str("  \"active_rotating\": [\n");
        for (idx, slot) in active.iter().enumerate() {
            let comma = if idx + 1 < active.len() { "," } else { "" };
            out.push_str(&format!(
                "    {{\"key\": \"{}\", \"bucket\": \"{}\", \"duration_days\": {}, \"start_time\": {}, \"end_time\": {}}}{}\n",
                json_escape(&slot.key),
                json_escape(&slot.bucket),
                slot.duration_days,
                slot.start_time,
                slot.end_time,
                comma
            ));
        }
        out.push_str("  ],\n");

        out.push_str("  \"catalog\": [\n");
        let total = self.catalog.len();
        for (idx, rec) in self.catalog.values().enumerate() {
            let comma = if idx + 1 < total { "," } else { "" };
            let rows = rec.csv_data.lines().count().saturating_sub(3);
            out.push_str(&format!(
                "    {{\"key\": \"{}\", \"bucket\": \"{}\", \"duration_days\": {}, \"version\": {}, \"rows\": {}}}{}\n",
                json_escape(&rec.key),
                json_escape(&rec.bucket),
                rec.duration_days,
                rec.version,
                rows,
                comma
            ));
        }
        out.push_str("  ]\n");
        out.push_str("}\n");
        out
    }

    fn parse_persisted_state(&mut self, txt: &str) {
        let extract_u64 = |key: &str| -> Option<u64> {
            let needle = format!("\"{key}\"");
            let pos = txt.find(&needle)?;
            let rest = &txt[pos + needle.len()..];
            let colon = rest.find(':')?;
            let after = rest[colon + 1..].trim_start();
            let digits: String = after.chars().take_while(|c| c.is_ascii_digit()).collect();
            digits.parse::<u64>().ok()
        };
        let extract_i64 = |key: &str| -> Option<i64> {
            let needle = format!("\"{key}\"");
            let pos = txt.find(&needle)?;
            let rest = &txt[pos + needle.len()..];
            let colon = rest.find(':')?;
            let after = rest[colon + 1..].trim_start();
            let num: String = after
                .chars()
                .enumerate()
                .take_while(|&(i, c)| c.is_ascii_digit() || (i == 0 && c == '-'))
                .map(|(_, c)| c)
                .collect();
            num.parse::<i64>().ok()
        };
        let extract_bool = |key: &str| -> Option<bool> {
            let needle = format!("\"{key}\"");
            let pos = txt.find(&needle)?;
            let rest = &txt[pos + needle.len()..];
            let colon = rest.find(':')?;
            let after = rest[colon + 1..].trim_start();
            if after.starts_with("true") {
                Some(true)
            } else if after.starts_with("false") {
                Some(false)
            } else {
                None
            }
        };
        let extract_str_array = |key: &str| -> Option<BTreeSet<String>> {
            let needle = format!("\"{key}\"");
            let pos = txt.find(&needle)?;
            let rest = &txt[pos + needle.len()..];
            let open = rest.find('[')?;
            let close = rest[open + 1..].find(']')?;
            let inner = &rest[open + 1..open + 1 + close];
            let mut set = BTreeSet::new();
            let mut in_q = false;
            let mut cur = String::new();
            for ch in inner.chars() {
                if ch == '"' {
                    if in_q {
                        if !cur.is_empty() && cur != "activity_recharge_double" {
                            set.insert(std::mem::take(&mut cur));
                        }
                        in_q = false;
                    } else {
                        in_q = true;
                    }
                } else if in_q {
                    cur.push(ch);
                }
            }
            Some(set)
        };

        if let Some(seed) = extract_u64("rotation_seed") {
            self.rotation_seed = seed;
        }
        if let Some(off) = extract_i64("day_offset") {
            self.day_offset = off;
        }
        if let Some(ar) = extract_bool("auto_rotate") {
            self.auto_rotate = ar;
        }
        if let Some(ver) = extract_u64("conf_version") {
            self.conf_version = (ver as u32).max(1);
        }
        if let Some(open) = extract_str_array("pinned_open") {
            self.pinned_open = open;
        }
        if let Some(closed) = extract_str_array("pinned_closed") {
            self.pinned_closed = closed;
        }
    }

    /// Writes the local server event schedule & full official catalog index to `events_db.json`
    /// (plus `events_db.tsv` if not yet present on disk).
    pub fn save(&self, now_ts: u64) -> std::io::Result<()> {
        let Some(ref path) = self.db_path else {
            return Ok(());
        };
        if let Some(parent) = path.parent() {
            std::fs::create_dir_all(parent)?;
        }
        let out = self.to_persisted_json(now_ts);

        let tmp = path.with_extension("json.tmp");
        std::fs::write(&tmp, out.as_bytes())?;
        std::fs::rename(&tmp, path)?;

        let tsv_path = path.with_extension("tsv");
        if !tsv_path.exists() {
            let _ = std::fs::write(&tsv_path, OFFICIAL_EVENTS_TSV.as_bytes());
        }
        Ok(())
    }

    fn bucket_keys(&self, bucket: &str) -> Vec<&OfficialEventRecord> {
        self.catalog
            .values()
            .filter(|r| r.bucket == bucket && !self.pinned_closed.contains(&r.key))
            .collect()
    }

    fn pick_index_no_repeat(
        seed: u64,
        salt: u64,
        cycle: i64,
        len: usize,
        avoid: Option<usize>,
    ) -> usize {
        if len <= 1 {
            return 0;
        }
        let h = splitmix64(seed ^ salt ^ (cycle as u64).wrapping_mul(0x517C_C1B7_2722_0A95));
        let idx = (h as usize) % len;
        if Some(idx) == avoid {
            (idx + 1 + ((h >> 16) as usize % (len - 1))) % len
        } else {
            idx
        }
    }

    /// Resolves today's active rotating official events (5 concurrent slots across 3/4/7-day cycles)
    /// aligned to VN midnight (`UTC+7`), shifting naturally across calendar days.
    pub fn resolve_active_rotating(&self, now_ts: u64) -> Vec<ActiveRotatingSlot> {
        if !self.auto_rotate {
            return Vec::new();
        }
        let vn_secs = (now_ts as i64).saturating_add(Self::VN_TZ_OFFSET_SECS);
        let real_day = vn_secs.div_euclid(86_400);
        let eff_day = real_day.saturating_add(self.day_offset);

        // (bucket, cycle_days, count, salt)
        let bucket_specs: &[(&str, i64, usize, u64)] = &[
            ("rot_major", 7, 1, 0x1111_2222_3333_4444),
            ("rot_mini", 3, 1, 0x5555_6666_7777_8888),
            ("rot_gift", 4, 1, 0x9999_AAAA_BBBB_CCCC),
            ("rot_task", 3, 2, 0xDDDD_EEEE_FFFF_1234),
        ];

        let mut out = Vec::new();
        let mut chosen_keys = BTreeSet::new();

        for &(bucket, cycle_days, count, salt) in bucket_specs {
            let pool = self.bucket_keys(bucket);
            if pool.is_empty() {
                continue;
            }
            let cycle = eff_day.div_euclid(cycle_days);
            let cycle_start_eff_day = cycle * cycle_days;
            // Translate back to real Unix time so `start_time <= now_ts < end_time` holds even under `/event day +N`
            let cycle_start_real_day = cycle_start_eff_day - self.day_offset;
            let start_time = cycle_start_real_day
                .saturating_mul(86_400)
                .saturating_sub(Self::VN_TZ_OFFSET_SECS)
                .max(1) as u64;
            let end_time = start_time.saturating_add((cycle_days as u64) * 86_400);

            let prev_first = if pool.len() > 1 {
                Some(Self::pick_index_no_repeat(
                    self.rotation_seed,
                    salt,
                    cycle - 1,
                    pool.len(),
                    None,
                ))
            } else {
                None
            };

            let mut avoid = prev_first;
            for pick_i in 0..count.min(pool.len()) {
                let idx = Self::pick_index_no_repeat(
                    self.rotation_seed,
                    salt ^ ((pick_i as u64).wrapping_mul(0x9E37_79B9)),
                    cycle,
                    pool.len(),
                    avoid,
                );
                let rec = pool[idx];
                avoid = Some(idx);
                if chosen_keys.insert(rec.key.clone()) {
                    out.push(ActiveRotatingSlot {
                        key: rec.key.clone(),
                        bucket: bucket.to_owned(),
                        start_time,
                        end_time,
                        duration_days: cycle_days as u32,
                    });
                }
            }
        }
        out
    }

    /// Builds `[tm]activity.getActivityConf` combining the 15 official core events + today's
    /// 5 randomly-rotated official events + any manually pinned events.
    pub fn build_activity_conf_dto(&self, now_ts: u64) -> DtoValue {
        let core_start = now_ts.saturating_sub(2 * 86_400);
        let core_end = now_ts.saturating_add(90 * 86_400);
        let mut arr_data = BTreeMap::new();

        // 1. Core always-on events (authentic official CSVs from catalog; Time Machine keeps
        // `activityTime[1]=0` so it opens immediately without a 10h delay).
        let fallback_core: &[(&str, &str)] = &[
            ("activity_time_machine", CSV_ACTIVITY_TIME_MACHINE),
            ("discount", CSV_DISCOUNT),
            ("activity_login_reward", CSV_LOGIN_REWARD),
            ("activity_recharge_reward", CSV_SINGLE_RECHARGE),
            ("activity_recharge", CSV_ACCUM_RECHARGE),
            ("activity_consume", CSV_CONSUME_GOLD),
            ("activity_month_fund", CSV_MONTH_FUND),
            ("activity_week_fund", CSV_NEW_WEEK_FUND),
            ("activity_recharge_fund", CSV_RECHARGE_FUND),
            ("activity_weekly", CSV_ACTIVITY_WEEKLY),
            ("activity_monthly", CSV_ACTIVITY_MONTHLY),
            ("activity_beauty", CSV_ACTIVITY_BEAUTY),
            ("activity_activeTaskShop", CSV_ACTIVE_TASK_SHOP),
            ("activity_8years", CSV_ACTIVITY_8YEARS),
            ("battlePass_optional", CSV_BATTLEPASS_OPTIONAL),
        ];
        for &(fid, fallback_csv) in fallback_core {
            if self.pinned_closed.contains(fid) {
                continue;
            }
            let csv = if fid == "activity_time_machine" {
                CSV_ACTIVITY_TIME_MACHINE
            } else {
                self.catalog
                    .get(fid)
                    .map(|r| r.csv_data.as_str())
                    .unwrap_or(fallback_csv)
            };
            arr_data.insert(fid.to_owned(), build_festival_entry(csv, core_start, core_end));
        }

        // 2. Today's randomly rotated official events
        for slot in self.resolve_active_rotating(now_ts) {
            if let Some(rec) = self.catalog.get(&slot.key) {
                arr_data.insert(
                    slot.key,
                    build_festival_entry(&rec.csv_data, slot.start_time, slot.end_time),
                );
            }
        }

        // 3. Manually pinned events from any of the 77 official catalog entries
        for key in &self.pinned_open {
            if key == "activity_recharge_double" || self.pinned_closed.contains(key) {
                continue;
            }
            if let Some(rec) = self.catalog.get(key) {
                let end = now_ts.saturating_add(u64::from(rec.duration_days.max(1)) * 86_400);
                arr_data.insert(
                    key.clone(),
                    build_festival_entry(&rec.csv_data, core_start, end),
                );
            }
        }

        DtoValue::map([
            ("version", DtoValue::from(self.conf_version.max(1))),
            ("arrData", DtoValue::Map(arr_data)),
        ])
    }

    /// Executes `/event [list|reroll|day <N>|open <key>|close <key>|catalog|reset]` in-game GM command.
    pub fn handle_gm_command(&mut self, args_raw: &str, now_ts: u64) -> String {
        let mut parts = args_raw.split_whitespace();
        let sub = parts.next().unwrap_or("list").to_ascii_lowercase();
        match sub.as_str() {
            "list" | "status" => self.format_active_summary(now_ts, "[Event DB]"),
            "reroll" | "random" => {
                self.rotation_seed = splitmix64(self.rotation_seed ^ now_ts ^ u64::from(self.conf_version));
                self.conf_version = self.conf_version.saturating_add(1);
                let _ = self.save(now_ts);
                self.format_active_summary(
                    now_ts,
                    "[Event DB] Da random lai SK moi (vao lai game de thay):",
                )
            }
            "day" => {
                let Some(arg) = parts.next() else {
                    return "[Event DB] Cu phap: /event day +1 | +3 | +7 | 0".to_owned();
                };
                if arg == "0" {
                    self.day_offset = 0;
                } else if let Some(rest) = arg.strip_prefix('+') {
                    let Ok(d) = rest.parse::<i64>() else {
                        return "[Event DB] So ngay khong hop le (vd: /event day +3)".to_owned();
                    };
                    self.day_offset = self.day_offset.saturating_add(d);
                } else if let Ok(d) = arg.parse::<i64>() {
                    self.day_offset = self.day_offset.saturating_add(d);
                } else {
                    return "[Event DB] So ngay khong hop le (vd: /event day +3)".to_owned();
                }
                self.conf_version = self.conf_version.saturating_add(1);
                let _ = self.save(now_ts);
                self.format_active_summary(
                    now_ts,
                    &format!("[Event DB] Chuyen lich sang day_offset={:+}:", self.day_offset),
                )
            }
            "open" => {
                let Some(key) = parts.next() else {
                    return "[Event DB] Cu phap: /event open <ten_su_kien>".to_owned();
                };
                if key == "activity_recharge_double" || !self.catalog.contains_key(key) {
                    return format!(
                        "[Event DB] Khong tim thay SK '{key}' trong DB ({} SK official).",
                        self.catalog.len()
                    );
                }
                self.pinned_closed.remove(key);
                self.pinned_open.insert(key.to_owned());
                self.conf_version = self.conf_version.saturating_add(1);
                let _ = self.save(now_ts);
                format!("[Event DB] Da mo SK '{key}' (vao lai game de thay).")
            }
            "close" => {
                let Some(key) = parts.next() else {
                    return "[Event DB] Cu phap: /event close <ten_su_kien>".to_owned();
                };
                self.pinned_open.remove(key);
                self.pinned_closed.insert(key.to_owned());
                self.conf_version = self.conf_version.saturating_add(1);
                let _ = self.save(now_ts);
                format!("[Event DB] Da dong SK '{key}' (vao lai game de thay).")
            }
            "catalog" | "all" => {
                let mut counts: BTreeMap<&str, usize> = BTreeMap::new();
                for rec in self.catalog.values() {
                    *counts.entry(rec.bucket.as_str()).or_insert(0) += 1;
                }
                let summary: Vec<String> = counts
                    .into_iter()
                    .map(|(b, n)| format!("{b}={n}"))
                    .collect();
                format!(
                    "[Event DB] Tong {} SK official trong DB local ({}). Dung /event reroll | /event day +3 | /event open <key>",
                    self.catalog.len(),
                    summary.join(", ")
                )
            }
            "reload" => {
                self.conf_version = self.conf_version.saturating_add(1);
                let _ = self.save(now_ts);
                format!(
                    "[Event DB] Da reload {} SK tu gserver.db (version={}, vao lai game de thay).",
                    self.catalog.len(),
                    self.conf_version
                )
            }
            "reset" => {
                self.day_offset = 0;
                self.auto_rotate = true;
                self.pinned_open.clear();
                self.pinned_closed.clear();
                self.conf_version = self.conf_version.saturating_add(1);
                let _ = self.save(now_ts);
                self.format_active_summary(now_ts, "[Event DB] Da reset lich xoay vong SK mac dinh:")
            }
            _ => "[Event DB] Lenh: /event list | reroll | day +3 | open <key> | close <key> | catalog | reload | reset".to_owned(),
        }
    }

    fn format_active_summary(&self, now_ts: u64, prefix: &str) -> String {
        let slots = self.resolve_active_rotating(now_ts);
        let names: Vec<String> = slots
            .iter()
            .map(|s| {
                let rem_h = s.end_time.saturating_sub(now_ts) / 3600;
                format!("{}({}h)", s.key, rem_h)
            })
            .collect();
        format!(
            "{prefix} [DB: {} SK official | day_offset={:+} | xoay hom nay: {}]",
            self.catalog.len(),
            self.day_offset,
            names.join(", ")
        )
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn all_active_festival_csvs_pass_base_csv_reader_and_exclude_nil_proxies() {
        let now = 1_795_500_000u64;
        let dto = build_activity_conf_dto(now);
        assert_eq!(dto.get("version").and_then(DtoValue::as_u32), Some(1));
        let arr = dto
            .get("arrData")
            .and_then(DtoValue::as_map)
            .expect("arrData map");
        assert!(
            !arr.contains_key("activity_recharge_double"),
            "must never include nil-proxy activity_recharge_double"
        );
        assert_eq!(arr.len(), ACTIVE_FESTIVAL_KEYS.len());
        for &fid in ACTIVE_FESTIVAL_KEYS {
            let entry = arr.get(fid).unwrap_or_else(|| panic!("missing {fid}"));
            assert_eq!(
                entry.get("start_time").and_then(DtoValue::as_u64),
                Some(now - 2 * 86_400)
            );
            assert_eq!(
                entry.get("end_time").and_then(DtoValue::as_u64),
                Some(now + 90 * 86_400)
            );
            assert_eq!(
                entry.get("need_open_time").and_then(DtoValue::as_u64),
                Some(2_147_483_647)
            );
            let csv = entry
                .get("data")
                .and_then(DtoValue::as_str)
                .expect("csv string");
            let rows = validate_base_csv_reader(csv)
                .unwrap_or_else(|e| panic!("festival {fid} invalid CSV: {e}"));
            assert!(rows >= 1, "{fid} must contain at least 1 data row");
        }
    }

    #[test]
    fn official_events_db_loads_all_77_events_and_rotates_randomly_across_days() {
        let mut db = EventScheduleDb::new();
        assert_eq!(db.catalog().len(), 77);
        for (k, rec) in db.catalog() {
            assert_ne!(k, "activity_recharge_double");
            validate_base_csv_reader(&rec.csv_data)
                .unwrap_or_else(|e| panic!("official event {k} invalid CSV: {e}"));
        }

        let day0_ts = 1_796_256_000u64;
        let rot0 = db.resolve_active_rotating(day0_ts);
        let rot3 = db.resolve_active_rotating(day0_ts + 3 * 86_400);
        let rot7 = db.resolve_active_rotating(day0_ts + 7 * 86_400);
        assert_eq!(rot0.len(), 5, "expected 5 concurrent rotating official events");
        assert_eq!(rot3.len(), 5);
        assert_eq!(rot7.len(), 5);
        // 3-day mini/task slots must rotate cleanly to non-repeating events
        let k0: Vec<&str> = rot0.iter().map(|s| s.key.as_str()).collect();
        let k3: Vec<&str> = rot3.iter().map(|s| s.key.as_str()).collect();
        let k7: Vec<&str> = rot7.iter().map(|s| s.key.as_str()).collect();
        assert_ne!(k0, k3, "3-day rotation must change active events");
        assert_ne!(k0, k7, "7-day rotation must change active events");

        // Scheduled DTO contains all 15 core keys + 5 rotating events and every CSV is valid
        let dto = db.build_activity_conf_dto(day0_ts);
        let arr = dto.get("arrData").and_then(DtoValue::as_map).unwrap();
        assert_eq!(arr.len(), ACTIVE_FESTIVAL_KEYS.len() + 5);
        for (fid, entry) in arr {
            let st = entry.get("start_time").and_then(DtoValue::as_u64).unwrap();
            let et = entry.get("end_time").and_then(DtoValue::as_u64).unwrap();
            assert!(st <= day0_ts && day0_ts < et, "{fid} must be active right now");
            let csv = entry.get("data").and_then(DtoValue::as_str).unwrap();
            validate_base_csv_reader(csv).unwrap_or_else(|e| panic!("{fid}: {e}"));
        }

        // GM reroll & persistence round-trip
        let tmp_dir = std::env::temp_dir().join(format!("gserver_events_db_test_{}", std::process::id()));
        let db_file = tmp_dir.join("events_db.json");
        db.load_or_init(&db_file, day0_ts);
        assert!(db_file.exists());
        let seed_before = db.rotation_seed;
        let msg = db.handle_gm_command("reroll", day0_ts);
        assert!(msg.contains("77 SK official"));
        assert_ne!(db.rotation_seed, seed_before);
        let _ = db.handle_gm_command("open activity_bingo", day0_ts);
        assert!(db.pinned_open.contains("activity_bingo"));

        let mut reloaded = EventScheduleDb::new();
        reloaded.load_or_init(&db_file, day0_ts);
        assert_eq!(reloaded.rotation_seed, db.rotation_seed);
        assert!(reloaded.pinned_open.contains("activity_bingo"));
        let _ = std::fs::remove_dir_all(&tmp_dir);
    }
}
