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
