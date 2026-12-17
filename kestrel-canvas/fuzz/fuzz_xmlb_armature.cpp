#include "assets/XmlbArmatureLoader.h"

#include <cstddef>
#include <cstdint>
#include <string>

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size) {
    if (size > 256 * 1024) {
        return 0;
    }

    using gclient::assets::XmlbArmatureLoader;
    using gclient::assets::XmlbBitCacheLayout;
    using gclient::assets::XmlbDecodedFrameRecord;
    using gclient::assets::XmlbDecodedMovementHeader;

    const XmlbBitCacheLayout layout{};

    // 1. Packed binary BitCache full buffer validation
    (void)XmlbArmatureLoader::ValidateBitCacheBuffer(data, size, layout);

    // 2. Protobuf ArmatureRoot (.xmlb) validation
    std::string pbErr;
    (void)XmlbArmatureLoader::ValidateArmaturePbBuffer(data, size, &pbErr);

    // 3. Individual BitCache movement header & frame record decoders
    XmlbDecodedMovementHeader movHdr{};
    (void)XmlbArmatureLoader::DecodeBitCacheMovementHeader(data, size, &movHdr, layout);

    bool hasStickyBlend = false;
    uint32_t stickySrc = 0x0001u;
    uint32_t stickyDst = 0x0303u;
    XmlbDecodedFrameRecord frameRec{};
    (void)XmlbArmatureLoader::DecodeBitCacheFrameRecord(
        data, size, &hasStickyBlend, &stickySrc, &stickyDst, &frameRec, layout);

    return 0;
}
