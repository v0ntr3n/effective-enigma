

#include "AppDelegate.h"
#include "bindings/CConfigManager.h"
#include "bindings/LuaHelpers.h"
#include "bindings/LuaBindingsRegistry.h"
#include "bindings/LuaHttpAndCrypto.h"
#include "bindings/NetworkResilienceHook.h"
#include "bindings/LuaAssetPathResolver.h"
#include "bindings/LuaSpineBindings.h"

#include "assets/BtDecryptHook.h"
#include "assets/PbGuiLoader.h"
#include "assets/PlistbLoader.h"
#include "assets/SpineJsonCompat.h"
#include "assets/XmlbArmatureLoader.h"
#include "common/KestrelBinaryReader.h"
#include "common/KestrelPerfPolicy.h"
#include "compat/Axmol226Compat.h"
#include "diagnostics/CrashAndTelemetry.h"
#include "diagnostics/UiDevToolsServer.h"

#include "ui/CocosGUI.h"
#include "ui/UIRichText.h"
#include "ui/UIScale9Sprite.h"
#include "cocostudio/CocoStudio.h"
#include "spine/SkeletonAnimation.h"
#include "spine/spine.h"

extern "C" {
#include "lua.h"
#include "lauxlib.h"
}
#include "tolua++.h"
#include "lua-bindings/manual/tolua_fix.h"
#include "common/LuaBindTemplates.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <memory>
#include <mutex>
#include <span>
#include <string>
#include <string_view>
#include <unordered_map>
#include <unordered_set>
#include <vector>

USING_NS_CC;

#include "bindings/LuaHelpersInternal.h"

namespace gclient::bindings::lh_detail {


template <typename T, lb::FixedName Tag>
struct TypeTagEntry {};

template <typename... Entries>
struct RuntimeTypeTable;

template <>
struct RuntimeTypeTable<> {
    static const char* match(ax::Object*) noexcept { return "ax.Object"; }
};

template <typename T, lb::FixedName Tag, typename... Rest>
struct RuntimeTypeTable<TypeTagEntry<T, Tag>, Rest...> {
    static const char* match(ax::Object* obj) noexcept {
        return dynamic_cast<T*>(obj) ? Tag.c_str() : RuntimeTypeTable<Rest...>::match(obj);
    }
};

const char* inferRuntimeToluaType(ax::Object* obj) noexcept {
    if (!obj) return "ax.Object";
    using Table = RuntimeTypeTable<
        TypeTagEntry<spine::SkeletonAnimation, "SpineLuaAnimation">,
        TypeTagEntry<ax::ui::RichText, "RichText">,
        TypeTagEntry<ax::ui::RichElementText, "RichElementText">,
        TypeTagEntry<ax::ui::RichElementImage, "RichElementImage">,
        TypeTagEntry<ax::ui::RichElementCustomNode, "RichElementCustomNode">,
        TypeTagEntry<ax::ui::RichElementNewLine, "RichElementNewLine">,
        TypeTagEntry<ax::ui::TouchGroup, "TouchGroup">,
        TypeTagEntry<ax::ui::Button, "axui.Button">,
        TypeTagEntry<ax::ui::ImageView, "axui.ImageView">,
        TypeTagEntry<ax::ui::Text, "axui.Text">,
        TypeTagEntry<ax::ui::TextAtlas, "axui.TextAtlas">,
        TypeTagEntry<ax::ui::TextBMFont, "axui.TextBMFont">,
        TypeTagEntry<ax::ui::LoadingBar, "axui.LoadingBar">,
        TypeTagEntry<ax::ui::CheckBox, "axui.CheckBox">,
        TypeTagEntry<ax::ui::Slider, "axui.Slider">,
        TypeTagEntry<ax::ui::TextField, "axui.TextField">,
        TypeTagEntry<ax::ui::RadioButton, "axui.RadioButton">,
        TypeTagEntry<ax::ui::RadioButtonGroup, "axui.RadioButtonGroup">,
        TypeTagEntry<ax::ui::AbstractCheckButton, "axui.AbstractCheckButton">,
        TypeTagEntry<ax::ui::EditBox, "axui.EditBox">,
        TypeTagEntry<ax::ui::TabHeader, "axui.TabHeader">,
        TypeTagEntry<ax::ui::TabControl, "axui.TabControl">,
        TypeTagEntry<ax::ui::HBox, "axui.HBox">,
        TypeTagEntry<ax::ui::VBox, "axui.VBox">,
        TypeTagEntry<ax::ui::RelativeBox, "axui.RelativeBox">,
        TypeTagEntry<ax::ui::ListView, "axui.ListView">,
        TypeTagEntry<ax::ui::PageView, "axui.PageView">,
        TypeTagEntry<ax::ui::ScrollView, "axui.ScrollView">,
        TypeTagEntry<ax::ui::Layout, "axui.Layout">,
        TypeTagEntry<ax::ui::Widget, "axui.Widget">,
        TypeTagEntry<ax::ui::Scale9Sprite, "axui.Scale9Sprite">,
        TypeTagEntry<cocostudio::Armature, "ccs.Armature">,
        TypeTagEntry<cocostudio::Bone, "ccs.Bone">,
        TypeTagEntry<cocostudio::Skin, "ccs.Skin">,
        TypeTagEntry<ax::Label, "ax.Label">,
        TypeTagEntry<ax::Sprite, "ax.Sprite">,
        TypeTagEntry<ax::DrawNode, "ax.DrawNode">,
        TypeTagEntry<ax::MenuItem, "ax.MenuItem">,
        TypeTagEntry<ax::Menu, "ax.Menu">,
        TypeTagEntry<ax::Scene, "ax.Scene">,
        TypeTagEntry<ax::Layer, "ax.Layer">,
        TypeTagEntry<ax::Node, "ax.Node">>;
    return Table::match(obj);
}

inline void releaseEngineScriptHandler(int& handler) {
    if (handler != 0) {
        if (auto* mgr = ax::ScriptEngineManager::getInstance()) {
            if (auto* eng = mgr->getScriptEngine()) eng->removeScriptHandler(handler);
        }
        handler = 0;
    }
}

using gclient::bindings::doesAnyVariantExist;
using gclient::bindings::resolveVietnameseTtfPath;
using gclient::bindings::resolveWidgetTexArg;
using gclient::bindings::tryMatchSpriteFrameKey;
bool readLuaColor3B(lua_State* L, int idx, ax::Color3B& out) {
    const int absIdx = lb::toAbsIndex(L, idx);
    if (lua_istable(L, absIdx)) {
        auto chan = [&](const char* k) -> uint8_t {
            lua_getfield(L, absIdx, k);
            const int v = static_cast<int>(lua_tointeger(L, -1));
            lua_pop(L, 1);
            return static_cast<uint8_t>(std::clamp(v, 0, 255));
        };
        out = ax::Color3B(chan("r"), chan("g"), chan("b"));
        return true;
    }
    tolua_Error err{};
    if (tolua_isusertype(L, absIdx, "ccColor3B", 0, &err) ||
        tolua_isusertype(L, absIdx, "ax.Color3B", 0, &err) ||
        tolua_isusertype(L, absIdx, "cc.Color3B", 0, &err)) {
        if (auto* ptr = static_cast<ax::Color3B*>(tolua_tousertype(L, absIdx, nullptr))) {
            out = *ptr;
            return true;
        }
    }
    return false;
}

bool readLuaVec2(lua_State* L, int idx, ax::Vec2& out) {
    const int absIdx = lb::toAbsIndex(L, idx);
    if (lua_istable(L, absIdx)) {
        auto comp = [&](const char* k1, const char* k2, int arrIdx) -> float {
            lua_getfield(L, absIdx, k1);
            if (lua_isnil(L, -1)) { lua_pop(L, 1); lua_getfield(L, absIdx, k2); }
            if (lua_isnil(L, -1)) { lua_pop(L, 1); lua_rawgeti(L, absIdx, arrIdx); }
            const float v = static_cast<float>(lua_tonumber(L, -1));
            lua_pop(L, 1);
            return v;
        };
        out.x = comp("x", "width", 1);
        out.y = comp("y", "height", 2);
        return true;
    }
    tolua_Error err{};
    if (tolua_isusertype(L, absIdx, "CCPoint", 0, &err) ||
        tolua_isusertype(L, absIdx, "CCSize", 0, &err) ||
        tolua_isusertype(L, absIdx, "ax.Vec2", 0, &err) ||
        tolua_isusertype(L, absIdx, "vec2_table", 0, &err)) {
        if (auto* ptr = static_cast<ax::Vec2*>(tolua_tousertype(L, absIdx, nullptr))) {
            out = *ptr;
            return true;
        }
    }
    return false;
}

bool readLuaRect(lua_State* L, int idx, ax::Rect& out, bool allowEmptyTable) {
    const int absIdx = lb::toAbsIndex(L, idx);
    if (lua_istable(L, absIdx)) {
        auto getNum = [&](int tblIdx, const char* k, int arrIdx, float& dst) -> bool {
            lua_getfield(L, tblIdx, k);
            if (lua_isnil(L, -1) && arrIdx > 0) { lua_pop(L, 1); lua_rawgeti(L, tblIdx, arrIdx); }
            const bool ok = lua_isnumber(L, -1) != 0;
            if (ok) dst = static_cast<float>(lua_tonumber(L, -1));
            lua_pop(L, 1);
            return ok;
        };
        float x = 0.0f, y = 0.0f, w = 0.0f, h = 0.0f;
        bool hasOrigin = getNum(absIdx, "x", 1, x) & getNum(absIdx, "y", 2, y);
        bool hasSize   = getNum(absIdx, "width", 3, w) & getNum(absIdx, "height", 4, h);
        lua_getfield(L, absIdx, "origin");
        if (lua_istable(L, -1)) {
            const int oIdx = lua_gettop(L);
            hasOrigin = (getNum(oIdx, "x", 1, x) | getNum(oIdx, "y", 2, y)) || hasOrigin;
        }
        lua_pop(L, 1);
        lua_getfield(L, absIdx, "size");
        if (lua_istable(L, -1)) {
            const int sIdx = lua_gettop(L);
            hasSize = (getNum(sIdx, "width", 1, w) | getNum(sIdx, "height", 2, h)) || hasSize;
        }
        lua_pop(L, 1);
        if (allowEmptyTable || hasOrigin || hasSize) {
            out = ax::Rect(x, y, w, h);
            return true;
        }
        return false;
    }
    tolua_Error err{};
    if (tolua_isusertype(L, absIdx, "CCRect", 0, &err) ||
        tolua_isusertype(L, absIdx, "ax.Rect", 0, &err)) {
        if (auto* ptr = static_cast<ax::Rect*>(tolua_tousertype(L, absIdx, nullptr))) {
            out = *ptr;
            return true;
        }
    }
    return false;
}

inline bool readLuaRectOpt(lua_State* L, int idx, ax::Rect& out) {
    return (lua_gettop(L) >= idx && !lua_isnil(L, idx)) ? readLuaRect(L, idx, out, true) : false;
}

int callOriginalMethod(lua_State* L) {
    if (!lua_isfunction(L, lua_upvalueindex(1))) return 0;
    const int nargs = lua_gettop(L);
    lua_pushvalue(L, lua_upvalueindex(1));
    lua_insert(L, 1);
    lua_call(L, nargs, LUA_MULTRET);
    return lua_gettop(L);
}

std::mutex                      g_luaFuncsNamesMutex;
std::unordered_set<std::string> g_registeredLuaFuncNames;

std::mutex       g_timerTrackerMutex;
CTimer*          g_sharedTimerInstance = nullptr;
std::vector<int> g_pendingTimerLuaRefs;


} // namespace gclient::bindings::lh_detail

