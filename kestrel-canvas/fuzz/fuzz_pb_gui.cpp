#include "assets/PbGuiLoader.h"

#include <cstddef>
#include <cstdint>
#include <string>

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size) {
    if (size > 256 * 1024) {
        return 0;
    }

    using gclient::assets::PbGuiLoader;

    // 1. Pure protobuf CSGUIRoot validation (no Axmol/OpenGL widget allocation)
    size_t widgetCount = 0;
    std::string guiErr;
    (void)PbGuiLoader::ValidateGuiPbBuffer(data, size, &widgetCount, &guiErr);

    // 2. Pure protobuf CSSceneRoot validation
    std::string sceneErr;
    (void)PbGuiLoader::ValidateScenePbBuffer(data, size, &sceneErr);

    // 3. Vietnamese UI text normalization on arbitrary UTF-8 / binary strings
    const size_t textLen = size < 2048 ? size : 2048;
    std::string text(reinterpret_cast<const char*>(data), textLen);
    (void)PbGuiLoader::NormalizeVietnameseUiText(std::move(text));

    return 0;
}
