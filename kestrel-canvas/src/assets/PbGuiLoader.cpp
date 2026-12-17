#include "PbGuiLoader.h"

#include "BtDecryptHook.h"
#include "PlistbLoader.h"
#include "XmlbArmatureLoader.h"
#include "common/KestrelBinaryReader.h"
#include "common/KestrelCrypto.h"
#include "common/KestrelUtf8.h"
#if !defined(GCLIENT_STANDALONE_BUILD) || defined(GCLIENT_CODEC_WITH_PROTOBUF)
#include "CSGUI.pb.h"
#include "CSScene.pb.h"
#define GCLIENT_PBGUI_HAS_PROTOBUF 1
#endif

#include <algorithm>
#include <cmath>
#include <cstdarg>
#include <cstdio>
#include <cstring>
#include <limits>
#include <list>
#include <memory>
#include <mutex>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
#include "compat/Axmol226Compat.h"
#include "cocos-ext.h"
#endif

#if !defined(GCLIENT_STANDALONE_BUILD)
#include "diagnostics/CrashAndTelemetry.h"
#include "diagnostics/UiDevToolsServer.h"
#endif

#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
#include "PbGuiLoaderInternal.h"
#endif

namespace gclient::assets {

#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
using namespace gclient::assets::pb_detail;
namespace {

using gclient::common::appendUniqueString;
using gclient::common::containsAnySubstring;
using gclient::common::endsWithAsciiCI;
using gclient::common::looksLikePlaintextXml;
using gclient::common::readLE;
using gclient::common::stripUtf8Bom;
using gclient::common::toLowerAscii;
using gclient::common::trimAscii;

struct ActionManagerExAccessor : public cocostudio::ActionManagerEx {
    static std::unordered_map<std::string, ax::Vector<cocostudio::ActionObject*>>*
    GetActionMap(cocostudio::ActionManagerEx* mgr) {
        return mgr ? &(mgr->*(&ActionManagerExAccessor::_actionDic)) : nullptr;
    }
};

struct TrackedActionNodeEntry {
    cocostudio::ActionObject* actionObj    = nullptr;
    cocostudio::ActionNode*   actionNode   = nullptr;
    ax::ui::Widget*           targetWidget = nullptr;
};

struct WidgetActionGroup {
    CSAnimation                         pbAnimation;
    std::string                         sourceFileName;
    std::vector<std::string>            registeredKeys;
    std::vector<TrackedActionNodeEntry> entries;

    ~WidgetActionGroup() {
        for (auto& e : entries) {
            if (e.actionObj) {
                if (e.actionObj->isPlaying()) e.actionObj->stop();
                e.actionObj->release();
                e.actionObj = nullptr;
            }
            if (e.actionNode) {
                e.actionNode->setObject(nullptr);
                e.actionNode->release();
                e.actionNode = nullptr;
            }
        }
    }

    void stopPlayingForWidget(ax::ui::Widget* widget, bool allIfRoot) {
        for (auto& e : entries) {
            if ((allIfRoot || e.targetWidget == widget) && e.actionObj && e.actionObj->isPlaying()) {
                e.actionObj->stop();
            }
        }
    }

    void detachDestroyedWidget(ax::ui::Widget* widget) {
        if (!widget) return;
        for (auto& e : entries) {
            if (e.targetWidget == widget) {
                if (e.actionObj && e.actionObj->isPlaying()) e.actionObj->stop();
                if (e.actionNode && e.actionNode->getObject() == widget) e.actionNode->setObject(nullptr);
                e.targetWidget = nullptr;
            }
        }
    }

    void detachAllAndEvictFromActionManager() {
        for (auto& e : entries) {
            if (e.actionObj && e.actionObj->isPlaying()) e.actionObj->stop();
            if (e.actionNode) e.actionNode->setObject(nullptr);
            e.targetWidget = nullptr;
        }
        if (registeredKeys.empty()) return;
        if (auto* actionMap = ActionManagerExAccessor::GetActionMap(cocostudio::ActionManagerEx::getInstance())) {
            for (const std::string& key : registeredKeys) actionMap->erase(key);
        }
        registeredKeys.clear();
    }
};

class WidgetActionGuardComponent final : public ax::Component {
public:
    WidgetActionGuardComponent(ax::ui::Widget* ownerWidget, bool isRootGuard, const char* compName)
        : m_ownerWidget(ownerWidget), m_isRootGuard(isRootGuard) {
        init();
        setName(compName);
    }

    ~WidgetActionGuardComponent() override {
        for (const auto& group : m_groups) {
            if (!group) continue;
            if (m_isRootGuard) group->detachAllAndEvictFromActionManager();
            else group->detachDestroyedWidget(m_ownerWidget);
        }
    }

    void onExit() override {
        ax::Component::onExit();
        for (const auto& group : m_groups) {
            if (group) group->stopPlayingForWidget(m_ownerWidget, m_isRootGuard);
        }
    }

    void addGroup(const std::shared_ptr<WidgetActionGroup>& group) {
        if (group && std::find(m_groups.begin(), m_groups.end(), group) == m_groups.end()) {
            m_groups.push_back(group);
        }
    }

