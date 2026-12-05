# Effective Enigma

Monorepo containing:
- `cobalt-relay/` — Pure-Rust (`std`-only, `unsafe_code = "forbid"`) game server. Verify: `cargo test --workspace --offline && cargo clippy --workspace --all-targets --offline -- -D warnings`. See `cobalt-relay/AGENTS.md`.
- `kestrel-canvas/` — Axmol v2.11.5 C++20 Win64 client. See `kestrel-canvas/README.md`.
- `lua_scripts/` — Packed LuaJIT 2.1 client/battle scripts.
- `campaign/` & `tools/` — Build, reachability, PBT, and invariant-verification scripts.