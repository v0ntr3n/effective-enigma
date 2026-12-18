# Testing Strategy

Single source of truth for how this repository is tested, how each layer is run
locally, and what every bug fix must include before it can merge.

Repository map (all commands run from the repo root `effective-enigma/` unless noted):

| Area | Path | Role |
| --- | --- | --- |
| Rust server workspace | `cobalt-relay/` | `gserver` and its 9 domain crates (`gserver-protocol`, `-rpc-catalog`, `-data`, `-player`, `-gameplay`, `-events`, `-http`, `-qa-harness`, `-static-blobs`) |
| C++/Lua client | `kestrel-canvas/` | Axmol client, headless mode, codec core, libFuzzer targets |
| Lua scripts | `lua_scripts/` | Client UI / game logic (LuaJIT 2.1, AMF3 payload consumers) |
| Cross-layer tooling | `tools/` | `static_verify.py`, `verify_jit_gate5.py`, `run_kestrel_wire_test.py` |
| CI | `.github/workflows/ci-gatekeeper.yml` | 3-tier gatekeeper (this document, section 3) |

---

## 1. The 5-Layer Testing Pyramid

```text
                 +-----------------------------+
   Layer 5       |  CI Gatekeeper + simulation |   nightly VOPR seeds, fuzzers, required check
                 +-----------------------------+
   Layer 4       |  Headless client <-> server |   real Lua client, bot lifecycle, Lua error trap
                 +-----------------------------+
   Layer 3       |  Property-based / stateful  |   proptest state machines, invariants, historical bugs
                 +-----------------------------+
   Layer 2       |  RPC contract / snapshot    |   response schema snapshots, coverage matrix, vnsg2 vs tm
                 +-----------------------------+
   Layer 1       |  Unit + integration         |   per-crate tests, `it` suite, AMF3 Lua-compat assertions
                 +-----------------------------+
   (base: fastest, most numerous  ->  top: slowest, fewest, highest fidelity)
```

| Layer | Purpose | Where it lives | Runs in |
| --- | --- | --- | --- |
| 1. Unit + Integration | Per-crate logic, full RPC round-trips on the in-process harness; every S2C AMF3 payload is validated for Lua 5.1 compatibility via `assert_amf3_lua_compatible` | `cobalt-relay/crates/*/src` (`#[cfg(test)]`), `cobalt-relay/crates/*/tests/`, `cobalt-relay/crates/gserver/tests/it/` (`common/mod.rs`, `full_stack_e2e.rs`, `strict_all_gameplay_e2e.rs`, `architecture_invariants.rs`) | Tier 1 (every PR) |
| 2. RPC Contract / Snapshot | Exact keys and AMF3 value types per RPC domain (bootstrap, event_pay, combat, forge, gear, hero, pvp, economy) so schema drift fails immediately; RPC coverage matrix (catalog opcodes vs `gserver-events` handlers, happy + negative path); cross-variant `vnsg2` vs `tm` parity | `cobalt-relay/crates/gserver/tests/it/amf3_golden_corpus.rs`, `cobalt-relay/crates/gserver-protocol/tests/amf3_golden_corpus.rs`, `cobalt-relay/crates/gserver-rpc-catalog/tests/bootstrap_e2e.rs`, golden wire files in `tools/golden_amf3/` | Tier 1 |
| 3. Property-based / Stateful | Randomised state-machine testing of progression/economy, atomic-rollback, daily/weekly/monthly rollover, combat parity, and concrete regression tests for every historical bug | `cobalt-relay/crates/gserver/tests/it/{state_machine_pbt,pbt_historical_bugs,invariants_suite}.rs` (and `cobalt-relay/crates/gserver-gameplay/tests/state_machine_pbt.rs` while it still exists) | Tier 1 at default case count; Tier 2 at high case count |
| 4. Headless Client-Server Co-Simulation | Real `kestrel-canvas --headless` client against a real `gserver`: deterministic bot lifecycle (Login, Bootstrap, Daily Sign-in, Recruit, Equip/Enhance, Copy, Arena, Shop, Daily Rollover). Any `LUA ERROR`, missing `.pb/.plistb/.xmlb` asset, or unhandled RPC callback is captured by the structured JSON Lua error trap and fails the run | `tools/run_kestrel_wire_test.py`, `kestrel-canvas/src/AppDelegate_Headless.cpp`, `kestrel-canvas/src/AppDelegate_Lua.cpp` | Tier 2 |
| 5. CI Gatekeeper + Deterministic Simulation + Fuzzing | Enforces layers 1-4 mechanically; adds multi-seed deterministic network-fault simulation (turmoil VOPR) and coverage-guided fuzzing of the Rust AMF3 decoder and C++ asset codecs | `.github/workflows/ci-gatekeeper.yml`, `cobalt-relay/crates/gserver-events/tests/turmoil_vopr_sim.rs`, `cobalt-relay/fuzz/`, `kestrel-canvas/fuzz/` | Tier 1 / 2 / 3 |

