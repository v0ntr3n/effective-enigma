//! Active official festival event schedule (`[tm]activity.getActivityConf` & `FestivalManager.lua`)
//! strictly obeying `BaseCsvReader.lua` and `ActRedPointManager.lua` safety invariants.

use std::collections::{BTreeMap, BTreeSet, HashMap};
use std::path::{Path, PathBuf};
use std::sync::{Arc, LazyLock, OnceLock};

use arc_swap::ArcSwapOption;
use serde_json::{json, Value as Json};

use crate::protocol::DtoValue;

fn official_events_tsv() -> &'static str {
    static TSV: OnceLock<String> = OnceLock::new();
    TSV.get_or_init(|| crate::decode_zlib_str(include_bytes!("data/official_events.tsv.zlib")))
}

fn csv_discount() -> &'static str {
    static CSV: OnceLock<String> = OnceLock::new();
    CSV.get_or_init(|| crate::decode_zlib_str(include_bytes!("data/official_discount.csv.zlib")))
}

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

const CSV_ACTIVITY_TIME_MACHINE: &str = "ID,活动开始时间偏移,主题数量,时光对决展示时间\nid,activityTime,Choose_hero,ShowTime\n,array,array,\n1,\"1,100000\",\"102,202,302,402\",432000";

fn core_festival_specs() -> [(&'static str, &'static str); 15] {
    [
        ("activity_time_machine", CSV_ACTIVITY_TIME_MACHINE),
        ("discount", csv_discount()),
        ("activity_login_reward", "id,days,ware_buy_type,des_spec,reward\nid,days,ware_buy_type,des_spec,reward\n0,0,0,0,array\n1,1,1,LoginDay1,\"2|0|100,4|22102|2\"\n2,2,1,LoginDay2,\"2|0|150,4|22202|2\"\n3,3,1,LoginDay3,\"2|0|200,4|16012|2\"\n4,4,1,LoginDay4,\"2|0|250,4|17004|5\"\n5,5,1,LoginDay5,\"2|0|300,4|10204|20\"\n6,6,1,LoginDay6,\"2|0|400,4|15005|200\"\n7,7,1,LoginDay7,\"2|0|500,4|28002|2\""),
        ("activity_recharge_reward", "id,lv_range,recharge_class,charge_require,recharge_num,ware_buy_type,discount,recharge_reward_1,recharge_reward_2,recharge_reward_3\nid,lv_range,recharge_class,charge_require,recharge_num,ware_buy_type,discount,recharge_reward_1,recharge_reward_2,recharge_reward_3\n0,array,array,array,array,array,array,array,array,array\n1,\"0,200\",\"1|2|3,1|2|3\",\"6,30,98\",\"3,3,3\",\"1,1,1\",\"300,350,400\",\"2|0|100,4|16012|2\",\"2|0|300,4|22102|5\",\"2|0|888,4|28002|2\""),
        ("activity_recharge", "id,recharge,ware_buy_type,discount,reward\nid,recharge,ware_buy_type,discount,reward\n0,0,0,0,array\n1,6,1,300,\"2|0|100,4|22102|2\"\n2,30,1,350,\"2|0|300,4|16012|3\"\n3,98,1,400,\"2|0|888,4|28002|2\"\n4,328,1,500,\"2|0|1888,4|27501|1\"\n5,648,1,600,\"2|0|3888,4|28006|1\""),
        ("activity_consume", "id,consume,open_lv,reward\nid,consume,open_lv,reward\n0,0,0,array\n1,200,1,\"4|22102|2,1|0|100000\"\n2,500,1,\"4|16012|2,1|0|200000\"\n3,1000,1,\"4|17004|5,4|22202|3\"\n4,3000,1,\"4|28002|2,4|10204|30\"\n5,5000,1,\"4|27501|1,4|15005|500\""),
        ("activity_month_fund", "id,day,condition,level1,level2,demand_name1,demand_name2,price_name1,price_name2,recharge1,recharge2,vip_lv1,vip_factor1,dis_reward1,vip_lv2,vip_factor2,dis_reward2,allbuy_reward\nid,day,condition,level1,level2,demand_name1,demand_name2,price_name1,price_name2,recharge1,recharge2,vip_lv1,vip_factor1,dis_reward1,vip_lv2,vip_factor2,dis_reward2,allbuy_reward\n0,0,0,0,0,0,0,0,0,0,0,0,0,array,0,0,array,array\n1,90,1,1,2,TheThang,TheChiTon,60NB,600NB,60,600,0,0,\"2|0|100,4|22102|2\",0,0,\"2|0|300,4|16012|2\",\"2|0|500,4|28002|2\"\n2,90,1,1,2,TheThang,TheChiTon,60NB,600NB,60,600,0,0,\"2|0|100,4|22202|2\",0,0,\"2|0|300,4|17004|5\",\"2|0|500,4|28002|2\"\n3,90,1,1,2,TheThang,TheChiTon,60NB,600NB,60,600,0,0,\"2|0|150,4|16012|1\",0,0,\"2|0|400,4|10204|20\",\"2|0|500,4|28002|2\""),
        ("activity_week_fund", "id,price,charge_time,time,type,allbuy_reward,reward1,reward2,reward3,reward4,reward5,reward6,reward7\nid,price,charge_time,time,type,allbuy_reward,reward1,reward2,reward3,reward4,reward5,reward6,reward7\n0,0,0,0,array,array,array,array,array,array,array,array,array\n1,30,90,7,\"1,1,1,1,1,1,1\",\"2|0|500,4|16012|3\",2|0|100,4|22102|2,4|22202|2,4|16012|2,4|17004|5,4|10204|20,2|0|300\n2,98,90,7,\"1,1,1,1,1,1,1\",\"2|0|500,4|16012|3\",2|0|300,4|22102|5,4|22202|5,4|16012|5,4|28002|2,4|15005|300,2|0|888\n3,328,90,7,\"1,1,1,1,1,1,1\",\"2|0|500,4|16012|3\",2|0|888,4|22102|10,4|22202|10,4|16012|10,4|28002|5,4|15005|600,2|0|2000"),
        ("activity_recharge_fund", "id,price,maxBuy_times,buy_time,total_time,return_times,way\nid,price,maxBuy_times,buy_time,total_time,return_times,way\n0,0,0,0,0,0,array\n1,30,1,30,60,5,\"2|0|100,2|0|100,2|0|100,2|0|100,2|0|100\"\n2,98,1,30,60,5,\"2|0|300,2|0|300,2|0|300,2|0|300,2|0|300\"\n3,328,1,30,60,5,\"2|0|800,2|0|800,2|0|800,2|0|800,2|0|800\""),
        ("activity_weekly", "id,vngandroid,vngios,android,task_score,accumulates,allbuy_reward1,giftID1,giftID2,giftID3,reward1,reward2,reward3\nid,vngandroid,vngios,android,task_score,accumulates,allbuy_reward1,giftID1,giftID2,giftID3,reward1,reward2,reward3\n0,0,0,0,array,array,array,array,array,array,array,array,array\n1,1601,1701,1601,\"1,3,5\",\"10,20,30\",\"2|0|300,4|22102|5\",\"73|0|10,4|22102|1\",\"73|0|10,4|22202|1\",\"73|0|10,4|16012|1\",2|0|100,4|16012|2,4|28002|2"),
        ("activity_monthly", "id,vngandroid,vngios,android,task_activity,accumulates,allbuy_reward1,giftID1,giftID2,giftID3,reward1,reward2,reward3\nid,vngandroid,vngios,android,task_activity,accumulates,allbuy_reward1,giftID1,giftID2,giftID3,reward1,reward2,reward3\n0,0,0,0,array,array,array,array,array,array,array,array,array\n1,1602,1702,1602,\"1|20,2|40,3|60\",\"10,20,30\",\"2|0|600,4|16012|5\",\"74|0|10,4|22102|2\",\"74|0|10,4|22202|2\",\"74|0|10,4|16012|2\",2|0|200,4|16012|3,4|27501|1"),
        ("activity_beauty", "id,vngandroid,vngios,android,task_activity,accumulates,allbuy_reward1,giftID1,giftID2,giftID3,reward1,reward2,reward3\nid,vngandroid,vngios,android,task_activity,accumulates,allbuy_reward1,giftID1,giftID2,giftID3,reward1,reward2,reward3\n0,0,0,0,array,array,array,array,array,array,array,array,array\n1,1630,1730,1630,\"1|20,2|40,3|60\",\"10,20,30\",\"2|0|600,4|22102|5\",\"90|0|10,4|22102|2\",\"90|0|10,4|22202|2\",\"90|0|10,4|16012|2\",2|0|200,4|16012|3,4|28006|1"),
        ("activity_activeTaskShop", "id,floor,turn,showItemShelf,shelfFloor1,shelfFloor2,shelfFloor3,floorUnlockTurn1,floorUnlockTurn2\nid,floor,turn,showItemShelf,shelfFloor1,shelfFloor2,shelfFloor3,floorUnlockTurn1,floorUnlockTurn2\n0,0,0,0,array,array,array,array,array\n1,3,2,14,\"1,2,3,4,5\",\"6,7,8,9,10\",\"11,12,13,14,15\",\"4|19903|0,4|19903|50,4|19903|150\",\"4|19903|0,4|19903|50,4|19903|150\""),
        ("activity_8years", "id,tab_openID,seven_open,sign_spend,luckdraw_common,luckdraw_num,egg_use,yuanbao_price,egg_num\nid,tab_openID,seven_open,sign_spend,luckdraw_common,luckdraw_num,egg_use,yuanbao_price,egg_num\n0,array,array,array,array,array,array,array,0\n1,\"1,2,3,4,5,6,7,8,9\",\"1,2,3,4,5,6,7,8,9\",2|0|100,\"4|16012|1,4|22102|2\",1|10,4|19133|1,2|0|100,10"),
        ("battlePass_optional", "id,integral,normal_reward\nid,integral,normal_reward\n0,0,array\n1,100,2|0|100\n2,200,4|22102|2\n3,300,4|16012|2\n4,400,2|0|200\n5,500,4|28002|2"),
    ]
}

