#pragma once

#include "compat/Axmol226Compat.h"
#include "ui/CocosGUI.h"
#include <string>
#include <string_view>

namespace gclient::bindings {

std::string resolveVietnameseTtfPath(std::string_view rawFn);
bool doesAnyVariantExist(const std::string& rawPath);
std::string tryMatchSpriteFrameKey(const char* rawPath, bool allowBasenameFallback);
ax::ui::Widget::TextureResType resolveWidgetTexArg(
    const char* rawPath,
    int explicitTexType,
    bool hasExplicitType,
    std::string& outPath);

}
