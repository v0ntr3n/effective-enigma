#pragma once
// Shared C++17/20 Test Runner, RAII Helpers, Loopback Socket & Lua VM Fixtures, and Assertions.

#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <exception>
#include <filesystem>
#include <fstream>
#include <functional>
#include <iterator>
#include <stdexcept>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

namespace gclient::test {

template <typename Fn>
class ScopeExit {
public:
    explicit ScopeExit(Fn&& fn) noexcept : fn_(std::forward<Fn>(fn)) {}
    ScopeExit(const ScopeExit&) = delete;
    ScopeExit& operator=(const ScopeExit&) = delete;
    ScopeExit(ScopeExit&& o) noexcept : fn_(std::move(o.fn_)), active_(o.active_) { o.active_ = false; }
    ~ScopeExit() noexcept { if (active_) fn_(); }
    void release() noexcept { active_ = false; }
private:
    Fn fn_;
    bool active_ = true;
};

template <typename Fn>
[[nodiscard]] ScopeExit<Fn> makeScopeExit(Fn&& fn) noexcept {
    return ScopeExit<Fn>(std::forward<Fn>(fn));
}

struct ScopedTempDir {
    std::filesystem::path path;
    explicit ScopedTempDir(std::filesystem::path target, bool createNow = true)
        : path(std::move(target)) {
        std::error_code ec;
        std::filesystem::remove_all(path, ec);
        if (createNow) std::filesystem::create_directories(path, ec);
    }
    ScopedTempDir(const ScopedTempDir&) = delete;
    ScopedTempDir& operator=(const ScopedTempDir&) = delete;
    ~ScopedTempDir() noexcept {
        std::error_code ec;
        std::filesystem::remove_all(path, ec);
    }
};

inline void writeBinaryFile(const std::filesystem::path& dst, std::string_view data) {
    std::ofstream ofs(dst, std::ios::binary | std::ios::trunc);
    ofs.write(data.data(), static_cast<std::streamsize>(data.size()));
}

inline std::vector<uint8_t> readBinaryBytes(const std::filesystem::path& src) {
    std::ifstream ifs(src, std::ios::binary);
    if (!ifs) throw std::runtime_error("unable to open file: " + src.string());
    return std::vector<uint8_t>((std::istreambuf_iterator<char>(ifs)),
                                std::istreambuf_iterator<char>());
}

#if defined(_WINSOCK2API_) || defined(_SYS_SOCKET_H) || defined(_SYS_SOCKET_H_)
inline void closeSocketCrossPlatform(SOCKET fd) noexcept {
    if (fd == INVALID_SOCKET) return;
#ifdef _WIN32
    ::closesocket(fd);
#else
    ::close(fd);
#endif
}

struct ScopedSocket {
    SOCKET fd = INVALID_SOCKET;
    explicit ScopedSocket(SOCKET s = INVALID_SOCKET) noexcept : fd(s) {}
    ScopedSocket(const ScopedSocket&) = delete;
    ScopedSocket& operator=(const ScopedSocket&) = delete;
    ScopedSocket(ScopedSocket&& o) noexcept : fd(o.fd) { o.fd = INVALID_SOCKET; }
    ~ScopedSocket() noexcept { reset(); }
    void reset(SOCKET next = INVALID_SOCKET) noexcept {
        if (fd != INVALID_SOCKET) closeSocketCrossPlatform(fd);
        fd = next;
    }
};

struct LoopbackTcpListener {
    ScopedSocket listenSock;
    unsigned int port = 0;

