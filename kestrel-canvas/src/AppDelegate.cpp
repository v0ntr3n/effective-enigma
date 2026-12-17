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
#include "assets/PbGuiLoader.h"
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

namespace app_detail {

namespace fs = std::filesystem;
using gclient::common::normalizePosixDirPath;
using gclient::common::parseBoundedInt;
using gclient::common::stripUtf8Bom;
using gclient::common::toForwardSlash;
using gclient::utf8::collectBootstrapEnvMap;
using gclient::utf8::firstNonEmptyEnv;
using gclient::utf8::fsPathToUtf8;
using gclient::utf8::hasBootstrapEnvPrefix;
using gclient::utf8::readEnvBool;
using gclient::utf8::utf8ToFsPath;
using gclient::utf8::writeEnvUtf8;

std::mutex                     g_writableDirMutex;
std::string                    g_configuredWritableDir;
std::mutex                     g_initialPathsMutex;
std::vector<std::string>       g_initialSearchPathsSnapshot;
gclient::vfs::KestrelScriptVFS g_scriptVfs;
bool                           g_scriptVfsMounted = false;
std::atomic<bool>              g_validateAssetsOnly{false};
std::atomic<bool>              g_headlessServerMode{false};
std::atomic<AppDelegate*>      g_activeAppInstance{nullptr};

constexpr float kDesignWidth             = 1136.0f;
constexpr float kDesignHeight            = 640.0f;
constexpr float kTargetAnimationInterval = 1.0f / 60.0f;

void tryMountBundledScriptVfs(const AppConfig& cfg) {
    if (g_scriptVfsMounted) return;
    const std::string envVfs = firstNonEmptyEnv({"KESTREL_SCRIPT_VFS", "GCLIENT_SCRIPT_VFS"});
    std::vector<fs::path> candidates;
    if (!envVfs.empty()) candidates.push_back(utf8ToFsPath(envVfs));
    if (!cfg.resourcesDir.empty()) {
        const fs::path res = utf8ToFsPath(cfg.resourcesDir);
        candidates.push_back(res / "kestrel_scripts.vfs");
        candidates.push_back(res.parent_path() / "kestrel_scripts.vfs");
    }
    std::error_code ec;
    for (const auto& c : candidates) {
        if (fs::is_regular_file(c, ec) && g_scriptVfs.open(fsPathToUtf8(c))) {
            g_scriptVfsMounted = true;
            break;
        }
    }
}

int luaKestrelVfsI18nGet(lua_State* L) {
    size_t locLen = 0, keyLen = 0;
    const char* loc = luaL_checklstring(L, 1, &locLen);
    const char* key = luaL_checklstring(L, 2, &keyLen);
    if (g_scriptVfsMounted) {
        if (auto hit = g_scriptVfs.lookupI18n(std::string_view(loc, locLen), std::string_view(key, keyLen))) {
            lua_pushlstring(L, hit->data(), hit->size());
            return 1;
        }
    }
    lua_pushnil(L);
    return 1;
}

std::string getConfiguredWritableDirSnapshot() {
    std::lock_guard<std::mutex> lock(g_writableDirMutex);
    return g_configuredWritableDir;
}

void setConfiguredWritableDirSnapshot(std::string dir) {
    std::lock_guard<std::mutex> lock(g_writableDirMutex);
    g_configuredWritableDir = std::move(dir);
}

std::vector<std::string> getInitialSearchPathsSnapshot() {
    std::lock_guard<std::mutex> lock(g_initialPathsMutex);
    return g_initialSearchPathsSnapshot;
}

void setInitialSearchPathsSnapshot(std::vector<std::string> paths) {
    std::lock_guard<std::mutex> lock(g_initialPathsMutex);
    g_initialSearchPathsSnapshot = std::move(paths);
}

template <typename T, typename = void>
struct HasClearLuaStateNoArg : std::false_type {};
template <typename T>
struct HasClearLuaStateNoArg<T, std::void_t<decltype(T::clearLuaState())>> : std::true_type {};

template <typename T = diagnostics::CrashAndTelemetry>
void clearTelemetryLuaStateBeforeTeardown() {
    if constexpr (HasClearLuaStateNoArg<T>::value) T::clearLuaState();
}

bool isRenderViewZeroOrMinimized(ax::RenderViewImpl* rv) {
    if (!rv) return true;
#ifdef _WIN32
    if (HWND hwnd = rv->getWin32Window()) {
        if (!::IsWindow(hwnd) || ::IsIconic(hwnd)) return true;
        RECT rc{};
        if (::GetClientRect(hwnd, &rc) && ((rc.right - rc.left) < 1 || (rc.bottom - rc.top) < 1)) return true;
    }
#endif
    const ax::Vec2 frameSz = rv->getFrameSize();
    return frameSz.width < 1.0f || frameSz.height < 1.0f ||
           !std::isfinite(frameSz.width) || !std::isfinite(frameSz.height);
}

bool isHeadlessEnvironmentActive() {
    return g_validateAssetsOnly.load(std::memory_order_acquire) ||
           g_headlessServerMode.load(std::memory_order_acquire) ||
           readEnvBool({
               "KESTREL_HEADLESS", "KESTREL_HEADLESS_SERVER",
               "COBALT_HEADLESS", "COBALT_HEADLESS_SERVER",
               "GCLIENT_HEADLESS", "GCLIENT_SUPPRESS_MESSAGEBOX",
               "CI", "GITHUB_ACTIONS"
           }, false);
}

class AlertDialogGate {
public:
    static constexpr std::size_t kMaxPopupsPerProcess = 3;

