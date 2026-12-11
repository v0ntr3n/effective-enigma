use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let _ = now_ts;
    match m {
        "timeLimitRecharge.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "time_limit_recharge");
            let get_info = nested_ref(st, "get_info");
            let recv_info = nested_ref(st, "recieve_info");
            Value::map((1..=20u32).map(|id| {
                let k = id.to_string();
                let def_rech = u64::from(id == 1);
                let rn = obj_u64(get_info, &k, def_rech) as i32;
                let rcv = obj_u64(recv_info, &k, 0) as i32;
                (
                    k,
                    vmap!(
                        "recharge_num" => rn,
                        "recieve_num" => rcv,
                    ),
                )
            }))
        }),

        "juBaoPen.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "ju_bao_pen");
            let gold_num = obj_u64(st, "gold_num", p.gold_recharge_accum_all / 10);
            vmap!(
                "gold_num" => u64_to_amf3(gold_num),
                "va_time" => nested_amf_ref(st, "va_time"),
                "va_reward" => nested_amf_ref(st, "va_reward"),
            )
        }),

        "activityRechargeCustomize.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_recharge_customize");
            vmap!(
                "get_info" => nested_amf_ref(st, "get_info"),
                "num_info" => nested_amf_ref(st, "num_info"),
                "reward_info" => nested_amf_ref(st, "reward_info"),
            )
        }),

        "activitySixYearFund.getInfo" | "activityAnniversary6Fund.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "six_year_fund");
            vmap!(
                "recharge" => nested_amf_ref(st, "recharge"),
                "rewardRecInfo" => nested_amf_ref(st, "rewardRecInfo"),
                "recAllBuyReward" => obj_bool(st, "recAllBuyReward", false),
            )
        }),

        "activityFestivalReturn.getInfo" => ctx.read_profile(|p| {
            let rot = nested_ref(sub_obj_ref(p, "rotating_event_state"), "activityFestivalReturn");
            let mut days: Vec<i32> = rot
                .keys()
                .filter_map(|k| k.rsplit('_').next().and_then(|s| s.parse::<i32>().ok()))
                .collect();
            days.sort_unstable();
            days.dedup();
            let va_rec = Value::dense_array(days.into_iter().map(Value::Int).collect());
            vmap!(
                "ret" => "ok",
                "login_num" => 7,
                "va_receive" => va_rec,
                "claimed" => nested_amf_ref(sub_obj_ref(p, "rotating_event_state"), "activityFestivalReturn"),
            )
        }),

        "activitySevenStar.getInfo" => ctx.read_profile(|p| {
            let rot = nested_ref(sub_obj_ref(p, "rotating_event_state"), "activitySevenStar");
            let is_rec = !rot.is_empty();
            let reward_ids = Value::map((1..=7u32).map(|i| (i.to_string(), Value::Int(1))));
            vmap!(
                "ret" => "ok",
                "is_rec" => is_rec,
                "claimed" => nested_amf_ref(sub_obj_ref(p, "rotating_event_state"), "activitySevenStar"),
                "crossInfo" => vmap!("arrRewardId" => reward_ids, "sizeId" => 1),
            )
        }),

        "activitySignInJoy.getInfo" => ctx.read_profile(|p| {
            let rot = nested_ref(sub_obj_ref(p, "rotating_event_state"), "activitySignInJoy");
            let mut sign_entries: BTreeMap<String, Value> = BTreeMap::new();
            let mut add_up = 0i32;
            for k in rot.keys() {
                if let Some(day_s) = k.rsplit('_').next().filter(|s| s.parse::<u32>().is_ok()) {
                    let is_addup = k.contains("addUpSign");
                    if is_addup { add_up += 1; }
                    sign_entries.insert(
                        day_s.to_owned(),
                        vmap!("isSign" => !is_addup, "isAddUpSign" => is_addup),
                    );
                }
            }
            vmap!(
                "ret" => "ok",
                "level" => p.level as i32,
                "add_up_sign_num" => add_up.max(sign_entries.len() as i32),
                "va_sign_info" => if sign_entries.is_empty() { Value::empty_array() } else { Value::map(sign_entries) },
            )
        }),

        "activityAnniversary6SignIn.getInfo" => ctx.read_profile(|p| {
            let rot = nested_ref(sub_obj_ref(p, "rotating_event_state"), "activityAnniversary6SignIn");
            let mut claimed_days: Vec<i32> = rot
                .keys()
                .filter_map(|k| k.rsplit('_').next().and_then(|s| s.parse::<i32>().ok()))
                .collect();
            claimed_days.sort_unstable();
            claimed_days.dedup();
            let sign_arr: Vec<Value> = (1..=7i32)
                .map(|day| {
                    let prog = if claimed_days.contains(&day) { 3 } else { 2 };
                    vmap!("idx" => day, "progress" => prog)
                })
                .collect();
            vmap!(
                "ret" => "ok",
                "sign" => Value::dense_array(sign_arr),
                "supplement" => 0,
                "claimed" => nested_amf_ref(sub_obj_ref(p, "rotating_event_state"), "activityAnniversary6SignIn"),
            )
        }),

        "activitytask.getInfo" => ctx.read_profile(|p| {
            let rot = nested_ref(sub_obj_ref(p, "rotating_event_state"), "activitytask");
            let mut by_type: BTreeMap<i32, Vec<Value>> = BTreeMap::new();
            for k in rot.keys() {
                let parts: Vec<&str> = k.split('_').collect();
                if parts.len() >= 3 {
                    if let (Ok(t), Ok(id)) = (parts[parts.len() - 2].parse::<i32>(), parts[parts.len() - 1].parse::<i32>()) {
                        by_type.entry(t).or_default().push(vmap!("id" => id, "is_reward" => 1));
                    }
                }
            }
            let out: Vec<Value> = by_type
                .into_iter()
                .map(|(t, recs)| vmap!("type" => t, "num" => 1, "reward_record" => Value::dense_array(recs)))
                .collect();
            Value::dense_array(out)
        }),

        "activityBusinessman.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_businessman");
            let mut out = vec![
                ("all_num".to_owned(), Value::Int(obj_u64(st, "all_num", 0) as i32)),
                ("recharge_id".to_owned(), Value::Int(obj_u64(st, "recharge_id", 0) as i32)),
                ("recharge_num".to_owned(), Value::Int(obj_u64(st, "recharge_num", 0) as i32)),
                ("schedule_full_time".to_owned(), u64_to_amf3(obj_u64(st, "schedule_full_time", 0))),
                ("va_all".to_owned(), nested_amf_ref(st, "va_all")),
            ];
            let mut va_disc = Vec::with_capacity(12);
            for i in 1..=12u32 {
                let dk = format!("discount_num_{i}");
                let v = obj_u64(st, &dk, 0) as i32;
                out.push((dk, Value::Int(v)));
                va_disc.push((i.to_string(), Value::Int(v)));
            }
            out.push(("va_discount_info".to_owned(), Value::map(va_disc)));
            Value::map(out)
        }),

        "activityRechargeRebate.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_day_rebate");
            let rec_days = nested_ref(st, "received_days");
            let rech_sum = obj_u64(st, "recharge_gold_sum", p.gold_recharge_accum_all);
            let raffle_left = obj_u64(st, "raffle", 3) as i32;
            let gift = i32::from(obj_u64(st, "gift", 0) > 0);
            let mut achieved_days = 0u32;
            let mut va_reward = Vec::with_capacity(6);
            for day in 1..=6u32 {
                let dk = day.to_string();
                let rec = i32::from(obj_u64(rec_days, &dk, 0) > 0);
                let ach = i32::from(rec > 0 || (day == 1 && rech_sum > 0));
                if ach > 0 {
                    achieved_days += 1;
                }
                let day_sum = if day == 1 { rech_sum } else { 0 };
                va_reward.push((
                    dk,
                    vmap!(
                        "achieved" => ach,
                        "received" => rec,
                        "recharge_gold_sum" => u64_to_amf3(day_sum),
                    ),
                ));
            }
            let reached = i32::from(obj_u64(st, "reached", 0) > 0 || achieved_days >= 5);
            vmap!(
                "gift" => gift,
                "reached" => reached,
                "raffle" => raffle_left,
                "va_reward" => Value::map(va_reward),
            )
        }),

        "activityFestivalCeremony.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_festival_ceremony");
            let score_num = obj_u64(st, "score_num", 0);
            let rech_num = obj_u64(st, "recharge_num", p.gold_recharge_accum_all);
            let dt_time = obj_u64(st, "dt_score_time", 0);
            vmap!(
                "score_num" => u64_to_amf3(score_num),
                "recharge_num" => u64_to_amf3(rech_num),
                "dt_score_time" => u64_to_amf3(dt_time),
                "va_score" => nested_amf_ref(st, "va_score"),
                "va_recharge" => nested_amf_ref(st, "va_recharge"),
            )
        }),

        "activitySaveGoldExchange.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_save_gold_exchange");
            let gold_num = obj_u64(st, "gold_num", p.gold_recharge_accum_all / 10);
            let score = obj_u64(st, "score", 0);
            let ticket = obj_u64(st, "ticket", 0);
            vmap!(
                "gold_num" => u64_to_amf3(gold_num),
                "score" => u64_to_amf3(score),
                "ticket" => u64_to_amf3(ticket),
                "va_data" => vmap!(
                    "task" => nested_amf_ref(st, "task"),
                    "goods" => nested_amf_ref(st, "goods"),
                    "reward" => nested_amf_ref(st, "reward"),
                ),
            )
        }),

        "activityAnniversary6Shop.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_six_year_shop");
            vmap!("buyInfo" => nested_amf_ref(st, "buyInfo"))
        }),
        _ => None,
    }
}
