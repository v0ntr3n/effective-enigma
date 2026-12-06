# Monorepo CI

Root workflows are active; nested workflows are standalone-project copies.
Rust CI runs Clippy, all workspace tests and 100 Windows TCP stress iterations.
CI binaries use the dev profile with debug info disabled. For optimized
production artifacts, dispatch with production=true or push a gserver-v* tag.
The existing release profile is unchanged. Nothing is published automatically.
The Axmol Win64 workflow keeps CMake, CTest, PE audit and smoke tests, caches
vcpkg by revision/package set and Axmol separately. Both workflows filter paths
and cancel superseded runs. No private boot pack or credentials are used.
Compare step timings across cold and warm runs before claiming speedups.
