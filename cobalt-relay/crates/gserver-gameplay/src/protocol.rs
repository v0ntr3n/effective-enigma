use std::collections::BTreeMap;
use std::fmt;

pub mod rpc {
    pub const USER_LOGIN: &str = "user.login";
    pub const USER_USER_LOGIN: &str = "user.userLogin";
    pub const USER_GET_USER: &str = "user.getUser";
    pub const USER_CREATE_USER: &str = "user.createUser";
    pub const USER_BEFORE_LOGIN_BATTLE: &str = "user.beforLoginBattle";
    pub const BAG_INFO: &str = "bag.bagInfo";
    pub const BAG_SELL_ITEMS: &str = "bag.sellItems";
    pub const BAG_OPEN_GRID_BY_GOLD: &str = "bag.openGridByGold";
    pub const HERO_GET_ALL: &str = "hero.getAllHeroes";
    pub const FORMATION_GET_POSITION_INFO: &str = "formation.getPositionInfo";
    pub const CITY_ENTER: &str = "city.enter";
    pub const CITY_LEAVE: &str = "city.leave";
    pub const CITY_GET_ENTER_LIST: &str = "city.getEnterList";
    pub const CITY_ENTER_SHADOW_INFO: &str = "city.enterShadowInfo";
    pub const TOWN_MOVE: &str = "town.move";
    pub const ROYALCITY_ENTER: &str = "imperialcity.enter";
    pub const ROYALCITY_LEAVE: &str = "imperialcity.leave";
    pub const ROYALCITY_MOVE: &str = "imperialcity.move";
    pub const IMPERIALCITY_HOST: &str = "imperialcity.getImperialCityHost";
    pub const IMPERIALCITY_LOGIN: &str = "imperialcity.login";
    pub const CASTLE_GET_INFO: &str = "castle.getInfo";
    pub const HALL_GET_INFO: &str = "hall.getInfo";
    pub const MARKET_GET_INFO: &str = "market.getInfo";
    pub const WORKSHOP_GET_INFO: &str = "workshop.getInfo";
    pub const SMITHY_GET_INFO: &str = "smithy.getInfo";
    pub const CHAT_SEND_WORLD: &str = "chat.sendWorld";
    pub const CHAT_GET_WORLD_LAST: &str = "chat.getWorldLastMsgs";
    pub const CHAT_SEND_PERSONAL: &str = "chat.sendPersonal";
    pub const CHAT_GET_PERSONAL_LAST: &str = "chat.getPersonalLastMsgs";
    pub const CHAT_SEND_GUILD: &str = "chat.sendGuild";
    pub const CHAT_GET_GUILD_LAST: &str = "chat.getGuildLastMsgs";
    pub const CHAT_SEND_CROSS_GUILD: &str = "chat.sendCrossGuild";
    pub const CHAT_GET_CROSS_GUILD_LAST: &str = "chat.getCrossGuildLastMsgs";
    pub const CHAT_SEND_CROSS_TEAM: &str = "chat.sendCrossGuildTeam";
    pub const CHAT_GET_CROSS_TEAM_LAST: &str = "chat.getCrossGuildTeamLastMsgs";
    pub const CHAT_SEND_COUNTRY: &str = "chat.sendCountry";
    pub const CHAT_GET_COUNTRY_LAST: &str = "chat.getCountryLastMsgs";
    pub const CHAT_GET_LAST_MAIN_POP: &str = "chat.getLastMainPop";
    pub const TM_CHAT_SEND_CROSS_GUILD: &str = "tmChat.sendCrossGuild";
    pub const TM_CHAT_GET_CROSS_GUILD_LAST: &str = "tmChat.getCrossGuildLastMsgs";
    pub const MAIL_GET_LIST: &str = "mail.getMailBoxList";
    pub const MAIL_READ_ALL: &str = "mail.readAllMail";
    pub const MAIL_SEND: &str = "mail.sendMail";
    pub const MAIL_DRAW_ITEMS: &str = "mail.drawMailItems";
    pub const MAIL_DRAW_ALL_ITEMS: &str = "mail.drawAllMailItems";
    pub const REWARD_GET_LIST: &str = "reward.getRewardList";
    pub const REWARD_RECEIVE: &str = "reward.receiveReward";
    pub const REWARD_RECEIVE_BY_RID_ARR: &str = "reward.receiveByRidArr";
    pub const REWARD_GIFT_BY_CODE: &str = "reward.giftByCode";
    pub const SHOP_GET_INFO: &str = "shop.getInfo";
    pub const SHOP_BUY: &str = "shop.buy";
    pub const SHOP_REFRESH: &str = "shop.refresh";
    pub const SHOP_MULTI_REFRESH: &str = "shop.multiRefresh";
    pub const SHOP_QUICK_BUY: &str = "shop.quickBuy";
    pub const SHOP_AUTO_BUY: &str = "shop.normalShopAutoBuy";
    pub const RAFFLE_GET_INFO: &str = "raffle.getInfo";
    pub const RAFFLE_SINGLE: &str = "raffle.singleRaffle";
    pub const RAFFLE_AUTO: &str = "raffle.autoRaffle";
    pub const RAFFLE_MULTI: &str = "raffle.multiRaffle";
    pub const RAFFLE_HOT: &str = "raffle.raffleHot";
    pub const RAFFLE_MULTI_HOT: &str = "raffle.multiRaffleHot";
    pub const RAFFLE_RED: &str = "raffle.raffleRed";
    pub const RAFFLE_BUY_TOKEN: &str = "raffle.buyToken";
    pub const RAFFLE_RECEIVE_LUCK: &str = "raffle.receiveLuckHeroGift";
    pub const RAFFLE_RECEIVE_LUCK_HOT: &str = "raffle.receiveHotLuckHeroGift";
    pub const RAFFLE_RECEIVE_LUCK_RED: &str = "raffle.receiveRedLuckHeroGift";
    pub const RAFFLE_REFRESH_HOT: &str = "raffle.refreshHotByHand";
    pub const RECRUITMENT_GET_INFO: &str = "recruitment.getInfo";
    pub const RECRUITMENT_RECEIVE_REWARD: &str = "recruitment.receiveActiveReward";
    pub const COPY_GET_LIST: &str = "copy.getList";
    pub const COPY_GET_COPY: &str = "copy.getCopy";
    pub const COPY_ATTACK: &str = "copy.attack";
    pub const COPY_PASS: &str = "copy.pass";
    pub const COPY_FAIL: &str = "copy.battleFail";
    pub const COPY_SWEEP: &str = "copy.sweep";
    pub const COPY_RESET_ATK: &str = "copy.resetAtk";
    pub const COPY_ONE_KEY_RESET_ATK: &str = "copy.oneKeyResetAtk";
    pub const COPY_FETCH_PRIZE: &str = "copy.fetchPrize";
    pub const COPY_GET_PRIZE: &str = "copy.getPrize";
    pub const COPY_FETCH_BOX_REWARD: &str = "copy.fetchBoxReward";
    pub const COPY_FETCH_FRESHER_REWARD: &str = "copy.fetchFresherReward";
    pub const COPY_GET_FAMOUS_PASS_TIMES: &str = "copy.getFamousPassTimes";
    pub const COPY_GET_STRONGH_RECORD: &str = "copy.getStronghRecord";
    pub const BATTLE_GET_RECORD: &str = "battle.getRecord";
    pub const ARENA_GET_BASE_DATA: &str = "arena.getBaseData";
    pub const ARENA_GET_ARENA_INFO: &str = "arena.getArenaInfo";
    pub const ARENA_ENTER: &str = "arena.enterArena";
    pub const ARENA_LEAVE: &str = "arena.leaveArena";
    pub const ARENA_GET_RANK_LIST: &str = "arena.getRankList";
    pub const ARENA_CHALLENGE: &str = "arena.challenge";
    pub const ARENA_QUICK_CHALLENGE: &str = "arena.quickChallenge";
    pub const ARENA_SWEEP: &str = "arena.sweep";
    pub const ARENA_BUY_TIMES: &str = "arena.buyChallengeTimes";
    pub const ARENA_FETCH_REWARD: &str = "arena.fetchReward";
    pub const ARENA_FETCH_NUM_REWARD: &str = "arena.fetchChallengeNumReward";
    pub const SIGN_GET_INFO: &str = "sign.getInfo";
    pub const SIGN_TODAY: &str = "sign.signToday";
    pub const SIGN_GAIN_NORMAL: &str = "sign.gainNormalSignReward";
    pub const SIGN_GAIN_ACC: &str = "sign.gainAccSignReward";
    pub const SIGN_GAIN_VIP: &str = "sign.gainVipSignReward";
    pub const SIGN_GAIN_RECHARGE: &str = "sign.gainRechargeSignReward";
    pub const SUPER_CHECKIN_GET_INFO: &str = "superCheckin.getInfo";
    pub const SUPER_CHECKIN_SIGN: &str = "superCheckin.sign";
    pub const SUPER_CHECKIN_FETCH: &str = "superCheckin.fetchReward";
    pub const ONLINE_GET_INFO: &str = "online.getInfo";
    pub const ONLINE_FETCH: &str = "online.fetch";
    pub const OPEN_ONLINE_GET_INFO: &str = "openOnline.getInfo";
    pub const OPEN_ONLINE_RECEIVE: &str = "openOnline.receive";
    pub const ACTIVITY_GET_CONF: &str = "activity.getActivityConf";
}

