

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

using gclient::bindings::doesAnyVariantExist;
using gclient::bindings::resolveVietnameseTtfPath;
using gclient::bindings::resolveWidgetTexArg;
using gclient::bindings::tryMatchSpriteFrameKey;

int hook_Widget_ignoreContentAdaptWithSize(lua_State* L) {
    if (auto* self = lb::getAxObject<ax::ui::Widget>(L, 1)) {
        if (self->getCallbackType() == "pb_placeholder_ignore_size") self->setCallbackType("");
        self->ignoreContentAdaptWithSize(lb::optBool(L, 2, true));
    }
    return 0;
}

template <typename WidgetT, typename CallFn>
int hookWidgetLoadTexImpl(lua_State* L, CallFn&& call, bool trackNormalVisual = true) {
    auto* self = lb::getAxObject<WidgetT>(L, 1);
    const char* raw = lua_tostring(L, 2);
    if (!self) return 0;
    if (!raw || !*raw) {
        if (trackNormalVisual) gclient::diagnostics::UiDevToolsServer::clearMissingNodeVisual(self);
        return 0;
    }
    std::string path;
    const auto rt = resolveWidgetTexArg(raw, static_cast<int>(lua_tointeger(L, 3)), lua_isnumber(L, 3) != 0, path);
    if (!path.empty()) {
        if (isResolvedWidgetTexValid(path, rt)) {
            if (trackNormalVisual) gclient::diagnostics::UiDevToolsServer::clearMissingNodeVisual(self);
            const bool isNonLayout = trackNormalVisual && (dynamic_cast<ax::ui::Layout*>(self) == nullptr);
            const ax::Vec2 oldAnchorPts = isNonLayout ? self->getAnchorPointInPoints() : ax::Vec2::ZERO;
            if (trackNormalVisual) preparePlaceholderIgnoreSizeForTexLoad(self);
            if (rt == ax::ui::Widget::TextureResType::LOCAL && gclient::perf::isOpaqueJpgPath(path)) {
                if (auto* dir = ax::Director::getInstance()) {
                    (void)gclient::compat::AddImageWithOpaqueJpgRgb565(dir->getTextureCache(), path);
                }
            }
            call(self, path, rt);
            if (isNonLayout) reanchorNonLayoutPbChildrenAfterResize(self, true, oldAnchorPts);
        } else if (trackNormalVisual) {
            gclient::diagnostics::UiDevToolsServer::tagMissingNodeVisual(
                self,
                (rt == ax::ui::Widget::TextureResType::PLIST) ? "widget_plist_frame" : "widget_local_tex",
                raw);
        }
    }
    return 0;
}

int hook_ImageView_create(lua_State* L) {
    if (lua_isfunction(L, lua_upvalueindex(1))) {
        const int nArgs = lua_gettop(L);
        const int nRet  = callOriginalMethod(L);
        if (nRet >= 1) {
            if (auto* iv = lb::getAxObject<ax::ui::ImageView>(L, -1);
                iv && nArgs <= 1 && iv->getRenderFile().file.empty()) {
                initScale9WithTransparent2x2(dynamic_cast<ax::ui::Scale9Sprite*>(iv->getVirtualRenderer()));
            }
        }
        return nRet;
    }
    auto* iv = ax::ui::ImageView::create();
    if (iv) initScale9WithTransparent2x2(dynamic_cast<ax::ui::Scale9Sprite*>(iv->getVirtualRenderer()));
    pushAxObj(L, iv, "axui.ImageView");
    return 1;
}

int hook_Button_create(lua_State* L) {
    if (lua_isfunction(L, lua_upvalueindex(1))) {
        const int nArgs = lua_gettop(L);
        const int nRet  = callOriginalMethod(L);
        if (nRet >= 1) {
            if (auto* btn = lb::getAxObject<ax::ui::Button>(L, -1);
                btn && nArgs <= 1 && btn->getNormalFile().file.empty()) {
                initScale9WithTransparent2x2(btn->getRendererNormal());
                initScale9WithTransparent2x2(btn->getRendererClicked());
                initScale9WithTransparent2x2(btn->getRendererDisabled());
            }
        }
        return nRet;
    }
    auto* btn = ax::ui::Button::create();
    if (btn) {
        initScale9WithTransparent2x2(btn->getRendererNormal());
        initScale9WithTransparent2x2(btn->getRendererClicked());
        initScale9WithTransparent2x2(btn->getRendererDisabled());
    }
    pushAxObj(L, btn, "axui.Button");
    return 1;
}

void syncListViewLayoutIfNonEmpty(ax::ui::ListView* lv) {
    if (lv && !lv->getItems().empty()) {
        lv->requestDoLayout();
        lv->doLayout();
    }
}

