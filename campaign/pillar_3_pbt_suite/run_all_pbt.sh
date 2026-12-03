#!/usr/bin/env bash
set -euo pipefail

export TMPDIR="/home/spark/tmp_build"
SUITE_DIR="/home/spark/tmp_build/ambitious_campaign/pillar_3_pbt_suite"
TRIALS="${1:-1200}"

cd "${SUITE_DIR}"

echo ">>> [1/3] Running C++20 Engine & Bindings PBT Suite (kestrel-canvas)..."
./pbt_kestrel_canvas --trials "${TRIALS}"

echo ""
echo ">>> [2/3] Running LuaJIT 2.1 + 255 SQLite DBs PBT Suite (lua_scripts)..."
luajit ./pbt_lua_scripts.lua --trials "${TRIALS}"

echo ""
echo ">>> [3/3] Running Safe Rust 2021 Protocol, DB & WAL PBT Suite (cobalt-relay)..."
./pbt_cobalt_relay_bin --trials "${TRIALS}"

echo ""
echo ">>> All 3 Pillar-3 PBT suites completed successfully (${TRIALS} trials/property)."