fn build_festival_entry(csv_data: &str, start_time: u64, end_time: u64) -> DtoValue {
    DtoValue::map([
        ("version", DtoValue::from(1u32)),
        ("start_time", DtoValue::from(start_time)),
        ("end_time", DtoValue::from(end_time)),
        ("need_open_time", DtoValue::from(2_147_483_647u64)),
        ("data", DtoValue::from(csv_data)),
    ])
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct DiscountOffer {
    pub id: u32,
    pub unit_gold: u64,
    pub reward_type: u32,
    pub reward_tid: u32,
    pub reward_qty: u64,
    pub buy_limit: u32,
}

fn parse_discount_offer_row(cells: &[String]) -> Option<DiscountOffer> {
    if cells.len() < 7 {
        return None;
    }
    let id = cells[0].trim().parse::<u32>().ok()?;
    let mut rw = cells[3].trim().split('|');
    let (reward_type, reward_tid, reward_qty) = (
        rw.next()?.parse().ok()?,
        rw.next()?.parse().ok()?,
        rw.next()?.parse().ok()?,
    );
    let mut pr = cells[4].trim().split('|');
    let (_, unit_gold) = (pr.next()?, pr.next()?.parse().ok()?);
    let buy_limit = cells[6].trim().parse().ok()?;
    Some(DiscountOffer {
        id,
        unit_gold,
        reward_type,
        reward_tid,
        reward_qty,
        buy_limit,
    })
}

static DISCOUNT_OFFERS_MAP: LazyLock<HashMap<u32, DiscountOffer>> = LazyLock::new(|| {
    let mut map = HashMap::new();
    for line in csv_discount().lines().skip(3) {
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }
        let Ok(cells) = split_csv_line(trimmed) else {
            continue;
        };
        if let Some(offer) = parse_discount_offer_row(&cells) {
            map.entry(offer.id).or_insert(offer);
        }
    }
    map
});

