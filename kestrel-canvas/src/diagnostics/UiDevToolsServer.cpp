#include "diagnostics/UiDevToolsServer.h"

#if !defined(GCLIENT_STANDALONE_BUILD)
#include "AppDelegate.h"
#include "compat/Axmol226Compat.h"
#endif
#include "common/LuaBindTemplates.h"
#include "common/KestrelBinaryReader.h"
#include "common/KestrelJson.h"
#include "common/KestrelUtf8.h"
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
#include <string_view>
#include <unordered_map>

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

using gclient::common::containsAnySubstring;
using gclient::common::toLowerAscii;

constexpr std::size_t kMaxClients         = 16;
constexpr std::size_t kMaxRequestBytes    = 4u * 1024u * 1024u;
constexpr std::size_t kMaxAssetErrorItems = 512;

std::atomic<bool>                 g_visualAuditActive{false};
std::mutex                        g_assetErrorMutex;
uint64_t                          g_assetErrorSeq = 0;
std::vector<AssetLoadErrorRecord> g_assetLoadErrors;

#ifdef _WIN32
using NativeSocket = SOCKET;
constexpr NativeSocket kInvalidNativeSock = INVALID_SOCKET;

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
using NativeSocket = int;
constexpr NativeSocket kInvalidNativeSock = -1;

bool setSocketNonBlocking(int fd) noexcept {
    const int flags = fcntl(fd, F_GETFL, 0);
    return flags >= 0 && fcntl(fd, F_SETFL, flags | O_NONBLOCK) == 0;
}

bool isWouldBlockError() noexcept {
    return errno == EAGAIN || errno == EWOULDBLOCK || errno == EINTR;
}
#endif

void disableNagle(intptr_t rawSock) noexcept {
    if (rawSock < 0) return;
    int one = 1;
#ifdef _WIN32
    setsockopt(static_cast<SOCKET>(rawSock), IPPROTO_TCP, TCP_NODELAY, reinterpret_cast<const char*>(&one), sizeof(one));
#else
    setsockopt(static_cast<int>(rawSock), IPPROTO_TCP, TCP_NODELAY, &one, sizeof(one));
#endif
}

bool startsWithHttpVerb(std::string_view sv) noexcept {
    return sv.starts_with("POST ") || sv.starts_with("GET ") || sv.starts_with("OPTIONS ") || sv.starts_with("HEAD ");
}

#if !defined(GCLIENT_STANDALONE_BUILD)
struct MissingNodeVisualEntry {
    std::string category;
    std::string asset;
};
std::mutex                                               g_missingNodeMutex;
std::unordered_map<unsigned int, MissingNodeVisualEntry> g_missingNodeByObjId;

int luaCaptureScreenshot(lua_State* L) {
    const char* outPath = luaL_optstring(L, 1, "devtools_shot.png");
    ax::Director* director = ax::Director::getInstance();
    ax::Scene* scene = (outPath && outPath[0] != '\0' && director) ? director->getRunningScene() : nullptr;
    if (!director || !scene) {
        lua_pushboolean(L, 0);
        return 1;
    }

    const ax::Vec2 winSize = director->getWinSize();
    if (!std::isfinite(winSize.width) || !std::isfinite(winSize.height) || winSize.width < 1.0f || winSize.height < 1.0f) {
        lua_pushboolean(L, 0);
        return 1;
    }

    auto* rt = ax::RenderTexture::create(
        static_cast<int>(winSize.width), static_cast<int>(winSize.height),
        ax::backend::PixelFormat::RGBA8, ax::backend::PixelFormat::D24S8);
    if (!rt) {
        lua_pushboolean(L, 0);
        return 1;
    }

    std::error_code ec;
    const std::filesystem::path targetFs = std::filesystem::absolute(gclient::utf8::utf8ToFsPath(outPath), ec);
    if (!ec && targetFs.has_parent_path()) std::filesystem::create_directories(targetFs.parent_path(), ec);
    const std::string resolvedStr = ec ? std::string(outPath) : gclient::utf8::fsPathToUtf8(targetFs);

    rt->beginWithClear(0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 0);
    scene->visit();
    rt->end();

    if (ax::Renderer* renderer = director->getRenderer()) renderer->render();
    bool savedOk = false;
    rt->newImage([&](ax::RefPtr<ax::Image> img) {
        if (img) savedOk = img->saveToFile(resolvedStr, false);
    });
    if (ax::Renderer* renderer = director->getRenderer()) renderer->render();

    lua_pushboolean(L, savedOk ? 1 : 0);
    return 1;
}

int luaSetTimeScale(lua_State* L) {
    const float clamped = static_cast<float>(std::clamp(luaL_optnumber(L, 1, 1.0), 0.05, 100.0));
    ax::Director* director = ax::Director::getInstance();
    ax::Scheduler* scheduler = director ? director->getScheduler() : nullptr;
    if (scheduler) scheduler->setTimeScale(clamped);
    lua_pushboolean(L, scheduler ? 1 : 0);
    return 1;
}
#endif // !defined(GCLIENT_STANDALONE_BUILD)

int luaGetTurboCaps(lua_State* L) {
    bool turboTest    = false;
    bool hiddenWindow = false;
    bool noRender     = false;
#if !defined(GCLIENT_STANDALONE_BUILD)
    if (const gclient::AppDelegate* app = gclient::AppDelegate::activeInstance()) {
        const auto& cfg = app->config();
        turboTest    = cfg.turboTest;
        hiddenWindow = cfg.hiddenWindow;
        noRender     = cfg.noRender;
    }
#endif
    lua_pushboolean(L, turboTest ? 1 : 0);
    lua_pushboolean(L, hiddenWindow ? 1 : 0);
    lua_pushboolean(L, noRender ? 1 : 0);
    return 3;
}

struct LuaRefStats {
    double      luaMemoryKb  = 0.0;
    std::size_t ptrRefCount  = 0;
    std::size_t funcRefCount = 0;
    uint64_t    strictQaErrs = 0;
};

std::size_t countLuaRegistryTableEntries(lua_State* L, const char* registryKey) noexcept {
    if (!L || !registryKey) return 0;
    const int top = lua_gettop(L);
    std::size_t count = 0;
    lua_pushstring(L, registryKey);
    lua_rawget(L, LUA_REGISTRYINDEX);
    if (lua_istable(L, -1)) {
        lua_pushnil(L);
        while (lua_next(L, -2) != 0) {
            ++count;
            lua_pop(L, 1);
        }
    }
    lua_settop(L, top);
    return count;
}

LuaRefStats collectLuaRefStats(lua_State* L) noexcept {
    LuaRefStats stats{};
    if (L) {
        lua_gc(L, LUA_GCCOLLECT, 0);
        lua_gc(L, LUA_GCCOLLECT, 0);
        const int kb = lua_gc(L, LUA_GCCOUNT, 0);
        const int b  = lua_gc(L, LUA_GCCOUNTB, 0);
        stats.luaMemoryKb  = static_cast<double>(kb) + static_cast<double>(b) / 1024.0;
        stats.ptrRefCount  = countLuaRegistryTableEntries(L, "toluafix_refid_ptr_mapping");
        stats.funcRefCount = countLuaRegistryTableEntries(L, "toluafix_refid_function_mapping");
    }
    stats.strictQaErrs = CrashAndTelemetry::strictQaErrorCount();
    return stats;
}

int luaGetLuaRefStats(lua_State* L) {
    const LuaRefStats stats = collectLuaRefStats(L);
    lua_pushnumber(L, static_cast<lua_Number>(stats.luaMemoryKb));
    lua_pushnumber(L, static_cast<lua_Number>(stats.ptrRefCount));
    lua_pushnumber(L, static_cast<lua_Number>(stats.funcRefCount));
    lua_pushnumber(L, static_cast<lua_Number>(stats.strictQaErrs));
    return 4;
}

bool tryHandleNativeRpc(lua_State* L, const std::string& reqJson, std::string& outRespJson);

std::atomic<UiDevToolsServer::VirtualFrameStepperFn> g_virtualFrameStepper{nullptr};
std::atomic<uint64_t> g_totalVirtualFrames{0};

std::string formatJsonId(const gclient::json::JsonValue& root) {
    if (const auto* idVal = root.find("id")) {
        if (idVal->type == gclient::json::JsonValue::Type::Int) {
            return std::to_string(idVal->intVal);
        }
        if (idVal->type == gclient::json::JsonValue::Type::Double) {
            return std::to_string(static_cast<int64_t>(idVal->doubleVal));
        }
        if (idVal->type == gclient::json::JsonValue::Type::String) {
            return "\"" + gclient::json::escapeString(idVal->strVal) + "\"";
        }
    }
    return "null";
}

