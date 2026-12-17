#pragma once

#include <atomic>
#include <chrono>
#include <cstdint>
#include <functional>
#include <map>
#include <string>
#include <string_view>
#include <thread>
#include <vector>

#include "common/KestrelPerfPolicy.h"
#include "compat/Axmol226Compat.h"

struct lua_State;
namespace ax {
class LuaEngine;
}

namespace gclient {

struct AppConfig {
    std::string resourcesDir;
    std::string baseAssetsDir;
    std::string profileDir;
    std::string writableDir;
    std::string hotfixDir;
    std::string logsDir;
    std::string dumpsDir;

    std::string mapiUrl;
    std::string gameHost;
    int         gamePort = 0;
    std::string pid;
    std::string sessionToken;
    std::string entryScript;

    int windowWidth  = 1136;
    int windowHeight = 640;

    bool muteAudio          = false;
    bool validateAssetsOnly = false;
    bool skipHotupdate      = false;
    bool headlessServer     = false;
    bool turboTest          = false;
    bool hiddenWindow       = false;
    bool noRender           = false;

    int         devtoolsPort = -1; // -1 = disabled, 0 = auto ephemeral port, 1..65535 = explicit port
    std::string devtoolsPortFile;

    std::map<std::string, std::string> bootstrapEnv;
};

class AppDelegate final : public ax::Application {
public:
    enum class LifecycleState : uint8_t {
        Uninitialized = 0,
        Initializing  = 1,
        Ready         = 2,
        Failed        = 3,
        ShuttingDown  = 4,
        Terminated    = 5
    };

    explicit AppDelegate(const AppConfig& config = AppConfig{});
    ~AppDelegate() override;

    AppDelegate(const AppDelegate&) = delete;
    AppDelegate& operator=(const AppDelegate&) = delete;

    // ax::Application lifecycle overrides
    void initGfxContextAttrs() override;
    bool applicationDidFinishLaunching() override;
    void applicationDidEnterBackground() override;
    void applicationWillEnterForeground() override;
    void applicationWillQuit() override;

    // Headless CLI --validate-assets entrypoint (runs without requiring an OpenGL context)
    bool executeHeadlessAssetValidation();

    // Headless server mode entrypoint
    bool executeHeadlessServer();

    // Unthrottled virtual-time stepper: bypasses 60 FPS wall-clock sleep, pumps
    // non-blocking sockets, steps Scheduler/CTimer by fixedDt, and drains the
    // Axmol AutoreleasePool at the end of EVERY tick.
    static int stepVirtualFrames(int count, float fixedDt = 1.0f / 60.0f);

    // Deterministic Lua VM instruction budget (`lua_sethook`) & fast `package.loaded`
    // sandbox reset for Lua-only test reuse (recreates `lua_State` on budget overflow).
    static void installLuaInstructionBudget(lua_State* L, int maxInstructions) noexcept;
    static void clearLuaInstructionBudget(lua_State* L) noexcept;
    static bool wasLuaInstructionBudgetExceeded(lua_State* L) noexcept;
    static void resetLuaPackageLoadedForTestReuse(
        lua_State* L, const std::vector<std::string>& preserveModules = {});
    static bool executeLuaChunkWithBudget(
        lua_State*& ioL,
        std::string_view chunk,
        int maxInstructions,
        std::string* outError = nullptr,
        const std::function<lua_State*()>& recreateVmFn = {});

    // Schedule a Lua soft restart on the next frame tick
    void restartGame(bool clearAuth = false);
    void clearAuthSession();
    void syncAuthSession(const std::string& pid,
                         const std::string& token,
                         const std::string& username = "");

    // Explicit ordered teardown (safe & idempotent; called prior to telemetry shutdown)
    void shutdown();

    LifecycleState lifecycleState() const noexcept {
        return m_lifecycleState.load(std::memory_order_acquire);
    }
    bool isReady() const noexcept {
        return lifecycleState() == LifecycleState::Ready;
    }
    bool isInBackground() const noexcept {
        return m_isInBackground.load(std::memory_order_acquire);
    }
    bool hasPendingForeground() const noexcept {
        return m_pendingForeground.load(std::memory_order_acquire);
    }
    bool hasPendingBackground() const noexcept {
        return m_pendingBackground.load(std::memory_order_acquire);
    }

