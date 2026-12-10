# cobalt-relay — Agent Instructions (Domain-Only)

## Build & Verify
- `cargo test --workspace --locked --offline` (shared workspace dependencies in root `Cargo.toml`, `unsafe_code = "forbid"` and DAG crate boundaries enforced by `architecture_invariants`).
- `cargo clippy --workspace --all-targets --offline -- -D warnings`

## Non-Derivable External Client Contracts (`vnsg2` C++/Lua)
1. **HTTP MAPI (`BtPlatformWin32.cpp` / `SDKUtil.lua` / `LoginProxy.lua`)**:
   - Normalize trailing slashes (`/phone/foo/` == `/phone/foo`).
   - Strict-session timeout must return HTTP 200 with BOTH `"errornu":"102"` (string, for `SDKUtil.lua`) and `"err_code":102` (int, for `LoginProxy.lua`).
2. **TCP S2C Framing (`CConnection.cpp` / `Network.lua:onBodyData`)**:
   - S2C 8-byte header: `[0..4]` BE `bodyLen > 0`, `head[4]=0`, `head[5]=zipped`, `head[6]=multi`, `head[7]=0`.
   - When `multi != 0`, `Network.lua` calls `amf3.decode` on the outer body first (`MultiItemEncoding::InlineObject`), not raw length-prefixed frames.
3. **AMF3 (`Amf3Module.cpp`)**:
   - Integers outside `[-2^28, 2^28-1]` (including Unix timestamps) must encode as `0x05 Double`.
   - Empty Lua `{}` encodes as empty AMF3 Array `[0x09, 0x01, 0x01]`; `""` is never added to `stringRefs`.
4. **Player Push (`UserData.lua`)**:
   - Incremental `user.updateUser` pushes must omit `fc` and `fight_force_max` to prevent client fight-force downgrade.
5. **Local Client Redirect (`AppDelegate.cpp`)**:
   - `bt::Platform::loadConfig` reads `--base-assets-dir` before `writable/`/`hotfix/`; `platform_override/platform/game_config.json` must start with `{` (plaintext bypass) and set both `host` and `host_debug`.