pub mod push {
    pub const USER_UPDATE: &str = "user.updateUser";
    pub const TM_USER_UPDATE: &str = "tmUser.updateUser";
    pub const USER_COPPER_OVER_MAX: &str = "re.user.copperOverMax";
    pub const SERVER_NOTIFY: &str = "SERVER_NOTIFY";
    pub const BAG_UPDATE: &str = "bag.update";
    pub const TM_BAG_UPDATE: &str = "tmBag.update";
    pub const HERO_NEW: &str = "re.hero.new";
    pub const TM_HERO_NEW: &str = "re.tmHero.new";
    pub const CHAT_GET_MSG: &str = "re.chat.getMsg";
    pub const TM_CHAT_GET_MSG: &str = "re.tmChat.getMsg";
    pub const MAIL_NEW: &str = "re.mail.newMail";
    pub const TM_MAIL_NEW: &str = "tmRe.mail.newMail";
    pub const REWARD_NEW: &str = "re.reward.new";
    pub const TM_REWARD_NEW: &str = "re.tmReward.new";
    pub const SHOP_OPEN: &str = "shop.open";
    pub const TM_SHOP_OPEN: &str = "tmShop.open";
    pub const TOWN_ADD_PLAYER: &str = "town.addPlayer";
    pub const TOWN_DEL_PLAYER: &str = "town.delPlayer";
    pub const TOWN_MOVE: &str = "town.move";
    pub const TOWN_UPDATE: &str = "town.update";
    pub const ARENA_DATA_REFRESH: &str = "re.arena.dataRefresh";
    pub const TM_ARENA_DATA_REFRESH: &str = "tmRe.arena.dataRefresh";
    pub const TM_ARENA_NEW_WINNER: &str = "re.timeMachineArena.newWinner";
    pub const ACTIVITY_NEW_CONF: &str = "re.activity.newConf";
    pub const SWITCH_NEW: &str = "sc.switch.newSwitch";
}