    void setForegroundAnimationInterval(float interval);
    void setWindowFocusAndMinimizedState(bool focused, bool minimized);
    float foregroundAnimationInterval() const noexcept {
        return m_foregroundAnimationInterval.load(std::memory_order_acquire);
    }
    perf::WindowPowerState windowPowerState() const noexcept {
        return perf::resolveWindowPowerState(
            m_windowFocused.load(std::memory_order_acquire),
            m_windowMinimized.load(std::memory_order_acquire));
    }

    static AppDelegate* activeInstance() noexcept;
    static bool hasActiveInstance() noexcept;
    static bool isLifecycleReady() noexcept;
    static bool isBootstrappingLua() noexcept;

    bool assetValidationSucceeded() const noexcept { return m_assetValidationOk; }
    const AppConfig& config() const noexcept { return m_config; }

private:
    class FrameTicker;
    class ScopedBootstrapKeepalive;

    static void onStartupKeepaliveTick() noexcept;
    void pumpStartupKeepaliveIfNeeded() noexcept;
    void paintInitialDarkBootstrapFrame(ax::Director* director, ax::RenderViewImpl* renderView);

    void resolveBootstrapEnvironment();
    std::string resolveEntryScriptRelativePath() const;
    void configureFileUtils();
    void installKestrelBootstrapTable(lua_State* L);
    void registerLuaBindings(lua_State* L);
    int executeBootstrapScript(ax::LuaEngine* engine, const std::string& scriptPath);
    void performSoftRestart();
    void scheduleNativeLoops();
    void unscheduleNativeLoops();
    bool runAssetValidation();
    void applyEffectiveAnimationInterval();
    void installTurboNoRenderHooks();
    void removeTurboNoRenderHooks();
    void reconcileInitialWindowLifecycleState(ax::Director* director,
                                              ax::RenderViewImpl* renderView);
    void stopNativeSubsystemsBeforeDirectorReset();
    void drainLuaCachesBeforeEngineDestroy();
    void teardownSubsystems(LifecycleState terminalState);

    AppConfig                m_config;
    FrameTicker*             m_ticker                     = nullptr;
    bool                     m_assetValidationOk          = false;
    std::vector<std::string> m_initialSearchPaths;
    ax::EventListenerCustom* m_beforeDrawListener         = nullptr;
    ax::EventListenerCustom* m_beforeSetNextSceneListener = nullptr;
    ax::EventListenerCustom* m_afterDrawListener          = nullptr;
    ax::Scene*               m_suppressedDrawScene        = nullptr;
    bool                     m_suppressedDrawPrevVisible  = true;

    std::thread::id                       m_mainThreadId{};
    std::chrono::steady_clock::time_point m_lastKeepalivePump{};
    bool                                  m_inKeepalivePump = false;

    std::atomic<LifecycleState> m_lifecycleState{LifecycleState::Uninitialized};
    std::atomic<bool>           m_bootstrappingLua{false};
    std::atomic<bool>           m_windowClosedDuringBootstrap{false};
    std::atomic<bool>           m_nativeSubsystemsStopped{false};
    std::atomic<bool>           m_scriptEngineDestroyed{false};
    std::atomic<bool>           m_isInBackground{false};
    std::atomic<bool>           m_pendingForeground{false};
    std::atomic<bool>           m_pendingBackground{false};
    std::atomic<bool>           m_pendingSoftRestart{false};
    std::atomic<bool>           m_pendingClearAuth{false};
    std::atomic<uint32_t>       m_restartCount{0};
    std::atomic<float>          m_foregroundAnimationInterval{perf::kDefaultForegroundAnimationInterval};
    std::atomic<bool>           m_windowFocused{true};
    std::atomic<bool>           m_windowMinimized{false};
};

} // namespace gclient
