#pragma once
// Internal cross-TU hook declarations for split LuaHelpers translation units (#13).

#include <string>

#include "compat/Axmol226Compat.h"
#include "common/LuaBindTemplates.h"

struct lua_State;

namespace gclient::bindings::lh_detail {

namespace lb = gclient::lua_bind;

const char* inferRuntimeToluaType(ax::Object* obj) noexcept;

template <typename T>
inline void pushAxObj(lua_State* L, T* obj, const char* explicitType = nullptr) {
    if (!obj) {
        lua_pushnil(L);
        return;
    }
    const char* tname = (explicitType && *explicitType)
        ? explicitType
        : inferRuntimeToluaType(static_cast<ax::Object*>(obj));
    lb::pushAxObject(L, obj, tname);
}

bool readLuaColor3B(lua_State* L, int idx, ax::Color3B& out);
bool readLuaVec2(lua_State* L, int idx, ax::Vec2& out);
bool readLuaRect(lua_State* L, int idx, ax::Rect& out, bool allowEmptyTable = false);
int callOriginalMethod(lua_State* L);

// Widget tree hooks & shared widget helpers (LuaHelpers_WidgetTree.cpp)
template <bool IsY>
bool getImageViewFlipState(ax::ui::ImageView* iv);
template <bool IsY>
void applyImageViewFlipState(ax::ui::ImageView* iv, bool flip);
void initScale9WithTransparent2x2(ax::ui::Scale9Sprite* s9);
void ensureWordWrapOnText(ax::ui::Text* txt);
void clampAddedWidgetHeaders(ax::Node* child, bool clampSmallToo);
bool isResolvedWidgetTexValid(const std::string& path, ax::ui::Widget::TextureResType rt);
void preparePlaceholderIgnoreSizeForTexLoad(ax::ui::Widget* w);
void reanchorNonLayoutPbChildrenAfterResize(ax::ui::Widget* w,
                                            bool isNonLayout,
                                            const ax::Vec2& oldAnchorPts);
void attachChildPreservingIdentity(
    ax::Node* targetParent,
    ax::Node* child,
    int zOrder,
    bool hasTagArg,
    int tagArg,
    bool hasNameArg,
    const char* nameArg);
int hook_Widget_clone(lua_State* L);
int hook_Widget_addNode(lua_State* L);
int hook_Widget_removeNode(lua_State* L);
int hook_Widget_removeNodeByTag(lua_State* L);
int hook_Widget_removeAllNodes(lua_State* L);
int hook_Widget_getNodeByTag(lua_State* L);
int hook_Widget_getNodes(lua_State* L);
int hook_Widget_addChild(lua_State* L);
int hook_Widget_removeChild(lua_State* L);
int hook_Widget_removeChildByTag(lua_State* L);
int hook_Widget_removeChildByName(lua_State* L);
int hook_Widget_removeAllChildren(lua_State* L);
int hook_Widget_getChildByName(lua_State* L);
int hook_Widget_getChildByTag(lua_State* L);
int hook_Widget_getChildren(lua_State* L);
int hook_Widget_getChildrenCount(lua_State* L);
int hook_Node_getChildren(lua_State* L);
int hook_Node_getParent(lua_State* L);
int hook_Widget_getWidgetParent(lua_State* L);
int hook_Node_setLocalZOrder(lua_State* L);
int hook_Node_reorderChild(lua_State* L);
int hook_Node_removeFromParentAndCleanup(lua_State* L);
int hook_Helper_seekWidgetByName(lua_State* L);
int hook_Helper_seekWidgetByTag(lua_State* L);

// UI, Texture, Label, Shader & RichText hooks (LuaHelpers_UiHooks.cpp)
int hook_Widget_ignoreContentAdaptWithSize(lua_State* L);
int hook_ImageView_create(lua_State* L);
int hook_Button_create(lua_State* L);
int hook_ListView_syncLayoutAndForward(lua_State* L);
int hook_ListView_refreshView(lua_State* L);
int hook_ImageView_loadTexture(lua_State* L);
template <bool IsY>
int hook_ImageView_setFlip(lua_State* L);
template <bool IsY>
int hook_ImageView_isFlip(lua_State* L);
int hook_ImageView_setTextureRect(lua_State* L);
int hook_CreatePlainBatchNode(lua_State* L);
int hook_SpriteBatchNode_addChild(lua_State* L);
int hook_SpriteBatchNode_removeChild(lua_State* L);
int hook_LoadingBar_loadTexture(lua_State* L);
int hook_Layout_setBackGroundImage(lua_State* L);
int hook_Button_loadTextureNormal(lua_State* L);
int hook_Button_loadTexturePressed(lua_State* L);
int hook_Button_loadTextureDisabled(lua_State* L);
int hook_Button_loadTextures(lua_State* L);
template <typename NodeT>
int hookEnableOutline(lua_State* L);
template <typename NodeT>
int hookDisableOutline(lua_State* L);
int hook_Button_enableTitleStroke(lua_State* L);
int hook_Button_disableTitleStroke(lua_State* L);
int hook_Button_setTitleOffsetPosition(lua_State* L);
int hook_Button_setTitleOffsetY(lua_State* L);
int hook_tolua_cast(lua_State* L);
int hook_Text_enableShadow(lua_State* L);
int hook_Text_create(lua_State* L);
int hook_Text_setStringAndClamp(lua_State* L);
int hook_Text_forwardAndWordWrap(lua_State* L);
int hook_Label_createAndWordWrap(lua_State* L);
int hook_Label_forwardAndWordWrap(lua_State* L);
int hook_Node_addChild(lua_State* L);
int hook_Node_removeChild(lua_State* L);
int hook_Node_setShaderWithVertexShaderByteArray(lua_State* L);
int hook_Node_getTextHeight(lua_State* L);
void registerRichTextBindingsInternal(lua_State* L);

} // namespace gclient::bindings::lh_detail
