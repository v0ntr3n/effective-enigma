#!/usr/bin/env bash
# Full experimental build. Never export /opt/xwin or /tmp/xwin-cache.
set -euo pipefail
cd /work
[[ "${ACCEPT_WINDOWS_SDK_TERMS:-}" == true ]] || { echo "Microsoft terms must be reviewed and accepted by the operator"; exit 2; }
export SCCACHE_DIR=/opt/sccache SCCACHE_CACHE_SIZE=8G
export AX_ROOT=/opt/axmol VCPKG_ROOT=/opt/vcpkg XWIN_ROOT=/opt/xwin
export VCPKG_DISABLE_METRICS=1 VCPKG_BINARY_SOURCES=clear
export PATH="/usr/lib/llvm-20/bin:$PATH"
cross=/work/kestrel-canvas/ci/cross
out=/work/cross-output
build=/opt/kestrel-build
mkdir -p "$out"
git config --global --add safe.directory /work
phase() {
    local name=$1; shift
    /usr/bin/time -f '%e' -o "$out/$name.seconds" "$@"
}
fingerprint=$(cat /work/kestrel-canvas/CMakeLists.txt "$cross/windows-clang.cmake" "$cross/triplets/x64-windows.cmake" "$cross/Dockerfile" "$cross/build.sh" | sha256sum | cut -d' ' -f1)
printf '%s\n' "$fingerprint" > "$out/sdk-fingerprint"
phase sdk_download xwin --accept-license --arch x86_64 --sdk-version 10.0.26100 --crt-version 14.44.17.14 --cache-dir /tmp/xwin-cache splat --output /opt/xwin
if [[ -f /opt/sdk-fingerprint ]]; then
    [[ "$(cat /opt/sdk-fingerprint)" == "$fingerprint" ]] || { echo "SDK fingerprint mismatch; rebuild SDK"; exit 3; }
    [[ -d /opt/kestrel-build-seed && -d /opt/sccache-seed && -d "$VCPKG_ROOT/installed" ]] || exit 3
    cp -a /opt/kestrel-build-seed "$build"
    cp -a /opt/sccache-seed "$SCCACHE_DIR"
    printf 'seeded\n' > "$out/build-mode.txt"
else
    printf 'cold\n' > "$out/build-mode.txt"
    mkdir -p "$AX_ROOT" "$VCPKG_ROOT"
    git -C "$AX_ROOT" init
    git -C "$AX_ROOT" remote add origin https://github.com/axmolengine/axmol.git
    git -C "$AX_ROOT" fetch --depth=1 origin 6c0dce6db4660feafe29dabb1ab3506ee76b0931
    git -C "$AX_ROOT" checkout --detach FETCH_HEAD
    mkdir -p "$AX_ROOT/tools/external/axslcc" /tmp/axslcc-extract
    curl -fL --retry 3 https://github.com/axmolengine/axslcc/releases/download/v1.14.0/axslcc-1.14.0-linux.tar.gz -o /tmp/axslcc.tar.gz
    echo 'c8a9113f942f3025aaa5dfd46440b3256915a5b5a02fade6b2884bb4be69d7a2  /tmp/axslcc.tar.gz' | sha256sum -c -
    tar -xzf /tmp/axslcc.tar.gz -C /tmp/axslcc-extract
    shader=$(find /tmp/axslcc-extract -type f -name axslcc -print -quit)
    [[ -n "$shader" ]]
    cp "$shader" "$AX_ROOT/tools/external/axslcc/axslcc"
    chmod +x "$AX_ROOT/tools/external/axslcc/axslcc"
    git -C "$VCPKG_ROOT" init
    git -C "$VCPKG_ROOT" remote add origin https://github.com/microsoft/vcpkg.git
    git -C "$VCPKG_ROOT" fetch --depth=1 origin 0e54c56a29db185d784a3afeb864b8ca822c1866
    git -C "$VCPKG_ROOT" checkout --detach FETCH_HEAD
    "$VCPKG_ROOT/bootstrap-vcpkg.sh" -disableMetrics
    phase vcpkg "$VCPKG_ROOT/vcpkg" install \
        protobuf:x64-linux protobuf:x64-windows sqlite3:x64-windows zstd:x64-windows \
        --host-triplet=x64-linux --overlay-triplets="$cross/triplets"
