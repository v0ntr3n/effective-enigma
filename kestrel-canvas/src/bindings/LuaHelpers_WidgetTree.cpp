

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

using gclient::bindings::doesAnyVariantExist;
using gclient::bindings::resolveVietnameseTtfPath;
using gclient::bindings::resolveWidgetTexArg;
using gclient::bindings::tryMatchSpriteFrameKey;

class WidgetAddNodeOriginContainer final : public ax::Node {
public:
    static WidgetAddNodeOriginContainer* create(bool trackParentAnchor) {
        auto* ret = new WidgetAddNodeOriginContainer(trackParentAnchor);
        if (ret->init()) {
            ret->autorelease();
            return ret;
        }
        delete ret;
        return nullptr;
    }

    bool init() override {
        if (!ax::Node::init()) return false;
        setCascadeColorEnabled(true);
        setCascadeOpacityEnabled(true);
        setAnchorPoint(ax::Vec2::ZERO);
        setContentSize(ax::Vec2::ZERO);
        setTag(ax::Node::INVALID_TAG);
        setName("");
        return true;
    }

    void syncOriginWithParent() {
        if (!m_trackParentAnchor || !_parent) return;
        const ax::Vec2 target = _parent->getAnchorPointInPoints();
        if (!getPosition().equals(target)) ax::Node::setPosition(target);
    }

    void visit(ax::Renderer* renderer, const ax::Mat4& parentTransform, uint32_t parentFlags) override {
        syncOriginWithParent();
        ax::Node::visit(renderer, parentTransform, parentFlags);
    }

    const ax::Mat4& getNodeToParentTransform() const override {
        const_cast<WidgetAddNodeOriginContainer*>(this)->syncOriginWithParent();
        return ax::Node::getNodeToParentTransform();
    }

    void removeChild(ax::Node* child, bool cleanup = true) override {
        this->retain();
        ax::Node::removeChild(child, cleanup);
        if (_children.empty() && _parent != nullptr && !m_removingSelf) {
            m_removingSelf = true;
            _parent->removeChild(this, true);
        }
        this->release();
    }

private:
    explicit WidgetAddNodeOriginContainer(bool trackParentAnchor)
        : m_trackParentAnchor(trackParentAnchor) {}

    bool m_trackParentAnchor = false;
    bool m_removingSelf      = false;
};

class WidgetChildOriginContainer final : public ax::ui::Widget {
public:
    static WidgetChildOriginContainer* create() {
        auto* ret = new WidgetChildOriginContainer();
        if (ret->init()) {
            ret->autorelease();
            return ret;
        }
        delete ret;
        return nullptr;
    }

    bool init() override {
        if (!ax::ui::Widget::init()) return false;
        applyContainerDefaults();
        setContentSize(ax::Vec2::ZERO);
        return true;
    }

    void setPosition(const ax::Vec2& pos) override {
        ax::ProtectedNode::setPosition(_parent ? _parent->getAnchorPointInPoints() : pos);
    }

    void syncOriginWithParent() {
        if (!_parent) return;
        const ax::Vec2 targetOrigin = _parent->getAnchorPointInPoints();
        if (!getPosition().equals(targetOrigin)) ax::ProtectedNode::setPosition(targetOrigin);
        const ax::Vec2 parentSize = _parent->getContentSize();
        if (!getContentSize().equals(parentSize)) setContentSize(parentSize);
        _sizeType    = ax::ui::Widget::SizeType::PERCENT;
        _sizePercent = ax::Vec2(1.0f, 1.0f);
    }

    void onEnter() override {
        syncOriginWithParent();
        ax::ui::Widget::onEnter();
    }

    void visit(ax::Renderer* renderer, const ax::Mat4& parentTransform, uint32_t parentFlags) override {
        syncOriginWithParent();
        ax::ui::Widget::visit(renderer, parentTransform, parentFlags);
    }

    const ax::Mat4& getNodeToParentTransform() const override {
        const_cast<WidgetChildOriginContainer*>(this)->syncOriginWithParent();
        return ax::ui::Widget::getNodeToParentTransform();
    }

    void removeChild(ax::Node* child, bool cleanup = true) override {
        this->retain();
        ax::ui::Widget::removeChild(child, cleanup);
        if (_children.empty() && _parent != nullptr && !m_removingSelf) {
            m_removingSelf = true;
            _parent->removeChild(this, true);
        }
        this->release();
    }

protected:
    ax::ui::Widget* createCloneInstance() override { return WidgetChildOriginContainer::create(); }

    void copySpecialProperties(ax::ui::Widget* ) override { applyContainerDefaults(); }

    void copyClonedWidgetChildren(ax::ui::Widget* model) override {
        if (!model) return;
        for (ax::Node* sub : model->getChildren()) {
            if (auto* childWidget = dynamic_cast<ax::ui::Widget*>(sub)) {
                if (ax::ui::Widget* clonedChild = childWidget->clone()) {
                    const std::string nm(childWidget->getName());
                    if (!nm.empty()) {
                        this->addChild(clonedChild, childWidget->getLocalZOrder(), nm);
                        clonedChild->setTag(childWidget->getTag());
                    } else {
                        this->addChild(clonedChild, childWidget->getLocalZOrder(), childWidget->getTag());
                    }
                }
            }
        }
    }

private:
    WidgetChildOriginContainer() = default;

    void applyContainerDefaults() {
        ignoreContentAdaptWithSize(false);
        _sizeType    = ax::ui::Widget::SizeType::PERCENT;
        _sizePercent = ax::Vec2(1.0f, 1.0f);
        setTouchEnabled(false);
        setMouseEnabled(false);
        setFocusEnabled(false);
        setCascadeColorEnabled(true);
        setCascadeOpacityEnabled(true);
        setAnchorPoint(ax::Vec2::ZERO);
        setTag(ax::Node::INVALID_TAG);
        setName("");
    }

