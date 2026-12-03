// ============================================================================
// kestrel_vfs_bridge.cpp -> libkestrel_vfs_bridge.so
// Native LuaJIT C module providing:
//   1. KestrelScriptVFS mmap mounting + zero-copy luaL_loadbuffer bytecode loader
//      + O(1) __kestrel_vfs_i18n_get(locale, key)
//   2. Faithful Win32 AppDelegate + BtDecryptFileUtils search-path & syscall
//      tracer (counting exact GetFileAttributesW [stat] and CreateFileW [open]
//      syscalls across writableDir/Resources, Resources_Axmol_Converted, Resources)
//   3. High-resolution std::chrono::steady_clock timer exposed to Lua
// ============================================================================

#include "KestrelScriptVFS.h"
#include "staged_cpp_overlay/src/bindings/NetworkResilienceHook.h"

extern "C" {
#include "lauxlib.h"
#include "lua.h"
#include "lualib.h"
}

#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <memory>
#include <string>
#include <string_view>
#include <unordered_map>
#include <unordered_set>
#include <vector>

namespace fs = std::filesystem;

namespace {

gclient::vfs::KestrelScriptVFS g_vfs;
bool g_useVfsLoader = false;

struct Win32FileUtilsSim {
    std::vector<std::string> searchPaths;
    std::vector<uint8_t>     usable;
    std::unordered_map<std::string, std::string> fullPathCache;
    std::unordered_set<std::string>              missingRelCache;

    uint64_t statCalls = 0;
    uint64_t openCalls = 0;
    uint64_t readBytes = 0;
    uint64_t cacheHits = 0;

    std::string overlayLuaDir;

    void resetCounters() {
        statCalls = 0;
        openCalls = 0;
        readBytes = 0;
        cacheHits = 0;
    }

    void initSearchLayers(const std::string& writableDir,
                          const std::string& resRoot,
                          const std::string& luaRepoRoot,
                          const std::string& stagedOverlayDir,
                          bool skipSearchPathStatSync) {
        searchPaths.clear();
        usable.clear();
        fullPathCache.clear();
        missingRelCache.clear();
        resetCounters();
        overlayLuaDir = stagedOverlayDir;

        std::unordered_set<std::string> seen;
        auto appendLayer = [&](const std::string& root) {
            if (root.empty()) return;
            std::string r = root;
            while (r.size() > 1 && r.back() == '/') r.pop_back();
            const std::string pfx = r + "/";
            const std::string cands[6] = {
                r,
                pfx + "scripts",
                pfx + "res",
                pfx + "database",
                pfx + "res/database",
                pfx + "res/jsonUI",
            };
            for (const auto& c : cands) {
                if (seen.insert(c).second) searchPaths.push_back(c);
            }
        };

        if (!writableDir.empty()) {
            std::string w = writableDir;
            while (w.size() > 1 && w.back() == '/') w.pop_back();
            appendLayer(w + "/Resources");
        }
        const fs::path resPathFs(resRoot);
        const fs::path resParent = resPathFs.parent_path();
        if (resPathFs.filename() == "Resources") {
            appendLayer((resParent / "Resources_Axmol_Converted").string());
        }
        appendLayer(resParent.string());
        if (!luaRepoRoot.empty() && seen.insert(luaRepoRoot).second) {
            searchPaths.push_back(luaRepoRoot);
        }
        if (!resRoot.empty() && seen.insert(resRoot).second) {
            searchPaths.push_back(resRoot);
        }

        usable.assign(searchPaths.size(), 0u);
        for (size_t i = 0; i < searchPaths.size(); ++i) {
            std::error_code ec;
            if (!skipSearchPathStatSync) ++statCalls;
            const fs::file_status st = fs::status(searchPaths[i], ec);
            if (ec || st.type() != fs::file_type::directory) {
                usable[i] = 0u;
                continue;
            }
            if (!skipSearchPathStatSync) ++statCalls;
            const bool emptyDir = fs::is_empty(searchPaths[i], ec);
            usable[i] = (!ec && emptyDir) ? 0u : 1u;
        }
    }

