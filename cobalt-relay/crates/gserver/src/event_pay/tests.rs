//! Unit tests for `event_pay` O(1) static lookup tables and `specs.rs` O(1) hash indices.

use super::helpers::{
    lookup_act_daily_row, lookup_act_daily_shop_row, lookup_active_task_shop_ware,
    lookup_dianquan_row, lookup_eight_years_charge, lookup_week_gift_row, ACTIVE_TASK_SHOP_WARES,
    ACT_DAILY_ROWS, ACT_DAILY_SHOP_ROWS, ACT_WEEK_GIFT_ROWS, DIANQUAN_ROWS, EIGHT_YEARS_CHARGES,
};
use super::specs::{
    lookup_bucket_claim_spec, lookup_event_info_spec, BUCKET_CLAIM_INDEX, BUCKET_CLAIM_SPECS,
    EVENT_INFO_INDEX, EVENT_INFO_SPECS,
};

#[test]
fn static_1_based_tables_match_o1_index_helpers() {
    assert!(lookup_act_daily_row(0).is_none());
    for (idx, row) in ACT_DAILY_ROWS.iter().enumerate() {
        let id = (idx + 1) as u32;
        assert_eq!(row.id, id);
        assert_eq!(lookup_act_daily_row(id).map(|r| r.id), Some(id));
    }
    assert!(lookup_act_daily_row(ACT_DAILY_ROWS.len() as u32 + 1).is_none());

    assert!(lookup_week_gift_row(0).is_none());
    for (idx, row) in ACT_WEEK_GIFT_ROWS.iter().enumerate() {
        let id = (idx + 1) as u32;
        assert_eq!(row.id, id);
        assert_eq!(lookup_week_gift_row(id).map(|r| r.id), Some(id));
    }
    assert!(lookup_week_gift_row(ACT_WEEK_GIFT_ROWS.len() as u32 + 1).is_none());

    assert!(lookup_act_daily_shop_row(0).is_none());
    for (idx, row) in ACT_DAILY_SHOP_ROWS.iter().enumerate() {
        let id = (idx + 1) as u32;
        assert_eq!(row.0, id);
        assert_eq!(lookup_act_daily_shop_row(id), Some(row));
    }
    assert!(lookup_act_daily_shop_row(ACT_DAILY_SHOP_ROWS.len() as u32 + 1).is_none());

    assert!(lookup_dianquan_row(0, 0).is_none());
    for (idx, row) in DIANQUAN_ROWS.iter().enumerate() {
        let id = (idx + 1) as u32;
        assert_eq!(row.0, id);
        assert_eq!(row.2, 2700 + id);
        assert_eq!(row.3, 2600 + id);
        assert_eq!(lookup_dianquan_row(id, 0), Some(row));
        assert_eq!(lookup_dianquan_row(0, 2700 + id), Some(row));
        assert_eq!(lookup_dianquan_row(0, 2600 + id), Some(row));
    }
    assert!(lookup_dianquan_row(DIANQUAN_ROWS.len() as u32 + 1, 9999).is_none());

    assert!(lookup_eight_years_charge(0).is_none());
    for (idx, row) in EIGHT_YEARS_CHARGES.iter().enumerate() {
        let id = (idx + 1) as u32;
        assert_eq!(row.0, id);
        assert_eq!(lookup_eight_years_charge(id), Some(row));
    }
    assert!(lookup_eight_years_charge(EIGHT_YEARS_CHARGES.len() as u32 + 1).is_none());

    assert!(lookup_active_task_shop_ware(0).is_none());
    for (idx, row) in ACTIVE_TASK_SHOP_WARES.iter().enumerate() {
        let id = (idx + 1) as u32;
        assert_eq!(row.0, id);
        assert_eq!(lookup_active_task_shop_ware(id), Some(row));
    }
    assert!(lookup_active_task_shop_ware(ACTIVE_TASK_SHOP_WARES.len() as u32 + 1).is_none());
}

#[test]
fn spec_hash_indices_match_original_spec_tables_100_percent() {
    let total_info_methods: usize = EVENT_INFO_SPECS.iter().map(|s| s.methods.len()).sum();
    assert_eq!(
        EVENT_INFO_INDEX.len(),
        total_info_methods,
        "every method across EVENT_INFO_SPECS must map uniquely in EVENT_INFO_INDEX"
    );
    for (expected_idx, spec) in EVENT_INFO_SPECS.iter().enumerate() {
        assert!(
            !spec.methods.is_empty(),
            "EventInfoSpec methods cannot be empty"
        );
        for &method in spec.methods {
            assert_eq!(EVENT_INFO_INDEX.get(method), Some(&expected_idx));
            let indexed = lookup_event_info_spec(method).expect("indexed EventInfoSpec");
            let linear = EVENT_INFO_SPECS
                .iter()
                .find(|s| s.methods.contains(&method))
                .expect("linear EventInfoSpec");
            assert!(
                std::ptr::eq(indexed, spec) && std::ptr::eq(indexed, linear),
                "O(1) EVENT_INFO_INDEX mismatch for method `{method}`"
            );
            assert_eq!(indexed.state_key, linear.state_key);
        }
    }
    for miss in [
        "",
        "unknown.getInfo",
        "pay.instantBuy",
        "superSign.receiveAccReward",
    ] {
        assert!(lookup_event_info_spec(miss).is_none());
        assert!(!EVENT_INFO_SPECS.iter().any(|s| s.methods.contains(&miss)));
    }

    let total_claim_methods: usize = BUCKET_CLAIM_SPECS.iter().map(|s| s.methods.len()).sum();
    assert_eq!(
        BUCKET_CLAIM_INDEX.len(),
        total_claim_methods,
        "every method across BUCKET_CLAIM_SPECS must map uniquely in BUCKET_CLAIM_INDEX"
    );
    for (expected_idx, spec) in BUCKET_CLAIM_SPECS.iter().enumerate() {
        assert!(
            !spec.methods.is_empty(),
            "BucketClaimSpec methods cannot be empty"
        );
        for &method in spec.methods {
            assert_eq!(BUCKET_CLAIM_INDEX.get(method), Some(&expected_idx));
            let indexed = lookup_bucket_claim_spec(method).expect("indexed BucketClaimSpec");
            let linear = BUCKET_CLAIM_SPECS
                .iter()
                .find(|s| s.methods.contains(&method))
                .expect("linear BucketClaimSpec");
            assert!(
                std::ptr::eq(indexed, spec) && std::ptr::eq(indexed, linear),
                "O(1) BUCKET_CLAIM_INDEX mismatch for method `{method}`"
            );
            assert_eq!(indexed.state_key, linear.state_key);
        }
    }
    for miss in [
        "",
        "unknown.getReward",
        "pay.instantBuy",
        "superSign.getInfo",
    ] {
        assert!(lookup_bucket_claim_spec(miss).is_none());
        assert!(!BUCKET_CLAIM_SPECS.iter().any(|s| s.methods.contains(&miss)));
    }
}
