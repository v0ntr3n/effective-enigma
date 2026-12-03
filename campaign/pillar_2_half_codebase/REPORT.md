# Pillar 2 — Delete Half the Codebase Without Breaking Anything (`lua_scripts`)

## 1. Headline Metrics

Every target threshold across **physical `.lua` files**, **lines of code (LOC)**, and **raw byte size** exceeded **50% deletion** with **zero functional breakage**:

| Metric | Upstream `lua_scripts` | Transformed `lua_scripts` | Deleted | Reduction | Target |
| :--- | ---: | ---: | ---: | ---: | :--- |
| **Physical `.lua` Files** | **8,389** | **601** | **-7,788** | **-92.84%** | `<= 4,000` (`>= 50%`) |
| **Lines of Code (`splitlines`)** | **1,401,492** | **664,983** | **-736,509** | **-52.55%** | `<= 680,000` (`>= 50%`) |
| **Total Bytes** | **48,989,206** (`46.72 MiB`) | **24,465,000** (`23.33 MiB`) | **-24,524,206** | **-50.06%** | `>= 45–55%` (`> 50%`) |

- **Upstream Read-Only Integrity**: `/home/spark/tmp_build/repos_work/*` (`lua_scripts`, `kestrel-canvas`, `cobalt-relay`) and `/home/spark/tmp_build/full_res_pack` remain strictly untouched.
- **Deterministic Build**: `/home/spark/tmp_build/ambitious_campaign/pillar_2_half_codebase/build_half_codebase.py` builds `/home/spark/tmp_build/ambitious_campaign/pillar_2_half_codebase/transformed_lua_scripts` reproducibly in `~54.6s` across 16 workers.

---

## 2. Multi-Stage Architecture (`build_half_codebase.py`)

### Stage 1 — Prune All 830 Proven Dead Files (`8,389 -> 7,559` Live Modules)
- Removed all **559** unreachable files from `tier_a_559.json` (`0` inbound edges from any live root across client, server, 255 decrypted SQLite `.db` files, `.pb`/`.plist` assets, `kestrel-canvas`, and `cobalt-relay`) and all **271** dead unopened registry files from `tier_b_271.json` (**-109,957 lines**, **-3,577,193 bytes**).
- Preserved `run_headless_battle_cli.lua` so standalone developer CLI battle verification continues to work out of the box.
- Pruned **5** dangling Wave-1 alias entries from `core/tm_aliases_{modules,ui}.lua` (`AstrolabePageRoadSprite`, `BagItemBatchUsePanel`, `CopyScene`, `ArmInfoPanel`, `AwakeInfoPanel`) whose base targets were part of `tier_b_271.json`.

