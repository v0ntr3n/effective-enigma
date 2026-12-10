use std::fmt;
use std::num::{NonZeroU32, NonZeroU64};

use crate::amf3::{Value, AMF3_INT_MAX, AMF3_INT_MIN};

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum DomainTypeError {
    ZeroUid,
    EmptyPid,
    ZeroServerId,
    MalformedServerId(String),
    ZeroTemplateId,
    ZeroHeroInstanceId,
    ZeroGuildId,
}

impl fmt::Display for DomainTypeError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::ZeroUid => write!(f, "uid must be non-zero"),
            Self::EmptyPid => write!(f, "pid must not be empty"),
            Self::ZeroServerId => write!(f, "server_id must be non-zero"),
            Self::MalformedServerId(raw) => write!(f, "malformed server_id: {raw}"),
            Self::ZeroTemplateId => write!(f, "template_id must be non-zero"),
            Self::ZeroHeroInstanceId => write!(f, "hero_instance_id must be non-zero"),
            Self::ZeroGuildId => write!(f, "guild_id must be non-zero"),
        }
    }
}

impl std::error::Error for DomainTypeError {}

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct Uid(NonZeroU64);

impl Uid {
    pub fn new(raw: u64) -> Result<Self, DomainTypeError> {
        NonZeroU64::new(raw)
            .map(Self)
            .ok_or(DomainTypeError::ZeroUid)
    }

    pub const fn from_nonzero(val: NonZeroU64) -> Self {
        Self(val)
    }

    pub const fn get(self) -> u64 {
        self.0.get()
    }
}

impl TryFrom<u64> for Uid {
    type Error = DomainTypeError;
    fn try_from(value: u64) -> Result<Self, Self::Error> {
        Self::new(value)
    }
}

#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct Pid(String);

impl Pid {
    pub fn parse(raw: impl AsRef<str>) -> Result<Self, DomainTypeError> {
        let trimmed = raw.as_ref().trim();
        if trimmed.is_empty() {
            return Err(DomainTypeError::EmptyPid);
        }
        Ok(Self(trimmed.to_string()))
    }

    pub fn as_str(&self) -> &str {
        &self.0
    }

    pub fn numeric_suffix(&self) -> Option<u64> {
        self.0
            .strip_prefix("pid_")
            .unwrap_or(&self.0)
            .parse::<u64>()
            .ok()
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct ServerId(NonZeroU32);

impl ServerId {
    pub fn new(raw: u32) -> Result<Self, DomainTypeError> {
        NonZeroU32::new(raw)
            .map(Self)
            .ok_or(DomainTypeError::ZeroServerId)
    }

    pub fn parse(raw: impl AsRef<str>) -> Result<Self, DomainTypeError> {
        let s = raw.as_ref().trim();
        let digits = s.strip_prefix("game").unwrap_or(s);
        let parsed = digits
            .parse::<u32>()
            .map_err(|_| DomainTypeError::MalformedServerId(s.to_string()))?;
        Self::new(parsed)
    }

    pub const fn get(self) -> u32 {
        self.0.get()
    }

    pub fn wire_tag(self) -> String {
        format!("game{}", self.0.get())
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct TemplateId(NonZeroU32);

impl TemplateId {
    pub fn new(raw: u32) -> Result<Self, DomainTypeError> {
        NonZeroU32::new(raw)
            .map(Self)
            .ok_or(DomainTypeError::ZeroTemplateId)
    }

    pub const fn get(self) -> u32 {
        self.0.get()
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct HeroInstanceId(NonZeroU64);

impl HeroInstanceId {
    pub fn new(raw: u64) -> Result<Self, DomainTypeError> {
        NonZeroU64::new(raw)
            .map(Self)
            .ok_or(DomainTypeError::ZeroHeroInstanceId)
    }

    pub const fn get(self) -> u64 {
        self.0.get()
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash)]
pub struct GuildId(NonZeroU64);

impl GuildId {
    pub fn new(raw: u64) -> Result<Self, DomainTypeError> {
        NonZeroU64::new(raw)
            .map(Self)
            .ok_or(DomainTypeError::ZeroGuildId)
    }

    pub const fn get(self) -> u64 {
        self.0.get()
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, Default)]
pub struct UnixTimestamp(pub u64);

impl UnixTimestamp {
    pub const fn new(sec: u64) -> Self {
        Self(sec)
    }

    pub const fn as_secs(self) -> u64 {
        self.0
    }

    pub fn saturating_elapsed_since(self, earlier: Self) -> u64 {
        self.0.saturating_sub(earlier.0)
    }
}

pub trait IntoWireValue {
    fn into_wire_value(self) -> Value;
}

pub fn u64_to_wire_value(n: u64) -> Value {
    if n <= AMF3_INT_MAX as u64 {
        Value::Int(n as i32)
    } else if n <= 9_007_199_254_740_992 {
        Value::Double(n as f64)
    } else {
        Value::String(n.to_string())
    }
}

pub fn i64_to_wire_value(n: i64) -> Value {
    if (i64::from(AMF3_INT_MIN)..=i64::from(AMF3_INT_MAX)).contains(&n) {
        Value::Int(n as i32)
    } else if n.unsigned_abs() <= 9_007_199_254_740_992 {
        Value::Double(n as f64)
    } else {
        Value::String(n.to_string())
    }
}

impl IntoWireValue for Value {
    fn into_wire_value(self) -> Value {
        self
    }
}

impl IntoWireValue for Uid {
    fn into_wire_value(self) -> Value {
        u64_to_wire_value(self.get())
    }
}

impl IntoWireValue for Pid {
    fn into_wire_value(self) -> Value {
        Value::String(self.0)
    }
}

impl IntoWireValue for ServerId {
    fn into_wire_value(self) -> Value {
        Value::String(self.wire_tag())
    }
}

impl IntoWireValue for TemplateId {
    fn into_wire_value(self) -> Value {
        u64_to_wire_value(u64::from(self.get()))
    }
}

impl IntoWireValue for HeroInstanceId {
    fn into_wire_value(self) -> Value {
        u64_to_wire_value(self.get())
    }
}

impl IntoWireValue for GuildId {
    fn into_wire_value(self) -> Value {
        u64_to_wire_value(self.get())
    }
}

impl IntoWireValue for UnixTimestamp {
    fn into_wire_value(self) -> Value {
        u64_to_wire_value(self.0)
    }
}

pub trait RpcContract {
    const CMD: &'static str;
    type Request;
    type Response: IntoWireValue;
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn refinement_types_reject_invalid_zero_and_empty_states() {
        assert_eq!(Uid::new(0), Err(DomainTypeError::ZeroUid));
        assert_eq!(Uid::new(42).map(Uid::get), Ok(42));
        assert_eq!(Pid::parse("   "), Err(DomainTypeError::EmptyPid));
        assert_eq!(Pid::parse("pid_109").unwrap().numeric_suffix(), Some(109));
        assert_eq!(ServerId::new(0), Err(DomainTypeError::ZeroServerId));
        assert_eq!(ServerId::parse("game2900161").unwrap().get(), 2_900_161);
        assert_eq!(
            ServerId::parse("2900161").unwrap().wire_tag(),
            "game2900161"
        );
        assert!(ServerId::parse("game_bad").is_err());
        assert_eq!(TemplateId::new(0), Err(DomainTypeError::ZeroTemplateId));
        assert_eq!(
            HeroInstanceId::new(0),
            Err(DomainTypeError::ZeroHeroInstanceId)
        );
        assert_eq!(GuildId::new(0), Err(DomainTypeError::ZeroGuildId));
    }
}
