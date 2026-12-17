// ============================================================================
// Game Client Axmol v2.11.5 Port — AppDelegate Implementation
// ============================================================================

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <winsock2.h>
#include <windows.h>
#endif

#include "AppDelegate.h"
#include "common/KestrelJson.h"

#include "CCLuaEngine.h"
#include "SimpleAudioEngine.h"
#include "lua-bindings/manual/lua_module_register.h"

#include "assets/BTAssetDecryptor.h"
#include "assets/BtDecryptHook.h"
#include "assets/KestrelScriptVFS.h"
#include "assets/KestrelTmAliasTable.h"
#include "net/CConnection.h"
#include "bindings/BTUtil.h"
#include "bindings/CConfigManager.h"
#include "common/LuaBindTemplates.h"
#include "bindings/LuaBindingsRegistry.h"
#include "bindings/LuaHelpers.h"
#include "bindings/LuaHttpAndCrypto.h"
#include "common/KestrelBinaryReader.h"
#include "common/KestrelUtf8.h"
#include "compat/Axmol226Compat.h"
#include "compat/Lua226CompatShim.h"
#include "diagnostics/CrashAndTelemetry.h"
#include "diagnostics/UiDevToolsServer.h"
#include "net/CNetwork.h"
#include "platform/AccountAuthProvider.h"
#include "platform/BTPlatform.h"
#include "ui/Win32DesktopBridge.h"
#include "ui/ZYWebViewWin32.h"
#include "update/AtomicHotUpdater.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <initializer_list>
#include <mutex>
#include <string>
#include <string_view>
#include <thread>
#include <type_traits>
#include <unordered_set>
#include <vector>

#include "AppDelegateInternal.h"

