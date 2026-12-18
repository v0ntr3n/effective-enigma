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

namespace gclient::app_detail {
void resetHeadlessErrorTrap() noexcept;
uint64_t headlessErrorTrapCount() noexcept;
void emitHeadlessErrorTrapRecord(
    std::string_view kind,
    std::string_view message,
    std::string_view stacktrace,
    std::string_view lastRpc = {},
    std::string_view assetPath = {});
void installHeadlessLuaErrorTrap(lua_State* L);
} // namespace gclient::app_detail

namespace gclient {

namespace fs = std::filesystem;
using namespace gclient::app_detail;
using gclient::common::normalizePosixDirPath;
using gclient::common::parseBoundedInt;
using gclient::common::toForwardSlash;
using gclient::utf8::collectBootstrapEnvMap;
using gclient::utf8::firstNonEmptyEnv;
using gclient::utf8::fsPathToUtf8;
using gclient::utf8::readEnvBool;
using gclient::utf8::utf8ToFsPath;
using gclient::utf8::writeEnvUtf8;

void AppDelegate::resolveBootstrapEnvironment() {
    if (m_config.mapiUrl.empty()) {
        m_config.mapiUrl = firstNonEmptyEnv({"KESTREL_MAPI_URL", "COBALT_MAPI_URL", "GCLIENT_MAPI_URL"});
    }
    if (m_config.gameHost.empty()) {
        m_config.gameHost = firstNonEmptyEnv({"KESTREL_GAME_HOST", "COBALT_GAME_HOST", "GCLIENT_GAME_HOST"});
    }
    if (m_config.gamePort <= 0) {
        parseBoundedInt(firstNonEmptyEnv({"KESTREL_GAME_PORT", "COBALT_GAME_PORT", "GCLIENT_GAME_PORT"}),
                        1, 65535, m_config.gamePort);
    }
    if (m_config.pid.empty()) {
        m_config.pid = firstNonEmptyEnv({"KESTREL_PID", "COBALT_PID", "GCLIENT_PID"});
    }
    if (m_config.sessionToken.empty()) {
        m_config.sessionToken = firstNonEmptyEnv({"KESTREL_TOKEN", "COBALT_TOKEN", "GCLIENT_TOKEN"});
    }
    if (m_config.entryScript.empty()) {
        m_config.entryScript = firstNonEmptyEnv({"KESTREL_ENTRY_SCRIPT", "COBALT_ENTRY_SCRIPT", "GCLIENT_ENTRY_SCRIPT"});
    }
    if (!m_config.skipHotupdate) {
        m_config.skipHotupdate = readEnvBool(
            {"KESTREL_SKIP_HOTUPDATE", "COBALT_SKIP_HOTUPDATE", "GCLIENT_SKIP_HOTUPDATE"}, false);
    }
    if (!m_config.headlessServer) {
        m_config.headlessServer = readEnvBool(
            {"KESTREL_HEADLESS_SERVER", "COBALT_HEADLESS_SERVER", "GCLIENT_HEADLESS_SERVER"}, false);
    }
    if (!m_config.turboTest) {
        m_config.turboTest = readEnvBool({"KESTREL_TURBO_TEST", "GCLIENT_TURBO_TEST"}, false);
    }
    auto readOptEnvBool = [](std::initializer_list<const char*> names) -> int {
        const std::string raw = firstNonEmptyEnv(names);
        bool parsed = false;
        if (!raw.empty() && gclient::utf8::tryParseEnvBool(raw, parsed)) return parsed ? 1 : 0;
        return -1;
    };
    const int hiddenOverride   = m_config.hiddenWindow ? 1 : readOptEnvBool({"KESTREL_HIDDEN_WINDOW", "GCLIENT_HIDDEN_WINDOW"});
    const int noRenderOverride = m_config.noRender     ? 1 : readOptEnvBool({"KESTREL_NO_RENDER", "GCLIENT_NO_RENDER"});
    const auto turboPolicy = perf::resolveTurboWindowPolicy(
        m_config.turboTest, hiddenOverride, noRenderOverride, m_config.muteAudio);
    m_config.hiddenWindow = turboPolicy.hiddenWindow;
    m_config.noRender     = turboPolicy.noRender;
    m_config.muteAudio    = turboPolicy.muteAudio;
    if (m_config.devtoolsPort < 0) {
        if (const std::string dtp = firstNonEmptyEnv(
                {"KESTREL_DEVTOOLS_PORT", "GCLIENT_DEVTOOLS_PORT",
                 "KESTREL_UI_DEVTOOLS_PORT", "GCLIENT_UI_DEVTOOLS_PORT"}); !dtp.empty()) {
            if (dtp == "0" || dtp == "auto") m_config.devtoolsPort = 0;
            else parseBoundedInt(dtp, 1, 65535, m_config.devtoolsPort);
        }
    }
    if (m_config.devtoolsPortFile.empty()) {
        m_config.devtoolsPortFile = firstNonEmptyEnv(
            {"KESTREL_DEVTOOLS_PORT_FILE", "GCLIENT_DEVTOOLS_PORT_FILE",
             "KESTREL_UI_DEVTOOLS_PORT_FILE", "GCLIENT_UI_DEVTOOLS_PORT_FILE"});
    }
    collectBootstrapEnvMap(m_config.bootstrapEnv, false);
}

std::string AppDelegate::resolveEntryScriptRelativePath() const {
    if (!m_config.entryScript.empty()) return toForwardSlash(m_config.entryScript);
    return m_config.headlessServer ? "scripts/main_server.lua" : "scripts/main.lua";
}

void AppDelegate::initGfxContextAttrs() {
    GfxContextAttrs gfxContextAttrs = {8, 8, 8, 8, 24, 8, 0};
    gfxContextAttrs.visible = !m_config.hiddenWindow;
    gfxContextAttrs.vsync   = !m_config.turboTest;
    ax::RenderView::setGfxContextAttrs(gfxContextAttrs);
}

void AppDelegate::applicationWillQuit() {
    // Keep ScriptEngineManager alive across Director::reset() (Issue #22) until shutdown() runs.
    const LifecycleState cur = m_lifecycleState.load(std::memory_order_acquire);
    if (cur == LifecycleState::Ready || cur == LifecycleState::Initializing) {
        m_lifecycleState.store(LifecycleState::ShuttingDown, std::memory_order_release);
    }
    stopNativeSubsystemsBeforeDirectorReset();
}

void AppDelegate::restartGame(bool clearAuth) {
    if (clearAuth) {
        m_pendingClearAuth.store(true, std::memory_order_release);
        clearAuthSession();
    }
    m_pendingSoftRestart.store(true, std::memory_order_release);
    diagnostics::CrashAndTelemetry::log(
        diagnostics::LogLevel::Info, "AppDelegate",
        "Soft restart scheduled via AppDelegate::restartGame(clearAuth=%d)", clearAuth ? 1 : 0);
}

void AppDelegate::clearAuthSession() {
    m_config.pid.clear();
    m_config.sessionToken.clear();
    for (const char* key : {"KESTREL_PID", "COBALT_PID", "GCLIENT_PID", "GCLIENT_ACCOUNT_PID",
                            "KESTREL_TOKEN", "COBALT_TOKEN", "GCLIENT_TOKEN", "GCLIENT_ACCOUNT_TOKEN"}) {
        m_config.bootstrapEnv.erase(key);
    }
    if (bt::Platform* platform = bt::Platform::getInstance()) {
        platform->clearAuthSession(false);
    }
    if (auto* engine = ax::LuaEngine::getInstance(); engine && engine->getLuaStack()) {
        if (lua_State* L = engine->getLuaStack()->getLuaState()) {
            installKestrelBootstrapTable(L);
            lua_pushboolean(L, 1);
            lua_setglobal(L, "__KESTREL_AUTH_CLEARED__");
        }
    }
}

void AppDelegate::syncAuthSession(const std::string& pid,
                                  const std::string& token,
                                  const std::string& username) {
    if (pid.empty()) {
        clearAuthSession();
        return;
    }
    m_config.pid = pid;
    if (!token.empty()) m_config.sessionToken = token;
    m_config.bootstrapEnv["GCLIENT_ACCOUNT_PID"] = pid;
    if (m_config.bootstrapEnv.count("KESTREL_PID")) m_config.bootstrapEnv["KESTREL_PID"] = pid;
    if (m_config.bootstrapEnv.count("COBALT_PID"))  m_config.bootstrapEnv["COBALT_PID"]  = pid;
    if (m_config.bootstrapEnv.count("GCLIENT_PID")) m_config.bootstrapEnv["GCLIENT_PID"] = pid;
    if (!token.empty()) {
        m_config.bootstrapEnv["GCLIENT_ACCOUNT_TOKEN"] = token;
        if (m_config.bootstrapEnv.count("KESTREL_TOKEN")) m_config.bootstrapEnv["KESTREL_TOKEN"] = token;
        if (m_config.bootstrapEnv.count("COBALT_TOKEN"))  m_config.bootstrapEnv["COBALT_TOKEN"]  = token;
        if (m_config.bootstrapEnv.count("GCLIENT_TOKEN")) m_config.bootstrapEnv["GCLIENT_TOKEN"] = token;
    }
    if (bt::Platform* platform = bt::Platform::getInstance()) {
        platform->syncAccountSession(pid, token, username, true);
    }
    if (auto* engine = ax::LuaEngine::getInstance(); engine && engine->getLuaStack()) {
        if (lua_State* L = engine->getLuaStack()->getLuaState()) {
            installKestrelBootstrapTable(L);
            lua_pushnil(L);
            lua_setglobal(L, "__KESTREL_AUTH_CLEARED__");
        }
    }
}

bool AppDelegate::executeHeadlessAssetValidation() {
    LifecycleState expectedState = LifecycleState::Uninitialized;
    if (!m_lifecycleState.compare_exchange_strong(
            expectedState, LifecycleState::Initializing, std::memory_order_acq_rel)) {
        return m_assetValidationOk;
    }

#if defined(KESTREL_STRICT_QA) || defined(KESTREL_STRICT_TEST_MODE)
    const bool strictQa = true;
#else
    const bool strictQa = readEnvBool({"KESTREL_STRICT_QA", "KESTREL_STRICT_TEST_MODE", "GCLIENT_STRICT_QA"}, false);
#endif
    diagnostics::CrashAndTelemetry::setStrictQaFailFast(strictQa);
    diagnostics::CrashAndTelemetry::resetStrictQaErrors();
    resetHeadlessErrorTrap();

    const std::string targetEntry = resolveEntryScriptRelativePath();
    diagnostics::CrashAndTelemetry::log(
        diagnostics::LogLevel::Info, "AssetValidation",
        "Running headless --validate-assets check for '%s' against '%s' (skipHotupdate=%d)",
        targetEntry.c_str(), m_config.resourcesDir.c_str(), m_config.skipHotupdate ? 1 : 0);

    std::error_code ec;
    if (!m_config.writableDir.empty()) fs::create_directories(utf8ToFsPath(m_config.writableDir), ec);

    const fs::path relTargetFs = utf8ToFsPath(targetEntry);
    const fs::path baseNameFs  = relTargetFs.filename();
    fs::path resolvedScriptFs;
    for (const fs::path& root : collectOrderedAssetRootPaths(m_config)) {
        if (root.empty()) continue;
        ec.clear();
        if (const fs::path cand1 = root / relTargetFs; fs::is_regular_file(cand1, ec)) {
            resolvedScriptFs = cand1;
            break;
        }
        ec.clear();
        if (!baseNameFs.empty()) {
            if (const fs::path cand2 = root / baseNameFs; fs::is_regular_file(cand2, ec)) {
                resolvedScriptFs = cand2;
                break;
            }
        }
    }

    if (resolvedScriptFs.empty()) {
        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Error, "AssetValidation",
            "Missing entry script '%s' under resources dir '%s'",
            targetEntry.c_str(), m_config.resourcesDir.c_str());
        diagnostics::CrashAndTelemetry::flushLogs();
        m_assetValidationOk = false;
        m_lifecycleState.store(LifecycleState::Failed, std::memory_order_release);
        return false;
    }