int readParamInt(const gclient::json::JsonValue* params,
                 const char* key1,
                 const char* key2,
                 int defaultVal) noexcept {
    if (!params || params->type != gclient::json::JsonValue::Type::Object) return defaultVal;
    const auto* v = params->find(key1);
    if (!v && key2) v = params->find(key2);
    if (!v) return defaultVal;
    if (v->type == gclient::json::JsonValue::Type::Int) return static_cast<int>(v->intVal);
    if (v->type == gclient::json::JsonValue::Type::Double) return static_cast<int>(v->doubleVal);
    return defaultVal;
}

float readParamFloat(const gclient::json::JsonValue* params,
                     const char* key1,
                     const char* key2,
                     float defaultVal) noexcept {
    if (!params || params->type != gclient::json::JsonValue::Type::Object) return defaultVal;
    const auto* v = params->find(key1);
    if (!v && key2) v = params->find(key2);
    if (!v) return defaultVal;
    if (v->type == gclient::json::JsonValue::Type::Double) return static_cast<float>(v->doubleVal);
    if (v->type == gclient::json::JsonValue::Type::Int) return static_cast<float>(v->intVal);
    return defaultVal;
}

std::string readParamString(const gclient::json::JsonValue* params, const char* key) {
    if (!params || params->type != gclient::json::JsonValue::Type::Object) return {};
    const auto* v = params->find(key);
    if (!v || v->type != gclient::json::JsonValue::Type::String) return {};
    return v->strVal;
}

struct ActionabilityReport {
    bool        actionable      = false;
    std::string reason          = "not_found";
    int         matchCount      = 0;
    bool        visible         = false;
    bool        nonZeroBounds   = false;
    bool        stable          = false;
    bool        receivesEvents  = false;
    bool        enabled         = false;
    bool        uniqueMatch     = false;
    float       x               = 0.0f;
    float       y               = 0.0f;
    float       w               = 0.0f;
    float       h               = 0.0f;
};

#if !defined(GCLIENT_STANDALONE_BUILD)
void collectMatchingNodesByName(ax::Node* node, std::string_view targetName, std::vector<ax::Node*>& out) {
    if (!node) return;
    if (node->getName() == targetName) {
        out.push_back(node);
    }
    for (ax::Node* child : node->getChildren()) {
        collectMatchingNodesByName(child, targetName, out);
    }
}

bool isNodeHierarchyVisible(ax::Node* node) noexcept {
    for (ax::Node* cur = node; cur != nullptr; cur = cur->getParent()) {
        if (!cur->isVisible()) return false;
        if (cur->getDisplayedOpacity() == 0) return false;
    }
    return node != nullptr;
}

ax::Rect computeNodeWorldBounds(ax::Node* node) noexcept {
    if (!node) return ax::Rect::ZERO;
    const ax::Size sz = node->getContentSize();
    const ax::Rect localRect(0.0f, 0.0f, sz.width, sz.height);
    return ax::RectApplyAffineTransform(localRect, node->getNodeToWorldAffineTransform());
}

bool isCoveredByHigherModal(ax::Node* root, ax::Node* target, const ax::Vec2& centerPt, bool& seenTarget) {
    if (!root || !root->isVisible()) return false;
    if (root == target) {
        seenTarget = true;
        return false;
    }
    if (seenTarget) {
        if (auto* w = dynamic_cast<ax::ui::Widget*>(root); w && w->isTouchEnabled() && w->isVisible()) {
            const ax::Rect wb = computeNodeWorldBounds(w);
            if (wb.size.width > 1.0f && wb.size.height > 1.0f && wb.containsPoint(centerPt)) {
                return true;
            }
        }
    }
    for (ax::Node* child : root->getChildren()) {
        if (isCoveredByHigherModal(child, target, centerPt, seenTarget)) return true;
    }
    return false;
}

ActionabilityReport evaluateActionability(lua_State* L, std::string_view widgetName, int stableFrames, float dt) {
    ActionabilityReport r{};
    ax::Director* dir = ax::Director::getInstance();
    ax::Scene* scene = dir ? dir->getRunningScene() : nullptr;
    if (!scene || widgetName.empty()) {
        r.reason = "not_found";
        return r;
    }
    std::vector<ax::Node*> matches;
    collectMatchingNodesByName(scene, widgetName, matches);
    r.matchCount  = static_cast<int>(matches.size());
    r.uniqueMatch = (r.matchCount == 1);
    if (r.matchCount == 0) {
        r.reason = "not_found";
        return r;
    }
    if (r.matchCount > 1) {
        r.reason = "not_unique";
        return r;
    }

    ax::Node* target = matches[0];
    r.visible = isNodeHierarchyVisible(target);

    const ax::Rect b0 = computeNodeWorldBounds(target);
    r.x = b0.origin.x;
    r.y = b0.origin.y;
    r.w = b0.size.width;
    r.h = b0.size.height;
    r.nonZeroBounds = (r.w > 0.5f && r.h > 0.5f);

    if (auto* w = dynamic_cast<ax::ui::Widget*>(target)) {
        r.enabled = w->isEnabled() && w->isBright();
        const bool touchOn = w->isTouchEnabled();
        bool seenTarget = false;
        const ax::Vec2 center(b0.getMidX(), b0.getMidY());
        const bool occluded = touchOn ? isCoveredByHigherModal(scene, target, center, seenTarget) : true;
        r.receivesEvents = touchOn && !occluded;
    } else {
        r.enabled = true;
        r.receivesEvents = true;
    }

    r.stable = true;
    const int checkFrames = std::clamp(stableFrames, 0, 10);
    for (int f = 0; f < checkFrames; ++f) {
        UiDevToolsServer::stepVirtualFrames(L, 1, dt);
        std::vector<ax::Node*> recheck;
        collectMatchingNodesByName(scene, widgetName, recheck);
        if (recheck.size() != 1 || recheck[0] != target) {
            r.stable = false;
            break;
        }
        const ax::Rect b1 = computeNodeWorldBounds(target);
        if (std::fabs(b1.origin.x - b0.origin.x) > 0.5f ||
            std::fabs(b1.origin.y - b0.origin.y) > 0.5f ||
            std::fabs(b1.size.width - b0.size.width) > 0.5f ||
            std::fabs(b1.size.height - b0.size.height) > 0.5f) {
            r.stable = false;
            break;
        }
    }

    r.actionable = r.uniqueMatch && r.visible && r.nonZeroBounds && r.enabled && r.receivesEvents && r.stable;
    if (r.actionable)           r.reason = "ok";
    else if (!r.visible)        r.reason = "hidden";
    else if (!r.nonZeroBounds)  r.reason = "zero_bounds";
    else if (!r.enabled)        r.reason = "disabled";
    else if (!r.receivesEvents) r.reason = "occluded";
    else                        r.reason = "unstable";
    return r;
}
#else
ActionabilityReport evaluateActionability(lua_State* L, std::string_view widgetName, int stableFrames, float dt) {
    ActionabilityReport r{};
    if (!L || widgetName.empty()) return r;
    const int top = lua_gettop(L);
    lua_getglobal(L, "__GCLIENT_MOCK_ACTIONABLE_WIDGETS__");
    if (!lua_istable(L, -1)) {
        lua_settop(L, top);
        return r;
    }
    lua_pushlstring(L, widgetName.data(), widgetName.size());
    lua_rawget(L, -2);
    if (!lua_istable(L, -1)) {
        lua_settop(L, top);
        return r;
    }
    auto getBoolField = [&](const char* k, bool defVal) -> bool {
        lua_getfield(L, -1, k);
        const bool res = lua_isnil(L, -1) ? defVal : (lua_toboolean(L, -1) != 0);
        lua_pop(L, 1);
        return res;
    };
    auto getNumField = [&](const char* k, double defVal) -> double {
        lua_getfield(L, -1, k);
        const double res = lua_isnumber(L, -1) ? lua_tonumber(L, -1) : defVal;
        lua_pop(L, 1);
        return res;
    };
    r.matchCount     = static_cast<int>(getNumField("match_count", 1.0));
    r.uniqueMatch    = (r.matchCount == 1);
    r.visible        = getBoolField("visible", true);
    r.enabled        = getBoolField("enabled", true);
    r.receivesEvents = getBoolField("receives_events", true);
    r.x              = static_cast<float>(getNumField("x", 0.0));
    r.y              = static_cast<float>(getNumField("y", 0.0));
    r.w              = static_cast<float>(getNumField("w", 0.0));
    r.h              = static_cast<float>(getNumField("h", 0.0));
    r.nonZeroBounds  = (r.w > 0.5f && r.h > 0.5f);
    const double drift = getNumField("drift_per_frame", 0.0);
    lua_settop(L, top);

    r.stable = true;
    const int checkFrames = std::clamp(stableFrames, 0, 10);
    for (int f = 0; f < checkFrames; ++f) {
        UiDevToolsServer::stepVirtualFrames(L, 1, dt);
        if (std::fabs(drift) > 0.5) r.stable = false;
    }

    r.actionable = r.uniqueMatch && r.visible && r.nonZeroBounds && r.enabled && r.receivesEvents && r.stable;
    if (r.actionable)           r.reason = "ok";
    else if (r.matchCount == 0) r.reason = "not_found";
    else if (!r.uniqueMatch)    r.reason = "not_unique";
    else if (!r.visible)        r.reason = "hidden";
    else if (!r.nonZeroBounds)  r.reason = "zero_bounds";
    else if (!r.enabled)        r.reason = "disabled";
    else if (!r.receivesEvents) r.reason = "occluded";
    else                        r.reason = "unstable";
    return r;
}
#endif