    bool m_removingSelf = false;
};

inline bool isInternalOriginContainer(const ax::Node* node) noexcept {
    return dynamic_cast<const WidgetChildOriginContainer*>(node) != nullptr ||
           dynamic_cast<const WidgetAddNodeOriginContainer*>(node) != nullptr;
}

inline ax::Node* unwrapLogicalParent(ax::Node* node) noexcept {
    if (!node) return nullptr;
    ax::Node* p = node->getParent();
    while (p && isInternalOriginContainer(p)) p = p->getParent();
    return p;
}

template <bool IsY>
bool getImageViewFlipState(ax::ui::ImageView* iv) {
    if (!iv) return false;
    if (auto* vr = iv->getVirtualRenderer()) {
        if ((IsY ? vr->getScaleY() : vr->getScaleX()) < 0.0f) return true;
        if (auto* sp = dynamic_cast<ax::Sprite*>(vr); sp && (IsY ? sp->isFlippedY() : sp->isFlippedX())) return true;
    }
    return false;
}

template <bool IsY>
void applyImageViewFlipState(ax::ui::ImageView* iv, bool flip) {
    if (!iv) return;
    if (auto* vr = iv->getVirtualRenderer()) {
        if (auto* sp = dynamic_cast<ax::Sprite*>(vr)) {
            if constexpr (IsY) sp->setFlippedY(false);
            else sp->setFlippedX(false);
        }
        const float mag = std::abs(IsY ? vr->getScaleY() : vr->getScaleX());
        const float signedScale = flip ? -((mag > 1e-5f) ? mag : 1.0f) : ((mag > 1e-5f) ? mag : 1.0f);
        if constexpr (IsY) vr->setScaleY(signedScale);
        else vr->setScaleX(signedScale);
    }
}

template bool getImageViewFlipState<false>(ax::ui::ImageView* iv);
template bool getImageViewFlipState<true>(ax::ui::ImageView* iv);
template void applyImageViewFlipState<false>(ax::ui::ImageView* iv, bool flip);
template void applyImageViewFlipState<true>(ax::ui::ImageView* iv, bool flip);

void initScale9WithTransparent2x2(ax::ui::Scale9Sprite* s9) {
    if (!s9) return;
    auto* dir = ax::Director::getInstance();
    if (!dir || !dir->getRenderer()) return;
    auto* tc = dir->getTextureCache();
    if (!tc) return;
    constexpr std::string_view kKey = "/kestrel-transparent-2x2";
    ax::Texture2D* tex = tc->getTextureForKey(kKey);
    if (!tex) {
        unsigned char texels[16] = {0};
        auto* img = new ax::Image();
        if (img->initWithRawData(texels, sizeof(texels), 2, 2, 8)) tex = tc->addImage(img, kKey);
        img->release();
    }
    if (tex) {
        const auto prevType = s9->getRenderingType();
        s9->initWithTexture(tex, ax::Rect(0.0f, 0.0f, 2.0f, 2.0f));
        s9->setRenderingType(prevType);
    }
}

void ensureWordWrapOnText(ax::ui::Text* txt) {
    if (!txt) return;
    if (auto* ttf = dynamic_cast<ax::Label*>(txt->getVirtualRenderer())) {
        ttf->setLineBreakWithoutSpace(false);
    }
}

