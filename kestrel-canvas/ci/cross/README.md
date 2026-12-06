# Experimental Linux to Windows x64 build

Public GHCR tooling: clang-cl/LLVM 20, lld-link, Ninja, xwin 0.10.0,
sccache and PowerShell. The tooling image has no Microsoft SDK/CRT
or proprietary third-party SDK. Native Windows CI remains active.

## License gates

Axmol v2.11.5 is MIT, but this does not cover all dependencies or Microsoft
SDK/CRT files. xwin's MIT/Apache license covers the tool, not its downloads.
Microsoft redistribution rights are file- and license-specific:
- https://visualstudio.microsoft.com/license-terms/
- https://learn.microsoft.com/en-us/visualstudio/releases/2026/redistribution
- https://learn.microsoft.com/en-us/cpp/windows/determining-which-dlls-to-redistribute
- https://github.com/Jake-Shadle/xwin

Do not publish a complete sysroot, SDK headers, CRT import libraries or
Microsoft installers in public GHCR, GitHub caches or artifacts. Full
workflow requires the repository operator to review and accept applicable
terms (including use in this environment) and approve runtime artifact
redistribution. This is not a legal determination. The optional reviewed
SDK publication gate additionally covers Axmol 1k prebuilts, Spine/other
third-party notices, vcpkg ports and compiler objects. Keep required
notices and do not approve if rights are uncertain.

## Workflows

On push affecting cross tooling, build/pull the tooling image and run a
freestanding PE/PDB smoke benchmark, then publish content-keyed toolchain tag.
Manually dispatch Kestrel Linux-to-Windows experiment with the license
inputs to try the full build. The Windows sysroot is acquired inside the
ephemeral container and not exported. vcpkg attempts a target x64-windows
overlay triplet and matching x64-linux host protoc. Axmol is pinned.
The gclient_sdk target builds actual engine libraries before client sources.
An optional reviewed SDK candidate stores the engine Ninja build tree,
Axmol, target/host vcpkg dependencies and sccache seed, not xwin.
The candidate is promoted to :latest only after the Windows gate succeeds.
Consume a reviewed SDK by immutable digest; CMake/toolchain fingerprint
mismatch fails closed rather than reusing stale objects.

Measurements: SDK acquisition, vcpkg, configure, engine build, client build,
warm rebuild with objects removed, and no-op. On fresh image, engine + client
represent cold compile; a seeded run is not cold. Job startup/image pull
are separate. A 5-10 second result is a target, not a benchmark promise.

Cross binaries must pass PE closure audit, all commands from the generated
CTest plan and the existing Windows startup/Unicode smoke test.
The retired private live boot-pack workflow is not activated. Native
Windows fallback remains the production path. Cross-host Axmol and vcpkg
ports are experimental: upstream 1kiss does not support Linux as a Win32
build host in this version. Fix failures before switching.
