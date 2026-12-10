use std::{fmt, io};

pub type Result<T> = std::result::Result<T, PlayerError>;

#[derive(Debug)]
pub enum PlayerError {
    Io(io::Error),
    Database(String),
    Json(String),
    WalCorrupted {
        line: usize,
        reason: String,
    },
    InvalidParameter(String),
    AccountAlreadyExists(String),
    AccountNotFound(String),
    CharacterAlreadyExists {
        pid: String,
        group_id: String,
        uid: u64,
    },
    CharacterNotFound(u64),
    TmUserNotCreated(u64),
    HeroNotFound(u64),
    InsufficientCurrency {
        currency: &'static str,
        available: u64,
        required: u64,
    },
    ItemNotFound(String),
    InsufficientItemCount {
        template_id: u32,
        available: u64,
        required: u64,
    },
    BagFull {
        bag_type: &'static str,
        max_grids: u32,
    },
    BagExpandLimitReached {
        bag_type: &'static str,
        max_open_times: u32,
    },
    HeroBagFull {
        max_heroes: u32,
    },
    InvalidFormationSlot(String),
    DuplicateHeroTemplateInSquad {
        htid: u32,
    },
    ProtagonistCannotBeRemoved {
        hid: u64,
    },
    EquipTypeMismatch {
        slot_type: u8,
        item_template_id: u32,
    },
    ResourceLockedOrDeployed(String),
}

impl PlayerError {
    pub const fn wire_error_code(&self) -> Option<&'static str> {
        match self {
            Self::TmUserNotCreated(_) => Some("tm_user_not_created"),
            _ => None,
        }
    }
}

impl fmt::Display for PlayerError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Io(err) => write!(f, "I/O error: {err}"),
            Self::Database(msg) => write!(f, "Turso database error: {msg}"),
            Self::Json(msg) => write!(f, "JSON error: {msg}"),
            Self::WalCorrupted { line, reason } => {
                write!(f, "WAL corrupted at line {line}: {reason}")
            }
            Self::InvalidParameter(msg) => write!(f, "invalid parameter: {msg}"),
            Self::AccountAlreadyExists(id) => write!(f, "account already exists: {id}"),
            Self::AccountNotFound(id) => write!(f, "account not found: {id}"),
            Self::CharacterAlreadyExists { pid, group_id, uid } => {
                write!(
                    f,
                    "character already exists for pid={pid} in group={group_id} (uid={uid})"
                )
            }
            Self::CharacterNotFound(uid) => write!(f, "character not found: uid={uid}"),
            Self::TmUserNotCreated(_) => write!(f, "tm_user_not_created"),
            Self::HeroNotFound(hid) => write!(f, "hero not found: hid={hid}"),
            Self::InsufficientCurrency {
                currency,
                available,
                required,
            } => {
                write!(
                    f,
                    "insufficient {currency}: available={available}, required={required}"
                )
            }
            Self::ItemNotFound(detail) => write!(f, "item not found: {detail}"),
            Self::InsufficientItemCount {
                template_id,
                available,
                required,
            } => {
                write!(f, "insufficient item count for tid={template_id}: available={available}, required={required}")
            }
            Self::BagFull {
                bag_type,
                max_grids,
            } => write!(f, "sub-bag '{bag_type}' is full (max_grids={max_grids})"),
            Self::BagExpandLimitReached {
                bag_type,
                max_open_times,
            } => {
                write!(f, "sub-bag '{bag_type}' reached expansion limit (max_open_times={max_open_times})")
            }
            Self::HeroBagFull { max_heroes } => {
                write!(f, "hero bag is full (max_heroes={max_heroes})")
            }
            Self::InvalidFormationSlot(msg) => write!(f, "invalid formation slot: {msg}"),
            Self::DuplicateHeroTemplateInSquad { htid } => write!(
                f,
                "duplicate hero template htid={htid} in squad/partner/buddy"
            ),
            Self::ProtagonistCannotBeRemoved { hid } => write!(
                f,
                "protagonist hero hid={hid} cannot be removed or sacrificed"
            ),
            Self::EquipTypeMismatch {
                slot_type,
                item_template_id,
            } => {
                write!(f, "item tid={item_template_id} cannot be equipped in arming slot type {slot_type}")
            }
            Self::ResourceLockedOrDeployed(msg) => write!(f, "resource locked or deployed: {msg}"),
        }
    }
}

impl std::error::Error for PlayerError {
    fn source(&self) -> Option<&(dyn std::error::Error + 'static)> {
        if let Self::Io(err) = self {
            Some(err)
        } else {
            None
        }
    }
}

impl From<io::Error> for PlayerError {
    fn from(err: io::Error) -> Self {
        Self::Io(err)
    }
}