#[derive(Clone, PartialEq)]
pub enum DtoValue {
    Null,
    Bool(bool),
    Int(i64),
    Float(f64),
    Str(String),
    Bytes(Vec<u8>),
    Array(Vec<DtoValue>),
    Map(BTreeMap<String, DtoValue>),
}

impl fmt::Debug for DtoValue {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Null => write!(f, "Null"),
            Self::Bool(b) => write!(f, "Bool({b})"),
            Self::Int(i) => write!(f, "Int({i})"),
            Self::Float(v) => write!(f, "Float({v})"),
            Self::Str(s) => write!(f, "Str({s:?})"),
            Self::Bytes(b) => write!(f, "Bytes(len={})", b.len()),
            Self::Array(a) => f.debug_list().entries(a.iter()).finish(),
            Self::Map(m) => f.debug_map().entries(m.iter()).finish(),
        }
    }
}

impl DtoValue {
    pub fn map(entries: impl IntoIterator<Item = (impl Into<String>, DtoValue)>) -> Self {
        Self::Map(entries.into_iter().map(|(k, v)| (k.into(), v)).collect())
    }
    pub fn array(items: impl IntoIterator<Item = DtoValue>) -> Self {
        Self::Array(items.into_iter().collect())
    }
    pub fn str(s: impl Into<String>) -> Self {
        Self::Str(s.into())
    }