namespace gclient {

using namespace gclient::app_detail;
using gclient::common::normalizePosixDirPath;
using gclient::common::toForwardSlash;
using gclient::utf8::collectBootstrapEnvMap;
using gclient::utf8::firstNonEmptyEnv;
using gclient::utf8::hasBootstrapEnvPrefix;
using gclient::utf8::readEnvBool;

void AppDelegate::installKestrelBootstrapTable(lua_State* L) {
    if (!L) return;
    const int topBefore = lua_gettop(L);

    lua_newtable(L);
    const int backingIdx = lua_gettop(L);

    auto setDual = [&](const char* snakeKey, const char* camelKey, const auto& val) {
        using V = std::remove_cvref_t<decltype(val)>;
        if constexpr (std::same_as<V, std::string>) {
            if (val.empty()) return;
        }
        gclient::lua_bind::pushFlexReturn(L, val);
        lua_setfield(L, backingIdx, snakeKey);
        if (camelKey && std::strcmp(snakeKey, camelKey) != 0) {
            gclient::lua_bind::pushFlexReturn(L, val);
            lua_setfield(L, backingIdx, camelKey);
        }
    };

    lua_pushliteral(L, "2.11.5-axmol-x64"); lua_setfield(L, backingIdx, "version");
    lua_pushliteral(L, "axmol");            lua_setfield(L, backingIdx, "engine");
    lua_pushliteral(L, "x64");              lua_setfield(L, backingIdx, "arch");

    setDual("mapi_url", "mapiUrl", m_config.mapiUrl);
    setDual("game_host", "gameHost", m_config.gameHost);
    if (m_config.gamePort > 0) setDual("game_port", "gamePort", static_cast<lua_Integer>(m_config.gamePort));
    setDual("pid", "pid", m_config.pid);
    setDual("session_token", "sessionToken", m_config.sessionToken);
    if (!m_config.sessionToken.empty()) {
        lua_pushlstring(L, m_config.sessionToken.data(), m_config.sessionToken.size());
        lua_setfield(L, backingIdx, "token");
    }

    setDual("skip_hotupdate", "skipHotupdate", m_config.skipHotupdate);
    setDual("headless_server", "headlessServer", m_config.headlessServer);
    setDual("headless", "headless",
            m_config.headlessServer || m_config.validateAssetsOnly || isHeadlessEnvironmentActive());
    setDual("mute_audio", "muteAudio", m_config.muteAudio);
    setDual("validate_assets", "validateAssetsOnly", m_config.validateAssetsOnly);
    setDual("has_overrides", "hasOverrides",
            !m_config.mapiUrl.empty() || !m_config.gameHost.empty() || m_config.gamePort > 0 ||
            !m_config.pid.empty() || m_config.skipHotupdate || m_config.headlessServer);

    setDual("entry_script", "entryScript", resolveEntryScriptRelativePath());
    setDual("resources_dir", "resourcesDir", normalizePosixDirPath(m_config.resourcesDir));
    setDual("base_assets_dir", "baseAssetsDir", normalizePosixDirPath(m_config.baseAssetsDir));
    setDual("profile_dir", "profileDir", normalizePosixDirPath(m_config.profileDir));
    setDual("writable_dir", "writableDir", normalizePosixDirPath(m_config.writableDir));
    setDual("hotfix_dir", "hotfixDir", normalizePosixDirPath(m_config.hotfixDir));
    setDual("logs_dir", "logsDir", normalizePosixDirPath(m_config.logsDir));

    setDual("window_width", "windowWidth", static_cast<lua_Integer>(m_config.windowWidth));
    setDual("window_height", "windowHeight", static_cast<lua_Integer>(m_config.windowHeight));
    setDual("restart_count", "restartCount",
            static_cast<lua_Integer>(m_restartCount.load(std::memory_order_acquire)));

    lua_newtable(L);
    const int envBackingIdx = lua_gettop(L);
    for (const auto& [k, v] : m_config.bootstrapEnv) {
        if (!k.empty() && hasBootstrapEnvPrefix(k)) {
            lua_pushlstring(L, v.data(), v.size());
            lua_setfield(L, envBackingIdx, k.c_str());
        }
    }
    lua_setfield(L, backingIdx, "env");

    lua_getfield(L, LUA_REGISTRYINDEX, "__kestrel_ro_backing_map");
    if (!lua_istable(L, -1)) {
        lua_pop(L, 1);
        lua_newtable(L);
        lua_newtable(L);
        lua_pushliteral(L, "k");
        lua_setfield(L, -2, "__mode");
        lua_setmetatable(L, -2);
        lua_pushvalue(L, -1);
        lua_setfield(L, LUA_REGISTRYINDEX, "__kestrel_ro_backing_map");
    }
    const int roMapIdx = lua_gettop(L);

    static constexpr const char* kFreezeBootstrapLua = R"LUA(
        local rootBacking, _roMap = ...
        if not rawget(_roMap, "__pairs_installed") then
          rawset(_roMap, "__pairs_installed", true)
          local _origPairs = pairs
          pairs = function(t)
            local inner = _roMap[t]
            if inner ~= nil then return next, inner, nil end
            return _origPairs(t)
          end
        end

        local function freezeTable(tbl, label)
          for k, v in next, tbl, nil do
            if type(v) == "table" and _roMap[v] == nil then
              rawset(tbl, k, freezeTable(v, label .. "." .. tostring(k)))
            end
          end
          local proxy = {}
          _roMap[proxy] = tbl
          setmetatable(proxy, {
            __index = tbl,
            __newindex = function(_, k, _)
              error("attempt to modify read-only bootstrap table " .. label .. " (key '" .. tostring(k) .. "')", 2)
            end,
            __pairs = function() return next, tbl, nil end,
            __metatable = "__KESTREL_BOOTSTRAP_READONLY__",
          })
          return proxy
        end

        rawset(_G, "__KESTREL_BOOTSTRAP__", freezeTable(rootBacking, "_G.__KESTREL_BOOTSTRAP__"))
    )LUA";

    if (luaL_loadbuffer(L, kFreezeBootstrapLua, std::strlen(kFreezeBootstrapLua), "@KestrelBootstrapFreeze") == 0) {
        lua_pushvalue(L, backingIdx);
        lua_pushvalue(L, roMapIdx);
        if (lua_pcall(L, 2, 0, 0) != 0) {
            diagnostics::CrashAndTelemetry::log(
                diagnostics::LogLevel::Error, "AppDelegate",
                "Failed to freeze _G.__KESTREL_BOOTSTRAP__: %s", gclient::lua_bind::optCString(L, -1, "(null)"));
            lua_pop(L, 1);
        }
    } else {
        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Error, "AppDelegate",
            "Failed to compile _G.__KESTREL_BOOTSTRAP__ freeze chunk: %s", gclient::lua_bind::optCString(L, -1, "(null)"));
        lua_pop(L, 1);
    }

    lua_settop(L, topBefore);
}

