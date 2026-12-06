#!/usr/bin/env bash
set -euo pipefail
out=/work/.cross-probe
mkdir -p "$out"
cd "$out"
rm -f probe.obj probe.exe probe.pdb .ninja_log .ninja_deps
export SCCACHE_DIR=/tmp/kestrel-probe-cache
rm -rf "$SCCACHE_DIR"
sccache --start-server
sccache --zero-stats
printf 'extern "C" int mainCRTStartup() { return 0; }\n' > probe.cpp
cat > build.ninja <<'EOF'
rule cc
  command = sccache clang-cl /nologo /c /O2 /Z7 /GS- /Fo$out $in
rule link
  command = lld-link /nologo /nodefaultlib /entry:mainCRTStartup /subsystem:console /machine:x64 /debug:full /pdb:probe.pdb /out:probe.exe $in
build probe.obj: cc probe.cpp
build probe.exe | probe.pdb: link probe.obj
default probe.exe
EOF
/usr/bin/time -f '%e' -o cold-seconds.txt ninja
rm -f probe.obj probe.exe probe.pdb
/usr/bin/time -f '%e' -o warm-seconds.txt ninja
/usr/bin/time -f '%e' -o noop-seconds.txt ninja
sccache --show-stats | tee sccache.txt
# A successful warm compile must actually hit the compiler cache.
grep -Eq '^Cache hits[[:space:]]+[1-9][0-9]*' sccache.txt
python3 - <<'PY'
import pathlib, struct
p = pathlib.Path("probe.exe").read_bytes()
off = struct.unpack_from("<I", p, 0x3c)[0]
assert p[:2] == b"MZ" and p[off:off+4] == b"PE\0\0"
assert struct.unpack_from("<H", p, off+4)[0] == 0x8664
assert struct.unpack_from("<H", p, off+24)[0] == 0x20b
assert pathlib.Path("probe.pdb").read_bytes().startswith(b"Microsoft C/C++ MSF 7.00")
print("Verified freestanding PE32+ x64 and MSVC PDB (NOT GCLIENT).")
PY
sccache --stop-server