    pub fn as_i64(&self) -> Option<i64> {
        match self {
            Self::Int(v) => Some(*v),
            Self::Float(v) => Some(*v as i64),
            Self::Str(s) => s.parse::<i64>().ok(),
            _ => None,
        }
    }
    pub fn as_u32(&self) -> Option<u32> {
        self.as_i64().and_then(|v| u32::try_from(v).ok())
    }
    pub fn as_u64(&self) -> Option<u64> {
        self.as_i64().and_then(|v| u64::try_from(v).ok())
    }
    pub fn as_bool(&self) -> Option<bool> {
        match self {
            Self::Bool(b) => Some(*b),
            Self::Int(v) => Some(*v != 0),
            _ => None,
        }
    }
    pub fn as_str(&self) -> Option<&str> {
        if let Self::Str(s) = self {
            Some(s)
        } else {
            None
        }
    }
    pub fn as_bytes(&self) -> Option<&[u8]> {
        if let Self::Bytes(b) = self {
            Some(b)
        } else {
            None
        }
    }
    pub fn as_array(&self) -> Option<&[DtoValue]> {
        if let Self::Array(a) = self {
            Some(a)
        } else {
            None
        }
    }
    pub fn as_map(&self) -> Option<&BTreeMap<String, DtoValue>> {
        if let Self::Map(m) = self {
            Some(m)
        } else {
            None
        }
    }
    pub fn get(&self, key: &str) -> Option<&DtoValue> {
        self.as_map()?.get(key)
    }
}

impl From<bool> for DtoValue {
    fn from(v: bool) -> Self {
        Self::Bool(v)
    }
}
impl From<i32> for DtoValue {
    fn from(v: i32) -> Self {
        Self::Int(i64::from(v))
    }
}
impl From<i64> for DtoValue {
    fn from(v: i64) -> Self {
        Self::Int(v)
    }
}
impl From<u32> for DtoValue {
    fn from(v: u32) -> Self {
        Self::Int(i64::from(v))
    }
}
impl From<u64> for DtoValue {
    fn from(v: u64) -> Self {
        i64::try_from(v).map_or_else(|_| Self::Float(v as f64), Self::Int)
    }
}
impl From<usize> for DtoValue {
    fn from(v: usize) -> Self {
        i64::try_from(v).map_or_else(|_| Self::Float(v as f64), Self::Int)
    }
}
impl From<f64> for DtoValue {
    fn from(v: f64) -> Self {
        Self::Float(v)
    }
}
impl From<&str> for DtoValue {
    fn from(v: &str) -> Self {
        Self::Str(v.to_owned())
    }
}
impl From<String> for DtoValue {
    fn from(v: String) -> Self {
        Self::Str(v)
    }
}

#[derive(Debug, Clone, PartialEq)]
pub struct RpcRequest {
    pub method: String,
    pub args: Vec<DtoValue>,
    pub callback_name: String,
    pub token: String,
    pub arg_zero: Option<DtoValue>,
    pub named_args: Vec<(String, DtoValue)>,
    pub raw_args: Option<DtoValue>,
}

impl RpcRequest {
    pub fn new(method: impl Into<String>, args: Vec<DtoValue>, req_id: u32) -> Self {
        let method_str = method.into();
        let callback_name = format!("{method_str}_{req_id}");
        let raw_args = Some(DtoValue::Array(args.clone()));
        Self {
            method: method_str,
            args,
            callback_name,
            token: req_id.to_string(),
            arg_zero: None,
            named_args: Vec::new(),
            raw_args,
        }
    }

    pub fn arg_zero(&self) -> Option<&DtoValue> {
        self.arg_zero
            .as_ref()
            .or_else(|| self.raw_args.as_ref().and_then(|r| r.get("0")))
    }

    pub fn arg_at_lua0(&self, lua_idx: usize) -> Option<&DtoValue> {
        if lua_idx == 0 {
            return self.arg_zero();
        }
        if let Some(v) = self
            .args
            .get(lua_idx - 1)
            .filter(|v| !matches!(v, DtoValue::Null))
        {
            return Some(v);
        }
        self.raw_args
            .as_ref()
            .and_then(|r| r.get(&lua_idx.to_string()))
            .or_else(|| self.args.get(lua_idx - 1))
    }

    pub fn named_arg(&self, key: &str) -> Option<&DtoValue> {
        self.named_args
            .iter()
            .find(|(k, _)| k == key)
            .map(|(_, v)| v)
            .or_else(|| self.raw_args.as_ref().and_then(|r| r.get(key)))
    }