void AppDelegate::registerLuaBindings(lua_State* L) {
    lua_module_register(L);
    gclient::compat::RegisterAxmol226CompatLuaBindings(L);

    tolua_extensions_ccb_open(L);
    tolua_GameTemplate_open(L);
    luaopen_lua_extensions(L);
    luaopen_amf3_extensions(L);
#ifdef GCLIENT_ENABLE_LUAPROFILER
    luaopen_luaprofiler(L);
#endif
    tolua_BTUtil_open(L);
    tolua_Platform_open(L);
    tolua_PluginManager_open(L);
    tolua_NotificationManager_open(L);
    RegisterAssetLoaderHooks(L);

    auto setGlobalFn = [&](const char* name, lua_CFunction fn) {
        lua_pushcfunction(L, fn);
        lua_setglobal(L, name);
    };

    setGlobalFn("__GCLIENT_LOG_ERR__", [](lua_State* s) -> int {
        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Error, "LuaErr", "%s", gclient::lua_bind::optCString(s, 1, "(null)"));
        diagnostics::CrashAndTelemetry::flushLogs();
        return 0;
    });

    setGlobalFn("__GCLIENT_LOG_INFO__", [](lua_State* s) -> int {
        const std::string out = gclient::lua_bind::formatLuaArgsWithTostring(s);
        diagnostics::CrashAndTelemetry::log(diagnostics::LogLevel::Info, "Lua", "%s", out.c_str());
        return 0;
    });

    gclient::assets::SetRenderThreadId();
    if (readEnvBool({"GCLIENT_BC7_GPU_PASSTHROUGH", "KESTREL_BC7_GPU_PASSTHROUGH"}, false)) {
        gclient::assets::SetBc7GpuPassthroughEnabled(true);
    }
    tryMountBundledScriptVfs(m_config);
    setGlobalFn("__GCLIENT_LOAD_SCRIPT_CHUNK__", &luaLoadDecryptedScriptChunk);
    setGlobalFn("__KESTREL_BCDEC_MAIN_THREAD_COUNT__", [](lua_State* s) -> int {
        lua_pushnumber(s, static_cast<lua_Number>(gclient::assets::GetBcdecMainThreadCount()));
        return 1;
    });
    setGlobalFn("__KESTREL_BCDEC_RESET_COUNTERS__", [](lua_State*) -> int {
        gclient::assets::ResetBcdecCounters();
        return 0;
    });
    setGlobalFn("__KESTREL_RESOLVE_TM_ALIAS__", [](lua_State* s) -> int {
        size_t len = 0;
        const char* raw = luaL_optlstring(s, 1, "", &len);
        const std::string_view resolved =
            gclient::vfs::resolveTmSimpleAlias(std::string_view(raw, len));
        if (resolved.empty()) {
            lua_pushnil(s);
            return 1;
        }
        lua_pushlstring(s, resolved.data(), resolved.size());
        return 1;
    });
    setGlobalFn("__KESTREL_CONN_RECONNECT_PHASE__", [](lua_State* s) -> int {
        lua_pushinteger(s, static_cast<lua_Integer>(gclient::net::CConnection::globalReconnectPhase()));
        return 1;
    });
    setGlobalFn("__KESTREL_CONN_ACTIVE_EPOCH__", [](lua_State* s) -> int {
        lua_pushnumber(s, static_cast<lua_Number>(gclient::net::CConnection::globalActiveEpoch()));
        return 1;
    });
    if (g_scriptVfsMounted && g_scriptVfs.isOpen()) {
        setGlobalFn("__kestrel_vfs_i18n_get", &luaKestrelVfsI18nGet);
    }
    setGlobalFn("__KESTREL_PREPARE_RESTART__", [](lua_State*) -> int {
        ResetLuaHelpersForSoftRestart(false);
        return 0;
    });

    const lua_CFunction requestRestartFn = [](lua_State* s) -> int {
        bool clearAuth = false;
        if (s && lua_gettop(s) >= 1) {
            if (lua_istable(s, 1)) {
                lua_getfield(s, 1, "clearAuth");
                clearAuth = lua_toboolean(s, -1) != 0;
                lua_pop(s, 1);
            } else if (lua_isboolean(s, 1)) {
                clearAuth = lua_toboolean(s, 1) != 0;
            }
        }
        if (AppDelegate* app = AppDelegate::activeInstance()) app->restartGame(clearAuth);
        else if (clearAuth) {
            if (bt::Platform* plat = bt::Platform::getInstance()) plat->clearAuthSession(false);
        }
        return 0;
    };
    setGlobalFn("__KESTREL_RESTART_GAME__", requestRestartFn);
    setGlobalFn("restartGame", requestRestartFn);

    setGlobalFn("__KESTREL_CLEAR_AUTH_SESSION__", [](lua_State* s) -> int {
        if (AppDelegate* app = AppDelegate::activeInstance()) {
            app->clearAuthSession();
        } else {
            if (bt::Platform* plat = bt::Platform::getInstance()) plat->clearAuthSession(false);
            if (s) {
                lua_pushboolean(s, 1);
                lua_setglobal(s, "__KESTREL_AUTH_CLEARED__");
            }
        }
        return 0;
    });

    setGlobalFn("__KESTREL_SYNC_AUTH_SESSION__", [](lua_State* s) -> int {
        const std::string pid  = gclient::lua_bind::optCString(s, 1, "");
        const std::string tok  = gclient::lua_bind::optCString(s, 2, "");
        const std::string user = gclient::lua_bind::optCString(s, 3, "");
        if (AppDelegate* app = AppDelegate::activeInstance()) {
            app->syncAuthSession(pid, tok, user);
        } else {
            if (bt::Platform* plat = bt::Platform::getInstance()) {
                plat->syncAccountSession(pid, tok, user, true);
            }
            if (s) {
                lua_pushnil(s);
                lua_setglobal(s, "__KESTREL_AUTH_CLEARED__");
            }
        }
        return 0;
    });

    setGlobalFn("__KESTREL_SIGN_ACCOUNT_AUTH__", [](lua_State* s) -> int {
        const std::string username = gclient::lua_bind::optCString(s, 1, "");
        const std::string password = gclient::lua_bind::optCString(s, 2, "");
        std::string ts = gclient::lua_bind::optCString(s, 3, "");
        if (ts.empty()) {
            ts = std::to_string(std::chrono::duration_cast<std::chrono::seconds>(
                std::chrono::system_clock::now().time_since_epoch()).count());
        }
        std::string passMd5, gameId, sig;
        bt::AccountAuthProvider* accProv = nullptr;
        std::shared_ptr<bt::IAuthProvider> provHolder;
        if (bt::Platform* plat = bt::Platform::getInstance()) {
            provHolder = plat->getAuthProvider();
            accProv = dynamic_cast<bt::AccountAuthProvider*>(provHolder.get());
        }
        if (accProv) {
            sig = accProv->computeAccountAuthSignature(username, password, ts, &passMd5, &gameId);
        } else {
            bt::AccountAuthProvider tmpProv;
            sig = tmpProv.computeAccountAuthSignature(username, password, ts, &passMd5, &gameId);
        }
        lua_pushlstring(s, sig.data(), sig.size());
        lua_pushlstring(s, passMd5.data(), passMd5.size());
        lua_pushlstring(s, gameId.data(), gameId.size());
        lua_pushlstring(s, ts.data(), ts.size());
        return 4;
    });

    static constexpr const char* kLuaBootstrapShim = R"LUA(
        do
          local _r = require
          require = function(n)
            local res = _r(n)
            if (n == "config.Config" or n == "config/Config") and type(res) == "table" and res.currentOS == nil then
              res.currentOS = "android"
            end
            return res
          end
          if type(io) == "table" and type(io.open) == "function" then
            local _io_open = io.open
            io.open = function(path, mode)
              if mode == nil then mode = "rb"
              elseif type(mode) == "string" and not mode:find("b", 1, true) then mode = mode .. "b" end
              return _io_open(path, mode)
            end
          end
          local _origLoadfile = loadfile
          loadfile = function(filename, ...)
            if type(filename) == "string" and type(_G.__GCLIENT_LOAD_SCRIPT_CHUNK__) == "function" then
              local fn, err = _G.__GCLIENT_LOAD_SCRIPT_CHUNK__(filename)
              if type(fn) == "function" then return fn end
              if _origLoadfile then
                local f2 = _origLoadfile(filename, ...)
                if type(f2) == "function" then return f2 end
              end
              return nil, err
            end
            return _origLoadfile(filename, ...)
          end
          local _origDofile = dofile
          dofile = function(filename)
            if type(filename) == "string" then
              local fn, err = loadfile(filename)
              if not fn then error(err, 2) end
              return fn()
            end
            return _origDofile(filename)
          end
        end
    )LUA";

    if (luaL_dostring(L, kLuaBootstrapShim) != 0) {
        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Error, "AppDelegate",
            "Bootstrap shim error: %s", gclient::lua_bind::optCString(L, -1, "(null)"));
        lua_pop(L, 1);
    }

    g_validateAssetsOnly.store(m_config.validateAssetsOnly, std::memory_order_release);
    g_headlessServerMode.store(m_config.headlessServer, std::memory_order_release);

    setGlobalFn("CCMessageBox", [](lua_State* s) -> int {
        const char* msg = lua_tostring(s, 1);
        const char* title = lua_tostring(s, 2);
        const std::string msgStr = msg ? msg : "(null)";
        const std::string titleStr = (title && title[0] != '\0') ? title : "Game Client";

        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Error, "CCMessageBox", "[%s] %s", titleStr.c_str(), msgStr.c_str());
        diagnostics::CrashAndTelemetry::flushLogs();

        const bool showAlert = shouldDisplayAlertDialogPopup(
            titleStr + "\n" + msgStr, isHeadlessEnvironmentActive());
        maybeShowWin32AlertPopup(titleStr, msgStr, showAlert);
        return 0;
    });

    luaL_getmetatable(L, "ax.FileUtils");
    if (lua_istable(L, -1)) {
        static constexpr luaL_Reg kFileUtilsOverrides[] = {
            {"addSearchPath", [](lua_State* s) -> int {
                auto* self = ax::FileUtils::getInstance();
                const char* rawPath = lua_tostring(s, 2);
                const bool front = lua_gettop(s) >= 3 && lua_toboolean(s, 3) != 0;
                if (self && rawPath && rawPath[0] != '\0') {
                    std::string norm = toForwardSlash(rawPath);
                    if (!norm.empty() && norm.back() != '/') norm.push_back('/');
                    const auto before = self->getSearchPaths();
                    const bool alreadyPresent = std::any_of(
                        before.begin(), before.end(), [&](const std::string& existing) {
                            std::string e = toForwardSlash(existing);
                            if (!e.empty() && e.back() != '/') e.push_back('/');
                            return e == norm;
                        });
                    if (!alreadyPresent || front) {
                        self->addSearchPath(norm, front);
                        gclient::assets::BumpAssetLookupEpoch();
                    }
                }
                return 0;
            }},
            {"removeSearchPath", [](lua_State* s) -> int {
                auto* self = ax::FileUtils::getInstance();
                const char* target = lua_tostring(s, 2);
                if (self && target) {
                    const std::string targetStr = toForwardSlash(target);
                    auto paths = self->getSearchPaths();
                    paths.erase(
                        std::remove_if(paths.begin(), paths.end(), [&](const std::string& raw) {
                            const std::string p = toForwardSlash(raw);
                            return p == targetStr || (!targetStr.empty() && p == targetStr + "/");
                        }),
                        paths.end());
                    self->setSearchPaths(paths);
                    self->purgeCachedEntries();
                }
                return 0;
            }},
            {"removeAllPaths", [](lua_State*) -> int {
                if (auto* self = ax::FileUtils::getInstance()) {
                    self->setSearchPaths(getInitialSearchPathsSnapshot());
                    self->purgeCachedEntries();
                }
                return 0;
            }},
            {"purgeCachedEntries", [](lua_State*) -> int {
                if (auto* self = ax::FileUtils::getInstance()) self->purgeCachedEntries();
                return 0;
            }},
            {"getWritablePath", [](lua_State* s) -> int {
                if (const std::string configured = getConfiguredWritableDirSnapshot(); !configured.empty()) {
                    lua_pushlstring(s, configured.data(), configured.size());
                    return 1;
                }
                std::string p = toForwardSlash(ax::FileUtils::getInstance()->getWritablePath());
                if (!p.empty() && p.back() != '/') p.push_back('/');
                lua_pushlstring(s, p.data(), p.size());
                return 1;
            }},
        };
        gclient::lua_bind::registerMethodTable(L, -1, kFileUtilsOverrides);

        lua_getfield(L, -1, "fullPathForFilename");
        if (lua_isfunction(L, -1)) {
            lua_pushcclosure(L, [](lua_State* s) -> int {
                lua_pushvalue(s, lua_upvalueindex(1));
                lua_pushvalue(s, 1);
                lua_pushvalue(s, 2);
                lua_call(s, 2, 1);

                size_t resolvedLen = 0;
                if (const char* resolvedStr = lua_tolstring(s, -1, &resolvedLen); resolvedStr && resolvedLen > 0) {
                    return 1;
                }

                auto* self = ax::FileUtils::getInstance();
                const char* rel = lua_tostring(s, 2);
                if (self && rel && rel[0] != '\0') {
                    std::string dirResolved = normalizePosixDirPath(self->fullPathForDirectory(rel));
                    if (!dirResolved.empty()) {
                        lua_pop(s, 1);
                        lua_pushlstring(s, dirResolved.data(), dirResolved.size());
                        return 1;
                    }
                }
                return 1;
            }, 1);
            lua_setfield(L, -2, "fullPathForFilename");
        } else {
            lua_pop(L, 1);
        }
    }
    lua_pop(L, 1);

    lua_getglobal(L, "package");
    if (lua_istable(L, -1)) {
        lua_pushstring(L, "");
        lua_setfield(L, -2, "path");
        lua_getfield(L, -1, "loaders");
        if (!lua_istable(L, -1)) {
            lua_pop(L, 1);
            lua_getfield(L, -1, "searchers");
        }
        if (lua_istable(L, -1)) {
            lua_pushcfunction(L, &gclientLuaLoader);
            lua_rawseti(L, -2, 2);
        }
        lua_pop(L, 1);
    }
    lua_pop(L, 1);

    installKestrelBootstrapTable(L);

    const bool enableUiAutoTest =
        (m_config.devtoolsPort >= 0) ||
        readEnvBool({"KESTREL_UI_AUTOTEST", "GCLIENT_UI_AUTOTEST"}, false) ||
        !firstNonEmptyEnv({"KESTREL_AUTOTEST_SCRIPT", "GCLIENT_AUTOTEST_SCRIPT"}).empty();
    if (enableUiAutoTest) {
        lua_pushboolean(L, 1);
        lua_setglobal(L, "__KESTREL_UI_AUTOTEST_ENABLED__");
        diagnostics::UiDevToolsServer::installLuaHelpers(L);
    }

    setGlobalFn("__KESTREL_SET_LUA_INSTRUCTION_BUDGET__", [](lua_State* s) -> int {
        const int budget = static_cast<int>(luaL_optinteger(s, 1, 0));
        if (budget > 0) AppDelegate::installLuaInstructionBudget(s, budget);
        else AppDelegate::clearLuaInstructionBudget(s);
        lua_pushboolean(s, 1);
        return 1;
    });
    setGlobalFn("__KESTREL_RESET_LUA_PACKAGE_LOADED__", [](lua_State* s) -> int {
        AppDelegate::resetLuaPackageLoadedForTestReuse(s);
        lua_pushboolean(s, 1);
        return 1;
    });
    setGlobalFn("__KESTREL_STEP_VIRTUAL_FRAMES__", [](lua_State* s) -> int {
        const int count = static_cast<int>(luaL_optinteger(s, 1, 1));
        const float dt  = static_cast<float>(luaL_optnumber(s, 2, 1.0 / 60.0));
        lua_pushinteger(s, diagnostics::UiDevToolsServer::stepVirtualFrames(s, count, dt));
        return 1;
    });

    gclient::compat::InstallLua226CompatShim(L);
}