Design rules:

* Lower layers must be fast and hermetic; push a check down to the lowest layer that can express it.
* Everything is deterministic: seeds are printed, `proptest` failures persist reproducers, VOPR replays are byte-identical per seed.
* A bug found at layer N must get a regression test at the lowest layer that can reproduce it (see the checklist, section 4).

---

## 2. Local Commands per Layer

### One-time setup

```powershell
cargo install cargo-nextest --locked          # Layers 1-3, 5 (profile: cobalt-relay/.config/nextest.toml)
cargo install cargo-fuzz --locked             # Layer 5 (Rust fuzz, needs a nightly toolchain)
# LuaJIT 2.1 on PATH is required by tools/static_verify.py (bytecode gate)
```

### Layer 1: Unit + Integration

```powershell
cd cobalt-relay
cargo nextest run --workspace --locked                              # everything, process-per-test
cargo nextest run --workspace --locked --profile ci --no-fail-fast  # exactly what CI runs (flaky = fail)
cargo test -p gserver --test it                                     # the `it` integration binary only
cargo test --workspace --locked --doc                               # doctests (CI cobalt-relay.yml)
cargo clippy --locked --workspace --all-targets -- -D warnings      # lint gate
cargo fmt --all -- --check
```

Static, cross-layer gates (Lua AST/bytecode, PAK widgets, Rust crate DAG, C++ headers):

```powershell
python tools/static_verify.py --repo-root .
python tools/verify_jit_gate5.py
```

### Layer 2: RPC Contract / Snapshot

```powershell
cd cobalt-relay
cargo test -p gserver --test it amf3_golden_corpus                  # snapshot suite, coverage matrix, vnsg2-vs-tm parity
cargo test -p gserver-protocol --test amf3_golden_corpus            # byte-level golden AMF3 corpus
cargo test -p gserver-rpc-catalog --test bootstrap_e2e
```

Updating a snapshot is a deliberate act: the diff in the PR must show the schema change and the
Lua consumer(s) that were checked (checklist item 2).

### Layer 3: Property-based, State Machine, Invariants, Historical Bugs

```powershell
cd cobalt-relay
# default depth (what Tier 1 runs)
cargo nextest run -p gserver -E 'test(pbt_historical_bugs) | test(state_machine_pbt) | test(invariants_suite)'
cargo test -p gserver --test it -- pbt_historical_bugs state_machine_pbt invariants_suite

# high iteration (what Tier 2 runs); PROPTEST_CASES is honoured by proptest
$env:PROPTEST_CASES = "2000"; $env:PROPTEST_MAX_SHRINK_ITERS = "4096"
cargo test --profile dev-fast -p gserver --test it -- state_machine_pbt invariants_suite pbt_historical_bugs --test-threads=2
cargo test --profile dev-fast -p gserver-gameplay --test state_machine_pbt   # only while this standalone binary exists

# replay a recorded failure: proptest persists reproducers under proptest-regressions/ - commit them
```

Note: nextest's `slow-timeout` (`.config/nextest.toml`) terminates long tests, so high-iteration
runs use `cargo test`, not nextest.

### Layer 4: Headless Client-Server Co-Simulation

```powershell
# Build once (Windows, see .github/workflows/kestrel-native-build.yml for the full recipe)
cd cobalt-relay; cargo build --locked --bin gserver; cd ..
# ... build kestrel-canvas to obtain GCLIENT.exe (headless-capable)

python tools/run_kestrel_wire_test.py --bot-lifecycle `
    --kestrel-dir kestrel-canvas `
    --gserver-bin cobalt-relay/target/debug/gserver.exe `
    --gclient-bin <path>/GCLIENT.exe `
    --report-json wire-bot-lifecycle-report.json

# Golden-corpus-only wire verification (no live processes):
python tools/run_kestrel_wire_test.py --skip-if-missing
```

Exit code is non-zero on any `LUA ERROR`, missing asset, or unhandled RPC. Never point this at a
live production `gserver` or kill a developer's running `GCLIENT.exe`; the harness spawns its own
ephemeral-port sandbox.

### Layer 5: Deterministic Simulation + Fuzzing

