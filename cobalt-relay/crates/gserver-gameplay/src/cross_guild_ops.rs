//! Extracted CrossGuild contribution, daily box reward, and tech upgrade operations
//! (keeps `cross_guild.rs` strictly under its Gate 1 byte ceiling).

use std::collections::BTreeMap;

use crate::cross_guild::CrossGuildEngine;
use crate::mail::{grant_rewards_to_player, RewardEntry};
use crate::player::PlayerState;
use crate::protocol::{DtoValue, PushPacket};

impl CrossGuildEngine {
    pub fn contribute(
        &mut self,
        player: &mut PlayerState,
        build_type: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let Some(&gid) = self.player_guild.get(&player.uid) else {
            return Ok((DtoValue::from("not_In_Guild"), Vec::new()));
        };
        let Some(guild) = self.guilds.get_mut(&gid) else {
            return Ok((DtoValue::from("not_In_Guild"), Vec::new()));
        };
        let day = Self::day_bucket(now_ts);
        if guild.contri_day_bucket != day {
            guild.contri_day_bucket = day;
            guild.contri_num = 0;
            guild.daily_progress = 0;
        }
        let Some(member) = guild.members.get_mut(&player.uid) else {
            return Ok((DtoValue::from("not_In_Guild"), Vec::new()));
        };
        if member.contri_day_bucket == day && member.contri_type > 0 {
            return Ok((DtoValue::from("processed"), Vec::new()));
        }
        let tier = build_type.clamp(1, 3);
        let (cost_copper, cost_gold) = match tier {
            1 => (30_000i64, 0i64),
            2 => (0i64, 50i64),
            _ => (0i64, 200i64),
        };
        if cost_copper > 0 && player.copper < cost_copper {
            return Err("not_enough_copper");
        }
        if cost_gold > 0 && player.gold < cost_gold {
            return Err("not_enough_gold");
        }
        player.copper -= cost_copper;
        player.gold -= cost_gold;
        let gain_contri = u64::from(tier) * 200;
        let gain_prog = u64::from(tier) * 500;
        member.contri_day_bucket = day;
        member.contri_type = tier;
        member.contri_total = member.contri_total.saturating_add(gain_contri);
        guild.contri_num += 1;
        guild.daily_progress = guild.daily_progress.saturating_add(gain_prog);
        guild.curr_exp = guild.curr_exp.saturating_add(gain_prog);
        while guild.guild_level < 10 {
            let Some(&req) = Self::LEVEL_UP_SCORES.get((guild.guild_level - 1) as usize) else {
                break;
            };
            if guild.curr_exp < req {
                break;
            }
            guild.curr_exp -= req;
            guild.guild_level += 1;
        }
        player.cross_guild_level = guild.guild_level;
        guild.state_seq = guild.state_seq.saturating_add(1);
        player.clan_contri = player.clan_contri.saturating_add(gain_contri);
        player.cross_guild_coin = player.cross_guild_coin.saturating_add(gain_contri);
        let pushes = vec![PlayerState::build_user_update_push(
            [
                ("guild_point", DtoValue::from(player.clan_contri)),
                ("cross_guild_coin", DtoValue::from(player.cross_guild_coin)),
                ("copper", DtoValue::from(player.copper)),
                ("gold", DtoValue::from(player.gold)),
            ],
            now_ts,
        )];
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn get_reward(
        &mut self,
        player: &mut PlayerState,
        box_type: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let Some(&gid) = self.player_guild.get(&player.uid) else {
            return Ok((DtoValue::from("not_In_Guild"), Vec::new()));
        };
        let Some(guild) = self.guilds.get_mut(&gid) else {
            return Ok((DtoValue::from("not_In_Guild"), Vec::new()));
        };
        let box_clamped = box_type.clamp(1, 4);
        let req_prog = [500u64, 1_000, 2_000, 3_500][(box_clamped - 1) as usize];
        let day = Self::day_bucket(now_ts);
        if guild.daily_progress < req_prog {
            return Ok((DtoValue::from("progress_not_enough"), Vec::new()));
        }
        let Some(member) = guild.members.get_mut(&player.uid) else {
            return Ok((DtoValue::from("not_In_Guild"), Vec::new()));
        };
        if member.reward_day_bucket != 0 && member.reward_day_bucket != day {
            member.va_reward_type.clear();
        }
        if member.va_reward_type.contains(&box_clamped) {
            return Ok((DtoValue::from("processed"), Vec::new()));
        }
        let mut pushes = grant_rewards_to_player(
            player,
            &[
                RewardEntry::Copper(20_000),
                RewardEntry::Item {
                    tid: 19_178,
                    qty: 5,
                },
            ],
            now_ts,
        )?;
        let gain_contri = u64::from(box_clamped) * 200;
        player.clan_contri = player.clan_contri.saturating_add(gain_contri);
        player.cross_guild_coin = player.cross_guild_coin.saturating_add(gain_contri);
        pushes.push(PlayerState::build_user_update_push(
            [
                ("guild_point", DtoValue::from(player.clan_contri)),
                ("cross_guild_coin", DtoValue::from(player.cross_guild_coin)),
            ],
            now_ts,
        ));
        let member_mut = guild.members.get_mut(&player.uid).expect("checked");
        member_mut.contri_total = member_mut.contri_total.saturating_add(gain_contri);
        member_mut.reward_day_bucket = day;
        member_mut.va_reward_type.insert(box_clamped);
        guild.state_seq = guild.state_seq.saturating_add(1);
        Ok((DtoValue::from("ok"), pushes))
    }

    pub fn tech_level_up(&mut self, uid: u64, tech_id: u32) -> DtoValue {
        let Some(&gid) = self.player_guild.get(&uid) else {
            return DtoValue::from("not_In_Guild");
        };
        let entry = self
            .tech_levels
            .entry(gid)
            .or_default()
            .entry(tech_id.max(1))
            .or_insert(0);
        if *entry >= 50 {
            return DtoValue::from("max_level");
        }
        *entry += 1;
        let new_lv = *entry;
        if let Some(guild) = self.guilds.get_mut(&gid) {
            guild.state_seq = guild.state_seq.saturating_add(1);
        }
        DtoValue::map([
            ("ret", DtoValue::from("ok")),
            ("level", DtoValue::from(new_lv)),
            ("curExp", DtoValue::from(u64::from(new_lv) * 100)),
            ("sub", DtoValue::Map(BTreeMap::new())),
        ])
    }

    pub fn tech_level_up_with_cost(
        &mut self,
        player: &mut PlayerState,
        tech_id: u32,
        now_ts: u64,
    ) -> Result<(DtoValue, Vec<PushPacket>), &'static str> {
        let Some(&gid) = self.player_guild.get(&player.uid) else {
            return Ok((DtoValue::from("not_In_Guild"), Vec::new()));
        };
        let cur_lv = self
            .tech_levels
            .get(&gid)
            .and_then(|m| m.get(&tech_id.max(1)))
            .copied()
            .unwrap_or(0);
        if cur_lv >= 50 {
            return Ok((DtoValue::from("max_level"), Vec::new()));
        }
        let cost = 20_000i64.saturating_mul(i64::from(cur_lv + 1));
        let contri_cost = 500u64.saturating_mul(u64::from(cur_lv + 1));
        if player.copper < cost {
            return Err("not_enough_copper");
        }
        if player.clan_contri < contri_cost {
            return Err("not_enough_clan_contri");
        }
        player.copper -= cost;
        player.clan_contri -= contri_cost;
        let ret = self.tech_level_up(player.uid, tech_id);
        let pushes = vec![PlayerState::build_user_update_push(
            [
                ("copper", DtoValue::from(player.copper)),
                ("guild_point", DtoValue::from(player.clan_contri)),
                ("clan_contri", DtoValue::from(player.clan_contri)),
            ],
            now_ts,
        )];
        Ok((ret, pushes))
    }
}