namespace {

constexpr const char* kLuaBudgetExceededRegKey = "__kestrel_lua_budget_exceeded__";

void kestrelLuaInstructionBudgetHook(lua_State* L, lua_Debug* /*ar*/) {
    if (!L) return;
    lua_pushboolean(L, 1);
    lua_setfield(L, LUA_REGISTRYINDEX, kLuaBudgetExceededRegKey);
    lua_sethook(L, nullptr, 0, 0);
    luaL_error(L, "KESTREL_LUA_INSTRUCTION_BUDGET_EXCEEDED");
}

bool isCoreLuaStdlibModule(std::string_view name) noexcept {
    static constexpr std::string_view kCore[] = {
        "_G", "package", "string", "table", "math", "io", "os", "debug",
        "coroutine", "bit", "jit", "jit.opt", "jit.util", "ffi", "cjson", "cjson.safe",
    };
    for (std::string_view core : kCore) {
        if (name == core) return true;
    }
    return false;
}

} // namespace

void AppDelegate::installLuaInstructionBudget(lua_State* L, int maxInstructions) noexcept {
    if (!L) return;
    lua_pushboolean(L, 0);
    lua_setfield(L, LUA_REGISTRYINDEX, kLuaBudgetExceededRegKey);
    if (maxInstructions > 0) {
        lua_sethook(L, &kestrelLuaInstructionBudgetHook, LUA_MASKCOUNT, maxInstructions);
    } else {
        lua_sethook(L, nullptr, 0, 0);
    }
}