using namespace gclient::bindings::lh_detail;

CLuaFuncs* CLuaFuncs::sharedLuaFuncs() {
    static CLuaFuncs* s_ins = new CLuaFuncs();
    return s_ins;
}

CLuaFuncs::~CLuaFuncs() = default;

void CLuaFuncs::addHandler(const char* name, int luaFuncRef) {
    if (!name) return;
    removeHandler(name);
    if (luaFuncRef != 0) {
        m_handlers[name] = luaFuncRef;
        std::lock_guard<std::mutex> lock(g_luaFuncsNamesMutex);
        g_registeredLuaFuncNames.insert(name);
    }
}

void CLuaFuncs::removeHandler(const char* name) {
    if (!name) return;
    {
        std::lock_guard<std::mutex> lock(g_luaFuncsNamesMutex);
        g_registeredLuaFuncNames.erase(name);
    }
    auto it = m_handlers.find(name);
    if (it != m_handlers.end()) {
        int ref = it->second;
        releaseEngineScriptHandler(ref);
        m_handlers.erase(it);
    }
}

int CLuaFuncs::call(const char* name, const std::list<ax::LuaValue>& args) {
    if (!name) return 0;
    auto it = m_handlers.find(name);
    if (it == m_handlers.end()) return 0;
    auto* eng = ax::LuaEngine::getInstance();
    auto* stack = eng ? eng->getLuaStack() : nullptr;
    if (!stack) return 0;
    for (const auto& v : args) stack->pushLuaValue(v);
    return stack->executeFunctionByHandler(it->second, static_cast<int>(args.size()));
}

CTimer* CTimer::sharedTimer() {
    std::lock_guard<std::mutex> lock(g_timerTrackerMutex);
    if (!g_sharedTimerInstance) g_sharedTimerInstance = new CTimer();
    return g_sharedTimerInstance;
}

CTimer::~CTimer() = default;

void CTimer::addEvent(int delaySeconds, int luaFuncRef) {
    if (luaFuncRef == 0) return;
    {
        std::lock_guard<std::mutex> trackLock(g_timerTrackerMutex);
        g_pendingTimerLuaRefs.push_back(luaFuncRef);
    }
    std::lock_guard<std::mutex> lock(m_mutex);
    m_events.push_back(Event{std::time(nullptr) + (std::max)(0, delaySeconds), luaFuncRef});
}

