#include "assets/PlistbLoader.h"

#include <cstddef>
#include <cstdint>
#include <string>

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size) {
    if (size > 256 * 1024) {
        return 0;
    }

    using gclient::assets::PlistbFileData;
    using gclient::assets::PlistbLoader;

    // 1. Binary .plistb sprite-sheet parser (66-byte header + 82-byte frame records)
    {
        PlistbFileData outData;
        std::string err;
        (void)PlistbLoader::ParseBuffer(data, size, &outData, &err);
    }

    // 2. Plaintext XML sprite-sheet fallback parser (formats 0/1/2/3)
    {
        PlistbFileData outData;
        std::string err;
        (void)PlistbLoader::ParseXmlSpriteSheetBuffer(data, size, &outData, &err);
    }

    return 0;
}