    bool bindEphemeral(int backlog = 4) {
        listenSock.reset(::socket(AF_INET, SOCK_STREAM, IPPROTO_TCP));
        if (listenSock.fd == INVALID_SOCKET) return false;
        sockaddr_in addr{};
        addr.sin_family = AF_INET;
        addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
        addr.sin_port = htons(0);
        if (::bind(listenSock.fd, reinterpret_cast<const sockaddr*>(&addr), sizeof(addr)) != 0 ||
            ::listen(listenSock.fd, backlog) != 0) {
            return false;
        }
#ifdef _WIN32
        int addrLen = sizeof(addr);
#else
        socklen_t addrLen = sizeof(addr);
#endif
        if (::getsockname(listenSock.fd, reinterpret_cast<sockaddr*>(&addr), &addrLen) != 0) return false;
        port = ntohs(addr.sin_port);
        return port > 0;
    }

    ScopedSocket acceptOne() { return ScopedSocket(::accept(listenSock.fd, nullptr, nullptr)); }
};

inline ScopedSocket connectTcpSocket(const char* host, uint16_t port) {
    ScopedSocket s(::socket(AF_INET, SOCK_STREAM, IPPROTO_TCP));
    if (s.fd == INVALID_SOCKET) return s;
    sockaddr_in addr{};
    addr.sin_family = AF_INET;
    addr.sin_port = htons(port);
    ::inet_pton(AF_INET, host, &addr.sin_addr);
    if (::connect(s.fd, reinterpret_cast<const sockaddr*>(&addr), sizeof(addr)) != 0) s.reset();
    return s;
}

inline bool sendAllSocket(SOCKET fd, std::string_view data) {
    size_t sent = 0;
    while (sent < data.size()) {
#ifdef _WIN32
        const auto chunk = static_cast<int>(data.size() - sent);
#else
        const auto chunk = data.size() - sent;
#endif
        const auto n = ::send(fd, data.data() + sent, chunk, 0);
        if (n <= 0) return false;
        sent += static_cast<size_t>(n);
    }
    return true;
}

inline std::string recvAllSocket(SOCKET fd) {
    std::string raw;
    char buf[4096];
    for (;;) {
        const auto n = ::recv(fd, buf, sizeof(buf), 0);
        if (n <= 0) break;
        raw.append(buf, static_cast<size_t>(n));
    }
    return raw;
}
#endif

#if defined(LUA_VERSION_NUM)
struct ScopedLuaVm {
    lua_State* L = nullptr;

    explicit ScopedLuaVm(void (*postOpen)(lua_State*) = nullptr) : L(luaL_newstate()) {
        if (L != nullptr) {
            luaL_openlibs(L);
            if (postOpen != nullptr) postOpen(L);
        }
    }
    ScopedLuaVm(const ScopedLuaVm&) = delete;
    ScopedLuaVm& operator=(const ScopedLuaVm&) = delete;
    ~ScopedLuaVm() noexcept { if (L != nullptr) lua_close(L); }

    bool execChecked(const char* script, const char* errTag) const {
        if (luaL_dostring(L, script) != 0) {
            const char* err = lua_tostring(L, -1);
            std::fprintf(stderr, "[%s] %s\n", errTag, err ? err : "(null)");
            return false;
        }
        return true;
    }

    bool evalExpectString(const char* script, const char* expected, const char* tag) const {
        if (luaL_loadstring(L, script) != 0 || lua_pcall(L, 0, 1, 0) != 0) {
            std::fprintf(stderr, "[%s] %s\n", tag, lua_tostring(L, -1));
            return false;
        }
        const char* actual = lua_tostring(L, -1);
        const bool match = (actual != nullptr && std::strcmp(actual, expected) == 0);
        lua_pop(L, 1);
        return match && (lua_gettop(L) == 0);
    }
};
#endif

class TestSuite {
public:
    explicit TestSuite(const char* bannerTitle = nullptr) {
        if (bannerTitle != nullptr) {
            std::printf("======================================================================\n%s\n"
                        "======================================================================\n",
                        bannerTitle);
        }
    }