// Splits a top-level JSON array `[elem1, elem2, ...]` into verbatim element slices
// without mutating or re-serializing each element's raw JSON.
bool splitTopLevelJsonArray(std::string_view raw, std::vector<std::string>& outElements) {
    outElements.clear();
    const std::string_view trimmed = gclient::common::trimAscii(raw);
    if (trimmed.size() < 2 || trimmed.front() != '[' || trimmed.back() != ']') return false;

    std::size_t i = 1;
    const std::size_t end = trimmed.size() - 1;
    while (i < end && (trimmed[i] == ' ' || trimmed[i] == '\t' || trimmed[i] == '\r' || trimmed[i] == '\n')) ++i;
    if (i >= end) return false; // JSON-RPC 2.0: empty batch [] is invalid

    while (i < end) {
        while (i < end && (trimmed[i] == ' ' || trimmed[i] == '\t' || trimmed[i] == '\r' || trimmed[i] == '\n')) ++i;
        if (i >= end) break;
        const std::size_t elemStart = i;
        int depth = 0;
        bool inStr = false;
        bool esc = false;
        for (; i < end; ++i) {
            const char c = trimmed[i];
            if (inStr) {
                if (esc) { esc = false; }
                else if (c == '\\') { esc = true; }
                else if (c == '"') { inStr = false; }
                continue;
            }
            if (c == '"') { inStr = true; continue; }
            if (c == '{' || c == '[') { ++depth; continue; }
            if (c == '}' || c == ']') {
                if (depth == 0) return false;
                --depth;
                continue;
            }
            if (c == ',' && depth == 0) break;
        }
        if (inStr || depth != 0) return false;
        const std::string_view elem = gclient::common::trimAscii(trimmed.substr(elemStart, i - elemStart));
        if (elem.empty()) return false;
        outElements.emplace_back(elem);
        if (i < end && trimmed[i] == ',') {
            ++i;
            // Trailing comma check
            std::size_t k = i;
            while (k < end && (trimmed[k] == ' ' || trimmed[k] == '\t' || trimmed[k] == '\r' || trimmed[k] == '\n')) ++k;
            if (k >= end) return false;
        }
    }
    return !outElements.empty();
}

int luaInFlightStats(lua_State* L) {
    auto& tr = InFlightTracker::instance();
    lua_pushinteger(L, tr.totalCount());
    lua_pushinteger(L, tr.count(InFlightChannel::Http));
    lua_pushinteger(L, tr.count(InFlightChannel::Network));
    lua_pushinteger(L, tr.count(InFlightChannel::UiAnim));
    return 4;
}

InFlightChannel parseInFlightChannelArg(lua_State* L, int idx) noexcept {
    const char* s = lua_tostring(L, idx);
    if (!s) return InFlightChannel::UiAnim;
    const std::string_view sv(s);
    if (sv == "http" || sv == "HTTP") return InFlightChannel::Http;
    if (sv == "net" || sv == "network" || sv == "NET") return InFlightChannel::Network;
    return InFlightChannel::UiAnim;
}

int luaInFlightInc(lua_State* L) {
    const auto ch = parseInFlightChannelArg(L, 1);
    const int delta = static_cast<int>(luaL_optinteger(L, 2, 1));
    InFlightTracker::instance().increment(ch, delta);
    lua_pushinteger(L, InFlightTracker::instance().totalCount());
    return 1;
}

int luaInFlightDec(lua_State* L) {
    const auto ch = parseInFlightChannelArg(L, 1);
    const int delta = static_cast<int>(luaL_optinteger(L, 2, 1));
    InFlightTracker::instance().decrement(ch, delta);
    lua_pushinteger(L, InFlightTracker::instance().totalCount());
    return 1;
}

