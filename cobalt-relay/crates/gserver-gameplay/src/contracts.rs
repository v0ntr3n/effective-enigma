use crate::protocol::DtoValue;

pub trait IntoDto {
    fn into_dto(self) -> DtoValue;
}

impl IntoDto for DtoValue {
    fn into_dto(self) -> DtoValue {
        self
    }
}

pub trait GameplayRpcContract {
    const CMD: &'static str;
    type Response: IntoDto;
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TmArenaMatchStatus {
    Ok,
    InCooldown,
}

impl TmArenaMatchStatus {
    pub const fn as_wire_str(self) -> &'static str {
        match self {
            Self::Ok => "ok",
            Self::InCooldown => "incd",
        }
    }
}

#[derive(Debug, Clone, PartialEq)]
pub struct TmArenaMatchResponse {
    pub status: TmArenaMatchStatus,
    pub match_refresh_time: u64,
    pub atk_num: u32,
    pub player_info: Vec<DtoValue>,
}

impl IntoDto for TmArenaMatchResponse {
    fn into_dto(self) -> DtoValue {
        DtoValue::map([
            ("err", DtoValue::from(self.status.as_wire_str())),
            ("matchRefreshTime", DtoValue::from(self.match_refresh_time)),
            ("atkNum", DtoValue::from(self.atk_num)),
            ("playerInfo", DtoValue::Array(self.player_info)),
        ])
    }
}

pub struct TmArenaMatchContract;

impl GameplayRpcContract for TmArenaMatchContract {
    const CMD: &'static str = "tmarena.match";
    type Response = TmArenaMatchResponse;
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn tm_arena_match_contract_always_includes_match_refresh_time() {
        let resp = TmArenaMatchResponse {
            status: TmArenaMatchStatus::InCooldown,
            match_refresh_time: 3,
            atk_num: 5,
            player_info: Vec::new(),
        };
        let dto = resp.into_dto();
        let DtoValue::Map(map) = dto else {
            panic!("expected DtoValue::Map");
        };
        assert_eq!(map.get("err"), Some(&DtoValue::from("incd")));
        assert_eq!(map.get("matchRefreshTime"), Some(&DtoValue::from(3u64)));
        assert_eq!(map.get("atkNum"), Some(&DtoValue::from(5u32)));
        assert!(map.contains_key("playerInfo"));
    }
}