    bool shouldDisplayPopup(const std::string& messageText, bool nonInteractive) {
        if (nonInteractive) return false;
        std::lock_guard<std::mutex> lock(m_mutex);
        if (m_seenMessages.find(messageText) != m_seenMessages.end()) return false;
        if (m_shownCount >= kMaxPopupsPerProcess) return false;
        m_seenMessages.insert(messageText);
        ++m_shownCount;
        return true;
    }

private:
    std::mutex                      m_mutex;
    std::unordered_set<std::string> m_seenMessages;
    std::size_t                     m_shownCount = 0;
};

AlertDialogGate& sharedAlertDialogGate() {
    static AlertDialogGate* s_gate = new AlertDialogGate();
    return *s_gate;
}

bool shouldDisplayAlertDialogPopup(const std::string& messageText, bool nonInteractive) {
    return sharedAlertDialogGate().shouldDisplayPopup(messageText, nonInteractive);
}

void maybeShowWin32AlertPopup(const std::string& titleStr, const std::string& msgStr, bool showAlert) {
#ifdef _WIN32
    if (!showAlert) return;
    std::thread([t = titleStr, m = msgStr]() {
        static std::mutex* s_dialogMutex = new std::mutex();
        std::lock_guard<std::mutex> guard(*s_dialogMutex);
        const std::wstring wTitle = gclient::utf8::utf8ToWide(t);
        const std::wstring wMsg   = gclient::utf8::utf8ToWide(m);
        ::MessageBoxW(
            nullptr,
            wMsg.empty() ? L"(error)" : wMsg.c_str(),
            wTitle.empty() ? L"Game Client" : wTitle.c_str(),
            MB_OK | MB_ICONWARNING | MB_SETFOREGROUND);
    }).detach();
#else
    (void)titleStr;
    (void)msgStr;
    (void)showAlert;
#endif
}

update::HotUpdaterConfig makeHotUpdaterConfig(const AppConfig& cfg) {
    update::HotUpdaterConfig hotCfg;
    hotCfg.patchRootDir = utf8ToFsPath(cfg.hotfixDir);
    const std::string& baseStr = !cfg.baseAssetsDir.empty() ? cfg.baseAssetsDir : cfg.resourcesDir;
    if (!baseStr.empty()) hotCfg.baseResourcesDir = utf8ToFsPath(baseStr);
    return hotCfg;
}

std::vector<fs::path> collectOrderedAssetRootPaths(const AppConfig& cfg) {
    std::vector<fs::path> roots;
    std::error_code ec;

    if (!cfg.skipHotupdate) {
        if (!cfg.writableDir.empty()) roots.push_back(utf8ToFsPath(cfg.writableDir) / "Resources");
        if (!cfg.hotfixDir.empty()) {
            update::AtomicHotUpdater updater(makeHotUpdaterConfig(cfg));
            const auto health = updater.initializeAndCheckStartupHealth();
            if (health.hasActiveOverlay && !health.activeOverlayPath.empty()) {
                roots.push_back(health.activeOverlayPath);
            }
            roots.push_back(utf8ToFsPath(cfg.hotfixDir));
        }
    }

    if (!cfg.resourcesDir.empty()) {
        const fs::path primaryRes = utf8ToFsPath(cfg.resourcesDir);
        const fs::path parentDir  = primaryRes.parent_path();
        if (!parentDir.empty() && primaryRes.filename() == "Resources") {
            const fs::path siblingConverted = parentDir / "Resources_Axmol_Converted";
            if (fs::is_directory(siblingConverted, ec)) roots.push_back(siblingConverted);
            ec.clear();
        }
        roots.push_back(primaryRes);
        if (!parentDir.empty() && primaryRes.filename() == "Resources_Axmol_Converted") {
            const fs::path siblingLegacy = parentDir / "Resources";
            if (fs::is_directory(siblingLegacy, ec)) roots.push_back(siblingLegacy);
            ec.clear();
        }
    }

    if (!cfg.baseAssetsDir.empty()) roots.push_back(utf8ToFsPath(cfg.baseAssetsDir));
    return roots;
}

void appendSearchLayer(std::vector<std::string>& searchPaths,
                       std::unordered_set<std::string>& seen,
                       std::string_view rawRoot) {
    const std::string layerRoot = normalizePosixDirPath(rawRoot);
    if (layerRoot.empty()) return;

    const std::string prefix = (layerRoot.back() == '/') ? layerRoot : (layerRoot + "/");
    for (const std::string& p : {
             layerRoot, prefix + "scripts", prefix + "res",
             prefix + "database", prefix + "res/database", prefix + "res/jsonUI"}) {
        if (seen.insert(p).second) searchPaths.push_back(p);
    }
}

int loadDecryptedLuaChunk(lua_State* L,
                          const std::string& primaryRel,
                          const std::string& fallbackRel,
                          const std::string& chunkLabel,
                          bool& outFound) {
    // Check writable hot-update overlay on disk first so AtomicHotUpdater patches are never shadowed by packed VFS.
    auto tryLoadWritableOverlay = [&](const std::string& rel) -> int {
        if (rel.empty()) return -1;
        auto* fu = ax::FileUtils::getInstance();
        if (!fu) return -1;
        const std::string writable = fu->getWritablePath();
        if (writable.empty()) return -1;
        const std::string full = fu->fullPathForFilename(rel);
        if (full.empty() || full.rfind(writable, 0) != 0) return -1;
        unsigned long ovSz = 0;
        unsigned char* ovBuf = gclient::assets::LoadAndDecryptFileData(rel, &ovSz);
        if (!ovBuf || ovSz == 0) {
            delete[] ovBuf;
            return -1;
        }
        outFound = true;
        const std::string_view stripped = stripUtf8Bom(
            std::string_view(reinterpret_cast<const char*>(ovBuf), static_cast<size_t>(ovSz)));
        const std::string chunkName = "@" + chunkLabel;
        const int st = luaL_loadbuffer(L, stripped.data(), stripped.size(), chunkName.c_str());
        delete[] ovBuf;
        return st;
    };
    if (int ov = tryLoadWritableOverlay(primaryRel); ov != -1) return ov;
    if (int ov = tryLoadWritableOverlay(fallbackRel); ov != -1) return ov;

    if (g_scriptVfsMounted && g_scriptVfs.isOpen()) {
        if (auto hit = g_scriptVfs.lookupModuleOrPath(primaryRel)) {
            outFound = true;
            return g_scriptVfs.loadIntoLua(L, *hit);
        }
        if (!fallbackRel.empty()) {
            if (auto hit2 = g_scriptVfs.lookupModuleOrPath(fallbackRel)) {
                outFound = true;
                return g_scriptVfs.loadIntoLua(L, *hit2);
            }
        }
    }
    unsigned long sz = 0;
    unsigned char* buf = gclient::assets::LoadAndDecryptFileData(primaryRel, &sz);
    if ((!buf || sz == 0) && !fallbackRel.empty()) {
        delete[] buf;
        buf = gclient::assets::LoadAndDecryptFileData(fallbackRel, &sz);
    }
    if (!buf || sz == 0) {
        delete[] buf;
        outFound = false;
        return LUA_ERRFILE;
    }
    outFound = true;
    const std::string_view stripped = stripUtf8Bom(
        std::string_view(reinterpret_cast<const char*>(buf), static_cast<size_t>(sz)));
    const std::string chunkName = "@" + chunkLabel;
    const int status = luaL_loadbuffer(L, stripped.data(), stripped.size(), chunkName.c_str());
    delete[] buf;
    return status;
}

int luaLoadDecryptedScriptChunk(lua_State* L) {
    const char* rawPath = luaL_checkstring(L, 1);
    if (!rawPath || !*rawPath) {
        lua_pushnil(L);
        lua_pushliteral(L, "empty script path");
        return 2;
    }

    const std::string candidate = toForwardSlash(rawPath);
    const std::string stripped = candidate.starts_with("scripts/") ? candidate.substr(8) : std::string{};
    bool found = false;
    const int status = loadDecryptedLuaChunk(L, candidate, stripped, candidate, found);
    if (!found) {
        lua_pushnil(L);
        lua_pushfstring(L, "cannot open '%s' via Axmol FileUtils", rawPath);
        return 2;
    }
    if (status != 0) {
        const std::string savedErr = gclient::lua_bind::optString(L, -1, "syntax error");
        lua_pop(L, 1);
        lua_pushnil(L);
        lua_pushlstring(L, savedErr.data(), savedErr.size());
        return 2;
    }
    return 1;
}

int gclientLuaLoader(lua_State* L) {
    std::string modName = luaL_checkstring(L, 1);
    if (modName.ends_with(".lua")) modName.resize(modName.size() - 4);
    std::replace(modName.begin(), modName.end(), '.', '/');
    const std::string relFile = modName + ".lua";
    const std::string scriptsFallback = relFile.starts_with("scripts/") ? std::string{} : ("scripts/" + relFile);

    bool found = false;
    const int loadStatus = loadDecryptedLuaChunk(L, relFile, scriptsFallback, relFile, found);
    if (!found) {
        lua_pushfstring(L, "\n\t[gclientLuaLoader] cannot find '%s'", relFile.c_str());
        return 1;
    }
    return (loadStatus != 0) ? lua_error(L) : 1;
}

void pauseAnimationAndAudio(ax::Director* director) {
    if (director) director->stopAnimation();
    if (auto* audio = CocosDenshion::SimpleAudioEngine::sharedEngine()) {
        audio->pauseBackgroundMusic();
        audio->pauseAllEffects();
    }
    diagnostics::CrashAndTelemetry::flushLogs();
}

} // namespace app_detail

