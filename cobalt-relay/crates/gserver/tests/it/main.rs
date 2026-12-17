#![forbid(unsafe_code)]
//! Consolidated integration test binary (`it`) for `gserver`.
//!
//! Combines all 6 top-level integration suites and shared `common` helpers into a
//! single Cargo integration test target to eliminate redundant linking overhead.

#[macro_use]
mod common;

mod architecture_invariants;
mod deterministic_replay_meta;
mod full_stack_e2e;
mod invariants_suite;
mod pbt_historical_bugs;
mod strict_all_gameplay_e2e;