fi
host_protoc="$VCPKG_ROOT/installed/x64-linux/tools/protobuf/protoc"
export LD_LIBRARY_PATH="$VCPKG_ROOT/installed/x64-linux/lib:${LD_LIBRARY_PATH:-}"
"$host_protoc" --version
mkdir -p "$SCCACHE_DIR"
sccache --start-server
sccache --zero-stats
phase configure cmake -S /work/kestrel-canvas -B "$build" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$cross/windows-clang.cmake" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_COMPILER_LAUNCHER=sccache -DCMAKE_CXX_COMPILER_LAUNCHER=sccache \
    -DGCLIENT_AXMOL_ROOT="$AX_ROOT" \
    -DGCLIENT_VCPKG_INSTALLED_DIR="$VCPKG_ROOT/installed/x64-windows" \
    -DGCLIENT_HOST_PROTOC="$host_protoc" \
    -DAXSLCC_EXE="$AX_ROOT/tools/external/axslcc/axslcc" \
    -DGCLIENT_SHIPPING_RELEASE=ON -DGCLIENT_BUILD_TESTS=ON
phase engine_build cmake --build "$build" --parallel --target gclient_sdk
# Snapshot the actual engine libraries before compiling application/test sources.
if [[ "${EXPORT_REVIEWED_SDK:-false}" == true && ! -f /opt/sdk-fingerprint ]]; then
    mkdir -p /opt/kestrel-build-seed /opt/sccache-seed
    cp -a "$build/." /opt/kestrel-build-seed/
    sccache --stop-server
    cp -a "$SCCACHE_DIR/." /opt/sccache-seed/
    sccache --start-server
fi
phase client_build cmake --build "$build" --parallel
sccache --show-stats > "$out/initial-sccache.txt"
phase no_op cmake --build "$build" --parallel
# Recompile identical inputs with objects removed but the compiler cache retained.
phase clean cmake --build "$build" --target clean
sccache --zero-stats
phase warm_rebuild cmake --build "$build" --parallel
sccache --show-stats > "$out/warm-sccache.txt"
ctest --test-dir "$build" --show-only=json-v1 > "$out/ctest-plan.json"
mkdir -p "$out/bin" "$out/symbols" "$out/runtime"
find "$build" -type f -iname '*.exe' -not -path '*/CMakeFiles/*' -print0 |
    while IFS= read -r -d '' f; do cp "$f" "$out/bin/"; done
find "$build" -type f -iname '*.pdb' -not -path '*/CMakeFiles/*' -print0 |
    while IFS= read -r -d '' f; do cp "$f" "$out/symbols/"; done
for d in "$build/bin" "$VCPKG_ROOT/installed/x64-windows/bin"; do
    [[ -d "$d" ]] || continue
    find "$d" -type f -iname '*.dll' -print0 |
        while IFS= read -r -d '' f; do cp "$f" "$out/runtime/"; done
done
while IFS= read -r -d '' f; do cp "$f" "$out/runtime/"; done < <(
    find "$AX_ROOT/3rdparty" -type f -ipath '*/lib/windows/x64/*.dll' -print0
)
[[ -d "$build/runtime/axslc" ]]
cp -a "$build/runtime/axslc" "$out/"
test -s "$out/bin/GCLIENT.exe"
test -s "$out/symbols/GCLIENT.pdb"
python3 - "$out" <<'PY'
import json, pathlib, struct, sys
out = pathlib.Path(sys.argv[1])
p = (out / "bin/GCLIENT.exe").read_bytes()
off = struct.unpack_from("<I", p, 0x3c)[0]
assert p[:2] == b"MZ" and p[off:off+4] == b"PE\0\0"
assert struct.unpack_from("<H", p, off+4)[0] == 0x8664
assert struct.unpack_from("<H", p, off+24)[0] == 0x20b
assert (out/"symbols/GCLIENT.pdb").read_bytes().startswith(b"Microsoft C/C++ MSF 7.00")
assert len(json.loads((out/"ctest-plan.json").read_text())["tests"]) >= 4
PY
sccache --stop-server