```powershell
# Turmoil VOPR deterministic network-fault simulation
cd cobalt-relay
cargo test --profile dev-fast -p gserver-events --test turmoil_vopr_sim -- --nocapture
$env:VOPR_SEEDS = "1,2,3,42,1337"        # multi-seed sweep (nightly passes 16 seeds per shard, printed in the log)
cargo test --profile dev-fast -p gserver-events --test turmoil_vopr_sim -- --nocapture --test-threads=1

# Rust fuzzers (nightly toolchain); targets: fuzz_amf3_structured, fuzz_amf3_raw_refs
cd cobalt-relay
cargo +nightly fuzz run fuzz_amf3_structured -- -max_total_time=60
cargo +nightly fuzz run fuzz_amf3_raw_refs   -- -max_total_time=60
# reproduce a crash: cargo +nightly fuzz run <target> fuzz/artifacts/<target>/<crash-file>

# C++ fuzzers (Clang libFuzzer + ASan + UBSan; codec core only, no Axmol/OpenGL)
cmake -S kestrel-canvas -B kestrel-canvas/build-fuzz -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo `
      -DCMAKE_CXX_COMPILER=clang++ -DKESTREL_CODEC_CORE_ONLY=ON -DKESTREL_BUILD_FUZZERS=ON
cmake --build kestrel-canvas/build-fuzz --parallel
# targets: fuzz_bt_decrypt fuzz_pb_gui fuzz_plistb fuzz_xmlb_armature fuzz_spine_json fuzz_bcdec
kestrel-canvas/build-fuzz/fuzz/fuzz_plistb corpus_dir -max_total_time=60
# MSVC/GCC hosts: add -DKESTREL_FUZZ_STANDALONE_DRIVER=ON to build the corpus-replay driver instead
```

---

## 3. CI Gatekeeper Tiers

Workflow: `.github/workflows/ci-gatekeeper.yml`. The final job **CI Gatekeeper (required check)**
aggregates every planned job; use it as the single required status check in branch protection
(plus `merge_group` support if a merge queue is enabled).

| Tier | Trigger | Budget | Jobs |
| --- | --- | --- | --- |
| 1. Fast PR / Push gate | `pull_request` to `main`, push to `main` / `arch/**`, merge queue | < 3 min warm cache (jobs run in parallel) | `cargo nextest run --workspace --profile ci` (unit + integration + RPC snapshot + historical bugs); `cargo clippy --workspace --all-targets -- -D warnings`; `python tools/static_verify.py --repo-root .` |
| 2. Pre-Merge gate | push to `main`, `merge_group`, manual `tier=premerge` | up to ~1 h | High-iteration `state_machine_pbt` + `invariants_suite` (+ `pbt_historical_bugs`) with `PROPTEST_CASES=2000`; headless client-server wire test `tools/run_kestrel_wire_test.py --bot-lifecycle` on `windows-2022` using the client built by `kestrel-native-build.yml` |
| 3. Nightly | cron `17 19 * * *` (02:17 UTC+7), manual `tier=nightly` | up to ~1 h per job | `turmoil_vopr_sim` over 4 shards x 16 seeds (`VOPR_SEEDS`); Rust fuzzers `cobalt-relay/fuzz` (2 targets); C++ libFuzzer `kestrel-canvas/fuzz` (6 targets). Crash artifacts are uploaded on failure; evolved corpora are cached between runs |

Manual dispatch: *Actions -> CI Gatekeeper -> Run workflow*, choose `tier` (`fast`, `premerge`,
`nightly`, `all`), optionally override `proptest_cases` and `fuzz_seconds`.

Suite contract with the workflow (keep both sides in sync):

* Property suites must read depth from `PROPTEST_CASES` (do not hard-code a `cases` that ignores it, e.g. `ProptestConfig { cases: N, .. }`; derive from the environment with a default of `N`).
* `turmoil_vopr_sim` should iterate the comma-separated `VOPR_SEEDS` when set and print the seed on failure.
* `run_kestrel_wire_test.py --bot-lifecycle` must exit non-zero on any trapped Lua error and write the JSON report requested by `--report-json`.

---

## 4. Mandatory 5-Point Bug-Fix Checklist

Every bug-fix PR (server, client, or Lua) must tick all five boxes in the PR description, or state
explicitly why an item is not applicable. Reviewers reject PRs that skip the checklist.

### 1. Zero-Regression Rule

- [ ] A **failing-first regression test** reproduces the bug and lives in the lowest applicable layer
      (usually `pbt_historical_bugs.rs` for server logic, a Layer 2 snapshot for payload shape, or a
      Layer 4 bot step for client flow). It must fail on the pre-fix commit and pass after the fix.
- [ ] The full Tier 1 gate is green locally: `cargo nextest run --workspace --locked`, `cargo clippy --locked --workspace --all-targets -- -D warnings`, `python tools/static_verify.py --repo-root .`.
- [ ] No existing test was deleted, `#[ignore]`d, loosened, or had its snapshot regenerated without a reviewed explanation.

### 2. AMF3 Lua-compat check

- [ ] Every S2C payload touched by the fix passes `assert_amf3_lua_compatible` (`gserver/tests/it/common/mod.rs`): no NaN/Infinity, no integers beyond 2^53 unless stringified, no unexpected `Null` inside Lua-consumed maps/arrays, dense 1-based arrays.
- [ ] Wire encoding rules still hold (`cobalt-relay/AGENTS.md`): integers outside `[-2^28, 2^28-1]` (e.g. Unix timestamps) encode as `0x05 Double`; empty Lua `{}` encodes as `[0x09, 0x01, 0x01]`; `""` is never added to `stringRefs`.
- [ ] The Lua consumer was read (`lua_scripts/`) to confirm it tolerates the new/changed shape; `python tools/verify_jit_gate5.py` passes for any Lua change.
- [ ] `cargo test -p gserver --test it amf3_golden_corpus` is green; any snapshot change is intentional and explained.

### 3. state_sync / bag delta check

- [ ] Server ordering is preserved: `bag.update` / `user.updateUser` / `dailytask.updateTask` pushes arrive **strictly after** the main RPC reply is built, exactly as the Lua side expects (`assert_push_strictly_after_main` in `invariants_suite.rs`).
- [ ] The bag delta is exact: every consumed and granted item appears once with the correct signed count; currencies never go negative; no duplicate grant on retry (idempotency).
- [ ] Failure paths are atomic: when the RPC fails mid-way (insufficient secondary material, bag full, invalid id) the player RAM state and SQLite WAL state are identical to before the call, and no `bag.update` is emitted.
- [ ] `user.updateUser` incremental pushes still omit `fc` and `fight_force_max` (prevents client fight-force downgrade).
- [ ] If the Lua panel caches materials/counters, confirm it refreshes on both `bag.update` and the RPC callback (stale-counter bugs, e.g. `updateMaterials()` after hero upgrade/gold step).

### 4. `vnsg2` vs `tm` cross-variant check

- [ ] The fix was exercised under **both** the Mainline (`vnsg2`) and Time Machine (`tm`) profiles: same RPC, same arguments, both variants (`tmHeroGold.*` vs `heroGold.*`, TM item/hero tables and aliases).
- [ ] No static-table or alias divergence: lookups that read a DB table by name must have the `tm` counterpart wired (`KestrelTmAliasTable.h`, `lookup_item_db_row`), or the divergence is documented and asserted by the Layer 2 cross-variant parity test.
- [ ] Hero/item ids from one variant are never silently mapped to the other (e.g. natural-red hero `htid=302` must not mutate to shadow id `1302`).

### 5. Headless Lua zero-error check

- [ ] `python tools/run_kestrel_wire_test.py --bot-lifecycle ...` (Layer 4) completes with exit code 0 against the fixed server: zero `LUA ERROR` records, zero missing `.pb/.plistb/.xmlb` assets, zero unhandled RPC callbacks in the JSON trap report.
- [ ] For Lua-only fixes, `python tools/static_verify.py --repo-root .` and `python tools/verify_jit_gate5.py` pass (0 NYI `FNEW`, no `--` comments in packed scripts where the verifier forbids them), and the affected screen/flow is covered by a bot step or a new one is added.
- [ ] The report (or its relevant excerpt) is attached to the PR. If no GCLIENT build is available locally, say so; the Tier 2 job is then the enforcing run and must be green before merge.

### PR description template

```markdown
## Bug-Fix Checklist
- [ ] 1. Zero-Regression: failing-first test `<path>::<name>`; Tier 1 green
- [ ] 2. AMF3 Lua-compat: `assert_amf3_lua_compatible` + golden corpus green; Lua consumer checked: `<file>`
- [ ] 3. state_sync / bag delta: push ordering, exact deltas, atomic rollback verified
- [ ] 4. vnsg2 vs tm: both variants exercised / parity test updated
- [ ] 5. Headless Lua zero-error: `--bot-lifecycle` report attached (0 LUA ERROR / 0 missing assets / 0 unhandled RPC)
```