    pub fn to_dto(&self) -> DtoValue {
        let args_dto = match &self.raw_args {
            Some(raw) => raw.clone(),
            None if self.arg_zero.is_none() && self.named_args.is_empty() => {
                DtoValue::Array(self.args.clone())
            }
            None => {
                let mut m = BTreeMap::new();
                if let Some(z) = &self.arg_zero {
                    m.insert("0".into(), z.clone());
                }
                for (idx, v) in self.args.iter().enumerate() {
                    m.insert((idx + 1).to_string(), v.clone());
                }
                for (k, v) in &self.named_args {
                    m.insert(k.clone(), v.clone());
                }
                DtoValue::Map(m)
            }
        };
        DtoValue::map([
            ("method", DtoValue::from(self.method.as_str())),
            ("args", args_dto),
            ("token", DtoValue::from(self.token.as_str())),
            (
                "callback",
                DtoValue::map([("callbackName", DtoValue::from(self.callback_name.as_str()))]),
            ),
        ])
    }
}

#[derive(Debug, Clone, PartialEq)]
pub struct RpcResponse {
    pub err: String,
    pub callback_name: String,
    pub ret: DtoValue,
    pub time: u64,
    pub token: String,
}

impl RpcResponse {
    pub fn ok(req: &RpcRequest, ret: DtoValue, time: u64) -> Self {
        Self {
            err: "ok".into(),
            callback_name: req.callback_name.clone(),
            ret,
            time,
            token: req.token.clone(),
        }
    }
    pub fn error(req: &RpcRequest, err_code: impl Into<String>, time: u64) -> Self {
        Self {
            err: err_code.into(),
            callback_name: req.callback_name.clone(),
            ret: DtoValue::Null,
            time,
            token: req.token.clone(),
        }
    }
    pub fn to_dto(&self) -> DtoValue {
        DtoValue::map([
            ("err", DtoValue::from(self.err.as_str())),
            (
                "callback",
                DtoValue::map([("callbackName", DtoValue::from(self.callback_name.as_str()))]),
            ),
            ("ret", self.ret.clone()),
            ("time", DtoValue::from(self.time)),
            ("token", DtoValue::from(self.token.as_str())),
        ])
    }
    pub fn into_dto(self) -> DtoValue {
        DtoValue::map([
            ("err", DtoValue::Str(self.err)),
            (
                "callback",
                DtoValue::map([("callbackName", DtoValue::Str(self.callback_name))]),
            ),
            ("ret", self.ret),
            ("time", DtoValue::from(self.time)),
            ("token", DtoValue::Str(self.token)),
        ])
    }
}

#[derive(Debug, Clone, PartialEq)]
pub struct PushPacket {
    pub callback_name: String,
    pub ret: DtoValue,
    pub time: u64,
}

impl PushPacket {
    pub fn new(callback_name: impl Into<String>, ret: DtoValue, time: u64) -> Self {
        Self {
            callback_name: callback_name.into(),
            ret,
            time,
        }
    }
    pub fn to_dto(&self) -> DtoValue {
        DtoValue::map([
            ("err", DtoValue::from("ok")),
            (
                "callback",
                DtoValue::map([("callbackName", DtoValue::from(self.callback_name.as_str()))]),
            ),
            ("ret", self.ret.clone()),
            ("time", DtoValue::from(self.time)),
        ])
    }
    pub fn into_dto(self) -> DtoValue {
        DtoValue::map([
            ("err", DtoValue::from("ok")),
            (
                "callback",
                DtoValue::map([("callbackName", DtoValue::Str(self.callback_name))]),
            ),
            ("ret", self.ret),
            ("time", DtoValue::from(self.time)),
        ])
    }
}

pub fn bundle_multi_envelope(response: &RpcResponse, pushes: &[PushPacket], time: u64) -> DtoValue {
    let (mut items, mut post_items) = (Vec::with_capacity(1 + pushes.len()), Vec::new());
    for p in pushes {
        if matches!(
            p.callback_name.as_str(),
            "user.updateUser" | "tmUser.updateUser"
        ) {
            post_items.push(p.to_dto());
        } else {
            items.push(p.to_dto());
        }
    }
    items.push(response.to_dto());
    items.extend(post_items);
    DtoValue::map([
        ("err", DtoValue::from("ok")),
        ("ret", DtoValue::Array(items)),
        ("time", DtoValue::from(time)),
    ])
}