void CTimer::update(float ) {
    std::vector<int> readyRefs;
    const std::time_t now = std::time(nullptr);
    {
        std::lock_guard<std::mutex> lock(m_mutex);
        for (auto it = m_events.begin(); it != m_events.end();) {
            if (now >= it->fireAt) {
                readyRefs.push_back(it->luaFuncRef);
                it = m_events.erase(it);
            } else {
                ++it;
            }
        }
    }
    if (readyRefs.empty()) return;
    {
        std::lock_guard<std::mutex> trackLock(g_timerTrackerMutex);
        for (int ref : readyRefs) {
            auto found = std::find(g_pendingTimerLuaRefs.begin(), g_pendingTimerLuaRefs.end(), ref);
            if (found != g_pendingTimerLuaRefs.end()) g_pendingTimerLuaRefs.erase(found);
        }
    }
    this->retain();
    auto* eng = ax::LuaEngine::getInstance();
    if (auto* stack = eng ? eng->getLuaStack() : nullptr) {
        for (int ref : readyRefs) {
            stack->executeFunctionByHandler(ref, 0);
            stack->removeScriptHandler(ref);
        }
    }
    this->release();
}

CCStrokeLabel* CCStrokeLabel::create(const char* text, const char* fontName, int fontSize) {
    auto* ret = new CCStrokeLabel();
    const std::string txt = text ? text : "";
    const std::string rawFn = (fontName && *fontName) ? fontName : "";
    const float fs = static_cast<float>(fontSize > 0 ? fontSize : 20);
    const std::string resolvedTtf = resolveVietnameseTtfPath(rawFn);

    bool ok = false;
    if (!resolvedTtf.empty()) {
        ok = ret->initWithTTF(txt, resolvedTtf, fs);
    } else {
        ret->setSystemFontName(rawFn.empty() ? "Arial" : rawFn);
        ret->setSystemFontSize(fs);
        ret->setString(txt);
        ok = true;
    }
    if (ok) {
        ret->autorelease();
        return ret;
    }
    delete ret;
    return nullptr;
}

void CCStrokeLabel::setStroke(unsigned int strokeSize, ax::Color4B color) {
    if (strokeSize > 0) enableOutline(color, static_cast<int>(strokeSize));
    else disableEffect(ax::LabelEffect::OUTLINE);
}

void CCStrokeLabel::setContrast(float ) {}

SpriteBlur* SpriteBlur::create(const char* filename) {
    auto* ret = new SpriteBlur();
    const std::string resolved = filename ? gclient::compat::ResolveConvertedAssetPath(filename) : std::string();
    if ((!resolved.empty() && ret->initWithFile(resolved)) || ret->init()) {
        ret->autorelease();
        return ret;
    }
    delete ret;
    return nullptr;
}

SpriteBlur* SpriteBlur::createWithTexture(ax::Texture2D* texture) {
    auto* ret = new SpriteBlur();
    if ((texture && ret->initWithTexture(texture, ax::Rect(0.0f, 0.0f,
            texture->getContentSize().width, texture->getContentSize().height))) ||
        ret->init()) {
        ret->autorelease();
        return ret;
    }
    delete ret;
    return nullptr;
}

bool SpriteBlur::initWithTexture(ax::Texture2D* texture, const ax::Rect& rect) {
    return ax::Sprite::initWithTexture(texture, rect, false);
}

void SpriteBlur::initProgram() {}
void SpriteBlur::setBlurSize(float size) { m_blurSize = size; }
void SpriteBlur::listenBack2Foreground(ax::Object* ) {}
void SpriteBlur::draw(ax::Renderer* renderer, const ax::Mat4& transform, uint32_t flags) {
    ax::Sprite::draw(renderer, transform, flags);
}

int tolua_extensions_ccb_open(lua_State* ) { return 1; }

extern "C" int luaopen_lua_extensions(lua_State* L) {
    gclient::bindings::registerLuaHttpAndCrypto(L);
    return 1;
}