    const std::string resolvedUtf8 = fsPathToUtf8(resolvedScriptFs);
    unsigned long dataSize = 0;
    unsigned char* data = gclient::assets::LoadAndDecryptFileData(resolvedUtf8, &dataSize);
    const bool ok = (data != nullptr && dataSize > 0) &&
                    (headlessErrorTrapCount() == 0) &&
                    (!strictQa || diagnostics::CrashAndTelemetry::strictQaErrorCount() == 0);
    delete[] data;

    if (!ok) {
        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Error, "AssetValidation", "Failed to read or decrypt '%s'", resolvedUtf8.c_str());
        diagnostics::CrashAndTelemetry::flushLogs();
        m_assetValidationOk = false;
        m_lifecycleState.store(LifecycleState::Failed, std::memory_order_release);
        return false;
    }

    diagnostics::CrashAndTelemetry::log(
        diagnostics::LogLevel::Info, "AssetValidation",
        "Validated '%s' (%lu bytes loaded successfully)", resolvedUtf8.c_str(), dataSize);
    diagnostics::CrashAndTelemetry::flushLogs();
    m_assetValidationOk = true;
    m_lifecycleState.store(LifecycleState::Terminated, std::memory_order_release);
    return true;
}

int AppDelegate::stepVirtualFrames(int count, float fixedDt) {
    if (count <= 0) return 0;
    const int clampedCount = std::clamp(count, 1, 36000);
    const float dt = (std::isfinite(fixedDt) && fixedDt > 0.0f && fixedDt <= 1.0f)
        ? fixedDt
        : (1.0f / 60.0f);

    for (int i = 0; i < clampedCount; ++i) {
        if (bt::Platform* platform = bt::Platform::getInstance()) {
            platform->tickLoop();
        }
        if (gclient::net::CNetwork* network = gclient::net::CNetwork::sharedNetwork()) {
            network->update(dt);
        }
        if (CTimer* timer = CTimer::sharedTimer()) {
            timer->update(dt);
        }
        if (ax::Director* director = ax::Director::getInstance()) {
            if (ax::Scheduler* scheduler = director->getScheduler()) {
                scheduler->update(dt);
            }
        }
        // CRITICAL: Drain Axmol's autorelease pool at the end of EVERY virtual tick so
        // autoreleased Ref* objects never accumulate across fast-forwarded ticks.
        if (ax::PoolManager* poolMgr = ax::PoolManager::getInstance()) {
            if (ax::AutoreleasePool* curPool = poolMgr->getCurrentPool()) {
                curPool->clear();
            }
        }
    }
    return clampedCount;
}

