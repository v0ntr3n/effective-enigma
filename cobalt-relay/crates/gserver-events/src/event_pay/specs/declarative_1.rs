use super::*;

pub(super) fn try_handle(ctx: &mut RpcCtx<'_>, m: &str) -> RpcResult {
    let now_ts = ctx.now_ts;
    let _ = now_ts;
    match m {
        "discount.getInfo" | "mergeDiscount.getInfo" => {
            let today = gserver_player::utc7_day_index(now_ts);
            ctx.read_profile(|p| {
                let saved_day = p
                    .event_state
                    .get("festival_discount_day")
                    .and_then(PlayerJson::as_u64)
                    .unwrap_or(u64::MAX);
                if saved_day == today {
                    json_map_to_amf(sub_obj_ref(p, "festival_discount"))
                } else {
                    Value::empty_array()
                }
            })
        }

        "activityDoubleGift.getInfo" => ctx.read_profile(build_double_gift_info_value),

        "opencarnival.getOpenAchieve" => {
            ctx.read_profile(|p| build_open_carnival_achieve_value(p, "open_carnival_1", 1))
        }

        "opencarnivaltwo.getOpenAchieve" => {
            ctx.read_profile(|p| build_open_carnival_achieve_value(p, "open_carnival_2", 2))
        }

        "opencarnivalthree.getOpenAchieve" => {
            ctx.read_profile(|p| build_open_carnival_achieve_value(p, "open_carnival_3", 3))
        }

        "festivalActivity.getInfo" => ctx.read_profile(build_festival_activity_info_value),

        "activityAnniversary6Boss.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_anniv6_boss");
            vmap!(
                "defeat_num" => obj_u64(st, "defeat_num", 0) as i32,
                "buy_num" => obj_u64(st, "buy_num", 0) as i32,
                "va_copy" => vmap!(
                    "va_cur_hp" => vmap!("1" => 1_000_000),
                    "va_max_hp" => vmap!("1" => 1_000_000),
                    "va_player_extra" => Value::empty_array(),
                ),
            )
        }),

        "activityDream.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_dream");
            vmap!(
                "curReward" => obj_u64(st, "curReward", 1).max(1) as i32,
                "curStatus" => obj_u64(st, "curStatus", 0) as i32,
            )
        }),

        "activityHunShiXiLianAct.getInfo" => {
            ctx.read_profile(|p| build_xilian_act_info_value(p, "act_hunshi_xilian"))
        }

        "activityCounsellorXiLian.getInfo" | "activityCounsellorXiLian.getTaskAndAchList" => {
            ctx.read_profile(|p| build_xilian_act_info_value(p, "act_counsellor_xilian"))
        }

        "activityHunShiXiLianAct.getRankList" | "activityCounsellorXiLian.getRankList" => {
            ctx.read_profile(|_p| {
                vmap!(
                    "my_rank" => 1,
                    "my_score" => 0,
                    "rank_list" => Value::empty_array(),
                    "soul_power_list" => Value::empty_array(),
                    "strategy_rank_list" => Value::empty_array(),
                )
            })
        }

        "activityRechargeGiftDraw.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_recharge_gift_draw");
            let saved_gifts = nested_ref(st, "gift_list");
            let saved_status = nested_ref(st, "reward_status");
            let gift_list = Value::map((1..=30u32).map(|i| {
                let k = i.to_string();
                let v = obj_u64(saved_gifts, &k, 1).max(1) as i32;
                (k, Value::Int(v))
            }));
            let reward_status = Value::map((1..=30u32).map(|i| {
                let k = i.to_string();
                let v = obj_u64(saved_status, &k, 1).max(1) as i32;
                (k, Value::Int(v))
            }));
            let saved_digits = nested_ref(st, "digit");
            let digit_map = Value::map((1..=30u32).map(|i| {
                let k = i.to_string();
                let d_str = saved_digits
                    .get(&k)
                    .and_then(PlayerJson::as_str)
                    .map(ToOwned::to_owned)
                    .unwrap_or_else(|| format!("{:04}", 1000 + i));
                (k, Value::String(d_str))
            }));
            let reward_list = Value::map((1..=30u32).map(|i| (i.to_string(), Value::empty_array())));
            vmap!(
                "daily_box" => obj_u64(st, "daily_box", 1).max(1) as i32,
                "server_list" => vmap!(p.server_id.to_string() => format!("S161.Võ Xương ({})", p.group_id)),
                "gift_list" => gift_list,
                "digit" => digit_map,
                "reward_status" => reward_status,
                "reward_list" => reward_list,
            )
        }),

        "activityActiveCelebration.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_active_celebration");
            let free_saved = nested_ref(st, "freeReward");
            let rech_saved = nested_ref(st, "rechargeReward");
            let free_rw = Value::map((1..=35u32).map(|i| {
                let k = i.to_string();
                let v = obj_u64(free_saved, &k, 0) as i32;
                (k, Value::Int(v))
            }));
            let rech_rw = Value::map((1..=35u32).map(|i| {
                let k = i.to_string();
                let v = obj_u64(rech_saved, &k, 0) as i32;
                (k, Value::Int(v))
            }));
            vmap!(
                "recharge" => obj_u64(st, "recharge", 0) as i32,
                "activePoint" => obj_u64(st, "activePoint", 0) as i32,
                "freeReward" => free_rw,
                "rechargeReward" => rech_rw,
            )
        }),

        "activityTopAnimalRecharge.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_top_animal_recharge");
            let saved = nested_ref(st, "recharge");
            let rech_map = Value::map((1..=30u32).map(|i| {
                let k = i.to_string();
                let v = obj_u64(saved, &k, 0) as i32;
                (k, Value::Int(v))
            }));
            vmap!("ret" => "ok", "recharge" => rech_map)
        }),

        "activityRechargeDouble.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_recharge_double");
            let rec = nested_ref(st, "received");
            let rmb = p.gold_recharge_accum_all / 10;
            let mut out: BTreeMap<String, Value> = BTreeMap::new();
            for tier in [6u64, 30, 60, 98, 198, 328, 648] {
                let k = tier.to_string();
                let state = if obj_u64(rec, &k, 0) > 0 {
                    2
                } else if rmb >= tier {
                    1
                } else {
                    0
                };
                out.insert(k, Value::Int(state));
            }
            for (k, v) in rec {
                if v.as_u64().unwrap_or(0) > 0 {
                    out.insert(k.clone(), Value::Int(2));
                }
            }
            Value::map(out)
        }),

        "activityRechargeGift.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_recharge_gift");
            let rec = nested_ref(st, "received");
            let gold = p.gold_recharge_accum_all;
            Value::map((1..=7u32).map(|day| {
                let dk = day.to_string();
                let is_make = obj_u64(rec, &dk, 0) > 0;
                (
                    dk,
                    vmap!(
                        "recharge_gold" => u64_to_amf3(gold),
                        "isMake" => is_make,
                    ),
                )
            }))
        }),

        "activityHeroGift.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_hero_gift");
            let today = gserver_player::utc7_day_index(now_ts);
            let mut ids: Vec<i32> = if obj_u64(st, "day_bucket", u64::MAX) == today {
                nested_ref(st, "gottenReward")
                    .iter()
                    .filter(|(_, v)| v.as_u64().unwrap_or(0) > 0 || v.as_bool().unwrap_or(false))
                    .filter_map(|(k, _)| k.parse::<i32>().ok())
                    .collect()
            } else {
                Vec::new()
            };
            ids.sort_unstable();
            vmap!("gottenReward" => Value::dense_array(ids.into_iter().map(Value::Int).collect()))
        }),

        "activityPowerWheel.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_power_wheel");
            let same_day = obj_u64(st, "day_bucket", u64::MAX) == gserver_player::utc7_day_index(now_ts);
            let (int_today, va_box) = if same_day {
                (obj_u64(st, "integral_today", 0) as i32, nested_amf_ref(st, "va_box"))
            } else {
                (0, Value::empty_array())
            };
            let free = nested_ref(st, "va_free_num");
            let num = nested_ref(st, "va_num");
            vmap!(
                "integral_total" => obj_u64(st, "integral_total", 0) as i32,
                "integral_today" => int_today,
                "va_box" => va_box,
                "va_free_num" => vmap!("1" => obj_u64(free, "1", 1) as i32, "2" => obj_u64(free, "2", 1) as i32),
                "va_num" => vmap!("1" => obj_u64(num, "1", 0) as i32, "2" => obj_u64(num, "2", 0) as i32),
            )
        }),

        "levelRecharge.getInfo" => ctx.read_profile(|p| {
            let claimed = sub_obj_ref(p, "level_recharge");
            let mut rows = Vec::new();
            for lv in [10u32, 20, 30, 40, 50, 60, 70, 80] {
                if p.level >= lv && obj_u64(claimed, &lv.to_string(), 0) == 0 {
                    rows.push(vmap!(
                        "level" => lv as i32,
                        "upgrade_time" => u64_to_amf3(p.create_time.max(1)),
                        "stat" => i32::from(p.gold_recharge_accum_all > 0),
                    ));
                }
            }
            Value::dense_array(rows)
        }),

        "activityDailyFundDraw.getChargeInfo" => {
            ctx.read_profile(|p| nested_amf_ref(sub_obj_ref(p, "act_daily_fund_draw"), "charge_buy_list"))
        }

        "growUp.getInfo" => ctx.read_profile(|p| json_u32_array_to_amf(sub_obj_ref(p, "grow_up").get("claimed"))),

        "firstGift.getRechargeGold" => ctx.read_profile(|p| u64_to_amf3(p.gold_recharge_accum_all)),

        "growth.getInfo" => ctx.read_profile(|p| {
            let gr = sub_obj_ref(p, "growth_fund");
            let is_buy = obj_u64(gr, "is_buy", 0) as i32;
            vmap!("userNum" => 500 + is_buy, "is_buy" => is_buy, "va_gold" => nested_amf_ref(gr, "va_gold"), "va_benefit" => nested_amf_ref(gr, "va_benefit"))
        }),

        "growth.getNum" => ctx.read_profile(|p| Value::Int(500 + obj_u64(sub_obj_ref(p, "growth_fund"), "is_buy", 0) as i32)),

        "firstWeek.getInfo" => ctx.read_profile(|p| {
            let fw = sub_obj_ref(p, "first_week");
            let def_open = if p.gold_recharge_accum_all >= 2_000 { p.create_time.max(1) } else { 0 };
            let open_ts = obj_u64(fw, "open_time", def_open);
            let va_rw = nested_ref(fw, "va_reward");
            let rec_map = nested_amf_ref(fw, "va_reward");
            let all_7_claimed = (1..=7u32).all(|d| obj_u64(va_rw, &d.to_string(), 0) > 0);
            let reward_ts = if all_7_claimed {
                obj_u64(fw, "reward_time", 0)
            } else {
                0
            };
            vmap!(
                "create_time" => u64_to_amf3(p.create_time.max(1)),
                "open_time" => u64_to_amf3(open_ts),
                "va_reward" => rec_map.clone(),
                "va_rec_info" => vmap!(
                    "1" => vmap!(
                        "rechargeTime" => u64_to_amf3(open_ts),
                        "rec" => rec_map,
                        "rewardTime" => u64_to_amf3(reward_ts),
                    ),
                ),
            )
        }),

        "crossGuildWar.getBaseInfo" => {
            let prev = ctx.store.is_tm_scope();
            let has_tm = ctx.store.get_main_player(ctx.uid).is_some_and(|mp| mp.tm_profile.is_some());
            if ctx.is_tm && has_tm {
                ctx.store.set_tm_scope(true);
            } else if !ctx.is_tm {
                ctx.store.set_tm_scope(false);
            }
            let out = ctx.read_profile(|p| {
                let buy_info = json_map_to_amf(sub_obj_ref(p, "super_map_direct"));
                vmap!(
                    "status" => 1,
                    "stage" => 1,
                    "buy_item_num" => buy_info.clone(),
                    "itemBuyNum" => buy_info.clone(),
                    "buy_info" => buy_info,
                    "guild_gift" => Value::empty_array(),
                )
            });
            ctx.store.set_tm_scope(prev);
            out
        }

        "crossServerRobGrain.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "cross_rob_grain");
            let r1 = obj_u64(st, "recharge_1", 0) as i32;
            vmap!(
                "cross_guild_uid" => 0,
                "cross_guild_position" => 0,
                "new_cart_quality" => vmap!("1" => 1, "2" => 1, "3" => 1),
                "self_cart" => Value::empty_array(),
                "group_cart" => Value::empty_array(),
                "fast_cart" => Value::empty_array(),
                "last_refresh_time" => 0,
                "last_rob_time" => 0,
                "recharge_info" => vmap!("1" => r1),
                "self_refresh_num" => 0,
                "multiple_refresh_num" => 0,
                "refresh" => 0,
                "self_trans_num" => 0,
                "group_trans_num" => 0,
                "fast_self_trans_num" => obj_u64(st, "fast_self_trans_num", 0) as i32,
                "fast_group_trans_num" => 0,
                "goon_num" => 0,
                "passenger_num" => 0,
                "loot_num" => 0,
                "help_loot_num" => 0,
                "treasure_group_trans_num" => 0,
                "treasure_passenger_num" => 0,
                "treasure_cart" => Value::empty_array(),
                "passenger_treasure_cart" => Value::empty_array(),
                "card_end_time" => u64_to_amf3(obj_u64(st, "card_end_time", 0)),
                "card_daily_reward" => obj_u64(st, "card_daily_day_bucket", 0) == gserver_player::utc7_day_index(now_ts),
            )
        }),

        "activityForwardPurchase.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_forward_purchase");
            let start_ts = obj_u64(st, "system_start_time", now_ts.saturating_sub(3_600));
            vmap!(
                "ret" => "ok",
                "system_start_time" => u64_to_amf3(start_ts),
                "va_buy" => nested_amf_ref(st, "va_buy"),
                "voucher" => nested_amf_ref(st, "voucher"),
            )
        }),

        "activityTimeLimitGift.getInfo" => {
            let (open_ts, over_ts) = ctx
                .gameplay
                .events_db
                .event_window("activity_time_limit_recharge", now_ts)
                .unwrap_or((now_ts.saturating_sub(3_600), now_ts.saturating_add(3 * 86_400)));
            ctx.read_profile(|p| {
                let st = sub_obj_ref(p, "act_time_limit_gift");
                let slots_saved = nested_ref(st, "slots");
                let mut items = Vec::with_capacity(6);
                for cfg_idx in 1..=2u32 {
                    for rech_idx in 1..=3u32 {
                        let sk = format!("{cfg_idx}_{rech_idx}");
                        let slot = nested_ref(slots_saved, &sk);
                        items.push(vmap!(
                            "cfg_index" => cfg_idx as i32,
                            "recharge_index" => rech_idx as i32,
                            "open_time" => u64_to_amf3(obj_u64(slot, "open_time", open_ts)),
                            "over_time" => u64_to_amf3(obj_u64(slot, "over_time", over_ts)),
                            "recharge_time" => u64_to_amf3(obj_u64(slot, "recharge_time", 0)),
                            "recv_time" => u64_to_amf3(obj_u64(slot, "recv_time", 0)),
                            "recv_over_time" => u64_to_amf3(obj_u64(slot, "recv_over_time", 0)),
                        ));
                    }
                }
                Value::dense_array(items)
            })
        }

        "activityFestivalFireworks.getInfo" => {
            let (st_ts, et_ts) = ctx
                .gameplay
                .events_db
                .event_window("activity_festival_fireworks", now_ts)
                .unwrap_or((now_ts.saturating_sub(86_400), now_ts.saturating_add(5 * 86_400)));
            ctx.read_profile(|p| {
                let st = sub_obj_ref(p, "act_festival_fireworks");
                vmap!(
                    "va_firework_exchange" => nested_amf_ref(st, "exchange"),
                    "va_unrecv" => nested_amf_ref(st, "unrecv"),
                    "va_firework_set" => nested_amf_ref(st, "set_log"),
                    "recv_times" => obj_u64(st, "recv_times", 0) as i32,
                    "start_time" => u64_to_amf3(st_ts),
                    "end_time" => u64_to_amf3(et_ts),
                )
            })
        }

        "activityAllServerGift.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "act_all_server_gift");
            let saved_buy = nested_ref(st, "buy");
            let saved_all = nested_ref(st, "all_buy_num");
            let saved_free = nested_ref(st, "free");
            let saved_task = nested_ref(st, "task");
            let buy_map = Value::map((1..=7u32).map(|d| {
                let k = d.to_string();
                (k.clone(), Value::Int(obj_u64(saved_buy, &k, 0) as i32))
            }));
            let free_map = Value::map((1..=7u32).map(|d| {
                let k = d.to_string();
                (k.clone(), Value::Int(obj_u64(saved_free, &k, 0) as i32))
            }));
            let task_map = Value::map((1..=7u32).map(|d| {
                let dk = d.to_string();
                let dsub = nested_ref(saved_task, &dk);
                let inner = Value::map((1..=10u32).map(|tid| {
                    let tk = tid.to_string();
                    (tk.clone(), Value::Int(obj_u64(dsub, &tk, 0) as i32))
                }));
                (dk, inner)
            }));
            let all_map = Value::map((1..=7u32).map(|d| {
                let k = d.to_string();
                (k.clone(), Value::Int(obj_u64(saved_all, &k, 10) as i32))
            }));
            let abr = obj_bool(st, "all_buy_reward", false)
                || !nested_ref(st, "all_buy_reward").is_empty();
            let ablr = obj_bool(st, "all_buy_limit_reward", false)
                || !nested_ref(st, "all_buy_limit_reward").is_empty();
            vmap!(
                "free" => free_map,
                "all_buy_reward" => abr,
                "all_buy_limit_reward" => ablr,
                "buy" => buy_map,
                "task" => task_map,
                "all_buy_num" => all_map,
            )
        }),

        "halidomCollection.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "halidom_idle");
            let card_end = obj_u64(st, "card_end_time", 0).max(obj_u64(st, "card_expire_time", 0));
            vmap!(
                "halidom_list" => nested_amf_ref(st, "halidom_list"),
                "fast_recv" => obj_u64(st, "fast_recv", 1) as i32,
                "card_end_time" => u64_to_amf3(card_end),
                "card_daily_reward" => obj_u64(st, "card_daily_day_bucket", u64::MAX) == gserver_player::utc7_day_index(now_ts),
                "last_recv_time" => u64_to_amf3(obj_u64(st, "last_recv_time", now_ts.saturating_sub(3_600))),
                "cur_reward" => Value::empty_array(),
                "last_calcu_time" => u64_to_amf3(obj_u64(st, "last_calcu_time", now_ts)),
            )
        }),

        "CGClanBattle.getBaseInfo" | "CGClanBattle.getInfo" => ctx.read_profile(|p| {
            let st = sub_obj_ref(p, "cg_clan_battle");
            let eff_gid = if p.guild_id > 0 { p.guild_id } else { 10_001 };
            let same_day =
                obj_u64(st, "score_day_bucket", u64::MAX) == gserver_player::utc7_day_index(now_ts);
            let score_rw = if same_day {
                nested_amf_ref(st, "scoreReward")
            } else {
                Value::empty_array()
            };
            let self_score = if same_day {
                obj_u64(st, "self_score", 100) as i32
            } else {
                0
            };
            vmap!(
                "crossGuildId" => eff_gid as i32,
                "guildServerId" => p.server_id as i32,
                "guildName" => format!("Kestrel_{eff_gid}"),
                "guildIcon" => 1,
                "matchServerId" => p.server_id as i32,
                "matchName" => "RivalClan",
                "matchGuildId" => (eff_gid + 1) as i32,
                "matchIcon" => 2,
                "selfScoreTheme" => self_score,
                "allThemeScore" => nested_amf_ref(st, "allThemeScore"),
                "scoreReward" => score_rw,
                "rechargeInfo" => nested_amf_ref(st, "rechargeInfo"),
                "mvpInfo" => Value::empty_array(),
                "achiInfo" => nested_amf_ref(st, "achiInfo"),
            )
        }),

        "onlineFestival.getInfo" | "onlineFestivalReset.getInfo" => {
            let key = if m.starts_with("onlineFestivalReset") { "online_festival_reset" } else { "online_festival" };
            ctx.read_profile(|p| {
                let recv_arr: Vec<Value> = nested_ref(sub_obj_ref(p, key), "received")
                    .iter()
                    .filter_map(|(k, v)| (v.as_bool() == Some(true)).then(|| k.parse::<i32>().ok().map(Value::Int)).flatten())
                    .collect();
                vmap!("online_time" => p.online_accum_time, "received" => Value::dense_array(recv_arr))
            })
        }

        "activityDailyRecharge2.getInfo" => ctx.read_profile(|p| {
            let m2 = sub_obj_ref(p, "daily_recharge2");
            let buy_info = if obj_u64(m2, "day_bucket", u64::MAX) == gserver_player::utc7_day_index(now_ts) {
                nested_amf_ref(m2, "buy_info")
            } else {
                Value::empty_array()
            };
            vmap!("buyInfo" => buy_info)
        }),

        "vipBenefit.getBenefitInfo" => ctx.read_profile(|p| {
            let vb = sub_obj_ref(p, "vip_benefit");
            let cur_day = gserver_player::utc7_day_index(now_ts);
            let cur_week = gserver_player::utc7_week_index(now_ts);
            let daily = if obj_u64(vb, "day_bucket", u64::MAX) == cur_day {
                json_u32_array_to_amf(vb.get("daily"))
            } else {
                Value::empty_array()
            };
            let weekly = if obj_u64(vb, "week_bucket", u64::MAX) == cur_week {
                json_u32_array_to_amf(vb.get("weekly"))
            } else {
                Value::empty_array()
            };
            let week_buy = if obj_u64(vb, "week_gift_bucket", u64::MAX) == cur_week {
                nested_amf_ref(vb, "week_gift_buy")
            } else {
                Value::empty_array()
            };
            vmap!(
                "daily" => daily,
                "weekly" => weekly,
                "weekGift" => vmap!("time" => now_ts, "buyInfo" => week_buy),
            )
        }),

        "dailyDiscount.getInfo" => ctx.read_profile(|p| NormalizedDailyState::load(p, now_ts).to_get_info_value()),

        "activityQuarter.getInfo" => ctx.read_profile(|p| build_quarter_info_value(p, now_ts)),

        "sign.getInfo" | "sign.getSignInfo" | "sign.getNormalInfo" => ctx.read_profile(|p| build_sign_info_value(p, now_ts)),

        "monthCard.getInfo" => ctx.read_profile(|p| build_month_card_info_value(p, now_ts)),

        "consume.getInfo" => ctx.read_profile(build_consume_info_value),

        "recharge.getInfo" | "activityRecharge2.getInfo" => ctx.read_profile(build_accum_recharge_value),

        "activityRechargeReward.getInfo" | "activityRechargeReward2.getInfo" | "activityRechargeRewardNew.getInfo" | "activitySingleRecharge.getInfo" => {
            ctx.read_profile(build_single_recharge_value)
        }

        "activityActiveTaskShop.getShopInfo" | "activityActiveTaskShop.getInfo" => ctx.read_profile(build_active_task_shop_shop_info),

        "activity8Years.getInfo" => ctx.read_profile(|p| build_eight_years_info(p, now_ts)),

        "allActivity.getActivityInfo" => ctx.read_profile(|p| {
            vmap!(
                "activity_groupon" => Value::empty_array(),
                "activity_login_reward" => eval_field_map(p, sub_obj_ref(p, "login_reward"), now_ts, LOGIN_REWARD_FIELDS),
                "activity_recharge" => build_accum_recharge_value(p),
                "activity_recharge_reward" => build_single_recharge_value(p),
                "activity_consume" => build_consume_info_value(p),
                "activity_month_fund" => eval_field_map(p, sub_obj_ref(p, "month_fund"), now_ts, MONTH_FUND_FIELDS),
                "activity_week_fund" => eval_field_map(p, sub_obj_ref(p, "week_fund"), now_ts, WEEK_FUND_FIELDS),
                "raffle_arm" => vmap!(
                    "point" => 0,
                    "free_num" => 1,
                    "lucky_num" => 0,
                    "va_reward" => Value::empty_array(),
                ),
            )
        }),
        _ => None,
    }
}