namespace {

std::mutex              g_luaScriptEntriesMutex;
std::unordered_set<int> g_activeLuaScriptEntries;

int hook_Scheduler_scheduleScriptFunc(lua_State* L) {
    const int nret = callOriginalMethod(L);
    if (nret >= 1 && lua_isnumber(L, -1)) {
        if (const int entryId = static_cast<int>(lua_tointeger(L, -1)); entryId > 0) {
            std::lock_guard<std::mutex> lock(g_luaScriptEntriesMutex);
            g_activeLuaScriptEntries.insert(entryId);
        }
    }
    return nret;
}

int hook_Scheduler_unscheduleScriptEntry(lua_State* L) {
    if (lua_isnumber(L, 2)) {
        std::lock_guard<std::mutex> lock(g_luaScriptEntriesMutex);
        g_activeLuaScriptEntries.erase(static_cast<int>(lua_tointeger(L, 2)));
    }
    return callOriginalMethod(L);
}

int hook_FileUtils_isFileExist(lua_State* L) {
    const char* path = lua_tostring(L, 2);
    lua_pushboolean(L, (path && *path && doesAnyVariantExist(path)) ? 1 : 0);
    return 1;
}

int hook_TextureCache_addImage(lua_State* L) {
    const char* path = lua_tostring(L, 2);
    if (!path || !*path) { lua_pushnil(L); return 1; }
    auto* cache = ax::Director::getInstance()->getTextureCache();
    pushAxObj(L,
              cache ? gclient::compat::AddImageWithOpaqueJpgRgb565(
                          cache, gclient::compat::ResolveConvertedAssetPath(path))
                    : nullptr,
              "ax.Texture2D");
    return 1;
}

int hook_TextureCache_removeUnusedTextures(lua_State* L) {
    (void)gclient::bindings::purgeUnusedSpineCache();
    int nRet = 0;
    if (lua_isfunction(L, lua_upvalueindex(1))) {
        nRet = callOriginalMethod(L);
    } else if (auto* cache = ax::Director::getInstance()->getTextureCache()) {
        cache->removeUnusedTextures();
    }
    static std::chrono::steady_clock::time_point s_lastAuxiliaryPurge{};
    const auto now = std::chrono::steady_clock::now();
    if (s_lastAuxiliaryPurge == std::chrono::steady_clock::time_point{} ||
        (now - s_lastAuxiliaryPurge) >= std::chrono::seconds(2)) {
        s_lastAuxiliaryPurge = now;
        if (auto* cfgMgr = CConfigurationManager::sharedConfigurationManager(false)) {
            cfgMgr->releaseMemory();
        }
        if (auto* audio = CocosDenshion::SimpleAudioEngine::sharedEngine()) {
            (void)audio->pruneUnusedAudioBuffers();
        }
    }
    return nRet;
}

int hook_TextureCache_removeTextureForKey(lua_State* L) {
    if (const char* key = lua_tostring(L, 2); key && *key) {
        if (auto* cache = ax::Director::getInstance()->getTextureCache()) {
            cache->removeTextureForKey(key);
            const std::string resolved = gclient::compat::ResolveConvertedAssetPath(key);
            if (resolved != key) cache->removeTextureForKey(resolved);
        }
    }
    return 0;
}

int hook_SpriteFrameCache_addSpriteFrames(lua_State* L) {
    const char* plist = lua_tostring(L, 2);
    if (!plist || !*plist) return 0;

    ax::Texture2D* explicitTex = (lua_gettop(L) >= 3 && lua_type(L, 3) == LUA_TUSERDATA)
        ? lb::getAxObject<ax::Texture2D>(L, 3)
        : nullptr;
    std::string explicitTexPath;
    if (!explicitTex && lua_gettop(L) >= 3 && lua_type(L, 3) == LUA_TSTRING) {
        if (const char* rawTex = lua_tostring(L, 3); rawTex && *rawTex) {
            explicitTexPath = gclient::compat::ResolveConvertedAssetPath(rawTex);
            if (auto* cache = ax::Director::getInstance()->getTextureCache()) {
                explicitTex = cache->addImage(explicitTexPath);
            }
        }
    }

    if (gclient::assets::PlistbLoader::AddSpriteFramesWithBinary(plist, explicitTex)) return 0;

    const std::string resolvedPlist = gclient::compat::ResolveConvertedAssetPath(plist);
    auto* fu = ax::FileUtils::getInstance();
    if (fu && fu->isFileExist(resolvedPlist) && resolvedPlist.ends_with(".plist")) {
        auto* sfc = ax::SpriteFrameCache::getInstance();
        if (explicitTex) sfc->addSpriteFramesWithFile(resolvedPlist, explicitTex);
        else if (!explicitTexPath.empty()) sfc->addSpriteFramesWithFile(resolvedPlist, explicitTexPath);
        else sfc->addSpriteFramesWithFile(resolvedPlist);
        return 0;
    }

    gclient::diagnostics::UiDevToolsServer::recordMissingAssetLoad(
        "plist_sheet", plist, "SpriteFrameCache::addSpriteFrames failed");
    return 0;
}

int hook_SpriteFrameCache_getSpriteFrameByName(lua_State* L) {
    const char* name = lua_tostring(L, 2);
    if (!name || !*name) { lua_pushnil(L); return 1; }
    const char* clean = (*name == '#') ? (name + 1) : name;
    pushAxObj(L, ax::SpriteFrameCache::getInstance()->getSpriteFrameByName(clean), "ax.SpriteFrame");
    return 1;
}

int hook_SpriteFrameCache_removeSpriteFramesFromFile(lua_State* L) {
    if (const char* plist = lua_tostring(L, 2); plist && *plist) {
        (void)gclient::assets::PlistbLoader::RemoveSpriteFramesWithBinary(plist);
        const std::string resolved = gclient::compat::ResolveConvertedAssetPath(plist);
        if (ax::FileUtils::getInstance()->isFileExist(resolved)) {
            ax::SpriteFrameCache::getInstance()->removeSpriteFramesFromFile(resolved);
        }
    }
    return 0;
}

int hook_GUIReader_widgetFromJsonFile(lua_State* L) {
    const char* fileName = lua_tostring(L, 2);
    if (!fileName || !*fileName) { lua_pushnil(L); return 1; }
    if (ax::ui::Widget* w = gclient::assets::PbGuiLoader::WidgetFromPbFile(fileName)) {
        pushAxObj(L, w);
        return 1;
    }
    if (!ax::FileUtils::getInstance()->isFileExist(fileName)) {
        lua_pushnil(L);
        return 1;
    }
    return callOriginalMethod(L);
}

int hook_SceneReader_createNodeWithSceneFile(lua_State* L) {
    if (const char* fileName = lua_tostring(L, 2); fileName && *fileName) {
        if (ax::Node* n = gclient::assets::PbGuiLoader::SceneFromPbFile(fileName)) {
            pushAxObj(L, n, "ax.Node");
            return 1;
        }
    }
    return callOriginalMethod(L);
}

class DeferredArmatureAsyncCallback;
std::vector<DeferredArmatureAsyncCallback*> g_pendingArmatureCallbacks;

class DeferredArmatureAsyncCallback final : public ax::Object {
public:
    explicit DeferredArmatureAsyncCallback(int luaHandler) : m_luaHandler(luaHandler) {
        g_pendingArmatureCallbacks.push_back(this);
        ensureOnScheduler();
    }

    ~DeferredArmatureAsyncCallback() override {
        g_pendingArmatureCallbacks.erase(
            std::remove(g_pendingArmatureCallbacks.begin(), g_pendingArmatureCallbacks.end(), this),
            g_pendingArmatureCallbacks.end());
        releaseEngineScriptHandler(m_luaHandler);
    }

    void ensureOnScheduler() {
        if (auto* dir = ax::Director::getInstance()) {
            if (auto* sched = dir->getScheduler()) {
                if (!sched->isScheduled(AX_SCHEDULE_SELECTOR(DeferredArmatureAsyncCallback::onFire), this)) {
                    sched->schedule(AX_SCHEDULE_SELECTOR(DeferredArmatureAsyncCallback::onFire),
                                    this, 0.0f, 0u, 0.0f, false);
                }
            }
        }
    }

    void cancelAndRelease() {
        unscheduleSelf();
        releaseEngineScriptHandler(m_luaHandler);
        release();
    }

    void onFire(float ) {
        unscheduleSelf();
        const int handler = m_luaHandler;
        m_luaHandler = 0;
        if (handler != 0) {
            if (auto* eng = ax::LuaEngine::getInstance()) {
                if (auto* stack = eng->getLuaStack()) {
                    stack->pushFloat(1.0f);
                    stack->executeFunctionByHandler(handler, 1);
                    stack->removeScriptHandler(handler);
                }
            }
        }
        release();
    }

private:
    void unscheduleSelf() {
        if (auto* dir = ax::Director::getInstance()) {
            if (auto* sched = dir->getScheduler()) sched->unscheduleAllForTarget(this);
        }
    }