using namespace app_detail;

class AppDelegate::FrameTicker final : public ax::Object {
public:
    void resetWallClock() noexcept { m_hasLastWallTick = false; }

    void onTick(float /*scaledDt*/) {
        AppDelegate* app = AppDelegate::activeInstance();
        if (!app || !app->isReady()) return;

        if (app->m_pendingSoftRestart.exchange(false, std::memory_order_acq_rel)) {
            resetWallClock();
            app->performSoftRestart();
            return;
        }

        const auto now = std::chrono::steady_clock::now();
        float wallDt = kTargetAnimationInterval;
        if (m_hasLastWallTick) {
            const float raw = std::chrono::duration<float>(now - m_lastWallTick).count();
            if (std::isfinite(raw) && raw >= 0.0f) {
                wallDt = std::min(raw, 1.0f);
            }
        }
        m_lastWallTick    = now;
        m_hasLastWallTick = true;

        if (bt::Platform* platform = bt::Platform::getInstance()) platform->tickLoop();
        if (auto* webView = gclient::ui::ZYWebViewWin32::getInstance()) webView->pollMainThread();
        if (gclient::net::CNetwork* network = gclient::net::CNetwork::sharedNetwork()) network->update(wallDt);
        diagnostics::CrashAndTelemetry::recordFrame(wallDt);
        if (diagnostics::UiDevToolsServer::instance().isRunning()) {
            if (auto* eng = ax::LuaEngine::getInstance();
                eng && eng->getLuaStack() && eng->getLuaStack()->getLuaState()) {
                diagnostics::UiDevToolsServer::instance().pollMainThread(eng->getLuaStack()->getLuaState());
            }
        }

        static int s_frame = 0;
        if (++s_frame == 60) {
            auto* scene = ax::Director::getInstance()->getRunningScene();
            diagnostics::CrashAndTelemetry::log(
                diagnostics::LogLevel::Info, "AppDelegate", "Frame 60: runningScene=%p children=%zu",
                static_cast<void*>(scene), scene ? static_cast<std::size_t>(scene->getChildrenCount()) : 0u);
        } else if (s_frame == 90) {
            const std::string shotName = firstNonEmptyEnv({"KESTREL_SCREENSHOT_NAME", "GCLIENT_SCREENSHOT_NAME"});
            if (shotName.empty()) return;
            auto* director = ax::Director::getInstance();
            auto* rv = director ? dynamic_cast<ax::RenderViewImpl*>(director->getRenderView()) : nullptr;
            if (!director || isRenderViewZeroOrMinimized(rv)) return;
            if (auto* scene = director->getRunningScene()) {
                const auto winSize = director->getWinSize();
                if (std::isfinite(winSize.width) && std::isfinite(winSize.height) &&
                    winSize.width >= 1.0f && winSize.height >= 1.0f) {
                    if (auto* rt = ax::RenderTexture::create(
                            static_cast<int>(winSize.width), static_cast<int>(winSize.height),
                            ax::backend::PixelFormat::RGBA8, ax::backend::PixelFormat::D24S8)) {
                        rt->beginWithClear(0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 0);
                        scene->visit();
                        rt->end();
                        rt->saveToFile(shotName, ax::Image::Format::PNG);
                        diagnostics::CrashAndTelemetry::log(
                            diagnostics::LogLevel::Info, "AppDelegate", "Saved screenshot %s", shotName.c_str());
                    }
                }
            }
        }
    }

private:
    std::chrono::steady_clock::time_point m_lastWallTick{};
    bool                                  m_hasLastWallTick = false;
};

AppDelegate* AppDelegate::activeInstance() noexcept {
    return g_activeAppInstance.load(std::memory_order_acquire);
}

bool AppDelegate::hasActiveInstance() noexcept { return activeInstance() != nullptr; }

bool AppDelegate::isLifecycleReady() noexcept {
    AppDelegate* inst = activeInstance();
    return inst != nullptr && inst->isReady();
}

bool AppDelegate::isBootstrappingLua() noexcept {
    AppDelegate* inst = activeInstance();
    return inst != nullptr && inst->m_bootstrappingLua.load(std::memory_order_acquire);
}

class AppDelegate::ScopedBootstrapKeepalive final {
public:
    static constexpr int kLuaInstructionHookInterval = 25000;

    ScopedBootstrapKeepalive(AppDelegate* app, lua_State* L) noexcept : m_app(app) {
        if (!m_app || m_app->m_config.headlessServer || m_app->m_config.validateAssetsOnly) return;
        m_active = true;
        m_prevBootstrapping = m_app->m_bootstrappingLua.exchange(true, std::memory_order_acq_rel);
        gclient::assets::SetStartupKeepaliveCallback(&AppDelegate::onStartupKeepaliveTick);
        m_app->pumpStartupKeepaliveIfNeeded();

        if (L != nullptr && lua_gethook(L) == nullptr) {
            lua_sethook(L, &ScopedBootstrapKeepalive::luaCountHook, LUA_MASKCOUNT, kLuaInstructionHookInterval);
            m_hookedState = L;
        }
    }

    ~ScopedBootstrapKeepalive() {
        if (m_hookedState != nullptr && lua_gethook(m_hookedState) == &ScopedBootstrapKeepalive::luaCountHook) {
            lua_sethook(m_hookedState, nullptr, 0, 0);
        }
        if (m_active && m_app != nullptr) {
            if (!m_prevBootstrapping) gclient::assets::SetStartupKeepaliveCallback(nullptr);
            m_app->m_bootstrappingLua.store(m_prevBootstrapping, std::memory_order_release);
        }
    }