bool tryHandleNativeRpc(lua_State* L, const std::string& reqJson, std::string& outRespJson) {
    if (reqJson.find("get_lua_ref_stats") == std::string::npos &&
        reqJson.find("gc_and_count_refs") == std::string::npos &&
        reqJson.find("step_virtual_frames") == std::string::npos &&
        reqJson.find("wait_quiescent") == std::string::npos &&
        reqJson.find("get_quiescence") == std::string::npos &&
        reqJson.find("check_actionable") == std::string::npos) {
        return false;
    }
    gclient::json::JsonValue root;
    if (!gclient::json::parse(reqJson, root, nullptr) || root.type != gclient::json::JsonValue::Type::Object) {
        return false;
    }
    const auto* methodVal = root.find("method");
    if (!methodVal || methodVal->type != gclient::json::JsonValue::Type::String) return false;
    const std::string& method = methodVal->strVal;
    const std::string idJson = formatJsonId(root);
    const auto* params = root.find("params");

    auto buildResp = [&](const char* tailData, std::size_t tailLen) {
        outRespJson.clear();
        outRespJson.reserve(7 + idJson.size() + tailLen);
        outRespJson.append("{\"id\":");
        outRespJson.append(idJson);
        outRespJson.append(tailData, tailLen);
    };

    if (method == "get_lua_ref_stats" || method == "gc_and_count_refs") {
        const LuaRefStats stats = collectLuaRefStats(L);
        char tailBuf[256];
        const int n = std::snprintf(
            tailBuf, sizeof(tailBuf),
            ",\"ok\":true,\"result\":{\"lua_memory_kb\":%.2f,\"toluafix_refid_ptr_count\":%zu,"
            "\"toluafix_refid_func_count\":%zu,\"strict_qa_errors\":%llu}}",
            stats.luaMemoryKb, stats.ptrRefCount, stats.funcRefCount,
            static_cast<unsigned long long>(stats.strictQaErrs));
        const std::size_t tailLen =
            (n > 0) ? std::min<std::size_t>(static_cast<std::size_t>(n), sizeof(tailBuf) - 1) : 0;
        buildResp(tailBuf, tailLen);
        return true;
    }

    if (method == "step_virtual_frames") {
        const int reqCount = std::clamp(readParamInt(params, "count", "frames", 1), 1, 36000);
        const float dt = readParamFloat(params, "dt", "fixed_dt", 1.0f / 60.0f);
        const int stepped = UiDevToolsServer::stepVirtualFrames(L, reqCount, dt);
        auto& tr = InFlightTracker::instance();
        char tailBuf[384];
        const int n = std::snprintf(
            tailBuf, sizeof(tailBuf),
            ",\"ok\":true,\"result\":{\"frames_stepped\":%d,\"dt\":%.6f,\"total_virtual_frames\":%llu,"
            "\"in_flight\":%d,\"in_flight_http\":%d,\"in_flight_net\":%d,\"in_flight_ui\":%d,"
            "\"quiescent\":%s,\"strict_qa_errors\":%llu}}",
            stepped, static_cast<double>(dt),
            static_cast<unsigned long long>(UiDevToolsServer::totalVirtualFrames()),
            tr.totalCount(), tr.count(InFlightChannel::Http),
            tr.count(InFlightChannel::Network), tr.count(InFlightChannel::UiAnim),
            tr.isQuiescent() ? "true" : "false",
            static_cast<unsigned long long>(CrashAndTelemetry::strictQaErrorCount()));
        const std::size_t tailLen =
            (n > 0) ? std::min<std::size_t>(static_cast<std::size_t>(n), sizeof(tailBuf) - 1) : 0;
        buildResp(tailBuf, tailLen);
        return true;
    }

    if (method == "wait_quiescent" || method == "get_quiescence") {
        const bool instantOnly = (method == "get_quiescence");
        const int maxFrames   = instantOnly ? 0 : std::clamp(readParamInt(params, "max_frames", "maxFrames", 600), 0, 36000);
        const int quietTarget = std::clamp(readParamInt(params, "quiet_frames", "quietFrames", 2), 1, 60);
        const float dt        = readParamFloat(params, "dt", "fixed_dt", 1.0f / 60.0f);
        auto& tr = InFlightTracker::instance();

        int framesStepped = 0;
        int quietRun = tr.isQuiescent() ? 1 : 0;
        while (!instantOnly && framesStepped < maxFrames && quietRun < quietTarget) {
            UiDevToolsServer::stepVirtualFrames(L, 1, dt);
            ++framesStepped;
            if (tr.isQuiescent()) ++quietRun;
            else quietRun = 0;
        }
        const bool isQuiet = instantOnly ? tr.isQuiescent() : (quietRun >= quietTarget && tr.isQuiescent());
        char tailBuf[384];
        const int n = std::snprintf(
            tailBuf, sizeof(tailBuf),
            ",\"ok\":true,\"result\":{\"quiescent\":%s,\"frames_stepped\":%d,"
            "\"in_flight\":%d,\"in_flight_http\":%d,\"in_flight_net\":%d,\"in_flight_ui\":%d,"
            "\"strict_qa_errors\":%llu}}",
            isQuiet ? "true" : "false", framesStepped,
            tr.totalCount(), tr.count(InFlightChannel::Http),
            tr.count(InFlightChannel::Network), tr.count(InFlightChannel::UiAnim),
            static_cast<unsigned long long>(CrashAndTelemetry::strictQaErrorCount()));
        const std::size_t tailLen =
            (n > 0) ? std::min<std::size_t>(static_cast<std::size_t>(n), sizeof(tailBuf) - 1) : 0;
        buildResp(tailBuf, tailLen);
        return true;
    }

    if (method == "check_actionable") {
        const std::string name = readParamString(params, "name");
        const int stableFrames = readParamInt(params, "stable_frames", "stableFrames", 2);
        const float dt         = readParamFloat(params, "dt", "fixed_dt", 1.0f / 60.0f);
        const ActionabilityReport r = evaluateActionability(L, name, stableFrames, dt);
        char tailBuf[512];
        const int n = std::snprintf(
            tailBuf, sizeof(tailBuf),
            ",\"ok\":true,\"result\":{\"actionable\":%s,\"reason\":\"%s\",\"match_count\":%d,"
            "\"visible\":%s,\"non_zero_bounds\":%s,\"stable\":%s,\"receives_events\":%s,"
            "\"enabled\":%s,\"unique_match\":%s,"
            "\"bounds\":{\"x\":%.2f,\"y\":%.2f,\"w\":%.2f,\"h\":%.2f}}}",
            r.actionable ? "true" : "false",
            gclient::json::escapeString(r.reason).c_str(),
            r.matchCount,
            r.visible ? "true" : "false",
            r.nonZeroBounds ? "true" : "false",
            r.stable ? "true" : "false",
            r.receivesEvents ? "true" : "false",
            r.enabled ? "true" : "false",
            r.uniqueMatch ? "true" : "false",
            static_cast<double>(r.x), static_cast<double>(r.y),
            static_cast<double>(r.w), static_cast<double>(r.h));
        const std::size_t tailLen =
            (n > 0) ? std::min<std::size_t>(static_cast<std::size_t>(n), sizeof(tailBuf) - 1) : 0;
        buildResp(tailBuf, tailLen);
        return true;
    }

    return false;
}

int luaRequestQuit(lua_State* L) {
    UiDevToolsServer::instance().requestQuit(static_cast<int>(luaL_optinteger(L, 1, 0)));
    lua_pushboolean(L, 1);
    return 1;
}

int luaMonotonicMs(lua_State* L) {
    static const auto s_t0 = std::chrono::steady_clock::now();
    const auto elapsed = std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now() - s_t0);
    lua_pushnumber(L, static_cast<lua_Number>(elapsed.count()));
    return 1;
}

int luaClearVisualErrors(lua_State* L) {
    UiDevToolsServer::clearAssetLoadErrors();
    lua_pushboolean(L, 1);
    return 1;
}

#if !defined(GCLIENT_STANDALONE_BUILD)
ax::Object* extractLiveAxObject(lua_State* L, int idx) noexcept {
    if (!L || idx == 0 || lua_gettop(L) < std::abs(idx) || lua_type(L, idx) != LUA_TUSERDATA) {
        return nullptr;
    }
    if (lua_objlen(L, idx) < sizeof(void*)) return nullptr;
    void* const* ubox = static_cast<void* const*>(lua_touserdata(L, idx));
    if (!ubox || !*ubox) return nullptr;
    if (!lua_getmetatable(L, idx)) return nullptr;
    lua_pop(L, 1);

    tolua_Error toluaErr{};
    if (!tolua_isusertype(L, idx, "ax.Object", 0, &toluaErr)) {
        return nullptr;
    }
    auto* obj = static_cast<ax::Object*>(*ubox);
    return (obj && obj->getReferenceCount() > 0) ? obj : nullptr;
}

int luaObjPtr(lua_State* L) {
    ax::Object* obj = extractLiveAxObject(L, 1);
    if (!obj) { lua_pushnil(L); return 1; }
    char buf[32];
    const int n = std::snprintf(buf, sizeof(buf), "%p", static_cast<void*>(obj));
    lua_pushlstring(L, buf, static_cast<std::size_t>(std::max(0, n)));
    return 1;
}

const char* classifyNodeKindName(ax::Object* obj) noexcept {
    if (auto* w = dynamic_cast<ax::ui::Widget*>(obj)) {
        if (dynamic_cast<ax::ui::Button*>(w))     return "Button";
        if (dynamic_cast<ax::ui::CheckBox*>(w))   return "CheckBox";
        if (dynamic_cast<ax::ui::TextField*>(w))  return "TextField";
        if (dynamic_cast<ax::ui::EditBox*>(w))    return "EditBox";
        if (dynamic_cast<ax::ui::Text*>(w))       return "Text";
        if (dynamic_cast<ax::ui::TextBMFont*>(w)) return "TextBMFont";
        if (dynamic_cast<ax::ui::TextAtlas*>(w))  return "TextAtlas";
        if (dynamic_cast<ax::ui::ListView*>(w))   return "ListView";
        if (dynamic_cast<ax::ui::PageView*>(w))   return "PageView";
        if (dynamic_cast<ax::ui::ScrollView*>(w)) return "ScrollView";
        if (dynamic_cast<ax::ui::ImageView*>(w))  return "ImageView";
        if (dynamic_cast<ax::ui::Slider*>(w))     return "Slider";
        if (dynamic_cast<ax::ui::LoadingBar*>(w)) return "LoadingBar";
        if (dynamic_cast<ax::ui::Layout*>(w))     return "Layout";
        return "Widget";
    }
    if (dynamic_cast<ax::Sprite*>(obj))           return "Sprite";
    if (dynamic_cast<ax::ui::Scale9Sprite*>(obj)) return "Scale9Sprite";
    if (dynamic_cast<ax::Label*>(obj))            return "Label";
    if (dynamic_cast<ax::MenuItem*>(obj))         return "MenuItem";
    if (dynamic_cast<ax::ui::TouchGroup*>(obj))   return "TouchGroup";
    if (dynamic_cast<ax::Scene*>(obj))            return "Scene";
    if (dynamic_cast<ax::Layer*>(obj))            return "Layer";
    return "Node";
}