pub fn lookup_discount_offer(target_id: u32) -> Option<DiscountOffer> {
    DISCOUNT_OFFERS_MAP.get(&target_id).copied()
}

fn core_event_window(fid: &str, eff_day: i64, day_offset: i64, dur: u32) -> (u64, u64) {
    if fid == "activity_time_machine" {
        let t = EventScheduleDb::vn_day_start_ts(eff_day);
        (t.saturating_sub(12 * 86_400), t.saturating_add(9 * 86_400))
    } else {
        EventScheduleDb::recurring_window(eff_day, day_offset, dur)
    }
}

pub fn build_activity_conf_dto(now_ts: u64) -> DtoValue {
    let eff_day = EventScheduleDb::vn_day_bucket(now_ts);
    let catalog = &*BASE_OFFICIAL_EVENTS_CATALOG;
    let arr_data: BTreeMap<String, DtoValue> = core_festival_specs()
        .into_iter()
        .map(|(fid, fallback_csv)| {
            let dur = catalog.get(fid).map_or(7, |r| r.duration_days);
            let (start_time, end_time) = core_event_window(fid, eff_day, 0, dur);
            let csv = if fid == "activity_time_machine" {
                CSV_ACTIVITY_TIME_MACHINE
            } else {
                catalog
                    .get(fid)
                    .map_or(fallback_csv, |r| r.csv_data.as_str())
            };
            (
                fid.to_owned(),
                build_festival_entry(csv, start_time, end_time),
            )
        })
        .collect();
    DtoValue::map([
        ("version", DtoValue::from(1u32)),
        ("arrData", DtoValue::Map(arr_data)),
    ])
}

pub fn validate_base_csv_reader(csv: &str) -> Result<usize, String> {
    if csv.len() < 2 {
        return Err("csv shorter than 2 bytes".into());
    }
    let lines: Vec<&str> = csv.split(['\n', '\r']).filter(|l| !l.is_empty()).collect();
    if lines.len() < 4 {
        return Err(format!(
            "BaseCsvReader requires >= 4 non-empty lines, got {}",
            lines.len()
        ));
    }
    let (col_names, deal_funcs) = (split_csv_line(lines[1])?, split_csv_line(lines[2])?);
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
    if let Some(f) = deal_funcs
        .iter()
        .find(|f| !matches!(f.as_str(), "" | "0" | "array" | "array3"))
    {
        return Err(format!("unsupported BaseCsvReader dealFunc '{f}'"));
    }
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
    }
    Ok(lines.len() - 3)
}