    int m_luaHandler = 0;
};

bool loadArmatureWithXmlbFallback(const char* imagePath, const char* plistPath, const char* configPath) {
    if (!configPath || !*configPath) return false;
    const std::string resolvedImg   = imagePath ? gclient::compat::ResolveConvertedAssetPath(imagePath) : std::string();
    const std::string resolvedPlist = plistPath ? gclient::compat::ResolveConvertedAssetPath(plistPath) : std::string();

    if (gclient::assets::XmlbArmatureLoader::AddDataFromXmlbFile(resolvedImg, resolvedPlist, configPath)) {
        return true;
    }
    auto* fu = ax::FileUtils::getInstance();
    if (fu && fu->isFileExist(configPath)) {
        auto* mgr = cocostudio::ArmatureDataManager::getInstance();
        if (!resolvedImg.empty() && !resolvedPlist.empty()) {
            mgr->addArmatureFileInfo(resolvedImg, resolvedPlist, configPath);
        } else {
            mgr->addArmatureFileInfo(configPath);
        }
        return true;
    }
    return false;
}

int hook_addArmatureFileInfo(lua_State* L) {
    const int argc = lua_gettop(L) - 1;
    if (argc == 1) loadArmatureWithXmlbFallback(nullptr, nullptr, lua_tostring(L, 2));
    else if (argc >= 3) loadArmatureWithXmlbFallback(lua_tostring(L, 2), lua_tostring(L, 3), lua_tostring(L, 4));
    return 0;
}

int hook_addArmatureFileInfoAsync(lua_State* L) {
    const int argc = lua_gettop(L) - 1;
    int funcIdx = 0;
    if (argc == 2) {
        loadArmatureWithXmlbFallback(nullptr, nullptr, lua_tostring(L, 2));
        funcIdx = 3;
    } else if (argc >= 4) {
        loadArmatureWithXmlbFallback(lua_tostring(L, 2), lua_tostring(L, 3), lua_tostring(L, 4));
        funcIdx = 5;
    }
    if (funcIdx > 0 && lua_isfunction(L, funcIdx)) {
        if (const int handler = toluafix_ref_function(L, funcIdx, 0); handler != 0) {
            new DeferredArmatureAsyncCallback(handler);
        }
    }
    return 0;
}

int hook_removeArmatureFileInfo(lua_State* L) {
    if (const char* configPath = lua_tostring(L, 2); configPath && *configPath) {
        auto* mgr = cocostudio::ArmatureDataManager::getInstance();
        const std::string norm = gclient::assets::NormalizeAssetPath(configPath);
        const std::string xmlb = gclient::assets::ReplaceFileExtension(norm, ".xmlb");
        mgr->removeArmatureFileInfo(norm);
        if (xmlb != norm) mgr->removeArmatureFileInfo(xmlb);
    }
    return 0;
}

int hook_ArmatureAnimation_playWithIndex(lua_State* L) {
    auto* anim = lb::getAxObject<cocostudio::ArmatureAnimation>(L, 1, "ccs.ArmatureAnimation");
    if (!anim || !anim->getAnimationData()) return 0;
    const int idx = static_cast<int>(luaL_optinteger(L, 2, 0));
    if (idx < 0 || idx >= anim->getMovementCount()) return 0;
    anim->playWithIndex(idx, static_cast<int>(luaL_optinteger(L, 3, -1)), static_cast<int>(luaL_optinteger(L, 4, -1)));
    return 0;
}

int hook_ArmatureAnimation_play(lua_State* L) {
    auto* anim = lb::getAxObject<cocostudio::ArmatureAnimation>(L, 1, "ccs.ArmatureAnimation");
    if (!anim || !anim->getAnimationData()) return 0;
    const char* name = lua_tostring(L, 2);
    if (!name || !*name || !anim->getAnimationData()->getMovement(name)) return 0;
    anim->play(name, static_cast<int>(luaL_optinteger(L, 3, -1)), static_cast<int>(luaL_optinteger(L, 4, -1)));
    return 0;
}

int hook_ArmatureAnimation_setMovementLoopByName(lua_State* L) {
    auto* anim = lb::getAxObject<cocostudio::ArmatureAnimation>(L, 1, "ccs.ArmatureAnimation");
    const char* movName = lua_tostring(L, 2);
    if (anim && movName && anim->getAnimationData()) {
        if (auto* mov = anim->getAnimationData()->getMovement(movName)) {
            mov->loop = (lua_toboolean(L, 3) != 0);
        }
    }
    return 0;
}

int hook_Armature_create(lua_State* L) {
    const int argc = lua_gettop(L) - 1;
    ax::extension::GClientArmature* arm = nullptr;
    if (argc <= 0) {
        arm = ax::extension::GClientArmature::create();
    } else if (argc == 1) {
        const char* name = lua_tostring(L, 2);
        arm = (name && *name) ? ax::extension::GClientArmature::create(name)
                              : ax::extension::GClientArmature::create();
    } else {
        const char* name = lua_tostring(L, 2);
        arm = ax::extension::GClientArmature::create(
            name ? name : "", lb::getAxObject<cocostudio::Bone>(L, 3, "ccs.Bone"));
    }
    pushAxObj(L, arm, "ccs.Armature");
    return 1;
}

int hook_Director_getCurrentTime(lua_State* L) {
    using namespace std::chrono;
    lua_pushnumber(L, static_cast<lua_Number>(duration<double>(steady_clock::now().time_since_epoch()).count()));
    return 1;
}

int hook_Director_setAnimationInterval(lua_State* L) {
    const float interval = static_cast<float>(
        luaL_optnumber(L, 2, static_cast<lua_Number>(gclient::perf::kDefaultForegroundAnimationInterval)));
    if (auto* app = gclient::AppDelegate::activeInstance()) {
        app->setForegroundAnimationInterval(interval);
    } else if (auto* dir = ax::Director::getInstance()) {
        dir->setAnimationInterval(gclient::perf::sanitizeAnimationInterval(interval));
    }
    return 0;
}

int hook_Director_purgeCachedData(lua_State* L) {
    (void)gclient::bindings::purgeUnusedSpineCache();
    if (auto* cfgMgr = CConfigurationManager::sharedConfigurationManager(false)) {
        cfgMgr->releaseMemory();
    }
    if (auto* audio = CocosDenshion::SimpleAudioEngine::sharedEngine()) {
        (void)audio->pruneUnusedAudioBuffers();
    }
    if (lua_isfunction(L, lua_upvalueindex(1))) {
        return callOriginalMethod(L);
    }
    if (auto* dir = ax::Director::getInstance()) {
        dir->purgeCachedData();
    }
    return 0;
}

template <typename NodeT, lb::FixedName Tag>
int hookCreateSpriteLike(lua_State* L) {
    if (lua_gettop(L) >= 2 && !lua_isnil(L, 2)) {
        if (const char* rawPath = lua_tostring(L, 2); rawPath && *rawPath) {
            ax::Rect r2 = ax::Rect::ZERO, r3 = ax::Rect::ZERO;
            const bool hasR2 = readLuaRectOpt(L, 3, r2);
            const bool hasR3 = readLuaRectOpt(L, 4, r3);
            const std::string resolved = gclient::compat::ResolveConvertedAssetPath(rawPath);
            if (ax::FileUtils::getInstance()->isFileExist(resolved)) {
                if (gclient::perf::isOpaqueJpgPath(resolved)) {
                    if (auto* dir = ax::Director::getInstance()) {
                        (void)gclient::compat::AddImageWithOpaqueJpgRgb565(dir->getTextureCache(), resolved);
                    }
                }
                NodeT* obj = nullptr;
                if constexpr (std::is_same_v<NodeT, ax::ui::Scale9Sprite>) {
                    if (hasR2 && hasR3) obj = NodeT::create(resolved, r2, r3);
                    else if (hasR2)     obj = NodeT::create(resolved, r2);
                    else                obj = NodeT::create(resolved);
                } else {
                    obj = hasR2 ? NodeT::create(resolved, r2) : NodeT::create(resolved);
                }
                if (obj) { pushAxObj(L, obj, Tag.c_str()); return 1; }
            }
            const std::string matchedKey = tryMatchSpriteFrameKey(rawPath, true);
            if (auto* sf = matchedKey.empty() ? nullptr : ax::SpriteFrameCache::getInstance()->getSpriteFrameByName(matchedKey)) {
                NodeT* obj = nullptr;
                if constexpr (std::is_same_v<NodeT, ax::ui::Scale9Sprite>) {
                    obj = hasR2 ? NodeT::createWithSpriteFrame(sf, r2) : NodeT::createWithSpriteFrame(sf);
                } else {
                    obj = NodeT::createWithSpriteFrame(sf);
                }
                if (obj) { pushAxObj(L, obj, Tag.c_str()); return 1; }
            }
            NodeT* fallbackObj = NodeT::create();
            gclient::diagnostics::UiDevToolsServer::tagMissingNodeVisual(fallbackObj, "sprite_tex", rawPath);
            pushAxObj(L, fallbackObj, Tag.c_str());
            return 1;
        }
    }
    pushAxObj(L, NodeT::create(), Tag.c_str());
    return 1;
}

template <typename NodeT, lb::FixedName Tag, bool FallbackToFile>
int hookCreateWithFrameNameLike(lua_State* L) {
    if (const char* name = lua_tostring(L, 2); name && *name) {
        const char* cleanName = (*name == '#') ? (name + 1) : name;
        const std::string matchedKey = tryMatchSpriteFrameKey(cleanName, true);
        if (auto* sf = matchedKey.empty() ? nullptr : ax::SpriteFrameCache::getInstance()->getSpriteFrameByName(matchedKey)) {
            if (auto* obj = NodeT::createWithSpriteFrame(sf)) {
                pushAxObj(L, obj, Tag.c_str());
                return 1;
            }
        }
        if constexpr (FallbackToFile) {
            const std::string resolved = gclient::compat::ResolveConvertedAssetPath(cleanName);
            if (ax::FileUtils::getInstance()->isFileExist(resolved)) {
                if (auto* obj = NodeT::create(resolved)) {
                    pushAxObj(L, obj, Tag.c_str());
                    return 1;
                }
            }
        }
        NodeT* fallbackObj = NodeT::create();
        gclient::diagnostics::UiDevToolsServer::tagMissingNodeVisual(fallbackObj, "sprite_frame", cleanName);
        pushAxObj(L, fallbackObj, Tag.c_str());
        return 1;
    }
    pushAxObj(L, NodeT::create(), Tag.c_str());
    return 1;
}

} // namespace