int luaNodeInfo(lua_State* L) {
    ax::Object* obj = extractLiveAxObject(L, 1);
    if (!obj) { lua_pushnil(L); return 1; }

    char ptrBuf[32];
    const int pn = std::snprintf(ptrBuf, sizeof(ptrBuf), "%p", static_cast<void*>(obj));
    lua_pushlstring(L, ptrBuf, static_cast<std::size_t>(std::max(0, pn)));

    const char* kind = classifyNodeKindName(obj);
    std::string text;
    bool isWidget = false, touchEnabled = false, isSelected = false;

    if (auto* w = dynamic_cast<ax::ui::Widget*>(obj)) {
        isWidget = true;
        touchEnabled = w->isTouchEnabled() && w->isEnabled();
        if (auto* btn = dynamic_cast<ax::ui::Button*>(w))          text = btn->getTitleText();
        else if (auto* cb = dynamic_cast<ax::ui::CheckBox*>(w))    isSelected = cb->isSelected();
        else if (auto* tf = dynamic_cast<ax::ui::TextField*>(w))   text = tf->getString();
        else if (auto* eb = dynamic_cast<ax::ui::EditBox*>(w))   { if (const char* t = eb->getText()) text = t; }
        else if (auto* txt = dynamic_cast<ax::ui::Text*>(w))       text = txt->getString();
        else if (auto* bm = dynamic_cast<ax::ui::TextBMFont*>(w))  text = bm->getString();
        else if (auto* ta = dynamic_cast<ax::ui::TextAtlas*>(w))   text = ta->getString();
    } else if (auto* lbl = dynamic_cast<ax::Label*>(obj)) {
        text = lbl->getString();
    } else if (auto* mi = dynamic_cast<ax::MenuItem*>(obj)) {
        touchEnabled = mi->isEnabled();
    }

    lua_pushstring(L, kind);
    lua_pushlstring(L, text.data(), text.size());
    lua_pushboolean(L, isWidget ? 1 : 0);
    lua_pushboolean(L, touchEnabled ? 1 : 0);
    lua_pushboolean(L, isSelected ? 1 : 0);
    return 6;
}

int luaSetCheckBoxState(lua_State* L) {
    if (auto* cb = dynamic_cast<ax::ui::CheckBox*>(extractLiveAxObject(L, 1))) {
        cb->setSelected(lua_toboolean(L, 2) != 0);
        lua_pushboolean(L, 1);
        return 1;
    }
    lua_pushboolean(L, 0);
    return 1;
}

int luaSetInputText(lua_State* L) {
    ax::Object* obj = extractLiveAxObject(L, 1);
    if (!obj) {
        lua_pushboolean(L, 0);
        return 1;
    }

    std::string text;
    if (lua_gettop(L) >= 2 && !lua_isnil(L, 2)) {
        const int t2 = lua_type(L, 2);
        if (t2 == LUA_TSTRING) {
            std::size_t len = 0;
            const char* raw = lua_tolstring(L, 2, &len);
            if (raw && len > 0) text.assign(raw, len);
        } else if (t2 == LUA_TNUMBER) {
            char numBuf[64];
            const int n = std::snprintf(numBuf, sizeof(numBuf), "%.14g", lua_tonumber(L, 2));
            if (n > 0) text.assign(numBuf, static_cast<std::size_t>(n));
        } else if (t2 == LUA_TBOOLEAN) {
            text = (lua_toboolean(L, 2) != 0) ? "true" : "false";
        }
    }

    auto* node = dynamic_cast<ax::Node*>(obj);
    if (!node || dynamic_cast<ax::ui::Button*>(node) != nullptr) {
        lua_pushboolean(L, 0);
        return 1;
    }
    if (auto* eb = dynamic_cast<ax::ui::EditBox*>(node)) {
        eb->setText(text.c_str());
        lua_pushboolean(L, 1);
        return 1;
    }
    if (auto* tf = dynamic_cast<ax::ui::TextField*>(node)) {
        tf->setString(text);
        lua_pushboolean(L, 1);
        return 1;
    }
    if (auto* txt = dynamic_cast<ax::ui::Text*>(node)) {
        txt->setString(text);
        lua_pushboolean(L, 1);
        return 1;
    }
    lua_pushboolean(L, 0);
    return 1;
}

struct VisualIssueRecord {
    std::string selector, name, kind, reason, asset;
    int x = 0, y = 0, w = 0, h = 0;
};

const char* inspectRendererSpriteFailure(ax::Sprite* sp, ax::Texture2D* whiteTex, ax::Texture2D* dummyTex) noexcept {
    if (!sp) return "null_renderer_sprite";
    ax::Texture2D* tex = sp->getTexture();
    if (!tex || !tex->getBackendTexture()) return "null_gpu_texture";
    if ((whiteTex && tex == whiteTex) || (dummyTex && tex == dummyTex)) return "fallback_white_or_dummy_texture";
    const ax::Rect& rc = sp->getTextureRect();
    return (rc.size.width <= 0.0f || rc.size.height <= 0.0f) ? "zero_texture_rect" : nullptr;
}

bool isStretchableUtilityAsset(std::string_view asset) {
    return containsAnySubstring(toLowerAscii(asset), {
        "toumingtu", "zhezhao", "mask", "black", "heise", "blank", "shadow", "yinying", "fenge", "line", "progress"
    });
}

std::string inspectNonScale9Distortion(ax::ui::Widget* w, bool isScale9, ax::Sprite* sp, std::string_view asset) {
    if (!w || isScale9 || !sp || asset.empty() || UiDevToolsServer::isPlaceholderEditorAsset(asset) ||
        isStretchableUtilityAsset(asset)) {
        return {};
    }
    const ax::Vec2 wsz = w->getContentSize();
    const ax::Vec2 tsz = sp->getTextureRect().size;
    if (wsz.width < 12.0f || wsz.height < 12.0f || tsz.width < 28.0f || tsz.height < 28.0f) return {};

    const float texAr = tsz.width / tsz.height;
    const float widAr = wsz.width / wsz.height;
    const float arDiff = (std::max)(texAr / widAr, widAr / texAr);
    char buf[112];
    if (std::abs(wsz.width - 80.0f) < 0.5f && std::abs(wsz.height - 80.0f) < 0.5f &&
        (tsz.width >= 120.0f || tsz.height >= 120.0f) && arDiff > 1.18f) {
        std::snprintf(buf, sizeof(buf), "placeholder_80x80_squash(tex=%.0fx%.0f)", tsz.width, tsz.height);
        return buf;
    }
    if (std::abs(wsz.width - 103.0f) < 0.5f && std::abs(wsz.height - 40.0f) < 0.5f &&
        (tsz.width >= 140.0f || tsz.height >= 65.0f) && arDiff > 1.18f) {
        std::snprintf(buf, sizeof(buf), "placeholder_103x40_squash(tex=%.0fx%.0f)", tsz.width, tsz.height);
        return buf;
    }
    if (!w->isIgnoreContentAdaptWithSize() && arDiff > 1.75f) {
        std::snprintf(buf, sizeof(buf), "non_scale9_aspect_distortion(wid=%.0fx%.0f,tex=%.0fx%.0f)",
                      wsz.width, wsz.height, tsz.width, tsz.height);
        return buf;
    }
    return {};
}

void walkVisualAuditTree(ax::Node* node,
                         const std::string& parentPath,
                         int depth,
                         ax::Texture2D* whiteTex,
                         ax::Texture2D* dummyTex,
                         std::vector<VisualIssueRecord>& outIssues) {
    if (!node || depth > 40 || outIssues.size() >= 200 || !node->isVisible()) return;
    if ((node->isCascadeOpacityEnabled() ? node->getDisplayedOpacity() : node->getOpacity()) == 0) return;

    std::string segName(node->getName());
    const char* kind = classifyNodeKindName(node);
    if (segName.empty()) segName = kind;
    const std::string curPath = parentPath.empty() ? segName : (parentPath + "/" + segName);

    auto recordIssue = [&](std::string reason, std::string asset) {
        const ax::Vec2 sz = node->getContentSize();
        const ax::Vec2 wp = node->convertToWorldSpace(ax::Vec2::ZERO);
        outIssues.push_back(VisualIssueRecord{
            curPath, std::string(node->getName()), kind, std::move(reason), std::move(asset),
            static_cast<int>(std::lround(wp.x)), static_cast<int>(std::lround(wp.y)),
            static_cast<int>(std::lround(sz.width)), static_cast<int>(std::lround(sz.height))
        });
    };

    bool flaggedByTag = false;
    {
        std::lock_guard<std::mutex> lock(g_missingNodeMutex);
        if (auto it = g_missingNodeByObjId.find(node->_ID);
            it != g_missingNodeByObjId.end() && !UiDevToolsServer::isPlaceholderEditorAsset(it->second.asset)) {
            recordIssue("missing_" + it->second.category, it->second.asset);
            flaggedByTag = true;
        }
    }

    auto auditWidgetSprite = [&](ax::ui::Widget* w, const std::string& file, ax::Node* vr, bool isScale9, bool checkDistortion) {
        if (file.empty() || UiDevToolsServer::isPlaceholderEditorAsset(file)) return;
        auto* s9 = dynamic_cast<ax::ui::Scale9Sprite*>(vr);
        ax::Sprite* sp = s9 ? s9->getSprite() : dynamic_cast<ax::Sprite*>(vr);
        if (const char* why = inspectRendererSpriteFailure(sp, whiteTex, dummyTex)) {
            recordIssue(why, file);
        } else if (checkDistortion) {
            if (std::string dist = inspectNonScale9Distortion(w, isScale9, sp, file); !dist.empty()) {
                recordIssue(std::move(dist), file);
            }
        }
    };

    if (!flaggedByTag) {
        if (auto* img = dynamic_cast<ax::ui::ImageView*>(node)) {
            auditWidgetSprite(img, img->getRenderFile().file, img->getVirtualRenderer(), img->isScale9Enabled(), true);
        } else if (auto* btn = dynamic_cast<ax::ui::Button*>(node)) {
            auditWidgetSprite(btn, btn->getNormalFile().file, btn->getRendererNormal(), btn->isScale9Enabled(), true);
        } else if (auto* bar = dynamic_cast<ax::ui::LoadingBar*>(node); bar && bar->getPercent() > 0.0f) {
            auditWidgetSprite(bar, bar->getRenderFile().file, bar->getVirtualRenderer(), bar->isScale9Enabled(), false);
        }
    }

    for (ax::Node* child : node->getChildren()) {
        walkVisualAuditTree(child, curPath, depth + 1, whiteTex, dummyTex, outIssues);
    }
}

