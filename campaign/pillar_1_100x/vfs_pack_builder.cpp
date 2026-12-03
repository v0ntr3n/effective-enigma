// ============================================================================
// vfs_pack_builder.cpp
// Builds kestrel_scripts.vfs:
//   - Packs all .lua modules (with optional staged overlay) as line-preserving
//     LuaJIT 2.1 precompiled bytecode with O(1) 64-bit FNV-1a open-addressed index
//   - Extracts all i18n/*/Properties.lua dictionaries into an O(1) mmap string table
// ============================================================================

#include "KestrelScriptVFS.h"

extern "C" {
#include "lauxlib.h"
#include "lua.h"
#include "lualib.h"
}

#include <algorithm>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <map>
#include <string>
#include <unordered_map>
#include <vector>

namespace fs = std::filesystem;
using namespace gclient::vfs;

namespace {

struct RawModule {
    std::string key;        // e.g. "bootstrap/Bootstrap"
    std::string chunkName;  // e.g. "@bootstrap/Bootstrap.lua"
    std::string sourcePath;
    std::vector<char> bytecode;
};

struct RawI18nEntry {
    std::string locale;
    std::string key;
    std::string val;
};

int dumpWriter(lua_State*, const void* p, size_t sz, void* ud) {
    auto* out = static_cast<std::vector<char>*>(ud);
    const char* bytes = static_cast<const char*>(p);
    out->insert(out->end(), bytes, bytes + sz);
    return 0;
}

uint32_t nextPow2AtLeast(uint32_t n) {
    uint32_t p = 16u;
    while (p < n) p <<= 1u;
    return p;
}

bool readFileBytes(const fs::path& p, std::string& out) {
    std::ifstream f(p, std::ios::binary);
    if (!f) return false;
    out.assign((std::istreambuf_iterator<char>(f)), std::istreambuf_iterator<char>());
    if (out.size() >= 3 &&
        static_cast<unsigned char>(out[0]) == 0xEF &&
        static_cast<unsigned char>(out[1]) == 0xBB &&
        static_cast<unsigned char>(out[2]) == 0xBF) {
        out.erase(0, 3);
    }
    return true;
}

void extractLocaleFile(const std::string& localeName, const fs::path& propFile, std::vector<RawI18nEntry>& outEntries) {
    std::string src;
    if (!readFileBytes(propFile, src)) return;

    lua_State* L = luaL_newstate();
    luaL_openlibs(L);
    // Provide minimal module(..., package.seeall) shim to capture Properties.m cleanly
    const char* kShim = R"LUA(
        package.seeall = function(t) setmetatable(t, { __index = _G }) end
    )LUA";
    if (luaL_dostring(L, kShim) != 0) {
        lua_close(L);
        return;
    }
    std::string modName = "i18n." + localeName + ".Properties";
    std::string chunk = "@i18n/" + localeName + "/Properties.lua";
    if (luaL_loadbuffer(L, src.data(), src.size(), chunk.c_str()) == 0) {
        lua_pushstring(L, modName.c_str());
        if (lua_pcall(L, 1, 1, 0) == 0) {
            lua_getglobal(L, "i18n");
            if (lua_istable(L, -1)) {
                lua_getfield(L, -1, localeName.c_str());
                if (lua_istable(L, -1)) {
                    lua_getfield(L, -1, "Properties");
                    if (lua_istable(L, -1)) {
                        lua_getfield(L, -1, "m");
                        if (lua_istable(L, -1)) {
                            std::map<std::string, std::string> sortedKv;
                            lua_pushnil(L);
                            while (lua_next(L, -2) != 0) {
                                if (lua_type(L, -2) == LUA_TSTRING && lua_type(L, -1) == LUA_TSTRING) {
                                    size_t klen = 0, vlen = 0;
                                    const char* kp = lua_tolstring(L, -2, &klen);
                                    const char* vp = lua_tolstring(L, -1, &vlen);
                                    sortedKv[std::string(kp, klen)] = std::string(vp, vlen);
                                }
                                lua_pop(L, 1);
                            }
                            for (auto& [k, v] : sortedKv) {
                                outEntries.push_back(RawI18nEntry{localeName, k, v});
                            }
                        }
                    }
                }
            }
        }
    }
    lua_close(L);
}

} // namespace