void UnscheduleAllLuaScriptEntries() {
    std::vector<int> entries;
    {
        std::lock_guard<std::mutex> lock(g_luaScriptEntriesMutex);
        entries.assign(g_activeLuaScriptEntries.begin(), g_activeLuaScriptEntries.end());
        g_activeLuaScriptEntries.clear();
    }
    if (entries.empty()) return;
    if (auto* dir = ax::Director::getInstance()) {
        if (auto* sched = dir->getScheduler()) {
            for (int id : entries) sched->unscheduleScriptEntry(static_cast<unsigned int>(id));
        }
    }
}

void RescheduleLuaHelpersCallbacks() {
    const std::vector<DeferredArmatureAsyncCallback*> snapshot = g_pendingArmatureCallbacks;
    for (auto* cb : snapshot) {
        if (cb) cb->ensureOnScheduler();
    }
}

void ResetLuaHelpersForSoftRestart(bool clearSpineCache) {
    UnscheduleAllLuaScriptEntries();

    const std::vector<DeferredArmatureAsyncCallback*> pendingArmatures = g_pendingArmatureCallbacks;
    g_pendingArmatureCallbacks.clear();
    for (auto* cb : pendingArmatures) {
        if (cb) cb->cancelAndRelease();
    }

    std::vector<int> staleTimerRefs;
    CTimer* oldTimer = nullptr;
    {
        std::lock_guard<std::mutex> lock(g_timerTrackerMutex);
        staleTimerRefs.swap(g_pendingTimerLuaRefs);
        oldTimer = g_sharedTimerInstance;
        g_sharedTimerInstance = new CTimer();
    }
    if (oldTimer) {
        if (auto* dir = ax::Director::getInstance()) {
            if (auto* sched = dir->getScheduler()) sched->unscheduleAllForTarget(oldTimer);
        }
        oldTimer->release();
    }
    for (int ref : staleTimerRefs) releaseEngineScriptHandler(ref);

    std::vector<std::string> handlerNames;
    {
        std::lock_guard<std::mutex> lock(g_luaFuncsNamesMutex);
        handlerNames.assign(g_registeredLuaFuncNames.begin(), g_registeredLuaFuncNames.end());
    }
    if (CLuaFuncs* luaFuncs = CLuaFuncs::sharedLuaFuncs()) {
        for (const std::string& name : handlerNames) luaFuncs->removeHandler(name.c_str());
    }

    if (clearSpineCache) gclient::bindings::clearSpineCache();
}

void RegisterRichTextBindings(lua_State* L) { registerRichTextBindingsInternal(L); }

void InstallNetworkResilienceHook(lua_State* L) {
    gclient::bindings::InstallNetworkResilienceHookImpl(L);
}