int luaAuditVisuals(lua_State* L) {
    ax::Director* director = ax::Director::getInstance();
    ax::Node* root = (lua_gettop(L) >= 1 && !lua_isnil(L, 1))
        ? dynamic_cast<ax::Node*>(extractLiveAxObject(L, 1)) : nullptr;
    if (!root && director) root = director->getRunningScene();

    const uint64_t sinceSeq = (lua_gettop(L) >= 2 && lua_isnumber(L, 2))
        ? static_cast<uint64_t>(std::max<lua_Number>(0.0, lua_tonumber(L, 2))) : 0u;

    std::vector<VisualIssueRecord> issues;
    if (root && director) {
        ax::TextureCache* tc = director->getTextureCache();
        walkVisualAuditTree(root, "", 0, tc ? tc->getWhiteTexture() : nullptr, tc ? tc->getDummyTexture() : nullptr, issues);
    }

    auto setStrField = [&](const char* k, const std::string& v) {
        lua_pushlstring(L, v.data(), v.size());
        lua_setfield(L, -2, k);
    };

    lua_createtable(L, static_cast<int>(issues.size()), 0);
    for (std::size_t i = 0; i < issues.size(); ++i) {
        const auto& it = issues[i];
        lua_createtable(L, 0, 6);
        setStrField("selector", it.selector);
        setStrField("name", it.name);
        setStrField("kind", it.kind);
        setStrField("reason", it.reason);
        setStrField("asset", it.asset);
        lua_createtable(L, 0, 4);
        lua_pushinteger(L, it.x); lua_setfield(L, -2, "x");
        lua_pushinteger(L, it.y); lua_setfield(L, -2, "y");
        lua_pushinteger(L, it.w); lua_setfield(L, -2, "w");
        lua_pushinteger(L, it.h); lua_setfield(L, -2, "h");
        lua_setfield(L, -2, "rect");
        lua_rawseti(L, -2, static_cast<int>(i + 1));
    }

    const std::vector<AssetLoadErrorRecord> loadErrs = UiDevToolsServer::snapshotAssetLoadErrors(sinceSeq);
    uint64_t latestSeq = sinceSeq;
    lua_createtable(L, static_cast<int>(loadErrs.size()), 0);
    for (std::size_t i = 0; i < loadErrs.size(); ++i) {
        const auto& e = loadErrs[i];
        if (e.seq > latestSeq) latestSeq = e.seq;
        lua_createtable(L, 0, 4);
        lua_pushnumber(L, static_cast<lua_Number>(e.seq)); lua_setfield(L, -2, "seq");
        setStrField("category", e.category);
        setStrField("asset", e.asset);
        setStrField("detail", e.detail);
        lua_rawseti(L, -2, static_cast<int>(i + 1));
    }

    {
        std::lock_guard<std::mutex> lock(g_assetErrorMutex);
        if (g_assetErrorSeq > latestSeq) latestSeq = g_assetErrorSeq;
    }
    lua_pushnumber(L, static_cast<lua_Number>(latestSeq));
    return 3;
}
#endif // !defined(GCLIENT_STANDALONE_BUILD)

} // namespace

UiDevToolsServer& UiDevToolsServer::instance() noexcept {
    static UiDevToolsServer s_instance;
    return s_instance;
}

UiDevToolsServer::~UiDevToolsServer() { stop(); }

bool UiDevToolsServer::isVisualAuditActive() noexcept {
    return g_visualAuditActive.load(std::memory_order_relaxed);
}

void UiDevToolsServer::setVisualAuditEnabled(bool enabled) noexcept {
    g_visualAuditActive.store(enabled, std::memory_order_release);
}

bool UiDevToolsServer::isPlaceholderEditorAsset(std::string_view asset) noexcept {
    if (asset.empty()) return false;
    if (asset == "GUI/image.png" || asset == "GUI/button.png" ||
        asset.ends_with("/GUI/image.png") || asset.ends_with("\\GUI\\image.png") ||
        asset.ends_with("/GUI/button.png") || asset.ends_with("\\GUI\\button.png") ||
        asset.find("EditorDefaultRes") != std::string_view::npos ||
        asset.starts_with("Default/") || asset.starts_with("Default\\") ||
        asset.find("/Default/") != std::string_view::npos ||
        asset.find("\\Default\\") != std::string_view::npos) {
        return true;
    }
    const size_t           slash = asset.find_last_of("/\\");
    const std::string_view base  = (slash == std::string_view::npos) ? asset : asset.substr(slash + 1);
    if (base.empty()) return false;
    return std::any_of(base.begin(), base.end(), [](char ch) noexcept {
        return static_cast<unsigned char>(ch) >= 0x80u;
    });
}

void UiDevToolsServer::recordMissingAssetLoad(std::string_view category,
                                              std::string_view assetPath,
                                              std::string_view detail) {
    if (!isVisualAuditActive() || assetPath.empty() || isPlaceholderEditorAsset(assetPath)) return;
    std::lock_guard<std::mutex> lock(g_assetErrorMutex);
    for (auto it = g_assetLoadErrors.rbegin(); it != g_assetLoadErrors.rend(); ++it) {
        if (it->category == category && it->asset == assetPath) return;
    }
    if (g_assetLoadErrors.size() >= kMaxAssetErrorItems) g_assetLoadErrors.erase(g_assetLoadErrors.begin());
    g_assetLoadErrors.push_back(AssetLoadErrorRecord{
        ++g_assetErrorSeq, std::string(category), std::string(assetPath), std::string(detail)
    });
}

std::vector<AssetLoadErrorRecord> UiDevToolsServer::snapshotAssetLoadErrors(uint64_t sinceSeq) {
    std::vector<AssetLoadErrorRecord> out;
    std::lock_guard<std::mutex> lock(g_assetErrorMutex);
    for (const auto& rec : g_assetLoadErrors) {
        if (rec.seq > sinceSeq) out.push_back(rec);
    }
    return out;
}

void UiDevToolsServer::clearAssetLoadErrors() noexcept {
    std::lock_guard<std::mutex> lock(g_assetErrorMutex);
    g_assetLoadErrors.clear();
}

#if !defined(GCLIENT_STANDALONE_BUILD)
void UiDevToolsServer::tagMissingNodeVisual(ax::Node* node, std::string_view category, std::string_view assetPath) {
    if (!isVisualAuditActive() || !node || assetPath.empty() || isPlaceholderEditorAsset(assetPath)) return;
    {
        std::lock_guard<std::mutex> lock(g_missingNodeMutex);
        if (g_missingNodeByObjId.size() >= 4096u) g_missingNodeByObjId.clear();
        g_missingNodeByObjId[node->_ID] = MissingNodeVisualEntry{std::string(category), std::string(assetPath)};
    }
    recordMissingAssetLoad(category, assetPath, node->getName());
}

