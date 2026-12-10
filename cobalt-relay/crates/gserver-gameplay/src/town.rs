use std::collections::BTreeMap;

use crate::player::PlayerState;
use crate::protocol::{push, DtoValue, PushPacket};

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct TownMapConfig {
    pub town_id: u32,
    pub name: &'static str,
    pub min_level: u32,
    pub max_visible_players: usize,
    pub spawn_x: i32,
    pub spawn_y: i32,
    pub min_x: i32,
    pub max_x: i32,
    pub min_y: i32,
    pub max_y: i32,
    pub walk_speed: u32,
}

impl TownMapConfig {
    pub fn preset(town_id: u32) -> Self {
        let (tid, name, min_level, max_vis, sx, sy, min_x, max_x, max_y) = match town_id {
            1 => (1, "Dao Nguyen Thon", 0, 10, 40, 40, 0, 2500, 350),
            2 => (2, "Lac Duong", 5, 20, 40, 40, 0, 2500, 400),
            3 => (3, "Truong An", 0, 40, 120, 120, 0, 2772, 768),
            101 => (101, "Boss TG Truong Giac", 0, 20, 40, 40, 0, 1250, 300),
            _ => (
                999,
                "Hoang Thanh (RoyalCity)",
                1,
                30,
                260,
                160,
                50,
                2770,
                342,
            ),
        };
        Self {
            town_id: tid,
            name,
            min_level,
            max_visible_players: max_vis,
            spawn_x: sx,
            spawn_y: sy,
            min_x,
            max_x,
            min_y: 0,
            max_y,
            walk_speed: 200,
        }
    }