void repairClonedWidgetTree(const ax::ui::Widget* src, ax::ui::Widget* dst) {
    if (!src || !dst) return;
    if (src->getCallbackType() == "pb_placeholder_ignore_size" && dst->getCallbackType().empty()) {
        dst->setCallbackType(src->getCallbackType());
    }
    if (auto* dstTxt = dynamic_cast<ax::ui::Text*>(dst)) ensureWordWrapOnText(dstTxt);

    if (auto* dstCont = dynamic_cast<WidgetChildOriginContainer*>(dst)) {
        dstCont->syncOriginWithParent();
    } else if (auto* srcTf = dynamic_cast<const ax::ui::TextField*>(src)) {
        if (auto* dstTf = dynamic_cast<ax::ui::TextField*>(dst)) {
            dstTf->setPlaceHolder(srcTf->getPlaceHolder());
            dstTf->setPlaceHolderColor(srcTf->getPlaceHolderColor());
            dstTf->setTextColor(srcTf->getTextColor());
            dstTf->setTextHorizontalAlignment(srcTf->getTextHorizontalAlignment());
            dstTf->setTextVerticalAlignment(srcTf->getTextVerticalAlignment());
            const ax::Vec2 ts = srcTf->getTouchSize();
            if (ts.x > 0.0f && ts.y > 0.0f) {
                dstTf->setTouchAreaEnabled(true);
                dstTf->setTouchSize(ts);
            }
        }
    } else if (auto* srcImg = dynamic_cast<const ax::ui::ImageView*>(src)) {
        if (auto* dstImg = dynamic_cast<ax::ui::ImageView*>(dst)) {
            auto* mutSrc = const_cast<ax::ui::ImageView*>(srcImg);
            const auto rf = mutSrc->getRenderFile();
            if (!rf.file.empty()) {
                dstImg->loadTexture(rf.file, static_cast<ax::ui::Widget::TextureResType>(rf.type));
                if (srcImg->isScale9Enabled()) {
                    dstImg->setScale9Enabled(true);
                    dstImg->setCapInsets(srcImg->getCapInsets());
                    dstImg->setContentSize(srcImg->getContentSize());
                }
            } else {
                initScale9WithTransparent2x2(dynamic_cast<ax::ui::Scale9Sprite*>(dstImg->getVirtualRenderer()));
            }
            if (getImageViewFlipState<false>(mutSrc)) applyImageViewFlipState<false>(dstImg, true);
            if (getImageViewFlipState<true>(mutSrc)) applyImageViewFlipState<true>(dstImg, true);
        }
    } else if (dynamic_cast<const ax::ui::Button*>(src) != nullptr) {
        if (auto* dstBtn = dynamic_cast<ax::ui::Button*>(dst)) {
            if (dstBtn->getNormalFile().file.empty()) initScale9WithTransparent2x2(dstBtn->getRendererNormal());
            if (dstBtn->getPressedFile().file.empty()) initScale9WithTransparent2x2(dstBtn->getRendererClicked());
            if (dstBtn->getDisabledFile().file.empty()) initScale9WithTransparent2x2(dstBtn->getRendererDisabled());
        }
    } else if (auto* srcLb = dynamic_cast<const ax::ui::LoadingBar*>(src)) {
        if (auto* dstLb = dynamic_cast<ax::ui::LoadingBar*>(dst)) {
            const auto rf = const_cast<ax::ui::LoadingBar*>(srcLb)->getRenderFile();
            if (!rf.file.empty()) dstLb->loadTexture(rf.file, static_cast<ax::ui::Widget::TextureResType>(rf.type));
            if (srcLb->isScale9Enabled()) {
                dstLb->setScale9Enabled(true);
                dstLb->setCapInsets(srcLb->getCapInsets());
                dstLb->setContentSize(srcLb->getContentSize());
            }
            dstLb->setDirection(srcLb->getDirection());
            dstLb->setPercent(srcLb->getPercent());
        }
    } else if (auto* srcSl = dynamic_cast<const ax::ui::Slider*>(src)) {
        if (auto* dstSl = dynamic_cast<ax::ui::Slider*>(dst)) {
            const auto bf = const_cast<ax::ui::Slider*>(srcSl)->getBackFile();
            if (!bf.file.empty()) dstSl->loadBarTexture(bf.file, static_cast<ax::ui::Widget::TextureResType>(bf.type));
            const auto pf = const_cast<ax::ui::Slider*>(srcSl)->getProgressBarFile();
            if (!pf.file.empty()) dstSl->loadProgressBarTexture(pf.file, static_cast<ax::ui::Widget::TextureResType>(pf.type));
            if (srcSl->isScale9Enabled()) {
                dstSl->setScale9Enabled(true);
                dstSl->setCapInsetsBarRenderer(srcSl->getCapInsetsBarRenderer());
                dstSl->setCapInsetProgressBarRenderer(srcSl->getCapInsetsProgressBarRenderer());
                dstSl->setContentSize(srcSl->getContentSize());
            }
            dstSl->setMaxPercent(srcSl->getMaxPercent());
            dstSl->setPercent(srcSl->getPercent());
        }
    }

    std::vector<const ax::ui::Widget*> srcWidgetKids;
    std::vector<ax::ui::Widget*> dstWidgetKids;
    srcWidgetKids.reserve(src->getChildren().size());
    dstWidgetKids.reserve(dst->getChildren().size());
    for (ax::Node* scNode : src->getChildren()) {
        if (auto* sc = dynamic_cast<const ax::ui::Widget*>(scNode)) srcWidgetKids.push_back(sc);
    }
    for (ax::Node* dcNode : dst->getChildren()) {
        if (auto* dc = dynamic_cast<ax::ui::Widget*>(dcNode)) dstWidgetKids.push_back(dc);
    }
    const size_t n = std::min(srcWidgetKids.size(), dstWidgetKids.size());
    for (size_t i = 0; i < n; ++i) repairClonedWidgetTree(srcWidgetKids[i], dstWidgetKids[i]);
}

int hook_Widget_clone(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    if (!self) {
        gclient::diagnostics::CrashAndTelemetry::log(
            gclient::diagnostics::LogLevel::Warn, "LuaHelpers",
            "Widget:clone() called on null/expired userdata — returning nil");
        lua_pushnil(L);
        return 1;
    }
    ax::ui::Widget* cloned = self->clone();
    if (cloned) {
        repairClonedWidgetTree(self, cloned);
        gclient::assets::PbGuiLoader::RebindClonedGuiAnimations(self, cloned);
        gclient::assets::PbGuiLoader::ClampAllTopLeftHeaderTitles(cloned);
    }
    pushAxObj(L, cloned);
    return 1;
}

bool luaValuesMatchOrSameAxPtr(lua_State* L, int idx1, int idx2) {
    if (lua_rawequal(L, idx1, idx2)) return true;
    if (lua_type(L, idx1) == LUA_TUSERDATA && lua_type(L, idx2) == LUA_TUSERDATA) {
        void* p1 = tolua_tousertype(L, idx1, nullptr);
        void* p2 = tolua_tousertype(L, idx2, nullptr);
        return p1 != nullptr && p1 == p2;
    }
    return false;
}

int luaCompatArr_count(lua_State* L) {
    lua_pushinteger(L, lua_istable(L, 1) ? static_cast<lua_Integer>(lua_objlen(L, 1)) : 0);
    return 1;
}

int luaCompatArr_objectAtIndex(lua_State* L) {
    const lua_Integer zeroIdx = (lua_istable(L, 1) && lua_isnumber(L, 2)) ? lua_tointeger(L, 2) : -1;
    if (!lua_istable(L, 1) || zeroIdx < 0) { lua_pushnil(L); return 1; }
    lua_rawgeti(L, 1, static_cast<int>(zeroIdx + 1));
    return 1;
}

int luaCompatArr_lastObject(lua_State* L) {
    const size_t len = lua_istable(L, 1) ? lua_objlen(L, 1) : 0;
    if (len == 0) { lua_pushnil(L); return 1; }
    lua_rawgeti(L, 1, static_cast<int>(len));
    return 1;
}

int luaCompatArr_randomObject(lua_State* L) {
    const size_t len = lua_istable(L, 1) ? lua_objlen(L, 1) : 0;
    if (len == 0) { lua_pushnil(L); return 1; }
    lua_rawgeti(L, 1, static_cast<int>((static_cast<size_t>(std::rand()) % len) + 1u));
    return 1;
}