bool AppDelegate::executeHeadlessServer() {
    LifecycleState expectedState = LifecycleState::Uninitialized;
    if (!m_lifecycleState.compare_exchange_strong(
            expectedState, LifecycleState::Initializing, std::memory_order_acq_rel)) {
        return expectedState == LifecycleState::Ready;
    }

    g_headlessServerMode.store(true, std::memory_order_release);
#if defined(KESTREL_STRICT_QA) || defined(KESTREL_STRICT_TEST_MODE)
    const bool strictQa = true;
#else
    const bool strictQa = readEnvBool({"KESTREL_STRICT_QA", "KESTREL_STRICT_TEST_MODE", "GCLIENT_STRICT_QA"}, false);
#endif
    diagnostics::CrashAndTelemetry::setStrictQaFailFast(strictQa);
    diagnostics::CrashAndTelemetry::resetStrictQaErrors();
    resetHeadlessErrorTrap();
    diagnostics::UiDevToolsServer::setVirtualFrameStepper(
        [](lua_State*, int count, float fixedDt) -> int {
            return AppDelegate::stepVirtualFrames(count, fixedDt);
        });
    configureFileUtils();

    ax::LuaEngine* engine = ax::LuaEngine::getInstance();
    if (!engine || !engine->getLuaStack() || !engine->getLuaStack()->getLuaState()) {
        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Fatal, "HeadlessServer", "Failed to initialize ax::LuaEngine in --headless-server mode");
        diagnostics::CrashAndTelemetry::flushLogs();
        teardownSubsystems(LifecycleState::Failed);
        return false;
    }
    ax::ScriptEngineManager::getInstance()->setScriptEngine(engine);

    lua_State* L = engine->getLuaStack()->getLuaState();
    diagnostics::CrashAndTelemetry::installLuaHooks(L);
    registerLuaBindings(L);

    if (m_config.devtoolsPort >= 0) {
        diagnostics::UiDevToolsServer::instance().start("127.0.0.1", m_config.devtoolsPort, m_config.devtoolsPortFile);
    }

    const std::string entryScript = resolveEntryScriptRelativePath();
    diagnostics::CrashAndTelemetry::log(
        diagnostics::LogLevel::Info, "HeadlessServer", "Booting headless Lua VM entry script '%s'", entryScript.c_str());

    const int status = executeBootstrapScript(engine, entryScript);
    installHeadlessLuaErrorTrap(L);
    if (status != 0 && headlessErrorTrapCount() == 0) {
        emitHeadlessErrorTrapRecord(
            "lua_error",
            std::string("Headless bootstrap script '") + entryScript + "' failed with status " + std::to_string(status),
            "");
    }
    if (status != 0 || headlessErrorTrapCount() > 0 ||
        (strictQa && diagnostics::CrashAndTelemetry::strictQaErrorCount() > 0)) {
        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Fatal, "HeadlessServer",
            "Headless bootstrap script '%s' failed (status=%d, trapErrors=%llu, strictQa=%d, strictQaErrors=%llu)",
            entryScript.c_str(), status,
            static_cast<unsigned long long>(headlessErrorTrapCount()),
            strictQa ? 1 : 0,
            static_cast<unsigned long long>(diagnostics::CrashAndTelemetry::strictQaErrorCount()));
        diagnostics::CrashAndTelemetry::flushLogs();
        teardownSubsystems(LifecycleState::Failed);
        return false;
    }

    m_lifecycleState.store(LifecycleState::Ready, std::memory_order_release);

    constexpr float kHeadlessStepSec = 1.0f / 60.0f;
    const bool unthrottled = m_config.turboTest ||
        readEnvBool({"KESTREL_UNTHROTTLED_HEADLESS", "GCLIENT_UNTHROTTLED_HEADLESS"}, false);
    while (m_lifecycleState.load(std::memory_order_acquire) == LifecycleState::Ready) {
        if (m_pendingSoftRestart.exchange(false, std::memory_order_acq_rel)) {
            performSoftRestart();
            if (m_lifecycleState.load(std::memory_order_acquire) != LifecycleState::Ready) {
                const bool failed = (m_lifecycleState.load(std::memory_order_acquire) == LifecycleState::Failed);
                teardownSubsystems(failed ? LifecycleState::Failed : LifecycleState::Terminated);
                return !failed;
            }
        }

        if (diagnostics::UiDevToolsServer::instance().isRunning()) {
            diagnostics::UiDevToolsServer::instance().pollMainThread(L);
            int quitCode = 0;
            if (diagnostics::UiDevToolsServer::instance().hasQuitRequested(&quitCode)) {
                break;
            }
        }

        lua_getglobal(L, "__KESTREL_SERVER_KEEPALIVE__");
        const bool keepAlive = lua_toboolean(L, -1) != 0;
        lua_pop(L, 1);

        lua_getglobal(L, "__KESTREL_SERVER_TICK__");
        const bool hasTickFn = lua_isfunction(L, -1);
        if (!keepAlive && !hasTickFn && !diagnostics::UiDevToolsServer::instance().isRunning()) {
            lua_pop(L, 1);
            break;
        }

        stepVirtualFrames(1, kHeadlessStepSec);
        installHeadlessLuaErrorTrap(L);

        if (hasTickFn) {
            lua_getglobal(L, "__G__TRACKBACK__");
            int errFuncIdx = 0;
            if (lua_isfunction(L, -1)) {
                lua_insert(L, -2); // stack: [..., __G__TRACKBACK__, tickFn]
                errFuncIdx = lua_gettop(L) - 1;
            } else {
                lua_pop(L, 1);
            }
            lua_pushnumber(L, static_cast<lua_Number>(kHeadlessStepSec));
            const int callRc = lua_pcall(L, 1, 1, errFuncIdx);
            if (callRc != 0) {
                const char* err = lua_tostring(L, -1);
                if (headlessErrorTrapCount() == 0) {
                    emitHeadlessErrorTrapRecord(
                        "lua_error",
                        std::string("__KESTREL_SERVER_TICK__ error: ") + (err ? err : "(null)"),
                        "");
                }
                diagnostics::CrashAndTelemetry::log(
                    diagnostics::LogLevel::Error, "HeadlessServer", "__KESTREL_SERVER_TICK__ error: %s", err ? err : "(null)");
                lua_pop(L, 1);
                if (errFuncIdx != 0) lua_remove(L, errFuncIdx);
                diagnostics::CrashAndTelemetry::flushLogs();
                teardownSubsystems(LifecycleState::Failed);
                return false;
            }
            const bool continueTick = lua_isnil(L, -1) ? keepAlive : (lua_toboolean(L, -1) != 0);
            lua_pop(L, 1);
            if (errFuncIdx != 0) lua_remove(L, errFuncIdx);
            if (headlessErrorTrapCount() > 0 ||
                (strictQa && diagnostics::CrashAndTelemetry::strictQaErrorCount() > 0)) {
                diagnostics::CrashAndTelemetry::log(
                    diagnostics::LogLevel::Fatal, "HeadlessServer",
                    "Headless error trap / Strict QA fail-fast triggered during headless tick (trapErrors=%llu, strictQaErrors=%llu)",
                    static_cast<unsigned long long>(headlessErrorTrapCount()),
                    static_cast<unsigned long long>(diagnostics::CrashAndTelemetry::strictQaErrorCount()));
                diagnostics::CrashAndTelemetry::flushLogs();
                teardownSubsystems(LifecycleState::Failed);
                return false;
            }
            if (!continueTick) break;
        } else {
            lua_pop(L, 1);
            if (headlessErrorTrapCount() > 0 ||
                (strictQa && diagnostics::CrashAndTelemetry::strictQaErrorCount() > 0)) {
                diagnostics::CrashAndTelemetry::log(
                    diagnostics::LogLevel::Fatal, "HeadlessServer",
                    "Headless error trap / Strict QA fail-fast triggered in headless keepalive loop (trapErrors=%llu, strictQaErrors=%llu)",
                    static_cast<unsigned long long>(headlessErrorTrapCount()),
                    static_cast<unsigned long long>(diagnostics::CrashAndTelemetry::strictQaErrorCount()));
                diagnostics::CrashAndTelemetry::flushLogs();
                teardownSubsystems(LifecycleState::Failed);
                return false;
            }
        }
        if (ax::PoolManager* poolMgr = ax::PoolManager::getInstance()) {
            if (ax::AutoreleasePool* curPool = poolMgr->getCurrentPool()) {
                curPool->clear();
            }
        }
        if (!unthrottled) {
            std::this_thread::sleep_for(std::chrono::milliseconds(16));
        }
    }

    lua_settop(L, 0);
    diagnostics::CrashAndTelemetry::flushLogs();
    if (headlessErrorTrapCount() > 0) {
        teardownSubsystems(LifecycleState::Failed);
        return false;
    }
    teardownSubsystems(LifecycleState::Terminated);
    return true;
}