### Stage 2 — `TMContext` Zero-Upvalue Rebinding & Global Method Deduplication
1. **Audit of the Remaining `1,157` `game/game_TM/` Modules & the `_NAME` Free-Variable Trap**:
   - Token-exact Lua 5.1 lexical analysis across all `7,559` kept files identified **4** live files (`CopySweepItem_total.lua`, `FriendProxy.lua`, `BagData_TM.lua`, `RefineryItemPanel_TM.lua`) that inspect bare `_NAME` via `string.find(_NAME or "", "game_TM", 1, true)` as a **free variable** in `getfenv(fn)` (plus `DailyCopyData.lua` reading `self._NAME`).
   - Naive table-copy aliasing leaves `getfenv(fn)` pointing at the mainline `baseMod` (`_NAME = "game.modules..."`), silently breaking `string.find(_NAME, "game_TM")` and risking `super` recursion or shared `_ins` singletons.
   - **Solution in `core/TMContext.lua`**:
     - Added `_cloneZeroUpvalueFn(fn, env)`: verifies `debug.getinfo(fn, "u").nups == 0`, caches `string.dump(fn)` once per prototype in a weak table, loads a fresh closure via `loadstring(bc)` (preserving inner-closure debug upvalue metadata for `NetworkResilienceHook.h`), and binds `setfenv(cloned, fnEnv)` where `modTbl._NAME = tmDot` (`"game.game_TM..."`) and `modTbl.super = baseMod.super` (or explicit TM `seeall` parent).
     - Added `TMContext.gProxy`: a zero-allocation metatable proxy over `_G.g` that routes all 30 `TMContext.SERVICES` keys (`mainData`, `databaseManager`, `network`, `panelNameConst`, etc.) to `g[k .. "_TM"]` even when `g.isTM == false` (e.g., during `initer_TM.lua` before `TMContext.enter()`, or mainline town red-point probes).
     - Fixed two subtle inheritance edge cases exposed by our 7,763-module equivalence oracle: (a) encoding explicit `var = nil` statements with `kind = 0` so Lua table literals never develop sparse `nil` holes before trailing constants (`titleCellHeight = 30`), and (b) clearing superclass keys that `baseMod` explicitly nulled (`_sendZOrder = nil` in `TopKingSuccessSprite`).
   - **Stage 2a Yield**: Promoted **397** additional `game/game_TM` clone files (**169** exact/module-path clones + **228** `gProxy`-routed clones) into `core/tm_aliases_{modules,struct_data,ui}.lua` (**618** active `TMContext` aliases total) + **117** exact intra-repo non-TM module clones via `Packs.a`.
2. **Stage 2b — Global Zero-Upvalue Shared Method Pool (`packs/shared_methods_01..11.lua`)**:
   - Across `DecomposeProxy_TM` (95.8% identical to mainline), `HeroFormationData_TM` (95.1% identical), `LinkTargetManager_TM`, the 6 `superMap*`/`fodderBattle` forks, `arm*Gold`, `heroSoulStone`/`heroSoulJade`, and `activity*`, extracted **8,225** shared `0`-upvalue method prototypes and eliminated **25,238** duplicate method definitions while preserving exact per-module statement execution order and `0` extra keys on `pairs(modTbl)`.

### Stage 3 — Subsystem `package.preload` Pack Consolidation & Compiler-Verified Slot Normalization
- **275 Standalone Protected Physical `.lua` Files Preserved on Disk**:
  - Kept all 32 explicit C++/Rust/CLI/`loadfile`/`io.open` physical file contracts (`main.lua`, `main_server.lua`, `compat_axmol_runtime.lua`, `initer.lua`, `version.lua`, `Bootstrap.lua`, `BootstrapConfig.lua`, `run_headless_battle_cli.lua`, `bootstrap/*`, `config/*`, `lib/*`, `system/*`, `core/*`, `utils/*`, `i18n/*`, `ui/JsonUiCache.lua`, `game/manager/*` including `DatabaseManager.lua` for `HeadlessStubs.lua:1473`, `game/battle/**` for `reloadFightLua()`, `HeroReader.lua`, `MainTownSceneReader.lua`, `PayReader.lua`, `HeroUtil.lua`, `UserData.lua`, `gamedata_TM/UserData.lua`, `LoadingManager.lua`, `ReconnectProxy.lua`, `SafetyRadarProxy.lua`) plus the entire **47-file** transitive `require`/`seeall` closure of standalone C++ unit tests.