void UiDevToolsServer::clearMissingNodeVisual(ax::Node* node) noexcept {
    if (!isVisualAuditActive() || !node) return;
    std::lock_guard<std::mutex> lock(g_missingNodeMutex);
    g_missingNodeByObjId.erase(node->_ID);
}
#endif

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
    static constexpr luaL_Reg kCommonHelpers[] = {
        {"__GCLIENT_MONOTONIC_MS__",        &luaMonotonicMs},
        {"__GCLIENT_REQUEST_QUIT__",        &luaRequestQuit},
        {"__GCLIENT_CLEAR_VISUAL_ERRORS__", &luaClearVisualErrors},
        {"__GCLIENT_GET_TURBO_CAPS__",      &luaGetTurboCaps},
        {"__GCLIENT_GET_LUA_REF_STATS__",   &luaGetLuaRefStats},
        {"__GCLIENT_INFLIGHT_STATS__",      &luaInFlightStats},
        {"__GCLIENT_INFLIGHT_INC__",        &luaInFlightInc},
        {"__GCLIENT_INFLIGHT_DEC__",        &luaInFlightDec},
#if !defined(GCLIENT_STANDALONE_BUILD)
        {"__GCLIENT_OBJ_PTR__",             &luaObjPtr},
        {"__GCLIENT_NODE_INFO__",           &luaNodeInfo},
        {"__GCLIENT_SET_CHECKBOX__",        &luaSetCheckBoxState},
        {"__GCLIENT_SET_TEXT__",            &luaSetInputText},
        {"__GCLIENT_CAPTURE_SCREENSHOT__",  &luaCaptureScreenshot},
        {"__GCLIENT_SET_TIME_SCALE__",      &luaSetTimeScale},
        {"__GCLIENT_AUDIT_VISUALS__",       &luaAuditVisuals},
#endif
    };
    gclient::lua_bind::registerMethodTable(L, LUA_GLOBALSINDEX, kCommonHelpers);
}

bool UiDevToolsServer::start(const std::string& bindHost, int requestedPort, const std::string& portFilePath) {
    stop();
    if (requestedPort < 0 || requestedPort > 65535) return false;

#ifdef _WIN32
    if (!ensureWinsockInitialized()) return false;
    NativeSocket raw = ::socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
#else
    NativeSocket raw = ::socket(AF_INET, SOCK_STREAM, 0);
#endif
    if (raw == kInvalidNativeSock) return false;
    intptr_t sock = static_cast<intptr_t>(raw);
#ifndef _WIN32
    int reuse = 1;
    setsockopt(raw, SOL_SOCKET, SO_REUSEADDR, &reuse, sizeof(reuse));
#endif

    sockaddr_in addr{};
    addr.sin_family = AF_INET;
    addr.sin_port   = htons(static_cast<uint16_t>(requestedPort));
    const std::string host = bindHost.empty() ? "127.0.0.1" : bindHost;
    if (inet_pton(AF_INET, host.c_str(), &addr.sin_addr) != 1) addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);

    if (!setSocketNonBlocking(raw) ||
        ::bind(raw, reinterpret_cast<const sockaddr*>(&addr), sizeof(addr)) != 0 ||
        ::listen(raw, 16) != 0) {
        closeSocketHandle(sock);
        return false;
    }
    sockaddr_in bound{};
#ifdef _WIN32
    int boundLen = sizeof(bound);
#else
    socklen_t boundLen = sizeof(bound);
#endif
    m_boundPort = (::getsockname(raw, reinterpret_cast<sockaddr*>(&bound), &boundLen) == 0)
        ? ntohs(bound.sin_port) : requestedPort;

    m_listenSock    = sock;
    m_bindHost      = host;
    m_running       = true;
    m_quitRequested = false;
    setVisualAuditEnabled(true);

    if (!portFilePath.empty()) {
        (void)gclient::utf8::writeFileBytes(
            gclient::utf8::utf8ToFsPath(portFilePath), m_bindHost + ":" + std::to_string(m_boundPort) + "\n");
    }

    std::printf("UI_DEVTOOLS_READY addr=%s:%d\n[UiDevTools] LISTENING %s:%d\n",
                m_bindHost.c_str(), m_boundPort, m_bindHost.c_str(), m_boundPort);
    std::fflush(stdout);
    CrashAndTelemetry::log(LogLevel::Info, "UiDevTools", "UI_DEVTOOLS_READY addr=%s:%d", m_bindHost.c_str(), m_boundPort);
    return true;
}

void UiDevToolsServer::stop() noexcept {
    for (ClientConn& c : m_clients) closeSocketHandle(c.sock);
    m_clients.clear();
    closeSocketHandle(m_listenSock);
    m_running   = false;
    m_boundPort = 0;
    setVisualAuditEnabled(false);
}

void UiDevToolsServer::acceptPendingClients() noexcept {
    if (!m_running || m_listenSock < 0) return;

    for (int iter = 0; iter < 8; ++iter) {
        sockaddr_in peer{};
#ifdef _WIN32
        int peerLen = sizeof(peer);
#else
        socklen_t peerLen = sizeof(peer);
#endif
        NativeSocket cs = ::accept(static_cast<NativeSocket>(m_listenSock), reinterpret_cast<sockaddr*>(&peer), &peerLen);
        if (cs == kInvalidNativeSock) break;
        intptr_t connSock = static_cast<intptr_t>(cs);
        if (!setSocketNonBlocking(cs) || m_clients.size() >= kMaxClients) {
            closeSocketHandle(connSock);
            continue;
        }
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
            httpStatus, statusText, jsonBody.size(), client.keepAlive ? "keep-alive" : "close");
        if (hdrLen > 0) client.outBuf.append(hdr, static_cast<std::size_t>(hdrLen));
        client.outBuf.append(jsonBody);
        if (!client.keepAlive) client.closeAfterTx = true;
    } else {
        client.outBuf.append(jsonBody).push_back('\n');
    }
}

static void invokeLuaDispatch(lua_State* L, uint64_t connId, const std::string& reqJson,
                              std::string& outImmediateJson, bool& outAsyncPending) {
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
}