void AppDelegate::configureFileUtils() {
    gclient::assets::InstallBtDecryptHook(ax::FileUtils::getInstance());
    auto tryMountPakIn = [](const std::string& dir) {
        if (dir.empty()) return;
        std::error_code ec;
        const fs::path pakPath = utf8ToFsPath(dir) / "omg3q_assets.pak";
        if (fs::is_regular_file(pakPath, ec)) gclient::assets::MountAssetPak(pakPath.u8string());
    };
    tryMountPakIn(m_config.resourcesDir);
    if (m_config.baseAssetsDir != m_config.resourcesDir) tryMountPakIn(m_config.baseAssetsDir);

    ax::FileUtils* fileUtils = ax::FileUtils::getInstance();
    if (m_config.validateAssetsOnly || m_config.headlessServer || isHeadlessEnvironmentActive()) {
        fileUtils->setPopupNotify(false);
    }

    if (!m_config.writableDir.empty()) {
        std::error_code ec;
        fs::create_directories(utf8ToFsPath(m_config.writableDir), ec);
        std::string writableSlash = toForwardSlash(m_config.writableDir);
        if (!writableSlash.empty() && writableSlash.back() != '/') writableSlash.push_back('/');
        setConfiguredWritableDirSnapshot(writableSlash);
        fileUtils->setWritablePath(writableSlash);
#ifdef _WIN32
        writeEnvUtf8("GCLIENT_WRITABLE_DIR", writableSlash);
#endif
    }

    if (m_config.skipHotupdate) {
        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Info, "AppDelegate",
            "skipHotupdate=true: bypassing writable/Resources and hotfix search-path overlays");
    }

