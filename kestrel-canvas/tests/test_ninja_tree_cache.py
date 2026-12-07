"""Regression tests for content-checked Ninja cache reuse (no compiler needed)."""
import importlib.util
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location("tree_cache", Path(__file__).resolve().parents[1] / "ci" / "ninja_tree_cache.py")
cache = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cache)


class CacheTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        top = Path(self.tmp.name).resolve()
        root = top / "kestrel-canvas"
        build = root / "build"
        ax = root / "external" / "axmol"
        vp = top / "vcpkg"
        for d in (root / "src", root / "tests", ax, vp / "installed" / "x64-windows", top / ".github" / "workflows", build / "bin" / "gclient" / "Release"):
            d.mkdir(parents=True, exist_ok=True)
        self.root = root
        self.ax = ax
        self.build = build
        self.src = root / "src" / "main.cpp"
        self.src.write_text("int main() { return 0; }")
        (root / "CMakeLists.txt").write_text("project(test)")
        (ax / "input.h").write_text("header")
        (vp / "installed" / "x64-windows" / "dep.lib").write_bytes(b"lib")
        for name in ("kestrel-canvas.yml", "kestrel-native-build.yml"):
            (top / ".github" / "workflows" / name).write_text("test")
        subprocess.run(["git", "init", "-q", str(top)], check=True)
        subprocess.run(["git", "-C", str(top), "add", "kestrel-canvas/src/main.cpp", "kestrel-canvas/CMakeLists.txt"], check=True)
        for name in ("build.ninja", "build-Release.ninja", "CTestTestfile.cmake", "bin/gclient/Release/GCLIENT.exe", "bin/gclient/Release/GCLIENT.pdb"):
            (build / name).write_bytes(b"output")
        (build / "CMakeCache.txt").write_text("CMAKE_GENERATOR:INTERNAL=Ninja Multi-Config\n")
        self.patch = patch.multiple(cache, ROOT=root, BUILD=build, MANIFEST=build / ".ci-tree-manifest.json")
        self.patch.start()
        self.addCleanup(self.patch.stop)
        self.env = patch.dict(os.environ, {"VCPKG_INSTALLATION_ROOT": str(vp)})
        self.env.start()
        self.addCleanup(self.env.stop)
        cache.snapshot("toolchain")

    def test_exact_and_changed_source(self):
        old = self.src.stat().st_mtime_ns
        os.utime(self.src, None)
        cache.restore("toolchain")
        self.assertEqual(self.src.stat().st_mtime_ns, old)
        self.src.write_text("int main() { return 1; }")
        cache.restore("toolchain")
        self.assertGreater(self.src.stat().st_mtime_ns, (self.build / "build.ninja").stat().st_mtime_ns)
        self.assertIn("return 1", self.src.read_text())

    def test_dependency_change_fails_closed(self):
        (self.ax / "input.h").write_text("changed")
        with self.assertRaisesRegex(ValueError, "dependency content"):
            cache.restore("toolchain")

    def test_cmake_change_fails_closed(self):
        (self.root / "CMakeLists.txt").write_text("project(changed)")
        with self.assertRaisesRegex(ValueError, "configuration mismatch"):
            cache.restore("toolchain")

    def test_toolchain_change_fails_closed(self):
        with self.assertRaisesRegex(ValueError, "configuration mismatch"):
            cache.restore("different")

    def test_missing_output_fails_closed(self):
        (self.build / "bin/gclient/Release/GCLIENT.pdb").unlink()
        with self.assertRaisesRegex(ValueError, "missing cached build output"):
            cache.restore("toolchain")

    def test_internal_junction_stripped_and_restored(self):
        runtime_axslc = self.build / "runtime" / "axslc"
        runtime_axslc.mkdir(parents=True, exist_ok=True)
        (runtime_axslc / "shader.axslc").write_bytes(b"shader")
        link_path = self.build / "bin" / "gclient" / "Release" / "axslc"
        cache.create_dir_link(link_path, runtime_axslc)
        self.assertTrue(cache.is_dir_link(link_path))

        cache.snapshot("toolchain")
        # Junction must be stripped before actions/cache archives build/
        self.assertFalse(link_path.exists())
        self.assertTrue((runtime_axslc / "shader.axslc").is_file())

        # Restore recreates the internal junction cleanly
        cache.restore("toolchain")
        self.assertTrue(cache.is_dir_link(link_path))
        self.assertTrue((link_path / "shader.axslc").is_file())

    def test_external_junction_fails_closed(self):
        outside = Path(self.tmp.name).resolve() / "outside_dir"
        outside.mkdir(parents=True, exist_ok=True)
        link_path = self.build / "external_link"
        cache.create_dir_link(link_path, outside)
        with self.assertRaisesRegex(ValueError, "unsupported external linked directory"):
            cache.snapshot("toolchain")

    def test_fast_deps_restore_and_missing_dep_fails_closed(self):
        old_mtime = (self.ax / "input.h").stat().st_mtime_ns
        os.utime(self.ax / "input.h", None)
        cache.restore("toolchain", fast_deps=True)
        self.assertEqual((self.ax / "input.h").stat().st_mtime_ns, old_mtime)
        (self.ax / "input.h").unlink()
        with self.assertRaisesRegex(ValueError, "axmol dependency missing"):
            cache.restore("toolchain", fast_deps=True)


if __name__ == "__main__":
    unittest.main()