int hook_ListView_syncLayoutAndForward(lua_State* L) {
    if (auto* lv = lb::getAxObject<ax::ui::ListView>(L, 1); lv && !lv->getItems().empty()) {
        gclient::diagnostics::InFlightTracker::ScopedGuard uiGuard(
            gclient::diagnostics::InFlightChannel::UiAnim);
        return lb::preserveArgsAroundReentryAndForward(
            L,
            [lv]() {
                lv->retain();
                syncListViewLayoutIfNonEmpty(lv);
                lv->release();
            },
            &callOriginalMethod);
    }
    return callOriginalMethod(L);
}

int hook_ListView_refreshView(lua_State* L) {
    syncListViewLayoutIfNonEmpty(lb::getAxObject<ax::ui::ListView>(L, 1));
    return 0;
}

int hook_ImageView_loadTexture(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::ImageView>(L, 1);
    const bool prevFlipX = getImageViewFlipState<false>(self);
    const bool prevFlipY = getImageViewFlipState<true>(self);
    const int rc = hookWidgetLoadTexImpl<ax::ui::ImageView>(
        L, [](auto* s, const std::string& p, auto rt) { s->loadTexture(p, rt); });
    if (self) {
        if (prevFlipX) applyImageViewFlipState<false>(self, true);
        if (prevFlipY) applyImageViewFlipState<true>(self, true);
        gclient::assets::PbGuiLoader::ClampTopLeftHeaderTitleClearOfBackButton(self);
    }
    return rc;
}

template <bool IsY>
int hook_ImageView_setFlip(lua_State* L) {
    if (auto* self = lb::getAxObject<ax::ui::ImageView>(L, 1)) {
        applyImageViewFlipState<IsY>(self, lua_toboolean(L, 2) != 0);
    }
    return 0;
}

template <bool IsY>
int hook_ImageView_isFlip(lua_State* L) {
    lua_pushboolean(L, getImageViewFlipState<IsY>(lb::getAxObject<ax::ui::ImageView>(L, 1)) ? 1 : 0);
    return 1;
}

template int hook_ImageView_setFlip<false>(lua_State* L);
template int hook_ImageView_setFlip<true>(lua_State* L);
template int hook_ImageView_isFlip<false>(lua_State* L);
template int hook_ImageView_isFlip<true>(lua_State* L);

int hook_ImageView_setTextureRect(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::ImageView>(L, 1);
    ax::Rect rect;
    if (!self || !readLuaRect(L, 2, rect)) return 0;
    if (rect.size.width <= 0.0f || rect.size.height <= 0.0f) return 0;
    if (self->isScale9Enabled()) self->setScale9Enabled(false);
    auto* s9 = dynamic_cast<ax::ui::Scale9Sprite*>(self->getVirtualRenderer());
    auto* sp = s9 ? s9->getSprite() : dynamic_cast<ax::Sprite*>(self->getVirtualRenderer());
    if (sp && sp->getTexture()) {
        if (auto* sf = ax::SpriteFrame::createWithTexture(sp->getTexture(), rect)) {
            struct ImageViewTexAccess : public ax::ui::ImageView {
                static void applyCroppedFrame(ax::ui::ImageView* iv, ax::SpriteFrame* frame) {
                    auto* acc = static_cast<ImageViewTexAccess*>(iv);
                    acc->_imageRenderer->initWithSpriteFrame(frame);
                    acc->setupTexture();
                }
            };
            ImageViewTexAccess::applyCroppedFrame(self, sf);
        }
    }
    return 0;
}

int hook_CreatePlainBatchNode(lua_State* L) {
    pushAxObj(L, ax::Node::create(), "ax.Node");
    return 1;
}

int hook_SpriteBatchNode_addChild(lua_State* L) {
    auto* self = lb::getAxObject<ax::SpriteBatchNode>(L, 1);
    auto* child = lb::getAxObject<ax::Node>(L, 2);
    if (!self || !child) return 0;
    const int zOrder = lua_isnumber(L, 3) ? static_cast<int>(lua_tointeger(L, 3)) : child->getLocalZOrder();
    const int tag = lua_isnumber(L, 4) ? static_cast<int>(lua_tointeger(L, 4)) : child->getTag();

    auto* sp = dynamic_cast<ax::Sprite*>(child);
    auto* batchTex = self->getTexture();
    if (sp && sp->getTexture() && sp->getTexture()->getBackendTexture() != nullptr) {
        if (batchTex && sp->getTexture()->getBackendTexture() == batchTex->getBackendTexture()) {
            self->addChild(sp, zOrder, tag);
            return 0;
        }
        if (self->getChildren().empty()) {
            self->setTexture(sp->getTexture());
            self->addChild(sp, zOrder, tag);
            return 0;
        }
        cocos2d::CCLog("[SpriteBatchNode] drop mismatched child tex=%p batchTex=%p children=%zu",
                       (void*)sp->getTexture(), (void*)batchTex, (size_t)self->getChildren().size());
    } else {
        cocos2d::CCLog("[SpriteBatchNode] drop non-sprite or null-tex child sp=%p spTex=%p batchTex=%p",
                       (void*)sp, (void*)(sp ? sp->getTexture() : nullptr), (void*)batchTex);
    }
    return 0;
}

