# Monorepo CI

Root workflows are active; nested workflows are standalone-project copies.
- `cobalt-relay.yml`: Sparse checkout, `mold` (Linux) / `lld-link` (Windows), `opt-level = 2` cached dependencies (`debug = 0`), `cargo-nextest`, cached MSYS2 UCRT64 wire toolchain, and parallelized 100-iteration Windows TCP stress tests. For optimized production artifacts, dispatch with `production=true` or push a `gserver-v*` tag.
- `kestrel-canvas.yml` / `kestrel-native-build.yml`: Sparse checkout, Windows Defender exclusion, `Ninja Multi-Config` + `lld-link` (with automatic `link.exe` / Visual Studio fallbacks), `CMAKE_DISABLE_PRECOMPILE_HEADERS=ON` under `GCLIENT_CACHE_COMPILATION=ON` for `sccache` object caching, multi-threaded `ninja_tree_cache.py` incremental tree reuse, deduplicated standalone CTest object library, and `--parallel 4` CTest execution.
- `lua-and-tools.yml`: Dedicated fast Linux gates for `lua_scripts/**` (parallel `luajit -bl` bytecode + plaintext header audit) and `tools/asset-packer/**` (`mold` + `rust-cache` + `clippy` + `cargo test`).
