#include "assets/BtDecryptHook.h"

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size) {
    if (size > 256 * 1024) {
        return 0;
    }

    using namespace gclient::assets;

    // 1. Header detection + in-place decryption on a mutable copy
    const bool encrypted = IsBtEncryptedBuffer(data, size);
    (void)encrypted;

    if (size > 0) {
        std::vector<uint8_t> buf(data, data + size);
        size_t bufSize = buf.size();
        DecryptResult diag{};
        (void)DecryptBuffer(buf.data(), &bufSize, "fuzz.bin", &diag);
    }

    // 2. Also synthesize a valid 0xFEFEFEFE header prefix to reach decrypt_basic body
    if (size >= 2) {
        std::vector<uint8_t> synth(kBtDecryptHeaderSize + size, 0);
        synth[0] = 0xFE;
        synth[1] = 0xFE;
        synth[2] = 0xFE;
        synth[3] = 0xFE;
        const uint32_t payloadLen = static_cast<uint32_t>(size);
        synth[4] = static_cast<uint8_t>(payloadLen & 0xFFu);
        synth[5] = static_cast<uint8_t>((payloadLen >> 8) & 0xFFu);
        synth[6] = static_cast<uint8_t>((payloadLen >> 16) & 0xFFu);
        synth[7] = static_cast<uint8_t>((payloadLen >> 24) & 0xFFu);
        synth[8] = data[0] & 0x03u;
        synth[9] = data[1] & 0x1Fu;
        std::copy(data, data + size, synth.begin() + kBtDecryptHeaderSize);
        size_t synthSize = synth.size();
        DecryptResult diag{};
        (void)DecryptBuffer(synth.data(), &synthSize, "fuzz_synth.lua", &diag);
    }

    // 3. Asset path normalization & candidate path generators
    const size_t pathLen = size < 512 ? size : 512;
    std::string rawPath(reinterpret_cast<const char*>(data), pathLen);
    (void)NormalizeAssetPath(rawPath);
    (void)BuildPbLocalAssetCandidatePaths(rawPath, "jsonUI/publish/");
    (void)BuildPbFallbackTextureCandidatePaths(rawPath);

    return 0;
}