    ScopedBootstrapKeepalive(const ScopedBootstrapKeepalive&) = delete;
    ScopedBootstrapKeepalive& operator=(const ScopedBootstrapKeepalive&) = delete;

private:
    static void luaCountHook(lua_State*, lua_Debug*) { AppDelegate::onStartupKeepaliveTick(); }

    AppDelegate* m_app               = nullptr;
    lua_State*   m_hookedState       = nullptr;
    bool         m_active            = false;
    bool         m_prevBootstrapping = false;
};

void AppDelegate::onStartupKeepaliveTick() noexcept {
    if (AppDelegate* inst = activeInstance()) inst->pumpStartupKeepaliveIfNeeded();
}

void AppDelegate::pumpStartupKeepaliveIfNeeded() noexcept {
    if (m_config.headlessServer || m_config.validateAssetsOnly) return;
    if (!m_bootstrappingLua.load(std::memory_order_acquire)) return;
    if (std::this_thread::get_id() != m_mainThreadId || m_inKeepalivePump) return;

    const auto st = m_lifecycleState.load(std::memory_order_acquire);
    if (st == LifecycleState::ShuttingDown || st == LifecycleState::Terminated || st == LifecycleState::Failed) return;

    constexpr auto kKeepaliveInterval = std::chrono::milliseconds(35);
    const auto now = std::chrono::steady_clock::now();
    if (m_lastKeepalivePump != std::chrono::steady_clock::time_point{} &&
        (now - m_lastKeepalivePump) < kKeepaliveInterval) {
        return;
    }

    ax::Director* director = ax::Director::getInstance();
    if (!director) return;
    auto* renderView = dynamic_cast<ax::RenderViewImpl*>(director->getRenderView());
    if (!renderView || !renderView->isGfxContextReady()) return;

    m_inKeepalivePump = true;
    m_lastKeepalivePump = now;

    // Suspend EventDispatcher while pumping OS messages during synchronous Lua execution so
    // LuaStack::executeFunctionByHandler() cannot clobber the active Lua call stack.
    ax::EventDispatcher* dispatcher = director->getEventDispatcher();
    const bool prevDispatcherEnabled = (dispatcher != nullptr) && dispatcher->isEnabled();
    if (prevDispatcherEnabled) dispatcher->setEnabled(false);
    renderView->pollEvents();
    if (prevDispatcherEnabled) dispatcher->setEnabled(true);

    if (renderView->windowShouldClose() &&
        !m_windowClosedDuringBootstrap.exchange(true, std::memory_order_acq_rel)) {
        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Info, "AppDelegate",
            "Window close requested during Lua bootstrap; deferring clean shutdown until bootstrap unwinds");
#ifdef _WIN32
        if (HWND hwnd = renderView->getWin32Window(); hwnd && ::IsWindow(hwnd)) ::ShowWindow(hwnd, SW_HIDE);
#endif
    }

    m_inKeepalivePump = false;
}

void AppDelegate::paintInitialDarkBootstrapFrame(ax::Director* director,
                                                 ax::RenderViewImpl* renderView) {
    if (!director || !renderView || !renderView->isGfxContextReady() || renderView->windowShouldClose()) return;
    if (m_config.noRender || m_config.hiddenWindow) {
        renderView->pollEvents();
        director->setNextDeltaTimeZero(true);
        m_lastKeepalivePump = std::chrono::steady_clock::now();
        return;
    }

    ax::EventDispatcher* dispatcher = director->getEventDispatcher();
    const bool prevDispatcherEnabled = (dispatcher != nullptr) && dispatcher->isEnabled();
    if (prevDispatcherEnabled) dispatcher->setEnabled(false);

    if (!isRenderViewZeroOrMinimized(renderView)) {
        const bool prevStats = director->isStatsDisplay();
        if (prevStats) director->setStatsDisplay(false);
        const ax::Color4F prevClearColor =
            director->getRenderer() ? director->getRenderer()->getClearColor() : ax::Color4F::BLACK;
        director->setClearColor(ax::Color4F(0.05f, 0.06f, 0.08f, 1.0f));
        for (int pass = 0; pass < 2 && !renderView->windowShouldClose(); ++pass) {
            director->setNextDeltaTimeZero(true);
            director->drawScene();
        }
        director->setClearColor(prevClearColor);
        if (prevStats) director->setStatsDisplay(true);
    } else {
        renderView->pollEvents();
    }

    if (prevDispatcherEnabled) dispatcher->setEnabled(true);
    director->setNextDeltaTimeZero(true);
    m_lastKeepalivePump = std::chrono::steady_clock::now();
}

AppDelegate::AppDelegate(const AppConfig& config) : m_config(config) {
    resolveBootstrapEnvironment();
    g_validateAssetsOnly.store(m_config.validateAssetsOnly, std::memory_order_release);
    g_headlessServerMode.store(m_config.headlessServer, std::memory_order_release);
    g_activeAppInstance.store(this, std::memory_order_release);
}

AppDelegate::~AppDelegate() {
    shutdown();
    AppDelegate* expected = this;
    g_activeAppInstance.compare_exchange_strong(expected, nullptr, std::memory_order_acq_rel);
}

void AppDelegate::shutdown() { teardownSubsystems(LifecycleState::Terminated); }

void AppDelegate::stopNativeSubsystemsBeforeDirectorReset() {
    if (m_nativeSubsystemsStopped.exchange(true, std::memory_order_acq_rel)) return;
    m_pendingSoftRestart.store(false, std::memory_order_release);

#ifdef _WIN32
    gclient::ui::Win32DesktopBridge::instance().detach();
#endif
    if (auto* webView = gclient::ui::ZYWebViewWin32::getInstance()) webView->shutdown();

    diagnostics::UiDevToolsServer::instance().stop();
    removeTurboNoRenderHooks();
    unscheduleNativeLoops();
    if (auto* net = gclient::net::CNetwork::peekSharedNetwork()) net->resetForRestart(false);
    ResetLuaHelpersForSoftRestart(true);

    if (bt::Platform* platform = bt::Platform::getInstance()) {
        platform->setWebViewBridgeHandler(nullptr);
        platform->setCallbackHandler(nullptr);
        platform->setSyncCallbackHandler(nullptr);
        platform->setLogHandler(nullptr);
    }

    gclient::bindings::shutdownLuaHttpClient();
    gclient::net::CNetwork::destroySharedNetwork();
    gclient::assets::PbGuiLoader::ClearParsedPbCache();
    if (auto* cfgMgr = CConfigurationManager::sharedConfigurationManager(false)) cfgMgr->closeAllDbs();

    if (auto* audio = CocosDenshion::SimpleAudioEngine::sharedEngine()) {
        audio->stopAllEffects();
        audio->stopBackgroundMusic(true);
    }
}

