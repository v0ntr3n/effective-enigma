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

constexpr std::size_t kMaxClients         = 16;
constexpr std::size_t kMaxRequestBytes    = 4u * 1024u * 1024u;
constexpr std::size_t kMaxAssetErrorItems = 512;

std::atomic<bool>               g_visualAuditActive{false};
std::mutex                      g_assetErrorMutex;
uint64_t                        g_assetErrorSeq = 0;
std::vector<AssetLoadErrorRecord> g_assetLoadErrors;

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
struct MissingNodeVisualEntry {
    std::string category;
    std::string asset;
};
std::mutex                                               g_missingNodeMutex;
std::unordered_map<unsigned int, MissingNodeVisualEntry> g_missingNodeByObjId;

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

    if (ax::Renderer* renderer = director->getRenderer()) {
        renderer->render();
    }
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

int luaClearVisualErrors(lua_State* L) {
    UiDevToolsServer::clearAssetLoadErrors();
    lua_pushboolean(L, 1);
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

    const char* kind = classifyNodeKindName(obj);
    std::string text;
    bool isWidget = false;
    bool touchEnabled = false;
    bool isSelected = false;

    if (auto* w = dynamic_cast<ax::ui::Widget*>(obj)) {
        isWidget = true;
        touchEnabled = w->isTouchEnabled() && w->isEnabled();
        if (auto* btn = dynamic_cast<ax::ui::Button*>(w)) {
            text = btn->getTitleText();
        } else if (auto* cb = dynamic_cast<ax::ui::CheckBox*>(w)) {
            isSelected = cb->isSelected();
        } else if (auto* tf = dynamic_cast<ax::ui::TextField*>(w)) {
            text = tf->getString();
        } else if (auto* eb = dynamic_cast<ax::ui::EditBox*>(w)) {
            if (const char* t = eb->getText()) text = t;
        } else if (auto* txt = dynamic_cast<ax::ui::Text*>(w)) {
            text = txt->getString();
        } else if (auto* bm = dynamic_cast<ax::ui::TextBMFont*>(w)) {
            text = bm->getString();
        } else if (auto* ta = dynamic_cast<ax::ui::TextAtlas*>(w)) {
            text = ta->getString();
        }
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

struct VisualIssueRecord {
    std::string selector;
    std::string name;
    std::string kind;
    std::string reason;
    std::string asset;
    int         x = 0;
    int         y = 0;
    int         w = 0;
    int         h = 0;
};

bool isPlaceholderEditorAsset(std::string_view asset) noexcept {
    return asset == "GUI/image.png" || asset == "GUI/button.png" ||
           asset.ends_with("/GUI/image.png") || asset.ends_with("\\GUI\\image.png") ||
           asset.ends_with("/GUI/button.png") || asset.ends_with("\\GUI\\button.png") ||
           asset.find("EditorDefaultRes") != std::string_view::npos ||
           asset.starts_with("Default/");
}

const char* inspectRendererSpriteFailure(ax::Sprite* sp,
                                         ax::Texture2D* whiteTex,
                                         ax::Texture2D* dummyTex) noexcept {
    if (!sp) return "null_renderer_sprite";
    ax::Texture2D* tex = sp->getTexture();
    if (!tex || !tex->getBackendTexture()) return "null_gpu_texture";
    if ((whiteTex && tex == whiteTex) || (dummyTex && tex == dummyTex)) {
        return "fallback_white_or_dummy_texture";
    }
    const ax::Rect& rc = sp->getTextureRect();
    if (rc.size.width <= 0.0f || rc.size.height <= 0.0f) {
        return "zero_texture_rect";
    }
    return nullptr;
}

bool isStretchableUtilityAsset(std::string_view asset) noexcept {
    std::string lower(asset);
    std::transform(lower.begin(), lower.end(), lower.begin(),
                   [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
    return lower.find("toumingtu") != std::string::npos ||
           lower.find("zhezhao") != std::string::npos ||
           lower.find("mask") != std::string::npos ||
           lower.find("black") != std::string::npos ||
           lower.find("heise") != std::string::npos ||
           lower.find("blank") != std::string::npos ||
           lower.find("shadow") != std::string::npos ||
           lower.find("yinying") != std::string::npos ||
           lower.find("fenge") != std::string::npos ||
           lower.find("line") != std::string::npos ||
           lower.find("progress") != std::string::npos;
}

std::string inspectNonScale9Distortion(ax::ui::Widget* w,
                                       bool isScale9,
                                       ax::Sprite* sp,
                                       std::string_view asset) {
    if (!w || isScale9 || !sp || asset.empty() || isPlaceholderEditorAsset(asset) ||
        isStretchableUtilityAsset(asset)) {
        return {};
    }
    const ax::Vec2 wsz = w->getContentSize();
    const ax::Vec2 tsz = sp->getTextureRect().size;
    if (wsz.width < 12.0f || wsz.height < 12.0f || tsz.width < 28.0f || tsz.height < 28.0f) {
        return {};
    }
    const float texAr = tsz.width / tsz.height;
    const float widAr = wsz.width / wsz.height;
    const float arDiff = (std::max)(texAr / widAr, widAr / texAr);
    if (std::abs(wsz.width - 80.0f) < 0.5f && std::abs(wsz.height - 80.0f) < 0.5f &&
        (tsz.width >= 120.0f || tsz.height >= 120.0f) && arDiff > 1.18f) {
        char buf[96];
        std::snprintf(buf, sizeof(buf), "placeholder_80x80_squash(tex=%.0fx%.0f)", tsz.width, tsz.height);
        return buf;
    }
    if (std::abs(wsz.width - 103.0f) < 0.5f && std::abs(wsz.height - 40.0f) < 0.5f &&
        (tsz.width >= 140.0f || tsz.height >= 65.0f) && arDiff > 1.18f) {
        char buf[96];
        std::snprintf(buf, sizeof(buf), "placeholder_103x40_squash(tex=%.0fx%.0f)", tsz.width, tsz.height);
        return buf;
    }
    if (!w->isIgnoreContentAdaptWithSize()) {
        if (arDiff > 1.75f) {
            char buf[112];
            std::snprintf(buf, sizeof(buf), "non_scale9_aspect_distortion(wid=%.0fx%.0f,tex=%.0fx%.0f)",
                          wsz.width, wsz.height, tsz.width, tsz.height);
            return buf;
        }
    }
    return {};
}

void walkVisualAuditTree(ax::Node* node,
                         const std::string& parentPath,
                         int depth,
                         ax::Texture2D* whiteTex,
                         ax::Texture2D* dummyTex,
                         std::vector<VisualIssueRecord>& outIssues) {
    if (!node || depth > 40 || outIssues.size() >= 200) return;
    if (!node->isVisible()) return;
    if (node->isCascadeOpacityEnabled() && node->getDisplayedOpacity() == 0) return;
    if (!node->isCascadeOpacityEnabled() && node->getOpacity() == 0) return;

    std::string segName(node->getName());
    const char* kind = classifyNodeKindName(node);
    if (segName.empty()) segName = kind;

    const std::string curPath = parentPath.empty() ? segName : (parentPath + "/" + segName);

    auto recordIssue = [&](std::string reason, std::string asset) {
        const ax::Vec2 sz = node->getContentSize();
        const ax::Vec2 wp = node->convertToWorldSpace(ax::Vec2::ZERO);
        VisualIssueRecord rec;
        rec.selector = curPath;
        rec.name     = std::string(node->getName());
        rec.kind     = kind;
        rec.reason   = std::move(reason);
        rec.asset    = std::move(asset);
        rec.x        = static_cast<int>(std::lround(wp.x));
        rec.y        = static_cast<int>(std::lround(wp.y));
        rec.w        = static_cast<int>(std::lround(sz.width));
        rec.h        = static_cast<int>(std::lround(sz.height));
        outIssues.push_back(std::move(rec));
    };

    bool flaggedByTag = false;
    {
        std::lock_guard<std::mutex> lock(g_missingNodeMutex);
        if (auto it = g_missingNodeByObjId.find(node->_ID); it != g_missingNodeByObjId.end()) {
            if (!isPlaceholderEditorAsset(it->second.asset)) {
                recordIssue("missing_" + it->second.category, it->second.asset);
                flaggedByTag = true;
            }
        }
    }

    if (!flaggedByTag) {
        if (auto* img = dynamic_cast<ax::ui::ImageView*>(node)) {
            const ax::ResourceData rf = img->getRenderFile();
            if (!rf.file.empty() && !isPlaceholderEditorAsset(rf.file)) {
                auto* s9 = dynamic_cast<ax::ui::Scale9Sprite*>(img->getVirtualRenderer());
                ax::Sprite* sp = s9 ? s9->getSprite() : dynamic_cast<ax::Sprite*>(img->getVirtualRenderer());
                if (const char* why = inspectRendererSpriteFailure(sp, whiteTex, dummyTex)) {
                    recordIssue(why, rf.file);
                } else if (std::string dist = inspectNonScale9Distortion(img, img->isScale9Enabled(), sp, rf.file);
                           !dist.empty()) {
                    recordIssue(std::move(dist), rf.file);
                }
            }
        } else if (auto* btn = dynamic_cast<ax::ui::Button*>(node)) {
            const ax::ResourceData nf = btn->getNormalFile();
            if (!nf.file.empty() && !isPlaceholderEditorAsset(nf.file)) {
                auto* s9 = btn->getRendererNormal();
                ax::Sprite* sp = s9 ? s9->getSprite() : nullptr;
                if (const char* why = inspectRendererSpriteFailure(sp, whiteTex, dummyTex)) {
                    recordIssue(why, nf.file);
                } else if (std::string dist = inspectNonScale9Distortion(btn, btn->isScale9Enabled(), sp, nf.file);
                           !dist.empty()) {
                    recordIssue(std::move(dist), nf.file);
                }
            }
        } else if (auto* bar = dynamic_cast<ax::ui::LoadingBar*>(node)) {
            const ax::ResourceData rf = bar->getRenderFile();
            if (!rf.file.empty() && !isPlaceholderEditorAsset(rf.file) && bar->getPercent() > 0.0f) {
                auto* s9 = dynamic_cast<ax::ui::Scale9Sprite*>(bar->getVirtualRenderer());
                ax::Sprite* sp = s9 ? s9->getSprite() : dynamic_cast<ax::Sprite*>(bar->getVirtualRenderer());
                if (const char* why = inspectRendererSpriteFailure(sp, whiteTex, dummyTex)) {
                    recordIssue(why, rf.file);
                }
            }
        }
    }

    for (ax::Node* child : node->getChildren()) {
        walkVisualAuditTree(child, curPath, depth + 1, whiteTex, dummyTex, outIssues);
    }
}

// __GCLIENT_AUDIT_VISUALS__(rootNodeOpt, sinceAssetErrSeqOpt) -> visualErrorsTable, assetLoadErrorsTable, latestAssetSeq
int luaAuditVisuals(lua_State* L) {
    ax::Director* director = ax::Director::getInstance();
    ax::Node* root = nullptr;
    if (lua_gettop(L) >= 1 && !lua_isnil(L, 1)) {
        root = dynamic_cast<ax::Node*>(extractLiveAxObject(L, 1));
    }
    if (!root && director) {
        root = director->getRunningScene();
    }

    const uint64_t sinceSeq = (lua_gettop(L) >= 2 && lua_isnumber(L, 2))
        ? static_cast<uint64_t>(std::max<lua_Number>(0.0, lua_tonumber(L, 2)))
        : 0u;

    std::vector<VisualIssueRecord> issues;
    if (root && director) {
        ax::TextureCache* tc = director->getTextureCache();
        ax::Texture2D* whiteTex = tc ? tc->getWhiteTexture() : nullptr;
        ax::Texture2D* dummyTex = tc ? tc->getDummyTexture() : nullptr;
        walkVisualAuditTree(root, "", 0, whiteTex, dummyTex, issues);
    }

    lua_createtable(L, static_cast<int>(issues.size()), 0);
    for (std::size_t i = 0; i < issues.size(); ++i) {
        const auto& it = issues[i];
        lua_createtable(L, 0, 6);
        lua_pushlstring(L, it.selector.data(), it.selector.size());
        lua_setfield(L, -2, "selector");
        lua_pushlstring(L, it.name.data(), it.name.size());
        lua_setfield(L, -2, "name");
        lua_pushlstring(L, it.kind.data(), it.kind.size());
        lua_setfield(L, -2, "kind");
        lua_pushlstring(L, it.reason.data(), it.reason.size());
        lua_setfield(L, -2, "reason");
        lua_pushlstring(L, it.asset.data(), it.asset.size());
        lua_setfield(L, -2, "asset");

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
        lua_pushnumber(L, static_cast<lua_Number>(e.seq));
        lua_setfield(L, -2, "seq");
        lua_pushlstring(L, e.category.data(), e.category.size());
        lua_setfield(L, -2, "category");
        lua_pushlstring(L, e.asset.data(), e.asset.size());
        lua_setfield(L, -2, "asset");
        lua_pushlstring(L, e.detail.data(), e.detail.size());
        lua_setfield(L, -2, "detail");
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

UiDevToolsServer::~UiDevToolsServer() {
    stop();
}

bool UiDevToolsServer::isVisualAuditActive() noexcept {
    return g_visualAuditActive.load(std::memory_order_relaxed);
}

void UiDevToolsServer::setVisualAuditEnabled(bool enabled) noexcept {
    g_visualAuditActive.store(enabled, std::memory_order_release);
}

void UiDevToolsServer::recordMissingAssetLoad(std::string_view category,
                                              std::string_view assetPath,
                                              std::string_view detail) {
    if (!isVisualAuditActive() || assetPath.empty()) return;
    std::lock_guard<std::mutex> lock(g_assetErrorMutex);
    // Suppress immediate consecutive duplicates for the same (category, asset)
    for (auto it = g_assetLoadErrors.rbegin(); it != g_assetLoadErrors.rend(); ++it) {
        if (it->category == category && it->asset == assetPath) {
            return;
        }
    }
    AssetLoadErrorRecord rec;
    rec.seq      = ++g_assetErrorSeq;
    rec.category = std::string(category);
    rec.asset    = std::string(assetPath);
    rec.detail   = std::string(detail);
    if (g_assetLoadErrors.size() >= kMaxAssetErrorItems) {
        g_assetLoadErrors.erase(g_assetLoadErrors.begin());
    }
    g_assetLoadErrors.push_back(std::move(rec));
}

std::vector<AssetLoadErrorRecord> UiDevToolsServer::snapshotAssetLoadErrors(uint64_t sinceSeq) {
    std::vector<AssetLoadErrorRecord> out;
    std::lock_guard<std::mutex> lock(g_assetErrorMutex);
    for (const auto& rec : g_assetLoadErrors) {
        if (rec.seq > sinceSeq) {
            out.push_back(rec);
        }
    }
    return out;
}

void UiDevToolsServer::clearAssetLoadErrors() noexcept {
    std::lock_guard<std::mutex> lock(g_assetErrorMutex);
    g_assetLoadErrors.clear();
}

#if !defined(GCLIENT_STANDALONE_BUILD)
void UiDevToolsServer::tagMissingNodeVisual(ax::Node* node,
                                            std::string_view category,
                                            std::string_view assetPath) {
    if (!isVisualAuditActive() || !node || assetPath.empty() || isPlaceholderEditorAsset(assetPath)) {
        return;
    }
    {
        std::lock_guard<std::mutex> lock(g_missingNodeMutex);
        if (g_missingNodeByObjId.size() >= 4096u) {
            g_missingNodeByObjId.clear();
        }
        g_missingNodeByObjId[node->_ID] = MissingNodeVisualEntry{
            std::string(category),
            std::string(assetPath),
        };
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
    lua_pushcfunction(L, &luaMonotonicMs);
    lua_setglobal(L, "__GCLIENT_MONOTONIC_MS__");
    lua_pushcfunction(L, &luaRequestQuit);
    lua_setglobal(L, "__GCLIENT_REQUEST_QUIT__");
    lua_pushcfunction(L, &luaClearVisualErrors);
    lua_setglobal(L, "__GCLIENT_CLEAR_VISUAL_ERRORS__");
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
    lua_pushcfunction(L, &luaAuditVisuals);
    lua_setglobal(L, "__GCLIENT_AUDIT_VISUALS__");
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

    m_listenSock    = sock;
    m_bindHost      = host;
    m_running       = true;
    m_quitRequested = false;
    setVisualAuditEnabled(true);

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
    setVisualAuditEnabled(false);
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

    while (!client.inBuf.empty() && client.sock >= 0) {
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
                } else if (path == "/visuals") {
                    body = R"({"id":0,"method":"audit_visuals","params":{}})";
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