int main(int argc, char** argv) {
    if (argc < 3) {
        std::fprintf(stderr, "Usage: %s <base_lua_scripts_dir> <out_vfs_file> [overlay_lua_dir]\n", argv[0]);
        return 2;
    }
    const auto t0 = std::chrono::steady_clock::now();
    const fs::path baseDir = argv[1];
    const fs::path outVfs  = argv[2];
    const fs::path overlayDir = (argc >= 4) ? fs::path(argv[3]) : fs::path{};

    // Collect relative .lua paths -> resolved file path (overlay wins over baseDir)
    std::map<std::string, fs::path> relToFull;
    auto scanTree = [&](const fs::path& root) {
        if (root.empty() || !fs::exists(root)) return;
        for (const auto& de : fs::recursive_directory_iterator(root)) {
            if (!de.is_regular_file()) continue;
            const fs::path p = de.path();
            if (p.extension() != ".lua") continue;
            std::string rel = fs::relative(p, root).generic_string();
            if (rel.rfind(".git/", 0) == 0) continue;
            relToFull[rel] = p;
        }
    };
    scanTree(baseDir);
    if (!overlayDir.empty()) {
        scanTree(overlayDir);
    }

    lua_State* L = luaL_newstate();
    if (!L) return 1;

    std::vector<RawModule> modules;
    modules.reserve(relToFull.size());
    size_t rawSourceBytes = 0;
    size_t totalBytecodeBytes = 0;

    for (const auto& [rel, fullPath] : relToFull) {
        std::string src;
        if (!readFileBytes(fullPath, src)) {
            std::fprintf(stderr, "Failed to read %s\n", fullPath.string().c_str());
            lua_close(L);
            return 1;
        }
        rawSourceBytes += src.size();

        char keyBuf[512];
        size_t klen = normalizeModuleKeyToBuf(rel, keyBuf, sizeof(keyBuf), false);
        std::string key(keyBuf, klen);
        std::string chunkName = "@" + rel;

        if (luaL_loadbuffer(L, src.data(), src.size(), chunkName.c_str()) != 0) {
            std::fprintf(stderr, "Syntax error compiling %s: %s\n",
                         rel.c_str(), lua_tostring(L, -1));
            lua_close(L);
            return 1;
        }
        std::vector<char> bc;
        bc.reserve(src.size());
        // strip=0 preserves exact source line debug info for __G__TRACKBACK__!
        if (lua_dump(L, dumpWriter, &bc) != 0) {
            std::fprintf(stderr, "lua_dump failed for %s\n", rel.c_str());
            lua_close(L);
            return 1;
        }
        lua_pop(L, 1);
        totalBytecodeBytes += bc.size();
        modules.push_back(RawModule{std::move(key), std::move(chunkName), fullPath.string(), std::move(bc)});
    }
    lua_close(L);

    // Extract i18n/*/Properties.lua dictionaries
    std::vector<RawI18nEntry> i18nEntries;
    const fs::path i18nDir = baseDir / "i18n";
    if (fs::is_directory(i18nDir)) {
        for (const auto& de : fs::directory_iterator(i18nDir)) {
            if (!de.is_directory()) continue;
            std::string loc = de.path().filename().string();
            fs::path prop = de.path() / "Properties.lua";
            if (!overlayDir.empty() && fs::is_regular_file(overlayDir / "i18n" / loc / "Properties.lua")) {
                prop = overlayDir / "i18n" / loc / "Properties.lua";
            }
            if (fs::is_regular_file(prop)) {
                extractLocaleFile(loc, prop, i18nEntries);
            }
        }
    }

    const uint32_t modBucketCount = nextPow2AtLeast(static_cast<uint32_t>(modules.size() * 2u + 16u));
    const uint32_t i18nBucketCount = i18nEntries.empty()
        ? 16u
        : nextPow2AtLeast(static_cast<uint32_t>(i18nEntries.size() * 2u + 16u));

    std::vector<VfsModuleBucket> modBuckets(modBucketCount);
    std::memset(modBuckets.data(), 0, modBuckets.size() * sizeof(VfsModuleBucket));

    std::vector<VfsI18nBucket> i18nBuckets(i18nBucketCount);
    std::memset(i18nBuckets.data(), 0, i18nBuckets.size() * sizeof(VfsI18nBucket));

    const uint64_t modBucketsOff  = sizeof(VfsHeader);
    const uint64_t i18nBucketsOff = modBucketsOff + static_cast<uint64_t>(modBucketCount) * sizeof(VfsModuleBucket);
    const uint64_t blobBaseOff    = i18nBucketsOff + static_cast<uint64_t>(i18nBucketCount) * sizeof(VfsI18nBucket);

    std::vector<char> blob;
    blob.reserve(totalBytecodeBytes + i18nEntries.size() * 48u + modules.size() * 64u);

    auto appendBlob = [&](const char* ptr, size_t len, bool nulTerminate) -> uint32_t {
        const uint32_t absOff = static_cast<uint32_t>(blobBaseOff + blob.size());
        blob.insert(blob.end(), ptr, ptr + len);
        if (nulTerminate) blob.push_back('\0');
        return absOff;
    };

    // Intern common locale strings once
    std::unordered_map<std::string, uint32_t> internPool;
    auto internStr = [&](const std::string& s) -> uint32_t {
        auto it = internPool.find(s);
        if (it != internPool.end()) return it->second;
        uint32_t off = appendBlob(s.data(), s.size(), true);
        internPool.emplace(s, off);
        return off;
    };

    const uint32_t modMask = modBucketCount - 1u;
    for (const auto& m : modules) {
        const uint64_t h = fnv1a64(m.key);
        uint32_t idx = static_cast<uint32_t>(h) & modMask;
        while (modBuckets[idx].hash != 0ull) {
            idx = (idx + 1u) & modMask;
        }
        modBuckets[idx].hash     = h;
        modBuckets[idx].keyOff   = appendBlob(m.key.data(), m.key.size(), true);
        modBuckets[idx].keyLen   = static_cast<uint32_t>(m.key.size());
        modBuckets[idx].chunkOff = appendBlob(m.chunkName.data(), m.chunkName.size(), true);
        modBuckets[idx].chunkLen = static_cast<uint32_t>(m.chunkName.size());
        // Align bytecode to 4 bytes
        while (((blobBaseOff + blob.size()) & 3ull) != 0ull) blob.push_back('\0');
        modBuckets[idx].dataOff  = appendBlob(m.bytecode.data(), m.bytecode.size(), false);
        modBuckets[idx].dataLen  = static_cast<uint32_t>(m.bytecode.size());
    }

    const uint32_t i18nMask = i18nBucketCount - 1u;
    for (const auto& e : i18nEntries) {
        const uint64_t h = fnv1a64Pair(e.locale, e.key);
        uint32_t idx = static_cast<uint32_t>(h) & i18nMask;
        while (i18nBuckets[idx].hash != 0ull) {
            idx = (idx + 1u) & i18nMask;
        }
        i18nBuckets[idx].hash     = h;
        i18nBuckets[idx].locOff   = internStr(e.locale);
        i18nBuckets[idx].locLen   = static_cast<uint16_t>(e.locale.size());
        i18nBuckets[idx].reserved = 0;
        i18nBuckets[idx].keyOff   = internStr(e.key);
        i18nBuckets[idx].keyLen   = static_cast<uint32_t>(e.key.size());
        i18nBuckets[idx].valOff   = appendBlob(e.val.data(), e.val.size(), true);
        i18nBuckets[idx].valLen   = static_cast<uint32_t>(e.val.size());
    }

    VfsHeader hdr{};
    std::memcpy(hdr.magic, kVfsMagic, 8);
    hdr.version           = kVfsVersion;
    hdr.flags             = 1u; // precompiled LuaJIT 2.1 bytecode + line info
    hdr.modBucketCount    = modBucketCount;
    hdr.modEntryCount     = static_cast<uint32_t>(modules.size());
    hdr.i18nBucketCount   = i18nBucketCount;
    hdr.i18nEntryCount    = static_cast<uint32_t>(i18nEntries.size());
    hdr.modBucketsOffset  = modBucketsOff;
    hdr.i18nBucketsOffset = i18nBucketsOff;
    hdr.blobOffset        = blobBaseOff;
    hdr.totalBytes        = blobBaseOff + blob.size();

    std::ofstream out(outVfs, std::ios::binary | std::ios::trunc);
    if (!out) {
        std::fprintf(stderr, "Failed to open output VFS file %s\n", outVfs.string().c_str());
        return 1;
    }
    out.write(reinterpret_cast<const char*>(&hdr), sizeof(hdr));
    out.write(reinterpret_cast<const char*>(modBuckets.data()), modBuckets.size() * sizeof(VfsModuleBucket));
    out.write(reinterpret_cast<const char*>(i18nBuckets.data()), i18nBuckets.size() * sizeof(VfsI18nBucket));
    out.write(blob.data(), static_cast<std::streamsize>(blob.size()));
    out.close();

    // Smoke-verify mmap readback immediately!
    KestrelScriptVFS verifyVfs;
    if (!verifyVfs.open(outVfs.string())) {
        std::fprintf(stderr, "FATAL: VFS verification open failed!\n");
        return 1;
    }
    auto hitMain = verifyVfs.lookupModuleOrPath("scripts/main.lua");
    auto hitBoot = verifyVfs.lookupModuleOrPath("bootstrap.Bootstrap");
    auto hitLang = verifyVfs.lookupI18n("zh_CN", "ok");
    if (!hitMain || !hitBoot || !hitLang) {
        std::fprintf(stderr, "FATAL: VFS smoke lookup failed (main=%d boot=%d lang=%d)\n",
                     hitMain.has_value(), hitBoot.has_value(), hitLang.has_value());
        return 1;
    }

    const double buildMs = std::chrono::duration<double, std::milli>(
        std::chrono::steady_clock::now() - t0).count();
    std::printf("[vfs_pack_builder] Built %s in %.2f ms | modules=%u (src=%.2f MiB -> bc=%.2f MiB) | "
                "i18n_entries=%u | total_vfs=%.2f MiB\n",
                outVfs.string().c_str(),
                buildMs,
                hdr.modEntryCount,
                rawSourceBytes / (1024.0 * 1024.0),
                totalBytecodeBytes / (1024.0 * 1024.0),
                hdr.i18nEntryCount,
                hdr.totalBytes / (1024.0 * 1024.0));
    return 0;
}