const AMF3_NULL: u8 = 0x01;
const AMF3_FALSE: u8 = 0x02;
const AMF3_TRUE: u8 = 0x03;
const AMF3_INTEGER: u8 = 0x04;
const AMF3_DOUBLE: u8 = 0x05;
const AMF3_STRING: u8 = 0x06;
const AMF3_ARRAY: u8 = 0x09;
const AMF3_OBJECT: u8 = 0x0A;
const AMF3_BYTE_ARRAY: u8 = 0x0C;
const AMF3_INT29_MIN: i64 = -(1 << 28);
const AMF3_INT29_MAX: i64 = (1 << 28) - 1;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum CodecError {
    UnexpectedEof,
    UnsupportedMarker(u8),
    InvalidUtf8,
    InvalidHeader,
}

impl fmt::Display for CodecError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::UnexpectedEof => write!(f, "unexpected EOF while decoding AMF3"),
            Self::UnsupportedMarker(m) => write!(f, "unsupported AMF3 type marker 0x{m:02X}"),
            Self::InvalidUtf8 => write!(f, "invalid UTF-8 string in AMF3 stream"),
            Self::InvalidHeader => write!(f, "invalid LCPacket 24-byte header"),
        }
    }
}

fn write_u29(out: &mut Vec<u8>, val: u32) {
    let v = val & 0x1FFF_FFFF;
    if v < 0x80 {
        out.push(v as u8);
    } else if v < 0x4000 {
        out.extend_from_slice(&[((v >> 7) as u8 & 0x7F) | 0x80, (v & 0x7F) as u8]);
    } else if v < 0x20_0000 {
        out.extend_from_slice(&[
            ((v >> 14) as u8 & 0x7F) | 0x80,
            ((v >> 7) as u8 & 0x7F) | 0x80,
            (v & 0x7F) as u8,
        ]);
    } else {
        out.extend_from_slice(&[
            ((v >> 22) as u8 & 0x7F) | 0x80,
            ((v >> 15) as u8 & 0x7F) | 0x80,
            ((v >> 8) as u8 & 0x7F) | 0x80,
            (v & 0xFF) as u8,
        ]);
    }
}

fn read_u29(buf: &[u8], pos: &mut usize) -> Result<u32, CodecError> {
    let mut acc = 0u32;
    for i in 0..4 {
        let &b = buf.get(*pos).ok_or(CodecError::UnexpectedEof)?;
        *pos += 1;
        if i < 3 {
            acc = (acc << 7) | u32::from(b & 0x7F);
            if (b & 0x80) == 0 {
                return Ok(acc);
            }
        } else {
            return Ok((acc << 8) | u32::from(b));
        }
    }
    Ok(acc)
}

fn write_amf3_str_raw(out: &mut Vec<u8>, s: &str) {
    write_u29(out, ((s.len() as u32) << 1) | 1);
    out.extend_from_slice(s.as_bytes());
}

fn read_amf3_str_ref(
    buf: &[u8],
    pos: &mut usize,
    str_refs: &mut Vec<String>,
) -> Result<String, CodecError> {
    let raw = read_u29(buf, pos)?;
    if (raw & 1) == 0 {
        let idx = (raw >> 1) as usize;
        return str_refs.get(idx).cloned().ok_or(CodecError::UnexpectedEof);
    }
    let len = (raw >> 1) as usize;
    if pos.saturating_add(len) > buf.len() {
        return Err(CodecError::UnexpectedEof);
    }
    let slice = &buf[*pos..*pos + len];
    *pos += len;
    let s = String::from_utf8_lossy(slice).into_owned();
    if !s.is_empty() {
        str_refs.push(s.clone());
    }
    Ok(s)
}

#[derive(Default)]
struct Amf3DecodeTables {
    str_refs: Vec<String>,
    obj_refs: Vec<DtoValue>,
    traits_refs: Vec<(bool, Vec<String>)>,
}

pub fn encode_amf3(val: &DtoValue) -> Vec<u8> {
    let mut out = Vec::with_capacity(64);
    encode_amf3_inner(val, &mut out);
    out
}