void AppDelegate::drainLuaCachesBeforeEngineDestroy() {
    auto* mgr = ax::ScriptEngineManager::getInstance();
    if (!mgr || !mgr->getScriptEngine()) return;

    if (auto* engine = ax::LuaEngine::getInstance(); engine && engine->getLuaStack()) {
        if (lua_State* L = engine->getLuaStack()->getLuaState()) {
            static constexpr const char* kPreTeardownLuaCleanup = R"LUA(
                do
                  if type(package) == "table" and type(package.loaded) == "table" then
                    local jcache = package.loaded["ui.JsonUiCache"] or package.loaded["scripts.ui.JsonUiCache"]
                    if type(jcache) == "table" and type(jcache.ins) == "function" then
                      local ok, inst = pcall(jcache.ins, jcache)
                      if ok and type(inst) == "table" and type(inst.clearAll) == "function" then
                        pcall(inst.clearAll, inst)
                      end
                    end
                  end
                  if CCNotificationCenter and type(CCNotificationCenter.sharedNotificationCenter) == "function" then
                    pcall(function() CCNotificationCenter:sharedNotificationCenter():purgeNotificationCenter() end)
                  end
                end
            )LUA";
            if (luaL_dostring(L, kPreTeardownLuaCleanup) != 0) lua_pop(L, 1);
            lua_gc(L, LUA_GCCOLLECT, 0);
            lua_settop(L, 0);
        }
    }

    if (!m_config.headlessServer && !m_config.validateAssetsOnly) {
        if (auto* poolMgr = ax::PoolManager::getInstance()) {
            if (auto* pool = poolMgr->getCurrentPool()) pool->clear();
        }
    }
}

void AppDelegate::teardownSubsystems(LifecycleState terminalState) {
    const LifecycleState cur = m_lifecycleState.load(std::memory_order_acquire);
    if (cur == LifecycleState::Uninitialized) {
        m_lifecycleState.store(terminalState, std::memory_order_release);
        return;
    }
    if ((cur == LifecycleState::Terminated || cur == LifecycleState::Failed) &&
        m_scriptEngineDestroyed.load(std::memory_order_acquire)) {
        if (terminalState == LifecycleState::Terminated) {
            m_lifecycleState.store(terminalState, std::memory_order_release);
        }
        return;
    }

    m_lifecycleState.store(LifecycleState::ShuttingDown, std::memory_order_release);
    stopNativeSubsystemsBeforeDirectorReset();

    if (!m_scriptEngineDestroyed.exchange(true, std::memory_order_acq_rel)) {
        drainLuaCachesBeforeEngineDestroy();
        clearTelemetryLuaStateBeforeTeardown();
        ax::ScriptEngineManager::destroyInstance();
        CocosDenshion::SimpleAudioEngine::end();
    }

    m_lifecycleState.store(terminalState, std::memory_order_release);
}

int AppDelegate::executeBootstrapScript(ax::LuaEngine* engine, const std::string& scriptPath) {
    if (!engine || !engine->getLuaStack() || !engine->getLuaStack()->getLuaState()) return -1;

    lua_State* L = engine->getLuaStack()->getLuaState();
    ScopedBootstrapKeepalive keepaliveScope(this, L);
    engine->getLuaStack()->clean();
    lua_settop(L, 0);
    installKestrelBootstrapTable(L);

    std::string target = toForwardSlash(scriptPath);
    auto* fu = ax::FileUtils::getInstance();
    std::string resolvedFull = fu ? fu->fullPathForFilename(target) : std::string();
    if (resolvedFull.empty() && target.starts_with("scripts/") && fu) {
        const std::string fallbackShort = target.substr(8);
        resolvedFull = fu->fullPathForFilename(fallbackShort);
        if (!resolvedFull.empty()) target = fallbackShort;
    }

    bool requiresCustomBufferLoad = !(fu && !resolvedFull.empty());
    if (!requiresCustomBufferLoad) {
        const bool prevPopup = fu->isPopupNotify();
        fu->setPopupNotify(false);
        ax::Data rawProbe = fu->getDataFromFile(resolvedFull);
        fu->setPopupNotify(prevPopup);
        if (!rawProbe.isNull() && rawProbe.getSize() >= 3) {
            const uint8_t* b = rawProbe.getBytes();
            if (gclient::assets::IsBtEncryptedBuffer(b, static_cast<size_t>(rawProbe.getSize())) ||
                (b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF)) {
                requiresCustomBufferLoad = true;
            }
        }
    }

    int status = 0;
    if (!requiresCustomBufferLoad) {
        status = engine->executeScriptFile(target.c_str());
    } else {
        lua_getglobal(L, "__G__TRACKBACK__");
        const int errFuncIdx = lua_isfunction(L, -1) ? lua_gettop(L) : 0;
        if (errFuncIdx == 0) lua_pop(L, 1);

        bool found = false;
        status = loadDecryptedLuaChunk(L, target, {}, target, found);
        if (!found) {
            diagnostics::CrashAndTelemetry::log(
                diagnostics::LogLevel::Error, "AppDelegate", "Cannot locate or decrypt entry script '%s'", target.c_str());
            lua_settop(L, 0);
            return 1;
        }
        if (status == 0) status = lua_pcall(L, 0, 0, errFuncIdx);
        if (status != 0) {
            diagnostics::CrashAndTelemetry::log(
                diagnostics::LogLevel::Error, "AppDelegate", "Lua error in '%s': %s",
                target.c_str(), gclient::lua_bind::optCString(L, -1, "(null)"));
        }
    }

    engine->getLuaStack()->clean();
    lua_settop(L, 0);
    return status;
}