template <bool ReturnIndex>
int luaCompatArr_findObject(lua_State* L) {
    if (lua_istable(L, 1) && !lua_isnoneornil(L, 2)) {
        const size_t len = lua_objlen(L, 1);
        for (size_t i = 1; i <= len; ++i) {
            lua_rawgeti(L, 1, static_cast<int>(i));
            const bool match = luaValuesMatchOrSameAxPtr(L, -1, 2);
            lua_pop(L, 1);
            if (match) {
                if constexpr (ReturnIndex) lua_pushinteger(L, static_cast<lua_Integer>(i - 1));
                else lua_pushboolean(L, 1);
                return 1;
            }
        }
    }
    if constexpr (ReturnIndex) lua_pushnil(L);
    else lua_pushboolean(L, 0);
    return 1;
}

int luaCompatArr_addObject(lua_State* L) {
    if (lua_istable(L, 1) && !lua_isnoneornil(L, 2)) {
        lua_pushvalue(L, 2);
        lua_rawseti(L, 1, static_cast<int>(lua_objlen(L, 1) + 1));
    }
    return 0;
}

int luaCompatArr_removeLastObject(lua_State* L) {
    if (lua_istable(L, 1)) {
        if (const size_t len = lua_objlen(L, 1); len > 0) {
            lua_pushnil(L);
            lua_rawseti(L, 1, static_cast<int>(len));
        }
    }
    return 0;
}

int luaCompatArr_removeAllObjects(lua_State* L) {
    if (lua_istable(L, 1)) {
        for (size_t len = lua_objlen(L, 1); len > 0; --len) {
            lua_pushnil(L);
            lua_rawseti(L, 1, static_cast<int>(len));
        }
    }
    return 0;
}

int luaCompatArr_removeObjectAtIndex(lua_State* L) {
    if (!lua_istable(L, 1)) return 0;
    const lua_Integer zeroIdx = lua_isnumber(L, 2) ? lua_tointeger(L, 2) : -1;
    const size_t len = lua_objlen(L, 1);
    if (zeroIdx < 0 || static_cast<size_t>(zeroIdx) >= len) return 0;
    for (size_t i = static_cast<size_t>(zeroIdx) + 1u; i < len; ++i) {
        lua_rawgeti(L, 1, static_cast<int>(i + 1u));
        lua_rawseti(L, 1, static_cast<int>(i));
    }
    lua_pushnil(L);
    lua_rawseti(L, 1, static_cast<int>(len));
    return 0;
}

void pushNodeListAsCompatArray(lua_State* L, const std::vector<ax::Node*>& items) {
    lua_createtable(L, static_cast<int>(items.size()), 0);
    int outIdx = 1;
    for (ax::Node* n : items) {
        if (!n) continue;
        pushAxObj(L, n);
        lua_rawseti(L, -2, outIdx++);
    }

    static constexpr const char* kCompatArrMtKey = "__gclient_ccarray_table_mt__";
    lua_getfield(L, LUA_REGISTRYINDEX, kCompatArrMtKey);
    if (!lua_istable(L, -1)) {
        lua_pop(L, 1);
        lua_createtable(L, 0, 2);
        lua_createtable(L, 0, 11);
        static constexpr luaL_Reg kArrMethods[] = {
            {"count",                   luaCompatArr_count},
            {"objectAtIndex",           luaCompatArr_objectAtIndex},
            {"lastObject",              luaCompatArr_lastObject},
            {"randomObject",            luaCompatArr_randomObject},
            {"containsObject",          luaCompatArr_findObject<false>},
            {"indexOfObject",           luaCompatArr_findObject<true>},
            {"addObject",               luaCompatArr_addObject},
            {"removeLastObject",        luaCompatArr_removeLastObject},
            {"removeAllObjects",        luaCompatArr_removeAllObjects},
            {"removeObjectAtIndex",     luaCompatArr_removeObjectAtIndex},
            {"fastRemoveObjectAtIndex", luaCompatArr_removeObjectAtIndex},
        };
        lb::registerMethodTable(L, -1, kArrMethods);
        lua_setfield(L, -2, "__index");
        lua_pushvalue(L, -1);
        lua_setfield(L, LUA_REGISTRYINDEX, kCompatArrMtKey);
    }
    lua_setmetatable(L, -2);
}

WidgetAddNodeOriginContainer* getOrCreateAddNodeContainer(ax::ui::Widget* self, int zOrder) {
    if (!self) return nullptr;
    const auto& kids = self->getChildren();
    for (auto it = kids.rbegin(); it != kids.rend(); ++it) {
        ax::Node* ch = *it;
        if (!ch) continue;
        if (ch->getLocalZOrder() == zOrder) {
            if (auto* cont = dynamic_cast<WidgetAddNodeOriginContainer*>(ch)) {
                cont->syncOriginWithParent();
                return cont;
            }
            break;
        }
    }
    auto* cont = WidgetAddNodeOriginContainer::create(dynamic_cast<ax::ui::Layout*>(self) == nullptr);
    if (!cont) return nullptr;
    static_cast<ax::Node*>(self)->addChild(cont, zOrder, ax::Node::INVALID_TAG);
    cont->syncOriginWithParent();
    return cont;
}