void RegisterAssetLoaderHooks(lua_State* L) {
    if (!L) return;

    InstallNetworkResilienceHook(L);

    static constexpr luaL_Reg kFileUtilsHooks[] = {{"isFileExist", hook_FileUtils_isFileExist}};
    static constexpr luaL_Reg kSchedulerHooks[] = {
        {"scheduleScriptFunc", hook_Scheduler_scheduleScriptFunc},
        {"unscheduleScriptEntry", hook_Scheduler_unscheduleScriptEntry},
    };
    static constexpr luaL_Reg kTexCacheHooks[] = {
        {"addImage", hook_TextureCache_addImage},
        {"removeTextureForKey", hook_TextureCache_removeTextureForKey},
        {"removeUnusedTextures", hook_TextureCache_removeUnusedTextures},
    };
    static constexpr luaL_Reg kSpriteFrameHooks[] = {
        {"addSpriteFrames", hook_SpriteFrameCache_addSpriteFrames},
        {"addSpriteFramesWithFile", hook_SpriteFrameCache_addSpriteFrames},
        {"getSpriteFrameByName", hook_SpriteFrameCache_getSpriteFrameByName},
        {"spriteFrameByName", hook_SpriteFrameCache_getSpriteFrameByName},
        {"addSpriteFramesWithBinary", hook_SpriteFrameCache_addSpriteFrames},
        {"removeSpriteFramesFromFile", hook_SpriteFrameCache_removeSpriteFramesFromFile},
    };
    static constexpr luaL_Reg kGuiReaderHooks[] = {
        {"widgetFromJsonFile", hook_GUIReader_widgetFromJsonFile},
        {"widgetFromPbFile", hook_GUIReader_widgetFromJsonFile},
    };
    static constexpr luaL_Reg kSceneReaderHooks[] = {
        {"createNodeWithSceneFile", hook_SceneReader_createNodeWithSceneFile},
    };
    static constexpr luaL_Reg kArmDataHooks[] = {
        {"addArmatureFileInfo", hook_addArmatureFileInfo},
        {"addArmatureFileInfoAsync", hook_addArmatureFileInfoAsync},
        {"removeArmatureFileInfo", hook_removeArmatureFileInfo},
    };
    static constexpr luaL_Reg kArmAnimHooks[] = {
        {"setMovementLoopByName", hook_ArmatureAnimation_setMovementLoopByName},
        {"playWithIndex", hook_ArmatureAnimation_playWithIndex},
        {"playByIndex", hook_ArmatureAnimation_playWithIndex},
        {"play", hook_ArmatureAnimation_play},
    };
    static constexpr luaL_Reg kArmatureHooks[] = {
        {"create", hook_Armature_create},
        {"getParent", hook_Node_getParent},
        {"setLocalZOrder", hook_Node_setLocalZOrder},
        {"setZOrder", hook_Node_setLocalZOrder},
        {"removeFromParent", hook_Node_removeFromParentAndCleanup},
        {"removeFromParentAndCleanup", hook_Node_removeFromParentAndCleanup},
    };
    static constexpr luaL_Reg kHelperHooks[] = {
        {"seekWidgetByName", hook_Helper_seekWidgetByName},
        {"seekWidgetByTag", hook_Helper_seekWidgetByTag},
    };
    static constexpr luaL_Reg kDirectorHooks[] = {
        {"getCurrentTime", hook_Director_getCurrentTime},
        {"setAnimationInterval", hook_Director_setAnimationInterval},
        {"purgeCachedData", hook_Director_purgeCachedData},
    };
    static constexpr luaL_Reg kNodeHooks[]     = {
        {"addChild", hook_Node_addChild},
        {"removeChild", hook_Node_removeChild},
        {"getChildren", hook_Node_getChildren},
        {"getParent", hook_Node_getParent},
        {"setLocalZOrder", hook_Node_setLocalZOrder},
        {"setZOrder", hook_Node_setLocalZOrder},
        {"reorderChild", hook_Node_reorderChild},
        {"removeFromParent", hook_Node_removeFromParentAndCleanup},
        {"removeFromParentAndCleanup", hook_Node_removeFromParentAndCleanup},
        {"getTextHeight", hook_Node_getTextHeight},
        {"setShaderWithVertexShaderByteArray", hook_Node_setShaderWithVertexShaderByteArray},
    };
    static constexpr luaL_Reg kSpriteHooks[] = {
        {"create", hookCreateSpriteLike<ax::Sprite, "ax.Sprite">},
        {"createWithSpriteFrameName", hookCreateWithFrameNameLike<ax::Sprite, "ax.Sprite", true>},
    };
    static constexpr luaL_Reg kScale9Hooks[] = {
        {"create", hookCreateSpriteLike<ax::ui::Scale9Sprite, "axui.Scale9Sprite">},
        {"createWithSpriteFrameName", hookCreateWithFrameNameLike<ax::ui::Scale9Sprite, "axui.Scale9Sprite", false>},
    };
    static constexpr luaL_Reg kLabelHooks[] = {
        {"enableStroke", hookEnableOutline<ax::Label>},
        {"disableStroke", hookDisableOutline<ax::Label>},
        {"getTextHeight", hook_Node_getTextHeight},
    };

    lb::wrapMetatableMethods(L, "ax.FileUtils", kFileUtilsHooks);
    lb::wrapMetatableMethods(L, "ax.Scheduler", kSchedulerHooks);
    lb::wrapMetatableMethods(L, "ax.TextureCache", kTexCacheHooks);
    lb::wrapMetatableMethods(L, "ax.SpriteFrameCache", kSpriteFrameHooks);
    lb::wrapMetatableMethods(L, "ccs.GUIReader", kGuiReaderHooks);
    lb::wrapMetatableMethods(L, "ccs.SceneReader", kSceneReaderHooks);
    lb::wrapMetatableMethods(L, "ccs.ArmatureDataManager", kArmDataHooks);
    lb::wrapMetatableMethods(L, "ccs.ArmatureAnimation", kArmAnimHooks);
    lb::wrapMetatableMethods(L, "ccs.Armature", kArmatureHooks);
    lb::wrapMetatableMethods(L, "axui.Helper", kHelperHooks);
    lb::wrapMetatableMethods(L, "ax.Director", kDirectorHooks);

    static constexpr luaL_Reg kRootShaderHooks[] = {
        {"setShaderWithVertexShaderByteArray", hook_Node_setShaderWithVertexShaderByteArray},
    };
    for (const char* rootMt : {"tolua_commonclass", "ax.Object", "CCObject"}) {
        lb::wrapMetatableMethods(L, rootMt, kRootShaderHooks);
    }
    lb::wrapMetatableMethods(L, "ax.Node", kNodeHooks);
    static constexpr luaL_Reg kNodeChildSafetyHooks[] = {
        {"addChild", hook_Node_addChild},
        {"removeChild", hook_Node_removeChild},
    };
    for (const char* nodeSubMt : {"ax.Layer", "ax.LayerColor", "ax.LayerGradient", "ax.Scene", "TouchGroup"}) {
        lb::wrapMetatableMethods(L, nodeSubMt, kNodeChildSafetyHooks);
    }
    lb::wrapMetatableMethods(L, "ax.Sprite", kSpriteHooks);
    lb::wrapMetatableMethods(L, "axui.Scale9Sprite", kScale9Hooks);
    lb::wrapMetatableMethods(L, "ax.Label", kLabelHooks);

    static constexpr luaL_Reg kLabelWordWrapExistingHooks[] = {
        {"create", hook_Label_createAndWordWrap},
        {"createWithTTF", hook_Label_createAndWordWrap},
        {"createWithSystemFont", hook_Label_createAndWordWrap},
        {"setString", hook_Label_forwardAndWordWrap},
        {"setDimensions", hook_Label_forwardAndWordWrap},
    };
    lb::wrapMetatableMethods(L, "ax.Label", kLabelWordWrapExistingHooks, true);

    static constexpr luaL_Reg kWidgetCommonHooks[] = {
        {"clone", hook_Widget_clone},
        {"ignoreContentAdaptWithSize", hook_Widget_ignoreContentAdaptWithSize},
        {"addChild", hook_Widget_addChild},
        {"removeChild", hook_Widget_removeChild},
        {"removeChildByTag", hook_Widget_removeChildByTag},
        {"removeChildByName", hook_Widget_removeChildByName},
        {"removeAllChildren", hook_Widget_removeAllChildren},
        {"removeAllChildrenWithCleanup", hook_Widget_removeAllChildren},
        {"getChildByName", hook_Widget_getChildByName},
        {"getChildByTag", hook_Widget_getChildByTag},
        {"getChildren", hook_Widget_getChildren},
        {"getChildrenCount", hook_Widget_getChildrenCount},
        {"getParent", hook_Node_getParent},
        {"getWidgetParent", hook_Widget_getWidgetParent},
        {"setLocalZOrder", hook_Node_setLocalZOrder},
        {"setZOrder", hook_Node_setLocalZOrder},
        {"reorderChild", hook_Node_reorderChild},
        {"removeFromParent", hook_Node_removeFromParentAndCleanup},
        {"removeFromParentAndCleanup", hook_Node_removeFromParentAndCleanup},
        {"addNode", hook_Widget_addNode},
        {"removeNode", hook_Widget_removeNode},
        {"removeNodeByTag", hook_Widget_removeNodeByTag},
        {"removeAllNodes", hook_Widget_removeAllNodes},
        {"getNodeByTag", hook_Widget_getNodeByTag},
        {"getNodes", hook_Widget_getNodes},
        {"getTextHeight", hook_Node_getTextHeight},
    };
    for (const char* t : {
             "axui.Widget", "axui.Layout", "axui.Button", "axui.AbstractCheckButton",
             "axui.CheckBox", "axui.RadioButton", "axui.RadioButtonGroup", "axui.ImageView",
             "axui.Text", "axui.TextAtlas", "axui.TextBMFont", "axui.LoadingBar",
             "axui.Slider", "axui.TextField", "axui.ScrollView", "axui.ListView",
             "axui.PageView", "axui.HBox", "axui.VBox", "axui.RelativeBox",
             "axui.EditBox", "axui.TabHeader", "axui.TabControl", "axui.RichText"}) {
        lb::wrapMetatableMethods(L, t, kWidgetCommonHooks);
    }

    static constexpr luaL_Reg kImageViewHooks[] = {
        {"create", hook_ImageView_create},
        {"loadTexture", hook_ImageView_loadTexture},
        {"setFlipX", hook_ImageView_setFlip<false>},
        {"setFlippedX", hook_ImageView_setFlip<false>},
        {"setFlipY", hook_ImageView_setFlip<true>},
        {"setFlippedY", hook_ImageView_setFlip<true>},
        {"isFlipX", hook_ImageView_isFlip<false>},
        {"isFlippedX", hook_ImageView_isFlip<false>},
        {"isFlipY", hook_ImageView_isFlip<true>},
        {"isFlippedY", hook_ImageView_isFlip<true>},
        {"setTextureRect", hook_ImageView_setTextureRect},
    };
    static constexpr luaL_Reg kBatchNodeHooks[] = {{"create", hook_CreatePlainBatchNode}};
    static constexpr luaL_Reg kSpriteBatchNodeHooks[] = {
        {"create", hook_CreatePlainBatchNode},
        {"addChild", hook_SpriteBatchNode_addChild},
        {"removeChild", hook_SpriteBatchNode_removeChild},
    };
    static constexpr luaL_Reg kLoadingBarHooks[] = {{"loadTexture", hook_LoadingBar_loadTexture}};
    static constexpr luaL_Reg kLayoutBgHooks[]   = {{"setBackGroundImage", hook_Layout_setBackGroundImage}};
    static constexpr luaL_Reg kButtonHooks[]     = {
        {"create", hook_Button_create},
        {"loadTextures", hook_Button_loadTextures},
        {"loadTextureNormal", hook_Button_loadTextureNormal},
        {"loadTexturePressed", hook_Button_loadTexturePressed},
        {"loadTextureDisabled", hook_Button_loadTextureDisabled},
        {"enableTitleStroke", hook_Button_enableTitleStroke},
        {"disableTitleStroke", hook_Button_disableTitleStroke},
        {"setTitleOffsetPosition", hook_Button_setTitleOffsetPosition},
        {"setTitleOffsetY", hook_Button_setTitleOffsetY},
    };
    static constexpr luaL_Reg kTextHooks[] = {
        {"create", hook_Text_create},
        {"setString", hook_Text_setStringAndClamp},
        {"setText", hook_Text_setStringAndClamp},
        {"enableStroke", hookEnableOutline<ax::ui::Text>},
        {"disableStroke", hookDisableOutline<ax::ui::Text>},
        {"enableShadow", hook_Text_enableShadow},
    };

    lb::wrapMetatableMethods(L, "axui.ImageView", kImageViewHooks);
    lb::wrapMetatableMethods(L, "ccs.BatchNode", kBatchNodeHooks);
    lb::wrapMetatableMethods(L, "ax.SpriteBatchNode", kSpriteBatchNodeHooks);

    for (const auto& [nsName, clsName] : {std::pair{"ccs", "BatchNode"}, std::pair{"ax", "SpriteBatchNode"}}) {
        lua_getglobal(L, nsName);
        if (lua_istable(L, -1)) {
            lua_getfield(L, -1, clsName);
            if (lua_istable(L, -1)) {
                lua_pushcfunction(L, hook_CreatePlainBatchNode);
                lua_setfield(L, -2, "create");
            }
            lua_pop(L, 1);
        }
        lua_pop(L, 1);
    }

    lb::wrapMetatableMethods(L, "axui.LoadingBar", kLoadingBarHooks);
    for (const char* t : {"axui.Layout", "axui.ScrollView", "axui.ListView", "axui.PageView"}) {
        lb::wrapMetatableMethods(L, t, kLayoutBgHooks);
    }
    lb::wrapMetatableMethods(L, "axui.Button", kButtonHooks);
    lb::wrapMetatableMethods(L, "axui.Text", kTextHooks);

    static constexpr luaL_Reg kTextWordWrapExistingHooks[] = {
        {"setFontName", hook_Text_forwardAndWordWrap},
        {"setFontSize", hook_Text_forwardAndWordWrap},
        {"setTextAreaSize", hook_Text_forwardAndWordWrap},
    };
    lb::wrapMetatableMethods(L, "axui.Text", kTextWordWrapExistingHooks, true);

    static constexpr luaL_Reg kListViewHooks[] = {
        {"refreshView", hook_ListView_refreshView},
        {"doLayout", hook_ListView_refreshView},
        {"jumpToPercentHorizontal", hook_ListView_syncLayoutAndForward},
        {"jumpToPercentVertical", hook_ListView_syncLayoutAndForward},
        {"jumpToPercentBothDirection", hook_ListView_syncLayoutAndForward},
        {"scrollToPercentHorizontal", hook_ListView_syncLayoutAndForward},
        {"scrollToPercentVertical", hook_ListView_syncLayoutAndForward},
        {"scrollToPercentBothDirection", hook_ListView_syncLayoutAndForward},
        {"jumpToLeft", hook_ListView_syncLayoutAndForward},
        {"jumpToRight", hook_ListView_syncLayoutAndForward},
        {"jumpToTop", hook_ListView_syncLayoutAndForward},
        {"jumpToBottom", hook_ListView_syncLayoutAndForward},
        {"getInnerContainer", hook_ListView_syncLayoutAndForward},
        {"getInnerContainerSize", hook_ListView_syncLayoutAndForward},
    };
    lb::wrapMetatableMethods(L, "axui.ListView", kListViewHooks);

    lua_getglobal(L, "tolua");
    if (lua_istable(L, -1)) {
        lua_pushcfunction(L, hook_tolua_cast);
        lua_setfield(L, -2, "cast");
    }
    lua_pop(L, 1);

    registerRichTextBindingsInternal(L);
    lb::wrapMetatableMethods(L, "RichText", kWidgetCommonHooks);
    gclient::bindings::registerSpineBindings(L);
    lb::wrapMetatableMethods(L, "SpineLuaAnimation", kNodeHooks);
}