void AppDelegate::performSoftRestart() {
    const bool clearAuth = m_pendingClearAuth.exchange(false, std::memory_order_acq_rel);
    if (clearAuth) clearAuthSession();
    const uint32_t restartNum = m_restartCount.fetch_add(1, std::memory_order_acq_rel) + 1;
    diagnostics::CrashAndTelemetry::log(
        diagnostics::LogLevel::Info, "AppDelegate",
        "Executing soft restart #%u (skipHotupdate=%d, clearAuth=%d)",
        restartNum, m_config.skipHotupdate ? 1 : 0, clearAuth ? 1 : 0);

    if (auto* audio = CocosDenshion::SimpleAudioEngine::sharedEngine()) {
        audio->stopAllEffects();
        audio->stopBackgroundMusic(true);
    }
    if (auto* webView = gclient::ui::ZYWebViewWin32::getInstance()) webView->removeWebView();

    gclient::net::CNetwork::destroySharedNetwork();
    gclient::assets::PbGuiLoader::ClearParsedPbCache();
    if (auto* cfgMgr = CConfigurationManager::sharedConfigurationManager(false)) cfgMgr->closeAllDbs();

    ResetLuaHelpersForSoftRestart(true);

    if (!m_config.headlessServer) {
        if (ax::Director* director = ax::Director::getInstance(); director && director->getRunningScene()) {
            director->replaceScene(ax::Scene::create());
        }
    }

    configureFileUtils();
    if (!m_config.headlessServer) scheduleNativeLoops();

    ax::LuaEngine* engine = ax::LuaEngine::getInstance();
    if (!engine || !engine->getLuaStack() || !engine->getLuaStack()->getLuaState()) {
        m_lifecycleState.store(LifecycleState::Failed, std::memory_order_release);
        return;
    }

    lua_State* L = engine->getLuaStack()->getLuaState();
    engine->getLuaStack()->clean();
    lua_settop(L, 0);

    static constexpr const char* kLuaResetSessionChunk = R"LUA(
        do
          if CCNotificationCenter and type(CCNotificationCenter.sharedNotificationCenter) == "function" then
            CCNotificationCenter:sharedNotificationCenter():purgeNotificationCenter()
          end
          local keep = {
            ["_G"] = true, ["package"] = true, ["coroutine"] = true, ["table"] = true,
            ["io"] = true, ["os"] = true, ["string"] = true, ["math"] = true,
            ["debug"] = true, ["bit"] = true, ["jit"] = true, ["ffi"] = true,
            ["jit.opt"] = true, ["jit.util"] = true, ["cjson"] = true, ["cjson.safe"] = true,
            ["amf3"] = true, ["socket.core"] = true, ["mime.core"] = true,
          }
          if type(package) == "table" and type(package.loaded) == "table" then
            local toRemove = {}
            for k, _ in pairs(package.loaded) do
              if type(k) == "string" and not keep[k] then toRemove[#toRemove + 1] = k end
            end
            for i = 1, #toRemove do package.loaded[toRemove[i]] = nil end
          end
          rawset(_G, "g", nil)
          rawset(_G, "IS_IN_TM", false)
          rawset(_G, "__KESTREL_SERVER_KEEPALIVE__", nil)
          rawset(_G, "__KESTREL_SERVER_TICK__", nil)
        end
    )LUA";

    if (luaL_dostring(L, kLuaResetSessionChunk) != 0) {
        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Error, "AppDelegate",
            "Lua session reset script error: %s", gclient::lua_bind::optCString(L, -1, "(null)"));
        lua_pop(L, 1);
    }

    if (clearAuth) {
        installKestrelBootstrapTable(L);
        lua_pushboolean(L, 1);
        lua_setglobal(L, "__KESTREL_AUTH_CLEARED__");
    }
    lua_gc(L, LUA_GCCOLLECT, 0);
    lua_settop(L, 0);

    if (m_mainThreadId == std::thread::id{}) m_mainThreadId = std::this_thread::get_id();
    const std::string entryScript = resolveEntryScriptRelativePath();
    const int status = executeBootstrapScript(engine, entryScript);
    if (!m_config.headlessServer) {
        if (ax::Director* director = ax::Director::getInstance()) director->setNextDeltaTimeZero(true);
    }
    if (status != 0) {
        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Error, "AppDelegate",
            "Soft restart #%u failed while executing '%s' (status=%d)",
            restartNum, entryScript.c_str(), status);
        diagnostics::CrashAndTelemetry::flushLogs();
        if (m_config.headlessServer) {
            m_lifecycleState.store(LifecycleState::Failed, std::memory_order_release);
        }
    }
}

void AppDelegate::scheduleNativeLoops() {
    if (m_ticker == nullptr) m_ticker = new FrameTicker();

    auto bindNativeSchedulers = [this]() {
        if (m_ticker == nullptr) return;
        if (ax::Director* director = ax::Director::getInstance()) {
            if (ax::Scheduler* scheduler = director->getScheduler()) {
                scheduler->unschedule(AX_SCHEDULE_SELECTOR(FrameTicker::onTick), m_ticker);
                scheduler->schedule(AX_SCHEDULE_SELECTOR(FrameTicker::onTick), m_ticker, 0.0f, false);
                if (CTimer* timer = CTimer::sharedTimer()) {
                    scheduler->unscheduleAllForTarget(timer);
                    scheduler->scheduleUpdate(timer, 0, false);
                }
            }
        }
        gclient_rescheduleHttpClientCallbacks();
        RescheduleLuaHelpersCallbacks();
    };

    bindNativeSchedulers();
    BTUtil::setPostUnscheduleAllHook([bindNativeSchedulers]() {
        ResetLuaHelpersForSoftRestart(false);
        bindNativeSchedulers();
    });
}

void AppDelegate::unscheduleNativeLoops() {
    BTUtil::setPostUnscheduleAllHook(nullptr);
    if (m_ticker == nullptr) return;
    if (ax::Director* director = ax::Director::getInstance()) {
        if (ax::Scheduler* scheduler = director->getScheduler()) {
            scheduler->unscheduleAllForTarget(m_ticker);
        }
    }
    m_ticker->release();
    m_ticker = nullptr;
}

bool AppDelegate::runAssetValidation() {
    ax::FileUtils* fileUtils = ax::FileUtils::getInstance();
    const std::string entryRel = resolveEntryScriptRelativePath();
    const std::string mainScriptPath = fileUtils->fullPathForFilename(entryRel);

    std::error_code ec;
    if (mainScriptPath.empty() || !fs::exists(utf8ToFsPath(mainScriptPath), ec)) {
        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Error, "AssetValidation",
            "Missing entry script '%s' under resources dir '%s'",
            entryRel.c_str(), m_config.resourcesDir.c_str());
        return false;
    }

    unsigned long dataSize = 0;
    unsigned char* data = gclient::assets::LoadAndDecryptFileData(mainScriptPath, &dataSize);
    const bool ok = (data != nullptr && dataSize > 0);
    delete[] data;
    return ok;
}

void AppDelegate::applyEffectiveAnimationInterval() {
    ax::Director* director = ax::Director::getInstance();
    if (!director) return;
    const float fg = m_foregroundAnimationInterval.load(std::memory_order_acquire);
    const auto state = windowPowerState();
    director->setAnimationInterval(perf::computeEffectiveAnimationInterval(fg, state, m_config.turboTest));
}

void AppDelegate::installTurboNoRenderHooks() {
    if (!m_config.noRender) return;
    removeTurboNoRenderHooks();
    ax::Director* director = ax::Director::getInstance();
    ax::EventDispatcher* dispatcher = director ? director->getEventDispatcher() : nullptr;
    if (!dispatcher) return;

    auto restoreSuppressedScene = [this]() {
        if (m_suppressedDrawScene != nullptr) {
            m_suppressedDrawScene->setVisible(m_suppressedDrawPrevVisible);
            m_suppressedDrawScene = nullptr;
            m_suppressedDrawPrevVisible = true;
        }
    };

    m_beforeDrawListener = dispatcher->addCustomEventListener(
        ax::Director::EVENT_BEFORE_DRAW,
        [this, restoreSuppressedScene](ax::EventCustom*) {
            restoreSuppressedScene();
            if (ax::Director* dir = ax::Director::getInstance()) {
                if (ax::Scene* scene = dir->getRunningScene()) {
                    m_suppressedDrawScene = scene;
                    m_suppressedDrawPrevVisible = scene->isVisible();
                    scene->setVisible(false);
                }
            }
        });
    m_beforeSetNextSceneListener = dispatcher->addCustomEventListener(
        ax::Director::EVENT_BEFORE_SET_NEXT_SCENE,
        [restoreSuppressedScene](ax::EventCustom*) { restoreSuppressedScene(); });
    m_afterDrawListener = dispatcher->addCustomEventListener(
        ax::Director::EVENT_AFTER_DRAW,
        [restoreSuppressedScene](ax::EventCustom*) { restoreSuppressedScene(); });
}

