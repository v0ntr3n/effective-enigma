#include "bindings/NetworkResilienceHook.h"

#include "common/KestrelUtf8.h"
#include "diagnostics/UiDevToolsServer.h"

#if !defined(GCLIENT_STANDALONE_BUILD)
#include "compat/Axmol226Compat.h"
#endif

extern "C" {
#include "lauxlib.h"
#include "lua.h"
}

#include <filesystem>
#include <string>
#include <vector>

namespace gclient::bindings {

namespace {

void logNetResilienceError(lua_State* L, const char* fmt, const char* detail) {
    if (!L) return;
    lua_getglobal(L, "CCLuaLog");
    if (lua_isfunction(L, -1)) {
        lua_pushfstring(L, fmt, detail ? detail : "(null)");
        if (lua_pcall(L, 1, 0, 0) != 0) lua_pop(L, 1);
    } else {
        lua_pop(L, 1);
    }
}

bool executeLoadedScript(lua_State* L, const std::string& src, const std::string& chunkName) {
    if (src.empty()) return false;
    const int savedTop = lua_gettop(L);
    if (luaL_loadbuffer(L, src.data(), src.size(), chunkName.c_str()) != 0) {
        logNetResilienceError(L, "[NetResilience] Hook load error: %s", lua_tostring(L, -1));
        lua_settop(L, savedTop);
        return false;
    }
    if (lua_pcall(L, 0, 0, 0) != 0) {
        logNetResilienceError(L, "[NetResilience] Hook bootstrap error: %s", lua_tostring(L, -1));
        lua_settop(L, savedTop);
        return false;
    }
    lua_settop(L, savedTop);
    return true;
}

bool tryLoadFromHostFilesystem(lua_State* L) {
    namespace fs = std::filesystem;

    std::vector<fs::path> candidates;
    if (const std::string envPath = gclient::utf8::readEnvUtf8("GCLIENT_NETWORK_RESILIENCE_LUA"); !envPath.empty()) {
        candidates.push_back(gclient::utf8::utf8ToFsPath(envPath));
    }

    static constexpr const char* kRelCandidates[] = {
        "scripts/bootstrap/NetworkResilience.lua",
        "bootstrap/NetworkResilience.lua",
        "Resources/scripts/bootstrap/NetworkResilience.lua",
        "lua_scripts/bootstrap/NetworkResilience.lua",
    };

    std::error_code ec;
    fs::path        cur = fs::current_path(ec);
    for (int depth = 0; !ec && depth <= 4 && !cur.empty(); ++depth) {
        for (const char* rel : kRelCandidates) {
            candidates.push_back(cur / gclient::utf8::utf8ToFsPath(rel));
        }
        const fs::path parent = cur.parent_path();
        if (parent == cur) break;
        cur = parent;
    }

    // Fallback for standalone CTest running out-of-tree: resolve relative to this source file
    // (<repo>/kestrel-canvas/src/bindings/NetworkResilienceHook.cpp -> <repo>/lua_scripts/bootstrap/NetworkResilience.lua).
    fs::path srcDir = gclient::utf8::utf8ToFsPath(__FILE__).parent_path();
    for (int up = 0; up < 4 && !srcDir.empty(); ++up) {
        const fs::path parent = srcDir.parent_path();
        if (parent == srcDir) break;
        srcDir = parent;
        candidates.push_back(srcDir / "lua_scripts" / "bootstrap" / "NetworkResilience.lua");
    }

    for (const fs::path& cand : candidates) {
        std::string src;
        if (!gclient::utf8::readFileBytes(cand, src) || src.empty()) continue;
        const std::string chunkName = "@" + gclient::utf8::fsPathToUtf8(cand);
        return executeLoadedScript(L, src, chunkName);
    }
    return false;
}

void installInFlightNetHelpers(lua_State* L) {
    if (!L) return;
    lua_pushcfunction(L, [](lua_State* s) -> int {
        const int delta = static_cast<int>(luaL_optinteger(s, 1, 1));
        gclient::diagnostics::InFlightTracker::instance().increment(
            gclient::diagnostics::InFlightChannel::Network, delta);
        return 0;
    });
    lua_setglobal(L, "__KESTREL_INFLIGHT_NET_INC__");

    lua_pushcfunction(L, [](lua_State* s) -> int {
        const int delta = static_cast<int>(luaL_optinteger(s, 1, 1));
        gclient::diagnostics::InFlightTracker::instance().decrement(
            gclient::diagnostics::InFlightChannel::Network, delta);
        return 0;
    });
    lua_setglobal(L, "__KESTREL_INFLIGHT_NET_DEC__");
}

} // namespace

void InstallNetworkResilienceHookImpl(lua_State* L) {
    if (L == nullptr) return;
    installInFlightNetHelpers(L);
    gclient::diagnostics::InFlightTracker::ScopedGuard netGuard(
        gclient::diagnostics::InFlightChannel::Network);

    const int savedTop = lua_gettop(L);
    lua_getglobal(L, "__gclient_apply_net_resilience_sweep");
    if (lua_isfunction(L, -1)) {
        if (lua_pcall(L, 0, 0, 0) != 0) {
            logNetResilienceError(L, "[NetResilience] Hook sweep error: %s", lua_tostring(L, -1));
        }
        lua_settop(L, savedTop);
        return;
    }
    lua_settop(L, savedTop);

#if !defined(GCLIENT_STANDALONE_BUILD)
    if (auto* fu = ax::FileUtils::getInstance()) {
        static constexpr const char* kVfsCandidates[] = {
            "scripts/bootstrap/NetworkResilience.lua",
            "bootstrap/NetworkResilience.lua",
            "Resources/scripts/bootstrap/NetworkResilience.lua",
            "lua_scripts/bootstrap/NetworkResilience.lua",
        };
        for (const char* rel : kVfsCandidates) {
            if (!fu->isFileExist(rel)) continue;
            const std::string src = fu->getStringFromFile(rel);
            if (src.empty()) continue;
            executeLoadedScript(L, src, std::string("@") + rel);
            return;
        }
    }
#endif

    tryLoadFromHostFilesystem(L);
}

} // namespace gclient::bindings
