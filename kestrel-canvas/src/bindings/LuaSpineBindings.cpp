#include "bindings/LuaSpineBindings.h"
#include "assets/BtDecryptHook.h"
#include "assets/PlistbLoader.h"
#include "assets/SpineJsonCompat.h"
#include "common/LuaBindTemplates.h"
#include "common/KestrelBinaryReader.h"
#include "common/KestrelPerfPolicy.h"
#include "compat/Axmol226Compat.h"
#include "CCLuaEngine.h"
#include "diagnostics/CrashAndTelemetry.h"
#include "spine/SkeletonAnimation.h"
#include "spine/spine.h"
extern "C" {
#include "lua.h"
#include "lauxlib.h"
}
#include "tolua++.h"
#include "lua-bindings/manual/tolua_fix.h"
#include <algorithm>
#include <cmath>
#include <memory>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

namespace {
namespace lb = gclient::lua_bind;
inline void releaseEngineScriptHandler(int& handler) {
    if (handler != 0) {
        if (auto* mgr = ax::ScriptEngineManager::getInstance()) {
            if (auto* eng = mgr->getScriptEngine()) eng->removeScriptHandler(handler);
        }
        handler = 0;
    }
}
template <typename T>
inline void pushAxObj(lua_State* L, T* obj, const char* explicitType) {
    if (!obj) { lua_pushnil(L); return; }
    lb::pushAxObject(L, obj, explicitType);
}

class GClientSpineTextureLoader final : public spine::TextureLoader {
public:
    explicit GClientSpineTextureLoader(std::string atlasFilePath)
        : m_atlasFilePath(std::move(atlasFilePath)) {}

    void load(spine::AtlasPage& page, const spine::String& path) override {
        page.texture = nullptr;
        auto* dir = ax::Director::getInstance();
        auto* texCache = dir ? dir->getTextureCache() : nullptr;
        if (!texCache) return;

        const std::string rawTex = path.buffer() ? path.buffer() : "";
        std::vector<std::string> candidates;
        for (const std::string& base :
             gclient::assets::PlistbLoader::ResolveSpriteSheetCandidates(rawTex, m_atlasFilePath)) {
            for (const std::string& cand : gclient::assets::PlistbLoader::BuildTextureCandidatePaths(base)) {
                gclient::common::appendUniqueString(candidates, cand);
            }
        }

        ax::Texture2D* texture = nullptr;
        if (auto* fu = ax::FileUtils::getInstance()) {
            for (const std::string& cand : candidates) {
                const std::string conv = gclient::compat::ResolveConvertedAssetPath(cand);
                const std::string full = fu->fullPathForFilename(conv);
                if (!full.empty() && fu->isFileExist(full)) {
                    if ((texture = texCache->addImage(full)) != nullptr) break;
                }
            }
        }
        if (!texture) return;

        texture->retain();
        auto mapFilter = [](spine::TextureFilter f) -> ax::backend::SamplerFilter {
            switch (f) {
                case spine::TextureFilter_Nearest:
                case spine::TextureFilter_MipMapNearestNearest:
                case spine::TextureFilter_MipMapLinearNearest:
                    return ax::backend::SamplerFilter::NEAREST;
                default:
                    return ax::backend::SamplerFilter::LINEAR;
            }
        };
        auto mapWrap = [](spine::TextureWrap w) -> ax::backend::SamplerAddressMode {
            return w == spine::TextureWrap_ClampToEdge
                       ? ax::backend::SamplerAddressMode::CLAMP_TO_EDGE
                       : ax::backend::SamplerAddressMode::REPEAT;
        };
        texture->setTexParameters(ax::Texture2D::TexParams(
            mapFilter(page.minFilter), mapFilter(page.magFilter),
            mapWrap(page.uWrap), mapWrap(page.vWrap)));

        page.texture = texture;
        if (texture->getPixelsWide() > 0) page.width = texture->getPixelsWide();
        if (texture->getPixelsHigh() > 0) page.height = texture->getPixelsHigh();
    }

    void unload(void* texture) override {
        if (texture) static_cast<ax::Texture2D*>(texture)->release();
    }

private:
    std::string m_atlasFilePath;
};

struct CachedSpineAsset {
    std::string                                        jsonPath;
    std::string                                        atlasPath;
    float                                              scale         = 1.0f;
    bool                                               loadAttempted = false;
    std::unique_ptr<GClientSpineTextureLoader>         textureLoader;
    std::unique_ptr<spine::Atlas>                      atlas;
    std::unique_ptr<spine::AxmolAtlasAttachmentLoader> attachmentLoader;
    std::unique_ptr<spine::SkeletonData>               skeletonData;