    pub fn clamp_point(&self, x: i32, y: i32) -> (i32, i32) {
        (
            x.clamp(self.min_x, self.max_x),
            y.clamp(self.min_y, self.max_y),
        )
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum MainTownCrashRisk {
    InvalidServerOpenTime(String),
    MissingProtagonistFormation,
    DanglingFormationHero(u64),
}

pub fn validate_maintown_bootstrap(player: &PlayerState) -> Result<(), MainTownCrashRisk> {
    if player.server_open_time.len() < 14
        || !player
            .server_open_time
            .bytes()
            .take(14)
            .all(|b| b.is_ascii_digit())
    {
        return Err(MainTownCrashRisk::InvalidServerOpenTime(
            player.server_open_time.clone(),
        ));
    }
    let main_hid = player.roster.formation[0];
    if main_hid == 0 || !player.roster.heroes.contains_key(&main_hid) {
        return Err(MainTownCrashRisk::MissingProtagonistFormation);
    }
    for &hid in &player.roster.formation {
        if hid != 0 && !player.roster.heroes.contains_key(&hid) {
            return Err(MainTownCrashRisk::DanglingFormationHero(hid));
        }
    }
    Ok(())
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct TownPlayerPresence {
    pub uid: u64,
    pub icuid: String,
    pub uname: String,
    pub utid: u32,
    pub dress_id: u32,
    pub title_id: u32,
    pub server_id: String,
    pub fight_force: u64,
    pub vip: u32,
    pub level: u32,
    pub x: i32,
    pub y: i32,
    pub dir: i32,
    pub town_id: u32,
    pub instance_id: u32,
}

impl TownPlayerPresence {
    pub fn from_player(
        player: &PlayerState,
        town_id: u32,
        instance_id: u32,
        x: i32,
        y: i32,
    ) -> Self {
        Self {
            uid: player.uid,
            icuid: format!("{}_{}", player.server_id, player.uid),
            uname: player.uname.clone(),
            utid: player.utid,
            dress_id: player.dress_id,
            title_id: player.title_id,
            server_id: player.server_id.clone(),
            fight_force: player.fight_force(),
            vip: player.vip,
            level: player.level,
            x,
            y,
            dir: 1,
            town_id,
            instance_id,
        }
    }

    pub fn to_dto(&self) -> DtoValue {
        let extra = DtoValue::map([
            ("icuid", DtoValue::from(self.icuid.as_str())),
            ("uid", DtoValue::from(self.uid)),
            ("uname", DtoValue::from(self.uname.as_str())),
            ("utid", DtoValue::from(self.utid)),
            ("dress_id", DtoValue::from(self.dress_id)),
            ("title_id", DtoValue::from(self.title_id)),
            ("server_id", DtoValue::from(self.server_id.as_str())),
            ("fight_force", DtoValue::from(self.fight_force)),
            ("vip", DtoValue::from(self.vip)),
            ("level", DtoValue::from(self.level)),
        ]);
        DtoValue::map([
            ("uid", DtoValue::from(self.uid)),
            ("icuid", DtoValue::from(self.icuid.as_str())),
            ("uname", DtoValue::from(self.uname.as_str())),
            ("utid", DtoValue::from(self.utid)),
            ("dress_id", DtoValue::from(self.dress_id)),
            ("title_id", DtoValue::from(self.title_id)),
            ("level", DtoValue::from(self.level)),
            ("vip", DtoValue::from(self.vip)),
            ("fight_force", DtoValue::from(self.fight_force)),
            ("x", DtoValue::from(self.x)),
            ("y", DtoValue::from(self.y)),
            ("dir", DtoValue::from(self.dir)),
            (
                "pos",
                DtoValue::map([("x", DtoValue::from(self.x)), ("y", DtoValue::from(self.y))]),
            ),
            ("extra", extra),
        ])
    }
}

pub type PeerPushList = Vec<(u64, PushPacket)>;

#[derive(Debug, Clone)]
struct TownInstance {
    config: TownMapConfig,
    occupants: BTreeMap<u64, TownPlayerPresence>,
}

#[derive(Debug, Clone, Default)]
pub struct TownRoomManager {
    instances: BTreeMap<(u32, u32), TownInstance>,
    player_loc: BTreeMap<u64, (u32, u32)>,
}

impl TownRoomManager {
    pub fn new() -> Self {
        Self::default()
    }

    pub fn enter_town(
        &mut self,
        player: &PlayerState,
        town_id: u32,
        req_x: Option<i32>,
        req_y: Option<i32>,
        now_ts: u64,
    ) -> Result<(DtoValue, PeerPushList), &'static str> {
        validate_maintown_bootstrap(player).map_err(|_| "maintown_bootstrap_invalid")?;
        let cfg = TownMapConfig::preset(town_id);
        if player.level < cfg.min_level {
            return Err("level_not_enough");
        }
        let mut broadcasts = if self.player_loc.contains_key(&player.uid) {
            self.leave_town(player.uid, now_ts).1
        } else {
            Vec::new()
        };

        let mut target_inst_id = 1u32;
        for (&(_, inst_id), inst) in self
            .instances
            .range((cfg.town_id, 1)..=(cfg.town_id, u32::MAX))
        {
            if inst_id > target_inst_id || inst.occupants.len() < cfg.max_visible_players {
                break;
            }
            target_inst_id = inst_id.saturating_add(1);
        }
        let (x, y) = cfg.clamp_point(req_x.unwrap_or(cfg.spawn_x), req_y.unwrap_or(cfg.spawn_y));
        let presence = TownPlayerPresence::from_player(player, cfg.town_id, target_inst_id, x, y);
        let self_icuid = presence.icuid.clone();
        let presence_dto = presence.to_dto();
        let inst = self
            .instances
            .entry((cfg.town_id, target_inst_id))
            .or_insert_with(|| TownInstance {
                config: cfg.clone(),
                occupants: BTreeMap::new(),
            });

        if !inst.occupants.is_empty() {
            let add_pkt = PushPacket::new(push::TOWN_ADD_PLAYER, presence_dto.clone(), now_ts);
            broadcasts.extend(
                inst.occupants
                    .keys()
                    .copied()
                    .filter(|&p| p != player.uid)
                    .map(|p| (p, add_pkt.clone())),
            );
        }
        inst.occupants.insert(player.uid, presence);
        self.player_loc
            .insert(player.uid, (cfg.town_id, target_inst_id));

        let peers: Vec<DtoValue> = inst
            .occupants
            .iter()
            .map(|(&occ_uid, occ)| {
                if occ_uid == player.uid {
                    presence_dto.clone()
                } else {
                    occ.to_dto()
                }
            })
            .collect();
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("town_id", DtoValue::from(cfg.town_id)),
                ("instance_id", DtoValue::from(target_inst_id)),
                ("self_icuid", DtoValue::from(self_icuid)),
                ("x", DtoValue::from(x)),
                ("y", DtoValue::from(y)),
                ("speed", DtoValue::from(cfg.walk_speed)),
                ("enter_list", DtoValue::Array(peers.clone())),
                ("arrUser", DtoValue::Array(peers)),
            ]),
            broadcasts,
        ))
    }

    pub fn is_in_royal_city(&self, uid: u64) -> bool {
        self.player_loc
            .get(&uid)
            .is_some_and(|&(tid, _)| tid == 999)
    }

    pub fn enter_shadow_info(&self, player: &PlayerState, town_id: u32) -> DtoValue {
        let cfg = TownMapConfig::preset(town_id);
        let mut shadows =
            vec![
                TownPlayerPresence::from_player(player, cfg.town_id, 1, cfg.spawn_x, cfg.spawn_y)
                    .to_dto(),
            ];
        if let Some(inst) = self.instances.get(&(cfg.town_id, 1)) {
            for (&peer_uid, occ) in &inst.occupants {
                if peer_uid != player.uid && shadows.len() < cfg.max_visible_players {
                    shadows.push(occ.to_dto());
                }
            }
        }
        DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("town_id", DtoValue::from(cfg.town_id)),
            ("shadow_list", DtoValue::Array(shadows.clone())),
            ("enter_list", DtoValue::Array(shadows)),
        ])
    }

    pub fn leave_town(&mut self, uid: u64, now_ts: u64) -> (DtoValue, PeerPushList) {
        let mut broadcasts = Vec::new();
        if let Some(loc) = self.player_loc.remove(&uid) {
            if let Some(inst) = self.instances.get_mut(&loc) {
                if let Some(removed) = inst.occupants.remove(&uid) {
                    let pkt = PushPacket::new(
                        push::TOWN_DEL_PLAYER,
                        DtoValue::map([
                            ("uid", DtoValue::from(uid)),
                            ("icuid", DtoValue::from(removed.icuid.as_str())),
                        ]),
                        now_ts,
                    );
                    broadcasts.extend(inst.occupants.keys().copied().map(|p| (p, pkt.clone())));
                }
            }
        }
        (DtoValue::map([("ret", DtoValue::from("ok"))]), broadcasts)
    }

    pub fn get_enter_list(&self, uid: u64) -> DtoValue {
        self.player_loc
            .get(&uid)
            .and_then(|loc| self.instances.get(loc))
            .map_or_else(
                || DtoValue::Array(Vec::new()),
                |inst| {
                    DtoValue::Array(
                        inst.occupants
                            .values()
                            .map(TownPlayerPresence::to_dto)
                            .collect(),
                    )
                },
            )
    }

    pub fn move_player(
        &mut self,
        uid: u64,
        dest_x: i32,
        dest_y: i32,
        now_ts: u64,
    ) -> Result<(DtoValue, PeerPushList), &'static str> {
        let &loc = self.player_loc.get(&uid).ok_or("not_in_town")?;
        let inst = self.instances.get_mut(&loc).ok_or("not_in_town")?;
        let (x, y) = inst.config.clamp_point(dest_x, dest_y);
        let occ = inst.occupants.get_mut(&uid).ok_or("not_in_town")?;
        if x > occ.x {
            occ.dir = 1;
        } else if x < occ.x {
            occ.dir = -1;
        }
        (occ.x, occ.y) = (x, y);
        let (dir, icuid) = (occ.dir, occ.icuid.clone());
        let pkt = PushPacket::new(
            push::TOWN_MOVE,
            DtoValue::map([
                ("uid", DtoValue::from(uid)),
                ("icuid", DtoValue::from(icuid.as_str())),
                ("x", DtoValue::from(x)),
                ("y", DtoValue::from(y)),
                ("dir", DtoValue::from(dir)),
            ]),
            now_ts,
        );
        let broadcasts = inst
            .occupants
            .keys()
            .copied()
            .filter(|&p| p != uid)
            .map(|p| (p, pkt.clone()))
            .collect();
        Ok((
            DtoValue::map([
                ("ret", DtoValue::from("ok")),
                ("x", DtoValue::from(x)),
                ("y", DtoValue::from(y)),
                ("dir", DtoValue::from(dir)),
            ]),
            broadcasts,
        ))
    }

    pub fn sync_player_appearance(&mut self, player: &PlayerState, now_ts: u64) -> PeerPushList {
        let Some(&loc) = self.player_loc.get(&player.uid) else {
            return Vec::new();
        };
        let Some(inst) = self.instances.get_mut(&loc) else {
            return Vec::new();
        };
        let Some(occ) = inst.occupants.get_mut(&player.uid) else {
            return Vec::new();
        };
        occ.uname = player.uname.clone();
        occ.dress_id = player.dress_id;
        occ.title_id = player.title_id;
        occ.vip = player.vip;
        occ.level = player.level;
        occ.fight_force = player.fight_force();
        let pkt = PushPacket::new(push::TOWN_UPDATE, occ.to_dto(), now_ts);
        inst.occupants
            .keys()
            .copied()
            .filter(|&p| p != player.uid)
            .map(|p| (p, pkt.clone()))
            .collect()
    }

    pub fn castle_building_info_dto(building_kind: &str) -> DtoValue {
        let btype = match building_kind {
            "workshop.getInfo" | "tmWorkshop.getInfo" => 2u32,
            "market.getInfo" | "tmMarket.getInfo" => 3u32,
            "smithy.getInfo" | "tmSmithy.getInfo" => 4u32,
            _ => 1u32,
        };
        let b1 = DtoValue::map([
            ("building_id", DtoValue::from(1u32)),
            ("type", DtoValue::from(btype)),
            ("level", DtoValue::from(1u32)),
            ("lvup_cd", DtoValue::from(0u64)),
            ("build_time", DtoValue::from(0u64)),
            (
                "va_castle",
                DtoValue::map([(
                    "pos",
                    DtoValue::array([DtoValue::from(1u32), DtoValue::from(1u32)]),
                )]),
            ),
        ]);
        DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("kind", DtoValue::from(building_kind)),
            ("level", DtoValue::from(1u32)),
            ("cd_time", DtoValue::from(0u32)),
            (
                "queue",
                DtoValue::map([
                    ("num", DtoValue::from(1u32)),
                    ("max_num", DtoValue::from(1u32)),
                ]),
            ),
            ("building", DtoValue::map([("1", b1)])),
            ("va_extra", DtoValue::Map(BTreeMap::new())),
        ])
    }

    pub fn imperial_city_host_dto(ip: &str, port: u16, token: &str) -> DtoValue {
        DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("ip", DtoValue::from(ip)),
            ("port", DtoValue::from(u32::from(port))),
            ("token", DtoValue::from(token)),
        ])
    }

    pub fn imperial_city_login_dto(uid: u64, server_id: &str) -> DtoValue {
        DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("uid", DtoValue::from(uid)),
            ("icuid", DtoValue::from(format!("{server_id}_{uid}"))),
        ])
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn castle_building_info_matches_town_data_lua_queue_and_pos_schema() {
        let dto = TownRoomManager::castle_building_info_dto("castle.getInfo");
        let q = dto.get("queue").unwrap();
        assert_eq!(
            (
                q.get("num").and_then(DtoValue::as_u32),
                q.get("max_num").and_then(DtoValue::as_u32)
            ),
            (Some(1), Some(1))
        );
        let b1 = dto.get("building").and_then(|b| b.get("1")).unwrap();
        assert_eq!(
            (
                b1.get("building_id").and_then(DtoValue::as_u32),
                b1.get("level").and_then(DtoValue::as_u32)
            ),
            (Some(1), Some(1))
        );
        let pos = b1
            .get("va_castle")
            .and_then(|vc| vc.get("pos"))
            .and_then(DtoValue::as_array)
            .unwrap();
        assert_eq!(
            (pos.len(), pos[0].as_u32(), pos[1].as_u32()),
            (2, Some(1), Some(1))
        );
    }

    #[test]
    fn shadow_info_and_imperial_city_gateway_helpers_work() {
        let mut mgr = TownRoomManager::new();
        let (p1, p2) = (
            PlayerState::new(1001, "ChuaCong", 1),
            PlayerState::new(1002, "Peer", 2),
        );
        mgr.enter_town(&p2, 1, Some(100), Some(120), 1_700_000_000)
            .unwrap();
        let shadow = mgr.enter_shadow_info(&p1, 1);
        assert_eq!(shadow.get("ret").and_then(DtoValue::as_str), Some("ok"));
        assert_eq!(
            shadow
                .get("shadow_list")
                .and_then(DtoValue::as_array)
                .unwrap()
                .len(),
            2
        );
        assert_eq!(
            TownRoomManager::imperial_city_host_dto("127.0.0.1", 8002, "tok_ic")
                .get("port")
                .and_then(DtoValue::as_u32),
            Some(8002)
        );
        assert_eq!(
            TownRoomManager::imperial_city_login_dto(1001, "s1")
                .get("icuid")
                .and_then(DtoValue::as_str),
            Some("s1_1001")
        );
    }
}