int hook_SpriteBatchNode_removeChild(lua_State* L) {
    auto* self = lb::getAxObject<ax::SpriteBatchNode>(L, 1);
    auto* child = lb::getAxObject<ax::Node>(L, 2);
    if (!self || !child) return 0;
    const bool cleanup = (lua_gettop(L) >= 3) ? lb::optBool(L, 3, true) : true;
    auto* sp = dynamic_cast<ax::Sprite*>(child);
    if (sp && sp->getBatchNode() == self) self->removeChild(sp, cleanup);
    else self->ax::Node::removeChild(child, cleanup);
    return 0;
}

int hook_LoadingBar_loadTexture(lua_State* L) {
    return hookWidgetLoadTexImpl<ax::ui::LoadingBar>(L, [](auto* s, const std::string& p, auto rt) { s->loadTexture(p, rt); });
}
int hook_Layout_setBackGroundImage(lua_State* L) {
    return hookWidgetLoadTexImpl<ax::ui::Layout>(L, [](auto* s, const std::string& p, auto rt) { s->setBackGroundImage(p, rt); });
}
int hook_Button_loadTextureNormal(lua_State* L) {
    return hookWidgetLoadTexImpl<ax::ui::Button>(L, [](auto* s, const std::string& p, auto rt) { s->loadTextureNormal(p, rt); });
}
int hook_Button_loadTexturePressed(lua_State* L) {
    return hookWidgetLoadTexImpl<ax::ui::Button>(L, [](auto* s, const std::string& p, auto rt) { s->loadTexturePressed(p, rt); }, false);
}
int hook_Button_loadTextureDisabled(lua_State* L) {
    return hookWidgetLoadTexImpl<ax::ui::Button>(L, [](auto* s, const std::string& p, auto rt) { s->loadTextureDisabled(p, rt); }, false);
}

int hook_Button_loadTextures(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Button>(L, 1);
    if (!self) return 0;
    const bool hasType = lua_isnumber(L, 5) != 0;
    const int expType = static_cast<int>(lua_tointeger(L, 5));
    auto applySlot = [&](int argIdx, bool trackNormal, auto&& call) {
        if (const char* raw = lua_tostring(L, argIdx); raw && *raw) {
            std::string path;
            const auto rt = resolveWidgetTexArg(raw, expType, hasType, path);
            if (!path.empty()) {
                if (isResolvedWidgetTexValid(path, rt)) {
                    if (trackNormal) gclient::diagnostics::UiDevToolsServer::clearMissingNodeVisual(self);
                    const ax::Vec2 oldAnchorPts = trackNormal ? self->getAnchorPointInPoints() : ax::Vec2::ZERO;
                    if (trackNormal) preparePlaceholderIgnoreSizeForTexLoad(self);
                    call(path, rt);
                    if (trackNormal) reanchorNonLayoutPbChildrenAfterResize(self, true, oldAnchorPts);
                } else if (trackNormal) {
                    gclient::diagnostics::UiDevToolsServer::tagMissingNodeVisual(
                        self,
                        (rt == ax::ui::Widget::TextureResType::PLIST) ? "widget_plist_frame" : "widget_local_tex",
                        raw);
                }
            }
        }
    };
    applySlot(2, true,  [&](const std::string& p, auto rt) { self->loadTextureNormal(p, rt); });
    applySlot(3, false, [&](const std::string& p, auto rt) { self->loadTexturePressed(p, rt); });
    applySlot(4, false, [&](const std::string& p, auto rt) { self->loadTextureDisabled(p, rt); });
    return 0;
}

void readStrokeColorAndSize(lua_State* L, ax::Color4B& outColor, int& outSize) {
    ax::Color3B c = ax::Color3B::BLACK;
    readLuaColor3B(L, 2, c);
    outColor = ax::Color4B(c.r, c.g, c.b, 255);
    outSize = lua_isnumber(L, 3) ? (std::max)(1, static_cast<int>(std::round(lua_tonumber(L, 3)))) : 2;
}

template <typename NodeT>
int hookEnableOutline(lua_State* L) {
    if (auto* self = lb::getAxObject<NodeT>(L, 1)) {
        ax::Color4B color;
        int sz = 2;
        readStrokeColorAndSize(L, color, sz);
        self->enableOutline(color, sz);
    }
    return 0;
}

template <typename NodeT>
int hookDisableOutline(lua_State* L) {
    if (auto* self = lb::getAxObject<NodeT>(L, 1)) self->disableEffect(ax::LabelEffect::OUTLINE);
    return 0;
}