    ~CachedSpineAsset() {
        skeletonData.reset();
        attachmentLoader.reset();
        atlas.reset();
        textureLoader.reset();
    }
};

gclient::perf::UnusedBoundedLruCache<CachedSpineAsset> g_spineCache(
    gclient::perf::kDefaultMaxUnusedSpineEntries);

std::string resolveSpinePath(const char* rawPath, const char* preferredExt) {
    if (!rawPath || !*rawPath) return {};
    const std::string norm = gclient::assets::NormalizeAssetPath(rawPath);
    auto* fu = ax::FileUtils::getInstance();
    if (fu && fu->isFileExist(norm)) return norm;

    const std::string conv = gclient::compat::ResolveConvertedAssetPath(norm);
    if (fu && fu->isFileExist(conv)) return conv;

    if (preferredExt && *preferredExt) {
        const std::string alt = gclient::assets::ReplaceFileExtension(norm, preferredExt);
        if (fu && fu->isFileExist(alt)) return alt;
    }
    if (std::string_view(preferredExt ? preferredExt : "") == ".json") {
        const std::string skelAlt = gclient::assets::ReplaceFileExtension(norm, ".skel");
        if (fu && fu->isFileExist(skelAlt)) return skelAlt;
    }
    return conv;
}

bool ensureSpineAssetLoaded(CachedSpineAsset& entry) {
    if (entry.skeletonData != nullptr) return true;
    if (entry.loadAttempted) return false;
    entry.loadAttempted = true;
    if (entry.jsonPath.empty() || entry.atlasPath.empty()) return false;

    unsigned long atlasSize = 0;
    gclient::assets::DecryptResult atlasDiag;
    std::unique_ptr<unsigned char[]> atlasBuf(
        gclient::assets::LoadAndDecryptFileData(entry.atlasPath, &atlasSize, &atlasDiag));
    if (!atlasBuf || atlasSize == 0) {
        gclient::diagnostics::CrashAndTelemetry::log(
            gclient::diagnostics::LogLevel::Warn, "Spine",
            "Spine atlas missing or unreadable: '%s' (for skeleton '%s')",
            entry.atlasPath.c_str(), entry.jsonPath.c_str());
        return false;
    }

    auto texLoader = std::make_unique<GClientSpineTextureLoader>(entry.atlasPath);
    auto atlas = std::make_unique<spine::Atlas>(
        reinterpret_cast<const char*>(atlasBuf.get()), static_cast<int>(atlasSize), "", texLoader.get(), true);
    atlasBuf.reset();

    auto& pages = atlas->getPages();
    if (pages.size() == 0) {
        gclient::diagnostics::CrashAndTelemetry::log(
            gclient::diagnostics::LogLevel::Warn, "Spine", "Spine atlas parsed 0 pages: '%s'", entry.atlasPath.c_str());
        return false;
    }
    for (size_t i = 0; i < pages.size(); ++i) {
        if (!pages[i] || pages[i]->texture == nullptr) {
            gclient::diagnostics::CrashAndTelemetry::log(
                gclient::diagnostics::LogLevel::Warn, "Spine",
                "Spine atlas page texture missing in '%s' (page '%s')",
                entry.atlasPath.c_str(), (pages[i] && pages[i]->name.buffer()) ? pages[i]->name.buffer() : "");
            return false;
        }
    }

    unsigned long skelSize = 0;
    gclient::assets::DecryptResult skelDiag;
    std::unique_ptr<unsigned char[]> skelBuf(
        gclient::assets::LoadAndDecryptFileData(entry.jsonPath, &skelSize, &skelDiag));
    if (!skelBuf || skelSize == 0) {
        gclient::diagnostics::CrashAndTelemetry::log(
            gclient::diagnostics::LogLevel::Warn, "Spine", "Spine skeleton missing or unreadable: '%s'", entry.jsonPath.c_str());
        return false;
    }

    auto attachmentLoader = std::make_unique<spine::AxmolAtlasAttachmentLoader>(atlas.get());
    const float effScale = entry.scale > 0.0f ? entry.scale : 1.0f;

    const std::string_view rawPayload = gclient::common::stripUtf8Bom(
        std::string_view(reinterpret_cast<const char*>(skelBuf.get()), static_cast<size_t>(skelSize)));
    const std::string_view trimmed = gclient::common::trimAscii(rawPayload);
    const bool looksLikeJson =
        !gclient::common::endsWithAsciiCI(entry.jsonPath, ".skel") &&
        !trimmed.empty() && trimmed.front() == '{';

    spine::SkeletonData* parsedData = nullptr;
    std::string parseError;
    if (looksLikeJson) {
        std::string normalizedJson;
        gclient::assets::SpineJsonCompatReport compatReport;
        if (gclient::assets::NormalizeSpineJsonFor42(rawPayload, normalizedJson, &compatReport)) {
            if (compatReport.versionRewritten) {
                gclient::diagnostics::CrashAndTelemetry::log(
                    gclient::diagnostics::LogLevel::Info, "Spine",
                    "Normalized Spine JSON '%s' from version '%s' to '%s' (bonesInherit=%zu, curves=%zu, legacy=%zu)",
                    entry.jsonPath.c_str(),
                    compatReport.sourceVersion.empty() ? "unspecified" : compatReport.sourceVersion.c_str(),
                    compatReport.targetVersion.c_str(),
                    compatReport.bonesInheritFixed, compatReport.curvesNormalized, compatReport.legacyUpgrades);
            }
            spine::SkeletonJson jsonReader(attachmentLoader.get());
            jsonReader.setScale(effScale);
            parsedData = jsonReader.readSkeletonData(normalizedJson.c_str());
            if (!parsedData && jsonReader.getError().buffer()) parseError = jsonReader.getError().buffer();
        } else {
            parseError = "Invalid or truncated Spine JSON payload";
        }
    } else {
        spine::SkeletonBinary binReader(attachmentLoader.get());
        binReader.setScale(effScale);
        parsedData = binReader.readSkeletonData(skelBuf.get(), static_cast<int>(skelSize));
        if (!parsedData && binReader.getError().buffer()) parseError = binReader.getError().buffer();
    }
    skelBuf.reset();

    if (!parsedData) {
        gclient::diagnostics::CrashAndTelemetry::log(
            gclient::diagnostics::LogLevel::Warn, "Spine",
            "Failed to parse Spine skeleton '%s' (atlas '%s'): %s — using safe placeholder node",
            entry.jsonPath.c_str(), entry.atlasPath.c_str(),
            parseError.empty() ? "incompatible or malformed skeleton data" : parseError.c_str());
        return false;
    }

    entry.textureLoader    = std::move(texLoader);
    entry.atlas            = std::move(atlas);
    entry.attachmentLoader = std::move(attachmentLoader);
    entry.skeletonData.reset(parsedData);
    return true;
}

void invokeSpineTrackHandler(int handler, int trackIndex, int loopCount, bool passLoopCount) {
    if (handler == 0) return;
    auto* eng = ax::LuaEngine::getInstance();
    auto* stack = eng ? eng->getLuaStack() : nullptr;
    if (!stack) return;
    stack->pushInt(trackIndex);
    if (passLoopCount) {
        stack->pushInt(loopCount);
        stack->executeFunctionByHandler(handler, 2);
    } else {
        stack->executeFunctionByHandler(handler, 1);
    }
}

void invokeSpineEventLuaHandler(
    int handler,
    const char* eventName,
    int trackIndex,
    const char* animName,
    int intVal,
    float floatVal,
    const char* strVal)
{
    if (handler == 0) return;
    auto* eng = ax::LuaEngine::getInstance();
    auto* stack = eng ? eng->getLuaStack() : nullptr;
    lua_State* L = stack ? stack->getLuaState() : nullptr;
    if (!stack || !L) return;

    stack->pushInt(trackIndex);
    lua_createtable(L, 0, 5);
    lua_pushstring(L, "event");                    lua_setfield(L, -2, "type");
    lua_pushinteger(L, trackIndex);                lua_setfield(L, -2, "trackIndex");
    lua_pushstring(L, animName ? animName : "");   lua_setfield(L, -2, "animation");
    lua_pushinteger(L, 0);                         lua_setfield(L, -2, "loopCount");
    lua_createtable(L, 0, 4);
    lua_pushstring(L, eventName ? eventName : ""); lua_setfield(L, -2, "name");
    lua_pushinteger(L, intVal);                    lua_setfield(L, -2, "intValue");
    lua_pushnumber(L, floatVal);                   lua_setfield(L, -2, "floatValue");
    lua_pushstring(L, strVal ? strVal : "");       lua_setfield(L, -2, "stringValue");
    lua_setfield(L, -2, "eventData");
    stack->executeFunctionByHandler(handler, 2);
}

class GClientSpineAnimation final : public spine::SkeletonAnimation {
public:
    explicit GClientSpineAnimation(std::shared_ptr<CachedSpineAsset> asset = nullptr)
        : spine::SkeletonAnimation(), m_cachedAsset(std::move(asset)) {
        _ownsSkeletonData = _ownsSkeleton = _ownsAtlas = _twoColorTint = false;
        _ownsAnimationStateData = _updateOnlyIfVisible = _firstDraw = false;
        _atlas = nullptr;
        _attachmentLoader = nullptr;
        _premultipliedAlpha = true;
        _skeleton = nullptr;
        _clipper = nullptr;
        _state = nullptr;
    }