static void dispatchSingleOrBatchRpc(lua_State* L,
                                     uint64_t connId,
                                     const std::string& rawPayload,
                                     std::string& outRespJson,
                                     bool& outAsyncPending) {
    outAsyncPending = false;
    const std::string_view trimmed = gclient::common::trimAscii(rawPayload);
    if (!trimmed.empty() && trimmed.front() == '[') {
        std::vector<std::string> batchItems;
        if (!splitTopLevelJsonArray(trimmed, batchItems)) {
            outRespJson = R"({"id":null,"ok":false,"error":"invalid_batch_request"})";
            return;
        }
        std::string combined;
        combined.reserve(batchItems.size() * 96);
        combined.push_back('[');
        for (std::size_t idx = 0; idx < batchItems.size(); ++idx) {
            if (idx > 0) combined.push_back(',');
            std::string itemResp;
            bool itemAsync = false;
            if (!tryHandleNativeRpc(L, batchItems[idx], itemResp)) {
                invokeLuaDispatch(L, connId, batchItems[idx], itemResp, itemAsync);
                if (itemAsync || itemResp.empty()) {
                    itemResp = R"({"id":null,"ok":false,"error":"async_not_supported_in_batch"})";
                }
            }
            combined.append(itemResp);
        }
        combined.push_back(']');
        outRespJson = std::move(combined);
        return;
    }

    if (!tryHandleNativeRpc(L, rawPayload, outRespJson)) {
        invokeLuaDispatch(L, connId, rawPayload, outRespJson, outAsyncPending);
    }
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
            if (client.inBuf.size() > kMaxRequestBytes) { closeSocketHandle(client.sock); return; }
        } else if (n == 0) {
            closeSocketHandle(client.sock);
            return;
        } else {
            if (!isWouldBlockError()) { closeSocketHandle(client.sock); return; }
            break;
        }
    }

    while (!client.inBuf.empty() && client.sock >= 0) {
        std::size_t lead = 0;
        while (lead < client.inBuf.size() &&
               (client.inBuf[lead] == '\r' || client.inBuf[lead] == '\n' ||
                client.inBuf[lead] == ' '  || client.inBuf[lead] == '\t')) {
            ++lead;
        }
        if (lead > 0) client.inBuf.erase(0, lead);
        if (client.inBuf.empty()) break;

        const std::string_view view(client.inBuf);
        if (startsWithHttpVerb(view) || client.isHttp) {
            client.isHttp = true;
            const std::size_t hdrEnd = view.find("\r\n\r\n");
            if (hdrEnd == std::string_view::npos) break;

            const std::string_view hdrBlock = view.substr(0, hdrEnd);
            const std::size_t firstLineEnd = hdrBlock.find("\r\n");
            const std::string_view reqLine = (firstLineEnd == std::string_view::npos) ? hdrBlock : hdrBlock.substr(0, firstLineEnd);

            std::size_t contentLen = 0;
            bool keepAlive = true;
            std::size_t pos = (firstLineEnd == std::string_view::npos) ? hdrBlock.size() : (firstLineEnd + 2);
            while (pos < hdrBlock.size()) {
                const std::size_t nextRn = hdrBlock.find("\r\n", pos);
                const std::string_view line = (nextRn == std::string_view::npos)
                    ? hdrBlock.substr(pos) : hdrBlock.substr(pos, nextRn - pos);
                if (const std::size_t colon = line.find(':'); colon != std::string_view::npos) {
                    const std::string key = toLowerAscii(line.substr(0, colon));
                    const std::string_view val = gclient::common::trimAscii(line.substr(colon + 1));
                    if (key == "content-length") {
                        contentLen = static_cast<std::size_t>(std::strtoull(std::string(val).c_str(), nullptr, 10));
                    } else if (key == "connection" && toLowerAscii(val).find("close") != std::string::npos) {
                        keepAlive = false;
                    }
                }
                if (nextRn == std::string_view::npos) break;
                pos = nextRn + 2;
            }

            if (contentLen > kMaxRequestBytes) { closeSocketHandle(client.sock); return; }
            const std::size_t totalFrameLen = hdrEnd + 4 + contentLen;
            if (client.inBuf.size() < totalFrameLen) break;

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
                    ? reqLineCopy.substr(sp1 + 1, sp2 - sp1 - 1) : "/";
                if (const std::size_t qpos = path.find('?'); qpos != std::string::npos) path.erase(qpos);

                if (path == "/" || path == "/health" || path == "/ping" || path == "/state") {
                    body = R"({"id":0,"method":"get_state","params":{}})";
                } else if (path == "/tree")      { body = R"({"id":0,"method":"get_ui_tree","params":{}})"; }
                else if (path == "/panels")      { body = R"({"id":0,"method":"list_panels","params":{}})"; }
                else if (path == "/telemetry")   { body = R"({"id":0,"method":"get_telemetry","params":{}})"; }
                else if (path == "/visuals")     { body = R"({"id":0,"method":"audit_visuals","params":{}})"; }
                else if (path == "/lua_refs")    { body = R"({"id":0,"method":"get_lua_ref_stats","params":{}})"; }
                else if (path == "/quiescence")  { body = R"({"id":0,"method":"get_quiescence","params":{}})"; }
                else {
                    enqueueResponse(client, R"({"ok":false,"error":"unknown_get_endpoint"})", 400);
                    continue;
                }
            }

            std::string respJson;
            bool asyncPending = false;
            dispatchSingleOrBatchRpc(L, client.id, body, respJson, asyncPending);
            if (!asyncPending) enqueueResponse(client, respJson, 200);
        } else {
            client.isHttp = false;
            const std::size_t nlPos = view.find('\n');
            if (nlPos == std::string_view::npos) break;

            std::string line = client.inBuf.substr(0, nlPos);
            client.inBuf.erase(0, nlPos + 1);
            while (!line.empty() && (line.back() == '\r' || line.back() == ' ')) line.pop_back();
            if (line.empty()) continue;

            std::string respJson;
            bool asyncPending = false;
            dispatchSingleOrBatchRpc(L, client.id, line, respJson, asyncPending);
            if (!asyncPending) enqueueResponse(client, respJson, 200);
        }
    }
}

void UiDevToolsServer::pollLuaAsyncCompletions(lua_State* L) {
    if (!L || m_clients.empty()) return;

    const int topBefore = lua_gettop(L);
    lua_getglobal(L, "__KESTREL_UI_AUTOTEST_POLL_ASYNC__");
    if (!lua_isfunction(L, -1)) { lua_settop(L, topBefore); return; }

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
                const auto cid = static_cast<uint64_t>(lua_tonumber(L, -1));
                lua_pop(L, 1);

                lua_getfield(L, -1, "json");
                std::size_t jlen = 0;
                const char* jstr = lua_tolstring(L, -1, &jlen);
                const std::string payload = (jstr && jlen > 0) ? std::string(jstr, jlen) : std::string{};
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
        if (sent > 0) client.outOffset += static_cast<std::size_t>(sent);
        else if (sent < 0 && isWouldBlockError()) break;
        else { closeSocketHandle(client.sock); return; }
    }

    if (client.outOffset >= client.outBuf.size()) {
        client.outBuf.clear();
        client.outOffset = 0;
        if (client.closeAfterTx) closeSocketHandle(client.sock);
    }
}

void UiDevToolsServer::pollMainThread(lua_State* L) {
    if (!m_running || m_listenSock < 0) return;

    acceptPendingClients();
    pollLuaAsyncCompletions(L);

    for (ClientConn& client : m_clients) {
        if (client.sock >= 0) readAndDispatchClient(client, L);
        if (client.sock >= 0 && !client.outBuf.empty()) flushClientWrites(client);
    }

    m_clients.erase(
        std::remove_if(m_clients.begin(), m_clients.end(), [](const ClientConn& c) { return c.sock < 0; }),
        m_clients.end());

    if (m_quitRequested) {
        stop();
#if !defined(GCLIENT_STANDALONE_BUILD)
        if (ax::Director* director = ax::Director::getInstance()) director->end();
#endif
    }
}

InFlightTracker& InFlightTracker::instance() noexcept {
    static InFlightTracker s_inst;
    return s_inst;
}

std::atomic<int>& InFlightTracker::counterFor(InFlightChannel channel) noexcept {
    switch (channel) {
        case InFlightChannel::Http:    return m_http;
        case InFlightChannel::Network: return m_net;
        case InFlightChannel::UiAnim:  return m_ui;
    }
    return m_ui;
}

const std::atomic<int>& InFlightTracker::counterFor(InFlightChannel channel) const noexcept {
    switch (channel) {
        case InFlightChannel::Http:    return m_http;
        case InFlightChannel::Network: return m_net;
        case InFlightChannel::UiAnim:  return m_ui;
    }
    return m_ui;
}

void InFlightTracker::increment(InFlightChannel channel, int delta) noexcept {
    if (delta <= 0) return;
    counterFor(channel).fetch_add(delta, std::memory_order_acq_rel);
}

void InFlightTracker::decrement(InFlightChannel channel, int delta) noexcept {
    if (delta <= 0) return;
    auto& atom = counterFor(channel);
    int cur = atom.load(std::memory_order_acquire);
    while (cur > 0) {
        const int next = (cur > delta) ? (cur - delta) : 0;
        if (atom.compare_exchange_weak(cur, next, std::memory_order_acq_rel, std::memory_order_acquire)) {
            return;
        }
    }
}

void InFlightTracker::reset() noexcept {
    m_http.store(0, std::memory_order_release);
    m_net.store(0, std::memory_order_release);
    m_ui.store(0, std::memory_order_release);
}

int InFlightTracker::count(InFlightChannel channel) const noexcept {
    return counterFor(channel).load(std::memory_order_acquire);
}

int InFlightTracker::totalCount() const noexcept {
    return m_http.load(std::memory_order_acquire) +
           m_net.load(std::memory_order_acquire) +
           m_ui.load(std::memory_order_acquire);
}

void UiDevToolsServer::setVirtualFrameStepper(VirtualFrameStepperFn fn) noexcept {
    g_virtualFrameStepper.store(fn, std::memory_order_release);
}

int UiDevToolsServer::stepVirtualFrames(lua_State* L, int count, float fixedDt) {
    if (count <= 0) return 0;
    const int clamped = std::clamp(count, 1, 36000);
    const float dt = (std::isfinite(fixedDt) && fixedDt > 0.0f && fixedDt <= 1.0f)
        ? fixedDt : (1.0f / 60.0f);
    int stepped = clamped;
    if (VirtualFrameStepperFn fn = g_virtualFrameStepper.load(std::memory_order_acquire)) {
        stepped = std::max(0, fn(L, clamped, dt));
    }
    g_totalVirtualFrames.fetch_add(static_cast<uint64_t>(stepped), std::memory_order_acq_rel);
    return stepped;
}

uint64_t UiDevToolsServer::totalVirtualFrames() noexcept {
    return g_totalVirtualFrames.load(std::memory_order_acquire);
}

void UiDevToolsServer::resetVirtualFrameCounter() noexcept {
    g_totalVirtualFrames.store(0, std::memory_order_release);
}

} // namespace gclient::diagnostics