template int hookEnableOutline<ax::Label>(lua_State* L);
template int hookDisableOutline<ax::Label>(lua_State* L);
template int hookEnableOutline<ax::ui::Text>(lua_State* L);
template int hookDisableOutline<ax::ui::Text>(lua_State* L);

int hook_Button_enableTitleStroke(lua_State* L) {
    if (auto* self = lb::getAxObject<ax::ui::Button>(L, 1)) {
        if (auto* tr = self->getTitleRenderer()) {
            ax::Color4B color;
            int sz = 2;
            readStrokeColorAndSize(L, color, sz);
            tr->enableOutline(color, sz);
        }
    }
    return 0;
}

int hook_Button_disableTitleStroke(lua_State* L) {
    if (auto* self = lb::getAxObject<ax::ui::Button>(L, 1)) {
        if (auto* tr = self->getTitleRenderer()) tr->disableEffect(ax::LabelEffect::OUTLINE);
    }
    return 0;
}

int hook_Button_setTitleOffsetPosition(lua_State* L) {
    if (auto* self = lb::getAxObject<ax::ui::Button>(L, 1)) {
        if (auto* tr = self->getTitleRenderer()) {
            ax::Vec2 delta(0.0f, 0.0f);
            if (!readLuaVec2(L, 2, delta)) {
                delta.x = static_cast<float>(lua_tonumber(L, 2));
                delta.y = static_cast<float>(lua_tonumber(L, 3));
            }
            tr->setPosition(tr->getPositionX() + delta.x, tr->getPositionY() + delta.y);
        }
    }
    return 0;
}

int hook_Button_setTitleOffsetY(lua_State* L) {
    if (auto* self = lb::getAxObject<ax::ui::Button>(L, 1)) {
        if (auto* tr = self->getTitleRenderer()) {
            tr->setPositionY(tr->getPositionY() + static_cast<float>(lua_tonumber(L, 2)));
        }
    }
    return 0;
}

const char* resolveCanonicalToluaTypeName(std::string_view rawName) noexcept {
    struct TypeAlias { std::string_view legacy; const char* canonical; };
    static constexpr TypeAlias kAliases[] = {
        {"Widget", "axui.Widget"}, {"UIWidget", "axui.Widget"},
        {"Layout", "axui.Layout"}, {"UILayout", "axui.Layout"}, {"Panel", "axui.Layout"}, {"UIPanel", "axui.Layout"},
        {"Button", "axui.Button"}, {"UIButton", "axui.Button"}, {"TextButton", "axui.Button"},
        {"CheckBox", "axui.CheckBox"}, {"UICheckBox", "axui.CheckBox"},
        {"ImageView", "axui.ImageView"}, {"UIImageView", "axui.ImageView"},
        {"LoadingBar", "axui.LoadingBar"}, {"UILoadingBar", "axui.LoadingBar"},
        {"Slider", "axui.Slider"}, {"UISlider", "axui.Slider"},
        {"TextField", "axui.TextField"}, {"UITextField", "axui.TextField"},
        {"ScrollView", "axui.ScrollView"}, {"UIScrollView", "axui.ScrollView"}, {"DragPanel", "axui.ScrollView"},
        {"ListView", "axui.ListView"}, {"UIListView", "axui.ListView"},
        {"PageView", "axui.PageView"}, {"UIPageView", "axui.PageView"},
        {"Label", "axui.Text"}, {"UILabel", "axui.Text"}, {"Text", "axui.Text"}, {"TextArea", "axui.Text"},
        {"LabelAtlas", "axui.TextAtlas"}, {"UILabelAtlas", "axui.TextAtlas"}, {"TextAtlas", "axui.TextAtlas"},
        {"LabelBMFont", "axui.TextBMFont"}, {"UILabelBMFont", "axui.TextBMFont"}, {"TextBMFont", "axui.TextBMFont"},
        {"RichText", "RichText"}, {"UIRichText", "RichText"},
        {"CCScale9Sprite", "axui.Scale9Sprite"}, {"Scale9Sprite", "axui.Scale9Sprite"},
        {"CCEditBox", "axui.EditBox"}, {"EditBox", "axui.EditBox"},
        {"CCLabelTTF", "ax.Label"}, {"CCLabelBMFont", "ax.Label"},
        {"CCNode", "ax.Node"}, {"Node", "ax.Node"}, {"CCNodeRGBA", "ax.Node"},
        {"CCLayer", "ax.Layer"}, {"Layer", "ax.Layer"}, {"CCLayerRGBA", "ax.Layer"},
        {"CCLayerColor", "ax.LayerColor"}, {"CCLayerGradient", "ax.LayerGradient"},
        {"CCScene", "ax.Scene"}, {"Scene", "ax.Scene"},
        {"CCSprite", "ax.Sprite"}, {"Sprite", "ax.Sprite"},
        {"CCSpriteBatchNode", "ax.SpriteBatchNode"}, {"SpriteBatchNode", "ax.SpriteBatchNode"},
        {"CCProgressTimer", "ax.ProgressTimer"}, {"CCClippingNode", "ax.ClippingNode"},
        {"CCTMXTiledMap", "ax.TMXTiledMap"}, {"CCParticleSystemQuad", "ax.ParticleSystemQuad"},
        {"CCArmature", "ccs.Armature"}, {"Armature", "ccs.Armature"},
        {"CCArmatureAnimation", "ccs.ArmatureAnimation"}, {"ArmatureAnimation", "ccs.ArmatureAnimation"},
        {"CCBone", "ccs.Bone"}, {"Bone", "ccs.Bone"},
        {"CCSkin", "ccs.Skin"}, {"Skin", "ccs.Skin"},
        {"CCBatchNode", "ccs.BatchNode"}, {"BatchNode", "ccs.BatchNode"},
        {"UILayer", "TouchGroup"},
    };
    for (const auto& entry : kAliases) {
        if (entry.legacy == rawName) return entry.canonical;
    }
    return nullptr;
}