void AppDelegate::removeTurboNoRenderHooks() {
    if (m_suppressedDrawScene != nullptr) {
        m_suppressedDrawScene->setVisible(m_suppressedDrawPrevVisible);
        m_suppressedDrawScene = nullptr;
        m_suppressedDrawPrevVisible = true;
    }
    ax::Director* director = ax::Director::getInstance();
    ax::EventDispatcher* dispatcher = director ? director->getEventDispatcher() : nullptr;
    if (dispatcher) {
        if (m_beforeDrawListener) dispatcher->removeEventListener(m_beforeDrawListener);
        if (m_beforeSetNextSceneListener) dispatcher->removeEventListener(m_beforeSetNextSceneListener);
        if (m_afterDrawListener) dispatcher->removeEventListener(m_afterDrawListener);
    }
    m_beforeDrawListener         = nullptr;
    m_beforeSetNextSceneListener = nullptr;
    m_afterDrawListener          = nullptr;
}

void AppDelegate::setForegroundAnimationInterval(float interval) {
    m_foregroundAnimationInterval.store(perf::sanitizeAnimationInterval(interval), std::memory_order_release);
    applyEffectiveAnimationInterval();
}

void AppDelegate::setWindowFocusAndMinimizedState(bool focused, bool minimized) {
    const auto prevState = windowPowerState();
    if (prevState == perf::WindowPowerState::Focused && (!focused || minimized)) {
        if (ax::Director* director = ax::Director::getInstance()) {
            const float cur = static_cast<float>(director->getAnimationInterval());
            if (std::isfinite(cur) && cur > 0.0f) {
                m_foregroundAnimationInterval.store(perf::sanitizeAnimationInterval(cur), std::memory_order_release);
            }
        }
    }
    m_windowFocused.store(focused, std::memory_order_release);
    m_windowMinimized.store(minimized, std::memory_order_release);
    applyEffectiveAnimationInterval();
    if (m_ticker && prevState != perf::WindowPowerState::Focused &&
        perf::resolveWindowPowerState(focused, minimized) == perf::WindowPowerState::Focused) {
        m_ticker->resetWallClock();
    }
}

void AppDelegate::reconcileInitialWindowLifecycleState(ax::Director* director,
                                                       ax::RenderViewImpl* renderView) {
    const bool earlyBg = m_pendingBackground.exchange(false, std::memory_order_acq_rel);
    (void)m_pendingForeground.exchange(false, std::memory_order_acq_rel);

    if ((earlyBg || isRenderViewZeroOrMinimized(renderView)) && !m_config.turboTest && !m_config.hiddenWindow) {
        m_isInBackground.store(true, std::memory_order_release);
        m_windowMinimized.store(true, std::memory_order_release);
        pauseAnimationAndAudio(director);
    } else {
        m_isInBackground.store(false, std::memory_order_release);
        m_windowMinimized.store(false, std::memory_order_release);
        bool focused = true;
#ifdef _WIN32
        if (renderView) {
            if (HWND hwnd = renderView->getWin32Window(); hwnd && ::IsWindow(hwnd)) {
                focused = (::GetForegroundWindow() == hwnd);
            }
        }
#endif
        m_windowFocused.store(focused, std::memory_order_release);
        applyEffectiveAnimationInterval();
        if (director && renderView) {
            const ax::Vec2 winSz = director->getWinSize();
            if (!std::isfinite(winSz.width) || !std::isfinite(winSz.height) ||
                winSz.width < 1.0f || winSz.height < 1.0f) {
                renderView->setDesignResolutionSize(kDesignWidth, kDesignHeight, ResolutionPolicy::FIXED_WIDTH);
            }
        }
    }
}

