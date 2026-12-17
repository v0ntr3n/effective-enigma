// NOTE: Do NOT define BCDEC_IMPLEMENTATION here — bcdec symbols are compiled
// into `kestrel_codec_core` via BtDecryptHook.cpp.
#include "assets/bcdec.h"

#include <cstddef>
#include <cstdint>
#include <cstring>

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size) {
    if (size < BCDEC_BC7_BLOCK_SIZE) {
        return 0;
    }

    // Exercise BC7 (16-byte block -> 4x4 RGBA8 = 64 bytes, pitch = 16 bytes)
    // across up to 16 consecutive blocks in the fuzz input.
    alignas(16) uint8_t rgbaOut[4 * 4 * 4];
    constexpr int kRgbaPitch = 4 * 4;

    const size_t maxBlocks = 16;
    const size_t blockCount = (size / BCDEC_BC7_BLOCK_SIZE < maxBlocks)
                                  ? (size / BCDEC_BC7_BLOCK_SIZE)
                                  : maxBlocks;

    for (size_t i = 0; i < blockCount; ++i) {
        const uint8_t* blk = data + i * BCDEC_BC7_BLOCK_SIZE;
        std::memset(rgbaOut, 0, sizeof(rgbaOut));
        bcdec_bc7(blk, rgbaOut, kRgbaPitch);
    }

    // Also exercise BC1 / BC2 / BC3 on the first 16 bytes for full BPTC/S3TC coverage
    bcdec_bc1(data, rgbaOut, kRgbaPitch);
    bcdec_bc2(data, rgbaOut, kRgbaPitch);
    bcdec_bc3(data, rgbaOut, kRgbaPitch);

    return 0;
}
