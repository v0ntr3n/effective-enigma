#![allow(non_upper_case_globals)]

use std::collections::{HashMap, HashSet};
use std::sync::LazyLock;

use gserver_protocol::zlib::zlib_decompress;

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

pub(crate) fn decode_zlib_tsv(bytes: &[u8]) -> &'static str {
    let raw = zlib_decompress(bytes).expect("valid zlib TSV");
    let s = String::from_utf8(raw).expect("valid UTF-8 TSV");
    Box::leak(s.into_boxed_str())
}

fn parse_entries(tsv: &'static str) -> Vec<NetConstEntry> {
    tsv.lines()
        .filter(|l| !l.is_empty())
        .filter_map(|line| {
            let mut it = line.split('\t');
            let (const_name, method, ln, dir) = (it.next()?, it.next()?, it.next()?, it.next()?);
            let direction = match dir {
                "C" => RpcDirection::ClientToServer,
                "S" => RpcDirection::ServerPush,
                "R" => RpcDirection::RewardOrEventPush,
                _ => RpcDirection::Other,
            };
            Some(NetConstEntry {
                const_name,
                method,
                line: ln.parse().unwrap_or(0),
                direction,
            })
        })
        .collect()
}

static ALL_NET_CONSTS_VEC: LazyLock<Vec<NetConstEntry>> =
    LazyLock::new(|| parse_entries(decode_zlib_tsv(include_bytes!("data/net_consts.tsv.zlib"))));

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

static BY_CONST_NAME_INDEX: LazyLock<HashMap<&'static str, &'static NetConstEntry>> =
    LazyLock::new(|| {
        let mut map = HashMap::with_capacity(ALL_NET_CONSTS.len());
        for entry in *ALL_NET_CONSTS {
            map.entry(entry.const_name).or_insert(entry);
        }
        map
    });

static FIRST_BY_METHOD_INDEX: LazyLock<HashMap<&'static str, &'static NetConstEntry>> =
    LazyLock::new(|| {
        let mut map = HashMap::with_capacity(ALL_NET_CONSTS.len());
        for entry in *ALL_NET_CONSTS {
            map.entry(entry.method).or_insert(entry);
        }
        map
    });

static KNOWN_RPC_METHODS: LazyLock<HashSet<&'static str>> = LazyLock::new(|| {
    let mut set = HashSet::with_capacity(
        ALL_NET_CONSTS.len() + INLINE_RPC_LITERALS.len() + tm::ALL_TM_NET_CONSTS.len(),
    );
    for entry in *ALL_NET_CONSTS {
        set.insert(entry.method);
    }
    for &(_, method) in INLINE_RPC_LITERALS {
        set.insert(method);
    }
    for entry in *tm::ALL_TM_NET_CONSTS {
        set.insert(entry.method);
    }
    set
});

pub fn by_const_name(name: &str) -> Option<&'static NetConstEntry> {
    BY_CONST_NAME_INDEX.get(name).copied()
}

pub fn first_by_method(method: &str) -> Option<&'static NetConstEntry> {
    FIRST_BY_METHOD_INDEX.get(method).copied()
}

pub fn is_known_rpc(method: &str) -> bool {
    KNOWN_RPC_METHODS.contains(method)
}

pub mod tm {
    use super::{decode_zlib_tsv, parse_entries, NetConstEntry};
    use std::sync::LazyLock;

    pub const NET_CONST_TM_COUNT: usize = 2021;
    static ALL_TM_NET_CONSTS_VEC: LazyLock<Vec<NetConstEntry>> = LazyLock::new(|| {
        parse_entries(decode_zlib_tsv(include_bytes!(
            "data/net_consts_tm.tsv.zlib"
        )))
    });
    pub static ALL_TM_NET_CONSTS: LazyLock<&'static [NetConstEntry]> =
        LazyLock::new(|| ALL_TM_NET_CONSTS_VEC.as_slice());
}