int hook_tolua_cast(lua_State* L) {
    if (lua_isnil(L, 1)) { lua_pushnil(L); return 1; }
    if (lua_type(L, 1) != LUA_TUSERDATA) { lua_pushvalue(L, 1); return 1; }
    void* ptr = tolua_tousertype(L, 1, nullptr);
    if (!ptr) { lua_pushnil(L); return 1; }
    const char* rawTarget = lua_tostring(L, 2);
    if (!rawTarget || !*rawTarget || rawTarget[0] == '<') { lua_pushvalue(L, 1); return 1; }

    const char* mapped = resolveCanonicalToluaTypeName(rawTarget);
    const char* target = mapped ? mapped : rawTarget;

    luaL_getmetatable(L, target);
    if (!lua_istable(L, -1)) {
        lua_pop(L, 1);
        if (target != rawTarget) {
            target = rawTarget;
            luaL_getmetatable(L, target);
            if (!lua_istable(L, -1)) { lua_pop(L, 1); lua_pushvalue(L, 1); return 1; }
            lua_pop(L, 1);
        } else {
            lua_pushvalue(L, 1);
            return 1;
        }
    } else {
        lua_pop(L, 1);
    }

    tolua_Error objErr{};
    const bool isAxObj =
        (tolua_isusertype(L, 1, "ax.Object", 0, &objErr) != 0) ||
        (tolua_isusertype(L, 1, "ax.Node", 0, &objErr) != 0) ||
        (tolua_isusertype(L, 1, "CCObject", 0, &objErr) != 0) ||
        (tolua_isusertype(L, 1, "CCNode", 0, &objErr) != 0);
    if (!isAxObj) { lua_pushvalue(L, 1); return 1; }

    auto* axObj = static_cast<ax::Object*>(ptr);
    const std::string_view tview(target);
    if ((tview == "axui.Scale9Sprite" && !dynamic_cast<ax::ui::Scale9Sprite*>(axObj)) ||
        (tview != "axui.Scale9Sprite" && tview.starts_with("axui.") && !dynamic_cast<ax::ui::Widget*>(axObj)) ||
        (tview == "RichText" && !dynamic_cast<ax::ui::RichText*>(axObj)) ||
        (tview == "ax.SpriteBatchNode" && !dynamic_cast<ax::SpriteBatchNode*>(axObj))) {
        lua_pushvalue(L, 1);
        return 1;
    }

    const int topBefore = lua_gettop(L);
    tolua_pushusertype(L, ptr, target);
    if (lua_gettop(L) <= topBefore || !lua_isuserdata(L, -1)) {
        lua_settop(L, topBefore);
        lua_pushvalue(L, 1);
    }
    return 1;
}

int hook_Text_enableShadow(lua_State* L) {
    if (auto* self = lb::getAxObject<ax::ui::Text>(L, 1)) {
        ax::Color3B c = ax::Color3B::BLACK;
        readLuaColor3B(L, 2, c);
        ax::Vec2 offset(2.0f, -2.0f);
        readLuaVec2(L, 3, offset);
        self->enableShadow(ax::Color4B(c.r, c.g, c.b, 255), offset);
    }
    return 0;
}

int hook_Text_create(lua_State* L) {
    if (lua_isfunction(L, lua_upvalueindex(1))) {
        const int nret = callOriginalMethod(L);
        if (nret >= 1) ensureWordWrapOnText(lb::getAxObject<ax::ui::Text>(L, -1));
        return nret;
    }
    auto* txt = ax::ui::Text::create();
    ensureWordWrapOnText(txt);
    pushAxObj(L, txt, "axui.Text");
    return 1;
}

