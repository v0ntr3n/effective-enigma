//! `destiny.getDestinyInfo` & `newDestiny.getDestinyInfo` with retroactive copy
//! `first_pass_reward` (`star_fragment` items `12001..=12204`) backfill persisted to
//! realm-scoped `PlayerProfile::copy_progress`.

use gserver_gameplay::state_sync::{dto_to_player_json, player_json_to_dto};
use gserver_player::BagDelta;

use super::*;
use crate::rpc_ctx::build_bag_delta_env;

pub(super) fn try_handle(env: &mut WorldRpcEnv<'_>) -> Option<WorldRpcOutput> {
    if !matches!(
        env.norm_world_method,
        "destiny.getDestinyInfo" | "newDestiny.getDestinyInfo"
    ) {
        return None;
    }
    let req = env.req;
    let uid = env.uid;
    let now_ts = env.now_ts;
    let now_i64 = env.now_i64;
    let eff_tm = env.is_tm_realm || env.norm_world_method == "newDestiny.getDestinyInfo";

    let (cur_destiny, mut saved_copy_progress, has_tm_profile, has_stale_gp_copy) =
        match env.store.get_player(uid) {
            Some(p) => (
                p.destiny,
                p.copy_progress.clone(),
                p.tm_profile.is_some(),
                p.raffle_state.contains_key("gp_copy"),
            ),
            None => return Some(err_reply(req, env.missing_player_err, now_i64)),
        };

    if env.gameplay.copy.cleared_stage_ids(uid, eff_tm).is_empty()
        && !saved_copy_progress.is_empty()
    {
        if eff_tm {
            let mut tm_only = BTreeMap::new();
            if let Some(tm_v) = saved_copy_progress.remove("tm") {
                tm_only.insert("tm".to_owned(), tm_v);
            }
            if !tm_only.is_empty() {
                let cp_dto = player_json_to_dto(&PlayerJson::Object(tm_only));
                env.gameplay.copy.import_player_progress(uid, &cp_dto);
            }
        } else {
            if has_tm_profile {
                saved_copy_progress.remove("tm");
            }
            if !saved_copy_progress.is_empty() {
                let cp_dto = player_json_to_dto(&PlayerJson::Object(saved_copy_progress));
                env.gameplay.copy.import_player_progress(uid, &cp_dto);
            }
        }
    }

    let (drained, any_marked) =
        env.gameplay
            .copy
            .drain_unclaimed_first_pass_rewards(uid, eff_tm, cur_destiny);

    let mut backfilled_delta = BagDelta::new();
    let mut granted_currency = false;
    if any_marked || !drained.is_empty() || has_stale_gp_copy {
        let updated_copy_json = dto_to_player_json(&env.gameplay.copy.export_player_progress(uid));
        let _ = env.store.mutate_player(uid, now_ts, |p| {
            for triple in &drained {
                if triple.rtype == 4 && triple.id > 0 && triple.qty > 0 {
                    let want = triple.qty.min(u64::from(u32::MAX));
                    let owned = p.inventory.count_by_template(triple.id);
                    if owned < want {
                        let (_, d) =
                            p.add_item_with_delta(triple.id, (want - owned) as u32, now_ts)?;
                        backfilled_delta.merge(d);
                    }
                } else if let Some(ct) = CurrencyType::from_price_type(triple.rtype) {
                    p.grant_currency(ct, triple.qty, now_ts);
                    granted_currency = true;
                }
            }
            if any_marked {
                if let PlayerJson::Object(mut cp_map) = updated_copy_json.clone() {
                    if eff_tm {
                        let mut tm_only = BTreeMap::new();
                        if let Some(tm_v) = cp_map.remove("tm") {
                            tm_only.insert("tm".to_owned(), tm_v);
                        }
                        p.copy_progress = tm_only;
                    } else {
                        if p.tm_profile.is_some() {
                            cp_map.remove("tm");
                        }
                        p.copy_progress = cp_map;
                    }
                }
            }
            p.raffle_state.remove("gp_copy");
            Ok(())
        });
    }

    let assoc = if cur_destiny > 0 {
        vec![("1".into(), Value::Int(cur_destiny))]
    } else {
        Vec::new()
    };
    let mut reply = ok_reply(
        req,
        env.session_token,
        Value::Array {
            dense: Vec::new(),
            assoc,
        },
        now_i64,
    );
    if let Some(bag_env) = build_bag_delta_env(&backfilled_delta, eff_tm, now_i64) {
        reply.caller_envelopes.push(bag_env);
    }
    if granted_currency {
        if let Some(p) = env.store.get_player(uid) {
            reply
                .caller_envelopes
                .push(crate::build_user_update_env(p, eff_tm, now_i64));
        }
    }
    Some(reply)
}
