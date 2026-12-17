#pragma once

#include <atomic>
#include <cstdint>
#include <mutex>
#include <string>
#include <string_view>
#include <vector>

struct lua_State;

#if !defined(GCLIENT_STANDALONE_BUILD)
namespace ax {
class Node;
}
#endif

namespace gclient::diagnostics {

enum class InFlightChannel : uint8_t {
    Http    = 0,
    Network = 1,
    UiAnim  = 2,
};

// Lock-free CountingIdlingResource tracking pending async HTTP, socket RPC, and UI
// transitions so virtual-time test runners can wait for deterministic quiescence
// without any wall-clock sleep().
class InFlightTracker final {
public:
    static InFlightTracker& instance() noexcept;

    void increment(InFlightChannel channel, int delta = 1) noexcept;
    void decrement(InFlightChannel channel, int delta = 1) noexcept;
    void reset() noexcept;

    int count(InFlightChannel channel) const noexcept;
    int totalCount() const noexcept;
    bool isQuiescent() const noexcept { return totalCount() == 0; }

    class ScopedGuard final {
    public:
        explicit ScopedGuard(InFlightChannel ch) noexcept : m_channel(ch), m_active(true) {
            InFlightTracker::instance().increment(m_channel);
        }
        ~ScopedGuard() noexcept { release(); }
        ScopedGuard(const ScopedGuard&) = delete;
        ScopedGuard& operator=(const ScopedGuard&) = delete;
        ScopedGuard(ScopedGuard&& o) noexcept : m_channel(o.m_channel), m_active(o.m_active) {
            o.m_active = false;
        }
        ScopedGuard& operator=(ScopedGuard&& o) noexcept {
            if (this != &o) {
                release();
                m_channel = o.m_channel;
                m_active  = o.m_active;
                o.m_active = false;
            }
            return *this;
        }
        void release() noexcept {
            if (m_active) {
                m_active = false;
                InFlightTracker::instance().decrement(m_channel);
            }
        }

    private:
        InFlightChannel m_channel;
        bool            m_active = false;
    };

private:
    InFlightTracker() = default;
    std::atomic<int>& counterFor(InFlightChannel channel) noexcept;
    const std::atomic<int>& counterFor(InFlightChannel channel) const noexcept;

    std::atomic<int> m_http{0};
    std::atomic<int> m_net{0};
    std::atomic<int> m_ui{0};
};

struct AssetLoadErrorRecord {
    uint64_t    seq = 0;
    std::string category;
    std::string asset;
    std::string detail;
};

class UiDevToolsServer final {
public:
    static UiDevToolsServer& instance() noexcept;

    // Starts non-blocking localhost TCP server (port == 0 selects an OS ephemeral port).
    // Writes "127.0.0.1:<bound_port>\n" to portFilePath if non-empty.
    bool start(const std::string& bindHost, int requestedPort, const std::string& portFilePath = {});

    // Closes listener and all active client sockets cleanly.
    void stop() noexcept;

    bool isRunning() const noexcept { return m_running; }
    int boundPort() const noexcept { return m_boundPort; }
    const std::string& bindHost() const noexcept { return m_bindHost; }

    // Zero-overhead opt-in Visual / Texture Integrity Audit gate (disabled during normal gameplay).
    static bool isVisualAuditActive() noexcept;
    static void setVisualAuditEnabled(bool enabled) noexcept;
    static bool isPlaceholderEditorAsset(std::string_view asset) noexcept;
    static void recordMissingAssetLoad(std::string_view category,
                                       std::string_view assetPath,
                                       std::string_view detail = {});
    static std::vector<AssetLoadErrorRecord> snapshotAssetLoadErrors(uint64_t sinceSeq = 0);
    static void clearAssetLoadErrors() noexcept;

#if !defined(GCLIENT_STANDALONE_BUILD)
    static void tagMissingNodeVisual(ax::Node* node,
                                     std::string_view category,
                                     std::string_view assetPath);
    static void clearMissingNodeVisual(ax::Node* node) noexcept;
#endif

    // Registers native C++ Lua helpers used by `core/ui_autotest.lua`:
    //   - __GCLIENT_CAPTURE_SCREENSHOT__(outPath) -> bool
    //   - __GCLIENT_SET_TIME_SCALE__(scale)       -> bool
    //   - __GCLIENT_AUDIT_VISUALS__(rootNodeOpt)  -> visualErrorsTable, assetLoadErrorsTable
    //   - __GCLIENT_CLEAR_VISUAL_ERRORS__()       -> bool
    //   - __GCLIENT_REQUEST_QUIT__(exitCode)      -> bool
    static void installLuaHelpers(lua_State* L);

    // Polls non-blocking sockets and flushes frame-stepped async Lua settle jobs.
    // Must be called on the CCDirector main thread after CNetwork::update(dt).
    void pollMainThread(lua_State* L);

    // Unthrottled virtual-frame stepper hook registered by AppDelegate (pumps sockets,
    // steps Scheduler/CTimer by fixedDt, and drains PoolManager::getCurrentPool()->clear()).
    using VirtualFrameStepperFn = int (*)(lua_State* L, int count, float fixedDt);
    static void setVirtualFrameStepper(VirtualFrameStepperFn fn) noexcept;
    static int stepVirtualFrames(lua_State* L, int count, float fixedDt = 1.0f / 60.0f);
    static uint64_t totalVirtualFrames() noexcept;
    static void resetVirtualFrameCounter() noexcept;

    void requestQuit(int exitCode = 0) noexcept { m_quitRequested = true; m_quitExitCode = exitCode; }

    bool hasQuitRequested(int* outExitCode = nullptr) const noexcept {
        if (outExitCode) *outExitCode = m_quitExitCode;
        return m_quitRequested;
    }

private:
    struct ClientConn {
        uint64_t    id            = 0;
        intptr_t    sock          = -1;
        bool        isHttp        = false;
        bool        keepAlive     = true;
        bool        closeAfterTx  = false;
        std::string inBuf;
        std::string outBuf;
        std::size_t outOffset     = 0;
    };

    UiDevToolsServer() = default;
    ~UiDevToolsServer();
    UiDevToolsServer(const UiDevToolsServer&) = delete;
    UiDevToolsServer& operator=(const UiDevToolsServer&) = delete;

    void acceptPendingClients() noexcept;
    void readAndDispatchClient(ClientConn& client, lua_State* L);
    void flushClientWrites(ClientConn& client) noexcept;
    void enqueueResponse(ClientConn& client, const std::string& jsonBody, int httpStatus = 200);
    void pollLuaAsyncCompletions(lua_State* L);
    static void closeSocketHandle(intptr_t& s) noexcept;

    intptr_t                m_listenSock    = -1;
    bool                    m_running       = false;
    std::string             m_bindHost      = "127.0.0.1";
    int                     m_boundPort     = 0;
    uint64_t                m_nextConnId    = 1;
    std::vector<ClientConn> m_clients;
    bool                    m_quitRequested = false;
    int                     m_quitExitCode  = 0;
};

} // namespace gclient::diagnostics