    static GClientSpineAnimation* createPlaceholder() {
        auto* dummy = new GClientSpineAnimation();
        dummy->ax::Node::init();
        dummy->autorelease();
        return dummy;
    }

    static GClientSpineAnimation* createFromCachedAsset(const std::shared_ptr<CachedSpineAsset>& asset) {
        if (asset && ensureSpineAssetLoaded(*asset) && asset->skeletonData != nullptr) {
            auto* ret = new GClientSpineAnimation(asset);
            ret->ax::Node::init();
            ret->initWithData(asset->skeletonData.get(), false);
            if (ret->getSkeleton() != nullptr && ret->getState() != nullptr) {
                ret->bindInternalListeners();
                ret->autorelease();
                return ret;
            }
            delete ret;
        }
        return createPlaceholder();
    }

    static GClientSpineAnimation* createSafe(const std::string& jsonPath, const std::string& atlasPath, float scale) {
        const std::string rJson  = resolveSpinePath(jsonPath.c_str(), ".json");
        const std::string rAtlas = resolveSpinePath(atlasPath.c_str(), ".atlas");
        if (rJson.empty() || rAtlas.empty()) return createPlaceholder();
        const float effScale = scale > 0.0f ? scale : 1.0f;
        const std::string cacheKey = "__file__:" + rJson + "|" + rAtlas + "|" + std::to_string(effScale);
        auto slot = g_spineCache.find(cacheKey);
        if (!slot) {
            slot = std::make_shared<CachedSpineAsset>();
            slot->jsonPath  = rJson;
            slot->atlasPath = rAtlas;
            slot->scale     = effScale;
            g_spineCache.put(cacheKey, slot);
        }
        return createFromCachedAsset(slot);
    }