    const std::vector<std::shared_ptr<WidgetActionGroup>>& groups() const noexcept { return m_groups; }

private:
    ax::ui::Widget*                                 m_ownerWidget = nullptr;
    bool                                            m_isRootGuard = false;
    std::vector<std::shared_ptr<WidgetActionGroup>> m_groups;
};

void AttachActionGuardToWidget(ax::ui::Widget* widget, bool isRootGuard, const std::shared_ptr<WidgetActionGroup>& group) {
    if (!widget || !group) return;
    const char* compName = isRootGuard ? "__gclient_action_root_guard__" : "__gclient_action_target_guard__";
    if (auto* existing = dynamic_cast<WidgetActionGuardComponent*>(widget->getComponent(compName))) {
        existing->addGroup(group);
        return;
    }
    auto* guard = new WidgetActionGuardComponent(widget, isRootGuard, compName);
    guard->addGroup(group);
    if (widget->addComponent(guard)) guard->release();
    else delete guard;
}

ax::ui::Widget* SeekActionWidgetByActionTag(ax::ui::Widget* root, int actionTag) {
    if (!root) return nullptr;
    if (root->getActionTag() == actionTag) return root;
    for (ax::Node* child : root->getChildren()) {
        if (auto* childWidget = dynamic_cast<ax::ui::Widget*>(child)) {
            if (ax::ui::Widget* found = SeekActionWidgetByActionTag(childWidget, actionTag)) return found;
        }
    }
    return nullptr;
}

std::vector<std::string> BuildActionDictionaryKeys(const std::string& sourceFileName) {
    std::vector<std::string> keys;
    const std::string normPath = NormalizeAssetPath(sourceFileName);
    if (normPath.empty()) return keys;
    const size_t slashPos = normPath.find_last_of('/');
    const std::string baseName = (slashPos == std::string::npos) ? normPath : normPath.substr(slashPos + 1);
    for (const std::string& scope : {baseName, normPath}) {
        if (scope.empty()) continue;
        appendUniqueString(keys, scope);
        appendUniqueString(keys, ReplaceFileExtension(scope, ".json"));
        appendUniqueString(keys, ReplaceFileExtension(scope, ".pb"));
    }
    return keys;
}

template <typename FrameT, typename InitFn>
void EmitActionFrame(cocostudio::ActionNode* actionNode, int frameId, int& ioSlot, InitFn&& init) {
    auto* frame = new FrameT();
    frame->setFrameIndex(frameId);
    init(frame);
    actionNode->insertFrame(ioSlot++, frame);
    frame->release();
}

void RegisterGuiAnimations(const CSAnimation& anim, const std::string& sourceFileName, ax::ui::Widget* rootWidget) {
    if (!rootWidget || anim.actionlist_size() == 0) return;
    auto* actionMap = ActionManagerExAccessor::GetActionMap(cocostudio::ActionManagerEx::getInstance());
    if (!actionMap) return;

    ax::Vector<cocostudio::ActionObject*> actionVec;
    auto group = std::make_shared<WidgetActionGroup>();
    group->pbAnimation    = anim;
    group->sourceFileName = sourceFileName;
    std::vector<ax::ui::Widget*> boundTargets;

    for (int i = 0; i < anim.actionlist_size(); ++i) {
        const CSAction& pbAction = anim.actionlist(i);
        const float unitTime = (pbAction.has_unittime() && pbAction.unittime() > 0.0f) ? pbAction.unittime() : (1.0f / 60.0f);
        auto* actionObj = new cocostudio::ActionObject();
        actionObj->setName(pbAction.name().c_str());
        actionObj->setLoop(pbAction.loop());
        actionObj->setUnitTime(unitTime);

        for (int n = 0; n < pbAction.actionnodelist_size(); ++n) {
            const CSActionNode& pbNode     = pbAction.actionnodelist(n);
            auto*               actionNode = new cocostudio::ActionNode();
            actionNode->setActionTag(pbNode.actiontag());
            actionNode->setUnitTime(unitTime);

            ax::ui::Widget* targetWidget = SeekActionWidgetByActionTag(rootWidget, pbNode.actiontag());
            if (targetWidget) {
                actionNode->setObject(targetWidget);
                boundTargets.push_back(targetWidget);
            }

            actionObj->retain();
            actionNode->retain();
            group->entries.push_back({actionObj, actionNode, targetWidget});

            int moveSlot = 0, scaleSlot = 0, rotSlot = 0, fadeSlot = 0, tintSlot = 0;
            for (int f = 0; f < pbNode.actionframelist_size(); ++f) {
                const CSActionFrame& pbFrame = pbNode.actionframelist(f);
                const int            frameId = pbFrame.frameid();

                if (pbFrame.has_positionx() || pbFrame.has_positiony()) {
                    ax::Vec2 parentMoveOffset = ax::Vec2::ZERO;
                    if (targetWidget) {
                        if (auto* parentW = dynamic_cast<ax::ui::Widget*>(targetWidget->getParent());
                            parentW && dynamic_cast<ax::ui::Layout*>(parentW) == nullptr) {
                            parentMoveOffset = parentW->getAnchorPointInPoints();
                        }
                    }
                    EmitActionFrame<cocostudio::ActionMoveFrame>(actionNode, frameId, moveSlot, [&](auto* fr) {
                        fr->setPosition(ax::Vec2(
                            (pbFrame.has_positionx() ? pbFrame.positionx() : 0.0f) + parentMoveOffset.x,
                            (pbFrame.has_positiony() ? pbFrame.positiony() : 0.0f) + parentMoveOffset.y));
                    });
                }
                if (pbFrame.has_scalex() || pbFrame.has_scaley()) {
                    EmitActionFrame<cocostudio::ActionScaleFrame>(actionNode, frameId, scaleSlot, [&](auto* fr) {
                        fr->setScaleX(pbFrame.has_scalex() ? pbFrame.scalex() : 1.0f);
                        fr->setScaleY(pbFrame.has_scaley() ? pbFrame.scaley() : 1.0f);
                    });
                }
                if (pbFrame.has_rotation()) {
                    EmitActionFrame<cocostudio::ActionRotationFrame>(actionNode, frameId, rotSlot, [&](auto* fr) {
                        fr->setRotation(pbFrame.rotation());
                    });
                }
                if (pbFrame.has_opacity()) {
                    EmitActionFrame<cocostudio::ActionFadeFrame>(actionNode, frameId, fadeSlot, [&](auto* fr) {
                        fr->setOpacity(pbFrame.opacity());
                    });
                }
                if (pbFrame.has_colorr() || pbFrame.has_colorg() || pbFrame.has_colorb()) {
                    EmitActionFrame<cocostudio::ActionTintFrame>(actionNode, frameId, tintSlot, [&](auto* fr) {
                        fr->setColor(MakeOptColor3B(pbFrame.has_colorr(), pbFrame.colorr(),
                                                    pbFrame.has_colorg(), pbFrame.colorg(),
                                                    pbFrame.has_colorb(), pbFrame.colorb()));
                    });
                }
            }
            actionObj->addActionNode(actionNode);
            actionNode->release();
        }
        actionVec.pushBack(actionObj);
        actionObj->release();
    }

    const std::vector<std::string> keys = BuildActionDictionaryKeys(sourceFileName);
    group->registeredKeys = keys;

    AttachActionGuardToWidget(rootWidget, true, group);
    for (ax::ui::Widget* targetWidget : boundTargets) AttachActionGuardToWidget(targetWidget, false, group);

    for (const std::string& key : keys) {
        if (auto it = actionMap->find(key); it != actionMap->end()) {
            for (auto* prevObj : it->second) {
                if (prevObj && prevObj->isPlaying()) prevObj->stop();
            }
        }
        (*actionMap)[key] = actionVec;
    }
}

constexpr size_t kMaxParsedPbCacheEntries = 256u;

struct ParsedPbCacheState {
    using LruList = std::list<std::pair<std::string, std::shared_ptr<const CSGUIRoot>>>;