int hook_Widget_addNode(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    auto* child = lb::getAxObject<ax::Node>(L, 2);
    if (!self || !child || child == self) return 0;
    const int z = (lua_gettop(L) >= 3 && lua_type(L, 3) == LUA_TNUMBER)
        ? static_cast<int>(lua_tointeger(L, 3))
        : child->getLocalZOrder();
    const bool hasTagArg = (lua_gettop(L) >= 4 && lua_type(L, 4) == LUA_TNUMBER);
    const int tag = hasTagArg ? static_cast<int>(lua_tointeger(L, 4)) : child->getTag();
    const std::string savedName(child->getName());

    if (auto* cont = getOrCreateAddNodeContainer(self, z)) {
        if (child->getParent() == cont) {
            cont->reorderChild(child, z);
            if (hasTagArg) child->setTag(tag);
        } else if (child->getParent() != nullptr) {
            child->retain();
            child->removeFromParentAndCleanup(false);
            cont->addChild(child, z, tag);
            if (!savedName.empty()) child->setName(savedName);
            child->release();
        } else {
            cont->addChild(child, z, tag);
            if (!savedName.empty()) child->setName(savedName);
        }
    } else {
        static_cast<ax::Node*>(self)->addChild(child, z, tag);
    }
    return 0;
}

int hook_Widget_removeNode(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    auto* child = lb::getAxObject<ax::Node>(L, 2);
    if (!self || !child) return 0;
    const bool cleanup = (lua_gettop(L) >= 3 && lua_isboolean(L, 3)) ? (lua_toboolean(L, 3) != 0) : true;
    const std::vector<ax::Node*> kidSnap(self->getChildren().begin(), self->getChildren().end());
    for (ax::Node* ch : kidSnap) {
        if (auto* cont = dynamic_cast<WidgetAddNodeOriginContainer*>(ch); cont && child->getParent() == cont) {
            cont->removeChild(child, cleanup);
            return 0;
        }
    }
    if (child->getParent() == self && dynamic_cast<ax::ui::Widget*>(child) == nullptr) {
        self->removeChild(child, cleanup);
        return 0;
    }
    self->removeProtectedChild(child, cleanup);
    return 0;
}

int hook_Widget_removeNodeByTag(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    if (!self || lua_type(L, 2) != LUA_TNUMBER) return 0;
    const int tag = static_cast<int>(lua_tointeger(L, 2));
    if (tag == ax::Node::INVALID_TAG) return 0;
    const bool cleanup = (lua_gettop(L) >= 3 && lua_isboolean(L, 3)) ? (lua_toboolean(L, 3) != 0) : true;
    const std::vector<ax::Node*> kidSnap(self->getChildren().begin(), self->getChildren().end());
    for (ax::Node* ch : kidSnap) {
        if (auto* cont = dynamic_cast<WidgetAddNodeOriginContainer*>(ch)) {
            if (ax::Node* found = cont->getChildByTag(tag)) {
                cont->removeChild(found, cleanup);
                return 0;
            }
        }
    }
    return 0;
}

int hook_Widget_removeAllNodes(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    if (!self) return 0;
    std::vector<WidgetAddNodeOriginContainer*> containers;
    for (ax::Node* ch : self->getChildren()) {
        if (auto* cont = dynamic_cast<WidgetAddNodeOriginContainer*>(ch)) {
            cont->retain();
            containers.push_back(cont);
        }
    }
    for (auto* cont : containers) {
        cont->removeAllChildrenWithCleanup(true);
        if (cont->getParent() == self) self->removeChild(cont, true);
        cont->release();
    }
    return 0;
}

ax::Node* findLiveNodeByTagInWidget(ax::ui::Widget* self, int tag) {
    if (!self || tag == ax::Node::INVALID_TAG) return nullptr;
    self->sortAllChildren();
    for (ax::Node* ch : self->getChildren()) {
        if (auto* cont = dynamic_cast<WidgetAddNodeOriginContainer*>(ch)) {
            cont->sortAllChildren();
            for (ax::Node* inner : cont->getChildren()) {
                if (inner && inner->getParent() == cont && inner->getTag() == tag) return inner;
            }
        }
    }
    return nullptr;
}

int hook_Widget_getNodeByTag(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    if (!self || lua_type(L, 2) != LUA_TNUMBER) { lua_pushnil(L); return 1; }
    pushAxObj(L, findLiveNodeByTagInWidget(self, static_cast<int>(lua_tointeger(L, 2))));
    return 1;
}

int hook_Widget_getNodes(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    std::vector<ax::Node*> liveNodes;
    if (self) {
        self->sortAllChildren();
        for (ax::Node* ch : self->getChildren()) {
            if (auto* cont = dynamic_cast<WidgetAddNodeOriginContainer*>(ch)) {
                cont->sortAllChildren();
                for (ax::Node* inner : cont->getChildren()) {
                    if (inner && inner->getParent() == cont) liveNodes.push_back(inner);
                }
            }
        }
    }
    pushNodeListAsCompatArray(L, liveNodes);
    return 1;
}

void attachChildPreservingIdentity(
    ax::Node* targetParent,
    ax::Node* child,
    int zOrder,
    bool hasTagArg,
    int tagArg,
    bool hasNameArg,
    const char* nameArg)
{
    if (!targetParent || !child) return;
    const int finalTag = hasTagArg ? tagArg : child->getTag();
    const std::string finalName = hasNameArg
        ? std::string(nameArg ? nameArg : "")
        : std::string(child->getName());

    auto doAdd = [&]() {
        if (hasNameArg || (!hasTagArg && !finalName.empty())) {
            targetParent->addChild(child, zOrder, finalName);
            if (finalTag != ax::Node::INVALID_TAG) child->setTag(finalTag);
        } else {
            targetParent->addChild(child, zOrder, finalTag);
            if (!finalName.empty()) child->setName(finalName);
        }
    };

    ax::Node* effectiveContainer = targetParent;
    if (auto* sv = dynamic_cast<ax::ui::ScrollView*>(targetParent); sv && sv->getInnerContainer()) {
        effectiveContainer = sv->getInnerContainer();
    }
    if (child->getParent() == effectiveContainer) {
        effectiveContainer->reorderChild(child, zOrder);
        if (hasTagArg) child->setTag(finalTag);
        if (hasNameArg) child->setName(finalName);
        return;
    }

    if (child->getParent() != nullptr) {
        child->retain();
        child->removeFromParentAndCleanup(false);
        doAdd();
        child->release();
    } else {
        doAdd();
    }
}

