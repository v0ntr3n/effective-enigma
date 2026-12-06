#include "diagnostics/UiDevToolsServer.h"

#if !defined(GCLIENT_STANDALONE_BUILD)
#include "compat/Axmol226Compat.h"
#endif
#include "diagnostics/CrashAndTelemetry.h"

#include <algorithm>
#include <cctype>
#include <cerrno>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <string_view>

extern "C" {
#include "lua.h"
#include "lauxlib.h"
}
#if !defined(GCLIENT_STANDALONE_BUILD)
#include "tolua++.h"
#endif

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <winsock2.h>
#include <ws2tcpip.h>
#else
#include <arpa/inet.h>
#include <fcntl.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <sys/socket.h>
#include <unistd.h>
#endif

namespace gclient::diagnostics {

namespace {

constexpr std::size_t kMaxClients      = 16;
constexpr std::size_t kMaxRequestBytes = 4u * 1024u * 1024u;

#ifdef _WIN32
bool ensureWinsockInitialized() noexcept {
    static bool s_init = false;
    if (!s_init) {
        WSADATA wsa{};
        if (WSAStartup(MAKEWORD(2, 2), &wsa) != 0) return false;
        s_init = true;
    }
    return true;
}

bool setSocketNonBlocking(SOCKET s) noexcept {
    u_long mode = 1;
    return ioctlsocket(s, FIONBIO, &mode) == 0;
}

bool isWouldBlockError() noexcept {
    const int err = WSAGetLastError();
    return err == WSAEWOULDBLOCK || err == WSAEINPROGRESS;
}
#else
bool setSocketNonBlocking(int fd) noexcept {
    const int flags = fcntl(fd, F_GETFL, 0);
    if (flags < 0) return false;
    return fcntl(fd, F_SETFL, flags | O_NONBLOCK) == 0;
}

bool isWouldBlockError() noexcept {
    return errno == EAGAIN || errno == EWOULDBLOCK || errno == EINTR;
}
#endif

void disableNagle(intptr_t rawSock) noexcept {
    if (rawSock < 0) return;
    int one = 1;
#ifdef _WIN32
    setsockopt(static_cast<SOCKET>(rawSock), IPPROTO_TCP, TCP_NODELAY,
               reinterpret_cast<const char*>(&one), sizeof(one));
#else
    setsockopt(static_cast<int>(rawSock), IPPROTO_TCP, TCP_NODELAY, &one, sizeof(one));
#endif
}

std::string asciiLower(std::string_view sv) {
    std::string out(sv.size(), '\0');
    for (std::size_t i = 0; i < sv.size(); ++i) {
        out[i] = static_cast<char>(std::tolower(static_cast<unsigned char>(sv[i])));
    }
    return out;
}

bool startsWithHttpVerb(std::string_view sv) noexcept {
    return sv.starts_with("POST ") || sv.starts_with("GET ") || sv.starts_with("OPTIONS ") ||
           sv.starts_with("HEAD ");
}

#if !defined(GCLIENT_STANDALONE_BUILD)
int luaCaptureScreenshot(lua_State* L) {
    const char* outPath = luaL_optstring(L, 1, "devtools_shot.png");
    if (!outPath || outPath[0] == '\0') {
        lua_pushboolean(L, 0);
        return 1;
    }

    ax::Director* director = ax::Director::getInstance();
    ax::Scene* scene = director ? director->getRunningScene() : nullptr;
    if (!director || !scene) {
        lua_pushboolean(L, 0);
        return 1;
    }

    const ax::Vec2 winSize = director->getWinSize();
    if (!std::isfinite(winSize.width) || !std::isfinite(winSize.height) ||
        winSize.width < 1.0f || winSize.height < 1.0f) {
        lua_pushboolean(L, 0);
        return 1;
    }

    auto* rt = ax::RenderTexture::create(
        static_cast<int>(winSize.width),
        static_cast<int>(winSize.height),
        ax::backend::PixelFormat::RGBA8,
        ax::backend::PixelFormat::D24S8);
    if (!rt) {
        lua_pushboolean(L, 0);
        return 1;
    }

    std::error_code ec;
    const std::filesystem::path targetFs = std::filesystem::absolute(std::filesystem::u8path(outPath), ec);
    if (!ec && targetFs.has_parent_path()) {
        std::filesystem::create_directories(targetFs.parent_path(), ec);
    }
    const std::string resolvedStr = ec ? std::string(outPath) : targetFs.string();

    rt->beginWithClear(0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 0);
    scene->visit();
    rt->end();

    bool savedOk = false;
    rt->newImage([&](ax::RefPtr<ax::Image> img) {
        if (img) {
            savedOk = img->saveToFile(resolvedStr, false);
        }
    });
    if (ax::Renderer* renderer = director->getRenderer()) {
        renderer->render();
    }

    lua_pushboolean(L, savedOk ? 1 : 0);
    return 1;
}

int luaSetTimeScale(lua_State* L) {
    const double rawScale = luaL_optnumber(L, 1, 1.0);
    const float clamped = static_cast<float>(std::clamp(rawScale, 0.05, 20.0));
    ax::Director* director = ax::Director::getInstance();
    ax::Scheduler* scheduler = director ? director->getScheduler() : nullptr;
    if (!scheduler) {
        lua_pushboolean(L, 0);
        return 1;
    }
    scheduler->setTimeScale(clamped);
    lua_pushboolean(L, 1);
    return 1;
}

#endif // !defined(GCLIENT_STANDALONE_BUILD)

int luaRequestQuit(lua_State* L) {
    const int exitCode = static_cast<int>(luaL_optinteger(L, 1, 0));
    UiDevToolsServer::instance().requestQuit(exitCode);
    lua_pushboolean(L, 1);
    return 1;
}


int luaMonotonicMs(lua_State* L) {
    static const auto s_t0 = std::chrono::steady_clock::now();
    const auto elapsed = std::chrono::duration_cast<std::chrono::milliseconds>(
        std::chrono::steady_clock::now() - s_t0);
    lua_pushnumber(L, static_cast<lua_Number>(elapsed.count()));
    return 1;
}

#if !defined(GCLIENT_STANDALONE_BUILD)
ax::Object* extractLiveAxObject(lua_State* L, int idx) noexcept {
    if (!L || lua_type(L, idx) != LUA_TUSERDATA) return nullptr;
    void* rawPtr = tolua_tousertype(L, idx, nullptr);
    if (!rawPtr) return nullptr;
    return static_cast<ax::Object*>(rawPtr);
}

int luaObjPtr(lua_State* L) {
    ax::Object* obj = extractLiveAxObject(L, 1);
    if (!obj) {
        lua_pushnil(L);
        return 1;
    }
    char buf[32];
    const int n = std::snprintf(buf, sizeof(buf), "%p", static_cast<void*>(obj));
    lua_pushlstring(L, buf, static_cast<std::size_t>(std::max(0, n)));
    return 1;
}

// Returns 6 values: (ptrHex, rttiKind, text, isWidget, touchEnabled, isSelected)
int luaNodeInfo(lua_State* L) {
    ax::Object* obj = extractLiveAxObject(L, 1);
    if (!obj) {
        lua_pushnil(L);
        return 1;
    }

    char ptrBuf[32];
    const int pn = std::snprintf(ptrBuf, sizeof(ptrBuf), "%p", static_cast<void*>(obj));
    lua_pushlstring(L, ptrBuf, static_cast<std::size_t>(std::max(0, pn)));

    const char* kind = "Node";
    std::string text;
    bool isWidget = false;
    bool touchEnabled = false;
    bool isSelected = false;

    if (auto* w = dynamic_cast<ax::ui::Widget*>(obj)) {
        isWidget = true;
        touchEnabled = w->isTouchEnabled() && w->isEnabled();
        if (auto* btn = dynamic_cast<ax::ui::Button*>(w)) {
            kind = "Button";
            text = btn->getTitleText();
        } else if (auto* cb = dynamic_cast<ax::ui::CheckBox*>(w)) {
            kind = "CheckBox";
            isSelected = cb->isSelected();
        } else if (auto* tf = dynamic_cast<ax::ui::TextField*>(w)) {
            kind = "TextField";
            text = tf->getString();
        } else if (auto* eb = dynamic_cast<ax::ui::EditBox*>(w)) {
            kind = "EditBox";
            if (const char* t = eb->getText()) text = t;
        } else if (auto* txt = dynamic_cast<ax::ui::Text*>(w)) {
            kind = "Text";
            text = txt->getString();
        } else if (auto* bm = dynamic_cast<ax::ui::TextBMFont*>(w)) {
            kind = "TextBMFont";
            text = bm->getString();
        } else if (auto* ta = dynamic_cast<ax::ui::TextAtlas*>(w)) {
            kind = "TextAtlas";
            text = ta->getString();
        } else if (dynamic_cast<ax::ui::ListView*>(w)) {
            kind = "ListView";
        } else if (dynamic_cast<ax::ui::PageView*>(w)) {
            kind = "PageView";
        } else if (dynamic_cast<ax::ui::ScrollView*>(w)) {
            kind = "ScrollView";
        } else if (dynamic_cast<ax::ui::ImageView*>(w)) {
            kind = "ImageView";
        } else if (dynamic_cast<ax::ui::Slider*>(w)) {
            kind = "Slider";
        } else if (dynamic_cast<ax::ui::LoadingBar*>(w)) {
            kind = "LoadingBar";
        } else if (dynamic_cast<ax::ui::Layout*>(w)) {
            kind = "Layout";
        } else {
            kind = "Widget";
        }
    } else if (auto* lbl = dynamic_cast<ax::Label*>(obj)) {
        kind = "Label";
        text = lbl->getString();
    } else if (auto* mi = dynamic_cast<ax::MenuItem*>(obj)) {
        kind = "MenuItem";
        touchEnabled = mi->isEnabled();
    } else if (dynamic_cast<ax::ui::TouchGroup*>(obj)) {
        kind = "TouchGroup";
    } else if (dynamic_cast<ax::Scene*>(obj)) {
        kind = "Scene";
    } else if (dynamic_cast<ax::Layer*>(obj)) {
        kind = "Layer";
    }

    lua_pushstring(L, kind);
    lua_pushlstring(L, text.data(), text.size());
    lua_pushboolean(L, isWidget ? 1 : 0);
    lua_pushboolean(L, touchEnabled ? 1 : 0);
    lua_pushboolean(L, isSelected ? 1 : 0);
    return 6;
}

int luaSetCheckBoxState(lua_State* L) {
    ax::Object* obj = extractLiveAxObject(L, 1);
    const bool sel = lua_toboolean(L, 2) != 0;
    if (auto* cb = dynamic_cast<ax::ui::CheckBox*>(obj)) {
        cb->setSelected(sel);
        lua_pushboolean(L, 1);
        return 1;
    }
    lua_pushboolean(L, 0);
    return 1;
}

int luaSetInputText(lua_State* L) {
    ax::Object* obj = extractLiveAxObject(L, 1);
    const char* s = luaL_optstring(L, 2, "");
    if (auto* tf = dynamic_cast<ax::ui::TextField*>(obj)) {
        tf->setString(s ? s : "");
        lua_pushboolean(L, 1);
        return 1;
    }
    if (auto* eb = dynamic_cast<ax::ui::EditBox*>(obj)) {
        eb->setText(s ? s : "");
        lua_pushboolean(L, 1);
        return 1;
    }
    lua_pushboolean(L, 0);
    return 1;
}

#endif // !defined(GCLIENT_STANDALONE_BUILD)

} // namespace

UiDevToolsServer& UiDevToolsServer::instance() noexcept {
    static UiDevToolsServer s_instance;
    return s_instance;
}

UiDevToolsServer::~UiDevToolsServer() {
    stop();
}

void UiDevToolsServer::closeSocketHandle(intptr_t& s) noexcept {
    if (s < 0) return;
#ifdef _WIN32
    closesocket(static_cast<SOCKET>(s));
#else
    close(static_cast<int>(s));
#endif
    s = -1;
}

void UiDevToolsServer::installLuaHelpers(lua_State* L) {
    if (!L) return;
    lua_pushcfunction(L, &luaMonotonicMs);
    lua_setglobal(L, "__GCLIENT_MONOTONIC_MS__");
    lua_pushcfunction(L, &luaRequestQuit);
    lua_setglobal(L, "__GCLIENT_REQUEST_QUIT__");
#if !defined(GCLIENT_STANDALONE_BUILD)
    lua_pushcfunction(L, &luaObjPtr);
    lua_setglobal(L, "__GCLIENT_OBJ_PTR__");
    lua_pushcfunction(L, &luaNodeInfo);
    lua_setglobal(L, "__GCLIENT_NODE_INFO__");
    lua_pushcfunction(L, &luaSetCheckBoxState);
    lua_setglobal(L, "__GCLIENT_SET_CHECKBOX__");
    lua_pushcfunction(L, &luaSetInputText);
    lua_setglobal(L, "__GCLIENT_SET_TEXT__");
    lua_pushcfunction(L, &luaCaptureScreenshot);
    lua_setglobal(L, "__GCLIENT_CAPTURE_SCREENSHOT__");
    lua_pushcfunction(L, &luaSetTimeScale);
    lua_setglobal(L, "__GCLIENT_SET_TIME_SCALE__");
#endif
}

bool UiDevToolsServer::start(const std::string& bindHost, int requestedPort, const std::string& portFilePath) {
    stop();
    if (requestedPort < 0 || requestedPort > 65535) return false;

#ifdef _WIN32
    if (!ensureWinsockInitialized()) return false;
    SOCKET raw = ::socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    if (raw == INVALID_SOCKET) return false;
    intptr_t sock = static_cast<intptr_t>(raw);
#else
    int raw = ::socket(AF_INET, SOCK_STREAM, 0);
    if (raw < 0) return false;
    intptr_t sock = static_cast<intptr_t>(raw);
    int reuse = 1;
    setsockopt(raw, SOL_SOCKET, SO_REUSEADDR, &reuse, sizeof(reuse));
#endif

    sockaddr_in addr{};
    addr.sin_family = AF_INET;
    addr.sin_port   = htons(static_cast<uint16_t>(requestedPort));
    const std::string host = bindHost.empty() ? "127.0.0.1" : bindHost;
    if (inet_pton(AF_INET, host.c_str(), &addr.sin_addr) != 1) {
        addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    }

#ifdef _WIN32
    if (!setSocketNonBlocking(static_cast<SOCKET>(sock)) ||
        ::bind(static_cast<SOCKET>(sock), reinterpret_cast<const sockaddr*>(&addr), sizeof(addr)) != 0 ||
        ::listen(static_cast<SOCKET>(sock), 16) != 0) {
        closeSocketHandle(sock);
        return false;
    }
    sockaddr_in bound{};
    int boundLen = sizeof(bound);
    if (::getsockname(static_cast<SOCKET>(sock), reinterpret_cast<sockaddr*>(&bound), &boundLen) == 0) {
        m_boundPort = ntohs(bound.sin_port);
    } else {
        m_boundPort = requestedPort;
    }
#else
    if (!setSocketNonBlocking(static_cast<int>(sock)) ||
        ::bind(static_cast<int>(sock), reinterpret_cast<const sockaddr*>(&addr), sizeof(addr)) != 0 ||
        ::listen(static_cast<int>(sock), 16) != 0) {
        closeSocketHandle(sock);
        return false;
    }
    sockaddr_in bound{};
    socklen_t boundLen = sizeof(bound);
    if (::getsockname(static_cast<int>(sock), reinterpret_cast<sockaddr*>(&bound), &boundLen) == 0) {
        m_boundPort = ntohs(bound.sin_port);
    } else {
        m_boundPort = requestedPort;
    }
#endif

    m_listenSock = sock;
    m_bindHost   = host;
    m_running    = true;
    m_quitRequested = false;

    if (!portFilePath.empty()) {
        std::error_code ec;
        const std::filesystem::path pf = std::filesystem::u8path(portFilePath);
        if (pf.has_parent_path()) {
            std::filesystem::create_directories(pf.parent_path(), ec);
        }
        std::ofstream ofs(pf, std::ios::out | std::ios::trunc);
        if (ofs) {
            ofs << m_bindHost << ":" << m_boundPort << "\n";
            ofs.flush();
        }
    }

    std::printf("UI_DEVTOOLS_READY addr=%s:%d\n", m_bindHost.c_str(), m_boundPort);
    std::fflush(stdout);
    CrashAndTelemetry::log(LogLevel::Info, "UiDevTools", "UI_DEVTOOLS_READY addr=%s:%d",
                           m_bindHost.c_str(), m_boundPort);
    return true;
}

void UiDevToolsServer::stop() noexcept {
    for (ClientConn& c : m_clients) {
        closeSocketHandle(c.sock);
    }
    m_clients.clear();
    closeSocketHandle(m_listenSock);
    m_running   = false;
    m_boundPort = 0;
}

void UiDevToolsServer::acceptPendingClients() noexcept {
    if (!m_running || m_listenSock < 0) return;

    for (int iter = 0; iter < 8; ++iter) {
        sockaddr_in peer{};
#ifdef _WIN32
        int peerLen = sizeof(peer);
        SOCKET cs = ::accept(static_cast<SOCKET>(m_listenSock), reinterpret_cast<sockaddr*>(&peer), &peerLen);
        if (cs == INVALID_SOCKET) break;
        if (!setSocketNonBlocking(cs) || m_clients.size() >= kMaxClients) {
            closesocket(cs);
            continue;
        }
        intptr_t connSock = static_cast<intptr_t>(cs);
#else
        socklen_t peerLen = sizeof(peer);
        int cs = ::accept(static_cast<int>(m_listenSock), reinterpret_cast<sockaddr*>(&peer), &peerLen);
        if (cs < 0) break;
        if (!setSocketNonBlocking(cs) || m_clients.size() >= kMaxClients) {
            close(cs);
            continue;
        }
        intptr_t connSock = static_cast<intptr_t>(cs);
#endif
        disableNagle(connSock);
        ClientConn conn;
        conn.id   = m_nextConnId++;
        conn.sock = connSock;
        m_clients.push_back(std::move(conn));
    }
}

void UiDevToolsServer::enqueueResponse(ClientConn& client, const std::string& jsonBody, int httpStatus) {
    if (client.isHttp) {
        const char* statusText = (httpStatus == 204) ? "No Content" : (httpStatus == 200 ? "OK" : "Bad Request");
        char hdr[384];
        const int hdrLen = std::snprintf(
            hdr, sizeof(hdr),
            "HTTP/1.1 %d %s\r\n"
            "Content-Type: application/json; charset=utf-8\r\n"
            "Access-Control-Allow-Origin: *\r\n"
            "Access-Control-Allow-Methods: GET, POST, OPTIONS\r\n"
            "Access-Control-Allow-Headers: Content-Type\r\n"
            "Content-Length: %zu\r\n"
            "Connection: %s\r\n\r\n",
            httpStatus, statusText, jsonBody.size(),
            client.keepAlive ? "keep-alive" : "close");
        if (hdrLen > 0) {
            client.outBuf.append(hdr, static_cast<std::size_t>(hdrLen));
        }
        client.outBuf.append(jsonBody);
        if (!client.keepAlive) {
            client.closeAfterTx = true;
        }
    } else {
        client.outBuf.append(jsonBody);
        client.outBuf.push_back('\n');
    }
}

static void invokeLuaDispatch(lua_State* L, UiDevToolsServer& srv, uint64_t connId,
                              const std::string& reqJson, std::string& outImmediateJson, bool& outAsyncPending) {
    outImmediateJson.clear();
    outAsyncPending = false;
    if (!L) {
        outImmediateJson = R"({"id":null,"ok":false,"error":"lua_state_unavailable"})";
        return;
    }

    const int topBefore = lua_gettop(L);
    lua_getglobal(L, "__KESTREL_UI_AUTOTEST_DISPATCH__");
    if (!lua_isfunction(L, -1)) {
        lua_settop(L, topBefore);
        outImmediateJson = R"({"id":null,"ok":false,"error":"ui_autotest_not_loaded"})";
        return;
    }

    lua_pushlstring(L, reqJson.data(), reqJson.size());
    lua_pushnumber(L, static_cast<lua_Number>(connId));
    if (lua_pcall(L, 2, 1, 0) != 0) {
        const char* err = lua_tostring(L, -1);
        CrashAndTelemetry::log(LogLevel::Error, "UiDevTools", "Lua dispatch error: %s", err ? err : "(null)");
        outImmediateJson = R"({"id":null,"ok":false,"error":"lua_dispatch_exception"})";
        lua_settop(L, topBefore);
        return;
    }

    if (lua_isnil(L, -1)) {
        outAsyncPending = true;
    } else if (lua_isstring(L, -1)) {
        std::size_t len = 0;
        const char* s = lua_tolstring(L, -1, &len);
        if (s && len > 0) outImmediateJson.assign(s, len);
    } else {
        outImmediateJson = R"({"id":null,"ok":false,"error":"unexpected_dispatch_return"})";
    }
    lua_settop(L, topBefore);
    (void)srv;
}

void UiDevToolsServer::readAndDispatchClient(ClientConn& client, lua_State* L) {
    if (client.sock < 0) return;

    char buf[16384];
    for (int iter = 0; iter < 8; ++iter) {
#ifdef _WIN32
        const int n = ::recv(static_cast<SOCKET>(client.sock), buf, static_cast<int>(sizeof(buf)), 0);
#else
        const ssize_t n = ::recv(static_cast<int>(client.sock), buf, sizeof(buf), 0);
#endif
        if (n > 0) {
            client.inBuf.append(buf, static_cast<std::size_t>(n));
            if (client.inBuf.size() > kMaxRequestBytes) {
                closeSocketHandle(client.sock);
                return;
            }
        } else if (n == 0) {
            closeSocketHandle(client.sock);
            return;
        } else {
            if (!isWouldBlockError()) {
                closeSocketHandle(client.sock);
                return;
            }
            break;
        }
    }

    // Parse complete HTTP or NDJSON messages from client.inBuf
    while (!client.inBuf.empty() && client.sock >= 0) {
        // Trim leading whitespace/newlines between frames
        std::size_t lead = 0;
        while (lead < client.inBuf.size() &&
               (client.inBuf[lead] == '\r' || client.inBuf[lead] == '\n' || client.inBuf[lead] == ' ' || client.inBuf[lead] == '\t')) {
            ++lead;
        }
        if (lead > 0) client.inBuf.erase(0, lead);
        if (client.inBuf.empty()) break;

        const std::string_view view(client.inBuf);
        if (startsWithHttpVerb(view) || client.isHttp) {
            client.isHttp = true;
            const std::size_t hdrEnd = view.find("\r\n\r\n");
            if (hdrEnd == std::string_view::npos) break; // wait for complete headers

            const std::string_view hdrBlock = view.substr(0, hdrEnd);
            const std::size_t firstLineEnd = hdrBlock.find("\r\n");
            const std::string_view reqLine = (firstLineEnd == std::string_view::npos) ? hdrBlock : hdrBlock.substr(0, firstLineEnd);

            std::size_t contentLen = 0;
            bool keepAlive = true;
            std::size_t pos = (firstLineEnd == std::string_view::npos) ? hdrBlock.size() : (firstLineEnd + 2);
            while (pos < hdrBlock.size()) {
                const std::size_t nextRn = hdrBlock.find("\r\n", pos);
                const std::string_view line = (nextRn == std::string_view::npos)
                    ? hdrBlock.substr(pos)
                    : hdrBlock.substr(pos, nextRn - pos);
                const std::size_t colon = line.find(':');
                if (colon != std::string_view::npos) {
                    const std::string key = asciiLower(line.substr(0, colon));
                    std::string_view val = line.substr(colon + 1);
                    while (!val.empty() && (val.front() == ' ' || val.front() == '\t')) val.remove_prefix(1);
                    if (key == "content-length") {
                        contentLen = static_cast<std::size_t>(std::strtoull(std::string(val).c_str(), nullptr, 10));
                    } else if (key == "connection") {
                        if (asciiLower(val).find("close") != std::string::npos) keepAlive = false;
                    }
                }
                if (nextRn == std::string_view::npos) break;
                pos = nextRn + 2;
            }

            if (contentLen > kMaxRequestBytes) {
                closeSocketHandle(client.sock);
                return;
            }
            const std::size_t totalFrameLen = hdrEnd + 4 + contentLen;
            if (client.inBuf.size() < totalFrameLen) break; // wait for full HTTP body

            client.keepAlive = keepAlive;
            std::string body = client.inBuf.substr(hdrEnd + 4, contentLen);
            const std::string reqLineCopy(reqLine);
            client.inBuf.erase(0, totalFrameLen);

            if (reqLineCopy.starts_with("OPTIONS ")) {
                enqueueResponse(client, "", 204);
                continue;
            }

            if (reqLineCopy.starts_with("GET ")) {
                const std::size_t sp1 = reqLineCopy.find(' ');
                const std::size_t sp2 = (sp1 == std::string::npos) ? std::string::npos : reqLineCopy.find(' ', sp1 + 1);
                std::string path = (sp1 != std::string::npos && sp2 != std::string::npos)
                    ? reqLineCopy.substr(sp1 + 1, sp2 - sp1 - 1)
                    : "/";
                const std::size_t qpos = path.find('?');
                if (qpos != std::string::npos) path.erase(qpos);

                if (path == "/" || path == "/health" || path == "/ping" || path == "/state") {
                    body = R"({"id":0,"method":"get_state","params":{}})";
                } else if (path == "/tree") {
                    body = R"({"id":0,"method":"get_ui_tree","params":{}})";
                } else if (path == "/panels") {
                    body = R"({"id":0,"method":"list_panels","params":{}})";
                } else if (path == "/telemetry") {
                    body = R"({"id":0,"method":"get_telemetry","params":{}})";
                } else {
                    enqueueResponse(client, R"({"ok":false,"error":"unknown_get_endpoint"})", 400);
                    continue;
                }
            }

            std::string respJson;
            bool asyncPending = false;
            invokeLuaDispatch(L, *this, client.id, body, respJson, asyncPending);
            if (!asyncPending) {
                enqueueResponse(client, respJson, 200);
            }
        } else {
            // Raw line-delimited JSON-RPC over TCP
            client.isHttp = false;
            const std::size_t nlPos = view.find('\n');
            if (nlPos == std::string_view::npos) break;

            std::string line = client.inBuf.substr(0, nlPos);
            client.inBuf.erase(0, nlPos + 1);
            while (!line.empty() && (line.back() == '\r' || line.back() == ' ')) line.pop_back();
            if (line.empty()) continue;

            std::string respJson;
            bool asyncPending = false;
            invokeLuaDispatch(L, *this, client.id, line, respJson, asyncPending);
            if (!asyncPending) {
                enqueueResponse(client, respJson, 200);
            }
        }
    }
}

void UiDevToolsServer::pollLuaAsyncCompletions(lua_State* L) {
    if (!L || m_clients.empty()) return;

    const int topBefore = lua_gettop(L);
    lua_getglobal(L, "__KESTREL_UI_AUTOTEST_POLL_ASYNC__");
    if (!lua_isfunction(L, -1)) {
        lua_settop(L, topBefore);
        return;
    }

    if (lua_pcall(L, 0, 1, 0) != 0) {
        const char* err = lua_tostring(L, -1);
        CrashAndTelemetry::log(LogLevel::Error, "UiDevTools", "Async poll error: %s", err ? err : "(null)");
        lua_settop(L, topBefore);
        return;
    }

    if (lua_istable(L, -1)) {
        const std::size_t count = lua_objlen(L, -1);
        for (std::size_t i = 1; i <= count; ++i) {
            lua_rawgeti(L, -1, static_cast<int>(i));
            if (lua_istable(L, -1)) {
                lua_getfield(L, -1, "conn_id");
                const uint64_t cid = static_cast<uint64_t>(lua_tonumber(L, -1));
                lua_pop(L, 1);

                lua_getfield(L, -1, "json");
                std::size_t jlen = 0;
                const char* jstr = lua_tolstring(L, -1, &jlen);
                std::string payload = (jstr && jlen > 0) ? std::string(jstr, jlen) : std::string{};
                lua_pop(L, 1);

                if (cid > 0 && !payload.empty()) {
                    for (ClientConn& c : m_clients) {
                        if (c.id == cid && c.sock >= 0) {
                            enqueueResponse(c, payload, 200);
                            break;
                        }
                    }
                }
            }
            lua_pop(L, 1);
        }
    }

    lua_settop(L, topBefore);
}

void UiDevToolsServer::flushClientWrites(ClientConn& client) noexcept {
    if (client.sock < 0) return;
    while (client.outOffset < client.outBuf.size()) {
        const char* ptr = client.outBuf.data() + client.outOffset;
        const std::size_t rem = client.outBuf.size() - client.outOffset;
#ifdef _WIN32
        const int sent = ::send(static_cast<SOCKET>(client.sock), ptr,
                                static_cast<int>(std::min<std::size_t>(rem, 65536u)), 0);
#else
        int flags = 0;
#ifdef MSG_NOSIGNAL
        flags |= MSG_NOSIGNAL;
#endif
        const ssize_t sent = ::send(static_cast<int>(client.sock), ptr, rem, flags);
#endif
        if (sent > 0) {
            client.outOffset += static_cast<std::size_t>(sent);
        } else if (sent < 0 && isWouldBlockError()) {
            break;
        } else {
            closeSocketHandle(client.sock);
            return;
        }
    }

    if (client.outOffset >= client.outBuf.size()) {
        client.outBuf.clear();
        client.outOffset = 0;
        if (client.closeAfterTx) {
            closeSocketHandle(client.sock);
        }
    }
}

void UiDevToolsServer::pollMainThread(lua_State* L) {
    if (!m_running || m_listenSock < 0) return;

    acceptPendingClients();

    // Advance frame counter & resolve any settled async jobs first
    pollLuaAsyncCompletions(L);

    for (ClientConn& client : m_clients) {
        if (client.sock >= 0) {
            readAndDispatchClient(client, L);
        }
        if (client.sock >= 0 && !client.outBuf.empty()) {
            flushClientWrites(client);
        }
    }

    m_clients.erase(
        std::remove_if(m_clients.begin(), m_clients.end(),
                       [](const ClientConn& c) { return c.sock < 0; }),
        m_clients.end());

    if (m_quitRequested) {
        stop();
#if !defined(GCLIENT_STANDALONE_BUILD)
        if (ax::Director* director = ax::Director::getInstance()) {
            director->end();
        }
#endif
    }
}

} // namespace gclient::diagnostics