bool AppDelegate::applicationDidFinishLaunching() {
    if (m_config.headlessServer) return executeHeadlessServer();

    LifecycleState expectedState = LifecycleState::Uninitialized;
    if (!m_lifecycleState.compare_exchange_strong(
            expectedState, LifecycleState::Initializing, std::memory_order_acq_rel)) {
        return expectedState == LifecycleState::Ready;
    }

    m_mainThreadId = std::this_thread::get_id();
    m_windowClosedDuringBootstrap.store(false, std::memory_order_release);
    configureFileUtils();

    ax::Director* director = ax::Director::getInstance();
    if (!director) {
        teardownSubsystems(LifecycleState::Failed);
        return false;
    }

    auto* renderView = dynamic_cast<ax::RenderViewImpl*>(director->getRenderView());
    if (!renderView) {
        const int rawW = m_config.windowWidth > 0 ? m_config.windowWidth : 1136;
        const int rawH = m_config.windowHeight > 0 ? m_config.windowHeight : 640;
        const int maxH = gclient::ui::Win32DesktopBridge::instance().maxBackbufferHeight();
        const auto [cappedW, cappedH] = perf::computeCappedBackbufferSize(rawW, rawH, maxH);
        const float w = static_cast<float>(cappedW);
        const float h = static_cast<float>(cappedH);
        renderView = ax::RenderViewImpl::createWithRect(
            "Kestrel Canvas (Axmol x64)", ax::Rect(0.0f, 0.0f, w, h), 1.0f, true);
        if (!renderView) {
            diagnostics::CrashAndTelemetry::log(
                diagnostics::LogLevel::Fatal, "AppDelegate", "Failed to create RenderViewImpl");
            diagnostics::CrashAndTelemetry::flushLogs();
            teardownSubsystems(LifecycleState::Failed);
            return false;
        }
        director->setRenderView(renderView);
    }

#ifdef _WIN32
    if (HWND hwnd = renderView->getWin32Window()) {
        gclient::ui::Win32DesktopBridge::instance().attachToWindow(hwnd);
    }
#endif

    renderView->setDesignResolutionSize(kDesignWidth, kDesignHeight, ResolutionPolicy::FIXED_WIDTH);
    m_foregroundAnimationInterval.store(kTargetAnimationInterval, std::memory_order_release);
    applyEffectiveAnimationInterval();
    director->setStatsDisplay(readEnvBool({"KESTREL_SHOW_STATS", "GCLIENT_SHOW_STATS"}, false));
    if (m_config.noRender) installTurboNoRenderHooks();

    if (m_config.validateAssetsOnly) {
        m_assetValidationOk = runAssetValidation();
        director->end();
        teardownSubsystems(m_assetValidationOk ? LifecycleState::Terminated : LifecycleState::Failed);
        return false;
    }

    paintInitialDarkBootstrapFrame(director, renderView);

    gclient::ui::Win32DesktopBridge::instance().setInitialMuted(m_config.muteAudio);
    if (m_config.muteAudio) {
        CocosDenshion::SimpleAudioEngine::setBackendDisabled(true);
        if (auto* audio = CocosDenshion::SimpleAudioEngine::sharedEngine()) {
            audio->setBackgroundMusicVolume(0.0f);
            audio->setEffectsVolume(0.0f);
        }
    }

    ax::LuaEngine* engine = ax::LuaEngine::getInstance();
    if (!engine || !engine->getLuaStack() || !engine->getLuaStack()->getLuaState()) {
        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Fatal, "AppDelegate", "Failed to initialize ax::LuaEngine");
        diagnostics::CrashAndTelemetry::flushLogs();
        director->end();
        teardownSubsystems(LifecycleState::Failed);
        return false;
    }
    ax::ScriptEngineManager::getInstance()->setScriptEngine(engine);

    lua_State* L = engine->getLuaStack()->getLuaState();
    diagnostics::CrashAndTelemetry::installLuaHooks(L);
    if (bt::Platform* platform = bt::Platform::getInstance()) {
        platform->setWebViewBridgeHandler(
            [](const std::string& action, int x, int y, int width, int height, const std::string& payload) {
                auto* wv = gclient::ui::ZYWebViewWin32::getInstance();
                if (!wv) return;
                if (action == "openCustomWebView") {
                    wv->openCustomWebView(
                        x, y, width, height,
                        gclient::json::extractStringOr(payload, "url", payload),
                        gclient::json::extractStringOr(payload, "showBg", "0") == "1",
                        gclient::json::extractStringOr(payload, "showCloseBtn", "0") == "1",
                        gclient::json::extractStringOr(payload, "html", ""));
                } else if (action == "closeCustomWebView" || action == "removeWebView") {
                    wv->removeWebView();
                } else if (action == "displayWebView") {
                    wv->displayWebView(x, y, width, height);
                } else if (action == "updateURL") {
                    wv->updateURL(payload);
                } else if (action == "setHtml") {
                    wv->setHtmlContent(payload);
                }
            });
    }

    registerLuaBindings(L);
    scheduleNativeLoops();

    const std::string entryScript = resolveEntryScriptRelativePath();
    diagnostics::CrashAndTelemetry::log(
        diagnostics::LogLevel::Info, "AppDelegate", "Executing Lua entry point: %s", entryScript.c_str());

    const int status = executeBootstrapScript(engine, entryScript);
    if (status != 0) {
        diagnostics::CrashAndTelemetry::log(
            diagnostics::LogLevel::Fatal, "AppDelegate",
            "Lua bootstrap failed (status=%d) while executing '%s'", status, entryScript.c_str());
        diagnostics::CrashAndTelemetry::flushLogs();
        director->end();
        teardownSubsystems(LifecycleState::Failed);
        return false;
    }

    auto isClosingOrQuitting = [&]() noexcept {
        return m_windowClosedDuringBootstrap.load(std::memory_order_acquire) ||
               renderView->windowShouldClose() ||
               m_lifecycleState.load(std::memory_order_acquire) == LifecycleState::ShuttingDown;
    };

    if (!isClosingOrQuitting()) {
        diagnostics::UiDevToolsServer::setVirtualFrameStepper(
            [](lua_State*, int count, float fixedDt) -> int {
                return AppDelegate::stepVirtualFrames(count, fixedDt);
            });
        if (m_config.devtoolsPort >= 0) {
            (void)executeBootstrapScript(engine, "scripts/core/ui_autotest.lua");
            diagnostics::UiDevToolsServer::instance().start("127.0.0.1", m_config.devtoolsPort, m_config.devtoolsPortFile);
        }
        if (const std::string autoScript = firstNonEmptyEnv({"KESTREL_AUTOTEST_SCRIPT", "GCLIENT_AUTOTEST_SCRIPT"});
            !autoScript.empty()) {
            diagnostics::CrashAndTelemetry::log(
                diagnostics::LogLevel::Info, "AutoTest", "Executing post-boot autotest script: %s", autoScript.c_str());
            (void)executeBootstrapScript(engine, autoScript);
        }
    }

    director->setNextDeltaTimeZero(true);

    if (!isClosingOrQuitting()) {
        LifecycleState initExpected = LifecycleState::Initializing;
        m_lifecycleState.compare_exchange_strong(initExpected, LifecycleState::Ready, std::memory_order_acq_rel);

        if (!m_config.skipHotupdate && !m_config.hotfixDir.empty()) {
            update::AtomicHotUpdater updater(makeHotUpdaterConfig(m_config));
            (void)updater.confirmStartupSuccess();
        }
        reconcileInitialWindowLifecycleState(director, renderView);
    }
    return true;
}

void AppDelegate::applicationDidEnterBackground() {
    if (m_config.turboTest || m_config.hiddenWindow) return;
    if (m_lifecycleState.load(std::memory_order_acquire) != LifecycleState::Ready ||
        m_bootstrappingLua.load(std::memory_order_acquire)) {
        m_pendingBackground.store(true, std::memory_order_release);
        m_pendingForeground.store(false, std::memory_order_release);
        return;
    }
    if (m_isInBackground.exchange(true, std::memory_order_acq_rel)) return;
    pauseAnimationAndAudio(ax::Director::getInstance());
}

void AppDelegate::applicationWillEnterForeground() {
    if (m_lifecycleState.load(std::memory_order_acquire) != LifecycleState::Ready ||
        m_bootstrappingLua.load(std::memory_order_acquire)) {
        m_pendingForeground.store(true, std::memory_order_release);
        m_pendingBackground.store(false, std::memory_order_release);
        return;
    }

    ax::Director* director = ax::Director::getInstance();
    auto* rv = director ? dynamic_cast<ax::RenderViewImpl*>(director->getRenderView()) : nullptr;
    if (!director || isRenderViewZeroOrMinimized(rv)) {
        m_pendingForeground.store(true, std::memory_order_release);
        return;
    }

    m_pendingForeground.store(false, std::memory_order_release);
    const ax::Vec2 winSz = director->getWinSize();
    if (!std::isfinite(winSz.width) || !std::isfinite(winSz.height) ||
        winSz.width < 1.0f || winSz.height < 1.0f) {
        rv->setDesignResolutionSize(kDesignWidth, kDesignHeight, ResolutionPolicy::FIXED_WIDTH);
    }

    if (!m_isInBackground.exchange(false, std::memory_order_acq_rel)) return;

    director->startAnimation();
    m_windowMinimized.store(false, std::memory_order_release);
    applyEffectiveAnimationInterval();
    if (m_ticker) m_ticker->resetWallClock();
    if (!m_config.muteAudio && !gclient::ui::Win32DesktopBridge::instance().isMuted()) {
        if (auto* audio = CocosDenshion::SimpleAudioEngine::sharedEngine()) {
            audio->resumeBackgroundMusic();
            audio->resumeAllEffects();
        }
    }
}

} // namespace gclient