void AppDelegate::clearLuaInstructionBudget(lua_State* L) noexcept {
    if (!L) return;
    lua_sethook(L, nullptr, 0, 0);
}

bool AppDelegate::wasLuaInstructionBudgetExceeded(lua_State* L) noexcept {
    if (!L) return false;
    lua_getfield(L, LUA_REGISTRYINDEX, kLuaBudgetExceededRegKey);
    const bool exceeded = (lua_toboolean(L, -1) != 0);
    lua_pop(L, 1);
    return exceeded;
}

void AppDelegate::resetLuaPackageLoadedForTestReuse(
    lua_State* L, const std::vector<std::string>& preserveModules) {
    if (!L) return;
    const int top = lua_gettop(L);
    std::unordered_set<std::string> keep(preserveModules.begin(), preserveModules.end());

    lua_getglobal(L, "package");
    if (lua_istable(L, -1)) {
        lua_getfield(L, -1, "loaded");
        if (lua_istable(L, -1)) {
            std::vector<std::string> toErase;
            lua_pushnil(L);
            while (lua_next(L, -2) != 0) {
                if (lua_type(L, -2) == LUA_TSTRING) {
                    size_t len = 0;
                    const char* k = lua_tolstring(L, -2, &len);
                    std::string key(k ? k : "", len);
                    if (!isCoreLuaStdlibModule(key) && keep.find(key) == keep.end()) {
                        toErase.push_back(std::move(key));
                    }
                }
                lua_pop(L, 1);
            }
            for (const std::string& key : toErase) {
                lua_pushlstring(L, key.data(), key.size());
                lua_pushnil(L);
                lua_rawset(L, -3);
            }
        }
        lua_pop(L, 1);
    }
    lua_settop(L, top);
    lua_gc(L, LUA_GCCOLLECT, 0);
    lua_gc(L, LUA_GCCOLLECT, 0);
}

