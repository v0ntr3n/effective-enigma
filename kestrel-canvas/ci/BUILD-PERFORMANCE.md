# Fast native build and cross-build status

Windows Ninja Multi-Config retains MSVC /O2, full PDBs, CTest, PE audit and
startup smoke. The existing 294 MiB sccache contained 1,188 objects and
measured 229 seconds warm build (100% cache hit; 284 uncacheable PCH calls).
No production features or tests are disabled.

The new main-only Ninja-tree cache stores tested build outputs, PCHs,
libraries and Ninja dependency metadata. Restore is restricted to matching
runner image, compiler/linker, SDK, dependency revisions, absolute checkout
paths and workflow/build configuration. It checks hashes of all tracked
project inputs and Axmol/vcpkg files, and verifies the cached output file
inventory before restoring original timestamps for unchanged inputs. Changed
C/C++ inputs get a newer timestamp, so Ninja still rebuilds their dependency
closure. New/deleted files, changed CMake/proto/config or unknown dependency
state discard the seed and use sccache. No source content is overwritten.
Cache validation failures fall back to the previous build path; a test
failure is never ignored. Cache is saved after the full test and smoke gate.

The optional verify_warm input (or [verify-warm] commit marker) runs a second
full validation on a fresh runner after the first cache save. This is an
actual cross-runner warm-cache measurement, not just a same-process no-op.
The two runs publish distinct artifact names. Ordinary push CI runs once.
Separate kestrel-benchmark.yml is manual only; PCH and Unity variants are
not promoted to production automatically. Bindings remain separate TUs.

The aspirational targets are <=10 seconds warm build step and <=90 seconds
whole native CI, with real tests; report exact and changed-source cases
separately. Cache transfer and verification count toward end-to-end time.
GHCR full cross-build and SDK publication remain license-gated. Package
permissions must be granted in GitHub if denied; no license acceptance or
package permissions have been changed by CI.