    std::mutex                                         mutex;
    uint64_t                                           epoch = 0;
    LruList                                            lru;
    std::unordered_map<std::string, LruList::iterator> index;
};

ParsedPbCacheState& GetParsedPbCache() {
    static ParsedPbCacheState s_cache;
    return s_cache;
}

std::shared_ptr<const CSGUIRoot> LookupParsedPbCache(const std::string& key, uint64_t curEpoch) {
    ParsedPbCacheState& cache = GetParsedPbCache();
    std::lock_guard<std::mutex> lock(cache.mutex);
    if (cache.epoch != curEpoch) {
        cache.index.clear();
        cache.lru.clear();
        cache.epoch = curEpoch;
        return {};
    }
    auto it = cache.index.find(key);
    if (it == cache.index.end()) return {};
    cache.lru.splice(cache.lru.begin(), cache.lru, it->second);
    return it->second->second;
}

void StoreParsedPbCache(const std::string& key, uint64_t curEpoch, std::shared_ptr<const CSGUIRoot> root) {
    if (!root || key.empty()) return;
    ParsedPbCacheState& cache = GetParsedPbCache();
    std::lock_guard<std::mutex> lock(cache.mutex);
    if (cache.epoch != curEpoch) {
        cache.index.clear();
        cache.lru.clear();
        cache.epoch = curEpoch;
    }
    if (auto it = cache.index.find(key); it != cache.index.end()) {
        it->second->second = std::move(root);
        cache.lru.splice(cache.lru.begin(), cache.lru, it->second);
        return;
    }
    while (cache.lru.size() >= kMaxParsedPbCacheEntries) {
        cache.index.erase(cache.lru.back().first);
        cache.lru.pop_back();
    }
    cache.lru.emplace_front(key, std::move(root));
    cache.index.emplace(key, cache.lru.begin());
}

bool ValidateSceneParticlePlist(const std::string& rawPlistPath, const std::string& baseDir, std::string* outResolvedPlist) {
    for (const std::string& cand : BuildRelativeCandidatePaths(rawPlistPath, baseDir)) {
        std::string xmlContent;
        if (!VerifyValidXmlPlistOnDisk(cand, &xmlContent)) continue;

        const std::string embeddedData = ExtractXmlKeyStringValue(xmlContent, "textureImageData");
        const std::string texFile      = ExtractXmlKeyStringValue(xmlContent, "textureFileName");
        if (embeddedData.empty() && !texFile.empty()) {
            const std::string plistDir = ExtractDirectoryPrefix(cand);
            if (!ProbeAndLoadTextureAcrossRoots(texFile, plistDir) &&
                !DoesAssetOrTextureVariantExist(JoinBaseAndRelativePath(plistDir, texFile)) &&
                !DoesAssetOrTextureVariantExist(NormalizeAssetPath(texFile))) {
                LogGuiWarnFmt("Skipping CCParticleSystemQuad '%s': missing particle texture '%s'",
                              cand.c_str(), texFile.c_str());
                return false;
            }
        }
        if (outResolvedPlist) *outResolvedPlist = cand;
        return true;
    }
    return false;
}

void AddRenderComponent(cocos2d::CCNode* owner, cocos2d::CCNode* child, const std::string& name) {
    if (owner && child) owner->addComponent(cocos2d::extension::CCComRender::create(child, name.c_str()));
}

void AttachSceneComponent(cocos2d::CCNode* node, const CSComponent& comp, const std::string& baseDir) {
    if (!node) return;
    const std::string& cls      = comp.classname();
    const std::string& compName = comp.name();

    std::string rawPath, rawPlist;
    int32_t     resType = 0;
    if (comp.has_filedata()) {
        resType = comp.filedata().resourcetype();
        if (comp.filedata().has_path())  rawPath  = comp.filedata().path();
        if (comp.filedata().has_plist()) rawPlist = comp.filedata().plist();
    }

    const std::string resPath   = (resType == 1) ? NormalizeAssetPath(rawPath) : ResolveLocalAssetPath(rawPath, baseDir);
    const std::string plistPath = ResolveLocalAssetPath(rawPlist, baseDir);

    if (cls == "CCSprite") {
        cocos2d::CCSprite* sprite = nullptr;
        if (resType == 1) {
            if (!rawPlist.empty()) PbGuiLoader::LoadPlistSpriteFramesSafe(rawPlist, baseDir);
            if (!resPath.empty()) {
                auto* sfc = ax::SpriteFrameCache::getInstance();
                if (sfc && sfc->getSpriteFrameByName(resPath.c_str()) != nullptr) {
                    sprite = cocos2d::CCSprite::createWithSpriteFrameName(resPath.c_str());
                }
            }
        } else if (!resPath.empty() && CanLoadWidgetTexture(resPath, cocos2d::ui::UI_TEX_TYPE_LOCAL)) {
            sprite = cocos2d::CCSprite::create(resPath.c_str());
        }
        AddRenderComponent(node, sprite, compName);
    } else if (cls == "CCTMXTiledMap") {
        if (!resPath.empty() && DoesExactAssetFileExist(resPath)) {
            AddRenderComponent(node, cocos2d::CCTMXTiledMap::create(resPath.c_str()), compName);
        }
    } else if (cls == "CCParticleSystemQuad") {
        if (!rawPath.empty()) {
            std::string verifiedPlist;
            if (ValidateSceneParticlePlist(rawPath, baseDir, &verifiedPlist)) {
                if (auto* ps = cocos2d::CCParticleSystemQuad::create(verifiedPlist.c_str())) {
                    ps->setPosition(cocos2d::CCPointZero);
                    AddRenderComponent(node, ps, compName);
                }
            } else {
                LogGuiWarnFmt("Skipping CCParticleSystemQuad::create: missing or invalid plist '%s' (base '%s')",
                              rawPath.c_str(), baseDir.c_str());
            }
        }
    } else if (cls == "CCArmature") {
        if (!resPath.empty()) {
            if (!plistPath.empty()) XmlbArmatureLoader::AddDataFromXmlbFile(std::string(), plistPath, resPath);
            else XmlbArmatureLoader::AddDataFromXmlbFile(resPath, baseDir);

            const size_t slashPos = resPath.find_last_of('/');
            const size_t dotPos   = resPath.find_last_of('.');
            const size_t start    = (slashPos == std::string::npos) ? 0 : slashPos + 1;
            const size_t len      = (dotPos == std::string::npos || dotPos < start) ? std::string::npos : (dotPos - start);
            const std::string armName = resPath.substr(start, len);

            auto* armMgr = cocostudio::ArmatureDataManager::getInstance();
            if (armMgr && !armName.empty() && armMgr->getArmatureData(armName.c_str()) != nullptr) {
                if (auto* arm = cocos2d::extension::CCArmature::create(armName.c_str())) {
                    if (comp.has_selectedactionname() && !comp.selectedactionname().empty()) {
                        const std::string& actionName = comp.selectedactionname();
                        auto* anim     = arm->getAnimation();
                        auto* animData = anim ? anim->getAnimationData() : nullptr;
                        if (anim && animData && animData->getMovement(actionName.c_str()) != nullptr) {
                            anim->play(actionName.c_str());
                        } else {
                            LogGuiWarnFmt("Skipping missing armature movement '%s' on '%s'",
                                          actionName.c_str(), armName.c_str());
                        }
                    }
                    AddRenderComponent(node, arm, compName);
                }
            } else {
                LogGuiWarnFmt("Skipping CCArmature::create: armature '%s' not registered from '%s'",
                              armName.c_str(), resPath.c_str());
            }
        }
    } else if (cls == "GUIComponent") {
        if (!resPath.empty()) {
            if (auto* uiWidget = PbGuiLoader::WidgetFromPbFile(resPath)) {
                auto* uiLayer = cocos2d::ui::TouchGroup::create();
                uiLayer->addWidget(uiWidget);
                AddRenderComponent(node, uiLayer, compName);
            }
        }
    } else if (cls == "CCComAudio") {
        auto* audioComp = cocos2d::extension::CCComAudio::create();
        audioComp->setName(compName.c_str());
        if (!resPath.empty()) audioComp->setFile(resPath.c_str());
        node->addComponent(audioComp);
    } else if (cls == "CCComAttribute") {
        auto* attrComp = cocos2d::extension::CCComAttribute::create();
        attrComp->setName(compName.c_str());
        if (!resPath.empty() && DoesExactAssetFileExist(resPath)) attrComp->parse(resPath.c_str());
        node->addComponent(attrComp);
    }
}

} // namespace
#endif // GCLIENT_ENABLE_COCOS2DX

cocos2d::ui::Widget* PbGuiLoader::CreateWidgetByClassName(const std::string& className) {
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
    switch (ClassifyWidgetClass(className)) {
        case GuiWidgetKind::Button:      return cocos2d::ui::Button::create();
        case GuiWidgetKind::CheckBox:    return cocos2d::ui::CheckBox::create();
        case GuiWidgetKind::ImageView:   return cocos2d::ui::ImageView::create();
        case GuiWidgetKind::Label: {
            auto* lbl = cocos2d::ui::Label::create();
            if (lbl) {
                if (auto* ttf = dynamic_cast<ax::Label*>(lbl->getVirtualRenderer())) {
                    ttf->setLineBreakWithoutSpace(false);
                }
            }
            return lbl;
        }
        case GuiWidgetKind::LabelAtlas:  return cocos2d::ui::LabelAtlas::create();
        case GuiWidgetKind::LabelBMFont: return cocos2d::ui::LabelBMFont::create();
        case GuiWidgetKind::LoadingBar:  return cocos2d::ui::LoadingBar::create();
        case GuiWidgetKind::Slider:      return cocos2d::ui::Slider::create();
        case GuiWidgetKind::TextField:   return cocos2d::ui::TextField::create();
        case GuiWidgetKind::Layout:      return cocos2d::ui::Layout::create();
        case GuiWidgetKind::ScrollView:  return cocos2d::ui::ScrollView::create();
        case GuiWidgetKind::ListView:    return cocos2d::ui::ListView::create();
        case GuiWidgetKind::PageView:    return cocos2d::ui::PageView::create();
        case GuiWidgetKind::GenericWidget:
        default:                         return cocos2d::ui::Widget::create();
    }
#else
    (void)className;
    return nullptr;
#endif
}

bool PbGuiLoader::LoadPlistSpriteFramesSafe(const std::string& plistPath, const std::string& baseDir) {
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
    if (plistPath.empty()) return false;

    CSData csData;
    csData.set_resourcetype(0);
    csData.set_path(plistPath);

    std::vector<std::string> candidates;
    appendUniqueString(candidates, ResolveCsDataPath(csData, baseDir, nullptr));
    for (const std::string& c : BuildRelativeCandidatePaths(plistPath, baseDir)) appendUniqueString(candidates, c);

    for (const std::string& cand : candidates) {
        if (PlistbLoader::AddSpriteFramesWithBinary(cand)) return true;
    }

    auto* sfc = ax::SpriteFrameCache::getInstance();
    if (!sfc) return false;

    for (const std::string& cand : candidates) {
        const std::string xmlCand = endsWithAsciiCI(cand, ".plistb") ? cand.substr(0, cand.size() - 1) : cand;
        if (!endsWithAsciiCI(xmlCand, ".plist")) continue;

        std::string xmlContent;
        if (!VerifyValidXmlPlistOnDisk(xmlCand, &xmlContent)) continue;

        std::string texName = ExtractXmlKeyStringValue(xmlContent, "realTextureFileName");
        if (texName.empty()) texName = ExtractXmlKeyStringValue(xmlContent, "textureFileName");

        cocos2d::CCTexture2D* explicitTex = nullptr;
        if (!texName.empty()) {
            explicitTex = ProbeAndLoadTextureAcrossRoots(texName, ExtractDirectoryPrefix(xmlCand));
            if (!explicitTex) {
                LogGuiWarnFmt("Skipping XML sprite sheet '%s': missing atlas texture '%s'",
                              xmlCand.c_str(), texName.c_str());
                continue;
            }
        }

        if (explicitTex) sfc->addSpriteFramesWithFile(xmlCand.c_str(), explicitTex);
        else sfc->addSpriteFramesWithFile(xmlCand.c_str());
        return true;
    }
    return false;
#else
    (void)plistPath; (void)baseDir;
    return false;
#endif
}

cocos2d::ui::Widget* PbGuiLoader::WidgetFromPbFile(const std::string& fileName) {
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
    const std::string normInput = NormalizeAssetPath(fileName);
    const std::string baseDir   = ExtractDirectoryPrefix(normInput);
    const std::string pbPath    = ReplaceFileExtension(normInput, ".pb");
    const uint64_t    curEpoch  = GetAssetLookupEpoch();

    if (std::shared_ptr<const CSGUIRoot> cached = LookupParsedPbCache(pbPath, curEpoch)) {
        cocos2d::ui::Widget* widget = CreateWidgetFromPbRoot(*cached, baseDir, normInput);
        cocos2d::CCLog("widgetFromPbFile load %s end", pbPath.c_str());
        return widget;
    }

    unsigned long  fileSize = 0;
    DecryptResult  diag;
    unsigned char* rawData = LoadAndDecryptFileData(pbPath, &fileSize, &diag);
    if (!rawData || fileSize == 0) {
        cocos2d::CCLog("PbGuiLoader::WidgetFromPbFile: file[%s] not exist!", pbPath.c_str());
        delete[] rawData;
        return nullptr;
    }

    std::shared_ptr<CSGUIRoot> parsedRoot;
    if (!IsBtEncryptedBuffer(rawData, static_cast<size_t>(fileSize))) {
        auto candidate = std::make_shared<CSGUIRoot>();
        if (candidate->ParseFromArray(rawData, static_cast<int>(fileSize))) {
            parsedRoot = std::move(candidate);
        } else {
            cocos2d::CCLog("parse gui file:%s failed", normInput.c_str());
        }
    }
    delete[] rawData;
    if (!parsedRoot) return nullptr;

    StoreParsedPbCache(pbPath, curEpoch, parsedRoot);
    cocos2d::ui::Widget* widget = CreateWidgetFromPbRoot(*parsedRoot, baseDir, normInput);
    cocos2d::CCLog("widgetFromPbFile load %s end", pbPath.c_str());
    return widget;
#else
    (void)fileName;
    return nullptr;
#endif
}

void PbGuiLoader::ClearParsedPbCache() {
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
    ParsedPbCacheState& cache = GetParsedPbCache();
    std::lock_guard<std::mutex> lock(cache.mutex);
    cache.index.clear();
    cache.lru.clear();
    cache.epoch = 0;
#endif
}

cocos2d::ui::Widget* PbGuiLoader::WidgetFromPbBuffer(const uint8_t* data, size_t size,
                                                     const std::string& baseDir,
                                                     const std::string& sourceFileName) {
#if defined(GCLIENT_PBGUI_HAS_PROTOBUF)
    if (!data || size == 0 || IsBtEncryptedBuffer(data, size)) return nullptr;

    CSGUIRoot root;
    if (!root.ParseFromArray(data, static_cast<int>(size))) {
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
        cocos2d::CCLog("parse gui file:%s failed", sourceFileName.c_str());
#endif
        return nullptr;
    }
    return CreateWidgetFromPbRoot(root, baseDir, sourceFileName);
#else
    (void)data; (void)size; (void)baseDir; (void)sourceFileName;
    return nullptr;
#endif
}

cocos2d::ui::Widget* PbGuiLoader::CreateWidgetFromPbRoot(const CSGUIRoot& root, const std::string& baseDir,
                                                         const std::string& sourceFileName) {
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
    const std::string normBaseDir = NormalizeAssetPath(baseDir);
    for (int i = 0; i < root.textures_size(); ++i) LoadPlistSpriteFramesSafe(root.textures(i), normBaseDir);
    if (!root.has_widgettree()) return nullptr;

    cocos2d::ui::Widget* rootWidget = CreateWidgetFromPb(root.widgettree(), normBaseDir);
    if (rootWidget) ClampAllTopLeftHeaderTitles(rootWidget);
    if (root.has_animation()) RegisterGuiAnimations(root.animation(), sourceFileName, rootWidget);
    return rootWidget;
#else
    (void)root; (void)baseDir; (void)sourceFileName;
    return nullptr;
#endif
}

cocos2d::ui::Widget* PbGuiLoader::CreateWidgetFromPb(const CSWidget& pbWidget, const std::string& baseDir) {
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
    const std::string    cls    = pbWidget.has_classname() ? pbWidget.classname() : "Widget";
    const GuiWidgetKind  kind   = ClassifyWidgetClass(cls);
    const CSOptions&     opt    = pbWidget.options();
    cocos2d::ui::Widget* widget = CreateWidgetByClassName(cls);
    if (!widget) return nullptr;

    ApplyBaseWidgetOptions(widget, opt);

    switch (kind) {
        case GuiWidgetKind::Button:      ApplyButtonOptions(static_cast<cocos2d::ui::Button*>(widget), opt, baseDir); break;
        case GuiWidgetKind::CheckBox:    ApplyCheckBoxOptions(static_cast<cocos2d::ui::CheckBox*>(widget), opt, baseDir); break;
        case GuiWidgetKind::ImageView:   ApplyImageViewOptions(static_cast<cocos2d::ui::ImageView*>(widget), opt, baseDir); break;
        case GuiWidgetKind::Label:       ApplyLabelOptions(static_cast<cocos2d::ui::Label*>(widget), opt); break;
        case GuiWidgetKind::LabelAtlas:  ApplyLabelAtlasOptions(static_cast<cocos2d::ui::LabelAtlas*>(widget), opt, baseDir); break;
        case GuiWidgetKind::LabelBMFont: ApplyLabelBMFontOptions(static_cast<cocos2d::ui::LabelBMFont*>(widget), opt, baseDir); break;
        case GuiWidgetKind::LoadingBar:  ApplyLoadingBarOptions(static_cast<cocos2d::ui::LoadingBar*>(widget), opt, baseDir); break;
        case GuiWidgetKind::Slider:      ApplySliderOptions(static_cast<cocos2d::ui::Slider*>(widget), opt, baseDir); break;
        case GuiWidgetKind::TextField:   ApplyTextFieldOptions(static_cast<cocos2d::ui::TextField*>(widget), opt); break;
        case GuiWidgetKind::Layout:
        case GuiWidgetKind::PageView:    ApplyLayoutOptions(static_cast<cocos2d::ui::Layout*>(widget), opt, baseDir); break;
        case GuiWidgetKind::ScrollView:  ApplyScrollViewOptions(static_cast<cocos2d::ui::ScrollView*>(widget), opt, baseDir); break;
        case GuiWidgetKind::ListView:    ApplyListViewOptions(static_cast<cocos2d::ui::ListView*>(widget), opt, baseDir); break;
        case GuiWidgetKind::GenericWidget: break;
    }

    const bool parentIsNonLayout = (dynamic_cast<cocos2d::ui::Layout*>(widget) == nullptr);
    const cocos2d::CCSize  parentSize   = widget->getContentSize();
    const cocos2d::CCPoint parentAnchor = widget->getAnchorPoint();
    const cocos2d::CCPoint parentAnchorOffset(parentSize.width * parentAnchor.x, parentSize.height * parentAnchor.y);

    for (int i = 0; i < pbWidget.children_size(); ++i) {
        const CSWidget&      childPb  = pbWidget.children(i);
        const CSOptions&     childOpt = childPb.options();
        cocos2d::ui::Widget* child    = CreateWidgetFromPb(childPb, baseDir);
        if (!child) continue;

        if (kind == GuiWidgetKind::PageView) {
            if (auto* pageLayout = dynamic_cast<cocos2d::ui::Layout*>(child)) {
                static_cast<cocos2d::ui::PageView*>(widget)->addPage(pageLayout);
            } else {
                widget->addChild(child);
            }
            SyncPercentSizeAndPosition(child, childOpt, /*onlyWhenPercentMode=*/true);
        } else if (kind == GuiWidgetKind::ListView) {
            if (auto* lp = child->getLayoutParameter();
                lp && lp->getLayoutType() != ax::ui::LayoutParameter::Type::LINEAR) {
                auto* lin = ax::ui::LinearLayoutParameter::create();
                lin->setMargin(lp->getMargin());
                child->setLayoutParameter(lin);
            }
            static_cast<cocos2d::ui::ListView*>(widget)->pushBackCustomItem(child);
            SyncPercentSizeAndPosition(child, childOpt, /*onlyWhenPercentMode=*/true);
        } else {
            if (parentIsNonLayout) {
                child->setPosition(cocos2d::CCPoint(child->getPositionX() + parentAnchorOffset.x,
                                                    child->getPositionY() + parentAnchorOffset.y));
            }
            widget->addChild(child);
            SyncPercentSizeAndPosition(child, childOpt, /*onlyWhenPercentMode=*/true,
                                       parentIsNonLayout ? parentAnchor : cocos2d::CCPointZero);
            if (parentIsNonLayout && child->getPositionType() != cocos2d::ui::PositionType::PERCENT &&
                parentSize.width > 0.0f && parentSize.height > 0.0f) {
                child->setPositionPercent(cocos2d::CCPoint(child->getPositionX() / parentSize.width,
                                                           child->getPositionY() / parentSize.height));
            }
        }
    }

    if (auto* layoutWidget = dynamic_cast<cocos2d::ui::Layout*>(widget)) TriggerLayoutPass(layoutWidget);
    if (kind == GuiWidgetKind::Button) FitButtonTitleToBounds(static_cast<cocos2d::ui::Button*>(widget));
    return widget;
#else
    (void)pbWidget; (void)baseDir;
    return nullptr;
#endif
}

cocos2d::CCNode* PbGuiLoader::SceneFromPbFile(const std::string& fileName) {
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
    const std::string normInput = NormalizeAssetPath(fileName);
    const std::string baseDir   = ExtractDirectoryPrefix(normInput);
    const std::string pbPath    = ReplaceFileExtension(normInput, ".pb");

    unsigned long  fileSize = 0;
    DecryptResult  diag;
    unsigned char* rawData = LoadAndDecryptFileData(pbPath, &fileSize, &diag);
    if (!rawData || fileSize == 0) {
        cocos2d::CCLog("PbGuiLoader::SceneFromPbFile: file[%s] not exist!", pbPath.c_str());
        delete[] rawData;
        return nullptr;
    }

    CSSceneRoot root;
    const bool  parsed = root.ParseFromArray(rawData, static_cast<int>(fileSize));
    delete[] rawData;
    if (!parsed) {
        cocos2d::CCLog("PbGuiLoader::SceneFromPbFile: parse scene file:%s failed", pbPath.c_str());
        return nullptr;
    }
    return CreateSceneFromPbRoot(root, baseDir);
#else
    (void)fileName;
    return nullptr;
#endif
}

cocos2d::CCNode* PbGuiLoader::CreateSceneFromPbRoot(const CSSceneRoot& root, const std::string& baseDir) {
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
    auto* node = cocos2d::CCNode::create();
    if (!node) return nullptr;

    node->setPosition(cocos2d::CCPoint(static_cast<float>(root.x()), static_cast<float>(root.y())));
    node->setVisible(root.has_visible() ? root.visible() : true);
    if (root.has_objecttag()) node->setTag(root.objecttag());
    node->setLocalZOrder(root.zorder());
    node->setScaleX(root.has_scalex() ? root.scalex() : 1.0f);
    node->setScaleY(root.has_scaley() ? root.scaley() : 1.0f);
    node->setRotation(static_cast<float>(root.rotation()));

    for (int i = 0; i < root.components_size(); ++i) AttachSceneComponent(node, root.components(i), baseDir);
    for (int i = 0; i < root.gameobjects_size(); ++i) {
        if (auto* child = CreateSceneFromPbRoot(root.gameobjects(i), baseDir)) node->addChild(child);
    }
    return node;
#else
    (void)root; (void)baseDir;
    return nullptr;
#endif
}

void PbGuiLoader::RebindClonedGuiAnimations(const cocos2d::ui::Widget* srcRoot, cocos2d::ui::Widget* dstRoot) {
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
    if (!srcRoot || !dstRoot) return;
    auto* guard = dynamic_cast<WidgetActionGuardComponent*>(
        const_cast<cocos2d::ui::Widget*>(srcRoot)->getComponent("__gclient_action_root_guard__"));
    if (!guard) return;
    for (const auto& grp : guard->groups()) {
        if (grp && grp->pbAnimation.actionlist_size() > 0) {
            RegisterGuiAnimations(grp->pbAnimation, grp->sourceFileName, dstRoot);
        }
    }
#else
    (void)srcRoot; (void)dstRoot;
#endif
}

#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
namespace {

struct RootSpaceAabb {
    float left = 0.0f, right = 0.0f, bottom = 0.0f, top = 0.0f;
    bool  valid = false;
    float width() const noexcept { return right - left; }
    float height() const noexcept { return top - bottom; }
    float centerY() const noexcept { return 0.5f * (bottom + top); }
};

RootSpaceAabb ComputeNodeAabbInRoot(ax::ui::Widget* root, ax::Node* node) {
    RootSpaceAabb out{};
    if (!root || !node) return out;
    const ax::Vec2 sz = node->getContentSize();
    if (!std::isfinite(sz.x) || !std::isfinite(sz.y) || sz.x <= 0.0f || sz.y <= 0.0f) return out;
    const ax::Vec2 c00 = root->convertToNodeSpace(node->convertToWorldSpace(ax::Vec2(0.0f, 0.0f)));
    const ax::Vec2 c10 = root->convertToNodeSpace(node->convertToWorldSpace(ax::Vec2(sz.x, 0.0f)));
    const ax::Vec2 c01 = root->convertToNodeSpace(node->convertToWorldSpace(ax::Vec2(0.0f, sz.y)));
    const ax::Vec2 c11 = root->convertToNodeSpace(node->convertToWorldSpace(ax::Vec2(sz.x, sz.y)));
    if (!std::isfinite(c00.x) || !std::isfinite(c00.y) || !std::isfinite(c11.x) || !std::isfinite(c11.y)) return out;
    out.left   = std::min({c00.x, c10.x, c01.x, c11.x});
    out.right  = std::max({c00.x, c10.x, c01.x, c11.x});
    out.bottom = std::min({c00.y, c10.y, c01.y, c11.y});
    out.top    = std::max({c00.y, c10.y, c01.y, c11.y});
    out.valid  = (out.width() > 0.5f && out.height() > 0.5f);
    return out;
}

bool IsDescendantOf(const ax::Node* node, const ax::Node* ancestor) noexcept {
    if (!node || !ancestor) return false;
    for (const ax::Node* p = node; p != nullptr; p = p->getParent()) {
        if (p == ancestor) return true;
    }
    return false;
}

ax::ui::Widget* FindFullScreenHeaderRoot(ax::ui::Widget* start) noexcept {
    ax::ui::Widget* best = nullptr;
    for (ax::Node* p = start; p != nullptr; p = p->getParent()) {
        if (auto* w = dynamic_cast<ax::ui::Widget*>(p)) {
            const ax::Vec2 sz = w->getContentSize();
            if (sz.x >= 960.0f && sz.y >= 560.0f) best = w;
        }
    }
    return best;
}

bool FindTopLeftBackButton(ax::ui::Widget* root, ax::Node* cur, int depth,
                           ax::ui::Button*& outBtn, RootSpaceAabb& outBox) {
    if (!root || !cur || depth > 5 || !cur->isVisible()) return false;
    const float rootH = root->getContentSize().height;
    if (auto* btn = dynamic_cast<ax::ui::Button*>(cur)) {
        const RootSpaceAabb box = ComputeNodeAabbInRoot(root, btn);
        if (box.valid && box.left >= -25.0f && box.left <= 45.0f &&
            box.right >= 65.0f && box.right <= 170.0f &&
            box.width() >= 40.0f && box.width() <= 175.0f &&
            box.height() >= 30.0f && box.height() <= 110.0f &&
            box.centerY() >= rootH - 72.0f && box.centerY() <= rootH + 12.0f) {
            const std::string nmLower   = toLowerAscii(btn->getName());
            const std::string fileLower = toLowerAscii(btn->getNormalFile().file);
            const bool namedBack = containsAnySubstring(nmLower, {"back", "exit", "close", "return", "quit", "fanhui", "leave"});
            const bool texBack   = containsAnySubstring(fileLower, {"back", "exit", "close", "return", "fanhui"});
            const bool cornerPos = (box.left <= 18.0f && box.centerY() >= rootH - 58.0f);
            if ((namedBack || texBack || cornerPos) && (!outBtn || box.right > outBox.right)) {
                outBtn = btn;
                outBox = box;
            }
        }
    }
    for (ax::Node* ch : cur->getChildren()) FindTopLeftBackButton(root, ch, depth + 1, outBtn, outBox);
    return outBtn != nullptr;
}

bool IsEligibleTopLeftTitleWidget(ax::ui::Widget* candidate, const ax::ui::Button* backBtn) {
    if (!candidate || !candidate->isVisible() || IsDescendantOf(candidate, backBtn)) return false;
    for (const ax::Node* p = candidate->getParent(); p != nullptr; p = p->getParent()) {
        if (dynamic_cast<const ax::ui::Button*>(p) != nullptr ||
            dynamic_cast<const ax::ui::ScrollView*>(p) != nullptr) {
            return false;
        }
    }

    const std::string nmLower = toLowerAscii(candidate->getName());
    if (containsAnySubstring(nmLower, {
            "bg", "back", "close", "exit", "return", "btn", "button",
            "icon", "red", "point", "tip", "line", "frame", "bar",
            "num", "count", "lv", "level", "vip", "power", "fight",
            "head", "avatar", "plus", "add", "money", "gold", "silver", "time"})) {
        return false;
    }

    if (auto* iv = dynamic_cast<ax::ui::ImageView*>(candidate)) {
        if (iv->isScale9Enabled()) return false;
        const std::string rfLower = toLowerAscii(iv->getRenderFile().file);
        if (containsAnySubstring(rfLower, {"bg", "_di.", "_di_", "back", "close", "exit", "frame",
                                           "line", "red", "btn", "button", "icon", "bar"})) {
            return false;
        }
        return containsAnySubstring(nmLower, {"title", "word", "name", "begin", "caption"}) ||
               containsAnySubstring(rfLower, {"title", "/word/", "_word_"});
    }

    if (auto* txt = dynamic_cast<ax::ui::Text*>(candidate)) {
        if (txt->getString().empty()) return false;
        return containsAnySubstring(nmLower, {"title", "name", "begin", "caption"}) || (txt->getFontSize() >= 22.0f);
    }
    return false;
}

void ClampSingleTitleAgainstBackBtn(ax::ui::Widget* root, ax::ui::Widget* candidate,
                                    const ax::ui::Button* backBtn, const RootSpaceAabb& btnBox) {
    if (!root || !candidate || !backBtn || !IsEligibleTopLeftTitleWidget(candidate, backBtn)) return;
    ax::Node* parent = candidate->getParent();
    if (!parent) return;

    const float rootH = root->getContentSize().height;
    const RootSpaceAabb wBox = ComputeNodeAabbInRoot(root, candidate);
    if (!wBox.valid || wBox.width() < 24.0f || wBox.width() > 480.0f ||
        wBox.height() < 10.0f || wBox.height() > 52.0f ||
        wBox.centerY() < rootH - 68.0f || std::abs(wBox.centerY() - btnBox.centerY()) > 22.0f) {
        return;
    }

    const float targetLeft = btnBox.right + 4.0f;
    if (wBox.left < 12.0f || wBox.left >= targetLeft - 0.5f) return;

    const float shiftRootX = targetLeft - wBox.left;
    const ax::Vec2 p0 = parent->convertToNodeSpace(root->convertToWorldSpace(ax::Vec2(0.0f, 0.0f)));
    const ax::Vec2 p1 = parent->convertToNodeSpace(root->convertToWorldSpace(ax::Vec2(shiftRootX, 0.0f)));
    const float localDx = p1.x - p0.x;
    if (!std::isfinite(localDx) || std::abs(localDx) <= 0.25f) return;

    const float newX = candidate->getPositionX() + localDx;
    candidate->setPositionX(newX);
    if (candidate->getPositionType() == ax::ui::Widget::PositionType::PERCENT) {
        const float pw = parent->getContentSize().width;
        if (pw > 0.0f) candidate->setPositionPercent(ax::Vec2(newX / pw, candidate->getPositionPercent().y));
    }
}

void WalkAndClampHeaderTitles(ax::ui::Widget* root, ax::Node* cur, int depth,
                              const ax::ui::Button* backBtn, const RootSpaceAabb& btnBox) {
    if (!cur || depth > 7) return;
    if (auto* w = dynamic_cast<ax::ui::Widget*>(cur); w && w != root) {
        ClampSingleTitleAgainstBackBtn(root, w, backBtn, btnBox);
    }
    for (ax::Node* ch : cur->getChildren()) WalkAndClampHeaderTitles(root, ch, depth + 1, backBtn, btnBox);
}

} // namespace
#endif

void PbGuiLoader::ClampTopLeftHeaderTitleClearOfBackButton(cocos2d::ui::Widget* candidate) {
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
    if (!candidate) return;
    ax::ui::Widget* root = FindFullScreenHeaderRoot(candidate);
    if (!root) return;
    ax::ui::Button* backBtn = nullptr;
    RootSpaceAabb btnBox{};
    if (!FindTopLeftBackButton(root, root, 0, backBtn, btnBox)) return;
    ClampSingleTitleAgainstBackBtn(root, candidate, backBtn, btnBox);
#else
    (void)candidate;
#endif
}

void PbGuiLoader::ClampAllTopLeftHeaderTitles(cocos2d::ui::Widget* rootWidget) {
#if defined(GCLIENT_ENABLE_COCOS2DX) || !defined(GCLIENT_STANDALONE_BUILD)
    if (!rootWidget) return;
    ax::ui::Widget* root = FindFullScreenHeaderRoot(rootWidget);
    if (!root) {
        const ax::Vec2 sz = rootWidget->getContentSize();
        if (sz.x < 960.0f || sz.y < 560.0f) return;
        root = rootWidget;
    }
    ax::ui::Button* backBtn = nullptr;
    RootSpaceAabb btnBox{};
    if (!FindTopLeftBackButton(root, root, 0, backBtn, btnBox)) return;
    WalkAndClampHeaderTitles(root, root, 0, backBtn, btnBox);
#else
    (void)rootWidget;
#endif
}

std::string PbGuiLoader::NormalizeVietnameseUiText(std::string s) {
    if (s.empty()) return s;
    const bool hasHigh = std::any_of(s.begin(), s.end(), [](unsigned char c) { return c >= 0x80u; });
    if (hasHigh) {
        std::string out;
        out.reserve(s.size() + 8);
        const size_t n = s.size();
        for (size_t i = 0; i < n;) {
            const unsigned char b0 = static_cast<unsigned char>(s[i]);
            if (b0 == 0xC2u && i + 1 < n && static_cast<unsigned char>(s[i + 1]) == 0xB7u) {
                out += " - ";
                i += 2;
            } else if (i + 2 < n) {
                const unsigned char b1 = static_cast<unsigned char>(s[i + 1]);
                const unsigned char b2 = static_cast<unsigned char>(s[i + 2]);
                if (b0 == 0xE3u && b1 == 0x80u && b2 == 0x81u)      { out += ", "; i += 3; } // 、
                else if (b0 == 0xE3u && b1 == 0x80u && b2 == 0x82u) { out += ". "; i += 3; } // 。
                else if (b0 == 0xEFu && b1 == 0xBCu && b2 == 0x9Au) { out += ":";  i += 3; } // ：
                else if (b0 == 0xEFu && b1 == 0xBCu && b2 == 0x8Cu) { out += ", "; i += 3; } // ，
                else if (b0 == 0xEFu && b1 == 0xBCu && b2 == 0x81u) { out += "!";  i += 3; } // ！
                else if (b0 == 0xEFu && b1 == 0xBCu && b2 == 0x9Fu) { out += "?";  i += 3; } // ？
                else if (b0 == 0xEFu && b1 == 0xBCu && b2 == 0x9Bu) { out += "; "; i += 3; } // ；
                else if (b0 == 0xEFu && b1 == 0xBCu && b2 == 0x88u) { out += "(";  i += 3; } // （
                else if (b0 == 0xEFu && b1 == 0xBCu && b2 == 0x89u) { out += ")";  i += 3; } // ）
                else if (b0 == 0xE3u && b1 == 0x80u && b2 == 0x90u) { out += "[";  i += 3; } // 【
                else if (b0 == 0xE3u && b1 == 0x80u && b2 == 0x91u) { out += "]";  i += 3; } // 】
                else if (b0 == 0xE3u && b1 == 0x80u && (b2 == 0x8Au || b2 == 0x8Bu)) { out += "\""; i += 3; } // 《 》
                else if (b0 == 0xE2u && b1 == 0x80u && b2 == 0xBBu) { out += "- "; i += 3; } // ※
                else if (b0 == 0xE2u && b1 == 0x80u && (b2 == 0x93u || b2 == 0x94u || b2 == 0xA2u)) { out += "-"; i += 3; } // – — •
                else out.push_back(s[i++]);
            } else {
                out.push_back(s[i++]);
            }
        }
        s = std::move(out);
    }
    if (s == "Oh") return "0h";
    if (s == "Os") return "0s";
    static constexpr std::pair<std::string_view, std::string_view> kExactOrSubFixes[] = {
        {"Nhấn vào vùng trống để tắt đí", "Nhấn vào vùng trống để tắt đi"},
        {"tắt đí", "tắt đi"},
        {"Tất cảHP", "Tất cả HP"},
        {"Tất cảTấn công", "Tất cả Tấn công"},
        {"Tất cảVật phòng", "Tất cả Vật phòng"},
        {"Tất cảPháp phòng", "Tất cả Pháp phòng"},
        {"Thiên Phú Am Kim", "Thiên Phú Ám Kim"},
        {"Chi số HP", "Chỉ số HP"},
        {"toàn bô tướng", "toàn bộ tướng"},
        {"Mời khiên chiến", "Mời khiêu chiến"},
        {"Thét lui", "Rút lui"},
        {"Quá Á Quân", "Quà Á Quân"},
        {"Tỉ lệ thấp:", "Tỉ lệ thắp:"},
        {"nước nước", "nước"},
    };
    for (const auto& [bad, good] : kExactOrSubFixes) {
        size_t pos = 0;
        while ((pos = s.find(bad, pos)) != std::string::npos) {
            s.replace(pos, bad.size(), good);
            pos += good.size();
        }
    }
    return s;
}

namespace {

#if !defined(GCLIENT_PBGUI_HAS_PROTOBUF)
// Strict bounded protobuf wire-format scanner used when validating .pb buffers
// without generated protobuf runtime (e.g. minimal standalone fuzz builds).
bool ValidateProtobufWireMessage(const uint8_t* data, size_t size, int depth, size_t& fieldCount) {
    if (depth > 32) return false;
    size_t pos = 0;
    while (pos < size) {
        uint64_t tag = 0;
        int shift = 0;
        bool varintDone = false;
        while (pos < size && shift < 64) {
            const uint8_t b = data[pos++];
            tag |= static_cast<uint64_t>(b & 0x7Fu) << shift;
            if ((b & 0x80u) == 0) {
                varintDone = true;
                break;
            }
            shift += 7;
        }
        if (!varintDone) return false;
        const uint32_t fieldNum = static_cast<uint32_t>(tag >> 3);
        const uint32_t wireType = static_cast<uint32_t>(tag & 0x07u);
        if (fieldNum == 0) return false;
        ++fieldCount;
        if (fieldCount > 262144u) return false;
        switch (wireType) {
            case 0: { // Varint
                bool ok = false;
                for (int i = 0; i < 10 && pos < size; ++i) {
                    if ((data[pos++] & 0x80u) == 0) {
                        ok = true;
                        break;
                    }
                }
                if (!ok) return false;
                break;
            }
            case 1: // 64-bit
                if (size - pos < 8) return false;
                pos += 8;
                break;
            case 2: { // Length-delimited
                uint64_t len = 0;
                int lshift = 0;
                bool lok = false;
                while (pos < size && lshift < 64) {
                    const uint8_t b = data[pos++];
                    len |= static_cast<uint64_t>(b & 0x7Fu) << lshift;
                    if ((b & 0x80u) == 0) {
                        lok = true;
                        break;
                    }
                    lshift += 7;
                }
                if (!lok || len > size - pos) return false;
                pos += static_cast<size_t>(len);
                break;
            }
            case 5: // 32-bit
                if (size - pos < 4) return false;
                pos += 4;
                break;
            default:
                return false;
        }
    }
    return true;
}
#else
bool TraversePbWidgetTree(const CSWidget& w, int depth, size_t& widgetCount) {
    if (depth > 128 || widgetCount > 65536u) return false;
    ++widgetCount;
    if (w.has_options()) {
        const CSOptions& opt = w.options();
        if (opt.has_text() && !opt.text().empty()) {
            (void)PbGuiLoader::NormalizeVietnameseUiText(opt.text());
        }
    }
    for (int i = 0; i < w.children_size(); ++i) {
        if (!TraversePbWidgetTree(w.children(i), depth + 1, widgetCount)) return false;
    }
    return true;
}
#endif

} // namespace

bool PbGuiLoader::ValidateGuiPbBuffer(const uint8_t* data, size_t size, size_t* outWidgetCount, std::string* outError) {
    if (outWidgetCount) *outWidgetCount = 0;
    if (!data || size == 0) {
        if (outError) *outError = "empty_buffer";
        return false;
    }

    const uint8_t* parsePtr = data;
    size_t parseSize = size;
    std::vector<uint8_t> decrypted;
    if (IsBtEncryptedBuffer(data, size)) {
        decrypted.assign(data, data + size);
        DecryptResult diag{};
        if (!DecryptBuffer(decrypted.data(), &parseSize, "PbGuiLoader::ValidateGuiPbBuffer", &diag)) {
            if (outError) *outError = diag.message.empty() ? "bt_decrypt_failed" : diag.message;
            return false;
        }
        parsePtr = decrypted.data();
    }

#if defined(GCLIENT_PBGUI_HAS_PROTOBUF)
    if (parseSize > static_cast<size_t>(std::numeric_limits<int>::max())) {
        if (outError) *outError = "buffer_too_large";
        return false;
    }
    CSGUIRoot root;
    if (!root.ParseFromArray(parsePtr, static_cast<int>(parseSize))) {
        if (outError) *outError = "protobuf_parse_failed";
        return false;
    }
    size_t count = 0;
    if (root.has_widgettree() && !TraversePbWidgetTree(root.widgettree(), 0, count)) {
        if (outError) *outError = "widget_tree_limit_exceeded";
        return false;
    }
    if (outWidgetCount) *outWidgetCount = count;
    return true;
#else
    size_t fields = 0;
    if (!ValidateProtobufWireMessage(parsePtr, parseSize, 0, fields)) {
        if (outError) *outError = "protobuf_wire_invalid";
        return false;
    }
    if (outWidgetCount) *outWidgetCount = fields;
    return true;
#endif
}

bool PbGuiLoader::ValidateScenePbBuffer(const uint8_t* data, size_t size, std::string* outError) {
    if (!data || size == 0) {
        if (outError) *outError = "empty_buffer";
        return false;
    }

    const uint8_t* parsePtr = data;
    size_t parseSize = size;
    std::vector<uint8_t> decrypted;
    if (IsBtEncryptedBuffer(data, size)) {
        decrypted.assign(data, data + size);
        DecryptResult diag{};
        if (!DecryptBuffer(decrypted.data(), &parseSize, "PbGuiLoader::ValidateScenePbBuffer", &diag)) {
            if (outError) *outError = diag.message.empty() ? "bt_decrypt_failed" : diag.message;
            return false;
        }
        parsePtr = decrypted.data();
    }

#if defined(GCLIENT_PBGUI_HAS_PROTOBUF)
    if (parseSize > static_cast<size_t>(std::numeric_limits<int>::max())) {
        if (outError) *outError = "buffer_too_large";
        return false;
    }
    CSSceneRoot root;
    if (!root.ParseFromArray(parsePtr, static_cast<int>(parseSize))) {
        if (outError) *outError = "scene_protobuf_parse_failed";
        return false;
    }
    return true;
#else
    size_t fields = 0;
    if (!ValidateProtobufWireMessage(parsePtr, parseSize, 0, fields)) {
        if (outError) *outError = "scene_protobuf_wire_invalid";
        return false;
    }
    return true;
#endif
}

} // namespace gclient::assets