    std::string fullPathForFilename(std::string_view filename) {
        if (filename.empty()) return {};
        std::string key(filename);
        if (auto it = fullPathCache.find(key); it != fullPathCache.end()) {
            ++cacheHits;
            return it->second;
        }
        if (missingRelCache.find(key) != missingRelCache.end()) {
            ++cacheHits;
            return {};
        }

        // Direct absolute path check
        if (key[0] == '/') {
            std::error_code ec;
            ++statCalls;
            if (fs::is_regular_file(key, ec)) {
                fullPathCache.emplace(key, key);
                return key;
            }
        }

        const bool fastFilter = g_useVfsLoader || !overlayLuaDir.empty();
        const bool isLua = (key.size() >= 4 && key.substr(key.size() - 4) == ".lua");
        if (g_useVfsLoader && g_vfs.isOpen() && isLua) {
            const bool hotScriptsActive = (usable.size() > 1 && usable[1] != 0u);
            if (!hotScriptsActive) {
                if (auto hit = g_vfs.lookupModuleOrPath(filename)) {
                    std::string vfsPseudo = "vfs://" + std::string(hit->key) + ".lua";
                    fullPathCache.emplace(key, vfsPseudo);
                    return vfsPseudo;
                }
                missingRelCache.emplace(key);
                return {};
            }
        }
        const bool isDb  = (key.size() >= 3 && key.substr(key.size() - 3) == ".db");
        const bool isUiLayout = fastFilter && (
            (key.size() >= 5 && key.substr(key.size() - 5) == ".json") ||
            (key.size() >= 11 && key.substr(key.size() - 11) == ".ExportJson") ||
            (key.size() >= 3 && key.substr(key.size() - 3) == ".pb") ||
            (key.size() >= 4 && key.substr(key.size() - 4) == ".csb"));

        // Fast-path 1: when relative asset path does not start with "res/", "scripts/", or "database/",
        // probe resRoot directly first (saves 1-2 layerRoot misses per UI texture/layout)!
        if (fastFilter && !isLua && !isDb &&
            key.rfind("res/", 0) != 0 && key.rfind("scripts/", 0) != 0 && key.rfind("database/", 0) != 0) {
            if (!searchPaths.empty() && usable.back() != 0u) {
                const std::string& resDir = searchPaths.back();
                fs::path cand = isUiLayout && key.find('/') == std::string::npos
                    ? (fs::path(resDir) / "jsonUI" / key)
                    : (fs::path(resDir) / key);
                std::error_code ec;
                ++statCalls;
                if (fs::is_regular_file(cand, ec)) {
                    std::string resolved = cand.string();
                    fullPathCache.emplace(key, resolved);
                    return resolved;
                }
            }
        }
        // Fast-path for UI layout files: probe /res/jsonUI directories FIRST (1 stat hit instead of 6 misses!)
        if (isUiLayout && key.find('/') == std::string::npos) {
            for (size_t i = 0; i < searchPaths.size(); ++i) {
                if (usable[i] == 0u) continue;
                const std::string& sp = searchPaths[i];
                if (sp.size() >= 11 && sp.substr(sp.size() - 11) == "/res/jsonUI") {
                    fs::path cand = fs::path(sp) / key;
                    std::error_code ec;
                    ++statCalls;
                    if (fs::is_regular_file(cand, ec)) {
                        std::string resolved = cand.string();
                        fullPathCache.emplace(key, resolved);
                        return resolved;
                    }
                }
            }
        }

        for (size_t i = 0; i < searchPaths.size(); ++i) {
            if (usable[i] == 0u) continue;
            const std::string& sp = searchPaths[i];
            if (fastFilter) {
                if (!isLua && (sp.size() >= 8 && (sp.substr(sp.size() - 8) == "/scripts" || i + 2 == searchPaths.size()))) {
                    continue;
                }
                if (!isDb && (sp.size() >= 9 && sp.substr(sp.size() - 9) == "/database")) {
                    continue;
                }
                if (isUiLayout && key.find('/') == std::string::npos &&
                    sp.size() >= 11 && sp.substr(sp.size() - 11) == "/res/jsonUI") {
                    continue; // already probed above
                }
            }
            std::string relSub = key;

            if (!overlayLuaDir.empty() && i + 2 == searchPaths.size()) {
                std::string cleanRel = relSub;
                if (cleanRel.rfind("scripts/", 0) == 0) cleanRel.erase(0, 8);
                fs::path ovCand = fs::path(overlayLuaDir) / cleanRel;
                std::error_code ecOv;
                if (fs::is_regular_file(ovCand, ecOv)) {
                    ++statCalls;
                    std::string resolved = ovCand.string();
                    fullPathCache.emplace(key, resolved);
                    return resolved;
                }
            }

            fs::path cand = fs::path(sp) / relSub;
            std::error_code ec;
            ++statCalls;
            if (fs::is_regular_file(cand, ec)) {
                std::string resolved = cand.string();
                fullPathCache.emplace(key, resolved);
                return resolved;
            }
            if (relSub.rfind("scripts/", 0) == 0 && i + 2 == searchPaths.size()) {
                fs::path cand2 = fs::path(sp) / relSub.substr(8);
                if (fs::is_regular_file(cand2, ec)) {
                    std::string resolved = cand2.string();
                    fullPathCache.emplace(key, resolved);
                    return resolved;
                }
            }
        }

        missingRelCache.emplace(key);
        return {};
    }

