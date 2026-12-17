#pragma once
// ============================================================================
// common/LuaSehFirewall.h
// Non-throwing C++ / LuaJIT SEH exception firewall for Windows x64 (MSVC & Clang).
//
// LuaJIT on Windows x64 raises Lua errors via SEH (0xe24c4a02). Calling
// `lua_error` / `luaL_error` while C++ RAII objects (`std::string`,
// `std::vector`, `std::lock_guard`, smart pointers) are live on the stack can
// bypass destructors on non-MSVC toolchains (Cross-Clang) or corrupt state.
//
// Usage:
//   extern "C" int my_binding(lua_State* L) {
//       return gclient::lua::invokeWithErrorFirewall(L, [](lua_State* L, char* err, size_t cap) -> int {
//           std::string work = ...; // RAII safe!
//           if (bad) {
//               std::snprintf(err, cap, "invalid arg");
//               return gclient::lua::kLuaFirewallError;
//           }
//           lua_pushinteger(L, 42);
//           return 1;
//       });
//   }
// ============================================================================

extern "C" {
#include "lua.h"
}

#include <cstddef>
#include <cstdio>
#include <cstring>
#include <exception>

namespace gclient::lua {

inline constexpr int kLuaFirewallError = -1;
#if defined(KESTREL_STRICT_QA) || defined(KESTREL_STRICT_TEST_MODE)
inline constexpr bool kStrictQaFailFastEnabled = true;
#else
inline constexpr bool kStrictQaFailFastEnabled = false;
#endif

// Runs `fn(L, errBuf, errCap)` inside a C++ scope that unwinds RAII locals
// BEFORE raising `lua_error(L)` from a POD-only frame.
//
// In shipping builds (`!KESTREL_STRICT_QA && !KESTREL_STRICT_TEST_MODE`), C++
// exceptions are caught and converted into a Lua error string so a single bad
// binding cannot crash the player client. In Strict QA / Test / Headless /
// Sanitizer builds (`KESTREL_STRICT_QA` or `KESTREL_STRICT_TEST_MODE`),
// exception swallowing is disabled so memory corruption, SEH faults, and
// uncaught C++ exceptions fail fast with exact native stack traces under
// ASan/UBSan/debuggers.
template <typename Fn>
inline int invokeWithErrorFirewall(lua_State* L, Fn&& fn) {
    char errBuf[512];
    errBuf[0] = '\0';
    int resultCount = 0;
    bool shouldRaise = false;

    {
#if !defined(KESTREL_STRICT_QA) && !defined(KESTREL_STRICT_TEST_MODE)
        try {
            resultCount = fn(L, errBuf, sizeof(errBuf));
            if (resultCount < 0) {
                shouldRaise = true;
            }
        } catch (const std::exception& ex) {
            std::snprintf(errBuf, sizeof(errBuf), "C++ exception across Lua boundary: %s", ex.what());
            shouldRaise = true;
        } catch (...) {
            std::snprintf(errBuf, sizeof(errBuf), "Unknown C++ exception across Lua boundary");
            shouldRaise = true;
        }
#else
        resultCount = fn(L, errBuf, sizeof(errBuf));
        if (resultCount < 0) {
            shouldRaise = true;
        }
#endif
    }

    if (shouldRaise) {
        const char* msg = (errBuf[0] != '\0') ? errBuf : "native binding error";
        lua_pushlstring(L, msg, std::strlen(msg));
        return lua_error(L);
    }
    return resultCount;
}

} // namespace gclient::lua