int hook_Text_setStringAndClamp(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Text>(L, 1);
    if (!self) return 0;
    const char* raw = lua_isnoneornil(L, 2) ? "" : lua_tostring(L, 2);
    self->setString(gclient::assets::PbGuiLoader::NormalizeVietnameseUiText(raw ? raw : ""));
    ensureWordWrapOnText(self);
    gclient::assets::PbGuiLoader::ClampTopLeftHeaderTitleClearOfBackButton(self);
    return 0;
}

int hook_Text_forwardAndWordWrap(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::Text>(L, 1);
    const int nret = callOriginalMethod(L);
    ensureWordWrapOnText(self);
    return nret;
}

int hook_Label_createAndWordWrap(lua_State* L) {
    const int nret = callOriginalMethod(L);
    if (nret >= 1) {
        if (auto* lbl = lb::getAxObject<ax::Label>(L, -1)) lbl->setLineBreakWithoutSpace(false);
    }
    return nret;
}

int hook_Label_forwardAndWordWrap(lua_State* L) {
    auto* self = lb::getAxObject<ax::Label>(L, 1);
    const int nret = callOriginalMethod(L);
    if (self) self->setLineBreakWithoutSpace(false);
    return nret;
}

int hook_Node_addChild(lua_State* L) {
    if (lb::getAxObject<ax::ui::Widget>(L, 1) != nullptr) return hook_Widget_addChild(L);
    if (lb::getAxObject<ax::SpriteBatchNode>(L, 1) != nullptr) return hook_SpriteBatchNode_addChild(L);

    auto* self  = lb::getAxObject<ax::Node>(L, 1);
    auto* child = lb::getAxObject<ax::Node>(L, 2);
    if (!self || !child || child == self) {
        if (self && !child) {
            gclient::diagnostics::CrashAndTelemetry::log(
                gclient::diagnostics::LogLevel::Warn, "LuaHelpers",
                "Node:addChild ignored nil/invalid child on '%s'", self->getName().data());
        }
        return 0;
    }
    const int top         = lua_gettop(L);
    const int z           = (top >= 3 && lua_type(L, 3) == LUA_TNUMBER)
        ? static_cast<int>(lua_tointeger(L, 3)) : child->getLocalZOrder();
    const bool hasTagArg  = (top >= 4 && lua_type(L, 4) == LUA_TNUMBER);
    const int tagArg      = hasTagArg ? static_cast<int>(lua_tointeger(L, 4)) : child->getTag();
    const bool hasNameArg = (top >= 4 && lua_type(L, 4) == LUA_TSTRING);
    const char* nameArg   = hasNameArg ? lua_tostring(L, 4) : nullptr;

    attachChildPreservingIdentity(self, child, z, hasTagArg, tagArg, hasNameArg, nameArg);
    clampAddedWidgetHeaders(child, false);
    return 0;
}

int hook_Node_removeChild(lua_State* L) {
    if (lb::getAxObject<ax::ui::Widget>(L, 1) != nullptr) return hook_Widget_removeChild(L);
    if (lb::getAxObject<ax::SpriteBatchNode>(L, 1) != nullptr) return hook_SpriteBatchNode_removeChild(L);

    auto* self  = lb::getAxObject<ax::Node>(L, 1);
    auto* child = lb::getAxObject<ax::Node>(L, 2);
    if (!self || !child) return 0;
    const bool cleanup = (lua_gettop(L) >= 3 && lua_isboolean(L, 3)) ? (lua_toboolean(L, 3) != 0) : true;
    if (child->getParent() == self) self->removeChild(child, cleanup);
    return 0;
}

void applyCompatShaderToNode(ax::Node* node, bool isGray, int depth = 0) {
    if (!node || depth > 5) return;
    if (auto* btn = dynamic_cast<ax::ui::Button*>(node)) {
        for (ax::Node* r : {static_cast<ax::Node*>(btn->getRendererNormal()),
                            static_cast<ax::Node*>(btn->getRendererClicked()),
                            static_cast<ax::Node*>(btn->getRendererDisabled()),
                            static_cast<ax::Node*>(btn->getTitleRenderer())}) {
            if (r) applyCompatShaderToNode(r, isGray, depth + 1);
        }
        return;
    }

    ax::Node* target = node;
    if (auto* w = dynamic_cast<ax::ui::Widget*>(node)) {
        if (auto* vr = w->getVirtualRenderer(); vr && vr != node) target = vr;
    }

    const auto prog = isGray ? ax::backend::ProgramType::GRAY_SCALE
                             : ax::backend::ProgramType::POSITION_TEXTURE_COLOR;
    if (auto* s9 = dynamic_cast<ax::ui::Scale9Sprite*>(target)) {
        s9->setState(isGray ? ax::ui::Scale9Sprite::State::GRAY : ax::ui::Scale9Sprite::State::NORMAL);
    } else if (auto* sp = dynamic_cast<ax::Sprite*>(target)) {
        sp->setProgramState(prog);
    } else if (auto* bone = dynamic_cast<cocostudio::Bone*>(target)) {
        if (auto* disp = bone->getDisplayRenderNode(); disp && disp != target) {
            applyCompatShaderToNode(disp, isGray, depth + 1);
        }
        for (ax::Node* child : bone->getChildren()) {
            if (child && child != target) applyCompatShaderToNode(child, isGray, depth + 1);
        }
    } else if (auto* arm = dynamic_cast<cocostudio::Armature*>(target)) {
        for (const auto& [_, childBone] : arm->getBoneDic()) {
            if (childBone) applyCompatShaderToNode(childBone, isGray, depth + 1);
        }
    } else if (auto* skel = dynamic_cast<spine::SkeletonRenderer*>(target)) {
        skel->setProgramState(prog);
    }
}