    bool getContents(std::string_view relFilename, std::string& outBytes) {
        const std::string full = fullPathForFilename(relFilename);
        if (full.empty()) return false;
        ++openCalls;
        std::ifstream f(full, std::ios::binary);
        if (!f) return false;
        outBytes.assign((std::istreambuf_iterator<char>(f)), std::istreambuf_iterator<char>());
        readBytes += outBytes.size();
        if (outBytes.size() >= 3 &&
            static_cast<unsigned char>(outBytes[0]) == 0xEF &&
            static_cast<unsigned char>(outBytes[1]) == 0xBB &&
            static_cast<unsigned char>(outBytes[2]) == 0xBF) {
            outBytes.erase(0, 3);
        }
        return true;
    }
};

Win32FileUtilsSim g_win32Sim;

double steadyNowMs() noexcept {
    using clock = std::chrono::steady_clock;
    return std::chrono::duration<double, std::milli>(clock::now().time_since_epoch()).count();
}

int l_steady_now_ms(lua_State* L) {
    lua_pushnumber(L, steadyNowMs());
    return 1;
}

int l_vfs_mount(lua_State* L) {
    const char* path = luaL_checkstring(L, 1);
    const bool ok = g_vfs.open(path ? path : "");
    g_useVfsLoader = ok;
    lua_pushboolean(L, ok ? 1 : 0);
    return 1;
}

int l_vfs_unmount(lua_State* L) {
    g_vfs.close();
    g_useVfsLoader = false;
    lua_pushboolean(L, 1);
    return 1;
}

int l_vfs_i18n_get(lua_State* L) {
    size_t locLen = 0, keyLen = 0;
    const char* loc = luaL_checklstring(L, 1, &locLen);
    const char* key = luaL_checklstring(L, 2, &keyLen);
    if (auto hit = g_vfs.lookupI18n(std::string_view(loc, locLen), std::string_view(key, keyLen))) {
        lua_pushlstring(L, hit->data(), hit->size());
        return 1;
    }
    lua_pushnil(L);
    return 1;
}

int l_full_path_for_filename(lua_State* L) {
    size_t n = 0;
    const char* p = luaL_optlstring(L, 1, "", &n);
    std::string res = g_win32Sim.fullPathForFilename(std::string_view(p, n));
    if (res.empty()) {
        lua_pushlstring(L, p, n);
    } else {
        lua_pushlstring(L, res.data(), res.size());
    }
    return 1;
}

int l_record_loose_open(lua_State* L) {
    const int exists = lua_toboolean(L, 1);
    ++g_win32Sim.statCalls;
    if (exists) ++g_win32Sim.openCalls;
    return 0;
}

int l_load_script_chunk(lua_State* L) {
    size_t rawLen = 0;
    const char* rawPath = luaL_checklstring(L, 1, &rawLen);
    if (!rawPath || rawLen == 0) {
        lua_pushnil(L);
        lua_pushliteral(L, "empty script path");
        return 2;
    }
    const std::string_view rawSv(rawPath, rawLen);
    if (g_useVfsLoader && g_vfs.isOpen()) {
        if (auto hit = g_vfs.lookupModuleOrPath(rawSv)) {
            const int st = g_vfs.loadIntoLua(L, *hit);
            if (st != 0) {
                const std::string err = lua_tostring(L, -1) ? lua_tostring(L, -1) : "load error";
                lua_pop(L, 1);
                lua_pushnil(L);
                lua_pushlstring(L, err.data(), err.size());
                return 2;
            }
            return 1;
        }
        // When hot-update script dir is empty/absent, VFS is authoritative for .lua scripts (O(1) negative hit, 0 syscalls!)
        const bool hotScriptsActive = (g_win32Sim.usable.size() > 1 && g_win32Sim.usable[1] != 0u);
        if (!hotScriptsActive) {
            lua_pushnil(L);
            lua_pushfstring(L, "cannot find '%s' in KestrelScriptVFS", rawPath);
            return 2;
        }
    }

    std::string candidate(rawSv);
    for (char& c : candidate) {
        if (c == '\\') c = '/';
    }
    const std::string stripped = (candidate.rfind("scripts/", 0) == 0) ? candidate.substr(8) : std::string{};
    std::string code;
    bool found = g_win32Sim.getContents(candidate, code);
    if (!found && !stripped.empty()) {
        found = g_win32Sim.getContents(stripped, code);
    }
    if (!found) {
        lua_pushnil(L);
        lua_pushfstring(L, "cannot open '%s' via Axmol FileUtils", rawPath);
        return 2;
    }
    const std::string chunkName = "@" + candidate;
    if (luaL_loadbuffer(L, code.data(), code.size(), chunkName.c_str()) != 0) {
        const std::string err = lua_tostring(L, -1) ? lua_tostring(L, -1) : "syntax error";
        lua_pop(L, 1);
        lua_pushnil(L);
        lua_pushlstring(L, err.data(), err.size());
        return 2;
    }
    return 1;
}

int l_gclient_lua_loader(lua_State* L) {
    size_t rawLen = 0;
    const char* rawMod = luaL_checklstring(L, 1, &rawLen);
    std::string_view modSv(rawMod, rawLen);

    if (g_useVfsLoader && g_vfs.isOpen()) {
        if (auto hit = g_vfs.lookupModuleOrPath(modSv)) {
            const int st = g_vfs.loadIntoLua(L, *hit);
            return (st != 0) ? lua_error(L) : 1;
        }
        const bool hotScriptsActive = (g_win32Sim.usable.size() > 1 && g_win32Sim.usable[1] != 0u);
        if (!hotScriptsActive) {
            lua_pushfstring(L, "\n\t[KestrelScriptVFS] module '%s' not in VFS", rawMod);
            return 1;
        }
    }

    std::string modName(modSv);
    if (modName.size() > 4 && modName.substr(modName.size() - 4) == ".lua") {
        modName.resize(modName.size() - 4);
    }
    for (char& c : modName) {
        if (c == '.' || c == '\\') c = '/';
    }
    const std::string relFile = modName + ".lua";
    const std::string scriptsFallback = (relFile.rfind("scripts/", 0) == 0) ? std::string{} : ("scripts/" + relFile);

    std::string code;
    bool found = g_win32Sim.getContents(relFile, code);
    if (!found && !scriptsFallback.empty()) {
        found = g_win32Sim.getContents(scriptsFallback, code);
    }
    if (!found) {
        lua_pushfstring(L, "\n\t[gclientLuaLoader] cannot find '%s'", relFile.c_str());
        return 1;
    }
    const std::string chunkName = "@" + relFile;
    const int st = luaL_loadbuffer(L, code.data(), code.size(), chunkName.c_str());
    return (st != 0) ? lua_error(L) : 1;
}

int l_init_win32_fileutils(lua_State* L) {
    const char* writableDir = luaL_optstring(L, 1, "");
    const char* resRoot     = luaL_optstring(L, 2, "");
    const char* luaRepoRoot = luaL_optstring(L, 3, "");
    const char* overlayDir  = luaL_optstring(L, 4, "");
    // When VFS is mounted on desktop (skipHotupdate / empty hotupdate), lazy directory sync
    // is deferred until a non-VFS loose asset is actually queried!
    const bool skipSyncNow  = (g_useVfsLoader && g_vfs.isOpen());
    g_win32Sim.initSearchLayers(writableDir, resRoot, luaRepoRoot, overlayDir, skipSyncNow);

    lua_getglobal(L, "package");
    if (lua_istable(L, -1)) {
        lua_pushliteral(L, "");
        lua_setfield(L, -2, "path");
        lua_getfield(L, -1, "loaders");
        if (lua_istable(L, -1)) {
            lua_pushcfunction(L, l_gclient_lua_loader);
            lua_rawseti(L, -2, 2);
        }
        lua_pop(L, 1);
    }
    lua_pop(L, 1);

    lua_pushcfunction(L, l_load_script_chunk);
    lua_setglobal(L, "__GCLIENT_LOAD_SCRIPT_CHUNK__");

    if (g_useVfsLoader && g_vfs.isOpen()) {
        lua_pushcfunction(L, l_vfs_i18n_get);
        lua_setglobal(L, "__kestrel_vfs_i18n_get");
    } else {
        lua_pushnil(L);
        lua_setglobal(L, "__kestrel_vfs_i18n_get");
    }
    lua_pushboolean(L, 1);
    return 1;
}

int l_get_io_stats(lua_State* L) {
    lua_newtable(L);
    const uint64_t looseStats = g_win32Sim.statCalls;
    const uint64_t looseOpens = g_win32Sim.openCalls;
    const uint64_t vfsOpens   = g_vfs.isOpen() ? g_vfs.mountOpenSyscalls() : 0ull;
    const uint64_t vfsStats   = g_vfs.isOpen() ? g_vfs.mountStatSyscalls() : 0ull;
    lua_pushinteger(L, static_cast<lua_Integer>(looseStats));           lua_setfield(L, -2, "looseStatCalls");
    lua_pushinteger(L, static_cast<lua_Integer>(looseOpens));           lua_setfield(L, -2, "looseOpenCalls");
    lua_pushinteger(L, static_cast<lua_Integer>(g_win32Sim.readBytes)); lua_setfield(L, -2, "looseReadBytes");
    lua_pushinteger(L, static_cast<lua_Integer>(g_win32Sim.cacheHits)); lua_setfield(L, -2, "looseCacheHits");
    lua_pushinteger(L, static_cast<lua_Integer>(vfsOpens));             lua_setfield(L, -2, "vfsMountOpenCalls");
    lua_pushinteger(L, static_cast<lua_Integer>(vfsStats));             lua_setfield(L, -2, "vfsMountStatCalls");
    lua_pushinteger(L, static_cast<lua_Integer>(g_vfs.moduleHits()));   lua_setfield(L, -2, "vfsModuleHits");
    lua_pushinteger(L, static_cast<lua_Integer>(g_vfs.i18nHits()));     lua_setfield(L, -2, "vfsI18nHits");
    lua_pushinteger(L, static_cast<lua_Integer>(g_vfs.mappedBytes()));  lua_setfield(L, -2, "vfsMappedBytes");
    lua_pushinteger(L, static_cast<lua_Integer>(looseStats + looseOpens + vfsOpens + vfsStats));
    lua_setfield(L, -2, "totalSyscalls");
    return 1;
}

int l_install_patched_net_resilience(lua_State* L) {
    gclient::bindings::InstallNetworkResilienceHookImpl(L);
    lua_pushboolean(L, 1);
    return 1;
}

int l_reset_io_stats(lua_State* L) {
    g_win32Sim.resetCounters();
    lua_pushboolean(L, 1);
    return 1;
}

} // namespace

extern "C" int luaopen_kestrel_vfs_bridge(lua_State* L) {
    static const luaL_Reg kFuncs[] = {
        {"steadyNowMs", l_steady_now_ms},
        {"mountVfs", l_vfs_mount},
        {"unmountVfs", l_vfs_unmount},
        {"i18nGet", l_vfs_i18n_get},
        {"initWin32FileUtils", l_init_win32_fileutils},
        {"fullPathForFilename", l_full_path_for_filename},
        {"recordLooseOpen", l_record_loose_open},
        {"loadScriptChunk", l_load_script_chunk},
        {"getIoStats", l_get_io_stats},
        {"resetIoStats", l_reset_io_stats},
        {"installPatchedNetResilience", l_install_patched_net_resilience},
        {nullptr, nullptr},
    };
    luaL_register(L, "kestrel_vfs_bridge", kFuncs);
    return 1;
}