    bool run(const char* name, const std::function<bool()>& fn) {
        std::printf("[RUN ] %s\n", name);
        std::fflush(stdout);
        bool ok = false;
        try {
            ok = fn();
        } catch (const std::exception& ex) {
            std::fprintf(stderr, "[EXCP] %s: %s\n", name, ex.what());
            std::fflush(stderr);
        } catch (...) {
            std::fprintf(stderr, "[EXCP] %s: unknown exception\n", name);
            std::fflush(stderr);
        }
        if (ok) { ++passed_; std::printf("[ OK ] %s\n", name); }
        else    { ++failed_; std::printf("[FAIL] %s\n", name); }
        std::fflush(stdout);
        return ok;
    }

    int passed() const noexcept { return passed_; }
    int failed() const noexcept { return failed_; }
    int exitCode() const noexcept { return (failed_ == 0) ? 0 : 1; }

    int finishWithBanner() const {
        std::printf("======================================================================\n"
                    "Summary: %d passed, %d failed\n"
                    "======================================================================\n",
                    passed_, failed_);
        std::fflush(stdout);
        return exitCode();
    }

    int finishCompact(const char* modeLabel = nullptr) const {
        if (modeLabel != nullptr && modeLabel[0] != '\0') {
            std::printf("\n=== Summary: %d passed, %d failed (%s) ===\n", passed_, failed_, modeLabel);
        } else {
            std::printf("\n=== Summary: %d passed, %d failed ===\n", passed_, failed_);
        }
        std::fflush(stdout);
        return exitCode();
    }

private:
    int passed_ = 0;
    int failed_ = 0;
};

} // namespace gclient::test

#define REQUIRE_TRUE(expr)                                                                 \
    do {                                                                                   \
        if (!(expr)) {                                                                     \
            std::fprintf(stderr, "[FAIL] %s:%d: assertion failed: %s\n", __FILE__,         \
                         __LINE__, #expr);                                                 \
            std::fflush(stderr);                                                           \
            return false;                                                                  \
        }                                                                                  \
    } while (0)

#define REQUIRE_FALSE(expr) REQUIRE_TRUE(!(expr))

#define REQUIRE_EQ(lhs, rhs)                                                               \
    do {                                                                                   \
        const auto _gclient_lhs = (lhs);                                                   \
        const auto _gclient_rhs = (rhs);                                                   \
        if (!(_gclient_lhs == _gclient_rhs)) {                                             \
            std::fprintf(stderr, "[FAIL] %s:%d: expected (%s == %s)\n", __FILE__,          \
                         __LINE__, #lhs, #rhs);                                            \
            std::fflush(stderr);                                                           \
            return false;                                                                  \
        }                                                                                  \
    } while (0)

#define REQUIRE_NE(lhs, rhs)                                                               \
    do {                                                                                   \
        const auto _gclient_lhs = (lhs);                                                   \
        const auto _gclient_rhs = (rhs);                                                   \
        if (!(_gclient_lhs != _gclient_rhs)) {                                             \
            std::fprintf(stderr, "[FAIL] %s:%d: expected (%s != %s)\n", __FILE__,          \
                         __LINE__, #lhs, #rhs);                                            \
            std::fflush(stderr);                                                           \
            return false;                                                                  \
        }                                                                                  \
    } while (0)

#define REQUIRE_NEAR(lhs, rhs, eps)                                                        \
    do {                                                                                   \
        const double _gclient_l = static_cast<double>(lhs);                                \
        const double _gclient_r = static_cast<double>(rhs);                                \
        const double _gclient_e = static_cast<double>(eps);                                \
        if (!(std::fabs(_gclient_l - _gclient_r) <= _gclient_e)) {                         \
            std::fprintf(stderr,                                                           \
                         "[FAIL] %s:%d: expected |%s - %s| <= %g (got %g vs %g)\n",        \
                         __FILE__, __LINE__, #lhs, #rhs, _gclient_e, _gclient_l,           \
                         _gclient_r);                                                      \
            std::fflush(stderr);                                                           \
            return false;                                                                  \
        }                                                                                  \
    } while (0)

#define CHECK_ABI(cond) REQUIRE_TRUE(cond)