fn encode_amf3_inner(val: &DtoValue, out: &mut Vec<u8>) {
    match val {
        DtoValue::Null => out.push(AMF3_NULL),
        DtoValue::Bool(b) => out.push(if *b { AMF3_TRUE } else { AMF3_FALSE }),
        DtoValue::Int(i) if (AMF3_INT29_MIN..=AMF3_INT29_MAX).contains(i) => {
            out.push(AMF3_INTEGER);
            write_u29(out, (*i as u32) & 0x1FFF_FFFF);
        }
        DtoValue::Int(i) => {
            out.push(AMF3_DOUBLE);
            out.extend_from_slice(&(*i as f64).to_be_bytes());
        }
        DtoValue::Float(f) => {
            out.push(AMF3_DOUBLE);
            out.extend_from_slice(&f.to_be_bytes());
        }
        DtoValue::Str(s) => {
            out.push(AMF3_STRING);
            write_amf3_str_raw(out, s);
        }
        DtoValue::Bytes(b) => {
            out.push(AMF3_BYTE_ARRAY);
            write_u29(out, ((b.len() as u32) << 1) | 1);
            out.extend_from_slice(b);
        }
        DtoValue::Array(items) => {
            out.push(AMF3_ARRAY);
            write_u29(out, ((items.len() as u32) << 1) | 1);
            out.push(0x01);
            for item in items {
                encode_amf3_inner(item, out);
            }
        }
        DtoValue::Map(map) => {
            out.push(AMF3_OBJECT);
            write_u29(out, 0x0B);
            write_amf3_str_raw(out, "");
            for (k, v) in map {
                if !k.is_empty() {
                    write_amf3_str_raw(out, k);
                    encode_amf3_inner(v, out);
                }
            }
            write_amf3_str_raw(out, "");
        }
    }
}

pub fn decode_amf3(buf: &[u8]) -> Result<DtoValue, CodecError> {
    let mut pos = 0;
    let mut remaining_nodes = 65_536usize;
    let mut tables = Amf3DecodeTables::default();
    decode_amf3_inner(buf, &mut pos, 0, &mut remaining_nodes, &mut tables)
}