void clampAddedWidgetHeaders(ax::Node* child, bool clampSmallToo) {
    if (auto* wChild = dynamic_cast<ax::ui::Widget*>(child)) {
        const ax::Vec2 csz = wChild->getContentSize();
        if (csz.x >= 960.0f && csz.y >= 560.0f) {
            gclient::assets::PbGuiLoader::ClampAllTopLeftHeaderTitles(wChild);
        } else if (clampSmallToo) {
            gclient::assets::PbGuiLoader::ClampTopLeftHeaderTitleClearOfBackButton(wChild);
        }
    }
}

int hook_Widget_addChild(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    auto* child = lb::getAxObject<ax::Node>(L, 2);
    if (!self || !child || child == self) return 0;

    const int top         = lua_gettop(L);
    const int z           = (top >= 3 && lua_type(L, 3) == LUA_TNUMBER)
        ? static_cast<int>(lua_tointeger(L, 3)) : child->getLocalZOrder();
    const bool hasTagArg  = (top >= 4 && lua_type(L, 4) == LUA_TNUMBER);
    const int tagArg      = hasTagArg ? static_cast<int>(lua_tointeger(L, 4)) : child->getTag();
    const bool hasNameArg = (top >= 4 && lua_type(L, 4) == LUA_TSTRING);
    const char* nameArg   = hasNameArg ? lua_tostring(L, 4) : nullptr;

    if (dynamic_cast<ax::ui::Layout*>(self) != nullptr) {
        attachChildPreservingIdentity(self, child, z, hasTagArg, tagArg, hasNameArg, nameArg);
        clampAddedWidgetHeaders(child, true);
        return 0;
    }

    
    if (child->getParent() == self) {
        self->reorderChild(child, z);
        if (hasTagArg) child->setTag(tagArg);
        if (hasNameArg && nameArg) child->setName(nameArg);
        return 0;
    }

    if (auto* existingCont = dynamic_cast<WidgetChildOriginContainer*>(child->getParent());
        existingCont && existingCont->getParent() == self) {
        self->reorderChild(existingCont, z);
        child->setLocalZOrder(z);
        if (hasTagArg) child->setTag(tagArg);
        if (hasNameArg && nameArg) child->setName(nameArg);
        existingCont->syncOriginWithParent();
        return 0;
    }

    if (auto* cont = WidgetChildOriginContainer::create()) {
        self->addChild(cont, z);
        cont->syncOriginWithParent();
        attachChildPreservingIdentity(cont, child, z, hasTagArg, tagArg, hasNameArg, nameArg);
    } else {
        attachChildPreservingIdentity(self, child, z, hasTagArg, tagArg, hasNameArg, nameArg);
    }
    clampAddedWidgetHeaders(child, true);
    return 0;
}

int hook_Widget_removeChild(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    auto* child = lb::getAxObject<ax::Node>(L, 2);
    if (!self || !child) return 0;
    const bool cleanup = (lua_gettop(L) >= 3 && lua_isboolean(L, 3)) ? (lua_toboolean(L, 3) != 0) : true;

    if (child->getParent() == self) {
        self->removeChild(child, cleanup);
    } else if (auto* sv = dynamic_cast<ax::ui::ScrollView*>(self);
               sv && sv->getInnerContainer() && child->getParent() == sv->getInnerContainer()) {
        self->removeChild(child, cleanup);
    } else if (auto* cont = dynamic_cast<WidgetChildOriginContainer*>(child->getParent());
               cont && cont->getParent() == self) {
        cont->removeChild(child, cleanup);
    } else if (auto* nCont = dynamic_cast<WidgetAddNodeOriginContainer*>(child->getParent());
               nCont && nCont->getParent() == self) {
        nCont->removeChild(child, cleanup);
    }
    return 0;
}

inline void sortWidgetLogicalChildren(ax::ui::Widget* self) {
    if (!self) return;
    self->sortAllChildren();
    if (auto* sv = dynamic_cast<ax::ui::ScrollView*>(self); sv && sv->getInnerContainer()) {
        sv->getInnerContainer()->sortAllChildren();
    }
}

int hook_Widget_removeChildByTag(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    if (!self || lua_type(L, 2) != LUA_TNUMBER) return 0;
    const int tag = static_cast<int>(lua_tointeger(L, 2));
    if (tag == ax::Node::INVALID_TAG) return 0;
    const bool cleanup = (lua_gettop(L) >= 3 && lua_isboolean(L, 3)) ? (lua_toboolean(L, 3) != 0) : true;

    sortWidgetLogicalChildren(self);
    const std::vector<ax::Node*> kidsSnap(self->getChildren().begin(), self->getChildren().end());
    for (ax::Node* ch : kidsSnap) {
        if (!ch) continue;
        if (auto* cont = dynamic_cast<WidgetChildOriginContainer*>(ch)) {
            if (ax::Node* found = cont->getChildByTag(tag)) {
                cont->removeChild(found, cleanup);
                return 0;
            }
        } else if (!isInternalOriginContainer(ch) && ch->getTag() == tag) {
            self->removeChild(ch, cleanup);
            return 0;
        }
    }
    return 0;
}

int hook_Widget_removeChildByName(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    const char* name = lua_tostring(L, 2);
    if (!self || !name || !*name) return 0;
    const bool cleanup = (lua_gettop(L) >= 3 && lua_isboolean(L, 3)) ? (lua_toboolean(L, 3) != 0) : true;

    sortWidgetLogicalChildren(self);
    const std::vector<ax::Node*> kidsSnap(self->getChildren().begin(), self->getChildren().end());
    for (ax::Node* ch : kidsSnap) {
        if (!ch) continue;
        if (auto* cont = dynamic_cast<WidgetChildOriginContainer*>(ch)) {
            if (ax::Node* found = cont->getChildByName(name)) {
                cont->removeChild(found, cleanup);
                return 0;
            }
        } else if (!isInternalOriginContainer(ch) && ch->getName() == name) {
            self->removeChild(ch, cleanup);
            return 0;
        }
    }
    return 0;
}