int hook_Node_setShaderWithVertexShaderByteArray(lua_State* L) {
    if (auto* node = lb::getAxObject<ax::Node>(L, 1)) {
        const std::string_view fsrc(lua_tostring(L, 3) ? lua_tostring(L, 3) : "");
        const bool isGray = (fsrc == "GRAY") ||
            gclient::common::containsAnySubstring(fsrc, {"0.2126", "0.7152", "0.299", "0.189"});
        applyCompatShaderToNode(node, isGray, 0);
    }
    if (lua_gettop(L) >= 1) {
        lua_pushvalue(L, 1);
        return 1;
    }
    return 0;
}

int hook_Node_getTextHeight(lua_State* L) {
    if (auto* txt = lb::getAxObject<ax::ui::Text>(L, 1)) {
        lua_pushnumber(L, txt->getVirtualRendererSize().height);
        return 1;
    }
    if (auto* rt = lb::getAxObject<ax::ui::RichText>(L, 1)) {
        if (!rt->isIgnoreContentAdaptWithSize()) {
            const ax::Vec2 sz = rt->getContentSize();
            if (!(sz.width >= 40.0f)) {
                rt->setContentSize(ax::Vec2(40.0f, std::isfinite(sz.height) ? (std::max)(0.0f, sz.height) : 0.0f));
            }
        }
        rt->formatText();
        lua_pushnumber(L, rt->getContentSize().height);
        return 1;
    }
    if (auto* n = lb::getAxObject<ax::Node>(L, 1)) {
        lua_pushnumber(L, n->getContentSize().height);
        return 1;
    }
    lua_pushnumber(L, 0.0);
    return 1;
}

void readRichElemCommonArgs(lua_State* L, int& outTag, ax::Color3B& outColor, uint8_t& outOpacity) {
    outTag = static_cast<int>(lua_tointeger(L, 2));
    outColor = ax::Color3B::WHITE;
    readLuaColor3B(L, 3, outColor);
    outOpacity = lua_isnumber(L, 4)
        ? static_cast<uint8_t>(std::clamp<int>(static_cast<int>(lua_tointeger(L, 4)), 0, 255))
        : 255;
}

int lua_RichElementText_create(lua_State* L) {
    int tag = 0; ax::Color3B color; uint8_t opacity = 255;
    readRichElemCommonArgs(L, tag, color, opacity);
    const char* text = lua_tostring(L, 5);
    const char* font = lua_tostring(L, 6);
    const std::string rawFont = (font && *font) ? font : "";
    std::string resolvedFont = resolveVietnameseTtfPath(rawFont);
    if (resolvedFont.empty()) resolvedFont = rawFont.empty() ? "Arial" : rawFont;
    const float fsize = lua_isnumber(L, 7) ? static_cast<float>(lua_tonumber(L, 7)) : 20.0f;
    pushAxObj(L, ax::ui::RichElementText::create(
        tag, color, opacity, text ? text : "", resolvedFont, fsize), "RichElementText");
    return 1;
}

int lua_RichElementImage_create(lua_State* L) {
    int tag = 0; ax::Color3B color; uint8_t opacity = 255;
    readRichElemCommonArgs(L, tag, color, opacity);
    std::string path;
    const auto rt = resolveWidgetTexArg(lua_tostring(L, 5), 0, false, path);
    pushAxObj(L, ax::ui::RichElementImage::create(tag, color, opacity, path, "", rt), "RichElementImage");
    return 1;
}

int lua_RichElementCustomNode_create(lua_State* L) {
    int tag = 0; ax::Color3B color; uint8_t opacity = 255;
    readRichElemCommonArgs(L, tag, color, opacity);
    auto* node = lb::getAxObject<ax::Node>(L, 5);
    if (!node) node = ax::Node::create();
    pushAxObj(L, ax::ui::RichElementCustomNode::create(tag, color, opacity, node), "RichElementCustomNode");
    return 1;
}

int lua_RichElementNewLine_create(lua_State* L) {
    int tag = 0; ax::Color3B color; uint8_t opacity = 255;
    readRichElemCommonArgs(L, tag, color, opacity);
    pushAxObj(L, ax::ui::RichElementNewLine::create(tag, color, opacity), "RichElementNewLine");
    return 1;
}