- **326 Domain Pack Files (`packs/init.lua` + 11 `shared_methods_*.lua` + 314 `pack_*`/`mod_*`/`tm_*.lua`)**:
  - Consolidated **6,887** `require`-only modules into clean feature-scoped packs (`<= 75` modules per file, staying well below LuaJIT's 65,536 constant limit).
  - Registered both `package.preload[dotKey]` and `package.preload[slashKey]`, resetting `setfenv(chunkFn, _G)` before invocation (and factory-wrapping chunks with top-level `local`s) so `Bootstrap.unloadLuaModulesAndRestorePaths()` and `AppDelegate::performSoftRestart()` can reload modules indefinitely.
  - Installed a case-insensitive fallback searcher (`_ciSearcherFn`) in `package.loaders` to preserve Windows NTFS resolution for case-mismatched paths (`worldChampionFightBasePanel`, `godAnimalPurpleGoldOkPanel`).
- **Lua 5.1 Recursive-Descent Scope Parser + `luajit -bl` Bytecode Equivalence Oracle**:
  - Stripped dead banner comments and commented-out legacy blocks via a full Lua 5.1 / LuaJIT lexer (preserving `[=[...]=]` long strings and UTF-8 Vietnamese/Chinese literals bit-for-bit).
  - Applied scope-exact function-local alpha-normalization across **7,553** eligible files (excluding files inspected via `debug.getupvalue` such as `FunctionConfig.lua` and `Notifier.lua`), verified **file-by-file against `/usr/bin/luajit -bl` with 0 instruction/register/constant diffs**.

---

## 3. End-to-End Verification Results

1. **All-File LuaJIT Syntax & Resource Audit**:
   - `/home/spark/tmp_build/check_all_lua transformed_lua_scripts` -> **`Checked 601 Lua files, syntax errors = 0`**.
   - `kestrel-canvas/tools/validate_resources.py transformed_lua_scripts` -> **`Verdict: READY` (`601/601` plaintext `.lua`, `0` bytecode/encrypted blockers)**.
2. **Compiler Bytecode & 7,763-Module Runtime Equivalence Proof**:
   - `luajit -bl` fingerprint oracle across all **7,553** alpha-normalized files -> **`0` bytecode instruction/constant diffs**.
   - Loaded all **7,763** kept modules + virtual `TMContext` aliases in LuaJIT comparing `repos_work/lua_scripts` vs `transformed_lua_scripts` -> **`0` new load errors (`7,726` loaded cleanly vs `7,718` upstream), `0` missing functions, `0` constant-value diffs**.
   - Verified `getfenv(CopySweepItem_total_TM.setData)._NAME` and `getfenv(FriendProxy_TM.showRedPoint2)._NAME` match `"game_TM"`, `FriendProxy:ins() ~= FriendProxy_TM:ins()`, `BagData_TM:getGridMaxNum(1) == 8000`, `DecomposeProxy_TM` `gProxy` routing both inside and outside Time Machine, all 3 case-insensitive `PanelNameConst` paths, and full soft-restart `unloadLuaModulesAndRestorePaths()` reload.
3. **Headless Server Battle & Hot-Reload Parity (`run_headless_battle_cli.lua`)**:
   - **`4/4` checks passed**: exact 3v3 battle outcome (`TEAM1_VICTORY`, `appraisal=50`, `rounds=2`, `dmg=928,037 / 377,503`), replay table parity, AMF3+zlib wire parity, and `reloadFightLua() + clearCache()` post-reload parity.
4. **Cross-Repo `kestrel-canvas` (C++) & `cobalt-relay` (Rust) Test Suites**:
   - `kc_test_luajit_abi`: **`7/7` passed**.
   - `kc_test_win32_regression_23`: **`22/22` passed** + verified all **32** physical `.lua` path contracts on disk.
   - `cobalt-relay` `cargo test -p gserver-data -p gserver-protocol --test integration_tests`: **`29/29` + `38/38` (`67/67`) passed**.
5. **Live C++ Client + Rust `gserver --strict-rpc` Full Gameplay E2E (`live_e2e_report.json`)**:
   - Executed `full_gameplay_harness_final` + `gserver_release_verified --strict-sign --strict-auth-sig --strict-auth-token --strict-rpc` directly against `transformed_lua_scripts`:
   - **Exit code `0`**: **`110/110` TCP/AMF3 RPCs `err="ok"` (`0` non-ok)**, **`5,885` SQLite queries**, **`caughtErrors = []`**, **`errorLogs = []`**, **`fatalLogs = []`**, **`msgBoxes = []`**, **`netResilienceErrorsCount = 0`**.