fn decode_amf3_inner(
    buf: &[u8],
    pos: &mut usize,
    depth: usize,
    remaining_nodes: &mut usize,
    tables: &mut Amf3DecodeTables,
) -> Result<DtoValue, CodecError> {
    const MAX_DEPTH: usize = 32;
    if depth > MAX_DEPTH || *remaining_nodes == 0 {
        return Err(CodecError::UnexpectedEof);
    }
    *remaining_nodes -= 1;
    let &marker = buf.get(*pos).ok_or(CodecError::UnexpectedEof)?;
    *pos += 1;
    match marker {
        0x00 | AMF3_NULL => Ok(DtoValue::Null),
        AMF3_FALSE => Ok(DtoValue::Bool(false)),
        AMF3_TRUE => Ok(DtoValue::Bool(true)),
        AMF3_INTEGER => {
            let raw = read_u29(buf, pos)?;
            let s = if (raw & 0x1000_0000) != 0 {
                (raw | 0xE000_0000) as i32
            } else {
                raw as i32
            };
            Ok(DtoValue::Int(i64::from(s)))
        }
        AMF3_DOUBLE => {
            if pos.saturating_add(8) > buf.len() {
                return Err(CodecError::UnexpectedEof);
            }
            let bytes: [u8; 8] = buf[*pos..*pos + 8].try_into().unwrap();
            *pos += 8;
            Ok(DtoValue::Float(f64::from_be_bytes(bytes)))
        }
        AMF3_STRING => Ok(DtoValue::Str(read_amf3_str_ref(
            buf,
            pos,
            &mut tables.str_refs,
        )?)),
        AMF3_BYTE_ARRAY => {
            let raw = read_u29(buf, pos)?;
            if (raw & 1) == 0 {
                let idx = (raw >> 1) as usize;
                return tables
                    .obj_refs
                    .get(idx)
                    .cloned()
                    .ok_or(CodecError::UnexpectedEof);
            }
            let len = (raw >> 1) as usize;
            if pos.saturating_add(len) > buf.len() {
                return Err(CodecError::UnexpectedEof);
            }
            let data = buf[*pos..*pos + len].to_vec();
            *pos += len;
            let val = DtoValue::Bytes(data);
            tables.obj_refs.push(val.clone());
            Ok(val)
        }
        AMF3_ARRAY => {
            let raw = read_u29(buf, pos)?;
            if (raw & 1) == 0 {
                let idx = (raw >> 1) as usize;
                return tables
                    .obj_refs
                    .get(idx)
                    .cloned()
                    .ok_or(CodecError::UnexpectedEof);
            }
            let ref_slot = tables.obj_refs.len();
            tables.obj_refs.push(DtoValue::Null);
            let dense_len = (raw >> 1) as usize;
            let mut assoc = BTreeMap::new();
            loop {
                let key = read_amf3_str_ref(buf, pos, &mut tables.str_refs)?;
                if key.is_empty() {
                    break;
                }
                assoc.insert(
                    key,
                    decode_amf3_inner(buf, pos, depth + 1, remaining_nodes, tables)?,
                );
            }
            let rem_bytes = buf.len().saturating_sub(*pos);
            if dense_len > rem_bytes {
                return Err(CodecError::UnexpectedEof);
            }
            let mut dense = Vec::with_capacity(dense_len.min(4_096));
            for _ in 0..dense_len {
                dense.push(decode_amf3_inner(
                    buf,
                    pos,
                    depth + 1,
                    remaining_nodes,
                    tables,
                )?);
            }
            let val = if assoc.is_empty() {
                DtoValue::Array(dense)
            } else {
                for (idx, item) in dense.into_iter().enumerate() {
                    assoc.insert((idx + 1).to_string(), item);
                }
                DtoValue::Map(assoc)
            };
            tables.obj_refs[ref_slot] = val.clone();
            Ok(val)
        }
        AMF3_OBJECT => {
            let traits = read_u29(buf, pos)?;
            if (traits & 1) == 0 {
                let idx = (traits >> 1) as usize;
                return tables
                    .obj_refs
                    .get(idx)
                    .cloned()
                    .ok_or(CodecError::UnexpectedEof);
            }
            let ref_slot = tables.obj_refs.len();
            tables.obj_refs.push(DtoValue::Null);
            let (is_dynamic, sealed_names) = if (traits & 2) == 0 {
                let t_idx = (traits >> 2) as usize;
                tables
                    .traits_refs
                    .get(t_idx)
                    .cloned()
                    .ok_or(CodecError::UnexpectedEof)?
            } else {
                let is_dyn = (traits & 0x08) != 0;
                let sealed_count = (traits >> 4) as usize;
                let _class_name = read_amf3_str_ref(buf, pos, &mut tables.str_refs)?;
                let rem_bytes = buf.len().saturating_sub(*pos);
                if sealed_count > rem_bytes {
                    return Err(CodecError::UnexpectedEof);
                }
                let mut names = Vec::with_capacity(sealed_count.min(4_096));
                for _ in 0..sealed_count {
                    names.push(read_amf3_str_ref(buf, pos, &mut tables.str_refs)?);
                }
                tables.traits_refs.push((is_dyn, names.clone()));
                (is_dyn, names)
            };
            let mut map = BTreeMap::new();
            for name in sealed_names {
                map.insert(
                    name,
                    decode_amf3_inner(buf, pos, depth + 1, remaining_nodes, tables)?,
                );
            }
            if is_dynamic {
                loop {
                    let key = read_amf3_str_ref(buf, pos, &mut tables.str_refs)?;
                    if key.is_empty() {
                        break;
                    }
                    map.insert(
                        key,
                        decode_amf3_inner(buf, pos, depth + 1, remaining_nodes, tables)?,
                    );
                }
            }
            let val = DtoValue::Map(map);
            tables.obj_refs[ref_slot] = val.clone();
            Ok(val)
        }
        other => Err(CodecError::UnsupportedMarker(other)),
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct LcPacketFrame {
    pub flags: [u8; 4],
    pub checksum: [u8; 16],
    pub payload: Vec<u8>,
}

impl LcPacketFrame {
    pub fn uncompressed(payload: Vec<u8>, multi: bool) -> Self {
        Self {
            flags: [0, 1, 0, u8::from(multi)],
            checksum: [0u8; 16],
            payload,
        }
    }

    pub fn to_wire_bytes(&self) -> Vec<u8> {
        let mut out = Vec::with_capacity(24 + self.payload.len());
        out.extend_from_slice(&(self.payload.len() as u32).to_be_bytes());
        out.extend_from_slice(&self.flags);
        out.extend_from_slice(&self.checksum);
        out.extend_from_slice(&self.payload);
        out
    }

    pub fn from_wire_bytes(bytes: &[u8]) -> Result<Self, CodecError> {
        if bytes.len() < 24 {
            return Err(CodecError::InvalidHeader);
        }
        let body_len = u32::from_be_bytes(bytes[0..4].try_into().unwrap()) as usize;
        if bytes.len() < 24 + body_len {
            return Err(CodecError::UnexpectedEof);
        }
        Ok(Self {
            flags: bytes[4..8].try_into().unwrap(),
            checksum: bytes[8..24].try_into().unwrap(),
            payload: bytes[24..24 + body_len].to_vec(),
        })
    }
}
