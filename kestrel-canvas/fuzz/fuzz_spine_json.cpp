#include "assets/SpineJsonCompat.h"

#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size) {
    if (size > 256 * 1024) {
        return 0;
    }

    std::string_view rawJson(reinterpret_cast<const char*>(data), size);
    std::string outJson;
    gclient::assets::SpineJsonCompatReport report{};
    const bool ok = gclient::assets::NormalizeSpineJsonFor42(rawJson, outJson, &report);

    // Idempotency check: normalizing already-normalized Spine 4.2 JSON must never crash
    if (ok && !outJson.empty()) {
        std::string outJson2;
        gclient::assets::SpineJsonCompatReport report2{};
        (void)gclient::assets::NormalizeSpineJsonFor42(outJson, outJson2, &report2);
    }

    return 0;
}
