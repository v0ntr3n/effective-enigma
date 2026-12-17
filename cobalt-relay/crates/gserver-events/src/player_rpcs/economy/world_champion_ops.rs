use super::*;
use crate::player_rpcs::pvp::run_tivo_battle;
use crate::tivo_world_snapshot::{json_u64, TivoWorldSnapshot};

const WC_STATE_KEY: &str = "world_champion_state";

fn wc_state_map(p: &PlayerProfile) -> BTreeMap<String, PlayerJson> {
    p.event_state
        .get(WC_STATE_KEY)
        .and_then(PlayerJson::as_object)
        .cloned()
        .unwrap_or_default()
}

fn wc_state_u64(st: &BTreeMap<String, PlayerJson>, k: &str, default: u64) -> u64 {
    st.get(k)
        .and_then(|v| {
            v.as_u64()
                .or_else(|| v.as_i64().and_then(|n| u64::try_from(n).ok()))
        })
        .unwrap_or(default)
}

fn clamp_wc_utid(raw: u32, is_tm: bool) -> u32 {
    if is_tm {
        if (1..=36).contains(&raw) {
            raw
        } else if raw % 2 == 1 {
            33
        } else {
            34
        }
    } else if (1..=38).contains(&raw) {
        raw
    } else {
        1
    }
}

fn clamp_wc_dress(raw: u32, is_tm: bool) -> u32 {
    let max_dress = if is_tm { 110 } else { 124 };
    if (1..=max_dress).contains(&raw) {
        raw
    } else if raw == 0 {
        1
    } else {
        ((raw - 1) % max_dress) + 1
    }
}

fn arg_u64_wc(req: &RpcRequest, idx: usize) -> Option<u64> {
    let v = req.args.get(idx)?;
    v.as_i64()
        .filter(|&n| n >= 0)
        .map(|n| n as u64)
        .or_else(|| v.as_str().and_then(|s| s.trim().parse::<u64>().ok()))
}

