# Fast native build and cross-build status

Native Windows uses Ninja Multi-Config with MSVC and sccache by default.
Object cache includes compiled Axmol, extension and client objects, keyed
by compiler, Windows SDK, Axmol commit, vcpkg revision and source commit.
Sccache checks compilation inputs itself. The cache is saved before tests
so a failed regression does not discard successful compilation.
The original Visual Studio generator is an automatic configure/build
fallback (not a test-failure fallback) and a manual native_vs option.
Release /O2 and final PDB /DEBUG:FULL remain unchanged.

PCH and Unity are independent opt-in CMake flags on application modules only.
MSVC PCH is not cacheable by sccache 0.10, so the optional benchmark disables
the compiler cache and compares clean baseline, PCH and Unity builds and
all CTest tests. A failing variant is reported, never promoted. The default
production build does not use either experiment. See workflow_dispatch
benchmark=true and kestrel-build-performance artifact.

GHCR: package settings require effective-enigma under Manage Actions access
with Write permission, or inherited access from the linked repository.
The connector has no package-admin action. The workflow still validates its
local tooling image if publication is denied, and full cross-build can
recreate tooling locally. Explicit reviewed SDK publication remains a hard
failure without registry access. No package permissions have been changed.

Full cross-build and SDK publication remain operator license-gated.