class GClientSafeRichText final : public ax::ui::RichText {
public:
    static GClientSafeRichText* create() {
        auto* w = new GClientSafeRichText();
        if (w->init()) {
            w->setWrapMode(ax::ui::RichText::WRAP_PER_WORD);
            w->autorelease();
            return w;
        }
        AX_SAFE_DELETE(w);
        return nullptr;
    }

    void clampNonIgnoreCustomWidth() {
        if (!_ignoreSize) {
            if (!std::isfinite(_customSize.width) || _customSize.width < 40.0f) _customSize.width = 40.0f;
            if (!std::isfinite(_customSize.height) || _customSize.height < 0.0f) _customSize.height = 0.0f;
            if (!std::isfinite(_contentSize.width) || _contentSize.width < 40.0f) _contentSize.width = _customSize.width;
        }
    }

protected:
    void onSizeChanged() override {
        clampNonIgnoreCustomWidth();
        ax::ui::RichText::onSizeChanged();
    }

    void adaptRenderers() override {
        clampNonIgnoreCustomWidth();
        ax::ui::RichText::adaptRenderers();
    }
};

int lua_RichText_create(lua_State* L) {
    pushAxObj(L, GClientSafeRichText::create(), "RichText");
    return 1;
}

int lua_RichText_formatText(lua_State* L) {
    if (auto* self = lb::getAxObject<ax::ui::RichText>(L, 1)) {
        gclient::diagnostics::InFlightTracker::ScopedGuard uiGuard(
            gclient::diagnostics::InFlightChannel::UiAnim);
        if (auto* safe = dynamic_cast<GClientSafeRichText*>(self)) {
            safe->clampNonIgnoreCustomWidth();
        } else if (!self->isIgnoreContentAdaptWithSize()) {
            const ax::Vec2 sz = self->getContentSize();
            if (!(sz.width >= 40.0f)) {
                self->setContentSize(ax::Vec2(40.0f, std::isfinite(sz.height) ? (std::max)(0.0f, sz.height) : 0.0f));
            }
        }
        self->formatText();
    }
    return 0;
}

int lua_RichText_insertElement(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::RichText>(L, 1);
    auto* elem = lb::getAxObject<ax::ui::RichElement>(L, 2);
    if (self && elem) self->insertElement(elem, static_cast<int>(lua_tointeger(L, 3)));
    return 0;
}

int lua_RichText_pushBackElement(lua_State* L) {
    auto* self = lb::getAxObject<ax::ui::RichText>(L, 1);
    auto* elem = lb::getAxObject<ax::ui::RichElement>(L, 2);
    if (self && elem) self->pushBackElement(elem);
    return 0;
}

int lua_RichText_removeElement(lua_State* L) {
    if (auto* self = lb::getAxObject<ax::ui::RichText>(L, 1)) {
        if (lua_isnumber(L, 2)) self->removeElement(static_cast<int>(lua_tointeger(L, 2)));
        else if (auto* elem = lb::getAxObject<ax::ui::RichElement>(L, 2)) self->removeElement(elem);
    }
    return 0;
}

void registerRichTextBindingsInternal(lua_State* L) {
    tolua_open(L);
    tolua_module(L, nullptr, 0);
    tolua_beginmodule(L, nullptr);

    lb::registerToluaClass(L, "RichElement", "ax.Object", {});

    static constexpr luaL_Reg kTextCreate[]    = {{"create", lua_RichElementText_create}};
    static constexpr luaL_Reg kImgCreate[]     = {{"create", lua_RichElementImage_create}};
    static constexpr luaL_Reg kCustCreate[]    = {{"create", lua_RichElementCustomNode_create}};
    static constexpr luaL_Reg kNewLineCreate[] = {{"create", lua_RichElementNewLine_create}};
    lb::registerToluaClass(L, "RichElementText", "RichElement", kTextCreate);
    lb::registerToluaClass(L, "RichElementImage", "RichElement", kImgCreate);
    lb::registerToluaClass(L, "RichElementCustomNode", "RichElement", kCustCreate);
    lb::registerToluaClass(L, "RichElementNewLine", "RichElement", kNewLineCreate);

    static constexpr luaL_Reg kRichTextFuncs[] = {
        {"create", lua_RichText_create},
        {"insertElement", lua_RichText_insertElement},
        {"pushBackElement", lua_RichText_pushBackElement},
        {"removeElement", lua_RichText_removeElement},
        {"setVerticalSpace", lb::bindAxMethod<&ax::ui::RichText::setVerticalSpace>},
        {"formatText", lua_RichText_formatText},
        {"getTextHeight", hook_Node_getTextHeight},
    };
    lb::registerToluaClass(L, "RichText", "axui.Widget", kRichTextFuncs);

    tolua_endmodule(L);
}

} // namespace gclient::bindings::lh_detail