    ~GClientSpineAnimation() override {
        releaseEngineScriptHandler(m_startHandler);
        releaseEngineScriptHandler(m_endHandler);
        releaseEngineScriptHandler(m_completeHandler);
        releaseEngineScriptHandler(m_eventHandler);
    }

    void update(float deltaTime) override {
        if (!_skeleton || !_state) return;
        this->retain();
        spine::SkeletonAnimation::update(deltaTime);
        this->release();
    }

    void draw(ax::Renderer* renderer, const ax::Mat4& transform, uint32_t transformFlags) override {
        if (!_skeleton || !_state) return;
        spine::SkeletonAnimation::draw(renderer, transform, transformFlags);
    }

    ax::Rect getBoundingBox() const override {
        return _skeleton ? spine::SkeletonAnimation::getBoundingBox() : ax::Rect::ZERO;
    }

    void setStartLuaHandler(int h) { releaseEngineScriptHandler(m_startHandler); m_startHandler = h; }
    void setEndLuaHandler(int h) { releaseEngineScriptHandler(m_endHandler); m_endHandler = h; }
    void setCompleteLuaHandler(int h) { releaseEngineScriptHandler(m_completeHandler); m_completeHandler = h; }
    void setEventLuaHandler(int h) { releaseEngineScriptHandler(m_eventHandler); m_eventHandler = h; }