fn build_wc_pedestal_entry(
    grade: u32,
    pos: u32,
    my_pos: u32,
    p: &PlayerProfile,
    rows: &[PlayerJson],
    is_tm: bool,
) -> Value {
    if pos == my_pos {
        let self_sid = if p.server_id > 0 {
            p.server_id
        } else {
            2_900_162
        };
        let utid = clamp_wc_utid(p.utid, is_tm);
        let dress_id = clamp_wc_dress(p.dress_id, is_tm);
        return vmap!(
            "grade" => grade as i32,
            "npc_id" => 0,
            "pid" => p.pid.as_str(),
            "server_id" => self_sid as i32,
            "va_info" => vmap!(
                "fight_force" => u64_to_amf3(p.fc.max(1)),
                "name" => p.uname.as_str(),
                "level" => p.level.max(1) as i32,
                "utid" => utid as i32,
                "dress_id" => dress_id as i32,
                "avatar_id" => p.avatar_id as i32,
            ),
        );
    }

    let idx = usize::try_from(pos.saturating_sub(1)).unwrap_or(0);
    if !rows.is_empty() {
        let row = &rows[idx % rows.len()];
        let wrap = (idx / rows.len()) as u64;
        let base_pid = json_u64(row.get("pid")).unwrap_or(7_000_000 + u64::from(pos));
        let pid = base_pid.saturating_add(wrap.saturating_mul(100_000) + wrap * u64::from(pos));
        let sid = json_u64(row.get("server_id")).unwrap_or(2_900_161) as u32;
        let uname = row
            .get("uname")
            .and_then(PlayerJson::as_str)
            .filter(|s| !s.is_empty())
            .unwrap_or("Đấu Sĩ Thời Quang");
        let level = json_u64(row.get("level")).unwrap_or(180).clamp(1, 250) as u32;
        let base_fc = json_u64(row.get("fight_force")).unwrap_or(5_000_000);
        let fc = if wrap > 0 {
            (base_fc / (wrap + 2)).max(200_000)
        } else {
            base_fc.max(200_000)
        };
        let utid = clamp_wc_utid(json_u64(row.get("utid")).unwrap_or(17) as u32, is_tm);
        let dress_id = clamp_wc_dress(json_u64(row.get("dress_id")).unwrap_or(2) as u32, is_tm);
        return vmap!(
            "grade" => grade as i32,
            "npc_id" => 0,
            "pid" => u64_to_amf3(pid),
            "server_id" => sid as i32,
            "va_info" => vmap!(
                "fight_force" => u64_to_amf3(fc),
                "name" => uname,
                "level" => level as i32,
                "utid" => utid as i32,
                "dress_id" => dress_id as i32,
                "avatar_id" => 0,
            ),
        );
    }

    let utid = clamp_wc_utid((pos % 12) * 2 + 1, is_tm);
    let dress_id = clamp_wc_dress(pos, is_tm);
    vmap!(
        "grade" => grade as i32,
        "npc_id" => 0,
        "pid" => u64_to_amf3(8_000_000 + u64::from(pos)),
        "server_id" => 2_900_161,
        "va_info" => vmap!(
            "fight_force" => u64_to_amf3(1_500_000u64.saturating_sub(u64::from(pos) * 15_000).max(100_000)),
            "name" => format!("Thủ Quân {pos}"),
            "level" => 150,
            "utid" => utid as i32,
            "dress_id" => dress_id as i32,
            "avatar_id" => 0,
        ),
    )
}

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, req: &RpcRequest, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let is_tm = ctx.is_tm;
    match m {
        "worldChampion.getPromotionInfo" | "worldChampion.getTempleInfo" => {
            let snap_key = if m == "worldChampion.getPromotionInfo" {
                "worldChampion.getPromotionInfo(1)"
            } else {
                "worldChampion.getTempleInfo"
            };
            let val = TivoWorldSnapshot::global()
                .rpc_rebased(snap_key, now_ts)
                .map(|j| player_json_to_amf3(&j))
                .unwrap_or_else(Value::empty_array);
            rpc_ok(val)
        }

        "worldChampion.getInfo" => {
            let today = gserver_player::logical_day_index(now_ts);
            // Active 48-hour audition window (`CONTEST_TIME_STATE_GET32`, `CONTEST_STATE_TIME2`)
            // so `WorldChampionData:parseData` resolves `cruStateDto` and renders live countdown.
            let begin_time = now_ts.saturating_sub(600);
            let end_time = begin_time.saturating_add(172_800);
            ctx.read_profile(|p| {
                let (praise_num, va_praise) = read_world_champion_praise_amf3(p, today);
                let st = wc_state_map(p);
                let cur_pos = st
                    .get("pos")
                    .and_then(PlayerJson::as_i64)
                    .map_or(-1i32, |v| v.clamp(1, 64) as i32);
                let rank_val = if cur_pos > 0 { cur_pos } else { 1 };
                let update_fmt_time = wc_state_u64(&st, "update_fmt_time", 0);
                let challenge_time = wc_state_u64(&st, "challenge_time", 0);
                let support_pos = wc_state_u64(&st, "support_pos", 0) as i32;
                Value::map([
                    ("ret", Value::String("ok".into())),
                    ("stage", Value::Int(1)),
                    ("round", Value::Int(1)),
                    ("rank", Value::Int(rank_val)),
                    ("score", Value::Int(1000)),
                    ("win_num", Value::Int(0)),
                    ("atk_num", Value::Int(5)),
                    ("buy_num", Value::Int(0)),
                    ("fight_force", u64_to_amf3(p.fc)),
                    ("update_fmt_time", u64_to_amf3(update_fmt_time)),
                    ("challenge_time", u64_to_amf3(challenge_time)),
                    ("begin_time", u64_to_amf3(begin_time)),
                    ("end_time", u64_to_amf3(end_time)),
                    ("grade", Value::Int(1)),
                    ("pos", Value::Int(cur_pos)),
                    ("status", Value::Int(1)),
                    ("support_pos", Value::Int(support_pos)),
                    ("can_challenge", Value::Int(1)),
                    ("praise_use_num", Value::Int(praise_num)),
                    ("va_praise", va_praise),
                    ("va_info", Value::empty_array()),
                ])
            })
        }

        "worldChampion.getPageInfo" => {
            let grade = arg_u64_wc(req, 0).unwrap_or(1).max(1) as u32;
            let page = arg_u64_wc(req, 1).unwrap_or(1).clamp(1, 8) as u32;
            let start = (page - 1) * 8 + 1;
            let rows = TivoWorldSnapshot::global().world_rank_rows();
            ctx.read_profile(|p| {
                let st = wc_state_map(p);
                let my_pos = st
                    .get("pos")
                    .and_then(PlayerJson::as_u64)
                    .map_or(0u32, |v| v.clamp(1, 64) as u32);
                let mut page_map = Vec::with_capacity(8);
                for pos in start..start + 8 {
                    let entry = build_wc_pedestal_entry(grade, pos, my_pos, p, rows, is_tm);
                    page_map.push((pos.to_string(), entry));
                }
                Value::map(page_map)
            })
        }

        "worldChampion.getBattleDataOfUser" => {
            let sid = arg_u64_wc(req, 0).map(|v| v as u32);
            let pid = arg_u64_wc(req, 1);
            let form = TivoWorldSnapshot::global()
                .get_world_formation(sid, pid, None)
                .or_else(|| {
                    ctx.store
                        .get_player(ctx.uid)
                        .map(|p| player_json_to_amf3(&p.to_vnsg2_other_position_info()))
                })
                .unwrap_or_else(Value::empty_array);
            rpc_ok(form)
        }

        "worldChampion.getAuditionRecord" => rpc_ok(Value::empty_array()),

        "worldChampion.getPromotionReport" => rpc_ok(vmap!(
            "report" => Value::empty_array(),
            "noFight" => true,
        )),

        "worldChampion.getBattleRecordByRecordId" => {
            let brid = arg_u64_wc(req, 0).unwrap_or(0);
            let out = if brid > 0 {
                ctx.gameplay
                    .copy
                    .get_record_blob(brid)
                    .map(Value::ByteArray)
                    .unwrap_or_else(Value::empty_array)
            } else {
                Value::empty_array()
            };
            rpc_ok(out)
        }

        "worldChampion.updateFightInfo" => ctx.mutate_sync_user(
            |p| {
                let mut st = wc_state_map(p);
                st.insert("update_fmt_time".into(), PlayerJson::from(now_ts));
                p.event_state
                    .insert(WC_STATE_KEY.into(), PlayerJson::Object(st));
                Ok(p.fc)
            },
            |_, fc| vmap!("ret" => "ok", "fight_force" => u64_to_amf3(fc)),
        ),

        "worldChampion.userAttack" => {
            let target_pid = arg_u64_wc(req, 1).unwrap_or(0);
            let Some(btl) =
                run_tivo_battle(ctx, target_pid, 720_010, "Đấu Sĩ Thời Quang", 150, 800_000)
            else {
                return rpc_err("player_not_found");
            };
            rpc_ok(btl.fight_amf)
        }

        "worldChampion.challenge" => {
            let target_pos = arg_u64_wc(req, 1).unwrap_or(2).clamp(1, 64) as u32;
            let target_pid = arg_u64_wc(req, 3).unwrap_or(0);
            let (opp_lv, opp_fc) = ctx
                .store
                .get_player(ctx.uid)
                .map(|p| (p.level.max(1), (p.fc.saturating_mul(60) / 100).max(200)))
                .unwrap_or((150, 800_000));
            let Some(btl) = run_tivo_battle(
                ctx,
                target_pid,
                720_010,
                "Đấu Sĩ Thời Quang",
                opp_lv,
                opp_fc,
            ) else {
                return rpc_err("player_not_found");
            };
            ctx.mutate_sync_user(
                |p| {
                    let mut st = wc_state_map(p);
                    st.insert("challenge_time".into(), PlayerJson::from(now_ts));
                    if btl.is_win {
                        st.insert("pos".into(), PlayerJson::from(target_pos));
                    }
                    p.event_state
                        .insert(WC_STATE_KEY.into(), PlayerJson::Object(st));
                    Ok(())
                },
                |_, ()| {
                    vmap!(
                        "ret" => "ok",
                        "result" => i32::from(btl.is_win),
                        "challenge_time" => u64_to_amf3(now_ts),
                        "battleRecord" => btl.fight_amf.clone(),
                    )
                },
            )
        }

        "worldChampion.support" => {
            let pos = arg_u64_wc(req, 1).unwrap_or(1).clamp(1, 64) as u32;
            ctx.mutate_sync_user(
                |p| {
                    let mut st = wc_state_map(p);
                    st.insert("support_pos".into(), PlayerJson::from(pos));
                    p.event_state
                        .insert(WC_STATE_KEY.into(), PlayerJson::Object(st));
                    Ok(())
                },
                |_, ()| Value::String("ok".into()),
            )
        }

        "worldChampion.doPraise" => {
            let today = gserver_player::logical_day_index(now_ts);
            let target_sid = arg_i64(req, 0).unwrap_or(0).max(0) as u32;
            let target_pid = req
                .args
                .get(1)
                .map(|v| match v {
                    Value::String(s) => s.clone(),
                    Value::Int(i) => i.to_string(),
                    Value::Double(d) => (*d as i64).to_string(),
                    _ => String::new(),
                })
                .unwrap_or_default();
            let res = ctx.mutate_sync(
                |p| {
                    let root = ensure_wc_praise_obj(p, today);
                    let cur_num = root
                        .get("praise_use_num")
                        .and_then(PlayerJson::as_u64)
                        .unwrap_or(0);
                    if cur_num >= 5 {
                        return Ok((BagDelta::default(), "times limit"));
                    }
                    let arr_val = root
                        .entry("va_praise".to_owned())
                        .or_insert_with(|| PlayerJson::Array(Vec::new()));
                    if !matches!(arr_val, PlayerJson::Array(_)) {
                        *arr_val = PlayerJson::Array(Vec::new());
                    }
                    if let PlayerJson::Array(arr) = arr_val {
                        arr.push(PlayerJson::Array(vec![
                            PlayerJson::from(target_sid),
                            PlayerJson::from(target_pid.clone()),
                        ]));
                    }
                    root.insert("praise_use_num".into(), PlayerJson::from(cur_num + 1));
                    let _ = p.grant_currency(CurrencyType::Copper, 50_000, now_ts);
                    Ok((BagDelta::default(), "ok"))
                },
                |_, status| Value::String(status.into()),
            );
            if let Some(Ok(ref ok)) = res {
                if ok.ret.as_str() == Some("ok") && !target_pid.is_empty() {
                    let kv_key = format!("sp:{target_sid}:{target_pid}");
                    increment_praise_count_kv(ctx.store, &kv_key, now_ts);
                }
            }
            res
        }

        _ => None,
    }
}