int hook_Widget_removeAllChildren(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    if (!self) return 0;
    const bool cleanup = (lua_gettop(L) >= 2 && lua_isboolean(L, 2)) ? (lua_toboolean(L, 2) != 0) : true;

    std::vector<WidgetChildOriginContainer*> containers;
    for (ax::Node* ch : self->getChildren()) {
        if (auto* cont = dynamic_cast<WidgetChildOriginContainer*>(ch)) {
            cont->retain();
            containers.push_back(cont);
        }
    }
    for (auto* cont : containers) {
        cont->removeAllChildrenWithCleanup(cleanup);
        cont->release();
    }
    self->removeAllChildrenWithCleanup(cleanup);
    return 0;
}

int hook_Widget_getChildByName(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    const char* name = lua_tostring(L, 2);
    if (!self || !name || !*name) { lua_pushnil(L); return 1; }
    sortWidgetLogicalChildren(self);
    for (ax::Node* ch : self->getChildren()) {
        if (!ch) continue;
        if (auto* cont = dynamic_cast<WidgetChildOriginContainer*>(ch)) {
            if (ax::Node* found = cont->getChildByName(name)) { pushAxObj(L, found); return 1; }
        } else if (!isInternalOriginContainer(ch) && ch->getName() == name) {
            pushAxObj(L, ch);
            return 1;
        }
    }
    lua_pushnil(L);
    return 1;
}

int hook_Widget_getChildByTag(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    if (!self || lua_type(L, 2) != LUA_TNUMBER) { lua_pushnil(L); return 1; }
    const int tag = static_cast<int>(lua_tointeger(L, 2));
    if (tag == ax::Node::INVALID_TAG) { lua_pushnil(L); return 1; }
    sortWidgetLogicalChildren(self);
    for (ax::Node* ch : self->getChildren()) {
        if (!ch) continue;
        if (auto* cont = dynamic_cast<WidgetChildOriginContainer*>(ch)) {
            if (ax::Node* found = cont->getChildByTag(tag)) { pushAxObj(L, found); return 1; }
        } else if (!isInternalOriginContainer(ch) && ch->getTag() == tag) {
            pushAxObj(L, ch);
            return 1;
        }
    }
    pushAxObj(L, findLiveNodeByTagInWidget(self, tag));
    return 1;
}

void collectFlattenedLogicalChildren(ax::Node* node, std::vector<ax::Node*>& flatKids) {
    if (!node) return;
    if (auto* w = dynamic_cast<ax::ui::Widget*>(node)) sortWidgetLogicalChildren(w);
    else node->sortAllChildren();

    flatKids.reserve(node->getChildren().size());
    for (ax::Node* ch : node->getChildren()) {
        if (!ch) continue;
        if (auto* cont = dynamic_cast<WidgetChildOriginContainer*>(ch)) {
            cont->sortAllChildren();
            for (ax::Node* inner : cont->getChildren()) {
                if (inner && inner->getParent() == cont) flatKids.push_back(inner);
            }
        } else if (!isInternalOriginContainer(ch)) {
            flatKids.push_back(ch);
        }
    }
}

int hook_Widget_getChildren(lua_State* L) {
    std::vector<ax::Node*> flatKids;
    collectFlattenedLogicalChildren(lb::getAxObject<ax::ui::Widget>(L, 1), flatKids);
    pushNodeListAsCompatArray(L, flatKids);
    return 1;
}

int hook_Widget_getChildrenCount(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Widget>(L, 1);
    lua_Integer total = 0;
    if (self) {
        for (ax::Node* ch : self->getChildren()) {
            if (!ch) continue;
            if (auto* cont = dynamic_cast<WidgetChildOriginContainer*>(ch)) {
                for (ax::Node* inner : cont->getChildren()) {
                    if (inner && inner->getParent() == cont) ++total;
                }
            } else if (!isInternalOriginContainer(ch)) {
                ++total;
            }
        }
    }
    lua_pushinteger(L, total);
    return 1;
}

int hook_Node_getChildren(lua_State* L) {
    std::vector<ax::Node*> flatKids;
    collectFlattenedLogicalChildren(lb::getAxObject<ax::Node>(L, 1), flatKids);
    pushNodeListAsCompatArray(L, flatKids);
    return 1;
}

int hook_Node_getParent(lua_State* L) {
    pushAxObj(L, unwrapLogicalParent(lb::getAxObject<ax::Node>(L, 1)));
    return 1;
}

int hook_Widget_getWidgetParent(lua_State* L) {
    pushAxObj(L, dynamic_cast<ax::ui::Widget*>(unwrapLogicalParent(lb::getAxObject<ax::ui::Widget>(L, 1))));
    return 1;
}

void migrateAddNodeChildToZ(ax::ui::Widget* wParent, WidgetAddNodeOriginContainer* nCont, ax::Node* child, int z) {
    if (auto* dstCont = getOrCreateAddNodeContainer(wParent, z); dstCont && dstCont != nCont) {
        const int savedTag = child->getTag();
        const std::string savedName(child->getName());
        child->retain();
        child->removeFromParentAndCleanup(false);
        dstCont->addChild(child, z, savedTag);
        if (!savedName.empty()) child->setName(savedName);
        child->release();
    }
}