    void triggerManualEvent(int trackIdx, const char* eventName, int intVal, float floatVal, const char* strVal) {
        const char* animName = "";
        if (getState()) {
            if (spine::TrackEntry* cur = getState()->getCurrent(static_cast<size_t>((std::max)(0, trackIdx)));
                cur && cur->getAnimation()) {
                animName = cur->getAnimation()->getName().buffer();
            }
        }
        invokeSpineEventLuaHandler(m_eventHandler, eventName, trackIdx, animName, intVal, floatVal, strVal);
    }

private:
    void bindInternalListeners() {
        setStartListener([this](spine::TrackEntry* entry) {
            if (entry && m_startHandler != 0) invokeSpineTrackHandler(m_startHandler, entry->getTrackIndex(), 0, false);
        });
        setEndListener([this](spine::TrackEntry* entry) {
            if (entry && m_endHandler != 0) invokeSpineTrackHandler(m_endHandler, entry->getTrackIndex(), 0, false);
        });
        setCompleteListener([this](spine::TrackEntry* entry) {
            if (!entry || m_completeHandler == 0) return;
            const int loops = static_cast<int>(std::floor(entry->getTrackTime() /
                (std::max)(0.0001f, entry->getAnimation() ? entry->getAnimation()->getDuration() : 1.0f))) + 1;
            invokeSpineTrackHandler(m_completeHandler, entry->getTrackIndex(), loops, true);
        });
        setEventListener([this](spine::TrackEntry* entry, spine::Event* event) {
            if (!entry || !event || m_eventHandler == 0) return;
            const char* evName = event->getData().getName().buffer();
            const char* anName = entry->getAnimation() ? entry->getAnimation()->getName().buffer() : "";
            const char* sVal   = event->getStringValue().buffer();
            invokeSpineEventLuaHandler(
                m_eventHandler, evName ? evName : "", entry->getTrackIndex(),
                anName ? anName : "", event->getIntValue(), event->getFloatValue(), sVal ? sVal : "");
        });
    }

