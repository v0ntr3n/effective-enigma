//! Complete `NetConst` RPC catalog loaded from `src/data/net_consts.tsv` (2,107 entries)
//! and `src/data/net_consts_tm.tsv` (2,021 Time-Machine mirror entries), replacing 4,208 lines
//! of generated Rust macro invocations.

#![allow(non_upper_case_globals)]

use std::sync::LazyLock;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub enum RpcDirection {
    ClientToServer,
    ServerPush,
    RewardOrEventPush,
    Other,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct NetConstEntry {
    pub const_name: &'static str,
    pub method: &'static str,
    pub line: u32,
    pub direction: RpcDirection,
}

pub const NET_CONST_COUNT: usize = 2107;

pub const CS_ACTIVITY_OPEN_CARNIVAL_GET_OPEN_ACHIEVE: &str = "opencarnival.getOpenAchieve";
pub const CS_ACTIVITY_STAR_CODE_OPEN_GETINFO: &str = "activityStarPlayOpen.getInfo";
pub const CS_ACTIVITY_STAR_CODE_OPEN_RECEIVE: &str = "activityStarPlayOpen.receiveGift";
pub const CS_ALL_ACTIVITY_GETACTIVITYINFO: &str = "allActivity.getActivityInfo";
pub const CS_CHAT_CHAT_CROSS_SERVER_GET: &str = "chat.getCrossGuildTeamLastMsgs";
pub const CS_CHAT_GUILD_CROSS_SERVER_GET: &str = "chat.getCrossGuildLastMsgs";
pub const CS_CHAT_GUILD_GET: &str = "chat.getGuildLastMsgs";
pub const CS_CHAT_TIMEMACHINE_GET: &str = "tmChat.getCrossGuildLastMsgs";
pub const CS_CHAT_WORLD_GET: &str = "chat.getWorldLastMsgs";
pub const CS_COPY_ATTACK: &str = "copy.attack";
pub const CS_COPY_CHAPTERINFO: &str = "copy.getCopy";
pub const CS_COPY_LIST: &str = "copy.getList";
pub const CS_COPY_PASS: &str = "copy.pass";
pub const CS_CROSSCLANBATTLE_GET_TOP: &str = "crossClanBattle.getTempleInfo";
pub const CS_CROSSCLANBATTLE_ROUNDINFO: &str = "crossClanBattle.getPromotionInfo";
pub const CS_FORMATION_GET: &str = "formation.get";
pub const CS_FORMATION_GET_POSITION_INFO: &str = "formation.getPositionInfo";
pub const CS_FRIEND_GETINFO: &str = "friend.getFriendInfo";
pub const CS_GET_BAG_DATA: &str = "bag.bagInfo";
pub const CS_GET_MAIL_DATA: &str = "mail.getMailBoxList";
pub const CS_GET_USER: &str = "user.getUser";
pub const CS_GET_USER_BEFRO_LOGIN: &str = "user.getUserBeforLogin";
pub const CS_HERO_TITLE_GET_ALL: &str = "heroTitle.getAllHeroTitle";
pub const CS_LEGION_MEMBERINFO: &str = "guild.getMemberInfo";
pub const CS_LORDWAR_GET_TOP: &str = "lordwar.getTempleInfo";
pub const CS_MILLIONQUIZ_GETINFO: &str = "activityAnswer.getInfo";
pub const CS_OPENSWITCH_GETSWITCH: &str = "switchfunc.getSwitch";
pub const CS_PLAYER_TITLE_GET_ALL: &str = "playerTitle.getAllPlayerTitle";
pub const CS_REWARD_GETREWARDLIST: &str = "reward.getRewardList";
pub const CS_SMALLGAME_GETINFO: &str = "smallgame.getInfo";
pub const CS_USER_CREATEUSER: &str = "user.createUser";
pub const CS_USER_GET_RANDOM_NAME: &str = "user.getRandomName";
pub const CS_USER_GET_VA_CONFIG: &str = "user.getVaConfig";
pub const CS_USER_LOGIN: &str = "user.login";
pub const CS_USER_USERLOGIN: &str = "user.userLogin";

const NET_CONSTS_TSV: &str = include_str!("data/net_consts.tsv");

fn parse_entries(tsv: &'static str) -> Vec<NetConstEntry> {
    let mut out = Vec::with_capacity(2150);
    for line in tsv.lines() {
        if line.is_empty() {
            continue;
        }
        let mut it = line.split('\t');
        let (Some(const_name), Some(method), Some(ln), Some(dir)) =
            (it.next(), it.next(), it.next(), it.next())
        else {
            continue;
        };
        let direction = match dir {
            "C" => RpcDirection::ClientToServer,
            "S" => RpcDirection::ServerPush,
            "R" => RpcDirection::RewardOrEventPush,
            _ => RpcDirection::Other,
        };
        out.push(NetConstEntry {
            const_name,
            method,
            line: ln.parse().unwrap_or(0),
            direction,
        });
    }
    out
}

static ALL_NET_CONSTS_VEC: LazyLock<Vec<NetConstEntry>> =
    LazyLock::new(|| parse_entries(NET_CONSTS_TSV));

pub static ALL_NET_CONSTS: LazyLock<&'static [NetConstEntry]> =
    LazyLock::new(|| ALL_NET_CONSTS_VEC.as_slice());

pub const INLINE_RPC_LITERALS: &[(&str, &str)] = &[
    ("INLINE_USER_STAT", "user.stat"),
    ("INLINE_USER_GUIDE_EVENT", "user.guideEvent"),
    ("INLINE_HALIDOM_GET_INFO", "halidom.getInfo"),
    ("INLINE_BARRAGE_GET", "barrage.get"),
    ("INLINE_BARRAGE_SET", "barrage.set"),
    ("INLINE_BARRAGE_ENTER_ROOM", "barrage.enterRoom"),
    ("INLINE_BARRAGE_LEAVE_ROOM", "barrage.leaveRoom"),
    ("INLINE_BARRAGE_SEND", "barrage.sendBarrage"),
    ("INLINE_BARRAGE_GET_RECORD", "barrage.getBarrageRecord"),
    ("INLINE_BARRAGE_SEND_GW", "barrage.sendGuildWarBarrage"),
    ("INLINE_BARRAGE_GET_GW_RECORD", "barrage.getGWBarrageRecord"),
    ("INLINE_TM_HERO_BOOK_GET_INFO", "tmHeroBook.getInfo"),
    ("INLINE_TM_TRANSFER_SEX_GET_INFO", "tmTransferSex.getInfo"),
    ("INLINE_PUSH_COPPER_OVER_MAX", "re.user.copperOverMax"),
    ("INLINE_PUSH_SERVER_NOTIFY", "SERVER_NOTIFY"),
    ("INLINE_PUSH_DUMMY_CALLBACK", "dummy"),
];

pub fn by_const_name(name: &str) -> Option<&'static NetConstEntry> {
    ALL_NET_CONSTS.iter().find(|e| e.const_name == name)
}
pub fn first_by_method(method: &str) -> Option<&'static NetConstEntry> {
    ALL_NET_CONSTS.iter().find(|e| e.method == method)
}
pub fn by_method(method: &str) -> Vec<&'static NetConstEntry> {
    ALL_NET_CONSTS.iter().filter(|e| e.method == method).collect()
}
pub fn by_module_prefix(prefix: &str) -> Vec<&'static NetConstEntry> {
    let pat = format!("{}.", prefix);
    ALL_NET_CONSTS
        .iter()
        .filter(|e| e.method.starts_with(&pat))
        .collect()
}
pub fn is_known_rpc(method: &str) -> bool {
    ALL_NET_CONSTS.iter().any(|e| e.method == method)
        || INLINE_RPC_LITERALS.iter().any(|(_, m)| *m == method)
        || tm::ALL_TM_NET_CONSTS.iter().any(|e| e.method == method)
}

pub mod tm {
    use super::{parse_entries, NetConstEntry};
    use std::sync::LazyLock;

    pub const NET_CONST_TM_COUNT: usize = 2021;
    const NET_CONSTS_TM_TSV: &str = include_str!("data/net_consts_tm.tsv");

    static ALL_TM_NET_CONSTS_VEC: LazyLock<Vec<NetConstEntry>> =
        LazyLock::new(|| parse_entries(NET_CONSTS_TM_TSV));

    pub static ALL_TM_NET_CONSTS: LazyLock<&'static [NetConstEntry]> =
        LazyLock::new(|| ALL_TM_NET_CONSTS_VEC.as_slice());
}