#ifdef _WIN32
    if (!m_config.resourcesDir.empty()) writeEnvUtf8("GCLIENT_RESOURCES_DIR", toForwardSlash(m_config.resourcesDir));
    if (!m_config.baseAssetsDir.empty()) writeEnvUtf8("GCLIENT_BASE_ASSETS_DIR", toForwardSlash(m_config.baseAssetsDir));
#endif

    std::vector<std::string> searchPaths;
    std::unordered_set<std::string> seenPaths;
    for (const fs::path& root : collectOrderedAssetRootPaths(m_config)) {
        appendSearchLayer(searchPaths, seenPaths, fsPathToUtf8(root));
    }

    if (const std::string appRoot = toForwardSlash(fileUtils->getAppRoot()); !appRoot.empty()) {
        const std::string axslcPath = (appRoot.back() == '/') ? (appRoot + "axslc") : (appRoot + "/axslc");
        if (seenPaths.insert(axslcPath).second) searchPaths.push_back(axslcPath);
        if (seenPaths.insert(appRoot).second) searchPaths.push_back(appRoot);
    }

    m_initialSearchPaths = searchPaths;
    setInitialSearchPathsSnapshot(searchPaths);
    fileUtils->setSearchPaths(searchPaths);
    fileUtils->purgeCachedEntries();

    if (bt::Platform* platform = bt::Platform::getInstance()) {
        if (!m_config.baseAssetsDir.empty()) platform->setResourceRoot(toForwardSlash(m_config.baseAssetsDir));
        else if (!m_config.resourcesDir.empty()) platform->setResourceRoot(toForwardSlash(m_config.resourcesDir));

        platform->setLogHandler([](const std::string& level, const std::string& message) {
            const auto lvl = (level == "error") ? diagnostics::LogLevel::Error : diagnostics::LogLevel::Info;
            diagnostics::CrashAndTelemetry::log(lvl, "bt::Platform", "%s", message.c_str());
        });
        platform->setWebViewBridgeHandler(
            [](const std::string& action, int x, int y, int width, int height, const std::string& url) {
                if (!AppDelegate::isLifecycleReady()) return;
                auto* webView = gclient::ui::ZYWebViewWin32::getInstance();
                if (!webView) return;
                if (action == "displayWebView") webView->displayWebView(x, y, width, height);
                else if (action == "updateURL") webView->updateURL(url);
                else if (action == "removeWebView") webView->removeWebView();
            });
    }

    gclient::assets::InstallBtDecryptHook(fileUtils);
}

} // namespace gclient