    std::shared_ptr<CachedSpineAsset> m_cachedAsset;
    int m_startHandler    = 0;
    int m_endHandler      = 0;
    int m_completeHandler = 0;
    int m_eventHandler    = 0;
};

int pushSpineTrackTable(lua_State* L, const char* animName, int track, bool loop) {
    lua_createtable(L, 0, 3);
    lua_pushstring(L, animName ? animName : ""); lua_setfield(L, -2, "animationName");
    lua_pushinteger(L, track);                   lua_setfield(L, -2, "trackIndex");
    lua_pushboolean(L, loop ? 1 : 0);            lua_setfield(L, -2, "loop");
    return 1;
}

int lua_Spine_hasSkeletonData(lua_State* L) {
    const char* modelId = lua_tostring(L, 2);
    lua_pushboolean(L, (modelId && *modelId && g_spineCache.contains(modelId)) ? 1 : 0);
    return 1;
}

int lua_Spine_setSkeletonDataToCache(lua_State* L) {
    const char* modelId   = lua_tostring(L, 2);
    const char* jsonPath  = lua_tostring(L, 3);
    const char* atlasPath = lua_tostring(L, 4);
    const float scale     = lua_isnumber(L, 5) ? static_cast<float>(lua_tonumber(L, 5)) : 1.0f;
    if (modelId && *modelId && jsonPath && atlasPath) {
        auto asset       = std::make_shared<CachedSpineAsset>();
        asset->jsonPath  = resolveSpinePath(jsonPath, ".json");
        asset->atlasPath = resolveSpinePath(atlasPath, ".atlas");
        asset->scale     = scale > 0.0f ? scale : 1.0f;
        if (ensureSpineAssetLoaded(*asset)) g_spineCache.put(modelId, std::move(asset));
    }
    return 0;
}

int lua_Spine_createFromCache(lua_State* L) {
    const char* modelId = lua_tostring(L, 2);
    auto slot = (modelId && *modelId) ? g_spineCache.find(modelId) : std::shared_ptr<CachedSpineAsset>{};
    auto* anim = slot
        ? GClientSpineAnimation::createFromCachedAsset(slot)
        : GClientSpineAnimation::createPlaceholder();
    pushAxObj(L, anim, "SpineLuaAnimation");
    return 1;
}

int lua_Spine_createWithFile(lua_State* L) {
    const char* jsonPath  = lua_tostring(L, 2);
    const char* atlasPath = lua_tostring(L, 3);
    const float scale     = lua_isnumber(L, 4) ? static_cast<float>(lua_tonumber(L, 4)) : 1.0f;
    pushAxObj(L, GClientSpineAnimation::createSafe(
        jsonPath ? jsonPath : "", atlasPath ? atlasPath : "", scale), "SpineLuaAnimation");
    return 1;
}

int lua_Spine_removeSkeletonData(lua_State* L) {
    if (const char* modelId = lua_tostring(L, 2)) g_spineCache.erase(modelId);
    return 0;
}

int lua_Spine_removeAllSkeletonData(lua_State* ) {
    (void)g_spineCache.purgeUnused();
    return 0;
}

int lua_Spine_getAnimationCount(lua_State* L) {
    auto* self = lb::getAxObject<spine::SkeletonAnimation>(L, 1);
    const int count = (self && self->getSkeleton() && self->getSkeleton()->getData())
        ? static_cast<int>(self->getSkeleton()->getData()->getAnimations().size()) : 0;
    lua_pushinteger(L, count);
    return 1;
}

int lua_Spine_getAnimationName(lua_State* L) {
    auto* self = lb::getAxObject<spine::SkeletonAnimation>(L, 1);
    const int idx = static_cast<int>(lua_tointeger(L, 2));
    if (self && self->getSkeleton() && self->getSkeleton()->getData()) {
        auto& anims = self->getSkeleton()->getData()->getAnimations();
        if (idx >= 0 && static_cast<size_t>(idx) < anims.size() && anims[static_cast<size_t>(idx)]) {
            const char* n = anims[static_cast<size_t>(idx)]->getName().buffer();
            lua_pushstring(L, n ? n : "");
            return 1;
        }
    }
    lua_pushstring(L, "");
    return 1;
}

template <bool IsAdd>
int luaSpineSetOrAddAnimation(lua_State* L) {
    auto* self = lb::getAxObject<spine::SkeletonAnimation>(L, 1);
    const int track = (std::max)(0, static_cast<int>(lua_tointeger(L, 2)));
    const char* name = lua_tostring(L, 3);
    const bool loop = lua_toboolean(L, 4) != 0;
    if (self && name && self->getSkeleton() && self->getSkeleton()->getData() &&
        self->getSkeleton()->getData()->findAnimation(spine::String(name))) {
        if constexpr (IsAdd) {
            self->addAnimation(track, name, loop, lua_isnumber(L, 5) ? static_cast<float>(lua_tonumber(L, 5)) : 0.0f);
        } else {
            self->setAnimation(track, name, loop);
        }
        return pushSpineTrackTable(L, name, track, loop);
    }
    lua_pushnil(L);
    return 1;
}

int lua_Spine_setMix(lua_State* L) {
    auto* self = lb::getAxObject<spine::SkeletonAnimation>(L, 1);
    const char* from = lua_tostring(L, 2);
    const char* to   = lua_tostring(L, 3);
    if (self && self->getSkeleton() && self->getState() && from && to) {
        self->setMix(from, to, static_cast<float>(lua_tonumber(L, 4)));
    }
    return 0;
}

int lua_Spine_clearTrack(lua_State* L) {
    auto* self = lb::getAxObject<spine::SkeletonAnimation>(L, 1);
    const int track = lua_isnumber(L, 2) ? (std::max)(0, static_cast<int>(lua_tointeger(L, 2))) : 0;
    if (self && self->getSkeleton() && self->getState()) self->clearTrack(track);
    return 0;
}

template <auto Fn>
int luaSpineSkelVoid(lua_State* L) {
    auto* self = lb::getAxObject<spine::SkeletonAnimation>(L, 1);
    if (self && self->getSkeleton() && self->getState()) (self->*Fn)();
    return 0;
}

int lua_Spine_updateWorldTransform(lua_State* L) {
    auto* self = lb::getAxObject<spine::SkeletonAnimation>(L, 1);
    if (self && self->getSkeleton()) self->updateWorldTransform(spine::Physics_Update);
    return 0;
}

int lua_Spine_getCurrent(lua_State* L) {
    auto* self = lb::getAxObject<spine::SkeletonAnimation>(L, 1);
    const int track = lua_isnumber(L, 2) ? (std::max)(0, static_cast<int>(lua_tointeger(L, 2))) : 0;
    if (self && self->getState()) {
        if (spine::TrackEntry* cur = self->getState()->getCurrent(static_cast<size_t>(track));
            cur && cur->getAnimation()) {
            return pushSpineTrackTable(L, cur->getAnimation()->getName().buffer(), track, cur->getLoop());
        }
    }
    lua_pushnil(L);
    return 1;
}

int lua_Spine_setSkin(lua_State* L) {
    auto* self = lb::getAxObject<spine::SkeletonAnimation>(L, 1);
    const char* skin = lua_tostring(L, 2);
    bool ok = false;
    if (self && self->getSkeleton() && self->getSkeleton()->getData()) {
        if (!skin || !*skin) {
            self->setSkin(static_cast<const char*>(nullptr));
            self->getSkeleton()->setSlotsToSetupPose();
            ok = true;
        } else if (self->getSkeleton()->getData()->findSkin(spine::String(skin)) != nullptr) {
            self->setSkin(skin);
            self->getSkeleton()->setSlotsToSetupPose();
            ok = true;
        }
    }
    lua_pushboolean(L, ok ? 1 : 0);
    return 1;
}

int lua_Spine_findBone(lua_State* L) {
    auto* self = lb::getAxObject<spine::SkeletonAnimation>(L, 1);
    const char* boneName = lua_tostring(L, 2);
    if (self && self->getSkeleton() && boneName && *boneName) {
        if (spine::Bone* b = self->findBone(boneName)) {
            lua_createtable(L, 0, 7);
            auto setNum = [&](const char* k, float v) { lua_pushnumber(L, v); lua_setfield(L, -2, k); };
            setNum("x", b->getX());
            setNum("y", b->getY());
            setNum("worldX", b->getWorldX());
            setNum("worldY", b->getWorldY());
            setNum("rotation", b->getRotation());
            setNum("scaleX", b->getScaleX());
            setNum("scaleY", b->getScaleY());
            return 1;
        }
    }
    lua_pushnil(L);
    return 1;
}

int lua_Spine_setAttachment(lua_State* L) {
    auto* self = lb::getAxObject<spine::SkeletonAnimation>(L, 1);
    const char* slot = lua_tostring(L, 2);
    const char* att  = lua_isstring(L, 3) ? lua_tostring(L, 3) : "";
    lua_pushboolean(L, (self && self->getSkeleton() && slot && self->setAttachment(slot, att ? att : "")) ? 1 : 0);
    return 1;
}

int lua_Spine_boundingBox(lua_State* L) {
    auto* self = lb::getAxObject<spine::SkeletonAnimation>(L, 1);
    const ax::Rect box = (self && self->getSkeleton()) ? self->getBoundingBox() : ax::Rect::ZERO;
    lua_getglobal(L, "CCRect");
    if (lua_isfunction(L, -1)) {
        lua_pushnumber(L, box.origin.x);
        lua_pushnumber(L, box.origin.y);
        lua_pushnumber(L, box.size.width);
        lua_pushnumber(L, box.size.height);
        if (lua_pcall(L, 4, 1, 0) == 0 && lua_istable(L, -1)) return 1;
    }
    lua_pop(L, 1);
    lua_createtable(L, 0, 6);
    lua_pushnumber(L, box.origin.x);    lua_setfield(L, -2, "x");
    lua_pushnumber(L, box.origin.y);    lua_setfield(L, -2, "y");
    lua_pushnumber(L, box.size.width);  lua_setfield(L, -2, "width");
    lua_pushnumber(L, box.size.height); lua_setfield(L, -2, "height");
    lua_createtable(L, 0, 2);
    lua_pushnumber(L, box.origin.x);    lua_setfield(L, -2, "x");
    lua_pushnumber(L, box.origin.y);    lua_setfield(L, -2, "y");
    lua_setfield(L, -2, "origin");
    lua_createtable(L, 0, 2);
    lua_pushnumber(L, box.size.width);  lua_setfield(L, -2, "width");
    lua_pushnumber(L, box.size.height); lua_setfield(L, -2, "height");
    lua_setfield(L, -2, "size");
    return 1;
}

int lua_Spine_update(lua_State* L) {
    auto* self = lb::getAxObject<spine::SkeletonAnimation>(L, 1);
    if (self && self->getSkeleton() && self->getState()) {
        self->update(static_cast<float>(lua_tonumber(L, 2)));
    }
    return 0;
}

int lua_Spine_triggerEvent(lua_State* L) {
    if (auto* self = lb::getAxObject<GClientSpineAnimation>(L, 1)) {
        const char* ev = lua_tostring(L, 3);
        const char* sVal = lua_tostring(L, 6);
        if (ev && *ev) {
            self->triggerManualEvent(
                static_cast<int>(lua_tointeger(L, 2)), ev,
                static_cast<int>(lua_tointeger(L, 4)),
                static_cast<float>(lua_tonumber(L, 5)),
                sVal ? sVal : "");
        }
    }
    return 0;
}

template <void (GClientSpineAnimation::*SetFn)(int)>
int luaSpineSetListener(lua_State* L) {
    if (auto* self = lb::getAxObject<GClientSpineAnimation>(L, 1)) {
        const int fnIdx = lua_isfunction(L, 3) ? 3 : (lua_isfunction(L, 2) ? 2 : 0);
        (self->*SetFn)(fnIdx > 0 ? toluafix_ref_function(L, fnIdx, 0) : 0);
    }
    return 0;
}

void registerSpineBindingsImpl(lua_State* L) {
    tolua_open(L);
    tolua_module(L, nullptr, 0);
    tolua_beginmodule(L, nullptr);

    static constexpr luaL_Reg kSpineFuncs[] = {
        {"hasSkeletonData", lua_Spine_hasSkeletonData},
        {"setSkeletonDataToCache", lua_Spine_setSkeletonDataToCache},
        {"createFromCache", lua_Spine_createFromCache},
        {"createWithFile", lua_Spine_createWithFile},
        {"removeSkeletonData", lua_Spine_removeSkeletonData},
        {"removeAllSkeletonData", lua_Spine_removeAllSkeletonData},
        {"getAnimationCount", lua_Spine_getAnimationCount},
        {"getAnimationName", lua_Spine_getAnimationName},
        {"setAnimation", luaSpineSetOrAddAnimation<false>},
        {"addAnimation", luaSpineSetOrAddAnimation<true>},
        {"setMix", lua_Spine_setMix},
        {"clearTrack", lua_Spine_clearTrack},
        {"clearTracks", luaSpineSkelVoid<&spine::SkeletonAnimation::clearTracks>},
        {"setToSetupPose", luaSpineSkelVoid<&spine::SkeletonAnimation::setToSetupPose>},
        {"setBonesToSetupPose", luaSpineSkelVoid<&spine::SkeletonAnimation::setBonesToSetupPose>},
        {"setSlotsToSetupPose", luaSpineSkelVoid<&spine::SkeletonAnimation::setSlotsToSetupPose>},
        {"updateWorldTransform", lua_Spine_updateWorldTransform},
        {"setTimeScale", lb::bindAxMethod<&spine::SkeletonAnimation::setTimeScale>},
        {"getCurrent", lua_Spine_getCurrent},
        {"pause", lb::bindAxMethod<&spine::SkeletonAnimation::pause>},
        {"resume", lb::bindAxMethod<&spine::SkeletonAnimation::resume>},
        {"setSkin", lua_Spine_setSkin},
        {"findBone", lua_Spine_findBone},
        {"setAttachment", lua_Spine_setAttachment},
        {"boundingBox", lua_Spine_boundingBox},
        {"getBoundingBox", lua_Spine_boundingBox},
        {"update", lua_Spine_update},
        {"triggerEvent", lua_Spine_triggerEvent},
        {"setLuaStartListener", luaSpineSetListener<&GClientSpineAnimation::setStartLuaHandler>},
        {"setLuaEndListener", luaSpineSetListener<&GClientSpineAnimation::setEndLuaHandler>},
        {"setLuaCompleteListener", luaSpineSetListener<&GClientSpineAnimation::setCompleteLuaHandler>},
        {"setLuaEventListener", luaSpineSetListener<&GClientSpineAnimation::setEventLuaHandler>},
        {"setStartListener", luaSpineSetListener<&GClientSpineAnimation::setStartLuaHandler>},
        {"setEndListener", luaSpineSetListener<&GClientSpineAnimation::setEndLuaHandler>},
        {"setCompleteListener", luaSpineSetListener<&GClientSpineAnimation::setCompleteLuaHandler>},
        {"setEventListener", luaSpineSetListener<&GClientSpineAnimation::setEventLuaHandler>},
    };
    lb::registerToluaClass(L, "SpineLuaAnimation", "ax.Node", kSpineFuncs);
    tolua_endmodule(L);

    lua_newtable(L);
    lua_getglobal(L, "SpineLuaAnimation");
    lua_pushvalue(L, -1);
    lua_setfield(L, -3, "SpineLuaAnimation");
    lua_setfield(L, -2, "SkeletonAnimation");
    lua_setglobal(L, "spine");
}

} 

namespace gclient::bindings {

void registerSpineBindings(lua_State* L) { registerSpineBindingsImpl(L); }
std::size_t purgeUnusedSpineCache() { return g_spineCache.purgeUnused(); }
void clearSpineCache() { g_spineCache.clearAll(); }

}