pub(crate) fn split_csv_line(line: &str) -> Result<Vec<String>, String> {
    let mut chars = line.chars().peekable();
    let (mut in_quote, mut cur, mut out) = (false, String::new(), Vec::new());
    while let Some(ch) = chars.next() {
        if ch == ',' && !in_quote {
            out.push(std::mem::take(&mut cur));
        } else if ch == '"' {
            if in_quote && chars.peek() == Some(&'"') {
                cur.push('"');
                chars.next();
            } else {
                in_quote = !in_quote;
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

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct OfficialEventRecord {
    pub key: String,
    pub duration_days: u32,
    pub bucket: String,
    pub version: u32,
    pub csv_data: String,
}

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
        let mut p = trimmed.splitn(5, '\t');
        let (Some(key), Some(dur_s), Some(bucket), Some(ver_s), Some(esc_csv)) =
            (p.next(), p.next(), p.next(), p.next(), p.next())
        else {
            continue;
        };
        if key == "activity_recharge_double" {
            continue;
        }
        let csv_data = unescape_tsv_field(esc_csv);
        if validate_base_csv_reader(&csv_data).is_err() {
            continue;
        }
        map.insert(
            key.to_owned(),
            OfficialEventRecord {
                key: key.to_owned(),
                duration_days: dur_s.trim().parse::<u32>().unwrap_or(7).clamp(1, 30),
                bucket: bucket.trim().to_owned(),
                version: ver_s.trim().parse::<u32>().unwrap_or(1).max(1),
                csv_data,
            },
        );
    }
    map
}

static BASE_OFFICIAL_EVENTS_CATALOG: LazyLock<Arc<BTreeMap<String, OfficialEventRecord>>> =
    LazyLock::new(|| Arc::new(parse_official_events_tsv(official_events_tsv())));

pub(crate) fn official_event_csv(key: &str) -> Option<&'static str> {
    BASE_OFFICIAL_EVENTS_CATALOG
        .get(key)
        .map(|r| r.csv_data.as_str())
}

fn splitmix64(mut x: u64) -> u64 {
    x = x.wrapping_add(0x9E37_79B9_7F4A_7C15);
    x = (x ^ (x >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
    x = (x ^ (x >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
    x ^ (x >> 31)
}

#[derive(Clone)]
struct ActivityConfCacheEntry {
    day_bucket: i64,
    conf_version: u32,
    rotation_seed: u64,
    day_offset: i64,
    auto_rotate: bool,
    pinned_open: BTreeSet<String>,
    pinned_closed: BTreeSet<String>,
    dto: DtoValue,
}

#[derive(Default)]
struct ActivityConfCache(ArcSwapOption<ActivityConfCacheEntry>);

impl std::fmt::Debug for ActivityConfCache {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str("ActivityConfCache(..)")
    }
}

impl Clone for ActivityConfCache {
    fn clone(&self) -> Self {
        Self(ArcSwapOption::new(self.0.load_full()))
    }
}

#[derive(Debug, Clone)]
pub struct EventScheduleDb {
    db_path: Option<PathBuf>,
    catalog: Arc<BTreeMap<String, OfficialEventRecord>>,
    pub rotation_seed: u64,
    pub day_offset: i64,
    pub auto_rotate: bool,
    pub conf_version: u32,
    pub pinned_open: BTreeSet<String>,
    pub pinned_closed: BTreeSet<String>,
    conf_cache: ActivityConfCache,
}

impl Default for EventScheduleDb {
    fn default() -> Self {
        Self::new()
    }
}

impl EventScheduleDb {
    pub const DEFAULT_SEED: u64 = 0x564E_5347_3230_3236;
    const VN_TZ_OFFSET_SECS: i64 = gserver_player::UTC7_OFFSET_SECS as i64;

    pub fn new() -> Self {
        Self {
            db_path: None,
            catalog: Arc::clone(&BASE_OFFICIAL_EVENTS_CATALOG),
            rotation_seed: Self::DEFAULT_SEED,
            day_offset: 0,
            auto_rotate: true,
            conf_version: 1,
            pinned_open: BTreeSet::new(),
            pinned_closed: BTreeSet::new(),
            conf_cache: ActivityConfCache::default(),
        }
    }

    fn invalidate_conf_cache(&self) {
        self.conf_cache.0.store(None);
    }

    pub(crate) fn vn_day_bucket(now_ts: u64) -> i64 {
        gserver_player::logical_day_index(now_ts) as i64
    }

    fn vn_day_start_ts(vn_day: i64) -> u64 {
        vn_day
            .saturating_mul(86_400)
            .saturating_sub(Self::VN_TZ_OFFSET_SECS)
            .max(1) as u64
    }

    /// Computes a VN-midnight-aligned (`00:00:00 UTC+7`) recurring `[start_time, end_time)` window
    /// matching the event's exact official `duration_days`.
    pub(crate) fn recurring_window(
        eff_day: i64,
        day_offset: i64,
        duration_days: u32,
    ) -> (u64, u64) {
        let dur = i64::from(duration_days.max(1));
        let cycle = eff_day.div_euclid(dur);
        let start_day = cycle.saturating_mul(dur).saturating_sub(day_offset);
        let start_time = Self::vn_day_start_ts(start_day);
        let end_time = start_time.saturating_add((dur as u64).saturating_mul(86_400));
        (start_time, end_time)
    }

    /// Deterministic Fisher-Yates permutation of `0..len` for a given `(seed, salt, cycle)`,
    /// avoiding a back-to-back repeat of `avoid_first` when `len > 1`.
    fn permute_indices(
        seed: u64,
        salt: u64,
        cycle: i64,
        len: usize,
        avoid_first: Option<usize>,
    ) -> Vec<usize> {
        let mut order: Vec<usize> = (0..len).collect();
        if len <= 1 {
            return order;
        }
        let mut state =
            splitmix64(seed ^ salt ^ (cycle as u64).wrapping_mul(0x517C_C1B7_2722_0A95));
        for i in (1..len).rev() {
            state = splitmix64(state ^ (i as u64));
            let j = (state as usize) % (i + 1);
            order.swap(i, j);
        }
        if let Some(prev_last) = avoid_first {
            if order[0] == prev_last {
                let swap_with = 1 + ((splitmix64(state) as usize) % (len - 1));
                order.swap(0, swap_with);
            }
        }
        order
    }

    pub fn catalog(&self) -> &BTreeMap<String, OfficialEventRecord> {
        &self.catalog
    }

    pub fn replace_catalog_from_records(&mut self, records: Vec<OfficialEventRecord>) -> usize {
        let next: BTreeMap<String, OfficialEventRecord> = records
            .into_iter()
            .filter(|r| {
                !r.key.is_empty()
                    && r.key != "activity_recharge_double"
                    && (r.csv_data.is_empty() || validate_base_csv_reader(&r.csv_data).is_ok())
            })
            .map(|r| (r.key.clone(), r))
            .collect();
        if !next.is_empty() {
            self.catalog = Arc::new(next);
            self.conf_version = self.conf_version.saturating_add(1);
            self.invalidate_conf_cache();
        }
        self.catalog.len()
    }

    pub fn load_or_init(&mut self, json_path: &Path, now_ts: u64) {
        self.db_path = Some(json_path.to_path_buf());
        if let Ok(tsv_txt) = std::fs::read_to_string(json_path.with_extension("tsv")) {
            let parsed = parse_official_events_tsv(&tsv_txt);
            if !parsed.is_empty() {
                Arc::make_mut(&mut self.catalog).extend(parsed);
            }
        }
        if let Ok(txt) = std::fs::read_to_string(json_path) {
            self.apply_persisted_json(&txt);
        }
        self.invalidate_conf_cache();
        let _ = self.save(now_ts);
    }

    pub fn apply_persisted_json(&mut self, txt: &str) {
        let Ok(v) = serde_json::from_str::<Json>(txt) else {
            return;
        };
        if let Some(seed) = v.get("rotation_seed").and_then(Json::as_u64) {
            self.rotation_seed = seed;
        }
        if let Some(off) = v.get("day_offset").and_then(Json::as_i64) {
            self.day_offset = off;
        }
        if let Some(ar) = v.get("auto_rotate").and_then(Json::as_bool) {
            self.auto_rotate = ar;
        }
        if let Some(ver) = v.get("conf_version").and_then(Json::as_u64) {
            self.conf_version = (ver as u32).max(1);
        }
        let to_set = |k: &str| {
            v.get(k).and_then(Json::as_array).map(|arr| {
                arr.iter()
                    .filter_map(Json::as_str)
                    .filter(|s| !s.is_empty() && *s != "activity_recharge_double")
                    .map(str::to_owned)
                    .collect::<BTreeSet<_>>()
            })
        };
        if let Some(open) = to_set("pinned_open") {
            self.pinned_open = open;
        }
        if let Some(closed) = to_set("pinned_closed") {
            self.pinned_closed = closed;
        }
        self.invalidate_conf_cache();
    }

    pub fn to_persisted_json(&self, now_ts: u64) -> String {
        let active: Vec<Json> = self
            .resolve_active_rotating(now_ts)
            .into_iter()
            .map(|s| {
                json!({
                    "key": s.key, "bucket": s.bucket, "duration_days": s.duration_days,
                    "start_time": s.start_time, "end_time": s.end_time
                })
            })
            .collect();
        let cat: Vec<Json> = self
            .catalog
            .values()
            .map(|r| {
                json!({
                    "key": r.key, "bucket": r.bucket, "duration_days": r.duration_days,
                    "version": r.version, "rows": r.csv_data.lines().count().saturating_sub(3)
                })
            })
            .collect();
        serde_json::to_string_pretty(&json!({
            "source": "vng_official_vnsg2",
            "updated_at": now_ts,
            "rotation_seed": self.rotation_seed,
            "day_offset": self.day_offset,
            "auto_rotate": self.auto_rotate,
            "conf_version": self.conf_version,
            "catalog_count": self.catalog.len(),
            "pinned_open": self.pinned_open,
            "pinned_closed": self.pinned_closed,
            "active_rotating": active,
            "catalog": cat,
        }))
        .unwrap_or_else(|_| "{}".into())
    }

    pub fn save(&self, now_ts: u64) -> std::io::Result<()> {
        let Some(ref path) = self.db_path else {
            return Ok(());
        };
        if let Some(parent) = path.parent() {
            std::fs::create_dir_all(parent)?;
        }
        let tmp = path.with_extension("json.tmp");
        std::fs::write(&tmp, self.to_persisted_json(now_ts).as_bytes())?;
        std::fs::rename(&tmp, path)?;
        let tsv_path = path.with_extension("tsv");
        if !tsv_path.exists() {
            let _ = std::fs::write(&tsv_path, official_events_tsv().as_bytes());
        }
        Ok(())
    }

    fn resolve_single_track_slot(
        pool: &[&OfficialEventRecord],
        eff_day: i64,
        day_offset: i64,
        seed: u64,
        salt: u64,
        bucket: &str,
    ) -> Option<ActiveRotatingSlot> {
        if pool.is_empty() {
            return None;
        }
        let total_days: i64 = pool
            .iter()
            .map(|r| i64::from(r.duration_days.max(1)))
            .sum::<i64>()
            .max(1);
        let cycle = eff_day.div_euclid(total_days);
        let day_in_cycle = eff_day.rem_euclid(total_days);
        let prev_last = (pool.len() > 1).then(|| {
            let prev = Self::permute_indices(seed, salt, cycle - 1, pool.len(), None);
            *prev.last().unwrap_or(&0)
        });
        let order = Self::permute_indices(seed, salt, cycle, pool.len(), prev_last);
        let mut cursor = 0i64;
        for &idx in &order {
            let rec = pool[idx];
            let dur = i64::from(rec.duration_days.max(1));
            if day_in_cycle < cursor + dur {
                let start_day = cycle
                    .saturating_mul(total_days)
                    .saturating_add(cursor)
                    .saturating_sub(day_offset);
                let start_time = Self::vn_day_start_ts(start_day);
                let end_time = start_time.saturating_add((dur as u64).saturating_mul(86_400));
                return Some(ActiveRotatingSlot {
                    key: rec.key.clone(),
                    bucket: bucket.to_owned(),
                    start_time,
                    end_time,
                    duration_days: rec.duration_days.max(1),
                });
            }
            cursor += dur;
        }
        None
    }

    fn resolve_paired_track_slots(
        pool: &[&OfficialEventRecord],
        eff_day: i64,
        day_offset: i64,
        seed: u64,
        salt: u64,
        bucket: &str,
        count: usize,
    ) -> Vec<ActiveRotatingSlot> {
        if pool.is_empty() || count == 0 {
            return Vec::new();
        }
        let pair_dur = pool
            .first()
            .map_or(3, |r| i64::from(r.duration_days.max(1)));
        let slots_per_round = pool.len().div_ceil(count).max(1) as i64;
        let round_days = slots_per_round.saturating_mul(pair_dur);
        let round = eff_day.div_euclid(round_days);
        let slot_in_round = (eff_day.rem_euclid(round_days) / pair_dur) as usize;
        let order = Self::permute_indices(seed, salt, round, pool.len(), None);
        let start_day = round
            .saturating_mul(round_days)
            .saturating_add((slot_in_round as i64).saturating_mul(pair_dur))
            .saturating_sub(day_offset);
        let start_time = Self::vn_day_start_ts(start_day);
        let mut out = Vec::new();
        for offset in 0..count.min(pool.len()) {
            let idx = order[(slot_in_round * count + offset) % pool.len()];
            let rec = pool[idx];
            let dur = rec.duration_days.max(1);
            let end_time = start_time.saturating_add(u64::from(dur).saturating_mul(86_400));
            out.push(ActiveRotatingSlot {
                key: rec.key.clone(),
                bucket: bucket.to_owned(),
                start_time,
                end_time,
                duration_days: dur,
            });
        }
        out
    }

    pub fn resolve_active_rotating(&self, now_ts: u64) -> Vec<ActiveRotatingSlot> {
        if !self.auto_rotate {
            return Vec::new();
        }
        let eff_day = Self::vn_day_bucket(now_ts).saturating_add(self.day_offset);
        let specs: &[(&str, usize, u64)] = &[
            ("rot_major", 1, 0x1111_2222_3333_4444),
            ("rot_mini", 1, 0x5555_6666_7777_8888),
            ("rot_gift", 1, 0x9999_AAAA_BBBB_CCCC),
            ("rot_task", 2, 0xDDDD_EEEE_FFFF_1234),
        ];
        let (mut out, mut chosen) = (Vec::new(), BTreeSet::new());
        for &(bucket, count, salt) in specs {
            let pool: Vec<&OfficialEventRecord> = self
                .catalog
                .values()
                .filter(|r| r.bucket == bucket && !self.pinned_closed.contains(&r.key))
                .collect();
            if pool.is_empty() {
                continue;
            }
            if count == 1 {
                if let Some(slot) = Self::resolve_single_track_slot(
                    &pool,
                    eff_day,
                    self.day_offset,
                    self.rotation_seed,
                    salt,
                    bucket,
                ) {
                    if chosen.insert(slot.key.clone()) {
                        out.push(slot);
                    }
                }
            } else {
                for slot in Self::resolve_paired_track_slots(
                    &pool,
                    eff_day,
                    self.day_offset,
                    self.rotation_seed,
                    salt,
                    bucket,
                    count,
                ) {
                    if chosen.insert(slot.key.clone()) {
                        out.push(slot);
                    }
                }
            }
        }
        out
    }

    /// Resolves the active `(start_time, end_time)` window for any scheduled event key
    /// (core recurring, rotating track, or GM `pinned_open`).
    pub fn event_window(&self, key: &str, now_ts: u64) -> Option<(u64, u64)> {
        if self.pinned_closed.contains(key) || key == "activity_recharge_double" {
            return None;
        }
        let eff_day = Self::vn_day_bucket(now_ts).saturating_add(self.day_offset);
        if let Some(slot) = self
            .resolve_active_rotating(now_ts)
            .into_iter()
            .find(|s| s.key == key)
        {
            return Some((slot.start_time, slot.end_time));
        }
        if ACTIVE_FESTIVAL_KEYS.contains(&key) {
            let dur = self.catalog.get(key).map_or(7, |r| r.duration_days);
            return Some(core_event_window(key, eff_day, self.day_offset, dur));
        }
        if self.pinned_open.contains(key) {
            if let Some(rec) = self.catalog.get(key) {
                let start = Self::vn_day_start_ts(Self::vn_day_bucket(now_ts));
                let end = start.saturating_add(u64::from(rec.duration_days.max(1)) * 86_400);
                return Some((start, end));
            }
        }
        None
    }

    pub fn build_activity_conf_dto(&self, now_ts: u64) -> DtoValue {
        let day_bucket = Self::vn_day_bucket(now_ts);
        let eff_version = self.conf_version.max(1);
        if let Some(entry) = self.conf_cache.0.load().as_deref() {
            if entry.day_bucket == day_bucket
                && entry.conf_version == eff_version
                && entry.rotation_seed == self.rotation_seed
                && entry.day_offset == self.day_offset
                && entry.auto_rotate == self.auto_rotate
                && entry.pinned_open == self.pinned_open
                && entry.pinned_closed == self.pinned_closed
            {
                return entry.dto.clone();
            }
        }

        let eff_day = day_bucket.saturating_add(self.day_offset);
        let mut arr_data = BTreeMap::new();
        for (fid, fallback_csv) in core_festival_specs() {
            if self.pinned_closed.contains(fid) {
                continue;
            }
            let (csv, dur) = if fid == "activity_time_machine" {
                (CSV_ACTIVITY_TIME_MACHINE, 21)
            } else if let Some(rec) = self.catalog.get(fid) {
                (rec.csv_data.as_str(), rec.duration_days)
            } else {
                (fallback_csv, 7)
            };
            let (core_start, core_end) = core_event_window(fid, eff_day, self.day_offset, dur);
            arr_data.insert(
                fid.to_owned(),
                build_festival_entry(csv, core_start, core_end),
            );
        }
        for slot in self.resolve_active_rotating(now_ts) {
            if let Some(rec) = self.catalog.get(&slot.key) {
                arr_data.insert(
                    slot.key,
                    build_festival_entry(&rec.csv_data, slot.start_time, slot.end_time),
                );
            }
        }
        let today_start = Self::vn_day_start_ts(day_bucket);
        for key in &self.pinned_open {
            if key != "activity_recharge_double" && !self.pinned_closed.contains(key) {
                if let Some(rec) = self.catalog.get(key) {
                    let end =
                        today_start.saturating_add(u64::from(rec.duration_days.max(1)) * 86_400);
                    arr_data.insert(
                        key.clone(),
                        build_festival_entry(&rec.csv_data, today_start, end),
                    );
                }
            }
        }
        let dto = DtoValue::map([
            ("version", DtoValue::from(eff_version)),
            ("arrData", DtoValue::Map(arr_data)),
        ]);
        self.conf_cache
            .0
            .store(Some(Arc::new(ActivityConfCacheEntry {
                day_bucket,
                conf_version: eff_version,
                rotation_seed: self.rotation_seed,
                day_offset: self.day_offset,
                auto_rotate: self.auto_rotate,
                pinned_open: self.pinned_open.clone(),
                pinned_closed: self.pinned_closed.clone(),
                dto: dto.clone(),
            })));
        dto
    }

    pub fn handle_gm_command(&mut self, args_raw: &str, now_ts: u64) -> String {
        let mut parts = args_raw.split_whitespace();
        match parts.next().unwrap_or("list").to_ascii_lowercase().as_str() {
            "list" | "status" => self.format_active_summary(now_ts, "[Event DB]"),
            "reroll" | "random" => {
                self.rotation_seed = splitmix64(self.rotation_seed ^ now_ts ^ u64::from(self.conf_version));
                self.bump_and_save(now_ts);
                self.format_active_summary(now_ts, "[Event DB] Da random lai SK moi (vao lai game de thay):")
            }
            "day" => {
                let Some(arg) = parts.next() else {
                    return "[Event DB] Cu phap: /event day +1 | +3 | +7 | 0".into();
                };
                if arg == "0" {
                    self.day_offset = 0;
                } else if let Ok(d) = arg.trim_start_matches('+').parse::<i64>() {
                    self.day_offset = self.day_offset.saturating_add(d);
                } else {
                    return "[Event DB] So ngay khong hop le (vd: /event day +3)".into();
                }
                self.bump_and_save(now_ts);
                self.format_active_summary(now_ts, &format!("[Event DB] Chuyen lich sang day_offset={:+}:", self.day_offset))
            }
            "open" => {
                let Some(key) = parts.next() else {
                    return "[Event DB] Cu phap: /event open <ten_su_kien>".into();
                };
                if key == "activity_recharge_double" || !self.catalog.contains_key(key) {
                    return format!("[Event DB] Khong tim thay SK '{key}' trong DB ({} SK official).", self.catalog.len());
                }
                self.pinned_closed.remove(key);
                self.pinned_open.insert(key.to_owned());
                self.bump_and_save(now_ts);
                format!("[Event DB] Da mo SK '{key}' (vao lai game de thay).")
            }
            "close" => {
                let Some(key) = parts.next() else {
                    return "[Event DB] Cu phap: /event close <ten_su_kien>".into();
                };
                self.pinned_open.remove(key);
                self.pinned_closed.insert(key.to_owned());
                self.bump_and_save(now_ts);
                format!("[Event DB] Da dong SK '{key}' (vao lai game de thay).")
            }
            "catalog" | "all" => {
                let mut counts: BTreeMap<&str, usize> = BTreeMap::new();
                for rec in self.catalog.values() {
                    *counts.entry(rec.bucket.as_str()).or_insert(0) += 1;
                }
                let summary: Vec<String> = counts.into_iter().map(|(b, n)| format!("{b}={n}")).collect();
                format!("[Event DB] Tong {} SK official trong DB local ({}). Dung /event reroll | /event day +3 | /event open <key>", self.catalog.len(), summary.join(", "))
            }
            "reload" => {
                self.bump_and_save(now_ts);
                format!("[Event DB] Da reload {} SK tu gserver.db (version={}, vao lai game de thay).", self.catalog.len(), self.conf_version)
            }
            "reset" => {
                self.day_offset = 0;
                self.auto_rotate = true;
                self.pinned_open.clear();
                self.pinned_closed.clear();
                self.bump_and_save(now_ts);
                self.format_active_summary(now_ts, "[Event DB] Da reset lich xoay vong SK mac dinh:")
            }
            "next" | "schedule" => {
                let mut lines = Vec::new();
                for slot in self.resolve_active_rotating(now_ts) {
                    let next_slots = self.resolve_active_rotating(slot.end_time + 60);
                    let next_name = next_slots
                        .iter()
                        .find(|n| n.bucket == slot.bucket && n.key != slot.key)
                        .map(|n| format!("{}({}d)", n.key, n.duration_days))
                        .unwrap_or_else(|| "auto".into());
                    let rem_h = slot.end_time.saturating_sub(now_ts) / 3600;
                    lines.push(format!(
                        "{}: {} (con {}h/{}d) -> ke tiep {}",
                        slot.bucket, slot.key, rem_h, slot.duration_days, next_name
                    ));
                }
                format!("[Event DB] Lich luan phien official: {}", lines.join(" | "))
            }
            _ => "[Event DB] Lenh: /event list | schedule | reroll | day +3 | open <key> | close <key> | catalog | reload | reset".into(),
        }
    }

    fn bump_and_save(&mut self, now_ts: u64) {
        self.conf_version = self.conf_version.saturating_add(1);
        self.invalidate_conf_cache();
        let _ = self.save(now_ts);
    }

    fn format_active_summary(&self, now_ts: u64, prefix: &str) -> String {
        let names: Vec<String> = self
            .resolve_active_rotating(now_ts)
            .iter()
            .map(|s| format!("{}({}h)", s.key, s.end_time.saturating_sub(now_ts) / 3600))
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
        let arr = dto.get("arrData").and_then(DtoValue::as_map).unwrap();
        assert!(!arr.contains_key("activity_recharge_double"));
        assert_eq!(arr.len(), ACTIVE_FESTIVAL_KEYS.len());
        for &fid in ACTIVE_FESTIVAL_KEYS {
            let entry = &arr[fid];
            let st = entry.get("start_time").and_then(DtoValue::as_u64).unwrap();
            let et = entry.get("end_time").and_then(DtoValue::as_u64).unwrap();
            let expected_dur = u64::from(
                BASE_OFFICIAL_EVENTS_CATALOG
                    .get(fid)
                    .map_or(7, |r| r.duration_days),
            ) * 86_400;
            assert!(
                st <= now && now < et,
                "{fid} must cover now_ts ({st} <= {now} < {et})"
            );
            assert_eq!(
                et - st,
                expected_dur,
                "{fid} must match official VNG duration_days"
            );
            assert_eq!(
                (st as i64 + EventScheduleDb::VN_TZ_OFFSET_SECS).rem_euclid(86_400),
                0,
                "{fid} start_time must align to 00:00:00 UTC+7"
            );
            assert_eq!(
                entry.get("need_open_time").and_then(DtoValue::as_u64),
                Some(2_147_483_647)
            );
            let rows =
                validate_base_csv_reader(entry.get("data").and_then(DtoValue::as_str).unwrap())
                    .unwrap();
            assert!(rows >= 1, "{fid} must contain at least 1 data row");
        }
    }

    #[test]
    fn official_events_db_loads_all_77_events_and_rotates_randomly_across_days() {
        let mut db = EventScheduleDb::new();
        assert_eq!(db.catalog().len(), 77);
        for (k, rec) in db.catalog() {
            assert_ne!(k, "activity_recharge_double");
            validate_base_csv_reader(&rec.csv_data).unwrap();
        }
        let day0_ts = 1_796_256_000u64;
        let keys = |d: u64| -> Vec<String> {
            let r = db.resolve_active_rotating(day0_ts + d * 86_400);
            assert_eq!(r.len(), 5);
            for slot in &r {
                let rec = db.catalog().get(&slot.key).unwrap();
                assert_eq!(
                    slot.duration_days, rec.duration_days,
                    "{} must keep exact official duration_days",
                    slot.key
                );
                assert_eq!(
                    slot.end_time - slot.start_time,
                    u64::from(rec.duration_days) * 86_400
                );
                assert_eq!(
                    (slot.start_time as i64 + EventScheduleDb::VN_TZ_OFFSET_SECS)
                        .rem_euclid(86_400),
                    0
                );
            }
            r.into_iter().map(|s| s.key).collect()
        };
        let (k0, k3, k10) = (keys(0), keys(3), keys(10));
        assert_ne!(k0, k3);
        assert_ne!(k0, k10);

        let dto = db.build_activity_conf_dto(day0_ts);
        let arr = dto.get("arrData").and_then(DtoValue::as_map).unwrap();
        assert_eq!(arr.len(), ACTIVE_FESTIVAL_KEYS.len() + 5);
        for (fid, entry) in arr {
            let st = entry.get("start_time").and_then(DtoValue::as_u64).unwrap();
            let et = entry.get("end_time").and_then(DtoValue::as_u64).unwrap();
            assert!(st <= day0_ts && day0_ts < et, "{fid}");
            validate_base_csv_reader(entry.get("data").and_then(DtoValue::as_str).unwrap())
                .unwrap();
        }

        let tmp_dir =
            std::env::temp_dir().join(format!("gserver_events_db_test_{}", std::process::id()));
        let db_file = tmp_dir.join("events_db.json");
        db.load_or_init(&db_file, day0_ts);
        assert!(db_file.exists());
        let seed_before = db.rotation_seed;
        assert!(db
            .handle_gm_command("reroll", day0_ts)
            .contains("77 SK official"));
        assert_ne!(db.rotation_seed, seed_before);
        let _ = db.handle_gm_command("open activity_bingo", day0_ts);
        assert!(db.pinned_open.contains("activity_bingo"));

        let mut reloaded = EventScheduleDb::new();
        reloaded.load_or_init(&db_file, day0_ts);
        assert_eq!(reloaded.rotation_seed, db.rotation_seed);
        assert!(reloaded.pinned_open.contains("activity_bingo"));
        let _ = std::fs::remove_dir_all(&tmp_dir);
    }

    #[test]
    fn discount_lookup_catalog_sharing_and_activity_conf_cache_invalidation_work() {
        assert!(!DISCOUNT_OFFERS_MAP.is_empty());
        let (&sample_id, &sample_offer) = DISCOUNT_OFFERS_MAP.iter().next().unwrap();
        assert_eq!(lookup_discount_offer(sample_id), Some(sample_offer));
        assert_eq!(lookup_discount_offer(u32::MAX), None);

        let db1 = EventScheduleDb::new();
        let db2 = EventScheduleDb::new();
        assert!(Arc::ptr_eq(&db1.catalog, &db2.catalog));

        let mut db = EventScheduleDb::new();
        let base_ts = 1_796_256_000u64;
        let dto_first = db.build_activity_conf_dto(base_ts);
        let dto_same_day = db.build_activity_conf_dto(base_ts + 60);
        assert_eq!(dto_first, dto_same_day);

        let _ = db.handle_gm_command("open activity_bingo", base_ts + 60);
        let dto_after_open = db.build_activity_conf_dto(base_ts + 60);
        assert_ne!(dto_first.get("version"), dto_after_open.get("version"));
        assert!(dto_after_open
            .get("arrData")
            .and_then(DtoValue::as_map)
            .unwrap()
            .contains_key("activity_bingo"));

        let dto_next_cycle = db.build_activity_conf_dto(base_ts + 3 * 86_400);
        assert_ne!(dto_after_open, dto_next_cycle);
    }

    #[test]
    fn sequential_official_rotation_covers_every_bucket_with_exact_durations_and_zero_gaps() {
        let mut db = EventScheduleDb::new();
        let base_ts = 1_796_256_000u64; // 00:00 UTC
        let mut seen_major = BTreeSet::new();
        let mut seen_mini = BTreeSet::new();
        let mut seen_gift = BTreeSet::new();
        let mut seen_task = BTreeSet::new();
        for day in 0..90u64 {
            let ts = base_ts + day * 86_400;
            let slots = db.resolve_active_rotating(ts);
            assert_eq!(
                slots.len(),
                5,
                "day {day} must always have 5 rotating slots"
            );
            for s in slots {
                assert!(s.start_time <= ts && ts < s.end_time);
                let rec = db.catalog().get(&s.key).unwrap();
                assert_eq!(s.duration_days, rec.duration_days);
                assert_eq!(
                    s.end_time - s.start_time,
                    u64::from(rec.duration_days) * 86_400
                );
                match s.bucket.as_str() {
                    "rot_major" => {
                        seen_major.insert(s.key);
                    }
                    "rot_mini" => {
                        seen_mini.insert(s.key);
                    }
                    "rot_gift" => {
                        seen_gift.insert(s.key);
                    }
                    "rot_task" => {
                        seen_task.insert(s.key);
                    }
                    _ => {}
                }
            }
        }
        assert_eq!(
            seen_major.len(),
            10,
            "all 10 rot_major events must rotate within 90 days"
        );
        assert_eq!(
            seen_mini.len(),
            11,
            "all 11 rot_mini events must rotate within 90 days"
        );
        assert_eq!(
            seen_gift.len(),
            5,
            "all 5 rot_gift events must rotate within 90 days"
        );
        assert_eq!(
            seen_task.len(),
            4,
            "all 4 rot_task events must rotate within 90 days"
        );
        let sched = db.handle_gm_command("schedule", base_ts);
        assert!(sched.contains("Lich luan phien official"));
        assert!(db.event_window("discount", base_ts).is_some());
    }

    #[test]
    fn discount_red_gold_plus_catalog_is_synced_and_buyable() {
        let client_csv = BASE_OFFICIAL_EVENTS_CATALOG
            .get("discount")
            .expect("discount must exist in official_events catalog")
            .csv_data
            .trim();
        assert_eq!(
            csv_discount().trim(),
            client_csv,
            "official_discount.csv.zlib and official_events.tsv.zlib discount CSV must stay in sync"
        );
        let total_rows = validate_base_csv_reader(client_csv).unwrap();
        assert_eq!(total_rows, 389);

        // Verify all 38 added Red/Gold/DarkGold/PurpleGold/ColorGold offers across all 3 days (IDs 276..=389)
        for id in 276..=389u32 {
            let offer = lookup_discount_offer(id)
                .unwrap_or_else(|| panic!("missing discount offer id={id}"));
            assert_eq!(offer.reward_type, 4);
            assert!(offer.reward_tid > 0);
            assert!(offer.reward_qty > 0);
            assert!((200..=1000).contains(&offer.unit_gold));
            assert_eq!(offer.buy_limit, 200);
        }
        // Spot-check Bảo Ấn-Tinh Hoa (10027), Trang Bị Thái Kim Hồn (19106), Túi Chọn Thái Kim Hồn (20101)
        assert_eq!(lookup_discount_offer(276).unwrap().reward_tid, 10027);
        assert_eq!(lookup_discount_offer(290).unwrap().reward_tid, 19106);
        assert_eq!(lookup_discount_offer(313).unwrap().reward_tid, 20101);
    }
}