bool AppDelegate::executeLuaChunkWithBudget(
    lua_State*& ioL,
    std::string_view chunk,
    int maxInstructions,
    std::string* outError,
    const std::function<lua_State*()>& recreateVmFn) {
    if (!ioL) {
        if (outError) *outError = "null_lua_state";
        return false;
    }
    installLuaInstructionBudget(ioL, maxInstructions);
    const int loadRc = luaL_loadbuffer(ioL, chunk.data(), chunk.size(), "@kestrel_budgeted_chunk");
    if (loadRc != 0) {
        if (outError) {
            const char* err = lua_tostring(ioL, -1);
            *outError = err ? err : "lua_load_error";
        }
        lua_pop(ioL, 1);
        clearLuaInstructionBudget(ioL);
        return false;
    }
    const int callRc = lua_pcall(ioL, 0, 0, 0);
    const bool budgetExceeded = wasLuaInstructionBudgetExceeded(ioL);
    clearLuaInstructionBudget(ioL);

    if (callRc == 0) return true;

    if (outError) {
        const char* err = lua_tostring(ioL, -1);
        *outError = err ? err : "lua_pcall_error";
    }
    lua_pop(ioL, 1);

    if (budgetExceeded) {
        // Runaway Lua loop hit instruction budget: destroy and recreate the VM so
        // partial mutations or corrupted coroutines never leak into subsequent tests.
        lua_close(ioL);
        ioL = recreateVmFn ? recreateVmFn() : nullptr;
    }
    return false;
}

} // namespace gclient