int hook_Node_setLocalZOrder(lua_State* L) {
    auto* self = lb::getAxObject<ax::Node>(L, 1);
    if (!self || lua_type(L, 2) != LUA_TNUMBER) return 0;
    const int z = static_cast<int>(lua_tointeger(L, 2));
    self->setLocalZOrder(z);
    if (auto* cCont = dynamic_cast<WidgetChildOriginContainer*>(self->getParent())) {
        if (cCont->getChildrenCount() <= 1) {
            if (ax::Node* realParent = cCont->getParent()) realParent->reorderChild(cCont, z);
            else cCont->setLocalZOrder(z);
        }
    } else if (auto* nCont = dynamic_cast<WidgetAddNodeOriginContainer*>(self->getParent())) {
        if (nCont->getChildrenCount() <= 1) {
            nCont->setLocalZOrder(z);
        } else if (auto* wParent = dynamic_cast<ax::ui::Widget*>(nCont->getParent())) {
            migrateAddNodeChildToZ(wParent, nCont, self, z);
        }
    }
    return 0;
}

int hook_Node_reorderChild(lua_State* L) {
    auto* self = lb::getAxObject<ax::Node>(L, 1);
    auto* child = lb::getAxObject<ax::Node>(L, 2);
    if (!self || !child || lua_type(L, 3) != LUA_TNUMBER) return 0;
    const int z = static_cast<int>(lua_tointeger(L, 3));

    if (child->getParent() == self) {
        self->reorderChild(child, z);
    } else if (auto* sv = dynamic_cast<ax::ui::ScrollView*>(self);
               sv && sv->getInnerContainer() && child->getParent() == sv->getInnerContainer()) {
        sv->getInnerContainer()->reorderChild(child, z);
    } else if (auto* cCont = dynamic_cast<WidgetChildOriginContainer*>(child->getParent());
               cCont && cCont->getParent() == self) {
        self->reorderChild(cCont, z);
        child->setLocalZOrder(z);
    } else if (auto* nCont = dynamic_cast<WidgetAddNodeOriginContainer*>(child->getParent());
               nCont && nCont->getParent() == self) {
        child->setLocalZOrder(z);
        if (nCont->getChildrenCount() <= 1) {
            nCont->setLocalZOrder(z);
        } else if (auto* wSelf = dynamic_cast<ax::ui::Widget*>(self)) {
            migrateAddNodeChildToZ(wSelf, nCont, child, z);
        }
    }
    return 0;
}

int hook_Node_removeFromParentAndCleanup(lua_State* L) {
    auto* self = lb::getAxObject<ax::Node>(L, 1);
    if (!self) return 0;
    const bool cleanup = (lua_gettop(L) >= 2 && lua_isboolean(L, 2)) ? (lua_toboolean(L, 2) != 0) : true;
    self->removeFromParentAndCleanup(cleanup);
    return 0;
}

int hook_Helper_seekWidgetByName(lua_State* L) {
    const int base = lb::firstArgIndex(L);
    auto* root = lb::getAxObject<ax::ui::Widget>(L, base);
    const char* name = lua_tostring(L, base + 1);
    if (!root || !name || !*name) { lua_pushnil(L); return 1; }
    ax::ui::Widget* found = ax::ui::Helper::seekWidgetByName(root, name);
    if (found && isInternalOriginContainer(found)) found = nullptr;
    pushAxObj(L, found);
    return 1;
}

int hook_Helper_seekWidgetByTag(lua_State* L) {
    const int base = lb::firstArgIndex(L);
    auto* root = lb::getAxObject<ax::ui::Widget>(L, base);
    if (!root || lua_type(L, base + 1) != LUA_TNUMBER) { lua_pushnil(L); return 1; }
    const int tag = static_cast<int>(lua_tointeger(L, base + 1));
    if (tag == ax::Node::INVALID_TAG) { lua_pushnil(L); return 1; }
    ax::ui::Widget* found = ax::ui::Helper::seekWidgetByTag(root, tag);
    if (found && isInternalOriginContainer(found)) found = nullptr;
    pushAxObj(L, found);
    return 1;
}

bool isResolvedWidgetTexValid(const std::string& path, ax::ui::Widget::TextureResType rt) {
    if (path.empty()) return false;
    if (rt == ax::ui::Widget::TextureResType::PLIST) {
        auto* sfc = ax::SpriteFrameCache::getInstance();
        return sfc && sfc->getSpriteFrameByName(path) != nullptr;
    }
    auto* fu = ax::FileUtils::getInstance();
    return fu && fu->isFileExist(path);
}

void preparePlaceholderIgnoreSizeForTexLoad(ax::ui::Widget* w) {
    if (!w || w->getCallbackType() != "pb_placeholder_ignore_size") return;
    w->setCallbackType("");
    bool isScale9 = false;
    if (auto* iv = dynamic_cast<ax::ui::ImageView*>(w)) isScale9 = iv->isScale9Enabled();
    else if (auto* btn = dynamic_cast<ax::ui::Button*>(w)) isScale9 = btn->isScale9Enabled();
    if (!isScale9) w->ignoreContentAdaptWithSize(true);
}

void reanchorNonLayoutPbChildrenAfterResize(ax::ui::Widget* w,
                                                   bool isNonLayout,
                                                   const ax::Vec2& oldAnchorPts) {
    if (!w || !isNonLayout) return;
    const ax::Vec2 delta = w->getAnchorPointInPoints() - oldAnchorPts;
    if (std::abs(delta.x) <= 0.01f && std::abs(delta.y) <= 0.01f) return;
    for (ax::Node* childNode : w->getChildren()) {
        if (auto* wChild = dynamic_cast<ax::ui::Widget*>(childNode)) {
            if (auto* origCont = dynamic_cast<WidgetChildOriginContainer*>(wChild)) {
                origCont->syncOriginWithParent();
            } else if (!isInternalOriginContainer(wChild) &&
                       wChild->getPositionType() != ax::ui::Widget::PositionType::PERCENT) {
                wChild->setPosition(wChild->getPosition() + delta);
            }
        }
    }
}


} // namespace gclient::bindings::lh_detail
